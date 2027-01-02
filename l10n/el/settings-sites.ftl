# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Προεπιλογές για κάθε ιστότοπο
settings-sites-defaults-description = Ένας ιστότοπος ακολουθεί αυτές τις προεπιλογές μέχρι να κάνετε κάποια επιλογή για τον ιστότοπο.
settings-sites-defaults-javascript = Εκτέλεση JavaScript σε κάθε ιστότοπο
settings-sites-defaults-javascript-description = Το κουμπί JavaScript δίπλα στη γραμμή διευθύνσεων ενεργοποιεί ή απενεργοποιεί το JavaScript για έναν ιστότοπο.
settings-sites-defaults-media = Βίντεο και ήχος που ξεκινούν μόνα τους
settings-sites-defaults-permissions = Δικαιώματα

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = Το { -brand-short-name } διατηρεί τις επιλογές αυτού του ιδιωτικού παραθύρου για κάθε ιστότοπο μέχρι να κλείσετε το παράθυρο.
# The accessible name of the list.
settings-sites-list-label = Οι ιστότοποί σας
# The heading over the list of sites.
settings-sites-heading = Οι ιστότοποί σας
settings-sites-search = Εύρεση ιστοτόπου
settings-sites-add = Προσθήκη ιστοτόπου
settings-sites-empty-title = Κανένας ιστότοπος ακόμη
settings-sites-empty-body = Ένας ιστότοπος εμφανίζεται στη λίστα μόλις κάνετε κάποια επιλογή για τον ιστότοπο ή μόλις το { -brand-short-name } διατηρήσει σε αυτήν τη συσκευή το επίπεδο ζουμ, τη γλώσσα ορθογραφίας, τον φάκελο μεταφόρτωσης, τα cookie ή άλλα δεδομένα του ιστοτόπου.
settings-sites-empty-body-private = Ένας ιστότοπος εμφανίζεται στη λίστα μόλις κάνετε κάποια επιλογή για τον ιστότοπο σε αυτό το παράθυρο.
settings-sites-no-match-title = Κανένας ιστότοπος δεν ταιριάζει με «{ $typed }»
settings-sites-no-match-body = Ελέγξτε την ορθογραφία ή δοκιμάστε άλλη λέξη.
settings-sites-no-kind-title = Κανένας ιστότοπος αυτού του είδους
settings-sites-no-kind-body = Επιλέξτε άλλο είδος ιστοτόπων για εμφάνιση.
settings-sites-show-all = Εμφάνιση όλων των ιστοτόπων
settings-sites-show-more = Εμφάνιση { $count } ακόμη
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Εμφάνιση
settings-sites-filter-all = Όλοι οι ιστότοποι
settings-sites-filter-off = Όλες οι προστασίες ανενεργές
settings-sites-filter-fingerprinting = Προστασία από ψηφιακό αποτύπωμα ανενεργή
settings-sites-filter-exceptions = Εξαιρέσεις ψηφιακού αποτυπώματος
settings-sites-filter-hidden = Αφαιρεμένα στοιχεία
settings-sites-filter-js-allow = Το JavaScript επιτρέπεται
settings-sites-filter-js-block = Το JavaScript απαγορεύεται
settings-sites-filter-permissions = Με δικαιώματα
settings-sites-filter-extensions = Με διακόπτες επεκτάσεων
settings-sites-filter-media =
    { $choice ->
        [allow] Βίντεο και ήχος: Πάντα αποδοχή
        [ask] Βίντεο και ήχος: Ερώτηση πρώτα
       *[block] Βίντεο και ήχος: Πάντα απόρριψη
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Όλες οι προστασίες ενεργές
settings-sites-protections-full = Όλες οι προστασίες ενεργές, χωρίς τη διόρθωση της Mozilla
settings-sites-protections-fingerprinting = Προστασία από ψηφιακό αποτύπωμα ανενεργή
settings-sites-protections-off = Όλες οι προστασίες ανενεργές

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Ιστότοπος ή διεύθυνση
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Προσθήκη ιστοτόπου
settings-sites-add-empty = Πληκτρολογήστε έναν ιστότοπο ή επικολλήστε μια διεύθυνση.
settings-sites-add-invalid = Εισαγάγετε έναν ιστότοπο όπως ebay.co.uk ή επικολλήστε μια διεύθυνση.
settings-sites-add-covers = Οι ρυθμίσεις για το { $site } καλύπτουν κάθε διεύθυνση του { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Εξαιρέσεις ψηφιακού αποτυπώματος: { $list }
settings-sites-differs-insecure = Ανοίγει χωρίς προειδοποίηση όταν ο ιστότοπος δεν είναι ασφαλής
settings-sites-differs-media =
    { $choice ->
        [allow] Βίντεο και ήχος: πάντα αποδοχή
        [ask] Βίντεο και ήχος: ερώτηση πρώτα
       *[block] Βίντεο και ήχος: πάντα απόρριψη
    }
settings-sites-differs-js-allow = Το JavaScript επιτρέπεται
settings-sites-differs-js-block = Το JavaScript απαγορεύεται
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } αφαιρεμένο στοιχείο
       *[other] { $count } αφαιρεμένα στοιχεία
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name }: ενεργό
       *[off] { $name }: ανενεργό
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } στοιχείο εμφανίζεται ξανά
       *[other] { $count } στοιχεία εμφανίζονται ξανά
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Ρυθμίσεις μόνο για διευθύνσεις αυτού του ιστοτόπου
settings-sites-remove = Αφαίρεση
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Αφαίρεση των επιλογών για το { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Επαναφέρει το { $site } στις προεπιλογές. Τα cookie και οι συνδέσεις λογαριασμών παραμένουν.
settings-sites-remove-title-host = Αφαιρεί τις επιλογές για το { $host }. Όλα προέρχονται ξανά από το { $site }.
settings-sites-remove-title-with-hosts = Επαναφέρει το { $site } στις προεπιλογές. Οι διευθύνσεις του { $site } διατηρούν τις επιλογές τους. Τα cookie και οι συνδέσεις λογαριασμών παραμένουν.
# The status line once a site's choices are removed.
settings-sites-removed = Το { $site } αφαιρέθηκε.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Αφαίρεση των επιλογών για το { $site };
settings-sites-reset-body =
    { $count ->
        [one] Οι επιλογές του { $site } επιστρέφουν στις προεπιλογές και το { -brand-short-name } διαγράφει τον κανόνα αφαιρεμένου στοιχείου του { $site } από «Τα φίλτρα μου».
       *[other] Οι επιλογές του { $site } επιστρέφουν στις προεπιλογές και το { -brand-short-name } διαγράφει τους { $count } κανόνες αφαιρεμένων στοιχείων του { $site } από «Τα φίλτρα μου».
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Οι επιλογές και οι εξαιρέσεις ψηφιακού αποτυπώματος του { $site } επιστρέφουν στις προεπιλογές και το { -brand-short-name } διαγράφει τον κανόνα αφαιρεμένου στοιχείου του { $site } από «Τα φίλτρα μου».
       *[other] Οι επιλογές και οι εξαιρέσεις ψηφιακού αποτυπώματος του { $site } επιστρέφουν στις προεπιλογές και το { -brand-short-name } διαγράφει τους { $count } κανόνες αφαιρεμένων στοιχείων του { $site } από «Τα φίλτρα μου».
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Αφαίρεση και διαγραφή { $count } κανόνα
       *[other] Αφαίρεση και διαγραφή { $count } κανόνων
    }
settings-sites-reset-keeps = Τα cookie, οι συνδέσεις λογαριασμών και τα δεδομένα ιστοτόπου παραμένουν. Παραμένετε συνδεδεμένοι.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Σταματά μια λήψη
settings-sites-hidden-show = Εμφάνιση ξανά
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Εμφάνιση ξανά: { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Άνοιγμα στο «Τα φίλτρα μου»

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } και { $count } ακόμη επιλογή
       *[other] { $first } και { $count } ακόμη επιλογές
    }
