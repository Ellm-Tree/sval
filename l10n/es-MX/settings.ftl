# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Ajustes
# The name of the list of categories, said by a screen reader.
settings-page-nav = Ajustes
# The search field's name and the words in it while it is empty.
settings-page-search = Buscar en Ajustes
# The name of the button that opens the user's Sval Card.
settings-page-card = Tu tarjeta de { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Ningún ajuste coincide
settings-page-no-results-body = Revisa la ortografía, o prueba con otra palabra.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Avanzado

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Cancelar
# Adds the item typed into a row that adds to a list.
settings-ui-add = Agregar
# Beside a line that says what just changed.
settings-ui-undo = Deshacer
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } de { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Volver a { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = General
settings-pane-appearance = Apariencia
settings-pane-tabs = Pestañas
settings-pane-links = Enlaces
settings-pane-search = Búsqueda y Launcher
settings-pane-downloads = Descargas
settings-pane-privacy = Privacidad y protección
settings-pane-browsing-data = Historial y datos
settings-pane-passwords = Contraseñas
settings-pane-sites = Sitios
settings-pane-extensions = Extensiones
settings-pane-agents = Agentes
settings-pane-devices = Sincronización y dispositivos
settings-pane-keyboard = Atajos de teclado
settings-pane-about = Acerca de { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Historial

## Headings over a group of a category's sections

settings-heading-accessibility = Accesibilidad
settings-heading-blocking = Bloqueo y rastreo
settings-heading-connections = Conexiones
settings-heading-warnings = Advertencias

## General: Default browser

settings-default-is = { -brand-short-name } es tu navegador predeterminado.
settings-default-is-not = { -brand-short-name } no es tu navegador predeterminado.
settings-default-keywords = navegador predeterminado revisar comprobar default browser
settings-default-check-label = Revisar cuando se inicie { -brand-short-name }
settings-default-check-description = Si otro navegador se volvió el predeterminado, { -brand-short-name } pregunta si quieres volver a cambiarlo.

## General: New tabs

settings-new-tabs-label = Pestañas nuevas
settings-new-tabs-description = Un Workspace sin pestañas también empieza con una pestaña nueva.
settings-new-tabs-keywords = página de inicio pagina inicio nueva pestaña pestana ventana en blanco dirección direccion home homepage new tab
settings-new-tabs-open-with = Las pestañas nuevas se abren con
# The page Sval shows in a new tab.
settings-new-tabs-home = Inicio de { -brand-short-name }
settings-new-tabs-blank = Una página en blanco
settings-new-tabs-custom = Una página que tú elijas
settings-new-tabs-address = La dirección de la página
settings-new-tabs-favorites = Mostrar pines en Inicio de { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Confirmaciones
settings-confirmations-keywords = salir cerrar advertir confirmar preguntar pestañas pestanas quit
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Preguntar antes de salir con { $key }
settings-confirmations-many-tabs = Preguntar antes de abrir muchas pestañas a la vez

## General: Sval's language, Website language and Spelling

settings-language-label = Idioma de { -brand-short-name }
settings-language-description = El idioma de los menús, los mensajes y las notificaciones de { -brand-short-name }.
settings-language-preferred = Idioma
settings-language-keywords = idioma lenguaje configuración regional traducción traduccion language locale
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } está descargando { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } no pudo descargar { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } no pudo cargar los demás idiomas.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Intentar de nuevo
settings-website-language-label = Idioma de los sitios web
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Los sitios web que vienen en varios idiomas usan el primer idioma de esta lista. Para que los sitios web puedan recurrir a los demás, activa Decirles a los sitios todos tus idiomas en Privacidad y protección › Huellas digitales.
settings-website-language-keywords = idioma lenguaje configuración regional sitios web páginas paginas language locale
settings-website-language-order = Idiomas, en orden
settings-website-language-add = Agregar idioma
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Agregar un idioma
settings-website-language-add-placeholder = Buscar idiomas
settings-website-language-add-none = Ningún idioma coincide.
settings-spelling-label = Ortografía
settings-spelling-keywords = ortografía ortografia corrector revisar diccionario diccionarios spell check
settings-spelling-installed = Diccionarios instalados
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Viene con { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Eliminar { $name }
settings-spelling-more = Obtener más diccionarios

## General: Media

settings-media-pip-label = Mostrar el botón de Picture-in-Picture en los videos
settings-media-pip-description = Picture-in-Picture reproduce un video en una ventana pequeña que se queda encima de tus otras ventanas.
settings-media-pip-switching = Pasar a Picture-in-Picture un video en reproducción cuando cambies de pestaña
settings-media-drm-label = Reproducir video protegido contra copia (DRM)
settings-media-drm-description = Los servicios de streaming como Netflix necesitan DRM para reproducir video. { -brand-short-name } descarga el software Widevine de Google cuando activas DRM.
settings-media-keys-label = Controlar lo que se reproduce con las teclas multimedia
settings-media-keys-description = Las teclas de reproducir, pausar y saltar de tu teclado o de tus audífonos funcionan en { -brand-short-name }, incluso mientras estás en otra app.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = Elige claro u oscuro para { -brand-short-name } y para los sitios web que tienen versión oscura.
settings-theme-follow-system = Igual que el sistema
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Usar los colores del tema de Omarchy
settings-theme-omarchy-description = Las ventanas de { -brand-short-name } parten del fondo de tu tema de Omarchy y se funden con el color de cada Workspace.
settings-theme-transparency-label = Mostrar la transparencia de los Workspaces
settings-theme-transparency-description = Desactiva este ajuste para que las ventanas, los menús y los cuadros de diálogo de { -brand-short-name } sean sólidos en este dispositivo, y así { -brand-short-name } use menos el chip gráfico.
settings-theme-manage = Administrar temas

## Appearance: Accessibility

settings-text-size-label = Tamaño del texto
settings-text-size-description = Elige qué tan grande es el texto en las ventanas, los menús y los cuadros de diálogo de { -brand-short-name }. Los sitios web conservan su tamaño.
settings-text-size-keywords = más grande mas grande letra fuente tamaño tamano accesibilidad bigger font
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Zoom
settings-zoom-description = Los sitios web se abren con este tamaño.
settings-zoom-default = Zoom predeterminado
settings-fonts-label = Tipos de letra
settings-fonts-description = Los sitios web usan este tipo de letra y este tamaño cuando no eligen los suyos.
settings-fonts-font = Tipo de letra
settings-fonts-size = Tamaño
settings-fonts-more = Más ajustes de tipos de letra
settings-colors-label = Colores y enlaces
settings-colors-description = Para tener un contraste más constante, { -brand-short-name } puede mostrar todos los sitios web con los colores que tú elijas.
settings-colors-replace = Reemplazar los colores de los sitios web con los tuyos
settings-colors-replace-auto = Solo cuando tu sistema pida más contraste
settings-colors-replace-never = Nunca
settings-colors-replace-always = Siempre
settings-colors-choose = Elegir colores…
settings-scrolling-label = Desplazamiento
settings-scrolling-keywords = desplazamiento suave automático automatico scroll smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Usar desplazamiento automático
settings-scrolling-autoscroll-description = Haz clic con el botón central del mouse en una página y luego mueve el puntero para desplazarte.
settings-keyboard-nav-label = Teclado en páginas web
settings-keyboard-nav-keywords = tecla tab tabulador foco teclas de cursor flechas buscar al escribir caret
settings-keyboard-nav-caret-label = Recorrer las páginas con un cursor de texto
settings-keyboard-nav-caret-description = Las teclas de flecha mueven un cursor por el texto de la página, como en un documento.
settings-keyboard-nav-find-typing = Buscar texto en la página en cuanto empieces a escribir

## Search and Launcher

settings-search-before-label = Antes de que escribas
settings-search-before-description = Elige lo que el Launcher muestra junto con tus pestañas recientes antes de que escribas.
settings-search-before-keywords = barra de direcciones launcher vacío vacio sitios frecuentes recientes address bar
settings-search-before-frequent = Sitios frecuentes
settings-search-before-recent = Búsquedas recientes
settings-search-engines-label = Motores de búsqueda
settings-search-engines-description = Para buscar con otro motor, escribe en el Launcher la palabra clave del motor y luego tu búsqueda.
settings-search-engines-keywords = motor de búsqueda busqueda predeterminado buscador atajos palabras clave search engine
settings-search-engines-default = Motor de búsqueda predeterminado

## Downloads

settings-downloads-folder-label = Guardar descargas
settings-downloads-folder-description = { -brand-short-name } guarda las descargas en esta carpeta.
settings-downloads-always-ask = Preguntar dónde guardar cada archivo
settings-file-types-label = Archivos y apps
settings-file-types-description = Elige lo que { -brand-short-name } hace con cada tipo de archivo, y con los enlaces que abren otra app, como los enlaces de correo.
settings-file-types-other = Para cualquier otro tipo de archivo
settings-file-types-other-save = Guardar el archivo
settings-file-types-other-ask = Preguntar si abrir o guardar el archivo

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Conexiones seguras
settings-https-description = Una conexión segura impide que otras personas en tu red lean o cambien una página. Preguntar antes de que un sitio cargue sin conexión segura se llama modo solo HTTPS.
settings-https-ask = Preguntar antes de cargar un sitio que no tiene conexión segura
settings-https-ask-every-window = En todas las ventanas
settings-https-ask-private = Solo en ventanas privadas
settings-https-ask-never = Nunca
settings-https-ask-never-description = { -brand-short-name } de todos modos usa una conexión segura para algunos sitios.
settings-https-exceptions = Sitios que pueden cargar sin conexión segura
settings-dangerous-label = Sitios y descargas peligrosos
settings-dangerous-description = { -brand-short-name } compara los sitios y las descargas con listas de estafas y software dañino conocidos.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Con cualquiera de estos ajustes desactivado, tienes menos protección contra estafas, sitios dañinos y descargas peligrosas.
settings-dangerous-sites = Bloquear sitios peligrosos y fraudulentos
settings-dangerous-downloads = Bloquear descargas peligrosas
settings-dangerous-uncommon = Advertir sobre software no deseado y poco común

## History and data: History

settings-history-label = Historial
settings-history-description = Elige lo que { -brand-short-name } recuerda después de que lo cierras.
settings-history-remember = Recordar el historial
settings-history-custom = Recordar solo lo que tú elijas
settings-history-never = Nunca recordar el historial
settings-history-never-description = { -brand-short-name } deja de guardar las páginas que visitas, tus descargas y lo que escribes en cuadros de búsqueda y formularios. El historial ya guardado se queda hasta que lo borres.
settings-history-choices-label = Lo que { -brand-short-name } recuerda
settings-history-choices-description = Elige si { -brand-short-name } guarda tu historial de navegación, de descargas, de búsquedas y de formularios.

## Privacy and protection: Advanced

settings-certificates-label = Certificados
settings-certificates-description = Un certificado demuestra que una conexión segura llega al sitio web real.
settings-certificates-third-party-label = Confiar en los certificados raíz instalados en este dispositivo
settings-certificates-third-party-description = El software de seguridad y los lugares de trabajo instalan sus propios certificados para revisar las conexiones seguras.
settings-proxy-label = Proxy
settings-proxy-description = Un proxy se coloca entre { -brand-short-name } e internet, como el que opera tu lugar de trabajo.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Instalación de actualizaciones
settings-help-label = Ayuda
settings-help-docs = Documentación de { -brand-short-name }
settings-help-privacy = Política de privacidad
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval en Reddit
settings-help-bluesky = { -brand-short-name } en Bluesky
settings-import-export-label = Importar y exportar
settings-import-export-description = Trae tus pestañas, Favoritos e historial de otro navegador, o llévalos a otro navegador.

## General: Battery and performance

settings-battery-label = Batería y rendimiento
settings-battery-keywords = ahorro de batería bateria energía energia conectado desconectado rendimiento aceleración de hardware aceleracion battery saver power
settings-battery-saver-label = Activar Ahorro de batería
settings-battery-saver-description = Ahorro de batería hace que tu batería dure más. Mientras Ahorro de batería está activado, { -brand-short-name } dibuja menos cuadros en una pantalla rápida, hace más lentas las pestañas en segundo plano y suspende un Workspace 30 minutos después de que sales de él.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Cuando este dispositivo use la batería
settings-battery-saver-always = Siempre
settings-battery-saver-never = Nunca
settings-battery-acceleration-label = Usar aceleración de hardware
settings-battery-acceleration-description = { -brand-short-name } dibuja las páginas y el video con el chip gráfico de este dispositivo. Si las páginas se ven mal o el video se traba, desactiva la aceleración de hardware y reinicia { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Ahorro de batería está activado
settings-battery-notice-body = { -brand-short-name } dibuja menos cuadros en una pantalla rápida, hace más lentas las pestañas en segundo plano y suspende un Workspace 30 minutos después de que sales de él.
settings-battery-notice-settings = Ajustes de Ahorro de batería
settings-battery-notice-off = Desactivar por ahora

## Appearance: Workspace panel

settings-panel-label = Panel del Workspace
settings-panel-description = El panel del Workspace es donde están tus pestañas y grupos.
settings-panel-keywords = panel lado izquierda derecha borde pines filas líneas lineas side left right
settings-panel-side-label = Lado de la ventana
settings-panel-side-left = Izquierda
settings-panel-side-right = Derecha
settings-panel-side-failed = No se pudo mover el panel del Workspace.
settings-panel-reveal-label = Mostrar el panel del Workspace oculto en el borde de la ventana
settings-panel-reveal-description = Deja el puntero en el borde de la ventana para que el panel del Workspace regrese.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Dejar el puntero en el borde también es la forma de llegar a la barra de herramientas con el mouse mientras el panel del Workspace está oculto.
settings-panel-pins-rows = Filas de pines que se muestran

## Appearance: Workspace switcher

settings-switcher-label = Selector de Workspaces
settings-switcher-description = El selector está en la parte superior del panel del Workspace y te lleva de un Workspace a otro.
settings-switcher-keywords = selector tira menú menu nombres desplazar workspaces switcher strip
settings-switcher-show-as = Mostrar tus Workspaces como
settings-switcher-menu = Menú
settings-switcher-menu-description = Un botón con el nombre del Workspace en el que estás, que abre la lista de tus Workspaces.
settings-switcher-strip = Tira
settings-switcher-strip-description = Una fila con todos tus Workspaces.
settings-switcher-names-label = Nombres de los Workspaces en la tira
settings-switcher-names-all = Todos los Workspaces
settings-switcher-names-current = Solo el Workspace actual
settings-switcher-names-none = Ninguno
settings-switcher-names-none-description = Apunta al ícono de un Workspace para ver el nombre del Workspace.
settings-switcher-name-place-label = Dónde va el nombre de un Workspace
settings-switcher-name-place-below = Debajo del ícono
settings-switcher-name-place-beside = Junto al ícono
settings-switcher-wheel-label = Al desplazarte sobre la tira con un mouse o un trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Se desliza la tira
settings-switcher-wheel-switch = Se cambia de Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Barra de direcciones y barra de herramientas
settings-toolbar-keywords = dirección direccion barra de herramientas zero-g flotante pantalla completa address toolbar
settings-toolbar-place-label = Dónde van la barra de direcciones y la barra de herramientas
settings-toolbar-place-above = En la parte superior de la ventana
settings-toolbar-place-above-description = La barra de direcciones y los botones de la barra de herramientas van en una fila en la parte superior de la ventana.
settings-toolbar-place-panel = En el panel del Workspace
settings-toolbar-place-panel-description = La barra de direcciones y los botones de la barra de herramientas van en la parte superior del panel del Workspace, y la página ocupa toda la altura de la ventana.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = El panel del Workspace se oculta, y la barra de direcciones y los controles del sitio flotan en una barra de cristal sobre la parte superior de la página.
settings-toolbar-fullscreen-autohide = Ocultar la barra de herramientas en pantalla completa

## Appearance: Addresses in the address bar

settings-address-display-label = Direcciones en la barra de direcciones
settings-address-display-keywords = dirección direccion url dominio ruta completa términos terminos de búsqueda busqueda address
settings-address-display-how-much = Qué tanto de la dirección de una página se muestra
settings-address-display-domain = Nombre del sitio
settings-address-display-path = Sitio y ruta
settings-address-display-full = Dirección completa
settings-address-display-search-terms = En una página de resultados de búsqueda, mostrar tus palabras de búsqueda en lugar de la dirección

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Botones de la barra de direcciones
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Elige los botones que están en la barra de direcciones en todos los sitios. También puedes anclar un botón desde el menú Configuración del sitio.
settings-address-pins-keywords = anclar fijar pin barra de herramientas botones javascript snip recortar eliminar quitar markup colorshift dirección limpia direccion limpia
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Activa o desactiva JavaScript para el sitio en el que estás, y luego recarga la pestaña.
settings-address-pin-remove = Eliminar de este sitio
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Elimina una parte de un sitio cada vez que lo visitas, como una regla en Mis filtros.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Elimina una parte de la página abierta hasta que recargues.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Agrega pendientes, comentarios y resaltados a la página y compártelos.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Cambia cómo se ve para ti el sitio en el que estás.
settings-address-pin-clean-address = Copiar dirección limpia
settings-address-pin-clean-address-description = Copia la dirección de la página sin los códigos de rastreo que los sitios agregan a los enlaces.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = El ajuste Reducir transparencia de macOS está activado.
settings-transparency-system-windows = El ajuste Efectos de transparencia de Windows está desactivado.
settings-transparency-system-linux = El ajuste de contraste alto de tu escritorio está activado.
settings-transparency-unsupported-windows = La transparencia necesita Windows 11 versión 22H2 o posterior.
settings-transparency-unsupported-linux = La transparencia no funciona en tu escritorio de Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = La transparencia está desactivada en este dispositivo.

## Tabs: Idle tabs

settings-archive-label = Pestañas inactivas
# "Archived Tabs" is a part of the History window.
settings-archive-description = Las pestañas que no has usado en ningún dispositivo salen de su Workspace. Encontrarás las pestañas en Historial, en Pestañas archivadas.
settings-archive-keywords = archivar archivo pestañas pestanas inactivas cerrar automáticamente automaticamente sin usar grupos splits nunca archive idle
settings-archive-tabs = Archivar las pestañas inactivas de los Workspaces
# A menu of the four times below follows this label.
settings-archive-tabs-after = Una pestaña está inactiva después de
settings-archive-tabs-after-12h = 12 horas
settings-archive-tabs-after-24h = 24 horas
settings-archive-tabs-after-7d = 7 días
settings-archive-tabs-after-30d = 30 días
settings-archive-groups-label = Archivar también las pestañas de grupos y Splits
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Una pestaña que pongas en Nunca archivar se queda en su Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Conservar las pestañas archivadas durante
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } día
       *[other] { $days } días
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Archivar los Peeks inactivos
# A menu of the four times below follows this label.
settings-archive-peeks-after = Un Peek está inactivo después de
settings-archive-peeks-after-hour = 1 hora
settings-archive-peeks-after-six-hours = 6 horas
settings-archive-peeks-after-day = 1 día
settings-archive-peeks-after-week = 1 semana

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feeds
settings-feeds-keywords = satellite feeds rss atom leer leídas leidas ocultar publicaciones posts
settings-feeds-hide-read = Ocultar las publicaciones RSS después de leerlas

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Cambiar de pestaña y de Workspace
settings-tab-switching-keywords = pestaña pestana vista previa apuntar ctrl tab recientes deslizar workspaces preview hover swipe
settings-tab-switching-preview-label = Mostrar una vista previa cuando apuntas a una pestaña
settings-tab-switching-preview-description = La vista previa también aparece cuando llegas a una pestaña con el teclado.
settings-tab-switching-recent-label = { $keys } cambia a las pestañas usadas recientemente
settings-tab-switching-recent-description = Mantén presionada la primera tecla y presiona Tab otra vez para ir más atrás. Cuando este ajuste está desactivado, { $keys } va a la siguiente pestaña del Workspace.
settings-tab-switching-swipe-label = Deslizar de lado sobre el panel del Workspace para cambiar de Workspace
settings-tab-switching-swipe-description = Desliza a la izquierda o a la derecha con dos dedos, o desplázate de lado con el mouse, y cada movimiento cambia la ventana un Workspace. Para usar la rueda principal del mouse, mantén presionada Mayús mientras te desplazas.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Comando
settings-keyboard-column-shortcut = Atajo
settings-keyboard-column-actions = Acciones
# The buttons beside a shortcut.
settings-keyboard-change = Cambiar
settings-keyboard-cancel = Cancelar
settings-keyboard-clear = Borrar
settings-keyboard-reset = Restablecer
# In a shortcut's place for a command that has none.
settings-keyboard-none = Ninguno
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Desactivado
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Nuevo atajo para { $command }
settings-keyboard-new-shortcut-placeholder = Presiona la nueva tecla
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nuevo clic para { $command }
settings-keyboard-new-click-placeholder = Mantén presionadas las teclas y haz clic aquí
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = No es una tecla de atajo

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = El clic central abre una pestaña nueva
settings-keyboard-click-menu = { $click } abre el menú contextual
settings-keyboard-click-tab = { $click } abre una pestaña nueva
settings-keyboard-click-peek = { $click } abre un Peek
settings-keyboard-click-other = { $click } no puede abrir un Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = ¿Pasar { $shortcut } a { $command }?
settings-keyboard-conflict-body = { $shortcut } es el atajo de { $other }, que se quedará sin atajo.
settings-keyboard-conflict-ok = Pasar atajo

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = ¿Restablecer todos los atajos?
settings-keyboard-reset-all-body = Todos los atajos que cambiaste regresan al valor predeterminado de { -brand-short-name }.
settings-keyboard-reset-all-ok = Restablecer todos
# The button that asks the question.
settings-keyboard-reset-all = Restablecer todos los atajos
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Tus extensiones agregan estos atajos.

## Links: Links from other apps

settings-links-apps-label = Enlaces de otras apps
settings-links-apps-keywords = peek enlaces externos links advertir recargar aislado archivar inactivo
settings-links-peek-label = Abrir los enlaces de otras apps en un Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Un Peek se abre en una ventana pequeña sobre la app y no forma parte de ningún Workspace. Para conservar la página, abre la página en un Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Los enlaces de otras apps se abren como una pestaña nueva en la ventana que está al frente.
settings-links-peek-warn-label = Advertir antes de que se recargue la página de un Peek
settings-links-peek-warn-description = La página de un Peek tiene que recargarse para abrirse en un Workspace con sesiones distintas, como un Workspace aislado. La página pierde lo que escribiste, y puede que tengas que iniciar sesión de nuevo.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Enlaces en las páginas
settings-links-pages-keywords = quick peek pines pins pestaña nueva pestana segundo plano foco new tab
settings-links-quick-peek-label = Abrir un enlace en un Quick Peek con { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = El enlace se abre sobre la pestaña actual, con las sesiones de la pestaña. Para cambiar el clic, ve a Ajustes › Atajos de teclado.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Cuando este interruptor está desactivado, { $click } funciona igual que sin { -brand-short-name }.
settings-links-pins-quick-peek = Abrir los enlaces de un pin en un Quick Peek cuando un enlace lleva a otro sitio o abre una pestaña nueva
settings-links-switch-to-new-tabs = Cuando un enlace se abra en una pestaña nueva, cambiar a la pestaña nueva

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Una regla envía los enlaces de un sitio que vienen de otras apps al Workspace que elijas. Un enlace que coincide se abre en un Peek con las sesiones del Workspace, y el botón del Peek pasa la página al Workspace. Cuando los Peeks están desactivados o la regla tiene activado Omitir el Peek, el enlace se abre como una pestaña nueva en el Workspace. { -brand-short-name } usa la primera regla que coincide.
settings-links-rules-keywords = reglas enrutar enviar acoplar workspace rules dock docking
settings-links-rules-empty-title = Aún no hay reglas
settings-links-rules-empty-body = Agrega una regla para enviar a un Workspace los enlaces de un sitio que vienen de otras apps.
# The name of the list of rules.
settings-links-rules-list = Reglas, en orden
settings-links-rules-add = Agregar regla

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Sitio
settings-links-rule-kind-contains = La dirección contiene
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Mover la regla { $number }, { $value }
settings-links-rule-edit = Editar la regla { $number }
settings-links-rule-edit-tooltip = Editar regla
settings-links-rule-delete = Eliminar la regla { $number }
settings-links-rule-delete-tooltip = Eliminar regla
settings-links-rule-deleted = Se eliminó la regla { $number }, { $rule }.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Esta regla nunca se aplica.
settings-links-rule-never-applies-why = La regla { $number }, { $rule }, siempre coincide primero.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Se abre como pestaña
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Aislado: los sitios de este Workspace no pueden ver las sesiones de otros Workspaces
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Sin Workspace
settings-links-rule-no-workspace-peek = El Workspace de esta regla se eliminó. Elige otro Workspace, o los enlaces se abrirán en un Peek.
settings-links-rule-no-workspace-tab = El Workspace de esta regla se eliminó. Elige otro Workspace, o los enlaces se abrirán como una pestaña nueva en la ventana que está al frente.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Sitio o parte de una dirección
settings-links-form-add-name = Agregar una regla
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Coincidir por
settings-links-form-open-in = Abrir en
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Elige un Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (aislado)
settings-links-rule-skip-peek = Omitir el Peek
settings-links-form-save = Guardar
settings-links-form-hint-site = Escribe un sitio, como notion.so, o pega una dirección.
settings-links-form-hint-contains = Escribe parte de una dirección, como github.com/acme.
settings-links-form-invalid-site = Escribe un sitio como notion.so, o pega una dirección.
settings-links-form-invalid-contains = Usa al menos 3 caracteres, sin espacios.
settings-links-form-duplicate = La regla { $number } ya es para { $rule }.
settings-links-form-needs-workspace = Elige un Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Cuando otra app abre un enlace a { $value } o a un subdominio de { $value }, { -brand-short-name } abre la página en un Peek con las sesiones de { $workspace }.
settings-links-form-preview-site-tab = Cuando otra app abre un enlace a { $value } o a un subdominio de { $value }, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }.
settings-links-form-preview-site-skip = Cuando otra app abre un enlace a { $value } o a un subdominio de { $value }, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }, sin pasar por la ventana Peek habitual.
settings-links-form-preview-contains-peek = Cuando otra app abre un enlace con "{ $value }" en la dirección, { -brand-short-name } abre la página en un Peek con las sesiones de { $workspace }.
settings-links-form-preview-contains-tab = Cuando otra app abre un enlace con "{ $value }" en la dirección, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }.
settings-links-form-preview-contains-skip = Cuando otra app abre un enlace con "{ $value }" en la dirección, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }, sin pasar por la ventana Peek habitual.
settings-links-form-isolated = { $workspace } está aislado.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = La regla { $number }, { $rule }, siempre coincide primero, así que esta regla nunca se aplicaría. De todos modos puedes guardar esta regla y luego arrastrarla arriba de la regla { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] La regla { $numbers } nunca se aplicaría después de esto.
       *[other] Las reglas { $numbers } nunca se aplicarían después de esto.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } y { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Se agregó la regla { $number }.
settings-links-form-saved = Se guardó la regla { $number }.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Guardado.
settings-kagi-link-not-set = Sin definir.
settings-kagi-link-refused = Eso no es un Session Link de Kagi. Copia el enlace de nuevo desde Kagi.
settings-kagi-signed-in = Sesión iniciada en Kagi.
settings-kagi-sign-in-opened = Inicia sesión en Kagi en la ventana que se abrió.
settings-kagi-sign-in = Iniciar sesión en Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Revisar de nuevo
settings-kagi-link-lead = Si tu plan de Kagi no tiene Privacy Pass, pega tu Session Link para buscar en ventanas privadas.
settings-kagi-link-label = Session Link de Kagi
settings-kagi-link-save = Guardar
settings-kagi-link-clear = Borrar

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Ventanas privadas: sesión iniciada con Privacy Pass. Queda { $count } búsqueda.
       *[other] Ventanas privadas: sesión iniciada con Privacy Pass. Quedan { $count } búsquedas.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Ventanas privadas: ya usaste las búsquedas de Privacy Pass de este mes. Se renuevan el { $date }.
settings-kagi-private-unsupported-link = Tu plan de Kagi no incluye Privacy Pass, así que las ventanas privadas usan tu Session Link.
settings-kagi-private-unsupported = Tu plan de Kagi no incluye Privacy Pass, así que las ventanas privadas no tienen sesión iniciada.
settings-kagi-private-link = Las ventanas privadas usan tu Session Link.
settings-kagi-private-waiting = Las ventanas privadas inician sesión cuando Kagi envía búsquedas de Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Las ventanas privadas inician sesión en Kagi con Privacy Pass, y Kagi permite un número fijo de búsquedas cada mes. Se renuevan el { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Búsquedas de Kagi agotadas
settings-kagi-tokens-heading = Ya se usaron las búsquedas privadas de Kagi de este mes
settings-kagi-tokens-allowance = Las ventanas privadas inician sesión en Kagi con Privacy Pass, y Kagi permite un número fijo de búsquedas cada mes.
settings-kagi-tokens-normal = Las ventanas normales siguen buscando en Kagi como siempre.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Bloqueo de anuncios y rastreadores
settings-blocking-description = { -brand-short-name } bloquea los anuncios y los rastreadores que te siguen de un sitio a otro. Los cambios se aplican la próxima vez que cargue una página.
settings-blocking-keywords = anuncios publicidad bloqueador rastreadores listas de filtros ublock dominios permitidos ads adblock trackers

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Sin bloqueo
settings-blocking-level-off-description = El bloqueo de anuncios y rastreadores de { -brand-short-name } está desactivado.
settings-blocking-level-balanced = Bloqueo equilibrado
settings-blocking-level-balanced-description = Bloquea anuncios y rastreadores, y rara vez hace fallar un sitio.
settings-blocking-level-strict = Bloqueo estricto
settings-blocking-level-strict-description = Bloquea más, como los botones de redes sociales y los sitios de estafas. Algunos sitios pueden fallar.
settings-blocking-level-custom = Personalizado
settings-blocking-level-custom-description = Tú eliges qué listas de anuncios y rastreadores bloquea { -brand-short-name }, y puedes agregar las tuyas.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Nivel de bloqueo
settings-blocking-level-option-off = Desactivado
settings-blocking-level-option-balanced = Equilibrado
settings-blocking-level-option-strict = Estricto
settings-blocking-level-option-custom = Personalizado

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Ahora es Personalizado, a partir de las listas de { $level }.
settings-blocking-now-custom-added = Ahora es Personalizado, a partir de las listas de { $level }. Se agregó { $host }.
settings-blocking-list-added = Se agregó { $host }.
settings-blocking-change-failed = No se pudo cambiar el bloqueo.
settings-blocking-switched = Se cambió a { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = ¿Cambiar a { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Las listas de { $level } reemplazan tu conjunto personalizado.
        [one] Las listas de { $level } reemplazan tu conjunto personalizado. La lista que agregaste se elimina.
       *[other] Las listas de { $level } reemplazan tu conjunto personalizado. Las { $added } listas que agregaste se eliminan.
    }
settings-blocking-leave-custom-ok = Usar { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Listas de filtros
settings-blocking-lists-add = Agregar lista
settings-blocking-lists-empty-title = Aún no hay listas
settings-blocking-lists-empty-body = No se bloquea nada hasta que agregues una lista por su dirección.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Agregada por ti
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Hoy no se pudo cargar esta lista. { -brand-short-name } está usando la copia de hace { $days } día.
       *[other] Hoy no se pudo cargar esta lista. { -brand-short-name } está usando la copia de hace { $days } días.
    }
settings-blocking-list-never-loaded = No se pudo cargar esta lista. Todavía no se bloquea nada de esta lista.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Agregaste esta lista en otro dispositivo. { -brand-short-name } descarga la lista en este dispositivo cuando la permitas.
settings-blocking-list-allow = Permitir en este dispositivo
settings-blocking-list-trusted-elsewhere = Confiaste en esta lista en otro dispositivo. Confía en la lista también en este dispositivo para que pueda ejecutar scriptlets de confianza aquí.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Confiar en esta lista
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Confiar en esta lista: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Eliminar { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = Se eliminó { $name }.

## Adding a list by its address

settings-blocking-add-list-label = Dirección de la lista
settings-blocking-add-list-name = Agregar una lista de filtros
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Qué bloquea la lista
settings-blocking-add-list-empty = Pega la dirección de una lista de filtros.
settings-blocking-add-list-not-https = Escribe una dirección de lista que empiece con https://.
settings-blocking-add-list-known = { -brand-short-name } ya conoce esta lista. Activa la lista abajo.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } obtiene la lista de esta dirección, le pone el nombre de su título y la mantiene actualizada. La lista va en { $category }.
settings-blocking-add-list-failed = Esa dirección no es una lista que { -brand-short-name } pueda agregar.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = ¿Confiar en { $name }?
settings-blocking-trust-warning = Quien publica la lista podría entonces crear cookies, hacer clic en botones y reescribir respuestas en cualquier sitio.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Mis filtros podría entonces crear cookies, hacer clic en botones y reescribir respuestas en cualquier sitio.
settings-blocking-trust-ok-filters = Confiar en los filtros
settings-blocking-trust-ok-list = Confiar en la lista
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Mis filtros cambió en otro dispositivo mientras se te preguntaba. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = ¿Permitir { $name } y confiar en ella?
settings-blocking-allow-body = Esta lista es de confianza en otro dispositivo. { settings-blocking-trust-warning } Si permites la lista sin confiar en ella, la lista pierde la confianza en todos los dispositivos.
settings-blocking-allow-ok = Permitir y confiar
settings-blocking-allow-untrusted = Permitir sin confiar

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Dominios permitidos
settings-blocking-allowed-add = Agregar dominio
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } deja pasar todo lo que viene de los dominios de esta lista, sin importar en qué sitio estés. Para desactivar el bloqueo en un solo sitio, ve a Ajustes › Sitios y abre el sitio.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = El bloqueo está desactivado, así que por ahora los dominios permitidos no tienen efecto. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Aún no hay dominios permitidos
settings-blocking-allowed-empty-body = Agrega un dominio cuando el bloqueo haga fallar algo que un sitio necesita.
settings-blocking-allowed-remove = Quitar { $domain }
settings-blocking-allowed-removed = Se quitó { $domain }. Las listas pueden volver a bloquear { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Recién agregado
settings-blocking-allowed-add-label = Dominio
settings-blocking-allowed-add-name = Agregar un dominio permitido
settings-blocking-allowed-add-preview = { -brand-short-name } nunca bloquea las solicitudes a este dominio ni a ninguna dirección bajo el dominio.
settings-blocking-allowed-add-empty = Escribe un dominio, o pega una dirección.
settings-blocking-allowed-add-invalid = Escribe un dominio como cdn.example.com.
settings-blocking-allowed-already = { $domain } ya está permitido.
settings-blocking-allowed-added = Se permitió { $domain }.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Mis filtros
settings-blocking-my-filters-trusted = Permitir que Mis filtros use scriptlets de confianza
settings-blocking-my-filters-note = Escribe aquí tus propias reglas, una por línea, con la sintaxis de uBlock Origin. { -brand-short-name } usa tus reglas junto con las listas.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = El bloqueo está desactivado, así que por ahora Mis filtros no tiene efecto. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Tus reglas cambiaron en otro dispositivo, así que vuelve a confiar en Mis filtros en este dispositivo para que tus reglas puedan ejecutar scriptlets de confianza.
settings-blocking-my-filters-note-off-changed = El bloqueo está desactivado, así que por ahora Mis filtros no tiene efecto. { settings-blocking-my-filters-note } Tus reglas cambiaron en otro dispositivo, así que vuelve a confiar en Mis filtros en este dispositivo para que tus reglas puedan ejecutar scriptlets de confianza.
settings-blocking-my-filters-too-long = Estos filtros son demasiado largos para guardarse.
settings-blocking-my-filters-not-text = Los filtros solo pueden contener texto sin formato.
settings-blocking-my-filters-saved = Guardado.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Mis filtros
    .placeholder = Una regla por línea, como ||ads.example.com^ o example.com##.banner
settings-blocking-my-filters-save = Guardar

## The section's Advanced switches

settings-blocking-page-rules = Ocultar elementos de las páginas y aplicar las correcciones de sitios de las listas
settings-blocking-trusted-scriptlets = Usar scriptlets de confianza de las listas de uBlock Origin y de las listas en las que confías

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Anuncios
settings-blocking-category-trackers = Rastreadores
settings-blocking-category-annoyances = Molestias
settings-blocking-category-malware = Estafas y malware
settings-blocking-category-fixes = Correcciones de sitios
settings-blocking-category-other = Otros

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Huellas digitales
settings-fingerprinting-description = Las huellas digitales son la forma en que un sitio reconoce tu dispositivo sin cookies, a partir de detalles como el tamaño de la pantalla, los tipos de letra y los gráficos. La protección de { -brand-short-name } hace que tu dispositivo se parezca a los de otras personas, y rara vez hace fallar un sitio.
settings-fingerprinting-keywords = huellas digitales huella dactilar fingerprinting rfp canvas webgl estricto strict
settings-fingerprinting-windows-label = Protección contra huellas digitales
settings-fingerprinting-windows-all = En todas las ventanas
settings-fingerprinting-windows-private = Solo en ventanas privadas
settings-fingerprinting-windows-off = Desactivada
settings-fingerprinting-strict-label = Protección estricta contra huellas digitales
settings-fingerprinting-restore = Restaurar los valores predeterminados de { -brand-short-name }
settings-fingerprinting-restored = Se restauraron los valores predeterminados de { -brand-short-name }.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Algunos ajustes son distintos de los predeterminados de { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Este interruptor es distinto del predeterminado de { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Activa los { $total } ajustes estrictos, que te protegen más y pueden hacer fallar más sitios.
settings-fingerprinting-strict-all = Los { $total } ajustes estrictos están activados, y algunos sitios pueden fallar.
settings-fingerprinting-strict-some = { $on } de { $total } ajustes estrictos están activados. Activa el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-off-one = { $on } de { $total } ajustes estrictos están activados. Está desactivado: { $name }. Activa el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-off-two = { $on } de { $total } ajustes estrictos están activados. Están desactivados: { $first } y { $second }. Activa el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-on-one = { $on } de { $total } ajustes estrictos está activado. Solo está activado: { $name }. Activa el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-on-two = { $on } de { $total } ajustes estrictos están activados. Solo están activados: { $first } y { $second }. Activa el interruptor para usar todos los ajustes estrictos.

## Privacy and protection: Tracking

settings-tracking-label = Rastreo
settings-tracking-keywords = gpc global privacy control do not track dnt rastreo seguimiento parámetros parametros de consulta redirección redireccion referente referrer tracking

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Quitar los parámetros de rastreo de las direcciones que abres
settings-tracking-bounce = Bloquear el rastreo por redirección
settings-tracking-referrer-trim = Nunca enviar la dirección completa de una página al siguiente sitio al que vas

## Privacy and protection: Data breach warnings

settings-breaches-label = Advertencias de filtraciones de datos
settings-breaches-keywords = filtración filtracion fuga brecha de datos pwned breach leak
settings-breaches-warn-label = Advertir sobre sitios con una filtración de datos en el último año
settings-breaches-warn-description = { -brand-short-name } compara los sitios con la lista de filtraciones de Have I Been Pwned, que { -brand-short-name } descarga de Mozilla solo mientras esta advertencia está activada.

## History and data: Private windows

settings-private-label = Ventanas privadas
settings-private-keywords = privada privado notificaciones descargas siempre navegación privada navegacion modo incógnito incognito private
settings-private-always-label = Abrir todas las ventanas nuevas como ventanas privadas
settings-private-always-description = Las ventanas privadas tienen tus Favoritos, pero no tus Workspaces ni tus pines. Las ventanas que ya están abiertas no cambian.
settings-private-notifications-label = Permitir que los sitios web envíen notificaciones desde ventanas privadas
settings-private-notifications-description = Tu sistema muestra cada notificación fuera de la ventana privada, y conserva la notificación después de que la ventana se cierra.
settings-private-delete-downloads = Eliminar los archivos descargados en una ventana privada cuando la ventana se cierre

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet javascript favoritos marcadores
settings-bookmarklets-run = Ejecutar bookmarklets desde Favoritos

## Privacy and protection: Secure DNS

settings-dns-label = DNS seguro
settings-dns-description = Elige cómo busca { -brand-short-name } la dirección de cada sitio que visitas.
settings-dns-keywords = dns doh trr dns sobre https dns over https resolución resolucion resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Servicio de resolución
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Nombres internos
settings-dns-exceptions-description = Estos dominios siempre usan el DNS de tu red, como los nombres de una red de casa o del trabajo.

# The three ways to look sites up, each with the line under it.
settings-dns-network = El DNS de tu red
settings-dns-network-description = Funciona con nombres internos, VPN y filtros del router. Tu red puede ver los sitios que buscas.
settings-dns-fallback = Cifrado, con respaldo
settings-dns-fallback-description = Busca los sitios a través del servicio de resolución de abajo, y a través del DNS de tu red cuando eso falla.
settings-dns-strict = Solo cifrado
settings-dns-strict-description = Busca los sitios solo a través del servicio de resolución de abajo. Si no se puede conectar con el servicio de resolución, los sitios no cargan.

## History and data: Cookies and site data

settings-cookies-label = Cookies y datos del sitio
settings-cookies-keywords = cookies datos del sitio almacenamiento terceros site data third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Permitir todas las cookies
settings-cookies-partition = Mantener las cookies de cada sitio dentro de ese sitio
settings-cookies-block-trackers = Bloquear las cookies de rastreadores
settings-cookies-block-unvisited = Bloquear las cookies de sitios que no has visitado
settings-cookies-block-other-sites = Bloquear las cookies de otros sitios
settings-cookies-block-all = Bloquear todas las cookies

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Ninguno de estos
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Agregar extensión
settings-passwords-save = Guardar
settings-passwords-adding = Agregando la extensión del administrador de contraseñas…
settings-passwords-install-failed = No se pudo instalar la extensión. { -brand-short-name } lo intentará de nuevo la próxima vez que se inicie.
settings-passwords-saved = Guardado.
settings-passwords-failed = No se pudo cambiar el administrador de contraseñas.
settings-passwords-heading = Administrador de contraseñas
settings-passwords-lead = { -brand-short-name } no guarda contraseñas. Elige tu administrador de contraseñas y { -brand-short-name } agrega su extensión.

## Passwords: Security keys

settings-security-keys-heading = Claves de seguridad
settings-security-keys-lead = Define el PIN de una clave de seguridad física, ve y elimina las claves de acceso que contiene y agrega huellas dactilares.
settings-security-keys-open = Administrar claves de seguridad

## About: Release candidates

settings-release-candidates-label = Versiones candidatas
settings-release-candidates-keywords = versión candidata version candidata beta actualizaciones release candidate updates
settings-release-candidates-receive-label = Recibir actualizaciones de versiones candidatas
settings-release-candidates-receive-description = Prueba cada versión antes de que se publique. Las versiones normales te siguen llegando de cualquier forma.

## About: Advanced

settings-log-level-label = Nivel del registro de diagnóstico
settings-log-level-keywords = registro log consola depurar depuración depuracion diagnóstico diagnostico debug
settings-log-level-choose = Elige cuánto escribe { -brand-short-name } en la Consola del navegador
settings-log-level-off = Desactivado
settings-log-level-error = Errores
settings-log-level-warn = Advertencias
settings-log-level-info = Información
settings-log-level-debug = Depuración
settings-log-level-all = Todo
settings-about-config-label = Preferencias avanzadas
settings-about-config-description = Un valor equivocado en about:config puede descomponer { -brand-short-name }.
settings-about-config-keywords = about:config preferencias avanzadas preferences
settings-about-config-open = Abrir about:config
settings-troubleshooting-label = Información para resolver problemas
settings-troubleshooting-description = Ve detalles de { -brand-short-name } y de este dispositivo para compartirlos cuando reportes un problema.
settings-troubleshooting-keywords = about:support resolver solucionar problemas soporte diagnóstico diagnostico troubleshooting
settings-troubleshooting-open = Abrir about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Página
settings-console-page-tooltip = Mensajes de los scripts propios de la página
settings-console-extensions = Extensiones
settings-console-extensions-tooltip = Mensajes de las extensiones
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Mensajes del propio { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Mostrar mensajes de una sola extensión
settings-console-all-extensions = Todas las extensiones
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Extensión { $id }
