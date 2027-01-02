# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Kliknij część strony
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Wybierz
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Oznacz:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Jak dużą część strony

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Notatka
# The name of the switch between the two kinds of note below.
markup-kind-label = Rodzaj
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Zadanie
markup-kind-comment = Komentarz
markup-delete = Usuń
markup-close = Zamknij
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Zamknij (Esc)
# The name of the field the note is typed in.
markup-field-label = Notatka
markup-placeholder-todo = Co trzeba zrobić?
markup-placeholder-comment = Dodaj komentarz
markup-save = Zachowaj
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Zachowaj (Enter)
# The reply field's name and its placeholder.
markup-reply = Odpowiedz
markup-send-reply = Wyślij odpowiedź
markup-send-reply-tooltip = Wyślij odpowiedź (Enter)
markup-delete-reply = Usuń odpowiedź
# The button on a to-do, by the to-do's state.
markup-mark-done = Oznacz jako wykonane
markup-reopen = Otwórz ponownie
# What a reply says when it only changed a to-do's state.
markup-marked-done = Oznaczono jako wykonane
markup-reopened = Otwarto ponownie
# Stands where a name would, beside a reply this person wrote.
markup-you = Ty

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Nie znaleziono na tej stronie
markup-away-hidden = Teraz ukryte na stronie
markup-pinned-hidden = Przypięto do: { $what }, teraz ukryte
markup-pinned-quote-hidden = Przypięto do „{ $quote }”, teraz ukryte

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = „{ $quote }”
markup-part-of-page = Część strony
markup-note-on-page = Notatka na stronie
markup-by-you = Od Ciebie
markup-by-name = Od: { $name }
markup-by-someone-else = Od kogoś innego
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Udostępnia: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } notatka Markup
    [few] { $count } notatki Markup
   *[many] { $count } notatek Markup
}
markup-tab-open-all = Otwórz wszystkie notatki Markup
markup-tab-close-all = Zamknij wszystkie notatki Markup
markup-tab-show = Pokaż notatki Markup
markup-tab-hide = Ukryj notatki Markup
markup-tab-share = Udostępnij notatki Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Zapisz notatki Markup jako plik
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Notatki Markup { -brand-short-name(case: "gen") }
# The name the file starts with.
markup-file-name = { $title } - notatki Markup
markup-file-name-untitled = Notatki Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Wyczyścić notatki Markup na tej stronie?
markup-clear-body = { $count ->
    [one] { $count } notatka wraz z odpowiedziami zostanie usunięta z każdego urządzenia.
    [few] { $count } notatki wraz z odpowiedziami zostaną usunięte z każdego urządzenia.
   *[many] { $count } notatek wraz z odpowiedziami zostanie usuniętych z każdego urządzenia.
}
markup-clear-confirm = Wyczyść
markup-clear-cancel = Anuluj

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Notatki Markup
markup-sidebar-share =
    .aria-label = Udostępnij notatki Markup
    .title = Udostępnij notatki Markup
markup-sidebar-save =
    .aria-label = Zapisz notatki Markup jako plik…
    .title = Zapisz notatki Markup jako plik…
# The button that leaves Markup mode.
markup-sidebar-done = Gotowe
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Narzędzie
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Tekst
markup-sidebar-tool-text-name = Tekst
markup-sidebar-tool-element =
    .title = Element
markup-sidebar-tool-element-name = Element
markup-sidebar-tool-page =
    .title = Strona
markup-sidebar-tool-page-name = Strona
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Pokazuj Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Otwórz wszystkie notatki Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Udostępnione notatki
markup-sidebar-keep = Zachowaj
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Przeciągnij po tekście narzędziem Tekst albo kliknij część strony narzędziem Element.
# The headings over the kinds of notes.
markup-sidebar-todos = Zadania
markup-sidebar-comments = Komentarze
markup-sidebar-highlights = Wyróżnienia
markup-sidebar-done-todos = Wykonane zadania
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Pokazuj wykonane zadania na stronie
    .title = Pokazuj na stronie
# The button that deletes every note on the page.
markup-sidebar-clear = Wyczyść notatki Markup
