# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nueva pestaña
panel-new-group-button = Nuevo grupo
panel-favorites-button = Favoritos
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Administrar Favoritos…
panel-feedback-button = Enviar opinión
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Cambiar tamaño del panel
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Pestañas de { $name }
panel-tree-label-no-workspace = Pestañas

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace sin título
panel-untitled-group = Grupo sin título
# The name of a tab that shows a blank page.
panel-new-tab-name = Nueva pestaña

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Aún no hay ningún Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Aislado
panel-switcher-label = Workspace actual: { $name }
panel-switcher-label-agent = Workspace actual: { $name }, controlado por { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Aislado: los sitios de este Workspace no pueden ver los inicios de sesión de otros Workspaces
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace del agente
panel-workspace-elsewhere = Otra ventana está mostrando este Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } pestaña
       *[other] { $count } pestañas
    }
panel-workspaces-agents-caption = Workspaces de agentes
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspaces de dispositivos
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = ahora mismo
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Nuevo Workspace…
panel-workspace-open-in-new-window = Abrir en una nueva ventana
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } o { $click }
panel-workspace-stop-agent = Detener agente
panel-workspace-resume-agent = Reanudar agente
panel-workspace-permissions = Permisos…
panel-workspace-agent-permissions = Permisos de { $agent }…
panel-workspace-edit = Editar…
panel-workspace-isolate = Aislar Workspace…
panel-workspace-share = Dejar de aislar Workspace…
panel-workspace-delete = Eliminar Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = Nuevo Workspace…
panel-strip-show = Mostrar la tira
panel-strip-hide = Ocultar la tira
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Mostrar el nombre de todos los Workspaces
panel-strip-names-none = Ocultar los nombres de los Workspaces
# A submenu that holds the two entries below.
panel-strip-names-show = Mostrar los nombres de los Workspaces
panel-strip-names-show-all = En todos los Workspaces
panel-strip-names-show-current = En el Workspace actual

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Actualizar
panel-row-show-hidden = Mostrar elementos ocultos
panel-row-open-feed-site = Abrir sitio web
panel-row-back-to-item = Ir a la página original
panel-row-open-in-new-tab = Abrir en una pestaña nueva
panel-row-mark-unread = Marcar como no leído
panel-row-add-tab = Nueva pestaña
panel-row-add-group = Nuevo grupo
panel-row-rename = Renombrar
# Removes the name the user gave a tab.
panel-row-clear-label = Eliminar nombre
panel-row-edit = Editar…
panel-row-duplicate = Duplicar
panel-row-copy-markdown-link = Copiar enlace Markdown
panel-row-copy-clean-address = Copiar dirección limpia
panel-row-pin = Fijar
panel-row-pin-here = Fijar en este Workspace
panel-row-favorite-add = Añadir a Favoritos
panel-row-favorite-remove = Eliminar de Favoritos
panel-row-move-group-to-favorites = Mover grupo a Favoritos
panel-row-move-before = Subir
panel-row-move-after = Bajar
# A submenu that lists groups.
panel-row-move-to-group = Mover a un grupo
# In the Move to Group submenu: out of every group.
panel-row-no-group = Sin grupo
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Nuevo grupo…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = en { $name }
panel-row-group-selection = Nuevo grupo con la selección
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Mover a un Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Mover a un Peek
panel-row-create-split = Crear Split…
# A submenu that lists splits.
panel-row-add-to-split = Añadir a un Split
panel-row-add-tab-to-split = Añadir pestaña al Split…
# Takes a split apart into tabs.
panel-row-separate = Separar
panel-row-move-pane-left = Mover división a la izquierda
panel-row-move-pane-right = Mover división a la derecha
panel-row-rename-split = Renombrar Split…
panel-row-unload = Suspender
panel-row-keep-loaded = Mantener despierta
panel-row-never-archive = No archivar nunca
panel-row-isolate-tab = Aislar pestaña…
panel-row-share-tab = Dejar de aislar pestaña…
panel-row-archive-tab = Archivar pestaña
panel-row-archive-split = Archivar Split
panel-row-archive-tabs = Archivar pestañas
panel-row-close = Cerrar
# Closes every page of a split.
panel-row-close-all = Cerrar todas
# Closes both pages of a split of two.
panel-row-close-both = Cerrar ambas
panel-row-reopen-tab = Reabrir la última pestaña cerrada
panel-row-delete-group = Eliminar grupo…
panel-row-delete-workspace = Eliminar Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplicar pestaña
panel-tab-menu-rename = Renombrar pestaña…
panel-tab-menu-clear-label = Eliminar nombre de la pestaña
panel-tab-menu-pin = Fijar pestaña
panel-tab-menu-move-pin-to-favorites = Mover pin a Favoritos
panel-tab-menu-unpin = Soltar
panel-tab-menu-pin-here = Fijar pestaña en este Workspace
panel-tab-menu-move-before = Subir pestaña
panel-tab-menu-move-after = Bajar pestaña
panel-tab-menu-unload = Suspender pestaña
panel-tab-menu-keep-loaded = Mantener despierta la pestaña

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Actualizar
panel-row-back-to-item-tooltip = Ir a la página original
panel-row-new-tab-tooltip = Nueva pestaña
panel-row-close-tab-tooltip = Cerrar pestaña ({ $shortcut })
panel-row-isolated-tooltip = Aislada: los sitios de esta pestaña no pueden ver sus otros inicios de sesión
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = No se puede abrir en este dispositivo
panel-row-described-not-loaded = sin cargar
panel-row-described-isolated = aislada
panel-row-described-unread = sin leer
panel-row-described-you-control = usted controla este Workspace
panel-row-described-agent-controls = controlado por { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = grupo
panel-row-described-unread-count = { $count } sin leer
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } pestaña
       *[other] { $count } pestañas
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = muestra solo la pestaña seleccionada
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Vista Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Elija una página
panel-split-pane-choose-tooltip = Nueva división: elija una página

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Sesión cerrada
panel-feed-offline = No se puede conectar
panel-feed-service-error = Error del servicio
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = sesión cerrada
panel-feed-offline-described = no se puede conectar
panel-feed-service-error-described = error del servicio
panel-feed-sign-in = Iniciar sesión
panel-feed-try-again = Reintentar
panel-feed-updated = Actualizado { $ago }.
panel-feed-updated-just-now = Actualizado hace menos de un minuto.
panel-feed-site-sign-in = Inicie sesión en este sitio web para abrir sus elementos.
# A feed of a site's posts that has none.
panel-feed-empty-rss = No hay publicaciones
# Any other feed with no items.
panel-feed-empty = Todo al día

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Nuevo grupo
panel-drop-create-split = Crear Split
panel-drop-join-split = Unir al Split
panel-drop-merge-splits = Combinar Splits
# The split under the pointer is full.
panel-drop-split-full = Máximo { $count } páginas
panel-drag-tab-count =
    { $count ->
        [one] { $count } pestaña
       *[other] { $count } pestañas
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Pausar multimedia
panel-media-play = Reproducir multimedia
panel-media-mute = Silenciar
panel-media-unmute = Restaurar sonido
panel-media-pause-named = Pausar { $name }
panel-media-play-named = Reproducir { $name }
panel-media-mute-named = Silenciar { $name }
panel-media-unmute-named = Restaurar sonido de { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = y { $count } más
# The card's name.
panel-media-card-label = Reproduciendo ahora
panel-media-go-to-tab = Ir a la pestaña
panel-media-go-to-tab-named = Ir a la pestaña: { $name }, { $place }
panel-media-in-workspace = En { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Posición
panel-media-position-value = { $position } de { $length }
panel-media-picture-in-picture = Ver en Picture-in-Picture
panel-media-toggle-pause = Pausar
panel-media-toggle-play = Reproducir
panel-media-previous = Pista anterior
panel-media-next = Pista siguiente
panel-media-stop = Detener

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pines
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Suelte para fijar
panel-pins-untitled = Pin sin título
# The name a new pin folder starts with.
panel-pins-untitled-folder = Carpeta de pines sin título
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } pin más
       *[other] { $count } pines más
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Volver a { $name }
panel-pins-back-to-saved-page = Volver a la página guardada
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = aislado
panel-pins-described-isolated = { $description }, aislado
panel-pins-new-folder = Nueva carpeta de pines…
panel-pins-menu-reset = Volver a la página guardada
panel-pins-menu-save-current = Guardar la página actual como este pin
panel-pins-menu-rename = Renombrar…
panel-pins-menu-edit-address = Editar dirección…
panel-pins-menu-duplicate = Duplicar
panel-pins-menu-copy-markdown-link = Copiar enlace Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Mostrar el pin en
panel-pins-show-folder-in = Mostrar la carpeta en
panel-pins-show-in-all = Seleccionar todo
panel-pins-show-in-none = Deseleccionar todo
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Mover a una carpeta de pines
panel-pins-menu-unload = Suspender
panel-pins-menu-keep-loaded = Mantener despierto
panel-pins-menu-close-page = Cerrar página (conservar pin)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Mover el contenido a la fila
panel-pins-menu-unpin = Soltar
panel-pins-menu-move-to-favorites = Mover a Favoritos
panel-pins-menu-delete = Eliminar
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Crear carpeta de pines
panel-pins-create-folder-name = Nombre
panel-pins-create-folder-confirm = Crear
# The three below are shown with an Undo button.
panel-pins-deleted = Se ha eliminado el pin “{ $name }”
panel-pins-moved-to-favorites = Se ha movido “{ $name }” a Favoritos
panel-pins-unpinned = Se ha soltado “{ $name }”

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Pestañas recientes de { $workspace }
panel-tab-switcher-heading-no-workspace = Pestañas recientes
panel-tab-switcher-next = Siguiente
panel-tab-switcher-previous = Anterior
panel-tab-switcher-browse = Recorrer
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Soltar { $key } Cambiar
panel-tab-switcher-switch = Cambiar
panel-tab-switcher-cancel = Cancelar
panel-tab-switcher-close-tab = Cerrar pestaña
panel-tab-switcher-close-both = Cerrar ambas
panel-tab-switcher-close-all = Cerrar todas
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } pestaña cerrada
       *[other] { $count } pestañas cerradas
    }
