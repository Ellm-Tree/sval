# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Нове вікно Peek
menubar-launcher = Launcher…
menubar-restore-backup = Відновити Workspace з резервної копії…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Увімкнути Zero-G
menubar-exit-zero-g = Вимкнути Zero-G
menubar-card = Ваша картка { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = Новий Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Приховати панель Workspace
menubar-show-panel = Показати панель Workspace
menubar-previous-workspace = Попередній Workspace
menubar-next-workspace = Наступний Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Обране
menubar-favorites-accesskey = б
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Додати до обраного
menubar-remove-from-favorites = Вилучити з обраного
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Архів
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Вкладка
menubar-tab-accesskey = к
menubar-reopen-last-closed-tab = Відновити останню закриту вкладку
menubar-copy-address = Копіювати адресу
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Копіювати чисту адресу
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Почати Markup
menubar-exit-markup = Завершити Markup
menubar-take-screenshot = Зробити знімок екрана
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Розширення
menubar-extensions-accesskey = ш
menubar-battery-saver = Заощадження заряду
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Документація { -brand-short-name }
menubar-documentation-accesskey = ц
menubar-send-feedback = Надіслати відгук…
menubar-reddit = { -brand-short-name } на Reddit
menubar-bluesky = { -brand-short-name } у Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Інші меню

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Панель інструментів
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Закріплені розширення
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Показати або приховати Workspace
# The mark a private window shows.
toolbar-private-badge = Приватне
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Пристрої
toolbar-media = Відео та аудіо
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Налаштування сайту
toolbar-translate = Перекласти
toolbar-reader-view = Режим читання
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Відкрити режим читання
toolbar-reader-view-close = Закрити режим читання
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Обране
toolbar-favorite-add = Додати до обраного
toolbar-favorite-remove = Вилучити з обраного
toolbar-split-view = Режим Split
toolbar-battery-saver = Заощадження заряду
toolbar-history = Історія
toolbar-downloads = Завантаження
toolbar-notices = Повідомлення
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Інші інструменти

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Вікно
toolbar-set-navigation = Навігація
toolbar-set-private-window = Приватне вікно
toolbar-set-privacy = Приватність і безпека
toolbar-set-address = Адреса
toolbar-set-site-controls = Керування сайтом
toolbar-set-page = Сторінка
toolbar-set-more-tools = Інші інструменти
toolbar-set-battery-saver = Заощадження заряду
toolbar-set-extensions = Розширення
toolbar-set-split-view = Режим Split
toolbar-set-records = Завантаження та історія

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (лише на вебсайтах)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: увімкнено. Клацніть, щоб вимкнути JavaScript для цього сайту й перезавантажити.
       *[off] JavaScript: вимкнено. Клацніть, щоб увімкнути JavaScript для цього сайту й перезавантажити.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: увімкнено. Клацніть, щоб вимкнути JavaScript для { $host } і перезавантажити.
       *[off] JavaScript: вимкнено. Клацніть, щоб увімкнути JavaScript для { $host } і перезавантажити.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: увімкнено для цього сайту вашим правилом. Клацніть, щоб вимкнути JavaScript і перезавантажити.
       *[off] JavaScript: вимкнено для цього сайту вашим правилом. Клацніть, щоб увімкнути JavaScript і перезавантажити.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: увімкнено для { $host } вашим правилом. Клацніть, щоб вимкнути JavaScript і перезавантажити.
       *[off] JavaScript: вимкнено для { $host } вашим правилом. Клацніть, щоб увімкнути JavaScript і перезавантажити.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: увімкнено (у приватному вікні змінити не можна)
       *[off] JavaScript: вимкнено (у приватному вікні змінити не можна)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: увімкнено для цього сайту вашим правилом (у приватному вікні змінити не можна)
       *[off] JavaScript: вимкнено для цього сайту вашим правилом (у приватному вікні змінити не можна)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: увімкнено для { $host } вашим правилом (у приватному вікні змінити не можна)
       *[off] JavaScript: вимкнено для { $host } вашим правилом (у приватному вікні змінити не можна)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Показати панель Workspace
toolbar-show-panel-named = Показати панель Workspace, { $name }
toolbar-devices-in-use = Використовується: { $devices }. Клацніть, щоб показати панель Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] камера
        [microphone] мікрофон
        [screen] екран
        [xr] VR-гарнітура
       *[serial] послідовний пристрій
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] камера
        [microphone] мікрофон
        [screen] екран
        [xr] VR-гарнітура
       *[serial] послідовний пристрій
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Панель Workspace
shortcuts-group-favorites = Обране
shortcuts-group-pins = Закріплені сайти
shortcuts-group-links = Посилання

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Показати або приховати панель Workspace
shortcuts-previous-workspace = Попередній Workspace
shortcuts-next-workspace = Наступний Workspace
shortcuts-new-workspace = Новий Workspace
shortcuts-move-between-areas = Перейти між панеллю адреси, панеллю Workspace і сторінкою
shortcuts-next-row = Наступний рядок
shortcuts-previous-row = Попередній рядок
shortcuts-first-row = Перший рядок
shortcuts-last-row = Останній рядок
shortcuts-extend-down = Розширити вибір униз
shortcuts-extend-up = Розширити вибір угору
shortcuts-toggle-selected = Вибрати рядок або зняти вибір
shortcuts-clear-selection = Зняти вибір
shortcuts-go-to-row-by-name = Перейти до рядка за назвою
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Введіть перші літери назви
shortcuts-open-group = Розгорнути групу
shortcuts-close-group = Згорнути групу або перейти до групи рядка
shortcuts-activate-row = Показати вкладку або розгорнути чи згорнути групу
shortcuts-rename = Перейменувати
shortcuts-close-row = Закрити вкладку або видалити групу
shortcuts-move-up = Перемістити вгору
shortcuts-move-down = Перемістити вниз
shortcuts-move-into-group = Перемістити до групи вище
shortcuts-move-out-of-group = Перемістити з групи
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Наступна область у Split
shortcuts-previous-pane = Попередня область у Split
shortcuts-move-pane-left = Перемістити область ліворуч у Split
shortcuts-move-pane-right = Перемістити область праворуч у Split
shortcuts-row-menu = Відкрити меню рядка
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Розширити або звузити панель Workspace, на її краю

