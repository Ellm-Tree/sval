# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Ustawienia
# The name of the list of categories, said by a screen reader.
settings-page-nav = Ustawienia
# The search field's name and the words in it while it is empty.
settings-page-search = Szukaj w ustawieniach
# The name of the button that opens the user's Sval Card.
settings-page-card = Twoja wizytówka { -brand-short-name(case: "gen") }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Żadne ustawienie nie pasuje
settings-page-no-results-body = Sprawdź pisownię albo spróbuj innego słowa.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Zaawansowane

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Anuluj
# Adds the item typed into a row that adds to a list.
settings-ui-add = Dodaj
# Beside a line that says what just changed.
settings-ui-undo = Cofnij
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } z { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Wróć do: { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Ogólne
settings-pane-appearance = Wygląd
settings-pane-tabs = Karty
settings-pane-links = Odnośniki
settings-pane-search = Wyszukiwanie i Launcher
settings-pane-downloads = Pobieranie
settings-pane-privacy = Prywatność i ochrona
settings-pane-browsing-data = Historia i dane
settings-pane-passwords = Hasła
settings-pane-sites = Witryny
settings-pane-extensions = Rozszerzenia
settings-pane-agents = Agenci
settings-pane-devices = Synchronizacja i urządzenia
settings-pane-keyboard = Skróty klawiaturowe
settings-pane-about = O programie { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Historia

## Headings over a group of a category's sections

settings-heading-accessibility = Ułatwienia dostępu
settings-heading-blocking = Blokowanie i śledzenie
settings-heading-connections = Połączenia
settings-heading-warnings = Ostrzeżenia

## General: Default browser

settings-default-is = { -brand-short-name } jest Twoją domyślną przeglądarką.
settings-default-is-not = { -brand-short-name } nie jest Twoją domyślną przeglądarką.
settings-default-keywords = domyślna przeglądarka domyslna przegladarka sprawdzaj default browser
settings-default-check-label = Sprawdzaj przy uruchamianiu { -brand-short-name(case: "gen") }
settings-default-check-description = Jeśli domyślną przeglądarką stała się inna, { -brand-short-name } zapyta, czy przełączyć z powrotem.

## General: New tabs

settings-new-tabs-label = Nowe karty
settings-new-tabs-description = Workspace bez kart też zaczyna od nowej karty.
settings-new-tabs-keywords = strona startowa strona domowa nowa karta nowe okno pusta adres home page homepage new tab
settings-new-tabs-open-with = W nowych kartach otwieraj
# The page Sval shows in a new tab.
settings-new-tabs-home = Strona startowa { -brand-short-name(case: "gen") }
settings-new-tabs-blank = Pusta strona
settings-new-tabs-custom = Wybrana przez Ciebie strona
settings-new-tabs-address = Adres strony
settings-new-tabs-favorites = Pokazuj Piny na stronie startowej { -brand-short-name(case: "gen") }

## General: Confirmations

settings-confirmations-label = Potwierdzenia
settings-confirmations-keywords = zakończ zakoncz zamknij ostrzegaj potwierdzaj pytaj karty quit warn confirm
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Pytaj przed zakończeniem skrótem { $key }
settings-confirmations-many-tabs = Pytaj przed otwarciem wielu kart naraz

## General: Sval's language, Website language and Spelling

settings-language-label = Język { -brand-short-name(case: "gen") }
settings-language-description = Język menu, komunikatów i powiadomień { -brand-short-name(case: "gen") }.
settings-language-preferred = Język
settings-language-keywords = język jezyk lokalizacja tłumaczenie tlumaczenie language locale
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } pobiera język { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } nie mógł pobrać języka { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } nie mógł wczytać pozostałych języków.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Spróbuj ponownie
settings-website-language-label = Język witryn
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Witryny dostępne w kilku językach używają pierwszego języka z tej listy. Aby witryny mogły sięgać po pozostałe, włącz Podawaj witrynom wszystkie swoje języki w Prywatność i ochrona › Fingerprinting.
settings-website-language-keywords = język jezyk lokalizacja witryny strony language locale websites
settings-website-language-order = Języki, w kolejności
settings-website-language-add = Dodaj język
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Dodaj język
settings-website-language-add-placeholder = Szukaj języków
settings-website-language-add-none = Żaden język nie pasuje.
settings-spelling-label = Pisownia
settings-spelling-keywords = sprawdzanie pisowni słownik slownik słowniki ortografia spell check dictionary
settings-spelling-installed = Zainstalowane słowniki
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Dołączony do { -brand-short-name(case: "gen") }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Usuń { $name }
settings-spelling-more = Pobierz więcej słowników

## General: Media

settings-media-pip-label = Pokazuj na filmach przycisk trybu „Obraz w obrazie”
settings-media-pip-description = Tryb „Obraz w obrazie” odtwarza wideo w małym oknie, które zostaje nad innymi oknami.
settings-media-pip-switching = Przenoś odtwarzane wideo do trybu „Obraz w obrazie” przy zmianie karty
settings-media-drm-label = Odtwarzaj wideo chronione przed kopiowaniem (DRM)
settings-media-drm-description = Serwisy streamingowe, takie jak Netflix, potrzebują DRM do odtwarzania wideo. Po włączeniu DRM { -brand-short-name } pobiera oprogramowanie Widevine firmy Google.
settings-media-keys-label = Steruj odtwarzaniem klawiszami multimedialnymi
settings-media-keys-description = Klawisze odtwarzania, wstrzymania i pomijania na klawiaturze lub słuchawkach działają w { -brand-short-name(case: "loc") } nawet wtedy, gdy używasz innej aplikacji.

## Appearance: Theme

settings-theme-label = Motyw
settings-theme-description = Wybierz jasny lub ciemny wygląd { -brand-short-name(case: "gen") } i witryn, które mają ciemną wersję.
settings-theme-follow-system = Zgodnie z systemem
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Używaj kolorów motywu Omarchy
settings-theme-omarchy-description = Okna { -brand-short-name(case: "gen") } zaczynają od tła Twojego motywu Omarchy i przechodzą płynnie w kolor każdego Workspace’a.
settings-theme-transparency-label = Pokazuj przezroczystość Workspace’ów
settings-theme-transparency-description = Wyłącz to ustawienie, aby okna, menu i okna dialogowe { -brand-short-name(case: "gen") } były na tym urządzeniu nieprzezroczyste, dzięki czemu { -brand-short-name } mniej obciąża układ graficzny.
settings-theme-manage = Zarządzaj motywami

## Appearance: Accessibility

settings-text-size-label = Rozmiar tekstu
settings-text-size-description = Wybierz, jak duży jest tekst w oknach, menu i oknach dialogowych { -brand-short-name(case: "gen") }. Witryny zachowują swój rozmiar.
settings-text-size-keywords = większy wiekszy czcionka ułatwienia dostępu dostepnosc bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Powiększenie
settings-zoom-description = Witryny otwierają się w tym rozmiarze.
settings-zoom-default = Domyślne powiększenie
settings-fonts-label = Czcionki
settings-fonts-description = Witryny używają tej czcionki i rozmiaru, gdy nie wybierają własnych.
settings-fonts-font = Czcionka
settings-fonts-size = Rozmiar
settings-fonts-more = Więcej ustawień czcionek
settings-colors-label = Kolory i odnośniki
settings-colors-description = Dla stabilniejszego kontrastu { -brand-short-name } może pokazywać każdą witrynę w wybranych przez Ciebie kolorach.
settings-colors-replace = Zastępuj kolory witryn własnymi
settings-colors-replace-auto = Tylko gdy system prosi o większy kontrast
settings-colors-replace-never = Nigdy
settings-colors-replace-always = Zawsze
settings-colors-choose = Wybierz kolory…
settings-scrolling-label = Przewijanie
settings-scrolling-keywords = płynne plynne przewijanie automatyczne smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Używaj automatycznego przewijania
settings-scrolling-autoscroll-description = Kliknij stronę środkowym przyciskiem myszy, a potem przesuwaj wskaźnik, aby przewijać.
settings-keyboard-nav-label = Klawiatura na stronach
settings-keyboard-nav-keywords = klawisz tab fokus kursor strzałki strzalki wyszukiwanie podczas pisania caret find as you type
settings-keyboard-nav-caret-label = Poruszaj się po stronach kursorem tekstowym
settings-keyboard-nav-caret-description = Klawisze strzałek przesuwają kursor po tekście strony, tak jak w dokumencie.
settings-keyboard-nav-find-typing = Szukaj tekstu na stronie od razu po rozpoczęciu pisania

## Search and Launcher

settings-search-before-label = Zanim zaczniesz pisać
settings-search-before-description = Wybierz, co Launcher pokazuje obok ostatnich kart, zanim zaczniesz pisać.
settings-search-before-keywords = pasek adresu launcher pusty często odwiedzane czesto witryny ostatnie address bar frequent recent
settings-search-before-frequent = Często odwiedzane witryny
settings-search-before-recent = Ostatnie wyszukiwania
settings-search-engines-label = Wyszukiwarki
settings-search-engines-description = Aby szukać w innej wyszukiwarce, wpisz w Launcherze jej słowo kluczowe, a potem szukaną frazę.
settings-search-engines-keywords = domyślna wyszukiwarka domyslna skróty skroty słowa kluczowe default search engine shortcuts keywords
settings-search-engines-default = Domyślna wyszukiwarka

## Downloads

settings-downloads-folder-label = Zapisywanie pobranych plików
settings-downloads-folder-description = { -brand-short-name } zapisuje pobrane pliki w tym folderze.
settings-downloads-always-ask = Pytaj, gdzie zapisać każdy plik
settings-file-types-label = Pliki i aplikacje
settings-file-types-description = Wybierz, co { -brand-short-name } robi z każdym rodzajem plików oraz z odnośnikami otwierającymi inną aplikację, na przykład odnośnikami e-mail.
settings-file-types-other = Dla każdego innego rodzaju plików
settings-file-types-other-save = Zapisz plik
settings-file-types-other-ask = Pytaj, czy otworzyć, czy zapisać plik

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Zabezpieczone połączenia
settings-https-description = Zabezpieczone połączenie nie pozwala innym w Twojej sieci odczytać ani zmienić strony. Pytanie przed wczytaniem witryny bez takiego połączenia nazywa się trybem używania wyłącznie protokołu HTTPS.
settings-https-ask = Pytaj przed wczytaniem witryny bez zabezpieczonego połączenia
settings-https-ask-every-window = W każdym oknie
settings-https-ask-private = Tylko w oknach prywatnych
settings-https-ask-never = Nigdy
settings-https-ask-never-description = { -brand-short-name } nadal używa zabezpieczonego połączenia dla niektórych witryn.
settings-https-exceptions = Witryny, które mogą się wczytywać bez zabezpieczonego połączenia
settings-dangerous-label = Niebezpieczne witryny i pobierane pliki
settings-dangerous-description = { -brand-short-name } sprawdza witryny i pobierane pliki na listach znanych oszustw i szkodliwego oprogramowania.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Gdy którakolwiek z tych opcji jest wyłączona, masz słabszą ochronę przed oszustwami, szkodliwymi witrynami i niebezpiecznymi plikami.
settings-dangerous-sites = Blokuj niebezpieczne i oszukańcze witryny
settings-dangerous-downloads = Blokuj pobieranie niebezpiecznych plików
settings-dangerous-uncommon = Ostrzegaj przed niechcianym i rzadko pobieranym oprogramowaniem

## History and data: History

settings-history-label = Historia
settings-history-description = Wybierz, co { -brand-short-name } pamięta po zamknięciu.
settings-history-remember = Pamiętaj historię
settings-history-custom = Pamiętaj tylko to, co wybierzesz
settings-history-never = Nigdy nie pamiętaj historii
settings-history-never-description = { -brand-short-name } przestaje zapisywać odwiedzane strony, pobrane pliki oraz to, co wpisujesz w polach wyszukiwania i formularzach. Zapisana już historia zostaje, dopóki jej nie wyczyścisz.
settings-history-choices-label = Co pamięta { -brand-short-name }
settings-history-choices-description = Wybierz, czy { -brand-short-name } zapisuje historię przeglądania, pobierania, wyszukiwania i formularzy.

## Privacy and protection: Advanced

settings-certificates-label = Certyfikaty
settings-certificates-description = Certyfikat potwierdza, że zabezpieczone połączenie prowadzi do prawdziwej witryny.
settings-certificates-third-party-label = Ufaj certyfikatom głównym zainstalowanym na tym urządzeniu
settings-certificates-third-party-description = Oprogramowanie zabezpieczające i miejsca pracy instalują własne certyfikaty, aby sprawdzać zabezpieczone połączenia.
settings-proxy-label = Proxy
settings-proxy-description = Proxy pośredniczy między { -brand-short-name(case: "ins") } a Internetem, na przykład takie, które prowadzi Twoje miejsce pracy.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Instalowanie aktualizacji
settings-help-label = Pomoc
settings-help-docs = Dokumentacja { -brand-short-name(case: "gen") }
settings-help-privacy = Zasady ochrony prywatności
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval na Reddicie
settings-help-bluesky = { -brand-short-name } na Bluesky
settings-import-export-label = Import i eksport
settings-import-export-description = Przenieś karty, Ulubione i historię z innej przeglądarki albo zabierz je do innej przeglądarki.

## General: Battery and performance

settings-battery-label = Bateria i wydajność
settings-battery-keywords = oszczędzanie baterii oszczedzanie bateria zasilanie energia podłączone wydajność wydajnosc przyspieszanie sprzętowe battery saver power performance hardware acceleration
settings-battery-saver-label = Włączaj Oszczędzanie baterii
settings-battery-saver-description = Oszczędzanie baterii wydłuża czas pracy na baterii. Gdy Oszczędzanie baterii jest włączone, { -brand-short-name } rysuje mniej klatek na szybkim ekranie, spowalnia karty w tle i usypia Workspace 30 minut po tym, jak go opuścisz.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Gdy to urządzenie działa na baterii
settings-battery-saver-always = Zawsze
settings-battery-saver-never = Nigdy
settings-battery-acceleration-label = Korzystaj ze sprzętowego przyspieszania
settings-battery-acceleration-description = { -brand-short-name } rysuje strony i wideo za pomocą układu graficznego tego urządzenia. Jeśli strony wyglądają źle albo wideo się zacina, wyłącz sprzętowe przyspieszanie i uruchom { -brand-short-name(case: "acc") } ponownie.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Oszczędzanie baterii jest włączone
settings-battery-notice-body = { -brand-short-name } rysuje mniej klatek na szybkim ekranie, spowalnia karty w tle i usypia Workspace 30 minut po tym, jak go opuścisz.
settings-battery-notice-settings = Ustawienia Oszczędzania baterii
settings-battery-notice-off = Wyłącz na razie

## Appearance: Workspace panel

settings-panel-label = Panel Workspace’ów
settings-panel-description = W panelu Workspace’ów są Twoje karty i grupy.
settings-panel-keywords = panel strona bok lewo prawo krawędź krawedz piny wiersze linie side left right edge pins rows
settings-panel-side-label = Strona okna
settings-panel-side-left = Lewa
settings-panel-side-right = Prawa
settings-panel-side-failed = Nie udało się przenieść panelu Workspace’ów.
settings-panel-reveal-label = Pokazuj ukryty panel Workspace’ów przy krawędzi okna
settings-panel-reveal-description = Przytrzymaj wskaźnik przy krawędzi okna, aby przywołać panel Workspace’ów.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Przytrzymanie wskaźnika przy krawędzi to także sposób, aby dosięgnąć myszą paska narzędzi, gdy panel Workspace’ów jest ukryty.
settings-panel-pins-rows = Liczba pokazywanych wierszy Pinów

## Appearance: Workspace switcher

settings-switcher-label = Przełącznik Workspace’ów
settings-switcher-description = Przełącznik jest na górze panelu Workspace’ów i przenosi Cię z jednego Workspace’a do drugiego.
settings-switcher-keywords = przełącznik przelacznik pasek menu nazwy przewijanie workspace’y workspaces switcher strip
settings-switcher-show-as = Pokazuj Workspace’y jako
settings-switcher-menu = Menu
settings-switcher-menu-description = Przycisk z nazwą bieżącego Workspace’a, który otwiera listę Twoich Workspace’ów.
settings-switcher-strip = Pasek
settings-switcher-strip-description = Rząd wszystkich Twoich Workspace’ów.
settings-switcher-names-label = Nazwy Workspace’ów na pasku
settings-switcher-names-all = Każdy Workspace
settings-switcher-names-current = Tylko bieżący Workspace
settings-switcher-names-none = Brak
settings-switcher-names-none-description = Wskaż ikonę Workspace’a, aby zobaczyć jego nazwę.
settings-switcher-name-place-label = Położenie nazwy Workspace’a
settings-switcher-name-place-below = Pod ikoną
settings-switcher-name-place-beside = Obok ikony
settings-switcher-wheel-label = Przewijanie nad paskiem myszą lub gładzikiem
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Przesuwa pasek
settings-switcher-wheel-switch = Przełącza Workspace’y

## Appearance: Address bar and toolbar

settings-toolbar-label = Pasek adresu i pasek narzędzi
settings-toolbar-keywords = adres pasek narzędzi narzedzi zero-g pływający plywajacy pełny ekran pelny address toolbar floating full screen
settings-toolbar-place-label = Położenie paska adresu i paska narzędzi
settings-toolbar-place-above = Na górze okna
settings-toolbar-place-above-description = Pasek adresu i przyciski paska narzędzi są w jednym rzędzie na górze okna.
settings-toolbar-place-panel = W panelu Workspace’ów
settings-toolbar-place-panel-description = Pasek adresu i przyciski paska narzędzi są na górze panelu Workspace’ów, a strona zajmuje całą wysokość okna.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Panel Workspace’ów się ukrywa, a pasek adresu i ustawienia witryny unoszą się na szklanym pasku nad górą strony.
settings-toolbar-fullscreen-autohide = Ukrywaj pasek narzędzi w trybie pełnoekranowym

## Appearance: Addresses in the address bar

settings-address-display-label = Adresy na pasku adresu
settings-address-display-keywords = adres url domena ścieżka sciezka pełny pelny szukane słowa address domain path full search terms
settings-address-display-how-much = Jak dużą część adresu strony pokazywać
settings-address-display-domain = Nazwa witryny
settings-address-display-path = Witryna i ścieżka
settings-address-display-full = Pełny adres
settings-address-display-search-terms = Na stronie wyników wyszukiwania pokazuj szukane słowa zamiast adresu

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Przyciski paska adresu
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Wybierz przyciski, które są na pasku adresu na każdej witrynie. Przycisk możesz też przypiąć z menu Ustawienia witryny.
settings-address-pins-keywords = przypnij pasek narzędzi przyciski javascript snip usuń usun markup colorshift czysty adres pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Włącza lub wyłącza JavaScript dla bieżącej witryny, a potem odświeża kartę.
settings-address-pin-remove = Usuń z tej witryny
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Usuwa część witryny przy każdej wizycie, jako reguła w Moich filtrach.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Usuwa część otwartej strony do czasu jej odświeżenia.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Dodawaj do strony zadania, komentarze i wyróżnienia oraz je udostępniaj.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Zmienia wygląd bieżącej witryny dla Ciebie.
settings-address-pin-clean-address = Kopiuj czysty adres
settings-address-pin-clean-address-description = Kopiuje adres strony bez kodów śledzących, które witryny dodają do odnośników.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = W macOS włączone jest ustawienie Zmniejsz przezroczystość.
settings-transparency-system-windows = W systemie Windows wyłączone jest ustawienie Efekty przezroczystości.
settings-transparency-system-linux = W Twoim środowisku graficznym włączony jest wysoki kontrast.
settings-transparency-unsupported-windows = Przezroczystość wymaga systemu Windows 11 w wersji 22H2 lub nowszej.
settings-transparency-unsupported-linux = Przezroczystość nie działa w Twoim środowisku graficznym Linuksa.
# settings-theme-transparency-label is off.
settings-transparency-off = Przezroczystość jest wyłączona na tym urządzeniu.

## Tabs: Idle tabs

settings-archive-label = Nieaktywne karty
# "Archived Tabs" is a part of the History window.
settings-archive-description = Karty nieużywane na żadnym urządzeniu opuszczają swój Workspace. Znajdziesz je w Historii, w sekcji Zarchiwizowane karty.
settings-archive-keywords = archiwizuj archiwum nieaktywne karty automatyczne zamykanie nieużywane nieuzywane grupy splity nigdy archive idle tabs auto close unused
settings-archive-tabs = Archiwizuj nieaktywne karty w Workspace’ach
# A menu of the four times below follows this label.
settings-archive-tabs-after = Karta jest nieaktywna po
settings-archive-tabs-after-12h = 12 godzinach
settings-archive-tabs-after-24h = 24 godzinach
settings-archive-tabs-after-7d = 7 dniach
settings-archive-tabs-after-30d = 30 dniach
settings-archive-groups-label = Archiwizuj też karty w grupach i Splitach
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Karta z ustawieniem Nigdy nie archiwizuj zostaje w swoim Workspace’ie.
# A menu of numbers of days follows this label.
settings-archive-keep = Przechowuj zarchiwizowane karty przez
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } dzień
        [few] { $days } dni
       *[many] { $days } dni
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Archiwizuj nieaktywne Peeki
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek jest nieaktywny po
settings-archive-peeks-after-hour = 1 godzinie
settings-archive-peeks-after-six-hours = 6 godzinach
settings-archive-peeks-after-day = 1 dniu
settings-archive-peeks-after-week = 1 tygodniu

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feedy
settings-feeds-keywords = satellite feeds feed kanały kanaly rss atom przeczytane ukrywaj wpisy read hide posts
settings-feeds-hide-read = Ukrywaj przeczytane wpisy RSS

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Przechodzenie między kartami i Workspace’ami
settings-tab-switching-keywords = podgląd podglad karty najechanie ctrl tab ostatnie przesunięcie przesuniecie workspace’y tab preview hover recent swipe workspaces
settings-tab-switching-preview-label = Pokazuj podgląd po wskazaniu karty
settings-tab-switching-preview-description = Podgląd pojawia się też, gdy przechodzisz do karty klawiaturą.
settings-tab-switching-recent-label = { $keys } przechodzi do ostatnio używanych kart
settings-tab-switching-recent-description = Trzymaj pierwszy klawisz i naciskaj Tab, aby cofać się dalej. Gdy to ustawienie jest wyłączone, { $keys } przechodzi do następnej karty w Workspace’ie.
settings-tab-switching-swipe-label = Przesuwaj w bok nad panelem Workspace’ów, aby przełączać Workspace’y
settings-tab-switching-swipe-description = Przesuń dwoma palcami w lewo lub w prawo albo przewiń myszą w bok, a każde przesunięcie przeniesie okno o jeden Workspace. Aby użyć głównego kółka myszy, przewijaj z wciśniętym klawiszem Shift.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Polecenie
settings-keyboard-column-shortcut = Skrót
settings-keyboard-column-actions = Działania
# The buttons beside a shortcut.
settings-keyboard-change = Zmień
settings-keyboard-cancel = Anuluj
settings-keyboard-clear = Wyczyść
settings-keyboard-reset = Przywróć
# In a shortcut's place for a command that has none.
settings-keyboard-none = Brak
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Wyłączone
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Nowy skrót dla polecenia „{ $command }”
settings-keyboard-new-shortcut-placeholder = Naciśnij nowy klawisz
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nowe kliknięcie dla polecenia „{ $command }”
settings-keyboard-new-click-placeholder = Przytrzymaj klawisze i kliknij tutaj
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = To nie jest klawisz skrótu

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Kliknięcie środkowym przyciskiem otwiera nową kartę
settings-keyboard-click-menu = { $click } otwiera menu kontekstowe
settings-keyboard-click-tab = { $click } otwiera nową kartę
settings-keyboard-click-peek = { $click } otwiera Peek
settings-keyboard-click-other = { $click } nie może otwierać Quick Peeka

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Przenieść skrót { $shortcut } do polecenia „{ $command }”?
settings-keyboard-conflict-body = { $shortcut } to skrót polecenia „{ $other }”, które zostanie bez skrótu.
settings-keyboard-conflict-ok = Przenieś skrót

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Przywrócić wszystkie skróty?
settings-keyboard-reset-all-body = Każdy zmieniony przez Ciebie skrót wróci do wartości domyślnej { -brand-short-name(case: "gen") }.
settings-keyboard-reset-all-ok = Przywróć wszystkie
# The button that asks the question.
settings-keyboard-reset-all = Przywróć wszystkie skróty
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Te skróty dodają Twoje rozszerzenia.

## Links: Links from other apps

settings-links-apps-label = Odnośniki z innych aplikacji
settings-links-apps-keywords = peek odnośniki zewnętrzne odnosniki linki ostrzegaj odśwież izolowany archiwizuj nieaktywne external links warn reload isolated archive idle
settings-links-peek-label = Otwieraj odnośniki z innych aplikacji w Peeku
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek otwiera się w małym oknie nad aplikacją i nie należy do żadnego Workspace’a. Aby zatrzymać stronę, otwórz ją w Workspace’ie.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Odnośniki z innych aplikacji otwierają się jako nowa karta w oknie na pierwszym planie.
settings-links-peek-warn-label = Ostrzegaj, zanim strona Peeka wczyta się ponownie
settings-links-peek-warn-description = Strona Peeka musi wczytać się ponownie, aby otworzyć się w Workspace’ie z innymi logowaniami, na przykład w izolowanym Workspace’ie. Strona traci wpisany tekst i może być potrzebne ponowne logowanie.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Odnośniki na stronach
settings-links-pages-keywords = quick peek piny nowa karta w tle fokus pins new tab background focus
settings-links-quick-peek-label = Otwieraj odnośnik w Quick Peeku przez { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Odnośnik otwiera się nad bieżącą kartą, z logowaniami tej karty. Aby zmienić kliknięcie, przejdź do Ustawienia › Skróty klawiaturowe.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Gdy ten przełącznik jest wyłączony, { $click } działa tak jak bez { -brand-short-name(case: "gen") }.
settings-links-pins-quick-peek = Otwieraj odnośniki Pina w Quick Peeku, gdy odnośnik prowadzi do innej witryny albo otwiera nową kartę
settings-links-switch-to-new-tabs = Gdy odnośnik otwiera się w nowej karcie, przechodź do tej karty

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Reguła wysyła odnośniki witryny z innych aplikacji do wybranego przez Ciebie Workspace’a. Pasujący odnośnik otwiera się w Peeku z logowaniami tego Workspace’a, a przycisk Peeka przenosi stronę do Workspace’a. Gdy Peeki są wyłączone albo reguła ma włączone Pomiń Peek, odnośnik otwiera się jako nowa karta w Workspace’ie. { -brand-short-name } używa pierwszej pasującej reguły.
settings-links-rules-keywords = reguły reguly kierowanie dokowanie dokuj workspace rules routing dock
settings-links-rules-empty-title = Nie ma jeszcze reguł
settings-links-rules-empty-body = Dodaj regułę, aby dokować odnośniki witryny z innych aplikacji w Workspace’ie.
# The name of the list of rules.
settings-links-rules-list = Reguły, w kolejności
settings-links-rules-add = Dodaj regułę

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Witryna
settings-links-rule-kind-contains = Adres zawiera
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Przenieś regułę { $number }, { $value }
settings-links-rule-edit = Edytuj regułę { $number }
settings-links-rule-edit-tooltip = Edytuj regułę
settings-links-rule-delete = Usuń regułę { $number }
settings-links-rule-delete-tooltip = Usuń regułę
settings-links-rule-deleted = Usunięto regułę { $number }, { $rule }.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Ta reguła nigdy nie zadziała.
settings-links-rule-never-applies-why = Reguła { $number }, { $rule }, zawsze pasuje pierwsza.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Otwiera się jako karta
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Izolowany: witryny tutaj nie widzą logowań z innych Workspace’ów
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Brak Workspace’a
settings-links-rule-no-workspace-peek = Workspace tej reguły usunięto. Wybierz inny Workspace, bo inaczej odnośniki będą się otwierać w Peeku.
settings-links-rule-no-workspace-tab = Workspace tej reguły usunięto. Wybierz inny Workspace, bo inaczej odnośniki będą się otwierać jako nowa karta w oknie na pierwszym planie.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Witryna lub część adresu
settings-links-form-add-name = Dodaj regułę
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Dopasuj według
settings-links-form-open-in = Otwórz w
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Wybierz Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (izolowany)
settings-links-rule-skip-peek = Pomiń Peek
settings-links-form-save = Zachowaj
settings-links-form-hint-site = Wpisz witrynę, na przykład notion.so, albo wklej adres.
settings-links-form-hint-contains = Wpisz część adresu, na przykład github.com/acme.
settings-links-form-invalid-site = Wpisz witrynę, na przykład notion.so, albo wklej adres.
settings-links-form-invalid-contains = Użyj co najmniej 3 znaków, bez spacji.
settings-links-form-duplicate = Reguła { $number } dotyczy już { $rule }.
settings-links-form-needs-workspace = Wybierz Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Gdy inna aplikacja otworzy odnośnik do { $value } lub subdomeny { $value }, { -brand-short-name } otworzy stronę w Peeku z logowaniami Workspace’a „{ $workspace }”.
settings-links-form-preview-site-tab = Gdy inna aplikacja otworzy odnośnik do { $value } lub subdomeny { $value }, { -brand-short-name } otworzy stronę jako nową kartę w Workspace’ie „{ $workspace }”.
settings-links-form-preview-site-skip = Gdy inna aplikacja otworzy odnośnik do { $value } lub subdomeny { $value }, { -brand-short-name } otworzy stronę jako nową kartę w Workspace’ie „{ $workspace }”, z pominięciem zwykłego okna Peek.
settings-links-form-preview-contains-peek = Gdy inna aplikacja otworzy odnośnik z „{ $value }” w adresie, { -brand-short-name } otworzy stronę w Peeku z logowaniami Workspace’a „{ $workspace }”.
settings-links-form-preview-contains-tab = Gdy inna aplikacja otworzy odnośnik z „{ $value }” w adresie, { -brand-short-name } otworzy stronę jako nową kartę w Workspace’ie „{ $workspace }”.
settings-links-form-preview-contains-skip = Gdy inna aplikacja otworzy odnośnik z „{ $value }” w adresie, { -brand-short-name } otworzy stronę jako nową kartę w Workspace’ie „{ $workspace }”, z pominięciem zwykłego okna Peek.
settings-links-form-isolated = Workspace „{ $workspace }” jest izolowany.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Reguła { $number }, { $rule }, zawsze pasuje pierwsza, więc ta reguła nigdy by nie zadziałała. Możesz mimo to zachować tę regułę, a potem przeciągnąć ją nad regułę { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Reguła { $numbers } nigdy by potem nie zadziałała.
        [few] Reguły { $numbers } nigdy by potem nie zadziałały.
       *[many] Reguły { $numbers } nigdy by potem nie zadziałały.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } i { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Dodano regułę { $number }.
settings-links-form-saved = Zachowano regułę { $number }.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Zachowano.
settings-kagi-link-not-set = Nie ustawiono.
settings-kagi-link-refused = To nie jest Session Link Kagi. Skopiuj odnośnik z Kagi jeszcze raz.
settings-kagi-signed-in = Zalogowano do Kagi.
settings-kagi-sign-in-opened = Zaloguj się do Kagi w oknie, które się otworzyło.
settings-kagi-sign-in = Zaloguj się do Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Sprawdź ponownie
settings-kagi-link-lead = Jeśli Twój plan Kagi nie ma Privacy Pass, wklej swój Session Link, aby szukać w oknach prywatnych.
settings-kagi-link-label = Session Link Kagi
settings-kagi-link-save = Zachowaj
settings-kagi-link-clear = Wyczyść

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Okna prywatne: zalogowano przez Privacy Pass. Zostało { $count } wyszukiwanie.
        [few] Okna prywatne: zalogowano przez Privacy Pass. Zostały { $count } wyszukiwania.
       *[many] Okna prywatne: zalogowano przez Privacy Pass. Zostało { $count } wyszukiwań.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Okna prywatne: wyszukiwania Privacy Pass na ten miesiąc zostały wykorzystane. Odnowią się { $date }.
settings-kagi-private-unsupported-link = Twój plan Kagi nie obejmuje Privacy Pass, więc okna prywatne używają Twojego Session Linku.
settings-kagi-private-unsupported = Twój plan Kagi nie obejmuje Privacy Pass, więc okna prywatne działają bez logowania.
settings-kagi-private-link = Okna prywatne używają Twojego Session Linku.
settings-kagi-private-waiting = Okna prywatne zalogują się, gdy Kagi prześle wyszukiwania Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Okna prywatne logują się do Kagi przez Privacy Pass, a Kagi daje co miesiąc określoną liczbę wyszukiwań. Odnowią się { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Wyszukiwania Kagi wykorzystane
settings-kagi-tokens-heading = Prywatne wyszukiwania Kagi na ten miesiąc zostały wykorzystane
settings-kagi-tokens-allowance = Okna prywatne logują się do Kagi przez Privacy Pass, a Kagi daje co miesiąc określoną liczbę wyszukiwań.
settings-kagi-tokens-normal = Zwykłe okna nadal szukają w Kagi jak zawsze.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Blokowanie reklam i elementów śledzących
settings-blocking-description = { -brand-short-name } blokuje reklamy i elementy śledzące, które podążają za Tobą od witryny do witryny. Zmiany obowiązują od następnego wczytania strony.
settings-blocking-keywords = reklamy adblock elementy śledzące sledzace trackery listy filtrów filtrow ublock dozwolone domeny ads trackers filter lists allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Bez blokowania
settings-blocking-level-off-description = Blokowanie reklam i elementów śledzących w { -brand-short-name(case: "loc") } jest wyłączone.
settings-blocking-level-balanced = Zrównoważone blokowanie
settings-blocking-level-balanced-description = Blokuje reklamy i elementy śledzące, a rzadko psuje działanie witryny.
settings-blocking-level-strict = Ścisłe blokowanie
settings-blocking-level-strict-description = Blokuje więcej, na przykład przyciski mediów społecznościowych i witryny z oszustwami. Niektóre witryny mogą działać niepoprawnie.
settings-blocking-level-custom = Własne
settings-blocking-level-custom-description = Wybierasz, które listy reklam i elementów śledzących blokuje { -brand-short-name }, i możesz dodać własne.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Poziom blokowania
settings-blocking-level-option-off = Wyłączone
settings-blocking-level-option-balanced = Zrównoważone
settings-blocking-level-option-strict = Ścisłe
settings-blocking-level-option-custom = Własne

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Teraz Własne, na początek z listami poziomu { $level }.
settings-blocking-now-custom-added = Teraz Własne, na początek z listami poziomu { $level }. Dodano { $host }.
settings-blocking-list-added = Dodano { $host }.
settings-blocking-change-failed = Nie udało się zmienić blokowania.
settings-blocking-switched = Przełączono na: { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Przełączyć na: { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Listy poziomu { $level } zastąpią Twój własny zestaw.
        [one] Listy poziomu { $level } zastąpią Twój własny zestaw. Dodana przez Ciebie lista zostanie usunięta.
        [few] Listy poziomu { $level } zastąpią Twój własny zestaw. { $added } dodane przez Ciebie listy zostaną usunięte.
       *[many] Listy poziomu { $level } zastąpią Twój własny zestaw. { $added } dodanych przez Ciebie list zostanie usuniętych.
    }
settings-blocking-leave-custom-ok = Użyj: { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Listy filtrów
settings-blocking-lists-add = Dodaj listę
settings-blocking-lists-empty-title = Nie ma jeszcze list
settings-blocking-lists-empty-body = Nic nie jest blokowane, dopóki nie dodasz listy, podając jej adres.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Dodana przez Ciebie
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Nie udało się dziś wczytać tej listy. { -brand-short-name } używa kopii sprzed { $days } dnia.
        [few] Nie udało się dziś wczytać tej listy. { -brand-short-name } używa kopii sprzed { $days } dni.
       *[many] Nie udało się dziś wczytać tej listy. { -brand-short-name } używa kopii sprzed { $days } dni.
    }
settings-blocking-list-never-loaded = Nie udało się wczytać tej listy. Nic z tej listy nie jest jeszcze blokowane.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Tę listę dodano na innym urządzeniu. { -brand-short-name } pobierze ją tutaj, gdy na to zezwolisz.
settings-blocking-list-allow = Zezwól na tym urządzeniu
settings-blocking-list-trusted-elsewhere = Tę listę oznaczono jako zaufaną na innym urządzeniu. Zaufaj jej też tutaj, aby mogła uruchamiać zaufane skryptlety na tym urządzeniu.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Ufaj tej liście
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Ufaj tej liście: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Usuń { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = Usunięto { $name }.

## Adding a list by its address

settings-blocking-add-list-label = Adres listy
settings-blocking-add-list-name = Dodaj listę filtrów
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Co blokuje lista
settings-blocking-add-list-empty = Wklej adres listy filtrów.
settings-blocking-add-list-not-https = Wpisz adres listy zaczynający się od https://.
settings-blocking-add-list-known = { -brand-short-name } już zna tę listę. Włącz ją poniżej.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } pobiera listę spod tego adresu, nazywa ją według jej tytułu i aktualizuje. Lista trafi do kategorii { $category }.
settings-blocking-add-list-failed = Pod tym adresem nie ma listy, którą { -brand-short-name } może dodać.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Zaufać: { $name }?
settings-blocking-trust-warning = Wydawca listy mógłby wtedy ustawiać ciasteczka, klikać przyciski i zmieniać odpowiedzi na dowolnej witrynie.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Moje filtry mogłyby wtedy ustawiać ciasteczka, klikać przyciski i zmieniać odpowiedzi na dowolnej witrynie.
settings-blocking-trust-ok-filters = Zaufaj filtrom
settings-blocking-trust-ok-list = Zaufaj liście
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Moje filtry zmieniły się na innym urządzeniu, gdy to pytanie było otwarte. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Zezwolić i zaufać: { $name }?
settings-blocking-allow-body = Ta lista jest zaufana na innym urządzeniu. { settings-blocking-trust-warning } Jeśli zezwolisz na listę bez zaufania, lista straci zaufanie na każdym urządzeniu.
settings-blocking-allow-ok = Zezwól i zaufaj
settings-blocking-allow-untrusted = Zezwól bez zaufania

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Dozwolone domeny
settings-blocking-allowed-add = Dodaj domenę
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } przepuszcza wszystko z domen na tej liście, niezależnie od tego, na jakiej jesteś witrynie. Aby wyłączyć blokowanie dla jednej witryny, przejdź do Ustawienia › Witryny i otwórz tę witrynę.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Blokowanie jest wyłączone, więc dozwolone domeny nie mają teraz znaczenia. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Nie ma jeszcze dozwolonych domen
settings-blocking-allowed-empty-body = Dodaj domenę, gdy blokowanie psuje coś, czego potrzebuje witryna.
settings-blocking-allowed-remove = Usuń { $domain }
settings-blocking-allowed-removed = Usunięto { $domain }. Listy mogą znowu blokować { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Właśnie dodano
settings-blocking-allowed-add-label = Domena
settings-blocking-allowed-add-name = Dodaj dozwoloną domenę
settings-blocking-allowed-add-preview = { -brand-short-name } nigdy nie blokuje żądań do tej domeny ani do żadnego adresu w tej domenie.
settings-blocking-allowed-add-empty = Wpisz domenę albo wklej adres.
settings-blocking-allowed-add-invalid = Wpisz domenę, na przykład cdn.example.com.
settings-blocking-allowed-already = Domena { $domain } jest już dozwolona.
settings-blocking-allowed-added = Zezwolono na { $domain }.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Moje filtry
settings-blocking-my-filters-trusted = Pozwól Moim filtrom używać zaufanych skryptletów
settings-blocking-my-filters-note = Tutaj możesz pisać własne reguły, po jednej w wierszu, w składni uBlock Origin. { -brand-short-name } używa Twoich reguł razem z listami.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Blokowanie jest wyłączone, więc Moje filtry nie mają teraz znaczenia. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Twoje reguły zmieniły się na innym urządzeniu, więc zaufaj Moim filtrom tutaj ponownie, aby Twoje reguły mogły uruchamiać zaufane skryptlety.
settings-blocking-my-filters-note-off-changed = Blokowanie jest wyłączone, więc Moje filtry nie mają teraz znaczenia. { settings-blocking-my-filters-note } Twoje reguły zmieniły się na innym urządzeniu, więc zaufaj Moim filtrom tutaj ponownie, aby Twoje reguły mogły uruchamiać zaufane skryptlety.
settings-blocking-my-filters-too-long = Te filtry są za długie, aby je zachować.
settings-blocking-my-filters-not-text = Filtry mogą zawierać tylko zwykły tekst.
settings-blocking-my-filters-saved = Zachowano.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Moje filtry
    .placeholder = Jedna reguła w wierszu, na przykład ||ads.example.com^ albo example.com##.banner
settings-blocking-my-filters-save = Zachowaj

## The section's Advanced switches

settings-blocking-page-rules = Ukrywaj elementy stron i stosuj poprawki witryn z list
settings-blocking-trusted-scriptlets = Używaj zaufanych skryptletów z list uBlock Origin i z list, którym ufasz

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Reklamy
settings-blocking-category-trackers = Elementy śledzące
settings-blocking-category-annoyances = Uciążliwości
settings-blocking-category-malware = Oszustwa i złośliwe oprogramowanie
settings-blocking-category-fixes = Poprawki witryn
settings-blocking-category-other = Inne

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingerprinting
settings-fingerprinting-description = Fingerprinting to sposób, w jaki witryna rozpoznaje Twoje urządzenie bez ciasteczek, po szczegółach takich jak rozmiar ekranu, czcionki i grafika. Ochrona { -brand-short-name(case: "gen") } sprawia, że Twoje urządzenie wygląda jak urządzenia innych osób, i rzadko psuje działanie witryny.
settings-fingerprinting-keywords = fingerprinting odcisk palca zbieranie informacji o konfiguracji rfp canvas webgl ścisła scisla strict
settings-fingerprinting-windows-label = Ochrona przed fingerprintingiem
settings-fingerprinting-windows-all = W każdym oknie
settings-fingerprinting-windows-private = Tylko w oknach prywatnych
settings-fingerprinting-windows-off = Wyłączona
settings-fingerprinting-strict-label = Ścisła ochrona przed fingerprintingiem
settings-fingerprinting-restore = Przywróć ustawienia domyślne { -brand-short-name(case: "gen") }
settings-fingerprinting-restored = Przywrócono ustawienia domyślne { -brand-short-name(case: "gen") }.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Niektóre ustawienia różnią się od domyślnych { -brand-short-name(case: "gen") }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Ten przełącznik różni się od ustawienia domyślnego { -brand-short-name(case: "gen") }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Włącza wszystkie ścisłe ustawienia (łącznie { $total }), które chronią Cię lepiej i mogą zepsuć działanie większej liczby witryn.
settings-fingerprinting-strict-all = Wszystkie ścisłe ustawienia (łącznie { $total }) są włączone i niektóre witryny mogą działać niepoprawnie.
settings-fingerprinting-strict-some = Włączone ścisłe ustawienia: { $on } z { $total }. Włącz przełącznik, aby używać każdego ścisłego ustawienia.
settings-fingerprinting-strict-some-off-one = Włączone ścisłe ustawienia: { $on } z { $total }. Wyłączone: { $name }. Włącz przełącznik, aby używać każdego ścisłego ustawienia.
settings-fingerprinting-strict-some-off-two = Włączone ścisłe ustawienia: { $on } z { $total }. Wyłączone: { $first } oraz { $second }. Włącz przełącznik, aby używać każdego ścisłego ustawienia.
settings-fingerprinting-strict-some-on-one = Włączone ścisłe ustawienia: { $on } z { $total }. Włączone jest tylko: { $name }. Włącz przełącznik, aby używać każdego ścisłego ustawienia.
settings-fingerprinting-strict-some-on-two = Włączone ścisłe ustawienia: { $on } z { $total }. Włączone są tylko: { $first } oraz { $second }. Włącz przełącznik, aby używać każdego ścisłego ustawienia.

## Privacy and protection: Tracking

settings-tracking-label = Śledzenie
settings-tracking-keywords = gpc global privacy control do not track dnt śledzenie sledzenie parametry przekierowanie referrer tracking query parameters redirect

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Usuwaj parametry śledzące z otwieranych adresów
settings-tracking-bounce = Blokuj śledzenie przez przekierowania
settings-tracking-referrer-trim = Nigdy nie wysyłaj pełnego adresu strony do następnej odwiedzanej witryny

## Privacy and protection: Data breach warnings

settings-breaches-label = Ostrzeżenia o wyciekach danych
settings-breaches-keywords = wyciek wycieki danych naruszenie pwned breach leak
settings-breaches-warn-label = Ostrzegaj przed witrynami, z których w ostatnim roku wyciekły dane
settings-breaches-warn-description = { -brand-short-name } sprawdza witryny na liście wycieków Have I Been Pwned, którą pobiera od Mozilli tylko wtedy, gdy to ostrzeżenie jest włączone.

## History and data: Private windows

settings-private-label = Okna prywatne
settings-private-keywords = prywatne powiadomienia pobrane pobieranie zawsze tryb prywatny private notifications downloads always private browsing mode
settings-private-always-label = Otwieraj każde nowe okno jako okno prywatne
settings-private-always-description = Okna prywatne mają Twoje Ulubione, ale nie mają Twoich Workspace’ów ani Pinów. Otwarte już okna się nie zmieniają.
settings-private-notifications-label = Pozwalaj witrynom wysyłać powiadomienia z okien prywatnych
settings-private-notifications-description = System pokazuje każde powiadomienie poza oknem prywatnym i przechowuje je po zamknięciu okna.
settings-private-delete-downloads = Usuwaj pliki pobrane w oknie prywatnym po zamknięciu okna

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklety
settings-bookmarklets-keywords = bookmarklet bookmarklety skryptozakładka javascript ulubione favorites
settings-bookmarklets-run = Uruchamiaj bookmarklety z Ulubionych

## Privacy and protection: Secure DNS

settings-dns-label = Bezpieczny DNS
settings-dns-description = Wybierz, jak { -brand-short-name } wyszukuje adres każdej odwiedzanej witryny.
settings-dns-keywords = dns doh trr dns poprzez https dns over https serwer resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Serwer DNS
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Nazwy wewnętrzne
settings-dns-exceptions-description = Te domeny zawsze używają DNS Twojej sieci, tak jak nazwy w sieci domowej lub firmowej.

# The three ways to look sites up, each with the line under it.
settings-dns-network = DNS Twojej sieci
settings-dns-network-description = Działa z nazwami wewnętrznymi, sieciami VPN i filtrami w routerze. Twoja sieć widzi, jakich witryn szukasz.
settings-dns-fallback = Szyfrowany, z rozwiązaniem zapasowym
settings-dns-fallback-description = Wyszukuje witryny przez poniższy serwer DNS, a gdy to się nie uda, przez DNS Twojej sieci.
settings-dns-strict = Tylko szyfrowany
settings-dns-strict-description = Wyszukuje witryny tylko przez poniższy serwer DNS. Jeśli serwer jest niedostępny, witryny się nie wczytują.

## History and data: Cookies and site data

settings-cookies-label = Ciasteczka i dane witryn
settings-cookies-keywords = ciasteczka cookies dane witryn przechowywanie zewnętrzne zewnetrzne site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Ciasteczka
settings-cookies-allow-all = Zezwalaj na każde ciasteczko
settings-cookies-partition = Trzymaj ciasteczka każdej witryny tylko dla niej
settings-cookies-block-trackers = Blokuj ciasteczka elementów śledzących
settings-cookies-block-unvisited = Blokuj ciasteczka z nieodwiedzonych witryn
settings-cookies-block-other-sites = Blokuj ciasteczka z innych witryn
settings-cookies-block-all = Blokuj każde ciasteczko

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Żadnego z tych
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Dodaj rozszerzenie
settings-passwords-save = Zachowaj
settings-passwords-adding = Dodawanie rozszerzenia menedżera haseł…
settings-passwords-install-failed = Nie udało się zainstalować rozszerzenia. { -brand-short-name } spróbuje ponownie przy następnym uruchomieniu.
settings-passwords-saved = Zachowano.
settings-passwords-failed = Nie udało się zmienić menedżera haseł.
settings-passwords-heading = Menedżer haseł
settings-passwords-lead = { -brand-short-name } nie przechowuje haseł. Wybierz swojego menedżera haseł, a { -brand-short-name } doda jego rozszerzenie.

## Passwords: Security keys

settings-security-keys-heading = Klucze zabezpieczające
settings-security-keys-lead = Ustaw kod PIN sprzętowego klucza zabezpieczającego, zobacz i usuń przechowywane na nim klucze dostępu oraz dodaj odciski palców.
settings-security-keys-open = Zarządzaj kluczami zabezpieczającymi

## About: Release candidates

settings-release-candidates-label = Wersje kandydujące
settings-release-candidates-keywords = wersja kandydująca kandydujaca beta aktualizacje release candidate updates
settings-release-candidates-receive-label = Otrzymuj aktualizacje wersji kandydujących
settings-release-candidates-receive-description = Wypróbuj każde wydanie przed jego publikacją. Zwykłe wydania i tak będą docierać.

## About: Advanced

settings-log-level-label = Poziom dziennika diagnostycznego
settings-log-level-keywords = dziennik log konsola debugowanie diagnostyka console debug diagnostics
settings-log-level-choose = Wybierz, ile { -brand-short-name } zapisuje w konsoli przeglądarki
settings-log-level-off = Wyłączone
settings-log-level-error = Błędy
settings-log-level-warn = Ostrzeżenia
settings-log-level-info = Informacje
settings-log-level-debug = Debugowanie
settings-log-level-all = Wszystko
settings-about-config-label = Zaawansowane preferencje
settings-about-config-description = Błędna wartość w about:config może zepsuć działanie { -brand-short-name(case: "gen") }.
settings-about-config-keywords = about:config preferencje preferences
settings-about-config-open = Otwórz about:config
settings-troubleshooting-label = Informacje do rozwiązywania problemów
settings-troubleshooting-description = Zobacz szczegóły o { -brand-short-name(case: "loc") } i tym urządzeniu, które możesz dołączyć do zgłoszenia problemu.
settings-troubleshooting-keywords = about:support rozwiązywanie problemów rozwiazywanie pomoc diagnostyka troubleshooting support diagnostics
settings-troubleshooting-open = Otwórz about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Strona
settings-console-page-tooltip = Komunikaty z własnych skryptów strony
settings-console-extensions = Rozszerzenia
settings-console-extensions-tooltip = Komunikaty z rozszerzeń
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Komunikaty z samego { -brand-short-name(case: "gen") }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Pokaż komunikaty z jednego rozszerzenia
settings-console-all-extensions = Wszystkie rozszerzenia
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Rozszerzenie { $id }
