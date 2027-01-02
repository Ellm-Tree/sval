# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Νέα καρτέλα
panel-new-group-button = Νέα ομάδα
panel-favorites-button = Αγαπημένα
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Διαχείριση Αγαπημένων…
panel-feedback-button = Αποστολή σχολίων
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Αλλαγή μεγέθους πλαισίου
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Καρτέλες στο Workspace «{ $name }»
panel-tree-label-no-workspace = Καρτέλες

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace χωρίς τίτλο
panel-untitled-group = Ομάδα χωρίς τίτλο
# The name of a tab that shows a blank page.
panel-new-tab-name = Νέα καρτέλα

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Κανένα Workspace ακόμη
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Απομονωμένο
panel-switcher-label = Τρέχον Workspace: { $name }
panel-switcher-label-agent = Τρέχον Workspace: { $name }, υπό τον έλεγχο του { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Απομονωμένο: οι ιστότοποι εδώ δεν βλέπουν τις συνδέσεις από άλλα Workspace
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace πράκτορα
panel-workspace-elsewhere = Αυτό το Workspace εμφανίζεται σε άλλο παράθυρο
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } καρτέλα
       *[other] { $count } καρτέλες
    }
panel-workspaces-agents-caption = Workspace πρακτόρων
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspace συσκευών
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = μόλις τώρα
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Νέο Workspace…
panel-workspace-open-in-new-window = Άνοιγμα σε νέο παράθυρο
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } ή { $click }
panel-workspace-stop-agent = Διακοπή πράκτορα
panel-workspace-resume-agent = Συνέχεια πράκτορα
panel-workspace-permissions = Δικαιώματα…
panel-workspace-agent-permissions = Δικαιώματα του { $agent }…
panel-workspace-edit = Επεξεργασία…
panel-workspace-isolate = Απομόνωση Workspace…
panel-workspace-share = Διακοπή απομόνωσης Workspace…
panel-workspace-delete = Διαγραφή Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = Νέο Workspace…
panel-strip-show = Εμφάνιση λωρίδας
panel-strip-hide = Απόκρυψη λωρίδας
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspace
    }
