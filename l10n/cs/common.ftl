# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Mezerník
keys-name-menu = Klávesa nabídky
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Zobrazit nebo skrýt Workspacy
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
        [macos] { $held }-kliknutí
       *[other] { $held }kliknutí
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Odebrat z tohoto webu…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Červená
color-name-orange = Oranžová
color-name-yellow = Žlutá
color-name-green = Zelená
color-name-cyan = Azurová
color-name-blue = Modrá
color-name-purple = Fialová
color-name-pink = Růžová
color-name-gray = Šedá
color-name-black = Černá
color-name-custom = Vlastní barva

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = červená
color-in-sentence-orange = oranžová
color-in-sentence-yellow = žlutá
color-in-sentence-green = zelená
color-in-sentence-cyan = azurová
color-in-sentence-blue = modrá
color-in-sentence-purple = fialová
color-in-sentence-pink = růžová
color-in-sentence-gray = šedá
color-in-sentence-black = černá
color-in-sentence-custom = vlastní barva

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Výchozí
emoji-tone-default-label = Výchozí odstín pleti
emoji-tone-light = Světlý
emoji-tone-light-label = Světlý odstín pleti
emoji-tone-medium-light = Středně světlý
emoji-tone-medium-light-label = Středně světlý odstín pleti
emoji-tone-medium = Střední
emoji-tone-medium-label = Střední odstín pleti
emoji-tone-medium-dark = Středně tmavý
emoji-tone-medium-dark-label = Středně tmavý odstín pleti
emoji-tone-dark = Tmavý
emoji-tone-dark-label = Tmavý odstín pleti

## The emoji picker's groups, as headings

emoji-group-smileys = Smajlíky a emoce
emoji-group-people = Lidé a tělo
emoji-group-animals = Zvířata a příroda
emoji-group-food = Jídlo a pití
emoji-group-travel = Cestování a místa
emoji-group-activities = Aktivity
emoji-group-objects = Předměty
emoji-group-symbols = Symboly
emoji-group-flags = Vlajky

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Hledat emoji
    .aria-label = Hledat emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Odstín pleti
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Žádné emoji neodpovídá.
# The button that removes the chosen emoji.
emoji-remove = Bez emoji
emoji-cancel = Zrušit

## The dialog that picks one item of a long list

list-picker-cancel = Zrušit

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } nemůže uložit vaše změny
critical-save-warning = { -brand-short-name } neuchová změny, které uděláte.
critical-save-try-again = Zkusit znovu
critical-open-title = { -brand-short-name } nemůže otevřít vaše Workspacy
critical-open-restart = Restartovat
critical-open-restore = Obnovit ze zálohy…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = Data synchronizace z doby před aktualizací se nepodařilo obnovit
critical-restore-before-update-body = { -brand-short-name } dál synchronizuje vaše data z doby po aktualizaci.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Zaznamenat výkon
profiler-save = Uložit záznam výkonu

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Kopírovat adresu
launcher-copies-label = Kopírovat
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Zobrazit adresu
search-flip-show-search = Zobrazit hledání
# The button beside a page's address that opens the site's protections.
page-address-privacy = Soukromí a zabezpečení

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Vaše karta { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, první den
card-label-years =
    { $years ->
        [one] { $name }, { $years } rok
        [few] { $name }, { $years } roky
        [many] { $name }, { $years } roku
       *[other] { $name }, { $years } let
    }
# Every year was on Arc.
card-label-years-on-arc =
    { $years ->
        [one] { $name }, { $years } rok s Arcem
        [few] { $name }, { $years } roky s Arcem
        [many] { $name }, { $years } roku s Arcem
       *[other] { $name }, { $years } let s Arcem
    }
card-label-years-some-on-arc =
    { $years ->
        [one] { $name }, { $years } rok, z toho { $arcYears } s Arcem
        [few] { $name }, { $years } roky, z toho { $arcYears } s Arcem
        [many] { $name }, { $years } roku, z toho { $arcYears } s Arcem
       *[other] { $name }, { $years } let, z toho { $arcYears } s Arcem
    }

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Část historie tohoto webu může zůstat na vašich ostatních zařízeních.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = Položka { $label } přesunuta na pozici { $position } z { $count }
# The same, for a row with no name.
elements-list-item-moved = Položka přesunuta na pozici { $position } z { $count }
# The tooltip of a row's grip.
elements-list-grip = Přesuňte tažením, nebo na tento úchyt přejděte klávesou Tab a stiskněte šipku nahoru nebo dolů
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Vyberte jednu z těchto možností.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Vymazat hledání

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Zpět do složky { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Přesunuto na pozici { $position } z { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Nový panel
home-private-title = Nový anonymní panel
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, anonymní okno
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Vyhledat
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Přejít
# The name of the row of pins.
home-favorites-row =
    .aria-label = Piny
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Tady se zobrazí piny tohoto Workspacu.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Otevřít vše
home-favorites-folder-empty = Tato složka je prázdná.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Zobrazit piny
home-private-note = Anonymní okno. { -brand-short-name } neukládá historii a žádný z panelů tohoto okna si nepamatuje ani nesynchronizuje. Cookies a data stránek vydrží, dokud anonymní okno nezavřete.
