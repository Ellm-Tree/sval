# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Pokaż w Finderze
        [win] Pokaż w Eksploratorze plików
       *[other] Pokaż w menedżerze plików
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Zatrzymaj synchronizację
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Wybierz folder synchronizacji
settings-sync-folder-not-changed = { -brand-short-name } nie mógł zmienić folderu synchronizacji.
settings-sync-folder-not-opened = { -brand-short-name } nie mógł otworzyć folderu.
settings-sync-sync-failed = { -brand-short-name } nie mógł przeprowadzić synchronizacji.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = To urządzenie ma nowy klucz synchronizacji. Dodaj ponownie każde inne urządzenie.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Dodaj urządzenie…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } nie mógł się zalogować do usługi { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } nie mógł zachować logowania do usługi { $service }, więc folder synchronizacji się nie zmienił.
settings-sync-password-not-saved = { -brand-short-name } nie mógł zachować hasła, więc folder synchronizacji się nie zmienił.
settings-sync-connect-nextcloud-title = Połącz z Nextcloud
settings-sync-connect-webdav-title = Połącz z serwerem WebDAV
settings-sync-connecting = Łączenie z { $where }…
settings-sync-browser-title-server = Wybierz folder na serwerze { $host }
settings-sync-browser-title-cloud = Wybierz folder w usłudze { $service }
settings-sync-browser-loading = Wczytywanie…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Przygotowywanie usługi { $service }…
settings-sync-browser-empty = Brak folderów
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Nie ma jeszcze folderów. { -brand-short-name } widzi na Twoim Dysku Google tylko foldery, które sam utworzy.
settings-sync-browser-creating = Tworzenie folderu „{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Przywróć z kopii zapasowej
settings-sync-restore-body = Wklej klucz zapasowy. { -brand-short-name } sprawdzi, czy klucz zapasowy pasuje do folderu { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Klucz zapasowy
settings-sync-restore-invalid = Klucz zapasowy ma 52 litery i cyfry.
settings-sync-restore-confirm = Przywróć
settings-sync-restore-checking = Sprawdzanie klucza zapasowego…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Przywrócić dane sprzed aktualizacji?
settings-sync-restore-update-body = { -brand-short-name } uruchomi się ponownie z danymi synchronizacji, które to urządzenie miało przed aktualizacją. Zmiany wprowadzone na tym urządzeniu od czasu aktualizacji, w tym zamknięte karty, przepadną, chyba że zsynchronizowało je inne urządzenie z tą aktualizacją.
settings-sync-restore-update-confirm = Przywróć i uruchom ponownie
settings-sync-restore-update-no-restart-title = { -brand-short-name } nie może się teraz uruchomić ponownie
settings-sync-restore-update-no-restart-body = Twoje dane synchronizacji sprzed aktualizacji nie zostały przywrócone.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Synchronizacja: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Tylko na tym urządzeniu

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Twoje Workspace’y mogą się synchronizować bezpośrednio z Twoimi innymi urządzeniami, więc zmiany docierają w kilka sekund w tej samej sieci albo w sieci prywatnej, takiej jak Tailscale. { -brand-short-name } synchronizuje też dalej przez folder synchronizacji.
settings-sync-crosslink-switch = Włącz Crosslink Sync
settings-sync-crosslink-switch-description = Funkcja Crosslink Sync musi być włączona na każdym urządzeniu.
settings-sync-places-switch = Kontynuuj od miejsca, w którym przerwano
settings-sync-places-switch-description = Gdy przechodzisz do karty czytanej dalej na innym urządzeniu, strona przewija się do miejsca, w którym przerwano czytanie.
settings-sync-devices-heading = Twoje urządzenia
settings-sync-devices-description = Te urządzenia synchronizują Twoje Workspace’y. Twoje inne urządzenia pokazują nazwę, którą wpiszesz dla tego urządzenia.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Nazwa tego urządzenia
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = To urządzenie
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Połączono bezpośrednio
settings-sync-devices-none = Żadne inne urządzenie nie synchronizuje się jeszcze z tym urządzeniem.
# This device's name where the system reports none.
settings-sync-device-name-unknown = To urządzenie

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } pokaże kod do wpisania na nowym urządzeniu. Oba urządzenia muszą synchronizować się z folderem { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Na nowym urządzeniu przejdź do Ustawienia › Synchronizacja i urządzenia, wybierz Wpisz kod… i wpisz ten kod.
settings-sync-offer-making = Tworzenie kodu…
settings-sync-offer-ready = Kod działa przez godzinę.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Wygasa za { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Kod wygasł. Aby dostać nowy kod, wybierz ponownie Dodaj urządzenie…
settings-sync-offer-used = Nowe urządzenie użyło kodu.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Skopiowano
settings-sync-offer-not-copied = { -brand-short-name } nie mógł skopiować kodu. Kod jest zaznaczony.
settings-sync-offer-not-withdrawn = { -brand-short-name } nie mógł anulować kodu. Kod wygaśnie w ciągu godziny.
settings-sync-offer-folder-gone = { -brand-short-name } nie może znaleźć folderu synchronizacji.
settings-sync-offer-folder-unreachable = { -brand-short-name } nie może połączyć się z folderem synchronizacji.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Wpisz kod
settings-sync-claim-body = Na urządzeniu, które obecnie synchronizuje się z tym miejscem, przejdź do Ustawienia › Synchronizacja i urządzenia › Dodaj urządzenie. Oba urządzenia muszą synchronizować się z folderem { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Kod
settings-sync-claim-invalid = Kod ma 12 liter i cyfr, na przykład K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Wpisz kod
settings-sync-claim-looking = Szukanie kodu…
settings-sync-claim-joining = Dołączanie…
settings-sync-claim-no-match = Kod nie zadziałał. Sprawdź kod albo zdobądź nowy.
settings-sync-claim-unreadable = { -brand-short-name } nie może odczytać folderu synchronizacji.
settings-sync-claim-folder-gone = { -brand-short-name } nie może znaleźć folderu { $folder }. Jeśli folder { $folder } jest na dysku zewnętrznym, podłącz ten dysk.
settings-sync-claim-folder-unreachable = { -brand-short-name } nie może połączyć się z folderem { $folder }. { -brand-short-name } będzie szukać kodu, aż folder { $folder } będzie dostępny.
settings-sync-claim-waiting = { -brand-short-name } nie znalazł jeszcze kodu w folderze { $folder }. Zanim kod dotrze do folderu { $folder }, może minąć kilka minut.
settings-sync-claim-found-key = { -brand-short-name } znalazł Twój klucz synchronizacji w folderze synchronizacji.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Synchronizuj szybciej dzięki Crosslink Sync
settings-sync-direct-offer-body = Twoje Workspace’y mogą się synchronizować bezpośrednio z Twoimi innymi urządzeniami w tej samej sieci, więc zmiany docierają w kilka sekund. Połączenie jest bezpieczne i szyfrowane.
settings-sync-direct-offer-turn-on = Włącz
settings-sync-direct-offer-not-now = Nie teraz

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Przewinięto do miejsca, w którym przerwano na urządzeniu { $device }
       *[near] Przewinięto w pobliże miejsca, w którym przerwano na urządzeniu { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Przewinięto do miejsca, w którym przerwano na Twoim innym urządzeniu
       *[near] Przewinięto w pobliże miejsca, w którym przerwano na Twoim innym urządzeniu
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Wróć

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Czy { -brand-short-name } został przeniesiony na to urządzenie?
settings-sync-moved-body = { -brand-short-name } był ostatnio używany na innym urządzeniu. Jeśli { -brand-short-name } został przeniesiony na to urządzenie, będzie dalej synchronizować jako urządzenie, z którego go przeniesiono. Jeśli będziesz dalej używać obu urządzeń, { -brand-short-name } będzie synchronizować to urządzenie jako nowe.
settings-sync-moved-same-device = To samo urządzenie
settings-sync-moved-new-device = Nowe urządzenie

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Dostęp agentów przez Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Synchronizacja
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Folder na tym urządzeniu…
settings-sync-choose-smb = Folder na serwerze SMB…
settings-sync-choose-webdav = Folder na serwerze WebDAV…
settings-sync-choose-nextcloud = Folder w Nextcloud…
settings-sync-choose-dropbox = Folder w Dropbox…
settings-sync-choose-onedrive = Folder w OneDrive…
settings-sync-choose-googledrive = Folder na Dysku Google…
settings-sync-folder-label = Folder synchronizacji
settings-sync-folder-change = Zmień…
settings-sync-backup-missing = Nie zapisano jeszcze kopii zapasowej klucza synchronizacji.
settings-sync-backup-save = Zapisz kopię zapasową…
# The title of the dialog that lists the places.
settings-sync-location-title = Gdzie { -brand-short-name } ma synchronizować?
settings-sync-location-cancel = Anuluj

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Wybierz folder
settings-sync-browser-new-folder = Nowy folder…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Nazwa folderu
settings-sync-browser-create = Utwórz
settings-sync-browser-retry = Spróbuj ponownie
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Wstecz
settings-sync-browser-cancel = Anuluj
settings-sync-browser-use = Użyj tego folderu

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Połącz z serwerem SMB
settings-sync-server-host = Adres serwera
settings-sync-server-share = Udział
settings-sync-server-user = Nazwa użytkownika
settings-sync-server-password = Hasło
settings-sync-server-cancel = Anuluj
settings-sync-server-connect = Połącz

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Twoje dane synchronizacji przeniesiono do nowego systemu
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 synchronizuje Twoje Workspace’y w nowy sposób, a podczas aktualizacji przeniósł Twoje dane synchronizacji do nowego systemu. Jeśli coś wygląda nie tak, wybierz Pomoc › Prześlij opinię… i daj nam znać. Jeśli synchronizacja przestała działać, możesz przywrócić dane synchronizacji, które to urządzenie miało przed aktualizacją.
settings-sync-before-update-restore = Przywróć dane sprzed aktualizacji…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Twoje urządzenia
settings-sync-offer-open = Dodaj urządzenie…
settings-sync-offer-heading = Dodaj urządzenie
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Kod jednorazowy
settings-sync-offer-copy = Kopiuj
settings-sync-offer-wait = Zanim kod dotrze do nowego urządzenia, może minąć kilka minut. Nie zamykaj Ustawień, dopóki nowe urządzenie nie zacznie synchronizować.
settings-sync-offer-warning = Każdy, kto ma kod i folder synchronizacji, może odczytać i zmienić Twoje Workspace’y.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Anuluj kod

## The Sync key card

settings-sync-key-heading = Klucz synchronizacji
settings-sync-key-start-over = Zacznij od nowa z nowym kluczem synchronizacji…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = To urządzenie nie ma bazy kluczy. { -brand-short-name } przechowuje klucz synchronizacji w profilu { -brand-short-name(case: "gen") }.
