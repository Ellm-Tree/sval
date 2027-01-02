# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Панель інструментів PDF
sval-pdf-sidebar =
    .title = Бічна панель сторінок
    .aria-label = Бічна панель сторінок
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Бічна панель сторінок
    .aria-label = Бічна панель сторінок: є зміст, вкладення або шари
sval-pdf-previous =
    .title = Попередня сторінка
    .aria-label = Попередня сторінка
sval-pdf-next =
    .title = Наступна сторінка
    .aria-label = Наступна сторінка
sval-pdf-page =
    .title = Номер сторінки
    .aria-label = Номер сторінки
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = з { $count }
sval-pdf-zoom-out =
    .title = Зменшити
    .aria-label = Зменшити
sval-pdf-zoom-in =
    .title = Збільшити
    .aria-label = Збільшити
sval-pdf-zoom =
    .title = Масштаб
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Масштаб
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Сторінка { $page } з { $count }
sval-pdf-comment =
    .title = Коментарі
    .aria-label = Коментарі
sval-pdf-signature =
    .title = Додати підпис
    .aria-label = Додати підпис
sval-pdf-highlight =
    .title = Виділити
    .aria-label = Виділити
sval-pdf-text =
    .title = Додати текст
    .aria-label = Додати текст
sval-pdf-draw =
    .title = Малювати
    .aria-label = Малювати
sval-pdf-image =
    .title = Додати зображення
    .aria-label = Додати зображення
sval-pdf-print =
    .title = Друкувати
    .aria-label = Друкувати
sval-pdf-save =
    .title = Зберегти
    .aria-label = Зберегти
sval-pdf-more =
    .title = Інші інструменти PDF
    .aria-label = Інші інструменти PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Автоматично
sval-pdf-zoom-page-actual = Дійсний розмір
sval-pdf-zoom-page-fit = Уся сторінка
sval-pdf-zoom-page-width = За шириною сторінки
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Автоматично
sval-pdf-zoom-item-page-actual =
    .label = Дійсний розмір
sval-pdf-zoom-item-page-fit =
    .label = Уся сторінка
sval-pdf-zoom-item-page-width =
    .label = За шириною сторінки
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Коментарі
sval-pdf-item-signature =
    .label = Додати підпис
sval-pdf-item-highlight =
    .label = Виділити
sval-pdf-item-text =
    .label = Додати текст
sval-pdf-item-draw =
    .label = Малювати
sval-pdf-item-image =
    .label = Додати зображення
sval-pdf-item-print =
    .label = Друкувати…
sval-pdf-item-save =
    .label = Зберегти…
sval-pdf-item-present =
    .label = Показати на весь екран
sval-pdf-item-first =
    .label = Перша сторінка
sval-pdf-item-last =
    .label = Остання сторінка
sval-pdf-item-rotate-right =
    .label = Повернути праворуч
sval-pdf-item-rotate-left =
    .label = Повернути ліворуч
sval-pdf-item-select-text =
    .label = Вибирати текст
sval-pdf-item-hand =
    .label = Прокручувати перетягуванням
sval-pdf-item-scroll-vertical =
    .label = Прокручувати сторінки вниз
sval-pdf-item-scroll-horizontal =
    .label = Прокручувати сторінки вбік
sval-pdf-item-scroll-wrapped =
    .label = Показувати сторінки сіткою
sval-pdf-item-scroll-page =
    .label = Показувати по одній сторінці
sval-pdf-item-spread-none =
    .label = Окремі сторінки
sval-pdf-item-spread-odd =
    .label = Дві сторінки поруч
sval-pdf-item-spread-even =
    .label = Дві сторінки поруч після першої
sval-pdf-item-properties =
    .label = Властивості документа

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Коментарі
sval-pdf-popover-signature =
    .aria-label = Додати підпис
sval-pdf-popover-highlight =
    .aria-label = Виділити
sval-pdf-popover-text =
    .aria-label = Додати текст
sval-pdf-popover-draw =
    .aria-label = Малювати
sval-pdf-popover-image =
    .aria-label = Додати зображення
sval-pdf-option-highlight-color =
    .aria-label = Колір виділення
sval-pdf-color-yellow =
    .title = Жовтий
    .aria-label = Жовтий
sval-pdf-color-green =
    .title = Зелений
    .aria-label = Зелений
sval-pdf-color-blue =
    .title = Синій
    .aria-label = Синій
sval-pdf-color-pink =
    .title = Рожевий
    .aria-label = Рожевий
sval-pdf-color-red =
    .title = Червоний
    .aria-label = Червоний
sval-pdf-option-highlight-thickness = Товщина
sval-pdf-option-show-highlights = Показувати виділення
sval-pdf-option-text-color = Колір
sval-pdf-option-text-size = Розмір
sval-pdf-option-draw-color = Колір
sval-pdf-option-draw-thickness = Товщина
sval-pdf-option-draw-opacity = Непрозорість
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Новий підпис…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Видалити підпис
    .aria-label = Видалити підпис: { $description }
sval-pdf-option-image-new = Вибрати зображення…
sval-pdf-option-no-comments = Коментарів ще немає. Виділіть текст, а тоді додайте коментар до виділення.