## Favorites' shortcuts

shortcuts-favorite-menu = Відкрити меню елемента обраного в меню “Обране”
shortcuts-move-between-favorites = Переходити між елементами обраного на домівці
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Клавіші зі стрілками
shortcuts-move-favorite-left = Перемістити елемент обраного ліворуч на домівці
shortcuts-move-favorite-right = Перемістити елемент обраного праворуч на домівці
shortcuts-add-favorite = Додати сторінку до обраного
shortcuts-manage-favorites = Керувати обраним

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Перейти до закріпленого сайту { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Відкрити посилання в Quick Peek
shortcuts-toggle-history = Показати або приховати історію
shortcuts-show-history = Показати історію
shortcuts-full-screen = На весь екран
shortcuts-reader-view = Режим читання
shortcuts-search-web = Шукати в інтернеті
shortcuts-split-tab = Розділити вкладку або додати область до її Split
shortcuts-separate-split = Роз'єднати Split
shortcuts-toggle-markup = Почати або завершити Markup
shortcuts-copy-clean-address = Копіювати адресу сторінки без параметрів стеження
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } або { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Повернути
favorites-menu-redo = Повторити
favorites-menu-open = Відкрити
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Відкрити в
favorites-menu-open-window = Відкрити в новому вікні
favorites-menu-open-private = Відкрити в приватному вікні
# Opens every favorite in a folder.
favorites-menu-open-all = Відкрити все
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Закріпити
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Перемістити в обране
favorites-menu-pin-here = Закріпити в цьому Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Показувати в
favorites-menu-rename = Перейменувати
favorites-menu-edit-address = Змінити адресу
favorites-menu-delete = Видалити
favorites-menu-cut = Вирізати
favorites-menu-copy = Копіювати
favorites-menu-paste = Вставити
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Перемістити до
favorites-menu-move-up = Перемістити вгору
favorites-menu-move-down = Перемістити вниз
favorites-menu-move-left = Перемістити ліворуч
favorites-menu-move-right = Перемістити праворуч
favorites-menu-sort-by-name = Впорядкувати за назвою
favorites-menu-new-folder = Нова тека
favorites-menu-new-separator = Новий роздільник
favorites-menu-export = Експортувати…
favorites-menu-manage = Керувати обраним…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Перейменувати…
favorites-menu-edit-address-dialog = Змінити адресу…
favorites-menu-new-folder-dialog = Нова тека…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Лише на цьому пристрої
# The folder that holds every favorite.
favorites-menu-root-folder = Обране
favorites-menu-untitled-folder = Тека без назви
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = у теці “{ $folder }”

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Відкрити { $count } вкладку?
        [few] Відкрити { $count } вкладки?
        [many] Відкрити { $count } вкладок?
       *[other] Відкрити { $count } вкладок?
    }
