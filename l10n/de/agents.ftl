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

agents-ask-allow = Erlauben
agents-ask-deny = Ablehnen
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Merken für
agents-ask-site = Agent „{ $agent }“ möchte { $site } öffnen.
agents-ask-site-computer = Agent „{ $agent }“ möchte { $site } öffnen, einen Dienst auf diesem Gerät.
agents-ask-site-network = Agent „{ $agent }“ möchte { $site } öffnen, ein Gerät in Ihrem lokalen Netzwerk.
agents-ask-allow-all-sites = Alle Websites erlauben
agents-ask-downloads = Agent „{ $agent }“ möchte Dateien von { $site } herunterladen.
agents-ask-downloads-always-allow = Downloads immer erlauben
agents-ask-downloads-always-deny = Downloads immer ablehnen
agents-ask-downloads-always-allow-site = Downloads von { $site } immer erlauben
agents-ask-downloads-always-deny-site = Downloads von { $site } immer ablehnen
agents-ask-uploads = Agent „{ $agent }“ möchte Dateien von diesem Gerät auf { $site } hochladen.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = „Erlauben“ sendet nur diese Dateien. Mit „Immer erlauben“ darf { $agent } außerdem ohne weitere Nachfrage Dateien aus { $folders } an { $site } senden, wie unten gewählt. Bei versteckten Dateien wird weiterhin gefragt. Jetzt möchte { $agent } Folgendes senden:
agents-ask-uploads-always-allow = Uploads immer erlauben
agents-ask-uploads-always-deny = Uploads immer ablehnen
agents-ask-uploads-always-allow-site = Uploads auf { $site } immer erlauben
agents-ask-uploads-always-deny-site = Uploads auf { $site } immer ablehnen
# The name of the choice between the two answers below.
agents-ask-uploads-covers = „Immer erlauben“ gilt für
agents-ask-uploads-folder-only = Nur diesen Ordner
agents-ask-uploads-subfolders = Diesen Ordner und die Ordner darin
agents-ask-devtools = Agent „{ $agent }“ möchte auf { $site } Entwicklerwerkzeuge verwenden.
agents-ask-devtools-detail = { $agent } kann die Konsolenmeldungen und den Netzwerkverkehr der Seiten von { $site } lesen und auf diesen Seiten Skripte ausführen. Konsolenmeldungen, Netzwerkverkehr und Skripte können an Kontodaten, Anmeldecodes und Ihre Eingaben gelangen. { -brand-short-name } merkt sich Ihre Antwort. Sie können die Antwort unter Einstellungen › Agenten ändern.
agents-ask-devtools-detail-site = { $agent } kann die Konsolenmeldungen und den Netzwerkverkehr der Seiten von { $site } lesen und auf diesen Seiten Skripte ausführen. Konsolenmeldungen, Netzwerkverkehr und Skripte können an Kontodaten, Anmeldecodes und Ihre Eingaben gelangen. { -brand-short-name } merkt sich Ihre Antwort für { $site }. Sie können die Antwort unter Einstellungen › Agenten ändern.
agents-ask-markup = Agent „{ $agent }“ möchte auf { $site } Markup-Notizen lesen und hinzufügen.
agents-ask-remove-notes = Agent „{ $agent }“ möchte Markup-Notizen entfernen, die der Agent nicht hinzugefügt hat.
agents-ask-remembered = { -brand-short-name } merkt sich Ihre Antwort. Sie können die Antwort unter Einstellungen › Agenten ändern.
agents-ask-remembered-site = { -brand-short-name } merkt sich Ihre Antwort für { $site }. Sie können die Antwort unter Einstellungen › Agenten ändern.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } hat eine ausgetauschte Datei blockiert
       *[other] { -brand-short-name } hat ausgetauschte Dateien blockiert
    }
agents-files-replaced =
    { $count ->
        [one] Agent „{ $agent }“ wollte { $files } auf { $site } hochladen. Nachdem { -brand-short-name } den Upload geprüft hatte, wurde { $files } durch eine andere Datei ersetzt. { -brand-short-name } hat die ersetzte Datei deshalb blockiert.
       *[other] Agent „{ $agent }“ wollte { $files } auf { $site } hochladen. Nachdem { -brand-short-name } den Upload geprüft hatte, wurden { $files } durch andere Dateien ersetzt. { -brand-short-name } hat die ersetzten Dateien deshalb blockiert.
    }
agents-files-replaced-settings = Agenten-Einstellungen
agents-files-replaced-dismiss = Schließen

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agent „{ $agent }“ möchte von { $site } aus eine App öffnen.
agents-ask-app-detail-named = { $site } möchte einen { $scheme }-Link mit { $app } öffnen. „Erlauben“ öffnet nur diesen Link:
agents-ask-app-detail = { $site } möchte einen { $scheme }-Link in einer anderen App öffnen. „Erlauben“ öffnet nur diesen Link:
agents-ask-app-always-allow = { $scheme }-Links immer erlauben
agents-ask-app-always-deny = { $scheme }-Links immer ablehnen
agents-ask-app-always-allow-site = { $scheme }-Links von { $site } immer erlauben
agents-ask-app-always-deny-site = { $scheme }-Links von { $site } immer ablehnen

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
        [one] { $site } bietet dem Agenten „{ $agent }“ { $count } Tool an: { $tools }. Darf { $agent } das Tool sehen und verwenden?
       *[other] { $site } bietet dem Agenten „{ $agent }“ { $count } Tools an: { $tools }. Darf { $agent } die Tools sehen und verwenden?
    }
