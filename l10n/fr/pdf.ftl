# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Barre d’outils PDF
sval-pdf-sidebar =
    .title = Panneau latéral des pages
    .aria-label = Panneau latéral des pages
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Panneau latéral des pages
    .aria-label = Panneau latéral des pages, avec des signets, des pièces jointes ou des calques
sval-pdf-previous =
    .title = Page précédente
    .aria-label = Page précédente
sval-pdf-next =
    .title = Page suivante
    .aria-label = Page suivante
sval-pdf-page =
    .title = Numéro de page
    .aria-label = Numéro de page
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = sur { $count }
sval-pdf-zoom-out =
    .title = Zoom arrière
    .aria-label = Zoom arrière
sval-pdf-zoom-in =
    .title = Zoom avant
    .aria-label = Zoom avant
sval-pdf-zoom =
    .title = Zoom
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Zoom
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Page { $page } sur { $count }
sval-pdf-comment =
    .title = Commentaires
    .aria-label = Commentaires
sval-pdf-signature =
    .title = Ajouter une signature
    .aria-label = Ajouter une signature
sval-pdf-highlight =
    .title = Surligner
    .aria-label = Surligner
sval-pdf-text =
    .title = Ajouter du texte
    .aria-label = Ajouter du texte
sval-pdf-draw =
    .title = Dessiner
    .aria-label = Dessiner
sval-pdf-image =
    .title = Ajouter une image
    .aria-label = Ajouter une image
sval-pdf-print =
    .title = Imprimer
    .aria-label = Imprimer
sval-pdf-save =
    .title = Enregistrer
    .aria-label = Enregistrer
sval-pdf-more =
    .title = Plus d’outils PDF
    .aria-label = Plus d’outils PDF

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Automatique
sval-pdf-zoom-page-actual = Taille réelle
sval-pdf-zoom-page-fit = Page entière
sval-pdf-zoom-page-width = Largeur de la page
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent } %
sval-pdf-zoom-item-auto =
    .label = Automatique
sval-pdf-zoom-item-page-actual =
    .label = Taille réelle
sval-pdf-zoom-item-page-fit =
    .label = Page entière
sval-pdf-zoom-item-page-width =
    .label = Largeur de la page
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent } %

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Commentaires
sval-pdf-item-signature =
    .label = Ajouter une signature
sval-pdf-item-highlight =
    .label = Surligner
sval-pdf-item-text =
    .label = Ajouter du texte
sval-pdf-item-draw =
    .label = Dessiner
sval-pdf-item-image =
    .label = Ajouter une image
sval-pdf-item-print =
    .label = Imprimer…
sval-pdf-item-save =
    .label = Enregistrer…
sval-pdf-item-present =
    .label = Présenter en plein écran
sval-pdf-item-first =
    .label = Première page
sval-pdf-item-last =
    .label = Dernière page
sval-pdf-item-rotate-right =
    .label = Faire pivoter vers la droite
sval-pdf-item-rotate-left =
    .label = Faire pivoter vers la gauche
sval-pdf-item-select-text =
    .label = Sélectionner du texte
sval-pdf-item-hand =
    .label = Faire glisser pour défiler
sval-pdf-item-scroll-vertical =
    .label = Faire défiler les pages vers le bas
sval-pdf-item-scroll-horizontal =
    .label = Faire défiler les pages sur le côté
sval-pdf-item-scroll-wrapped =
    .label = Afficher les pages en grille
sval-pdf-item-scroll-page =
    .label = Afficher une page à la fois
sval-pdf-item-spread-none =
    .label = Pages seules
sval-pdf-item-spread-odd =
    .label = Deux pages côte à côte
sval-pdf-item-spread-even =
    .label = Deux pages côte à côte après la première page
sval-pdf-item-properties =
    .label = Propriétés du document

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Commentaires
sval-pdf-popover-signature =
    .aria-label = Ajouter une signature
sval-pdf-popover-highlight =
    .aria-label = Surligner
sval-pdf-popover-text =
    .aria-label = Ajouter du texte
sval-pdf-popover-draw =
    .aria-label = Dessiner
sval-pdf-popover-image =
    .aria-label = Ajouter une image
sval-pdf-option-highlight-color =
    .aria-label = Couleur de surlignage
sval-pdf-color-yellow =
    .title = Jaune
    .aria-label = Jaune
sval-pdf-color-green =
    .title = Vert
    .aria-label = Vert
sval-pdf-color-blue =
    .title = Bleu
    .aria-label = Bleu
sval-pdf-color-pink =
    .title = Rose
    .aria-label = Rose
sval-pdf-color-red =
    .title = Rouge
    .aria-label = Rouge
sval-pdf-option-highlight-thickness = Épaisseur
sval-pdf-option-show-highlights = Afficher les surlignages
sval-pdf-option-text-color = Couleur
sval-pdf-option-text-size = Taille
sval-pdf-option-draw-color = Couleur
sval-pdf-option-draw-thickness = Épaisseur
sval-pdf-option-draw-opacity = Opacité
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent } %
sval-pdf-option-signature-new = Nouvelle signature…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Supprimer la signature
    .aria-label = Supprimer la signature : { $description }
sval-pdf-option-image-new = Choisir une image…
sval-pdf-option-no-comments = Aucun commentaire pour l’instant. Surlignez du texte, puis ajoutez un commentaire au surlignage.
