# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Νέο παράθυρο Peek
menubar-launcher = Launcher…
menubar-restore-backup = Επαναφορά των Workspace από αντίγραφο ασφαλείας…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Είσοδος σε Zero-G
menubar-exit-zero-g = Έξοδος από Zero-G
menubar-card = Η Κάρτα { -brand-short-name } σας
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = Νέο Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Απόκρυψη πλαισίου Workspace
menubar-show-panel = Εμφάνιση πλαισίου Workspace
menubar-previous-workspace = Προηγούμενο Workspace
menubar-next-workspace = Επόμενο Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Αγαπημένα
menubar-favorites-accesskey = π
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Προσθήκη στα Αγαπημένα
menubar-remove-from-favorites = Αφαίρεση από τα Αγαπημένα
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Αρχειοθετημένες καρτέλες
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Καρτέλα
menubar-tab-accesskey = Κ
menubar-reopen-last-closed-tab = Επαναφορά τελευταίας κλειστής καρτέλας
menubar-copy-address = Αντιγραφή διεύθυνσης
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Αντιγραφή καθαρής διεύθυνσης
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Έναρξη Markup
menubar-exit-markup = Τερματισμός Markup
menubar-take-screenshot = Λήψη στιγμιότυπου
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Επεκτάσεις
menubar-extensions-accesskey = Ε
menubar-battery-saver = Εξοικονόμηση μπαταρίας
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Τεκμηρίωση του { -brand-short-name }
menubar-documentation-accesskey = Τ
menubar-send-feedback = Αποστολή σχολίων…
menubar-reddit = Το { -brand-short-name } στο Reddit
menubar-bluesky = Το { -brand-short-name } στο Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Περισσότερα μενού

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Γραμμή εργαλείων
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Καρφιτσωμένες επεκτάσεις
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Εμφάνιση ή απόκρυψη των Workspace
# The mark a private window shows.
toolbar-private-badge = Ιδιωτικό
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Συσκευές
toolbar-media = Βίντεο και ήχος
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Ρυθμίσεις ιστοτόπου
toolbar-translate = Μετάφραση
toolbar-reader-view = Προβολή ανάγνωσης
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Άνοιγμα προβολής ανάγνωσης
toolbar-reader-view-close = Κλείσιμο προβολής ανάγνωσης
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Αγαπημένο
toolbar-favorite-add = Προσθήκη στα Αγαπημένα
toolbar-favorite-remove = Αφαίρεση από τα Αγαπημένα
toolbar-split-view = Προβολή Split
toolbar-battery-saver = Εξοικονόμηση μπαταρίας
toolbar-history = Ιστορικό
toolbar-downloads = Λήψεις
toolbar-notices = Μηνύματα
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Περισσότερα εργαλεία

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Παράθυρο
toolbar-set-navigation = Πλοήγηση
toolbar-set-private-window = Ιδιωτικό παράθυρο
toolbar-set-privacy = Απόρρητο και ασφάλεια
toolbar-set-address = Διεύθυνση
toolbar-set-site-controls = Στοιχεία ελέγχου ιστοτόπου
toolbar-set-page = Σελίδα
toolbar-set-more-tools = Περισσότερα εργαλεία
toolbar-set-battery-saver = Εξοικονόμηση μπαταρίας
toolbar-set-extensions = Επεκτάσεις
toolbar-set-split-view = Προβολή Split
toolbar-set-records = Λήψεις και ιστορικό

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (μόνο σε ιστοτόπους)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: ενεργό. Κάντε κλικ για να απενεργοποιήσετε το JavaScript για αυτόν τον ιστότοπο και να ανανεώσετε τη σελίδα.
       *[off] JavaScript: ανενεργό. Κάντε κλικ για να ενεργοποιήσετε το JavaScript για αυτόν τον ιστότοπο και να ανανεώσετε τη σελίδα.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: ενεργό. Κάντε κλικ για να απενεργοποιήσετε το JavaScript για το { $host } και να ανανεώσετε τη σελίδα.
       *[off] JavaScript: ανενεργό. Κάντε κλικ για να ενεργοποιήσετε το JavaScript για το { $host } και να ανανεώσετε τη σελίδα.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: ενεργό για αυτόν τον ιστότοπο βάσει του κανόνα σας. Κάντε κλικ για να απενεργοποιήσετε το JavaScript και να ανανεώσετε τη σελίδα.
       *[off] JavaScript: ανενεργό για αυτόν τον ιστότοπο βάσει του κανόνα σας. Κάντε κλικ για να ενεργοποιήσετε το JavaScript και να ανανεώσετε τη σελίδα.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: ενεργό για το { $host } βάσει του κανόνα σας. Κάντε κλικ για να απενεργοποιήσετε το JavaScript και να ανανεώσετε τη σελίδα.
       *[off] JavaScript: ανενεργό για το { $host } βάσει του κανόνα σας. Κάντε κλικ για να ενεργοποιήσετε το JavaScript και να ανανεώσετε τη σελίδα.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: ενεργό (δεν αλλάζει σε ιδιωτικό παράθυρο)
       *[off] JavaScript: ανενεργό (δεν αλλάζει σε ιδιωτικό παράθυρο)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: ενεργό για αυτόν τον ιστότοπο βάσει του κανόνα σας (δεν αλλάζει σε ιδιωτικό παράθυρο)
       *[off] JavaScript: ανενεργό για αυτόν τον ιστότοπο βάσει του κανόνα σας (δεν αλλάζει σε ιδιωτικό παράθυρο)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: ενεργό για το { $host } βάσει του κανόνα σας (δεν αλλάζει σε ιδιωτικό παράθυρο)
       *[off] JavaScript: ανενεργό για το { $host } βάσει του κανόνα σας (δεν αλλάζει σε ιδιωτικό παράθυρο)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Εμφάνιση πλαισίου Workspace