agents-ask-tools-more = { $site } bietet dem Agenten „{ $agent }“ { $count } Tools an: { $tools } und { $more } weitere. Darf { $agent } die Tools sehen und verwenden?
agents-ask-tools-detail = { $site } hat diese Tools und die Beschreibungen der Tools verfasst. { -brand-short-name } fragt weiterhin, bevor ein Tool etwas sendet, für das Ihre Einstellungen für { $site } eine Nachfrage vorsehen.
agents-ask-tool-call = Agent „{ $agent }“ möchte das Tool „{ $tool }“ von { $site } verwenden.
agents-ask-tool-call-detail = Der eigene Code von { $site } führt dieses Tool aus, und das Tool kann alles tun, was Ihr Konto auf { $site } tun kann. { $site } beschreibt das Tool so: { $description }
agents-ask-tool-call-detail-undescribed = Der eigene Code von { $site } führt dieses Tool aus, und das Tool kann alles tun, was Ihr Konto auf { $site } tun kann. { $site } beschreibt das Tool so: (keine Beschreibung)
agents-ask-tool-call-sends = Das Tool würde senden: { $sent }
agents-ask-tool-always-allow = „{ $tool }“ immer erlauben
agents-ask-tool-always-allow-site = „{ $tool }“ auf { $site } immer erlauben
agents-ask-tools-always-deny = Tools dieser Website immer ablehnen
agents-ask-tools-always-deny-site = Tools von { $site } immer ablehnen

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agent „{ $agent }“ ist dabei, Folgendes zu senden:
agents-ask-writes-detail = Das Klicken oder Tippen auf der Seite hat diese Anfragen ausgelöst. Anfragen erlauben?
agents-ask-writes-detail-late = Eine Seite, auf der der Agent geklickt oder getippt hat, hat diese Anfragen ausgelöst, nachdem der Agent fertig war. Anfragen erlauben?
# The last line of the list of requests.
agents-ask-writes-more = und { $count } weitere
agents-ask-writes-always-allow = Änderungen immer erlauben
agents-ask-writes-always-deny = Änderungen immer ablehnen
agents-ask-writes-always-allow-sites = Änderungen auf { $sites } immer erlauben
agents-ask-writes-always-deny-sites = Änderungen auf { $sites } immer ablehnen

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Agent „{ $agent }“ mit { -brand-short-name } koppeln?
agents-pair-detail = Der Agent erhält ein eigenes Fenster und einen eigenen Workspace und kann in diesem Workspace surfen, während Sie zusehen.
agents-pair-again = „{ $agent }“ war schon einmal gekoppelt. Workspaces und Berechtigungen aus früheren Sitzungen bleiben erhalten.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Isoliert
agents-pair-asked-isolated = { $agent } hat um einen isolierten Workspace gebeten. Der Agent ist anfangs auf keiner Website angemeldet.
agents-pair-asked-shared = { $agent } hat um einen gemeinsam genutzten Workspace gebeten. Der Agent kann Ihre Anmeldungen auf jeder Website verwenden.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Den Agenten stattdessen meine Anmeldungen verwenden lassen
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Den Workspace stattdessen isolieren, sodass der Agent abgemeldet startet
agents-pair-deny = Ablehnen
agents-pair-allow = Koppeln

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Aufgabe: { $task }
agents-pair-fact-client = Client: { $client }
agents-pair-fact-dir = Gestartet in: { $dir }
agents-pair-fact-started = Gestartet: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } steuert diesen Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } steuert diesen Workspace.
agents-overlay-stopped = Sie haben { $agent } gestoppt
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Sie haben { $agent } gestoppt. Der Agent kann erst wieder handeln, wenn Sie „Fortsetzen“ drücken.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } wartet auf Sie: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Diese Seite möchte, dass Sie bestätigen, dass Sie ein Mensch sind. Übernehmen Sie dazu die Steuerung.
agents-overlay-take = Steuerung übernehmen
agents-overlay-take-tooltip = Den Agenten anhalten und diesen Workspace selbst verwenden. Geben Sie den Workspace dem Agenten zurück, wenn Sie fertig sind.
agents-overlay-stop = Agenten stoppen
agents-overlay-stop-label = { $agent } stoppen
agents-overlay-stop-tooltip = Den Agenten stoppen und die laufende Aktion beenden. Der Agent kann erst wieder handeln, wenn Sie „Fortsetzen“ drücken.
agents-overlay-resume = Fortsetzen
agents-overlay-resume-label = { $agent } fortsetzen
agents-overlay-resume-tooltip = Den Agenten in diesem Workspace wieder handeln lassen.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Rücksichtsvoll sein: höchstens { $rate } Aktion pro Sekunde auf jeder Website
       *[other] Rücksichtsvoll sein: höchstens { $rate } Aktionen pro Sekunde auf jeder Website
    }
