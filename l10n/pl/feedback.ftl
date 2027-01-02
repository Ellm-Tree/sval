# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Prześlij opinię
# The name of the field the message is typed in.
feedback-message-label = Wiadomość
feedback-message-placeholder = Problem, pomysł, cokolwiek. Jeśli coś poszło nie tak, opisz, co się wtedy działo.
feedback-email = E-mail (opcjonalnie)
feedback-reply-title = Dodaj swój e-mail, jeśli chcesz pomocy
feedback-reply-body = Bez Twojego adresu e-mail nie możemy odpowiedzieć ani pomóc w rozwiązaniu problemu. Odpowiadamy każdemu, kto doda adres e-mail.
feedback-privacy-note = { -brand-short-name } wysyła tylko to, co jest tu wymienione. Nic w zgłoszeniu nie pozwala Cię zidentyfikować, chyba że dodasz swój e-mail, a serwer { -brand-short-name(case: "gen") } nie przechowuje Twojego adresu IP.
feedback-cancel = Anuluj
feedback-send = Wyślij
feedback-sending = Wysyłanie…
# The Send button after a send has failed.
feedback-send-again = Wyślij ponownie
feedback-close = Zamknij
feedback-thanks = Dziękujemy, Twoja opinia została wysłana.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Numer zgłoszenia: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Wyślij zgłoszenie…
feedback-report-sent = Zgłoszenie wysłano

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Wysyłane z Twoją opinią
feedback-list-meta =
    { $count ->
        [one] { $count } element · { $size }
        [few] { $count } elementy · { $size }
       *[many] { $count } elementów · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Zawsze wysyłane
# A mark on a crash that was sent before.
feedback-tag-sent = Wysłano
feedback-too-large = Za duże, żeby wysłać
# Opens an item to show exactly what would be sent.
feedback-view = Pokaż

## An item opened with View

feedback-back = Wstecz
feedback-view-meta = { $size } · dokładnie tak, jak zostanie wysłane
feedback-view-meta-too-large = { $size } · za duże, żeby wysłać
feedback-crash-explanation = Zrzut awarii jest plikiem binarnym, więc tutaj widać, co zawiera zrzut. Jeśli zrzut zostanie wysłany, to dokładnie w takiej postaci, w jakiej jest na dysku.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Rozmiar
feedback-crash-time = Czas
# The kind of process that crashed.
feedback-crash-process = Proces
feedback-crash-id = Identyfikator awarii
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Biblioteki wczytane przez proces
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Biblioteki wczytane przez proces · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Adnotacje awarii, wysyłane ze zrzutem jako extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Nie udało się połączyć z serwerem opinii { -brand-short-name(case: "gen") }
feedback-unreachable-body = { -brand-short-name } nie mógł się połączyć z feedback.sval.app. Sprawdź połączenie z Internetem oraz ustawienia proxy i zapory sieciowej, a potem wyślij ponownie.
feedback-offline-title = Brak połączenia z Internetem
feedback-offline-body = Połącz się z Internetem, a potem wyślij ponownie. Twoja wiadomość i wybory są zachowane.
feedback-server-title = Serwer opinii { -brand-short-name(case: "gen") } miał problem
feedback-server-body = feedback.sval.app odpowiedział błędem { $status }. Problem jest po stronie { -brand-short-name(case: "gen") }. Spróbuj ponownie za kilka minut.
feedback-server-body-no-status = feedback.sval.app nie odpowiedział. Problem jest po stronie { -brand-short-name(case: "gen") }. Spróbuj ponownie za kilka minut.
feedback-rejected-title = Serwer opinii { -brand-short-name(case: "gen") } nie przyjął zgłoszenia
# Under feedback-rejected-title.
feedback-rejected-body = Serwer opinii odpowiedział błędem { $status }.
feedback-rejected-body-no-status = Serwer opinii nie przyjął zgłoszenia.
feedback-collect-title = Nie udało się przygotować zgłoszenia
feedback-collect-body = { -brand-short-name } nie mógł zebrać tego, co jest wysyłane z Twoją opinią.
feedback-try-again = Spróbuj ponownie

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Wersja { -brand-short-name(case: "gen") } i Twój system
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, kompilacja { $build }, kanał { $channel } · { $rosetta ->
        [true] { $os } na { $arch }, przez Rosettę
       *[false] { $os } na { $arch }
    } · { $troubleshoot ->
        [true] w trybie rozwiązywania problemów
       *[false] poza trybem rozwiązywania problemów
    } · { $locale }
feedback-part-log = Dziennik błędów { -brand-short-name(case: "gen") }
feedback-part-log-description = Ostatnie ostrzeżenia i błędy zapisane przez { -brand-short-name(case: "acc") } i przez własny kod przeglądarki. Bez adresów, ścieżek plików i nazw.
feedback-part-state = Stan { -brand-short-name(case: "gen") }
feedback-part-state-description = Czy działają synchronizacja i Crosslink Sync, Twoje ustawienia ochrony, ostatnia aktualizacja i czas działania { -brand-short-name(case: "gen") }. Liczby Twoich urządzeń, okien, Workspace’ów, grup, Splitów, kart, Pinów, Ulubionych i sparowanych agentów. Bez nazw, tytułów i adresów.
feedback-part-system = Pamięć, dysk i pulpit
feedback-part-system-description = Zaokrąglona ilość pamięci i wolnego miejsca na dysku tego urządzenia oraz liczba procesów { -brand-short-name(case: "gen") } i zużywana przez nie pamięć. W systemie Linux: Twoje środowisko graficzne, Wayland lub X11 i pakiet { -brand-short-name(case: "gen") }.
feedback-part-prefs = Zmienione przez Ciebie ustawienia przeglądarki
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Nazwa i wartość każdego ustawienia, które nie ma już wartości domyślnej, na przykład browser.startup.page = 3. Ustawienie zawierające tekst, takie jak strona startowa, widać tylko jako „(changed)”.
feedback-part-extensions = Zainstalowane rozszerzenia · { $count }
feedback-part-extensions-description = Nazwa, identyfikator, wersja, czy rozszerzenie jest włączone i czy działa z { -brand-short-name(case: "ins") }. Bez plików rozszerzeń i ich ustawień.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Nazwa, identyfikator, wersja, czy rozszerzenie jest włączone i czy działa z { -brand-short-name(case: "ins") }. Bez plików rozszerzeń i ich ustawień.
feedback-part-extensions-description-more = { $names } i jeszcze { $more }. Nazwa, identyfikator, wersja, czy rozszerzenie jest włączone i czy działa z { -brand-short-name(case: "ins") }. Bez plików rozszerzeń i ich ustawień.
feedback-part-graphics = Karta graficzna i sterownik
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } z { $compositor } oraz wersja sterownika. Które funkcje przyspieszania sprzętowego są wyłączone lub zawodzą, a także rozmiar, częstotliwość odświeżania, skalowanie i stan HDR każdego ekranu.
feedback-part-graphics-description-no-gpu = Twoja karta graficzna z { $compositor } oraz wersja sterownika. Które funkcje przyspieszania sprzętowego są wyłączone lub zawodzą, a także rozmiar, częstotliwość odświeżania, skalowanie i stan HDR każdego ekranu.
feedback-part-graphics-description-no-compositor = { $gpu } ze swoim kompozytorem oraz wersja sterownika. Które funkcje przyspieszania sprzętowego są wyłączone lub zawodzą, a także rozmiar, częstotliwość odświeżania, skalowanie i stan HDR każdego ekranu.
feedback-part-graphics-description-unknown = Twoja karta graficzna ze swoim kompozytorem oraz wersja sterownika. Które funkcje przyspieszania sprzętowego są wyłączone lub zawodzą, a także rozmiar, częstotliwość odświeżania, skalowanie i stan HDR każdego ekranu.
feedback-part-crashes = Lista awarii · { $count }
feedback-part-crashes-description = Identyfikator i czas każdej niedawnej awarii. Bez samych zrzutów.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Zrzut awarii przeglądarki · { $time }
feedback-crash-title-content = Zrzut awarii karty · { $time }
feedback-crash-title-other = Zrzut awarii procesu { $process } · { $time }
feedback-crash-description-main = Kopia pamięci głównego procesu { -brand-short-name(case: "gen") } i wczytane przez niego biblioteki.
feedback-crash-description-content = Kopia pamięci karty, która uległa awarii, i wczytane przez nią biblioteki.
feedback-crash-description-other = Kopia pamięci procesu { $process }, który uległ awarii, i wczytane przez niego biblioteki.
# A warning under a crash snapshot's description.
feedback-crash-warning = Może zawierać fragmenty otwartych wtedy stron.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Awaria · { $time }
feedback-crash-sent-description = Wysłano już z okna zgłoszenia awarii, które pojawiło się po tej awarii.
