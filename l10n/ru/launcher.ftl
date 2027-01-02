# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Открытые вкладки
launcher-section-favorites =
    .label = Пины и избранное
launcher-section-history =
    .label = Журнал
launcher-section-suggestions =
    .label = Поисковые предложения

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Недавние вкладки

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Часто посещаемые сайты

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Недавние запросы

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Калькулятор
launcher-section-convert =
    .label = Перевод единиц
launcher-section-date =
    .label = Дата
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Поиск
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Недавние вычисления

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, Workspace «{ $workspace }»
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Команды { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Перейти в «{ $name }»
launcher-command-go-to-workspace-synonyms = workspace, воркспейс, пространство, переключить, перейти, switch
launcher-command-go-to-workspace-description = Показать вкладки этого Workspace в этом окне
launcher-command-next-workspace = Следующий Workspace
launcher-command-next-workspace-synonyms = переключить workspace, воркспейс, пространство, вперёд, дальше, switch workspace, space
launcher-command-next-workspace-description = Показать в этом окне следующий Workspace из вашего списка
launcher-command-previous-workspace = Предыдущий Workspace
launcher-command-previous-workspace-synonyms = переключить workspace, воркспейс, пространство, назад, switch workspace, space
launcher-command-previous-workspace-description = Показать в этом окне предыдущий Workspace из вашего списка
launcher-command-new-workspace = Новый Workspace
launcher-command-new-workspace-synonyms = добавить workspace, создать workspace, воркспейс, пространство, add workspace, create workspace, space
launcher-command-new-workspace-description = Начать пустой Workspace для нового набора вкладок
launcher-command-rename-workspace = Переименовать Workspace
launcher-command-rename-workspace-synonyms = изменить workspace, воркспейс, имя, название, цвет, эмодзи, edit workspace, name, color, emoji
launcher-command-rename-workspace-description = Изменить имя, цвет и эмодзи этого Workspace
launcher-command-move-tab = Переместить эту вкладку в…
launcher-command-move-tab-synonyms = отправить вкладку, перенести, workspace, воркспейс, send tab
launcher-command-move-tab-description = Отправить текущую вкладку в другой Workspace
launcher-command-rename-tab = Переименовать эту вкладку
launcher-command-rename-tab-synonyms = имя, название, заголовок, метка, name, title, label
launcher-command-rename-tab-description = Дать вкладке своё имя
launcher-command-remove-tab-name = Убрать имя этой вкладки
launcher-command-remove-tab-name-synonyms = очистить имя, сбросить имя, отменить переименование, заголовок страницы, clear name, reset name, page title
launcher-command-remove-tab-name-description = Снова показывать на вкладке заголовок страницы
launcher-command-pin = Закрепить эту вкладку
launcher-command-pin-synonyms = пин, закрепить, оставить, pin, keep, stick
launcher-command-pin-description = Сделать вкладку пином над вкладками во всех Workspace
launcher-command-pin-here = Закрепить эту вкладку в этом Workspace
launcher-command-pin-here-synonyms = пин, закрепить, оставить, только здесь, этот workspace, pin, keep, stick, only here
launcher-command-pin-here-description = Сделать вкладку пином над вкладками только в этом Workspace
launcher-command-unpin = Переместить этот пин в избранное
launcher-command-unpin-synonyms = открепить, убрать пин, избранное, unpin, remove pin, favorite
launcher-command-unpin-description = Убрать пин и оставить страницу в избранном
launcher-command-add-favorite = Добавить в избранное
launcher-command-add-favorite-synonyms = закладка, звезда, избранное, сохранить страницу, bookmark, star, favorite, save page
launcher-command-add-favorite-description = Сохранить страницу в избранном
launcher-command-manage-favorites = Управление избранным
launcher-command-manage-favorites-synonyms = закладки, упорядочить, изменить избранное, библиотека, bookmarks, organize, edit favorites, library
launcher-command-manage-favorites-description = Перемещать, переименовывать и удалять сразу много элементов избранного
launcher-command-copy-address = Копировать адрес
launcher-command-copy-address-synonyms = url, ссылка, копировать ссылку, адрес, link, copy link
launcher-command-copy-address-description = Поместить адрес страницы в буфер обмена
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Адрес скопирован
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Адреса скопированы
launcher-command-copy-clean-address = Копировать чистый адрес
launcher-command-copy-clean-address-synonyms = url, ссылка, копировать ссылку, чистая ссылка, очистить, отслеживание, link, copy link, clean link, strip, tracking, utm
launcher-command-copy-clean-address-description = Скопировать адрес страницы без параметров отслеживания
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Чистый адрес скопирован
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Чистые адреса скопированы
launcher-command-copy-markdown-link = Копировать ссылку в Markdown
launcher-command-copy-markdown-link-synonyms = md, markdown, ссылка, копировать ссылку, заголовок, link, copy link, title
launcher-command-copy-markdown-link-description = Скопировать заголовок и адрес страницы как ссылку Markdown
launcher-command-unload-tab = Усыпить эту вкладку
launcher-command-unload-tab-synonyms = выгрузить, память, освободить, приостановить, сон, спящий режим, unload, memory, suspend, discard, sleep
launcher-command-unload-tab-description = Освободить память вкладки, пока вы не вернётесь на эту вкладку
launcher-command-keep-tab-loaded = Не усыплять эту вкладку
launcher-command-keep-tab-loaded-synonyms = держать загруженной, никогда не усыплять, не выгружать, память, фон, keep loaded, never sleep, awake, memory, background
launcher-command-keep-tab-loaded-description = Запретить { -brand-short-name } усыплять эту вкладку
launcher-command-let-tab-unload = Разрешить усыплять эту вкладку
launcher-command-let-tab-unload-synonyms = не усыплять, держать загруженной, сон, память, выгрузить, keep awake, keep loaded, sleep, memory, unload
launcher-command-let-tab-unload-description = Разрешить { -brand-short-name } усыплять эту вкладку ради экономии памяти
launcher-command-duplicate = Дублировать вкладку
launcher-command-duplicate-synonyms = копировать вкладку, клонировать, вкладка, copy tab, clone, tab
launcher-command-duplicate-description = Открыть вторую копию страницы в новой вкладке
launcher-command-archive = Архивировать эту вкладку
launcher-command-archive-synonyms = убрать, архив, неактивная, позже, archive, put away, idle, later
launcher-command-archive-description = Переместить вкладку в «Журнал» › «Архивные вкладки»
launcher-command-reopen-tab = Открыть закрытую вкладку снова
launcher-command-reopen-tab-synonyms = отменить закрытие, восстановить вкладку, закрытая вкладка, undo close, restore tab, closed tab
launcher-command-reopen-tab-description = Вернуть вкладку, которую вы закрыли последней
launcher-command-mute = Отключить звук вкладки
launcher-command-mute-synonyms = звук, аудио, тишина, тихо, заглушить, sound, audio, silence, quiet, mute
launcher-command-mute-description = Отключить звук, идущий из вкладки
launcher-command-unmute = Включить звук вкладки
launcher-command-unmute-synonyms = звук, аудио, sound, audio, unmute
launcher-command-unmute-description = Снова включить звук вкладки
launcher-command-reader-view = Режим чтения
launcher-command-reader-view-synonyms = чтение, статья, читать, reading, article, read, reader
launcher-command-reader-view-description = Показать статью без остального содержимого сайта вокруг
launcher-command-split-with = Разделить с…
launcher-command-split-with-synonyms = сплит, рядом, бок о бок, область, разделение, tile, side by side, pane, split view, split
launcher-command-split-with-description = Показать вкладку рядом с другой вкладкой в Split
launcher-command-close-split = Закрыть Split
launcher-command-close-split-synonyms = разъединить, отменить разделение, сплит, separate, unsplit, end split
launcher-command-close-split-description = Разъединить Split на отдельные вкладки
launcher-command-swap-panes = Поменять области местами
launcher-command-swap-panes-synonyms = перевернуть, поменять, сплит, reverse, flip, split
launcher-command-swap-panes-description = Поменять местами две вкладки в Split
launcher-command-toggle-panel = Показать или скрыть панель Workspace
launcher-command-toggle-panel-synonyms = боковая панель, панель, панель workspace, вкладки, sidebar, panel, workspace panel, tabs
launcher-command-toggle-panel-description = Показать или скрыть список ваших вкладок сбоку окна
launcher-command-enter-full-screen = Перейти в полноэкранный режим
launcher-command-enter-full-screen-synonyms = полный экран, во весь экран, презентация, fullscreen, presentation
launcher-command-enter-full-screen-description = Развернуть окно на весь экран
launcher-command-exit-full-screen = Выйти из полноэкранного режима
launcher-command-exit-full-screen-synonyms = полный экран, выйти, восстановить, fullscreen, leave, restore
launcher-command-exit-full-screen-description = Вернуть окну прежний размер вместо всего экрана
launcher-command-create-markup = Создать Markup
launcher-command-create-markup-synonyms = markup, маркап, разметка, аннотация, пометки, выделить, заметка, заметки, комментарий, задача, отзыв, annotate, mark up, callouts, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = Выделять текст и прикреплять к этой странице задачи и комментарии
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Ссылка скопирована вместе с заметками Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = На этой странице слишком много заметок или ответов, чтобы ими поделиться
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } может поделиться не более чем { $notes } заметками и { $replies } ответами с одной страницы.
launcher-command-exit-markup = Выйти из Markup
launcher-command-exit-markup-synonyms = markup, маркап, разметка, аннотация, готово, выйти, annotate, mark up, done, leave
launcher-command-exit-markup-description = Закончить работу с заметками на этой странице
launcher-command-enter-zero-g = Включить Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, парящая адресная строка, погружение, без отвлечений, фокус, стекло, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = Скрыть панель Workspace и показать адресную строку поверх страницы
launcher-command-exit-zero-g = Выйти из Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, парящая адресная строка, выйти, восстановить, панель инструментов, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = Вернуть панель инструментов и панель Workspace в то положение, в каком они были до Zero-G
launcher-command-site-privacy = Приватность и безопасность
launcher-command-site-privacy-synonyms = сайт, трекеры, разрешения, щит, защита, site, trackers, permissions, shield, protections
launcher-command-site-privacy-description = Посмотреть, что { -brand-short-name } блокирует на сайте, и изменить защиту на этом сайте
launcher-command-site-settings = Настройки сайта
launcher-command-site-settings-synonyms = разрешения, камера, микрофон, местоположение, уведомления, медиа, автовоспроизведение, permissions, camera, microphone, location, notifications, media, autoplay, javascript
launcher-command-site-settings-description = Выбрать, чем может пользоваться сайт, например камерой и вашим местоположением
launcher-command-style-site = Colorshift для этого сайта
launcher-command-style-site-synonyms = colorshift, стиль, цвета, тёмный режим, шрифт, тема, оформление, внешний вид, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = Изменить цвета и шрифты сайта
launcher-command-clear-site-data = Удалить данные сайта
launcher-command-clear-site-data-synonyms = куки, выйти, забыть сайт, очистить, cookies, sign out, forget site
launcher-command-clear-site-data-description = Удалить куки и сохранённые данные сайта
launcher-command-block-javascript = Блокировать JavaScript
launcher-command-block-javascript-description = Запретить выполнение скриптов на сайте
launcher-command-allow-javascript = Разрешить JavaScript
launcher-command-allow-javascript-description = Снова разрешить выполнение скриптов на сайте
launcher-command-javascript-synonyms = js, скрипты, сценарии, scripts, javascript
launcher-command-give-back = Вернуть Workspace
launcher-command-give-back-synonyms = агент, вернуть управление, agent, return control
launcher-command-give-back-description = Вернуть Workspace агенту, у которого вы взяли управление
launcher-command-agent-settings = Настройки доступа агентов
launcher-command-agent-settings-synonyms = агенты, привязка, agents, mcp, pairing
launcher-command-agent-settings-description = Включить доступ агентов, подключить ИИ-приложения и выбрать, что может делать каждый привязанный агент
launcher-command-settings-general = Основные настройки
launcher-command-settings-general-description = Сделать { -brand-short-name } браузером по умолчанию, изменить домашнюю страницу, языки и производительность
launcher-command-settings-appearance = Настройки внешнего вида
launcher-command-settings-appearance-description = Изменить тему, расположение частей окна, адресную строку, масштаб, шрифты и контраст
launcher-command-settings-tabs = Настройки вкладок
launcher-command-settings-tabs-description = Изменить, когда неактивные вкладки архивируются и как вы переключаетесь между вкладками
launcher-command-settings-links = Настройки ссылок
launcher-command-settings-links-description = Выбрать, где открываются ссылки из других приложений и со страниц
launcher-command-settings-search = Настройки поиска и Launcher
launcher-command-settings-search-description = Выбрать поисковую систему и то, что предлагает Launcher
launcher-command-settings-downloads = Настройки загрузок
launcher-command-settings-downloads-description = Выбрать, куда сохраняются файлы и чем открывается каждый тип файлов
launcher-command-settings-privacy = Настройки приватности и защиты
launcher-command-settings-privacy-description = Изменить блокировку рекламы и трекеров, защиту от сборщиков цифровых отпечатков и защищённые соединения
launcher-command-settings-history = Настройки журнала и данных
launcher-command-settings-history-description = Выбрать, что запоминает { -brand-short-name }, и удалить куки и данные сайтов
launcher-command-settings-passwords = Настройки паролей
launcher-command-settings-passwords-description = Выбрать менеджер паролей и управлять ключами безопасности
launcher-command-settings-sites = Настройки сайтов
launcher-command-settings-sites-description = Посмотреть и изменить, чем может пользоваться каждый сайт
launcher-command-settings-sync = Настройки синхронизации и устройств
launcher-command-settings-sync-description = Синхронизировать ваши Workspace и посмотреть ваши устройства
launcher-command-settings-keyboard = Настройки сочетаний клавиш
launcher-command-settings-keyboard-description = Посмотреть и изменить сочетания клавиш { -brand-short-name }
launcher-command-settings-synonyms = настройки, параметры, опции, preferences, options, settings
launcher-command-downloads = Загрузки
launcher-command-downloads-synonyms = файлы, скачанное, загруженное, files, downloaded
launcher-command-downloads-description = Посмотреть скачанные вами файлы
launcher-command-extensions = Расширения
launcher-command-extensions-synonyms = дополнения, плагины, аддоны, add-ons, addons, plugins
launcher-command-extensions-description = Добавлять, удалять и настраивать расширения
launcher-command-new-peek = Новое окно Peek
launcher-command-new-peek-synonyms = Peek, пик, одноразовое, временное, throwaway, temporary
launcher-command-new-peek-description = Открыть пустой Peek для страницы, которую вы не будете хранить в Workspace
launcher-command-private-window = Новое приватное окно
launcher-command-private-window-synonyms = инкогнито, приватный просмотр, приватный режим, incognito, private browsing
launcher-command-private-window-description = Работать в Интернете так, чтобы после закрытия окна не осталось ни журнала, ни кук
launcher-command-print = Печать
launcher-command-print-synonyms = принтер, напечатать, распечатать, printer, print
launcher-command-print-description = Отправить страницу на принтер
launcher-command-save-pdf = Сохранить как PDF
launcher-command-save-pdf-synonyms = pdf, экспорт, export
launcher-command-save-pdf-description = Открыть предварительный просмотр печати с сохранением страницы в PDF
launcher-command-screenshot = Сделать снимок экрана
launcher-command-screenshot-synonyms = скриншот, захват, снимок, capture, screen shot, screenshot
launcher-command-screenshot-description = Сохранить всю страницу или её часть как изображение
launcher-command-translate = Перевести текст
launcher-command-translate-synonyms = язык, перевод, переводчик, language, translation, translate
launcher-command-translate-description = Открыть вкладку, которая переводит введённый или вставленный текст
launcher-command-clear-history = Удалить историю
launcher-command-clear-history-synonyms = очистить журнал, удалить журнал, забыть, кеш, куки, delete history, forget, cache, cookies
launcher-command-clear-history-description = Выбрать, какую историю, куки и кеш удалить
launcher-command-restart = Перезапустить { -brand-short-name }
launcher-command-restart-synonyms = перезагрузить, перезапуск, reboot, relaunch, restart
launcher-command-restart-description = Закрыть и снова открыть { -brand-short-name } с вашими вкладками
launcher-command-inspect = Исследовать страницу
launcher-command-inspect-synonyms = инструменты разработчика, инспектор, devtools, developer tools, inspector
launcher-command-inspect-description = Открыть инструменты разработчика на странице
launcher-command-view-source = Исходный код страницы
launcher-command-view-source-synonyms = исходник, код, source, html
launcher-command-view-source-description = Показать HTML страницы
launcher-command-color-picker = Пипетка
launcher-command-color-picker-synonyms = цвет, выбор цвета, color, colour, eyedropper, color picker
launcher-command-color-picker-description = Взять цвет из любого места страницы
launcher-command-history = Журнал
launcher-command-history-synonyms = история, посещённые, прошлые страницы, архив, history, visited, past pages, archive
launcher-command-history-description = Искать среди страниц, которые вы посещали

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Выберите Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Выберите вкладку
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Вкладки
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Текущий
launcher-choice-new-workspace = Новый Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Новый Workspace «{ $name }»…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Назад
    .title = Назад

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Открыть
launcher-hint-search = Искать
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Открыть в новой вкладке
launcher-hint-search-new-tab = Искать в новой вкладке
launcher-hint-switch-tab = Перейти на вкладку
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Перейти в { $workspace }
launcher-hint-pin = Перейти к пину
launcher-hint-favorite = Перейти к избранному
launcher-hint-run = Выполнить
launcher-hint-choose = Выбрать
launcher-hint-move-here = Переместить сюда
launcher-hint-split = Разделить
launcher-hint-create = Создать
# On the answer card, which Enter copies.
launcher-hint-copy = Копировать
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Использовать

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Выбрать
launcher-foot-open = Открыть
launcher-foot-new-tab = Новая вкладка
launcher-foot-new-peek = Новый Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Открыть Workspace в новом окне
launcher-foot-split = Разделить
launcher-foot-split-with-tab = Разделить с этой вкладкой
launcher-foot-remove = Удалить
launcher-foot-runs-anywhere = Выполняет эту команду откуда угодно
launcher-foot-no-shortcut = Нет сочетания клавиш
launcher-foot-opens-list = Открывает список
launcher-foot-back = Назад
launcher-foot-close = Закрыть
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Другие формы
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Недавние вычисления

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Копировать
    .aria-label = Копировать ответ
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Скопировано
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Допишите выражение, чтобы обновить ответ

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Двоичное
launcher-answer-form-fraction = Дробь
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Округлённо
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Эксп.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Недели
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Рабочие дни

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Длина
launcher-answer-kind-mass = Вес
launcher-answer-kind-speed = Скорость
launcher-answer-kind-angle = Угол
launcher-answer-kind-force = Сила
launcher-answer-kind-temperature = Температура
launcher-answer-kind-timezone = Часовой пояс
launcher-answer-kind-data = Объём данных

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] день
        [few] дня
        [many] дней
       *[other] дней
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } неделя
        [few] { $weeks } недели
        [many] { $weeks } недель
       *[other] { $weeks } недель
    }, { $days ->
        [one] { $days } день
        [few] { $days } дня
        [many] { $days } дней
       *[other] { $days } дней
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, Workspace агента { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Поиск, переход к вкладке или команда

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Открыть Launcher
launcher-keys-new-tab = Открыть в новой вкладке
launcher-keys-new-peek = Открыть в Peek
launcher-keys-split = Открыть рядом с этой вкладкой в Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Совет: нажмите <kbd>{ $key }</kbd>, чтобы искать, переключаться между вкладками или выполнять команды.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Выберите, что Launcher показывает по мере ввода и сколько строк каждого раздела. Перетащите строку, чтобы изменить порядок.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Число строк раздела «{ $section }»
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } отправляет то, что вы вводите, вашей поисковой системе по умолчанию.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = То, что умеет { -brand-short-name }, например «Новый Workspace» или «Копировать чистый адрес».
# The switch under Search suggestions.
launcher-settings-private = Показывать поисковые предложения и в приватных окнах
