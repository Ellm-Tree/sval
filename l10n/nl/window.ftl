# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nieuw Peek-venster
menubar-launcher = Launcher…
menubar-restore-backup = Workspaces herstellen uit reservekopie…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Zero-G inschakelen
menubar-exit-zero-g = Zero-G uitschakelen
menubar-card = Uw { -brand-short-name }-kaart
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = k
menubar-new-workspace = Nieuwe Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Workspace-paneel verbergen
menubar-show-panel = Workspace-paneel tonen
menubar-previous-workspace = Vorige Workspace
menubar-next-workspace = Volgende Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favorieten
menubar-favorites-accesskey = F
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Toevoegen aan Favorieten
menubar-remove-from-favorites = Verwijderen uit Favorieten
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archief
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Tabblad
menubar-tab-accesskey = T
menubar-reopen-last-closed-tab = Laatst gesloten tabblad opnieuw openen
menubar-copy-address = Adres kopiëren
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Opgeschoond adres kopiëren
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Markup starten
menubar-exit-markup = Markup afsluiten
menubar-take-screenshot = Schermafbeelding maken
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Extensies
menubar-extensions-accesskey = E
menubar-battery-saver = Batterijbesparing
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Documentatie van { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Feedback verzenden…
menubar-reddit = { -brand-short-name } op Reddit
menubar-bluesky = { -brand-short-name } op Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Meer menu’s

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Werkbalk
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Vastgemaakte extensies
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Workspaces tonen of verbergen
# The mark a private window shows.
toolbar-private-badge = Privé
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Apparaten
toolbar-media = Video en audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Website-instellingen
toolbar-translate = Vertalen
toolbar-reader-view = Lezerweergave
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Lezerweergave openen
toolbar-reader-view-close = Lezerweergave sluiten
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favoriet
toolbar-favorite-add = Toevoegen aan Favorieten
toolbar-favorite-remove = Verwijderen uit Favorieten
toolbar-split-view = Split-weergave
toolbar-battery-saver = Batterijbesparing
toolbar-history = Geschiedenis
toolbar-downloads = Downloads
toolbar-notices = Meldingen
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Meer hulpmiddelen

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Venster
toolbar-set-navigation = Navigatie
toolbar-set-private-window = Privévenster
toolbar-set-privacy = Privacy en beveiliging
toolbar-set-address = Adres
toolbar-set-site-controls = Websitebediening
toolbar-set-page = Pagina
toolbar-set-more-tools = Meer hulpmiddelen
toolbar-set-battery-saver = Batterijbesparing
toolbar-set-extensions = Extensies
toolbar-set-split-view = Split-weergave
toolbar-set-records = Downloads en geschiedenis

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (alleen op websites)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: aan. Klik om JavaScript voor deze website uit te schakelen en te vernieuwen.
       *[off] JavaScript: uit. Klik om JavaScript voor deze website in te schakelen en te vernieuwen.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: aan. Klik om JavaScript voor { $host } uit te schakelen en te vernieuwen.
       *[off] JavaScript: uit. Klik om JavaScript voor { $host } in te schakelen en te vernieuwen.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: aan voor deze website door uw regel. Klik om JavaScript uit te schakelen en te vernieuwen.
       *[off] JavaScript: uit voor deze website door uw regel. Klik om JavaScript in te schakelen en te vernieuwen.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: aan voor { $host } door uw regel. Klik om JavaScript uit te schakelen en te vernieuwen.
       *[off] JavaScript: uit voor { $host } door uw regel. Klik om JavaScript in te schakelen en te vernieuwen.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: aan (kan niet worden gewijzigd in een privévenster)
       *[off] JavaScript: uit (kan niet worden gewijzigd in een privévenster)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: aan voor deze website door uw regel (kan niet worden gewijzigd in een privévenster)
       *[off] JavaScript: uit voor deze website door uw regel (kan niet worden gewijzigd in een privévenster)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: aan voor { $host } door uw regel (kan niet worden gewijzigd in een privévenster)
       *[off] JavaScript: uit voor { $host } door uw regel (kan niet worden gewijzigd in een privévenster)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Workspace-paneel tonen
toolbar-show-panel-named = Workspace-paneel tonen, { $name }
toolbar-devices-in-use = { $devices } in gebruik. Klik om het Workspace-paneel te tonen.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Camera
        [microphone] Microfoon
        [screen] Scherm
        [xr] VR-headset
       *[serial] Serieel apparaat
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] camera
        [microphone] microfoon
        [screen] scherm
        [xr] VR-headset
       *[serial] serieel apparaat
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace-paneel
shortcuts-group-favorites = Favorieten
shortcuts-group-pins = Pins
shortcuts-group-links = Koppelingen

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Het Workspace-paneel tonen of verbergen
shortcuts-previous-workspace = Vorige Workspace
shortcuts-next-workspace = Volgende Workspace
shortcuts-new-workspace = Nieuwe Workspace
shortcuts-move-between-areas = Wisselen tussen de adresbalk, het Workspace-paneel en de pagina
shortcuts-next-row = Volgende rij
shortcuts-previous-row = Vorige rij
shortcuts-first-row = Eerste rij
shortcuts-last-row = Laatste rij
shortcuts-extend-down = De selectie omlaag uitbreiden
shortcuts-extend-up = De selectie omhoog uitbreiden
shortcuts-toggle-selected = De rij selecteren of deselecteren
shortcuts-clear-selection = De selectie opheffen
shortcuts-go-to-row-by-name = Naar een rij gaan op naam
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Typ de eerste letters van de naam
shortcuts-open-group = Een groep openen
shortcuts-close-group = Een groep sluiten, of naar de groep van de rij gaan
shortcuts-activate-row = Het tabblad tonen, of de groep openen of sluiten
shortcuts-rename = Hernoemen
shortcuts-close-row = Het tabblad sluiten, of de groep verwijderen
shortcuts-move-up = Omhoog verplaatsen
shortcuts-move-down = Omlaag verplaatsen
shortcuts-move-into-group = Naar de groep erboven verplaatsen
shortcuts-move-out-of-group = Uit de groep verplaatsen
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Volgend deelvenster in een Split
shortcuts-previous-pane = Vorig deelvenster in een Split
shortcuts-move-pane-left = Het deelvenster naar links verplaatsen in de Split
shortcuts-move-pane-right = Het deelvenster naar rechts verplaatsen in de Split
shortcuts-row-menu = Het menu van de rij openen
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Het Workspace-paneel breder of smaller maken, op de rand

