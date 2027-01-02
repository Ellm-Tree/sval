# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nuova scheda
panel-new-group-button = Nuovo gruppo
panel-favorites-button = Preferiti
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Gestisci Preferiti…
panel-feedback-button = Invia feedback
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Ridimensiona pannello
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Schede in { $name }
panel-tree-label-no-workspace = Schede

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace senza nome
panel-untitled-group = Gruppo senza nome
# The name of a tab that shows a blank page.
panel-new-tab-name = Nuova scheda

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Ancora nessun Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Isolato
panel-switcher-label = Workspace corrente: { $name }
panel-switcher-label-agent = Workspace corrente: { $name }, controllato da { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Isolato: i siti qui non possono vedere gli accessi degli altri Workspace
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace di un agente
panel-workspace-elsewhere = Un’altra finestra sta mostrando questo Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } scheda
       *[other] { $count } schede
    }
panel-workspaces-agents-caption = Workspace degli agenti
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspace dei dispositivi
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = proprio ora
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Nuovo Workspace…
panel-workspace-open-in-new-window = Apri in nuova finestra
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } o { $click }
panel-workspace-stop-agent = Ferma agente
panel-workspace-resume-agent = Riprendi agente
panel-workspace-permissions = Permessi…
panel-workspace-agent-permissions = Permessi di { $agent }…
panel-workspace-edit = Modifica…
panel-workspace-isolate = Isola Workspace…
panel-workspace-share = Non isolare più il Workspace…
panel-workspace-delete = Elimina Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = Nuovo Workspace…
panel-strip-show = Mostra la striscia
panel-strip-hide = Nascondi la striscia
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspace
    }
