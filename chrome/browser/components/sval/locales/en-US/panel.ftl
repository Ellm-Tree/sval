# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = New tab
panel-new-group-button = New group
panel-favorites-button = Favorites
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Manage Favorites…
panel-feedback-button = Send Feedback
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Resize panel
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Tabs in { $name }
panel-tree-label-no-workspace = Tabs

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Untitled Workspace
panel-untitled-group = Untitled group
# The name of a tab that shows a blank page.
panel-new-tab-name = New tab

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = No Workspace yet
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Isolated
panel-switcher-label = Current Workspace: { $name }
panel-switcher-label-agent = Current Workspace: { $name }, controlled by { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Isolated: sites here can’t see sign-ins from other Workspaces
# A Workspace an AI app's agent works in.
panel-workspace-agent = Agent Workspace
panel-workspace-elsewhere = Another window is showing this Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } tab
       *[other] { $count } tabs
    }
panel-workspaces-agents-caption = Agent Workspaces
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Device Workspaces
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = just now
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = New Workspace…
panel-workspace-open-in-new-window = Open in New Window
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } or { $click }
panel-workspace-stop-agent = Stop Agent
panel-workspace-resume-agent = Resume Agent
panel-workspace-permissions = Permissions…
panel-workspace-agent-permissions = { $agent } Permissions…
panel-workspace-edit = Edit…
panel-workspace-isolate = Isolate Workspace…
panel-workspace-share = Stop isolating Workspace…
panel-workspace-delete = Delete Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = New Workspace…
panel-strip-show = Show the strip
panel-strip-hide = Hide the strip
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Show Every Workspace's Name
panel-strip-names-none = Hide Workspace Names
# A submenu that holds the two entries below.
panel-strip-names-show = Show Workspace Names
panel-strip-names-show-all = On Every Workspace
panel-strip-names-show-current = On the Current Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Refresh
panel-row-show-hidden = Show Hidden Items
panel-row-open-feed-site = Open Website
panel-row-back-to-item = Go to Original Page
panel-row-open-in-new-tab = Open in New Tab
panel-row-mark-unread = Mark as Unread
panel-row-add-tab = New Tab
panel-row-add-group = New Group
panel-row-rename = Rename
# Removes the name the user gave a tab.
panel-row-clear-label = Remove Name
panel-row-edit = Edit…
panel-row-duplicate = Duplicate
panel-row-copy-markdown-link = Copy Markdown Link
panel-row-copy-clean-address = Copy Clean Address
panel-row-pin = Pin
panel-row-pin-here = Pin to This Workspace
panel-row-favorite-add = Add to Favorites
panel-row-favorite-remove = Remove from Favorites
panel-row-move-group-to-favorites = Move Group to Favorites
panel-row-move-before = Move Up
panel-row-move-after = Move Down
# A submenu that lists groups.
panel-row-move-to-group = Move to Group
# In the Move to Group submenu: out of every group.
panel-row-no-group = No Group
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = New Group…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = in { $name }
panel-row-group-selection = New Group with Selection
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Move to Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Move to Peek
panel-row-create-split = Create Split…
# A submenu that lists splits.
panel-row-add-to-split = Add to Split
panel-row-add-tab-to-split = Add Tab to Split…
# Takes a split apart into tabs.
panel-row-separate = Separate
panel-row-move-pane-left = Move Pane Left
panel-row-move-pane-right = Move Pane Right
panel-row-rename-split = Rename Split…
panel-row-unload = Put to Sleep
panel-row-keep-loaded = Keep Awake
panel-row-never-archive = Never Archive
panel-row-isolate-tab = Isolate Tab…
panel-row-share-tab = Stop Isolating Tab…
panel-row-archive-tab = Archive Tab
panel-row-archive-split = Archive Split
panel-row-archive-tabs = Archive Tabs
panel-row-close = Close
# Closes every page of a split.
panel-row-close-all = Close All
# Closes both pages of a split of two.
panel-row-close-both = Close Both
panel-row-reopen-tab = Reopen Last Closed Tab
panel-row-delete-group = Delete Group…
panel-row-delete-workspace = Delete Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplicate Tab
panel-tab-menu-rename = Rename Tab…
panel-tab-menu-clear-label = Remove Tab Name
panel-tab-menu-pin = Pin Tab
panel-tab-menu-move-pin-to-favorites = Move Pin to Favorites
panel-tab-menu-unpin = Unpin
panel-tab-menu-pin-here = Pin Tab to This Workspace
panel-tab-menu-move-before = Move Tab Up
panel-tab-menu-move-after = Move Tab Down
panel-tab-menu-unload = Put Tab to Sleep
panel-tab-menu-keep-loaded = Keep Tab Awake

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Refresh
panel-row-back-to-item-tooltip = Go to Original Page
panel-row-new-tab-tooltip = New tab
panel-row-close-tab-tooltip = Close tab ({ $shortcut })
panel-row-isolated-tooltip = Isolated: sites in this tab can’t see your other sign-ins
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Can't open on this device
panel-row-described-not-loaded = not loaded
panel-row-described-isolated = isolated
panel-row-described-unread = unread
panel-row-described-you-control = you control this Workspace
panel-row-described-agent-controls = controlled by { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = group
panel-row-described-unread-count = { $count } unread
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } tab
       *[other] { $count } tabs
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = showing only the selected tab
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split View: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Choose a page
panel-split-pane-choose-tooltip = New pane: choose a page

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Signed out
panel-feed-offline = Can't connect
panel-feed-service-error = Service error
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = signed out
panel-feed-offline-described = can't connect
panel-feed-service-error-described = service error
panel-feed-sign-in = Sign In
panel-feed-try-again = Try Again
panel-feed-updated = Updated { $ago }.
panel-feed-updated-just-now = Updated less than a minute ago.
panel-feed-site-sign-in = Sign in to this website to open its items.
# A feed of a site's posts that has none.
panel-feed-empty-rss = No posts
# Any other feed with no items.
panel-feed-empty = All clear

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = New group
panel-drop-create-split = Create Split
panel-drop-join-split = Join Split
panel-drop-merge-splits = Merge Splits
# The split under the pointer is full.
panel-drop-split-full = { $count } pages max
panel-drag-tab-count =
    { $count ->
        [one] { $count } tab
       *[other] { $count } tabs
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Pause Media
panel-media-play = Play Media
panel-media-mute = Mute
panel-media-unmute = Unmute
panel-media-pause-named = Pause { $name }
panel-media-play-named = Play { $name }
panel-media-mute-named = Mute { $name }
panel-media-unmute-named = Unmute { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = and { $count } more
# The card's name.
panel-media-card-label = Now Playing
panel-media-go-to-tab = Go to Tab
panel-media-go-to-tab-named = Go to Tab: { $name }, { $place }
panel-media-in-workspace = In { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Position
panel-media-position-value = { $position } of { $length }
panel-media-picture-in-picture = Watch in Picture-in-Picture
panel-media-toggle-pause = Pause
panel-media-toggle-play = Play
panel-media-previous = Previous Track
panel-media-next = Next Track
panel-media-stop = Stop

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pins
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Drop to pin
panel-pins-untitled = Untitled pin
# The name a new pin folder starts with.
panel-pins-untitled-folder = Untitled pin folder
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } more pin
       *[other] { $count } more pins
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Back to { $name }
panel-pins-back-to-saved-page = Back to saved page
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = isolated
panel-pins-described-isolated = { $description }, isolated
panel-pins-new-folder = New Pin Folder…
panel-pins-menu-reset = Back to Saved Page
panel-pins-menu-save-current = Save Current Page as This Pin
panel-pins-menu-rename = Rename…
panel-pins-menu-edit-address = Edit Address…
panel-pins-menu-duplicate = Duplicate
panel-pins-menu-copy-markdown-link = Copy Markdown Link
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Show the Pin in
panel-pins-show-folder-in = Show the Folder in
panel-pins-show-in-all = Select all
panel-pins-show-in-none = Deselect all
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Move to Pin Folder
panel-pins-menu-unload = Put to Sleep
panel-pins-menu-keep-loaded = Keep Awake
panel-pins-menu-close-page = Close Page (Keep Pin)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Move Contents to Row
panel-pins-menu-unpin = Unpin
panel-pins-menu-move-to-favorites = Move to Favorites
panel-pins-menu-delete = Delete
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Create Pin Folder
panel-pins-create-folder-name = Name
panel-pins-create-folder-confirm = Create
# The three below are shown with an Undo button.
panel-pins-deleted = Deleted the “{ $name }” pin
panel-pins-moved-to-favorites = Moved “{ $name }” to Favorites
panel-pins-unpinned = Unpinned “{ $name }”

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Recent tabs in { $workspace }
panel-tab-switcher-heading-no-workspace = Recent tabs
panel-tab-switcher-next = Next
panel-tab-switcher-previous = Previous
panel-tab-switcher-browse = Browse
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap.
panel-tab-switcher-release-to-switch = Release { $key } Switch
panel-tab-switcher-switch = Switch
panel-tab-switcher-cancel = Cancel
panel-tab-switcher-close-tab = Close tab
panel-tab-switcher-close-both = Close Both
panel-tab-switcher-close-all = Close All
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Closed { $count } tab
       *[other] Closed { $count } tabs
    }
panel-undo-closed-isolated-tab = Closed an isolated tab
panel-undo-closed-typed-page = Closed a page you typed on
panel-undo-closed-split = Closed a Split
panel-undo-deleted-group = Deleted the “{ $name }” group
panel-undo-moved-group-to-favorites = Moved the “{ $name }” group to Favorites
panel-undo-pinned-group = Pinned the “{ $name }” group
panel-undo-deleted-workspace = Deleted the “{ $name }” Workspace

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Rename Workspace
panel-rename-title-group = Rename group
panel-rename-title-tab = Rename tab
panel-rename-tab-title = Rename Tab
panel-rename-tab-body = A tab with no name shows its page’s title.
panel-rename-split-title = Rename Split
panel-rename-split-body = If it has no name, the Split shows its pages’ titles.
# The label of a name's text field.
panel-name-field = Name
panel-rename-confirm = Rename

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = New Workspace
panel-new-group-title = New group
panel-new-feed-title = New Satellite Feed
panel-edit-title-workspace = Edit Workspace
panel-edit-title-group = Edit group
panel-edit-title-tab = Edit tab
panel-edit-feed-title = Edit Satellite Feed
panel-container-create = Create
panel-container-save = Save
panel-container-cancel = Cancel
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Isolate this Workspace
panel-form-isolate-note = Sites in this Workspace get their own sign-ins and can’t see yours from other Workspaces.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Archive idle tabs
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Add…
panel-form-name-empty = Name can’t be empty.
panel-edit-agent-color-locked = Agent Workspaces keep their own color.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Use Default ({ $choice })
panel-form-colors-overridden = { $extension } is overriding these colors. Transparency still applies.
panel-form-color-overridden = { $extension } is overriding this color.
panel-form-look-not-saved = Couldn't save the color or emoji.
panel-form-not-saved = Couldn't save your changes.
panel-delete-workspace-confirm = Delete Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Color
panel-color-default = { -brand-short-name } Default
panel-color-custom = Custom color
panel-color-white = White
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, dark
panel-color-preset-light = { $color }, light
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Hue and intensity
panel-color-wheel-value = hue { $hue }°, intensity { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Gradient angle
panel-color-gradient = Gradient
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Start
panel-color-end = End
panel-color-start-label = Start color
panel-color-end-label = End color
panel-color-add-end = Add end color
panel-color-remove-end = Remove end color
# A slider that makes the color lighter or darker.
panel-color-shade = Shade
# The Shade slider's value.
panel-color-shade-dark = Dark { $percent }%
panel-color-shade-light = Light { $percent }%
panel-color-transparency = Transparency
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Start from your Omarchy theme
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Change in Settings

## What choosing a sync folder answers, in Settings and in first run.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

panel-folder-not-ready = { -brand-short-name } isn't ready yet. The folder didn't change.
panel-folder-key-not-saved =
    { $platform ->
        [macosx] { -brand-short-name } couldn't save a sync key on this Mac. The sync folder didn't change.
        [win] { -brand-short-name } couldn't save a sync key on this PC. The sync folder didn't change.
       *[other] { -brand-short-name } couldn't save a sync key on this computer. The sync folder didn't change.
    }
panel-folder-key-found = { -brand-short-name } found your sync key from an earlier install. Your Workspaces are syncing again.
panel-folder-not-found = { -brand-short-name } can't find the folder. If the folder is on a drive, connect the drive.
panel-folder-not-reached = { -brand-short-name } can't reach the folder. { -brand-short-name } syncs once the folder is reachable.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

panel-start-over-title = Start over with a new sync key?
panel-start-over-body =
    { $platform ->
        [macosx] { -brand-short-name } makes a new sync key for this Mac. Other devices stop syncing until you add each device again. If this Mac still has the old sync key, { -brand-short-name } deletes the old sync key's files from the sync folder.
        [win] { -brand-short-name } makes a new sync key for this PC. Other devices stop syncing until you add each device again. If this PC still has the old sync key, { -brand-short-name } deletes the old sync key's files from the sync folder.
       *[other] { -brand-short-name } makes a new sync key for this computer. Other devices stop syncing until you add each device again. If this computer still has the old sync key, { -brand-short-name } deletes the old sync key's files from the sync folder.
    }
panel-start-over-confirm = Start over
panel-restore-not-a-key = The text isn't a backup key. Check the backup key.
panel-restore-no-folder = Choose the sync folder first.
panel-restore-unreachable = { -brand-short-name } can't reach the sync folder. Try again once the sync folder is reachable.
panel-restore-mismatch = The backup key doesn't match the Workspaces in the sync folder.
panel-restore-done = Your Workspaces are restored and syncing.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = An agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Delete the “{ $name }” Workspace?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] The { $count } tab inside it will close too.
       *[other] The { $count } tabs inside it will close too.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] The { $count } group inside it will close too.
       *[other] The { $count } groups inside it will close too.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Isolate the “{ $name }” Workspace?
