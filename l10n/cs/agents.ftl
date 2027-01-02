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

agents-ask-allow = Povolit
agents-ask-deny = Zakázat
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Zapamatovat pro
agents-ask-site = Agent „{ $agent }“ chce otevřít { $site }.
agents-ask-site-computer = Agent „{ $agent }“ chce otevřít { $site }, službu na tomto zařízení.
agents-ask-site-network = Agent „{ $agent }“ chce otevřít { $site }, zařízení ve vaší místní síti.
agents-ask-allow-all-sites = Povolit všechny weby
agents-ask-downloads = Agent „{ $agent }“ chce stahovat soubory z { $site }.
agents-ask-downloads-always-allow = Vždy povolit stahování
agents-ask-downloads-always-deny = Vždy zakázat stahování
agents-ask-downloads-always-allow-site = Vždy povolit stahování z { $site }
agents-ask-downloads-always-deny-site = Vždy zakázat stahování z { $site }
agents-ask-uploads = Agent „{ $agent }“ chce nahrát soubory z tohoto zařízení na { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Volba Povolit odešle jen tyto soubory. Volba Vždy povolit navíc umožní agentovi { $agent } posílat na { $site } soubory z { $folders } bez dalšího dotazu, podle volby níže. Na skryté soubory přijde dotaz vždy. { $agent } teď žádá o odeslání:
agents-ask-uploads-always-allow = Vždy povolit nahrávání
agents-ask-uploads-always-deny = Vždy zakázat nahrávání
agents-ask-uploads-always-allow-site = Vždy povolit nahrávání na { $site }
agents-ask-uploads-always-deny-site = Vždy zakázat nahrávání na { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Volba Vždy povolit platí pro
agents-ask-uploads-folder-only = Jen tuto složku
agents-ask-uploads-subfolders = Tuto složku a složky v ní
agents-ask-devtools = Agent „{ $agent }“ chce na { $site } používat nástroje pro vývojáře.
agents-ask-devtools-detail = { $agent } může číst zprávy konzole a síťový provoz stránek webu { $site } a spouštět na těchto stránkách skripty. Zprávy konzole, síťový provoz i skripty se mohou dostat k údajům o účtu, přihlašovacím kódům nebo k tomu, co píšete. { -brand-short-name } si vaši odpověď zapamatuje. Změnit ji můžete v Nastavení › Agenti.
agents-ask-devtools-detail-site = { $agent } může číst zprávy konzole a síťový provoz stránek webu { $site } a spouštět na těchto stránkách skripty. Zprávy konzole, síťový provoz i skripty se mohou dostat k údajům o účtu, přihlašovacím kódům nebo k tomu, co píšete. { -brand-short-name } si vaši odpověď pro { $site } zapamatuje. Změnit ji můžete v Nastavení › Agenti.
agents-ask-markup = Agent „{ $agent }“ chce na { $site } číst a přidávat poznámky Markupu.
agents-ask-remove-notes = Agent „{ $agent }“ chce odebrat poznámky Markupu, které sám nepřidal.
agents-ask-remembered = { -brand-short-name } si vaši odpověď zapamatuje. Změnit ji můžete v Nastavení › Agenti.
agents-ask-remembered-site = { -brand-short-name } si vaši odpověď pro { $site } zapamatuje. Změnit ji můžete v Nastavení › Agenti.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] Aplikace { -brand-short-name } zablokovala nahrazený soubor
        [few] Aplikace { -brand-short-name } zablokovala nahrazené soubory
        [many] Aplikace { -brand-short-name } zablokovala nahrazené soubory
       *[other] Aplikace { -brand-short-name } zablokovala nahrazené soubory
    }
agents-files-replaced =
    { $count ->
        [one] Agent „{ $agent }“ požádal o nahrání souboru { $files } na { $site }. Poté, co aplikace { -brand-short-name } nahrávání zkontrolovala, nahradil soubor { $files } jiný soubor, a proto aplikace { -brand-short-name } náhradu zablokovala.
        [few] Agent „{ $agent }“ požádal o nahrání souborů { $files } na { $site }. Poté, co aplikace { -brand-short-name } nahrávání zkontrolovala, nahradily soubory { $files } jiné soubory, a proto aplikace { -brand-short-name } náhrady zablokovala.
        [many] Agent „{ $agent }“ požádal o nahrání souborů { $files } na { $site }. Poté, co aplikace { -brand-short-name } nahrávání zkontrolovala, nahradily soubory { $files } jiné soubory, a proto aplikace { -brand-short-name } náhrady zablokovala.
       *[other] Agent „{ $agent }“ požádal o nahrání souborů { $files } na { $site }. Poté, co aplikace { -brand-short-name } nahrávání zkontrolovala, nahradily soubory { $files } jiné soubory, a proto aplikace { -brand-short-name } náhrady zablokovala.
    }
