# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Neues Peek-Fenster
menubar-launcher = Launcher…
menubar-restore-backup = Workspaces aus Sicherung wiederherstellen…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Zero-G aktivieren
menubar-exit-zero-g = Zero-G beenden
menubar-card = Ihre { -brand-short-name }-Karte
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = W
menubar-new-workspace = Neuer Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Workspace-Leiste ausblenden
menubar-show-panel = Workspace-Leiste anzeigen
menubar-previous-workspace = Vorheriger Workspace
menubar-next-workspace = Nächster Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favoriten
menubar-favorites-accesskey = F
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Zu Favoriten hinzufügen
menubar-remove-from-favorites = Aus Favoriten entfernen
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archiv
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Tab
menubar-tab-accesskey = T
menubar-reopen-last-closed-tab = Zuletzt geschlossenen Tab wiederherstellen
menubar-copy-address = Adresse kopieren
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Bereinigte Adresse kopieren
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Markup erstellen
menubar-exit-markup = Markup beenden
menubar-take-screenshot = Bildschirmfoto aufnehmen
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Erweiterungen
menubar-extensions-accesskey = w
menubar-battery-saver = Energiesparmodus
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name }-Dokumentation
menubar-documentation-accesskey = D
menubar-send-feedback = Feedback senden…
menubar-reddit = { -brand-short-name } auf Reddit
menubar-bluesky = { -brand-short-name } auf Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Weitere Menüs

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Symbolleiste
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Angeheftete Erweiterungen
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Workspaces anzeigen oder ausblenden
# The mark a private window shows.
toolbar-private-badge = Privat
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Geräte
toolbar-media = Video und Audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Website-Einstellungen
toolbar-translate = Übersetzen
toolbar-reader-view = Leseansicht
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Leseansicht öffnen
toolbar-reader-view-close = Leseansicht beenden
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favorit
toolbar-favorite-add = Zu Favoriten hinzufügen
toolbar-favorite-remove = Aus Favoriten entfernen
toolbar-split-view = Split-Ansicht
toolbar-battery-saver = Energiesparmodus
toolbar-history = Chronik
toolbar-downloads = Downloads
toolbar-notices = Hinweise
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Weitere Werkzeuge

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Fenster
toolbar-set-navigation = Navigation
toolbar-set-private-window = Privates Fenster
toolbar-set-privacy = Datenschutz und Sicherheit
toolbar-set-address = Adresse
toolbar-set-site-controls = Website-Steuerung
toolbar-set-page = Seite
toolbar-set-more-tools = Weitere Werkzeuge
toolbar-set-battery-saver = Energiesparmodus
toolbar-set-extensions = Erweiterungen
toolbar-set-split-view = Split-Ansicht
toolbar-set-records = Downloads und Chronik

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (nur auf Websites)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript ist aktiviert. Klicken Sie, um JavaScript für diese Website zu deaktivieren und die Seite neu zu laden.
       *[off] JavaScript ist deaktiviert. Klicken Sie, um JavaScript für diese Website zu aktivieren und die Seite neu zu laden.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript ist aktiviert. Klicken Sie, um JavaScript für { $host } zu deaktivieren und die Seite neu zu laden.
       *[off] JavaScript ist deaktiviert. Klicken Sie, um JavaScript für { $host } zu aktivieren und die Seite neu zu laden.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript ist für diese Website durch Ihre Regel aktiviert. Klicken Sie, um JavaScript zu deaktivieren und die Seite neu zu laden.
       *[off] JavaScript ist für diese Website durch Ihre Regel deaktiviert. Klicken Sie, um JavaScript zu aktivieren und die Seite neu zu laden.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript ist für { $host } durch Ihre Regel aktiviert. Klicken Sie, um JavaScript zu deaktivieren und die Seite neu zu laden.
       *[off] JavaScript ist für { $host } durch Ihre Regel deaktiviert. Klicken Sie, um JavaScript zu aktivieren und die Seite neu zu laden.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript ist aktiviert (in einem privaten Fenster nicht änderbar)
       *[off] JavaScript ist deaktiviert (in einem privaten Fenster nicht änderbar)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript ist für diese Website durch Ihre Regel aktiviert (in einem privaten Fenster nicht änderbar)
       *[off] JavaScript ist für diese Website durch Ihre Regel deaktiviert (in einem privaten Fenster nicht änderbar)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript ist für { $host } durch Ihre Regel aktiviert (in einem privaten Fenster nicht änderbar)
       *[off] JavaScript ist für { $host } durch Ihre Regel deaktiviert (in einem privaten Fenster nicht änderbar)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Workspace-Leiste anzeigen
