# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nowa karta
panel-new-group-button = Nowa grupa
panel-favorites-button = Ulubione
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Zarządzaj Ulubionymi…
panel-feedback-button = Prześlij opinię
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Zmień rozmiar panelu
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Karty Workspace’a „{ $name }”
panel-tree-label-no-workspace = Karty

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace bez nazwy
panel-untitled-group = Grupa bez nazwy
# The name of a tab that shows a blank page.
panel-new-tab-name = Nowa karta

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Nie ma jeszcze Workspace’a
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Izolowany
panel-switcher-label = Bieżący Workspace: { $name }
panel-switcher-label-agent = Bieżący Workspace: { $name }, kontroluje go { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Izolowany: witryny tutaj nie widzą logowań z innych Workspace’ów
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace agenta
panel-workspace-elsewhere = Ten Workspace jest pokazany w innym oknie
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } karta
        [few] { $count } karty
       *[many] { $count } kart
    }
panel-workspaces-agents-caption = Workspace’y agentów
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspace’y urządzeń
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = przed chwilą
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Nowy Workspace…
panel-workspace-open-in-new-window = Otwórz w nowym oknie
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } lub { $click }
panel-workspace-stop-agent = Zatrzymaj agenta
panel-workspace-resume-agent = Wznów agenta
panel-workspace-permissions = Uprawnienia…
panel-workspace-agent-permissions = Uprawnienia agenta { $agent }…
panel-workspace-edit = Edytuj…
panel-workspace-isolate = Izoluj Workspace…
panel-workspace-share = Wyłącz izolację Workspace’a…
panel-workspace-delete = Usuń Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace’y
# The heading over the strip.
panel-strip-heading = Workspace’y
panel-strip-new-workspace = Nowy Workspace…
panel-strip-show = Pokaż pasek Workspace’ów
panel-strip-hide = Ukryj pasek Workspace’ów
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
        [few] { $app }, { $count } Workspace’y
       *[many] { $app }, { $count } Workspace’ów
    }
