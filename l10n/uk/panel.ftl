# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Нова вкладка
panel-new-group-button = Нова група
panel-favorites-button = Обране
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Керувати обраним…
panel-feedback-button = Надіслати відгук
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Змінити розмір панелі
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Вкладки у “{ $name }”
panel-tree-label-no-workspace = Вкладки

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace без назви
panel-untitled-group = Група без назви
# The name of a tab that shows a blank page.
panel-new-tab-name = Нова вкладка

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Workspace ще немає
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Ізольовано
panel-switcher-label = Поточний Workspace: { $name }
panel-switcher-label-agent = Поточний Workspace: { $name }, керує { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Ізольовано: сайти тут не бачать входів з інших Workspace
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace агента
panel-workspace-elsewhere = Цей Workspace показано в іншому вікні
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }
panel-workspaces-agents-caption = Workspace агентів
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspace пристроїв
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = щойно
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Новий Workspace…
panel-workspace-open-in-new-window = Відкрити в новому вікні
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } або { $click }
panel-workspace-stop-agent = Зупинити агента
panel-workspace-resume-agent = Відновити роботу агента
panel-workspace-permissions = Дозволи…
panel-workspace-agent-permissions = Дозволи: { $agent }…
panel-workspace-edit = Змінити…
panel-workspace-isolate = Ізолювати Workspace…
panel-workspace-share = Скасувати ізоляцію Workspace…
panel-workspace-delete = Видалити Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = Новий Workspace…
panel-strip-show = Показати смугу
panel-strip-hide = Приховати смугу
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label = { $app }, { $count } Workspace
panel-strip-names-all = Показувати назву кожного Workspace
panel-strip-names-none = Приховати назви Workspace
# A submenu that holds the two entries below.
panel-strip-names-show = Показувати назви Workspace
panel-strip-names-show-all = Для кожного Workspace
panel-strip-names-show-current = Для поточного Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Оновити
panel-row-show-hidden = Показати приховані елементи
panel-row-open-feed-site = Відкрити вебсайт
panel-row-back-to-item = Перейти на початкову сторінку
panel-row-open-in-new-tab = Відкрити в новій вкладці
panel-row-mark-unread = Позначити непрочитаним
panel-row-add-tab = Нова вкладка
panel-row-add-group = Нова група
panel-row-rename = Перейменувати
# Removes the name the user gave a tab.
panel-row-clear-label = Прибрати назву
panel-row-edit = Змінити…
panel-row-duplicate = Дублювати
panel-row-copy-markdown-link = Копіювати посилання Markdown
panel-row-copy-clean-address = Копіювати чисту адресу
panel-row-pin = Закріпити
panel-row-pin-here = Закріпити в цьому Workspace
panel-row-favorite-add = Додати до обраного
panel-row-favorite-remove = Вилучити з обраного
panel-row-move-group-to-favorites = Перемістити групу в обране
panel-row-move-before = Перемістити вгору
panel-row-move-after = Перемістити вниз
# A submenu that lists groups.
panel-row-move-to-group = Перемістити до групи
# In the Move to Group submenu: out of every group.
panel-row-no-group = Без групи
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Нова група…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = у групі “{ $name }”
panel-row-group-selection = Нова група з вибраного
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Перемістити до Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Перемістити у вікно Peek
panel-row-create-split = Створити Split…
# A submenu that lists splits.
panel-row-add-to-split = Додати до Split
panel-row-add-tab-to-split = Додати вкладку до Split…
# Takes a split apart into tabs.
panel-row-separate = Роз'єднати
panel-row-move-pane-left = Перемістити область ліворуч
panel-row-move-pane-right = Перемістити область праворуч
panel-row-rename-split = Перейменувати Split…
panel-row-unload = Приспати
panel-row-keep-loaded = Не присипляти
panel-row-never-archive = Ніколи не архівувати
panel-row-isolate-tab = Ізолювати вкладку…
panel-row-share-tab = Скасувати ізоляцію вкладки…
panel-row-archive-tab = Архівувати вкладку
panel-row-archive-split = Архівувати Split
panel-row-archive-tabs = Архівувати вкладки
panel-row-close = Закрити
# Closes every page of a split.
panel-row-close-all = Закрити всі
# Closes both pages of a split of two.
panel-row-close-both = Закрити обидві
panel-row-reopen-tab = Відновити останню закриту вкладку
panel-row-delete-group = Видалити групу…
panel-row-delete-workspace = Видалити Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Дублювати вкладку
panel-tab-menu-rename = Перейменувати вкладку…
panel-tab-menu-clear-label = Прибрати назву вкладки
panel-tab-menu-pin = Закріпити вкладку
panel-tab-menu-move-pin-to-favorites = Перемістити закріплений сайт в обране
panel-tab-menu-unpin = Відкріпити
panel-tab-menu-pin-here = Закріпити вкладку в цьому Workspace
panel-tab-menu-move-before = Перемістити вкладку вгору
panel-tab-menu-move-after = Перемістити вкладку вниз
panel-tab-menu-unload = Приспати вкладку
panel-tab-menu-keep-loaded = Не присипляти вкладку

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Оновити
panel-row-back-to-item-tooltip = Перейти на початкову сторінку
panel-row-new-tab-tooltip = Нова вкладка
panel-row-close-tab-tooltip = Закрити вкладку ({ $shortcut })
panel-row-isolated-tooltip = Ізольовано: сайти в цій вкладці не бачать ваших інших входів
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Неможливо відкрити на цьому пристрої
panel-row-described-not-loaded = не завантажено
panel-row-described-isolated = ізольовано
panel-row-described-unread = непрочитане
panel-row-described-you-control = цим Workspace керуєте ви
panel-row-described-agent-controls = керує { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = група
panel-row-described-unread-count = непрочитаних: { $count }
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = показано лише вибрану вкладку
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Режим Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Виберіть сторінку
panel-split-pane-choose-tooltip = Нова область: виберіть сторінку

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Ви вийшли
panel-feed-offline = Немає з'єднання
panel-feed-service-error = Помилка сервісу
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = ви вийшли
panel-feed-offline-described = немає з'єднання
panel-feed-service-error-described = помилка сервісу
panel-feed-sign-in = Увійти
panel-feed-try-again = Повторити спробу
panel-feed-updated = Оновлено { $ago }.
panel-feed-updated-just-now = Оновлено менше хвилини тому.
panel-feed-site-sign-in = Увійдіть на цей вебсайт, щоб відкривати його елементи.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Дописів немає
# Any other feed with no items.
panel-feed-empty = Усе переглянуто

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Нова група
panel-drop-create-split = Створити Split
panel-drop-join-split = Додати до Split
panel-drop-merge-splits = Об'єднати Split
# The split under the pointer is full.
panel-drop-split-full =
    { $count ->
        [one] Щонайбільше { $count } сторінка
        [few] Щонайбільше { $count } сторінки
        [many] Щонайбільше { $count } сторінок
       *[other] Щонайбільше { $count } сторінок
    }
panel-drag-tab-count =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Призупинити медіа
panel-media-play = Відтворити медіа
panel-media-mute = Вимкнути звук
panel-media-unmute = Увімкнути звук
panel-media-pause-named = Призупинити: { $name }
panel-media-play-named = Відтворити: { $name }
panel-media-mute-named = Вимкнути звук: { $name }
panel-media-unmute-named = Увімкнути звук: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = і ще { $count }
# The card's name.
panel-media-card-label = Зараз відтворюється
panel-media-go-to-tab = Перейти до вкладки
panel-media-go-to-tab-named = Перейти до вкладки: { $name }, { $place }
panel-media-in-workspace = У Workspace “{ $workspace }”
# The name of the slider that shows how far the media has played.
panel-media-position-label = Позиція
panel-media-position-value = { $position } з { $length }
panel-media-picture-in-picture = Дивитися в режимі “Зображення в зображенні”
panel-media-toggle-pause = Пауза
panel-media-toggle-play = Відтворити
panel-media-previous = Попередня доріжка
panel-media-next = Наступна доріжка
panel-media-stop = Зупинити

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Закріплені сайти
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Відпустіть, щоб закріпити
panel-pins-untitled = Закріплений сайт без назви
# The name a new pin folder starts with.
panel-pins-untitled-folder = Тека закріплених сайтів без назви
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] Ще { $count } закріплений сайт
        [few] Ще { $count } закріплені сайти
        [many] Ще { $count } закріплених сайтів
       *[other] Ще { $count } закріплених сайтів
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Назад до “{ $name }”
panel-pins-back-to-saved-page = Назад до збереженої сторінки
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = ізольовано
panel-pins-described-isolated = { $description }, ізольовано
panel-pins-new-folder = Нова тека закріплених сайтів…
panel-pins-menu-reset = Назад до збереженої сторінки
panel-pins-menu-save-current = Зберегти поточну сторінку як цей закріплений сайт
panel-pins-menu-rename = Перейменувати…
panel-pins-menu-edit-address = Змінити адресу…
panel-pins-menu-duplicate = Дублювати
panel-pins-menu-copy-markdown-link = Копіювати посилання Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Показувати закріплений сайт у
panel-pins-show-folder-in = Показувати теку в
panel-pins-show-in-all = Вибрати все
panel-pins-show-in-none = Зняти вибір з усіх
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Перемістити до теки закріплених сайтів
panel-pins-menu-unload = Приспати
panel-pins-menu-keep-loaded = Не присипляти
panel-pins-menu-close-page = Закрити сторінку (сайт залишиться закріпленим)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Перемістити вміст у рядок
panel-pins-menu-unpin = Відкріпити
panel-pins-menu-move-to-favorites = Перемістити в обране
panel-pins-menu-delete = Видалити
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Створити теку закріплених сайтів
panel-pins-create-folder-name = Назва
panel-pins-create-folder-confirm = Створити
# The three below are shown with an Undo button.
panel-pins-deleted = Закріплений сайт “{ $name }” видалено
panel-pins-moved-to-favorites = “{ $name }” переміщено в обране
panel-pins-unpinned = “{ $name }” відкріплено

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Недавні вкладки у “{ $workspace }”
panel-tab-switcher-heading-no-workspace = Недавні вкладки
panel-tab-switcher-next = Наступна
panel-tab-switcher-previous = Попередня
panel-tab-switcher-browse = Переглянути
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Відпустіть { $key } Перейти
panel-tab-switcher-switch = Перейти
panel-tab-switcher-cancel = Скасувати
panel-tab-switcher-close-tab = Закрити вкладку
panel-tab-switcher-close-both = Закрити обидві
panel-tab-switcher-close-all = Закрити всі
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Закріплений сайт

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Закрито { $count } вкладку
        [few] Закрито { $count } вкладки
        [many] Закрито { $count } вкладок
       *[other] Закрито { $count } вкладок
    }
