# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Inna przeglądarka
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (pełne dane)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace bez nazwy
export-untitled-group = Grupa bez nazwy
# The title of the window that picks where to save the file.
export-pick-title = Eksport
# The names of the file, before its extension.
export-file-name = { -brand-short-name } dla { $browser } { $day }
export-file-name-complete = { -brand-short-name } dane { $day }
export-failed = Nie udało się zapisać pliku. Spróbuj w innym miejscu.
export-saved = Zapisano.
export-done = Gotowe
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Eksport do innej przeglądarki
export-lede = Każdy Workspace staje się folderem zakładek, a Ulubione trafiają na pasek ulubionych nowej przeglądarki.
export-targets-label = Przeglądarka, do której się przenosisz
export-choices-label = Co wyeksportować
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace’y
export-favorites = Ulubione
export-history = Historia
# Shown when export-target-complete is chosen.
export-complete-note = Plik zawiera wszystko, co { -brand-short-name } przechowuje na tym urządzeniu, odszyfrowane do zwykłego JSON-a: Workspace’y, Ulubione, historię i ustawienia. Plik nie zawiera żadnego klucza.
export-cancel = Anuluj
# The button that picks where to save the file.
export-confirm = Eksportuj…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = W Chrome wybierz Zakładki i listy › Importuj zakładki i ustawienia, potem Plik HTML z zakładkami, i wskaż ten plik.
export-notice-edge = W Edge otwórz Ustawienia › Profile › Importuj dane przeglądarki, wybierz Plik HTML z ulubionymi lub zakładkami i wskaż ten plik.
export-notice-edge-open = Aby otworzyć Workspace jako grupę kart, kliknij jego folder prawym przyciskiem i wybierz Otwórz wszystkie w nowej grupie kart. Aby zrobić z Workspace’a obszar roboczy Edge, otwórz folder w nowym oknie i wybierz Utwórz obszar roboczy.
export-notice-brave = W Brave wybierz Zakładki › Importuj zakładki i ustawienia, potem Plik HTML z zakładkami, i wskaż ten plik.
export-notice-vivaldi = W Vivaldi wybierz Plik › Importuj z aplikacji lub plików, potem Plik HTML z zakładkami, i wskaż ten plik.
export-notice-opera = W Operze otwórz Ustawienia › Importuj zakładki i ustawienia, wybierz Plik HTML z zakładkami i wskaż ten plik.
export-notice-arc = Arc importuje tylko z innej przeglądarki, więc najpierw zaimportuj ten plik do Chrome: Zakładki i listy › Importuj zakładki i ustawienia › Plik HTML z zakładkami. Potem w Arc zaimportuj dane z Chrome.
export-notice-dia = Dia importuje tylko z innej przeglądarki, więc najpierw zaimportuj ten plik do Chrome: Zakładki i listy › Importuj zakładki i ustawienia › Plik HTML z zakładkami. Potem w Dia zaimportuj dane z Chrome.
export-notice-firefox = W Firefoksie otwórz Ustawienia › Ogólne › Importuj dane, wybierz Zakładki z pliku HTML i wskaż ten plik.
export-notice-zen = W Zen otwórz Ustawienia › Ogólne › Importuj dane, wybierz Zakładki z pliku HTML i wskaż ten plik.
export-notice-safari = W Safari wybierz Plik › Importuj dane przeglądania z pliku lub folderu i wskaż ten plik.
export-notice-safari-open = Aby otworzyć Workspace jako grupę kart, kliknij jego folder z klawiszem Control i wybierz Otwórz w nowej grupie kart.
export-notice-other = Zaimportuj ten plik w ustawieniach zakładek swojej przeglądarki, tam gdzie można wskazać plik HTML z zakładkami.
export-notice-other-open = Każdy Workspace jest folderem, a jego grupy są folderami w środku.
export-notice-complete = Ten plik zawiera wszystko, co przechowuje { -brand-short-name }, w zwykłym JSON-ie, razem z opisem w pliku README.
export-notice-complete-keep = Ten plik nie jest zaszyfrowany, więc trzymaj go tam, gdzie dostęp masz tylko Ty.
# For Chrome and Brave.
export-notice-open-tab-group = Aby otworzyć Workspace jako grupę kart, kliknij jego folder prawym przyciskiem i wybierz Otwórz wszystkie w nowej grupie kart.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Każdy Workspace jest folderem ze swoimi kartami. Otwórz folder, aby odzyskać karty.
# For Arc and Dia.
export-notice-arrives-as-folder = Każdy Workspace trafia tam jako folder ze swoimi kartami.
# For Firefox and Zen.
export-notice-firefox-places = Ulubione trafiają na pasek zakładek, a każdy Workspace jest folderem w Pozostałych zakładkach.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Dzisiaj, { $time }
backup-when-yesterday = Wczoraj, { $time }
backup-when-day = { $day }, { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, przy otwarciu { -brand-short-name(case: "gen") }
backup-label-before-delete = { $when }, przed usunięciem grupy lub Workspace’a
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspace’y
       *[many] { $workspaces } Workspace’ów
    }, { $tabs ->
        [one] { $tabs } karta
        [few] { $tabs } karty
       *[many] { $tabs } kart
    }
