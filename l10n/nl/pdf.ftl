# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF-werkbalk
sval-pdf-sidebar =
    .title = Paginazijbalk
    .aria-label = Paginazijbalk
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Paginazijbalk
    .aria-label = Paginazijbalk, met een overzicht, bijlagen of lagen
sval-pdf-previous =
    .title = Vorige pagina
    .aria-label = Vorige pagina
sval-pdf-next =
    .title = Volgende pagina
    .aria-label = Volgende pagina
sval-pdf-page =
    .title = Paginanummer
    .aria-label = Paginanummer
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = van { $count }
sval-pdf-zoom-out =
    .title = Uitzoomen
    .aria-label = Uitzoomen
sval-pdf-zoom-in =
    .title = Inzoomen
    .aria-label = Inzoomen
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Pagina { $page } van { $count }
sval-pdf-comment =
    .title = Opmerkingen
    .aria-label = Opmerkingen
sval-pdf-signature =
    .title = Handtekening toevoegen
    .aria-label = Handtekening toevoegen
sval-pdf-highlight =
    .title = Markeren
    .aria-label = Markeren
sval-pdf-text =
    .title = Tekst toevoegen
    .aria-label = Tekst toevoegen
sval-pdf-draw =
    .title = Tekenen
    .aria-label = Tekenen
sval-pdf-image =
    .title = Afbeelding toevoegen
    .aria-label = Afbeelding toevoegen
sval-pdf-print =
    .title = Afdrukken
    .aria-label = Afdrukken
sval-pdf-save =
    .title = Opslaan
    .aria-label = Opslaan
sval-pdf-more =
    .title = Meer PDF-hulpmiddelen
    .aria-label = Meer PDF-hulpmiddelen

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatisch
sval-pdf-zoom-page-actual = Werkelijke grootte
sval-pdf-zoom-page-fit = Hele pagina
sval-pdf-zoom-page-width = Paginabreedte
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automatisch
sval-pdf-zoom-item-page-actual =
    .label = Werkelijke grootte
sval-pdf-zoom-item-page-fit =
    .label = Hele pagina
sval-pdf-zoom-item-page-width =
    .label = Paginabreedte
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Opmerkingen
sval-pdf-item-signature =
    .label = Handtekening toevoegen
sval-pdf-item-highlight =
    .label = Markeren
sval-pdf-item-text =
    .label = Tekst toevoegen
sval-pdf-item-draw =
    .label = Tekenen
sval-pdf-item-image =
    .label = Afbeelding toevoegen
sval-pdf-item-print =
    .label = Afdrukken…
sval-pdf-item-save =
    .label = Opslaan…
sval-pdf-item-present =
    .label = Presenteren in volledig scherm
sval-pdf-item-first =
    .label = Eerste pagina
sval-pdf-item-last =
    .label = Laatste pagina
sval-pdf-item-rotate-right =
    .label = Rechtsom draaien
sval-pdf-item-rotate-left =
    .label = Linksom draaien
sval-pdf-item-select-text =
    .label = Tekst selecteren
sval-pdf-item-hand =
    .label = Slepen om te scrollen
sval-pdf-item-scroll-vertical =
    .label = Omlaag door de pagina’s scrollen
sval-pdf-item-scroll-horizontal =
    .label = Opzij door de pagina’s scrollen
sval-pdf-item-scroll-wrapped =
    .label = Pagina’s in een raster tonen
sval-pdf-item-scroll-page =
    .label = Eén pagina tegelijk tonen
sval-pdf-item-spread-none =
    .label = Losse pagina’s
sval-pdf-item-spread-odd =
    .label = Twee pagina’s naast elkaar
sval-pdf-item-spread-even =
    .label = Twee pagina’s naast elkaar na de eerste pagina
sval-pdf-item-properties =
    .label = Documenteigenschappen

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Opmerkingen
sval-pdf-popover-signature =
    .aria-label = Handtekening toevoegen
sval-pdf-popover-highlight =
    .aria-label = Markeren
sval-pdf-popover-text =
    .aria-label = Tekst toevoegen
sval-pdf-popover-draw =
    .aria-label = Tekenen
sval-pdf-popover-image =
    .aria-label = Afbeelding toevoegen
sval-pdf-option-highlight-color =
    .aria-label = Markeringskleur
sval-pdf-color-yellow =
    .title = Geel
    .aria-label = Geel
sval-pdf-color-green =
    .title = Groen
    .aria-label = Groen
sval-pdf-color-blue =
    .title = Blauw
    .aria-label = Blauw
sval-pdf-color-pink =
    .title = Roze
    .aria-label = Roze
sval-pdf-color-red =
    .title = Rood
    .aria-label = Rood
sval-pdf-option-highlight-thickness = Dikte
sval-pdf-option-show-highlights = Markeringen tonen
sval-pdf-option-text-color = Kleur
sval-pdf-option-text-size = Grootte
sval-pdf-option-draw-color = Kleur
sval-pdf-option-draw-thickness = Dikte
sval-pdf-option-draw-opacity = Opaciteit
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Nieuwe handtekening…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Handtekening verwijderen
    .aria-label = Handtekening verwijderen: { $description }
sval-pdf-option-image-new = Afbeelding kiezen…
sval-pdf-option-no-comments = Nog geen opmerkingen. Markeer wat tekst en voeg daarna een opmerking aan de markering toe.
