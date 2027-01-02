# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Szukanie innych przeglądarek…
import-none-found = Na tym urządzeniu nie znaleziono innych przeglądarek.
# The name of the list of browsers.
import-sources-label = Przeglądarki
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Znaleziono { $count } przeglądarkę, z której można importować.
        [few] Znaleziono { $count } przeglądarki, z których można importować.
       *[many] Znaleziono { $count } przeglądarek, z których można importować.
    }
import-add-file = Importuj plik zakładek…
# "Export" is a command in the other browser.
import-add-file-hint = Aby uzyskać plik zakładek, otwórz menedżera zakładek w swojej drugiej przeglądarce i wybierz Eksportuj.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Importuj plik zakładek
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Eksport z Arc
import-could-not-read = Nie udało się odczytać pliku { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace’y
import-term-workspaces-meaning = Grupy kart, na przykład jedna do pracy i jedna do spraw domowych.
import-term-favorites = Ulubione
import-term-favorites-meaning = Odnośniki, które otworzysz z każdego Workspace’a.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Plik zakładek
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Ukryj szczegóły: { $title }
import-row-show-details = Pokaż szczegóły: { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Aby importować z przeglądarki { $browser }, zezwól { -brand-short-name(case: "dat") } w Ustawienia systemowe › Prywatność i ochrona › Pełny dostęp do dysku.
import-row-open-system-settings = Otwórz Ustawienia systemowe
import-row-unreadable-file = Nie udało się odczytać tego pliku.
import-row-unreadable-browser = Nie udało się odczytać tej przeglądarki.
import-row-quit-first = Nie można odczytać przeglądarki { $browser }, gdy jest otwarta. Zakończ { $browser } i spróbuj ponownie.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
        [few] { $windows } Workspace’y
       *[many] { $windows } Workspace’ów
    }, { $tabs ->
        [one] { $tabs } karta
        [few] { $tabs } karty
       *[many] { $tabs } kart
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
        [few] { $windows } Workspace’y
       *[many] { $windows } Workspace’ów
    }, { $tabs ->
        [one] { $tabs } karta
        [few] { $tabs } karty
       *[many] { $tabs } kart
    }, { $bookmarks ->
        [one] { $bookmarks } zakładka
        [few] { $bookmarks } zakładki
       *[many] { $bookmarks } zakładek
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
        [few] { $windows } Space’y
       *[many] { $windows } Space’ów
    }, { $tabs ->
        [one] { $tabs } karta
        [few] { $tabs } karty
       *[many] { $tabs } kart
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
        [few] { $windows } Space’y
       *[many] { $windows } Space’ów
    }, { $tabs ->
        [one] { $tabs } karta
        [few] { $tabs } karty
       *[many] { $tabs } kart
    }, { $bookmarks ->
        [one] { $bookmarks } zakładka
        [few] { $bookmarks } zakładki
       *[many] { $bookmarks } zakładek
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } zakładka
        [few] { $bookmarks } zakładki
       *[many] { $bookmarks } zakładek
    }
import-summary-nothing = Nie ma nic do zaimportowania
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } zakładka. Otwarte karty są zaszyfrowane.
        [few] { $bookmarks } zakładki. Otwarte karty są zaszyfrowane.
       *[many] { $bookmarks } zakładek. Otwarte karty są zaszyfrowane.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Nie udało się odczytać { $count } profilu.
        [few] { $summary }. Nie udało się odczytać { $count } profili.
       *[many] { $summary }. Nie udało się odczytać { $count } profili.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Zakończ { $browser } i spróbuj ponownie.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Nie udało się odczytać { $count } profilu. Zakończ { $browser } i spróbuj ponownie.
        [few] { $summary }. Nie udało się odczytać { $count } profili. Zakończ { $browser } i spróbuj ponownie.
       *[many] { $summary }. Nie udało się odczytać { $count } profili. Zakończ { $browser } i spróbuj ponownie.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = „{ $name }”
