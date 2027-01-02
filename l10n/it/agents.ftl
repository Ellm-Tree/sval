# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Consenti
agents-ask-deny = Nega
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Ricorda per
agents-ask-site = L’agente “{ $agent }” vuole aprire { $site }.
agents-ask-site-computer = L’agente “{ $agent }” vuole aprire { $site }, un servizio su questo dispositivo.
agents-ask-site-network = L’agente “{ $agent }” vuole aprire { $site }, un dispositivo sulla tua rete locale.
agents-ask-allow-all-sites = Consenti tutti i siti
agents-ask-downloads = L’agente “{ $agent }” vuole scaricare file da { $site }.
agents-ask-downloads-always-allow = Consenti sempre i download
agents-ask-downloads-always-deny = Nega sempre i download
agents-ask-downloads-always-allow-site = Consenti sempre i download da { $site }
agents-ask-downloads-always-deny-site = Nega sempre i download da { $site }
agents-ask-uploads = L’agente “{ $agent }” vuole caricare file da questo dispositivo su { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Consenti invia solo questi file. Consenti sempre permette inoltre a { $agent } di inviare a { $site } i file di { $folders } senza chiedere di nuovo, come scelto qui sotto. Per i file nascosti viene comunque chiesto. Ora { $agent } chiede di inviare:
agents-ask-uploads-always-allow = Consenti sempre i caricamenti
agents-ask-uploads-always-deny = Nega sempre i caricamenti
agents-ask-uploads-always-allow-site = Consenti sempre i caricamenti su { $site }
agents-ask-uploads-always-deny-site = Nega sempre i caricamenti su { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Consenti sempre vale per
agents-ask-uploads-folder-only = Solo questa cartella
agents-ask-uploads-subfolders = Questa cartella e le cartelle al suo interno
agents-ask-devtools = L’agente “{ $agent }” vuole usare gli strumenti di sviluppo su { $site }.
agents-ask-devtools-detail = { $agent } può leggere i messaggi della console e il traffico di rete delle pagine di { $site }, ed eseguire script su quelle pagine. Messaggi della console, traffico di rete e script possono tutti arrivare ai dati dell’account, ai codici di accesso o a ciò che digiti. { -brand-short-name } ricorda la tua risposta. Puoi cambiare la risposta in Impostazioni › Agenti.
agents-ask-devtools-detail-site = { $agent } può leggere i messaggi della console e il traffico di rete delle pagine di { $site }, ed eseguire script su quelle pagine. Messaggi della console, traffico di rete e script possono tutti arrivare ai dati dell’account, ai codici di accesso o a ciò che digiti. { -brand-short-name } ricorda la tua risposta per { $site }. Puoi cambiare la risposta in Impostazioni › Agenti.
agents-ask-markup = L’agente “{ $agent }” vuole leggere e aggiungere note di Markup su { $site }.
agents-ask-remove-notes = L’agente “{ $agent }” vuole rimuovere note di Markup che non ha aggiunto.
agents-ask-remembered = { -brand-short-name } ricorda la tua risposta. Puoi cambiare la risposta in Impostazioni › Agenti.
agents-ask-remembered-site = { -brand-short-name } ricorda la tua risposta per { $site }. Puoi cambiare la risposta in Impostazioni › Agenti.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } ha bloccato un file sostituito
       *[other] { -brand-short-name } ha bloccato dei file sostituiti
    }
agents-files-replaced =
    { $count ->
        [one] L’agente “{ $agent }” ha chiesto di caricare { $files } su { $site }. Un altro file ha sostituito { $files } dopo che { -brand-short-name } aveva controllato il caricamento, quindi { -brand-short-name } ha bloccato il file sostitutivo.
       *[other] L’agente “{ $agent }” ha chiesto di caricare { $files } su { $site }. Altri file hanno sostituito { $files } dopo che { -brand-short-name } aveva controllato il caricamento, quindi { -brand-short-name } ha bloccato i file sostitutivi.
    }
agents-files-replaced-settings = Impostazioni degli agenti
agents-files-replaced-dismiss = Chiudi

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = L’agente “{ $agent }” vuole aprire un’app da { $site }.
agents-ask-app-detail-named = { $site } chiede di aprire un link { $scheme } con { $app }. Consenti apre solo questo link:
agents-ask-app-detail = { $site } chiede di aprire un link { $scheme } in un’altra app. Consenti apre solo questo link:
agents-ask-app-always-allow = Consenti sempre i link { $scheme }
agents-ask-app-always-deny = Nega sempre i link { $scheme }
agents-ask-app-always-allow-site = Consenti sempre i link { $scheme } da { $site }
agents-ask-app-always-deny-site = Nega sempre i link { $scheme } da { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [one] { $site } offre { $count } strumento all’agente “{ $agent }”: { $tools }. Consentire a { $agent } di vedere e usare lo strumento?
       *[other] { $site } offre { $count } strumenti all’agente “{ $agent }”: { $tools }. Consentire a { $agent } di vedere e usare gli strumenti?
    }
