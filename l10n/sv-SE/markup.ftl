# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Klicka på en del av sidan
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Välj
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup för
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Hur mycket av sidan

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Anteckning
# The name of the switch between the two kinds of note below.
markup-kind-label = Typ
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Uppgift
markup-kind-comment = Kommentar
markup-delete = Ta bort
markup-close = Stäng
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Stäng (Esc)
# The name of the field the note is typed in.
markup-field-label = Anteckning
markup-placeholder-todo = Vad behöver göras?
markup-placeholder-comment = Lägg till en kommentar
markup-save = Spara
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Spara (Enter)
# The reply field's name and its placeholder.
markup-reply = Svara
markup-send-reply = Skicka svar
markup-send-reply-tooltip = Skicka svar (Enter)
markup-delete-reply = Ta bort svar
# The button on a to-do, by the to-do's state.
markup-mark-done = Markera som klar
markup-reopen = Öppna igen
# What a reply says when it only changed a to-do's state.
markup-marked-done = Markerad som klar
markup-reopened = Öppnad igen
# Stands where a name would, beside a reply this person wrote.
markup-you = Du

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Hittades inte på den här sidan
markup-away-hidden = Dold på sidan just nu
markup-pinned-hidden = Fäst vid { $what }, dold just nu
markup-pinned-quote-hidden = Fäst vid ”{ $quote }”, dold just nu

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = ”{ $quote }”
markup-part-of-page = Del av sidan
markup-note-on-page = Anteckning på sidan
markup-by-you = Av dig
markup-by-name = Av { $name }
markup-by-someone-else = Av någon annan
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Delad av { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } Markup-anteckning
   *[other] { $count } Markup-anteckningar
}
markup-tab-open-all = Öppna alla Markup-anteckningar
markup-tab-close-all = Stäng alla Markup-anteckningar
markup-tab-show = Visa Markup-anteckningar
markup-tab-hide = Dölj Markup-anteckningar
markup-tab-share = Dela Markup-anteckningar

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Spara Markup-anteckningar som fil
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Markup-anteckningar från { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Markup-anteckningar
markup-file-name-untitled = Markup-anteckningar

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Rensa Markup-anteckningarna på den här sidan?
markup-clear-body = { $count ->
    [one] { $count } anteckning och anteckningens svar tas bort från alla enheter.
   *[other] { $count } anteckningar och anteckningarnas svar tas bort från alla enheter.
}
markup-clear-confirm = Rensa
markup-clear-cancel = Avbryt

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup-anteckningar
markup-sidebar-share =
    .aria-label = Dela Markup-anteckningar
    .title = Dela Markup-anteckningar
markup-sidebar-save =
    .aria-label = Spara Markup-anteckningar som fil…
    .title = Spara Markup-anteckningar som fil…
# The button that leaves Markup mode.
markup-sidebar-done = Klar
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Verktyg
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Text
markup-sidebar-tool-text-name = Text
markup-sidebar-tool-element =
    .title = Element
markup-sidebar-tool-element-name = Element
markup-sidebar-tool-page =
    .title = Sida
markup-sidebar-tool-page-name = Sida
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Visa Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Öppna alla Markup-anteckningar
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Delade anteckningar
markup-sidebar-keep = Behåll
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Dra över text med Text, eller klicka på en del av sidan med Element.
# The headings over the kinds of notes.
markup-sidebar-todos = Uppgifter
markup-sidebar-comments = Kommentarer
markup-sidebar-highlights = Markeringar
markup-sidebar-done-todos = Klara uppgifter
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Visa klara uppgifter på sidan
    .title = Visa på sidan
# The button that deletes every note on the page.
markup-sidebar-clear = Rensa Markup-anteckningar