import-folded-no-workspace = Bez Workspace’a
import-folded-no-space = Bez Space’a
import-folded-workspaces = Workspace’y: { $kept } z { $total }
import-folded-spaces = Space’y: { $kept } z { $total }
import-folded-bookmarks-favorites = Zakładki do Ulubionych
import-folded-bookmarks-favorites-later = zakładki do Ulubionych
import-folded-bookmarks-workspace = Zakładki do „{ $name }”
import-folded-bookmarks-workspace-later = zakładki do „{ $name }”
import-folded-no-bookmarks = Bez zakładek
import-folded-no-bookmarks-later = bez zakładek
import-folded-history = Historia
import-folded-history-later = historia
import-folded-no-history = Bez historii
import-folded-no-history-later = bez historii
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = Przeglądarka { $browser } szyfruje otwarte karty, więc te karty się nie importują. Aby je przenieść: w przeglądarce { $browser } wybierz Dodaj wszystkie karty do zakładek…, a potem zaimportuj ten folder do Workspace’a.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace’y
import-windows-title-spaces = Każdy Space staje się Workspace’em
import-isolated-hint = Izolowane Workspace’y mają własne logowania. Witryna w jednym nie wie, że w innym jesteś na tej samej witrynie po zalogowaniu.
# A switch on each Workspace's line.
import-isolated = Izolowany
import-isolated-title = Izolowany: witryny tutaj nie widzą logowań z innych Workspace’ów
# The names of the field that holds a Workspace's name.
import-window-name-label = Nazwa Workspace’a dla: { $source }, Workspace { $number }
import-window-name-label-space = Nazwa Workspace’a dla: { $source }, Space { $number }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importuj „{ $name }”
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } – okno { $number }
import-workspace-default-name = { $browser } – Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } karta
        [few] { $count } karty
       *[many] { $count } kart
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } karta
        [few] { $count } karty
       *[many] { $count } kart
    }, { $groups ->
        [one] { $groups } grupa
        [few] { $groups } grupy
       *[many] { $groups } grup
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } karta
        [few] { $count } karty
       *[many] { $count } kart
    }, { $groups ->
        [one] { $groups } folder
        [few] { $groups } foldery
       *[many] { $groups } folderów
    }
import-history = Importuj też historię z przeglądarki { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Archiwizuj nieużywane karty, tak jak { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Archiwizuj karty nieużywane przez

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Grupy
import-preview-folders = Foldery
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } karta
        [few] { $path } · { $count } karty
       *[many] { $path } · { $count } kart
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Poza grupami · { $count }
import-preview-loose-folder = Poza folderami · { $count }
import-preview-pick-group = Wybierz grupę, aby zobaczyć jej karty.
import-preview-pick-folder = Wybierz folder, aby zobaczyć jego karty.
# Ends a list that shows only its first few tabs.
import-preview-more = i jeszcze { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Wybierz, jak zaimportować { $count } zakładkę z przeglądarki { $browser }:
        [few] Wybierz, jak zaimportować { $count } zakładki z przeglądarki { $browser }:
       *[many] Wybierz, jak zaimportować { $count } zakładek z przeglądarki { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Wybierz, jak zaimportować { $count } zakładkę z pliku:
        [few] Wybierz, jak zaimportować { $count } zakładki z pliku:
       *[many] Wybierz, jak zaimportować { $count } zakładek z pliku:
    }
import-bookmarks-favorites = Do Ulubionych
import-bookmarks-workspace = Do Workspace’a
import-bookmarks-none = Nie importuj
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Nazwa Workspace’a dla zakładek z przeglądarki { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } – zakładki

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Nie ma zachowanych haseł do przeniesienia
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } nie ma zachowanych haseł.
        [few] { $noneNames } nie mają zachowanych haseł.
       *[many] { $noneNames } nie mają zachowanych haseł.
    }
import-logins-title = Przenieś hasła do swojego menedżera haseł
import-logins-sub = { -brand-short-name } nie importuje haseł.
import-logins-sub-have =
    { -brand-short-name } nie importuje haseł. { $count ->
        [one] { $names } ma zachowane hasła.
        [few] { $names } mają zachowane hasła.
       *[many] { $names } mają zachowane hasła.
    }
import-logins-sub-none =
    { -brand-short-name } nie importuje haseł. { $noneCount ->
        [one] { $noneNames } nie ma zachowanych haseł.
        [few] { $noneNames } nie mają zachowanych haseł.
       *[many] { $noneNames } nie mają zachowanych haseł.
    }
import-logins-sub-have-none =
    { -brand-short-name } nie importuje haseł. { $count ->
        [one] { $names } ma zachowane hasła.
        [few] { $names } mają zachowane hasła.
       *[many] { $names } mają zachowane hasła.
    } { $noneCount ->
        [one] { $noneNames } nie ma zachowanych haseł.
        [few] { $noneNames } nie mają zachowanych haseł.
       *[many] { $noneNames } nie mają zachowanych haseł.
    }