panel-undo-closed-isolated-tab = Закрито ізольовану вкладку
panel-undo-closed-typed-page = Закрито сторінку, на якій ви вводили текст
panel-undo-closed-split = Закрито Split
panel-undo-deleted-group = Групу “{ $name }” видалено
panel-undo-moved-group-to-favorites = Групу “{ $name }” переміщено в обране
panel-undo-pinned-group = Групу “{ $name }” закріплено
panel-undo-deleted-workspace = Workspace “{ $name }” видалено

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Перейменувати Workspace
panel-rename-title-group = Перейменувати групу
panel-rename-tab-title = Перейменувати вкладку
panel-rename-tab-body = Вкладка без назви показує заголовок своєї сторінки.
panel-rename-split-title = Перейменувати Split
panel-rename-split-body = Split без назви показує заголовки своїх сторінок.
# The label of a name's text field.
panel-name-field = Назва
panel-rename-confirm = Перейменувати

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Новий Workspace
panel-new-group-title = Нова група
panel-new-feed-title = Новий Satellite Feed
panel-edit-title-workspace = Змінити Workspace
panel-edit-title-group = Змінити групу
panel-edit-title-tab = Змінити вкладку
panel-edit-feed-title = Змінити Satellite Feed
panel-container-create = Створити
panel-container-save = Зберегти
panel-container-cancel = Скасувати
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Ізолювати цей Workspace
panel-form-isolate-note = Сайти в цьому Workspace отримують власні входи і не бачать ваших входів з інших Workspace.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Архівувати неактивні вкладки
panel-form-emoji = Емодзі
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Додати…
panel-form-name-empty = Назва не може бути порожньою.
panel-edit-agent-color-locked = Workspace агентів зберігають власний колір.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Типово ({ $choice })
panel-form-colors-overridden = Розширення { $extension } перевизначає ці кольори. Прозорість усе одно застосовується.
panel-form-color-overridden = Розширення { $extension } перевизначає цей колір.
panel-form-look-not-saved = Не вдалося зберегти колір або емодзі.
panel-form-not-saved = Не вдалося зберегти ваші зміни.
panel-delete-workspace-confirm = Видалити Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Колір
panel-color-default = Типовий колір { -brand-short-name }
panel-color-custom = Власний колір
panel-color-white = Білий
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, темний
panel-color-preset-light = { $color }, світлий
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Відтінок і насиченість
panel-color-wheel-value = відтінок { $hue }°, насиченість { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Кут градієнта
panel-color-gradient = Градієнт
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Початок
panel-color-end = Кінець
panel-color-start-label = Початковий колір
panel-color-end-label = Кінцевий колір
panel-color-add-end = Додати кінцевий колір
panel-color-remove-end = Вилучити кінцевий колір
# A slider that makes the color lighter or darker.
panel-color-shade = Тон
# The Shade slider's value.
panel-color-shade-dark = Темніше на { $percent }%
panel-color-shade-light = Світліше на { $percent }%
panel-color-transparency = Прозорість
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Почати з вашої теми Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Змінити в налаштуваннях

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } ще не готовий. Теку не змінено.
panel-folder-key-not-saved = { -brand-short-name } не зміг зберегти ключ синхронізації на цьому пристрої. Теку синхронізації не змінено.
panel-folder-key-found = { -brand-short-name } знайшов ваш ключ синхронізації з попереднього встановлення. Ваші Workspace знову синхронізуються.
panel-folder-not-found = { -brand-short-name } не може знайти теку. Якщо тека розташована на диску, під'єднайте диск.
panel-folder-not-reached = { -brand-short-name } не може дістатися до теки. { -brand-short-name } синхронізує, щойно тека стане доступною.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Почати заново з новим ключем синхронізації?
panel-start-over-body = { -brand-short-name } створить новий ключ синхронізації для цього пристрою. Інші пристрої припинять синхронізацію, доки ви не додасте кожен із них заново. Якщо на цьому пристрої ще є старий ключ синхронізації, { -brand-short-name } видалить файли старого ключа з теки синхронізації.
panel-start-over-confirm = Почати заново
panel-restore-not-a-key = Цей текст не є резервним ключем. Перевірте резервний ключ.
panel-restore-no-folder = Спершу виберіть теку синхронізації.
panel-restore-unreachable = { -brand-short-name } не може дістатися до теки синхронізації. Повторіть спробу, коли тека синхронізації стане доступною.
panel-restore-mismatch = Резервний ключ не підходить до Workspace у теці синхронізації.
panel-restore-done = Ваші Workspace відновлено, і вони синхронізуються.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Агент
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Видалити Workspace “{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] { $count } вкладку в цьому Workspace теж буде закрито.
        [few] { $count } вкладки в цьому Workspace теж буде закрито.
        [many] { $count } вкладок у цьому Workspace теж буде закрито.
       *[other] { $count } вкладок у цьому Workspace теж буде закрито.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] { $count } групу в цьому Workspace теж буде закрито.
        [few] { $count } групи в цьому Workspace теж буде закрито.
        [many] { $count } груп у цьому Workspace теж буде закрито.
       *[other] { $count } груп у цьому Workspace теж буде закрито.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Ізолювати Workspace “{ $name }”?
