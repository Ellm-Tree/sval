# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Γραμμή εργαλείων PDF
sval-pdf-sidebar =
    .title = Πλαϊνή γραμμή σελίδων
    .aria-label = Πλαϊνή γραμμή σελίδων
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Πλαϊνή γραμμή σελίδων
    .aria-label = Πλαϊνή γραμμή σελίδων, με διάρθρωση, συνημμένα ή επίπεδα
sval-pdf-previous =
    .title = Προηγούμενη σελίδα
    .aria-label = Προηγούμενη σελίδα
sval-pdf-next =
    .title = Επόμενη σελίδα
    .aria-label = Επόμενη σελίδα
sval-pdf-page =
    .title = Αριθμός σελίδας
    .aria-label = Αριθμός σελίδας
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = από { $count }
sval-pdf-zoom-out =
    .title = Σμίκρυνση
    .aria-label = Σμίκρυνση
sval-pdf-zoom-in =
    .title = Μεγέθυνση
    .aria-label = Μεγέθυνση
sval-pdf-zoom =
    .title = Ζουμ
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Ζουμ
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Σελίδα { $page } από { $count }
sval-pdf-comment =
    .title = Σχόλια
    .aria-label = Σχόλια
sval-pdf-signature =
    .title = Προσθήκη υπογραφής
    .aria-label = Προσθήκη υπογραφής
sval-pdf-highlight =
    .title = Επισήμανση
    .aria-label = Επισήμανση
sval-pdf-text =
    .title = Προσθήκη κειμένου
    .aria-label = Προσθήκη κειμένου
sval-pdf-draw =
    .title = Σχεδίαση
    .aria-label = Σχεδίαση
sval-pdf-image =
    .title = Προσθήκη εικόνας
    .aria-label = Προσθήκη εικόνας
sval-pdf-print =
    .title = Εκτύπωση
    .aria-label = Εκτύπωση
sval-pdf-save =
    .title = Αποθήκευση
    .aria-label = Αποθήκευση
sval-pdf-more =
    .title = Περισσότερα εργαλεία PDF
    .aria-label = Περισσότερα εργαλεία PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Αυτόματο
sval-pdf-zoom-page-actual = Πραγματικό μέγεθος
sval-pdf-zoom-page-fit = Ολόκληρη σελίδα
sval-pdf-zoom-page-width = Πλάτος σελίδας
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Αυτόματο
sval-pdf-zoom-item-page-actual =
    .label = Πραγματικό μέγεθος
sval-pdf-zoom-item-page-fit =
    .label = Ολόκληρη σελίδα
sval-pdf-zoom-item-page-width =
    .label = Πλάτος σελίδας
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Σχόλια
sval-pdf-item-signature =
    .label = Προσθήκη υπογραφής
sval-pdf-item-highlight =
    .label = Επισήμανση
sval-pdf-item-text =
    .label = Προσθήκη κειμένου
sval-pdf-item-draw =
    .label = Σχεδίαση
sval-pdf-item-image =
    .label = Προσθήκη εικόνας
sval-pdf-item-print =
    .label = Εκτύπωση…
sval-pdf-item-save =
    .label = Αποθήκευση…
sval-pdf-item-present =
    .label = Παρουσίαση σε πλήρη οθόνη
sval-pdf-item-first =
    .label = Πρώτη σελίδα
sval-pdf-item-last =
    .label = Τελευταία σελίδα
sval-pdf-item-rotate-right =
    .label = Περιστροφή δεξιά
sval-pdf-item-rotate-left =
    .label = Περιστροφή αριστερά
sval-pdf-item-select-text =
    .label = Επιλογή κειμένου
sval-pdf-item-hand =
    .label = Κύλιση με σύρσιμο
sval-pdf-item-scroll-vertical =
    .label = Κάθετη κύλιση σελίδων
sval-pdf-item-scroll-horizontal =
    .label = Οριζόντια κύλιση σελίδων
sval-pdf-item-scroll-wrapped =
    .label = Εμφάνιση σελίδων σε πλέγμα
sval-pdf-item-scroll-page =
    .label = Εμφάνιση μίας σελίδας τη φορά
sval-pdf-item-spread-none =
    .label = Μονές σελίδες
sval-pdf-item-spread-odd =
    .label = Δύο σελίδες δίπλα δίπλα
sval-pdf-item-spread-even =
    .label = Δύο σελίδες δίπλα δίπλα μετά την πρώτη σελίδα
sval-pdf-item-properties =
    .label = Ιδιότητες εγγράφου

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Σχόλια
sval-pdf-popover-signature =
    .aria-label = Προσθήκη υπογραφής
sval-pdf-popover-highlight =
    .aria-label = Επισήμανση
sval-pdf-popover-text =
    .aria-label = Προσθήκη κειμένου
sval-pdf-popover-draw =
    .aria-label = Σχεδίαση
sval-pdf-popover-image =
    .aria-label = Προσθήκη εικόνας
sval-pdf-option-highlight-color =
    .aria-label = Χρώμα επισήμανσης
sval-pdf-color-yellow =
    .title = Κίτρινο
    .aria-label = Κίτρινο
sval-pdf-color-green =
    .title = Πράσινο
    .aria-label = Πράσινο
sval-pdf-color-blue =
    .title = Μπλε
    .aria-label = Μπλε
sval-pdf-color-pink =
    .title = Ροζ
    .aria-label = Ροζ
sval-pdf-color-red =
    .title = Κόκκινο
    .aria-label = Κόκκινο
sval-pdf-option-highlight-thickness = Πάχος
sval-pdf-option-show-highlights = Εμφάνιση επισημάνσεων
sval-pdf-option-text-color = Χρώμα
sval-pdf-option-text-size = Μέγεθος
sval-pdf-option-draw-color = Χρώμα
sval-pdf-option-draw-thickness = Πάχος
sval-pdf-option-draw-opacity = Αδιαφάνεια
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Νέα υπογραφή…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Διαγραφή υπογραφής
    .aria-label = Διαγραφή υπογραφής: { $description }
sval-pdf-option-image-new = Επιλογή εικόνας…
sval-pdf-option-no-comments = Κανένα σχόλιο ακόμη. Επισημάνετε ένα κείμενο και έπειτα προσθέστε σχόλιο στην επισήμανση.