agents-ask-tools-more = { $site } offre { $count } strumenti all’agente “{ $agent }”: { $tools } e altri { $more }. Consentire a { $agent } di vedere e usare gli strumenti?
agents-ask-tools-detail = Questi strumenti e le loro descrizioni sono stati scritti da { $site }. { -brand-short-name } chiede comunque prima che uno strumento invii qualcosa per cui le tue impostazioni per { $site } prevedono una richiesta.
agents-ask-tool-call = L’agente “{ $agent }” vuole usare lo strumento “{ $tool }” di { $site }.
agents-ask-tool-call-detail = Questo strumento viene eseguito dal codice di { $site }, e può fare tutto ciò che può fare il tuo account su { $site }. { $site } descrive lo strumento così: { $description }
agents-ask-tool-call-detail-undescribed = Questo strumento viene eseguito dal codice di { $site }, e può fare tutto ciò che può fare il tuo account su { $site }. { $site } descrive lo strumento così: (nessuna descrizione)
agents-ask-tool-call-sends = Lo strumento invierebbe: { $sent }
agents-ask-tool-always-allow = Consenti sempre “{ $tool }”
agents-ask-tool-always-allow-site = Consenti sempre “{ $tool }” su { $site }
agents-ask-tools-always-deny = Nega sempre gli strumenti di questo sito
agents-ask-tools-always-deny-site = Nega sempre gli strumenti di { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = L’agente “{ $agent }” sta per inviare:
agents-ask-writes-detail = Un clic o una digitazione nella pagina ha inviato queste richieste. Consentirle?
agents-ask-writes-detail-late = Una pagina in cui l’agente ha fatto clic o digitato ha inviato queste richieste dopo che l’agente aveva finito. Consentirle?
# The last line of the list of requests.
agents-ask-writes-more = e altre { $count }
agents-ask-writes-always-allow = Consenti sempre le modifiche
agents-ask-writes-always-deny = Nega sempre le modifiche
agents-ask-writes-always-allow-sites = Consenti sempre le modifiche su { $sites }
agents-ask-writes-always-deny-sites = Nega sempre le modifiche su { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Associare l’agente “{ $agent }” a { -brand-short-name }?
agents-pair-detail = L’agente riceve una finestra e un Workspace separati, e può navigare nel Workspace mentre tu guardi.
agents-pair-again = “{ $agent }” è già stato associato in passato. Workspace e permessi delle sessioni precedenti vengono mantenuti.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Isolato
agents-pair-asked-isolated = { $agent } ha chiesto un Workspace isolato. L’agente parte senza accesso a nessun sito.
agents-pair-asked-shared = { $agent } ha chiesto un Workspace condiviso. L’agente può usare i tuoi accessi su ogni sito.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Lascia invece che l’agente usi i miei accessi
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Isola invece il Workspace, così l’agente parte senza accessi
agents-pair-deny = Nega
agents-pair-allow = Associa

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Attività: { $task }
agents-pair-fact-client = Client: { $client }
agents-pair-fact-dir = Avviato in: { $dir }
agents-pair-fact-started = Avviato: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } controlla questo Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } controlla questo Workspace.
agents-overlay-stopped = Hai fermato { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Hai fermato { $agent }. L’agente non può agire finché non premi Riprendi.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } ti sta aspettando: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Questa pagina vuole che confermi di essere una persona. Prendi il controllo per farlo.
agents-overlay-take = Prendi il controllo
agents-overlay-take-tooltip = Metti in pausa l’agente e usa tu questo Workspace. Quando hai finito, restituisci il Workspace all’agente.
agents-overlay-stop = Ferma agente
agents-overlay-stop-label = Ferma { $agent }
agents-overlay-stop-tooltip = Ferma l’agente e interrompi ciò che sta facendo. L’agente non può più agire finché non premi Riprendi.
agents-overlay-resume = Riprendi
agents-overlay-resume-label = Riprendi { $agent }
agents-overlay-resume-tooltip = Lascia che l’agente agisca di nuovo in questo Workspace.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Modalità cortese: al massimo { $rate } azione al secondo su ogni sito
       *[other] Modalità cortese: al massimo { $rate } azioni al secondo su ogni sito
    }
