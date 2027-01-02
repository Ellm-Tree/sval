# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Permitir
agents-ask-deny = Denegar
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Recordar para
agents-ask-site = El agente “{ $agent }” quiere abrir { $site }.
agents-ask-site-computer = El agente “{ $agent }” quiere abrir { $site }, un servicio en este dispositivo.
agents-ask-site-network = El agente “{ $agent }” quiere abrir { $site }, un dispositivo en tu red local.
agents-ask-allow-all-sites = Permitir todos los sitios
agents-ask-downloads = El agente “{ $agent }” quiere descargar archivos de { $site }.
agents-ask-downloads-always-allow = Permitir siempre las descargas
agents-ask-downloads-always-deny = Denegar siempre las descargas
agents-ask-downloads-always-allow-site = Permitir siempre las descargas de { $site }
agents-ask-downloads-always-deny-site = Denegar siempre las descargas de { $site }
agents-ask-uploads = El agente “{ $agent }” quiere subir archivos de este dispositivo a { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Permitir envía solo estos archivos. Permitir siempre también deja que { $agent } envíe a { $site } archivos de { $folders } sin volver a preguntar, según lo que elijas abajo. Para los archivos ocultos se sigue preguntando. Ahora { $agent } pide enviar:
agents-ask-uploads-always-allow = Permitir siempre las subidas
agents-ask-uploads-always-deny = Denegar siempre las subidas
agents-ask-uploads-always-allow-site = Permitir siempre las subidas a { $site }
agents-ask-uploads-always-deny-site = Denegar siempre las subidas a { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Permitir siempre cubre
agents-ask-uploads-folder-only = Solo esta carpeta
agents-ask-uploads-subfolders = Esta carpeta y las carpetas que contiene
agents-ask-devtools = El agente “{ $agent }” quiere usar las herramientas para desarrolladores en { $site }.
agents-ask-devtools-detail = { $agent } puede leer los mensajes de la consola y el tráfico de red de las páginas de { $site }, y ejecutar scripts en esas páginas. Los mensajes de la consola, el tráfico de red y los scripts pueden llegar a datos de tu cuenta, códigos de inicio de sesión o lo que escribes. { -brand-short-name } recuerda tu respuesta. Puedes cambiar tu respuesta en Ajustes › Agentes.
agents-ask-devtools-detail-site = { $agent } puede leer los mensajes de la consola y el tráfico de red de las páginas de { $site }, y ejecutar scripts en esas páginas. Los mensajes de la consola, el tráfico de red y los scripts pueden llegar a datos de tu cuenta, códigos de inicio de sesión o lo que escribes. { -brand-short-name } recuerda tu respuesta para { $site }. Puedes cambiar tu respuesta en Ajustes › Agentes.
agents-ask-markup = El agente “{ $agent }” quiere leer y agregar notas de Markup en { $site }.
agents-ask-remove-notes = El agente “{ $agent }” quiere eliminar notas de Markup que el agente no agregó.
agents-ask-remembered = { -brand-short-name } recuerda tu respuesta. Puedes cambiar tu respuesta en Ajustes › Agentes.
agents-ask-remembered-site = { -brand-short-name } recuerda tu respuesta para { $site }. Puedes cambiar tu respuesta en Ajustes › Agentes.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } bloqueó un archivo reemplazado
       *[other] { -brand-short-name } bloqueó archivos reemplazados
    }
agents-files-replaced =
    { $count ->
        [one] El agente “{ $agent }” pidió subir { $files } a { $site }. Otro archivo reemplazó a { $files } después de que { -brand-short-name } revisó la subida, así que { -brand-short-name } bloqueó el reemplazo.
       *[other] El agente “{ $agent }” pidió subir { $files } a { $site }. Otros archivos reemplazaron a { $files } después de que { -brand-short-name } revisó la subida, así que { -brand-short-name } bloqueó los reemplazos.
    }
agents-files-replaced-settings = Ajustes de agentes
agents-files-replaced-dismiss = Descartar

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = El agente “{ $agent }” quiere abrir una app desde { $site }.
agents-ask-app-detail-named = { $site } pide abrir un enlace { $scheme } con { $app }. Permitir abre solo este enlace:
agents-ask-app-detail = { $site } pide abrir un enlace { $scheme } en otra app. Permitir abre solo este enlace:
agents-ask-app-always-allow = Permitir siempre los enlaces { $scheme }
agents-ask-app-always-deny = Denegar siempre los enlaces { $scheme }
agents-ask-app-always-allow-site = Permitir siempre los enlaces { $scheme } de { $site }
agents-ask-app-always-deny-site = Denegar siempre los enlaces { $scheme } de { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [one] { $site } ofrece { $count } herramienta al agente “{ $agent }”: { $tools }. ¿Permitir que { $agent } vea y use la herramienta?
       *[other] { $site } ofrece { $count } herramientas al agente “{ $agent }”: { $tools }. ¿Permitir que { $agent } vea y use las herramientas?
    }
