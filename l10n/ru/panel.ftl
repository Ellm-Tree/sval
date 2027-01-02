# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Новая вкладка
panel-new-group-button = Новая группа
panel-favorites-button = Избранное
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Управление избранным…
panel-feedback-button = Отправить отзыв
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Изменить ширину панели
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Вкладки в Workspace «{ $name }»
panel-tree-label-no-workspace = Вкладки

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Безымянный Workspace
panel-untitled-group = Безымянная группа
# The name of a tab that shows a blank page.
panel-new-tab-name = Новая вкладка

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Workspace пока нет
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Изолирован
panel-switcher-label = Текущий Workspace: { $name }
panel-switcher-label-agent = Текущий Workspace: { $name }, управляет агент { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Изолирован: сайты здесь не видят входов из других Workspace
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace агента
panel-workspace-elsewhere = Этот Workspace показан в другом окне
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
panel-workspaces-agents-caption = Workspace агентов
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspace устройств
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = только что
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Новый Workspace…
panel-workspace-open-in-new-window = Открыть в новом окне
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } или { $click }
panel-workspace-stop-agent = Остановить агента
panel-workspace-resume-agent = Возобновить работу агента
panel-workspace-permissions = Разрешения…
panel-workspace-agent-permissions = Разрешения агента { $agent }…
panel-workspace-edit = Изменить…
panel-workspace-isolate = Изолировать Workspace…
panel-workspace-share = Отменить изоляцию Workspace…
panel-workspace-delete = Удалить Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = Новый Workspace…
panel-strip-show = Показать ряд Workspace
panel-strip-hide = Скрыть ряд Workspace
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
        [few] { $app }, { $count } Workspace
        [many] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspace
    }
