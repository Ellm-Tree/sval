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
settings-page-title = Beállítások
# The name of the list of categories, said by a screen reader.
settings-page-nav = Beállítások
# The search field's name and the words in it while it is empty.
settings-page-search = Keresés a Beállításokban
# The name of the button that opens the user's Sval Card.
settings-page-card = Az Ön { -brand-short-name }-kártyája
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Nincs egyező beállítás
settings-page-no-results-body = Ellenőrizze a helyesírást, vagy próbálkozzon másik szóval.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Speciális

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Mégse
# Adds the item typed into a row that adds to a list.
settings-ui-add = Hozzáadás
# Beside a line that says what just changed.
settings-ui-undo = Visszavonás
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } / { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Vissza ide: { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Általános
settings-pane-appearance = Megjelenés
settings-pane-tabs = Lapok
settings-pane-links = Hivatkozások
settings-pane-search = Keresés és Launcher
settings-pane-downloads = Letöltések
settings-pane-privacy = Magánszféra és védelem
settings-pane-browsing-data = Előzmények és adatok
settings-pane-passwords = Jelszavak
settings-pane-sites = Webhelyek
settings-pane-extensions = Kiegészítők
settings-pane-agents = Ügynökök
settings-pane-devices = Szinkronizálás és eszközök
settings-pane-keyboard = Gyorsbillentyűk
settings-pane-about = A { -brand-short-name } névjegye
# A page that opens from History and data.
settings-pane-history = Előzmények

## Headings over a group of a category's sections

settings-heading-accessibility = Akadálymentesítés
settings-heading-blocking = Blokkolás és követés
settings-heading-connections = Kapcsolatok
settings-heading-warnings = Figyelmeztetések

## General: Default browser

settings-default-is = A { -brand-short-name } az alapértelmezett böngészője.
settings-default-is-not = A { -brand-short-name } nem az alapértelmezett böngészője.
settings-default-keywords = alapértelmezett böngésző ellenőrzés default browser
settings-default-check-label = Ellenőrzés a { -brand-short-name } indulásakor
settings-default-check-description = Ha egy másik böngésző lett az alapértelmezett, a { -brand-short-name } megkérdezi, hogy visszaváltson-e.

## General: New tabs

settings-new-tabs-label = Új lapok
settings-new-tabs-description = A lapok nélküli Workspace is egy új lappal indul.
settings-new-tabs-keywords = kezdőlap kezdőoldal új lap új ablak üres cím home page homepage new tab
settings-new-tabs-open-with = Az új lapok ezzel nyílnak meg
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } kezdőlap
settings-new-tabs-blank = Üres oldal
settings-new-tabs-custom = Ön által választott oldal
settings-new-tabs-address = Az oldal címe
settings-new-tabs-favorites = Rögzített lapok megjelenítése a { -brand-short-name } kezdőlapon

## General: Confirmations

settings-confirmations-label = Megerősítések
settings-confirmations-keywords = kilépés figyelmeztetés megerősítés rákérdezés lapok quit warn confirm
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Rákérdezés a(z) { $key } billentyűkkel való kilépés előtt
settings-confirmations-many-tabs = Rákérdezés, mielőtt egyszerre sok lap nyílna meg

## General: Sval's language, Website language and Spelling

settings-language-label = A { -brand-short-name } nyelve
settings-language-description = A { -brand-short-name } menüinek, üzeneteinek és értesítéseinek nyelve.
settings-language-preferred = Nyelv
settings-language-keywords = nyelv területi beállítás fordítás language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = A { -brand-short-name } letölti ezt a nyelvet: { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = A { -brand-short-name } nem tudta letölteni ezt a nyelvet: { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = A { -brand-short-name } nem tudta betölteni a többi nyelvet.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Újrapróbálkozás
settings-website-language-label = Webhelyek nyelve
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = A több nyelven elérhető webhelyek a lista első nyelvét használják. Ha azt szeretné, hogy a webhelyek a többi nyelvre is visszaléphessenek, kapcsolja be Az összes nyelv közlése a webhelyekkel beállítást itt: Magánszféra és védelem › Ujjlenyomat-készítés.
settings-website-language-keywords = nyelv területi beállítás webhelyek oldalak language locale websites
settings-website-language-order = Nyelvek, sorrendben
settings-website-language-add = Nyelv hozzáadása
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Nyelv hozzáadása
settings-website-language-add-placeholder = Nyelvek keresése
settings-website-language-add-none = Nincs egyező nyelv.
settings-spelling-label = Helyesírás
settings-spelling-keywords = helyesírás-ellenőrzés helyesírás szótár szótárak spell check dictionary
settings-spelling-installed = Telepített szótárak
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = A { -brand-short-name } része
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = { $name } eltávolítása
settings-spelling-more = További szótárak beszerzése

## General: Media

settings-media-pip-label = A Kép a képben gomb megjelenítése a videókon
settings-media-pip-description = A Kép a képben a videót egy kis ablakban játssza le, amely a többi ablaka fölött marad.
settings-media-pip-switching = A lejátszott videó áthelyezése Kép a képben módba lapváltáskor
settings-media-drm-label = Másolásvédett videók lejátszása (DRM)
settings-media-drm-description = Az olyan streamszolgáltatásoknak, mint a Netflix, DRM kell a videók lejátszásához. A { -brand-short-name } letölti a Google Widevine szoftverét, amikor bekapcsolja a DRM-et.
settings-media-keys-label = A lejátszás vezérlése a médiabillentyűkkel
settings-media-keys-description = A billentyűzet vagy a headset lejátszás, szünet és léptetés gombjai akkor is működnek a { -brand-short-name }ban, amikor Ön egy másik alkalmazásban van.

## Appearance: Theme

settings-theme-label = Téma
settings-theme-description = Válasszon világos vagy sötét megjelenést a { -brand-short-name }nak és azoknak a webhelyeknek, amelyeknek van sötét változata.
settings-theme-follow-system = A rendszer követése
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Az Omarchy témaszíneinek használata
settings-theme-omarchy-description = A { -brand-short-name } ablakai az Omarchy-témája hátteréből indulnak, és az egyes Workspace-ek színébe tűnnek át.
settings-theme-transparency-label = A Workspace-ek átlátszóságának megjelenítése
settings-theme-transparency-description = Kapcsolja ki ezt a beállítást, hogy a { -brand-short-name } ablakai, menüi és párbeszédablakai átlátszatlanok legyenek ezen az eszközön, így a { -brand-short-name } kevésbé terheli a grafikus csipet.
settings-theme-manage = Témák kezelése

## Appearance: Accessibility

settings-text-size-label = Szövegméret
settings-text-size-description = Válassza ki, mekkora legyen a szöveg a { -brand-short-name } ablakaiban, menüiben és párbeszédablakaiban. A webhelyek mérete nem változik.
settings-text-size-keywords = nagyobb betű betűméret akadálymentesítés bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Nagyítás
settings-zoom-description = A webhelyek ebben a méretben nyílnak meg.
settings-zoom-default = Alapértelmezett nagyítás
settings-fonts-label = Betűkészletek
settings-fonts-description = A webhelyek ezt a betűkészletet és méretet használják, ha nem választanak sajátot.
settings-fonts-font = Betűkészlet
settings-fonts-size = Méret
settings-fonts-more = További betűkészlet-beállítások
settings-colors-label = Színek és hivatkozások
settings-colors-description = Az egyenletesebb kontraszt érdekében a { -brand-short-name } minden webhelyet az Ön által választott színekkel jeleníthet meg.
settings-colors-replace = A webhelyek színeinek lecserélése a sajátjaira
settings-colors-replace-auto = Csak ha a rendszer nagyobb kontrasztot kér
settings-colors-replace-never = Soha
settings-colors-replace-always = Mindig
settings-colors-choose = Színek kiválasztása…
settings-scrolling-label = Görgetés
settings-scrolling-keywords = finom görgetés automatikus görgetés smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Automatikus görgetés használata
settings-scrolling-autoscroll-description = Kattintson a középső egérgombbal egy oldalra, majd a görgetéshez mozgassa a mutatót.
settings-keyboard-nav-label = Billentyűzet a weboldalakon
settings-keyboard-nav-keywords = tab billentyű fókusz kurzorbillentyűk kurzor keresés gépelés közben caret find as you type
settings-keyboard-nav-caret-label = Mozgás az oldalakon szövegkurzorral
settings-keyboard-nav-caret-description = A nyílbillentyűk egy kurzort mozgatnak az oldal szövegében, ahogyan egy dokumentumban.
settings-keyboard-nav-find-typing = Szöveg keresése az oldalon, amint gépelni kezd

## Search and Launcher

settings-search-before-label = Mielőtt gépelni kezd
settings-search-before-description = Válassza ki, mit listázzon a Launcher a legutóbbi lapjai mellett, mielőtt gépelni kezd.
settings-search-before-keywords = címsáv launcher üres gyakori webhelyek legutóbbi address bar frequent sites recent
settings-search-before-frequent = Gyakori webhelyek
settings-search-before-recent = Legutóbbi keresések
settings-search-engines-label = Keresőszolgáltatások
settings-search-engines-description = Ha másik keresővel szeretne keresni, írja be a Launcherbe a kereső kulcsszavát, majd a keresést.
settings-search-engines-keywords = alapértelmezett keresőszolgáltatás kereső keresőmotor rövidítések kulcsszavak default search engine shortcuts keywords
settings-search-engines-default = Alapértelmezett keresőszolgáltatás

## Downloads

settings-downloads-folder-label = Letöltések mentése
settings-downloads-folder-description = A { -brand-short-name } ebbe a mappába menti a letöltéseket.
settings-downloads-always-ask = Rákérdezés minden fájl mentési helyére
settings-file-types-label = Fájlok és alkalmazások
settings-file-types-description = Válassza ki, mit tegyen a { -brand-short-name } az egyes fájltípusokkal és a más alkalmazást megnyitó hivatkozásokkal, például az e-mail-hivatkozásokkal.
settings-file-types-other = Minden más fájltípusnál
settings-file-types-other-save = A fájl mentése
settings-file-types-other-ask = Rákérdezés, hogy megnyissa vagy mentse a fájlt

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Biztonságos kapcsolatok
settings-https-description = A biztonságos kapcsolat megakadályozza, hogy a hálózatán mások elolvassák vagy módosítsák az oldalt. Azt, hogy a böngésző rákérdez, mielőtt egy webhely ilyen kapcsolat nélkül betöltődne, Csak HTTPS módnak hívják.
settings-https-ask = Rákérdezés, mielőtt biztonságos kapcsolat nélküli webhely töltődne be
settings-https-ask-every-window = Minden ablakban
settings-https-ask-private = Csak privát ablakokban
settings-https-ask-never = Soha
settings-https-ask-never-description = A { -brand-short-name } egyes webhelyeknél továbbra is biztonságos kapcsolatot használ.
settings-https-exceptions = Webhelyek, amelyek biztonságos kapcsolat nélkül is betöltődhetnek
settings-dangerous-label = Veszélyes webhelyek és letöltések
settings-dangerous-description = A { -brand-short-name } az ismert csalások és ártalmas szoftverek listáival veti össze a webhelyeket és a letöltéseket.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Ha ezek közül bármelyik ki van kapcsolva, kevésbé védett a csalásokkal, az ártalmas webhelyekkel és a veszélyes letöltésekkel szemben.
settings-dangerous-sites = Veszélyes és félrevezető webhelyek blokkolása
settings-dangerous-downloads = Veszélyes letöltések blokkolása
settings-dangerous-uncommon = Figyelmeztetés a kéretlen és a ritkán letöltött szoftverekre

## History and data: History

settings-history-label = Előzmények
settings-history-description = Válassza ki, mire emlékezzen a { -brand-short-name } a bezárása után.
settings-history-remember = Előzmények megjegyzése
settings-history-custom = Csak annak megjegyzése, amit Ön választ
settings-history-never = Soha ne jegyezze meg az előzményeket
settings-history-never-description = A { -brand-short-name } nem menti tovább a felkeresett oldalakat, a letöltéseit, és azt, amit a keresőmezőkbe és az űrlapokba ír. A már mentett előzmények megmaradnak, amíg nem törli őket.
settings-history-choices-label = Amit a { -brand-short-name } megjegyez
settings-history-choices-description = Válassza ki, hogy a { -brand-short-name } mentse-e a böngészési, letöltési, keresési és űrlapelőzményeit.

## Privacy and protection: Advanced

settings-certificates-label = Tanúsítványok
settings-certificates-description = A tanúsítvány bizonyítja, hogy a biztonságos kapcsolat a valódi webhelyhez vezet.
settings-certificates-third-party-label = Megbízás az eszközre telepített gyökértanúsítványokban
settings-certificates-third-party-description = A biztonsági szoftverek és a munkahelyek saját tanúsítványokat telepítenek a biztonságos kapcsolatok ellenőrzéséhez.
settings-proxy-label = Proxy
settings-proxy-description = A proxy a { -brand-short-name } és az internet között áll, ilyet üzemeltethet például a munkahelye.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Frissítések telepítése
settings-help-label = Súgó
settings-help-docs = A { -brand-short-name } dokumentációja
settings-help-privacy = Adatvédelmi irányelvek
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval a Redditen
settings-help-bluesky = { -brand-short-name } a Blueskyon
settings-import-export-label = Importálás és exportálás
settings-import-export-description = Hozza át a lapjait, a Kedvenceit és az előzményeit egy másik böngészőből, vagy vigye át őket egy másik böngészőbe.

## General: Battery and performance

settings-battery-label = Akkumulátor és teljesítmény
settings-battery-keywords = energiatakarékos akkumulátor energia áram töltő teljesítmény hardveres gyorsítás battery saver power performance
settings-battery-saver-label = Az Energiatakarékos mód bekapcsolása
settings-battery-saver-description = Az Energiatakarékos mód hosszabb akkumulátor-üzemidőt ad. Amíg be van kapcsolva, a { -brand-short-name } kevesebb képkockát rajzol a gyors kijelzőkön, lelassítja a háttérben lévő lapokat, és a Workspace-eket 30 perccel az elhagyásuk után elaltatja.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Amikor az eszköz akkumulátorról működik
settings-battery-saver-always = Mindig
settings-battery-saver-never = Soha
settings-battery-acceleration-label = Hardveres gyorsítás használata
settings-battery-acceleration-description = A { -brand-short-name } az eszköz grafikus csipjével rajzolja ki az oldalakat és a videókat. Ha az oldalak hibásan jelennek meg, vagy a videó akadozik, kapcsolja ki a hardveres gyorsítást, és indítsa újra a { -brand-short-name }t.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Az Energiatakarékos mód be van kapcsolva
settings-battery-notice-body = A { -brand-short-name } kevesebb képkockát rajzol a gyors kijelzőkön, lelassítja a háttérben lévő lapokat, és a Workspace-eket 30 perccel az elhagyásuk után elaltatja.
settings-battery-notice-settings = Az Energiatakarékos mód beállításai
settings-battery-notice-off = Kikapcsolás egyelőre

## Appearance: Workspace panel

settings-panel-label = Workspace-sáv
settings-panel-description = A Workspace-sávban vannak a lapjai és a csoportjai.
settings-panel-keywords = sáv panel oldal bal jobb szél rögzített lapok sorok pins side left right
settings-panel-side-label = Az ablak melyik oldalán
settings-panel-side-left = Bal
settings-panel-side-right = Jobb
settings-panel-side-failed = Nem sikerült áthelyezni a Workspace-sávot.
settings-panel-reveal-label = A rejtett Workspace-sáv megjelenítése az ablak szélénél
settings-panel-reveal-description = Tartsa a mutatót az ablak szélén, hogy a Workspace-sáv visszajöjjön.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Amíg a Workspace-sáv rejtve van, az egérrel az eszköztárat is úgy éri el, hogy a mutatót az ablak szélén tartja.
settings-panel-pins-rows = A rögzített lapok megjelenített sorainak száma

## Appearance: Workspace switcher

settings-switcher-label = Workspace-váltó
settings-switcher-description = A váltó a Workspace-sáv tetején van, és egyik Workspace-ből a másikba viszi.
settings-switcher-keywords = váltó sor menü nevek görgetés workspace-ek switcher strip names scroll
settings-switcher-show-as = A Workspace-ek megjelenítése így
settings-switcher-menu = Menü
settings-switcher-menu-description = Egy gomb, amely megnevezi az aktuális Workspace-t, és megnyitja a Workspace-ei listáját.
settings-switcher-strip = Sor
settings-switcher-strip-description = Az összes Workspace-e egy sorban.
settings-switcher-names-label = Workspace-nevek a sorban
settings-switcher-names-all = Minden Workspace
settings-switcher-names-current = Csak a jelenlegi Workspace
settings-switcher-names-none = Nincs
settings-switcher-names-none-description = A Workspace nevének megtekintéséhez mutasson a Workspace ikonjára.
settings-switcher-name-place-label = A Workspace nevének helye
settings-switcher-name-place-below = Az ikon alatt
settings-switcher-name-place-beside = Az ikon mellett
settings-switcher-wheel-label = Görgetés a sor fölött egérrel vagy érintőpaddal
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = A sort csúsztatja
settings-switcher-wheel-switch = Workspace-t vált

## Appearance: Address bar and toolbar

settings-toolbar-label = Címsáv és eszköztár
settings-toolbar-keywords = cím címsáv eszköztár zero-g lebegő teljes képernyő address toolbar floating full screen
settings-toolbar-place-label = A címsáv és az eszköztár helye
settings-toolbar-place-above = Az ablak tetején
settings-toolbar-place-above-description = A címsáv és az eszköztár gombjai egy sorban vannak az ablak tetején.
settings-toolbar-place-panel = A Workspace-sávban
settings-toolbar-place-panel-description = A címsáv és az eszköztár gombjai a Workspace-sáv tetején vannak, az oldal pedig az ablak teljes magasságát kitölti.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = A Workspace-sáv elrejtőzik, a címsáv és a webhelyvezérlők pedig egy üvegsávban lebegnek az oldal teteje fölött.
settings-toolbar-fullscreen-autohide = Az eszköztár elrejtése teljes képernyőn

## Appearance: Addresses in the address bar

settings-address-display-label = Címek a címsávban
settings-address-display-keywords = cím url domain útvonal teljes keresőszavak address path full search terms
settings-address-display-how-much = Az oldal címéből ennyi látszik
settings-address-display-domain = A webhely neve
settings-address-display-path = Webhely és útvonal
settings-address-display-full = Teljes cím
settings-address-display-search-terms = A keresési találatok oldalán a cím helyett a keresőszavai jelenjenek meg

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = A címsáv gombjai
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Válassza ki, mely gombok legyenek a címsávban minden webhelyen. Gombot a Webhelybeállítások menüből is rögzíthet.
settings-address-pins-keywords = rögzítés eszköztár gombok javascript snip eltávolítás markup colorshift tiszta cím pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Be- vagy kikapcsolja a JavaScriptet az aktuális webhelyen, majd újratölti a lapot.
settings-address-pin-remove = Eltávolítás erről a webhelyről
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = A webhely egy részét minden látogatáskor eltávolítja, a Saját szűrők egy szabályaként.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = A megnyitott oldal egy részét eltávolítja az újratöltésig.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Teendők, megjegyzések és kiemelések hozzáadása az oldalhoz, és megosztásuk.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Megváltoztatja, hogyan néz ki az Ön számára az aktuális webhely.
settings-address-pin-clean-address = Tiszta cím másolása
settings-address-pin-clean-address-description = Az oldal címét a webhelyek által a hivatkozásokhoz fűzött követőkódok nélkül másolja.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = A macOS Átlátszóság csökkentése beállítása be van kapcsolva.
settings-transparency-system-windows = A Windows Átlátszósági effektusok beállítása ki van kapcsolva.
settings-transparency-system-linux = Az asztala nagy kontrasztú beállítása be van kapcsolva.
settings-transparency-unsupported-windows = Az átlátszósághoz a Windows 11 22H2 vagy újabb verziója kell.
settings-transparency-unsupported-linux = Az átlátszóság nem működik az Ön Linux-asztalán.
# settings-theme-transparency-label is off.
settings-transparency-off = Az átlátszóság ki van kapcsolva ezen az eszközön.

## Tabs: Idle tabs

settings-archive-label = Inaktív lapok
# "Archived Tabs" is a part of the History window.
settings-archive-description = Azok a lapok, amelyeket egyik eszközén sem használt, elhagyják a Workspace-üket. A lapokat az Előzményekben, az Archivált lapok alatt találja.
settings-archive-keywords = archiválás inaktív lapok automatikus bezárás nem használt csoportok splitek soha archive idle tabs auto close
settings-archive-tabs = Inaktív lapok archiválása a Workspace-ekben
# A menu of the four times below follows this label.
settings-archive-tabs-after = Egy lap ennyi idő után inaktív
settings-archive-tabs-after-12h = 12 óra
settings-archive-tabs-after-24h = 24 óra
settings-archive-tabs-after-7d = 7 nap
settings-archive-tabs-after-30d = 30 nap
settings-archive-groups-label = A csoportokban és Splitekben lévő lapok archiválása is
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Az a lap, amelynél a Soha ne archiválja beállítást választotta, a Workspace-ében marad.
# A menu of numbers of days follows this label.
settings-archive-keep = Az archivált lapok megőrzése
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } napig
       *[other] { $days } napig
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Inaktív Peekek archiválása
# A menu of the four times below follows this label.
settings-archive-peeks-after = Egy Peek ennyi idő után inaktív
settings-archive-peeks-after-hour = 1 óra
settings-archive-peeks-after-six-hours = 6 óra
settings-archive-peeks-after-day = 1 nap
settings-archive-peeks-after-week = 1 hét

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feedek
settings-feeds-keywords = satellite feedek hírforrás hírcsatorna rss atom olvasott elrejtés bejegyzések feeds read hide posts
settings-feeds-hide-read = RSS-bejegyzések elrejtése az elolvasásuk után

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Váltás a lapok és a Workspace-ek között
settings-tab-switching-keywords = lap előnézet rámutatás ctrl tab legutóbbi lapozás workspace-ek preview hover recent swipe
settings-tab-switching-preview-label = Előnézet megjelenítése, amikor egy lapra mutat
settings-tab-switching-preview-description = Az előnézet akkor is megjelenik, ha a billentyűzettel lép egy lapra.
settings-tab-switching-recent-label = A(z) { $keys } a legutóbb használt lapokra vált
settings-tab-switching-recent-description = Tartsa lenyomva az első billentyűt, és nyomja meg újra a Tab billentyűt, hogy még visszább lépjen. Ha ez ki van kapcsolva, a(z) { $keys } a Workspace következő lapjára lép.
settings-tab-switching-swipe-label = Workspace-váltás oldalirányú legyintéssel a Workspace-sáv fölött
settings-tab-switching-swipe-description = Legyintsen két ujjal balra vagy jobbra, vagy görgessen oldalra az egérrel: minden legyintés egy Workspace-szel lépteti az ablakot. Az egér fő görgőjének használatához görgetés közben tartsa lenyomva a Shift billentyűt.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Parancs
settings-keyboard-column-shortcut = Gyorsbillentyű
settings-keyboard-column-actions = Műveletek
# The buttons beside a shortcut.
settings-keyboard-change = Módosítás
settings-keyboard-cancel = Mégse
settings-keyboard-clear = Törlés
settings-keyboard-reset = Visszaállítás
# In a shortcut's place for a command that has none.
settings-keyboard-none = Nincs
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Ki
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Új gyorsbillentyű ehhez: { $command }
settings-keyboard-new-shortcut-placeholder = Nyomja meg az új billentyűt
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Új kattintás ehhez: { $command }
settings-keyboard-new-click-placeholder = Tartsa lenyomva a billentyűket, és kattintson ide
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Ez nem lehet gyorsbillentyű

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = A középső gombos kattintás új lapot nyit
settings-keyboard-click-menu = A(z) { $click } a helyi menüt nyitja meg
settings-keyboard-click-tab = A(z) { $click } új lapot nyit
settings-keyboard-click-peek = A(z) { $click } Peeket nyit
settings-keyboard-click-other = A(z) { $click } nem nyithat Quick Peeket

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Áthelyezi a(z) { $shortcut } gyorsbillentyűt ide: { $command }?
settings-keyboard-conflict-body = A(z) { $shortcut } ennek a parancsnak a gyorsbillentyűje: { $other }. Annak így nem lesz gyorsbillentyűje.
settings-keyboard-conflict-ok = Gyorsbillentyű áthelyezése

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Visszaállít minden gyorsbillentyűt?
settings-keyboard-reset-all-body = Minden módosított gyorsbillentyű visszaáll a { -brand-short-name } alapértelmezésére.
settings-keyboard-reset-all-ok = Összes visszaállítása
# The button that asks the question.
settings-keyboard-reset-all = Összes gyorsbillentyű visszaállítása
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Ezeket a gyorsbillentyűket a kiegészítői adják hozzá.

## Links: Links from other apps

settings-links-apps-label = Más alkalmazásokból érkező hivatkozások
settings-links-apps-keywords = peek külső hivatkozások linkek figyelmeztetés újratöltés elszigetelt archiválás inaktív external links warn reload isolated
settings-links-peek-label = A más alkalmazásokból érkező hivatkozások megnyitása Peekben
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = A Peek egy kis ablakban nyílik meg az alkalmazás fölött, és nem része egyik Workspace-nek sem. Ha meg szeretné tartani az oldalt, nyissa meg egy Workspace-ben.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = A más alkalmazásokból érkező hivatkozások új lapként nyílnak meg a legelöl lévő ablakban.
settings-links-peek-warn-label = Figyelmeztetés, mielőtt egy Peek oldala újratöltődik
settings-links-peek-warn-description = A Peek oldalának újra kell töltődnie ahhoz, hogy más bejelentkezéseket használó Workspace-ben nyíljon meg, például egy elszigetelt Workspace-ben. Az oldal elveszíti, amit beleírt, és lehet, hogy újra be kell jelentkeznie.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Az oldalakon lévő hivatkozások
settings-links-pages-keywords = quick peek rögzített lapok új lap háttér fókusz pins new tab background focus
settings-links-quick-peek-label = Hivatkozás megnyitása Quick Peekben ezzel: { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = A hivatkozás az aktuális lap fölött nyílik meg, a lap bejelentkezéseivel. A kattintás módosításához nyissa meg a Beállítások › Gyorsbillentyűk oldalt.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Ha ez a kapcsoló ki van kapcsolva, a(z) { $click } úgy működik, ahogyan a { -brand-short-name } nélkül.
settings-links-pins-quick-peek = A rögzített lapok hivatkozásainak megnyitása Quick Peekben, ha a hivatkozás másik webhelyre vezet, vagy új lapot nyit
settings-links-switch-to-new-tabs = Ha egy hivatkozás új lapon nyílik meg, váltson az új lapra

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Egy szabály a más alkalmazásokból érkező, adott webhelyre mutató hivatkozásokat az Ön által választott Workspace-be küldi. Az egyező hivatkozás Peekben nyílik meg a Workspace bejelentkezéseivel, a Peek gombja pedig áthelyezi az oldalt a Workspace-be. Ha a Peekek ki vannak kapcsolva, vagy a szabálynál be van kapcsolva a Peek kihagyása, a hivatkozás új lapként nyílik meg a Workspace-ben. A { -brand-short-name } az első egyező szabályt használja.
settings-links-rules-keywords = szabályok átirányítás dokkolás workspace rules routing dock
settings-links-rules-empty-title = Még nincs szabály
settings-links-rules-empty-body = Adjon hozzá egy szabályt, hogy egy webhely más alkalmazásokból érkező hivatkozásait egy Workspace-be dokkolja.
# The name of the list of rules.
settings-links-rules-list = Szabályok, sorrendben
settings-links-rules-add = Szabály hozzáadása

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Webhely
settings-links-rule-kind-contains = A cím tartalmazza
# The name of the handle that drags a rule to another place.
settings-links-rule-move = { $number }. szabály áthelyezése, { $value }
settings-links-rule-edit = { $number }. szabály szerkesztése
settings-links-rule-edit-tooltip = Szabály szerkesztése
settings-links-rule-delete = { $number }. szabály törlése
settings-links-rule-delete-tooltip = Szabály törlése
settings-links-rule-deleted = { $number }. szabály ({ $rule }) törölve.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Ez a szabály soha nem érvényesül.
settings-links-rule-never-applies-why = A(z) { $number }. szabály ({ $rule }) mindig előbb egyezik.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Lapként nyílik meg
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Elszigetelt: az itteni webhelyek nem látják a többi Workspace bejelentkezéseit
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Nincs Workspace
settings-links-rule-no-workspace-peek = A szabály Workspace-ét törölték. Válasszon másik Workspace-t, különben a hivatkozások Peekben nyílnak meg.
settings-links-rule-no-workspace-tab = A szabály Workspace-ét törölték. Válasszon másik Workspace-t, különben a hivatkozások új lapként nyílnak meg a legelöl lévő ablakban.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Webhely vagy egy cím része
settings-links-form-add-name = Szabály hozzáadása
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Egyezés alapja
settings-links-form-open-in = Megnyitás itt
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Válasszon Workspace-t
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (elszigetelt)
settings-links-rule-skip-peek = A Peek kihagyása
settings-links-form-save = Mentés
settings-links-form-hint-site = Írjon be egy webhelyet, például notion.so, vagy illesszen be egy címet.
settings-links-form-hint-contains = Írja be egy cím részét, például github.com/acme.
settings-links-form-invalid-site = Adjon meg egy webhelyet, például notion.so, vagy illesszen be egy címet.
settings-links-form-invalid-contains = Legalább 3 karaktert használjon, szóköz nélkül.
settings-links-form-duplicate = A(z) { $number }. szabály már erre vonatkozik: { $rule }.
settings-links-form-needs-workspace = Válasszon Workspace-t.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Ha egy másik alkalmazás a(z) { $value } webhelyre vagy a(z) { $value } egy aldomainjére mutató hivatkozást nyit meg, a { -brand-short-name } az oldalt Peekben nyitja meg, ennek a Workspace-nek a bejelentkezéseivel: { $workspace }.
settings-links-form-preview-site-tab = Ha egy másik alkalmazás a(z) { $value } webhelyre vagy a(z) { $value } egy aldomainjére mutató hivatkozást nyit meg, a { -brand-short-name } az oldalt új lapként nyitja meg itt: { $workspace }.
settings-links-form-preview-site-skip = Ha egy másik alkalmazás a(z) { $value } webhelyre vagy a(z) { $value } egy aldomainjére mutató hivatkozást nyit meg, a { -brand-short-name } az oldalt új lapként nyitja meg itt: { $workspace }, a szokásos Peek ablak kihagyásával.
settings-links-form-preview-contains-peek = Ha egy másik alkalmazás olyan hivatkozást nyit meg, amelynek a címében szerepel ez: „{ $value }”, a { -brand-short-name } az oldalt Peekben nyitja meg, ennek a Workspace-nek a bejelentkezéseivel: { $workspace }.
settings-links-form-preview-contains-tab = Ha egy másik alkalmazás olyan hivatkozást nyit meg, amelynek a címében szerepel ez: „{ $value }”, a { -brand-short-name } az oldalt új lapként nyitja meg itt: { $workspace }.
settings-links-form-preview-contains-skip = Ha egy másik alkalmazás olyan hivatkozást nyit meg, amelynek a címében szerepel ez: „{ $value }”, a { -brand-short-name } az oldalt új lapként nyitja meg itt: { $workspace }, a szokásos Peek ablak kihagyásával.
settings-links-form-isolated = A(z) { $workspace } elszigetelt.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = A(z) { $number }. szabály ({ $rule }) mindig előbb egyezik, így ez a szabály soha nem érvényesülne. Ettől még mentheti ezt a szabályt, majd a(z) { $number }. szabály fölé húzhatja.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Ezután a(z) { $numbers }. szabály soha nem érvényesülne.
       *[other] Ezután a(z) { $numbers }. szabály soha nem érvényesülne.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers }. és { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = { $number }. szabály hozzáadva.
settings-links-form-saved = { $number }. szabály mentve.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Mentve.
settings-kagi-link-not-set = Nincs beállítva.
settings-kagi-link-refused = Ez nem Kagi Session Link. Másolja ki újra a hivatkozást a Kagiból.
settings-kagi-signed-in = Bejelentkezve a Kagiba.
settings-kagi-sign-in-opened = Jelentkezzen be a Kagiba a megnyílt ablakban.
settings-kagi-sign-in = Bejelentkezés a Kagiba
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Ellenőrzés újra
settings-kagi-link-lead = Ha a Kagi-csomagjában nincs Privacy Pass, illessze be a Session Linkjét, hogy privát ablakokban is kereshessen.
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = Mentés
settings-kagi-link-clear = Törlés

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Privát ablakok: bejelentkezve Privacy Passszal. Még { $count } keresés van hátra.
       *[other] Privát ablakok: bejelentkezve Privacy Passszal. Még { $count } keresés van hátra.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Privát ablakok: elhasználta az e havi Privacy Pass-kereséseit. A keret ezen a napon újul meg: { $date }.
settings-kagi-private-unsupported-link = A Kagi-csomagja nem tartalmaz Privacy Passt, ezért a privát ablakok a Session Linkjét használják.
settings-kagi-private-unsupported = A Kagi-csomagja nem tartalmaz Privacy Passt, ezért a privát ablakok kijelentkezve maradnak.
settings-kagi-private-link = A privát ablakok a Session Linkjét használják.
settings-kagi-private-waiting = A privát ablakok akkor jelentkeznek be, amikor a Kagi elküldi a Privacy Pass-kereséseket.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = A privát ablakok Privacy Passszal jelentkeznek be a Kagiba, és a Kagi havonta meghatározott számú keresést engedélyez. A keret ezen a napon újul meg: { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = A Kagi-keresések elfogytak
settings-kagi-tokens-heading = Az e havi privát Kagi-keresések elfogytak
settings-kagi-tokens-allowance = A privát ablakok Privacy Passszal jelentkeznek be a Kagiba, és a Kagi havonta meghatározott számú keresést engedélyez.
settings-kagi-tokens-normal = A normál ablakok továbbra is a szokásos módon keresnek a Kagin.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Hirdetés- és követőblokkolás
settings-blocking-description = A { -brand-short-name } blokkolja a hirdetéseket és azokat a követőket, amelyek webhelyről webhelyre követik Önt. A módosítások az oldalak következő betöltésekor lépnek életbe.
settings-blocking-keywords = hirdetések reklám reklámblokkoló követők szűrőlisták ublock engedélyezett domainek ads adblock trackers filter lists

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Nincs blokkolás
settings-blocking-level-off-description = A { -brand-short-name } hirdetés- és követőblokkolása ki van kapcsolva.
settings-blocking-level-balanced = Kiegyensúlyozott blokkolás
settings-blocking-level-balanced-description = Blokkolja a hirdetéseket és a követőket, és ritkán okoz hibát egy webhelyen.
settings-blocking-level-strict = Szigorú blokkolás
settings-blocking-level-strict-description = Többet blokkol, például a közösségimédia-gombokat és a csaló webhelyeket. Egyes webhelyek hibásan működhetnek.
settings-blocking-level-custom = Egyéni
settings-blocking-level-custom-description = Ön választja ki, hogy a { -brand-short-name } mely hirdetés- és követőlistákat blokkolja, és sajátokat is hozzáadhat.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Blokkolási szint
settings-blocking-level-option-off = Ki
settings-blocking-level-option-balanced = Kiegyensúlyozott
settings-blocking-level-option-strict = Szigorú
settings-blocking-level-option-custom = Egyéni

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Mostantól Egyéni, a(z) { $level } listáiból kiindulva.
settings-blocking-now-custom-added = Mostantól Egyéni, a(z) { $level } listáiból kiindulva. Hozzáadva: { $host }.
settings-blocking-list-added = Hozzáadva: { $host }.
settings-blocking-change-failed = Nem sikerült módosítani a blokkolást.
settings-blocking-switched = Átváltva erre: { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Átvált erre: { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] A(z) { $level } listái felváltják az egyéni készletét.
        [one] A(z) { $level } listái felváltják az egyéni készletét. Az Ön által hozzáadott lista törlődik.
       *[other] A(z) { $level } listái felváltják az egyéni készletét. Az Ön által hozzáadott { $added } lista törlődik.
    }
settings-blocking-leave-custom-ok = { $level } használata

## The filter lists, shown under Custom

settings-blocking-lists-heading = Szűrőlisták
settings-blocking-lists-add = Lista hozzáadása
settings-blocking-lists-empty-title = Még nincs lista
settings-blocking-lists-empty-body = Semmi sincs blokkolva, amíg hozzá nem ad egy listát a címével.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Ön adta hozzá
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Ezt a listát ma nem sikerült betölteni. A { -brand-short-name } a(z) { $days } nappal ezelőtti másolatot használja.
       *[other] Ezt a listát ma nem sikerült betölteni. A { -brand-short-name } a(z) { $days } nappal ezelőtti másolatot használja.
    }
settings-blocking-list-never-loaded = Ezt a listát nem sikerült betölteni. Erről a listáról még semmi sincs blokkolva.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Ezt a listát egy másik eszközön adta hozzá. A { -brand-short-name } akkor tölti le ide a listát, ha engedélyezi.
settings-blocking-list-allow = Engedélyezés ezen az eszközön
settings-blocking-list-trusted-elsewhere = Ebben a listában egy másik eszközön megbízott. Bízzon meg benne itt is, hogy megbízható scriptleteket futtathasson ezen az eszközön.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Megbízom ebben a listában
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Megbízom ebben a listában: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = { $name } eltávolítása
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } eltávolítva.

## Adding a list by its address

settings-blocking-add-list-label = A lista címe
settings-blocking-add-list-name = Szűrőlista hozzáadása
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Amit a lista blokkol
settings-blocking-add-list-empty = Illessze be egy szűrőlista címét.
settings-blocking-add-list-not-https = Olyan listacímet adjon meg, amely https://-sel kezdődik.
settings-blocking-add-list-known = A { -brand-short-name } már ismeri ezt a listát. Kapcsolja be a listát lent.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = A { -brand-short-name } erről a címről tölti le a listát, a címe alapján nevezi el, és naprakészen tartja. A lista ebbe a kategóriába kerül: { $category }.
settings-blocking-add-list-failed = Ez a cím nem olyan lista, amelyet a { -brand-short-name } hozzá tud adni.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Megbízik ebben: { $name }?
settings-blocking-trust-warning = A lista közzétevője ezután bármely webhelyen sütiket állíthatna be, gombokra kattinthatna, és átírhatná a válaszokat.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = A Saját szűrők ezután bármely webhelyen sütiket állíthatnának be, gombokra kattinthatnának, és átírhatnák a válaszokat.
settings-blocking-trust-ok-filters = Megbízom a szűrőkben
settings-blocking-trust-ok-list = Megbízom a listában
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = A Saját szűrők megváltoztak egy másik eszközön, miközben a kérdés nyitva volt. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Engedélyezi ezt, és megbízik benne: { $name }?
settings-blocking-allow-body = Ez a lista egy másik eszközön megbízható. { settings-blocking-trust-warning } Ha megbízás nélkül engedélyezi a listát, a lista minden eszközön elveszíti a megbízhatóságát.
settings-blocking-allow-ok = Engedélyezés és megbízás
settings-blocking-allow-untrusted = Engedélyezés megbízás nélkül

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Engedélyezett domainek
settings-blocking-allowed-add = Domain hozzáadása
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = A { -brand-short-name } mindent átenged a listán szereplő domainekről, bármelyik webhelyen jár is. Ha egyetlen webhelyen szeretné kikapcsolni a blokkolást, nyissa meg a Beállítások › Webhelyek oldalt, és ott a webhelyet.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = A blokkolás ki van kapcsolva, ezért az engedélyezett domaineknek most nincs hatásuk. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Még nincs engedélyezett domain
settings-blocking-allowed-empty-body = Adjon hozzá egy domaint, ha a blokkolás elront valamit, amire egy webhelynek szüksége van.
settings-blocking-allowed-remove = { $domain } eltávolítása
settings-blocking-allowed-removed = { $domain } eltávolítva. A listák újra blokkolhatják ezt: { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Most hozzáadva
settings-blocking-allowed-add-label = Domain
settings-blocking-allowed-add-name = Engedélyezett domain hozzáadása
settings-blocking-allowed-add-preview = A { -brand-short-name } soha nem blokkolja az erre a domainre vagy a domain alatti bármely címre irányuló kéréseket.
settings-blocking-allowed-add-empty = Írjon be egy domaint, vagy illesszen be egy címet.
settings-blocking-allowed-add-invalid = Adjon meg egy domaint, például cdn.example.com.
settings-blocking-allowed-already = A(z) { $domain } már engedélyezve van.
settings-blocking-allowed-added = Engedélyezve: { $domain }.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Saját szűrők
settings-blocking-my-filters-trusted = A Saját szűrők megbízható scriptleteket használhatnak
settings-blocking-my-filters-note = Ide írhatja a saját szabályait, soronként egyet, a uBlock Origin szintaxisával. A { -brand-short-name } a szabályait a listákkal együtt használja.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = A blokkolás ki van kapcsolva, ezért a Saját szűrőknek most nincs hatásuk. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } A szabályai megváltoztak egy másik eszközön, ezért itt újra bízzon meg a Saját szűrőkben, hogy a szabályai megbízható scriptleteket futtathassanak.
settings-blocking-my-filters-note-off-changed = A blokkolás ki van kapcsolva, ezért a Saját szűrőknek most nincs hatásuk. { settings-blocking-my-filters-note } A szabályai megváltoztak egy másik eszközön, ezért itt újra bízzon meg a Saját szűrőkben, hogy a szabályai megbízható scriptleteket futtathassanak.
settings-blocking-my-filters-too-long = Ezek a szűrők túl hosszúak a mentéshez.
settings-blocking-my-filters-not-text = A szűrők csak egyszerű szöveget tartalmazhatnak.
settings-blocking-my-filters-saved = Mentve.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Saját szűrők
    .placeholder = Soronként egy szabály, például ||ads.example.com^ vagy example.com##.banner
settings-blocking-my-filters-save = Mentés

## The section's Advanced switches

settings-blocking-page-rules = Oldalelemek elrejtése és webhelyjavítások alkalmazása a listákból
settings-blocking-trusted-scriptlets = Megbízható scriptletek használata a uBlock Origin listáiból és azokból a listákból, amelyekben megbízik

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Hirdetések
settings-blocking-category-trackers = Követők
settings-blocking-category-annoyances = Zavaró elemek
settings-blocking-category-malware = Csalások és kártékony szoftverek
settings-blocking-category-fixes = Webhelyjavítások
settings-blocking-category-other = Egyéb

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Ujjlenyomat-készítés
settings-fingerprinting-description = Az ujjlenyomat-készítés az, amikor egy webhely sütik nélkül ismeri fel az eszközét olyan részletekből, mint a képernyőméret, a betűkészletek és a grafika. A { -brand-short-name } védelme olyanná teszi az eszközét, mint másokét, és ritkán okoz hibát egy webhelyen.
settings-fingerprinting-keywords = ujjlenyomat ujjlenyomat-készítés fingerprinting rfp canvas webgl szigorú strict
settings-fingerprinting-windows-label = Ujjlenyomat-készítés elleni védelem
settings-fingerprinting-windows-all = Minden ablakban
settings-fingerprinting-windows-private = Csak privát ablakokban
settings-fingerprinting-windows-off = Ki
settings-fingerprinting-strict-label = Szigorú ujjlenyomat-készítés elleni védelem
settings-fingerprinting-restore = A { -brand-short-name } alapértelmezéseinek visszaállítása
settings-fingerprinting-restored = A { -brand-short-name } alapértelmezései visszaállítva.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Néhány beállítás eltér a { -brand-short-name } alapértelmezéseitől
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Ez a kapcsoló eltér a { -brand-short-name } alapértelmezésétől. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Bekapcsolja mind a(z) { $total } szigorú beállítást, amelyek jobban védik Önt, de több webhelyen okozhatnak hibát.
settings-fingerprinting-strict-all = Mind a(z) { $total } szigorú beállítás be van kapcsolva, és egyes webhelyek hibásan működhetnek.
settings-fingerprinting-strict-some = A(z) { $total } szigorú beállításból { $on } van bekapcsolva. Az összes szigorú beállítás használatához kapcsolja be a kapcsolót.
settings-fingerprinting-strict-some-off-one = A(z) { $total } szigorú beállításból { $on } van bekapcsolva. Ki van kapcsolva: { $name }. Az összes szigorú beállítás használatához kapcsolja be a kapcsolót.
settings-fingerprinting-strict-some-off-two = A(z) { $total } szigorú beállításból { $on } van bekapcsolva. Ki van kapcsolva: { $first } és { $second }. Az összes szigorú beállítás használatához kapcsolja be a kapcsolót.
settings-fingerprinting-strict-some-on-one = A(z) { $total } szigorú beállításból { $on } van bekapcsolva. Csak ez van bekapcsolva: { $name }. Az összes szigorú beállítás használatához kapcsolja be a kapcsolót.
settings-fingerprinting-strict-some-on-two = A(z) { $total } szigorú beállításból { $on } van bekapcsolva. Csak ezek vannak bekapcsolva: { $first } és { $second }. Az összes szigorú beállítás használatához kapcsolja be a kapcsolót.

## Privacy and protection: Tracking

settings-tracking-label = Követés
settings-tracking-keywords = gpc globális adatvédelmi szabályozás do not track dnt követés lekérdezési paraméterek átirányítás hivatkozó tracking referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Követési paraméterek eltávolítása a megnyitott címekből
settings-tracking-bounce = Átirányításos követés blokkolása
settings-tracking-referrer-trim = Soha ne küldje el egy oldal teljes címét a következő webhelynek, amelyre lép

## Privacy and protection: Data breach warnings

settings-breaches-label = Figyelmeztetések adatsértésekre
settings-breaches-keywords = adatsértés adatszivárgás szivárgás breach pwned leak
settings-breaches-warn-label = Figyelmeztetés azokra a webhelyekre, amelyeknél az elmúlt évben adatsértés történt
settings-breaches-warn-description = A { -brand-short-name } a Have I Been Pwned adatsértési listájával veti össze a webhelyeket. A listát a { -brand-short-name } csak akkor tölti le a Mozillától, ha ez a figyelmeztetés be van kapcsolva.

## History and data: Private windows

settings-private-label = Privát ablakok
settings-private-keywords = privát értesítések letöltések mindig privát böngészés private notifications downloads
settings-private-always-label = Minden új ablak privát ablakként nyíljon meg
settings-private-always-description = A privát ablakokban megvannak a Kedvencei, de a Workspace-ei és a rögzített lapjai nincsenek. A már nyitott ablakok nem változnak.
settings-private-notifications-label = A webhelyek küldhetnek értesítéseket privát ablakokból
settings-private-notifications-description = A rendszere minden értesítést a privát ablakon kívül jelenít meg, és az ablak bezárása után is megőrzi.
settings-private-delete-downloads = A privát ablakban letöltött fájlok törlése az ablak bezárásakor

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarkletek
settings-bookmarklets-keywords = bookmarklet könyvjelzőalkalmazás javascript kedvencek favorites
settings-bookmarklets-run = Bookmarkletek futtatása a Kedvencekből

## Privacy and protection: Secure DNS

settings-dns-label = Biztonságos DNS
settings-dns-description = Válassza ki, hogyan keresse ki a { -brand-short-name } a felkeresett webhelyek címét.
settings-dns-keywords = dns doh trr https feletti dns dns over https feloldó resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Feloldó
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Belső nevek
settings-dns-exceptions-description = Ezek a domainek mindig a hálózata DNS-ét használják, mint például az otthoni vagy munkahelyi hálózat nevei.

# The three ways to look sites up, each with the line under it.
settings-dns-network = A hálózata DNS-e
settings-dns-network-description = Működik a belső nevekkel, a VPN-ekkel és az útválasztók szűrőivel. A hálózata láthatja, mely webhelyeket keresi.
settings-dns-fallback = Titkosítva, tartalékkal
settings-dns-fallback-description = A webhelyeket a lenti feloldón keresztül keresi ki, ha pedig az nem sikerül, a hálózata DNS-én keresztül.
settings-dns-strict = Csak titkosítva
settings-dns-strict-description = A webhelyeket csak a lenti feloldón keresztül keresi ki. Ha a feloldó nem érhető el, a webhelyek nem töltődnek be.

## History and data: Cookies and site data

settings-cookies-label = Sütik és oldaladatok
settings-cookies-keywords = sütik cookie oldaladatok webhelyadatok tárhely harmadik fél cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Sütik
settings-cookies-allow-all = Minden süti engedélyezése
settings-cookies-partition = Minden webhely sütijei csak az adott webhelyen
settings-cookies-block-trackers = A követők sütijeinek blokkolása
settings-cookies-block-unvisited = A nem látogatott webhelyek sütijeinek blokkolása
settings-cookies-block-other-sites = Más webhelyek sütijeinek blokkolása
settings-cookies-block-all = Minden süti blokkolása

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Egyiket sem
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Kiegészítő hozzáadása
settings-passwords-save = Mentés
settings-passwords-adding = A jelszókezelő kiegészítőjének hozzáadása…
settings-passwords-install-failed = Nem sikerült telepíteni a kiegészítőt. A { -brand-short-name } a következő indulásakor újra megpróbálja.
settings-passwords-saved = Mentve.
settings-passwords-failed = Nem sikerült módosítani a jelszókezelőt.
settings-passwords-heading = Jelszókezelő
settings-passwords-lead = A { -brand-short-name } nem tárol jelszavakat. Válassza ki a jelszókezelőjét, és a { -brand-short-name } hozzáadja a jelszókezelő kiegészítőjét.

## Passwords: Security keys

settings-security-keys-heading = Biztonsági kulcsok
settings-security-keys-lead = Állítsa be egy hardveres biztonsági kulcs PIN-kódját, tekintse meg és távolítsa el a rajta tárolt jelkulcsokat, és adjon hozzá ujjlenyomatokat.
settings-security-keys-open = Biztonsági kulcsok kezelése

## About: Release candidates

settings-release-candidates-label = Kiadásra jelölt változatok
settings-release-candidates-keywords = kiadásra jelölt release candidate rc béta beta frissítések updates
settings-release-candidates-receive-label = Kiadásra jelölt frissítések fogadása
settings-release-candidates-receive-description = Próbáljon ki minden kiadást, mielőtt megjelenik. A rendes kiadások mindenképp megérkeznek.

## About: Advanced

settings-log-level-label = Diagnosztikai napló szintje
settings-log-level-keywords = napló konzol hibakeresés diagnosztika log console debug diagnostics
settings-log-level-choose = Válassza ki, mennyit írjon a { -brand-short-name } a Böngészőkonzolba
settings-log-level-off = Ki
settings-log-level-error = Hibák
settings-log-level-warn = Figyelmeztetések
settings-log-level-info = Információk
settings-log-level-debug = Hibakeresés
settings-log-level-all = Minden
settings-about-config-label = Speciális beállítások
settings-about-config-description = Egy hibás érték az about:config oldalon elronthatja a { -brand-short-name }t.
settings-about-config-keywords = about:config beállítások preferences
settings-about-config-open = Az about:config megnyitása
settings-troubleshooting-label = Hibaelhárítási információk
settings-troubleshooting-description = Részletek a { -brand-short-name }ról és erről az eszközről, amelyeket megoszthat, amikor hibát jelent.
settings-troubleshooting-keywords = about:support hibaelhárítás támogatás diagnosztika troubleshooting support diagnostics
settings-troubleshooting-open = Az about:support megnyitása

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Oldal
settings-console-page-tooltip = Az oldal saját parancsfájljainak üzenetei
settings-console-extensions = Kiegészítők
settings-console-extensions-tooltip = A kiegészítők üzenetei
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Magának a { -brand-short-name }nak az üzenetei
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Egyetlen kiegészítő üzeneteinek megjelenítése
settings-console-all-extensions = Minden kiegészítő
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Kiegészítő: { $id }
