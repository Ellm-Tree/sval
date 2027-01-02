# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nouvelle fenêtre Peek
menubar-launcher = Launcher…
menubar-restore-backup = Restaurer les Workspaces depuis une sauvegarde…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Activer Zero-G
menubar-exit-zero-g = Quitter Zero-G
menubar-card = Votre carte { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = W
menubar-new-workspace = Nouveau Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Masquer le panneau Workspace
menubar-show-panel = Afficher le panneau Workspace
menubar-previous-workspace = Workspace précédent
menubar-next-workspace = Workspace suivant
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favoris
menubar-favorites-accesskey = v
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Ajouter aux favoris
menubar-remove-from-favorites = Retirer des favoris
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archives
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Onglet
menubar-tab-accesskey = g
menubar-reopen-last-closed-tab = Rouvrir le dernier onglet fermé
menubar-copy-address = Copier l’adresse
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Copier l’adresse nettoyée
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Créer un Markup
menubar-exit-markup = Quitter Markup
menubar-take-screenshot = Effectuer une capture d’écran
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Extensions
menubar-extensions-accesskey = x
menubar-battery-saver = Économiseur d’énergie
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Documentation de { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Envoyer des commentaires…
menubar-reddit = { -brand-short-name } sur Reddit
menubar-bluesky = { -brand-short-name } sur Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Autres menus

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Barre d’outils
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Extensions épinglées
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Afficher ou masquer les Workspaces
# The mark a private window shows.
toolbar-private-badge = Privée
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Périphériques
toolbar-media = Vidéo et audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Paramètres du site
toolbar-translate = Traduire
toolbar-reader-view = Mode lecture
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Passer en mode lecture
toolbar-reader-view-close = Quitter le mode lecture
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favori
toolbar-favorite-add = Ajouter aux favoris
toolbar-favorite-remove = Retirer des favoris
toolbar-split-view = Vue Split
toolbar-battery-saver = Économiseur d’énergie
toolbar-history = Historique
toolbar-downloads = Téléchargements
toolbar-notices = Avis
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Plus d’outils

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Fenêtre
toolbar-set-navigation = Navigation
toolbar-set-private-window = Fenêtre privée
toolbar-set-privacy = Vie privée et sécurité
toolbar-set-address = Adresse
toolbar-set-site-controls = Contrôles du site
toolbar-set-page = Page
toolbar-set-more-tools = Plus d’outils
toolbar-set-battery-saver = Économiseur d’énergie
toolbar-set-extensions = Extensions
toolbar-set-split-view = Vue Split
toolbar-set-records = Téléchargements et historique

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (uniquement sur les sites web)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript : activé. Cliquez pour désactiver JavaScript sur ce site et actualiser.
       *[off] JavaScript : désactivé. Cliquez pour activer JavaScript sur ce site et actualiser.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript : activé. Cliquez pour désactiver JavaScript sur { $host } et actualiser.
       *[off] JavaScript : désactivé. Cliquez pour activer JavaScript sur { $host } et actualiser.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript : activé sur ce site par votre règle. Cliquez pour désactiver JavaScript et actualiser.
       *[off] JavaScript : désactivé sur ce site par votre règle. Cliquez pour activer JavaScript et actualiser.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript : activé sur { $host } par votre règle. Cliquez pour désactiver JavaScript et actualiser.
       *[off] JavaScript : désactivé sur { $host } par votre règle. Cliquez pour activer JavaScript et actualiser.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript : activé (non modifiable dans une fenêtre privée)
       *[off] JavaScript : désactivé (non modifiable dans une fenêtre privée)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript : activé sur ce site par votre règle (non modifiable dans une fenêtre privée)
       *[off] JavaScript : désactivé sur ce site par votre règle (non modifiable dans une fenêtre privée)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript : activé sur { $host } par votre règle (non modifiable dans une fenêtre privée)
       *[off] JavaScript : désactivé sur { $host } par votre règle (non modifiable dans une fenêtre privée)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Afficher le panneau Workspace
toolbar-show-panel-named = Afficher le panneau Workspace, { $name }
toolbar-devices-in-use = { $devices } en cours d’utilisation. Cliquez pour afficher le panneau Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Caméra
        [microphone] Microphone
        [screen] Écran
        [xr] Casque VR
       *[serial] Périphérique série
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] caméra
        [microphone] microphone
        [screen] écran
        [xr] casque VR
       *[serial] périphérique série
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Panneau Workspace
shortcuts-group-favorites = Favoris
shortcuts-group-pins = Épingles
shortcuts-group-links = Liens

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Afficher ou masquer le panneau Workspace
shortcuts-previous-workspace = Workspace précédent
shortcuts-next-workspace = Workspace suivant
shortcuts-new-workspace = Nouveau Workspace
shortcuts-move-between-areas = Passer de la barre d’adresse au panneau Workspace et à la page
shortcuts-next-row = Ligne suivante
shortcuts-previous-row = Ligne précédente
shortcuts-first-row = Première ligne
shortcuts-last-row = Dernière ligne
shortcuts-extend-down = Étendre la sélection vers le bas
shortcuts-extend-up = Étendre la sélection vers le haut
shortcuts-toggle-selected = Sélectionner ou désélectionner la ligne
shortcuts-clear-selection = Annuler la sélection
shortcuts-go-to-row-by-name = Aller à une ligne par son nom
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Saisissez les premières lettres du nom
shortcuts-open-group = Ouvrir un groupe
shortcuts-close-group = Fermer un groupe, ou aller au groupe de la ligne
shortcuts-activate-row = Afficher l’onglet, ou ouvrir ou fermer le groupe
shortcuts-rename = Renommer
shortcuts-close-row = Fermer l’onglet, ou supprimer le groupe
shortcuts-move-up = Déplacer vers le haut
shortcuts-move-down = Déplacer vers le bas
shortcuts-move-into-group = Déplacer dans le groupe au-dessus
shortcuts-move-out-of-group = Sortir du groupe
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Volet suivant dans un Split
shortcuts-previous-pane = Volet précédent dans un Split
shortcuts-move-pane-left = Déplacer le volet vers la gauche dans le Split
shortcuts-move-pane-right = Déplacer le volet vers la droite dans le Split
shortcuts-row-menu = Ouvrir le menu de la ligne
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Élargir ou rétrécir le panneau Workspace, depuis son bord

## Favorites' shortcuts

shortcuts-favorite-menu = Ouvrir le menu d’un favori, dans le menu Favoris
shortcuts-move-between-favorites = Passer d’un favori à l’autre sur la page d’accueil
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Touches fléchées
shortcuts-move-favorite-left = Déplacer un favori vers la gauche sur la page d’accueil
shortcuts-move-favorite-right = Déplacer un favori vers la droite sur la page d’accueil
shortcuts-add-favorite = Ajouter la page aux favoris
shortcuts-manage-favorites = Gérer les favoris

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Aller à l’épingle { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Ouvrir un lien dans un Quick Peek
shortcuts-toggle-history = Afficher ou masquer l’historique
shortcuts-show-history = Afficher l’historique
shortcuts-full-screen = Plein écran
shortcuts-reader-view = Mode lecture
shortcuts-search-web = Rechercher sur le Web
shortcuts-split-tab = Scinder l’onglet, ou ajouter un volet à son Split
shortcuts-separate-split = Séparer le Split
shortcuts-toggle-markup = Créer ou quitter un Markup
shortcuts-copy-clean-address = Copier l’adresse de la page sans les paramètres de pistage
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } ou { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Annuler
favorites-menu-redo = Rétablir
favorites-menu-open = Ouvrir
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Ouvrir dans
favorites-menu-open-window = Ouvrir dans une nouvelle fenêtre
favorites-menu-open-private = Ouvrir dans une fenêtre privée
# Opens every favorite in a folder.
favorites-menu-open-all = Tout ouvrir
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Épingler
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Déplacer vers les favoris
favorites-menu-pin-here = Épingler à ce Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Afficher dans
favorites-menu-rename = Renommer
favorites-menu-edit-address = Modifier l’adresse
favorites-menu-delete = Supprimer
favorites-menu-cut = Couper
favorites-menu-copy = Copier
favorites-menu-paste = Coller
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Déplacer vers
favorites-menu-move-up = Déplacer vers le haut
favorites-menu-move-down = Déplacer vers le bas
favorites-menu-move-left = Déplacer vers la gauche
favorites-menu-move-right = Déplacer vers la droite
favorites-menu-sort-by-name = Trier par nom
favorites-menu-new-folder = Nouveau dossier
favorites-menu-new-separator = Nouveau séparateur
favorites-menu-export = Exporter…
favorites-menu-manage = Gérer les favoris…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Renommer…
favorites-menu-edit-address-dialog = Modifier l’adresse…
favorites-menu-new-folder-dialog = Nouveau dossier…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Sur cet appareil uniquement
# The folder that holds every favorite.
favorites-menu-root-folder = Favoris
favorites-menu-untitled-folder = Dossier sans nom
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = dans { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Ouvrir { $count } onglet ?
       *[other] Ouvrir { $count } onglets ?
    }
favorites-menu-open-tabs-body = En ouvrir autant à la fois peut ralentir { -brand-short-name }.
favorites-menu-open-tabs-warn = M’avertir quand l’ouverture de plusieurs onglets risque de ralentir { -brand-short-name }
favorites-menu-open-tabs-confirm = Ouvrir les onglets

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Renommer le favori
favorites-menu-rename-folder-title = Renommer le dossier
favorites-menu-rename-pin-title = Renommer l’épingle
favorites-menu-rename-pin-folder-title = Renommer le dossier d’épingles
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Nom
favorites-menu-rename-confirm = Renommer
favorites-menu-edit-address-title = Modifier l’adresse
# The label of the field for a favorite's address.
favorites-menu-address-field = Adresse
favorites-menu-address-invalid = { -brand-short-name } ne peut pas ouvrir cette adresse.
favorites-menu-edit-address-confirm = Enregistrer
favorites-menu-delete-folder-title = Supprimer le dossier « { $name } » ?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Le dossier contient { $count } favori. Annuler, dans ce menu, fait revenir le favori.
       *[other] Le dossier contient { $count } favoris. Annuler, dans ce menu, fait revenir les favoris.
    }
favorites-menu-delete-folder-confirm = Supprimer le dossier
favorites-menu-new-folder-title = Nouveau dossier
favorites-menu-new-pin-folder-title = Créer un dossier d’épingles
favorites-menu-new-folder-confirm = Créer

## Manage Favorites

favorites-menu-editor-empty = Vous n’avez ajouté aucun favori.
favorites-menu-editor-no-matches = Aucun favori ne correspond à votre recherche.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nouveau dossier
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Ouvrir
favorites-menu-editor-key-rename = Renommer
favorites-menu-editor-key-delete = Supprimer
favorites-menu-editor-key-move = Déplacer
favorites-menu-editor-key-undo = Annuler
favorites-menu-editor-key-close = Fermer
# The dialog's title.
favorites-menu-editor-title = Gérer les favoris
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Rechercher dans les favoris
    .aria-label = Rechercher dans les favoris
# The button that makes a folder.
favorites-menu-editor-new-folder = Nouveau dossier
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Nom
favorites-menu-editor-column-address = Adresse
favorites-menu-editor-column-folder = Dossier
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favoris
favorites-menu-editor-done = Terminé

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } favori supprimé
       *[other] { $favorites } favoris supprimés
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } dossier supprimé
       *[other] { $folders } dossiers supprimés
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } séparateur supprimé
       *[other] { $separators } séparateurs supprimés
    }
