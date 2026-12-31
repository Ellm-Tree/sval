# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Space
keys-name-menu = Menu key
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Show or hide Workspaces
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
        [macos] { $held }-click
       *[other] { $held }click
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Remove from this site…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Red
color-name-orange = Orange
color-name-yellow = Yellow
color-name-green = Green
color-name-cyan = Cyan
color-name-blue = Blue
color-name-purple = Purple
color-name-pink = Pink
color-name-gray = Gray
color-name-black = Black
color-name-custom = Custom color

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = red
color-in-sentence-orange = orange
color-in-sentence-yellow = yellow
color-in-sentence-green = green
color-in-sentence-cyan = cyan
color-in-sentence-blue = blue
color-in-sentence-purple = purple
color-in-sentence-pink = pink
color-in-sentence-gray = gray
color-in-sentence-black = black
color-in-sentence-custom = custom color

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Default
emoji-tone-default-label = Default skin tone
emoji-tone-light = Light
emoji-tone-light-label = Light skin tone
emoji-tone-medium-light = Medium-light
emoji-tone-medium-light-label = Medium-light skin tone
emoji-tone-medium = Medium
emoji-tone-medium-label = Medium skin tone
emoji-tone-medium-dark = Medium-dark
emoji-tone-medium-dark-label = Medium-dark skin tone
emoji-tone-dark = Dark
emoji-tone-dark-label = Dark skin tone

## The emoji picker's groups, as headings

emoji-group-smileys = Smileys & Emotion
emoji-group-people = People & Body
emoji-group-animals = Animals & Nature
emoji-group-food = Food & Drink
emoji-group-travel = Travel & Places
emoji-group-activities = Activities
emoji-group-objects = Objects
emoji-group-symbols = Symbols
emoji-group-flags = Flags

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Search emoji
    .aria-label = Search emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Skin tone
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = No emoji match.
# The button that removes the chosen emoji.
emoji-remove = No emoji
emoji-cancel = Cancel

## The dialog that picks one item of a long list

list-picker-cancel = Cancel

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } can't save your changes
critical-save-warning = { -brand-short-name } won't keep the changes you make.
critical-save-try-again = Try Again
critical-open-title = { -brand-short-name } can't open your Workspaces
critical-open-restart = Restart
critical-open-restore = Restore from Backup…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } couldn't restore the sync data from before the update
critical-restore-before-update-body = { -brand-short-name } keeps syncing with your data from after the update.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Record Performance
profiler-save = Save Performance Recording

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Copy Address
launcher-copies-label = Copy
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Show address
search-flip-show-search = Show search
# The button beside a page's address that opens the site's protections.
page-address-privacy = Privacy and Security

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Your { -brand-short-name } Card

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, day one
card-label-years = { $years ->
    [one] { $name }, { $years } year
   *[other] { $name }, { $years } years
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } year on Arc
   *[other] { $name }, { $years } years on Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } year, { $arcYears } of them on Arc
   *[other] { $name }, { $years } years, { $arcYears } of them on Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Some of this site's history can stay on your other devices.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } moved to position { $position } of { $count }
# The same, for a row with no name.
elements-list-item-moved = Item moved to position { $position } of { $count }
# The tooltip of a row's grip.
elements-list-grip = Drag to move, or Tab to this grip and press the Up or Down arrow key
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Choose one of these options.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Clear search

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Back to { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Moved to position { $position } of { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = New tab
home-private-title = New private tab
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, private window
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Search
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Go
# The name of the row of Favorites.
home-favorites-row =
    .aria-label = Favorites
# Shown in place of the row while the Workspace has no pinned tab.
home-favorites-empty = Pinned tabs in this Workspace show up here.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Open all
home-favorites-folder-empty = This folder is empty.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Show Pins
home-private-note = Private window. { -brand-short-name } keeps no history, and doesn't remember or sync any of its tabs. Cookies and site data last until you close the private window.
