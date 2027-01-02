# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = No seguro
site-protection-label-dangerous = Sitio peligroso

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Protecciones activadas
site-protection-name-off = Protecciones desactivadas para este sitio
site-protection-name-trackers =
    Protecciones: { $trackers ->
        [one] { $trackers } rastreador bloqueado
       *[other] { $trackers } rastreadores bloqueados
    }
site-protection-name-ads =
    Protecciones: { $ads ->
        [one] { $ads } anuncio bloqueado
       *[other] { $ads } anuncios bloqueados
    }
site-protection-name-trackers-ads =
    Protecciones: se bloquearon { $trackers ->
        [one] { $trackers } rastreador
       *[other] { $trackers } rastreadores
    } y { $ads ->
        [one] { $ads } anuncio
       *[other] { $ads } anuncios
    }
site-protection-name-fingerprinters =
    Protecciones: { $fingerprinters ->
        [one] { $fingerprinters } detector de huellas digitales burlado
       *[other] { $fingerprinters } detectores de huellas digitales burlados
    }
site-protection-name-trackers-fingerprinters =
    Protecciones: { $trackers ->
        [one] { $trackers } rastreador bloqueado
       *[other] { $trackers } rastreadores bloqueados
    }, { $fingerprinters ->
        [one] { $fingerprinters } detector de huellas digitales burlado
       *[other] { $fingerprinters } detectores de huellas digitales burlados
    }
site-protection-name-ads-fingerprinters =
    Protecciones: { $ads ->
        [one] { $ads } anuncio bloqueado
       *[other] { $ads } anuncios bloqueados
    }, { $fingerprinters ->
        [one] { $fingerprinters } detector de huellas digitales burlado
       *[other] { $fingerprinters } detectores de huellas digitales burlados
    }
