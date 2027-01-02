# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Valores predeterminados para todos los sitios
settings-sites-defaults-description = Un sitio sigue estos valores predeterminados hasta que usted elija algo para el sitio.
settings-sites-defaults-javascript = Ejecutar JavaScript en todos los sitios
settings-sites-defaults-javascript-description = El botón JavaScript que hay junto a la barra de direcciones activa o desactiva JavaScript para un sitio.
settings-sites-defaults-media = Vídeo y audio que empiezan solos
settings-sites-defaults-permissions = Permisos

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } conserva los ajustes de esta ventana privada para cada sitio hasta que cierre la ventana.
# The accessible name of the list.
settings-sites-list-label = Sus sitios
# The heading over the list of sites.
settings-sites-heading = Sus sitios
settings-sites-search = Buscar un sitio
settings-sites-add = Añadir sitio
settings-sites-empty-title = Aún no hay sitios
settings-sites-empty-body = Un sitio aparece en la lista cuando usted elige algo para el sitio, o cuando { -brand-short-name } guarda en este dispositivo el nivel de ampliación, el idioma de ortografía, la carpeta de subida, las cookies u otros datos del sitio.
settings-sites-empty-body-private = Un sitio aparece en la lista cuando usted elige algo para el sitio en esta ventana.
settings-sites-no-match-title = Ningún sitio coincide con “{ $typed }”
settings-sites-no-match-body = Revise la ortografía o pruebe con otra palabra.
settings-sites-no-kind-title = No hay sitios de este tipo
settings-sites-no-kind-body = Elija otro tipo de sitio para mostrar.
settings-sites-show-all = Mostrar todos los sitios
settings-sites-show-more = Mostrar { $count } más
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Mostrar
settings-sites-filter-all = Todos los sitios
settings-sites-filter-off = Todas las protecciones desactivadas
settings-sites-filter-fingerprinting = Protección contra la huella digital desactivada
settings-sites-filter-exceptions = Excepciones de huella digital
settings-sites-filter-hidden = Elementos eliminados
settings-sites-filter-js-allow = JavaScript permitido
settings-sites-filter-js-block = JavaScript bloqueado
settings-sites-filter-permissions = Con permisos
settings-sites-filter-extensions = Con interruptores de extensiones
settings-sites-filter-media =
    { $choice ->
        [allow] Vídeo y audio: Permitir siempre
        [ask] Vídeo y audio: Preguntar antes
       *[block] Vídeo y audio: Denegar siempre
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Todas las protecciones activadas
settings-sites-protections-full = Todas las protecciones activadas, sin la corrección de Mozilla
settings-sites-protections-fingerprinting = Protección contra la huella digital desactivada
settings-sites-protections-off = Todas las protecciones desactivadas

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Sitio o dirección
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Añadir un sitio
settings-sites-add-empty = Escriba un sitio o pegue una dirección.
settings-sites-add-invalid = Introduzca un sitio como ebay.co.uk, o pegue una dirección.
settings-sites-add-covers = Los ajustes de { $site } se aplican a todas las direcciones de { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Excepciones de huella digital: { $list }
settings-sites-differs-insecure = Se abre sin advertencia cuando el sitio no es seguro
settings-sites-differs-media =
    { $choice ->
        [allow] Vídeo y audio: permitir siempre
        [ask] Vídeo y audio: preguntar antes
       *[block] Vídeo y audio: denegar siempre
    }
settings-sites-differs-js-allow = JavaScript permitido
settings-sites-differs-js-block = JavaScript bloqueado
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } elemento eliminado
       *[other] { $count } elementos eliminados
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name }: activada
       *[off] { $name }: desactivada
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } elemento que se vuelve a mostrar
       *[other] { $count } elementos que se vuelven a mostrar
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Ajustes solo para direcciones de este sitio
settings-sites-remove = Eliminar
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Eliminar los ajustes de { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Devuelve { $site } a los valores predeterminados. Las cookies y los inicios de sesión se conservan.
settings-sites-remove-title-host = Elimina los ajustes de { $host }. Todo vuelve a venir de { $site }.
settings-sites-remove-title-with-hosts = Devuelve { $site } a los valores predeterminados. Las direcciones de { $site } conservan sus ajustes. Las cookies y los inicios de sesión se conservan.
# The status line once a site's choices are removed.
settings-sites-removed = Se ha eliminado { $site }.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = ¿Eliminar los ajustes de { $site }?
settings-sites-reset-body =
    { $count ->
        [one] Los ajustes de { $site } vuelven a los valores predeterminados, y { -brand-short-name } elimina de Mis filtros la regla de elementos eliminados de { $site }.
       *[other] Los ajustes de { $site } vuelven a los valores predeterminados, y { -brand-short-name } elimina de Mis filtros las { $count } reglas de elementos eliminados de { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Los ajustes y las excepciones de huella digital de { $site } vuelven a los valores predeterminados, y { -brand-short-name } elimina de Mis filtros la regla de elementos eliminados de { $site }.
       *[other] Los ajustes y las excepciones de huella digital de { $site } vuelven a los valores predeterminados, y { -brand-short-name } elimina de Mis filtros las { $count } reglas de elementos eliminados de { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Eliminar y borrar { $count } regla
       *[other] Eliminar y borrar { $count } reglas
    }
settings-sites-reset-keeps = Las cookies, los inicios de sesión y los datos del sitio se conservan. Su sesión sigue iniciada.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Detiene una descarga
settings-sites-hidden-show = Mostrar de nuevo
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Mostrar de nuevo { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Abrir en Mis filtros

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } y { $count } ajuste más
       *[other] { $first } y { $count } ajustes más
    }
settings-sites-page-stored-zoom-first = Ampliación al { $percent }%
settings-sites-page-stored-zoom-later = ampliación al { $percent }%
settings-sites-page-stored-spellcheck-first = Ortografía revisada en { $language }
settings-sites-page-stored-spellcheck-later = ortografía revisada en { $language }
settings-sites-page-stored-upload-first = Carpeta de subida recordada
settings-sites-page-stored-upload-later = carpeta de subida recordada
settings-sites-page-stored-data-first = { $size } de datos del sitio
settings-sites-page-stored-data-later = con { $size } de datos del sitio
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = con cookies
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Sitios
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Ajustes
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Más
# The accessible name of that button.
settings-sites-page-more-label = Más para este sitio
# The menu's item.
settings-sites-page-add-address-item = Añadir una dirección…
settings-sites-page-private-note = Los cambios en este sitio duran hasta que cierre esta ventana privada
settings-sites-page-nothing-saved = No hay nada guardado para { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Se aplica a
settings-sites-page-scope-whole = Todo el sitio
# The last choice in that menu.
settings-sites-page-scope-add-address = Añadir una dirección…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Dirección de { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Añadir una dirección
settings-sites-page-add-address-covers-host = Los permisos se guardan solo para { $address }. Los demás ajustes se aplican a { $host }.
settings-sites-page-add-address-covers-site = Los permisos se guardan solo para { $address }. Los demás ajustes se aplican a todo el sitio.
settings-sites-page-add-address-empty = Escriba una dirección de { $site }.
settings-sites-page-add-address-invalid = Introduzca una dirección de { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Todo el sitio
settings-sites-page-whole-note = Estos ajustes se aplican a todas las direcciones de { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Para { $host }
settings-sites-page-host-note = Lo que no esté ajustado para { $host } sigue a todo el sitio.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Predeterminado
settings-sites-page-protections = Protecciones
settings-sites-page-protections-description = Las protecciones bloquean rastreadores y anuncios, y dificultan la huella digital.
settings-sites-page-media = Vídeo y audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Predeterminado para todos los sitios: Permitir siempre
        [ask] Predeterminado para todos los sitios: Preguntar antes
       *[block] Predeterminado para todos los sitios: Denegar siempre
    }
settings-sites-page-exceptions = Excepciones de huella digital
settings-sites-page-exceptions-description = Los scripts de esta lista pueden leer detalles de su dispositivo.
settings-sites-page-exceptions-protection-off = La protección contra la huella digital está desactivada para este sitio, así que el sitio puede leer todos los valores.
settings-sites-page-exceptions-private = Las ventanas privadas no pueden conservar excepciones de huella digital.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Permitido
settings-sites-page-javascript-blocked = Bloqueado
settings-sites-page-javascript-default-allowed = Predeterminado para todos los sitios: permitido
settings-sites-page-javascript-default-blocked = Predeterminado para todos los sitios: bloqueado
settings-sites-page-keep-links = Mantener los enlaces en esta pestaña
settings-sites-page-keep-links-description = Los enlaces entre páginas de { $site } no pueden abrir una pestaña o ventana nueva.
settings-sites-page-identify-as-chrome = Identificarse como Chrome
settings-sites-page-identify-as-chrome-description = Le dice a este sitio que usted está usando Chrome. Algunos sitios bloquean otros navegadores o no funcionan bien en ellos. Al cambiar este ajuste se recargan las pestañas abiertas del sitio.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Extensiones

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Permisos
settings-sites-page-permissions-description = Se aplican en todos los Workspaces.
settings-sites-page-permissions-none = No hay permisos guardados para { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } en páginas { $scheme }
settings-sites-page-permission-name-address = { $label } para { $address }
settings-sites-page-permission-name-scheme-address = { $label } en páginas { $scheme } para { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Predeterminado ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Permitir
settings-sites-page-cookie-block = Bloquear
settings-sites-page-permission-granted-by-default = { -brand-short-name } lo concede de forma predeterminada
settings-sites-page-permission-cookie-exception = Una excepción a su ajuste de cookies

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Elementos eliminados
settings-sites-page-hidden-every-port = Los elementos eliminados siguen eliminados en todos los puertos de { $host }.
settings-sites-page-hidden-empty-title = Aún no se ha eliminado nada
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Las partes de este sitio que elimine con Eliminar de este sitio aparecen aquí.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } también sigue { $count } regla de todo el sitio.
       *[other] { $host } también sigue { $count } reglas de todo el sitio.
    }
settings-sites-page-markup = Notas de Markup
settings-sites-page-markup-empty-title = No hay notas de Markup
settings-sites-page-markup-empty-body = Las notas que cree con Markup en las páginas de este sitio aparecen aquí.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } nota
       *[other] { $count } notas
    }
settings-sites-page-markup-open = Abrir
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Abrir { $page }
settings-sites-page-markup-clear = Borrar notas de Markup
settings-sites-page-markup-clear-title = ¿Borrar las notas de Markup de { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] Se eliminará { $count } nota con sus respuestas de todos los dispositivos.
       *[other] Se eliminarán { $count } notas y sus respuestas de todos los dispositivos.
    }
settings-sites-page-markup-clear-confirm = Borrar
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Eliminar
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Eliminado
settings-sites-page-style-undo = Deshacer
settings-sites-page-style-inherited-site = { $style }. Este Colorshift está guardado para todo el sitio.
settings-sites-page-style-inherited-host = { $style }. Este Colorshift está guardado para { $host }.
settings-sites-page-style-empty-title = Aún no hay Colorshift
settings-sites-page-style-empty-body = Los colores, el tema y la tipografía que elija con Colorshift aparecen aquí.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Datos del sitio
settings-sites-page-data-reading = Aún se están leyendo los datos almacenados. Los Workspaces y los tamaños aparecerán aquí cuando termine la lectura.
settings-sites-page-data-reading-slow = La lectura de los datos almacenados está tardando.
settings-sites-page-data-empty-title = No hay cookies ni datos del sitio
settings-sites-page-data-empty-body = Lo que este sitio almacena en este dispositivo aparece aquí.
settings-sites-page-data-shared = Almacén de cookies compartido
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Aislado
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace sin título
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Workspace eliminado
settings-sites-page-data-removed-description = El Workspace se eliminó
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Solo cookies
settings-sites-page-data-clear = Borrar
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Borrar: { $name }
settings-sites-page-data-not-cleared = No se ha borrado. { -brand-short-name } no ha podido escribir en el disco.
settings-sites-page-data-clear-again = Reintentar
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Intentar borrar de nuevo: { $name }
settings-sites-page-data-clear-everywhere = Borrar en todas partes
settings-sites-page-clear-everywhere-title = ¿Borrar { $site } en todas partes?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Al borrar se cierra su sesión de { $site } en todos los Workspaces.
settings-sites-page-clear-everywhere-body = Al borrar se cierra su sesión de { $site } en todos los Workspaces y se eliminan las cookies y los datos del sitio.
settings-sites-page-clear-everywhere-body-size = Al borrar se cierra su sesión de { $site } en todos los Workspaces y se eliminan { $size } de cookies y datos del sitio.
settings-sites-page-clear-everywhere-body-places = Al borrar se cierra su sesión de { $site } en todos los Workspaces y se eliminan las cookies y los datos del sitio de { $places }.
settings-sites-page-clear-everywhere-body-size-places = Al borrar se cierra su sesión de { $site } en todos los Workspaces y se eliminan { $size } de cookies y datos del sitio de { $places }.
settings-sites-page-clear-everywhere-confirm = Borrar y cerrar sesión
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = el almacén de cookies compartido
settings-sites-page-data-place-removed = un Workspace eliminado

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Olvidar este sitio
settings-sites-page-forget-description = Borra todo lo que { -brand-short-name } guarda de { $site }, en todos los Workspaces.
settings-sites-page-forget-nothing = No hay nada que olvidar.
settings-sites-page-forget-button = Olvidar…
# Announced once the site is forgotten.
settings-sites-page-forgotten = Se ha olvidado { $site }
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Reintentar