toolbar-show-panel-named = Workspace-Leiste anzeigen, { $name }
toolbar-devices-in-use = { $devices } in Verwendung. Klicken Sie, um die Workspace-Leiste anzuzeigen.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Bildschirm
        [xr] VR-Headset
       *[serial] Serielles Gerät
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Bildschirm
        [xr] VR-Headset
       *[serial] serielles Gerät
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace-Leiste
shortcuts-group-favorites = Favoriten
shortcuts-group-pins = Pins
shortcuts-group-links = Links

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Workspace-Leiste anzeigen oder ausblenden
shortcuts-previous-workspace = Vorheriger Workspace
shortcuts-next-workspace = Nächster Workspace
shortcuts-new-workspace = Neuer Workspace
shortcuts-move-between-areas = Zwischen Adressleiste, Workspace-Leiste und Seite wechseln
shortcuts-next-row = Nächste Zeile
shortcuts-previous-row = Vorherige Zeile
shortcuts-first-row = Erste Zeile
shortcuts-last-row = Letzte Zeile
shortcuts-extend-down = Auswahl nach unten erweitern
shortcuts-extend-up = Auswahl nach oben erweitern
shortcuts-toggle-selected = Zeile auswählen oder Auswahl der Zeile aufheben
shortcuts-clear-selection = Auswahl aufheben
shortcuts-go-to-row-by-name = Über den Namen zu einer Zeile gehen
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Erste Buchstaben des Namens tippen
shortcuts-open-group = Gruppe öffnen
shortcuts-close-group = Gruppe schließen oder zur Gruppe der Zeile gehen
shortcuts-activate-row = Tab anzeigen oder Gruppe öffnen oder schließen
shortcuts-rename = Umbenennen
shortcuts-close-row = Tab schließen oder Gruppe löschen
shortcuts-move-up = Nach oben verschieben
shortcuts-move-down = Nach unten verschieben
shortcuts-move-into-group = In die Gruppe darüber verschieben
shortcuts-move-out-of-group = Aus der Gruppe heraus verschieben
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Nächster Bereich im Split
shortcuts-previous-pane = Vorheriger Bereich im Split
shortcuts-move-pane-left = Bereich im Split nach links verschieben
shortcuts-move-pane-right = Bereich im Split nach rechts verschieben
shortcuts-row-menu = Menü der Zeile öffnen
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Workspace-Leiste am Rand verbreitern oder verschmälern

## Favorites' shortcuts

shortcuts-favorite-menu = Menü eines Favoriten im Favoriten-Menü öffnen
shortcuts-move-between-favorites = Zwischen Favoriten auf der Startseite wechseln
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Pfeiltasten
shortcuts-move-favorite-left = Favorit auf der Startseite nach links verschieben
shortcuts-move-favorite-right = Favorit auf der Startseite nach rechts verschieben
shortcuts-add-favorite = Seite zu Favoriten hinzufügen
shortcuts-manage-favorites = Favoriten verwalten

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Zu Pin { $number } gehen
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Link in Quick Peek öffnen
shortcuts-toggle-history = Chronik anzeigen oder ausblenden
shortcuts-show-history = Chronik anzeigen
shortcuts-full-screen = Vollbild
shortcuts-reader-view = Leseansicht
shortcuts-search-web = Das Web durchsuchen
shortcuts-split-tab = Tab teilen oder Bereich zum Split hinzufügen
shortcuts-separate-split = Split trennen
shortcuts-toggle-markup = Markup erstellen oder beenden
shortcuts-copy-clean-address = Adresse der Seite ohne Tracking-Parameter kopieren
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } oder { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Rückgängig
favorites-menu-redo = Wiederherstellen
favorites-menu-open = Öffnen
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Öffnen in
favorites-menu-open-window = In neuem Fenster öffnen
favorites-menu-open-private = In neuem privaten Fenster öffnen
# Opens every favorite in a folder.
favorites-menu-open-all = Alle öffnen
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Anheften
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Zu Favoriten verschieben
favorites-menu-pin-here = An diesen Workspace anheften
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Anzeigen in
favorites-menu-rename = Umbenennen
favorites-menu-edit-address = Adresse bearbeiten
favorites-menu-delete = Löschen
favorites-menu-cut = Ausschneiden
favorites-menu-copy = Kopieren
favorites-menu-paste = Einfügen
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Verschieben nach
favorites-menu-move-up = Nach oben verschieben
favorites-menu-move-down = Nach unten verschieben
favorites-menu-move-left = Nach links verschieben
favorites-menu-move-right = Nach rechts verschieben
favorites-menu-sort-by-name = Sortieren nach Name
favorites-menu-new-folder = Neuer Ordner
favorites-menu-new-separator = Neue Trennlinie
favorites-menu-export = Exportieren…
favorites-menu-manage = Favoriten verwalten…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Umbenennen…
favorites-menu-edit-address-dialog = Adresse bearbeiten…
favorites-menu-new-folder-dialog = Neuer Ordner…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Nur auf diesem Gerät
# The folder that holds every favorite.
favorites-menu-root-folder = Favoriten
favorites-menu-untitled-folder = Unbenannter Ordner
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = in { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] { $count } Tab öffnen?
       *[other] { $count } Tabs öffnen?
    }
