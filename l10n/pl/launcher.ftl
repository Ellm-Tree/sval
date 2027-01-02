# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Otwarte karty
launcher-section-favorites =
    .label = Piny i Ulubione
launcher-section-history =
    .label = Historia
launcher-section-suggestions =
    .label = Podpowiedzi wyszukiwania

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Ostatnie karty

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Często odwiedzane witryny

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Ostatnie wyszukiwania

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Kalkulator
launcher-section-convert =
    .label = Przeliczanie
launcher-section-date =
    .label = Data
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Wyszukiwanie
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Ostatnie obliczenia

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, Workspace „{ $workspace }”
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Polecenia { -brand-short-name(case: "gen") }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Przejdź do „{ $name }”
launcher-command-go-to-workspace-synonyms = workspace, przełącz, obszar roboczy, przestrzeń, switch
launcher-command-go-to-workspace-description = Pokaż karty tego Workspace’a w tym oknie
launcher-command-next-workspace = Następny Workspace
launcher-command-next-workspace-synonyms = przełącz workspace, dalej, naprzód, nastepny, obszar roboczy, space
launcher-command-next-workspace-description = Pokaż w tym oknie następny Workspace z Twojej listy
launcher-command-previous-workspace = Poprzedni Workspace
launcher-command-previous-workspace-synonyms = przełącz workspace, wstecz, obszar roboczy, space
launcher-command-previous-workspace-description = Pokaż w tym oknie poprzedni Workspace z Twojej listy
launcher-command-new-workspace = Nowy Workspace
launcher-command-new-workspace-synonyms = dodaj workspace, utwórz workspace, utworz workspace, obszar roboczy, space
launcher-command-new-workspace-description = Załóż pusty Workspace na nowy zestaw kart
launcher-command-rename-workspace = Zmień nazwę Workspace’a
launcher-command-rename-workspace-synonyms = edytuj workspace, nazwa, zmien nazwe, kolor, emoji, rename
launcher-command-rename-workspace-description = Zmień nazwę, kolor i emoji tego Workspace’a
launcher-command-move-tab = Przenieś tę kartę do…
launcher-command-move-tab-synonyms = wyślij kartę, przenies karte, workspace
launcher-command-move-tab-description = Wyślij bieżącą kartę do innego Workspace’a
launcher-command-rename-tab = Zmień nazwę tej karty
launcher-command-rename-tab-synonyms = nazwa, tytuł, tytul, etykieta, zmien nazwe, rename
launcher-command-rename-tab-description = Nadaj karcie własną nazwę
launcher-command-remove-tab-name = Usuń nazwę tej karty
launcher-command-remove-tab-name-synonyms = wyczyść nazwę, usun nazwe, przywróć nazwę, cofnij zmianę nazwy, tytuł strony, użyj tytułu
launcher-command-remove-tab-name-description = Pokazuj na karcie znowu tytuł strony
launcher-command-pin = Przypnij tę kartę
launcher-command-pin-synonyms = pin, przypnij, zachowaj, zostaw
launcher-command-pin-description = Zrób z karty Pin nad kartami w każdym Workspace’ie
launcher-command-pin-here = Przypnij tę kartę do tego Workspace’a
launcher-command-pin-here-synonyms = pin, przypnij, zachowaj, tylko tutaj, ten workspace
launcher-command-pin-here-description = Zrób z karty Pin nad kartami tylko w tym Workspace’ie
launcher-command-unpin = Przenieś ten Pin do Ulubionych
launcher-command-unpin-synonyms = odepnij, usuń pin, usun pin, ulubione, unpin
launcher-command-unpin-description = Usuń Pin i zostaw stronę w Ulubionych
launcher-command-add-favorite = Dodaj do Ulubionych
launcher-command-add-favorite-synonyms = zakładka, zakladka, gwiazdka, ulubione, zapisz stronę, bookmark
launcher-command-add-favorite-description = Zapisz stronę w swoich Ulubionych
launcher-command-manage-favorites = Zarządzaj Ulubionymi
launcher-command-manage-favorites-synonyms = zakładki, zakladki, porządkuj, uporzadkuj, edytuj ulubione, biblioteka, bookmarks
launcher-command-manage-favorites-description = Przenoś, zmieniaj nazwy i usuwaj wiele Ulubionych naraz
launcher-command-copy-address = Kopiuj adres
launcher-command-copy-address-synonyms = url, link, odnośnik, odnosnik, kopiuj link
launcher-command-copy-address-description = Umieść adres strony w schowku
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Skopiowano adres
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Skopiowano adresy
launcher-command-copy-clean-address = Kopiuj czysty adres
launcher-command-copy-clean-address-synonyms = url, link, odnośnik, odnosnik, kopiuj link, czysty link, śledzenie, sledzenie, tracking, utm
launcher-command-copy-clean-address-description = Skopiuj adres strony bez parametrów śledzących
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Skopiowano czysty adres
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Skopiowano czyste adresy
launcher-command-copy-markdown-link = Kopiuj odnośnik Markdown
launcher-command-copy-markdown-link-synonyms = md, link, odnośnik, odnosnik, kopiuj link, tytuł, tytul
launcher-command-copy-markdown-link-description = Skopiuj tytuł i adres strony jako odnośnik Markdown
launcher-command-unload-tab = Uśpij tę kartę
launcher-command-unload-tab-synonyms = uspij, zwolnij, pamięć, pamiec, wstrzymaj, odrzuć, unload, suspend
launcher-command-unload-tab-description = Zwolnij pamięć karty do czasu, aż do niej wrócisz
launcher-command-keep-tab-loaded = Nie usypiaj tej karty
launcher-command-keep-tab-loaded-synonyms = zostaw wczytaną, nigdy nie usypiaj, nie usypiaj, pamięć, pamiec, w tle
launcher-command-keep-tab-loaded-description = Nie pozwalaj { -brand-short-name(case: "dat") } usypiać tej karty
launcher-command-let-tab-unload = Pozwól usypiać tę kartę
launcher-command-let-tab-unload-synonyms = usypianie, uśpij, uspij, sen, pamięć, pamiec, zwolnij
launcher-command-let-tab-unload-description = Pozwól { -brand-short-name(case: "dat") } usypiać kartę, aby oszczędzać pamięć
launcher-command-duplicate = Duplikuj kartę
launcher-command-duplicate-synonyms = kopiuj kartę, kopiuj karte, klonuj, karta, duplicate
launcher-command-duplicate-description = Otwórz drugą kopię strony w nowej karcie
launcher-command-archive = Archiwizuj tę kartę
launcher-command-archive-synonyms = odłóż, odloz, nieaktywna, później, pozniej, archiwum
launcher-command-archive-description = Przenieś kartę do Historia › Zarchiwizowane karty
launcher-command-reopen-tab = Przywróć zamkniętą kartę
launcher-command-reopen-tab-synonyms = cofnij zamknięcie, cofnij zamkniecie, przywróć kartę, przywroc karte, zamknięta karta
launcher-command-reopen-tab-description = Przywróć ostatnio zamkniętą kartę
launcher-command-mute = Wycisz kartę
launcher-command-mute-synonyms = dźwięk, dzwiek, audio, cisza, wycisz
launcher-command-mute-description = Wyłącz dźwięk z karty
launcher-command-unmute = Włącz dźwięk karty
launcher-command-unmute-synonyms = dźwięk, dzwiek, audio
launcher-command-unmute-description = Włącz z powrotem dźwięk karty
launcher-command-reader-view = Tryb czytania
launcher-command-reader-view-synonyms = czytanie, artykuł, artykul, czytaj, popraw czytelność, reader
launcher-command-reader-view-description = Pokaż artykuł bez reszty witryny dookoła
launcher-command-split-with = Podziel z…
launcher-command-split-with-synonyms = split, obok siebie, kafelki, część, podzielony widok, podziel
launcher-command-split-with-description = Pokaż kartę obok innej karty w Splicie
launcher-command-close-split = Zamknij Split
launcher-command-close-split-synonyms = rozdziel, zakończ split, zakoncz split, unsplit
launcher-command-close-split-description = Rozdziel Split na pojedyncze karty
launcher-command-swap-panes = Zamień części
launcher-command-swap-panes-synonyms = odwróć, odwroc, zamień, zamien, split
launcher-command-swap-panes-description = Zamień stronami dwie karty Splitu
launcher-command-toggle-panel = Pokaż lub ukryj panel Workspace’ów
launcher-command-toggle-panel-synonyms = panel boczny, panel, panel workspace, karty, sidebar
launcher-command-toggle-panel-description = Pokaż lub ukryj listę kart z boku okna
launcher-command-enter-full-screen = Włącz tryb pełnoekranowy
launcher-command-enter-full-screen-synonyms = pełny ekran, pelny ekran, prezentacja, fullscreen
launcher-command-enter-full-screen-description = Wypełnij oknem cały ekran
launcher-command-exit-full-screen = Opuść tryb pełnoekranowy
launcher-command-exit-full-screen-synonyms = pełny ekran, pelny ekran, wyjdź, wyjdz, przywróć, fullscreen
launcher-command-exit-full-screen-description = Zmniejsz okno, aby nie wypełniało ekranu
launcher-command-create-markup = Utwórz Markup
launcher-command-create-markup-synonyms = markup, adnotacje, oznacz, wyróżnij, wyroznij, notatka, notatki, komentarz, zadanie, do zrobienia, todo, opinia
launcher-command-create-markup-description = Wyróżniaj tekst oraz przypinaj zadania i komentarze do tej strony
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Skopiowano odnośnik z notatkami Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Ta strona ma za dużo notatek lub odpowiedzi, aby je udostępnić
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } może udostępnić z jednej strony do { $notes } notatek i { $replies } odpowiedzi.
launcher-command-exit-markup = Zakończ Markup
launcher-command-exit-markup-synonyms = markup, adnotacje, oznacz, gotowe, wyjdź, wyjdz
launcher-command-exit-markup-description = Przestań dodawać notatki do tej strony
launcher-command-enter-zero-g = Włącz Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, pływający pasek adresu, plywajacy pasek adresu, bez rozpraszania, skupienie, szkło, focus
launcher-command-enter-zero-g-description = Ukryj panel Workspace’ów i unieś pasek adresu nad stroną
launcher-command-exit-zero-g = Wyłącz Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, pływający pasek adresu, plywajacy pasek adresu, wyjdź, wyjdz, przywróć, pasek narzędzi
launcher-command-exit-zero-g-description = Przywróć pasek narzędzi i panel Workspace’ów do stanu sprzed Zero-G
launcher-command-site-privacy = Prywatność i bezpieczeństwo
launcher-command-site-privacy-synonyms = witryna, elementy śledzące, trackery, uprawnienia, tarcza, ochrona
launcher-command-site-privacy-description = Zobacz, co { -brand-short-name } blokuje na tej witrynie, i zmień jej ochronę
launcher-command-site-settings = Ustawienia witryny
launcher-command-site-settings-synonyms = uprawnienia, kamera, mikrofon, położenie, polozenie, lokalizacja, powiadomienia, multimedia, automatyczne odtwarzanie, javascript
launcher-command-site-settings-description = Wybierz, czego może używać witryna, na przykład kamery i Twojego położenia
launcher-command-style-site = Colorshift dla tej witryny
launcher-command-style-site-synonyms = colorshift, styl, kolory, tryb ciemny, dark mode, czcionka, motyw, wygląd, wyglad
launcher-command-style-site-description = Zmień kolory i czcionki witryny
launcher-command-clear-site-data = Wyczyść dane witryny
launcher-command-clear-site-data-synonyms = ciasteczka, cookies, wyloguj, zapomnij witrynę
launcher-command-clear-site-data-description = Usuń ciasteczka i przechowywane dane witryny
launcher-command-block-javascript = Blokuj JavaScript
launcher-command-block-javascript-description = Nie pozwalaj na uruchamianie skryptów na tej witrynie
launcher-command-allow-javascript = Zezwalaj na JavaScript
launcher-command-allow-javascript-description = Pozwól znowu uruchamiać skrypty na tej witrynie
launcher-command-javascript-synonyms = js, skrypty, javascript
launcher-command-give-back = Oddaj Workspace
launcher-command-give-back-synonyms = agent, zwróć kontrolę, zwroc kontrole, oddaj
launcher-command-give-back-description = Oddaj Workspace agentowi, od którego przejęto kontrolę
launcher-command-agent-settings = Ustawienia dostępu agentów
launcher-command-agent-settings-synonyms = agenci, agent, mcp, parowanie
launcher-command-agent-settings-description = Włącz dostęp agentów, połącz aplikacje AI i wybierz, co może robić każdy sparowany agent
launcher-command-settings-general = Ustawienia ogólne
launcher-command-settings-general-description = Ustaw { -brand-short-name(case: "acc") } jako domyślną przeglądarkę oraz zmień stronę startową, języki i wydajność
launcher-command-settings-appearance = Ustawienia wyglądu
launcher-command-settings-appearance-description = Zmień motyw, układ okna, pasek adresu, powiększenie, czcionki i kontrast
launcher-command-settings-tabs = Ustawienia kart
launcher-command-settings-tabs-description = Zmień, kiedy nieaktywne karty są archiwizowane i jak przechodzisz między kartami
launcher-command-settings-links = Ustawienia odnośników
launcher-command-settings-links-description = Wybierz, gdzie otwierają się odnośniki z innych aplikacji i ze stron
launcher-command-settings-search = Ustawienia wyszukiwania i Launchera
launcher-command-settings-search-description = Wybierz wyszukiwarkę i to, co podpowiada Launcher
launcher-command-settings-downloads = Ustawienia pobierania
launcher-command-settings-downloads-description = Wybierz, gdzie zapisywane są pliki i czym otwiera się każdy rodzaj pliku
launcher-command-settings-privacy = Ustawienia prywatności i ochrony
launcher-command-settings-privacy-description = Zmień blokowanie reklam i elementów śledzących, ochronę przed fingerprintingiem i zabezpieczone połączenia
launcher-command-settings-history = Ustawienia historii i danych
launcher-command-settings-history-description = Wybierz, co { -brand-short-name } zapamiętuje, i wyczyść ciasteczka oraz dane witryn
launcher-command-settings-passwords = Ustawienia haseł
launcher-command-settings-passwords-description = Wybierz menedżera haseł i zarządzaj kluczami zabezpieczającymi
launcher-command-settings-sites = Ustawienia witryn
launcher-command-settings-sites-description = Zobacz i zmień, czego może używać każda witryna
launcher-command-settings-sync = Ustawienia synchronizacji i urządzeń
launcher-command-settings-sync-description = Synchronizuj swoje Workspace’y i zobacz swoje urządzenia
launcher-command-settings-keyboard = Ustawienia skrótów klawiaturowych
launcher-command-settings-keyboard-description = Zobacz i zmień skróty klawiaturowe { -brand-short-name(case: "gen") }
launcher-command-settings-synonyms = preferencje, opcje, ustawienia, preferences, options
launcher-command-downloads = Pobrane
launcher-command-downloads-synonyms = pliki, pobrane, pobieranie, downloads
launcher-command-downloads-description = Zobacz pobrane pliki
launcher-command-extensions = Rozszerzenia
launcher-command-extensions-synonyms = dodatki, wtyczki, add-ons, addons, plugins
launcher-command-extensions-description = Dodawaj, usuwaj i konfiguruj swoje rozszerzenia
launcher-command-new-peek = Nowe okno Peek
launcher-command-new-peek-synonyms = Peek, jednorazowe, tymczasowe
launcher-command-new-peek-description = Otwórz pusty Peek na stronę, której nie zostawisz w żadnym Workspace’ie
launcher-command-private-window = Nowe okno prywatne
launcher-command-private-window-synonyms = incognito, tryb prywatny, prywatne przeglądanie, prywatne
launcher-command-private-window-description = Przeglądaj bez zachowywania historii i ciasteczek po zamknięciu okna
launcher-command-print = Drukuj
launcher-command-print-synonyms = drukarka, wydruk
launcher-command-print-description = Wyślij stronę do drukarki
launcher-command-save-pdf = Zapisz jako PDF
launcher-command-save-pdf-synonyms = pdf, eksport, eksportuj
launcher-command-save-pdf-description = Otwórz podgląd wydruku ustawiony na zapis strony jako PDF
launcher-command-screenshot = Wykonaj zrzut ekranu
launcher-command-screenshot-synonyms = zrzut, zrzut ekranu, przechwyć, screenshot
launcher-command-screenshot-description = Zapisz całą stronę lub jej część jako obraz
launcher-command-translate = Przetłumacz tekst
launcher-command-translate-synonyms = język, jezyk, tłumaczenie, tlumaczenie, tłumacz
launcher-command-translate-description = Otwórz kartę, która tłumaczy wpisany lub wklejony tekst
launcher-command-clear-history = Wyczyść historię
launcher-command-clear-history-synonyms = usuń historię, usun historie, zapomnij, pamięć podręczna, cache, ciasteczka, cookies
launcher-command-clear-history-description = Wybierz, którą historię, ciasteczka i pamięć podręczną usunąć
launcher-command-restart = Uruchom { -brand-short-name(case: "acc") } ponownie
launcher-command-restart-synonyms = restart, uruchom ponownie, zrestartuj
launcher-command-restart-description = Zamknij { -brand-short-name(case: "acc") } i otwórz ponownie z Twoimi kartami
launcher-command-inspect = Zbadaj stronę
launcher-command-inspect-synonyms = devtools, narzędzia dla programistów, narzedzia dla programistow, inspektor
launcher-command-inspect-description = Otwórz narzędzia dla programistów na tej stronie
launcher-command-view-source = Pokaż źródło strony
launcher-command-view-source-synonyms = źródło, zrodlo, html
launcher-command-view-source-description = Pokaż kod HTML strony
launcher-command-color-picker = Próbnik kolorów
launcher-command-color-picker-synonyms = kolor, pipeta, kroplomierz
launcher-command-color-picker-description = Pobierz kolor z dowolnego miejsca strony
launcher-command-history = Historia
launcher-command-history-synonyms = odwiedzone, poprzednie strony, archiwum
launcher-command-history-description = Przeszukaj odwiedzone strony

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Wybierz Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Wybierz kartę
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace’y
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Karty
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Bieżący
launcher-choice-new-workspace = Nowy Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Nowy Workspace „{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Wstecz
    .title = Wstecz

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Otwórz
launcher-hint-search = Szukaj
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Otwórz w nowej karcie
launcher-hint-search-new-tab = Szukaj w nowej karcie
launcher-hint-switch-tab = Przejdź do karty
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Przejdź do: { $workspace }
launcher-hint-pin = Przejdź do Pina
launcher-hint-favorite = Przejdź do ulubionej strony
launcher-hint-run = Uruchom
launcher-hint-choose = Wybierz
launcher-hint-move-here = Przenieś tutaj
launcher-hint-split = Podziel
launcher-hint-create = Utwórz
# On the answer card, which Enter copies.
launcher-hint-copy = Kopiuj
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Użyj

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Wybierz
launcher-foot-open = Otwórz
launcher-foot-new-tab = Nowa karta
launcher-foot-new-peek = Nowy Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Otwórz Workspace w nowym oknie
launcher-foot-split = Podziel
launcher-foot-split-with-tab = Podziel z tą kartą
launcher-foot-remove = Usuń
launcher-foot-runs-anywhere = Uruchamia to polecenie z dowolnego miejsca
launcher-foot-no-shortcut = Brak skrótu
launcher-foot-opens-list = Otwiera listę
launcher-foot-back = Wstecz
launcher-foot-close = Zamknij
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Inne postaci
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Ostatnie obliczenia

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Kopiuj
    .aria-label = Kopiuj wynik
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Skopiowano
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Dokończ działanie, aby zaktualizować wynik

# The small labels of the answer's other forms.
launcher-answer-form-hex = Szesnastkowo
launcher-answer-form-binary = Dwójkowo
launcher-answer-form-fraction = Ułamek
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Zaokrąglenie
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Wykładniczo
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Tygodnie
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Dni robocze

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Długość
launcher-answer-kind-mass = Masa
launcher-answer-kind-speed = Prędkość
launcher-answer-kind-angle = Kąt
launcher-answer-kind-force = Siła
launcher-answer-kind-temperature = Temperatura
launcher-answer-kind-timezone = Strefa czasowa
launcher-answer-kind-data = Rozmiar danych

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] dzień
        [few] dni
       *[many] dni
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } tydzień
        [few] { $weeks } tygodnie
       *[many] { $weeks } tygodni
    }, { $days ->
        [one] { $days } dzień
        [few] { $days } dni
       *[many] { $days } dni
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, Workspace agenta { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Szukaj, przejdź do karty lub uruchom polecenie

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Otwórz Launcher
launcher-keys-new-tab = Otwórz w nowej karcie
launcher-keys-new-peek = Otwórz w Peeku
launcher-keys-split = Otwórz obok tej karty w Splicie

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Wskazówka: naciśnij <kbd>{ $key }</kbd>, aby szukać, przechodzić między kartami lub uruchomić polecenie.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Wybierz, co Launcher pokazuje podczas pisania i po ile wierszy z każdej sekcji. Przeciągnij wiersz, aby zmienić kolejność.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Liczba wierszy sekcji „{ $section }”
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } wysyła to, co piszesz, do Twojej domyślnej wyszukiwarki.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Rzeczy, które potrafi { -brand-short-name }, na przykład Nowy Workspace albo Kopiuj czysty adres.
# The switch under Search suggestions.
launcher-settings-private = Pokazuj podpowiedzi wyszukiwania także w oknach prywatnych
