# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Nástrojová lišta PDF
sval-pdf-sidebar =
    .title = Postranní lišta se stránkami
    .aria-label = Postranní lišta se stránkami
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Postranní lišta se stránkami
    .aria-label = Postranní lišta se stránkami, obsahuje osnovu, přílohy nebo vrstvy
sval-pdf-previous =
    .title = Předchozí stránka
    .aria-label = Předchozí stránka
sval-pdf-next =
    .title = Další stránka
    .aria-label = Další stránka
sval-pdf-page =
    .title = Číslo stránky
    .aria-label = Číslo stránky
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = z { $count }
sval-pdf-zoom-out =
    .title = Zmenšit
    .aria-label = Zmenšit
sval-pdf-zoom-in =
    .title = Zvětšit
    .aria-label = Zvětšit
sval-pdf-zoom =
    .title = Velikost
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Velikost
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Stránka { $page } z { $count }
sval-pdf-comment =
    .title = Komentáře
    .aria-label = Komentáře
sval-pdf-signature =
    .title = Přidat podpis
    .aria-label = Přidat podpis
sval-pdf-highlight =
    .title = Zvýraznit
    .aria-label = Zvýraznit
sval-pdf-text =
    .title = Přidat text
    .aria-label = Přidat text
sval-pdf-draw =
    .title = Kreslit
    .aria-label = Kreslit
sval-pdf-image =
    .title = Přidat obrázek
    .aria-label = Přidat obrázek
sval-pdf-print =
    .title = Vytisknout
    .aria-label = Vytisknout
sval-pdf-save =
    .title = Uložit
    .aria-label = Uložit
sval-pdf-more =
    .title = Další nástroje pro PDF
    .aria-label = Další nástroje pro PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automaticky
sval-pdf-zoom-page-actual = Skutečná velikost
sval-pdf-zoom-page-fit = Celá stránka
sval-pdf-zoom-page-width = Šířka stránky
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent } %
sval-pdf-zoom-item-auto =
    .label = Automaticky
sval-pdf-zoom-item-page-actual =
    .label = Skutečná velikost
sval-pdf-zoom-item-page-fit =
    .label = Celá stránka
sval-pdf-zoom-item-page-width =
    .label = Šířka stránky
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent } %

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Komentáře
sval-pdf-item-signature =
    .label = Přidat podpis
sval-pdf-item-highlight =
    .label = Zvýraznit
sval-pdf-item-text =
    .label = Přidat text
sval-pdf-item-draw =
    .label = Kreslit
sval-pdf-item-image =
    .label = Přidat obrázek
sval-pdf-item-print =
    .label = Vytisknout…
sval-pdf-item-save =
    .label = Uložit…
sval-pdf-item-present =
    .label = Prezentovat na celé obrazovce
sval-pdf-item-first =
    .label = První stránka
sval-pdf-item-last =
    .label = Poslední stránka
sval-pdf-item-rotate-right =
    .label = Otočit doprava
sval-pdf-item-rotate-left =
    .label = Otočit doleva
sval-pdf-item-select-text =
    .label = Vybírat text
sval-pdf-item-hand =
    .label = Posouvat tažením
sval-pdf-item-scroll-vertical =
    .label = Posouvat stránky svisle
sval-pdf-item-scroll-horizontal =
    .label = Posouvat stránky vodorovně
sval-pdf-item-scroll-wrapped =
    .label = Zobrazit stránky v mřížce
sval-pdf-item-scroll-page =
    .label = Zobrazit vždy jednu stránku
sval-pdf-item-spread-none =
    .label = Jednotlivé stránky
sval-pdf-item-spread-odd =
    .label = Dvě stránky vedle sebe
sval-pdf-item-spread-even =
    .label = Dvě stránky vedle sebe, první samostatně
sval-pdf-item-properties =
    .label = Vlastnosti dokumentu

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Komentáře
sval-pdf-popover-signature =
    .aria-label = Přidat podpis
sval-pdf-popover-highlight =
    .aria-label = Zvýraznit
sval-pdf-popover-text =
    .aria-label = Přidat text
sval-pdf-popover-draw =
    .aria-label = Kreslit
sval-pdf-popover-image =
    .aria-label = Přidat obrázek
sval-pdf-option-highlight-color =
    .aria-label = Barva zvýraznění
sval-pdf-color-yellow =
    .title = Žlutá
    .aria-label = Žlutá
sval-pdf-color-green =
    .title = Zelená
    .aria-label = Zelená
sval-pdf-color-blue =
    .title = Modrá
    .aria-label = Modrá
sval-pdf-color-pink =
    .title = Růžová
    .aria-label = Růžová
sval-pdf-color-red =
    .title = Červená
    .aria-label = Červená
sval-pdf-option-highlight-thickness = Tloušťka
sval-pdf-option-show-highlights = Zobrazit zvýraznění
sval-pdf-option-text-color = Barva
sval-pdf-option-text-size = Velikost
sval-pdf-option-draw-color = Barva
sval-pdf-option-draw-thickness = Tloušťka
sval-pdf-option-draw-opacity = Krytí
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent } %
sval-pdf-option-signature-new = Nový podpis…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Smazat podpis
    .aria-label = Smazat podpis: { $description }
sval-pdf-option-image-new = Vybrat obrázek…
sval-pdf-option-no-comments = Zatím žádné komentáře. Zvýrazněte nějaký text a ke zvýraznění pak přidejte komentář.