panel-isolate-workspace-body = Сайти в цьому Workspace не бачитимуть ваших входів з інших Workspace. Кожна вкладка в цьому Workspace перезавантажиться, і на сайтах, якими ви тут користуєтеся, доведеться увійти знову.
panel-isolate-workspace-confirm = Ізолювати Workspace
panel-share-workspace-title = Скасувати ізоляцію Workspace “{ $name }”?
panel-share-workspace-body = Вкладки цього Workspace матимуть спільні входи з вашими іншими Workspace. Кожна вкладка в цьому Workspace перезавантажиться, а входи і дані сайтів, що зберігалися лише тут, буде видалено.
panel-share-workspace-confirm = Скасувати ізоляцію
panel-isolate-tab-title = Ізолювати цю вкладку?
panel-isolate-tab-body = Ізольована вкладка зберігає входи на сайти окремо від Workspace.
panel-isolate-tab-confirm = Ізолювати
# The name of the three choices below.
panel-isolate-tab-sign-ins = Входи на { $site }
panel-isolate-tab-sign-ins-move = Перенести входи на { $site } до вкладки
panel-isolate-tab-sign-ins-copy = Скопіювати входи на { $site } до вкладки
panel-isolate-tab-sign-ins-signed-out = Почати без входу на { $site }
panel-share-tab-title = Скасувати ізоляцію цієї вкладки?
panel-share-tab-body = Вкладка перезавантажиться з входами вашого Workspace, а { -brand-short-name } видалить власні входи і дані сайтів цієї вкладки.
panel-share-tab-confirm = Скасувати ізоляцію

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] Перемістити цю вкладку до “{ $name }”?
        [one] Перемістити { $count } вкладку до “{ $name }”?
        [few] Перемістити { $count } вкладки до “{ $name }”?
        [many] Перемістити { $count } вкладок до “{ $name }”?
       *[other] Перемістити { $count } вкладок до “{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [1] Перемістити
       *[other] Перемістити вкладки
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [1] “{ $name }” – ізольований Workspace, де сайти не бачать входів з ваших інших Workspace. Вкладка перезавантажиться у “{ $name }”, і вам, можливо, доведеться увійти знову.
       *[other] “{ $name }” – ізольований Workspace, де сайти не бачать входів з ваших інших Workspace. Вкладки перезавантажаться у “{ $name }”, і вам, можливо, доведеться увійти знову.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] Ця вкладка залишає ізольований Workspace і перезавантажиться у “{ $name }” з вашими входами. Можливо, вам доведеться увійти знову.
        [one] { $count } вкладка залишає ізольований Workspace і перезавантажиться у “{ $name }” з вашими входами. Можливо, вам доведеться увійти знову.
        [few] { $count } вкладки залишають ізольований Workspace і перезавантажаться у “{ $name }” з вашими входами. Можливо, вам доведеться увійти знову.
        [many] { $count } вкладок залишають ізольований Workspace і перезавантажаться у “{ $name }” з вашими входами. Можливо, вам доведеться увійти знову.
       *[other] { $count } вкладок залишають ізольований Workspace і перезавантажаться у “{ $name }” з вашими входами. Можливо, вам доведеться увійти знову.
    }