panel-isolate-workspace-body = Sites in it won’t see your sign-ins from other Workspaces. Every tab in it reloads, and you’ll need to sign in again on sites you use here.
panel-isolate-workspace-confirm = Isolate Workspace
panel-share-workspace-title = Stop isolating the “{ $name }” Workspace?
panel-share-workspace-body = Its tabs will share sign-ins with your other Workspaces. Every tab in it reloads, and sign-ins and site data kept only here are deleted.
panel-share-workspace-confirm = Stop isolating
panel-isolate-tab-title = Isolate this tab?
panel-isolate-tab-body = An isolated tab keeps sign-ins apart from the Workspace.
panel-isolate-tab-confirm = Isolate
# The name of the three choices below.
panel-isolate-tab-sign-ins = Sign-ins on { $site }
panel-isolate-tab-sign-ins-move = Move { $site } sign-ins to the tab
panel-isolate-tab-sign-ins-copy = Copy { $site } sign-ins to the tab
panel-isolate-tab-sign-ins-signed-out = Start signed out of { $site }
panel-share-tab-title = Stop isolating this tab?
panel-share-tab-body = The tab reloads with your Workspace’s sign-ins, and { -brand-short-name } deletes the tab’s own sign-ins and site data.
panel-share-tab-confirm = Stop isolating

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Move this tab to “{ $name }”?
       *[other] Move { $count } tabs to “{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Move
       *[other] Move tabs
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] “{ $name }” is an Isolated Workspace, where sites can’t see sign-ins from your other Workspaces. The tab reloads in “{ $name }”, and you may need to sign in again.
       *[other] “{ $name }” is an Isolated Workspace, where sites can’t see sign-ins from your other Workspaces. The tabs reload in “{ $name }”, and you may need to sign in again.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] This tab is leaving an Isolated Workspace and reloads in “{ $name }” with your sign-ins, and you may need to sign in again.
       *[other] The { $count } tabs are leaving an Isolated Workspace and reload in “{ $name }” with your sign-ins, and you may need to sign in again.
    }
