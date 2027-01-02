# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Щёлкните часть страницы
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Выбрать
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Заметка к:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Какая часть страницы

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Заметка
# The name of the switch between the two kinds of note below.
markup-kind-label = Вид
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Задача
markup-kind-comment = Комментарий
markup-delete = Удалить
markup-close = Закрыть
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Закрыть (Esc)
# The name of the field the note is typed in.
markup-field-label = Заметка
markup-placeholder-todo = Что нужно сделать?
markup-placeholder-comment = Добавьте комментарий
markup-save = Сохранить
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Сохранить (Enter)
# The reply field's name and its placeholder.
markup-reply = Ответить
markup-send-reply = Отправить ответ
markup-send-reply-tooltip = Отправить ответ (Enter)
markup-delete-reply = Удалить ответ
# The button on a to-do, by the to-do's state.
markup-mark-done = Отметить как выполненную
markup-reopen = Открыть снова
# What a reply says when it only changed a to-do's state.
markup-marked-done = Отмечена как выполненная
markup-reopened = Открыта снова
# Stands where a name would, beside a reply this person wrote.
markup-you = Вы

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Не найдено на этой странице
markup-away-hidden = Сейчас скрыто на странице
markup-pinned-hidden = Прикреплена к: { $what }, сейчас скрыто
markup-pinned-quote-hidden = Прикреплена к «{ $quote }», сейчас скрыто

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = «{ $quote }»
markup-part-of-page = Часть страницы
markup-note-on-page = Заметка к странице
markup-by-you = Автор: вы
markup-by-name = Автор: { $name }
markup-by-someone-else = Автор: кто-то другой
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Поделился: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } заметка Markup
    [few] { $count } заметки Markup
    [many] { $count } заметок Markup
   *[other] { $count } заметок Markup
}
markup-tab-open-all = Открыть все заметки Markup
markup-tab-close-all = Закрыть все заметки Markup
markup-tab-show = Показать заметки Markup
markup-tab-hide = Скрыть заметки Markup
markup-tab-share = Поделиться заметками Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Сохранение заметок Markup в файл
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Заметки Markup { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Заметки Markup
markup-file-name-untitled = Заметки Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Удалить заметки Markup на этой странице?
markup-clear-body = { $count ->
    [one] { $count } заметка и ответы на неё будут удалены со всех устройств.
    [few] { $count } заметки и ответы на них будут удалены со всех устройств.
    [many] { $count } заметок и ответы на них будут удалены со всех устройств.
   *[other] { $count } заметок и ответы на них будут удалены со всех устройств.
}
markup-clear-confirm = Удалить
markup-clear-cancel = Отмена

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Заметки Markup
markup-sidebar-share =
    .aria-label = Поделиться заметками Markup
    .title = Поделиться заметками Markup
markup-sidebar-save =
    .aria-label = Сохранить заметки Markup в файл…
    .title = Сохранить заметки Markup в файл…
# The button that leaves Markup mode.
markup-sidebar-done = Готово
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Инструмент
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Текст
markup-sidebar-tool-text-name = Текст
markup-sidebar-tool-element =
    .title = Элемент
markup-sidebar-tool-element-name = Элемент
markup-sidebar-tool-page =
    .title = Страница
markup-sidebar-tool-page-name = Страница
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Показывать Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Открыть все заметки Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Заметки, которыми с вами поделились
markup-sidebar-keep = Оставить
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Выделите текст инструментом «Текст» или щёлкните часть страницы инструментом «Элемент».
# The headings over the kinds of notes.
markup-sidebar-todos = Задачи
markup-sidebar-comments = Комментарии
markup-sidebar-highlights = Выделения
markup-sidebar-done-todos = Выполненные задачи
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Показывать выполненные задачи на странице
    .title = Показывать на странице
# The button that deletes every note on the page.
markup-sidebar-clear = Удалить заметки Markup