favorites-menu-open-tabs-body = So viele Tabs auf einmal zu öffnen, kann { -brand-short-name } verlangsamen.
favorites-menu-open-tabs-warn = Warnen, wenn das Öffnen mehrerer Tabs { -brand-short-name } verlangsamen könnte
favorites-menu-open-tabs-confirm = Tabs öffnen

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Favorit umbenennen
favorites-menu-rename-folder-title = Ordner umbenennen
favorites-menu-rename-pin-title = Pin umbenennen
favorites-menu-rename-pin-folder-title = Pin-Ordner umbenennen
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Name
favorites-menu-rename-confirm = Umbenennen
favorites-menu-edit-address-title = Adresse bearbeiten
# The label of the field for a favorite's address.
favorites-menu-address-field = Adresse
favorites-menu-address-invalid = Das ist keine Adresse, die { -brand-short-name } öffnen kann.
favorites-menu-edit-address-confirm = Speichern
favorites-menu-delete-folder-title = Ordner „{ $name }“ löschen?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Der Ordner enthält { $count } Favorit. „Rückgängig“ in diesem Menü stellt den Favoriten wieder her.
       *[other] Der Ordner enthält { $count } Favoriten. „Rückgängig“ in diesem Menü stellt die Favoriten wieder her.
    }
favorites-menu-delete-folder-confirm = Ordner löschen
favorites-menu-new-folder-title = Neuer Ordner
favorites-menu-new-pin-folder-title = Pin-Ordner erstellen
favorites-menu-new-folder-confirm = Erstellen

## Manage Favorites

favorites-menu-editor-empty = Sie haben noch keine Favoriten hinzugefügt.
favorites-menu-editor-no-matches = Kein Favorit passt zu Ihrer Suche.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Neuer Ordner
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Öffnen
favorites-menu-editor-key-rename = Umbenennen
favorites-menu-editor-key-delete = Löschen
favorites-menu-editor-key-move = Verschieben
favorites-menu-editor-key-undo = Rückgängig
favorites-menu-editor-key-close = Schließen
# The dialog's title.
favorites-menu-editor-title = Favoriten verwalten
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Favoriten durchsuchen
    .aria-label = Favoriten durchsuchen
# The button that makes a folder.
favorites-menu-editor-new-folder = Neuer Ordner
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Name
favorites-menu-editor-column-address = Adresse
favorites-menu-editor-column-folder = Ordner
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favoriten
favorites-menu-editor-done = Fertig

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } Favorit gelöscht
       *[other] { $favorites } Favoriten gelöscht
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } Ordner gelöscht
       *[other] { $folders } Ordner gelöscht
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } Trennlinie gelöscht
       *[other] { $separators } Trennlinien gelöscht
    }
favorites-menu-editor-deleted-favorite-folder =
    { $favorites ->
        [one] { $favorites } Favorit
       *[other] { $favorites } Favoriten
    } und { $folders ->
        [one] { $folders } Ordner
       *[other] { $folders } Ordner
    } gelöscht
favorites-menu-editor-deleted-favorite-separator =
    { $favorites ->
        [one] { $favorites } Favorit
       *[other] { $favorites } Favoriten
    } und { $separators ->
        [one] { $separators } Trennlinie
       *[other] { $separators } Trennlinien
    } gelöscht
