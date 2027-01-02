# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Klik op een deel van de pagina
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Kiezen
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup voor
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Hoeveel van de pagina

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Notitie
# The name of the switch between the two kinds of note below.
markup-kind-label = Soort
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Taak
markup-kind-comment = Opmerking
markup-delete = Verwijderen
markup-close = Sluiten
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Sluiten (Esc)
# The name of the field the note is typed in.
markup-field-label = Notitie
markup-placeholder-todo = Wat moet er gebeuren?
markup-placeholder-comment = Opmerking toevoegen
markup-save = Opslaan
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Opslaan (Enter)
# The reply field's name and its placeholder.
markup-reply = Beantwoorden
markup-send-reply = Antwoord verzenden
markup-send-reply-tooltip = Antwoord verzenden (Enter)
markup-delete-reply = Antwoord verwijderen
# The button on a to-do, by the to-do's state.
markup-mark-done = Markeren als voltooid
markup-reopen = Heropenen
# What a reply says when it only changed a to-do's state.
markup-marked-done = Gemarkeerd als voltooid
markup-reopened = Heropend
# Stands where a name would, beside a reply this person wrote.
markup-you = U

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Niet gevonden op deze pagina
markup-away-hidden = Nu verborgen op de pagina
markup-pinned-hidden = Vastgemaakt aan { $what }, nu verborgen
markup-pinned-quote-hidden = Vastgemaakt aan ‘{ $quote }’, nu verborgen

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = ‘{ $quote }’
markup-part-of-page = Deel van de pagina
markup-note-on-page = Notitie op de pagina
markup-by-you = Door u
markup-by-name = Door { $name }
markup-by-someone-else = Door iemand anders
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Gedeeld door { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } Markup-notitie
   *[other] { $count } Markup-notities
}
markup-tab-open-all = Alle Markup-notities openen
markup-tab-close-all = Alle Markup-notities sluiten
markup-tab-show = Markup-notities tonen
markup-tab-hide = Markup-notities verbergen
markup-tab-share = Markup-notities delen

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Markup-notities opslaan als bestand
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Markup-notities van { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Markup-notities
markup-file-name-untitled = Markup-notities

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Markup-notities op deze pagina wissen?
markup-clear-body = { $count ->
    [one] { $count } notitie en de antwoorden op de notitie worden van elk apparaat verwijderd.
   *[other] { $count } notities en de antwoorden op de notities worden van elk apparaat verwijderd.
}
markup-clear-confirm = Wissen
markup-clear-cancel = Annuleren

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup-notities
markup-sidebar-share =
    .aria-label = Markup-notities delen
    .title = Markup-notities delen
markup-sidebar-save =
    .aria-label = Markup-notities opslaan als bestand…
    .title = Markup-notities opslaan als bestand…
# The button that leaves Markup mode.
markup-sidebar-done = Gereed
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Hulpmiddel
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Tekst
markup-sidebar-tool-text-name = Tekst
markup-sidebar-tool-element =
    .title = Element
markup-sidebar-tool-element-name = Element
markup-sidebar-tool-page =
    .title = Pagina
markup-sidebar-tool-page-name = Pagina
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Markup tonen
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Alle Markup-notities openen
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Gedeelde notities
markup-sidebar-keep = Behouden
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Sleep over tekst met Tekst, of klik op een deel van de pagina met Element.
# The headings over the kinds of notes.
markup-sidebar-todos = Taken
markup-sidebar-comments = Opmerkingen
markup-sidebar-highlights = Markeringen
markup-sidebar-done-todos = Voltooide taken
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Voltooide taken op de pagina tonen
    .title = Op de pagina tonen
# The button that deletes every note on the page.
markup-sidebar-clear = Markup-notities wissen
