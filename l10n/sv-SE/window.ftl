# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nytt Peek-fönster
menubar-launcher = Launcher…
menubar-restore-backup = Återställ Workspaces från säkerhetskopia…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Starta Zero-G
menubar-exit-zero-g = Avsluta Zero-G
menubar-card = Ditt { -brand-short-name }-kort
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = W
menubar-new-workspace = Ny Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Dölj Workspace-panelen
menubar-show-panel = Visa Workspace-panelen
menubar-previous-workspace = Föregående Workspace
menubar-next-workspace = Nästa Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favoriter
menubar-favorites-accesskey = F
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Lägg till i Favoriter
menubar-remove-from-favorites = Ta bort från Favoriter
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Arkiv
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Flik
menubar-tab-accesskey = l
menubar-reopen-last-closed-tab = Återställ senast stängda flik
menubar-copy-address = Kopiera adress
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Kopiera ren adress
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Starta Markup
menubar-exit-markup = Avsluta Markup
menubar-take-screenshot = Ta skärmdump
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Tillägg
menubar-extensions-accesskey = T
menubar-battery-saver = Batterisparläge
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Dokumentation för { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Skicka feedback…
menubar-reddit = { -brand-short-name } på Reddit
menubar-bluesky = { -brand-short-name } på Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Fler menyer

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Verktygsfält
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Fästa tillägg
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Visa eller dölj Workspaces
# The mark a private window shows.
toolbar-private-badge = Privat
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Enheter
toolbar-media = Video och ljud
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Webbplatsinställningar
toolbar-translate = Översätt
toolbar-reader-view = Läsarvy
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Öppna läsarvy
toolbar-reader-view-close = Stäng läsarvy
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favorit
toolbar-favorite-add = Lägg till i Favoriter
toolbar-favorite-remove = Ta bort från Favoriter
toolbar-split-view = Split-vy
toolbar-battery-saver = Batterisparläge
toolbar-history = Historik
toolbar-downloads = Nedladdningar
toolbar-notices = Meddelanden
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Fler verktyg

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Fönster
toolbar-set-navigation = Navigering
toolbar-set-private-window = Privat fönster
toolbar-set-privacy = Sekretess och säkerhet
toolbar-set-address = Adress
toolbar-set-site-controls = Webbplatsreglage
toolbar-set-page = Sida
toolbar-set-more-tools = Fler verktyg
toolbar-set-battery-saver = Batterisparläge
toolbar-set-extensions = Tillägg
toolbar-set-split-view = Split-vy
toolbar-set-records = Nedladdningar och historik

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (bara på webbplatser)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: på. Klicka för att stänga av JavaScript för den här webbplatsen och uppdatera.
       *[off] JavaScript: av. Klicka för att slå på JavaScript för den här webbplatsen och uppdatera.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: på. Klicka för att stänga av JavaScript för { $host } och uppdatera.
       *[off] JavaScript: av. Klicka för att slå på JavaScript för { $host } och uppdatera.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: på för den här webbplatsen enligt din regel. Klicka för att stänga av JavaScript och uppdatera.
       *[off] JavaScript: av för den här webbplatsen enligt din regel. Klicka för att slå på JavaScript och uppdatera.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: på för { $host } enligt din regel. Klicka för att stänga av JavaScript och uppdatera.
       *[off] JavaScript: av för { $host } enligt din regel. Klicka för att slå på JavaScript och uppdatera.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: på (kan inte ändras i ett privat fönster)
       *[off] JavaScript: av (kan inte ändras i ett privat fönster)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: på för den här webbplatsen enligt din regel (kan inte ändras i ett privat fönster)
       *[off] JavaScript: av för den här webbplatsen enligt din regel (kan inte ändras i ett privat fönster)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: på för { $host } enligt din regel (kan inte ändras i ett privat fönster)
       *[off] JavaScript: av för { $host } enligt din regel (kan inte ändras i ett privat fönster)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Visa Workspace-panelen
toolbar-show-panel-named = Visa Workspace-panelen, { $name }
toolbar-devices-in-use = { $devices } används. Klicka för att visa Workspace-panelen.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Skärm
        [xr] VR-headset
       *[serial] Seriell enhet
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] kamera
        [microphone] mikrofon
        [screen] skärm
        [xr] VR-headset
       *[serial] seriell enhet
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace-panelen
shortcuts-group-favorites = Favoriter
shortcuts-group-pins = Pins
shortcuts-group-links = Länkar

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Visa eller dölj Workspace-panelen
shortcuts-previous-workspace = Föregående Workspace
shortcuts-next-workspace = Nästa Workspace
shortcuts-new-workspace = Ny Workspace
shortcuts-move-between-areas = Flytta mellan adressfältet, Workspace-panelen och sidan
shortcuts-next-row = Nästa rad
shortcuts-previous-row = Föregående rad
shortcuts-first-row = Första raden
shortcuts-last-row = Sista raden
shortcuts-extend-down = Utöka markeringen nedåt
shortcuts-extend-up = Utöka markeringen uppåt
shortcuts-toggle-selected = Markera eller avmarkera raden
shortcuts-clear-selection = Rensa markeringen
shortcuts-go-to-row-by-name = Gå till en rad efter namn
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Skriv namnets första bokstäver
shortcuts-open-group = Öppna en grupp
shortcuts-close-group = Stäng en grupp, eller gå till radens grupp
shortcuts-activate-row = Visa fliken, eller öppna eller stäng gruppen
shortcuts-rename = Byt namn
shortcuts-close-row = Stäng fliken, eller ta bort gruppen
shortcuts-move-up = Flytta upp
shortcuts-move-down = Flytta ner
shortcuts-move-into-group = Flytta in i gruppen ovanför
shortcuts-move-out-of-group = Flytta ut ur gruppen
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Nästa ruta i en Split
shortcuts-previous-pane = Föregående ruta i en Split
shortcuts-move-pane-left = Flytta rutan åt vänster i Spliten
shortcuts-move-pane-right = Flytta rutan åt höger i Spliten
shortcuts-row-menu = Öppna radens meny
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Gör Workspace-panelen bredare eller smalare, på panelens kant

