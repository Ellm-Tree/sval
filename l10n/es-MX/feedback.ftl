# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Enviar comentarios
# The name of the field the message is typed in.
feedback-message-label = Mensaje
feedback-message-placeholder = Un problema, una idea, lo que sea. Si algo salió mal, ¿qué estabas haciendo?
feedback-email = Correo electrónico (opcional)
feedback-reply-title = Agrega tu correo si quieres ayuda
feedback-reply-body = Sin tu dirección de correo no podemos responderte ni ayudarte a resolver el problema. Le respondemos a toda persona que agrega una dirección de correo.
feedback-privacy-note = { -brand-short-name } envía solo lo que aparece en esta lista. Nada en el reporte te identifica a menos que agregues tu correo, y el servidor de { -brand-short-name } no guarda tu dirección IP.
feedback-cancel = Cancelar
feedback-send = Enviar
feedback-sending = Enviando…
# The Send button after a send has failed.
feedback-send-again = Enviar de nuevo
feedback-close = Cerrar
feedback-thanks = Gracias, tus comentarios se enviaron.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referencia: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Enviar reporte…
feedback-report-sent = Reporte enviado

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Se envía con tus comentarios
feedback-list-meta =
    { $count ->
        [one] { $count } elemento · { $size }
       *[other] { $count } elementos · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Siempre se envía
# A mark on a crash that was sent before.
feedback-tag-sent = Enviado
feedback-too-large = Demasiado grande para enviarse
# Opens an item to show exactly what would be sent.
feedback-view = Ver

## An item opened with View

feedback-back = Atrás
feedback-view-meta = { $size } · tal como se envía
feedback-view-meta-too-large = { $size } · demasiado grande para enviarse
feedback-crash-explanation = Una instantánea de fallo es binaria, así que aquí se muestra lo que contiene la instantánea. Si la instantánea se envía, se envía tal como está en el disco.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Tamaño
feedback-crash-time = Hora
# The kind of process that crashed.
feedback-crash-process = Proceso
feedback-crash-id = ID del fallo
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Bibliotecas que el proceso tenía cargadas
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Bibliotecas que el proceso tenía cargadas · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Las anotaciones del fallo, que se envían con la instantánea como extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = No se pudo conectar con el servidor de comentarios de { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } no pudo conectarse a feedback.sval.app. Revisa tu conexión a internet y los ajustes de proxy o firewall, y envía de nuevo.
feedback-offline-title = No tienes conexión
feedback-offline-body = Conéctate a internet y envía de nuevo. Tu mensaje y lo que elegiste se conservan.
feedback-server-title = El servidor de comentarios de { -brand-short-name } tuvo un problema
feedback-server-body = feedback.sval.app respondió con el error { $status }. El problema es del lado de { -brand-short-name }. Intenta de nuevo en unos minutos.
feedback-server-body-no-status = feedback.sval.app no respondió. El problema es del lado de { -brand-short-name }. Intenta de nuevo en unos minutos.
feedback-rejected-title = El servidor de comentarios de { -brand-short-name } no aceptó el reporte
# Under feedback-rejected-title.
feedback-rejected-body = El servidor de comentarios respondió con el error { $status }.
feedback-rejected-body-no-status = El servidor de comentarios no aceptó el reporte.
feedback-collect-title = No se pudo reunir el reporte
feedback-collect-body = { -brand-short-name } no pudo armar lo que se envía con tus comentarios.
feedback-try-again = Intentar de nuevo

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Versión de { -brand-short-name } y tu sistema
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
        [true] en modo de resolución de problemas
       *[false] fuera del modo de resolución de problemas
    } · { $locale }
feedback-part-log = Registro de errores de { -brand-short-name }
feedback-part-log-description = Advertencias y errores recientes que escribieron { -brand-short-name } y el código propio del navegador. Sin direcciones, rutas de archivos ni nombres.
feedback-part-state = Estado de { -brand-short-name }
feedback-part-state-description = Si la sincronización y Crosslink Sync están funcionando, tus ajustes de protección, tu última actualización y cuánto tiempo lleva { -brand-short-name } en ejecución. Cuántos dispositivos, ventanas, Workspaces, grupos, Splits, pestañas, pines, Favoritos y agentes vinculados tienes. Sin nombres, títulos ni direcciones.
feedback-part-system = Memoria, disco y escritorio
feedback-part-system-description = La memoria y el espacio libre en disco de este dispositivo, redondeados, y el número de procesos de { -brand-short-name } con la memoria que usan. En Linux, tu entorno de escritorio, Wayland o X11, y el paquete de { -brand-short-name }.
feedback-part-prefs = Ajustes del navegador que cambiaste
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = El nombre y el valor de cada ajuste que ya no tiene su valor predeterminado, como browser.startup.page = 3. Un ajuste que contiene texto, como tu página de inicio, aparece solo como "(changed)".
feedback-part-extensions = Extensiones instaladas · { $count }
feedback-part-extensions-description = Nombre, ID, versión, si cada una está activada y si funciona con { -brand-short-name }. Sin los archivos de las extensiones ni sus ajustes.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Nombre, ID, versión, si cada una está activada y si funciona con { -brand-short-name }. Sin los archivos de las extensiones ni sus ajustes.
feedback-part-extensions-description-more = { $names } y { $more } más. Nombre, ID, versión, si cada una está activada y si funciona con { -brand-short-name }. Sin los archivos de las extensiones ni sus ajustes.
feedback-part-graphics = Tarjeta gráfica y controlador
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } con { $compositor }, y la versión del controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-graphics-description-no-gpu = Tu tarjeta gráfica con { $compositor }, y la versión del controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-graphics-description-no-compositor = { $gpu } con su compositor, y la versión del controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-graphics-description-unknown = Tu tarjeta gráfica con su compositor, y la versión del controlador. Qué funciones de aceleración de hardware están desactivadas o fallan, y el tamaño, la frecuencia de actualización, la escala y el estado de HDR de cada pantalla.
feedback-part-crashes = Lista de fallos · { $count }
feedback-part-crashes-description = El ID y la hora de cada fallo reciente. Sin las instantáneas.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Instantánea de fallo del navegador · { $time }
feedback-crash-title-content = Instantánea de fallo de una pestaña · { $time }
feedback-crash-title-other = Instantánea de fallo del proceso { $process } · { $time }
feedback-crash-description-main = Una copia de la memoria del proceso principal de { -brand-short-name } y las bibliotecas que tenía cargadas.
feedback-crash-description-content = Una copia de la memoria de la pestaña que falló y las bibliotecas que tenía cargadas.
feedback-crash-description-other = Una copia de la memoria del proceso { $process } que falló y las bibliotecas que tenía cargadas.
# A warning under a crash snapshot's description.
feedback-crash-warning = Puede incluir partes de páginas que tenías abiertas.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Fallo · { $time }
feedback-crash-sent-description = Ya se envió desde el cuadro de diálogo que apareció después de este fallo.