## Favorites' shortcuts

shortcuts-favorite-menu = Het menu van een favoriet openen, in het Favorietenmenu
shortcuts-move-between-favorites = Wisselen tussen favorieten op de startpagina
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Pijltoetsen
shortcuts-move-favorite-left = Een favoriet naar links verplaatsen op de startpagina
shortcuts-move-favorite-right = Een favoriet naar rechts verplaatsen op de startpagina
shortcuts-add-favorite = De pagina toevoegen aan Favorieten
shortcuts-manage-favorites = Favorieten beheren

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Naar pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Een koppeling openen in een Quick Peek
shortcuts-toggle-history = Geschiedenis tonen of verbergen
shortcuts-show-history = Geschiedenis tonen
shortcuts-full-screen = Volledig scherm
shortcuts-reader-view = Lezerweergave
shortcuts-search-web = Zoeken op het web
shortcuts-split-tab = Het tabblad splitsen, of een deelvenster aan de Split toevoegen
shortcuts-separate-split = De Split scheiden
shortcuts-toggle-markup = Markup starten of afsluiten
shortcuts-copy-clean-address = Het adres van de pagina zonder trackingparameters kopiëren
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } of { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Ongedaan maken
favorites-menu-redo = Opnieuw uitvoeren
favorites-menu-open = Openen
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Openen in
favorites-menu-open-window = Openen in nieuw venster
favorites-menu-open-private = Openen in privévenster
# Opens every favorite in a folder.
favorites-menu-open-all = Alle openen
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Vastmaken
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Verplaatsen naar Favorieten
favorites-menu-pin-here = Vastmaken aan deze Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Tonen in
favorites-menu-rename = Hernoemen
favorites-menu-edit-address = Adres bewerken
favorites-menu-delete = Verwijderen
favorites-menu-cut = Knippen
favorites-menu-copy = Kopiëren
favorites-menu-paste = Plakken
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Verplaatsen naar
favorites-menu-move-up = Omhoog verplaatsen
favorites-menu-move-down = Omlaag verplaatsen
favorites-menu-move-left = Naar links verplaatsen
favorites-menu-move-right = Naar rechts verplaatsen
favorites-menu-sort-by-name = Sorteren op naam
favorites-menu-new-folder = Nieuwe map
favorites-menu-new-separator = Nieuw scheidingsteken
favorites-menu-export = Exporteren…
favorites-menu-manage = Favorieten beheren…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Hernoemen…
favorites-menu-edit-address-dialog = Adres bewerken…
favorites-menu-new-folder-dialog = Nieuwe map…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Alleen op dit apparaat
# The folder that holds every favorite.
favorites-menu-root-folder = Favorieten
favorites-menu-untitled-folder = Naamloze map
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = in { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] { $count } tabblad openen?
       *[other] { $count } tabbladen openen?
    }