panel-move-across-body-separate =
    { $count ->
        [1] Ця вкладка перезавантажиться у “{ $name }”, де входи на сайти окремі. Можливо, вам доведеться увійти знову.
        [one] { $count } вкладка перезавантажиться у “{ $name }”, де входи на сайти окремі. Можливо, вам доведеться увійти знову.
        [few] { $count } вкладки перезавантажаться у “{ $name }”, де входи на сайти окремі. Можливо, вам доведеться увійти знову.
        [many] { $count } вкладок перезавантажаться у “{ $name }”, де входи на сайти окремі. Можливо, вам доведеться увійти знову.
       *[other] { $count } вкладок перезавантажаться у “{ $name }”, де входи на сайти окремі. Можливо, вам доведеться увійти знову.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] Передати цю вкладку агентові “{ $agent }”?
        [one] Передати { $count } вкладку агентові “{ $agent }”?
        [few] Передати { $count } вкладки агентові “{ $agent }”?
        [many] Передати { $count } вкладок агентові “{ $agent }”?
       *[other] Передати { $count } вкладок агентові “{ $agent }”?
    }
panel-hand-over-body =
    { $count ->
        [1] { $agent } може читати цю вкладку і діяти в ній.
       *[other] { $agent } може читати ці вкладки і діяти в них.
    }