panel-strip-names-all = Εμφάνιση ονόματος σε κάθε Workspace
panel-strip-names-none = Απόκρυψη ονομάτων Workspace
# A submenu that holds the two entries below.
panel-strip-names-show = Εμφάνιση ονομάτων Workspace
panel-strip-names-show-all = Σε κάθε Workspace
panel-strip-names-show-current = Στο τρέχον Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Ανανέωση
panel-row-show-hidden = Εμφάνιση κρυμμένων στοιχείων
panel-row-open-feed-site = Άνοιγμα ιστοτόπου
panel-row-back-to-item = Μετάβαση στην αρχική σελίδα του στοιχείου
panel-row-open-in-new-tab = Άνοιγμα σε νέα καρτέλα
panel-row-mark-unread = Σήμανση ως μη αναγνωσμένου
panel-row-add-tab = Νέα καρτέλα
panel-row-add-group = Νέα ομάδα
panel-row-rename = Μετονομασία
# Removes the name the user gave a tab.
panel-row-clear-label = Αφαίρεση ονόματος
panel-row-edit = Επεξεργασία…
panel-row-duplicate = Δημιουργία αντιγράφου
panel-row-copy-markdown-link = Αντιγραφή συνδέσμου Markdown
panel-row-copy-clean-address = Αντιγραφή καθαρής διεύθυνσης
panel-row-pin = Καρφίτσωμα
panel-row-pin-here = Καρφίτσωμα σε αυτό το Workspace
panel-row-favorite-add = Προσθήκη στα Αγαπημένα
panel-row-favorite-remove = Αφαίρεση από τα Αγαπημένα
panel-row-move-group-to-favorites = Μετακίνηση ομάδας στα Αγαπημένα
panel-row-move-before = Μετακίνηση επάνω
panel-row-move-after = Μετακίνηση κάτω
# A submenu that lists groups.
panel-row-move-to-group = Μετακίνηση σε ομάδα
# In the Move to Group submenu: out of every group.
panel-row-no-group = Καμία ομάδα
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Νέα ομάδα…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = στην ομάδα «{ $name }»
panel-row-group-selection = Νέα ομάδα με την επιλογή
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Μετακίνηση σε Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Μετακίνηση σε Peek
panel-row-create-split = Δημιουργία Split…
# A submenu that lists splits.
panel-row-add-to-split = Προσθήκη σε Split
panel-row-add-tab-to-split = Προσθήκη καρτέλας στο Split…
# Takes a split apart into tabs.
panel-row-separate = Διάλυση Split
panel-row-move-pane-left = Μετακίνηση τμήματος αριστερά
panel-row-move-pane-right = Μετακίνηση τμήματος δεξιά
panel-row-rename-split = Μετονομασία Split…
panel-row-unload = Θέση σε αδράνεια
panel-row-keep-loaded = Διατήρηση σε λειτουργία
panel-row-never-archive = Να μην αρχειοθετείται ποτέ
panel-row-isolate-tab = Απομόνωση καρτέλας…
panel-row-share-tab = Διακοπή απομόνωσης καρτέλας…
panel-row-archive-tab = Αρχειοθέτηση καρτέλας
panel-row-archive-split = Αρχειοθέτηση Split
panel-row-archive-tabs = Αρχειοθέτηση καρτελών
panel-row-close = Κλείσιμο
# Closes every page of a split.
panel-row-close-all = Κλείσιμο όλων
# Closes both pages of a split of two.
panel-row-close-both = Κλείσιμο και των δύο
panel-row-reopen-tab = Επαναφορά τελευταίας κλειστής καρτέλας
panel-row-delete-group = Διαγραφή ομάδας…
panel-row-delete-workspace = Διαγραφή Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Αντιγραφή καρτέλας
panel-tab-menu-rename = Μετονομασία καρτέλας…
panel-tab-menu-clear-label = Αφαίρεση ονόματος καρτέλας
panel-tab-menu-pin = Καρφίτσωμα καρτέλας
panel-tab-menu-move-pin-to-favorites = Μετακίνηση καρφίτσας στα Αγαπημένα
panel-tab-menu-unpin = Ξεκαρφίτσωμα
panel-tab-menu-pin-here = Καρφίτσωμα καρτέλας σε αυτό το Workspace
panel-tab-menu-move-before = Μετακίνηση καρτέλας επάνω
panel-tab-menu-move-after = Μετακίνηση καρτέλας κάτω
panel-tab-menu-unload = Θέση καρτέλας σε αδράνεια
panel-tab-menu-keep-loaded = Διατήρηση καρτέλας σε λειτουργία

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Ανανέωση
panel-row-back-to-item-tooltip = Μετάβαση στην αρχική σελίδα του στοιχείου
panel-row-new-tab-tooltip = Νέα καρτέλα
panel-row-close-tab-tooltip = Κλείσιμο καρτέλας ({ $shortcut })
panel-row-isolated-tooltip = Απομονωμένη: οι ιστότοποι αυτής της καρτέλας δεν βλέπουν τις άλλες σας συνδέσεις
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Δεν ανοίγει σε αυτήν τη συσκευή
panel-row-described-not-loaded = δεν έχει φορτωθεί
panel-row-described-isolated = απομονωμένη
panel-row-described-unread = μη αναγνωσμένο
panel-row-described-you-control = εσείς ελέγχετε αυτό το Workspace
panel-row-described-agent-controls = υπό τον έλεγχο του { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = ομάδα
panel-row-described-unread-count = { $count } μη αναγνωσμένα
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } καρτέλα
       *[other] { $count } καρτέλες
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = εμφανίζεται μόνο η επιλεγμένη καρτέλα
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Προβολή Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Επιλέξτε σελίδα
panel-split-pane-choose-tooltip = Νέο τμήμα: επιλέξτε σελίδα

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Χωρίς σύνδεση στον λογαριασμό
panel-feed-offline = Αδυναμία σύνδεσης
panel-feed-service-error = Σφάλμα υπηρεσίας
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = χωρίς σύνδεση στον λογαριασμό
panel-feed-offline-described = αδυναμία σύνδεσης
panel-feed-service-error-described = σφάλμα υπηρεσίας
panel-feed-sign-in = Σύνδεση
panel-feed-try-again = Δοκιμή ξανά
panel-feed-updated = Ενημερώθηκε { $ago }.
panel-feed-updated-just-now = Ενημερώθηκε πριν από λιγότερο από ένα λεπτό.
panel-feed-site-sign-in = Συνδεθείτε σε αυτόν τον ιστότοπο για να ανοίξετε τα στοιχεία του.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Καμία δημοσίευση
# Any other feed with no items.
panel-feed-empty = Δεν εκκρεμεί τίποτα

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Νέα ομάδα
panel-drop-create-split = Δημιουργία Split
panel-drop-join-split = Προσθήκη στο Split
panel-drop-merge-splits = Συγχώνευση Split
# The split under the pointer is full.
panel-drop-split-full = Έως { $count } σελίδες
panel-drag-tab-count =
    { $count ->
        [one] { $count } καρτέλα
       *[other] { $count } καρτέλες
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Παύση πολυμέσων
panel-media-play = Αναπαραγωγή πολυμέσων
panel-media-mute = Σίγαση
panel-media-unmute = Άρση σίγασης
panel-media-pause-named = Παύση: { $name }
panel-media-play-named = Αναπαραγωγή: { $name }
panel-media-mute-named = Σίγαση: { $name }
panel-media-unmute-named = Άρση σίγασης: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = και { $count } ακόμη
# The card's name.
panel-media-card-label = Παίζει τώρα
panel-media-go-to-tab = Μετάβαση στην καρτέλα
panel-media-go-to-tab-named = Μετάβαση στην καρτέλα: { $name }, { $place }
panel-media-in-workspace = Στο Workspace «{ $workspace }»
# The name of the slider that shows how far the media has played.
panel-media-position-label = Θέση
panel-media-position-value = { $position } από { $length }
panel-media-picture-in-picture = Προβολή σε «Εικόνα εντός εικόνας»
panel-media-toggle-pause = Παύση
panel-media-toggle-play = Αναπαραγωγή
panel-media-previous = Προηγούμενο κομμάτι
panel-media-next = Επόμενο κομμάτι
panel-media-stop = Διακοπή

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Καρφίτσες
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Αφήστε για καρφίτσωμα
panel-pins-untitled = Καρφίτσα χωρίς τίτλο
# The name a new pin folder starts with.
panel-pins-untitled-folder = Φάκελος καρφιτσών χωρίς τίτλο
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } ακόμη καρφίτσα
       *[other] { $count } ακόμη καρφίτσες
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Πίσω στο «{ $name }»
panel-pins-back-to-saved-page = Πίσω στην αποθηκευμένη σελίδα
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = απομονωμένη
panel-pins-described-isolated = { $description }, απομονωμένη
panel-pins-new-folder = Νέος φάκελος καρφιτσών…
panel-pins-menu-reset = Πίσω στην αποθηκευμένη σελίδα
panel-pins-menu-save-current = Αποθήκευση της τρέχουσας σελίδας ως αυτής της καρφίτσας
panel-pins-menu-rename = Μετονομασία…
panel-pins-menu-edit-address = Επεξεργασία διεύθυνσης…
panel-pins-menu-duplicate = Δημιουργία αντιγράφου
panel-pins-menu-copy-markdown-link = Αντιγραφή συνδέσμου Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Εμφάνιση της καρφίτσας σε
panel-pins-show-folder-in = Εμφάνιση του φακέλου σε
panel-pins-show-in-all = Επιλογή όλων
panel-pins-show-in-none = Αποεπιλογή όλων
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Μετακίνηση σε φάκελο καρφιτσών
panel-pins-menu-unload = Θέση σε αδράνεια
panel-pins-menu-keep-loaded = Διατήρηση σε λειτουργία
panel-pins-menu-close-page = Κλείσιμο σελίδας (διατήρηση καρφίτσας)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Μετακίνηση περιεχομένων στη γραμμή
panel-pins-menu-unpin = Ξεκαρφίτσωμα
panel-pins-menu-move-to-favorites = Μετακίνηση στα Αγαπημένα
panel-pins-menu-delete = Διαγραφή
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Δημιουργία φακέλου καρφιτσών
panel-pins-create-folder-name = Όνομα
panel-pins-create-folder-confirm = Δημιουργία
# The three below are shown with an Undo button.
panel-pins-deleted = Η καρφίτσα «{ $name }» διαγράφηκε
panel-pins-moved-to-favorites = Το «{ $name }» μετακινήθηκε στα Αγαπημένα
panel-pins-unpinned = Το «{ $name }» ξεκαρφιτσώθηκε

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Πρόσφατες καρτέλες στο Workspace «{ $workspace }»
panel-tab-switcher-heading-no-workspace = Πρόσφατες καρτέλες
panel-tab-switcher-next = Επόμενη
panel-tab-switcher-previous = Προηγούμενη
panel-tab-switcher-browse = Περιήγηση
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Αφήστε το { $key } Εναλλαγή
panel-tab-switcher-switch = Εναλλαγή
panel-tab-switcher-cancel = Ακύρωση
panel-tab-switcher-close-tab = Κλείσιμο καρτέλας
panel-tab-switcher-close-both = Κλείσιμο και των δύο
panel-tab-switcher-close-all = Κλείσιμο όλων
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Καρφίτσα

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Έκλεισε { $count } καρτέλα
       *[other] Έκλεισαν { $count } καρτέλες
    }
