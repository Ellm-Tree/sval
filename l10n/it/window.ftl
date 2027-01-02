# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nuova finestra Peek
menubar-launcher = Launcher…
menubar-restore-backup = Ripristina Workspace da backup…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Attiva Zero-G
menubar-exit-zero-g = Esci da Zero-G
menubar-card = La tua Card di { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = Nuovo Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Nascondi pannello del Workspace
menubar-show-panel = Mostra pannello del Workspace
menubar-previous-workspace = Workspace precedente
menubar-next-workspace = Workspace successivo
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Preferiti
menubar-favorites-accesskey = P
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Aggiungi ai Preferiti
menubar-remove-from-favorites = Rimuovi dai Preferiti
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archivio
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Scheda
menubar-tab-accesskey = d
menubar-reopen-last-closed-tab = Riapri l’ultima scheda chiusa
menubar-copy-address = Copia indirizzo
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Copia indirizzo pulito
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Crea Markup
menubar-exit-markup = Esci da Markup
menubar-take-screenshot = Cattura schermata
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Estensioni
menubar-extensions-accesskey = E
menubar-battery-saver = Risparmio energetico
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Documentazione di { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Invia feedback…
menubar-reddit = { -brand-short-name } su Reddit
menubar-bluesky = { -brand-short-name } su Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Altri menu

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Barra degli strumenti
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Estensioni aggiunte alla barra
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Mostra o nascondi i Workspace
# The mark a private window shows.
toolbar-private-badge = Anonima
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Dispositivi
toolbar-media = Video e audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Impostazioni del sito
toolbar-translate = Traduci
toolbar-reader-view = Modalità lettura
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Attiva Modalità lettura
toolbar-reader-view-close = Chiudi Modalità lettura
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Preferito
toolbar-favorite-add = Aggiungi ai Preferiti
toolbar-favorite-remove = Rimuovi dai Preferiti
toolbar-split-view = Split
toolbar-battery-saver = Risparmio energetico
toolbar-history = Cronologia
toolbar-downloads = Download
toolbar-notices = Avvisi
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Altri strumenti

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Finestra
toolbar-set-navigation = Navigazione
toolbar-set-private-window = Finestra anonima
toolbar-set-privacy = Privacy e sicurezza
toolbar-set-address = Indirizzo
toolbar-set-site-controls = Controlli del sito
toolbar-set-page = Pagina
toolbar-set-more-tools = Altri strumenti
toolbar-set-battery-saver = Risparmio energetico
toolbar-set-extensions = Estensioni
toolbar-set-split-view = Split
toolbar-set-records = Download e cronologia

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (solo sui siti web)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: attivo. Fai clic per disattivare JavaScript per questo sito e ricaricare.
       *[off] JavaScript: disattivato. Fai clic per attivare JavaScript per questo sito e ricaricare.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: attivo. Fai clic per disattivare JavaScript per { $host } e ricaricare.
       *[off] JavaScript: disattivato. Fai clic per attivare JavaScript per { $host } e ricaricare.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: attivo per questo sito in base alla tua regola. Fai clic per disattivare JavaScript e ricaricare.
       *[off] JavaScript: disattivato per questo sito in base alla tua regola. Fai clic per attivare JavaScript e ricaricare.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: attivo per { $host } in base alla tua regola. Fai clic per disattivare JavaScript e ricaricare.
       *[off] JavaScript: disattivato per { $host } in base alla tua regola. Fai clic per attivare JavaScript e ricaricare.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: attivo (non modificabile in una finestra anonima)
       *[off] JavaScript: disattivato (non modificabile in una finestra anonima)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: attivo per questo sito in base alla tua regola (non modificabile in una finestra anonima)
       *[off] JavaScript: disattivato per questo sito in base alla tua regola (non modificabile in una finestra anonima)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: attivo per { $host } in base alla tua regola (non modificabile in una finestra anonima)
       *[off] JavaScript: disattivato per { $host } in base alla tua regola (non modificabile in una finestra anonima)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Mostra pannello del Workspace
toolbar-show-panel-named = Mostra pannello del Workspace, { $name }
toolbar-devices-in-use = In uso: { $devices }. Fai clic per mostrare il pannello del Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] fotocamera
        [microphone] microfono
        [screen] schermo
        [xr] visore VR
       *[serial] dispositivo seriale
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] fotocamera
        [microphone] microfono
        [screen] schermo
        [xr] visore VR
       *[serial] dispositivo seriale
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Pannello del Workspace
shortcuts-group-favorites = Preferiti
shortcuts-group-pins = Pin
shortcuts-group-links = Link

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Mostra o nascondi il pannello del Workspace
shortcuts-previous-workspace = Workspace precedente
shortcuts-next-workspace = Workspace successivo
shortcuts-new-workspace = Nuovo Workspace
shortcuts-move-between-areas = Passa tra barra degli indirizzi, pannello del Workspace e pagina
shortcuts-next-row = Riga successiva
shortcuts-previous-row = Riga precedente
shortcuts-first-row = Prima riga
shortcuts-last-row = Ultima riga
shortcuts-extend-down = Estendi la selezione verso il basso
shortcuts-extend-up = Estendi la selezione verso l’alto
shortcuts-toggle-selected = Seleziona o deseleziona la riga
shortcuts-clear-selection = Annulla la selezione
shortcuts-go-to-row-by-name = Vai a una riga in base al nome
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Digita le prime lettere del nome
shortcuts-open-group = Apri un gruppo
shortcuts-close-group = Chiudi un gruppo, o vai al gruppo della riga
shortcuts-activate-row = Mostra la scheda, oppure apri o chiudi il gruppo
shortcuts-rename = Rinomina
shortcuts-close-row = Chiudi la scheda, o elimina il gruppo
shortcuts-move-up = Sposta su
shortcuts-move-down = Sposta giù
shortcuts-move-into-group = Sposta nel gruppo soprastante
shortcuts-move-out-of-group = Sposta fuori dal gruppo
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Riquadro successivo in uno Split
shortcuts-previous-pane = Riquadro precedente in uno Split
shortcuts-move-pane-left = Sposta il riquadro a sinistra nello Split
shortcuts-move-pane-right = Sposta il riquadro a destra nello Split
shortcuts-row-menu = Apri il menu della riga
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Allarga o restringi il pannello del Workspace, dal bordo

