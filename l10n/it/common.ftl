# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Barra spaziatrice
keys-name-menu = Tasto Menu
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Mostra o nascondi i Workspace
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
        [macos] { $held }-clic
       *[other] { $held }clic
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Rimuovi da questo sito…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Rosso
color-name-orange = Arancione
color-name-yellow = Giallo
color-name-green = Verde
color-name-cyan = Ciano
color-name-blue = Blu
color-name-purple = Viola
color-name-pink = Rosa
color-name-gray = Grigio
color-name-black = Nero
color-name-custom = Colore personalizzato

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = rosso
color-in-sentence-orange = arancione
color-in-sentence-yellow = giallo
color-in-sentence-green = verde
color-in-sentence-cyan = ciano
color-in-sentence-blue = blu
color-in-sentence-purple = viola
color-in-sentence-pink = rosa
color-in-sentence-gray = grigio
color-in-sentence-black = nero
color-in-sentence-custom = colore personalizzato

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Predefinita
emoji-tone-default-label = Carnagione predefinita
emoji-tone-light = Chiara
emoji-tone-light-label = Carnagione chiara
emoji-tone-medium-light = Medio-chiara
emoji-tone-medium-light-label = Carnagione medio-chiara
emoji-tone-medium = Media
emoji-tone-medium-label = Carnagione media
emoji-tone-medium-dark = Medio-scura
emoji-tone-medium-dark-label = Carnagione medio-scura
emoji-tone-dark = Scura
emoji-tone-dark-label = Carnagione scura

## The emoji picker's groups, as headings

emoji-group-smileys = Faccine ed emozioni
emoji-group-people = Persone e corpo
emoji-group-animals = Animali e natura
emoji-group-food = Cibi e bevande
emoji-group-travel = Viaggi e luoghi
emoji-group-activities = Attività
emoji-group-objects = Oggetti
emoji-group-symbols = Simboli
emoji-group-flags = Bandiere

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Cerca emoji
    .aria-label = Cerca emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Carnagione
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Nessuna emoji corrispondente.
# The button that removes the chosen emoji.
emoji-remove = Nessuna emoji
emoji-cancel = Annulla

## The dialog that picks one item of a long list

list-picker-cancel = Annulla

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } non riesce a salvare le modifiche
critical-save-warning = { -brand-short-name } non conserverà le modifiche che fai.
critical-save-try-again = Riprova
critical-open-title = { -brand-short-name } non riesce ad aprire i tuoi Workspace
critical-open-restart = Riavvia
critical-open-restore = Ripristina da backup…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } non è riuscito a ripristinare i dati di sincronizzazione precedenti all’aggiornamento
critical-restore-before-update-body = { -brand-short-name } continua a sincronizzare con i dati successivi all’aggiornamento.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Registra prestazioni
profiler-save = Salva registrazione delle prestazioni

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Copia indirizzo
launcher-copies-label = Copia
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Mostra indirizzo
search-flip-show-search = Mostra ricerca
# The button beside a page's address that opens the site's protections.
page-address-privacy = Privacy e sicurezza

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = La tua Card di { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, primo giorno
card-label-years = { $years ->
    [one] { $name }, { $years } anno
   *[other] { $name }, { $years } anni
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } anno su Arc
   *[other] { $name }, { $years } anni su Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } anno, di cui { $arcYears } su Arc
   *[other] { $name }, { $years } anni, di cui { $arcYears } su Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Parte della cronologia di questo sito può restare sugli altri tuoi dispositivi.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label }: nuova posizione { $position } di { $count }
# The same, for a row with no name.
elements-list-item-moved = Elemento spostato alla posizione { $position } di { $count }
# The tooltip of a row's grip.
elements-list-grip = Trascina per spostare, oppure raggiungi questa maniglia con Tab e premi Freccia su o Freccia giù
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Scegli una di queste opzioni.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Cancella ricerca

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Torna a { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Nuova posizione: { $position } di { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Nuova scheda
home-private-title = Nuova scheda anonima
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, finestra anonima
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Cerca
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Vai
# The name of the row of pins.
home-favorites-row =
    .aria-label = Pin
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = I pin di questo Workspace compaiono qui.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Apri tutti
home-favorites-folder-empty = Questa cartella è vuota.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Mostra i pin
home-private-note = Finestra anonima. { -brand-short-name } non conserva la cronologia e non ricorda né sincronizza le schede di questa finestra. I cookie e i dati dei siti restano fino alla chiusura della finestra anonima.