settings-sites-page-stored-zoom-first = Ζουμ στο { $percent }%
settings-sites-page-stored-zoom-later = ζουμ στο { $percent }%
settings-sites-page-stored-spellcheck-first = Ορθογραφικός έλεγχος: { $language }
settings-sites-page-stored-spellcheck-later = ορθογραφικός έλεγχος: { $language }
settings-sites-page-stored-upload-first = Απομνημονευμένος φάκελος μεταφόρτωσης
settings-sites-page-stored-upload-later = απομνημονευμένος φάκελος μεταφόρτωσης
settings-sites-page-stored-data-first = { $size } δεδομένων ιστοτόπου
settings-sites-page-stored-data-later = με { $size } δεδομένων ιστοτόπου
settings-sites-page-stored-cookies-first = Cookie
settings-sites-page-stored-cookies-later = με cookie
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Ιστότοποι
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Ρυθμίσεις
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Περισσότερα
# The accessible name of that button.
settings-sites-page-more-label = Περισσότερα για αυτόν τον ιστότοπο
# The menu's item.
settings-sites-page-add-address-item = Προσθήκη διεύθυνσης…
settings-sites-page-private-note = Οι αλλαγές σε αυτόν τον ιστότοπο ισχύουν μέχρι να κλείσετε αυτό το ιδιωτικό παράθυρο
settings-sites-page-nothing-saved = Δεν έχει αποθηκευτεί τίποτα για το { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Ισχύει για
settings-sites-page-scope-whole = Ολόκληρος ο ιστότοπος
# The last choice in that menu.
settings-sites-page-scope-add-address = Προσθήκη διεύθυνσης…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Διεύθυνση στο { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Προσθήκη διεύθυνσης
settings-sites-page-add-address-covers-host = Τα δικαιώματα αποθηκεύονται μόνο για το { $address }. Οι υπόλοιπες ρυθμίσεις καλύπτουν το { $host }.
settings-sites-page-add-address-covers-site = Τα δικαιώματα αποθηκεύονται μόνο για το { $address }. Οι υπόλοιπες ρυθμίσεις καλύπτουν ολόκληρο τον ιστότοπο.
settings-sites-page-add-address-empty = Πληκτρολογήστε μια διεύθυνση του { $site }.
settings-sites-page-add-address-invalid = Εισαγάγετε μια διεύθυνση του { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Ολόκληρος ο ιστότοπος
settings-sites-page-whole-note = Αυτές οι ρυθμίσεις καλύπτουν κάθε διεύθυνση του { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Για το { $host }
settings-sites-page-host-note = Ό,τι δεν έχει οριστεί για το { $host } ακολουθεί ολόκληρο τον ιστότοπο.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Προεπιλογή
settings-sites-page-protections = Προστασίες
settings-sites-page-protections-description = Οι προστασίες αποκλείουν ιχνηλάτες και διαφημίσεις και αντιστέκονται στο ψηφιακό αποτύπωμα.
settings-sites-page-media = Βίντεο και ήχος
settings-sites-page-media-default =
    { $choice ->
        [allow] Προεπιλογή για όλους τους ιστοτόπους: Πάντα αποδοχή
        [ask] Προεπιλογή για όλους τους ιστοτόπους: Ερώτηση πρώτα
       *[block] Προεπιλογή για όλους τους ιστοτόπους: Πάντα απόρριψη
    }
settings-sites-page-exceptions = Εξαιρέσεις ψηφιακού αποτυπώματος
settings-sites-page-exceptions-description = Τα σενάρια αυτής της λίστας μπορούν να διαβάζουν στοιχεία της συσκευής σας.
settings-sites-page-exceptions-protection-off = Η προστασία από ψηφιακό αποτύπωμα είναι ανενεργή για αυτόν τον ιστότοπο, οπότε ο ιστότοπος μπορεί να διαβάζει κάθε τιμή.
settings-sites-page-exceptions-private = Τα ιδιωτικά παράθυρα δεν μπορούν να διατηρούν εξαιρέσεις ψηφιακού αποτυπώματος.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Επιτρέπεται
settings-sites-page-javascript-blocked = Απαγορεύεται
settings-sites-page-javascript-default-allowed = Προεπιλογή για όλους τους ιστοτόπους: επιτρέπεται
settings-sites-page-javascript-default-blocked = Προεπιλογή για όλους τους ιστοτόπους: απαγορεύεται
settings-sites-page-keep-links = Διατήρηση συνδέσμων σε αυτήν την καρτέλα
settings-sites-page-keep-links-description = Οι σύνδεσμοι μεταξύ σελίδων του { $site } δεν μπορούν να ανοίξουν νέα καρτέλα ή νέο παράθυρο.
settings-sites-page-identify-as-chrome = Παρουσίαση ως Chrome
settings-sites-page-identify-as-chrome-description = Δηλώνει σε αυτόν τον ιστότοπο ότι χρησιμοποιείτε Chrome. Ορισμένοι ιστότοποι αποκλείουν άλλα προγράμματα περιήγησης ή δεν λειτουργούν σωστά σε αυτά. Η αλλαγή ανανεώνει τις ανοικτές καρτέλες του ιστοτόπου.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Επεκτάσεις

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Δικαιώματα
settings-sites-page-permissions-description = Ισχύουν σε κάθε Workspace.
settings-sites-page-permissions-none = Δεν έχουν αποθηκευτεί δικαιώματα για το { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } σε σελίδες { $scheme }
settings-sites-page-permission-name-address = { $label } για το { $address }
settings-sites-page-permission-name-scheme-address = { $label } σε σελίδες { $scheme } για το { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Προεπιλογή ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Αποδοχή
settings-sites-page-cookie-block = Φραγή
settings-sites-page-permission-granted-by-default = Το { -brand-short-name } το παραχωρεί από προεπιλογή
settings-sites-page-permission-cookie-exception = Εξαίρεση από τη ρύθμισή σας για τα cookie

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Αφαιρεμένα στοιχεία
settings-sites-page-hidden-every-port = Τα αφαιρεμένα στοιχεία παραμένουν αφαιρεμένα σε κάθε θύρα του { $host }.
settings-sites-page-hidden-empty-title = Τίποτα αφαιρεμένο ακόμη
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Τα μέρη αυτού του ιστοτόπου που αφαιρείτε με το «Αφαίρεση από αυτόν τον ιστότοπο» εμφανίζονται εδώ.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] Το { $host } ακολουθεί επίσης { $count } κανόνα για ολόκληρο τον ιστότοπο.
       *[other] Το { $host } ακολουθεί επίσης { $count } κανόνες για ολόκληρο τον ιστότοπο.
    }
settings-sites-page-markup = Σημειώσεις Markup
settings-sites-page-markup-empty-title = Καμία σημείωση Markup
settings-sites-page-markup-empty-body = Οι σημειώσεις που δημιουργείτε με το Markup στις σελίδες αυτού του ιστοτόπου εμφανίζονται εδώ.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } σημείωση
       *[other] { $count } σημειώσεις
    }
settings-sites-page-markup-open = Άνοιγμα
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Άνοιγμα του { $page }
settings-sites-page-markup-clear = Απαλοιφή σημειώσεων Markup
settings-sites-page-markup-clear-title = Απαλοιφή των σημειώσεων Markup στο { $site };
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } σημείωση και οι απαντήσεις της θα διαγραφούν από κάθε συσκευή.
       *[other] { $count } σημειώσεις και οι απαντήσεις τους θα διαγραφούν από κάθε συσκευή.
    }