panel-undo-closed-isolated-tab = Se ha cerrado una pestaña aislada
panel-undo-closed-typed-page = Se ha cerrado una página en la que había escrito
panel-undo-closed-split = Se ha cerrado un Split
panel-undo-deleted-group = Se ha eliminado el grupo “{ $name }”
panel-undo-moved-group-to-favorites = Se ha movido el grupo “{ $name }” a Favoritos
panel-undo-pinned-group = Se ha fijado el grupo “{ $name }”
panel-undo-deleted-workspace = Se ha eliminado el Workspace “{ $name }”

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Renombrar Workspace
panel-rename-title-group = Renombrar grupo
panel-rename-tab-title = Renombrar pestaña
panel-rename-tab-body = Una pestaña sin nombre muestra el título de su página.
panel-rename-split-title = Renombrar Split
panel-rename-split-body = Un Split sin nombre muestra los títulos de sus páginas.
# The label of a name's text field.
panel-name-field = Nombre
panel-rename-confirm = Renombrar

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Nuevo Workspace
panel-new-group-title = Nuevo grupo
panel-new-feed-title = Nuevo Satellite Feed
panel-edit-title-workspace = Editar Workspace
panel-edit-title-group = Editar grupo
panel-edit-title-tab = Editar pestaña
panel-edit-feed-title = Editar Satellite Feed
panel-container-create = Crear
panel-container-save = Guardar
panel-container-cancel = Cancelar
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Aislar este Workspace
panel-form-isolate-note = Los sitios de este Workspace tienen sus propios inicios de sesión y no pueden ver los que usted tiene en otros Workspaces.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Archivar pestañas inactivas
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Añadir…
panel-form-name-empty = El nombre no puede estar vacío.
panel-edit-agent-color-locked = Los Workspaces de agentes conservan su propio color.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Usar el valor predeterminado ({ $choice })
panel-form-colors-overridden = { $extension } está sustituyendo estos colores. La transparencia se sigue aplicando.
panel-form-color-overridden = { $extension } está sustituyendo este color.
panel-form-look-not-saved = No se ha podido guardar el color o el emoji.
panel-form-not-saved = No se han podido guardar sus cambios.
panel-delete-workspace-confirm = Eliminar Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Color
panel-color-default = Predeterminado de { -brand-short-name }
panel-color-custom = Color personalizado
panel-color-white = Blanco
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, oscuro
panel-color-preset-light = { $color }, claro
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Tono e intensidad
panel-color-wheel-value = tono { $hue }°, intensidad { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Ángulo del degradado
panel-color-gradient = Degradado
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Inicio
panel-color-end = Fin
panel-color-start-label = Color inicial
panel-color-end-label = Color final
panel-color-add-end = Añadir color final
panel-color-remove-end = Eliminar color final
# A slider that makes the color lighter or darker.
panel-color-shade = Luminosidad
# The Shade slider's value.
panel-color-shade-dark = Oscuro { $percent }%
panel-color-shade-light = Claro { $percent }%
panel-color-transparency = Transparencia
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Partir de su tema de Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Cambiar en Ajustes

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } aún no está listo. La carpeta no ha cambiado.
panel-folder-key-not-saved = { -brand-short-name } no ha podido guardar una clave de sincronización en este dispositivo. La carpeta de sincronización no ha cambiado.
panel-folder-key-found = { -brand-short-name } ha encontrado su clave de sincronización de una instalación anterior. Sus Workspaces vuelven a sincronizarse.
panel-folder-not-found = { -brand-short-name } no encuentra la carpeta. Si la carpeta está en una unidad, conecte la unidad.
panel-folder-not-reached = { -brand-short-name } no puede acceder a la carpeta. { -brand-short-name } sincronizará cuando se pueda acceder a la carpeta.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = ¿Empezar de nuevo con otra clave de sincronización?
panel-start-over-body = { -brand-short-name } crea una nueva clave de sincronización para este dispositivo. Los otros dispositivos dejan de sincronizar hasta que añada de nuevo cada uno de ellos. Si este dispositivo aún tiene la clave de sincronización antigua, { -brand-short-name } elimina de la carpeta de sincronización los archivos de la clave antigua.
panel-start-over-confirm = Empezar de nuevo
panel-restore-not-a-key = El texto no es una clave de respaldo. Compruebe la clave de respaldo.
panel-restore-no-folder = Elija primero la carpeta de sincronización.
panel-restore-unreachable = { -brand-short-name } no puede acceder a la carpeta de sincronización. Inténtelo de nuevo cuando se pueda acceder a la carpeta de sincronización.
panel-restore-mismatch = La clave de respaldo no coincide con los Workspaces de la carpeta de sincronización.
panel-restore-done = Sus Workspaces se han restaurado y se están sincronizando.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Un agente
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = ¿Eliminar el Workspace “{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] También se cerrará la pestaña que hay en el Workspace.
       *[other] También se cerrarán las { $count } pestañas que hay en el Workspace.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] También se cerrará el grupo que hay en el Workspace.
       *[other] También se cerrarán los { $count } grupos que hay en el Workspace.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = ¿Aislar el Workspace “{ $name }”?
