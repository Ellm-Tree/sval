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
export-target-other = Άλλο πρόγραμμα περιήγησης
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (πλήρη δεδομένα)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace χωρίς τίτλο
export-untitled-group = Ομάδα χωρίς τίτλο
# The title of the window that picks where to save the file.
export-pick-title = Εξαγωγή
# The names of the file, before its extension.
export-file-name = { -brand-short-name } για { $browser } { $day }
export-file-name-complete = Δεδομένα { -brand-short-name } { $day }
export-failed = Δεν ήταν δυνατή η αποθήκευση του αρχείου. Δοκιμάστε άλλη θέση.
export-saved = Αποθηκεύτηκε.
export-done = Τέλος
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Εξαγωγή σε άλλο πρόγραμμα περιήγησης
export-lede = Κάθε Workspace γίνεται φάκελος σελιδοδεικτών και τα Αγαπημένα πηγαίνουν στη γραμμή αγαπημένων του νέου προγράμματος περιήγησης.
export-targets-label = Το πρόγραμμα περιήγησης στο οποίο μεταβαίνετε
export-choices-label = Τι θα εξαχθεί
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = Αγαπημένα
export-history = Ιστορικό
# Shown when export-target-complete is chosen.
export-complete-note = Το αρχείο περιέχει όλα όσα διατηρεί το { -brand-short-name } σε αυτήν τη συσκευή, αποκρυπτογραφημένα σε απλό JSON: Workspace, Αγαπημένα, ιστορικό και ρυθμίσεις. Το αρχείο δεν περιέχει κανένα κλειδί.
export-cancel = Ακύρωση
# The button that picks where to save the file.
export-confirm = Εξαγωγή…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Στο Chrome, επιλέξτε Σελιδοδείκτες και λίστες › Εισαγωγή σελιδοδεικτών και ρυθμίσεων, έπειτα «Αρχείο HTML σελιδοδεικτών», και διαλέξτε αυτό το αρχείο.
export-notice-edge = Στο Edge, ανοίξτε Ρυθμίσεις › Προφίλ › Εισαγωγή δεδομένων προγράμματος περιήγησης, επιλέξτε «Αρχείο HTML αγαπημένων ή σελιδοδεικτών» και διαλέξτε αυτό το αρχείο.
export-notice-edge-open = Για να ανοίξετε ένα Workspace ως ομάδα καρτελών, κάντε δεξί κλικ στον φάκελό του και επιλέξτε «Άνοιγμα όλων σε νέα ομάδα καρτελών». Για να κάνετε το Workspace χώρο εργασίας του Edge, ανοίξτε τον φάκελο σε νέο παράθυρο και επιλέξτε «Δημιουργία χώρου εργασίας».
export-notice-brave = Στο Brave, επιλέξτε Σελιδοδείκτες › Εισαγωγή σελιδοδεικτών και ρυθμίσεων, έπειτα «Αρχείο HTML σελιδοδεικτών», και διαλέξτε αυτό το αρχείο.
export-notice-vivaldi = Στο Vivaldi, επιλέξτε Αρχείο › Εισαγωγή από εφαρμογές ή αρχεία, έπειτα «Αρχείο HTML σελιδοδεικτών», και διαλέξτε αυτό το αρχείο.
export-notice-opera = Στο Opera, ανοίξτε Ρυθμίσεις › Εισαγωγή σελιδοδεικτών και ρυθμίσεων, επιλέξτε «Αρχείο HTML σελιδοδεικτών» και διαλέξτε αυτό το αρχείο.
export-notice-arc = Το Arc κάνει εισαγωγή μόνο από άλλο πρόγραμμα περιήγησης, οπότε εισαγάγετε πρώτα αυτό το αρχείο στο Chrome: Σελιδοδείκτες και λίστες › Εισαγωγή σελιδοδεικτών και ρυθμίσεων › Αρχείο HTML σελιδοδεικτών. Έπειτα, κάντε εισαγωγή από το Chrome στο Arc.
export-notice-dia = Το Dia κάνει εισαγωγή μόνο από άλλο πρόγραμμα περιήγησης, οπότε εισαγάγετε πρώτα αυτό το αρχείο στο Chrome: Σελιδοδείκτες και λίστες › Εισαγωγή σελιδοδεικτών και ρυθμίσεων › Αρχείο HTML σελιδοδεικτών. Έπειτα, κάντε εισαγωγή από το Chrome στο Dia.
export-notice-firefox = Στο Firefox, ανοίξτε Ρυθμίσεις › Γενικά › Εισαγωγή δεδομένων, επιλέξτε «Σελιδοδείκτες από αρχείο HTML» και διαλέξτε αυτό το αρχείο.
export-notice-zen = Στο Zen, ανοίξτε Ρυθμίσεις › Γενικά › Εισαγωγή δεδομένων, επιλέξτε «Σελιδοδείκτες από αρχείο HTML» και διαλέξτε αυτό το αρχείο.
export-notice-safari = Στο Safari, επιλέξτε Αρχείο › Εισαγωγή δεδομένων περιήγησης από αρχείο ή φάκελο και διαλέξτε αυτό το αρχείο.
export-notice-safari-open = Για να ανοίξετε ένα Workspace ως ομάδα καρτελών, κάντε Control-κλικ στον φάκελό του και επιλέξτε «Άνοιγμα σε νέα ομάδα καρτελών».
export-notice-other = Εισαγάγετε αυτό το αρχείο από τις ρυθμίσεις σελιδοδεικτών του προγράμματος περιήγησής σας, όπου προσφέρεται η επιλογή για αρχείο HTML σελιδοδεικτών.
export-notice-other-open = Κάθε Workspace είναι ένας φάκελος, με τις ομάδες του ως φακέλους μέσα σε αυτόν.
export-notice-complete = Αυτό το αρχείο περιέχει όλα όσα διατηρεί το { -brand-short-name }, σε απλό JSON, μαζί με ένα README που το περιγράφει.
export-notice-complete-keep = Αυτό το αρχείο δεν είναι κρυπτογραφημένο, οπότε φυλάξτε το κάπου όπου έχετε πρόσβαση μόνο εσείς.
# For Chrome and Brave.
export-notice-open-tab-group = Για να ανοίξετε ένα Workspace ως ομάδα καρτελών, κάντε δεξί κλικ στον φάκελό του και επιλέξτε «Άνοιγμα όλων σε νέα ομάδα καρτελών».
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Κάθε Workspace είναι ένας φάκελος με τις καρτέλες του. Ανοίξτε έναν φάκελο για να πάρετε πίσω τις καρτέλες.
# For Arc and Dia.
export-notice-arrives-as-folder = Κάθε Workspace φτάνει ως φάκελος με τις καρτέλες του.
# For Firefox and Zen.
export-notice-firefox-places = Τα Αγαπημένα καταλήγουν στη γραμμή σελιδοδεικτών και κάθε Workspace είναι ένας φάκελος μέσα στο «Άλλοι σελιδοδείκτες».

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Σήμερα στις { $time }
backup-when-yesterday = Χθες στις { $time }
backup-when-day = { $day } στις { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, όταν άνοιξε το { -brand-short-name }
backup-label-before-delete = { $when }, πριν διαγράψετε μια ομάδα ή ένα Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $tabs ->
        [one] { $tabs } καρτέλα
       *[other] { $tabs } καρτέλες
    }