agents-bar-you-control = Sie steuern diesen Workspace.
agents-bar-give-back = Workspace an { $agent } zurückgeben
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Sie steuern diesen Workspace. „Workspace an { $agent } zurückgeben“ befindet sich über der Seite.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Klickt
agents-did-click = Hat geklickt
agents-doing-type = Tippt
agents-did-type = Hat getippt
agents-doing-fill-form = Füllt ein Formular aus
agents-did-fill-form = Hat ein Formular ausgefüllt
agents-doing-select-option = Wählt eine Option
agents-did-select-option = Hat eine Option gewählt
agents-doing-press-keys = Drückt Tasten
agents-did-press-keys = Hat Tasten gedrückt
agents-doing-scroll = Scrollt
agents-did-scroll = Hat gescrollt
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Antwortet der Seite
agents-did-answer-dialog = Hat einen Dialog beantwortet
agents-doing-upload = Lädt eine Datei hoch
agents-did-upload = Hat eine Datei hochgeladen
agents-doing-read-notes = Liest Markup-Notizen
agents-did-read-notes = Hat Markup-Notizen gelesen
agents-doing-add-note = Fügt eine Markup-Notiz hinzu
agents-did-add-note = Hat eine Markup-Notiz hinzugefügt
agents-doing-reply-note = Antwortet auf eine Markup-Notiz
agents-did-reply-note = Hat auf eine Markup-Notiz geantwortet
agents-doing-remove-note = Entfernt eine Markup-Notiz
agents-did-remove-note = Hat eine Markup-Notiz entfernt
agents-doing-list-requests = Liest Netzwerkanfragen
agents-did-list-requests = Hat Netzwerkanfragen gelesen
agents-doing-read-request = Liest eine Netzwerkanfrage
agents-did-read-request = Hat eine Netzwerkanfrage gelesen
agents-doing-read-page = Liest die Seite
agents-did-read-page = Hat die Seite gelesen
# The agent takes a screenshot.
agents-doing-screenshot = Sieht sich die Seite an
agents-did-screenshot = Hat sich die Seite angesehen
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Liest eine Seite
agents-did-read-new-page = Hat eine Seite gelesen
agents-doing-wait = Wartet auf die Seite
agents-did-wait = Hat auf die Seite gewartet
agents-doing-read-console = Liest die Konsole
agents-did-read-console = Hat die Konsole gelesen
agents-doing-run-script = Führt ein Skript aus
agents-did-run-script = Hat ein Skript ausgeführt
agents-doing-read-styles = Liest Stile
agents-did-read-styles = Hat Stile gelesen
agents-doing-open-tab = Öffnet einen Tab
agents-did-open-tab = Hat einen Tab geöffnet
agents-doing-navigate = Ruft eine Seite auf
agents-did-navigate = Hat eine Seite aufgerufen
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

agents-access-heading = Agentenzugriff
agents-access-switch = KI-Agenten die Verwendung von { -brand-short-name } erlauben
agents-status-off = Kein KI-Agent kann sich mit { -brand-short-name } verbinden.
agents-status-on = Aktiviert.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Aktiviert. { $count } Agent gekoppelt.
       *[other] Aktiviert. { $count } Agenten gekoppelt.
    }
agents-status-on-none = Aktiviert. Noch keine Agenten gekoppelt.
agents-problem = Der Agentenzugriff konnte nicht gestartet werden.
agents-problem-file = Der Agentenzugriff konnte nicht gestartet werden: { -brand-short-name } kann die Liste der gekoppelten Agenten nicht lesen.
agents-problem-directory = Der Agentenzugriff konnte nicht gestartet werden: { -brand-short-name } kann den Ordner für Agenten nicht privat machen.
agents-page-tools-switch = Websites erlauben, Agenten Tools anzubieten
agents-page-tools-description = Eine Website kann KI-Agenten Aktionen wie „Suchen“ oder „In den Warenkorb“ anbieten.
agents-page-tools-description-off = Eine Website kann KI-Agenten Aktionen wie „Suchen“ oder „In den Warenkorb“ anbieten. Aktivieren Sie den Agentenzugriff, um diese Einstellung zu ändern.
agents-tailnet-switch = KI-Agenten in Ihrem Tailnet die Verwendung von { -brand-short-name } erlauben
agents-tailnet-switch-off = Aktivieren Sie den Agentenzugriff, um diese Einstellung zu ändern.
agents-tailnet-switch-off-kept = { -brand-short-name } behält Ihre Tailscale-Anmeldung und Ihre Einstellungen. Aktivieren Sie den Agentenzugriff, um diese Einstellung zu ändern.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Grenzen für jeden Agenten
agents-polite-rate-label = Tempolimit für rücksichtsvolle Agenten
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Solange „Rücksichtsvoll sein“ auf dem Overlay eines Agenten aktiviert ist, führt der Agent auf einer Website höchstens so viele Aktionen pro Sekunde aus.
agents-polite-rate-error = Geben Sie eine ganze Zahl von 1 bis 100 ein.
agents-wait-label = Wie lange Agenten auf Ihre Antwort warten
agents-wait-description = Wenn ein Agent etwas tun möchte, zeigt { -brand-short-name } eine Abfrage an, und der Agent wartet so lange auf Ihre Antwort.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } Minute
       *[other] { $count } Minuten
    }
agents-wait-hours =
    { $count ->
        [one] { $count } Stunde
       *[other] { $count } Stunden
    }
agents-retention-label = Ungenutzte Agenten-Workspaces löschen
agents-retention-description = Wenn so lange keine Sitzung den Workspace eines Agenten verwendet hat, löscht { -brand-short-name } den Workspace und die Tabs im Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Nach { $count } Tag
       *[other] Nach { $count } Tagen
    }