settings-sites-page-markup-clear-confirm = Απαλοιφή
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Αφαίρεση
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Αφαιρέθηκε
settings-sites-page-style-undo = Αναίρεση
settings-sites-page-style-inherited-site = { $style }. Αυτό το Colorshift είναι αποθηκευμένο για ολόκληρο τον ιστότοπο.
settings-sites-page-style-inherited-host = { $style }. Αυτό το Colorshift είναι αποθηκευμένο για το { $host }.
settings-sites-page-style-empty-title = Κανένα Colorshift ακόμη
settings-sites-page-style-empty-body = Τα χρώματα, το θέμα και η γραμματοσειρά που επιλέγετε με το Colorshift εμφανίζονται εδώ.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Δεδομένα ιστοτόπου
settings-sites-page-data-reading = Η ανάγνωση των αποθηκευμένων δεδομένων συνεχίζεται. Τα Workspace και τα μεγέθη εμφανίζονται εδώ όταν ολοκληρωθεί.
settings-sites-page-data-reading-slow = Η ανάγνωση των αποθηκευμένων δεδομένων καθυστερεί.
settings-sites-page-data-empty-title = Κανένα cookie ή δεδομένο ιστοτόπου
settings-sites-page-data-empty-body = Ό,τι αποθηκεύει αυτός ο ιστότοπος σε αυτήν τη συσκευή εμφανίζεται εδώ.
settings-sites-page-data-shared = Κοινόχρηστος χώρος cookie
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Απομονωμένο
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace χωρίς τίτλο
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Αφαιρεμένο Workspace
settings-sites-page-data-removed-description = Το Workspace διαγράφηκε
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Μόνο cookie
settings-sites-page-data-clear = Απαλοιφή
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Απαλοιφή: { $name }
settings-sites-page-data-not-cleared = Δεν έγινε απαλοιφή. Το { -brand-short-name } δεν μπόρεσε να γράψει στον δίσκο.
settings-sites-page-data-clear-again = Δοκιμή ξανά
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Δοκιμή απαλοιφής ξανά: { $name }
settings-sites-page-data-clear-everywhere = Απαλοιφή παντού
settings-sites-page-clear-everywhere-title = Απαλοιφή του { $site } παντού;
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Η απαλοιφή σάς αποσυνδέει από το { $site } σε κάθε Workspace.
settings-sites-page-clear-everywhere-body = Η απαλοιφή σάς αποσυνδέει από το { $site } σε κάθε Workspace και διαγράφει τα cookie και τα δεδομένα του ιστοτόπου.
settings-sites-page-clear-everywhere-body-size = Η απαλοιφή σάς αποσυνδέει από το { $site } σε κάθε Workspace και διαγράφει { $size } cookie και δεδομένων ιστοτόπου.
settings-sites-page-clear-everywhere-body-places = Η απαλοιφή σάς αποσυνδέει από το { $site } σε κάθε Workspace και διαγράφει τα cookie και τα δεδομένα του ιστοτόπου από: { $places }.
settings-sites-page-clear-everywhere-body-size-places = Η απαλοιφή σάς αποσυνδέει από το { $site } σε κάθε Workspace και διαγράφει { $size } cookie και δεδομένων ιστοτόπου από: { $places }.
settings-sites-page-clear-everywhere-confirm = Απαλοιφή και αποσύνδεση
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = κοινόχρηστος χώρος cookie
settings-sites-page-data-place-removed = αφαιρεμένο Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Διαγραφή δεδομένων αυτού του ιστοτόπου
settings-sites-page-forget-description = Διαγράφει όλα όσα διατηρεί το { -brand-short-name } για το { $site }, σε κάθε Workspace.
settings-sites-page-forget-nothing = Δεν υπάρχει τίποτα για διαγραφή.
settings-sites-page-forget-button = Διαγραφή δεδομένων…
# Announced once the site is forgotten.
settings-sites-page-forgotten = Τα δεδομένα του { $site } διαγράφηκαν
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Δοκιμή ξανά