favorites-menu-editor-deleted-favorite-folder =
    { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favoris
    } et { $folders ->
        [one] { $folders } dossier
       *[other] { $folders } dossiers
    } supprimés
favorites-menu-editor-deleted-favorite-separator =
    { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favoris
    } et { $separators ->
        [one] { $separators } séparateur
       *[other] { $separators } séparateurs
    } supprimés
favorites-menu-editor-deleted-folder-separator =
    { $folders ->
        [one] { $folders } dossier
       *[other] { $folders } dossiers
    } et { $separators ->
        [one] { $separators } séparateur
       *[other] { $separators } séparateurs
    } supprimés
favorites-menu-editor-deleted-favorite-folder-separator =
    { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favoris
    }, { $folders ->
        [one] { $folders } dossier
       *[other] { $folders } dossiers
    } et { $separators ->
        [one] { $separators } séparateur
       *[other] { $separators } séparateurs
    } supprimés

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Activée sur
extensions-menu-enabled-on-site = Activée sur { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Épingler à la barre d’outils
extensions-menu-unpin = Désépingler de la barre d’outils
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Épingler à la barre d’outils
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Épingler à la barre d’outils dans
extensions-menu-select-all = Tout sélectionner
extensions-menu-deselect-all = Tout désélectionner
extensions-menu-view-in-sidebar = Afficher dans le panneau latéral
extensions-menu-manage = Gérer l’extension
extensions-menu-disable = Désactiver l’extension…
extensions-menu-remove = Supprimer l’extension
extensions-menu-disable-title = Désactiver { $name } ?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } quittera le menu des extensions et ne fonctionnera plus sur aucun site. Vous pourrez réactiver { $name } dans Paramètres › Extensions.
extensions-menu-disable-confirm = Désactiver

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Ne peut rien voir ni modifier sur { $site }
extensions-menu-can-one = Peut { $first }
extensions-menu-can-two = Peut { $first } et { $second }
extensions-menu-can-three = Peut { $first }, { $second } et { $third }
extensions-menu-can-four = Peut { $first }, { $second }, { $third } et { $fourth }
extensions-menu-can-pages = lire et modifier les pages du site { $site }
extensions-menu-can-requests = voir toutes les connexions établies par les pages du site { $site }
extensions-menu-can-block = voir et bloquer toutes les connexions établies par les pages du site { $site }
extensions-menu-can-cookies = lire et modifier les cookies du site { $site }
extensions-menu-can-navigation = voir quelles pages du site { $site } vous ouvrez

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Ouvrir le lien dans un Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Ouvrir le lien dans un Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Ouvrir le lien dans le Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Ouvrir le lien dans un onglet isolé
page-menu-add-link-favorite = Ajouter le lien aux favoris
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Créer un Markup
page-menu-exit-markup = Quitter Markup

