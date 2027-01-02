# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Impostazioni
# The name of the list of categories, said by a screen reader.
settings-page-nav = Impostazioni
# The search field's name and the words in it while it is empty.
settings-page-search = Trova in Impostazioni
# The name of the button that opens the user's Sval Card.
settings-page-card = La tua Card di { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Nessuna impostazione corrisponde
settings-page-no-results-body = Controlla l’ortografia, oppure prova con un’altra parola.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Avanzate

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Annulla
# Adds the item typed into a row that adds to a list.
settings-ui-add = Aggiungi
# Beside a line that says what just changed.
settings-ui-undo = Annulla
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } di { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Torna a { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Generale
settings-pane-appearance = Aspetto
settings-pane-tabs = Schede
settings-pane-links = Link
settings-pane-search = Ricerca e Launcher
settings-pane-downloads = Download
settings-pane-privacy = Privacy e protezione
settings-pane-browsing-data = Cronologia e dati
settings-pane-passwords = Password
settings-pane-sites = Siti
settings-pane-extensions = Estensioni
settings-pane-agents = Agenti
settings-pane-devices = Sincronizzazione e dispositivi
settings-pane-keyboard = Scorciatoie da tastiera
settings-pane-about = Informazioni su { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Cronologia

## Headings over a group of a category's sections

settings-heading-accessibility = Accessibilità
settings-heading-blocking = Blocco e tracciamento
settings-heading-connections = Connessioni
settings-heading-warnings = Avvisi

## General: Default browser

settings-default-is = { -brand-short-name } è il tuo browser predefinito.
settings-default-is-not = { -brand-short-name } non è il tuo browser predefinito.
settings-default-keywords = browser predefinito controllo default browser
settings-default-check-label = Controlla all’avvio di { -brand-short-name }
settings-default-check-description = Se un altro browser è diventato quello predefinito, { -brand-short-name } chiede se tornare a { -brand-short-name }.

## General: New tabs

settings-new-tabs-label = Nuove schede
settings-new-tabs-description = Anche un Workspace senza schede parte con una nuova scheda.
settings-new-tabs-keywords = pagina iniziale home page homepage nuova scheda nuova finestra pagina vuota indirizzo new tab
settings-new-tabs-open-with = Le nuove schede si aprono con
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } Home
settings-new-tabs-blank = Una pagina vuota
settings-new-tabs-custom = Una pagina scelta da te
settings-new-tabs-address = Indirizzo della pagina
settings-new-tabs-favorites = Mostra i pin in { -brand-short-name } Home

## General: Confirmations

settings-confirmations-label = Conferme
settings-confirmations-keywords = chiudi uscire esci avvisa conferma chiedi schede quit
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Chiedi prima di chiudere con { $key }
settings-confirmations-many-tabs = Chiedi prima di aprire molte schede insieme

## General: Sval's language, Website language and Spelling

settings-language-label = Lingua di { -brand-short-name }
settings-language-description = La lingua dei menu, dei messaggi e delle notifiche di { -brand-short-name }.
settings-language-preferred = Lingua
settings-language-keywords = lingua lingue traduzione locale language
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } sta scaricando la lingua { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } non è riuscito a scaricare la lingua { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } non è riuscito a caricare le altre lingue.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Riprova
settings-website-language-label = Lingua dei siti web
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = I siti web disponibili in più lingue usano la prima lingua di questo elenco. Per lasciare che i siti web ripieghino sulle altre, attiva Comunica ai siti tutte le tue lingue in Privacy e protezione › Fingerprinting.
settings-website-language-keywords = lingua lingue siti web pagine locale language
settings-website-language-order = Lingue, in ordine
settings-website-language-add = Aggiungi lingua
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Aggiungi una lingua
settings-website-language-add-placeholder = Cerca lingue
settings-website-language-add-none = Nessuna lingua corrispondente.
settings-spelling-label = Ortografia
settings-spelling-keywords = ortografia controllo ortografico correttore dizionario dizionari spell check
settings-spelling-installed = Dizionari installati
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Incluso in { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Rimuovi { $name }
settings-spelling-more = Scarica altri dizionari

## General: Media

settings-media-pip-label = Mostra il pulsante Picture-in-Picture sui video
settings-media-pip-description = Picture-in-Picture riproduce un video in una piccola finestra che resta sopra le altre finestre.
settings-media-pip-switching = Sposta in Picture-in-Picture un video in riproduzione quando cambi scheda
settings-media-drm-label = Riproduci video protetti da copia (DRM)
settings-media-drm-description = I servizi di streaming come Netflix hanno bisogno del DRM per riprodurre i video. Quando attivi il DRM, { -brand-short-name } scarica il software Widevine di Google.
settings-media-keys-label = Controlla la riproduzione con i tasti multimediali
settings-media-keys-description = I tasti di riproduzione, pausa e salto sulla tastiera o sulle cuffie funzionano in { -brand-short-name }, anche mentre sei in un’altra app.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = Scegli chiaro o scuro per { -brand-short-name } e per i siti web che hanno una versione scura.
settings-theme-follow-system = Segui il sistema
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Usa i colori del tema di Omarchy
settings-theme-omarchy-description = Le finestre di { -brand-short-name } partono dallo sfondo del tuo tema di Omarchy e sfumano nel colore di ogni Workspace.
settings-theme-transparency-label = Mostra la trasparenza dei Workspace
settings-theme-transparency-description = Disattiva questa impostazione per rendere opachi finestre, menu e finestre di dialogo di { -brand-short-name } su questo dispositivo, così { -brand-short-name } usa meno il chip grafico.
settings-theme-manage = Gestisci temi

## Appearance: Accessibility

settings-text-size-label = Dimensione del testo
settings-text-size-description = Scegli quanto è grande il testo nelle finestre, nei menu e nelle finestre di dialogo di { -brand-short-name }. I siti web mantengono le stesse dimensioni.
settings-text-size-keywords = più grande ingrandire carattere font accessibilità testo
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Zoom
settings-zoom-description = I siti web si aprono con queste dimensioni.
settings-zoom-default = Ingrandimento predefinito
settings-fonts-label = Caratteri
settings-fonts-description = I siti web usano questo carattere e questa dimensione quando non ne scelgono di propri.
settings-fonts-font = Carattere
settings-fonts-size = Dimensione
settings-fonts-more = Altre impostazioni dei caratteri
settings-colors-label = Colori e link
settings-colors-description = Per un contrasto più stabile, { -brand-short-name } può mostrare ogni sito web con i colori scelti da te.
settings-colors-replace = Sostituisci i colori dei siti web con i tuoi
settings-colors-replace-auto = Solo quando il sistema chiede più contrasto
settings-colors-replace-never = Mai
settings-colors-replace-always = Sempre
settings-colors-choose = Scegli colori…
settings-scrolling-label = Scorrimento
settings-scrolling-keywords = scorrimento fluido scorrimento automatico smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Utilizza lo scorrimento automatico
settings-scrolling-autoscroll-description = Fai clic con il pulsante centrale del mouse su una pagina, poi sposta il puntatore per scorrere.
settings-keyboard-nav-label = Tastiera nelle pagine web
settings-keyboard-nav-keywords = tasto tab focus tasti cursore cursore di testo ricerca durante la digitazione caret
settings-keyboard-nav-caret-label = Spostati nelle pagine con un cursore di testo
settings-keyboard-nav-caret-description = I tasti freccia spostano un cursore nel testo di una pagina, come in un documento.
settings-keyboard-nav-find-typing = Cerca il testo in una pagina non appena inizi a digitare

## Search and Launcher

settings-search-before-label = Prima che tu digiti
settings-search-before-description = Scegli che cosa elenca il Launcher insieme alle tue schede recenti prima che tu digiti.
settings-search-before-keywords = barra degli indirizzi launcher vuoto siti frequenti recenti
settings-search-before-frequent = Siti frequenti
settings-search-before-recent = Ricerche recenti
settings-search-engines-label = Motori di ricerca
settings-search-engines-description = Per cercare con un altro motore, digita nel Launcher la parola chiave del motore, poi la tua ricerca.
settings-search-engines-keywords = motore di ricerca predefinito scorciatoie parole chiave search engine
settings-search-engines-default = Motore di ricerca predefinito

## Downloads

settings-downloads-folder-label = Salvataggio dei download
settings-downloads-folder-description = { -brand-short-name } salva i download in questa cartella.
settings-downloads-always-ask = Chiedi dove salvare ogni file
settings-file-types-label = File e app
settings-file-types-description = Scegli che cosa fa { -brand-short-name } con ogni tipo di file, e con i link che aprono un’altra app, come i link email.
settings-file-types-other = Per ogni altro tipo di file
settings-file-types-other-save = Salva il file
settings-file-types-other-ask = Chiedi se aprire o salvare il file

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Connessioni sicure
settings-https-description = Una connessione sicura impedisce ad altri sulla tua rete di leggere o modificare una pagina. Chiedere prima che un sito venga caricato senza una connessione sicura si chiama Modalità solo HTTPS.
settings-https-ask = Chiedi prima di caricare un sito che non ha una connessione sicura
settings-https-ask-every-window = In ogni finestra
settings-https-ask-private = Solo in finestre anonime
settings-https-ask-never = Mai
settings-https-ask-never-description = { -brand-short-name } usa comunque una connessione sicura per alcuni siti.
settings-https-exceptions = Siti a cui è consentito il caricamento senza una connessione sicura
settings-dangerous-label = Siti e download pericolosi
settings-dangerous-description = { -brand-short-name } confronta siti e download con elenchi di truffe e software dannoso noti.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Se una di queste opzioni è disattivata, hai meno protezione da truffe, siti dannosi e download pericolosi.
settings-dangerous-sites = Blocca i siti pericolosi e ingannevoli
settings-dangerous-downloads = Blocca i download pericolosi
settings-dangerous-uncommon = Avvisa in caso di software indesiderato e scaricato raramente

## History and data: History

settings-history-label = Cronologia
settings-history-description = Scegli che cosa ricorda { -brand-short-name } dopo la chiusura.
settings-history-remember = Ricorda la cronologia
settings-history-custom = Ricorda solo ciò che scegli
settings-history-never = Non ricordare mai la cronologia
settings-history-never-description = { -brand-short-name } smette di salvare le pagine che visiti, i tuoi download e ciò che digiti nelle caselle di ricerca e nei moduli. La cronologia già salvata resta finché non la cancelli.
settings-history-choices-label = Che cosa ricorda { -brand-short-name }
settings-history-choices-description = Scegli se { -brand-short-name } salva la cronologia di navigazione, dei download, delle ricerche e dei moduli.

## Privacy and protection: Advanced

settings-certificates-label = Certificati
settings-certificates-description = Un certificato dimostra che una connessione sicura raggiunge il vero sito web.
settings-certificates-third-party-label = Considera attendibili i certificati radice installati su questo dispositivo
settings-certificates-third-party-description = I software di sicurezza e i luoghi di lavoro installano certificati propri per controllare le connessioni sicure.
settings-proxy-label = Proxy
settings-proxy-description = Un proxy si trova tra { -brand-short-name } e Internet, come quello gestito dal tuo luogo di lavoro.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Installazione degli aggiornamenti
settings-help-label = Aiuto
settings-help-docs = Documentazione di { -brand-short-name }
settings-help-privacy = Informativa sulla privacy
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval su Reddit
settings-help-bluesky = { -brand-short-name } su Bluesky
settings-import-export-label = Importazione ed esportazione
settings-import-export-description = Porta qui schede, Preferiti e cronologia da un altro browser, oppure portali in un altro browser.

## General: Battery and performance

settings-battery-label = Batteria e prestazioni
settings-battery-keywords = risparmio energetico batteria energia alimentazione collegato scollegato prestazioni accelerazione hardware battery saver
settings-battery-saver-label = Attiva Risparmio energetico
settings-battery-saver-description = Risparmio energetico fa durare di più la batteria. Mentre Risparmio energetico è attivo, { -brand-short-name } disegna meno fotogrammi su uno schermo veloce, rallenta le schede in background e sospende un Workspace 30 minuti dopo che lo hai lasciato.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Quando questo dispositivo usa la batteria
settings-battery-saver-always = Sempre
settings-battery-saver-never = Mai
settings-battery-acceleration-label = Utilizza l’accelerazione hardware
settings-battery-acceleration-description = { -brand-short-name } disegna pagine e video con il chip grafico di questo dispositivo. Se le pagine hanno un aspetto strano o i video vanno a scatti, disattiva l’accelerazione hardware e riavvia { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Risparmio energetico è attivo
settings-battery-notice-body = { -brand-short-name } disegna meno fotogrammi su uno schermo veloce, rallenta le schede in background e sospende un Workspace 30 minuti dopo che lo hai lasciato.
settings-battery-notice-settings = Impostazioni di Risparmio energetico
settings-battery-notice-off = Disattiva per ora

## Appearance: Workspace panel

settings-panel-label = Pannello del Workspace
settings-panel-description = Il pannello del Workspace è il posto in cui stanno le tue schede e i tuoi gruppi.
settings-panel-keywords = pannello lato sinistra destra bordo pin righe panel
settings-panel-side-label = Lato della finestra
settings-panel-side-left = Sinistra
settings-panel-side-right = Destra
settings-panel-side-failed = Impossibile spostare il pannello del Workspace.
settings-panel-reveal-label = Mostra il pannello del Workspace nascosto al bordo della finestra
settings-panel-reveal-description = Tieni il puntatore sul bordo della finestra per far ricomparire il pannello del Workspace.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Tenere il puntatore sul bordo è anche il modo per raggiungere la barra degli strumenti con il mouse mentre il pannello del Workspace è nascosto.
settings-panel-pins-rows = Righe di pin da mostrare

## Appearance: Workspace switcher

settings-switcher-label = Selettore dei Workspace
settings-switcher-description = Il selettore si trova in cima al pannello del Workspace e ti porta da un Workspace all’altro.
settings-switcher-keywords = selettore striscia menu nomi scorrimento workspace switcher strip
settings-switcher-show-as = Mostra i tuoi Workspace come
settings-switcher-menu = Menu
settings-switcher-menu-description = Un pulsante che indica il nome del Workspace in cui ti trovi e apre l’elenco dei tuoi Workspace.
settings-switcher-strip = Striscia
settings-switcher-strip-description = Una fila con tutti i tuoi Workspace.
settings-switcher-names-label = Nomi dei Workspace nella striscia
settings-switcher-names-all = Ogni Workspace
settings-switcher-names-current = Solo il Workspace corrente
settings-switcher-names-none = Nessuno
settings-switcher-names-none-description = Punta sull’icona di un Workspace per vederne il nome.
settings-switcher-name-place-label = Dove sta il nome di un Workspace
settings-switcher-name-place-below = Sotto l’icona
settings-switcher-name-place-beside = Accanto all’icona
settings-switcher-wheel-label = Scorrimento sulla striscia con mouse o trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Fa scorrere la striscia
settings-switcher-wheel-switch = Cambia Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Barra degli indirizzi e barra degli strumenti
settings-toolbar-keywords = indirizzo barra degli indirizzi barra degli strumenti zero-g fluttuante schermo intero toolbar
settings-toolbar-place-label = Dove stanno la barra degli indirizzi e la barra degli strumenti
settings-toolbar-place-above = In cima alla finestra
settings-toolbar-place-above-description = La barra degli indirizzi e i pulsanti della barra degli strumenti stanno in una fila lungo la parte alta della finestra.
settings-toolbar-place-panel = Nel pannello del Workspace
settings-toolbar-place-panel-description = La barra degli indirizzi e i pulsanti della barra degli strumenti stanno in cima al pannello del Workspace, e la pagina occupa tutta l’altezza della finestra.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Il pannello del Workspace si nasconde, e la barra degli indirizzi e i controlli del sito fluttuano in una barra di vetro sopra la parte alta della pagina.
settings-toolbar-fullscreen-autohide = Nascondi la barra degli strumenti a schermo intero

## Appearance: Addresses in the address bar

settings-address-display-label = Indirizzi nella barra degli indirizzi
settings-address-display-keywords = indirizzo url dominio percorso completo termini di ricerca
settings-address-display-how-much = Quanta parte dell’indirizzo di una pagina mostrare
settings-address-display-domain = Nome del sito
settings-address-display-path = Sito e percorso
settings-address-display-full = Indirizzo completo
settings-address-display-search-terms = In una pagina di risultati di ricerca, mostra le parole cercate al posto dell’indirizzo

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Pulsanti della barra degli indirizzi
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Scegli i pulsanti che stanno nella barra degli indirizzi su ogni sito. Puoi aggiungere un pulsante anche dal menu Impostazioni del sito.
settings-address-pins-keywords = aggiungi appunta barra degli strumenti pulsanti javascript snip rimuovi markup colorshift indirizzo pulito pin
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Attiva o disattiva JavaScript per il sito in cui ti trovi, poi ricarica la scheda.
settings-address-pin-remove = Rimuovi da questo sito
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Rimuove una parte di un sito a ogni visita, con una regola in I miei filtri.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Rimuove una parte della pagina aperta fino al ricaricamento.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Aggiungi alla pagina attività, commenti ed evidenziazioni e condividili.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Cambia l’aspetto che ha per te il sito in cui ti trovi.
settings-address-pin-clean-address = Copia indirizzo pulito
settings-address-pin-clean-address-description = Copia l’indirizzo della pagina senza i codici di tracciamento che i siti aggiungono ai link.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = L’impostazione Riduci trasparenza di macOS è attiva.
settings-transparency-system-windows = L’impostazione Effetti di trasparenza di Windows è disattivata.
settings-transparency-system-linux = L’impostazione di contrasto elevato del tuo desktop è attiva.
settings-transparency-unsupported-windows = La trasparenza richiede Windows 11 versione 22H2 o successiva.
settings-transparency-unsupported-linux = La trasparenza non funziona sul tuo desktop Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = La trasparenza è disattivata su questo dispositivo.

## Tabs: Idle tabs

settings-archive-label = Schede inattive
# "Archived Tabs" is a part of the History window.
settings-archive-description = Le schede che non hai usato su nessun dispositivo lasciano il loro Workspace. Troverai le schede nella Cronologia, sotto Schede archiviate.
settings-archive-keywords = archivia archiviazione schede inattive chiusura automatica non usate gruppi split mai archive
settings-archive-tabs = Archivia le schede inattive nei Workspace
# A menu of the four times below follows this label.
settings-archive-tabs-after = Una scheda è inattiva dopo
settings-archive-tabs-after-12h = 12 ore
settings-archive-tabs-after-24h = 24 ore
settings-archive-tabs-after-7d = 7 giorni
settings-archive-tabs-after-30d = 30 giorni
settings-archive-groups-label = Archivia anche le schede nei gruppi e negli Split
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Una scheda impostata su Non archiviare mai resta nel suo Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Conserva le schede archiviate per
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } giorno
       *[other] { $days } giorni
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Archivia i Peek inattivi
# A menu of the four times below follows this label.
settings-archive-peeks-after = Un Peek è inattivo dopo
settings-archive-peeks-after-hour = 1 ora
settings-archive-peeks-after-six-hours = 6 ore
settings-archive-peeks-after-day = 1 giorno
settings-archive-peeks-after-week = 1 settimana

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = satellite feed feeds rss atom letti nascondi post
settings-feeds-hide-read = Nascondi i post RSS dopo averli letti

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Passaggio tra schede e Workspace
settings-tab-switching-keywords = scheda anteprima puntatore ctrl tab recenti scorrimento swipe workspace
settings-tab-switching-preview-label = Mostra un’anteprima quando punti su una scheda
settings-tab-switching-preview-description = L’anteprima compare anche quando passi a una scheda con la tastiera.
settings-tab-switching-recent-label = { $keys } passa alle schede usate di recente
settings-tab-switching-recent-description = Continua a tenere premuto il primo tasto e premi di nuovo Tab per andare più indietro. Quando questa opzione è disattivata, { $keys } passa alla scheda successiva del Workspace.
settings-tab-switching-swipe-label = Scorri lateralmente sul pannello del Workspace per cambiare Workspace
settings-tab-switching-swipe-description = Scorri a sinistra o a destra con due dita, oppure scorri lateralmente con il mouse: ogni scorrimento sposta la finestra di un Workspace. Per usare la rotellina principale del mouse, tieni premuto Maiusc mentre scorri.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Comando
settings-keyboard-column-shortcut = Scorciatoia
settings-keyboard-column-actions = Azioni
# The buttons beside a shortcut.
settings-keyboard-change = Cambia
settings-keyboard-cancel = Annulla
settings-keyboard-clear = Cancella
settings-keyboard-reset = Ripristina
# In a shortcut's place for a command that has none.
settings-keyboard-none = Nessuna
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Disattivato
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Nuova scorciatoia per { $command }
settings-keyboard-new-shortcut-placeholder = Premi il nuovo tasto
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nuovo clic per { $command }
settings-keyboard-new-click-placeholder = Tieni premuti i tasti e fai clic qui
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Tasto non valido per una scorciatoia

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Il clic centrale apre una nuova scheda
settings-keyboard-click-menu = { $click } apre il menu contestuale
settings-keyboard-click-tab = { $click } apre una nuova scheda
settings-keyboard-click-peek = { $click } apre un Peek
settings-keyboard-click-other = { $click } non può aprire un Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Spostare { $shortcut } su { $command }?
settings-keyboard-conflict-body = { $shortcut } è la scorciatoia per { $other }, che resterà senza scorciatoia.
settings-keyboard-conflict-ok = Sposta scorciatoia

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Ripristinare tutte le scorciatoie?
settings-keyboard-reset-all-body = Ogni scorciatoia che hai cambiato torna a quella predefinita di { -brand-short-name }.
settings-keyboard-reset-all-ok = Ripristina tutte
# The button that asks the question.
settings-keyboard-reset-all = Ripristina tutte le scorciatoie
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Le tue estensioni aggiungono queste scorciatoie.

## Links: Links from other apps

settings-links-apps-label = Link da altre app
settings-links-apps-keywords = peek link esterni avvisa ricarica isolato archivia inattivi
settings-links-peek-label = Apri i link da altre app in un Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Un Peek si apre in una piccola finestra sopra l’app e non fa parte di nessun Workspace. Per conservare la pagina, aprila in un Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = I link da altre app si aprono come nuova scheda nella finestra in primo piano.
settings-links-peek-warn-label = Avvisa prima che la pagina di un Peek venga ricaricata
settings-links-peek-warn-description = La pagina di un Peek deve essere ricaricata per aprirsi in un Workspace con accessi diversi, come un Workspace isolato. La pagina perde ciò che hai digitato, e potresti dover effettuare di nuovo l’accesso.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Link nelle pagine
settings-links-pages-keywords = quick peek pin nuova scheda sfondo background focus
settings-links-quick-peek-label = Apri un link in un Quick Peek con { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Il link si apre sopra la scheda corrente, con gli accessi della scheda. Per cambiare il clic, vai in Impostazioni › Scorciatoie da tastiera.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Quando questo interruttore è disattivato, { $click } funziona come senza { -brand-short-name }.
settings-links-pins-quick-peek = Apri i link di un pin in un Quick Peek quando un link porta a un altro sito o apre una nuova scheda
settings-links-switch-to-new-tabs = Quando un link si apre in una nuova scheda, passa alla nuova scheda

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Una regola manda i link di un sito provenienti da altre app al Workspace che scegli. Un link corrispondente si apre in un Peek con gli accessi del Workspace, e il pulsante del Peek sposta la pagina nel Workspace. Quando i Peek sono disattivati o la regola ha Salta il Peek attivo, il link si apre come nuova scheda nel Workspace. { -brand-short-name } usa la prima regola corrispondente.
settings-links-rules-keywords = regole instradamento aggancia dock docking workspace
settings-links-rules-empty-title = Ancora nessuna regola
settings-links-rules-empty-body = Aggiungi una regola per agganciare a un Workspace i link di un sito provenienti da altre app.
# The name of the list of rules.
settings-links-rules-list = Regole, in ordine
settings-links-rules-add = Aggiungi regola

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Sito
settings-links-rule-kind-contains = L’indirizzo contiene
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Sposta la regola { $number }, { $value }
settings-links-rule-edit = Modifica la regola { $number }
settings-links-rule-edit-tooltip = Modifica regola
settings-links-rule-delete = Elimina la regola { $number }
settings-links-rule-delete-tooltip = Elimina regola
settings-links-rule-deleted = Regola { $number }, { $rule }, eliminata.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Questa regola non si applica mai.
settings-links-rule-never-applies-why = La regola { $number }, { $rule }, corrisponde sempre per prima.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Si apre come scheda
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Isolato: i siti qui non possono vedere gli accessi degli altri Workspace
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Nessun Workspace
settings-links-rule-no-workspace-peek = Il Workspace di questa regola è stato eliminato. Scegli un altro Workspace, altrimenti i link si aprono in un Peek.
settings-links-rule-no-workspace-tab = Il Workspace di questa regola è stato eliminato. Scegli un altro Workspace, altrimenti i link si aprono come nuova scheda nella finestra in primo piano.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Sito o parte di un indirizzo
settings-links-form-add-name = Aggiungi una regola
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Corrispondenza per
settings-links-form-open-in = Apri in
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Scegli un Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (isolato)
settings-links-rule-skip-peek = Salta il Peek
settings-links-form-save = Salva
settings-links-form-hint-site = Digita un sito, come notion.so, oppure incolla un indirizzo.
settings-links-form-hint-contains = Digita parte di un indirizzo, come github.com/acme.
settings-links-form-invalid-site = Inserisci un sito come notion.so, oppure incolla un indirizzo.
settings-links-form-invalid-contains = Usa almeno 3 caratteri, senza spazi.
settings-links-form-duplicate = La regola { $number } è già per { $rule }.
settings-links-form-needs-workspace = Scegli un Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Quando un’altra app apre un link a { $value } o a un sottodominio di { $value }, { -brand-short-name } apre la pagina in un Peek con gli accessi del Workspace “{ $workspace }”.
settings-links-form-preview-site-tab = Quando un’altra app apre un link a { $value } o a un sottodominio di { $value }, { -brand-short-name } apre la pagina come nuova scheda nel Workspace “{ $workspace }”.
settings-links-form-preview-site-skip = Quando un’altra app apre un link a { $value } o a un sottodominio di { $value }, { -brand-short-name } apre la pagina come nuova scheda nel Workspace “{ $workspace }”, saltando la consueta finestra Peek.
settings-links-form-preview-contains-peek = Quando un’altra app apre un link con “{ $value }” nell’indirizzo, { -brand-short-name } apre la pagina in un Peek con gli accessi del Workspace “{ $workspace }”.
settings-links-form-preview-contains-tab = Quando un’altra app apre un link con “{ $value }” nell’indirizzo, { -brand-short-name } apre la pagina come nuova scheda nel Workspace “{ $workspace }”.
settings-links-form-preview-contains-skip = Quando un’altra app apre un link con “{ $value }” nell’indirizzo, { -brand-short-name } apre la pagina come nuova scheda nel Workspace “{ $workspace }”, saltando la consueta finestra Peek.
settings-links-form-isolated = Il Workspace “{ $workspace }” è isolato.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = La regola { $number }, { $rule }, corrisponde sempre per prima, quindi questa regola non si applicherebbe mai. Puoi comunque salvare questa regola e poi trascinarla sopra la regola { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Dopo questa, la regola { $numbers } non si applicherebbe mai.
       *[other] Dopo questa, le regole { $numbers } non si applicherebbero mai.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } e { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Regola { $number } aggiunta.
settings-links-form-saved = Regola { $number } salvata.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Salvato.
settings-kagi-link-not-set = Non impostato.
settings-kagi-link-refused = Questo non è un Session Link di Kagi. Copia di nuovo il link da Kagi.
settings-kagi-signed-in = Accesso a Kagi effettuato.
settings-kagi-sign-in-opened = Accedi a Kagi nella finestra che si è aperta.
settings-kagi-sign-in = Accedi a Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Controlla di nuovo
settings-kagi-link-lead = Se il tuo piano Kagi non include Privacy Pass, incolla il tuo Session Link per cercare nelle finestre anonime.
settings-kagi-link-label = Session Link di Kagi
settings-kagi-link-save = Salva
settings-kagi-link-clear = Cancella

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Finestre anonime: accesso con Privacy Pass. { $count } ricerca rimanente.
       *[other] Finestre anonime: accesso con Privacy Pass. { $count } ricerche rimanenti.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Finestre anonime: hai usato le ricerche Privacy Pass di questo mese. Si rinnovano il { $date }.
settings-kagi-private-unsupported-link = Il tuo piano Kagi non include Privacy Pass, quindi le finestre anonime usano il tuo Session Link.
settings-kagi-private-unsupported = Il tuo piano Kagi non include Privacy Pass, quindi le finestre anonime non hanno l’accesso.
settings-kagi-private-link = Le finestre anonime usano il tuo Session Link.
settings-kagi-private-waiting = Le finestre anonime accedono quando Kagi invia le ricerche Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Le finestre anonime accedono a Kagi con Privacy Pass, e Kagi ne consente un numero fisso ogni mese. Si rinnovano il { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Ricerche Kagi esaurite
settings-kagi-tokens-heading = Le ricerche anonime su Kagi di questo mese sono esaurite
settings-kagi-tokens-allowance = Le finestre anonime accedono a Kagi con Privacy Pass, e Kagi ne consente un numero fisso ogni mese.
settings-kagi-tokens-normal = Le finestre normali continuano a cercare su Kagi come al solito.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Blocco di pubblicità ed elementi traccianti
settings-blocking-description = { -brand-short-name } blocca le pubblicità e gli elementi traccianti che ti seguono da un sito all’altro. Le modifiche si applicano al successivo caricamento di una pagina.
settings-blocking-keywords = pubblicità annunci adblock elementi traccianti tracker elenchi di filtri ublock domini consentiti ads

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Nessun blocco
settings-blocking-level-off-description = Il blocco di pubblicità ed elementi traccianti di { -brand-short-name } è disattivato.
settings-blocking-level-balanced = Blocco bilanciato
settings-blocking-level-balanced-description = Blocca pubblicità ed elementi traccianti, e raramente compromette un sito.
settings-blocking-level-strict = Blocco restrittivo
settings-blocking-level-strict-description = Blocca di più, come i pulsanti dei social media e i siti truffa. Alcuni siti potrebbero non funzionare.
settings-blocking-level-custom = Personalizzato
settings-blocking-level-custom-description = Scegli tu quali elenchi di pubblicità ed elementi traccianti vengono bloccati da { -brand-short-name }, e puoi aggiungerne di tuoi.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Livello di blocco
settings-blocking-level-option-off = Disattivato
settings-blocking-level-option-balanced = Bilanciato
settings-blocking-level-option-strict = Restrittivo
settings-blocking-level-option-custom = Personalizzato

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Ora Personalizzato, a partire dagli elenchi di “{ $level }”.
settings-blocking-now-custom-added = Ora Personalizzato, a partire dagli elenchi di “{ $level }”. Aggiunto { $host }.
settings-blocking-list-added = Aggiunto { $host }.
settings-blocking-change-failed = Impossibile cambiare il blocco.
settings-blocking-switched = Passaggio a “{ $level }” effettuato.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Passare a “{ $level }”?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Gli elenchi di “{ $level }” sostituiscono il tuo insieme personalizzato.
        [one] Gli elenchi di “{ $level }” sostituiscono il tuo insieme personalizzato. L’elenco che hai aggiunto viene rimosso.
       *[other] Gli elenchi di “{ $level }” sostituiscono il tuo insieme personalizzato. I { $added } elenchi che hai aggiunto vengono rimossi.
    }
settings-blocking-leave-custom-ok = Usa “{ $level }”

## The filter lists, shown under Custom

settings-blocking-lists-heading = Elenchi di filtri
settings-blocking-lists-add = Aggiungi elenco
settings-blocking-lists-empty-title = Ancora nessun elenco
settings-blocking-lists-empty-body = Non viene bloccato niente finché non aggiungi un elenco tramite il suo indirizzo.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Aggiunto da te
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Oggi non è stato possibile caricare questo elenco. { -brand-short-name } sta usando la copia di { $days } giorno fa.
       *[other] Oggi non è stato possibile caricare questo elenco. { -brand-short-name } sta usando la copia di { $days } giorni fa.
    }
settings-blocking-list-never-loaded = Impossibile caricare questo elenco. Per ora non viene bloccato niente di questo elenco.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Hai aggiunto questo elenco su un altro dispositivo. { -brand-short-name } scarica l’elenco qui dopo che lo hai consentito.
settings-blocking-list-allow = Consenti su questo dispositivo
settings-blocking-list-trusted-elsewhere = Hai considerato attendibile questo elenco su un altro dispositivo. Consideralo attendibile anche qui per permettergli di eseguire scriptlet attendibili su questo dispositivo.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Considera attendibile questo elenco
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Considera attendibile questo elenco: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Rimuovi { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = Elenco { $name } rimosso.

## Adding a list by its address

settings-blocking-add-list-label = Indirizzo dell’elenco
settings-blocking-add-list-name = Aggiungi un elenco di filtri
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Che cosa blocca l’elenco
settings-blocking-add-list-empty = Incolla l’indirizzo di un elenco di filtri.
settings-blocking-add-list-not-https = Inserisci l’indirizzo di un elenco che inizia con https://.
settings-blocking-add-list-known = { -brand-short-name } conosce già questo elenco. Attiva l’elenco qui sotto.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } recupera l’elenco da questo indirizzo, gli dà il nome indicato nel titolo e lo tiene aggiornato. L’elenco finisce sotto { $category }.
settings-blocking-add-list-failed = Questo indirizzo non è un elenco che { -brand-short-name } può aggiungere.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Considerare attendibile { $name }?
settings-blocking-trust-warning = Chi pubblica l’elenco potrebbe quindi impostare cookie, fare clic sui pulsanti e riscrivere le risposte su qualsiasi sito.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = I miei filtri potrebbero quindi impostare cookie, fare clic sui pulsanti e riscrivere le risposte su qualsiasi sito.
settings-blocking-trust-ok-filters = Considera attendibili i filtri
settings-blocking-trust-ok-list = Considera attendibile l’elenco
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = I miei filtri sono cambiati su un altro dispositivo mentre ti veniva posta la domanda. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Consentire e considerare attendibile { $name }?
settings-blocking-allow-body = Questo elenco è considerato attendibile su un altro dispositivo. { settings-blocking-trust-warning } Se consenti l’elenco come non attendibile, l’elenco perde l’attendibilità su ogni dispositivo.
settings-blocking-allow-ok = Consenti e considera attendibile
settings-blocking-allow-untrusted = Consenti come non attendibile

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Domini consentiti
settings-blocking-allowed-add = Aggiungi dominio
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } lascia passare tutto ciò che proviene dai domini di questo elenco, in qualunque sito ti trovi. Per disattivare il blocco per un singolo sito, vai in Impostazioni › Siti e apri il sito.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Il blocco è disattivato, quindi i domini consentiti al momento non hanno effetto. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Ancora nessun dominio consentito
settings-blocking-allowed-empty-body = Aggiungi un dominio quando il blocco compromette qualcosa di cui un sito ha bisogno.
settings-blocking-allowed-remove = Rimuovi { $domain }
settings-blocking-allowed-removed = Dominio { $domain } rimosso. Gli elenchi possono bloccare di nuovo { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Appena aggiunto
settings-blocking-allowed-add-label = Dominio
settings-blocking-allowed-add-name = Aggiungi un dominio consentito
settings-blocking-allowed-add-preview = { -brand-short-name } non blocca mai le richieste verso questo dominio o verso qualsiasi indirizzo sotto il dominio.
settings-blocking-allowed-add-empty = Digita un dominio, oppure incolla un indirizzo.
settings-blocking-allowed-add-invalid = Inserisci un dominio come cdn.example.com.
settings-blocking-allowed-already = { $domain } è già consentito.
settings-blocking-allowed-added = Dominio { $domain } consentito.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = I miei filtri
settings-blocking-my-filters-trusted = Consenti a I miei filtri di usare scriptlet attendibili
settings-blocking-my-filters-note = Scrivi qui le tue regole, una per riga, nella sintassi di uBlock Origin. { -brand-short-name } usa le tue regole insieme agli elenchi.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Il blocco è disattivato, quindi I miei filtri al momento non hanno effetto. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Le tue regole sono cambiate su un altro dispositivo, quindi considera di nuovo attendibili I miei filtri qui per permettere alle tue regole di eseguire scriptlet attendibili.
settings-blocking-my-filters-note-off-changed = Il blocco è disattivato, quindi I miei filtri al momento non hanno effetto. { settings-blocking-my-filters-note } Le tue regole sono cambiate su un altro dispositivo, quindi considera di nuovo attendibili I miei filtri qui per permettere alle tue regole di eseguire scriptlet attendibili.
settings-blocking-my-filters-too-long = Questi filtri sono troppo lunghi per essere salvati.
settings-blocking-my-filters-not-text = I filtri possono contenere solo testo semplice.
settings-blocking-my-filters-saved = Salvato.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = I miei filtri
    .placeholder = Una regola per riga, come ||ads.example.com^ o example.com##.banner
settings-blocking-my-filters-save = Salva

## The section's Advanced switches

settings-blocking-page-rules = Nascondi elementi delle pagine e applica le correzioni per i siti contenute negli elenchi
settings-blocking-trusted-scriptlets = Usa gli scriptlet attendibili degli elenchi di uBlock Origin e degli elenchi che consideri attendibili

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Pubblicità
settings-blocking-category-trackers = Elementi traccianti
settings-blocking-category-annoyances = Elementi fastidiosi
settings-blocking-category-malware = Truffe e malware
settings-blocking-category-fixes = Correzioni per i siti
settings-blocking-category-other = Altro

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingerprinting
settings-fingerprinting-description = Il fingerprinting è il modo in cui un sito riconosce il tuo dispositivo senza cookie, a partire da dettagli come le dimensioni dello schermo, i caratteri e la grafica. La protezione di { -brand-short-name } fa sembrare il tuo dispositivo uguale a quello di altre persone, e raramente compromette un sito.
settings-fingerprinting-keywords = fingerprinting impronta digitale rfp canvas webgl restrittiva strict
settings-fingerprinting-windows-label = Protezione dal fingerprinting
settings-fingerprinting-windows-all = In ogni finestra
settings-fingerprinting-windows-private = Solo in finestre anonime
settings-fingerprinting-windows-off = Disattivata
settings-fingerprinting-strict-label = Protezione restrittiva dal fingerprinting
settings-fingerprinting-restore = Ripristina le impostazioni predefinite di { -brand-short-name }
settings-fingerprinting-restored = Impostazioni predefinite di { -brand-short-name } ripristinate.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Alcune impostazioni sono diverse da quelle predefinite di { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Questo interruttore è diverso dall’impostazione predefinita di { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Attiva tutte e { $total } le impostazioni restrittive, che ti proteggono di più e possono compromettere più siti.
settings-fingerprinting-strict-all = Tutte e { $total } le impostazioni restrittive sono attive, e alcuni siti possono non funzionare.
settings-fingerprinting-strict-some = { $on } impostazioni restrittive su { $total } sono attive. Attiva l’interruttore per usare tutte le impostazioni restrittive.
settings-fingerprinting-strict-some-off-one = { $on } impostazioni restrittive su { $total } sono attive. È disattivata: { $name }. Attiva l’interruttore per usare tutte le impostazioni restrittive.
settings-fingerprinting-strict-some-off-two = { $on } impostazioni restrittive su { $total } sono attive. Sono disattivate: { $first } e { $second }. Attiva l’interruttore per usare tutte le impostazioni restrittive.
settings-fingerprinting-strict-some-on-one = { $on } impostazione restrittiva su { $total } è attiva. È attiva solo: { $name }. Attiva l’interruttore per usare tutte le impostazioni restrittive.
settings-fingerprinting-strict-some-on-two = { $on } impostazioni restrittive su { $total } sono attive. Sono attive solo: { $first } e { $second }. Attiva l’interruttore per usare tutte le impostazioni restrittive.

## Privacy and protection: Tracking

settings-tracking-label = Tracciamento
settings-tracking-keywords = gpc global privacy control do not track dnt tracciamento tracking parametri reindirizzamento redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Rimuovi i parametri di tracciamento dagli indirizzi che apri
settings-tracking-bounce = Blocca il tracciamento tramite reindirizzamento
settings-tracking-referrer-trim = Non inviare mai l’indirizzo completo di una pagina al sito successivo che visiti

## Privacy and protection: Data breach warnings

settings-breaches-label = Avvisi sulle violazioni di dati
settings-breaches-keywords = violazione di dati fuga di dati breach pwned leak
settings-breaches-warn-label = Avvisa dei siti con una violazione di dati nell’ultimo anno
settings-breaches-warn-description = { -brand-short-name } confronta i siti con l’elenco di violazioni di Have I Been Pwned, che { -brand-short-name } scarica da Mozilla solo finché questo avviso è attivo.

## History and data: Private windows

settings-private-label = Finestre anonime
settings-private-keywords = anonima anonime privata notifiche download sempre navigazione anonima private incognito
settings-private-always-label = Apri ogni nuova finestra come finestra anonima
settings-private-always-description = Le finestre anonime hanno i tuoi Preferiti ma non i tuoi Workspace e i tuoi pin. Le finestre già aperte non cambiano.
settings-private-notifications-label = Consenti ai siti web di inviare notifiche dalle finestre anonime
settings-private-notifications-description = Il sistema mostra ogni notifica fuori dalla finestra anonima, e conserva la notifica dopo la chiusura della finestra.
settings-private-delete-downloads = Elimina i file scaricati in una finestra anonima alla chiusura della finestra

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklet
settings-bookmarklets-keywords = bookmarklet javascript preferiti
settings-bookmarklets-run = Esegui i bookmarklet dai Preferiti

## Privacy and protection: Secure DNS

settings-dns-label = DNS sicuro
settings-dns-description = Scegli come { -brand-short-name } cerca l’indirizzo di ogni sito che visiti.
settings-dns-keywords = dns doh trr dns su https dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Nomi interni
settings-dns-exceptions-description = Questi domini usano sempre il DNS della tua rete, come i nomi su una rete di casa o di lavoro.

# The three ways to look sites up, each with the line under it.
settings-dns-network = Il DNS della tua rete
settings-dns-network-description = Funziona con nomi interni, VPN e filtri del router. La tua rete può vedere i siti che cerchi.
settings-dns-fallback = Crittografato, con ripiego
settings-dns-fallback-description = Cerca i siti tramite il resolver qui sotto, e tramite il DNS della tua rete quando il resolver non funziona.
settings-dns-strict = Solo crittografato
settings-dns-strict-description = Cerca i siti solo tramite il resolver qui sotto. Se il resolver non è raggiungibile, i siti non vengono caricati.

## History and data: Cookies and site data

settings-cookies-label = Cookie e dati dei siti web
settings-cookies-keywords = cookie cookies dati dei siti archiviazione terze parti
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookie
settings-cookies-allow-all = Consenti tutti i cookie
settings-cookies-partition = Tieni i cookie di ogni sito separati per quel sito
settings-cookies-block-trackers = Blocca i cookie degli elementi traccianti
settings-cookies-block-unvisited = Blocca i cookie dei siti che non hai visitato
settings-cookies-block-other-sites = Blocca i cookie di altri siti
settings-cookies-block-all = Blocca tutti i cookie

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Nessuno di questi
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Aggiungi estensione
settings-passwords-save = Salva
settings-passwords-adding = Aggiunta dell’estensione del gestore di password…
settings-passwords-install-failed = Impossibile installare l’estensione. { -brand-short-name } riproverà al prossimo avvio.
settings-passwords-saved = Salvato.
settings-passwords-failed = Impossibile cambiare il gestore di password.
settings-passwords-heading = Gestore di password
settings-passwords-lead = { -brand-short-name } non conserva le password. Scegli il tuo gestore di password e { -brand-short-name } aggiunge la relativa estensione.

## Passwords: Security keys

settings-security-keys-heading = Chiavi di sicurezza
settings-security-keys-lead = Imposta il PIN di una chiave di sicurezza hardware, guarda e rimuovi le passkey che contiene e aggiungi impronte digitali.
settings-security-keys-open = Gestisci chiavi di sicurezza

## About: Release candidates

settings-release-candidates-label = Release candidate
settings-release-candidates-keywords = release candidate beta aggiornamenti anteprima
settings-release-candidates-receive-label = Ricevi gli aggiornamenti release candidate
settings-release-candidates-receive-description = Prova ogni versione prima che venga rilasciata. Le versioni normali arrivano comunque.

## About: Advanced

settings-log-level-label = Livello del registro di diagnostica
settings-log-level-keywords = registro log console debug diagnostica
settings-log-level-choose = Scegli quanto scrive { -brand-short-name } nella Console del browser
settings-log-level-off = Disattivato
settings-log-level-error = Errori
settings-log-level-warn = Avvisi
settings-log-level-info = Informazioni
settings-log-level-debug = Debug
settings-log-level-all = Tutto
settings-about-config-label = Preferenze avanzate
settings-about-config-description = Un valore sbagliato in about:config può compromettere il funzionamento di { -brand-short-name }.
settings-about-config-keywords = about:config preferenze preferences
settings-about-config-open = Apri about:config
settings-troubleshooting-label = Informazioni per la risoluzione dei problemi
settings-troubleshooting-description = Guarda i dettagli su { -brand-short-name } e su questo dispositivo da condividere quando segnali un problema.
settings-troubleshooting-keywords = about:support risoluzione dei problemi supporto diagnostica troubleshooting
settings-troubleshooting-open = Apri about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Pagina
settings-console-page-tooltip = Messaggi degli script della pagina
settings-console-extensions = Estensioni
settings-console-extensions-tooltip = Messaggi delle estensioni
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Messaggi di { -brand-short-name } stesso
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Mostra i messaggi di una sola estensione
settings-console-all-extensions = Tutte le estensioni
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Estensione { $id }
