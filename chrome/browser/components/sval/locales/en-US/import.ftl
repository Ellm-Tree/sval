# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Looking for other browsers…
import-none-found = No other browsers found on this device.
# The name of the list of browsers.
import-sources-label = Browsers
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Found { $count } browser to import from.
       *[other] Found { $count } browsers to import from.
    }
import-add-file = Import a bookmarks file…
# "Export" is a command in the other browser.
import-add-file-hint = To get a bookmarks file, open your other browser's bookmarks manager and choose Export.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Import a bookmarks file
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc export
import-could-not-read = Couldn't read { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Groups of tabs, like one for work and one for home.
import-term-favorites = Favorites
import-term-favorites-meaning = Links you can open from any Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Bookmarks file
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Hide { $title } details
import-row-show-details = Show { $title } details
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = To import from { $browser }, allow { -brand-short-name } in System Settings › Privacy & Security › Full Disk Access.
import-row-open-system-settings = Open System Settings
import-row-unreadable-file = Couldn't read this file.
import-row-unreadable-browser = Couldn't read this browser.
import-row-quit-first = Can't read { $browser } while { $browser } is open. Quit { $browser }, then try again.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } tab
       *[other] { $tabs } tabs
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } tab
       *[other] { $tabs } tabs
    }, { $bookmarks ->
        [one] { $bookmarks } bookmark
       *[other] { $bookmarks } bookmarks
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } tab
       *[other] { $tabs } tabs
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } tab
       *[other] { $tabs } tabs
    }, { $bookmarks ->
        [one] { $bookmarks } bookmark
       *[other] { $bookmarks } bookmarks
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } bookmark
       *[other] { $bookmarks } bookmarks
    }
import-summary-nothing = Nothing to import
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } bookmark. Open tabs are encrypted.
       *[other] { $bookmarks } bookmarks. Open tabs are encrypted.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Couldn't read { $count } profile.
       *[other] { $summary }. Couldn't read { $count } profiles.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Quit { $browser }, then try again.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Couldn't read { $count } profile. Quit { $browser }, then try again.
       *[other] { $summary }. Couldn't read { $count } profiles. Quit { $browser }, then try again.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = “{ $name }”
import-folded-no-workspace = No Workspace
import-folded-no-space = No Space
import-folded-workspaces = { $kept } of { $total } Workspaces
import-folded-spaces = { $kept } of { $total } Spaces
import-folded-bookmarks-favorites = Bookmarks into Favorites
import-folded-bookmarks-favorites-later = bookmarks into Favorites
import-folded-bookmarks-workspace = Bookmarks into “{ $name }”
import-folded-bookmarks-workspace-later = bookmarks into “{ $name }”
import-folded-no-bookmarks = No bookmarks
import-folded-no-bookmarks-later = no bookmarks
import-folded-history = History
import-folded-history-later = history
import-folded-no-history = No history
import-folded-no-history-later = no history
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } keeps open tabs encrypted, so those tabs don't import. To bring the open tabs: in { $browser }, choose Bookmark All Tabs…, then import that folder into a Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Each Space becomes a Workspace
import-isolated-hint = Isolated Workspaces have their own sign-ins. A site in one doesn’t know you’re signed in to the same site in another.
# A switch on each Workspace's line.
import-isolated = Isolated
import-isolated-title = Isolated: sites here can’t see sign-ins from other Workspaces
# The names of the field that holds a Workspace's name.
import-window-name-label = Workspace name for { $source } Workspace { $number }
import-window-name-label-space = Workspace name for { $source } Space { $number }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Import { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } Window { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } tab
       *[other] { $count } tabs
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } tab
       *[other] { $count } tabs
    }, { $groups ->
        [one] { $groups } group
       *[other] { $groups } groups
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } tab
       *[other] { $count } tabs
    }, { $groups ->
        [one] { $groups } folder
       *[other] { $groups } folders
    }
import-history = Also import history from { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Archive tabs you haven't used, like { $browser } did
# The name of the list of times beside import-archive.
import-archive-after = Archive tabs unused for

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Groups
import-preview-folders = Folders
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } tab
       *[other] { $path } · { $count } tabs
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Not in a group · { $count }
import-preview-loose-folder = Not in a folder · { $count }
import-preview-pick-group = Pick a group to see its tabs.
import-preview-pick-folder = Pick a folder to see its tabs.
# Ends a list that shows only its first few tabs.
import-preview-more = and { $count } more

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Choose how to import { $browser }'s { $count } bookmark:
       *[other] Choose how to import { $browser }'s { $count } bookmarks:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Choose how to import the file's { $count } bookmark:
       *[other] Choose how to import the file's { $count } bookmarks:
    }
