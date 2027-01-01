# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Willkommen bei { -brand-short-name }
first-run-back = Zurück
first-run-later = Einrichtung überspringen
first-run-quit = { -brand-short-name } beenden
first-run-continue = Weiter
first-run-start-browsing = Jetzt surfen
first-run-try-again = Erneut versuchen
first-run-cancel = Abbrechen
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Fortschritt der Einrichtung
# "Continue" is the label of first-run-continue.
first-run-step-failed = Es trat ein Problem auf. Klicken Sie auf „Weiter“, um es erneut zu versuchen.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Sprache
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Download-Fortschritt
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } konnte { $language } nicht herunterladen.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Willkommen bei { -brand-short-name }
first-run-intro-welcome-body = Hier sehen Sie kurz, wie { -brand-short-name } funktioniert.
first-run-intro-workspaces-heading = Ihre Tabs liegen in Workspaces
first-run-intro-workspaces-body = Ein Workspace enthält die Tabs und Gruppen für das, woran Sie gerade arbeiten. Mit dem Umschalter über Ihren Tabs wechseln Sie zwischen Workspaces. Mit Splits zeigen Sie Tabs nebeneinander an.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Mit { $keys } öffnen Sie den Launcher
first-run-intro-launcher-body = Tippen Sie, um das Web zu durchsuchen, zu einem offenen Tab in einem beliebigen Workspace zu springen oder einen Befehl auszuführen. Mit den @-Kürzeln durchsuchen Sie bestimmte Websites.
first-run-intro-data-heading = Ihre Daten gehören Ihnen
first-run-intro-data-body = { -brand-short-name } blockiert die Wege, auf denen Unternehmen Sie verfolgen. Ihre Tabs werden über Speicher synchronisiert, den Sie kontrollieren, und { -brand-short-name } sammelt keine persönlichen Daten. Ein KI-Assistent auf diesem Gerät kann { -brand-short-name } nur verwenden, wenn Sie das möchten. Andernfalls kann KI ganz deaktiviert bleiben.
first-run-intro-next = Weiter
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Los geht’s
first-run-intro-skip = Überspringen

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Neuer Tab
first-run-scene-work-name = Arbeit
first-run-scene-work-tab-roadmap = Roadmap Q3
first-run-scene-work-tab-inbox = Posteingang
# Two tabs shown side by side.
first-run-scene-work-split-review = Design-Review
first-run-scene-work-split-spec = Konzeptentwurf
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Produktstart
first-run-scene-work-group-tab-press = Pressemappe
first-run-scene-work-group-tab-status = Statusseite
first-run-scene-home-name = Zuhause
first-run-scene-home-tab-groceries = Einkaufsliste
first-run-scene-home-tab-bill = Stromrechnung
first-run-scene-home-tab-recipes = Schnelle Rezepte
first-run-scene-home-group-name = Garten
first-run-scene-home-group-tab-seeds = Saatgut bestellen
first-run-scene-home-group-tab-tomato = Tomatenpflege
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Reise nach Lissabon
first-run-scene-trip-tab-flights = Flüge
first-run-scene-trip-tab-apartment = Wohnung in Alfama
first-run-scene-trip-tab-tram = Fahrplan Tram 28
first-run-scene-trip-group-name = Essen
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
first-run-scene-launcher-tab-title = Lissabon: Wohnung in Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tram 28 · Straßenbahnen in Lissabon
first-run-scene-launcher-suggestion-weather = lissabon wetter im mai
first-run-scene-launcher-suggestion-train = lissabon nach porto zug
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Verwenden Sie { -brand-short-name } zum ersten Mal?
first-run-question-new = Ich bin neu bei { -brand-short-name }
first-run-question-new-detail = { -brand-short-name } auf diesem Gerät einrichten.
first-run-question-join = Ich verwende { -brand-short-name } auf einem anderen Gerät
first-run-question-join-detail = Ihre Workspaces auf dieses Gerät holen.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or an SMB server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Wählen Sie den Ordner, in den Ihr anderes Gerät synchronisiert
first-run-join-folder-body = { -brand-short-name } sucht in diesem Ordner nach Ihren Workspaces.
first-run-choose-folder = Ordner wählen…
first-run-connect-smb = Mit SMB-Server verbinden…
first-run-connect-webdav = Mit WebDAV-Server verbinden…
first-run-connect-cloud = Mit { $name } verbinden…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Synchronisation über { $where } wird eingerichtet…
first-run-connecting = Verbindung mit { $where } wird hergestellt…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Verbunden mit { $where }
first-run-folder-chosen = Ordner gewählt
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Ändern
first-run-choose-another = Anderen Ordner wählen
first-run-send-report = Bericht senden…
first-run-start-new-instead = Stattdessen neu beginnen
first-run-start-syncing-here = Synchronisation hier beginnen
first-run-folder-empty = Keine anderen Geräte synchronisieren in diesen Ordner.
first-run-folder-empty-icloud = Keine anderen Geräte synchronisieren in diesen Ordner. Wenn Sie iCloud Drive auf diesem Gerät gerade erst eingerichtet haben, werden Ihre Dateien möglicherweise noch heruntergeladen.
first-run-webdav-heading = Mit einem WebDAV-Server verbinden
first-run-nextcloud-heading = Mit Nextcloud verbinden

