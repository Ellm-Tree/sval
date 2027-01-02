# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = 페이지의 한 부분을 클릭하세요
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = 선택
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = 마크업:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = 페이지에서 선택할 범위

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = 메모
# The name of the switch between the two kinds of note below.
markup-kind-label = 종류
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = 할 일
markup-kind-comment = 댓글
markup-delete = 삭제
markup-close = 닫기
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = 닫기 (Esc)
# The name of the field the note is typed in.
markup-field-label = 메모
markup-placeholder-todo = 무엇을 해야 하나요?
markup-placeholder-comment = 댓글 추가
markup-save = 저장
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = 저장 (Enter)
# The reply field's name and its placeholder.
markup-reply = 답글
markup-send-reply = 답글 보내기
markup-send-reply-tooltip = 답글 보내기 (Enter)
markup-delete-reply = 답글 삭제
# The button on a to-do, by the to-do's state.
markup-mark-done = 완료로 표시
markup-reopen = 다시 열기
# What a reply says when it only changed a to-do's state.
markup-marked-done = 완료로 표시함
markup-reopened = 다시 열었음
# Stands where a name would, beside a reply this person wrote.
markup-you = 나

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = 이 페이지에서 찾을 수 없음
markup-away-hidden = 지금은 페이지에서 숨겨져 있음
markup-pinned-hidden = { $what }에 고정됨, 지금은 숨겨져 있음
markup-pinned-quote-hidden = “{ $quote }”에 고정됨, 지금은 숨겨져 있음

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = 페이지의 한 부분
markup-note-on-page = 페이지에 남긴 메모
markup-by-you = 내가 작성
markup-by-name = { $name } 작성
markup-by-someone-else = 다른 사람이 작성
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = { $name } 공유

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
   *[other] 마크업 메모 { $count }개
}
markup-tab-open-all = 모든 마크업 메모 열기
markup-tab-close-all = 모든 마크업 메모 닫기
markup-tab-show = 마크업 메모 표시
markup-tab-hide = 마크업 메모 숨기기
markup-tab-share = 마크업 메모 공유

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = 마크업 메모를 파일로 저장
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } 마크업 메모
# The name the file starts with.
markup-file-name = { $title } - 마크업 메모
markup-file-name-untitled = 마크업 메모

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = 이 페이지의 마크업 메모를 지우시겠습니까?
markup-clear-body = { $count ->
   *[other] 메모 { $count }개와 메모에 달린 답글이 모든 기기에서 삭제됩니다.
}
markup-clear-confirm = 지우기
markup-clear-cancel = 취소

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = 마크업 메모
markup-sidebar-share =
    .aria-label = 마크업 메모 공유
    .title = 마크업 메모 공유
markup-sidebar-save =
    .aria-label = 마크업 메모를 파일로 저장…
    .title = 마크업 메모를 파일로 저장…
# The button that leaves Markup mode.
markup-sidebar-done = 완료
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = 도구
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = 텍스트
markup-sidebar-tool-text-name = 텍스트
markup-sidebar-tool-element =
    .title = 요소
markup-sidebar-tool-element-name = 요소
markup-sidebar-tool-page =
    .title = 페이지
markup-sidebar-tool-page-name = 페이지
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = 마크업 표시
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = 모든 마크업 메모 열기
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = 공유받은 메모
markup-sidebar-keep = 유지
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = 텍스트 도구로 글자 위를 끌거나, 요소 도구로 페이지의 한 부분을 클릭하세요.
# The headings over the kinds of notes.
markup-sidebar-todos = 할 일
markup-sidebar-comments = 댓글
markup-sidebar-highlights = 강조 표시
markup-sidebar-done-todos = 완료한 할 일
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = 완료한 할 일을 페이지에 표시
    .title = 페이지에 표시
# The button that deletes every note on the page.
markup-sidebar-clear = 마크업 메모 지우기
