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
settings-page-title = Nastavení
# The name of the list of categories, said by a screen reader.
settings-page-nav = Nastavení
# The search field's name and the words in it while it is empty.
settings-page-search = Hledat v Nastavení
# The name of the button that opens the user's Sval Card.
settings-page-card = Vaše karta { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Neodpovídá žádné nastavení
settings-page-no-results-body = Zkontrolujte pravopis, nebo zkuste jiné slovo.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Rozšířené

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Zrušit
# Adds the item typed into a row that adds to a list.
settings-ui-add = Přidat
# Beside a line that says what just changed.
settings-ui-undo = Zpět
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } z { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Zpět do kategorie { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Obecné
settings-pane-appearance = Vzhled
settings-pane-tabs = Panely
settings-pane-links = Odkazy
settings-pane-search = Vyhledávání a Launcher
settings-pane-downloads = Stahování
settings-pane-privacy = Soukromí a ochrana
settings-pane-browsing-data = Historie a data
settings-pane-passwords = Hesla
settings-pane-sites = Weby
settings-pane-extensions = Rozšíření
settings-pane-agents = Agenti
settings-pane-devices = Synchronizace a zařízení
settings-pane-keyboard = Klávesové zkratky
settings-pane-about = O aplikaci { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Historie

## Headings over a group of a category's sections

settings-heading-accessibility = Přístupnost
settings-heading-blocking = Blokování a sledování
settings-heading-connections = Spojení
settings-heading-warnings = Varování

## General: Default browser

settings-default-is = { -brand-short-name } je váš výchozí prohlížeč.
settings-default-is-not = { -brand-short-name } není váš výchozí prohlížeč.
settings-default-keywords = výchozí prohlížeč kontrola default browser check
settings-default-check-label = Kontrolovat při spuštění aplikace { -brand-short-name }
settings-default-check-description = Pokud se výchozím stal jiný prohlížeč, { -brand-short-name } se zeptá, jestli to chcete vrátit.

## General: New tabs

settings-new-tabs-label = Nové panely
settings-new-tabs-description = Workspace bez panelů také začíná novým panelem.
settings-new-tabs-keywords = domovská stránka nový panel nové okno prázdná adresa home page homepage new tab new window blank address
settings-new-tabs-open-with = Nové panely se otevírají s
# The page Sval shows in a new tab.
settings-new-tabs-home = Domovská stránka aplikace { -brand-short-name }
settings-new-tabs-blank = Prázdná stránka
settings-new-tabs-custom = Stránka, kterou vyberete
settings-new-tabs-address = Adresa stránky
settings-new-tabs-favorites = Zobrazovat piny na domovské stránce aplikace { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Potvrzení
settings-confirmations-keywords = ukončit varovat potvrdit zeptat panely quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Zeptat se před ukončením klávesami { $key }
settings-confirmations-many-tabs = Zeptat se před otevřením mnoha panelů najednou

## General: Sval's language, Website language and Spelling

settings-language-label = Jazyk aplikace { -brand-short-name }
settings-language-description = Jazyk nabídek, zpráv a oznámení aplikace { -brand-short-name }.
settings-language-preferred = Jazyk
settings-language-keywords = jazyk překlad čeština language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } stahuje jazyk { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = Jazyk { $language } se nepodařilo stáhnout.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = Ostatní jazyky se nepodařilo načíst.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Zkusit znovu
settings-website-language-label = Jazyk webových stránek
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Weby, které existují ve více jazycích, použijí první jazyk z tohoto seznamu. Pokud mají weby moci použít i ty další, zapněte Sdělovat webům všechny vaše jazyky v části Soukromí a ochrana › Otisk prohlížeče.
settings-website-language-keywords = jazyk weby stránky language locale websites pages
settings-website-language-order = Jazyky v pořadí
settings-website-language-add = Přidat jazyk
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Přidat jazyk
settings-website-language-add-placeholder = Hledat jazyky
settings-website-language-add-none = Neodpovídá žádný jazyk.
settings-spelling-label = Pravopis
settings-spelling-keywords = kontrola pravopisu slovník slovníky spell check dictionary dictionaries
settings-spelling-installed = Nainstalované slovníky
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Součást aplikace { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Odebrat { $name }
settings-spelling-more = Získat další slovníky

## General: Media

settings-media-pip-label = Zobrazovat na videích tlačítko Obraz v obraze
settings-media-pip-description = Obraz v obraze přehrává video v malém okně, které zůstává nad ostatními okny.
settings-media-pip-switching = Při přepnutí panelu přesunout přehrávané video do režimu Obraz v obraze
settings-media-drm-label = Přehrávat video chráněné proti kopírování (DRM)
settings-media-drm-description = Streamovací služby, jako je Netflix, potřebují k přehrávání videa DRM. Když DRM zapnete, { -brand-short-name } stáhne software Widevine od Googlu.
settings-media-keys-label = Ovládat přehrávání multimediálními klávesami
settings-media-keys-description = Klávesy pro přehrávání, pozastavení a přeskočení na klávesnici nebo sluchátkách fungují v aplikaci { -brand-short-name }, i když jste zrovna v jiné aplikaci.

## Appearance: Theme

settings-theme-label = Motiv
settings-theme-description = Vyberte světlý nebo tmavý motiv pro { -brand-short-name } a pro weby, které mají tmavou verzi.
settings-theme-follow-system = Podle systému
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Použít barvy motivu Omarchy
settings-theme-omarchy-description = Okna aplikace { -brand-short-name } vycházejí z pozadí vašeho motivu Omarchy a plynule přecházejí do barvy každého Workspacu.
settings-theme-transparency-label = Zobrazovat průhlednost Workspaců
settings-theme-transparency-description = Vypnutím tohoto nastavení budou okna, nabídky a dialogy aplikace { -brand-short-name } na tomto zařízení neprůhledné a { -brand-short-name } bude méně zatěžovat grafický čip.
settings-theme-manage = Spravovat motivy vzhledu

## Appearance: Accessibility

settings-text-size-label = Velikost textu
settings-text-size-description = Vyberte, jak velký je text v oknech, nabídkách a dialozích aplikace { -brand-short-name }. Weby zůstanou stejně velké.
settings-text-size-keywords = větší písmo přístupnost bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent } %
settings-zoom-label = Velikost stránky
settings-zoom-description = Weby se otevírají v této velikosti.
settings-zoom-default = Výchozí velikost stránky
settings-fonts-label = Písma
settings-fonts-description = Weby použijí toto písmo a velikost, pokud si nezvolí vlastní.
settings-fonts-font = Písmo
settings-fonts-size = Velikost
settings-fonts-more = Další nastavení písem
settings-colors-label = Barvy a odkazy
settings-colors-description = Pro stálejší kontrast může { -brand-short-name } zobrazovat každý web v barvách, které si vyberete.
settings-colors-replace = Nahradit barvy webů vašimi
settings-colors-replace-auto = Jen když váš systém žádá vyšší kontrast
settings-colors-replace-never = Nikdy
settings-colors-replace-always = Vždy
settings-colors-choose = Vybrat barvy…
settings-scrolling-label = Posouvání
settings-scrolling-keywords = plynulé posouvání automatické posouvání smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Použít automatické posouvání
settings-scrolling-autoscroll-description = Klikněte na stránce prostředním tlačítkem myši a pohybem ukazatele stránku posouvejte.
settings-keyboard-nav-label = Klávesnice na webových stránkách
settings-keyboard-nav-keywords = klávesa tab zaměření kurzorové klávesy kurzor hledat při psaní tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = Procházet stránky textovým kurzorem
settings-keyboard-nav-caret-description = Šipky pohybují kurzorem v textu stránky stejně jako v dokumentu.
settings-keyboard-nav-find-typing = Hledat text na stránce, hned jak začnete psát

## Search and Launcher

settings-search-before-label = Než začnete psát
settings-search-before-description = Vyberte, co Launcher zobrazí spolu s nedávnými panely, než začnete psát.
settings-search-before-keywords = adresní řádek launcher prázdný časté weby nedávné address bar empty frequent sites recent
settings-search-before-frequent = Časté weby
settings-search-before-recent = Nedávná hledání
settings-search-engines-label = Vyhledávače
settings-search-engines-description = Pokud chcete hledat jiným vyhledávačem, napište do Launcheru jeho klíčové slovo a potom hledaný výraz.
settings-search-engines-keywords = výchozí vyhledávač zkratky klíčová slova default search engine shortcuts keywords
settings-search-engines-default = Výchozí vyhledávač

## Downloads

settings-downloads-folder-label = Ukládání stažených souborů
settings-downloads-folder-description = { -brand-short-name } ukládá stažené soubory do této složky.
settings-downloads-always-ask = Ptát se, kam uložit každý soubor
settings-file-types-label = Soubory a aplikace
settings-file-types-description = Vyberte, co { -brand-short-name } udělá s každým druhem souboru a s odkazy, které otevírají jinou aplikaci, například s e-mailovými odkazy.
settings-file-types-other = Pro každý jiný druh souboru
settings-file-types-other-save = Uložit soubor
settings-file-types-other-ask = Zeptat se, jestli soubor otevřít, nebo uložit

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Zabezpečená spojení
settings-https-description = Zabezpečené spojení brání ostatním ve vaší síti číst nebo měnit stránku. Dotazu před načtením webu bez zabezpečeného spojení se říká režim „pouze HTTPS“.
settings-https-ask = Zeptat se před načtením webu, který nemá zabezpečené spojení
settings-https-ask-every-window = V každém okně
settings-https-ask-private = Jen v anonymních oknech
settings-https-ask-never = Nikdy
settings-https-ask-never-description = U některých webů { -brand-short-name } zabezpečené spojení použije i tak.
settings-https-exceptions = Weby, které se smějí načíst bez zabezpečeného spojení
settings-dangerous-label = Nebezpečné weby a stahování
settings-dangerous-description = { -brand-short-name } porovnává weby a stahované soubory se seznamy známých podvodů a škodlivého softwaru.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Pokud je cokoli z toho vypnuté, máte slabší ochranu před podvody, škodlivými weby a nebezpečnými soubory.
settings-dangerous-sites = Blokovat nebezpečné a podvodné weby
settings-dangerous-downloads = Blokovat nebezpečná stahování
settings-dangerous-uncommon = Varovat před nežádoucím a neobvyklým softwarem

## History and data: History

settings-history-label = Historie
settings-history-description = Vyberte, co si { -brand-short-name } pamatuje po zavření.
settings-history-remember = Pamatovat si historii
settings-history-custom = Pamatovat si jen to, co vyberete
settings-history-never = Nikdy si nepamatovat historii
settings-history-never-description = { -brand-short-name } přestane ukládat stránky, které navštívíte, vaše stahování i to, co píšete do vyhledávacích polí a formulářů. Už uložená historie zůstane, dokud ji nevymažete.
settings-history-choices-label = Co si { -brand-short-name } pamatuje
settings-history-choices-description = Vyberte, jestli { -brand-short-name } ukládá historii prohlížení, stahování, hledání a formulářů.

## Privacy and protection: Advanced

settings-certificates-label = Certifikáty
settings-certificates-description = Certifikát dokládá, že zabezpečené spojení vede ke skutečnému webu.
settings-certificates-third-party-label = Důvěřovat kořenovým certifikátům nainstalovaným na tomto zařízení
settings-certificates-third-party-description = Bezpečnostní software a zaměstnavatelé instalují vlastní certifikáty, aby mohli kontrolovat zabezpečená spojení.
settings-proxy-label = Proxy
settings-proxy-description = Proxy stojí mezi aplikací { -brand-short-name } a internetem, například proxy vašeho zaměstnavatele.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Instalace aktualizací
settings-help-label = Nápověda
settings-help-docs = Dokumentace aplikace { -brand-short-name }
settings-help-privacy = Zásady ochrany osobních údajů
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval na Redditu
settings-help-bluesky = { -brand-short-name } na Bluesky
settings-import-export-label = Import a export
settings-import-export-description = Přeneste si panely, oblíbené a historii z jiného prohlížeče, nebo je přeneste do jiného prohlížeče.

## General: Battery and performance

settings-battery-label = Baterie a výkon
settings-battery-keywords = úsporný režim baterie napájení energie nabíječka výkon hardwarová akcelerace battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = Zapnout Úsporný režim
settings-battery-saver-description = Úsporný režim prodlužuje výdrž baterie. Dokud je Úsporný režim zapnutý, { -brand-short-name } vykresluje na rychlé obrazovce méně snímků, zpomaluje panely na pozadí a uspí Workspace 30 minut poté, co ho opustíte.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Když toto zařízení běží na baterii
settings-battery-saver-always = Vždy
settings-battery-saver-never = Nikdy
settings-battery-acceleration-label = Použít hardwarovou akceleraci
settings-battery-acceleration-description = { -brand-short-name } vykresluje stránky a video grafickým čipem tohoto zařízení. Pokud stránky vypadají špatně nebo se video zadrhává, hardwarovou akceleraci vypněte a restartujte aplikaci { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Úsporný režim je zapnutý
settings-battery-notice-body = { -brand-short-name } vykresluje na rychlé obrazovce méně snímků, zpomaluje panely na pozadí a uspí Workspace 30 minut poté, co ho opustíte.
settings-battery-notice-settings = Nastavení Úsporného režimu
settings-battery-notice-off = Prozatím vypnout

## Appearance: Workspace panel

settings-panel-label = Lišta Workspacu
settings-panel-description = V liště Workspacu jsou vaše panely a skupiny.
settings-panel-keywords = lišta strana vlevo vpravo okraj piny řádky panel side left right edge pins rows lines
settings-panel-side-label = Strana okna
settings-panel-side-left = Vlevo
settings-panel-side-right = Vpravo
settings-panel-side-failed = Lištu Workspacu se nepodařilo přesunout.
settings-panel-reveal-label = Zobrazit skrytou lištu Workspacu u okraje okna
settings-panel-reveal-description = Lištu Workspacu vrátíte tak, že podržíte ukazatel u okraje okna.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Podržením ukazatele u okraje se myší dostanete také k nástrojové liště, když je lišta Workspacu skrytá.
settings-panel-pins-rows = Počet zobrazených řádků pinů

## Appearance: Workspace switcher

settings-switcher-label = Přepínač Workspaců
settings-switcher-description = Přepínač je nahoře v liště Workspacu a přechází se jím z jednoho Workspacu do druhého.
settings-switcher-keywords = přepínač řada nabídka názvy posouvání workspacy switcher strip menu names scroll workspaces
settings-switcher-show-as = Zobrazit Workspacy jako
settings-switcher-menu = Nabídka
settings-switcher-menu-description = Tlačítko, které ukazuje název aktuálního Workspacu a otevírá seznam vašich Workspaců.
settings-switcher-strip = Řada
settings-switcher-strip-description = Řada všech vašich Workspaců.
settings-switcher-names-label = Názvy Workspaců v řadě
settings-switcher-names-all = Každý Workspace
settings-switcher-names-current = Jen aktuální Workspace
settings-switcher-names-none = Žádné
settings-switcher-names-none-description = Název Workspacu zobrazíte najetím na jeho ikonu.
settings-switcher-name-place-label = Kde je název Workspacu
settings-switcher-name-place-below = Pod ikonou
settings-switcher-name-place-beside = Vedle ikony
settings-switcher-wheel-label = Posouvání myší nebo trackpadem nad řadou
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Posouvá řadu
settings-switcher-wheel-switch = Přepíná Workspacy

## Appearance: Address bar and toolbar

settings-toolbar-label = Adresní řádek a nástrojová lišta
settings-toolbar-keywords = adresa nástrojová lišta zero-g plovoucí celá obrazovka address toolbar floating full screen
settings-toolbar-place-label = Kde jsou adresní řádek a nástrojová lišta
settings-toolbar-place-above = Nahoře v okně
settings-toolbar-place-above-description = Adresní řádek a tlačítka nástrojové lišty jsou v řadě přes horní část okna.
settings-toolbar-place-panel = V liště Workspacu
settings-toolbar-place-panel-description = Adresní řádek a tlačítka nástrojové lišty jsou nahoře v liště Workspacu a stránka zabírá celou výšku okna.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Lišta Workspacu se skryje a adresní řádek s ovládáním webu se vznáší ve skleněné liště nad horní částí stránky.
settings-toolbar-fullscreen-autohide = Skrýt nástrojovou lištu v režimu celé obrazovky

## Appearance: Addresses in the address bar

settings-address-display-label = Adresy v adresním řádku
settings-address-display-keywords = adresa url doména cesta celá hledané výrazy address domain path full search terms
settings-address-display-how-much = Jak velkou část adresy stránky zobrazit
settings-address-display-domain = Název webu
settings-address-display-path = Web a cesta
settings-address-display-full = Celá adresa
settings-address-display-search-terms = Na stránce s výsledky hledání zobrazit místo adresy hledaná slova

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Tlačítka adresního řádku
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Vyberte tlačítka, která jsou v adresním řádku na každém webu. Tlačítko můžete připnout také z nabídky Nastavení webu.
settings-address-pins-keywords = připnout nástrojová lišta tlačítka javascript snip odebrat markup colorshift čistá adresa pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Zapne nebo vypne JavaScript pro web, na kterém jste, a znovu načte panel.
settings-address-pin-remove = Odebrat z tohoto webu
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Odebere část webu při každé návštěvě, jako pravidlo v Mých filtrech.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Odebere část otevřené stránky, dokud ji znovu nenačtete.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Přidávejte na stránku úkoly, komentáře a zvýraznění a sdílejte je.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Změní, jak pro vás vypadá web, na kterém jste.
settings-address-pin-clean-address = Kopírovat čistou adresu
settings-address-pin-clean-address-description = Zkopíruje adresu stránky bez sledovacích kódů, které weby přidávají do odkazů.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = V macOS je zapnuté nastavení Omezit průhlednost.
settings-transparency-system-windows = Ve Windows je vypnuté nastavení Efekty průhlednosti.
settings-transparency-system-linux = Ve vašem desktopovém prostředí je zapnutý vysoký kontrast.
settings-transparency-unsupported-windows = Průhlednost vyžaduje Windows 11 verze 22H2 nebo novější.
settings-transparency-unsupported-linux = Průhlednost ve vašem desktopovém prostředí Linuxu nefunguje.
# settings-theme-transparency-label is off.
settings-transparency-off = Průhlednost je na tomto zařízení vypnutá.

## Tabs: Idle tabs

settings-archive-label = Neaktivní panely
# "Archived Tabs" is a part of the History window.
settings-archive-description = Panely, které jste nepoužili na žádném zařízení, opustí svůj Workspace. Najdete je v Historii v části Archivované panely.
settings-archive-keywords = archiv archivovat neaktivní panely automaticky zavřít nepoužívané skupiny splity nikdy archive idle tabs auto close unused groups splits never
settings-archive-tabs = Archivovat neaktivní panely ve Workspacech
# A menu of the four times below follows this label.
settings-archive-tabs-after = Panel je neaktivní po
settings-archive-tabs-after-12h = 12 hodinách
settings-archive-tabs-after-24h = 24 hodinách
settings-archive-tabs-after-7d = 7 dnech
settings-archive-tabs-after-30d = 30 dnech
settings-archive-groups-label = Archivovat i panely ve skupinách a Splitech
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Panel, kterému nastavíte Nikdy nearchivovat, ve svém Workspacu zůstane.
# A menu of numbers of days follows this label.
settings-archive-keep = Uchovávat archivované panely
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } den
        [few] { $days } dny
        [many] { $days } dne
       *[other] { $days } dní
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Archivovat neaktivní Peeky
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek je neaktivní po
settings-archive-peeks-after-hour = 1 hodině
settings-archive-peeks-after-six-hours = 6 hodinách
settings-archive-peeks-after-day = 1 dni
settings-archive-peeks-after-week = 1 týdnu

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feedy
settings-feeds-keywords = satellite feedy kanály rss atom přečtené skrýt příspěvky feeds read hide posts
settings-feeds-hide-read = Skrývat příspěvky RSS po přečtení

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Přepínání panelů a Workspaců
settings-tab-switching-keywords = náhled panelu najetí ctrl tab nedávné přejetí workspacy tab preview hover recent swipe workspaces
settings-tab-switching-preview-label = Zobrazit náhled při najetí na panel
settings-tab-switching-preview-description = Náhled se zobrazí i tehdy, když na panel přejdete klávesnicí.
settings-tab-switching-recent-label = { $keys } přepíná na nedávno použité panely
settings-tab-switching-recent-description = Držte první klávesu a dalším stiskem klávesy Tab přejdete dál do minulosti. Když je toto vypnuté, { $keys } přejde na další panel ve Workspacu.
settings-tab-switching-swipe-label = Přepínat Workspacy přejetím do strany nad lištou Workspacu
settings-tab-switching-swipe-description = Přejeďte dvěma prsty doleva nebo doprava nebo posouvejte myší do strany a každé přejetí posune okno o jeden Workspace. Pokud chcete použít hlavní kolečko myši, držte při posouvání Shift.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Příkaz
settings-keyboard-column-shortcut = Zkratka
settings-keyboard-column-actions = Akce
# The buttons beside a shortcut.
settings-keyboard-change = Změnit
settings-keyboard-cancel = Zrušit
settings-keyboard-clear = Vymazat
settings-keyboard-reset = Obnovit
# In a shortcut's place for a command that has none.
settings-keyboard-none = Žádná
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Vypnuto
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Nová zkratka pro { $command }
settings-keyboard-new-shortcut-placeholder = Stiskněte novou klávesu
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nové kliknutí pro { $command }
settings-keyboard-new-click-placeholder = Podržte klávesy a klikněte sem
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Tato klávesa nemůže být zkratkou

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Kliknutí prostředním tlačítkem otevírá nový panel
settings-keyboard-click-menu = { $click } otevírá místní nabídku
settings-keyboard-click-tab = { $click } otevírá nový panel
settings-keyboard-click-peek = { $click } otevírá Peek
settings-keyboard-click-other = { $click } nemůže otevírat Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Přesunout { $shortcut } na { $command }?
settings-keyboard-conflict-body = { $shortcut } je zkratka pro { $other }, a ten příkaz zůstane bez zkratky.
settings-keyboard-conflict-ok = Přesunout zkratku

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Obnovit všechny zkratky?
settings-keyboard-reset-all-body = Každá zkratka, kterou jste změnili, se vrátí na výchozí hodnotu aplikace { -brand-short-name }.
settings-keyboard-reset-all-ok = Obnovit vše
# The button that asks the question.
settings-keyboard-reset-all = Obnovit všechny zkratky
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Tyto zkratky přidávají vaše rozšíření.

## Links: Links from other apps

settings-links-apps-label = Odkazy z jiných aplikací
settings-links-apps-keywords = peek externí odkazy varovat znovu načíst izolovaný archivovat neaktivní external links warn reload isolated archive idle
settings-links-peek-label = Otevírat odkazy z jiných aplikací v Peeku
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek se otevře v malém okně nad aplikací a není součástí žádného Workspacu. Pokud si chcete stránku nechat, otevřete ji ve Workspacu.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Odkazy z jiných aplikací se otevírají jako nový panel v okně, které je nejvíc vpředu.
settings-links-peek-warn-label = Varovat, než se stránka Peeku znovu načte
settings-links-peek-warn-description = Stránka Peeku se musí znovu načíst, aby se otevřela ve Workspacu s jinými přihlášeními, například v izolovaném Workspacu. Stránka ztratí, co jste napsali, a možná se budete muset přihlásit znovu.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Odkazy na stránkách
settings-links-pages-keywords = quick peek piny nový panel pozadí zaměření pins new tab background focus
settings-links-quick-peek-label = Otevírat odkaz v Quick Peeku pomocí { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Odkaz se otevře nad aktuálním panelem, s přihlášeními tohoto panelu. Kliknutí změníte v Nastavení › Klávesové zkratky.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Když je tento přepínač vypnutý, { $click } funguje stejně jako bez aplikace { -brand-short-name }.
settings-links-pins-quick-peek = Otevírat odkazy pinu v Quick Peeku, když odkaz vede na jiný web nebo otevírá nový panel
settings-links-switch-to-new-tabs = Když se odkaz otevře v novém panelu, přepnout na nový panel

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Pravidlo posílá odkazy na daný web z jiných aplikací do Workspacu, který vyberete. Odpovídající odkaz se otevře v Peeku s přihlášeními tohoto Workspacu a tlačítko Peeku přesune stránku do Workspacu. Když jsou Peeky vypnuté nebo má pravidlo zapnuto Přeskočit Peek, odkaz se otevře jako nový panel ve Workspacu. { -brand-short-name } použije první pravidlo, které odpovídá.
settings-links-rules-keywords = pravidla směrování ukotvit workspace link docking rules routing dock
settings-links-rules-empty-title = Zatím žádná pravidla
settings-links-rules-empty-body = Přidejte pravidlo, které odkazy na daný web z jiných aplikací ukotví ve Workspacu.
# The name of the list of rules.
settings-links-rules-list = Pravidla v pořadí
settings-links-rules-add = Přidat pravidlo

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Web
settings-links-rule-kind-contains = Adresa obsahuje
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Přesunout pravidlo { $number }, { $value }
settings-links-rule-edit = Upravit pravidlo { $number }
settings-links-rule-edit-tooltip = Upravit pravidlo
settings-links-rule-delete = Smazat pravidlo { $number }
settings-links-rule-delete-tooltip = Smazat pravidlo
settings-links-rule-deleted = Pravidlo { $number }, { $rule }, bylo smazáno.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Toto pravidlo se nikdy nepoužije.
settings-links-rule-never-applies-why = Pravidlo { $number }, { $rule }, vždy odpovídá dřív.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Otevírá se jako panel
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Izolovaný: weby tady nevidí přihlášení z jiných Workspaců
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Žádný Workspace
settings-links-rule-no-workspace-peek = Workspace tohoto pravidla byl smazán. Vyberte jiný Workspace, jinak se odkazy otevírají v Peeku.
settings-links-rule-no-workspace-tab = Workspace tohoto pravidla byl smazán. Vyberte jiný Workspace, jinak se odkazy otevírají jako nový panel v okně, které je nejvíc vpředu.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Web nebo část adresy
settings-links-form-add-name = Přidat pravidlo
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Porovnávat podle
settings-links-form-open-in = Otevřít v
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Vyberte Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (izolovaný)
settings-links-rule-skip-peek = Přeskočit Peek
settings-links-form-save = Uložit
settings-links-form-hint-site = Zadejte web, například notion.so, nebo vložte adresu.
settings-links-form-hint-contains = Zadejte část adresy, například github.com/acme.
settings-links-form-invalid-site = Zadejte web, například notion.so, nebo vložte adresu.
settings-links-form-invalid-contains = Použijte aspoň 3 znaky bez mezer.
settings-links-form-duplicate = Pravidlo { $number } už platí pro { $rule }.
settings-links-form-needs-workspace = Vyberte Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Když jiná aplikace otevře odkaz na { $value } nebo na subdoménu { $value }, { -brand-short-name } otevře stránku v Peeku přihlášeném jako { $workspace }.
settings-links-form-preview-site-tab = Když jiná aplikace otevře odkaz na { $value } nebo na subdoménu { $value }, { -brand-short-name } otevře stránku jako nový panel ve { $workspace }.
settings-links-form-preview-site-skip = Když jiná aplikace otevře odkaz na { $value } nebo na subdoménu { $value }, { -brand-short-name } otevře stránku jako nový panel ve { $workspace } a obvyklé okno Peek vynechá.
settings-links-form-preview-contains-peek = Když jiná aplikace otevře odkaz, který má v adrese „{ $value }“, { -brand-short-name } otevře stránku v Peeku přihlášeném jako { $workspace }.
settings-links-form-preview-contains-tab = Když jiná aplikace otevře odkaz, který má v adrese „{ $value }“, { -brand-short-name } otevře stránku jako nový panel ve { $workspace }.
settings-links-form-preview-contains-skip = Když jiná aplikace otevře odkaz, který má v adrese „{ $value }“, { -brand-short-name } otevře stránku jako nový panel ve { $workspace } a obvyklé okno Peek vynechá.
settings-links-form-isolated = { $workspace } je izolovaný.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Pravidlo { $number }, { $rule }, vždy odpovídá dřív, takže by se toto pravidlo nikdy nepoužilo. Přesto ho můžete uložit a potom přetáhnout nad pravidlo { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Pravidlo { $numbers } by se potom nikdy nepoužilo.
        [few] Pravidla { $numbers } by se potom nikdy nepoužila.
        [many] Pravidla { $numbers } by se potom nikdy nepoužila.
       *[other] Pravidla { $numbers } by se potom nikdy nepoužila.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } a { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Pravidlo { $number } bylo přidáno.
settings-links-form-saved = Pravidlo { $number } bylo uloženo.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Uloženo.
settings-kagi-link-not-set = Nenastaveno.
settings-kagi-link-refused = To není Session Link služby Kagi. Zkopírujte odkaz z Kagi znovu.
settings-kagi-signed-in = Jste přihlášeni ke Kagi.
settings-kagi-sign-in-opened = Přihlaste se ke Kagi v okně, které se otevřelo.
settings-kagi-sign-in = Přihlásit se ke Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Zkontrolovat znovu
settings-kagi-link-lead = Pokud váš tarif Kagi nemá Privacy Pass, vložte svůj Session Link, abyste mohli hledat v anonymních oknech.
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = Uložit
settings-kagi-link-clear = Vymazat

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Anonymní okna: přihlášeno přes Privacy Pass. Zbývá { $count } hledání.
        [few] Anonymní okna: přihlášeno přes Privacy Pass. Zbývají { $count } hledání.
        [many] Anonymní okna: přihlášeno přes Privacy Pass. Zbývá { $count } hledání.
       *[other] Anonymní okna: přihlášeno přes Privacy Pass. Zbývá { $count } hledání.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Anonymní okna: hledání přes Privacy Pass na tento měsíc jste vyčerpali. Obnoví se { $date }.
settings-kagi-private-unsupported-link = Váš tarif Kagi Privacy Pass neobsahuje, takže anonymní okna používají váš Session Link.
settings-kagi-private-unsupported = Váš tarif Kagi Privacy Pass neobsahuje, takže anonymní okna jsou odhlášená.
settings-kagi-private-link = Anonymní okna používají váš Session Link.
settings-kagi-private-waiting = Anonymní okna se přihlásí, jakmile Kagi pošle hledání přes Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Anonymní okna se ke Kagi přihlašují přes Privacy Pass a Kagi jich každý měsíc povoluje daný počet. Obnoví se { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Hledání Kagi vyčerpána
settings-kagi-tokens-heading = Anonymní hledání Kagi na tento měsíc jsou vyčerpána
settings-kagi-tokens-allowance = Anonymní okna se ke Kagi přihlašují přes Privacy Pass a Kagi jich každý měsíc povoluje daný počet.
settings-kagi-tokens-normal = Běžná okna hledají v Kagi dál jako obvykle.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Blokování reklam a sledovacích prvků
settings-blocking-description = { -brand-short-name } blokuje reklamy a sledovací prvky, které vás sledují z webu na web. Změny se projeví při příštím načtení stránky.
settings-blocking-keywords = reklamy blokování reklam sledovací prvky seznamy filtrů povolené domény ads adblock trackers filter lists ublock allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Bez blokování
settings-blocking-level-off-description = Blokování reklam a sledovacích prvků v aplikaci { -brand-short-name } je vypnuté.
settings-blocking-level-balanced = Vyvážené blokování
settings-blocking-level-balanced-description = Blokuje reklamy a sledovací prvky a web rozbije jen zřídka.
settings-blocking-level-strict = Přísné blokování
settings-blocking-level-strict-description = Blokuje víc, například tlačítka sociálních sítí a podvodné weby. Některé weby se mohou rozbít.
settings-blocking-level-custom = Vlastní
settings-blocking-level-custom-description = Sami vybíráte, které seznamy reklam a sledovacích prvků { -brand-short-name } blokuje, a můžete přidat vlastní.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Úroveň blokování
settings-blocking-level-option-off = Vypnuto
settings-blocking-level-option-balanced = Vyvážené
settings-blocking-level-option-strict = Přísné
settings-blocking-level-option-custom = Vlastní

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Teď platí Vlastní, vychází ze seznamů úrovně { $level }.
settings-blocking-now-custom-added = Teď platí Vlastní, vychází ze seznamů úrovně { $level }. Přidáno: { $host }.
settings-blocking-list-added = Přidáno: { $host }.
settings-blocking-change-failed = Blokování se nepodařilo změnit.
settings-blocking-switched = Přepnuto na { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Přepnout na { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Vaši vlastní sadu nahradí seznamy úrovně { $level }.
        [one] Vaši vlastní sadu nahradí seznamy úrovně { $level }. Seznam, který jste přidali, se odebere.
        [few] Vaši vlastní sadu nahradí seznamy úrovně { $level }. { $added } seznamy, které jste přidali, se odeberou.
        [many] Vaši vlastní sadu nahradí seznamy úrovně { $level }. { $added } seznamu, které jste přidali, se odebere.
       *[other] Vaši vlastní sadu nahradí seznamy úrovně { $level }. { $added } seznamů, které jste přidali, se odebere.
    }
settings-blocking-leave-custom-ok = Použít { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Seznamy filtrů
settings-blocking-lists-add = Přidat seznam
settings-blocking-lists-empty-title = Zatím žádné seznamy
settings-blocking-lists-empty-body = Nic se neblokuje, dokud nepřidáte seznam pomocí jeho adresy.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Přidali jste vy
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Tento seznam se dnes nepodařilo načíst. { -brand-short-name } používá kopii z doby před { $days } dnem.
        [few] Tento seznam se dnes nepodařilo načíst. { -brand-short-name } používá kopii z doby před { $days } dny.
        [many] Tento seznam se dnes nepodařilo načíst. { -brand-short-name } používá kopii z doby před { $days } dne.
       *[other] Tento seznam se dnes nepodařilo načíst. { -brand-short-name } používá kopii z doby před { $days } dny.
    }
settings-blocking-list-never-loaded = Tento seznam se nepodařilo načíst. Zatím se z něj nic neblokuje.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Tento seznam jste přidali na jiném zařízení. { -brand-short-name } ho sem stáhne, jakmile ho povolíte.
settings-blocking-list-allow = Povolit na tomto zařízení
settings-blocking-list-trusted-elsewhere = Tomuto seznamu jste důvěřovali na jiném zařízení. Pokud má na tomto zařízení spouštět důvěryhodné skriptlety, důvěřujte mu i tady.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Důvěřovat tomuto seznamu
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Důvěřovat tomuto seznamu: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Odebrat { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = Odebráno: { $name }.

## Adding a list by its address

settings-blocking-add-list-label = Adresa seznamu
settings-blocking-add-list-name = Přidat seznam filtrů
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Co seznam blokuje
settings-blocking-add-list-empty = Vložte adresu seznamu filtrů.
settings-blocking-add-list-not-https = Zadejte adresu seznamu, která začíná na https://.
settings-blocking-add-list-known = Tento seznam už { -brand-short-name } zná. Zapněte ho níže.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } seznam z této adresy stáhne, pojmenuje ho podle jeho titulku a bude ho aktualizovat. Seznam se zařadí do kategorie { $category }.
settings-blocking-add-list-failed = Na této adrese není seznam, který by { -brand-short-name } mohl přidat.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Důvěřovat: { $name }?
settings-blocking-trust-warning = Vydavatel seznamu by pak mohl na jakémkoli webu nastavovat cookies, klikat na tlačítka a přepisovat odpovědi.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Moje filtry by pak mohly na jakémkoli webu nastavovat cookies, klikat na tlačítka a přepisovat odpovědi.
settings-blocking-trust-ok-filters = Důvěřovat filtrům
settings-blocking-trust-ok-list = Důvěřovat seznamu
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Moje filtry se během tohoto dotazu změnily na jiném zařízení. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Povolit a důvěřovat: { $name }?
settings-blocking-allow-body = Tento seznam je důvěryhodný na jiném zařízení. { settings-blocking-trust-warning } Pokud seznam povolíte jako nedůvěryhodný, ztratí důvěru na každém zařízení.
settings-blocking-allow-ok = Povolit a důvěřovat
settings-blocking-allow-untrusted = Povolit jako nedůvěryhodný

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Povolené domény
settings-blocking-allowed-add = Přidat doménu
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } propouští vše z domén na tomto seznamu, ať jste na kterémkoli webu. Pokud chcete blokování vypnout pro jeden web, přejděte do Nastavení › Weby a otevřete ho.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Blokování je vypnuté, takže povolené domény teď nemají žádný účinek. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Zatím žádné povolené domény
settings-blocking-allowed-empty-body = Přidejte doménu, když blokování rozbije něco, co web potřebuje.
settings-blocking-allowed-remove = Odebrat { $domain }
settings-blocking-allowed-removed = Doména { $domain } byla odebrána. Seznamy ji mohou znovu blokovat.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Právě přidáno
settings-blocking-allowed-add-label = Doména
settings-blocking-allowed-add-name = Přidat povolenou doménu
settings-blocking-allowed-add-preview = { -brand-short-name } nikdy neblokuje požadavky na tuto doménu ani na žádnou adresu pod ní.
settings-blocking-allowed-add-empty = Zadejte doménu, nebo vložte adresu.
settings-blocking-allowed-add-invalid = Zadejte doménu, například cdn.example.com.
settings-blocking-allowed-already = Doména { $domain } už je povolená.
settings-blocking-allowed-added = Doména { $domain } je povolená.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Moje filtry
settings-blocking-my-filters-trusted = Umožnit Mým filtrům používat důvěryhodné skriptlety
settings-blocking-my-filters-note = Tady můžete psát vlastní pravidla, jedno na řádek, v syntaxi uBlock Origin. { -brand-short-name } vaše pravidla používá spolu se seznamy.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Blokování je vypnuté, takže Moje filtry teď nemají žádný účinek. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Vaše pravidla se změnila na jiném zařízení. Pokud mají spouštět důvěryhodné skriptlety, důvěřujte tady Mým filtrům znovu.
settings-blocking-my-filters-note-off-changed = Blokování je vypnuté, takže Moje filtry teď nemají žádný účinek. { settings-blocking-my-filters-note } Vaše pravidla se změnila na jiném zařízení. Pokud mají spouštět důvěryhodné skriptlety, důvěřujte tady Mým filtrům znovu.
settings-blocking-my-filters-too-long = Tyto filtry jsou příliš dlouhé na uložení.
settings-blocking-my-filters-not-text = Filtry mohou obsahovat jen prostý text.
settings-blocking-my-filters-saved = Uloženo.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Moje filtry
    .placeholder = Jedno pravidlo na řádek, například ||ads.example.com^ nebo example.com##.banner
settings-blocking-my-filters-save = Uložit

## The section's Advanced switches

settings-blocking-page-rules = Skrývat prvky stránek a používat opravy webů ze seznamů
settings-blocking-trusted-scriptlets = Používat důvěryhodné skriptlety ze seznamů uBlock Origin a ze seznamů, kterým důvěřujete

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Reklamy
settings-blocking-category-trackers = Sledovací prvky
settings-blocking-category-annoyances = Obtěžující prvky
settings-blocking-category-malware = Podvody a malware
settings-blocking-category-fixes = Opravy webů
settings-blocking-category-other = Ostatní

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Otisk prohlížeče
settings-fingerprinting-description = Vytváření otisku prohlížeče je způsob, jak web rozpozná vaše zařízení bez cookies, podle podrobností, jako je velikost obrazovky, písma a grafika. Díky ochraně aplikace { -brand-short-name } vypadá vaše zařízení jako zařízení ostatních lidí a web se rozbije jen zřídka.
settings-fingerprinting-keywords = otisk prohlížeče otisk fingerprinting rfp canvas webgl přísná strict
settings-fingerprinting-windows-label = Ochrana před vytvářením otisku prohlížeče
settings-fingerprinting-windows-all = V každém okně
settings-fingerprinting-windows-private = Jen v anonymních oknech
settings-fingerprinting-windows-off = Vypnuto
settings-fingerprinting-strict-label = Přísná ochrana před vytvářením otisku prohlížeče
settings-fingerprinting-restore = Obnovit výchozí nastavení aplikace { -brand-short-name }
settings-fingerprinting-restored = Výchozí nastavení aplikace { -brand-short-name } bylo obnoveno.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Některá nastavení se liší od výchozích hodnot aplikace { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Tento přepínač se liší od výchozí hodnoty aplikace { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Zapne všech { $total } přísných nastavení, která vás chrání víc a mohou rozbít víc webů.
settings-fingerprinting-strict-all = Všech { $total } přísných nastavení je zapnuto a některé weby se mohou rozbít.
settings-fingerprinting-strict-some = Zapnuto je { $on } z { $total } přísných nastavení. Zapnutím přepínače použijete všechna přísná nastavení.
settings-fingerprinting-strict-some-off-one = Zapnuto je { $on } z { $total } přísných nastavení. Vypnuto je: { $name }. Zapnutím přepínače použijete všechna přísná nastavení.
settings-fingerprinting-strict-some-off-two = Zapnuto je { $on } z { $total } přísných nastavení. Vypnuto je: { $first } a { $second }. Zapnutím přepínače použijete všechna přísná nastavení.
settings-fingerprinting-strict-some-on-one = Zapnuto je { $on } z { $total } přísných nastavení. Zapnuto je jen: { $name }. Zapnutím přepínače použijete všechna přísná nastavení.
settings-fingerprinting-strict-some-on-two = Zapnuto je { $on } z { $total } přísných nastavení. Zapnuto je jen: { $first } a { $second }. Zapnutím přepínače použijete všechna přísná nastavení.

## Privacy and protection: Tracking

settings-tracking-label = Sledování
settings-tracking-keywords = sledování sledovací parametry přesměrování gpc global privacy control do not track dnt tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Odstraňovat sledovací parametry z adres, které otevíráte
settings-tracking-bounce = Blokovat sledování přesměrováním
settings-tracking-referrer-trim = Nikdy neposílat celou adresu stránky dalšímu webu, na který přejdete

## Privacy and protection: Data breach warnings

settings-breaches-label = Varování před úniky dat
settings-breaches-keywords = únik dat únik breach pwned leak
settings-breaches-warn-label = Varovat před weby, u kterých v posledním roce došlo k úniku dat
settings-breaches-warn-description = { -brand-short-name } porovnává weby se seznamem úniků služby Have I Been Pwned, který stahuje od Mozilly, jen dokud je toto varování zapnuté.

## History and data: Private windows

settings-private-label = Anonymní okna
settings-private-keywords = anonymní soukromé oznámení stahování vždy anonymní prohlížení private notifications downloads always private browsing mode
settings-private-always-label = Otevírat každé nové okno jako anonymní
settings-private-always-description = Anonymní okna mají vaše oblíbené, ale ne vaše Workspacy a piny. Okna, která už jsou otevřená, se nezmění.
settings-private-notifications-label = Umožnit webům posílat oznámení z anonymních oken
settings-private-notifications-description = Váš systém zobrazí každé oznámení mimo anonymní okno a ponechá ho i po zavření okna.
settings-private-delete-downloads = Při zavření anonymního okna smazat soubory, které v něm byly staženy

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklety
settings-bookmarklets-keywords = bookmarklet javascript oblíbené favorites
settings-bookmarklets-run = Spouštět bookmarklety z oblíbených

## Privacy and protection: Secure DNS

settings-dns-label = Zabezpečené DNS
settings-dns-description = Vyberte, jak { -brand-short-name } vyhledává adresu každého webu, který navštívíte.
settings-dns-keywords = dns doh trr dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Interní názvy
settings-dns-exceptions-description = Tyto domény vždy používají DNS vaší sítě, například názvy v domácí nebo pracovní síti.

# The three ways to look sites up, each with the line under it.
settings-dns-network = DNS vaší sítě
settings-dns-network-description = Funguje s interními názvy, VPN a filtry na routeru. Vaše síť vidí weby, které vyhledáváte.
settings-dns-fallback = Šifrované, se záložním řešením
settings-dns-fallback-description = Vyhledává weby přes resolver níže, a když to selže, přes DNS vaší sítě.
settings-dns-strict = Jen šifrované
settings-dns-strict-description = Vyhledává weby jen přes resolver níže. Pokud je resolver nedostupný, weby se nenačtou.

## History and data: Cookies and site data

settings-cookies-label = Cookies a data stránek
settings-cookies-keywords = cookies data stránek úložiště třetí strany site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Povolit všechny cookies
settings-cookies-partition = Ponechat cookies každého webu jen tomuto webu
settings-cookies-block-trackers = Blokovat cookies sledovacích prvků
settings-cookies-block-unvisited = Blokovat cookies webů, které jste nenavštívili
settings-cookies-block-other-sites = Blokovat cookies jiných webů
settings-cookies-block-all = Blokovat všechny cookies

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Žádný z nich
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Přidat rozšíření
settings-passwords-save = Uložit
settings-passwords-adding = Přidávání rozšíření správce hesel…
settings-passwords-install-failed = Rozšíření se nepodařilo nainstalovat. { -brand-short-name } to zkusí znovu při příštím spuštění.
settings-passwords-saved = Uloženo.
settings-passwords-failed = Správce hesel se nepodařilo změnit.
settings-passwords-heading = Správce hesel
settings-passwords-lead = { -brand-short-name } hesla neuchovává. Vyberte svého správce hesel a { -brand-short-name } přidá jeho rozšíření.

## Passwords: Security keys

settings-security-keys-heading = Bezpečnostní klíče
settings-security-keys-lead = Nastavte PIN hardwarového bezpečnostního klíče, zobrazte a odeberte přístupové klíče, které obsahuje, a přidejte otisky prstů.
settings-security-keys-open = Spravovat bezpečnostní klíče

## About: Release candidates

settings-release-candidates-label = Kandidáti na vydání
settings-release-candidates-keywords = kandidát na vydání beta aktualizace release candidate updates
settings-release-candidates-receive-label = Dostávat aktualizace kandidátů na vydání
settings-release-candidates-receive-description = Vyzkoušejte každé vydání dřív, než vyjde. Běžná vydání budete dostávat tak jako tak.

## About: Advanced

settings-log-level-label = Úroveň diagnostického protokolu
settings-log-level-keywords = protokol konzole ladění diagnostika log console debug diagnostics
settings-log-level-choose = Vyberte, kolik toho { -brand-short-name } zapisuje do Konzole prohlížeče
settings-log-level-off = Vypnuto
settings-log-level-error = Chyby
settings-log-level-warn = Varování
settings-log-level-info = Informace
settings-log-level-debug = Ladění
settings-log-level-all = Vše
settings-about-config-label = Pokročilé předvolby
settings-about-config-description = Špatná hodnota v about:config může { -brand-short-name } rozbít.
settings-about-config-keywords = about:config předvolby preferences
settings-about-config-open = Otevřít about:config
settings-troubleshooting-label = Technické informace
settings-troubleshooting-description = Zobrazte podrobnosti o aplikaci { -brand-short-name } a tomto zařízení, které můžete sdílet při hlášení problému.
settings-troubleshooting-keywords = about:support řešení potíží podpora diagnostika troubleshooting support diagnostics
settings-troubleshooting-open = Otevřít about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Stránka
settings-console-page-tooltip = Zprávy z vlastních skriptů stránky
settings-console-extensions = Rozšíření
settings-console-extensions-tooltip = Zprávy z rozšíření
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Zprávy ze samotné aplikace { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Zobrazit zprávy z jednoho rozšíření
settings-console-all-extensions = Všechna rozšíření
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Rozšíření { $id }