toolbar-show-panel-named = Εμφάνιση πλαισίου Workspace, { $name }
toolbar-devices-in-use = Σε χρήση: { $devices }. Κάντε κλικ για να εμφανιστεί το πλαίσιο Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] κάμερα
        [microphone] μικρόφωνο
        [screen] οθόνη
        [xr] σετ κεφαλής VR
       *[serial] σειριακή συσκευή
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] κάμερα
        [microphone] μικρόφωνο
        [screen] οθόνη
        [xr] σετ κεφαλής VR
       *[serial] σειριακή συσκευή
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Πλαίσιο Workspace
shortcuts-group-favorites = Αγαπημένα
shortcuts-group-pins = Καρφίτσες
shortcuts-group-links = Σύνδεσμοι

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Εμφάνιση ή απόκρυψη του πλαισίου Workspace
shortcuts-previous-workspace = Προηγούμενο Workspace
shortcuts-next-workspace = Επόμενο Workspace
shortcuts-new-workspace = Νέο Workspace
shortcuts-move-between-areas = Μετακίνηση μεταξύ της γραμμής διευθύνσεων, του πλαισίου Workspace και της σελίδας
shortcuts-next-row = Επόμενη γραμμή
shortcuts-previous-row = Προηγούμενη γραμμή
shortcuts-first-row = Πρώτη γραμμή
shortcuts-last-row = Τελευταία γραμμή
shortcuts-extend-down = Επέκταση της επιλογής προς τα κάτω
shortcuts-extend-up = Επέκταση της επιλογής προς τα επάνω
shortcuts-toggle-selected = Επιλογή ή αποεπιλογή της γραμμής
shortcuts-clear-selection = Απαλοιφή της επιλογής
shortcuts-go-to-row-by-name = Μετάβαση σε γραμμή με βάση το όνομά της
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Πληκτρολογήστε τα πρώτα γράμματα του ονόματος
shortcuts-open-group = Άνοιγμα ομάδας
shortcuts-close-group = Κλείσιμο ομάδας ή μετάβαση στην ομάδα της γραμμής
shortcuts-activate-row = Εμφάνιση της καρτέλας ή άνοιγμα ή κλείσιμο της ομάδας
shortcuts-rename = Μετονομασία
shortcuts-close-row = Κλείσιμο της καρτέλας ή διαγραφή της ομάδας
shortcuts-move-up = Μετακίνηση επάνω
shortcuts-move-down = Μετακίνηση κάτω
shortcuts-move-into-group = Μετακίνηση μέσα στην ομάδα από πάνω
shortcuts-move-out-of-group = Μετακίνηση έξω από την ομάδα
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Επόμενο τμήμα του Split
shortcuts-previous-pane = Προηγούμενο τμήμα του Split
shortcuts-move-pane-left = Μετακίνηση του τμήματος αριστερά μέσα στο Split
shortcuts-move-pane-right = Μετακίνηση του τμήματος δεξιά μέσα στο Split
shortcuts-row-menu = Άνοιγμα του μενού της γραμμής
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Διεύρυνση ή στένεμα του πλαισίου Workspace, στην άκρη του