panel-strip-names-all = Показывать имена всех Workspace
panel-strip-names-none = Скрыть имена Workspace
# A submenu that holds the two entries below.
panel-strip-names-show = Показывать имена Workspace
panel-strip-names-show-all = У всех Workspace
panel-strip-names-show-current = У текущего Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Обновить
panel-row-show-hidden = Показать скрытые элементы
panel-row-open-feed-site = Открыть сайт
panel-row-back-to-item = Перейти на исходную страницу
panel-row-open-in-new-tab = Открыть в новой вкладке
panel-row-mark-unread = Отметить как непрочитанное
panel-row-add-tab = Новая вкладка
panel-row-add-group = Новая группа
panel-row-rename = Переименовать
# Removes the name the user gave a tab.
panel-row-clear-label = Убрать имя
panel-row-edit = Изменить…
panel-row-duplicate = Дублировать
panel-row-copy-markdown-link = Копировать ссылку в Markdown
panel-row-copy-clean-address = Копировать чистый адрес
panel-row-pin = Закрепить
panel-row-pin-here = Закрепить в этом Workspace
panel-row-favorite-add = Добавить в избранное
panel-row-favorite-remove = Удалить из избранного
panel-row-move-group-to-favorites = Переместить группу в избранное
panel-row-move-before = Переместить вверх
panel-row-move-after = Переместить вниз
# A submenu that lists groups.
panel-row-move-to-group = Переместить в группу
# In the Move to Group submenu: out of every group.
panel-row-no-group = Без группы
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Новая группа…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = в группе «{ $name }»
panel-row-group-selection = Новая группа из выбранного
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Переместить в Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Переместить в Peek
panel-row-create-split = Создать Split…
# A submenu that lists splits.
panel-row-add-to-split = Добавить в Split
panel-row-add-tab-to-split = Добавить вкладку в Split…
# Takes a split apart into tabs.
panel-row-separate = Разъединить
panel-row-move-pane-left = Переместить область влево
panel-row-move-pane-right = Переместить область вправо
panel-row-rename-split = Переименовать Split…
panel-row-unload = Усыпить
panel-row-keep-loaded = Не усыплять
panel-row-never-archive = Никогда не архивировать
panel-row-isolate-tab = Изолировать вкладку…
panel-row-share-tab = Отменить изоляцию вкладки…
panel-row-archive-tab = Архивировать вкладку
panel-row-archive-split = Архивировать Split
panel-row-archive-tabs = Архивировать вкладки
panel-row-close = Закрыть
# Closes every page of a split.
panel-row-close-all = Закрыть все
# Closes both pages of a split of two.
panel-row-close-both = Закрыть обе
panel-row-reopen-tab = Восстановить последнюю закрытую вкладку
panel-row-delete-group = Удалить группу…
panel-row-delete-workspace = Удалить Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Дублировать вкладку
panel-tab-menu-rename = Переименовать вкладку…
panel-tab-menu-clear-label = Убрать имя вкладки
panel-tab-menu-pin = Закрепить вкладку
panel-tab-menu-move-pin-to-favorites = Переместить пин в избранное
panel-tab-menu-unpin = Открепить
panel-tab-menu-pin-here = Закрепить вкладку в этом Workspace
panel-tab-menu-move-before = Переместить вкладку вверх
panel-tab-menu-move-after = Переместить вкладку вниз
panel-tab-menu-unload = Усыпить вкладку
panel-tab-menu-keep-loaded = Не усыплять вкладку

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Обновить
panel-row-back-to-item-tooltip = Перейти на исходную страницу
panel-row-new-tab-tooltip = Новая вкладка
panel-row-close-tab-tooltip = Закрыть вкладку ({ $shortcut })
panel-row-isolated-tooltip = Изолирована: сайты в этой вкладке не видят других ваших входов
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Нельзя открыть на этом устройстве
panel-row-described-not-loaded = не загружена
panel-row-described-isolated = изолирована
panel-row-described-unread = не прочитано
panel-row-described-you-control = этим Workspace управляете вы
panel-row-described-agent-controls = управляет агент { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = группа
panel-row-described-unread-count = непрочитанных: { $count }
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = показана только выбранная вкладка
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Вид Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Выберите страницу
panel-split-pane-choose-tooltip = Новая область: выберите страницу

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Выполнен выход
panel-feed-offline = Нет соединения
panel-feed-service-error = Ошибка сервиса
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = выполнен выход
panel-feed-offline-described = нет соединения
panel-feed-service-error-described = ошибка сервиса
panel-feed-sign-in = Войти
panel-feed-try-again = Попробовать снова
panel-feed-updated = Обновлено { $ago }.
panel-feed-updated-just-now = Обновлено меньше минуты назад.
panel-feed-site-sign-in = Войдите на этот сайт, чтобы открывать его элементы.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Нет постов
# Any other feed with no items.
panel-feed-empty = Всё разобрано

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Новая группа
panel-drop-create-split = Создать Split
panel-drop-join-split = Добавить в Split
panel-drop-merge-splits = Объединить Split
# The split under the pointer is full.
panel-drop-split-full = Страниц не больше { $count }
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

panel-media-pause = Приостановить воспроизведение
panel-media-play = Воспроизвести
panel-media-mute = Отключить звук
panel-media-unmute = Включить звук
panel-media-pause-named = Приостановить: { $name }
panel-media-play-named = Воспроизвести: { $name }
panel-media-mute-named = Отключить звук: { $name }
panel-media-unmute-named = Включить звук: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = и ещё { $count }
# The card's name.
panel-media-card-label = Сейчас играет
panel-media-go-to-tab = Перейти на вкладку
panel-media-go-to-tab-named = Перейти на вкладку: { $name }, { $place }
panel-media-in-workspace = в Workspace «{ $workspace }»
# The name of the slider that shows how far the media has played.
panel-media-position-label = Позиция
panel-media-position-value = { $position } из { $length }
panel-media-picture-in-picture = Смотреть в режиме «Картинка в картинке»
panel-media-toggle-pause = Приостановить
panel-media-toggle-play = Воспроизвести
panel-media-previous = Предыдущая дорожка
panel-media-next = Следующая дорожка
panel-media-stop = Остановить

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Пины
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Отпустите, чтобы закрепить
panel-pins-untitled = Безымянный пин
# The name a new pin folder starts with.
panel-pins-untitled-folder = Безымянная папка пинов
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] Ещё { $count } пин
        [few] Ещё { $count } пина
        [many] Ещё { $count } пинов
       *[other] Ещё { $count } пинов
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Назад в «{ $name }»
panel-pins-back-to-saved-page = Вернуться к сохранённой странице
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = изолирован
panel-pins-described-isolated = { $description }, изолирован
panel-pins-new-folder = Новая папка пинов…
panel-pins-menu-reset = Вернуться к сохранённой странице
panel-pins-menu-save-current = Сохранить текущую страницу как этот пин
panel-pins-menu-rename = Переименовать…
panel-pins-menu-edit-address = Изменить адрес…
panel-pins-menu-duplicate = Дублировать
panel-pins-menu-copy-markdown-link = Копировать ссылку в Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Показывать пин в
panel-pins-show-folder-in = Показывать папку в
panel-pins-show-in-all = Выбрать все
panel-pins-show-in-none = Снять выбор со всех
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Переместить в папку пинов
panel-pins-menu-unload = Усыпить
panel-pins-menu-keep-loaded = Не усыплять
panel-pins-menu-close-page = Закрыть страницу (пин останется)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Переместить содержимое в ряд пинов
panel-pins-menu-unpin = Открепить
panel-pins-menu-move-to-favorites = Переместить в избранное
panel-pins-menu-delete = Удалить
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Создание папки пинов
panel-pins-create-folder-name = Имя
panel-pins-create-folder-confirm = Создать
# The three below are shown with an Undo button.
panel-pins-deleted = Пин «{ $name }» удалён
panel-pins-moved-to-favorites = «{ $name }» перемещено в избранное
panel-pins-unpinned = «{ $name }» откреплено

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Недавние вкладки в Workspace «{ $workspace }»
panel-tab-switcher-heading-no-workspace = Недавние вкладки
panel-tab-switcher-next = Следующая
panel-tab-switcher-previous = Предыдущая
panel-tab-switcher-browse = Обзор
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Отпустите { $key }, чтобы перейти
panel-tab-switcher-switch = Перейти
panel-tab-switcher-cancel = Отмена
panel-tab-switcher-close-tab = Закрыть вкладку
panel-tab-switcher-close-both = Закрыть обе
panel-tab-switcher-close-all = Закрыть все
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Пин

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Закрыта { $count } вкладка
        [few] Закрыты { $count } вкладки
        [many] Закрыто { $count } вкладок
       *[other] Закрыто { $count } вкладок
    }
