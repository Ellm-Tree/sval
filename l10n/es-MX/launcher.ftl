# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Pestañas abiertas
launcher-section-favorites =
    .label = Pines y Favoritos
launcher-section-history =
    .label = Historial
launcher-section-suggestions =
    .label = Sugerencias de búsqueda

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Pestañas recientes

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Sitios frecuentes

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Búsquedas recientes

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Calculadora
launcher-section-convert =
    .label = Conversión
launcher-section-date =
    .label = Fecha
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Búsqueda
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Cálculos recientes

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, en { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Comandos de { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Ir a { $name }
launcher-command-go-to-workspace-synonyms = workspace, cambiar, espacio de trabajo, espacio, switch
launcher-command-go-to-workspace-description = Mostrar las pestañas del Workspace en esta ventana
launcher-command-next-workspace = Workspace siguiente
launcher-command-next-workspace-synonyms = cambiar workspace, cambiar de workspace, adelante, siguiente, espacio, switch workspace, space
launcher-command-next-workspace-description = Mostrar en esta ventana el siguiente Workspace de tu lista
launcher-command-previous-workspace = Workspace anterior
launcher-command-previous-workspace-synonyms = cambiar workspace, cambiar de workspace, atrás, atras, anterior, espacio, switch workspace, space
launcher-command-previous-workspace-description = Mostrar en esta ventana el Workspace anterior de tu lista
launcher-command-new-workspace = Nuevo Workspace
launcher-command-new-workspace-synonyms = agregar workspace, crear workspace, añadir workspace, espacio de trabajo, espacio, add workspace, space
launcher-command-new-workspace-description = Empezar un Workspace vacío para un nuevo conjunto de pestañas
launcher-command-rename-workspace = Renombrar Workspace
launcher-command-rename-workspace-synonyms = editar workspace, nombre, color, emoji, cambiar nombre, rename
launcher-command-rename-workspace-description = Cambiar el nombre, el color y el emoji de este Workspace
launcher-command-move-tab = Mover esta pestaña a…
launcher-command-move-tab-synonyms = enviar pestaña, mandar pestaña, workspace, mover, send tab
launcher-command-move-tab-description = Enviar la pestaña en la que estás a otro Workspace
launcher-command-rename-tab = Renombrar esta pestaña
launcher-command-rename-tab-synonyms = nombre, título, titulo, etiqueta, cambiar nombre, rename
launcher-command-rename-tab-description = Ponerle a la pestaña un nombre tuyo
launcher-command-remove-tab-name = Quitar el nombre de esta pestaña
launcher-command-remove-tab-name-synonyms = borrar nombre, restablecer nombre, deshacer renombrar, título de la página, titulo de la pagina, usar título
launcher-command-remove-tab-name-description = Volver a mostrar el título de la página en la pestaña
launcher-command-pin = Anclar esta pestaña
launcher-command-pin-synonyms = fijar, pin, conservar, pegar, keep, stick
launcher-command-pin-description = Convertir la pestaña en un pin arriba de tus pestañas en todos los Workspaces
launcher-command-pin-here = Anclar esta pestaña a este Workspace
launcher-command-pin-here-synonyms = fijar, pin, conservar, solo aquí, solo aqui, este workspace
launcher-command-pin-here-description = Convertir la pestaña en un pin arriba de tus pestañas solo en este Workspace
launcher-command-unpin = Mover este pin a Favoritos
launcher-command-unpin-synonyms = desanclar, desfijar, quitar pin, eliminar pin, favorito, unpin
launcher-command-unpin-description = Quitar el pin y conservar la página en Favoritos
launcher-command-add-favorite = Agregar a Favoritos
launcher-command-add-favorite-synonyms = marcador, marcadores, estrella, favorito, guardar página, guardar pagina, bookmark
launcher-command-add-favorite-description = Guardar la página en tus Favoritos
launcher-command-manage-favorites = Administrar Favoritos
launcher-command-manage-favorites-synonyms = marcadores, organizar, editar favoritos, biblioteca, bookmarks
launcher-command-manage-favorites-description = Mover, renombrar y eliminar muchos Favoritos a la vez
launcher-command-copy-address = Copiar dirección
launcher-command-copy-address-synonyms = url, enlace, link, liga, copiar enlace, copiar link, direccion
launcher-command-copy-address-description = Poner la dirección de la página en el portapapeles
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Dirección copiada
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Direcciones copiadas
launcher-command-copy-clean-address = Copiar dirección limpia
launcher-command-copy-clean-address-synonyms = url, enlace, link, liga, copiar enlace, enlace limpio, limpiar, rastreo, tracking, utm, direccion
launcher-command-copy-clean-address-description = Copiar la dirección de la página sin parámetros de rastreo
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Dirección limpia copiada
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Direcciones limpias copiadas
launcher-command-copy-markdown-link = Copiar enlace en Markdown
launcher-command-copy-markdown-link-synonyms = md, enlace, link, liga, copiar enlace, título, titulo
launcher-command-copy-markdown-link-description = Copiar el título y la dirección de la página como enlace de Markdown
launcher-command-unload-tab = Suspender esta pestaña
launcher-command-unload-tab-synonyms = dormir, descargar, memoria, liberar, suspender, descartar, unload, sleep
launcher-command-unload-tab-description = Liberar la memoria de la pestaña hasta que vuelvas a la pestaña
launcher-command-keep-tab-loaded = Mantener activa esta pestaña
launcher-command-keep-tab-loaded-synonyms = mantener cargada, nunca suspender, no dormir, despierta, memoria, segundo plano, keep awake
launcher-command-keep-tab-loaded-description = Impedir que { -brand-short-name } suspenda la pestaña
launcher-command-let-tab-unload = Permitir suspender esta pestaña
launcher-command-let-tab-unload-synonyms = mantener activa, mantener cargada, suspender, dormir, memoria, descargar, sleep
launcher-command-let-tab-unload-description = Dejar que { -brand-short-name } suspenda la pestaña para ahorrar memoria
launcher-command-duplicate = Duplicar pestaña
launcher-command-duplicate-synonyms = copiar pestaña, clonar, pestaña, pestana, duplicate
launcher-command-duplicate-description = Abrir una segunda copia de la página en una pestaña nueva
launcher-command-archive = Archivar esta pestaña
launcher-command-archive-synonyms = guardar, inactiva, después, despues, más tarde, mas tarde, archive
launcher-command-archive-description = Mover la pestaña a Historial › Pestañas archivadas
launcher-command-reopen-tab = Reabrir pestaña cerrada
launcher-command-reopen-tab-synonyms = deshacer cerrar, restaurar pestaña, pestaña cerrada, recuperar pestaña, undo close
launcher-command-reopen-tab-description = Recuperar la última pestaña que cerraste
launcher-command-mute = Silenciar pestaña
launcher-command-mute-synonyms = sonido, audio, silencio, callar, mute
launcher-command-mute-description = Apagar el sonido de la pestaña
launcher-command-unmute = Activar sonido de la pestaña
launcher-command-unmute-synonyms = sonido, audio, quitar silencio, unmute
launcher-command-unmute-description = Volver a activar el sonido de la pestaña
launcher-command-reader-view = Vista de lectura
launcher-command-reader-view-synonyms = lectura, artículo, articulo, leer, lector, reader
launcher-command-reader-view-description = Mostrar el artículo sin el resto del sitio alrededor
launcher-command-split-with = Dividir con…
launcher-command-split-with-synonyms = mosaico, lado a lado, sección, seccion, vista dividida, split, split view
launcher-command-split-with-description = Mostrar la pestaña junto a otra pestaña en un Split
launcher-command-close-split = Cerrar Split
launcher-command-close-split-synonyms = separar, deshacer split, terminar split, unsplit
launcher-command-close-split-description = Separar el Split en pestañas individuales
launcher-command-swap-panes = Intercambiar secciones
launcher-command-swap-panes-synonyms = invertir, voltear, cambiar lados, split
launcher-command-swap-panes-description = Cambiar de lado las dos pestañas del Split
launcher-command-toggle-panel = Mostrar u ocultar el panel del Workspace
launcher-command-toggle-panel-synonyms = barra lateral, panel, panel del workspace, pestañas, pestanas, sidebar
launcher-command-toggle-panel-description = Mostrar u ocultar la lista de tus pestañas a un lado de la ventana
launcher-command-enter-full-screen = Entrar a pantalla completa
launcher-command-enter-full-screen-synonyms = pantalla completa, presentación, presentacion, fullscreen
launcher-command-enter-full-screen-description = Llenar toda la pantalla con la ventana
launcher-command-exit-full-screen = Salir de pantalla completa
launcher-command-exit-full-screen-synonyms = pantalla completa, salir, restaurar, fullscreen
launcher-command-exit-full-screen-description = Regresar la ventana a su tamaño anterior
launcher-command-create-markup = Crear Markup
launcher-command-create-markup-synonyms = markup, anotar, anotación, anotacion, marcar, resaltar, nota, notas, comentario, comentar, pendiente, pendientes, tarea, to-do, todo, feedback
launcher-command-create-markup-description = Resaltar texto y anclar pendientes y comentarios a esta página
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Enlace copiado con las notas de Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Esta página tiene demasiadas notas o respuestas para compartir
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } puede compartir hasta { $notes } notas y { $replies } respuestas de una página.
launcher-command-exit-markup = Salir de Markup
launcher-command-exit-markup-synonyms = markup, anotar, marcar, listo, terminar, salir
launcher-command-exit-markup-description = Dejar de anotar esta página
launcher-command-enter-zero-g = Entrar a Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, barra de direcciones flotante, inmersivo, sin distracciones, concentración, concentracion, enfoque, cristal, focus
launcher-command-enter-zero-g-description = Ocultar el panel del Workspace y hacer flotar la barra de direcciones sobre la página
launcher-command-exit-zero-g = Salir de Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, barra de direcciones flotante, salir, restaurar, barra de herramientas
launcher-command-exit-zero-g-description = Regresar la barra de herramientas y el panel del Workspace a como los tenías antes de Zero-G
launcher-command-site-privacy = Privacidad y seguridad
launcher-command-site-privacy-synonyms = sitio, rastreadores, permisos, escudo, protecciones, trackers
launcher-command-site-privacy-description = Ver lo que { -brand-short-name } bloquea en el sitio y cambiar las protecciones del sitio
launcher-command-site-settings = Configuración del sitio
launcher-command-site-settings-synonyms = permisos, cámara, camara, micrófono, microfono, ubicación, ubicacion, notificaciones, multimedia, reproducción automática, autoplay, javascript, ajustes del sitio
launcher-command-site-settings-description = Elegir lo que el sitio puede usar, como la cámara y tu ubicación
launcher-command-style-site = Aplicar Colorshift a este sitio
launcher-command-style-site-synonyms = colorshift, estilo, boost, colores, modo oscuro, dark mode, fuente, letra, tema, apariencia
launcher-command-style-site-description = Cambiar los colores y los tipos de letra del sitio
launcher-command-clear-site-data = Borrar datos del sitio
launcher-command-clear-site-data-synonyms = cookies, cerrar sesión, cerrar sesion, olvidar sitio
launcher-command-clear-site-data-description = Eliminar las cookies y los datos almacenados del sitio
launcher-command-block-javascript = Bloquear JavaScript
launcher-command-block-javascript-description = Impedir que se ejecuten scripts en el sitio
launcher-command-allow-javascript = Permitir JavaScript
launcher-command-allow-javascript-description = Dejar que se ejecuten scripts en el sitio otra vez
launcher-command-javascript-synonyms = js, scripts, javascript
launcher-command-give-back = Devolver el Workspace
launcher-command-give-back-synonyms = agente, devolver el control, regresar
launcher-command-give-back-description = Devolver el Workspace al agente al que le quitaste el control
launcher-command-agent-settings = Ajustes de acceso de agentes
launcher-command-agent-settings-synonyms = agentes, mcp, vincular, vinculación, vinculacion, emparejar, ia
launcher-command-agent-settings-description = Activar el acceso de agentes, conectar apps de IA y elegir lo que puede hacer cada agente vinculado
launcher-command-settings-general = Ajustes generales
launcher-command-settings-general-description = Hacer de { -brand-short-name } tu navegador predeterminado, y cambiar la página de inicio, los idiomas y el rendimiento
launcher-command-settings-appearance = Ajustes de apariencia
launcher-command-settings-appearance-description = Cambiar el tema, la distribución de la ventana, la barra de direcciones, el zoom, los tipos de letra y el contraste
launcher-command-settings-tabs = Ajustes de pestañas
launcher-command-settings-tabs-description = Cambiar cuándo se archivan las pestañas inactivas y cómo cambias de pestaña
launcher-command-settings-links = Ajustes de enlaces
launcher-command-settings-links-description = Elegir dónde se abren los enlaces de otras apps y los de las páginas
launcher-command-settings-search = Ajustes de búsqueda y Launcher
launcher-command-settings-search-description = Elegir tu motor de búsqueda y lo que sugiere el Launcher
launcher-command-settings-downloads = Ajustes de descargas
launcher-command-settings-downloads-description = Elegir dónde se guardan los archivos y con qué se abre cada tipo de archivo
launcher-command-settings-privacy = Ajustes de privacidad y protección
launcher-command-settings-privacy-description = Cambiar el bloqueo de anuncios y rastreadores, la protección contra huellas digitales y las conexiones seguras
launcher-command-settings-history = Ajustes de historial y datos
launcher-command-settings-history-description = Elegir lo que { -brand-short-name } recuerda, y borrar cookies y datos de sitios
launcher-command-settings-passwords = Ajustes de contraseñas
launcher-command-settings-passwords-description = Elegir tu administrador de contraseñas y administrar claves de seguridad
launcher-command-settings-sites = Ajustes de sitios
launcher-command-settings-sites-description = Ver y cambiar lo que puede usar cada sitio
launcher-command-settings-sync = Ajustes de sincronización y dispositivos
launcher-command-settings-sync-description = Sincronizar tus Workspaces y ver tus dispositivos
launcher-command-settings-keyboard = Ajustes de atajos de teclado
launcher-command-settings-keyboard-description = Ver y cambiar los atajos de teclado de { -brand-short-name }
launcher-command-settings-synonyms = preferencias, opciones, configuración, configuracion, ajustes, settings
launcher-command-downloads = Descargas
launcher-command-downloads-synonyms = archivos, descargados, downloads
launcher-command-downloads-description = Ver los archivos que has descargado
launcher-command-extensions = Extensiones
launcher-command-extensions-synonyms = complementos, add-ons, addons, plugins
launcher-command-extensions-description = Agregar, eliminar y configurar tus extensiones
launcher-command-new-peek = Nueva ventana Peek
launcher-command-new-peek-synonyms = peek, desechable, temporal
launcher-command-new-peek-description = Abrir un Peek vacío para una página que no vas a guardar en un Workspace
launcher-command-private-window = Nueva ventana privada
launcher-command-private-window-synonyms = incógnito, incognito, navegación privada, navegacion privada, privado
launcher-command-private-window-description = Navegar sin que queden historial ni cookies cuando cierres la ventana
launcher-command-print = Imprimir
launcher-command-print-synonyms = impresora, print
launcher-command-print-description = Enviar la página a una impresora
launcher-command-save-pdf = Guardar como PDF
launcher-command-save-pdf-synonyms = pdf, exportar
launcher-command-save-pdf-description = Abrir la vista previa de impresión, lista para guardar la página como PDF
launcher-command-screenshot = Hacer captura de pantalla
launcher-command-screenshot-synonyms = captura, capturar, pantallazo, screenshot
launcher-command-screenshot-description = Capturar toda la página o una parte como imagen
launcher-command-translate = Traducir texto
launcher-command-translate-synonyms = idioma, traducción, traduccion, traductor
launcher-command-translate-description = Abrir una pestaña que traduce el texto que escribas o pegues
launcher-command-clear-history = Borrar historial
launcher-command-clear-history-synonyms = eliminar historial, limpiar historial, olvidar, caché, cache, cookies
launcher-command-clear-history-description = Elegir qué historial, cookies y caché eliminar
launcher-command-restart = Reiniciar { -brand-short-name }
launcher-command-restart-synonyms = reiniciar, relanzar, reboot
launcher-command-restart-description = Cerrar y volver a abrir { -brand-short-name } con tus pestañas
launcher-command-inspect = Inspeccionar página
launcher-command-inspect-synonyms = devtools, herramientas de desarrollo, herramientas para desarrolladores, inspector
launcher-command-inspect-description = Abrir las herramientas para desarrolladores en la página
launcher-command-view-source = Ver código fuente de la página
launcher-command-view-source-synonyms = código fuente, codigo fuente, fuente, html
launcher-command-view-source-description = Mostrar el HTML de la página
launcher-command-color-picker = Selector de color
launcher-command-color-picker-synonyms = color, cuentagotas, gotero, eyedropper
launcher-command-color-picker-description = Tomar un color de cualquier parte de la página
launcher-command-history = Historial
launcher-command-history-synonyms = visitadas, páginas anteriores, paginas anteriores, archivo, history
launcher-command-history-description = Buscar en las páginas que has visitado

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Elige un Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Elige una pestaña
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Pestañas
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Actual
launcher-choice-new-workspace = Nuevo Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Nuevo Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Atrás
    .title = Atrás

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Abrir
launcher-hint-search = Buscar
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Abrir en una pestaña nueva
launcher-hint-search-new-tab = Buscar en una pestaña nueva
launcher-hint-switch-tab = Ir a la pestaña
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Ir a { $workspace }
launcher-hint-pin = Ir al pin
launcher-hint-favorite = Ir al favorito
launcher-hint-run = Ejecutar
launcher-hint-choose = Elegir
launcher-hint-move-here = Mover aquí
launcher-hint-split = Dividir
launcher-hint-create = Crear
# On the answer card, which Enter copies.
launcher-hint-copy = Copiar
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Usar

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Elegir
launcher-foot-open = Abrir
launcher-foot-new-tab = Pestaña nueva
launcher-foot-new-peek = Nuevo Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Abrir el Workspace en una ventana nueva
launcher-foot-split = Dividir
launcher-foot-split-with-tab = Dividir con esta pestaña
launcher-foot-remove = Quitar
launcher-foot-runs-anywhere = Ejecuta este comando desde cualquier lugar
launcher-foot-no-shortcut = Sin atajo
launcher-foot-opens-list = Abre una lista
launcher-foot-back = Atrás
launcher-foot-close = Cerrar
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Otras formas
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Cálculos recientes

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Copiar
    .aria-label = Copiar respuesta
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Copiado
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Termina la operación para actualizar la respuesta

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binario
launcher-answer-form-fraction = Fracción
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Redondeado
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Cient.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Semanas
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Días hábiles

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Longitud
launcher-answer-kind-mass = Peso
launcher-answer-kind-speed = Velocidad
launcher-answer-kind-angle = Ángulo
launcher-answer-kind-force = Fuerza
launcher-answer-kind-temperature = Temperatura
launcher-answer-kind-timezone = Zona horaria
launcher-answer-kind-data = Tamaño de datos

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] día
       *[other] días
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } semana
       *[other] { $weeks } semanas
    }, { $days ->
        [one] { $days } día
       *[other] { $days } días
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, en el Workspace de { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Busca, ve a una pestaña o ejecuta un comando

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Abrir el Launcher
launcher-keys-new-tab = Abrir en una pestaña nueva
launcher-keys-new-peek = Abrir en un Peek
launcher-keys-split = Abrir junto a esta pestaña en un Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Consejo: presiona <kbd>{ $key }</kbd> para buscar, cambiar de pestaña o ejecutar un comando.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Elige lo que el Launcher muestra mientras escribes, y cuántas filas de cada cosa. Arrastra una fila para cambiar el orden.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Filas de { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } envía lo que escribes a tu motor de búsqueda predeterminado.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Cosas que { -brand-short-name } puede hacer, como Nuevo Workspace o Copiar dirección limpia.
# The switch under Search suggestions.
launcher-settings-private = Mostrar sugerencias de búsqueda también en ventanas privadas
