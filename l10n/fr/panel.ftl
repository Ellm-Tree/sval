# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nouvel onglet
panel-new-group-button = Nouveau groupe
panel-favorites-button = Favoris
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Gérer les favoris…
panel-feedback-button = Envoyer des commentaires
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Redimensionner le panneau
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Onglets dans { $name }
panel-tree-label-no-workspace = Onglets

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace sans nom
panel-untitled-group = Groupe sans nom
# The name of a tab that shows a blank page.
panel-new-tab-name = Nouvel onglet

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Pas encore de Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Isolé
panel-switcher-label = Workspace actuel : { $name }
panel-switcher-label-agent = Workspace actuel : { $name }, contrôlé par { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Isolé : les sites de ce Workspace ne voient pas les connexions des autres Workspaces
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace d’agent
panel-workspace-elsewhere = Une autre fenêtre affiche ce Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } onglet
       *[other] { $count } onglets
    }
panel-workspaces-agents-caption = Workspaces d’agents
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspaces des appareils
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = à l’instant
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Nouveau Workspace…
panel-workspace-open-in-new-window = Ouvrir dans une nouvelle fenêtre
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } ou { $click }
panel-workspace-stop-agent = Arrêter l’agent
panel-workspace-resume-agent = Relancer l’agent
panel-workspace-permissions = Permissions…
panel-workspace-agent-permissions = Permissions de { $agent }…
panel-workspace-edit = Modifier…
panel-workspace-isolate = Isoler le Workspace…
panel-workspace-share = Ne plus isoler le Workspace…
panel-workspace-delete = Supprimer le Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = Nouveau Workspace…
panel-strip-show = Afficher le bandeau
panel-strip-hide = Masquer le bandeau
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Afficher le nom de chaque Workspace
panel-strip-names-none = Masquer les noms des Workspaces
# A submenu that holds the two entries below.
panel-strip-names-show = Afficher les noms des Workspaces
panel-strip-names-show-all = Sur chaque Workspace
panel-strip-names-show-current = Sur le Workspace actuel

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Actualiser
panel-row-show-hidden = Afficher les éléments masqués
panel-row-open-feed-site = Ouvrir le site web
panel-row-back-to-item = Aller à la page d’origine
panel-row-open-in-new-tab = Ouvrir dans un nouvel onglet
panel-row-mark-unread = Marquer comme non lu
panel-row-add-tab = Nouvel onglet
panel-row-add-group = Nouveau groupe
panel-row-rename = Renommer
# Removes the name the user gave a tab.
panel-row-clear-label = Retirer le nom
panel-row-edit = Modifier…
panel-row-duplicate = Dupliquer
panel-row-copy-markdown-link = Copier le lien Markdown
panel-row-copy-clean-address = Copier l’adresse nettoyée
panel-row-pin = Épingler
panel-row-pin-here = Épingler à ce Workspace
panel-row-favorite-add = Ajouter aux favoris
panel-row-favorite-remove = Retirer des favoris
panel-row-move-group-to-favorites = Déplacer le groupe vers les favoris
panel-row-move-before = Déplacer vers le haut
panel-row-move-after = Déplacer vers le bas
# A submenu that lists groups.
panel-row-move-to-group = Déplacer vers le groupe
# In the Move to Group submenu: out of every group.
panel-row-no-group = Aucun groupe
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Nouveau groupe…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = dans { $name }
panel-row-group-selection = Nouveau groupe avec la sélection
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Déplacer vers le Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Déplacer vers un Peek
panel-row-create-split = Créer un Split…
# A submenu that lists splits.
panel-row-add-to-split = Ajouter au Split
panel-row-add-tab-to-split = Ajouter un onglet au Split…
# Takes a split apart into tabs.
panel-row-separate = Séparer
panel-row-move-pane-left = Déplacer le volet vers la gauche
panel-row-move-pane-right = Déplacer le volet vers la droite
panel-row-rename-split = Renommer le Split…
panel-row-unload = Mettre en veille
panel-row-keep-loaded = Garder éveillé
panel-row-never-archive = Ne jamais archiver
panel-row-isolate-tab = Isoler l’onglet…
panel-row-share-tab = Ne plus isoler l’onglet…
panel-row-archive-tab = Archiver l’onglet
panel-row-archive-split = Archiver le Split
panel-row-archive-tabs = Archiver les onglets
panel-row-close = Fermer
# Closes every page of a split.
panel-row-close-all = Tout fermer
# Closes both pages of a split of two.
panel-row-close-both = Fermer les deux
panel-row-reopen-tab = Rouvrir le dernier onglet fermé
panel-row-delete-group = Supprimer le groupe…
panel-row-delete-workspace = Supprimer le Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Dupliquer l’onglet
panel-tab-menu-rename = Renommer l’onglet…
panel-tab-menu-clear-label = Retirer le nom de l’onglet
panel-tab-menu-pin = Épingler l’onglet
panel-tab-menu-move-pin-to-favorites = Déplacer l’épingle vers les favoris
panel-tab-menu-unpin = Désépingler
panel-tab-menu-pin-here = Épingler l’onglet à ce Workspace
panel-tab-menu-move-before = Déplacer l’onglet vers le haut
panel-tab-menu-move-after = Déplacer l’onglet vers le bas
panel-tab-menu-unload = Mettre l’onglet en veille
panel-tab-menu-keep-loaded = Garder l’onglet éveillé

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Actualiser
panel-row-back-to-item-tooltip = Aller à la page d’origine
panel-row-new-tab-tooltip = Nouvel onglet
panel-row-close-tab-tooltip = Fermer l’onglet ({ $shortcut })
panel-row-isolated-tooltip = Isolé : les sites de cet onglet ne voient pas vos autres connexions
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Impossible à ouvrir sur cet appareil
panel-row-described-not-loaded = non chargé
panel-row-described-isolated = isolé
panel-row-described-unread = non lu
panel-row-described-you-control = vous contrôlez ce Workspace
panel-row-described-agent-controls = contrôlé par { $agent }
panel-row-described-feed = flux Satellite
panel-row-described-group = groupe
panel-row-described-unread-count =
    { $count ->
        [one] { $count } non lu
       *[other] { $count } non lus
    }
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } onglet
       *[other] { $count } onglets
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = seul l’onglet sélectionné est affiché
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Vue Split : { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Choisissez une page
panel-split-pane-choose-tooltip = Nouveau volet : choisissez une page

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Déconnecté
panel-feed-offline = Connexion impossible
panel-feed-service-error = Erreur du service
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = déconnecté
panel-feed-offline-described = connexion impossible
panel-feed-service-error-described = erreur du service
panel-feed-sign-in = Se connecter
panel-feed-try-again = Réessayer
panel-feed-updated = Mis à jour { $ago }.
panel-feed-updated-just-now = Mis à jour il y a moins d’une minute.
panel-feed-site-sign-in = Connectez-vous à ce site web pour ouvrir ses éléments.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Aucun article
# Any other feed with no items.
panel-feed-empty = Tout est à jour

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Nouveau groupe
panel-drop-create-split = Créer un Split
panel-drop-join-split = Rejoindre le Split
panel-drop-merge-splits = Fusionner les Splits
# The split under the pointer is full.
panel-drop-split-full = { $count } pages max.
panel-drag-tab-count =
    { $count ->
        [one] { $count } onglet
       *[other] { $count } onglets
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Mettre le média en pause
panel-media-play = Lire le média
panel-media-mute = Couper le son
panel-media-unmute = Réactiver le son
panel-media-pause-named = Mettre en pause { $name }
panel-media-play-named = Lire { $name }
panel-media-mute-named = Couper le son de { $name }
panel-media-unmute-named = Réactiver le son de { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = et { $count } de plus
# The card's name.
panel-media-card-label = Lecture en cours
panel-media-go-to-tab = Aller à l’onglet
panel-media-go-to-tab-named = Aller à l’onglet : { $name }, { $place }
panel-media-in-workspace = Dans { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Position
panel-media-position-value = { $position } sur { $length }
panel-media-picture-in-picture = Regarder en mode incrustation vidéo
panel-media-toggle-pause = Pause
panel-media-toggle-play = Lire
panel-media-previous = Piste précédente
panel-media-next = Piste suivante
panel-media-stop = Arrêter

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Épingles
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Déposez pour épingler
panel-pins-untitled = Épingle sans nom
# The name a new pin folder starts with.
panel-pins-untitled-folder = Dossier d’épingles sans nom
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } épingle de plus
       *[other] { $count } épingles de plus
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Retour à { $name }
panel-pins-back-to-saved-page = Revenir à la page enregistrée
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = isolée
panel-pins-described-isolated = { $description }, isolée
panel-pins-new-folder = Nouveau dossier d’épingles…
panel-pins-menu-reset = Revenir à la page enregistrée
panel-pins-menu-save-current = Enregistrer la page actuelle dans cette épingle
panel-pins-menu-rename = Renommer…
panel-pins-menu-edit-address = Modifier l’adresse…
panel-pins-menu-duplicate = Dupliquer
panel-pins-menu-copy-markdown-link = Copier le lien Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Afficher l’épingle dans
panel-pins-show-folder-in = Afficher le dossier dans
panel-pins-show-in-all = Tout sélectionner
panel-pins-show-in-none = Tout désélectionner
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Déplacer vers le dossier d’épingles
panel-pins-menu-unload = Mettre en veille
panel-pins-menu-keep-loaded = Garder éveillé
panel-pins-menu-close-page = Fermer la page (garder l’épingle)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Déplacer le contenu vers la rangée
panel-pins-menu-unpin = Désépingler
panel-pins-menu-move-to-favorites = Déplacer vers les favoris
panel-pins-menu-delete = Supprimer
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Créer un dossier d’épingles
panel-pins-create-folder-name = Nom
panel-pins-create-folder-confirm = Créer
# The three below are shown with an Undo button.
panel-pins-deleted = Épingle « { $name } » supprimée
panel-pins-moved-to-favorites = Épingle « { $name } » déplacée vers les favoris
panel-pins-unpinned = « { $name } » désépinglé

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Onglets récents dans { $workspace }
panel-tab-switcher-heading-no-workspace = Onglets récents
panel-tab-switcher-next = Suivant
panel-tab-switcher-previous = Précédent
panel-tab-switcher-browse = Parcourir
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Relâcher { $key } Basculer
panel-tab-switcher-switch = Basculer
panel-tab-switcher-cancel = Annuler
panel-tab-switcher-close-tab = Fermer l’onglet
panel-tab-switcher-close-both = Fermer les deux
panel-tab-switcher-close-all = Tout fermer
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Épingle

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } onglet fermé
       *[other] { $count } onglets fermés
    }
panel-undo-closed-isolated-tab = Onglet isolé fermé
panel-undo-closed-typed-page = Page contenant du texte saisi fermée
panel-undo-closed-split = Split fermé
panel-undo-deleted-group = Groupe « { $name } » supprimé
panel-undo-moved-group-to-favorites = Groupe « { $name } » déplacé vers les favoris
panel-undo-pinned-group = Groupe « { $name } » épinglé
panel-undo-deleted-workspace = Workspace « { $name } » supprimé

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Renommer le Workspace
panel-rename-title-group = Renommer le groupe
panel-rename-tab-title = Renommer l’onglet
panel-rename-tab-body = Un onglet sans nom affiche le titre de sa page.
panel-rename-split-title = Renommer le Split
panel-rename-split-body = Un Split sans nom affiche les titres de ses pages.
# The label of a name's text field.
panel-name-field = Nom
panel-rename-confirm = Renommer

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Nouveau Workspace
panel-new-group-title = Nouveau groupe
panel-new-feed-title = Nouveau flux Satellite
panel-edit-title-workspace = Modifier le Workspace
panel-edit-title-group = Modifier le groupe
panel-edit-title-tab = Modifier l’onglet
panel-edit-feed-title = Modifier le flux Satellite
panel-container-create = Créer
panel-container-save = Enregistrer
panel-container-cancel = Annuler
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Isoler ce Workspace
panel-form-isolate-note = Les sites de ce Workspace ont leurs propres connexions et ne voient pas vos connexions des autres Workspaces.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Archiver les onglets inactifs
panel-form-emoji = Émoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Ajouter…
panel-form-name-empty = Le nom ne peut pas être vide.
panel-edit-agent-color-locked = Les Workspaces d’agents gardent leur propre couleur.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Par défaut ({ $choice })
panel-form-colors-overridden = { $extension } remplace ces couleurs. La transparence s’applique toujours.
panel-form-color-overridden = { $extension } remplace cette couleur.
panel-form-look-not-saved = Impossible d’enregistrer la couleur ou l’émoji.
panel-form-not-saved = Impossible d’enregistrer vos modifications.
panel-delete-workspace-confirm = Supprimer le Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Couleur
panel-color-default = Couleur par défaut de { -brand-short-name }
panel-color-custom = Couleur personnalisée
panel-color-white = Blanc
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, sombre
panel-color-preset-light = { $color }, clair
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Teinte et intensité
panel-color-wheel-value = teinte { $hue }°, intensité { $intensity } %
# The name of the ring that turns a gradient.
panel-color-angle-label = Angle du dégradé
panel-color-gradient = Dégradé
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Début
panel-color-end = Fin
panel-color-start-label = Couleur de début
panel-color-end-label = Couleur de fin
panel-color-add-end = Ajouter une couleur de fin
panel-color-remove-end = Retirer la couleur de fin
# A slider that makes the color lighter or darker.
panel-color-shade = Nuance
# The Shade slider's value.
panel-color-shade-dark = Sombre { $percent } %
panel-color-shade-light = Clair { $percent } %
panel-color-transparency = Transparence
# The Transparency slider's value.
panel-color-transparency-value = { $percent } %
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Partir de votre thème Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Modifier dans les paramètres

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } n’est pas encore prêt. Le dossier n’a pas changé.
panel-folder-key-not-saved = { -brand-short-name } n’a pas pu enregistrer de clé de synchronisation sur cet appareil. Le dossier de synchronisation n’a pas changé.
panel-folder-key-found = { -brand-short-name } a retrouvé votre clé de synchronisation d’une installation précédente. Vos Workspaces sont à nouveau synchronisés.
panel-folder-not-found = { -brand-short-name } ne trouve pas le dossier. Si le dossier se trouve sur un lecteur, connectez le lecteur.
panel-folder-not-reached = { -brand-short-name } ne peut pas accéder au dossier. { -brand-short-name } synchronisera dès que le dossier sera accessible.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Repartir de zéro avec une nouvelle clé de synchronisation ?
panel-start-over-body = { -brand-short-name } crée une nouvelle clé de synchronisation pour cet appareil. Les autres appareils arrêtent de synchroniser jusqu’à ce que vous ajoutiez à nouveau chacun d’eux. Si cet appareil a encore l’ancienne clé de synchronisation, { -brand-short-name } supprime du dossier de synchronisation les fichiers de l’ancienne clé.
panel-start-over-confirm = Repartir de zéro
panel-restore-not-a-key = Ce texte n’est pas une clé de secours. Vérifiez la clé de secours.
panel-restore-no-folder = Choisissez d’abord le dossier de synchronisation.
panel-restore-unreachable = { -brand-short-name } ne peut pas accéder au dossier de synchronisation. Réessayez quand le dossier de synchronisation sera accessible.
panel-restore-mismatch = La clé de secours ne correspond pas aux Workspaces du dossier de synchronisation.
panel-restore-done = Vos Workspaces sont restaurés et synchronisés.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Un agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Supprimer le Workspace « { $name } » ?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] L’onglet que contient le Workspace sera fermé aussi.
       *[other] Les { $count } onglets que contient le Workspace seront fermés aussi.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Le groupe que contient le Workspace sera fermé aussi.
       *[other] Les { $count } groupes que contient le Workspace seront fermés aussi.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Isoler le Workspace « { $name } » ?
