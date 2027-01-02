# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Pasek narzędzi PDF
sval-pdf-sidebar =
    .title = Panel boczny stron
    .aria-label = Panel boczny stron
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Panel boczny stron
    .aria-label = Panel boczny stron, z konspektem, załącznikami lub warstwami
sval-pdf-previous =
    .title = Poprzednia strona
    .aria-label = Poprzednia strona
sval-pdf-next =
    .title = Następna strona
    .aria-label = Następna strona
sval-pdf-page =
    .title = Numer strony
    .aria-label = Numer strony
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = z { $count }
sval-pdf-zoom-out =
    .title = Pomniejsz
    .aria-label = Pomniejsz
sval-pdf-zoom-in =
    .title = Powiększ
    .aria-label = Powiększ
sval-pdf-zoom =
    .title = Powiększenie
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Powiększenie
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Strona { $page } z { $count }
sval-pdf-comment =
    .title = Komentarze
    .aria-label = Komentarze
sval-pdf-signature =
    .title = Dodaj podpis
    .aria-label = Dodaj podpis
sval-pdf-highlight =
    .title = Wyróżnij
    .aria-label = Wyróżnij
sval-pdf-text =
    .title = Dodaj tekst
    .aria-label = Dodaj tekst
sval-pdf-draw =
    .title = Rysuj
    .aria-label = Rysuj
sval-pdf-image =
    .title = Dodaj obraz
    .aria-label = Dodaj obraz
sval-pdf-print =
    .title = Drukuj
    .aria-label = Drukuj
sval-pdf-save =
    .title = Zapisz
    .aria-label = Zapisz
sval-pdf-more =
    .title = Więcej narzędzi PDF
    .aria-label = Więcej narzędzi PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatycznie
sval-pdf-zoom-page-actual = Rozmiar oryginalny
sval-pdf-zoom-page-fit = Cała strona
sval-pdf-zoom-page-width = Szerokość strony
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automatycznie
sval-pdf-zoom-item-page-actual =
    .label = Rozmiar oryginalny
sval-pdf-zoom-item-page-fit =
    .label = Cała strona
sval-pdf-zoom-item-page-width =
    .label = Szerokość strony
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Komentarze
sval-pdf-item-signature =
    .label = Dodaj podpis
sval-pdf-item-highlight =
    .label = Wyróżnij
sval-pdf-item-text =
    .label = Dodaj tekst
sval-pdf-item-draw =
    .label = Rysuj
sval-pdf-item-image =
    .label = Dodaj obraz
sval-pdf-item-print =
    .label = Drukuj…
sval-pdf-item-save =
    .label = Zapisz…
sval-pdf-item-present =
    .label = Prezentuj w trybie pełnoekranowym
sval-pdf-item-first =
    .label = Pierwsza strona
sval-pdf-item-last =
    .label = Ostatnia strona
sval-pdf-item-rotate-right =
    .label = Obróć w prawo
sval-pdf-item-rotate-left =
    .label = Obróć w lewo
sval-pdf-item-select-text =
    .label = Zaznaczaj tekst
sval-pdf-item-hand =
    .label = Przewijaj przeciąganiem
sval-pdf-item-scroll-vertical =
    .label = Przewijaj strony w pionie
sval-pdf-item-scroll-horizontal =
    .label = Przewijaj strony w poziomie
sval-pdf-item-scroll-wrapped =
    .label = Pokazuj strony w siatce
sval-pdf-item-scroll-page =
    .label = Pokazuj po jednej stronie
sval-pdf-item-spread-none =
    .label = Pojedyncze strony
sval-pdf-item-spread-odd =
    .label = Dwie strony obok siebie
sval-pdf-item-spread-even =
    .label = Dwie strony obok siebie po pierwszej stronie
sval-pdf-item-properties =
    .label = Właściwości dokumentu

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Komentarze
sval-pdf-popover-signature =
    .aria-label = Dodaj podpis
sval-pdf-popover-highlight =
    .aria-label = Wyróżnij
sval-pdf-popover-text =
    .aria-label = Dodaj tekst
sval-pdf-popover-draw =
    .aria-label = Rysuj
sval-pdf-popover-image =
    .aria-label = Dodaj obraz
sval-pdf-option-highlight-color =
    .aria-label = Kolor wyróżnienia
sval-pdf-color-yellow =
    .title = Żółty
    .aria-label = Żółty
sval-pdf-color-green =
    .title = Zielony
    .aria-label = Zielony
sval-pdf-color-blue =
    .title = Niebieski
    .aria-label = Niebieski
sval-pdf-color-pink =
    .title = Różowy
    .aria-label = Różowy
sval-pdf-color-red =
    .title = Czerwony
    .aria-label = Czerwony
sval-pdf-option-highlight-thickness = Grubość
sval-pdf-option-show-highlights = Pokazuj wyróżnienia
sval-pdf-option-text-color = Kolor
sval-pdf-option-text-size = Rozmiar
sval-pdf-option-draw-color = Kolor
sval-pdf-option-draw-thickness = Grubość
sval-pdf-option-draw-opacity = Nieprzezroczystość
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Nowy podpis…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Usuń podpis
    .aria-label = Usuń podpis: { $description }
sval-pdf-option-image-new = Wybierz obraz…
sval-pdf-option-no-comments = Nie ma jeszcze komentarzy. Wyróżnij tekst, a potem dodaj komentarz do wyróżnienia.