panel-move-across-body-separate =
    { $count ->
        [one] It reloads in “{ $name }”, which has separate sign-ins. You may need to sign in again.
       *[other] They reload in “{ $name }”, which has separate sign-ins. You may need to sign in again.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Hand this tab to { $agent }?
       *[other] Hand { $count } tabs to { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } can read the tab and act in it.
       *[other] { $agent } can read the tabs and act in them.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] The tab keeps your sign-ins, so { $agent } can use them.
       *[other] The tabs keep your sign-ins, so { $agent } can use them.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] The tab reloads in a Workspace with separate sign-ins, so { $agent } can’t use yours.
       *[other] The tabs reload in a Workspace with separate sign-ins, so { $agent } can’t use yours.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] The tab reloads with your sign-ins, so { $agent } can use them.
       *[other] The tabs reload with your sign-ins, so { $agent } can use them.
    }
panel-hand-over-confirm = Hand Over
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Include the pages you visited earlier in this tab
       *[other] Include the pages you visited earlier in these tabs
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Let { $agent } read and add Markup Notes on this page’s site
       *[other] Let { $agent } read and add Markup Notes on these pages’ sites
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Delete “{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Keep or close the tab inside.
       *[other] Keep or close the { $count } tabs inside.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Keep tab
       *[other] Keep tabs
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Close tab
       *[other] Close tabs
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Keep or delete the group inside.
       *[other] Keep or delete the { $count } groups inside.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Keep group
       *[other] Keep groups
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Delete group
       *[other] Delete groups
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Keep or delete the { $tabs } tab and { $groups } group inside.
               *[other] Keep or delete the { $tabs } tab and { $groups } groups inside.
            }
       *[other]
            { $groups ->
                [one] Keep or delete the { $tabs } tabs and { $groups } group inside.
               *[other] Keep or delete the { $tabs } tabs and { $groups } groups inside.
            }
    }