panel-isolate-workspace-body = Les sites du Workspace ne verront pas vos connexions des autres Workspaces. Tous les onglets du Workspace sont actualisés, et vous devrez vous reconnecter aux sites que vous utilisez ici.
panel-isolate-workspace-confirm = Isoler le Workspace
panel-share-workspace-title = Ne plus isoler le Workspace « { $name } » ?
panel-share-workspace-body = Les onglets du Workspace partageront les connexions de vos autres Workspaces. Tous les onglets du Workspace sont actualisés, et les connexions et données de sites conservées uniquement ici sont supprimées.
panel-share-workspace-confirm = Ne plus isoler
panel-isolate-tab-title = Isoler cet onglet ?
panel-isolate-tab-body = Un onglet isolé garde ses connexions à part du Workspace.
panel-isolate-tab-confirm = Isoler
# The name of the three choices below.
panel-isolate-tab-sign-ins = Connexions sur { $site }
panel-isolate-tab-sign-ins-move = Déplacer les connexions sur { $site } vers l’onglet
panel-isolate-tab-sign-ins-copy = Copier les connexions sur { $site } dans l’onglet
panel-isolate-tab-sign-ins-signed-out = Commencer déconnecté de { $site }
panel-share-tab-title = Ne plus isoler cet onglet ?
panel-share-tab-body = L’onglet est actualisé avec les connexions de votre Workspace, et { -brand-short-name } supprime les connexions et les données de sites propres à l’onglet.
panel-share-tab-confirm = Ne plus isoler

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Déplacer cet onglet vers « { $name } » ?
       *[other] Déplacer { $count } onglets vers « { $name } » ?
    }