## Connecting to an SMB server

first-run-smb-heading = Mit einem SMB-Server verbinden
first-run-smb-host = Serveradresse
# The name of a shared folder on the server.
first-run-smb-share = Freigabe
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Gemeinsam
first-run-smb-user = Benutzername
first-run-smb-password = Passwort
first-run-smb-connect = Verbinden
first-run-smb-choose = Ordner auf { $host } wählen
first-run-smb-not-kept = { -brand-short-name } konnte das Passwort nicht speichern und hat den Ordner deshalb nicht verwendet.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = { $name }-Ordner wählen
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Zurück
first-run-cloud-new-folder = Neuer Ordner…
first-run-cloud-folder-name = Ordnername
first-run-cloud-create = Erstellen
first-run-cloud-use = Diesen Ordner verwenden
first-run-cloud-loading = Wird geladen…
first-run-cloud-creating = „{ $name }“ wird erstellt…
first-run-cloud-setting-up = { $name } wird eingerichtet…
first-run-cloud-empty = Keine Ordner
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Noch keine Ordner. { -brand-short-name } sieht nur die Ordner, die es selbst in Ihrem Google Drive anlegt.
first-run-cloud-sign-in-failed = { -brand-short-name } konnte sich nicht bei { $name } anmelden.
first-run-cloud-not-kept = { -brand-short-name } konnte die Anmeldung bei { $name } nicht speichern und hat den Ordner deshalb nicht verwendet.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Geben Sie den Code von Ihrem anderen Gerät ein
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Gehen Sie auf Ihrem anderen Gerät zu Einstellungen › Synchronisation und Geräte › Ihre Geräte und wählen Sie „Gerät hinzufügen…“, um einen Code anzuzeigen.
first-run-code-label = Code
first-run-code-wrong = Dieser Code hat nicht funktioniert. Prüfen Sie den Code auf Ihrem anderen Gerät und geben Sie den Code erneut ein.
first-run-waiting-for-service = Warten, bis { $service } von Ihrem anderen Gerät synchronisiert hat…
first-run-waiting = Warten auf Ihr anderes Gerät…
first-run-waiting-note-service = Das kann einige Minuten dauern. Ihr anderes Gerät muss ebenfalls in { $folder } speichern.
first-run-waiting-note = Ihr anderes Gerät muss ebenfalls in { $folder } speichern.
first-run-use-backup = Aus Sicherung wiederherstellen
first-run-join-backup-heading = Geben Sie Ihren Backup-Schlüssel ein
first-run-join-backup-body = { -brand-short-name } hat Ihnen diesen Schlüssel beim Einrichten der Synchronisation gezeigt. Suchen Sie den Schlüssel in Ihrem Passwort-Manager oder in der Datei oder dem Ausdruck, den Sie aufbewahrt haben.
first-run-backup-label = Backup-Schlüssel
first-run-adopting = Ihre Tabs und Einstellungen werden geöffnet…
first-run-joined = Ihre Tabs und Einstellungen sind da.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Der Ordner ist nicht mehr vorhanden. Wenn der Ordner auf einem Netzlaufwerk oder USB-Laufwerk liegt, verbinden Sie das Laufwerk wieder.
first-run-problem-denied = { -brand-short-name } hat keine Berechtigung, Dateien im Ordner zu ändern.
first-run-problem-offline = { -brand-short-name } kann den Ordner nicht lesen. Wenn der Ordner auf einem Netzlaufwerk liegt, prüfen Sie, ob Sie mit dem Netzwerk verbunden sind.
first-run-problem-too-large = { -brand-short-name } kann eine Datei im Ordner nicht öffnen, weil die Datei zu groß ist.
first-run-problem-bug = { -brand-short-name } kann Ihre Tabs und Einstellungen nicht öffnen. Das ist ein Fehler in { -brand-short-name }. Senden Sie einen Bericht, damit der Fehler behoben werden kann.

