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
export-failed = No se pudo guardar el archivo. Prueba con otro lugar.
export-saved = Guardado.
export-done = Listo
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exportar a otro navegador
export-lede = Cada Workspace se convierte en una carpeta de marcadores, y los Favoritos van a la barra de favoritos del nuevo navegador.
export-targets-label = El navegador al que te cambias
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

export-notice-chrome = En Chrome, elige Favoritos y listas › Importar favoritos y configuración, luego Archivo HTML de favoritos, y selecciona este archivo.
export-notice-edge = En Edge, abre Configuración › Perfiles › Importar datos del explorador, elige Archivo HTML de favoritos o marcadores, y selecciona este archivo.
export-notice-edge-open = Para abrir un Workspace como grupo de pestañas, haz clic derecho en la carpeta del Workspace y elige Abrir todo en un nuevo grupo de pestañas. Para convertir el Workspace en un área de trabajo de Edge, abre la carpeta en una ventana nueva y elige Crear área de trabajo.
export-notice-brave = En Brave, elige Marcadores › Importar marcadores y configuración, luego Archivo HTML de marcadores, y selecciona este archivo.
export-notice-vivaldi = En Vivaldi, elige Archivo › Importar desde aplicaciones o archivos, luego Archivo HTML de marcadores, y selecciona este archivo.
export-notice-opera = En Opera, abre Configuración › Importar marcadores y configuración, elige Archivo HTML de marcadores, y selecciona este archivo.
export-notice-arc = Arc solo importa desde otro navegador, así que primero importa este archivo en Chrome: Favoritos y listas › Importar favoritos y configuración › Archivo HTML de favoritos. Después, importa desde Chrome en Arc.
export-notice-dia = Dia solo importa desde otro navegador, así que primero importa este archivo en Chrome: Favoritos y listas › Importar favoritos y configuración › Archivo HTML de favoritos. Después, importa desde Chrome en Dia.
export-notice-firefox = En Firefox, abre Ajustes › General › Importar datos, elige Marcadores desde archivo HTML, y selecciona este archivo.
export-notice-zen = En Zen, abre Ajustes › General › Importar datos, elige Marcadores desde archivo HTML, y selecciona este archivo.
export-notice-safari = En Safari, elige Archivo › Importar datos de navegación desde archivo o carpeta, y selecciona este archivo.
export-notice-safari-open = Para abrir un Workspace como grupo de pestañas, haz Control-clic en la carpeta del Workspace y elige Abrir en nuevo grupo de pestañas.
export-notice-other = Importa este archivo desde los ajustes de marcadores de tu navegador, donde ofrezca un archivo HTML de marcadores.
export-notice-other-open = Cada Workspace es una carpeta, con sus grupos como carpetas adentro.
export-notice-complete = Este archivo contiene todo lo que { -brand-short-name } guarda, como JSON sin formato, con un README que lo describe.
export-notice-complete-keep = Este archivo no está cifrado, así que guárdalo donde solo tú puedas llegar.
# For Chrome and Brave.
export-notice-open-tab-group = Para abrir un Workspace como grupo de pestañas, haz clic derecho en la carpeta del Workspace y elige Abrir todo en un nuevo grupo de pestañas.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Cada Workspace es una carpeta con sus pestañas. Abre una carpeta para recuperar las pestañas.
# For Arc and Dia.
export-notice-arrives-as-folder = Cada Workspace llega como una carpeta con sus pestañas.
# For Firefox and Zen.
export-notice-firefox-places = Los Favoritos quedan en la barra de herramientas de marcadores, y cada Workspace es una carpeta dentro de Otros marcadores.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Hoy, { $time }
backup-when-yesterday = Ayer, { $time }
backup-when-day = { $day }, { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, cuando se abrió { -brand-short-name }
backup-label-before-delete = { $when }, antes de que eliminaras un grupo o un Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } pestaña
       *[other] { $tabs } pestañas
    }
backup-none-title = { -brand-short-name } no tiene copias de seguridad para restaurar
backup-none-body = { -brand-short-name } respalda tus Workspaces una vez al día.
backup-ok = Aceptar
backup-restore-title = ¿Restaurar tus Workspaces?
backup-restore-body = Reemplaza tus Workspaces con la copia de seguridad seleccionada en todos los dispositivos. Antes, { -brand-short-name } creará una copia de seguridad de tus Workspaces actuales para que puedas deshacer el cambio.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } se reinicia con los Workspaces de la copia de seguridad que elijas.
# The label of the list of backups.
backup-choices-label = Copia de seguridad de
backup-restore = Restaurar
backup-failed-title = { -brand-short-name } no pudo restaurar la copia de seguridad
backup-failed-body = Tus Workspaces no cambiaron.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Huella digital { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Guarda tu clave de sincronización
# The name of the saved file, before its extension.
backup-key-file-name = Clave de sincronización de { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Clave de sincronización de { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = La clave de sincronización desbloquea tus Workspaces sincronizados de { -brand-short-name }. Solo tus dispositivos tienen la clave de sincronización. Guarda la clave de sincronización en una nota segura de un administrador de contraseñas. Nunca guardes la clave de sincronización en la carpeta de sincronización. Si pierdes todos tus dispositivos, configura { -brand-short-name } en un dispositivo nuevo. Elige “Uso { -brand-short-name } en otro dispositivo”, luego la carpeta de sincronización y después “Restaurar desde una copia de seguridad”. Pega el código de arriba.
backup-key-save-failed = { -brand-short-name } no pudo guardar la clave de sincronización en el lugar elegido. Elige otro lugar, o copia la clave de sincronización.
# Shown on the Copy button once the key is copied.
backup-key-copied = Copiado
backup-key-copied-status = { -brand-short-name } copió la clave de sincronización. Pega la clave de sincronización en una nota segura de un administrador de contraseñas.
backup-key-refused = { -brand-short-name } no puede guardar la clave de sincronización en la carpeta de sincronización. Cualquier persona que pueda abrir la carpeta de sincronización podría leer tus Workspaces con la clave. Elige otro lugar.
backup-key-warned = { -brand-short-name } guardó la clave de sincronización. El archivo está en la misma cuenta de nube que la carpeta de sincronización. Cualquier persona que entre a la cuenta de nube podría leer tus Workspaces. Un administrador de contraseñas es un lugar más seguro para la clave de sincronización.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Respalda tu clave de sincronización
backup-key-body = La clave de sincronización desbloquea tus Workspaces sincronizados. Solo tus dispositivos tienen la clave de sincronización. Guarda una copia en un lugar seguro.
# The button that copies the sync key.
backup-key-copy = Copiar
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Guarda la clave de sincronización en un administrador de contraseñas
backup-key-step-copy = Presiona Copiar.
backup-key-step-note = En 1Password, Bitwarden, Contraseñas de Apple u otro administrador de contraseñas, crea una nota segura llamada “Clave de sincronización de { -brand-short-name }”. Pega el código en la nota.
backup-key-step-restore = Si pierdes todos tus dispositivos, configura { -brand-short-name } en un dispositivo nuevo. Elige la carpeta de sincronización y luego “Restaurar desde una copia de seguridad”.
backup-key-other-ways = También puedes guardar la clave de sincronización en un archivo o imprimirla. Nunca guardes la clave de sincronización en la carpeta de sincronización.
backup-key-print = Imprimir…
backup-key-save = Guardar en un archivo…
backup-key-done = Listo