panel-strip-names-all = Mostra il nome di ogni Workspace
panel-strip-names-none = Nascondi i nomi dei Workspace
# A submenu that holds the two entries below.
panel-strip-names-show = Mostra i nomi dei Workspace
panel-strip-names-show-all = Su ogni Workspace
panel-strip-names-show-current = Sul Workspace corrente

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Aggiorna
panel-row-show-hidden = Mostra elementi nascosti
panel-row-open-feed-site = Apri sito web
panel-row-back-to-item = Vai alla pagina originale
panel-row-open-in-new-tab = Apri in nuova scheda
panel-row-mark-unread = Segna come non letto
panel-row-add-tab = Nuova scheda
panel-row-add-group = Nuovo gruppo
panel-row-rename = Rinomina
# Removes the name the user gave a tab.
panel-row-clear-label = Rimuovi nome
panel-row-edit = Modifica…
panel-row-duplicate = Duplica
panel-row-copy-markdown-link = Copia link Markdown
panel-row-copy-clean-address = Copia indirizzo pulito
panel-row-pin = Appunta
panel-row-pin-here = Appunta a questo Workspace
panel-row-favorite-add = Aggiungi ai Preferiti
panel-row-favorite-remove = Rimuovi dai Preferiti
panel-row-move-group-to-favorites = Sposta gruppo nei Preferiti
panel-row-move-before = Sposta su
panel-row-move-after = Sposta giù
# A submenu that lists groups.
panel-row-move-to-group = Sposta nel gruppo
# In the Move to Group submenu: out of every group.
panel-row-no-group = Nessun gruppo
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Nuovo gruppo…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = in { $name }
panel-row-group-selection = Nuovo gruppo con la selezione
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Sposta nel Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Sposta in un Peek
panel-row-create-split = Crea Split…
# A submenu that lists splits.
panel-row-add-to-split = Aggiungi allo Split
panel-row-add-tab-to-split = Aggiungi scheda allo Split…
# Takes a split apart into tabs.
panel-row-separate = Separa
panel-row-move-pane-left = Sposta riquadro a sinistra
panel-row-move-pane-right = Sposta riquadro a destra
panel-row-rename-split = Rinomina Split…
panel-row-unload = Sospendi
panel-row-keep-loaded = Mantieni attiva
panel-row-never-archive = Non archiviare mai
panel-row-isolate-tab = Isola scheda…
panel-row-share-tab = Non isolare più la scheda…
panel-row-archive-tab = Archivia scheda
panel-row-archive-split = Archivia Split
panel-row-archive-tabs = Archivia schede
panel-row-close = Chiudi
# Closes every page of a split.
panel-row-close-all = Chiudi tutte
# Closes both pages of a split of two.
panel-row-close-both = Chiudi entrambe
panel-row-reopen-tab = Riapri l’ultima scheda chiusa
panel-row-delete-group = Elimina gruppo…
panel-row-delete-workspace = Elimina Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplica scheda
panel-tab-menu-rename = Rinomina scheda…
panel-tab-menu-clear-label = Rimuovi nome della scheda
panel-tab-menu-pin = Appunta scheda
panel-tab-menu-move-pin-to-favorites = Sposta pin nei Preferiti
panel-tab-menu-unpin = Rilascia
panel-tab-menu-pin-here = Appunta scheda a questo Workspace
panel-tab-menu-move-before = Sposta scheda su
panel-tab-menu-move-after = Sposta scheda giù
panel-tab-menu-unload = Sospendi scheda
panel-tab-menu-keep-loaded = Mantieni attiva la scheda

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Aggiorna
panel-row-back-to-item-tooltip = Vai alla pagina originale
panel-row-new-tab-tooltip = Nuova scheda
panel-row-close-tab-tooltip = Chiudi scheda ({ $shortcut })
panel-row-isolated-tooltip = Isolata: i siti in questa scheda non possono vedere gli altri tuoi accessi
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Impossibile aprire su questo dispositivo
panel-row-described-not-loaded = non caricata
panel-row-described-isolated = isolata
panel-row-described-unread = non letto
panel-row-described-you-control = controlli tu questo Workspace
panel-row-described-agent-controls = controllato da { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = gruppo
panel-row-described-unread-count = { $count } non letti
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } scheda
       *[other] { $count } schede
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = mostra solo la scheda selezionata
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Scegli una pagina
panel-split-pane-choose-tooltip = Nuovo riquadro: scegli una pagina

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Disconnesso
panel-feed-offline = Impossibile connettersi
panel-feed-service-error = Errore del servizio
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = disconnesso
panel-feed-offline-described = impossibile connettersi
panel-feed-service-error-described = errore del servizio
panel-feed-sign-in = Accedi
panel-feed-try-again = Riprova
panel-feed-updated = Aggiornato { $ago }.
panel-feed-updated-just-now = Aggiornato meno di un minuto fa.
panel-feed-site-sign-in = Accedi a questo sito web per aprirne gli elementi.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Nessun post
# Any other feed with no items.
panel-feed-empty = Tutto a posto

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Nuovo gruppo
panel-drop-create-split = Crea Split
panel-drop-join-split = Aggiungi allo Split
panel-drop-merge-splits = Unisci Split
# The split under the pointer is full.
panel-drop-split-full = Massimo { $count } pagine
panel-drag-tab-count =
    { $count ->
        [one] { $count } scheda
       *[other] { $count } schede
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Metti in pausa
panel-media-play = Riproduci
panel-media-mute = Disattiva audio
panel-media-unmute = Attiva audio
panel-media-pause-named = Metti in pausa { $name }
panel-media-play-named = Riproduci { $name }
panel-media-mute-named = Disattiva audio di { $name }
panel-media-unmute-named = Attiva audio di { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = e altre { $count }
# The card's name.
panel-media-card-label = In riproduzione
panel-media-go-to-tab = Vai alla scheda
panel-media-go-to-tab-named = Vai alla scheda: { $name }, { $place }
panel-media-in-workspace = In { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Posizione
panel-media-position-value = { $position } di { $length }
panel-media-picture-in-picture = Guarda in Picture-in-Picture
panel-media-toggle-pause = Pausa
panel-media-toggle-play = Riproduci
panel-media-previous = Traccia precedente
panel-media-next = Traccia successiva
panel-media-stop = Interrompi

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pin
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Trascina qui per appuntare
panel-pins-untitled = Pin senza nome
# The name a new pin folder starts with.
panel-pins-untitled-folder = Cartella di pin senza nome
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } altro pin
       *[other] Altri { $count } pin
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Torna a { $name }
panel-pins-back-to-saved-page = Torna alla pagina salvata
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = isolato
panel-pins-described-isolated = { $description }, isolato
panel-pins-new-folder = Nuova cartella di pin…
panel-pins-menu-reset = Torna alla pagina salvata
panel-pins-menu-save-current = Salva la pagina corrente come questo pin
panel-pins-menu-rename = Rinomina…
panel-pins-menu-edit-address = Modifica indirizzo…
panel-pins-menu-duplicate = Duplica
panel-pins-menu-copy-markdown-link = Copia link Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Mostra il pin in
panel-pins-show-folder-in = Mostra la cartella in
panel-pins-show-in-all = Seleziona tutto
panel-pins-show-in-none = Deseleziona tutto
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Sposta nella cartella di pin
panel-pins-menu-unload = Sospendi
panel-pins-menu-keep-loaded = Mantieni attiva
panel-pins-menu-close-page = Chiudi pagina (mantieni pin)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Sposta il contenuto nella riga
panel-pins-menu-unpin = Rilascia
panel-pins-menu-move-to-favorites = Sposta nei Preferiti
panel-pins-menu-delete = Elimina
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Crea cartella di pin
panel-pins-create-folder-name = Nome
panel-pins-create-folder-confirm = Crea
# The three below are shown with an Undo button.
panel-pins-deleted = Pin “{ $name }” eliminato
panel-pins-moved-to-favorites = “{ $name }” spostato nei Preferiti
panel-pins-unpinned = Pin “{ $name }” rilasciato

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Schede recenti in { $workspace }
panel-tab-switcher-heading-no-workspace = Schede recenti
panel-tab-switcher-next = Successiva
panel-tab-switcher-previous = Precedente
panel-tab-switcher-browse = Sfoglia
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Rilascia { $key } per passare
panel-tab-switcher-switch = Passa
panel-tab-switcher-cancel = Annulla
panel-tab-switcher-close-tab = Chiudi scheda
panel-tab-switcher-close-both = Chiudi entrambe
panel-tab-switcher-close-all = Chiudi tutte
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } scheda chiusa
       *[other] { $count } schede chiuse
    }
