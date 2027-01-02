# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Відкриті вкладки
launcher-section-favorites =
    .label = Закріплені сайти й обране
launcher-section-history =
    .label = Історія
launcher-section-suggestions =
    .label = Пошукові пропозиції

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Недавні вкладки

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Часто відвідувані сайти

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Недавні пошуки

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Калькулятор
launcher-section-convert =
    .label = Перетворення
launcher-section-date =
    .label = Дата
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Пошук
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Недавні обчислення

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, у Workspace “{ $workspace }”
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Команди { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Перейти до “{ $name }”
launcher-command-go-to-workspace-synonyms = workspace, воркспейс, простір, перемкнути, switch
launcher-command-go-to-workspace-description = Показати вкладки цього Workspace у цьому вікні
launcher-command-next-workspace = Наступний Workspace
launcher-command-next-workspace-synonyms = перемкнути workspace, вперед, далі, простір, воркспейс, switch workspace, space
launcher-command-next-workspace-description = Показати в цьому вікні наступний Workspace з вашого списку
launcher-command-previous-workspace = Попередній Workspace
launcher-command-previous-workspace-synonyms = перемкнути workspace, назад, простір, воркспейс, switch workspace, space
launcher-command-previous-workspace-description = Показати в цьому вікні попередній Workspace з вашого списку
launcher-command-new-workspace = Новий Workspace
launcher-command-new-workspace-synonyms = додати workspace, створити workspace, простір, воркспейс, add workspace, space
launcher-command-new-workspace-description = Почати порожній Workspace для нового набору вкладок
launcher-command-rename-workspace = Перейменувати Workspace
launcher-command-rename-workspace-synonyms = змінити workspace, назва, колір, емодзі, воркспейс, edit workspace, name, color, emoji
launcher-command-rename-workspace-description = Змінити назву, колір та емодзі цього Workspace
launcher-command-move-tab = Перемістити цю вкладку до…
launcher-command-move-tab-synonyms = надіслати вкладку, перенести, workspace, воркспейс, send tab
launcher-command-move-tab-description = Перенести поточну вкладку до іншого Workspace
launcher-command-rename-tab = Перейменувати цю вкладку
launcher-command-rename-tab-synonyms = назва, заголовок, мітка, name, title
launcher-command-rename-tab-description = Дати вкладці власну назву
launcher-command-remove-tab-name = Прибрати назву цієї вкладки
launcher-command-remove-tab-name-synonyms = стерти назву, скинути назву, скасувати перейменування, заголовок сторінки, clear name, reset name
launcher-command-remove-tab-name-description = Знову показувати на вкладці заголовок сторінки
launcher-command-pin = Закріпити цю вкладку
launcher-command-pin-synonyms = залишити, прикріпити, пін, pin, keep
launcher-command-pin-description = Закріпити вкладку над вашими вкладками в кожному Workspace
launcher-command-pin-here = Закріпити цю вкладку в цьому Workspace
launcher-command-pin-here-synonyms = залишити, прикріпити, лише тут, цей workspace, пін, pin, only here
launcher-command-pin-here-description = Закріпити вкладку над вашими вкладками лише в цьому Workspace
launcher-command-unpin = Перемістити цей закріплений сайт в обране
launcher-command-unpin-synonyms = відкріпити, прибрати закріплення, обране, unpin, favorite
launcher-command-unpin-description = Відкріпити сайт і залишити сторінку в обраному
launcher-command-add-favorite = Додати до обраного
launcher-command-add-favorite-synonyms = закладка, зірочка, обране, зберегти сторінку, bookmark, star, favorite
launcher-command-add-favorite-description = Зберегти сторінку у вашому обраному
launcher-command-manage-favorites = Керувати обраним
launcher-command-manage-favorites-synonyms = закладки, впорядкувати, змінити обране, бібліотека, bookmarks, favorites, library
launcher-command-manage-favorites-description = Переміщувати, перейменовувати й видаляти одразу багато елементів обраного
launcher-command-copy-address = Копіювати адресу
launcher-command-copy-address-synonyms = url, посилання, лінк, копіювати посилання, link, copy link
launcher-command-copy-address-description = Скопіювати адресу сторінки до буфера обміну
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Адресу скопійовано
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Адреси скопійовано
launcher-command-copy-clean-address = Копіювати чисту адресу
launcher-command-copy-clean-address-synonyms = url, посилання, лінк, копіювати посилання, чисте посилання, стеження, трекінг, link, copy link, clean link, tracking, utm
launcher-command-copy-clean-address-description = Скопіювати адресу сторінки без параметрів стеження
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Чисту адресу скопійовано
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Чисті адреси скопійовано
launcher-command-copy-markdown-link = Копіювати посилання Markdown
launcher-command-copy-markdown-link-synonyms = md, посилання, лінк, копіювати посилання, заголовок, link, copy link, title
launcher-command-copy-markdown-link-description = Скопіювати заголовок і адресу сторінки як посилання Markdown
launcher-command-unload-tab = Приспати цю вкладку
launcher-command-unload-tab-synonyms = вивантажити, пам'ять, звільнити, призупинити, сон, unload, memory, suspend, discard, sleep
launcher-command-unload-tab-description = Звільнити пам'ять вкладки, доки ви до неї не повернетеся
launcher-command-keep-tab-loaded = Не присипляти цю вкладку
launcher-command-keep-tab-loaded-synonyms = тримати завантаженою, ніколи не спати, пам'ять, фон, keep loaded, never sleep, memory, background
launcher-command-keep-tab-loaded-description = Заборонити { -brand-short-name } присипляти цю вкладку
launcher-command-let-tab-unload = Дозволити цій вкладці спати
launcher-command-let-tab-unload-synonyms = не присипляти, тримати завантаженою, сон, пам'ять, вивантажити, keep awake, sleep, memory, unload
launcher-command-let-tab-unload-description = Дозволити { -brand-short-name } присипляти цю вкладку, щоб заощадити пам'ять
launcher-command-duplicate = Дублювати вкладку
launcher-command-duplicate-synonyms = копіювати вкладку, клонувати, вкладка, copy tab, clone, tab
launcher-command-duplicate-description = Відкрити другу копію сторінки в новій вкладці
launcher-command-archive = Архівувати цю вкладку
launcher-command-archive-synonyms = відкласти, неактивна, пізніше, архів, put away, idle, later
launcher-command-archive-description = Перемістити вкладку в Історія › Архівовані вкладки
launcher-command-reopen-tab = Відновити закриту вкладку
launcher-command-reopen-tab-synonyms = скасувати закриття, відновити вкладку, закрита вкладка, undo close, restore tab, closed tab
launcher-command-reopen-tab-description = Повернути вкладку, яку ви закрили останньою
launcher-command-mute = Вимкнути звук вкладки
launcher-command-mute-synonyms = звук, аудіо, тиша, тихо, sound, audio, mute
launcher-command-mute-description = Вимкнути звук із цієї вкладки
launcher-command-unmute = Увімкнути звук вкладки
launcher-command-unmute-synonyms = звук, аудіо, sound, audio, unmute
launcher-command-unmute-description = Знову увімкнути звук вкладки
launcher-command-reader-view = Режим читання
launcher-command-reader-view-synonyms = читання, стаття, читати, reader, reading, article
launcher-command-reader-view-description = Показати статтю без решти сайту довкола
launcher-command-split-with = Розділити з…
launcher-command-split-with-synonyms = плитка, поруч, область, розділений екран, спліт, split, tile, side by side, pane, split view
launcher-command-split-with-description = Показати вкладку поруч з іншою вкладкою у Split
launcher-command-close-split = Закрити Split
launcher-command-close-split-synonyms = роз'єднати, завершити split, спліт, separate, unsplit, end split
launcher-command-close-split-description = Роз'єднати Split на окремі вкладки
launcher-command-swap-panes = Поміняти області місцями
launcher-command-swap-panes-synonyms = навпаки, перевернути, спліт, reverse, flip, split
launcher-command-swap-panes-description = Поміняти місцями дві вкладки Split
launcher-command-toggle-panel = Показати або приховати панель Workspace
launcher-command-toggle-panel-synonyms = бічна панель, панель, панель workspace, вкладки, sidebar, panel, workspace panel, tabs
launcher-command-toggle-panel-description = Показати або приховати список ваших вкладок збоку вікна
launcher-command-enter-full-screen = На весь екран
launcher-command-enter-full-screen-synonyms = повноекранний, презентація, fullscreen, presentation
launcher-command-enter-full-screen-description = Розгорнути вікно на весь екран
launcher-command-exit-full-screen = Вийти з повноекранного режиму
launcher-command-exit-full-screen-synonyms = повноекранний, вийти, відновити, fullscreen, leave, restore
launcher-command-exit-full-screen-description = Повернути вікну звичайний розмір
launcher-command-create-markup = Почати Markup
launcher-command-create-markup-synonyms = markup, розмітка, анотувати, позначки, виділити, нотатка, нотатки, коментар, завдання, відгук, annotate, mark up, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = Виділяти текст і додавати до цієї сторінки завдання та коментарі
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Посилання з нотатками Markup скопійовано
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = На цій сторінці забагато нотаток або відповідей, щоб ними поділитися
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } може поділитися щонайбільше такою кількістю з однієї сторінки: нотаток – { $notes }, відповідей – { $replies }.
launcher-command-exit-markup = Завершити Markup
launcher-command-exit-markup-synonyms = markup, розмітка, анотувати, готово, вийти, annotate, mark up, done, leave
launcher-command-exit-markup-description = Припинити додавати нотатки до цієї сторінки
launcher-command-enter-zero-g = Увімкнути Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, плаваюча панель адреси, занурення, без відволікань, фокус, скло, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = Приховати панель Workspace і розташувати панель адреси над сторінкою
launcher-command-exit-zero-g = Вимкнути Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, плаваюча панель адреси, вийти, відновити, панель інструментів, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = Повернути панель інструментів і панель Workspace такими, якими вони були до Zero-G
launcher-command-site-privacy = Приватність і безпека
launcher-command-site-privacy-synonyms = сайт, стеження, трекери, дозволи, щит, захист, site, trackers, permissions, shield, protections
launcher-command-site-privacy-description = Переглянути, що { -brand-short-name } блокує на сайті, і змінити захист для сайту
launcher-command-site-settings = Налаштування сайту
launcher-command-site-settings-synonyms = дозволи, камера, мікрофон, розташування, сповіщення, медіа, автовідтворення, javascript, permissions, camera, microphone, location, notifications, media, autoplay
launcher-command-site-settings-description = Вибрати, що сайт може використовувати, наприклад камеру і ваше розташування
launcher-command-style-site = Colorshift для цього сайту
launcher-command-style-site-synonyms = colorshift, стиль, кольори, темний режим, шрифт, тема, вигляд, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = Змінити кольори і шрифти сайту
launcher-command-clear-site-data = Стерти дані сайту
launcher-command-clear-site-data-synonyms = cookie, куки, вийти, забути сайт, cookies, sign out, forget site
launcher-command-clear-site-data-description = Видалити файли cookie і збережені дані сайту
launcher-command-block-javascript = Блокувати JavaScript
launcher-command-block-javascript-description = Заборонити виконання скриптів на сайті
launcher-command-allow-javascript = Дозволити JavaScript
launcher-command-allow-javascript-description = Знову дозволити виконання скриптів на сайті
launcher-command-javascript-synonyms = js, скрипти, сценарії, scripts, javascript
launcher-command-give-back = Повернути Workspace
launcher-command-give-back-synonyms = агент, повернути керування, agent, return control
launcher-command-give-back-description = Повернути Workspace агентові, у якого ви перебрали керування
launcher-command-agent-settings = Налаштування доступу агентів
launcher-command-agent-settings-synonyms = агенти, mcp, під'єднання, ші, agents, pairing
launcher-command-agent-settings-description = Увімкнути доступ агентів, під'єднати програми ШІ та вибрати, що може робити кожен під'єднаний агент
launcher-command-settings-general = Загальні налаштування
launcher-command-settings-general-description = Зробити { -brand-short-name } типовим браузером, змінити домівку, мови та швидкодію
launcher-command-settings-appearance = Налаштування вигляду
launcher-command-settings-appearance-description = Змінити тему, компонування вікна, панель адреси, масштаб, шрифти і контраст
launcher-command-settings-tabs = Налаштування вкладок
launcher-command-settings-tabs-description = Змінити, коли архівуються неактивні вкладки і як ви перемикаєтеся між вкладками
launcher-command-settings-links = Налаштування посилань
launcher-command-settings-links-description = Вибрати, де відкриваються посилання з інших програм і на сторінках
launcher-command-settings-search = Налаштування пошуку і Launcher
launcher-command-settings-search-description = Вибрати пошукову систему і те, що пропонує Launcher
launcher-command-settings-downloads = Налаштування завантажень
launcher-command-settings-downloads-description = Вибрати, куди зберігаються файли і чим відкривається кожен тип файлів
launcher-command-settings-privacy = Налаштування приватності й захисту
launcher-command-settings-privacy-description = Змінити блокування реклами та елементів стеження, захист від зчитування цифрового відбитка і захищені з'єднання
launcher-command-settings-history = Налаштування історії та даних
launcher-command-settings-history-description = Вибрати, що запам'ятовує { -brand-short-name }, і стерти файли cookie та дані сайтів
launcher-command-settings-passwords = Налаштування паролів
launcher-command-settings-passwords-description = Вибрати менеджер паролів і керувати ключами безпеки
launcher-command-settings-sites = Налаштування сайтів
launcher-command-settings-sites-description = Переглянути і змінити, що може використовувати кожен сайт
launcher-command-settings-sync = Налаштування синхронізації і пристроїв
launcher-command-settings-sync-description = Синхронізувати ваші Workspace і переглянути ваші пристрої
launcher-command-settings-keyboard = Налаштування комбінацій клавіш
launcher-command-settings-keyboard-description = Переглянути і змінити комбінації клавіш { -brand-short-name }
launcher-command-settings-synonyms = параметри, опції, налаштування, preferences, options, settings
launcher-command-downloads = Завантаження
launcher-command-downloads-synonyms = файли, завантажене, files, downloaded, downloads
launcher-command-downloads-description = Переглянути файли, які ви завантажили
launcher-command-extensions = Розширення
launcher-command-extensions-synonyms = додатки, плагіни, add-ons, addons, plugins, extensions
launcher-command-extensions-description = Додавати, вилучати й налаштовувати розширення
launcher-command-new-peek = Нове вікно Peek
launcher-command-new-peek-synonyms = Peek, тимчасове, одноразове, пік, throwaway, temporary
launcher-command-new-peek-description = Відкрити порожнє вікно Peek для сторінки, яку ви не залишатимете у Workspace
launcher-command-private-window = Нове приватне вікно
launcher-command-private-window-synonyms = інкогніто, приватний перегляд, incognito, private browsing
launcher-command-private-window-description = Переглядати без збереження історії та файлів cookie після закриття вікна
launcher-command-print = Друкувати
launcher-command-print-synonyms = принтер, друк, printer, print
launcher-command-print-description = Надіслати сторінку на принтер
launcher-command-save-pdf = Зберегти як PDF
launcher-command-save-pdf-synonyms = pdf, експорт, export
launcher-command-save-pdf-description = Відкрити попередній перегляд друку, налаштований на збереження сторінки як PDF
launcher-command-screenshot = Зробити знімок екрана
launcher-command-screenshot-synonyms = знімок, скриншот, скріншот, capture, screen shot, screenshot
launcher-command-screenshot-description = Зберегти всю сторінку або її частину як зображення
launcher-command-translate = Перекласти текст
launcher-command-translate-synonyms = мова, переклад, language, translation
launcher-command-translate-description = Відкрити вкладку, що перекладає текст, який ви вводите або вставляєте
launcher-command-clear-history = Стерти історію
launcher-command-clear-history-synonyms = видалити історію, забути, кеш, cookie, куки, delete history, forget, cache, cookies
launcher-command-clear-history-description = Вибрати, яку історію, файли cookie та кеш видалити
launcher-command-restart = Перезапустити { -brand-short-name }
launcher-command-restart-synonyms = перезавантажити, перезапуск, reboot, relaunch, restart
launcher-command-restart-description = Закрити і знову відкрити { -brand-short-name } з вашими вкладками
launcher-command-inspect = Дослідити сторінку
launcher-command-inspect-synonyms = devtools, інструменти розробника, інспектор, developer tools, inspector
launcher-command-inspect-description = Відкрити інструменти розробника на сторінці
launcher-command-view-source = Програмний код сторінки
launcher-command-view-source-synonyms = код, джерело, вихідний код, html, source
launcher-command-view-source-description = Показати HTML сторінки
launcher-command-color-picker = Піпетка
launcher-command-color-picker-synonyms = колір, вибір кольору, піпетка, color, colour, eyedropper
launcher-command-color-picker-description = Вибрати колір із будь-якого місця сторінки
launcher-command-history = Історія
launcher-command-history-synonyms = відвідані, минулі сторінки, архів, visited, past pages, archive, history
launcher-command-history-description = Шукати серед сторінок, які ви відвідали

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Виберіть Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Виберіть вкладку
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Вкладки
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Поточний
launcher-choice-new-workspace = Новий Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Новий Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Назад
    .title = Назад

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Відкрити
launcher-hint-search = Шукати
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Відкрити в новій вкладці
launcher-hint-search-new-tab = Шукати в новій вкладці
launcher-hint-switch-tab = Перейти до вкладки
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Перейти до “{ $workspace }”
launcher-hint-pin = Перейти до закріпленого сайту
launcher-hint-favorite = Перейти до обраного
launcher-hint-run = Виконати
launcher-hint-choose = Вибрати
launcher-hint-move-here = Перемістити сюди
launcher-hint-split = Розділити
launcher-hint-create = Створити
# On the answer card, which Enter copies.
launcher-hint-copy = Копіювати
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Використати

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Вибрати
launcher-foot-open = Відкрити
launcher-foot-new-tab = Нова вкладка
launcher-foot-new-peek = Нове вікно Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Відкрити Workspace в новому вікні
launcher-foot-split = Розділити
launcher-foot-split-with-tab = Розділити з цією вкладкою
launcher-foot-remove = Вилучити
launcher-foot-runs-anywhere = Виконує цю команду звідусіль
launcher-foot-no-shortcut = Без комбінації клавіш
launcher-foot-opens-list = Відкриває список
launcher-foot-back = Назад
launcher-foot-close = Закрити
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Інші форми
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Недавні обчислення

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Копіювати
    .aria-label = Копіювати відповідь
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Скопійовано
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Допишіть вираз, щоб оновити відповідь

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Двійкове
launcher-answer-form-fraction = Дріб
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Округлено
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Наук.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Тижні
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Робочі дні

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Довжина
launcher-answer-kind-mass = Вага
launcher-answer-kind-speed = Швидкість
launcher-answer-kind-angle = Кут
launcher-answer-kind-force = Сила
launcher-answer-kind-temperature = Температура
launcher-answer-kind-timezone = Часовий пояс
launcher-answer-kind-data = Обсяг даних

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] день
        [few] дні
        [many] днів
       *[other] днів
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } тиждень
        [few] { $weeks } тижні
        [many] { $weeks } тижнів
       *[other] { $weeks } тижнів
    }, { $days ->
        [one] { $days } день
        [few] { $days } дні
        [many] { $days } днів
       *[other] { $days } днів
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, у Workspace агента “{ $agent }”
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Шукайте, перейдіть до вкладки або виконайте команду

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Відкрити Launcher
launcher-keys-new-tab = Відкрити в новій вкладці
launcher-keys-new-peek = Відкрити у вікні Peek
launcher-keys-split = Відкрити поруч із цією вкладкою у Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Порада: натисніть <kbd>{ $key }</kbd>, щоб шукати, перемикати вкладки або виконати команду.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Виберіть, що Launcher показує, поки ви вводите текст, і скільки рядків кожного розділу. Перетягніть рядок, щоб змінити порядок.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Кількість рядків: { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } надсилає те, що ви вводите, вашій типовій пошуковій системі.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Те, що вміє { -brand-short-name }, наприклад “Новий Workspace” або “Копіювати чисту адресу”.
# The switch under Search suggestions.
launcher-settings-private = Показувати пошукові пропозиції також у приватних вікнах
