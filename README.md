# Cosmoteer — русская сборка модов

Для Cosmoteer **0.30.5a (Steam build 26230688, Windows)**. Шесть дополнений к исходному набору из семи модов. Русификатор содержит 139 ключей. В Galactic Allegiance добавлен перевод 61 отсутствовавшей строки и переведена оставшаяся английская подпись показателя очереди. More Galaxy Sizes и More Crew Quarters используют встроенные русские словари, которые были сверены с английскими.

## Состав сборки

| Мод | Версия | Что входит |
| --- | --- | --- |
| [More Galaxy Sizes](https://steamcommunity.com/sharedfiles/filedetails/?id=2879434226) | 1.1.0 | Дополнительные размеры галактики. Русский словарь автора. |
| [Galactic Allegiance](https://steamcommunity.com/sharedfiles/filedetails/?id=2879478059) | BLUE v0.1.14.3a | Детали, вооружение и корабельные системы. Дополнение к русскому словарю автора. |
| [More Doors for Crew Quarters](https://steamcommunity.com/sharedfiles/filedetails/?id=2879481402) | 1.0.30 | Дополнительные места для дверей. Название и описание переведены в профиле. |
| [More Crew Quarters](https://steamcommunity.com/sharedfiles/filedetails/?id=2883177284) | 2.0.0-0.30.5a | Каюты разных размеров. Русский словарь авторов. |
| [Better Mining Laser](https://steamcommunity.com/sharedfiles/filedetails/?id=2883657215) | 1.0.2 | Изменяет параметры добывающего лазера. Название и описание переведены в профиле. |
| [Color-Coded Resources — Text Icons](https://steamcommunity.com/sharedfiles/filedetails/?id=2886569601) | 1.0.8 | Цветная маркировка ресурсов. Название и описание переведены в профиле. |
| [Super Battleship Main Gun](https://steamcommunity.com/sharedfiles/filedetails/?id=2898309135) | 4.0final | Четыре линкорные башни. Переведены детали и добавлена совместимость с новой системой возгорания. |
| [Balanced Sensor Arrays](https://steamcommunity.com/sharedfiles/filedetails/?id=3010998053) | 6.1.30 | **Новый.** Четыре размера сенсорных матриц для развития в карьере. |
| [Diagonal Cockpits](https://steamcommunity.com/sharedfiles/filedetails/?id=3541853292) | 1.0.0 | **Новый.** Диагональные кабины, пост управления и мостик. |
| [Basic Power Storages](https://steamcommunity.com/sharedfiles/filedetails/?id=3546896494) | 1.4.30.5 | **Новый.** Четыре накопителя плазменных батарей, включая встроенный в пол. |
| [Chaingun Corners & Crossings](https://steamcommunity.com/sharedfiles/filedetails/?id=3549407151) | 4.2.30.4 | **Новый.** Секции для поворота ленты подачи МАП, прохода экипажа и прокладки тепловой трубы. |
| [Adaptive Heat Exchanger](https://steamcommunity.com/sharedfiles/filedetails/?id=3550687642) | 2.2.30.2 | **Новый.** Теплообменники с четырьмя точками подключения. |
| [Diagonal Thrusters](https://steamcommunity.com/sharedfiles/filedetails/?id=3602446152) | 1.0.2 | **Новый.** Два диагональных двигателя и сопло МРД под углом 45°. |

## Установка полной сборки

1. Скачайте архив профиля из [релиза](https://github.com/mrsokol2552-source/cosmoteer-mods-ru/releases/latest) и распакуйте его.
2. Скачайте оригинальные моды по ссылкам Workshop и дождитесь загрузки. Нужны версии из таблицы.
3. В PowerShell 7 выполните команду из распакованной папки, подставив свой путь к игре.

```powershell
.\Install-RuProfile.ps1 -GameDirectory 'D:\SteamLibrary\steamapps\common\Cosmoteer'
```

Скрипт собирает профиль с 13 модами в `%LOCALAPPDATA%\Cosmoteer-Mods-RU`. Для повторной сборки укажите новый каталог через `-ProfileDirectory`. Если папка Workshop находится в другой библиотеке, передайте путь к `workshop\content\799600` через `-WorkshopDirectory`.

### Запуск из библиотеки Steam

Откройте **Cosmoteer → Свойства → Общие → Параметры запуска**. Добавьте строку из файла `Steam Launch Options.txt` в папке профиля. Нажмите **Играть** и при появлении меню выберите обычный запуск Cosmoteer. Steam подключится к игре, а сборка будет читать и сохранять кампании в своём каталоге `Saved Games`. Steam Cloud привязан к стандартной папке сохранений. Кампании отдельного профиля хранятся локально. [Пути Steam Cloud для Cosmoteer](https://steamdb.nexus/game/799600).

Чтобы вернуться к стандартному профилю, удалите добавленные параметры запуска из свойств Cosmoteer. Ярлык `Cosmoteer Mods RU.lnk` в папке профиля позволяет запустить ту же сборку в локальном режиме с параметром `--no-steam`.


## Русификатор для обычного профиля Steam

1. Из архива `cosmoteer-mods-ru.zip` скопируйте папку `cosmoteer_mods_ru` в `%USERPROFILE%\Saved Games\Cosmoteer\<SteamID>\Mods`.
2. Включите «Русский перевод модов Cosmoteer» вместе с нужными оригинальными модами, выставьте русский язык и перезапустите игру.

Этот способ переводит игровые строки. Для русских названий и описаний в списке модов используйте отдельный профиль. Стандартный Super Battleship Main Gun 4.0final в Steam-профиле следует оставить выключенным: исправление четырёх башен применяется при создании отдельного профиля. Порядок загрузки и формат манифеста описаны в [документации Cosmoteer по модам](https://cosmoteer.wiki.gg/wiki/Modding/mod.rules).

## Проверка

Сверены ключи игровых словарей, ссылки на строки из правил, разметка и подстановки. Проверена совместная загрузка 13 модов и перевода в Cosmoteer 0.30.5a с русским языком. Для линкорных башен проверена загрузка конвертированных правил и совпадение базовых вероятностей возгорания. Прохождение карьеры, бои и отображение каждого элемента интерфейса требуют отдельного прогона.

В архивах находятся перевод, список проверенных версий и скрипт сборки. Оригинальные моды скачиваются отдельно у авторов.