## Favorites' shortcuts

shortcuts-favorite-menu = Apri il menu di un preferito, nel menu Preferiti
shortcuts-move-between-favorites = Passa da un preferito all’altro nella pagina iniziale
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Tasti freccia
shortcuts-move-favorite-left = Sposta un preferito a sinistra nella pagina iniziale
shortcuts-move-favorite-right = Sposta un preferito a destra nella pagina iniziale
shortcuts-add-favorite = Aggiungi la pagina ai Preferiti
shortcuts-manage-favorites = Gestisci Preferiti

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Vai al pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Apri un link in un Quick Peek
shortcuts-toggle-history = Mostra o nascondi la cronologia
shortcuts-show-history = Mostra la cronologia
shortcuts-full-screen = Schermo intero
shortcuts-reader-view = Modalità lettura
shortcuts-search-web = Cerca sul Web
shortcuts-split-tab = Dividi la scheda, o aggiungi un riquadro allo Split
shortcuts-separate-split = Separa lo Split
shortcuts-toggle-markup = Crea Markup o esci da Markup
shortcuts-copy-clean-address = Copia l’indirizzo della pagina senza parametri di tracciamento
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } o { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Annulla
favorites-menu-redo = Ripeti
favorites-menu-open = Apri
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Apri in
favorites-menu-open-window = Apri in nuova finestra
favorites-menu-open-private = Apri in finestra anonima
# Opens every favorite in a folder.
favorites-menu-open-all = Apri tutti
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Appunta
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Sposta nei Preferiti
favorites-menu-pin-here = Appunta a questo Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Mostra in
favorites-menu-rename = Rinomina
favorites-menu-edit-address = Modifica indirizzo
favorites-menu-delete = Elimina
favorites-menu-cut = Taglia
favorites-menu-copy = Copia
favorites-menu-paste = Incolla
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Sposta in
favorites-menu-move-up = Sposta su
favorites-menu-move-down = Sposta giù
favorites-menu-move-left = Sposta a sinistra
favorites-menu-move-right = Sposta a destra
favorites-menu-sort-by-name = Ordina per nome
favorites-menu-new-folder = Nuova cartella
favorites-menu-new-separator = Nuovo separatore
favorites-menu-export = Esporta…
favorites-menu-manage = Gestisci Preferiti…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Rinomina…
favorites-menu-edit-address-dialog = Modifica indirizzo…
favorites-menu-new-folder-dialog = Nuova cartella…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Solo su questo dispositivo
# The folder that holds every favorite.
favorites-menu-root-folder = Preferiti
favorites-menu-untitled-folder = Cartella senza nome
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = in { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Aprire { $count } scheda?
       *[other] Aprire { $count } schede?
    }
favorites-menu-open-tabs-body = Aprirne così tante insieme potrebbe rallentare { -brand-short-name }.
favorites-menu-open-tabs-warn = Avvisami quando l’apertura di più schede potrebbe rallentare { -brand-short-name }
favorites-menu-open-tabs-confirm = Apri schede

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Rinomina preferito
favorites-menu-rename-folder-title = Rinomina cartella
favorites-menu-rename-pin-title = Rinomina pin
favorites-menu-rename-pin-folder-title = Rinomina cartella di pin
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Nome
favorites-menu-rename-confirm = Rinomina
favorites-menu-edit-address-title = Modifica indirizzo
# The label of the field for a favorite's address.
favorites-menu-address-field = Indirizzo
favorites-menu-address-invalid = Questo non è un indirizzo che { -brand-short-name } può aprire.
favorites-menu-edit-address-confirm = Salva
favorites-menu-delete-folder-title = Eliminare la cartella “{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] La cartella contiene { $count } preferito. Annulla, in questo menu, riporta indietro il preferito.
       *[other] La cartella contiene { $count } preferiti. Annulla, in questo menu, riporta indietro i preferiti.
    }
