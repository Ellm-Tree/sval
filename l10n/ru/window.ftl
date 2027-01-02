# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Новое окно Peek
menubar-launcher = Launcher…
menubar-restore-backup = Восстановить Workspace из резервной копии…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Включить Zero-G
menubar-exit-zero-g = Выйти из Zero-G
menubar-card = Ваша карточка { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = Новый Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Скрыть панель Workspace
menubar-show-panel = Показать панель Workspace
menubar-previous-workspace = Предыдущий Workspace
menubar-next-workspace = Следующий Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Избранное
menubar-favorites-accesskey = б
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Добавить в избранное
menubar-remove-from-favorites = Удалить из избранного
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Архив
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Вкладка
menubar-tab-accesskey = к
menubar-reopen-last-closed-tab = Восстановить последнюю закрытую вкладку
menubar-copy-address = Копировать адрес
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Копировать чистый адрес
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Создать Markup
menubar-exit-markup = Выйти из Markup
menubar-take-screenshot = Сделать снимок экрана
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Расширения
menubar-extensions-accesskey = Р
menubar-battery-saver = Режим энергосбережения
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Документация { -brand-short-name }
menubar-documentation-accesskey = к
menubar-send-feedback = Отправить отзыв…
menubar-reddit = { -brand-short-name } на Reddit
menubar-bluesky = { -brand-short-name } в Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Другие меню

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Панель инструментов
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Закреплённые расширения
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Показать или скрыть Workspace
# The mark a private window shows.
toolbar-private-badge = Приватное
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Устройства
toolbar-media = Видео и звук
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Настройки сайта
toolbar-translate = Перевести
toolbar-reader-view = Режим чтения
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Перейти в режим чтения
toolbar-reader-view-close = Закрыть режим чтения
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Избранное
toolbar-favorite-add = Добавить в избранное
toolbar-favorite-remove = Удалить из избранного
toolbar-split-view = Вид Split
toolbar-battery-saver = Режим энергосбережения
toolbar-history = Журнал
toolbar-downloads = Загрузки
toolbar-notices = Сообщения
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Другие инструменты

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Окно
toolbar-set-navigation = Навигация
toolbar-set-private-window = Приватное окно
toolbar-set-privacy = Приватность и безопасность
toolbar-set-address = Адрес
toolbar-set-site-controls = Управление сайтом
toolbar-set-page = Страница
toolbar-set-more-tools = Другие инструменты
toolbar-set-battery-saver = Режим энергосбережения
toolbar-set-extensions = Расширения
toolbar-set-split-view = Вид Split
toolbar-set-records = Загрузки и журнал

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (только на сайтах)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript включён. Щёлкните, чтобы отключить JavaScript для этого сайта и обновить страницу.
       *[off] JavaScript отключён. Щёлкните, чтобы включить JavaScript для этого сайта и обновить страницу.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript включён. Щёлкните, чтобы отключить JavaScript для { $host } и обновить страницу.
       *[off] JavaScript отключён. Щёлкните, чтобы включить JavaScript для { $host } и обновить страницу.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript включён для этого сайта по вашему правилу. Щёлкните, чтобы отключить JavaScript и обновить страницу.
       *[off] JavaScript отключён для этого сайта по вашему правилу. Щёлкните, чтобы включить JavaScript и обновить страницу.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript включён для { $host } по вашему правилу. Щёлкните, чтобы отключить JavaScript и обновить страницу.
       *[off] JavaScript отключён для { $host } по вашему правилу. Щёлкните, чтобы включить JavaScript и обновить страницу.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript включён (в приватном окне изменить нельзя)
       *[off] JavaScript отключён (в приватном окне изменить нельзя)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript включён для этого сайта по вашему правилу (в приватном окне изменить нельзя)
       *[off] JavaScript отключён для этого сайта по вашему правилу (в приватном окне изменить нельзя)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript включён для { $host } по вашему правилу (в приватном окне изменить нельзя)
       *[off] JavaScript отключён для { $host } по вашему правилу (в приватном окне изменить нельзя)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Показать панель Workspace
toolbar-show-panel-named = Показать панель Workspace, { $name }
toolbar-devices-in-use = Сайт использует { $devices }. Щёлкните, чтобы показать панель Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] камеру
        [microphone] микрофон
        [screen] экран
        [xr] VR-гарнитуру
       *[serial] последовательное устройство
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] камеру
        [microphone] микрофон
        [screen] экран
        [xr] VR-гарнитуру
       *[serial] последовательное устройство
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Панель Workspace
shortcuts-group-favorites = Избранное
shortcuts-group-pins = Пины
shortcuts-group-links = Ссылки

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Показать или скрыть панель Workspace
shortcuts-previous-workspace = Предыдущий Workspace
shortcuts-next-workspace = Следующий Workspace
shortcuts-new-workspace = Новый Workspace
shortcuts-move-between-areas = Переход между адресной строкой, панелью Workspace и страницей
shortcuts-next-row = Следующая строка
shortcuts-previous-row = Предыдущая строка
shortcuts-first-row = Первая строка
shortcuts-last-row = Последняя строка
shortcuts-extend-down = Расширить выделение вниз
shortcuts-extend-up = Расширить выделение вверх
shortcuts-toggle-selected = Выделить строку или снять выделение
shortcuts-clear-selection = Снять выделение
shortcuts-go-to-row-by-name = Перейти к строке по имени
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Введите первые буквы имени
shortcuts-open-group = Открыть группу
shortcuts-close-group = Закрыть группу или перейти к группе строки
shortcuts-activate-row = Показать вкладку либо открыть или закрыть группу
shortcuts-rename = Переименовать
shortcuts-close-row = Закрыть вкладку или удалить группу
shortcuts-move-up = Переместить вверх
shortcuts-move-down = Переместить вниз
shortcuts-move-into-group = Переместить в группу выше
shortcuts-move-out-of-group = Переместить из группы
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Следующая область в Split
shortcuts-previous-pane = Предыдущая область в Split
shortcuts-move-pane-left = Переместить область влево в её Split
shortcuts-move-pane-right = Переместить область вправо в её Split
shortcuts-row-menu = Открыть меню строки
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Расширить или сузить панель Workspace, когда фокус на её краю

