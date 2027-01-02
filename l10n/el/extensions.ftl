# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Εγκατάσταση από ιστοτόπους
extensions-install-warn = Προειδοποίηση όταν ένας ιστότοπος προσπαθεί να εγκαταστήσει επέκταση
extensions-updates-heading = Ενημερώσεις επεκτάσεων
extensions-updates-wait = Ημέρες αναμονής πριν από την εγκατάσταση ενημερώσεων επεκτάσεων
extensions-updates-wait-description = Η αναμονή δίνει στη Mozilla χρόνο να απενεργοποιήσει μια επιβλαβή ενημέρωση πριν φτάσει σε εσάς.
extensions-empty-title = Καμία επέκταση ακόμη
extensions-empty-body = Οι επεκτάσεις που εγκαθιστάτε εμφανίζονται σε αυτήν τη λίστα.
extensions-themes-empty-title = Κανένα θέμα ακόμη
extensions-themes-empty-body = Τα θέματα που εγκαθιστάτε εμφανίζονται σε αυτήν τη λίστα.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Εγκατάσταση επέκτασης από αρχείο
# The kind of file that dialog lists.
extensions-file-picker-filter = Επεκτάσεις

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Αφαίρεση
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Αφαίρεση του { $name }
extensions-other-add = Προσθήκη
# The button while the extension is being added.
extensions-other-adding = Προσθήκη…
# The accessible name of extensions-other-add.
extensions-other-add-label = Προσθήκη του { $name }
extensions-other-add-failed = Το { -brand-short-name } δεν μπόρεσε να προσθέσει το { $name }. Ελέγξτε τη σύνδεσή σας στο διαδίκτυο και δοκιμάστε ξανά.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Αφαίρεση του { $name };
extensions-remove-body = Το { -brand-short-name } διαγράφει το { $name } και τα δεδομένα του από αυτήν τη συσκευή.
extensions-remove-confirm = Αφαίρεση
# The status line once the extension or theme is gone.
extensions-removed = Το { $name } αφαιρέθηκε.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Επεκτάσεις
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Ρυθμίσεις
# The heading of the page's first card.
extensions-page-general-card = Επέκταση
extensions-page-run = Εκτέλεση αυτής της επέκτασης
extensions-page-private = Εκτέλεση σε ιδιωτικά παράθυρα
extensions-page-private-description = Το { $name } μπορεί να βλέπει τι κάνετε στα ιδιωτικά παράθυρα
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Ποτέ
extensions-page-private-never-description = Αυτή η επέκταση δεν μπορεί να εκτελείται σε ιδιωτικά παράθυρα
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Πάντα
extensions-page-private-always-description = Το { $name } χρειάζεται να εκτελείται σε ιδιωτικά παράθυρα
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Εκτέλεση σε αυτά τα Workspace
extensions-page-workspaces-description = Το { $name } μπορεί να διαβάζει και να αλλάζει τις σελίδες των καρτελών σας μόνο στα Workspace που ενεργοποιείτε
extensions-page-workspaces-all-on = Ενεργοποίηση όλων
extensions-page-workspaces-all-off = Απενεργοποίηση όλων
# The row that opens the extension's own settings.
extensions-page-options = Ρυθμίσεις επέκτασης
extensions-page-options-open = Άνοιγμα
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Ρυθμίσεις επέκτασης
extensions-page-options-show = Εμφάνιση ρυθμίσεων
extensions-page-options-private = Το { $name } δεν μπορεί να εκτελείται σε ιδιωτικά παράθυρα, οπότε οι ρυθμίσεις της επέκτασης εμφανίζονται μόνο όταν ανοίγετε τις Ρυθμίσεις σε παράθυρο που δεν είναι ιδιωτικό.
extensions-page-remove = Αφαίρεση του { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Αφαίρεση
extensions-page-remove-note = Η αφαίρεση του { $name } διαγράφει την επέκταση και τα δεδομένα της από αυτήν τη συσκευή.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Αυτόματη ενημέρωση αυτής της επέκτασης
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Ενημέρωση σε αναμονή
extensions-page-update-installs-on = Η έκδοση { $version } θα εγκατασταθεί στις { $date }
extensions-page-update-failed = Το { -brand-short-name } δεν μπόρεσε να εγκαταστήσει την ενημέρωση. Δοκιμάστε ξανά αργότερα.
extensions-page-update-now = Ενημέρωση τώρα
extensions-page-check = Αναζήτηση νεότερης έκδοσης αυτής της επέκτασης
extensions-page-check-now = Έλεγχος τώρα
extensions-page-check-checking = Έλεγχος…
extensions-page-check-installed = Το { -brand-short-name } εγκατέστησε την έκδοση { $version }
extensions-page-check-none = Η έκδοση { $version } είναι η νεότερη
extensions-page-check-failed = Το { -brand-short-name } δεν μπόρεσε να ελέγξει για ενημέρωση ή να την εγκαταστήσει. Δοκιμάστε ξανά αργότερα.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Δημιουργός
extensions-page-fact-version = Έκδοση
extensions-page-fact-updated = Τελευταία ενημέρωση
extensions-page-fact-homepage = Αρχική σελίδα

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Δικαιώματα
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Προαιρετικό
extensions-page-permissions-empty-title = Κανένα δικαίωμα
extensions-page-permissions-empty-body = Το { $name } δεν ζητά κανένα δικαίωμα.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Ιστότοποι όπου εκτελείται το { $name }
extensions-page-sites-every = Κάθε ιστότοπος
extensions-page-sites-except = Κάθε ιστότοπος εκτός από αυτούς
extensions-page-sites-only = Μόνο αυτοί οι ιστότοποι
extensions-page-sites-private-note = Δεν μπορείτε να αλλάξετε αυτούς τους ιστοτόπους σε ιδιωτικό παράθυρο.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Αφαίρεση του { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Ιστότοπος όπου εκτελείται το { $name }
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Ιστότοπος όπου δεν εκτελείται το { $name }
extensions-page-sites-add = Προσθήκη
extensions-page-sites-invalid = Εισαγάγετε έναν ιστότοπο όπως wikipedia.org ή επικολλήστε μια διεύθυνση.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Συντομεύσεις πληκτρολογίου για αυτήν την επέκταση
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Αλλαγή
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Καμία
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Νέα συντόμευση για: { $command }
extensions-shortcut-placeholder = Πατήστε τη νέα συντόμευση
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = Το { -brand-short-name } χρησιμοποιεί το { $shortcut }
extensions-shortcut-used-by-extension = Το { $name } χρησιμοποιεί το { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Κρατήστε πατημένο το ⌘, το ⌥ ή το ⌃ ενώ πατάτε το πλήκτρο
       *[other] Κρατήστε πατημένο το Ctrl ή το Alt ενώ πατάτε το πλήκτρο
    }
extensions-shortcut-invalid = Το { -brand-short-name } δεν μπορεί να χρησιμοποιήσει αυτό το πλήκτρο σε συντόμευση

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Διαδρομή πλοήγησης
# The round back button's tooltip and accessible name.
extensions-addons-back = Πίσω στις Ρυθμίσεις
# The link to Settings, beside the back button.
extensions-addons-crumb = Ρυθμίσεις
extensions-addons-source = Το { -brand-short-name } χρησιμοποιεί τον κατάλογο προσθέτων της Mozilla, οπότε η εύρεση ή η εγκατάσταση ενός προσθέτου ανοίγει το addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = Το { $name } δεν είναι διαθέσιμο σε αυτό το Workspace
extensions-off-on-site = Το { $name } είναι απενεργοποιημένο στο { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = Το { $name } ίσως δεν λειτουργεί όπως αναμένεται στο { -brand-short-name }. Το { $name } βλέπει μόνο τις καρτέλες του τρέχοντος Workspace.
extensions-compat-remove = Αφαίρεση
extensions-compat-keep = Διατήρηση

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Στις άλλες σας συσκευές έχετε επεκτάσεις που δεν υπάρχουν σε αυτήν τη συσκευή.
extensions-sync-notice-themes = Στις άλλες σας συσκευές έχετε θέματα που δεν υπάρχουν σε αυτήν τη συσκευή.
extensions-sync-notice-both = Στις άλλες σας συσκευές έχετε επεκτάσεις και θέματα που δεν υπάρχουν σε αυτήν τη συσκευή.
extensions-sync-notice-show-extensions = Εμφάνιση επεκτάσεων
extensions-sync-notice-show-themes = Εμφάνιση θεμάτων
extensions-sync-notice-off = Να μην εμφανιστεί ξανά
extensions-sync-remove-title = Αφαίρεση του { $name };
extensions-sync-remove-body-extension = Οι άλλες σας συσκευές διατηρούν την επέκταση, εκτός αν την αφαιρέσετε από όλες τις συσκευές.
extensions-sync-remove-warning-extension = Η αφαίρεση της επέκτασης από όλες τις συσκευές διαγράφει και τις συγχρονισμένες ρυθμίσεις της επέκτασης.
extensions-sync-remove-body-theme = Οι άλλες σας συσκευές διατηρούν το θέμα, εκτός αν το αφαιρέσετε από όλες τις συσκευές.
extensions-sync-remove-here = Αφαίρεση από αυτήν τη συσκευή
extensions-sync-remove-everywhere = Αφαίρεση από όλες τις συσκευές

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = Δεν ήταν δυνατή η εγκατάσταση του { $name }: είστε εκτός σύνδεσης.
extensions-password-manager-install-failed-download = Δεν ήταν δυνατή η εγκατάσταση του { $name }: η λήψη απέτυχε.
extensions-password-manager-try-again = Δοκιμή ξανά

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = Στην εφαρμογή, Αρχείο › Εισαγωγή (σε Windows και Linux, ⋯ › Εισαγωγή) και έπειτα επιλέξτε το πρόγραμμα περιήγησης από το οποίο προήλθε το αρχείο.
extensions-password-manager-import-bitwarden = Στη διαδικτυακή κρύπτη, Εργαλεία › Εισαγωγή και έπειτα επιλέξτε ως μορφή το πρόγραμμα περιήγησης από το οποίο προήλθε το αρχείο.
extensions-password-manager-import-dashlane = Στη διαδικτυακή εφαρμογή του Dashlane, Import data.
extensions-password-manager-import-icloud = Στην εφαρμογή «Κωδικοί», Αρχείο › Εισαγωγή κωδικών από αρχείο…
extensions-password-manager-import-keepassxc = Βάση δεδομένων › Εισαγωγή… › CSV και έπειτα ελέγξτε τις στήλες.
extensions-password-manager-import-lastpass = Στη διαδικτυακή κρύπτη, Advanced options › Import και έπειτα επιλέξτε το πρόγραμμα περιήγησης από το οποίο προήλθε το αρχείο.
extensions-password-manager-import-nordpass = Settings › Import items και έπειτα επιλέξτε το πρόγραμμα περιήγησης από το οποίο προήλθε το αρχείο.
extensions-password-manager-import-protonpass = Στην επέκταση, Ρυθμίσεις › Εισαγωγή και έπειτα επιλέξτε το πρόγραμμα περιήγησης από το οποίο προήλθε το αρχείο.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Εγκατεστημένες επεκτάσεις
extensions-install-file = Εγκατάσταση από αρχείο…
extensions-find-more = Εύρεση περισσότερων επεκτάσεων
extensions-other-heading = Στις άλλες σας συσκευές
extensions-other-note = Το { -brand-short-name } εγκαθιστά μια επέκταση ή ένα θέμα από τις άλλες σας συσκευές μόνο όταν προσθέσετε την επέκταση ή το θέμα σε αυτήν τη συσκευή.
extensions-themes-heading = Θέματα
extensions-themes-find-more = Εύρεση περισσότερων θεμάτων
