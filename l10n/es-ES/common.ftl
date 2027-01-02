# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Espacio
keys-name-menu = Tecla de menú
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Mostrar u ocultar los Workspaces
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-clic
       *[other] { $held }clic
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Eliminar de este sitio…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Rojo
color-name-orange = Naranja
color-name-yellow = Amarillo
color-name-green = Verde
color-name-cyan = Cian
color-name-blue = Azul
color-name-purple = Morado
color-name-pink = Rosa
color-name-gray = Gris
color-name-black = Negro
color-name-custom = Color personalizado

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = rojo
color-in-sentence-orange = naranja
color-in-sentence-yellow = amarillo
color-in-sentence-green = verde
color-in-sentence-cyan = cian
color-in-sentence-blue = azul
color-in-sentence-purple = morado
color-in-sentence-pink = rosa
color-in-sentence-gray = gris
color-in-sentence-black = negro
color-in-sentence-custom = color personalizado

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Predeterminado
emoji-tone-default-label = Tono de piel predeterminado
emoji-tone-light = Claro
emoji-tone-light-label = Tono de piel claro
emoji-tone-medium-light = Medio claro
emoji-tone-medium-light-label = Tono de piel medio claro
emoji-tone-medium = Medio
emoji-tone-medium-label = Tono de piel medio
emoji-tone-medium-dark = Medio oscuro
emoji-tone-medium-dark-label = Tono de piel medio oscuro
emoji-tone-dark = Oscuro
emoji-tone-dark-label = Tono de piel oscuro

## The emoji picker's groups, as headings

emoji-group-smileys = Caras y emociones
emoji-group-people = Personas y cuerpo
emoji-group-animals = Animales y naturaleza
emoji-group-food = Comida y bebida
emoji-group-travel = Viajes y lugares
emoji-group-activities = Actividades
emoji-group-objects = Objetos
emoji-group-symbols = Símbolos
emoji-group-flags = Banderas

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Buscar emoji
    .aria-label = Buscar emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Tono de piel
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Ningún emoji coincide.
# The button that removes the chosen emoji.
emoji-remove = Sin emoji
emoji-cancel = Cancelar

## The dialog that picks one item of a long list

list-picker-cancel = Cancelar

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } no puede guardar sus cambios
critical-save-warning = { -brand-short-name } no conservará los cambios que haga.
critical-save-try-again = Reintentar
critical-open-title = { -brand-short-name } no puede abrir sus Workspaces
critical-open-restart = Reiniciar
critical-open-restore = Restaurar desde copia de seguridad…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } no ha podido restaurar los datos de sincronización anteriores a la actualización
critical-restore-before-update-body = { -brand-short-name } sigue sincronizando con sus datos posteriores a la actualización.
critical-restore-before-update-ok = Aceptar

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Grabar rendimiento
profiler-save = Guardar grabación de rendimiento

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Copiar dirección
launcher-copies-label = Copiar
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Mostrar dirección
search-flip-show-search = Mostrar búsqueda
# The button beside a page's address that opens the site's protections.
page-address-privacy = Privacidad y seguridad

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Su tarjeta de { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, primer día
card-label-years = { $years ->
    [one] { $name }, { $years } año
   *[other] { $name }, { $years } años
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } año en Arc
   *[other] { $name }, { $years } años en Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } año, { $arcYears } de ellos en Arc
   *[other] { $name }, { $years } años, { $arcYears } de ellos en Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Parte del historial de este sitio puede quedarse en sus otros dispositivos.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } se ha movido a la posición { $position } de { $count }
# The same, for a row with no name.
elements-list-item-moved = El elemento se ha movido a la posición { $position } de { $count }
# The tooltip of a row's grip.
elements-list-grip = Arrastre para mover, o vaya a este tirador con Tab y pulse la tecla Flecha arriba o Flecha abajo
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Elija una de estas opciones.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Borrar búsqueda

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Volver a { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Se ha movido a la posición { $position } de { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Nueva pestaña
home-private-title = Nueva pestaña privada
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, ventana privada
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Buscar
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Ir
# The name of the row of pins.
home-favorites-row =
    .aria-label = Pines
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Los pines de este Workspace aparecen aquí.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Abrir todo
home-favorites-folder-empty = Esta carpeta está vacía.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Mostrar pines
home-private-note = Ventana privada. { -brand-short-name } no guarda historial, y no recuerda ni sincroniza ninguna pestaña de esta ventana. Las cookies y los datos del sitio duran hasta que cierre la ventana privada.