panel-hand-over-warning-kept =
    { $count ->
        [1] Вкладка зберігає ваші входи на сайти, тож { $agent } може ними користуватися.
       *[other] Вкладки зберігають ваші входи на сайти, тож { $agent } може ними користуватися.
    }
panel-hand-over-warning-separate =
    { $count ->
        [1] Вкладка перезавантажиться у Workspace з окремими входами, тож { $agent } не зможе користуватися вашими.
       *[other] Вкладки перезавантажаться у Workspace з окремими входами, тож { $agent } не зможе користуватися вашими.
    }
panel-hand-over-warning-shared =
    { $count ->
        [1] Вкладка перезавантажиться з вашими входами на сайти, тож { $agent } може ними користуватися.
       *[other] Вкладки перезавантажаться з вашими входами на сайти, тож { $agent } може ними користуватися.
    }
panel-hand-over-confirm = Передати
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] Додати сторінки, які ви раніше відвідували в цій вкладці
       *[other] Додати сторінки, які ви раніше відвідували в цих вкладках
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] Дозволити { $agent } читати і додавати нотатки Markup на сайті цієї сторінки
       *[other] Дозволити { $agent } читати і додавати нотатки Markup на сайтах цих сторінок
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Видалити “{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [1] Залишити чи закрити вкладку всередині?
        [one] Залишити чи закрити { $count } вкладку всередині?
        [few] Залишити чи закрити { $count } вкладки всередині?
        [many] Залишити чи закрити { $count } вкладок усередині?
       *[other] Залишити чи закрити { $count } вкладок усередині?
    }