agents-files-replaced-settings = Nastavení agentů
agents-files-replaced-dismiss = Zavřít

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agent „{ $agent }“ chce z { $site } otevřít aplikaci.
agents-ask-app-detail-named = Web { $site } žádá o otevření odkazu { $scheme } v aplikaci { $app }. Volba Povolit otevře jen tento odkaz:
agents-ask-app-detail = Web { $site } žádá o otevření odkazu { $scheme } v jiné aplikaci. Volba Povolit otevře jen tento odkaz:
agents-ask-app-always-allow = Vždy povolit odkazy { $scheme }
agents-ask-app-always-deny = Vždy zakázat odkazy { $scheme }
agents-ask-app-always-allow-site = Vždy povolit odkazy { $scheme } z { $site }
agents-ask-app-always-deny-site = Vždy zakázat odkazy { $scheme } z { $site }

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
        [one] Web { $site } nabízí agentovi „{ $agent }“ { $count } nástroj: { $tools }. Umožnit agentovi { $agent } tento nástroj vidět a používat?
        [few] Web { $site } nabízí agentovi „{ $agent }“ { $count } nástroje: { $tools }. Umožnit agentovi { $agent } tyto nástroje vidět a používat?
        [many] Web { $site } nabízí agentovi „{ $agent }“ { $count } nástroje: { $tools }. Umožnit agentovi { $agent } tyto nástroje vidět a používat?
       *[other] Web { $site } nabízí agentovi „{ $agent }“ { $count } nástrojů: { $tools }. Umožnit agentovi { $agent } tyto nástroje vidět a používat?
    }
agents-ask-tools-more = Web { $site } nabízí agentovi „{ $agent }“ nástroje (celkem { $count }): { $tools } a další ({ $more }). Umožnit agentovi { $agent } tyto nástroje vidět a používat?
agents-ask-tools-detail = Tyto nástroje a jejich popisy napsal web { $site }. { -brand-short-name } se dál zeptá, než nástroj odešle cokoli, na co se má podle vašeho nastavení pro { $site } ptát.
agents-ask-tool-call = Agent „{ $agent }“ chce použít nástroj „{ $tool }“ webu { $site }.
agents-ask-tool-call-detail = Tento nástroj spouští vlastní kód webu { $site } a nástroj může dělat vše, co může váš účet na { $site }. Web { $site } nástroj popisuje takto: { $description }
agents-ask-tool-call-detail-undescribed = Tento nástroj spouští vlastní kód webu { $site } a nástroj může dělat vše, co může váš účet na { $site }. Web { $site } nástroj popisuje takto: (bez popisu)
agents-ask-tool-call-sends = Nástroj by odeslal: { $sent }
agents-ask-tool-always-allow = Vždy povolit „{ $tool }“
agents-ask-tool-always-allow-site = Vždy povolit „{ $tool }“ na { $site }
agents-ask-tools-always-deny = Vždy zakázat nástroje tohoto webu
agents-ask-tools-always-deny-site = Vždy zakázat nástroje webu { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agent „{ $agent }“ se chystá odeslat:
agents-ask-writes-detail = Tyto požadavky odeslalo kliknutí nebo psaní na stránce. Povolit je?
agents-ask-writes-detail-late = Tyto požadavky odeslala stránka, na které agent klikal nebo psal, až poté, co agent skončil. Povolit je?
# The last line of the list of requests.
agents-ask-writes-more = a další ({ $count })
agents-ask-writes-always-allow = Vždy povolit zápisy
agents-ask-writes-always-deny = Vždy zakázat zápisy
agents-ask-writes-always-allow-sites = Vždy povolit zápisy na { $sites }
agents-ask-writes-always-deny-sites = Vždy zakázat zápisy na { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Spárovat agenta „{ $agent }“ s aplikací { -brand-short-name }?
agents-pair-detail = Agent dostane samostatné okno a Workspace a může ve Workspacu prohlížet web, zatímco se díváte.
agents-pair-again = Agent „{ $agent }“ už byl dříve spárován. Workspacy a oprávnění z předchozích relací zůstávají zachovány.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Izolovaný
agents-pair-asked-isolated = Agent { $agent } požádal o izolovaný Workspace. Agent začíná odhlášený ze všech webů.
agents-pair-asked-shared = Agent { $agent } požádal o sdílený Workspace. Agent může na každém webu používat vaše přihlášení.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Raději agentovi umožnit používat moje přihlášení
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Raději Workspace izolovat, aby agent začínal odhlášený
agents-pair-deny = Zakázat
agents-pair-allow = Spárovat

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Úkol: { $task }
agents-pair-fact-client = Klient: { $client }
agents-pair-fact-dir = Spuštěno ve složce: { $dir }
agents-pair-fact-started = Spuštěno: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } ovládá tento Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } ovládá tento Workspace.
agents-overlay-stopped = Zastavili jste agenta { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Zastavili jste agenta { $agent }. Agent nemůže nic dělat, dokud nestisknete Pokračovat.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } na vás čeká: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Tato stránka chce, abyste potvrdili, že jste člověk. Převezměte ovládání a potvrďte to.
agents-overlay-take = Převzít ovládání
agents-overlay-take-tooltip = Pozastavit agenta a používat tento Workspace sami. Až skončíte, vraťte Workspace agentovi.
agents-overlay-stop = Zastavit agenta
agents-overlay-stop-label = Zastavit agenta { $agent }
agents-overlay-stop-tooltip = Zastavit agenta a ukončit to, co dělá. Agent nemůže nic dělat, dokud nestisknete Pokračovat.
agents-overlay-resume = Pokračovat
agents-overlay-resume-label = Nechat pokračovat agenta { $agent }
agents-overlay-resume-tooltip = Umožnit agentovi znovu pracovat v tomto Workspacu.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Být ohleduplný: nejvýše { $rate } akce za sekundu na každém webu
        [few] Být ohleduplný: nejvýše { $rate } akce za sekundu na každém webu
        [many] Být ohleduplný: nejvýše { $rate } akce za sekundu na každém webu
       *[other] Být ohleduplný: nejvýše { $rate } akcí za sekundu na každém webu
    }
