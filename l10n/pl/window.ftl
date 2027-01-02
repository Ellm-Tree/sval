# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nowe okno Peek
menubar-launcher = Launcher…
menubar-restore-backup = Przywróć Workspace’y z kopii zapasowej…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Włącz Zero-G
menubar-exit-zero-g = Wyłącz Zero-G
menubar-card = Twoja wizytówka { -brand-short-name(case: "gen") }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace’y
menubar-workspaces-accesskey = s
menubar-new-workspace = Nowy Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Ukryj panel Workspace’ów
menubar-show-panel = Pokaż panel Workspace’ów
menubar-previous-workspace = Poprzedni Workspace
menubar-next-workspace = Następny Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Ulubione
menubar-favorites-accesskey = U
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Dodaj do Ulubionych
menubar-remove-from-favorites = Usuń z Ulubionych
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archiwum
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Karta
menubar-tab-accesskey = K
menubar-reopen-last-closed-tab = Przywróć ostatnią zamkniętą kartę
menubar-copy-address = Kopiuj adres
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Kopiuj czysty adres
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Utwórz Markup
menubar-exit-markup = Zakończ Markup
menubar-take-screenshot = Wykonaj zrzut ekranu
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Rozszerzenia
menubar-extensions-accesskey = R
menubar-battery-saver = Oszczędzanie baterii
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Dokumentacja { -brand-short-name(case: "gen") }
menubar-documentation-accesskey = D
menubar-send-feedback = Prześlij opinię…
menubar-reddit = { -brand-short-name } na Reddicie
menubar-bluesky = { -brand-short-name } na Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Więcej menu

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Pasek narzędzi
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Przypięte rozszerzenia
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace’y
toolbar-workspaces-tooltip = Pokaż lub ukryj Workspace’y
# The mark a private window shows.
toolbar-private-badge = Prywatne
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Urządzenia
toolbar-media = Wideo i dźwięk
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Ustawienia witryny
toolbar-translate = Przetłumacz
toolbar-reader-view = Tryb czytania
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Włącz tryb czytania
toolbar-reader-view-close = Zamknij tryb czytania
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Ulubione
toolbar-favorite-add = Dodaj do Ulubionych
toolbar-favorite-remove = Usuń z Ulubionych
toolbar-split-view = Widok Split
toolbar-battery-saver = Oszczędzanie baterii
toolbar-history = Historia
toolbar-downloads = Pobrane
toolbar-notices = Komunikaty
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Więcej narzędzi

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Okno
toolbar-set-navigation = Nawigacja
toolbar-set-private-window = Okno prywatne
toolbar-set-privacy = Prywatność i bezpieczeństwo
toolbar-set-address = Adres
toolbar-set-site-controls = Ustawienia witryny
toolbar-set-page = Strona
toolbar-set-more-tools = Więcej narzędzi
toolbar-set-battery-saver = Oszczędzanie baterii
toolbar-set-extensions = Rozszerzenia
toolbar-set-split-view = Widok Split
toolbar-set-records = Pobrane i historia

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (tylko na witrynach)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: włączony. Kliknij, aby wyłączyć JavaScript dla tej witryny i odświeżyć.
       *[off] JavaScript: wyłączony. Kliknij, aby włączyć JavaScript dla tej witryny i odświeżyć.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: włączony. Kliknij, aby wyłączyć JavaScript dla { $host } i odświeżyć.
       *[off] JavaScript: wyłączony. Kliknij, aby włączyć JavaScript dla { $host } i odświeżyć.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: włączony dla tej witryny Twoją regułą. Kliknij, aby wyłączyć JavaScript i odświeżyć.
       *[off] JavaScript: wyłączony dla tej witryny Twoją regułą. Kliknij, aby włączyć JavaScript i odświeżyć.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: włączony dla { $host } Twoją regułą. Kliknij, aby wyłączyć JavaScript i odświeżyć.
       *[off] JavaScript: wyłączony dla { $host } Twoją regułą. Kliknij, aby włączyć JavaScript i odświeżyć.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: włączony (nie można zmienić w oknie prywatnym)
       *[off] JavaScript: wyłączony (nie można zmienić w oknie prywatnym)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: włączony dla tej witryny Twoją regułą (nie można zmienić w oknie prywatnym)
       *[off] JavaScript: wyłączony dla tej witryny Twoją regułą (nie można zmienić w oknie prywatnym)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: włączony dla { $host } Twoją regułą (nie można zmienić w oknie prywatnym)
       *[off] JavaScript: wyłączony dla { $host } Twoją regułą (nie można zmienić w oknie prywatnym)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Pokaż panel Workspace’ów
