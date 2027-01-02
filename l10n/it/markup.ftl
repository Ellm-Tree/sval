# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Fai clic su una parte della pagina
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Scegli
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup su
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Quanta parte della pagina

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Nota
# The name of the switch between the two kinds of note below.
markup-kind-label = Tipo
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Attività
markup-kind-comment = Commento
markup-delete = Elimina
markup-close = Chiudi
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Chiudi (Esc)
# The name of the field the note is typed in.
markup-field-label = Nota
markup-placeholder-todo = Che cosa c’è da fare?
markup-placeholder-comment = Aggiungi un commento
markup-save = Salva
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Salva (Invio)
# The reply field's name and its placeholder.
markup-reply = Rispondi
markup-send-reply = Invia risposta
markup-send-reply-tooltip = Invia risposta (Invio)
markup-delete-reply = Elimina risposta
# The button on a to-do, by the to-do's state.
markup-mark-done = Segna come completata
markup-reopen = Riapri
# What a reply says when it only changed a to-do's state.
markup-marked-done = Segnata come completata
markup-reopened = Riaperta
# Stands where a name would, beside a reply this person wrote.
markup-you = Tu

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Non trovata in questa pagina
markup-away-hidden = Al momento nascosta nella pagina
markup-pinned-hidden = Appuntata a { $what }, al momento nascosta
markup-pinned-quote-hidden = Appuntata a “{ $quote }”, al momento nascosta

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Parte della pagina
markup-note-on-page = Nota sulla pagina
markup-by-you = Scritta da te
markup-by-name = Di { $name }
markup-by-someone-else = Di un’altra persona
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Condivisa da { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } nota di Markup
   *[other] { $count } note di Markup
}
markup-tab-open-all = Apri tutte le note di Markup
markup-tab-close-all = Chiudi tutte le note di Markup
markup-tab-show = Mostra le note di Markup
markup-tab-hide = Nascondi le note di Markup
markup-tab-share = Condividi le note di Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Salva le note di Markup come file
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Note di Markup di { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Note di Markup
markup-file-name-untitled = Note di Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Cancellare le note di Markup di questa pagina?
markup-clear-body = { $count ->
    [one] { $count } nota e le relative risposte verranno eliminate da tutti i dispositivi.
   *[other] { $count } note e le relative risposte verranno eliminate da tutti i dispositivi.
}
markup-clear-confirm = Cancella
markup-clear-cancel = Annulla

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Note di Markup
markup-sidebar-share =
    .aria-label = Condividi le note di Markup
    .title = Condividi le note di Markup
markup-sidebar-save =
    .aria-label = Salva le note di Markup come file…
    .title = Salva le note di Markup come file…
# The button that leaves Markup mode.
markup-sidebar-done = Fatto
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Strumento
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Testo
markup-sidebar-tool-text-name = Testo
markup-sidebar-tool-element =
    .title = Elemento
markup-sidebar-tool-element-name = Elemento
markup-sidebar-tool-page =
    .title = Pagina
markup-sidebar-tool-page-name = Pagina
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Mostra Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Apri tutte le note di Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Note condivise
markup-sidebar-keep = Conserva
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Trascina sul testo con Testo, oppure fai clic su una parte della pagina con Elemento.
# The headings over the kinds of notes.
markup-sidebar-todos = Attività
markup-sidebar-comments = Commenti
markup-sidebar-highlights = Evidenziazioni
markup-sidebar-done-todos = Attività completate
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Mostra le attività completate sulla pagina
    .title = Mostra sulla pagina
# The button that deletes every note on the page.
markup-sidebar-clear = Cancella le note di Markup
