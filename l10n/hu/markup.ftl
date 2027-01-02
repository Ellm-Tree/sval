# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Kattintson az oldal egy részére
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Kiválasztás
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Jegyzet ide:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Az oldal mekkora része

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Jegyzet
# The name of the switch between the two kinds of note below.
markup-kind-label = Típus
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Teendő
markup-kind-comment = Megjegyzés
markup-delete = Törlés
markup-close = Bezárás
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Bezárás (Esc)
# The name of the field the note is typed in.
markup-field-label = Jegyzet
markup-placeholder-todo = Mi a teendő?
markup-placeholder-comment = Megjegyzés hozzáadása
markup-save = Mentés
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Mentés (Enter)
# The reply field's name and its placeholder.
markup-reply = Válasz
markup-send-reply = Válasz küldése
markup-send-reply-tooltip = Válasz küldése (Enter)
markup-delete-reply = Válasz törlése
# The button on a to-do, by the to-do's state.
markup-mark-done = Megjelölés készként
markup-reopen = Újranyitás
# What a reply says when it only changed a to-do's state.
markup-marked-done = Készként megjelölve
markup-reopened = Újranyitva
# Stands where a name would, beside a reply this person wrote.
markup-you = Ön

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Nem található ezen az oldalon
markup-away-hidden = Most rejtve van az oldalon
markup-pinned-hidden = Ide rögzítve: { $what }, most rejtve
markup-pinned-quote-hidden = Ide rögzítve: „{ $quote }”, most rejtve

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = „{ $quote }”
markup-part-of-page = Az oldal egy része
markup-note-on-page = Jegyzet az oldalon
markup-by-you = Ön írta
markup-by-name = Írta: { $name }
markup-by-someone-else = Valaki más írta
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Megosztotta: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } Markup-jegyzet
   *[other] { $count } Markup-jegyzet
}
markup-tab-open-all = Összes Markup-jegyzet megnyitása
markup-tab-close-all = Összes Markup-jegyzet bezárása
markup-tab-show = Markup-jegyzetek megjelenítése
markup-tab-hide = Markup-jegyzetek elrejtése
markup-tab-share = Markup-jegyzetek megosztása

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Markup-jegyzetek mentése fájlba
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } Markup-jegyzetek
# The name the file starts with.
markup-file-name = { $title } - Markup-jegyzetek
markup-file-name-untitled = Markup-jegyzetek

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Törli az oldal Markup-jegyzeteit?
markup-clear-body = { $count ->
    [one] { $count } jegyzet és a rá adott válaszok minden eszközről törlődnek.
   *[other] { $count } jegyzet és a rájuk adott válaszok minden eszközről törlődnek.
}
markup-clear-confirm = Törlés
markup-clear-cancel = Mégse

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup-jegyzetek
markup-sidebar-share =
    .aria-label = Markup-jegyzetek megosztása
    .title = Markup-jegyzetek megosztása
markup-sidebar-save =
    .aria-label = Markup-jegyzetek mentése fájlba…
    .title = Markup-jegyzetek mentése fájlba…
# The button that leaves Markup mode.
markup-sidebar-done = Kész
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Eszköz
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Szöveg
markup-sidebar-tool-text-name = Szöveg
markup-sidebar-tool-element =
    .title = Elem
markup-sidebar-tool-element-name = Elem
markup-sidebar-tool-page =
    .title = Oldal
markup-sidebar-tool-page-name = Oldal
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Markup megjelenítése
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Összes Markup-jegyzet megnyitása
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Megosztott jegyzetek
markup-sidebar-keep = Megtartás
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = A Szöveg eszközzel húzza végig az egeret a szövegen, vagy az Elem eszközzel kattintson az oldal egy részére.
# The headings over the kinds of notes.
markup-sidebar-todos = Teendők
markup-sidebar-comments = Megjegyzések
markup-sidebar-highlights = Kiemelések
markup-sidebar-done-todos = Elvégzett teendők
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Elvégzett teendők megjelenítése az oldalon
    .title = Megjelenítés az oldalon
# The button that deletes every note on the page.
markup-sidebar-clear = Markup-jegyzetek törlése