panel-delete-group-keep-tabs =
    { $count ->
        [1] Залишити вкладку
       *[other] Залишити вкладки
    }
panel-delete-group-close-tabs =
    { $count ->
        [1] Закрити вкладку
       *[other] Закрити вкладки
    }
panel-delete-group-body-groups =
    { $count ->
        [1] Залишити чи видалити групу всередині?
        [one] Залишити чи видалити { $count } групу всередині?
        [few] Залишити чи видалити { $count } групи всередині?
        [many] Залишити чи видалити { $count } груп усередині?
       *[other] Залишити чи видалити { $count } груп усередині?
    }
panel-delete-group-keep-groups =
    { $count ->
        [1] Залишити групу
       *[other] Залишити групи
    }
panel-delete-group-delete-groups =
    { $count ->
        [1] Видалити групу
       *[other] Видалити групи
    }
panel-delete-group-body-both = Залишити чи видалити те, що всередині? Вкладок: { $tabs }, груп: { $groups }.
panel-delete-group-keep-all = Залишити все
panel-delete-group-delete-all = Видалити все

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Цей пристрій синхронізується з вашими іншими пристроями.
panel-pairing-failed =
    { $verb ->
        [Setup] Не вдалося налаштувати: { $reason }
        [Restore] Не вдалося відновити: { $reason }
       *[Join] Не вдалося приєднатися: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } не може дістатися до вашої теки синхронізації.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } потребує доступу до В'язки ключів.
        [win] { -brand-short-name } потребує доступу до Диспетчера облікових даних Windows.
       *[other] { -brand-short-name } потребує вашої в'язки ключів.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } не може відімкнути збережений ключ синхронізації на цьому пристрої.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = спершу виберіть теку синхронізації.
panel-pairing-reason-own-unreadable = { -brand-short-name } не може прочитати Workspace на цьому пристрої.
panel-pairing-try-again = Повторити спробу
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Надати доступ
panel-pairing-send-report = Надіслати звіт…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Файли у вашій теці синхронізації завеликі для синхронізації.
panel-synced-never = Ще не синхронізовано
panel-synced-now = Щойно синхронізовано
panel-synced-minutes =
    { $count ->
        [one] Синхронізовано { $count } хвилину тому
        [few] Синхронізовано { $count } хвилини тому
        [many] Синхронізовано { $count } хвилин тому
       *[other] Синхронізовано { $count } хвилин тому
    }
panel-synced-hours =
    { $count ->
        [one] Синхронізовано { $count } годину тому
        [few] Синхронізовано { $count } години тому
        [many] Синхронізовано { $count } годин тому
       *[other] Синхронізовано { $count } годин тому
    }
panel-synced-days =
    { $count ->
        [one] Синхронізовано { $count } день тому
        [few] Синхронізовано { $count } дні тому
        [many] Синхронізовано { $count } днів тому
       *[other] Синхронізовано { $count } днів тому
    }
panel-last-synced-now = Востаннє синхронізовано щойно
panel-last-synced-minutes =
    { $count ->
        [one] Востаннє синхронізовано { $count } хвилину тому
        [few] Востаннє синхронізовано { $count } хвилини тому
        [many] Востаннє синхронізовано { $count } хвилин тому
       *[other] Востаннє синхронізовано { $count } хвилин тому
    }
panel-last-synced-hours =
    { $count ->
        [one] Востаннє синхронізовано { $count } годину тому
        [few] Востаннє синхронізовано { $count } години тому
        [many] Востаннє синхронізовано { $count } годин тому
       *[other] Востаннє синхронізовано { $count } годин тому
    }