backup-none-title = Το { -brand-short-name } δεν έχει αντίγραφα ασφαλείας για επαναφορά
backup-none-body = Το { -brand-short-name } δημιουργεί αντίγραφο ασφαλείας των Workspace σας μία φορά την ημέρα.
backup-ok = OK
backup-restore-title = Επαναφορά των Workspace σας;
backup-restore-body = Αντικαθιστά τα Workspace σας με το επιλεγμένο αντίγραφο ασφαλείας σε όλες τις συσκευές. Το { -brand-short-name } θα δημιουργήσει πρώτα ένα αντίγραφο ασφαλείας των τρεχόντων Workspace σας, ώστε να μπορείτε να αναιρέσετε αυτήν την ενέργεια.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = Το { -brand-short-name } επανεκκινείται με τα Workspace από το αντίγραφο ασφαλείας που θα επιλέξετε.
# The label of the list of backups.
backup-choices-label = Αντίγραφο ασφαλείας από
backup-restore = Επαναφορά
backup-failed-title = Το { -brand-short-name } δεν μπόρεσε να επαναφέρει το αντίγραφο ασφαλείας
backup-failed-body = Τα Workspace σας δεν έχουν αλλάξει.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Αποτύπωμα { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Αποθήκευση του κλειδιού συγχρονισμού σας
# The name of the saved file, before its extension.
backup-key-file-name = Κλειδί συγχρονισμού { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Κλειδί συγχρονισμού { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Το κλειδί συγχρονισμού ξεκλειδώνει τα συγχρονισμένα Workspace σας στο { -brand-short-name }. Μόνο οι συσκευές σας έχουν το κλειδί συγχρονισμού. Φυλάξτε το κλειδί συγχρονισμού σε ασφαλή σημείωση σε μια εφαρμογή διαχείρισης κωδικών πρόσβασης. Μην φυλάσσετε ποτέ το κλειδί συγχρονισμού στον φάκελο συγχρονισμού. Αν χάσετε όλες τις συσκευές σας, ρυθμίστε το { -brand-short-name } σε μια νέα συσκευή. Επιλέξτε «Χρησιμοποιώ το { -brand-short-name } σε άλλη συσκευή», έπειτα τον φάκελο συγχρονισμού και έπειτα «Επαναφορά από αντίγραφο ασφαλείας». Επικολλήστε τον παραπάνω κωδικό.
backup-key-save-failed = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει το κλειδί συγχρονισμού στη θέση που επιλέξατε. Επιλέξτε άλλη θέση ή αντιγράψτε το κλειδί συγχρονισμού.
# Shown on the Copy button once the key is copied.
backup-key-copied = Αντιγράφηκε
backup-key-copied-status = Το { -brand-short-name } αντέγραψε το κλειδί συγχρονισμού. Επικολλήστε το κλειδί συγχρονισμού σε ασφαλή σημείωση σε μια εφαρμογή διαχείρισης κωδικών πρόσβασης.
backup-key-refused = Το { -brand-short-name } δεν μπορεί να αποθηκεύσει το κλειδί συγχρονισμού στον φάκελο συγχρονισμού. Όποιος μπορεί να ανοίξει τον φάκελο συγχρονισμού θα μπορούσε να διαβάσει τα Workspace σας με το κλειδί. Επιλέξτε άλλη θέση.
backup-key-warned = Το { -brand-short-name } αποθήκευσε το κλειδί συγχρονισμού. Το αρχείο βρίσκεται στον ίδιο λογαριασμό cloud με τον φάκελο συγχρονισμού. Όποιος αποκτήσει πρόσβαση στον λογαριασμό cloud θα μπορούσε να διαβάσει τα Workspace σας. Μια εφαρμογή διαχείρισης κωδικών πρόσβασης είναι ασφαλέστερο μέρος για το κλειδί συγχρονισμού.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Φυλάξτε αντίγραφο του κλειδιού συγχρονισμού σας
backup-key-body = Το κλειδί συγχρονισμού ξεκλειδώνει τα συγχρονισμένα Workspace σας. Μόνο οι συσκευές σας έχουν το κλειδί συγχρονισμού. Φυλάξτε ένα αντίγραφο σε ασφαλές μέρος.
# The button that copies the sync key.
backup-key-copy = Αντιγραφή
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Φυλάξτε το κλειδί συγχρονισμού σε εφαρμογή διαχείρισης κωδικών πρόσβασης
backup-key-step-copy = Πατήστε «Αντιγραφή».
backup-key-step-note = Στο 1Password, το Bitwarden, τους Κωδικούς της Apple ή άλλη εφαρμογή διαχείρισης κωδικών πρόσβασης, δημιουργήστε μια ασφαλή σημείωση με όνομα «Κλειδί συγχρονισμού { -brand-short-name }». Επικολλήστε τον κωδικό στη σημείωση.
backup-key-step-restore = Αν χάσετε όλες τις συσκευές σας, ρυθμίστε το { -brand-short-name } σε μια νέα συσκευή. Επιλέξτε τον φάκελο συγχρονισμού και έπειτα «Επαναφορά από αντίγραφο ασφαλείας».
backup-key-other-ways = Μπορείτε επίσης να αποθηκεύσετε το κλειδί συγχρονισμού σε αρχείο ή να το εκτυπώσετε. Μην φυλάσσετε ποτέ το κλειδί συγχρονισμού στον φάκελο συγχρονισμού.
backup-key-print = Εκτύπωση…
backup-key-save = Αποθήκευση σε αρχείο…
backup-key-done = Τέλος