panel-undo-closed-isolated-tab = Закрыта изолированная вкладка
panel-undo-closed-typed-page = Закрыта страница, на которой вы вводили текст
panel-undo-closed-split = Закрыт Split
panel-undo-deleted-group = Группа «{ $name }» удалена
panel-undo-moved-group-to-favorites = Группа «{ $name }» перемещена в избранное
panel-undo-pinned-group = Группа «{ $name }» закреплена
panel-undo-deleted-workspace = Workspace «{ $name }» удалён

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Переименование Workspace
panel-rename-title-group = Переименование группы
panel-rename-tab-title = Переименование вкладки
panel-rename-tab-body = Вкладка без имени показывает заголовок своей страницы.
panel-rename-split-title = Переименование Split
panel-rename-split-body = Split без имени показывает заголовки своих страниц.
# The label of a name's text field.
panel-name-field = Имя
panel-rename-confirm = Переименовать

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Новый Workspace
panel-new-group-title = Новая группа
panel-new-feed-title = Новый Satellite Feed
panel-edit-title-workspace = Изменение Workspace
panel-edit-title-group = Изменение группы
panel-edit-title-tab = Изменение вкладки
panel-edit-feed-title = Изменение Satellite Feed
panel-container-create = Создать
panel-container-save = Сохранить
panel-container-cancel = Отмена
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Изолировать этот Workspace
panel-form-isolate-note = Сайты в этом Workspace получают собственные входы и не видят ваших входов из других Workspace.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Архивировать неактивные вкладки
panel-form-emoji = Эмодзи
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Добавить…
panel-form-name-empty = Имя не может быть пустым.
panel-edit-agent-color-locked = Workspace агентов сохраняют собственный цвет.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = По умолчанию ({ $choice })
panel-form-colors-overridden = Расширение «{ $extension }» переопределяет эти цвета. Прозрачность по-прежнему действует.
panel-form-color-overridden = Расширение «{ $extension }» переопределяет этот цвет.
panel-form-look-not-saved = Не удалось сохранить цвет или эмодзи.
panel-form-not-saved = Не удалось сохранить ваши изменения.
panel-delete-workspace-confirm = Удалить Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Цвет
panel-color-default = По умолчанию для { -brand-short-name }
panel-color-custom = Свой цвет
panel-color-white = Белый
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, тёмный
panel-color-preset-light = { $color }, светлый
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Оттенок и насыщенность
panel-color-wheel-value = оттенок { $hue }°, насыщенность { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Угол градиента
panel-color-gradient = Градиент
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Начало
panel-color-end = Конец
panel-color-start-label = Начальный цвет
panel-color-end-label = Конечный цвет
panel-color-add-end = Добавить конечный цвет
panel-color-remove-end = Убрать конечный цвет
# A slider that makes the color lighter or darker.
panel-color-shade = Тон
# The Shade slider's value.
panel-color-shade-dark = Темнее на { $percent }%
panel-color-shade-light = Светлее на { $percent }%
panel-color-transparency = Прозрачность
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Взять за основу вашу тему Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Изменить в настройках

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } ещё не готов. Папка не изменилась.
panel-folder-key-not-saved = { -brand-short-name } не смог сохранить ключ синхронизации на этом устройстве. Папка синхронизации не изменилась.
panel-folder-key-found = { -brand-short-name } нашёл ваш ключ синхронизации от прежней установки. Ваши Workspace снова синхронизируются.
panel-folder-not-found = { -brand-short-name } не может найти папку. Если папка находится на диске, подключите этот диск.
panel-folder-not-reached = { -brand-short-name } не может получить доступ к папке. { -brand-short-name } выполнит синхронизацию, как только папка станет доступна.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Начать заново с новым ключом синхронизации?
panel-start-over-body = { -brand-short-name } создаст новый ключ синхронизации для этого устройства. Другие устройства перестанут синхронизироваться, пока вы не добавите каждое из них заново. Если на этом устройстве ещё есть старый ключ синхронизации, { -brand-short-name } удалит файлы старого ключа из папки синхронизации.
panel-start-over-confirm = Начать заново
panel-restore-not-a-key = Этот текст не является резервным ключом. Проверьте резервный ключ.
panel-restore-no-folder = Сначала выберите папку синхронизации.
panel-restore-unreachable = { -brand-short-name } не может получить доступ к папке синхронизации. Повторите попытку, когда папка синхронизации станет доступна.
panel-restore-mismatch = Резервный ключ не подходит к тем Workspace, которые хранятся в папке синхронизации.
panel-restore-done = Ваши Workspace восстановлены и синхронизируются.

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