panel-delete-group-keep-all = Keep all
panel-delete-group-delete-all = Delete all

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = This device is syncing with your other devices.
panel-pairing-failed =
    { $verb ->
        [Setup] Setup failed: { $reason }
        [Restore] Restore failed: { $reason }
       *[Join] Join failed: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } can't reach your sync folder.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } needs Keychain access.
        [win] { -brand-short-name } needs Windows Credential Manager access.
       *[other] { -brand-short-name } needs your keyring.
    }
panel-pairing-reason-key-sealed =
    { $platform ->
        [macosx] { -brand-short-name } can't unlock the saved sync key on this Mac.
        [win] { -brand-short-name } can't unlock the saved sync key on this PC.
       *[other] { -brand-short-name } can't unlock the saved sync key on this computer.
    }
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = choose a sync folder first.
panel-pairing-reason-own-unreadable =
    { $platform ->
        [macosx] { -brand-short-name } can't read the Workspaces on this Mac.
        [win] { -brand-short-name } can't read the Workspaces on this PC.
       *[other] { -brand-short-name } can't read the Workspaces on this computer.
    }
panel-pairing-try-again = Try Again
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Allow Access
panel-pairing-send-report = Send Report…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-files-too-large = The files in your sync folder are too large to sync.
panel-synced-never = Not synced yet
panel-synced-now = Synced just now
panel-synced-minutes =
    { $count ->
        [one] Synced { $count } minute ago
       *[other] Synced { $count } minutes ago
    }