favorites-menu-open-tabs-body = Zo veel tegelijk openen kan { -brand-short-name } vertragen.
favorites-menu-open-tabs-warn = Waarschuwen wanneer het openen van meerdere tabbladen { -brand-short-name } kan vertragen
favorites-menu-open-tabs-confirm = Tabbladen openen

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Favoriet hernoemen
favorites-menu-rename-folder-title = Map hernoemen
favorites-menu-rename-pin-title = Pin hernoemen
favorites-menu-rename-pin-folder-title = Pinmap hernoemen
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Naam
favorites-menu-rename-confirm = Hernoemen
favorites-menu-edit-address-title = Adres bewerken
# The label of the field for a favorite's address.
favorites-menu-address-field = Adres
favorites-menu-address-invalid = Dat is geen adres dat { -brand-short-name } kan openen.
favorites-menu-edit-address-confirm = Opslaan
favorites-menu-delete-folder-title = De map ‘{ $name }’ verwijderen?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] De map bevat { $count } favoriet. Met Ongedaan maken in dit menu haalt u de favoriet terug.
       *[other] De map bevat { $count } favorieten. Met Ongedaan maken in dit menu haalt u de favorieten terug.
    }
favorites-menu-delete-folder-confirm = Map verwijderen
favorites-menu-new-folder-title = Nieuwe map
favorites-menu-new-pin-folder-title = Pinmap maken
favorites-menu-new-folder-confirm = Maken

## Manage Favorites

favorites-menu-editor-empty = U hebt nog geen Favorieten toegevoegd.
favorites-menu-editor-no-matches = Geen Favorieten komen overeen met uw zoekopdracht.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nieuwe map
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Openen
favorites-menu-editor-key-rename = Hernoemen
favorites-menu-editor-key-delete = Verwijderen
favorites-menu-editor-key-move = Verplaatsen
favorites-menu-editor-key-undo = Ongedaan maken
favorites-menu-editor-key-close = Sluiten
# The dialog's title.
favorites-menu-editor-title = Favorieten beheren
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Favorieten doorzoeken
    .aria-label = Favorieten doorzoeken
# The button that makes a folder.
favorites-menu-editor-new-folder = Nieuwe map
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Naam
favorites-menu-editor-column-address = Adres
favorites-menu-editor-column-folder = Map
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favorieten
favorites-menu-editor-done = Gereed

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } favoriet verwijderd
       *[other] { $favorites } favorieten verwijderd
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } map verwijderd
       *[other] { $folders } mappen verwijderd
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } scheidingsteken verwijderd
       *[other] { $separators } scheidingstekens verwijderd
    }
favorites-menu-editor-deleted-favorite-folder =
    { $favorites ->
        [one] { $favorites } favoriet
       *[other] { $favorites } favorieten
    } en { $folders ->
        [one] { $folders } map
       *[other] { $folders } mappen
    } verwijderd
favorites-menu-editor-deleted-favorite-separator =
    { $favorites ->
        [one] { $favorites } favoriet
       *[other] { $favorites } favorieten
    } en { $separators ->
        [one] { $separators } scheidingsteken
       *[other] { $separators } scheidingstekens
    } verwijderd
