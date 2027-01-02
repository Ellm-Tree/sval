# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Εμφάνιση στο Finder
        [win] Εμφάνιση στην Εξερεύνηση αρχείων
       *[other] Εμφάνιση στα Αρχεία
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Διακοπή συγχρονισμού
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Επιλέξτε φάκελο συγχρονισμού
settings-sync-folder-not-changed = Το { -brand-short-name } δεν μπόρεσε να αλλάξει τον φάκελο συγχρονισμού.
settings-sync-folder-not-opened = Το { -brand-short-name } δεν μπόρεσε να ανοίξει τον φάκελο.
settings-sync-sync-failed = Το { -brand-short-name } δεν μπόρεσε να συγχρονίσει.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Αυτή η συσκευή έχει νέο κλειδί συγχρονισμού. Προσθέστε ξανά καθεμία από τις άλλες συσκευές.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Προσθήκη συσκευής…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = Το { -brand-short-name } δεν μπόρεσε να συνδεθεί στο { $service }.
settings-sync-sign-in-not-saved = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει τη σύνδεση στο { $service }, οπότε ο φάκελος συγχρονισμού δεν άλλαξε.
settings-sync-password-not-saved = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει τον κωδικό πρόσβασης, οπότε ο φάκελος συγχρονισμού δεν άλλαξε.
settings-sync-connect-nextcloud-title = Σύνδεση στο Nextcloud
settings-sync-connect-webdav-title = Σύνδεση σε διακομιστή WebDAV
settings-sync-connecting = Σύνδεση στο { $where }…
settings-sync-browser-title-server = Επιλέξτε έναν φάκελο στο { $host }
settings-sync-browser-title-cloud = Επιλέξτε έναν φάκελο στο { $service }
settings-sync-browser-loading = Φόρτωση…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Ρύθμιση του { $service } σας…
settings-sync-browser-empty = Κανένας φάκελος
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Κανένας φάκελος ακόμη. Το { -brand-short-name } βλέπει μόνο τους φακέλους που δημιουργεί το ίδιο στο Google Drive σας.
settings-sync-browser-creating = Δημιουργία του «{ $name }»…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Επαναφορά από αντίγραφο ασφαλείας
settings-sync-restore-body = Επικολλήστε το εφεδρικό κλειδί. Το { -brand-short-name } ελέγχει το εφεδρικό κλειδί με βάση το { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Εφεδρικό κλειδί
settings-sync-restore-invalid = Ένα εφεδρικό κλειδί έχει 52 γράμματα και αριθμούς.
settings-sync-restore-confirm = Επαναφορά
settings-sync-restore-checking = Έλεγχος του εφεδρικού κλειδιού…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Επαναφορά των δεδομένων που υπήρχαν πριν από την αναβάθμιση;
settings-sync-restore-update-body = Το { -brand-short-name } επανεκκινείται με τα δεδομένα συγχρονισμού που είχε αυτή η συσκευή πριν από την ενημέρωση. Οι αλλαγές που κάνατε σε αυτήν τη συσκευή μετά την ενημέρωση, μαζί με τις κλεισμένες καρτέλες, χάνονται, εκτός αν τις έχει συγχρονίσει άλλη συσκευή με αυτήν την ενημέρωση.
settings-sync-restore-update-confirm = Επαναφορά και επανεκκίνηση
settings-sync-restore-update-no-restart-title = Το { -brand-short-name } δεν μπορεί να επανεκκινηθεί αυτήν τη στιγμή
settings-sync-restore-update-no-restart-body = Τα δεδομένα συγχρονισμού σας πριν από την ενημέρωση δεν επαναφέρθηκαν.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Συγχρονισμός: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Μόνο σε αυτήν τη συσκευή

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Τα Workspace σας μπορούν να συγχρονίζονται απευθείας με τις άλλες σας συσκευές, ώστε οι αλλαγές να φτάνουν μέσα σε λίγα δευτερόλεπτα στο ίδιο δίκτυο ή σε ιδιωτικό δίκτυο όπως το Tailscale. Το { -brand-short-name } συνεχίζει να συγχρονίζει και μέσω του φακέλου συγχρονισμού.
settings-sync-crosslink-switch = Ενεργοποίηση Crosslink Sync
settings-sync-crosslink-switch-description = Το Crosslink Sync πρέπει να είναι ενεργοποιημένο σε κάθε συσκευή.
settings-sync-places-switch = Συνέχεια από εκεί που σταματήσατε
settings-sync-places-switch-description = Όταν μεταβαίνετε σε μια καρτέλα που διαβάζατε σε άλλη συσκευή, η σελίδα κυλά στο σημείο όπου σταματήσατε.
settings-sync-devices-heading = Οι συσκευές σας
settings-sync-devices-description = Αυτές οι συσκευές συγχρονίζουν τα Workspace σας. Οι άλλες σας συσκευές εμφανίζουν το όνομα που πληκτρολογείτε για αυτήν τη συσκευή.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Όνομα αυτής της συσκευής
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Αυτή η συσκευή
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Απευθείας σύνδεση
settings-sync-devices-none = Καμία άλλη συσκευή δεν συγχρονίζει ακόμη με αυτήν τη συσκευή.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Αυτή η συσκευή

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = Το { -brand-short-name } εμφανίζει έναν κωδικό που θα πληκτρολογήσετε στη νέα συσκευή. Και οι δύο συσκευές πρέπει να συγχρονίζουν με το { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Στη νέα συσκευή, μεταβείτε στις Ρυθμίσεις › Συγχρονισμός και συσκευές, επιλέξτε «Εισαγωγή κωδικού…» και πληκτρολογήστε αυτόν τον κωδικό.
settings-sync-offer-making = Δημιουργία κωδικού…
settings-sync-offer-ready = Ο κωδικός ισχύει για μία ώρα.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Λήγει σε { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Ο κωδικός έληξε. Για νέο κωδικό, επιλέξτε ξανά «Προσθήκη συσκευής…».
settings-sync-offer-used = Η νέα συσκευή χρησιμοποίησε τον κωδικό.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Αντιγράφηκε
settings-sync-offer-not-copied = Το { -brand-short-name } δεν μπόρεσε να αντιγράψει τον κωδικό. Ο κωδικός είναι επιλεγμένος.
settings-sync-offer-not-withdrawn = Το { -brand-short-name } δεν μπόρεσε να ακυρώσει τον κωδικό. Ο κωδικός λήγει μέσα στην ώρα.
settings-sync-offer-folder-gone = Το { -brand-short-name } δεν βρίσκει τον φάκελο συγχρονισμού.
settings-sync-offer-folder-unreachable = Το { -brand-short-name } δεν έχει πρόσβαση στον φάκελο συγχρονισμού.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Εισαγωγή κωδικού
settings-sync-claim-body = Σε μια συσκευή που συγχρονίζει αυτήν τη στιγμή σε αυτήν τη θέση, μεταβείτε στις Ρυθμίσεις › Συγχρονισμός και συσκευές › Προσθήκη συσκευής. Και οι δύο συσκευές πρέπει να συγχρονίζουν με το { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Κωδικός
settings-sync-claim-invalid = Ένας κωδικός έχει 12 γράμματα και αριθμούς, όπως K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Εισαγωγή κωδικού
settings-sync-claim-looking = Αναζήτηση του κωδικού…
settings-sync-claim-joining = Σύνδεση…
settings-sync-claim-no-match = Ο κωδικός δεν λειτούργησε. Ελέγξτε τον κωδικό ή ζητήστε νέο.
settings-sync-claim-unreadable = Το { -brand-short-name } δεν μπορεί να διαβάσει τον φάκελο συγχρονισμού.
settings-sync-claim-folder-gone = Το { -brand-short-name } δεν βρίσκει το { $folder }. Αν το { $folder } βρίσκεται σε μονάδα δίσκου, συνδέστε τη μονάδα.
settings-sync-claim-folder-unreachable = Το { -brand-short-name } δεν έχει πρόσβαση στο { $folder }. Το { -brand-short-name } συνεχίζει να αναζητά τον κωδικό μέχρι το { $folder } να γίνει προσβάσιμο.
settings-sync-claim-waiting = Το { -brand-short-name } δεν έχει βρει ακόμη τον κωδικό στο { $folder }. Ο κωδικός μπορεί να χρειαστεί λίγα λεπτά για να φτάσει στο { $folder }.
settings-sync-claim-found-key = Το { -brand-short-name } βρήκε το κλειδί συγχρονισμού σας στον φάκελο συγχρονισμού.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Ταχύτερος συγχρονισμός με το Crosslink Sync
settings-sync-direct-offer-body = Τα Workspace σας μπορούν να συγχρονίζονται απευθείας με τις άλλες σας συσκευές στο ίδιο δίκτυο, ώστε οι αλλαγές να φτάνουν μέσα σε λίγα δευτερόλεπτα. Η σύνδεση είναι ασφαλής και κρυπτογραφημένη.
settings-sync-direct-offer-turn-on = Ενεργοποίηση
settings-sync-direct-offer-not-now = Όχι τώρα

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Η σελίδα κύλησε στο σημείο όπου σταματήσατε στη συσκευή «{ $device }»
       *[near] Η σελίδα κύλησε κοντά στο σημείο όπου σταματήσατε στη συσκευή «{ $device }»
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Η σελίδα κύλησε στο σημείο όπου σταματήσατε στην άλλη σας συσκευή
       *[near] Η σελίδα κύλησε κοντά στο σημείο όπου σταματήσατε στην άλλη σας συσκευή
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Επιστροφή

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Μεταφέρατε το { -brand-short-name } σε αυτήν τη συσκευή;
settings-sync-moved-body = Το { -brand-short-name } χρησιμοποιήθηκε τελευταία σε άλλη συσκευή. Αν μεταφέρατε το { -brand-short-name } σε αυτήν τη συσκευή, το { -brand-short-name } συνεχίζει να συγχρονίζει ως η συσκευή από την οποία το μεταφέρατε. Αν θα συνεχίσετε να χρησιμοποιείτε και τις δύο συσκευές, το { -brand-short-name } συγχρονίζει αυτήν τη συσκευή ως νέα συσκευή.
settings-sync-moved-same-device = Ίδια συσκευή
settings-sync-moved-new-device = Νέα συσκευή

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Πρόσβαση πρακτόρων μέσω Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Συγχρονισμός
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Φάκελος σε αυτήν τη συσκευή…
settings-sync-choose-smb = Φάκελος σε διακομιστή SMB…
settings-sync-choose-webdav = Φάκελος σε διακομιστή WebDAV…
settings-sync-choose-nextcloud = Φάκελος στο Nextcloud…
settings-sync-choose-dropbox = Φάκελος στο Dropbox…
settings-sync-choose-onedrive = Φάκελος στο OneDrive…
settings-sync-choose-googledrive = Φάκελος στο Google Drive…
settings-sync-folder-label = Φάκελος συγχρονισμού
settings-sync-folder-change = Αλλαγή…
settings-sync-backup-missing = Δεν έχετε αποθηκεύσει αντίγραφο του κλειδιού συγχρονισμού σας.
settings-sync-backup-save = Αποθήκευση αντιγράφου…
# The title of the dialog that lists the places.
settings-sync-location-title = Πού να συγχρονίζει το { -brand-short-name };
settings-sync-location-cancel = Ακύρωση

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Επιλέξτε φάκελο
settings-sync-browser-new-folder = Νέος φάκελος…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Όνομα φακέλου
settings-sync-browser-create = Δημιουργία
settings-sync-browser-retry = Δοκιμή ξανά
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Πίσω
settings-sync-browser-cancel = Ακύρωση
settings-sync-browser-use = Χρήση αυτού του φακέλου

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Σύνδεση σε διακομιστή SMB
settings-sync-server-host = Διεύθυνση διακομιστή
settings-sync-server-share = Κοινόχρηστος φάκελος
settings-sync-server-user = Όνομα χρήστη
settings-sync-server-password = Κωδικός πρόσβασης
settings-sync-server-cancel = Ακύρωση
settings-sync-server-connect = Σύνδεση

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Τα δεδομένα συγχρονισμού σας μεταφέρθηκαν σε νέο σύστημα
settings-sync-before-update-note = Το { -brand-short-name } 0.1.0-rc.15 συγχρονίζει τα Workspace σας με νέο τρόπο και μετέφερε τα δεδομένα συγχρονισμού σας στο νέο σύστημα όταν κάνατε την ενημέρωση. Αν κάτι δεν φαίνεται σωστό, επιλέξτε Βοήθεια › Αποστολή σχολίων… και πείτε μας. Αν ο συγχρονισμός σταμάτησε να λειτουργεί, μπορείτε να επαναφέρετε τα δεδομένα συγχρονισμού που είχε αυτή η συσκευή πριν από την ενημέρωση.
settings-sync-before-update-restore = Επαναφορά των δεδομένων πριν από την αναβάθμιση…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Οι συσκευές σας
settings-sync-offer-open = Προσθήκη συσκευής…
settings-sync-offer-heading = Προσθήκη συσκευής
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Κωδικός μίας χρήσης
settings-sync-offer-copy = Αντιγραφή
settings-sync-offer-wait = Ο κωδικός μπορεί να χρειαστεί λίγα λεπτά για να φτάσει στη νέα συσκευή. Κρατήστε τις Ρυθμίσεις ανοικτές μέχρι να αρχίσει να συγχρονίζει η νέα συσκευή.
settings-sync-offer-warning = Όποιος έχει τον κωδικό και τον φάκελο συγχρονισμού μπορεί να διαβάσει και να αλλάξει τα Workspace σας.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Ακύρωση κωδικού

## The Sync key card

settings-sync-key-heading = Κλειδί συγχρονισμού
settings-sync-key-start-over = Έναρξη από την αρχή με νέο κλειδί συγχρονισμού…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Αυτή η συσκευή δεν έχει κλειδοθήκη. Το { -brand-short-name } φυλάσσει το κλειδί συγχρονισμού στο προφίλ του { -brand-short-name }.