panel-synced-hours =
    { $count ->
        [one] Synced { $count } hour ago
       *[other] Synced { $count } hours ago
    }
panel-synced-days =
    { $count ->
        [one] Synced { $count } day ago
       *[other] Synced { $count } days ago
    }
panel-last-synced-now = Last synced just now
panel-last-synced-minutes =
    { $count ->
        [one] Last synced { $count } minute ago
       *[other] Last synced { $count } minutes ago
    }
panel-last-synced-hours =
    { $count ->
        [one] Last synced { $count } hour ago
       *[other] Last synced { $count } hours ago
    }
panel-last-synced-days =
    { $count ->
        [one] Last synced { $count } day ago
       *[other] Last synced { $count } days ago
    }
panel-sync-syncing = Syncing…
panel-sync-private-window = Tabs in private windows aren't saved or synced.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Tabs in automated windows aren't saved or synced.
# The footer has room for a few words.
panel-sync-footer-stopped = Sync stopped
panel-sync-footer-unreachable = Can't reach sync folder
panel-sync-footer-check-devices = Check your devices
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Dismiss
panel-sync-off-title = Sync is off
panel-sync-stopped-title = Sync stopped
panel-sync-joining-title = Waiting for the sync key
panel-sync-folder-missing-title = Can't find { $name }
panel-sync-folder-missing-title-unnamed = Can't find the sync folder
panel-sync-folder-gone-title = { -brand-short-name }'s files are missing from { $name }
panel-sync-folder-gone-title-unnamed = { -brand-short-name }'s files are missing from the sync folder
panel-sync-folder-denied-title = Can't access sync folder
panel-sync-folder-sign-in-title = Can't sign in to sync folder
panel-sync-unpaired-title = Another device is using { $name }
panel-sync-unpaired-title-unnamed = Another device is using the sync folder
panel-sync-newer-title = Can't sync with another device
panel-sync-newer-own-title =
    { $platform ->
        [macosx] Can't sync this Mac
        [win] Can't sync this PC
       *[other] Can't sync this computer
    }
