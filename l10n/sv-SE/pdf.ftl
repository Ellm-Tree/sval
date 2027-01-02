# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF-verktygsfält
sval-pdf-sidebar =
    .title = Sidofält för sidor
    .aria-label = Sidofält för sidor
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Sidofält för sidor
    .aria-label = Sidofält för sidor, med dokumentöversikt, bilagor eller lager
sval-pdf-previous =
    .title = Föregående sida
    .aria-label = Föregående sida
sval-pdf-next =
    .title = Nästa sida
    .aria-label = Nästa sida
sval-pdf-page =
    .title = Sidnummer
    .aria-label = Sidnummer
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = av { $count }
sval-pdf-zoom-out =
    .title = Zooma ut
    .aria-label = Zooma ut
sval-pdf-zoom-in =
    .title = Zooma in
    .aria-label = Zooma in
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Sida { $page } av { $count }
sval-pdf-comment =
    .title = Kommentarer
    .aria-label = Kommentarer
sval-pdf-signature =
    .title = Lägg till signatur
    .aria-label = Lägg till signatur
sval-pdf-highlight =
    .title = Markera
    .aria-label = Markera
sval-pdf-text =
    .title = Lägg till text
    .aria-label = Lägg till text
sval-pdf-draw =
    .title = Rita
    .aria-label = Rita
sval-pdf-image =
    .title = Lägg till bild
    .aria-label = Lägg till bild
sval-pdf-print =
    .title = Skriv ut
    .aria-label = Skriv ut
sval-pdf-save =
    .title = Spara
    .aria-label = Spara
sval-pdf-more =
    .title = Fler PDF-verktyg
    .aria-label = Fler PDF-verktyg

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatisk
sval-pdf-zoom-page-actual = Verklig storlek
sval-pdf-zoom-page-fit = Hela sidan
sval-pdf-zoom-page-width = Sidbredd
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automatisk
sval-pdf-zoom-item-page-actual =
    .label = Verklig storlek
sval-pdf-zoom-item-page-fit =
    .label = Hela sidan
sval-pdf-zoom-item-page-width =
    .label = Sidbredd
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Kommentarer
sval-pdf-item-signature =
    .label = Lägg till signatur
sval-pdf-item-highlight =
    .label = Markera
sval-pdf-item-text =
    .label = Lägg till text
sval-pdf-item-draw =
    .label = Rita
sval-pdf-item-image =
    .label = Lägg till bild
sval-pdf-item-print =
    .label = Skriv ut…
sval-pdf-item-save =
    .label = Spara…
sval-pdf-item-present =
    .label = Presentera i helskärm
sval-pdf-item-first =
    .label = Första sidan
sval-pdf-item-last =
    .label = Sista sidan
sval-pdf-item-rotate-right =
    .label = Rotera medurs
sval-pdf-item-rotate-left =
    .label = Rotera moturs
sval-pdf-item-select-text =
    .label = Markera text
sval-pdf-item-hand =
    .label = Dra för att rulla
sval-pdf-item-scroll-vertical =
    .label = Rulla nedåt genom sidorna
sval-pdf-item-scroll-horizontal =
    .label = Rulla i sidled genom sidorna
sval-pdf-item-scroll-wrapped =
    .label = Visa sidor i ett rutnät
sval-pdf-item-scroll-page =
    .label = Visa en sida i taget
sval-pdf-item-spread-none =
    .label = Enkelsidor
sval-pdf-item-spread-odd =
    .label = Två sidor bredvid varandra
sval-pdf-item-spread-even =
    .label = Två sidor bredvid varandra efter första sidan
sval-pdf-item-properties =
    .label = Dokumentegenskaper

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Kommentarer
sval-pdf-popover-signature =
    .aria-label = Lägg till signatur
sval-pdf-popover-highlight =
    .aria-label = Markera
sval-pdf-popover-text =
    .aria-label = Lägg till text
sval-pdf-popover-draw =
    .aria-label = Rita
sval-pdf-popover-image =
    .aria-label = Lägg till bild
sval-pdf-option-highlight-color =
    .aria-label = Markeringsfärg
sval-pdf-color-yellow =
    .title = Gul
    .aria-label = Gul
sval-pdf-color-green =
    .title = Grön
    .aria-label = Grön
sval-pdf-color-blue =
    .title = Blå
    .aria-label = Blå
sval-pdf-color-pink =
    .title = Rosa
    .aria-label = Rosa
sval-pdf-color-red =
    .title = Röd
    .aria-label = Röd
sval-pdf-option-highlight-thickness = Tjocklek
sval-pdf-option-show-highlights = Visa markeringar
sval-pdf-option-text-color = Färg
sval-pdf-option-text-size = Storlek
sval-pdf-option-draw-color = Färg
sval-pdf-option-draw-thickness = Tjocklek
sval-pdf-option-draw-opacity = Opacitet
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Ny signatur…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Ta bort signatur
    .aria-label = Ta bort signatur: { $description }
sval-pdf-option-image-new = Välj en bild…
sval-pdf-option-no-comments = Inga kommentarer än. Markera lite text och lägg sedan till en kommentar till markeringen.
