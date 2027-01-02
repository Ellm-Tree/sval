# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Enviar opinión
# The name of the field the message is typed in.
feedback-message-label = Mensaje
feedback-message-placeholder = Un problema, una idea, lo que sea. Si algo ha salido mal, ¿qué estaba haciendo?
feedback-email = Correo electrónico (opcional)
feedback-reply-title = Añada su correo electrónico si quiere ayuda
feedback-reply-body = Sin su dirección de correo electrónico no podemos responderle ni ayudarle a resolver el problema. Respondemos a todas las personas que añaden una dirección de correo electrónico.
feedback-privacy-note = { -brand-short-name } envía solo lo que aparece en esta lista. Nada en el informe le identifica a menos que añada su correo electrónico, y el servidor de { -brand-short-name } no guarda su dirección IP.
feedback-cancel = Cancelar
feedback-send = Enviar
feedback-sending = Enviando…
# The Send button after a send has failed.
feedback-send-again = Enviar de nuevo
feedback-close = Cerrar
feedback-thanks = Gracias, su opinión se ha enviado.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referencia: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Enviar informe…
feedback-report-sent = Informe enviado

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Se envía con su opinión
feedback-list-meta =
    { $count ->
        [one] { $count } elemento · { $size }
       *[other] { $count } elementos · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Se envía siempre
# A mark on a crash that was sent before.
feedback-tag-sent = Enviado
feedback-too-large = Demasiado grande para enviarlo
# Opens an item to show exactly what would be sent.
feedback-view = Ver

## An item opened with View

feedback-back = Atrás
feedback-view-meta = { $size } · exactamente como se envía
feedback-view-meta-too-large = { $size } · demasiado grande para enviarlo
feedback-crash-explanation = Una instantánea de un fallo es binaria, así que aquí se muestra lo que contiene. Si la instantánea se envía, se envía exactamente como está en el disco.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Tamaño
feedback-crash-time = Hora
# The kind of process that crashed.
feedback-crash-process = Proceso
feedback-crash-id = ID del fallo
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Bibliotecas que el proceso había cargado
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Bibliotecas que el proceso había cargado · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Las anotaciones del fallo, que se envían con la instantánea como extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = No se ha podido conectar con el servidor de opiniones de { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } no ha podido conectarse a feedback.sval.app. Compruebe su conexión a Internet y los ajustes de proxy o cortafuegos, y envíe de nuevo.
feedback-offline-title = No tiene conexión
feedback-offline-body = Conéctese a Internet y envíe de nuevo. Su mensaje y lo que ha elegido se conservan.
feedback-server-title = El servidor de opiniones de { -brand-short-name } ha tenido un problema
feedback-server-body = feedback.sval.app ha respondido con el error { $status }. El problema está en el lado de { -brand-short-name }. Inténtelo de nuevo dentro de unos minutos.
feedback-server-body-no-status = feedback.sval.app no ha respondido. El problema está en el lado de { -brand-short-name }. Inténtelo de nuevo dentro de unos minutos.
feedback-rejected-title = El servidor de opiniones de { -brand-short-name } no ha aceptado el informe
# Under feedback-rejected-title.
feedback-rejected-body = El servidor de opiniones ha respondido con el error { $status }.
feedback-rejected-body-no-status = El servidor de opiniones no ha aceptado el informe.
feedback-collect-title = No se ha podido preparar el informe
feedback-collect-body = { -brand-short-name } no ha podido reunir lo que se envía con su opinión.
feedback-try-again = Reintentar

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Versión de { -brand-short-name } y su sistema
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, compilación { $build }, canal { $channel } · { $rosetta ->
        [true] { $os } en { $arch }, con Rosetta
       *[false] { $os } en { $arch }
    } · { $troubleshoot ->
        [true] en el modo de resolución de problemas
       *[false] fuera del modo de resolución de problemas
    } · { $locale }
feedback-part-log = Registro de errores de { -brand-short-name }
feedback-part-log-description = Advertencias y errores recientes escritos por { -brand-short-name } y por el propio código del navegador. Sin direcciones, rutas de archivos ni nombres.
feedback-part-state = Estado de { -brand-short-name }
feedback-part-state-description = Si la sincronización y Crosslink Sync funcionan, sus ajustes de protección, su última actualización y cuánto tiempo lleva { -brand-short-name } en marcha. El número de sus dispositivos, ventanas, Workspaces, grupos, Splits, pestañas, pines, Favoritos y agentes vinculados. Sin nombres, títulos ni direcciones.
feedback-part-system = Memoria, disco y escritorio
feedback-part-system-description = La memoria y el espacio libre en disco de este dispositivo, redondeados, y el número de procesos de { -brand-short-name } y la memoria que usan. En Linux, su entorno de escritorio, Wayland o X11, y el paquete de { -brand-short-name }.
feedback-part-prefs = Ajustes del navegador que ha cambiado
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = El nombre y el valor de cada ajuste que ya no tiene su valor predeterminado, como browser.startup.page = 3. Un ajuste que contiene texto, como su página de inicio, aparece solo como "(changed)".
feedback-part-extensions = Extensiones instaladas · { $count }
feedback-part-extensions-description = Nombre, ID, versión, si cada una está activada y si funciona con { -brand-short-name }. No se incluyen los archivos de las extensiones ni sus ajustes.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Nombre, ID, versión, si cada una está activada y si funciona con { -brand-short-name }. No se incluyen los archivos de las extensiones ni sus ajustes.
feedback-part-extensions-description-more = { $names } y { $more } más. Nombre, ID, versión, si cada una está activada y si funciona con { -brand-short-name }. No se incluyen los archivos de las extensiones ni sus ajustes.
feedback-part-graphics = Tarjeta gráfica y controlador
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } con { $compositor }, y la versión de su controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-graphics-description-no-gpu = Su tarjeta gráfica con { $compositor }, y la versión de su controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-graphics-description-no-compositor = { $gpu } con su compositor, y la versión de su controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-graphics-description-unknown = Su tarjeta gráfica con su compositor, y la versión de su controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-crashes = Lista de fallos · { $count }
feedback-part-crashes-description = El ID y la hora de cada fallo reciente. No se incluyen las instantáneas.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Instantánea del fallo del navegador · { $time }
feedback-crash-title-content = Instantánea del fallo de una pestaña · { $time }
feedback-crash-title-other = Instantánea del fallo del proceso { $process } · { $time }
feedback-crash-description-main = Una copia de la memoria del proceso principal de { -brand-short-name }, y las bibliotecas que había cargado.
feedback-crash-description-content = Una copia de la memoria de la pestaña que ha fallado, y las bibliotecas que había cargado.
feedback-crash-description-other = Una copia de la memoria del proceso { $process } que ha fallado, y las bibliotecas que había cargado.
# A warning under a crash snapshot's description.
feedback-crash-warning = Puede incluir partes de las páginas que tenía abiertas.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Fallo · { $time }
feedback-crash-sent-description = Ya se envió desde el diálogo que apareció tras este fallo.