agents-retention-never = Nie
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = WebDriver die Cookies Ihrer Workspaces verwenden lassen
agents-webdriver-cookies-description = { -brand-short-name } gibt den Tabs, die WebDriver öffnet, einen separaten Workspace mit separaten Cookies. Ist diese Einstellung aktiviert, erhalten WebDriver-Skripte Ihre Anmeldungen.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Nicht verbunden.
agents-client-connected = Verbunden.
agents-client-changed = Diese App hat einen { -brand-short-name }-Eintrag, den Sie geändert haben. „Verbinden“ ersetzt den Eintrag.
agents-client-moved = Diese App verweist auf eine Kopie von { -brand-short-name }, die verschoben wurde. „Verbinden“ aktualisiert den Eintrag der App.
agents-client-broken = Diese App verweist auf eine Kopie von { -brand-short-name }, die nicht auf diesem Gerät ist. „Reparieren“ lässt die App auf dieses { -brand-short-name } verweisen.
agents-client-missing = Auf diesem Gerät nicht gefunden.
agents-client-unreadable = { -brand-short-name } kann die Einstellungen dieser App nicht lesen und lässt die Einstellungen unverändert.
agents-client-connect = Verbinden
agents-client-connect-label = { $app } verbinden
agents-client-disconnect = Trennen
agents-client-disconnect-label = { $app } trennen
agents-client-fix = Reparieren
agents-client-fix-label = { $app } reparieren
agents-client-not-changed = { -brand-short-name } konnte die Einstellungen von { $app } nicht ändern. Fügen Sie { -brand-short-name } mit dem Pfad oder dem JSON unten von Hand hinzu.
agents-client-claude-code-connected = Claude Code ist verbunden. Starten Sie eine neue Claude-Code-Sitzung, um { -brand-short-name } zu verwenden.
agents-client-claude-code-disconnected = Claude Code ist getrennt. Starten Sie eine neue Claude-Code-Sitzung, damit Claude Code { -brand-short-name } nicht mehr verwendet.
agents-client-claude-desktop-connected = Claude Desktop ist verbunden. Beenden Sie Claude Desktop und öffnen Sie Claude Desktop erneut, um { -brand-short-name } zu verwenden.
agents-client-claude-desktop-disconnected = Claude Desktop ist getrennt. Beenden Sie Claude Desktop und öffnen Sie Claude Desktop erneut, damit Claude Desktop { -brand-short-name } nicht mehr verwendet.
agents-client-chatgpt-connected = Die ChatGPT-Desktop-App und Codex sind verbunden. Starten Sie die ChatGPT-App oder Codex neu, um { -brand-short-name } zu verwenden.
agents-client-chatgpt-disconnected = Die ChatGPT-Desktop-App und Codex sind getrennt. Starten Sie die ChatGPT-App und Codex neu, damit beide { -brand-short-name } nicht mehr verwenden.
agents-client-cursor-connected = Cursor ist verbunden. Starten Sie Cursor neu, um { -brand-short-name } zu verwenden.
agents-client-cursor-disconnected = Cursor ist getrennt. Starten Sie Cursor neu, damit Cursor { -brand-short-name } nicht mehr verwendet.
agents-client-mistral-connected = Mistral Vibe ist verbunden. Starten Sie eine neue Vibe-Sitzung, um { -brand-short-name } zu verwenden.
agents-client-mistral-disconnected = Mistral Vibe ist getrennt. Starten Sie eine neue Vibe-Sitzung, damit Mistral Vibe { -brand-short-name } nicht mehr verwendet.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME holt jedes neue Fenster in den Vordergrund. Wenn eine KI-App { -brand-short-name } startet, öffnet sich { -brand-short-name } deshalb über dem Fenster, in dem Sie gerade arbeiten. Damit { -brand-short-name } hinter diesem Fenster bleibt, führen Sie { $command } aus.
# Shown on a Copy button once it has copied.
agents-copied = Kopiert
agents-copy-failed = Kopieren nicht möglich. Der Text ist ausgewählt.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Noch keine Agenten gekoppelt
agents-list-empty-body = Agenten, die Sie koppeln, erscheinen in dieser Liste.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Dieser Agent hat keine Website-Regeln.
        [one] Dieser Agent hat { $count } Website-Regel.
       *[other] Dieser Agent hat { $count } Website-Regeln.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Auf anderen Websites steht „Seiten öffnen“ auf „{ $open ->
        [allow] Erlauben
        [deny] Ablehnen
       *[ask] Fragen
    }“ und „Änderungen vornehmen“ auf „{ $changes ->
        [allow] Erlauben
        [deny] Ablehnen
       *[ask] Fragen
    }“.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Auf anderen Websites steht „Seiten öffnen“ auf „{ $open ->
        [allow] Erlauben
        [deny] Ablehnen
       *[ask] Fragen
    }“, „Änderungen vornehmen“ auf „{ $changes ->
        [allow] Erlauben
        [deny] Ablehnen
       *[ask] Fragen
    }“ und „Website-Tools“ auf „{ $tools ->
        [off] Aus
        [on] Ein
       *[ask] Fragen
    }“.
# A link to the agent's page.
agents-row-permissions = Berechtigungen
agents-row-permissions-label = Berechtigungen für { $agent }
agents-row-unpair = Kopplung aufheben
agents-row-unpair-label = Kopplung mit { $agent } aufheben
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agenten
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Einstellungen
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Berechtigungen
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Kopplung aufheben
agents-page-unpair-note = Das Aufheben der Kopplung trennt den Agenten und löscht die Berechtigungen des Agenten.
agents-page-unpair = Kopplung mit { $agent } aufheben
agents-unpair-title = Kopplung mit { $agent } aufheben?
agents-unpair-body = { $agent } wird jetzt getrennt, und { -brand-short-name } löscht die Berechtigungen des Agenten. Um { -brand-short-name } wieder zu verwenden, muss der Agent erneut gekoppelt werden.
agents-unpair-ok = Kopplung aufheben
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Auch den Workspace dieses Agenten und die Tabs des Workspace löschen
       *[other] Auch die { $count } Workspaces dieses Agenten und die Tabs der Workspaces löschen
    }
