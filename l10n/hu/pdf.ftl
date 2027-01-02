# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF eszköztár
sval-pdf-sidebar =
    .title = Oldalsáv az oldalakhoz
    .aria-label = Oldalsáv az oldalakhoz
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Oldalsáv az oldalakhoz
    .aria-label = Oldalsáv az oldalakhoz, vázlattal, mellékletekkel vagy rétegekkel
sval-pdf-previous =
    .title = Előző oldal
    .aria-label = Előző oldal
sval-pdf-next =
    .title = Következő oldal
    .aria-label = Következő oldal
sval-pdf-page =
    .title = Oldalszám
    .aria-label = Oldalszám
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = / { $count }
sval-pdf-zoom-out =
    .title = Kicsinyítés
    .aria-label = Kicsinyítés
sval-pdf-zoom-in =
    .title = Nagyítás
    .aria-label = Nagyítás
sval-pdf-zoom =
    .title = Nagyítás
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Nagyítás
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = { $page }. oldal, összesen { $count }
sval-pdf-comment =
    .title = Megjegyzések
    .aria-label = Megjegyzések
sval-pdf-signature =
    .title = Aláírás hozzáadása
    .aria-label = Aláírás hozzáadása
sval-pdf-highlight =
    .title = Kiemelés
    .aria-label = Kiemelés
sval-pdf-text =
    .title = Szöveg hozzáadása
    .aria-label = Szöveg hozzáadása
sval-pdf-draw =
    .title = Rajzolás
    .aria-label = Rajzolás
sval-pdf-image =
    .title = Kép hozzáadása
    .aria-label = Kép hozzáadása
sval-pdf-print =
    .title = Nyomtatás
    .aria-label = Nyomtatás
sval-pdf-save =
    .title = Mentés
    .aria-label = Mentés
sval-pdf-more =
    .title = További PDF-eszközök
    .aria-label = További PDF-eszközök

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatikus
sval-pdf-zoom-page-actual = Valódi méret
sval-pdf-zoom-page-fit = Teljes oldal
sval-pdf-zoom-page-width = Oldalszélesség
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automatikus
sval-pdf-zoom-item-page-actual =
    .label = Valódi méret
sval-pdf-zoom-item-page-fit =
    .label = Teljes oldal
sval-pdf-zoom-item-page-width =
    .label = Oldalszélesség
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Megjegyzések
sval-pdf-item-signature =
    .label = Aláírás hozzáadása
sval-pdf-item-highlight =
    .label = Kiemelés
sval-pdf-item-text =
    .label = Szöveg hozzáadása
sval-pdf-item-draw =
    .label = Rajzolás
sval-pdf-item-image =
    .label = Kép hozzáadása
sval-pdf-item-print =
    .label = Nyomtatás…
sval-pdf-item-save =
    .label = Mentés…
sval-pdf-item-present =
    .label = Bemutató teljes képernyőn
sval-pdf-item-first =
    .label = Első oldal
sval-pdf-item-last =
    .label = Utolsó oldal
sval-pdf-item-rotate-right =
    .label = Forgatás jobbra
sval-pdf-item-rotate-left =
    .label = Forgatás balra
sval-pdf-item-select-text =
    .label = Szöveg kijelölése
sval-pdf-item-hand =
    .label = Görgetés húzással
sval-pdf-item-scroll-vertical =
    .label = Görgetés függőlegesen
sval-pdf-item-scroll-horizontal =
    .label = Görgetés vízszintesen
sval-pdf-item-scroll-wrapped =
    .label = Oldalak megjelenítése rácsban
sval-pdf-item-scroll-page =
    .label = Egyszerre egy oldal megjelenítése
sval-pdf-item-spread-none =
    .label = Egyes oldalak
sval-pdf-item-spread-odd =
    .label = Két oldal egymás mellett
sval-pdf-item-spread-even =
    .label = Két oldal egymás mellett az első oldal után
sval-pdf-item-properties =
    .label = Dokumentum tulajdonságai

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Megjegyzések
sval-pdf-popover-signature =
    .aria-label = Aláírás hozzáadása
sval-pdf-popover-highlight =
    .aria-label = Kiemelés
sval-pdf-popover-text =
    .aria-label = Szöveg hozzáadása
sval-pdf-popover-draw =
    .aria-label = Rajzolás
sval-pdf-popover-image =
    .aria-label = Kép hozzáadása
sval-pdf-option-highlight-color =
    .aria-label = Kiemelés színe
sval-pdf-color-yellow =
    .title = Sárga
    .aria-label = Sárga
sval-pdf-color-green =
    .title = Zöld
    .aria-label = Zöld
sval-pdf-color-blue =
    .title = Kék
    .aria-label = Kék
sval-pdf-color-pink =
    .title = Rózsaszín
    .aria-label = Rózsaszín
sval-pdf-color-red =
    .title = Piros
    .aria-label = Piros
sval-pdf-option-highlight-thickness = Vastagság
sval-pdf-option-show-highlights = Kiemelések megjelenítése
sval-pdf-option-text-color = Szín
sval-pdf-option-text-size = Méret
sval-pdf-option-draw-color = Szín
sval-pdf-option-draw-thickness = Vastagság
sval-pdf-option-draw-opacity = Átlátszatlanság
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Új aláírás…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Aláírás törlése
    .aria-label = Aláírás törlése: { $description }
sval-pdf-option-image-new = Kép kiválasztása…
sval-pdf-option-no-comments = Még nincs megjegyzés. Emeljen ki egy szövegrészt, majd fűzzön megjegyzést a kiemeléshez.