agents-bar-you-control = Tento Workspace ovládáte vy.
agents-bar-give-back = Vrátit Workspace agentovi { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Tento Workspace ovládáte vy. Tlačítko Vrátit Workspace agentovi { $agent } je nad stránkou.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Kliká
agents-did-click = Kliknuto
agents-doing-type = Píše
agents-did-type = Napsáno
agents-doing-fill-form = Vyplňuje formulář
agents-did-fill-form = Formulář vyplněn
agents-doing-select-option = Vybírá možnost
agents-did-select-option = Možnost vybrána
agents-doing-press-keys = Mačká klávesy
agents-did-press-keys = Klávesy stisknuty
agents-doing-scroll = Posouvá stránku
agents-did-scroll = Stránka posunuta
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Odpovídá stránce
agents-did-answer-dialog = Dialog zodpovězen
agents-doing-upload = Nahrává soubor
agents-did-upload = Soubor nahrán
agents-doing-read-notes = Čte poznámky Markupu
agents-did-read-notes = Poznámky Markupu přečteny
agents-doing-add-note = Přidává poznámku Markupu
agents-did-add-note = Poznámka Markupu přidána
agents-doing-reply-note = Odpovídá na poznámku Markupu
agents-did-reply-note = Odpověď na poznámku Markupu přidána
agents-doing-remove-note = Odebírá poznámku Markupu
agents-did-remove-note = Poznámka Markupu odebrána
agents-doing-list-requests = Čte síťové požadavky
agents-did-list-requests = Síťové požadavky přečteny
agents-doing-read-request = Čte síťový požadavek
agents-did-read-request = Síťový požadavek přečten
agents-doing-read-page = Čte stránku
agents-did-read-page = Stránka přečtena
# The agent takes a screenshot.
agents-doing-screenshot = Dívá se na stránku
agents-did-screenshot = Stránka prohlédnuta
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Čte stránku
agents-did-read-new-page = Stránka přečtena
agents-doing-wait = Čeká na stránku
agents-did-wait = Čekání na stránku skončilo
agents-doing-read-console = Čte konzoli
agents-did-read-console = Konzole přečtena
agents-doing-run-script = Spouští skript
agents-did-run-script = Skript spuštěn
agents-doing-read-styles = Čte styly
agents-did-read-styles = Styly přečteny
agents-doing-open-tab = Otevírá panel
agents-did-open-tab = Panel otevřen
agents-doing-navigate = Přechází na stránku
agents-did-navigate = Přechod na stránku dokončen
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

agents-access-heading = Přístup agentů
agents-access-switch = Umožnit AI agentům používat { -brand-short-name }
agents-status-off = K aplikaci { -brand-short-name } se nemůže připojit žádný AI agent.
agents-status-on = Zapnuto.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Zapnuto. Spárován { $count } agent.
        [few] Zapnuto. Spárováni { $count } agenti.
        [many] Zapnuto. Spárováno { $count } agenta.
       *[other] Zapnuto. Spárováno { $count } agentů.
    }
agents-status-on-none = Zapnuto. Zatím nejsou spárováni žádní agenti.
agents-problem = Přístup agentů se nepodařilo spustit.
agents-problem-file = Přístup agentů se nepodařilo spustit: { -brand-short-name } nemůže přečíst svůj seznam spárovaných agentů.
agents-problem-directory = Přístup agentů se nepodařilo spustit: { -brand-short-name } nemůže svou složku agentů nastavit jako soukromou.
agents-page-tools-switch = Umožnit webům nabízet nástroje agentům
agents-page-tools-description = Web může AI agentům nabízet akce, například hledání nebo přidání do košíku.
agents-page-tools-description-off = Web může AI agentům nabízet akce, například hledání nebo přidání do košíku. Pokud chcete toto nastavení změnit, zapněte přístup agentů.
agents-tailnet-switch = Umožnit AI agentům ve vašem tailnetu používat { -brand-short-name }
agents-tailnet-switch-off = Pokud chcete toto nastavení změnit, zapněte přístup agentů.
agents-tailnet-switch-off-kept = { -brand-short-name } uchovává vaše přihlášení k Tailscale a nastavení. Pokud chcete toto nastavení změnit, zapněte přístup agentů.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Limity pro každého agenta
agents-polite-rate-label = Rychlostní limit pro ohleduplné agenty
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Dokud je na překryvu agenta zaškrtnuto Být ohleduplný, agent na jednom webu provede nejvýše tolik akcí za sekundu.
agents-polite-rate-error = Zadejte celé číslo od 1 do 100.
agents-wait-label = Jak dlouho agenti čekají na vaši odpověď
agents-wait-description = Když agent požádá o nějakou akci, { -brand-short-name } zobrazí dotaz a agent takto dlouho čeká na vaši odpověď.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minuta
        [few] { $count } minuty
        [many] { $count } minuty
       *[other] { $count } minut
    }
agents-wait-hours =
    { $count ->
        [one] { $count } hodina
        [few] { $count } hodiny
        [many] { $count } hodiny
       *[other] { $count } hodin
    }
agents-retention-label = Mazat nepoužívané Workspacy agentů
agents-retention-description = Když Workspace agenta takto dlouho nepoužije žádná relace, { -brand-short-name } smaže Workspace i panely v něm.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Po { $count } dni
        [few] Po { $count } dnech
        [many] Po { $count } dne
       *[other] Po { $count } dnech
    }