panel-strip-names-all = Pokazuj nazwę każdego Workspace’a
panel-strip-names-none = Ukryj nazwy Workspace’ów
# A submenu that holds the two entries below.
panel-strip-names-show = Pokazuj nazwy Workspace’ów
panel-strip-names-show-all = Przy każdym Workspace’ie
panel-strip-names-show-current = Przy bieżącym Workspace’ie

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Odśwież
panel-row-show-hidden = Pokaż ukryte pozycje
panel-row-open-feed-site = Otwórz witrynę
panel-row-back-to-item = Przejdź do pierwotnej strony
panel-row-open-in-new-tab = Otwórz w nowej karcie
panel-row-mark-unread = Oznacz jako nieprzeczytane
panel-row-add-tab = Nowa karta
panel-row-add-group = Nowa grupa
panel-row-rename = Zmień nazwę
# Removes the name the user gave a tab.
panel-row-clear-label = Usuń nazwę
panel-row-edit = Edytuj…
panel-row-duplicate = Duplikuj
panel-row-copy-markdown-link = Kopiuj odnośnik Markdown
panel-row-copy-clean-address = Kopiuj czysty adres
panel-row-pin = Przypnij
panel-row-pin-here = Przypnij do tego Workspace’a
panel-row-favorite-add = Dodaj do Ulubionych
panel-row-favorite-remove = Usuń z Ulubionych
panel-row-move-group-to-favorites = Przenieś grupę do Ulubionych
panel-row-move-before = Przenieś w górę
panel-row-move-after = Przenieś w dół
# A submenu that lists groups.
panel-row-move-to-group = Przenieś do grupy
# In the Move to Group submenu: out of every group.
panel-row-no-group = Bez grupy
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Nowa grupa…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = w grupie „{ $name }”
panel-row-group-selection = Nowa grupa z zaznaczonych
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Przenieś do Workspace’a
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Przenieś do Peeka
panel-row-create-split = Utwórz Split…
# A submenu that lists splits.
panel-row-add-to-split = Dodaj do Splitu
panel-row-add-tab-to-split = Dodaj kartę do Splitu…
# Takes a split apart into tabs.
panel-row-separate = Rozdziel
panel-row-move-pane-left = Przenieś część w lewo
panel-row-move-pane-right = Przenieś część w prawo
panel-row-rename-split = Zmień nazwę Splitu…
panel-row-unload = Uśpij
panel-row-keep-loaded = Nie usypiaj
panel-row-never-archive = Nigdy nie archiwizuj
panel-row-isolate-tab = Izoluj kartę…
panel-row-share-tab = Wyłącz izolację karty…
panel-row-archive-tab = Archiwizuj kartę
panel-row-archive-split = Archiwizuj Split
panel-row-archive-tabs = Archiwizuj karty
panel-row-close = Zamknij
# Closes every page of a split.
panel-row-close-all = Zamknij wszystkie
# Closes both pages of a split of two.
panel-row-close-both = Zamknij obie
panel-row-reopen-tab = Przywróć ostatnią zamkniętą kartę
panel-row-delete-group = Usuń grupę…
panel-row-delete-workspace = Usuń Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplikuj kartę
panel-tab-menu-rename = Zmień nazwę karty…
panel-tab-menu-clear-label = Usuń nazwę karty
panel-tab-menu-pin = Przypnij kartę
panel-tab-menu-move-pin-to-favorites = Przenieś Pin do Ulubionych
panel-tab-menu-unpin = Odepnij
panel-tab-menu-pin-here = Przypnij kartę do tego Workspace’a
panel-tab-menu-move-before = Przenieś kartę w górę
panel-tab-menu-move-after = Przenieś kartę w dół
panel-tab-menu-unload = Uśpij kartę
panel-tab-menu-keep-loaded = Nie usypiaj karty

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Odśwież
panel-row-back-to-item-tooltip = Przejdź do pierwotnej strony
panel-row-new-tab-tooltip = Nowa karta
panel-row-close-tab-tooltip = Zamknij kartę ({ $shortcut })
panel-row-isolated-tooltip = Izolowana: witryny w tej karcie nie widzą Twoich innych logowań
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Nie można otworzyć na tym urządzeniu
panel-row-described-not-loaded = niewczytana
panel-row-described-isolated = izolowana
panel-row-described-unread = nieprzeczytane
panel-row-described-you-control = kontrolujesz ten Workspace
panel-row-described-agent-controls = kontroluje { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = grupa
panel-row-described-unread-count = nieprzeczytane: { $count }
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } karta
        [few] { $count } karty
       *[many] { $count } kart
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = pokazuje tylko wybraną kartę
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Widok Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Wybierz stronę
panel-split-pane-choose-tooltip = Nowa część: wybierz stronę

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Wylogowano
panel-feed-offline = Brak połączenia
panel-feed-service-error = Błąd usługi
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = wylogowano
panel-feed-offline-described = brak połączenia
panel-feed-service-error-described = błąd usługi
panel-feed-sign-in = Zaloguj się
panel-feed-try-again = Spróbuj ponownie
panel-feed-updated = Zaktualizowano { $ago }.
panel-feed-updated-just-now = Zaktualizowano mniej niż minutę temu.
panel-feed-site-sign-in = Zaloguj się na tej witrynie, aby otwierać jej pozycje.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Brak wpisów
# Any other feed with no items.
panel-feed-empty = Wszystko załatwione

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Nowa grupa
panel-drop-create-split = Utwórz Split
panel-drop-join-split = Dołącz do Splitu
panel-drop-merge-splits = Połącz Splity
# The split under the pointer is full.
panel-drop-split-full = Najwyżej { $count } strony
panel-drag-tab-count =
    { $count ->
        [one] { $count } karta
        [few] { $count } karty
       *[many] { $count } kart
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Wstrzymaj multimedia
panel-media-play = Odtwórz multimedia
panel-media-mute = Wycisz
panel-media-unmute = Włącz dźwięk
panel-media-pause-named = Wstrzymaj: { $name }
panel-media-play-named = Odtwórz: { $name }
panel-media-mute-named = Wycisz: { $name }
panel-media-unmute-named = Włącz dźwięk: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = i jeszcze { $count }
# The card's name.
panel-media-card-label = Teraz odtwarzane
panel-media-go-to-tab = Przejdź do karty
panel-media-go-to-tab-named = Przejdź do karty: { $name }, { $place }
panel-media-in-workspace = Workspace „{ $workspace }”
# The name of the slider that shows how far the media has played.
panel-media-position-label = Pozycja
panel-media-position-value = { $position } z { $length }
panel-media-picture-in-picture = Oglądaj w trybie „Obraz w obrazie”
panel-media-toggle-pause = Wstrzymaj
panel-media-toggle-play = Odtwórz
panel-media-previous = Poprzedni utwór
panel-media-next = Następny utwór
panel-media-stop = Zatrzymaj

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Piny
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Upuść, aby przypiąć
panel-pins-untitled = Pin bez nazwy
# The name a new pin folder starts with.
panel-pins-untitled-folder = Folder Pinów bez nazwy
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] Jeszcze { $count } Pin
        [few] Jeszcze { $count } Piny
       *[many] Jeszcze { $count } Pinów
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Wróć do „{ $name }”
panel-pins-back-to-saved-page = Wróć do zapisanej strony
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = izolowany
panel-pins-described-isolated = { $description }, izolowany
panel-pins-new-folder = Nowy folder Pinów…
panel-pins-menu-reset = Wróć do zapisanej strony
panel-pins-menu-save-current = Zapisz bieżącą stronę jako ten Pin
panel-pins-menu-rename = Zmień nazwę…
panel-pins-menu-edit-address = Edytuj adres…
panel-pins-menu-duplicate = Duplikuj
panel-pins-menu-copy-markdown-link = Kopiuj odnośnik Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Pokazuj Pin w
panel-pins-show-folder-in = Pokazuj folder w
panel-pins-show-in-all = Zaznacz wszystkie
panel-pins-show-in-none = Odznacz wszystkie
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Przenieś do folderu Pinów
panel-pins-menu-unload = Uśpij
panel-pins-menu-keep-loaded = Nie usypiaj
panel-pins-menu-close-page = Zamknij stronę (zostaw Pin)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Przenieś zawartość do wiersza
panel-pins-menu-unpin = Odepnij
panel-pins-menu-move-to-favorites = Przenieś do Ulubionych
panel-pins-menu-delete = Usuń
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Utwórz folder Pinów
panel-pins-create-folder-name = Nazwa
panel-pins-create-folder-confirm = Utwórz
# The three below are shown with an Undo button.
panel-pins-deleted = Usunięto Pin „{ $name }”
panel-pins-moved-to-favorites = Przeniesiono „{ $name }” do Ulubionych
panel-pins-unpinned = Odpięto „{ $name }”

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Ostatnie karty, Workspace „{ $workspace }”
panel-tab-switcher-heading-no-workspace = Ostatnie karty
panel-tab-switcher-next = Następna
panel-tab-switcher-previous = Poprzednia
panel-tab-switcher-browse = Przeglądaj
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Puść { $key } Przełącz
panel-tab-switcher-switch = Przełącz
panel-tab-switcher-cancel = Anuluj
panel-tab-switcher-close-tab = Zamknij kartę
panel-tab-switcher-close-both = Zamknij obie
panel-tab-switcher-close-all = Zamknij wszystkie
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Zamknięto { $count } kartę
        [few] Zamknięto { $count } karty
       *[many] Zamknięto { $count } kart
    }
