# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Klicken Sie auf einen Teil der Seite
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Wählen
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup für
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Wie viel von der Seite

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Notiz
# The name of the switch between the two kinds of note below.
markup-kind-label = Art
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = To-do
markup-kind-comment = Kommentar
markup-delete = Löschen
markup-close = Schließen
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Schließen (Esc)
# The name of the field the note is typed in.
markup-field-label = Notiz
markup-placeholder-todo = Was ist zu tun?
markup-placeholder-comment = Kommentar hinzufügen
markup-save = Speichern
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Speichern (Eingabetaste)
# The reply field's name and its placeholder.
markup-reply = Antworten
markup-send-reply = Antwort senden
markup-send-reply-tooltip = Antwort senden (Eingabetaste)
markup-delete-reply = Antwort löschen
# The button on a to-do, by the to-do's state.
markup-mark-done = Als erledigt markieren
markup-reopen = Wieder öffnen
# What a reply says when it only changed a to-do's state.
markup-marked-done = Als erledigt markiert
markup-reopened = Wieder geöffnet
# Stands where a name would, beside a reply this person wrote.
markup-you = Sie

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Auf dieser Seite nicht gefunden
markup-away-hidden = Auf der Seite gerade ausgeblendet
markup-pinned-hidden = Angeheftet an { $what }, gerade ausgeblendet
markup-pinned-quote-hidden = Angeheftet an „{ $quote }“, gerade ausgeblendet

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = „{ $quote }“
markup-part-of-page = Teil der Seite
markup-note-on-page = Notiz auf der Seite
markup-by-you = Von Ihnen
markup-by-name = Von { $name }
markup-by-someone-else = Von jemand anderem
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Geteilt von { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } Markup-Notiz
   *[other] { $count } Markup-Notizen
}
markup-tab-open-all = Alle Markup-Notizen öffnen
markup-tab-close-all = Alle Markup-Notizen schließen
markup-tab-show = Markup-Notizen anzeigen
markup-tab-hide = Markup-Notizen ausblenden
markup-tab-share = Markup-Notizen teilen

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Markup-Notizen als Datei speichern
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name }-Markup-Notizen
# The name the file starts with.
markup-file-name = { $title } - Markup-Notizen
markup-file-name-untitled = Markup-Notizen

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Markup-Notizen auf dieser Seite löschen?
markup-clear-body = { $count ->
    [one] { $count } Notiz und die Antworten darauf werden auf jedem Gerät gelöscht.
   *[other] { $count } Notizen und die Antworten darauf werden auf jedem Gerät gelöscht.
}
markup-clear-confirm = Löschen
markup-clear-cancel = Abbrechen

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup-Notizen
markup-sidebar-share =
    .aria-label = Markup-Notizen teilen
    .title = Markup-Notizen teilen
markup-sidebar-save =
    .aria-label = Markup-Notizen als Datei speichern…
    .title = Markup-Notizen als Datei speichern…
# The button that leaves Markup mode.
markup-sidebar-done = Fertig
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Werkzeug
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Text
markup-sidebar-tool-text-name = Text
markup-sidebar-tool-element =
    .title = Element
markup-sidebar-tool-element-name = Element
markup-sidebar-tool-page =
    .title = Seite
markup-sidebar-tool-page-name = Seite
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Markup anzeigen
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Alle Markup-Notizen öffnen
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Geteilte Notizen
markup-sidebar-keep = Behalten
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Ziehen Sie mit „Text“ über Text oder klicken Sie mit „Element“ auf einen Teil der Seite.
# The headings over the kinds of notes.
markup-sidebar-todos = To-dos
markup-sidebar-comments = Kommentare
markup-sidebar-highlights = Hervorhebungen
markup-sidebar-done-todos = Erledigte To-dos
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Erledigte To-dos auf der Seite anzeigen
    .title = Auf der Seite anzeigen
# The button that deletes every note on the page.
markup-sidebar-clear = Markup-Notizen löschen
