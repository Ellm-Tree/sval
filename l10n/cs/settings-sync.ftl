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
        [macosx] Zobrazit ve Finderu
        [win] Zobrazit v Průzkumníku souborů
       *[other] Zobrazit ve správci souborů
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Ukončit synchronizaci
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Vyberte synchronizační složku
settings-sync-folder-not-changed = Synchronizační složku se nepodařilo změnit.
settings-sync-folder-not-opened = Složku se nepodařilo otevřít.
settings-sync-sync-failed = Synchronizace se nezdařila.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Toto zařízení má nový synchronizační klíč. Každé další zařízení přidejte znovu.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Přidat zařízení…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = Nepodařilo se přihlásit ke službě { $service }.
settings-sync-sign-in-not-saved = Přihlášení ke službě { $service } se nepodařilo uložit, takže se synchronizační složka nezměnila.
settings-sync-password-not-saved = Heslo se nepodařilo uložit, takže se synchronizační složka nezměnila.
settings-sync-connect-nextcloud-title = Připojit k Nextcloudu
settings-sync-connect-webdav-title = Připojit k serveru WebDAV
settings-sync-connecting = Připojování k { $where }…
settings-sync-browser-title-server = Vyberte složku na serveru { $host }
settings-sync-browser-title-cloud = Vyberte složku ve službě { $service }
settings-sync-browser-loading = Načítání…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Připravuje se vaše úložiště { $service }…
settings-sync-browser-empty = Žádné složky
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Zatím žádné složky. { -brand-short-name } vidí jen složky, které na vašem Disku Google vytvoří.
settings-sync-browser-creating = Vytváření složky „{ $name }“…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Obnovit ze zálohy
settings-sync-restore-body = Vložte záložní klíč. { -brand-short-name } ho ověří proti složce { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Záložní klíč
settings-sync-restore-invalid = Záložní klíč má 52 písmen a číslic.
settings-sync-restore-confirm = Obnovit
settings-sync-restore-checking = Ověřování záložního klíče…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Obnovit data z doby před aktualizací?
settings-sync-restore-update-body = { -brand-short-name } se restartuje s daty synchronizace, která toto zařízení mělo před aktualizací. Změny, které jste na tomto zařízení od aktualizace udělali, včetně zavřených panelů, se ztratí, pokud je nesynchronizovalo jiné zařízení se stejnou aktualizací.
settings-sync-restore-update-confirm = Obnovit a restartovat
settings-sync-restore-update-no-restart-title = { -brand-short-name } se teď nemůže restartovat
settings-sync-restore-update-no-restart-body = Vaše data synchronizace z doby před aktualizací nebyla obnovena.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Synchronizace: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Jen na tomto zařízení

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Vaše Workspacy se mohou synchronizovat přímo s vašimi ostatními zařízeními, takže změny dorazí během pár sekund, pokud jsou zařízení ve stejné síti nebo v soukromé síti, jako je Tailscale. { -brand-short-name } dál synchronizuje i přes synchronizační složku.
settings-sync-crosslink-switch = Zapnout Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync musí být zapnutý na každém zařízení.
settings-sync-places-switch = Pokračovat tam, kde jste skončili
settings-sync-places-switch-description = Když přejdete na panel, který jste četli na jiném zařízení, stránka se posune tam, kde jste skončili.
settings-sync-devices-heading = Vaše zařízení
settings-sync-devices-description = Tato zařízení synchronizují vaše Workspacy. Na ostatních zařízeních se zobrazuje název, který tomuto zařízení zadáte.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Název tohoto zařízení
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Toto zařízení
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Připojeno přímo
settings-sync-devices-none = S tímto zařízením se zatím nesynchronizuje žádné jiné zařízení.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Toto zařízení

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } zobrazí kód, který zadáte na novém zařízení. Obě zařízení se musí synchronizovat se složkou { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Na novém zařízení přejděte do Nastavení › Synchronizace a zařízení, zvolte Zadat kód… a zadejte tento kód.
settings-sync-offer-making = Vytváření kódu…
settings-sync-offer-ready = Kód platí hodinu.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Platnost vyprší za { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Platnost kódu vypršela. Pro nový kód znovu zvolte Přidat zařízení…
settings-sync-offer-used = Nové zařízení kód použilo.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Zkopírováno
settings-sync-offer-not-copied = Kód se nepodařilo zkopírovat. Kód je vybraný.
settings-sync-offer-not-withdrawn = Kód se nepodařilo zrušit. Jeho platnost vyprší do hodiny.
settings-sync-offer-folder-gone = { -brand-short-name } nemůže najít synchronizační složku.
settings-sync-offer-folder-unreachable = Synchronizační složka je pro aplikaci { -brand-short-name } nedostupná.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Zadat kód
settings-sync-claim-body = Na zařízení, které se právě synchronizuje s tímto umístěním, přejděte do Nastavení › Synchronizace a zařízení › Přidat zařízení. Obě zařízení se musí synchronizovat se složkou { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Kód
settings-sync-claim-invalid = Kód má 12 písmen a číslic, například K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Zadat kód
settings-sync-claim-looking = Hledání kódu…
settings-sync-claim-joining = Připojování…
settings-sync-claim-no-match = Kód nefungoval. Zkontrolujte kód, nebo si nechte vytvořit nový.
settings-sync-claim-unreadable = { -brand-short-name } nemůže číst synchronizační složku.
settings-sync-claim-folder-gone = { -brand-short-name } nemůže najít složku { $folder }. Pokud je složka { $folder } na disku, připojte ho.
settings-sync-claim-folder-unreachable = Složka { $folder } je nedostupná. { -brand-short-name } bude kód hledat dál, dokud složka { $folder } nebude dostupná.
settings-sync-claim-waiting = Kód se ve složce { $folder } zatím nenašel. Může trvat pár minut, než se kód do složky { $folder } dostane.
settings-sync-claim-found-key = Váš synchronizační klíč byl nalezen v synchronizační složce.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Synchronizujte rychleji s Crosslink Sync
settings-sync-direct-offer-body = Vaše Workspacy se mohou synchronizovat přímo s vašimi ostatními zařízeními ve stejné síti, takže změny dorazí během pár sekund. Spojení je zabezpečené a šifrované.
settings-sync-direct-offer-turn-on = Zapnout
settings-sync-direct-offer-not-now = Teď ne

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Posunuto tam, kde jste skončili na zařízení { $device }
       *[near] Posunuto poblíž místa, kde jste skončili na zařízení { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Posunuto tam, kde jste skončili na jiném zařízení
       *[near] Posunuto poblíž místa, kde jste skončili na jiném zařízení
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Vrátit zpět

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Přesunuli jste { -brand-short-name } na toto zařízení?
settings-sync-moved-body = Aplikace { -brand-short-name } byla naposledy použita na jiném zařízení. Pokud jste ji na toto zařízení přesunuli, bude dál synchronizovat jako zařízení, ze kterého jste ji přesunuli. Pokud budete dál používat obě zařízení, bude toto zařízení synchronizovat jako nové.
settings-sync-moved-same-device = Stejné zařízení
settings-sync-moved-new-device = Nové zařízení

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Přístup agentů přes Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Synchronizace
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Složka na tomto zařízení…
settings-sync-choose-smb = Složka na serveru SMB…
settings-sync-choose-webdav = Složka na serveru WebDAV…
settings-sync-choose-nextcloud = Složka v Nextcloudu…
settings-sync-choose-dropbox = Složka v Dropboxu…
settings-sync-choose-onedrive = Složka ve OneDrivu…
settings-sync-choose-googledrive = Složka na Disku Google…
settings-sync-folder-label = Synchronizační složka
settings-sync-folder-change = Změnit…
settings-sync-backup-missing = Nemáte uloženou zálohu synchronizačního klíče.
settings-sync-backup-save = Uložit zálohu…
# The title of the dialog that lists the places.
settings-sync-location-title = Kde má { -brand-short-name } synchronizovat?
settings-sync-location-cancel = Zrušit

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Vyberte složku
settings-sync-browser-new-folder = Nová složka…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Název složky
settings-sync-browser-create = Vytvořit
settings-sync-browser-retry = Zkusit znovu
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Zpět
settings-sync-browser-cancel = Zrušit
settings-sync-browser-use = Použít tuto složku

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Připojit k serveru SMB
settings-sync-server-host = Adresa serveru
settings-sync-server-share = Sdílená složka
settings-sync-server-user = Uživatelské jméno
settings-sync-server-password = Heslo
settings-sync-server-cancel = Zrušit
settings-sync-server-connect = Připojit

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Vaše data synchronizace se přesunula do nového systému
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 synchronizuje vaše Workspacy novým způsobem a při aktualizaci se vaše data synchronizace přesunula do nového systému. Pokud něco vypadá špatně, zvolte Nápověda › Odeslat zpětnou vazbu… a dejte nám vědět. Pokud synchronizace přestala fungovat, můžete obnovit data synchronizace, která toto zařízení mělo před aktualizací.
settings-sync-before-update-restore = Obnovit data z doby před aktualizací…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Vaše zařízení
settings-sync-offer-open = Přidat zařízení…
settings-sync-offer-heading = Přidat zařízení
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Jednorázový kód
settings-sync-offer-copy = Kopírovat
settings-sync-offer-wait = Může trvat pár minut, než se kód dostane na nové zařízení. Nechte Nastavení otevřené, dokud se nové zařízení nezačne synchronizovat.
settings-sync-offer-warning = Kdokoli, kdo má kód a synchronizační složku, může číst a měnit vaše Workspacy.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Zrušit kód

## The Sync key card

settings-sync-key-heading = Synchronizační klíč
settings-sync-key-start-over = Začít znovu s novým synchronizačním klíčem…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Toto zařízení nemá klíčenku. { -brand-short-name } uchovává synchronizační klíč ve svém profilu.
