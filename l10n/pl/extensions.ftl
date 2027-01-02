# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Instalowanie z witryn
extensions-install-warn = Ostrzegaj, gdy witryna próbuje zainstalować rozszerzenie
extensions-updates-heading = Aktualizacje rozszerzeń
extensions-updates-wait = Liczba dni oczekiwania przed instalacją aktualizacji rozszerzeń
extensions-updates-wait-description = Dzięki oczekiwaniu Mozilla ma czas wyłączyć szkodliwą aktualizację, zanim ta do Ciebie dotrze.
extensions-empty-title = Nie ma jeszcze rozszerzeń
extensions-empty-body = Na tej liście pojawiają się zainstalowane przez Ciebie rozszerzenia.
extensions-themes-empty-title = Nie ma jeszcze motywów
extensions-themes-empty-body = Na tej liście pojawiają się zainstalowane przez Ciebie motywy.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Zainstaluj rozszerzenie z pliku
# The kind of file that dialog lists.
extensions-file-picker-filter = Rozszerzenia

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Usuń
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Usuń { $name }
extensions-other-add = Dodaj
# The button while the extension is being added.
extensions-other-adding = Dodawanie…
# The accessible name of extensions-other-add.
extensions-other-add-label = Dodaj { $name }
extensions-other-add-failed = { -brand-short-name } nie mógł dodać { $name }. Sprawdź połączenie z Internetem i spróbuj ponownie.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Usunąć { $name }?
extensions-remove-body = { -brand-short-name } usunie { $name } wraz z danymi z tego urządzenia.
extensions-remove-confirm = Usuń
# The status line once the extension or theme is gone.
extensions-removed = Usunięto { $name }.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Rozszerzenia
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Ustawienia
# The heading of the page's first card.
extensions-page-general-card = Rozszerzenie
extensions-page-run = Uruchamiaj to rozszerzenie
extensions-page-private = Działanie w oknach prywatnych
extensions-page-private-description = Rozszerzenie { $name } widzi, co robisz w oknach prywatnych
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Nigdy
extensions-page-private-never-description = To rozszerzenie nie może działać w oknach prywatnych
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Zawsze
extensions-page-private-always-description = Rozszerzenie { $name } musi działać w oknach prywatnych
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Działanie w tych Workspace’ach
extensions-page-workspaces-description = Rozszerzenie { $name } może odczytywać i zmieniać strony w Twoich kartach tylko we włączonych przez Ciebie Workspace’ach
extensions-page-workspaces-all-on = Włącz wszystkie
extensions-page-workspaces-all-off = Wyłącz wszystkie
# The row that opens the extension's own settings.
extensions-page-options = Ustawienia rozszerzenia
extensions-page-options-open = Otwórz
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Ustawienia rozszerzenia
extensions-page-options-show = Pokaż ustawienia
extensions-page-options-private = Rozszerzenie { $name } nie może działać w oknach prywatnych, więc ustawienia rozszerzenia widać tylko wtedy, gdy otworzysz Ustawienia w oknie, które nie jest prywatne.
extensions-page-remove = Usuń { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Usuwanie
extensions-page-remove-note = Usunięcie { $name } kasuje rozszerzenie wraz z danymi z tego urządzenia.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Aktualizuj to rozszerzenie automatycznie
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Aktualizacja czeka
extensions-page-update-installs-on = Wersja { $version } zostanie zainstalowana { $date }
extensions-page-update-failed = { -brand-short-name } nie mógł zainstalować aktualizacji. Spróbuj ponownie później.
extensions-page-update-now = Zaktualizuj teraz
extensions-page-check = Poszukaj nowszej wersji tego rozszerzenia
extensions-page-check-now = Sprawdź teraz
extensions-page-check-checking = Sprawdzanie…
extensions-page-check-installed = { -brand-short-name } zainstalował wersję { $version }
extensions-page-check-none = Wersja { $version } jest najnowsza
extensions-page-check-failed = { -brand-short-name } nie mógł sprawdzić ani zainstalować aktualizacji. Spróbuj ponownie później.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Autor
extensions-page-fact-version = Wersja
extensions-page-fact-updated = Ostatnia aktualizacja
extensions-page-fact-homepage = Strona domowa

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Uprawnienia
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Opcjonalne
extensions-page-permissions-empty-title = Brak uprawnień
extensions-page-permissions-empty-body = Rozszerzenie { $name } nie prosi o żadne uprawnienia.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Witryny, na których działa { $name }
extensions-page-sites-every = Każda witryna
extensions-page-sites-except = Każda witryna oprócz tych
extensions-page-sites-only = Tylko te witryny
extensions-page-sites-private-note = Tych witryn nie można zmienić w oknie prywatnym.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Usuń { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Witryna, na której działa { $name }
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Witryna, na której nie działa { $name }
extensions-page-sites-add = Dodaj
extensions-page-sites-invalid = Wpisz witrynę, na przykład wikipedia.org, albo wklej adres.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Skróty klawiaturowe tego rozszerzenia
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Zmień
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Brak
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Nowy skrót dla polecenia „{ $command }”
extensions-shortcut-placeholder = Naciśnij nowy skrót
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } używa skrótu { $shortcut }
extensions-shortcut-used-by-extension = { $name } używa skrótu { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Naciskając klawisz, przytrzymaj ⌘, ⌥ lub ⌃
       *[other] Naciskając klawisz, przytrzymaj Ctrl lub Alt
    }
extensions-shortcut-invalid = { -brand-short-name } nie może użyć tego klawisza w skrócie

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Ścieżka nawigacji
# The round back button's tooltip and accessible name.
extensions-addons-back = Wróć do Ustawień
# The link to Settings, beside the back button.
extensions-addons-crumb = Ustawienia
extensions-addons-source = { -brand-short-name } korzysta z katalogu dodatków Mozilli, więc wyszukiwanie i instalowanie dodatków otwiera addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = Rozszerzenie { $name } nie jest dostępne w tym Workspace’ie
extensions-off-on-site = Rozszerzenie { $name } jest wyłączone na witrynie { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = Rozszerzenie { $name } może nie działać w { -brand-short-name(case: "loc") } zgodnie z oczekiwaniami. { $name } widzi tylko karty bieżącego Workspace’a.
extensions-compat-remove = Usuń
extensions-compat-keep = Zostaw

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Na innych urządzeniach masz rozszerzenia, których nie ma na tym urządzeniu.
extensions-sync-notice-themes = Na innych urządzeniach masz motywy, których nie ma na tym urządzeniu.
extensions-sync-notice-both = Na innych urządzeniach masz rozszerzenia i motywy, których nie ma na tym urządzeniu.
extensions-sync-notice-show-extensions = Pokaż rozszerzenia
extensions-sync-notice-show-themes = Pokaż motywy
extensions-sync-notice-off = Nie pokazuj ponownie
extensions-sync-remove-title = Usunąć { $name }?
extensions-sync-remove-body-extension = Rozszerzenie zostanie na Twoich innych urządzeniach, chyba że usuniesz je ze wszystkich urządzeń.
extensions-sync-remove-warning-extension = Usunięcie rozszerzenia ze wszystkich urządzeń kasuje też jego synchronizowane ustawienia.
extensions-sync-remove-body-theme = Motyw zostanie na Twoich innych urządzeniach, chyba że usuniesz go ze wszystkich urządzeń.
extensions-sync-remove-here = Usuń z tego urządzenia
extensions-sync-remove-everywhere = Usuń ze wszystkich urządzeń

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = Nie udało się zainstalować { $name }: brak połączenia z Internetem.
extensions-password-manager-install-failed-download = Nie udało się zainstalować { $name }: pobieranie się nie powiodło.
extensions-password-manager-try-again = Spróbuj ponownie

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = W aplikacji: Plik › Importuj (w systemach Windows i Linux ⋯ › Importuj), potem wybierz przeglądarkę, z której pochodzi plik.
extensions-password-manager-import-bitwarden = W sejfie internetowym: Narzędzia › Importuj dane, potem jako format wybierz przeglądarkę, z której pochodzi plik.
extensions-password-manager-import-dashlane = W aplikacji internetowej Dashlane: Importuj dane.
extensions-password-manager-import-icloud = W aplikacji Hasła: Plik › Importuj hasła z pliku…
extensions-password-manager-import-keepassxc = Baza danych › Importuj… › CSV, potem sprawdź kolumny.
extensions-password-manager-import-lastpass = W sejfie internetowym: Opcje zaawansowane › Importuj, potem wybierz przeglądarkę, z której pochodzi plik.
extensions-password-manager-import-nordpass = Ustawienia › Importuj elementy, potem wybierz przeglądarkę, z której pochodzi plik.
extensions-password-manager-import-protonpass = W rozszerzeniu: Ustawienia › Importuj, potem wybierz przeglądarkę, z której pochodzi plik.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Zainstalowane rozszerzenia
extensions-install-file = Zainstaluj z pliku…
extensions-find-more = Znajdź więcej rozszerzeń
extensions-other-heading = Na Twoich innych urządzeniach
extensions-other-note = { -brand-short-name } instaluje rozszerzenie lub motyw z Twoich innych urządzeń dopiero wtedy, gdy dodasz je na tym urządzeniu.
extensions-themes-heading = Motywy
extensions-themes-find-more = Znajdź więcej motywów
