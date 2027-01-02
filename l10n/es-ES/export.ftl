# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Otro navegador
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (datos completos)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace sin título
export-untitled-group = Grupo sin título
# The title of the window that picks where to save the file.
export-pick-title = Exportar
# The names of the file, before its extension.
export-file-name = { -brand-short-name } para { $browser } { $day }
export-file-name-complete = Datos de { -brand-short-name } { $day }
export-failed = No se ha podido guardar el archivo. Pruebe en otro lugar.
export-saved = Guardado.
export-done = Hecho
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exportar a otro navegador
export-lede = Cada Workspace se convierte en una carpeta de marcadores, y los Favoritos van a la barra de favoritos del nuevo navegador.
export-targets-label = El navegador al que se cambia
export-choices-label = Qué exportar
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favoritos
export-history = Historial
# Shown when export-target-complete is chosen.
export-complete-note = El archivo contiene todo lo que { -brand-short-name } guarda en este dispositivo, descifrado como JSON sin formato: Workspaces, Favoritos, historial y ajustes. El archivo no incluye ninguna clave.
export-cancel = Cancelar
# The button that picks where to save the file.
export-confirm = Exportar…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = En Chrome, elija Marcadores y listas › Importar marcadores y configuración, después Archivo HTML de marcadores, y seleccione este archivo.
export-notice-edge = En Edge, abra Configuración › Perfiles › Importar datos del explorador, elija Archivo HTML de favoritos o marcadores, y seleccione este archivo.
export-notice-edge-open = Para abrir un Workspace como grupo de pestañas, haga clic con el botón derecho en la carpeta del Workspace y elija Abrir todo en un nuevo grupo de pestañas. Para convertir el Workspace en un área de trabajo de Edge, abra la carpeta en una ventana nueva y elija Crear área de trabajo.
export-notice-brave = En Brave, elija Marcadores › Importar marcadores y configuración, después Archivo HTML de marcadores, y seleccione este archivo.
export-notice-vivaldi = En Vivaldi, elija Archivo › Importar desde aplicaciones o archivos, después Archivo HTML de marcadores, y seleccione este archivo.
export-notice-opera = En Opera, abra Configuración › Importar marcadores y configuración, elija Archivo HTML de marcadores, y seleccione este archivo.
export-notice-arc = Arc solo importa desde otro navegador, así que importe primero este archivo en Chrome: Marcadores y listas › Importar marcadores y configuración › Archivo HTML de marcadores. Después, importe desde Chrome en Arc.
export-notice-dia = Dia solo importa desde otro navegador, así que importe primero este archivo en Chrome: Marcadores y listas › Importar marcadores y configuración › Archivo HTML de marcadores. Después, importe desde Chrome en Dia.
export-notice-firefox = En Firefox, abra Ajustes › General › Importar datos, elija Marcadores de archivo HTML, y seleccione este archivo.
export-notice-zen = En Zen, abra Ajustes › General › Importar datos, elija Marcadores de archivo HTML, y seleccione este archivo.
export-notice-safari = En Safari, elija Archivo › Importar datos de navegación desde archivo o carpeta, y seleccione este archivo.
export-notice-safari-open = Para abrir un Workspace como grupo de pestañas, haga clic con la tecla Control pulsada en la carpeta del Workspace y elija Abrir en un grupo de pestañas nuevo.
export-notice-other = Importe este archivo desde los ajustes de marcadores de su navegador, donde ofrezca un archivo HTML de marcadores.
export-notice-other-open = Cada Workspace es una carpeta, con sus grupos como carpetas dentro.
export-notice-complete = Este archivo contiene todo lo que { -brand-short-name } guarda, como JSON sin formato, con un README que lo describe.
export-notice-complete-keep = Este archivo no está cifrado, así que guárdelo donde solo usted pueda acceder.
# For Chrome and Brave.
export-notice-open-tab-group = Para abrir un Workspace como grupo de pestañas, haga clic con el botón derecho en la carpeta del Workspace y elija Abrir todos en un grupo de pestañas nuevo.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Cada Workspace es una carpeta con sus pestañas. Abra una carpeta para recuperar las pestañas.
# For Arc and Dia.
export-notice-arrives-as-folder = Cada Workspace llega como una carpeta con sus pestañas.
# For Firefox and Zen.
export-notice-firefox-places = Los Favoritos van a la barra de herramientas de marcadores, y cada Workspace es una carpeta dentro de Otros marcadores.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Hoy a las { $time }
backup-when-yesterday = Ayer a las { $time }
backup-when-day = { $day } a las { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, al abrirse { -brand-short-name }
backup-label-before-delete = { $when }, antes de que eliminara un grupo o un Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } pestaña
       *[other] { $tabs } pestañas
    }
