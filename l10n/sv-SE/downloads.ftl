# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Nedladdningar
downloads-clear-list = Rensa lista
# The name of the switch between the two views below.
downloads-views-label = Visa nedladdningar från
downloads-view-this-workspace = Denna Workspace
downloads-view-all-workspaces = Alla Workspaces

## The panel with no downloads to list

downloads-empty-title = Inga nedladdningar än
downloads-empty-title-this-workspace = Inga nedladdningar i denna Workspace
downloads-empty-body-any-workspace = Filer som du laddar ner i någon Workspace visas i den här listan.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Filer som du laddar ner i det här fönstret visas i den här listan.
downloads-empty-body-elsewhere = Dina andra Workspaces har nedladdningar.
downloads-empty-show-all = Visa alla Workspaces

## The button beside a download, and the row's menu

downloads-action-show = Visa i mapp
downloads-action-cancel = Avbryt nedladdning
downloads-action-retry = Försök igen
downloads-action-review = Granska nedladdning
downloads-remove-from-list = Ta bort från lista
downloads-menu-pause = Pausa
downloads-menu-resume = Återuppta
downloads-menu-open = Öppna
downloads-menu-go-to-page = Gå till nedladdningssidan
downloads-menu-copy-link = Kopiera nedladdningslänk
downloads-menu-delete-file = Ta bort fil

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Startar
downloads-status-transfer-rate = { $transfer } med { $rate }
downloads-status-left = { $time } kvar
downloads-status-left-rate = { $time } kvar med { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Några sekunder kvar
downloads-status-left-soon-rate = Några sekunder kvar med { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Öppnas om { $time }
downloads-status-opens-soon = Öppnas om några sekunder
downloads-status-opens-when-done = Öppnas när den är klar
downloads-status-paused = Pausad vid { $transfer }
downloads-status-done = Klar
downloads-status-done-size-site = { $size } från { $site }
downloads-status-done-site = Från { $site }
downloads-status-missing = Filen har flyttats eller saknas
downloads-status-deleted = Filen har tagits bort
downloads-status-failed = Nedladdningen misslyckades
downloads-status-canceled = Avbruten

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
downloads-duration-hours = { $hours } tim
downloads-duration-hours-minutes = { $hours } tim { $minutes } min

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Från { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Från { $name } (agent-Workspace)
downloads-from-deleted-workspace = Från en Workspace som har tagits bort
downloads-from-unknown-tab = Från en flik som { -brand-short-name } inte kunde hitta
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Okänd Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } försöker ladda ner flera filer.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } är inställd på Tillåt aldrig för nedladdningar.
downloads-stopped-status = { -brand-short-name } stoppade nedladdningen.
downloads-stopped-allow-once = Tillåt en gång
downloads-stopped-always-allow = Tillåt alltid
downloads-stopped-dont-allow = Tillåt inte
downloads-stopped-never-allow = Tillåt aldrig
downloads-stopped-site-settings = Webbplatsinställningar

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Tillbaka
downloads-review-learn-more = Läs mer
downloads-review-delete = Ta bort fil
downloads-review-open = Öppna fil
downloads-review-allow = Tillåt nedladdning
downloads-blocked-parental-status = Blockerad av föräldrakontroll
downloads-blocked-parental-title = Blockerad av föräldrakontroll
downloads-blocked-parental-body = Föräldrakontrollen på den här enheten tillåter inte den här filen.
downloads-blocked-organization-status = Blockerad av din organisation
downloads-blocked-organization-title = Din organisation blockerade den här filen
downloads-blocked-organization-body = Din organisations säkerhetsprogram tillåter inte den här filen på den här enheten.
downloads-flagged-organization-status = Flaggad av din organisation
downloads-flagged-organization-title = Din organisation flaggade den här filen
downloads-flagged-organization-body = Din organisations säkerhetsprogram varnar för den här filen. Tillåt nedladdningen bara om du litar på webbplatsen som filen kom från.
downloads-uncommon-status = Laddas sällan ner
downloads-uncommon-title = Den här filen laddas sällan ner
downloads-uncommon-body = Få personer laddar ner den här filen, så { -brand-short-name } kan inte avgöra om filen är säker. Tillåt nedladdningen bara om du litar på webbplatsen som filen kom från.
downloads-unwanted-status = Kan vara oönskad programvara
downloads-unwanted-title = Den här filen kan vara oönskad programvara
downloads-unwanted-body = Oönskad programvara kan ändra din enhet eller dina inställningar på sätt som du inte har bett om.
downloads-insecure-status = Nedladdad utan kryptering
downloads-insecure-title = Den här filen kom via en anslutning utan kryptering
downloads-insecure-body = Någon i ditt nätverk kan ha ändrat filen på vägen till dig. Om webbplatsen erbjuder filen på en https-adress, ladda ner filen från den adressen.
downloads-harmful-status = Känd som skadlig
downloads-harmful-title = Den här filen kan skada din enhet
downloads-harmful-body = Den här filen är känd för att vara skadlig.