site-protection-name-trackers-ads-fingerprinters =
    Protecciones: se bloquearon { $trackers ->
        [one] { $trackers } rastreador
       *[other] { $trackers } rastreadores
    } y { $ads ->
        [one] { $ads } anuncio
       *[other] { $ads } anuncios
    }, { $fingerprinters ->
        [one] { $fingerprinters } detector de huellas digitales burlado
       *[other] { $fingerprinters } detectores de huellas digitales burlados
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Conexión no segura. { $protections }
site-protection-name-mixed = Partes de esta página no son seguras. { $protections }
site-protection-name-exception = Confías en el certificado de este sitio. { -brand-short-name } no pudo verificar el certificado. { $protections }
site-protection-name-dangerous = Sitio peligroso. { -brand-short-name } bloqueó este sitio.
site-protection-name-cert-error = Error de certificado. { -brand-short-name } no cargó la página.
site-protection-name-https-only-error = Conexión no segura. { -brand-short-name } no cargó la página.
site-protection-name-net-error = La página no se cargó.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Filtración de datos en { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Las protecciones solo se aplican a sitios web.
site-protection-internal-extension-name = { $extension }, página de una extensión. Las protecciones solo se aplican a sitios web.
site-protection-internal-file-name = Archivo local. Las protecciones solo se aplican a sitios web.
site-protection-internal-sval-name = Página de { -brand-short-name }. Las protecciones solo se aplican a sitios web.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = No es un sitio web
site-protection-internal-extension-status = Página de una extensión
site-protection-internal-extension-line = De una extensión
site-protection-internal-file-title = Archivo local
site-protection-internal-file-status = En este dispositivo
site-protection-internal-file-line = Un archivo en este dispositivo
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Página propia de { -brand-short-name }
site-protection-internal-sval-line = Integrada en { -brand-short-name }
site-protection-internal-well = El bloqueo y los controles del sitio no se aplican a las páginas propias de { -brand-short-name }, a los archivos locales ni a las extensiones. Nada en esta página llega a la red a menos que tú se lo pidas.
site-protection-internal-well-other = Esta página no tiene dirección web, así que el bloqueo y los controles del sitio no se aplican a esta página.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Protecciones
# The line under the site's name.
site-protection-status-on = Protecciones activadas
site-protection-status-off = Protecciones desactivadas para este sitio
site-protection-status-not-loaded = La página no se cargó
# The button that goes back from a list or from the connection's details.
site-protection-back = Atrás
site-protection-footer-sync = Lo que elijas se sincroniza con todos tus dispositivos.
site-protection-footer-private = Lo que elijas en ventanas privadas dura hasta que las cierres, y nunca se sincroniza.
# A link to Settings' list of sites.
site-protection-manage-sites = Administrar sitios

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = En esta página
# The heading while protections are off for the site.
site-protection-rows-allowed = Permitido en esta página
site-protection-list-trackers = Rastreadores bloqueados
site-protection-list-trackers-on = Rastreadores bloqueados en { $site }
site-protection-list-ads = Anuncios bloqueados
site-protection-list-ads-on = Anuncios bloqueados en { $site }
site-protection-list-fingerprinting = Huellas digitales burladas
site-protection-list-fingerprinting-on = Huellas digitales burladas en { $site }
site-protection-list-allowed = Rastreadores cargados
site-protection-list-allowed-on = Rastreadores cargados en { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas dio respuestas falsas
site-protection-false-fonts = Los tipos de letra dieron respuestas falsas
site-protection-false-canvas-fonts = Canvas y los tipos de letra dieron respuestas falsas
site-protection-list-empty = Por ahora no hay nada en esta página.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Otros
# The button that copies a listed site's addresses.
site-protection-list-copy = Copiar

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Ajustes
site-protection-switches-site = Este sitio
site-protection-switches-note = Los cambios recargan la pestaña
site-protection-main = Protecciones
site-protection-main-site = Protecciones para este sitio
site-protection-main-sub = Bloquea rastreadores y anuncios, y resiste las huellas digitales.
site-protection-fp = Protección contra huellas digitales
site-protection-fp-sub = Desactívala para que el sitio lea los valores reales de tu dispositivo.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Actívala para mantener la protección completa en este sitio.
site-protection-fp-private-fix = Las ventanas privadas siempre usan la corrección de Mozilla en este sitio, así que aquí no puedes activar la protección completa.
site-protection-fp-private = Una ventana privada no puede desactivar solo la protección contra huellas digitales. En su lugar, desactiva todas las protecciones para este sitio.
site-protection-compat = La corrección de Mozilla debilita la protección en este sitio, así que el sitio puede reconocer tu dispositivo con más facilidad.

## The connection's line in the protection panel

site-connection-line-secure = Conexión segura
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Tu software de seguridad o tu equipo de TI puede ver este sitio
site-connection-line-blocked-parts = { -brand-short-name } bloqueó partes inseguras de esta página
site-connection-line-associated = Se abrió desde otra página
site-connection-line-http = Conexión no segura
site-connection-line-mixed = Partes de esta página no son seguras
site-connection-line-exception = Excepción de certificado
site-connection-line-cert-error = Error de certificado
site-connection-line-https-only-error = Conexión no segura
site-connection-line-dangerous = Sitio peligroso
site-connection-line-net-error = Sin conexión
site-connection-line-local = No hay conexión que mostrar
site-connection-note-custom-root = Los antivirus y los lugares de trabajo suelen revisar así los sitios web.
site-connection-note-blocked-parts = Esta página intentó cargar algunas partes de una forma que otros podrían alterar, así que { -brand-short-name } bloqueó esas partes. Si algo en la página no funciona, probablemente sea por eso.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Esta conexión no es privada
site-connection-card-http-body = Todo lo que escribas aquí, como contraseñas o números de tarjeta, lo pueden leer o cambiar otras personas en la red.
site-connection-card-mixed-title = Partes de esta página no son privadas
site-connection-card-mixed-body = Algunas imágenes o contenido multimedia de esta página se cargan sin cifrado, así que otras personas en la red pueden verlos o cambiarlos.
site-connection-card-exception-title = Elegiste confiar en este certificado
site-connection-card-exception-body = { -brand-short-name } no pudo verificar quién opera este sitio.
site-connection-card-cert-error-title = { -brand-short-name } no cargó esta página
site-connection-card-cert-error-body = { -brand-short-name } no pudo verificar el certificado de este sitio. Alguien podría estar haciéndose pasar por el sitio.
site-connection-card-https-only-error-title = { -brand-short-name } no cargó esta página
site-connection-card-https-only-error-body = Este sitio no ofrece una conexión segura, y el modo solo HTTPS está activado.
site-connection-card-dangerous-title = { -brand-short-name } bloqueó este sitio
site-connection-card-dangerous-body = Hay reportes de que este sitio roba información o instala software dañino.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Conexión segura
site-connection-view-secure-sub = Este sitio es { $site }, y lo que envías va cifrado.
site-connection-view-mixed-title = Partes de esta página no son seguras
site-connection-view-mixed-sub = La página está cifrada, pero algunas de sus imágenes o su contenido multimedia no.
site-connection-view-exception-title = Confías en este certificado
site-connection-view-exception-sub = { -brand-short-name } no pudo verificar el certificado. Agregaste una excepción para este sitio.
site-connection-view-http-title = Conexión no segura
site-connection-view-http-sub = { $site } no usa HTTPS. Todo lo que envíes se puede leer en la red.
site-connection-view-cert-error-title = Error de certificado
site-connection-view-cert-error-sub = { -brand-short-name } no pudo verificar el certificado de este sitio, así que no cargó la página.
site-connection-view-https-only-error-title = Conexión no segura
site-connection-view-https-only-error-sub = { $site } no tiene versión segura, así que { -brand-short-name } no abrió el sitio.
site-connection-view-dangerous-title = Sitio peligroso
site-connection-view-dangerous-sub = Este sitio está reportado como dañino, así que { -brand-short-name } no lo cargó.
# Opens the page's details in a window of their own.
site-connection-more = Más información
# Under "More information": the name of the window that opens.
site-connection-more-sub = Información de la página

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Verificado como
site-cert-not-verified = No verificado
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (verificado en la UE)
site-cert-issued-by = Emitido por
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (autofirmado)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (instalado en este dispositivo)
# The dates the certificate is good for.
site-cert-valid = Vigencia
site-cert-encryption = Cifrado
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Ninguno
site-cert-remove-exception = Quitar la excepción de certificado
site-cert-remove-exception-hint = { -brand-short-name } te volverá a advertir y dejará de cargar este sitio.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Solo HTTPS en este sitio
site-https-only-note = Desactivado porque hiciste una excepción. Actívalo para intentar primero con HTTPS. Recarga la pestaña.
site-https-only-note-private = Desactivado porque hiciste una excepción para este sitio. Una ventana privada no puede quitar la excepción.
site-https-only-note-saved = Desactivado para este sitio en todos los dispositivos. Actívalo para volver a ver la advertencia. Recarga la pestaña.
site-https-only-open = Abrir el sitio
site-https-only-always-devices = Abrir siempre en todos tus dispositivos
site-https-only-always = Abrir siempre este sitio sin advertencia

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Este sitio tuvo una filtración de datos
site-breach-meta-accounts = { $month } · { $accounts } cuentas
site-breach-body = Si tienes una cuenta en este sitio, cambia su contraseña.
site-breach-body-exposed = Quedó expuesto lo siguiente: { $classes }. Si tienes una cuenta en este sitio, cambia su contraseña.
site-breach-source = Datos de { $source }
site-breach-dismiss = Descartar

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Configuración del sitio
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Configuración del sitio. Este sitio tiene un Colorshift.
site-controls-remove-name = Eliminar de este sitio
site-controls-remove-count =
    { $count ->
        [one] Eliminar de este sitio ({ $count } regla elimina elementos aquí)
       *[other] Eliminar de este sitio ({ $count } reglas eliminan elementos aquí)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Eliminar de este sitio: activado. Haz clic para salir.
site-controls-remove-off-private = Eliminar de este sitio (desactivado en ventanas privadas)
site-controls-remove-off-no-site = Eliminar de este sitio (solo en sitios web)
site-controls-snip-name = Snip
site-controls-snip-count =
    { $count ->
        [one] Snip ({ $count } elemento recortado hasta que recargues)
       *[other] Snip ({ $count } elementos recortados hasta que recargues)
    }
site-controls-snip-on = Snip: activado. Haz clic para salir.
site-controls-snip-off-no-site = Snip (solo en sitios web)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (no disponible en esta página)
site-controls-markup-on = Markup: activado. Haz clic para salir.
site-controls-colorshift-name = Aplicar Colorshift a este sitio
site-controls-colorshift-off-private = Aplicar Colorshift a este sitio (desactivado en ventanas privadas)
site-controls-colorshift-off-no-site = Aplicar Colorshift a este sitio (solo en sitios web)
site-controls-clean-address-name = Copiar dirección limpia

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video y audio
site-controls-media-sharing-screen = Video y audio: reproduciendo. No puedes detener el video y el audio mientras esta página comparte tu pantalla.
site-controls-media-using-device = Video y audio: reproduciendo. No puedes detener el video y el audio mientras esta página usa tu cámara o tu micrófono.
site-controls-media-allowed-visit = Video y audio: permitidos para esta visita. Haz clic para detenerlos.
site-controls-media-allowed-always = Video y audio: siempre permitidos en este sitio. Haz clic para detenerlos.
site-controls-media-allowed = Video y audio: permitidos. Haz clic para detenerlos.
site-controls-media-asked =
    { $what ->
        [video] Video y audio: esta página intentó reproducir un video. Haz clic para permitir durante esta visita.
        [audio] Video y audio: esta página intentó reproducir audio. Haz clic para permitir durante esta visita.
       *[media] Video y audio: esta página intentó reproducir contenido multimedia. Haz clic para permitir durante esta visita.
    }
site-controls-media-stopped-visit = Video y audio: detenidos para esta visita. Haz clic para permitir durante esta visita.
site-controls-media-blocked-always = Video y audio: nunca permitidos en este sitio. Haz clic para permitir durante esta visita.
site-controls-media-blocked = Video y audio: bloqueados. Haz clic para permitir durante esta visita.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } quiere reproducir un video.
        [audio] { $host } quiere reproducir audio.
       *[media] { $host } quiere reproducir contenido multimedia.
    }
site-media-ask-allow-visit = Permitir para esta visita
site-media-ask-allow-visit-accesskey = P
site-media-ask-block-visit = No permitir para esta visita
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Permitir siempre
site-media-ask-allow-always-accesskey = s

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Cámara
site-kind-microphone = Micrófono
site-kind-screen = Pantalla
site-kind-geo = Ubicación
site-kind-xr = Visor de RV
site-kind-serial = Dispositivo serie
site-kind-desktop-notification = Notificaciones
site-kind-persistent-storage = Almacenamiento
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Permiso

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Cámara: en uso. Haz clic para silenciarla.
site-controls-live-camera-muted = Cámara: silenciada. Haz clic para reactivarla.
site-controls-live-microphone = Micrófono: en uso. Haz clic para silenciarlo.
site-controls-live-microphone-muted = Micrófono: silenciado. Haz clic para reactivarlo.
site-controls-live-screen = Compartiendo tu pantalla. Haz clic para detener o cambiar.
site-controls-live-xr = Visor de RV: en uso. Haz clic para ver la configuración del sitio.
site-controls-live-serial = Dispositivo serie: en uso. Haz clic para ver la configuración del sitio.
site-controls-location-asking = Ubicación: este sitio la está pidiendo. La pregunta está abierta.
site-controls-location-waiting = Ubicación: este sitio la está pidiendo. Haz clic para responder.
site-controls-location-live = Ubicación: en uso. Haz clic para bloquear la ubicación en este sitio y recargar la página.
site-controls-location-blocked = Ubicación: bloqueada. Esta página intentó usar tu ubicación. Haz clic para permitir la ubicación en este sitio y recargar la página.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: este sitio pide este permiso. La pregunta está abierta.
site-controls-ask-waiting = { $name }: este sitio pide este permiso. Haz clic para responder.
site-controls-ask-blocked = { $name }: permiso bloqueado en este sitio. Esta página intentó usar el permiso. Haz clic para ver la configuración del sitio.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Configuración del sitio
# Under the site's name at the top of the menu.
site-menu-status = Configuración del sitio
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Recarga la pestaña
# A button on a row that puts the row's button beside the address.
site-menu-pin = Anclar a la barra de direcciones
site-menu-unpin = Desanclar de la barra de direcciones
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Una ventana privada no puede cambiar este ajuste.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = En uso ahora
site-menu-sharing-screen = Compartiendo una pantalla
site-menu-sharing-window = Compartiendo una ventana
site-menu-sharing-tab = Compartiendo una pestaña
site-menu-stop = Detener
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Dejar de compartir
site-menu-mute = Silenciar
site-menu-unmute = Reactivar
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Silenciar cámara
site-menu-unmute-camera = Reactivar cámara
site-menu-mute-microphone = Silenciar micrófono
site-menu-unmute-microphone = Reactivar micrófono

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Cambia los colores, el tema y el tipo de letra de este sitio
site-menu-colorshift-off-private = Desactivado en ventanas privadas, porque Colorshift guarda tus cambios.
site-menu-address-heading = Dirección
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Sin los parámetros de rastreo
site-menu-clean-address-untracked = Sin parámetros de rastreo que { -brand-short-name } conozca
site-menu-markup-heading = Markup
site-menu-markup-create = Crear Markup
site-menu-markup-exit = Salir de Markup
site-menu-markup-sub = Resaltados, pendientes y comentarios en esta página
site-menu-markup-off = No puedes usar Markup en esta página

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elementos
site-menu-remove-label = Eliminar de este sitio…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Eliminar un elemento…
site-menu-remove-sub = Cada vez que visites el sitio
site-menu-remove-off-private = Desactivado en ventanas privadas, porque eliminar un elemento guarda una regla.
site-menu-snip-label = Snip…
site-menu-snip-sub = Hasta que recargues

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Reglas de eliminación de este sitio
site-rules-label-scope = Reglas de eliminación de { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Ver las { $count } en Ajustes
site-rules-manage = Administrar en Ajustes
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Por ahora no elimina nada en esta página
        [one] Elimina { $count } elemento en esta página
       *[other] Elimina { $count } elementos en esta página
    }
site-rule-stops-download = Detiene una descarga en este sitio
site-rule-turned-off-on = Desactivada en { $host }
site-rule-set-for-site = Definida para todo el sitio
site-rule-set-for-scope = Definida para { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Eliminar esta regla
site-rule-delete-named = Eliminar esta regla: { $rule }
site-rule-delete-or-turn-on = Eliminar esta regla o volver a activarla
site-rule-delete-or-turn-on-named = Eliminar esta regla o volver a activarla: { $rule }
site-rule-delete-or-turn-off = Eliminar o desactivar esta regla
site-rule-delete-or-turn-off-named = Eliminar o desactivar esta regla: { $rule }
site-rule-delete-for-site = Eliminar la regla para todo el sitio
site-rule-delete-for-scope = Eliminar la regla para { $scope }
site-rule-turn-on-for = Volver a activar la regla para { $host }
site-rule-turn-off-on = Desactivar la regla en { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video y audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video y audio en este sitio
site-menu-media-label-scope = Video y audio en { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript en este sitio
site-menu-javascript-label-scope = JavaScript en { $scope }
site-menu-javascript-on = JavaScript está activado
site-menu-javascript-off = JavaScript está desactivado
site-menu-javascript-note = Desactivar JavaScript hace que algunos sitios fallen.
site-menu-javascript-private = Una ventana privada no puede cambiar este ajuste.
site-menu-links-heading = Enlaces
site-menu-keep-links = Mantener los enlaces en esta pestaña
site-menu-keep-links-note = Los enlaces entre páginas de { $scope } no pueden abrir una pestaña o ventana nueva.
site-menu-compatibility-heading = Compatibilidad
site-menu-identify-as-chrome = Identificarse como Chrome
site-menu-identify-as-chrome-note = Le dice a este sitio que usas Chrome. Algunos sitios bloquean otros navegadores o no funcionan bien en ellos.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Restablecer
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Permisos
site-menu-permissions-scope = Estos permisos son solo para { $host }.
site-menu-storage-grants-heading = Sitios integrados que pueden mantener tu sesión iniciada en este sitio
# The permission to open one kind of link in another app.
site-permission-open-links = Abrir enlaces { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Borrar { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = En uso
site-permission-allowed-visit = Permitido para esta visita
# Under the pop-ups permission.
site-permission-popups-blocked =
    { $count ->
        [one] { $count } bloqueada en esta página
       *[other] { $count } bloqueadas en esta página
    }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Borrar cookies y datos del sitio
site-menu-clear-data-title = ¿Borrar las cookies y los datos del sitio de { $site }?
site-menu-clear-data-body = Se cerrará tu sesión en este sitio y la pestaña se recargará.
site-menu-clear-data-cancel = Cancelar
site-menu-clear-data-go = Borrar y recargar

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Solo esta dirección
site-scope-wide-sub = Todo el sitio

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Lo que no esté definido para { $name } sigue a todo el sitio.
site-scope-follows-host = Lo que no esté definido para el puerto { $port } sigue a { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Los ajustes de { $name } cubren todas las direcciones bajo { $name }. Lo que no esté definido para { $name } sigue a todo el sitio.
site-scope-covers-port = Los ajustes de { $name } cubren solo el puerto { $port }. Lo que no esté definido para el puerto { $port } sigue a { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] { $host } conserva su propio ajuste de { $list }.
       *[other] { $host } conserva sus propios ajustes de { $list }.
    }
site-scope-kind-style = estilo
site-scope-kind-fingerprinting = huellas digitales
site-scope-kind-protections = protecciones
site-scope-kind-javascript = JavaScript
site-scope-kind-links = enlaces
site-scope-kind-identify-as-chrome = Identificarse como Chrome
site-scope-kind-media = video y audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Permitir
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Permitir durante la sesión
site-permission-block = Bloquear
site-permission-ask = Preguntar
# The permission that lets a site offer to install an extension.
site-permission-install = Instalar extensiones

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Puede instalar extensiones
site-permission-install-blocked = No puede instalar extensiones
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: permitido
        [session] { $label }: permitido durante la sesión
        [ask] { $label }: preguntar siempre
       *[blocked] { $label }: bloqueado
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } en { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (predeterminado)

## Whether a site may play video and audio by itself

site-media-allow = Permitir siempre
site-media-ask = Preguntar primero
site-media-block = Denegar siempre

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Aplicar Colorshift a este sitio…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Te permite cambiar el aspecto del sitio. Los cambios se sincronizan con todos tus dispositivos.
site-style-close = Cerrar
site-style-reset = Restablecer
site-style-cancel = Cancelar
site-style-save = Guardar
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Este sitio tiene un Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Color
site-style-wheel-line = Arrastra el punto grande para teñir la página. Entre más lejos del centro esté el punto, más fuerte es el tinte.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Colores claros
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Colores oscuros
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Rojo, intensidad { $strength } por ciento
        [orange] Naranja, intensidad { $strength } por ciento
        [yellow] Amarillo, intensidad { $strength } por ciento
        [green] Verde, intensidad { $strength } por ciento
        [teal] Verde azulado, intensidad { $strength } por ciento
        [blue] Azul, intensidad { $strength } por ciento
        [purple] Morado, intensidad { $strength } por ciento
       *[pink] Rosa, intensidad { $strength } por ciento
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Rojo
        [orange] Naranja
        [yellow] Amarillo
        [green] Verde
        [teal] Verde azulado
        [blue] Azul
        [purple] Morado
       *[pink] Rosa
    }
site-style-tint-none = Sin tinte
site-style-contrast = Contraste
site-style-brightness = Brillo
site-style-saturation = Saturación
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Sin cambios
site-style-adjustment-more = { $percent } por ciento más
site-style-adjustment-less = { $percent } por ciento menos

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Tema
site-style-theme-auto = Automático
site-style-theme-light = Claro
site-style-theme-dark = Oscuro
site-style-font = Tipo de letra
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Tipo de letra: { $font }
# The page's own font.
site-style-font-original = Original
site-style-font-system = Del sistema
site-style-font-serif = Serif
site-style-font-mono = Monoespaciada
# A font that is easy to read.
site-style-font-readable = Legible

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Tinte rojo
        [orange] Tinte naranja
        [yellow] Tinte amarillo
        [green] Tinte verde
        [teal] Tinte verde azulado
        [blue] Tinte azul
        [purple] Tinte morado
       *[pink] Tinte rosa
    }
site-style-summary-contrast-first = Contraste { $value }
site-style-summary-contrast = contraste { $value }
site-style-summary-brightness-first = Brillo { $value }
site-style-summary-brightness = brillo { $value }
site-style-summary-saturation-first = Saturación { $value }
site-style-summary-saturation = saturación { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Tema claro
       *[dark] Tema oscuro
    }
site-style-summary-theme =
    { $theme ->
        [light] tema claro
       *[dark] tema oscuro
    }
site-style-summary-font-first =
    { $font ->
        [system] Letra del sistema
        [serif] Letra serif
        [mono] Letra monoespaciada
       *[readable] Letra legible
    }
site-style-summary-font =
    { $font ->
        [system] letra del sistema
        [serif] letra serif
        [mono] letra monoespaciada
       *[readable] letra legible
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Haz clic en lo que quieras eliminar
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Elegir
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Eliminar: { $element }
site-picker-snip-title = Haz clic en lo que quieras recortar
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Recortar
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Recortar: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Imagen
site-picker-element-link = Enlace
site-picker-element-frame = Marco
site-picker-element-video = Video
site-picker-element-audio = Audio
site-picker-element-sidebar = Barra lateral
site-picker-element-navigation = Navegación
site-picker-element-header = Encabezado
site-picker-element-footer = Pie de página
site-picker-element-section = Sección
site-picker-element-button = Botón
site-picker-element-dialog = Cuadro de diálogo
# Any other element.
site-picker-element-box = Caja

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Eliminar de este sitio
# The card's title, and the button that saves the rule.
site-picker-remove-from = Eliminar de { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Eliminar de
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Cuánto eliminar
site-picker-count =
    { $count ->
        [one] Elimina { $count } elemento en esta página
       *[other] Elimina { $count } elementos en esta página
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Detener también la descarga
site-picker-download-sub-image = La imagen no se cargará en absoluto en este sitio.
site-picker-download-sub-frame = El marco no se cargará en absoluto en este sitio.
site-picker-download-sub-video = El video no se cargará en absoluto en este sitio.
site-picker-download-sub-audio = El audio no se cargará en absoluto en este sitio.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Se guarda en Mis filtros. Se sincroniza con tus dispositivos.
site-picker-cancel = Cancelar
site-picker-remove = Eliminar

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Eliminado de { $site }
site-picker-snipped = Recortado. Al recargar, el elemento regresa.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Eliminar de este sitio está desactivado aquí.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = ¿Olvidar { $site }?
# The list of parts follows.
site-forget-body = En todos los Workspaces, se borra lo siguiente:
# The button that forgets the site.
site-forget-ok = Olvidar { $site }
site-forget-cancel = Cancelar
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = En todos los dispositivos
# The heading over the parts kept on this device alone.
site-forget-on-this-device = En este dispositivo
site-forget-foot = { -brand-short-name } también elimina las partes sincronizadas de tus otros dispositivos. No puedes deshacer el olvido de { $site }.
site-forget-foot-unsynced = { -brand-short-name } también elimina las partes sincronizadas de tus otros dispositivos. No puedes deshacer el olvido de { $site }. Parte del historial de { $site } puede quedarse en tus otros dispositivos.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Ajustes de este sitio
site-forget-part-exceptions = Excepciones de huellas digitales
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Reglas de elementos eliminados
site-forget-part-favorites = Favoritos y pines
site-forget-part-archive = Pestañas archivadas
site-forget-part-history = Historial
site-forget-part-downloads = Descargas
site-forget-part-data = Cookies y datos del sitio
site-forget-part-caches = Cachés
site-forget-part-permissions = Permisos
site-forget-part-cert-exceptions = Excepciones de certificado
# The settings saved for single addresses of the site.
site-forget-part-hosts = Ajustes de direcciones de { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } visita
       *[other] { $count } visitas
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } dirección
       *[other] { $count } direcciones
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Solo cookies
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Contando…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Una parte de { $site } no se olvidó
        [2] Dos partes de { $site } no se olvidaron
        [3] Tres partes de { $site } no se olvidaron
        [4] Cuatro partes de { $site } no se olvidaron
        [5] Cinco partes de { $site } no se olvidaron
        [6] Seis partes de { $site } no se olvidaron
        [7] Siete partes de { $site } no se olvidaron
        [8] Ocho partes de { $site } no se olvidaron
        [9] Nueve partes de { $site } no se olvidaron
        [10] Diez partes de { $site } no se olvidaron
       *[other] { $count } partes de { $site } no se olvidaron
    }
site-forget-failed-reason = { -brand-short-name } no pudo escribir en el disco.
site-forget-try-again = Intentar de nuevo

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Gráficos
site-fp-canvas-noise-label = Ruido en canvas
site-fp-canvas-noise-note = Agrega un ruido leve a las imágenes que los sitios leen de un canvas. Los editores de imágenes pueden mostrar pequeños cambios de color.
site-fp-webgl-bucket-label = Agrupación de fabricantes en WebGL
site-fp-webgl-bucket-note = Reporta tu tarjeta gráfica como una familia común. Algunos juegos pueden elegir menor calidad.
site-fp-webgpu-flag-label = Indicador de respaldo de WebGPU oculto
site-fp-webgpu-flag-note = Oculta si WebGPU se ejecuta por software. Los sitios pueden intentar gráficos que tu dispositivo no puede ejecutar rápido.
site-fp-webgpu-timestamps-label = Consultas de tiempo de WebGPU ocultas
site-fp-webgpu-timestamps-note = Oculta los tiempos precisos de la GPU. Las herramientas de análisis de GPU pierden los tiempos exactos.
site-fp-canvas-3p-label = Lecturas de canvas de terceros bloqueadas
site-fp-canvas-3p-note = Los marcos integrados no pueden leer imágenes de canvas. Los mapas, captchas o editores integrados pueden fallar.
site-fp-webgl-fixed-label = Cadenas de WebGL fijas
site-fp-webgl-fixed-note = Todos los { -brand-short-name } reportan las mismas cadenas de gráficos. Los sitios 3D pueden elegir shaders equivocados o negarse a funcionar.
site-fp-gl-limits-label = Límites de WebGL y WebGPU acotados
site-fp-gl-limits-note = Reporta límites de gráficos comunes. Los sitios 3D exigentes pueden bajar el detalle o fallar.
site-fp-gl-noise-label = Ruido en lecturas de WebGL
site-fp-gl-noise-note = Agrega ruido a los píxeles que se leen de WebGL. Las capturas de herramientas 3D pueden verse granuladas.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Tipos de letra y texto
site-fp-lang-fonts-label = Solo tipos de letra de los paquetes de idioma
site-fp-lang-fonts-note = Los sitios solo ven los tipos de letra que vienen con los idiomas de tu sistema. Los tipos de letra que instalaste no aparecen.
site-fp-math-label = Resultados de Math estándar
site-fp-math-note = Las funciones de Math dan los mismos resultados en todos los dispositivos. Las herramientas científicas pueden diferir en el último dígito.
site-fp-emoji-label = Tipo de letra de emoji incluido
site-fp-emoji-note = Los emoji usan el tipo de letra propio de { -brand-short-name }, igual en todos los dispositivos. Los emoji se ven distintos a los de tu sistema, y los más nuevos pueden aparecer con el estilo de tu sistema.
site-fp-generics-label = Tipos de letra genéricos restringidos
site-fp-generics-note = Serif, sans-serif y monospace corresponden a tipos de letra fijos. Las páginas pueden verse más sencillas de lo previsto.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Apariencia
site-fp-accent-label = Color de acento del sistema oculto
site-fp-accent-note = Los sitios reciben un color de acento estándar. Los controles de formularios no coincidirán con el color de tu sistema.
site-fp-a11y-hidden-label = Transparencia reducida y colores invertidos ocultos
site-fp-a11y-hidden-note = Los sitios no pueden saber que estos ajustes del sistema están activados, así que los sitios no se adaptarán a los ajustes.
site-fp-srgb-label = sRGB y rango estándar
site-fp-srgb-note = Reporta una pantalla estándar. Las imágenes HDR y de color amplio se muestran en color estándar.
site-fp-sys-colours-label = Colores del sistema sustitutos
site-fp-sys-colours-note = Los sitios reciben colores del sistema estándar. Algunos controles pueden verse fuera del tema.
site-fp-motion-label = Movimiento reducido y contraste ocultos
site-fp-motion-note = Los sitios no pueden ver que pediste movimiento reducido o más contraste. Si dependes del movimiento reducido o de más contraste, deja este ajuste desactivado, porque los sitios no respetarán ninguno de los dos.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Pantalla y ventana
site-fp-size-label = Tamaño de pantalla agrupado
site-fp-size-note = Reporta tu pantalla como un tamaño común igual o mayor que el real. Las ventanas emergentes pueden abrirse un poco fuera de lugar.
site-fp-avail-label = Pantalla disponible
site-fp-avail-note = Reporta la pantalla disponible como la pantalla completa. Las ventanas emergentes pueden abrirse un poco fuera de lugar.
site-fp-outer-label = Tamaño exterior de la ventana
site-fp-outer-note = Reporta la ventana como la página más una barra de herramientas estándar. Las ventanas emergentes que toman el tamaño de la ventana pueden quedar un poco desajustadas.
site-fp-pos-label = Posición de la ventana en 0,0
site-fp-pos-note = Los sitios ven la ventana arriba a la izquierda. Las ventanas emergentes colocadas junto a la ventana pueden quedar en otro lugar.
site-fp-depth-label = Profundidad de color
site-fp-depth-note = Reporta la profundidad de color que reportan la mayoría de las pantallas en tu sistema. No se conocen fallas.
site-fp-size-tight-label = Grupos de tamaño de pantalla más estrechos
site-fp-size-tight-note = Reporta tu pantalla como uno de unos pocos tamaños muy comunes, igual o mayor que el real. Las ventanas emergentes pueden abrirse más fuera de lugar.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Agrega márgenes para que la página tenga un tamaño común. Verás barras alrededor de las páginas.
site-fp-dpr-label = Proporción de píxeles del dispositivo fija
site-fp-dpr-note = Reporta una escala de pantalla de 2 con el zoom normal. El texto y las imágenes pueden verse un poco borrosos.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, video y multimedia
site-fp-audio-noise-label = Ruido en el audio
site-fp-audio-noise-note = Agrega un cambio inaudible al audio que los sitios analizan o procesan sin reproducirlo. Las herramientas de audio pueden medir niveles apenas más bajos.
site-fp-voices-label = Solo las voces predeterminadas del sistema
site-fp-voices-note = La lectura en voz alta usa las voces propias de tu sistema para tu idioma. Las voces que agregaste, o las de otros idiomas, no se ofrecen.
site-fp-vstats-label = Estadísticas de cuadros de video
site-fp-vstats-note = Oculta el conteo de cuadros perdidos. Los sitios de streaming pueden elegir peor la calidad.
site-fp-merr-label = Texto de errores multimedia
site-fp-merr-note = Los errores multimedia dan mensajes genéricos. Los reproductores pueden mostrar errores menos útiles.
site-fp-captions-label = Carga de subtítulos
site-fp-captions-note = Los archivos de subtítulos se cargan como el resto del contenido de la página. Puede que los subtítulos de algunos reproductores no aparezcan.
site-fp-devices-label = Lista de dispositivos constante antes del permiso
site-fp-devices-note = Los sitios ven una cámara y un micrófono hasta que permitas ese tipo de dispositivo. Los selectores de dispositivos muestran la lista completa de un tipo solo después de que lo permitas.
site-fp-hwdec-label = Decodificación por hardware y DRM normalizados
site-fp-hwdec-note = Reporta una decodificación de video estándar y oculta el DRM por hardware. Los servicios de streaming pueden elegir menor calidad o resolución.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Idioma y región
site-fp-all-languages-label = Decirles a los sitios todos tus idiomas
site-fp-all-languages-note = Permite que los sitios ofrezcan tus otros idiomas, y hace más fácil rastrearte. Mientras está desactivado, los sitios solo ven tu primer idioma.
site-fp-tz-label = Zona horaria falsa
site-fp-tz-note = Reporta tu zona horaria como UTC. Los calendarios y los sitios de reservaciones pueden mostrar horas equivocadas.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware y dispositivos
site-fp-real-cores-label = Reportar el número real de núcleos del CPU
site-fp-real-cores-note = Las apps web pesadas pueden funcionar más rápido, y es más fácil rastrearte. Mientras está desactivado, cada sitio ve un número distinto, entre la mitad de tus núcleos y todos tus núcleos.
site-fp-touch-label = Puntos táctiles reducidos
site-fp-touch-note = Reporta la compatibilidad táctil como sí o no. No se conocen fallas.
site-fp-radius-label = Radio y fuerza del toque en cero
site-fp-radius-note = Oculta el tamaño del dedo y la presión. Las apps de dibujo pierden la presión táctil.
site-fp-pdf-label = Indicador de visor de PDF
site-fp-pdf-note = Los sitios siempre ven un visor de PDF integrado. No se conocen fallas.
site-fp-gp-id-label = Identificadores de control genéricos
site-fp-gp-id-note = Los controles de juego estándar reportan un nombre genérico. Puede que un juego no muestre el nombre de tu control.
site-fp-perm-states-label = Estados de los permisos
site-fp-perm-states-note = Los permisos que bloqueas para todos los sitios se leen como si aún no se hubieran pedido. Un sitio puede pedir un permiso que bloqueas en todas partes.
site-fp-gp-block-label = Controles de juego bloqueados
site-fp-gp-block-note = Los sitios no pueden usar controles de juego. Los juegos en el navegador no verán tu control.
site-fp-pen-label = Presión e inclinación del lápiz normalizadas
site-fp-pen-note = Los lápices reportan presión e inclinación fijas. Las apps de dibujo pierden la presión del lápiz.
site-fp-kb-label = Distribución de teclado falsa
site-fp-kb-note = Reporta una distribución de teclado estándar. Los juegos y los atajos pueden mostrar teclas equivocadas.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Tiempos
site-fp-timers-label = Temporizadores menos precisos
site-fp-timers-note = Redondea más los temporizadores. Las animaciones, los juegos y las pruebas de rendimiento pueden trabarse.
site-fp-fps-label = Límite de 60 Hz
site-fp-fps-note = Limita las animaciones a 60 cuadros por segundo. Las pantallas de alta frecuencia se ven menos fluidas.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Red
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (llamadas en el navegador)
site-fp-webrtc-on-label = Permitir llamadas
site-fp-webrtc-on-note = Las llamadas y el video chat funcionan. Los sitios no ven tu dirección de red local.
site-fp-webrtc-proxy-label = Solo a través de tu proxy
site-fp-webrtc-proxy-note = Las llamadas se conectan solo a través de tu proxy, y solo cuando el servicio ofrece un relevo al que se pueda llegar por el proxy. Sin proxy, las llamadas no se conectan.
site-fp-webrtc-off-label = Bloquear
site-fp-webrtc-off-note = Los sitios no pueden usar WebRTC. Las llamadas y el video chat en el navegador no funcionarán.
site-fp-rtc-proxy-label = WebRTC nunca se salta un proxy
site-fp-rtc-proxy-note = Las llamadas también pasan por tu proxy. Las llamadas pueden tardar más en conectarse detrás de un proxy.
site-fp-partition-label = Conexiones por proxy separadas
site-fp-partition-note = Cada sitio tiene sus propias conexiones por proxy. Las páginas pueden cargar un poco más lento.
site-fp-prefetch-label = Precarga desactivada
site-fp-prefetch-note = { -brand-short-name } no carga los enlaces antes de que hagas clic en ellos. Las páginas pueden abrirse un instante después.
site-fp-encrypted-dns-label = DNS cifrado
site-fp-encrypted-dns-note = { -brand-short-name } busca los sitios a través de un servicio de resolución cifrado. Los filtros del router dejan de funcionar, y también un nombre de tu red de casa o del trabajo hasta que agregues el nombre en DNS seguro › Nombres internos.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Señales de privacidad
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Les dice a los sitios que no vendan ni compartan tus datos. En algunos lugares la ley obliga a los sitios a respetar la solicitud.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Les pide a los sitios que no te rastreen. Nada obliga a los sitios a respetar la solicitud, y pocos lo hacen.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Compatibilidad
site-fp-moz-compat-label = Correcciones de compatibilidad de Mozilla
site-fp-moz-compat-note = Debilita la protección en los sitios de Google y de Bing, según una lista que publica Mozilla. Esto puede mejorar el funcionamiento de esos sitios, pero también les permite reconocer tu dispositivo con más facilidad.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = El sitio lee imágenes de canvas y WebGL sin ruido.
site-fp-exception-fonts-label = Tipos de letra instalados
site-fp-exception-fonts-note = El sitio ve los tipos de letra que instalaste.
site-fp-exception-voices-label = Todas las voces
site-fp-exception-voices-note = El sitio puede leer en voz alta con todas las voces de tu sistema.
site-fp-exception-languages-label = Todos tus idiomas
site-fp-exception-languages-note = El sitio ve todos los idiomas que configuraste.
site-fp-exception-gpu-timing-label = Consultas de tiempo de WebGPU
site-fp-exception-gpu-timing-note = El sitio puede medir con precisión el tiempo de trabajo de la GPU.
site-fp-exception-audio-label = Hardware de audio estándar
site-fp-exception-audio-note = El sitio ve una frecuencia de muestreo, una latencia de salida y un número de canales estándar.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Las excepciones de huellas digitales solo funcionan para sitios con nombre, y no para una dirección como esta.