panel-undo-closed-isolated-tab = Scheda isolata chiusa
panel-undo-closed-typed-page = Chiusa una pagina in cui avevi digitato
panel-undo-closed-split = Split chiuso
panel-undo-deleted-group = Gruppo “{ $name }” eliminato
panel-undo-moved-group-to-favorites = Gruppo “{ $name }” spostato nei Preferiti
panel-undo-pinned-group = Gruppo “{ $name }” appuntato
panel-undo-deleted-workspace = Workspace “{ $name }” eliminato

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Rinomina Workspace
panel-rename-title-group = Rinomina gruppo
panel-rename-tab-title = Rinomina scheda
panel-rename-tab-body = Una scheda senza nome mostra il titolo della sua pagina.
panel-rename-split-title = Rinomina Split
panel-rename-split-body = Uno Split senza nome mostra i titoli delle sue pagine.
# The label of a name's text field.
panel-name-field = Nome
panel-rename-confirm = Rinomina

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Nuovo Workspace
panel-new-group-title = Nuovo gruppo
panel-new-feed-title = Nuovo Satellite Feed
panel-edit-title-workspace = Modifica Workspace
panel-edit-title-group = Modifica gruppo
panel-edit-title-tab = Modifica scheda
panel-edit-feed-title = Modifica Satellite Feed
panel-container-create = Crea
panel-container-save = Salva
panel-container-cancel = Annulla
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Isola questo Workspace
panel-form-isolate-note = I siti in questo Workspace hanno accessi propri e non possono vedere i tuoi accessi negli altri Workspace.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Archivia le schede inattive
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Aggiungi…
panel-form-name-empty = Il nome non può essere vuoto.
panel-edit-agent-color-locked = I Workspace degli agenti mantengono il proprio colore.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Usa il valore predefinito ({ $choice })
panel-form-colors-overridden = L’estensione { $extension } sta sostituendo questi colori. La trasparenza viene comunque applicata.
panel-form-color-overridden = L’estensione { $extension } sta sostituendo questo colore.
panel-form-look-not-saved = Impossibile salvare il colore o l’emoji.
panel-form-not-saved = Impossibile salvare le modifiche.
panel-delete-workspace-confirm = Elimina Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Colore
panel-color-default = Predefinito di { -brand-short-name }
panel-color-custom = Colore personalizzato
panel-color-white = Bianco
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, scuro
panel-color-preset-light = { $color }, chiaro
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Tonalità e intensità
panel-color-wheel-value = tonalità { $hue }°, intensità { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Angolo della sfumatura
panel-color-gradient = Sfumatura
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Inizio
panel-color-end = Fine
panel-color-start-label = Colore iniziale
panel-color-end-label = Colore finale
panel-color-add-end = Aggiungi colore finale
panel-color-remove-end = Rimuovi colore finale
# A slider that makes the color lighter or darker.
panel-color-shade = Luminosità
# The Shade slider's value.
panel-color-shade-dark = Scuro { $percent }%
panel-color-shade-light = Chiaro { $percent }%
panel-color-transparency = Trasparenza
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Parti dal tuo tema di Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Cambia in Impostazioni

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } non è ancora pronto. La cartella non è cambiata.
panel-folder-key-not-saved = { -brand-short-name } non è riuscito a salvare una chiave di sincronizzazione su questo dispositivo. La cartella di sincronizzazione non è cambiata.
panel-folder-key-found = { -brand-short-name } ha trovato la tua chiave di sincronizzazione di un’installazione precedente. I tuoi Workspace si stanno di nuovo sincronizzando.
panel-folder-not-found = { -brand-short-name } non trova la cartella. Se la cartella si trova su un’unità, collega l’unità.
panel-folder-not-reached = { -brand-short-name } non riesce a raggiungere la cartella. { -brand-short-name } sincronizzerà quando la cartella sarà raggiungibile.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Ricominciare con una nuova chiave di sincronizzazione?
panel-start-over-body = { -brand-short-name } crea una nuova chiave di sincronizzazione per questo dispositivo. Gli altri dispositivi smettono di sincronizzare finché non aggiungi di nuovo ciascuno di essi. Se questo dispositivo ha ancora la vecchia chiave di sincronizzazione, { -brand-short-name } elimina dalla cartella di sincronizzazione i file della vecchia chiave.
panel-start-over-confirm = Ricomincia
panel-restore-not-a-key = Il testo non è una chiave di backup. Controlla la chiave di backup.
panel-restore-no-folder = Scegli prima la cartella di sincronizzazione.
panel-restore-unreachable = { -brand-short-name } non riesce a raggiungere la cartella di sincronizzazione. Riprova quando la cartella di sincronizzazione sarà raggiungibile.
panel-restore-mismatch = La chiave di backup non corrisponde ai Workspace nella cartella di sincronizzazione.
panel-restore-done = I tuoi Workspace sono stati ripristinati e si stanno sincronizzando.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Un agente
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Eliminare il Workspace “{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Verrà chiusa anche la scheda che si trova nel Workspace.
       *[other] Verranno chiuse anche le { $count } schede che si trovano nel Workspace.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Verrà chiuso anche il gruppo che si trova nel Workspace.
       *[other] Verranno chiusi anche i { $count } gruppi che si trovano nel Workspace.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Isolare il Workspace “{ $name }”?
panel-isolate-workspace-body = I siti nel Workspace non vedranno i tuoi accessi negli altri Workspace. Tutte le schede del Workspace vengono ricaricate, e dovrai effettuare di nuovo l’accesso ai siti che usi qui.
panel-isolate-workspace-confirm = Isola Workspace
panel-share-workspace-title = Non isolare più il Workspace “{ $name }”?
panel-share-workspace-body = Le schede del Workspace condivideranno gli accessi con gli altri tuoi Workspace. Tutte le schede del Workspace vengono ricaricate, e gli accessi e i dati dei siti conservati solo qui vengono eliminati.
panel-share-workspace-confirm = Non isolare più
panel-isolate-tab-title = Isolare questa scheda?
panel-isolate-tab-body = Una scheda isolata tiene i propri accessi separati dal Workspace.
panel-isolate-tab-confirm = Isola
# The name of the three choices below.
panel-isolate-tab-sign-ins = Accessi su { $site }
panel-isolate-tab-sign-ins-move = Sposta nella scheda gli accessi a { $site }
panel-isolate-tab-sign-ins-copy = Copia nella scheda gli accessi a { $site }
panel-isolate-tab-sign-ins-signed-out = Inizia senza accesso a { $site }
panel-share-tab-title = Non isolare più questa scheda?
panel-share-tab-body = La scheda viene ricaricata con gli accessi del tuo Workspace, e { -brand-short-name } elimina gli accessi e i dati dei siti propri della scheda.
panel-share-tab-confirm = Non isolare più

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Spostare questa scheda in “{ $name }”?
       *[other] Spostare { $count } schede in “{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Sposta
       *[other] Sposta schede
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] “{ $name }” è un Workspace isolato, in cui i siti non possono vedere gli accessi degli altri tuoi Workspace. La scheda viene ricaricata in “{ $name }”, e potresti dover effettuare di nuovo l’accesso.
       *[other] “{ $name }” è un Workspace isolato, in cui i siti non possono vedere gli accessi degli altri tuoi Workspace. Le schede vengono ricaricate in “{ $name }”, e potresti dover effettuare di nuovo l’accesso.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Questa scheda lascia un Workspace isolato e viene ricaricata in “{ $name }” con i tuoi accessi. Potresti dover effettuare di nuovo l’accesso.
       *[other] Le { $count } schede lasciano un Workspace isolato e vengono ricaricate in “{ $name }” con i tuoi accessi. Potresti dover effettuare di nuovo l’accesso.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Questa scheda viene ricaricata in “{ $name }”, che ha accessi separati. Potresti dover effettuare di nuovo l’accesso.
       *[other] Le { $count } schede vengono ricaricate in “{ $name }”, che ha accessi separati. Potresti dover effettuare di nuovo l’accesso.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Passare questa scheda a { $agent }?
       *[other] Passare { $count } schede a { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } può leggere la scheda e agire al suo interno.
       *[other] { $agent } può leggere le schede e agire al loro interno.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] La scheda mantiene i tuoi accessi, quindi { $agent } può usarli.
       *[other] Le schede mantengono i tuoi accessi, quindi { $agent } può usarli.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] La scheda viene ricaricata in un Workspace con accessi separati, quindi { $agent } non può usare i tuoi.
       *[other] Le schede vengono ricaricate in un Workspace con accessi separati, quindi { $agent } non può usare i tuoi.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] La scheda viene ricaricata con i tuoi accessi, quindi { $agent } può usarli.
       *[other] Le schede vengono ricaricate con i tuoi accessi, quindi { $agent } può usarli.
    }