## Favorites' shortcuts

shortcuts-favorite-menu = Открыть меню элемента в меню «Избранное»
shortcuts-move-between-favorites = Переход между элементами избранного на домашней странице
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Клавиши со стрелками
shortcuts-move-favorite-left = Переместить элемент избранного влево на домашней странице
shortcuts-move-favorite-right = Переместить элемент избранного вправо на домашней странице
shortcuts-add-favorite = Добавить страницу в избранное
shortcuts-manage-favorites = Управление избранным

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Перейти к пину { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Открыть ссылку в Quick Peek
shortcuts-toggle-history = Показать или скрыть журнал
shortcuts-show-history = Показать журнал
shortcuts-full-screen = Полный экран
shortcuts-reader-view = Режим чтения
shortcuts-search-web = Поиск в Интернете
shortcuts-split-tab = Разделить вкладку или добавить область в её Split
shortcuts-separate-split = Разъединить Split
shortcuts-toggle-markup = Создать Markup или выйти из Markup
shortcuts-copy-clean-address = Копировать адрес страницы без параметров отслеживания
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } или { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Отменить
favorites-menu-redo = Повторить
favorites-menu-open = Открыть
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Открыть в
favorites-menu-open-window = Открыть в новом окне
favorites-menu-open-private = Открыть в приватном окне
# Opens every favorite in a folder.
favorites-menu-open-all = Открыть все
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Закрепить
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Переместить в избранное
favorites-menu-pin-here = Закрепить в этом Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Показывать в
favorites-menu-rename = Переименовать
favorites-menu-edit-address = Изменить адрес
favorites-menu-delete = Удалить
favorites-menu-cut = Вырезать
favorites-menu-copy = Копировать
favorites-menu-paste = Вставить
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Переместить в
favorites-menu-move-up = Переместить вверх
favorites-menu-move-down = Переместить вниз
favorites-menu-move-left = Переместить влево
favorites-menu-move-right = Переместить вправо
favorites-menu-sort-by-name = Сортировать по имени
favorites-menu-new-folder = Создать папку
favorites-menu-new-separator = Добавить разделитель
favorites-menu-export = Экспортировать…
favorites-menu-manage = Управление избранным…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Переименовать…
favorites-menu-edit-address-dialog = Изменить адрес…
favorites-menu-new-folder-dialog = Создать папку…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Только на этом устройстве
# The folder that holds every favorite.
favorites-menu-root-folder = Избранное
favorites-menu-untitled-folder = Безымянная папка
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = в папке «{ $folder }»

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Открыть { $count } вкладку?
        [few] Открыть { $count } вкладки?
        [many] Открыть { $count } вкладок?
       *[other] Открыть { $count } вкладок?
    }
