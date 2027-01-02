# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Buscando otros navegadores…
import-none-found = No se han encontrado otros navegadores en este dispositivo.
# The name of the list of browsers.
import-sources-label = Navegadores
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Se ha encontrado { $count } navegador del que importar.
       *[other] Se han encontrado { $count } navegadores de los que importar.
    }
import-add-file = Importar un archivo de marcadores…
# "Export" is a command in the other browser.
import-add-file-hint = Para obtener un archivo de marcadores, abra el gestor de marcadores de su otro navegador y elija Exportar.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Importar un archivo de marcadores
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Exportación de Arc
import-could-not-read = No se ha podido leer { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Grupos de pestañas, como uno para el trabajo y otro para casa.
import-term-favorites = Favoritos
import-term-favorites-meaning = Enlaces que puede abrir desde cualquier Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Archivo de marcadores
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Ocultar detalles de { $title }
import-row-show-details = Mostrar detalles de { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Para importar desde { $browser }, permita { -brand-short-name } en Ajustes del Sistema › Privacidad y seguridad › Acceso total al disco.
import-row-open-system-settings = Abrir Ajustes del Sistema
import-row-unreadable-file = No se ha podido leer este archivo.
import-row-unreadable-browser = No se ha podido leer este navegador.
import-row-quit-first = No se puede leer { $browser } mientras { $browser } está abierto. Salga de { $browser } e inténtelo de nuevo.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } pestaña
       *[other] { $tabs } pestañas
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } pestaña
       *[other] { $tabs } pestañas
    }, { $bookmarks ->
        [one] { $bookmarks } marcador
       *[other] { $bookmarks } marcadores
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } pestaña
       *[other] { $tabs } pestañas
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } pestaña
       *[other] { $tabs } pestañas
    }, { $bookmarks ->
        [one] { $bookmarks } marcador
       *[other] { $bookmarks } marcadores
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } marcador
       *[other] { $bookmarks } marcadores
    }
import-summary-nothing = Nada que importar
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } marcador. Las pestañas abiertas están cifradas.
       *[other] { $bookmarks } marcadores. Las pestañas abiertas están cifradas.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. No se ha podido leer { $count } perfil.
       *[other] { $summary }. No se han podido leer { $count } perfiles.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Salga de { $browser } e inténtelo de nuevo.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. No se ha podido leer { $count } perfil. Salga de { $browser } e inténtelo de nuevo.
       *[other] { $summary }. No se han podido leer { $count } perfiles. Salga de { $browser } e inténtelo de nuevo.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = “{ $name }”
import-folded-no-workspace = Ningún Workspace
import-folded-no-space = Ningún Space
import-folded-workspaces = { $kept } de { $total } Workspaces
import-folded-spaces = { $kept } de { $total } Spaces
import-folded-bookmarks-favorites = Marcadores a Favoritos
import-folded-bookmarks-favorites-later = marcadores a Favoritos
import-folded-bookmarks-workspace = Marcadores a “{ $name }”
import-folded-bookmarks-workspace-later = marcadores a “{ $name }”
import-folded-no-bookmarks = Sin marcadores
import-folded-no-bookmarks-later = sin marcadores
import-folded-history = Historial
import-folded-history-later = historial
import-folded-no-history = Sin historial
import-folded-no-history-later = sin historial
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } guarda las pestañas abiertas cifradas, así que esas pestañas no se importan. Para traer las pestañas abiertas: en { $browser }, elija Añadir todas las pestañas a marcadores… y después importe esa carpeta a un Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Cada Space se convierte en un Workspace
import-isolated-hint = Los Workspaces aislados tienen sus propios inicios de sesión. Un sitio en un Workspace aislado no sabe que usted ha iniciado sesión en el mismo sitio en otro Workspace.
# A switch on each Workspace's line.
import-isolated = Aislado
import-isolated-title = Aislado: los sitios de este Workspace no pueden ver los inicios de sesión de otros Workspaces
# The names of the field that holds a Workspace's name.
import-window-name-label = Nombre de Workspace para el Workspace { $number } de { $source }
import-window-name-label-space = Nombre de Workspace para el Space { $number } de { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importar { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = Ventana { $number } de { $browser }
import-workspace-default-name = Workspace { $number } de { $browser }
import-window-tabs =
    { $count ->
        [one] { $count } pestaña
       *[other] { $count } pestañas
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } pestaña
       *[other] { $count } pestañas
    }, { $groups ->
        [one] { $groups } grupo
       *[other] { $groups } grupos
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } pestaña
       *[other] { $count } pestañas
    }, { $groups ->
        [one] { $groups } carpeta
       *[other] { $groups } carpetas
    }