panel-hand-over-confirm = Passa
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Includi le pagine che hai visitato prima in questa scheda
       *[other] Includi le pagine che hai visitato prima in queste schede
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Consenti a { $agent } di leggere e aggiungere note di Markup sul sito di questa pagina
       *[other] Consenti a { $agent } di leggere e aggiungere note di Markup sui siti di queste pagine
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Eliminare “{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Mantieni o chiudi la scheda al suo interno.
       *[other] Mantieni o chiudi le { $count } schede al suo interno.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Mantieni scheda
       *[other] Mantieni schede
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Chiudi scheda
       *[other] Chiudi schede
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Mantieni o elimina il gruppo al suo interno.
       *[other] Mantieni o elimina i { $count } gruppi al suo interno.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Mantieni gruppo
       *[other] Mantieni gruppi
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Elimina gruppo
       *[other] Elimina gruppi
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Mantieni o elimina ciò che contiene: { $tabs } scheda e { $groups } gruppo.
               *[other] Mantieni o elimina ciò che contiene: { $tabs } scheda e { $groups } gruppi.
            }
       *[other]
            { $groups ->
                [one] Mantieni o elimina ciò che contiene: { $tabs } schede e { $groups } gruppo.
               *[other] Mantieni o elimina ciò che contiene: { $tabs } schede e { $groups } gruppi.
            }
    }