panel-delete-workspace-title = Удалить Workspace «{ $name }»?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] { $count } вкладка в этом Workspace тоже закроется.
        [few] { $count } вкладки в этом Workspace тоже закроются.
        [many] { $count } вкладок в этом Workspace тоже закроются.
       *[other] { $count } вкладок в этом Workspace тоже закроются.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] { $count } группа в этом Workspace тоже закроется.
        [few] { $count } группы в этом Workspace тоже закроются.
        [many] { $count } групп в этом Workspace тоже закроются.
       *[other] { $count } групп в этом Workspace тоже закроются.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Изолировать Workspace «{ $name }»?
panel-isolate-workspace-body = Сайты в этом Workspace не будут видеть ваших входов из других Workspace. Все вкладки этого Workspace обновятся, и на сайтах, которыми вы здесь пользуетесь, нужно будет войти снова.
panel-isolate-workspace-confirm = Изолировать Workspace
panel-share-workspace-title = Отменить изоляцию Workspace «{ $name }»?
panel-share-workspace-body = Вкладки этого Workspace будут использовать те же входы, что и другие ваши Workspace. Все вкладки этого Workspace обновятся, а входы и данные сайтов, которые хранились только здесь, будут удалены.
panel-share-workspace-confirm = Отменить изоляцию
panel-isolate-tab-title = Изолировать эту вкладку?
panel-isolate-tab-body = Изолированная вкладка хранит входы на сайты отдельно от Workspace.
panel-isolate-tab-confirm = Изолировать
# The name of the three choices below.
panel-isolate-tab-sign-ins = Входы на { $site }
panel-isolate-tab-sign-ins-move = Перенести входы на { $site } во вкладку
panel-isolate-tab-sign-ins-copy = Скопировать входы на { $site } во вкладку
panel-isolate-tab-sign-ins-signed-out = Начать без входа на { $site }
panel-share-tab-title = Отменить изоляцию этой вкладки?
panel-share-tab-body = Вкладка обновится с входами вашего Workspace, а { -brand-short-name } удалит собственные входы и данные сайтов этой вкладки.
panel-share-tab-confirm = Отменить изоляцию

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] Переместить эту вкладку в «{ $name }»?
        [one] Переместить { $count } вкладку в «{ $name }»?
        [few] Переместить { $count } вкладки в «{ $name }»?
        [many] Переместить { $count } вкладок в «{ $name }»?
       *[other] Переместить { $count } вкладок в «{ $name }»?
    }
