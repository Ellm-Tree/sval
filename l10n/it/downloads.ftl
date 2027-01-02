# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Download
downloads-clear-list = Svuota elenco
# The name of the switch between the two views below.
downloads-views-label = Mostra i download di
downloads-view-this-workspace = Questo Workspace
downloads-view-all-workspaces = Tutti i Workspace

## The panel with no downloads to list

downloads-empty-title = Ancora nessun download
downloads-empty-title-this-workspace = Nessun download in questo Workspace
downloads-empty-body-any-workspace = I file che scarichi in qualsiasi Workspace compaiono in questo elenco.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = I file che scarichi in questa finestra compaiono in questo elenco.
downloads-empty-body-elsewhere = Gli altri tuoi Workspace hanno dei download.
downloads-empty-show-all = Mostra tutti i Workspace

## The button beside a download, and the row's menu

downloads-action-show = Mostra nella cartella
downloads-action-cancel = Annulla download
downloads-action-retry = Riprova
downloads-action-review = Esamina download
downloads-remove-from-list = Rimuovi dall’elenco
downloads-menu-pause = Pausa
downloads-menu-resume = Riprendi
downloads-menu-open = Apri
downloads-menu-go-to-page = Vai alla pagina di download
downloads-menu-copy-link = Copia link del download
downloads-menu-delete-file = Elimina file

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Avvio
downloads-status-transfer-rate = { $transfer } a { $rate }
downloads-status-left = Ancora { $time }
downloads-status-left-rate = Ancora { $time } a { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Ancora pochi secondi
downloads-status-left-soon-rate = Ancora pochi secondi a { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Si apre tra { $time }
downloads-status-opens-soon = Si apre tra pochi secondi
downloads-status-opens-when-done = Si apre al termine
downloads-status-paused = In pausa a { $transfer }
downloads-status-done = Completato
downloads-status-done-size-site = { $size } da { $site }
downloads-status-done-site = Da { $site }
downloads-status-missing = File spostato o mancante
downloads-status-deleted = File eliminato
downloads-status-failed = Download non riuscito
downloads-status-canceled = Annullato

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

downloads-from-workspace = Da { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Da { $name } (Workspace di un agente)
downloads-from-deleted-workspace = Da un Workspace che è stato eliminato
downloads-from-unknown-tab = Da una scheda che { -brand-short-name } non è riuscito a trovare
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Workspace sconosciuto

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } sta tentando di scaricare più file.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Per { $site } i download sono impostati su “Non consentire mai”.
downloads-stopped-status = { -brand-short-name } ha interrotto il download.
downloads-stopped-allow-once = Consenti una volta
downloads-stopped-always-allow = Consenti sempre
downloads-stopped-dont-allow = Non consentire
downloads-stopped-never-allow = Non consentire mai
downloads-stopped-site-settings = Impostazioni del sito

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Indietro
downloads-review-learn-more = Ulteriori informazioni
downloads-review-delete = Elimina file
downloads-review-open = Apri file
downloads-review-allow = Consenti download
downloads-blocked-parental-status = Bloccato dal controllo parentale
downloads-blocked-parental-title = Bloccato dal controllo parentale
downloads-blocked-parental-body = Il controllo parentale su questo dispositivo non consente questo file.
downloads-blocked-organization-status = Bloccato dalla tua organizzazione
downloads-blocked-organization-title = La tua organizzazione ha bloccato questo file
downloads-blocked-organization-body = Il software di sicurezza della tua organizzazione non consente questo file su questo dispositivo.
downloads-flagged-organization-status = Segnalato dalla tua organizzazione
downloads-flagged-organization-title = La tua organizzazione ha segnalato questo file
downloads-flagged-organization-body = Il software di sicurezza della tua organizzazione mette in guardia da questo file. Consenti il download solo se ti fidi del sito da cui proviene il file.
downloads-uncommon-status = Scaricato raramente
downloads-uncommon-title = Questo file viene scaricato raramente
downloads-uncommon-body = Poche persone scaricano questo file, quindi { -brand-short-name } non può stabilire se il file è sicuro. Consenti il download solo se ti fidi del sito da cui proviene il file.
downloads-unwanted-status = Potrebbe essere software indesiderato
downloads-unwanted-title = Questo file potrebbe essere software indesiderato
downloads-unwanted-body = Il software indesiderato può modificare il dispositivo o le impostazioni in modi che non hai richiesto.
downloads-insecure-status = Scaricato senza crittografia
downloads-insecure-title = Questo file è arrivato tramite una connessione non crittografata
downloads-insecure-body = Qualcuno sulla tua rete potrebbe aver modificato il file durante il trasferimento. Se il sito offre il file a un indirizzo https, scarica il file da quell’indirizzo.
downloads-harmful-status = Notoriamente dannoso
downloads-harmful-title = Questo file può danneggiare il dispositivo
downloads-harmful-body = Questo file è notoriamente dannoso.
