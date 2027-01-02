# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Αναζήτηση άλλων προγραμμάτων περιήγησης…
import-none-found = Δεν βρέθηκαν άλλα προγράμματα περιήγησης σε αυτήν τη συσκευή.
# The name of the list of browsers.
import-sources-label = Προγράμματα περιήγησης
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Βρέθηκε { $count } πρόγραμμα περιήγησης για εισαγωγή.
       *[other] Βρέθηκαν { $count } προγράμματα περιήγησης για εισαγωγή.
    }
import-add-file = Εισαγωγή αρχείου σελιδοδεικτών…
# "Export" is a command in the other browser.
import-add-file-hint = Για να αποκτήσετε ένα αρχείο σελιδοδεικτών, ανοίξτε τη διαχείριση σελιδοδεικτών του άλλου σας προγράμματος περιήγησης και επιλέξτε «Εξαγωγή».
# The title of the window that picks a bookmarks file.
import-pick-file-title = Εισαγωγή αρχείου σελιδοδεικτών
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Εξαγωγή του Arc
import-could-not-read = Δεν ήταν δυνατή η ανάγνωση του { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = Ομάδες καρτελών, για παράδειγμα μία για τη δουλειά και μία για το σπίτι.
import-term-favorites = Αγαπημένα
import-term-favorites-meaning = Σύνδεσμοι που μπορείτε να ανοίξετε από οποιοδήποτε Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Αρχείο σελιδοδεικτών
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Απόκρυψη λεπτομερειών: { $title }
import-row-show-details = Εμφάνιση λεπτομερειών: { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Για εισαγωγή από το { $browser }, επιτρέψτε το { -brand-short-name } στις Ρυθμίσεις συστήματος › Απόρρητο και ασφάλεια › Πλήρης πρόσβαση στον δίσκο.
import-row-open-system-settings = Άνοιγμα Ρυθμίσεων συστήματος
import-row-unreadable-file = Δεν ήταν δυνατή η ανάγνωση αυτού του αρχείου.
import-row-unreadable-browser = Δεν ήταν δυνατή η ανάγνωση αυτού του προγράμματος περιήγησης.
import-row-quit-first = Δεν είναι δυνατή η ανάγνωση του { $browser } όσο το { $browser } είναι ανοικτό. Τερματίστε το { $browser } και δοκιμάστε ξανά.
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
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } καρτέλα
       *[other] { $tabs } καρτέλες
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } καρτέλα
       *[other] { $tabs } καρτέλες
    }, { $bookmarks ->
        [one] { $bookmarks } σελιδοδείκτης
       *[other] { $bookmarks } σελιδοδείκτες
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } καρτέλα
       *[other] { $tabs } καρτέλες
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } καρτέλα
       *[other] { $tabs } καρτέλες
    }, { $bookmarks ->
        [one] { $bookmarks } σελιδοδείκτης
       *[other] { $bookmarks } σελιδοδείκτες
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } σελιδοδείκτης
       *[other] { $bookmarks } σελιδοδείκτες
    }
import-summary-nothing = Τίποτα για εισαγωγή
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } σελιδοδείκτης. Οι ανοικτές καρτέλες είναι κρυπτογραφημένες.
       *[other] { $bookmarks } σελιδοδείκτες. Οι ανοικτές καρτέλες είναι κρυπτογραφημένες.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Δεν ήταν δυνατή η ανάγνωση { $count } προφίλ.
       *[other] { $summary }. Δεν ήταν δυνατή η ανάγνωση { $count } προφίλ.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Τερματίστε το { $browser } και δοκιμάστε ξανά.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Δεν ήταν δυνατή η ανάγνωση { $count } προφίλ. Τερματίστε το { $browser } και δοκιμάστε ξανά.
       *[other] { $summary }. Δεν ήταν δυνατή η ανάγνωση { $count } προφίλ. Τερματίστε το { $browser } και δοκιμάστε ξανά.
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