panel-move-across-confirm =
    { $count ->
        [one] Déplacer
       *[other] Déplacer les onglets
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] « { $name } » est un Workspace isolé, où les sites ne voient pas les connexions de vos autres Workspaces. L’onglet est actualisé dans « { $name } », et vous devrez peut-être vous reconnecter.
       *[other] « { $name } » est un Workspace isolé, où les sites ne voient pas les connexions de vos autres Workspaces. Les onglets sont actualisés dans « { $name } », et vous devrez peut-être vous reconnecter.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Cet onglet quitte un Workspace isolé et est actualisé dans « { $name } » avec vos connexions. Vous devrez peut-être vous reconnecter.
       *[other] Les { $count } onglets quittent un Workspace isolé et sont actualisés dans « { $name } » avec vos connexions. Vous devrez peut-être vous reconnecter.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Cet onglet est actualisé dans « { $name } », qui a des connexions distinctes. Vous devrez peut-être vous reconnecter.
       *[other] Les { $count } onglets sont actualisés dans « { $name } », qui a des connexions distinctes. Vous devrez peut-être vous reconnecter.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Confier cet onglet à { $agent } ?
       *[other] Confier { $count } onglets à { $agent } ?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } peut lire l’onglet et y agir.
       *[other] { $agent } peut lire les onglets et y agir.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] L’onglet garde vos connexions : { $agent } peut donc les utiliser.
       *[other] Les onglets gardent vos connexions : { $agent } peut donc les utiliser.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] L’onglet est actualisé dans un Workspace aux connexions distinctes : { $agent } ne peut donc pas utiliser les vôtres.
       *[other] Les onglets sont actualisés dans un Workspace aux connexions distinctes : { $agent } ne peut donc pas utiliser les vôtres.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] L’onglet est actualisé avec vos connexions : { $agent } peut donc les utiliser.
       *[other] Les onglets sont actualisés avec vos connexions : { $agent } peut donc les utiliser.
    }