panel-undo-closed-isolated-tab = Έκλεισε μια απομονωμένη καρτέλα
panel-undo-closed-typed-page = Έκλεισε μια σελίδα όπου είχατε πληκτρολογήσει
panel-undo-closed-split = Έκλεισε ένα Split
panel-undo-deleted-group = Η ομάδα «{ $name }» διαγράφηκε
panel-undo-moved-group-to-favorites = Η ομάδα «{ $name }» μετακινήθηκε στα Αγαπημένα
panel-undo-pinned-group = Η ομάδα «{ $name }» καρφιτσώθηκε
panel-undo-deleted-workspace = Το Workspace «{ $name }» διαγράφηκε

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Μετονομασία Workspace
panel-rename-title-group = Μετονομασία ομάδας
panel-rename-tab-title = Μετονομασία καρτέλας
panel-rename-tab-body = Μια καρτέλα χωρίς όνομα εμφανίζει τον τίτλο της σελίδας της.
panel-rename-split-title = Μετονομασία Split
panel-rename-split-body = Ένα Split χωρίς όνομα εμφανίζει τους τίτλους των σελίδων του.
# The label of a name's text field.
panel-name-field = Όνομα
panel-rename-confirm = Μετονομασία

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Νέο Workspace
panel-new-group-title = Νέα ομάδα
panel-new-feed-title = Νέο Satellite Feed
panel-edit-title-workspace = Επεξεργασία Workspace
panel-edit-title-group = Επεξεργασία ομάδας
panel-edit-title-tab = Επεξεργασία καρτέλας
panel-edit-feed-title = Επεξεργασία Satellite Feed
panel-container-create = Δημιουργία
panel-container-save = Αποθήκευση
panel-container-cancel = Ακύρωση
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Απομόνωση αυτού του Workspace
panel-form-isolate-note = Οι ιστότοποι σε αυτό το Workspace αποκτούν δικές τους συνδέσεις και δεν βλέπουν τις συνδέσεις σας από άλλα Workspace.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Αρχειοθέτηση ανενεργών καρτελών
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Προσθήκη…
panel-form-name-empty = Το όνομα δεν μπορεί να είναι κενό.
panel-edit-agent-color-locked = Τα Workspace πρακτόρων διατηρούν το δικό τους χρώμα.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Χρήση προεπιλογής ({ $choice })
panel-form-colors-overridden = Το { $extension } αντικαθιστά αυτά τα χρώματα. Η διαφάνεια εξακολουθεί να ισχύει.
panel-form-color-overridden = Το { $extension } αντικαθιστά αυτό το χρώμα.
panel-form-look-not-saved = Δεν ήταν δυνατή η αποθήκευση του χρώματος ή του emoji.
panel-form-not-saved = Δεν ήταν δυνατή η αποθήκευση των αλλαγών σας.
panel-delete-workspace-confirm = Διαγραφή Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Χρώμα
panel-color-default = Προεπιλογή του { -brand-short-name }
panel-color-custom = Προσαρμοσμένο χρώμα
panel-color-white = Λευκό
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, σκούρο
panel-color-preset-light = { $color }, ανοιχτό
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Απόχρωση και ένταση
panel-color-wheel-value = απόχρωση { $hue }°, ένταση { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Γωνία διαβάθμισης
panel-color-gradient = Διαβάθμιση
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Αρχή
panel-color-end = Τέλος
panel-color-start-label = Χρώμα αρχής
panel-color-end-label = Χρώμα τέλους
panel-color-add-end = Προσθήκη χρώματος τέλους
panel-color-remove-end = Αφαίρεση χρώματος τέλους
# A slider that makes the color lighter or darker.
panel-color-shade = Τόνος
# The Shade slider's value.
panel-color-shade-dark = Σκούρο { $percent }%
panel-color-shade-light = Ανοιχτό { $percent }%
panel-color-transparency = Διαφάνεια
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Έναρξη από το θέμα σας στο Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Αλλαγή στις Ρυθμίσεις

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = Το { -brand-short-name } δεν είναι ακόμη έτοιμο. Ο φάκελος δεν άλλαξε.
panel-folder-key-not-saved = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει κλειδί συγχρονισμού σε αυτήν τη συσκευή. Ο φάκελος συγχρονισμού δεν άλλαξε.
panel-folder-key-found = Το { -brand-short-name } βρήκε το κλειδί συγχρονισμού σας από προηγούμενη εγκατάσταση. Τα Workspace σας συγχρονίζονται ξανά.
panel-folder-not-found = Το { -brand-short-name } δεν βρίσκει τον φάκελο. Αν ο φάκελος βρίσκεται σε μονάδα δίσκου, συνδέστε τη μονάδα.
panel-folder-not-reached = Το { -brand-short-name } δεν έχει πρόσβαση στον φάκελο. Το { -brand-short-name } θα συγχρονίσει μόλις ο φάκελος γίνει προσβάσιμος.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Έναρξη από την αρχή με νέο κλειδί συγχρονισμού;
panel-start-over-body = Το { -brand-short-name } δημιουργεί νέο κλειδί συγχρονισμού για αυτήν τη συσκευή. Οι άλλες συσκευές σταματούν να συγχρονίζουν μέχρι να προσθέσετε ξανά καθεμία από αυτές. Αν αυτή η συσκευή έχει ακόμη το παλιό κλειδί συγχρονισμού, το { -brand-short-name } διαγράφει τα αρχεία του παλιού κλειδιού από τον φάκελο συγχρονισμού.
panel-start-over-confirm = Έναρξη από την αρχή
panel-restore-not-a-key = Το κείμενο δεν είναι εφεδρικό κλειδί. Ελέγξτε το εφεδρικό κλειδί.
panel-restore-no-folder = Επιλέξτε πρώτα τον φάκελο συγχρονισμού.
panel-restore-unreachable = Το { -brand-short-name } δεν έχει πρόσβαση στον φάκελο συγχρονισμού. Δοκιμάστε ξανά μόλις ο φάκελος συγχρονισμού γίνει προσβάσιμος.
panel-restore-mismatch = Το εφεδρικό κλειδί δεν αντιστοιχεί στα Workspace του φακέλου συγχρονισμού.
panel-restore-done = Τα Workspace σας επαναφέρθηκαν και συγχρονίζονται.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Ένας πράκτορας
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Διαγραφή του Workspace «{ $name }»;
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Θα κλείσει και η { $count } καρτέλα του Workspace.
       *[other] Θα κλείσουν και οι { $count } καρτέλες του Workspace.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Θα κλείσει και η { $count } ομάδα του Workspace.
       *[other] Θα κλείσουν και οι { $count } ομάδες του Workspace.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Απομόνωση του Workspace «{ $name }»;
panel-isolate-workspace-body = Οι ιστότοποι του Workspace δεν θα βλέπουν τις συνδέσεις σας από άλλα Workspace. Κάθε καρτέλα του Workspace ανανεώνεται και θα χρειαστεί να συνδεθείτε ξανά στους ιστοτόπους που χρησιμοποιείτε εδώ.
panel-isolate-workspace-confirm = Απομόνωση Workspace
panel-share-workspace-title = Διακοπή απομόνωσης του Workspace «{ $name }»;
panel-share-workspace-body = Οι καρτέλες του Workspace θα μοιράζονται τις συνδέσεις με τα άλλα σας Workspace. Κάθε καρτέλα του Workspace ανανεώνεται και οι συνδέσεις και τα δεδομένα ιστοτόπων που διατηρούνται μόνο εδώ διαγράφονται.
panel-share-workspace-confirm = Διακοπή απομόνωσης
panel-isolate-tab-title = Απομόνωση αυτής της καρτέλας;
panel-isolate-tab-body = Μια απομονωμένη καρτέλα κρατά τις συνδέσεις της χωριστά από το Workspace.
panel-isolate-tab-confirm = Απομόνωση
# The name of the three choices below.
panel-isolate-tab-sign-ins = Συνδέσεις στο { $site }
panel-isolate-tab-sign-ins-move = Μετακίνηση των συνδέσεων του { $site } στην καρτέλα
panel-isolate-tab-sign-ins-copy = Αντιγραφή των συνδέσεων του { $site } στην καρτέλα
panel-isolate-tab-sign-ins-signed-out = Έναρξη χωρίς σύνδεση στο { $site }
panel-share-tab-title = Διακοπή απομόνωσης αυτής της καρτέλας;
panel-share-tab-body = Η καρτέλα ανανεώνεται με τις συνδέσεις του Workspace σας και το { -brand-short-name } διαγράφει τις δικές της συνδέσεις και τα δεδομένα ιστοτόπων της καρτέλας.
panel-share-tab-confirm = Διακοπή απομόνωσης

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Μετακίνηση αυτής της καρτέλας στο «{ $name }»;
       *[other] Μετακίνηση { $count } καρτελών στο «{ $name }»;
    }
