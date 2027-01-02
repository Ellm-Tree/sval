# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Klikněte na část stránky
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Vybrat
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Poznámka k:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Jak velká část stránky

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Poznámka
# The name of the switch between the two kinds of note below.
markup-kind-label = Druh
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Úkol
markup-kind-comment = Komentář
markup-delete = Smazat
markup-close = Zavřít
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Zavřít (Esc)
# The name of the field the note is typed in.
markup-field-label = Poznámka
markup-placeholder-todo = Co je potřeba udělat?
markup-placeholder-comment = Přidejte komentář
markup-save = Uložit
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Uložit (Enter)
# The reply field's name and its placeholder.
markup-reply = Odpovědět
markup-send-reply = Odeslat odpověď
markup-send-reply-tooltip = Odeslat odpověď (Enter)
markup-delete-reply = Smazat odpověď
# The button on a to-do, by the to-do's state.
markup-mark-done = Označit jako hotové
markup-reopen = Znovu otevřít
# What a reply says when it only changed a to-do's state.
markup-marked-done = Označeno jako hotové
markup-reopened = Znovu otevřeno
# Stands where a name would, beside a reply this person wrote.
markup-you = Vy

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Na této stránce nenalezeno
markup-away-hidden = Na stránce je teď skryté
markup-pinned-hidden = Připnuto k: { $what }, teď skryté
markup-pinned-quote-hidden = Připnuto k „{ $quote }“, teď skryté

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = „{ $quote }“
markup-part-of-page = Část stránky
markup-note-on-page = Poznámka na stránce
markup-by-you = Od vás
markup-by-name = Autor: { $name }
markup-by-someone-else = Od někoho jiného
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Sdílí: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count =
    { $count ->
        [one] { $count } poznámka Markupu
        [few] { $count } poznámky Markupu
        [many] { $count } poznámky Markupu
       *[other] { $count } poznámek Markupu
    }
markup-tab-open-all = Otevřít všechny poznámky Markupu
markup-tab-close-all = Zavřít všechny poznámky Markupu
markup-tab-show = Zobrazit poznámky Markupu
markup-tab-hide = Skrýt poznámky Markupu
markup-tab-share = Sdílet poznámky Markupu

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Uložit poznámky Markupu jako soubor
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Poznámky Markupu aplikace { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - poznámky Markupu
markup-file-name-untitled = Poznámky Markupu

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Vymazat poznámky Markupu na této stránce?
markup-clear-body =
    { $count ->
        [one] { $count } poznámka a odpovědi na ni budou smazány ze všech zařízení.
        [few] { $count } poznámky a odpovědi na ně budou smazány ze všech zařízení.
        [many] { $count } poznámky a odpovědi na ně bude smazáno ze všech zařízení.
       *[other] { $count } poznámek a odpovědi na ně bude smazáno ze všech zařízení.
    }
markup-clear-confirm = Vymazat
markup-clear-cancel = Zrušit

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Poznámky Markupu
markup-sidebar-share =
    .aria-label = Sdílet poznámky Markupu
    .title = Sdílet poznámky Markupu
markup-sidebar-save =
    .aria-label = Uložit poznámky Markupu jako soubor…
    .title = Uložit poznámky Markupu jako soubor…
# The button that leaves Markup mode.
markup-sidebar-done = Hotovo
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Nástroj
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Text
markup-sidebar-tool-text-name = Text
markup-sidebar-tool-element =
    .title = Prvek
markup-sidebar-tool-element-name = Prvek
markup-sidebar-tool-page =
    .title = Stránka
markup-sidebar-tool-page-name = Stránka
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Zobrazit Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Otevřít všechny poznámky Markupu
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Sdílené poznámky
markup-sidebar-keep = Ponechat
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Nástrojem Text přetáhněte přes text nebo nástrojem Prvek klikněte na část stránky.
# The headings over the kinds of notes.
markup-sidebar-todos = Úkoly
markup-sidebar-comments = Komentáře
markup-sidebar-highlights = Zvýraznění
markup-sidebar-done-todos = Hotové úkoly
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Zobrazit hotové úkoly na stránce
    .title = Zobrazit na stránce
# The button that deletes every note on the page.
markup-sidebar-clear = Vymazat poznámky Markupu
