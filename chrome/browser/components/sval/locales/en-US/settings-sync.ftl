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
        [macosx] Show in Finder
        [win] Show in File Explorer
       *[other] Show in Files
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Stop syncing
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Choose a sync folder
settings-sync-folder-not-changed = { -brand-short-name } couldn't change the sync folder.
settings-sync-folder-not-opened = { -brand-short-name } couldn't open the folder.
settings-sync-sync-failed = { -brand-short-name } couldn't sync.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = This device has a new sync key. Add each other device again.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Add a device…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } couldn't sign in to { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } couldn't save the { $service } sign-in, so the sync folder didn't change.
settings-sync-password-not-saved = { -brand-short-name } couldn't save the password, so the sync folder didn't change.
settings-sync-connect-nextcloud-title = Connect to Nextcloud
settings-sync-connect-webdav-title = Connect to a WebDAV server
settings-sync-connecting = Connecting to { $where }…
settings-sync-browser-title-server = Choose a folder on { $host }
settings-sync-browser-title-cloud = Choose a { $service } folder
settings-sync-browser-loading = Loading…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Setting up your { $service }…
settings-sync-browser-empty = No folders
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = No folders yet. { -brand-short-name } can only see the folders it makes in your Google Drive.
settings-sync-browser-creating = Creating “{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Restore from a backup
settings-sync-restore-body = Paste the backup key. { -brand-short-name } checks the backup key against { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Backup key
settings-sync-restore-invalid = A backup key has 52 letters and numbers.
settings-sync-restore-confirm = Restore
settings-sync-restore-checking = Checking the backup key…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Restore data from before the upgrade?
settings-sync-restore-update-body = { -brand-short-name } restarts with the sync data this device had before the update. Changes you made on this device since the update, closed tabs included, are lost unless another device on this update has synced the changes.
settings-sync-restore-update-confirm = Restore and Restart
settings-sync-restore-update-no-restart-title = { -brand-short-name } can't restart right now
settings-sync-restore-update-no-restart-body = Your sync data from before the update wasn't restored.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Sync: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = On this device only

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Your Workspaces can sync directly with your other devices, so changes arrive within a few seconds on the same network or a private network like Tailscale. { -brand-short-name } keeps syncing through the sync folder too.
settings-sync-crosslink-switch = Turn on Crosslink Sync
settings-sync-crosslink-switch-description = Each device needs Crosslink Sync turned on.
settings-sync-places-switch = Pick up where you left off
settings-sync-places-switch-description = When you go to a tab you kept reading on another device, the page scrolls to where you left off.
settings-sync-devices-heading = Your devices
settings-sync-devices-description = These devices are syncing your Workspaces. Your other devices show the name you type for this device.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = This device's name
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = This device
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Connected directly
settings-sync-devices-none = No other device is syncing with this device yet.
# This device's name where the system reports none.
settings-sync-device-name-unknown = This device

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } shows a code to type on the new device. Both devices must sync with { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = On the new device, go to Settings › Sync and devices, choose Enter code…, and type this code.
settings-sync-offer-making = Making the code…
settings-sync-offer-ready = The code works for an hour.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Expires in { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = The code expired. For a new code, select Add a device… again.
settings-sync-offer-used = The new device used the code.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Copied
settings-sync-offer-not-copied = { -brand-short-name } couldn't copy the code. The code is selected.
settings-sync-offer-not-withdrawn = { -brand-short-name } couldn't cancel the code. The code expires within the hour.
settings-sync-offer-folder-gone = { -brand-short-name } can't find the sync folder.
settings-sync-offer-folder-unreachable = { -brand-short-name } can't reach the sync folder.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Enter code
settings-sync-claim-body = On a device that is currently syncing to this location, go to Settings › Sync and devices › Add a device. Both devices must sync with { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Code
settings-sync-claim-invalid = A code has 12 letters and numbers, like K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Enter code
settings-sync-claim-looking = Looking for the code…
settings-sync-claim-joining = Joining…
settings-sync-claim-no-match = The code didn't work. Check the code, or get a new code.
settings-sync-claim-unreadable = { -brand-short-name } can't read the sync folder.
settings-sync-claim-folder-gone = { -brand-short-name } can't find { $folder }. If { $folder } is on a drive, connect the drive.
settings-sync-claim-folder-unreachable = { -brand-short-name } can't reach { $folder }. { -brand-short-name } keeps looking for the code until { $folder } is reachable.
settings-sync-claim-waiting = { -brand-short-name } hasn't found the code in { $folder } yet. The code can take a few minutes to reach { $folder }.
settings-sync-claim-found-key = { -brand-short-name } found your sync key in the sync folder.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Sync faster with Crosslink Sync
settings-sync-direct-offer-body = Your Workspaces can sync directly with your other devices on the same network, so changes arrive within a few seconds. The connection is secure and encrypted.
settings-sync-direct-offer-turn-on = Turn on
settings-sync-direct-offer-not-now = Not now

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Scrolled to where you left off on { $device }
       *[near] Scrolled near where you left off on { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Scrolled to where you left off on your other device
       *[near] Scrolled near where you left off on your other device
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Go Back

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Did you move { -brand-short-name } to this device?
settings-sync-moved-body = { -brand-short-name } was last used on another device. If you moved { -brand-short-name } to this device, { -brand-short-name } keeps syncing as the device you moved from. If you'll keep using both devices, { -brand-short-name } syncs this device as a new device.
settings-sync-moved-same-device = Same device
settings-sync-moved-new-device = New device

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Agent access through Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Sync
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = A folder on this device…
settings-sync-choose-smb = A folder on an SMB server…
settings-sync-choose-webdav = A folder on a WebDAV server…
settings-sync-choose-nextcloud = A folder in Nextcloud…
settings-sync-choose-dropbox = A folder in Dropbox…
settings-sync-choose-onedrive = A folder in OneDrive…
settings-sync-choose-googledrive = A folder in Google Drive…
settings-sync-folder-label = Sync folder
settings-sync-folder-change = Change…
settings-sync-backup-missing = You haven't saved a backup of your sync key.
settings-sync-backup-save = Save a backup…
# The title of the dialog that lists the places.
settings-sync-location-title = Where should { -brand-short-name } sync?
settings-sync-location-cancel = Cancel

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Choose a folder
settings-sync-browser-new-folder = New folder…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Folder name
settings-sync-browser-create = Create
settings-sync-browser-retry = Try again
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Back
settings-sync-browser-cancel = Cancel
settings-sync-browser-use = Use this folder

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Connect to an SMB server
settings-sync-server-host = Server address
settings-sync-server-share = Share
settings-sync-server-user = Username
settings-sync-server-password = Password
settings-sync-server-cancel = Cancel
settings-sync-server-connect = Connect

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Your sync data moved to a new system
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 syncs your Workspaces in a new way, and moved your sync data to the new system when you updated. If anything looks wrong, choose Help › Send Feedback… and tell us. If sync stopped working, you can restore the sync data this device had before you updated.
settings-sync-before-update-restore = Restore data from before the upgrade…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Your devices
settings-sync-offer-open = Add a device…
settings-sync-offer-heading = Add a device
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = One-time code
settings-sync-offer-copy = Copy
settings-sync-offer-wait = The code can take a few minutes to reach the new device. Keep Settings open until the new device is syncing.
settings-sync-offer-warning = Anyone with the code and the sync folder can read and change your Workspaces.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Cancel code

## The Sync key card

settings-sync-key-heading = Sync key
settings-sync-key-start-over = Start over with a new sync key…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = This device has no keyring. { -brand-short-name } keeps the sync key in the { -brand-short-name } profile.