## Favorites' shortcuts

shortcuts-favorite-menu = Άνοιγμα του μενού ενός αγαπημένου, στο μενού Αγαπημένων
shortcuts-move-between-favorites = Μετακίνηση μεταξύ αγαπημένων στην αρχική σελίδα
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Πλήκτρα βέλους
shortcuts-move-favorite-left = Μετακίνηση αγαπημένου αριστερά στην αρχική σελίδα
shortcuts-move-favorite-right = Μετακίνηση αγαπημένου δεξιά στην αρχική σελίδα
shortcuts-add-favorite = Προσθήκη της σελίδας στα Αγαπημένα
shortcuts-manage-favorites = Διαχείριση Αγαπημένων

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Μετάβαση στην καρφίτσα { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Άνοιγμα συνδέσμου σε Quick Peek
shortcuts-toggle-history = Εμφάνιση ή απόκρυψη ιστορικού
shortcuts-show-history = Εμφάνιση ιστορικού
shortcuts-full-screen = Πλήρης οθόνη
shortcuts-reader-view = Προβολή ανάγνωσης
shortcuts-search-web = Αναζήτηση στον ιστό
shortcuts-split-tab = Διαχωρισμός της καρτέλας ή προσθήκη τμήματος στο Split της
shortcuts-separate-split = Διάλυση του Split
shortcuts-toggle-markup = Έναρξη ή τερματισμός Markup
shortcuts-copy-clean-address = Αντιγραφή της διεύθυνσης της σελίδας χωρίς παραμέτρους καταγραφής
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } ή { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Αναίρεση
favorites-menu-redo = Επανάληψη
favorites-menu-open = Άνοιγμα
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Άνοιγμα σε
favorites-menu-open-window = Άνοιγμα σε νέο παράθυρο
favorites-menu-open-private = Άνοιγμα σε ιδιωτικό παράθυρο
# Opens every favorite in a folder.
favorites-menu-open-all = Άνοιγμα όλων
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Καρφίτσωμα
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Μετακίνηση στα Αγαπημένα
favorites-menu-pin-here = Καρφίτσωμα σε αυτό το Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Εμφάνιση σε
favorites-menu-rename = Μετονομασία
favorites-menu-edit-address = Επεξεργασία διεύθυνσης
favorites-menu-delete = Διαγραφή
favorites-menu-cut = Αποκοπή
favorites-menu-copy = Αντιγραφή
favorites-menu-paste = Επικόλληση
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Μετακίνηση σε
favorites-menu-move-up = Μετακίνηση επάνω
favorites-menu-move-down = Μετακίνηση κάτω
favorites-menu-move-left = Μετακίνηση αριστερά
favorites-menu-move-right = Μετακίνηση δεξιά
favorites-menu-sort-by-name = Ταξινόμηση κατά όνομα
favorites-menu-new-folder = Νέος φάκελος
favorites-menu-new-separator = Νέο διαχωριστικό
favorites-menu-export = Εξαγωγή…
favorites-menu-manage = Διαχείριση Αγαπημένων…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Μετονομασία…
favorites-menu-edit-address-dialog = Επεξεργασία διεύθυνσης…
favorites-menu-new-folder-dialog = Νέος φάκελος…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Μόνο σε αυτήν τη συσκευή
# The folder that holds every favorite.
favorites-menu-root-folder = Αγαπημένα
favorites-menu-untitled-folder = Φάκελος χωρίς τίτλο
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = στον φάκελο «{ $folder }»

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Άνοιγμα { $count } καρτέλας;
       *[other] Άνοιγμα { $count } καρτελών;
    }
