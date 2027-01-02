# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Пробіл
keys-name-menu = Клавіша меню
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Показати або приховати Workspace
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
        [macos] { $held }-клацання
       *[other] { $held }клацання
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Вилучити з цього сайту…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Червоний
color-name-orange = Помаранчевий
color-name-yellow = Жовтий
color-name-green = Зелений
color-name-cyan = Бірюзовий
color-name-blue = Синій
color-name-purple = Фіолетовий
color-name-pink = Рожевий
color-name-gray = Сірий
color-name-black = Чорний
color-name-custom = Власний колір

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = червоний
color-in-sentence-orange = помаранчевий
color-in-sentence-yellow = жовтий
color-in-sentence-green = зелений
color-in-sentence-cyan = бірюзовий
color-in-sentence-blue = синій
color-in-sentence-purple = фіолетовий
color-in-sentence-pink = рожевий
color-in-sentence-gray = сірий
color-in-sentence-black = чорний
color-in-sentence-custom = власний колір

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Типовий
emoji-tone-default-label = Типовий тон шкіри
emoji-tone-light = Світлий
emoji-tone-light-label = Світлий тон шкіри
emoji-tone-medium-light = Помірно світлий
emoji-tone-medium-light-label = Помірно світлий тон шкіри
emoji-tone-medium = Середній
emoji-tone-medium-label = Середній тон шкіри
emoji-tone-medium-dark = Помірно темний
emoji-tone-medium-dark-label = Помірно темний тон шкіри
emoji-tone-dark = Темний
emoji-tone-dark-label = Темний тон шкіри

## The emoji picker's groups, as headings

emoji-group-smileys = Смайлики та емоції
emoji-group-people = Люди і тіло
emoji-group-animals = Тварини і природа
emoji-group-food = Їжа і напої
emoji-group-travel = Подорожі та місця
emoji-group-activities = Дозвілля
emoji-group-objects = Предмети
emoji-group-symbols = Символи
emoji-group-flags = Прапори

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Емодзі
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Емодзі
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Пошук емодзі
    .aria-label = Пошук емодзі
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Тон шкіри
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Емодзі
# Shown when a search finds no emoji.
emoji-no-match = Емодзі не знайдено.
# The button that removes the chosen emoji.
emoji-remove = Без емодзі
emoji-cancel = Скасувати

## The dialog that picks one item of a long list

list-picker-cancel = Скасувати

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } не може зберегти ваші зміни
critical-save-warning = { -brand-short-name } не збереже змін, які ви вносите.
critical-save-try-again = Повторити спробу
critical-open-title = { -brand-short-name } не може відкрити ваші Workspace
critical-open-restart = Перезапустити
critical-open-restore = Відновити з резервної копії…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } не зміг відновити дані синхронізації, що були до оновлення
critical-restore-before-update-body = { -brand-short-name } і далі синхронізує дані, які ви маєте після оновлення.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Записати швидкодію
profiler-save = Зберегти запис швидкодії

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Копіювати адресу
launcher-copies-label = Копіювати
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Показати адресу
search-flip-show-search = Показати пошуковий запит
# The button beside a page's address that opens the site's protections.
page-address-privacy = Приватність і безпека

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Ваша картка { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, перший день
card-label-years = { $years ->
    [one] { $name }, { $years } рік
    [few] { $name }, { $years } роки
    [many] { $name }, { $years } років
   *[other] { $name }, { $years } років
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } рік з Arc
    [few] { $name }, { $years } роки з Arc
    [many] { $name }, { $years } років з Arc
   *[other] { $name }, { $years } років з Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } рік, із них з Arc: { $arcYears }
    [few] { $name }, { $years } роки, із них з Arc: { $arcYears }
    [many] { $name }, { $years } років, із них з Arc: { $arcYears }
   *[other] { $name }, { $years } років, із них з Arc: { $arcYears }
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Частина історії цього сайту може залишитися на ваших інших пристроях.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label }: переміщено на позицію { $position } з { $count }
# The same, for a row with no name.
elements-list-item-moved = Елемент переміщено на позицію { $position } з { $count }
# The tooltip of a row's grip.
elements-list-grip = Перетягніть, щоб перемістити, або перейдіть до цього маркера клавішею Tab і натисніть стрілку вгору чи вниз
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Виберіть один із цих варіантів.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Очистити пошук

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Назад до теки “{ $name }”
# Said to a screen reader after a favorite moves.
home-favorites-moved = Переміщено на позицію { $position } з { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Нова вкладка
home-private-title = Нова приватна вкладка
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, приватне вікно
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Пошук
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Перейти
# The name of the row of pins.
home-favorites-row =
    .aria-label = Закріплені сайти
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Тут з'являються сайти, закріплені в цьому Workspace.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Відкрити все
home-favorites-folder-empty = Ця тека порожня.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Показувати закріплені сайти
home-private-note = Приватне вікно. { -brand-short-name } не веде історії, не запам'ятовує і не синхронізує жодної вкладки цього вікна. Файли cookie та дані сайтів зберігаються, доки ви не закриєте приватне вікно.
