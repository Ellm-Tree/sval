# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Barra degli strumenti PDF
sval-pdf-sidebar =
    .title = Barra laterale delle pagine
    .aria-label = Barra laterale delle pagine
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Barra laterale delle pagine
    .aria-label = Barra laterale delle pagine, con struttura, allegati o livelli
sval-pdf-previous =
    .title = Pagina precedente
    .aria-label = Pagina precedente
sval-pdf-next =
    .title = Pagina successiva
    .aria-label = Pagina successiva
sval-pdf-page =
    .title = Numero di pagina
    .aria-label = Numero di pagina
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = di { $count }
sval-pdf-zoom-out =
    .title = Riduci zoom
    .aria-label = Riduci zoom
sval-pdf-zoom-in =
    .title = Aumenta zoom
    .aria-label = Aumenta zoom
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Pagina { $page } di { $count }
sval-pdf-comment =
    .title = Commenti
    .aria-label = Commenti
sval-pdf-signature =
    .title = Aggiungi una firma
    .aria-label = Aggiungi una firma
sval-pdf-highlight =
    .title = Evidenzia
    .aria-label = Evidenzia
sval-pdf-text =
    .title = Aggiungi testo
    .aria-label = Aggiungi testo
sval-pdf-draw =
    .title = Disegna
    .aria-label = Disegna
sval-pdf-image =
    .title = Aggiungi un’immagine
    .aria-label = Aggiungi un’immagine
sval-pdf-print =
    .title = Stampa
    .aria-label = Stampa
sval-pdf-save =
    .title = Salva
    .aria-label = Salva
sval-pdf-more =
    .title = Altri strumenti PDF
    .aria-label = Altri strumenti PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatico
sval-pdf-zoom-page-actual = Dimensioni effettive
sval-pdf-zoom-page-fit = Pagina intera
sval-pdf-zoom-page-width = Larghezza pagina
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automatico
sval-pdf-zoom-item-page-actual =
    .label = Dimensioni effettive
sval-pdf-zoom-item-page-fit =
    .label = Pagina intera
sval-pdf-zoom-item-page-width =
    .label = Larghezza pagina
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Commenti
sval-pdf-item-signature =
    .label = Aggiungi una firma
sval-pdf-item-highlight =
    .label = Evidenzia
sval-pdf-item-text =
    .label = Aggiungi testo
sval-pdf-item-draw =
    .label = Disegna
sval-pdf-item-image =
    .label = Aggiungi un’immagine
sval-pdf-item-print =
    .label = Stampa…
sval-pdf-item-save =
    .label = Salva…
sval-pdf-item-present =
    .label = Presenta a schermo intero
sval-pdf-item-first =
    .label = Prima pagina
sval-pdf-item-last =
    .label = Ultima pagina
sval-pdf-item-rotate-right =
    .label = Ruota a destra
sval-pdf-item-rotate-left =
    .label = Ruota a sinistra
sval-pdf-item-select-text =
    .label = Seleziona testo
sval-pdf-item-hand =
    .label = Trascina per scorrere
sval-pdf-item-scroll-vertical =
    .label = Scorri le pagine in verticale
sval-pdf-item-scroll-horizontal =
    .label = Scorri le pagine in orizzontale
sval-pdf-item-scroll-wrapped =
    .label = Mostra le pagine in una griglia
sval-pdf-item-scroll-page =
    .label = Mostra una pagina alla volta
sval-pdf-item-spread-none =
    .label = Pagine singole
sval-pdf-item-spread-odd =
    .label = Due pagine affiancate
sval-pdf-item-spread-even =
    .label = Due pagine affiancate dopo la prima
sval-pdf-item-properties =
    .label = Proprietà del documento

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Commenti
sval-pdf-popover-signature =
    .aria-label = Aggiungi una firma
sval-pdf-popover-highlight =
    .aria-label = Evidenzia
sval-pdf-popover-text =
    .aria-label = Aggiungi testo
sval-pdf-popover-draw =
    .aria-label = Disegna
sval-pdf-popover-image =
    .aria-label = Aggiungi un’immagine
sval-pdf-option-highlight-color =
    .aria-label = Colore dell’evidenziazione
sval-pdf-color-yellow =
    .title = Giallo
    .aria-label = Giallo
sval-pdf-color-green =
    .title = Verde
    .aria-label = Verde
sval-pdf-color-blue =
    .title = Blu
    .aria-label = Blu
sval-pdf-color-pink =
    .title = Rosa
    .aria-label = Rosa
sval-pdf-color-red =
    .title = Rosso
    .aria-label = Rosso
sval-pdf-option-highlight-thickness = Spessore
sval-pdf-option-show-highlights = Mostra evidenziazioni
sval-pdf-option-text-color = Colore
sval-pdf-option-text-size = Dimensione
sval-pdf-option-draw-color = Colore
sval-pdf-option-draw-thickness = Spessore
sval-pdf-option-draw-opacity = Opacità
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Nuova firma…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Elimina firma
    .aria-label = Elimina firma: { $description }
sval-pdf-option-image-new = Scegli un’immagine…
sval-pdf-option-no-comments = Ancora nessun commento. Evidenzia del testo, poi aggiungi un commento all’evidenziazione.
