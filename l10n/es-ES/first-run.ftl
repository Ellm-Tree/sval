# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Bienvenido a { -brand-short-name }
first-run-back = Atrás
first-run-later = Saltar la configuración
first-run-quit = Salir de { -brand-short-name }
first-run-continue = Continuar
first-run-start-browsing = Empezar a navegar
first-run-try-again = Reintentar
first-run-cancel = Cancelar
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Progreso de la configuración
# "Continue" is the label of first-run-continue.
first-run-step-failed = Algo ha salido mal. Haga clic en Continuar para intentarlo de nuevo.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Idioma
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Progreso de la descarga
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } no ha podido descargar { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Bienvenido a { -brand-short-name }
first-run-intro-welcome-body = Este es un vistazo rápido a cómo funciona { -brand-short-name }.
first-run-intro-workspaces-heading = Sus pestañas viven en Workspaces
first-run-intro-workspaces-body = Un Workspace contiene las pestañas y los grupos de aquello en lo que esté trabajando. Use el selector que hay encima de sus pestañas para pasar de un Workspace a otro. Muestre pestañas una junto a otra con los Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Pulse { $keys } para abrir el Launcher
first-run-intro-launcher-body = Escriba para buscar en la web, saltar a cualquier pestaña abierta de cualquier Workspace o ejecutar un comando. Use los atajos con @ para buscar en sitios concretos.
first-run-intro-data-heading = Sus datos siguen siendo suyos
first-run-intro-data-body = { -brand-short-name } bloquea las formas en que las empresas le rastrean. Sus pestañas se sincronizan a través de un almacenamiento que usted controla, y { -brand-short-name } no recopila datos personales. Un asistente de IA en este dispositivo solo puede usar { -brand-short-name } si usted quiere; si no, la IA puede estar desactivada por completo.
first-run-intro-next = Siguiente
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Empezar
first-run-intro-skip = Saltar

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nueva pestaña
first-run-scene-work-name = Trabajo
first-run-scene-work-tab-roadmap = Hoja de ruta T3
first-run-scene-work-tab-inbox = Bandeja de entrada
# Two tabs shown side by side.
first-run-scene-work-split-review = Revisión de diseño
first-run-scene-work-split-spec = Borrador de requisitos
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lanzamiento
first-run-scene-work-group-tab-press = Dosier de prensa
first-run-scene-work-group-tab-status = Página de estado
first-run-scene-home-name = Casa
first-run-scene-home-tab-groceries = Lista de la compra
first-run-scene-home-tab-bill = Factura de la luz
first-run-scene-home-tab-recipes = Cenas rápidas
first-run-scene-home-group-name = Huerto
first-run-scene-home-group-tab-seeds = Pedido de semillas
first-run-scene-home-group-tab-tomato = Cuidado de tomates
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Viaje a Lisboa
first-run-scene-trip-tab-flights = Vuelos
first-run-scene-trip-tab-apartment = Apartamento en Alfama
first-run-scene-trip-tab-tram = Horarios del tranvía 28
first-run-scene-trip-group-name = Comida
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisboa
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lisb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lisboa: apartamento en Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tranvía 28 · Tranvías de Lisboa
first-run-scene-launcher-suggestion-weather = lisboa tiempo en mayo
first-run-scene-launcher-suggestion-train = lisboa oporto tren
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = ¿Es la primera vez que usa { -brand-short-name }?
first-run-question-new = { -brand-short-name } es nuevo para mí
first-run-question-new-detail = Configurar { -brand-short-name } en este dispositivo.
first-run-question-join = Uso { -brand-short-name } en otro dispositivo
first-run-question-join-detail = Traer sus Workspaces a este dispositivo.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Elija la carpeta con la que sincroniza su otro dispositivo
first-run-join-folder-body = { -brand-short-name } busca sus Workspaces en esa carpeta.
first-run-choose-folder = Elegir carpeta…
first-run-connect-smb = Conectar a un servidor SMB…
first-run-connect-webdav = Conectar a un servidor WebDAV…
first-run-connect-cloud = Conectar a { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Configurando la sincronización a través de { $where }…
first-run-connecting = Conectando a { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Conectado a { $where }
first-run-folder-chosen = Carpeta elegida
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Cambiar
first-run-choose-another = Elegir otra carpeta
first-run-send-report = Enviar informe…
first-run-start-new-instead = Empezar de cero
first-run-start-syncing-here = Empezar a sincronizar aquí
first-run-folder-empty = Ningún otro dispositivo está sincronizando con esta carpeta.
first-run-folder-empty-icloud = Ningún otro dispositivo está sincronizando con esta carpeta. Si acaba de configurar iCloud Drive en este dispositivo, puede que sus archivos aún se estén descargando.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Conectar a un servidor WebDAV
first-run-nextcloud-heading = Conectar a Nextcloud
first-run-smb-heading = Conectar a un servidor SMB
first-run-smb-host = Dirección del servidor
# The name of a shared folder on the server.
first-run-smb-share = Recurso compartido
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Compartido
first-run-smb-user = Nombre de usuario
first-run-smb-password = Contraseña
first-run-smb-connect = Conectar
first-run-smb-choose = Elija una carpeta en { $host }
first-run-smb-not-kept = { -brand-short-name } no ha podido guardar la contraseña, así que { -brand-short-name } no ha usado la carpeta.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Elija una carpeta de { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Atrás
first-run-cloud-new-folder = Nueva carpeta…
first-run-cloud-folder-name = Nombre de la carpeta
first-run-cloud-create = Crear
first-run-cloud-use = Usar esta carpeta
first-run-cloud-loading = Cargando…
first-run-cloud-creating = Creando “{ $name }”…
first-run-cloud-setting-up = Configurando su { $name }…
first-run-cloud-empty = No hay carpetas
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Aún no hay carpetas. { -brand-short-name } solo puede ver las carpetas que crea en su Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } no ha podido iniciar sesión en { $name }.
first-run-cloud-not-kept = { -brand-short-name } no ha podido guardar el inicio de sesión de { $name }, así que { -brand-short-name } no ha usado la carpeta.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Escriba el código de su otro dispositivo
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = En su otro dispositivo, vaya a Ajustes › Sincronización y dispositivos › Sus dispositivos y elija Añadir un dispositivo… para mostrar un código.
first-run-code-label = Código
first-run-code-wrong = Ese código no ha funcionado. Compruebe el código en su otro dispositivo y escríbalo de nuevo.
first-run-waiting-for-service = Esperando a que { $service } sincronice desde su otro dispositivo…
first-run-waiting = Esperando a su otro dispositivo…
first-run-waiting-note-service = Esto puede tardar unos minutos. Su otro dispositivo también debe guardar en { $folder }.
first-run-waiting-note = Su otro dispositivo también debe guardar en { $folder }.
first-run-use-backup = Restaurar desde una copia de seguridad
first-run-join-backup-heading = Escriba su clave de respaldo
first-run-join-backup-body = { -brand-short-name } le mostró esta clave cuando configuró la sincronización. Busque la clave en su gestor de contraseñas o en el archivo o la copia impresa que guardó.
first-run-backup-label = Clave de respaldo
first-run-adopting = Abriendo sus pestañas y ajustes…
first-run-joined = Sus pestañas y ajustes ya están aquí.

## What is wrong with the folder, when joining fails

first-run-problem-gone = La carpeta ya no está. Si la carpeta está en una unidad de red o una unidad USB, vuelva a conectar la unidad.
first-run-problem-denied = { -brand-short-name } no tiene permiso para cambiar archivos en la carpeta.
first-run-problem-offline = { -brand-short-name } no puede leer la carpeta. Si la carpeta está en una unidad de red, compruebe que está conectado a la red.
first-run-problem-too-large = { -brand-short-name } no puede abrir un archivo de la carpeta porque el archivo es demasiado grande.
first-run-problem-bug = { -brand-short-name } no puede abrir sus pestañas y ajustes. Es un problema de { -brand-short-name }. Envíe un informe para que se pueda corregir el problema.

## Importing from another browser

first-run-import-heading = Traiga su información de otro navegador
first-run-import-body = Sus pestañas abiertas llegan en Workspaces. Cada perfil o Space se convierte en un Workspace de { -brand-short-name }. Sus marcadores van al menú Favoritos de { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Su tarjeta de Arc también viene, junto con sus años en Arc. Podrá ver la tarjeta cuando termine la configuración.

## The first Workspace

first-run-workspace-heading = Ponga nombre a su primer Workspace
first-run-workspace-body = Un Workspace contiene las pestañas y los grupos de aquello en lo que esté trabajando.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Workspace predeterminado
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Elija un buscador
first-run-search-join-body = Su otro dispositivo usa { $engine }, así que { -brand-short-name } lo ha establecido aquí como predeterminado.
first-run-search-detail-ddg = No le rastrea. Los anuncios solo se basan en lo que busca.
first-run-search-detail-startpage = Los resultados de Google, sin que Google le rastree.
first-run-search-detail-brave = Resultados propios de Brave. No crea un perfil de usted.
first-run-search-detail-kagi = De pago, sin anuncios. Puede dar más o menos peso a cada sitio.
first-run-search-detail-google = El que más resultados tiene. Le rastrea para mostrar anuncios.
first-run-search-detail-bing = El buscador de Microsoft. Le rastrea para mostrar anuncios.
first-run-search-detail-ecosia = Usa sus beneficios para plantar árboles.
first-run-search-detail-qwant = Con sede en Europa. No guarda su historial de búsqueda.
first-run-search-detail-perplexity = Respuestas de IA, con enlaces a las fuentes.
first-run-search-detail-wikipedia = Busca solo en Wikipedia.
first-run-search-kagi = Kagi necesita una cuenta.
first-run-search-kagi-sign-in = Iniciar sesión en Kagi
first-run-search-kagi-open = Se ha abierto una ventana nueva. Inicie sesión en Kagi en esa ventana.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Abrir de nuevo
first-run-search-kagi-signed-in = Sesión iniciada en Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Inicie sesión o regístrese en Kagi. Esta ventana se cierra sola cuando termine.

## How much to block

first-run-privacy-heading = ¿Cuánto debe bloquear { -brand-short-name }?
first-run-privacy-off = Sin bloqueo
first-run-privacy-off-detail = Los sitios cargan todos los anuncios y rastreadores que piden.
first-run-privacy-balanced = Bloqueo equilibrado
first-run-privacy-balanced-detail = Bloquea anuncios y rastreadores. La mayoría de los sitios funcionan como siempre.
first-run-privacy-strict = Bloqueo estricto
first-run-privacy-strict-detail = Bloquea también los avisos de cookies, los botones de redes sociales y los rastreadores en los enlaces. Algunos sitios pueden dejar de funcionar.
first-run-privacy-always-on = Elija lo que elija, { -brand-short-name } le seguirá avisando de los sitios de estafas y de software malicioso.

## The password manager

first-run-password-manager-heading = ¿Qué gestor de contraseñas usa?
first-run-password-manager-body = { -brand-short-name } no guarda sus contraseñas. Elija su gestor de contraseñas y { -brand-short-name } instalará su extensión.
# The last choice, after the password managers' names.
first-run-password-manager-none = Ninguno de estos
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = No se instala ninguna extensión de contraseñas. Puede elegir una más adelante en Ajustes › Contraseñas › Gestor de contraseñas.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Unas cuantas cosas más
first-run-more-body = Puede cambiar estas opciones más adelante en Ajustes.
first-run-more-on = Activado
first-run-more-off = Desactivado
first-run-more-panel-side-title = Panel del Workspace
first-run-more-panel-side-text = Elija en qué lado de la ventana va el panel del Workspace.
first-run-more-panel-side-left = Izquierda
first-run-more-panel-side-right = Derecha
first-run-more-toolbar-title = Barra de direcciones
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Elija dónde va la barra de direcciones. Zero-G hace flotar la barra de direcciones sobre la página y oculta el panel del Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = Arriba
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Asistentes de IA
first-run-more-agents-text = Permita que los asistentes de IA de este dispositivo usen { -brand-short-name }. Usted sigue aprobando antes cada asistente.
# A checkbox under the AI assistants setting.
first-run-more-tools = Permitir que los sitios web ofrezcan herramientas a los asistentes de IA
first-run-more-tools-detail = Un sitio web puede ofrecer herramientas a los agentes, como buscar en una tienda o comparar productos. Usted aprueba antes cada sitio web.
first-run-more-default-browser-title = Navegador predeterminado
first-run-more-default-browser-text = Haga de { -brand-short-name } su navegador web predeterminado.
first-run-more-default-browser-yes = Sí
first-run-more-default-browser-no = No
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Sincronice sus Workspaces directamente con sus otros dispositivos, para que los cambios lleguen en pocos segundos en la misma red o en una red privada como Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Le damos la bienvenida, { $title }.
first-run-welcome-card = ¡Bienvenido a { -brand-short-name }! Esta es su tarjeta de { -brand-short-name }, un recuerdo divertido por unirse a { -brand-short-name }. Esperamos que disfrute de su tarjeta de { -brand-short-name }. Por favor, envíenos su opinión si tiene alguna.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = ¡Bienvenido a { -brand-short-name }! Esta es su tarjeta de { -brand-short-name }, un recuerdo divertido por unirse a { -brand-short-name }. Como usted venía de Arc, hemos traído los datos de su tarjeta de Arc. Esperamos que disfrute de su tarjeta de { -brand-short-name }. Por favor, envíenos su opinión si tiene alguna.
first-run-welcome-sync-new = Por ahora, sus pestañas solo se guardan en este dispositivo.
first-run-welcome-sync-join = Sus Workspaces se sincronizan con su otro dispositivo a través de la carpeta que ha elegido.
first-run-welcome-sync-here = Sus Workspaces se sincronizan a través de la carpeta que ha elegido.
first-run-welcome-set-up-sync = Configurar la sincronización
first-run-welcome-importing = { -brand-short-name } está trayendo su información de { $browser }.
first-run-welcome-imported = { -brand-short-name } ha traído su información de { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Elija la carpeta que comparten sus dispositivos

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Tarjeta de { -brand-short-name }
first-run-card-saved = Guardada en su carpeta de descargas como { $file }.
first-run-card-save-failed = No se ha podido guardar la imagen.
# The dialog's title.
first-run-card-dialog-title = Su tarjeta de { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = En Arc desde
first-run-card-fact-sval = En { -brand-short-name } desde
first-run-card-fact-next = Próxima estrella
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Pestañas abiertas
first-run-card-stat-favorites = Favoritos
first-run-card-stat-pins = Pines
first-run-card-stat-devices = Dispositivos que han sincronizado
first-run-card-stat-rules = Reglas en Mis filtros
first-run-card-stat-blocked = Rastreadores y anuncios bloqueados en este dispositivo
# The button that saves the card's picture.
first-run-card-save = Guardar imagen
first-run-card-done = Hecho

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } no ha aceptado el nombre de usuario y la contraseña que ha introducido.
first-run-remote-cloud-sign-in = { $name } no ha aceptado el inicio de sesión de { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } ha aceptado el nombre de usuario y la contraseña, pero la cuenta no tiene acceso a la carpeta que ha elegido.
first-run-remote-smb-denied-share = { $host } ha aceptado el nombre de usuario y la contraseña, pero la cuenta no tiene acceso al recurso compartido que ha introducido.
first-run-remote-cloud-denied = Su { $name } no permite que { -brand-short-name } abra la carpeta que ha elegido.
first-run-remote-smb-gone-folder = { -brand-short-name } no encuentra la carpeta que ha elegido en { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } no encuentra el recurso compartido que ha introducido en { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } no encuentra la carpeta que ha elegido en su { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } no encuentra ningún almacenamiento en su { $name }. Abra { $name } en una pestaña del navegador para configurar su almacenamiento e inténtelo de nuevo.
first-run-remote-cloud-refused = { -brand-short-name } no ha podido abrir su { $name } porque { $name } ha devuelto un error: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } no ha podido abrir su { $name } porque { -brand-short-name } no ha podido leer lo que { $name } ha devuelto.
first-run-remote-cloud-setting-up = { $name } aún está configurando su almacenamiento. Inténtelo de nuevo dentro de unos minutos.
first-run-remote-smb-unreachable = { -brand-short-name } no puede conectar con { $host }. Compruebe la dirección del servidor y asegúrese de que este dispositivo está en la misma red que el servidor.
first-run-remote-cloud-unreachable = { -brand-short-name } no puede conectar con { $name }. Compruebe su conexión a Internet.
first-run-remote-webdav-sign-in = { $host } no ha aceptado el nombre de usuario y la contraseña que ha introducido.
first-run-remote-webdav-denied = { $name } no permite que { -brand-short-name } abra la carpeta.
first-run-remote-webdav-gone = { -brand-short-name } no encuentra una carpeta WebDAV en { $host }. Compruebe la dirección del servidor.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } no encuentra la carpeta “{ $folder }” en { $name }.
first-run-remote-webdav-not-webdav = { $host } no ofrece WebDAV en la dirección que ha introducido. Compruebe la dirección del servidor.
first-run-remote-webdav-certificate = Este dispositivo no confía en el certificado que usa { $host }.
first-run-remote-webdav-refused = { -brand-short-name } no ha podido abrir la carpeta porque { $name } ha devuelto un error: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } no puede conectar con { $host } por HTTPS. Compruebe la dirección del servidor y su conexión de red.
first-run-remote-nextcloud-gone = { -brand-short-name } no encuentra sus archivos en { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } no ha podido abrir la carpeta en Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } no encuentra un Nextcloud en { $host }. Compruebe la dirección del servidor.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } no ha podido iniciar sesión en Nextcloud.
first-run-remote-make-refused = { -brand-short-name } no ha podido crear la carpeta porque { $name } ha devuelto un error: { $code }.
first-run-remote-make-not-made = { $name } no ha podido crear una carpeta con ese nombre. Pruebe con otro nombre.
first-run-remote-make-denied = { $name } no permite que { -brand-short-name } cree la carpeta.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Si macOS pregunta si { -brand-short-name } puede usar “{ $label }”, elija Permitir siempre.