panel-move-across-confirm =
    { $count ->
        [one] Μετακίνηση
       *[other] Μετακίνηση καρτελών
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] Το «{ $name }» είναι απομονωμένο Workspace, όπου οι ιστότοποι δεν βλέπουν τις συνδέσεις από τα άλλα σας Workspace. Η καρτέλα ανανεώνεται στο «{ $name }» και ίσως χρειαστεί να συνδεθείτε ξανά.
       *[other] Το «{ $name }» είναι απομονωμένο Workspace, όπου οι ιστότοποι δεν βλέπουν τις συνδέσεις από τα άλλα σας Workspace. Οι καρτέλες ανανεώνονται στο «{ $name }» και ίσως χρειαστεί να συνδεθείτε ξανά.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Αυτή η καρτέλα φεύγει από ένα απομονωμένο Workspace και ανανεώνεται στο «{ $name }» με τις δικές σας συνδέσεις. Ίσως χρειαστεί να συνδεθείτε ξανά.
       *[other] Οι { $count } καρτέλες φεύγουν από ένα απομονωμένο Workspace και ανανεώνονται στο «{ $name }» με τις δικές σας συνδέσεις. Ίσως χρειαστεί να συνδεθείτε ξανά.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Αυτή η καρτέλα ανανεώνεται στο «{ $name }», που έχει ξεχωριστές συνδέσεις. Ίσως χρειαστεί να συνδεθείτε ξανά.
       *[other] Οι { $count } καρτέλες ανανεώνονται στο «{ $name }», που έχει ξεχωριστές συνδέσεις. Ίσως χρειαστεί να συνδεθείτε ξανά.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Παράδοση αυτής της καρτέλας στο { $agent };
       *[other] Παράδοση { $count } καρτελών στο { $agent };
    }
