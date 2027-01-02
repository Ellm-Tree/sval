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
        [macosx] Megjelenítés a Finderben
        [win] Megjelenítés a Fájlkezelőben
       *[other] Megjelenítés a Fájlokban
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Szinkronizálás leállítása
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Szinkronizálási mappa kiválasztása
settings-sync-folder-not-changed = A { -brand-short-name } nem tudta módosítani a szinkronizálási mappát.
settings-sync-folder-not-opened = A { -brand-short-name } nem tudta megnyitni a mappát.
settings-sync-sync-failed = A { -brand-short-name } nem tudott szinkronizálni.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Ez az eszköz új szinkronizálási kulcsot kapott. Adja hozzá újra az összes többi eszközt.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Eszköz hozzáadása…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = A { -brand-short-name } nem tudott bejelentkezni ide: { $service }.
settings-sync-sign-in-not-saved = A { -brand-short-name } nem tudta menteni a(z) { $service } bejelentkezést, ezért a szinkronizálási mappa nem változott.
settings-sync-password-not-saved = A { -brand-short-name } nem tudta menteni a jelszót, ezért a szinkronizálási mappa nem változott.
settings-sync-connect-nextcloud-title = Csatlakozás a Nextcloudhoz
settings-sync-connect-webdav-title = Csatlakozás WebDAV-kiszolgálóhoz
settings-sync-connecting = Csatlakozás ide: { $where }…
settings-sync-browser-title-server = Mappa kiválasztása itt: { $host }
settings-sync-browser-title-cloud = { $service }-mappa kiválasztása
settings-sync-browser-loading = Betöltés…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = A(z) { $service } tárhelyének előkészítése…
settings-sync-browser-empty = Nincsenek mappák
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Még nincsenek mappák. A { -brand-short-name } csak azokat a mappákat látja a Google Drive-jában, amelyeket maga hozott létre.
settings-sync-browser-creating = „{ $name }” létrehozása…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Helyreállítás biztonsági mentésből
settings-sync-restore-body = Illessze be a mentési kulcsot. A { -brand-short-name } összeveti a mentési kulcsot ezzel a mappával: { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Mentési kulcs
settings-sync-restore-invalid = A mentési kulcs 52 betűből és számból áll.
settings-sync-restore-confirm = Helyreállítás
settings-sync-restore-checking = A mentési kulcs ellenőrzése…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Helyreállítja a frissítés előtti adatokat?
settings-sync-restore-update-body = A { -brand-short-name } azokkal a szinkronizálási adatokkal indul újra, amelyek a frissítés előtt ezen az eszközön voltak. A frissítés óta ezen az eszközön végzett módosítások – a bezárt lapokkal együtt – elvesznek, hacsak egy másik, már frissített eszköz nem szinkronizálta őket.
settings-sync-restore-update-confirm = Helyreállítás és újraindítás
settings-sync-restore-update-no-restart-title = A { -brand-short-name } most nem tud újraindulni
settings-sync-restore-update-no-restart-body = A frissítés előtti szinkronizálási adatai nem lettek helyreállítva.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Szinkronizálás: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Csak ezen az eszközön

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = A Workspace-ei közvetlenül is szinkronizálhatnak a többi eszközével, így a változások néhány másodpercen belül megérkeznek ugyanazon a hálózaton vagy egy magánhálózaton, például a Tailscale-en. A { -brand-short-name } a szinkronizálási mappán keresztül is tovább szinkronizál.
settings-sync-crosslink-switch = A Crosslink Sync bekapcsolása
settings-sync-crosslink-switch-description = A Crosslink Syncet minden eszközön be kell kapcsolni.
settings-sync-places-switch = Folytatás ott, ahol abbahagyta
settings-sync-places-switch-description = Ha olyan lapra lép, amelyet egy másik eszközön olvasott tovább, az oldal oda görget, ahol abbahagyta.
settings-sync-devices-heading = Az Ön eszközei
settings-sync-devices-description = Ezek az eszközök szinkronizálják a Workspace-eit. A többi eszközén az a név jelenik meg, amelyet ennek az eszköznek ad.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Ennek az eszköznek a neve
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Ez az eszköz
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Közvetlenül csatlakozva
settings-sync-devices-none = Ezzel az eszközzel még nem szinkronizál másik eszköz.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Ez az eszköz

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = A { -brand-short-name } megjelenít egy kódot, amelyet az új eszközön kell beírni. Mindkét eszköznek ezzel a mappával kell szinkronizálnia: { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Az új eszközön nyissa meg a Beállítások › Szinkronizálás és eszközök oldalt, válassza a Kód megadása… gombot, és írja be ezt a kódot.
settings-sync-offer-making = A kód elkészítése…
settings-sync-offer-ready = A kód egy óráig érvényes.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Lejár { $minutes }:{ $seconds } múlva
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = A kód lejárt. Új kódhoz válassza újra az Eszköz hozzáadása… gombot.
settings-sync-offer-used = Az új eszköz felhasználta a kódot.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Másolva
settings-sync-offer-not-copied = A { -brand-short-name } nem tudta kimásolni a kódot. A kód ki van jelölve.
settings-sync-offer-not-withdrawn = A { -brand-short-name } nem tudta visszavonni a kódot. A kód egy órán belül lejár.
settings-sync-offer-folder-gone = A { -brand-short-name } nem találja a szinkronizálási mappát.
settings-sync-offer-folder-unreachable = A { -brand-short-name } nem éri el a szinkronizálási mappát.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Kód megadása
settings-sync-claim-body = Egy olyan eszközön, amely jelenleg erre a helyre szinkronizál, nyissa meg a Beállítások › Szinkronizálás és eszközök › Eszköz hozzáadása lehetőséget. Mindkét eszköznek ezzel a mappával kell szinkronizálnia: { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Kód
settings-sync-claim-invalid = A kód 12 betűből és számból áll, például K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Kód megadása
settings-sync-claim-looking = A kód keresése…
settings-sync-claim-joining = Csatlakozás…
settings-sync-claim-no-match = A kód nem működött. Ellenőrizze a kódot, vagy kérjen újat.
settings-sync-claim-unreadable = A { -brand-short-name } nem tudja olvasni a szinkronizálási mappát.
settings-sync-claim-folder-gone = A { -brand-short-name } nem találja ezt a mappát: { $folder }. Ha a mappa egy meghajtón van, csatlakoztassa a meghajtót.
settings-sync-claim-folder-unreachable = A { -brand-short-name } nem éri el ezt a mappát: { $folder }. A { -brand-short-name } addig keresi a kódot, amíg a mappa elérhetővé nem válik.
settings-sync-claim-waiting = A { -brand-short-name } még nem találta meg a kódot ebben a mappában: { $folder }. Néhány percbe telhet, mire a kód megérkezik a mappába.
settings-sync-claim-found-key = A { -brand-short-name } megtalálta a szinkronizálási kulcsát a szinkronizálási mappában.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Gyorsabb szinkronizálás a Crosslink Synckel
settings-sync-direct-offer-body = A Workspace-ei közvetlenül is szinkronizálhatnak az ugyanazon a hálózaton lévő többi eszközével, így a változások néhány másodpercen belül megérkeznek. A kapcsolat biztonságos és titkosított.
settings-sync-direct-offer-turn-on = Bekapcsolás
settings-sync-direct-offer-not-now = Most nem

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Oda görgetve, ahol a(z) { $device } eszközön abbahagyta
       *[near] Annak a közelébe görgetve, ahol a(z) { $device } eszközön abbahagyta
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Oda görgetve, ahol a másik eszközén abbahagyta
       *[near] Annak a közelébe görgetve, ahol a másik eszközén abbahagyta
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Vissza

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Áthelyezte a { -brand-short-name }t erre az eszközre?
settings-sync-moved-body = A { -brand-short-name }t legutóbb egy másik eszközön használták. Ha áthelyezte a { -brand-short-name }t erre az eszközre, a { -brand-short-name } azként az eszközként szinkronizál tovább, amelyről áthelyezte. Ha mindkét eszközt használni fogja, a { -brand-short-name } új eszközként szinkronizálja ezt az eszközt.
settings-sync-moved-same-device = Ugyanaz az eszköz
settings-sync-moved-new-device = Új eszköz

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Ügynökhozzáférés a Tailscale-en keresztül

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Szinkronizálás
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Mappa ezen az eszközön…
settings-sync-choose-smb = Mappa egy SMB-kiszolgálón…
settings-sync-choose-webdav = Mappa egy WebDAV-kiszolgálón…
settings-sync-choose-nextcloud = Mappa a Nextcloudban…
settings-sync-choose-dropbox = Mappa a Dropboxban…
settings-sync-choose-onedrive = Mappa a OneDrive-ban…
settings-sync-choose-googledrive = Mappa a Google Drive-ban…
settings-sync-folder-label = Szinkronizálási mappa
settings-sync-folder-change = Módosítás…
settings-sync-backup-missing = Még nem mentett másolatot a szinkronizálási kulcsáról.
settings-sync-backup-save = Másolat mentése…
# The title of the dialog that lists the places.
settings-sync-location-title = Hová szinkronizáljon a { -brand-short-name }?
settings-sync-location-cancel = Mégse

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Mappa kiválasztása
settings-sync-browser-new-folder = Új mappa…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Mappa neve
settings-sync-browser-create = Létrehozás
settings-sync-browser-retry = Újrapróbálkozás
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Vissza
settings-sync-browser-cancel = Mégse
settings-sync-browser-use = Ennek a mappának a használata

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Csatlakozás SMB-kiszolgálóhoz
settings-sync-server-host = Kiszolgáló címe
settings-sync-server-share = Megosztás
settings-sync-server-user = Felhasználónév
settings-sync-server-password = Jelszó
settings-sync-server-cancel = Mégse
settings-sync-server-connect = Csatlakozás

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = A szinkronizálási adatai új rendszerbe kerültek
settings-sync-before-update-note = A { -brand-short-name } 0.1.0-rc.15 új módon szinkronizálja a Workspace-eit, és a frissítéskor átvitte a szinkronizálási adatait az új rendszerbe. Ha bármi hibásnak tűnik, válassza a Súgó › Visszajelzés küldése… menüpontot, és írja meg nekünk. Ha a szinkronizálás leállt, helyreállíthatja azokat a szinkronizálási adatokat, amelyek a frissítés előtt ezen az eszközön voltak.
settings-sync-before-update-restore = Frissítés előtti adatok helyreállítása…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Az Ön eszközei
settings-sync-offer-open = Eszköz hozzáadása…
settings-sync-offer-heading = Eszköz hozzáadása
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Egyszer használatos kód
settings-sync-offer-copy = Másolás
settings-sync-offer-wait = Néhány percbe telhet, mire a kód megérkezik az új eszközre. Tartsa nyitva a Beállításokat, amíg az új eszköz el nem kezd szinkronizálni.
settings-sync-offer-warning = Akinél megvan a kód és a szinkronizálási mappa, az olvashatja és módosíthatja a Workspace-eit.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Kód visszavonása

## The Sync key card

settings-sync-key-heading = Szinkronizálási kulcs
settings-sync-key-start-over = Újrakezdés új szinkronizálási kulccsal…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Ezen az eszközön nincs kulcstartó. A { -brand-short-name } a szinkronizálási kulcsot a { -brand-short-name }-profilban tárolja.
