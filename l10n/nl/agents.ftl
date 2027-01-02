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

agents-ask-allow = Toestaan
agents-ask-deny = Weigeren
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Onthouden voor
agents-ask-site = Agent ‘{ $agent }’ wil { $site } openen.
agents-ask-site-computer = Agent ‘{ $agent }’ wil { $site } openen, een dienst op dit apparaat.
agents-ask-site-network = Agent ‘{ $agent }’ wil { $site } openen, een apparaat op uw lokale netwerk.
agents-ask-allow-all-sites = Alle websites toestaan
agents-ask-downloads = Agent ‘{ $agent }’ wil bestanden downloaden van { $site }.
agents-ask-downloads-always-allow = Downloads altijd toestaan
agents-ask-downloads-always-deny = Downloads altijd weigeren
agents-ask-downloads-always-allow-site = Downloads van { $site } altijd toestaan
agents-ask-downloads-always-deny-site = Downloads van { $site } altijd weigeren
agents-ask-uploads = Agent ‘{ $agent }’ wil bestanden van dit apparaat uploaden naar { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Met Toestaan worden alleen deze bestanden verzonden. Met Altijd toestaan mag { $agent } ook zonder opnieuw te vragen bestanden uit { $folders } naar { $site } verzenden, zoals hieronder gekozen. Voor verborgen bestanden wordt nog steeds gevraagd. Nu vraagt { $agent } om het volgende te verzenden:
agents-ask-uploads-always-allow = Uploads altijd toestaan
agents-ask-uploads-always-deny = Uploads altijd weigeren
agents-ask-uploads-always-allow-site = Uploads naar { $site } altijd toestaan
agents-ask-uploads-always-deny-site = Uploads naar { $site } altijd weigeren
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Altijd toestaan geldt voor
agents-ask-uploads-folder-only = Alleen deze map
agents-ask-uploads-subfolders = Deze map en de mappen erin
agents-ask-devtools = Agent ‘{ $agent }’ wil ontwikkelaarshulpmiddelen gebruiken op { $site }.
agents-ask-devtools-detail = { $agent } kan de consoleberichten en het netwerkverkeer van de pagina’s van { $site } lezen, en scripts op die pagina’s uitvoeren. Consoleberichten, netwerkverkeer en scripts kunnen allemaal bij accountgegevens, aanmeldcodes of wat u typt komen. { -brand-short-name } onthoudt uw antwoord. U kunt uw antwoord wijzigen in Instellingen › Agents.
agents-ask-devtools-detail-site = { $agent } kan de consoleberichten en het netwerkverkeer van de pagina’s van { $site } lezen, en scripts op die pagina’s uitvoeren. Consoleberichten, netwerkverkeer en scripts kunnen allemaal bij accountgegevens, aanmeldcodes of wat u typt komen. { -brand-short-name } onthoudt uw antwoord voor { $site }. U kunt uw antwoord wijzigen in Instellingen › Agents.
agents-ask-markup = Agent ‘{ $agent }’ wil Markup-notities lezen en toevoegen op { $site }.
agents-ask-remove-notes = Agent ‘{ $agent }’ wil Markup-notities verwijderen die de agent niet zelf heeft toegevoegd.
agents-ask-remembered = { -brand-short-name } onthoudt uw antwoord. U kunt uw antwoord wijzigen in Instellingen › Agents.
agents-ask-remembered-site = { -brand-short-name } onthoudt uw antwoord voor { $site }. U kunt uw antwoord wijzigen in Instellingen › Agents.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } heeft een vervangen bestand geblokkeerd
       *[other] { -brand-short-name } heeft vervangen bestanden geblokkeerd
    }
agents-files-replaced =
    { $count ->
        [one] Agent ‘{ $agent }’ vroeg om { $files } te uploaden naar { $site }. Een ander bestand heeft { $files } vervangen nadat { -brand-short-name } de upload had gecontroleerd, dus { -brand-short-name } heeft de vervanging geblokkeerd.
       *[other] Agent ‘{ $agent }’ vroeg om { $files } te uploaden naar { $site }. Andere bestanden hebben { $files } vervangen nadat { -brand-short-name } de upload had gecontroleerd, dus { -brand-short-name } heeft de vervangingen geblokkeerd.
    }
agents-files-replaced-settings = Agentinstellingen
agents-files-replaced-dismiss = Sluiten

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agent ‘{ $agent }’ wil een app openen vanaf { $site }.
agents-ask-app-detail-named = { $site } vraagt om een { $scheme }-koppeling te openen met { $app }. Met Toestaan wordt alleen deze koppeling geopend:
agents-ask-app-detail = { $site } vraagt om een { $scheme }-koppeling te openen in een andere app. Met Toestaan wordt alleen deze koppeling geopend:
agents-ask-app-always-allow = { $scheme }-koppelingen altijd toestaan
agents-ask-app-always-deny = { $scheme }-koppelingen altijd weigeren
agents-ask-app-always-allow-site = { $scheme }-koppelingen van { $site } altijd toestaan
agents-ask-app-always-deny-site = { $scheme }-koppelingen van { $site } altijd weigeren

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
        [one] { $site } biedt agent ‘{ $agent }’ { $count } tool aan: { $tools }. { $agent } de tool laten zien en gebruiken?
       *[other] { $site } biedt agent ‘{ $agent }’ { $count } tools aan: { $tools }. { $agent } de tools laten zien en gebruiken?
    }