panel-hand-over-confirm = Confier
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Inclure les pages que vous avez visitées auparavant dans cet onglet
       *[other] Inclure les pages que vous avez visitées auparavant dans ces onglets
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Laisser { $agent } lire et ajouter des notes Markup sur le site de cette page
       *[other] Laisser { $agent } lire et ajouter des notes Markup sur les sites de ces pages
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Supprimer « { $name } » ?
panel-delete-group-body-tabs =
    { $count ->
        [one] Gardez ou fermez l’onglet que contient le groupe.
       *[other] Gardez ou fermez les { $count } onglets que contient le groupe.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Garder l’onglet
       *[other] Garder les onglets
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Fermer l’onglet
       *[other] Fermer les onglets
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Gardez ou supprimez le groupe que contient ce groupe.
       *[other] Gardez ou supprimez les { $count } groupes que contient ce groupe.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Garder le groupe
       *[other] Garder les groupes
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Supprimer le groupe
       *[other] Supprimer les groupes
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Gardez ou supprimez ce que contient le groupe : { $tabs } onglet et { $groups } groupe.
               *[other] Gardez ou supprimez ce que contient le groupe : { $tabs } onglet et { $groups } groupes.
            }
       *[other]
            { $groups ->
                [one] Gardez ou supprimez ce que contient le groupe : { $tabs } onglets et { $groups } groupe.
               *[other] Gardez ou supprimez ce que contient le groupe : { $tabs } onglets et { $groups } groupes.
            }
    }