panel-undo-closed-isolated-tab = Zamknięto izolowaną kartę
panel-undo-closed-typed-page = Zamknięto stronę z wpisanym tekstem
panel-undo-closed-split = Zamknięto Split
panel-undo-deleted-group = Usunięto grupę „{ $name }”
panel-undo-moved-group-to-favorites = Przeniesiono grupę „{ $name }” do Ulubionych
panel-undo-pinned-group = Przypięto grupę „{ $name }”
panel-undo-deleted-workspace = Usunięto Workspace „{ $name }”

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Zmień nazwę Workspace’a
panel-rename-title-group = Zmień nazwę grupy
panel-rename-tab-title = Zmień nazwę karty
panel-rename-tab-body = Karta bez nazwy pokazuje tytuł swojej strony.
panel-rename-split-title = Zmień nazwę Splitu
panel-rename-split-body = Split bez nazwy pokazuje tytuły swoich stron.
# The label of a name's text field.
panel-name-field = Nazwa
panel-rename-confirm = Zmień nazwę

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Nowy Workspace
panel-new-group-title = Nowa grupa
panel-new-feed-title = Nowy Satellite Feed
panel-edit-title-workspace = Edytuj Workspace
panel-edit-title-group = Edytuj grupę
panel-edit-title-tab = Edytuj kartę
panel-edit-feed-title = Edytuj Satellite Feed
panel-container-create = Utwórz
panel-container-save = Zachowaj
panel-container-cancel = Anuluj
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Izoluj ten Workspace
panel-form-isolate-note = Witryny w tym Workspace’ie dostają własne logowania i nie widzą Twoich logowań z innych Workspace’ów.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Archiwizuj nieaktywne karty
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Dodaj…
panel-form-name-empty = Nazwa nie może być pusta.
panel-edit-agent-color-locked = Workspace’y agentów zachowują własny kolor.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Użyj ustawienia domyślnego ({ $choice })
panel-form-colors-overridden = Rozszerzenie { $extension } zastępuje te kolory. Przezroczystość nadal działa.
panel-form-color-overridden = Rozszerzenie { $extension } zastępuje ten kolor.
panel-form-look-not-saved = Nie udało się zachować koloru lub emoji.
panel-form-not-saved = Nie udało się zachować Twoich zmian.
panel-delete-workspace-confirm = Usuń Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Kolor
panel-color-default = Domyślny { -brand-short-name(case: "gen") }
panel-color-custom = Własny kolor
panel-color-white = Biały
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, ciemny
panel-color-preset-light = { $color }, jasny
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Barwa i intensywność
panel-color-wheel-value = barwa { $hue }°, intensywność { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Kąt gradientu
panel-color-gradient = Gradient
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Początek
panel-color-end = Koniec
panel-color-start-label = Kolor początkowy
panel-color-end-label = Kolor końcowy
panel-color-add-end = Dodaj kolor końcowy
panel-color-remove-end = Usuń kolor końcowy
# A slider that makes the color lighter or darker.
panel-color-shade = Odcień
# The Shade slider's value.
panel-color-shade-dark = Ciemny { $percent }%
panel-color-shade-light = Jasny { $percent }%
panel-color-transparency = Przezroczystość
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Zacznij od swojego motywu Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Zmień w Ustawieniach

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } nie jest jeszcze gotowy. Folder się nie zmienił.
panel-folder-key-not-saved = { -brand-short-name } nie mógł zachować klucza synchronizacji na tym urządzeniu. Folder synchronizacji się nie zmienił.
panel-folder-key-found = { -brand-short-name } znalazł Twój klucz synchronizacji z wcześniejszej instalacji. Twoje Workspace’y znowu się synchronizują.
panel-folder-not-found = { -brand-short-name } nie może znaleźć folderu. Jeśli folder jest na dysku zewnętrznym, podłącz ten dysk.
panel-folder-not-reached = { -brand-short-name } nie może połączyć się z folderem. Synchronizacja ruszy, gdy folder będzie dostępny.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Zacząć od nowa z nowym kluczem synchronizacji?
panel-start-over-body = { -brand-short-name } utworzy nowy klucz synchronizacji dla tego urządzenia. Inne urządzenia przestaną synchronizować, dopóki nie dodasz ponownie każdego z nich. Jeśli to urządzenie ma jeszcze stary klucz synchronizacji, { -brand-short-name } usunie pliki starego klucza z folderu synchronizacji.
panel-start-over-confirm = Zacznij od nowa
panel-restore-not-a-key = Ten tekst nie jest kluczem zapasowym. Sprawdź klucz zapasowy.
panel-restore-no-folder = Najpierw wybierz folder synchronizacji.
panel-restore-unreachable = { -brand-short-name } nie może połączyć się z folderem synchronizacji. Spróbuj ponownie, gdy folder synchronizacji będzie dostępny.
panel-restore-mismatch = Klucz zapasowy nie pasuje do Workspace’ów w folderze synchronizacji.
panel-restore-done = Twoje Workspace’y zostały przywrócone i się synchronizują.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Usunąć Workspace „{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Zamknie się też { $count } karta z tego Workspace’a.
        [few] Zamkną się też { $count } karty z tego Workspace’a.
       *[many] Zamknie się też { $count } kart z tego Workspace’a.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Zamknie się też { $count } grupa z tego Workspace’a.
        [few] Zamkną się też { $count } grupy z tego Workspace’a.
       *[many] Zamknie się też { $count } grup z tego Workspace’a.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Izolować Workspace „{ $name }”?
panel-isolate-workspace-body = Witryny w tym Workspace’ie nie będą widzieć Twoich logowań z innych Workspace’ów. Każda karta w tym Workspace’ie wczyta się ponownie, a na używanych tu witrynach trzeba będzie zalogować się od nowa.
panel-isolate-workspace-confirm = Izoluj Workspace
panel-share-workspace-title = Wyłączyć izolację Workspace’a „{ $name }”?
panel-share-workspace-body = Karty tego Workspace’a będą dzielić logowania z Twoimi innymi Workspace’ami. Każda karta w tym Workspace’ie wczyta się ponownie, a logowania i dane witryn przechowywane tylko tutaj zostaną usunięte.
panel-share-workspace-confirm = Wyłącz izolację
panel-isolate-tab-title = Izolować tę kartę?
panel-isolate-tab-body = Izolowana karta trzyma logowania osobno od Workspace’a.
panel-isolate-tab-confirm = Izoluj
# The name of the three choices below.
panel-isolate-tab-sign-ins = Logowania na { $site }
panel-isolate-tab-sign-ins-move = Przenieś logowania { $site } do karty
panel-isolate-tab-sign-ins-copy = Skopiuj logowania { $site } do karty
panel-isolate-tab-sign-ins-signed-out = Zacznij bez logowania na { $site }
panel-share-tab-title = Wyłączyć izolację tej karty?
panel-share-tab-body = Karta wczyta się ponownie z logowaniami Twojego Workspace’a, a { -brand-short-name } usunie własne logowania i dane witryn tej karty.
panel-share-tab-confirm = Wyłącz izolację

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Przenieść tę kartę do „{ $name }”?
        [few] Przenieść { $count } karty do „{ $name }”?
       *[many] Przenieść { $count } kart do „{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Przenieś
        [few] Przenieś karty
       *[many] Przenieś karty
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] „{ $name }” to izolowany Workspace, w którym witryny nie widzą logowań z Twoich innych Workspace’ów. Karta wczyta się ponownie w „{ $name }” i może być potrzebne ponowne logowanie.
        [few] „{ $name }” to izolowany Workspace, w którym witryny nie widzą logowań z Twoich innych Workspace’ów. Karty wczytają się ponownie w „{ $name }” i może być potrzebne ponowne logowanie.
       *[many] „{ $name }” to izolowany Workspace, w którym witryny nie widzą logowań z Twoich innych Workspace’ów. Karty wczytają się ponownie w „{ $name }” i może być potrzebne ponowne logowanie.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Ta karta opuszcza izolowany Workspace i wczyta się ponownie w „{ $name }” z Twoimi logowaniami, więc może być potrzebne ponowne logowanie.
        [few] { $count } karty opuszczają izolowany Workspace i wczytają się ponownie w „{ $name }” z Twoimi logowaniami, więc może być potrzebne ponowne logowanie.
       *[many] { $count } kart opuszcza izolowany Workspace i wczyta się ponownie w „{ $name }” z Twoimi logowaniami, więc może być potrzebne ponowne logowanie.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Ta karta wczyta się ponownie w „{ $name }”, gdzie są osobne logowania. Może być potrzebne ponowne logowanie.
        [few] { $count } karty wczytają się ponownie w „{ $name }”, gdzie są osobne logowania. Może być potrzebne ponowne logowanie.
       *[many] { $count } kart wczyta się ponownie w „{ $name }”, gdzie są osobne logowania. Może być potrzebne ponowne logowanie.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Przekazać tę kartę agentowi { $agent }?
        [few] Przekazać { $count } karty agentowi { $agent }?
       *[many] Przekazać { $count } kart agentowi { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } może odczytywać kartę i w niej działać.
        [few] { $agent } może odczytywać karty i w nich działać.
       *[many] { $agent } może odczytywać karty i w nich działać.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Karta zachowa Twoje logowania, więc { $agent } może ich używać.
        [few] Karty zachowają Twoje logowania, więc { $agent } może ich używać.
       *[many] Karty zachowają Twoje logowania, więc { $agent } może ich używać.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Karta wczyta się ponownie w Workspace’ie z osobnymi logowaniami, więc { $agent } nie może używać Twoich.
        [few] Karty wczytają się ponownie w Workspace’ie z osobnymi logowaniami, więc { $agent } nie może używać Twoich.
       *[many] Karty wczytają się ponownie w Workspace’ie z osobnymi logowaniami, więc { $agent } nie może używać Twoich.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Karta wczyta się ponownie z Twoimi logowaniami, więc { $agent } może ich używać.
        [few] Karty wczytają się ponownie z Twoimi logowaniami, więc { $agent } może ich używać.
       *[many] Karty wczytają się ponownie z Twoimi logowaniami, więc { $agent } może ich używać.
    }