agents-retention-never = Nikdy
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Umožnit WebDriveru používat cookies vašich Workspaců
agents-webdriver-cookies-description = Panelům, které otevře WebDriver, dává { -brand-short-name } samostatný Workspace se samostatnými cookies. Se zapnutým nastavením získají skripty WebDriveru vaše přihlášení.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Nepřipojeno.
agents-client-connected = Připojeno.
agents-client-changed = Tato aplikace má položku { -brand-short-name }, kterou jste změnili. Tlačítko Připojit položku nahradí.
agents-client-moved = Tato aplikace odkazuje na aplikaci { -brand-short-name }, která byla přesunuta. Tlačítko Připojit položku aplikace aktualizuje.
agents-client-broken = Tato aplikace odkazuje na aplikaci { -brand-short-name }, která na tomto zařízení není. Tlačítko Opravit ji nasměruje na tuto instalaci aplikace { -brand-short-name }.
agents-client-missing = Na tomto zařízení nenalezeno.
agents-client-unreadable = { -brand-short-name } nemůže přečíst nastavení této aplikace, takže ho ponechává beze změny.
agents-client-connect = Připojit
agents-client-connect-label = Připojit { $app }
agents-client-disconnect = Odpojit
agents-client-disconnect-label = Odpojit { $app }
agents-client-fix = Opravit
agents-client-fix-label = Opravit { $app }
agents-client-not-changed = Nastavení aplikace { $app } se nepodařilo změnit. { -brand-short-name } přidejte ručně pomocí cesty nebo JSON níže.
agents-client-claude-code-connected = Claude Code je připojen. Aby mohl { -brand-short-name } používat, spusťte novou relaci Claude Code.
agents-client-claude-code-disconnected = Claude Code je odpojen. Aby přestal { -brand-short-name } používat, spusťte novou relaci Claude Code.
agents-client-claude-desktop-connected = Claude Desktop je připojen. Aby mohl { -brand-short-name } používat, ukončete Claude Desktop a znovu ho otevřete.
agents-client-claude-desktop-disconnected = Claude Desktop je odpojen. Aby přestal { -brand-short-name } používat, ukončete Claude Desktop a znovu ho otevřete.
agents-client-chatgpt-connected = Desktopová aplikace ChatGPT a Codex jsou připojeny. Aby mohly { -brand-short-name } používat, restartujte aplikaci ChatGPT nebo Codex.
agents-client-chatgpt-disconnected = Desktopová aplikace ChatGPT a Codex jsou odpojeny. Aby obě přestaly { -brand-short-name } používat, restartujte aplikaci ChatGPT i Codex.
agents-client-cursor-connected = Cursor je připojen. Aby mohl { -brand-short-name } používat, restartujte Cursor.
agents-client-cursor-disconnected = Cursor je odpojen. Aby přestal { -brand-short-name } používat, restartujte Cursor.
agents-client-mistral-connected = Mistral Vibe je připojen. Aby mohl { -brand-short-name } používat, spusťte novou relaci Vibe.
agents-client-mistral-disconnected = Mistral Vibe je odpojen. Aby přestal { -brand-short-name } používat, spusťte novou relaci Vibe.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME přenáší každé nové okno do popředí, takže když AI aplikace spustí { -brand-short-name }, otevře se { -brand-short-name } nad oknem, ve kterém pracujete. Pokud má { -brand-short-name } zůstat za oknem, ve kterém pracujete, spusťte { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Zkopírováno
agents-copy-failed = Nepodařilo se zkopírovat. Text je vybraný.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Zatím žádní spárovaní agenti
agents-list-empty-body = V tomto seznamu se zobrazí agenti, které spárujete.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
        [few] { $count } Workspacy.
        [many] { $count } Workspacu.
       *[other] { $count } Workspaců.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Tento agent nemá žádná pravidla webů.
        [one] Tento agent má { $count } pravidlo webu.
        [few] Tento agent má { $count } pravidla webů.
        [many] Tento agent má { $count } pravidla webů.
       *[other] Tento agent má { $count } pravidel webů.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Na ostatních webech je pro Otevírat stránky nastaveno { $open ->
        [allow] Povolit
        [deny] Zakázat
       *[ask] Zeptat se
    } a pro Provádět změny { $changes ->
        [allow] Povolit
        [deny] Zakázat
       *[ask] Zeptat se
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Na ostatních webech je pro Otevírat stránky nastaveno { $open ->
        [allow] Povolit
        [deny] Zakázat
       *[ask] Zeptat se
    }, pro Provádět změny { $changes ->
        [allow] Povolit
        [deny] Zakázat
       *[ask] Zeptat se
    } a pro Nástroje webu { $tools ->
        [off] Vypnuto
        [on] Zapnuto
       *[ask] Zeptat se
    }.
# A link to the agent's page.
agents-row-permissions = Oprávnění
agents-row-permissions-label = Oprávnění agenta { $agent }
agents-row-unpair = Zrušit spárování
agents-row-unpair-label = Zrušit spárování agenta { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agenti
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Nastavení
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Oprávnění
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Zrušit spárování
agents-page-unpair-note = Zrušením spárování se agent odpojí a jeho oprávnění se smažou.
agents-page-unpair = Zrušit spárování agenta { $agent }
agents-unpair-title = Zrušit spárování agenta { $agent }?
agents-unpair-body = { $agent } se hned odpojí a { -brand-short-name } smaže oprávnění agenta. Aby mohl agent { -brand-short-name } znovu používat, musí se spárovat znovu.
agents-unpair-ok = Zrušit spárování
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Smazat také Workspace tohoto agenta a panely v něm
        [few] Smazat také { $count } Workspacy tohoto agenta a panely v nich
        [many] Smazat také { $count } Workspacu tohoto agenta a panely v nich
       *[other] Smazat také { $count } Workspaců tohoto agenta a panely v nich
    }
agents-unpaired = Spárování agenta { $agent } bylo zrušeno. Spojení agenta je ukončeno.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace bez názvu

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Zeptat se
agents-setting-allow = Povolit
agents-setting-deny = Zakázat
agents-every-site = Každý web
agents-every-site-note = Web s vlastním pravidlem níže se u každého nastavení, které pravidlo mění, řídí tímto pravidlem.
agents-open-name = Otevírat stránky
agents-open-every-label = Otevírat stránky na každém webu
agents-open-every-ask = { -brand-short-name } se vás zeptá, když agent otevře web poprvé, a vaše odpověď se stane vlastním pravidlem tohoto webu.
agents-open-every-allow = Agent otevírá a čte stránky webu bez dotazu, s výjimkou služby na tomto zařízení nebo jiného zařízení ve vaší místní síti.
agents-open-every-deny = Agent nemůže otevřít web, který nemá vlastní pravidlo.
agents-changes-name = Provádět změny
agents-changes-every-label = Provádět změny na každém webu
agents-changes-every-ask = { -brand-short-name } se vás zeptá, než agent odešle formulář nebo na webu provede jinou změnu.
agents-changes-every-allow = Agent odesílá formuláře a provádí na webu další změny bez dotazu.
agents-changes-every-deny = Agent nemůže odesílat formuláře ani na webu provádět jiné změny.
agents-tools-heading = Nástroje webu
agents-tools-label = Nástroje webu pro tohoto agenta
agents-tools-off = Vypnuto
agents-tools-ask = Zeptat se
agents-tools-on = Zapnuto
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Vypnuto: Tento agent nikdy nevidí nástroje žádného webu. { -brand-short-name } uchovává nastavení tohoto agenta pro jednotlivé weby i zapamatované nástroje.
agents-tools-ask-note = Zeptat se: { -brand-short-name } se vás zeptá před každým voláním nástroje, které tento agent provede. Vlastní pravidlo webu níže může nástroje tohoto webu povolit nebo zablokovat.
agents-tools-on-note = Zapnuto: Volání nástrojů se řídí úrovní přístupu k webu. Zapamatované nástroje se spouštějí bez dotazu. Vlastní pravidlo webu níže může nástroje tohoto webu povolit nebo zablokovat.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Zapněte „Umožnit webům nabízet nástroje agentům“, aby tento agent mohl používat nástroje, které weby nabízejí.
agents-tools-hint-go = Přejít do Nastavení › Agenti
agents-notes-heading = Poznámky Markupu
agents-notes-remove-label = Odebírat poznámky, které agent nepřidal
agents-notes-remove-what = Jestli agent může odebírat poznámky, které jste přidali vy, jiní lidé nebo jiní agenti.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Weby s vlastními pravidly
agents-rules-add = Přidat web
agents-rules-empty-title = Zatím žádná pravidla webů
agents-rules-empty-body = Vaše odpovědi na dotazy aplikace { -brand-short-name } se tady zobrazí jako pravidla.
agents-rules-search = Najít pravidlo webu
# The name of the choice of which rules the list shows.
agents-rules-filter = Zobrazit
agents-rules-filter-all = Všechna pravidla
agents-rules-filter-open-allowed = Otevírat stránky: povoleno
agents-rules-filter-open-denied = Otevírat stránky: zakázáno
agents-rules-filter-changes-allowed = Provádět změny: povoleno
agents-rules-filter-changes-denied = Provádět změny: zakázáno
agents-rules-filter-files = S pravidlem pro soubory, nástroje pro vývojáře nebo aplikace
agents-rules-filter-tools = Nástroje webu: povoleno
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Dotazu „{ $query }“ neodpovídají žádná pravidla.
agents-rules-none-of-kind = Žádná pravidla tohoto druhu.
agents-rules-clear = Vymazat
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Zobrazit další ({ $count })
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Právě přidáno
# Opens a rule's settings.
agents-rule-change = Změnit pravidlo
agents-rule-label = Pravidlo pro { $site }
agents-rule-remove = Odebrat pravidlo
agents-rule-remove-label = Odebrat pravidlo pro { $site }
agents-rule-removed = Pravidlo pro { $site } bylo odebráno. Teď tam platí výchozí nastavení.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Pravidlo pro { $site } bylo odebráno. Teď tam platí pravidlo pro { $parent }.
agents-not-saved = Tuto změnu se nepodařilo uložit.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Agent může { $can }.
agents-rule-summary-cannot = Agent nemůže { $cannot }.
agents-rule-summary-both = Agent může { $can }, ale nemůže { $cannot }.
agents-rule-can-open = otevírat stránky webu
agents-rule-cannot-open = otevírat stránky webu
agents-rule-can-changes = provádět změny
agents-rule-cannot-changes = provádět změny
agents-rule-can-download = stahovat soubory
agents-rule-cannot-download = stahovat soubory
agents-rule-can-upload =
    { $count ->
        [one] nahrávat z { $count } složky
        [few] nahrávat ze { $count } složek
        [many] nahrávat z { $count } složky
       *[other] nahrávat z { $count } složek
    }
agents-rule-cannot-upload = nahrávat soubory
agents-rule-can-devtools = používat nástroje pro vývojáře
agents-rule-cannot-devtools = používat nástroje pro vývojáře
agents-rule-can-markup = používat poznámky Markupu
agents-rule-cannot-markup = používat poznámky Markupu
agents-rule-can-apps =
    { $count ->
        [one] otevírat { $count } další aplikaci
        [few] otevírat { $count } další aplikace
        [many] otevírat { $count } další aplikace
       *[other] otevírat { $count } dalších aplikací
    }
agents-rule-cannot-apps =
    { $count ->
        [one] otevírat { $count } další aplikaci
        [few] otevírat { $count } další aplikace
        [many] otevírat { $count } další aplikace
       *[other] otevírat { $count } dalších aplikací
    }
agents-rule-cannot-any-app = otevírat jiné aplikace
agents-rule-can-tools = používat nástroje webu
agents-rule-cannot-tools = používat nástroje webu
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = Počet zapamatovaných nástrojů webu: { $count }.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Stejně jako každý web ({ $answer ->
        [allow] Povolit
        [deny] Zakázat
       *[ask] Zeptat se
    })
agents-rule-open-what = Jestli agent může otevírat a číst stránky webu.
agents-rule-open-label = Otevírat stránky na { $site }
agents-rule-changes-what = Jestli agent může odesílat formuláře a provádět na webu další změny.
agents-rule-changes-label = Provádět změny na { $site }
agents-rule-downloads-name = Stahování
agents-rule-downloads-what = Jestli agent může ukládat soubory z webu na toto zařízení.
agents-rule-downloads-label = Stahování na { $site }
agents-rule-uploads-name = Nahrávání
agents-rule-uploads-what = Jestli agent může posílat soubory z tohoto zařízení na web.
agents-rule-uploads-label = Nahrávání na { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Povolit z { $count } složky
        [few] Povolit ze { $count } složek
        [many] Povolit z { $count } složky
       *[other] Povolit z { $count } složek
    }
agents-rule-devtools-name = Nástroje pro vývojáře
agents-rule-devtools-what = Jestli agent může číst zprávy konzole a síťový provoz stránek webu a spouštět na těchto stránkách skripty.
agents-rule-devtools-label = Nástroje pro vývojáře na { $site }
agents-rule-markup-name = Poznámky Markupu
agents-rule-markup-what = Jestli agent může číst poznámky na stránkách webu, přidávat poznámky a odpovědi, odškrtávat úkoly a odebírat vlastní poznámky.
agents-rule-markup-label = Poznámky Markupu na { $site }
agents-rule-apps-name = Aplikace
agents-rule-apps-what = Jestli agent může otevírat odkazy z webu v jiné aplikaci, například v Zoomu.
agents-rule-apps-label = Aplikace na { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } aplikace
        [few] { $count } aplikace
        [many] { $count } aplikace
       *[other] { $count } aplikací
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Odkazy { $scheme } z { $site }
agents-rule-tools-name = Nástroje webu
agents-rule-tools-what = Jestli agent může používat nástroje, které web agentům nabízí.
agents-rule-tools-label = Nástroje webu na { $site }
agents-rule-tools-allowed = Povoleno
agents-rule-tools-blocked = Blokováno
agents-rule-tools-cannot-open = Agent nemůže otevřít { $site }, takže mu web { $site } nemůže nabízet nástroje.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Nástroje na { $site } byly zablokovány. Zapomenut { $count } zapamatovaný nástroj.
        [few] Nástroje na { $site } byly zablokovány. Zapomenuty { $count } zapamatované nástroje.
        [many] Nástroje na { $site } byly zablokovány. Zapomenuto { $count } zapamatovaného nástroje.
       *[other] Nástroje na { $site } byly zablokovány. Zapomenuto { $count } zapamatovaných nástrojů.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Na { $site } zapomenut { $count } zapamatovaný nástroj.
        [few] Na { $site } zapomenuty { $count } zapamatované nástroje.
        [many] Na { $site } zapomenuto { $count } zapamatovaného nástroje.
       *[other] Na { $site } zapomenuto { $count } zapamatovaných nástrojů.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Zapamatované nástroje
agents-remembered-label = Zapamatované nástroje na { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Zatím žádné. { -brand-short-name } si nástroj zapamatuje, když v jeho dotazu zvolíte Vždy povolit. Dotaz se zobrazuje, dokud je nastavení Nástroje webu tohoto agenta Zapnuto.
agents-remembered-only-on = { -brand-short-name } používá zapamatované nástroje, jen dokud je nastavení Nástroje webu tohoto agenta Zapnuto.
agents-remembered-remove-label = Odebrat { $tool } z { $site }
agents-remembered-forgot = Nástroj { $tool } na { $site } byl zapomenut. { -brand-short-name } se příště zeptá.
agents-upload-folders-title = Složky pro nahrávání
agents-upload-folders-label = Složky pro nahrávání na { $site }
agents-upload-folder-remove-label = Odebrat { $path } z { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = a složky v ní
agents-upload-folder-only = jen tato složka
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Jen tato složka
agents-upload-folder-narrow-label = Povolit jen soubory přímo ve složce { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Web nebo adresa
agents-add-name = Přidat pravidlo webu
agents-add-error = Zadejte web, například ebay.co.uk, nebo vložte adresu.
agents-add-open-label = Otevírat stránky na novém webu
agents-add-open-allow = Otevírat stránky: Povolit
agents-add-open-deny = Otevírat stránky: Zakázat
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Platí pro
agents-add-scope-site = Celý web
agents-add-empty = Zadejte web, nebo vložte adresu z panelu agenta.
agents-add-exists = { $name } už pravidlo má.
agents-add-show-rule = Zobrazit pravidlo
agents-add-covers-host = Pravidlo platí pro { $name } a každou adresu pod ní.
agents-add-covers-suffix = Pravidlo platí jen pro { $site }. Každý web pod { $site }, například example.{ $site }, má vlastní pravidla.
agents-add-covers-site = Pravidlo platí pro { $site } a každou adresu pod ním.
agents-add-covers-site-example = Pravidlo platí pro { $site } a každou adresu pod ním, například www.{ $site }.
agents-add-covers-site-unless = Pravidlo platí pro { $site } a každou adresu pod ním, pokud adresa nemá vlastní pravidlo.
agents-add-covers-site-example-unless = Pravidlo platí pro { $site } a každou adresu pod ním, například www.{ $site }, pokud adresa nemá vlastní pravidlo.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } je součástí webu { $site }.
agents-added = Přidáno: { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Zapnuto. Připojeno k { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Zapnuto. Připojeno k { $tailnet } jako { $login }.
agents-tailnet-connecting = Připojování k vašemu tailnetu…
agents-tailnet-failed = Pomocnému programu Tailscale aplikace { -brand-short-name } se nepodařilo připojit k vašemu tailnetu.
agents-tailnet-sign-in = Přihlásit se k Tailscale
agents-tailnet-sign-in-key = Přihlásit se souborem s ověřovacím klíčem…
agents-tailnet-sign-in-failed = Od Tailscale se nepodařilo získat přihlašovací odkaz. Zkuste to znovu.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Vyberte soubor s ověřovacím klíčem Tailscale
agents-tailnet-key-failed = Přihlášení ověřovacím klíčem se nezdařilo. Zkuste to znovu.
agents-tailnet-turn-on-failed = Přístup agentů přes Tailscale se nepodařilo zapnout. Zkontrolujte, že toto zařízení dovoluje pomocnému programu Tailscale aplikace { -brand-short-name } spustit se při přihlášení, a zkuste to znovu.
agents-tailnet-turn-off-failed = Přístup agentů přes Tailscale se nepodařilo úplně vypnout. Zkuste to znovu.
agents-tailnet-off-title = Vypnout přístup agentů přes Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } opustí váš tailnet a vymaže přihlášení i veškeré nastavení v části Podrobnosti Tailscale: kdo se může připojit, co mohou agenti dělat na webech, weby v části Rozšířené a aplikace, které se připojily.
agents-tailnet-off-ok = Vypnout a vymazat
agents-tailnet-helper-note = Pomocný program Tailscale aplikace { -brand-short-name } nechává přístup agentů přes Tailscale zapnutý i po ukončení aplikace { -brand-short-name } a znovu se spustí, když se k tomuto zařízení přihlásíte.
agents-tailnet-save-failed = Změnu se nepodařilo uložit. Zkuste to znovu.
agents-tailnet-list-not-sent = Změna je uložená, ale pomocný program Tailscale aplikace { -brand-short-name } nedostal nový seznam toho, kdo se může připojit. Zkuste to znovu.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agenti ve vašem tailnetu se k aplikaci { -brand-short-name } dostanou na této adrese:
agents-tailnet-address-label = Adresa aplikace { -brand-short-name } v tailnetu
agents-tailnet-address-copy-label = Kopírovat adresu aplikace { -brand-short-name } v tailnetu
agents-tailnet-copy = Kopírovat
agents-tailnet-apps-setup = Pokyny k nastavení AI aplikací
agents-tailnet-app-claude-code-note = Spusťte tento příkaz v terminálu.
agents-tailnet-app-cursor-note = Přidejte toto do souboru mcp.json aplikace Cursor.
agents-tailnet-app-codex-note = Přidejte toto do souboru config.toml aplikace Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Jiné aplikace
agents-tailnet-app-other-note = V aplikaci, která spouští jen místní servery MCP, přidejte server, který spouští tento příkaz.
agents-tailnet-config-label = Konfigurace pro { $app }
agents-tailnet-config-copy-label = Kopírovat konfiguraci pro { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Kdo se může připojit
agents-tailnet-who-people = Zařízení těchto lidí
agents-tailnet-who-devices = A navíc tato zařízení
agents-tailnet-who-select-all = Vybrat vše
agents-tailnet-who-select-none = Nic
agents-tailnet-who-you = Vy
agents-tailnet-who-you-login = Vy ({ $login })
agents-tailnet-who-tag = Zařízení se štítkem { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Zařízení se štítkem { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Nic
agents-tailnet-picked-none-added = Nic nepřidáno
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } člověk
        [few] { $count } lidé
        [many] { $count } člověka
       *[other] { $count } lidí
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } štítek
        [few] { $count } štítky
        [many] { $count } štítku
       *[other] { $count } štítků
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } zařízení
        [few] { $count } zařízení
        [many] { $count } zařízení
       *[other] { $count } zařízení
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } a { $second }
agents-tailnet-picked-three = { $first }, { $second } a { $third }
agents-tailnet-tag-warning = Připojit se může každé zařízení s tímto štítkem, včetně zařízení přidaných později.
agents-tailnet-user-warning = Zařízení tohoto člověka dostanou stejný přístup jako vaše zařízení.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Co mohou agenti dělat na webech
agents-tailnet-access-full = Číst a jednat
agents-tailnet-access-full-description = Agenti mohou otevřít jakýkoli web, který jste nezablokovali, a klikat, psát a odesílat formuláře.
agents-tailnet-access-read-only = Jen číst
agents-tailnet-access-read-only-description = Agenti mohou otevřít jakýkoli web, který jste nezablokovali, a číst jeho stránky, ale nikdy neklikají, nepíšou ani neodesílají formuláře.
agents-tailnet-downloads-switch = Agenti mohou stahovat soubory
agents-tailnet-uploads-switch = Agenti mohou nahrávat soubory z vybrané složky
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Vyberte složku, ze které mohou agenti nahrávat soubory
agents-tailnet-uploads-folder = Agenti mohou nahrávat soubory ze složky { $folder }.
agents-tailnet-devtools-switch = Agenti mohou používat nástroje pro vývojáře
agents-tailnet-isolated-switch = Agenti pracují v izolovaném Workspacu
agents-tailnet-isolated-note = Izolovaný Workspace má vlastní přihlášení a cookies, takže agenti nemohou používat ta vaše.
agents-tailnet-combination-warning = Agenti jednají na webech s vašimi přihlášeními, takže kterákoli stránka, kterou agent čte, by ho mohla přimět dělat věci ve vašich účtech, zatímco se nikdo nedívá.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Weby, které mohou agenti používat
agents-tailnet-sites-use-empty = Agenti se na každém webu řídí nastavením výše. Přidejte web, pokud mu chcete dát vlastní nastavení.
agents-tailnet-sites-local-note = Pokud chcete agentům umožnit přístup k zařízení ve vaší místní síti, přidejte adresu zařízení, například 192.168.1.7.
agents-tailnet-sites-blocked-heading = Weby, které agenti nemohou otevřít
agents-tailnet-sites-blocked-empty = Žádný web není blokován.
agents-tailnet-sites-add = Přidat web…
agents-tailnet-sites-edit = Upravit…
agents-tailnet-sites-edit-label = Upravit { $site }
agents-tailnet-sites-remove = Odebrat
agents-tailnet-sites-remove-label = Odebrat { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agenti mohou { $allowed }.
agents-tailnet-site-summary-none = { $level }. Žádné stahování, nahrávání ani nástroje pro vývojáře.
agents-tailnet-site-can-download = stahovat soubory
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = nahrávat soubory ze složky { $folder }
agents-tailnet-site-can-devtools = používat na webu nástroje pro vývojáře
agents-tailnet-dialog-use-title = Weby, které mohou agenti používat
agents-tailnet-dialog-blocked-title = Weby, které agenti nemohou otevřít
agents-tailnet-dialog-site = Web
agents-tailnet-dialog-site-error = Zadejte web, například example.com, nebo adresu, například 192.168.1.7.
agents-tailnet-dialog-access = Přístup
agents-tailnet-dialog-downloads = Stahování
agents-tailnet-dialog-uploads = Nahrávání
agents-tailnet-dialog-devtools = Nástroje pro vývojáře
agents-tailnet-dialog-allow = Povolit
agents-tailnet-dialog-deny = Zakázat
agents-tailnet-dialog-add = Přidat
agents-tailnet-dialog-save = Uložit
agents-tailnet-dialog-cancel = Zrušit

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Aplikace, které se připojily
agents-tailnet-entries-empty = Zatím se nepřipojila žádná aplikace.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } na zařízení { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
        [few] { $count } Workspacy
        [many] { $count } Workspacu
       *[other] { $count } Workspaců
    }
agents-tailnet-entry-stop = Zastavit
agents-tailnet-entry-stop-label = Zastavit: { $name }
agents-tailnet-entry-resume = Pokračovat
agents-tailnet-entry-resume-label = Nechat pokračovat: { $name }
agents-tailnet-entry-delete = Smazat Workspacy
agents-tailnet-entry-delete-label = Smazat Workspacy aplikace { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Smazat Workspace aplikace { $name }?
        [few] Smazat { $count } Workspacy aplikace { $name }?
        [many] Smazat { $count } Workspacu aplikace { $name }?
       *[other] Smazat { $count } Workspaců aplikace { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } smaže také každý panel ve Workspacu.
        [few] { -brand-short-name } smaže také každý panel ve Workspacech.
        [many] { -brand-short-name } smaže také každý panel ve Workspacech.
       *[other] { -brand-short-name } smaže také každý panel ve Workspacech.
    }
agents-tailnet-delete-ok = Smazat

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Připojit AI aplikaci
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Pokyny k nastavení AI aplikací
# Connect is the button beside each app in the list.
agents-clients-note = Tlačítko Připojit přidá { -brand-short-name } do nastavení aplikace, takže aplikace může { -brand-short-name } používat, dokud je přístup agentů zapnutý.
agents-clients-other-heading = Jiné aplikace
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = V jiné aplikaci, která spouští místní servery MCP, přidejte server s názvem sval, který spouští tento soubor, nebo do konfigurace aplikace vložte tento JSON.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Cesta k sval-mcp
agents-clients-copy-path = Kopírovat
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Konfigurace MCP pro { -brand-short-name }
agents-clients-copy-json = Kopírovat JSON
agents-paired-heading = Spárovaní agenti
agents-paired-off = Přístup agentů je vypnutý. Pokud chcete zobrazit a změnit spárované agenty, zapněte přístup agentů. { -brand-short-name } uchovává spárování i oprávnění agentů.
agents-paired-loading = Načítání agentů…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Podrobnosti Tailscale
