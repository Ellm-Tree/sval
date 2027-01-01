# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Im Finder anzeigen
        [win] Im Datei-Explorer anzeigen
       *[other] In Dateien anzeigen
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Synchronisation beenden
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Sync-Ordner wählen
settings-sync-folder-not-changed = { -brand-short-name } konnte den Sync-Ordner nicht ändern.
settings-sync-folder-not-opened = { -brand-short-name } konnte den Ordner nicht öffnen.
settings-sync-sync-failed = { -brand-short-name } konnte nicht synchronisieren.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Dieses Gerät hat einen neuen Sync-Schlüssel. Fügen Sie jedes andere Gerät erneut hinzu.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Gerät hinzufügen…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } konnte sich nicht bei { $service } anmelden.
settings-sync-sign-in-not-saved = { -brand-short-name } konnte die Anmeldung bei { $service } nicht speichern. Der Sync-Ordner wurde deshalb nicht geändert.
settings-sync-password-not-saved = { -brand-short-name } konnte das Passwort nicht speichern. Der Sync-Ordner wurde deshalb nicht geändert.
settings-sync-connect-nextcloud-title = Mit Nextcloud verbinden
settings-sync-connect-webdav-title = Mit einem WebDAV-Server verbinden
settings-sync-connecting = Verbindung mit { $where } wird hergestellt…
settings-sync-browser-title-server = Ordner auf { $host } wählen
settings-sync-browser-title-cloud = { $service }-Ordner wählen
settings-sync-browser-loading = Wird geladen…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = { $service } wird eingerichtet…
settings-sync-browser-empty = Keine Ordner
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Noch keine Ordner. { -brand-short-name } sieht nur die Ordner, die es selbst in Ihrem Google Drive anlegt.
settings-sync-browser-creating = „{ $name }“ wird erstellt…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Mit Backup-Schlüssel wiederherstellen
settings-sync-restore-body = Fügen Sie den Backup-Schlüssel ein. { -brand-short-name } prüft den Backup-Schlüssel anhand von { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Backup-Schlüssel
settings-sync-restore-invalid = Ein Backup-Schlüssel hat 52 Buchstaben und Ziffern.
settings-sync-restore-confirm = Wiederherstellen
settings-sync-restore-checking = Backup-Schlüssel wird geprüft…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Daten von vor dem Update wiederherstellen?
settings-sync-restore-update-body = { -brand-short-name } startet mit den Sync-Daten neu, die dieses Gerät vor dem Update hatte. Änderungen, die Sie seit dem Update auf diesem Gerät vorgenommen haben, gehen verloren, auch geschlossene Tabs. Erhalten bleiben nur Änderungen, die ein anderes Gerät mit diesem Update bereits synchronisiert hat.
settings-sync-restore-update-confirm = Wiederherstellen und neu starten
settings-sync-restore-update-no-restart-title = { -brand-short-name } kann gerade nicht neu starten
settings-sync-restore-update-no-restart-body = Ihre Sync-Daten von vor dem Update wurden nicht wiederhergestellt.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Synchronisation: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Nur auf diesem Gerät

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Ihre Workspaces können direkt mit Ihren anderen Geräten synchronisiert werden. Änderungen kommen dann innerhalb weniger Sekunden an, im selben Netzwerk oder in einem privaten Netzwerk wie Tailscale. { -brand-short-name } synchronisiert weiterhin auch über den Sync-Ordner.
settings-sync-crosslink-switch = Crosslink Sync aktivieren
settings-sync-crosslink-switch-description = Crosslink Sync muss auf jedem Gerät aktiviert sein.
settings-sync-places-switch = Weiterlesen, wo Sie aufgehört haben
settings-sync-places-switch-description = Wenn Sie zu einem Tab wechseln, in dem Sie auf einem anderen Gerät weitergelesen haben, scrollt die Seite zu der Stelle, an der Sie aufgehört haben.
settings-sync-devices-heading = Ihre Geräte
settings-sync-devices-description = Diese Geräte synchronisieren Ihre Workspaces. Ihre anderen Geräte zeigen den Namen an, den Sie für dieses Gerät eingeben.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Name dieses Geräts
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Dieses Gerät
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Direkt verbunden
settings-sync-devices-none = Noch kein anderes Gerät synchronisiert mit diesem Gerät.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Dieses Gerät

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } zeigt einen Code an, den Sie auf dem neuen Gerät eingeben. Beide Geräte müssen mit { $folder } synchronisieren.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Gehen Sie auf dem neuen Gerät zu Einstellungen › Synchronisation und Geräte, wählen Sie „Code eingeben…“ und geben Sie diesen Code ein.
settings-sync-offer-making = Code wird erstellt…
settings-sync-offer-ready = Der Code gilt eine Stunde lang.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Läuft ab in { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Der Code ist abgelaufen. Wählen Sie für einen neuen Code erneut „Gerät hinzufügen…“.
settings-sync-offer-used = Das neue Gerät hat den Code verwendet.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Kopiert
settings-sync-offer-not-copied = { -brand-short-name } konnte den Code nicht kopieren. Der Code ist ausgewählt.
settings-sync-offer-not-withdrawn = { -brand-short-name } konnte den Code nicht zurückziehen. Der Code läuft innerhalb der Stunde ab.
settings-sync-offer-folder-gone = { -brand-short-name } kann den Sync-Ordner nicht finden.
settings-sync-offer-folder-unreachable = { -brand-short-name } kann den Sync-Ordner nicht erreichen.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Code eingeben
settings-sync-claim-body = Gehen Sie auf einem Gerät, das gerade mit diesem Ort synchronisiert, zu Einstellungen › Synchronisation und Geräte › Gerät hinzufügen. Beide Geräte müssen mit { $folder } synchronisieren.
# The name of the field that takes the code.
settings-sync-claim-field = Code
settings-sync-claim-invalid = Ein Code hat 12 Buchstaben und Ziffern, zum Beispiel K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Code eingeben
settings-sync-claim-looking = Code wird gesucht…
settings-sync-claim-joining = Gerät wird hinzugefügt…
settings-sync-claim-no-match = Der Code hat nicht funktioniert. Prüfen Sie den Code oder holen Sie einen neuen Code.
settings-sync-claim-unreadable = { -brand-short-name } kann den Sync-Ordner nicht lesen.
settings-sync-claim-folder-gone = { -brand-short-name } kann { $folder } nicht finden. Wenn { $folder } auf einem Laufwerk liegt, schließen Sie das Laufwerk an.
settings-sync-claim-folder-unreachable = { -brand-short-name } kann { $folder } nicht erreichen. { -brand-short-name } sucht weiter nach dem Code, bis { $folder } erreichbar ist.
settings-sync-claim-waiting = { -brand-short-name } hat den Code in { $folder } noch nicht gefunden. Es kann einige Minuten dauern, bis der Code in { $folder } ankommt.
settings-sync-claim-found-key = { -brand-short-name } hat Ihren Sync-Schlüssel im Sync-Ordner gefunden.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Schneller synchronisieren mit Crosslink Sync
settings-sync-direct-offer-body = Ihre Workspaces können im selben Netzwerk direkt mit Ihren anderen Geräten synchronisiert werden. Änderungen kommen dann innerhalb weniger Sekunden an. Die Verbindung ist sicher und verschlüsselt.
settings-sync-direct-offer-turn-on = Aktivieren
settings-sync-direct-offer-not-now = Nicht jetzt

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Zu der Stelle gescrollt, an der Sie auf { $device } aufgehört haben
       *[near] In die Nähe der Stelle gescrollt, an der Sie auf { $device } aufgehört haben
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Zu der Stelle gescrollt, an der Sie auf Ihrem anderen Gerät aufgehört haben
       *[near] In die Nähe der Stelle gescrollt, an der Sie auf Ihrem anderen Gerät aufgehört haben
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Zurück

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Haben Sie { -brand-short-name } auf dieses Gerät übertragen?
settings-sync-moved-body = { -brand-short-name } wurde zuletzt auf einem anderen Gerät verwendet. Wenn Sie { -brand-short-name } auf dieses Gerät übertragen haben, synchronisiert { -brand-short-name } weiter als das Gerät, von dem Sie { -brand-short-name } übertragen haben. Wenn Sie beide Geräte weiter verwenden, synchronisiert { -brand-short-name } dieses Gerät als neues Gerät.
settings-sync-moved-same-device = Dasselbe Gerät
settings-sync-moved-new-device = Neues Gerät

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Agentenzugriff über Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Synchronisation
# The four places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Ein Ordner auf diesem Gerät…
settings-sync-choose-smb = Ein Ordner auf einem SMB-Server…
settings-sync-choose-webdav = Ein Ordner auf einem WebDAV-Server…
settings-sync-choose-nextcloud = Ein Ordner in Nextcloud…
settings-sync-choose-dropbox = Ein Ordner in Dropbox…
settings-sync-choose-onedrive = Ein Ordner in OneDrive…
settings-sync-choose-googledrive = Ein Ordner in Google Drive…
settings-sync-folder-label = Sync-Ordner
settings-sync-folder-change = Ändern…
settings-sync-backup-missing = Sie haben Ihren Sync-Schlüssel noch nicht gesichert.
settings-sync-backup-save = Sync-Schlüssel sichern…
# The title of the dialog that lists the four places.
settings-sync-location-title = Wo soll { -brand-short-name } synchronisieren?
settings-sync-location-cancel = Abbrechen

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Ordner wählen
settings-sync-browser-new-folder = Neuer Ordner…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Ordnername
settings-sync-browser-create = Erstellen
settings-sync-browser-retry = Erneut versuchen
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Zurück
settings-sync-browser-cancel = Abbrechen
settings-sync-browser-use = Diesen Ordner verwenden

## The dialog that connects to an SMB server. A share is a folder the
## server offers.

settings-sync-server-title = Mit SMB-Server verbinden
settings-sync-server-host = Serveradresse
settings-sync-server-share = Freigabe
settings-sync-server-user = Benutzername
settings-sync-server-password = Passwort
settings-sync-server-cancel = Abbrechen
settings-sync-server-connect = Verbinden

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Ihre Sync-Daten wurden in ein neues System übertragen
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 synchronisiert Ihre Workspaces auf eine neue Art und hat Ihre Sync-Daten beim Update in das neue System übertragen. Wenn etwas nicht stimmt, wählen Sie Hilfe › Feedback senden… und sagen Sie uns Bescheid. Wenn die Synchronisation nicht mehr funktioniert, können Sie die Sync-Daten wiederherstellen, die dieses Gerät vor dem Update hatte.
settings-sync-before-update-restore = Daten von vor dem Update wiederherstellen…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Ihre Geräte
settings-sync-offer-open = Gerät hinzufügen…
settings-sync-offer-heading = Gerät hinzufügen
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Einmalcode
settings-sync-offer-copy = Kopieren
settings-sync-offer-wait = Es kann einige Minuten dauern, bis der Code das neue Gerät erreicht. Lassen Sie die Einstellungen geöffnet, bis das neue Gerät synchronisiert.
settings-sync-offer-warning = Jeder, der den Code und den Sync-Ordner hat, kann Ihre Workspaces lesen und ändern.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Code zurückziehen

## The Sync key card

settings-sync-key-heading = Sync-Schlüssel
settings-sync-key-start-over = Mit neuem Sync-Schlüssel neu beginnen…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Dieses Gerät hat keinen Schlüsselbund. { -brand-short-name } speichert den Sync-Schlüssel im { -brand-short-name }-Profil.
