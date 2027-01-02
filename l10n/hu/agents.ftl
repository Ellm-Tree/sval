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

agents-ask-allow = Engedélyezés
agents-ask-deny = Elutasítás
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Megjegyzés ehhez
agents-ask-site = A(z) „{ $agent }” ügynök meg szeretné nyitni ezt: { $site }.
agents-ask-site-computer = A(z) „{ $agent }” ügynök meg szeretné nyitni ezt: { $site }, amely egy szolgáltatás ezen az eszközön.
agents-ask-site-network = A(z) „{ $agent }” ügynök meg szeretné nyitni ezt: { $site }, amely egy eszköz a helyi hálózatán.
agents-ask-allow-all-sites = Minden webhely engedélyezése
agents-ask-downloads = A(z) „{ $agent }” ügynök fájlokat szeretne letölteni innen: { $site }.
agents-ask-downloads-always-allow = Letöltések engedélyezése mindig
agents-ask-downloads-always-deny = Letöltések elutasítása mindig
agents-ask-downloads-always-allow-site = Letöltések engedélyezése mindig innen: { $site }
agents-ask-downloads-always-deny-site = Letöltések elutasítása mindig innen: { $site }
agents-ask-uploads = A(z) „{ $agent }” ügynök fájlokat szeretne feltölteni erről az eszközről ide: { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Az Engedélyezés csak ezeket a fájlokat küldi el. A Feltöltések engedélyezése mindig azt is megengedi, hogy a(z) { $agent } újabb kérdés nélkül küldjön a(z) { $site } webhelynek fájlokat innen: { $folders }, a lent választottak szerint. A rejtett fájloknál továbbra is rákérdez. A(z) { $agent } most ezeket szeretné elküldeni:
agents-ask-uploads-always-allow = Feltöltések engedélyezése mindig
agents-ask-uploads-always-deny = Feltöltések elutasítása mindig
agents-ask-uploads-always-allow-site = Feltöltések engedélyezése mindig ide: { $site }
agents-ask-uploads-always-deny-site = Feltöltések elutasítása mindig ide: { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = A mindig érvényes engedély erre vonatkozik
agents-ask-uploads-folder-only = Csak ez a mappa
agents-ask-uploads-subfolders = Ez a mappa és a benne lévő mappák
agents-ask-devtools = A(z) „{ $agent }” ügynök fejlesztői eszközöket szeretne használni itt: { $site }.
agents-ask-devtools-detail = A(z) { $agent } olvashatja a(z) { $site } oldalainak konzolüzeneteit és hálózati forgalmát, és parancsfájlokat futtathat ezeken az oldalakon. A konzolüzenetek, a hálózati forgalom és a parancsfájlok mind hozzáférhetnek a fiókadatokhoz, a bejelentkezési kódokhoz és ahhoz, amit Ön beír. A { -brand-short-name } megjegyzi a válaszát. A válaszát itt módosíthatja: Beállítások › Ügynökök.
agents-ask-devtools-detail-site = A(z) { $agent } olvashatja a(z) { $site } oldalainak konzolüzeneteit és hálózati forgalmát, és parancsfájlokat futtathat ezeken az oldalakon. A konzolüzenetek, a hálózati forgalom és a parancsfájlok mind hozzáférhetnek a fiókadatokhoz, a bejelentkezési kódokhoz és ahhoz, amit Ön beír. A { -brand-short-name } megjegyzi a(z) { $site } webhelyre adott válaszát. A válaszát itt módosíthatja: Beállítások › Ügynökök.
agents-ask-markup = A(z) „{ $agent }” ügynök Markup-jegyzeteket szeretne olvasni és hozzáadni itt: { $site }.
agents-ask-remove-notes = A(z) „{ $agent }” ügynök olyan Markup-jegyzeteket szeretne eltávolítani, amelyeket nem ő adott hozzá.
agents-ask-remembered = A { -brand-short-name } megjegyzi a válaszát. A válaszát itt módosíthatja: Beállítások › Ügynökök.
agents-ask-remembered-site = A { -brand-short-name } megjegyzi a(z) { $site } webhelyre adott válaszát. A válaszát itt módosíthatja: Beállítások › Ügynökök.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] A { -brand-short-name } blokkolt egy kicserélt fájlt
       *[other] A { -brand-short-name } kicserélt fájlokat blokkolt
    }
agents-files-replaced =
    { $count ->
        [one] A(z) „{ $agent }” ügynök ezt a fájlt kérte feltölteni a(z) { $site } webhelyre: { $files }. Miután a { -brand-short-name } ellenőrizte a feltöltést, egy másik fájl került a helyére ({ $files }), ezért a { -brand-short-name } blokkolta a cserefájlt.
       *[other] A(z) „{ $agent }” ügynök ezeket a fájlokat kérte feltölteni a(z) { $site } webhelyre: { $files }. Miután a { -brand-short-name } ellenőrizte a feltöltést, más fájlok kerültek a helyükre ({ $files }), ezért a { -brand-short-name } blokkolta a cserefájlokat.
    }
agents-files-replaced-settings = Ügynökbeállítások
agents-files-replaced-dismiss = Bezárás

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = A(z) „{ $agent }” ügynök egy alkalmazást szeretne megnyitni innen: { $site }.
agents-ask-app-detail-named = A(z) { $site } egy { $scheme } hivatkozást szeretne megnyitni ezzel: { $app }. Az Engedélyezés csak ezt a hivatkozást nyitja meg:
agents-ask-app-detail = A(z) { $site } egy { $scheme } hivatkozást szeretne megnyitni egy másik alkalmazásban. Az Engedélyezés csak ezt a hivatkozást nyitja meg:
agents-ask-app-always-allow = { $scheme } hivatkozások engedélyezése mindig
agents-ask-app-always-deny = { $scheme } hivatkozások elutasítása mindig
agents-ask-app-always-allow-site = { $scheme } hivatkozások engedélyezése mindig innen: { $site }
agents-ask-app-always-deny-site = { $scheme } hivatkozások elutasítása mindig innen: { $site }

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
        [one] A(z) { $site } { $count } eszközt kínál a(z) „{ $agent }” ügynöknek: { $tools }. Láthatja és használhatja a(z) { $agent } az eszközt?
       *[other] A(z) { $site } { $count } eszközt kínál a(z) „{ $agent }” ügynöknek: { $tools }. Láthatja és használhatja a(z) { $agent } az eszközöket?
    }
