# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Αποστολή σχολίων
# The name of the field the message is typed in.
feedback-message-label = Μήνυμα
feedback-message-placeholder = Ένα πρόβλημα, μια ιδέα, οτιδήποτε. Αν κάτι πήγε στραβά, τι κάνατε εκείνη τη στιγμή;
feedback-email = Email (προαιρετικό)
feedback-reply-title = Προσθέστε το email σας αν θέλετε βοήθεια
feedback-reply-body = Χωρίς τη διεύθυνση email σας, δεν μπορούμε να απαντήσουμε ούτε να σας βοηθήσουμε να λύσετε το πρόβλημα. Απαντάμε σε όλους όσοι προσθέτουν διεύθυνση email.
feedback-privacy-note = Το { -brand-short-name } στέλνει μόνο όσα αναφέρονται εδώ. Τίποτα στην αναφορά δεν σας ταυτοποιεί, εκτός αν προσθέσετε το email σας, και ο διακομιστής του { -brand-short-name } δεν διατηρεί τη διεύθυνση IP σας.
feedback-cancel = Ακύρωση
feedback-send = Αποστολή
feedback-sending = Αποστολή…
# The Send button after a send has failed.
feedback-send-again = Αποστολή ξανά
feedback-close = Κλείσιμο
feedback-thanks = Ευχαριστούμε, τα σχόλιά σας στάλθηκαν.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Κωδικός αναφοράς: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Αποστολή αναφοράς…
feedback-report-sent = Η αναφορά στάλθηκε

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Αποστέλλονται μαζί με τα σχόλιά σας
feedback-list-meta =
    { $count ->
        [one] { $count } στοιχείο · { $size }
       *[other] { $count } στοιχεία · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Αποστέλλεται πάντα
# A mark on a crash that was sent before.
feedback-tag-sent = Στάλθηκε
feedback-too-large = Πολύ μεγάλο για αποστολή
# Opens an item to show exactly what would be sent.
feedback-view = Προβολή

## An item opened with View

feedback-back = Πίσω
feedback-view-meta = { $size } · ακριβώς όπως αποστέλλεται
feedback-view-meta-too-large = { $size } · πολύ μεγάλο για αποστολή
feedback-crash-explanation = Το στιγμιότυπο κατάρρευσης είναι δυαδικό, οπότε εδώ φαίνεται τι περιέχει. Αν το στιγμιότυπο σταλεί, αποστέλλεται ακριβώς όπως είναι στον δίσκο.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Μέγεθος
feedback-crash-time = Ώρα
# The kind of process that crashed.
feedback-crash-process = Διεργασία
feedback-crash-id = ID κατάρρευσης
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Βιβλιοθήκες που είχε φορτώσει η διεργασία
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Βιβλιοθήκες που είχε φορτώσει η διεργασία · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Οι σημειώσεις της κατάρρευσης, που αποστέλλονται με το στιγμιότυπο ως extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Δεν ήταν δυνατή η επικοινωνία με τον διακομιστή σχολίων του { -brand-short-name }
feedback-unreachable-body = Το { -brand-short-name } δεν μπόρεσε να συνδεθεί στο feedback.sval.app. Ελέγξτε τη σύνδεσή σας στο διαδίκτυο και τυχόν ρυθμίσεις διακομιστή μεσολάβησης ή τείχους προστασίας και στείλτε ξανά.
feedback-offline-title = Είστε εκτός σύνδεσης
feedback-offline-body = Συνδεθείτε στο διαδίκτυο και στείλτε ξανά. Το μήνυμα και οι επιλογές σας διατηρούνται.
feedback-server-title = Ο διακομιστής σχολίων του { -brand-short-name } αντιμετώπισε πρόβλημα
feedback-server-body = Το feedback.sval.app απάντησε με σφάλμα { $status }. Το πρόβλημα είναι από την πλευρά του { -brand-short-name }. Δοκιμάστε ξανά σε λίγα λεπτά.
feedback-server-body-no-status = Το feedback.sval.app δεν απάντησε. Το πρόβλημα είναι από την πλευρά του { -brand-short-name }. Δοκιμάστε ξανά σε λίγα λεπτά.
feedback-rejected-title = Ο διακομιστής σχολίων του { -brand-short-name } δεν δέχτηκε την αναφορά
# Under feedback-rejected-title.
feedback-rejected-body = Ο διακομιστής σχολίων απάντησε με σφάλμα { $status }.
feedback-rejected-body-no-status = Ο διακομιστής σχολίων δεν δέχτηκε την αναφορά.
feedback-collect-title = Δεν ήταν δυνατή η σύνταξη της αναφοράς
feedback-collect-body = Το { -brand-short-name } δεν μπόρεσε να συγκεντρώσει όσα αποστέλλονται μαζί με τα σχόλιά σας.
feedback-try-again = Δοκιμή ξανά

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Έκδοση του { -brand-short-name } και το σύστημά σας
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, build { $build }, κανάλι { $channel } · { $rosetta ->
        [true] { $os } σε { $arch }, μέσω Rosetta
       *[false] { $os } σε { $arch }
    } · { $troubleshoot ->
        [true] σε λειτουργία επίλυσης προβλημάτων
       *[false] όχι σε λειτουργία επίλυσης προβλημάτων
    } · { $locale }
feedback-part-log = Αρχείο καταγραφής σφαλμάτων του { -brand-short-name }
feedback-part-log-description = Πρόσφατες προειδοποιήσεις και σφάλματα που κατέγραψαν το { -brand-short-name } και ο ίδιος ο κώδικας του προγράμματος περιήγησης. Χωρίς διευθύνσεις, διαδρομές αρχείων ή ονόματα.
feedback-part-state = Κατάσταση του { -brand-short-name }
feedback-part-state-description = Αν λειτουργούν ο συγχρονισμός και το Crosslink Sync, οι ρυθμίσεις προστασίας σας, η τελευταία σας ενημέρωση και πόση ώρα εκτελείται το { -brand-short-name }. Το πλήθος των συσκευών, των παραθύρων, των Workspace, των ομάδων, των Split, των καρτελών, των καρφιτσών, των Αγαπημένων και των συζευγμένων πρακτόρων σας. Χωρίς ονόματα, τίτλους ή διευθύνσεις.
feedback-part-system = Μνήμη, δίσκος και επιφάνεια εργασίας
feedback-part-system-description = Η μνήμη και ο ελεύθερος χώρος στον δίσκο αυτής της συσκευής, στρογγυλοποιημένα, καθώς και το πλήθος και η χρήση μνήμης των διεργασιών του { -brand-short-name }. Στο Linux, το περιβάλλον επιφάνειας εργασίας σας, Wayland ή X11, και το πακέτο του { -brand-short-name }.
feedback-part-prefs = Ρυθμίσεις του προγράμματος περιήγησης που έχετε αλλάξει
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Το όνομα και η τιμή κάθε ρύθμισης που δεν έχει πλέον την προεπιλεγμένη της τιμή, όπως browser.startup.page = 3. Μια ρύθμιση που περιέχει κείμενο, όπως η αρχική σας σελίδα, εμφανίζεται μόνο ως «(changed)».
feedback-part-extensions = Εγκατεστημένες επεκτάσεις · { $count }
feedback-part-extensions-description = Όνομα, ID, έκδοση, αν η καθεμία είναι ενεργή και αν λειτουργεί με το { -brand-short-name }. Όχι τα αρχεία των επεκτάσεων ούτε οι ρυθμίσεις τους.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Όνομα, ID, έκδοση, αν η καθεμία είναι ενεργή και αν λειτουργεί με το { -brand-short-name }. Όχι τα αρχεία των επεκτάσεων ούτε οι ρυθμίσεις τους.
feedback-part-extensions-description-more = { $names } και { $more } ακόμη. Όνομα, ID, έκδοση, αν η καθεμία είναι ενεργή και αν λειτουργεί με το { -brand-short-name }. Όχι τα αρχεία των επεκτάσεων ούτε οι ρυθμίσεις τους.
feedback-part-graphics = Κάρτα γραφικών και πρόγραμμα οδήγησης
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } με { $compositor } και η έκδοση του προγράμματος οδήγησης. Ποιες λειτουργίες επιτάχυνσης υλικού είναι ανενεργές ή αποτυγχάνουν, καθώς και το μέγεθος, ο ρυθμός ανανέωσης, η κλιμάκωση και η κατάσταση HDR κάθε οθόνης.
feedback-part-graphics-description-no-gpu = Η κάρτα γραφικών σας με { $compositor } και η έκδοση του προγράμματος οδήγησης. Ποιες λειτουργίες επιτάχυνσης υλικού είναι ανενεργές ή αποτυγχάνουν, καθώς και το μέγεθος, ο ρυθμός ανανέωσης, η κλιμάκωση και η κατάσταση HDR κάθε οθόνης.
feedback-part-graphics-description-no-compositor = { $gpu } με τον compositor της και η έκδοση του προγράμματος οδήγησης. Ποιες λειτουργίες επιτάχυνσης υλικού είναι ανενεργές ή αποτυγχάνουν, καθώς και το μέγεθος, ο ρυθμός ανανέωσης, η κλιμάκωση και η κατάσταση HDR κάθε οθόνης.
feedback-part-graphics-description-unknown = Η κάρτα γραφικών σας με τον compositor της και η έκδοση του προγράμματος οδήγησης. Ποιες λειτουργίες επιτάχυνσης υλικού είναι ανενεργές ή αποτυγχάνουν, καθώς και το μέγεθος, ο ρυθμός ανανέωσης, η κλιμάκωση και η κατάσταση HDR κάθε οθόνης.
feedback-part-crashes = Λίστα καταρρεύσεων · { $count }
feedback-part-crashes-description = Το ID και η ώρα κάθε πρόσφατης κατάρρευσης. Όχι τα ίδια τα στιγμιότυπα.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Στιγμιότυπο κατάρρευσης του προγράμματος περιήγησης · { $time }
feedback-crash-title-content = Στιγμιότυπο κατάρρευσης καρτέλας · { $time }
feedback-crash-title-other = Στιγμιότυπο κατάρρευσης της διεργασίας { $process } · { $time }
feedback-crash-description-main = Ένα αντίγραφο της μνήμης της κύριας διεργασίας του { -brand-short-name } και οι βιβλιοθήκες που είχε φορτώσει.
feedback-crash-description-content = Ένα αντίγραφο της μνήμης της καρτέλας που κατέρρευσε και οι βιβλιοθήκες που είχε φορτώσει.
feedback-crash-description-other = Ένα αντίγραφο της μνήμης της διεργασίας { $process } που κατέρρευσε και οι βιβλιοθήκες που είχε φορτώσει.
# A warning under a crash snapshot's description.
feedback-crash-warning = Ίσως περιλαμβάνει τμήματα σελίδων που είχατε ανοικτές.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Κατάρρευση · { $time }
feedback-crash-sent-description = Στάλθηκε ήδη από το παράθυρο διαλόγου που εμφανίστηκε μετά από αυτήν την κατάρρευση.