panel-hand-over-confirm = Przekaż
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Dołącz strony odwiedzone wcześniej w tej karcie
        [few] Dołącz strony odwiedzone wcześniej w tych kartach
       *[many] Dołącz strony odwiedzone wcześniej w tych kartach
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Pozwól agentowi { $agent } odczytywać i dodawać notatki Markup na witrynie tej strony
        [few] Pozwól agentowi { $agent } odczytywać i dodawać notatki Markup na witrynach tych stron
       *[many] Pozwól agentowi { $agent } odczytywać i dodawać notatki Markup na witrynach tych stron
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Usunąć „{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Zostaw lub zamknij kartę ze środka.
        [few] Zostaw lub zamknij { $count } karty ze środka.
       *[many] Zostaw lub zamknij { $count } kart ze środka.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Zostaw kartę
        [few] Zostaw karty
       *[many] Zostaw karty
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Zamknij kartę
        [few] Zamknij karty
       *[many] Zamknij karty
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Zostaw lub usuń grupę ze środka.
        [few] Zostaw lub usuń { $count } grupy ze środka.
       *[many] Zostaw lub usuń { $count } grup ze środka.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Zostaw grupę
        [few] Zostaw grupy
       *[many] Zostaw grupy
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Usuń grupę
        [few] Usuń grupy
       *[many] Usuń grupy
    }