favorites-menu-open-tabs-body = Якщо відкрити стільки вкладок одночасно, { -brand-short-name } може сповільнитися.
favorites-menu-open-tabs-warn = Попереджати, коли відкриття кількох вкладок може сповільнити { -brand-short-name }
favorites-menu-open-tabs-confirm = Відкрити вкладки

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Перейменувати елемент обраного
favorites-menu-rename-folder-title = Перейменувати теку
favorites-menu-rename-pin-title = Перейменувати закріплений сайт
favorites-menu-rename-pin-folder-title = Перейменувати теку закріплених сайтів
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Назва
favorites-menu-rename-confirm = Перейменувати
favorites-menu-edit-address-title = Змінити адресу
# The label of the field for a favorite's address.
favorites-menu-address-field = Адреса
favorites-menu-address-invalid = Це не адреса, яку { -brand-short-name } може відкрити.
favorites-menu-edit-address-confirm = Зберегти
favorites-menu-delete-folder-title = Видалити теку “{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] У теці { $count } елемент обраного. Команда “Повернути” в цьому меню відновить видалене.
        [few] У теці { $count } елементи обраного. Команда “Повернути” в цьому меню відновить видалене.
        [many] У теці { $count } елементів обраного. Команда “Повернути” в цьому меню відновить видалене.
       *[other] У теці { $count } елементів обраного. Команда “Повернути” в цьому меню відновить видалене.
    }
favorites-menu-delete-folder-confirm = Видалити теку
favorites-menu-new-folder-title = Нова тека
favorites-menu-new-pin-folder-title = Створити теку закріплених сайтів
favorites-menu-new-folder-confirm = Створити

## Manage Favorites

favorites-menu-editor-empty = Ви ще нічого не додали до обраного.
favorites-menu-editor-no-matches = В обраному немає нічого, що відповідає вашому пошуку.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Нова тека
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Відкрити
favorites-menu-editor-key-rename = Перейменувати
favorites-menu-editor-key-delete = Видалити
favorites-menu-editor-key-move = Перемістити
favorites-menu-editor-key-undo = Повернути
favorites-menu-editor-key-close = Закрити
# The dialog's title.
favorites-menu-editor-title = Керувати обраним
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Пошук в обраному
    .aria-label = Пошук в обраному
# The button that makes a folder.
favorites-menu-editor-new-folder = Нова тека
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Назва
favorites-menu-editor-column-address = Адреса
favorites-menu-editor-column-folder = Тека
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Обране
favorites-menu-editor-done = Готово

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Видалено { $favorites } елемент обраного
        [few] Видалено { $favorites } елементи обраного
        [many] Видалено { $favorites } елементів обраного
       *[other] Видалено { $favorites } елементів обраного
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Видалено { $folders } теку
        [few] Видалено { $folders } теки
        [many] Видалено { $folders } тек
       *[other] Видалено { $folders } тек
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Видалено { $separators } роздільник
        [few] Видалено { $separators } роздільники
        [many] Видалено { $separators } роздільників
       *[other] Видалено { $separators } роздільників
    }
favorites-menu-editor-deleted-favorite-folder =
    Видалено { $favorites ->
        [one] { $favorites } елемент обраного
        [few] { $favorites } елементи обраного
        [many] { $favorites } елементів обраного
       *[other] { $favorites } елементів обраного
    } і { $folders ->
        [one] { $folders } теку
        [few] { $folders } теки
        [many] { $folders } тек
       *[other] { $folders } тек
    }
