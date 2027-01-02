# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Afficher dans le Finder
        [win] Afficher dans l’Explorateur de fichiers
       *[other] Afficher dans Fichiers
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Arrêter la synchronisation
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Choisir un dossier de synchronisation
settings-sync-folder-not-changed = { -brand-short-name } n’a pas pu changer de dossier de synchronisation.
settings-sync-folder-not-opened = { -brand-short-name } n’a pas pu ouvrir le dossier.
settings-sync-sync-failed = { -brand-short-name } n’a pas pu synchroniser.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Cet appareil a une nouvelle clé de synchronisation. Ajoutez à nouveau chacun de vos autres appareils.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Ajouter un appareil…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } n’a pas pu se connecter à { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } n’a pas pu enregistrer la connexion à { $service }. Le dossier de synchronisation n’a donc pas changé.
settings-sync-password-not-saved = { -brand-short-name } n’a pas pu enregistrer le mot de passe. Le dossier de synchronisation n’a donc pas changé.
settings-sync-connect-nextcloud-title = Se connecter à Nextcloud
settings-sync-connect-webdav-title = Se connecter à un serveur WebDAV
settings-sync-connecting = Connexion à { $where }…
settings-sync-browser-title-server = Choisissez un dossier sur { $host }
settings-sync-browser-title-cloud = Choisissez un dossier { $service }
settings-sync-browser-loading = Chargement…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Configuration de votre { $service }…
settings-sync-browser-empty = Aucun dossier
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Aucun dossier pour l’instant. { -brand-short-name } ne voit que les dossiers que { -brand-short-name } crée dans votre Google Drive.
settings-sync-browser-creating = Création de « { $name } »…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Restaurer depuis une sauvegarde
settings-sync-restore-body = Collez la clé de secours. { -brand-short-name } vérifie que la clé de secours correspond à { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Clé de secours
settings-sync-restore-invalid = Une clé de secours comporte 52 lettres et chiffres.
settings-sync-restore-confirm = Restaurer
settings-sync-restore-checking = Vérification de la clé de secours…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Restaurer les données d’avant la mise à jour ?
settings-sync-restore-update-body = { -brand-short-name } redémarre avec les données de synchronisation que cet appareil avait avant la mise à jour. Les modifications faites sur cet appareil depuis la mise à jour, onglets fermés compris, sont perdues, sauf si un autre appareil ayant cette mise à jour les a synchronisées.
settings-sync-restore-update-confirm = Restaurer et redémarrer
settings-sync-restore-update-no-restart-title = { -brand-short-name } ne peut pas redémarrer pour l’instant
settings-sync-restore-update-no-restart-body = Vos données de synchronisation d’avant la mise à jour n’ont pas été restaurées.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Synchronisation : { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Sur cet appareil uniquement

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Vos Workspaces peuvent se synchroniser directement avec vos autres appareils : les modifications arrivent en quelques secondes sur le même réseau ou sur un réseau privé comme Tailscale. { -brand-short-name } continue aussi de synchroniser via le dossier de synchronisation.
settings-sync-crosslink-switch = Activer Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync doit être activé sur chaque appareil.
settings-sync-places-switch = Reprendre là où vous vous êtes arrêté
settings-sync-places-switch-description = Quand vous ouvrez un onglet dont vous avez poursuivi la lecture sur un autre appareil, la page défile jusqu’à l’endroit où vous vous êtes arrêté.
settings-sync-devices-heading = Vos appareils
settings-sync-devices-description = Ces appareils synchronisent vos Workspaces. Vos autres appareils affichent le nom que vous saisissez pour cet appareil.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Nom de cet appareil
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Cet appareil
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Connecté directement
settings-sync-devices-none = Aucun autre appareil ne synchronise encore avec cet appareil.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Cet appareil

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } affiche un code à saisir sur le nouvel appareil. Les deux appareils doivent synchroniser avec { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Sur le nouvel appareil, allez dans Paramètres › Synchronisation et appareils, choisissez Saisir le code…, et saisissez ce code.
settings-sync-offer-making = Création du code…
settings-sync-offer-ready = Le code est valable une heure.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Expire dans { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Le code a expiré. Sélectionnez à nouveau Ajouter un appareil… pour obtenir un nouveau code.
settings-sync-offer-used = Le nouvel appareil a utilisé le code.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Copié
settings-sync-offer-not-copied = { -brand-short-name } n’a pas pu copier le code. Le code est sélectionné.
settings-sync-offer-not-withdrawn = { -brand-short-name } n’a pas pu annuler le code. Le code expire dans l’heure.
settings-sync-offer-folder-gone = { -brand-short-name } ne trouve pas le dossier de synchronisation.
settings-sync-offer-folder-unreachable = { -brand-short-name } ne peut pas accéder au dossier de synchronisation.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Saisir le code
settings-sync-claim-body = Sur un appareil qui synchronise actuellement vers cet emplacement, allez dans Paramètres › Synchronisation et appareils › Ajouter un appareil. Les deux appareils doivent synchroniser avec { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Code
settings-sync-claim-invalid = Un code comporte 12 lettres et chiffres, par exemple K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Saisir le code
settings-sync-claim-looking = Recherche du code…
settings-sync-claim-joining = Ajout de cet appareil…
settings-sync-claim-no-match = Le code n’a pas fonctionné. Vérifiez le code, ou obtenez un nouveau code.
settings-sync-claim-unreadable = { -brand-short-name } ne peut pas lire le dossier de synchronisation.
settings-sync-claim-folder-gone = { -brand-short-name } ne trouve pas { $folder }. Si { $folder } se trouve sur un lecteur, connectez le lecteur.
settings-sync-claim-folder-unreachable = { -brand-short-name } ne peut pas accéder à { $folder }. { -brand-short-name } continue de chercher le code jusqu’à ce que { $folder } soit accessible.
settings-sync-claim-waiting = { -brand-short-name } n’a pas encore trouvé le code dans { $folder }. Le code peut mettre quelques minutes à arriver dans { $folder }.
settings-sync-claim-found-key = { -brand-short-name } a trouvé votre clé de synchronisation dans le dossier de synchronisation.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Synchronisez plus vite avec Crosslink Sync
settings-sync-direct-offer-body = Vos Workspaces peuvent se synchroniser directement avec vos autres appareils sur le même réseau : les modifications arrivent en quelques secondes. La connexion est sécurisée et chiffrée.
settings-sync-direct-offer-turn-on = Activer
settings-sync-direct-offer-not-now = Plus tard

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Page placée là où vous vous êtes arrêté sur { $device }
       *[near] Page placée près de là où vous vous êtes arrêté sur { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Page placée là où vous vous êtes arrêté sur votre autre appareil
       *[near] Page placée près de là où vous vous êtes arrêté sur votre autre appareil
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Revenir

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Avez-vous déplacé { -brand-short-name } sur cet appareil ?
settings-sync-moved-body = { -brand-short-name } a été utilisé pour la dernière fois sur un autre appareil. Si vous avez déplacé { -brand-short-name } sur cet appareil, { -brand-short-name } continue de synchroniser en tant qu’appareil d’origine. Si vous comptez utiliser les deux appareils, { -brand-short-name } synchronise cet appareil comme un nouvel appareil.
settings-sync-moved-same-device = Même appareil
settings-sync-moved-new-device = Nouvel appareil

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Accès des agents via Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Synchronisation
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Un dossier sur cet appareil…
settings-sync-choose-smb = Un dossier sur un serveur SMB…
settings-sync-choose-webdav = Un dossier sur un serveur WebDAV…
settings-sync-choose-nextcloud = Un dossier dans Nextcloud…
settings-sync-choose-dropbox = Un dossier dans Dropbox…
settings-sync-choose-onedrive = Un dossier dans OneDrive…
settings-sync-choose-googledrive = Un dossier dans Google Drive…
settings-sync-folder-label = Dossier de synchronisation
settings-sync-folder-change = Modifier…
settings-sync-backup-missing = Vous n’avez pas sauvegardé votre clé de synchronisation.
settings-sync-backup-save = Enregistrer une sauvegarde…
# The title of the dialog that lists the places.
settings-sync-location-title = Où { -brand-short-name } doit-il synchroniser ?
settings-sync-location-cancel = Annuler

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Choisissez un dossier
settings-sync-browser-new-folder = Nouveau dossier…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Nom du dossier
settings-sync-browser-create = Créer
settings-sync-browser-retry = Réessayer
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Retour
settings-sync-browser-cancel = Annuler
settings-sync-browser-use = Utiliser ce dossier

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Se connecter à un serveur SMB
settings-sync-server-host = Adresse du serveur
settings-sync-server-share = Partage
settings-sync-server-user = Nom d’utilisateur
settings-sync-server-password = Mot de passe
settings-sync-server-cancel = Annuler
settings-sync-server-connect = Se connecter

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Vos données de synchronisation ont changé de système
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 synchronise vos Workspaces d’une nouvelle manière, et a déplacé vos données de synchronisation vers le nouveau système lors de la mise à jour. Si quelque chose vous semble anormal, choisissez Aide › Envoyer des commentaires… et dites-le-nous. Si la synchronisation ne fonctionne plus, vous pouvez restaurer les données de synchronisation que cet appareil avait avant la mise à jour.
settings-sync-before-update-restore = Restaurer les données d’avant la mise à jour…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Vos appareils
settings-sync-offer-open = Ajouter un appareil…
settings-sync-offer-heading = Ajouter un appareil
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Code à usage unique
settings-sync-offer-copy = Copier
settings-sync-offer-wait = Le code peut mettre quelques minutes à arriver sur le nouvel appareil. Gardez les paramètres ouverts jusqu’à ce que le nouvel appareil synchronise.
settings-sync-offer-warning = Toute personne disposant du code et du dossier de synchronisation peut lire et modifier vos Workspaces.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Annuler le code

## The Sync key card

settings-sync-key-heading = Clé de synchronisation
settings-sync-key-start-over = Repartir de zéro avec une nouvelle clé de synchronisation…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Cet appareil n’a pas de trousseau de clés. { -brand-short-name } conserve la clé de synchronisation dans le profil { -brand-short-name }.