panel-delete-group-body-both =
    Zostaw lub usuń to, co jest w środku: { $tabs ->
        [one] { $tabs } kartę
        [few] { $tabs } karty
       *[many] { $tabs } kart
    } i { $groups ->
        [one] { $groups } grupę
        [few] { $groups } grupy
       *[many] { $groups } grup
    }.
panel-delete-group-keep-all = Zostaw wszystko
panel-delete-group-delete-all = Usuń wszystko

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = To urządzenie synchronizuje się z Twoimi innymi urządzeniami.
panel-pairing-failed =
    { $verb ->
        [Setup] Konfiguracja się nie powiodła: { $reason }
        [Restore] Przywracanie się nie powiodło: { $reason }
       *[Join] Dołączanie się nie powiodło: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } nie może połączyć się z Twoim folderem synchronizacji.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } potrzebuje dostępu do Pęku kluczy.
        [win] { -brand-short-name } potrzebuje dostępu do Menedżera poświadczeń systemu Windows.
       *[other] { -brand-short-name } potrzebuje Twojej bazy kluczy.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } nie może odblokować klucza synchronizacji zachowanego na tym urządzeniu.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = najpierw wybierz folder synchronizacji.
panel-pairing-reason-own-unreadable = { -brand-short-name } nie może odczytać Workspace’ów na tym urządzeniu.
panel-pairing-try-again = Spróbuj ponownie
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Zezwól na dostęp
panel-pairing-send-report = Wyślij zgłoszenie…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Pliki w Twoim folderze synchronizacji są za duże, aby je zsynchronizować.
panel-synced-never = Jeszcze nie zsynchronizowano
panel-synced-now = Zsynchronizowano przed chwilą
panel-synced-minutes =
    { $count ->
        [one] Zsynchronizowano { $count } minutę temu
        [few] Zsynchronizowano { $count } minuty temu
       *[many] Zsynchronizowano { $count } minut temu
    }