panel-isolate-workspace-body = Los sitios del Workspace no verán sus inicios de sesión de otros Workspaces. Todas las pestañas del Workspace se recargan, y tendrá que iniciar sesión de nuevo en los sitios que use en este Workspace.
panel-isolate-workspace-confirm = Aislar Workspace
panel-share-workspace-title = ¿Dejar de aislar el Workspace “{ $name }”?
panel-share-workspace-body = Las pestañas del Workspace compartirán los inicios de sesión con sus otros Workspaces. Todas las pestañas del Workspace se recargan, y se eliminan los inicios de sesión y los datos de sitios guardados solo en este Workspace.
panel-share-workspace-confirm = Dejar de aislar
panel-isolate-tab-title = ¿Aislar esta pestaña?
panel-isolate-tab-body = Una pestaña aislada mantiene sus inicios de sesión aparte del Workspace.
panel-isolate-tab-confirm = Aislar
# The name of the three choices below.
panel-isolate-tab-sign-ins = Inicios de sesión en { $site }
panel-isolate-tab-sign-ins-move = Mover los inicios de sesión de { $site } a la pestaña
panel-isolate-tab-sign-ins-copy = Copiar los inicios de sesión de { $site } a la pestaña
panel-isolate-tab-sign-ins-signed-out = Empezar sin sesión iniciada en { $site }
panel-share-tab-title = ¿Dejar de aislar esta pestaña?
panel-share-tab-body = La pestaña se recarga con los inicios de sesión de su Workspace, y { -brand-short-name } elimina los inicios de sesión y los datos de sitios propios de la pestaña.
panel-share-tab-confirm = Dejar de aislar

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] ¿Mover esta pestaña a “{ $name }”?
       *[other] ¿Mover { $count } pestañas a “{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Mover
       *[other] Mover pestañas
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] “{ $name }” es un Workspace aislado, donde los sitios no pueden ver los inicios de sesión de sus otros Workspaces. La pestaña se recarga en “{ $name }”, y puede que tenga que iniciar sesión de nuevo.
       *[other] “{ $name }” es un Workspace aislado, donde los sitios no pueden ver los inicios de sesión de sus otros Workspaces. Las pestañas se recargan en “{ $name }”, y puede que tenga que iniciar sesión de nuevo.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Esta pestaña sale de un Workspace aislado y se recarga en “{ $name }” con sus inicios de sesión, y puede que tenga que iniciar sesión de nuevo.
       *[other] Las { $count } pestañas salen de un Workspace aislado y se recargan en “{ $name }” con sus inicios de sesión, y puede que tenga que iniciar sesión de nuevo.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Esta pestaña se recarga en “{ $name }”, que tiene inicios de sesión aparte. Puede que tenga que iniciar sesión de nuevo.
       *[other] Las { $count } pestañas se recargan en “{ $name }”, que tiene inicios de sesión aparte. Puede que tenga que iniciar sesión de nuevo.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] ¿Ceder esta pestaña a { $agent }?
       *[other] ¿Ceder { $count } pestañas a { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } puede leer la pestaña y actuar en ella.
       *[other] { $agent } puede leer las pestañas y actuar en ellas.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] La pestaña conserva sus inicios de sesión, así que { $agent } puede usarlos.
       *[other] Las pestañas conservan sus inicios de sesión, así que { $agent } puede usarlos.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] La pestaña se recarga en un Workspace con inicios de sesión aparte, así que { $agent } no puede usar los suyos.
       *[other] Las pestañas se recargan en un Workspace con inicios de sesión aparte, así que { $agent } no puede usar los suyos.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] La pestaña se recarga con sus inicios de sesión, así que { $agent } puede usarlos.
       *[other] Las pestañas se recargan con sus inicios de sesión, así que { $agent } puede usarlos.
    }