panel-delete-group-keep-all = Tout garder
panel-delete-group-delete-all = Tout supprimer

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Cet appareil synchronise avec vos autres appareils.
panel-pairing-failed =
    { $verb ->
        [Setup] Échec de la configuration : { $reason }
        [Restore] Échec de la restauration : { $reason }
       *[Join] Échec de la connexion aux autres appareils : { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } ne peut pas accéder à votre dossier de synchronisation.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } a besoin d’accéder au trousseau.
        [win] { -brand-short-name } a besoin d’accéder au Gestionnaire d’identification Windows.
       *[other] { -brand-short-name } a besoin de votre trousseau de clés.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } ne peut pas déverrouiller la clé de synchronisation enregistrée sur cet appareil.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = choisissez d’abord un dossier de synchronisation.
panel-pairing-reason-own-unreadable = { -brand-short-name } ne peut pas lire les Workspaces de cet appareil.
panel-pairing-try-again = Réessayer
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Autoriser l’accès
panel-pairing-send-report = Envoyer un rapport…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Les fichiers de votre dossier de synchronisation sont trop volumineux pour être synchronisés.
panel-synced-never = Pas encore synchronisé
panel-synced-now = Synchronisé à l’instant
panel-synced-minutes =
    { $count ->
        [one] Synchronisé il y a { $count } minute
       *[other] Synchronisé il y a { $count } minutes
    }