panel-delete-group-keep-all = Mantieni tutto
panel-delete-group-delete-all = Elimina tutto

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Questo dispositivo sta sincronizzando con gli altri tuoi dispositivi.
panel-pairing-failed =
    { $verb ->
        [Setup] Configurazione non riuscita: { $reason }
        [Restore] Ripristino non riuscito: { $reason }
       *[Join] Collegamento non riuscito: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } non riesce a raggiungere la tua cartella di sincronizzazione.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } ha bisogno dell’accesso al Portachiavi.
        [win] { -brand-short-name } ha bisogno dell’accesso a Gestione credenziali di Windows.
       *[other] { -brand-short-name } ha bisogno del tuo portachiavi.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } non riesce a sbloccare la chiave di sincronizzazione salvata su questo dispositivo.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = scegli prima una cartella di sincronizzazione.
panel-pairing-reason-own-unreadable = { -brand-short-name } non riesce a leggere i Workspace su questo dispositivo.
panel-pairing-try-again = Riprova
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Consenti accesso
panel-pairing-send-report = Invia segnalazione…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = I file nella cartella di sincronizzazione sono troppo grandi per essere sincronizzati.
panel-synced-never = Non ancora sincronizzato
panel-synced-now = Sincronizzato proprio ora
panel-synced-minutes =
    { $count ->
        [one] Sincronizzato { $count } minuto fa
       *[other] Sincronizzato { $count } minuti fa
    }