panel-hand-over-confirm = Ceder
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Incluir las páginas que visitó antes en esta pestaña
       *[other] Incluir las páginas que visitó antes en estas pestañas
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Permitir que { $agent } lea y añada notas de Markup en el sitio de esta página
       *[other] Permitir que { $agent } lea y añada notas de Markup en los sitios de estas páginas
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = ¿Eliminar “{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Conserve o cierre la pestaña que contiene.
       *[other] Conserve o cierre las { $count } pestañas que contiene.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Conservar pestaña
       *[other] Conservar pestañas
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Cerrar pestaña
       *[other] Cerrar pestañas
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Conserve o elimine el grupo que contiene.
       *[other] Conserve o elimine los { $count } grupos que contiene.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Conservar grupo
       *[other] Conservar grupos
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Eliminar grupo
       *[other] Eliminar grupos
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Conserve o elimine { $tabs } pestaña y { $groups } grupo que contiene.
               *[other] Conserve o elimine { $tabs } pestaña y { $groups } grupos que contiene.
            }
       *[other]
            { $groups ->
                [one] Conserve o elimine las { $tabs } pestañas y { $groups } grupo que contiene.
               *[other] Conserve o elimine las { $tabs } pestañas y los { $groups } grupos que contiene.
            }
    }
panel-delete-group-keep-all = Conservar todo
panel-delete-group-delete-all = Eliminar todo

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Este dispositivo está sincronizando con sus otros dispositivos.
panel-pairing-failed =
    { $verb ->
        [Setup] Error de configuración: { $reason }
        [Restore] Error al restaurar: { $reason }
       *[Join] Error al unirse: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } no puede acceder a su carpeta de sincronización.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } necesita acceso al Llavero.
        [win] { -brand-short-name } necesita acceso al Administrador de credenciales de Windows.
       *[other] { -brand-short-name } necesita su depósito de claves.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } no puede desbloquear la clave de sincronización guardada en este dispositivo.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = elija primero una carpeta de sincronización.