agents-ask-tools-more = { $site } ofrece { $count } herramientas al agente “{ $agent }”: { $tools } y { $more } más. ¿Permitir que { $agent } vea y use las herramientas?
agents-ask-tools-detail = { $site } escribió estas herramientas y sus descripciones. { -brand-short-name } de todos modos pregunta antes de que una herramienta envíe algo sobre lo que tus ajustes para { $site } piden preguntar.
agents-ask-tool-call = El agente “{ $agent }” quiere usar la herramienta “{ $tool }” de { $site }.
agents-ask-tool-call-detail = El código propio de { $site } ejecuta esta herramienta, y la herramienta puede hacer todo lo que puede hacer tu cuenta en { $site }. { $site } describe así la herramienta: { $description }
agents-ask-tool-call-detail-undescribed = El código propio de { $site } ejecuta esta herramienta, y la herramienta puede hacer todo lo que puede hacer tu cuenta en { $site }. { $site } describe así la herramienta: (sin descripción)
agents-ask-tool-call-sends = La herramienta enviaría: { $sent }
agents-ask-tool-always-allow = Permitir siempre “{ $tool }”
agents-ask-tool-always-allow-site = Permitir siempre “{ $tool }” en { $site }
agents-ask-tools-always-deny = Denegar siempre las herramientas de este sitio
agents-ask-tools-always-deny-site = Denegar siempre las herramientas de { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = El agente “{ $agent }” está por enviar:
agents-ask-writes-detail = Al hacer clic o escribir en la página se enviaron estas solicitudes. ¿Permitirlas?
agents-ask-writes-detail-late = Una página en la que el agente hizo clic o escribió envió estas solicitudes después de que el agente terminó. ¿Permitirlas?
# The last line of the list of requests.
agents-ask-writes-more = y { $count } más
agents-ask-writes-always-allow = Permitir siempre los cambios
agents-ask-writes-always-deny = Denegar siempre los cambios
agents-ask-writes-always-allow-sites = Permitir siempre los cambios en { $sites }
agents-ask-writes-always-deny-sites = Denegar siempre los cambios en { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = ¿Vincular el agente “{ $agent }” con { -brand-short-name }?
agents-pair-detail = El agente recibe una ventana y un Workspace aparte, y puede navegar en el Workspace mientras tú lo ves.
agents-pair-again = “{ $agent }” ya se había vinculado antes. Los Workspaces y los permisos de las sesiones anteriores se conservan.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Aislado
agents-pair-asked-isolated = { $agent } pidió un Workspace aislado. El agente empieza sin sesión en todos los sitios.
agents-pair-asked-shared = { $agent } pidió un Workspace compartido. El agente puede usar tus sesiones en todos los sitios.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Mejor permitir que el agente use mis sesiones
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Mejor aislar el Workspace, para que el agente empiece sin sesión
agents-pair-deny = Denegar
agents-pair-allow = Vincular

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Tarea: { $task }
agents-pair-fact-client = Cliente: { $client }
agents-pair-fact-dir = Se inició en: { $dir }
agents-pair-fact-started = Inicio: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } controla este Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } controla este Workspace.
agents-overlay-stopped = Detuviste a { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Detuviste a { $agent }. El agente no puede actuar hasta que presiones Reanudar.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } te está esperando: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Esta página quiere que confirmes que eres una persona. Elige Tomar el control para hacerlo.
agents-overlay-take = Tomar el control
agents-overlay-take-tooltip = Pausa al agente y usa este Workspace tú. Devuélvele el Workspace al agente cuando termines.
agents-overlay-stop = Detener agente
agents-overlay-stop-label = Detener a { $agent }
agents-overlay-stop-tooltip = Detiene al agente y termina lo que está haciendo. El agente no puede volver a actuar hasta que presiones Reanudar.
agents-overlay-resume = Reanudar
agents-overlay-resume-label = Reanudar a { $agent }
agents-overlay-resume-tooltip = Permite que el agente vuelva a actuar en este Workspace.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Ser amable: máximo { $rate } acción por segundo en cada sitio
       *[other] Ser amable: máximo { $rate } acciones por segundo en cada sitio
    }
