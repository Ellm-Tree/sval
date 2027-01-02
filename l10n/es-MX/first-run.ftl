# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Te damos la bienvenida a { -brand-short-name }
first-run-back = Atrás
first-run-later = Omitir la configuración
first-run-quit = Salir de { -brand-short-name }
first-run-continue = Continuar
first-run-start-browsing = Empezar a navegar
first-run-try-again = Intentar de nuevo
first-run-cancel = Cancelar
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Progreso de la configuración
# "Continue" is the label of first-run-continue.
first-run-step-failed = Algo salió mal. Haz clic en Continuar para intentar de nuevo.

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
first-run-language-failed = { -brand-short-name } no pudo descargar { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Te damos la bienvenida a { -brand-short-name }
first-run-intro-welcome-body = Aquí tienes un vistazo rápido de cómo funciona { -brand-short-name }.
first-run-intro-workspaces-heading = Tus pestañas viven en Workspaces
first-run-intro-workspaces-body = Un Workspace contiene las pestañas y los grupos de lo que estés haciendo. Usa el selector que está arriba de tus pestañas para moverte entre Workspaces. Muestra pestañas lado a lado con los Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Presiona { $keys } para abrir el Launcher
first-run-intro-launcher-body = Escribe para buscar en la web, saltar a cualquier pestaña abierta en cualquier Workspace o ejecutar un comando. Usa los atajos con @ para buscar en sitios específicos.
first-run-intro-data-heading = Tus datos siguen siendo tuyos
first-run-intro-data-body = { -brand-short-name } bloquea las formas en que las empresas te rastrean. Tus pestañas se sincronizan a través de un almacenamiento que tú controlas, y { -brand-short-name } no recopila datos personales. Un asistente de IA en este dispositivo puede usar { -brand-short-name } solo si tú quieres. Si no, la IA puede estar completamente desactivada.
first-run-intro-next = Siguiente
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Comenzar
first-run-intro-skip = Saltar

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nueva pestaña
first-run-scene-work-name = Trabajo
first-run-scene-work-tab-roadmap = Plan del trimestre
first-run-scene-work-tab-inbox = Bandeja de entrada
# Two tabs shown side by side.
first-run-scene-work-split-review = Revisión de diseño
first-run-scene-work-split-spec = Borrador de specs
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lanzamiento
first-run-scene-work-group-tab-press = Kit de prensa
first-run-scene-work-group-tab-status = Página de estado
first-run-scene-home-name = Casa
first-run-scene-home-tab-groceries = Súper
first-run-scene-home-tab-bill = Recibo de luz
first-run-scene-home-tab-recipes = Recetas para la semana
first-run-scene-home-group-name = Jardín
first-run-scene-home-group-tab-seeds = Pedido de semillas
first-run-scene-home-group-tab-tomato = Cuidado del jitomate
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Viaje a Lisboa
first-run-scene-trip-tab-flights = Vuelos
first-run-scene-trip-tab-apartment = Departamento en Alfama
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
first-run-scene-launcher-tab-title = Lisboa: departamento en Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tranvía 28 · Tranvías de Lisboa
first-run-scene-launcher-suggestion-weather = lisboa clima en mayo
first-run-scene-launcher-suggestion-train = lisboa a oporto en tren
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = ¿Es la primera vez que usas { -brand-short-name }?
first-run-question-new = Es mi primera vez con { -brand-short-name }
first-run-question-new-detail = Configura { -brand-short-name } en este dispositivo.
first-run-question-join = Uso { -brand-short-name } en otro dispositivo
first-run-question-join-detail = Trae tus Workspaces a este dispositivo.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Elige la carpeta con la que sincroniza tu otro dispositivo
first-run-join-folder-body = { -brand-short-name } busca tus Workspaces en esa carpeta.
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
first-run-send-report = Enviar reporte…
first-run-start-new-instead = Mejor empezar de cero
first-run-start-syncing-here = Empezar a sincronizar aquí
first-run-folder-empty = Ningún otro dispositivo está sincronizando con esta carpeta.
first-run-folder-empty-icloud = Ningún otro dispositivo está sincronizando con esta carpeta. Si acabas de configurar iCloud Drive en este dispositivo, puede que tus archivos todavía se estén descargando.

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
first-run-smb-choose = Elige una carpeta en { $host }
first-run-smb-not-kept = { -brand-short-name } no pudo guardar la contraseña, así que { -brand-short-name } no usó la carpeta.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Elige una carpeta de { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Atrás
first-run-cloud-new-folder = Nueva carpeta…
first-run-cloud-folder-name = Nombre de la carpeta
first-run-cloud-create = Crear
first-run-cloud-use = Usar esta carpeta
first-run-cloud-loading = Cargando…
first-run-cloud-creating = Creando “{ $name }”…
first-run-cloud-setting-up = Preparando tu { $name }…
first-run-cloud-empty = No hay carpetas
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Aún no hay carpetas. { -brand-short-name } solo puede ver las carpetas que crea en tu Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } no pudo iniciar sesión en { $name }.
first-run-cloud-not-kept = { -brand-short-name } no pudo guardar el inicio de sesión de { $name }, así que { -brand-short-name } no usó la carpeta.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Escribe el código de tu otro dispositivo
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = En tu otro dispositivo, ve a Ajustes › Sincronización y dispositivos › Tus dispositivos y elige Agregar un dispositivo… para mostrar un código.
first-run-code-label = Código
first-run-code-wrong = Ese código no funcionó. Revisa el código en tu otro dispositivo y escríbelo de nuevo.
first-run-waiting-for-service = Esperando a que { $service } sincronice desde tu otro dispositivo…
first-run-waiting = Esperando a tu otro dispositivo…
first-run-waiting-note-service = Esto puede tardar unos minutos. Tu otro dispositivo también debe guardar en { $folder }.
first-run-waiting-note = Tu otro dispositivo también debe guardar en { $folder }.
first-run-use-backup = Restaurar desde una copia de seguridad
first-run-join-backup-heading = Escribe tu clave de respaldo
first-run-join-backup-body = { -brand-short-name } te mostró esta clave cuando configuraste la sincronización. Busca la clave en tu administrador de contraseñas, o en el archivo o la hoja impresa que guardaste.
first-run-backup-label = Clave de respaldo
first-run-adopting = Abriendo tus pestañas y ajustes…
first-run-joined = Tus pestañas y ajustes ya están aquí.

## What is wrong with the folder, when joining fails

first-run-problem-gone = La carpeta ya no está. Si la carpeta está en una unidad de red o una unidad USB, vuelve a conectar la unidad.
first-run-problem-denied = { -brand-short-name } no tiene permiso para cambiar archivos en la carpeta.
first-run-problem-offline = { -brand-short-name } no puede leer la carpeta. Si la carpeta está en una unidad de red, revisa que tengas conexión a la red.
first-run-problem-too-large = { -brand-short-name } no puede abrir un archivo de la carpeta porque el archivo es demasiado grande.
first-run-problem-bug = { -brand-short-name } no puede abrir tus pestañas y ajustes. Es un problema de { -brand-short-name }. Envía un reporte para que se pueda corregir el problema.

## Importing from another browser

first-run-import-heading = Trae tu información de otro navegador
first-run-import-body = Tus pestañas abiertas llegan en Workspaces. Cada perfil o Space se convierte en un Workspace de { -brand-short-name }. Tus marcadores van al menú Favoritos de { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Tu tarjeta de Arc también viene, junto con tus años en Arc. Podrás ver la tarjeta cuando termine la configuración.

## The first Workspace

first-run-workspace-heading = Ponle nombre a tu primer Workspace
first-run-workspace-body = Un Workspace contiene las pestañas y los grupos de lo que estés haciendo.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Mi Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Elige un motor de búsqueda
first-run-search-join-body = Tu otro dispositivo usa { $engine }, así que { -brand-short-name } eligió { $engine } como predeterminado aquí.
first-run-search-detail-ddg = No te rastrea. Los anuncios solo dependen de lo que buscas.
first-run-search-detail-startpage = Los resultados de Google, sin que Google te rastree.
first-run-search-detail-brave = Resultados propios de Brave. No arma un perfil tuyo.
first-run-search-detail-kagi = De paga, sin anuncios. Puedes subir o bajar sitios en los resultados.
first-run-search-detail-google = El que más resultados tiene. Te rastrea para mostrar anuncios.
first-run-search-detail-bing = El buscador de Microsoft. Te rastrea para mostrar anuncios.
first-run-search-detail-ecosia = Usa sus ganancias para plantar árboles.
first-run-search-detail-qwant = Con sede en Europa. No guarda tu historial de búsqueda.
first-run-search-detail-perplexity = Respuestas de IA, con enlaces a las fuentes.
first-run-search-detail-wikipedia = Busca solo en Wikipedia.
first-run-search-kagi = Kagi necesita una cuenta.
first-run-search-kagi-sign-in = Iniciar sesión en Kagi
first-run-search-kagi-open = Se abrió una ventana nueva. Inicia sesión en Kagi ahí.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Abrir de nuevo
first-run-search-kagi-signed-in = Sesión iniciada en Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Inicia sesión o regístrate en Kagi. Esta ventana se cierra sola cuando termines.

## How much to block

first-run-privacy-heading = ¿Cuánto debe bloquear { -brand-short-name }?
first-run-privacy-off = Sin bloqueo
first-run-privacy-off-detail = Los sitios cargan todos los anuncios y rastreadores que piden.
first-run-privacy-balanced = Bloqueo equilibrado
first-run-privacy-balanced-detail = Bloquea anuncios y rastreadores. La mayoría de los sitios funcionan como siempre.
first-run-privacy-strict = Bloqueo estricto
first-run-privacy-strict-detail = También bloquea los avisos de cookies, los botones de redes sociales y los rastreadores en los enlaces. Algunos sitios pueden fallar.
first-run-privacy-always-on = Elijas lo que elijas, { -brand-short-name } te seguirá advirtiendo sobre sitios de estafas y de malware.

## The password manager

first-run-password-manager-heading = ¿Qué administrador de contraseñas usas?
first-run-password-manager-body = { -brand-short-name } no guarda tus contraseñas. Elige tu administrador de contraseñas y { -brand-short-name } instalará su extensión.
# The last choice, after the password managers' names.
first-run-password-manager-none = Ninguno de estos
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = No se instaló ninguna extensión de contraseñas. Puedes elegir una más tarde en Ajustes › Contraseñas › Administrador de contraseñas.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Unas cosas más
first-run-more-body = Puedes cambiar estas opciones más tarde en Ajustes.
first-run-more-on = Activado
first-run-more-off = Desactivado
first-run-more-panel-side-title = Panel del Workspace
first-run-more-panel-side-text = Elige de qué lado de la ventana va el panel del Workspace.
first-run-more-panel-side-left = Izquierda
first-run-more-panel-side-right = Derecha
first-run-more-toolbar-title = Barra de direcciones
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Elige dónde va la barra de direcciones. Zero-G hace flotar la barra de direcciones sobre la página y oculta el panel del Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = Arriba
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Asistentes de IA
first-run-more-agents-text = Permite que los asistentes de IA de este dispositivo usen { -brand-short-name }. Tú apruebas primero a cada asistente.
# A checkbox under the AI assistants setting.
first-run-more-tools = Permitir que los sitios web ofrezcan herramientas a los asistentes de IA
first-run-more-tools-detail = Un sitio web puede ofrecer herramientas a los agentes, como buscar en una tienda o comparar productos. Tú apruebas primero cada sitio web.
first-run-more-default-browser-title = Navegador predeterminado
first-run-more-default-browser-text = Haz que { -brand-short-name } sea tu navegador web predeterminado.
first-run-more-default-browser-yes = Sí
first-run-more-default-browser-no = No
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Sincroniza tus Workspaces directamente con tus otros dispositivos, para que los cambios lleguen en unos segundos dentro de la misma red o de una red privada como Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Te damos la bienvenida, { $title }.
first-run-welcome-card = ¡Te damos la bienvenida a { -brand-short-name }! Esta es tu tarjeta de { -brand-short-name }, un recuerdo divertido por unirte a { -brand-short-name }. Esperamos que disfrutes tu tarjeta de { -brand-short-name }. Por favor, envíanos tus comentarios si tienes alguno.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = ¡Te damos la bienvenida a { -brand-short-name }! Esta es tu tarjeta de { -brand-short-name }, un recuerdo divertido por unirte a { -brand-short-name }. Como antes usabas Arc, trajimos los datos de tu tarjeta de Arc. Esperamos que disfrutes tu tarjeta de { -brand-short-name }. Por favor, envíanos tus comentarios si tienes alguno.
first-run-welcome-sync-new = Por ahora, tus pestañas solo se guardan en este dispositivo.
first-run-welcome-sync-join = Tus Workspaces se sincronizan con tu otro dispositivo a través de la carpeta que elegiste.
first-run-welcome-sync-here = Tus Workspaces se sincronizan a través de la carpeta que elegiste.
first-run-welcome-set-up-sync = Configurar la sincronización
first-run-welcome-importing = { -brand-short-name } está trayendo tu información de { $browser }.
first-run-welcome-imported = { -brand-short-name } trajo tu información de { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Elige la carpeta que comparten tus dispositivos

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Tarjeta de { -brand-short-name }
first-run-card-saved = Se guardó en tu carpeta de descargas como { $file }.
first-run-card-save-failed = No se pudo guardar la imagen.
# The dialog's title.
first-run-card-dialog-title = Tu tarjeta de { -brand-short-name }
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
first-run-card-done = Listo

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } no aceptó el nombre de usuario y la contraseña que ingresaste.
first-run-remote-cloud-sign-in = { $name } no aceptó el inicio de sesión de { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } aceptó el nombre de usuario y la contraseña, pero la cuenta no tiene acceso a la carpeta que elegiste.
first-run-remote-smb-denied-share = { $host } aceptó el nombre de usuario y la contraseña, pero la cuenta no tiene acceso al recurso compartido que ingresaste.
first-run-remote-cloud-denied = Tu { $name } no permite que { -brand-short-name } abra la carpeta que elegiste.
first-run-remote-smb-gone-folder = { -brand-short-name } no encuentra la carpeta que elegiste en { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } no encuentra el recurso compartido que ingresaste en { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } no encuentra la carpeta que elegiste en tu { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } no encuentra ningún almacenamiento en tu { $name }. Abre { $name } en una pestaña del navegador para configurar tu almacenamiento e inténtalo de nuevo.
first-run-remote-cloud-refused = { -brand-short-name } no pudo abrir tu { $name } porque { $name } devolvió un error: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } no pudo abrir tu { $name } porque { -brand-short-name } no pudo leer lo que devolvió { $name }.
first-run-remote-cloud-setting-up = { $name } todavía está preparando tu almacenamiento. Intenta de nuevo en unos minutos.
first-run-remote-smb-unreachable = { -brand-short-name } no puede conectarse a { $host }. Revisa la dirección del servidor y asegúrate de que este dispositivo esté en la misma red que el servidor.
first-run-remote-cloud-unreachable = { -brand-short-name } no puede conectarse a { $name }. Revisa tu conexión a internet.
first-run-remote-webdav-sign-in = { $host } no aceptó el nombre de usuario y la contraseña que ingresaste.
first-run-remote-webdav-denied = { $name } no permite que { -brand-short-name } abra la carpeta.
first-run-remote-webdav-gone = { -brand-short-name } no encuentra una carpeta WebDAV en { $host }. Revisa la dirección del servidor.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } no encuentra la carpeta “{ $folder }” en { $name }.
first-run-remote-webdav-not-webdav = { $host } no ofrece WebDAV en la dirección que ingresaste. Revisa la dirección del servidor.
first-run-remote-webdav-certificate = Este dispositivo no confía en el certificado que usa { $host }.
first-run-remote-webdav-refused = { -brand-short-name } no pudo abrir la carpeta porque { $name } devolvió un error: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } no puede conectarse a { $host } por HTTPS. Revisa la dirección del servidor y tu conexión de red.
first-run-remote-nextcloud-gone = { -brand-short-name } no encuentra tus archivos en { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } no pudo abrir la carpeta en Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } no encuentra un Nextcloud en { $host }. Revisa la dirección del servidor.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } no pudo iniciar sesión en Nextcloud.
first-run-remote-make-refused = { -brand-short-name } no pudo crear la carpeta porque { $name } devolvió un error: { $code }.
first-run-remote-make-not-made = { $name } no pudo crear una carpeta con ese nombre. Prueba con otro nombre.
first-run-remote-make-denied = { $name } no permite que { -brand-short-name } cree la carpeta.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Si macOS pregunta si { -brand-short-name } puede usar “{ $label }”, elige Permitir siempre.