panel-synced-hours =
    { $count ->
        [one] Synchronisé il y a { $count } heure
       *[other] Synchronisé il y a { $count } heures
    }
panel-synced-days =
    { $count ->
        [one] Synchronisé il y a { $count } jour
       *[other] Synchronisé il y a { $count } jours
    }
panel-last-synced-now = Dernière synchronisation à l’instant
panel-last-synced-minutes =
    { $count ->
        [one] Dernière synchronisation il y a { $count } minute
       *[other] Dernière synchronisation il y a { $count } minutes
    }
panel-last-synced-hours =
    { $count ->
        [one] Dernière synchronisation il y a { $count } heure
       *[other] Dernière synchronisation il y a { $count } heures
    }
panel-last-synced-days =
    { $count ->
        [one] Dernière synchronisation il y a { $count } jour
       *[other] Dernière synchronisation il y a { $count } jours
    }
panel-sync-syncing = Synchronisation…
panel-sync-private-window = Les onglets des fenêtres privées ne sont ni enregistrés ni synchronisés.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Les onglets des fenêtres automatisées ne sont ni enregistrés ni synchronisés.
# The footer has room for a few words.
panel-sync-footer-stopped = Synchronisation arrêtée
panel-sync-footer-unreachable = Dossier inaccessible
panel-sync-footer-check-devices = Vérifiez vos appareils
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Fermer
panel-sync-off-title = La synchronisation est désactivée
panel-sync-stopped-title = Synchronisation arrêtée
panel-sync-joining-title = En attente de la clé de synchronisation
panel-sync-folder-missing-title = { $name } est introuvable
panel-sync-folder-missing-title-unnamed = Le dossier de synchronisation est introuvable
panel-sync-folder-gone-title = Les fichiers de { -brand-short-name } sont absents de { $name }
panel-sync-folder-gone-title-unnamed = Les fichiers de { -brand-short-name } sont absents du dossier de synchronisation
panel-sync-folder-denied-title = Accès au dossier de synchronisation impossible
panel-sync-folder-sign-in-title = Connexion au dossier de synchronisation impossible
panel-sync-unpaired-title = Un autre appareil utilise { $name }
panel-sync-unpaired-title-unnamed = Un autre appareil utilise le dossier de synchronisation
panel-sync-newer-title = Synchronisation impossible avec un autre appareil
panel-sync-newer-own-title = Synchronisation impossible sur cet appareil
panel-sync-clock-ahead-title = L’horloge de l’appareil { $device } avance
panel-sync-clocks-title = Vérifiez l’horloge de vos appareils
panel-sync-key-unreadable-title = La synchronisation a besoin d’un accès
panel-sync-offline-title = { $name } est inaccessible
panel-sync-offline-title-unnamed = Le dossier de synchronisation est inaccessible
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = L’assistant de synchronisation de { -brand-short-name } ne répond pas

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Vous ne pouvez pas modifier les paramètres de synchronisation tant que toutes les fenêtres ouvertes sont privées
panel-sync-not-ready-title = Les paramètres de synchronisation apparaîtront quand { -brand-short-name } aura ouvert une fenêtre
# Shown while a sync folder the user chose is set up.
panel-sync-working = Configuration de la synchronisation avec { $name }…
panel-sync-no-folder-detail = Vos Workspaces sont uniquement sur cet appareil. Pour synchroniser, choisissez un dossier accessible depuis chaque appareil.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Vos Workspaces restent sur cet appareil. { -brand-short-name } synchronisera à nouveau dès que { $name } sera accessible.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Vos Workspaces restent sur cet appareil. { -brand-short-name } synchronisera dès que { $name } sera accessible.
panel-sync-helper-detail = Vos Workspaces restent sur cet appareil pendant que { -brand-short-name } continue d’essayer.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Connectez le lecteur qui contient { $name }, ou sélectionnez Modifier… pour choisir { $name } à son nouvel emplacement.
panel-sync-folder-gone-detail = Si vous avez déplacé { $name }, choisissez le dossier à son nouvel emplacement. Sinon, configurez à nouveau { $name }.
panel-sync-folder-denied-page-title = { -brand-short-name } ne peut pas ouvrir { $name }
panel-sync-folder-denied-detail = { -brand-short-name } a besoin de la permission de lire et d’écrire dans { $name }.
panel-sync-sign-in-cloud-title = Reconnectez-vous à { $service }
panel-sync-sign-in-cloud-detail = { $service } n’accepte plus la connexion de { -brand-short-name }. Cet appareil ne peut pas synchroniser tant que vous ne vous êtes pas reconnecté à { $service }.
panel-sync-sign-in-server-title = Le serveur { $server } n’a pas accepté la connexion
panel-sync-sign-in-server-detail = Vérifiez le nom d’utilisateur et le mot de passe du serveur { $server }.
panel-sync-too-large-detail = Les fichiers de { $name } sont trop volumineux pour être synchronisés. Choisissez un autre dossier.
panel-sync-key-gone-title = La synchronisation est désactivée sur cet appareil
panel-sync-key-gone-detail = Cet appareil n’a pas de clé de synchronisation pour les Workspaces de { $name }. Vos Workspaces sont en sécurité sur cet appareil.
panel-sync-key-sealed-title = { -brand-short-name } ne peut pas déverrouiller la clé de synchronisation enregistrée sur cet appareil
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] L’élément du trousseau qui ouvre ce que { -brand-short-name } a enregistré sur cet appareil est absent ou appartient à une autre copie de { -brand-short-name }. La synchronisation est donc désactivée sur cet appareil.
        [win] L’élément du Gestionnaire d’identification Windows qui ouvre ce que { -brand-short-name } a enregistré sur cet appareil est absent ou appartient à une autre copie de { -brand-short-name }. La synchronisation est donc désactivée sur cet appareil.
       *[other] L’élément du trousseau de clés qui ouvre ce que { -brand-short-name } a enregistré sur cet appareil est absent ou appartient à une autre copie de { -brand-short-name }. La synchronisation est donc désactivée sur cet appareil.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] La synchronisation a besoin d’accéder au trousseau
        [win] La synchronisation a besoin d’accéder au Gestionnaire d’identification
       *[other] La synchronisation a besoin du trousseau de clés
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Choisissez Toujours autoriser quand macOS le demande.
        [win] Réessayez, ou redémarrez cet appareil.
       *[other] Déverrouillez le trousseau de clés quand le système le demande.
    }
