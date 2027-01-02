# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Mellanslag
keys-name-menu = Menytangenten
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Visa eller dölj Workspaces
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
        [macos] { $held }-klick
       *[other] { $held }klick
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Ta bort från den här webbplatsen…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Röd
color-name-orange = Orange
color-name-yellow = Gul
color-name-green = Grön
color-name-cyan = Cyan
color-name-blue = Blå
color-name-purple = Lila
color-name-pink = Rosa
color-name-gray = Grå
color-name-black = Svart
color-name-custom = Anpassad färg

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = röd
color-in-sentence-orange = orange
color-in-sentence-yellow = gul
color-in-sentence-green = grön
color-in-sentence-cyan = cyan
color-in-sentence-blue = blå
color-in-sentence-purple = lila
color-in-sentence-pink = rosa
color-in-sentence-gray = grå
color-in-sentence-black = svart
color-in-sentence-custom = anpassad färg

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Standard
emoji-tone-default-label = Standardhudton
emoji-tone-light = Ljus
emoji-tone-light-label = Ljus hudton
emoji-tone-medium-light = Mellanljus
emoji-tone-medium-light-label = Mellanljus hudton
emoji-tone-medium = Mellan
emoji-tone-medium-label = Mellanhudton
emoji-tone-medium-dark = Mellanmörk
emoji-tone-medium-dark-label = Mellanmörk hudton
emoji-tone-dark = Mörk
emoji-tone-dark-label = Mörk hudton

## The emoji picker's groups, as headings

emoji-group-smileys = Smileys och känslor
emoji-group-people = Människor och kropp
emoji-group-animals = Djur och natur
emoji-group-food = Mat och dryck
emoji-group-travel = Resor och platser
emoji-group-activities = Aktiviteter
emoji-group-objects = Föremål
emoji-group-symbols = Symboler
emoji-group-flags = Flaggor

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Sök emoji
    .aria-label = Sök emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Hudton
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Ingen emoji matchar.
# The button that removes the chosen emoji.
emoji-remove = Ingen emoji
emoji-cancel = Avbryt

## The dialog that picks one item of a long list

list-picker-cancel = Avbryt

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } kan inte spara dina ändringar
critical-save-warning = { -brand-short-name } behåller inte ändringarna du gör.
critical-save-try-again = Försök igen
critical-open-title = { -brand-short-name } kan inte öppna dina Workspaces
critical-open-restart = Starta om
critical-open-restore = Återställ från säkerhetskopia…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } kunde inte återställa synkdata från före uppdateringen
critical-restore-before-update-body = { -brand-short-name } fortsätter att synkronisera med dina data från efter uppdateringen.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Spela in prestanda
profiler-save = Spara prestandainspelning

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Kopiera adress
launcher-copies-label = Kopiera
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Visa adress
search-flip-show-search = Visa sökning
# The button beside a page's address that opens the site's protections.
page-address-privacy = Sekretess och säkerhet

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Ditt { -brand-short-name }-kort

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, dag ett
card-label-years = { $years ->
    [one] { $name }, { $years } år
   *[other] { $name }, { $years } år
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } år på Arc
   *[other] { $name }, { $years } år på Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } år, varav { $arcYears } på Arc
   *[other] { $name }, { $years } år, varav { $arcYears } på Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = En del av den här webbplatsens historik kan finnas kvar på dina andra enheter.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } flyttades till plats { $position } av { $count }
# The same, for a row with no name.
elements-list-item-moved = Objektet flyttades till plats { $position } av { $count }
# The tooltip of a row's grip.
elements-list-grip = Dra för att flytta, eller gå till det här handtaget med Tabb och tryck på Uppåtpil eller Nedåtpil
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Välj ett av de här alternativen.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Rensa sökning

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Tillbaka till { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Flyttad till plats { $position } av { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Ny flik
home-private-title = Ny privat flik
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, privat fönster
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Sök
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Gå
# The name of the row of pins.
home-favorites-row =
    .aria-label = Pins
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Pins i denna Workspace visas här.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Öppna alla
home-favorites-folder-empty = Den här mappen är tom.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Visa pins
home-private-note = Privat fönster. { -brand-short-name } sparar ingen historik och varken kommer ihåg eller synkroniserar någon av det här fönstrets flikar. Kakor och webbplatsdata finns kvar tills du stänger det privata fönstret.