agents-bar-you-control = Controlli tu questo Workspace.
agents-bar-give-back = Restituisci il Workspace a { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Controlli tu questo Workspace. Il pulsante Restituisci il Workspace a { $agent } è sopra la pagina.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Sta facendo clic
agents-did-click = Ha fatto clic
agents-doing-type = Sta digitando
agents-did-type = Ha digitato
agents-doing-fill-form = Sta compilando un modulo
agents-did-fill-form = Ha compilato un modulo
agents-doing-select-option = Sta scegliendo un’opzione
agents-did-select-option = Ha scelto un’opzione
agents-doing-press-keys = Sta premendo dei tasti
agents-did-press-keys = Ha premuto dei tasti
agents-doing-scroll = Sta scorrendo
agents-did-scroll = Ha scorso la pagina
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Sta rispondendo alla pagina
agents-did-answer-dialog = Ha risposto a una finestra di dialogo
agents-doing-upload = Sta caricando un file
agents-did-upload = Ha caricato un file
agents-doing-read-notes = Sta leggendo le note di Markup
agents-did-read-notes = Ha finito di leggere le note di Markup
agents-doing-add-note = Sta aggiungendo una nota di Markup
agents-did-add-note = Ha aggiunto una nota di Markup
agents-doing-reply-note = Sta rispondendo a una nota di Markup
agents-did-reply-note = Ha risposto a una nota di Markup
agents-doing-remove-note = Sta rimuovendo una nota di Markup
agents-did-remove-note = Ha rimosso una nota di Markup
agents-doing-list-requests = Sta leggendo le richieste di rete
agents-did-list-requests = Ha finito di leggere le richieste di rete
agents-doing-read-request = Sta leggendo una richiesta di rete
agents-did-read-request = Ha finito di leggere una richiesta di rete
agents-doing-read-page = Sta leggendo la pagina
agents-did-read-page = Ha finito di leggere la pagina
# The agent takes a screenshot.
agents-doing-screenshot = Sta guardando la pagina
agents-did-screenshot = Ha guardato la pagina
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Sta leggendo una pagina
agents-did-read-new-page = Ha letto una pagina
agents-doing-wait = Sta aspettando la pagina
agents-did-wait = Ha aspettato la pagina
agents-doing-read-console = Sta leggendo la console
agents-did-read-console = Ha finito di leggere la console
agents-doing-run-script = Sta eseguendo uno script
agents-did-run-script = Ha eseguito uno script
agents-doing-read-styles = Sta leggendo gli stili
agents-did-read-styles = Ha finito di leggere gli stili
agents-doing-open-tab = Sta aprendo una scheda
agents-did-open-tab = Ha aperto una scheda
agents-doing-navigate = Sta andando a una pagina
agents-did-navigate = È andato a una pagina
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Accesso degli agenti
agents-access-switch = Consenti agli agenti IA di usare { -brand-short-name }
agents-status-off = Nessun agente IA può connettersi a { -brand-short-name }.
agents-status-on = Attivo.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Attivo. { $count } agente associato.
       *[other] Attivo. { $count } agenti associati.
    }
agents-status-on-none = Attivo. Ancora nessun agente associato.
agents-problem = Impossibile avviare l’accesso degli agenti.
agents-problem-file = Impossibile avviare l’accesso degli agenti: { -brand-short-name } non riesce a leggere il proprio elenco di agenti associati.
agents-problem-directory = Impossibile avviare l’accesso degli agenti: { -brand-short-name } non riesce a rendere privata la propria cartella degli agenti.
agents-page-tools-switch = Consenti ai siti di offrire strumenti agli agenti
agents-page-tools-description = Un sito può offrire agli agenti IA azioni come la ricerca o l’aggiunta al carrello.
agents-page-tools-description-off = Un sito può offrire agli agenti IA azioni come la ricerca o l’aggiunta al carrello. Attiva l’accesso degli agenti per cambiare questa impostazione.
agents-tailnet-switch = Consenti agli agenti IA sulla tua tailnet di usare { -brand-short-name }
agents-tailnet-switch-off = Attiva l’accesso degli agenti per cambiare questa impostazione.
agents-tailnet-switch-off-kept = { -brand-short-name } conserva il tuo accesso a Tailscale e le impostazioni. Attiva l’accesso degli agenti per cambiare questa impostazione.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Limiti per ogni agente
agents-polite-rate-label = Limite di velocità per gli agenti in modalità cortese
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Finché Modalità cortese è selezionata nel riquadro di un agente, l’agente esegue al massimo questo numero di azioni al secondo su un sito.
agents-polite-rate-error = Inserisci un numero intero da 1 a 100.
agents-wait-label = Per quanto tempo gli agenti aspettano la tua risposta
agents-wait-description = Quando un agente chiede di fare qualcosa, { -brand-short-name } mostra una richiesta e l’agente aspetta la tua risposta per questo tempo.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minuto
       *[other] { $count } minuti
    }
agents-wait-hours =
    { $count ->
        [one] { $count } ora
       *[other] { $count } ore
    }
agents-retention-label = Elimina i Workspace degli agenti non usati
agents-retention-description = Quando nessuna sessione usa il Workspace di un agente per questo tempo, { -brand-short-name } elimina il Workspace e le schede che contiene.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Dopo { $count } giorno
       *[other] Dopo { $count } giorni
    }
