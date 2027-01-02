# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Haz clic en una parte de la página
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Elegir
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Anotar
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Qué tanto de la página

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Nota
# The name of the switch between the two kinds of note below.
markup-kind-label = Tipo
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Pendiente
markup-kind-comment = Comentario
markup-delete = Eliminar
markup-close = Cerrar
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Cerrar (Esc)
# The name of the field the note is typed in.
markup-field-label = Nota
markup-placeholder-todo = ¿Qué hay que hacer?
markup-placeholder-comment = Agrega un comentario
markup-save = Guardar
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Guardar (Enter)
# The reply field's name and its placeholder.
markup-reply = Responder
markup-send-reply = Enviar respuesta
markup-send-reply-tooltip = Enviar respuesta (Enter)
markup-delete-reply = Eliminar respuesta
# The button on a to-do, by the to-do's state.
markup-mark-done = Marcar como terminado
markup-reopen = Reabrir
# What a reply says when it only changed a to-do's state.
markup-marked-done = Marcado como terminado
markup-reopened = Reabierto
# Stands where a name would, beside a reply this person wrote.
markup-you = Tú

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = No se encontró en esta página
markup-away-hidden = Por ahora no se ve en la página
markup-pinned-hidden = Anclada a { $what }, que por ahora no se ve
markup-pinned-quote-hidden = Anclada a “{ $quote }”, que por ahora no se ve

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Parte de la página
markup-note-on-page = Nota en la página
markup-by-you = Tuya
markup-by-name = De { $name }
markup-by-someone-else = De otra persona
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Compartida por { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } nota de Markup
   *[other] { $count } notas de Markup
}
markup-tab-open-all = Abrir todas las notas de Markup
markup-tab-close-all = Cerrar todas las notas de Markup
markup-tab-show = Mostrar notas de Markup
markup-tab-hide = Ocultar notas de Markup
markup-tab-share = Compartir notas de Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Guardar notas de Markup como archivo
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Notas de Markup de { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Notas de Markup
markup-file-name-untitled = Notas de Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = ¿Borrar las notas de Markup de esta página?
markup-clear-body = { $count ->
    [one] { $count } nota y las respuestas de la nota se eliminarán de todos los dispositivos.
   *[other] { $count } notas y sus respuestas se eliminarán de todos los dispositivos.
}
markup-clear-confirm = Borrar
markup-clear-cancel = Cancelar

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Notas de Markup
markup-sidebar-share =
    .aria-label = Compartir notas de Markup
    .title = Compartir notas de Markup
markup-sidebar-save =
    .aria-label = Guardar notas de Markup como archivo…
    .title = Guardar notas de Markup como archivo…
# The button that leaves Markup mode.
markup-sidebar-done = Listo
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Herramienta
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Texto
markup-sidebar-tool-text-name = Texto
markup-sidebar-tool-element =
    .title = Elemento
markup-sidebar-tool-element-name = Elemento
markup-sidebar-tool-page =
    .title = Página
markup-sidebar-tool-page-name = Página
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Mostrar Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Abrir todas las notas de Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Notas compartidas
markup-sidebar-keep = Conservar
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Arrastra sobre el texto con Texto, o haz clic en una parte de la página con Elemento.
# The headings over the kinds of notes.
markup-sidebar-todos = Pendientes
markup-sidebar-comments = Comentarios
markup-sidebar-highlights = Resaltados
markup-sidebar-done-todos = Pendientes terminados
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Mostrar los pendientes terminados en la página
    .title = Mostrar en la página
# The button that deletes every note on the page.
markup-sidebar-clear = Borrar notas de Markup