agents-ask-tools-more = { $site } biedt agent ‘{ $agent }’ { $count } tools aan: { $tools } en nog { $more }. { $agent } de tools laten zien en gebruiken?
agents-ask-tools-detail = { $site } heeft deze tools en de beschrijvingen ervan geschreven. { -brand-short-name } vraagt nog steeds voordat een tool iets verzendt waarvoor uw instellingen voor { $site } een vraag voorschrijven.
agents-ask-tool-call = Agent ‘{ $agent }’ wil de tool ‘{ $tool }’ van { $site } gebruiken.
agents-ask-tool-call-detail = De eigen code van { $site } voert deze tool uit, en de tool kan alles doen wat uw account op { $site } kan doen. { $site } beschrijft de tool als: { $description }
agents-ask-tool-call-detail-undescribed = De eigen code van { $site } voert deze tool uit, en de tool kan alles doen wat uw account op { $site } kan doen. { $site } beschrijft de tool als: (geen beschrijving)
agents-ask-tool-call-sends = De tool zou verzenden: { $sent }
agents-ask-tool-always-allow = ‘{ $tool }’ altijd toestaan
agents-ask-tool-always-allow-site = ‘{ $tool }’ altijd toestaan op { $site }
agents-ask-tools-always-deny = Tools van deze website altijd weigeren
agents-ask-tools-always-deny-site = Tools van { $site } altijd weigeren

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agent ‘{ $agent }’ staat op het punt het volgende te verzenden:
agents-ask-writes-detail = Door te klikken of te typen in de pagina zijn deze verzoeken verzonden. Toestaan?
agents-ask-writes-detail-late = Een pagina waarin de agent heeft geklikt of getypt, heeft deze verzoeken verzonden nadat de agent klaar was. Toestaan?
# The last line of the list of requests.
agents-ask-writes-more = en nog { $count }
agents-ask-writes-always-allow = Schrijfacties altijd toestaan
agents-ask-writes-always-deny = Schrijfacties altijd weigeren
agents-ask-writes-always-allow-sites = Schrijfacties op { $sites } altijd toestaan
agents-ask-writes-always-deny-sites = Schrijfacties op { $sites } altijd weigeren

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Agent ‘{ $agent }’ koppelen met { -brand-short-name }?
agents-pair-detail = De agent krijgt een apart venster en een aparte Workspace, en kan in de Workspace surfen terwijl u meekijkt.
agents-pair-again = ‘{ $agent }’ was al eerder gekoppeld. Workspaces en toestemmingen uit eerdere sessies blijven behouden.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Geïsoleerd
agents-pair-asked-isolated = { $agent } heeft om een geïsoleerde Workspace gevraagd. De agent begint afgemeld bij elke website.
agents-pair-asked-shared = { $agent } heeft om een gedeelde Workspace gevraagd. De agent kan uw aanmeldingen op elke website gebruiken.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = De agent toch mijn aanmeldingen laten gebruiken
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = De Workspace toch isoleren, zodat de agent afgemeld begint
agents-pair-deny = Weigeren
agents-pair-allow = Koppelen

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Taak: { $task }
agents-pair-fact-client = Client: { $client }
agents-pair-fact-dir = Gestart in: { $dir }
agents-pair-fact-started = Gestart: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } bestuurt deze Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } bestuurt deze Workspace.
agents-overlay-stopped = U hebt { $agent } gestopt
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = U hebt { $agent } gestopt. De agent kan niets doen tot u op Hervatten drukt.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } wacht op u: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Deze pagina wil dat u bevestigt dat u een mens bent. Neem de besturing over om dat te doen.
agents-overlay-take = Besturing overnemen
agents-overlay-take-tooltip = De agent pauzeren en deze Workspace zelf gebruiken. Geef de Workspace terug aan de agent wanneer u klaar bent.
agents-overlay-stop = Agent stoppen
agents-overlay-stop-label = { $agent } stoppen
agents-overlay-stop-tooltip = De agent stoppen en beëindigen waar de agent mee bezig is. De agent kan pas weer iets doen als u op Hervatten drukt.
agents-overlay-resume = Hervatten
agents-overlay-resume-label = { $agent } hervatten
agents-overlay-resume-tooltip = De agent weer in deze Workspace laten werken.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Beleefd zijn: hooguit { $rate } actie per seconde op elke website
       *[other] Beleefd zijn: hooguit { $rate } acties per seconde op elke website
    }
