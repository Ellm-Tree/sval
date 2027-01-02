# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = ページの一部をクリックしてください
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = 選択
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = ページの範囲

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = メモ
# The name of the switch between the two kinds of note below.
markup-kind-label = 種類
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = ToDo
markup-kind-comment = コメント
markup-delete = 削除
markup-close = 閉じる
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = 閉じる (Esc)
# The name of the field the note is typed in.
markup-field-label = メモ
markup-placeholder-todo = やることを入力
markup-placeholder-comment = コメントを追加
markup-save = 保存
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = 保存 (Enter)
# The reply field's name and its placeholder.
markup-reply = 返信
markup-send-reply = 返信を送信
markup-send-reply-tooltip = 返信を送信 (Enter)
markup-delete-reply = 返信を削除
# The button on a to-do, by the to-do's state.
markup-mark-done = 完了にする
markup-reopen = 未完了に戻す
# What a reply says when it only changed a to-do's state.
markup-marked-done = 完了にしました
markup-reopened = 未完了に戻しました
# Stands where a name would, beside a reply this person wrote.
markup-you = あなた

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = このページに見つかりません
markup-away-hidden = 現在ページ上で隠れています
markup-pinned-hidden = { $what } に固定 (現在隠れています)
markup-pinned-quote-hidden = “{ $quote }” に固定 (現在隠れています)

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = ページの一部
markup-note-on-page = ページのメモ
markup-by-you = 作成者: あなた
markup-by-name = 作成者: { $name }
markup-by-someone-else = 作成者: 他の人
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = 共有元: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
   *[other] { $count } 件の Markup メモ
}
markup-tab-open-all = すべての Markup メモを開く
markup-tab-close-all = すべての Markup メモを閉じる
markup-tab-show = Markup メモを表示
markup-tab-hide = Markup メモを隠す
markup-tab-share = Markup メモを共有

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Markup メモをファイルに保存
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } Markup メモ
# The name the file starts with.
markup-file-name = { $title } - Markup メモ
markup-file-name-untitled = Markup メモ

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = このページの Markup メモを消去しますか？
markup-clear-body = { $count ->
   *[other] { $count } 件のメモとその返信が、すべての端末から削除されます。
}
markup-clear-confirm = 消去
markup-clear-cancel = キャンセル

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup メモ
markup-sidebar-share =
    .aria-label = Markup メモを共有
    .title = Markup メモを共有
markup-sidebar-save =
    .aria-label = Markup メモをファイルに保存...
    .title = Markup メモをファイルに保存...
# The button that leaves Markup mode.
markup-sidebar-done = 完了
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = ツール
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = テキスト
markup-sidebar-tool-text-name = テキスト
markup-sidebar-tool-element =
    .title = 要素
markup-sidebar-tool-element-name = 要素
markup-sidebar-tool-page =
    .title = ページ
markup-sidebar-tool-page-name = ページ
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Markup を表示する
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = すべての Markup メモを開く
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = 共有されたメモ
markup-sidebar-keep = 保持
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = [テキスト] で文字をドラッグするか、[要素] でページの一部をクリックしてください。
# The headings over the kinds of notes.
markup-sidebar-todos = ToDo
markup-sidebar-comments = コメント
markup-sidebar-highlights = ハイライト
markup-sidebar-done-todos = 完了した ToDo
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = 完了した ToDo をページに表示する
    .title = ページに表示する
# The button that deletes every note on the page.
markup-sidebar-clear = Markup メモを消去