panel-synced-hours =
    { $count ->
        [one] Sincronizzato { $count } ora fa
       *[other] Sincronizzato { $count } ore fa
    }
panel-synced-days =
    { $count ->
        [one] Sincronizzato { $count } giorno fa
       *[other] Sincronizzato { $count } giorni fa
    }
panel-last-synced-now = Ultima sincronizzazione proprio ora
panel-last-synced-minutes =
    { $count ->
        [one] Ultima sincronizzazione { $count } minuto fa
       *[other] Ultima sincronizzazione { $count } minuti fa
    }
panel-last-synced-hours =
    { $count ->
        [one] Ultima sincronizzazione { $count } ora fa
       *[other] Ultima sincronizzazione { $count } ore fa
    }
panel-last-synced-days =
    { $count ->
        [one] Ultima sincronizzazione { $count } giorno fa
       *[other] Ultima sincronizzazione { $count } giorni fa
    }
panel-sync-syncing = Sincronizzazione in corso…
panel-sync-private-window = Le schede nelle finestre anonime non vengono salvate né sincronizzate.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Le schede nelle finestre automatizzate non vengono salvate né sincronizzate.
# The footer has room for a few words.
panel-sync-footer-stopped = Sincronizzazione interrotta
panel-sync-footer-unreachable = Cartella non raggiungibile
panel-sync-footer-check-devices = Controlla i dispositivi
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Chiudi
panel-sync-off-title = La sincronizzazione è disattivata
panel-sync-stopped-title = Sincronizzazione interrotta
panel-sync-joining-title = In attesa della chiave di sincronizzazione
panel-sync-folder-missing-title = Impossibile trovare { $name }
panel-sync-folder-missing-title-unnamed = Impossibile trovare la cartella di sincronizzazione
panel-sync-folder-gone-title = I file di { -brand-short-name } mancano da { $name }
panel-sync-folder-gone-title-unnamed = I file di { -brand-short-name } mancano dalla cartella di sincronizzazione
panel-sync-folder-denied-title = Impossibile accedere alla cartella di sincronizzazione
panel-sync-folder-sign-in-title = Impossibile effettuare l’accesso alla cartella di sincronizzazione
panel-sync-unpaired-title = Un altro dispositivo sta usando { $name }
panel-sync-unpaired-title-unnamed = Un altro dispositivo sta usando la cartella di sincronizzazione
panel-sync-newer-title = Impossibile sincronizzare con un altro dispositivo
panel-sync-newer-own-title = Impossibile sincronizzare questo dispositivo
panel-sync-clock-ahead-title = L’orologio di { $device } è avanti
panel-sync-clocks-title = Controlla gli orologi dei tuoi dispositivi
panel-sync-key-unreadable-title = La sincronizzazione ha bisogno di un accesso
panel-sync-offline-title = Impossibile raggiungere { $name }
panel-sync-offline-title-unnamed = Impossibile raggiungere la cartella di sincronizzazione
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Il programma di sincronizzazione di { -brand-short-name } non risponde

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Non puoi cambiare le impostazioni di sincronizzazione finché tutte le finestre aperte sono anonime
panel-sync-not-ready-title = Le impostazioni di sincronizzazione compaiono quando { -brand-short-name } ha aperto una finestra
# Shown while a sync folder the user chose is set up.
panel-sync-working = Configurazione della sincronizzazione con { $name }…
panel-sync-no-folder-detail = I tuoi Workspace sono solo su questo dispositivo. Per sincronizzare, scegli una cartella raggiungibile da ogni dispositivo.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = I tuoi Workspace restano su questo dispositivo. { -brand-short-name } sincronizzerà di nuovo quando { $name } sarà raggiungibile.
# This device has never synced with the folder.
panel-sync-offline-never-detail = I tuoi Workspace restano su questo dispositivo. { -brand-short-name } sincronizzerà quando { $name } sarà raggiungibile.
panel-sync-helper-detail = I tuoi Workspace restano su questo dispositivo mentre { -brand-short-name } continua a provare.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Collega l’unità che contiene { $name }, oppure seleziona Cambia… per scegliere { $name } nella nuova posizione.
panel-sync-folder-gone-detail = Se hai spostato { $name }, scegli la cartella nella nuova posizione. Altrimenti, configura di nuovo { $name }.
panel-sync-folder-denied-page-title = { -brand-short-name } non riesce ad aprire { $name }
panel-sync-folder-denied-detail = { -brand-short-name } ha bisogno del permesso di leggere e scrivere in { $name }.
panel-sync-sign-in-cloud-title = Accedi di nuovo a { $service }
panel-sync-sign-in-cloud-detail = { $service } ha smesso di accettare l’accesso di { -brand-short-name }. Questo dispositivo non può sincronizzare finché non accedi di nuovo a { $service }.
panel-sync-sign-in-server-title = Il server { $server } non ha accettato l’accesso
panel-sync-sign-in-server-detail = Controlla il nome utente e la password per il server { $server }.
panel-sync-too-large-detail = I file in { $name } sono troppo grandi per essere sincronizzati. Scegli un’altra cartella.
panel-sync-key-gone-title = La sincronizzazione è disattivata su questo dispositivo
panel-sync-key-gone-detail = Questo dispositivo non ha una chiave di sincronizzazione per i Workspace in { $name }. I tuoi Workspace sono al sicuro su questo dispositivo.
panel-sync-key-sealed-title = { -brand-short-name } non riesce a sbloccare la chiave di sincronizzazione salvata su questo dispositivo
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] L’elemento del Portachiavi che apre ciò che { -brand-short-name } ha salvato su questo dispositivo manca o appartiene a un’altra copia di { -brand-short-name }, quindi la sincronizzazione è disattivata su questo dispositivo.
        [win] L’elemento di Gestione credenziali di Windows che apre ciò che { -brand-short-name } ha salvato su questo dispositivo manca o appartiene a un’altra copia di { -brand-short-name }, quindi la sincronizzazione è disattivata su questo dispositivo.
       *[other] L’elemento del portachiavi che apre ciò che { -brand-short-name } ha salvato su questo dispositivo manca o appartiene a un’altra copia di { -brand-short-name }, quindi la sincronizzazione è disattivata su questo dispositivo.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] La sincronizzazione ha bisogno dell’accesso al Portachiavi
        [win] La sincronizzazione ha bisogno dell’accesso a Gestione credenziali
       *[other] La sincronizzazione ha bisogno del portachiavi
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Scegli Consenti sempre quando macOS lo chiede.
        [win] Riprova, oppure riavvia questo dispositivo.
       *[other] Sblocca il portachiavi quando ti viene chiesto.
    }
