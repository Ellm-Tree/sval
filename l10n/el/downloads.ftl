# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Λήψεις
downloads-clear-list = Απαλοιφή λίστας
# The name of the switch between the two views below.
downloads-views-label = Εμφάνιση λήψεων από
downloads-view-this-workspace = Αυτό το Workspace
downloads-view-all-workspaces = Όλα τα Workspace

## The panel with no downloads to list

downloads-empty-title = Καμία λήψη ακόμη
downloads-empty-title-this-workspace = Καμία λήψη σε αυτό το Workspace
downloads-empty-body-any-workspace = Τα αρχεία που κατεβάζετε σε οποιοδήποτε Workspace εμφανίζονται σε αυτήν τη λίστα.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Τα αρχεία που κατεβάζετε σε αυτό το παράθυρο εμφανίζονται σε αυτήν τη λίστα.
downloads-empty-body-elsewhere = Τα άλλα σας Workspace έχουν λήψεις.
downloads-empty-show-all = Εμφάνιση όλων των Workspace

## The button beside a download, and the row's menu

downloads-action-show = Εμφάνιση στον φάκελο
downloads-action-cancel = Ακύρωση λήψης
downloads-action-retry = Δοκιμή ξανά
downloads-action-review = Έλεγχος λήψης
downloads-remove-from-list = Αφαίρεση από τη λίστα
downloads-menu-pause = Παύση
downloads-menu-resume = Συνέχεια
downloads-menu-open = Άνοιγμα
downloads-menu-go-to-page = Μετάβαση στη σελίδα λήψης
downloads-menu-copy-link = Αντιγραφή συνδέσμου λήψης
downloads-menu-delete-file = Διαγραφή αρχείου

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Έναρξη
downloads-status-transfer-rate = { $transfer } με { $rate }
downloads-status-left = Απομένουν { $time }
downloads-status-left-rate = Απομένουν { $time } με { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Απομένουν λίγα δευτερόλεπτα
downloads-status-left-soon-rate = Απομένουν λίγα δευτερόλεπτα με { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Ανοίγει σε { $time }
downloads-status-opens-soon = Ανοίγει σε λίγα δευτερόλεπτα
downloads-status-opens-when-done = Ανοίγει μόλις ολοκληρωθεί
downloads-status-paused = Σε παύση στα { $transfer }
downloads-status-done = Ολοκληρώθηκε
downloads-status-done-size-site = { $size } από το { $site }
downloads-status-done-site = Από το { $site }
downloads-status-missing = Το αρχείο μετακινήθηκε ή λείπει
downloads-status-deleted = Το αρχείο διαγράφηκε
downloads-status-failed = Η λήψη απέτυχε
downloads-status-canceled = Ακυρώθηκε

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/δ
downloads-duration-seconds = { $seconds } δ
downloads-duration-minutes = { $minutes } λ
downloads-duration-hours = { $hours } ώ
downloads-duration-hours-minutes = { $hours } ώ { $minutes } λ

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Από το Workspace «{ $name }»
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Από το Workspace «{ $name }» (Workspace πράκτορα)
downloads-from-deleted-workspace = Από ένα Workspace που διαγράφηκε
downloads-from-unknown-tab = Από μια καρτέλα που το { -brand-short-name } δεν μπόρεσε να βρει
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Άγνωστο Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = Το { $site } προσπαθεί να κατεβάσει πολλαπλά αρχεία.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Για τις λήψεις του { $site } έχει οριστεί «Οριστική απόρριψη».
downloads-stopped-status = Το { -brand-short-name } σταμάτησε τη λήψη.
downloads-stopped-allow-once = Αποδοχή μία φορά
downloads-stopped-always-allow = Πάντα αποδοχή
downloads-stopped-dont-allow = Απόρριψη
downloads-stopped-never-allow = Οριστική απόρριψη
downloads-stopped-site-settings = Ρυθμίσεις ιστοτόπου

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Πίσω
downloads-review-learn-more = Μάθετε περισσότερα
downloads-review-delete = Διαγραφή αρχείου
downloads-review-open = Άνοιγμα αρχείου
downloads-review-allow = Αποδοχή λήψης
downloads-blocked-parental-status = Αποκλείστηκε από τον γονικό έλεγχο
downloads-blocked-parental-title = Αποκλείστηκε από τον γονικό έλεγχο
downloads-blocked-parental-body = Ο γονικός έλεγχος σε αυτήν τη συσκευή δεν επιτρέπει αυτό το αρχείο.
downloads-blocked-organization-status = Αποκλείστηκε από τον οργανισμό σας
downloads-blocked-organization-title = Ο οργανισμός σας απέκλεισε αυτό το αρχείο
downloads-blocked-organization-body = Το λογισμικό ασφαλείας του οργανισμού σας δεν επιτρέπει αυτό το αρχείο σε αυτήν τη συσκευή.
downloads-flagged-organization-status = Επισημάνθηκε από τον οργανισμό σας
downloads-flagged-organization-title = Ο οργανισμός σας επισήμανε αυτό το αρχείο
downloads-flagged-organization-body = Το λογισμικό ασφαλείας του οργανισμού σας προειδοποιεί για αυτό το αρχείο. Επιτρέψτε τη λήψη μόνο αν εμπιστεύεστε τον ιστότοπο από τον οποίο προήλθε το αρχείο.
downloads-uncommon-status = Δεν κατεβαίνει συχνά
downloads-uncommon-title = Αυτό το αρχείο δεν κατεβαίνει συχνά
downloads-uncommon-body = Λίγοι κατεβάζουν αυτό το αρχείο, οπότε το { -brand-short-name } δεν μπορεί να κρίνει αν το αρχείο είναι ασφαλές. Επιτρέψτε τη λήψη μόνο αν εμπιστεύεστε τον ιστότοπο από τον οποίο προήλθε το αρχείο.
downloads-unwanted-status = Ίσως είναι ανεπιθύμητο λογισμικό
downloads-unwanted-title = Αυτό το αρχείο ίσως είναι ανεπιθύμητο λογισμικό
downloads-unwanted-body = Το ανεπιθύμητο λογισμικό μπορεί να αλλάξει τη συσκευή ή τις ρυθμίσεις σας με τρόπους που δεν ζητήσατε.
downloads-insecure-status = Λήφθηκε χωρίς κρυπτογράφηση
downloads-insecure-title = Αυτό το αρχείο ήρθε μέσω σύνδεσης χωρίς κρυπτογράφηση
downloads-insecure-body = Κάποιος στο δίκτυό σας θα μπορούσε να έχει αλλάξει το αρχείο πριν φτάσει σε εσάς. Αν ο ιστότοπος προσφέρει το αρχείο σε διεύθυνση https, κατεβάστε το αρχείο από εκείνη τη διεύθυνση.
downloads-harmful-status = Γνωστό ως επιβλαβές
downloads-harmful-title = Αυτό το αρχείο μπορεί να βλάψει τη συσκευή σας
downloads-harmful-body = Αυτό το αρχείο είναι γνωστό ως επιβλαβές.
