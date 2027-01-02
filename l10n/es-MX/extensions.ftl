# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Instalación desde sitios web
extensions-install-warn = Advertir cuando un sitio web intente instalar una extensión
extensions-updates-heading = Actualizaciones de extensiones
extensions-updates-wait = Días de espera antes de instalar actualizaciones de extensiones
extensions-updates-wait-description = La espera le da tiempo a Mozilla de desactivar una actualización dañina antes de que te llegue.
extensions-empty-title = Aún no hay extensiones
extensions-empty-body = Las extensiones que instales aparecen en esta lista.
extensions-themes-empty-title = Aún no hay temas
extensions-themes-empty-body = Los temas que instales aparecen en esta lista.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Instalar una extensión desde un archivo
# The kind of file that dialog lists.
extensions-file-picker-filter = Extensiones

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Eliminar
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Eliminar { $name }
extensions-other-add = Agregar
# The button while the extension is being added.
extensions-other-adding = Agregando…
# The accessible name of extensions-other-add.
extensions-other-add-label = Agregar { $name }
extensions-other-add-failed = { -brand-short-name } no pudo agregar { $name }. Revisa tu conexión a internet e inténtalo de nuevo.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = ¿Eliminar { $name }?
extensions-remove-body = { -brand-short-name } elimina { $name } y sus datos de este dispositivo.
extensions-remove-confirm = Eliminar
# The status line once the extension or theme is gone.
extensions-removed = Se eliminó { $name }.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Extensiones
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Ajustes
# The heading of the page's first card.
extensions-page-general-card = Extensión
extensions-page-run = Ejecutar esta extensión
extensions-page-private = Ejecutar en ventanas privadas
extensions-page-private-description = { $name } puede ver lo que haces en ventanas privadas
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Nunca
extensions-page-private-never-description = Esta extensión no puede ejecutarse en ventanas privadas
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Siempre
extensions-page-private-always-description = { $name } necesita ejecutarse en ventanas privadas
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Ejecutar en estos Workspaces
extensions-page-workspaces-description = { $name } puede leer y cambiar las páginas de tus pestañas solo en los Workspaces que actives
extensions-page-workspaces-all-on = Activar todos
extensions-page-workspaces-all-off = Desactivar todos
# The row that opens the extension's own settings.
extensions-page-options = Ajustes de la extensión
extensions-page-options-open = Abrir
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Ajustes de la extensión
extensions-page-options-show = Mostrar ajustes
extensions-page-options-private = { $name } no puede ejecutarse en ventanas privadas, así que los ajustes de la extensión solo aparecen cuando abres Ajustes en una ventana que no es privada.
extensions-page-remove = Eliminar { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Eliminar
extensions-page-remove-note = Al eliminar { $name } se borran la extensión y sus datos de este dispositivo.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Actualizar esta extensión automáticamente
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Actualización en espera
extensions-page-update-installs-on = La versión { $version } se instala el { $date }
extensions-page-update-failed = { -brand-short-name } no pudo instalar la actualización. Intenta de nuevo más tarde.
extensions-page-update-now = Actualizar ahora
extensions-page-check = Buscar una versión más nueva de esta extensión
extensions-page-check-now = Buscar ahora
extensions-page-check-checking = Buscando…
extensions-page-check-installed = { -brand-short-name } instaló la versión { $version }
extensions-page-check-none = La versión { $version } es la más nueva
extensions-page-check-failed = { -brand-short-name } no pudo buscar ni instalar una actualización. Intenta de nuevo más tarde.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Autor
extensions-page-fact-version = Versión
extensions-page-fact-updated = Última actualización
extensions-page-fact-homepage = Página de inicio

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Permisos
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Opcional
extensions-page-permissions-empty-title = Sin permisos
extensions-page-permissions-empty-body = { $name } no pide ningún permiso.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Sitios en los que se ejecuta { $name }
extensions-page-sites-every = Todos los sitios
extensions-page-sites-except = Todos los sitios excepto estos
extensions-page-sites-only = Solo estos sitios
extensions-page-sites-private-note = No puedes cambiar estos sitios en una ventana privada.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Quitar { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Un sitio en el que se ejecuta { $name }
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Un sitio en el que no se ejecuta { $name }
extensions-page-sites-add = Agregar
extensions-page-sites-invalid = Escribe un sitio como wikipedia.org, o pega una dirección.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Atajos de teclado de esta extensión
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Cambiar
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Ninguno
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Nuevo atajo para { $command }
extensions-shortcut-placeholder = Presiona el nuevo atajo
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } usa { $shortcut }
extensions-shortcut-used-by-extension = { $name } usa { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Mantén presionada ⌘, ⌥ o ⌃ mientras presionas la tecla
       *[other] Mantén presionada Ctrl o Alt mientras presionas la tecla
    }
extensions-shortcut-invalid = { -brand-short-name } no puede usar esa tecla en un atajo

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Ruta de navegación
# The round back button's tooltip and accessible name.
extensions-addons-back = Volver a Ajustes
# The link to Settings, beside the back button.
extensions-addons-crumb = Ajustes
extensions-addons-source = { -brand-short-name } usa el catálogo de complementos de Mozilla, así que buscar o instalar un complemento abre addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } no está disponible en este Workspace
extensions-off-on-site = { $name } está desactivada en { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = Es posible que { $name } no funcione como se espera en { -brand-short-name }. { $name } solo ve las pestañas del Workspace actual.
extensions-compat-remove = Eliminar
extensions-compat-keep = Conservar

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Tienes extensiones en tus otros dispositivos que no están en este dispositivo.
extensions-sync-notice-themes = Tienes temas en tus otros dispositivos que no están en este dispositivo.
extensions-sync-notice-both = Tienes extensiones y temas en tus otros dispositivos que no están en este dispositivo.
extensions-sync-notice-show-extensions = Mostrar extensiones
extensions-sync-notice-show-themes = Mostrar temas
extensions-sync-notice-off = No volver a mostrar
extensions-sync-remove-title = ¿Eliminar { $name }?
extensions-sync-remove-body-extension = Tus otros dispositivos conservan la extensión a menos que la elimines de todos los dispositivos.
extensions-sync-remove-warning-extension = Al eliminar la extensión de todos los dispositivos también se borran los ajustes sincronizados de la extensión.
extensions-sync-remove-body-theme = Tus otros dispositivos conservan el tema a menos que lo elimines de todos los dispositivos.
extensions-sync-remove-here = Eliminar de este dispositivo
extensions-sync-remove-everywhere = Eliminar de todos los dispositivos

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = No se pudo instalar { $name }: no tienes conexión.
extensions-password-manager-install-failed-download = No se pudo instalar { $name }: la descarga falló.
extensions-password-manager-try-again = Intentar de nuevo

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = En la app, Archivo › Importar (en Windows y Linux, ⋯ › Importar), y luego elige el navegador del que vino el archivo.
extensions-password-manager-import-bitwarden = En la caja fuerte web, Herramientas › Importar, y luego elige como formato el navegador del que vino el archivo.
extensions-password-manager-import-dashlane = En la app web de Dashlane, Importar datos.
extensions-password-manager-import-icloud = En la app Contraseñas, Archivo › Importar contraseñas desde archivo…
extensions-password-manager-import-keepassxc = Base de datos › Importar… › CSV, y luego revisa las columnas.
extensions-password-manager-import-lastpass = En la bóveda web, Opciones avanzadas › Importar, y luego elige el navegador del que vino el archivo.
extensions-password-manager-import-nordpass = Configuración › Importar elementos, y luego elige el navegador del que vino el archivo.
extensions-password-manager-import-protonpass = En la extensión, Configuración › Importar, y luego elige el navegador del que vino el archivo.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Extensiones instaladas
extensions-install-file = Instalar desde un archivo…
extensions-find-more = Buscar más extensiones
extensions-other-heading = En tus otros dispositivos
extensions-other-note = { -brand-short-name } instala una extensión o un tema de tus otros dispositivos solo cuando agregas la extensión o el tema en este dispositivo.
extensions-themes-heading = Temas
extensions-themes-find-more = Buscar más temas
