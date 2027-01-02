# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Clique em uma parte da página
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Escolher
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Anotar
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Quanto da página

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Nota
# The name of the switch between the two kinds of note below.
markup-kind-label = Tipo
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Tarefa
markup-kind-comment = Comentário
markup-delete = Excluir
markup-close = Fechar
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Fechar (Esc)
# The name of the field the note is typed in.
markup-field-label = Nota
markup-placeholder-todo = O que precisa ser feito?
markup-placeholder-comment = Adicione um comentário
markup-save = Salvar
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Salvar (Enter)
# The reply field's name and its placeholder.
markup-reply = Responder
markup-send-reply = Enviar resposta
markup-send-reply-tooltip = Enviar resposta (Enter)
markup-delete-reply = Excluir resposta
# The button on a to-do, by the to-do's state.
markup-mark-done = Marcar como concluída
markup-reopen = Reabrir
# What a reply says when it only changed a to-do's state.
markup-marked-done = Marcada como concluída
markup-reopened = Reaberta
# Stands where a name would, beside a reply this person wrote.
markup-you = Você

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Não encontrada nesta página
markup-away-hidden = Oculta na página agora
markup-pinned-hidden = Fixada em { $what }, oculta agora
markup-pinned-quote-hidden = Fixada em “{ $quote }”, oculta agora

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Parte da página
markup-note-on-page = Nota na página
markup-by-you = Por você
markup-by-name = Por { $name }
markup-by-someone-else = Por outra pessoa
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Compartilhada por { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } nota de Markup
   *[other] { $count } notas de Markup
}
markup-tab-open-all = Abrir todas as notas de Markup
markup-tab-close-all = Fechar todas as notas de Markup
markup-tab-show = Mostrar notas de Markup
markup-tab-hide = Ocultar notas de Markup
markup-tab-share = Compartilhar notas de Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Salvar notas de Markup como arquivo
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Notas de Markup do { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Notas de Markup
markup-file-name-untitled = Notas de Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Limpar as notas de Markup desta página?
markup-clear-body = { $count ->
    [one] { $count } nota e as respostas da nota serão excluídas de todos os dispositivos.
   *[other] { $count } notas e as respostas das notas serão excluídas de todos os dispositivos.
}
markup-clear-confirm = Limpar
markup-clear-cancel = Cancelar

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Notas de Markup
markup-sidebar-share =
    .aria-label = Compartilhar notas de Markup
    .title = Compartilhar notas de Markup
markup-sidebar-save =
    .aria-label = Salvar notas de Markup como arquivo…
    .title = Salvar notas de Markup como arquivo…
# The button that leaves Markup mode.
markup-sidebar-done = Pronto
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Ferramenta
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
    .label = Abrir todas as notas de Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Notas compartilhadas
markup-sidebar-keep = Manter
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Arraste sobre um texto com Texto, ou clique em uma parte da página com Elemento.
# The headings over the kinds of notes.
markup-sidebar-todos = Tarefas
markup-sidebar-comments = Comentários
markup-sidebar-highlights = Destaques
markup-sidebar-done-todos = Tarefas concluídas
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Mostrar tarefas concluídas na página
    .title = Mostrar na página
# The button that deletes every note on the page.
markup-sidebar-clear = Limpar notas de Markup