agents-bar-you-control = U bestuurt deze Workspace.
agents-bar-give-back = Workspace teruggeven aan { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = U bestuurt deze Workspace. Workspace teruggeven aan { $agent } staat boven de pagina.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Klikt
agents-did-click = Geklikt
agents-doing-type = Typt
agents-did-type = Getypt
agents-doing-fill-form = Vult een formulier in
agents-did-fill-form = Formulier ingevuld
agents-doing-select-option = Kiest een optie
agents-did-select-option = Optie gekozen
agents-doing-press-keys = Drukt op toetsen
agents-did-press-keys = Op toetsen gedrukt
agents-doing-scroll = Scrolt
agents-did-scroll = Gescrold
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Beantwoordt de pagina
agents-did-answer-dialog = Dialoogvenster beantwoord
agents-doing-upload = Uploadt een bestand
agents-did-upload = Bestand geüpload
agents-doing-read-notes = Leest Markup-notities
agents-did-read-notes = Markup-notities gelezen
agents-doing-add-note = Voegt een Markup-notitie toe
agents-did-add-note = Markup-notitie toegevoegd
agents-doing-reply-note = Beantwoordt een Markup-notitie
agents-did-reply-note = Markup-notitie beantwoord
agents-doing-remove-note = Verwijdert een Markup-notitie
agents-did-remove-note = Markup-notitie verwijderd
agents-doing-list-requests = Leest netwerkverzoeken
agents-did-list-requests = Netwerkverzoeken gelezen
agents-doing-read-request = Leest een netwerkverzoek
agents-did-read-request = Netwerkverzoek gelezen
agents-doing-read-page = Leest de pagina
agents-did-read-page = Pagina gelezen
# The agent takes a screenshot.
agents-doing-screenshot = Bekijkt de pagina
agents-did-screenshot = Pagina bekeken
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Leest een pagina
agents-did-read-new-page = Een pagina gelezen
agents-doing-wait = Wacht op de pagina
agents-did-wait = Op de pagina gewacht
agents-doing-read-console = Leest de console
agents-did-read-console = Console gelezen
agents-doing-run-script = Voert een script uit
agents-did-run-script = Script uitgevoerd
agents-doing-read-styles = Leest stijlen
agents-did-read-styles = Stijlen gelezen
agents-doing-open-tab = Opent een tabblad
agents-did-open-tab = Tabblad geopend
agents-doing-navigate = Gaat naar een pagina
agents-did-navigate = Naar een pagina gegaan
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

agents-access-heading = Agenttoegang
agents-access-switch = AI-agents { -brand-short-name } laten gebruiken
agents-status-off = Geen enkele AI-agent kan verbinding maken met { -brand-short-name }.
agents-status-on = Aan.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Aan. { $count } agent gekoppeld.
       *[other] Aan. { $count } agents gekoppeld.
    }
agents-status-on-none = Aan. Nog geen agents gekoppeld.
agents-problem = Agenttoegang kon niet starten.
agents-problem-file = Agenttoegang kon niet starten: { -brand-short-name } kan de eigen lijst met gekoppelde agents niet lezen.
agents-problem-directory = Agenttoegang kon niet starten: { -brand-short-name } kan de eigen agentsmap niet privé maken.
agents-page-tools-switch = Websites tools laten aanbieden aan agents
agents-page-tools-description = Een website kan AI-agents acties aanbieden, zoals zoeken of iets in de winkelwagen leggen.
agents-page-tools-description-off = Een website kan AI-agents acties aanbieden, zoals zoeken of iets in de winkelwagen leggen. Schakel agenttoegang in om deze instelling te wijzigen.
agents-tailnet-switch = AI-agents op uw tailnet { -brand-short-name } laten gebruiken
agents-tailnet-switch-off = Schakel agenttoegang in om deze instelling te wijzigen.
agents-tailnet-switch-off-kept = { -brand-short-name } bewaart uw Tailscale-aanmelding en -instellingen. Schakel agenttoegang in om deze instelling te wijzigen.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Limieten voor elke agent
agents-polite-rate-label = Snelheidslimiet voor beleefde agents
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Zolang Beleefd zijn is aangevinkt op de overlay van een agent, voert de agent hooguit zo veel acties per seconde uit op één website.
agents-polite-rate-error = Voer een geheel getal van 1 tot en met 100 in.
agents-wait-label = Hoe lang agents op uw antwoord wachten
agents-wait-description = Wanneer een agent vraagt om iets te doen, toont { -brand-short-name } een vraag en wacht de agent zo lang op uw antwoord.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minuut
       *[other] { $count } minuten
    }
agents-wait-hours =
    { $count ->
        [one] { $count } uur
       *[other] { $count } uur
    }
agents-retention-label = Ongebruikte agent-Workspaces verwijderen
agents-retention-description = Wanneer geen enkele sessie de Workspace van een agent zo lang heeft gebruikt, verwijdert { -brand-short-name } de Workspace en de tabbladen in de Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Na { $count } dag
       *[other] Na { $count } dagen
    }