## The Reload button's menu

page-menu-reload = Actualiser
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Actualisation forcée
page-menu-clear-cache-reload = Vider le cache du site et actualiser

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Peek privé
peek-tag-tooltip = Ce Peek n’est dans aucun Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Ce Peek n’est dans aucun Workspace, et { -brand-short-name } déplace le Peek dans Historique › Onglets archivés si vous n’utilisez pas le Peek pendant { $time }.
peek-tag-private-tooltip = Ce Peek privé se ferme quand vous fermez la fenêtre privée depuis laquelle vous avez ouvert le Peek.
peek-tag-private-tooltip-idle = Ce Peek privé se ferme quand vous fermez la fenêtre privée depuis laquelle vous avez ouvert le Peek, ou si vous n’utilisez pas le Peek pendant { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } semaine
       *[other] { $count } semaines
    }
peek-idle-days =
    { $count ->
        [one] { $count } jour
       *[other] { $count } jours
    }
peek-idle-hours =
    { $count ->
        [one] { $count } heure
       *[other] { $count } heures
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minute
       *[other] { $count } minutes
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeks
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = à l’instant
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Fermer
peek-switcher-close-named = Fermer { $title }
peek-switcher-close-all = Fermer tous les Peeks

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = le Workspace « { $name } »
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace sans nom
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Ouvrir dans { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Ouvrir dans { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Ouvrir dans une fenêtre privée
peek-open-private-label = Ouvrir dans { $name }
peek-open-private-name = Fenêtre privée
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Ouvrir dans un autre Workspace
peek-open-new-window = Ouvrir dans une nouvelle fenêtre ({ $click })
peek-open-in-new-window = Ouvrir dans { $workspace }, dans une nouvelle fenêtre
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Isolé : les sites de ce Workspace ne voient pas les connexions des autres Workspaces
peek-isolated-hint = Isolé. Vous devrez peut-être vous reconnecter.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Cette page ne peut pas s’ouvrir dans { $workspace }
peek-cant-open-body-signed-in = Ce Peek utilise les connexions d’un autre Workspace. La page devrait donc se recharger dans la destination ({ $workspace }), et cette page ne peut pas être chargée de cette façon.
peek-cant-open-body-isolated = La destination ({ $workspace }) est isolée. La page devrait donc s’y recharger, et cette page ne peut pas être chargée de cette façon.
peek-cant-open-body-own-sign-ins = La page de ce Peek a ses propres connexions. La page devrait donc se recharger dans la destination ({ $workspace }), et cette page ne peut pas être chargée de cette façon.
peek-cant-open-confirm = OK
peek-reload-title = Ouvrir dans { $workspace } ?
peek-reload-body-signed-in = Ce Peek utilise les connexions d’un autre Workspace. Cette page se recharge donc avec les connexions de la destination ({ $workspace }), et vous devrez peut-être vous reconnecter. La page perd son historique de navigation et tout ce qui y a été saisi.
peek-reload-body-isolated = La destination ({ $workspace }) est isolée. Cette page se recharge donc avec les connexions de la destination, et vous devrez peut-être vous reconnecter. La page perd son historique de navigation et tout ce qui y a été saisi.
peek-reload-body-own-sign-ins = La page de ce Peek a ses propres connexions. Cette page se recharge donc avec les connexions de la destination ({ $workspace }), et vous devrez peut-être vous reconnecter. La page perd son historique de navigation et tout ce qui y a été saisi.
peek-reload-quiet = Ne plus me rappeler que les liens se rechargent dans les Workspaces isolés
peek-reload-confirm = Ouvrir

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking a ouvert ce lien dans { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Paramètres

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Copier l’adresse
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Ouvrir dans un Split
quick-peek-open-as-tab = Ouvrir dans un onglet
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Fermer le Quick Peek
quick-peek-close-tooltip = Fermer ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Depuis { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Afficher cette page à côté de cet onglet dans un Split
quick-peek-split-join = Ajouter cette page à ce Split
quick-peek-split-full = La vue Split contient { $count } pages au maximum, et ce Split est plein
quick-peek-split-pin = Vous ne pouvez pas créer de Split, car la page depuis laquelle vous avez ouvert ce Quick Peek est une épingle

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Rechercher dans l’historique
# The button that opens the menu of groupings and orders below.
history-group-by = Regrouper par
# The name of the switch between the four lists below.
history-lists-label = Afficher
history-list-all = Tout
history-list-closed = Fermés
history-list-archived = Archivés
# Closed tabs that had text typed into their page.
history-list-drafts = Brouillons
# The name of the switch between the two scopes below.
history-scope-label = Afficher depuis
history-scope-this-workspace = Ce Workspace
history-scope-all-workspaces = Tous les Workspaces
# The list's name.
history-list-label = Historique
# The panel's page's title.
history-panel-title = Historique
history-clear-recent = Supprimer l’historique récent…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Supprimer l’historique récent

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Date
history-group-site = Site
history-group-date-site = Date et site
history-group-none = Aucun
history-sort-recent = Les plus récents
history-sort-visited = Les plus visités

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Brouillon
history-mark-closed = Fermé
history-mark-archived = Archivé
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, restauré
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Workspace supprimé

## The list with nothing to show

history-empty-this-workspace = Aucun historique dans ce Workspace
history-empty-all = Aucun historique
# Nothing matches the search.
history-empty-matches = Aucun résultat
history-empty-archived = Aucun onglet archivé
history-empty-closed = Aucun onglet fermé
history-empty-drafts = Aucun brouillon

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Rouvrir l’onglet
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Copier le texte saisi
history-menu-copy-address = Copier l’adresse
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Copier l’adresse nettoyée
history-menu-delete-closed-tab = Supprimer l’onglet fermé
history-menu-delete-archived-tab = Supprimer l’onglet archivé
history-menu-delete-page = Supprimer la page
history-menu-open-here = Ouvrir dans ce Workspace
history-menu-open-there = Ouvrir dans { $name }
history-menu-open-peek = Ouvrir dans un Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Ouvrir dans un Quick Peek
history-menu-split = Scinder avec cet onglet
history-menu-create-markup = Créer un Markup
history-menu-forget-site = Oublier ce site…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Supprimer l’historique récent
history-clear-data-title = Effacer les données de navigation
history-clear-on-close-title = Effacer à la fermeture de { -brand-short-name }
history-clear-confirm = Effacer
history-clear-on-close-confirm = Enregistrer les modifications
# On the button while the clear runs.
history-clearing = Effacement…
# The name of the menu of time ranges.
history-clear-range-label = Intervalle
history-clear-cancel = Annuler

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = La dernière heure
history-clear-range-two-hours = Les deux dernières heures
history-clear-range-four-hours = Les quatre dernières heures
history-clear-range-today = Depuis { $time }
history-clear-range-everything = Tout

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Historique de navigation et des téléchargements
history-clear-history-note = { -brand-short-name } oublie les sites que vous avez visités et les fichiers que vous avez téléchargés.
history-clear-cookies = Cookies et données de sites
history-clear-cookies-note = Vous êtes déconnecté des sites, et vos paniers d’achat sont vidés.
history-clear-cache = Fichiers et pages mis en cache temporairement
history-clear-cache-note = { -brand-short-name } supprime les copies enregistrées de pages et de fichiers qui aident les sites à se charger plus vite.
history-clear-forms = Informations de formulaire enregistrées
history-clear-forms-note = { -brand-short-name } oublie les noms, les adresses e-mail et tout ce que vous avez saisi dans des formulaires.
history-clear-site-settings = Paramètres de site
history-clear-site-settings-note = { -brand-short-name } rétablit les valeurs par défaut des permissions et des paramètres que vous avez modifiés pour des sites.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } rétablit les valeurs par défaut des permissions et du zoom que vous avez modifiés pour des sites pendant cet intervalle. Vos autres paramètres de site sont conservés, sauf si vous choisissez Tout.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Historique concerné
history-clear-scope-device = L’historique de cet appareil
history-clear-scope-all = L’historique de tous les appareils
history-clear-scope-note = Une partie de l’historique peut rester sur vos autres appareils.
history-clear-everything-warning = { -brand-short-name } efface tout ce que vous avez coché, et cette action est irréversible.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Avis
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Cet appareil ne synchronise pas avec votre autre appareil
notices-pairing-refused = Le code de votre autre appareil n’a pas fonctionné.
notices-pairing-stopped = { -brand-short-name } a arrêté de chercher le code de votre autre appareil.
notices-pairing-enter-code = Saisir à nouveau le code
notices-pairing-dismiss = Plus tard
notices-search-title = Votre moteur de recherche a changé
notices-search-engine-removed = { $oldEngine } n’est plus disponible dans { -brand-short-name }. Vos recherches utilisent désormais { $newEngine }.
notices-search-settings-reset = { -brand-short-name } n’a pas pu lire vos paramètres de recherche. Vos recherches utilisent désormais { $newEngine }.
notices-search-settings = Paramètres de recherche
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Fermez l’autre copie de { -brand-short-name } pour terminer la mise à jour.
notices-update-other-copy-restart = Mettre à jour et redémarrer quand même
notices-update-other-copy-dismiss = Plus tard
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Épingler à la barre d’outils

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Historique
sidebar-markup-notes = Notes Markup
sidebar-close = Fermer le panneau latéral
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Redimensionner le panneau latéral

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Annuler
# The button that closes the message.
undo-dismiss = Fermer
