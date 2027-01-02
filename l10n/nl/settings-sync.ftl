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
        [macosx] Tonen in Finder
        [win] Tonen in Verkenner
       *[other] Tonen in Bestanden
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Synchronisatie stoppen
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Kies een synchronisatiemap
settings-sync-folder-not-changed = { -brand-short-name } kon de synchronisatiemap niet wijzigen.
settings-sync-folder-not-opened = { -brand-short-name } kon de map niet openen.
settings-sync-sync-failed = { -brand-short-name } kon niet synchroniseren.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Dit apparaat heeft een nieuwe synchronisatiesleutel. Voeg elk ander apparaat opnieuw toe.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Apparaat toevoegen…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } kon zich niet aanmelden bij { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } kon de aanmelding bij { $service } niet opslaan, dus de synchronisatiemap is niet gewijzigd.
settings-sync-password-not-saved = { -brand-short-name } kon het wachtwoord niet opslaan, dus de synchronisatiemap is niet gewijzigd.
settings-sync-connect-nextcloud-title = Verbinden met Nextcloud
settings-sync-connect-webdav-title = Verbinden met een WebDAV-server
settings-sync-connecting = Verbinden met { $where }…
settings-sync-browser-title-server = Kies een map op { $host }
settings-sync-browser-title-cloud = Kies een map in { $service }
settings-sync-browser-loading = Laden…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Uw { $service } instellen…
settings-sync-browser-empty = Geen mappen
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Nog geen mappen. { -brand-short-name } kan alleen de mappen zien die { -brand-short-name } zelf in uw Google Drive maakt.
settings-sync-browser-creating = ‘{ $name }’ maken…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Herstellen uit een reservekopie
settings-sync-restore-body = Plak de reservesleutel. { -brand-short-name } controleert de reservesleutel aan de hand van { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Reservesleutel
settings-sync-restore-invalid = Een reservesleutel heeft 52 letters en cijfers.
settings-sync-restore-confirm = Herstellen
settings-sync-restore-checking = De reservesleutel controleren…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Gegevens van vóór de upgrade herstellen?
settings-sync-restore-update-body = { -brand-short-name } herstart met de synchronisatiegegevens die dit apparaat vóór de update had. Wijzigingen die u sinds de update op dit apparaat hebt aangebracht, waaronder gesloten tabbladen, gaan verloren, tenzij een ander apparaat met deze update de wijzigingen heeft gesynchroniseerd.
settings-sync-restore-update-confirm = Herstellen en herstarten
settings-sync-restore-update-no-restart-title = { -brand-short-name } kan nu niet herstarten
settings-sync-restore-update-no-restart-body = Uw synchronisatiegegevens van vóór de update zijn niet hersteld.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Synchronisatie: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Alleen op dit apparaat

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Uw Workspaces kunnen rechtstreeks met uw andere apparaten synchroniseren, zodat wijzigingen binnen een paar seconden aankomen op hetzelfde netwerk of een privénetwerk zoals Tailscale. { -brand-short-name } blijft ook via de synchronisatiemap synchroniseren.
settings-sync-crosslink-switch = Crosslink Sync inschakelen
settings-sync-crosslink-switch-description = Crosslink Sync moet op elk apparaat zijn ingeschakeld.
settings-sync-places-switch = Verdergaan waar u was gebleven
settings-sync-places-switch-description = Wanneer u naar een tabblad gaat dat u op een ander apparaat verder hebt gelezen, scrolt de pagina naar waar u was gebleven.
settings-sync-devices-heading = Uw apparaten
settings-sync-devices-description = Deze apparaten synchroniseren uw Workspaces. Uw andere apparaten tonen de naam die u voor dit apparaat typt.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Naam van dit apparaat
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Dit apparaat
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Rechtstreeks verbonden
settings-sync-devices-none = Er synchroniseert nog geen ander apparaat met dit apparaat.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Dit apparaat

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } toont een code die u op het nieuwe apparaat typt. Beide apparaten moeten met { $folder } synchroniseren.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Ga op het nieuwe apparaat naar Instellingen › Synchronisatie en apparaten, kies Code invoeren… en typ deze code.
settings-sync-offer-making = De code maken…
settings-sync-offer-ready = De code werkt een uur.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Verloopt over { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = De code is verlopen. Selecteer opnieuw Apparaat toevoegen… voor een nieuwe code.
settings-sync-offer-used = Het nieuwe apparaat heeft de code gebruikt.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Gekopieerd
settings-sync-offer-not-copied = { -brand-short-name } kon de code niet kopiëren. De code is geselecteerd.
settings-sync-offer-not-withdrawn = { -brand-short-name } kon de code niet annuleren. De code verloopt binnen het uur.
settings-sync-offer-folder-gone = { -brand-short-name } kan de synchronisatiemap niet vinden.
settings-sync-offer-folder-unreachable = { -brand-short-name } kan de synchronisatiemap niet bereiken.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Code invoeren
settings-sync-claim-body = Ga op een apparaat dat momenteel met deze locatie synchroniseert naar Instellingen › Synchronisatie en apparaten › Apparaat toevoegen. Beide apparaten moeten met { $folder } synchroniseren.
# The name of the field that takes the code.
settings-sync-claim-field = Code
settings-sync-claim-invalid = Een code heeft 12 letters en cijfers, zoals K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Code invoeren
settings-sync-claim-looking = De code zoeken…
settings-sync-claim-joining = Deelnemen…
settings-sync-claim-no-match = De code werkte niet. Controleer de code of vraag een nieuwe code aan.
settings-sync-claim-unreadable = { -brand-short-name } kan de synchronisatiemap niet lezen.
settings-sync-claim-folder-gone = { -brand-short-name } kan { $folder } niet vinden. Als { $folder } op een schijf staat, sluit de schijf dan aan.
settings-sync-claim-folder-unreachable = { -brand-short-name } kan { $folder } niet bereiken. { -brand-short-name } blijft de code zoeken tot { $folder } bereikbaar is.
settings-sync-claim-waiting = { -brand-short-name } heeft de code nog niet gevonden in { $folder }. Het kan een paar minuten duren voordat de code { $folder } bereikt.
settings-sync-claim-found-key = { -brand-short-name } heeft uw synchronisatiesleutel in de synchronisatiemap gevonden.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Sneller synchroniseren met Crosslink Sync
settings-sync-direct-offer-body = Uw Workspaces kunnen rechtstreeks met uw andere apparaten op hetzelfde netwerk synchroniseren, zodat wijzigingen binnen een paar seconden aankomen. De verbinding is veilig en versleuteld.
settings-sync-direct-offer-turn-on = Inschakelen
settings-sync-direct-offer-not-now = Niet nu

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Gescrold naar waar u was gebleven op { $device }
       *[near] Gescrold tot vlak bij waar u was gebleven op { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Gescrold naar waar u was gebleven op uw andere apparaat
       *[near] Gescrold tot vlak bij waar u was gebleven op uw andere apparaat
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Teruggaan

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Hebt u { -brand-short-name } naar dit apparaat verplaatst?
settings-sync-moved-body = { -brand-short-name } is het laatst op een ander apparaat gebruikt. Als u { -brand-short-name } naar dit apparaat hebt verplaatst, blijft { -brand-short-name } synchroniseren als het apparaat waarvan u bent overgestapt. Als u beide apparaten blijft gebruiken, synchroniseert { -brand-short-name } dit apparaat als een nieuw apparaat.
settings-sync-moved-same-device = Hetzelfde apparaat
settings-sync-moved-new-device = Nieuw apparaat

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Agenttoegang via Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Synchronisatie
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Een map op dit apparaat…
settings-sync-choose-smb = Een map op een SMB-server…
settings-sync-choose-webdav = Een map op een WebDAV-server…
settings-sync-choose-nextcloud = Een map in Nextcloud…
settings-sync-choose-dropbox = Een map in Dropbox…
settings-sync-choose-onedrive = Een map in OneDrive…
settings-sync-choose-googledrive = Een map in Google Drive…
settings-sync-folder-label = Synchronisatiemap
settings-sync-folder-change = Wijzigen…
settings-sync-backup-missing = U hebt geen reservekopie van uw synchronisatiesleutel opgeslagen.
settings-sync-backup-save = Reservekopie opslaan…
# The title of the dialog that lists the places.
settings-sync-location-title = Waar moet { -brand-short-name } synchroniseren?
settings-sync-location-cancel = Annuleren

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Kies een map
settings-sync-browser-new-folder = Nieuwe map…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Mapnaam
settings-sync-browser-create = Maken
settings-sync-browser-retry = Opnieuw proberen
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Terug
settings-sync-browser-cancel = Annuleren
settings-sync-browser-use = Deze map gebruiken

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Verbinden met een SMB-server
settings-sync-server-host = Serveradres
settings-sync-server-share = Share
settings-sync-server-user = Gebruikersnaam
settings-sync-server-password = Wachtwoord
settings-sync-server-cancel = Annuleren
settings-sync-server-connect = Verbinden

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Uw synchronisatiegegevens zijn naar een nieuw systeem verplaatst
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 synchroniseert uw Workspaces op een nieuwe manier en heeft uw synchronisatiegegevens bij het bijwerken naar het nieuwe systeem verplaatst. Als er iets niet klopt, kies dan Help › Feedback verzenden… en laat het ons weten. Als de synchronisatie niet meer werkt, kunt u de synchronisatiegegevens herstellen die dit apparaat had voordat u bijwerkte.
settings-sync-before-update-restore = Gegevens van vóór de upgrade herstellen…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Uw apparaten
settings-sync-offer-open = Apparaat toevoegen…
settings-sync-offer-heading = Apparaat toevoegen
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Eenmalige code
settings-sync-offer-copy = Kopiëren
settings-sync-offer-wait = Het kan een paar minuten duren voordat de code het nieuwe apparaat bereikt. Houd Instellingen open tot het nieuwe apparaat synchroniseert.
settings-sync-offer-warning = Iedereen met de code en de synchronisatiemap kan uw Workspaces lezen en wijzigen.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Code annuleren

## The Sync key card

settings-sync-key-heading = Synchronisatiesleutel
settings-sync-key-start-over = Opnieuw beginnen met een nieuwe synchronisatiesleutel…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Dit apparaat heeft geen sleutelbos. { -brand-short-name } bewaart de synchronisatiesleutel in het profiel van { -brand-short-name }.
