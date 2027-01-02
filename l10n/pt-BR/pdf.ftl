# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Barra de ferramentas do PDF
sval-pdf-sidebar =
    .title = Painel lateral de páginas
    .aria-label = Painel lateral de páginas
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Painel lateral de páginas
    .aria-label = Painel lateral de páginas, com estrutura, anexos ou camadas
sval-pdf-previous =
    .title = Página anterior
    .aria-label = Página anterior
sval-pdf-next =
    .title = Próxima página
    .aria-label = Próxima página
sval-pdf-page =
    .title = Número da página
    .aria-label = Número da página
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = de { $count }
sval-pdf-zoom-out =
    .title = Reduzir
    .aria-label = Reduzir
sval-pdf-zoom-in =
    .title = Ampliar
    .aria-label = Ampliar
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
    .title = Comentários
    .aria-label = Comentários
sval-pdf-signature =
    .title = Adicionar assinatura
    .aria-label = Adicionar assinatura
sval-pdf-highlight =
    .title = Destacar
    .aria-label = Destacar
sval-pdf-text =
    .title = Adicionar texto
    .aria-label = Adicionar texto
sval-pdf-draw =
    .title = Desenhar
    .aria-label = Desenhar
sval-pdf-image =
    .title = Adicionar imagem
    .aria-label = Adicionar imagem
sval-pdf-print =
    .title = Imprimir
    .aria-label = Imprimir
sval-pdf-save =
    .title = Salvar
    .aria-label = Salvar
sval-pdf-more =
    .title = Mais ferramentas de PDF
    .aria-label = Mais ferramentas de PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automático
sval-pdf-zoom-page-actual = Tamanho real
sval-pdf-zoom-page-fit = Página inteira
sval-pdf-zoom-page-width = Largura da página
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Automático
sval-pdf-zoom-item-page-actual =
    .label = Tamanho real
sval-pdf-zoom-item-page-fit =
    .label = Página inteira
sval-pdf-zoom-item-page-width =
    .label = Largura da página
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Comentários
sval-pdf-item-signature =
    .label = Adicionar assinatura
sval-pdf-item-highlight =
    .label = Destacar
sval-pdf-item-text =
    .label = Adicionar texto
sval-pdf-item-draw =
    .label = Desenhar
sval-pdf-item-image =
    .label = Adicionar imagem
sval-pdf-item-print =
    .label = Imprimir…
sval-pdf-item-save =
    .label = Salvar…
sval-pdf-item-present =
    .label = Apresentar em tela inteira
sval-pdf-item-first =
    .label = Primeira página
sval-pdf-item-last =
    .label = Última página
sval-pdf-item-rotate-right =
    .label = Girar para a direita
sval-pdf-item-rotate-left =
    .label = Girar para a esquerda
sval-pdf-item-select-text =
    .label = Selecionar texto
sval-pdf-item-hand =
    .label = Arrastar para rolar
sval-pdf-item-scroll-vertical =
    .label = Rolar as páginas para baixo
sval-pdf-item-scroll-horizontal =
    .label = Rolar as páginas para o lado
sval-pdf-item-scroll-wrapped =
    .label = Mostrar páginas em grade
sval-pdf-item-scroll-page =
    .label = Mostrar uma página por vez
sval-pdf-item-spread-none =
    .label = Páginas individuais
sval-pdf-item-spread-odd =
    .label = Duas páginas lado a lado
sval-pdf-item-spread-even =
    .label = Duas páginas lado a lado depois da primeira
sval-pdf-item-properties =
    .label = Propriedades do documento

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Comentários
sval-pdf-popover-signature =
    .aria-label = Adicionar assinatura
sval-pdf-popover-highlight =
    .aria-label = Destacar
sval-pdf-popover-text =
    .aria-label = Adicionar texto
sval-pdf-popover-draw =
    .aria-label = Desenhar
sval-pdf-popover-image =
    .aria-label = Adicionar imagem
sval-pdf-option-highlight-color =
    .aria-label = Cor do destaque
sval-pdf-color-yellow =
    .title = Amarelo
    .aria-label = Amarelo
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
    .title = Vermelho
    .aria-label = Vermelho
sval-pdf-option-highlight-thickness = Espessura
sval-pdf-option-show-highlights = Mostrar destaques
sval-pdf-option-text-color = Cor
sval-pdf-option-text-size = Tamanho
sval-pdf-option-draw-color = Cor
sval-pdf-option-draw-thickness = Espessura
sval-pdf-option-draw-opacity = Opacidade
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Nova assinatura…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Excluir assinatura
    .aria-label = Excluir assinatura: { $description }
sval-pdf-option-image-new = Escolher uma imagem…
sval-pdf-option-no-comments = Ainda não há comentários. Destaque um trecho de texto e adicione um comentário ao destaque.
