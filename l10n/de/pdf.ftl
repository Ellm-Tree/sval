# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF-Symbolleiste
sval-pdf-sidebar =
    .title = Seiten-Sidebar
    .aria-label = Seiten-Sidebar
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Seiten-Sidebar
    .aria-label = Seiten-Sidebar, mit Dokumentstruktur, Anhängen oder Ebenen
sval-pdf-previous =
    .title = Vorherige Seite
    .aria-label = Vorherige Seite
sval-pdf-next =
    .title = Nächste Seite
    .aria-label = Nächste Seite
sval-pdf-page =
    .title = Seitennummer
    .aria-label = Seitennummer
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = von { $count }
sval-pdf-zoom-out =
    .title = Verkleinern
    .aria-label = Verkleinern
sval-pdf-zoom-in =
    .title = Vergrößern
    .aria-label = Vergrößern
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Seite { $page } von { $count }
sval-pdf-comment =
    .title = Kommentare
    .aria-label = Kommentare
sval-pdf-signature =
    .title = Unterschrift hinzufügen
    .aria-label = Unterschrift hinzufügen
sval-pdf-highlight =
    .title = Hervorheben
    .aria-label = Hervorheben
sval-pdf-text =
    .title = Text hinzufügen
    .aria-label = Text hinzufügen
sval-pdf-draw =
    .title = Zeichnen
    .aria-label = Zeichnen
sval-pdf-image =
    .title = Bild hinzufügen
    .aria-label = Bild hinzufügen
sval-pdf-print =
    .title = Drucken
    .aria-label = Drucken
sval-pdf-save =
    .title = Speichern
    .aria-label = Speichern
sval-pdf-more =
    .title = Weitere PDF-Werkzeuge
    .aria-label = Weitere PDF-Werkzeuge

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatisch
sval-pdf-zoom-page-actual = Tatsächliche Größe
sval-pdf-zoom-page-fit = Ganze Seite
sval-pdf-zoom-page-width = Seitenbreite
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent } %
sval-pdf-zoom-item-auto =
    .label = Automatisch
sval-pdf-zoom-item-page-actual =
    .label = Tatsächliche Größe
sval-pdf-zoom-item-page-fit =
    .label = Ganze Seite
sval-pdf-zoom-item-page-width =
    .label = Seitenbreite
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent } %

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Kommentare
sval-pdf-item-signature =
    .label = Unterschrift hinzufügen
sval-pdf-item-highlight =
    .label = Hervorheben
sval-pdf-item-text =
    .label = Text hinzufügen
sval-pdf-item-draw =
    .label = Zeichnen
sval-pdf-item-image =
    .label = Bild hinzufügen
sval-pdf-item-print =
    .label = Drucken…
sval-pdf-item-save =
    .label = Speichern…
sval-pdf-item-present =
    .label = Im Vollbild präsentieren
sval-pdf-item-first =
    .label = Erste Seite
sval-pdf-item-last =
    .label = Letzte Seite
sval-pdf-item-rotate-right =
    .label = Nach rechts drehen
sval-pdf-item-rotate-left =
    .label = Nach links drehen
sval-pdf-item-select-text =
    .label = Text auswählen
sval-pdf-item-hand =
    .label = Zum Scrollen ziehen
sval-pdf-item-scroll-vertical =
    .label = Seiten untereinander anordnen
sval-pdf-item-scroll-horizontal =
    .label = Seiten nebeneinander anordnen
sval-pdf-item-scroll-wrapped =
    .label = Seiten als Raster anzeigen
sval-pdf-item-scroll-page =
    .label = Jeweils eine Seite anzeigen
sval-pdf-item-spread-none =
    .label = Einzelne Seiten
sval-pdf-item-spread-odd =
    .label = Zwei Seiten nebeneinander
sval-pdf-item-spread-even =
    .label = Zwei Seiten nebeneinander nach der ersten Seite
sval-pdf-item-properties =
    .label = Dokumenteigenschaften

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Kommentare
sval-pdf-popover-signature =
    .aria-label = Unterschrift hinzufügen
sval-pdf-popover-highlight =
    .aria-label = Hervorheben
sval-pdf-popover-text =
    .aria-label = Text hinzufügen
sval-pdf-popover-draw =
    .aria-label = Zeichnen
sval-pdf-popover-image =
    .aria-label = Bild hinzufügen
sval-pdf-option-highlight-color =
    .aria-label = Hervorhebungsfarbe
sval-pdf-color-yellow =
    .title = Gelb
    .aria-label = Gelb
sval-pdf-color-green =
    .title = Grün
    .aria-label = Grün
sval-pdf-color-blue =
    .title = Blau
    .aria-label = Blau
sval-pdf-color-pink =
    .title = Pink
    .aria-label = Pink
sval-pdf-color-red =
    .title = Rot
    .aria-label = Rot
sval-pdf-option-highlight-thickness = Linienstärke
sval-pdf-option-show-highlights = Hervorhebungen anzeigen
sval-pdf-option-text-color = Farbe
sval-pdf-option-text-size = Größe
sval-pdf-option-draw-color = Farbe
sval-pdf-option-draw-thickness = Linienstärke
sval-pdf-option-draw-opacity = Deckkraft
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent } %
sval-pdf-option-signature-new = Neue Unterschrift…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Unterschrift löschen
    .aria-label = Unterschrift löschen: { $description }
sval-pdf-option-image-new = Bild wählen…
sval-pdf-option-no-comments = Noch keine Kommentare. Heben Sie Text hervor und fügen Sie der Hervorhebung dann einen Kommentar hinzu.
