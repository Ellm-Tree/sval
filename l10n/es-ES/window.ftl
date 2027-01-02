# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nueva ventana Peek
menubar-launcher = Launcher…
menubar-restore-backup = Restaurar Workspaces desde copia de seguridad…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Entrar en Zero-G
menubar-exit-zero-g = Salir de Zero-G
menubar-card = Su tarjeta de { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = W
menubar-new-workspace = Nuevo Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Ocultar panel del Workspace
menubar-show-panel = Mostrar panel del Workspace
menubar-previous-workspace = Workspace anterior
menubar-next-workspace = Workspace siguiente
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favoritos
menubar-favorites-accesskey = F
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Añadir a Favoritos
menubar-remove-from-favorites = Eliminar de Favoritos
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Pestañas archivadas
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Pestaña
menubar-tab-accesskey = P
menubar-reopen-last-closed-tab = Reabrir la última pestaña cerrada
menubar-copy-address = Copiar dirección
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Copiar dirección limpia
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Crear Markup
menubar-exit-markup = Salir de Markup
menubar-take-screenshot = Hacer captura de pantalla
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Extensiones
menubar-extensions-accesskey = E
menubar-battery-saver = Ahorro de batería
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Documentación de { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Enviar opinión…
menubar-reddit = { -brand-short-name } en Reddit
menubar-bluesky = { -brand-short-name } en Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Más menús

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Barra de herramientas
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Extensiones fijadas
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Mostrar u ocultar los Workspaces
# The mark a private window shows.
toolbar-private-badge = Privada
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Dispositivos
toolbar-media = Vídeo y audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Ajustes del sitio
toolbar-translate = Traducir
toolbar-reader-view = Vista de lectura
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Abrir vista de lectura
toolbar-reader-view-close = Cerrar vista de lectura
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favorito
toolbar-favorite-add = Añadir a Favoritos
toolbar-favorite-remove = Eliminar de Favoritos
toolbar-split-view = Vista Split
toolbar-battery-saver = Ahorro de batería
toolbar-history = Historial
toolbar-downloads = Descargas
toolbar-notices = Avisos
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Más herramientas

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Ventana
toolbar-set-navigation = Navegación
toolbar-set-private-window = Ventana privada
toolbar-set-privacy = Privacidad y seguridad
toolbar-set-address = Dirección
toolbar-set-site-controls = Controles del sitio
toolbar-set-page = Página
toolbar-set-more-tools = Más herramientas
toolbar-set-battery-saver = Ahorro de batería
toolbar-set-extensions = Extensiones
toolbar-set-split-view = Vista Split
toolbar-set-records = Descargas e historial

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (solo en sitios web)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: activado. Haga clic para desactivar JavaScript en este sitio y recargar.
       *[off] JavaScript: desactivado. Haga clic para activar JavaScript en este sitio y recargar.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: activado. Haga clic para desactivar JavaScript en { $host } y recargar.
       *[off] JavaScript: desactivado. Haga clic para activar JavaScript en { $host } y recargar.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: activado en este sitio por su regla. Haga clic para desactivar JavaScript y recargar.
       *[off] JavaScript: desactivado en este sitio por su regla. Haga clic para activar JavaScript y recargar.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: activado en { $host } por su regla. Haga clic para desactivar JavaScript y recargar.
       *[off] JavaScript: desactivado en { $host } por su regla. Haga clic para activar JavaScript y recargar.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: activado (no se puede cambiar en una ventana privada)
       *[off] JavaScript: desactivado (no se puede cambiar en una ventana privada)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: activado en este sitio por su regla (no se puede cambiar en una ventana privada)
       *[off] JavaScript: desactivado en este sitio por su regla (no se puede cambiar en una ventana privada)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: activado en { $host } por su regla (no se puede cambiar en una ventana privada)
       *[off] JavaScript: desactivado en { $host } por su regla (no se puede cambiar en una ventana privada)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Mostrar panel del Workspace
toolbar-show-panel-named = Mostrar panel del Workspace, { $name }
toolbar-devices-in-use = { $devices } en uso. Haga clic para mostrar el panel del Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Cámara
        [microphone] Micrófono
        [screen] Pantalla
        [xr] Visor de RV
       *[serial] Dispositivo serie
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] cámara
        [microphone] micrófono
        [screen] pantalla
        [xr] visor de RV
       *[serial] dispositivo serie
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Panel del Workspace
shortcuts-group-favorites = Favoritos
shortcuts-group-pins = Pines
shortcuts-group-links = Enlaces

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Mostrar u ocultar el panel del Workspace
shortcuts-previous-workspace = Workspace anterior
shortcuts-next-workspace = Workspace siguiente
shortcuts-new-workspace = Nuevo Workspace
shortcuts-move-between-areas = Moverse entre la barra de direcciones, el panel del Workspace y la página
shortcuts-next-row = Fila siguiente
shortcuts-previous-row = Fila anterior
shortcuts-first-row = Primera fila
shortcuts-last-row = Última fila
shortcuts-extend-down = Ampliar la selección hacia abajo
shortcuts-extend-up = Ampliar la selección hacia arriba
shortcuts-toggle-selected = Seleccionar o deseleccionar la fila
shortcuts-clear-selection = Quitar la selección
shortcuts-go-to-row-by-name = Ir a una fila por su nombre
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Escriba las primeras letras del nombre
shortcuts-open-group = Abrir un grupo
shortcuts-close-group = Cerrar un grupo, o ir al grupo de la fila
shortcuts-activate-row = Mostrar la pestaña, o abrir o cerrar el grupo
shortcuts-rename = Renombrar
shortcuts-close-row = Cerrar la pestaña, o eliminar el grupo
shortcuts-move-up = Subir
shortcuts-move-down = Bajar
shortcuts-move-into-group = Mover al grupo de arriba
shortcuts-move-out-of-group = Sacar de su grupo
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = División siguiente de un Split
shortcuts-previous-pane = División anterior de un Split
shortcuts-move-pane-left = Mover la división a la izquierda en su Split
shortcuts-move-pane-right = Mover la división a la derecha en su Split
shortcuts-row-menu = Abrir el menú de la fila
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Ensanchar o estrechar el panel del Workspace, en su borde

## Favorites' shortcuts

shortcuts-favorite-menu = Abrir el menú de un favorito, en el menú Favoritos
shortcuts-move-between-favorites = Moverse entre los favoritos en la página de inicio
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Teclas de flecha
shortcuts-move-favorite-left = Mover un favorito a la izquierda en la página de inicio
shortcuts-move-favorite-right = Mover un favorito a la derecha en la página de inicio
shortcuts-add-favorite = Añadir la página a Favoritos
shortcuts-manage-favorites = Administrar Favoritos

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Ir al pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Abrir un enlace en un Quick Peek
shortcuts-toggle-history = Mostrar u ocultar el historial
shortcuts-show-history = Mostrar el historial
shortcuts-full-screen = Pantalla completa
shortcuts-reader-view = Vista de lectura
shortcuts-search-web = Buscar en la web
shortcuts-split-tab = Dividir la pestaña, o añadir una división a su Split
shortcuts-separate-split = Separar el Split
shortcuts-toggle-markup = Crear Markup o salir de Markup
shortcuts-copy-clean-address = Copiar la dirección de la página sin parámetros de rastreo
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } o { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Deshacer
favorites-menu-redo = Rehacer
favorites-menu-open = Abrir
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Abrir en
favorites-menu-open-window = Abrir en una nueva ventana
favorites-menu-open-private = Abrir en una ventana privada
# Opens every favorite in a folder.
favorites-menu-open-all = Abrir todo
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Fijar
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Mover a Favoritos
favorites-menu-pin-here = Fijar en este Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Mostrar en
favorites-menu-rename = Renombrar
favorites-menu-edit-address = Editar dirección
favorites-menu-delete = Eliminar
favorites-menu-cut = Cortar
favorites-menu-copy = Copiar
favorites-menu-paste = Pegar
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Mover a
favorites-menu-move-up = Subir
favorites-menu-move-down = Bajar
favorites-menu-move-left = Mover a la izquierda
favorites-menu-move-right = Mover a la derecha
favorites-menu-sort-by-name = Ordenar por nombre
favorites-menu-new-folder = Nueva carpeta
favorites-menu-new-separator = Nuevo separador
favorites-menu-export = Exportar…
favorites-menu-manage = Administrar Favoritos…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Renombrar…
favorites-menu-edit-address-dialog = Editar dirección…
favorites-menu-new-folder-dialog = Nueva carpeta…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Solo en este dispositivo
# The folder that holds every favorite.
favorites-menu-root-folder = Favoritos
favorites-menu-untitled-folder = Carpeta sin título
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = en { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] ¿Abrir { $count } pestaña?
       *[other] ¿Abrir { $count } pestañas?
    }