favorites-menu-open-tabs-body = Если открыть так много вкладок сразу, { -brand-short-name } может работать медленнее.
favorites-menu-open-tabs-warn = Предупреждать, когда открытие нескольких вкладок может замедлить { -brand-short-name }
favorites-menu-open-tabs-confirm = Открыть вкладки

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Переименование элемента избранного
favorites-menu-rename-folder-title = Переименование папки
favorites-menu-rename-pin-title = Переименование пина
favorites-menu-rename-pin-folder-title = Переименование папки пинов
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Имя
favorites-menu-rename-confirm = Переименовать
favorites-menu-edit-address-title = Изменение адреса
# The label of the field for a favorite's address.
favorites-menu-address-field = Адрес
favorites-menu-address-invalid = Это не адрес, который { -brand-short-name } может открыть.
favorites-menu-edit-address-confirm = Сохранить
favorites-menu-delete-folder-title = Удалить папку «{ $name }»?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] В папке { $count } элемент избранного. Команда «Отменить» в этом меню вернёт удалённое.
        [few] В папке { $count } элемента избранного. Команда «Отменить» в этом меню вернёт удалённое.
        [many] В папке { $count } элементов избранного. Команда «Отменить» в этом меню вернёт удалённое.
       *[other] В папке { $count } элементов избранного. Команда «Отменить» в этом меню вернёт удалённое.
    }
favorites-menu-delete-folder-confirm = Удалить папку
favorites-menu-new-folder-title = Новая папка
favorites-menu-new-pin-folder-title = Создание папки пинов
favorites-menu-new-folder-confirm = Создать

## Manage Favorites

favorites-menu-editor-empty = Вы ещё ничего не добавили в избранное.
favorites-menu-editor-no-matches = В избранном нет ничего подходящего под ваш запрос.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Новая папка
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Открыть
favorites-menu-editor-key-rename = Переименовать
favorites-menu-editor-key-delete = Удалить
favorites-menu-editor-key-move = Переместить
favorites-menu-editor-key-undo = Отменить
favorites-menu-editor-key-close = Закрыть
# The dialog's title.
favorites-menu-editor-title = Управление избранным
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Поиск в избранном
    .aria-label = Поиск в избранном
# The button that makes a folder.
favorites-menu-editor-new-folder = Создать папку
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Имя
favorites-menu-editor-column-address = Адрес
favorites-menu-editor-column-folder = Папка
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Избранное
favorites-menu-editor-done = Готово

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Удалён { $favorites } элемент избранного
        [few] Удалено { $favorites } элемента избранного
        [many] Удалено { $favorites } элементов избранного
       *[other] Удалено { $favorites } элементов избранного
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Удалена { $folders } папка
        [few] Удалены { $folders } папки
        [many] Удалено { $folders } папок
       *[other] Удалено { $folders } папок
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Удалён { $separators } разделитель
        [few] Удалены { $separators } разделителя
        [many] Удалено { $separators } разделителей
       *[other] Удалено { $separators } разделителей
    }
favorites-menu-editor-deleted-favorite-folder =
    Удалено: { $favorites ->
        [one] { $favorites } элемент избранного
        [few] { $favorites } элемента избранного
        [many] { $favorites } элементов избранного
       *[other] { $favorites } элементов избранного
    } и { $folders ->
        [one] { $folders } папка
        [few] { $folders } папки
        [many] { $folders } папок
       *[other] { $folders } папок
    }
