# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Ανοικτές καρτέλες
launcher-section-favorites =
    .label = Καρφίτσες και Αγαπημένα
launcher-section-history =
    .label = Ιστορικό
launcher-section-suggestions =
    .label = Προτάσεις αναζήτησης

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Πρόσφατες καρτέλες

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Συχνοί ιστότοποι

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Πρόσφατες αναζητήσεις

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Αριθμομηχανή
launcher-section-convert =
    .label = Μετατροπή
launcher-section-date =
    .label = Ημερομηνία
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Αναζήτηση
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Πρόσφατοι υπολογισμοί

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, στο Workspace «{ $workspace }»
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Εντολές του { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Μετάβαση στο «{ $name }»
launcher-command-go-to-workspace-synonyms = workspace, χώρος εργασίας, εναλλαγή, αλλαγή, switch
launcher-command-go-to-workspace-description = Εμφάνιση των καρτελών του Workspace σε αυτό το παράθυρο
launcher-command-next-workspace = Επόμενο Workspace
launcher-command-next-workspace-synonyms = εναλλαγή workspace, αλλαγή workspace, μπροστά, επόμενο, χώρος, switch workspace, space
launcher-command-next-workspace-description = Εμφάνιση του επόμενου Workspace της λίστας σας σε αυτό το παράθυρο
launcher-command-previous-workspace = Προηγούμενο Workspace
launcher-command-previous-workspace-synonyms = εναλλαγή workspace, αλλαγή workspace, πίσω, προηγούμενο, χώρος, switch workspace, space
launcher-command-previous-workspace-description = Εμφάνιση του προηγούμενου Workspace της λίστας σας σε αυτό το παράθυρο
launcher-command-new-workspace = Νέο Workspace
launcher-command-new-workspace-synonyms = προσθήκη workspace, δημιουργία workspace, νέος χώρος εργασίας, add workspace, space
launcher-command-new-workspace-description = Έναρξη ενός κενού Workspace για ένα νέο σύνολο καρτελών
launcher-command-rename-workspace = Μετονομασία Workspace
launcher-command-rename-workspace-synonyms = επεξεργασία workspace, όνομα, ονομα, χρώμα, χρωμα, emoji, edit workspace, color
launcher-command-rename-workspace-description = Αλλαγή του ονόματος, του χρώματος και του emoji αυτού του Workspace
launcher-command-move-tab = Μετακίνηση αυτής της καρτέλας σε…
launcher-command-move-tab-synonyms = αποστολή καρτέλας, μεταφορά καρτέλας, workspace, send tab
launcher-command-move-tab-description = Αποστολή της τρέχουσας καρτέλας σε άλλο Workspace
launcher-command-rename-tab = Μετονομασία αυτής της καρτέλας
launcher-command-rename-tab-synonyms = όνομα, ονομα, τίτλος, τιτλος, ετικέτα, name, title
launcher-command-rename-tab-description = Δώστε στην καρτέλα ένα δικό σας όνομα
launcher-command-remove-tab-name = Αφαίρεση του ονόματος αυτής της καρτέλας
launcher-command-remove-tab-name-synonyms = απαλοιφή ονόματος, επαναφορά ονόματος, αναίρεση μετονομασίας, τίτλος σελίδας, χρήση τίτλου, reset name
launcher-command-remove-tab-name-description = Εμφάνιση ξανά του τίτλου της σελίδας στην καρτέλα
launcher-command-pin = Καρφίτσωμα αυτής της καρτέλας
launcher-command-pin-synonyms = καρφίτσα, καρφιτσα, καρφίτσωμα, καρφιτσωμα, κράτημα, pin, keep
launcher-command-pin-description = Η καρτέλα γίνεται καρφίτσα πάνω από τις καρτέλες σας σε κάθε Workspace
launcher-command-pin-here = Καρφίτσωμα αυτής της καρτέλας σε αυτό το Workspace
launcher-command-pin-here-synonyms = καρφίτσα, καρφιτσα, καρφίτσωμα, καρφιτσωμα, μόνο εδώ, αυτό το workspace, pin, only here
launcher-command-pin-here-description = Η καρτέλα γίνεται καρφίτσα πάνω από τις καρτέλες σας μόνο σε αυτό το Workspace
launcher-command-unpin = Μετακίνηση αυτής της καρφίτσας στα Αγαπημένα
launcher-command-unpin-synonyms = ξεκαρφίτσωμα, ξεκαρφιτσωμα, αφαίρεση καρφίτσας, αγαπημένο, αγαπημενο, unpin, favorite
launcher-command-unpin-description = Αφαίρεση της καρφίτσας και διατήρηση της σελίδας στα Αγαπημένα
launcher-command-add-favorite = Προσθήκη στα Αγαπημένα
launcher-command-add-favorite-synonyms = σελιδοδείκτης, σελιδοδεικτης, αστέρι, αγαπημένο, αγαπημενο, αποθήκευση σελίδας, bookmark, star, favorite
launcher-command-add-favorite-description = Αποθήκευση της σελίδας στα Αγαπημένα σας
launcher-command-manage-favorites = Διαχείριση Αγαπημένων
launcher-command-manage-favorites-synonyms = σελιδοδείκτες, σελιδοδεικτες, οργάνωση, επεξεργασία αγαπημένων, βιβλιοθήκη, bookmarks, library
launcher-command-manage-favorites-description = Μετακίνηση, μετονομασία και διαγραφή πολλών Αγαπημένων ταυτόχρονα
launcher-command-copy-address = Αντιγραφή διεύθυνσης
launcher-command-copy-address-synonyms = url, link, σύνδεσμος, συνδεσμος, αντιγραφή συνδέσμου, διεύθυνση, διευθυνση
launcher-command-copy-address-description = Αντιγραφή της διεύθυνσης της σελίδας στο πρόχειρο
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Η διεύθυνση αντιγράφηκε
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Οι διευθύνσεις αντιγράφηκαν
launcher-command-copy-clean-address = Αντιγραφή καθαρής διεύθυνσης
launcher-command-copy-clean-address-synonyms = url, link, σύνδεσμος, συνδεσμος, αντιγραφή συνδέσμου, καθαρός σύνδεσμος, αφαίρεση, καταγραφή, tracking, utm
launcher-command-copy-clean-address-description = Αντιγραφή της διεύθυνσης της σελίδας χωρίς παραμέτρους καταγραφής
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Η καθαρή διεύθυνση αντιγράφηκε
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Οι καθαρές διευθύνσεις αντιγράφηκαν
launcher-command-copy-markdown-link = Αντιγραφή συνδέσμου Markdown
launcher-command-copy-markdown-link-synonyms = md, link, σύνδεσμος, συνδεσμος, αντιγραφή συνδέσμου, τίτλος, τιτλος
launcher-command-copy-markdown-link-description = Αντιγραφή του τίτλου και της διεύθυνσης της σελίδας ως συνδέσμου Markdown
launcher-command-unload-tab = Θέση αυτής της καρτέλας σε αδράνεια
launcher-command-unload-tab-synonyms = αδράνεια, αδρανεια, ύπνος, υπνος, μνήμη, μνημη, εκφόρτωση, αναστολή, unload, sleep, suspend, discard
launcher-command-unload-tab-description = Απελευθέρωση της μνήμης της καρτέλας μέχρι να επιστρέψετε σε αυτήν
launcher-command-keep-tab-loaded = Διατήρηση αυτής της καρτέλας σε λειτουργία
launcher-command-keep-tab-loaded-synonyms = διατήρηση φορτωμένης, ποτέ αδράνεια, χωρίς αδράνεια, μνήμη, μνημη, παρασκήνιο, keep loaded, never sleep, awake
launcher-command-keep-tab-loaded-description = Το { -brand-short-name } δεν θα θέτει την καρτέλα σε αδράνεια
launcher-command-let-tab-unload = Να επιτρέπεται η αδράνεια αυτής της καρτέλας
launcher-command-let-tab-unload-synonyms = αδράνεια, αδρανεια, ύπνος, υπνος, μνήμη, μνημη, εκφόρτωση, keep awake, sleep, unload
launcher-command-let-tab-unload-description = Το { -brand-short-name } μπορεί να θέτει την καρτέλα σε αδράνεια για εξοικονόμηση μνήμης
launcher-command-duplicate = Αντιγραφή καρτέλας
launcher-command-duplicate-synonyms = διπλασιασμός, διπλότυπο, αντίγραφο, κλώνος, καρτέλα, καρτελα, copy tab, clone, tab
launcher-command-duplicate-description = Άνοιγμα ενός δεύτερου αντιγράφου της σελίδας σε νέα καρτέλα
launcher-command-archive = Αρχειοθέτηση αυτής της καρτέλας
launcher-command-archive-synonyms = αρχείο, αρχειο, αρχειοθέτηση, αρχειοθετηση, ανενεργή, αργότερα, archive, later
launcher-command-archive-description = Μετακίνηση της καρτέλας στο Ιστορικό › Αρχειοθετημένες καρτέλες
launcher-command-reopen-tab = Άνοιγμα ξανά κλεισμένης καρτέλας
launcher-command-reopen-tab-synonyms = αναίρεση κλεισίματος, επαναφορά καρτέλας, κλειστή καρτέλα, κλεισμένη καρτέλα, undo close, restore tab
launcher-command-reopen-tab-description = Επαναφορά της καρτέλας που κλείσατε τελευταία
launcher-command-mute = Σίγαση καρτέλας
launcher-command-mute-synonyms = ήχος, ηχος, σίγαση, σιγαση, σιωπή, ησυχία, sound, audio, mute
launcher-command-mute-description = Απενεργοποίηση του ήχου της καρτέλας
launcher-command-unmute = Άρση σίγασης καρτέλας
launcher-command-unmute-synonyms = ήχος, ηχος, sound, audio, unmute
launcher-command-unmute-description = Ενεργοποίηση ξανά του ήχου της καρτέλας
launcher-command-reader-view = Προβολή ανάγνωσης
launcher-command-reader-view-synonyms = ανάγνωση, αναγνωση, άρθρο, αρθρο, διάβασμα, reader, reading, article
launcher-command-reader-view-description = Εμφάνιση του άρθρου χωρίς τον υπόλοιπο ιστότοπο γύρω του
launcher-command-split-with = Split με…
launcher-command-split-with-synonyms = διαχωρισμός, διαχωρισμος, δίπλα δίπλα, τμήμα, διαχωρισμός προβολής, split, tile, side by side, split view
launcher-command-split-with-description = Εμφάνιση της καρτέλας δίπλα σε άλλη καρτέλα, σε ένα Split
launcher-command-close-split = Κλείσιμο Split
launcher-command-close-split-synonyms = διάλυση, διαλυση, χωρισμός, τέλος split, separate, unsplit, end split
launcher-command-close-split-description = Διάλυση του Split σε μεμονωμένες καρτέλες
launcher-command-swap-panes = Αντιμετάθεση τμημάτων
launcher-command-swap-panes-synonyms = αντιστροφή, αντιστροφη, εναλλαγή, αλλαγή πλευράς, split, swap, flip
launcher-command-swap-panes-description = Αλλαγή της πλευράς των δύο καρτελών του Split
launcher-command-toggle-panel = Εμφάνιση ή απόκρυψη του πλαισίου Workspace
launcher-command-toggle-panel-synonyms = πλαϊνή γραμμή, πλαινη γραμμη, πλαίσιο, πλαισιο, πλαίσιο workspace, καρτέλες, καρτελες, sidebar, panel, tabs
launcher-command-toggle-panel-description = Εμφάνιση ή απόκρυψη της λίστας των καρτελών σας στο πλάι του παραθύρου
launcher-command-enter-full-screen = Είσοδος σε πλήρη οθόνη
launcher-command-enter-full-screen-synonyms = πλήρης οθόνη, πληρης οθονη, παρουσίαση, fullscreen, presentation
launcher-command-enter-full-screen-description = Το παράθυρο καλύπτει ολόκληρη την οθόνη
launcher-command-exit-full-screen = Έξοδος από πλήρη οθόνη
launcher-command-exit-full-screen-synonyms = πλήρης οθόνη, πληρης οθονη, έξοδος, εξοδος, επαναφορά, fullscreen, leave, restore
launcher-command-exit-full-screen-description = Το παράθυρο παύει να καλύπτει ολόκληρη την οθόνη
launcher-command-create-markup = Έναρξη Markup
launcher-command-create-markup-synonyms = markup, σχολιασμός, σχολιασμος, επισήμανση, επισημανση, σημείωση, σημειωση, σημειώσεις, σχόλιο, σχολιο, εκκρεμότητα, εκκρεμοτητα, annotate, highlight, note, comment, to-do, todo, feedback
launcher-command-create-markup-description = Επισήμανση κειμένου και καρφίτσωμα εκκρεμοτήτων και σχολίων σε αυτήν τη σελίδα
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Ο σύνδεσμος αντιγράφηκε με τις σημειώσεις Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Αυτή η σελίδα έχει πάρα πολλές σημειώσεις ή απαντήσεις για κοινοποίηση
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = Το { -brand-short-name } μπορεί να κοινοποιήσει έως { $notes } σημειώσεις και { $replies } απαντήσεις από μία σελίδα.
launcher-command-exit-markup = Τερματισμός Markup
launcher-command-exit-markup-synonyms = markup, σχολιασμός, σχολιασμος, τέλος, τελος, έξοδος, εξοδος, annotate, done, leave
launcher-command-exit-markup-description = Διακοπή του Markup σε αυτήν τη σελίδα
launcher-command-enter-zero-g = Είσοδος σε Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, αιωρούμενη γραμμή διευθύνσεων, εμβύθιση, χωρίς περισπασμούς, εστίαση, γυαλί, floating address bar, immersive, focus
launcher-command-enter-zero-g-description = Απόκρυψη του πλαισίου Workspace και αιώρηση της γραμμής διευθύνσεων πάνω από τη σελίδα
launcher-command-exit-zero-g = Έξοδος από Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, αιωρούμενη γραμμή διευθύνσεων, έξοδος, εξοδος, επαναφορά, γραμμή εργαλείων, leave, restore, toolbar
launcher-command-exit-zero-g-description = Επαναφορά της γραμμής εργαλείων και του πλαισίου Workspace όπως ήταν πριν από το Zero-G
launcher-command-site-privacy = Απόρρητο και ασφάλεια
launcher-command-site-privacy-synonyms = ιστότοπος, ιστοτοπος, ιχνηλάτες, ιχνηλατες, δικαιώματα, δικαιωματα, ασπίδα, προστασίες, προστασιες, site, trackers, permissions, shield
launcher-command-site-privacy-description = Δείτε τι αποκλείει το { -brand-short-name } στον ιστότοπο και αλλάξτε τις προστασίες του ιστοτόπου
launcher-command-site-settings = Ρυθμίσεις ιστοτόπου
launcher-command-site-settings-synonyms = δικαιώματα, δικαιωματα, κάμερα, καμερα, μικρόφωνο, μικροφωνο, τοποθεσία, τοποθεσια, ειδοποιήσεις, ειδοποιησεις, πολυμέσα, αυτόματη αναπαραγωγή, permissions, camera, autoplay, javascript
launcher-command-site-settings-description = Επιλέξτε τι μπορεί να χρησιμοποιεί ο ιστότοπος, όπως την κάμερα και την τοποθεσία σας
launcher-command-style-site = Colorshift σε αυτόν τον ιστότοπο
launcher-command-style-site-synonyms = colorshift, στιλ, χρώματα, χρωματα, σκούρα λειτουργία, γραμματοσειρά, γραμματοσειρα, θέμα, θεμα, εμφάνιση, εμφανιση, style, boost, dark mode, font, theme
launcher-command-style-site-description = Αλλαγή των χρωμάτων και των γραμματοσειρών του ιστοτόπου
launcher-command-clear-site-data = Απαλοιφή δεδομένων ιστοτόπου
launcher-command-clear-site-data-synonyms = cookie, cookies, αποσύνδεση, αποσυνδεση, διαγραφή δεδομένων ιστοτόπου, sign out, forget site
launcher-command-clear-site-data-description = Διαγραφή των cookie και των αποθηκευμένων δεδομένων του ιστοτόπου
launcher-command-block-javascript = Φραγή JavaScript
launcher-command-block-javascript-description = Διακοπή της εκτέλεσης σεναρίων στον ιστότοπο
launcher-command-allow-javascript = Αποδοχή JavaScript
launcher-command-allow-javascript-description = Τα σενάρια εκτελούνται ξανά στον ιστότοπο
launcher-command-javascript-synonyms = js, σενάρια, σεναρια, scripts, javascript
launcher-command-give-back = Επιστροφή του Workspace
launcher-command-give-back-synonyms = πράκτορας, πρακτορας, επιστροφή ελέγχου, agent, return control
launcher-command-give-back-description = Παράδοση του Workspace πίσω στον πράκτορα από τον οποίο αναλάβατε τον έλεγχο
launcher-command-agent-settings = Ρυθμίσεις πρόσβασης πρακτόρων
launcher-command-agent-settings-synonyms = πράκτορες, πρακτορες, σύζευξη, συζευξη, agents, mcp, pairing
launcher-command-agent-settings-description = Ενεργοποίηση της πρόσβασης πρακτόρων, σύνδεση εφαρμογών ΤΝ και επιλογή του τι μπορεί να κάνει κάθε συζευγμένος πράκτορας
launcher-command-settings-general = Γενικές ρυθμίσεις
launcher-command-settings-general-description = Ορισμός του { -brand-short-name } ως προεπιλεγμένου προγράμματος περιήγησης και αλλαγή της αρχικής σελίδας, των γλωσσών και των επιδόσεων
launcher-command-settings-appearance = Ρυθμίσεις εμφάνισης
launcher-command-settings-appearance-description = Αλλαγή του θέματος, της διάταξης του παραθύρου, της γραμμής διευθύνσεων, του ζουμ, των γραμματοσειρών και της αντίθεσης
launcher-command-settings-tabs = Ρυθμίσεις καρτελών
launcher-command-settings-tabs-description = Αλλαγή του πότε αρχειοθετούνται οι ανενεργές καρτέλες και του τρόπου εναλλαγής καρτελών
launcher-command-settings-links = Ρυθμίσεις συνδέσμων
launcher-command-settings-links-description = Επιλογή του πού ανοίγουν οι σύνδεσμοι από άλλες εφαρμογές και μέσα σε σελίδες
launcher-command-settings-search = Ρυθμίσεις αναζήτησης και Launcher
launcher-command-settings-search-description = Επιλογή της μηχανής αναζήτησης και του τι προτείνει το Launcher
launcher-command-settings-downloads = Ρυθμίσεις λήψεων
launcher-command-settings-downloads-description = Επιλογή του πού αποθηκεύονται τα αρχεία και του τι ανοίγει κάθε είδος αρχείου
launcher-command-settings-privacy = Ρυθμίσεις απορρήτου και προστασίας
launcher-command-settings-privacy-description = Αλλαγή της φραγής διαφημίσεων και ιχνηλατών, της προστασίας από ψηφιακό αποτύπωμα και των ασφαλών συνδέσεων
launcher-command-settings-history = Ρυθμίσεις ιστορικού και δεδομένων
launcher-command-settings-history-description = Επιλογή του τι απομνημονεύει το { -brand-short-name } και απαλοιφή των cookie και των δεδομένων ιστοτόπων
launcher-command-settings-passwords = Ρυθμίσεις κωδικών πρόσβασης
launcher-command-settings-passwords-description = Επιλογή της εφαρμογής διαχείρισης κωδικών πρόσβασης και διαχείριση των κλειδιών ασφαλείας
launcher-command-settings-sites = Ρυθμίσεις ιστοτόπων
launcher-command-settings-sites-description = Προβολή και αλλαγή του τι μπορεί να χρησιμοποιεί κάθε ιστότοπος
launcher-command-settings-sync = Ρυθμίσεις συγχρονισμού και συσκευών
launcher-command-settings-sync-description = Συγχρονισμός των Workspace σας και προβολή των συσκευών σας
launcher-command-settings-keyboard = Ρυθμίσεις συντομεύσεων πληκτρολογίου
launcher-command-settings-keyboard-description = Προβολή και αλλαγή των συντομεύσεων πληκτρολογίου του { -brand-short-name }
launcher-command-settings-synonyms = ρυθμίσεις, ρυθμισεις, προτιμήσεις, προτιμησεις, επιλογές, επιλογες, preferences, options, settings
launcher-command-downloads = Λήψεις
launcher-command-downloads-synonyms = αρχεία, αρχεια, ληφθέντα, κατεβασμένα, λήψεις, ληψεις, files, downloaded
launcher-command-downloads-description = Δείτε τα αρχεία που έχετε κατεβάσει
launcher-command-extensions = Επεκτάσεις
launcher-command-extensions-synonyms = πρόσθετα, προσθετα, επεκτάσεις, επεκτασεις, add-ons, addons, plugins
launcher-command-extensions-description = Προσθήκη, αφαίρεση και ρύθμιση των επεκτάσεών σας
launcher-command-new-peek = Νέο παράθυρο Peek
launcher-command-new-peek-synonyms = Peek, προσωρινό, προσωρινο, μιας χρήσης, throwaway, temporary
launcher-command-new-peek-description = Άνοιγμα ενός κενού Peek για μια σελίδα που δεν θα κρατήσετε σε Workspace
launcher-command-private-window = Νέο ιδιωτικό παράθυρο
launcher-command-private-window-synonyms = ιδιωτική περιήγηση, ιδιωτικη περιηγηση, ανώνυμη περιήγηση, ανωνυμη, incognito, private browsing
launcher-command-private-window-description = Περιήγηση χωρίς διατήρηση ιστορικού ή cookie μετά το κλείσιμο του παραθύρου
launcher-command-print = Εκτύπωση
launcher-command-print-synonyms = εκτυπωτής, εκτυπωτης, εκτυπωση, printer, print
launcher-command-print-description = Αποστολή της σελίδας σε εκτυπωτή
launcher-command-save-pdf = Αποθήκευση ως PDF
launcher-command-save-pdf-synonyms = pdf, εξαγωγή, εξαγωγη, export
launcher-command-save-pdf-description = Άνοιγμα της προεπισκόπησης εκτύπωσης, ρυθμισμένης για αποθήκευση της σελίδας ως PDF
launcher-command-screenshot = Λήψη στιγμιότυπου
launcher-command-screenshot-synonyms = στιγμιότυπο, στιγμιοτυπο, στιγμιότυπο οθόνης, αποτύπωση, capture, screenshot, screen shot
launcher-command-screenshot-description = Αποτύπωση ολόκληρης της σελίδας ή μέρους της ως εικόνας
launcher-command-translate = Μετάφραση κειμένου
launcher-command-translate-synonyms = γλώσσα, γλωσσα, μετάφραση, μεταφραση, language, translation
launcher-command-translate-description = Άνοιγμα μιας καρτέλας που μεταφράζει το κείμενο που πληκτρολογείτε ή επικολλάτε
launcher-command-clear-history = Απαλοιφή ιστορικού
launcher-command-clear-history-synonyms = διαγραφή ιστορικού, διαγραφη ιστορικου, προσωρινή μνήμη, cache, cookie, cookies, delete history, forget
launcher-command-clear-history-description = Επιλογή του ιστορικού, των cookie και της προσωρινής μνήμης που θα διαγραφούν
launcher-command-restart = Επανεκκίνηση του { -brand-short-name }
launcher-command-restart-synonyms = επανεκκίνηση, επανεκκινηση, reboot, relaunch, restart
launcher-command-restart-description = Κλείσιμο και άνοιγμα ξανά του { -brand-short-name } με τις καρτέλες σας
launcher-command-inspect = Επιθεώρηση σελίδας
launcher-command-inspect-synonyms = εργαλεία ανάπτυξης, εργαλεια αναπτυξης, επιθεώρηση, επιθεωρηση, devtools, developer tools, inspector
launcher-command-inspect-description = Άνοιγμα των εργαλείων ανάπτυξης στη σελίδα
launcher-command-view-source = Προβολή πηγαίου κώδικα σελίδας
launcher-command-view-source-synonyms = πηγαίος κώδικας, πηγαιος κωδικας, κώδικας, source, html
launcher-command-view-source-description = Εμφάνιση του HTML της σελίδας
launcher-command-color-picker = Επιλογέας χρώματος
launcher-command-color-picker-synonyms = χρώμα, χρωμα, σταγονόμετρο, σταγονομετρο, color, colour, eyedropper
launcher-command-color-picker-description = Επιλογή χρώματος από οποιοδήποτε σημείο της σελίδας
launcher-command-history = Ιστορικό
launcher-command-history-synonyms = επισκέψεις, επισκεψεις, προηγούμενες σελίδες, αρχείο, αρχειο, ιστορικο, visited, archive, history
launcher-command-history-description = Αναζήτηση στις σελίδες που έχετε επισκεφθεί

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Επιλέξτε Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Επιλέξτε καρτέλα
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Καρτέλες
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Τρέχον
launcher-choice-new-workspace = Νέο Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Νέο Workspace «{ $name }»…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Πίσω
    .title = Πίσω

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Άνοιγμα
launcher-hint-search = Αναζήτηση
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Άνοιγμα σε νέα καρτέλα
launcher-hint-search-new-tab = Αναζήτηση σε νέα καρτέλα
launcher-hint-switch-tab = Μετάβαση στην καρτέλα
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Μετάβαση σε: { $workspace }
launcher-hint-pin = Μετάβαση στην καρφίτσα
launcher-hint-favorite = Μετάβαση στο αγαπημένο
launcher-hint-run = Εκτέλεση
launcher-hint-choose = Επιλογή
launcher-hint-move-here = Μετακίνηση εδώ
launcher-hint-split = Split
launcher-hint-create = Δημιουργία
# On the answer card, which Enter copies.
launcher-hint-copy = Αντιγραφή
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Χρήση

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Επιλογή
launcher-foot-open = Άνοιγμα
launcher-foot-new-tab = Νέα καρτέλα
launcher-foot-new-peek = Νέο Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Άνοιγμα του Workspace σε νέο παράθυρο
launcher-foot-split = Split
launcher-foot-split-with-tab = Split με αυτήν την καρτέλα
launcher-foot-remove = Αφαίρεση
launcher-foot-runs-anywhere = Εκτελεί αυτήν την εντολή από οπουδήποτε
launcher-foot-no-shortcut = Χωρίς συντόμευση
launcher-foot-opens-list = Ανοίγει μια λίστα
launcher-foot-back = Πίσω
launcher-foot-close = Κλείσιμο
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Άλλες μορφές
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Πρόσφατοι υπολογισμοί

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Αντιγραφή
    .aria-label = Αντιγραφή απάντησης
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Αντιγράφηκε
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Ολοκληρώστε την πράξη για να ενημερωθεί η απάντηση

# The small labels of the answer's other forms.
launcher-answer-form-hex = Δεκαεξαδικό
launcher-answer-form-binary = Δυαδικό
launcher-answer-form-fraction = Κλάσμα
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Στρογγυλοποίηση
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Επιστ.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Εβδομάδες
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Εργάσιμες

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Μήκος
launcher-answer-kind-mass = Βάρος
launcher-answer-kind-speed = Ταχύτητα
launcher-answer-kind-angle = Γωνία
launcher-answer-kind-force = Δύναμη
launcher-answer-kind-temperature = Θερμοκρασία
launcher-answer-kind-timezone = Ζώνη ώρας
launcher-answer-kind-data = Μέγεθος δεδομένων

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] ημέρα
       *[other] ημέρες
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } εβδομάδα
       *[other] { $weeks } εβδομάδες
    }, { $days ->
        [one] { $days } ημέρα
       *[other] { $days } ημέρες
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, στο Workspace του πράκτορα «{ $agent }»
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Αναζήτηση, μετάβαση σε καρτέλα ή εκτέλεση εντολής

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Άνοιγμα του Launcher
launcher-keys-new-tab = Άνοιγμα σε νέα καρτέλα
launcher-keys-new-peek = Άνοιγμα σε Peek
launcher-keys-split = Άνοιγμα δίπλα σε αυτήν την καρτέλα, σε Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Συμβουλή: Πατήστε <kbd>{ $key }</kbd> για αναζήτηση, εναλλαγή καρτελών ή εκτέλεση εντολής.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Επιλέξτε τι εμφανίζει το Launcher καθώς πληκτρολογείτε και πόσες γραμμές από το καθένα. Σύρετε μια γραμμή για να αλλάξετε τη σειρά.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Γραμμές για: { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = Το { -brand-short-name } στέλνει ό,τι πληκτρολογείτε στην προεπιλεγμένη σας μηχανή αναζήτησης.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Ενέργειες που μπορεί να κάνει το { -brand-short-name }, όπως «Νέο Workspace» ή «Αντιγραφή καθαρής διεύθυνσης».
# The switch under Search suggestions.
launcher-settings-private = Εμφάνιση προτάσεων αναζήτησης και σε ιδιωτικά παράθυρα