panel-pairing-reason-own-unreadable = { -brand-short-name } no puede leer los Workspaces de este dispositivo.
panel-pairing-try-again = Reintentar
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Permitir acceso
panel-pairing-send-report = Enviar informe…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Los archivos de su carpeta de sincronización son demasiado grandes para sincronizarlos.
panel-synced-never = Aún sin sincronizar
panel-synced-now = Sincronizado ahora mismo
panel-synced-minutes =
    { $count ->
        [one] Sincronizado hace { $count } minuto
       *[other] Sincronizado hace { $count } minutos
    }
panel-synced-hours =
    { $count ->
        [one] Sincronizado hace { $count } hora
       *[other] Sincronizado hace { $count } horas
    }
panel-synced-days =
    { $count ->
        [one] Sincronizado hace { $count } día
       *[other] Sincronizado hace { $count } días
    }
panel-last-synced-now = Última sincronización: ahora mismo
panel-last-synced-minutes =
    { $count ->
        [one] Última sincronización: hace { $count } minuto
       *[other] Última sincronización: hace { $count } minutos
    }
panel-last-synced-hours =
    { $count ->
        [one] Última sincronización: hace { $count } hora
       *[other] Última sincronización: hace { $count } horas
    }
panel-last-synced-days =
    { $count ->
        [one] Última sincronización: hace { $count } día
       *[other] Última sincronización: hace { $count } días
    }
