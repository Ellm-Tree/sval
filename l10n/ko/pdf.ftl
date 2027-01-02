# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF 도구 모음
sval-pdf-sidebar =
    .title = 페이지 사이드바
    .aria-label = 페이지 사이드바
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = 페이지 사이드바
    .aria-label = 페이지 사이드바, 개요나 첨부 파일 또는 레이어 있음
sval-pdf-previous =
    .title = 이전 페이지
    .aria-label = 이전 페이지
sval-pdf-next =
    .title = 다음 페이지
    .aria-label = 다음 페이지
sval-pdf-page =
    .title = 페이지 번호
    .aria-label = 페이지 번호
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = / { $count }
sval-pdf-zoom-out =
    .title = 축소
    .aria-label = 축소
sval-pdf-zoom-in =
    .title = 확대
    .aria-label = 확대
sval-pdf-zoom =
    .title = 확대/축소
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = 확대/축소
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = { $count }페이지 중 { $page }페이지
sval-pdf-comment =
    .title = 주석
    .aria-label = 주석
sval-pdf-signature =
    .title = 서명 추가
    .aria-label = 서명 추가
sval-pdf-highlight =
    .title = 강조 표시
    .aria-label = 강조 표시
sval-pdf-text =
    .title = 텍스트 추가
    .aria-label = 텍스트 추가
sval-pdf-draw =
    .title = 그리기
    .aria-label = 그리기
sval-pdf-image =
    .title = 이미지 추가
    .aria-label = 이미지 추가
sval-pdf-print =
    .title = 인쇄
    .aria-label = 인쇄
sval-pdf-save =
    .title = 저장
    .aria-label = 저장
sval-pdf-more =
    .title = PDF 도구 더 보기
    .aria-label = PDF 도구 더 보기

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = 자동
sval-pdf-zoom-page-actual = 실제 크기
sval-pdf-zoom-page-fit = 페이지 전체
sval-pdf-zoom-page-width = 페이지 너비
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = 자동
sval-pdf-zoom-item-page-actual =
    .label = 실제 크기
sval-pdf-zoom-item-page-fit =
    .label = 페이지 전체
sval-pdf-zoom-item-page-width =
    .label = 페이지 너비
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = 주석
sval-pdf-item-signature =
    .label = 서명 추가
sval-pdf-item-highlight =
    .label = 강조 표시
sval-pdf-item-text =
    .label = 텍스트 추가
sval-pdf-item-draw =
    .label = 그리기
sval-pdf-item-image =
    .label = 이미지 추가
sval-pdf-item-print =
    .label = 인쇄…
sval-pdf-item-save =
    .label = 저장…
sval-pdf-item-present =
    .label = 전체 화면으로 발표
sval-pdf-item-first =
    .label = 첫 페이지
sval-pdf-item-last =
    .label = 마지막 페이지
sval-pdf-item-rotate-right =
    .label = 오른쪽으로 회전
sval-pdf-item-rotate-left =
    .label = 왼쪽으로 회전
sval-pdf-item-select-text =
    .label = 텍스트 선택
sval-pdf-item-hand =
    .label = 끌어서 스크롤
sval-pdf-item-scroll-vertical =
    .label = 페이지를 세로로 스크롤
sval-pdf-item-scroll-horizontal =
    .label = 페이지를 가로로 스크롤
sval-pdf-item-scroll-wrapped =
    .label = 페이지를 격자로 표시
sval-pdf-item-scroll-page =
    .label = 한 번에 한 페이지씩 표시
sval-pdf-item-spread-none =
    .label = 한 페이지씩
sval-pdf-item-spread-odd =
    .label = 두 페이지 나란히
sval-pdf-item-spread-even =
    .label = 첫 페이지 다음부터 두 페이지 나란히
sval-pdf-item-properties =
    .label = 문서 속성

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = 주석
sval-pdf-popover-signature =
    .aria-label = 서명 추가
sval-pdf-popover-highlight =
    .aria-label = 강조 표시
sval-pdf-popover-text =
    .aria-label = 텍스트 추가
sval-pdf-popover-draw =
    .aria-label = 그리기
sval-pdf-popover-image =
    .aria-label = 이미지 추가
sval-pdf-option-highlight-color =
    .aria-label = 강조 표시 색
sval-pdf-color-yellow =
    .title = 노란색
    .aria-label = 노란색
sval-pdf-color-green =
    .title = 초록색
    .aria-label = 초록색
sval-pdf-color-blue =
    .title = 파란색
    .aria-label = 파란색
sval-pdf-color-pink =
    .title = 분홍색
    .aria-label = 분홍색
sval-pdf-color-red =
    .title = 빨간색
    .aria-label = 빨간색
sval-pdf-option-highlight-thickness = 두께
sval-pdf-option-show-highlights = 강조 표시 보기
sval-pdf-option-text-color = 색
sval-pdf-option-text-size = 크기
sval-pdf-option-draw-color = 색
sval-pdf-option-draw-thickness = 두께
sval-pdf-option-draw-opacity = 불투명도
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = 새 서명…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = 서명 삭제
    .aria-label = 서명 삭제: { $description }
sval-pdf-option-image-new = 이미지 선택…
sval-pdf-option-no-comments = 아직 주석이 없습니다. 텍스트를 강조 표시한 다음 강조 표시에 주석을 추가하세요.
