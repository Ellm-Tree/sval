# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Un autre navigateur
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (données complètes)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace sans nom
export-untitled-group = Groupe sans nom
# The title of the window that picks where to save the file.
export-pick-title = Exporter
# The names of the file, before its extension.
export-file-name = { -brand-short-name } pour { $browser } { $day }
export-file-name-complete = Données { -brand-short-name } { $day }
export-failed = Impossible d’enregistrer le fichier. Essayez un autre emplacement.
export-saved = Enregistré.
export-done = Terminé
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exporter vers un autre navigateur
export-lede = Chaque Workspace devient un dossier de marque-pages, et les favoris vont dans la barre de favoris du nouveau navigateur.
export-targets-label = Le navigateur que vous allez utiliser
export-choices-label = Éléments à exporter
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favoris
export-history = Historique
# Shown when export-target-complete is chosen.
export-complete-note = Le fichier contient tout ce que { -brand-short-name } conserve sur cet appareil, déchiffré en JSON brut : les Workspaces, les favoris, l’historique et les paramètres. Le fichier ne contient aucune clé.
export-cancel = Annuler
# The button that picks where to save the file.
export-confirm = Exporter…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Dans Chrome, choisissez Favoris et listes › Importer les favoris et les paramètres, puis Fichier HTML de favoris, et sélectionnez ce fichier.
export-notice-edge = Dans Edge, ouvrez Paramètres › Profils › Importer les données du navigateur, choisissez Fichier HTML de favoris ou de signets, et sélectionnez ce fichier.
export-notice-edge-open = Pour ouvrir un Workspace comme groupe d’onglets, faites un clic droit sur le dossier du Workspace et choisissez Ouvrir tout dans un nouveau groupe d’onglets. Pour faire du Workspace un espace de travail Edge, ouvrez le dossier dans une nouvelle fenêtre et choisissez Créer un espace de travail.
export-notice-brave = Dans Brave, choisissez Favoris › Importer les favoris et les paramètres, puis Fichier HTML de favoris, et sélectionnez ce fichier.
export-notice-vivaldi = Dans Vivaldi, choisissez Fichier › Importer depuis des applications ou des fichiers, puis Fichier HTML de signets, et sélectionnez ce fichier.
export-notice-opera = Dans Opera, ouvrez Paramètres › Importer les favoris et les paramètres, choisissez Fichier HTML de favoris, et sélectionnez ce fichier.
export-notice-arc = Arc n’importe que depuis un autre navigateur. Importez donc d’abord ce fichier dans Chrome : Favoris et listes › Importer les favoris et les paramètres › Fichier HTML de favoris. Ensuite, dans Arc, importez depuis Chrome.
export-notice-dia = Dia n’importe que depuis un autre navigateur. Importez donc d’abord ce fichier dans Chrome : Favoris et listes › Importer les favoris et les paramètres › Fichier HTML de favoris. Ensuite, dans Dia, importez depuis Chrome.
export-notice-firefox = Dans Firefox, ouvrez Paramètres › Général › Importer des données, choisissez Marque-pages depuis un fichier HTML, et sélectionnez ce fichier.
export-notice-zen = Dans Zen, ouvrez Paramètres › Général › Importer des données, choisissez Marque-pages depuis un fichier HTML, et sélectionnez ce fichier.
export-notice-safari = Dans Safari, choisissez Fichier › Importer des données de navigation à partir d’un fichier ou d’un dossier, et sélectionnez ce fichier.
export-notice-safari-open = Pour ouvrir un Workspace comme groupe d’onglets, cliquez sur le dossier du Workspace en maintenant la touche Contrôle enfoncée et choisissez Ouvrir dans un nouveau groupe d’onglets.
export-notice-other = Importez ce fichier depuis les paramètres de marque-pages de votre navigateur, là où le navigateur propose un fichier HTML de marque-pages.
export-notice-other-open = Chaque Workspace est un dossier, et les groupes du Workspace sont des dossiers à l’intérieur.
export-notice-complete = Ce fichier contient tout ce que { -brand-short-name } conserve, en JSON brut, avec un fichier README qui décrit le contenu.
export-notice-complete-keep = Ce fichier n’est pas chiffré : gardez le fichier dans un endroit auquel vous seul avez accès.
# For Chrome and Brave.
export-notice-open-tab-group = Pour ouvrir un Workspace comme groupe d’onglets, faites un clic droit sur le dossier du Workspace et choisissez Tout ouvrir dans un nouveau groupe d’onglets.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Chaque Workspace est un dossier qui contient les onglets du Workspace. Ouvrez un dossier pour retrouver les onglets.
# For Arc and Dia.
export-notice-arrives-as-folder = Chaque Workspace arrive sous la forme d’un dossier qui contient les onglets du Workspace.
# For Firefox and Zen.
export-notice-firefox-places = Les favoris arrivent dans la barre personnelle, et chaque Workspace est un dossier dans Autres marque-pages.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Aujourd’hui à { $time }
backup-when-yesterday = Hier à { $time }
backup-when-day = { $day } à { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, à l’ouverture de { -brand-short-name }
backup-label-before-delete = { $when }, avant la suppression d’un groupe ou d’un Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } onglet
       *[other] { $tabs } onglets
    }
