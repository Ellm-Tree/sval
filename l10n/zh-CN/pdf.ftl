# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF 工具栏
sval-pdf-sidebar =
    .title = 页面侧栏
    .aria-label = 页面侧栏
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = 页面侧栏
    .aria-label = 页面侧栏，含大纲、附件或图层
sval-pdf-previous =
    .title = 上一页
    .aria-label = 上一页
sval-pdf-next =
    .title = 下一页
    .aria-label = 下一页
sval-pdf-page =
    .title = 页码
    .aria-label = 页码
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = / { $count }
sval-pdf-zoom-out =
    .title = 缩小
    .aria-label = 缩小
sval-pdf-zoom-in =
    .title = 放大
    .aria-label = 放大
sval-pdf-zoom =
    .title = 缩放
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = 缩放
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = 第 { $page } 页，共 { $count } 页
sval-pdf-comment =
    .title = 批注
    .aria-label = 批注
sval-pdf-signature =
    .title = 添加签名
    .aria-label = 添加签名
sval-pdf-highlight =
    .title = 高亮
    .aria-label = 高亮
sval-pdf-text =
    .title = 添加文本
    .aria-label = 添加文本
sval-pdf-draw =
    .title = 绘图
    .aria-label = 绘图
sval-pdf-image =
    .title = 添加图像
    .aria-label = 添加图像
sval-pdf-print =
    .title = 打印
    .aria-label = 打印
sval-pdf-save =
    .title = 保存
    .aria-label = 保存
sval-pdf-more =
    .title = 更多 PDF 工具
    .aria-label = 更多 PDF 工具

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = 自动
sval-pdf-zoom-page-actual = 实际大小
sval-pdf-zoom-page-fit = 适合页面
sval-pdf-zoom-page-width = 适合页宽
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = 自动
sval-pdf-zoom-item-page-actual =
    .label = 实际大小
sval-pdf-zoom-item-page-fit =
    .label = 适合页面
sval-pdf-zoom-item-page-width =
    .label = 适合页宽
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = 批注
sval-pdf-item-signature =
    .label = 添加签名
sval-pdf-item-highlight =
    .label = 高亮
sval-pdf-item-text =
    .label = 添加文本
sval-pdf-item-draw =
    .label = 绘图
sval-pdf-item-image =
    .label = 添加图像
sval-pdf-item-print =
    .label = 打印…
sval-pdf-item-save =
    .label = 保存…
sval-pdf-item-present =
    .label = 全屏演示
sval-pdf-item-first =
    .label = 第一页
sval-pdf-item-last =
    .label = 最后一页
sval-pdf-item-rotate-right =
    .label = 顺时针旋转
sval-pdf-item-rotate-left =
    .label = 逆时针旋转
sval-pdf-item-select-text =
    .label = 选择文本
sval-pdf-item-hand =
    .label = 拖动滚动
sval-pdf-item-scroll-vertical =
    .label = 纵向滚动页面
sval-pdf-item-scroll-horizontal =
    .label = 横向滚动页面
sval-pdf-item-scroll-wrapped =
    .label = 以网格显示页面
sval-pdf-item-scroll-page =
    .label = 每次显示一页
sval-pdf-item-spread-none =
    .label = 单页
sval-pdf-item-spread-odd =
    .label = 双页并排
sval-pdf-item-spread-even =
    .label = 首页之后双页并排
sval-pdf-item-properties =
    .label = 文档属性

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = 批注
sval-pdf-popover-signature =
    .aria-label = 添加签名
sval-pdf-popover-highlight =
    .aria-label = 高亮
sval-pdf-popover-text =
    .aria-label = 添加文本
sval-pdf-popover-draw =
    .aria-label = 绘图
sval-pdf-popover-image =
    .aria-label = 添加图像
sval-pdf-option-highlight-color =
    .aria-label = 高亮颜色
sval-pdf-color-yellow =
    .title = 黄色
    .aria-label = 黄色
sval-pdf-color-green =
    .title = 绿色
    .aria-label = 绿色
sval-pdf-color-blue =
    .title = 蓝色
    .aria-label = 蓝色
sval-pdf-color-pink =
    .title = 粉色
    .aria-label = 粉色
sval-pdf-color-red =
    .title = 红色
    .aria-label = 红色
sval-pdf-option-highlight-thickness = 粗细
sval-pdf-option-show-highlights = 显示高亮
sval-pdf-option-text-color = 颜色
sval-pdf-option-text-size = 字号
sval-pdf-option-draw-color = 颜色
sval-pdf-option-draw-thickness = 粗细
sval-pdf-option-draw-opacity = 不透明度
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = 新建签名…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = 删除签名
    .aria-label = 删除签名：{ $description }
sval-pdf-option-image-new = 选择图像…
sval-pdf-option-no-comments = 尚无批注。请先高亮一段文本，再为高亮添加批注。