backup-none-title = { -brand-short-name } nie ma kopii zapasowych do przywrócenia
backup-none-body = { -brand-short-name } tworzy kopię zapasową Twoich Workspace’ów raz dziennie.
backup-ok = OK
backup-restore-title = Przywrócić Twoje Workspace’y?
backup-restore-body = Zastępuje Twoje Workspace’y wybraną kopią zapasową na wszystkich urządzeniach. { -brand-short-name } najpierw utworzy kopię zapasową obecnych Workspace’ów, żeby można było to cofnąć.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } uruchomi się ponownie z Workspace’ami z wybranej kopii zapasowej.
# The label of the list of backups.
backup-choices-label = Kopia zapasowa z
backup-restore = Przywróć
backup-failed-title = { -brand-short-name } nie mógł przywrócić kopii zapasowej
backup-failed-body = Twoje Workspace’y się nie zmieniły.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Odcisk { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Zapisz klucz synchronizacji
# The name of the saved file, before its extension.
backup-key-file-name = Klucz synchronizacji { -brand-short-name(case: "gen") }
# The first line of the saved file.
backup-key-file-title = Klucz synchronizacji { -brand-short-name(case: "gen") }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Klucz synchronizacji odblokowuje Twoje synchronizowane Workspace’y { -brand-short-name(case: "gen") }. Klucz synchronizacji mają tylko Twoje urządzenia. Trzymaj klucz synchronizacji w bezpiecznej notatce w menedżerze haseł. Nigdy nie trzymaj klucza synchronizacji w folderze synchronizacji. Jeśli stracisz wszystkie urządzenia, skonfiguruj { -brand-short-name(case: "acc") } na nowym urządzeniu. Wybierz „Używam { -brand-short-name(case: "gen") } na innym urządzeniu”, potem folder synchronizacji, a potem „Przywróć z kopii zapasowej”. Wklej powyższy kod.
backup-key-save-failed = { -brand-short-name } nie mógł zapisać klucza synchronizacji w wybranym miejscu. Wybierz inne miejsce albo skopiuj klucz synchronizacji.
# Shown on the Copy button once the key is copied.
backup-key-copied = Skopiowano
backup-key-copied-status = { -brand-short-name } skopiował klucz synchronizacji. Wklej klucz synchronizacji do bezpiecznej notatki w menedżerze haseł.
backup-key-refused = { -brand-short-name } nie może zapisać klucza synchronizacji w folderze synchronizacji. Każdy, kto może otworzyć folder synchronizacji, mógłby tym kluczem odczytać Twoje Workspace’y. Wybierz inne miejsce.
backup-key-warned = { -brand-short-name } zapisał klucz synchronizacji. Plik jest na tym samym koncie w chmurze co folder synchronizacji. Każdy, kto dostanie się na to konto, mógłby odczytać Twoje Workspace’y. Menedżer haseł to bezpieczniejsze miejsce na klucz synchronizacji.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Zrób kopię zapasową klucza synchronizacji
backup-key-body = Klucz synchronizacji odblokowuje Twoje synchronizowane Workspace’y. Klucz synchronizacji mają tylko Twoje urządzenia. Trzymaj kopię w bezpiecznym miejscu.
# The button that copies the sync key.
backup-key-copy = Kopiuj
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Trzymaj klucz synchronizacji w menedżerze haseł
backup-key-step-copy = Naciśnij Kopiuj.
backup-key-step-note = W 1Password, Bitwarden, aplikacji Hasła firmy Apple lub innym menedżerze haseł utwórz bezpieczną notatkę o nazwie „Klucz synchronizacji { -brand-short-name(case: "gen") }”. Wklej kod do notatki.
backup-key-step-restore = Jeśli stracisz wszystkie urządzenia, skonfiguruj { -brand-short-name(case: "acc") } na nowym urządzeniu. Wybierz folder synchronizacji, a potem „Przywróć z kopii zapasowej”.
backup-key-other-ways = Klucz synchronizacji możesz też zapisać do pliku albo wydrukować. Nigdy nie trzymaj klucza synchronizacji w folderze synchronizacji.
backup-key-print = Drukuj…
backup-key-save = Zapisz do pliku…
backup-key-done = Gotowe
