# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Open tabbladen
launcher-section-favorites =
    .label = Pins en Favorieten
launcher-section-history =
    .label = Geschiedenis
launcher-section-suggestions =
    .label = Zoeksuggesties

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Recente tabbladen

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Vaak bezochte websites

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Recente zoekopdrachten

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Rekenmachine
launcher-section-convert =
    .label = Omrekenen
launcher-section-date =
    .label = Datum
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Zoeken
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Recente berekeningen

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, in { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name }-opdrachten

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Naar { $name }
launcher-command-go-to-workspace-synonyms = workspace, werkruimte, wisselen, switch
launcher-command-go-to-workspace-description = De tabbladen van de Workspace in dit venster tonen
launcher-command-next-workspace = Volgende Workspace
launcher-command-next-workspace-synonyms = workspace wisselen, werkruimte, vooruit, space
launcher-command-next-workspace-description = De volgende Workspace uit uw lijst in dit venster tonen
launcher-command-previous-workspace = Vorige Workspace
launcher-command-previous-workspace-synonyms = workspace wisselen, werkruimte, terug, space
launcher-command-previous-workspace-description = De vorige Workspace uit uw lijst in dit venster tonen
launcher-command-new-workspace = Nieuwe Workspace
launcher-command-new-workspace-synonyms = workspace toevoegen, workspace maken, werkruimte, space
launcher-command-new-workspace-description = Een lege Workspace beginnen voor een nieuwe set tabbladen
launcher-command-rename-workspace = Workspace hernoemen
launcher-command-rename-workspace-synonyms = workspace bewerken, naam, kleur, emoji, werkruimte
launcher-command-rename-workspace-description = De naam, de kleur en de emoji van deze Workspace wijzigen
launcher-command-move-tab = Dit tabblad verplaatsen naar…
launcher-command-move-tab-synonyms = tabblad sturen, tab, workspace, werkruimte
launcher-command-move-tab-description = Het tabblad waarop u zich bevindt naar een andere Workspace sturen
launcher-command-rename-tab = Dit tabblad hernoemen
launcher-command-rename-tab-synonyms = naam, titel, label, tab
launcher-command-rename-tab-description = Het tabblad een eigen naam geven
launcher-command-remove-tab-name = Naam van dit tabblad verwijderen
launcher-command-remove-tab-name-synonyms = naam wissen, naam terugzetten, hernoemen ongedaan maken, paginatitel, titel gebruiken
launcher-command-remove-tab-name-description = Weer de titel van de pagina op het tabblad tonen
launcher-command-pin = Dit tabblad vastmaken
launcher-command-pin-synonyms = pin, pinnen, bewaren, vastzetten
launcher-command-pin-description = Van het tabblad een pin boven uw tabbladen maken in elke Workspace
launcher-command-pin-here = Dit tabblad vastmaken aan deze Workspace
launcher-command-pin-here-synonyms = pin, pinnen, bewaren, vastzetten, alleen hier, deze workspace
launcher-command-pin-here-description = Van het tabblad een pin boven uw tabbladen maken in alleen deze Workspace
launcher-command-unpin = Deze pin verplaatsen naar Favorieten
launcher-command-unpin-synonyms = losmaken, pin verwijderen, favoriet, unpin
launcher-command-unpin-description = De pin weghalen en de pagina in Favorieten bewaren
launcher-command-add-favorite = Toevoegen aan Favorieten
launcher-command-add-favorite-synonyms = bladwijzer, bookmark, ster, favoriet, pagina opslaan
launcher-command-add-favorite-description = De pagina in uw Favorieten opslaan
launcher-command-manage-favorites = Favorieten beheren
launcher-command-manage-favorites-synonyms = bladwijzers, bookmarks, ordenen, favorieten bewerken, bibliotheek
launcher-command-manage-favorites-description = Veel Favorieten tegelijk verplaatsen, hernoemen en verwijderen
launcher-command-copy-address = Adres kopiëren
launcher-command-copy-address-synonyms = url, link, koppeling, koppeling kopiëren
launcher-command-copy-address-description = Het adres van de pagina op het klembord zetten
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Adres gekopieerd
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Adressen gekopieerd
launcher-command-copy-clean-address = Opgeschoond adres kopiëren
launcher-command-copy-clean-address-synonyms = url, link, koppeling, koppeling kopiëren, schone link, opschonen, tracking, utm
launcher-command-copy-clean-address-description = Het adres van de pagina zonder trackingparameters kopiëren
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Opgeschoond adres gekopieerd
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Opgeschoonde adressen gekopieerd
launcher-command-copy-markdown-link = Markdown-koppeling kopiëren
launcher-command-copy-markdown-link-synonyms = md, link, koppeling, koppeling kopiëren, titel
launcher-command-copy-markdown-link-description = De titel en het adres van de pagina als Markdown-koppeling kopiëren
launcher-command-unload-tab = Dit tabblad in slaapstand zetten
launcher-command-unload-tab-synonyms = slapen, geheugen, vrijmaken, onderbreken, unload, suspend
launcher-command-unload-tab-description = Het geheugen van het tabblad vrijgeven tot u naar het tabblad teruggaat
launcher-command-keep-tab-loaded = Dit tabblad wakker houden
launcher-command-keep-tab-loaded-synonyms = geladen houden, nooit slapen, geheugen, achtergrond
launcher-command-keep-tab-loaded-description = Voorkomen dat { -brand-short-name } het tabblad in slaapstand zet
launcher-command-let-tab-unload = Dit tabblad laten slapen
launcher-command-let-tab-unload-synonyms = wakker houden, geladen houden, slapen, slaapstand, geheugen
launcher-command-let-tab-unload-description = { -brand-short-name } het tabblad in slaapstand laten zetten om geheugen te besparen
launcher-command-duplicate = Tabblad dupliceren
launcher-command-duplicate-synonyms = tabblad kopiëren, klonen, tab
launcher-command-duplicate-description = Een tweede exemplaar van de pagina in een nieuw tabblad openen
launcher-command-archive = Dit tabblad archiveren
launcher-command-archive-synonyms = opbergen, inactief, later, archief
launcher-command-archive-description = Het tabblad verplaatsen naar Geschiedenis › Gearchiveerde tabbladen
launcher-command-reopen-tab = Gesloten tabblad opnieuw openen
launcher-command-reopen-tab-synonyms = sluiten ongedaan maken, tabblad herstellen, gesloten tabblad, tab
launcher-command-reopen-tab-description = Het tabblad terughalen dat u het laatst hebt gesloten
launcher-command-mute = Tabblad dempen
launcher-command-mute-synonyms = geluid, audio, stil, mute
launcher-command-mute-description = Het geluid van het tabblad uitschakelen
launcher-command-unmute = Tabblad dempen opheffen
launcher-command-unmute-synonyms = geluid, audio, unmute
launcher-command-unmute-description = Het geluid van het tabblad weer inschakelen
launcher-command-reader-view = Lezerweergave
launcher-command-reader-view-synonyms = lezen, artikel, leesmodus, reader
launcher-command-reader-view-description = Het artikel tonen zonder de rest van de website eromheen
launcher-command-split-with = Splitsen met…
launcher-command-split-with-synonyms = split, naast elkaar, deelvenster, gesplitste weergave, split view
launcher-command-split-with-description = Het tabblad naast een ander tabblad tonen in een Split
launcher-command-close-split = Split sluiten
launcher-command-close-split-synonyms = scheiden, split opheffen, split beëindigen
launcher-command-close-split-description = De Split in losse tabbladen scheiden
launcher-command-swap-panes = Deelvensters omwisselen
launcher-command-swap-panes-synonyms = omkeren, omdraaien, split
launcher-command-swap-panes-description = De twee tabbladen van de Split van kant laten wisselen
launcher-command-toggle-panel = Workspace-paneel tonen of verbergen
launcher-command-toggle-panel-synonyms = zijbalk, paneel, workspace-paneel, tabbladen, sidebar
launcher-command-toggle-panel-description = De lijst met uw tabbladen aan de zijkant van het venster tonen of verbergen
launcher-command-enter-full-screen = Volledig scherm openen
launcher-command-enter-full-screen-synonyms = fullscreen, schermvullend, presentatie
launcher-command-enter-full-screen-description = Het hele scherm met het venster vullen
launcher-command-exit-full-screen = Volledig scherm verlaten
launcher-command-exit-full-screen-synonyms = fullscreen, schermvullend, verlaten, herstellen
launcher-command-exit-full-screen-description = Het venster weer verkleinen zodat het niet het hele scherm vult
launcher-command-create-markup = Markup starten
launcher-command-create-markup-synonyms = markup, annoteren, aantekeningen, markeren, notitie, notities, opmerking, taak, to-do, todo, feedback
launcher-command-create-markup-description = Tekst markeren en taken en opmerkingen aan deze pagina vastmaken
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Koppeling gekopieerd met Markup-notities
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Deze pagina heeft te veel notities of antwoorden om te delen
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } kan maximaal { $notes } notities en { $replies } antwoorden van één pagina delen.
launcher-command-exit-markup = Markup afsluiten
launcher-command-exit-markup-synonyms = markup, annoteren, aantekeningen, gereed, verlaten
launcher-command-exit-markup-description = Stoppen met Markup op deze pagina
launcher-command-enter-zero-g = Zero-G inschakelen
launcher-command-enter-zero-g-synonyms = zero g, zerog, zwevende adresbalk, immersief, zonder afleiding, focus, glas
launcher-command-enter-zero-g-description = Het Workspace-paneel verbergen en de adresbalk boven de pagina laten zweven
launcher-command-exit-zero-g = Zero-G uitschakelen
launcher-command-exit-zero-g-synonyms = zero g, zerog, zwevende adresbalk, verlaten, herstellen, werkbalk
launcher-command-exit-zero-g-description = De werkbalk en het Workspace-paneel terugzetten zoals u ze vóór Zero-G had
launcher-command-site-privacy = Privacy en beveiliging
launcher-command-site-privacy-synonyms = website, site, trackers, toestemmingen, schild, bescherming
launcher-command-site-privacy-description = Zien wat { -brand-short-name } op de website blokkeert en de bescherming voor de website wijzigen
launcher-command-site-settings = Website-instellingen
launcher-command-site-settings-synonyms = toestemmingen, camera, microfoon, locatie, notificaties, media, automatisch afspelen, autoplay, javascript
launcher-command-site-settings-description = Kiezen wat de website mag gebruiken, zoals de camera en uw locatie
launcher-command-style-site = Colorshift voor deze website
launcher-command-style-site-synonyms = colorshift, stijl, boost, kleuren, donkere modus, dark mode, lettertype, thema, uiterlijk
launcher-command-style-site-description = De kleuren en lettertypen van de website wijzigen
launcher-command-clear-site-data = Websitegegevens wissen
launcher-command-clear-site-data-synonyms = cookies, afmelden, website vergeten
launcher-command-clear-site-data-description = De cookies en opgeslagen gegevens van de website verwijderen
launcher-command-block-javascript = JavaScript blokkeren
launcher-command-block-javascript-description = Voorkomen dat scripts op de website worden uitgevoerd
launcher-command-allow-javascript = JavaScript toestaan
launcher-command-allow-javascript-description = Scripts weer op de website laten uitvoeren
launcher-command-javascript-synonyms = js, scripts, javascript
launcher-command-give-back = Workspace teruggeven
launcher-command-give-back-synonyms = agent, besturing teruggeven
launcher-command-give-back-description = De Workspace teruggeven aan de agent van wie u de besturing hebt overgenomen
launcher-command-agent-settings = Instellingen voor agenttoegang
launcher-command-agent-settings-synonyms = agents, mcp, koppelen, ai
launcher-command-agent-settings-description = Agenttoegang inschakelen, AI-apps verbinden en kiezen wat elke gekoppelde agent mag doen
launcher-command-settings-general = Algemene instellingen
launcher-command-settings-general-description = { -brand-short-name } als uw standaardbrowser instellen, en de startpagina, talen en prestaties wijzigen
launcher-command-settings-appearance = Instellingen voor uiterlijk
launcher-command-settings-appearance-description = Het thema, de vensterindeling, de adresbalk, zoom, lettertypen en contrast wijzigen
launcher-command-settings-tabs = Instellingen voor tabbladen
launcher-command-settings-tabs-description = Wijzigen wanneer inactieve tabbladen worden gearchiveerd en hoe u tussen tabbladen wisselt
launcher-command-settings-links = Instellingen voor koppelingen
launcher-command-settings-links-description = Kiezen waar koppelingen uit andere apps en in pagina’s worden geopend
launcher-command-settings-search = Instellingen voor zoeken en Launcher
launcher-command-settings-search-description = Uw zoekmachine kiezen en wat de Launcher voorstelt
launcher-command-settings-downloads = Instellingen voor downloads
launcher-command-settings-downloads-description = Kiezen waar bestanden worden opgeslagen en waarmee elk soort bestand wordt geopend
launcher-command-settings-privacy = Instellingen voor privacy en bescherming
launcher-command-settings-privacy-description = Het blokkeren van advertenties en trackers, de bescherming tegen fingerprinting en beveiligde verbindingen wijzigen
launcher-command-settings-history = Instellingen voor geschiedenis en gegevens
launcher-command-settings-history-description = Kiezen wat { -brand-short-name } onthoudt, en cookies en websitegegevens wissen
launcher-command-settings-passwords = Instellingen voor wachtwoorden
launcher-command-settings-passwords-description = Uw wachtwoordbeheerder kiezen en beveiligingssleutels beheren
launcher-command-settings-sites = Instellingen voor websites
launcher-command-settings-sites-description = Zien en wijzigen wat elke website mag gebruiken
launcher-command-settings-sync = Instellingen voor synchronisatie en apparaten
launcher-command-settings-sync-description = Uw Workspaces synchroniseren en uw apparaten bekijken
launcher-command-settings-keyboard = Instellingen voor sneltoetsen
launcher-command-settings-keyboard-description = De sneltoetsen van { -brand-short-name } bekijken en wijzigen
launcher-command-settings-synonyms = voorkeuren, opties, instellingen, preferences
launcher-command-downloads = Downloads
launcher-command-downloads-synonyms = bestanden, gedownload
launcher-command-downloads-description = De bestanden bekijken die u hebt gedownload
launcher-command-extensions = Extensies
launcher-command-extensions-synonyms = add-ons, addons, plug-ins, plugins
launcher-command-extensions-description = Uw extensies toevoegen, verwijderen en instellen
launcher-command-new-peek = Nieuw Peek-venster
launcher-command-new-peek-synonyms = Peek, wegwerp, tijdelijk
launcher-command-new-peek-description = Een lege Peek openen voor een pagina die u niet in een Workspace bewaart
launcher-command-private-window = Nieuw privévenster
launcher-command-private-window-synonyms = incognito, privénavigatie, privé
launcher-command-private-window-description = Surfen zonder dat geschiedenis of cookies bewaard blijven nadat u het venster sluit
launcher-command-print = Afdrukken
launcher-command-print-synonyms = printer, printen
launcher-command-print-description = De pagina naar een printer sturen
launcher-command-save-pdf = Opslaan als PDF
launcher-command-save-pdf-synonyms = pdf, exporteren
launcher-command-save-pdf-description = Het afdrukvoorbeeld openen, ingesteld om de pagina als PDF op te slaan
launcher-command-screenshot = Schermafbeelding maken
launcher-command-screenshot-synonyms = vastleggen, screenshot, schermafdruk
launcher-command-screenshot-description = De hele pagina of een deel ervan als afbeelding vastleggen
launcher-command-translate = Tekst vertalen
launcher-command-translate-synonyms = taal, vertaling
launcher-command-translate-description = Een tabblad openen dat tekst vertaalt die u typt of plakt
launcher-command-clear-history = Geschiedenis wissen
launcher-command-clear-history-synonyms = geschiedenis verwijderen, vergeten, buffer, cache, cookies
launcher-command-clear-history-description = Kiezen welke geschiedenis, cookies en buffer worden verwijderd
launcher-command-restart = { -brand-short-name } herstarten
launcher-command-restart-synonyms = opnieuw starten, opnieuw opstarten, reboot
launcher-command-restart-description = { -brand-short-name } sluiten en opnieuw openen met uw tabbladen
launcher-command-inspect = Pagina inspecteren
launcher-command-inspect-synonyms = devtools, ontwikkelaarshulpmiddelen, inspector
launcher-command-inspect-description = De ontwikkelaarshulpmiddelen op de pagina openen
launcher-command-view-source = Paginabron bekijken
launcher-command-view-source-synonyms = bron, broncode, html
launcher-command-view-source-description = De HTML van de pagina tonen
launcher-command-color-picker = Kleurkiezer
launcher-command-color-picker-synonyms = kleur, pipet
launcher-command-color-picker-description = Een kleur kiezen van een willekeurige plek op de pagina
launcher-command-history = Geschiedenis
launcher-command-history-synonyms = bezocht, eerdere pagina’s, archief
launcher-command-history-description = Zoeken in de pagina’s die u hebt bezocht

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Kies een Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Kies een tabblad
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Tabbladen
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Huidige
launcher-choice-new-workspace = Nieuwe Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Nieuwe Workspace ‘{ $name }’…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Terug
    .title = Terug

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Openen
launcher-hint-search = Zoeken
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Openen in nieuw tabblad
launcher-hint-search-new-tab = Zoeken in nieuw tabblad
launcher-hint-switch-tab = Naar tabblad wisselen
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Wisselen naar { $workspace }
launcher-hint-pin = Naar pin
launcher-hint-favorite = Naar favoriet
launcher-hint-run = Uitvoeren
launcher-hint-choose = Kiezen
launcher-hint-move-here = Hierheen verplaatsen
launcher-hint-split = Splitsen
launcher-hint-create = Maken
# On the answer card, which Enter copies.
launcher-hint-copy = Kopiëren
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Gebruiken

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Kiezen
launcher-foot-open = Openen
launcher-foot-new-tab = Nieuw tabblad
launcher-foot-new-peek = Nieuwe Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Workspace openen in nieuw venster
launcher-foot-split = Splitsen
launcher-foot-split-with-tab = Splitsen met dit tabblad
launcher-foot-remove = Verwijderen
launcher-foot-runs-anywhere = Voert deze opdracht overal vandaan uit
launcher-foot-no-shortcut = Geen sneltoets
launcher-foot-opens-list = Opent een lijst
launcher-foot-back = Terug
launcher-foot-close = Sluiten
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Andere vormen
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Recente berekeningen

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Kopiëren
    .aria-label = Antwoord kopiëren
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Gekopieerd
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Maak de som af om het antwoord bij te werken

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binair
launcher-answer-form-fraction = Breuk
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Afgerond
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Wet.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Weken
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Werkdagen

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Lengte
launcher-answer-kind-mass = Gewicht
launcher-answer-kind-speed = Snelheid
launcher-answer-kind-angle = Hoek
launcher-answer-kind-force = Kracht
launcher-answer-kind-temperature = Temperatuur
launcher-answer-kind-timezone = Tijdzone
launcher-answer-kind-data = Gegevensgrootte

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] dag
       *[other] dagen
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } week
       *[other] { $weeks } weken
    }, { $days ->
        [one] { $days } dag
       *[other] { $days } dagen
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, in de Workspace van { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Zoek, ga naar een tabblad of voer een opdracht uit

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = De Launcher openen
launcher-keys-new-tab = Openen in een nieuw tabblad
launcher-keys-new-peek = Openen in een Peek
launcher-keys-split = Openen naast dit tabblad in een Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tip: druk op <kbd>{ $key }</kbd> om te zoeken, van tabblad te wisselen of een opdracht uit te voeren.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Kies wat de Launcher toont terwijl u typt, en hoeveel rijen van elk. Sleep een rij om de volgorde te wijzigen.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Rijen met { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } verzendt wat u typt naar uw standaardzoekmachine.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Dingen die { -brand-short-name } kan doen, zoals Nieuwe Workspace of Opgeschoond adres kopiëren.
# The switch under Search suggestions.
launcher-settings-private = Zoeksuggesties ook in privévensters tonen