favorites-menu-editor-deleted-favorite-separator =
    Видалено { $favorites ->
        [one] { $favorites } елемент обраного
        [few] { $favorites } елементи обраного
        [many] { $favorites } елементів обраного
       *[other] { $favorites } елементів обраного
    } і { $separators ->
        [one] { $separators } роздільник
        [few] { $separators } роздільники
        [many] { $separators } роздільників
       *[other] { $separators } роздільників
    }
favorites-menu-editor-deleted-folder-separator =
    Видалено { $folders ->
        [one] { $folders } теку
        [few] { $folders } теки
        [many] { $folders } тек
       *[other] { $folders } тек
    } і { $separators ->
        [one] { $separators } роздільник
        [few] { $separators } роздільники
        [many] { $separators } роздільників
       *[other] { $separators } роздільників
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Видалено { $favorites ->
        [one] { $favorites } елемент обраного
        [few] { $favorites } елементи обраного
        [many] { $favorites } елементів обраного
       *[other] { $favorites } елементів обраного
    }, { $folders ->
        [one] { $folders } теку
        [few] { $folders } теки
        [many] { $folders } тек
       *[other] { $folders } тек
    } і { $separators ->
        [one] { $separators } роздільник
        [few] { $separators } роздільники
        [many] { $separators } роздільників
       *[other] { $separators } роздільників
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Увімкнено на
extensions-menu-enabled-on-site = Увімкнено на { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Закріпити на панелі інструментів
extensions-menu-unpin = Відкріпити від панелі інструментів
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Закріпити на панелі інструментів
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Закріпити на панелі інструментів у
extensions-menu-select-all = Вибрати все
extensions-menu-deselect-all = Зняти вибір з усіх
extensions-menu-view-in-sidebar = Переглянути в бічній панелі
extensions-menu-manage = Керувати розширенням
extensions-menu-disable = Вимкнути розширення…
extensions-menu-remove = Вилучити розширення
extensions-menu-disable-title = Вимкнути { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = Розширення { $name } зникне з меню розширень і не працюватиме на жодному сайті. Знову увімкнути { $name } можна в розділі Налаштування › Розширення.
extensions-menu-disable-confirm = Вимкнути

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Не може нічого бачити чи змінювати на { $site }
extensions-menu-can-one = Може { $first }
extensions-menu-can-two = Може { $first } і { $second }
extensions-menu-can-three = Може { $first }, { $second } і { $third }
extensions-menu-can-four = Може { $first }, { $second }, { $third } і { $fourth }
extensions-menu-can-pages = читати і змінювати сторінки на { $site }
extensions-menu-can-requests = бачити кожне з'єднання, яке встановлюють сторінки на { $site }
extensions-menu-can-block = бачити і блокувати кожне з'єднання, яке встановлюють сторінки на { $site }
extensions-menu-can-cookies = читати і змінювати файли cookie з { $site }
extensions-menu-can-navigation = бачити, які сторінки на { $site } ви відкриваєте

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Відкрити посилання в Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Відкрити посилання у вікні Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Відкрити посилання у Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Відкрити посилання в ізольованій вкладці
page-menu-add-link-favorite = Додати посилання до обраного
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Почати Markup
page-menu-exit-markup = Завершити Markup

## The Reload button's menu

page-menu-reload = Оновити
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Оновити без кешу
page-menu-clear-cache-reload = Стерти кеш сайту й оновити

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Приватний Peek
peek-tag-tooltip = Це вікно Peek не належить до жодного Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Це вікно Peek не належить до жодного Workspace, і { -brand-short-name } перемістить його в Історія › Архівовані вкладки, якщо ви не користуватиметеся ним { $time }.
peek-tag-private-tooltip = Це приватне вікно Peek закриється, коли ви закриєте приватне вікно, з якого його відкрили.
peek-tag-private-tooltip-idle = Це приватне вікно Peek закриється, коли ви закриєте приватне вікно, з якого його відкрили, або якщо ви не користуватиметеся ним { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } тиждень
        [few] { $count } тижні
        [many] { $count } тижнів
       *[other] { $count } тижнів
    }
peek-idle-days =
    { $count ->
        [one] { $count } день
        [few] { $count } дні
        [many] { $count } днів
       *[other] { $count } днів
    }
peek-idle-hours =
    { $count ->
        [one] { $count } годину
        [few] { $count } години
        [many] { $count } годин
       *[other] { $count } годин
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } хвилину
        [few] { $count } хвилини
        [many] { $count } хвилин
       *[other] { $count } хвилин
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Вікна Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = щойно
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Закрити
peek-switcher-close-named = Закрити { $title }
peek-switcher-close-all = Закрити всі вікна Peek

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace “{ $name }”
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace без назви
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Відкрити у “{ $name }”
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Відкрити у { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Відкрити в приватному вікні
peek-open-private-label = Відкрити: { $name }
peek-open-private-name = Приватне вікно
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Відкрити в іншому Workspace
peek-open-new-window = Відкрити в новому вікні ({ $click })
peek-open-in-new-window = Відкрити у { $workspace } в новому вікні
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Ізольовано: сайти тут не бачать входів з інших Workspace
peek-isolated-hint = Ізольовано. Можливо, вам доведеться увійти знову.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Цю сторінку неможливо відкрити у { $workspace }
peek-cant-open-body-signed-in = У цьому вікні Peek діють входи іншого Workspace, тому сторінку довелося б завантажити заново у { $workspace }, а цю сторінку так завантажити неможливо.
peek-cant-open-body-isolated = { $workspace } ізольований, тому сторінку довелося б завантажити заново у { $workspace }, а цю сторінку так завантажити неможливо.
peek-cant-open-body-own-sign-ins = Сторінка в цьому вікні Peek має власні входи на сайти, тому її довелося б завантажити заново у { $workspace }, а цю сторінку так завантажити неможливо.
peek-cant-open-confirm = OK
peek-reload-title = Відкрити у { $workspace }?
peek-reload-body-signed-in = У цьому вікні Peek діють входи іншого Workspace, тому сторінка перезавантажиться з тими входами, які має { $workspace }, і вам, можливо, доведеться увійти знову. Сторінка втратить історію переходів і все, що на ній було введено.
peek-reload-body-isolated = { $workspace } ізольований, тому сторінка перезавантажиться з тими входами, які має { $workspace }, і вам, можливо, доведеться увійти знову. Сторінка втратить історію переходів і все, що на ній було введено.
peek-reload-body-own-sign-ins = Сторінка в цьому вікні Peek має власні входи на сайти, тому вона перезавантажиться з тими входами, які має { $workspace }, і вам, можливо, доведеться увійти знову. Сторінка втратить історію переходів і все, що на ній було введено.
peek-reload-quiet = Не нагадувати про перезавантаження посилань в ізольованих Workspace
peek-reload-confirm = Відкрити

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking відкрив це посилання у { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Налаштування

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Копіювати адресу
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Відкрити у Split
quick-peek-open-as-tab = Відкрити як вкладку
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Закрити Quick Peek
quick-peek-close-tooltip = Закрити ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Із { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Показати цю сторінку поруч із цією вкладкою у Split
quick-peek-split-join = Додати цю сторінку до цього Split
quick-peek-split-full =
    { $count ->
        [few] Режим Split вміщує { $count } сторінки, і цей Split заповнено
       *[other] Режим Split вміщує { $count } сторінок, і цей Split заповнено
    }
quick-peek-split-pin = Створити Split неможливо, бо сторінка, з якої ви відкрили цей Quick Peek, є закріпленим сайтом

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Пошук в історії
# The button that opens the menu of groupings and orders below.
history-group-by = Групувати за
# The name of the switch between the four lists below.
history-lists-label = Показувати
history-list-all = Усе
history-list-closed = Закриті
history-list-archived = Архівовані
# Closed tabs that had text typed into their page.
history-list-drafts = Чернетки
# The name of the switch between the two scopes below.
history-scope-label = Показувати з
history-scope-this-workspace = Цей Workspace
history-scope-all-workspaces = Усі Workspace
# The list's name.
history-list-label = Історія
# The panel's page's title.
history-panel-title = Історія
history-clear-recent = Стерти недавню історію…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Стерти недавню історію

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Датою
history-group-site = Сайтом
history-group-date-site = Датою і сайтом
history-group-none = Не групувати
history-sort-recent = Найновіші
history-sort-visited = Найчастіше відвідувані

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Чернетка
history-mark-closed = Закрито
history-mark-archived = Архівовано
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, відновлено
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Видалений Workspace

## The list with nothing to show

history-empty-this-workspace = У цьому Workspace немає історії
history-empty-all = Історії немає
# Nothing matches the search.
history-empty-matches = Нічого не знайдено
history-empty-archived = Немає архівованих вкладок
history-empty-closed = Немає закритих вкладок
history-empty-drafts = Немає чернеток

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Відновити вкладку
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Копіювати введений текст
history-menu-copy-address = Копіювати адресу
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Копіювати чисту адресу
history-menu-delete-closed-tab = Видалити закриту вкладку
history-menu-delete-archived-tab = Видалити архівовану вкладку
history-menu-delete-page = Видалити сторінку
history-menu-open-here = Відкрити в цьому Workspace
history-menu-open-there = Відкрити у “{ $name }”
history-menu-open-peek = Відкрити у вікні Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Відкрити в Quick Peek
history-menu-split = Розділити з цією вкладкою
history-menu-create-markup = Почати Markup
history-menu-forget-site = Забути про цей сайт…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Стерти недавню історію
history-clear-data-title = Стерти дані перегляду
history-clear-on-close-title = Стирати під час закриття { -brand-short-name }
history-clear-confirm = Стерти
history-clear-on-close-confirm = Зберегти зміни
# On the button while the clear runs.
history-clearing = Стирання…
# The name of the menu of time ranges.
history-clear-range-label = Проміжок часу
history-clear-cancel = Скасувати

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Остання година
history-clear-range-two-hours = Останні дві години
history-clear-range-four-hours = Останні чотири години
history-clear-range-today = Від { $time }
history-clear-range-everything = Усе

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Історія переглядів та завантажень
history-clear-history-note = { -brand-short-name } забуде сайти, які ви відвідали, і файли, які ви завантажили.
history-clear-cookies = Файли cookie та дані сайтів
history-clear-cookies-note = Ви вийдете з облікових записів на сайтах, а ваші кошики покупок спорожніють.
history-clear-cache = Тимчасові кешовані файли та сторінки
history-clear-cache-note = { -brand-short-name } видалить збережені копії сторінок і файлів, які допомагають сайтам завантажуватися швидше.
history-clear-forms = Збережена інформація заповнених форм
history-clear-forms-note = { -brand-short-name } забуде імена, адреси електронної пошти та все інше, що ви вводили у форми.
history-clear-site-settings = Налаштування сайтів
history-clear-site-settings-note = { -brand-short-name } поверне до типових дозволи і налаштування, які ви змінили для сайтів.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } поверне до типових дозволи і масштаб, які ви змінили для сайтів за цей проміжок часу. Решта ваших налаштувань сайтів залишиться, якщо ви не виберете “Усе”.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Чия історія
history-clear-scope-device = Історія цього пристрою
history-clear-scope-all = Історія всіх пристроїв
history-clear-scope-note = Частина історії може залишитися на ваших інших пристроях.
history-clear-everything-warning = { -brand-short-name } зітре все, що ви позначили, і цю дію неможливо скасувати.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Повідомлення
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Цей пристрій не синхронізується з вашим іншим пристроєм
notices-pairing-refused = Код з вашого іншого пристрою не спрацював.
notices-pairing-stopped = { -brand-short-name } припинив шукати код з вашого іншого пристрою.
notices-pairing-enter-code = Ввести код ще раз
notices-pairing-dismiss = Не зараз
notices-search-title = Вашу пошукову систему змінено
notices-search-engine-removed = Пошукова система { $oldEngine } більше не доступна в { -brand-short-name }. Тепер ви шукаєте за допомогою { $newEngine }.
notices-search-settings-reset = { -brand-short-name } не зміг прочитати ваші налаштування пошуку. Тепер ви шукаєте за допомогою { $newEngine }.
notices-search-settings = Налаштування пошуку
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Закрийте іншу копію { -brand-short-name }, щоб завершити оновлення.
notices-update-other-copy-restart = Однаково оновити й перезапустити
notices-update-other-copy-dismiss = Не зараз
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Закріпити на панелі інструментів

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Історія
sidebar-markup-notes = Нотатки Markup
sidebar-close = Закрити бічну панель
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Змінити розмір бічної панелі

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Повернути
# The button that closes the message.
undo-dismiss = Закрити
