# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Pobrane
downloads-clear-list = Wyczyść listę
# The name of the switch between the two views below.
downloads-views-label = Pokaż pobrane z
downloads-view-this-workspace = Ten Workspace
downloads-view-all-workspaces = Wszystkie Workspace’y

## The panel with no downloads to list

downloads-empty-title = Nie ma jeszcze pobranych plików
downloads-empty-title-this-workspace = Brak pobranych plików w tym Workspace’ie
downloads-empty-body-any-workspace = Na tej liście pojawiają się pliki pobrane w dowolnym Workspace’ie.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Na tej liście pojawiają się pliki pobrane w tym oknie.
downloads-empty-body-elsewhere = W Twoich innych Workspace’ach są pobrane pliki.
downloads-empty-show-all = Pokaż wszystkie Workspace’y

## The button beside a download, and the row's menu

downloads-action-show = Pokaż w folderze
downloads-action-cancel = Anuluj pobieranie
downloads-action-retry = Spróbuj ponownie
downloads-action-review = Sprawdź pobrany plik
downloads-remove-from-list = Usuń z listy
downloads-menu-pause = Wstrzymaj
downloads-menu-resume = Wznów
downloads-menu-open = Otwórz
downloads-menu-go-to-page = Przejdź do strony pobierania
downloads-menu-copy-link = Kopiuj odnośnik pobierania
downloads-menu-delete-file = Usuń plik

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Rozpoczynanie
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = Pozostało { $time }
downloads-status-left-rate = Pozostało { $time }, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Pozostało kilka sekund
downloads-status-left-soon-rate = Pozostało kilka sekund, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Otwarcie za { $time }
downloads-status-opens-soon = Otwarcie za kilka sekund
downloads-status-opens-when-done = Otwarcie po pobraniu
downloads-status-paused = Wstrzymano przy { $transfer }
downloads-status-done = Ukończono
downloads-status-done-size-site = { $size } z witryny { $site }
downloads-status-done-site = Z witryny { $site }
downloads-status-missing = Plik przeniesiono lub go brakuje
downloads-status-deleted = Plik usunięto
downloads-status-failed = Pobieranie się nie powiodło
downloads-status-canceled = Anulowano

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
downloads-duration-hours = { $hours } godz.
downloads-duration-hours-minutes = { $hours } godz. { $minutes } min

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Z Workspace’a „{ $name }”
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Z Workspace’a „{ $name }” (Workspace agenta)
downloads-from-deleted-workspace = Z usuniętego Workspace’a
downloads-from-unknown-tab = Z karty, której { -brand-short-name } nie mógł znaleźć
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Nieznany Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = Witryna { $site } próbuje pobrać wiele plików.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Dla witryny { $site } ustawiono „Nigdy nie zezwalaj” na pobieranie.
downloads-stopped-status = { -brand-short-name } zatrzymał pobieranie.
downloads-stopped-allow-once = Zezwól raz
downloads-stopped-always-allow = Zawsze zezwalaj
downloads-stopped-dont-allow = Nie zezwalaj
downloads-stopped-never-allow = Nigdy nie zezwalaj
downloads-stopped-site-settings = Ustawienia witryny

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Wstecz
downloads-review-learn-more = Więcej informacji
downloads-review-delete = Usuń plik
downloads-review-open = Otwórz plik
downloads-review-allow = Zezwól na pobranie
downloads-blocked-parental-status = Zablokowane przez kontrolę rodzicielską
downloads-blocked-parental-title = Zablokowane przez kontrolę rodzicielską
downloads-blocked-parental-body = Kontrola rodzicielska na tym urządzeniu nie zezwala na ten plik.
downloads-blocked-organization-status = Zablokowane przez Twoją organizację
downloads-blocked-organization-title = Twoja organizacja zablokowała ten plik
downloads-blocked-organization-body = Oprogramowanie zabezpieczające Twojej organizacji nie zezwala na ten plik na tym urządzeniu.
downloads-flagged-organization-status = Oznaczone przez Twoją organizację
downloads-flagged-organization-title = Twoja organizacja oznaczyła ten plik
downloads-flagged-organization-body = Oprogramowanie zabezpieczające Twojej organizacji ostrzega przed tym plikiem. Zezwól na pobranie tylko wtedy, gdy ufasz witrynie, z której pochodzi plik.
downloads-uncommon-status = Rzadko pobierany
downloads-uncommon-title = Ten plik jest rzadko pobierany
downloads-uncommon-body = Mało kto pobiera ten plik, więc { -brand-short-name } nie może ocenić, czy plik jest bezpieczny. Zezwól na pobranie tylko wtedy, gdy ufasz witrynie, z której pochodzi plik.
downloads-unwanted-status = Może to być niechciane oprogramowanie
downloads-unwanted-title = Ten plik może być niechcianym oprogramowaniem
downloads-unwanted-body = Niechciane oprogramowanie może zmienić Twoje urządzenie lub ustawienia w sposób, o który nie prosisz.
downloads-insecure-status = Pobrano bez szyfrowania
downloads-insecure-title = Ten plik pobrano przez połączenie bez szyfrowania
downloads-insecure-body = Ktoś w Twojej sieci mógł zmienić plik po drodze do Ciebie. Jeśli witryna udostępnia ten plik pod adresem https, pobierz plik spod tego adresu.
downloads-harmful-status = Znany jako szkodliwy
downloads-harmful-title = Ten plik może zaszkodzić Twojemu urządzeniu
downloads-harmful-body = Wiadomo, że ten plik jest szkodliwy.