import-folded-one = «{ $name }»
import-folded-no-workspace = Κανένα Workspace
import-folded-no-space = Κανένα Space
import-folded-workspaces = { $kept } από { $total } Workspace
import-folded-spaces = { $kept } από { $total } Space
import-folded-bookmarks-favorites = Σελιδοδείκτες στα Αγαπημένα
import-folded-bookmarks-favorites-later = σελιδοδείκτες στα Αγαπημένα
import-folded-bookmarks-workspace = Σελιδοδείκτες στο «{ $name }»
import-folded-bookmarks-workspace-later = σελιδοδείκτες στο «{ $name }»
import-folded-no-bookmarks = Χωρίς σελιδοδείκτες
import-folded-no-bookmarks-later = χωρίς σελιδοδείκτες
import-folded-history = Ιστορικό
import-folded-history-later = ιστορικό
import-folded-no-history = Χωρίς ιστορικό
import-folded-no-history-later = χωρίς ιστορικό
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
import-encrypted-note = Το { $browser } διατηρεί τις ανοικτές καρτέλες κρυπτογραφημένες, οπότε αυτές οι καρτέλες δεν εισάγονται. Για να φέρετε τις ανοικτές καρτέλες: στο { $browser }, επιλέξτε «Προσθήκη σελιδοδείκτη για όλες τις καρτέλες…» και έπειτα εισαγάγετε αυτόν τον φάκελο σε ένα Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = Κάθε Space γίνεται Workspace
import-isolated-hint = Τα απομονωμένα Workspace έχουν τις δικές τους συνδέσεις σε ιστοτόπους. Ένας ιστότοπος σε ένα από αυτά δεν γνωρίζει ότι έχετε συνδεθεί στον ίδιο ιστότοπο σε άλλο.
# A switch on each Workspace's line.
import-isolated = Απομονωμένο
import-isolated-title = Απομονωμένο: οι ιστότοποι εδώ δεν βλέπουν τις συνδέσεις από άλλα Workspace
# The names of the field that holds a Workspace's name.
import-window-name-label = Όνομα Workspace για το Workspace { $number } από { $source }
import-window-name-label-space = Όνομα Workspace για το Space { $number } από { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Εισαγωγή του «{ $name }»
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } Παράθυρο { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } καρτέλα
       *[other] { $count } καρτέλες
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } καρτέλα
       *[other] { $count } καρτέλες
    }, { $groups ->
        [one] { $groups } ομάδα
       *[other] { $groups } ομάδες
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } καρτέλα
       *[other] { $count } καρτέλες
    }, { $groups ->
        [one] { $groups } φάκελος
       *[other] { $groups } φάκελοι
    }
