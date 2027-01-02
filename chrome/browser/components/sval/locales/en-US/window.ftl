# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = New Peek Window
menubar-launcher = Launcher…
menubar-restore-backup = Restore Workspaces from Backup…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Enter Zero-G
menubar-exit-zero-g = Exit Zero-G
menubar-card = Your { -brand-short-name } Card
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = W
menubar-new-workspace = New Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Hide Workspace Panel
menubar-show-panel = Show Workspace Panel
menubar-previous-workspace = Previous Workspace
menubar-next-workspace = Next Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favorites
menubar-favorites-accesskey = a
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Add to Favorites
menubar-remove-from-favorites = Remove from Favorites
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archive
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Tab
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = Reopen Last Closed Tab
menubar-copy-address = Copy Address
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Copy Clean Address
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Create Markup
menubar-exit-markup = Exit Markup
menubar-take-screenshot = Take Screenshot
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Extensions
menubar-extensions-accesskey = E
menubar-battery-saver = Battery Saver
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } Documentation
menubar-documentation-accesskey = D
menubar-send-feedback = Send Feedback…
menubar-reddit = { -brand-short-name } on Reddit
menubar-bluesky = { -brand-short-name } on Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = More menus

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Toolbar
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Pinned extensions
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Show or hide Workspaces
# The mark a private window shows.
toolbar-private-badge = Private
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Devices
toolbar-media = Video and audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Site settings
toolbar-translate = Translate
toolbar-reader-view = Reader View
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Enter Reader View
toolbar-reader-view-close = Close Reader View
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favorite
toolbar-favorite-add = Add to Favorites
toolbar-favorite-remove = Remove from Favorites
toolbar-split-view = Split View
toolbar-battery-saver = Battery Saver
toolbar-history = History
toolbar-downloads = Downloads
toolbar-notices = Notices
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = More tools

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Window
toolbar-set-navigation = Navigation
toolbar-set-private-window = Private window
toolbar-set-privacy = Privacy and Security
toolbar-set-address = Address
toolbar-set-site-controls = Site controls
toolbar-set-page = Page
toolbar-set-more-tools = More tools
toolbar-set-battery-saver = Battery Saver
toolbar-set-extensions = Extensions
toolbar-set-split-view = Split view
toolbar-set-records = Downloads and history

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (only on websites)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: on. Click to turn JavaScript off for this site and reload.
       *[off] JavaScript: off. Click to turn JavaScript on for this site and reload.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: on. Click to turn JavaScript off for { $host } and reload.
       *[off] JavaScript: off. Click to turn JavaScript on for { $host } and reload.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: on for this site by your rule. Click to turn JavaScript off and reload.
       *[off] JavaScript: off for this site by your rule. Click to turn JavaScript on and reload.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: on for { $host } by your rule. Click to turn JavaScript off and reload.
       *[off] JavaScript: off for { $host } by your rule. Click to turn JavaScript on and reload.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: on (can't change in a private window)
       *[off] JavaScript: off (can't change in a private window)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: on for this site by your rule (can't change in a private window)
       *[off] JavaScript: off for this site by your rule (can't change in a private window)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: on for { $host } by your rule (can't change in a private window)
       *[off] JavaScript: off for { $host } by your rule (can't change in a private window)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Show Workspace Panel
toolbar-show-panel-named = Show Workspace Panel, { $name }
toolbar-devices-in-use = { $devices } in use. Click to show the Workspace panel.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Camera
        [microphone] Microphone
        [screen] Screen
        [xr] VR headset
       *[serial] Serial device
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] camera
        [microphone] microphone
        [screen] screen
        [xr] VR headset
       *[serial] serial device
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace panel
shortcuts-group-favorites = Favorites
shortcuts-group-pins = Pins
shortcuts-group-links = Links

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Show or hide the Workspace panel
shortcuts-previous-workspace = Previous Workspace
shortcuts-next-workspace = Next Workspace
shortcuts-new-workspace = New Workspace
shortcuts-move-between-areas = Move between the address bar, the Workspace panel and the page
shortcuts-next-row = Next row
shortcuts-previous-row = Previous row
shortcuts-first-row = First row
shortcuts-last-row = Last row
shortcuts-extend-down = Extend the selection down
shortcuts-extend-up = Extend the selection up
shortcuts-toggle-selected = Select or deselect the row
shortcuts-clear-selection = Clear the selection
shortcuts-go-to-row-by-name = Go to a row by its name
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Type the name's first letters
shortcuts-open-group = Open a group
shortcuts-close-group = Close a group, or go to the row's group
shortcuts-activate-row = Show the tab, or open or close the group
shortcuts-rename = Rename
shortcuts-close-row = Close the tab, or delete the group
shortcuts-move-up = Move up
shortcuts-move-down = Move down
shortcuts-move-into-group = Move into the group above
shortcuts-move-out-of-group = Move out of its group
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Next pane in a Split
shortcuts-previous-pane = Previous pane in a Split
shortcuts-move-pane-left = Move the pane left in its Split
shortcuts-move-pane-right = Move the pane right in its Split
shortcuts-row-menu = Open the row's menu
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Widen or narrow the Workspace panel, on its edge

## Favorites' shortcuts

shortcuts-favorite-menu = Open a favorite's menu, in the Favorites menu
shortcuts-move-between-favorites = Move between favorites on the home page
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Arrow keys
shortcuts-move-favorite-left = Move a favorite left on the home page
shortcuts-move-favorite-right = Move a favorite right on the home page
shortcuts-add-favorite = Add the page to Favorites
shortcuts-manage-favorites = Manage Favorites

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Go to pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Open a link in a Quick Peek
shortcuts-toggle-history = Show or hide history
shortcuts-show-history = Show history
shortcuts-full-screen = Full screen
shortcuts-reader-view = Reader View
shortcuts-search-web = Search the web
shortcuts-split-tab = Split the tab, or add a pane to its Split
shortcuts-separate-split = Separate the Split
shortcuts-toggle-markup = Create or exit Markup
shortcuts-copy-clean-address = Copy the page’s address without tracking parameters
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } or { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Undo
favorites-menu-redo = Redo
favorites-menu-open = Open
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Open in
favorites-menu-open-window = Open in New Window
favorites-menu-open-private = Open in Private Window
# Opens every favorite in a folder.
favorites-menu-open-all = Open All
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Pin
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Move to Favorites
favorites-menu-pin-here = Pin to This Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Show in
favorites-menu-rename = Rename
favorites-menu-edit-address = Edit Address
favorites-menu-delete = Delete
favorites-menu-cut = Cut
favorites-menu-copy = Copy
favorites-menu-paste = Paste
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Move to
favorites-menu-move-up = Move Up
favorites-menu-move-down = Move Down
favorites-menu-move-left = Move Left
favorites-menu-move-right = Move Right
favorites-menu-sort-by-name = Sort by Name
favorites-menu-new-folder = New Folder
favorites-menu-new-separator = New Separator
favorites-menu-export = Export…
favorites-menu-manage = Manage Favorites…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Rename…
favorites-menu-edit-address-dialog = Edit Address…
favorites-menu-new-folder-dialog = New Folder…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Only on this device
# The folder that holds every favorite.
favorites-menu-root-folder = Favorites
favorites-menu-untitled-folder = Untitled folder
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = in { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Open { $count } tab?
       *[other] Open { $count } tabs?
    }
favorites-menu-open-tabs-body = Opening this many at once may slow { -brand-short-name } down.
favorites-menu-open-tabs-warn = Warn me when opening multiple tabs might slow down { -brand-short-name }
favorites-menu-open-tabs-confirm = Open tabs

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Rename favorite
favorites-menu-rename-folder-title = Rename folder
favorites-menu-rename-pin-title = Rename Pin
favorites-menu-rename-pin-folder-title = Rename Pin Folder
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Name
favorites-menu-rename-confirm = Rename
favorites-menu-edit-address-title = Edit address
# The label of the field for a favorite's address.
favorites-menu-address-field = Address
favorites-menu-address-invalid = That isn't an address { -brand-short-name } can open.
favorites-menu-edit-address-confirm = Save
favorites-menu-delete-folder-title = Delete the “{ $name }” folder?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] The folder holds { $count } favorite. Undo in this menu brings the favorite back.
       *[other] The folder holds { $count } favorites. Undo in this menu brings the favorites back.
    }
