# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Downloads
downloads-clear-list = Lijst wissen
# The name of the switch between the two views below.
downloads-views-label = Downloads tonen van
downloads-view-this-workspace = Deze Workspace
downloads-view-all-workspaces = Alle Workspaces

## The panel with no downloads to list

downloads-empty-title = Nog geen downloads
downloads-empty-title-this-workspace = Geen downloads in deze Workspace
downloads-empty-body-any-workspace = Bestanden die u in een Workspace downloadt, verschijnen in deze lijst.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Bestanden die u in dit venster downloadt, verschijnen in deze lijst.
downloads-empty-body-elsewhere = Uw andere Workspaces hebben downloads.
downloads-empty-show-all = Alle Workspaces tonen

## The button beside a download, and the row's menu

downloads-action-show = In map tonen
downloads-action-cancel = Download annuleren
downloads-action-retry = Opnieuw proberen
downloads-action-review = Download beoordelen
downloads-remove-from-list = Verwijderen uit lijst
downloads-menu-pause = Pauzeren
downloads-menu-resume = Hervatten
downloads-menu-open = Openen
downloads-menu-go-to-page = Naar downloadpagina gaan
downloads-menu-copy-link = Downloadkoppeling kopiëren
downloads-menu-delete-file = Bestand verwijderen

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Starten
downloads-status-transfer-rate = { $transfer } met { $rate }
downloads-status-left = Nog { $time }
downloads-status-left-rate = Nog { $time } met { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Nog enkele seconden
downloads-status-left-soon-rate = Nog enkele seconden met { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Wordt over { $time } geopend
downloads-status-opens-soon = Wordt over enkele seconden geopend
downloads-status-opens-when-done = Wordt geopend wanneer gereed
downloads-status-paused = Gepauzeerd bij { $transfer }
downloads-status-done = Gereed
downloads-status-done-size-site = { $size } van { $site }
downloads-status-done-site = Van { $site }
downloads-status-missing = Bestand verplaatst of ontbreekt
downloads-status-deleted = Bestand verwijderd
downloads-status-failed = Download mislukt
downloads-status-canceled = Geannuleerd

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/s
downloads-duration-seconds = { $seconds } sec.
downloads-duration-minutes = { $minutes } min.
downloads-duration-hours = { $hours } uur
downloads-duration-hours-minutes = { $hours } uur { $minutes } min.

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Van { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Van { $name } (agent-Workspace)
downloads-from-deleted-workspace = Van een Workspace die is verwijderd
downloads-from-unknown-tab = Van een tabblad dat { -brand-short-name } niet kon vinden
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Onbekende Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } probeert meerdere bestanden te downloaden.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Voor { $site } is bij downloads ‘Nooit toestaan’ ingesteld.
downloads-stopped-status = { -brand-short-name } heeft de download gestopt.
downloads-stopped-allow-once = Eenmalig toestaan
downloads-stopped-always-allow = Altijd toestaan
downloads-stopped-dont-allow = Niet toestaan
downloads-stopped-never-allow = Nooit toestaan
downloads-stopped-site-settings = Website-instellingen

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Terug
downloads-review-learn-more = Meer info
downloads-review-delete = Bestand verwijderen
downloads-review-open = Bestand openen
downloads-review-allow = Download toestaan
downloads-blocked-parental-status = Geblokkeerd door ouderlijk toezicht
downloads-blocked-parental-title = Geblokkeerd door ouderlijk toezicht
downloads-blocked-parental-body = Ouderlijk toezicht op dit apparaat staat dit bestand niet toe.
downloads-blocked-organization-status = Geblokkeerd door uw organisatie
downloads-blocked-organization-title = Uw organisatie heeft dit bestand geblokkeerd
downloads-blocked-organization-body = De beveiligingssoftware van uw organisatie staat dit bestand niet toe op dit apparaat.
downloads-flagged-organization-status = Gemarkeerd door uw organisatie
downloads-flagged-organization-title = Uw organisatie heeft dit bestand gemarkeerd
downloads-flagged-organization-body = De beveiligingssoftware van uw organisatie waarschuwt voor dit bestand. Sta de download alleen toe als u de website vertrouwt waar het bestand vandaan komt.
downloads-uncommon-status = Wordt niet vaak gedownload
downloads-uncommon-title = Dit bestand wordt niet vaak gedownload
downloads-uncommon-body = Weinig mensen downloaden dit bestand, dus { -brand-short-name } kan niet bepalen of het bestand veilig is. Sta de download alleen toe als u de website vertrouwt waar het bestand vandaan komt.
downloads-unwanted-status = Mogelijk ongewenste software
downloads-unwanted-title = Dit bestand is mogelijk ongewenste software
downloads-unwanted-body = Ongewenste software kan uw apparaat of uw instellingen wijzigen op manieren waar u niet om hebt gevraagd.
downloads-insecure-status = Gedownload zonder versleuteling
downloads-insecure-title = Dit bestand kwam via een verbinding zonder versleuteling
downloads-insecure-body = Iemand op uw netwerk kan het bestand onderweg naar u hebben gewijzigd. Als de website het bestand op een https-adres aanbiedt, download het bestand dan van dat adres.
downloads-harmful-status = Bekend als schadelijk
downloads-harmful-title = Dit bestand kan uw apparaat beschadigen
downloads-harmful-body = Van dit bestand is bekend dat het schadelijk is.