panel-hand-over-body =
    { $count ->
        [one] Το { $agent } μπορεί να διαβάζει την καρτέλα και να ενεργεί σε αυτήν.
       *[other] Το { $agent } μπορεί να διαβάζει τις καρτέλες και να ενεργεί σε αυτές.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Η καρτέλα διατηρεί τις συνδέσεις σας, οπότε το { $agent } μπορεί να τις χρησιμοποιήσει.
       *[other] Οι καρτέλες διατηρούν τις συνδέσεις σας, οπότε το { $agent } μπορεί να τις χρησιμοποιήσει.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Η καρτέλα ανανεώνεται σε Workspace με ξεχωριστές συνδέσεις, οπότε το { $agent } δεν μπορεί να χρησιμοποιήσει τις δικές σας.
       *[other] Οι καρτέλες ανανεώνονται σε Workspace με ξεχωριστές συνδέσεις, οπότε το { $agent } δεν μπορεί να χρησιμοποιήσει τις δικές σας.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Η καρτέλα ανανεώνεται με τις συνδέσεις σας, οπότε το { $agent } μπορεί να τις χρησιμοποιήσει.
       *[other] Οι καρτέλες ανανεώνονται με τις συνδέσεις σας, οπότε το { $agent } μπορεί να τις χρησιμοποιήσει.
    }
panel-hand-over-confirm = Παράδοση
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Να συμπεριληφθούν οι σελίδες που επισκεφθήκατε νωρίτερα σε αυτήν την καρτέλα
       *[other] Να συμπεριληφθούν οι σελίδες που επισκεφθήκατε νωρίτερα σε αυτές τις καρτέλες
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Να μπορεί το { $agent } να διαβάζει και να προσθέτει σημειώσεις Markup στον ιστότοπο αυτής της σελίδας
       *[other] Να μπορεί το { $agent } να διαβάζει και να προσθέτει σημειώσεις Markup στους ιστοτόπους αυτών των σελίδων
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Διαγραφή της ομάδας «{ $name }»;
panel-delete-group-body-tabs =
    { $count ->
        [one] Διατηρήστε ή κλείστε την καρτέλα που περιέχει.
       *[other] Διατηρήστε ή κλείστε τις { $count } καρτέλες που περιέχει.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Διατήρηση καρτέλας
       *[other] Διατήρηση καρτελών
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Κλείσιμο καρτέλας
       *[other] Κλείσιμο καρτελών
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Διατηρήστε ή διαγράψτε την ομάδα που περιέχει.
       *[other] Διατηρήστε ή διαγράψτε τις { $count } ομάδες που περιέχει.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Διατήρηση ομάδας
       *[other] Διατήρηση ομάδων
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Διαγραφή ομάδας
       *[other] Διαγραφή ομάδων
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Διατηρήστε ή διαγράψτε τη { $tabs } καρτέλα και τη { $groups } ομάδα που περιέχει.
               *[other] Διατηρήστε ή διαγράψτε τη { $tabs } καρτέλα και τις { $groups } ομάδες που περιέχει.
            }
       *[other]
            { $groups ->
                [one] Διατηρήστε ή διαγράψτε τις { $tabs } καρτέλες και τη { $groups } ομάδα που περιέχει.
               *[other] Διατηρήστε ή διαγράψτε τις { $tabs } καρτέλες και τις { $groups } ομάδες που περιέχει.
            }
    }