## Favorites' shortcuts

shortcuts-favorite-menu = Öppna en favorits meny, i menyn Favoriter
shortcuts-move-between-favorites = Flytta mellan favoriter på startsidan
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Piltangenter
shortcuts-move-favorite-left = Flytta en favorit åt vänster på startsidan
shortcuts-move-favorite-right = Flytta en favorit åt höger på startsidan
shortcuts-add-favorite = Lägg till sidan i Favoriter
shortcuts-manage-favorites = Hantera Favoriter

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Gå till pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Öppna en länk i en Quick Peek
shortcuts-toggle-history = Visa eller dölj historik
shortcuts-show-history = Visa historik
shortcuts-full-screen = Helskärm
shortcuts-reader-view = Läsarvy
shortcuts-search-web = Sök på webben
shortcuts-split-tab = Skapa en Split av fliken, eller lägg till en ruta i flikens Split
shortcuts-separate-split = Dela upp Spliten
shortcuts-toggle-markup = Starta eller avsluta Markup
shortcuts-copy-clean-address = Kopiera sidans adress utan spårningsparametrar
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } eller { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Ångra
favorites-menu-redo = Gör om
favorites-menu-open = Öppna
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Öppna i
favorites-menu-open-window = Öppna i nytt fönster
favorites-menu-open-private = Öppna i privat fönster
# Opens every favorite in a folder.
favorites-menu-open-all = Öppna alla
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Fäst
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Flytta till Favoriter
favorites-menu-pin-here = Fäst i denna Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Visa i
favorites-menu-rename = Byt namn
favorites-menu-edit-address = Redigera adress
favorites-menu-delete = Ta bort
favorites-menu-cut = Klipp ut
favorites-menu-copy = Kopiera
favorites-menu-paste = Klistra in
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Flytta till
favorites-menu-move-up = Flytta upp
favorites-menu-move-down = Flytta ner
favorites-menu-move-left = Flytta åt vänster
favorites-menu-move-right = Flytta åt höger
favorites-menu-sort-by-name = Sortera efter namn
favorites-menu-new-folder = Ny mapp
favorites-menu-new-separator = Ny avskiljare
favorites-menu-export = Exportera…
favorites-menu-manage = Hantera Favoriter…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Byt namn…
favorites-menu-edit-address-dialog = Redigera adress…
favorites-menu-new-folder-dialog = Ny mapp…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Bara på den här enheten
# The folder that holds every favorite.
favorites-menu-root-folder = Favoriter
favorites-menu-untitled-folder = Namnlös mapp
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = i { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Öppna { $count } flik?
       *[other] Öppna { $count } flikar?
    }
favorites-menu-open-tabs-body = Att öppna så här många på en gång kan göra { -brand-short-name } långsammare.
favorites-menu-open-tabs-warn = Varna mig när öppnandet av flera flikar kan göra { -brand-short-name } långsammare
favorites-menu-open-tabs-confirm = Öppna flikar

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Byt namn på favorit
favorites-menu-rename-folder-title = Byt namn på mapp
favorites-menu-rename-pin-title = Byt namn på pin
favorites-menu-rename-pin-folder-title = Byt namn på pin-mapp
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Namn
favorites-menu-rename-confirm = Byt namn
favorites-menu-edit-address-title = Redigera adress
# The label of the field for a favorite's address.
favorites-menu-address-field = Adress
favorites-menu-address-invalid = Det där är ingen adress som { -brand-short-name } kan öppna.
favorites-menu-edit-address-confirm = Spara
favorites-menu-delete-folder-title = Ta bort mappen ”{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Mappen innehåller { $count } favorit. Ångra i den här menyn tar tillbaka favoriten.
       *[other] Mappen innehåller { $count } favoriter. Ångra i den här menyn tar tillbaka favoriterna.
    }
favorites-menu-delete-folder-confirm = Ta bort mapp
favorites-menu-new-folder-title = Ny mapp
favorites-menu-new-pin-folder-title = Skapa pin-mapp
favorites-menu-new-folder-confirm = Skapa

## Manage Favorites

favorites-menu-editor-empty = Du har inte lagt till några Favoriter.
favorites-menu-editor-no-matches = Inga Favoriter matchar din sökning.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Ny mapp
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Öppna
favorites-menu-editor-key-rename = Byt namn
favorites-menu-editor-key-delete = Ta bort
favorites-menu-editor-key-move = Flytta
favorites-menu-editor-key-undo = Ångra
favorites-menu-editor-key-close = Stäng
# The dialog's title.
favorites-menu-editor-title = Hantera Favoriter
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Sök i Favoriter
    .aria-label = Sök i Favoriter
# The button that makes a folder.
favorites-menu-editor-new-folder = Ny mapp
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Namn
favorites-menu-editor-column-address = Adress
favorites-menu-editor-column-folder = Mapp
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favoriter
favorites-menu-editor-done = Klar

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Tog bort { $favorites } favorit
       *[other] Tog bort { $favorites } favoriter
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Tog bort { $folders } mapp
       *[other] Tog bort { $folders } mappar
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Tog bort { $separators } avskiljare
       *[other] Tog bort { $separators } avskiljare
    }
