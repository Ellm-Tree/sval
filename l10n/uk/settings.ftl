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
settings-page-title = Налаштування
# The name of the list of categories, said by a screen reader.
settings-page-nav = Налаштування
# The search field's name and the words in it while it is empty.
settings-page-search = Знайти в налаштуваннях
# The name of the button that opens the user's Sval Card.
settings-page-card = Ваша картка { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Немає відповідних налаштувань
settings-page-no-results-body = Перевірте написання або спробуйте інше слово.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Додатково

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Скасувати
# Adds the item typed into a row that adds to a list.
settings-ui-add = Додати
# Beside a line that says what just changed.
settings-ui-undo = Повернути
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } з { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Назад до розділу “{ $category }”

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Загальні
settings-pane-appearance = Вигляд
settings-pane-tabs = Вкладки
settings-pane-links = Посилання
settings-pane-search = Пошук і Launcher
settings-pane-downloads = Завантаження
settings-pane-privacy = Приватність і захист
settings-pane-browsing-data = Історія та дані
settings-pane-passwords = Паролі
settings-pane-sites = Сайти
settings-pane-extensions = Розширення
settings-pane-agents = Агенти
settings-pane-devices = Синхронізація і пристрої
settings-pane-keyboard = Комбінації клавіш
settings-pane-about = Про { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Історія

## Headings over a group of a category's sections

settings-heading-accessibility = Доступність
settings-heading-blocking = Блокування і стеження
settings-heading-connections = З'єднання
settings-heading-warnings = Попередження

## General: Default browser

settings-default-is = { -brand-short-name } – ваш типовий браузер.
settings-default-is-not = { -brand-short-name } не є вашим типовим браузером.
settings-default-keywords = типовий браузер перевірка за замовчуванням default browser check
settings-default-check-label = Перевіряти під час запуску { -brand-short-name }
settings-default-check-description = Якщо типовим став інший браузер, { -brand-short-name } запитає, чи повернути все назад.

## General: New tabs

settings-new-tabs-label = Нові вкладки
settings-new-tabs-description = Workspace без вкладок теж починається з нової вкладки.
settings-new-tabs-keywords = домівка домашня сторінка нова вкладка нове вікно порожня адреса home page homepage new tab new window blank address
settings-new-tabs-open-with = Нові вкладки відкривають
# The page Sval shows in a new tab.
settings-new-tabs-home = Домівку { -brand-short-name }
settings-new-tabs-blank = Порожню сторінку
settings-new-tabs-custom = Сторінку, яку ви вибираєте
settings-new-tabs-address = Адреса сторінки
settings-new-tabs-favorites = Показувати закріплені сайти на Домівці { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Підтвердження
settings-confirmations-keywords = вийти закрити попереджати підтвердити запитувати вкладки quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Запитувати перед виходом за допомогою { $key }
settings-confirmations-many-tabs = Запитувати перед відкриттям багатьох вкладок одночасно

## General: Sval's language, Website language and Spelling

settings-language-label = Мова { -brand-short-name }
settings-language-description = Мова меню, повідомлень і сповіщень { -brand-short-name }.
settings-language-preferred = Мова
settings-language-keywords = мова локаль переклад language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } завантажує мову { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } не зміг завантажити мову { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } не зміг завантажити інші мови.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Повторити спробу
settings-website-language-label = Мова вебсайтів
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Вебсайти, доступні кількома мовами, використовують першу мову з цього списку. Щоб вебсайти могли перейти на решту мов, увімкніть “Повідомляти сайтам усі ваші мови” в розділі Приватність і захист › Зчитування цифрового відбитка.
settings-website-language-keywords = мова локаль вебсайти сторінки language locale websites pages
settings-website-language-order = Мови за порядком
settings-website-language-add = Додати мову
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Додати мову
settings-website-language-add-placeholder = Пошук мов
settings-website-language-add-none = Мов не знайдено.
settings-spelling-label = Правопис
settings-spelling-keywords = правопис перевірка орфографії словник словники spell check dictionary dictionaries
settings-spelling-installed = Встановлені словники
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Постачається з { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Вилучити { $name }
settings-spelling-more = Отримати більше словників

## General: Media

settings-media-pip-label = Показувати на відео кнопку “Зображення в зображенні”
settings-media-pip-description = “Зображення в зображенні” відтворює відео в маленькому вікні, яке залишається поверх інших ваших вікон.
settings-media-pip-switching = Переносити відео, що відтворюється, у “Зображення в зображенні”, коли ви перемикаєте вкладки
settings-media-drm-label = Відтворювати відео із захистом від копіювання (DRM)
settings-media-drm-description = Сервісам потокового відео, таким як Netflix, потрібен DRM, щоб відтворювати відео. Коли ви вмикаєте DRM, { -brand-short-name } завантажує програму Widevine від Google.
settings-media-keys-label = Керувати відтворенням за допомогою медіаклавіш
settings-media-keys-description = Клавіші відтворення, паузи і пропуску на клавіатурі чи гарнітурі працюють у { -brand-short-name }, навіть коли ви в іншій програмі.

## Appearance: Theme

settings-theme-label = Тема
settings-theme-description = Виберіть світлу або темну тему для { -brand-short-name } і для вебсайтів, які мають темну версію.
settings-theme-follow-system = Як у системі
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Використовувати кольори теми Omarchy
settings-theme-omarchy-description = Вікна { -brand-short-name } починаються з тла вашої теми Omarchy і плавно переходять у колір кожного Workspace.
settings-theme-transparency-label = Показувати прозорість Workspace
settings-theme-transparency-description = Вимкніть цей параметр, щоб вікна, меню і діалоги { -brand-short-name } на цьому пристрої стали непрозорими, а { -brand-short-name } менше навантажував графічний чип.
settings-theme-manage = Керувати темами

## Appearance: Accessibility

settings-text-size-label = Розмір тексту
settings-text-size-description = Виберіть, наскільки великим буде текст у вікнах, меню і діалогах { -brand-short-name }. Розмір вебсайтів не зміниться.
settings-text-size-keywords = більший шрифт розмір тексту доступність bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Масштаб
settings-zoom-description = Вебсайти відкриваються в цьому масштабі.
settings-zoom-default = Типовий масштаб
settings-fonts-label = Шрифти
settings-fonts-description = Вебсайти використовують цей шрифт і розмір, коли не вибирають власних.
settings-fonts-font = Шрифт
settings-fonts-size = Розмір
settings-fonts-more = Інші налаштування шрифтів
settings-colors-label = Кольори і посилання
settings-colors-description = Для стабільнішого контрасту { -brand-short-name } може показувати кожен вебсайт у кольорах, які виберете ви.
settings-colors-replace = Замінювати кольори вебсайтів вашими
settings-colors-replace-auto = Лише коли система просить більше контрасту
settings-colors-replace-never = Ніколи
settings-colors-replace-always = Завжди
settings-colors-choose = Вибрати кольори…
settings-scrolling-label = Прокручування
settings-scrolling-keywords = плавне прокручування автопрокручування smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Використовувати автоматичне прокручування
settings-scrolling-autoscroll-description = Клацніть середньою кнопкою миші на сторінці, а потім рухайте вказівник, щоб прокручувати.
settings-keyboard-nav-label = Клавіатура на вебсторінках
settings-keyboard-nav-keywords = клавіша tab фокус курсор клавіші зі стрілками пошук під час введення tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = Пересуватися сторінками за допомогою текстового курсора
settings-keyboard-nav-caret-description = Клавіші зі стрілками пересувають курсор текстом сторінки, як у документі.
settings-keyboard-nav-find-typing = Шукати текст на сторінці, щойно ви почнете вводити

## Search and Launcher

settings-search-before-label = До введення тексту
settings-search-before-description = Виберіть, що Launcher показує разом із недавніми вкладками, перш ніж ви почнете вводити текст.
settings-search-before-keywords = панель адреси launcher порожній часто відвідувані сайти недавні address bar empty frequent sites recent
settings-search-before-frequent = Часто відвідувані сайти
settings-search-before-recent = Недавні пошуки
settings-search-engines-label = Пошукові системи
settings-search-engines-description = Щоб шукати в іншій пошуковій системі, введіть у Launcher її ключове слово, а потім запит.
settings-search-engines-keywords = типова пошукова система скорочення ключові слова default search engine shortcuts keywords
settings-search-engines-default = Типова пошукова система

## Downloads

settings-downloads-folder-label = Збереження завантажень
settings-downloads-folder-description = { -brand-short-name } зберігає завантаження в цій теці.
settings-downloads-always-ask = Запитувати, куди зберігати кожен файл
settings-file-types-label = Файли і програми
settings-file-types-description = Виберіть, що { -brand-short-name } робить із кожним типом файлів, а також із посиланнями, які відкривають іншу програму, наприклад з посиланнями електронної пошти.
settings-file-types-other = Для всіх інших типів файлів
settings-file-types-other-save = Зберегти файл
settings-file-types-other-ask = Запитувати, відкрити файл чи зберегти

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Захищені з'єднання
settings-https-description = Захищене з'єднання не дає іншим у вашій мережі читати чи змінювати сторінку. Запит перед завантаженням сайту без такого з'єднання називається HTTPS-режимом.
settings-https-ask = Запитувати перед завантаженням сайту без захищеного з'єднання
settings-https-ask-every-window = У кожному вікні
settings-https-ask-private = Лише в приватних вікнах
settings-https-ask-never = Ніколи
settings-https-ask-never-description = Для деяких сайтів { -brand-short-name } однаково використовує захищене з'єднання.
settings-https-exceptions = Сайти, яким дозволено завантажуватися без захищеного з'єднання
settings-dangerous-label = Небезпечні сайти і завантаження
settings-dangerous-description = { -brand-short-name } звіряє сайти і завантаження зі списками відомих шахрайств і шкідливих програм.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Якщо щось із цього вимкнено, ви гірше захищені від шахрайства, шкідливих сайтів і небезпечних завантажень.
settings-dangerous-sites = Блокувати небезпечні та шахрайські сайти
settings-dangerous-downloads = Блокувати небезпечні завантаження
settings-dangerous-uncommon = Попереджати про небажані та незвичні програми

## History and data: History

settings-history-label = Історія
settings-history-description = Виберіть, що { -brand-short-name } пам'ятає після закриття.
settings-history-remember = Пам'ятати історію
settings-history-custom = Пам'ятати лише те, що ви вибираєте
settings-history-never = Ніколи не пам'ятати історію
settings-history-never-description = { -brand-short-name } перестане зберігати сторінки, які ви відвідуєте, ваші завантаження і те, що ви вводите в поля пошуку та форми. Уже збережена історія залишиться, доки ви її не зітрете.
settings-history-choices-label = Що пам'ятає { -brand-short-name }
settings-history-choices-description = Виберіть, чи { -brand-short-name } зберігає історію переглядів, завантажень, пошуку і форм.

## Privacy and protection: Advanced

settings-certificates-label = Сертифікати
settings-certificates-description = Сертифікат підтверджує, що захищене з'єднання веде до справжнього вебсайту.
settings-certificates-third-party-label = Довіряти кореневим сертифікатам, встановленим на цьому пристрої
settings-certificates-third-party-description = Програми безпеки та роботодавці встановлюють власні сертифікати, щоб перевіряти захищені з'єднання.
settings-proxy-label = Проксі
settings-proxy-description = Проксі стоїть між { -brand-short-name } та інтернетом, наприклад проксі вашого роботодавця.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Встановлення оновлень
settings-help-label = Довідка
settings-help-docs = Документація { -brand-short-name }
settings-help-privacy = Політика приватності
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval на Reddit
settings-help-bluesky = { -brand-short-name } у Bluesky
settings-import-export-label = Імпорт та експорт
settings-import-export-description = Перенесіть свої вкладки, обране та історію з іншого браузера або заберіть їх до іншого браузера.

## General: Battery and performance

settings-battery-label = Акумулятор і швидкодія
settings-battery-keywords = заощадження заряду акумулятор батарея живлення енергія від мережі швидкодія апаратне прискорення battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = Вмикати заощадження заряду
settings-battery-saver-description = Заощадження заряду подовжує роботу від акумулятора. Поки заощадження заряду увімкнено, { -brand-short-name } малює менше кадрів на швидкому екрані, сповільнює вкладки у фоні та присипляє Workspace через 30 хвилин після того, як ви його залишили.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Коли цей пристрій працює від акумулятора
settings-battery-saver-always = Завжди
settings-battery-saver-never = Ніколи
settings-battery-acceleration-label = Використовувати апаратне прискорення
settings-battery-acceleration-description = { -brand-short-name } малює сторінки і відео за допомогою графічного чипа цього пристрою. Якщо сторінки мають дивний вигляд або відео смикається, вимкніть апаратне прискорення і перезапустіть { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Заощадження заряду увімкнено
settings-battery-notice-body = { -brand-short-name } малює менше кадрів на швидкому екрані, сповільнює вкладки у фоні та присипляє Workspace через 30 хвилин після того, як ви його залишили.
settings-battery-notice-settings = Налаштування заощадження заряду
settings-battery-notice-off = Поки що вимкнути

## Appearance: Workspace panel

settings-panel-label = Панель Workspace
settings-panel-description = Панель Workspace – це місце, де зберігаються ваші вкладки і групи.
settings-panel-keywords = панель бік ліворуч праворуч край закріплені сайти рядки panel side left right edge pins rows lines
settings-panel-side-label = Бік вікна
settings-panel-side-left = Ліворуч
settings-panel-side-right = Праворуч
settings-panel-side-failed = Не вдалося перемістити панель Workspace.
settings-panel-reveal-label = Показувати приховану панель Workspace біля краю вікна
settings-panel-reveal-description = Затримайте вказівник біля краю вікна, щоб повернути панель Workspace.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Затримавши вказівник біля краю, ви також можете дістатися мишею до панелі інструментів, поки панель Workspace прихована.
settings-panel-pins-rows = Скільки рядків закріплених сайтів показувати

## Appearance: Workspace switcher

settings-switcher-label = Перемикач Workspace
settings-switcher-description = Перемикач розташований угорі панелі Workspace і переносить вас з одного Workspace до іншого.
settings-switcher-keywords = перемикач смуга меню назви прокручування workspace воркспейс switcher strip menu names scroll workspaces
settings-switcher-show-as = Показувати ваші Workspace як
settings-switcher-menu = Меню
settings-switcher-menu-description = Кнопка, яка називає Workspace, у якому ви перебуваєте, і відкриває список ваших Workspace.
settings-switcher-strip = Смуга
settings-switcher-strip-description = Ряд з усіма вашими Workspace.
settings-switcher-names-label = Назви Workspace у смузі
settings-switcher-names-all = Кожен Workspace
settings-switcher-names-current = Лише поточний Workspace
settings-switcher-names-none = Жоден
settings-switcher-names-none-description = Наведіть вказівник на значок Workspace, щоб побачити його назву.
settings-switcher-name-place-label = Де розташована назва Workspace
settings-switcher-name-place-below = Під значком
settings-switcher-name-place-beside = Поруч зі значком
settings-switcher-wheel-label = Прокручування над смугою мишею або трекпадом
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Зсуває смугу
settings-switcher-wheel-switch = Перемикає Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Панель адреси і панель інструментів
settings-toolbar-keywords = адреса панель інструментів zero-g плаваюча на весь екран address toolbar floating full screen
settings-toolbar-place-label = Де розташовані панель адреси і панель інструментів
settings-toolbar-place-above = Угорі вікна
settings-toolbar-place-above-description = Панель адреси і кнопки панелі інструментів розташовані в ряд уздовж верху вікна.
settings-toolbar-place-panel = У панелі Workspace
settings-toolbar-place-panel-description = Панель адреси і кнопки панелі інструментів розташовані вгорі панелі Workspace, а сторінка займає всю висоту вікна.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Панель Workspace ховається, а панель адреси та елементи керування сайтом плавають у скляній смузі над верхом сторінки.
settings-toolbar-fullscreen-autohide = Приховувати панель інструментів у повноекранному режимі

## Appearance: Addresses in the address bar

settings-address-display-label = Адреси в панелі адреси
settings-address-display-keywords = адреса url домен шлях повна пошукові слова address domain path full search terms
settings-address-display-how-much = Яку частину адреси сторінки показувати
settings-address-display-domain = Назва сайту
settings-address-display-path = Сайт і шлях
settings-address-display-full = Повна адреса
settings-address-display-search-terms = На сторінці результатів пошуку показувати ваш запит замість адреси

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Кнопки панелі адреси
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Виберіть кнопки, які розташовані в панелі адреси на кожному сайті. Закріпити кнопку можна також із меню “Налаштування сайту”.
settings-address-pins-keywords = закріпити панель інструментів кнопки javascript snip вилучити markup colorshift чиста адреса pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Вмикає або вимикає JavaScript для сайту, на якому ви перебуваєте, а потім перезавантажує вкладку.
settings-address-pin-remove = Вилучити з цього сайту
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Вилучає частину сайту під час кожного відвідування, як правило в “Моїх фільтрах”.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Прибирає частину відкритої сторінки до перезавантаження.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Додавайте до сторінки завдання, коментарі та виділення і діліться ними.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Змінює для вас вигляд сайту, на якому ви перебуваєте.
settings-address-pin-clean-address = Копіювати чисту адресу
settings-address-pin-clean-address-description = Копіює адресу сторінки без кодів стеження, які сайти додають до посилань.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = У macOS увімкнено параметр “Зменшити прозорість”.
settings-transparency-system-windows = У Windows вимкнено параметр “Ефекти прозорості”.
settings-transparency-system-linux = У вашому стільничному середовищі увімкнено високий контраст.
settings-transparency-unsupported-windows = Для прозорості потрібна Windows 11 версії 22H2 або новіша.
settings-transparency-unsupported-linux = Прозорість не працює у вашому стільничному середовищі Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = Прозорість на цьому пристрої вимкнено.

## Tabs: Idle tabs

settings-archive-label = Неактивні вкладки
# "Archived Tabs" is a part of the History window.
settings-archive-description = Вкладки, якими ви не користувалися на жодному пристрої, залишають свій Workspace. Ці вкладки можна знайти в історії, у розділі “Архівовані вкладки”.
settings-archive-keywords = архів архівувати неактивні вкладки автозакриття невикористовувані групи split ніколи archive idle tabs auto close unused groups splits never
settings-archive-tabs = Архівувати неактивні вкладки у Workspace
# A menu of the four times below follows this label.
settings-archive-tabs-after = Вкладка стає неактивною через
settings-archive-tabs-after-12h = 12 годин
settings-archive-tabs-after-24h = 24 години
settings-archive-tabs-after-7d = 7 днів
settings-archive-tabs-after-30d = 30 днів
settings-archive-groups-label = Також архівувати вкладки в групах і Split
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Вкладка, для якої ви вибрали “Ніколи не архівувати”, залишається у своєму Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Зберігати архівовані вкладки
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } день
        [few] { $days } дні
        [many] { $days } днів
       *[other] { $days } днів
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Архівувати неактивні вікна Peek
# A menu of the four times below follows this label.
settings-archive-peeks-after = Вікно Peek стає неактивним через
settings-archive-peeks-after-hour = 1 годину
settings-archive-peeks-after-six-hours = 6 годин
settings-archive-peeks-after-day = 1 день
settings-archive-peeks-after-week = 1 тиждень

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = satellite feeds стрічки rss atom прочитані приховати дописи read hide posts
settings-feeds-hide-read = Приховувати прочитані дописи RSS

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Перемикання вкладок і Workspace
settings-tab-switching-keywords = попередній перегляд вкладки наведення ctrl tab недавні змахування workspace tab preview hover recent swipe workspaces
settings-tab-switching-preview-label = Показувати попередній перегляд, коли ви наводите вказівник на вкладку
settings-tab-switching-preview-description = Попередній перегляд також з'являється, коли ви переходите до вкладки за допомогою клавіатури.
settings-tab-switching-recent-label = { $keys } перемикає на недавно використані вкладки
settings-tab-switching-recent-description = Утримуйте першу клавішу і натискайте Tab ще раз, щоб іти далі назад. Коли цей параметр вимкнено, { $keys } переходить до наступної вкладки у Workspace.
settings-tab-switching-swipe-label = Змахувати вбік над панеллю Workspace, щоб перемикати Workspace
settings-tab-switching-swipe-description = Змахніть ліворуч чи праворуч двома пальцями або прокрутіть убік мишею, і кожен змах пересуне вікно на один Workspace. Щоб користуватися головним коліщатком миші, утримуйте Shift під час прокручування.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Команда
settings-keyboard-column-shortcut = Комбінація клавіш
settings-keyboard-column-actions = Дії
# The buttons beside a shortcut.
settings-keyboard-change = Змінити
settings-keyboard-cancel = Скасувати
settings-keyboard-clear = Стерти
settings-keyboard-reset = Скинути
# In a shortcut's place for a command that has none.
settings-keyboard-none = Немає
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Вимкнено
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Нова комбінація клавіш для “{ $command }”
settings-keyboard-new-shortcut-placeholder = Натисніть нову клавішу
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Нове клацання для “{ $command }”
settings-keyboard-new-click-placeholder = Утримуйте клавіші і клацніть тут
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Ця клавіша не підходить для комбінації

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Клацання середньою кнопкою відкриває нову вкладку
settings-keyboard-click-menu = { $click } відкриває контекстне меню
settings-keyboard-click-tab = { $click } відкриває нову вкладку
settings-keyboard-click-peek = { $click } відкриває вікно Peek
settings-keyboard-click-other = { $click } не може відкривати Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Перенести { $shortcut } на “{ $command }”?
settings-keyboard-conflict-body = { $shortcut } – комбінація клавіш для “{ $other }”, і ця команда залишиться без комбінації.
settings-keyboard-conflict-ok = Перенести комбінацію

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Скинути всі комбінації клавіш?
settings-keyboard-reset-all-body = Кожна комбінація клавіш, яку ви змінили, повернеться до типової в { -brand-short-name }.
settings-keyboard-reset-all-ok = Скинути всі
# The button that asks the question.
settings-keyboard-reset-all = Скинути всі комбінації клавіш
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Ці комбінації клавіш додають ваші розширення.

## Links: Links from other apps

settings-links-apps-label = Посилання з інших програм
settings-links-apps-keywords = peek зовнішні посилання попереджати перезавантаження ізольований архівувати неактивні external links warn reload isolated archive idle
settings-links-peek-label = Відкривати посилання з інших програм у вікні Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek відкривається в маленькому вікні поверх програми і не належить до жодного Workspace. Щоб залишити сторінку, відкрийте її у Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Посилання з інших програм відкриваються як нова вкладка в найближчому вікні.
settings-links-peek-warn-label = Попереджати, перш ніж сторінка у вікні Peek перезавантажиться
settings-links-peek-warn-description = Сторінка у вікні Peek мусить перезавантажитися, щоб відкритися у Workspace з іншими входами на сайти, наприклад в ізольованому Workspace. Сторінка втрачає те, що ви ввели, і вам, можливо, доведеться увійти знову.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Посилання на сторінках
settings-links-pages-keywords = quick peek закріплені сайти нова вкладка фон фокус pins new tab background focus
settings-links-quick-peek-label = Відкривати посилання в Quick Peek за допомогою { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Посилання відкривається поверх поточної вкладки, з її входами на сайти. Щоб змінити клацання, перейдіть у Налаштування › Комбінації клавіш.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Коли цей перемикач вимкнено, { $click } працює так, як і без { -brand-short-name }.
settings-links-pins-quick-peek = Відкривати посилання закріпленого сайту в Quick Peek, коли посилання веде на інший сайт або відкриває нову вкладку
settings-links-switch-to-new-tabs = Коли посилання відкривається в новій вкладці, переходити до нової вкладки

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Правило спрямовує посилання сайту з інших програм до Workspace, який ви вибираєте. Відповідне посилання відкривається у вікні Peek із входами цього Workspace, а кнопка у вікні Peek переносить сторінку до Workspace. Коли вікна Peek вимкнено або для правила увімкнено “Без вікна Peek”, посилання відкривається як нова вкладка у Workspace. { -brand-short-name } застосовує перше правило, яке підходить.
settings-links-rules-keywords = правила маршрутизація спрямувати workspace rules routing dock
settings-links-rules-empty-title = Правил ще немає
settings-links-rules-empty-body = Додайте правило, щоб спрямовувати посилання сайту з інших програм до Workspace.
# The name of the list of rules.
settings-links-rules-list = Правила за порядком
settings-links-rules-add = Додати правило

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Сайт
settings-links-rule-kind-contains = Адреса містить
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Перемістити правило { $number }, { $value }
settings-links-rule-edit = Змінити правило { $number }
settings-links-rule-edit-tooltip = Змінити правило
settings-links-rule-delete = Видалити правило { $number }
settings-links-rule-delete-tooltip = Видалити правило
settings-links-rule-deleted = Правило { $number }, { $rule }, видалено.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Це правило ніколи не застосовується.
settings-links-rule-never-applies-why = Правило { $number }, { $rule }, завжди спрацьовує першим.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Відкривається як вкладка
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Ізольовано: сайти тут не бачать входів з інших Workspace
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Немає Workspace
settings-links-rule-no-workspace-peek = Workspace цього правила видалено. Виберіть інший Workspace, інакше посилання відкриватимуться у вікні Peek.
settings-links-rule-no-workspace-tab = Workspace цього правила видалено. Виберіть інший Workspace, інакше посилання відкриватимуться як нова вкладка в найближчому вікні.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Сайт або частина адреси
settings-links-form-add-name = Додати правило
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Зіставляти за
settings-links-form-open-in = Відкривати в
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Виберіть Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (ізольований)
settings-links-rule-skip-peek = Без вікна Peek
settings-links-form-save = Зберегти
settings-links-form-hint-site = Введіть сайт, наприклад notion.so, або вставте адресу.
settings-links-form-hint-contains = Введіть частину адреси, наприклад github.com/acme.
settings-links-form-invalid-site = Введіть сайт, наприклад notion.so, або вставте адресу.
settings-links-form-invalid-contains = Використайте щонайменше 3 символи без пробілів.
settings-links-form-duplicate = Правило { $number } вже стосується { $rule }.
settings-links-form-needs-workspace = Виберіть Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Коли інша програма відкриває посилання на { $value } або на піддомен { $value }, { -brand-short-name } відкриває сторінку у вікні Peek із входами Workspace “{ $workspace }”.
settings-links-form-preview-site-tab = Коли інша програма відкриває посилання на { $value } або на піддомен { $value }, { -brand-short-name } відкриває сторінку як нову вкладку у Workspace “{ $workspace }”.
settings-links-form-preview-site-skip = Коли інша програма відкриває посилання на { $value } або на піддомен { $value }, { -brand-short-name } відкриває сторінку як нову вкладку у Workspace “{ $workspace }”, оминаючи звичне вікно Peek.
settings-links-form-preview-contains-peek = Коли інша програма відкриває посилання, адреса якого містить “{ $value }”, { -brand-short-name } відкриває сторінку у вікні Peek із входами Workspace “{ $workspace }”.
settings-links-form-preview-contains-tab = Коли інша програма відкриває посилання, адреса якого містить “{ $value }”, { -brand-short-name } відкриває сторінку як нову вкладку у Workspace “{ $workspace }”.
settings-links-form-preview-contains-skip = Коли інша програма відкриває посилання, адреса якого містить “{ $value }”, { -brand-short-name } відкриває сторінку як нову вкладку у Workspace “{ $workspace }”, оминаючи звичне вікно Peek.
settings-links-form-isolated = Workspace “{ $workspace }” ізольований.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Правило { $number }, { $rule }, завжди спрацьовує першим, тож це правило ніколи не застосовуватиметься. Ви однаково можете зберегти це правило, а потім перетягнути його вище правила { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [1] Після цього правило { $numbers } ніколи не застосовуватиметься.
       *[other] Після цього правила { $numbers } ніколи не застосовуватимуться.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } і { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Правило { $number } додано.
settings-links-form-saved = Правило { $number } збережено.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Збережено.
settings-kagi-link-not-set = Не задано.
settings-kagi-link-refused = Це не Session Link від Kagi. Скопіюйте посилання з Kagi ще раз.
settings-kagi-signed-in = Ви увійшли до Kagi.
settings-kagi-sign-in-opened = Увійдіть до Kagi у вікні, що відкрилося.
settings-kagi-sign-in = Увійти до Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Перевірити ще раз
settings-kagi-link-lead = Якщо ваш тариф Kagi не має Privacy Pass, вставте свій Session Link, щоб шукати в приватних вікнах.
settings-kagi-link-label = Session Link від Kagi
settings-kagi-link-save = Зберегти
settings-kagi-link-clear = Стерти

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Приватні вікна: вхід через Privacy Pass. Залишився { $count } пошук.
        [few] Приватні вікна: вхід через Privacy Pass. Залишилося { $count } пошуки.
        [many] Приватні вікна: вхід через Privacy Pass. Залишилося { $count } пошуків.
       *[other] Приватні вікна: вхід через Privacy Pass. Залишилося { $count } пошуків.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Приватні вікна: ви використали пошуки Privacy Pass на цей місяць. Лічильник оновиться { $date }.
settings-kagi-private-unsupported-link = Ваш тариф Kagi не містить Privacy Pass, тому приватні вікна використовують ваш Session Link.
settings-kagi-private-unsupported = Ваш тариф Kagi не містить Privacy Pass, тому в приватних вікнах вхід не виконано.
settings-kagi-private-link = Приватні вікна використовують ваш Session Link.
settings-kagi-private-waiting = Приватні вікна увійдуть, щойно Kagi надішле пошуки Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Приватні вікна входять до Kagi через Privacy Pass, а Kagi дозволяє певну кількість пошуків щомісяця. Лічильник оновиться { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Пошуки Kagi використано
settings-kagi-tokens-heading = Приватні пошуки Kagi на цей місяць використано
settings-kagi-tokens-allowance = Приватні вікна входять до Kagi через Privacy Pass, а Kagi дозволяє певну кількість пошуків щомісяця.
settings-kagi-tokens-normal = Звичайні вікна й далі шукають у Kagi як завжди.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Блокування реклами та елементів стеження
settings-blocking-description = { -brand-short-name } блокує рекламу та елементи стеження, які переслідують вас від сайту до сайту. Зміни починають діяти під час наступного завантаження сторінки.
settings-blocking-keywords = реклама блокування реклами елементи стеження трекери списки фільтрів ublock дозволені домени ads adblock trackers filter lists allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Без блокування
settings-blocking-level-off-description = Блокування реклами та елементів стеження в { -brand-short-name } вимкнено.
settings-blocking-level-balanced = Збалансоване блокування
settings-blocking-level-balanced-description = Блокує рекламу та елементи стеження і рідко порушує роботу сайту.
settings-blocking-level-strict = Суворе блокування
settings-blocking-level-strict-description = Блокує більше, зокрема кнопки соцмереж і шахрайські сайти. Деякі сайти можуть не працювати.
settings-blocking-level-custom = Власне
settings-blocking-level-custom-description = Ви вибираєте, які списки реклами та елементів стеження блокує { -brand-short-name }, і можете додати свої.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Рівень блокування
settings-blocking-level-option-off = Вимкнено
settings-blocking-level-option-balanced = Збалансоване
settings-blocking-level-option-strict = Суворе
settings-blocking-level-option-custom = Власне

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Тепер вибрано “Власне”, за основу взято списки рівня “{ $level }”.
settings-blocking-now-custom-added = Тепер вибрано “Власне”, за основу взято списки рівня “{ $level }”. Додано { $host }.
settings-blocking-list-added = Додано { $host }.
settings-blocking-change-failed = Не вдалося змінити блокування.
settings-blocking-switched = Вибрано рівень “{ $level }”.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Перейти на “{ $level }”?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Списки рівня “{ $level }” замінять ваш власний набір.
        [1] Списки рівня “{ $level }” замінять ваш власний набір. Список, який ви додали, буде вилучено.
        [one] Списки рівня “{ $level }” замінять ваш власний набір. { $added } список, який ви додали, буде вилучено.
        [few] Списки рівня “{ $level }” замінять ваш власний набір. { $added } списки, які ви додали, буде вилучено.
       *[other] Списки рівня “{ $level }” замінять ваш власний набір. { $added } списків, які ви додали, буде вилучено.
    }
settings-blocking-leave-custom-ok = Використати “{ $level }”

## The filter lists, shown under Custom

settings-blocking-lists-heading = Списки фільтрів
settings-blocking-lists-add = Додати список
settings-blocking-lists-empty-title = Списків ще немає
settings-blocking-lists-empty-body = Нічого не блокується, доки ви не додасте список за його адресою.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Додано вами
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Сьогодні не вдалося завантажити цей список. { -brand-short-name } використовує копію, якій { $days } день.
        [few] Сьогодні не вдалося завантажити цей список. { -brand-short-name } використовує копію, якій { $days } дні.
        [many] Сьогодні не вдалося завантажити цей список. { -brand-short-name } використовує копію, якій { $days } днів.
       *[other] Сьогодні не вдалося завантажити цей список. { -brand-short-name } використовує копію, якій { $days } днів.
    }
settings-blocking-list-never-loaded = Не вдалося завантажити цей список. Із цього списку ще нічого не блокується.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Ви додали цей список на іншому пристрої. { -brand-short-name } завантажить список сюди, щойно ви це дозволите.
settings-blocking-list-allow = Дозволити на цьому пристрої
settings-blocking-list-trusted-elsewhere = Ви довірилися цьому списку на іншому пристрої. Довіртеся списку й тут, щоб він міг виконувати довірені скриптлети на цьому пристрої.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Довіряти цьому списку
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Довіряти цьому списку: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Вилучити { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } вилучено.

## Adding a list by its address

settings-blocking-add-list-label = Адреса списку
settings-blocking-add-list-name = Додати список фільтрів
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Що блокує список
settings-blocking-add-list-empty = Вставте адресу списку фільтрів.
settings-blocking-add-list-not-https = Введіть адресу списку, що починається з https://.
settings-blocking-add-list-known = { -brand-short-name } уже знає цей список. Увімкніть список нижче.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } отримує список за цією адресою, називає його за заголовком і підтримує в актуальному стані. Список потрапляє до категорії “{ $category }”.
settings-blocking-add-list-failed = Ця адреса не є списком, який { -brand-short-name } може додати.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Довіряти “{ $name }”?
settings-blocking-trust-warning = Тоді видавець списку зможе встановлювати файли cookie, натискати кнопки і переписувати відповіді на будь-якому сайті.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Тоді “Мої фільтри” зможуть встановлювати файли cookie, натискати кнопки і переписувати відповіді на будь-якому сайті.
settings-blocking-trust-ok-filters = Довіряти фільтрам
settings-blocking-trust-ok-list = Довіряти списку
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Поки ви відповідали, “Мої фільтри” змінилися на іншому пристрої. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Дозволити “{ $name }” і довіряти цьому списку?
settings-blocking-allow-body = Цьому списку довіряють на іншому пристрої. { settings-blocking-trust-warning } Якщо ви дозволите список без довіри, він втратить довіру на кожному пристрої.
settings-blocking-allow-ok = Дозволити і довіряти
settings-blocking-allow-untrusted = Дозволити без довіри

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Дозволені домени
settings-blocking-allowed-add = Додати домен
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } пропускає все з доменів цього списку, хоч на якому сайті ви перебуваєте. Щоб вимкнути блокування для одного сайту, перейдіть у Налаштування › Сайти і відкрийте цей сайт.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Блокування вимкнено, тому дозволені домени зараз ні на що не впливають. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Дозволених доменів ще немає
settings-blocking-allowed-empty-body = Додайте домен, коли блокування ламає щось потрібне сайтові.
settings-blocking-allowed-remove = Вилучити { $domain }
settings-blocking-allowed-removed = { $domain } вилучено. Списки знову можуть блокувати { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Щойно додано
settings-blocking-allowed-add-label = Домен
settings-blocking-allowed-add-name = Додати дозволений домен
settings-blocking-allowed-add-preview = { -brand-short-name } ніколи не блокує запити до цього домену чи будь-якої адреси під ним.
settings-blocking-allowed-add-empty = Введіть домен або вставте адресу.
settings-blocking-allowed-add-invalid = Введіть домен, наприклад cdn.example.com.
settings-blocking-allowed-already = { $domain } уже дозволено.
settings-blocking-allowed-added = { $domain } дозволено.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Мої фільтри
settings-blocking-my-filters-trusted = Дозволити “Моїм фільтрам” використовувати довірені скриптлети
settings-blocking-my-filters-note = Пишіть тут власні правила, по одному в рядку, у синтаксисі uBlock Origin. { -brand-short-name } застосовує ваші правила разом зі списками.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Блокування вимкнено, тому “Мої фільтри” зараз ні на що не впливають. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Ваші правила змінилися на іншому пристрої, тому знову довіртеся “Моїм фільтрам” тут, щоб ваші правила могли виконувати довірені скриптлети.
settings-blocking-my-filters-note-off-changed = Блокування вимкнено, тому “Мої фільтри” зараз ні на що не впливають. { settings-blocking-my-filters-note } Ваші правила змінилися на іншому пристрої, тому знову довіртеся “Моїм фільтрам” тут, щоб ваші правила могли виконувати довірені скриптлети.
settings-blocking-my-filters-too-long = Ці фільтри задовгі, щоб їх зберегти.
settings-blocking-my-filters-not-text = Фільтри можуть містити лише звичайний текст.
settings-blocking-my-filters-saved = Збережено.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Мої фільтри
    .placeholder = По одному правилу в рядку, наприклад ||ads.example.com^ або example.com##.banner
settings-blocking-my-filters-save = Зберегти

## The section's Advanced switches

settings-blocking-page-rules = Приховувати елементи сторінок і застосовувати виправлення сайтів зі списків
settings-blocking-trusted-scriptlets = Використовувати довірені скриптлети зі списків uBlock Origin і списків, яким ви довіряєте

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Реклама
settings-blocking-category-trackers = Елементи стеження
settings-blocking-category-annoyances = Надокучливі елементи
settings-blocking-category-malware = Шахрайство і зловмисні програми
settings-blocking-category-fixes = Виправлення сайтів
settings-blocking-category-other = Інше

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Зчитування цифрового відбитка
settings-fingerprinting-description = Зчитування цифрового відбитка – це спосіб, яким сайт розпізнає ваш пристрій без файлів cookie, за такими деталями, як розмір екрана, шрифти і графіка. Завдяки захисту { -brand-short-name } ваш пристрій схожий на пристрої інших людей, а робота сайтів порушується рідко.
settings-fingerprinting-keywords = цифровий відбиток зчитування відбитка фінгерпринтинг fingerprinting rfp canvas webgl strict
settings-fingerprinting-windows-label = Захист від зчитування відбитка
settings-fingerprinting-windows-all = У кожному вікні
settings-fingerprinting-windows-private = Лише в приватних вікнах
settings-fingerprinting-windows-off = Вимкнено
settings-fingerprinting-strict-label = Суворий захист від зчитування відбитка
settings-fingerprinting-restore = Відновити типові налаштування { -brand-short-name }
settings-fingerprinting-restored = Типові налаштування { -brand-short-name } відновлено.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Деякі параметри відрізняються від типових у { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Цей перемикач відрізняється від типового в { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Вмикає всі суворі параметри ({ $total }), які захищають вас краще, але можуть порушити роботу більшої кількості сайтів.
settings-fingerprinting-strict-all = Усі суворі параметри ({ $total }) увімкнено, і деякі сайти можуть не працювати.
settings-fingerprinting-strict-some = Увімкнено суворих параметрів: { $on } з { $total }. Увімкніть перемикач, щоб використовувати всі суворі параметри.
settings-fingerprinting-strict-some-off-one = Увімкнено суворих параметрів: { $on } з { $total }. Вимкнено “{ $name }”. Увімкніть перемикач, щоб використовувати всі суворі параметри.
settings-fingerprinting-strict-some-off-two = Увімкнено суворих параметрів: { $on } з { $total }. Вимкнено “{ $first }” і “{ $second }”. Увімкніть перемикач, щоб використовувати всі суворі параметри.
settings-fingerprinting-strict-some-on-one = Увімкнено суворих параметрів: { $on } з { $total }. Увімкнено лише “{ $name }”. Увімкніть перемикач, щоб використовувати всі суворі параметри.
settings-fingerprinting-strict-some-on-two = Увімкнено суворих параметрів: { $on } з { $total }. Увімкнено лише “{ $first }” і “{ $second }”. Увімкніть перемикач, щоб використовувати всі суворі параметри.

## Privacy and protection: Tracking

settings-tracking-label = Стеження
settings-tracking-keywords = gpc global privacy control do not track dnt стеження відстеження параметри запиту переспрямування реферер tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Вилучати параметри стеження з адрес, які ви відкриваєте
settings-tracking-bounce = Блокувати стеження через переспрямування
settings-tracking-referrer-trim = Ніколи не надсилати повну адресу сторінки наступному сайту, на який ви переходите

## Privacy and protection: Data breach warnings

settings-breaches-label = Попередження про витоки даних
settings-breaches-keywords = витік даних злам breach pwned leak
settings-breaches-warn-label = Попереджати про сайти, на яких за останній рік стався витік даних
settings-breaches-warn-description = { -brand-short-name } звіряє сайти зі списком витоків Have I Been Pwned, який { -brand-short-name } завантажує від Mozilla, лише поки це попередження увімкнено.

## History and data: Private windows

settings-private-label = Приватні вікна
settings-private-keywords = приватне сповіщення завантаження завжди режим приватного перегляду private notifications downloads always private browsing mode
settings-private-always-label = Відкривати кожне нове вікно як приватне
settings-private-always-description = У приватних вікнах є ваше обране, але немає ваших Workspace і закріплених сайтів. Уже відкриті вікна не змінюються.
settings-private-notifications-label = Дозволити вебсайтам надсилати сповіщення з приватних вікон
settings-private-notifications-description = Система показує кожне сповіщення поза приватним вікном і зберігає сповіщення після закриття вікна.
settings-private-delete-downloads = Видаляти файли, завантажені в приватному вікні, коли вікно закривається

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Букмарклети
settings-bookmarklets-keywords = букмарклет закладка обране bookmarklet javascript favorites
settings-bookmarklets-run = Запускати букмарклети з обраного

## Privacy and protection: Secure DNS

settings-dns-label = Захищений DNS
settings-dns-description = Виберіть, як { -brand-short-name } шукає адресу кожного сайту, який ви відвідуєте.
settings-dns-keywords = dns doh trr dns через https резолвер dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Резолвер
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Внутрішні назви
settings-dns-exceptions-description = Ці домени завжди використовують DNS вашої мережі, як-от назви в домашній чи робочій мережі.

# The three ways to look sites up, each with the line under it.
settings-dns-network = DNS вашої мережі
settings-dns-network-description = Працює з внутрішніми назвами, VPN і фільтрами маршрутизатора. Ваша мережа може бачити, які сайти ви шукаєте.
settings-dns-fallback = Зашифрований, із запасним варіантом
settings-dns-fallback-description = Шукає сайти через резолвер нижче, а коли це не вдається – через DNS вашої мережі.
settings-dns-strict = Лише зашифрований
settings-dns-strict-description = Шукає сайти лише через резолвер нижче. Якщо резолвер недоступний, сайти не завантажуються.

## History and data: Cookies and site data

settings-cookies-label = Файли cookie та дані сайтів
settings-cookies-keywords = cookie куки дані сайтів сховище сторонні cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Файли cookie
settings-cookies-allow-all = Дозволяти всі файли cookie
settings-cookies-partition = Тримати файли cookie кожного сайту лише в межах цього сайту
settings-cookies-block-trackers = Блокувати файли cookie від елементів стеження
settings-cookies-block-unvisited = Блокувати файли cookie від сайтів, яких ви не відвідували
settings-cookies-block-other-sites = Блокувати файли cookie від інших сайтів
settings-cookies-block-all = Блокувати всі файли cookie

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Жоден із цих
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Додати розширення
settings-passwords-save = Зберегти
settings-passwords-adding = Додавання розширення менеджера паролів…
settings-passwords-install-failed = Не вдалося встановити розширення. { -brand-short-name } спробує ще раз під час наступного запуску.
settings-passwords-saved = Збережено.
settings-passwords-failed = Не вдалося змінити менеджер паролів.
settings-passwords-heading = Менеджер паролів
settings-passwords-lead = { -brand-short-name } не зберігає паролі. Виберіть свій менеджер паролів, і { -brand-short-name } додасть розширення цього менеджера паролів.

## Passwords: Security keys

settings-security-keys-heading = Ключі безпеки
settings-security-keys-lead = Задайте PIN-код апаратного ключа безпеки, перегляньте і вилучіть ключі доступу, які він зберігає, та додайте відбитки пальців.
settings-security-keys-open = Керувати ключами безпеки

## About: Release candidates

settings-release-candidates-label = Реліз-кандидати
settings-release-candidates-keywords = реліз-кандидат бета оновлення release candidate beta updates
settings-release-candidates-receive-label = Отримувати оновлення реліз-кандидатів
settings-release-candidates-receive-description = Спробуйте кожен випуск до його виходу. Звичайні випуски надходитимуть у будь-якому разі.

## About: Advanced

settings-log-level-label = Рівень журналу діагностики
settings-log-level-keywords = журнал консоль налагодження діагностика log console debug diagnostics
settings-log-level-choose = Виберіть, скільки { -brand-short-name } записує в консоль браузера
settings-log-level-off = Вимкнено
settings-log-level-error = Помилки
settings-log-level-warn = Попередження
settings-log-level-info = Інформація
settings-log-level-debug = Налагодження
settings-log-level-all = Усе
settings-about-config-label = Розширені налаштування
settings-about-config-description = Неправильне значення в about:config може порушити роботу { -brand-short-name }.
settings-about-config-keywords = about:config налаштування параметри preferences
settings-about-config-open = Відкрити about:config
settings-troubleshooting-label = Інформація для усунення проблем
settings-troubleshooting-description = Перегляньте відомості про { -brand-short-name } і цей пристрій, якими можна поділитися, коли ви повідомляєте про проблему.
settings-troubleshooting-keywords = about:support усунення проблем підтримка діагностика troubleshooting support diagnostics
settings-troubleshooting-open = Відкрити about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Сторінка
settings-console-page-tooltip = Повідомлення від власних скриптів сторінки
settings-console-extensions = Розширення
settings-console-extensions-tooltip = Повідомлення від розширень
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Повідомлення від самого { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Показати повідомлення від одного розширення
settings-console-all-extensions = Усі розширення
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Розширення { $id }