panel-sync-joining-detail = Questo dispositivo ha bisogno della chiave di sincronizzazione per { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = L’altro dispositivo ha una chiave di sincronizzazione diversa. Sull’altro dispositivo, vai in Impostazioni › Sincronizzazione e dispositivi › Aggiungi un dispositivo. Poi inserisci il codice su questo dispositivo.
panel-sync-newer-device-detail = { $device } usa una versione più recente di { -brand-short-name }, quindi questo dispositivo non può sincronizzare con { $device }. Aggiorna { -brand-short-name } su questo dispositivo.
panel-sync-newer-devices-detail = { $devices } usano una versione più recente di { -brand-short-name }, quindi questo dispositivo non può sincronizzare con la versione più recente. Aggiorna { -brand-short-name } su questo dispositivo.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Un altro dispositivo usa una versione più recente di { -brand-short-name }, quindi questo dispositivo non può sincronizzare con la versione più recente. Aggiorna { -brand-short-name } su questo dispositivo.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = I Workspace su questo dispositivo sono stati salvati da una versione più recente di { -brand-short-name }. Aggiorna { -brand-short-name } su questo dispositivo per continuare a sincronizzare.
panel-sync-clock-ahead-detail = Su { $device }, imposta l’ora corretta.
panel-sync-clocks-detail = Su ciascuno dei tuoi dispositivi, controlla che l’orologio mostri l’ora corretta.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Mostra dettagli
panel-sync-now = Sincronizza adesso
panel-sync-try-again = Riprova
panel-sync-enter-code = Inserisci codice…
panel-sync-restore = Ripristina da un backup…
panel-sync-choose-folder = Scegli cartella…
panel-sync-choose-another = Scegli un’altra cartella…
panel-sync-set-up-again = Configura di nuovo la cartella
panel-sync-sign-in-cloud-action = Accedi a { $service }…
panel-sync-edit-connection = Modifica connessione…
panel-sync-start-over = Ricomincia con una nuova chiave di sincronizzazione…
panel-sync-dismiss = Chiudi
panel-sync-check-updates = Controlla aggiornamenti…
panel-sync-stop-label = Interrompi sincronizzazione
panel-sync-stop-title = Interrompere la sincronizzazione con { $name }?
panel-sync-stop-body = I tuoi Workspace restano su questo dispositivo. Questo dispositivo smette di sincronizzare finché non scegli di nuovo una cartella di sincronizzazione.
panel-sync-stop-body-server = I tuoi Workspace restano su questo dispositivo. Questo dispositivo smette di sincronizzare finché non scegli di nuovo una cartella di sincronizzazione. { -brand-short-name } dimentica anche l’accesso al server { $server }.
panel-sync-stop-body-cloud = I tuoi Workspace restano su questo dispositivo. Questo dispositivo smette di sincronizzare finché non scegli di nuovo una cartella di sincronizzazione. { -brand-short-name } dimentica anche l’accesso a { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Il disco è pieno.
panel-local-cause-denied = { -brand-short-name } non ha il permesso di salvare nel proprio profilo.
panel-local-cause-disk = C’è un problema con il disco.
