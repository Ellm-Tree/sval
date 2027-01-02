# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = 点击页面上的某个部分
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = 选择
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = 标注
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = 选取页面范围

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = 笔记
# The name of the switch between the two kinds of note below.
markup-kind-label = 类型
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = 待办
markup-kind-comment = 批注
markup-delete = 删除
markup-close = 关闭
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = 关闭 (Esc)
# The name of the field the note is typed in.
markup-field-label = 笔记
markup-placeholder-todo = 需要做什么？
markup-placeholder-comment = 添加批注
markup-save = 保存
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = 保存 (Enter)
# The reply field's name and its placeholder.
markup-reply = 回复
markup-send-reply = 发送回复
markup-send-reply-tooltip = 发送回复 (Enter)
markup-delete-reply = 删除回复
# The button on a to-do, by the to-do's state.
markup-mark-done = 标为已完成
markup-reopen = 重新打开
# What a reply says when it only changed a to-do's state.
markup-marked-done = 已标为完成
markup-reopened = 已重新打开
# Stands where a name would, beside a reply this person wrote.
markup-you = 您

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = 在此页面上找不到
markup-away-hidden = 目前在页面上处于隐藏状态
markup-pinned-hidden = 附在{ $what }上，目前已隐藏
markup-pinned-quote-hidden = 附在“{ $quote }”上，目前已隐藏

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = 页面的一部分
markup-note-on-page = 页面笔记
markup-by-you = 由您添加
markup-by-name = 由 { $name } 添加
markup-by-someone-else = 由其他人添加
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = 由 { $name } 分享

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
   *[other] { $count } 条 Markup 笔记
}
markup-tab-open-all = 打开所有 Markup 笔记
markup-tab-close-all = 关闭所有 Markup 笔记
markup-tab-show = 显示 Markup 笔记
markup-tab-hide = 隐藏 Markup 笔记
markup-tab-share = 分享 Markup 笔记

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = 将 Markup 笔记保存为文件
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } Markup 笔记
# The name the file starts with.
markup-file-name = { $title } - Markup 笔记
markup-file-name-untitled = Markup 笔记

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = 清除此页面上的 Markup 笔记？
markup-clear-body = { $count ->
   *[other] 将从所有设备上删除 { $count } 条笔记及其回复。
}
markup-clear-confirm = 清除
markup-clear-cancel = 取消

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup 笔记
markup-sidebar-share =
    .aria-label = 分享 Markup 笔记
    .title = 分享 Markup 笔记
markup-sidebar-save =
    .aria-label = 将 Markup 笔记保存为文件…
    .title = 将 Markup 笔记保存为文件…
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
    .title = 页面
markup-sidebar-tool-page-name = 页面
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = 显示 Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = 打开所有 Markup 笔记
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = 分享来的笔记
markup-sidebar-keep = 保留
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = 用“文字”工具拖选文字，或用“元素”工具点击页面上的某个部分。
# The headings over the kinds of notes.
markup-sidebar-todos = 待办
markup-sidebar-comments = 批注
markup-sidebar-highlights = 高亮
markup-sidebar-done-todos = 已完成的待办
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = 在页面上显示已完成的待办
    .title = 在页面上显示
# The button that deletes every note on the page.
markup-sidebar-clear = 清除 Markup 笔记
