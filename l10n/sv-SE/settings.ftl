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
settings-page-title = Inställningar
# The name of the list of categories, said by a screen reader.
settings-page-nav = Inställningar
# The search field's name and the words in it while it is empty.
settings-page-search = Sök i Inställningar
# The name of the button that opens the user's Sval Card.
settings-page-card = Ditt { -brand-short-name }-kort
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Inga inställningar matchar
settings-page-no-results-body = Kontrollera stavningen eller prova ett annat ord.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Avancerat

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Avbryt
# Adds the item typed into a row that adds to a list.
settings-ui-add = Lägg till
# Beside a line that says what just changed.
settings-ui-undo = Ångra
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } av { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Tillbaka till { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Allmänt
settings-pane-appearance = Utseende
settings-pane-tabs = Flikar
settings-pane-links = Länkar
settings-pane-search = Sök och Launcher
settings-pane-downloads = Nedladdningar
settings-pane-privacy = Sekretess och skydd
settings-pane-browsing-data = Historik och data
settings-pane-passwords = Lösenord
settings-pane-sites = Webbplatser
settings-pane-extensions = Tillägg
settings-pane-agents = Agenter
settings-pane-devices = Synkronisering och enheter
settings-pane-keyboard = Tangentbordsgenvägar
settings-pane-about = Om { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Historik

## Headings over a group of a category's sections

settings-heading-accessibility = Tillgänglighet
settings-heading-blocking = Blockering och spårning
settings-heading-connections = Anslutningar
settings-heading-warnings = Varningar

## General: Default browser

settings-default-is = { -brand-short-name } är din standardwebbläsare.
settings-default-is-not = { -brand-short-name } är inte din standardwebbläsare.
settings-default-keywords = standardwebbläsare standard webbläsare kontrollera default browser
settings-default-check-label = Kontrollera när { -brand-short-name } startar
settings-default-check-description = Om en annan webbläsare har blivit standard frågar { -brand-short-name } om du vill byta tillbaka.

## General: New tabs

settings-new-tabs-label = Nya flikar
settings-new-tabs-description = En Workspace utan flikar börjar också med en ny flik.
settings-new-tabs-keywords = startsida hemsida ny flik nytt fönster tom sida adress home page new tab
settings-new-tabs-open-with = Nya flikar öppnas med
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name }-startsidan
settings-new-tabs-blank = En tom sida
settings-new-tabs-custom = En sida som du väljer
settings-new-tabs-address = Sidans adress
settings-new-tabs-favorites = Visa pins på { -brand-short-name }-startsidan

## General: Confirmations

settings-confirmations-label = Bekräftelser
settings-confirmations-keywords = avsluta varna bekräfta fråga flikar quit confirm
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Fråga innan du avslutar med { $key }
settings-confirmations-many-tabs = Fråga innan många flikar öppnas på en gång

## General: Sval's language, Website language and Spelling

settings-language-label = Språk i { -brand-short-name }
settings-language-description = Språket i menyer, meddelanden och aviseringar i { -brand-short-name }.
settings-language-preferred = Språk
settings-language-keywords = språk översättning svenska language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } laddar ner { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } kunde inte ladda ner { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } kunde inte ladda de andra språken.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Försök igen
settings-website-language-label = Språk på webbplatser
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Webbplatser som finns på flera språk använder det första språket i den här listan. Om du vill låta webbplatser falla tillbaka på de övriga slår du på Berätta för webbplatser om alla dina språk i Sekretess och skydd › Fingeravtrycksspårning.
settings-website-language-keywords = språk webbplatser sidor language locale websites pages
settings-website-language-order = Språk, i ordning
settings-website-language-add = Lägg till språk
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Lägg till ett språk
settings-website-language-add-placeholder = Sök språk
settings-website-language-add-none = Inga språk matchar.
settings-spelling-label = Stavning
settings-spelling-keywords = stavning stavningskontroll ordlista ordlistor rättstavning spell check dictionary
settings-spelling-installed = Installerade ordlistor
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Följer med { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Ta bort { $name }
settings-spelling-more = Hämta fler ordlistor

## General: Media

settings-media-pip-label = Visa knappen för bild-i-bild på videor
settings-media-pip-description = Bild-i-bild spelar upp en video i ett litet fönster som ligger kvar ovanpå dina andra fönster.
settings-media-pip-switching = Flytta en video som spelas till bild-i-bild när du byter flik
settings-media-drm-label = Spela upp kopieringsskyddad video (DRM)
settings-media-drm-description = Strömningstjänster som Netflix behöver DRM för att spela upp video. { -brand-short-name } laddar ner Googles Widevine-programvara när du slår på DRM.
settings-media-keys-label = Styr det som spelas med medietangenter
settings-media-keys-description = Tangenterna för uppspelning, paus och hoppa över på ditt tangentbord eller headset fungerar i { -brand-short-name }, även medan du är i en annan app.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = Välj ljust eller mörkt för { -brand-short-name } och för webbplatser som har en mörk version.
settings-theme-follow-system = Följ systemet
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Använd färgerna från Omarchys tema
settings-theme-omarchy-description = Fönstren i { -brand-short-name } utgår från bakgrunden i ditt Omarchy-tema och tonar över i varje Workspaces färg.
settings-theme-transparency-label = Visa genomskinlighet i Workspaces
settings-theme-transparency-description = Stäng av den här inställningen för att göra fönster, menyer och dialogrutor i { -brand-short-name } ogenomskinliga på den här enheten, så att { -brand-short-name } belastar grafikkretsen mindre.
settings-theme-manage = Hantera teman

## Appearance: Accessibility

settings-text-size-label = Textstorlek
settings-text-size-description = Välj hur stor texten är i fönster, menyer och dialogrutor i { -brand-short-name }. Webbplatser behåller sin storlek.
settings-text-size-keywords = större teckensnitt textstorlek tillgänglighet bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Zoom
settings-zoom-description = Webbplatser öppnas i den här storleken.
settings-zoom-default = Standardzoom
settings-fonts-label = Teckensnitt
settings-fonts-description = Webbplatser använder det här teckensnittet och den här storleken när de inte väljer egna.
settings-fonts-font = Teckensnitt
settings-fonts-size = Storlek
settings-fonts-more = Fler teckensnittsinställningar
settings-colors-label = Färger och länkar
settings-colors-description = För jämnare kontrast kan { -brand-short-name } visa alla webbplatser i färger som du väljer.
settings-colors-replace = Ersätt webbplatsers färger med dina
settings-colors-replace-auto = Bara när ditt system begär mer kontrast
settings-colors-replace-never = Aldrig
settings-colors-replace-always = Alltid
settings-colors-choose = Välj färger…
settings-scrolling-label = Rullning
settings-scrolling-keywords = mjuk rullning autorullning scrolla smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Använd autorullning
settings-scrolling-autoscroll-description = Klicka med mittenknappen på musen på en sida och flytta sedan pekaren för att rulla.
settings-keyboard-nav-label = Tangentbord på webbsidor
settings-keyboard-nav-keywords = tabbtangent fokus piltangenter textmarkör sök medan du skriver tab key focus caret
settings-keyboard-nav-caret-label = Flytta genom sidor med en textmarkör
settings-keyboard-nav-caret-description = Piltangenterna flyttar en markör genom sidans text, som i ett dokument.
settings-keyboard-nav-find-typing = Sök efter text på en sida så fort du börjar skriva

## Search and Launcher

settings-search-before-label = Innan du skriver
settings-search-before-description = Välj vad Launchern listar tillsammans med dina senaste flikar innan du skriver.
settings-search-before-keywords = adressfält launcher tom ofta besökta webbplatser senaste address bar frequent recent
settings-search-before-frequent = Ofta besökta webbplatser
settings-search-before-recent = Senaste sökningar
settings-search-engines-label = Sökmotorer
settings-search-engines-description = Om du vill söka med en annan sökmotor skriver du sökmotorns nyckelord i Launchern och sedan din sökning.
settings-search-engines-keywords = standardsökmotor sökmotor genvägar nyckelord default search engine keywords
settings-search-engines-default = Standardsökmotor

## Downloads

settings-downloads-folder-label = Spara nedladdningar
settings-downloads-folder-description = { -brand-short-name } sparar nedladdningar i den här mappen.
settings-downloads-always-ask = Fråga var varje fil ska sparas
settings-file-types-label = Filer och appar
settings-file-types-description = Välj vad { -brand-short-name } gör med varje typ av fil och med länkar som öppnar en annan app, till exempel e-postlänkar.
settings-file-types-other = För alla andra typer av filer
settings-file-types-other-save = Spara filen
settings-file-types-other-ask = Fråga om filen ska öppnas eller sparas

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Säkra anslutningar
settings-https-description = En säker anslutning hindrar andra i ditt nätverk från att läsa eller ändra en sida. Att fråga innan en webbplats laddas utan säker anslutning kallas Endast HTTPS-läge.
settings-https-ask = Fråga innan en webbplats utan säker anslutning laddas
settings-https-ask-every-window = I alla fönster
settings-https-ask-private = Bara i privata fönster
settings-https-ask-never = Aldrig
settings-https-ask-never-description = { -brand-short-name } använder fortfarande en säker anslutning för vissa webbplatser.
settings-https-exceptions = Webbplatser som får laddas utan säker anslutning
settings-dangerous-label = Farliga webbplatser och nedladdningar
settings-dangerous-description = { -brand-short-name } kontrollerar webbplatser och nedladdningar mot listor över kända bedrägerier och skadlig programvara.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Om något av de här är av har du sämre skydd mot bedrägerier, skadliga webbplatser och farliga nedladdningar.
settings-dangerous-sites = Blockera farliga och vilseledande webbplatser
settings-dangerous-downloads = Blockera farliga nedladdningar
settings-dangerous-uncommon = Varna för oönskad och ovanlig programvara

## History and data: History

settings-history-label = Historik
settings-history-description = Välj vad { -brand-short-name } kommer ihåg när du har stängt webbläsaren.
settings-history-remember = Kom ihåg historik
settings-history-custom = Kom bara ihåg det du väljer
settings-history-never = Kom aldrig ihåg historik
settings-history-never-description = { -brand-short-name } slutar spara sidorna du besöker, dina nedladdningar och det du skriver i sökrutor och formulär. Historik som redan är sparad finns kvar tills du rensar den.
settings-history-choices-label = Vad { -brand-short-name } kommer ihåg
settings-history-choices-description = Välj om { -brand-short-name } sparar din surf-, nedladdnings-, sök- och formulärhistorik.

## Privacy and protection: Advanced

settings-certificates-label = Certifikat
settings-certificates-description = Ett certifikat bevisar att en säker anslutning går till den riktiga webbplatsen.
settings-certificates-third-party-label = Lita på rotcertifikaten som är installerade på den här enheten
settings-certificates-third-party-description = Säkerhetsprogram och arbetsplatser installerar egna certifikat för att kontrollera säkra anslutningar.
settings-proxy-label = Proxy
settings-proxy-description = En proxy står mellan { -brand-short-name } och internet, till exempel en som din arbetsplats driver.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Installation av uppdateringar
settings-help-label = Hjälp
settings-help-docs = Dokumentation för { -brand-short-name }
settings-help-privacy = Integritetspolicy
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval på Reddit
settings-help-bluesky = { -brand-short-name } på Bluesky
settings-import-export-label = Importera och exportera
settings-import-export-description = Ta med dina flikar, Favoriter och din historik från en annan webbläsare, eller ta med dem till en annan webbläsare.

## General: Battery and performance

settings-battery-label = Batteri och prestanda
settings-battery-keywords = batteri batterisparläge ström energi laddare prestanda hårdvaruacceleration battery saver power performance
settings-battery-saver-label = Slå på Batterisparläge
settings-battery-saver-description = Batterisparläge får batteriet att räcka längre. Medan Batterisparläge är på ritar { -brand-short-name } färre bildrutor på en snabb skärm, saktar ner flikar i bakgrunden och försätter en Workspace i viloläge 30 minuter efter att du har lämnat den.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = När den här enheten går på batteri
settings-battery-saver-always = Alltid
settings-battery-saver-never = Aldrig
settings-battery-acceleration-label = Använd hårdvaruacceleration
settings-battery-acceleration-description = { -brand-short-name } ritar sidor och video med den här enhetens grafikkrets. Om sidor ser fel ut eller video hackar stänger du av hårdvaruacceleration och startar om { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Batterisparläge är på
settings-battery-notice-body = { -brand-short-name } ritar färre bildrutor på en snabb skärm, saktar ner flikar i bakgrunden och försätter en Workspace i viloläge 30 minuter efter att du har lämnat den.
settings-battery-notice-settings = Inställningar för Batterisparläge
settings-battery-notice-off = Stäng av för tillfället

## Appearance: Workspace panel

settings-panel-label = Workspace-panelen
settings-panel-description = Workspace-panelen är där dina flikar och grupper finns.
settings-panel-keywords = panel sida vänster höger kant pins rader sidofält side left right edge rows
settings-panel-side-label = Sida av fönstret
settings-panel-side-left = Vänster
settings-panel-side-right = Höger
settings-panel-side-failed = Det gick inte att flytta Workspace-panelen.
settings-panel-reveal-label = Visa den dolda Workspace-panelen vid fönstrets kant
settings-panel-reveal-description = Håll pekaren vid fönstrets kant för att ta fram Workspace-panelen igen.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Att hålla pekaren vid kanten är också sättet att nå verktygsfältet med musen medan Workspace-panelen är dold.
settings-panel-pins-rows = Antal rader med pins att visa

## Appearance: Workspace switcher

settings-switcher-label = Workspace-växlaren
settings-switcher-description = Växlaren sitter högst upp i Workspace-panelen och tar dig från en Workspace till en annan.
settings-switcher-keywords = växlare remsa meny namn rulla workspaces arbetsytor switcher strip menu
settings-switcher-show-as = Visa dina Workspaces som
settings-switcher-menu = Meny
settings-switcher-menu-description = En knapp som visar namnet på den Workspace du är i och öppnar listan med dina Workspaces.
settings-switcher-strip = Remsa
settings-switcher-strip-description = En rad med alla dina Workspaces.
settings-switcher-names-label = Workspace-namn i remsan
settings-switcher-names-all = Alla Workspaces
settings-switcher-names-current = Bara aktuell Workspace
settings-switcher-names-none = Inga
settings-switcher-names-none-description = Peka på en Workspaces ikon för att se dess namn.
settings-switcher-name-place-label = Var en Workspaces namn står
settings-switcher-name-place-below = Under ikonen
settings-switcher-name-place-beside = Bredvid ikonen
settings-switcher-wheel-label = Rullning över remsan med mus eller styrplatta
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Förskjuter remsan
settings-switcher-wheel-switch = Byter Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Adressfält och verktygsfält
settings-toolbar-keywords = adress adressfält verktygsfält zero-g svävande helskärm address toolbar floating full screen
settings-toolbar-place-label = Var adressfältet och verktygsfältet sitter
settings-toolbar-place-above = Högst upp i fönstret
settings-toolbar-place-above-description = Adressfältet och verktygsfältets knappar sitter i en rad längs fönstrets överkant.
settings-toolbar-place-panel = I Workspace-panelen
settings-toolbar-place-panel-description = Adressfältet och verktygsfältets knappar sitter högst upp i Workspace-panelen, och sidan fyller fönstrets hela höjd.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Workspace-panelen döljs, och adressfältet och webbplatsreglagen svävar i ett glasfält över sidans överkant.
settings-toolbar-fullscreen-autohide = Dölj verktygsfältet i helskärm

## Appearance: Addresses in the address bar

settings-address-display-label = Adresser i adressfältet
settings-address-display-keywords = adress url domän sökväg fullständig sökord address domain path full search terms
settings-address-display-how-much = Hur mycket av en sidas adress som ska visas
settings-address-display-domain = Webbplatsens namn
settings-address-display-path = Webbplats och sökväg
settings-address-display-full = Fullständig adress
settings-address-display-search-terms = Visa dina sökord i stället för adressen på en sida med sökresultat

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Knappar i adressfältet
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Välj vilka knappar som sitter i adressfältet på alla webbplatser. Du kan också fästa en knapp från menyn Webbplatsinställningar.
settings-address-pins-keywords = fäst verktygsfält knappar javascript snip ta bort markup colorshift ren adress pin toolbar buttons clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Slår på eller stänger av JavaScript för webbplatsen du är på och uppdaterar sedan fliken.
settings-address-pin-remove = Ta bort från den här webbplatsen
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Tar bort en del av en webbplats varje gång du besöker den, som en regel i Mina filter.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Tar bort en del av den öppna sidan tills du uppdaterar.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Lägg till uppgifter, kommentarer och markeringar på sidan och dela dem.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Ändrar hur webbplatsen du är på ser ut för dig.
settings-address-pin-clean-address = Kopiera ren adress
settings-address-pin-clean-address-description = Kopierar sidans adress utan de spårningskoder som webbplatser lägger till i länkar.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = Inställningen Minska genomskinlighet i macOS är på.
settings-transparency-system-windows = Inställningen Genomskinlighetseffekter i Windows är av.
settings-transparency-system-linux = Skrivbordets inställning för hög kontrast är på.
settings-transparency-unsupported-windows = Genomskinlighet kräver Windows 11 version 22H2 eller senare.
settings-transparency-unsupported-linux = Genomskinlighet fungerar inte på ditt Linux-skrivbord.
# settings-theme-transparency-label is off.
settings-transparency-off = Genomskinlighet är avstängd på den här enheten.

## Tabs: Idle tabs

settings-archive-label = Inaktiva flikar
# "Archived Tabs" is a part of the History window.
settings-archive-description = Flikar som du inte har använt på någon enhet lämnar sin Workspace. Du hittar flikarna i Historik, under Arkiverade flikar.
settings-archive-keywords = arkivera inaktiva flikar stäng automatiskt oanvända grupper splits aldrig archive idle tabs auto close unused
settings-archive-tabs = Arkivera inaktiva flikar i Workspaces
# A menu of the four times below follows this label.
settings-archive-tabs-after = En flik är inaktiv efter
settings-archive-tabs-after-12h = 12 timmar
settings-archive-tabs-after-24h = 24 timmar
settings-archive-tabs-after-7d = 7 dagar
settings-archive-tabs-after-30d = 30 dagar
settings-archive-groups-label = Arkivera även flikar i grupper och Splits
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = En flik som du ställer in på Arkivera aldrig stannar i sin Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Behåll arkiverade flikar i
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } dag
       *[other] { $days } dagar
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Arkivera inaktiva Peeks
# A menu of the four times below follows this label.
settings-archive-peeks-after = En Peek är inaktiv efter
settings-archive-peeks-after-hour = 1 timme
settings-archive-peeks-after-six-hours = 6 timmar
settings-archive-peeks-after-day = 1 dag
settings-archive-peeks-after-week = 1 vecka

## Tabs: Satellite Feeds

settings-feeds-label = Satellitflöden
settings-feeds-keywords = satellitflöden satellit flöden rss atom läs dölj inlägg satellite feeds
settings-feeds-hide-read = Dölj RSS-inlägg när du har läst dem

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Byta flik och Workspace
settings-tab-switching-keywords = flik förhandsvisning peka ctrl tab senaste svep workspaces arbetsytor preview hover recent swipe
settings-tab-switching-preview-label = Visa en förhandsvisning när du pekar på en flik
settings-tab-switching-preview-description = Förhandsvisningen visas också när du går till en flik med tangentbordet.
settings-tab-switching-recent-label = { $keys } växlar till nyligen använda flikar
settings-tab-switching-recent-description = Håll kvar den första tangenten och tryck på Tabb igen för att gå längre bakåt. När det här är av går { $keys } till nästa flik i Workspacen.
settings-tab-switching-swipe-label = Svep i sidled över Workspace-panelen för att byta Workspace
settings-tab-switching-swipe-description = Svep åt vänster eller höger med två fingrar eller rulla i sidled med musen, så flyttar varje svep fönstret en Workspace. Om du vill använda musens vanliga hjul håller du ned Skift medan du rullar.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Kommando
settings-keyboard-column-shortcut = Genväg
settings-keyboard-column-actions = Åtgärder
# The buttons beside a shortcut.
settings-keyboard-change = Ändra
settings-keyboard-cancel = Avbryt
settings-keyboard-clear = Rensa
settings-keyboard-reset = Återställ
# In a shortcut's place for a command that has none.
settings-keyboard-none = Ingen
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Av
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Ny genväg för { $command }
settings-keyboard-new-shortcut-placeholder = Tryck på den nya tangenten
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nytt klick för { $command }
settings-keyboard-new-click-placeholder = Håll ned tangenterna och klicka här
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Ingen genvägstangent

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Mittenklick öppnar en ny flik
settings-keyboard-click-menu = { $click } öppnar snabbmenyn
settings-keyboard-click-tab = { $click } öppnar en ny flik
settings-keyboard-click-peek = { $click } öppnar en Peek
settings-keyboard-click-other = { $click } kan inte öppna en Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Flytta { $shortcut } till { $command }?
settings-keyboard-conflict-body = { $shortcut } är genvägen för { $other }, som då blir utan genväg.
settings-keyboard-conflict-ok = Flytta genväg

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Återställ alla genvägar?
settings-keyboard-reset-all-body = Alla genvägar som du har ändrat återgår till standardvalet i { -brand-short-name }.
settings-keyboard-reset-all-ok = Återställ alla
# The button that asks the question.
settings-keyboard-reset-all = Återställ alla genvägar
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Dina tillägg lägger till de här genvägarna.

## Links: Links from other apps

settings-links-apps-label = Länkar från andra appar
settings-links-apps-keywords = peek externa länkar varna uppdatera isolerad arkivera inaktiv external links warn reload isolated archive idle
settings-links-peek-label = Öppna länkar från andra appar i en Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = En Peek öppnas i ett litet fönster över appen och ingår inte i någon Workspace. Om du vill behålla sidan öppnar du den i en Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Länkar från andra appar öppnas som en ny flik i det främsta fönstret.
settings-links-peek-warn-label = Varna innan sidan i en Peek uppdateras
settings-links-peek-warn-description = Sidan i en Peek måste uppdateras för att öppnas i en Workspace med andra inloggningar, till exempel en isolerad Workspace. Sidan förlorar det du har skrivit, och du kan behöva logga in igen.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Länkar på sidor
settings-links-pages-keywords = quick peek pins ny flik bakgrund fokus new tab background focus
settings-links-quick-peek-label = Öppna en länk i en Quick Peek med { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Länken öppnas över den aktuella fliken, med flikens inloggningar. Om du vill ändra klicket går du till Inställningar › Tangentbordsgenvägar.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = När det här reglaget är av fungerar { $click } som det gör utan { -brand-short-name }.
settings-links-pins-quick-peek = Öppna länkar från en pin i en Quick Peek när länken leder till en annan webbplats eller öppnar en ny flik
settings-links-switch-to-new-tabs = Växla till den nya fliken när en länk öppnas i en ny flik

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Länkdockning
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = En regel skickar en webbplats länkar från andra appar till den Workspace du väljer. En matchande länk öppnas i en Peek med Workspacens inloggningar, och knappen i Peek-fönstret flyttar sidan till Workspacen. När Peeks är av eller regeln har Hoppa över Peek påslaget öppnas länken som en ny flik i Workspacen. { -brand-short-name } använder den första regeln som matchar.
settings-links-rules-keywords = regler dirigering docka länkdockning workspace arbetsyta rules routing dock
settings-links-rules-empty-title = Inga regler än
settings-links-rules-empty-body = Lägg till en regel för att docka en webbplats länkar från andra appar i en Workspace.
# The name of the list of rules.
settings-links-rules-list = Regler, i ordning
settings-links-rules-add = Lägg till regel

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Webbplats
settings-links-rule-kind-contains = Adressen innehåller
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Flytta regel { $number }, { $value }
settings-links-rule-edit = Redigera regel { $number }
settings-links-rule-edit-tooltip = Redigera regel
settings-links-rule-delete = Ta bort regel { $number }
settings-links-rule-delete-tooltip = Ta bort regel
settings-links-rule-deleted = Regel { $number }, { $rule }, har tagits bort.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Den här regeln gäller aldrig.
settings-links-rule-never-applies-why = Regel { $number }, { $rule }, matchar alltid först.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Öppnas som en flik
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Isolerad: webbplatser här kan inte se inloggningar från andra Workspaces
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Ingen Workspace
settings-links-rule-no-workspace-peek = Den här regelns Workspace har tagits bort. Välj en annan Workspace, annars öppnas länkar i en Peek.
settings-links-rule-no-workspace-tab = Den här regelns Workspace har tagits bort. Välj en annan Workspace, annars öppnas länkar som en ny flik i det främsta fönstret.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Webbplats eller del av en adress
settings-links-form-add-name = Lägg till en regel
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Matcha efter
settings-links-form-open-in = Öppna i
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Välj en Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (isolerad)
settings-links-rule-skip-peek = Hoppa över Peek
settings-links-form-save = Spara
settings-links-form-hint-site = Skriv en webbplats, som notion.so, eller klistra in en adress.
settings-links-form-hint-contains = Skriv en del av en adress, som github.com/acme.
settings-links-form-invalid-site = Ange en webbplats som notion.so, eller klistra in en adress.
settings-links-form-invalid-contains = Använd minst 3 tecken, utan mellanslag.
settings-links-form-duplicate = Regel { $number } gäller redan { $rule }.
settings-links-form-needs-workspace = Välj en Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = När en annan app öppnar en länk till { $value } eller en underdomän till { $value } öppnar { -brand-short-name } sidan i en Peek som är inloggad som { $workspace }.
settings-links-form-preview-site-tab = När en annan app öppnar en länk till { $value } eller en underdomän till { $value } öppnar { -brand-short-name } sidan som en ny flik i { $workspace }.
settings-links-form-preview-site-skip = När en annan app öppnar en länk till { $value } eller en underdomän till { $value } öppnar { -brand-short-name } sidan som en ny flik i { $workspace }, utan det vanliga Peek-fönstret.
settings-links-form-preview-contains-peek = När en annan app öppnar en länk med ”{ $value }” i adressen öppnar { -brand-short-name } sidan i en Peek som är inloggad som { $workspace }.
settings-links-form-preview-contains-tab = När en annan app öppnar en länk med ”{ $value }” i adressen öppnar { -brand-short-name } sidan som en ny flik i { $workspace }.
settings-links-form-preview-contains-skip = När en annan app öppnar en länk med ”{ $value }” i adressen öppnar { -brand-short-name } sidan som en ny flik i { $workspace }, utan det vanliga Peek-fönstret.
settings-links-form-isolated = { $workspace } är isolerad.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Regel { $number }, { $rule }, matchar alltid först, så den här regeln skulle aldrig gälla. Du kan ändå spara den här regeln och sedan dra den ovanför regel { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Regel { $numbers } skulle aldrig gälla efter det här.
       *[other] Reglerna { $numbers } skulle aldrig gälla efter det här.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } och { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Regel { $number } har lagts till.
settings-links-form-saved = Regel { $number } har sparats.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Sparad.
settings-kagi-link-not-set = Inte inställd.
settings-kagi-link-refused = Det där är ingen Session Link från Kagi. Kopiera länken igen från Kagi.
settings-kagi-signed-in = Inloggad på Kagi.
settings-kagi-sign-in-opened = Logga in på Kagi i fönstret som öppnades.
settings-kagi-sign-in = Logga in på Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Kontrollera igen
settings-kagi-link-lead = Om ditt Kagi-abonnemang saknar Privacy Pass klistrar du in din Session Link för att kunna söka i privata fönster.
settings-kagi-link-label = Session Link från Kagi
settings-kagi-link-save = Spara
settings-kagi-link-clear = Rensa

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Privata fönster: inloggad med Privacy Pass. { $count } sökning kvar.
       *[other] Privata fönster: inloggad med Privacy Pass. { $count } sökningar kvar.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Privata fönster: du har använt månadens sökningar med Privacy Pass. De förnyas den { $date }.
settings-kagi-private-unsupported-link = Ditt Kagi-abonnemang har inte Privacy Pass, så privata fönster använder din Session Link.
settings-kagi-private-unsupported = Ditt Kagi-abonnemang har inte Privacy Pass, så privata fönster är utloggade.
settings-kagi-private-link = Privata fönster använder din Session Link.
settings-kagi-private-waiting = Privata fönster loggar in när Kagi har skickat sökningar med Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Privata fönster loggar in på Kagi med Privacy Pass, och Kagi tillåter ett visst antal varje månad. De förnyas den { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi-sökningarna är slut
settings-kagi-tokens-heading = Månadens privata Kagi-sökningar är slut
settings-kagi-tokens-allowance = Privata fönster loggar in på Kagi med Privacy Pass, och Kagi tillåter ett visst antal varje månad.
settings-kagi-tokens-normal = Vanliga fönster söker fortfarande med Kagi som vanligt.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Blockering av annonser och spårare
settings-blocking-description = { -brand-short-name } blockerar annonser och spårarna som följer dig från webbplats till webbplats. Ändringar gäller nästa gång en sida laddas.
settings-blocking-keywords = annonser annonsblockering reklam spårare filterlistor ublock tillåtna domäner ads adblock trackers filter lists allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Ingen blockering
settings-blocking-level-off-description = Blockeringen av annonser och spårare i { -brand-short-name } är av.
settings-blocking-level-balanced = Balanserad blockering
settings-blocking-level-balanced-description = Blockerar annonser och spårare och får sällan en webbplats att sluta fungera.
settings-blocking-level-strict = Strikt blockering
settings-blocking-level-strict-description = Blockerar mer, till exempel knappar för sociala medier och bedrägliga webbplatser. Vissa webbplatser kan sluta fungera.
settings-blocking-level-custom = Anpassad
settings-blocking-level-custom-description = Du väljer vilka listor över annonser och spårare som { -brand-short-name } blockerar och kan lägga till egna.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Blockeringsnivå
settings-blocking-level-option-off = Av
settings-blocking-level-option-balanced = Balanserad
settings-blocking-level-option-strict = Strikt
settings-blocking-level-option-custom = Anpassad

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Nu Anpassad, med listorna från { $level } som utgångspunkt.
settings-blocking-now-custom-added = Nu Anpassad, med listorna från { $level } som utgångspunkt. { $host } har lagts till.
settings-blocking-list-added = { $host } har lagts till.
settings-blocking-change-failed = Det gick inte att ändra blockeringen.
settings-blocking-switched = Bytte till { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Byt till { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Listorna från { $level } ersätter din anpassade uppsättning.
        [one] Listorna från { $level } ersätter din anpassade uppsättning. Listan som du har lagt till tas bort.
       *[other] Listorna från { $level } ersätter din anpassade uppsättning. De { $added } listorna som du har lagt till tas bort.
    }
settings-blocking-leave-custom-ok = Använd { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Filterlistor
settings-blocking-lists-add = Lägg till lista
settings-blocking-lists-empty-title = Inga listor än
settings-blocking-lists-empty-body = Inget blockeras förrän du lägger till en lista med dess adress.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Tillagd av dig
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Det gick inte att ladda den här listan idag. { -brand-short-name } använder kopian från för { $days } dag sedan.
       *[other] Det gick inte att ladda den här listan idag. { -brand-short-name } använder kopian från för { $days } dagar sedan.
    }
settings-blocking-list-never-loaded = Det gick inte att ladda den här listan. Inget från den här listan blockeras än.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Du lade till den här listan på en annan enhet. { -brand-short-name } laddar ner listan här när du har tillåtit den.
settings-blocking-list-allow = Tillåt på den här enheten
settings-blocking-list-trusted-elsewhere = Du litar på den här listan på en annan enhet. Lita på listan här också för att låta den köra betrodda scriptlets på den här enheten.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Lita på den här listan
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Lita på den här listan: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Ta bort { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } har tagits bort.

## Adding a list by its address

settings-blocking-add-list-label = Listans adress
settings-blocking-add-list-name = Lägg till en filterlista
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Vad listan blockerar
settings-blocking-add-list-empty = Klistra in adressen till en filterlista.
settings-blocking-add-list-not-https = Ange en listadress som börjar med https://.
settings-blocking-add-list-known = { -brand-short-name } känner redan till den här listan. Slå på listan nedan.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } hämtar listan från den här adressen, ger den namn efter dess titel och håller den uppdaterad. Listan hamnar under { $category }.
settings-blocking-add-list-failed = Den adressen är ingen lista som { -brand-short-name } kan lägga till.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Lita på { $name }?
settings-blocking-trust-warning = Listans utgivare skulle då kunna sätta kakor, klicka på knappar och skriva om svar på vilken webbplats som helst.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Mina filter skulle då kunna sätta kakor, klicka på knappar och skriva om svar på vilken webbplats som helst.
settings-blocking-trust-ok-filters = Lita på filter
settings-blocking-trust-ok-list = Lita på lista
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Mina filter ändrades på en annan enhet medan frågan var öppen. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Tillåt och lita på { $name }?
settings-blocking-allow-body = Den här listan är betrodd på en annan enhet. { settings-blocking-trust-warning } Om du tillåter listan utan att lita på den förlorar listan sitt förtroende på alla enheter.
settings-blocking-allow-ok = Tillåt och lita på
settings-blocking-allow-untrusted = Tillåt utan att lita på

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Tillåtna domäner
settings-blocking-allowed-add = Lägg till domän
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } släpper igenom allt från domänerna i den här listan, vilken webbplats du än är på. Om du vill stänga av blockeringen för en enskild webbplats går du till Inställningar › Webbplatser och öppnar webbplatsen.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Blockeringen är av, så tillåtna domäner har ingen effekt just nu. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Inga tillåtna domäner än
settings-blocking-allowed-empty-body = Lägg till en domän när blockeringen förstör något som en webbplats behöver.
settings-blocking-allowed-remove = Ta bort { $domain }
settings-blocking-allowed-removed = { $domain } har tagits bort. Listor kan blockera { $domain } igen.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Nyss tillagd
settings-blocking-allowed-add-label = Domän
settings-blocking-allowed-add-name = Lägg till en tillåten domän
settings-blocking-allowed-add-preview = { -brand-short-name } blockerar aldrig förfrågningar till den här domänen eller någon adress under domänen.
settings-blocking-allowed-add-empty = Skriv en domän eller klistra in en adress.
settings-blocking-allowed-add-invalid = Ange en domän som cdn.example.com.
settings-blocking-allowed-already = { $domain } är redan tillåten.
settings-blocking-allowed-added = { $domain } är nu tillåten.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Mina filter
settings-blocking-my-filters-trusted = Låt Mina filter använda betrodda scriptlets
settings-blocking-my-filters-note = Skriv dina egna regler här, en per rad, i uBlock Origins syntax. { -brand-short-name } använder dina regler tillsammans med listorna.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Blockeringen är av, så Mina filter har ingen effekt just nu. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Dina regler har ändrats på en annan enhet, så lita på Mina filter här igen för att låta dina regler köra betrodda scriptlets.
settings-blocking-my-filters-note-off-changed = Blockeringen är av, så Mina filter har ingen effekt just nu. { settings-blocking-my-filters-note } Dina regler har ändrats på en annan enhet, så lita på Mina filter här igen för att låta dina regler köra betrodda scriptlets.
settings-blocking-my-filters-too-long = De här filtren är för långa för att sparas.
settings-blocking-my-filters-not-text = Filter kan bara innehålla vanlig text.
settings-blocking-my-filters-saved = Sparat.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Mina filter
    .placeholder = En regel per rad, som ||ads.example.com^ eller example.com##.banner
settings-blocking-my-filters-save = Spara

## The section's Advanced switches

settings-blocking-page-rules = Dölj sidelement och använd webbplatskorrigeringar från listorna
settings-blocking-trusted-scriptlets = Använd betrodda scriptlets från uBlock Origins listor och de listor du litar på

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Annonser
settings-blocking-category-trackers = Spårare
settings-blocking-category-annoyances = Störande inslag
settings-blocking-category-malware = Bedrägerier och skadlig programvara
settings-blocking-category-fixes = Webbplatskorrigeringar
settings-blocking-category-other = Övrigt

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingeravtrycksspårning
settings-fingerprinting-description = Fingeravtrycksspårning är hur en webbplats känner igen din enhet utan kakor, utifrån detaljer som skärmstorlek, teckensnitt och grafik. Skyddet i { -brand-short-name } får din enhet att se ut som andras och får sällan en webbplats att sluta fungera.
settings-fingerprinting-keywords = fingeravtryck fingeravtrycksspårning fingerprinting rfp canvas webgl strikt strict
settings-fingerprinting-windows-label = Skydd mot fingeravtrycksspårning
settings-fingerprinting-windows-all = I alla fönster
settings-fingerprinting-windows-private = Bara i privata fönster
settings-fingerprinting-windows-off = Av
settings-fingerprinting-strict-label = Strikt skydd mot fingeravtrycksspårning
settings-fingerprinting-restore = Återställ standardvalen i { -brand-short-name }
settings-fingerprinting-restored = Standardvalen i { -brand-short-name } har återställts.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Vissa inställningar avviker från standardvalen i { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Det här reglaget avviker från standardvalet i { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Slår på alla { $total } strikta inställningar, som skyddar dig mer och kan få fler webbplatser att sluta fungera.
settings-fingerprinting-strict-all = Alla { $total } strikta inställningar är på, och vissa webbplatser kan sluta fungera.
settings-fingerprinting-strict-some = { $on } av { $total } strikta inställningar är på. Slå på reglaget för att använda alla strikta inställningar.
settings-fingerprinting-strict-some-off-one = { $on } av { $total } strikta inställningar är på. { $name } är av. Slå på reglaget för att använda alla strikta inställningar.
settings-fingerprinting-strict-some-off-two = { $on } av { $total } strikta inställningar är på. { $first } och { $second } är av. Slå på reglaget för att använda alla strikta inställningar.
settings-fingerprinting-strict-some-on-one = { $on } av { $total } strikta inställningar är på. Bara { $name } är på. Slå på reglaget för att använda alla strikta inställningar.
settings-fingerprinting-strict-some-on-two = { $on } av { $total } strikta inställningar är på. Bara { $first } och { $second } är på. Slå på reglaget för att använda alla strikta inställningar.

## Privacy and protection: Tracking

settings-tracking-label = Spårning
settings-tracking-keywords = gpc global privacy control do not track dnt spårning spårningsparametrar omdirigering referrer tracking query parameters redirect

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Ta bort spårningsparametrar från adresserna du öppnar
settings-tracking-bounce = Blockera spårning via omdirigering
settings-tracking-referrer-trim = Skicka aldrig en sidas fullständiga adress till nästa webbplats du går till

## Privacy and protection: Data breach warnings

settings-breaches-label = Varningar om dataintrång
settings-breaches-keywords = dataintrång intrång läcka breach pwned leak
settings-breaches-warn-label = Varna för webbplatser som har haft ett dataintrång det senaste året
settings-breaches-warn-description = { -brand-short-name } kontrollerar webbplatser mot Have I Been Pwneds lista över dataintrång, som { -brand-short-name } laddar ner från Mozilla bara medan den här varningen är på.

## History and data: Private windows

settings-private-label = Privata fönster
settings-private-keywords = privat privata aviseringar nedladdningar alltid privat surfning inkognito private notifications downloads browsing mode
settings-private-always-label = Öppna alla nya fönster som privata fönster
settings-private-always-description = Privata fönster har dina Favoriter men inte dina Workspaces och pins. Fönster som redan är öppna ändras inte.
settings-private-notifications-label = Låt webbplatser skicka aviseringar från privata fönster
settings-private-notifications-description = Ditt system visar varje avisering utanför det privata fönstret och behåller aviseringen när fönstret har stängts.
settings-private-delete-downloads = Ta bort filer som har laddats ner i ett privat fönster när fönstret stängs

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet bokmärkesskript javascript favoriter favorites
settings-bookmarklets-run = Kör bookmarklets från Favoriter

## Privacy and protection: Secure DNS

settings-dns-label = Säker DNS
settings-dns-description = Välj hur { -brand-short-name } slår upp adressen till varje webbplats du besöker.
settings-dns-keywords = dns doh trr dns över https dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Interna namn
settings-dns-exceptions-description = De här domänerna använder alltid ditt nätverks DNS, som namn i ett hem- eller jobbnätverk.

# The three ways to look sites up, each with the line under it.
settings-dns-network = Ditt nätverks DNS
settings-dns-network-description = Fungerar med interna namn, VPN och filter i routern. Ditt nätverk kan se vilka webbplatser du slår upp.
settings-dns-fallback = Krypterad, med reserv
settings-dns-fallback-description = Slår upp webbplatser via resolvern nedan, och via ditt nätverks DNS när det misslyckas.
settings-dns-strict = Bara krypterad
settings-dns-strict-description = Slår upp webbplatser bara via resolvern nedan. Om resolvern inte går att nå laddas inga webbplatser.

## History and data: Cookies and site data

settings-cookies-label = Kakor och webbplatsdata
settings-cookies-keywords = kakor cookies webbplatsdata lagring tredje part site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Kakor
settings-cookies-allow-all = Tillåt alla kakor
settings-cookies-partition = Håll varje webbplats kakor inom den webbplatsen
settings-cookies-block-trackers = Blockera kakor från spårare
settings-cookies-block-unvisited = Blockera kakor från webbplatser som du inte har besökt
settings-cookies-block-other-sites = Blockera kakor från andra webbplatser
settings-cookies-block-all = Blockera alla kakor

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Ingen av de här
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Lägg till tillägg
settings-passwords-save = Spara
settings-passwords-adding = Lägger till lösenordshanterarens tillägg…
settings-passwords-install-failed = Det gick inte att installera tillägget. { -brand-short-name } försöker igen nästa gång webbläsaren startar.
settings-passwords-saved = Sparat.
settings-passwords-failed = Det gick inte att byta lösenordshanterare.
settings-passwords-heading = Lösenordshanterare
settings-passwords-lead = { -brand-short-name } sparar inga lösenord. Välj din lösenordshanterare, så lägger { -brand-short-name } till lösenordshanterarens tillägg.

## Passwords: Security keys

settings-security-keys-heading = Säkerhetsnycklar
settings-security-keys-lead = Ställ in PIN-koden för en fysisk säkerhetsnyckel, se och ta bort lösenordsnycklarna som den innehåller och lägg till fingeravtryck.
settings-security-keys-open = Hantera säkerhetsnycklar

## About: Release candidates

settings-release-candidates-label = Release candidates
settings-release-candidates-keywords = release candidate beta uppdateringar förhandsversion updates
settings-release-candidates-receive-label = Ta emot uppdateringar till release candidates
settings-release-candidates-receive-description = Prova varje version innan den släpps. Vanliga versioner kommer fortfarande i båda fallen.

## About: Advanced

settings-log-level-label = Nivå för diagnostiklogg
settings-log-level-keywords = logg konsol felsökning diagnostik log console debug diagnostics
settings-log-level-choose = Välj hur mycket { -brand-short-name } skriver till webbläsarkonsolen
settings-log-level-off = Av
settings-log-level-error = Fel
settings-log-level-warn = Varningar
settings-log-level-info = Info
settings-log-level-debug = Felsökning
settings-log-level-all = Allt
settings-about-config-label = Avancerade inställningar
settings-about-config-description = Ett felaktigt värde i about:config kan förstöra { -brand-short-name }.
settings-about-config-keywords = about:config inställningar preferenser preferences
settings-about-config-open = Öppna about:config
settings-troubleshooting-label = Felsökningsinformation
settings-troubleshooting-description = Se detaljer om { -brand-short-name } och den här enheten som du kan dela när du rapporterar ett problem.
settings-troubleshooting-keywords = about:support felsökning support diagnostik troubleshooting diagnostics
settings-troubleshooting-open = Öppna about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Sida
settings-console-page-tooltip = Meddelanden från sidans egna skript
settings-console-extensions = Tillägg
settings-console-extensions-tooltip = Meddelanden från tillägg
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Meddelanden från { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Visa meddelanden från ett enda tillägg
settings-console-all-extensions = Alla tillägg
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Tillägg { $id }