favorites-menu-delete-folder-confirm = Elimina cartella
favorites-menu-new-folder-title = Nuova cartella
favorites-menu-new-pin-folder-title = Crea cartella di pin
favorites-menu-new-folder-confirm = Crea

## Manage Favorites

favorites-menu-editor-empty = Non hai ancora aggiunto nessun preferito.
favorites-menu-editor-no-matches = Nessun preferito corrisponde alla ricerca.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nuova cartella
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Apri
favorites-menu-editor-key-rename = Rinomina
favorites-menu-editor-key-delete = Elimina
favorites-menu-editor-key-move = Sposta
favorites-menu-editor-key-undo = Annulla
favorites-menu-editor-key-close = Chiudi
# The dialog's title.
favorites-menu-editor-title = Gestisci Preferiti
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Cerca nei Preferiti
    .aria-label = Cerca nei Preferiti
# The button that makes a folder.
favorites-menu-editor-new-folder = Nuova cartella
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Nome
favorites-menu-editor-column-address = Indirizzo
favorites-menu-editor-column-folder = Cartella
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Preferiti
favorites-menu-editor-done = Fatto

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } preferito eliminato
       *[other] { $favorites } preferiti eliminati
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } cartella eliminata
       *[other] { $folders } cartelle eliminate
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } separatore eliminato
       *[other] { $separators } separatori eliminati
    }
favorites-menu-editor-deleted-favorite-folder =
    Eliminati: { $favorites ->
        [one] { $favorites } preferito
       *[other] { $favorites } preferiti
    } e { $folders ->
        [one] { $folders } cartella
       *[other] { $folders } cartelle
    }
favorites-menu-editor-deleted-favorite-separator =
    Eliminati: { $favorites ->
        [one] { $favorites } preferito
       *[other] { $favorites } preferiti
    } e { $separators ->
        [one] { $separators } separatore
       *[other] { $separators } separatori
    }
