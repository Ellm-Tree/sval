# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Пробел
keys-name-menu = Клавиша меню
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Показать или скрыть Workspace
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-щелчок
       *[other] { $held }щелчок
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Убирать с этого сайта…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Красный
color-name-orange = Оранжевый
color-name-yellow = Жёлтый
color-name-green = Зелёный
color-name-cyan = Бирюзовый
color-name-blue = Синий
color-name-purple = Фиолетовый
color-name-pink = Розовый
color-name-gray = Серый
color-name-black = Чёрный
color-name-custom = Свой цвет

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = красный
color-in-sentence-orange = оранжевый
color-in-sentence-yellow = жёлтый
color-in-sentence-green = зелёный
color-in-sentence-cyan = бирюзовый
color-in-sentence-blue = синий
color-in-sentence-purple = фиолетовый
color-in-sentence-pink = розовый
color-in-sentence-gray = серый
color-in-sentence-black = чёрный
color-in-sentence-custom = свой цвет

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = По умолчанию
emoji-tone-default-label = Тон кожи по умолчанию
emoji-tone-light = Светлый
emoji-tone-light-label = Светлый тон кожи
emoji-tone-medium-light = Умеренно светлый
emoji-tone-medium-light-label = Умеренно светлый тон кожи
emoji-tone-medium = Средний
emoji-tone-medium-label = Средний тон кожи
emoji-tone-medium-dark = Умеренно тёмный
emoji-tone-medium-dark-label = Умеренно тёмный тон кожи
emoji-tone-dark = Тёмный
emoji-tone-dark-label = Тёмный тон кожи

## The emoji picker's groups, as headings

emoji-group-smileys = Смайлики и эмоции
emoji-group-people = Люди и тело
emoji-group-animals = Животные и природа
emoji-group-food = Еда и напитки
emoji-group-travel = Путешествия и места
emoji-group-activities = Занятия
emoji-group-objects = Предметы
emoji-group-symbols = Символы
emoji-group-flags = Флаги

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Эмодзи
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Эмодзи
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Поиск эмодзи
    .aria-label = Поиск эмодзи
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Тон кожи
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Эмодзи
# Shown when a search finds no emoji.
emoji-no-match = Подходящих эмодзи нет.
# The button that removes the chosen emoji.
emoji-remove = Без эмодзи
emoji-cancel = Отмена

## The dialog that picks one item of a long list

list-picker-cancel = Отмена

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } не может сохранить ваши изменения
critical-save-warning = { -brand-short-name } не сохранит изменения, которые вы вносите.
critical-save-try-again = Попробовать снова
critical-open-title = { -brand-short-name } не может открыть ваши Workspace
critical-open-restart = Перезапустить
critical-open-restore = Восстановить из резервной копии…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } не смог восстановить данные синхронизации, сохранённые до обновления
critical-restore-before-update-body = { -brand-short-name } продолжает синхронизацию с вашими данными, полученными после обновления.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Записать производительность
profiler-save = Сохранить запись производительности

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Копировать адрес
launcher-copies-label = Копировать
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Показать адрес
search-flip-show-search = Показать запрос
# The button beside a page's address that opens the site's protections.
page-address-privacy = Приватность и безопасность

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Ваша карточка { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, первый день
card-label-years = { $years ->
    [one] { $name }, { $years } год
    [few] { $name }, { $years } года
    [many] { $name }, { $years } лет
   *[other] { $name }, { $years } лет
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } год в Arc
    [few] { $name }, { $years } года в Arc
    [many] { $name }, { $years } лет в Arc
   *[other] { $name }, { $years } лет в Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } год, из них в Arc: { $arcYears }
    [few] { $name }, { $years } года, из них в Arc: { $arcYears }
    [many] { $name }, { $years } лет, из них в Arc: { $arcYears }
   *[other] { $name }, { $years } лет, из них в Arc: { $arcYears }
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Часть истории этого сайта может остаться на других ваших устройствах.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label }: новое место { $position } из { $count }
# The same, for a row with no name.
elements-list-item-moved = Элемент перемещён на место { $position } из { $count }
# The tooltip of a row's grip.
elements-list-grip = Перетащите, чтобы переместить, или перейдите к этой ручке клавишей Tab и нажмите клавишу «Вверх» или «Вниз»
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Выберите один из этих вариантов.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Очистить поиск

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Назад в папку «{ $name }»
# Said to a screen reader after a favorite moves.
home-favorites-moved = Перемещено на место { $position } из { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Новая вкладка
home-private-title = Новая приватная вкладка
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, приватное окно
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Поиск
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Перейти
# The name of the row of pins.
home-favorites-row =
    .aria-label = Пины
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Здесь появятся пины этого Workspace.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Открыть все
home-favorites-folder-empty = Эта папка пуста.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Показывать пины
home-private-note = Приватное окно. { -brand-short-name } не ведёт журнал, не запоминает и не синхронизирует вкладки этого окна. Куки и данные сайтов хранятся, пока вы не закроете приватное окно.
