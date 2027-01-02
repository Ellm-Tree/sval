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

agents-ask-allow = Tillåt
agents-ask-deny = Neka
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Kom ihåg för
agents-ask-site = Agenten ”{ $agent }” vill öppna { $site }.
agents-ask-site-computer = Agenten ”{ $agent }” vill öppna { $site }, en tjänst på den här enheten.
agents-ask-site-network = Agenten ”{ $agent }” vill öppna { $site }, en enhet i ditt lokala nätverk.
agents-ask-allow-all-sites = Tillåt alla webbplatser
agents-ask-downloads = Agenten ”{ $agent }” vill ladda ner filer från { $site }.
agents-ask-downloads-always-allow = Tillåt alltid nedladdningar
agents-ask-downloads-always-deny = Neka alltid nedladdningar
agents-ask-downloads-always-allow-site = Tillåt alltid nedladdningar från { $site }
agents-ask-downloads-always-deny-site = Neka alltid nedladdningar från { $site }
agents-ask-uploads = Agenten ”{ $agent }” vill ladda upp filer från den här enheten till { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Tillåt skickar bara de här filerna. Tillåt alltid låter dessutom { $agent } skicka filer från { $folders } till { $site } utan att fråga igen, enligt valet nedan. Dolda filer kräver fortfarande en fråga. Nu ber { $agent } om att få skicka:
agents-ask-uploads-always-allow = Tillåt alltid uppladdningar
agents-ask-uploads-always-deny = Neka alltid uppladdningar
agents-ask-uploads-always-allow-site = Tillåt alltid uppladdningar till { $site }
agents-ask-uploads-always-deny-site = Neka alltid uppladdningar till { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Tillåt alltid gäller
agents-ask-uploads-folder-only = Bara den här mappen
agents-ask-uploads-subfolders = Den här mappen och mapparna i den
agents-ask-devtools = Agenten ”{ $agent }” vill använda utvecklarverktyg på { $site }.
agents-ask-devtools-detail = { $agent } kan läsa konsolmeddelanden och nätverkstrafik för sidorna på { $site } och köra skript på de sidorna. Konsolmeddelanden, nätverkstrafik och skript kan alla komma åt kontouppgifter, inloggningskoder eller det du skriver. { -brand-short-name } kommer ihåg ditt svar. Du kan ändra ditt svar i Inställningar › Agenter.
agents-ask-devtools-detail-site = { $agent } kan läsa konsolmeddelanden och nätverkstrafik för sidorna på { $site } och köra skript på de sidorna. Konsolmeddelanden, nätverkstrafik och skript kan alla komma åt kontouppgifter, inloggningskoder eller det du skriver. { -brand-short-name } kommer ihåg ditt svar för { $site }. Du kan ändra ditt svar i Inställningar › Agenter.
agents-ask-markup = Agenten ”{ $agent }” vill läsa och lägga till Markup-anteckningar på { $site }.
agents-ask-remove-notes = Agenten ”{ $agent }” vill ta bort Markup-anteckningar som agenten inte har lagt till.
agents-ask-remembered = { -brand-short-name } kommer ihåg ditt svar. Du kan ändra ditt svar i Inställningar › Agenter.
agents-ask-remembered-site = { -brand-short-name } kommer ihåg ditt svar för { $site }. Du kan ändra ditt svar i Inställningar › Agenter.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } blockerade en utbytt fil
       *[other] { -brand-short-name } blockerade utbytta filer
    }
agents-files-replaced =
    { $count ->
        [one] Agenten ”{ $agent }” bad om att få ladda upp { $files } till { $site }. En annan fil ersatte { $files } efter att { -brand-short-name } hade kontrollerat uppladdningen, så { -brand-short-name } blockerade den nya filen.
       *[other] Agenten ”{ $agent }” bad om att få ladda upp { $files } till { $site }. Andra filer ersatte { $files } efter att { -brand-short-name } hade kontrollerat uppladdningen, så { -brand-short-name } blockerade de nya filerna.
    }
agents-files-replaced-settings = Agentinställningar
agents-files-replaced-dismiss = Stäng

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agenten ”{ $agent }” vill öppna en app från { $site }.
agents-ask-app-detail-named = { $site } ber om att få öppna en { $scheme }-länk med { $app }. Tillåt öppnar bara den här länken:
agents-ask-app-detail = { $site } ber om att få öppna en { $scheme }-länk i en annan app. Tillåt öppnar bara den här länken:
agents-ask-app-always-allow = Tillåt alltid { $scheme }-länkar
agents-ask-app-always-deny = Neka alltid { $scheme }-länkar
agents-ask-app-always-allow-site = Tillåt alltid { $scheme }-länkar från { $site }
agents-ask-app-always-deny-site = Neka alltid { $scheme }-länkar från { $site }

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
        [one] { $site } erbjuder { $count } verktyg till agenten ”{ $agent }”: { $tools }. Vill du låta { $agent } se och använda verktyget?
       *[other] { $site } erbjuder { $count } verktyg till agenten ”{ $agent }”: { $tools }. Vill du låta { $agent } se och använda verktygen?
    }
