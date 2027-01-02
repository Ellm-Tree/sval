# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF 工具列
sval-pdf-sidebar =
    .title = 頁面側邊欄
    .aria-label = 頁面側邊欄
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = 頁面側邊欄
    .aria-label = 頁面側邊欄，含有大綱、附件或圖層
sval-pdf-previous =
    .title = 上一頁
    .aria-label = 上一頁
sval-pdf-next =
    .title = 下一頁
    .aria-label = 下一頁
sval-pdf-page =
    .title = 頁碼
    .aria-label = 頁碼
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = / 共 { $count } 頁
sval-pdf-zoom-out =
    .title = 縮小
    .aria-label = 縮小
sval-pdf-zoom-in =
    .title = 放大
    .aria-label = 放大
sval-pdf-zoom =
    .title = 縮放
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = 縮放
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = 第 { $page } 頁，共 { $count } 頁
sval-pdf-comment =
    .title = 註解
    .aria-label = 註解
sval-pdf-signature =
    .title = 加入簽章
    .aria-label = 加入簽章
sval-pdf-highlight =
    .title = 強調
    .aria-label = 強調
sval-pdf-text =
    .title = 新增文字
    .aria-label = 新增文字
sval-pdf-draw =
    .title = 繪圖
    .aria-label = 繪圖
sval-pdf-image =
    .title = 新增圖片
    .aria-label = 新增圖片
sval-pdf-print =
    .title = 列印
    .aria-label = 列印
sval-pdf-save =
    .title = 儲存
    .aria-label = 儲存
sval-pdf-more =
    .title = 更多 PDF 工具
    .aria-label = 更多 PDF 工具

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = 自動
sval-pdf-zoom-page-actual = 實際大小
sval-pdf-zoom-page-fit = 整頁
sval-pdf-zoom-page-width = 頁面寬度
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = 自動
sval-pdf-zoom-item-page-actual =
    .label = 實際大小
sval-pdf-zoom-item-page-fit =
    .label = 整頁
sval-pdf-zoom-item-page-width =
    .label = 頁面寬度
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = 註解
sval-pdf-item-signature =
    .label = 加入簽章
sval-pdf-item-highlight =
    .label = 強調
sval-pdf-item-text =
    .label = 新增文字
sval-pdf-item-draw =
    .label = 繪圖
sval-pdf-item-image =
    .label = 新增圖片
sval-pdf-item-print =
    .label = 列印…
sval-pdf-item-save =
    .label = 儲存…
sval-pdf-item-present =
    .label = 以全螢幕簡報
sval-pdf-item-first =
    .label = 第一頁
sval-pdf-item-last =
    .label = 最後一頁
sval-pdf-item-rotate-right =
    .label = 向右旋轉
sval-pdf-item-rotate-left =
    .label = 向左旋轉
sval-pdf-item-select-text =
    .label = 選取文字
sval-pdf-item-hand =
    .label = 拖曳捲動
sval-pdf-item-scroll-vertical =
    .label = 上下捲動頁面
sval-pdf-item-scroll-horizontal =
    .label = 左右捲動頁面
sval-pdf-item-scroll-wrapped =
    .label = 以格狀顯示頁面
sval-pdf-item-scroll-page =
    .label = 一次顯示一頁
sval-pdf-item-spread-none =
    .label = 單頁
sval-pdf-item-spread-odd =
    .label = 兩頁並排
sval-pdf-item-spread-even =
    .label = 第一頁之後兩頁並排
sval-pdf-item-properties =
    .label = 文件內容

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = 註解
sval-pdf-popover-signature =
    .aria-label = 加入簽章
sval-pdf-popover-highlight =
    .aria-label = 強調
sval-pdf-popover-text =
    .aria-label = 新增文字
sval-pdf-popover-draw =
    .aria-label = 繪圖
sval-pdf-popover-image =
    .aria-label = 新增圖片
sval-pdf-option-highlight-color =
    .aria-label = 強調色彩
sval-pdf-color-yellow =
    .title = 黃色
    .aria-label = 黃色
sval-pdf-color-green =
    .title = 綠色
    .aria-label = 綠色
sval-pdf-color-blue =
    .title = 藍色
    .aria-label = 藍色
sval-pdf-color-pink =
    .title = 粉紅色
    .aria-label = 粉紅色
sval-pdf-color-red =
    .title = 紅色
    .aria-label = 紅色
sval-pdf-option-highlight-thickness = 線條粗細
sval-pdf-option-show-highlights = 顯示強調
sval-pdf-option-text-color = 色彩
sval-pdf-option-text-size = 大小
sval-pdf-option-draw-color = 色彩
sval-pdf-option-draw-thickness = 線條粗細
sval-pdf-option-draw-opacity = 透明度
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = 新增簽章…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = 刪除簽章
    .aria-label = 刪除簽章：{ $description }
sval-pdf-option-image-new = 選擇圖片…
sval-pdf-option-no-comments = 還沒有註解。請先強調一段文字，再為強調的文字新增註解。