agents-retention-never = Nooit
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = WebDriver de cookies van uw Workspaces laten gebruiken
agents-webdriver-cookies-description = { -brand-short-name } geeft de tabbladen die WebDriver opent een aparte Workspace met aparte cookies. Als deze instelling is ingeschakeld, krijgen WebDriver-scripts uw aanmeldingen.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Niet verbonden.
agents-client-connected = Verbonden.
agents-client-changed = Deze app heeft een vermelding voor { -brand-short-name } die u hebt gewijzigd. Verbinden vervangt de vermelding.
agents-client-moved = Deze app verwijst naar een { -brand-short-name } die is verplaatst. Verbinden werkt de vermelding van de app bij.
agents-client-broken = Deze app verwijst naar een { -brand-short-name } die niet op dit apparaat staat. Repareren laat de app naar deze { -brand-short-name } verwijzen.
agents-client-missing = Niet gevonden op dit apparaat.
agents-client-unreadable = { -brand-short-name } kan de instellingen van deze app niet lezen, en laat de instellingen dus zoals ze zijn.
agents-client-connect = Verbinden
agents-client-connect-label = { $app } verbinden
agents-client-disconnect = Verbinding verbreken
agents-client-disconnect-label = Verbinding met { $app } verbreken
agents-client-fix = Repareren
agents-client-fix-label = { $app } repareren
agents-client-not-changed = { -brand-short-name } kon de instellingen van { $app } niet wijzigen. Gebruik het pad of de JSON hieronder om { -brand-short-name } handmatig toe te voegen.
agents-client-claude-code-connected = Claude Code is verbonden. Start een nieuwe Claude Code-sessie om { -brand-short-name } te gebruiken.
agents-client-claude-code-disconnected = De verbinding met Claude Code is verbroken. Start een nieuwe Claude Code-sessie, zodat Claude Code { -brand-short-name } niet meer gebruikt.
agents-client-claude-desktop-connected = Claude Desktop is verbonden. Sluit Claude Desktop af en open de app opnieuw om { -brand-short-name } te gebruiken.
agents-client-claude-desktop-disconnected = De verbinding met Claude Desktop is verbroken. Sluit Claude Desktop af en open de app opnieuw, zodat Claude Desktop { -brand-short-name } niet meer gebruikt.
agents-client-chatgpt-connected = De ChatGPT-desktopapp en Codex zijn verbonden. Herstart de ChatGPT-app of Codex om { -brand-short-name } te gebruiken.
agents-client-chatgpt-disconnected = De verbinding met de ChatGPT-desktopapp en Codex is verbroken. Herstart de ChatGPT-app en Codex, zodat beide { -brand-short-name } niet meer gebruiken.
agents-client-cursor-connected = Cursor is verbonden. Herstart Cursor om { -brand-short-name } te gebruiken.
agents-client-cursor-disconnected = De verbinding met Cursor is verbroken. Herstart Cursor, zodat Cursor { -brand-short-name } niet meer gebruikt.
agents-client-mistral-connected = Mistral Vibe is verbonden. Start een nieuwe Vibe-sessie om { -brand-short-name } te gebruiken.
agents-client-mistral-disconnected = De verbinding met Mistral Vibe is verbroken. Start een nieuwe Vibe-sessie, zodat Mistral Vibe { -brand-short-name } niet meer gebruikt.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME brengt elk nieuw venster naar voren, dus wanneer een AI-app { -brand-short-name } start, wordt { -brand-short-name } geopend boven het venster waarin u werkt. Voer { $command } uit om { -brand-short-name } achter het venster te houden waarin u werkt.
# Shown on a Copy button once it has copied.
agents-copied = Gekopieerd
agents-copy-failed = Kan niet kopiëren. De tekst is geselecteerd.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Nog geen agents gekoppeld
agents-list-empty-body = Agents die u koppelt, verschijnen in deze lijst.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Deze agent heeft geen websiteregels.
        [one] Deze agent heeft { $count } websiteregel.
       *[other] Deze agent heeft { $count } websiteregels.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Op andere websites staat Pagina’s openen op { $open ->
        [allow] Toestaan
        [deny] Weigeren
       *[ask] Vragen
    } en Wijzigingen aanbrengen op { $changes ->
        [allow] Toestaan
        [deny] Weigeren
       *[ask] Vragen
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Op andere websites staat Pagina’s openen op { $open ->
        [allow] Toestaan
        [deny] Weigeren
       *[ask] Vragen
    }, Wijzigingen aanbrengen op { $changes ->
        [allow] Toestaan
        [deny] Weigeren
       *[ask] Vragen
    } en Websitetools op { $tools ->
        [off] Uit
        [on] Aan
       *[ask] Vragen
    }.
# A link to the agent's page.
agents-row-permissions = Toestemmingen
agents-row-permissions-label = Toestemmingen voor { $agent }
agents-row-unpair = Ontkoppelen
agents-row-unpair-label = { $agent } ontkoppelen
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agents
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Instellingen
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Toestemmingen
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Ontkoppelen
agents-page-unpair-note = Door te ontkoppelen wordt de verbinding met de agent verbroken en worden de toestemmingen van de agent verwijderd.
agents-page-unpair = { $agent } ontkoppelen
agents-unpair-title = { $agent } ontkoppelen?
agents-unpair-body = De verbinding met { $agent } wordt nu verbroken, en { -brand-short-name } verwijdert de toestemmingen van de agent. Om { -brand-short-name } weer te gebruiken, moet de agent opnieuw koppelen.
agents-unpair-ok = Ontkoppelen
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Ook de Workspace van deze agent en de tabbladen van de Workspace verwijderen
       *[other] Ook de { $count } Workspaces van deze agent en de tabbladen van de Workspaces verwijderen
    }
