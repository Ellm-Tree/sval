# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Installation depuis des sites web
extensions-install-warn = Avertir lorsqu’un site web tente d’installer une extension
extensions-updates-heading = Mises à jour des extensions
extensions-updates-wait = Nombre de jours d’attente avant d’installer les mises à jour des extensions
extensions-updates-wait-description = Ce délai laisse à Mozilla le temps de désactiver une mise à jour dangereuse avant qu’elle ne vous parvienne.
extensions-empty-title = Aucune extension pour l’instant
extensions-empty-body = Les extensions que vous installez s’affichent dans cette liste.
extensions-themes-empty-title = Aucun thème pour l’instant
extensions-themes-empty-body = Les thèmes que vous installez s’affichent dans cette liste.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Installer une extension depuis un fichier
# The kind of file that dialog lists.
extensions-file-picker-filter = Extensions

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Supprimer
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Supprimer { $name }
extensions-other-add = Ajouter
# The button while the extension is being added.
extensions-other-adding = Ajout…
# The accessible name of extensions-other-add.
extensions-other-add-label = Ajouter { $name }
extensions-other-add-failed = { -brand-short-name } n’a pas pu ajouter { $name }. Vérifiez votre connexion Internet puis réessayez.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Supprimer { $name } ?
extensions-remove-body = { -brand-short-name } supprime { $name } et ses données de cet appareil.
extensions-remove-confirm = Supprimer
# The status line once the extension or theme is gone.
extensions-removed = { $name } a été supprimé.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Extensions
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Paramètres
# The heading of the page's first card.
extensions-page-general-card = Extension
extensions-page-run = Exécuter cette extension
extensions-page-private = Exécuter dans les fenêtres privées
extensions-page-private-description = { $name } peut voir ce que vous faites dans les fenêtres privées
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Jamais
extensions-page-private-never-description = Cette extension ne peut pas s’exécuter dans les fenêtres privées
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Toujours
extensions-page-private-always-description = { $name } a besoin de s’exécuter dans les fenêtres privées
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Exécuter dans ces Workspaces
extensions-page-workspaces-description = { $name } peut lire et modifier les pages de vos onglets uniquement dans les Workspaces que vous activez
extensions-page-workspaces-all-on = Tout activer
extensions-page-workspaces-all-off = Tout désactiver
# The row that opens the extension's own settings.
extensions-page-options = Paramètres de l’extension
extensions-page-options-open = Ouvrir
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Paramètres de l’extension
extensions-page-options-show = Afficher les paramètres
extensions-page-options-private = { $name } ne peut pas s’exécuter dans les fenêtres privées. Les paramètres de l’extension s’affichent donc uniquement lorsque vous ouvrez les paramètres dans une fenêtre qui n’est pas privée.
extensions-page-remove = Supprimer { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Supprimer
extensions-page-remove-note = Supprimer { $name } efface l’extension et ses données de cet appareil.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Mettre à jour cette extension automatiquement
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Mise à jour en attente
extensions-page-update-installs-on = La version { $version } sera installée le { $date }
extensions-page-update-failed = { -brand-short-name } n’a pas pu installer la mise à jour. Réessayez plus tard.
extensions-page-update-now = Mettre à jour maintenant
extensions-page-check = Rechercher une version plus récente de cette extension
extensions-page-check-now = Rechercher maintenant
extensions-page-check-checking = Recherche…
extensions-page-check-installed = { -brand-short-name } a installé la version { $version }
extensions-page-check-none = La version { $version } est la plus récente
extensions-page-check-failed = { -brand-short-name } n’a pas pu rechercher ou installer de mise à jour. Réessayez plus tard.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Auteur
extensions-page-fact-version = Version
extensions-page-fact-updated = Dernière mise à jour
extensions-page-fact-homepage = Page d’accueil

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Permissions
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Facultative
extensions-page-permissions-empty-title = Aucune permission
extensions-page-permissions-empty-body = { $name } ne demande aucune permission.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Sites sur lesquels { $name } s’exécute
extensions-page-sites-every = Tous les sites
extensions-page-sites-except = Tous les sites sauf ceux-ci
extensions-page-sites-only = Uniquement ces sites
extensions-page-sites-private-note = Vous ne pouvez pas modifier ces sites dans une fenêtre privée.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Retirer { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Un site sur lequel { $name } s’exécute
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Un site sur lequel { $name } ne s’exécute pas
extensions-page-sites-add = Ajouter
extensions-page-sites-invalid = Saisissez un site comme wikipedia.org, ou collez une adresse.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Raccourcis clavier de cette extension
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Modifier
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Aucun
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Nouveau raccourci clavier pour { $command }
extensions-shortcut-placeholder = Appuyez sur le nouveau raccourci
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } utilise { $shortcut }
extensions-shortcut-used-by-extension = { $name } utilise { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Maintenez ⌘, ⌥ ou ⌃ pendant que vous appuyez sur la touche
       *[other] Maintenez Ctrl ou Alt pendant que vous appuyez sur la touche
    }
extensions-shortcut-invalid = { -brand-short-name } ne peut pas utiliser cette touche dans un raccourci clavier

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Fil d’Ariane
# The round back button's tooltip and accessible name.
extensions-addons-back = Retour aux paramètres
# The link to Settings, beside the back button.
extensions-addons-crumb = Paramètres
extensions-addons-source = { -brand-short-name } utilise le catalogue de modules complémentaires de Mozilla : rechercher ou installer un module complémentaire ouvre donc addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } n’est pas disponible dans ce Workspace
extensions-off-on-site = { $name } est désactivé sur { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } peut ne pas fonctionner comme prévu dans { -brand-short-name }. { $name } ne voit que les onglets du Workspace actuel.
extensions-compat-remove = Supprimer
extensions-compat-keep = Conserver

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Vos autres appareils ont des extensions qui ne sont pas sur cet appareil.
extensions-sync-notice-themes = Vos autres appareils ont des thèmes qui ne sont pas sur cet appareil.
extensions-sync-notice-both = Vos autres appareils ont des extensions et des thèmes qui ne sont pas sur cet appareil.
extensions-sync-notice-show-extensions = Afficher les extensions
extensions-sync-notice-show-themes = Afficher les thèmes
extensions-sync-notice-off = Ne plus afficher
extensions-sync-remove-title = Supprimer { $name } ?
extensions-sync-remove-body-extension = Vos autres appareils conservent l’extension, sauf si vous supprimez l’extension de tous les appareils.
extensions-sync-remove-warning-extension = Supprimer l’extension de tous les appareils efface aussi les paramètres synchronisés de l’extension.
extensions-sync-remove-body-theme = Vos autres appareils conservent le thème, sauf si vous supprimez le thème de tous les appareils.
extensions-sync-remove-here = Supprimer de cet appareil
extensions-sync-remove-everywhere = Supprimer de tous les appareils

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } n’a pas pu être installé : vous êtes hors connexion.
extensions-password-manager-install-failed-download = { $name } n’a pas pu être installé : le téléchargement a échoué.
extensions-password-manager-try-again = Réessayer

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = Dans l’application, Fichier › Importer (sous Windows et Linux, ⋯ › Importer), puis choisissez le navigateur d’où vient le fichier.
extensions-password-manager-import-bitwarden = Dans le coffre web, Outils › Importer des données, puis choisissez comme format le navigateur d’où vient le fichier.
extensions-password-manager-import-dashlane = Dans l’application web Dashlane, Importer des données.
extensions-password-manager-import-icloud = Dans l’app Mots de passe, Fichier › Importer des mots de passe à partir d’un fichier…
extensions-password-manager-import-keepassxc = Base de données › Importer… › CSV, puis vérifiez les colonnes.
extensions-password-manager-import-lastpass = Dans le coffre web, Options avancées › Importer, puis choisissez le navigateur d’où vient le fichier.
extensions-password-manager-import-nordpass = Paramètres › Importer des éléments, puis choisissez le navigateur d’où vient le fichier.
extensions-password-manager-import-protonpass = Dans l’extension, Paramètres › Importer, puis choisissez le navigateur d’où vient le fichier.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Extensions installées
extensions-install-file = Installer depuis un fichier…
extensions-find-more = Trouver d’autres extensions
extensions-other-heading = Sur vos autres appareils
extensions-other-note = { -brand-short-name } n’installe une extension ou un thème de vos autres appareils que lorsque vous ajoutez cette extension ou ce thème sur cet appareil.
extensions-themes-heading = Thèmes
extensions-themes-find-more = Trouver d’autres thèmes
