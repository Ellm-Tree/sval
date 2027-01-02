# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Spacja
keys-name-menu = Klawisz menu
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Pokaż lub ukryj Workspace’y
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
        [macos] { $held }-kliknięcie
       *[other] { $held }kliknięcie
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Usuń z tej witryny…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Czerwony
color-name-orange = Pomarańczowy
color-name-yellow = Żółty
color-name-green = Zielony
color-name-cyan = Cyjan
color-name-blue = Niebieski
color-name-purple = Fioletowy
color-name-pink = Różowy
color-name-gray = Szary
color-name-black = Czarny
color-name-custom = Własny kolor

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = czerwony
color-in-sentence-orange = pomarańczowy
color-in-sentence-yellow = żółty
color-in-sentence-green = zielony
color-in-sentence-cyan = cyjan
color-in-sentence-blue = niebieski
color-in-sentence-purple = fioletowy
color-in-sentence-pink = różowy
color-in-sentence-gray = szary
color-in-sentence-black = czarny
color-in-sentence-custom = własny kolor

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Domyślny
emoji-tone-default-label = Domyślny odcień skóry
emoji-tone-light = Jasny
emoji-tone-light-label = Jasny odcień skóry
emoji-tone-medium-light = Średnio jasny
emoji-tone-medium-light-label = Średnio jasny odcień skóry
emoji-tone-medium = Średni
emoji-tone-medium-label = Średni odcień skóry
emoji-tone-medium-dark = Średnio ciemny
emoji-tone-medium-dark-label = Średnio ciemny odcień skóry
emoji-tone-dark = Ciemny
emoji-tone-dark-label = Ciemny odcień skóry

## The emoji picker's groups, as headings

emoji-group-smileys = Buźki i emocje
emoji-group-people = Ludzie i ciało
emoji-group-animals = Zwierzęta i przyroda
emoji-group-food = Jedzenie i napoje
emoji-group-travel = Podróże i miejsca
emoji-group-activities = Aktywności
emoji-group-objects = Przedmioty
emoji-group-symbols = Symbole
emoji-group-flags = Flagi

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Szukaj emoji
    .aria-label = Szukaj emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Odcień skóry
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Brak pasujących emoji.
# The button that removes the chosen emoji.
emoji-remove = Bez emoji
emoji-cancel = Anuluj

## The dialog that picks one item of a long list

list-picker-cancel = Anuluj

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } nie może zachować Twoich zmian
critical-save-warning = { -brand-short-name } nie zachowa zmian, które wprowadzasz.
critical-save-try-again = Spróbuj ponownie
critical-open-title = { -brand-short-name } nie może otworzyć Twoich Workspace’ów
critical-open-restart = Uruchom ponownie
critical-open-restore = Przywróć z kopii zapasowej…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } nie mógł przywrócić danych synchronizacji sprzed aktualizacji
critical-restore-before-update-body = { -brand-short-name } dalej synchronizuje Twoje dane z okresu po aktualizacji.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Nagraj wydajność
profiler-save = Zapisz nagranie wydajności

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Kopiuj adres
launcher-copies-label = Kopiuj
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Pokaż adres
search-flip-show-search = Pokaż wyszukiwanie
# The button beside a page's address that opens the site's protections.
page-address-privacy = Prywatność i bezpieczeństwo

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Twoja wizytówka { -brand-short-name(case: "gen") }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, dzień pierwszy
card-label-years = { $years ->
    [one] { $name }, { $years } rok
    [few] { $name }, { $years } lata
   *[many] { $name }, { $years } lat
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } rok w Arc
    [few] { $name }, { $years } lata w Arc
   *[many] { $name }, { $years } lat w Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } rok, z czego { $arcYears } w Arc
    [few] { $name }, { $years } lata, z czego { $arcYears } w Arc
   *[many] { $name }, { $years } lat, z czego { $arcYears } w Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Część historii tej witryny może zostać na Twoich innych urządzeniach.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = Przeniesiono „{ $label }” na pozycję { $position } z { $count }
# The same, for a row with no name.
elements-list-item-moved = Przeniesiono element na pozycję { $position } z { $count }
# The tooltip of a row's grip.
elements-list-grip = Przeciągnij, aby przenieść, albo przejdź do tego uchwytu klawiszem Tab i naciśnij strzałkę w górę lub w dół
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Wybierz jedną z tych opcji.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Wyczyść wyszukiwanie

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Wróć do folderu „{ $name }”
# Said to a screen reader after a favorite moves.
home-favorites-moved = Przeniesiono na pozycję { $position } z { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Nowa karta
home-private-title = Nowa karta prywatna
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, okno prywatne
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Szukaj
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Przejdź
# The name of the row of pins.
home-favorites-row =
    .aria-label = Piny
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Tutaj pojawiają się Piny tego Workspace’a.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Otwórz wszystkie
home-favorites-folder-empty = Ten folder jest pusty.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Pokazuj Piny
home-private-note = Okno prywatne. { -brand-short-name } nie zachowuje historii oraz nie zapamiętuje ani nie synchronizuje żadnej karty tego okna. Ciasteczka i dane witryn są przechowywane do zamknięcia okna prywatnego.
