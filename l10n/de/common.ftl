# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Leertaste
keys-name-menu = Menütaste
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Workspaces anzeigen oder ausblenden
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
        [macos] { $held }-Klick
       *[other] { $held }Klick
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Von dieser Website entfernen…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Rot
color-name-orange = Orange
color-name-yellow = Gelb
color-name-green = Grün
color-name-cyan = Cyan
color-name-blue = Blau
color-name-purple = Violett
color-name-pink = Pink
color-name-gray = Grau
color-name-black = Schwarz
color-name-custom = Benutzerdefinierte Farbe

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = rot
color-in-sentence-orange = orange
color-in-sentence-yellow = gelb
color-in-sentence-green = grün
color-in-sentence-cyan = cyan
color-in-sentence-blue = blau
color-in-sentence-purple = violett
color-in-sentence-pink = pink
color-in-sentence-gray = grau
color-in-sentence-black = schwarz
color-in-sentence-custom = benutzerdefinierte Farbe

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Standard
emoji-tone-default-label = Standard-Hautfarbe
emoji-tone-light = Hell
emoji-tone-light-label = Helle Hautfarbe
emoji-tone-medium-light = Mittelhell
emoji-tone-medium-light-label = Mittelhelle Hautfarbe
emoji-tone-medium = Mittel
emoji-tone-medium-label = Mittlere Hautfarbe
emoji-tone-medium-dark = Mitteldunkel
emoji-tone-medium-dark-label = Mitteldunkle Hautfarbe
emoji-tone-dark = Dunkel
emoji-tone-dark-label = Dunkle Hautfarbe

## The emoji picker's groups, as headings

emoji-group-smileys = Smileys und Emotionen
emoji-group-people = Personen und Körper
emoji-group-animals = Tiere und Natur
emoji-group-food = Essen und Trinken
emoji-group-travel = Reisen und Orte
emoji-group-activities = Aktivitäten
emoji-group-objects = Objekte
emoji-group-symbols = Symbole
emoji-group-flags = Flaggen

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Emoji suchen
    .aria-label = Emoji suchen
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Hautfarbe
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Kein passendes Emoji gefunden.
# The button that removes the chosen emoji.
emoji-remove = Kein Emoji
emoji-cancel = Abbrechen

## The dialog that picks one item of a long list

list-picker-cancel = Abbrechen

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } kann Ihre Änderungen nicht speichern
critical-save-warning = { -brand-short-name } behält die Änderungen nicht, die Sie vornehmen.
critical-save-try-again = Erneut versuchen
critical-open-title = { -brand-short-name } kann Ihre Workspaces nicht öffnen
critical-open-restart = Neu starten
critical-open-restore = Aus Sicherung wiederherstellen…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } konnte die Sync-Daten von vor dem Update nicht wiederherstellen
critical-restore-before-update-body = { -brand-short-name } synchronisiert weiterhin mit Ihren Daten aus der Zeit nach dem Update.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Leistung aufzeichnen
profiler-save = Leistungsaufzeichnung speichern

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Adresse kopieren
launcher-copies-label = Kopieren
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Adresse anzeigen
search-flip-show-search = Suche anzeigen
# The button beside a page's address that opens the site's protections.
page-address-privacy = Datenschutz und Sicherheit

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Ihre { -brand-short-name }-Karte

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, erster Tag
card-label-years = { $years ->
    [one] { $name }, { $years } Jahr
   *[other] { $name }, { $years } Jahre
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } Jahr mit Arc
   *[other] { $name }, { $years } Jahre mit Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } Jahr, davon { $arcYears } mit Arc
   *[other] { $name }, { $years } Jahre, davon { $arcYears } mit Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Ein Teil der Chronik dieser Website kann auf Ihren anderen Geräten bleiben.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } an Position { $position } von { $count } verschoben
# The same, for a row with no name.
elements-list-item-moved = Element an Position { $position } von { $count } verschoben
# The tooltip of a row's grip.
elements-list-grip = Zum Verschieben ziehen oder mit Tab zu diesem Griff gehen und die Pfeiltaste nach oben oder unten drücken
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Wählen Sie eine dieser Optionen.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Suche leeren

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Zurück zu { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = An Position { $position } von { $count } verschoben

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Neuer Tab
home-private-title = Neuer privater Tab
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, privates Fenster
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Suchen
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Los
# The name of the row of pins.
home-favorites-row =
    .aria-label = Pins
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Pins in diesem Workspace erscheinen hier.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Alle öffnen
home-favorites-folder-empty = Dieser Ordner ist leer.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Pins anzeigen
home-private-note = Privates Fenster. { -brand-short-name } speichert keine Chronik und merkt sich und synchronisiert keinen Tab dieses Fensters. Cookies und Website-Daten bleiben, bis Sie das private Fenster schließen.