agents-unpaired = Kopplung mit { $agent } aufgehoben. Die Verbindung des Agenten ist geschlossen.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Unbenannter Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Fragen
agents-setting-allow = Erlauben
agents-setting-deny = Ablehnen
agents-every-site = Jede Website
agents-every-site-note = Eine Website mit eigener Regel unten folgt dieser Regel bei jeder Einstellung, die die Regel ändert.
agents-open-name = Seiten öffnen
agents-open-every-label = Seiten auf jeder Website öffnen
agents-open-every-ask = { -brand-short-name } fragt Sie, wenn der Agent eine Website zum ersten Mal öffnet, und Ihre Antwort wird zur eigenen Regel dieser Website.
agents-open-every-allow = Der Agent öffnet und liest die Seiten einer Website ohne Nachfrage, außer bei einem Dienst auf diesem Gerät oder einem anderen Gerät in Ihrem lokalen Netzwerk.
agents-open-every-deny = Der Agent kann keine Website öffnen, die keine eigene Regel hat.
agents-changes-name = Änderungen vornehmen
agents-changes-every-label = Änderungen auf jeder Website vornehmen
agents-changes-every-ask = { -brand-short-name } fragt Sie, bevor der Agent auf einer Website ein Formular absendet oder eine andere Änderung vornimmt.
agents-changes-every-allow = Der Agent sendet auf einer Website ohne Nachfrage Formulare ab und nimmt andere Änderungen vor.
agents-changes-every-deny = Der Agent kann auf einer Website keine Formulare absenden und keine anderen Änderungen vornehmen.
agents-tools-heading = Website-Tools
agents-tools-label = Website-Tools für diesen Agenten
agents-tools-off = Aus
agents-tools-ask = Fragen
agents-tools-on = Ein
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Aus: Dieser Agent sieht nie die Tools einer Website. { -brand-short-name } behält die Einstellungen pro Website und die gemerkten Tools des Agenten.
agents-tools-ask-note = Fragen: { -brand-short-name } fragt Sie vor jedem Tool-Aufruf dieses Agenten. Die eigene Regel einer Website unten kann die Tools dieser Website erlauben oder blockieren.
agents-tools-on-note = Ein: Tool-Aufrufe folgen der Zugriffsstufe der Website. Gemerkte Tools laufen ohne Nachfrage. Die eigene Regel einer Website unten kann die Tools dieser Website erlauben oder blockieren.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Aktivieren Sie „Websites erlauben, Agenten Tools anzubieten“, damit dieser Agent die Tools verwenden kann, die Websites anbieten.
agents-tools-hint-go = Einstellungen › Agenten öffnen
agents-notes-heading = Markup-Notizen
agents-notes-remove-label = Notizen entfernen, die der Agent nicht hinzugefügt hat
agents-notes-remove-what = Ob der Agent Notizen entfernen darf, die Sie, andere Personen oder andere Agenten hinzugefügt haben.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Websites mit eigenen Regeln
agents-rules-add = Website hinzufügen
agents-rules-empty-title = Noch keine Website-Regeln
agents-rules-empty-body = Ihre Antworten auf die Abfragen von { -brand-short-name } erscheinen hier als Regeln.
agents-rules-search = Website-Regel suchen
# The name of the choice of which rules the list shows.
agents-rules-filter = Anzeigen
agents-rules-filter-all = Alle Regeln
agents-rules-filter-open-allowed = „Seiten öffnen“ erlaubt
agents-rules-filter-open-denied = „Seiten öffnen“ abgelehnt
agents-rules-filter-changes-allowed = „Änderungen vornehmen“ erlaubt
agents-rules-filter-changes-denied = „Änderungen vornehmen“ abgelehnt
agents-rules-filter-files = Mit Regel für Dateien, Entwicklerwerkzeuge oder Apps
agents-rules-filter-tools = Website-Tools erlaubt
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Keine Regel passt zu „{ $query }“.
agents-rules-none-of-kind = Keine Regeln dieser Art.
agents-rules-clear = Leeren
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = { $count } weitere anzeigen
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Gerade hinzugefügt
# Opens a rule's settings.
agents-rule-change = Regel ändern
agents-rule-label = Regel für { $site }
agents-rule-remove = Regel entfernen
agents-rule-remove-label = Regel für { $site } entfernen
agents-rule-removed = Regel für { $site } entfernt. Dort gilt jetzt der Standard.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Regel für { $site } entfernt. Dort gilt jetzt die Regel für { $parent }.
agents-not-saved = { -brand-short-name } konnte diese Änderung nicht speichern.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Der Agent darf { $can }.
agents-rule-summary-cannot = Der Agent darf nicht { $cannot }.
agents-rule-summary-both = Der Agent darf { $can }, aber nicht { $cannot }.
agents-rule-can-open = Seiten der Website öffnen
agents-rule-cannot-open = Seiten der Website öffnen
agents-rule-can-changes = Änderungen vornehmen
agents-rule-cannot-changes = Änderungen vornehmen
agents-rule-can-download = Dateien herunterladen
agents-rule-cannot-download = Dateien herunterladen
agents-rule-can-upload =
    { $count ->
        [one] Dateien aus { $count } Ordner hochladen
       *[other] Dateien aus { $count } Ordnern hochladen
    }