favorites-menu-delete-folder-confirm = Delete folder
favorites-menu-new-folder-title = New folder
favorites-menu-new-pin-folder-title = Create Pin Folder
favorites-menu-new-folder-confirm = Create

## Manage Favorites

favorites-menu-editor-empty = You haven't added any Favorites.
favorites-menu-editor-no-matches = No Favorites match your search.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = New Folder
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Open
favorites-menu-editor-key-rename = Rename
favorites-menu-editor-key-delete = Delete
favorites-menu-editor-key-move = Move
favorites-menu-editor-key-undo = Undo
favorites-menu-editor-key-close = Close
# The dialog's title.
favorites-menu-editor-title = Manage Favorites
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Search Favorites
    .aria-label = Search Favorites
# The button that makes a folder.
favorites-menu-editor-new-folder = New Folder
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Name
favorites-menu-editor-column-address = Address
favorites-menu-editor-column-folder = Folder
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favorites
favorites-menu-editor-done = Done

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Deleted { $favorites } Favorite
       *[other] Deleted { $favorites } Favorites
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Deleted { $folders } folder
       *[other] Deleted { $folders } folders
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Deleted { $separators } separator
       *[other] Deleted { $separators } separators
    }
favorites-menu-editor-deleted-favorite-folder =
    Deleted { $favorites ->
        [one] { $favorites } Favorite
       *[other] { $favorites } Favorites
    } and { $folders ->
        [one] { $folders } folder
       *[other] { $folders } folders
    }
