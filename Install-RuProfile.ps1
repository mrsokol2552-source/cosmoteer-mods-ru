#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $GameDirectory,

    [string] $WorkshopDirectory,

    [string] $ProfileDirectory = (Join-Path $env:LOCALAPPDATA 'Cosmoteer-Mods-RU')
)

$ErrorActionPreference = 'Stop'
$GameDirectory = (Resolve-Path -LiteralPath $GameDirectory).ProviderPath
$steamApps = Split-Path -Parent (Split-Path -Parent $GameDirectory)
$gameExe = Get-Item -LiteralPath (Join-Path $GameDirectory 'Bin\Cosmoteer.exe')
$appManifest = Get-Content -Raw -LiteralPath (Join-Path $steamApps 'appmanifest_799600.acf')
if ($appManifest -notmatch '"buildid"\s+"26230688"') {
    throw 'This profile requires Cosmoteer 0.30.5a (Steam build 26230688).'
}
if (-not $WorkshopDirectory) {
    $WorkshopDirectory = Join-Path $steamApps 'workshop\content\799600'
}
$WorkshopDirectory = (Resolve-Path -LiteralPath $WorkshopDirectory).ProviderPath
$ProfileDirectory = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ProfileDirectory)
if (Test-Path -LiteralPath $ProfileDirectory) {
    throw "Use a new profile directory. The target already exists: $ProfileDirectory"
}

$mods = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'mods.json') -Raw | ConvertFrom-Json
$localization = Join-Path $PSScriptRoot 'mod\cosmoteer_mods_ru'
$sourceManifests = @{}
foreach ($mod in $mods) {
    $manifest = Join-Path $WorkshopDirectory "$($mod.workshop)\mod.rules"
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) {
        throw "Missing Workshop item: https://steamcommunity.com/sharedfiles/filedetails/?id=$($mod.workshop)"
    }
    $raw = Get-Content -LiteralPath $manifest -Raw -Encoding utf8
    $version = [regex]::Match($raw, '(?m)^Version[ \t]*=[ \t]*(?<version>[^\r\n]*?)(?:[ \t]+//[^\r\n]*)?\r?$').Groups['version'].Value.Trim().Trim('"')
    if ($version -cne $mod.version) {
        throw "Workshop item $($mod.workshop) has version '$version'; tested version is '$($mod.version)'."
    }
    $sourceManifests[$mod.workshop] = $manifest
}