panel-sync-clock-ahead-title = { $device }'s clock is ahead
panel-sync-clocks-title = Check your devices' clocks
panel-sync-key-unreadable-title = Sync needs access
panel-sync-offline-title = Can't reach { $name }
panel-sync-offline-title-unnamed = Can't reach the sync folder
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = { -brand-short-name }'s sync helper isn't responding

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = You can't change sync settings while every open window is private
panel-sync-not-ready-title = Sync settings appear once { -brand-short-name } has opened a window
# Shown while a sync folder the user chose is set up.
panel-sync-working = Setting up sync with { $name }…
panel-sync-no-folder-detail =
    { $platform ->
        [macosx] Your Workspaces are on this Mac only. To sync, choose a folder every device can reach.
        [win] Your Workspaces are on this PC only. To sync, choose a folder every device can reach.
       *[other] Your Workspaces are on this computer only. To sync, choose a folder every device can reach.
    }
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail =
    { $platform ->
        [macosx] Your Workspaces stay on this Mac. { -brand-short-name } syncs again once { $name } is reachable.
        [win] Your Workspaces stay on this PC. { -brand-short-name } syncs again once { $name } is reachable.
       *[other] Your Workspaces stay on this computer. { -brand-short-name } syncs again once { $name } is reachable.
    }
# This device has never synced with the folder.
panel-sync-offline-never-detail =
    { $platform ->
        [macosx] Your Workspaces stay on this Mac. { -brand-short-name } syncs once { $name } is reachable.
        [win] Your Workspaces stay on this PC. { -brand-short-name } syncs once { $name } is reachable.
       *[other] Your Workspaces stay on this computer. { -brand-short-name } syncs once { $name } is reachable.
    }
