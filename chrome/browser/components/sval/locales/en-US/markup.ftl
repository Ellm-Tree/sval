# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Click part of the page
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Choose
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Mark up
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = How much of the page

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Note
# The name of the switch between the two kinds of note below.
markup-kind-label = Kind
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = To-do
markup-kind-comment = Comment
markup-delete = Delete
markup-close = Close
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Close (Esc)
# The name of the field the note is typed in.
markup-field-label = Note
markup-placeholder-todo = What needs doing?
markup-placeholder-comment = Add a comment
markup-save = Save
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Save (Enter)
# The reply field's name and its placeholder.
markup-reply = Reply
markup-send-reply = Send reply
markup-send-reply-tooltip = Send reply (Enter)
markup-delete-reply = Delete reply
# The button on a to-do, by the to-do's state.
markup-mark-done = Mark done
markup-reopen = Reopen
# What a reply says when it only changed a to-do's state.
markup-marked-done = Marked done
markup-reopened = Reopened
# Stands where a name would, beside a reply this person wrote.
markup-you = You

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Not found on this page
markup-away-hidden = Hidden on the page now
markup-pinned-hidden = Pinned to { $what }, hidden now
markup-pinned-quote-hidden = Pinned to “{ $quote }”, hidden now

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Part of the page
markup-note-on-page = Note on the page
markup-by-you = By you
markup-by-name = By { $name }
markup-by-someone-else = By someone else
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Shared by { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } Markup Note
   *[other] { $count } Markup Notes
}
markup-tab-open-all = Open All Markup Notes
markup-tab-close-all = Close All Markup Notes
markup-tab-show = Show Markup Notes
markup-tab-hide = Hide Markup Notes
markup-tab-share = Share Markup Notes

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Save Markup Notes as a File
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } Markup Notes
# The name the file starts with.
markup-file-name = { $title } - Markup Notes
markup-file-name-untitled = Markup Notes

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Clear Markup Notes on this page?
markup-clear-body = { $count ->
    [one] { $count } note and the note's replies will be deleted from every device.
   *[other] { $count } notes and their replies will be deleted from every device.
}
markup-clear-confirm = Clear
markup-clear-cancel = Cancel

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup Notes
markup-sidebar-share =
    .aria-label = Share Markup Notes
    .title = Share Markup Notes
markup-sidebar-save =
    .aria-label = Save Markup Notes as a File…
    .title = Save Markup Notes as a File…
# The button that leaves Markup mode.
markup-sidebar-done = Done
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Tool
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Text
markup-sidebar-tool-text-name = Text
markup-sidebar-tool-element =
    .title = Element
markup-sidebar-tool-element-name = Element
markup-sidebar-tool-page =
    .title = Page
markup-sidebar-tool-page-name = Page
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Show Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Open All Markup Notes
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Shared notes
markup-sidebar-keep = Keep
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Drag across text with Text, or click part of the page with Element.
# The headings over the kinds of notes.
markup-sidebar-todos = To-dos
markup-sidebar-comments = Comments
markup-sidebar-highlights = Highlights
markup-sidebar-done-todos = Completed To-dos
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Show completed to-dos on the page
    .title = Show on the page
# The button that deletes every note on the page.
markup-sidebar-clear = Clear Markup Notes
