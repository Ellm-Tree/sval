# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Stahování
downloads-clear-list = Vymazat seznam
# The name of the switch between the two views below.
downloads-views-label = Zobrazit stahování
downloads-view-this-workspace = Tento Workspace
downloads-view-all-workspaces = Všechny Workspacy

## The panel with no downloads to list

downloads-empty-title = Zatím žádná stahování
downloads-empty-title-this-workspace = V tomto Workspacu nejsou žádná stahování
downloads-empty-body-any-workspace = V tomto seznamu se zobrazí soubory, které stáhnete v kterémkoli Workspacu.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = V tomto seznamu se zobrazí soubory, které stáhnete v tomto okně.
downloads-empty-body-elsewhere = V ostatních Workspacech nějaká stahování máte.
downloads-empty-show-all = Zobrazit všechny Workspacy

## The button beside a download, and the row's menu

downloads-action-show = Zobrazit ve složce
downloads-action-cancel = Zrušit stahování
downloads-action-retry = Zkusit znovu
downloads-action-review = Posoudit stahování
downloads-remove-from-list = Odebrat ze seznamu
downloads-menu-pause = Pozastavit
downloads-menu-resume = Pokračovat
downloads-menu-open = Otevřít
downloads-menu-go-to-page = Přejít na stránku stahování
downloads-menu-copy-link = Kopírovat odkaz na soubor
downloads-menu-delete-file = Smazat soubor

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Zahajuje se
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = Zbývá { $time }
downloads-status-left-rate = Zbývá { $time }, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Zbývá pár sekund
downloads-status-left-soon-rate = Zbývá pár sekund, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Otevře se za { $time }
downloads-status-opens-soon = Otevře se za pár sekund
downloads-status-opens-when-done = Otevře se po dokončení
downloads-status-paused = Pozastaveno, { $transfer }
downloads-status-done = Hotovo
downloads-status-done-size-site = { $size }, z { $site }
downloads-status-done-site = Z { $site }
downloads-status-missing = Soubor byl přesunut nebo chybí
downloads-status-deleted = Soubor byl smazán
downloads-status-failed = Stahování se nezdařilo
downloads-status-canceled = Zrušeno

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

downloads-from-workspace = Z Workspacu { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Z Workspacu { $name } (Workspace agenta)
downloads-from-deleted-workspace = Ze smazaného Workspacu
downloads-from-unknown-tab = Z panelu, který se aplikaci { -brand-short-name } nepodařilo najít
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Neznámý Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = Web { $site } se pokouší stáhnout více souborů.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Web { $site } má pro stahování nastaveno „Nikdy nepovolovat“.
downloads-stopped-status = Aplikace { -brand-short-name } stahování zastavila.
downloads-stopped-allow-once = Povolit jednou
downloads-stopped-always-allow = Vždy povolit
downloads-stopped-dont-allow = Nepovolit
downloads-stopped-never-allow = Nikdy nepovolovat
downloads-stopped-site-settings = Nastavení webu

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Zpět
downloads-review-learn-more = Zjistit více
downloads-review-delete = Smazat soubor
downloads-review-open = Otevřít soubor
downloads-review-allow = Povolit stahování
downloads-blocked-parental-status = Zablokováno rodičovskou kontrolou
downloads-blocked-parental-title = Zablokováno rodičovskou kontrolou
downloads-blocked-parental-body = Rodičovská kontrola na tomto zařízení tento soubor nepovoluje.
downloads-blocked-organization-status = Zablokováno vaší organizací
downloads-blocked-organization-title = Vaše organizace tento soubor zablokovala
downloads-blocked-organization-body = Bezpečnostní software vaší organizace tento soubor na tomto zařízení nepovoluje.
downloads-flagged-organization-status = Označeno vaší organizací
downloads-flagged-organization-title = Vaše organizace tento soubor označila
downloads-flagged-organization-body = Bezpečnostní software vaší organizace před tímto souborem varuje. Stahování povolte, jen pokud důvěřujete webu, ze kterého soubor pochází.
downloads-uncommon-status = Není běžně stahován
downloads-uncommon-title = Tento soubor není běžně stahován
downloads-uncommon-body = Tento soubor stahuje jen málo lidí, takže { -brand-short-name } nedokáže říct, jestli je bezpečný. Stahování povolte, jen pokud důvěřujete webu, ze kterého soubor pochází.
downloads-unwanted-status = Možná nežádoucí software
downloads-unwanted-title = Tento soubor může být nežádoucí software
downloads-unwanted-body = Nežádoucí software může změnit vaše zařízení nebo nastavení způsobem, o který jste nežádali.
downloads-insecure-status = Staženo bez šifrování
downloads-insecure-title = Tento soubor přišel nešifrovaným spojením
downloads-insecure-body = Někdo ve vaší síti mohl soubor cestou k vám změnit. Pokud web nabízí soubor na adrese https, stáhněte ho z ní.
downloads-harmful-status = Známý škodlivý soubor
downloads-harmful-title = Tento soubor může poškodit vaše zařízení
downloads-harmful-body = O tomto souboru je známo, že je škodlivý.