agents-ask-tools-more = { $site } erbjuder { $count } verktyg till agenten ”{ $agent }”: { $tools } och { $more } till. Vill du låta { $agent } se och använda verktygen?
agents-ask-tools-detail = { $site } har skrivit de här verktygen och deras beskrivningar. { -brand-short-name } frågar fortfarande innan ett verktyg skickar något som dina inställningar för { $site } kräver en fråga om.
agents-ask-tool-call = Agenten ”{ $agent }” vill använda verktyget ”{ $tool }” från { $site }.
agents-ask-tool-call-detail = Det här verktyget körs av kod från { $site }, och verktyget kan göra allt som ditt konto på { $site } kan göra. { $site } beskriver verktyget så här: { $description }
agents-ask-tool-call-detail-undescribed = Det här verktyget körs av kod från { $site }, och verktyget kan göra allt som ditt konto på { $site } kan göra. { $site } beskriver verktyget så här: (ingen beskrivning)
agents-ask-tool-call-sends = Verktyget skulle skicka: { $sent }
agents-ask-tool-always-allow = Tillåt alltid ”{ $tool }”
agents-ask-tool-always-allow-site = Tillåt alltid ”{ $tool }” på { $site }
agents-ask-tools-always-deny = Neka alltid den här webbplatsens verktyg
agents-ask-tools-always-deny-site = Neka alltid verktyg från { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agenten ”{ $agent }” är på väg att skicka:
agents-ask-writes-detail = De här förfrågningarna skickades när agenten klickade eller skrev på sidan. Vill du tillåta dem?
agents-ask-writes-detail-late = En sida som agenten klickade eller skrev på skickade de här förfrågningarna efter att agenten var klar. Vill du tillåta dem?
# The last line of the list of requests.
agents-ask-writes-more = och { $count } till
agents-ask-writes-always-allow = Tillåt alltid ändringar
agents-ask-writes-always-deny = Neka alltid ändringar
agents-ask-writes-always-allow-sites = Tillåt alltid ändringar på { $sites }
agents-ask-writes-always-deny-sites = Neka alltid ändringar på { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Parkoppla agenten ”{ $agent }” med { -brand-short-name }?
agents-pair-detail = Agenten får ett eget fönster och en egen Workspace och kan surfa i sin Workspace medan du tittar på.
agents-pair-again = ”{ $agent }” har varit parkopplad tidigare. Workspaces och behörigheter finns kvar från tidigare sessioner.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Isolerad
agents-pair-asked-isolated = { $agent } bad om en isolerad Workspace. Agenten börjar utloggad från alla webbplatser.
agents-pair-asked-shared = { $agent } bad om en delad Workspace. Agenten kan använda dina inloggningar på alla webbplatser.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Låt agenten använda mina inloggningar i stället
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Isolera Workspacen i stället, så att agenten börjar utloggad
agents-pair-deny = Neka
agents-pair-allow = Parkoppla

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Uppgift: { $task }
agents-pair-fact-client = Klient: { $client }
agents-pair-fact-dir = Startad i: { $dir }
agents-pair-fact-started = Startad: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } styr denna Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } styr denna Workspace.
agents-overlay-stopped = Du stoppade { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Du stoppade { $agent }. Agenten kan inte agera förrän du trycker på Återuppta.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } väntar på dig: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Den här sidan vill att du bekräftar att du är en människa. Ta över för att göra det.
agents-overlay-take = Ta över
agents-overlay-take-tooltip = Pausa agenten och använd denna Workspace själv. Lämna tillbaka Workspacen till agenten när du är klar.
agents-overlay-stop = Stoppa agent
agents-overlay-stop-label = Stoppa { $agent }
agents-overlay-stop-tooltip = Stoppa agenten och avbryt det agenten håller på med. Agenten kan inte agera igen förrän du trycker på Återuppta.
agents-overlay-resume = Återuppta
agents-overlay-resume-label = Återuppta { $agent }
agents-overlay-resume-tooltip = Låt agenten agera i denna Workspace igen.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Var hänsynsfull: högst { $rate } åtgärd per sekund på varje webbplats
       *[other] Var hänsynsfull: högst { $rate } åtgärder per sekund på varje webbplats
    }
