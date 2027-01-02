# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Espace
keys-name-menu = Touche Menu
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Afficher ou masquer les Workspaces
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-clic
       *[other] { $held }clic
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Retirer de ce site…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Rouge
color-name-orange = Orange
color-name-yellow = Jaune
color-name-green = Vert
color-name-cyan = Cyan
color-name-blue = Bleu
color-name-purple = Violet
color-name-pink = Rose
color-name-gray = Gris
color-name-black = Noir
color-name-custom = Couleur personnalisée

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = rouge
color-in-sentence-orange = orange
color-in-sentence-yellow = jaune
color-in-sentence-green = vert
color-in-sentence-cyan = cyan
color-in-sentence-blue = bleu
color-in-sentence-purple = violet
color-in-sentence-pink = rose
color-in-sentence-gray = gris
color-in-sentence-black = noir
color-in-sentence-custom = couleur personnalisée

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Par défaut
emoji-tone-default-label = Teint par défaut
emoji-tone-light = Clair
emoji-tone-light-label = Peau claire
emoji-tone-medium-light = Moyennement clair
emoji-tone-medium-light-label = Peau moyennement claire
emoji-tone-medium = Moyen
emoji-tone-medium-label = Peau légèrement mate
emoji-tone-medium-dark = Mat
emoji-tone-medium-dark-label = Peau mate
emoji-tone-dark = Foncé
emoji-tone-dark-label = Peau foncée

## The emoji picker's groups, as headings

emoji-group-smileys = Émoticônes et émotions
emoji-group-people = Personnes et corps
emoji-group-animals = Animaux et nature
emoji-group-food = Nourriture et boissons
emoji-group-travel = Voyages et lieux
emoji-group-activities = Activités
emoji-group-objects = Objets
emoji-group-symbols = Symboles
emoji-group-flags = Drapeaux

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Émojis
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Émojis
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Rechercher un émoji
    .aria-label = Rechercher un émoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Teint de peau
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Émojis
# Shown when a search finds no emoji.
emoji-no-match = Aucun émoji ne correspond.
# The button that removes the chosen emoji.
emoji-remove = Aucun émoji
emoji-cancel = Annuler

## The dialog that picks one item of a long list

list-picker-cancel = Annuler

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } ne peut pas enregistrer vos modifications
critical-save-warning = { -brand-short-name } ne conservera pas les modifications que vous faites.
critical-save-try-again = Réessayer
critical-open-title = { -brand-short-name } ne peut pas ouvrir vos Workspaces
critical-open-restart = Redémarrer
critical-open-restore = Restaurer depuis une sauvegarde…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } n’a pas pu restaurer les données de synchronisation d’avant la mise à jour
critical-restore-before-update-body = { -brand-short-name } continue de synchroniser avec vos données d’après la mise à jour.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Enregistrer les performances
profiler-save = Sauvegarder l’enregistrement des performances

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Copier l’adresse
launcher-copies-label = Copier
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Afficher l’adresse
search-flip-show-search = Afficher la recherche
# The button beside a page's address that opens the site's protections.
page-address-privacy = Vie privée et sécurité

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Votre carte { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, premier jour
card-label-years = { $years ->
    [one] { $name }, { $years } an
   *[other] { $name }, { $years } ans
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } an sur Arc
   *[other] { $name }, { $years } ans sur Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } an, dont { $arcYears } sur Arc
   *[other] { $name }, { $years } ans, dont { $arcYears } sur Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Une partie de l’historique de ce site peut rester sur vos autres appareils.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } : position { $position } sur { $count }
# The same, for a row with no name.
elements-list-item-moved = Élément déplacé en position { $position } sur { $count }
# The tooltip of a row's grip.
elements-list-grip = Faites glisser pour déplacer, ou atteignez cette poignée avec Tab puis appuyez sur la flèche haut ou bas
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Choisissez l’une de ces options.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Effacer la recherche

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Retour à { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Déplacé en position { $position } sur { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Nouvel onglet
home-private-title = Nouvel onglet privé
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, fenêtre privée
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Rechercher
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Valider
# The name of the row of pins.
home-favorites-row =
    .aria-label = Épingles
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Les épingles de ce Workspace s’affichent ici.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Tout ouvrir
home-favorites-folder-empty = Ce dossier est vide.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Afficher les épingles
home-private-note = Fenêtre privée. { -brand-short-name } ne conserve aucun historique, et ne mémorise ni ne synchronise aucun onglet de cette fenêtre. Les cookies et les données de sites sont conservés jusqu’à la fermeture de la fenêtre privée.