agents-unpaired = { $agent } is ontkoppeld. De verbinding met de agent is gesloten.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Naamloze Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Vragen
agents-setting-allow = Toestaan
agents-setting-deny = Weigeren
agents-every-site = Elke website
agents-every-site-note = Een website met een eigen regel hieronder volgt die regel voor elke instelling die de regel wijzigt.
agents-open-name = Pagina’s openen
agents-open-every-label = Pagina’s openen op elke website
agents-open-every-ask = { -brand-short-name } vraagt het u de eerste keer dat de agent een website opent, en uw antwoord wordt de eigen regel van die website.
agents-open-every-allow = De agent opent en leest de pagina’s van een website zonder te vragen, behalve bij een dienst op dit apparaat of een ander apparaat op uw lokale netwerk.
agents-open-every-deny = De agent kan geen website openen die geen eigen regel heeft.
agents-changes-name = Wijzigingen aanbrengen
agents-changes-every-label = Wijzigingen aanbrengen op elke website
agents-changes-every-ask = { -brand-short-name } vraagt het u voordat de agent een formulier verzendt of een andere wijziging op een website aanbrengt.
agents-changes-every-allow = De agent verzendt formulieren en brengt andere wijzigingen op een website aan zonder te vragen.
agents-changes-every-deny = De agent kan geen formulieren verzenden of andere wijzigingen op een website aanbrengen.
agents-tools-heading = Websitetools
agents-tools-label = Websitetools voor deze agent
agents-tools-off = Uit
agents-tools-ask = Vragen
agents-tools-on = Aan
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Uit: deze agent ziet nooit de tools van een website. { -brand-short-name } bewaart de instellingen per website en de onthouden tools van deze agent.
agents-tools-ask-note = Vragen: { -brand-short-name } vraagt het u vóór elke toolaanroep van deze agent. Een eigen regel van een website hieronder kan de tools van die website toestaan of blokkeren.
agents-tools-on-note = Aan: toolaanroepen volgen het toegangsniveau van de website. Onthouden tools worden zonder vragen uitgevoerd. Een eigen regel van een website hieronder kan de tools van die website toestaan of blokkeren.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Schakel ‘Websites tools laten aanbieden aan agents’ in, zodat deze agent de tools kan gebruiken die websites aanbieden.
agents-tools-hint-go = Naar Instellingen › Agents
agents-notes-heading = Markup-notities
agents-notes-remove-label = Notities verwijderen die de agent niet heeft toegevoegd
agents-notes-remove-what = Of de agent notities mag verwijderen die u, anderen of andere agents hebben toegevoegd.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Websites met eigen regels
agents-rules-add = Website toevoegen
agents-rules-empty-title = Nog geen websiteregels
agents-rules-empty-body = Uw antwoorden op de vragen van { -brand-short-name } verschijnen hier als regels.
agents-rules-search = Websiteregel zoeken
# The name of the choice of which rules the list shows.
agents-rules-filter = Tonen
agents-rules-filter-all = Alle regels
agents-rules-filter-open-allowed = Pagina’s openen toegestaan
agents-rules-filter-open-denied = Pagina’s openen geweigerd
agents-rules-filter-changes-allowed = Wijzigingen aanbrengen toegestaan
agents-rules-filter-changes-denied = Wijzigingen aanbrengen geweigerd
agents-rules-filter-files = Met een regel voor bestanden, ontwikkelaarshulpmiddelen of apps
agents-rules-filter-tools = Websitetools toegestaan
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Geen regels komen overeen met ‘{ $query }’.
agents-rules-none-of-kind = Geen regels van deze soort.
agents-rules-clear = Wissen
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Nog { $count } tonen
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Zojuist toegevoegd
# Opens a rule's settings.
agents-rule-change = Regel wijzigen
agents-rule-label = Regel voor { $site }
agents-rule-remove = Regel verwijderen
agents-rule-remove-label = Regel voor { $site } verwijderen
agents-rule-removed = De regel voor { $site } is verwijderd. Daar geldt nu de standaardinstelling.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = De regel voor { $site } is verwijderd. Daar geldt nu de regel voor { $parent }.
agents-not-saved = { -brand-short-name } kon die wijziging niet opslaan.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = De agent mag { $can }.
agents-rule-summary-cannot = De agent mag het volgende niet: { $cannot }.
agents-rule-summary-both = De agent mag { $can }, maar het volgende niet: { $cannot }.
agents-rule-can-open = pagina’s van de website openen
agents-rule-cannot-open = pagina’s van de website openen
agents-rule-can-changes = wijzigingen aanbrengen
agents-rule-cannot-changes = wijzigingen aanbrengen
agents-rule-can-download = bestanden downloaden
agents-rule-cannot-download = bestanden downloaden
agents-rule-can-upload =
    { $count ->
        [one] uploaden uit { $count } map
       *[other] uploaden uit { $count } mappen
    }
