# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Welkom bij { -brand-short-name }
first-run-back = Terug
first-run-later = Instellen overslaan
first-run-quit = { -brand-short-name } afsluiten
first-run-continue = Doorgaan
first-run-start-browsing = Beginnen met surfen
first-run-try-again = Opnieuw proberen
first-run-cancel = Annuleren
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Voortgang van het instellen
# "Continue" is the label of first-run-continue.
first-run-step-failed = Er is iets misgegaan. Klik op Doorgaan om het opnieuw te proberen.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Taal
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Downloadvoortgang
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } kon { $language } niet downloaden.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Welkom bij { -brand-short-name }
first-run-intro-welcome-body = Hier ziet u in het kort hoe { -brand-short-name } werkt.
first-run-intro-workspaces-heading = Uw tabbladen staan in Workspaces
first-run-intro-workspaces-body = Een Workspace bevat de tabbladen en groepen voor waar u mee bezig bent. Gebruik de wisselaar boven uw tabbladen om tussen Workspaces te wisselen. Toon tabbladen naast elkaar met Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Druk op { $keys } om de Launcher te openen
first-run-intro-launcher-body = Typ om op het web te zoeken, naar een open tabblad in een willekeurige Workspace te gaan of een opdracht uit te voeren. Gebruik de @-snelkoppelingen om op bepaalde websites te zoeken.
first-run-intro-data-heading = Uw gegevens blijven van u
first-run-intro-data-body = { -brand-short-name } blokkeert de manieren waarop bedrijven u volgen. Uw tabbladen worden gesynchroniseerd via opslag die u zelf beheert, en { -brand-short-name } verzamelt geen persoonlijke gegevens. Een AI-assistent op dit apparaat kan { -brand-short-name } alleen gebruiken als u dat wilt, en anders kan AI volledig uit blijven.
first-run-intro-next = Volgende
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Aan de slag
first-run-intro-skip = Overslaan

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nieuw tabblad
first-run-scene-work-name = Werk
first-run-scene-work-tab-roadmap = Planning Q3
first-run-scene-work-tab-inbox = Postvak IN
# Two tabs shown side by side.
first-run-scene-work-split-review = Ontwerpreview
first-run-scene-work-split-spec = Conceptspecificatie
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lancering
first-run-scene-work-group-tab-press = Persmap
first-run-scene-work-group-tab-status = Statuspagina
first-run-scene-home-name = Thuis
first-run-scene-home-tab-groceries = Boodschappen
first-run-scene-home-tab-bill = Energierekening
first-run-scene-home-tab-recipes = Doordeweekse recepten
first-run-scene-home-group-name = Tuin
first-run-scene-home-group-tab-seeds = Zaden bestellen
first-run-scene-home-group-tab-tomato = Tomaten verzorgen
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Reis naar Lissabon
first-run-scene-trip-tab-flights = Vluchten
first-run-scene-trip-tab-apartment = Appartement in Alfama
first-run-scene-trip-tab-tram = Tijden tram 28
first-run-scene-trip-group-name = Eten
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lissabon
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = liss
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lissabon: appartement in Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tram 28 · Trams in Lissabon
first-run-scene-launcher-suggestion-weather = lissabon weer in mei
first-run-scene-launcher-suggestion-train = lissabon naar porto trein
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Gebruikt u { -brand-short-name } voor het eerst?
first-run-question-new = Ik ben nieuw bij { -brand-short-name }
first-run-question-new-detail = Stel { -brand-short-name } in op dit apparaat.
first-run-question-join = Ik gebruik { -brand-short-name } op een ander apparaat
first-run-question-join-detail = Haal uw Workspaces naar dit apparaat.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Kies de map waarmee uw andere apparaat synchroniseert
first-run-join-folder-body = { -brand-short-name } zoekt uw Workspaces in die map.
first-run-choose-folder = Map kiezen…
first-run-connect-smb = Verbinden met SMB-server…
first-run-connect-webdav = Verbinden met WebDAV-server…
first-run-connect-cloud = Verbinden met { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Synchronisatie via { $where } instellen…
first-run-connecting = Verbinden met { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Verbonden met { $where }
first-run-folder-chosen = Map gekozen
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Wijzigen
first-run-choose-another = Andere map kiezen
first-run-send-report = Rapport verzenden…
first-run-start-new-instead = Toch nieuw beginnen
first-run-start-syncing-here = Hier beginnen met synchroniseren
first-run-folder-empty = Er synchroniseren geen andere apparaten met deze map.
first-run-folder-empty-icloud = Er synchroniseren geen andere apparaten met deze map. Als u iCloud Drive net op dit apparaat hebt ingesteld, worden uw bestanden mogelijk nog gedownload.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Verbinden met een WebDAV-server
first-run-nextcloud-heading = Verbinden met Nextcloud
first-run-smb-heading = Verbinden met een SMB-server
first-run-smb-host = Serveradres
# The name of a shared folder on the server.
first-run-smb-share = Share
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Gedeeld
first-run-smb-user = Gebruikersnaam
first-run-smb-password = Wachtwoord
first-run-smb-connect = Verbinden
first-run-smb-choose = Kies een map op { $host }
first-run-smb-not-kept = { -brand-short-name } kon het wachtwoord niet opslaan, dus { -brand-short-name } heeft de map niet gebruikt.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Kies een map in { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Terug
first-run-cloud-new-folder = Nieuwe map…
first-run-cloud-folder-name = Mapnaam
first-run-cloud-create = Maken
first-run-cloud-use = Deze map gebruiken
first-run-cloud-loading = Laden…
first-run-cloud-creating = ‘{ $name }’ maken…
first-run-cloud-setting-up = Uw { $name } instellen…
first-run-cloud-empty = Geen mappen
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Nog geen mappen. { -brand-short-name } kan alleen de mappen zien die { -brand-short-name } zelf in uw Google Drive maakt.
first-run-cloud-sign-in-failed = { -brand-short-name } kon zich niet aanmelden bij { $name }.
first-run-cloud-not-kept = { -brand-short-name } kon de aanmelding bij { $name } niet opslaan, dus { -brand-short-name } heeft de map niet gebruikt.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Typ de code van uw andere apparaat
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Ga op uw andere apparaat naar Instellingen › Synchronisatie en apparaten › Uw apparaten en kies Apparaat toevoegen… om een code te tonen.
first-run-code-label = Code
first-run-code-wrong = Die code werkte niet. Controleer de code op uw andere apparaat en typ de code opnieuw.
first-run-waiting-for-service = Wachten tot { $service } vanaf uw andere apparaat synchroniseert…
first-run-waiting = Wachten op uw andere apparaat…
first-run-waiting-note-service = Dit kan een paar minuten duren. Uw andere apparaat moet ook in { $folder } opslaan.
first-run-waiting-note = Uw andere apparaat moet ook in { $folder } opslaan.
first-run-use-backup = Herstellen uit een reservekopie
first-run-join-backup-heading = Typ uw reservesleutel
first-run-join-backup-body = { -brand-short-name } heeft u deze sleutel getoond toen u de synchronisatie instelde. Zoek de sleutel in uw wachtwoordbeheerder of in het bestand of de afdruk die u hebt bewaard.
first-run-backup-label = Reservesleutel
first-run-adopting = Uw tabbladen en instellingen openen…
first-run-joined = Uw tabbladen en instellingen staan hier.

## What is wrong with the folder, when joining fails

first-run-problem-gone = De map is er niet meer. Als de map op een netwerkschijf of USB-schijf staat, sluit de schijf dan opnieuw aan.
first-run-problem-denied = { -brand-short-name } heeft geen toestemming om bestanden in de map te wijzigen.
first-run-problem-offline = { -brand-short-name } kan de map niet lezen. Als de map op een netwerkschijf staat, controleer dan of u met het netwerk bent verbonden.
first-run-problem-too-large = { -brand-short-name } kan een bestand in de map niet openen, omdat het bestand te groot is.
first-run-problem-bug = { -brand-short-name } kan uw tabbladen en instellingen niet openen. Dit is een probleem in { -brand-short-name }. Verzend een rapport, zodat het probleem kan worden opgelost.

## Importing from another browser

first-run-import-heading = Neem uw gegevens mee uit een andere browser
first-run-import-body = Uw open tabbladen komen in Workspaces terecht. Elk profiel of elke Space wordt een Workspace in { -brand-short-name }. Uw bladwijzers gaan naar het Favorietenmenu van { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Uw Arc-kaart komt ook mee, samen met uw jaren bij Arc. U kunt de kaart bekijken wanneer het instellen is voltooid.

## The first Workspace

first-run-workspace-heading = Geef uw eerste Workspace een naam
first-run-workspace-body = Een Workspace bevat de tabbladen en groepen voor waar u mee bezig bent.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Standaard-Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Kies een zoekmachine
first-run-search-join-body = Uw andere apparaat gebruikt { $engine }, dus { -brand-short-name } heeft hier standaard { $engine } gekozen.
first-run-search-detail-ddg = Volgt u niet. Advertenties passen alleen bij wat u zoekt.
first-run-search-detail-startpage = De resultaten van Google, zonder dat Google u volgt.
first-run-search-detail-brave = De eigen resultaten van Brave. Bouwt geen profiel van u op.
first-run-search-detail-kagi = Betaald, zonder advertenties. U kunt websites hoger of lager rangschikken.
first-run-search-detail-google = De meeste resultaten. Volgt u om advertenties te tonen.
first-run-search-detail-bing = De zoekmachine van Microsoft. Volgt u om advertenties te tonen.
first-run-search-detail-ecosia = Gebruikt de winst om bomen te planten.
first-run-search-detail-qwant = Gevestigd in Europa. Bewaart uw zoekgeschiedenis niet.
first-run-search-detail-perplexity = AI-antwoorden, met koppelingen naar bronnen.
first-run-search-detail-wikipedia = Zoekt alleen op Wikipedia.
first-run-search-kagi = Voor Kagi is een account nodig.
first-run-search-kagi-sign-in = Aanmelden bij Kagi
first-run-search-kagi-open = Er is een nieuw venster geopend. Meld u daar aan bij Kagi.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Opnieuw openen
first-run-search-kagi-signed-in = Aangemeld bij Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Meld u aan of registreer u bij Kagi. Dit venster sluit vanzelf wanneer u klaar bent.

## How much to block

first-run-privacy-heading = Hoeveel moet { -brand-short-name } blokkeren?
first-run-privacy-off = Geen blokkering
first-run-privacy-off-detail = Websites laden elke advertentie en tracker waar ze om vragen.
first-run-privacy-balanced = Gebalanceerde blokkering
first-run-privacy-balanced-detail = Blokkeert advertenties en trackers. De meeste websites werken zoals gewoonlijk.
first-run-privacy-strict = Strenge blokkering
first-run-privacy-strict-detail = Blokkeert ook cookiepop-ups, socialemediaknoppen en trackers in koppelingen. Sommige websites werken mogelijk niet goed.
first-run-privacy-always-on = Wat u ook kiest, { -brand-short-name } blijft u waarschuwen voor oplichtings- en malwarewebsites.

## The password manager

first-run-password-manager-heading = Welke wachtwoordbeheerder gebruikt u?
first-run-password-manager-body = { -brand-short-name } bewaart uw wachtwoorden niet. Kies uw wachtwoordbeheerder, en { -brand-short-name } installeert de bijbehorende extensie.
# The last choice, after the password managers' names.
first-run-password-manager-none = Geen van deze
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Er zijn geen wachtwoordextensies geïnstalleerd. U kunt er later een kiezen in Instellingen › Wachtwoorden › Wachtwoordbeheerder.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Nog een paar dingen
first-run-more-body = U kunt deze keuzes later wijzigen in Instellingen.
first-run-more-on = Aan
first-run-more-off = Uit
first-run-more-panel-side-title = Workspace-paneel
first-run-more-panel-side-text = Kies aan welke kant van het venster het Workspace-paneel komt.
first-run-more-panel-side-left = Links
first-run-more-panel-side-right = Rechts
first-run-more-toolbar-title = Adresbalk
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Kies waar de adresbalk komt. Zero-G laat de adresbalk boven de pagina zweven en verbergt het Workspace-paneel.
# The address bar goes above the page.
first-run-more-toolbar-above = Boven
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Paneel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI-assistenten
first-run-more-agents-text = Laat AI-assistenten op dit apparaat { -brand-short-name } gebruiken. U keurt elke assistent nog steeds eerst goed.
# A checkbox under the AI assistants setting.
first-run-more-tools = Websites tools laten aanbieden aan AI-assistenten
first-run-more-tools-detail = Een website kan agents tools aanbieden, zoals zoeken in een winkel of producten vergelijken. U keurt elke website eerst goed.
first-run-more-default-browser-title = Standaardbrowser
first-run-more-default-browser-text = Maak { -brand-short-name } uw standaardwebbrowser.
first-run-more-default-browser-yes = Ja
first-run-more-default-browser-no = Nee
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Synchroniseer uw Workspaces rechtstreeks met uw andere apparaten, zodat wijzigingen binnen een paar seconden aankomen op hetzelfde netwerk of een privénetwerk zoals Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Welkom, { $title }.
first-run-welcome-card = Welkom bij { -brand-short-name }! Dit is uw { -brand-short-name }-kaart, een leuk aandenken aan uw komst naar { -brand-short-name }. We hopen dat u plezier hebt van uw { -brand-short-name }-kaart. Geef ons alstublieft feedback als u die hebt.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Welkom bij { -brand-short-name }! Dit is uw { -brand-short-name }-kaart, een leuk aandenken aan uw komst naar { -brand-short-name }. Omdat u eerder Arc gebruikte, hebben we de gegevens van uw Arc-kaart overgenomen. We hopen dat u plezier hebt van uw { -brand-short-name }-kaart. Geef ons alstublieft feedback als u die hebt.
first-run-welcome-sync-new = Uw tabbladen worden voorlopig alleen op dit apparaat bewaard.
first-run-welcome-sync-join = Uw Workspaces worden met uw andere apparaat gesynchroniseerd via de map die u hebt gekozen.
first-run-welcome-sync-here = Uw Workspaces worden gesynchroniseerd via de map die u hebt gekozen.
first-run-welcome-set-up-sync = Synchronisatie instellen
first-run-welcome-importing = { -brand-short-name } haalt uw gegevens op uit { $browser }.
first-run-welcome-imported = { -brand-short-name } heeft uw gegevens opgehaald uit { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Kies de map die uw apparaten delen

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name }-kaart
first-run-card-saved = Opgeslagen in uw downloadmap als { $file }.
first-run-card-save-failed = Kan de afbeelding niet opslaan.
# The dialog's title.
first-run-card-dialog-title = Uw { -brand-short-name }-kaart
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Bij Arc sinds
first-run-card-fact-sval = Bij { -brand-short-name } sinds
first-run-card-fact-next = Volgende ster
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Open tabbladen
first-run-card-stat-favorites = Favorieten
first-run-card-stat-pins = Pins
first-run-card-stat-devices = Apparaten die hebben gesynchroniseerd
first-run-card-stat-rules = Regels in Mijn filters
first-run-card-stat-blocked = Trackers en advertenties geblokkeerd op dit apparaat
# The button that saves the card's picture.
first-run-card-save = Afbeelding opslaan
first-run-card-done = Gereed

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } heeft de gebruikersnaam en het wachtwoord die u hebt ingevoerd niet geaccepteerd.
first-run-remote-cloud-sign-in = { $name } heeft de aanmelding van { -brand-short-name } niet geaccepteerd.
first-run-remote-smb-denied-folder = { $host } heeft de gebruikersnaam en het wachtwoord geaccepteerd, maar het account heeft geen toegang tot de map die u hebt gekozen.
first-run-remote-smb-denied-share = { $host } heeft de gebruikersnaam en het wachtwoord geaccepteerd, maar het account heeft geen toegang tot de share die u hebt ingevoerd.
first-run-remote-cloud-denied = Uw { $name } staat niet toe dat { -brand-short-name } de map opent die u hebt gekozen.
first-run-remote-smb-gone-folder = { -brand-short-name } kan de map die u hebt gekozen niet vinden op { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } kan de share die u hebt ingevoerd niet vinden op { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } kan de map die u hebt gekozen niet vinden in uw { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } kan geen opslag vinden in uw { $name }. Open { $name } in een browsertabblad om uw opslag in te stellen en probeer het opnieuw.
first-run-remote-cloud-refused = { -brand-short-name } kon uw { $name } niet openen, omdat { $name } een fout terugstuurde: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } kon uw { $name } niet openen, omdat { -brand-short-name } niet kon lezen wat { $name } terugstuurde.
first-run-remote-cloud-setting-up = { $name } is uw opslag nog aan het instellen. Probeer het over een paar minuten opnieuw.
first-run-remote-smb-unreachable = { -brand-short-name } kan { $host } niet bereiken. Controleer het serveradres en zorg dat dit apparaat op hetzelfde netwerk zit als de server.
first-run-remote-cloud-unreachable = { -brand-short-name } kan { $name } niet bereiken. Controleer uw internetverbinding.
first-run-remote-webdav-sign-in = { $host } heeft de gebruikersnaam en het wachtwoord die u hebt ingevoerd niet geaccepteerd.
first-run-remote-webdav-denied = { $name } staat niet toe dat { -brand-short-name } de map opent.
first-run-remote-webdav-gone = { -brand-short-name } kan geen WebDAV-map vinden op { $host }. Controleer het serveradres.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } kan de map ‘{ $folder }’ niet vinden op { $name }.
first-run-remote-webdav-not-webdav = { $host } biedt geen WebDAV aan op het adres dat u hebt ingevoerd. Controleer het serveradres.
first-run-remote-webdav-certificate = Dit apparaat vertrouwt het certificaat niet dat { $host } gebruikt.
first-run-remote-webdav-refused = { -brand-short-name } kon de map niet openen, omdat { $name } een fout terugstuurde: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } kan { $host } niet bereiken via HTTPS. Controleer het serveradres en uw netwerkverbinding.
first-run-remote-nextcloud-gone = { -brand-short-name } kan uw bestanden niet vinden op { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } kon de map op Nextcloud niet openen.
first-run-remote-nextcloud-missing = { -brand-short-name } kan geen Nextcloud vinden op { $host }. Controleer het serveradres.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } kon zich niet aanmelden bij Nextcloud.
first-run-remote-make-refused = { -brand-short-name } kon de map niet maken, omdat { $name } een fout terugstuurde: { $code }.
first-run-remote-make-not-made = { $name } kon geen map met die naam maken. Probeer een andere naam.
first-run-remote-make-denied = { $name } staat niet toe dat { -brand-short-name } de map maakt.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Als macOS vraagt of { -brand-short-name } ‘{ $label }’ mag gebruiken, kies dan Sta altijd toe.
