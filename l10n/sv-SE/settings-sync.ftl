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
        [macosx] Visa i Finder
        [win] Visa i Utforskaren
       *[other] Visa i Filer
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Sluta synkronisera
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Välj en synkmapp
settings-sync-folder-not-changed = { -brand-short-name } kunde inte byta synkmapp.
settings-sync-folder-not-opened = { -brand-short-name } kunde inte öppna mappen.
settings-sync-sync-failed = { -brand-short-name } kunde inte synkronisera.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Den här enheten har en ny synknyckel. Lägg till var och en av dina andra enheter igen.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Lägg till en enhet…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } kunde inte logga in på { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } kunde inte spara inloggningen till { $service }, så synkmappen ändrades inte.
settings-sync-password-not-saved = { -brand-short-name } kunde inte spara lösenordet, så synkmappen ändrades inte.
settings-sync-connect-nextcloud-title = Anslut till Nextcloud
settings-sync-connect-webdav-title = Anslut till en WebDAV-server
settings-sync-connecting = Ansluter till { $where }…
settings-sync-browser-title-server = Välj en mapp på { $host }
settings-sync-browser-title-cloud = Välj en mapp i { $service }
settings-sync-browser-loading = Laddar…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Konfigurerar { $service }…
settings-sync-browser-empty = Inga mappar
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Inga mappar än. { -brand-short-name } kan bara se de mappar som { -brand-short-name } själv skapar i din Google Drive.
settings-sync-browser-creating = Skapar ”{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Återställ från en säkerhetskopia
settings-sync-restore-body = Klistra in reservnyckeln. { -brand-short-name } kontrollerar reservnyckeln mot { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Reservnyckel
settings-sync-restore-invalid = En reservnyckel har 52 bokstäver och siffror.
settings-sync-restore-confirm = Återställ
settings-sync-restore-checking = Kontrollerar reservnyckeln…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Återställ data från före uppgraderingen?
settings-sync-restore-update-body = { -brand-short-name } startar om med de synkdata som den här enheten hade före uppdateringen. Ändringar som du har gjort på den här enheten sedan uppdateringen, även stängda flikar, går förlorade om inte en annan enhet med den här uppdateringen har synkroniserat ändringarna.
settings-sync-restore-update-confirm = Återställ och starta om
settings-sync-restore-update-no-restart-title = { -brand-short-name } kan inte starta om just nu
settings-sync-restore-update-no-restart-body = Dina synkdata från före uppdateringen återställdes inte.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Synkronisering: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Bara på den här enheten

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Dina Workspaces kan synkroniseras direkt med dina andra enheter, så att ändringar kommer fram inom några sekunder på samma nätverk eller i ett privat nätverk som Tailscale. { -brand-short-name } fortsätter att synkronisera via synkmappen också.
settings-sync-crosslink-switch = Slå på Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync måste vara på på varje enhet.
settings-sync-places-switch = Fortsätt där du slutade
settings-sync-places-switch-description = När du går till en flik som du har läst vidare i på en annan enhet rullar sidan till det ställe där du slutade.
settings-sync-devices-heading = Dina enheter
settings-sync-devices-description = De här enheterna synkroniserar dina Workspaces. Dina andra enheter visar namnet som du skriver för den här enheten.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Den här enhetens namn
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Den här enheten
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Direktansluten
settings-sync-devices-none = Ingen annan enhet synkroniserar med den här enheten än.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Den här enheten

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } visar en kod som du skriver på den nya enheten. Båda enheterna måste synkronisera med { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = På den nya enheten går du till Inställningar › Synkronisering och enheter, väljer Ange kod… och skriver den här koden.
settings-sync-offer-making = Skapar koden…
settings-sync-offer-ready = Koden gäller i en timme.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Går ut om { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Koden har gått ut. Välj Lägg till en enhet… igen för att få en ny kod.
settings-sync-offer-used = Den nya enheten använde koden.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Kopierad
settings-sync-offer-not-copied = { -brand-short-name } kunde inte kopiera koden. Koden är markerad.
settings-sync-offer-not-withdrawn = { -brand-short-name } kunde inte avbryta koden. Koden går ut inom en timme.
settings-sync-offer-folder-gone = { -brand-short-name } hittar inte synkmappen.
settings-sync-offer-folder-unreachable = { -brand-short-name } kan inte nå synkmappen.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Ange kod
settings-sync-claim-body = På en enhet som just nu synkroniserar till den här platsen går du till Inställningar › Synkronisering och enheter › Lägg till en enhet. Båda enheterna måste synkronisera med { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Kod
settings-sync-claim-invalid = En kod har 12 bokstäver och siffror, som K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Ange kod
settings-sync-claim-looking = Letar efter koden…
settings-sync-claim-joining = Ansluter…
settings-sync-claim-no-match = Koden fungerade inte. Kontrollera koden eller skaffa en ny kod.
settings-sync-claim-unreadable = { -brand-short-name } kan inte läsa synkmappen.
settings-sync-claim-folder-gone = { -brand-short-name } hittar inte { $folder }. Om { $folder } ligger på en extern enhet ansluter du den enheten.
settings-sync-claim-folder-unreachable = { -brand-short-name } kan inte nå { $folder }. { -brand-short-name } fortsätter att leta efter koden tills { $folder } går att nå.
settings-sync-claim-waiting = { -brand-short-name } har inte hittat koden i { $folder } än. Det kan ta några minuter innan koden når { $folder }.
settings-sync-claim-found-key = { -brand-short-name } hittade din synknyckel i synkmappen.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Synkronisera snabbare med Crosslink Sync
settings-sync-direct-offer-body = Dina Workspaces kan synkroniseras direkt med dina andra enheter på samma nätverk, så att ändringar kommer fram inom några sekunder. Anslutningen är säker och krypterad.
settings-sync-direct-offer-turn-on = Slå på
settings-sync-direct-offer-not-now = Inte nu

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Rullade till där du slutade på { $device }
       *[near] Rullade till nära där du slutade på { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Rullade till där du slutade på din andra enhet
       *[near] Rullade till nära där du slutade på din andra enhet
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Gå tillbaka

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Har du flyttat { -brand-short-name } till den här enheten?
settings-sync-moved-body = { -brand-short-name } användes senast på en annan enhet. Om du har flyttat { -brand-short-name } till den här enheten fortsätter { -brand-short-name } att synkronisera som enheten du flyttade från. Om du tänker fortsätta använda båda enheterna synkroniserar { -brand-short-name } den här enheten som en ny enhet.
settings-sync-moved-same-device = Samma enhet
settings-sync-moved-new-device = Ny enhet

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Agentåtkomst via Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Synkronisering
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = En mapp på den här enheten…
settings-sync-choose-smb = En mapp på en SMB-server…
settings-sync-choose-webdav = En mapp på en WebDAV-server…
settings-sync-choose-nextcloud = En mapp i Nextcloud…
settings-sync-choose-dropbox = En mapp i Dropbox…
settings-sync-choose-onedrive = En mapp i OneDrive…
settings-sync-choose-googledrive = En mapp i Google Drive…
settings-sync-folder-label = Synkmapp
settings-sync-folder-change = Ändra…
settings-sync-backup-missing = Du har inte sparat någon säkerhetskopia av din synknyckel.
settings-sync-backup-save = Spara en säkerhetskopia…
# The title of the dialog that lists the places.
settings-sync-location-title = Var ska { -brand-short-name } synkronisera?
settings-sync-location-cancel = Avbryt

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Välj en mapp
settings-sync-browser-new-folder = Ny mapp…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Mappnamn
settings-sync-browser-create = Skapa
settings-sync-browser-retry = Försök igen
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Tillbaka
settings-sync-browser-cancel = Avbryt
settings-sync-browser-use = Använd den här mappen

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Anslut till en SMB-server
settings-sync-server-host = Serveradress
settings-sync-server-share = Delad mapp
settings-sync-server-user = Användarnamn
settings-sync-server-password = Lösenord
settings-sync-server-cancel = Avbryt
settings-sync-server-connect = Anslut

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Dina synkdata har flyttats till ett nytt system
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 synkroniserar dina Workspaces på ett nytt sätt och flyttade dina synkdata till det nya systemet när du uppdaterade. Om något ser fel ut väljer du Hjälp › Skicka feedback… och berättar för oss. Om synkroniseringen har slutat fungera kan du återställa de synkdata som den här enheten hade innan du uppdaterade.
settings-sync-before-update-restore = Återställ data från före uppgraderingen…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Dina enheter
settings-sync-offer-open = Lägg till en enhet…
settings-sync-offer-heading = Lägg till en enhet
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Engångskod
settings-sync-offer-copy = Kopiera
settings-sync-offer-wait = Det kan ta några minuter innan koden når den nya enheten. Låt Inställningar vara öppet tills den nya enheten synkroniserar.
settings-sync-offer-warning = Alla som har koden och synkmappen kan läsa och ändra dina Workspaces.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Avbryt kod

## The Sync key card

settings-sync-key-heading = Synknyckel
settings-sync-key-start-over = Börja om med en ny synknyckel…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Den här enheten har ingen nyckelring. { -brand-short-name } förvarar synknyckeln i profilen för { -brand-short-name }.
