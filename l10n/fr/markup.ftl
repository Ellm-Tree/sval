# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Cliquez sur une partie de la page
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Choisir
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Annoter :
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Étendue de la sélection dans la page

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Note
# The name of the switch between the two kinds of note below.
markup-kind-label = Type
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Tâche
markup-kind-comment = Commentaire
markup-delete = Supprimer
markup-close = Fermer
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Fermer (Échap)
# The name of the field the note is typed in.
markup-field-label = Note
markup-placeholder-todo = Que faut-il faire ?
markup-placeholder-comment = Ajouter un commentaire
markup-save = Enregistrer
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Enregistrer (Entrée)
# The reply field's name and its placeholder.
markup-reply = Répondre
markup-send-reply = Envoyer la réponse
markup-send-reply-tooltip = Envoyer la réponse (Entrée)
markup-delete-reply = Supprimer la réponse
# The button on a to-do, by the to-do's state.
markup-mark-done = Marquer comme terminée
markup-reopen = Rouvrir
# What a reply says when it only changed a to-do's state.
markup-marked-done = Marquée comme terminée
markup-reopened = Rouverte
# Stands where a name would, beside a reply this person wrote.
markup-you = Vous

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Introuvable sur cette page
markup-away-hidden = Invisible sur la page pour l’instant
markup-pinned-hidden = Épinglée à { $what }, invisible pour l’instant
markup-pinned-quote-hidden = Épinglée à « { $quote } », masqué pour l’instant

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = « { $quote } »
markup-part-of-page = Partie de la page
markup-note-on-page = Note sur la page
markup-by-you = Par vous
markup-by-name = Par { $name }
markup-by-someone-else = Par quelqu’un d’autre
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Partagée par { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } note Markup
   *[other] { $count } notes Markup
}
markup-tab-open-all = Ouvrir toutes les notes Markup
markup-tab-close-all = Fermer toutes les notes Markup
markup-tab-show = Afficher les notes Markup
markup-tab-hide = Masquer les notes Markup
markup-tab-share = Partager les notes Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Enregistrer les notes Markup dans un fichier
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Notes Markup { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Notes Markup
markup-file-name-untitled = Notes Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Effacer les notes Markup de cette page ?
markup-clear-body = { $count ->
    [one] { $count } note et les réponses à cette note seront supprimées de tous les appareils.
   *[other] { $count } notes et les réponses à ces notes seront supprimées de tous les appareils.
}
markup-clear-confirm = Effacer
markup-clear-cancel = Annuler

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Notes Markup
markup-sidebar-share =
    .aria-label = Partager les notes Markup
    .title = Partager les notes Markup
markup-sidebar-save =
    .aria-label = Enregistrer les notes Markup dans un fichier…
    .title = Enregistrer les notes Markup dans un fichier…
# The button that leaves Markup mode.
markup-sidebar-done = Terminé
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Outil
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Texte
markup-sidebar-tool-text-name = Texte
markup-sidebar-tool-element =
    .title = Élément
markup-sidebar-tool-element-name = Élément
markup-sidebar-tool-page =
    .title = Page
markup-sidebar-tool-page-name = Page
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Afficher le Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Ouvrir toutes les notes Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Notes partagées
markup-sidebar-keep = Conserver
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Faites glisser sur du texte avec Texte, ou cliquez sur une partie de la page avec Élément.
# The headings over the kinds of notes.
markup-sidebar-todos = Tâches
markup-sidebar-comments = Commentaires
markup-sidebar-highlights = Surlignages
markup-sidebar-done-todos = Tâches terminées
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Afficher les tâches terminées sur la page
    .title = Afficher sur la page
# The button that deletes every note on the page.
markup-sidebar-clear = Effacer les notes Markup