agents-bar-you-control = Du styr denna Workspace.
agents-bar-give-back = Lämna tillbaka Workspace till { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Du styr denna Workspace. Lämna tillbaka Workspace till { $agent } finns ovanför sidan.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Klickar
agents-did-click = Klickade
agents-doing-type = Skriver
agents-did-type = Skrev
agents-doing-fill-form = Fyller i ett formulär
agents-did-fill-form = Fyllde i ett formulär
agents-doing-select-option = Väljer ett alternativ
agents-did-select-option = Valde ett alternativ
agents-doing-press-keys = Trycker på tangenter
agents-did-press-keys = Tryckte på tangenter
agents-doing-scroll = Rullar
agents-did-scroll = Rullade
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Svarar sidan
agents-did-answer-dialog = Svarade på en dialogruta
agents-doing-upload = Laddar upp en fil
agents-did-upload = Laddade upp en fil
agents-doing-read-notes = Läser Markup-anteckningar
agents-did-read-notes = Läste Markup-anteckningar
agents-doing-add-note = Lägger till en Markup-anteckning
agents-did-add-note = Lade till en Markup-anteckning
agents-doing-reply-note = Svarar på en Markup-anteckning
agents-did-reply-note = Svarade på en Markup-anteckning
agents-doing-remove-note = Tar bort en Markup-anteckning
agents-did-remove-note = Tog bort en Markup-anteckning
agents-doing-list-requests = Läser nätverksförfrågningar
agents-did-list-requests = Läste nätverksförfrågningar
agents-doing-read-request = Läser en nätverksförfrågan
agents-did-read-request = Läste en nätverksförfrågan
agents-doing-read-page = Läser sidan
agents-did-read-page = Läste sidan
# The agent takes a screenshot.
agents-doing-screenshot = Tittar på sidan
agents-did-screenshot = Tittade på sidan
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Läser en sida
agents-did-read-new-page = Läste en sida
agents-doing-wait = Väntar på sidan
agents-did-wait = Väntade på sidan
agents-doing-read-console = Läser konsolen
agents-did-read-console = Läste konsolen
agents-doing-run-script = Kör ett skript
agents-did-run-script = Körde ett skript
agents-doing-read-styles = Läser stilar
agents-did-read-styles = Läste stilar
agents-doing-open-tab = Öppnar en flik
agents-did-open-tab = Öppnade en flik
agents-doing-navigate = Går till en sida
agents-did-navigate = Gick till en sida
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

agents-access-heading = Agentåtkomst
agents-access-switch = Låt AI-agenter använda { -brand-short-name }
agents-status-off = Ingen AI-agent kan ansluta till { -brand-short-name }.
agents-status-on = På.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] På. { $count } agent parkopplad.
       *[other] På. { $count } agenter parkopplade.
    }
agents-status-on-none = På. Inga agenter är parkopplade än.
agents-problem = Agentåtkomsten kunde inte starta.
agents-problem-file = Agentåtkomsten kunde inte starta: { -brand-short-name } kan inte läsa sin lista över parkopplade agenter.
agents-problem-directory = Agentåtkomsten kunde inte starta: { -brand-short-name } kan inte göra sin agentmapp privat.
agents-page-tools-switch = Låt webbplatser erbjuda verktyg till agenter
agents-page-tools-description = En webbplats kan erbjuda AI-agenter åtgärder som att söka eller lägga i varukorgen.
agents-page-tools-description-off = En webbplats kan erbjuda AI-agenter åtgärder som att söka eller lägga i varukorgen. Slå på agentåtkomst för att ändra den här inställningen.
agents-tailnet-switch = Låt AI-agenter i ditt tailnet använda { -brand-short-name }
agents-tailnet-switch-off = Slå på agentåtkomst för att ändra den här inställningen.
agents-tailnet-switch-off-kept = { -brand-short-name } behåller din Tailscale-inloggning och dina inställningar. Slå på agentåtkomst för att ändra den här inställningen.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Gränser för alla agenter
agents-polite-rate-label = Hastighetsgräns för hänsynsfulla agenter
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Medan Var hänsynsfull är markerat i en agents överlägg utför agenten högst så här många åtgärder per sekund på en webbplats.
agents-polite-rate-error = Ange ett heltal från 1 till 100.
agents-wait-label = Hur länge agenter väntar på ditt svar
agents-wait-description = När en agent ber om att få göra något visar { -brand-short-name } en fråga, och agenten väntar så här länge på ditt svar.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minut
       *[other] { $count } minuter
    }
agents-wait-hours =
    { $count ->
        [one] { $count } timme
       *[other] { $count } timmar
    }
agents-retention-label = Ta bort oanvända agent-Workspaces
agents-retention-description = När ingen session har använt en agents Workspace på så här länge tar { -brand-short-name } bort Workspacen och flikarna i den.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Efter { $count } dag
       *[other] Efter { $count } dagar
    }