panel-synced-hours =
    { $count ->
        [one] Zsynchronizowano { $count } godzinę temu
        [few] Zsynchronizowano { $count } godziny temu
       *[many] Zsynchronizowano { $count } godzin temu
    }
panel-synced-days =
    { $count ->
        [one] Zsynchronizowano { $count } dzień temu
        [few] Zsynchronizowano { $count } dni temu
       *[many] Zsynchronizowano { $count } dni temu
    }
panel-last-synced-now = Ostatnia synchronizacja przed chwilą
panel-last-synced-minutes =
    { $count ->
        [one] Ostatnia synchronizacja { $count } minutę temu
        [few] Ostatnia synchronizacja { $count } minuty temu
       *[many] Ostatnia synchronizacja { $count } minut temu
    }
panel-last-synced-hours =
    { $count ->
        [one] Ostatnia synchronizacja { $count } godzinę temu
        [few] Ostatnia synchronizacja { $count } godziny temu
       *[many] Ostatnia synchronizacja { $count } godzin temu
    }
panel-last-synced-days =
    { $count ->
        [one] Ostatnia synchronizacja { $count } dzień temu
        [few] Ostatnia synchronizacja { $count } dni temu
       *[many] Ostatnia synchronizacja { $count } dni temu
    }
panel-sync-syncing = Synchronizowanie…
panel-sync-private-window = Karty w oknach prywatnych nie są zachowywane ani synchronizowane.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Karty w oknach zautomatyzowanych nie są zachowywane ani synchronizowane.
# The footer has room for a few words.
panel-sync-footer-stopped = Synchronizacja zatrzymana
panel-sync-footer-unreachable = Folder synchronizacji niedostępny
panel-sync-footer-check-devices = Sprawdź swoje urządzenia
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Zamknij
panel-sync-off-title = Synchronizacja jest wyłączona
panel-sync-stopped-title = Synchronizacja zatrzymana
panel-sync-joining-title = Oczekiwanie na klucz synchronizacji
panel-sync-folder-missing-title = Nie można znaleźć folderu { $name }
panel-sync-folder-missing-title-unnamed = Nie można znaleźć folderu synchronizacji
panel-sync-folder-gone-title = W folderze { $name } brakuje plików { -brand-short-name(case: "gen") }
panel-sync-folder-gone-title-unnamed = W folderze synchronizacji brakuje plików { -brand-short-name(case: "gen") }
panel-sync-folder-denied-title = Brak dostępu do folderu synchronizacji
panel-sync-folder-sign-in-title = Nie można się zalogować do folderu synchronizacji
panel-sync-unpaired-title = Inne urządzenie używa folderu { $name }
panel-sync-unpaired-title-unnamed = Inne urządzenie używa folderu synchronizacji
panel-sync-newer-title = Nie można synchronizować z innym urządzeniem
panel-sync-newer-own-title = Nie można synchronizować tego urządzenia
panel-sync-clock-ahead-title = Zegar urządzenia { $device } się spieszy
panel-sync-clocks-title = Sprawdź zegary swoich urządzeń
panel-sync-key-unreadable-title = Synchronizacja wymaga dostępu
panel-sync-offline-title = Folder { $name } jest niedostępny
panel-sync-offline-title-unnamed = Folder synchronizacji jest niedostępny
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Program pomocniczy synchronizacji { -brand-short-name(case: "gen") } nie odpowiada

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Nie można zmieniać ustawień synchronizacji, gdy każde otwarte okno jest prywatne
panel-sync-not-ready-title = Ustawienia synchronizacji pojawią się, gdy { -brand-short-name } otworzy okno
# Shown while a sync folder the user chose is set up.
panel-sync-working = Konfigurowanie synchronizacji z folderem { $name }…
panel-sync-no-folder-detail = Twoje Workspace’y są tylko na tym urządzeniu. Aby synchronizować, wybierz folder dostępny dla każdego urządzenia.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Twoje Workspace’y zostają na tym urządzeniu. { -brand-short-name } wznowi synchronizację, gdy folder { $name } będzie dostępny.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Twoje Workspace’y zostają na tym urządzeniu. { -brand-short-name } zacznie synchronizować, gdy folder { $name } będzie dostępny.
panel-sync-helper-detail = Twoje Workspace’y zostają na tym urządzeniu, a { -brand-short-name } dalej próbuje.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Podłącz dysk, na którym jest folder { $name }, albo wybierz Zmień… i wskaż folder { $name } w nowym miejscu.
panel-sync-folder-gone-detail = Jeśli folder { $name } został przeniesiony, wskaż go w nowym miejscu. W przeciwnym razie skonfiguruj folder { $name } ponownie.
panel-sync-folder-denied-page-title = { -brand-short-name } nie może otworzyć folderu { $name }
panel-sync-folder-denied-detail = { -brand-short-name } potrzebuje uprawnień do odczytu i zapisu w folderze { $name }.
panel-sync-sign-in-cloud-title = Zaloguj się ponownie do usługi { $service }
panel-sync-sign-in-cloud-detail = Usługa { $service } przestała przyjmować logowanie { -brand-short-name(case: "gen") }. To urządzenie nie może synchronizować, dopóki nie zalogujesz się ponownie do usługi { $service }.
panel-sync-sign-in-server-title = Serwer { $server } nie przyjął logowania
panel-sync-sign-in-server-detail = Sprawdź nazwę użytkownika i hasło do serwera { $server }.
panel-sync-too-large-detail = Pliki w folderze { $name } są za duże, aby je zsynchronizować. Wybierz inny folder.
panel-sync-key-gone-title = Synchronizacja jest wyłączona na tym urządzeniu
panel-sync-key-gone-detail = To urządzenie nie ma klucza synchronizacji do Workspace’ów w folderze { $name }. Twoje Workspace’y są bezpieczne na tym urządzeniu.
panel-sync-key-sealed-title = { -brand-short-name } nie może odblokować klucza synchronizacji zachowanego na tym urządzeniu
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Pozycja Pęku kluczy, która otwiera to, co { -brand-short-name } zachował na tym urządzeniu, zniknęła albo należy do innej kopii { -brand-short-name(case: "gen") }, więc synchronizacja jest wyłączona na tym urządzeniu.
        [win] Pozycja Menedżera poświadczeń systemu Windows, która otwiera to, co { -brand-short-name } zachował na tym urządzeniu, zniknęła albo należy do innej kopii { -brand-short-name(case: "gen") }, więc synchronizacja jest wyłączona na tym urządzeniu.
       *[other] Pozycja bazy kluczy, która otwiera to, co { -brand-short-name } zachował na tym urządzeniu, zniknęła albo należy do innej kopii { -brand-short-name(case: "gen") }, więc synchronizacja jest wyłączona na tym urządzeniu.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Synchronizacja wymaga dostępu do Pęku kluczy
        [win] Synchronizacja wymaga dostępu do Menedżera poświadczeń
       *[other] Synchronizacja wymaga bazy kluczy
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Gdy macOS zapyta, wybierz Zawsze pozwalaj.
        [win] Spróbuj ponownie albo uruchom to urządzenie ponownie.
       *[other] Odblokuj bazę kluczy, gdy pojawi się pytanie.
    }