favorites-menu-editor-deleted-folder-separator =
    { $folders ->
        [one] { $folders } Ordner
       *[other] { $folders } Ordner
    } und { $separators ->
        [one] { $separators } Trennlinie
       *[other] { $separators } Trennlinien
    } gelöscht
favorites-menu-editor-deleted-favorite-folder-separator =
    { $favorites ->
        [one] { $favorites } Favorit
       *[other] { $favorites } Favoriten
    }, { $folders ->
        [one] { $folders } Ordner
       *[other] { $folders } Ordner
    } und { $separators ->
        [one] { $separators } Trennlinie
       *[other] { $separators } Trennlinien
    } gelöscht

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Aktiviert auf
extensions-menu-enabled-on-site = Aktiviert auf { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = An Symbolleiste anheften
extensions-menu-unpin = Von Symbolleiste ablösen
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = An Symbolleiste anheften
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = An Symbolleiste anheften in
extensions-menu-select-all = Alles auswählen
extensions-menu-deselect-all = Auswahl aufheben
extensions-menu-view-in-sidebar = In Sidebar anzeigen
extensions-menu-manage = Erweiterung verwalten
extensions-menu-disable = Erweiterung deaktivieren…
extensions-menu-remove = Erweiterung entfernen
extensions-menu-disable-title = { $name } deaktivieren?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } verschwindet aus dem Erweiterungsmenü und funktioniert auf keiner Website mehr. Sie können { $name } unter Einstellungen › Erweiterungen wieder aktivieren.
extensions-menu-disable-confirm = Deaktivieren

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Kann auf { $site } nichts sehen oder ändern
extensions-menu-can-one = Kann { $first }
extensions-menu-can-two = Kann { $first } und { $second }
extensions-menu-can-three = Kann { $first }, { $second } und { $third }
extensions-menu-can-four = Kann { $first }, { $second }, { $third } und { $fourth }
extensions-menu-can-pages = Seiten auf { $site } lesen und ändern
extensions-menu-can-requests = jede Verbindung von Seiten auf { $site } sehen
extensions-menu-can-block = jede Verbindung von Seiten auf { $site } sehen und blockieren
extensions-menu-can-cookies = Cookies von { $site } lesen und ändern
extensions-menu-can-navigation = sehen, welche Seiten auf { $site } Sie öffnen

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Link in Quick Peek öffnen
# A Peek is a small window of its own.
page-menu-open-link-peek = Link in Peek öffnen
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Link in Workspace öffnen
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Link in isoliertem Tab öffnen
page-menu-add-link-favorite = Link zu Favoriten hinzufügen
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Markup erstellen
page-menu-exit-markup = Markup beenden

## The Reload button's menu

page-menu-reload = Neu laden
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Ohne Cache neu laden
page-menu-clear-cache-reload = Website-Cache leeren und neu laden

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Privater Peek
peek-tag-tooltip = Dieser Peek ist in keinem Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Dieser Peek ist in keinem Workspace, und { -brand-short-name } verschiebt den Peek nach Chronik › Archivierte Tabs, wenn Sie den Peek { $time } lang nicht verwenden.
peek-tag-private-tooltip = Dieser private Peek wird geschlossen, wenn Sie das private Fenster schließen, aus dem Sie den Peek geöffnet haben.
peek-tag-private-tooltip-idle = Dieser private Peek wird geschlossen, wenn Sie das private Fenster schließen, aus dem Sie den Peek geöffnet haben, oder wenn Sie den Peek { $time } lang nicht verwenden.
peek-idle-weeks =
    { $count ->
        [one] { $count } Woche
       *[other] { $count } Wochen
    }
peek-idle-days =
    { $count ->
        [one] { $count } Tag
       *[other] { $count } Tage
    }
