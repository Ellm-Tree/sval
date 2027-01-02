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
settings-page-title = Instellingen
# The name of the list of categories, said by a screen reader.
settings-page-nav = Instellingen
# The search field's name and the words in it while it is empty.
settings-page-search = Zoeken in Instellingen
# The name of the button that opens the user's Sval Card.
settings-page-card = Uw { -brand-short-name }-kaart
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Geen overeenkomende instellingen
settings-page-no-results-body = Controleer de spelling of probeer een ander woord.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Geavanceerd

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Annuleren
# Adds the item typed into a row that adds to a list.
settings-ui-add = Toevoegen
# Beside a line that says what just changed.
settings-ui-undo = Ongedaan maken
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } van { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Terug naar { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Algemeen
settings-pane-appearance = Uiterlijk
settings-pane-tabs = Tabbladen
settings-pane-links = Koppelingen
settings-pane-search = Zoeken en Launcher
settings-pane-downloads = Downloads
settings-pane-privacy = Privacy en bescherming
settings-pane-browsing-data = Geschiedenis en gegevens
settings-pane-passwords = Wachtwoorden
settings-pane-sites = Websites
settings-pane-extensions = Extensies
settings-pane-agents = Agents
settings-pane-devices = Synchronisatie en apparaten
settings-pane-keyboard = Sneltoetsen
settings-pane-about = Over { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Geschiedenis

## Headings over a group of a category's sections

settings-heading-accessibility = Toegankelijkheid
settings-heading-blocking = Blokkeren en volgen
settings-heading-connections = Verbindingen
settings-heading-warnings = Waarschuwingen

## General: Default browser

settings-default-is = { -brand-short-name } is uw standaardbrowser.
settings-default-is-not = { -brand-short-name } is niet uw standaardbrowser.
settings-default-keywords = standaardbrowser controleren default browser
settings-default-check-label = Controleren wanneer { -brand-short-name } start
settings-default-check-description = Als een andere browser de standaardbrowser is geworden, vraagt { -brand-short-name } of u wilt terugschakelen.

## General: New tabs

settings-new-tabs-label = Nieuwe tabbladen
settings-new-tabs-description = Ook een Workspace zonder tabbladen begint met een nieuw tabblad.
settings-new-tabs-keywords = startpagina homepage nieuw tabblad nieuw venster leeg adres home page new tab
settings-new-tabs-open-with = Nieuwe tabbladen openen met
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name }-startpagina
settings-new-tabs-blank = Een lege pagina
settings-new-tabs-custom = Een pagina die u kiest
settings-new-tabs-address = Het adres van de pagina
settings-new-tabs-favorites = Pins tonen op de { -brand-short-name }-startpagina

## General: Confirmations

settings-confirmations-label = Bevestigingen
settings-confirmations-keywords = afsluiten waarschuwen bevestigen vragen tabbladen quit tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Vragen voor afsluiten met { $key }
settings-confirmations-many-tabs = Vragen voordat veel tabbladen tegelijk worden geopend

## General: Sval's language, Website language and Spelling

settings-language-label = Taal van { -brand-short-name }
settings-language-description = De taal van de menu’s, berichten en notificaties van { -brand-short-name }.
settings-language-preferred = Taal
settings-language-keywords = taal talen vertaling language locale
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } downloadt { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } kon { $language } niet downloaden.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } kon de andere talen niet laden.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Opnieuw proberen
settings-website-language-label = Taal van websites
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Websites die in meerdere talen beschikbaar zijn, gebruiken de eerste taal op deze lijst. Schakel Websites al uw talen vertellen in onder Privacy en bescherming › Fingerprinting om websites op de andere talen te laten terugvallen.
settings-website-language-keywords = taal talen websites pagina’s language locale
settings-website-language-order = Talen, op volgorde
settings-website-language-add = Taal toevoegen
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Een taal toevoegen
settings-website-language-add-placeholder = Talen zoeken
settings-website-language-add-none = Geen overeenkomende talen.
settings-spelling-label = Spelling
settings-spelling-keywords = spelling spellingcontrole woordenboek woordenboeken spell check dictionary
settings-spelling-installed = Geïnstalleerde woordenboeken
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Meegeleverd met { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = { $name } verwijderen
settings-spelling-more = Meer woordenboeken ophalen

## General: Media

settings-media-pip-label = De knop Picture-in-picture op video’s tonen
settings-media-pip-description = Picture-in-picture speelt een video af in een klein venster dat boven uw andere vensters blijft.
settings-media-pip-switching = Een spelende video naar Picture-in-picture verplaatsen wanneer u van tabblad wisselt
settings-media-drm-label = Tegen kopiëren beveiligde video afspelen (DRM)
settings-media-drm-description = Streamingdiensten zoals Netflix hebben DRM nodig om video af te spelen. { -brand-short-name } downloadt de Widevine-software van Google wanneer u DRM inschakelt.
settings-media-keys-label = Bedienen wat er speelt met mediatoetsen
settings-media-keys-description = De toetsen voor afspelen, pauzeren en overslaan op uw toetsenbord of headset werken in { -brand-short-name }, ook terwijl u in een andere app bent.

## Appearance: Theme

settings-theme-label = Thema
settings-theme-description = Kies licht of donker voor { -brand-short-name } en voor websites die een donkere versie hebben.
settings-theme-follow-system = Systeem volgen
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = De themakleuren van Omarchy gebruiken
settings-theme-omarchy-description = De vensters van { -brand-short-name } beginnen met de achtergrond van uw Omarchy-thema en gaan over in de kleur van elke Workspace.
settings-theme-transparency-label = Transparantie van Workspaces tonen
settings-theme-transparency-description = Schakel deze instelling uit om de vensters, menu’s en dialoogvensters van { -brand-short-name } op dit apparaat ondoorzichtig te maken, zodat { -brand-short-name } de grafische chip minder belast.
settings-theme-manage = Thema’s beheren

## Appearance: Accessibility

settings-text-size-label = Tekstgrootte
settings-text-size-description = Kies hoe groot de tekst is in de vensters, menu’s en dialoogvensters van { -brand-short-name }. Websites blijven even groot.
settings-text-size-keywords = groter lettertype toegankelijkheid tekstgrootte bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Zoom
settings-zoom-description = Websites worden op deze grootte geopend.
settings-zoom-default = Standaardzoom
settings-fonts-label = Lettertypen
settings-fonts-description = Websites gebruiken dit lettertype en deze grootte wanneer ze zelf geen lettertype kiezen.
settings-fonts-font = Lettertype
settings-fonts-size = Grootte
settings-fonts-more = Meer lettertype-instellingen
settings-colors-label = Kleuren en koppelingen
settings-colors-description = Voor een stabieler contrast kan { -brand-short-name } elke website tonen in kleuren die u kiest.
settings-colors-replace = De kleuren van websites vervangen door die van u
settings-colors-replace-auto = Alleen wanneer uw systeem om meer contrast vraagt
settings-colors-replace-never = Nooit
settings-colors-replace-always = Altijd
settings-colors-choose = Kleuren kiezen…
settings-scrolling-label = Scrollen
settings-scrolling-keywords = vloeiend scrollen automatisch scrollen smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Automatisch scrollen gebruiken
settings-scrolling-autoscroll-description = Klik met de middelste muisknop op een pagina en beweeg daarna de aanwijzer om te scrollen.
settings-keyboard-nav-label = Toetsenbord op webpagina’s
settings-keyboard-nav-keywords = tab-toets focus cursortoetsen tekstcursor caret zoeken tijdens typen
settings-keyboard-nav-caret-label = Door pagina’s bewegen met een tekstcursor
settings-keyboard-nav-caret-description = De pijltoetsen bewegen een cursor door de tekst van een pagina, zoals in een document.
settings-keyboard-nav-find-typing = Tekst op een pagina zoeken zodra u begint te typen

## Search and Launcher

settings-search-before-label = Voordat u typt
settings-search-before-description = Kies wat de Launcher bij uw recente tabbladen toont voordat u typt.
settings-search-before-keywords = adresbalk launcher leeg vaak bezochte websites recent address bar
settings-search-before-frequent = Vaak bezochte websites
settings-search-before-recent = Recente zoekopdrachten
settings-search-engines-label = Zoekmachines
settings-search-engines-description = Typ om met een andere zoekmachine te zoeken het sleutelwoord van de zoekmachine in de Launcher, en daarna uw zoekopdracht.
settings-search-engines-keywords = standaardzoekmachine zoekmachine snelkoppelingen sleutelwoorden search engine
settings-search-engines-default = Standaardzoekmachine

## Downloads

settings-downloads-folder-label = Downloads opslaan
settings-downloads-folder-description = { -brand-short-name } slaat downloads in deze map op.
settings-downloads-always-ask = Vragen waar elk bestand moet worden opgeslagen
settings-file-types-label = Bestanden en apps
settings-file-types-description = Kies wat { -brand-short-name } doet met elk soort bestand, en met koppelingen die een andere app openen, zoals e-mailkoppelingen.
settings-file-types-other = Voor elk ander soort bestand
settings-file-types-other-save = Het bestand opslaan
settings-file-types-other-ask = Vragen of het bestand moet worden geopend of opgeslagen

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Beveiligde verbindingen
settings-https-description = Een beveiligde verbinding voorkomt dat anderen op uw netwerk een pagina lezen of wijzigen. Vragen voordat een website zonder beveiligde verbinding wordt geladen heet de Alleen-HTTPS-modus.
settings-https-ask = Vragen voordat een website zonder beveiligde verbinding wordt geladen
settings-https-ask-every-window = In elk venster
settings-https-ask-private = Alleen in privévensters
settings-https-ask-never = Nooit
settings-https-ask-never-description = { -brand-short-name } gebruikt voor sommige websites nog steeds een beveiligde verbinding.
settings-https-exceptions = Websites die zonder beveiligde verbinding mogen laden
settings-dangerous-label = Gevaarlijke websites en downloads
settings-dangerous-description = { -brand-short-name } controleert websites en downloads aan de hand van lijsten met bekende oplichting en schadelijke software.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Als een van deze uit staat, bent u minder beschermd tegen oplichting, schadelijke websites en gevaarlijke downloads.
settings-dangerous-sites = Gevaarlijke en misleidende websites blokkeren
settings-dangerous-downloads = Gevaarlijke downloads blokkeren
settings-dangerous-uncommon = Waarschuwen voor ongewenste en ongebruikelijke software

## History and data: History

settings-history-label = Geschiedenis
settings-history-description = Kies wat { -brand-short-name } onthoudt nadat u { -brand-short-name } sluit.
settings-history-remember = Geschiedenis onthouden
settings-history-custom = Alleen onthouden wat u kiest
settings-history-never = Nooit geschiedenis onthouden
settings-history-never-description = { -brand-short-name } slaat de pagina’s die u bezoekt, uw downloads en wat u in zoekvakken en formulieren typt niet meer op. Geschiedenis die al is opgeslagen, blijft tot u deze wist.
settings-history-choices-label = Wat { -brand-short-name } onthoudt
settings-history-choices-description = Kies of { -brand-short-name } uw navigatie-, download-, zoek- en formuliergeschiedenis opslaat.

## Privacy and protection: Advanced

settings-certificates-label = Certificaten
settings-certificates-description = Een certificaat bewijst dat een beveiligde verbinding bij de echte website uitkomt.
settings-certificates-third-party-label = De basiscertificaten vertrouwen die op dit apparaat zijn geïnstalleerd
settings-certificates-third-party-description = Beveiligingssoftware en werkgevers installeren eigen certificaten om beveiligde verbindingen te controleren.
settings-proxy-label = Proxy
settings-proxy-description = Een proxy staat tussen { -brand-short-name } en het internet, zoals een proxy die uw werkgever beheert.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Updates installeren
settings-help-label = Help
settings-help-docs = Documentatie van { -brand-short-name }
settings-help-privacy = Privacybeleid
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval op Reddit
settings-help-bluesky = { -brand-short-name } op Bluesky
settings-import-export-label = Importeren en exporteren
settings-import-export-description = Neem uw tabbladen, Favorieten en geschiedenis mee uit een andere browser, of neem ze mee naar een andere browser.

## General: Battery and performance

settings-battery-label = Batterij en prestaties
settings-battery-keywords = batterijbesparing batterij accu stroom energie netstroom prestaties hardwareversnelling battery saver
settings-battery-saver-label = Batterijbesparing inschakelen
settings-battery-saver-description = Met Batterijbesparing gaat uw batterij langer mee. Zolang Batterijbesparing is ingeschakeld, tekent { -brand-short-name } minder frames op een snel scherm, vertraagt tabbladen op de achtergrond en zet een Workspace in slaapstand 30 minuten nadat u de Workspace verlaat.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Wanneer dit apparaat op de batterij werkt
settings-battery-saver-always = Altijd
settings-battery-saver-never = Nooit
settings-battery-acceleration-label = Hardwareversnelling gebruiken
settings-battery-acceleration-description = { -brand-short-name } tekent pagina’s en video met de grafische chip van dit apparaat. Als pagina’s er verkeerd uitzien of video hapert, schakel hardwareversnelling dan uit en herstart { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Batterijbesparing is ingeschakeld
settings-battery-notice-body = { -brand-short-name } tekent minder frames op een snel scherm, vertraagt tabbladen op de achtergrond en zet een Workspace in slaapstand 30 minuten nadat u de Workspace verlaat.
settings-battery-notice-settings = Instellingen voor Batterijbesparing
settings-battery-notice-off = Voorlopig uitschakelen

## Appearance: Workspace panel

settings-panel-label = Workspace-paneel
settings-panel-description = In het Workspace-paneel staan uw tabbladen en groepen.
settings-panel-keywords = paneel kant links rechts rand pins rijen regels panel
settings-panel-side-label = Kant van het venster
settings-panel-side-left = Links
settings-panel-side-right = Rechts
settings-panel-side-failed = Kan het Workspace-paneel niet verplaatsen.
settings-panel-reveal-label = Het verborgen Workspace-paneel tonen aan de rand van het venster
settings-panel-reveal-description = Houd de aanwijzer aan de rand van het venster om het Workspace-paneel terug te halen.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Door de aanwijzer aan de rand te houden, bereikt u ook de werkbalk met de muis terwijl het Workspace-paneel verborgen is.
settings-panel-pins-rows = Aantal rijen pins om te tonen

## Appearance: Workspace switcher

settings-switcher-label = Workspace-wisselaar
settings-switcher-description = De wisselaar staat boven aan het Workspace-paneel en brengt u van de ene Workspace naar de andere.
settings-switcher-keywords = wisselaar strook menu namen scrollen workspaces switcher strip
settings-switcher-show-as = Uw Workspaces tonen als
settings-switcher-menu = Menu
settings-switcher-menu-description = Een knop die de Workspace noemt waarin u zich bevindt en de lijst met uw Workspaces opent.
settings-switcher-strip = Strook
settings-switcher-strip-description = Een rij met al uw Workspaces.
settings-switcher-names-label = Workspace-namen in de strook
settings-switcher-names-all = Elke Workspace
settings-switcher-names-current = Alleen de huidige Workspace
settings-switcher-names-none = Geen
settings-switcher-names-none-description = Wijs het pictogram van een Workspace aan om de naam van de Workspace te zien.
settings-switcher-name-place-label = Waar de naam van een Workspace staat
settings-switcher-name-place-below = Onder het pictogram
settings-switcher-name-place-beside = Naast het pictogram
settings-switcher-wheel-label = Scrollen boven de strook met een muis of trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Verschuift de strook
settings-switcher-wheel-switch = Wisselt van Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Adresbalk en werkbalk
settings-toolbar-keywords = adres adresbalk werkbalk zero-g zwevend volledig scherm toolbar full screen
settings-toolbar-place-label = Waar de adresbalk en werkbalk staan
settings-toolbar-place-above = Boven in het venster
settings-toolbar-place-above-description = De adresbalk en de werkbalkknoppen staan in een rij boven in het venster.
settings-toolbar-place-panel = In het Workspace-paneel
settings-toolbar-place-panel-description = De adresbalk en de werkbalkknoppen staan boven aan het Workspace-paneel, en de pagina beslaat de volledige hoogte van het venster.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Het Workspace-paneel wordt verborgen, en de adresbalk en de websitebediening zweven in een glazen balk boven aan de pagina.
settings-toolbar-fullscreen-autohide = De werkbalk verbergen in volledig scherm

## Appearance: Addresses in the address bar

settings-address-display-label = Adressen in de adresbalk
settings-address-display-keywords = adres url domein pad volledig zoektermen address domain
settings-address-display-how-much = Hoeveel van het adres van een pagina wordt getoond
settings-address-display-domain = Naam van de website
settings-address-display-path = Website en pad
settings-address-display-full = Volledig adres
settings-address-display-search-terms = Op een pagina met zoekresultaten uw zoekwoorden tonen in plaats van het adres

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Knoppen in de adresbalk
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Kies de knoppen die op elke website in de adresbalk staan. U kunt een knop ook vastmaken vanuit het menu Website-instellingen.
settings-address-pins-keywords = vastmaken pin werkbalk knoppen javascript snip verwijderen markup colorshift opgeschoond adres
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Schakelt JavaScript in of uit voor de website waarop u zich bevindt, en vernieuwt daarna het tabblad.
settings-address-pin-remove = Verwijderen van deze website
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Verwijdert bij elk bezoek een deel van een website, als regel in Mijn filters.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Verwijdert een deel van de open pagina tot u vernieuwt.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Voeg taken, opmerkingen en markeringen toe aan de pagina en deel ze.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Wijzigt hoe de website waarop u zich bevindt er voor u uitziet.
settings-address-pin-clean-address = Opgeschoond adres kopiëren
settings-address-pin-clean-address-description = Kopieert het adres van de pagina zonder de trackingcodes die websites aan koppelingen toevoegen.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = De instelling Verminder doorzichtigheid in macOS is ingeschakeld.
settings-transparency-system-windows = De instelling Transparantie-effecten in Windows is uitgeschakeld.
settings-transparency-system-linux = De instelling voor hoog contrast van uw bureaublad is ingeschakeld.
settings-transparency-unsupported-windows = Voor transparantie is Windows 11 versie 22H2 of nieuwer nodig.
settings-transparency-unsupported-linux = Transparantie werkt niet op uw Linux-bureaublad.
# settings-theme-transparency-label is off.
settings-transparency-off = Transparantie is uitgeschakeld op dit apparaat.

## Tabs: Idle tabs

settings-archive-label = Inactieve tabbladen
# "Archived Tabs" is a part of the History window.
settings-archive-description = Tabbladen die u op geen enkel apparaat hebt gebruikt, verlaten hun Workspace. U vindt de tabbladen in Geschiedenis, onder Gearchiveerde tabbladen.
settings-archive-keywords = archiveren archief inactieve tabbladen automatisch sluiten ongebruikt groepen splits nooit archive idle tabs
settings-archive-tabs = Inactieve tabbladen in Workspaces archiveren
# A menu of the four times below follows this label.
settings-archive-tabs-after = Een tabblad is inactief na
settings-archive-tabs-after-12h = 12 uur
settings-archive-tabs-after-24h = 24 uur
settings-archive-tabs-after-7d = 7 dagen
settings-archive-tabs-after-30d = 30 dagen
settings-archive-groups-label = Ook tabbladen in groepen en Splits archiveren
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Een tabblad dat u op Nooit archiveren zet, blijft in de Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Gearchiveerde tabbladen bewaren gedurende
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } dag
       *[other] { $days } dagen
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Inactieve Peeks archiveren
# A menu of the four times below follows this label.
settings-archive-peeks-after = Een Peek is inactief na
settings-archive-peeks-after-hour = 1 uur
settings-archive-peeks-after-six-hours = 6 uur
settings-archive-peeks-after-day = 1 dag
settings-archive-peeks-after-week = 1 week

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feeds
settings-feeds-keywords = satellite feeds rss atom gelezen verbergen berichten
settings-feeds-hide-read = RSS-berichten verbergen nadat u ze hebt gelezen

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Wisselen tussen tabbladen en Workspaces
settings-tab-switching-keywords = tabbladvoorbeeld voorbeeld aanwijzen ctrl tab recent vegen workspaces preview swipe
settings-tab-switching-preview-label = Een voorbeeld tonen wanneer u een tabblad aanwijst
settings-tab-switching-preview-description = Het voorbeeld verschijnt ook wanneer u met het toetsenbord naar een tabblad gaat.
settings-tab-switching-recent-label = { $keys } wisselt naar onlangs gebruikte tabbladen
settings-tab-switching-recent-description = Houd de eerste toets ingedrukt en druk opnieuw op Tab om verder terug te gaan. Als dit uit staat, gaat { $keys } naar het volgende tabblad in de Workspace.
settings-tab-switching-swipe-label = Zijwaarts vegen over het Workspace-paneel om van Workspace te wisselen
settings-tab-switching-swipe-description = Veeg met twee vingers naar links of rechts of scrol zijwaarts met uw muis, en elke veeg verplaatst het venster één Workspace. Houd Shift ingedrukt tijdens het scrollen om het hoofdwiel van de muis te gebruiken.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Opdracht
settings-keyboard-column-shortcut = Sneltoets
settings-keyboard-column-actions = Acties
# The buttons beside a shortcut.
settings-keyboard-change = Wijzigen
settings-keyboard-cancel = Annuleren
settings-keyboard-clear = Wissen
settings-keyboard-reset = Terugzetten
# In a shortcut's place for a command that has none.
settings-keyboard-none = Geen
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Uit
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Nieuwe sneltoets voor { $command }
settings-keyboard-new-shortcut-placeholder = Druk op de nieuwe toets
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nieuwe klik voor { $command }
settings-keyboard-new-click-placeholder = Houd de toetsen ingedrukt en klik hier
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Geen sneltoets

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Klikken met de middelste muisknop opent een nieuw tabblad
settings-keyboard-click-menu = { $click } opent het contextmenu
settings-keyboard-click-tab = { $click } opent een nieuw tabblad
settings-keyboard-click-peek = { $click } opent een Peek
settings-keyboard-click-other = { $click } kan geen Quick Peek openen

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = { $shortcut } verplaatsen naar { $command }?
settings-keyboard-conflict-body = { $shortcut } is de sneltoets voor { $other }, en die opdracht heeft daarna geen sneltoets meer.
settings-keyboard-conflict-ok = Sneltoets verplaatsen

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Elke sneltoets terugzetten?
settings-keyboard-reset-all-body = Elke sneltoets die u hebt gewijzigd, gaat terug naar de standaardwaarde van { -brand-short-name }.
settings-keyboard-reset-all-ok = Alles terugzetten
# The button that asks the question.
settings-keyboard-reset-all = Alle sneltoetsen terugzetten
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Uw extensies voegen deze sneltoetsen toe.

## Links: Links from other apps

settings-links-apps-label = Koppelingen uit andere apps
settings-links-apps-keywords = peek externe koppelingen links waarschuwen vernieuwen geïsoleerd archiveren inactief
settings-links-peek-label = Koppelingen uit andere apps openen in een Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Een Peek wordt geopend in een klein venster boven de app en hoort bij geen enkele Workspace. Open de pagina in een Workspace om de pagina te bewaren.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Koppelingen uit andere apps worden als nieuw tabblad in het voorste venster geopend.
settings-links-peek-warn-label = Waarschuwen voordat de pagina van een Peek wordt vernieuwd
settings-links-peek-warn-description = De pagina van een Peek moet worden vernieuwd om te openen in een Workspace met andere aanmeldingen, zoals een geïsoleerde Workspace. De pagina verliest wat u hebt getypt, en u moet zich mogelijk opnieuw aanmelden.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Koppelingen in pagina’s
settings-links-pages-keywords = quick peek pins nieuw tabblad achtergrond focus koppelingen links
settings-links-quick-peek-label = Een koppeling openen in een Quick Peek met { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = De koppeling wordt boven het huidige tabblad geopend, met de aanmeldingen van het tabblad. Ga naar Instellingen › Sneltoetsen om de klik te wijzigen.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Als deze schakelaar uit staat, werkt { $click } zoals zonder { -brand-short-name }.
settings-links-pins-quick-peek = De koppelingen van een pin openen in een Quick Peek wanneer een koppeling naar een andere website leidt of een nieuw tabblad opent
settings-links-switch-to-new-tabs = Naar het nieuwe tabblad wisselen wanneer een koppeling in een nieuw tabblad wordt geopend

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Een regel stuurt de koppelingen van een website uit andere apps naar de Workspace die u kiest. Een overeenkomende koppeling wordt geopend in een Peek met de aanmeldingen van de Workspace, en de knop van de Peek verplaatst de pagina naar de Workspace. Als Peeks uit staan of De Peek overslaan voor de regel is ingeschakeld, wordt de koppeling als nieuw tabblad in de Workspace geopend. { -brand-short-name } gebruikt de eerste regel die overeenkomt.
settings-links-rules-keywords = regels routering docking dock workspace koppelingen
settings-links-rules-empty-title = Nog geen regels
settings-links-rules-empty-body = Voeg een regel toe om de koppelingen van een website uit andere apps naar een Workspace te sturen.
# The name of the list of rules.
settings-links-rules-list = Regels, op volgorde
settings-links-rules-add = Regel toevoegen

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Website
settings-links-rule-kind-contains = Adres bevat
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Regel { $number }, { $value }, verplaatsen
settings-links-rule-edit = Regel { $number } bewerken
settings-links-rule-edit-tooltip = Regel bewerken
settings-links-rule-delete = Regel { $number } verwijderen
settings-links-rule-delete-tooltip = Regel verwijderen
settings-links-rule-deleted = Regel { $number }, { $rule }, is verwijderd.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Deze regel wordt nooit toegepast.
settings-links-rule-never-applies-why = Regel { $number }, { $rule }, komt altijd eerst overeen.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Wordt als tabblad geopend
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Geïsoleerd: websites hier kunnen geen aanmeldingen uit andere Workspaces zien
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Geen Workspace
settings-links-rule-no-workspace-peek = De Workspace van deze regel is verwijderd. Kies een andere Workspace, anders worden koppelingen in een Peek geopend.
settings-links-rule-no-workspace-tab = De Workspace van deze regel is verwijderd. Kies een andere Workspace, anders worden koppelingen als nieuw tabblad in het voorste venster geopend.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Website of deel van een adres
settings-links-form-add-name = Een regel toevoegen
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Overeenkomen op
settings-links-form-open-in = Openen in
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Kies een Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (geïsoleerd)
settings-links-rule-skip-peek = De Peek overslaan
settings-links-form-save = Opslaan
settings-links-form-hint-site = Typ een website, zoals notion.so, of plak een adres.
settings-links-form-hint-contains = Typ een deel van een adres, zoals github.com/acme.
settings-links-form-invalid-site = Voer een website in zoals notion.so, of plak een adres.
settings-links-form-invalid-contains = Gebruik ten minste 3 tekens, zonder spaties.
settings-links-form-duplicate = Regel { $number } is al voor { $rule }.
settings-links-form-needs-workspace = Kies een Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Wanneer een andere app een koppeling naar { $value } of een subdomein van { $value } opent, opent { -brand-short-name } de pagina in een Peek die is aangemeld als { $workspace }.
settings-links-form-preview-site-tab = Wanneer een andere app een koppeling naar { $value } of een subdomein van { $value } opent, opent { -brand-short-name } de pagina als nieuw tabblad in { $workspace }.
settings-links-form-preview-site-skip = Wanneer een andere app een koppeling naar { $value } of een subdomein van { $value } opent, opent { -brand-short-name } de pagina als nieuw tabblad in { $workspace }, zonder het gebruikelijke Peek-venster.
settings-links-form-preview-contains-peek = Wanneer een andere app een koppeling met ‘{ $value }’ in het adres opent, opent { -brand-short-name } de pagina in een Peek die is aangemeld als { $workspace }.
settings-links-form-preview-contains-tab = Wanneer een andere app een koppeling met ‘{ $value }’ in het adres opent, opent { -brand-short-name } de pagina als nieuw tabblad in { $workspace }.
settings-links-form-preview-contains-skip = Wanneer een andere app een koppeling met ‘{ $value }’ in het adres opent, opent { -brand-short-name } de pagina als nieuw tabblad in { $workspace }, zonder het gebruikelijke Peek-venster.
settings-links-form-isolated = { $workspace } is geïsoleerd.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Regel { $number }, { $rule }, komt altijd eerst overeen, dus deze regel zou nooit worden toegepast. U kunt deze regel toch opslaan en daarna boven regel { $number } slepen.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Regel { $numbers } zou hierna nooit worden toegepast.
       *[other] De regels { $numbers } zouden hierna nooit worden toegepast.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } en { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Regel { $number } is toegevoegd.
settings-links-form-saved = Regel { $number } is opgeslagen.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Opgeslagen.
settings-kagi-link-not-set = Niet ingesteld.
settings-kagi-link-refused = Dat is geen Session Link van Kagi. Kopieer de koppeling opnieuw vanuit Kagi.
settings-kagi-signed-in = Aangemeld bij Kagi.
settings-kagi-sign-in-opened = Meld u aan bij Kagi in het venster dat is geopend.
settings-kagi-sign-in = Aanmelden bij Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Opnieuw controleren
settings-kagi-link-lead = Als uw Kagi-abonnement geen Privacy Pass heeft, plak dan uw Session Link om in privévensters te zoeken.
settings-kagi-link-label = Session Link van Kagi
settings-kagi-link-save = Opslaan
settings-kagi-link-clear = Wissen

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Privévensters: aangemeld met Privacy Pass. Nog { $count } zoekopdracht.
       *[other] Privévensters: aangemeld met Privacy Pass. Nog { $count } zoekopdrachten.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Privévensters: u hebt de Privacy Pass-zoekopdrachten van deze maand verbruikt. Ze worden op { $date } opnieuw ingesteld.
settings-kagi-private-unsupported-link = Uw Kagi-abonnement bevat geen Privacy Pass, dus privévensters gebruiken uw Session Link.
settings-kagi-private-unsupported = Uw Kagi-abonnement bevat geen Privacy Pass, dus privévensters zijn afgemeld.
settings-kagi-private-link = Privévensters gebruiken uw Session Link.
settings-kagi-private-waiting = Privévensters melden zich aan zodra Kagi Privacy Pass-zoekopdrachten verzendt.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Privévensters melden zich bij Kagi aan met Privacy Pass, en Kagi staat elke maand een vast aantal toe. Ze worden op { $date } opnieuw ingesteld.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi-zoekopdrachten verbruikt
settings-kagi-tokens-heading = De privézoekopdrachten bij Kagi van deze maand zijn verbruikt
settings-kagi-tokens-allowance = Privévensters melden zich bij Kagi aan met Privacy Pass, en Kagi staat elke maand een vast aantal toe.
settings-kagi-tokens-normal = Normale vensters zoeken nog steeds zoals gewoonlijk met Kagi.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Advertenties en trackers blokkeren
settings-blocking-description = { -brand-short-name } blokkeert advertenties en de trackers die u van website naar website volgen. Wijzigingen gelden de volgende keer dat een pagina wordt geladen.
settings-blocking-keywords = advertenties reclame adblock trackers filterlijsten ublock toegestane domeinen ads

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Geen blokkering
settings-blocking-level-off-description = Het blokkeren van advertenties en trackers door { -brand-short-name } is uitgeschakeld.
settings-blocking-level-balanced = Gebalanceerde blokkering
settings-blocking-level-balanced-description = Blokkeert advertenties en trackers, en verstoort zelden een website.
settings-blocking-level-strict = Strenge blokkering
settings-blocking-level-strict-description = Blokkeert meer, zoals socialemediaknoppen en oplichtingswebsites. Sommige websites werken mogelijk niet goed.
settings-blocking-level-custom = Aangepast
settings-blocking-level-custom-description = U kiest welke lijsten met advertenties en trackers { -brand-short-name } blokkeert, en kunt uw eigen lijsten toevoegen.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Blokkeringsniveau
settings-blocking-level-option-off = Uit
settings-blocking-level-option-balanced = Gebalanceerd
settings-blocking-level-option-strict = Streng
settings-blocking-level-option-custom = Aangepast

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Nu Aangepast, uitgaande van de lijsten van { $level }.
settings-blocking-now-custom-added = Nu Aangepast, uitgaande van de lijsten van { $level }. { $host } is toegevoegd.
settings-blocking-list-added = { $host } is toegevoegd.
settings-blocking-change-failed = Kan de blokkering niet wijzigen.
settings-blocking-switched = Overgeschakeld naar { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Overschakelen naar { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] De lijsten van { $level } vervangen uw aangepaste set.
        [one] De lijsten van { $level } vervangen uw aangepaste set. De lijst die u hebt toegevoegd, wordt verwijderd.
       *[other] De lijsten van { $level } vervangen uw aangepaste set. De { $added } lijsten die u hebt toegevoegd, worden verwijderd.
    }
settings-blocking-leave-custom-ok = { $level } gebruiken

## The filter lists, shown under Custom

settings-blocking-lists-heading = Filterlijsten
settings-blocking-lists-add = Lijst toevoegen
settings-blocking-lists-empty-title = Nog geen lijsten
settings-blocking-lists-empty-body = Er wordt niets geblokkeerd tot u een lijst toevoegt via het adres van de lijst.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Door u toegevoegd
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Kan deze lijst vandaag niet laden. { -brand-short-name } gebruikt de kopie van { $days } dag geleden.
       *[other] Kan deze lijst vandaag niet laden. { -brand-short-name } gebruikt de kopie van { $days } dagen geleden.
    }
settings-blocking-list-never-loaded = Kan deze lijst niet laden. Er wordt nog niets uit deze lijst geblokkeerd.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = U hebt deze lijst op een ander apparaat toegevoegd. { -brand-short-name } downloadt de lijst hier zodra u dat toestaat.
settings-blocking-list-allow = Toestaan op dit apparaat
settings-blocking-list-trusted-elsewhere = U hebt deze lijst op een ander apparaat vertrouwd. Vertrouw de lijst ook hier om de lijst vertrouwde scriptlets op dit apparaat te laten uitvoeren.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Deze lijst vertrouwen
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Deze lijst vertrouwen: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = { $name } verwijderen
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } is verwijderd.

