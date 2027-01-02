# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Recherche d’autres navigateurs…
import-none-found = Aucun autre navigateur trouvé sur cet appareil.
# The name of the list of browsers.
import-sources-label = Navigateurs
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] { $count } navigateur trouvé pour l’importation.
       *[other] { $count } navigateurs trouvés pour l’importation.
    }
import-add-file = Importer un fichier de marque-pages…
# "Export" is a command in the other browser.
import-add-file-hint = Pour obtenir un fichier de marque-pages, ouvrez le gestionnaire de marque-pages de votre autre navigateur et choisissez Exporter.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Importer un fichier de marque-pages
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Export Arc
import-could-not-read = Impossible de lire { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Des ensembles d’onglets, par exemple un pour le travail et un pour la maison.
import-term-favorites = Favoris
import-term-favorites-meaning = Des liens que vous pouvez ouvrir depuis n’importe quel Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Fichier de marque-pages
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Masquer les détails ({ $title })
import-row-show-details = Afficher les détails ({ $title })
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Pour importer depuis { $browser }, autorisez { -brand-short-name } dans Réglages Système › Confidentialité et sécurité › Accès complet au disque.
import-row-open-system-settings = Ouvrir Réglages Système
import-row-unreadable-file = Impossible de lire ce fichier.
import-row-unreadable-browser = Impossible de lire ce navigateur.
import-row-quit-first = Impossible de lire { $browser } tant que { $browser } est ouvert. Quittez { $browser } puis réessayez.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title } : { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } onglet
       *[other] { $tabs } onglets
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } onglet
       *[other] { $tabs } onglets
    }, { $bookmarks ->
        [one] { $bookmarks } marque-page
       *[other] { $bookmarks } marque-pages
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } onglet
       *[other] { $tabs } onglets
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } onglet
       *[other] { $tabs } onglets
    }, { $bookmarks ->
        [one] { $bookmarks } marque-page
       *[other] { $bookmarks } marque-pages
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } marque-page
       *[other] { $bookmarks } marque-pages
    }
import-summary-nothing = Rien à importer
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } marque-page. Les onglets ouverts sont chiffrés.
       *[other] { $bookmarks } marque-pages. Les onglets ouverts sont chiffrés.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Impossible de lire { $count } profil.
       *[other] { $summary }. Impossible de lire { $count } profils.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Quittez { $browser } puis réessayez.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Impossible de lire { $count } profil. Quittez { $browser } puis réessayez.
       *[other] { $summary }. Impossible de lire { $count } profils. Quittez { $browser } puis réessayez.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = « { $name } »
import-folded-no-workspace = Aucun Workspace
import-folded-no-space = Aucun Space
import-folded-workspaces = { $kept } Workspaces sur { $total }
import-folded-spaces = { $kept } Spaces sur { $total }
import-folded-bookmarks-favorites = Marque-pages vers les favoris
import-folded-bookmarks-favorites-later = marque-pages vers les favoris
import-folded-bookmarks-workspace = Marque-pages vers « { $name } »
import-folded-bookmarks-workspace-later = marque-pages vers « { $name } »
import-folded-no-bookmarks = Aucun marque-page
import-folded-no-bookmarks-later = aucun marque-page
import-folded-history = Historique
import-folded-history-later = historique
import-folded-no-history = Pas d’historique
import-folded-no-history-later = pas d’historique
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } conserve les onglets ouverts sous forme chiffrée : ces onglets ne sont donc pas importés. Pour récupérer les onglets ouverts, choisissez Marquer tous les onglets… dans { $browser }, puis importez ce dossier dans un Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Chaque Space devient un Workspace
import-isolated-hint = Les Workspaces isolés ont leurs propres connexions. Un site ouvert dans un Workspace isolé ne sait pas que vous êtes connecté au même site dans un autre Workspace.
# A switch on each Workspace's line.
import-isolated = Isolé
import-isolated-title = Isolé : les sites de ce Workspace ne voient pas les connexions des autres Workspaces
# The names of the field that holds a Workspace's name.
import-window-name-label = Nom du Workspace pour le Workspace { $number } de { $source }
import-window-name-label-space = Nom du Workspace pour le Space { $number } de { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importer { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = Fenêtre { $number } de { $browser }
import-workspace-default-name = Workspace { $number } de { $browser }
import-window-tabs =
    { $count ->
        [one] { $count } onglet
       *[other] { $count } onglets
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } onglet
       *[other] { $count } onglets
    }, { $groups ->
        [one] { $groups } groupe
       *[other] { $groups } groupes
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } onglet
       *[other] { $count } onglets
    }, { $groups ->
        [one] { $groups } dossier
       *[other] { $groups } dossiers
    }
import-history = Importer aussi l’historique de { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Archiver les onglets que vous n’utilisez plus, comme le faisait { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Archiver les onglets inutilisés depuis

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Groupes
import-preview-folders = Dossiers
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } onglet
       *[other] { $path } · { $count } onglets
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Hors groupe · { $count }
import-preview-loose-folder = Hors dossier · { $count }
import-preview-pick-group = Choisissez un groupe pour voir les onglets du groupe.
import-preview-pick-folder = Choisissez un dossier pour voir les onglets du dossier.
# Ends a list that shows only its first few tabs.
import-preview-more = et { $count } de plus

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Choisissez comment importer le marque-page de { $browser } :
       *[other] Choisissez comment importer les { $count } marque-pages de { $browser } :
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Choisissez comment importer le marque-page du fichier :
       *[other] Choisissez comment importer les { $count } marque-pages du fichier :
    }
