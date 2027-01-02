# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Letöltések
downloads-clear-list = Lista törlése
# The name of the switch between the two views below.
downloads-views-label = Letöltések megjelenítése innen
downloads-view-this-workspace = Ez a Workspace
downloads-view-all-workspaces = Minden Workspace

## The panel with no downloads to list

downloads-empty-title = Még nincs letöltés
downloads-empty-title-this-workspace = Ebben a Workspace-ben nincs letöltés
downloads-empty-body-any-workspace = Itt jelennek meg a bármelyik Workspace-ben letöltött fájlok.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Itt jelennek meg az ebben az ablakban letöltött fájlok.
downloads-empty-body-elsewhere = A többi Workspace-ében vannak letöltések.
downloads-empty-show-all = Minden Workspace megjelenítése

## The button beside a download, and the row's menu

downloads-action-show = Megjelenítés mappában
downloads-action-cancel = Letöltés megszakítása
downloads-action-retry = Újrapróbálkozás
downloads-action-review = Letöltés áttekintése
downloads-remove-from-list = Eltávolítás a listáról
downloads-menu-pause = Szünet
downloads-menu-resume = Folytatás
downloads-menu-open = Megnyitás
downloads-menu-go-to-page = Ugrás a letöltési oldalra
downloads-menu-copy-link = Letöltési hivatkozás másolása
downloads-menu-delete-file = Fájl törlése

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Indítás
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = { $time } van hátra
downloads-status-left-rate = { $time } van hátra, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Néhány másodperc van hátra
downloads-status-left-soon-rate = Néhány másodperc van hátra, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Megnyílik { $time } múlva
downloads-status-opens-soon = Megnyílik néhány másodperc múlva
downloads-status-opens-when-done = Megnyílik, ha elkészült
downloads-status-paused = Szüneteltetve: { $transfer }
downloads-status-done = Kész
downloads-status-done-size-site = { $size } – { $site }
downloads-status-done-site = Forrás: { $site }
downloads-status-missing = A fájlt áthelyezték, vagy hiányzik
downloads-status-deleted = A fájl törölve
downloads-status-failed = A letöltés sikertelen
downloads-status-canceled = Megszakítva

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/s
downloads-duration-seconds = { $seconds } mp
downloads-duration-minutes = { $minutes } perc
downloads-duration-hours = { $hours } óra
downloads-duration-hours-minutes = { $hours } óra { $minutes } perc

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Innen: { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Innen: { $name } (ügynök-Workspace)
downloads-from-deleted-workspace = Egy törölt Workspace-ből
downloads-from-unknown-tab = Egy olyan lapról, amelyet a { -brand-short-name } nem talált meg
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Ismeretlen Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = A(z) { $site } több fájlt próbál letölteni.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = A(z) { $site } letöltéseinek beállítása: Sosem engedélyezze.
downloads-stopped-status = A { -brand-short-name } leállította a letöltést.
downloads-stopped-allow-once = Engedélyezés egyszer
downloads-stopped-always-allow = Mindig engedélyezze
downloads-stopped-dont-allow = Tiltás
downloads-stopped-never-allow = Sosem engedélyezze
downloads-stopped-site-settings = Webhelybeállítások

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Vissza
downloads-review-learn-more = További tudnivalók
downloads-review-delete = Fájl törlése
downloads-review-open = Fájl megnyitása
downloads-review-allow = Letöltés engedélyezése
downloads-blocked-parental-status = A szülői felügyelet blokkolta
downloads-blocked-parental-title = A szülői felügyelet blokkolta
downloads-blocked-parental-body = Az eszköz szülői felügyelete nem engedélyezi ezt a fájlt.
downloads-blocked-organization-status = A szervezete blokkolta
downloads-blocked-organization-title = Ezt a fájlt a szervezete blokkolta
downloads-blocked-organization-body = A szervezete biztonsági szoftvere nem engedélyezi ezt a fájlt ezen az eszközön.
downloads-flagged-organization-status = A szervezete megjelölte
downloads-flagged-organization-title = Ezt a fájlt a szervezete megjelölte
downloads-flagged-organization-body = A szervezete biztonsági szoftvere figyelmeztet erre a fájlra. Csak akkor engedélyezze a letöltést, ha megbízik a webhelyben, ahonnan a fájl származik.
downloads-uncommon-status = Ritkán letöltött fájl
downloads-uncommon-title = Ezt a fájlt ritkán töltik le
downloads-uncommon-body = Ezt a fájlt kevesen töltik le, ezért a { -brand-short-name } nem tudja megállapítani, hogy biztonságos-e. Csak akkor engedélyezze a letöltést, ha megbízik a webhelyben, ahonnan a fájl származik.
downloads-unwanted-status = Kéretlen szoftver lehet
downloads-unwanted-title = Ez a fájl kéretlen szoftver lehet
downloads-unwanted-body = A kéretlen szoftver úgy változtathatja meg az eszközét vagy a beállításait, ahogyan Ön nem kérte.
downloads-insecure-status = Titkosítás nélkül letöltve
downloads-insecure-title = Ez a fájl titkosítatlan kapcsolaton érkezett
downloads-insecure-body = A hálózatán valaki útközben módosíthatta a fájlt. Ha a webhely https-címen is kínálja a fájlt, onnan töltse le.
downloads-harmful-status = Ismerten ártalmas
downloads-harmful-title = Ez a fájl kárt tehet az eszközében
downloads-harmful-body = Erről a fájlról ismert, hogy ártalmas.