panel-move-across-confirm =
    { $count ->
        [1] Переместить
        [one] Переместить вкладки
        [few] Переместить вкладки
        [many] Переместить вкладки
       *[other] Переместить вкладки
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [1] «{ $name }» — изолированный Workspace: сайты в нём не видят входов из других ваших Workspace. Вкладка обновится в «{ $name }», и вам, возможно, придётся войти снова.
        [one] «{ $name }» — изолированный Workspace: сайты в нём не видят входов из других ваших Workspace. Вкладки обновятся в «{ $name }», и вам, возможно, придётся войти снова.
        [few] «{ $name }» — изолированный Workspace: сайты в нём не видят входов из других ваших Workspace. Вкладки обновятся в «{ $name }», и вам, возможно, придётся войти снова.
        [many] «{ $name }» — изолированный Workspace: сайты в нём не видят входов из других ваших Workspace. Вкладки обновятся в «{ $name }», и вам, возможно, придётся войти снова.
       *[other] «{ $name }» — изолированный Workspace: сайты в нём не видят входов из других ваших Workspace. Вкладки обновятся в «{ $name }», и вам, возможно, придётся войти снова.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] Эта вкладка покидает изолированный Workspace и обновится в «{ $name }» с вашими входами на сайты, и вам, возможно, придётся войти снова.
        [one] { $count } вкладка покидает изолированный Workspace и обновится в «{ $name }» с вашими входами на сайты, и вам, возможно, придётся войти снова.
        [few] { $count } вкладки покидают изолированный Workspace и обновятся в «{ $name }» с вашими входами на сайты, и вам, возможно, придётся войти снова.
        [many] { $count } вкладок покидают изолированный Workspace и обновятся в «{ $name }» с вашими входами на сайты, и вам, возможно, придётся войти снова.
       *[other] { $count } вкладок покидают изолированный Workspace и обновятся в «{ $name }» с вашими входами на сайты, и вам, возможно, придётся войти снова.
    }
panel-move-across-body-separate =
    { $count ->
        [1] Эта вкладка обновится в «{ $name }», где входы на сайты отдельные. Возможно, вам придётся войти снова.
        [one] { $count } вкладка обновится в «{ $name }», где входы на сайты отдельные. Возможно, вам придётся войти снова.
        [few] { $count } вкладки обновятся в «{ $name }», где входы на сайты отдельные. Возможно, вам придётся войти снова.
        [many] { $count } вкладок обновятся в «{ $name }», где входы на сайты отдельные. Возможно, вам придётся войти снова.
       *[other] { $count } вкладок обновятся в «{ $name }», где входы на сайты отдельные. Возможно, вам придётся войти снова.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] Передать эту вкладку агенту { $agent }?
        [one] Передать { $count } вкладку агенту { $agent }?
        [few] Передать { $count } вкладки агенту { $agent }?
        [many] Передать { $count } вкладок агенту { $agent }?
       *[other] Передать { $count } вкладок агенту { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [1] { $agent } сможет читать эту вкладку и действовать в ней.
        [one] { $agent } сможет читать эти вкладки и действовать в них.
        [few] { $agent } сможет читать эти вкладки и действовать в них.
        [many] { $agent } сможет читать эти вкладки и действовать в них.
       *[other] { $agent } сможет читать эти вкладки и действовать в них.
    }
panel-hand-over-warning-kept =
    { $count ->
        [1] Вкладка сохранит ваши входы на сайты, поэтому { $agent } сможет ими пользоваться.
        [one] Вкладки сохранят ваши входы на сайты, поэтому { $agent } сможет ими пользоваться.
        [few] Вкладки сохранят ваши входы на сайты, поэтому { $agent } сможет ими пользоваться.
        [many] Вкладки сохранят ваши входы на сайты, поэтому { $agent } сможет ими пользоваться.
       *[other] Вкладки сохранят ваши входы на сайты, поэтому { $agent } сможет ими пользоваться.
    }
panel-hand-over-warning-separate =
    { $count ->
        [1] Вкладка обновится в Workspace с отдельными входами на сайты, поэтому { $agent } не сможет пользоваться вашими.
        [one] Вкладки обновятся в Workspace с отдельными входами на сайты, поэтому { $agent } не сможет пользоваться вашими.
        [few] Вкладки обновятся в Workspace с отдельными входами на сайты, поэтому { $agent } не сможет пользоваться вашими.
        [many] Вкладки обновятся в Workspace с отдельными входами на сайты, поэтому { $agent } не сможет пользоваться вашими.
       *[other] Вкладки обновятся в Workspace с отдельными входами на сайты, поэтому { $agent } не сможет пользоваться вашими.
    }
panel-hand-over-warning-shared =
    { $count ->
        [1] Вкладка обновится с вашими входами на сайты, поэтому { $agent } сможет ими пользоваться.
        [one] Вкладки обновятся с вашими входами на сайты, поэтому { $agent } сможет ими пользоваться.
        [few] Вкладки обновятся с вашими входами на сайты, поэтому { $agent } сможет ими пользоваться.
        [many] Вкладки обновятся с вашими входами на сайты, поэтому { $agent } сможет ими пользоваться.
       *[other] Вкладки обновятся с вашими входами на сайты, поэтому { $agent } сможет ими пользоваться.
    }