agents-bar-you-control = Tú controlas este Workspace.
agents-bar-give-back = Devolver el Workspace a { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Tú controlas este Workspace. El botón Devolver el Workspace a { $agent } está arriba de la página.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Haciendo clic
agents-did-click = Hizo clic
agents-doing-type = Escribiendo
agents-did-type = Escribió
agents-doing-fill-form = Llenando un formulario
agents-did-fill-form = Llenó un formulario
agents-doing-select-option = Eligiendo una opción
agents-did-select-option = Eligió una opción
agents-doing-press-keys = Presionando teclas
agents-did-press-keys = Presionó teclas
agents-doing-scroll = Desplazándose
agents-did-scroll = Se desplazó
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Respondiendo a la página
agents-did-answer-dialog = Respondió un cuadro de diálogo
agents-doing-upload = Subiendo un archivo
agents-did-upload = Subió un archivo
agents-doing-read-notes = Leyendo notas de Markup
agents-did-read-notes = Terminó de leer notas de Markup
agents-doing-add-note = Agregando una nota de Markup
agents-did-add-note = Agregó una nota de Markup
agents-doing-reply-note = Respondiendo a una nota de Markup
agents-did-reply-note = Respondió a una nota de Markup
agents-doing-remove-note = Eliminando una nota de Markup
agents-did-remove-note = Eliminó una nota de Markup
agents-doing-list-requests = Leyendo solicitudes de red
agents-did-list-requests = Terminó de leer solicitudes de red
agents-doing-read-request = Leyendo una solicitud de red
agents-did-read-request = Terminó de leer una solicitud de red
agents-doing-read-page = Leyendo la página
agents-did-read-page = Terminó de leer la página
# The agent takes a screenshot.
agents-doing-screenshot = Viendo la página
agents-did-screenshot = Vio la página
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Leyendo una página
agents-did-read-new-page = Leyó una página
agents-doing-wait = Esperando a la página
agents-did-wait = Esperó a la página
agents-doing-read-console = Leyendo la consola
agents-did-read-console = Terminó de leer la consola
agents-doing-run-script = Ejecutando un script
agents-did-run-script = Ejecutó un script
agents-doing-read-styles = Leyendo estilos
agents-did-read-styles = Terminó de leer estilos
agents-doing-open-tab = Abriendo una pestaña
agents-did-open-tab = Abrió una pestaña
agents-doing-navigate = Yendo a una página
agents-did-navigate = Fue a una página
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Acceso de agentes
agents-access-switch = Permitir que los agentes de IA usen { -brand-short-name }
agents-status-off = Ningún agente de IA puede conectarse a { -brand-short-name }.
agents-status-on = Activado.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Activado. { $count } agente vinculado.
       *[other] Activado. { $count } agentes vinculados.
    }
agents-status-on-none = Activado. Aún no hay agentes vinculados.
agents-problem = El acceso de agentes no pudo iniciarse.
agents-problem-file = El acceso de agentes no pudo iniciarse: { -brand-short-name } no puede leer su lista de agentes vinculados.
agents-problem-directory = El acceso de agentes no pudo iniciarse: { -brand-short-name } no puede hacer privada su carpeta de agentes.
agents-page-tools-switch = Permitir que los sitios ofrezcan herramientas a los agentes
agents-page-tools-description = Un sitio puede ofrecer a los agentes de IA acciones como buscar o agregar al carrito.
agents-page-tools-description-off = Un sitio puede ofrecer a los agentes de IA acciones como buscar o agregar al carrito. Activa el acceso de agentes para cambiar este ajuste.
agents-tailnet-switch = Permitir que los agentes de IA de tu tailnet usen { -brand-short-name }
agents-tailnet-switch-off = Activa el acceso de agentes para cambiar este ajuste.
agents-tailnet-switch-off-kept = { -brand-short-name } conserva tu inicio de sesión y tus ajustes de Tailscale. Activa el acceso de agentes para cambiar este ajuste.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Límites para todos los agentes
agents-polite-rate-label = Límite de velocidad para agentes amables
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Mientras Ser amable esté marcado en la tarjeta de un agente, el agente hace como máximo este número de acciones por segundo en un sitio.
agents-polite-rate-error = Escribe un número entero del 1 al 100.
agents-wait-label = Cuánto esperan los agentes tu respuesta
agents-wait-description = Cuando un agente pide hacer algo, { -brand-short-name } muestra una pregunta y el agente espera tu respuesta durante este tiempo.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minuto
       *[other] { $count } minutos
    }
agents-wait-hours =
    { $count ->
        [one] { $count } hora
       *[other] { $count } horas
    }
agents-retention-label = Eliminar los Workspaces de agentes sin usar
agents-retention-description = Cuando ninguna sesión ha usado el Workspace de un agente durante este tiempo, { -brand-short-name } elimina el Workspace y las pestañas del Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Después de { $count } día
       *[other] Después de { $count } días
    }