panel-delete-group-keep-all = Διατήρηση όλων
panel-delete-group-delete-all = Διαγραφή όλων

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Αυτή η συσκευή συγχρονίζει με τις άλλες σας συσκευές.
panel-pairing-failed =
    { $verb ->
        [Setup] Η ρύθμιση απέτυχε: { $reason }
        [Restore] Η επαναφορά απέτυχε: { $reason }
       *[Join] Η σύνδεση απέτυχε: { $reason }
    }
panel-pairing-reason-folder = Το { -brand-short-name } δεν έχει πρόσβαση στον φάκελο συγχρονισμού σας.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] Το { -brand-short-name } χρειάζεται πρόσβαση στην Κλειδοθήκη.
        [win] Το { -brand-short-name } χρειάζεται πρόσβαση στη Διαχείριση διαπιστευτηρίων των Windows.
       *[other] Το { -brand-short-name } χρειάζεται την κλειδοθήκη σας.
    }
panel-pairing-reason-key-sealed = Το { -brand-short-name } δεν μπορεί να ξεκλειδώσει το αποθηκευμένο κλειδί συγχρονισμού σε αυτήν τη συσκευή.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = επιλέξτε πρώτα έναν φάκελο συγχρονισμού.
panel-pairing-reason-own-unreadable = Το { -brand-short-name } δεν μπορεί να διαβάσει τα Workspace αυτής της συσκευής.
panel-pairing-try-again = Δοκιμή ξανά
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Παραχώρηση πρόσβασης
panel-pairing-send-report = Αποστολή αναφοράς…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Τα αρχεία του φακέλου συγχρονισμού σας είναι πολύ μεγάλα για συγχρονισμό.
panel-synced-never = Δεν έχει γίνει ακόμη συγχρονισμός
panel-synced-now = Συγχρονίστηκε μόλις τώρα
panel-synced-minutes =
    { $count ->
        [one] Συγχρονίστηκε πριν από { $count } λεπτό
       *[other] Συγχρονίστηκε πριν από { $count } λεπτά
    }
panel-synced-hours =
    { $count ->
        [one] Συγχρονίστηκε πριν από { $count } ώρα
       *[other] Συγχρονίστηκε πριν από { $count } ώρες
    }
panel-synced-days =
    { $count ->
        [one] Συγχρονίστηκε πριν από { $count } ημέρα
       *[other] Συγχρονίστηκε πριν από { $count } ημέρες
    }
panel-last-synced-now = Τελευταίος συγχρονισμός μόλις τώρα
panel-last-synced-minutes =
    { $count ->
        [one] Τελευταίος συγχρονισμός πριν από { $count } λεπτό
       *[other] Τελευταίος συγχρονισμός πριν από { $count } λεπτά
    }
panel-last-synced-hours =
    { $count ->
        [one] Τελευταίος συγχρονισμός πριν από { $count } ώρα
       *[other] Τελευταίος συγχρονισμός πριν από { $count } ώρες
    }
panel-last-synced-days =
    { $count ->
        [one] Τελευταίος συγχρονισμός πριν από { $count } ημέρα
       *[other] Τελευταίος συγχρονισμός πριν από { $count } ημέρες
    }