agents-rule-cannot-upload = bestanden uploaden
agents-rule-can-devtools = ontwikkelaarshulpmiddelen gebruiken
agents-rule-cannot-devtools = ontwikkelaarshulpmiddelen gebruiken
agents-rule-can-markup = Markup-notities gebruiken
agents-rule-cannot-markup = Markup-notities gebruiken
agents-rule-can-apps =
    { $count ->
        [one] { $count } andere app openen
       *[other] { $count } andere apps openen
    }
agents-rule-cannot-apps =
    { $count ->
        [one] { $count } andere app openen
       *[other] { $count } andere apps openen
    }
agents-rule-cannot-any-app = andere apps openen
agents-rule-can-tools = de tools van de website gebruiken
agents-rule-cannot-tools = de tools van de website gebruiken
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } onthoudt { $count } van de tools van de website.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Zelfde als elke website ({ $answer ->
        [allow] Toestaan
        [deny] Weigeren
       *[ask] Vragen
    })
agents-rule-open-what = Of de agent de pagina’s van de website mag openen en lezen.
agents-rule-open-label = Pagina’s openen op { $site }
agents-rule-changes-what = Of de agent formulieren mag verzenden en andere wijzigingen op de website mag aanbrengen.
agents-rule-changes-label = Wijzigingen aanbrengen op { $site }
agents-rule-downloads-name = Downloads
agents-rule-downloads-what = Of de agent bestanden van de website op dit apparaat mag opslaan.
agents-rule-downloads-label = Downloads op { $site }
agents-rule-uploads-name = Uploads
agents-rule-uploads-what = Of de agent bestanden van dit apparaat naar de website mag verzenden.
agents-rule-uploads-label = Uploads op { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Toestaan uit { $count } map
       *[other] Toestaan uit { $count } mappen
    }
agents-rule-devtools-name = Ontwikkelaarshulpmiddelen
agents-rule-devtools-what = Of de agent de consoleberichten en het netwerkverkeer van de pagina’s van de website mag lezen, en scripts op die pagina’s mag uitvoeren.
agents-rule-devtools-label = Ontwikkelaarshulpmiddelen op { $site }
agents-rule-markup-name = Markup-notities
agents-rule-markup-what = Of de agent de notities op de pagina’s van de website mag lezen, notities en antwoorden mag toevoegen, taken mag afvinken en de eigen notities van de agent mag verwijderen.
agents-rule-markup-label = Markup-notities op { $site }
agents-rule-apps-name = Apps
agents-rule-apps-what = Of de agent koppelingen van de website in een andere app mag openen, zoals Zoom.
agents-rule-apps-label = Apps op { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } app
       *[other] { $count } apps
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $scheme }-koppelingen van { $site }
agents-rule-tools-name = Websitetools
agents-rule-tools-what = Of de agent de tools mag gebruiken die de website aan agents aanbiedt.
agents-rule-tools-label = Websitetools op { $site }
agents-rule-tools-allowed = Toegestaan
agents-rule-tools-blocked = Geblokkeerd
agents-rule-tools-cannot-open = De agent kan { $site } niet openen, dus { $site } kan de agent geen tools aanbieden.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Tools op { $site } geblokkeerd. { $count } onthouden tool vergeten.
       *[other] Tools op { $site } geblokkeerd. { $count } onthouden tools vergeten.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } onthouden tool op { $site } vergeten.
       *[other] { $count } onthouden tools op { $site } vergeten.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Onthouden tools