favorites-menu-open-tabs-body = Abrir tantas a la vez puede ralentizar { -brand-short-name }.
favorites-menu-open-tabs-warn = Avisarme cuando abrir varias pestañas pueda ralentizar { -brand-short-name }
favorites-menu-open-tabs-confirm = Abrir pestañas

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Renombrar favorito
favorites-menu-rename-folder-title = Renombrar carpeta
favorites-menu-rename-pin-title = Renombrar pin
favorites-menu-rename-pin-folder-title = Renombrar carpeta de pines
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Nombre
favorites-menu-rename-confirm = Renombrar
favorites-menu-edit-address-title = Editar dirección
# The label of the field for a favorite's address.
favorites-menu-address-field = Dirección
favorites-menu-address-invalid = Esa no es una dirección que { -brand-short-name } pueda abrir.
favorites-menu-edit-address-confirm = Guardar
favorites-menu-delete-folder-title = ¿Eliminar la carpeta “{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] La carpeta contiene { $count } favorito. Deshacer, en este menú, recupera el favorito.
       *[other] La carpeta contiene { $count } favoritos. Deshacer, en este menú, recupera los favoritos.
    }
favorites-menu-delete-folder-confirm = Eliminar carpeta
favorites-menu-new-folder-title = Nueva carpeta
favorites-menu-new-pin-folder-title = Crear carpeta de pines
favorites-menu-new-folder-confirm = Crear