panel-sync-joining-detail = Cet appareil a besoin de la clé de synchronisation de { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = L’autre appareil a une clé de synchronisation différente. Sur l’autre appareil, allez dans Paramètres › Synchronisation et appareils › Ajouter un appareil. Saisissez ensuite le code sur cet appareil.
panel-sync-newer-device-detail = L’appareil { $device } utilise une version plus récente de { -brand-short-name } : cet appareil ne peut donc pas synchroniser avec lui. Mettez à jour { -brand-short-name } sur cet appareil.
panel-sync-newer-devices-detail = Ces appareils utilisent une version plus récente de { -brand-short-name } : { $devices }. Cet appareil ne peut donc pas synchroniser avec la version plus récente. Mettez à jour { -brand-short-name } sur cet appareil.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Un autre appareil utilise une version plus récente de { -brand-short-name } : cet appareil ne peut donc pas synchroniser avec la version plus récente. Mettez à jour { -brand-short-name } sur cet appareil.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Une version plus récente de { -brand-short-name } a enregistré les Workspaces de cet appareil. Mettez à jour { -brand-short-name } sur cet appareil pour continuer à synchroniser.
panel-sync-clock-ahead-detail = Sur l’appareil { $device }, réglez l’heure correcte.
panel-sync-clocks-detail = Sur chacun de vos appareils, vérifiez que l’horloge indique l’heure correcte.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Afficher les détails
panel-sync-now = Synchroniser maintenant
panel-sync-try-again = Réessayer
panel-sync-enter-code = Saisir le code…
panel-sync-restore = Restaurer depuis une sauvegarde…
panel-sync-choose-folder = Choisir un dossier…
panel-sync-choose-another = Choisir un autre dossier…
panel-sync-set-up-again = Configurer à nouveau le dossier
panel-sync-sign-in-cloud-action = Se connecter à { $service }…
panel-sync-edit-connection = Modifier la connexion…
panel-sync-start-over = Repartir de zéro avec une nouvelle clé de synchronisation…
panel-sync-dismiss = Fermer
panel-sync-check-updates = Rechercher des mises à jour…
panel-sync-stop-label = Arrêter la synchronisation
panel-sync-stop-title = Arrêter la synchronisation avec { $name } ?
panel-sync-stop-body = Vos Workspaces restent sur cet appareil. Cet appareil arrête de synchroniser jusqu’à ce que vous choisissiez à nouveau un dossier de synchronisation.
panel-sync-stop-body-server = Vos Workspaces restent sur cet appareil. Cet appareil arrête de synchroniser jusqu’à ce que vous choisissiez à nouveau un dossier de synchronisation. { -brand-short-name } oublie aussi la connexion au serveur { $server }.
panel-sync-stop-body-cloud = Vos Workspaces restent sur cet appareil. Cet appareil arrête de synchroniser jusqu’à ce que vous choisissiez à nouveau un dossier de synchronisation. { -brand-short-name } oublie aussi la connexion à { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Votre disque est plein.
panel-local-cause-denied = { -brand-short-name } n’a pas la permission d’enregistrer dans son profil.
panel-local-cause-disk = Votre disque a un problème.