toolbar-show-panel-named = Pokaż panel Workspace’ów, { $name }
toolbar-devices-in-use = { $devices } w użyciu. Kliknij, aby pokazać panel Workspace’ów.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Ekran
        [xr] Gogle VR
       *[serial] Urządzenie szeregowe
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] kamera
        [microphone] mikrofon
        [screen] ekran
        [xr] gogle VR
       *[serial] urządzenie szeregowe
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Panel Workspace’ów
shortcuts-group-favorites = Ulubione
shortcuts-group-pins = Piny
shortcuts-group-links = Odnośniki

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Pokaż lub ukryj panel Workspace’ów
shortcuts-previous-workspace = Poprzedni Workspace
shortcuts-next-workspace = Następny Workspace
shortcuts-new-workspace = Nowy Workspace
shortcuts-move-between-areas = Przechodź między paskiem adresu, panelem Workspace’ów i stroną
shortcuts-next-row = Następny wiersz
shortcuts-previous-row = Poprzedni wiersz
shortcuts-first-row = Pierwszy wiersz
shortcuts-last-row = Ostatni wiersz
shortcuts-extend-down = Rozszerz zaznaczenie w dół
shortcuts-extend-up = Rozszerz zaznaczenie w górę
shortcuts-toggle-selected = Zaznacz wiersz lub usuń jego zaznaczenie
shortcuts-clear-selection = Usuń zaznaczenie
shortcuts-go-to-row-by-name = Przejdź do wiersza według nazwy
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Wpisz pierwsze litery nazwy
shortcuts-open-group = Otwórz grupę
shortcuts-close-group = Zamknij grupę albo przejdź do grupy wiersza
shortcuts-activate-row = Pokaż kartę albo otwórz lub zamknij grupę
shortcuts-rename = Zmień nazwę
shortcuts-close-row = Zamknij kartę albo usuń grupę
shortcuts-move-up = Przenieś w górę
shortcuts-move-down = Przenieś w dół
shortcuts-move-into-group = Przenieś do grupy powyżej
shortcuts-move-out-of-group = Przenieś poza grupę
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Następna część Splitu
shortcuts-previous-pane = Poprzednia część Splitu
shortcuts-move-pane-left = Przenieś część w lewo w Splicie
shortcuts-move-pane-right = Przenieś część w prawo w Splicie
shortcuts-row-menu = Otwórz menu wiersza
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Poszerz lub zwęź panel Workspace’ów, na jego krawędzi

## Favorites' shortcuts

shortcuts-favorite-menu = Otwórz menu ulubionej strony, w menu Ulubione
shortcuts-move-between-favorites = Przechodź między Ulubionymi na stronie startowej
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Klawisze strzałek
shortcuts-move-favorite-left = Przenieś ulubioną stronę w lewo na stronie startowej
shortcuts-move-favorite-right = Przenieś ulubioną stronę w prawo na stronie startowej
shortcuts-add-favorite = Dodaj stronę do Ulubionych
shortcuts-manage-favorites = Zarządzaj Ulubionymi

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Przejdź do Pina { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Otwórz odnośnik w Quick Peeku
shortcuts-toggle-history = Pokaż lub ukryj historię
shortcuts-show-history = Pokaż historię
shortcuts-full-screen = Tryb pełnoekranowy
shortcuts-reader-view = Tryb czytania
shortcuts-search-web = Szukaj w Internecie
shortcuts-split-tab = Podziel kartę albo dodaj część do jej Splitu
shortcuts-separate-split = Rozdziel Split
shortcuts-toggle-markup = Utwórz lub zakończ Markup
shortcuts-copy-clean-address = Kopiuj adres strony bez parametrów śledzących
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } lub { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Cofnij
favorites-menu-redo = Ponów
favorites-menu-open = Otwórz
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Otwórz w
favorites-menu-open-window = Otwórz w nowym oknie
favorites-menu-open-private = Otwórz w oknie prywatnym
# Opens every favorite in a folder.
favorites-menu-open-all = Otwórz wszystkie
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Przypnij
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Przenieś do Ulubionych
favorites-menu-pin-here = Przypnij do tego Workspace’a
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Pokazuj w
favorites-menu-rename = Zmień nazwę
favorites-menu-edit-address = Edytuj adres
favorites-menu-delete = Usuń
favorites-menu-cut = Wytnij
favorites-menu-copy = Kopiuj
favorites-menu-paste = Wklej
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Przenieś do
favorites-menu-move-up = Przenieś w górę
favorites-menu-move-down = Przenieś w dół
favorites-menu-move-left = Przenieś w lewo
favorites-menu-move-right = Przenieś w prawo
favorites-menu-sort-by-name = Sortuj według nazw
favorites-menu-new-folder = Nowy folder
favorites-menu-new-separator = Nowy separator
favorites-menu-export = Eksportuj…
favorites-menu-manage = Zarządzaj Ulubionymi…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Zmień nazwę…
favorites-menu-edit-address-dialog = Edytuj adres…
favorites-menu-new-folder-dialog = Nowy folder…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Tylko na tym urządzeniu
# The folder that holds every favorite.
favorites-menu-root-folder = Ulubione
favorites-menu-untitled-folder = Folder bez nazwy
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = w folderze „{ $folder }”

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Otworzyć { $count } kartę?
        [few] Otworzyć { $count } karty?
       *[many] Otworzyć { $count } kart?
    }