panel-sync-syncing = Συγχρονισμός…
panel-sync-private-window = Οι καρτέλες των ιδιωτικών παραθύρων δεν αποθηκεύονται ούτε συγχρονίζονται.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Οι καρτέλες των αυτοματοποιημένων παραθύρων δεν αποθηκεύονται ούτε συγχρονίζονται.
# The footer has room for a few words.
panel-sync-footer-stopped = Ο συγχρονισμός σταμάτησε
panel-sync-footer-unreachable = Ο φάκελος συγχρονισμού δεν είναι προσβάσιμος
panel-sync-footer-check-devices = Ελέγξτε τις συσκευές σας
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Κλείσιμο
panel-sync-off-title = Ο συγχρονισμός είναι ανενεργός
panel-sync-stopped-title = Ο συγχρονισμός σταμάτησε
panel-sync-joining-title = Αναμονή για το κλειδί συγχρονισμού
panel-sync-folder-missing-title = Το { $name } δεν βρέθηκε
panel-sync-folder-missing-title-unnamed = Ο φάκελος συγχρονισμού δεν βρέθηκε
panel-sync-folder-gone-title = Τα αρχεία του { -brand-short-name } λείπουν από το { $name }
panel-sync-folder-gone-title-unnamed = Τα αρχεία του { -brand-short-name } λείπουν από τον φάκελο συγχρονισμού
panel-sync-folder-denied-title = Δεν υπάρχει πρόσβαση στον φάκελο συγχρονισμού
panel-sync-folder-sign-in-title = Αδυναμία σύνδεσης στον φάκελο συγχρονισμού
panel-sync-unpaired-title = Άλλη συσκευή χρησιμοποιεί το { $name }
panel-sync-unpaired-title-unnamed = Άλλη συσκευή χρησιμοποιεί τον φάκελο συγχρονισμού
panel-sync-newer-title = Αδυναμία συγχρονισμού με άλλη συσκευή
panel-sync-newer-own-title = Αδυναμία συγχρονισμού αυτής της συσκευής
panel-sync-clock-ahead-title = Το ρολόι της συσκευής «{ $device }» πηγαίνει μπροστά
panel-sync-clocks-title = Ελέγξτε τα ρολόγια των συσκευών σας
panel-sync-key-unreadable-title = Ο συγχρονισμός χρειάζεται πρόσβαση
panel-sync-offline-title = Το { $name } δεν είναι προσβάσιμο
panel-sync-offline-title-unnamed = Ο φάκελος συγχρονισμού δεν είναι προσβάσιμος
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Το βοηθητικό πρόγραμμα συγχρονισμού του { -brand-short-name } δεν αποκρίνεται

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Δεν μπορείτε να αλλάξετε τις ρυθμίσεις συγχρονισμού όσο κάθε ανοικτό παράθυρο είναι ιδιωτικό
panel-sync-not-ready-title = Οι ρυθμίσεις συγχρονισμού εμφανίζονται μόλις το { -brand-short-name } ανοίξει ένα παράθυρο
# Shown while a sync folder the user chose is set up.
panel-sync-working = Ρύθμιση συγχρονισμού με το { $name }…
panel-sync-no-folder-detail = Τα Workspace σας βρίσκονται μόνο σε αυτήν τη συσκευή. Για συγχρονισμό, επιλέξτε έναν φάκελο στον οποίο έχει πρόσβαση κάθε συσκευή.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Τα Workspace σας παραμένουν σε αυτήν τη συσκευή. Το { -brand-short-name } θα συγχρονίσει ξανά μόλις το { $name } γίνει προσβάσιμο.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Τα Workspace σας παραμένουν σε αυτήν τη συσκευή. Το { -brand-short-name } θα συγχρονίσει μόλις το { $name } γίνει προσβάσιμο.
panel-sync-helper-detail = Τα Workspace σας παραμένουν σε αυτήν τη συσκευή όσο το { -brand-short-name } συνεχίζει να προσπαθεί.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Συνδέστε τη μονάδα δίσκου που περιέχει το { $name } ή επιλέξτε «Αλλαγή…» για να επιλέξετε το { $name } στη νέα του θέση.
panel-sync-folder-gone-detail = Αν μετακινήσατε το { $name }, επιλέξτε τον φάκελο στη νέα του θέση. Διαφορετικά, ρυθμίστε ξανά το { $name }.
panel-sync-folder-denied-page-title = Το { -brand-short-name } δεν μπορεί να ανοίξει το { $name }
panel-sync-folder-denied-detail = Το { -brand-short-name } χρειάζεται δικαίωμα ανάγνωσης και εγγραφής στο { $name }.
panel-sync-sign-in-cloud-title = Συνδεθείτε ξανά στο { $service }
panel-sync-sign-in-cloud-detail = Το { $service } σταμάτησε να δέχεται τη σύνδεση του { -brand-short-name }. Αυτή η συσκευή δεν μπορεί να συγχρονίσει μέχρι να συνδεθείτε ξανά στο { $service }.
panel-sync-sign-in-server-title = Ο διακομιστής { $server } δεν δέχτηκε τη σύνδεση
panel-sync-sign-in-server-detail = Ελέγξτε το όνομα χρήστη και τον κωδικό πρόσβασης για τον διακομιστή { $server }.
panel-sync-too-large-detail = Τα αρχεία στο { $name } είναι πολύ μεγάλα για συγχρονισμό. Επιλέξτε άλλον φάκελο.
panel-sync-key-gone-title = Ο συγχρονισμός είναι ανενεργός σε αυτήν τη συσκευή
panel-sync-key-gone-detail = Αυτή η συσκευή δεν έχει κλειδί συγχρονισμού για τα Workspace στο { $name }. Τα Workspace σας είναι ασφαλή σε αυτήν τη συσκευή.
panel-sync-key-sealed-title = Το { -brand-short-name } δεν μπορεί να ξεκλειδώσει το αποθηκευμένο κλειδί συγχρονισμού σε αυτήν τη συσκευή
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Το στοιχείο της Κλειδοθήκης που ανοίγει όσα αποθήκευσε το { -brand-short-name } σε αυτήν τη συσκευή λείπει ή ανήκει σε άλλο αντίγραφο του { -brand-short-name }, οπότε ο συγχρονισμός είναι ανενεργός σε αυτήν τη συσκευή.
        [win] Το στοιχείο της Διαχείρισης διαπιστευτηρίων των Windows που ανοίγει όσα αποθήκευσε το { -brand-short-name } σε αυτήν τη συσκευή λείπει ή ανήκει σε άλλο αντίγραφο του { -brand-short-name }, οπότε ο συγχρονισμός είναι ανενεργός σε αυτήν τη συσκευή.
       *[other] Το στοιχείο της κλειδοθήκης που ανοίγει όσα αποθήκευσε το { -brand-short-name } σε αυτήν τη συσκευή λείπει ή ανήκει σε άλλο αντίγραφο του { -brand-short-name }, οπότε ο συγχρονισμός είναι ανενεργός σε αυτήν τη συσκευή.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Ο συγχρονισμός χρειάζεται πρόσβαση στην Κλειδοθήκη
        [win] Ο συγχρονισμός χρειάζεται πρόσβαση στη Διαχείριση διαπιστευτηρίων
       *[other] Ο συγχρονισμός χρειάζεται την κλειδοθήκη
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Επιλέξτε «Να επιτρέπεται πάντα» όταν ρωτήσει το macOS.
        [win] Δοκιμάστε ξανά ή επανεκκινήστε αυτήν τη συσκευή.
       *[other] Ξεκλειδώστε την κλειδοθήκη όταν σας ζητηθεί.
    }