favorites-menu-open-tabs-body = Το άνοιγμα τόσο πολλών ταυτόχρονα μπορεί να επιβραδύνει το { -brand-short-name }.
favorites-menu-open-tabs-warn = Προειδοποίηση όταν το άνοιγμα πολλών καρτελών μπορεί να επιβραδύνει το { -brand-short-name }
favorites-menu-open-tabs-confirm = Άνοιγμα καρτελών

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Μετονομασία αγαπημένου
favorites-menu-rename-folder-title = Μετονομασία φακέλου
favorites-menu-rename-pin-title = Μετονομασία καρφίτσας
favorites-menu-rename-pin-folder-title = Μετονομασία φακέλου καρφιτσών
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Όνομα
favorites-menu-rename-confirm = Μετονομασία
favorites-menu-edit-address-title = Επεξεργασία διεύθυνσης
# The label of the field for a favorite's address.
favorites-menu-address-field = Διεύθυνση
favorites-menu-address-invalid = Αυτή δεν είναι διεύθυνση που μπορεί να ανοίξει το { -brand-short-name }.
favorites-menu-edit-address-confirm = Αποθήκευση
favorites-menu-delete-folder-title = Διαγραφή του φακέλου «{ $name }»;
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Ο φάκελος περιέχει { $count } αγαπημένο. Η «Αναίρεση» σε αυτό το μενού επαναφέρει το αγαπημένο.
       *[other] Ο φάκελος περιέχει { $count } αγαπημένα. Η «Αναίρεση» σε αυτό το μενού επαναφέρει τα αγαπημένα.
    }
favorites-menu-delete-folder-confirm = Διαγραφή φακέλου
favorites-menu-new-folder-title = Νέος φάκελος
favorites-menu-new-pin-folder-title = Δημιουργία φακέλου καρφιτσών
favorites-menu-new-folder-confirm = Δημιουργία

## Manage Favorites

favorites-menu-editor-empty = Δεν έχετε προσθέσει Αγαπημένα.
favorites-menu-editor-no-matches = Κανένα αγαπημένο δεν ταιριάζει με την αναζήτησή σας.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Νέος φάκελος
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Άνοιγμα
favorites-menu-editor-key-rename = Μετονομασία
favorites-menu-editor-key-delete = Διαγραφή
favorites-menu-editor-key-move = Μετακίνηση
favorites-menu-editor-key-undo = Αναίρεση
favorites-menu-editor-key-close = Κλείσιμο
# The dialog's title.
favorites-menu-editor-title = Διαχείριση Αγαπημένων
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Αναζήτηση στα Αγαπημένα
    .aria-label = Αναζήτηση στα Αγαπημένα
# The button that makes a folder.
favorites-menu-editor-new-folder = Νέος φάκελος
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Όνομα
favorites-menu-editor-column-address = Διεύθυνση
favorites-menu-editor-column-folder = Φάκελος
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Αγαπημένα
favorites-menu-editor-done = Τέλος

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Διαγράφηκε { $favorites } αγαπημένο
       *[other] Διαγράφηκαν { $favorites } αγαπημένα
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Διαγράφηκε { $folders } φάκελος
       *[other] Διαγράφηκαν { $folders } φάκελοι
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Διαγράφηκε { $separators } διαχωριστικό
       *[other] Διαγράφηκαν { $separators } διαχωριστικά
    }
favorites-menu-editor-deleted-favorite-folder =
    Διαγράφηκαν { $favorites ->
        [one] { $favorites } αγαπημένο
       *[other] { $favorites } αγαπημένα
    } και { $folders ->
        [one] { $folders } φάκελος
       *[other] { $folders } φάκελοι
    }
favorites-menu-editor-deleted-favorite-separator =
    Διαγράφηκαν { $favorites ->
        [one] { $favorites } αγαπημένο
       *[other] { $favorites } αγαπημένα
    } και { $separators ->
        [one] { $separators } διαχωριστικό
       *[other] { $separators } διαχωριστικά
    }