favorites-menu-editor-deleted-favorite-separator =
    Deleted { $favorites ->
        [one] { $favorites } Favorite
       *[other] { $favorites } Favorites
    } and { $separators ->
        [one] { $separators } separator
       *[other] { $separators } separators
    }
favorites-menu-editor-deleted-folder-separator =
    Deleted { $folders ->
        [one] { $folders } folder
       *[other] { $folders } folders
    } and { $separators ->
        [one] { $separators } separator
       *[other] { $separators } separators
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Deleted { $favorites ->
        [one] { $favorites } Favorite
       *[other] { $favorites } Favorites
    }, { $folders ->
        [one] { $folders } folder
       *[other] { $folders } folders
    }, and { $separators ->
        [one] { $separators } separator
       *[other] { $separators } separators
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Enabled on
extensions-menu-enabled-on-site = Enabled on { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Pin to the toolbar
extensions-menu-unpin = Unpin from the toolbar
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Pin to Toolbar
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Pin to Toolbar in
extensions-menu-select-all = Select all
extensions-menu-deselect-all = Deselect all
extensions-menu-view-in-sidebar = View in Sidebar
extensions-menu-manage = Manage Extension
extensions-menu-disable = Disable Extension…
extensions-menu-remove = Remove Extension
extensions-menu-disable-title = Disable { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } will leave the extensions menu and won't work on any site. You can turn { $name } back on in Settings › Extensions.
extensions-menu-disable-confirm = Disable

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Can't see or change anything on { $site }
extensions-menu-can-one = Can { $first }
extensions-menu-can-two = Can { $first } and { $second }
extensions-menu-can-three = Can { $first }, { $second }, and { $third }
extensions-menu-can-four = Can { $first }, { $second }, { $third }, and { $fourth }
extensions-menu-can-pages = read and change pages on { $site }
extensions-menu-can-requests = see every connection that pages on { $site } make
extensions-menu-can-block = see and block every connection that pages on { $site } make
extensions-menu-can-cookies = read and change cookies from { $site }
extensions-menu-can-navigation = see which pages on { $site } you open

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Open Link in Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Open Link in Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Open Link in Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Open Link in Isolated Tab
page-menu-add-link-favorite = Add Link to Favorites
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Create Markup
page-menu-exit-markup = Exit Markup

## The Reload button's menu

page-menu-reload = Reload
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Hard reload
page-menu-clear-cache-reload = Clear site cache and reload

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Private Peek
peek-tag-tooltip = This Peek isn't in a Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = This Peek isn't in a Workspace, and { -brand-short-name } moves the Peek to History › Archived Tabs if you don't use the Peek for { $time }.
peek-tag-private-tooltip = This Private Peek closes when you close the private window you opened it from.
peek-tag-private-tooltip-idle = This Private Peek closes when you close the private window you opened it from, or if you don't use the Peek for { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } week
       *[other] { $count } weeks
    }
peek-idle-days =
    { $count ->
        [one] { $count } day
       *[other] { $count } days
    }
peek-idle-hours =
    { $count ->
        [one] { $count } hour
       *[other] { $count } hours
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minute
       *[other] { $count } minutes
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeks
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = now
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Close
peek-switcher-close-named = Close { $title }
peek-switcher-close-all = Close all Peeks

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = { $name } Workspace
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Untitled Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Open in { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Open in { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Open in Private Window
peek-open-private-label = Open in { $name }
peek-open-private-name = Private Window
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Open in another Workspace
peek-open-new-window = Open in New Window ({ $click })
peek-open-in-new-window = Open in { $workspace } in a new window
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Isolated: sites here can’t see sign-ins from other Workspaces
peek-isolated-hint = Isolated. You may need to sign in again.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = This page can't open in { $workspace }
peek-cant-open-body-signed-in = This Peek is signed in as another Workspace, so the page would have to load again in { $workspace }, and this page can't be loaded that way.
peek-cant-open-body-isolated = { $workspace } is isolated, so the page would have to load again in { $workspace }, and this page can't be loaded that way.
peek-cant-open-body-own-sign-ins = This Peek's page has sign-ins of its own, so the page would have to load again in { $workspace }, and this page can't be loaded that way.
peek-cant-open-confirm = OK
peek-reload-title = Open in { $workspace }?
peek-reload-body-signed-in = This Peek is signed in as another Workspace, so this page reloads with { $workspace }'s sign-ins, and you may need to sign in again. The page loses its back history and anything typed into it.
peek-reload-body-isolated = { $workspace } is isolated, so this page reloads with { $workspace }'s sign-ins, and you may need to sign in again. The page loses its back history and anything typed into it.
peek-reload-body-own-sign-ins = This Peek's page has sign-ins of its own, so this page reloads with { $workspace }'s sign-ins, and you may need to sign in again. The page loses its back history and anything typed into it.
peek-reload-quiet = Do not remind me about links reloading in Isolated Workspaces
peek-reload-confirm = Open

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking opened this link in { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Settings

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Copy Address
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Open in Split
quick-peek-open-as-tab = Open as tab
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Close Quick Peek
quick-peek-close-tooltip = Close ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = From { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Show this page next to this tab in a Split
quick-peek-split-join = Add this page to this Split
quick-peek-split-full = Split View holds { $count } pages, and this Split is full
quick-peek-split-pin = You can't create a Split because the page you opened this Quick Peek from is a pin

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Search History
# The button that opens the menu of groupings and orders below.
history-group-by = Group By
# The name of the switch between the four lists below.
history-lists-label = Show
history-list-all = All
history-list-closed = Closed
history-list-archived = Archived
# Closed tabs that had text typed into their page.
history-list-drafts = Drafts
# The name of the switch between the two scopes below.
history-scope-label = Show from
history-scope-this-workspace = This Workspace
history-scope-all-workspaces = All Workspaces
# The list's name.
history-list-label = History
# The panel's page's title.
history-panel-title = History
history-clear-recent = Clear Recent History…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Clear Recent History

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Date
history-group-site = Site
history-group-date-site = Date and Site
history-group-none = None
history-sort-recent = Most Recent
history-sort-visited = Most Visited

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Draft
history-mark-closed = Closed
history-mark-archived = Archived
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, restored
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Deleted Workspace

## The list with nothing to show

history-empty-this-workspace = No history in this Workspace
history-empty-all = No history
# Nothing matches the search.
history-empty-matches = No matches
history-empty-archived = No archived tabs
history-empty-closed = No closed tabs
history-empty-drafts = No drafts

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Reopen Tab
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Copy Typed Text
history-menu-copy-address = Copy Address
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Copy Clean Address
history-menu-delete-closed-tab = Delete Closed Tab
history-menu-delete-archived-tab = Delete Archived Tab
history-menu-delete-page = Delete Page
history-menu-open-here = Open in This Workspace
history-menu-open-there = Open in { $name }
history-menu-open-peek = Open in Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Open in Quick Peek
history-menu-split = Split with This Tab
history-menu-create-markup = Create Markup
history-menu-forget-site = Forget About This Site…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Clear Recent History
history-clear-data-title = Clear Browsing Data
history-clear-on-close-title = Clear When { -brand-short-name } Closes
history-clear-confirm = Clear
history-clear-on-close-confirm = Save Changes
# On the button while the clear runs.
history-clearing = Clearing…
# The name of the menu of time ranges.
history-clear-range-label = Time range
history-clear-cancel = Cancel

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Last hour
history-clear-range-two-hours = Last two hours
history-clear-range-four-hours = Last four hours
history-clear-range-today = Since { $time }
history-clear-range-everything = Everything

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Browsing and download history
history-clear-history-note = { -brand-short-name } forgets the sites you visited and the files you downloaded.
history-clear-cookies = Cookies and site data
history-clear-cookies-note = You're signed out of sites, and your shopping carts empty.
history-clear-cache = Temporary cached files and pages
history-clear-cache-note = { -brand-short-name } deletes the saved copies of pages and files that help sites load faster.
history-clear-forms = Saved form info
history-clear-forms-note = { -brand-short-name } forgets the names, email addresses, and anything else you typed into forms.
history-clear-site-settings = Site settings
history-clear-site-settings-note = { -brand-short-name } puts the permissions and settings you changed for sites back to the defaults.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } puts the permissions and zoom you changed for sites in this time range back to the defaults. Your other site settings stay unless you choose Everything.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Whose history
history-clear-scope-device = This device's history
history-clear-scope-all = All devices' history
history-clear-scope-note = Some history can stay on your other devices.
history-clear-everything-warning = { -brand-short-name } clears everything you checked, and you can't undo the clear.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Notices
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = This device isn't syncing with your other device
notices-pairing-refused = The code from your other device didn't work.
notices-pairing-stopped = { -brand-short-name } stopped looking for the code from your other device.
notices-pairing-enter-code = Enter code again
notices-pairing-dismiss = Not now
notices-search-title = Your search engine changed
notices-search-engine-removed = { $oldEngine } is no longer available in { -brand-short-name }. You now search with { $newEngine }.
notices-search-settings-reset = { -brand-short-name } couldn't read your search settings. You now search with { $newEngine }.
notices-search-settings = Search settings
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Close the other copy of { -brand-short-name } to finish updating.
notices-update-other-copy-restart = Update and Restart Anyway
notices-update-other-copy-dismiss = Not Now
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Pin to toolbar

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = History
sidebar-markup-notes = Markup Notes
sidebar-close = Close Sidebar
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Resize sidebar

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Undo
# The button that closes the message.
undo-dismiss = Dismiss