agents-remembered-label = Onthouden tools op { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Nog geen. { -brand-short-name } onthoudt een tool wanneer u Altijd toestaan kiest in de vraag over de tool. De vraag verschijnt zolang de instelling Websitetools van deze agent op Aan staat.
agents-remembered-only-on = { -brand-short-name } gebruikt onthouden tools alleen zolang de instelling Websitetools van deze agent op Aan staat.
agents-remembered-remove-label = { $tool } verwijderen van { $site }
agents-remembered-forgot = { $tool } op { $site } is vergeten. { -brand-short-name } vraagt het de volgende keer.
agents-upload-folders-title = Uploadmappen
agents-upload-folders-label = Uploadmappen op { $site }
agents-upload-folder-remove-label = { $path } verwijderen van { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = en de mappen erin
agents-upload-folder-only = alleen deze map
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Alleen deze map
agents-upload-folder-narrow-label = Alleen bestanden rechtstreeks in { $path } toestaan

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Website of adres
agents-add-name = Een websiteregel toevoegen
agents-add-error = Voer een website in zoals ebay.co.uk, of plak een adres.
agents-add-open-label = Pagina’s openen op de nieuwe website
agents-add-open-allow = Pagina’s openen: Toestaan
agents-add-open-deny = Pagina’s openen: Weigeren
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Geldt voor
agents-add-scope-site = Hele website
agents-add-empty = Typ een website, of plak een adres uit het tabblad van de agent.
agents-add-exists = { $name } heeft al een regel.
agents-add-show-rule = De regel tonen
agents-add-covers-host = De regel geldt voor { $name } en elk adres daaronder.
agents-add-covers-suffix = De regel geldt alleen voor { $site }. Elke website onder { $site }, zoals example.{ $site }, heeft eigen regels.
agents-add-covers-site = De regel geldt voor { $site } en elk adres daaronder.
agents-add-covers-site-example = De regel geldt voor { $site } en elk adres daaronder, zoals www.{ $site }.
agents-add-covers-site-unless = De regel geldt voor { $site } en elk adres daaronder, tenzij een adres een eigen regel heeft.
agents-add-covers-site-example-unless = De regel geldt voor { $site } en elk adres daaronder, zoals www.{ $site }, tenzij een adres een eigen regel heeft.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } hoort bij { $site }.
agents-added = { $name } is toegevoegd.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Aan. Verbonden met { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Aan. Verbonden met { $tailnet } als { $login }.
agents-tailnet-connecting = Verbinden met uw tailnet…
agents-tailnet-failed = Het Tailscale-hulpprogramma van { -brand-short-name } kon geen verbinding maken met uw tailnet.
agents-tailnet-sign-in = Aanmelden bij Tailscale
agents-tailnet-sign-in-key = Aanmelden met een auth key-bestand…
agents-tailnet-sign-in-failed = { -brand-short-name } kon geen aanmeldkoppeling van Tailscale krijgen. Probeer het opnieuw.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Kies een auth key-bestand van Tailscale
agents-tailnet-key-failed = { -brand-short-name } kon zich niet aanmelden met de auth key. Probeer het opnieuw.
agents-tailnet-turn-on-failed = Agenttoegang via Tailscale kon niet worden ingeschakeld. Controleer of dit apparaat het Tailscale-hulpprogramma van { -brand-short-name } laat starten wanneer u zich aanmeldt, en probeer het opnieuw.
agents-tailnet-turn-off-failed = { -brand-short-name } kon agenttoegang via Tailscale niet volledig uitschakelen. Probeer het opnieuw.
agents-tailnet-off-title = Agenttoegang via Tailscale uitschakelen?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } verlaat uw tailnet en wist de aanmelding en elke instelling in Tailscale-details: wie verbinding mag maken, wat agents op websites mogen doen, de websites in Geavanceerd en de apps die verbinding hebben gemaakt.
agents-tailnet-off-ok = Uitschakelen en wissen
agents-tailnet-helper-note = Het Tailscale-hulpprogramma van { -brand-short-name } houdt agenttoegang via Tailscale ingeschakeld nadat u { -brand-short-name } afsluit, en start opnieuw wanneer u zich bij dit apparaat aanmeldt.
agents-tailnet-save-failed = { -brand-short-name } kon de wijziging niet opslaan. Probeer het opnieuw.
agents-tailnet-list-not-sent = { -brand-short-name } heeft de wijziging opgeslagen, maar het Tailscale-hulpprogramma van { -brand-short-name } heeft de nieuwe lijst van wie verbinding mag maken niet ontvangen. Probeer het opnieuw.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agents op uw tailnet kunnen { -brand-short-name } op dit adres bereiken:
agents-tailnet-address-label = Tailnet-adres van { -brand-short-name }
agents-tailnet-address-copy-label = Tailnet-adres van { -brand-short-name } kopiëren
agents-tailnet-copy = Kopiëren
agents-tailnet-apps-setup = Installatie-instructies voor AI-apps
agents-tailnet-app-claude-code-note = Voer deze opdracht uit in een terminal.
agents-tailnet-app-cursor-note = Voeg dit toe aan het bestand mcp.json van Cursor.
agents-tailnet-app-codex-note = Voeg dit toe aan het bestand config.toml van Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Andere apps
agents-tailnet-app-other-note = Voeg in een app die alleen lokale MCP-servers uitvoert een server toe die deze opdracht uitvoert.
agents-tailnet-config-label = Configuratie voor { $app }
agents-tailnet-config-copy-label = Configuratie voor { $app } kopiëren

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Wie verbinding mag maken
agents-tailnet-who-people = Apparaten van deze personen
agents-tailnet-who-devices = Plus deze apparaten
agents-tailnet-who-select-all = Alles selecteren
agents-tailnet-who-select-none = Geen
agents-tailnet-who-you = U
agents-tailnet-who-you-login = U ({ $login })
agents-tailnet-who-tag = Apparaten met de tag { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Apparaten met de tag { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Geen
agents-tailnet-picked-none-added = Geen toegevoegd
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } persoon
       *[other] { $count } personen
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tag
       *[other] { $count } tags
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } apparaat
       *[other] { $count } apparaten
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } en { $second }
agents-tailnet-picked-three = { $first }, { $second } en { $third }
agents-tailnet-tag-warning = Elk apparaat met deze tag kan verbinding maken, ook apparaten die later worden toegevoegd.
agents-tailnet-user-warning = De apparaten van deze persoon krijgen dezelfde toegang als uw apparaten.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Wat agents op websites mogen doen
agents-tailnet-access-full = Lezen en handelen
agents-tailnet-access-full-description = Agents kunnen elke website openen die u niet hebt geblokkeerd, en kunnen klikken, typen en formulieren verzenden.
agents-tailnet-access-read-only = Alleen lezen
agents-tailnet-access-read-only-description = Agents kunnen elke website openen die u niet hebt geblokkeerd en de pagina’s van de website lezen, maar nooit klikken, typen of formulieren verzenden.
agents-tailnet-downloads-switch = Agents mogen bestanden downloaden
agents-tailnet-uploads-switch = Agents mogen bestanden uploaden uit een geselecteerde map
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Kies de map waaruit agents bestanden mogen uploaden
agents-tailnet-uploads-folder = Agents mogen bestanden uploaden uit { $folder }.
agents-tailnet-devtools-switch = Agents mogen ontwikkelaarshulpmiddelen gebruiken
agents-tailnet-isolated-switch = Agents werken in een geïsoleerde Workspace
agents-tailnet-isolated-note = Een geïsoleerde Workspace heeft eigen aanmeldingen en cookies, dus agents kunnen uw aanmeldingen en cookies niet gebruiken.
agents-tailnet-combination-warning = Agents handelen op websites met uw aanmeldingen, dus elke pagina die een agent leest, kan de agent ertoe verleiden dingen in uw accounts te doen terwijl niemand meekijkt.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Websites die agents mogen gebruiken
agents-tailnet-sites-use-empty = Agents volgen de bovenstaande instellingen op elke website. Voeg een website toe om de website eigen instellingen te geven.
agents-tailnet-sites-local-note = Voeg het adres van een apparaat toe, zoals 192.168.1.7, om agents een apparaat op uw lokale netwerk te laten bereiken.
agents-tailnet-sites-blocked-heading = Websites die agents niet mogen openen
agents-tailnet-sites-blocked-empty = Er is geen website geblokkeerd.
agents-tailnet-sites-add = Website toevoegen…
agents-tailnet-sites-edit = Bewerken…
agents-tailnet-sites-edit-label = { $site } bewerken
agents-tailnet-sites-remove = Verwijderen
agents-tailnet-sites-remove-label = { $site } verwijderen
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agents mogen { $allowed }.
agents-tailnet-site-summary-none = { $level }. Geen downloads, uploads of ontwikkelaarshulpmiddelen.
agents-tailnet-site-can-download = bestanden downloaden
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = bestanden uploaden uit { $folder }
agents-tailnet-site-can-devtools = ontwikkelaarshulpmiddelen op de website gebruiken
agents-tailnet-dialog-use-title = Websites die agents mogen gebruiken
agents-tailnet-dialog-blocked-title = Websites die agents niet mogen openen
agents-tailnet-dialog-site = Website
agents-tailnet-dialog-site-error = Voer een website in, zoals example.com, of een adres, zoals 192.168.1.7.
agents-tailnet-dialog-access = Toegang
agents-tailnet-dialog-downloads = Downloads
agents-tailnet-dialog-uploads = Uploads
agents-tailnet-dialog-devtools = Ontwikkelaarshulpmiddelen
agents-tailnet-dialog-allow = Toestaan
agents-tailnet-dialog-deny = Weigeren
agents-tailnet-dialog-add = Toevoegen
agents-tailnet-dialog-save = Opslaan
agents-tailnet-dialog-cancel = Annuleren

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Apps die verbinding hebben gemaakt
agents-tailnet-entries-empty = Er heeft nog geen app verbinding gemaakt.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } op { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Stoppen
agents-tailnet-entry-stop-label = { $name } stoppen
agents-tailnet-entry-resume = Hervatten
agents-tailnet-entry-resume-label = { $name } hervatten
agents-tailnet-entry-delete = Workspaces verwijderen
agents-tailnet-entry-delete-label = De Workspaces van { $name } verwijderen
agents-tailnet-delete-title =
    { $count ->
        [one] De Workspace van { $name } verwijderen?
       *[other] De { $count } Workspaces van { $name } verwijderen?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } verwijdert ook elk tabblad in de Workspace.
       *[other] { -brand-short-name } verwijdert ook elk tabblad in de Workspaces.
    }
agents-tailnet-delete-ok = Verwijderen

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Een AI-app verbinden
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Installatie-instructies voor AI-apps
# Connect is the button beside each app in the list.
agents-clients-note = Verbinden voegt { -brand-short-name } toe aan de instellingen van een app, zodat de app { -brand-short-name } kan gebruiken zolang agenttoegang is ingeschakeld.
agents-clients-other-heading = Andere apps
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Voeg in een andere app die lokale MCP-servers uitvoert een server met de naam sval toe die dit bestand uitvoert, of plak deze JSON in de configuratie van de app.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Pad van sval-mcp
agents-clients-copy-path = Kopiëren
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = MCP-configuratie voor { -brand-short-name }
agents-clients-copy-json = JSON kopiëren
agents-paired-heading = Gekoppelde agents
agents-paired-off = Agenttoegang is uitgeschakeld. Schakel agenttoegang in om uw gekoppelde agents te bekijken en te wijzigen. { -brand-short-name } bewaart de koppelingen en toestemmingen van de agents.
agents-paired-loading = Agents laden…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale-details