favorites-menu-editor-deleted-folder-separator =
    Διαγράφηκαν { $folders ->
        [one] { $folders } φάκελος
       *[other] { $folders } φάκελοι
    } και { $separators ->
        [one] { $separators } διαχωριστικό
       *[other] { $separators } διαχωριστικά
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Διαγράφηκαν { $favorites ->
        [one] { $favorites } αγαπημένο
       *[other] { $favorites } αγαπημένα
    }, { $folders ->
        [one] { $folders } φάκελος
       *[other] { $folders } φάκελοι
    } και { $separators ->
        [one] { $separators } διαχωριστικό
       *[other] { $separators } διαχωριστικά
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Ενεργή στο
extensions-menu-enabled-on-site = Ενεργή στο { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Καρφίτσωμα στη γραμμή εργαλείων
extensions-menu-unpin = Ξεκαρφίτσωμα από τη γραμμή εργαλείων
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Καρφίτσωμα στη γραμμή εργαλείων
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Καρφίτσωμα στη γραμμή εργαλείων σε
extensions-menu-select-all = Επιλογή όλων
extensions-menu-deselect-all = Αποεπιλογή όλων
extensions-menu-view-in-sidebar = Προβολή στην πλαϊνή γραμμή
extensions-menu-manage = Διαχείριση επέκτασης
extensions-menu-disable = Απενεργοποίηση επέκτασης…
extensions-menu-remove = Αφαίρεση επέκτασης
extensions-menu-disable-title = Απενεργοποίηση του { $name };
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = Το { $name } θα φύγει από το μενού επεκτάσεων και δεν θα λειτουργεί σε κανέναν ιστότοπο. Μπορείτε να ενεργοποιήσετε ξανά το { $name } στις Ρυθμίσεις › Επεκτάσεις.
extensions-menu-disable-confirm = Απενεργοποίηση

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Δεν μπορεί να δει ή να αλλάξει τίποτα στο { $site }
extensions-menu-can-one = Μπορεί να { $first }
extensions-menu-can-two = Μπορεί να { $first } και να { $second }
extensions-menu-can-three = Μπορεί να { $first }, να { $second } και να { $third }
extensions-menu-can-four = Μπορεί να { $first }, να { $second }, να { $third } και να { $fourth }
extensions-menu-can-pages = διαβάζει και να αλλάζει σελίδες στο { $site }
extensions-menu-can-requests = βλέπει κάθε σύνδεση που κάνουν οι σελίδες του { $site }
extensions-menu-can-block = βλέπει και να αποκλείει κάθε σύνδεση που κάνουν οι σελίδες του { $site }
extensions-menu-can-cookies = διαβάζει και να αλλάζει τα cookie του { $site }
extensions-menu-can-navigation = βλέπει ποιες σελίδες του { $site } ανοίγετε

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Άνοιγμα συνδέσμου σε Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Άνοιγμα συνδέσμου σε Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Άνοιγμα συνδέσμου σε Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Άνοιγμα συνδέσμου σε απομονωμένη καρτέλα
page-menu-add-link-favorite = Προσθήκη συνδέσμου στα Αγαπημένα
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Έναρξη Markup
page-menu-exit-markup = Τερματισμός Markup

## The Reload button's menu

page-menu-reload = Ανανέωση
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Πλήρης ανανέωση
page-menu-clear-cache-reload = Απαλοιφή προσωρινής μνήμης ιστοτόπου και ανανέωση

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Ιδιωτικό Peek
peek-tag-tooltip = Αυτό το Peek δεν ανήκει σε Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Αυτό το Peek δεν ανήκει σε Workspace και το { -brand-short-name } το μετακινεί στο Ιστορικό › Αρχειοθετημένες καρτέλες αν δεν χρησιμοποιήσετε το Peek για { $time }.
peek-tag-private-tooltip = Αυτό το ιδιωτικό Peek κλείνει όταν κλείσετε το ιδιωτικό παράθυρο από το οποίο το ανοίξατε.
peek-tag-private-tooltip-idle = Αυτό το ιδιωτικό Peek κλείνει όταν κλείσετε το ιδιωτικό παράθυρο από το οποίο το ανοίξατε ή αν δεν χρησιμοποιήσετε το Peek για { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } εβδομάδα
       *[other] { $count } εβδομάδες
    }
peek-idle-days =
    { $count ->
        [one] { $count } ημέρα
       *[other] { $count } ημέρες
    }
peek-idle-hours =
    { $count ->
        [one] { $count } ώρα
       *[other] { $count } ώρες
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } λεπτό
       *[other] { $count } λεπτά
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = τώρα
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Κλείσιμο
peek-switcher-close-named = Κλείσιμο του «{ $title }»
peek-switcher-close-all = Κλείσιμο όλων των Peek

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace «{ $name }»
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace χωρίς τίτλο
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Άνοιγμα στο { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Άνοιγμα στο { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Άνοιγμα σε ιδιωτικό παράθυρο
peek-open-private-label = Άνοιγμα σε: { $name }
peek-open-private-name = Ιδιωτικό παράθυρο
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Άνοιγμα σε άλλο Workspace
peek-open-new-window = Άνοιγμα σε νέο παράθυρο ({ $click })
peek-open-in-new-window = Άνοιγμα στο { $workspace } σε νέο παράθυρο
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Απομονωμένο: οι ιστότοποι εδώ δεν βλέπουν τις συνδέσεις από άλλα Workspace
peek-isolated-hint = Απομονωμένο. Ίσως χρειαστεί να συνδεθείτε ξανά.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Αυτή η σελίδα δεν μπορεί να ανοίξει στο { $workspace }
peek-cant-open-body-signed-in = Αυτό το Peek χρησιμοποιεί τις συνδέσεις άλλου Workspace, οπότε η σελίδα θα έπρεπε να φορτωθεί ξανά στο { $workspace }, και αυτή η σελίδα δεν μπορεί να φορτωθεί με αυτόν τον τρόπο.
peek-cant-open-body-isolated = Το { $workspace } είναι απομονωμένο, οπότε η σελίδα θα έπρεπε να φορτωθεί ξανά στο { $workspace }, και αυτή η σελίδα δεν μπορεί να φορτωθεί με αυτόν τον τρόπο.
peek-cant-open-body-own-sign-ins = Η σελίδα αυτού του Peek έχει δικές της συνδέσεις, οπότε θα έπρεπε να φορτωθεί ξανά στο { $workspace }, και αυτή η σελίδα δεν μπορεί να φορτωθεί με αυτόν τον τρόπο.
peek-cant-open-confirm = OK
peek-reload-title = Άνοιγμα στο { $workspace };
peek-reload-body-signed-in = Αυτό το Peek χρησιμοποιεί τις συνδέσεις άλλου Workspace, οπότε αυτή η σελίδα ανανεώνεται με τις συνδέσεις του { $workspace } και ίσως χρειαστεί να συνδεθείτε ξανά. Η σελίδα χάνει το ιστορικό «Πίσω» και ό,τι έχετε πληκτρολογήσει σε αυτήν.
peek-reload-body-isolated = Το { $workspace } είναι απομονωμένο, οπότε αυτή η σελίδα ανανεώνεται με τις συνδέσεις του { $workspace } και ίσως χρειαστεί να συνδεθείτε ξανά. Η σελίδα χάνει το ιστορικό «Πίσω» και ό,τι έχετε πληκτρολογήσει σε αυτήν.
peek-reload-body-own-sign-ins = Η σελίδα αυτού του Peek έχει δικές της συνδέσεις, οπότε ανανεώνεται με τις συνδέσεις του { $workspace } και ίσως χρειαστεί να συνδεθείτε ξανά. Η σελίδα χάνει το ιστορικό «Πίσω» και ό,τι έχετε πληκτρολογήσει σε αυτήν.
peek-reload-quiet = Να μην γίνεται υπενθύμιση για συνδέσμους που ανανεώνονται σε απομονωμένα Workspace
peek-reload-confirm = Άνοιγμα

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Το Link Docking άνοιξε αυτόν τον σύνδεσμο στο { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Ρυθμίσεις

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Αντιγραφή διεύθυνσης
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Άνοιγμα σε Split
quick-peek-open-as-tab = Άνοιγμα ως καρτέλας
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Κλείσιμο Quick Peek
quick-peek-close-tooltip = Κλείσιμο ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Από: { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Εμφάνιση αυτής της σελίδας δίπλα σε αυτήν την καρτέλα, σε Split
quick-peek-split-join = Προσθήκη αυτής της σελίδας σε αυτό το Split
quick-peek-split-full = Η Προβολή Split χωρά { $count } σελίδες και αυτό το Split είναι πλήρες
quick-peek-split-pin = Δεν μπορείτε να δημιουργήσετε Split, επειδή η σελίδα από την οποία ανοίξατε αυτό το Quick Peek είναι καρφίτσα

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Αναζήτηση στο ιστορικό
# The button that opens the menu of groupings and orders below.
history-group-by = Ομαδοποίηση κατά
# The name of the switch between the four lists below.
history-lists-label = Εμφάνιση
history-list-all = Όλα
history-list-closed = Κλεισμένες
history-list-archived = Αρχειοθετημένες
# Closed tabs that had text typed into their page.
history-list-drafts = Πρόχειρα κείμενα
# The name of the switch between the two scopes below.
history-scope-label = Εμφάνιση από
history-scope-this-workspace = Αυτό το Workspace
history-scope-all-workspaces = Όλα τα Workspace
# The list's name.
history-list-label = Ιστορικό
# The panel's page's title.
history-panel-title = Ιστορικό
history-clear-recent = Απαλοιφή πρόσφατου ιστορικού…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Απαλοιφή πρόσφατου ιστορικού

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Ημερομηνία
history-group-site = Ιστότοπος
history-group-date-site = Ημερομηνία και ιστότοπος
history-group-none = Καμία
history-sort-recent = Πιο πρόσφατα
history-sort-visited = Περισσότερες επισκέψεις

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Πρόχειρο κείμενο
history-mark-closed = Κλεισμένη
history-mark-archived = Αρχειοθετημένη
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, επαναφέρθηκε
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Διαγραμμένο Workspace

## The list with nothing to show

history-empty-this-workspace = Κανένα ιστορικό σε αυτό το Workspace
history-empty-all = Κανένα ιστορικό
# Nothing matches the search.
history-empty-matches = Κανένα αποτέλεσμα
history-empty-archived = Καμία αρχειοθετημένη καρτέλα
history-empty-closed = Καμία κλεισμένη καρτέλα
history-empty-drafts = Κανένα πρόχειρο κείμενο

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Άνοιγμα ξανά της καρτέλας
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Αντιγραφή πληκτρολογημένου κειμένου
history-menu-copy-address = Αντιγραφή διεύθυνσης
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Αντιγραφή καθαρής διεύθυνσης
history-menu-delete-closed-tab = Διαγραφή κλεισμένης καρτέλας
history-menu-delete-archived-tab = Διαγραφή αρχειοθετημένης καρτέλας
history-menu-delete-page = Διαγραφή σελίδας
history-menu-open-here = Άνοιγμα σε αυτό το Workspace
history-menu-open-there = Άνοιγμα στο «{ $name }»
history-menu-open-peek = Άνοιγμα σε Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Άνοιγμα σε Quick Peek
history-menu-split = Split με αυτήν την καρτέλα
history-menu-create-markup = Έναρξη Markup
history-menu-forget-site = Διαγραφή δεδομένων ιστοτόπου…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Απαλοιφή πρόσφατου ιστορικού
history-clear-data-title = Απαλοιφή δεδομένων περιήγησης
history-clear-on-close-title = Απαλοιφή όταν κλείνει το { -brand-short-name }
history-clear-confirm = Απαλοιφή
history-clear-on-close-confirm = Αποθήκευση αλλαγών
# On the button while the clear runs.
history-clearing = Απαλοιφή…
# The name of the menu of time ranges.
history-clear-range-label = Χρονικό διάστημα
history-clear-cancel = Ακύρωση

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Τελευταία ώρα
history-clear-range-two-hours = Τελευταίες δύο ώρες
history-clear-range-four-hours = Τελευταίες τέσσερις ώρες
history-clear-range-today = Από τις { $time }
history-clear-range-everything = Όλα

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Ιστορικό περιήγησης και λήψεων
history-clear-history-note = Το { -brand-short-name } διαγράφει τους ιστοτόπους που επισκεφθήκατε και τα αρχεία που κατεβάσατε από το ιστορικό.
history-clear-cookies = Cookie και δεδομένα ιστοτόπων
history-clear-cookies-note = Αποσυνδέεστε από τους ιστοτόπους και τα καλάθια αγορών σας αδειάζουν.
history-clear-cache = Προσωρινά αποθηκευμένα αρχεία και σελίδες
history-clear-cache-note = Το { -brand-short-name } διαγράφει τα αποθηκευμένα αντίγραφα σελίδων και αρχείων που βοηθούν τους ιστοτόπους να φορτώνουν ταχύτερα.
history-clear-forms = Αποθηκευμένες πληροφορίες φορμών
history-clear-forms-note = Το { -brand-short-name } διαγράφει τα ονόματα, τις διευθύνσεις email και οτιδήποτε άλλο πληκτρολογήσατε σε φόρμες.
history-clear-site-settings = Ρυθμίσεις ιστοτόπων
history-clear-site-settings-note = Το { -brand-short-name } επαναφέρει στις προεπιλογές τα δικαιώματα και τις ρυθμίσεις που αλλάξατε για ιστοτόπους.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = Το { -brand-short-name } επαναφέρει στις προεπιλογές τα δικαιώματα και το ζουμ που αλλάξατε για ιστοτόπους σε αυτό το χρονικό διάστημα. Οι υπόλοιπες ρυθμίσεις ιστοτόπων παραμένουν, εκτός αν επιλέξετε «Όλα».
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Ποιο ιστορικό
history-clear-scope-device = Το ιστορικό αυτής της συσκευής
history-clear-scope-all = Το ιστορικό όλων των συσκευών
history-clear-scope-note = Μέρος του ιστορικού μπορεί να παραμείνει στις άλλες σας συσκευές.
history-clear-everything-warning = Το { -brand-short-name } διαγράφει όλα όσα επιλέξατε και δεν είναι δυνατή η αναίρεση αυτής της ενέργειας.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Μηνύματα
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Αυτή η συσκευή δεν συγχρονίζει με την άλλη σας συσκευή
notices-pairing-refused = Ο κωδικός από την άλλη σας συσκευή δεν λειτούργησε.
notices-pairing-stopped = Το { -brand-short-name } σταμάτησε να αναζητά τον κωδικό από την άλλη σας συσκευή.
notices-pairing-enter-code = Εισαγωγή κωδικού ξανά
notices-pairing-dismiss = Όχι τώρα
notices-search-title = Η μηχανή αναζήτησής σας άλλαξε
notices-search-engine-removed = Το { $oldEngine } δεν είναι πλέον διαθέσιμο στο { -brand-short-name }. Πλέον κάνετε αναζήτηση με το { $newEngine }.
notices-search-settings-reset = Το { -brand-short-name } δεν μπόρεσε να διαβάσει τις ρυθμίσεις αναζήτησής σας. Πλέον κάνετε αναζήτηση με το { $newEngine }.
notices-search-settings = Ρυθμίσεις αναζήτησης
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Κλείστε το άλλο αντίγραφο του { -brand-short-name } για να ολοκληρωθεί η ενημέρωση.
notices-update-other-copy-restart = Ενημέρωση και επανεκκίνηση ούτως ή άλλως
notices-update-other-copy-dismiss = Όχι τώρα
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Καρφίτσωμα στη γραμμή εργαλείων

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Ιστορικό
sidebar-markup-notes = Σημειώσεις Markup
sidebar-close = Κλείσιμο πλαϊνής γραμμής
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Αλλαγή μεγέθους πλαϊνής γραμμής

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Αναίρεση
# The button that closes the message.
undo-dismiss = Κλείσιμο