panel-sync-helper-detail =
    { $platform ->
        [macosx] Your Workspaces stay on this Mac while { -brand-short-name } keeps trying.
        [win] Your Workspaces stay on this PC while { -brand-short-name } keeps trying.
       *[other] Your Workspaces stay on this computer while { -brand-short-name } keeps trying.
    }
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Connect the drive that holds { $name }, or select Change… to choose { $name } in the new place.
panel-sync-folder-gone-detail = If you moved { $name }, choose the folder in the new place. Otherwise, set up { $name } again.
panel-sync-folder-denied-page-title = { -brand-short-name } can't open { $name }
panel-sync-folder-denied-detail = { -brand-short-name } needs permission to read and write { $name }.
panel-sync-sign-in-cloud-title = Sign in to { $service } again
panel-sync-sign-in-cloud-detail =
    { $platform ->
        [macosx] { $service } stopped accepting { -brand-short-name }'s sign-in. This Mac can't sync until you sign in to { $service } again.
        [win] { $service } stopped accepting { -brand-short-name }'s sign-in. This PC can't sync until you sign in to { $service } again.
       *[other] { $service } stopped accepting { -brand-short-name }'s sign-in. This computer can't sync until you sign in to { $service } again.
    }
panel-sync-sign-in-smb-title = The SMB server didn't accept the sign-in
panel-sync-sign-in-smb-detail = Check the username and password for the SMB server.
panel-sync-too-large-detail = The files in { $name } are too large to sync. Choose a different folder.
panel-sync-key-gone-title =
    { $platform ->
        [macosx] Sync is off on this Mac
        [win] Sync is off on this PC
       *[other] Sync is off on this computer
    }
panel-sync-key-gone-detail =
    { $platform ->
        [macosx] This Mac has no sync key for the Workspaces in { $name }. Your Workspaces are safe on this Mac.
        [win] This PC has no sync key for the Workspaces in { $name }. Your Workspaces are safe on this PC.
       *[other] This computer has no sync key for the Workspaces in { $name }. Your Workspaces are safe on this computer.
    }
panel-sync-key-sealed-title =
    { $platform ->
        [macosx] { -brand-short-name } can't unlock the saved sync key on this Mac
        [win] { -brand-short-name } can't unlock the saved sync key on this PC
       *[other] { -brand-short-name } can't unlock the saved sync key on this computer
    }
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] The Keychain item that opens what { -brand-short-name } saved on this Mac is missing or belongs to another copy of { -brand-short-name }, so sync is off on this Mac.
        [win] The Windows Credential Manager item that opens what { -brand-short-name } saved on this PC is missing or belongs to another copy of { -brand-short-name }, so sync is off on this PC.
       *[other] The keyring item that opens what { -brand-short-name } saved on this computer is missing or belongs to another copy of { -brand-short-name }, so sync is off on this computer.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Sync needs Keychain access
        [win] Sync needs Credential Manager access
       *[other] Sync needs the keyring
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Choose Always Allow when macOS asks.
        [win] Try again, or restart this PC.
       *[other] Unlock the keyring when asked.
    }
panel-sync-joining-detail =
    { $platform ->
        [macosx] This Mac needs the sync key for { $name }.
        [win] This PC needs the sync key for { $name }.
       *[other] This computer needs the sync key for { $name }.
    }
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail =
    { $platform ->
        [macosx] The other device has a different sync key. On the other device, go to Settings › Sync and devices › Add a device. Then enter the code on this Mac.
        [win] The other device has a different sync key. On the other device, go to Settings › Sync and devices › Add a device. Then enter the code on this PC.
       *[other] The other device has a different sync key. On the other device, go to Settings › Sync and devices › Add a device. Then enter the code on this computer.
    }
panel-sync-newer-device-detail =
    { $platform ->
        [macosx] { $device } is running a newer version of { -brand-short-name }, so this Mac can't sync with { $device }. Update { -brand-short-name } on this Mac.
        [win] { $device } is running a newer version of { -brand-short-name }, so this PC can't sync with { $device }. Update { -brand-short-name } on this PC.
       *[other] { $device } is running a newer version of { -brand-short-name }, so this computer can't sync with { $device }. Update { -brand-short-name } on this computer.
    }