panel-last-synced-days =
    { $count ->
        [one] Востаннє синхронізовано { $count } день тому
        [few] Востаннє синхронізовано { $count } дні тому
        [many] Востаннє синхронізовано { $count } днів тому
       *[other] Востаннє синхронізовано { $count } днів тому
    }
panel-sync-syncing = Синхронізація…
panel-sync-private-window = Вкладки в приватних вікнах не зберігаються і не синхронізуються.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Вкладки в автоматизованих вікнах не зберігаються і не синхронізуються.
# The footer has room for a few words.
panel-sync-footer-stopped = Синхронізацію зупинено
panel-sync-footer-unreachable = Тека синхронізації недоступна
panel-sync-footer-check-devices = Перевірте свої пристрої
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Закрити
panel-sync-off-title = Синхронізацію вимкнено
panel-sync-stopped-title = Синхронізацію зупинено
panel-sync-joining-title = Очікування ключа синхронізації
panel-sync-folder-missing-title = Не вдається знайти { $name }
panel-sync-folder-missing-title-unnamed = Не вдається знайти теку синхронізації
panel-sync-folder-gone-title = У теці { $name } бракує файлів { -brand-short-name }
panel-sync-folder-gone-title-unnamed = У теці синхронізації бракує файлів { -brand-short-name }
panel-sync-folder-denied-title = Немає доступу до теки синхронізації
panel-sync-folder-sign-in-title = Не вдається увійти до теки синхронізації
panel-sync-unpaired-title = Теку { $name } використовує інший пристрій
panel-sync-unpaired-title-unnamed = Теку синхронізації використовує інший пристрій
panel-sync-newer-title = Не вдається синхронізувати з іншим пристроєм
panel-sync-newer-own-title = Не вдається синхронізувати цей пристрій
panel-sync-clock-ahead-title = Годинник пристрою “{ $device }” поспішає
panel-sync-clocks-title = Перевірте годинники на своїх пристроях
panel-sync-key-unreadable-title = Синхронізації потрібен доступ
panel-sync-offline-title = Тека { $name } недоступна
panel-sync-offline-title-unnamed = Тека синхронізації недоступна
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Помічник синхронізації { -brand-short-name } не відповідає

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Налаштування синхронізації не можна змінити, поки всі відкриті вікна приватні
panel-sync-not-ready-title = Налаштування синхронізації з'являться, щойно { -brand-short-name } відкриє вікно
# Shown while a sync folder the user chose is set up.
panel-sync-working = Налаштування синхронізації з текою { $name }…
panel-sync-no-folder-detail = Ваші Workspace є лише на цьому пристрої. Щоб синхронізувати, виберіть теку, до якої має доступ кожен пристрій.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Ваші Workspace залишаються на цьому пристрої. { -brand-short-name } знову синхронізує, щойно тека { $name } стане доступною.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Ваші Workspace залишаються на цьому пристрої. { -brand-short-name } синхронізує, щойно тека { $name } стане доступною.
panel-sync-helper-detail = Ваші Workspace залишаються на цьому пристрої, поки { -brand-short-name } повторює спроби.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Під'єднайте диск, на якому розташована тека { $name }, або натисніть “Змінити…”, щоб вибрати теку { $name } в новому місці.
panel-sync-folder-gone-detail = Якщо ви перемістили теку { $name }, виберіть її в новому місці. Інакше налаштуйте теку { $name } заново.
panel-sync-folder-denied-page-title = { -brand-short-name } не може відкрити { $name }
panel-sync-folder-denied-detail = { -brand-short-name } потребує дозволу на читання і запис у теці { $name }.
panel-sync-sign-in-cloud-title = Увійдіть до { $service } знову
panel-sync-sign-in-cloud-detail = { $service } більше не приймає вхід від { -brand-short-name }. Цей пристрій не може синхронізувати, доки ви знову не увійдете до { $service }.
panel-sync-sign-in-server-title = Сервер { $server } не прийняв дані входу
panel-sync-sign-in-server-detail = Перевірте ім'я користувача і пароль для сервера { $server }.
panel-sync-too-large-detail = Файли в теці { $name } завеликі для синхронізації. Виберіть іншу теку.
panel-sync-key-gone-title = Синхронізацію на цьому пристрої вимкнено
panel-sync-key-gone-detail = Цей пристрій не має ключа синхронізації для Workspace у теці { $name }. Ваші Workspace на цьому пристрої в безпеці.
panel-sync-key-sealed-title = { -brand-short-name } не може відімкнути збережений ключ синхронізації на цьому пристрої
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Елемента В'язки ключів, який відкриває те, що { -brand-short-name } зберіг на цьому пристрої, немає, або він належить іншій копії { -brand-short-name }, тому синхронізацію на цьому пристрої вимкнено.
        [win] Елемента Диспетчера облікових даних Windows, який відкриває те, що { -brand-short-name } зберіг на цьому пристрої, немає, або він належить іншій копії { -brand-short-name }, тому синхронізацію на цьому пристрої вимкнено.
       *[other] Елемента в'язки ключів, який відкриває те, що { -brand-short-name } зберіг на цьому пристрої, немає, або він належить іншій копії { -brand-short-name }, тому синхронізацію на цьому пристрої вимкнено.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Синхронізації потрібен доступ до В'язки ключів
        [win] Синхронізації потрібен доступ до Диспетчера облікових даних
       *[other] Синхронізації потрібна в'язка ключів
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Коли macOS запитає, виберіть “Завжди дозволяти”.
        [win] Повторіть спробу або перезапустіть цей пристрій.
       *[other] Відімкніть в'язку ключів, коли з'явиться запит.
    }
