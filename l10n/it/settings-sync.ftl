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
        [macosx] Mostra nel Finder
        [win] Mostra in Esplora file
       *[other] Mostra in File
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Interrompi sincronizzazione
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Scegli una cartella di sincronizzazione
settings-sync-folder-not-changed = { -brand-short-name } non è riuscito a cambiare la cartella di sincronizzazione.
settings-sync-folder-not-opened = { -brand-short-name } non è riuscito ad aprire la cartella.
settings-sync-sync-failed = { -brand-short-name } non è riuscito a sincronizzare.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Questo dispositivo ha una nuova chiave di sincronizzazione. Aggiungi di nuovo ciascuno degli altri dispositivi.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Aggiungi un dispositivo…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } non è riuscito ad accedere a { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } non è riuscito a salvare l’accesso a { $service }, quindi la cartella di sincronizzazione non è cambiata.
settings-sync-password-not-saved = { -brand-short-name } non è riuscito a salvare la password, quindi la cartella di sincronizzazione non è cambiata.
settings-sync-connect-nextcloud-title = Connetti a Nextcloud
settings-sync-connect-webdav-title = Connetti a un server WebDAV
settings-sync-connecting = Connessione a { $where }…
settings-sync-browser-title-server = Scegli una cartella su { $host }
settings-sync-browser-title-cloud = Scegli una cartella di { $service }
settings-sync-browser-loading = Caricamento in corso…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Configurazione di { $service }…
settings-sync-browser-empty = Nessuna cartella
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Ancora nessuna cartella. { -brand-short-name } può vedere solo le cartelle che crea nel tuo Google Drive.
settings-sync-browser-creating = Creazione di “{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Ripristina da un backup
settings-sync-restore-body = Incolla la chiave di backup. { -brand-short-name } confronta la chiave di backup con { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Chiave di backup
settings-sync-restore-invalid = Una chiave di backup ha 52 lettere e numeri.
settings-sync-restore-confirm = Ripristina
settings-sync-restore-checking = Verifica della chiave di backup…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Ripristinare i dati precedenti all’aggiornamento?
settings-sync-restore-update-body = { -brand-short-name } si riavvia con i dati di sincronizzazione che questo dispositivo aveva prima dell’aggiornamento. Le modifiche fatte su questo dispositivo dopo l’aggiornamento, schede chiuse comprese, vanno perse, a meno che un altro dispositivo con questo aggiornamento non le abbia sincronizzate.
settings-sync-restore-update-confirm = Ripristina e riavvia
settings-sync-restore-update-no-restart-title = { -brand-short-name } non può riavviarsi in questo momento
settings-sync-restore-update-no-restart-body = I dati di sincronizzazione precedenti all’aggiornamento non sono stati ripristinati.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Sincronizzazione: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Solo su questo dispositivo

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = I tuoi Workspace possono sincronizzarsi direttamente con gli altri tuoi dispositivi: le modifiche arrivano in pochi secondi sulla stessa rete o su una rete privata come Tailscale. { -brand-short-name } continua a sincronizzare anche attraverso la cartella di sincronizzazione.
settings-sync-crosslink-switch = Attiva Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync deve essere attivo su ogni dispositivo.
settings-sync-places-switch = Riprendi da dove eri rimasto
settings-sync-places-switch-description = Quando apri una scheda che hai continuato a leggere su un altro dispositivo, la pagina scorre fino al punto in cui eri rimasto.
settings-sync-devices-heading = I tuoi dispositivi
settings-sync-devices-description = Questi dispositivi stanno sincronizzando i tuoi Workspace. Gli altri tuoi dispositivi mostrano il nome che digiti per questo dispositivo.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Nome di questo dispositivo
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Questo dispositivo
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Connesso direttamente
settings-sync-devices-none = Nessun altro dispositivo sta ancora sincronizzando con questo dispositivo.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Questo dispositivo

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } mostra un codice da digitare sul nuovo dispositivo. Entrambi i dispositivi devono sincronizzare con { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Sul nuovo dispositivo, vai in Impostazioni › Sincronizzazione e dispositivi, scegli Inserisci codice… e digita questo codice.
settings-sync-offer-making = Creazione del codice…
settings-sync-offer-ready = Il codice funziona per un’ora.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Scade tra { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Il codice è scaduto. Per un nuovo codice, seleziona di nuovo Aggiungi un dispositivo…
settings-sync-offer-used = Il nuovo dispositivo ha usato il codice.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Copiato
settings-sync-offer-not-copied = { -brand-short-name } non è riuscito a copiare il codice. Il codice è selezionato.
settings-sync-offer-not-withdrawn = { -brand-short-name } non è riuscito ad annullare il codice. Il codice scade entro un’ora.
settings-sync-offer-folder-gone = { -brand-short-name } non trova la cartella di sincronizzazione.
settings-sync-offer-folder-unreachable = { -brand-short-name } non riesce a raggiungere la cartella di sincronizzazione.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Inserisci codice
settings-sync-claim-body = Su un dispositivo che in questo momento sta sincronizzando con questa posizione, vai in Impostazioni › Sincronizzazione e dispositivi › Aggiungi un dispositivo. Entrambi i dispositivi devono sincronizzare con { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Codice
settings-sync-claim-invalid = Un codice ha 12 lettere e numeri, come K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Inserisci codice
settings-sync-claim-looking = Ricerca del codice…
settings-sync-claim-joining = Collegamento in corso…
settings-sync-claim-no-match = Il codice non ha funzionato. Controlla il codice, oppure richiedine uno nuovo.
settings-sync-claim-unreadable = { -brand-short-name } non riesce a leggere la cartella di sincronizzazione.
settings-sync-claim-folder-gone = { -brand-short-name } non trova { $folder }. Se { $folder } si trova su un’unità, collega l’unità.
settings-sync-claim-folder-unreachable = { -brand-short-name } non riesce a raggiungere { $folder }. { -brand-short-name } continua a cercare il codice finché { $folder } non è raggiungibile.
settings-sync-claim-waiting = { -brand-short-name } non ha ancora trovato il codice in { $folder }. Il codice può impiegare alcuni minuti per arrivare in { $folder }.
settings-sync-claim-found-key = { -brand-short-name } ha trovato la tua chiave di sincronizzazione nella cartella di sincronizzazione.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Sincronizza più velocemente con Crosslink Sync
settings-sync-direct-offer-body = I tuoi Workspace possono sincronizzarsi direttamente con gli altri tuoi dispositivi sulla stessa rete, così le modifiche arrivano in pochi secondi. La connessione è sicura e crittografata.
settings-sync-direct-offer-turn-on = Attiva
settings-sync-direct-offer-not-now = Non adesso

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Pagina portata al punto in cui eri rimasto su { $device }
       *[near] Pagina portata vicino al punto in cui eri rimasto su { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Pagina portata al punto in cui eri rimasto sull’altro tuo dispositivo
       *[near] Pagina portata vicino al punto in cui eri rimasto sull’altro tuo dispositivo
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Torna indietro

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Hai spostato { -brand-short-name } su questo dispositivo?
settings-sync-moved-body = { -brand-short-name } è stato usato l’ultima volta su un altro dispositivo. Se hai spostato { -brand-short-name } su questo dispositivo, { -brand-short-name } continua a sincronizzare come il dispositivo da cui lo hai spostato. Se continuerai a usare entrambi i dispositivi, { -brand-short-name } sincronizza questo dispositivo come un nuovo dispositivo.
settings-sync-moved-same-device = Stesso dispositivo
settings-sync-moved-new-device = Nuovo dispositivo

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Accesso degli agenti tramite Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Sincronizzazione
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Una cartella su questo dispositivo…
settings-sync-choose-smb = Una cartella su un server SMB…
settings-sync-choose-webdav = Una cartella su un server WebDAV…
settings-sync-choose-nextcloud = Una cartella in Nextcloud…
settings-sync-choose-dropbox = Una cartella in Dropbox…
settings-sync-choose-onedrive = Una cartella in OneDrive…
settings-sync-choose-googledrive = Una cartella in Google Drive…
settings-sync-folder-label = Cartella di sincronizzazione
settings-sync-folder-change = Cambia…
settings-sync-backup-missing = Non hai salvato una copia di backup della chiave di sincronizzazione.
settings-sync-backup-save = Salva una copia di backup…
# The title of the dialog that lists the places.
settings-sync-location-title = Dove deve sincronizzare { -brand-short-name }?
settings-sync-location-cancel = Annulla

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Scegli una cartella
settings-sync-browser-new-folder = Nuova cartella…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Nome della cartella
settings-sync-browser-create = Crea
settings-sync-browser-retry = Riprova
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Indietro
settings-sync-browser-cancel = Annulla
settings-sync-browser-use = Usa questa cartella

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Connetti a un server SMB
settings-sync-server-host = Indirizzo del server
settings-sync-server-share = Condivisione
settings-sync-server-user = Nome utente
settings-sync-server-password = Password
settings-sync-server-cancel = Annulla
settings-sync-server-connect = Connetti

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = I tuoi dati di sincronizzazione sono passati a un nuovo sistema
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 sincronizza i tuoi Workspace in un modo nuovo e, quando hai aggiornato, ha spostato i dati di sincronizzazione nel nuovo sistema. Se qualcosa non ti sembra a posto, scegli Aiuto › Invia feedback… e faccelo sapere. Se la sincronizzazione ha smesso di funzionare, puoi ripristinare i dati di sincronizzazione che questo dispositivo aveva prima dell’aggiornamento.
settings-sync-before-update-restore = Ripristina i dati precedenti all’aggiornamento…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = I tuoi dispositivi
settings-sync-offer-open = Aggiungi un dispositivo…
settings-sync-offer-heading = Aggiungi un dispositivo
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Codice monouso
settings-sync-offer-copy = Copia
settings-sync-offer-wait = Il codice può impiegare alcuni minuti per arrivare al nuovo dispositivo. Tieni aperte le Impostazioni finché il nuovo dispositivo non sta sincronizzando.
settings-sync-offer-warning = Chiunque abbia il codice e la cartella di sincronizzazione può leggere e modificare i tuoi Workspace.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Annulla codice

## The Sync key card

settings-sync-key-heading = Chiave di sincronizzazione
settings-sync-key-start-over = Ricomincia con una nuova chiave di sincronizzazione…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Questo dispositivo non ha un portachiavi. { -brand-short-name } conserva la chiave di sincronizzazione nel profilo di { -brand-short-name }.