favorites-menu-open-tabs-body = Otwarcie tylu kart naraz może spowolnić { -brand-short-name(case: "acc") }.
favorites-menu-open-tabs-warn = Ostrzegaj, gdy otwarcie wielu kart może spowolnić { -brand-short-name(case: "acc") }
favorites-menu-open-tabs-confirm = Otwórz karty

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Zmień nazwę ulubionej strony
favorites-menu-rename-folder-title = Zmień nazwę folderu
favorites-menu-rename-pin-title = Zmień nazwę Pina
favorites-menu-rename-pin-folder-title = Zmień nazwę folderu Pinów
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Nazwa
favorites-menu-rename-confirm = Zmień nazwę
favorites-menu-edit-address-title = Edytuj adres
# The label of the field for a favorite's address.
favorites-menu-address-field = Adres
favorites-menu-address-invalid = To nie jest adres, który { -brand-short-name } może otworzyć.
favorites-menu-edit-address-confirm = Zachowaj
favorites-menu-delete-folder-title = Usunąć folder „{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Folder zawiera { $count } ulubioną stronę. Polecenie Cofnij w tym menu ją przywróci.
        [few] Folder zawiera { $count } ulubione strony. Polecenie Cofnij w tym menu je przywróci.
       *[many] Folder zawiera { $count } ulubionych stron. Polecenie Cofnij w tym menu je przywróci.
    }
favorites-menu-delete-folder-confirm = Usuń folder
favorites-menu-new-folder-title = Nowy folder
favorites-menu-new-pin-folder-title = Utwórz folder Pinów
favorites-menu-new-folder-confirm = Utwórz

## Manage Favorites

favorites-menu-editor-empty = Nie masz jeszcze żadnych Ulubionych.
favorites-menu-editor-no-matches = Nic w Ulubionych nie pasuje do wyszukiwania.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nowy folder
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Otwórz
favorites-menu-editor-key-rename = Zmień nazwę
favorites-menu-editor-key-delete = Usuń
favorites-menu-editor-key-move = Przenieś
favorites-menu-editor-key-undo = Cofnij
favorites-menu-editor-key-close = Zamknij
# The dialog's title.
favorites-menu-editor-title = Zarządzaj Ulubionymi
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Szukaj w Ulubionych
    .aria-label = Szukaj w Ulubionych
# The button that makes a folder.
favorites-menu-editor-new-folder = Nowy folder
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Nazwa
favorites-menu-editor-column-address = Adres
favorites-menu-editor-column-folder = Folder
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Ulubione
favorites-menu-editor-done = Gotowe

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Usunięto { $favorites } ulubioną stronę
        [few] Usunięto { $favorites } ulubione strony
       *[many] Usunięto { $favorites } ulubionych stron
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Usunięto { $folders } folder
        [few] Usunięto { $folders } foldery
       *[many] Usunięto { $folders } folderów
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Usunięto { $separators } separator
        [few] Usunięto { $separators } separatory
       *[many] Usunięto { $separators } separatorów
    }
favorites-menu-editor-deleted-favorite-folder =
    Usunięto { $favorites ->
        [one] { $favorites } ulubioną stronę
        [few] { $favorites } ulubione strony
       *[many] { $favorites } ulubionych stron
    } i { $folders ->
        [one] { $folders } folder
        [few] { $folders } foldery
       *[many] { $folders } folderów
    }