peek-idle-hours =
    { $count ->
        [one] { $count } Stunde
       *[other] { $count } Stunden
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } Minute
       *[other] { $count } Minuten
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeks
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = gerade eben
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Schließen
peek-switcher-close-named = { $title } schließen
peek-switcher-close-all = Alle Peeks schließen

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace „{ $name }“
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Unbenannter Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = In { $name } öffnen
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = In { $workspace } öffnen
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = In privatem Fenster öffnen
peek-open-private-label = Öffnen in: { $name }
peek-open-private-name = Privates Fenster
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = In anderem Workspace öffnen
peek-open-new-window = In neuem Fenster öffnen ({ $click })
peek-open-in-new-window = In { $workspace } in neuem Fenster öffnen
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Isoliert: Websites sehen hier keine Anmeldungen aus anderen Workspaces
peek-isolated-hint = Isoliert. Möglicherweise müssen Sie sich erneut anmelden.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Diese Seite kann nicht in { $workspace } geöffnet werden
peek-cant-open-body-signed-in = Dieser Peek verwendet die Anmeldungen eines anderen Workspace. Die Seite müsste daher in { $workspace } neu geladen werden, und diese Seite kann so nicht geladen werden.
peek-cant-open-body-isolated = { $workspace } ist isoliert. Die Seite müsste daher in { $workspace } neu geladen werden, und diese Seite kann so nicht geladen werden.
peek-cant-open-body-own-sign-ins = Die Seite dieses Peeks hat eigene Anmeldungen. Die Seite müsste daher in { $workspace } neu geladen werden, und diese Seite kann so nicht geladen werden.
peek-cant-open-confirm = OK
peek-reload-title = In { $workspace } öffnen?
peek-reload-body-signed-in = Dieser Peek verwendet die Anmeldungen eines anderen Workspace. Diese Seite wird daher mit den Anmeldungen von { $workspace } neu geladen, und Sie müssen sich möglicherweise erneut anmelden. Die Seite verliert die Chronik für „Zurück“ und alles, was dort eingegeben wurde.
peek-reload-body-isolated = { $workspace } ist isoliert. Diese Seite wird daher mit den Anmeldungen von { $workspace } neu geladen, und Sie müssen sich möglicherweise erneut anmelden. Die Seite verliert die Chronik für „Zurück“ und alles, was dort eingegeben wurde.
peek-reload-body-own-sign-ins = Die Seite dieses Peeks hat eigene Anmeldungen. Diese Seite wird daher mit den Anmeldungen von { $workspace } neu geladen, und Sie müssen sich möglicherweise erneut anmelden. Die Seite verliert die Chronik für „Zurück“ und alles, was dort eingegeben wurde.
peek-reload-quiet = Nicht mehr daran erinnern, dass Links in isolierten Workspaces neu geladen werden
peek-reload-confirm = Öffnen

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link-Docking hat diesen Link in { $workspace } geöffnet
# The button that opens Link Docking's settings.
peek-docked-settings = Einstellungen

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Adresse kopieren
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = In Split öffnen
quick-peek-open-as-tab = Als Tab öffnen
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Quick Peek schließen
quick-peek-close-tooltip = Schließen ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Von { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Diese Seite neben diesem Tab in einem Split anzeigen
quick-peek-split-join = Diese Seite zu diesem Split hinzufügen
quick-peek-split-full = Die Split-Ansicht fasst { $count } Seiten, und dieser Split ist voll
quick-peek-split-pin = Sie können keinen Split erstellen, weil die Seite, von der aus Sie den Quick Peek geöffnet haben, ein Pin ist

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Chronik durchsuchen
# The button that opens the menu of groupings and orders below.
history-group-by = Gruppieren nach
# The name of the switch between the four lists below.
history-lists-label = Anzeigen
history-list-all = Alle
history-list-closed = Geschlossen
history-list-archived = Archiviert
# Closed tabs that had text typed into their page.
history-list-drafts = Entwürfe
# The name of the switch between the two scopes below.
history-scope-label = Anzeigen aus
history-scope-this-workspace = Dieser Workspace
history-scope-all-workspaces = Alle Workspaces
# The list's name.
history-list-label = Chronik
# The panel's page's title.
history-panel-title = Chronik
history-clear-recent = Neueste Chronik löschen…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Neueste Chronik löschen

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Datum
history-group-site = Website
history-group-date-site = Datum und Website
history-group-none = Keine
history-sort-recent = Zuletzt besucht
history-sort-visited = Meistbesucht

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Entwurf
history-mark-closed = Geschlossen
history-mark-archived = Archiviert
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, wiederhergestellt
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Gelöschter Workspace

## The list with nothing to show

history-empty-this-workspace = Keine Chronik in diesem Workspace
history-empty-all = Keine Chronik
# Nothing matches the search.
history-empty-matches = Keine Treffer
history-empty-archived = Keine archivierten Tabs
history-empty-closed = Keine geschlossenen Tabs
history-empty-drafts = Keine Entwürfe

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Tab wiederherstellen
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Eingegebenen Text kopieren
history-menu-copy-address = Adresse kopieren
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Bereinigte Adresse kopieren
history-menu-delete-closed-tab = Geschlossenen Tab löschen
history-menu-delete-archived-tab = Archivierten Tab löschen
history-menu-delete-page = Seite löschen
history-menu-open-here = In diesem Workspace öffnen
history-menu-open-there = In { $name } öffnen
history-menu-open-peek = In Peek öffnen
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = In Quick Peek öffnen
history-menu-split = Split mit diesem Tab erstellen
history-menu-create-markup = Markup erstellen
history-menu-forget-site = Gesamte Website vergessen…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Neueste Chronik löschen
history-clear-data-title = Surf-Daten löschen
history-clear-on-close-title = Beim Schließen von { -brand-short-name } löschen
history-clear-confirm = Löschen
history-clear-on-close-confirm = Änderungen speichern
# On the button while the clear runs.
history-clearing = Wird gelöscht…
# The name of the menu of time ranges.
history-clear-range-label = Zeitraum
history-clear-cancel = Abbrechen

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Letzte Stunde
history-clear-range-two-hours = Letzte zwei Stunden
history-clear-range-four-hours = Letzte vier Stunden
history-clear-range-today = Seit { $time }
history-clear-range-everything = Alles

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Besuchte Seiten und Download-Chronik
history-clear-history-note = { -brand-short-name } vergisst die Websites, die Sie besucht haben, und die Dateien, die Sie heruntergeladen haben.
history-clear-cookies = Cookies und Website-Daten
history-clear-cookies-note = Sie werden von Websites abgemeldet, und Ihre Warenkörbe werden geleert.
history-clear-cache = Temporäre zwischengespeicherte Dateien und Seiten
history-clear-cache-note = { -brand-short-name } löscht die gespeicherten Kopien von Seiten und Dateien, mit denen Websites schneller laden.
history-clear-forms = Gespeicherte Formularinformationen
history-clear-forms-note = { -brand-short-name } vergisst die Namen, E-Mail-Adressen und alles andere, was Sie in Formulare eingegeben haben.
history-clear-site-settings = Website-Einstellungen
history-clear-site-settings-note = { -brand-short-name } setzt die Berechtigungen und Einstellungen, die Sie für Websites geändert haben, auf die Standardwerte zurück.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } setzt die Berechtigungen und den Zoom, die Sie in diesem Zeitraum für Websites geändert haben, auf die Standardwerte zurück. Ihre anderen Website-Einstellungen bleiben, sofern Sie nicht „Alles“ wählen.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Wessen Chronik
history-clear-scope-device = Chronik dieses Geräts
history-clear-scope-all = Chronik aller Geräte
history-clear-scope-note = Ein Teil der Chronik kann auf Ihren anderen Geräten bleiben.
history-clear-everything-warning = { -brand-short-name } löscht alles, was Sie angekreuzt haben, und das Löschen kann nicht rückgängig gemacht werden.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Hinweise
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Dieses Gerät synchronisiert nicht mit Ihrem anderen Gerät
notices-pairing-refused = Der Code von Ihrem anderen Gerät hat nicht funktioniert.
notices-pairing-stopped = { -brand-short-name } sucht nicht mehr nach dem Code von Ihrem anderen Gerät.
notices-pairing-enter-code = Code erneut eingeben
notices-pairing-dismiss = Nicht jetzt
notices-search-title = Ihre Suchmaschine wurde geändert
notices-search-engine-removed = { $oldEngine } ist in { -brand-short-name } nicht mehr verfügbar. Sie suchen jetzt mit { $newEngine }.
notices-search-settings-reset = { -brand-short-name } konnte Ihre Sucheinstellungen nicht lesen. Sie suchen jetzt mit { $newEngine }.
notices-search-settings = Sucheinstellungen
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Schließen Sie die andere Kopie von { -brand-short-name }, um das Update abzuschließen.
notices-update-other-copy-restart = Trotzdem aktualisieren und neu starten
notices-update-other-copy-dismiss = Nicht jetzt
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = An Symbolleiste anheften

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Chronik
sidebar-markup-notes = Markup-Notizen
sidebar-close = Sidebar schließen
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Größe der Sidebar ändern

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Rückgängig
# The button that closes the message.
undo-dismiss = Schließen
