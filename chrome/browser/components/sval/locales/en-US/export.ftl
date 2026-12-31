# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Another browser
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (complete data)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Untitled Workspace
export-untitled-group = Untitled group
# The title of the window that picks where to save the file.
export-pick-title = Export
# The names of the file, before its extension.
export-file-name = { -brand-short-name } for { $browser } { $day }
export-file-name-complete = { -brand-short-name } data { $day }
export-failed = Couldn't save the file. Try another place.
export-saved = Saved.
export-done = Done
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Export to another browser
export-lede = Each Workspace becomes a folder of bookmarks, and Favorites go to the new browser's favorites bar.
export-targets-label = The browser you're moving to
export-choices-label = What to export
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favorites
export-history = History
# Shown when export-target-complete is chosen.
export-complete-note = The file holds everything { -brand-short-name } keeps on this device, decrypted to plain JSON: Workspaces, Favorites, history, and settings. It doesn't include any key.
export-cancel = Cancel
# The button that picks where to save the file.
export-confirm = Export…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = In Chrome, choose Bookmarks and lists › Import bookmarks and settings, then Bookmarks HTML file, and pick this file.
export-notice-edge = In Edge, open Settings › Profiles › Import browser data, choose Favorites or bookmarks HTML file, and pick this file.
export-notice-edge-open = To open a Workspace as a tab group, right-click its folder and choose Open all in new tab group. To make it an Edge workspace, open the folder in a new window and choose Create workspace.
export-notice-brave = In Brave, choose Bookmarks › Import bookmarks and settings, then Bookmarks HTML file, and pick this file.
export-notice-vivaldi = In Vivaldi, choose File › Import from applications or files, then Bookmarks HTML file, and pick this file.
export-notice-opera = In Opera, open Settings › Import bookmarks and settings, choose Bookmarks HTML file, and pick this file.
export-notice-arc = Arc imports only from another browser, so import this file into Chrome first: Bookmarks and lists › Import bookmarks and settings › Bookmarks HTML file. Then import from Chrome in Arc.
export-notice-dia = Dia imports only from another browser, so import this file into Chrome first: Bookmarks and lists › Import bookmarks and settings › Bookmarks HTML file. Then import from Chrome in Dia.
export-notice-firefox = In Firefox, open Settings › General › Import Data, choose Import from a file, then Bookmarks (HTML or JSON), and pick this file.
export-notice-zen = In Zen, open Settings › General › Import Data, choose Import from a file, then Bookmarks (HTML or JSON), and pick this file.
export-notice-safari = In Safari, choose File › Import Browsing Data from File or Folder, and pick this file.
export-notice-safari-open = To open a Workspace as a Tab Group, Control-click its folder and choose Open in New Tab Group.
export-notice-other = Import this file from your browser's bookmarks settings, where it offers a bookmarks HTML file.
export-notice-other-open = Each Workspace is a folder, with its groups as folders inside it.
export-notice-complete = This file holds everything { -brand-short-name } keeps, as plain JSON, with a README describing it.
export-notice-complete-keep = It is not encrypted, so keep it somewhere only you can reach.
# For Chrome and Brave.
export-notice-open-tab-group = To open a Workspace as a tab group, right-click its folder and choose Open all in new tab group.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Each Workspace is a folder of its tabs. Open a folder to get them back.
# For Arc and Dia.
export-notice-arrives-as-folder = Each Workspace arrives as a folder of its tabs.
# For Firefox and Zen.
export-notice-firefox-places = Favorites land on the bookmarks toolbar, and each Workspace is a folder under Other Bookmarks.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Today at { $time }
backup-when-yesterday = Yesterday at { $time }
backup-when-day = { $day } at { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, when { -brand-short-name } opened
backup-label-before-delete = { $when }, before you deleted a group or Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } tab
       *[other] { $tabs } tabs
    }
backup-none-title = { -brand-short-name } has no backups to restore
backup-none-body = { -brand-short-name } backs up your Workspaces once a day.
backup-ok = OK
backup-restore-title = Restore your Workspaces?
backup-restore-body = Replaces your Workspaces with the selected backup on all devices. { -brand-short-name } will create a backup of your current Workspaces first so you can undo this.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } restarts with the Workspaces from the backup you choose.
# The label of the list of backups.
backup-choices-label = Backup from
backup-restore = Restore
backup-failed-title = { -brand-short-name } couldn't restore the backup
backup-failed-body = Your Workspaces haven't changed.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Fingerprint { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Save your sync key
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } sync key
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } sync key
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = The sync key unlocks your synced { -brand-short-name } Workspaces. Only your devices have the sync key. Keep the sync key in a secure note in a password manager. Never keep the sync key in the sync folder. If you lose every device, set up { -brand-short-name } on a new device. Choose “I use { -brand-short-name } on another device”, then the sync folder, then “Restore from a backup”. Paste the code above.
backup-key-save-failed = { -brand-short-name } couldn't save the sync key in the chosen place. Choose another place, or copy the sync key.
# Shown on the Copy button once the key is copied.
backup-key-copied = Copied
backup-key-copied-status = { -brand-short-name } copied the sync key. Paste the sync key into a secure note in a password manager.
backup-key-refused = { -brand-short-name } can't save the sync key in the sync folder. Anyone who can open the sync folder could read your Workspaces with the key. Choose another place.
backup-key-warned = { -brand-short-name } saved the sync key. The file is in the same cloud account as the sync folder. Anyone who gets into the cloud account could read your Workspaces. A password manager is a safer place for the sync key.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Back up your sync key
backup-key-body = The sync key unlocks your synced Workspaces. Only your devices have the sync key. Keep a copy somewhere safe.
# The button that copies the sync key.
backup-key-copy = Copy
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Keep the sync key in a password manager
backup-key-step-copy = Press Copy.
backup-key-step-note = In 1Password, Bitwarden, Apple Passwords, or another password manager, make a secure note called “{ -brand-short-name } sync key”. Paste the code into the note.
backup-key-step-restore = If you lose every device, set up { -brand-short-name } on a new device. Choose the sync folder, then “Restore from a backup”.
backup-key-other-ways = You can also save the sync key to a file or print the sync key. Never keep the sync key in the sync folder.
backup-key-print = Print…
backup-key-save = Save to a file…
backup-key-done = Done
