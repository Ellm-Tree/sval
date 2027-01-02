# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Téléchargements
downloads-clear-list = Vider la liste
# The name of the switch between the two views below.
downloads-views-label = Afficher les téléchargements de
downloads-view-this-workspace = Ce Workspace
downloads-view-all-workspaces = Tous les Workspaces

## The panel with no downloads to list

downloads-empty-title = Aucun téléchargement pour l’instant
downloads-empty-title-this-workspace = Aucun téléchargement dans ce Workspace
downloads-empty-body-any-workspace = Les fichiers que vous téléchargez dans n’importe quel Workspace s’affichent dans cette liste.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Les fichiers que vous téléchargez dans cette fenêtre s’affichent dans cette liste.
downloads-empty-body-elsewhere = Vos autres Workspaces ont des téléchargements.
downloads-empty-show-all = Afficher tous les Workspaces

## The button beside a download, and the row's menu

downloads-action-show = Afficher dans le dossier
downloads-action-cancel = Annuler le téléchargement
downloads-action-retry = Réessayer
downloads-action-review = Examiner le téléchargement
downloads-remove-from-list = Retirer de la liste
downloads-menu-pause = Pause
downloads-menu-resume = Reprendre
downloads-menu-open = Ouvrir
downloads-menu-go-to-page = Aller à la page de téléchargement
downloads-menu-copy-link = Copier le lien de téléchargement
downloads-menu-delete-file = Supprimer le fichier

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Démarrage
downloads-status-transfer-rate = { $transfer } à { $rate }
downloads-status-left = Encore { $time }
downloads-status-left-rate = Encore { $time } à { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Encore quelques secondes
downloads-status-left-soon-rate = Encore quelques secondes à { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Ouverture dans { $time }
downloads-status-opens-soon = Ouverture dans quelques secondes
downloads-status-opens-when-done = S’ouvrira une fois téléchargé
downloads-status-paused = En pause à { $transfer }
downloads-status-done = Terminé
downloads-status-done-size-site = { $size } depuis { $site }
downloads-status-done-site = Depuis { $site }
downloads-status-missing = Fichier déplacé ou introuvable
downloads-status-deleted = Fichier supprimé
downloads-status-failed = Échec du téléchargement
downloads-status-canceled = Annulé

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/s
downloads-duration-seconds = { $seconds } s
downloads-duration-minutes = { $minutes } min
downloads-duration-hours = { $hours } h
downloads-duration-hours-minutes = { $hours } h { $minutes } min

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Depuis { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Depuis { $name } (Workspace d’agent)
downloads-from-deleted-workspace = Depuis un Workspace qui a été supprimé
downloads-from-unknown-tab = Depuis un onglet que { -brand-short-name } n’a pas pu retrouver
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Workspace inconnu

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } tente de télécharger plusieurs fichiers.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Les téléchargements de { $site } sont réglés sur Ne jamais autoriser.
downloads-stopped-status = { -brand-short-name } a arrêté le téléchargement.
downloads-stopped-allow-once = Autoriser une fois
downloads-stopped-always-allow = Toujours autoriser
downloads-stopped-dont-allow = Ne pas autoriser
downloads-stopped-never-allow = Ne jamais autoriser
downloads-stopped-site-settings = Paramètres du site

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Retour
downloads-review-learn-more = En savoir plus
downloads-review-delete = Supprimer le fichier
downloads-review-open = Ouvrir le fichier
downloads-review-allow = Autoriser le téléchargement
downloads-blocked-parental-status = Bloqué par le contrôle parental
downloads-blocked-parental-title = Bloqué par le contrôle parental
downloads-blocked-parental-body = Le contrôle parental de cet appareil n’autorise pas ce fichier.
downloads-blocked-organization-status = Bloqué par votre organisation
downloads-blocked-organization-title = Votre organisation a bloqué ce fichier
downloads-blocked-organization-body = Le logiciel de sécurité de votre organisation n’autorise pas ce fichier sur cet appareil.
downloads-flagged-organization-status = Signalé par votre organisation
downloads-flagged-organization-title = Votre organisation a signalé ce fichier
downloads-flagged-organization-body = Le logiciel de sécurité de votre organisation met en garde contre ce fichier. N’autorisez le téléchargement que si vous faites confiance au site d’où vient le fichier.
downloads-uncommon-status = Rarement téléchargé
downloads-uncommon-title = Ce fichier est rarement téléchargé
downloads-uncommon-body = Peu de personnes téléchargent ce fichier, donc { -brand-short-name } ne peut pas dire si le fichier est sûr. N’autorisez le téléchargement que si vous faites confiance au site d’où vient le fichier.
downloads-unwanted-status = Peut-être un logiciel indésirable
downloads-unwanted-title = Ce fichier est peut-être un logiciel indésirable
downloads-unwanted-body = Un logiciel indésirable peut modifier votre appareil ou vos paramètres sans que vous l’ayez demandé.
downloads-insecure-status = Téléchargé sans chiffrement
downloads-insecure-title = Ce fichier est arrivé par une connexion sans chiffrement
downloads-insecure-body = Quelqu’un sur votre réseau a pu modifier le fichier en chemin. Si le site propose le fichier à une adresse https, téléchargez le fichier depuis cette adresse.
downloads-harmful-status = Reconnu comme dangereux
downloads-harmful-title = Ce fichier peut endommager votre appareil
downloads-harmful-body = Ce fichier est reconnu comme dangereux.