agents-retention-never = Aldrig
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Låt WebDriver använda kakorna i dina Workspaces
agents-webdriver-cookies-description = { -brand-short-name } ger flikarna som WebDriver öppnar en separat Workspace med separata kakor. När den här inställningen är på får WebDriver-skript dina inloggningar.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Inte ansluten.
agents-client-connected = Ansluten.
agents-client-changed = Den här appen har en post för { -brand-short-name } som du har ändrat. Anslut ersätter posten.
agents-client-moved = Den här appen pekar på en { -brand-short-name }-installation som har flyttats. Anslut uppdaterar appens post.
agents-client-broken = Den här appen pekar på en { -brand-short-name }-installation som inte finns på den här enheten. Åtgärda pekar appen mot denna { -brand-short-name }-installation.
agents-client-missing = Hittades inte på den här enheten.
agents-client-unreadable = { -brand-short-name } kan inte läsa den här appens inställningar och lämnar dem därför som de är.
agents-client-connect = Anslut
agents-client-connect-label = Anslut { $app }
agents-client-disconnect = Koppla från
agents-client-disconnect-label = Koppla från { $app }
agents-client-fix = Åtgärda
agents-client-fix-label = Åtgärda { $app }
agents-client-not-changed = { -brand-short-name } kunde inte ändra inställningarna i { $app }. Använd sökvägen eller JSON-koden nedan för att lägga till { -brand-short-name } för hand.
agents-client-claude-code-connected = Claude Code är ansluten. Starta en ny Claude Code-session för att använda { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code är frånkopplad. Starta en ny Claude Code-session så slutar Claude Code använda { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop är ansluten. Avsluta och öppna Claude Desktop igen för att använda { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop är frånkopplad. Avsluta och öppna Claude Desktop igen så slutar Claude Desktop använda { -brand-short-name }.
agents-client-chatgpt-connected = Skrivbordsappen ChatGPT och Codex är anslutna. Starta om ChatGPT-appen eller Codex för att använda { -brand-short-name }.
agents-client-chatgpt-disconnected = Skrivbordsappen ChatGPT och Codex är frånkopplade. Starta om ChatGPT-appen och Codex så slutar båda använda { -brand-short-name }.
agents-client-cursor-connected = Cursor är ansluten. Starta om Cursor för att använda { -brand-short-name }.
agents-client-cursor-disconnected = Cursor är frånkopplad. Starta om Cursor så slutar Cursor använda { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe är ansluten. Starta en ny Vibe-session för att använda { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe är frånkopplad. Starta en ny Vibe-session så slutar Mistral Vibe använda { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME lägger varje nytt fönster överst, så när en AI-app startar { -brand-short-name } öppnas { -brand-short-name } ovanpå fönstret du är i. Om du vill att { -brand-short-name } ska hamna bakom fönstret du är i kör du { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Kopierat
agents-copy-failed = Det gick inte att kopiera. Texten är markerad.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Inga agenter är parkopplade än
agents-list-empty-body = Agenter som du parkopplar visas i den här listan.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Den här agenten har inga webbplatsregler.
        [one] Den här agenten har { $count } webbplatsregel.
       *[other] Den här agenten har { $count } webbplatsregler.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    På andra webbplatser är Öppna sidor inställt på { $open ->
        [allow] Tillåt
        [deny] Neka
       *[ask] Fråga
    } och Gör ändringar på { $changes ->
        [allow] Tillåt
        [deny] Neka
       *[ask] Fråga
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    På andra webbplatser är Öppna sidor inställt på { $open ->
        [allow] Tillåt
        [deny] Neka
       *[ask] Fråga
    }, Gör ändringar på { $changes ->
        [allow] Tillåt
        [deny] Neka
       *[ask] Fråga
    } och Webbplatsverktyg på { $tools ->
        [off] Av
        [on] På
       *[ask] Fråga
    }.
# A link to the agent's page.
agents-row-permissions = Behörigheter
agents-row-permissions-label = Behörigheter för { $agent }
agents-row-unpair = Ta bort parkoppling
agents-row-unpair-label = Ta bort parkopplingen med { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agenter
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Inställningar
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Behörigheter
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Ta bort parkoppling
agents-page-unpair-note = När du tar bort parkopplingen kopplas agenten från och agentens behörigheter tas bort.
agents-page-unpair = Ta bort parkopplingen med { $agent }
agents-unpair-title = Ta bort parkopplingen med { $agent }?
agents-unpair-body = { $agent } kopplas från nu, och { -brand-short-name } tar bort agentens behörigheter. För att använda { -brand-short-name } igen måste agenten parkopplas på nytt.
agents-unpair-ok = Ta bort parkoppling
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Ta också bort den här agentens Workspace och flikarna i den
       *[other] Ta också bort den här agentens { $count } Workspaces och flikarna i dem
    }
agents-unpaired = Parkopplingen med { $agent } har tagits bort. Agentens anslutning är stängd.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Namnlös Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Fråga
agents-setting-allow = Tillåt
agents-setting-deny = Neka
agents-every-site = Alla webbplatser
agents-every-site-note = En webbplats med en egen regel nedan följer den regeln för varje inställning som regeln ändrar.
agents-open-name = Öppna sidor
agents-open-every-label = Öppna sidor på alla webbplatser
agents-open-every-ask = { -brand-short-name } frågar dig första gången agenten öppnar en webbplats, och ditt svar blir den webbplatsens egen regel.
agents-open-every-allow = Agenten öppnar och läser en webbplats sidor utan att fråga, utom en tjänst på den här enheten eller en annan enhet i ditt lokala nätverk.
agents-open-every-deny = Agenten kan inte öppna en webbplats som saknar egen regel.
agents-changes-name = Gör ändringar
agents-changes-every-label = Gör ändringar på alla webbplatser
agents-changes-every-ask = { -brand-short-name } frågar dig innan agenten skickar ett formulär eller gör någon annan ändring på en webbplats.
agents-changes-every-allow = Agenten skickar formulär och gör andra ändringar på en webbplats utan att fråga.
agents-changes-every-deny = Agenten kan inte skicka formulär eller göra andra ändringar på en webbplats.
agents-tools-heading = Webbplatsverktyg
agents-tools-label = Webbplatsverktyg för den här agenten
agents-tools-off = Av
agents-tools-ask = Fråga
agents-tools-on = På
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Av: Den här agenten ser aldrig någon webbplats verktyg. { -brand-short-name } behåller den här agentens inställningar per webbplats och ihågkomna verktyg.
agents-tools-ask-note = Fråga: { -brand-short-name } frågar dig före varje verktygsanrop som den här agenten gör. En webbplats egen regel nedan kan tillåta eller blockera den webbplatsens verktyg.
agents-tools-on-note = På: Verktygsanrop följer webbplatsens åtkomstnivå. Ihågkomna verktyg körs utan fråga. En webbplats egen regel nedan kan tillåta eller blockera den webbplatsens verktyg.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Slå på ”Låt webbplatser erbjuda verktyg till agenter” så att den här agenten kan använda verktygen som webbplatser erbjuder.
agents-tools-hint-go = Gå till Inställningar › Agenter
agents-notes-heading = Markup-anteckningar
agents-notes-remove-label = Ta bort anteckningar som agenten inte har lagt till
agents-notes-remove-what = Om agenten får ta bort anteckningar som du, andra personer eller andra agenter har lagt till.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Webbplatser med egna regler
agents-rules-add = Lägg till webbplats
agents-rules-empty-title = Inga webbplatsregler än
agents-rules-empty-body = Dina svar på frågorna från { -brand-short-name } visas här som regler.
agents-rules-search = Hitta en webbplatsregel
# The name of the choice of which rules the list shows.
agents-rules-filter = Visa
agents-rules-filter-all = Alla regler
agents-rules-filter-open-allowed = Öppna sidor tillåtet
agents-rules-filter-open-denied = Öppna sidor nekat
agents-rules-filter-changes-allowed = Gör ändringar tillåtet
agents-rules-filter-changes-denied = Gör ändringar nekat
agents-rules-filter-files = Med en regel för filer, utvecklarverktyg eller appar
agents-rules-filter-tools = Webbplatsverktyg tillåtna
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Inga regler matchar ”{ $query }”.
agents-rules-none-of-kind = Inga regler av den här typen.
agents-rules-clear = Rensa
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Visa { $count } till
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Nyss tillagd
# Opens a rule's settings.
agents-rule-change = Ändra regel
agents-rule-label = Regel för { $site }
agents-rule-remove = Ta bort regel
agents-rule-remove-label = Ta bort regeln för { $site }
agents-rule-removed = Regeln för { $site } har tagits bort. Standardvalet gäller där nu.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Regeln för { $site } har tagits bort. Regeln för { $parent } gäller där nu.
agents-not-saved = { -brand-short-name } kunde inte spara den ändringen.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Agenten kan { $can }.
agents-rule-summary-cannot = Agenten kan inte { $cannot }.
agents-rule-summary-both = Agenten kan { $can }, men inte { $cannot }.
agents-rule-can-open = öppna webbplatsens sidor
agents-rule-cannot-open = öppna webbplatsens sidor
agents-rule-can-changes = göra ändringar
agents-rule-cannot-changes = göra ändringar
agents-rule-can-download = ladda ner filer
agents-rule-cannot-download = ladda ner filer
agents-rule-can-upload =
    { $count ->
        [one] ladda upp från { $count } mapp
       *[other] ladda upp från { $count } mappar
    }
agents-rule-cannot-upload = ladda upp filer
agents-rule-can-devtools = använda utvecklarverktyg
agents-rule-cannot-devtools = använda utvecklarverktyg
agents-rule-can-markup = använda Markup-anteckningar
agents-rule-cannot-markup = använda Markup-anteckningar
agents-rule-can-apps =
    { $count ->
        [one] öppna { $count } annan app
       *[other] öppna { $count } andra appar
    }
agents-rule-cannot-apps =
    { $count ->
        [one] öppna { $count } annan app
       *[other] öppna { $count } andra appar
    }
agents-rule-cannot-any-app = öppna andra appar
agents-rule-can-tools = använda webbplatsens verktyg
agents-rule-cannot-tools = använda webbplatsens verktyg
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } kommer ihåg { $count } av webbplatsens verktyg.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Samma som alla webbplatser ({ $answer ->
        [allow] Tillåt
        [deny] Neka
       *[ask] Fråga
    })
agents-rule-open-what = Om agenten får öppna och läsa webbplatsens sidor.
agents-rule-open-label = Öppna sidor på { $site }
agents-rule-changes-what = Om agenten får skicka formulär och göra andra ändringar på webbplatsen.
agents-rule-changes-label = Gör ändringar på { $site }
agents-rule-downloads-name = Nedladdningar
agents-rule-downloads-what = Om agenten får spara filer från webbplatsen på den här enheten.
agents-rule-downloads-label = Nedladdningar på { $site }
agents-rule-uploads-name = Uppladdningar
agents-rule-uploads-what = Om agenten får skicka filer från den här enheten till webbplatsen.
agents-rule-uploads-label = Uppladdningar på { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Tillåt från { $count } mapp
       *[other] Tillåt från { $count } mappar
    }
agents-rule-devtools-name = Utvecklarverktyg
agents-rule-devtools-what = Om agenten får läsa konsolmeddelanden och nätverkstrafik för webbplatsens sidor och köra skript på de sidorna.
agents-rule-devtools-label = Utvecklarverktyg på { $site }
agents-rule-markup-name = Markup-anteckningar
agents-rule-markup-what = Om agenten får läsa anteckningarna på webbplatsens sidor, lägga till anteckningar och svar, bocka av uppgifter och ta bort agentens egna anteckningar.
agents-rule-markup-label = Markup-anteckningar på { $site }
agents-rule-apps-name = Appar
agents-rule-apps-what = Om agenten får öppna länkar från webbplatsen i en annan app, till exempel Zoom.
agents-rule-apps-label = Appar på { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } app
       *[other] { $count } appar
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $scheme }-länkar från { $site }
agents-rule-tools-name = Webbplatsverktyg
agents-rule-tools-what = Om agenten får använda verktygen som webbplatsen erbjuder agenter.
agents-rule-tools-label = Webbplatsverktyg på { $site }
agents-rule-tools-allowed = Tillåtna
agents-rule-tools-blocked = Blockerade
agents-rule-tools-cannot-open = Agenten kan inte öppna { $site }, så { $site } kan inte erbjuda agenten verktyg.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Verktyg på { $site } har blockerats. { $count } ihågkommet verktyg har glömts.
       *[other] Verktyg på { $site } har blockerats. { $count } ihågkomna verktyg har glömts.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } ihågkommet verktyg på { $site } har glömts.
       *[other] { $count } ihågkomna verktyg på { $site } har glömts.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Ihågkomna verktyg
agents-remembered-label = Ihågkomna verktyg på { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Inga än. { -brand-short-name } kommer ihåg ett verktyg när du väljer Tillåt alltid i verktygets fråga. Frågan visas medan den här agentens inställning Webbplatsverktyg är På.
agents-remembered-only-on = { -brand-short-name } använder ihågkomna verktyg bara medan den här agentens inställning Webbplatsverktyg är På.
agents-remembered-remove-label = Ta bort { $tool } från { $site }
agents-remembered-forgot = { $tool } på { $site } har glömts. { -brand-short-name } frågar nästa gång.
agents-upload-folders-title = Uppladdningsmappar
agents-upload-folders-label = Uppladdningsmappar på { $site }
agents-upload-folder-remove-label = Ta bort { $path } från { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = och mapparna i den
agents-upload-folder-only = bara den här mappen
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Bara den här mappen
agents-upload-folder-narrow-label = Tillåt bara filer som ligger direkt i { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Webbplats eller adress
agents-add-name = Lägg till en webbplatsregel
agents-add-error = Ange en webbplats som ebay.co.uk, eller klistra in en adress.
agents-add-open-label = Öppna sidor på den nya webbplatsen
agents-add-open-allow = Öppna sidor: Tillåt
agents-add-open-deny = Öppna sidor: Neka
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Gäller för
agents-add-scope-site = Hela webbplatsen
agents-add-empty = Skriv en webbplats, eller klistra in en adress från agentens flik.
agents-add-exists = { $name } har redan en regel.
agents-add-show-rule = Visa regeln
agents-add-covers-host = Regeln gäller { $name } och alla adresser under { $name }.
agents-add-covers-suffix = Regeln gäller bara { $site }. Varje webbplats under { $site }, som example.{ $site }, har egna regler.
agents-add-covers-site = Regeln gäller { $site } och alla adresser under { $site }.
agents-add-covers-site-example = Regeln gäller { $site } och alla adresser under { $site }, som www.{ $site }.
agents-add-covers-site-unless = Regeln gäller { $site } och alla adresser under { $site }, om inte en adress har en egen regel.
agents-add-covers-site-example-unless = Regeln gäller { $site } och alla adresser under { $site }, som www.{ $site }, om inte en adress har en egen regel.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } är en del av { $site }.
agents-added = { $name } har lagts till.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = På. Ansluten till { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = På. Ansluten till { $tailnet } som { $login }.
agents-tailnet-connecting = Ansluter till ditt tailnet…
agents-tailnet-failed = Tailscale-hjälparen i { -brand-short-name } kunde inte ansluta till ditt tailnet.
agents-tailnet-sign-in = Logga in på Tailscale
agents-tailnet-sign-in-key = Logga in med en autentiseringsnyckelfil…
agents-tailnet-sign-in-failed = { -brand-short-name } kunde inte få en inloggningslänk från Tailscale. Försök igen.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Välj en fil med en autentiseringsnyckel för Tailscale
agents-tailnet-key-failed = { -brand-short-name } kunde inte logga in med autentiseringsnyckeln. Försök igen.
agents-tailnet-turn-on-failed = Agentåtkomst via Tailscale kunde inte slås på. Kontrollera att den här enheten låter Tailscale-hjälparen i { -brand-short-name } starta när du loggar in och försök sedan igen.
agents-tailnet-turn-off-failed = { -brand-short-name } kunde inte stänga av agentåtkomst via Tailscale helt. Försök igen.
agents-tailnet-off-title = Stäng av agentåtkomst via Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } lämnar ditt tailnet och raderar inloggningen och alla inställningar i Tailscale-detaljer: vilka som kan ansluta, vad agenter får göra på webbplatser, webbplatserna i Avancerat och apparna som har anslutit.
agents-tailnet-off-ok = Stäng av och radera
agents-tailnet-helper-note = Tailscale-hjälparen i { -brand-short-name } håller agentåtkomsten via Tailscale igång efter att du har avslutat { -brand-short-name } och startar igen när du loggar in på den här enheten.
agents-tailnet-save-failed = { -brand-short-name } kunde inte spara ändringen. Försök igen.
agents-tailnet-list-not-sent = { -brand-short-name } sparade ändringen, men Tailscale-hjälparen i { -brand-short-name } fick inte den nya listan över vilka som kan ansluta. Försök igen.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agenter i ditt tailnet kan nå { -brand-short-name } på den här adressen:
agents-tailnet-address-label = Tailnet-adress till { -brand-short-name }
agents-tailnet-address-copy-label = Kopiera tailnet-adressen till { -brand-short-name }
agents-tailnet-copy = Kopiera
agents-tailnet-apps-setup = Konfigurationsanvisningar för AI-appar
agents-tailnet-app-claude-code-note = Kör det här kommandot i en terminal.
agents-tailnet-app-cursor-note = Lägg till det här i Cursors fil mcp.json.
agents-tailnet-app-codex-note = Lägg till det här i Codex fil config.toml.
# Stands where an app's name would.
agents-tailnet-app-other = Andra appar
agents-tailnet-app-other-note = I en app som bara kör lokala MCP-servrar lägger du till en server som kör det här kommandot.
agents-tailnet-config-label = Konfiguration för { $app }
agents-tailnet-config-copy-label = Kopiera konfigurationen för { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Vilka som kan ansluta
agents-tailnet-who-people = De här personernas enheter
agents-tailnet-who-devices = Plus de här enheterna
agents-tailnet-who-select-all = Markera alla
agents-tailnet-who-select-none = Ingen
agents-tailnet-who-you = Du
agents-tailnet-who-you-login = Du ({ $login })
agents-tailnet-who-tag = Enheter med taggen { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Enheter med taggen { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Ingen
agents-tailnet-picked-none-added = Inga tillagda
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } person
       *[other] { $count } personer
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tagg
       *[other] { $count } taggar
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } enhet
       *[other] { $count } enheter
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } och { $second }
agents-tailnet-picked-three = { $first }, { $second } och { $third }
agents-tailnet-tag-warning = Alla enheter med den här taggen kan ansluta, även enheter som läggs till senare.
agents-tailnet-user-warning = Den här personens enheter får samma åtkomst som dina enheter.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Vad agenter får göra på webbplatser
agents-tailnet-access-full = Läsa och agera
agents-tailnet-access-full-description = Agenter kan öppna alla webbplatser som du inte har blockerat, och klicka, skriva och skicka formulär.
agents-tailnet-access-read-only = Bara läsa
agents-tailnet-access-read-only-description = Agenter kan öppna alla webbplatser som du inte har blockerat och läsa webbplatsens sidor, men aldrig klicka, skriva eller skicka formulär.
agents-tailnet-downloads-switch = Agenter får ladda ner filer
agents-tailnet-uploads-switch = Agenter får ladda upp filer från en vald mapp
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Välj mappen som agenter får ladda upp filer från
agents-tailnet-uploads-folder = Agenter får ladda upp filer från { $folder }.
agents-tailnet-devtools-switch = Agenter får använda utvecklarverktyg
agents-tailnet-isolated-switch = Agenter arbetar i en isolerad Workspace
agents-tailnet-isolated-note = En isolerad Workspace har egna inloggningar och kakor, så agenter kan inte använda dina.
agents-tailnet-combination-warning = Agenter agerar på webbplatser med dina inloggningar, så vilken sida som helst som en agent läser kan lura agenten att göra saker i dina konton medan ingen tittar.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Webbplatser som agenter får använda
agents-tailnet-sites-use-empty = Agenter följer inställningarna ovan på alla webbplatser. Lägg till en webbplats för att ge den egna inställningar.
agents-tailnet-sites-local-note = Om du vill låta agenter nå en enhet i ditt lokala nätverk lägger du till enhetens adress, till exempel 192.168.1.7.
agents-tailnet-sites-blocked-heading = Webbplatser som agenter inte får öppna
agents-tailnet-sites-blocked-empty = Ingen webbplats är blockerad.
agents-tailnet-sites-add = Lägg till webbplats…
agents-tailnet-sites-edit = Redigera…
agents-tailnet-sites-edit-label = Redigera { $site }
agents-tailnet-sites-remove = Ta bort
agents-tailnet-sites-remove-label = Ta bort { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agenter kan { $allowed }.
agents-tailnet-site-summary-none = { $level }. Inga nedladdningar, uppladdningar eller utvecklarverktyg.
agents-tailnet-site-can-download = ladda ner filer
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = ladda upp filer från { $folder }
agents-tailnet-site-can-devtools = använda utvecklarverktyg på webbplatsen
agents-tailnet-dialog-use-title = Webbplatser som agenter får använda
agents-tailnet-dialog-blocked-title = Webbplatser som agenter inte får öppna
agents-tailnet-dialog-site = Webbplats
agents-tailnet-dialog-site-error = Ange en webbplats, till exempel example.com, eller en adress, till exempel 192.168.1.7.
agents-tailnet-dialog-access = Åtkomst
agents-tailnet-dialog-downloads = Nedladdningar
agents-tailnet-dialog-uploads = Uppladdningar
agents-tailnet-dialog-devtools = Utvecklarverktyg
agents-tailnet-dialog-allow = Tillåt
agents-tailnet-dialog-deny = Neka
agents-tailnet-dialog-add = Lägg till
agents-tailnet-dialog-save = Spara
agents-tailnet-dialog-cancel = Avbryt

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Appar som har anslutit
agents-tailnet-entries-empty = Ingen app har anslutit än.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } på { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Stoppa
agents-tailnet-entry-stop-label = Stoppa { $name }
agents-tailnet-entry-resume = Återuppta
agents-tailnet-entry-resume-label = Återuppta { $name }
agents-tailnet-entry-delete = Ta bort Workspaces
agents-tailnet-entry-delete-label = Ta bort Workspaces för { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Ta bort Workspacen för { $name }?
       *[other] Ta bort de { $count } Workspaces som { $name } har?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } tar också bort alla flikar i Workspacen.
       *[other] { -brand-short-name } tar också bort alla flikar i dessa Workspaces.
    }
agents-tailnet-delete-ok = Ta bort

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Anslut en AI-app
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Konfigurationsanvisningar för AI-appar
# Connect is the button beside each app in the list.
agents-clients-note = Anslut lägger till { -brand-short-name } i en apps inställningar, så att appen kan använda { -brand-short-name } medan agentåtkomst är på.
agents-clients-other-heading = Andra appar
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = I en annan app som kör lokala MCP-servrar lägger du till en server med namnet sval som kör den här filen, eller klistrar in den här JSON-koden i appens konfiguration.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Sökväg till sval-mcp
agents-clients-copy-path = Kopiera
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = MCP-konfiguration för { -brand-short-name }
agents-clients-copy-json = Kopiera JSON
agents-paired-heading = Parkopplade agenter
agents-paired-off = Agentåtkomst är avstängd. Slå på agentåtkomst för att se och ändra dina parkopplade agenter. { -brand-short-name } behåller agenternas parkopplingar och behörigheter.
agents-paired-loading = Laddar agenter…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale-detaljer