## Adding a list by its address

settings-blocking-add-list-label = Adres van de lijst
settings-blocking-add-list-name = Een filterlijst toevoegen
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Wat de lijst blokkeert
settings-blocking-add-list-empty = Plak het adres van een filterlijst.
settings-blocking-add-list-not-https = Voer een lijstadres in dat met https:// begint.
settings-blocking-add-list-known = { -brand-short-name } kent deze lijst al. Schakel de lijst hieronder in.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } haalt de lijst van dit adres op, noemt de lijst naar de titel ervan en houdt de lijst bijgewerkt. De lijst komt onder { $category }.
settings-blocking-add-list-failed = Dat adres is geen lijst die { -brand-short-name } kan toevoegen.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = { $name } vertrouwen?
settings-blocking-trust-warning = De uitgever van de lijst kan dan op elke website cookies plaatsen, op knoppen klikken en antwoorden herschrijven.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Mijn filters kan dan op elke website cookies plaatsen, op knoppen klikken en antwoorden herschrijven.
settings-blocking-trust-ok-filters = Filters vertrouwen
settings-blocking-trust-ok-list = Lijst vertrouwen
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Mijn filters is op een ander apparaat gewijzigd terwijl u de vraag kreeg. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = { $name } toestaan en vertrouwen?
settings-blocking-allow-body = Deze lijst wordt op een ander apparaat vertrouwd. { settings-blocking-trust-warning } Als u de lijst niet-vertrouwd toestaat, verliest de lijst het vertrouwen op elk apparaat.
settings-blocking-allow-ok = Toestaan en vertrouwen
settings-blocking-allow-untrusted = Niet-vertrouwd toestaan

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Toegestane domeinen
settings-blocking-allowed-add = Domein toevoegen
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } laat alles door van de domeinen op deze lijst, op welke website u zich ook bevindt. Ga naar Instellingen › Websites en open de website om de blokkering voor één website uit te schakelen.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = De blokkering is uitgeschakeld, dus toegestane domeinen hebben nu geen effect. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Nog geen toegestane domeinen
settings-blocking-allowed-empty-body = Voeg een domein toe wanneer de blokkering iets verstoort wat een website nodig heeft.
settings-blocking-allowed-remove = { $domain } verwijderen
settings-blocking-allowed-removed = { $domain } is verwijderd. Lijsten kunnen { $domain } weer blokkeren.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Zojuist toegevoegd
settings-blocking-allowed-add-label = Domein
settings-blocking-allowed-add-name = Een toegestaan domein toevoegen
settings-blocking-allowed-add-preview = { -brand-short-name } blokkeert nooit verzoeken naar dit domein of een adres onder het domein.
settings-blocking-allowed-add-empty = Typ een domein of plak een adres.
settings-blocking-allowed-add-invalid = Voer een domein in zoals cdn.example.com.
settings-blocking-allowed-already = { $domain } is al toegestaan.
settings-blocking-allowed-added = { $domain } is toegestaan.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Mijn filters
settings-blocking-my-filters-trusted = Mijn filters vertrouwde scriptlets laten gebruiken
settings-blocking-my-filters-note = Schrijf hier uw eigen regels, één per regel, in de syntaxis van uBlock Origin. { -brand-short-name } gebruikt uw regels samen met de lijsten.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = De blokkering is uitgeschakeld, dus Mijn filters heeft nu geen effect. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Uw regels zijn op een ander apparaat gewijzigd, dus vertrouw Mijn filters hier opnieuw om uw regels vertrouwde scriptlets te laten uitvoeren.
settings-blocking-my-filters-note-off-changed = De blokkering is uitgeschakeld, dus Mijn filters heeft nu geen effect. { settings-blocking-my-filters-note } Uw regels zijn op een ander apparaat gewijzigd, dus vertrouw Mijn filters hier opnieuw om uw regels vertrouwde scriptlets te laten uitvoeren.
settings-blocking-my-filters-too-long = Deze filters zijn te lang om op te slaan.
settings-blocking-my-filters-not-text = Filters kunnen alleen platte tekst bevatten.
settings-blocking-my-filters-saved = Opgeslagen.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Mijn filters
    .placeholder = Eén regel per regel, zoals ||ads.example.com^ of example.com##.banner