agents-rule-cannot-upload = Dateien hochladen
agents-rule-can-devtools = Entwicklerwerkzeuge verwenden
agents-rule-cannot-devtools = Entwicklerwerkzeuge verwenden
agents-rule-can-markup = Markup-Notizen verwenden
agents-rule-cannot-markup = Markup-Notizen verwenden
agents-rule-can-apps =
    { $count ->
        [one] { $count } andere App öffnen
       *[other] { $count } andere Apps öffnen
    }
agents-rule-cannot-apps =
    { $count ->
        [one] { $count } andere App öffnen
       *[other] { $count } andere Apps öffnen
    }
agents-rule-cannot-any-app = andere Apps öffnen
agents-rule-can-tools = Tools der Website verwenden
agents-rule-cannot-tools = Tools der Website verwenden
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } merkt sich { $count } der Tools der Website.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Wie auf jeder Website ({ $answer ->
        [allow] Erlauben
        [deny] Ablehnen
       *[ask] Fragen
    })
agents-rule-open-what = Ob der Agent die Seiten der Website öffnen und lesen darf.
agents-rule-open-label = Seiten auf { $site } öffnen
agents-rule-changes-what = Ob der Agent auf der Website Formulare absenden und andere Änderungen vornehmen darf.
agents-rule-changes-label = Änderungen auf { $site } vornehmen
agents-rule-downloads-name = Downloads
agents-rule-downloads-what = Ob der Agent Dateien von der Website auf diesem Gerät speichern darf.
agents-rule-downloads-label = Downloads auf { $site }
agents-rule-uploads-name = Uploads
agents-rule-uploads-what = Ob der Agent Dateien von diesem Gerät an die Website senden darf.
agents-rule-uploads-label = Uploads auf { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Aus { $count } Ordner erlauben
       *[other] Aus { $count } Ordnern erlauben
    }
agents-rule-devtools-name = Entwicklerwerkzeuge
agents-rule-devtools-what = Ob der Agent die Konsolenmeldungen und den Netzwerkverkehr der Seiten der Website lesen und auf diesen Seiten Skripte ausführen darf.
agents-rule-devtools-label = Entwicklerwerkzeuge auf { $site }
agents-rule-markup-name = Markup-Notizen
agents-rule-markup-what = Ob der Agent die Notizen auf den Seiten der Website lesen, Notizen und Antworten hinzufügen, To-dos abhaken und die eigenen Notizen des Agenten entfernen darf.
agents-rule-markup-label = Markup-Notizen auf { $site }
agents-rule-apps-name = Apps
agents-rule-apps-what = Ob der Agent Links von der Website in einer anderen App wie Zoom öffnen darf.
agents-rule-apps-label = Apps auf { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } App
       *[other] { $count } Apps
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $scheme }-Links von { $site }
agents-rule-tools-name = Website-Tools
agents-rule-tools-what = Ob der Agent die Tools verwenden darf, die die Website Agenten anbietet.
agents-rule-tools-label = Website-Tools auf { $site }
agents-rule-tools-allowed = Erlaubt
agents-rule-tools-blocked = Blockiert
agents-rule-tools-cannot-open = Der Agent kann { $site } nicht öffnen, daher kann { $site } dem Agenten keine Tools anbieten.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Tools auf { $site } blockiert. { $count } gemerktes Tool vergessen.
       *[other] Tools auf { $site } blockiert. { $count } gemerkte Tools vergessen.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } gemerktes Tool auf { $site } vergessen.
       *[other] { $count } gemerkte Tools auf { $site } vergessen.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Gemerkte Tools