$modsDirectory = Join-Path $ProfileDirectory 'Mods'
$cacheDirectory = Join-Path $ProfileDirectory 'Cache'
New-Item -ItemType Directory -Path $modsDirectory, $cacheDirectory | Out-Null
$enabled = foreach ($mod in $mods) {
    $target = Join-Path $modsDirectory $mod.workshop
    Copy-Item -LiteralPath (Split-Path -Parent $sourceManifests[$mod.workshop]) -Destination $target -Recurse
    $manifest = Join-Path $target 'mod.rules'
    $raw = Get-Content -LiteralPath $manifest -Raw -Encoding utf8
    # The first Actions block marks the end of the human-readable metadata.
    $actions = [regex]::Match($raw, '(?m)^Actions[ \t]*\r?$')
    if (-not $actions.Success) {
        throw "Cannot locate Actions in $manifest"
    }
    $metadata = $raw.Substring(0, $actions.Index)
    $body = $raw.Substring($actions.Index)
    $title = [regex]::new('(?m)^Name[ \t]*=[^\r\n]*')
    $description = [regex]::new('(?m)^Description[ \t]*=[^\r\n]*(?:\r?\n[ \t]*"[^"\r\n]*(?:\\.[^"\r\n]*)*"[ \t]*\\?[ \t]*)*')
    if (-not $title.IsMatch($metadata) -or -not $description.IsMatch($metadata)) {
        throw "Cannot locate Name or Description in $manifest"
    }
    # All values shipped in mods.json are single-line and need only string escaping.
    $nameValue = $mod.name.Replace('\', '\\').Replace('"', '\"')
    $descriptionValue = $mod.description.Replace('\', '\\').Replace('"', '\"')
    $metadata = $title.Replace($metadata, ('Name = "' + $nameValue + '"'), 1)
    $metadata = $description.Replace($metadata, ('Description = "' + $descriptionValue + '"'), 1)
    Set-Content -LiteralPath $manifest -Value ($metadata + $body) -Encoding utf8NoBOM -NoNewline
    $target
}

# Restore the old main-gun mod on the 0.30 status system. Keep each original base chance.
foreach ($part in '2_381mm_b', '2_510mm_b', '3_460mm_b', '4_431mm_b') {
    $partRoot = Join-Path $modsDirectory "2898309135\$part"
    $bullet = Join-Path $partRoot 'bullet_s\bullet_deck.rules'
    $rules = Get-Content -LiteralPath $bullet -Raw -Encoding utf8
    $oldEffect = [regex]::new('(?m)^(?<indent>[ \t]+)Type = Fire(?<nl>\r?\n)\k<indent>FireChance = (?<chance>[\d.]+)(?=\r?$)')
    if ($oldEffect.Matches($rules).Count -ne 1) {
        throw "Unexpected fire effect in $bullet"
    }
    $rules = $oldEffect.Replace($rules, {
        param($match)
        $indent = $match.Groups['indent'].Value
        $chance = $match.Groups['chance'].Value
        @(
            $indent + 'Type = StatusApplication'
            $indent + 'StatusType = cosmoteer.fire'
            $indent + "StatusChance = { BaseValue = $chance; EffectScaleExponent = 1 }"
            $indent + 'ValueType = Interpolated'
        ) -join $match.Groups['nl'].Value
    })
    Set-Content -LiteralPath $bullet -Value $rules -Encoding utf8NoBOM -NoNewline

    $partFile = Join-Path $partRoot "$part.rules"
    $rules = Get-Content -LiteralPath $partFile -Raw -Encoding utf8
    $oldStat = 'PenetratingOperational/HitEffects/1/FireChance)'
    if ([regex]::Matches($rules, [regex]::Escape($oldStat)).Count -ne 1) {
        throw "Unexpected fire statistic in $partFile"
    }
    $rules = $rules.Replace($oldStat, 'PenetratingOperational/HitEffects/1/StatusChance/BaseValue)')
    Set-Content -LiteralPath $partFile -Value $rules -Encoding utf8NoBOM -NoNewline
}

Copy-Item -LiteralPath $localization -Destination $modsDirectory -Recurse
$enabled += Join-Path $modsDirectory 'cosmoteer_mods_ru'
$quotedPaths = ($enabled | ForEach-Object { '"' + $_.Replace('\', '\\').Replace('"', '\"') + '"' }) -join ', '
@"
GameSettings
{
    LastGameVersion = 0.30.5a
    Language = ru
    EnabledMods = [$quotedPaths]
}
"@ | Set-Content -LiteralPath (Join-Path $ProfileDirectory 'settings.rules') -Encoding utf8NoBOM

$shell = New-Object -ComObject WScript.Shell
$shortcutPath = Join-Path $ProfileDirectory 'Cosmoteer Mods RU.lnk'
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $gameExe.FullName
$shortcut.WorkingDirectory = $gameExe.DirectoryName
$steamArgs = '--rootsavepath "{0}" --rootcachepath "{1}"' -f $ProfileDirectory, $cacheDirectory
$steamArgs | Set-Content -LiteralPath (Join-Path $ProfileDirectory 'Steam Launch Options.txt') -Encoding utf8NoBOM
$shortcut.Arguments = "--no-steam $steamArgs"
$shortcut.IconLocation = "$($gameExe.FullName),0"
$shortcut.Save()
Write-Output $shortcutPath