import-bookmarks-favorites = Into Favorites
import-bookmarks-workspace = Into a Workspace
import-bookmarks-none = Don't import
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Workspace name for { $browser } bookmarks
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } Bookmarks

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = No saved passwords to move
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } has no saved passwords.
       *[other] { $noneNames } have no saved passwords.
    }
import-logins-title = Move your passwords to your password manager
import-logins-sub = { -brand-short-name } doesn't import passwords.
import-logins-sub-have =
    { -brand-short-name } doesn't import passwords. { $count ->
        [one] { $names } has saved passwords.
       *[other] { $names } have saved passwords.
    }
import-logins-sub-none =
    { -brand-short-name } doesn't import passwords. { $noneCount ->
        [one] { $noneNames } has no saved passwords.
       *[other] { $noneNames } have no saved passwords.
    }
import-logins-sub-have-none =
    { -brand-short-name } doesn't import passwords. { $count ->
        [one] { $names } has saved passwords.
       *[other] { $names } have saved passwords.
    } { $noneCount ->
        [one] { $noneNames } has no saved passwords.
       *[other] { $noneNames } have no saved passwords.
    }
import-logins-hide-steps = Hide steps
import-logins-show-steps = Show steps
import-logins-step-export = Export your passwords from { $names }
import-logins-step-import-into = Import the file into { $manager }
import-logins-step-import = Import the file into the password manager you use.
import-logins-step-delete = Delete the exported file. Anyone who opens the file can read your passwords.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } and { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Passwords and autofill › Google Password Manager › Settings › Export passwords
import-export-steps-edge = ⋯ › Passwords › ⋯ › Export passwords
import-export-steps-brave = Open brave://password-manager/settings, then Export passwords
import-export-steps-vivaldi = Open vivaldi://password-manager/settings, then Export passwords
import-export-steps-arc = Open arc://password-manager/settings, then Export passwords
import-export-steps-dia = Open chrome://password-manager/settings, then Export passwords
import-export-steps-safari = In the Passwords app, File › Export All Passwords to File…
import-export-steps-firefox = ☰ › Passwords, then ⋯ › Export Passwords…
import-export-steps-zen = Open about:logins, then ⋯ › Export Passwords…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , Importing
import-progress-done = , Imported
import-progress-failed = , Failed
# Buttons at the foot of the import.
import-start-browsing = Start browsing
import-close = Close
import-cancel = Cancel
# The button that starts the import.
import-confirm = Import
import-done = Done
# The dialog's title.
import-title = Import from another browser
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Browsers
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Import progress
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Welcome to { -brand-short-name }! As an ode to Arc, your Arc card came with you, with every year you spent there. We hope { -brand-short-name } makes the web as pleasant as Arc did.
import-report-nothing = Nothing new to import.
import-report-workspaces =
    { $workspaces ->
        [one] Imported { $workspaces } Workspace into { -brand-short-name }.
       *[other] Imported { $workspaces } Workspaces into { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] Imported { $favorites } favorite into { -brand-short-name }.
       *[other] Imported { $favorites } favorites into { -brand-short-name }.
    }
import-report-history = Imported your browsing history into { -brand-short-name }.
import-report-workspaces-favorites =
    Imported { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } and { $favorites ->
        [one] { $favorites } favorite
       *[other] { $favorites } favorites
    } into { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
        [one] Imported { $workspaces } Workspace and your browsing history into { -brand-short-name }.
       *[other] Imported { $workspaces } Workspaces and your browsing history into { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] Imported { $favorites } favorite and your browsing history into { -brand-short-name }.
       *[other] Imported { $favorites } favorites and your browsing history into { -brand-short-name }.
    }
import-report-all =
    Imported { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } favorite
       *[other] { $favorites } favorites
    }, and your browsing history into { -brand-short-name }.
import-failed-history = Couldn't import { $browser }'s history.
import-failed-open = Couldn't open { $browser }'s data. Export your bookmarks from { $browser } as an HTML file and import that instead.
import-failed-read = Couldn't read { $browser }'s data. Export your bookmarks from { $browser } as an HTML file and import that instead.
import-try-again = Try Again
import-bookmarks-file = Import Bookmarks File…
import-send-report = Send Report…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Bookmarks Menu
import-folder-other-bookmarks = Other Bookmarks