favorites-menu-editor-deleted-folder-separator =
    Eliminati: { $folders ->
        [one] { $folders } cartella
       *[other] { $folders } cartelle
    } e { $separators ->
        [one] { $separators } separatore
       *[other] { $separators } separatori
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Eliminati: { $favorites ->
        [one] { $favorites } preferito
       *[other] { $favorites } preferiti
    }, { $folders ->
        [one] { $folders } cartella
       *[other] { $folders } cartelle
    } e { $separators ->
        [one] { $separators } separatore
       *[other] { $separators } separatori
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Attiva su
extensions-menu-enabled-on-site = Attiva su { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Aggiungi alla barra degli strumenti
extensions-menu-unpin = Rimuovi dalla barra degli strumenti
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Aggiungi alla barra degli strumenti
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Aggiungi alla barra degli strumenti in
extensions-menu-select-all = Seleziona tutto
extensions-menu-deselect-all = Deseleziona tutto
extensions-menu-view-in-sidebar = Visualizza nella barra laterale
extensions-menu-manage = Gestisci estensione
extensions-menu-disable = Disattiva estensione…
extensions-menu-remove = Rimuovi estensione
extensions-menu-disable-title = Disattivare { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } uscirà dal menu delle estensioni e non funzionerà su nessun sito. Puoi riattivare { $name } in Impostazioni › Estensioni.
extensions-menu-disable-confirm = Disattiva

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Non può vedere né modificare nulla su { $site }
extensions-menu-can-one = Può { $first }
extensions-menu-can-two = Può { $first } e { $second }
extensions-menu-can-three = Può { $first }, { $second } e { $third }
extensions-menu-can-four = Può { $first }, { $second }, { $third } e { $fourth }
extensions-menu-can-pages = leggere e modificare le pagine di { $site }
extensions-menu-can-requests = vedere ogni connessione effettuata dalle pagine di { $site }
extensions-menu-can-block = vedere e bloccare ogni connessione effettuata dalle pagine di { $site }
extensions-menu-can-cookies = leggere e modificare i cookie di { $site }
extensions-menu-can-navigation = vedere quali pagine di { $site } apri

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Apri link in Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Apri link in Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Apri link nel Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Apri link in scheda isolata
page-menu-add-link-favorite = Aggiungi link ai Preferiti
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Crea Markup
page-menu-exit-markup = Esci da Markup

## The Reload button's menu

page-menu-reload = Ricarica
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Ricarica ignorando la cache
page-menu-clear-cache-reload = Svuota la cache del sito e ricarica

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Peek anonimo
peek-tag-tooltip = Questo Peek non è in un Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Questo Peek non è in un Workspace, e { -brand-short-name } sposta il Peek in Cronologia › Schede archiviate se non lo usi per { $time }.
peek-tag-private-tooltip = Questo Peek anonimo si chiude quando chiudi la finestra anonima da cui lo hai aperto.
peek-tag-private-tooltip-idle = Questo Peek anonimo si chiude quando chiudi la finestra anonima da cui lo hai aperto, oppure se non usi il Peek per { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } settimana
       *[other] { $count } settimane
    }
peek-idle-days =
    { $count ->
        [one] { $count } giorno
       *[other] { $count } giorni
    }
peek-idle-hours =
    { $count ->
        [one] { $count } ora
       *[other] { $count } ore
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minuto
       *[other] { $count } minuti
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = adesso
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Chiudi
peek-switcher-close-named = Chiudi { $title }
peek-switcher-close-all = Chiudi tutti i Peek

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace “{ $name }”
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace senza nome
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Apri in { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Apri nel { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Apri in finestra anonima
peek-open-private-label = Apri in { $name }
peek-open-private-name = Finestra anonima
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Apri in un altro Workspace
peek-open-new-window = Apri in nuova finestra ({ $click })
peek-open-in-new-window = Apri nel { $workspace } in una nuova finestra
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Isolato: i siti qui non possono vedere gli accessi degli altri Workspace
peek-isolated-hint = Isolato. Potresti dover effettuare di nuovo l’accesso.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Impossibile aprire questa pagina nel { $workspace }
peek-cant-open-body-signed-in = Questo Peek usa gli accessi di un altro Workspace, quindi la pagina dovrebbe essere caricata di nuovo nel { $workspace }, e questa pagina non può essere caricata in quel modo.
peek-cant-open-body-isolated = Il { $workspace } è isolato, quindi la pagina dovrebbe essere caricata di nuovo nel { $workspace }, e questa pagina non può essere caricata in quel modo.
peek-cant-open-body-own-sign-ins = La pagina di questo Peek ha accessi propri, quindi dovrebbe essere caricata di nuovo nel { $workspace }, e questa pagina non può essere caricata in quel modo.
peek-cant-open-confirm = OK
peek-reload-title = Aprire nel { $workspace }?
peek-reload-body-signed-in = Questo Peek usa gli accessi di un altro Workspace, quindi questa pagina viene ricaricata con gli accessi del { $workspace } e potresti dover effettuare di nuovo l’accesso. La pagina perde la cronologia per tornare indietro e tutto ciò che vi è stato digitato.
peek-reload-body-isolated = Il { $workspace } è isolato, quindi questa pagina viene ricaricata con gli accessi del { $workspace } e potresti dover effettuare di nuovo l’accesso. La pagina perde la cronologia per tornare indietro e tutto ciò che vi è stato digitato.
peek-reload-body-own-sign-ins = La pagina di questo Peek ha accessi propri, quindi viene ricaricata con gli accessi del { $workspace } e potresti dover effettuare di nuovo l’accesso. La pagina perde la cronologia per tornare indietro e tutto ciò che vi è stato digitato.
peek-reload-quiet = Non ricordarmi più che i link vengono ricaricati nei Workspace isolati
peek-reload-confirm = Apri

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking ha aperto questo link nel { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Impostazioni

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Copia indirizzo
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Apri in Split
quick-peek-open-as-tab = Apri come scheda
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Chiudi Quick Peek
quick-peek-close-tooltip = Chiudi ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Da { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Mostra questa pagina accanto a questa scheda in uno Split
quick-peek-split-join = Aggiungi questa pagina a questo Split
quick-peek-split-full = Uno Split contiene al massimo { $count } pagine, e questo Split è pieno
quick-peek-split-pin = Non puoi creare uno Split perché la pagina da cui hai aperto questo Quick Peek è un pin

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Cerca nella cronologia
# The button that opens the menu of groupings and orders below.
history-group-by = Raggruppa per
# The name of the switch between the four lists below.
history-lists-label = Mostra
history-list-all = Tutto
history-list-closed = Chiuse
history-list-archived = Archiviate
# Closed tabs that had text typed into their page.
history-list-drafts = Bozze
# The name of the switch between the two scopes below.
history-scope-label = Mostra da
history-scope-this-workspace = Questo Workspace
history-scope-all-workspaces = Tutti i Workspace
# The list's name.
history-list-label = Cronologia
# The panel's page's title.
history-panel-title = Cronologia
history-clear-recent = Cancella la cronologia recente…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Cancella la cronologia recente

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Data
history-group-site = Sito
history-group-date-site = Data e sito
history-group-none = Nessuno
history-sort-recent = Più recenti
history-sort-visited = Più visitati

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Bozza
history-mark-closed = Chiusa
history-mark-archived = Archiviata
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, ripristinata
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Workspace eliminato

## The list with nothing to show

history-empty-this-workspace = Nessuna cronologia in questo Workspace
history-empty-all = Nessuna cronologia
# Nothing matches the search.
history-empty-matches = Nessuna corrispondenza
history-empty-archived = Nessuna scheda archiviata
history-empty-closed = Nessuna scheda chiusa
history-empty-drafts = Nessuna bozza

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Riapri scheda
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Copia testo digitato
history-menu-copy-address = Copia indirizzo
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Copia indirizzo pulito
history-menu-delete-closed-tab = Elimina scheda chiusa
history-menu-delete-archived-tab = Elimina scheda archiviata
history-menu-delete-page = Elimina pagina
history-menu-open-here = Apri in questo Workspace
history-menu-open-there = Apri in { $name }
history-menu-open-peek = Apri in Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Apri in Quick Peek
history-menu-split = Dividi con questa scheda
history-menu-create-markup = Crea Markup
history-menu-forget-site = Dimentica questo sito…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Cancella la cronologia recente
history-clear-data-title = Elimina dati di navigazione
history-clear-on-close-title = Cancella alla chiusura di { -brand-short-name }
history-clear-confirm = Cancella
history-clear-on-close-confirm = Salva modifiche
# On the button while the clear runs.
history-clearing = Cancellazione in corso…
# The name of the menu of time ranges.
history-clear-range-label = Intervallo di tempo
history-clear-cancel = Annulla

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Ultima ora
history-clear-range-two-hours = Ultime due ore
history-clear-range-four-hours = Ultime quattro ore
history-clear-range-today = Dalle { $time }
history-clear-range-everything = Tutto

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Cronologia di navigazione e download
history-clear-history-note = { -brand-short-name } dimentica i siti che hai visitato e i file che hai scaricato.
history-clear-cookies = Cookie e dati dei siti web
history-clear-cookies-note = Vieni disconnesso dai siti e i tuoi carrelli si svuotano.
history-clear-cache = File e pagine temporanei memorizzati nella cache
history-clear-cache-note = { -brand-short-name } elimina le copie salvate di pagine e file che aiutano i siti a caricarsi più in fretta.
history-clear-forms = Informazioni salvate nei moduli
history-clear-forms-note = { -brand-short-name } dimentica nomi, indirizzi email e qualsiasi altra cosa tu abbia digitato nei moduli.
history-clear-site-settings = Impostazioni dei siti web
history-clear-site-settings-note = { -brand-short-name } riporta ai valori predefiniti i permessi e le impostazioni che hai cambiato per i siti.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } riporta ai valori predefiniti i permessi e lo zoom che hai cambiato per i siti in questo intervallo di tempo. Le altre impostazioni dei siti restano, a meno che tu non scelga Tutto.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Quale cronologia
history-clear-scope-device = La cronologia di questo dispositivo
history-clear-scope-all = La cronologia di tutti i dispositivi
history-clear-scope-note = Parte della cronologia può restare sugli altri tuoi dispositivi.
history-clear-everything-warning = { -brand-short-name } cancella tutto ciò che hai selezionato, e questa operazione non può essere annullata.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Avvisi
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Questo dispositivo non sta sincronizzando con l’altro tuo dispositivo
notices-pairing-refused = Il codice dell’altro tuo dispositivo non ha funzionato.
notices-pairing-stopped = { -brand-short-name } ha smesso di cercare il codice dell’altro tuo dispositivo.
notices-pairing-enter-code = Inserisci di nuovo il codice
notices-pairing-dismiss = Non adesso
notices-search-title = Il tuo motore di ricerca è cambiato
notices-search-engine-removed = { $oldEngine } non è più disponibile in { -brand-short-name }. Ora le tue ricerche usano { $newEngine }.
notices-search-settings-reset = { -brand-short-name } non è riuscito a leggere le tue impostazioni di ricerca. Ora le tue ricerche usano { $newEngine }.
notices-search-settings = Impostazioni di ricerca
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Chiudi l’altra copia di { -brand-short-name } per completare l’aggiornamento.
notices-update-other-copy-restart = Aggiorna e riavvia comunque
notices-update-other-copy-dismiss = Non adesso
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Aggiungi alla barra degli strumenti

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Cronologia
sidebar-markup-notes = Note di Markup
sidebar-close = Chiudi barra laterale
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Ridimensiona barra laterale

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Annulla
# The button that closes the message.
undo-dismiss = Chiudi