panel-sync-joining-detail = Αυτή η συσκευή χρειάζεται το κλειδί συγχρονισμού για το { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Η άλλη συσκευή έχει διαφορετικό κλειδί συγχρονισμού. Στην άλλη συσκευή, μεταβείτε στις Ρυθμίσεις › Συγχρονισμός και συσκευές › Προσθήκη συσκευής. Έπειτα, εισαγάγετε τον κωδικό σε αυτήν τη συσκευή.
panel-sync-newer-device-detail = Η συσκευή «{ $device }» εκτελεί νεότερη έκδοση του { -brand-short-name }, οπότε αυτή η συσκευή δεν μπορεί να συγχρονίσει με τη συσκευή «{ $device }». Ενημερώστε το { -brand-short-name } σε αυτήν τη συσκευή.
panel-sync-newer-devices-detail = Οι συσκευές { $devices } εκτελούν νεότερη έκδοση του { -brand-short-name }, οπότε αυτή η συσκευή δεν μπορεί να συγχρονίσει με τη νεότερη έκδοση. Ενημερώστε το { -brand-short-name } σε αυτήν τη συσκευή.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Μια άλλη συσκευή εκτελεί νεότερη έκδοση του { -brand-short-name }, οπότε αυτή η συσκευή δεν μπορεί να συγχρονίσει με τη νεότερη έκδοση. Ενημερώστε το { -brand-short-name } σε αυτήν τη συσκευή.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Μια νεότερη έκδοση του { -brand-short-name } αποθήκευσε τα Workspace σε αυτήν τη συσκευή. Ενημερώστε το { -brand-short-name } σε αυτήν τη συσκευή για να συνεχιστεί ο συγχρονισμός.
panel-sync-clock-ahead-detail = Στη συσκευή «{ $device }», ορίστε τη σωστή ώρα.
panel-sync-clocks-detail = Σε καθεμία από τις συσκευές σας, ελέγξτε ότι το ρολόι δείχνει τη σωστή ώρα.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Εμφάνιση λεπτομερειών
panel-sync-now = Συγχρονισμός τώρα
panel-sync-try-again = Δοκιμή ξανά
panel-sync-enter-code = Εισαγωγή κωδικού…
panel-sync-restore = Επαναφορά από αντίγραφο ασφαλείας…
panel-sync-choose-folder = Επιλογή φακέλου…
panel-sync-choose-another = Επιλογή άλλου φακέλου…
panel-sync-set-up-again = Ρύθμιση του φακέλου ξανά
panel-sync-sign-in-cloud-action = Σύνδεση στο { $service }…
panel-sync-edit-connection = Επεξεργασία σύνδεσης…
panel-sync-start-over = Έναρξη από την αρχή με νέο κλειδί συγχρονισμού…
panel-sync-dismiss = Κλείσιμο
panel-sync-check-updates = Έλεγχος για ενημερώσεις…
panel-sync-stop-label = Διακοπή συγχρονισμού
panel-sync-stop-title = Διακοπή συγχρονισμού με το { $name };
panel-sync-stop-body = Τα Workspace σας παραμένουν σε αυτήν τη συσκευή. Αυτή η συσκευή σταματά να συγχρονίζει μέχρι να επιλέξετε ξανά φάκελο συγχρονισμού.
panel-sync-stop-body-server = Τα Workspace σας παραμένουν σε αυτήν τη συσκευή. Αυτή η συσκευή σταματά να συγχρονίζει μέχρι να επιλέξετε ξανά φάκελο συγχρονισμού. Το { -brand-short-name } διαγράφει επίσης τα στοιχεία σύνδεσης για τον διακομιστή { $server }.
panel-sync-stop-body-cloud = Τα Workspace σας παραμένουν σε αυτήν τη συσκευή. Αυτή η συσκευή σταματά να συγχρονίζει μέχρι να επιλέξετε ξανά φάκελο συγχρονισμού. Το { -brand-short-name } διαγράφει επίσης τη σύνδεση στο { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Ο δίσκος σας είναι γεμάτος.
panel-local-cause-denied = Το { -brand-short-name } δεν έχει δικαίωμα αποθήκευσης στο προφίλ του.
panel-local-cause-disk = Υπάρχει πρόβλημα με τον δίσκο σας.
