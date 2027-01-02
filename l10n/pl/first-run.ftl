# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Witamy w { -brand-short-name(case: "loc") }
first-run-back = Wstecz
first-run-later = Pomiń konfigurację
first-run-quit = Zakończ { -brand-short-name(case: "acc") }
first-run-continue = Kontynuuj
first-run-start-browsing = Zacznij przeglądać
first-run-try-again = Spróbuj ponownie
first-run-cancel = Anuluj
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Postęp konfiguracji
# "Continue" is the label of first-run-continue.
first-run-step-failed = Coś się nie powiodło. Kliknij Kontynuuj, aby spróbować ponownie.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Język
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Postęp pobierania
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } nie mógł pobrać języka { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Witamy w { -brand-short-name(case: "loc") }
first-run-intro-welcome-body = Oto krótki przegląd tego, jak działa { -brand-short-name }.
first-run-intro-workspaces-heading = Twoje karty mieszkają w Workspace’ach
first-run-intro-workspaces-body = Workspace mieści karty i grupy do tego, czym akurat się zajmujesz. Między Workspace’ami przechodzisz przełącznikiem nad kartami. Dzięki Splitom zobaczysz karty obok siebie.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Naciśnij { $keys }, aby otworzyć Launcher
first-run-intro-launcher-body = Pisz, aby szukać w Internecie, przejść do dowolnej otwartej karty w dowolnym Workspace’ie albo uruchomić polecenie. Skróty z @ przeszukują konkretne witryny.
first-run-intro-data-heading = Twoje dane zostają Twoje
first-run-intro-data-body = { -brand-short-name } blokuje sposoby, jakimi firmy Cię śledzą. Twoje karty synchronizują się przez miejsce, nad którym masz kontrolę, a { -brand-short-name } nie zbiera danych osobowych. Asystent AI na tym urządzeniu może używać { -brand-short-name(case: "gen") } tylko wtedy, gdy tego chcesz, a jeśli nie, AI może być całkiem wyłączona.
first-run-intro-next = Dalej
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Zaczynamy
first-run-intro-skip = Pomiń

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nowa karta
first-run-scene-work-name = Praca
first-run-scene-work-tab-roadmap = Plan na III kwartał
first-run-scene-work-tab-inbox = Skrzynka odbiorcza
# Two tabs shown side by side.
first-run-scene-work-split-review = Przegląd projektu
first-run-scene-work-split-spec = Szkic specyfikacji
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Premiera
first-run-scene-work-group-tab-press = Materiały prasowe
first-run-scene-work-group-tab-status = Strona statusu
first-run-scene-home-name = Dom
first-run-scene-home-tab-groceries = Zakupy spożywcze
first-run-scene-home-tab-bill = Rachunek za prąd
first-run-scene-home-tab-recipes = Szybkie obiady
first-run-scene-home-group-name = Ogród
first-run-scene-home-group-tab-seeds = Zamówienie nasion
first-run-scene-home-group-tab-tomato = Uprawa pomidorów
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Wyjazd do Lizbony
first-run-scene-trip-tab-flights = Loty
first-run-scene-trip-tab-apartment = Mieszkanie w Alfamie
first-run-scene-trip-tab-tram = Rozkład tramwaju 28
first-run-scene-trip-group-name = Jedzenie
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lizbona
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lizb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lizbona: mieszkanie w Alfamie
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tramwaj 28 · Lizbona i jej tramwaje
first-run-scene-launcher-suggestion-weather = lizbona pogoda w maju
first-run-scene-launcher-suggestion-train = lizbona porto pociąg
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Czy to Twój pierwszy raz z { -brand-short-name(case: "ins") }?
first-run-question-new = { -brand-short-name } to dla mnie nowość
first-run-question-new-detail = Skonfiguruj { -brand-short-name(case: "acc") } na tym urządzeniu.
first-run-question-join = Używam { -brand-short-name(case: "gen") } na innym urządzeniu
first-run-question-join-detail = Przenieś swoje Workspace’y na to urządzenie.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Wybierz folder, z którym synchronizuje się Twoje inne urządzenie
first-run-join-folder-body = { -brand-short-name } poszuka Twoich Workspace’ów w tym folderze.
first-run-choose-folder = Wybierz folder…
first-run-connect-smb = Połącz z serwerem SMB…
first-run-connect-webdav = Połącz z serwerem WebDAV…
first-run-connect-cloud = Połącz z { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Dysk Google
first-run-setting-up = Konfigurowanie synchronizacji przez { $where }…
first-run-connecting = Łączenie z { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Połączono z { $where }
first-run-folder-chosen = Wybrano folder
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Zmień
first-run-choose-another = Wybierz inny folder
first-run-send-report = Wyślij zgłoszenie…
first-run-start-new-instead = Zacznij od nowa
first-run-start-syncing-here = Zacznij synchronizować tutaj
first-run-folder-empty = Żadne inne urządzenie nie synchronizuje się z tym folderem.
first-run-folder-empty-icloud = Żadne inne urządzenie nie synchronizuje się z tym folderem. Jeśli iCloud Drive dopiero co skonfigurowano na tym urządzeniu, Twoje pliki mogą się jeszcze pobierać.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Połącz z serwerem WebDAV
first-run-nextcloud-heading = Połącz z Nextcloud
first-run-smb-heading = Połącz z serwerem SMB
first-run-smb-host = Adres serwera
# The name of a shared folder on the server.
first-run-smb-share = Udział
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Wspólne
first-run-smb-user = Nazwa użytkownika
first-run-smb-password = Hasło
first-run-smb-connect = Połącz
first-run-smb-choose = Wybierz folder na serwerze { $host }
first-run-smb-not-kept = { -brand-short-name } nie mógł zachować hasła, więc nie użył tego folderu.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Wybierz folder w usłudze { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Wstecz
first-run-cloud-new-folder = Nowy folder…
first-run-cloud-folder-name = Nazwa folderu
first-run-cloud-create = Utwórz
first-run-cloud-use = Użyj tego folderu
first-run-cloud-loading = Wczytywanie…
first-run-cloud-creating = Tworzenie folderu „{ $name }”…
first-run-cloud-setting-up = Przygotowywanie usługi { $name }…
first-run-cloud-empty = Brak folderów
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Nie ma jeszcze folderów. { -brand-short-name } widzi na Twoim Dysku Google tylko foldery, które sam utworzy.
first-run-cloud-sign-in-failed = { -brand-short-name } nie mógł się zalogować do usługi { $name }.
first-run-cloud-not-kept = { -brand-short-name } nie mógł zachować logowania do usługi { $name }, więc nie użył tego folderu.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Wpisz kod ze swojego innego urządzenia
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Na swoim innym urządzeniu przejdź do Ustawienia › Synchronizacja i urządzenia › Twoje urządzenia i wybierz Dodaj urządzenie…, aby zobaczyć kod.
first-run-code-label = Kod
first-run-code-wrong = Ten kod nie zadziałał. Sprawdź kod na swoim innym urządzeniu i wpisz go ponownie.
first-run-waiting-for-service = Oczekiwanie, aż { $service } zsynchronizuje dane z Twojego innego urządzenia…
first-run-waiting = Oczekiwanie na Twoje inne urządzenie…
first-run-waiting-note-service = Może to potrwać kilka minut. Twoje inne urządzenie też musi zapisywać w folderze { $folder }.
first-run-waiting-note = Twoje inne urządzenie też musi zapisywać w folderze { $folder }.
first-run-use-backup = Przywróć z kopii zapasowej
first-run-join-backup-heading = Wpisz swój klucz zapasowy
first-run-join-backup-body = { -brand-short-name } pokazał Ci ten klucz podczas konfigurowania synchronizacji. Poszukaj klucza w swoim menedżerze haseł albo w zapisanym pliku lub wydruku.
first-run-backup-label = Klucz zapasowy
first-run-adopting = Otwieranie Twoich kart i ustawień…
first-run-joined = Twoje karty i ustawienia już tu są.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Tego folderu już nie ma. Jeśli folder jest na dysku sieciowym lub dysku USB, podłącz ten dysk ponownie.
first-run-problem-denied = { -brand-short-name } nie ma uprawnień do zmieniania plików w tym folderze.
first-run-problem-offline = { -brand-short-name } nie może odczytać folderu. Jeśli folder jest na dysku sieciowym, sprawdź połączenie z siecią.
first-run-problem-too-large = { -brand-short-name } nie może otworzyć pliku w tym folderze, ponieważ plik jest za duży.
first-run-problem-bug = { -brand-short-name } nie może otworzyć Twoich kart i ustawień. To problem w { -brand-short-name(case: "loc") }. Wyślij zgłoszenie, żeby dało się go naprawić.

## Importing from another browser

first-run-import-heading = Przenieś swoje dane z innej przeglądarki
first-run-import-body = Twoje otwarte karty trafią do Workspace’ów. Każdy profil lub Space staje się Workspace’em { -brand-short-name(case: "gen") }. Twoje zakładki trafią do menu Ulubione { -brand-short-name(case: "gen") }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Twoja wizytówka Arc też się przeniesie, razem z Twoimi latami w Arc. Wizytówkę zobaczysz po zakończeniu konfiguracji.

## The first Workspace

first-run-workspace-heading = Nazwij swój pierwszy Workspace
first-run-workspace-body = Workspace mieści karty i grupy do tego, czym akurat się zajmujesz.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Domyślny Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Wybierz wyszukiwarkę
first-run-search-join-body = Twoje inne urządzenie używa wyszukiwarki { $engine }, więc { -brand-short-name } ustawił ją tutaj jako domyślną.
first-run-search-detail-ddg = Nie śledzi Cię. Reklamy pasują tylko do tego, czego szukasz.
first-run-search-detail-startpage = Wyniki Google, ale bez śledzenia przez Google.
first-run-search-detail-brave = Własne wyniki Brave. Nie tworzy Twojego profilu.
first-run-search-detail-kagi = Płatna, bez reklam. Możesz podnosić i obniżać pozycję witryn.
first-run-search-detail-google = Najwięcej wyników. Śledzi Cię, aby pokazywać reklamy.
first-run-search-detail-bing = Wyszukiwarka Microsoftu. Śledzi Cię, aby pokazywać reklamy.
first-run-search-detail-ecosia = Za swoje zyski sadzi drzewa.
first-run-search-detail-qwant = Z siedzibą w Europie. Nie przechowuje historii wyszukiwania.
first-run-search-detail-perplexity = Odpowiedzi AI z odnośnikami do źródeł.
first-run-search-detail-wikipedia = Przeszukuje tylko Wikipedię.
first-run-search-kagi = Kagi wymaga konta.
first-run-search-kagi-sign-in = Zaloguj się do Kagi
first-run-search-kagi-open = Otwarto nowe okno. Zaloguj się w nim do Kagi.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Otwórz ponownie
first-run-search-kagi-signed-in = Zalogowano do Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Zaloguj się lub zarejestruj w Kagi. To okno zamknie się samo, gdy skończysz.

## How much to block

first-run-privacy-heading = Ile { -brand-short-name } ma blokować?
first-run-privacy-off = Bez blokowania
first-run-privacy-off-detail = Witryny wczytują wszystkie reklamy i elementy śledzące, o które proszą.
first-run-privacy-balanced = Zrównoważone blokowanie
first-run-privacy-balanced-detail = Blokuje reklamy i elementy śledzące. Większość witryn działa jak zwykle.
first-run-privacy-strict = Ścisłe blokowanie
first-run-privacy-strict-detail = Blokuje też okienka o ciasteczkach, przyciski mediów społecznościowych i elementy śledzące w odnośnikach. Niektóre witryny mogą działać niepoprawnie.
first-run-privacy-always-on = Niezależnie od wyboru { -brand-short-name } nadal będzie ostrzegać przed witrynami z oszustwami i złośliwym oprogramowaniem.

## The password manager

first-run-password-manager-heading = Jakiego menedżera haseł używasz?
first-run-password-manager-body = { -brand-short-name } nie przechowuje Twoich haseł. Wybierz swojego menedżera haseł, a { -brand-short-name } zainstaluje jego rozszerzenie.
# The last choice, after the password managers' names.
first-run-password-manager-none = Żadnego z tych
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Nie zainstalowano rozszerzeń do haseł. Możesz wybrać menedżera później w Ustawienia › Hasła › Menedżer haseł.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Jeszcze kilka rzeczy
first-run-more-body = Te wybory możesz później zmienić w Ustawieniach.
first-run-more-on = Włączone
first-run-more-off = Wyłączone
first-run-more-panel-side-title = Panel Workspace’ów
first-run-more-panel-side-text = Wybierz, po której stronie okna ma być panel Workspace’ów.
first-run-more-panel-side-left = Po lewej
first-run-more-panel-side-right = Po prawej
first-run-more-toolbar-title = Pasek adresu
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Wybierz, gdzie ma być pasek adresu. Zero-G unosi pasek adresu nad stroną i ukrywa panel Workspace’ów.
# The address bar goes above the page.
first-run-more-toolbar-above = Na górze
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = W panelu
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Asystenci AI
first-run-more-agents-text = Pozwól asystentom AI na tym urządzeniu używać { -brand-short-name(case: "gen") }. Każdego asystenta i tak najpierw zatwierdzasz.
# A checkbox under the AI assistants setting.
first-run-more-tools = Pozwalaj witrynom oferować narzędzia asystentom AI
first-run-more-tools-detail = Witryna może oferować agentom narzędzia, na przykład przeszukiwanie sklepu albo porównywanie produktów. Każdą witrynę najpierw zatwierdzasz.
first-run-more-default-browser-title = Domyślna przeglądarka
first-run-more-default-browser-text = Ustaw { -brand-short-name(case: "acc") } jako swoją domyślną przeglądarkę.
first-run-more-default-browser-yes = Tak
first-run-more-default-browser-no = Nie
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Synchronizuj Workspace’y bezpośrednio ze swoimi innymi urządzeniami, żeby zmiany docierały w kilka sekund w tej samej sieci albo w sieci prywatnej, takiej jak Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Witaj, { $title }.
first-run-welcome-card = Witamy w { -brand-short-name(case: "loc") }! To Twoja wizytówka { -brand-short-name(case: "gen") }, miła pamiątka dołączenia do { -brand-short-name(case: "gen") }. Mamy nadzieję, że wizytówka { -brand-short-name(case: "gen") } Ci się spodoba. Jeśli masz uwagi, prosimy, prześlij nam opinię.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Witamy w { -brand-short-name(case: "loc") }! To Twoja wizytówka { -brand-short-name(case: "gen") }, miła pamiątka dołączenia do { -brand-short-name(case: "gen") }. Wcześniej Twoją przeglądarką był Arc, więc przenieśliśmy dane z Twojej wizytówki Arc. Mamy nadzieję, że wizytówka { -brand-short-name(case: "gen") } Ci się spodoba. Jeśli masz uwagi, prosimy, prześlij nam opinię.
first-run-welcome-sync-new = Na razie Twoje karty są przechowywane tylko na tym urządzeniu.
first-run-welcome-sync-join = Twoje Workspace’y synchronizują się z Twoim innym urządzeniem przez wybrany folder.
first-run-welcome-sync-here = Twoje Workspace’y synchronizują się przez wybrany folder.
first-run-welcome-set-up-sync = Skonfiguruj synchronizację
first-run-welcome-importing = { -brand-short-name } przenosi Twoje dane z przeglądarki { $browser }.
first-run-welcome-imported = { -brand-short-name } przeniósł Twoje dane z: { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Wybierz folder wspólny dla Twoich urządzeń

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Wizytówka { -brand-short-name(case: "gen") }
first-run-card-saved = Zapisano w folderze pobranych jako { $file }.
first-run-card-save-failed = Nie udało się zapisać obrazu.
# The dialog's title.
first-run-card-dialog-title = Twoja wizytówka { -brand-short-name(case: "gen") }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = W Arc od
first-run-card-fact-sval = W { -brand-short-name(case: "loc") } od
first-run-card-fact-next = Następna gwiazdka
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace’y
first-run-card-stat-tabs = Otwarte karty
first-run-card-stat-favorites = Ulubione
first-run-card-stat-pins = Piny
first-run-card-stat-devices = Zsynchronizowane urządzenia
first-run-card-stat-rules = Reguły w Moich filtrach
first-run-card-stat-blocked = Elementy śledzące i reklamy zablokowane na tym urządzeniu
# The button that saves the card's picture.
first-run-card-save = Zapisz obraz
first-run-card-done = Gotowe

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = Serwer { $host } nie przyjął wpisanej nazwy użytkownika i hasła.
first-run-remote-cloud-sign-in = Usługa { $name } nie przyjęła logowania { -brand-short-name(case: "gen") }.
first-run-remote-smb-denied-folder = Serwer { $host } przyjął nazwę użytkownika i hasło, ale konto nie ma dostępu do wybranego folderu.
first-run-remote-smb-denied-share = Serwer { $host } przyjął nazwę użytkownika i hasło, ale konto nie ma dostępu do wpisanego udziału.
first-run-remote-cloud-denied = Twoje konto { $name } nie pozwala { -brand-short-name(case: "dat") } otworzyć wybranego folderu.
first-run-remote-smb-gone-folder = { -brand-short-name } nie może znaleźć wybranego folderu na serwerze { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } nie może znaleźć wpisanego udziału na serwerze { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } nie może znaleźć wybranego folderu na Twoim koncie { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } nie może znaleźć żadnego miejsca na dane na Twoim koncie { $name }. Otwórz { $name } w karcie przeglądarki, aby przygotować miejsce na dane, i spróbuj ponownie.
first-run-remote-cloud-refused = { -brand-short-name } nie mógł otworzyć Twojego konta { $name }, ponieważ usługa { $name } zwróciła błąd: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } nie mógł otworzyć Twojego konta { $name }, ponieważ nie mógł odczytać odpowiedzi usługi { $name }.
first-run-remote-cloud-setting-up = Usługa { $name } nadal przygotowuje Twoje miejsce na dane. Spróbuj ponownie za kilka minut.
first-run-remote-smb-unreachable = { -brand-short-name } nie może połączyć się z serwerem { $host }. Sprawdź adres serwera i upewnij się, że to urządzenie jest w tej samej sieci co serwer.
first-run-remote-cloud-unreachable = { -brand-short-name } nie może połączyć się z usługą { $name }. Sprawdź połączenie z Internetem.
first-run-remote-webdav-sign-in = Serwer { $host } nie przyjął wpisanej nazwy użytkownika i hasła.
first-run-remote-webdav-denied = { $name } nie pozwala { -brand-short-name(case: "dat") } otworzyć folderu.
first-run-remote-webdav-gone = { -brand-short-name } nie może znaleźć folderu WebDAV pod adresem { $host }. Sprawdź adres serwera.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } nie może znaleźć folderu „{ $folder }” na { $name }.
first-run-remote-webdav-not-webdav = Serwer { $host } nie udostępnia WebDAV pod wpisanym adresem. Sprawdź adres serwera.
first-run-remote-webdav-certificate = To urządzenie nie ufa certyfikatowi, którego używa serwer { $host }.
first-run-remote-webdav-refused = { -brand-short-name } nie mógł otworzyć folderu, ponieważ { $name } zwraca błąd: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } nie może połączyć się z serwerem { $host } przez HTTPS. Sprawdź adres serwera i połączenie z siecią.
first-run-remote-nextcloud-gone = { -brand-short-name } nie może znaleźć Twoich plików na { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } nie mógł otworzyć folderu w Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } nie może znaleźć Nextcloud pod adresem { $host }. Sprawdź adres serwera.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } nie mógł się zalogować do Nextcloud.
first-run-remote-make-refused = { -brand-short-name } nie mógł utworzyć folderu, ponieważ { $name } zwraca błąd: { $code }.
first-run-remote-make-not-made = { $name } nie pozwala utworzyć folderu o tej nazwie. Spróbuj innej nazwy.
first-run-remote-make-denied = { $name } nie pozwala { -brand-short-name(case: "dat") } utworzyć folderu.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Jeśli macOS zapyta, czy { -brand-short-name } może użyć „{ $label }”, wybierz Zawsze pozwalaj.