import-history = Εισαγωγή και του ιστορικού από το { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Αρχειοθέτηση των καρτελών που δεν χρησιμοποιείτε, όπως έκανε το { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Αρχειοθέτηση καρτελών που δεν χρησιμοποιήθηκαν για

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Ομάδες
import-preview-folders = Φάκελοι
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } καρτέλα
       *[other] { $path } · { $count } καρτέλες
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Εκτός ομάδας · { $count }
import-preview-loose-folder = Εκτός φακέλου · { $count }
import-preview-pick-group = Επιλέξτε μια ομάδα για να δείτε τις καρτέλες της.
import-preview-pick-folder = Επιλέξτε έναν φάκελο για να δείτε τις καρτέλες του.
# Ends a list that shows only its first few tabs.
import-preview-more = και { $count } ακόμη

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Επιλέξτε πώς θα εισαχθεί ο { $count } σελιδοδείκτης του { $browser }:
       *[other] Επιλέξτε πώς θα εισαχθούν οι { $count } σελιδοδείκτες του { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Επιλέξτε πώς θα εισαχθεί ο { $count } σελιδοδείκτης του αρχείου:
       *[other] Επιλέξτε πώς θα εισαχθούν οι { $count } σελιδοδείκτες του αρχείου:
    }
import-bookmarks-favorites = Στα Αγαπημένα
import-bookmarks-workspace = Σε Workspace
import-bookmarks-none = Χωρίς εισαγωγή
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Όνομα Workspace για τους σελιδοδείκτες του { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Σελιδοδείκτες { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Δεν υπάρχουν αποθηκευμένοι κωδικοί πρόσβασης για μεταφορά
import-logins-none-sub =
    { $noneCount ->
        [one] Το { $noneNames } δεν έχει αποθηκευμένους κωδικούς πρόσβασης.
       *[other] Τα { $noneNames } δεν έχουν αποθηκευμένους κωδικούς πρόσβασης.
    }
import-logins-title = Μεταφέρετε τους κωδικούς πρόσβασής σας στην εφαρμογή διαχείρισης κωδικών σας
import-logins-sub = Το { -brand-short-name } δεν εισάγει κωδικούς πρόσβασης.
import-logins-sub-have =
    Το { -brand-short-name } δεν εισάγει κωδικούς πρόσβασης. { $count ->
        [one] Το { $names } έχει αποθηκευμένους κωδικούς πρόσβασης.
       *[other] Τα { $names } έχουν αποθηκευμένους κωδικούς πρόσβασης.
    }
import-logins-sub-none =
    Το { -brand-short-name } δεν εισάγει κωδικούς πρόσβασης. { $noneCount ->
        [one] Το { $noneNames } δεν έχει αποθηκευμένους κωδικούς πρόσβασης.
       *[other] Τα { $noneNames } δεν έχουν αποθηκευμένους κωδικούς πρόσβασης.
    }
import-logins-sub-have-none =
    Το { -brand-short-name } δεν εισάγει κωδικούς πρόσβασης. { $count ->
        [one] Το { $names } έχει αποθηκευμένους κωδικούς πρόσβασης.
       *[other] Τα { $names } έχουν αποθηκευμένους κωδικούς πρόσβασης.
    } { $noneCount ->
        [one] Το { $noneNames } δεν έχει αποθηκευμένους κωδικούς πρόσβασης.
       *[other] Τα { $noneNames } δεν έχουν αποθηκευμένους κωδικούς πρόσβασης.
    }
import-logins-hide-steps = Απόκρυψη βημάτων
import-logins-show-steps = Εμφάνιση βημάτων
import-logins-step-export = Εξαγάγετε τους κωδικούς πρόσβασής σας από: { $names }
import-logins-step-import-into = Εισαγάγετε το αρχείο στο { $manager }
import-logins-step-import = Εισαγάγετε το αρχείο στην εφαρμογή διαχείρισης κωδικών πρόσβασης που χρησιμοποιείτε.
import-logins-step-delete = Διαγράψτε το αρχείο εξαγωγής. Όποιος ανοίξει το αρχείο μπορεί να διαβάσει τους κωδικούς πρόσβασής σας.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } και { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Κωδικοί πρόσβασης και αυτόματη συμπλήρωση › Διαχείριση κωδικών πρόσβασης Google › Ρυθμίσεις › Εξαγωγή κωδικών πρόσβασης
import-export-steps-edge = ⋯ › Κωδικοί πρόσβασης › ⋯ › Εξαγωγή κωδικών πρόσβασης
import-export-steps-brave = Ανοίξτε το brave://password-manager/settings και έπειτα «Εξαγωγή κωδικών πρόσβασης»
import-export-steps-vivaldi = Ανοίξτε το vivaldi://password-manager/settings και έπειτα «Εξαγωγή κωδικών πρόσβασης»
import-export-steps-arc = Ανοίξτε το arc://password-manager/settings και έπειτα «Export passwords»
import-export-steps-dia = Ανοίξτε το chrome://password-manager/settings και έπειτα «Export passwords»
import-export-steps-safari = Στην εφαρμογή «Κωδικοί», Αρχείο › Εξαγωγή όλων των κωδικών σε αρχείο…
import-export-steps-firefox = ☰ › Κωδικοί πρόσβασης και έπειτα ⋯ › Εξαγωγή κωδικών πρόσβασης…
import-export-steps-zen = Ανοίξτε το about:logins και έπειτα ⋯ › Εξαγωγή κωδικών πρόσβασης…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , εισαγωγή σε εξέλιξη
import-progress-done = , η εισαγωγή ολοκληρώθηκε
import-progress-failed = , η εισαγωγή απέτυχε
# Buttons at the foot of the import.
import-start-browsing = Έναρξη περιήγησης
import-close = Κλείσιμο
import-cancel = Ακύρωση
# The button that starts the import.
import-confirm = Εισαγωγή
import-done = Τέλος
# The dialog's title.
import-title = Εισαγωγή από άλλο πρόγραμμα περιήγησης
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Προγράμματα περιήγησης
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Πρόοδος εισαγωγής
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Καλώς ήλθατε στο { -brand-short-name }! Ως φόρο τιμής στο Arc, η κάρτα σας από το Arc ήρθε μαζί σας, με κάθε χρόνο που περάσατε εκεί. Ελπίζουμε το { -brand-short-name } να κάνει τον ιστό τόσο ευχάριστο όσο τον έκανε το Arc.
import-report-nothing = Τίποτα νέο για εισαγωγή.
import-report-workspaces =
    { $workspaces ->
        [one] Εισήχθη { $workspaces } Workspace στο { -brand-short-name }.
       *[other] Εισήχθησαν { $workspaces } Workspace στο { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] Εισήχθη { $favorites } αγαπημένο στο { -brand-short-name }.
       *[other] Εισήχθησαν { $favorites } αγαπημένα στο { -brand-short-name }.
    }
import-report-history = Το ιστορικό περιήγησής σας εισήχθη στο { -brand-short-name }.
import-report-workspaces-favorites =
    Εισήχθησαν { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    } και { $favorites ->
        [one] { $favorites } αγαπημένο
       *[other] { $favorites } αγαπημένα
    } στο { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
        [one] Εισήχθησαν { $workspaces } Workspace και το ιστορικό περιήγησής σας στο { -brand-short-name }.
       *[other] Εισήχθησαν { $workspaces } Workspace και το ιστορικό περιήγησής σας στο { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] Εισήχθησαν { $favorites } αγαπημένο και το ιστορικό περιήγησής σας στο { -brand-short-name }.
       *[other] Εισήχθησαν { $favorites } αγαπημένα και το ιστορικό περιήγησής σας στο { -brand-short-name }.
    }
import-report-all =
    Εισήχθησαν { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $favorites ->
        [one] { $favorites } αγαπημένο
       *[other] { $favorites } αγαπημένα
    } και το ιστορικό περιήγησής σας στο { -brand-short-name }.
import-failed-history = Δεν ήταν δυνατή η εισαγωγή του ιστορικού του { $browser }.
import-failed-open = Δεν ήταν δυνατό το άνοιγμα των δεδομένων του { $browser }. Εξαγάγετε τους σελιδοδείκτες σας από το { $browser } ως αρχείο HTML και εισαγάγετε αυτό το αρχείο.
import-failed-read = Δεν ήταν δυνατή η ανάγνωση των δεδομένων του { $browser }. Εξαγάγετε τους σελιδοδείκτες σας από το { $browser } ως αρχείο HTML και εισαγάγετε αυτό το αρχείο.
import-try-again = Δοκιμή ξανά
import-bookmarks-file = Εισαγωγή αρχείου σελιδοδεικτών…
import-send-report = Αποστολή αναφοράς…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Μενού σελιδοδεικτών
import-folder-other-bookmarks = Άλλοι σελιδοδείκτες