favorites-menu-editor-deleted-folder-separator =
    { $folders ->
        [one] { $folders } map
       *[other] { $folders } mappen
    } en { $separators ->
        [one] { $separators } scheidingsteken
       *[other] { $separators } scheidingstekens
    } verwijderd
favorites-menu-editor-deleted-favorite-folder-separator =
    { $favorites ->
        [one] { $favorites } favoriet
       *[other] { $favorites } favorieten
    }, { $folders ->
        [one] { $folders } map
       *[other] { $folders } mappen
    } en { $separators ->
        [one] { $separators } scheidingsteken
       *[other] { $separators } scheidingstekens
    } verwijderd

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Ingeschakeld op
extensions-menu-enabled-on-site = Ingeschakeld op { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Vastmaken aan de werkbalk
extensions-menu-unpin = Losmaken van de werkbalk
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Vastmaken aan werkbalk
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Vastmaken aan werkbalk in
extensions-menu-select-all = Alles selecteren
extensions-menu-deselect-all = Alles deselecteren
extensions-menu-view-in-sidebar = Bekijken in zijbalk
extensions-menu-manage = Extensie beheren
extensions-menu-disable = Extensie uitschakelen…
extensions-menu-remove = Extensie verwijderen
extensions-menu-disable-title = { $name } uitschakelen?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } verdwijnt uit het extensiemenu en werkt op geen enkele website meer. U kunt { $name } weer inschakelen in Instellingen › Extensies.
extensions-menu-disable-confirm = Uitschakelen

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Kan niets zien of wijzigen op { $site }
extensions-menu-can-one = Kan { $first }
extensions-menu-can-two = Kan { $first } en { $second }
extensions-menu-can-three = Kan { $first }, { $second } en { $third }
extensions-menu-can-four = Kan { $first }, { $second }, { $third } en { $fourth }
extensions-menu-can-pages = pagina’s op { $site } lezen en wijzigen
extensions-menu-can-requests = elke verbinding zien die pagina’s op { $site } maken
extensions-menu-can-block = elke verbinding zien en blokkeren die pagina’s op { $site } maken
extensions-menu-can-cookies = cookies van { $site } lezen en wijzigen
extensions-menu-can-navigation = zien welke pagina’s op { $site } u opent

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Koppeling openen in Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Koppeling openen in Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Koppeling openen in Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Koppeling openen in geïsoleerd tabblad
page-menu-add-link-favorite = Koppeling toevoegen aan Favorieten
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Markup starten
page-menu-exit-markup = Markup afsluiten

## The Reload button's menu

page-menu-reload = Vernieuwen
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Geforceerd vernieuwen
page-menu-clear-cache-reload = Websitebuffer wissen en vernieuwen

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Privé-Peek
peek-tag-tooltip = Deze Peek staat niet in een Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Deze Peek staat niet in een Workspace, en { -brand-short-name } verplaatst de Peek naar Geschiedenis › Gearchiveerde tabbladen als u de Peek { $time } niet gebruikt.
peek-tag-private-tooltip = Deze Privé-Peek sluit wanneer u het privévenster sluit van waaruit u de Peek hebt geopend.
peek-tag-private-tooltip-idle = Deze Privé-Peek sluit wanneer u het privévenster sluit van waaruit u de Peek hebt geopend, of als u de Peek { $time } niet gebruikt.
peek-idle-weeks =
    { $count ->
        [one] { $count } week
       *[other] { $count } weken
    }
peek-idle-days =
    { $count ->
        [one] { $count } dag
       *[other] { $count } dagen
    }
