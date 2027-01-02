# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Панель инструментов PDF
sval-pdf-sidebar =
    .title = Боковая панель страниц
    .aria-label = Боковая панель страниц
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Боковая панель страниц
    .aria-label = Боковая панель страниц: есть структура документа, вложения или слои
sval-pdf-previous =
    .title = Предыдущая страница
    .aria-label = Предыдущая страница
sval-pdf-next =
    .title = Следующая страница
    .aria-label = Следующая страница
sval-pdf-page =
    .title = Номер страницы
    .aria-label = Номер страницы
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = из { $count }
sval-pdf-zoom-out =
    .title = Уменьшить
    .aria-label = Уменьшить
sval-pdf-zoom-in =
    .title = Увеличить
    .aria-label = Увеличить
sval-pdf-zoom =
    .title = Масштаб
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Масштаб
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Страница { $page } из { $count }
sval-pdf-comment =
    .title = Комментарии
    .aria-label = Комментарии
sval-pdf-signature =
    .title = Добавить подпись
    .aria-label = Добавить подпись
sval-pdf-highlight =
    .title = Выделить
    .aria-label = Выделить
sval-pdf-text =
    .title = Добавить текст
    .aria-label = Добавить текст
sval-pdf-draw =
    .title = Рисовать
    .aria-label = Рисовать
sval-pdf-image =
    .title = Добавить изображение
    .aria-label = Добавить изображение
sval-pdf-print =
    .title = Печать
    .aria-label = Печать
sval-pdf-save =
    .title = Сохранить
    .aria-label = Сохранить
sval-pdf-more =
    .title = Другие инструменты PDF
    .aria-label = Другие инструменты PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Автоматически
sval-pdf-zoom-page-actual = Реальный размер
sval-pdf-zoom-page-fit = Страница целиком
sval-pdf-zoom-page-width = По ширине страницы
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Автоматически
sval-pdf-zoom-item-page-actual =
    .label = Реальный размер
sval-pdf-zoom-item-page-fit =
    .label = Страница целиком
sval-pdf-zoom-item-page-width =
    .label = По ширине страницы
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Комментарии
sval-pdf-item-signature =
    .label = Добавить подпись
sval-pdf-item-highlight =
    .label = Выделить
sval-pdf-item-text =
    .label = Добавить текст
sval-pdf-item-draw =
    .label = Рисовать
sval-pdf-item-image =
    .label = Добавить изображение
sval-pdf-item-print =
    .label = Печать…
sval-pdf-item-save =
    .label = Сохранить…
sval-pdf-item-present =
    .label = Показать на весь экран
sval-pdf-item-first =
    .label = Первая страница
sval-pdf-item-last =
    .label = Последняя страница
sval-pdf-item-rotate-right =
    .label = Повернуть вправо
sval-pdf-item-rotate-left =
    .label = Повернуть влево
sval-pdf-item-select-text =
    .label = Выделять текст
sval-pdf-item-hand =
    .label = Прокручивать перетаскиванием
sval-pdf-item-scroll-vertical =
    .label = Прокручивать страницы вниз
sval-pdf-item-scroll-horizontal =
    .label = Прокручивать страницы вбок
sval-pdf-item-scroll-wrapped =
    .label = Показывать страницы сеткой
sval-pdf-item-scroll-page =
    .label = Показывать по одной странице
sval-pdf-item-spread-none =
    .label = По одной странице
sval-pdf-item-spread-odd =
    .label = Две страницы рядом
sval-pdf-item-spread-even =
    .label = Две страницы рядом после первой
sval-pdf-item-properties =
    .label = Свойства документа

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Комментарии
sval-pdf-popover-signature =
    .aria-label = Добавить подпись
sval-pdf-popover-highlight =
    .aria-label = Выделить
sval-pdf-popover-text =
    .aria-label = Добавить текст
sval-pdf-popover-draw =
    .aria-label = Рисовать
sval-pdf-popover-image =
    .aria-label = Добавить изображение
sval-pdf-option-highlight-color =
    .aria-label = Цвет выделения
sval-pdf-color-yellow =
    .title = Жёлтый
    .aria-label = Жёлтый
sval-pdf-color-green =
    .title = Зелёный
    .aria-label = Зелёный
sval-pdf-color-blue =
    .title = Синий
    .aria-label = Синий
sval-pdf-color-pink =
    .title = Розовый
    .aria-label = Розовый
sval-pdf-color-red =
    .title = Красный
    .aria-label = Красный
sval-pdf-option-highlight-thickness = Толщина
sval-pdf-option-show-highlights = Показывать выделения
sval-pdf-option-text-color = Цвет
sval-pdf-option-text-size = Размер
sval-pdf-option-draw-color = Цвет
sval-pdf-option-draw-thickness = Толщина
sval-pdf-option-draw-opacity = Непрозрачность
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Новая подпись…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Удалить подпись
    .aria-label = Удалить подпись: { $description }
sval-pdf-option-image-new = Выбрать изображение…
sval-pdf-option-no-comments = Комментариев пока нет. Выделите текст, затем добавьте комментарий к выделению.
