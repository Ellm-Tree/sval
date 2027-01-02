# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Διάστημα
keys-name-menu = Πλήκτρο μενού
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Εμφάνιση ή απόκρυψη των Workspace
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-κλικ
       *[other] { $held }κλικ
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Αφαίρεση από αυτόν τον ιστότοπο…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Κόκκινο
color-name-orange = Πορτοκαλί
color-name-yellow = Κίτρινο
color-name-green = Πράσινο
color-name-cyan = Κυανό
color-name-blue = Μπλε
color-name-purple = Μωβ
color-name-pink = Ροζ
color-name-gray = Γκρι
color-name-black = Μαύρο
color-name-custom = Προσαρμοσμένο χρώμα

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = κόκκινο
color-in-sentence-orange = πορτοκαλί
color-in-sentence-yellow = κίτρινο
color-in-sentence-green = πράσινο
color-in-sentence-cyan = κυανό
color-in-sentence-blue = μπλε
color-in-sentence-purple = μωβ
color-in-sentence-pink = ροζ
color-in-sentence-gray = γκρι
color-in-sentence-black = μαύρο
color-in-sentence-custom = προσαρμοσμένο χρώμα

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Προεπιλογή
emoji-tone-default-label = Προεπιλεγμένος τόνος δέρματος
emoji-tone-light = Ανοιχτός
emoji-tone-light-label = Ανοιχτός τόνος δέρματος
emoji-tone-medium-light = Μέτρια ανοιχτός
emoji-tone-medium-light-label = Μέτρια ανοιχτός τόνος δέρματος
emoji-tone-medium = Μέτριος
emoji-tone-medium-label = Μέτριος τόνος δέρματος
emoji-tone-medium-dark = Μέτρια σκούρος
emoji-tone-medium-dark-label = Μέτρια σκούρος τόνος δέρματος
emoji-tone-dark = Σκούρος
emoji-tone-dark-label = Σκούρος τόνος δέρματος

## The emoji picker's groups, as headings

emoji-group-smileys = Φατσούλες και συναισθήματα
emoji-group-people = Άνθρωποι και σώμα
emoji-group-animals = Ζώα και φύση
emoji-group-food = Φαγητό και ποτό
emoji-group-travel = Ταξίδια και μέρη
emoji-group-activities = Δραστηριότητες
emoji-group-objects = Αντικείμενα
emoji-group-symbols = Σύμβολα
emoji-group-flags = Σημαίες

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Αναζήτηση emoji
    .aria-label = Αναζήτηση emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Τόνος δέρματος
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Δεν βρέθηκε κανένα emoji.
# The button that removes the chosen emoji.
emoji-remove = Χωρίς emoji
emoji-cancel = Ακύρωση

## The dialog that picks one item of a long list

list-picker-cancel = Ακύρωση

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = Το { -brand-short-name } δεν μπορεί να αποθηκεύσει τις αλλαγές σας
critical-save-warning = Το { -brand-short-name } δεν θα διατηρήσει τις αλλαγές που κάνετε.
critical-save-try-again = Δοκιμή ξανά
critical-open-title = Το { -brand-short-name } δεν μπορεί να ανοίξει τα Workspace σας
critical-open-restart = Επανεκκίνηση
critical-open-restore = Επαναφορά από αντίγραφο ασφαλείας…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = Το { -brand-short-name } δεν μπόρεσε να επαναφέρει τα δεδομένα συγχρονισμού που υπήρχαν πριν από την ενημέρωση
critical-restore-before-update-body = Το { -brand-short-name } συνεχίζει τον συγχρονισμό με τα δεδομένα σας μετά την ενημέρωση.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Καταγραφή επιδόσεων
profiler-save = Αποθήκευση καταγραφής επιδόσεων

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Αντιγραφή διεύθυνσης
launcher-copies-label = Αντιγραφή
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Εμφάνιση διεύθυνσης
search-flip-show-search = Εμφάνιση αναζήτησης
# The button beside a page's address that opens the site's protections.
page-address-privacy = Απόρρητο και ασφάλεια

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Η Κάρτα { -brand-short-name } σας

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, πρώτη ημέρα
card-label-years = { $years ->
    [one] { $name }, { $years } έτος
   *[other] { $name }, { $years } έτη
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } έτος στο Arc
   *[other] { $name }, { $years } έτη στο Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } έτος, από τα οποία { $arcYears } στο Arc
   *[other] { $name }, { $years } έτη, από τα οποία { $arcYears } στο Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Μέρος του ιστορικού αυτού του ιστοτόπου μπορεί να παραμείνει στις άλλες σας συσκευές.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = Το «{ $label }» μετακινήθηκε στη θέση { $position } από { $count }
# The same, for a row with no name.
elements-list-item-moved = Το στοιχείο μετακινήθηκε στη θέση { $position } από { $count }
# The tooltip of a row's grip.
elements-list-grip = Σύρετε για μετακίνηση ή μεταβείτε σε αυτήν τη λαβή με το Tab και πατήστε το Επάνω ή το Κάτω βέλος
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Επιλέξτε μία από αυτές τις επιλογές.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Απαλοιφή αναζήτησης

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Πίσω στο «{ $name }»
# Said to a screen reader after a favorite moves.
home-favorites-moved = Μετακινήθηκε στη θέση { $position } από { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Νέα καρτέλα
home-private-title = Νέα ιδιωτική καρτέλα
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, ιδιωτικό παράθυρο
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Αναζήτηση
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Μετάβαση
# The name of the row of pins.
home-favorites-row =
    .aria-label = Καρφίτσες
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Οι καρφίτσες αυτού του Workspace εμφανίζονται εδώ.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Άνοιγμα όλων
home-favorites-folder-empty = Αυτός ο φάκελος είναι κενός.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Εμφάνιση καρφιτσών
home-private-note = Ιδιωτικό παράθυρο. Το { -brand-short-name } δεν διατηρεί ιστορικό και δεν απομνημονεύει ούτε συγχρονίζει καμία καρτέλα αυτού του παραθύρου. Τα cookie και τα δεδομένα ιστοτόπων διατηρούνται μέχρι να κλείσετε το ιδιωτικό παράθυρο.