## Importing from another browser

first-run-import-heading = Daten aus einem anderen Browser mitbringen
first-run-import-body = Ihre offenen Tabs kommen in Workspaces an. Aus jedem Profil oder Space wird ein { -brand-short-name }-Workspace. Ihre Lesezeichen kommen in das Favoriten-Menü von { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Ihre Arc-Karte kommt auch mit, samt Ihren Jahren bei Arc. Sie sehen die Karte, wenn die Einrichtung abgeschlossen ist.

## The first Workspace

first-run-workspace-heading = Benennen Sie Ihren ersten Workspace
first-run-workspace-body = Ein Workspace enthält die Tabs und Gruppen für das, woran Sie gerade arbeiten.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Standard-Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Suchmaschine wählen
first-run-search-join-body = Ihr anderes Gerät verwendet { $engine }, daher hat { -brand-short-name } { $engine } auch hier voreingestellt.
first-run-search-detail-ddg = Verfolgt Sie nicht. Werbung richtet sich nur nach Ihrer Suche.
first-run-search-detail-startpage = Die Ergebnisse von Google, ohne dass Google Sie verfolgt.
first-run-search-detail-brave = Eigene Ergebnisse von Brave. Erstellt kein Profil von Ihnen.
first-run-search-detail-kagi = Kostenpflichtig, ohne Werbung. Sie können Websites höher oder niedriger einstufen.
first-run-search-detail-google = Die meisten Ergebnisse. Verfolgt Sie, um Werbung zu zeigen.
first-run-search-detail-bing = Die Suche von Microsoft. Verfolgt Sie, um Werbung zu zeigen.
first-run-search-detail-ecosia = Pflanzt mit seinen Gewinnen Bäume.
first-run-search-detail-qwant = Sitz in Europa. Speichert Ihren Suchverlauf nicht.
first-run-search-detail-perplexity = KI-Antworten mit Links zu den Quellen.
first-run-search-detail-wikipedia = Durchsucht nur Wikipedia.
first-run-search-kagi = Kagi benötigt ein Konto.
first-run-search-kagi-sign-in = Bei Kagi anmelden
first-run-search-kagi-open = Ein neues Fenster wurde geöffnet. Melden Sie sich dort bei Kagi an.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Erneut öffnen
first-run-search-kagi-signed-in = Bei Kagi angemeldet.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Melden Sie sich bei Kagi an oder registrieren Sie sich. Dieses Fenster schließt sich von selbst, wenn Sie fertig sind.

## How much to block

first-run-privacy-heading = Wie viel soll { -brand-short-name } blockieren?
first-run-privacy-off = Keine Blockierung
first-run-privacy-off-detail = Websites laden jede Werbung und jeden Tracker, den sie anfordern.
first-run-privacy-balanced = Ausgewogene Blockierung
first-run-privacy-balanced-detail = Blockiert Werbung und Tracker. Die meisten Websites funktionieren wie gewohnt.
first-run-privacy-strict = Strenge Blockierung
first-run-privacy-strict-detail = Blockiert außerdem Cookie-Pop-ups, Schaltflächen sozialer Netzwerke und Tracker in Links. Manche Websites funktionieren dann möglicherweise nicht richtig.
first-run-privacy-always-on = Egal, was Sie wählen: { -brand-short-name } warnt Sie weiterhin vor betrügerischen Websites und vor Websites mit Schadsoftware.

## The password manager

first-run-password-manager-heading = Welchen Passwort-Manager verwenden Sie?
first-run-password-manager-body = { -brand-short-name } speichert Ihre Passwörter nicht. Wählen Sie Ihren Passwort-Manager, und { -brand-short-name } installiert die Erweiterung dafür.
# The last choice, after the password managers' names.
first-run-password-manager-none = Keinen davon
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Keine Passwort-Erweiterungen installiert. Sie können später unter Einstellungen › Passwörter › Passwort-Manager eine wählen.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Noch ein paar Dinge
first-run-more-body = Sie können diese Auswahl später in den Einstellungen ändern.
first-run-more-on = Ein
first-run-more-off = Aus
first-run-more-panel-side-title = Workspace-Leiste
first-run-more-panel-side-text = Wählen Sie, auf welcher Seite des Fensters die Workspace-Leiste steht.
first-run-more-panel-side-left = Links
first-run-more-panel-side-right = Rechts
first-run-more-toolbar-title = Adressleiste
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Wählen Sie, wo die Adressleiste steht. Bei Zero-G schwebt die Adressleiste über der Seite, und die Workspace-Leiste ist ausgeblendet.
# The address bar goes above the page.
first-run-more-toolbar-above = Oben
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Workspace-Leiste
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = KI-Assistenten
first-run-more-agents-text = KI-Assistenten auf diesem Gerät dürfen { -brand-short-name } verwenden. Sie genehmigen trotzdem zuerst jeden Assistenten.
# A checkbox under the AI assistants setting.
first-run-more-tools = Websites dürfen KI-Assistenten Tools anbieten
first-run-more-tools-detail = Eine Website kann Agenten Tools anbieten, etwa das Durchsuchen eines Shops oder das Vergleichen von Produkten. Sie genehmigen zuerst jede Website.
first-run-more-default-browser-title = Standardbrowser
first-run-more-default-browser-text = { -brand-short-name } als Ihren Standardbrowser festlegen.
first-run-more-default-browser-yes = Ja
first-run-more-default-browser-no = Nein
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Synchronisieren Sie Ihre Workspaces direkt mit Ihren anderen Geräten. Änderungen kommen dann innerhalb weniger Sekunden an, im selben Netzwerk oder in einem privaten Netzwerk wie Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Willkommen, { $title }.
first-run-welcome-card = Willkommen bei { -brand-short-name }! Das ist Ihre { -brand-short-name }-Karte, ein kleines Andenken an Ihren Start mit { -brand-short-name }. Wir hoffen, Ihre { -brand-short-name }-Karte gefällt Ihnen. Bitte geben Sie uns Feedback, wenn Sie welches haben.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Willkommen bei { -brand-short-name }! Das ist Ihre { -brand-short-name }-Karte, ein kleines Andenken an Ihren Start mit { -brand-short-name }. Weil Sie vorher Arc verwendet haben, haben wir die Angaben Ihrer Arc-Karte übernommen. Wir hoffen, Ihre { -brand-short-name }-Karte gefällt Ihnen. Bitte geben Sie uns Feedback, wenn Sie welches haben.
first-run-welcome-sync-new = Ihre Tabs sind vorerst nur auf diesem Gerät gespeichert.
first-run-welcome-sync-join = Ihre Workspaces werden über den gewählten Ordner mit Ihrem anderen Gerät synchronisiert.
first-run-welcome-sync-here = Ihre Workspaces werden über den gewählten Ordner synchronisiert.
first-run-welcome-set-up-sync = Synchronisation einrichten
first-run-welcome-importing = { -brand-short-name } holt gerade Ihre Daten aus { $browser }.
first-run-welcome-imported = { -brand-short-name } hat Ihre Daten aus { $browsers } übernommen.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Wählen Sie den Ordner, den Ihre Geräte gemeinsam nutzen

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name }-Karte
first-run-card-saved = Im Download-Ordner als { $file } gespeichert.
first-run-card-save-failed = Das Bild konnte nicht gespeichert werden.
# The dialog's title.
first-run-card-dialog-title = Ihre { -brand-short-name }-Karte
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Bei Arc seit
first-run-card-fact-sval = Bei { -brand-short-name } seit
first-run-card-fact-next = Nächster Stern
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Offene Tabs
first-run-card-stat-favorites = Favoriten
first-run-card-stat-pins = Pins
first-run-card-stat-devices = Geräte, die synchronisiert haben
first-run-card-stat-rules = Regeln in „Meine Filter“
first-run-card-stat-blocked = Auf diesem Gerät blockierte Tracker und Werbeanzeigen
# The button that saves the card's picture.
first-run-card-save = Bild speichern
first-run-card-done = Fertig

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The SMB server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder, the cloud service or the SMB
##     server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } hat den eingegebenen Benutzernamen und das Passwort nicht akzeptiert.
first-run-remote-cloud-sign-in = { $name } hat die Anmeldung von { -brand-short-name } nicht akzeptiert.
first-run-remote-smb-denied-folder = { $host } hat Benutzername und Passwort akzeptiert, aber das Konto hat keinen Zugriff auf den gewählten Ordner.
first-run-remote-smb-denied-share = { $host } hat Benutzername und Passwort akzeptiert, aber das Konto hat keinen Zugriff auf die eingegebene Freigabe.
first-run-remote-cloud-denied = { $name } erlaubt { -brand-short-name } nicht, den gewählten Ordner zu öffnen.
first-run-remote-smb-gone-folder = { -brand-short-name } kann den gewählten Ordner auf { $host } nicht finden.
first-run-remote-smb-gone-share = { -brand-short-name } kann die eingegebene Freigabe auf { $host } nicht finden.
first-run-remote-cloud-gone-folder = { -brand-short-name } kann den gewählten Ordner in { $name } nicht finden.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } kann in { $name } keinen Speicher finden. Öffnen Sie { $name } in einem Browser-Tab, um Ihren Speicher einzurichten, und versuchen Sie es erneut.
first-run-remote-cloud-refused = { -brand-short-name } konnte { $name } nicht öffnen, weil { $name } einen Fehler zurückgegeben hat: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } konnte { $name } nicht öffnen, weil { -brand-short-name } die Antwort von { $name } nicht lesen konnte.
first-run-remote-cloud-setting-up = { $name } richtet Ihren Speicher noch ein. Versuchen Sie es in einigen Minuten erneut.
first-run-remote-smb-unreachable = { -brand-short-name } kann { $host } nicht erreichen. Prüfen Sie die Serveradresse und stellen Sie sicher, dass dieses Gerät im selben Netzwerk wie der Server ist.
first-run-remote-cloud-unreachable = { -brand-short-name } kann { $name } nicht erreichen. Überprüfen Sie Ihre Internetverbindung.
first-run-remote-webdav-sign-in = { $host } hat den eingegebenen Benutzernamen und das Passwort nicht akzeptiert.
first-run-remote-webdav-denied = { $name } erlaubt { -brand-short-name } nicht, den Ordner zu öffnen.
first-run-remote-webdav-gone = { -brand-short-name } kann unter { $host } keinen WebDAV-Ordner finden. Prüfen Sie die Serveradresse.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } kann den Ordner „{ $folder }“ auf { $name } nicht finden.
first-run-remote-webdav-not-webdav = { $host } bietet unter der eingegebenen Adresse kein WebDAV an. Prüfen Sie die Serveradresse.
first-run-remote-webdav-certificate = Dieses Gerät vertraut dem Zertifikat nicht, das { $host } verwendet.
first-run-remote-webdav-refused = { -brand-short-name } konnte den Ordner nicht öffnen, weil { $name } einen Fehler zurückgegeben hat: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } kann { $host } nicht über HTTPS erreichen. Prüfen Sie die Serveradresse und Ihre Netzwerkverbindung.
first-run-remote-nextcloud-gone = { -brand-short-name } kann Ihre Dateien auf { $name } nicht finden.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } konnte den Ordner in Nextcloud nicht öffnen.
first-run-remote-nextcloud-missing = { -brand-short-name } kann unter { $host } keine Nextcloud finden. Prüfen Sie die Serveradresse.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } konnte sich nicht bei Nextcloud anmelden.
first-run-remote-make-refused = { -brand-short-name } konnte den Ordner nicht erstellen, weil { $name } einen Fehler zurückgegeben hat: { $code }.
first-run-remote-make-not-made = { $name } konnte keinen Ordner mit diesem Namen erstellen. Versuchen Sie einen anderen Namen.
first-run-remote-make-denied = { $name } erlaubt { -brand-short-name } nicht, den Ordner zu erstellen.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Wenn macOS fragt, ob { -brand-short-name } „{ $label }“ verwenden darf, wählen Sie „Immer erlauben“.