settings-blocking-my-filters-save = Opslaan

## The section's Advanced switches

settings-blocking-page-rules = Pagina-elementen verbergen en websiteoplossingen uit de lijsten toepassen
settings-blocking-trusted-scriptlets = Vertrouwde scriptlets gebruiken uit de lijsten van uBlock Origin en de lijsten die u vertrouwt

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Advertenties
settings-blocking-category-trackers = Trackers
settings-blocking-category-annoyances = Ergernissen
settings-blocking-category-malware = Oplichting en malware
settings-blocking-category-fixes = Websiteoplossingen
settings-blocking-category-other = Overige

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingerprinting
settings-fingerprinting-description = Met fingerprinting herkent een website uw apparaat zonder cookies, aan details zoals schermgrootte, lettertypen en grafische eigenschappen. De bescherming van { -brand-short-name } laat uw apparaat lijken op dat van anderen, en verstoort zelden een website.
settings-fingerprinting-keywords = fingerprinting vingerafdruk rfp canvas webgl streng strict
settings-fingerprinting-windows-label = Bescherming tegen fingerprinting
settings-fingerprinting-windows-all = In elk venster
settings-fingerprinting-windows-private = Alleen in privévensters
settings-fingerprinting-windows-off = Uit
settings-fingerprinting-strict-label = Strenge bescherming tegen fingerprinting
settings-fingerprinting-restore = Standaardinstellingen van { -brand-short-name } herstellen
settings-fingerprinting-restored = De standaardinstellingen van { -brand-short-name } zijn hersteld.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Sommige instellingen wijken af van de standaardinstellingen van { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Deze schakelaar wijkt af van de standaardinstelling van { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Schakelt alle { $total } strenge instellingen in, die u beter beschermen en meer websites kunnen verstoren.
settings-fingerprinting-strict-all = Alle { $total } strenge instellingen zijn ingeschakeld, en sommige websites werken mogelijk niet goed.
settings-fingerprinting-strict-some = { $on } van de { $total } strenge instellingen zijn ingeschakeld. Zet de schakelaar aan om elke strenge instelling te gebruiken.
settings-fingerprinting-strict-some-off-one = { $on } van de { $total } strenge instellingen zijn ingeschakeld. { $name } is uitgeschakeld. Zet de schakelaar aan om elke strenge instelling te gebruiken.
settings-fingerprinting-strict-some-off-two = { $on } van de { $total } strenge instellingen zijn ingeschakeld. { $first } en { $second } zijn uitgeschakeld. Zet de schakelaar aan om elke strenge instelling te gebruiken.
settings-fingerprinting-strict-some-on-one = { $on } van de { $total } strenge instellingen is ingeschakeld. Alleen { $name } is ingeschakeld. Zet de schakelaar aan om elke strenge instelling te gebruiken.
settings-fingerprinting-strict-some-on-two = { $on } van de { $total } strenge instellingen zijn ingeschakeld. Alleen { $first } en { $second } zijn ingeschakeld. Zet de schakelaar aan om elke strenge instelling te gebruiken.

## Privacy and protection: Tracking

settings-tracking-label = Volgen
settings-tracking-keywords = gpc global privacy control do not track dnt volgen tracking queryparameters omleiding referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Trackingparameters verwijderen uit de adressen die u opent
settings-tracking-bounce = Volgen via omleidingen blokkeren
settings-tracking-referrer-trim = Nooit het volledige adres van een pagina verzenden naar de volgende website die u bezoekt

## Privacy and protection: Data breach warnings

settings-breaches-label = Waarschuwingen voor datalekken
settings-breaches-keywords = datalek lek gelekt breach pwned
settings-breaches-warn-label = Waarschuwen voor websites met een datalek in het afgelopen jaar
settings-breaches-warn-description = { -brand-short-name } controleert websites aan de hand van de lijst met datalekken van Have I Been Pwned, die { -brand-short-name } alleen van Mozilla downloadt zolang deze waarschuwing is ingeschakeld.

## History and data: Private windows

settings-private-label = Privévensters
settings-private-keywords = privé privévenster notificaties downloads altijd privénavigatie private browsing
settings-private-always-label = Elk nieuw venster als privévenster openen
settings-private-always-description = Privévensters hebben uw Favorieten, maar niet uw Workspaces en pins. Vensters die al open zijn, veranderen niet.
settings-private-notifications-label = Websites notificaties laten verzenden vanuit privévensters
settings-private-notifications-description = Uw systeem toont elke notificatie buiten het privévenster, en bewaart de notificatie nadat het venster is gesloten.
settings-private-delete-downloads = Bestanden die in een privévenster zijn gedownload verwijderen wanneer het venster sluit

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet javascript favorieten
settings-bookmarklets-run = Bookmarklets uit Favorieten uitvoeren

## Privacy and protection: Secure DNS

settings-dns-label = Veilige DNS
settings-dns-description = Kies hoe { -brand-short-name } het adres opzoekt van elke website die u bezoekt.
settings-dns-keywords = dns doh trr dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Interne namen
settings-dns-exceptions-description = Deze domeinen gebruiken altijd de DNS van uw netwerk, zoals namen op een thuis- of werknetwerk.

# The three ways to look sites up, each with the line under it.
settings-dns-network = De DNS van uw netwerk
settings-dns-network-description = Werkt met interne namen, VPN’s en routerfilters. Uw netwerk kan zien welke websites u opzoekt.
settings-dns-fallback = Versleuteld, met terugval
settings-dns-fallback-description = Zoekt websites op via de resolver hieronder, en via de DNS van uw netwerk wanneer dat mislukt.
settings-dns-strict = Alleen versleuteld
settings-dns-strict-description = Zoekt websites alleen op via de resolver hieronder. Als de resolver niet bereikbaar is, laden websites niet.

## History and data: Cookies and site data

settings-cookies-label = Cookies en websitegegevens
settings-cookies-keywords = cookies websitegegevens opslag derden third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Elke cookie toestaan
settings-cookies-partition = De cookies van elke website bij die website houden
settings-cookies-block-trackers = Cookies van trackers blokkeren
settings-cookies-block-unvisited = Cookies blokkeren van websites die u niet hebt bezocht
settings-cookies-block-other-sites = Cookies van andere websites blokkeren
settings-cookies-block-all = Elke cookie blokkeren

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Geen van deze
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Extensie toevoegen
settings-passwords-save = Opslaan
settings-passwords-adding = De extensie van de wachtwoordbeheerder toevoegen…
settings-passwords-install-failed = Kan de extensie niet installeren. { -brand-short-name } probeert het opnieuw bij de volgende start.
settings-passwords-saved = Opgeslagen.
settings-passwords-failed = Kan de wachtwoordbeheerder niet wijzigen.
settings-passwords-heading = Wachtwoordbeheerder
settings-passwords-lead = { -brand-short-name } bewaart geen wachtwoorden. Kies uw wachtwoordbeheerder, en { -brand-short-name } voegt de extensie van de wachtwoordbeheerder toe.

## Passwords: Security keys

settings-security-keys-heading = Beveiligingssleutels
settings-security-keys-lead = Stel de pincode van een hardwarebeveiligingssleutel in, bekijk en verwijder de wachtwoordsleutels die erop staan, en voeg vingerafdrukken toe.
settings-security-keys-open = Beveiligingssleutels beheren

## About: Release candidates

settings-release-candidates-label = Release candidates
settings-release-candidates-keywords = release candidate bèta beta updates testversie
settings-release-candidates-receive-label = Updates van release candidates ontvangen
settings-release-candidates-receive-description = Probeer elke release voordat de release uitkomt. Gewone releases komen hoe dan ook nog steeds binnen.

## About: Advanced

settings-log-level-label = Niveau van diagnostisch logboek
settings-log-level-keywords = logboek log console debug diagnostiek
settings-log-level-choose = Kies hoeveel { -brand-short-name } naar de Browserconsole schrijft
settings-log-level-off = Uit
settings-log-level-error = Fouten
settings-log-level-warn = Waarschuwingen
settings-log-level-info = Info
settings-log-level-debug = Debug
settings-log-level-all = Alles
settings-about-config-label = Geavanceerde voorkeuren
settings-about-config-description = Een verkeerde waarde in about:config kan { -brand-short-name } onbruikbaar maken.
settings-about-config-keywords = about:config voorkeuren preferences
settings-about-config-open = about:config openen
settings-troubleshooting-label = Probleemoplossingsinformatie
settings-troubleshooting-description = Bekijk details over { -brand-short-name } en dit apparaat om te delen wanneer u een probleem meldt.
settings-troubleshooting-keywords = about:support probleemoplossing ondersteuning diagnostiek troubleshooting support
settings-troubleshooting-open = about:support openen

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Pagina
settings-console-page-tooltip = Berichten van de eigen scripts van de pagina
settings-console-extensions = Extensies
settings-console-extensions-tooltip = Berichten van extensies
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Berichten van { -brand-short-name } zelf
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Berichten van één extensie tonen
settings-console-all-extensions = Alle extensies
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Extensie { $id }