## Manage Favorites

favorites-menu-editor-empty = No ha añadido ningún favorito.
favorites-menu-editor-no-matches = Ningún favorito coincide con su búsqueda.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nueva carpeta
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Abrir
favorites-menu-editor-key-rename = Renombrar
favorites-menu-editor-key-delete = Eliminar
favorites-menu-editor-key-move = Mover
favorites-menu-editor-key-undo = Deshacer
favorites-menu-editor-key-close = Cerrar
# The dialog's title.
favorites-menu-editor-title = Administrar Favoritos
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Buscar en Favoritos
    .aria-label = Buscar en Favoritos
# The button that makes a folder.
favorites-menu-editor-new-folder = Nueva carpeta
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Nombre
favorites-menu-editor-column-address = Dirección
favorites-menu-editor-column-folder = Carpeta
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favoritos
favorites-menu-editor-done = Hecho

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Se ha eliminado { $favorites } favorito
       *[other] Se han eliminado { $favorites } favoritos
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Se ha eliminado { $folders } carpeta
       *[other] Se han eliminado { $folders } carpetas
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Se ha eliminado { $separators } separador
       *[other] Se han eliminado { $separators } separadores
    }
favorites-menu-editor-deleted-favorite-folder =
    Se han eliminado { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } y { $folders ->
        [one] { $folders } carpeta
       *[other] { $folders } carpetas
    }