agents-ask-tools-more = A(z) { $site } { $count } eszközt kínál a(z) „{ $agent }” ügynöknek: { $tools } és még { $more }. Láthatja és használhatja a(z) { $agent } az eszközöket?
agents-ask-tools-detail = Ezeket az eszközöket és a leírásukat a(z) { $site } írta. A { -brand-short-name } továbbra is rákérdez, mielőtt egy eszköz olyasmit küldene, amire a(z) { $site } beállításai szerint rá kell kérdezni.
agents-ask-tool-call = A(z) „{ $agent }” ügynök használni szeretné a(z) { $site } „{ $tool }” eszközét.
agents-ask-tool-call-detail = Ezt az eszközt a(z) { $site } saját kódja futtatja, és az eszköz mindent megtehet, amit az Ön fiókja megtehet itt: { $site }. A(z) { $site } így írja le az eszközt: { $description }
agents-ask-tool-call-detail-undescribed = Ezt az eszközt a(z) { $site } saját kódja futtatja, és az eszköz mindent megtehet, amit az Ön fiókja megtehet itt: { $site }. A(z) { $site } így írja le az eszközt: (nincs leírás)
agents-ask-tool-call-sends = Az eszköz ezt küldené: { $sent }
agents-ask-tool-always-allow = A(z) „{ $tool }” engedélyezése mindig
agents-ask-tool-always-allow-site = A(z) „{ $tool }” engedélyezése mindig itt: { $site }
agents-ask-tools-always-deny = A webhely eszközeinek elutasítása mindig
agents-ask-tools-always-deny-site = A(z) { $site } eszközeinek elutasítása mindig

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = A(z) „{ $agent }” ügynök ezt készül elküldeni:
agents-ask-writes-detail = Az oldalon végzett kattintás vagy gépelés küldte ezeket a kéréseket. Engedélyezi őket?
agents-ask-writes-detail-late = Egy oldal, amelyen az ügynök kattintott vagy gépelt, azután küldte ezeket a kéréseket, hogy az ügynök végzett. Engedélyezi őket?
# The last line of the list of requests.
agents-ask-writes-more = és még { $count }
agents-ask-writes-always-allow = Írások engedélyezése mindig
agents-ask-writes-always-deny = Írások elutasítása mindig
agents-ask-writes-always-allow-sites = Írások engedélyezése mindig itt: { $sites }
agents-ask-writes-always-deny-sites = Írások elutasítása mindig itt: { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Párosítja a(z) „{ $agent }” ügynököt a { -brand-short-name }lal?
agents-pair-detail = Az ügynök külön ablakot és Workspace-t kap, és a Workspace-ben böngészhet, miközben Ön figyeli.
agents-pair-again = A(z) „{ $agent }” korábban már párosítva volt. A Workspace-ek és az engedélyek megmaradtak a korábbi munkamenetekből.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Elszigetelt
agents-pair-asked-isolated = A(z) { $agent } elszigetelt Workspace-t kért. Az ügynök minden webhelyen kijelentkezve indul.
agents-pair-asked-shared = A(z) { $agent } közös Workspace-t kért. Az ügynök minden webhelyen használhatja az Ön bejelentkezéseit.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Az ügynök inkább használja az én bejelentkezéseimet
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Inkább legyen elszigetelt a Workspace, hogy az ügynök kijelentkezve induljon
agents-pair-deny = Elutasítás
agents-pair-allow = Párosítás

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Feladat: { $task }
agents-pair-fact-client = Kliens: { $client }
agents-pair-fact-dir = Indítás helye: { $dir }
agents-pair-fact-started = Indítva: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = Ezt a Workspace-t a(z) { $agent } irányítja
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = Ezt a Workspace-t a(z) { $agent } irányítja.
agents-overlay-stopped = Ön leállította ezt: { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Ön leállította ezt: { $agent }. Az ügynök nem tud semmit tenni, amíg Ön meg nem nyomja a Folytatás gombot.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = A(z) { $agent } Önre vár: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Ez az oldal azt kéri, hogy erősítse meg: Ön ember. Ehhez vegye át az irányítást.
agents-overlay-take = Irányítás átvétele
agents-overlay-take-tooltip = Az ügynök szüneteltetése, hogy Ön használhassa ezt a Workspace-t. Ha végzett, adja vissza a Workspace-t az ügynöknek.
agents-overlay-stop = Ügynök leállítása
agents-overlay-stop-label = { $agent } leállítása
agents-overlay-stop-tooltip = Az ügynök leállítása és annak befejezése, amit éppen csinál. Az ügynök nem tud újra semmit tenni, amíg Ön meg nem nyomja a Folytatás gombot.
agents-overlay-resume = Folytatás
agents-overlay-resume-label = { $agent } folytatása
agents-overlay-resume-tooltip = Az ügynök újra tevékenykedhet ebben a Workspace-ben.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Udvarias mód: webhelyenként legfeljebb { $rate } művelet másodpercenként
       *[other] Udvarias mód: webhelyenként legfeljebb { $rate } művelet másodpercenként
    }
agents-bar-you-control = Ezt a Workspace-t Ön irányítja.
agents-bar-give-back = Workspace visszaadása ennek: { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Ezt a Workspace-t Ön irányítja. Az oldal fölött találja a Workspace visszaadása ennek: { $agent } gombot.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Kattintás
agents-did-click = Kattintott
agents-doing-type = Gépelés
agents-did-type = Gépelt
agents-doing-fill-form = Űrlap kitöltése
agents-did-fill-form = Kitöltött egy űrlapot
agents-doing-select-option = Lehetőség kiválasztása
agents-did-select-option = Kiválasztott egy lehetőséget
agents-doing-press-keys = Billentyűk lenyomása
agents-did-press-keys = Billentyűket nyomott le
agents-doing-scroll = Görgetés
agents-did-scroll = Görgetett
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Válasz az oldalnak
agents-did-answer-dialog = Válaszolt egy párbeszédablakra
agents-doing-upload = Fájl feltöltése
agents-did-upload = Feltöltött egy fájlt
agents-doing-read-notes = Markup-jegyzetek olvasása
agents-did-read-notes = Elolvasta a Markup-jegyzeteket
agents-doing-add-note = Markup-jegyzet hozzáadása
agents-did-add-note = Hozzáadott egy Markup-jegyzetet
agents-doing-reply-note = Válasz egy Markup-jegyzetre
agents-did-reply-note = Válaszolt egy Markup-jegyzetre
agents-doing-remove-note = Markup-jegyzet eltávolítása
agents-did-remove-note = Eltávolított egy Markup-jegyzetet
agents-doing-list-requests = Hálózati kérések olvasása
agents-did-list-requests = Elolvasta a hálózati kéréseket
agents-doing-read-request = Hálózati kérés olvasása
agents-did-read-request = Elolvasott egy hálózati kérést
agents-doing-read-page = Az oldal olvasása
agents-did-read-page = Elolvasta az oldalt
# The agent takes a screenshot.
agents-doing-screenshot = Az oldal megtekintése
agents-did-screenshot = Megtekintette az oldalt
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Egy oldal olvasása
agents-did-read-new-page = Elolvasott egy oldalt
agents-doing-wait = Várakozás az oldalra
agents-did-wait = Várt az oldalra
agents-doing-read-console = A konzol olvasása
agents-did-read-console = Elolvasta a konzolt
agents-doing-run-script = Parancsfájl futtatása
agents-did-run-script = Futtatott egy parancsfájlt
agents-doing-read-styles = Stílusok olvasása
agents-did-read-styles = Elolvasta a stílusokat
agents-doing-open-tab = Lap megnyitása
agents-did-open-tab = Megnyitott egy lapot
agents-doing-navigate = Ugrás egy oldalra
agents-did-navigate = Megnyitott egy oldalt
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

agents-access-heading = Ügynökhozzáférés
agents-access-switch = Az MI-ügynökök használhatják a { -brand-short-name }t
agents-status-off = Egyetlen MI-ügynök sem csatlakozhat a { -brand-short-name }hoz.
agents-status-on = Be.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Be. { $count } ügynök párosítva.
       *[other] Be. { $count } ügynök párosítva.
    }
agents-status-on-none = Be. Még nincs párosított ügynök.
agents-problem = Az ügynökhozzáférés nem tudott elindulni.
agents-problem-file = Az ügynökhozzáférés nem tudott elindulni: a { -brand-short-name } nem tudja beolvasni a párosított ügynökök listáját.
agents-problem-directory = Az ügynökhozzáférés nem tudott elindulni: a { -brand-short-name } nem tudja priváttá tenni az ügynökök mappáját.
agents-page-tools-switch = A webhelyek eszközöket kínálhatnak az ügynököknek
agents-page-tools-description = Egy webhely olyan műveleteket kínálhat az MI-ügynököknek, mint a keresés vagy a kosárba helyezés.
agents-page-tools-description-off = Egy webhely olyan műveleteket kínálhat az MI-ügynököknek, mint a keresés vagy a kosárba helyezés. A beállítás módosításához kapcsolja be az ügynökhozzáférést.
agents-tailnet-switch = A tailnetjén lévő MI-ügynökök használhatják a { -brand-short-name }t
agents-tailnet-switch-off = A beállítás módosításához kapcsolja be az ügynökhozzáférést.
agents-tailnet-switch-off-kept = A { -brand-short-name } megőrzi a Tailscale-bejelentkezését és -beállításait. A beállítás módosításához kapcsolja be az ügynökhozzáférést.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Korlátok minden ügynökre
agents-polite-rate-label = Sebességkorlát az udvarias ügynököknek
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Amíg egy ügynök kártyáján be van jelölve az Udvarias mód, az ügynök egy webhelyen másodpercenként legfeljebb ennyi műveletet végez.
agents-polite-rate-error = Adjon meg egy egész számot 1 és 100 között.
agents-wait-label = Mennyi ideig várnak az ügynökök a válaszára
agents-wait-description = Amikor egy ügynök engedélyt kér valamire, a { -brand-short-name } megjelenít egy kérdést, és az ügynök ennyi ideig vár a válaszára.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } perc
       *[other] { $count } perc
    }
