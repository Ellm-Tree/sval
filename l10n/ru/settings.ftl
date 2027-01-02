# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Настройки
# The name of the list of categories, said by a screen reader.
settings-page-nav = Настройки
# The search field's name and the words in it while it is empty.
settings-page-search = Найти в настройках
# The name of the button that opens the user's Sval Card.
settings-page-card = Ваша карточка { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Подходящих настроек нет
settings-page-no-results-body = Проверьте написание или попробуйте другое слово.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Дополнительно

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Отмена
# Adds the item typed into a row that adds to a list.
settings-ui-add = Добавить
# Beside a line that says what just changed.
settings-ui-undo = Отменить
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } из { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Назад в раздел «{ $category }»

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Основные
settings-pane-appearance = Внешний вид
settings-pane-tabs = Вкладки
settings-pane-links = Ссылки
settings-pane-search = Поиск и Launcher
settings-pane-downloads = Загрузки
settings-pane-privacy = Приватность и защита
settings-pane-browsing-data = Журнал и данные
settings-pane-passwords = Пароли
settings-pane-sites = Сайты
settings-pane-extensions = Расширения
settings-pane-agents = Агенты
settings-pane-devices = Синхронизация и устройства
settings-pane-keyboard = Сочетания клавиш
settings-pane-about = О { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Журнал

## Headings over a group of a category's sections

settings-heading-accessibility = Специальные возможности
settings-heading-blocking = Блокировка и отслеживание
settings-heading-connections = Соединения
settings-heading-warnings = Предупреждения

## General: Default browser

settings-default-is = { -brand-short-name } — ваш браузер по умолчанию.
settings-default-is-not = { -brand-short-name } не является вашим браузером по умолчанию.
settings-default-keywords = браузер по умолчанию проверка проверять default browser check
settings-default-check-label = Проверять при запуске { -brand-short-name }
settings-default-check-description = Если браузером по умолчанию стал другой браузер, { -brand-short-name } спросит, вернуть ли прежний выбор.

## General: New tabs

settings-new-tabs-label = Новые вкладки
settings-new-tabs-description = Workspace без вкладок тоже начинается с новой вкладки.
settings-new-tabs-keywords = домашняя страница стартовая новая вкладка новое окно пустая адрес home page homepage new tab new window blank address
settings-new-tabs-open-with = В новых вкладках открывается
# The page Sval shows in a new tab.
settings-new-tabs-home = Домашняя страница { -brand-short-name }
settings-new-tabs-blank = Пустая страница
settings-new-tabs-custom = Страница по вашему выбору
settings-new-tabs-address = Адрес страницы
settings-new-tabs-favorites = Показывать пины на домашней странице { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Подтверждения
settings-confirmations-keywords = выход выйти предупреждать подтверждать спрашивать вкладки quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Спрашивать перед выходом по { $key }
settings-confirmations-many-tabs = Спрашивать перед открытием многих вкладок сразу

## General: Sval's language, Website language and Spelling

settings-language-label = Язык { -brand-short-name }
settings-language-description = Язык меню, сообщений и уведомлений { -brand-short-name }.
settings-language-preferred = Язык
settings-language-keywords = язык локаль перевод language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } загружает язык «{ $language }» ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } не смог загрузить язык «{ $language }».
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } не смог загрузить остальные языки.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Попробовать снова
settings-website-language-label = Язык сайтов
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Сайты, доступные на нескольких языках, используют первый язык из этого списка. Чтобы сайты могли переходить на остальные, включите «Сообщать сайтам все ваши языки» в разделе «Приватность и защита» › «Цифровые отпечатки».
settings-website-language-keywords = язык локаль сайты страницы language locale websites pages
settings-website-language-order = Языки по порядку
settings-website-language-add = Добавить язык
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Добавление языка
settings-website-language-add-placeholder = Поиск языков
settings-website-language-add-none = Подходящих языков нет.
settings-spelling-label = Орфография
settings-spelling-keywords = проверка орфографии правописание словарь словари spell check dictionary dictionaries
settings-spelling-installed = Установленные словари
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Входит в состав { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Удалить «{ $name }»
settings-spelling-more = Получить другие словари

## General: Media

settings-media-pip-label = Показывать на видео кнопку «Картинка в картинке»
settings-media-pip-description = В режиме «Картинка в картинке» видео воспроизводится в небольшом окне, которое остаётся поверх других окон.
settings-media-pip-switching = Переносить воспроизводимое видео в режим «Картинка в картинке» при смене вкладки
settings-media-drm-label = Воспроизводить видео с защитой от копирования (DRM)
settings-media-drm-description = Стриминговым сервисам, таким как Netflix, для воспроизведения видео нужен DRM. Когда вы включаете DRM, { -brand-short-name } загружает программу Widevine от Google.
settings-media-keys-label = Управлять воспроизведением с помощью мультимедийных клавиш
settings-media-keys-description = Клавиши воспроизведения, паузы и перехода на клавиатуре или гарнитуре работают в { -brand-short-name }, даже когда вы находитесь в другом приложении.

## Appearance: Theme

settings-theme-label = Тема
settings-theme-description = Выберите светлую или тёмную тему для { -brand-short-name } и для сайтов, у которых есть тёмная версия.
settings-theme-follow-system = Как в системе
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Использовать цвета темы Omarchy
settings-theme-omarchy-description = Окна { -brand-short-name } начинаются с фона вашей темы Omarchy и плавно переходят в цвет каждого Workspace.
settings-theme-transparency-label = Показывать прозрачность Workspace
settings-theme-transparency-description = Отключите эту настройку, чтобы окна, меню и диалоги { -brand-short-name } на этом устройстве стали непрозрачными и { -brand-short-name } меньше нагружал графический чип.
settings-theme-manage = Управление темами

## Appearance: Accessibility

settings-text-size-label = Размер текста
settings-text-size-description = Выберите размер текста в окнах, меню и диалогах { -brand-short-name }. Размер сайтов не меняется.
settings-text-size-keywords = больше крупнее шрифт специальные возможности доступность bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Масштаб
settings-zoom-description = Сайты открываются в этом масштабе.
settings-zoom-default = Масштаб по умолчанию
settings-fonts-label = Шрифты
settings-fonts-description = Сайты используют этот шрифт и размер, когда не задают собственные.
settings-fonts-font = Шрифт
settings-fonts-size = Размер
settings-fonts-more = Другие настройки шрифтов
settings-colors-label = Цвета и ссылки
settings-colors-description = Для более ровного контраста { -brand-short-name } может показывать все сайты в выбранных вами цветах.
settings-colors-replace = Заменять цвета сайтов вашими
settings-colors-replace-auto = Только когда система запрашивает повышенный контраст
settings-colors-replace-never = Никогда
settings-colors-replace-always = Всегда
settings-colors-choose = Выбрать цвета…
settings-scrolling-label = Прокрутка
settings-scrolling-keywords = плавная прокрутка автопрокрутка автоматическая smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Использовать автоматическую прокрутку
settings-scrolling-autoscroll-description = Щёлкните на странице средней кнопкой мыши, а затем двигайте указатель, чтобы прокручивать.
settings-keyboard-nav-label = Клавиатура на веб-страницах
settings-keyboard-nav-keywords = клавиша tab фокус курсор клавиши каретка поиск при наборе tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = Перемещаться по страницам с помощью текстового курсора
settings-keyboard-nav-caret-description = Клавиши со стрелками перемещают курсор по тексту страницы, как в документе.
settings-keyboard-nav-find-typing = Искать текст на странице, как только вы начинаете вводить

## Search and Launcher

settings-search-before-label = До начала ввода
settings-search-before-description = Выберите, что Launcher показывает вместе с недавними вкладками, пока вы ничего не ввели.
settings-search-before-keywords = адресная строка launcher пусто часто посещаемые сайты недавние address bar empty frequent sites recent
settings-search-before-frequent = Часто посещаемые сайты
settings-search-before-recent = Недавние запросы
settings-search-engines-label = Поисковые системы
settings-search-engines-description = Чтобы искать в другой поисковой системе, введите в Launcher ключевое слово этой системы, а затем запрос.
settings-search-engines-keywords = поисковая система по умолчанию сокращения ключевые слова default search engine shortcuts keywords
settings-search-engines-default = Поисковая система по умолчанию

## Downloads

settings-downloads-folder-label = Сохранение загрузок
settings-downloads-folder-description = { -brand-short-name } сохраняет загрузки в эту папку.
settings-downloads-always-ask = Спрашивать, куда сохранять каждый файл
settings-file-types-label = Файлы и приложения
settings-file-types-description = Выберите, что { -brand-short-name } делает с каждым типом файлов и со ссылками, которые открывают другое приложение, например ссылками на эл. почту.
settings-file-types-other = Для всех остальных типов файлов
settings-file-types-other-save = Сохранять файл
settings-file-types-other-ask = Спрашивать, открыть файл или сохранить

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Защищённые соединения
settings-https-description = Защищённое соединение не даёт другим людям в вашей сети читать или менять страницу. Запрос перед загрузкой сайта без такого соединения называется режимом «Только HTTPS».
settings-https-ask = Спрашивать перед загрузкой сайта без защищённого соединения
settings-https-ask-every-window = Во всех окнах
settings-https-ask-private = Только в приватных окнах
settings-https-ask-never = Никогда
settings-https-ask-never-description = Для некоторых сайтов { -brand-short-name } всё равно использует защищённое соединение.
settings-https-exceptions = Сайты, которым разрешена загрузка без защищённого соединения
settings-dangerous-label = Опасные сайты и загрузки
settings-dangerous-description = { -brand-short-name } сверяет сайты и загрузки со списками известных мошеннических сайтов и вредоносных программ.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Если хотя бы одна из этих настроек отключена, вы хуже защищены от мошенничества, вредоносных сайтов и опасных загрузок.
settings-dangerous-sites = Блокировать опасные и поддельные сайты
settings-dangerous-downloads = Блокировать опасные загрузки
settings-dangerous-uncommon = Предупреждать о нежелательных и редко скачиваемых программах

## History and data: History

settings-history-label = Журнал
settings-history-description = Выберите, что { -brand-short-name } помнит после закрытия.
settings-history-remember = Запоминать историю
settings-history-custom = Запоминать только то, что вы выберете
settings-history-never = Никогда не запоминать историю
settings-history-never-description = { -brand-short-name } перестаёт сохранять страницы, которые вы посещаете, ваши загрузки и то, что вы вводите в поля поиска и формы. Уже сохранённая история остаётся, пока вы её не удалите.
settings-history-choices-label = Что запоминает { -brand-short-name }
settings-history-choices-description = Выберите, сохраняет ли { -brand-short-name } журнал посещений, загрузок, поиска и данные форм.

## Privacy and protection: Advanced

settings-certificates-label = Сертификаты
settings-certificates-description = Сертификат подтверждает, что защищённое соединение ведёт к настоящему сайту.
settings-certificates-third-party-label = Доверять корневым сертификатам, установленным на этом устройстве
settings-certificates-third-party-description = Защитные программы и организации устанавливают собственные сертификаты, чтобы проверять защищённые соединения.
settings-proxy-label = Прокси
settings-proxy-description = Прокси стоит между { -brand-short-name } и Интернетом: например, прокси вашей организации.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Установка обновлений
settings-help-label = Справка
settings-help-docs = Документация { -brand-short-name }
settings-help-privacy = Политика приватности
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval на Reddit
settings-help-bluesky = { -brand-short-name } в Bluesky
settings-import-export-label = Импорт и экспорт
settings-import-export-description = Перенесите вкладки, избранное и журнал из другого браузера или заберите их в другой браузер.

## General: Battery and performance

settings-battery-label = Батарея и производительность
settings-battery-keywords = режим энергосбережения экономия заряда батарея аккумулятор питание энергия от сети производительность аппаратное ускорение battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = Включать режим энергосбережения
settings-battery-saver-description = Режим энергосбережения продлевает работу от батареи. Пока режим энергосбережения включён, { -brand-short-name } рисует меньше кадров на быстром экране, замедляет фоновые вкладки и усыпляет Workspace через 30 минут после того, как вы из него ушли.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Когда это устройство работает от батареи
settings-battery-saver-always = Всегда
settings-battery-saver-never = Никогда
settings-battery-acceleration-label = Использовать аппаратное ускорение
settings-battery-acceleration-description = { -brand-short-name } рисует страницы и видео с помощью графического чипа этого устройства. Если страницы выглядят неправильно или видео идёт рывками, отключите аппаратное ускорение и перезапустите { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Режим энергосбережения включён
settings-battery-notice-body = { -brand-short-name } рисует меньше кадров на быстром экране, замедляет фоновые вкладки и усыпляет Workspace через 30 минут после того, как вы из него ушли.
settings-battery-notice-settings = Настройки режима энергосбережения
settings-battery-notice-off = Пока отключить

## Appearance: Workspace panel

settings-panel-label = Панель Workspace
settings-panel-description = В панели Workspace находятся ваши вкладки и группы.
settings-panel-keywords = панель сторона слева справа край пины ряды строки panel side left right edge pins rows lines
settings-panel-side-label = Сторона окна
settings-panel-side-left = Слева
settings-panel-side-right = Справа
settings-panel-side-failed = Не удалось переместить панель Workspace.
settings-panel-reveal-label = Показывать скрытую панель Workspace у края окна
settings-panel-reveal-description = Задержите указатель у края окна, чтобы вернуть панель Workspace.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Задержав указатель у края, можно также добраться мышью до панели инструментов, пока панель Workspace скрыта.
settings-panel-pins-rows = Сколько рядов пинов показывать

## Appearance: Workspace switcher

settings-switcher-label = Переключатель Workspace
settings-switcher-description = Переключатель находится вверху панели Workspace и переводит вас из одного Workspace в другой.
settings-switcher-keywords = переключатель ряд меню имена названия прокрутка workspace воркспейс switcher strip menu names scroll workspaces
settings-switcher-show-as = Показывать ваши Workspace как
settings-switcher-menu = Меню
settings-switcher-menu-description = Кнопка с именем текущего Workspace, которая открывает список ваших Workspace.
settings-switcher-strip = Ряд
settings-switcher-strip-description = Ряд из всех ваших Workspace.
settings-switcher-names-label = Имена Workspace в ряду
settings-switcher-names-all = У каждого Workspace
settings-switcher-names-current = Только у текущего Workspace
settings-switcher-names-none = Нет
settings-switcher-names-none-description = Наведите указатель на значок Workspace, чтобы увидеть имя этого Workspace.
settings-switcher-name-place-label = Где находится имя Workspace
settings-switcher-name-place-below = Под значком
settings-switcher-name-place-beside = Рядом со значком
settings-switcher-wheel-label = Прокрутка над рядом мышью или трекпадом
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Сдвигает ряд
settings-switcher-wheel-switch = Переключает Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Адресная строка и панель инструментов
settings-toolbar-keywords = адрес адресная строка панель инструментов zero-g парящая полный экран address toolbar floating full screen
settings-toolbar-place-label = Где находятся адресная строка и панель инструментов
settings-toolbar-place-above = Вверху окна
settings-toolbar-place-above-description = Адресная строка и кнопки панели инструментов расположены в ряд вдоль верхнего края окна.
settings-toolbar-place-panel = В панели Workspace
settings-toolbar-place-panel-description = Адресная строка и кнопки панели инструментов расположены вверху панели Workspace, а страница занимает всю высоту окна.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Панель Workspace скрывается, а адресная строка и кнопки управления сайтом парят в стеклянной полосе над верхней частью страницы.
settings-toolbar-fullscreen-autohide = Скрывать панель инструментов в полноэкранном режиме

## Appearance: Addresses in the address bar

settings-address-display-label = Адреса в адресной строке
settings-address-display-keywords = адрес url домен путь полный поисковые слова запрос address domain path full search terms
settings-address-display-how-much = Какую часть адреса страницы показывать
settings-address-display-domain = Имя сайта
settings-address-display-path = Сайт и путь
settings-address-display-full = Полный адрес
settings-address-display-search-terms = На странице результатов поиска показывать вместо адреса ваш запрос

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Кнопки адресной строки
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Выберите кнопки, которые находятся в адресной строке на каждом сайте. Закрепить кнопку можно также из меню «Настройки сайта».
settings-address-pins-keywords = закрепить панель инструментов кнопки javascript snip убрать markup colorshift чистый адрес pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Включает или отключает JavaScript для текущего сайта, а затем обновляет вкладку.
settings-address-pin-remove = Убирать с этого сайта
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Убирает часть сайта при каждом посещении с помощью правила в «Моих фильтрах».
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Убирает часть открытой страницы до её обновления.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Добавляйте на страницу задачи, комментарии и выделения и делитесь ими.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Меняет то, как текущий сайт выглядит для вас.
settings-address-pin-clean-address = Копировать чистый адрес
settings-address-pin-clean-address-description = Копирует адрес страницы без кодов отслеживания, которые сайты добавляют в ссылки.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = В macOS включена настройка «Уменьшение прозрачности».
settings-transparency-system-windows = В Windows отключена настройка «Эффекты прозрачности».
settings-transparency-system-linux = В вашей среде рабочего стола включён высокий контраст.
settings-transparency-unsupported-windows = Для прозрачности нужна Windows 11 версии 22H2 или новее.
settings-transparency-unsupported-linux = Прозрачность не работает в вашей среде рабочего стола Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = Прозрачность на этом устройстве отключена.

## Tabs: Idle tabs

settings-archive-label = Неактивные вкладки
# "Archived Tabs" is a part of the History window.
settings-archive-description = Вкладки, которыми вы не пользовались ни на одном устройстве, уходят из своего Workspace. Эти вкладки можно найти в журнале, в разделе «Архивные вкладки».
settings-archive-keywords = архив архивировать неактивные вкладки автозакрытие неиспользуемые группы split никогда archive idle tabs auto close unused groups splits never
settings-archive-tabs = Архивировать неактивные вкладки в Workspace
# A menu of the four times below follows this label.
settings-archive-tabs-after = Вкладка считается неактивной через
settings-archive-tabs-after-12h = 12 часов
settings-archive-tabs-after-24h = 24 часа
settings-archive-tabs-after-7d = 7 дней
settings-archive-tabs-after-30d = 30 дней
settings-archive-groups-label = Архивировать также вкладки в группах и Split
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Вкладка, для которой выбрано «Никогда не архивировать», остаётся в своём Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Хранить архивные вкладки
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } день
        [few] { $days } дня
        [many] { $days } дней
       *[other] { $days } дней
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Архивировать неактивные Peek
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek считается неактивным через
settings-archive-peeks-after-hour = 1 час
settings-archive-peeks-after-six-hours = 6 часов
settings-archive-peeks-after-day = 1 день
settings-archive-peeks-after-week = 1 неделю

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = satellite feeds ленты фиды rss atom прочитанное скрывать посты read hide posts
settings-feeds-hide-read = Скрывать посты RSS после прочтения

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Переключение вкладок и Workspace
settings-tab-switching-keywords = вкладка предпросмотр наведение ctrl tab недавние смахивание жест workspace воркспейс preview hover recent swipe workspaces
settings-tab-switching-preview-label = Показывать предпросмотр при наведении на вкладку
settings-tab-switching-preview-description = Предпросмотр показывается и при переходе на вкладку с клавиатуры.
settings-tab-switching-recent-label = { $keys } переключает на недавно использованные вкладки
settings-tab-switching-recent-description = Удерживая первую клавишу, нажимайте Tab снова, чтобы уйти дальше назад. Когда эта настройка отключена, { $keys } переходит на следующую вкладку в Workspace.
settings-tab-switching-swipe-label = Переключать Workspace смахиванием вбок над панелью Workspace
settings-tab-switching-swipe-description = Смахните влево или вправо двумя пальцами либо прокрутите вбок мышью: каждое смахивание сдвигает окно на один Workspace. Чтобы использовать основное колесо мыши, при прокрутке удерживайте Shift.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Команда
settings-keyboard-column-shortcut = Сочетание клавиш
settings-keyboard-column-actions = Действия
# The buttons beside a shortcut.
settings-keyboard-change = Изменить
settings-keyboard-cancel = Отмена
settings-keyboard-clear = Очистить
settings-keyboard-reset = Сбросить
# In a shortcut's place for a command that has none.
settings-keyboard-none = Нет
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Отключено
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Новое сочетание клавиш для команды «{ $command }»
settings-keyboard-new-shortcut-placeholder = Нажмите новую клавишу
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Новый щелчок для команды «{ $command }»
settings-keyboard-new-click-placeholder = Удерживая клавиши, щёлкните здесь
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Эта клавиша не подходит для сочетания

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Щелчок средней кнопкой открывает новую вкладку
settings-keyboard-click-menu = { $click } открывает контекстное меню
settings-keyboard-click-tab = { $click } открывает новую вкладку
settings-keyboard-click-peek = { $click } открывает Peek
settings-keyboard-click-other = { $click } не может открывать Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Назначить { $shortcut } команде «{ $command }»?
settings-keyboard-conflict-body = { $shortcut } — сочетание клавиш команды «{ $other }», которая останется без сочетания.
settings-keyboard-conflict-ok = Переназначить сочетание

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Сбросить все сочетания клавиш?
settings-keyboard-reset-all-body = Все изменённые вами сочетания клавиш вернутся к значениям { -brand-short-name } по умолчанию.
settings-keyboard-reset-all-ok = Сбросить все
# The button that asks the question.
settings-keyboard-reset-all = Сбросить все сочетания клавиш
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Эти сочетания клавиш добавляют ваши расширения.

## Links: Links from other apps

settings-links-apps-label = Ссылки из других приложений
settings-links-apps-keywords = peek пик внешние ссылки предупреждать обновление изолированный архив неактивные external links warn reload isolated archive idle
settings-links-peek-label = Открывать ссылки из других приложений в Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek открывается в небольшом окне поверх приложения и не входит ни в один Workspace. Чтобы сохранить страницу, откройте её в Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Ссылки из других приложений открываются в новой вкладке в окне переднего плана.
settings-links-peek-warn-label = Предупреждать перед обновлением страницы Peek
settings-links-peek-warn-description = Чтобы открыться в Workspace с другими входами на сайты, например в изолированном Workspace, странице Peek нужно обновиться. Страница теряет введённый вами текст, и вам, возможно, придётся войти снова.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Ссылки на страницах
settings-links-pages-keywords = quick peek пины новая вкладка фон фокус pins new tab background focus
settings-links-quick-peek-label = Открывать ссылку в Quick Peek по { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Ссылка открывается поверх текущей вкладки, с входами на сайты этой вкладки. Чтобы изменить щелчок, перейдите в «Настройки» › «Сочетания клавиш».
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Когда этот переключатель отключён, { $click } работает так же, как без { -brand-short-name }.
settings-links-pins-quick-peek = Открывать ссылки пина в Quick Peek, когда ссылка ведёт на другой сайт или открывает новую вкладку
settings-links-switch-to-new-tabs = Когда ссылка открывается в новой вкладке, переходить на новую вкладку

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Правило направляет ссылки сайта из других приложений в выбранный вами Workspace. Подходящая ссылка открывается в Peek с входами на сайты этого Workspace, а кнопка в Peek переносит страницу в Workspace. Когда Peek отключены или в правиле включено «Без Peek», ссылка открывается в новой вкладке в Workspace. { -brand-short-name } использует первое подходящее правило.
settings-links-rules-keywords = правила маршрутизация направлять док workspace воркспейс rules routing dock
settings-links-rules-empty-title = Правил пока нет
settings-links-rules-empty-body = Добавьте правило, чтобы направлять ссылки сайта из других приложений в нужный Workspace.
# The name of the list of rules.
settings-links-rules-list = Правила по порядку
settings-links-rules-add = Добавить правило

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Сайт
settings-links-rule-kind-contains = Адрес содержит
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Переместить правило { $number }, { $value }
settings-links-rule-edit = Изменить правило { $number }
settings-links-rule-edit-tooltip = Изменить правило
settings-links-rule-delete = Удалить правило { $number }
settings-links-rule-delete-tooltip = Удалить правило
settings-links-rule-deleted = Правило { $number }, { $rule }, удалено.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Это правило никогда не срабатывает.
settings-links-rule-never-applies-why = Правило { $number }, { $rule }, всегда подходит первым.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Открывается как вкладка
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Изолирован: сайты здесь не видят входов из других Workspace
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Нет Workspace
settings-links-rule-no-workspace-peek = Workspace этого правила был удалён. Выберите другой Workspace, иначе ссылки будут открываться в Peek.
settings-links-rule-no-workspace-tab = Workspace этого правила был удалён. Выберите другой Workspace, иначе ссылки будут открываться в новой вкладке в окне переднего плана.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Сайт или часть адреса
settings-links-form-add-name = Добавление правила
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Сопоставлять по
settings-links-form-open-in = Открывать в
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Выберите Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (изолирован)
settings-links-rule-skip-peek = Без Peek
settings-links-form-save = Сохранить
settings-links-form-hint-site = Введите сайт, например notion.so, или вставьте адрес.
settings-links-form-hint-contains = Введите часть адреса, например github.com/acme.
settings-links-form-invalid-site = Введите сайт, например notion.so, или вставьте адрес.
settings-links-form-invalid-contains = Используйте не меньше 3 символов без пробелов.
settings-links-form-duplicate = Правило { $number } уже задано для { $rule }.
settings-links-form-needs-workspace = Выберите Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Когда другое приложение открывает ссылку на { $value } или поддомен { $value }, { -brand-short-name } открывает страницу в Peek с входами на сайты из Workspace «{ $workspace }».
settings-links-form-preview-site-tab = Когда другое приложение открывает ссылку на { $value } или поддомен { $value }, { -brand-short-name } открывает страницу в новой вкладке в Workspace «{ $workspace }».
settings-links-form-preview-site-skip = Когда другое приложение открывает ссылку на { $value } или поддомен { $value }, { -brand-short-name } открывает страницу в новой вкладке в Workspace «{ $workspace }», минуя обычное окно Peek.
settings-links-form-preview-contains-peek = Когда другое приложение открывает ссылку, в адресе которой есть «{ $value }», { -brand-short-name } открывает страницу в Peek с входами на сайты из Workspace «{ $workspace }».
settings-links-form-preview-contains-tab = Когда другое приложение открывает ссылку, в адресе которой есть «{ $value }», { -brand-short-name } открывает страницу в новой вкладке в Workspace «{ $workspace }».
settings-links-form-preview-contains-skip = Когда другое приложение открывает ссылку, в адресе которой есть «{ $value }», { -brand-short-name } открывает страницу в новой вкладке в Workspace «{ $workspace }», минуя обычное окно Peek.
settings-links-form-isolated = Workspace «{ $workspace }» изолирован.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Правило { $number }, { $rule }, всегда подходит первым, поэтому это правило никогда не сработает. Это правило всё равно можно сохранить, а затем перетащить выше правила { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [1] Правило { $numbers } после этого никогда не сработает.
        [one] Правила { $numbers } после этого никогда не сработают.
        [few] Правила { $numbers } после этого никогда не сработают.
        [many] Правила { $numbers } после этого никогда не сработают.
       *[other] Правила { $numbers } после этого никогда не сработают.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } и { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Правило { $number } добавлено.
settings-links-form-saved = Правило { $number } сохранено.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Сохранено.
settings-kagi-link-not-set = Не задано.
settings-kagi-link-refused = Это не Session Link от Kagi. Скопируйте ссылку из Kagi ещё раз.
settings-kagi-signed-in = Вход в Kagi выполнен.
settings-kagi-sign-in-opened = Войдите в Kagi в открывшемся окне.
settings-kagi-sign-in = Войти в Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Проверить снова
settings-kagi-link-lead = Если в вашем тарифе Kagi нет Privacy Pass, вставьте свой Session Link, чтобы искать в приватных окнах.
settings-kagi-link-label = Session Link от Kagi
settings-kagi-link-save = Сохранить
settings-kagi-link-clear = Очистить

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Приватные окна: вход выполнен через Privacy Pass. Остался { $count } поиск.
        [few] Приватные окна: вход выполнен через Privacy Pass. Осталось { $count } поиска.
        [many] Приватные окна: вход выполнен через Privacy Pass. Осталось { $count } поисков.
       *[other] Приватные окна: вход выполнен через Privacy Pass. Осталось { $count } поисков.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Приватные окна: поиски Privacy Pass на этот месяц израсходованы. Счётчик обновится { $date }.
settings-kagi-private-unsupported-link = В ваш тариф Kagi не входит Privacy Pass, поэтому приватные окна используют ваш Session Link.
settings-kagi-private-unsupported = В ваш тариф Kagi не входит Privacy Pass, поэтому в приватных окнах вход не выполнен.
settings-kagi-private-link = Приватные окна используют ваш Session Link.
settings-kagi-private-waiting = Приватные окна выполнят вход, когда Kagi пришлёт поиски Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Приватные окна входят в Kagi через Privacy Pass, а Kagi разрешает определённое число поисков в месяц. Счётчик обновится { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Поиски Kagi израсходованы
settings-kagi-tokens-heading = Приватные поиски Kagi на этот месяц израсходованы
settings-kagi-tokens-allowance = Приватные окна входят в Kagi через Privacy Pass, а Kagi разрешает определённое число поисков в месяц.
settings-kagi-tokens-normal = Обычные окна по-прежнему ищут в Kagi как всегда.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Блокировка рекламы и трекеров
settings-blocking-description = { -brand-short-name } блокирует рекламу и трекеры, которые следуют за вами с сайта на сайт. Изменения вступают в силу при следующей загрузке страницы.
settings-blocking-keywords = реклама блокировщик трекеры списки фильтров разрешённые домены ads adblock trackers filter lists ublock allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Без блокировки
settings-blocking-level-off-description = Блокировка рекламы и трекеров в { -brand-short-name } отключена.
settings-blocking-level-balanced = Сбалансированная блокировка
settings-blocking-level-balanced-description = Блокирует рекламу и трекеры и редко нарушает работу сайтов.
settings-blocking-level-strict = Строгая блокировка
settings-blocking-level-strict-description = Блокирует больше, например кнопки соцсетей и мошеннические сайты. Некоторые сайты могут работать неправильно.
settings-blocking-level-custom = Персональная
settings-blocking-level-custom-description = Вы сами выбираете, какие списки рекламы и трекеров блокирует { -brand-short-name }, и можете добавлять свои.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Уровень блокировки
settings-blocking-level-option-off = Отключена
settings-blocking-level-option-balanced = Сбалансированная
settings-blocking-level-option-strict = Строгая
settings-blocking-level-option-custom = Персональная

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Теперь выбрана «Персональная», за основу взяты списки уровня «{ $level }».
settings-blocking-now-custom-added = Теперь выбрана «Персональная», за основу взяты списки уровня «{ $level }». Добавлен список { $host }.
settings-blocking-list-added = Добавлен список { $host }.
settings-blocking-change-failed = Не удалось изменить блокировку.
settings-blocking-switched = Выбран уровень «{ $level }».

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Перейти на уровень «{ $level }»?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Списки уровня «{ $level }» заменят ваш персональный набор.
        [1] Списки уровня «{ $level }» заменят ваш персональный набор. Добавленный вами список будет удалён.
        [one] Списки уровня «{ $level }» заменят ваш персональный набор. { $added } добавленный вами список будет удалён.
        [few] Списки уровня «{ $level }» заменят ваш персональный набор. { $added } добавленных вами списка будут удалены.
        [many] Списки уровня «{ $level }» заменят ваш персональный набор. { $added } добавленных вами списков будут удалены.
       *[other] Списки уровня «{ $level }» заменят ваш персональный набор. { $added } добавленных вами списков будут удалены.
    }
settings-blocking-leave-custom-ok = Использовать «{ $level }»

## The filter lists, shown under Custom

settings-blocking-lists-heading = Списки фильтров
settings-blocking-lists-add = Добавить список
settings-blocking-lists-empty-title = Списков пока нет
settings-blocking-lists-empty-body = Ничего не блокируется, пока вы не добавите список по адресу.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Добавлен вами
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Сегодня не удалось загрузить этот список. { -brand-short-name } использует копию, полученную { $days } день назад.
        [few] Сегодня не удалось загрузить этот список. { -brand-short-name } использует копию, полученную { $days } дня назад.
        [many] Сегодня не удалось загрузить этот список. { -brand-short-name } использует копию, полученную { $days } дней назад.
       *[other] Сегодня не удалось загрузить этот список. { -brand-short-name } использует копию, полученную { $days } дней назад.
    }
settings-blocking-list-never-loaded = Не удалось загрузить этот список. По этому списку пока ничего не блокируется.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Вы добавили этот список на другом устройстве. { -brand-short-name } загрузит список сюда, когда вы разрешите.
settings-blocking-list-allow = Разрешить на этом устройстве
settings-blocking-list-trusted-elsewhere = Вы выбрали доверие к этому списку на другом устройстве. Чтобы список мог выполнять доверенные скриптлеты на этом устройстве, выберите доверие и здесь.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Доверять этому списку
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Доверять этому списку: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Удалить «{ $name }»
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = Список «{ $name }» удалён.

## Adding a list by its address

settings-blocking-add-list-label = Адрес списка
settings-blocking-add-list-name = Добавление списка фильтров
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Что блокирует список
settings-blocking-add-list-empty = Вставьте адрес списка фильтров.
settings-blocking-add-list-not-https = Введите адрес списка, который начинается с https://.
settings-blocking-add-list-known = { -brand-short-name } уже знает этот список. Включите список ниже.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } загружает список с этого адреса, называет его по заголовку списка и поддерживает в актуальном состоянии. Список попадёт в категорию «{ $category }».
settings-blocking-add-list-failed = По этому адресу нет списка, который { -brand-short-name } может добавить.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Доверять списку «{ $name }»?
settings-blocking-trust-warning = Издатель списка сможет устанавливать куки, нажимать кнопки и переписывать ответы на любом сайте.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = «Мои фильтры» смогут устанавливать куки, нажимать кнопки и переписывать ответы на любом сайте.
settings-blocking-trust-ok-filters = Доверять фильтрам
settings-blocking-trust-ok-list = Доверять списку
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Пока был открыт этот вопрос, «Мои фильтры» изменились на другом устройстве. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Разрешить список «{ $name }» и доверять ему?
settings-blocking-allow-body = Этому списку доверяют на другом устройстве. { settings-blocking-trust-warning } Если разрешить список без доверия, список потеряет доверие на всех устройствах.
settings-blocking-allow-ok = Разрешить и доверять
settings-blocking-allow-untrusted = Разрешить без доверия

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Разрешённые домены
settings-blocking-allowed-add = Добавить домен
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } пропускает всё с доменов из этого списка, на каком бы сайте вы ни были. Чтобы отключить блокировку для одного сайта, перейдите в «Настройки» › «Сайты» и откройте этот сайт.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Блокировка отключена, поэтому разрешённые домены сейчас ни на что не влияют. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Разрешённых доменов пока нет
settings-blocking-allowed-empty-body = Добавьте домен, когда блокировка ломает что-то нужное сайту.
settings-blocking-allowed-remove = Удалить { $domain }
settings-blocking-allowed-removed = Домен { $domain } удалён. Списки снова могут блокировать { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Только что добавлен
settings-blocking-allowed-add-label = Домен
settings-blocking-allowed-add-name = Добавление разрешённого домена
settings-blocking-allowed-add-preview = { -brand-short-name } никогда не блокирует запросы к этому домену и к любым адресам внутри домена.
settings-blocking-allowed-add-empty = Введите домен или вставьте адрес.
settings-blocking-allowed-add-invalid = Введите домен, например cdn.example.com.
settings-blocking-allowed-already = Домен { $domain } уже разрешён.
settings-blocking-allowed-added = Домен { $domain } разрешён.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Мои фильтры
settings-blocking-my-filters-trusted = Разрешить «Моим фильтрам» использовать доверенные скриптлеты
settings-blocking-my-filters-note = Пишите здесь собственные правила, по одному в строке, в синтаксисе uBlock Origin. { -brand-short-name } использует ваши правила вместе со списками.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Блокировка отключена, поэтому «Мои фильтры» сейчас ни на что не влияют. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Ваши правила изменились на другом устройстве, поэтому снова выберите здесь доверие к «Моим фильтрам», чтобы ваши правила могли выполнять доверенные скриптлеты.
settings-blocking-my-filters-note-off-changed = Блокировка отключена, поэтому «Мои фильтры» сейчас ни на что не влияют. { settings-blocking-my-filters-note } Ваши правила изменились на другом устройстве, поэтому снова выберите здесь доверие к «Моим фильтрам», чтобы ваши правила могли выполнять доверенные скриптлеты.
settings-blocking-my-filters-too-long = Эти фильтры слишком длинные, сохранить их нельзя.
settings-blocking-my-filters-not-text = Фильтры могут содержать только обычный текст.
settings-blocking-my-filters-saved = Сохранено.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Мои фильтры
    .placeholder = По одному правилу в строке, например ||ads.example.com^ или example.com##.banner
settings-blocking-my-filters-save = Сохранить

## The section's Advanced switches

settings-blocking-page-rules = Скрывать элементы страниц и применять исправления для сайтов из списков
settings-blocking-trusted-scriptlets = Использовать доверенные скриптлеты из списков uBlock Origin и списков, которым вы доверяете

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Реклама
settings-blocking-category-trackers = Трекеры
settings-blocking-category-annoyances = Раздражающие элементы
settings-blocking-category-malware = Мошенничество и вредоносные программы
settings-blocking-category-fixes = Исправления для сайтов
settings-blocking-category-other = Другое

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Цифровые отпечатки
settings-fingerprinting-description = Снятие цифрового отпечатка — это способ, которым сайт узнаёт ваше устройство без кук: по таким сведениям, как размер экрана, шрифты и графика. Защита { -brand-short-name } делает ваше устройство похожим на устройства других людей и редко нарушает работу сайтов.
settings-fingerprinting-keywords = цифровой отпечаток отпечатки фингерпринтинг строгая fingerprinting rfp canvas webgl strict
settings-fingerprinting-windows-label = Защита от сборщиков цифровых отпечатков
settings-fingerprinting-windows-all = Во всех окнах
settings-fingerprinting-windows-private = Только в приватных окнах
settings-fingerprinting-windows-off = Отключена
settings-fingerprinting-strict-label = Строгая защита от сборщиков цифровых отпечатков
settings-fingerprinting-restore = Восстановить настройки { -brand-short-name } по умолчанию
settings-fingerprinting-restored = Настройки { -brand-short-name } по умолчанию восстановлены.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Некоторые настройки отличаются от настроек { -brand-short-name } по умолчанию
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Этот переключатель отличается от настройки { -brand-short-name } по умолчанию. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Включает все строгие настройки ({ $total }): они защищают вас сильнее, но могут нарушить работу большего числа сайтов.
settings-fingerprinting-strict-all = Включены все строгие настройки ({ $total }), и работа некоторых сайтов может нарушиться.
settings-fingerprinting-strict-some = Включено строгих настроек: { $on } из { $total }. Включите переключатель, чтобы использовать все строгие настройки.
settings-fingerprinting-strict-some-off-one = Включено строгих настроек: { $on } из { $total }. Отключена настройка «{ $name }». Включите переключатель, чтобы использовать все строгие настройки.
settings-fingerprinting-strict-some-off-two = Включено строгих настроек: { $on } из { $total }. Отключены настройки «{ $first }» и «{ $second }». Включите переключатель, чтобы использовать все строгие настройки.
settings-fingerprinting-strict-some-on-one = Включено строгих настроек: { $on } из { $total }. Включена только настройка «{ $name }». Включите переключатель, чтобы использовать все строгие настройки.
settings-fingerprinting-strict-some-on-two = Включено строгих настроек: { $on } из { $total }. Включены только настройки «{ $first }» и «{ $second }». Включите переключатель, чтобы использовать все строгие настройки.

## Privacy and protection: Tracking

settings-tracking-label = Отслеживание
settings-tracking-keywords = отслеживание слежка параметры запроса перенаправление реферер gpc global privacy control do not track dnt tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Убирать параметры отслеживания из адресов, которые вы открываете
settings-tracking-bounce = Блокировать отслеживание через перенаправления
settings-tracking-referrer-trim = Никогда не отправлять полный адрес страницы следующему сайту, на который вы переходите

## Privacy and protection: Data breach warnings

settings-breaches-label = Предупреждения об утечках данных
settings-breaches-keywords = утечка взлом слив breach pwned leak
settings-breaches-warn-label = Предупреждать о сайтах, на которых за последний год была утечка данных
settings-breaches-warn-description = { -brand-short-name } сверяет сайты со списком утечек Have I Been Pwned, который { -brand-short-name } загружает у Mozilla, только пока это предупреждение включено.

## History and data: Private windows

settings-private-label = Приватные окна
settings-private-keywords = приватное приватный просмотр уведомления загрузки всегда инкогнито private notifications downloads always private browsing mode
settings-private-always-label = Открывать каждое новое окно как приватное
settings-private-always-description = В приватных окнах есть ваше избранное, но нет ваших Workspace и пинов. Уже открытые окна не меняются.
settings-private-notifications-label = Разрешить сайтам отправлять уведомления из приватных окон
settings-private-notifications-description = Система показывает каждое уведомление вне приватного окна и хранит уведомление после закрытия окна.
settings-private-delete-downloads = Удалять файлы, скачанные в приватном окне, при закрытии этого окна

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Букмарклеты
settings-bookmarklets-keywords = букмарклет javascript избранное закладки bookmarklet favorites
settings-bookmarklets-run = Запускать букмарклеты из избранного

## Privacy and protection: Secure DNS

settings-dns-label = Защищённый DNS
settings-dns-description = Выберите, как { -brand-short-name } ищет адрес каждого сайта, который вы посещаете.
settings-dns-keywords = dns doh trr dns через https резолвер dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Резолвер
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Внутренние имена
settings-dns-exceptions-description = Эти домены всегда используют DNS вашей сети, как имена в домашней или рабочей сети.

# The three ways to look sites up, each with the line under it.
settings-dns-network = DNS вашей сети
settings-dns-network-description = Работает с внутренними именами, VPN и фильтрами на роутере. Ваша сеть видит, какие сайты вы ищете.
settings-dns-fallback = Зашифрованный, с запасным вариантом
settings-dns-fallback-description = Ищет сайты через резолвер ниже, а когда это не удаётся — через DNS вашей сети.
settings-dns-strict = Только зашифрованный
settings-dns-strict-description = Ищет сайты только через резолвер ниже. Если резолвер недоступен, сайты не загружаются.

## History and data: Cookies and site data

settings-cookies-label = Куки и данные сайтов
settings-cookies-keywords = куки cookie данные сайтов хранилище сторонние cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Куки
settings-cookies-allow-all = Разрешать все куки
settings-cookies-partition = Ограничивать куки каждого сайта этим сайтом
settings-cookies-block-trackers = Блокировать куки трекеров
settings-cookies-block-unvisited = Блокировать куки сайтов, которые вы не посещали
settings-cookies-block-other-sites = Блокировать куки других сайтов
settings-cookies-block-all = Блокировать все куки

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Никакой из этих
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Добавить расширение
settings-passwords-save = Сохранить
settings-passwords-adding = Добавление расширения менеджера паролей…
settings-passwords-install-failed = Не удалось установить расширение. { -brand-short-name } повторит попытку при следующем запуске.
settings-passwords-saved = Сохранено.
settings-passwords-failed = Не удалось сменить менеджер паролей.
settings-passwords-heading = Менеджер паролей
settings-passwords-lead = { -brand-short-name } не хранит пароли. Выберите свой менеджер паролей, и { -brand-short-name } добавит расширение этого менеджера паролей.

## Passwords: Security keys

settings-security-keys-heading = Ключи безопасности
settings-security-keys-lead = Задайте PIN-код аппаратного ключа безопасности, просматривайте и удаляйте хранящиеся на нём ключи доступа и добавляйте отпечатки пальцев.
settings-security-keys-open = Управление ключами безопасности

## About: Release candidates

settings-release-candidates-label = Релиз-кандидаты
settings-release-candidates-keywords = релиз-кандидат бета обновления release candidate beta updates
settings-release-candidates-receive-label = Получать обновления релиз-кандидатов
settings-release-candidates-receive-description = Пробуйте каждый выпуск до его выхода. Обычные выпуски приходят в любом случае.

## About: Advanced

settings-log-level-label = Уровень журнала диагностики
settings-log-level-keywords = журнал лог консоль отладка диагностика log console debug diagnostics
settings-log-level-choose = Выберите, сколько { -brand-short-name } записывает в консоль браузера
settings-log-level-off = Отключено
settings-log-level-error = Ошибки
settings-log-level-warn = Предупреждения
settings-log-level-info = Информация
settings-log-level-debug = Отладка
settings-log-level-all = Всё
settings-about-config-label = Расширенные настройки
settings-about-config-description = Неверное значение в about:config может нарушить работу { -brand-short-name }.
settings-about-config-keywords = about:config настройки параметры preferences
settings-about-config-open = Открыть about:config
settings-troubleshooting-label = Информация для решения проблем
settings-troubleshooting-description = Посмотрите сведения о { -brand-short-name } и этом устройстве, которыми можно поделиться при сообщении о проблеме.
settings-troubleshooting-keywords = about:support решение проблем поддержка диагностика troubleshooting support diagnostics
settings-troubleshooting-open = Открыть about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Страница
settings-console-page-tooltip = Сообщения от собственных скриптов страницы
settings-console-extensions = Расширения
settings-console-extensions-tooltip = Сообщения от расширений
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Сообщения от самого { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Показывать сообщения от одного расширения
settings-console-all-extensions = Все расширения
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Расширение { $id }
