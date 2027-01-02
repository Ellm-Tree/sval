# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Descargas
downloads-clear-list = Limpiar lista
# The name of the switch between the two views below.
downloads-views-label = Mostrar descargas de
downloads-view-this-workspace = Este Workspace
downloads-view-all-workspaces = Todos los Workspaces

## The panel with no downloads to list

downloads-empty-title = Aún no hay descargas
downloads-empty-title-this-workspace = No hay descargas en este Workspace
downloads-empty-body-any-workspace = Los archivos que descargue en cualquier Workspace aparecen en esta lista.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Los archivos que descargue en esta ventana aparecen en esta lista.
downloads-empty-body-elsewhere = Sus otros Workspaces tienen descargas.
downloads-empty-show-all = Mostrar todos los Workspaces

## The button beside a download, and the row's menu

downloads-action-show = Mostrar en carpeta
downloads-action-cancel = Cancelar descarga
downloads-action-retry = Reintentar
downloads-action-review = Revisar descarga
downloads-remove-from-list = Eliminar de la lista
downloads-menu-pause = Pausar
downloads-menu-resume = Continuar
downloads-menu-open = Abrir
downloads-menu-go-to-page = Ir a la página de descarga
downloads-menu-copy-link = Copiar enlace de descarga
downloads-menu-delete-file = Eliminar archivo

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Iniciando
downloads-status-transfer-rate = { $transfer } a { $rate }
downloads-status-left = Faltan { $time }
downloads-status-left-rate = Faltan { $time } a { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Faltan unos segundos
downloads-status-left-soon-rate = Faltan unos segundos a { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Se abrirá en { $time }
downloads-status-opens-soon = Se abrirá en unos segundos
downloads-status-opens-when-done = Se abrirá al terminar
downloads-status-paused = En pausa en { $transfer }
downloads-status-done = Completada
downloads-status-done-size-site = { $size } de { $site }
downloads-status-done-site = De { $site }
downloads-status-missing = Archivo movido o no encontrado
downloads-status-deleted = Archivo eliminado
downloads-status-failed = Descarga fallida
downloads-status-canceled = Cancelada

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

downloads-from-workspace = De { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = De { $name } (Workspace del agente)
downloads-from-deleted-workspace = De un Workspace que se ha eliminado
downloads-from-unknown-tab = De una pestaña que { -brand-short-name } no ha podido encontrar
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Workspace desconocido

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } está intentando descargar varios archivos.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } está configurado como “No permitir nunca” para las descargas.
downloads-stopped-status = { -brand-short-name } ha detenido la descarga.
downloads-stopped-allow-once = Permitir una vez
downloads-stopped-always-allow = Permitir siempre
downloads-stopped-dont-allow = No permitir
downloads-stopped-never-allow = No permitir nunca
downloads-stopped-site-settings = Ajustes del sitio

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Atrás
downloads-review-learn-more = Saber más
downloads-review-delete = Eliminar archivo
downloads-review-open = Abrir archivo
downloads-review-allow = Permitir descarga
downloads-blocked-parental-status = Bloqueado por el control parental
downloads-blocked-parental-title = Bloqueado por el control parental
downloads-blocked-parental-body = El control parental de este dispositivo no permite este archivo.
downloads-blocked-organization-status = Bloqueado por su organización
downloads-blocked-organization-title = Su organización ha bloqueado este archivo
downloads-blocked-organization-body = El software de seguridad de su organización no permite este archivo en este dispositivo.
downloads-flagged-organization-status = Marcado por su organización
downloads-flagged-organization-title = Su organización ha marcado este archivo
downloads-flagged-organization-body = El software de seguridad de su organización advierte sobre este archivo. Permita la descarga solo si confía en el sitio del que procede el archivo.
downloads-uncommon-status = No se descarga habitualmente
downloads-uncommon-title = Este archivo no se descarga habitualmente
downloads-uncommon-body = Pocas personas descargan este archivo, así que { -brand-short-name } no puede saber si el archivo es seguro. Permita la descarga solo si confía en el sitio del que procede el archivo.
downloads-unwanted-status = Puede ser software no deseado
downloads-unwanted-title = Este archivo puede ser software no deseado
downloads-unwanted-body = El software no deseado puede cambiar su dispositivo o sus ajustes de formas que usted no ha pedido.
downloads-insecure-status = Descargado sin cifrado
downloads-insecure-title = Este archivo ha llegado por una conexión sin cifrado
downloads-insecure-body = Alguien en su red podría haber cambiado el archivo por el camino. Si el sitio ofrece el archivo en una dirección https, descargue el archivo desde esa dirección.
downloads-harmful-status = Se sabe que es dañino
downloads-harmful-title = Este archivo puede dañar su dispositivo
downloads-harmful-body = Se sabe que este archivo es dañino.
