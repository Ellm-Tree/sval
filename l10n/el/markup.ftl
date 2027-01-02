# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Κάντε κλικ σε ένα μέρος της σελίδας
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Επιλογή
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup σε
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Πόσο μέρος της σελίδας

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Σημείωση
# The name of the switch between the two kinds of note below.
markup-kind-label = Είδος
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Εκκρεμότητα
markup-kind-comment = Σχόλιο
markup-delete = Διαγραφή
markup-close = Κλείσιμο
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Κλείσιμο (Esc)
# The name of the field the note is typed in.
markup-field-label = Σημείωση
markup-placeholder-todo = Τι πρέπει να γίνει;
markup-placeholder-comment = Προσθέστε ένα σχόλιο
markup-save = Αποθήκευση
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Αποθήκευση (Enter)
# The reply field's name and its placeholder.
markup-reply = Απάντηση
markup-send-reply = Αποστολή απάντησης
markup-send-reply-tooltip = Αποστολή απάντησης (Enter)
markup-delete-reply = Διαγραφή απάντησης
# The button on a to-do, by the to-do's state.
markup-mark-done = Σήμανση ως ολοκληρωμένης
markup-reopen = Άνοιγμα ξανά
# What a reply says when it only changed a to-do's state.
markup-marked-done = Σημάνθηκε ως ολοκληρωμένη
markup-reopened = Άνοιξε ξανά
# Stands where a name would, beside a reply this person wrote.
markup-you = Εσείς

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Δεν βρέθηκε σε αυτήν τη σελίδα
markup-away-hidden = Κρυμμένο στη σελίδα αυτήν τη στιγμή
markup-pinned-hidden = Καρφιτσωμένη στο { $what }, κρυμμένο αυτήν τη στιγμή
markup-pinned-quote-hidden = Καρφιτσωμένη στο «{ $quote }», κρυμμένο αυτήν τη στιγμή

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = «{ $quote }»
markup-part-of-page = Μέρος της σελίδας
markup-note-on-page = Σημείωση στη σελίδα
markup-by-you = Από εσάς
markup-by-name = Από: { $name }
markup-by-someone-else = Από κάποιον άλλο
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Κοινοποιήθηκε από: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } σημείωση Markup
   *[other] { $count } σημειώσεις Markup
}
markup-tab-open-all = Άνοιγμα όλων των σημειώσεων Markup
markup-tab-close-all = Κλείσιμο όλων των σημειώσεων Markup
markup-tab-show = Εμφάνιση σημειώσεων Markup
markup-tab-hide = Απόκρυψη σημειώσεων Markup
markup-tab-share = Κοινοποίηση σημειώσεων Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Αποθήκευση σημειώσεων Markup ως αρχείου
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Σημειώσεις Markup του { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Σημειώσεις Markup
markup-file-name-untitled = Σημειώσεις Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Απαλοιφή των σημειώσεων Markup αυτής της σελίδας;
markup-clear-body = { $count ->
    [one] { $count } σημείωση και οι απαντήσεις της θα διαγραφούν από κάθε συσκευή.
   *[other] { $count } σημειώσεις και οι απαντήσεις τους θα διαγραφούν από κάθε συσκευή.
}
markup-clear-confirm = Απαλοιφή
markup-clear-cancel = Ακύρωση

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Σημειώσεις Markup
markup-sidebar-share =
    .aria-label = Κοινοποίηση σημειώσεων Markup
    .title = Κοινοποίηση σημειώσεων Markup
markup-sidebar-save =
    .aria-label = Αποθήκευση σημειώσεων Markup ως αρχείου…
    .title = Αποθήκευση σημειώσεων Markup ως αρχείου…
# The button that leaves Markup mode.
markup-sidebar-done = Τέλος
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Εργαλείο
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Κείμενο
markup-sidebar-tool-text-name = Κείμενο
markup-sidebar-tool-element =
    .title = Στοιχείο
markup-sidebar-tool-element-name = Στοιχείο
markup-sidebar-tool-page =
    .title = Σελίδα
markup-sidebar-tool-page-name = Σελίδα
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Εμφάνιση Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Άνοιγμα όλων των σημειώσεων Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Κοινόχρηστες σημειώσεις
markup-sidebar-keep = Διατήρηση
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Σύρετε πάνω σε κείμενο με το «Κείμενο» ή κάντε κλικ σε ένα μέρος της σελίδας με το «Στοιχείο».
# The headings over the kinds of notes.
markup-sidebar-todos = Εκκρεμότητες
markup-sidebar-comments = Σχόλια
markup-sidebar-highlights = Επισημάνσεις
markup-sidebar-done-todos = Ολοκληρωμένες εκκρεμότητες
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Εμφάνιση ολοκληρωμένων εκκρεμοτήτων στη σελίδα
    .title = Εμφάνιση στη σελίδα
# The button that deletes every note on the page.
markup-sidebar-clear = Απαλοιφή σημειώσεων Markup
