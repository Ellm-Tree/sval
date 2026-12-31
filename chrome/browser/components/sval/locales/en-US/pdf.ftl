# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF toolbar
sval-pdf-sidebar =
    .title = Page sidebar
    .aria-label = Page sidebar
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Page sidebar
    .aria-label = Page sidebar, with an outline, attachments, or layers
sval-pdf-previous =
    .title = Previous page
    .aria-label = Previous page
sval-pdf-next =
    .title = Next page
    .aria-label = Next page
sval-pdf-page =
    .title = Page number
    .aria-label = Page number
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = of { $count }
sval-pdf-zoom-out =
    .title = Zoom out
    .aria-label = Zoom out
sval-pdf-zoom-in =
    .title = Zoom in
    .aria-label = Zoom in
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Page { $page } of { $count }
sval-pdf-comment =
    .title = Comments
    .aria-label = Comments
sval-pdf-signature =
    .title = Add a signature
    .aria-label = Add a signature
sval-pdf-highlight =
    .title = Highlight
    .aria-label = Highlight
sval-pdf-text =
    .title = Add text
    .aria-label = Add text
sval-pdf-draw =
    .title = Draw
    .aria-label = Draw
sval-pdf-image =
    .title = Add an image
    .aria-label = Add an image
sval-pdf-print =
    .title = Print
    .aria-label = Print
sval-pdf-save =
    .title = Save
    .aria-label = Save
sval-pdf-more =
    .title = More PDF tools
    .aria-label = More PDF tools

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatic
sval-pdf-zoom-page-actual = Actual size
sval-pdf-zoom-page-fit = Whole page
sval-pdf-zoom-page-width = Page width
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automatic
sval-pdf-zoom-item-page-actual =
    .label = Actual size
sval-pdf-zoom-item-page-fit =
    .label = Whole page
sval-pdf-zoom-item-page-width =
    .label = Page width
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Comments
sval-pdf-item-signature =
    .label = Add a signature
sval-pdf-item-highlight =
    .label = Highlight
sval-pdf-item-text =
    .label = Add text
sval-pdf-item-draw =
    .label = Draw
sval-pdf-item-image =
    .label = Add an image
sval-pdf-item-print =
    .label = Print…
sval-pdf-item-save =
    .label = Save…
sval-pdf-item-present =
    .label = Present in full screen
sval-pdf-item-first =
    .label = First page
sval-pdf-item-last =
    .label = Last page
sval-pdf-item-rotate-right =
    .label = Rotate right
sval-pdf-item-rotate-left =
    .label = Rotate left
sval-pdf-item-select-text =
    .label = Select text
sval-pdf-item-hand =
    .label = Drag to scroll
sval-pdf-item-scroll-vertical =
    .label = Scroll down the pages
sval-pdf-item-scroll-horizontal =
    .label = Scroll across the pages
sval-pdf-item-scroll-wrapped =
    .label = Show pages in a grid
sval-pdf-item-scroll-page =
    .label = Show one page at a time
sval-pdf-item-spread-none =
    .label = Single pages
sval-pdf-item-spread-odd =
    .label = Two pages side by side
sval-pdf-item-spread-even =
    .label = Two pages side by side after the first page
sval-pdf-item-properties =
    .label = Document properties

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Comments
sval-pdf-popover-signature =
    .aria-label = Add a signature
sval-pdf-popover-highlight =
    .aria-label = Highlight
sval-pdf-popover-text =
    .aria-label = Add text
sval-pdf-popover-draw =
    .aria-label = Draw
sval-pdf-popover-image =
    .aria-label = Add an image
sval-pdf-option-highlight-color =
    .aria-label = Highlight color
sval-pdf-color-yellow =
    .title = Yellow
    .aria-label = Yellow
sval-pdf-color-green =
    .title = Green
    .aria-label = Green
sval-pdf-color-blue =
    .title = Blue
    .aria-label = Blue
sval-pdf-color-pink =
    .title = Pink
    .aria-label = Pink
sval-pdf-color-red =
    .title = Red
    .aria-label = Red
sval-pdf-option-highlight-thickness = Thickness
sval-pdf-option-show-highlights = Show highlights
sval-pdf-option-text-color = Color
sval-pdf-option-text-size = Size
sval-pdf-option-draw-color = Color
sval-pdf-option-draw-thickness = Thickness
sval-pdf-option-draw-opacity = Opacity
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = New signature…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Delete signature
    .aria-label = Delete signature: { $description }
sval-pdf-option-image-new = Choose an image…
sval-pdf-option-no-comments = No comments yet. Highlight some text, then add a comment to the highlight.