import-history = Importar también el historial de { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Archivar las pestañas que no haya usado, como hacía { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Archivar las pestañas sin usar durante

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Grupos
import-preview-folders = Carpetas
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } pestaña
       *[other] { $path } · { $count } pestañas
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Sin grupo · { $count }
import-preview-loose-folder = Sin carpeta · { $count }
import-preview-pick-group = Elija un grupo para ver sus pestañas.
import-preview-pick-folder = Elija una carpeta para ver sus pestañas.
# Ends a list that shows only its first few tabs.
import-preview-more = y { $count } más

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Elija cómo importar { $count } marcador de { $browser }:
       *[other] Elija cómo importar los { $count } marcadores de { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Elija cómo importar { $count } marcador del archivo:
       *[other] Elija cómo importar los { $count } marcadores del archivo:
    }
import-bookmarks-favorites = A Favoritos
import-bookmarks-workspace = A un Workspace
import-bookmarks-none = No importar
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Nombre de Workspace para los marcadores de { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Marcadores de { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = No hay contraseñas guardadas que trasladar
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } no tiene contraseñas guardadas.
       *[other] { $noneNames } no tienen contraseñas guardadas.
    }
import-logins-title = Traslade sus contraseñas a su gestor de contraseñas
import-logins-sub = { -brand-short-name } no importa contraseñas.
import-logins-sub-have =
    { -brand-short-name } no importa contraseñas. { $count ->
        [one] { $names } tiene contraseñas guardadas.
       *[other] { $names } tienen contraseñas guardadas.
    }
import-logins-sub-none =
    { -brand-short-name } no importa contraseñas. { $noneCount ->
        [one] { $noneNames } no tiene contraseñas guardadas.
       *[other] { $noneNames } no tienen contraseñas guardadas.
    }
import-logins-sub-have-none =
    { -brand-short-name } no importa contraseñas. { $count ->
        [one] { $names } tiene contraseñas guardadas.
       *[other] { $names } tienen contraseñas guardadas.
    } { $noneCount ->
        [one] { $noneNames } no tiene contraseñas guardadas.
       *[other] { $noneNames } no tienen contraseñas guardadas.
    }
import-logins-hide-steps = Ocultar pasos
import-logins-show-steps = Mostrar pasos
import-logins-step-export = Exporte sus contraseñas desde { $names }
import-logins-step-import-into = Importe el archivo en { $manager }
import-logins-step-import = Importe el archivo en el gestor de contraseñas que use.
import-logins-step-delete = Elimine el archivo exportado. Cualquiera que abra el archivo puede leer sus contraseñas.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } y { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Contraseñas y Autocompletar › Gestor de contraseñas de Google › Configuración › Exportar contraseñas
import-export-steps-edge = ⋯ › Contraseñas › ⋯ › Exportar contraseñas
import-export-steps-brave = Abra brave://password-manager/settings y después Exportar contraseñas
import-export-steps-vivaldi = Abra vivaldi://password-manager/settings y después Exportar contraseñas
import-export-steps-arc = Abra arc://password-manager/settings y después Exportar contraseñas
import-export-steps-dia = Abra chrome://password-manager/settings y después Exportar contraseñas
import-export-steps-safari = En la aplicación Contraseñas, Archivo › Exportar todas las contraseñas a un archivo…
import-export-steps-firefox = ☰ › Contraseñas, y después ⋯ › Exportar contraseñas…
import-export-steps-zen = Abra about:logins y después ⋯ › Exportar contraseñas…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importando
import-progress-done = , importado
import-progress-failed = , ha fallado
# Buttons at the foot of the import.
import-start-browsing = Empezar a navegar
import-close = Cerrar
import-cancel = Cancelar
# The button that starts the import.
import-confirm = Importar
import-done = Hecho
# The dialog's title.
import-title = Importar desde otro navegador
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Navegadores
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Progreso de la importación
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = ¡Bienvenido a { -brand-short-name }! Como homenaje a Arc, su tarjeta de Arc ha venido con usted, con cada año que pasó allí. Esperamos que { -brand-short-name } le haga la web tan agradable como Arc.
import-report-nothing = No hay nada nuevo que importar.
import-report-workspaces =
    { $workspaces ->
        [one] Se ha importado { $workspaces } Workspace a { -brand-short-name }.
       *[other] Se han importado { $workspaces } Workspaces a { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] Se ha importado { $favorites } favorito a { -brand-short-name }.
       *[other] Se han importado { $favorites } favoritos a { -brand-short-name }.
    }
import-report-history = Se ha importado su historial de navegación a { -brand-short-name }.
import-report-workspaces-favorites =
    Se han importado { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } y { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } a { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
        [one] Se han importado { $workspaces } Workspace y su historial de navegación a { -brand-short-name }.
       *[other] Se han importado { $workspaces } Workspaces y su historial de navegación a { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] Se han importado { $favorites } favorito y su historial de navegación a { -brand-short-name }.
       *[other] Se han importado { $favorites } favoritos y su historial de navegación a { -brand-short-name }.
    }
import-report-all =
    Se han importado { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } y su historial de navegación a { -brand-short-name }.
import-failed-history = No se ha podido importar el historial de { $browser }.
import-failed-open = No se han podido abrir los datos de { $browser }. Exporte sus marcadores de { $browser } como archivo HTML e importe ese archivo.
import-failed-read = No se han podido leer los datos de { $browser }. Exporte sus marcadores de { $browser } como archivo HTML e importe ese archivo.
import-try-again = Reintentar
import-bookmarks-file = Importar archivo de marcadores…
import-send-report = Enviar informe…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Menú Marcadores
import-folder-other-bookmarks = Otros marcadores
