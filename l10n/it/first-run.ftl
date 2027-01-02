# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Ti diamo il benvenuto in { -brand-short-name }
first-run-back = Indietro
first-run-later = Salta la configurazione
first-run-quit = Chiudi { -brand-short-name }
first-run-continue = Continua
first-run-start-browsing = Inizia a navigare
first-run-try-again = Riprova
first-run-cancel = Annulla
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Avanzamento della configurazione
# "Continue" is the label of first-run-continue.
first-run-step-failed = Si è verificato un errore. Fai clic su Continua per riprovare.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Lingua
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Avanzamento del download
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } non è riuscito a scaricare la lingua { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Ti diamo il benvenuto in { -brand-short-name }
first-run-intro-welcome-body = Ecco una rapida panoramica di come funziona { -brand-short-name }.
first-run-intro-workspaces-heading = Le tue schede vivono nei Workspace
first-run-intro-workspaces-body = Un Workspace contiene le schede e i gruppi per ciò a cui stai lavorando. Usa il selettore sopra le schede per passare da un Workspace all’altro. Con gli Split puoi affiancare le schede.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Premi { $keys } per aprire il Launcher
first-run-intro-launcher-body = Digita per cercare sul Web, per passare a qualsiasi scheda aperta in qualsiasi Workspace o per eseguire un comando. Usa le scorciatoie con @ per cercare in siti specifici.
first-run-intro-data-heading = I tuoi dati restano tuoi
first-run-intro-data-body = { -brand-short-name } blocca i modi in cui le aziende ti tracciano. Le tue schede si sincronizzano attraverso uno spazio di archiviazione che controlli tu, e { -brand-short-name } non raccoglie dati personali. Un assistente IA su questo dispositivo può usare { -brand-short-name } solo se lo vuoi tu, altrimenti l’IA può restare del tutto disattivata.
first-run-intro-next = Avanti
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Inizia
first-run-intro-skip = Salta

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nuova scheda
first-run-scene-work-name = Lavoro
first-run-scene-work-tab-roadmap = Roadmap T3
first-run-scene-work-tab-inbox = Posta in arrivo
# Two tabs shown side by side.
first-run-scene-work-split-review = Revisione design
first-run-scene-work-split-spec = Bozza specifiche
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lancio
first-run-scene-work-group-tab-press = Cartella stampa
first-run-scene-work-group-tab-status = Pagina di stato
first-run-scene-home-name = Casa
first-run-scene-home-tab-groceries = Spesa
first-run-scene-home-tab-bill = Bolletta della luce
first-run-scene-home-tab-recipes = Ricette veloci
first-run-scene-home-group-name = Orto
first-run-scene-home-group-tab-seeds = Ordine semi
first-run-scene-home-group-tab-tomato = Cura dei pomodori
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Viaggio a Lisbona
first-run-scene-trip-tab-flights = Voli
first-run-scene-trip-tab-apartment = Appartamento in Alfama
first-run-scene-trip-tab-tram = Orari tram 28
first-run-scene-trip-group-name = Mangiare
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisbona
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lisb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lisbona, appartamento in Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tram 28 · Tram di Lisbona
first-run-scene-launcher-suggestion-weather = lisbona meteo a maggio
first-run-scene-launcher-suggestion-train = lisbona porto in treno
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = È la prima volta che usi { -brand-short-name }?
first-run-question-new = Non ho mai usato { -brand-short-name }
first-run-question-new-detail = Configura { -brand-short-name } su questo dispositivo.
first-run-question-join = Uso { -brand-short-name } su un altro dispositivo
first-run-question-join-detail = Porta i tuoi Workspace su questo dispositivo.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Scegli la cartella su cui sincronizza l’altro tuo dispositivo
first-run-join-folder-body = { -brand-short-name } cerca i tuoi Workspace in quella cartella.
first-run-choose-folder = Scegli cartella…
first-run-connect-smb = Connetti a un server SMB…
first-run-connect-webdav = Connetti a un server WebDAV…
first-run-connect-cloud = Connetti a { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Configurazione della sincronizzazione tramite { $where }…
first-run-connecting = Connessione a { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Connesso a { $where }
first-run-folder-chosen = Cartella scelta
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Cambia
first-run-choose-another = Scegli un’altra cartella
first-run-send-report = Invia segnalazione…
first-run-start-new-instead = Inizia da zero
first-run-start-syncing-here = Inizia a sincronizzare qui
first-run-folder-empty = Nessun altro dispositivo sta sincronizzando su questa cartella.
first-run-folder-empty-icloud = Nessun altro dispositivo sta sincronizzando su questa cartella. Se hai appena configurato iCloud Drive su questo dispositivo, è possibile che i file siano ancora in fase di download.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Connetti a un server WebDAV
first-run-nextcloud-heading = Connetti a Nextcloud
first-run-smb-heading = Connetti a un server SMB
first-run-smb-host = Indirizzo del server
# The name of a shared folder on the server.
first-run-smb-share = Condivisione
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Condivisa
first-run-smb-user = Nome utente
first-run-smb-password = Password
first-run-smb-connect = Connetti
first-run-smb-choose = Scegli una cartella su { $host }
first-run-smb-not-kept = { -brand-short-name } non è riuscito a salvare la password, quindi non ha usato la cartella.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Scegli una cartella di { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Indietro
first-run-cloud-new-folder = Nuova cartella…
first-run-cloud-folder-name = Nome della cartella
first-run-cloud-create = Crea
first-run-cloud-use = Usa questa cartella
first-run-cloud-loading = Caricamento in corso…
first-run-cloud-creating = Creazione di “{ $name }”…
first-run-cloud-setting-up = Configurazione di { $name }…
first-run-cloud-empty = Nessuna cartella
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Ancora nessuna cartella. { -brand-short-name } può vedere solo le cartelle che crea nel tuo Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } non è riuscito ad accedere a { $name }.
first-run-cloud-not-kept = { -brand-short-name } non è riuscito a salvare l’accesso a { $name }, quindi non ha usato la cartella.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Digita il codice mostrato dall’altro tuo dispositivo
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Sull’altro dispositivo, vai in Impostazioni › Sincronizzazione e dispositivi › I tuoi dispositivi e scegli Aggiungi un dispositivo… per mostrare un codice.
first-run-code-label = Codice
first-run-code-wrong = Quel codice non ha funzionato. Controlla il codice sull’altro dispositivo e digitalo di nuovo.
first-run-waiting-for-service = In attesa che { $service } sincronizzi dall’altro tuo dispositivo…
first-run-waiting = In attesa dell’altro tuo dispositivo…
first-run-waiting-note-service = Possono volerci alcuni minuti. Anche l’altro dispositivo deve salvare in { $folder }.
first-run-waiting-note = Anche l’altro dispositivo deve salvare in { $folder }.
first-run-use-backup = Ripristina da un backup
first-run-join-backup-heading = Digita la chiave di backup
first-run-join-backup-body = { -brand-short-name } ti ha mostrato questa chiave quando hai configurato la sincronizzazione. Cerca la chiave nel tuo gestore di password, oppure nel file o nella stampa che hai salvato.
first-run-backup-label = Chiave di backup
first-run-adopting = Apertura di schede e impostazioni…
first-run-joined = Le tue schede e impostazioni sono qui.

## What is wrong with the folder, when joining fails

first-run-problem-gone = La cartella non c’è più. Se la cartella si trova su un’unità di rete o un’unità USB, ricollega l’unità.
first-run-problem-denied = { -brand-short-name } non ha il permesso di modificare i file nella cartella.
first-run-problem-offline = { -brand-short-name } non riesce a leggere la cartella. Se la cartella si trova su un’unità di rete, verifica di essere connesso alla rete.
first-run-problem-too-large = { -brand-short-name } non riesce ad aprire un file nella cartella perché il file è troppo grande.
first-run-problem-bug = { -brand-short-name } non riesce ad aprire schede e impostazioni. Si tratta di un problema di { -brand-short-name }. Invia una segnalazione, così il problema potrà essere risolto.

## Importing from another browser

first-run-import-heading = Porta con te i tuoi dati da un altro browser
first-run-import-body = Le schede aperte arrivano nei Workspace. Ogni profilo o Space diventa un Workspace di { -brand-short-name }. I segnalibri finiscono nel menu Preferiti di { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Arriva anche la tua card di Arc, insieme ai tuoi anni in Arc. Potrai vedere la card al termine della configurazione.

## The first Workspace

first-run-workspace-heading = Dai un nome al tuo primo Workspace
first-run-workspace-body = Un Workspace contiene le schede e i gruppi per ciò a cui stai lavorando.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Primo Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Scegli un motore di ricerca
first-run-search-join-body = L’altro tuo dispositivo usa { $engine }, quindi { -brand-short-name } lo ha impostato come predefinito anche qui.
first-run-search-detail-ddg = Non ti traccia. Le pubblicità dipendono solo da ciò che cerchi.
first-run-search-detail-startpage = I risultati di Google, senza il tracciamento di Google.
first-run-search-detail-brave = Risultati propri di Brave. Non crea un tuo profilo.
first-run-search-detail-kagi = A pagamento, senza pubblicità. Puoi far salire o scendere i siti nei risultati.
first-run-search-detail-google = Il maggior numero di risultati. Ti traccia per mostrarti pubblicità.
first-run-search-detail-bing = La ricerca di Microsoft. Ti traccia per mostrarti pubblicità.
first-run-search-detail-ecosia = Usa i profitti per piantare alberi.
first-run-search-detail-qwant = Ha sede in Europa. Non conserva la cronologia delle ricerche.
first-run-search-detail-perplexity = Risposte dell’IA, con link alle fonti.
first-run-search-detail-wikipedia = Cerca solo in Wikipedia.
first-run-search-kagi = Kagi richiede un account.
first-run-search-kagi-sign-in = Accedi a Kagi
first-run-search-kagi-open = Si è aperta una nuova finestra. Accedi a Kagi lì.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Apri di nuovo
first-run-search-kagi-signed-in = Accesso a Kagi effettuato.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Accedi o registrati a Kagi. Questa finestra si chiude da sola quando hai finito.

## How much to block

first-run-privacy-heading = Quanto deve bloccare { -brand-short-name }?
first-run-privacy-off = Nessun blocco
first-run-privacy-off-detail = I siti caricano tutte le pubblicità e gli elementi traccianti che richiedono.
first-run-privacy-balanced = Blocco bilanciato
first-run-privacy-balanced-detail = Blocca pubblicità ed elementi traccianti. La maggior parte dei siti funziona come al solito.
first-run-privacy-strict = Blocco restrittivo
first-run-privacy-strict-detail = Blocca anche i banner dei cookie, i pulsanti dei social media e gli elementi traccianti nei link. Alcuni siti potrebbero non funzionare.
first-run-privacy-always-on = Qualunque cosa tu scelga, { -brand-short-name } continuerà ad avvisarti dei siti truffa e dei siti con malware.

## The password manager

first-run-password-manager-heading = Quale gestore di password usi?
first-run-password-manager-body = { -brand-short-name } non conserva le tue password. Scegli il tuo gestore di password e { -brand-short-name } installerà la relativa estensione.
# The last choice, after the password managers' names.
first-run-password-manager-none = Nessuno di questi
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Nessuna estensione per le password installata. Puoi sceglierne una più tardi in Impostazioni › Password › Gestore di password.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Ancora qualche dettaglio
first-run-more-body = Puoi cambiare queste scelte più tardi in Impostazioni.
first-run-more-on = Attivo
first-run-more-off = Disattivato
first-run-more-panel-side-title = Pannello del Workspace
first-run-more-panel-side-text = Scegli su quale lato della finestra va il pannello del Workspace.
first-run-more-panel-side-left = Sinistra
first-run-more-panel-side-right = Destra
first-run-more-toolbar-title = Barra degli indirizzi
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Scegli dove va la barra degli indirizzi. Zero-G fa fluttuare la barra degli indirizzi sopra la pagina e nasconde il pannello del Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = In alto
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Pannello
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Assistenti IA
first-run-more-agents-text = Consenti agli assistenti IA su questo dispositivo di usare { -brand-short-name }. Sarai comunque tu ad approvare prima ogni assistente.
# A checkbox under the AI assistants setting.
first-run-more-tools = Consenti ai siti web di offrire strumenti agli assistenti IA
first-run-more-tools-detail = Un sito web può offrire strumenti agli agenti, come la ricerca in un negozio o il confronto tra prodotti. Sarai tu ad approvare prima ogni sito web.
first-run-more-default-browser-title = Browser predefinito
first-run-more-default-browser-text = Imposta { -brand-short-name } come browser web predefinito.
first-run-more-default-browser-yes = Sì
first-run-more-default-browser-no = No
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Sincronizza i tuoi Workspace direttamente con gli altri tuoi dispositivi: le modifiche arrivano in pochi secondi sulla stessa rete o su una rete privata come Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Ti diamo il benvenuto, { $title }.
first-run-welcome-card = Ti diamo il benvenuto in { -brand-short-name }! Questa è la tua Card di { -brand-short-name }, un simpatico ricordo del tuo arrivo in { -brand-short-name }. Speriamo che la tua Card di { -brand-short-name } ti piaccia. Se hai dei commenti, per favore inviaci il tuo feedback.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Ti diamo il benvenuto in { -brand-short-name }! Questa è la tua Card di { -brand-short-name }, un simpatico ricordo del tuo arrivo in { -brand-short-name }. Visto che usavi Arc, abbiamo riportato qui i dati della tua card di Arc. Speriamo che la tua Card di { -brand-short-name } ti piaccia. Se hai dei commenti, per favore inviaci il tuo feedback.
first-run-welcome-sync-new = Per ora le tue schede sono salvate solo su questo dispositivo.
first-run-welcome-sync-join = I tuoi Workspace si sincronizzano con l’altro tuo dispositivo attraverso la cartella che hai scelto.
first-run-welcome-sync-here = I tuoi Workspace si sincronizzano attraverso la cartella che hai scelto.
first-run-welcome-set-up-sync = Configura la sincronizzazione
first-run-welcome-importing = { -brand-short-name } sta importando i tuoi dati da { $browser }.
first-run-welcome-imported = { -brand-short-name } ha importato i tuoi dati da { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Scegli la cartella condivisa dai tuoi dispositivi

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Card di { -brand-short-name }
first-run-card-saved = Salvata nella cartella dei download come { $file }.
first-run-card-save-failed = Impossibile salvare l’immagine.
# The dialog's title.
first-run-card-dialog-title = La tua Card di { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Su Arc dal
first-run-card-fact-sval = Su { -brand-short-name } dal
first-run-card-fact-next = Prossima stella
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = Schede aperte
first-run-card-stat-favorites = Preferiti
first-run-card-stat-pins = Pin
first-run-card-stat-devices = Dispositivi che hanno sincronizzato
first-run-card-stat-rules = Regole in I miei filtri
first-run-card-stat-blocked = Elementi traccianti e pubblicità bloccati su questo dispositivo
# The button that saves the card's picture.
first-run-card-save = Salva immagine
first-run-card-done = Fatto

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } non ha accettato il nome utente e la password che hai inserito.
first-run-remote-cloud-sign-in = { $name } non ha accettato l’accesso di { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } ha accettato nome utente e password, ma l’account non ha accesso alla cartella che hai scelto.
first-run-remote-smb-denied-share = { $host } ha accettato nome utente e password, ma l’account non ha accesso alla condivisione che hai inserito.
first-run-remote-cloud-denied = { $name } non permette a { -brand-short-name } di aprire la cartella che hai scelto.
first-run-remote-smb-gone-folder = { -brand-short-name } non trova su { $host } la cartella che hai scelto.
first-run-remote-smb-gone-share = { -brand-short-name } non trova su { $host } la condivisione che hai inserito.
first-run-remote-cloud-gone-folder = { -brand-short-name } non trova in { $name } la cartella che hai scelto.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } non trova alcuno spazio di archiviazione in { $name }. Apri { $name } in una scheda del browser per configurare lo spazio di archiviazione, poi riprova.
first-run-remote-cloud-refused = { -brand-short-name } non è riuscito ad aprire { $name } perché { $name } ha restituito un errore: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } non è riuscito ad aprire { $name } perché non è riuscito a leggere la risposta di { $name }.
first-run-remote-cloud-setting-up = { $name } sta ancora configurando il tuo spazio di archiviazione. Riprova tra qualche minuto.
first-run-remote-smb-unreachable = { -brand-short-name } non riesce a raggiungere { $host }. Controlla l’indirizzo del server e assicurati che questo dispositivo sia sulla stessa rete del server.
first-run-remote-cloud-unreachable = { -brand-short-name } non riesce a raggiungere { $name }. Verifica la connessione a Internet.
first-run-remote-webdav-sign-in = { $host } non ha accettato il nome utente e la password che hai inserito.
first-run-remote-webdav-denied = { $name } non permette a { -brand-short-name } di aprire la cartella.
first-run-remote-webdav-gone = { -brand-short-name } non trova una cartella WebDAV su { $host }. Controlla l’indirizzo del server.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } non trova la cartella “{ $folder }” su { $name }.
first-run-remote-webdav-not-webdav = { $host } non offre WebDAV all’indirizzo che hai inserito. Controlla l’indirizzo del server.
first-run-remote-webdav-certificate = Questo dispositivo non considera attendibile il certificato usato da { $host }.
first-run-remote-webdav-refused = { -brand-short-name } non è riuscito ad aprire la cartella perché { $name } ha restituito un errore: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } non riesce a raggiungere { $host } tramite HTTPS. Controlla l’indirizzo del server e la connessione di rete.
first-run-remote-nextcloud-gone = { -brand-short-name } non trova i tuoi file su { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } non è riuscito ad aprire la cartella su Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } non trova un Nextcloud su { $host }. Controlla l’indirizzo del server.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } non è riuscito ad accedere a Nextcloud.
first-run-remote-make-refused = { -brand-short-name } non è riuscito a creare la cartella perché { $name } ha restituito un errore: { $code }.
first-run-remote-make-not-made = { $name } non è riuscito a creare una cartella con quel nome. Prova con un nome diverso.
first-run-remote-make-denied = { $name } non permette a { -brand-short-name } di creare la cartella.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Se macOS chiede se { -brand-short-name } può usare “{ $label }”, scegli Consenti sempre.