favorites-menu-editor-deleted-favorite-folder =
    Tog bort { $favorites ->
        [one] { $favorites } favorit
       *[other] { $favorites } favoriter
    } och { $folders ->
        [one] { $folders } mapp
       *[other] { $folders } mappar
    }
favorites-menu-editor-deleted-favorite-separator =
    Tog bort { $favorites ->
        [one] { $favorites } favorit
       *[other] { $favorites } favoriter
    } och { $separators ->
        [one] { $separators } avskiljare
       *[other] { $separators } avskiljare
    }
favorites-menu-editor-deleted-folder-separator =
    Tog bort { $folders ->
        [one] { $folders } mapp
       *[other] { $folders } mappar
    } och { $separators ->
        [one] { $separators } avskiljare
       *[other] { $separators } avskiljare
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Tog bort { $favorites ->
        [one] { $favorites } favorit
       *[other] { $favorites } favoriter
    }, { $folders ->
        [one] { $folders } mapp
       *[other] { $folders } mappar
    } och { $separators ->
        [one] { $separators } avskiljare
       *[other] { $separators } avskiljare
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Aktiverat på
extensions-menu-enabled-on-site = Aktiverat på { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Fäst i verktygsfältet
extensions-menu-unpin = Lösgör från verktygsfältet
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Fäst i verktygsfält
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Fäst i verktygsfält i
extensions-menu-select-all = Markera alla
extensions-menu-deselect-all = Avmarkera alla
extensions-menu-view-in-sidebar = Visa i sidofält
extensions-menu-manage = Hantera tillägg
extensions-menu-disable = Inaktivera tillägg…
extensions-menu-remove = Ta bort tillägg
extensions-menu-disable-title = Inaktivera { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } försvinner från tilläggsmenyn och fungerar inte på någon webbplats. Du kan slå på { $name } igen i Inställningar › Tillägg.
extensions-menu-disable-confirm = Inaktivera

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Kan inte se eller ändra något på { $site }
extensions-menu-can-one = Kan { $first }
extensions-menu-can-two = Kan { $first } och { $second }
extensions-menu-can-three = Kan { $first }, { $second } och { $third }
extensions-menu-can-four = Kan { $first }, { $second }, { $third } och { $fourth }
extensions-menu-can-pages = läsa och ändra sidor på { $site }
extensions-menu-can-requests = se alla anslutningar som sidor på { $site } gör
extensions-menu-can-block = se och blockera alla anslutningar som sidor på { $site } gör
extensions-menu-can-cookies = läsa och ändra kakor från { $site }
extensions-menu-can-navigation = se vilka sidor på { $site } du öppnar

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Öppna länk i Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Öppna länk i Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Öppna länk i Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Öppna länk i isolerad flik
page-menu-add-link-favorite = Lägg till länk i Favoriter
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Starta Markup
page-menu-exit-markup = Avsluta Markup

## The Reload button's menu

page-menu-reload = Uppdatera
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Hård uppdatering
page-menu-clear-cache-reload = Rensa webbplatsens cache och uppdatera

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Privat Peek
peek-tag-tooltip = Denna Peek finns inte i någon Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Denna Peek finns inte i någon Workspace, och { -brand-short-name } flyttar den till Historik › Arkiverade flikar om du inte använder den på { $time }.
peek-tag-private-tooltip = Denna privata Peek stängs när du stänger det privata fönstret som du öppnade den från.
peek-tag-private-tooltip-idle = Denna privata Peek stängs när du stänger det privata fönstret som du öppnade den från, eller om du inte använder den på { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } vecka
       *[other] { $count } veckor
    }
peek-idle-days =
    { $count ->
        [one] { $count } dag
       *[other] { $count } dagar
    }
peek-idle-hours =
    { $count ->
        [one] { $count } timme
       *[other] { $count } timmar
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minut
       *[other] { $count } minuter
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
peek-last-used-now = nu
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Stäng
peek-switcher-close-named = Stäng { $title }
peek-switcher-close-all = Stäng alla Peeks

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspacen ”{ $name }”
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Namnlös Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Öppna i { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Öppna i { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Öppna i privat fönster
peek-open-private-label = Öppna i { $name }
peek-open-private-name = Privat fönster
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Öppna i en annan Workspace
peek-open-new-window = Öppna i nytt fönster ({ $click })
peek-open-in-new-window = Öppna i { $workspace } i ett nytt fönster
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Isolerad: webbplatser här kan inte se inloggningar från andra Workspaces
peek-isolated-hint = Isolerad. Du kan behöva logga in igen.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Den här sidan kan inte öppnas i { $workspace }
peek-cant-open-body-signed-in = Denna Peek är inloggad som en annan Workspace, så sidan skulle behöva laddas på nytt i { $workspace }, och den här sidan kan inte laddas på det sättet.
peek-cant-open-body-isolated = { $workspace } är isolerad, så sidan skulle behöva laddas på nytt i { $workspace }, och den här sidan kan inte laddas på det sättet.
peek-cant-open-body-own-sign-ins = Sidan i denna Peek har egna inloggningar, så sidan skulle behöva laddas på nytt i { $workspace }, och den här sidan kan inte laddas på det sättet.
peek-cant-open-confirm = OK
peek-reload-title = Öppna i { $workspace }?
peek-reload-body-signed-in = Denna Peek är inloggad som en annan Workspace, så den här sidan uppdateras med inloggningarna i { $workspace }, och du kan behöva logga in igen. Sidan förlorar sin bakåthistorik och allt som har skrivits på den.
peek-reload-body-isolated = { $workspace } är isolerad, så den här sidan uppdateras med inloggningarna i { $workspace }, och du kan behöva logga in igen. Sidan förlorar sin bakåthistorik och allt som har skrivits på den.
peek-reload-body-own-sign-ins = Sidan i denna Peek har egna inloggningar, så den här sidan uppdateras med inloggningarna i { $workspace }, och du kan behöva logga in igen. Sidan förlorar sin bakåthistorik och allt som har skrivits på den.
peek-reload-quiet = Påminn mig inte om att länkar uppdateras i isolerade Workspaces
peek-reload-confirm = Öppna

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Länkdockning öppnade den här länken i { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Inställningar

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Kopiera adress
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Öppna i Split
quick-peek-open-as-tab = Öppna som flik
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Stäng Quick Peek
quick-peek-close-tooltip = Stäng ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Från { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Visa den här sidan bredvid den här fliken i en Split
quick-peek-split-join = Lägg till den här sidan i denna Split
quick-peek-split-full = En Split-vy rymmer { $count } sidor, och denna Split är full
quick-peek-split-pin = Du kan inte skapa en Split eftersom sidan som du öppnade denna Quick Peek från är en pin

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Sök i historik
# The button that opens the menu of groupings and orders below.
history-group-by = Gruppera efter
# The name of the switch between the four lists below.
history-lists-label = Visa
history-list-all = Alla
history-list-closed = Stängda
history-list-archived = Arkiverade
# Closed tabs that had text typed into their page.
history-list-drafts = Utkast
# The name of the switch between the two scopes below.
history-scope-label = Visa från
history-scope-this-workspace = Denna Workspace
history-scope-all-workspaces = Alla Workspaces
# The list's name.
history-list-label = Historik
# The panel's page's title.
history-panel-title = Historik
history-clear-recent = Rensa ut tidigare historik…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Rensa ut tidigare historik

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Datum
history-group-site = Webbplats
history-group-date-site = Datum och webbplats
history-group-none = Ingen
history-sort-recent = Senast besökta
history-sort-visited = Mest besökta

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Utkast
history-mark-closed = Stängd
history-mark-archived = Arkiverad
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, återställd
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Borttagen Workspace

## The list with nothing to show

history-empty-this-workspace = Ingen historik i denna Workspace
history-empty-all = Ingen historik
# Nothing matches the search.
history-empty-matches = Inga träffar
history-empty-archived = Inga arkiverade flikar
history-empty-closed = Inga stängda flikar
history-empty-drafts = Inga utkast

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Återställ flik
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Kopiera skriven text
history-menu-copy-address = Kopiera adress
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Kopiera ren adress
history-menu-delete-closed-tab = Ta bort stängd flik
history-menu-delete-archived-tab = Ta bort arkiverad flik
history-menu-delete-page = Ta bort sida
history-menu-open-here = Öppna i denna Workspace
history-menu-open-there = Öppna i { $name }
history-menu-open-peek = Öppna i Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Öppna i Quick Peek
history-menu-split = Split med den här fliken
history-menu-create-markup = Starta Markup
history-menu-forget-site = Glöm den här webbplatsen…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Rensa ut tidigare historik
history-clear-data-title = Rensa webbläsardata
history-clear-on-close-title = Rensa när { -brand-short-name } stängs
history-clear-confirm = Rensa
history-clear-on-close-confirm = Spara ändringar
# On the button while the clear runs.
history-clearing = Rensar…
# The name of the menu of time ranges.
history-clear-range-label = Tidsintervall
history-clear-cancel = Avbryt

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Senaste timmen
history-clear-range-two-hours = Senaste två timmarna
history-clear-range-four-hours = Senaste fyra timmarna
history-clear-range-today = Sedan { $time }
history-clear-range-everything = Allt

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Surf- och nedladdningshistorik
history-clear-history-note = { -brand-short-name } glömmer webbplatserna du har besökt och filerna du har laddat ner.
history-clear-cookies = Kakor och webbplatsdata
history-clear-cookies-note = Du loggas ut från webbplatser, och dina varukorgar töms.
history-clear-cache = Tillfälligt cachade filer och sidor
history-clear-cache-note = { -brand-short-name } tar bort de sparade kopior av sidor och filer som får webbplatser att laddas snabbare.
history-clear-forms = Sparad formulärinfo
history-clear-forms-note = { -brand-short-name } glömmer namn, e-postadresser och allt annat som du har skrivit i formulär.
history-clear-site-settings = Webbplatsinställningar
history-clear-site-settings-note = { -brand-short-name } återställer behörigheterna och inställningarna som du har ändrat för webbplatser till standardvalen.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } återställer behörigheterna och zoomen som du har ändrat för webbplatser under det här tidsintervallet till standardvalen. Dina övriga webbplatsinställningar finns kvar om du inte väljer Allt.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Vems historik
history-clear-scope-device = Den här enhetens historik
history-clear-scope-all = Alla enheters historik
history-clear-scope-note = En del historik kan finnas kvar på dina andra enheter.
history-clear-everything-warning = { -brand-short-name } rensar allt som du har markerat, och rensningen kan inte ångras.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Meddelanden
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Den här enheten synkroniserar inte med din andra enhet
notices-pairing-refused = Koden från din andra enhet fungerade inte.
notices-pairing-stopped = { -brand-short-name } har slutat leta efter koden från din andra enhet.
notices-pairing-enter-code = Ange koden igen
notices-pairing-dismiss = Inte nu
notices-search-title = Din sökmotor har ändrats
notices-search-engine-removed = { $oldEngine } finns inte längre i { -brand-short-name }. Du söker nu med { $newEngine }.
notices-search-settings-reset = { -brand-short-name } kunde inte läsa dina sökinställningar. Du söker nu med { $newEngine }.
notices-search-settings = Sökinställningar
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Stäng den andra kopian av { -brand-short-name } för att slutföra uppdateringen.
notices-update-other-copy-restart = Uppdatera och starta om ändå
notices-update-other-copy-dismiss = Inte nu
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Fäst i verktygsfält

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Historik
sidebar-markup-notes = Markup-anteckningar
sidebar-close = Stäng sidofält
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Ändra sidofältets storlek

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Ångra
# The button that closes the message.
undo-dismiss = Stäng
