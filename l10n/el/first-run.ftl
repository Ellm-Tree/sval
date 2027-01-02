# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Καλώς ήλθατε στο { -brand-short-name }
first-run-back = Πίσω
first-run-later = Παράλειψη ρύθμισης
first-run-quit = Τερματισμός του { -brand-short-name }
first-run-continue = Συνέχεια
first-run-start-browsing = Έναρξη περιήγησης
first-run-try-again = Δοκιμή ξανά
first-run-cancel = Ακύρωση
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Πρόοδος ρύθμισης
# "Continue" is the label of first-run-continue.
first-run-step-failed = Κάτι πήγε στραβά. Κάντε κλικ στο «Συνέχεια» για να δοκιμάσετε ξανά.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Γλώσσα
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Πρόοδος λήψης
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = Το { -brand-short-name } δεν μπόρεσε να κατεβάσει τη γλώσσα { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Καλώς ήλθατε στο { -brand-short-name }
first-run-intro-welcome-body = Ρίξτε μια γρήγορη ματιά στο πώς λειτουργεί το { -brand-short-name }.
first-run-intro-workspaces-heading = Οι καρτέλες σας βρίσκονται σε Workspace
first-run-intro-workspaces-body = Ένα Workspace περιέχει τις καρτέλες και τις ομάδες για ό,τι δουλεύετε κάθε φορά. Με την εναλλαγή πάνω από τις καρτέλες σας μετακινείστε από το ένα Workspace στο άλλο. Με τα Split βλέπετε καρτέλες δίπλα δίπλα.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Πατήστε { $keys } για να ανοίξετε το Launcher
first-run-intro-launcher-body = Πληκτρολογήστε για να κάνετε αναζήτηση στον ιστό, να μεταβείτε σε οποιαδήποτε ανοικτή καρτέλα σε οποιοδήποτε Workspace ή να εκτελέσετε μια εντολή. Με τις συντομεύσεις @ κάνετε αναζήτηση σε συγκεκριμένους ιστοτόπους.
first-run-intro-data-heading = Τα δεδομένα σας μένουν δικά σας
first-run-intro-data-body = Το { -brand-short-name } αποκλείει τους τρόπους με τους οποίους σας παρακολουθούν οι εταιρείες. Οι καρτέλες σας συγχρονίζονται μέσω αποθηκευτικού χώρου που ελέγχετε εσείς και το { -brand-short-name } δεν συλλέγει προσωπικά δεδομένα. Ένας βοηθός ΤΝ σε αυτήν τη συσκευή μπορεί να χρησιμοποιεί το { -brand-short-name } μόνο αν το θέλετε, διαφορετικά η ΤΝ μπορεί να είναι εντελώς ανενεργή.
first-run-intro-next = Επόμενο
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Ας ξεκινήσουμε
first-run-intro-skip = Παράλειψη

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Νέα καρτέλα
first-run-scene-work-name = Δουλειά
first-run-scene-work-tab-roadmap = Πλάνο τριμήνου
first-run-scene-work-tab-inbox = Εισερχόμενα
# Two tabs shown side by side.
first-run-scene-work-split-review = Έλεγχος σχεδίου
first-run-scene-work-split-spec = Προδιαγραφές
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Λανσάρισμα
first-run-scene-work-group-tab-press = Δελτίο τύπου
first-run-scene-work-group-tab-status = Σελίδα κατάστασης
first-run-scene-home-name = Σπίτι
first-run-scene-home-tab-groceries = Ψώνια
first-run-scene-home-tab-bill = Λογαριασμός ρεύματος
first-run-scene-home-tab-recipes = Γρήγορες συνταγές
first-run-scene-home-group-name = Κήπος
first-run-scene-home-group-tab-seeds = Παραγγελία σπόρων
first-run-scene-home-group-tab-tomato = Φροντίδα ντομάτας
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Ταξίδι στη Λισαβόνα
first-run-scene-trip-tab-flights = Πτήσεις
first-run-scene-trip-tab-apartment = Διαμέρισμα στην Αλφάμα
first-run-scene-trip-tab-tram = Δρομολόγια τραμ 28
first-run-scene-trip-group-name = Φαγητό
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = λισαβόνα
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = λισα
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Λισαβόνα: διαμέρισμα στην Αλφάμα
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Τραμ 28 · Τα τραμ στη Λισαβόνα
first-run-scene-launcher-suggestion-weather = λισαβόνα καιρός τον μάιο
first-run-scene-launcher-suggestion-train = λισαβόνα πόρτο τρένο
# What the picture types to search a map site.
first-run-scene-launcher-site-query = αλφάμα

## The first step's question

first-run-question-heading = Χρησιμοποιείτε το { -brand-short-name } για πρώτη φορά;
first-run-question-new = Πρώτη φορά χρησιμοποιώ το { -brand-short-name }
first-run-question-new-detail = Ρυθμίστε το { -brand-short-name } σε αυτήν τη συσκευή.
first-run-question-join = Χρησιμοποιώ το { -brand-short-name } σε άλλη συσκευή
first-run-question-join-detail = Φέρτε τα Workspace σας σε αυτήν τη συσκευή.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Επιλέξτε τον φάκελο στον οποίο συγχρονίζει η άλλη σας συσκευή
first-run-join-folder-body = Το { -brand-short-name } αναζητά τα Workspace σας σε αυτόν τον φάκελο.
first-run-choose-folder = Επιλογή φακέλου…
first-run-connect-smb = Σύνδεση σε διακομιστή SMB…
first-run-connect-webdav = Σύνδεση σε διακομιστή WebDAV…
first-run-connect-cloud = Σύνδεση στο { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Ρύθμιση συγχρονισμού μέσω { $where }…
first-run-connecting = Σύνδεση στο { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Έγινε σύνδεση στο { $where }
first-run-folder-chosen = Ο φάκελος επιλέχθηκε
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Αλλαγή
first-run-choose-another = Επιλογή άλλου φακέλου
first-run-send-report = Αποστολή αναφοράς…
first-run-start-new-instead = Έναρξη από την αρχή
first-run-start-syncing-here = Έναρξη συγχρονισμού εδώ
first-run-folder-empty = Καμία άλλη συσκευή δεν συγχρονίζει σε αυτόν τον φάκελο.
first-run-folder-empty-icloud = Καμία άλλη συσκευή δεν συγχρονίζει σε αυτόν τον φάκελο. Αν μόλις ρυθμίσατε το iCloud Drive σε αυτήν τη συσκευή, ίσως τα αρχεία σας κατεβαίνουν ακόμη.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Σύνδεση σε διακομιστή WebDAV
first-run-nextcloud-heading = Σύνδεση στο Nextcloud
first-run-smb-heading = Σύνδεση σε διακομιστή SMB
first-run-smb-host = Διεύθυνση διακομιστή
# The name of a shared folder on the server.
first-run-smb-share = Κοινόχρηστος φάκελος
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Shared
first-run-smb-user = Όνομα χρήστη
first-run-smb-password = Κωδικός πρόσβασης
first-run-smb-connect = Σύνδεση
first-run-smb-choose = Επιλέξτε έναν φάκελο στο { $host }
first-run-smb-not-kept = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει τον κωδικό πρόσβασης, οπότε το { -brand-short-name } δεν χρησιμοποίησε τον φάκελο.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Επιλέξτε έναν φάκελο στο { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Πίσω
first-run-cloud-new-folder = Νέος φάκελος…
first-run-cloud-folder-name = Όνομα φακέλου
first-run-cloud-create = Δημιουργία
first-run-cloud-use = Χρήση αυτού του φακέλου
first-run-cloud-loading = Φόρτωση…
first-run-cloud-creating = Δημιουργία του «{ $name }»…
first-run-cloud-setting-up = Ρύθμιση του { $name } σας…
first-run-cloud-empty = Κανένας φάκελος
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Κανένας φάκελος ακόμη. Το { -brand-short-name } βλέπει μόνο τους φακέλους που δημιουργεί το ίδιο στο Google Drive σας.
first-run-cloud-sign-in-failed = Το { -brand-short-name } δεν μπόρεσε να συνδεθεί στο { $name }.
first-run-cloud-not-kept = Το { -brand-short-name } δεν μπόρεσε να αποθηκεύσει τη σύνδεση στο { $name }, οπότε το { -brand-short-name } δεν χρησιμοποίησε τον φάκελο.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Πληκτρολογήστε τον κωδικό από την άλλη σας συσκευή
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Στην άλλη σας συσκευή, μεταβείτε στις Ρυθμίσεις › Συγχρονισμός και συσκευές › Οι συσκευές σας και επιλέξτε «Προσθήκη συσκευής…» για να εμφανιστεί ένας κωδικός.
first-run-code-label = Κωδικός
first-run-code-wrong = Αυτός ο κωδικός δεν λειτούργησε. Ελέγξτε τον κωδικό στην άλλη σας συσκευή και πληκτρολογήστε τον ξανά.
first-run-waiting-for-service = Αναμονή για συγχρονισμό του { $service } από την άλλη σας συσκευή…
first-run-waiting = Αναμονή για την άλλη σας συσκευή…
first-run-waiting-note-service = Αυτό μπορεί να διαρκέσει λίγα λεπτά. Η άλλη σας συσκευή πρέπει επίσης να αποθηκεύει στο { $folder }.
first-run-waiting-note = Η άλλη σας συσκευή πρέπει επίσης να αποθηκεύει στο { $folder }.
first-run-use-backup = Επαναφορά από αντίγραφο ασφαλείας
first-run-join-backup-heading = Πληκτρολογήστε το εφεδρικό κλειδί σας
first-run-join-backup-body = Το { -brand-short-name } σάς έδειξε αυτό το κλειδί όταν ρυθμίσατε τον συγχρονισμό. Αναζητήστε το κλειδί στην εφαρμογή διαχείρισης κωδικών πρόσβασης που χρησιμοποιείτε ή στο αρχείο ή την εκτύπωση που αποθηκεύσατε.
first-run-backup-label = Εφεδρικό κλειδί
first-run-adopting = Άνοιγμα των καρτελών και των ρυθμίσεών σας…
first-run-joined = Οι καρτέλες και οι ρυθμίσεις σας είναι εδώ.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Ο φάκελος δεν υπάρχει πλέον. Αν ο φάκελος βρίσκεται σε μονάδα δικτύου ή μονάδα USB, συνδέστε ξανά τη μονάδα.
first-run-problem-denied = Το { -brand-short-name } δεν έχει δικαίωμα να αλλάζει αρχεία στον φάκελο.
first-run-problem-offline = Το { -brand-short-name } δεν μπορεί να διαβάσει τον φάκελο. Αν ο φάκελος βρίσκεται σε μονάδα δικτύου, ελέγξτε ότι είστε συνδεδεμένοι στο δίκτυο.
first-run-problem-too-large = Το { -brand-short-name } δεν μπορεί να ανοίξει ένα αρχείο του φακέλου, επειδή το αρχείο είναι πολύ μεγάλο.
first-run-problem-bug = Το { -brand-short-name } δεν μπορεί να ανοίξει τις καρτέλες και τις ρυθμίσεις σας. Πρόκειται για πρόβλημα του { -brand-short-name }. Στείλτε μια αναφορά, ώστε να διορθωθεί το πρόβλημα.

## Importing from another browser

first-run-import-heading = Φέρτε τα στοιχεία σας από άλλο πρόγραμμα περιήγησης
first-run-import-body = Οι ανοικτές σας καρτέλες φτάνουν σε Workspace. Κάθε προφίλ ή Space γίνεται ένα Workspace του { -brand-short-name }. Οι σελιδοδείκτες σας πηγαίνουν στο μενού Αγαπημένων του { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Έρχεται και η κάρτα σας από το Arc, μαζί με τα χρόνια σας στο Arc. Μπορείτε να δείτε την κάρτα όταν ολοκληρωθεί η ρύθμιση.

## The first Workspace

first-run-workspace-heading = Δώστε όνομα στο πρώτο σας Workspace
first-run-workspace-body = Ένα Workspace περιέχει τις καρτέλες και τις ομάδες για ό,τι δουλεύετε κάθε φορά.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Προεπιλεγμένο Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Επιλέξτε μηχανή αναζήτησης
first-run-search-join-body = Η άλλη σας συσκευή χρησιμοποιεί το { $engine }, οπότε το { -brand-short-name } το όρισε ως προεπιλογή και εδώ.
first-run-search-detail-ddg = Δεν σας παρακολουθεί. Οι διαφημίσεις αφορούν μόνο ό,τι αναζητάτε.
first-run-search-detail-startpage = Τα αποτελέσματα της Google, χωρίς να σας παρακολουθεί η Google.
first-run-search-detail-brave = Δικά της αποτελέσματα. Δεν δημιουργεί προφίλ για εσάς.
first-run-search-detail-kagi = Επί πληρωμή, χωρίς διαφημίσεις. Μπορείτε να ανεβάζετε ή να κατεβάζετε ιστοτόπους στην κατάταξη.
first-run-search-detail-google = Τα περισσότερα αποτελέσματα. Σας παρακολουθεί για να εμφανίζει διαφημίσεις.
first-run-search-detail-bing = Η αναζήτηση της Microsoft. Σας παρακολουθεί για να εμφανίζει διαφημίσεις.
first-run-search-detail-ecosia = Χρησιμοποιεί τα κέρδη της για να φυτεύει δέντρα.
first-run-search-detail-qwant = Με έδρα στην Ευρώπη. Δεν διατηρεί το ιστορικό των αναζητήσεών σας.
first-run-search-detail-perplexity = Απαντήσεις από ΤΝ, με συνδέσμους προς τις πηγές.
first-run-search-detail-wikipedia = Αναζήτηση μόνο στη Wikipedia.
first-run-search-kagi = Το Kagi χρειάζεται λογαριασμό.
first-run-search-kagi-sign-in = Σύνδεση στο Kagi
first-run-search-kagi-open = Άνοιξε ένα νέο παράθυρο. Συνδεθείτε στο Kagi εκεί.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Άνοιγμα ξανά
first-run-search-kagi-signed-in = Συνδεθήκατε στο Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Συνδεθείτε ή εγγραφείτε στο Kagi. Αυτό το παράθυρο κλείνει μόνο του όταν τελειώσετε.

## How much to block

first-run-privacy-heading = Πόσα να αποκλείει το { -brand-short-name };
first-run-privacy-off = Χωρίς φραγή
first-run-privacy-off-detail = Οι ιστότοποι φορτώνουν κάθε διαφήμιση και ιχνηλάτη που ζητούν.
first-run-privacy-balanced = Ισορροπημένη φραγή
first-run-privacy-balanced-detail = Αποκλείει διαφημίσεις και ιχνηλάτες. Οι περισσότεροι ιστότοποι λειτουργούν κανονικά.
first-run-privacy-strict = Αυστηρή φραγή
first-run-privacy-strict-detail = Αποκλείει επίσης αναδυόμενα μηνύματα για cookie, κουμπιά κοινωνικών δικτύων και ιχνηλάτες σε συνδέσμους. Ορισμένοι ιστότοποι ίσως δυσλειτουργούν.
first-run-privacy-always-on = Ό,τι κι αν επιλέξετε, το { -brand-short-name } θα συνεχίσει να σας προειδοποιεί για ιστοτόπους απάτης και κακόβουλου λογισμικού.

## The password manager

first-run-password-manager-heading = Ποια εφαρμογή διαχείρισης κωδικών πρόσβασης χρησιμοποιείτε;
first-run-password-manager-body = Το { -brand-short-name } δεν διατηρεί τους κωδικούς πρόσβασής σας. Επιλέξτε την εφαρμογή διαχείρισης κωδικών σας και το { -brand-short-name } θα εγκαταστήσει την επέκτασή της.
# The last choice, after the password managers' names.
first-run-password-manager-none = Καμία από αυτές
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Δεν εγκαταστάθηκε καμία επέκταση κωδικών πρόσβασης. Μπορείτε να επιλέξετε μία αργότερα στις Ρυθμίσεις › Κωδικοί πρόσβασης › Εφαρμογή διαχείρισης κωδικών πρόσβασης.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Μερικά ακόμη
first-run-more-body = Μπορείτε να αλλάξετε αυτές τις επιλογές αργότερα στις Ρυθμίσεις.
first-run-more-on = Ενεργό
first-run-more-off = Ανενεργό
first-run-more-panel-side-title = Πλαίσιο Workspace
first-run-more-panel-side-text = Επιλέξτε σε ποια πλευρά του παραθύρου θα βρίσκεται το πλαίσιο Workspace.
first-run-more-panel-side-left = Αριστερά
first-run-more-panel-side-right = Δεξιά
first-run-more-toolbar-title = Γραμμή διευθύνσεων
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Επιλέξτε πού θα βρίσκεται η γραμμή διευθύνσεων. Το Zero-G κάνει τη γραμμή διευθύνσεων να αιωρείται πάνω από τη σελίδα και κρύβει το πλαίσιο Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = Επάνω
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Πλαίσιο
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Βοηθοί ΤΝ
first-run-more-agents-text = Επιτρέψτε στους βοηθούς ΤΝ αυτής της συσκευής να χρησιμοποιούν το { -brand-short-name }. Εξακολουθείτε να εγκρίνετε πρώτα κάθε βοηθό.
# A checkbox under the AI assistants setting.
first-run-more-tools = Να μπορούν οι ιστότοποι να προσφέρουν εργαλεία στους βοηθούς ΤΝ
first-run-more-tools-detail = Ένας ιστότοπος μπορεί να προσφέρει εργαλεία στους πράκτορες, όπως αναζήτηση σε ένα κατάστημα ή σύγκριση προϊόντων. Εγκρίνετε πρώτα κάθε ιστότοπο.
first-run-more-default-browser-title = Προεπιλεγμένο πρόγραμμα περιήγησης
first-run-more-default-browser-text = Ορίστε το { -brand-short-name } ως το προεπιλεγμένο σας πρόγραμμα περιήγησης.
first-run-more-default-browser-yes = Ναι
first-run-more-default-browser-no = Όχι
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Συγχρονίστε τα Workspace σας απευθείας με τις άλλες σας συσκευές, ώστε οι αλλαγές να φτάνουν μέσα σε λίγα δευτερόλεπτα στο ίδιο δίκτυο ή σε ιδιωτικό δίκτυο όπως το Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Καλώς ήλθατε, { $title }.
first-run-welcome-card = Καλώς ήλθατε στο { -brand-short-name }! Αυτή είναι η Κάρτα { -brand-short-name } σας, ένα διασκεδαστικό ενθύμιο για τον ερχομό σας στο { -brand-short-name }. Ελπίζουμε να τη χαρείτε. Παρακαλούμε στείλτε μας τα σχόλιά σας, αν έχετε.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Καλώς ήλθατε στο { -brand-short-name }! Αυτή είναι η Κάρτα { -brand-short-name } σας, ένα διασκεδαστικό ενθύμιο για τον ερχομό σας στο { -brand-short-name }. Επειδή χρησιμοποιούσατε το Arc, μεταφέραμε τα στοιχεία της κάρτας σας από το Arc. Ελπίζουμε να χαρείτε την Κάρτα { -brand-short-name } σας. Παρακαλούμε στείλτε μας τα σχόλιά σας, αν έχετε.
first-run-welcome-sync-new = Προς το παρόν, οι καρτέλες σας αποθηκεύονται μόνο σε αυτήν τη συσκευή.
first-run-welcome-sync-join = Τα Workspace σας συγχρονίζονται με την άλλη σας συσκευή μέσω του φακέλου που επιλέξατε.
first-run-welcome-sync-here = Τα Workspace σας συγχρονίζονται μέσω του φακέλου που επιλέξατε.
first-run-welcome-set-up-sync = Ρύθμιση συγχρονισμού
first-run-welcome-importing = Το { -brand-short-name } φέρνει τα στοιχεία σας από το { $browser }.
first-run-welcome-imported = Το { -brand-short-name } έφερε τα στοιχεία σας από: { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Επιλέξτε τον φάκελο που μοιράζονται οι συσκευές σας

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Κάρτα { -brand-short-name }
first-run-card-saved = Αποθηκεύτηκε στον φάκελο λήψεών σας ως { $file }.
first-run-card-save-failed = Δεν ήταν δυνατή η αποθήκευση της εικόνας.
# The dialog's title.
first-run-card-dialog-title = Η Κάρτα { -brand-short-name } σας
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Στο Arc από
first-run-card-fact-sval = Στο { -brand-short-name } από
first-run-card-fact-next = Επόμενο αστέρι
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = Ανοικτές καρτέλες
first-run-card-stat-favorites = Αγαπημένα
first-run-card-stat-pins = Καρφίτσες
first-run-card-stat-devices = Συσκευές που έχουν συγχρονιστεί
first-run-card-stat-rules = Κανόνες στο «Τα φίλτρα μου»
first-run-card-stat-blocked = Ιχνηλάτες και διαφημίσεις που αποκλείστηκαν σε αυτήν τη συσκευή
# The button that saves the card's picture.
first-run-card-save = Αποθήκευση εικόνας
first-run-card-done = Τέλος

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = Το { $host } δεν δέχτηκε το όνομα χρήστη και τον κωδικό πρόσβασης που εισαγάγατε.
first-run-remote-cloud-sign-in = Το { $name } δεν δέχτηκε τη σύνδεση του { -brand-short-name }.
first-run-remote-smb-denied-folder = Το { $host } δέχτηκε το όνομα χρήστη και τον κωδικό πρόσβασης, αλλά ο λογαριασμός δεν έχει πρόσβαση στον φάκελο που επιλέξατε.
first-run-remote-smb-denied-share = Το { $host } δέχτηκε το όνομα χρήστη και τον κωδικό πρόσβασης, αλλά ο λογαριασμός δεν έχει πρόσβαση στον κοινόχρηστο φάκελο που εισαγάγατε.
first-run-remote-cloud-denied = Το { $name } σας δεν επιτρέπει στο { -brand-short-name } να ανοίξει τον φάκελο που επιλέξατε.
first-run-remote-smb-gone-folder = Το { -brand-short-name } δεν βρίσκει στο { $host } τον φάκελο που επιλέξατε.
first-run-remote-smb-gone-share = Το { -brand-short-name } δεν βρίσκει στο { $host } τον κοινόχρηστο φάκελο που εισαγάγατε.
first-run-remote-cloud-gone-folder = Το { -brand-short-name } δεν βρίσκει στο { $name } σας τον φάκελο που επιλέξατε.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = Το { -brand-short-name } δεν βρίσκει αποθηκευτικό χώρο στο { $name } σας. Ανοίξτε το { $name } σε μια καρτέλα του προγράμματος περιήγησης για να ρυθμίσετε τον αποθηκευτικό σας χώρο και δοκιμάστε ξανά.
first-run-remote-cloud-refused = Το { -brand-short-name } δεν μπόρεσε να ανοίξει το { $name } σας, επειδή το { $name } επέστρεψε σφάλμα: { $code }.
first-run-remote-cloud-unreadable = Το { -brand-short-name } δεν μπόρεσε να ανοίξει το { $name } σας, επειδή το { -brand-short-name } δεν μπόρεσε να διαβάσει την απάντηση του { $name }.
first-run-remote-cloud-setting-up = Το { $name } ρυθμίζει ακόμη τον αποθηκευτικό σας χώρο. Δοκιμάστε ξανά σε λίγα λεπτά.
first-run-remote-smb-unreachable = Το { -brand-short-name } δεν μπορεί να επικοινωνήσει με το { $host }. Ελέγξτε τη διεύθυνση του διακομιστή και βεβαιωθείτε ότι αυτή η συσκευή βρίσκεται στο ίδιο δίκτυο με τον διακομιστή.
first-run-remote-cloud-unreachable = Το { -brand-short-name } δεν μπορεί να επικοινωνήσει με το { $name }. Ελέγξτε τη σύνδεσή σας στο διαδίκτυο.
first-run-remote-webdav-sign-in = Το { $host } δεν δέχτηκε το όνομα χρήστη και τον κωδικό πρόσβασης που εισαγάγατε.
first-run-remote-webdav-denied = Το { $name } δεν επιτρέπει στο { -brand-short-name } να ανοίξει τον φάκελο.
first-run-remote-webdav-gone = Το { -brand-short-name } δεν βρίσκει φάκελο WebDAV στο { $host }. Ελέγξτε τη διεύθυνση του διακομιστή.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = Το { -brand-short-name } δεν βρίσκει τον φάκελο «{ $folder }» στο { $name }.
first-run-remote-webdav-not-webdav = Το { $host } δεν προσφέρει WebDAV στη διεύθυνση που εισαγάγατε. Ελέγξτε τη διεύθυνση του διακομιστή.
first-run-remote-webdav-certificate = Αυτή η συσκευή δεν εμπιστεύεται το πιστοποιητικό που χρησιμοποιεί το { $host }.
first-run-remote-webdav-refused = Το { -brand-short-name } δεν μπόρεσε να ανοίξει τον φάκελο, επειδή το { $name } επέστρεψε σφάλμα: { $code }.
first-run-remote-webdav-unreachable = Το { -brand-short-name } δεν μπορεί να επικοινωνήσει με το { $host } μέσω HTTPS. Ελέγξτε τη διεύθυνση του διακομιστή και τη σύνδεση δικτύου σας.
first-run-remote-nextcloud-gone = Το { -brand-short-name } δεν βρίσκει τα αρχεία σας στο { $name }.
first-run-remote-nextcloud-not-webdav = Το { -brand-short-name } δεν μπόρεσε να ανοίξει τον φάκελο στο Nextcloud.
first-run-remote-nextcloud-missing = Το { -brand-short-name } δεν βρίσκει Nextcloud στο { $host }. Ελέγξτε τη διεύθυνση του διακομιστή.
first-run-remote-nextcloud-sign-in-failed = Το { -brand-short-name } δεν μπόρεσε να συνδεθεί στο Nextcloud.
first-run-remote-make-refused = Το { -brand-short-name } δεν μπόρεσε να δημιουργήσει τον φάκελο, επειδή το { $name } επέστρεψε σφάλμα: { $code }.
first-run-remote-make-not-made = Το { $name } δεν μπόρεσε να δημιουργήσει φάκελο με αυτό το όνομα. Δοκιμάστε άλλο όνομα.
first-run-remote-make-denied = Το { $name } δεν επιτρέπει στο { -brand-short-name } να δημιουργήσει τον φάκελο.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Αν το macOS ρωτήσει αν το { -brand-short-name } μπορεί να χρησιμοποιήσει το «{ $label }», επιλέξτε «Να επιτρέπεται πάντα».