panel-sync-newer-devices-detail =
    { $platform ->
        [macosx] { $devices } are running a newer version of { -brand-short-name }, so this Mac can't sync with the newer version. Update { -brand-short-name } on this Mac.
        [win] { $devices } are running a newer version of { -brand-short-name }, so this PC can't sync with the newer version. Update { -brand-short-name } on this PC.
       *[other] { $devices } are running a newer version of { -brand-short-name }, so this computer can't sync with the newer version. Update { -brand-short-name } on this computer.
    }
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail =
    { $platform ->
        [macosx] Another device is running a newer version of { -brand-short-name }, so this Mac can't sync with the newer version. Update { -brand-short-name } on this Mac.
        [win] Another device is running a newer version of { -brand-short-name }, so this PC can't sync with the newer version. Update { -brand-short-name } on this PC.
       *[other] Another device is running a newer version of { -brand-short-name }, so this computer can't sync with the newer version. Update { -brand-short-name } on this computer.
    }
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail =
    { $platform ->
        [macosx] A newer { -brand-short-name } saved the Workspaces on this Mac. Update { -brand-short-name } on this Mac to keep syncing.
        [win] A newer { -brand-short-name } saved the Workspaces on this PC. Update { -brand-short-name } on this PC to keep syncing.
       *[other] A newer { -brand-short-name } saved the Workspaces on this computer. Update { -brand-short-name } on this computer to keep syncing.
    }
panel-sync-clock-ahead-detail = On { $device }, set the correct time.
panel-sync-clocks-detail = On each of your devices, check that the clock shows the correct time.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Show details
panel-sync-now = Sync now
panel-sync-try-again = Try again
panel-sync-enter-code = Enter code…
panel-sync-restore = Restore from a backup…
panel-sync-choose-folder = Choose folder…
panel-sync-choose-another = Choose another folder…
panel-sync-set-up-again = Set up folder again
panel-sync-sign-in-cloud-action = Sign in to { $service }…
panel-sync-edit-connection = Edit connection…
panel-sync-start-over = Start over with a new sync key…
panel-sync-dismiss = Dismiss
panel-sync-check-updates = Check for updates…
panel-sync-stop-label = Stop syncing
panel-sync-stop-title = Stop syncing with { $name }?
panel-sync-stop-body =
    { $platform ->
        [macosx] Your Workspaces stay on this Mac. This Mac stops syncing until you choose a sync folder again.
        [win] Your Workspaces stay on this PC. This PC stops syncing until you choose a sync folder again.
       *[other] Your Workspaces stay on this computer. This computer stops syncing until you choose a sync folder again.
    }
panel-sync-stop-body-smb =
    { $platform ->
        [macosx] Your Workspaces stay on this Mac. This Mac stops syncing until you choose a sync folder again. { -brand-short-name } also forgets the sign-in for the SMB server.
        [win] Your Workspaces stay on this PC. This PC stops syncing until you choose a sync folder again. { -brand-short-name } also forgets the sign-in for the SMB server.
       *[other] Your Workspaces stay on this computer. This computer stops syncing until you choose a sync folder again. { -brand-short-name } also forgets the sign-in for the SMB server.
    }
panel-sync-stop-body-cloud =
    { $platform ->
        [macosx] Your Workspaces stay on this Mac. This Mac stops syncing until you choose a sync folder again. { -brand-short-name } also forgets the { $service } sign-in.
        [win] Your Workspaces stay on this PC. This PC stops syncing until you choose a sync folder again. { -brand-short-name } also forgets the { $service } sign-in.
       *[other] Your Workspaces stay on this computer. This computer stops syncing until you choose a sync folder again. { -brand-short-name } also forgets the { $service } sign-in.
    }

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Your disk is full.
panel-local-cause-denied = { -brand-short-name } doesn't have permission to save to its profile.
panel-local-cause-disk = There's a problem with your disk.
