# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Välkommen till { -brand-short-name }
first-run-back = Tillbaka
first-run-later = Hoppa över konfigurationen
first-run-quit = Avsluta { -brand-short-name }
first-run-continue = Fortsätt
first-run-start-browsing = Börja surfa
first-run-try-again = Försök igen
first-run-cancel = Avbryt
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Konfigurationens förlopp
# "Continue" is the label of first-run-continue.
first-run-step-failed = Något gick fel. Klicka på Fortsätt för att försöka igen.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Språk
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Nedladdningsförlopp
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } kunde inte ladda ner { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Välkommen till { -brand-short-name }
first-run-intro-welcome-body = Här är en snabb titt på hur { -brand-short-name } fungerar.
first-run-intro-workspaces-heading = Dina flikar bor i Workspaces
first-run-intro-workspaces-body = En Workspace innehåller flikarna och grupperna för det du håller på med. Använd växlaren ovanför dina flikar för att byta mellan Workspaces. Visa flikar sida vid sida med Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Tryck på { $keys } för att öppna Launchern
first-run-intro-launcher-body = Skriv för att söka på webben, hoppa till en öppen flik i vilken Workspace som helst eller köra ett kommando. Använd @-genvägarna för att söka på särskilda webbplatser.
first-run-intro-data-heading = Dina data förblir dina
first-run-intro-data-body = { -brand-short-name } blockerar sätten som företag spårar dig på. Dina flikar synkroniseras via lagring som du kontrollerar, och { -brand-short-name } samlar inte in några personuppgifter. En AI-assistent på den här enheten kan använda { -brand-short-name } bara om du vill det, annars kan AI vara helt avstängt.
first-run-intro-next = Nästa
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Kom igång
first-run-intro-skip = Hoppa över

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Ny flik
first-run-scene-work-name = Jobb
first-run-scene-work-tab-roadmap = Plan för Q3
first-run-scene-work-tab-inbox = Inkorg
# Two tabs shown side by side.
first-run-scene-work-split-review = Designgranskning
first-run-scene-work-split-spec = Utkast till spec
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lansering
first-run-scene-work-group-tab-press = Pressmaterial
first-run-scene-work-group-tab-status = Statussida
first-run-scene-home-name = Hemma
first-run-scene-home-tab-groceries = Matinköp
first-run-scene-home-tab-bill = Elräkning
first-run-scene-home-tab-recipes = Vardagsrecept
first-run-scene-home-group-name = Trädgård
first-run-scene-home-group-tab-seeds = Fröbeställning
first-run-scene-home-group-tab-tomato = Tomatskötsel
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Resa till Lissabon
first-run-scene-trip-tab-flights = Flyg
first-run-scene-trip-tab-apartment = Lägenhet i Alfama
first-run-scene-trip-tab-tram = Tider för spårvagn 28
first-run-scene-trip-group-name = Mat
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
first-run-scene-launcher-tab-title = Lägenhet i Alfama, Lissabon
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Spårvagn 28 · Lissabons spårvagnar
first-run-scene-launcher-suggestion-weather = lissabon väder i maj
first-run-scene-launcher-suggestion-train = lissabon till porto tåg
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Är det första gången du använder { -brand-short-name }?
first-run-question-new = Jag är ny på { -brand-short-name }
first-run-question-new-detail = Konfigurera { -brand-short-name } på den här enheten.
first-run-question-join = Jag använder { -brand-short-name } på en annan enhet
first-run-question-join-detail = Ta med dina Workspaces till den här enheten.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Välj mappen som din andra enhet synkroniserar till
first-run-join-folder-body = { -brand-short-name } letar efter dina Workspaces i den mappen.
first-run-choose-folder = Välj mapp…
first-run-connect-smb = Anslut till SMB-server…
first-run-connect-webdav = Anslut till WebDAV-server…
first-run-connect-cloud = Anslut till { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Konfigurerar synkronisering via { $where }…
first-run-connecting = Ansluter till { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Ansluten till { $where }
first-run-folder-chosen = Mapp vald
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Ändra
first-run-choose-another = Välj en annan mapp
first-run-send-report = Skicka rapport…
first-run-start-new-instead = Börja från början i stället
first-run-start-syncing-here = Börja synkronisera här
first-run-folder-empty = Inga andra enheter synkroniserar till den här mappen.
first-run-folder-empty-icloud = Inga andra enheter synkroniserar till den här mappen. Om du nyss har konfigurerat iCloud Drive på den här enheten kan dina filer fortfarande hålla på att laddas ner.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Anslut till en WebDAV-server
first-run-nextcloud-heading = Anslut till Nextcloud
first-run-smb-heading = Anslut till en SMB-server
first-run-smb-host = Serveradress
# The name of a shared folder on the server.
first-run-smb-share = Delad mapp
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Delat
first-run-smb-user = Användarnamn
first-run-smb-password = Lösenord
first-run-smb-connect = Anslut
first-run-smb-choose = Välj en mapp på { $host }
first-run-smb-not-kept = { -brand-short-name } kunde inte spara lösenordet, så { -brand-short-name } använde inte mappen.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Välj en mapp i { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Tillbaka
first-run-cloud-new-folder = Ny mapp…
first-run-cloud-folder-name = Mappnamn
first-run-cloud-create = Skapa
first-run-cloud-use = Använd den här mappen
first-run-cloud-loading = Laddar…
first-run-cloud-creating = Skapar ”{ $name }”…
first-run-cloud-setting-up = Konfigurerar { $name }…
first-run-cloud-empty = Inga mappar
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Inga mappar än. { -brand-short-name } kan bara se de mappar som { -brand-short-name } själv skapar i din Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } kunde inte logga in på { $name }.
first-run-cloud-not-kept = { -brand-short-name } kunde inte spara inloggningen till { $name }, så { -brand-short-name } använde inte mappen.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Skriv koden från din andra enhet
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = På din andra enhet går du till Inställningar › Synkronisering och enheter › Dina enheter och väljer Lägg till en enhet… för att visa en kod.
first-run-code-label = Kod
first-run-code-wrong = Den koden fungerade inte. Kontrollera koden på din andra enhet och skriv den igen.
first-run-waiting-for-service = Väntar på att { $service } ska synkronisera från din andra enhet…
first-run-waiting = Väntar på din andra enhet…
first-run-waiting-note-service = Det här kan ta några minuter. Din andra enhet måste också spara till { $folder }.
first-run-waiting-note = Din andra enhet måste också spara till { $folder }.
first-run-use-backup = Återställ från en säkerhetskopia
first-run-join-backup-heading = Skriv din reservnyckel
first-run-join-backup-body = { -brand-short-name } visade den här nyckeln när du konfigurerade synkroniseringen. Leta efter nyckeln i din lösenordshanterare eller i filen eller utskriften som du sparade.
first-run-backup-label = Reservnyckel
first-run-adopting = Öppnar dina flikar och inställningar…
first-run-joined = Dina flikar och inställningar är här.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Mappen finns inte längre. Om mappen ligger på en nätverksenhet eller ett USB-minne ansluter du enheten igen.
first-run-problem-denied = { -brand-short-name } har inte behörighet att ändra filer i mappen.
first-run-problem-offline = { -brand-short-name } kan inte läsa mappen. Om mappen ligger på en nätverksenhet kontrollerar du att du är ansluten till nätverket.
first-run-problem-too-large = { -brand-short-name } kan inte öppna en fil i mappen eftersom filen är för stor.
first-run-problem-bug = { -brand-short-name } kan inte öppna dina flikar och inställningar. Det här är ett fel i { -brand-short-name }. Skicka en rapport så att felet kan åtgärdas.

## Importing from another browser

first-run-import-heading = Ta med din information från en annan webbläsare
first-run-import-body = Dina öppna flikar hamnar i Workspaces. Varje profil eller Space blir en Workspace i { -brand-short-name }. Dina bokmärken hamnar i menyn Favoriter i { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Ditt Arc-kort följer också med, tillsammans med dina år i Arc. Du kan se kortet när konfigurationen är klar.

## The first Workspace

first-run-workspace-heading = Ge din första Workspace ett namn
first-run-workspace-body = En Workspace innehåller flikarna och grupperna för det du håller på med.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Standard-Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Välj en sökmotor
first-run-search-join-body = Din andra enhet använder { $engine }, så { -brand-short-name } valde { $engine } som standard här.
first-run-search-detail-ddg = Spårar dig inte. Annonserna utgår bara från det du söker efter.
first-run-search-detail-startpage = Googles resultat, utan att Google spårar dig.
first-run-search-detail-brave = Braves egna resultat. Bygger ingen profil av dig.
first-run-search-detail-kagi = Betaltjänst utan annonser. Du kan ranka webbplatser högre eller lägre.
first-run-search-detail-google = Flest resultat. Spårar dig för att visa annonser.
first-run-search-detail-bing = Microsofts sökmotor. Spårar dig för att visa annonser.
first-run-search-detail-ecosia = Använder sin vinst till att plantera träd.
first-run-search-detail-qwant = Baserad i Europa. Sparar inte din sökhistorik.
first-run-search-detail-perplexity = AI-svar med länkar till källor.
first-run-search-detail-wikipedia = Söker bara på Wikipedia.
first-run-search-kagi = Kagi kräver ett konto.
first-run-search-kagi-sign-in = Logga in på Kagi
first-run-search-kagi-open = Ett nytt fönster har öppnats. Logga in på Kagi där.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Öppna igen
first-run-search-kagi-signed-in = Inloggad på Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Logga in eller registrera dig på Kagi. Det här fönstret stängs av sig självt när du är klar.

## How much to block

first-run-privacy-heading = Hur mycket ska { -brand-short-name } blockera?
first-run-privacy-off = Ingen blockering
first-run-privacy-off-detail = Webbplatser laddar alla annonser och spårare som de begär.
first-run-privacy-balanced = Balanserad blockering
first-run-privacy-balanced-detail = Blockerar annonser och spårare. De flesta webbplatser fungerar som vanligt.
first-run-privacy-strict = Strikt blockering
first-run-privacy-strict-detail = Blockerar även kakrutor, knappar för sociala medier och spårare i länkar. Vissa webbplatser kan sluta fungera.
first-run-privacy-always-on = Vad du än väljer varnar { -brand-short-name } dig fortfarande för bedrägliga webbplatser och webbplatser med skadlig programvara.

## The password manager

first-run-password-manager-heading = Vilken lösenordshanterare använder du?
first-run-password-manager-body = { -brand-short-name } sparar inte dina lösenord. Välj din lösenordshanterare, så installerar { -brand-short-name } tillägget för den.
# The last choice, after the password managers' names.
first-run-password-manager-none = Ingen av de här
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Inget lösenordstillägg installeras. Du kan välja ett senare i Inställningar › Lösenord › Lösenordshanterare.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Några saker till
first-run-more-body = Du kan ändra de här valen senare i Inställningar.
first-run-more-on = På
first-run-more-off = Av
first-run-more-panel-side-title = Workspace-panelen
first-run-more-panel-side-text = Välj vilken sida av fönstret Workspace-panelen ska ligga på.
first-run-more-panel-side-left = Vänster
first-run-more-panel-side-right = Höger
first-run-more-toolbar-title = Adressfält
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Välj var adressfältet ska ligga. Med Zero-G svävar adressfältet över sidan och Workspace-panelen döljs.
# The address bar goes above the page.
first-run-more-toolbar-above = Överst
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panelen
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI-assistenter
first-run-more-agents-text = Låt AI-assistenter på den här enheten använda { -brand-short-name }. Du godkänner fortfarande varje assistent först.
# A checkbox under the AI assistants setting.
first-run-more-tools = Låt webbplatser erbjuda verktyg till AI-assistenter
first-run-more-tools-detail = En webbplats kan erbjuda agenter verktyg, som att söka i en butik eller jämföra produkter. Du godkänner varje webbplats först.
first-run-more-default-browser-title = Standardwebbläsare
first-run-more-default-browser-text = Gör { -brand-short-name } till din standardwebbläsare.
first-run-more-default-browser-yes = Ja
first-run-more-default-browser-no = Nej
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Synkronisera dina Workspaces direkt med dina andra enheter, så att ändringar kommer fram inom några sekunder på samma nätverk eller i ett privat nätverk som Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Välkommen, { $title }.
first-run-welcome-card = Välkommen till { -brand-short-name }! Det här är ditt { -brand-short-name }-kort, ett roligt minne av att du började använda { -brand-short-name }. Vi hoppas att du gillar ditt { -brand-short-name }-kort. Hör gärna av dig om du har feedback.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Välkommen till { -brand-short-name }! Det här är ditt { -brand-short-name }-kort, ett roligt minne av att du började använda { -brand-short-name }. Eftersom du tidigare använde Arc har vi tagit med uppgifterna från ditt Arc-kort. Vi hoppas att du gillar ditt { -brand-short-name }-kort. Hör gärna av dig om du har feedback.
first-run-welcome-sync-new = Dina flikar sparas bara på den här enheten än så länge.
first-run-welcome-sync-join = Dina Workspaces synkroniseras med din andra enhet via mappen du valde.
first-run-welcome-sync-here = Dina Workspaces synkroniseras via mappen du valde.
first-run-welcome-set-up-sync = Konfigurera synkronisering
first-run-welcome-importing = { -brand-short-name } hämtar din information från { $browser }.
first-run-welcome-imported = { -brand-short-name } har hämtat din information från { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Välj mappen som dina enheter delar

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name }-kort
first-run-card-saved = Sparad i din nedladdningsmapp som { $file }.
first-run-card-save-failed = Det gick inte att spara bilden.
# The dialog's title.
first-run-card-dialog-title = Ditt { -brand-short-name }-kort
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = På Arc sedan
first-run-card-fact-sval = På { -brand-short-name } sedan
first-run-card-fact-next = Nästa stjärna
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Öppna flikar
first-run-card-stat-favorites = Favoriter
first-run-card-stat-pins = Pins
first-run-card-stat-devices = Enheter som har synkroniserat
first-run-card-stat-rules = Regler i Mina filter
first-run-card-stat-blocked = Spårare och annonser blockerade på den här enheten
# The button that saves the card's picture.
first-run-card-save = Spara bild
first-run-card-done = Klar

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } godtog inte användarnamnet och lösenordet du angav.
first-run-remote-cloud-sign-in = { $name } godtog inte inloggningen från { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } godtog användarnamnet och lösenordet, men kontot har inte åtkomst till mappen du valde.
first-run-remote-smb-denied-share = { $host } godtog användarnamnet och lösenordet, men kontot har inte åtkomst till den delade mappen du angav.
first-run-remote-cloud-denied = { $name } låter inte { -brand-short-name } öppna mappen du valde.
first-run-remote-smb-gone-folder = { -brand-short-name } hittar inte mappen du valde på { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } hittar inte den delade mappen du angav på { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } hittar inte mappen du valde i { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } hittar ingen lagring i { $name }. Öppna { $name } i en webbläsarflik för att konfigurera din lagring och försök sedan igen.
first-run-remote-cloud-refused = { -brand-short-name } kunde inte öppna { $name } eftersom { $name } svarade med ett fel: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } kunde inte öppna { $name } eftersom { -brand-short-name } inte kunde läsa svaret från { $name }.
first-run-remote-cloud-setting-up = { $name } håller fortfarande på att konfigurera din lagring. Försök igen om några minuter.
first-run-remote-smb-unreachable = { -brand-short-name } kan inte nå { $host }. Kontrollera serveradressen och se till att den här enheten är på samma nätverk som servern.
first-run-remote-cloud-unreachable = { -brand-short-name } kan inte nå { $name }. Kontrollera din internetanslutning.
first-run-remote-webdav-sign-in = { $host } godtog inte användarnamnet och lösenordet du angav.
first-run-remote-webdav-denied = { $name } låter inte { -brand-short-name } öppna mappen.
first-run-remote-webdav-gone = { -brand-short-name } hittar ingen WebDAV-mapp på { $host }. Kontrollera serveradressen.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } hittar inte mappen ”{ $folder }” på { $name }.
first-run-remote-webdav-not-webdav = { $host } erbjuder inte WebDAV på adressen du angav. Kontrollera serveradressen.
first-run-remote-webdav-certificate = Den här enheten litar inte på certifikatet som { $host } använder.
first-run-remote-webdav-refused = { -brand-short-name } kunde inte öppna mappen eftersom { $name } svarade med ett fel: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } kan inte nå { $host } över HTTPS. Kontrollera serveradressen och din nätverksanslutning.
first-run-remote-nextcloud-gone = { -brand-short-name } hittar inte dina filer på { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } kunde inte öppna mappen på Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } hittar ingen Nextcloud på { $host }. Kontrollera serveradressen.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } kunde inte logga in på Nextcloud.
first-run-remote-make-refused = { -brand-short-name } kunde inte skapa mappen eftersom { $name } svarade med ett fel: { $code }.
first-run-remote-make-not-made = { $name } kunde inte skapa en mapp med det namnet. Prova ett annat namn.
first-run-remote-make-denied = { $name } låter inte { -brand-short-name } skapa mappen.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Om macOS frågar om { -brand-short-name } får använda ”{ $label }” väljer du Tillåt alltid.