import-logins-hide-steps = Ukryj kroki
import-logins-show-steps = Pokaż kroki
import-logins-step-export = Wyeksportuj hasła z: { $names }
import-logins-step-import-into = Zaimportuj plik do { $manager }
import-logins-step-import = Zaimportuj plik do menedżera haseł, którego używasz.
import-logins-step-delete = Usuń wyeksportowany plik. Każdy, kto otworzy ten plik, może odczytać Twoje hasła.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } i { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Hasła i autouzupełnianie › Menedżer haseł Google › Ustawienia › Eksportuj hasła
import-export-steps-edge = ⋯ › Hasła › ⋯ › Eksportuj hasła
import-export-steps-brave = Otwórz brave://password-manager/settings, potem Eksportuj hasła
import-export-steps-vivaldi = Otwórz vivaldi://password-manager/settings, potem Eksportuj hasła
import-export-steps-arc = Otwórz arc://password-manager/settings, potem Export passwords
import-export-steps-dia = Otwórz chrome://password-manager/settings, potem Export passwords
import-export-steps-safari = W aplikacji Hasła: Plik › Eksportuj wszystkie hasła do pliku…
import-export-steps-firefox = ☰ › Hasła, potem ⋯ › Eksportuj hasła…
import-export-steps-zen = Otwórz about:logins, potem ⋯ › Eksportuj hasła…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importowanie
import-progress-done = , zaimportowano
import-progress-failed = , niepowodzenie
# Buttons at the foot of the import.
import-start-browsing = Zacznij przeglądać
import-close = Zamknij
import-cancel = Anuluj
# The button that starts the import.
import-confirm = Importuj
import-done = Gotowe
# The dialog's title.
import-title = Import z innej przeglądarki
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Przeglądarki
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Postęp importu
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Witamy w { -brand-short-name(case: "loc") }! W hołdzie dla Arc Twoja wizytówka Arc przeniosła się razem z Tobą, z każdym spędzonym tam rokiem. Mamy nadzieję, że z { -brand-short-name(case: "ins") } Internet będzie równie przyjemny jak z Arc.
import-report-nothing = Nie ma nic nowego do zaimportowania.
import-report-workspaces =
    { $workspaces ->
        [one] Zaimportowano { $workspaces } Workspace do { -brand-short-name(case: "gen") }.
        [few] Zaimportowano { $workspaces } Workspace’y do { -brand-short-name(case: "gen") }.
       *[many] Zaimportowano { $workspaces } Workspace’ów do { -brand-short-name(case: "gen") }.
    }
import-report-favorites =
    { $favorites ->
        [one] Zaimportowano { $favorites } ulubioną stronę do { -brand-short-name(case: "gen") }.
        [few] Zaimportowano { $favorites } ulubione strony do { -brand-short-name(case: "gen") }.
       *[many] Zaimportowano { $favorites } ulubionych stron do { -brand-short-name(case: "gen") }.
    }
import-report-history = Zaimportowano Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
import-report-workspaces-favorites =
    Zaimportowano { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspace’y
       *[many] { $workspaces } Workspace’ów
    } i { $favorites ->
        [one] { $favorites } ulubioną stronę
        [few] { $favorites } ulubione strony
       *[many] { $favorites } ulubionych stron
    } do { -brand-short-name(case: "gen") }.
import-report-workspaces-history =
    { $workspaces ->
        [one] Zaimportowano { $workspaces } Workspace i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
        [few] Zaimportowano { $workspaces } Workspace’y i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
       *[many] Zaimportowano { $workspaces } Workspace’ów i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] Zaimportowano { $favorites } ulubioną stronę i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
        [few] Zaimportowano { $favorites } ulubione strony i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
       *[many] Zaimportowano { $favorites } ulubionych stron i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
    }
import-report-all =
    Zaimportowano { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspace’y
       *[many] { $workspaces } Workspace’ów
    }, { $favorites ->
        [one] { $favorites } ulubioną stronę
        [few] { $favorites } ulubione strony
       *[many] { $favorites } ulubionych stron
    } i Twoją historię przeglądania do { -brand-short-name(case: "gen") }.
import-failed-history = Nie udało się zaimportować historii z przeglądarki { $browser }.
import-failed-open = Nie udało się otworzyć danych przeglądarki { $browser }. Wyeksportuj zakładki z przeglądarki { $browser } jako plik HTML i zaimportuj ten plik.
import-failed-read = Nie udało się odczytać danych przeglądarki { $browser }. Wyeksportuj zakładki z przeglądarki { $browser } jako plik HTML i zaimportuj ten plik.
import-try-again = Spróbuj ponownie
import-bookmarks-file = Importuj plik zakładek…
import-send-report = Wyślij zgłoszenie…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Menu Zakładki
import-folder-other-bookmarks = Pozostałe zakładki