panel-sync-joining-detail = Цьому пристрою потрібен ключ синхронізації для теки { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Інший пристрій має інший ключ синхронізації. На іншому пристрої перейдіть у Налаштування › Синхронізація і пристрої › Додати пристрій. Потім введіть код на цьому пристрої.
panel-sync-newer-device-detail = На пристрої “{ $device }” працює новіша версія { -brand-short-name }, тому цей пристрій не може синхронізувати з пристроєм “{ $device }”. Оновіть { -brand-short-name } на цьому пристрої.
panel-sync-newer-devices-detail = На пристроях { $devices } працює новіша версія { -brand-short-name }, тому цей пристрій не може синхронізувати з новішою версією. Оновіть { -brand-short-name } на цьому пристрої.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = На іншому пристрої працює новіша версія { -brand-short-name }, тому цей пристрій не може синхронізувати з новішою версією. Оновіть { -brand-short-name } на цьому пристрої.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Workspace на цьому пристрої зберіг новіший { -brand-short-name }. Оновіть { -brand-short-name } на цьому пристрої, щоб синхронізувати далі.
panel-sync-clock-ahead-detail = На пристрої “{ $device }” встановіть правильний час.
panel-sync-clocks-detail = На кожному зі своїх пристроїв перевірте, чи годинник показує правильний час.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Показати подробиці
panel-sync-now = Синхронізувати зараз
panel-sync-try-again = Повторити спробу
panel-sync-enter-code = Ввести код…
panel-sync-restore = Відновити з резервної копії…
panel-sync-choose-folder = Вибрати теку…
panel-sync-choose-another = Вибрати іншу теку…
panel-sync-set-up-again = Налаштувати теку заново
panel-sync-sign-in-cloud-action = Увійти до { $service }…
panel-sync-edit-connection = Змінити з'єднання…
panel-sync-start-over = Почати заново з новим ключем синхронізації…
panel-sync-dismiss = Закрити
panel-sync-check-updates = Перевірити оновлення…
panel-sync-stop-label = Припинити синхронізацію
panel-sync-stop-title = Припинити синхронізацію з текою { $name }?
panel-sync-stop-body = Ваші Workspace залишаються на цьому пристрої. Цей пристрій не синхронізуватиме, доки ви знову не виберете теку синхронізації.
panel-sync-stop-body-server = Ваші Workspace залишаються на цьому пристрої. Цей пристрій не синхронізуватиме, доки ви знову не виберете теку синхронізації. { -brand-short-name } також забуде дані входу для сервера { $server }.
panel-sync-stop-body-cloud = Ваші Workspace залишаються на цьому пристрої. Цей пристрій не синхронізуватиме, доки ви знову не виберете теку синхронізації. { -brand-short-name } також забуде вхід до { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Ваш диск заповнено.
panel-local-cause-denied = { -brand-short-name } не має дозволу зберігати дані у своєму профілі.
panel-local-cause-disk = З вашим диском сталася проблема.
