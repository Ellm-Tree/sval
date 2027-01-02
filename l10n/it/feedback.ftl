# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Invia feedback
# The name of the field the message is typed in.
feedback-message-label = Messaggio
feedback-message-placeholder = Un problema, un’idea, qualsiasi cosa. Se qualcosa è andato storto, che cosa stavi facendo?
feedback-email = Email (facoltativa)
feedback-reply-title = Aggiungi la tua email se vuoi aiuto
feedback-reply-body = Senza il tuo indirizzo email non possiamo risponderti né aiutarti a risolvere il problema. Rispondiamo a chiunque aggiunga un indirizzo email.
feedback-privacy-note = { -brand-short-name } invia solo ciò che è elencato qui. Nulla nella segnalazione ti identifica, a meno che tu non aggiunga la tua email, e il server di { -brand-short-name } non conserva il tuo indirizzo IP.
feedback-cancel = Annulla
feedback-send = Invia
feedback-sending = Invio in corso…
# The Send button after a send has failed.
feedback-send-again = Invia di nuovo
feedback-close = Chiudi
feedback-thanks = Grazie, il tuo feedback è stato inviato.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Riferimento: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Invia segnalazione…
feedback-report-sent = Segnalazione inviata

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Inviato con il tuo feedback
feedback-list-meta =
    { $count ->
        [one] { $count } elemento · { $size }
       *[other] { $count } elementi · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Sempre inviato
# A mark on a crash that was sent before.
feedback-tag-sent = Inviato
feedback-too-large = Troppo grande per essere inviato
# Opens an item to show exactly what would be sent.
feedback-view = Visualizza

## An item opened with View

feedback-back = Indietro
feedback-view-meta = { $size } · esattamente come viene inviato
feedback-view-meta-too-large = { $size } · troppo grande per essere inviato
feedback-crash-explanation = Un’istantanea dell’arresto anomalo è binaria, quindi qui vedi che cosa contiene. Se viene inviata, l’istantanea parte esattamente com’è sul disco.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Dimensione
feedback-crash-time = Ora
# The kind of process that crashed.
feedback-crash-process = Processo
feedback-crash-id = ID dell’arresto anomalo
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Librerie caricate dal processo
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Librerie caricate dal processo · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Le annotazioni dell’arresto anomalo, inviate con l’istantanea come extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Impossibile raggiungere il server dei feedback di { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } non è riuscito a connettersi a feedback.sval.app. Verifica la connessione a Internet e le impostazioni di proxy o firewall, poi invia di nuovo.
feedback-offline-title = Sei offline
feedback-offline-body = Connettiti a Internet, poi invia di nuovo. Il messaggio e le tue scelte sono stati conservati.
feedback-server-title = Il server dei feedback di { -brand-short-name } ha avuto un problema
feedback-server-body = feedback.sval.app ha risposto con l’errore { $status }. Il problema è dal lato di { -brand-short-name }. Riprova tra qualche minuto.
feedback-server-body-no-status = feedback.sval.app non ha risposto. Il problema è dal lato di { -brand-short-name }. Riprova tra qualche minuto.
feedback-rejected-title = Il server dei feedback di { -brand-short-name } non ha accettato la segnalazione
# Under feedback-rejected-title.
feedback-rejected-body = Il server dei feedback ha risposto con l’errore { $status }.
feedback-rejected-body-no-status = Il server dei feedback non ha accettato la segnalazione.
feedback-collect-title = Impossibile preparare la segnalazione
feedback-collect-body = { -brand-short-name } non è riuscito a mettere insieme ciò che viene inviato con il tuo feedback.
feedback-try-again = Riprova

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Versione di { -brand-short-name } e il tuo sistema
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, build { $build }, canale { $channel } · { $rosetta ->
        [true] { $os } su { $arch }, con Rosetta
       *[false] { $os } su { $arch }
    } · { $troubleshoot ->
        [true] in Modalità risoluzione problemi
       *[false] non in Modalità risoluzione problemi
    } · { $locale }
feedback-part-log = Registro degli errori di { -brand-short-name }
feedback-part-log-description = Avvisi ed errori recenti scritti da { -brand-short-name } e dal codice stesso del browser. Nessun indirizzo, percorso di file o nome.
feedback-part-state = Stato di { -brand-short-name }
feedback-part-state-description = Se la sincronizzazione e Crosslink Sync funzionano, le tue impostazioni di protezione, l’ultimo aggiornamento e da quanto tempo { -brand-short-name } è in esecuzione. Il numero di dispositivi, finestre, Workspace, gruppi, Split, schede, pin, Preferiti e agenti associati. Nessun nome, titolo o indirizzo.
feedback-part-system = Memoria, disco e desktop
feedback-part-system-description = La memoria e lo spazio libero su disco di questo dispositivo, arrotondati, e il numero e l’uso di memoria dei processi di { -brand-short-name }. Su Linux, l’ambiente desktop, Wayland o X11, e il pacchetto di { -brand-short-name }.
feedback-part-prefs = Impostazioni del browser che hai modificato
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Il nome e il valore di ogni impostazione che non è più al valore predefinito, come browser.startup.page = 3. Un’impostazione che contiene testo, come la tua pagina iniziale, compare solo come "(changed)".
feedback-part-extensions = Estensioni installate · { $count }
feedback-part-extensions-description = Nome, ID, versione, se ciascuna è attiva e se funziona con { -brand-short-name }. Non i file delle estensioni né le loro impostazioni.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Nome, ID, versione, se ciascuna è attiva e se funziona con { -brand-short-name }. Non i file delle estensioni né le loro impostazioni.
feedback-part-extensions-description-more = { $names } e altre { $more }. Nome, ID, versione, se ciascuna è attiva e se funziona con { -brand-short-name }. Non i file delle estensioni né le loro impostazioni.
feedback-part-graphics = Scheda grafica e driver
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } con { $compositor }, e la versione del driver. Quali funzioni di accelerazione hardware sono disattivate o non funzionano, e dimensioni, frequenza di aggiornamento, ridimensionamento e stato HDR di ogni schermo.
feedback-part-graphics-description-no-gpu = La tua scheda grafica con { $compositor }, e la versione del driver. Quali funzioni di accelerazione hardware sono disattivate o non funzionano, e dimensioni, frequenza di aggiornamento, ridimensionamento e stato HDR di ogni schermo.
feedback-part-graphics-description-no-compositor = { $gpu } con il relativo compositor, e la versione del driver. Quali funzioni di accelerazione hardware sono disattivate o non funzionano, e dimensioni, frequenza di aggiornamento, ridimensionamento e stato HDR di ogni schermo.
feedback-part-graphics-description-unknown = La tua scheda grafica con il relativo compositor, e la versione del driver. Quali funzioni di accelerazione hardware sono disattivate o non funzionano, e dimensioni, frequenza di aggiornamento, ridimensionamento e stato HDR di ogni schermo.
feedback-part-crashes = Elenco degli arresti anomali · { $count }
feedback-part-crashes-description = L’ID e l’ora di ogni arresto anomalo recente. Non le istantanee.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Istantanea dell’arresto anomalo del browser · { $time }
feedback-crash-title-content = Istantanea dell’arresto anomalo di una scheda · { $time }
feedback-crash-title-other = Istantanea dell’arresto anomalo del processo { $process } · { $time }
feedback-crash-description-main = Una copia della memoria del processo principale di { -brand-short-name } e le librerie che aveva caricato.
feedback-crash-description-content = Una copia della memoria della scheda che si è bloccata e le librerie che aveva caricato.
feedback-crash-description-other = Una copia della memoria del processo { $process } che si è bloccato e le librerie che aveva caricato.
# A warning under a crash snapshot's description.
feedback-crash-warning = Può includere parti delle pagine che avevi aperte.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Arresto anomalo · { $time }
feedback-crash-sent-description = Già inviato dalla finestra di dialogo comparsa dopo questo arresto anomalo.
