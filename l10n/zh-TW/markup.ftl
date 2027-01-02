# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = 點擊頁面的某個部分
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = 選擇
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = 標註
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = 頁面範圍大小

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = 筆記
# The name of the switch between the two kinds of note below.
markup-kind-label = 類型
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = 待辦事項
markup-kind-comment = 註解
markup-delete = 刪除
markup-close = 關閉
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = 關閉（Esc）
# The name of the field the note is typed in.
markup-field-label = 筆記
markup-placeholder-todo = 有什麼要做的？
markup-placeholder-comment = 新增註解
markup-save = 儲存
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = 儲存（Enter）
# The reply field's name and its placeholder.
markup-reply = 回覆
markup-send-reply = 傳送回覆
markup-send-reply-tooltip = 傳送回覆（Enter）
markup-delete-reply = 刪除回覆
# The button on a to-do, by the to-do's state.
markup-mark-done = 標為完成
markup-reopen = 重新開啟
# What a reply says when it only changed a to-do's state.
markup-marked-done = 已標為完成
markup-reopened = 已重新開啟
# Stands where a name would, beside a reply this person wrote.
markup-you = 您

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = 在此頁面上找不到
markup-away-hidden = 目前在頁面上被隱藏
markup-pinned-hidden = 釘在 { $what } 上，目前被隱藏
markup-pinned-quote-hidden = 釘在「{ $quote }」上，目前被隱藏

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = 「{ $quote }」
markup-part-of-page = 頁面的一部分
markup-note-on-page = 頁面上的筆記
markup-by-you = 由您撰寫
markup-by-name = 由 { $name } 撰寫
markup-by-someone-else = 由其他人撰寫
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = 由 { $name } 分享

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count } 則 Markup 筆記
markup-tab-open-all = 開啟所有 Markup 筆記
markup-tab-close-all = 關閉所有 Markup 筆記
markup-tab-show = 顯示 Markup 筆記
markup-tab-hide = 隱藏 Markup 筆記
markup-tab-share = 分享 Markup 筆記

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = 將 Markup 筆記儲存成檔案
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } Markup 筆記
# The name the file starts with.
markup-file-name = { $title } - Markup 筆記
markup-file-name-untitled = Markup 筆記

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = 要清除此頁面上的 Markup 筆記嗎？
markup-clear-body = 將從每台裝置刪除 { $count } 則筆記及其回覆。
markup-clear-confirm = 清除
markup-clear-cancel = 取消

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup 筆記
markup-sidebar-share =
    .aria-label = 分享 Markup 筆記
    .title = 分享 Markup 筆記
markup-sidebar-save =
    .aria-label = 將 Markup 筆記儲存成檔案…
    .title = 將 Markup 筆記儲存成檔案…
# The button that leaves Markup mode.
markup-sidebar-done = 完成
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = 工具
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = 文字
markup-sidebar-tool-text-name = 文字
markup-sidebar-tool-element =
    .title = 元素
markup-sidebar-tool-element-name = 元素
markup-sidebar-tool-page =
    .title = 頁面
markup-sidebar-tool-page-name = 頁面
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = 顯示 Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = 開啟所有 Markup 筆記
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = 分享來的筆記
markup-sidebar-keep = 保留
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = 用「文字」工具拖曳選取文字，或用「元素」工具點擊頁面的某個部分。
# The headings over the kinds of notes.
markup-sidebar-todos = 待辦事項
markup-sidebar-comments = 註解
markup-sidebar-highlights = 強調
markup-sidebar-done-todos = 已完成的待辦事項
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = 在頁面上顯示已完成的待辦事項
    .title = 在頁面上顯示
# The button that deletes every note on the page.
markup-sidebar-clear = 清除 Markup 筆記