agents-retention-never = Mai
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Consenti a WebDriver di usare i cookie dei tuoi Workspace
agents-webdriver-cookies-description = { -brand-short-name } assegna alle schede aperte da WebDriver un Workspace separato con cookie separati. Con questa impostazione attiva, gli script WebDriver ottengono i tuoi accessi.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Non connessa.
agents-client-connected = Connessa.
agents-client-changed = Questa app ha una voce di { -brand-short-name } che hai modificato. Connetti sostituisce la voce.
agents-client-moved = Questa app punta a un { -brand-short-name } che è stato spostato. Connetti aggiorna la voce dell’app.
agents-client-broken = Questa app punta a un { -brand-short-name } che non è su questo dispositivo. Correggi fa puntare l’app a questo { -brand-short-name }.
agents-client-missing = Non trovata su questo dispositivo.
agents-client-unreadable = { -brand-short-name } non riesce a leggere le impostazioni di questa app, quindi le lascia come sono.
agents-client-connect = Connetti
agents-client-connect-label = Connetti { $app }
agents-client-disconnect = Disconnetti
agents-client-disconnect-label = Disconnetti { $app }
agents-client-fix = Correggi
agents-client-fix-label = Correggi { $app }
agents-client-not-changed = { -brand-short-name } non è riuscito a modificare le impostazioni di { $app }. Usa il percorso o il JSON qui sotto per aggiungere { -brand-short-name } a mano.
agents-client-claude-code-connected = Claude Code è connesso. Avvia una nuova sessione di Claude Code per usare { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code è disconnesso. Avvia una nuova sessione di Claude Code perché smetta di usare { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop è connesso. Chiudi e riapri Claude Desktop per usare { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop è disconnesso. Chiudi e riapri Claude Desktop perché smetta di usare { -brand-short-name }.
agents-client-chatgpt-connected = L’app desktop di ChatGPT e Codex sono connessi. Riavvia l’app ChatGPT o Codex per usare { -brand-short-name }.
agents-client-chatgpt-disconnected = L’app desktop di ChatGPT e Codex sono disconnessi. Riavvia l’app ChatGPT e Codex perché entrambi smettano di usare { -brand-short-name }.
agents-client-cursor-connected = Cursor è connesso. Riavvia Cursor per usare { -brand-short-name }.
agents-client-cursor-disconnected = Cursor è disconnesso. Riavvia Cursor perché smetta di usare { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe è connesso. Avvia una nuova sessione di Vibe per usare { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe è disconnesso. Avvia una nuova sessione di Vibe perché smetta di usare { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME porta in primo piano ogni nuova finestra, quindi quando un’app di IA avvia { -brand-short-name }, { -brand-short-name } si apre sopra la finestra in cui ti trovi. Per tenere { -brand-short-name } dietro la finestra in cui ti trovi, esegui { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Copiato
agents-copy-failed = Impossibile copiare. Il testo è selezionato.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Ancora nessun agente associato
agents-list-empty-body = Gli agenti che associ compaiono in questo elenco.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspace.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Questo agente non ha regole dei siti.
        [one] Questo agente ha { $count } regola di un sito.
       *[other] Questo agente ha { $count } regole dei siti.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Sugli altri siti, Aprire pagine è su { $open ->
        [allow] Consenti
        [deny] Nega
       *[ask] Chiedi
    } e Apportare modifiche è su { $changes ->
        [allow] Consenti
        [deny] Nega
       *[ask] Chiedi
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Sugli altri siti, Aprire pagine è su { $open ->
        [allow] Consenti
        [deny] Nega
       *[ask] Chiedi
    }, Apportare modifiche è su { $changes ->
        [allow] Consenti
        [deny] Nega
       *[ask] Chiedi
    } e Strumenti dei siti è su { $tools ->
        [off] Disattivato
        [on] Attivo
       *[ask] Chiedi
    }.
# A link to the agent's page.
agents-row-permissions = Permessi
agents-row-permissions-label = Permessi per { $agent }
agents-row-unpair = Dissocia
agents-row-unpair-label = Dissocia { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agenti
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Impostazioni
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Permessi
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Dissocia
agents-page-unpair-note = La dissociazione disconnette l’agente ed elimina i suoi permessi.
agents-page-unpair = Dissocia { $agent }
agents-unpair-title = Dissociare { $agent }?
agents-unpair-body = { $agent } si disconnette subito, e { -brand-short-name } elimina i permessi dell’agente. Per usare di nuovo { -brand-short-name }, l’agente deve essere associato di nuovo.
agents-unpair-ok = Dissocia
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Elimina anche il Workspace di questo agente e le schede del Workspace
       *[other] Elimina anche i { $count } Workspace di questo agente e le schede dei Workspace
    }
agents-unpaired = Dissociazione di { $agent } completata. La connessione dell’agente è chiusa.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace senza nome

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Chiedi
agents-setting-allow = Consenti
agents-setting-deny = Nega
agents-every-site = Ogni sito
agents-every-site-note = Un sito con una regola propria, qui sotto, segue quella regola per ogni impostazione modificata dalla regola.
agents-open-name = Aprire pagine
agents-open-every-label = Aprire pagine su ogni sito
agents-open-every-ask = { -brand-short-name } ti chiede la prima volta che l’agente apre un sito, e la tua risposta diventa la regola di quel sito.
agents-open-every-allow = L’agente apre e legge le pagine di un sito senza chiedere, tranne un servizio su questo dispositivo o un altro dispositivo sulla tua rete locale.
agents-open-every-deny = L’agente non può aprire un sito che non ha una regola propria.
agents-changes-name = Apportare modifiche
agents-changes-every-label = Apportare modifiche su ogni sito
agents-changes-every-ask = { -brand-short-name } ti chiede prima che l’agente invii un modulo o apporti un’altra modifica su un sito.
agents-changes-every-allow = L’agente invia moduli e apporta altre modifiche su un sito senza chiedere.
agents-changes-every-deny = L’agente non può inviare moduli né apportare altre modifiche su un sito.
agents-tools-heading = Strumenti dei siti
agents-tools-label = Strumenti dei siti per questo agente
agents-tools-off = Disattivato
agents-tools-ask = Chiedi
agents-tools-on = Attivo
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Disattivato: questo agente non vede mai gli strumenti di nessun sito. { -brand-short-name } conserva le impostazioni per sito e gli strumenti ricordati di questo agente.
agents-tools-ask-note = Chiedi: { -brand-short-name } ti chiede prima di ogni chiamata a uno strumento fatta da questo agente. La regola propria di un sito, qui sotto, può consentire o bloccare gli strumenti di quel sito.
agents-tools-on-note = Attivo: le chiamate agli strumenti seguono il livello di accesso del sito. Gli strumenti ricordati vengono eseguiti senza chiedere. La regola propria di un sito, qui sotto, può consentire o bloccare gli strumenti di quel sito.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Attiva “Consenti ai siti di offrire strumenti agli agenti” perché questo agente possa usare gli strumenti offerti dai siti.
agents-tools-hint-go = Vai a Impostazioni › Agenti
agents-notes-heading = Note di Markup
agents-notes-remove-label = Rimuovere note non aggiunte dall’agente
agents-notes-remove-what = Se l’agente può rimuovere le note aggiunte da te, da altre persone o da altri agenti.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Siti con regole proprie
agents-rules-add = Aggiungi sito
agents-rules-empty-title = Ancora nessuna regola dei siti
agents-rules-empty-body = Le tue risposte alle richieste di { -brand-short-name } compaiono qui come regole.
agents-rules-search = Trova una regola di un sito
# The name of the choice of which rules the list shows.
agents-rules-filter = Mostra
agents-rules-filter-all = Tutte le regole
agents-rules-filter-open-allowed = Aprire pagine: consentito
agents-rules-filter-open-denied = Aprire pagine: negato
agents-rules-filter-changes-allowed = Apportare modifiche: consentito
agents-rules-filter-changes-denied = Apportare modifiche: negato
agents-rules-filter-files = Con una regola per file, strumenti di sviluppo o app
agents-rules-filter-tools = Strumenti dei siti: consentiti
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Nessuna regola corrisponde a “{ $query }”.
agents-rules-none-of-kind = Nessuna regola di questo tipo.
agents-rules-clear = Cancella
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Mostra altre { $count }
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Appena aggiunta
# Opens a rule's settings.
agents-rule-change = Modifica regola
agents-rule-label = Regola per { $site }
agents-rule-remove = Rimuovi regola
agents-rule-remove-label = Rimuovi la regola per { $site }
agents-rule-removed = Regola per { $site } rimossa. Ora lì vale l’impostazione predefinita.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Regola per { $site } rimossa. Ora lì vale la regola per { $parent }.
agents-not-saved = { -brand-short-name } non è riuscito a salvare la modifica.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = L’agente può { $can }.
agents-rule-summary-cannot = L’agente non può { $cannot }.
agents-rule-summary-both = L’agente può { $can }, ma non può { $cannot }.
agents-rule-can-open = aprire le pagine del sito
agents-rule-cannot-open = aprire le pagine del sito
agents-rule-can-changes = apportare modifiche
agents-rule-cannot-changes = apportare modifiche
agents-rule-can-download = scaricare file
agents-rule-cannot-download = scaricare file
agents-rule-can-upload =
    { $count ->
        [one] caricare file da { $count } cartella
       *[other] caricare file da { $count } cartelle
    }
agents-rule-cannot-upload = caricare file
agents-rule-can-devtools = usare gli strumenti di sviluppo
agents-rule-cannot-devtools = usare gli strumenti di sviluppo
agents-rule-can-markup = usare le note di Markup
agents-rule-cannot-markup = usare le note di Markup
agents-rule-can-apps =
    { $count ->
        [one] aprire { $count } altra app
       *[other] aprire altre { $count } app
    }
agents-rule-cannot-apps =
    { $count ->
        [one] aprire { $count } altra app
       *[other] aprire altre { $count } app
    }
agents-rule-cannot-any-app = aprire altre app
agents-rule-can-tools = usare gli strumenti del sito
agents-rule-cannot-tools = usare gli strumenti del sito
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } ricorda { $count } degli strumenti del sito.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Come per ogni sito ({ $answer ->
        [allow] Consenti
        [deny] Nega
       *[ask] Chiedi
    })
agents-rule-open-what = Se l’agente può aprire e leggere le pagine del sito.
agents-rule-open-label = Aprire pagine su { $site }
agents-rule-changes-what = Se l’agente può inviare moduli e apportare altre modifiche sul sito.
agents-rule-changes-label = Apportare modifiche su { $site }
agents-rule-downloads-name = Download
agents-rule-downloads-what = Se l’agente può salvare file dal sito su questo dispositivo.
agents-rule-downloads-label = Download su { $site }
agents-rule-uploads-name = Caricamenti
agents-rule-uploads-what = Se l’agente può inviare al sito file da questo dispositivo.
agents-rule-uploads-label = Caricamenti su { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Consenti da { $count } cartella
       *[other] Consenti da { $count } cartelle
    }
agents-rule-devtools-name = Strumenti di sviluppo
agents-rule-devtools-what = Se l’agente può leggere i messaggi della console e il traffico di rete delle pagine del sito, ed eseguire script su quelle pagine.
agents-rule-devtools-label = Strumenti di sviluppo su { $site }
agents-rule-markup-name = Note di Markup
agents-rule-markup-what = Se l’agente può leggere le note sulle pagine del sito, aggiungere note e risposte, segnare le attività come completate e rimuovere le proprie note.
agents-rule-markup-label = Note di Markup su { $site }
agents-rule-apps-name = App
agents-rule-apps-what = Se l’agente può aprire i link del sito in un’altra app, come Zoom.
agents-rule-apps-label = App su { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } app
       *[other] { $count } app
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Link { $scheme } da { $site }
agents-rule-tools-name = Strumenti del sito
agents-rule-tools-what = Se l’agente può usare gli strumenti che il sito offre agli agenti.
agents-rule-tools-label = Strumenti del sito su { $site }
agents-rule-tools-allowed = Consentiti
agents-rule-tools-blocked = Bloccati
agents-rule-tools-cannot-open = L’agente non può aprire { $site }, quindi { $site } non può offrire strumenti all’agente.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Strumenti bloccati su { $site }. { $count } strumento ricordato è stato dimenticato.
       *[other] Strumenti bloccati su { $site }. { $count } strumenti ricordati sono stati dimenticati.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } strumento ricordato su { $site } è stato dimenticato.
       *[other] { $count } strumenti ricordati su { $site } sono stati dimenticati.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Strumenti ricordati
agents-remembered-label = Strumenti ricordati su { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Ancora nessuno. { -brand-short-name } ricorda uno strumento quando scegli Consenti sempre nella relativa richiesta. La richiesta compare finché l’impostazione Strumenti dei siti di questo agente è su Attivo.
agents-remembered-only-on = { -brand-short-name } usa gli strumenti ricordati solo finché l’impostazione Strumenti dei siti di questo agente è su Attivo.
agents-remembered-remove-label = Rimuovi { $tool } da { $site }
agents-remembered-forgot = Lo strumento { $tool } su { $site } è stato dimenticato. La prossima volta { -brand-short-name } chiederà.
agents-upload-folders-title = Cartelle di caricamento
agents-upload-folders-label = Cartelle di caricamento su { $site }
agents-upload-folder-remove-label = Rimuovi { $path } da { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = e le cartelle al suo interno
agents-upload-folder-only = solo questa cartella
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Solo questa cartella
agents-upload-folder-narrow-label = Consenti solo i file direttamente in { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Sito o indirizzo
agents-add-name = Aggiungi una regola per un sito
agents-add-error = Inserisci un sito come ebay.co.uk, oppure incolla un indirizzo.
agents-add-open-label = Aprire pagine sul nuovo sito
agents-add-open-allow = Aprire pagine: Consenti
agents-add-open-deny = Aprire pagine: Nega
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Si applica a
agents-add-scope-site = Tutto il sito
agents-add-empty = Digita un sito, oppure incolla un indirizzo dalla scheda dell’agente.
agents-add-exists = { $name } ha già una regola.
agents-add-show-rule = Mostra la regola
agents-add-covers-host = La regola vale per { $name } e per ogni indirizzo sotto { $name }.
agents-add-covers-suffix = La regola vale solo per { $site }. Ogni sito sotto { $site }, come example.{ $site }, ha regole proprie.
agents-add-covers-site = La regola vale per { $site } e per ogni indirizzo sotto { $site }.
agents-add-covers-site-example = La regola vale per { $site } e per ogni indirizzo sotto { $site }, come www.{ $site }.
agents-add-covers-site-unless = La regola vale per { $site } e per ogni indirizzo sotto { $site }, a meno che un indirizzo non abbia una regola propria.
agents-add-covers-site-example-unless = La regola vale per { $site } e per ogni indirizzo sotto { $site }, come www.{ $site }, a meno che un indirizzo non abbia una regola propria.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } fa parte di { $site }.
agents-added = Aggiunta la regola per { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Attivo. Connesso a { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Attivo. Connesso a { $tailnet } come { $login }.
agents-tailnet-connecting = Connessione alla tua tailnet…
agents-tailnet-failed = Il programma Tailscale di { -brand-short-name } non è riuscito a connettersi alla tua tailnet.
agents-tailnet-sign-in = Accedi a Tailscale
agents-tailnet-sign-in-key = Accedi con un file di chiave di autenticazione…
agents-tailnet-sign-in-failed = { -brand-short-name } non è riuscito a ottenere da Tailscale un link di accesso. Riprova.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Scegli un file di chiave di autenticazione di Tailscale
agents-tailnet-key-failed = { -brand-short-name } non è riuscito ad accedere con la chiave di autenticazione. Riprova.
agents-tailnet-turn-on-failed = Impossibile attivare l’accesso degli agenti tramite Tailscale. Verifica che questo dispositivo consenta al programma Tailscale di { -brand-short-name } di avviarsi quando accedi, poi riprova.
agents-tailnet-turn-off-failed = { -brand-short-name } non è riuscito a disattivare del tutto l’accesso degli agenti tramite Tailscale. Riprova.
agents-tailnet-off-title = Disattivare l’accesso degli agenti tramite Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } lascia la tua tailnet e cancella l’accesso e tutte le impostazioni in Dettagli di Tailscale: chi può connettersi, che cosa possono fare gli agenti sui siti, i siti in Avanzate e le app che si sono connesse.
agents-tailnet-off-ok = Disattiva e cancella
agents-tailnet-helper-note = Il programma Tailscale di { -brand-short-name } mantiene attivo l’accesso degli agenti tramite Tailscale dopo la chiusura di { -brand-short-name } e si riavvia quando accedi a questo dispositivo.
agents-tailnet-save-failed = { -brand-short-name } non è riuscito a salvare la modifica. Riprova.
agents-tailnet-list-not-sent = { -brand-short-name } ha salvato la modifica, ma il programma Tailscale di { -brand-short-name } non ha ricevuto il nuovo elenco di chi può connettersi. Riprova.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Gli agenti sulla tua tailnet possono raggiungere { -brand-short-name } a questo indirizzo:
agents-tailnet-address-label = Indirizzo di { -brand-short-name } nella tailnet
agents-tailnet-address-copy-label = Copia l’indirizzo di { -brand-short-name } nella tailnet
agents-tailnet-copy = Copia
agents-tailnet-apps-setup = Istruzioni di configurazione per le app di IA
agents-tailnet-app-claude-code-note = Esegui questo comando in un terminale.
agents-tailnet-app-cursor-note = Aggiungi questo al file mcp.json di Cursor.
agents-tailnet-app-codex-note = Aggiungi questo al file config.toml di Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Altre app
agents-tailnet-app-other-note = In un’app che esegue solo server MCP locali, aggiungi un server che esegue questo comando.
agents-tailnet-config-label = Configurazione per { $app }
agents-tailnet-config-copy-label = Copia la configurazione per { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Chi può connettersi
agents-tailnet-who-people = Dispositivi di queste persone
agents-tailnet-who-devices = Più questi dispositivi
agents-tailnet-who-select-all = Seleziona tutto
agents-tailnet-who-select-none = Nessuno
agents-tailnet-who-you = Tu
agents-tailnet-who-you-login = Tu ({ $login })
agents-tailnet-who-tag = Dispositivi con il tag { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Dispositivi con il tag { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Nessuno
agents-tailnet-picked-none-added = Nessuno aggiunto
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } persona
       *[other] { $count } persone
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tag
       *[other] { $count } tag
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } dispositivo
       *[other] { $count } dispositivi
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } e { $second }
agents-tailnet-picked-three = { $first }, { $second } e { $third }
agents-tailnet-tag-warning = Qualsiasi dispositivo con questo tag può connettersi, compresi i dispositivi aggiunti in seguito.
agents-tailnet-user-warning = I dispositivi di questa persona ottengono lo stesso accesso dei tuoi dispositivi.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Che cosa possono fare gli agenti sui siti
agents-tailnet-access-full = Leggere e agire
agents-tailnet-access-full-description = Gli agenti possono aprire qualsiasi sito che non hai bloccato, e fare clic, digitare e inviare moduli.
agents-tailnet-access-read-only = Solo leggere
agents-tailnet-access-read-only-description = Gli agenti possono aprire qualsiasi sito che non hai bloccato e leggerne le pagine, ma non possono mai fare clic, digitare o inviare moduli.
agents-tailnet-downloads-switch = Gli agenti possono scaricare file
agents-tailnet-uploads-switch = Gli agenti possono caricare file da una cartella selezionata
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Scegli la cartella da cui gli agenti possono caricare file
agents-tailnet-uploads-folder = Gli agenti possono caricare file da { $folder }.
agents-tailnet-devtools-switch = Gli agenti possono usare gli strumenti di sviluppo
agents-tailnet-isolated-switch = Gli agenti lavorano in un Workspace isolato
agents-tailnet-isolated-note = Un Workspace isolato ha accessi e cookie propri, quindi gli agenti non possono usare i tuoi.
agents-tailnet-combination-warning = Gli agenti agiscono sui siti con i tuoi accessi, quindi qualsiasi pagina letta da un agente potrebbe indurlo con l’inganno a fare cose nei tuoi account mentre nessuno sta guardando.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Siti che gli agenti possono usare
agents-tailnet-sites-use-empty = Gli agenti seguono le impostazioni qui sopra su ogni sito. Aggiungi un sito per dargli impostazioni proprie.
agents-tailnet-sites-local-note = Per consentire agli agenti di raggiungere un dispositivo sulla tua rete locale, aggiungi l’indirizzo del dispositivo, come 192.168.1.7.
agents-tailnet-sites-blocked-heading = Siti che gli agenti non possono aprire
agents-tailnet-sites-blocked-empty = Nessun sito è bloccato.
agents-tailnet-sites-add = Aggiungi sito…
agents-tailnet-sites-edit = Modifica…
agents-tailnet-sites-edit-label = Modifica { $site }
agents-tailnet-sites-remove = Rimuovi
agents-tailnet-sites-remove-label = Rimuovi { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Gli agenti possono { $allowed }.
agents-tailnet-site-summary-none = { $level }. Niente download, caricamenti o strumenti di sviluppo.
agents-tailnet-site-can-download = scaricare file
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = caricare file da { $folder }
agents-tailnet-site-can-devtools = usare gli strumenti di sviluppo sul sito
agents-tailnet-dialog-use-title = Siti che gli agenti possono usare
agents-tailnet-dialog-blocked-title = Siti che gli agenti non possono aprire
agents-tailnet-dialog-site = Sito
agents-tailnet-dialog-site-error = Inserisci un sito, come example.com, o un indirizzo, come 192.168.1.7.
agents-tailnet-dialog-access = Accesso
agents-tailnet-dialog-downloads = Download
agents-tailnet-dialog-uploads = Caricamenti
agents-tailnet-dialog-devtools = Strumenti di sviluppo
agents-tailnet-dialog-allow = Consenti
agents-tailnet-dialog-deny = Nega
agents-tailnet-dialog-add = Aggiungi
agents-tailnet-dialog-save = Salva
agents-tailnet-dialog-cancel = Annulla

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = App che si sono connesse
agents-tailnet-entries-empty = Ancora nessuna app si è connessa.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } su { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspace
    }
agents-tailnet-entry-stop = Ferma
agents-tailnet-entry-stop-label = Ferma { $name }
agents-tailnet-entry-resume = Riprendi
agents-tailnet-entry-resume-label = Riprendi { $name }
agents-tailnet-entry-delete = Elimina Workspace
agents-tailnet-entry-delete-label = Elimina i Workspace di { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Eliminare il Workspace di { $name }?
       *[other] Eliminare i { $count } Workspace di { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } elimina anche tutte le schede del Workspace.
       *[other] { -brand-short-name } elimina anche tutte le schede dei Workspace.
    }
agents-tailnet-delete-ok = Elimina

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Connetti un’app di IA
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Istruzioni di configurazione per le app di IA
# Connect is the button beside each app in the list.
agents-clients-note = Connetti aggiunge { -brand-short-name } alle impostazioni di un’app, così l’app può usare { -brand-short-name } finché l’accesso degli agenti è attivo.
agents-clients-other-heading = Altre app
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = In un’altra app che esegue server MCP locali, aggiungi un server chiamato sval che esegue questo file, oppure incolla questo JSON nella configurazione dell’app.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Percorso di sval-mcp
agents-clients-copy-path = Copia
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Configurazione MCP per { -brand-short-name }
agents-clients-copy-json = Copia JSON
agents-paired-heading = Agenti associati
agents-paired-off = L’accesso degli agenti è disattivato. Attiva l’accesso degli agenti per vedere e modificare i tuoi agenti associati. { -brand-short-name } conserva le associazioni e i permessi degli agenti.
agents-paired-loading = Caricamento degli agenti…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Dettagli di Tailscale