favorites-menu-editor-deleted-favorite-separator =
    Удалено: { $favorites ->
        [one] { $favorites } элемент избранного
        [few] { $favorites } элемента избранного
        [many] { $favorites } элементов избранного
       *[other] { $favorites } элементов избранного
    } и { $separators ->
        [one] { $separators } разделитель
        [few] { $separators } разделителя
        [many] { $separators } разделителей
       *[other] { $separators } разделителей
    }
favorites-menu-editor-deleted-folder-separator =
    Удалено: { $folders ->
        [one] { $folders } папка
        [few] { $folders } папки
        [many] { $folders } папок
       *[other] { $folders } папок
    } и { $separators ->
        [one] { $separators } разделитель
        [few] { $separators } разделителя
        [many] { $separators } разделителей
       *[other] { $separators } разделителей
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Удалено: { $favorites ->
        [one] { $favorites } элемент избранного
        [few] { $favorites } элемента избранного
        [many] { $favorites } элементов избранного
       *[other] { $favorites } элементов избранного
    }, { $folders ->
        [one] { $folders } папка
        [few] { $folders } папки
        [many] { $folders } папок
       *[other] { $folders } папок
    } и { $separators ->
        [one] { $separators } разделитель
        [few] { $separators } разделителя
        [many] { $separators } разделителей
       *[other] { $separators } разделителей
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Включено на
extensions-menu-enabled-on-site = Включено на { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Закрепить на панели инструментов
extensions-menu-unpin = Открепить от панели инструментов
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Закрепить на панели инструментов
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Закрепить на панели инструментов в
extensions-menu-select-all = Выбрать все
extensions-menu-deselect-all = Снять выбор со всех
extensions-menu-view-in-sidebar = Показать в боковой панели
extensions-menu-manage = Управление расширением
extensions-menu-disable = Отключить расширение…
extensions-menu-remove = Удалить расширение
extensions-menu-disable-title = Отключить «{ $name }»?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = Расширение «{ $name }» исчезнет из меню расширений и не будет работать ни на одном сайте. Снова включить «{ $name }» можно в разделе «Настройки» › «Расширения».
extensions-menu-disable-confirm = Отключить

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Не может ничего видеть и менять на { $site }
extensions-menu-can-one = Может { $first }
extensions-menu-can-two = Может { $first } и { $second }
extensions-menu-can-three = Может { $first }, { $second } и { $third }
extensions-menu-can-four = Может { $first }, { $second }, { $third } и { $fourth }
extensions-menu-can-pages = читать и менять страницы на { $site }
extensions-menu-can-requests = видеть все соединения, которые устанавливают страницы на { $site }
extensions-menu-can-block = видеть и блокировать все соединения, которые устанавливают страницы на { $site }
extensions-menu-can-cookies = читать и менять куки { $site }
extensions-menu-can-navigation = видеть, какие страницы на { $site } вы открываете

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Открыть ссылку в Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Открыть ссылку в Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Открыть ссылку в Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Открыть ссылку в изолированной вкладке
page-menu-add-link-favorite = Добавить ссылку в избранное
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Создать Markup
page-menu-exit-markup = Выйти из Markup

## The Reload button's menu

page-menu-reload = Обновить
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Обновить без кеша
page-menu-clear-cache-reload = Очистить кеш сайта и обновить

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Приватный Peek
peek-tag-tooltip = Этот Peek не входит ни в один Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Этот Peek не входит ни в один Workspace, и { -brand-short-name } переместит этот Peek в «Журнал» › «Архивные вкладки», если вы не будете пользоваться им в течение { $time }.
peek-tag-private-tooltip = Этот приватный Peek закроется, когда вы закроете приватное окно, из которого его открыли.
peek-tag-private-tooltip-idle = Этот приватный Peek закроется, когда вы закроете приватное окно, из которого его открыли, или если вы не будете пользоваться им в течение { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } недели
        [few] { $count } недель
        [many] { $count } недель
       *[other] { $count } недель
    }
peek-idle-days =
    { $count ->
        [one] { $count } дня
        [few] { $count } дней
        [many] { $count } дней
       *[other] { $count } дней
    }
peek-idle-hours =
    { $count ->
        [one] { $count } часа
        [few] { $count } часов
        [many] { $count } часов
       *[other] { $count } часов
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } минуты
        [few] { $count } минут
        [many] { $count } минут
       *[other] { $count } минут
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Открытые Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = сейчас
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Закрыть
peek-switcher-close-named = Закрыть «{ $title }»
peek-switcher-close-all = Закрыть все Peek

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace «{ $name }»
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Безымянный Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Открыть в «{ $name }»
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Открыть в { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Открыть в приватном окне
peek-open-private-label = Открыть: { $name }
peek-open-private-name = Приватное окно
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Открыть в другом Workspace
peek-open-new-window = Открыть в новом окне ({ $click })
peek-open-in-new-window = Открыть в { $workspace } в новом окне
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Изолирован: сайты здесь не видят входов из других Workspace
peek-isolated-hint = Изолирован. Возможно, вам придётся войти снова.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Эту страницу нельзя открыть в { $workspace }
peek-cant-open-body-signed-in = В этом Peek выполнен вход как в другом Workspace, поэтому странице пришлось бы загрузиться заново в { $workspace }, а эту страницу так загрузить нельзя.
peek-cant-open-body-isolated = { $workspace } изолирован, поэтому странице пришлось бы загрузиться заново в { $workspace }, а эту страницу так загрузить нельзя.
peek-cant-open-body-own-sign-ins = У страницы этого Peek собственные входы на сайты, поэтому странице пришлось бы загрузиться заново в { $workspace }, а эту страницу так загрузить нельзя.
peek-cant-open-confirm = OK
peek-reload-title = Открыть в { $workspace }?
peek-reload-body-signed-in = В этом Peek выполнен вход как в другом Workspace, поэтому страница обновится с входами на сайты из { $workspace }, и вам, возможно, придётся войти снова. Страница потеряет историю переходов и всё, что в неё введено.
peek-reload-body-isolated = { $workspace } изолирован, поэтому страница обновится с входами на сайты из { $workspace }, и вам, возможно, придётся войти снова. Страница потеряет историю переходов и всё, что в неё введено.
peek-reload-body-own-sign-ins = У страницы этого Peek собственные входы на сайты, поэтому страница обновится с входами на сайты из { $workspace }, и вам, возможно, придётся войти снова. Страница потеряет историю переходов и всё, что в неё введено.
peek-reload-quiet = Не напоминать об обновлении ссылок в изолированных Workspace
peek-reload-confirm = Открыть

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking открыл эту ссылку в { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Настройки

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Копировать адрес
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Открыть в Split
quick-peek-open-as-tab = Открыть как вкладку
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Закрыть Quick Peek
quick-peek-close-tooltip = Закрыть ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Из пина { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Показать эту страницу рядом с этой вкладкой в Split
quick-peek-split-join = Добавить эту страницу в этот Split
quick-peek-split-full = В Split помещается страниц: { $count }, и этот Split заполнен
quick-peek-split-pin = Создать Split нельзя, потому что страница, с которой вы открыли этот Quick Peek, — пин

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Поиск в журнале
# The button that opens the menu of groupings and orders below.
history-group-by = Группировать
# The name of the switch between the four lists below.
history-lists-label = Показывать
history-list-all = Все
history-list-closed = Закрытые
history-list-archived = Архивные
# Closed tabs that had text typed into their page.
history-list-drafts = Черновики
# The name of the switch between the two scopes below.
history-scope-label = Показывать из
history-scope-this-workspace = Этого Workspace
history-scope-all-workspaces = Всех Workspace
# The list's name.
history-list-label = Журнал
# The panel's page's title.
history-panel-title = Журнал
history-clear-recent = Удалить недавнюю историю…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Удалить недавнюю историю

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = По дате
history-group-site = По сайту
history-group-date-site = По дате и сайту
history-group-none = Без группировки
history-sort-recent = Сначала недавние
history-sort-visited = Сначала часто посещаемые

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Черновик
history-mark-closed = Закрыта
history-mark-archived = В архиве
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, восстановлена
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Удалённый Workspace

## The list with nothing to show

history-empty-this-workspace = В этом Workspace нет истории
history-empty-all = Истории нет
# Nothing matches the search.
history-empty-matches = Ничего не найдено
history-empty-archived = Нет архивных вкладок
history-empty-closed = Нет закрытых вкладок
history-empty-drafts = Нет черновиков

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Открыть вкладку снова
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Копировать введённый текст
history-menu-copy-address = Копировать адрес
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Копировать чистый адрес
history-menu-delete-closed-tab = Удалить закрытую вкладку
history-menu-delete-archived-tab = Удалить архивную вкладку
history-menu-delete-page = Удалить страницу
history-menu-open-here = Открыть в этом Workspace
history-menu-open-there = Открыть в «{ $name }»
history-menu-open-peek = Открыть в Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Открыть в Quick Peek
history-menu-split = Разделить с этой вкладкой
history-menu-create-markup = Создать Markup
history-menu-forget-site = Забыть об этом сайте…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Удаление недавней истории
history-clear-data-title = Удаление данных веб-сёрфинга
history-clear-on-close-title = Удалять при закрытии { -brand-short-name }
history-clear-confirm = Удалить
history-clear-on-close-confirm = Сохранить изменения
# On the button while the clear runs.
history-clearing = Удаление…
# The name of the menu of time ranges.
history-clear-range-label = Период
history-clear-cancel = Отмена

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Последний час
history-clear-range-two-hours = Последние два часа
history-clear-range-four-hours = Последние четыре часа
history-clear-range-today = С { $time }
history-clear-range-everything = Всё

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Журнал посещений и загрузок
history-clear-history-note = { -brand-short-name } забудет сайты, которые вы посещали, и файлы, которые вы скачивали.
history-clear-cookies = Куки и данные сайтов
history-clear-cookies-note = Вы выйдете из аккаунтов на сайтах, а ваши корзины в магазинах опустеют.
history-clear-cache = Временные кешированные файлы и страницы
history-clear-cache-note = { -brand-short-name } удалит сохранённые копии страниц и файлов, которые помогают сайтам загружаться быстрее.
history-clear-forms = Сохранённые данные форм
history-clear-forms-note = { -brand-short-name } забудет имена, адреса эл. почты и всё остальное, что вы вводили в формы.
history-clear-site-settings = Настройки сайтов
history-clear-site-settings-note = { -brand-short-name } вернёт разрешения и настройки, которые вы меняли для сайтов, к значениям по умолчанию.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } вернёт разрешения и масштаб, которые вы меняли для сайтов за этот период, к значениям по умолчанию. Остальные настройки сайтов сохранятся, если не выбрать «Всё».
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Чья история
history-clear-scope-device = История этого устройства
history-clear-scope-all = История всех устройств
history-clear-scope-note = Часть истории может остаться на других ваших устройствах.
history-clear-everything-warning = { -brand-short-name } удалит всё, что вы отметили, и это действие нельзя отменить.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Сообщения
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Это устройство не синхронизируется с другим вашим устройством
notices-pairing-refused = Код с другого вашего устройства не подошёл.
notices-pairing-stopped = { -brand-short-name } перестал искать код с другого вашего устройства.
notices-pairing-enter-code = Ввести код снова
notices-pairing-dismiss = Не сейчас
notices-search-title = Ваша поисковая система изменилась
notices-search-engine-removed = { $oldEngine } больше не доступна в { -brand-short-name }. Теперь вы ищете с помощью { $newEngine }.
notices-search-settings-reset = { -brand-short-name } не смог прочитать ваши настройки поиска. Теперь вы ищете с помощью { $newEngine }.
notices-search-settings = Настройки поиска
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Закройте другую копию { -brand-short-name }, чтобы завершить обновление.
notices-update-other-copy-restart = Всё равно обновить и перезапустить
notices-update-other-copy-dismiss = Не сейчас
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Закрепить на панели инструментов

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Журнал
sidebar-markup-notes = Заметки Markup
sidebar-close = Закрыть боковую панель
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Изменить ширину боковой панели

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Отменить
# The button that closes the message.
undo-dismiss = Закрыть