favorites-menu-editor-deleted-favorite-separator =
    Se han eliminado { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } y { $separators ->
        [one] { $separators } separador
       *[other] { $separators } separadores
    }
favorites-menu-editor-deleted-folder-separator =
    Se han eliminado { $folders ->
        [one] { $folders } carpeta
       *[other] { $folders } carpetas
    } y { $separators ->
        [one] { $separators } separador
       *[other] { $separators } separadores
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Se han eliminado { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    }, { $folders ->
        [one] { $folders } carpeta
       *[other] { $folders } carpetas
    } y { $separators ->
        [one] { $separators } separador
       *[other] { $separators } separadores
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Activada en
extensions-menu-enabled-on-site = Activada en { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Fijar a la barra de herramientas
extensions-menu-unpin = Soltar de la barra de herramientas
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Fijar a la barra de herramientas
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Fijar a la barra de herramientas en
extensions-menu-select-all = Seleccionar todo
extensions-menu-deselect-all = Deseleccionar todo
extensions-menu-view-in-sidebar = Ver en la barra lateral
extensions-menu-manage = Gestionar extensión
extensions-menu-disable = Desactivar extensión…
extensions-menu-remove = Eliminar extensión
extensions-menu-disable-title = ¿Desactivar { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } desaparecerá del menú de extensiones y no funcionará en ningún sitio. Puede volver a activar { $name } en Ajustes › Extensiones.
extensions-menu-disable-confirm = Desactivar

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = No puede ver ni cambiar nada en { $site }
extensions-menu-can-one = Puede { $first }
extensions-menu-can-two = Puede { $first } y { $second }
extensions-menu-can-three = Puede { $first }, { $second } y { $third }
extensions-menu-can-four = Puede { $first }, { $second }, { $third } y { $fourth }
extensions-menu-can-pages = leer y cambiar páginas de { $site }
extensions-menu-can-requests = ver todas las conexiones que hacen las páginas de { $site }
extensions-menu-can-block = ver y bloquear todas las conexiones que hacen las páginas de { $site }
extensions-menu-can-cookies = leer y cambiar las cookies de { $site }
extensions-menu-can-navigation = ver qué páginas de { $site } abre usted

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Abrir enlace en un Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Abrir enlace en un Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Abrir enlace en un Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Abrir enlace en una pestaña aislada
page-menu-add-link-favorite = Añadir enlace a Favoritos
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Crear Markup
page-menu-exit-markup = Salir de Markup

## The Reload button's menu

page-menu-reload = Recargar
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Recarga forzada
page-menu-clear-cache-reload = Borrar la caché del sitio y recargar

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Peek privado
peek-tag-tooltip = Este Peek no está en ningún Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Este Peek no está en ningún Workspace, y { -brand-short-name } mueve el Peek a Historial › Pestañas archivadas si no usa el Peek durante { $time }.
peek-tag-private-tooltip = Este Peek privado se cierra cuando cierre la ventana privada desde la que lo abrió.
peek-tag-private-tooltip-idle = Este Peek privado se cierra cuando cierre la ventana privada desde la que lo abrió, o si no usa el Peek durante { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } semana
       *[other] { $count } semanas
    }
peek-idle-days =
    { $count ->
        [one] { $count } día
       *[other] { $count } días
    }
peek-idle-hours =
    { $count ->
        [one] { $count } hora
       *[other] { $count } horas
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minuto
       *[other] { $count } minutos
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeks
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = ahora
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Cerrar
peek-switcher-close-named = Cerrar { $title }
peek-switcher-close-all = Cerrar todos los Peeks

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace “{ $name }”
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace sin título
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Abrir en { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Abrir en el { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Abrir en una ventana privada
peek-open-private-label = Abrir en: { $name }
peek-open-private-name = Ventana privada
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Abrir en otro Workspace
peek-open-new-window = Abrir en una nueva ventana ({ $click })
peek-open-in-new-window = Abrir en el { $workspace } en una nueva ventana
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Aislado: los sitios de este Workspace no pueden ver los inicios de sesión de otros Workspaces
peek-isolated-hint = Aislado. Puede que tenga que iniciar sesión de nuevo.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Esta página no se puede abrir en el { $workspace }
peek-cant-open-body-signed-in = Este Peek tiene la sesión iniciada como otro Workspace, así que la página tendría que cargarse de nuevo en el { $workspace }, y esta página no se puede cargar así.
peek-cant-open-body-isolated = El { $workspace } está aislado, así que la página tendría que cargarse de nuevo en el { $workspace }, y esta página no se puede cargar así.
peek-cant-open-body-own-sign-ins = La página de este Peek tiene sus propios inicios de sesión, así que la página tendría que cargarse de nuevo en el { $workspace }, y esta página no se puede cargar así.
peek-cant-open-confirm = Aceptar
peek-reload-title = ¿Abrir en el { $workspace }?
peek-reload-body-signed-in = Este Peek tiene la sesión iniciada como otro Workspace, así que esta página se recarga con los inicios de sesión del { $workspace }, y puede que tenga que iniciar sesión de nuevo. La página pierde su historial de navegación hacia atrás y todo lo que se haya escrito en ella.
peek-reload-body-isolated = El { $workspace } está aislado, así que esta página se recarga con los inicios de sesión del { $workspace }, y puede que tenga que iniciar sesión de nuevo. La página pierde su historial de navegación hacia atrás y todo lo que se haya escrito en ella.
peek-reload-body-own-sign-ins = La página de este Peek tiene sus propios inicios de sesión, así que esta página se recarga con los inicios de sesión del { $workspace }, y puede que tenga que iniciar sesión de nuevo. La página pierde su historial de navegación hacia atrás y todo lo que se haya escrito en ella.
peek-reload-quiet = No recordarme que los enlaces se recargan en los Workspaces aislados
peek-reload-confirm = Abrir

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking ha abierto este enlace en el { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Ajustes

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Copiar dirección
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Abrir en un Split
quick-peek-open-as-tab = Abrir como pestaña
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Cerrar Quick Peek
quick-peek-close-tooltip = Cerrar ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = De { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Mostrar esta página junto a esta pestaña en un Split
quick-peek-split-join = Añadir esta página a este Split
quick-peek-split-full = La vista Split admite { $count } páginas, y este Split está lleno
quick-peek-split-pin = No puede crear un Split porque la página desde la que abrió este Quick Peek es un pin

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Buscar en el historial
# The button that opens the menu of groupings and orders below.
history-group-by = Agrupar por
# The name of the switch between the four lists below.
history-lists-label = Mostrar
history-list-all = Todo
history-list-closed = Cerradas
history-list-archived = Archivadas
# Closed tabs that had text typed into their page.
history-list-drafts = Borradores
# The name of the switch between the two scopes below.
history-scope-label = Mostrar de
history-scope-this-workspace = Este Workspace
history-scope-all-workspaces = Todos los Workspaces
# The list's name.
history-list-label = Historial
# The panel's page's title.
history-panel-title = Historial
history-clear-recent = Limpiar el historial reciente…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Limpiar el historial reciente

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Fecha
history-group-site = Sitio
history-group-date-site = Fecha y sitio
history-group-none = Ninguno
history-sort-recent = Más recientes
history-sort-visited = Más visitadas

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Borrador
history-mark-closed = Cerrada
history-mark-archived = Archivada
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, restaurada
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Workspace eliminado

## The list with nothing to show

history-empty-this-workspace = No hay historial en este Workspace
history-empty-all = No hay historial
# Nothing matches the search.
history-empty-matches = Sin coincidencias
history-empty-archived = No hay pestañas archivadas
history-empty-closed = No hay pestañas cerradas
history-empty-drafts = No hay borradores

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Reabrir pestaña
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Copiar el texto escrito
history-menu-copy-address = Copiar dirección
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Copiar dirección limpia
history-menu-delete-closed-tab = Eliminar pestaña cerrada
history-menu-delete-archived-tab = Eliminar pestaña archivada
history-menu-delete-page = Eliminar página
history-menu-open-here = Abrir en este Workspace
history-menu-open-there = Abrir en { $name }
history-menu-open-peek = Abrir en un Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Abrir en un Quick Peek
history-menu-split = Dividir con esta pestaña
history-menu-create-markup = Crear Markup
history-menu-forget-site = Olvidar este sitio web…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Limpiar el historial reciente
history-clear-data-title = Borrar datos de navegación
history-clear-on-close-title = Borrar al cerrar { -brand-short-name }
history-clear-confirm = Borrar
history-clear-on-close-confirm = Guardar cambios
# On the button while the clear runs.
history-clearing = Borrando…
# The name of the menu of time ranges.
history-clear-range-label = Intervalo de tiempo
history-clear-cancel = Cancelar

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Última hora
history-clear-range-two-hours = Últimas dos horas
history-clear-range-four-hours = Últimas cuatro horas
history-clear-range-today = Desde las { $time }
history-clear-range-everything = Todo

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Historial de navegación y descargas
history-clear-history-note = { -brand-short-name } olvida los sitios que ha visitado y los archivos que ha descargado.
history-clear-cookies = Cookies y datos del sitio
history-clear-cookies-note = Se cierra su sesión en los sitios, y sus carritos de compra se vacían.
history-clear-cache = Archivos y páginas temporales en caché
history-clear-cache-note = { -brand-short-name } elimina las copias guardadas de páginas y archivos que ayudan a que los sitios carguen más rápido.
history-clear-forms = Información guardada de formularios
history-clear-forms-note = { -brand-short-name } olvida los nombres, las direcciones de correo electrónico y todo lo demás que haya escrito en formularios.
history-clear-site-settings = Ajustes de sitios
history-clear-site-settings-note = { -brand-short-name } devuelve a los valores predeterminados los permisos y los ajustes que haya cambiado para los sitios.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } devuelve a los valores predeterminados los permisos y la ampliación que haya cambiado para los sitios en este intervalo de tiempo. Sus otros ajustes de sitios se conservan a menos que elija Todo.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Qué historial
history-clear-scope-device = El historial de este dispositivo
history-clear-scope-all = El historial de todos los dispositivos
history-clear-scope-note = Parte del historial puede quedarse en sus otros dispositivos.
history-clear-everything-warning = { -brand-short-name } borra todo lo que ha marcado, y el borrado no se puede deshacer.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Avisos
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Este dispositivo no está sincronizando con su otro dispositivo
notices-pairing-refused = El código de su otro dispositivo no ha funcionado.
notices-pairing-stopped = { -brand-short-name } ha dejado de buscar el código de su otro dispositivo.
notices-pairing-enter-code = Introducir código de nuevo
notices-pairing-dismiss = Ahora no
notices-search-title = Su buscador ha cambiado
notices-search-engine-removed = { $oldEngine } ya no está disponible en { -brand-short-name }. Ahora busca con { $newEngine }.
notices-search-settings-reset = { -brand-short-name } no ha podido leer sus ajustes de búsqueda. Ahora busca con { $newEngine }.
notices-search-settings = Ajustes de búsqueda
notices-search-dismiss = Aceptar
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Cierre la otra copia de { -brand-short-name } para terminar de actualizar.
notices-update-other-copy-restart = Actualizar y reiniciar de todos modos
notices-update-other-copy-dismiss = Ahora no
# The buttons on the notice that an extension was added.
notices-extension-confirm = Aceptar
notices-extension-pin = Fijar a la barra de herramientas

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Historial
sidebar-markup-notes = Notas de Markup
sidebar-close = Cerrar barra lateral
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Cambiar tamaño de la barra lateral

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Deshacer
# The button that closes the message.
undo-dismiss = Descartar
