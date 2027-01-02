# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Barra de herramientas del PDF
sval-pdf-sidebar =
    .title = Barra lateral de páginas
    .aria-label = Barra lateral de páginas
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Barra lateral de páginas
    .aria-label = Barra lateral de páginas, con un esquema, archivos adjuntos o capas
sval-pdf-previous =
    .title = Página anterior
    .aria-label = Página anterior
sval-pdf-next =
    .title = Página siguiente
    .aria-label = Página siguiente
sval-pdf-page =
    .title = Número de página
    .aria-label = Número de página
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = de { $count }
sval-pdf-zoom-out =
    .title = Reducir
    .aria-label = Reducir
sval-pdf-zoom-in =
    .title = Aumentar
    .aria-label = Aumentar
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Página { $page } de { $count }
sval-pdf-comment =
    .title = Comentarios
    .aria-label = Comentarios
sval-pdf-signature =
    .title = Agregar una firma
    .aria-label = Agregar una firma
sval-pdf-highlight =
    .title = Resaltar
    .aria-label = Resaltar
sval-pdf-text =
    .title = Agregar texto
    .aria-label = Agregar texto
sval-pdf-draw =
    .title = Dibujar
    .aria-label = Dibujar
sval-pdf-image =
    .title = Agregar una imagen
    .aria-label = Agregar una imagen
sval-pdf-print =
    .title = Imprimir
    .aria-label = Imprimir
sval-pdf-save =
    .title = Guardar
    .aria-label = Guardar
sval-pdf-more =
    .title = Más herramientas de PDF
    .aria-label = Más herramientas de PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automático
sval-pdf-zoom-page-actual = Tamaño real
sval-pdf-zoom-page-fit = Página completa
sval-pdf-zoom-page-width = Ancho de página
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automático
sval-pdf-zoom-item-page-actual =
    .label = Tamaño real
sval-pdf-zoom-item-page-fit =
    .label = Página completa
sval-pdf-zoom-item-page-width =
    .label = Ancho de página
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Comentarios
sval-pdf-item-signature =
    .label = Agregar una firma
sval-pdf-item-highlight =
    .label = Resaltar
sval-pdf-item-text =
    .label = Agregar texto
sval-pdf-item-draw =
    .label = Dibujar
sval-pdf-item-image =
    .label = Agregar una imagen
sval-pdf-item-print =
    .label = Imprimir…
sval-pdf-item-save =
    .label = Guardar…
sval-pdf-item-present =
    .label = Presentar en pantalla completa
sval-pdf-item-first =
    .label = Primera página
sval-pdf-item-last =
    .label = Última página
sval-pdf-item-rotate-right =
    .label = Girar a la derecha
sval-pdf-item-rotate-left =
    .label = Girar a la izquierda
sval-pdf-item-select-text =
    .label = Seleccionar texto
sval-pdf-item-hand =
    .label = Arrastrar para desplazarse
sval-pdf-item-scroll-vertical =
    .label = Desplazarse hacia abajo por las páginas
sval-pdf-item-scroll-horizontal =
    .label = Desplazarse de lado por las páginas
sval-pdf-item-scroll-wrapped =
    .label = Mostrar las páginas en cuadrícula
sval-pdf-item-scroll-page =
    .label = Mostrar una página a la vez
sval-pdf-item-spread-none =
    .label = Páginas individuales
sval-pdf-item-spread-odd =
    .label = Dos páginas lado a lado
sval-pdf-item-spread-even =
    .label = Dos páginas lado a lado después de la primera
sval-pdf-item-properties =
    .label = Propiedades del documento

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Comentarios
sval-pdf-popover-signature =
    .aria-label = Agregar una firma
sval-pdf-popover-highlight =
    .aria-label = Resaltar
sval-pdf-popover-text =
    .aria-label = Agregar texto
sval-pdf-popover-draw =
    .aria-label = Dibujar
sval-pdf-popover-image =
    .aria-label = Agregar una imagen
sval-pdf-option-highlight-color =
    .aria-label = Color de resaltado
sval-pdf-color-yellow =
    .title = Amarillo
    .aria-label = Amarillo
sval-pdf-color-green =
    .title = Verde
    .aria-label = Verde
sval-pdf-color-blue =
    .title = Azul
    .aria-label = Azul
sval-pdf-color-pink =
    .title = Rosa
    .aria-label = Rosa
sval-pdf-color-red =
    .title = Rojo
    .aria-label = Rojo
sval-pdf-option-highlight-thickness = Grosor
sval-pdf-option-show-highlights = Mostrar resaltados
sval-pdf-option-text-color = Color
sval-pdf-option-text-size = Tamaño
sval-pdf-option-draw-color = Color
sval-pdf-option-draw-thickness = Grosor
sval-pdf-option-draw-opacity = Opacidad
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Nueva firma…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Eliminar firma
    .aria-label = Eliminar firma: { $description }
sval-pdf-option-image-new = Elegir una imagen…
sval-pdf-option-no-comments = Aún no hay comentarios. Resalta algo de texto y luego agrega un comentario al resaltado.