panel-sync-syncing = Sincronizando…
panel-sync-private-window = Las pestañas de las ventanas privadas no se guardan ni se sincronizan.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Las pestañas de las ventanas automatizadas no se guardan ni se sincronizan.
# The footer has room for a few words.
panel-sync-footer-stopped = Sincronización detenida
panel-sync-footer-unreachable = Carpeta inaccesible
panel-sync-footer-check-devices = Revise sus dispositivos
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Descartar
panel-sync-off-title = La sincronización está desactivada
panel-sync-stopped-title = Sincronización detenida
panel-sync-joining-title = Esperando la clave de sincronización
panel-sync-folder-missing-title = No se encuentra { $name }
panel-sync-folder-missing-title-unnamed = No se encuentra la carpeta de sincronización
panel-sync-folder-gone-title = Faltan los archivos de { -brand-short-name } en { $name }
panel-sync-folder-gone-title-unnamed = Faltan los archivos de { -brand-short-name } en la carpeta de sincronización
panel-sync-folder-denied-title = No se puede acceder a la carpeta de sincronización
panel-sync-folder-sign-in-title = No se puede iniciar sesión en la carpeta de sincronización
panel-sync-unpaired-title = Otro dispositivo está usando { $name }
panel-sync-unpaired-title-unnamed = Otro dispositivo está usando la carpeta de sincronización
panel-sync-newer-title = No se puede sincronizar con otro dispositivo
panel-sync-newer-own-title = No se puede sincronizar este dispositivo
panel-sync-clock-ahead-title = El reloj de { $device } va adelantado
panel-sync-clocks-title = Revise los relojes de sus dispositivos
panel-sync-key-unreadable-title = La sincronización necesita acceso
panel-sync-offline-title = No se puede acceder a { $name }
panel-sync-offline-title-unnamed = No se puede acceder a la carpeta de sincronización
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = El programa auxiliar de sincronización de { -brand-short-name } no responde

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = No puede cambiar los ajustes de sincronización mientras todas las ventanas abiertas sean privadas
panel-sync-not-ready-title = Los ajustes de sincronización aparecen cuando { -brand-short-name } ha abierto una ventana
# Shown while a sync folder the user chose is set up.
panel-sync-working = Configurando la sincronización con { $name }…
panel-sync-no-folder-detail = Sus Workspaces están solo en este dispositivo. Para sincronizar, elija una carpeta a la que puedan acceder todos los dispositivos.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Sus Workspaces se quedan en este dispositivo. { -brand-short-name } volverá a sincronizar cuando se pueda acceder a { $name }.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Sus Workspaces se quedan en este dispositivo. { -brand-short-name } sincronizará cuando se pueda acceder a { $name }.
panel-sync-helper-detail = Sus Workspaces se quedan en este dispositivo mientras { -brand-short-name } sigue intentándolo.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Conecte la unidad que contiene { $name }, o seleccione Cambiar… para elegir { $name } en su nueva ubicación.
panel-sync-folder-gone-detail = Si ha movido { $name }, elija la carpeta en su nueva ubicación. Si no, configure { $name } de nuevo.
panel-sync-folder-denied-page-title = { -brand-short-name } no puede abrir { $name }
panel-sync-folder-denied-detail = { -brand-short-name } necesita permiso para leer y escribir en { $name }.
panel-sync-sign-in-cloud-title = Inicie sesión de nuevo en { $service }
panel-sync-sign-in-cloud-detail = { $service } ha dejado de aceptar el inicio de sesión de { -brand-short-name }. Este dispositivo no puede sincronizar hasta que inicie sesión de nuevo en { $service }.
panel-sync-sign-in-server-title = El servidor { $server } no ha aceptado el inicio de sesión
panel-sync-sign-in-server-detail = Compruebe el nombre de usuario y la contraseña del servidor { $server }.
panel-sync-too-large-detail = Los archivos de { $name } son demasiado grandes para sincronizarlos. Elija otra carpeta.
panel-sync-key-gone-title = La sincronización está desactivada en este dispositivo
panel-sync-key-gone-detail = Este dispositivo no tiene clave de sincronización para los Workspaces de { $name }. Sus Workspaces están a salvo en este dispositivo.
panel-sync-key-sealed-title = { -brand-short-name } no puede desbloquear la clave de sincronización guardada en este dispositivo
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] El elemento del Llavero que abre lo que { -brand-short-name } guardó en este dispositivo falta o pertenece a otra copia de { -brand-short-name }, así que la sincronización está desactivada en este dispositivo.
        [win] El elemento del Administrador de credenciales de Windows que abre lo que { -brand-short-name } guardó en este dispositivo falta o pertenece a otra copia de { -brand-short-name }, así que la sincronización está desactivada en este dispositivo.
       *[other] El elemento del depósito de claves que abre lo que { -brand-short-name } guardó en este dispositivo falta o pertenece a otra copia de { -brand-short-name }, así que la sincronización está desactivada en este dispositivo.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] La sincronización necesita acceso al Llavero
        [win] La sincronización necesita acceso al Administrador de credenciales
       *[other] La sincronización necesita el depósito de claves
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Elija Permitir siempre cuando macOS pregunte.
        [win] Inténtelo de nuevo o reinicie este dispositivo.
       *[other] Desbloquee el depósito de claves cuando se le pida.
    }