agents-remembered-label = Gemerkte Tools auf { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Noch keine. { -brand-short-name } merkt sich ein Tool, wenn Sie in der Abfrage des Tools „Immer erlauben“ wählen. Die Abfrage erscheint, solange die Einstellung „Website-Tools“ dieses Agenten auf „Ein“ steht.
agents-remembered-only-on = { -brand-short-name } verwendet gemerkte Tools nur, solange die Einstellung „Website-Tools“ dieses Agenten auf „Ein“ steht.
agents-remembered-remove-label = { $tool } von { $site } entfernen
agents-remembered-forgot = { $tool } auf { $site } vergessen. { -brand-short-name } fragt beim nächsten Mal.
agents-upload-folders-title = Upload-Ordner
agents-upload-folders-label = Upload-Ordner auf { $site }
agents-upload-folder-remove-label = { $path } von { $site } entfernen
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = und Ordner darin
agents-upload-folder-only = nur dieser Ordner
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Nur dieser Ordner
agents-upload-folder-narrow-label = Nur Dateien direkt in { $path } erlauben

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Website oder Adresse
agents-add-name = Website-Regel hinzufügen
agents-add-error = Geben Sie eine Website wie ebay.co.uk ein oder fügen Sie eine Adresse ein.
agents-add-open-label = Seiten auf der neuen Website öffnen
agents-add-open-allow = Seiten öffnen: Erlauben
agents-add-open-deny = Seiten öffnen: Ablehnen
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Gilt für
agents-add-scope-site = Gesamte Website
agents-add-empty = Geben Sie eine Website ein oder fügen Sie eine Adresse aus dem Tab des Agenten ein.
agents-add-exists = { $name } hat bereits eine Regel.
agents-add-show-rule = Regel anzeigen
agents-add-covers-host = Die Regel gilt für { $name } und jede Adresse darunter.
agents-add-covers-suffix = Die Regel gilt nur für { $site }. Jede Website unter { $site }, wie example.{ $site }, hat eigene Regeln.
agents-add-covers-site = Die Regel gilt für { $site } und jede Adresse darunter.
agents-add-covers-site-example = Die Regel gilt für { $site } und jede Adresse darunter, wie www.{ $site }.
agents-add-covers-site-unless = Die Regel gilt für { $site } und jede Adresse darunter, sofern die Adresse keine eigene Regel hat.
agents-add-covers-site-example-unless = Die Regel gilt für { $site } und jede Adresse darunter, wie www.{ $site }, sofern die Adresse keine eigene Regel hat.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } gehört zu { $site }.
agents-added = { $name } hinzugefügt.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Aktiviert. Verbunden mit { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Aktiviert. Verbunden mit { $tailnet } als { $login }.
agents-tailnet-connecting = Verbindung mit Ihrem Tailnet wird hergestellt…
agents-tailnet-failed = Das Tailscale-Hilfsprogramm von { -brand-short-name } konnte sich nicht mit Ihrem Tailnet verbinden.
agents-tailnet-sign-in = Bei Tailscale anmelden
agents-tailnet-sign-in-key = Mit Auth-Key-Datei anmelden…
agents-tailnet-sign-in-failed = { -brand-short-name } konnte keinen Anmeldelink von Tailscale erhalten. Versuchen Sie es erneut.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Tailscale-Auth-Key-Datei wählen
agents-tailnet-key-failed = { -brand-short-name } konnte sich mit dem Auth-Key nicht anmelden. Versuchen Sie es erneut.
agents-tailnet-turn-on-failed = Der Agentenzugriff über Tailscale konnte nicht aktiviert werden. Überprüfen Sie, ob dieses Gerät das Tailscale-Hilfsprogramm von { -brand-short-name } bei der Anmeldung starten lässt, und versuchen Sie es erneut.
agents-tailnet-turn-off-failed = { -brand-short-name } konnte den Agentenzugriff über Tailscale nicht vollständig deaktivieren. Versuchen Sie es erneut.
agents-tailnet-off-title = Agentenzugriff über Tailscale deaktivieren?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } verlässt Ihr Tailnet und löscht die Anmeldung und jede Einstellung unter „Tailscale-Details“: wer sich verbinden darf, was Agenten auf Websites tun dürfen, die Websites unter „Erweitert“ und die Apps, die sich verbunden haben.
agents-tailnet-off-ok = Deaktivieren und löschen
agents-tailnet-helper-note = Das Tailscale-Hilfsprogramm von { -brand-short-name } hält den Agentenzugriff über Tailscale aktiviert, nachdem Sie { -brand-short-name } beendet haben, und startet wieder, wenn Sie sich an diesem Gerät anmelden.
agents-tailnet-save-failed = { -brand-short-name } konnte die Änderung nicht speichern. Versuchen Sie es erneut.
agents-tailnet-list-not-sent = { -brand-short-name } hat die Änderung gespeichert, aber das Tailscale-Hilfsprogramm von { -brand-short-name } hat die neue Liste, wer sich verbinden darf, nicht erhalten. Versuchen Sie es erneut.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agenten in Ihrem Tailnet erreichen { -brand-short-name } unter dieser Adresse:
agents-tailnet-address-label = Tailnet-Adresse von { -brand-short-name }
agents-tailnet-address-copy-label = Tailnet-Adresse von { -brand-short-name } kopieren
agents-tailnet-copy = Kopieren
agents-tailnet-apps-setup = Einrichtungsanleitung für KI-Apps
agents-tailnet-app-claude-code-note = Führen Sie diesen Befehl in einem Terminal aus.
agents-tailnet-app-cursor-note = Fügen Sie dies zur Datei mcp.json von Cursor hinzu.
agents-tailnet-app-codex-note = Fügen Sie dies zur Datei config.toml von Codex hinzu.
# Stands where an app's name would.
agents-tailnet-app-other = Andere Apps
agents-tailnet-app-other-note = Fügen Sie in einer App, die nur lokale MCP-Server ausführt, einen Server hinzu, der diesen Befehl ausführt.
agents-tailnet-config-label = Konfiguration für { $app }
agents-tailnet-config-copy-label = Konfiguration für { $app } kopieren

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Wer sich verbinden darf
agents-tailnet-who-people = Geräte dieser Personen
agents-tailnet-who-devices = Außerdem diese Geräte
agents-tailnet-who-select-all = Alles auswählen
agents-tailnet-who-select-none = Keine
agents-tailnet-who-you = Sie
agents-tailnet-who-you-login = Sie ({ $login })
agents-tailnet-who-tag = Geräte mit dem Tag { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Geräte mit dem Tag { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Keine
agents-tailnet-picked-none-added = Keine hinzugefügt
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } Person
       *[other] { $count } Personen
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } Tag
       *[other] { $count } Tags
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } Gerät
       *[other] { $count } Geräte
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } und { $second }
agents-tailnet-picked-three = { $first }, { $second } und { $third }
agents-tailnet-tag-warning = Jedes Gerät mit diesem Tag kann sich verbinden, auch später hinzugefügte Geräte.
agents-tailnet-user-warning = Die Geräte dieser Person erhalten denselben Zugriff wie Ihre Geräte.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Was Agenten auf Websites tun dürfen
agents-tailnet-access-full = Lesen und handeln
agents-tailnet-access-full-description = Agenten können jede Website öffnen, die Sie nicht blockiert haben, und dort klicken, tippen und Formulare absenden.
agents-tailnet-access-read-only = Nur lesen
agents-tailnet-access-read-only-description = Agenten können jede Website öffnen, die Sie nicht blockiert haben, und die Seiten der Website lesen, aber nie klicken, tippen oder Formulare absenden.
agents-tailnet-downloads-switch = Agenten dürfen Dateien herunterladen
agents-tailnet-uploads-switch = Agenten dürfen Dateien aus einem gewählten Ordner hochladen
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Ordner wählen, aus dem Agenten Dateien hochladen dürfen
agents-tailnet-uploads-folder = Agenten dürfen Dateien aus { $folder } hochladen.
agents-tailnet-devtools-switch = Agenten dürfen Entwicklerwerkzeuge verwenden
agents-tailnet-isolated-switch = Agenten arbeiten in einem isolierten Workspace
agents-tailnet-isolated-note = Ein isolierter Workspace hat eigene Anmeldungen und Cookies, sodass Agenten Ihre Anmeldungen und Cookies nicht verwenden können.
agents-tailnet-combination-warning = Agenten handeln auf Websites mit Ihren Anmeldungen. Jede Seite, die ein Agent liest, könnte den Agenten deshalb dazu bringen, in Ihren Konten etwas zu tun, während niemand zusieht.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Websites, die Agenten verwenden dürfen
agents-tailnet-sites-use-empty = Agenten folgen auf jeder Website den Einstellungen oben. Fügen Sie eine Website hinzu, um der Website eigene Einstellungen zu geben.
agents-tailnet-sites-local-note = Damit Agenten ein Gerät in Ihrem lokalen Netzwerk erreichen können, fügen Sie die Adresse des Geräts hinzu, zum Beispiel 192.168.1.7.
agents-tailnet-sites-blocked-heading = Websites, die Agenten nicht öffnen dürfen
agents-tailnet-sites-blocked-empty = Keine Website ist blockiert.
agents-tailnet-sites-add = Website hinzufügen…
agents-tailnet-sites-edit = Bearbeiten…
agents-tailnet-sites-edit-label = { $site } bearbeiten
agents-tailnet-sites-remove = Entfernen
agents-tailnet-sites-remove-label = { $site } entfernen
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agenten dürfen { $allowed }.
agents-tailnet-site-summary-none = { $level }. Keine Downloads, Uploads oder Entwicklerwerkzeuge.
agents-tailnet-site-can-download = Dateien herunterladen
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = Dateien aus { $folder } hochladen
agents-tailnet-site-can-devtools = auf der Website Entwicklerwerkzeuge verwenden
agents-tailnet-dialog-use-title = Websites, die Agenten verwenden dürfen
agents-tailnet-dialog-blocked-title = Websites, die Agenten nicht öffnen dürfen
agents-tailnet-dialog-site = Website
agents-tailnet-dialog-site-error = Geben Sie eine Website wie example.com oder eine Adresse wie 192.168.1.7 ein.
agents-tailnet-dialog-access = Zugriff
agents-tailnet-dialog-downloads = Downloads
agents-tailnet-dialog-uploads = Uploads
agents-tailnet-dialog-devtools = Entwicklerwerkzeuge
agents-tailnet-dialog-allow = Erlauben
agents-tailnet-dialog-deny = Ablehnen
agents-tailnet-dialog-add = Hinzufügen
agents-tailnet-dialog-save = Speichern
agents-tailnet-dialog-cancel = Abbrechen

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Apps, die sich verbunden haben
agents-tailnet-entries-empty = Noch hat sich keine App verbunden.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } auf { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Stoppen
agents-tailnet-entry-stop-label = { $name } stoppen
agents-tailnet-entry-resume = Fortsetzen
agents-tailnet-entry-resume-label = { $name } fortsetzen
agents-tailnet-entry-delete = Workspaces löschen
agents-tailnet-entry-delete-label = Workspaces von { $name } löschen
agents-tailnet-delete-title =
    { $count ->
        [one] Workspace von { $name } löschen?
       *[other] Die { $count } Workspaces von { $name } löschen?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } löscht auch jeden Tab im Workspace.
       *[other] { -brand-short-name } löscht auch jeden Tab in den Workspaces.
    }
agents-tailnet-delete-ok = Löschen

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = KI-App verbinden
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Einrichtungsanleitung für KI-Apps
# Connect is the button beside each app in the list.
agents-clients-note = „Verbinden“ fügt { -brand-short-name } zu den Einstellungen einer App hinzu, sodass die App { -brand-short-name } verwenden kann, solange der Agentenzugriff aktiviert ist.
agents-clients-other-heading = Andere Apps
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Fügen Sie in einer anderen App, die lokale MCP-Server ausführt, einen Server namens sval hinzu, der diese Datei ausführt, oder fügen Sie dieses JSON in die Konfiguration der App ein.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Pfad von sval-mcp
agents-clients-copy-path = Kopieren
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = MCP-Konfiguration für { -brand-short-name }
agents-clients-copy-json = JSON kopieren
agents-paired-heading = Gekoppelte Agenten
agents-paired-off = Der Agentenzugriff ist deaktiviert. Aktivieren Sie den Agentenzugriff, um Ihre gekoppelten Agenten zu sehen und zu ändern. { -brand-short-name } behält die Kopplungen und Berechtigungen der Agenten.
agents-paired-loading = Agenten werden geladen…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale-Details