peek-idle-hours =
    { $count ->
        [one] { $count } uur
       *[other] { $count } uur
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minuut
       *[other] { $count } minuten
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
peek-switcher-close = Sluiten
peek-switcher-close-named = { $title } sluiten
peek-switcher-close-all = Alle Peeks sluiten

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace ‘{ $name }’
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Naamloze Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Openen in { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Openen in { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Openen in privévenster
peek-open-private-label = Openen in { $name }
peek-open-private-name = privévenster
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Openen in een andere Workspace
peek-open-new-window = Openen in nieuw venster ({ $click })
peek-open-in-new-window = Openen in { $workspace } in een nieuw venster
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Geïsoleerd: websites hier kunnen geen aanmeldingen uit andere Workspaces zien
peek-isolated-hint = Geïsoleerd. U moet zich mogelijk opnieuw aanmelden.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Deze pagina kan niet worden geopend in { $workspace }
peek-cant-open-body-signed-in = Deze Peek is aangemeld als een andere Workspace, dus de pagina zou opnieuw moeten laden in { $workspace }, en deze pagina kan niet op die manier worden geladen.
peek-cant-open-body-isolated = { $workspace } is geïsoleerd, dus de pagina zou opnieuw moeten laden in { $workspace }, en deze pagina kan niet op die manier worden geladen.
peek-cant-open-body-own-sign-ins = De pagina van deze Peek heeft eigen aanmeldingen, dus de pagina zou opnieuw moeten laden in { $workspace }, en deze pagina kan niet op die manier worden geladen.
peek-cant-open-confirm = OK
peek-reload-title = Openen in { $workspace }?
peek-reload-body-signed-in = Deze Peek is aangemeld als een andere Workspace, dus deze pagina wordt vernieuwd met de aanmeldingen van { $workspace }, en u moet zich mogelijk opnieuw aanmelden. De pagina verliest de teruggeschiedenis en alles wat erin is getypt.
peek-reload-body-isolated = { $workspace } is geïsoleerd, dus deze pagina wordt vernieuwd met de aanmeldingen van { $workspace }, en u moet zich mogelijk opnieuw aanmelden. De pagina verliest de teruggeschiedenis en alles wat erin is getypt.
peek-reload-body-own-sign-ins = De pagina van deze Peek heeft eigen aanmeldingen, dus deze pagina wordt vernieuwd met de aanmeldingen van { $workspace }, en u moet zich mogelijk opnieuw aanmelden. De pagina verliest de teruggeschiedenis en alles wat erin is getypt.
peek-reload-quiet = Mij er niet aan herinneren dat koppelingen in geïsoleerde Workspaces worden vernieuwd
peek-reload-confirm = Openen

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking heeft deze koppeling geopend in { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Instellingen

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Adres kopiëren
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Openen in Split
quick-peek-open-as-tab = Openen als tabblad
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Quick Peek sluiten
quick-peek-close-tooltip = Sluiten ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Van { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Deze pagina naast dit tabblad tonen in een Split
quick-peek-split-join = Deze pagina aan deze Split toevoegen
quick-peek-split-full = Een Split-weergave bevat maximaal { $count } pagina’s, en deze Split is vol
quick-peek-split-pin = U kunt geen Split maken, omdat de pagina van waaruit u deze Quick Peek hebt geopend een pin is

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Geschiedenis doorzoeken
# The button that opens the menu of groupings and orders below.
history-group-by = Groeperen op
# The name of the switch between the four lists below.
history-lists-label = Tonen
history-list-all = Alle
history-list-closed = Gesloten
history-list-archived = Gearchiveerd
# Closed tabs that had text typed into their page.
history-list-drafts = Concepten
# The name of the switch between the two scopes below.
history-scope-label = Tonen uit
history-scope-this-workspace = Deze Workspace
history-scope-all-workspaces = Alle Workspaces
# The list's name.
history-list-label = Geschiedenis
# The panel's page's title.
history-panel-title = Geschiedenis
history-clear-recent = Recente geschiedenis wissen…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Recente geschiedenis wissen

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Datum
history-group-site = Website
history-group-date-site = Datum en website
history-group-none = Geen
history-sort-recent = Meest recent
history-sort-visited = Meest bezocht

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Concept
history-mark-closed = Gesloten
history-mark-archived = Gearchiveerd
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, hersteld
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Verwijderde Workspace

## The list with nothing to show

history-empty-this-workspace = Geen geschiedenis in deze Workspace
history-empty-all = Geen geschiedenis
# Nothing matches the search.
history-empty-matches = Geen overeenkomsten
history-empty-archived = Geen gearchiveerde tabbladen
history-empty-closed = Geen gesloten tabbladen
history-empty-drafts = Geen concepten

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Tabblad opnieuw openen
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Getypte tekst kopiëren
history-menu-copy-address = Adres kopiëren
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Opgeschoond adres kopiëren
history-menu-delete-closed-tab = Gesloten tabblad verwijderen
history-menu-delete-archived-tab = Gearchiveerd tabblad verwijderen
history-menu-delete-page = Pagina verwijderen
history-menu-open-here = Openen in deze Workspace
history-menu-open-there = Openen in { $name }
history-menu-open-peek = Openen in Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Openen in Quick Peek
history-menu-split = Splitsen met dit tabblad
history-menu-create-markup = Markup starten
history-menu-forget-site = Deze website vergeten…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Recente geschiedenis wissen
history-clear-data-title = Navigatiegegevens wissen
history-clear-on-close-title = Wissen wanneer { -brand-short-name } sluit
history-clear-confirm = Wissen
history-clear-on-close-confirm = Wijzigingen opslaan
# On the button while the clear runs.
history-clearing = Wissen…
# The name of the menu of time ranges.
history-clear-range-label = Tijdsperiode
history-clear-cancel = Annuleren

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Laatste uur
history-clear-range-two-hours = Laatste twee uur
history-clear-range-four-hours = Laatste vier uur
history-clear-range-today = Sinds { $time }
history-clear-range-everything = Alles

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Navigatie- en downloadgeschiedenis
history-clear-history-note = { -brand-short-name } vergeet de websites die u hebt bezocht en de bestanden die u hebt gedownload.
history-clear-cookies = Cookies en websitegegevens
history-clear-cookies-note = U wordt afgemeld bij websites, en uw winkelwagens worden geleegd.
history-clear-cache = Tijdelijk gebufferde bestanden en pagina’s
history-clear-cache-note = { -brand-short-name } verwijdert de opgeslagen kopieën van pagina’s en bestanden waarmee websites sneller laden.
history-clear-forms = Opgeslagen formuliergegevens
history-clear-forms-note = { -brand-short-name } vergeet de namen, e-mailadressen en al het andere dat u in formulieren hebt getypt.
history-clear-site-settings = Website-instellingen
history-clear-site-settings-note = { -brand-short-name } zet de toestemmingen en instellingen die u voor websites hebt gewijzigd terug naar de standaardinstellingen.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } zet de toestemmingen en het zoomniveau die u in deze tijdsperiode voor websites hebt gewijzigd terug naar de standaardinstellingen. Uw andere website-instellingen blijven, tenzij u Alles kiest.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Wiens geschiedenis
history-clear-scope-device = De geschiedenis van dit apparaat
history-clear-scope-all = De geschiedenis van alle apparaten
history-clear-scope-note = Een deel van de geschiedenis kan op uw andere apparaten blijven staan.
history-clear-everything-warning = { -brand-short-name } wist alles wat u hebt aangevinkt, en dit kan niet ongedaan worden gemaakt.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Meldingen
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Dit apparaat synchroniseert niet met uw andere apparaat
notices-pairing-refused = De code van uw andere apparaat werkte niet.
notices-pairing-stopped = { -brand-short-name } is gestopt met zoeken naar de code van uw andere apparaat.
notices-pairing-enter-code = Code opnieuw invoeren
notices-pairing-dismiss = Niet nu
notices-search-title = Uw zoekmachine is gewijzigd
notices-search-engine-removed = { $oldEngine } is niet meer beschikbaar in { -brand-short-name }. U zoekt nu met { $newEngine }.
notices-search-settings-reset = { -brand-short-name } kon uw zoekinstellingen niet lezen. U zoekt nu met { $newEngine }.
notices-search-settings = Zoekinstellingen
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Sluit het andere exemplaar van { -brand-short-name } om het bijwerken te voltooien.
notices-update-other-copy-restart = Toch bijwerken en herstarten
notices-update-other-copy-dismiss = Niet nu
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Vastmaken aan werkbalk

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Geschiedenis
sidebar-markup-notes = Markup-notities
sidebar-close = Zijbalk sluiten
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Zijbalkgrootte wijzigen

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Ongedaan maken
# The button that closes the message.
undo-dismiss = Sluiten