panel-hand-over-confirm = Передать
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] Включить страницы, которые вы посещали в этой вкладке раньше
        [one] Включить страницы, которые вы посещали в этих вкладках раньше
        [few] Включить страницы, которые вы посещали в этих вкладках раньше
        [many] Включить страницы, которые вы посещали в этих вкладках раньше
       *[other] Включить страницы, которые вы посещали в этих вкладках раньше
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] Разрешить агенту { $agent } читать и добавлять заметки Markup на сайте этой страницы
        [one] Разрешить агенту { $agent } читать и добавлять заметки Markup на сайтах этих страниц
        [few] Разрешить агенту { $agent } читать и добавлять заметки Markup на сайтах этих страниц
        [many] Разрешить агенту { $agent } читать и добавлять заметки Markup на сайтах этих страниц
       *[other] Разрешить агенту { $agent } читать и добавлять заметки Markup на сайтах этих страниц
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Удалить «{ $name }»?
panel-delete-group-body-tabs =
    { $count ->
        [1] Оставить или закрыть вкладку внутри.
        [one] Оставить или закрыть { $count } вкладку внутри.
        [few] Оставить или закрыть { $count } вкладки внутри.
        [many] Оставить или закрыть { $count } вкладок внутри.
       *[other] Оставить или закрыть { $count } вкладок внутри.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [1] Оставить вкладку
        [one] Оставить вкладки
        [few] Оставить вкладки
        [many] Оставить вкладки
       *[other] Оставить вкладки
    }
panel-delete-group-close-tabs =
    { $count ->
        [1] Закрыть вкладку
        [one] Закрыть вкладки
        [few] Закрыть вкладки
        [many] Закрыть вкладки
       *[other] Закрыть вкладки
    }
panel-delete-group-body-groups =
    { $count ->
        [1] Оставить или удалить группу внутри.
        [one] Оставить или удалить { $count } группу внутри.
        [few] Оставить или удалить { $count } группы внутри.
        [many] Оставить или удалить { $count } групп внутри.
       *[other] Оставить или удалить { $count } групп внутри.
    }
panel-delete-group-keep-groups =
    { $count ->
        [1] Оставить группу
        [one] Оставить группы
        [few] Оставить группы
        [many] Оставить группы
       *[other] Оставить группы
    }
panel-delete-group-delete-groups =
    { $count ->
        [1] Удалить группу
        [one] Удалить группы
        [few] Удалить группы
        [many] Удалить группы
       *[other] Удалить группы
    }
panel-delete-group-body-both =
    Оставить или удалить { $tabs ->
        [one] { $tabs } вкладку
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    } и { $groups ->
        [one] { $groups } группу
        [few] { $groups } группы
        [many] { $groups } групп
       *[other] { $groups } групп
    } внутри.
panel-delete-group-keep-all = Оставить всё
panel-delete-group-delete-all = Удалить всё

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Это устройство синхронизируется с другими вашими устройствами.
panel-pairing-failed =
    { $verb ->
        [Setup] Настройка не удалась: { $reason }
        [Restore] Восстановление не удалось: { $reason }
       *[Join] Подключение не удалось: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } не может получить доступ к вашей папке синхронизации.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } нужен доступ к Связке ключей.
        [win] { -brand-short-name } нужен доступ к Диспетчеру учётных данных Windows.
       *[other] { -brand-short-name } нужна ваша связка ключей.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } не может разблокировать сохранённый ключ синхронизации на этом устройстве.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = сначала выберите папку синхронизации.
panel-pairing-reason-own-unreadable = { -brand-short-name } не может прочитать Workspace на этом устройстве.
panel-pairing-try-again = Попробовать снова
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Разрешить доступ
panel-pairing-send-report = Отправить отчёт…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Файлы в вашей папке синхронизации слишком велики для синхронизации.
panel-synced-never = Синхронизации ещё не было
panel-synced-now = Синхронизировано только что
panel-synced-minutes =
    { $count ->
        [one] Синхронизировано { $count } минуту назад
        [few] Синхронизировано { $count } минуты назад
        [many] Синхронизировано { $count } минут назад
       *[other] Синхронизировано { $count } минут назад
    }
panel-synced-hours =
    { $count ->
        [one] Синхронизировано { $count } час назад
        [few] Синхронизировано { $count } часа назад
        [many] Синхронизировано { $count } часов назад
       *[other] Синхронизировано { $count } часов назад
    }