panel-sync-joining-detail = Este dispositivo necesita la clave de sincronización de { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = El otro dispositivo tiene una clave de sincronización distinta. En el otro dispositivo, vaya a Ajustes › Sincronización y dispositivos › Añadir un dispositivo. Después, introduzca el código en este dispositivo.
panel-sync-newer-device-detail = { $device } tiene una versión más reciente de { -brand-short-name }, así que este dispositivo no puede sincronizar con { $device }. Actualice { -brand-short-name } en este dispositivo.
panel-sync-newer-devices-detail = { $devices } tienen una versión más reciente de { -brand-short-name }, así que este dispositivo no puede sincronizar con la versión más reciente. Actualice { -brand-short-name } en este dispositivo.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Otro dispositivo tiene una versión más reciente de { -brand-short-name }, así que este dispositivo no puede sincronizar con la versión más reciente. Actualice { -brand-short-name } en este dispositivo.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Una versión más reciente de { -brand-short-name } guardó los Workspaces de este dispositivo. Actualice { -brand-short-name } en este dispositivo para seguir sincronizando.
panel-sync-clock-ahead-detail = En { $device }, ponga la hora correcta.
panel-sync-clocks-detail = En cada uno de sus dispositivos, compruebe que el reloj muestra la hora correcta.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Mostrar detalles
panel-sync-now = Sincronizar ahora
panel-sync-try-again = Reintentar
panel-sync-enter-code = Introducir código…
panel-sync-restore = Restaurar desde una copia de seguridad…
panel-sync-choose-folder = Elegir carpeta…
panel-sync-choose-another = Elegir otra carpeta…
panel-sync-set-up-again = Configurar la carpeta de nuevo
panel-sync-sign-in-cloud-action = Iniciar sesión en { $service }…
panel-sync-edit-connection = Editar conexión…
panel-sync-start-over = Empezar de nuevo con otra clave de sincronización…
panel-sync-dismiss = Descartar
panel-sync-check-updates = Buscar actualizaciones…
panel-sync-stop-label = Dejar de sincronizar
panel-sync-stop-title = ¿Dejar de sincronizar con { $name }?
panel-sync-stop-body = Sus Workspaces se quedan en este dispositivo. Este dispositivo deja de sincronizar hasta que vuelva a elegir una carpeta de sincronización.
panel-sync-stop-body-server = Sus Workspaces se quedan en este dispositivo. Este dispositivo deja de sincronizar hasta que vuelva a elegir una carpeta de sincronización. { -brand-short-name } también olvida el inicio de sesión del servidor { $server }.
panel-sync-stop-body-cloud = Sus Workspaces se quedan en este dispositivo. Este dispositivo deja de sincronizar hasta que vuelva a elegir una carpeta de sincronización. { -brand-short-name } también olvida el inicio de sesión de { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Su disco está lleno.
panel-local-cause-denied = { -brand-short-name } no tiene permiso para guardar en su perfil.
panel-local-cause-disk = Hay un problema con su disco.