import-bookmarks-favorites = Dans les favoris
import-bookmarks-workspace = Dans un Workspace
import-bookmarks-none = Ne pas importer
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Nom du Workspace pour les marque-pages de { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Marque-pages de { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Aucun mot de passe enregistré à transférer
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } n’a aucun mot de passe enregistré.
       *[other] { $noneNames } n’ont aucun mot de passe enregistré.
    }
import-logins-title = Transférez vos mots de passe vers votre gestionnaire de mots de passe
import-logins-sub = { -brand-short-name } n’importe pas les mots de passe.
import-logins-sub-have =
    { -brand-short-name } n’importe pas les mots de passe. { $count ->
        [one] { $names } a des mots de passe enregistrés.
       *[other] { $names } ont des mots de passe enregistrés.
    }
import-logins-sub-none =
    { -brand-short-name } n’importe pas les mots de passe. { $noneCount ->
        [one] { $noneNames } n’a aucun mot de passe enregistré.
       *[other] { $noneNames } n’ont aucun mot de passe enregistré.
    }
import-logins-sub-have-none =
    { -brand-short-name } n’importe pas les mots de passe. { $count ->
        [one] { $names } a des mots de passe enregistrés.
       *[other] { $names } ont des mots de passe enregistrés.
    } { $noneCount ->
        [one] { $noneNames } n’a aucun mot de passe enregistré.
       *[other] { $noneNames } n’ont aucun mot de passe enregistré.
    }
import-logins-hide-steps = Masquer les étapes
import-logins-show-steps = Afficher les étapes
import-logins-step-export = Exportez vos mots de passe depuis { $names }
import-logins-step-import-into = Importez le fichier dans { $manager }
import-logins-step-import = Importez le fichier dans le gestionnaire de mots de passe que vous utilisez.
import-logins-step-delete = Supprimez le fichier exporté. Toute personne qui ouvre le fichier peut lire vos mots de passe.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } et { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Mots de passe et saisie automatique › Gestionnaire de mots de passe Google › Paramètres › Exporter les mots de passe
import-export-steps-edge = ⋯ › Mots de passe › ⋯ › Exporter les mots de passe
import-export-steps-brave = Ouvrez brave://password-manager/settings, puis Exporter les mots de passe
import-export-steps-vivaldi = Ouvrez vivaldi://password-manager/settings, puis Exporter les mots de passe
import-export-steps-arc = Ouvrez arc://password-manager/settings, puis Exporter les mots de passe
import-export-steps-dia = Ouvrez chrome://password-manager/settings, puis Exporter les mots de passe
import-export-steps-safari = Dans l’app Mots de passe, Fichier › Exporter tous les mots de passe vers un fichier…
import-export-steps-firefox = ☰ › Mots de passe, puis ⋯ › Exporter les mots de passe…
import-export-steps-zen = Ouvrez about:logins, puis ⋯ › Exporter les mots de passe…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importation en cours
import-progress-done = , importé
import-progress-failed = , échec
# Buttons at the foot of the import.
import-start-browsing = Commencer à naviguer
import-close = Fermer
import-cancel = Annuler
# The button that starts the import.
import-confirm = Importer
import-done = Terminé
# The dialog's title.
import-title = Importer depuis un autre navigateur
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Navigateurs
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Progression de l’importation
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Bienvenue dans { -brand-short-name } ! En hommage à Arc, votre carte Arc vous a suivi, avec chaque année que vous y avez passée. Nous espérons que { -brand-short-name } vous rendra le Web aussi agréable qu’Arc.
import-report-nothing = Rien de nouveau à importer.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace importé dans { -brand-short-name }.
       *[other] { $workspaces } Workspaces importés dans { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } favori importé dans { -brand-short-name }.
       *[other] { $favorites } favoris importés dans { -brand-short-name }.
    }
import-report-history = Votre historique de navigation a été importé dans { -brand-short-name }.
import-report-workspaces-favorites =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } et { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favoris
    } ont été importés dans { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
        [one] { $workspaces } Workspace et votre historique de navigation ont été importés dans { -brand-short-name }.
       *[other] { $workspaces } Workspaces et votre historique de navigation ont été importés dans { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] { $favorites } favori et votre historique de navigation ont été importés dans { -brand-short-name }.
       *[other] { $favorites } favoris et votre historique de navigation ont été importés dans { -brand-short-name }.
    }
import-report-all =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favoris
    } et votre historique de navigation ont été importés dans { -brand-short-name }.
import-failed-history = Impossible d’importer l’historique de { $browser }.
import-failed-open = Impossible d’ouvrir les données de { $browser }. Exportez vos marque-pages depuis { $browser } dans un fichier HTML et importez plutôt ce fichier.
import-failed-read = Impossible de lire les données de { $browser }. Exportez vos marque-pages depuis { $browser } dans un fichier HTML et importez plutôt ce fichier.
import-try-again = Réessayer
import-bookmarks-file = Importer un fichier de marque-pages…
import-send-report = Envoyer un rapport…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Menu des marque-pages
import-folder-other-bookmarks = Autres marque-pages