favorites-menu-editor-deleted-favorite-separator =
    Usunięto { $favorites ->
        [one] { $favorites } ulubioną stronę
        [few] { $favorites } ulubione strony
       *[many] { $favorites } ulubionych stron
    } i { $separators ->
        [one] { $separators } separator
        [few] { $separators } separatory
       *[many] { $separators } separatorów
    }
favorites-menu-editor-deleted-folder-separator =
    Usunięto { $folders ->
        [one] { $folders } folder
        [few] { $folders } foldery
       *[many] { $folders } folderów
    } i { $separators ->
        [one] { $separators } separator
        [few] { $separators } separatory
       *[many] { $separators } separatorów
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Usunięto { $favorites ->
        [one] { $favorites } ulubioną stronę
        [few] { $favorites } ulubione strony
       *[many] { $favorites } ulubionych stron
    }, { $folders ->
        [one] { $folders } folder
        [few] { $folders } foldery
       *[many] { $folders } folderów
    } i { $separators ->
        [one] { $separators } separator
        [few] { $separators } separatory
       *[many] { $separators } separatorów
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Włączone na
extensions-menu-enabled-on-site = Włączone na { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Przypnij do paska narzędzi
extensions-menu-unpin = Odepnij od paska narzędzi
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Przypnij do paska narzędzi
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Przypnij do paska narzędzi w
extensions-menu-select-all = Zaznacz wszystkie
extensions-menu-deselect-all = Odznacz wszystkie
extensions-menu-view-in-sidebar = Pokaż w panelu bocznym
extensions-menu-manage = Zarządzaj rozszerzeniem
extensions-menu-disable = Wyłącz rozszerzenie…
extensions-menu-remove = Usuń rozszerzenie
extensions-menu-disable-title = Wyłączyć { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = Rozszerzenie { $name } zniknie z menu rozszerzeń i nie będzie działać na żadnej witrynie. Możesz je włączyć z powrotem w Ustawienia › Rozszerzenia.
extensions-menu-disable-confirm = Wyłącz

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Nie widzi i nie zmienia niczego na { $site }
extensions-menu-can-one = Może { $first }
extensions-menu-can-two = Może { $first } oraz { $second }
extensions-menu-can-three = Może { $first }, { $second } oraz { $third }
extensions-menu-can-four = Może { $first }, { $second }, { $third } oraz { $fourth }
extensions-menu-can-pages = odczytywać i zmieniać strony na { $site }
extensions-menu-can-requests = widzieć każde połączenie nawiązywane przez strony na { $site }
extensions-menu-can-block = widzieć i blokować każde połączenie nawiązywane przez strony na { $site }
extensions-menu-can-cookies = odczytywać i zmieniać ciasteczka z { $site }
extensions-menu-can-navigation = widzieć, które strony na { $site } otwierasz

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Otwórz odnośnik w Quick Peeku
# A Peek is a small window of its own.
page-menu-open-link-peek = Otwórz odnośnik w Peeku
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Otwórz odnośnik w Workspace’ie
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Otwórz odnośnik w izolowanej karcie
page-menu-add-link-favorite = Dodaj odnośnik do Ulubionych
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Utwórz Markup
page-menu-exit-markup = Zakończ Markup

## The Reload button's menu

page-menu-reload = Odśwież
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Odśwież z pominięciem pamięci podręcznej
page-menu-clear-cache-reload = Wyczyść pamięć podręczną witryny i odśwież

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Prywatny Peek
peek-tag-tooltip = Ten Peek nie jest w żadnym Workspace’ie.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Ten Peek nie jest w żadnym Workspace’ie, a { -brand-short-name } przeniesie go do Historia › Zarchiwizowane karty, jeśli nie użyjesz tego Peeka przez { $time }.
peek-tag-private-tooltip = Ten prywatny Peek zamknie się, gdy zamkniesz okno prywatne, z którego go otwarto.
peek-tag-private-tooltip-idle = Ten prywatny Peek zamknie się, gdy zamkniesz okno prywatne, z którego go otwarto, albo jeśli nie użyjesz tego Peeka przez { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } tydzień
        [few] { $count } tygodnie
       *[many] { $count } tygodni
    }
peek-idle-days =
    { $count ->
        [one] { $count } dzień
        [few] { $count } dni
       *[many] { $count } dni
    }
peek-idle-hours =
    { $count ->
        [one] { $count } godzinę
        [few] { $count } godziny
       *[many] { $count } godzin
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minutę
        [few] { $count } minuty
       *[many] { $count } minut
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeki
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = teraz
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Zamknij
peek-switcher-close-named = Zamknij „{ $title }”
peek-switcher-close-all = Zamknij wszystkie Peeki

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace „{ $name }”
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace bez nazwy
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Otwórz w: { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Otwórz w: { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Otwórz w oknie prywatnym
peek-open-private-label = Otwórz w: { $name }
peek-open-private-name = Okno prywatne
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Otwórz w innym Workspace’ie
peek-open-new-window = Otwórz w nowym oknie ({ $click })
peek-open-in-new-window = Otwórz w nowym oknie: { $workspace }
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Izolowany: witryny tutaj nie widzą logowań z innych Workspace’ów
peek-isolated-hint = Izolowany. Może być potrzebne ponowne logowanie.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Tej strony nie można otworzyć w: { $workspace }
peek-cant-open-body-signed-in = Ten Peek używa logowań innego Workspace’a, więc w miejscu docelowym ({ $workspace }) strona musiałaby wczytać się ponownie, a tej strony nie da się tak wczytać.
peek-cant-open-body-isolated = { $workspace } jest izolowany, więc strona musiałaby wczytać się tam ponownie, a tej strony nie da się tak wczytać.
peek-cant-open-body-own-sign-ins = Strona tego Peeka ma własne logowania, więc w miejscu docelowym ({ $workspace }) musiałaby wczytać się ponownie, a tej strony nie da się tak wczytać.
peek-cant-open-confirm = OK
peek-reload-title = Otworzyć w: { $workspace }?
peek-reload-body-signed-in = Ten Peek używa logowań innego Workspace’a, więc ta strona wczyta się ponownie z logowaniami, które ma { $workspace }, i może być potrzebne ponowne logowanie. Strona straci historię nawigacji i wszystko, co na niej wpisano.
peek-reload-body-isolated = { $workspace } jest izolowany, więc ta strona wczyta się ponownie z logowaniami, które ma { $workspace }, i może być potrzebne ponowne logowanie. Strona straci historię nawigacji i wszystko, co na niej wpisano.
peek-reload-body-own-sign-ins = Strona tego Peeka ma własne logowania, więc wczyta się ponownie z logowaniami, które ma { $workspace }, i może być potrzebne ponowne logowanie. Strona straci historię nawigacji i wszystko, co na niej wpisano.
peek-reload-quiet = Nie przypominaj o ponownym wczytywaniu odnośników w izolowanych Workspace’ach
peek-reload-confirm = Otwórz

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking otworzył ten odnośnik tutaj: { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Ustawienia

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Kopiuj adres
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Otwórz w Splicie
quick-peek-open-as-tab = Otwórz jako kartę
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Zamknij Quick Peek
quick-peek-close-tooltip = Zamknij ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Z Pina { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Pokaż tę stronę obok tej karty w Splicie
quick-peek-split-join = Dodaj tę stronę do tego Splitu
quick-peek-split-full = Widok Split mieści { $count } strony, a ten Split jest pełny
quick-peek-split-pin = Nie można utworzyć Splitu, ponieważ strona, z której otwarto ten Quick Peek, jest Pinem

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Szukaj w historii
# The button that opens the menu of groupings and orders below.
history-group-by = Grupuj według
# The name of the switch between the four lists below.
history-lists-label = Pokaż
history-list-all = Wszystkie
history-list-closed = Zamknięte
history-list-archived = Zarchiwizowane
# Closed tabs that had text typed into their page.
history-list-drafts = Wersje robocze
# The name of the switch between the two scopes below.
history-scope-label = Pokaż z
history-scope-this-workspace = Ten Workspace
history-scope-all-workspaces = Wszystkie Workspace’y
# The list's name.
history-list-label = Historia
# The panel's page's title.
history-panel-title = Historia
history-clear-recent = Wyczyść historię przeglądania…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Wyczyść historię przeglądania

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Data
history-group-site = Witryna
history-group-date-site = Data i witryna
history-group-none = Brak
history-sort-recent = Ostatnio odwiedzane
history-sort-visited = Najczęściej odwiedzane

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Wersja robocza
history-mark-closed = Zamknięta
history-mark-archived = Zarchiwizowana
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, przywrócono
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Usunięty Workspace

## The list with nothing to show

history-empty-this-workspace = Brak historii w tym Workspace’ie
history-empty-all = Brak historii
# Nothing matches the search.
history-empty-matches = Brak wyników
history-empty-archived = Brak zarchiwizowanych kart
history-empty-closed = Brak zamkniętych kart
history-empty-drafts = Brak wersji roboczych

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Przywróć kartę
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Kopiuj wpisany tekst
history-menu-copy-address = Kopiuj adres
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Kopiuj czysty adres
history-menu-delete-closed-tab = Usuń zamkniętą kartę
history-menu-delete-archived-tab = Usuń zarchiwizowaną kartę
history-menu-delete-page = Usuń stronę
history-menu-open-here = Otwórz w tym Workspace’ie
history-menu-open-there = Otwórz w: { $name }
history-menu-open-peek = Otwórz w Peeku
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Otwórz w Quick Peeku
history-menu-split = Podziel z tą kartą
history-menu-create-markup = Utwórz Markup
history-menu-forget-site = Usuń całą witrynę…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Wyczyść historię przeglądania
history-clear-data-title = Wyczyść dane przeglądania
history-clear-on-close-title = Czyść przy zamykaniu { -brand-short-name(case: "gen") }
history-clear-confirm = Wyczyść
history-clear-on-close-confirm = Zachowaj zmiany
# On the button while the clear runs.
history-clearing = Czyszczenie…
# The name of the menu of time ranges.
history-clear-range-label = Okres
history-clear-cancel = Anuluj

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Ostatnia godzina
history-clear-range-two-hours = Ostatnie dwie godziny
history-clear-range-four-hours = Ostatnie cztery godziny
history-clear-range-today = Od { $time }
history-clear-range-everything = Wszystko

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Historia przeglądanych stron i pobranych plików
history-clear-history-note = { -brand-short-name } zapomni odwiedzone witryny i pobrane pliki.
history-clear-cookies = Ciasteczka i dane witryn
history-clear-cookies-note = Nastąpi wylogowanie z witryn, a koszyki w sklepach się opróżnią.
history-clear-cache = Tymczasowe pliki i strony w pamięci podręcznej
history-clear-cache-note = { -brand-short-name } usunie zapisane kopie stron i plików, dzięki którym witryny wczytują się szybciej.
history-clear-forms = Zachowane dane formularzy
history-clear-forms-note = { -brand-short-name } zapomni nazwiska, adresy e-mail i wszystko inne, co wpisano w formularzach.
history-clear-site-settings = Ustawienia witryn
history-clear-site-settings-note = { -brand-short-name } przywróci domyślne wartości uprawnień i ustawień zmienionych dla witryn.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } przywróci domyślne wartości uprawnień i powiększenia zmienionych dla witryn w tym okresie. Pozostałe ustawienia witryn zostaną, chyba że wybierzesz Wszystko.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Czyja historia
history-clear-scope-device = Historia tego urządzenia
history-clear-scope-all = Historia wszystkich urządzeń
history-clear-scope-note = Część historii może zostać na Twoich innych urządzeniach.
history-clear-everything-warning = { -brand-short-name } wyczyści wszystko, co zaznaczono, i tej czynności nie można cofnąć.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Komunikaty
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = To urządzenie nie synchronizuje się z Twoim innym urządzeniem
notices-pairing-refused = Kod z Twojego innego urządzenia nie zadziałał.
notices-pairing-stopped = { -brand-short-name } przestał szukać kodu z Twojego innego urządzenia.
notices-pairing-enter-code = Wpisz kod ponownie
notices-pairing-dismiss = Nie teraz
notices-search-title = Twoja wyszukiwarka się zmieniła
notices-search-engine-removed = Wyszukiwarka { $oldEngine } nie jest już dostępna w { -brand-short-name(case: "loc") }. Teraz szukasz w { $newEngine }.
notices-search-settings-reset = { -brand-short-name } nie mógł odczytać Twoich ustawień wyszukiwania. Teraz szukasz w { $newEngine }.
notices-search-settings = Ustawienia wyszukiwania
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Zamknij drugą kopię { -brand-short-name(case: "gen") }, aby dokończyć aktualizację.
notices-update-other-copy-restart = Zaktualizuj i uruchom ponownie mimo to
notices-update-other-copy-dismiss = Nie teraz
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Przypnij do paska narzędzi

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Historia
sidebar-markup-notes = Notatki Markup
sidebar-close = Zamknij panel boczny
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Zmień rozmiar panelu bocznego

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Cofnij
# The button that closes the message.
undo-dismiss = Zamknij