panel-synced-days =
    { $count ->
        [one] Синхронизировано { $count } день назад
        [few] Синхронизировано { $count } дня назад
        [many] Синхронизировано { $count } дней назад
       *[other] Синхронизировано { $count } дней назад
    }
panel-last-synced-now = Последняя синхронизация: только что
panel-last-synced-minutes =
    { $count ->
        [one] Последняя синхронизация: { $count } минуту назад
        [few] Последняя синхронизация: { $count } минуты назад
        [many] Последняя синхронизация: { $count } минут назад
       *[other] Последняя синхронизация: { $count } минут назад
    }
panel-last-synced-hours =
    { $count ->
        [one] Последняя синхронизация: { $count } час назад
        [few] Последняя синхронизация: { $count } часа назад
        [many] Последняя синхронизация: { $count } часов назад
       *[other] Последняя синхронизация: { $count } часов назад
    }
panel-last-synced-days =
    { $count ->
        [one] Последняя синхронизация: { $count } день назад
        [few] Последняя синхронизация: { $count } дня назад
        [many] Последняя синхронизация: { $count } дней назад
       *[other] Последняя синхронизация: { $count } дней назад
    }
panel-sync-syncing = Синхронизация…
panel-sync-private-window = Вкладки в приватных окнах не сохраняются и не синхронизируются.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Вкладки в автоматизированных окнах не сохраняются и не синхронизируются.
# The footer has room for a few words.
panel-sync-footer-stopped = Синхронизация остановлена
panel-sync-footer-unreachable = Папка синхронизации недоступна
panel-sync-footer-check-devices = Проверьте устройства
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Закрыть
panel-sync-off-title = Синхронизация отключена
panel-sync-stopped-title = Синхронизация остановлена
panel-sync-joining-title = Ожидание ключа синхронизации
panel-sync-folder-missing-title = Не удаётся найти { $name }
panel-sync-folder-missing-title-unnamed = Не удаётся найти папку синхронизации
panel-sync-folder-gone-title = В папке { $name } нет файлов { -brand-short-name }
panel-sync-folder-gone-title-unnamed = В папке синхронизации нет файлов { -brand-short-name }
panel-sync-folder-denied-title = Нет доступа к папке синхронизации
panel-sync-folder-sign-in-title = Не удаётся войти в папку синхронизации
panel-sync-unpaired-title = Папку { $name } использует другое устройство
panel-sync-unpaired-title-unnamed = Папку синхронизации использует другое устройство
panel-sync-newer-title = Не удаётся синхронизироваться с другим устройством
panel-sync-newer-own-title = Не удаётся синхронизировать это устройство
panel-sync-clock-ahead-title = Часы на устройстве «{ $device }» спешат
panel-sync-clocks-title = Проверьте часы на ваших устройствах
panel-sync-key-unreadable-title = Синхронизации нужен доступ
panel-sync-offline-title = Папка { $name } недоступна
panel-sync-offline-title-unnamed = Папка синхронизации недоступна
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Помощник синхронизации { -brand-short-name } не отвечает

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Настройки синхронизации нельзя изменить, пока все открытые окна приватные
panel-sync-not-ready-title = Настройки синхронизации появятся, когда { -brand-short-name } откроет окно
# Shown while a sync folder the user chose is set up.
panel-sync-working = Настройка синхронизации с { $name }…
panel-sync-no-folder-detail = Ваши Workspace хранятся только на этом устройстве. Чтобы синхронизировать, выберите папку, доступную всем устройствам.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Ваши Workspace остаются на этом устройстве. { -brand-short-name } возобновит синхронизацию, как только папка { $name } станет доступна.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Ваши Workspace остаются на этом устройстве. { -brand-short-name } выполнит синхронизацию, как только папка { $name } станет доступна.
panel-sync-helper-detail = Ваши Workspace остаются на этом устройстве, пока { -brand-short-name } продолжает попытки.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Подключите диск, на котором находится { $name }, или нажмите «Изменить…», чтобы выбрать { $name } в новом месте.
panel-sync-folder-gone-detail = Если вы переместили { $name }, выберите папку в новом месте. Иначе настройте { $name } заново.
panel-sync-folder-denied-page-title = { -brand-short-name } не может открыть { $name }
panel-sync-folder-denied-detail = { -brand-short-name } нужно разрешение на чтение и запись в { $name }.
panel-sync-sign-in-cloud-title = Войдите в { $service } снова
panel-sync-sign-in-cloud-detail = { $service } перестал принимать данные для входа { -brand-short-name }. Это устройство не сможет синхронизироваться, пока вы снова не войдёте в { $service }.
panel-sync-sign-in-server-title = Сервер { $server } не принял данные для входа
panel-sync-sign-in-server-detail = Проверьте имя пользователя и пароль для сервера { $server }.
panel-sync-too-large-detail = Файлы в { $name } слишком велики для синхронизации. Выберите другую папку.
panel-sync-key-gone-title = Синхронизация на этом устройстве отключена
panel-sync-key-gone-detail = На этом устройстве нет ключа синхронизации для тех Workspace, которые хранятся в { $name }. Ваши Workspace на этом устройстве в безопасности.
panel-sync-key-sealed-title = { -brand-short-name } не может разблокировать сохранённый ключ синхронизации на этом устройстве
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Элемент Связки ключей, который открывает то, что { -brand-short-name } сохранил на этом устройстве, отсутствует или принадлежит другой копии { -brand-short-name }, поэтому синхронизация на этом устройстве отключена.
        [win] Элемент Диспетчера учётных данных Windows, который открывает то, что { -brand-short-name } сохранил на этом устройстве, отсутствует или принадлежит другой копии { -brand-short-name }, поэтому синхронизация на этом устройстве отключена.
       *[other] Элемент связки ключей, который открывает то, что { -brand-short-name } сохранил на этом устройстве, отсутствует или принадлежит другой копии { -brand-short-name }, поэтому синхронизация на этом устройстве отключена.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Синхронизации нужен доступ к Связке ключей
        [win] Синхронизации нужен доступ к Диспетчеру учётных данных
       *[other] Синхронизации нужна связка ключей
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Когда macOS спросит, выберите «Всегда разрешать».
        [win] Повторите попытку или перезагрузите это устройство.
       *[other] Разблокируйте связку ключей, когда появится запрос.
    }
