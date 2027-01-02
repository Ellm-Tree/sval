# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Клацніть частину сторінки
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Вибрати
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Додати нотатку:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Яка частина сторінки

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Нотатка
# The name of the switch between the two kinds of note below.
markup-kind-label = Тип
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Завдання
markup-kind-comment = Коментар
markup-delete = Видалити
markup-close = Закрити
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Закрити (Esc)
# The name of the field the note is typed in.
markup-field-label = Нотатка
markup-placeholder-todo = Що треба зробити?
markup-placeholder-comment = Додайте коментар
markup-save = Зберегти
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Зберегти (Enter)
# The reply field's name and its placeholder.
markup-reply = Відповісти
markup-send-reply = Надіслати відповідь
markup-send-reply-tooltip = Надіслати відповідь (Enter)
markup-delete-reply = Видалити відповідь
# The button on a to-do, by the to-do's state.
markup-mark-done = Позначити виконаним
markup-reopen = Відкрити знову
# What a reply says when it only changed a to-do's state.
markup-marked-done = Позначено виконаним
markup-reopened = Відкрито знову
# Stands where a name would, beside a reply this person wrote.
markup-you = Ви

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Не знайдено на цій сторінці
markup-away-hidden = Зараз приховано на сторінці
markup-pinned-hidden = Прикріплено до: { $what }, зараз приховано
markup-pinned-quote-hidden = Прикріплено до “{ $quote }”, зараз приховано

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Частина сторінки
markup-note-on-page = Нотатка на сторінці
markup-by-you = Автор: ви
markup-by-name = Автор: { $name }
markup-by-someone-else = Автор: хтось інший
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Від: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } нотатка Markup
    [few] { $count } нотатки Markup
    [many] { $count } нотаток Markup
   *[other] { $count } нотаток Markup
}
markup-tab-open-all = Відкрити всі нотатки Markup
markup-tab-close-all = Закрити всі нотатки Markup
markup-tab-show = Показати нотатки Markup
markup-tab-hide = Приховати нотатки Markup
markup-tab-share = Поділитися нотатками Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Зберегти нотатки Markup як файл
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Нотатки Markup { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - нотатки Markup
markup-file-name-untitled = Нотатки Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Стерти нотатки Markup на цій сторінці?
markup-clear-body = { $count ->
    [one] { $count } нотатку разом із відповідями буде видалено з кожного пристрою.
    [few] { $count } нотатки разом із відповідями буде видалено з кожного пристрою.
    [many] { $count } нотаток разом із відповідями буде видалено з кожного пристрою.
   *[other] { $count } нотаток разом із відповідями буде видалено з кожного пристрою.
}
markup-clear-confirm = Стерти
markup-clear-cancel = Скасувати

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Нотатки Markup
markup-sidebar-share =
    .aria-label = Поділитися нотатками Markup
    .title = Поділитися нотатками Markup
markup-sidebar-save =
    .aria-label = Зберегти нотатки Markup як файл…
    .title = Зберегти нотатки Markup як файл…
# The button that leaves Markup mode.
markup-sidebar-done = Готово
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Інструмент
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Текст
markup-sidebar-tool-text-name = Текст
markup-sidebar-tool-element =
    .title = Елемент
markup-sidebar-tool-element-name = Елемент
markup-sidebar-tool-page =
    .title = Сторінка
markup-sidebar-tool-page-name = Сторінка
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Показувати Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Відкрити всі нотатки Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Спільні нотатки
markup-sidebar-keep = Залишити
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Виділіть текст інструментом “Текст” або клацніть частину сторінки інструментом “Елемент”.
# The headings over the kinds of notes.
markup-sidebar-todos = Завдання
markup-sidebar-comments = Коментарі
markup-sidebar-highlights = Виділення
markup-sidebar-done-todos = Виконані завдання
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Показувати виконані завдання на сторінці
    .title = Показувати на сторінці
# The button that deletes every note on the page.
markup-sidebar-clear = Стерти нотатки Markup
