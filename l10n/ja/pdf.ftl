# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF ツールバー
sval-pdf-sidebar =
    .title = ページのサイドバー
    .aria-label = ページのサイドバー
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = ページのサイドバー
    .aria-label = ページのサイドバー (アウトライン、添付ファイル、レイヤーのいずれかがあります)
sval-pdf-previous =
    .title = 前のページ
    .aria-label = 前のページ
sval-pdf-next =
    .title = 次のページ
    .aria-label = 次のページ
sval-pdf-page =
    .title = ページ番号
    .aria-label = ページ番号
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = / { $count }
sval-pdf-zoom-out =
    .title = 縮小
    .aria-label = 縮小
sval-pdf-zoom-in =
    .title = 拡大
    .aria-label = 拡大
sval-pdf-zoom =
    .title = ズーム
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = ズーム
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = { $count } ページ中 { $page } ページ目
sval-pdf-comment =
    .title = コメント
    .aria-label = コメント
sval-pdf-signature =
    .title = 署名を追加
    .aria-label = 署名を追加
sval-pdf-highlight =
    .title = 強調
    .aria-label = 強調
sval-pdf-text =
    .title = テキストを追加
    .aria-label = テキストを追加
sval-pdf-draw =
    .title = 手書き
    .aria-label = 手書き
sval-pdf-image =
    .title = 画像を追加
    .aria-label = 画像を追加
sval-pdf-print =
    .title = 印刷
    .aria-label = 印刷
sval-pdf-save =
    .title = 保存
    .aria-label = 保存
sval-pdf-more =
    .title = その他の PDF ツール
    .aria-label = その他の PDF ツール

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = 自動
sval-pdf-zoom-page-actual = 実際のサイズ
sval-pdf-zoom-page-fit = ページ全体
sval-pdf-zoom-page-width = ページの幅
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = 自動
sval-pdf-zoom-item-page-actual =
    .label = 実際のサイズ
sval-pdf-zoom-item-page-fit =
    .label = ページ全体
sval-pdf-zoom-item-page-width =
    .label = ページの幅
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = コメント
sval-pdf-item-signature =
    .label = 署名を追加
sval-pdf-item-highlight =
    .label = 強調
sval-pdf-item-text =
    .label = テキストを追加
sval-pdf-item-draw =
    .label = 手書き
sval-pdf-item-image =
    .label = 画像を追加
sval-pdf-item-print =
    .label = 印刷...
sval-pdf-item-save =
    .label = 保存...
sval-pdf-item-present =
    .label = 全画面でプレゼンテーション
sval-pdf-item-first =
    .label = 最初のページ
sval-pdf-item-last =
    .label = 最後のページ
sval-pdf-item-rotate-right =
    .label = 右回転
sval-pdf-item-rotate-left =
    .label = 左回転
sval-pdf-item-select-text =
    .label = テキストを選択
sval-pdf-item-hand =
    .label = ドラッグしてスクロール
sval-pdf-item-scroll-vertical =
    .label = 縦スクロール
sval-pdf-item-scroll-horizontal =
    .label = 横スクロール
sval-pdf-item-scroll-wrapped =
    .label = ページを格子状に表示
sval-pdf-item-scroll-page =
    .label = 1 ページずつ表示
sval-pdf-item-spread-none =
    .label = 単ページ
sval-pdf-item-spread-odd =
    .label = 2 ページ見開き
sval-pdf-item-spread-even =
    .label = 最初のページの後から 2 ページ見開き
sval-pdf-item-properties =
    .label = 文書のプロパティ

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = コメント
sval-pdf-popover-signature =
    .aria-label = 署名を追加
sval-pdf-popover-highlight =
    .aria-label = 強調
sval-pdf-popover-text =
    .aria-label = テキストを追加
sval-pdf-popover-draw =
    .aria-label = 手書き
sval-pdf-popover-image =
    .aria-label = 画像を追加
sval-pdf-option-highlight-color =
    .aria-label = 強調色
sval-pdf-color-yellow =
    .title = 黄色
    .aria-label = 黄色
sval-pdf-color-green =
    .title = 緑色
    .aria-label = 緑色
sval-pdf-color-blue =
    .title = 青色
    .aria-label = 青色
sval-pdf-color-pink =
    .title = ピンク色
    .aria-label = ピンク色
sval-pdf-color-red =
    .title = 赤色
    .aria-label = 赤色
sval-pdf-option-highlight-thickness = 太さ
sval-pdf-option-show-highlights = 強調を表示
sval-pdf-option-text-color = 色
sval-pdf-option-text-size = サイズ
sval-pdf-option-draw-color = 色
sval-pdf-option-draw-thickness = 太さ
sval-pdf-option-draw-opacity = 不透明度
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = 新しい署名...
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = 署名を削除
    .aria-label = 署名を削除: { $description }
sval-pdf-option-image-new = 画像を選択...
sval-pdf-option-no-comments = コメントはまだありません。テキストを強調してから、その強調にコメントを追加してください。