panel-sync-joining-detail = To urządzenie potrzebuje klucza synchronizacji do folderu { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Inne urządzenie ma inny klucz synchronizacji. Na innym urządzeniu przejdź do Ustawienia › Synchronizacja i urządzenia › Dodaj urządzenie. Potem wpisz kod na tym urządzeniu.
panel-sync-newer-device-detail = Urządzenie { $device } ma nowszą wersję { -brand-short-name(case: "gen") }, więc to urządzenie nie może synchronizować z urządzeniem { $device }. Zaktualizuj { -brand-short-name(case: "acc") } na tym urządzeniu.
panel-sync-newer-devices-detail = Urządzenia { $devices } mają nowszą wersję { -brand-short-name(case: "gen") }, więc to urządzenie nie może synchronizować z nowszą wersją. Zaktualizuj { -brand-short-name(case: "acc") } na tym urządzeniu.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Inne urządzenie ma nowszą wersję { -brand-short-name(case: "gen") }, więc to urządzenie nie może synchronizować z nowszą wersją. Zaktualizuj { -brand-short-name(case: "acc") } na tym urządzeniu.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Workspace’y na tym urządzeniu zapisał nowszy { -brand-short-name }. Zaktualizuj { -brand-short-name(case: "acc") } na tym urządzeniu, aby dalej synchronizować.
panel-sync-clock-ahead-detail = Na urządzeniu { $device } ustaw poprawny czas.
panel-sync-clocks-detail = Na każdym ze swoich urządzeń sprawdź, czy zegar pokazuje poprawny czas.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Pokaż szczegóły
panel-sync-now = Synchronizuj teraz
panel-sync-try-again = Spróbuj ponownie
panel-sync-enter-code = Wpisz kod…
panel-sync-restore = Przywróć z kopii zapasowej…
panel-sync-choose-folder = Wybierz folder…
panel-sync-choose-another = Wybierz inny folder…
panel-sync-set-up-again = Skonfiguruj folder ponownie
panel-sync-sign-in-cloud-action = Zaloguj się do usługi { $service }…
panel-sync-edit-connection = Edytuj połączenie…
panel-sync-start-over = Zacznij od nowa z nowym kluczem synchronizacji…
panel-sync-dismiss = Zamknij
panel-sync-check-updates = Sprawdź dostępność aktualizacji…
panel-sync-stop-label = Zatrzymaj synchronizację
panel-sync-stop-title = Zatrzymać synchronizację z folderem { $name }?
panel-sync-stop-body = Twoje Workspace’y zostają na tym urządzeniu. To urządzenie przestanie synchronizować, dopóki nie wybierzesz ponownie folderu synchronizacji.
panel-sync-stop-body-server = Twoje Workspace’y zostają na tym urządzeniu. To urządzenie przestanie synchronizować, dopóki nie wybierzesz ponownie folderu synchronizacji. { -brand-short-name } zapomni też logowanie do serwera { $server }.
panel-sync-stop-body-cloud = Twoje Workspace’y zostają na tym urządzeniu. To urządzenie przestanie synchronizować, dopóki nie wybierzesz ponownie folderu synchronizacji. { -brand-short-name } zapomni też logowanie do usługi { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Twój dysk jest pełny.
panel-local-cause-denied = { -brand-short-name } nie ma uprawnień do zapisu w swoim profilu.
panel-local-cause-disk = Wystąpił problem z Twoim dyskiem.
