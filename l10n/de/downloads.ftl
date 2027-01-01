# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Downloads
downloads-clear-list = Liste leeren
# The name of the switch between the two views below.
downloads-views-label = Angezeigte Downloads
downloads-view-this-workspace = Dieser Workspace
downloads-view-all-workspaces = Alle Workspaces

## The panel with no downloads to list

downloads-empty-title = Noch keine Downloads
downloads-empty-title-this-workspace = Keine Downloads in diesem Workspace
downloads-empty-body-any-workspace = Dateien, die Sie in einem beliebigen Workspace herunterladen, erscheinen in dieser Liste.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Dateien, die Sie in diesem Fenster herunterladen, erscheinen in dieser Liste.
downloads-empty-body-elsewhere = Ihre anderen Workspaces enthalten Downloads.
downloads-empty-show-all = Alle Workspaces anzeigen

## The button beside a download, and the row's menu

downloads-action-show = In Ordner anzeigen
downloads-action-cancel = Download abbrechen
downloads-action-retry = Erneut versuchen
downloads-action-review = Download überprüfen
downloads-remove-from-list = Aus Liste entfernen
downloads-menu-pause = Pause
downloads-menu-resume = Fortsetzen
downloads-menu-open = Öffnen
downloads-menu-go-to-page = Zur Download-Seite gehen
downloads-menu-copy-link = Download-Link kopieren
downloads-menu-delete-file = Datei löschen

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Wird gestartet
downloads-status-transfer-rate = { $transfer } mit { $rate }
downloads-status-left = Noch { $time }
downloads-status-left-rate = Noch { $time } mit { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Noch wenige Sekunden
downloads-status-left-soon-rate = Noch wenige Sekunden mit { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Wird in { $time } geöffnet
downloads-status-opens-soon = Wird in wenigen Sekunden geöffnet
downloads-status-opens-when-done = Wird nach Abschluss geöffnet
downloads-status-paused = Pausiert bei { $transfer }
downloads-status-done = Fertig
downloads-status-done-size-site = { $size } von { $site }
downloads-status-done-site = Von { $site }
downloads-status-missing = Datei verschoben oder nicht vorhanden
downloads-status-deleted = Datei gelöscht
downloads-status-failed = Download fehlgeschlagen
downloads-status-canceled = Abgebrochen

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/s
downloads-duration-seconds = { $seconds } Sek.
downloads-duration-minutes = { $minutes } Min.
downloads-duration-hours = { $hours } Std.
downloads-duration-hours-minutes = { $hours } Std. { $minutes } Min.

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Aus dem Workspace „{ $name }“
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Aus dem Agenten-Workspace „{ $name }“
downloads-from-deleted-workspace = Aus einem gelöschten Workspace
downloads-from-unknown-tab = Aus einem Tab, den { -brand-short-name } nicht finden konnte
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Unbekannter Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } versucht, mehrere Dateien herunterzuladen.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Für { $site } ist bei Downloads „Nie erlauben“ festgelegt.
downloads-stopped-status = { -brand-short-name } hat den Download gestoppt.
downloads-stopped-allow-once = Einmal erlauben
downloads-stopped-always-allow = Immer erlauben
downloads-stopped-dont-allow = Nicht erlauben
downloads-stopped-never-allow = Nie erlauben
downloads-stopped-site-settings = Website-Einstellungen

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Zurück
downloads-review-learn-more = Weitere Informationen
downloads-review-delete = Datei löschen
downloads-review-open = Datei öffnen
downloads-review-allow = Download erlauben
downloads-blocked-parental-status = Blockiert durch Jugendschutz
downloads-blocked-parental-title = Blockiert durch Jugendschutz
downloads-blocked-parental-body = Der Jugendschutz auf diesem Gerät erlaubt diese Datei nicht.
downloads-blocked-organization-status = Von Ihrer Organisation blockiert
downloads-blocked-organization-title = Ihre Organisation hat diese Datei blockiert
downloads-blocked-organization-body = Die Sicherheitssoftware Ihrer Organisation erlaubt diese Datei auf diesem Gerät nicht.
downloads-flagged-organization-status = Von Ihrer Organisation als unsicher gemeldet
downloads-flagged-organization-title = Ihre Organisation hat diese Datei als unsicher gemeldet
downloads-flagged-organization-body = Die Sicherheitssoftware Ihrer Organisation warnt vor dieser Datei. Erlauben Sie den Download nur, wenn Sie der Website vertrauen, von der die Datei stammt.
downloads-uncommon-status = Selten heruntergeladen
downloads-uncommon-title = Diese Datei wird selten heruntergeladen
downloads-uncommon-body = Nur wenige Personen laden diese Datei herunter, daher kann { -brand-short-name } nicht beurteilen, ob die Datei sicher ist. Erlauben Sie den Download nur, wenn Sie der Website vertrauen, von der die Datei stammt.
downloads-unwanted-status = Möglicherweise unerwünschte Software
downloads-unwanted-title = Diese Datei ist möglicherweise unerwünschte Software
downloads-unwanted-body = Unerwünschte Software kann Ihr Gerät oder Ihre Einstellungen auf eine Weise ändern, die Sie nicht gewollt haben.
downloads-insecure-status = Ohne Verschlüsselung heruntergeladen
downloads-insecure-title = Diese Datei kam über eine Verbindung ohne Verschlüsselung
downloads-insecure-body = Jemand in Ihrem Netzwerk könnte die Datei auf dem Weg zu Ihnen verändert haben. Wenn die Website die Datei unter einer https-Adresse anbietet, laden Sie die Datei von dieser Adresse herunter.
downloads-harmful-status = Als schädlich bekannt
downloads-harmful-title = Diese Datei kann Ihrem Gerät schaden
downloads-harmful-body = Diese Datei ist als schädlich bekannt.
