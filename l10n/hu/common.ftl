# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Szóköz
keys-name-menu = Menü billentyű
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Workspace-ek megjelenítése vagy elrejtése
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
        [macos] { $held }-kattintás
       *[other] { $held }kattintás
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Eltávolítás erről a webhelyről…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Piros
color-name-orange = Narancssárga
color-name-yellow = Sárga
color-name-green = Zöld
color-name-cyan = Cián
color-name-blue = Kék
color-name-purple = Lila
color-name-pink = Rózsaszín
color-name-gray = Szürke
color-name-black = Fekete
color-name-custom = Egyéni szín

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = piros
color-in-sentence-orange = narancssárga
color-in-sentence-yellow = sárga
color-in-sentence-green = zöld
color-in-sentence-cyan = cián
color-in-sentence-blue = kék
color-in-sentence-purple = lila
color-in-sentence-pink = rózsaszín
color-in-sentence-gray = szürke
color-in-sentence-black = fekete
color-in-sentence-custom = egyéni szín

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Alapértelmezett
emoji-tone-default-label = Alapértelmezett bőrszín
emoji-tone-light = Világos
emoji-tone-light-label = Világos bőrszín
emoji-tone-medium-light = Közepesen világos
emoji-tone-medium-light-label = Közepesen világos bőrszín
emoji-tone-medium = Közepes
emoji-tone-medium-label = Közepes bőrszín
emoji-tone-medium-dark = Közepesen sötét
emoji-tone-medium-dark-label = Közepesen sötét bőrszín
emoji-tone-dark = Sötét
emoji-tone-dark-label = Sötét bőrszín

## The emoji picker's groups, as headings

emoji-group-smileys = Mosolyok és érzelmek
emoji-group-people = Emberek és test
emoji-group-animals = Állatok és természet
emoji-group-food = Étel és ital
emoji-group-travel = Utazás és helyek
emoji-group-activities = Tevékenységek
emoji-group-objects = Tárgyak
emoji-group-symbols = Szimbólumok
emoji-group-flags = Zászlók

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emodzsi
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emodzsi
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Emodzsi keresése
    .aria-label = Emodzsi keresése
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Bőrszín
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emodzsik
# Shown when a search finds no emoji.
emoji-no-match = Nincs találat.
# The button that removes the chosen emoji.
emoji-remove = Nincs emodzsi
emoji-cancel = Mégse

## The dialog that picks one item of a long list

list-picker-cancel = Mégse

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = A { -brand-short-name } nem tudja menteni a változtatásait
critical-save-warning = A { -brand-short-name } nem őrzi meg azt, amit most módosít.
critical-save-try-again = Újrapróbálkozás
critical-open-title = A { -brand-short-name } nem tudja megnyitni a Workspace-eit
critical-open-restart = Újraindítás
critical-open-restore = Helyreállítás biztonsági mentésből…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = A { -brand-short-name } nem tudta helyreállítani a frissítés előtti szinkronizálási adatokat
critical-restore-before-update-body = A { -brand-short-name } továbbra is a frissítés utáni adataival szinkronizál.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Teljesítmény rögzítése
profiler-save = Teljesítményfelvétel mentése

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Cím másolása
launcher-copies-label = Másolás
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Cím megjelenítése
search-flip-show-search = Keresés megjelenítése
# The button beside a page's address that opens the site's protections.
page-address-privacy = Adatvédelem és biztonság

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Az Ön { -brand-short-name }-kártyája

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, első nap
card-label-years = { $years ->
    [one] { $name }, { $years } év
   *[other] { $name }, { $years } év
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } év az Arcon
   *[other] { $name }, { $years } év az Arcon
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } év, ebből { $arcYears } az Arcon
   *[other] { $name }, { $years } év, ebből { $arcYears } az Arcon
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = A webhely előzményeinek egy része megmaradhat a többi eszközén.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } áthelyezve: { $position }. hely, összesen { $count }
# The same, for a row with no name.
elements-list-item-moved = Elem áthelyezve: { $position }. hely, összesen { $count }
# The tooltip of a row's grip.
elements-list-grip = Húzza az áthelyezéshez, vagy lépjen a Tab billentyűvel erre a fogantyúra, és nyomja meg a Fel vagy a Le nyílbillentyűt
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Válasszon egyet ezek közül a lehetőségek közül.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Keresés törlése

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Vissza ide: { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Áthelyezve: { $position }. hely, összesen { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Új lap
home-private-title = Új privát lap
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, privát ablak
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Keresés
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Ugrás
# The name of the row of pins.
home-favorites-row =
    .aria-label = Rögzített lapok
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Itt jelennek meg a Workspace rögzített lapjai.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Összes megnyitása
home-favorites-folder-empty = Ez a mappa üres.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Rögzített lapok megjelenítése
home-private-note = Privát ablak. A { -brand-short-name } nem őriz meg előzményeket, és nem jegyzi meg, nem is szinkronizálja az ablak lapjait. A sütik és az oldaladatok a privát ablak bezárásáig maradnak meg.
