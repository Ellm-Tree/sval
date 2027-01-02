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
settings-page-card = Su tarjeta de { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Ningún ajuste coincide
settings-page-no-results-body = Revise la ortografía o pruebe con otra palabra.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Avanzado

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Cancelar
# Adds the item typed into a row that adds to a list.
settings-ui-add = Añadir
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

settings-default-is = { -brand-short-name } es su navegador predeterminado.
settings-default-is-not = { -brand-short-name } no es su navegador predeterminado.
settings-default-keywords = navegador predeterminado por defecto comprobar default browser
settings-default-check-label = Comprobar al iniciar { -brand-short-name }
settings-default-check-description = Si otro navegador ha pasado a ser el predeterminado, { -brand-short-name } pregunta si quiere volver a cambiarlo.

## General: New tabs

settings-new-tabs-label = Nuevas pestañas
settings-new-tabs-description = Un Workspace sin pestañas también empieza con una pestaña nueva.
settings-new-tabs-keywords = página de inicio pagina inicio nueva pestaña nueva ventana en blanco dirección direccion home homepage new tab
settings-new-tabs-open-with = Las pestañas nuevas se abren con
# The page Sval shows in a new tab.
settings-new-tabs-home = Inicio de { -brand-short-name }
settings-new-tabs-blank = Una página en blanco
settings-new-tabs-custom = Una página que usted elija
settings-new-tabs-address = Dirección de la página
settings-new-tabs-favorites = Mostrar pines en Inicio de { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Confirmaciones
settings-confirmations-keywords = salir cerrar avisar advertir confirmar preguntar pestañas quit warn
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Preguntar antes de salir con { $key }
settings-confirmations-many-tabs = Preguntar antes de abrir muchas pestañas a la vez

## General: Sval's language, Website language and Spelling

settings-language-label = Idioma de { -brand-short-name }
settings-language-description = El idioma de los menús, los mensajes y las notificaciones de { -brand-short-name }.
settings-language-preferred = Idioma
settings-language-keywords = idioma lengua traducción traduccion español language locale
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } está descargando { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } no ha podido descargar { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } no ha podido cargar los demás idiomas.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Reintentar
settings-website-language-label = Idioma de los sitios web
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Los sitios web disponibles en varios idiomas usan el primer idioma de esta lista. Para que los sitios web puedan recurrir a los demás, active Decir a los sitios todos sus idiomas en Privacidad y protección › Huella digital.
settings-website-language-keywords = idioma lengua sitios web páginas paginas language locale
settings-website-language-order = Idiomas, por orden
settings-website-language-add = Añadir idioma
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Añadir un idioma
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

settings-media-pip-label = Mostrar el botón Picture-in-Picture en los vídeos
settings-media-pip-description = Picture-in-Picture reproduce un vídeo en una ventana pequeña que se queda encima de sus otras ventanas.
settings-media-pip-switching = Pasar un vídeo en reproducción a Picture-in-Picture al cambiar de pestaña
settings-media-drm-label = Reproducir vídeo protegido contra copia (DRM)
settings-media-drm-description = Los servicios de streaming como Netflix necesitan DRM para reproducir vídeo. { -brand-short-name } descarga el software Widevine de Google cuando usted activa el DRM.
settings-media-keys-label = Controlar lo que se reproduce con las teclas multimedia
settings-media-keys-description = Las teclas de reproducir, pausar y saltar de su teclado o sus auriculares funcionan en { -brand-short-name }, incluso mientras está en otra aplicación.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = Elija claro u oscuro para { -brand-short-name } y para los sitios web que tienen versión oscura.
settings-theme-follow-system = Seguir al sistema
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Usar los colores del tema de Omarchy
settings-theme-omarchy-description = Las ventanas de { -brand-short-name } parten del fondo de su tema de Omarchy y se funden con el color de cada Workspace.
settings-theme-transparency-label = Mostrar la transparencia de los Workspaces
settings-theme-transparency-description = Desactive este ajuste para que las ventanas, los menús y los diálogos de { -brand-short-name } sean opacos en este dispositivo, de modo que { -brand-short-name } use menos el chip gráfico.
settings-theme-manage = Administrar temas

## Appearance: Accessibility

settings-text-size-label = Tamaño del texto
settings-text-size-description = Elija el tamaño del texto en las ventanas, los menús y los diálogos de { -brand-short-name }. Los sitios web conservan su tamaño.
settings-text-size-keywords = más grande mas grande mayor letra tipografía fuente accesibilidad bigger font
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Ampliación
settings-zoom-description = Los sitios web se abren con este tamaño.
settings-zoom-default = Ampliación predeterminada
settings-fonts-label = Tipografías
settings-fonts-description = Los sitios web usan esta tipografía y este tamaño cuando no eligen los suyos.
settings-fonts-font = Tipografía
settings-fonts-size = Tamaño
settings-fonts-more = Más ajustes de tipografía
settings-colors-label = Colores y enlaces
settings-colors-description = Para tener un contraste más estable, { -brand-short-name } puede mostrar todos los sitios web con los colores que usted elija.
settings-colors-replace = Sustituir los colores de los sitios web por los suyos
settings-colors-replace-auto = Solo cuando su sistema pida más contraste
settings-colors-replace-never = Nunca
settings-colors-replace-always = Siempre
settings-colors-choose = Elegir colores…
settings-scrolling-label = Desplazamiento
settings-scrolling-keywords = desplazamiento suave automático automatico scroll smooth autoscroll
settings-scrolling-autoscroll-label = Usar desplazamiento automático
settings-scrolling-autoscroll-description = Haga clic con el botón central del ratón en una página y mueva el puntero para desplazarse.
settings-keyboard-nav-label = Teclado en las páginas web
settings-keyboard-nav-keywords = tecla tab tabulador foco cursor teclas de cursor buscar al escribir caret focus
settings-keyboard-nav-caret-label = Moverse por las páginas con un cursor de texto
settings-keyboard-nav-caret-description = Las teclas de flecha mueven un cursor por el texto de una página, como en un documento.
settings-keyboard-nav-find-typing = Buscar texto en una página en cuanto empiece a escribir

## Search and Launcher

settings-search-before-label = Antes de escribir
settings-search-before-description = Elija lo que el Launcher muestra junto a sus pestañas recientes antes de que escriba.
settings-search-before-keywords = barra de direcciones launcher vacío vacio sitios frecuentes recientes address bar frequent recent
settings-search-before-frequent = Sitios frecuentes
settings-search-before-recent = Búsquedas recientes
settings-search-engines-label = Buscadores
settings-search-engines-description = Para buscar con otro buscador, escriba en el Launcher la palabra clave del buscador y después su búsqueda.
settings-search-engines-keywords = buscador predeterminado motor de búsqueda busqueda atajos palabras clave search engine keywords
settings-search-engines-default = Buscador predeterminado

## Downloads

settings-downloads-folder-label = Guardado de descargas
settings-downloads-folder-description = { -brand-short-name } guarda las descargas en esta carpeta.
settings-downloads-always-ask = Preguntar dónde guardar cada archivo
settings-file-types-label = Archivos y aplicaciones
settings-file-types-description = Elija lo que { -brand-short-name } hace con cada tipo de archivo, y con los enlaces que abren otra aplicación, como los enlaces de correo electrónico.
settings-file-types-other = Para cualquier otro tipo de archivo
settings-file-types-other-save = Guardar el archivo
settings-file-types-other-ask = Preguntar si abrir o guardar el archivo

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Conexiones seguras
settings-https-description = Una conexión segura impide que otros en su red lean o cambien una página. Preguntar antes de que un sitio se cargue sin conexión segura se llama modo solo-HTTPS.
settings-https-ask = Preguntar antes de cargar un sitio que no tiene conexión segura
settings-https-ask-every-window = En todas las ventanas
settings-https-ask-private = Solo en ventanas privadas
settings-https-ask-never = Nunca
settings-https-ask-never-description = { -brand-short-name } sigue usando una conexión segura para algunos sitios.
settings-https-exceptions = Sitios que pueden cargarse sin conexión segura
settings-dangerous-label = Sitios y descargas peligrosos
settings-dangerous-description = { -brand-short-name } comprueba los sitios y las descargas con listas de estafas y software dañino conocidos.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Con alguno de estos ajustes desactivado, tiene menos protección frente a estafas, sitios dañinos y descargas peligrosas.
settings-dangerous-sites = Bloquear sitios peligrosos y engañosos
settings-dangerous-downloads = Bloquear descargas peligrosas
settings-dangerous-uncommon = Advertir sobre software no deseado y poco común

## History and data: History

settings-history-label = Historial
settings-history-description = Elija lo que { -brand-short-name } recuerda después de cerrarlo.
settings-history-remember = Recordar el historial
settings-history-custom = Recordar solo lo que usted elija
settings-history-never = No recordar nunca el historial
settings-history-never-description = { -brand-short-name } deja de guardar las páginas que visita, sus descargas y lo que escribe en los cuadros de búsqueda y los formularios. El historial ya guardado se queda hasta que lo borre.
settings-history-choices-label = Lo que { -brand-short-name } recuerda
settings-history-choices-description = Elija si { -brand-short-name } guarda su historial de navegación, de descargas, de búsqueda y de formularios.

## Privacy and protection: Advanced

settings-certificates-label = Certificados
settings-certificates-description = Un certificado demuestra que una conexión segura llega al sitio web auténtico.
settings-certificates-third-party-label = Confiar en los certificados raíz instalados en este dispositivo
settings-certificates-third-party-description = El software de seguridad y los lugares de trabajo instalan certificados propios para comprobar las conexiones seguras.
settings-proxy-label = Proxy
settings-proxy-description = Un proxy se sitúa entre { -brand-short-name } e Internet, como el que puede tener su lugar de trabajo.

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
settings-import-export-description = Traiga sus pestañas, Favoritos e historial de otro navegador, o lléveselos a otro navegador.

## General: Battery and performance

settings-battery-label = Batería y rendimiento
settings-battery-keywords = ahorro de batería bateria energía energia enchufado desenchufado rendimiento aceleración aceleracion de hardware battery saver power performance
settings-battery-saver-label = Activar Ahorro de batería
settings-battery-saver-description = Ahorro de batería hace que la batería dure más. Mientras Ahorro de batería está activado, { -brand-short-name } dibuja menos fotogramas en una pantalla rápida, ralentiza las pestañas en segundo plano y suspende un Workspace 30 minutos después de que salga de él.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Cuando este dispositivo funciona con batería
settings-battery-saver-always = Siempre
settings-battery-saver-never = Nunca
settings-battery-acceleration-label = Usar aceleración de hardware
settings-battery-acceleration-description = { -brand-short-name } dibuja las páginas y el vídeo con el chip gráfico de este dispositivo. Si las páginas se ven mal o el vídeo va a tirones, desactive la aceleración de hardware y reinicie { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Ahorro de batería está activado
settings-battery-notice-body = { -brand-short-name } dibuja menos fotogramas en una pantalla rápida, ralentiza las pestañas en segundo plano y suspende un Workspace 30 minutos después de que salga de él.
settings-battery-notice-settings = Ajustes de Ahorro de batería
settings-battery-notice-off = Desactivar por ahora

## Appearance: Workspace panel

settings-panel-label = Panel del Workspace
settings-panel-description = El panel del Workspace es donde se guardan sus pestañas y grupos.
settings-panel-keywords = panel lado izquierda derecha borde pines filas líneas lineas side left right pins rows
settings-panel-side-label = Lado de la ventana
settings-panel-side-left = Izquierda
settings-panel-side-right = Derecha
settings-panel-side-failed = No se ha podido mover el panel del Workspace.
settings-panel-reveal-label = Mostrar el panel del Workspace oculto en el borde de la ventana
settings-panel-reveal-description = Mantenga el puntero en el borde de la ventana para recuperar el panel del Workspace.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Mantener el puntero en el borde es también la forma de llegar a la barra de herramientas con el ratón mientras el panel del Workspace está oculto.
settings-panel-pins-rows = Filas de pines que mostrar

## Appearance: Workspace switcher

settings-switcher-label = Selector de Workspaces
settings-switcher-description = El selector está en la parte superior del panel del Workspace y le lleva de un Workspace a otro.
settings-switcher-keywords = selector tira menú menu nombres desplazar workspaces switcher strip
settings-switcher-show-as = Mostrar sus Workspaces como
settings-switcher-menu = Menú
settings-switcher-menu-description = Un botón que nombra el Workspace en el que está y abre la lista de sus Workspaces.
settings-switcher-strip = Tira
settings-switcher-strip-description = Una fila con todos sus Workspaces.
settings-switcher-names-label = Nombres de los Workspaces en la tira
settings-switcher-names-all = Todos los Workspaces
settings-switcher-names-current = Solo el Workspace actual
settings-switcher-names-none = Ninguno
settings-switcher-names-none-description = Apunte al icono de un Workspace para ver el nombre del Workspace.
settings-switcher-name-place-label = Dónde va el nombre de un Workspace
settings-switcher-name-place-below = Debajo del icono
settings-switcher-name-place-beside = Junto al icono
settings-switcher-wheel-label = Desplazarse sobre la tira con un ratón o un trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Desliza la tira
settings-switcher-wheel-switch = Cambia de Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Barra de direcciones y barra de herramientas
settings-toolbar-keywords = dirección direccion barra de herramientas zero-g flotante pantalla completa address toolbar floating full screen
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
settings-address-display-keywords = dirección direccion url dominio ruta completa términos terminos de búsqueda busqueda address domain path
settings-address-display-how-much = Qué parte de la dirección de una página mostrar
settings-address-display-domain = Nombre del sitio
settings-address-display-path = Sitio y ruta
settings-address-display-full = Dirección completa
settings-address-display-search-terms = En una página de resultados de búsqueda, mostrar las palabras de su búsqueda en lugar de la dirección

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Botones de la barra de direcciones
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Elija los botones que van en la barra de direcciones en todos los sitios. También puede fijar un botón desde el menú Ajustes del sitio.
settings-address-pins-keywords = fijar anclar barra de herramientas botones javascript snip recortar eliminar markup colorshift dirección direccion limpia pin toolbar buttons clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Activa o desactiva JavaScript para el sitio en el que está y después recarga la pestaña.
settings-address-pin-remove = Eliminar de este sitio
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Elimina parte de un sitio cada vez que lo visite, como una regla en Mis filtros.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Elimina parte de la página abierta hasta que recargue.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Añada tareas, comentarios y resaltados a la página y compártalos.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Cambia cómo ve usted el sitio en el que está.
settings-address-pin-clean-address = Copiar dirección limpia
settings-address-pin-clean-address-description = Copia la dirección de la página sin los códigos de rastreo que los sitios añaden a los enlaces.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = El ajuste Reducir transparencia de macOS está activado.
settings-transparency-system-windows = El ajuste Efectos de transparencia de Windows está desactivado.
settings-transparency-system-linux = El ajuste de contraste alto de su escritorio está activado.
settings-transparency-unsupported-windows = La transparencia necesita Windows 11 versión 22H2 o posterior.
settings-transparency-unsupported-linux = La transparencia no funciona en su escritorio Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = La transparencia está desactivada en este dispositivo.

## Tabs: Idle tabs

settings-archive-label = Pestañas inactivas
# "Archived Tabs" is a part of the History window.
settings-archive-description = Las pestañas que no ha usado en ningún dispositivo salen de su Workspace. Encontrará las pestañas en Historial, en Pestañas archivadas.
settings-archive-keywords = archivar archivo pestañas inactivas cerrar automáticamente automaticamente sin usar grupos splits nunca archive idle auto close unused
settings-archive-tabs = Archivar las pestañas inactivas de los Workspaces
# A menu of the four times below follows this label.
settings-archive-tabs-after = Una pestaña está inactiva tras
settings-archive-tabs-after-12h = 12 horas
settings-archive-tabs-after-24h = 24 horas
settings-archive-tabs-after-7d = 7 días
settings-archive-tabs-after-30d = 30 días
settings-archive-groups-label = Archivar también las pestañas de grupos y Splits
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Una pestaña que usted ponga en No archivar nunca se queda en su Workspace.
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
settings-archive-peeks-after = Un Peek está inactivo tras
settings-archive-peeks-after-hour = 1 hora
settings-archive-peeks-after-six-hours = 6 horas
settings-archive-peeks-after-day = 1 día
settings-archive-peeks-after-week = 1 semana

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feeds
settings-feeds-keywords = satellite feeds canales rss atom leer leído leido ocultar publicaciones read hide posts
settings-feeds-hide-read = Ocultar las publicaciones RSS después de leerlas

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Cambiar de pestaña y de Workspace
settings-tab-switching-keywords = pestaña vista previa pasar el puntero ctrl tab recientes deslizar workspaces preview hover recent swipe
settings-tab-switching-preview-label = Mostrar una vista previa al apuntar a una pestaña
settings-tab-switching-preview-description = La vista previa también aparece cuando se mueve a una pestaña con el teclado.
settings-tab-switching-recent-label = { $keys } cambia a las pestañas usadas recientemente
settings-tab-switching-recent-description = Mantenga pulsada la primera tecla y pulse Tab otra vez para ir más atrás. Cuando este ajuste está desactivado, { $keys } va a la siguiente pestaña del Workspace.
settings-tab-switching-swipe-label = Deslizar de lado sobre el panel del Workspace para cambiar de Workspace
settings-tab-switching-swipe-description = Deslice a la izquierda o a la derecha con dos dedos, o desplácese de lado con el ratón, y cada gesto mueve la ventana un Workspace. Para usar la rueda principal del ratón, mantenga pulsada Mayús mientras se desplaza.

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
settings-keyboard-new-shortcut-placeholder = Pulse la nueva tecla
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nuevo clic para { $command }
settings-keyboard-new-click-placeholder = Mantenga pulsadas las teclas y haga clic aquí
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
settings-keyboard-reset-all-body = Todos los atajos que ha cambiado vuelven al valor predeterminado de { -brand-short-name }.
settings-keyboard-reset-all-ok = Restablecer todo
# The button that asks the question.
settings-keyboard-reset-all = Restablecer todos los atajos
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Sus extensiones añaden estos atajos.

## Links: Links from other apps

settings-links-apps-label = Enlaces de otras aplicaciones
settings-links-apps-keywords = peek enlaces externos avisar advertir recargar aislado archivar inactivo external links warn reload isolated archive idle
settings-links-peek-label = Abrir los enlaces de otras aplicaciones en un Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Un Peek se abre en una ventana pequeña sobre la aplicación y no forma parte de ningún Workspace. Para conservar la página, abra la página en un Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Los enlaces de otras aplicaciones se abren como una pestaña nueva en la ventana que está al frente.
settings-links-peek-warn-label = Avisar antes de que se recargue la página de un Peek
settings-links-peek-warn-description = La página de un Peek tiene que recargarse para abrirse en un Workspace con inicios de sesión distintos, como un Workspace aislado. La página pierde lo que usted haya escrito, y puede que tenga que iniciar sesión de nuevo.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Enlaces en las páginas
settings-links-pages-keywords = quick peek pines nueva pestaña segundo plano foco pins new tab background focus
settings-links-quick-peek-label = Abrir un enlace en un Quick Peek con { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = El enlace se abre sobre la pestaña actual, con los inicios de sesión de la pestaña. Para cambiar el clic, vaya a Ajustes › Atajos de teclado.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Cuando este interruptor está desactivado, { $click } funciona como lo hace sin { -brand-short-name }.
settings-links-pins-quick-peek = Abrir los enlaces de un pin en un Quick Peek cuando un enlace lleva a otro sitio o abre una pestaña nueva
settings-links-switch-to-new-tabs = Cuando un enlace se abre en una pestaña nueva, cambiar a la pestaña nueva

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Una regla envía los enlaces de un sitio que llegan de otras aplicaciones al Workspace que usted elija. Un enlace que coincide se abre en un Peek con los inicios de sesión del Workspace, y el botón del Peek mueve la página al Workspace. Cuando los Peeks están desactivados o la regla tiene activado Saltar el Peek, el enlace se abre como una pestaña nueva en el Workspace. { -brand-short-name } usa la primera regla que coincide.
settings-links-rules-keywords = reglas enrutar acoplar docking workspace rules routing dock
settings-links-rules-empty-title = Aún no hay reglas
settings-links-rules-empty-body = Añada una regla para acoplar en un Workspace los enlaces de un sitio que llegan de otras aplicaciones.
# The name of the list of rules.
settings-links-rules-list = Reglas, por orden
settings-links-rules-add = Añadir regla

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
settings-links-rule-deleted = Se ha eliminado la regla { $number }, { $rule }.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Esta regla nunca se aplica.
settings-links-rule-never-applies-why = La regla { $number }, { $rule }, siempre coincide antes.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Se abre como pestaña
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Aislado: los sitios de este Workspace no pueden ver los inicios de sesión de otros Workspaces
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Ningún Workspace
settings-links-rule-no-workspace-peek = El Workspace de esta regla se ha eliminado. Elija otro Workspace, o los enlaces se abrirán en un Peek.
settings-links-rule-no-workspace-tab = El Workspace de esta regla se ha eliminado. Elija otro Workspace, o los enlaces se abrirán como una pestaña nueva en la ventana que está al frente.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Sitio o parte de una dirección
settings-links-form-add-name = Añadir una regla
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Coincidir por
settings-links-form-open-in = Abrir en
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Elija un Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (aislado)
settings-links-rule-skip-peek = Saltar el Peek
settings-links-form-save = Guardar
settings-links-form-hint-site = Escriba un sitio, como notion.so, o pegue una dirección.
settings-links-form-hint-contains = Escriba parte de una dirección, como github.com/acme.
settings-links-form-invalid-site = Introduzca un sitio como notion.so, o pegue una dirección.
settings-links-form-invalid-contains = Use al menos 3 caracteres, sin espacios.
settings-links-form-duplicate = La regla { $number } ya es para { $rule }.
settings-links-form-needs-workspace = Elija un Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Cuando otra aplicación abre un enlace a { $value } o a un subdominio de { $value }, { -brand-short-name } abre la página en un Peek con la sesión iniciada como { $workspace }.
settings-links-form-preview-site-tab = Cuando otra aplicación abre un enlace a { $value } o a un subdominio de { $value }, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }.
settings-links-form-preview-site-skip = Cuando otra aplicación abre un enlace a { $value } o a un subdominio de { $value }, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }, sin pasar por la ventana Peek habitual.
settings-links-form-preview-contains-peek = Cuando otra aplicación abre un enlace con “{ $value }” en la dirección, { -brand-short-name } abre la página en un Peek con la sesión iniciada como { $workspace }.
settings-links-form-preview-contains-tab = Cuando otra aplicación abre un enlace con “{ $value }” en la dirección, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }.
settings-links-form-preview-contains-skip = Cuando otra aplicación abre un enlace con “{ $value }” en la dirección, { -brand-short-name } abre la página como una pestaña nueva en { $workspace }, sin pasar por la ventana Peek habitual.
settings-links-form-isolated = { $workspace } está aislado.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = La regla { $number }, { $rule }, siempre coincide antes, así que esta regla nunca se aplicaría. Aun así puede guardar esta regla y después arrastrarla por encima de la regla { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] La regla { $numbers } ya no se aplicaría nunca después de esto.
       *[other] Las reglas { $numbers } ya no se aplicarían nunca después de esto.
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
settings-links-form-added = Se ha añadido la regla { $number }.
settings-links-form-saved = Se ha guardado la regla { $number }.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Guardado.
settings-kagi-link-not-set = Sin configurar.
settings-kagi-link-refused = Eso no es un Session Link de Kagi. Copie de nuevo el enlace desde Kagi.
settings-kagi-signed-in = Sesión iniciada en Kagi.
settings-kagi-sign-in-opened = Inicie sesión en Kagi en la ventana que se ha abierto.
settings-kagi-sign-in = Iniciar sesión en Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Comprobar de nuevo
settings-kagi-link-lead = Si su plan de Kagi no tiene Privacy Pass, pegue su Session Link para buscar en ventanas privadas.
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
settings-kagi-private-out = Ventanas privadas: ha usado las búsquedas de Privacy Pass de este mes. Se renuevan el { $date }.
settings-kagi-private-unsupported-link = Su plan de Kagi no incluye Privacy Pass, así que las ventanas privadas usan su Session Link.
settings-kagi-private-unsupported = Su plan de Kagi no incluye Privacy Pass, así que las ventanas privadas no tienen la sesión iniciada.
settings-kagi-private-link = Las ventanas privadas usan su Session Link.
settings-kagi-private-waiting = Las ventanas privadas inician sesión cuando Kagi envía las búsquedas de Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Las ventanas privadas inician sesión en Kagi con Privacy Pass, y Kagi permite un número fijo de búsquedas al mes. Se renuevan el { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Búsquedas de Kagi agotadas
settings-kagi-tokens-heading = Se han agotado las búsquedas privadas de Kagi de este mes
settings-kagi-tokens-allowance = Las ventanas privadas inician sesión en Kagi con Privacy Pass, y Kagi permite un número fijo de búsquedas al mes.
settings-kagi-tokens-normal = Las ventanas normales siguen buscando en Kagi como siempre.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Bloqueo de anuncios y rastreadores
settings-blocking-description = { -brand-short-name } bloquea los anuncios y los rastreadores que le siguen de un sitio a otro. Los cambios se aplican la próxima vez que se cargue una página.
settings-blocking-keywords = anuncios publicidad bloqueador rastreadores listas de filtros ublock dominios permitidos ads adblock trackers filter lists

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Sin bloqueo
settings-blocking-level-off-description = El bloqueo de anuncios y rastreadores de { -brand-short-name } está desactivado.
settings-blocking-level-balanced = Bloqueo equilibrado
settings-blocking-level-balanced-description = Bloquea anuncios y rastreadores, y rara vez hace que un sitio deje de funcionar.
settings-blocking-level-strict = Bloqueo estricto
settings-blocking-level-strict-description = Bloquea más, como los botones de redes sociales y los sitios de estafas. Algunos sitios pueden dejar de funcionar.
settings-blocking-level-custom = Personalizado
settings-blocking-level-custom-description = Usted elige qué listas de anuncios y rastreadores bloquea { -brand-short-name }, y puede añadir las suyas.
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
settings-blocking-now-custom-added = Ahora es Personalizado, a partir de las listas de { $level }. Se ha añadido { $host }.
settings-blocking-list-added = Se ha añadido { $host }.
settings-blocking-change-failed = No se ha podido cambiar el bloqueo.
settings-blocking-switched = Se ha cambiado a { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = ¿Cambiar a { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Las listas de { $level } sustituyen a su conjunto personalizado.
        [one] Las listas de { $level } sustituyen a su conjunto personalizado. La lista que usted añadió se elimina.
       *[other] Las listas de { $level } sustituyen a su conjunto personalizado. Las { $added } listas que usted añadió se eliminan.
    }
settings-blocking-leave-custom-ok = Usar { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Listas de filtros
settings-blocking-lists-add = Añadir lista
settings-blocking-lists-empty-title = Aún no hay listas
settings-blocking-lists-empty-body = No se bloquea nada hasta que añada una lista por su dirección.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Añadida por usted
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] No se ha podido cargar esta lista hoy. { -brand-short-name } está usando la copia de hace { $days } día.
       *[other] No se ha podido cargar esta lista hoy. { -brand-short-name } está usando la copia de hace { $days } días.
    }
settings-blocking-list-never-loaded = No se ha podido cargar esta lista. Aún no se bloquea nada de esta lista.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Usted añadió esta lista en otro dispositivo. { -brand-short-name } descargará la lista aquí cuando usted lo permita.
settings-blocking-list-allow = Permitir en este dispositivo
settings-blocking-list-trusted-elsewhere = Usted marcó esta lista como de confianza en otro dispositivo. Confíe en la lista también aquí para que pueda ejecutar scriptlets de confianza en este dispositivo.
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
settings-blocking-list-removed = Se ha eliminado { $name }.

## Adding a list by its address

settings-blocking-add-list-label = Dirección de la lista
settings-blocking-add-list-name = Añadir una lista de filtros
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Qué bloquea la lista
settings-blocking-add-list-empty = Pegue la dirección de una lista de filtros.
settings-blocking-add-list-not-https = Introduzca una dirección de lista que empiece por https://.
settings-blocking-add-list-known = { -brand-short-name } ya conoce esta lista. Active la lista abajo.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } obtiene la lista de esta dirección, le pone el nombre de su título y la mantiene actualizada. La lista va en { $category }.
settings-blocking-add-list-failed = Esa dirección no es una lista que { -brand-short-name } pueda añadir.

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
settings-blocking-trust-changed = Mis filtros ha cambiado en otro dispositivo mientras se le preguntaba. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = ¿Permitir { $name } y confiar en ella?
settings-blocking-allow-body = Esta lista es de confianza en otro dispositivo. { settings-blocking-trust-warning } Si permite la lista sin confiar en ella, la lista pierde la confianza en todos los dispositivos.
settings-blocking-allow-ok = Permitir y confiar
settings-blocking-allow-untrusted = Permitir sin confiar

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Dominios permitidos
settings-blocking-allowed-add = Añadir dominio
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } deja pasar todo lo que viene de los dominios de esta lista, esté en el sitio que esté. Para desactivar el bloqueo en un sitio, vaya a Ajustes › Sitios y abra el sitio.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = El bloqueo está desactivado, así que los dominios permitidos no tienen efecto ahora. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Aún no hay dominios permitidos
settings-blocking-allowed-empty-body = Añada un dominio cuando el bloqueo estropee algo que un sitio necesita.
settings-blocking-allowed-remove = Eliminar { $domain }
settings-blocking-allowed-removed = Se ha eliminado { $domain }. Las listas pueden volver a bloquear { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Recién añadido
settings-blocking-allowed-add-label = Dominio
settings-blocking-allowed-add-name = Añadir un dominio permitido
settings-blocking-allowed-add-preview = { -brand-short-name } nunca bloquea las peticiones a este dominio ni a ninguna dirección que dependa del dominio.
settings-blocking-allowed-add-empty = Escriba un dominio o pegue una dirección.
settings-blocking-allowed-add-invalid = Introduzca un dominio como cdn.example.com.
settings-blocking-allowed-already = { $domain } ya está permitido.
settings-blocking-allowed-added = Se ha permitido { $domain }.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Mis filtros
settings-blocking-my-filters-trusted = Permitir que Mis filtros use scriptlets de confianza
settings-blocking-my-filters-note = Escriba aquí sus propias reglas, una por línea, con la sintaxis de uBlock Origin. { -brand-short-name } usa sus reglas junto con las listas.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = El bloqueo está desactivado, así que Mis filtros no tiene efecto ahora. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Sus reglas han cambiado en otro dispositivo, así que vuelva a confiar aquí en Mis filtros para que sus reglas puedan ejecutar scriptlets de confianza.
settings-blocking-my-filters-note-off-changed = El bloqueo está desactivado, así que Mis filtros no tiene efecto ahora. { settings-blocking-my-filters-note } Sus reglas han cambiado en otro dispositivo, así que vuelva a confiar aquí en Mis filtros para que sus reglas puedan ejecutar scriptlets de confianza.
settings-blocking-my-filters-too-long = Estos filtros son demasiado largos para guardarlos.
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
settings-blocking-trusted-scriptlets = Usar scriptlets de confianza de las listas de uBlock Origin y de las listas en las que usted confía

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Anuncios
settings-blocking-category-trackers = Rastreadores
settings-blocking-category-annoyances = Molestias
settings-blocking-category-malware = Estafas y software malicioso
settings-blocking-category-fixes = Correcciones de sitios
settings-blocking-category-other = Otros

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Huella digital
settings-fingerprinting-description = La huella digital es la forma en que un sitio reconoce su dispositivo sin cookies, a partir de detalles como el tamaño de la pantalla, las tipografías y los gráficos. La protección de { -brand-short-name } hace que su dispositivo se parezca a los de otras personas, y rara vez hace que un sitio deje de funcionar.
settings-fingerprinting-keywords = huella digital huellas digitales fingerprinting rfp canvas webgl estricto strict
settings-fingerprinting-windows-label = Protección contra la huella digital
settings-fingerprinting-windows-all = En todas las ventanas
settings-fingerprinting-windows-private = Solo en ventanas privadas
settings-fingerprinting-windows-off = Desactivada
settings-fingerprinting-strict-label = Protección estricta contra la huella digital
settings-fingerprinting-restore = Restaurar los valores predeterminados de { -brand-short-name }
settings-fingerprinting-restored = Se han restaurado los valores predeterminados de { -brand-short-name }.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Algunos ajustes difieren de los valores predeterminados de { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Este interruptor difiere del valor predeterminado de { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Activa los { $total } ajustes estrictos, que le protegen más y pueden hacer que más sitios dejen de funcionar.
settings-fingerprinting-strict-all = Los { $total } ajustes estrictos están activados, y algunos sitios pueden dejar de funcionar.
settings-fingerprinting-strict-some = { $on } de los { $total } ajustes estrictos están activados. Active el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-off-one = { $on } de los { $total } ajustes estrictos están activados. “{ $name }” está desactivado. Active el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-off-two = { $on } de los { $total } ajustes estrictos están activados. “{ $first }” y “{ $second }” están desactivados. Active el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-on-one = { $on } de los { $total } ajustes estrictos está activado. Solo está activado “{ $name }”. Active el interruptor para usar todos los ajustes estrictos.
settings-fingerprinting-strict-some-on-two = { $on } de los { $total } ajustes estrictos están activados. Solo están activados “{ $first }” y “{ $second }”. Active el interruptor para usar todos los ajustes estrictos.

## Privacy and protection: Tracking

settings-tracking-label = Rastreo
settings-tracking-keywords = gpc global privacy control do not track dnt rastreo seguimiento parámetros parametros de consulta redirección redireccion referente tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Quitar los parámetros de rastreo de las direcciones que abra
settings-tracking-bounce = Bloquear el rastreo por redirección
settings-tracking-referrer-trim = No enviar nunca la dirección completa de una página al siguiente sitio al que vaya

## Privacy and protection: Data breach warnings

settings-breaches-label = Avisos de filtraciones de datos
settings-breaches-keywords = filtración filtracion brecha fuga datos breach pwned leak
settings-breaches-warn-label = Avisar sobre sitios con una filtración de datos en el último año
settings-breaches-warn-description = { -brand-short-name } comprueba los sitios con la lista de filtraciones de Have I Been Pwned, que { -brand-short-name } descarga de Mozilla solo mientras este aviso está activado.

## History and data: Private windows

settings-private-label = Ventanas privadas
settings-private-keywords = privado privada notificaciones descargas siempre navegación navegacion privada modo private browsing
settings-private-always-label = Abrir cada ventana nueva como ventana privada
settings-private-always-description = Las ventanas privadas tienen sus Favoritos y no incluyen sus Workspaces ni sus pines. Las ventanas que ya están abiertas no cambian.
settings-private-notifications-label = Permitir que los sitios web envíen notificaciones desde ventanas privadas
settings-private-notifications-description = Su sistema muestra cada notificación fuera de la ventana privada, y conserva la notificación después de que la ventana se cierre.
settings-private-delete-downloads = Eliminar los archivos descargados en una ventana privada cuando la ventana se cierre

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet javascript favoritos favorites
settings-bookmarklets-run = Ejecutar bookmarklets desde Favoritos

## Privacy and protection: Secure DNS

settings-dns-label = DNS seguro
settings-dns-description = Elija cómo busca { -brand-short-name } la dirección de cada sitio que visita.
settings-dns-keywords = dns doh trr dns sobre https dns over https servidor de nombres resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Servidor de nombres
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Nombres internos
settings-dns-exceptions-description = Estos dominios usan siempre el DNS de su red, como los nombres de una red doméstica o de trabajo.

# The three ways to look sites up, each with the line under it.
settings-dns-network = El DNS de su red
settings-dns-network-description = Funciona con nombres internos, VPN y filtros del router. Su red puede ver los sitios que busca.
settings-dns-fallback = Cifrado, con alternativa
settings-dns-fallback-description = Busca los sitios a través del servidor de nombres de abajo, y a través del DNS de su red cuando eso falla.
settings-dns-strict = Solo cifrado
settings-dns-strict-description = Busca los sitios solo a través del servidor de nombres de abajo. Si no se puede acceder al servidor de nombres, los sitios no se cargan.

## History and data: Cookies and site data

settings-cookies-label = Cookies y datos del sitio
settings-cookies-keywords = cookies datos del sitio almacenamiento terceros site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Permitir todas las cookies
settings-cookies-partition = Mantener las cookies de cada sitio en ese sitio
settings-cookies-block-trackers = Bloquear las cookies de rastreadores
settings-cookies-block-unvisited = Bloquear las cookies de sitios que no ha visitado
settings-cookies-block-other-sites = Bloquear las cookies de otros sitios
settings-cookies-block-all = Bloquear todas las cookies

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Ninguno de estos
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Añadir extensión
settings-passwords-save = Guardar
settings-passwords-adding = Añadiendo la extensión del gestor de contraseñas…
settings-passwords-install-failed = No se ha podido instalar la extensión. { -brand-short-name } lo intentará de nuevo la próxima vez que se inicie.
settings-passwords-saved = Guardado.
settings-passwords-failed = No se ha podido cambiar el gestor de contraseñas.
settings-passwords-heading = Gestor de contraseñas
settings-passwords-lead = { -brand-short-name } no guarda contraseñas. Elija su gestor de contraseñas y { -brand-short-name } añadirá la extensión del gestor de contraseñas.

## Passwords: Security keys

settings-security-keys-heading = Claves de seguridad
settings-security-keys-lead = Establezca el PIN de una clave de seguridad física, vea y elimine las claves de acceso que contiene, y añada huellas dactilares.
settings-security-keys-open = Administrar claves de seguridad

## About: Release candidates

settings-release-candidates-label = Versiones candidatas
settings-release-candidates-keywords = versión version candidata beta actualizaciones release candidate updates
settings-release-candidates-receive-label = Recibir actualizaciones de versiones candidatas
settings-release-candidates-receive-description = Pruebe cada versión antes de que se publique. Las versiones normales siguen llegando en cualquier caso.

## About: Advanced

settings-log-level-label = Nivel del registro de diagnóstico
settings-log-level-keywords = registro consola depuración depuracion diagnóstico diagnostico log console debug
settings-log-level-choose = Elija cuánto escribe { -brand-short-name } en la Consola del navegador
settings-log-level-off = Desactivado
settings-log-level-error = Errores
settings-log-level-warn = Advertencias
settings-log-level-info = Información
settings-log-level-debug = Depuración
settings-log-level-all = Todo
settings-about-config-label = Preferencias avanzadas
settings-about-config-description = Un valor incorrecto en about:config puede estropear { -brand-short-name }.
settings-about-config-keywords = about:config preferencias avanzadas preferences
settings-about-config-open = Abrir about:config
settings-troubleshooting-label = Información para solucionar problemas
settings-troubleshooting-description = Vea detalles sobre { -brand-short-name } y este dispositivo para compartirlos cuando informe de un problema.
settings-troubleshooting-keywords = about:support solucionar resolución resolucion de problemas soporte ayuda diagnóstico diagnostico troubleshooting support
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
settings-console-one-extension-tooltip = Mostrar los mensajes de una extensión
settings-console-all-extensions = Todas las extensiones
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Extensión { $id }