agents-retention-never = Nunca
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Permitir que WebDriver use las cookies de tus Workspaces
agents-webdriver-cookies-description = { -brand-short-name } les da a las pestañas que abre WebDriver un Workspace aparte, con cookies aparte. Con este ajuste activado, los scripts de WebDriver obtienen tus sesiones.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Sin conectar.
agents-client-connected = Conectada.
agents-client-changed = Esta app tiene una entrada de { -brand-short-name } que tú cambiaste. Conectar reemplaza la entrada.
agents-client-moved = Esta app apunta a un { -brand-short-name } que cambió de lugar. Conectar actualiza la entrada de la app.
agents-client-broken = Esta app apunta a un { -brand-short-name } que no está en este dispositivo. Corregir hace que la app apunte a este { -brand-short-name }.
agents-client-missing = No se encontró en este dispositivo.
agents-client-unreadable = { -brand-short-name } no puede leer los ajustes de esta app, así que los deja como están.
agents-client-connect = Conectar
agents-client-connect-label = Conectar { $app }
agents-client-disconnect = Desconectar
agents-client-disconnect-label = Desconectar { $app }
agents-client-fix = Corregir
agents-client-fix-label = Corregir { $app }
agents-client-not-changed = { -brand-short-name } no pudo cambiar los ajustes de { $app }. Usa la ruta o el JSON de abajo para agregar { -brand-short-name } a mano.
agents-client-claude-code-connected = Claude Code está conectado. Inicia una nueva sesión de Claude Code para usar { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code está desconectado. Inicia una nueva sesión de Claude Code para que deje de usar { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop está conectado. Sal de Claude Desktop y vuelve a abrirlo para usar { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop está desconectado. Sal de Claude Desktop y vuelve a abrirlo para que deje de usar { -brand-short-name }.
agents-client-chatgpt-connected = La app de escritorio de ChatGPT y Codex están conectados. Reinicia la app de ChatGPT o Codex para usar { -brand-short-name }.
agents-client-chatgpt-disconnected = La app de escritorio de ChatGPT y Codex están desconectados. Reinicia la app de ChatGPT y Codex para que los dos dejen de usar { -brand-short-name }.
agents-client-cursor-connected = Cursor está conectado. Reinicia Cursor para usar { -brand-short-name }.
agents-client-cursor-disconnected = Cursor está desconectado. Reinicia Cursor para que deje de usar { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe está conectado. Inicia una nueva sesión de Vibe para usar { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe está desconectado. Inicia una nueva sesión de Vibe para que deje de usar { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME trae al frente cada ventana nueva, así que cuando una app de IA inicia { -brand-short-name }, { -brand-short-name } se abre encima de la ventana en la que estás. Para que { -brand-short-name } se quede detrás de la ventana en la que estás, ejecuta { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Copiado
agents-copy-failed = No se pudo copiar. El texto está seleccionado.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Aún no hay agentes vinculados
agents-list-empty-body = Los agentes que vincules aparecen en esta lista.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Este agente no tiene reglas de sitios.
        [one] Este agente tiene { $count } regla de sitio.
       *[other] Este agente tiene { $count } reglas de sitios.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    En los demás sitios, Abrir páginas está en { $open ->
        [allow] Permitir
        [deny] Denegar
       *[ask] Preguntar
    } y Hacer cambios está en { $changes ->
        [allow] Permitir
        [deny] Denegar
       *[ask] Preguntar
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    En los demás sitios, Abrir páginas está en { $open ->
        [allow] Permitir
        [deny] Denegar
       *[ask] Preguntar
    }, Hacer cambios está en { $changes ->
        [allow] Permitir
        [deny] Denegar
       *[ask] Preguntar
    } y Herramientas del sitio está en { $tools ->
        [off] Desactivado
        [on] Activado
       *[ask] Preguntar
    }.
# A link to the agent's page.
agents-row-permissions = Permisos
agents-row-permissions-label = Permisos de { $agent }
agents-row-unpair = Desvincular
agents-row-unpair-label = Desvincular { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agentes
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Ajustes
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Permisos
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Desvincular
agents-page-unpair-note = Al desvincular, el agente se desconecta y sus permisos se eliminan.
agents-page-unpair = Desvincular { $agent }
agents-unpair-title = ¿Desvincular { $agent }?
agents-unpair-body = { $agent } se desconecta ahora, y { -brand-short-name } elimina los permisos del agente. Para volver a usar { -brand-short-name }, el agente tiene que vincularse de nuevo.
agents-unpair-ok = Desvincular
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Eliminar también el Workspace de este agente y las pestañas del Workspace
       *[other] Eliminar también los { $count } Workspaces de este agente y las pestañas de los Workspaces
    }
agents-unpaired = Se desvinculó { $agent }. La conexión del agente está cerrada.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace sin título

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Preguntar
agents-setting-allow = Permitir
agents-setting-deny = Denegar
agents-every-site = Todos los sitios
agents-every-site-note = Un sitio que tiene su propia regla abajo sigue esa regla en cada ajuste que la regla cambia.
agents-open-name = Abrir páginas
agents-open-every-label = Abrir páginas en todos los sitios
agents-open-every-ask = { -brand-short-name } te pregunta la primera vez que el agente abre un sitio, y tu respuesta se vuelve la regla propia de ese sitio.
agents-open-every-allow = El agente abre y lee las páginas de un sitio sin preguntar, excepto un servicio en este dispositivo u otro dispositivo en tu red local.
agents-open-every-deny = El agente no puede abrir un sitio que no tiene regla propia.
agents-changes-name = Hacer cambios
agents-changes-every-label = Hacer cambios en todos los sitios
agents-changes-every-ask = { -brand-short-name } te pregunta antes de que el agente envíe un formulario o haga otro cambio en un sitio.
agents-changes-every-allow = El agente envía formularios y hace otros cambios en un sitio sin preguntar.
agents-changes-every-deny = El agente no puede enviar formularios ni hacer otros cambios en un sitio.
agents-tools-heading = Herramientas del sitio
agents-tools-label = Herramientas del sitio para este agente
agents-tools-off = Desactivado
agents-tools-ask = Preguntar
agents-tools-on = Activado
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Desactivado: este agente nunca ve las herramientas de ningún sitio. { -brand-short-name } conserva los ajustes por sitio y las herramientas recordadas de este agente.
agents-tools-ask-note = Preguntar: { -brand-short-name } te pregunta antes de cada llamada a una herramienta que hace este agente. La regla propia de un sitio, abajo, puede permitir o bloquear las herramientas de ese sitio.
agents-tools-on-note = Activado: las llamadas a herramientas siguen el nivel de acceso del sitio. Las herramientas recordadas se ejecutan sin preguntar. La regla propia de un sitio, abajo, puede permitir o bloquear las herramientas de ese sitio.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Activa “Permitir que los sitios ofrezcan herramientas a los agentes” para que este agente pueda usar las herramientas que ofrecen los sitios.
agents-tools-hint-go = Ir a Ajustes › Agentes
agents-notes-heading = Notas de Markup
agents-notes-remove-label = Eliminar notas que el agente no agregó
agents-notes-remove-what = Si el agente puede eliminar notas que agregaste tú, otras personas u otros agentes.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Sitios con reglas propias
agents-rules-add = Agregar sitio
agents-rules-empty-title = Aún no hay reglas de sitios
agents-rules-empty-body = Tus respuestas a las preguntas de { -brand-short-name } aparecen aquí como reglas.
agents-rules-search = Buscar una regla de sitio
# The name of the choice of which rules the list shows.
agents-rules-filter = Mostrar
agents-rules-filter-all = Todas las reglas
agents-rules-filter-open-allowed = Abrir páginas permitido
agents-rules-filter-open-denied = Abrir páginas denegado
agents-rules-filter-changes-allowed = Hacer cambios permitido
agents-rules-filter-changes-denied = Hacer cambios denegado
agents-rules-filter-files = Con una regla de archivos, de herramientas para desarrolladores o de apps
agents-rules-filter-tools = Herramientas del sitio permitidas
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Ninguna regla coincide con “{ $query }”.
agents-rules-none-of-kind = No hay reglas de este tipo.
agents-rules-clear = Borrar
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Mostrar { $count } más
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Recién agregada
# Opens a rule's settings.
agents-rule-change = Cambiar regla
agents-rule-label = Regla para { $site }
agents-rule-remove = Eliminar regla
agents-rule-remove-label = Eliminar la regla para { $site }
agents-rule-removed = Se eliminó la regla para { $site }. Ahora se aplica ahí el valor predeterminado.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Se eliminó la regla para { $site }. Ahora se aplica ahí la regla para { $parent }.
agents-not-saved = { -brand-short-name } no pudo guardar ese cambio.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = El agente puede { $can }.
agents-rule-summary-cannot = El agente no puede { $cannot }.
agents-rule-summary-both = El agente puede { $can }, y no puede { $cannot }.
agents-rule-can-open = abrir las páginas del sitio
agents-rule-cannot-open = abrir las páginas del sitio
agents-rule-can-changes = hacer cambios
agents-rule-cannot-changes = hacer cambios
agents-rule-can-download = descargar archivos
agents-rule-cannot-download = descargar archivos
agents-rule-can-upload =
    { $count ->
        [one] subir archivos desde { $count } carpeta
       *[other] subir archivos desde { $count } carpetas
    }
agents-rule-cannot-upload = subir archivos
agents-rule-can-devtools = usar las herramientas para desarrolladores
agents-rule-cannot-devtools = usar las herramientas para desarrolladores
agents-rule-can-markup = usar las notas de Markup
agents-rule-cannot-markup = usar las notas de Markup
agents-rule-can-apps =
    { $count ->
        [one] abrir { $count } app más
       *[other] abrir otras { $count } apps
    }
agents-rule-cannot-apps =
    { $count ->
        [one] abrir { $count } app más
       *[other] abrir otras { $count } apps
    }
agents-rule-cannot-any-app = abrir otras apps
agents-rule-can-tools = usar las herramientas del sitio
agents-rule-cannot-tools = usar las herramientas del sitio
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered =
    { $count ->
        [one] { -brand-short-name } recuerda { $count } herramienta del sitio.
       *[other] { -brand-short-name } recuerda { $count } herramientas del sitio.
    }

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Igual que en todos los sitios ({ $answer ->
        [allow] Permitir
        [deny] Denegar
       *[ask] Preguntar
    })
agents-rule-open-what = Si el agente puede abrir y leer las páginas del sitio.
agents-rule-open-label = Abrir páginas en { $site }
agents-rule-changes-what = Si el agente puede enviar formularios y hacer otros cambios en el sitio.
agents-rule-changes-label = Hacer cambios en { $site }
agents-rule-downloads-name = Descargas
agents-rule-downloads-what = Si el agente puede guardar archivos del sitio en este dispositivo.
agents-rule-downloads-label = Descargas en { $site }
agents-rule-uploads-name = Subidas
agents-rule-uploads-what = Si el agente puede enviar archivos de este dispositivo al sitio.
agents-rule-uploads-label = Subidas en { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Permitir desde { $count } carpeta
       *[other] Permitir desde { $count } carpetas
    }
agents-rule-devtools-name = Herramientas para desarrolladores
agents-rule-devtools-what = Si el agente puede leer los mensajes de la consola y el tráfico de red de las páginas del sitio, y ejecutar scripts en esas páginas.
agents-rule-devtools-label = Herramientas para desarrolladores en { $site }
agents-rule-markup-name = Notas de Markup
agents-rule-markup-what = Si el agente puede leer las notas de las páginas del sitio, agregar notas y respuestas, marcar pendientes como terminados y eliminar las notas propias del agente.
agents-rule-markup-label = Notas de Markup en { $site }
agents-rule-apps-name = Apps
agents-rule-apps-what = Si el agente puede abrir enlaces del sitio en otra app, como Zoom.
agents-rule-apps-label = Apps en { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } app
       *[other] { $count } apps
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Enlaces { $scheme } de { $site }
agents-rule-tools-name = Herramientas del sitio
agents-rule-tools-what = Si el agente puede usar las herramientas que el sitio ofrece a los agentes.
agents-rule-tools-label = Herramientas del sitio en { $site }
agents-rule-tools-allowed = Permitidas
agents-rule-tools-blocked = Bloqueadas
agents-rule-tools-cannot-open = El agente no puede abrir { $site }, así que { $site } no puede ofrecerle herramientas al agente.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Se bloquearon las herramientas en { $site }. Se olvidó { $count } herramienta recordada.
       *[other] Se bloquearon las herramientas en { $site }. Se olvidaron { $count } herramientas recordadas.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Se olvidó { $count } herramienta recordada en { $site }.
       *[other] Se olvidaron { $count } herramientas recordadas en { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Herramientas recordadas
agents-remembered-label = Herramientas recordadas en { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Aún no hay ninguna. { -brand-short-name } recuerda una herramienta cuando eliges Permitir siempre en su pregunta. La pregunta aparece mientras el ajuste Herramientas del sitio de este agente está en Activado.
agents-remembered-only-on = { -brand-short-name } usa las herramientas recordadas solo mientras el ajuste Herramientas del sitio de este agente está en Activado.
agents-remembered-remove-label = Quitar { $tool } de { $site }
agents-remembered-forgot = Se olvidó { $tool } en { $site }. { -brand-short-name } preguntará la próxima vez.
agents-upload-folders-title = Carpetas de subida
agents-upload-folders-label = Carpetas de subida en { $site }
agents-upload-folder-remove-label = Quitar { $path } de { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = y las carpetas que contiene
agents-upload-folder-only = solo esta carpeta
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Solo esta carpeta
agents-upload-folder-narrow-label = Permitir solo los archivos que están directamente en { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Sitio o dirección
agents-add-name = Agregar una regla de sitio
agents-add-error = Escribe un sitio como ebay.co.uk, o pega una dirección.
agents-add-open-label = Abrir páginas en el sitio nuevo
agents-add-open-allow = Abrir páginas: Permitir
agents-add-open-deny = Abrir páginas: Denegar
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Se aplica a
agents-add-scope-site = Todo el sitio
agents-add-empty = Escribe un sitio, o pega una dirección de la pestaña del agente.
agents-add-exists = { $name } ya tiene una regla.
agents-add-show-rule = Mostrar la regla
agents-add-covers-host = La regla cubre { $name } y todas las direcciones bajo { $name }.
agents-add-covers-suffix = La regla cubre solo { $site }. Cada sitio bajo { $site }, como example.{ $site }, tiene sus propias reglas.
agents-add-covers-site = La regla cubre { $site } y todas las direcciones bajo { $site }.
agents-add-covers-site-example = La regla cubre { $site } y todas las direcciones bajo { $site }, como www.{ $site }.
agents-add-covers-site-unless = La regla cubre { $site } y todas las direcciones bajo { $site }, a menos que una dirección tenga su propia regla.
agents-add-covers-site-example-unless = La regla cubre { $site } y todas las direcciones bajo { $site }, como www.{ $site }, a menos que una dirección tenga su propia regla.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } es parte de { $site }.
agents-added = Se agregó { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Activado. Conectado a { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Activado. Conectado a { $tailnet } como { $login }.
agents-tailnet-connecting = Conectando a tu tailnet…
agents-tailnet-failed = El asistente de Tailscale de { -brand-short-name } no pudo conectarse a tu tailnet.
agents-tailnet-sign-in = Iniciar sesión en Tailscale
agents-tailnet-sign-in-key = Iniciar sesión con un archivo de clave de autenticación…
agents-tailnet-sign-in-failed = { -brand-short-name } no pudo obtener un enlace de inicio de sesión de Tailscale. Intenta de nuevo.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Elige un archivo de clave de autenticación de Tailscale
agents-tailnet-key-failed = { -brand-short-name } no pudo iniciar sesión con la clave de autenticación. Intenta de nuevo.
agents-tailnet-turn-on-failed = No se pudo activar el acceso de agentes a través de Tailscale. Revisa que este dispositivo permita que el asistente de Tailscale de { -brand-short-name } se inicie cuando inicias sesión, e inténtalo de nuevo.
agents-tailnet-turn-off-failed = { -brand-short-name } no pudo desactivar por completo el acceso de agentes a través de Tailscale. Intenta de nuevo.
agents-tailnet-off-title = ¿Desactivar el acceso de agentes a través de Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } sale de tu tailnet y borra el inicio de sesión y todos los ajustes de Detalles de Tailscale: quién puede conectarse, qué pueden hacer los agentes en los sitios, los sitios de Avanzado y las apps que se han conectado.
agents-tailnet-off-ok = Desactivar y borrar
agents-tailnet-helper-note = El asistente de Tailscale de { -brand-short-name } mantiene activado el acceso de agentes a través de Tailscale después de que sales de { -brand-short-name }, y se inicia de nuevo cuando inicias sesión en este dispositivo.
agents-tailnet-save-failed = { -brand-short-name } no pudo guardar el cambio. Intenta de nuevo.
agents-tailnet-list-not-sent = { -brand-short-name } guardó el cambio, pero el asistente de Tailscale de { -brand-short-name } no recibió la nueva lista de quién puede conectarse. Intenta de nuevo.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Los agentes de tu tailnet pueden llegar a { -brand-short-name } en esta dirección:
agents-tailnet-address-label = Dirección de { -brand-short-name } en la tailnet
agents-tailnet-address-copy-label = Copiar la dirección de { -brand-short-name } en la tailnet
agents-tailnet-copy = Copiar
agents-tailnet-apps-setup = Instrucciones de configuración para apps de IA
agents-tailnet-app-claude-code-note = Ejecuta este comando en una terminal.
agents-tailnet-app-cursor-note = Agrega esto al archivo mcp.json de Cursor.
agents-tailnet-app-codex-note = Agrega esto al archivo config.toml de Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Otras apps
agents-tailnet-app-other-note = En una app que solo ejecuta servidores MCP locales, agrega un servidor que ejecute este comando.
agents-tailnet-config-label = Configuración para { $app }
agents-tailnet-config-copy-label = Copiar la configuración para { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Quién puede conectarse
agents-tailnet-who-people = Dispositivos de estas personas
agents-tailnet-who-devices = Más estos dispositivos
agents-tailnet-who-select-all = Seleccionar todo
agents-tailnet-who-select-none = Ninguno
agents-tailnet-who-you = Tú
agents-tailnet-who-you-login = Tú ({ $login })
agents-tailnet-who-tag = Dispositivos con la etiqueta { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Dispositivos con la etiqueta { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Ninguno
agents-tailnet-picked-none-added = Ninguno agregado
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } persona
       *[other] { $count } personas
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } etiqueta
       *[other] { $count } etiquetas
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } dispositivo
       *[other] { $count } dispositivos
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } y { $second }
agents-tailnet-picked-three = { $first }, { $second } y { $third }
agents-tailnet-tag-warning = Cualquier dispositivo con esta etiqueta puede conectarse, incluidos los dispositivos que se agreguen después.
agents-tailnet-user-warning = Los dispositivos de esta persona tienen el mismo acceso que tus dispositivos.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Qué pueden hacer los agentes en los sitios
agents-tailnet-access-full = Leer y actuar
agents-tailnet-access-full-description = Los agentes pueden abrir cualquier sitio que no hayas bloqueado, y hacer clic, escribir y enviar formularios.
agents-tailnet-access-read-only = Solo leer
agents-tailnet-access-read-only-description = Los agentes pueden abrir cualquier sitio que no hayas bloqueado y leer las páginas del sitio, pero nunca hacer clic, escribir ni enviar formularios.
agents-tailnet-downloads-switch = Los agentes pueden descargar archivos
agents-tailnet-uploads-switch = Los agentes pueden subir archivos de una carpeta seleccionada
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Elige la carpeta desde la que los agentes pueden subir archivos
agents-tailnet-uploads-folder = Los agentes pueden subir archivos de { $folder }.
agents-tailnet-devtools-switch = Los agentes pueden usar las herramientas para desarrolladores
agents-tailnet-isolated-switch = Los agentes trabajan en un Workspace aislado
agents-tailnet-isolated-note = Un Workspace aislado tiene sus propias sesiones y cookies, así que los agentes no pueden usar las tuyas.
agents-tailnet-combination-warning = Los agentes actúan en los sitios con tus sesiones, así que cualquier página que lea un agente podría engañarlo para que haga cosas en tus cuentas mientras nadie lo está viendo.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Sitios que los agentes pueden usar
agents-tailnet-sites-use-empty = Los agentes siguen los ajustes de arriba en todos los sitios. Agrega un sitio para darle ajustes propios.
agents-tailnet-sites-local-note = Para que los agentes puedan llegar a un dispositivo de tu red local, agrega la dirección del dispositivo, como 192.168.1.7.
agents-tailnet-sites-blocked-heading = Sitios que los agentes no pueden abrir
agents-tailnet-sites-blocked-empty = No hay ningún sitio bloqueado.
agents-tailnet-sites-add = Agregar sitio…
agents-tailnet-sites-edit = Editar…
agents-tailnet-sites-edit-label = Editar { $site }
agents-tailnet-sites-remove = Quitar
agents-tailnet-sites-remove-label = Quitar { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Los agentes pueden { $allowed }.
agents-tailnet-site-summary-none = { $level }. Sin descargas, subidas ni herramientas para desarrolladores.
agents-tailnet-site-can-download = descargar archivos
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = subir archivos de { $folder }
agents-tailnet-site-can-devtools = usar las herramientas para desarrolladores en el sitio
agents-tailnet-dialog-use-title = Sitios que los agentes pueden usar
agents-tailnet-dialog-blocked-title = Sitios que los agentes no pueden abrir
agents-tailnet-dialog-site = Sitio
agents-tailnet-dialog-site-error = Escribe un sitio, como example.com, o una dirección, como 192.168.1.7.
agents-tailnet-dialog-access = Acceso
agents-tailnet-dialog-downloads = Descargas
agents-tailnet-dialog-uploads = Subidas
agents-tailnet-dialog-devtools = Herramientas para desarrolladores
agents-tailnet-dialog-allow = Permitir
agents-tailnet-dialog-deny = Denegar
agents-tailnet-dialog-add = Agregar
agents-tailnet-dialog-save = Guardar
agents-tailnet-dialog-cancel = Cancelar

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Apps que se han conectado
agents-tailnet-entries-empty = Aún no se ha conectado ninguna app.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } en { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Detener
agents-tailnet-entry-stop-label = Detener { $name }
agents-tailnet-entry-resume = Reanudar
agents-tailnet-entry-resume-label = Reanudar { $name }
agents-tailnet-entry-delete = Eliminar Workspaces
agents-tailnet-entry-delete-label = Eliminar los Workspaces de { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] ¿Eliminar el Workspace de { $name }?
       *[other] ¿Eliminar los { $count } Workspaces de { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } también elimina todas las pestañas del Workspace.
       *[other] { -brand-short-name } también elimina todas las pestañas de los Workspaces.
    }
agents-tailnet-delete-ok = Eliminar

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Conectar una app de IA
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Instrucciones de configuración para apps de IA
# Connect is the button beside each app in the list.
agents-clients-note = Conectar agrega { -brand-short-name } a los ajustes de una app, para que la app pueda usar { -brand-short-name } mientras el acceso de agentes está activado.
agents-clients-other-heading = Otras apps
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = En otra app que ejecute servidores MCP locales, agrega un servidor llamado sval que ejecute este archivo, o pega este JSON en la configuración de la app.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Ruta de sval-mcp
agents-clients-copy-path = Copiar
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Configuración de MCP para { -brand-short-name }
agents-clients-copy-json = Copiar JSON
agents-paired-heading = Agentes vinculados
agents-paired-off = El acceso de agentes está desactivado. Activa el acceso de agentes para ver y cambiar tus agentes vinculados. { -brand-short-name } conserva las vinculaciones y los permisos de los agentes.
agents-paired-loading = Cargando agentes…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Detalles de Tailscale