panel-sync-joining-detail = Этому устройству нужен ключ синхронизации для { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = У другого устройства другой ключ синхронизации. На другом устройстве перейдите в «Настройки» › «Синхронизация и устройства» › «Добавить устройство». Затем введите код на этом устройстве.
panel-sync-newer-device-detail = На устройстве «{ $device }» работает более новая версия { -brand-short-name }, поэтому это устройство не может синхронизироваться с устройством «{ $device }». Обновите { -brand-short-name } на этом устройстве.
panel-sync-newer-devices-detail = На устройствах { $devices } работает более новая версия { -brand-short-name }, поэтому это устройство не может синхронизироваться с более новой версией. Обновите { -brand-short-name } на этом устройстве.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = На другом устройстве работает более новая версия { -brand-short-name }, поэтому это устройство не может синхронизироваться с более новой версией. Обновите { -brand-short-name } на этом устройстве.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Ваши Workspace на этом устройстве сохранила более новая версия { -brand-short-name }. Обновите { -brand-short-name } на этом устройстве, чтобы продолжить синхронизацию.
panel-sync-clock-ahead-detail = На устройстве «{ $device }» установите правильное время.
panel-sync-clocks-detail = На каждом из ваших устройств проверьте, что часы показывают правильное время.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Показать подробности
panel-sync-now = Синхронизировать
panel-sync-try-again = Попробовать снова
panel-sync-enter-code = Ввести код…
panel-sync-restore = Восстановить из резервной копии…
panel-sync-choose-folder = Выбрать папку…
panel-sync-choose-another = Выбрать другую папку…
panel-sync-set-up-again = Настроить папку заново
panel-sync-sign-in-cloud-action = Войти в { $service }…
panel-sync-edit-connection = Изменить подключение…
panel-sync-start-over = Начать заново с новым ключом синхронизации…
panel-sync-dismiss = Закрыть
panel-sync-check-updates = Проверить наличие обновлений…
panel-sync-stop-label = Остановить синхронизацию
panel-sync-stop-title = Остановить синхронизацию с { $name }?
panel-sync-stop-body = Ваши Workspace останутся на этом устройстве. Это устройство не будет синхронизироваться, пока вы снова не выберете папку синхронизации.
panel-sync-stop-body-server = Ваши Workspace останутся на этом устройстве. Это устройство не будет синхронизироваться, пока вы снова не выберете папку синхронизации. { -brand-short-name } также забудет данные для входа на сервер { $server }.
panel-sync-stop-body-cloud = Ваши Workspace останутся на этом устройстве. Это устройство не будет синхронизироваться, пока вы снова не выберете папку синхронизации. { -brand-short-name } также забудет данные для входа в { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Ваш диск заполнен.
panel-local-cause-denied = У { -brand-short-name } нет разрешения на сохранение в свой профиль.
panel-local-cause-disk = С вашим диском возникла проблема.
