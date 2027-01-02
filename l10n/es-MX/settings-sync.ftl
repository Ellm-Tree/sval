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
        [macosx] Mostrar en Finder
        [win] Mostrar en el Explorador de archivos
       *[other] Mostrar en Archivos
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Dejar de sincronizar
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Elige una carpeta de sincronización
settings-sync-folder-not-changed = { -brand-short-name } no pudo cambiar la carpeta de sincronización.
settings-sync-folder-not-opened = { -brand-short-name } no pudo abrir la carpeta.
settings-sync-sync-failed = { -brand-short-name } no pudo sincronizar.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Este dispositivo tiene una nueva clave de sincronización. Vuelve a agregar cada uno de tus otros dispositivos.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Agregar un dispositivo…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } no pudo iniciar sesión en { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } no pudo guardar el inicio de sesión de { $service }, así que la carpeta de sincronización no cambió.
settings-sync-password-not-saved = { -brand-short-name } no pudo guardar la contraseña, así que la carpeta de sincronización no cambió.
settings-sync-connect-nextcloud-title = Conectar a Nextcloud
settings-sync-connect-webdav-title = Conectar a un servidor WebDAV
settings-sync-connecting = Conectando a { $where }…
settings-sync-browser-title-server = Elige una carpeta en { $host }
settings-sync-browser-title-cloud = Elige una carpeta de { $service }
settings-sync-browser-loading = Cargando…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Preparando tu { $service }…
settings-sync-browser-empty = No hay carpetas
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Aún no hay carpetas. { -brand-short-name } solo puede ver las carpetas que crea en tu Google Drive.
settings-sync-browser-creating = Creando “{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Restaurar desde una copia de seguridad
settings-sync-restore-body = Pega la clave de respaldo. { -brand-short-name } compara la clave de respaldo con { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Clave de respaldo
settings-sync-restore-invalid = Una clave de respaldo tiene 52 letras y números.
settings-sync-restore-confirm = Restaurar
settings-sync-restore-checking = Revisando la clave de respaldo…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = ¿Restaurar los datos anteriores a la actualización?
settings-sync-restore-update-body = { -brand-short-name } se reinicia con los datos de sincronización que este dispositivo tenía antes de la actualización. Los cambios que hiciste en este dispositivo desde la actualización, incluidas las pestañas cerradas, se pierden a menos que otro dispositivo con esta actualización los haya sincronizado.
settings-sync-restore-update-confirm = Restaurar y reiniciar
settings-sync-restore-update-no-restart-title = { -brand-short-name } no puede reiniciarse en este momento
settings-sync-restore-update-no-restart-body = Tus datos de sincronización anteriores a la actualización no se restauraron.
settings-sync-restore-update-no-restart-ok = Aceptar

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Sincronización: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Solo en este dispositivo

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Tus Workspaces pueden sincronizarse directamente con tus otros dispositivos, así que los cambios llegan en unos segundos dentro de la misma red o de una red privada como Tailscale. { -brand-short-name } también sigue sincronizando a través de la carpeta de sincronización.
settings-sync-crosslink-switch = Activar Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync debe estar activado en cada dispositivo.
settings-sync-places-switch = Continuar donde te quedaste
settings-sync-places-switch-description = Cuando vas a una pestaña que seguiste leyendo en otro dispositivo, la página se desplaza hasta donde te quedaste.
settings-sync-devices-heading = Tus dispositivos
settings-sync-devices-description = Estos dispositivos están sincronizando tus Workspaces. Tus otros dispositivos muestran el nombre que escribas para este dispositivo.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Nombre de este dispositivo
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Este dispositivo
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Conectado directamente
settings-sync-devices-none = Aún no hay otro dispositivo sincronizando con este dispositivo.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Este dispositivo

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } muestra un código para escribir en el dispositivo nuevo. Los dos dispositivos deben sincronizar con { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = En el dispositivo nuevo, ve a Ajustes › Sincronización y dispositivos, elige Ingresar código… y escribe este código.
settings-sync-offer-making = Creando el código…
settings-sync-offer-ready = El código funciona durante una hora.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Vence en { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = El código venció. Para obtener un código nuevo, selecciona Agregar un dispositivo… otra vez.
settings-sync-offer-used = El dispositivo nuevo usó el código.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Copiado
settings-sync-offer-not-copied = { -brand-short-name } no pudo copiar el código. El código está seleccionado.
settings-sync-offer-not-withdrawn = { -brand-short-name } no pudo cancelar el código. El código vence en menos de una hora.
settings-sync-offer-folder-gone = { -brand-short-name } no encuentra la carpeta de sincronización.
settings-sync-offer-folder-unreachable = { -brand-short-name } no puede acceder a la carpeta de sincronización.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Ingresar código
settings-sync-claim-body = En un dispositivo que esté sincronizando con esta ubicación, ve a Ajustes › Sincronización y dispositivos › Agregar un dispositivo. Los dos dispositivos deben sincronizar con { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Código
settings-sync-claim-invalid = Un código tiene 12 letras y números, como K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Ingresar código
settings-sync-claim-looking = Buscando el código…
settings-sync-claim-joining = Uniéndose…
settings-sync-claim-no-match = El código no funcionó. Revisa el código, u obtén uno nuevo.
settings-sync-claim-unreadable = { -brand-short-name } no puede leer la carpeta de sincronización.
settings-sync-claim-folder-gone = { -brand-short-name } no encuentra { $folder }. Si { $folder } está en una unidad, conecta la unidad.
settings-sync-claim-folder-unreachable = { -brand-short-name } no puede acceder a { $folder }. { -brand-short-name } sigue buscando el código hasta que se pueda acceder a { $folder }.
settings-sync-claim-waiting = { -brand-short-name } aún no encuentra el código en { $folder }. El código puede tardar unos minutos en llegar a { $folder }.
settings-sync-claim-found-key = { -brand-short-name } encontró tu clave de sincronización en la carpeta de sincronización.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Sincroniza más rápido con Crosslink Sync
settings-sync-direct-offer-body = Tus Workspaces pueden sincronizarse directamente con tus otros dispositivos en la misma red, así que los cambios llegan en unos segundos. La conexión es segura y está cifrada.
settings-sync-direct-offer-turn-on = Activar
settings-sync-direct-offer-not-now = Ahora no

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] La página se desplazó hasta donde te quedaste en { $device }
       *[near] La página se desplazó cerca de donde te quedaste en { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] La página se desplazó hasta donde te quedaste en tu otro dispositivo
       *[near] La página se desplazó cerca de donde te quedaste en tu otro dispositivo
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Regresar

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = ¿Moviste { -brand-short-name } a este dispositivo?
settings-sync-moved-body = { -brand-short-name } se usó por última vez en otro dispositivo. Si moviste { -brand-short-name } a este dispositivo, { -brand-short-name } sigue sincronizando como el dispositivo del que lo moviste. Si vas a seguir usando los dos dispositivos, { -brand-short-name } sincroniza este dispositivo como un dispositivo nuevo.
settings-sync-moved-same-device = El mismo dispositivo
settings-sync-moved-new-device = Dispositivo nuevo

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Acceso de agentes a través de Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Sincronización
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Una carpeta en este dispositivo…
settings-sync-choose-smb = Una carpeta en un servidor SMB…
settings-sync-choose-webdav = Una carpeta en un servidor WebDAV…
settings-sync-choose-nextcloud = Una carpeta en Nextcloud…
settings-sync-choose-dropbox = Una carpeta en Dropbox…
settings-sync-choose-onedrive = Una carpeta en OneDrive…
settings-sync-choose-googledrive = Una carpeta en Google Drive…
settings-sync-folder-label = Carpeta de sincronización
settings-sync-folder-change = Cambiar…
settings-sync-backup-missing = No has guardado un respaldo de tu clave de sincronización.
settings-sync-backup-save = Guardar un respaldo…
# The title of the dialog that lists the places.
settings-sync-location-title = ¿Dónde debe sincronizar { -brand-short-name }?
settings-sync-location-cancel = Cancelar

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Elige una carpeta
settings-sync-browser-new-folder = Nueva carpeta…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Nombre de la carpeta
settings-sync-browser-create = Crear
settings-sync-browser-retry = Intentar de nuevo
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Atrás
settings-sync-browser-cancel = Cancelar
settings-sync-browser-use = Usar esta carpeta

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Conectar a un servidor SMB
settings-sync-server-host = Dirección del servidor
settings-sync-server-share = Recurso compartido
settings-sync-server-user = Nombre de usuario
settings-sync-server-password = Contraseña
settings-sync-server-cancel = Cancelar
settings-sync-server-connect = Conectar

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Tus datos de sincronización pasaron a un sistema nuevo
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 sincroniza tus Workspaces de una forma nueva, y pasó tus datos de sincronización al sistema nuevo cuando actualizaste. Si algo se ve mal, elige Ayuda › Enviar comentarios… y cuéntanos. Si la sincronización dejó de funcionar, puedes restaurar los datos de sincronización que este dispositivo tenía antes de actualizar.
settings-sync-before-update-restore = Restaurar los datos anteriores a la actualización…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Tus dispositivos
settings-sync-offer-open = Agregar un dispositivo…
settings-sync-offer-heading = Agregar un dispositivo
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Código de un solo uso
settings-sync-offer-copy = Copiar
settings-sync-offer-wait = El código puede tardar unos minutos en llegar al dispositivo nuevo. Mantén Ajustes abierto hasta que el dispositivo nuevo esté sincronizando.
settings-sync-offer-warning = Cualquier persona que tenga el código y la carpeta de sincronización puede leer y cambiar tus Workspaces.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Cancelar código

## The Sync key card

settings-sync-key-heading = Clave de sincronización
settings-sync-key-start-over = Empezar de nuevo con otra clave de sincronización…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Este dispositivo no tiene llavero. { -brand-short-name } guarda la clave de sincronización en el perfil de { -brand-short-name }.