backup-none-title = { -brand-short-name } no tiene copias de seguridad que restaurar
backup-none-body = { -brand-short-name } hace una copia de seguridad de sus Workspaces una vez al día.
backup-ok = Aceptar
backup-restore-title = ¿Restaurar sus Workspaces?
backup-restore-body = Sustituye sus Workspaces por la copia de seguridad seleccionada en todos los dispositivos. Antes, { -brand-short-name } hará una copia de seguridad de sus Workspaces actuales para que pueda deshacer el cambio.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } se reinicia con los Workspaces de la copia de seguridad que elija.
# The label of the list of backups.
backup-choices-label = Copia de seguridad de
backup-restore = Restaurar
backup-failed-title = { -brand-short-name } no ha podido restaurar la copia de seguridad
backup-failed-body = Sus Workspaces no han cambiado.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Huella digital { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Guardar su clave de sincronización
# The name of the saved file, before its extension.
backup-key-file-name = Clave de sincronización de { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Clave de sincronización de { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = La clave de sincronización desbloquea sus Workspaces sincronizados de { -brand-short-name }. Solo sus dispositivos tienen la clave de sincronización. Guarde la clave de sincronización en una nota segura de un gestor de contraseñas. No guarde nunca la clave de sincronización en la carpeta de sincronización. Si pierde todos sus dispositivos, configure { -brand-short-name } en un dispositivo nuevo. Elija “Uso { -brand-short-name } en otro dispositivo”, después la carpeta de sincronización y después “Restaurar desde una copia de seguridad”. Pegue el código de arriba.
backup-key-save-failed = { -brand-short-name } no ha podido guardar la clave de sincronización en el lugar elegido. Elija otro lugar o copie la clave de sincronización.
# Shown on the Copy button once the key is copied.
backup-key-copied = Copiado
backup-key-copied-status = { -brand-short-name } ha copiado la clave de sincronización. Pegue la clave de sincronización en una nota segura de un gestor de contraseñas.
backup-key-refused = { -brand-short-name } no puede guardar la clave de sincronización en la carpeta de sincronización. Cualquiera que pueda abrir la carpeta de sincronización podría leer sus Workspaces con la clave. Elija otro lugar.
backup-key-warned = { -brand-short-name } ha guardado la clave de sincronización. El archivo está en la misma cuenta en la nube que la carpeta de sincronización. Cualquiera que entre en la cuenta en la nube podría leer sus Workspaces. Un gestor de contraseñas es un lugar más seguro para la clave de sincronización.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Haga una copia de su clave de sincronización
backup-key-body = La clave de sincronización desbloquea sus Workspaces sincronizados. Solo sus dispositivos tienen la clave de sincronización. Guarde una copia en un lugar seguro.
# The button that copies the sync key.
backup-key-copy = Copiar
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Guarde la clave de sincronización en un gestor de contraseñas
backup-key-step-copy = Pulse Copiar.
backup-key-step-note = En 1Password, Bitwarden, Contraseñas de Apple u otro gestor de contraseñas, cree una nota segura llamada “Clave de sincronización de { -brand-short-name }”. Pegue el código en la nota.
backup-key-step-restore = Si pierde todos sus dispositivos, configure { -brand-short-name } en un dispositivo nuevo. Elija la carpeta de sincronización y después “Restaurar desde una copia de seguridad”.
backup-key-other-ways = También puede guardar la clave de sincronización en un archivo o imprimirla. No guarde nunca la clave de sincronización en la carpeta de sincronización.
backup-key-print = Imprimir…
backup-key-save = Guardar en un archivo…
backup-key-done = Hecho