backup-none-title = { -brand-short-name } n’a aucune sauvegarde à restaurer
backup-none-body = { -brand-short-name } sauvegarde vos Workspaces une fois par jour.
backup-ok = OK
backup-restore-title = Restaurer vos Workspaces ?
backup-restore-body = Vos Workspaces sont remplacés par la sauvegarde sélectionnée, sur tous les appareils. { -brand-short-name } crée d’abord une sauvegarde de vos Workspaces actuels pour que vous puissiez revenir en arrière.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } redémarre avec les Workspaces de la sauvegarde que vous choisissez.
# The label of the list of backups.
backup-choices-label = Sauvegarde du
backup-restore = Restaurer
backup-failed-title = { -brand-short-name } n’a pas pu restaurer la sauvegarde
backup-failed-body = Vos Workspaces n’ont pas changé.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Empreinte { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Enregistrer votre clé de synchronisation
# The name of the saved file, before its extension.
backup-key-file-name = Clé de synchronisation { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Clé de synchronisation { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = La clé de synchronisation déverrouille vos Workspaces { -brand-short-name } synchronisés. Seuls vos appareils ont la clé de synchronisation. Conservez la clé de synchronisation dans une note sécurisée d’un gestionnaire de mots de passe. Ne conservez jamais la clé de synchronisation dans le dossier de synchronisation. Si vous perdez tous vos appareils, configurez { -brand-short-name } sur un nouvel appareil. Choisissez « J’utilise { -brand-short-name } sur un autre appareil », puis le dossier de synchronisation, puis « Restaurer depuis une sauvegarde ». Collez le code ci-dessus.
backup-key-save-failed = { -brand-short-name } n’a pas pu enregistrer la clé de synchronisation à l’emplacement choisi. Choisissez un autre emplacement, ou copiez la clé de synchronisation.
# Shown on the Copy button once the key is copied.
backup-key-copied = Copié
backup-key-copied-status = { -brand-short-name } a copié la clé de synchronisation. Collez la clé de synchronisation dans une note sécurisée d’un gestionnaire de mots de passe.
backup-key-refused = { -brand-short-name } ne peut pas enregistrer la clé de synchronisation dans le dossier de synchronisation. Toute personne pouvant ouvrir le dossier de synchronisation pourrait lire vos Workspaces avec la clé. Choisissez un autre emplacement.
backup-key-warned = { -brand-short-name } a enregistré la clé de synchronisation. Le fichier se trouve dans le même compte cloud que le dossier de synchronisation. Toute personne qui accède au compte cloud pourrait lire vos Workspaces. Un gestionnaire de mots de passe est un endroit plus sûr pour la clé de synchronisation.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Sauvegardez votre clé de synchronisation
backup-key-body = La clé de synchronisation déverrouille vos Workspaces synchronisés. Seuls vos appareils ont la clé de synchronisation. Gardez-en une copie en lieu sûr.
# The button that copies the sync key.
backup-key-copy = Copier
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Conservez la clé de synchronisation dans un gestionnaire de mots de passe
backup-key-step-copy = Appuyez sur Copier.
backup-key-step-note = Dans 1Password, Bitwarden, Mots de passe d’Apple ou un autre gestionnaire de mots de passe, créez une note sécurisée nommée « Clé de synchronisation { -brand-short-name } ». Collez le code dans la note.
backup-key-step-restore = Si vous perdez tous vos appareils, configurez { -brand-short-name } sur un nouvel appareil. Choisissez le dossier de synchronisation, puis « Restaurer depuis une sauvegarde ».
backup-key-other-ways = Vous pouvez aussi enregistrer la clé de synchronisation dans un fichier ou imprimer la clé de synchronisation. Ne conservez jamais la clé de synchronisation dans le dossier de synchronisation.
backup-key-print = Imprimer…
backup-key-save = Enregistrer dans un fichier…
backup-key-done = Terminé