agents-wait-hours =
    { $count ->
        [one] { $count } óra
       *[other] { $count } óra
    }
agents-retention-label = Nem használt ügynök-Workspace-ek törlése
agents-retention-description = Ha ennyi ideig egyetlen munkamenet sem használta egy ügynök Workspace-ét, a { -brand-short-name } törli a Workspace-t és a benne lévő lapokat.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] { $count } nap után
       *[other] { $count } nap után
    }
agents-retention-never = Soha
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = A WebDriver használhatja a Workspace-ei sütijeit
agents-webdriver-cookies-description = A { -brand-short-name } külön Workspace-t ad a WebDriver által megnyitott lapoknak, külön sütikkel. Ha ez a beállítás be van kapcsolva, a WebDriver-parancsfájlok megkapják az Ön bejelentkezéseit.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Nincs csatlakoztatva.
agents-client-connected = Csatlakoztatva.
agents-client-changed = Ebben az alkalmazásban van egy { -brand-short-name }-bejegyzés, amelyet Ön módosított. A Csatlakoztatás lecseréli a bejegyzést.
agents-client-moved = Ez az alkalmazás egy olyan { -brand-short-name }ra mutat, amelyet azóta áthelyeztek. A Csatlakoztatás frissíti az alkalmazás bejegyzését.
agents-client-broken = Ez az alkalmazás egy olyan { -brand-short-name }ra mutat, amely nincs ezen az eszközön. A Javítás erre a { -brand-short-name }ra irányítja az alkalmazást.
agents-client-missing = Nem található ezen az eszközön.
agents-client-unreadable = A { -brand-short-name } nem tudja beolvasni ennek az alkalmazásnak a beállításait, ezért változatlanul hagyja őket.
agents-client-connect = Csatlakoztatás
agents-client-connect-label = { $app } csatlakoztatása
agents-client-disconnect = Leválasztás
agents-client-disconnect-label = { $app } leválasztása
agents-client-fix = Javítás
agents-client-fix-label = { $app } javítása
agents-client-not-changed = A { -brand-short-name } nem tudta módosítani a(z) { $app } beállításait. A { -brand-short-name } kézi hozzáadásához használja a lenti útvonalat vagy JSON-t.
agents-client-claude-code-connected = A Claude Code csatlakoztatva van. A { -brand-short-name } használatához indítson új Claude Code-munkamenetet.
agents-client-claude-code-disconnected = A Claude Code le van választva. Indítson új Claude Code-munkamenetet, hogy többé ne használja a { -brand-short-name }t.
agents-client-claude-desktop-connected = A Claude Desktop csatlakoztatva van. A { -brand-short-name } használatához lépjen ki a Claude Desktopból, és nyissa meg újra.
agents-client-claude-desktop-disconnected = A Claude Desktop le van választva. Lépjen ki a Claude Desktopból, és nyissa meg újra, hogy többé ne használja a { -brand-short-name }t.
agents-client-chatgpt-connected = A ChatGPT asztali alkalmazás és a Codex csatlakoztatva van. A { -brand-short-name } használatához indítsa újra a ChatGPT alkalmazást vagy a Codexet.
agents-client-chatgpt-disconnected = A ChatGPT asztali alkalmazás és a Codex le van választva. Indítsa újra a ChatGPT alkalmazást és a Codexet, hogy egyik se használja többé a { -brand-short-name }t.
agents-client-cursor-connected = A Cursor csatlakoztatva van. A { -brand-short-name } használatához indítsa újra a Cursort.
agents-client-cursor-disconnected = A Cursor le van választva. Indítsa újra a Cursort, hogy többé ne használja a { -brand-short-name }t.
agents-client-mistral-connected = A Mistral Vibe csatlakoztatva van. A { -brand-short-name } használatához indítson új Vibe-munkamenetet.
agents-client-mistral-disconnected = A Mistral Vibe le van választva. Indítson új Vibe-munkamenetet, hogy többé ne használja a { -brand-short-name }t.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = A GNOME minden új ablakot előtérbe hoz, ezért amikor egy MI-alkalmazás elindítja a { -brand-short-name }t, az a fölé az ablak fölé nyílik meg, amelyben Ön éppen van. Ha azt szeretné, hogy a { -brand-short-name } az aktuális ablaka mögött maradjon, futtassa ezt: { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Másolva
agents-copy-failed = Nem sikerült másolni. A szöveg ki van jelölve.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Még nincs párosított ügynök
agents-list-empty-body = Itt jelennek meg a párosított ügynökei.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspace.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Ennek az ügynöknek nincs webhelyszabálya.
        [one] Ennek az ügynöknek { $count } webhelyszabálya van.
       *[other] Ennek az ügynöknek { $count } webhelyszabálya van.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    A többi webhelyen az Oldalak megnyitása beállítása { $open ->
        [allow] Engedélyezés
        [deny] Elutasítás
       *[ask] Rákérdezés
    }, a Módosítások végzése beállítása pedig { $changes ->
        [allow] Engedélyezés
        [deny] Elutasítás
       *[ask] Rákérdezés
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    A többi webhelyen az Oldalak megnyitása beállítása { $open ->
        [allow] Engedélyezés
        [deny] Elutasítás
       *[ask] Rákérdezés
    }, a Módosítások végzése beállítása { $changes ->
        [allow] Engedélyezés
        [deny] Elutasítás
       *[ask] Rákérdezés
    }, a Webhelyeszközök beállítása pedig { $tools ->
        [off] Ki
        [on] Be
       *[ask] Rákérdezés
    }.
# A link to the agent's page.
agents-row-permissions = Engedélyek
agents-row-permissions-label = { $agent } engedélyei
agents-row-unpair = Párosítás megszüntetése
agents-row-unpair-label = { $agent } párosításának megszüntetése
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Ügynökök
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Beállítások
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Engedélyek
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Párosítás megszüntetése
agents-page-unpair-note = A párosítás megszüntetése leválasztja az ügynököt, és törli az engedélyeit.
agents-page-unpair = { $agent } párosításának megszüntetése
agents-unpair-title = Megszünteti a(z) { $agent } párosítását?
agents-unpair-body = A(z) { $agent } most leválik, és a { -brand-short-name } törli az ügynök engedélyeit. Ahhoz, hogy az ügynök újra használhassa a { -brand-short-name }t, újra párosítania kell.
agents-unpair-ok = Párosítás megszüntetése
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Az ügynök Workspace-ének és a Workspace lapjainak törlése is
       *[other] Az ügynök { $count } Workspace-ének és a Workspace-ek lapjainak törlése is
    }
agents-unpaired = A(z) { $agent } párosítása megszűnt. Az ügynök kapcsolata lezárult.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Névtelen Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Rákérdezés
agents-setting-allow = Engedélyezés
agents-setting-deny = Elutasítás
agents-every-site = Minden webhely
agents-every-site-note = Az a webhely, amelynek lent saját szabálya van, minden olyan beállításnál azt a szabályt követi, amelyet a szabály módosít.
agents-open-name = Oldalak megnyitása
agents-open-every-label = Oldalak megnyitása minden webhelyen
agents-open-every-ask = A { -brand-short-name } megkérdezi Önt, amikor az ügynök először nyit meg egy webhelyet, és a válaszából lesz a webhely saját szabálya.
agents-open-every-allow = Az ügynök kérdés nélkül megnyitja és olvassa a webhelyek oldalait, kivéve az ezen az eszközön futó szolgáltatásokat és a helyi hálózatán lévő más eszközöket.
agents-open-every-deny = Az ügynök nem nyithat meg olyan webhelyet, amelynek nincs saját szabálya.
agents-changes-name = Módosítások végzése
agents-changes-every-label = Módosítások végzése minden webhelyen
agents-changes-every-ask = A { -brand-short-name } megkérdezi Önt, mielőtt az ügynök elküldene egy űrlapot, vagy más módosítást végezne egy webhelyen.
agents-changes-every-allow = Az ügynök kérdés nélkül küld el űrlapokat és végez más módosításokat a webhelyeken.
agents-changes-every-deny = Az ügynök nem küldhet el űrlapokat, és nem végezhet más módosításokat a webhelyeken.
agents-tools-heading = Webhelyeszközök
agents-tools-label = Webhelyeszközök ennek az ügynöknek
agents-tools-off = Ki
agents-tools-ask = Rákérdezés
agents-tools-on = Be
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Ki: Ez az ügynök soha nem látja egyetlen webhely eszközeit sem. A { -brand-short-name } megőrzi az ügynök webhelyenkénti beállításait és megjegyzett eszközeit.
agents-tools-ask-note = Rákérdezés: A { -brand-short-name } az ügynök minden eszközhívása előtt megkérdezi Önt. Egy webhely lenti saját szabálya engedélyezheti vagy tilthatja a webhely eszközeit.
agents-tools-on-note = Be: Az eszközhívások a webhely hozzáférési szintjét követik. A megjegyzett eszközök kérdés nélkül futnak. Egy webhely lenti saját szabálya engedélyezheti vagy tilthatja a webhely eszközeit.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Kapcsolja be „A webhelyek eszközöket kínálhatnak az ügynököknek” beállítást, hogy ez az ügynök használhassa a webhelyek által kínált eszközöket.
agents-tools-hint-go = Ugrás ide: Beállítások › Ügynökök
agents-notes-heading = Markup-jegyzetek
agents-notes-remove-label = Olyan jegyzetek eltávolítása, amelyeket nem az ügynök adott hozzá
agents-notes-remove-what = Eltávolíthatja-e az ügynök azokat a jegyzeteket, amelyeket Ön, mások vagy más ügynökök adtak hozzá.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Saját szabállyal rendelkező webhelyek
agents-rules-add = Webhely hozzáadása
agents-rules-empty-title = Még nincs webhelyszabály
agents-rules-empty-body = Itt jelennek meg szabályként a { -brand-short-name } kérdéseire adott válaszai.
agents-rules-search = Webhelyszabály keresése
# The name of the choice of which rules the list shows.
agents-rules-filter = Megjelenítés
agents-rules-filter-all = Minden szabály
agents-rules-filter-open-allowed = Oldalak megnyitása engedélyezve
agents-rules-filter-open-denied = Oldalak megnyitása elutasítva
agents-rules-filter-changes-allowed = Módosítások végzése engedélyezve
agents-rules-filter-changes-denied = Módosítások végzése elutasítva
agents-rules-filter-files = Fájl-, fejlesztőieszköz- vagy alkalmazásszabállyal
agents-rules-filter-tools = Webhelyeszközök engedélyezve
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Egy szabály sem felel meg ennek: „{ $query }”.
agents-rules-none-of-kind = Nincs ilyen típusú szabály.
agents-rules-clear = Törlés
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = További { $count } megjelenítése
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Most hozzáadva
# Opens a rule's settings.
agents-rule-change = Szabály módosítása
agents-rule-label = Szabály ehhez: { $site }
agents-rule-remove = Szabály eltávolítása
agents-rule-remove-label = A(z) { $site } szabályának eltávolítása
agents-rule-removed = A(z) { $site } szabálya eltávolítva. Ott mostantól az alapértelmezés érvényes.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = A(z) { $site } szabálya eltávolítva. Ott mostantól a(z) { $parent } szabálya érvényes.
agents-not-saved = A { -brand-short-name } nem tudta menteni ezt a módosítást.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Az ügynöknek engedélyezve: { $can }.
agents-rule-summary-cannot = Az ügynöknek tiltva: { $cannot }.
agents-rule-summary-both = Az ügynöknek engedélyezve: { $can }; tiltva: { $cannot }.
agents-rule-can-open = a webhely oldalainak megnyitása
agents-rule-cannot-open = a webhely oldalainak megnyitása
agents-rule-can-changes = módosítások végzése
agents-rule-cannot-changes = módosítások végzése
agents-rule-can-download = fájlok letöltése
agents-rule-cannot-download = fájlok letöltése
agents-rule-can-upload =
    { $count ->
        [one] feltöltés { $count } mappából
       *[other] feltöltés { $count } mappából
    }
agents-rule-cannot-upload = fájlok feltöltése
agents-rule-can-devtools = a fejlesztői eszközök használata
agents-rule-cannot-devtools = a fejlesztői eszközök használata
agents-rule-can-markup = a Markup-jegyzetek használata
agents-rule-cannot-markup = a Markup-jegyzetek használata
agents-rule-can-apps =
    { $count ->
        [one] { $count } másik alkalmazás megnyitása
       *[other] { $count } másik alkalmazás megnyitása
    }
agents-rule-cannot-apps =
    { $count ->
        [one] { $count } másik alkalmazás megnyitása
       *[other] { $count } másik alkalmazás megnyitása
    }
agents-rule-cannot-any-app = más alkalmazások megnyitása
agents-rule-can-tools = a webhely eszközeinek használata
agents-rule-cannot-tools = a webhely eszközeinek használata
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = A { -brand-short-name } a webhely { $count } eszközét jegyezte meg.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Ugyanaz, mint minden webhelyen ({ $answer ->
        [allow] Engedélyezés
        [deny] Elutasítás
       *[ask] Rákérdezés
    })
agents-rule-open-what = Megnyithatja és olvashatja-e az ügynök a webhely oldalait.
agents-rule-open-label = Oldalak megnyitása itt: { $site }
agents-rule-changes-what = Elküldhet-e az ügynök űrlapokat, és végezhet-e más módosításokat a webhelyen.
agents-rule-changes-label = Módosítások végzése itt: { $site }
agents-rule-downloads-name = Letöltések
agents-rule-downloads-what = Menthet-e az ügynök fájlokat a webhelyről erre az eszközre.
agents-rule-downloads-label = Letöltések itt: { $site }
agents-rule-uploads-name = Feltöltések
agents-rule-uploads-what = Küldhet-e az ügynök fájlokat erről az eszközről a webhelynek.
agents-rule-uploads-label = Feltöltések itt: { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Engedélyezés { $count } mappából
       *[other] Engedélyezés { $count } mappából
    }
agents-rule-devtools-name = Fejlesztői eszközök
agents-rule-devtools-what = Olvashatja-e az ügynök a webhely oldalainak konzolüzeneteit és hálózati forgalmát, és futtathat-e parancsfájlokat ezeken az oldalakon.
agents-rule-devtools-label = Fejlesztői eszközök itt: { $site }
agents-rule-markup-name = Markup-jegyzetek
agents-rule-markup-what = Olvashatja-e az ügynök a webhely oldalain lévő jegyzeteket, hozzáadhat-e jegyzeteket és válaszokat, kipipálhat-e teendőket, és eltávolíthatja-e a saját jegyzeteit.
agents-rule-markup-label = Markup-jegyzetek itt: { $site }
agents-rule-apps-name = Alkalmazások
agents-rule-apps-what = Megnyithatja-e az ügynök a webhely hivatkozásait egy másik alkalmazásban, például a Zoomban.
agents-rule-apps-label = Alkalmazások itt: { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } alkalmazás
       *[other] { $count } alkalmazás
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $scheme } hivatkozások innen: { $site }
agents-rule-tools-name = Webhelyeszközök
agents-rule-tools-what = Használhatja-e az ügynök azokat az eszközöket, amelyeket a webhely az ügynököknek kínál.
agents-rule-tools-label = Webhelyeszközök itt: { $site }
agents-rule-tools-allowed = Engedélyezve
agents-rule-tools-blocked = Tiltva
agents-rule-tools-cannot-open = Az ügynök nem nyithatja meg ezt: { $site }, ezért a(z) { $site } nem kínálhat eszközöket az ügynöknek.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Az eszközök tiltva itt: { $site }. { $count } megjegyzett eszköz elfelejtve.
       *[other] Az eszközök tiltva itt: { $site }. { $count } megjegyzett eszköz elfelejtve.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } megjegyzett eszköz elfelejtve itt: { $site }.
       *[other] { $count } megjegyzett eszköz elfelejtve itt: { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Megjegyzett eszközök
agents-remembered-label = Megjegyzett eszközök itt: { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Még nincs. A { -brand-short-name } akkor jegyez meg egy eszközt, ha a kérdésénél a mindig engedélyező választ adja. A kérdés akkor jelenik meg, ha ennek az ügynöknek a Webhelyeszközök beállítása Be értéken áll.
agents-remembered-only-on = A { -brand-short-name } csak akkor használja a megjegyzett eszközöket, ha ennek az ügynöknek a Webhelyeszközök beállítása Be értéken áll.
agents-remembered-remove-label = A(z) { $tool } eltávolítása innen: { $site }
agents-remembered-forgot = A(z) { $tool } elfelejtve itt: { $site }. A { -brand-short-name } legközelebb rákérdez.
agents-upload-folders-title = Feltöltési mappák
agents-upload-folders-label = Feltöltési mappák itt: { $site }
agents-upload-folder-remove-label = A(z) { $path } eltávolítása innen: { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = és a benne lévő mappák
agents-upload-folder-only = csak ez a mappa
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Csak ez a mappa
agents-upload-folder-narrow-label = Csak a közvetlenül itt lévő fájlok engedélyezése: { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Webhely vagy cím
agents-add-name = Webhelyszabály hozzáadása
agents-add-error = Adjon meg egy webhelyet, például ebay.co.uk, vagy illesszen be egy címet.
agents-add-open-label = Oldalak megnyitása az új webhelyen
agents-add-open-allow = Oldalak megnyitása: Engedélyezés
agents-add-open-deny = Oldalak megnyitása: Elutasítás
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Érvényes erre
agents-add-scope-site = Teljes webhely
agents-add-empty = Írjon be egy webhelyet, vagy illesszen be egy címet az ügynök lapjáról.
agents-add-exists = A(z) { $name } már rendelkezik szabállyal.
agents-add-show-rule = Szabály megjelenítése
agents-add-covers-host = A szabály a(z) { $name } címre és az alatta lévő minden címre érvényes.
agents-add-covers-suffix = A szabály csak erre érvényes: { $site }. A(z) { $site } alatti webhelyeknek, például ennek: example.{ $site }, saját szabályaik vannak.
agents-add-covers-site = A szabály a(z) { $site } webhelyre és az alatta lévő minden címre érvényes.
agents-add-covers-site-example = A szabály a(z) { $site } webhelyre és az alatta lévő minden címre érvényes, például erre: www.{ $site }.
agents-add-covers-site-unless = A szabály a(z) { $site } webhelyre és az alatta lévő minden címre érvényes, hacsak egy címnek nincs saját szabálya.
agents-add-covers-site-example-unless = A szabály a(z) { $site } webhelyre és az alatta lévő minden címre érvényes, például erre: www.{ $site }, hacsak egy címnek nincs saját szabálya.
# Stands before one of the four sentences above.
agents-add-part-of = A(z) { $host } ennek a része: { $site }.
agents-added = Hozzáadva: { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Be. Csatlakozva ide: { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Be. Csatlakozva ide: { $tailnet }, ezzel a fiókkal: { $login }.
agents-tailnet-connecting = Csatlakozás a tailnetjéhez…
agents-tailnet-failed = A { -brand-short-name } Tailscale-segédprogramja nem tudott csatlakozni a tailnetjéhez.
agents-tailnet-sign-in = Bejelentkezés a Tailscale-be
agents-tailnet-sign-in-key = Bejelentkezés hitelesítésikulcs-fájllal…
agents-tailnet-sign-in-failed = A { -brand-short-name } nem kapott bejelentkezési hivatkozást a Tailscale-től. Próbálja újra.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Tailscale hitelesítésikulcs-fájl kiválasztása
agents-tailnet-key-failed = A { -brand-short-name } nem tudott bejelentkezni a hitelesítési kulccsal. Próbálja újra.
agents-tailnet-turn-on-failed = A Tailscale-en keresztüli ügynökhozzáférést nem sikerült bekapcsolni. Ellenőrizze, hogy ez az eszköz engedi-e a { -brand-short-name } Tailscale-segédprogramjának, hogy bejelentkezéskor elinduljon, majd próbálja újra.
agents-tailnet-turn-off-failed = A { -brand-short-name } nem tudta teljesen kikapcsolni a Tailscale-en keresztüli ügynökhozzáférést. Próbálja újra.
agents-tailnet-off-title = Kikapcsolja a Tailscale-en keresztüli ügynökhozzáférést?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = A { -brand-short-name } elhagyja a tailnetjét, és törli a bejelentkezést, valamint A Tailscale részletei minden beállítását: ki csatlakozhat, mit tehetnek az ügynökök a webhelyeken, a Speciális rész webhelyeit és a már csatlakozott alkalmazásokat.
agents-tailnet-off-ok = Kikapcsolás és törlés
agents-tailnet-helper-note = A { -brand-short-name } Tailscale-segédprogramja azután is bekapcsolva tartja a Tailscale-en keresztüli ügynökhozzáférést, hogy Ön kilép a { -brand-short-name }ból, és újra elindul, amikor bejelentkezik erre az eszközre.
agents-tailnet-save-failed = A { -brand-short-name } nem tudta menteni a módosítást. Próbálja újra.
agents-tailnet-list-not-sent = A { -brand-short-name } mentette a módosítást, de a { -brand-short-name } Tailscale-segédprogramja nem kapta meg a csatlakozásra jogosultak új listáját. Próbálja újra.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = A tailnetjén lévő ügynökök ezen a címen érik el a { -brand-short-name }t:
agents-tailnet-address-label = A { -brand-short-name } tailnetcíme
agents-tailnet-address-copy-label = A { -brand-short-name } tailnetcímének másolása
agents-tailnet-copy = Másolás
agents-tailnet-apps-setup = Beállítási útmutató MI-alkalmazásokhoz
agents-tailnet-app-claude-code-note = Futtassa ezt a parancsot egy terminálban.
agents-tailnet-app-cursor-note = Adja hozzá ezt a Cursor mcp.json fájljához.
agents-tailnet-app-codex-note = Adja hozzá ezt a Codex config.toml fájljához.
# Stands where an app's name would.
agents-tailnet-app-other = Más alkalmazások
agents-tailnet-app-other-note = Olyan alkalmazásban, amely csak helyi MCP-kiszolgálókat futtat, adjon hozzá egy kiszolgálót, amely ezt a parancsot futtatja.
agents-tailnet-config-label = Konfiguráció ehhez: { $app }
agents-tailnet-config-copy-label = Konfiguráció másolása ehhez: { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Ki csatlakozhat
agents-tailnet-who-people = Ezeknek a személyeknek az eszközei
agents-tailnet-who-devices = Továbbá ezek az eszközök
agents-tailnet-who-select-all = Összes kijelölése
agents-tailnet-who-select-none = Egyik sem
agents-tailnet-who-you = Ön
agents-tailnet-who-you-login = Ön ({ $login })
agents-tailnet-who-tag = A(z) { $tag } címkéjű eszközök
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = A(z) { $tag } címkéjű eszközök ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Egyik sem
agents-tailnet-picked-none-added = Nincs hozzáadva
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } személy
       *[other] { $count } személy
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } címke
       *[other] { $count } címke
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } eszköz
       *[other] { $count } eszköz
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } és { $second }
agents-tailnet-picked-three = { $first }, { $second } és { $third }
agents-tailnet-tag-warning = Minden ilyen címkéjű eszköz csatlakozhat, a később hozzáadottak is.
agents-tailnet-user-warning = Ennek a személynek az eszközei ugyanolyan hozzáférést kapnak, mint az Ön eszközei.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Mit tehetnek az ügynökök a webhelyeken
agents-tailnet-access-full = Olvasás és műveletek
agents-tailnet-access-full-description = Az ügynökök megnyithatnak bármely webhelyet, amelyet Ön nem tiltott le, és kattinthatnak, gépelhetnek, űrlapokat küldhetnek.
agents-tailnet-access-read-only = Csak olvasás
agents-tailnet-access-read-only-description = Az ügynökök megnyithatnak bármely webhelyet, amelyet Ön nem tiltott le, és olvashatják az oldalait, de soha nem kattinthatnak, nem gépelhetnek, és nem küldhetnek űrlapokat.
agents-tailnet-downloads-switch = Az ügynökök letölthetnek fájlokat
agents-tailnet-uploads-switch = Az ügynökök feltölthetnek fájlokat egy kiválasztott mappából
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Válassza ki a mappát, amelyből az ügynökök fájlokat tölthetnek fel
agents-tailnet-uploads-folder = Az ügynökök ebből a mappából tölthetnek fel fájlokat: { $folder }.
agents-tailnet-devtools-switch = Az ügynökök használhatják a fejlesztői eszközöket
agents-tailnet-isolated-switch = Az ügynökök elszigetelt Workspace-ben dolgoznak
agents-tailnet-isolated-note = Az elszigetelt Workspace-nek saját bejelentkezései és sütijei vannak, így az ügynökök nem használhatják az Önéit.
agents-tailnet-combination-warning = Az ügynökök az Ön bejelentkezéseivel tevékenykednek a webhelyeken, ezért bármely oldal, amelyet egy ügynök elolvas, rászedheti az ügynököt, hogy olyasmit tegyen a fiókjaiban, amit senki sem felügyel.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Webhelyek, amelyeket az ügynökök használhatnak
agents-tailnet-sites-use-empty = Az ügynökök minden webhelyen a fenti beállításokat követik. Adjon hozzá egy webhelyet, ha saját beállításokat szeretne neki adni.
agents-tailnet-sites-local-note = Ha azt szeretné, hogy az ügynökök elérjenek egy eszközt a helyi hálózatán, adja hozzá az eszköz címét, például: 192.168.1.7.
agents-tailnet-sites-blocked-heading = Webhelyek, amelyeket az ügynökök nem nyithatnak meg
agents-tailnet-sites-blocked-empty = Egy webhely sincs letiltva.
agents-tailnet-sites-add = Webhely hozzáadása…
agents-tailnet-sites-edit = Szerkesztés…
agents-tailnet-sites-edit-label = { $site } szerkesztése
agents-tailnet-sites-remove = Eltávolítás
agents-tailnet-sites-remove-label = { $site } eltávolítása
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Az ügynököknek engedélyezve: { $allowed }.
agents-tailnet-site-summary-none = { $level }. Nincs letöltés, feltöltés és fejlesztői eszközök sem.
agents-tailnet-site-can-download = fájlok letöltése
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = fájlok feltöltése innen: { $folder }
agents-tailnet-site-can-devtools = a fejlesztői eszközök használata a webhelyen
agents-tailnet-dialog-use-title = Webhelyek, amelyeket az ügynökök használhatnak
agents-tailnet-dialog-blocked-title = Webhelyek, amelyeket az ügynökök nem nyithatnak meg
agents-tailnet-dialog-site = Webhely
agents-tailnet-dialog-site-error = Adjon meg egy webhelyet, például example.com, vagy egy címet, például 192.168.1.7.
agents-tailnet-dialog-access = Hozzáférés
agents-tailnet-dialog-downloads = Letöltések
agents-tailnet-dialog-uploads = Feltöltések
agents-tailnet-dialog-devtools = Fejlesztői eszközök
agents-tailnet-dialog-allow = Engedélyezés
agents-tailnet-dialog-deny = Elutasítás
agents-tailnet-dialog-add = Hozzáadás
agents-tailnet-dialog-save = Mentés
agents-tailnet-dialog-cancel = Mégse

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Csatlakozott alkalmazások
agents-tailnet-entries-empty = Még egy alkalmazás sem csatlakozott.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } – { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspace
    }
agents-tailnet-entry-stop = Leállítás
agents-tailnet-entry-stop-label = { $name } leállítása
agents-tailnet-entry-resume = Folytatás
agents-tailnet-entry-resume-label = { $name } folytatása
agents-tailnet-entry-delete = Workspace-ek törlése
agents-tailnet-entry-delete-label = Workspace-ek törlése: { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Törli ennek a Workspace-ét: { $name }?
       *[other] Törli ennek a(z) { $count } Workspace-ét: { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] A { -brand-short-name } a Workspace minden lapját is törli.
       *[other] A { -brand-short-name } a Workspace-ek minden lapját is törli.
    }
agents-tailnet-delete-ok = Törlés

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = MI-alkalmazás csatlakoztatása
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Beállítási útmutató MI-alkalmazásokhoz
# Connect is the button beside each app in the list.
agents-clients-note = A Csatlakoztatás hozzáadja a { -brand-short-name }t egy alkalmazás beállításaihoz, így az alkalmazás használhatja a { -brand-short-name }t, amíg az ügynökhozzáférés be van kapcsolva.
agents-clients-other-heading = Más alkalmazások
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Más, helyi MCP-kiszolgálókat futtató alkalmazásban adjon hozzá egy sval nevű kiszolgálót, amely ezt a fájlt futtatja, vagy illessze be ezt a JSON-t az alkalmazás konfigurációjába.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Az sval-mcp útvonala
agents-clients-copy-path = Másolás
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = MCP-konfiguráció a { -brand-short-name }hoz
agents-clients-copy-json = JSON másolása
agents-paired-heading = Párosított ügynökök
agents-paired-off = Az ügynökhozzáférés ki van kapcsolva. Kapcsolja be, hogy láthassa és módosíthassa a párosított ügynökeit. A { -brand-short-name } megőrzi az ügynökök párosításait és engedélyeit.
agents-paired-loading = Ügynökök betöltése…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = A Tailscale részletei
