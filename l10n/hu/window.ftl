# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Új Peek ablak
menubar-launcher = Launcher…
menubar-restore-backup = Workspace-ek helyreállítása biztonsági mentésből…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Belépés a Zero-G-be
menubar-exit-zero-g = Kilépés a Zero-G-ből
menubar-card = Az Ön { -brand-short-name }-kártyája
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace-ek
menubar-workspaces-accesskey = W
menubar-new-workspace = Új Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Workspace-sáv elrejtése
menubar-show-panel = Workspace-sáv megjelenítése
menubar-previous-workspace = Előző Workspace
menubar-next-workspace = Következő Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Kedvencek
menubar-favorites-accesskey = K
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Hozzáadás a Kedvencekhez
menubar-remove-from-favorites = Eltávolítás a Kedvencek közül
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archívum
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Lap
menubar-tab-accesskey = L
menubar-reopen-last-closed-tab = Legutóbb bezárt lap újranyitása
menubar-copy-address = Cím másolása
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Tiszta cím másolása
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Markup létrehozása
menubar-exit-markup = Kilépés a Markupból
menubar-take-screenshot = Képernyőkép készítése
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Kiegészítők
menubar-extensions-accesskey = K
menubar-battery-saver = Energiatakarékos mód
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } dokumentáció
menubar-documentation-accesskey = d
menubar-send-feedback = Visszajelzés küldése…
menubar-reddit = { -brand-short-name } a Redditen
menubar-bluesky = { -brand-short-name } a Blueskyon
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = További menük

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Eszköztár
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Rögzített kiegészítők
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace-ek
toolbar-workspaces-tooltip = Workspace-ek megjelenítése vagy elrejtése
# The mark a private window shows.
toolbar-private-badge = Privát
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Eszközök
toolbar-media = Videó és hang
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Webhelybeállítások
toolbar-translate = Fordítás
toolbar-reader-view = Olvasó nézet
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Belépés olvasó nézetbe
toolbar-reader-view-close = Olvasó nézet bezárása
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Kedvenc
toolbar-favorite-add = Hozzáadás a Kedvencekhez
toolbar-favorite-remove = Eltávolítás a Kedvencek közül
toolbar-split-view = Split nézet
toolbar-battery-saver = Energiatakarékos mód
toolbar-history = Előzmények
toolbar-downloads = Letöltések
toolbar-notices = Jelzések
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = További eszközök

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Ablak
toolbar-set-navigation = Navigáció
toolbar-set-private-window = Privát ablak
toolbar-set-privacy = Adatvédelem és biztonság
toolbar-set-address = Cím
toolbar-set-site-controls = Webhelyvezérlők
toolbar-set-page = Oldal
toolbar-set-more-tools = További eszközök
toolbar-set-battery-saver = Energiatakarékos mód
toolbar-set-extensions = Kiegészítők
toolbar-set-split-view = Split nézet
toolbar-set-records = Letöltések és előzmények

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (csak webhelyeken)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: be. Kattintson, hogy ezen a webhelyen kikapcsolja a JavaScriptet, és újratöltse az oldalt.
       *[off] JavaScript: ki. Kattintson, hogy ezen a webhelyen bekapcsolja a JavaScriptet, és újratöltse az oldalt.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: be. Kattintson, hogy kikapcsolja a JavaScriptet itt: { $host }, és újratöltse az oldalt.
       *[off] JavaScript: ki. Kattintson, hogy bekapcsolja a JavaScriptet itt: { $host }, és újratöltse az oldalt.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: az Ön szabálya szerint be van kapcsolva ezen a webhelyen. Kattintson, hogy kikapcsolja a JavaScriptet, és újratöltse az oldalt.
       *[off] JavaScript: az Ön szabálya szerint ki van kapcsolva ezen a webhelyen. Kattintson, hogy bekapcsolja a JavaScriptet, és újratöltse az oldalt.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: az Ön szabálya szerint be van kapcsolva itt: { $host }. Kattintson, hogy kikapcsolja a JavaScriptet, és újratöltse az oldalt.
       *[off] JavaScript: az Ön szabálya szerint ki van kapcsolva itt: { $host }. Kattintson, hogy bekapcsolja a JavaScriptet, és újratöltse az oldalt.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: be (privát ablakban nem módosítható)
       *[off] JavaScript: ki (privát ablakban nem módosítható)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: az Ön szabálya szerint be van kapcsolva ezen a webhelyen (privát ablakban nem módosítható)
       *[off] JavaScript: az Ön szabálya szerint ki van kapcsolva ezen a webhelyen (privát ablakban nem módosítható)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: az Ön szabálya szerint be van kapcsolva itt: { $host } (privát ablakban nem módosítható)
       *[off] JavaScript: az Ön szabálya szerint ki van kapcsolva itt: { $host } (privát ablakban nem módosítható)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Workspace-sáv megjelenítése
toolbar-show-panel-named = Workspace-sáv megjelenítése, { $name }
toolbar-devices-in-use = { $devices } használatban. Kattintson a Workspace-sáv megjelenítéséhez.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Képernyő
        [xr] VR-headset
       *[serial] Soros eszköz
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] kamera
        [microphone] mikrofon
        [screen] képernyő
        [xr] VR-headset
       *[serial] soros eszköz
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace-sáv
shortcuts-group-favorites = Kedvencek
shortcuts-group-pins = Rögzített lapok
shortcuts-group-links = Hivatkozások

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Workspace-sáv megjelenítése vagy elrejtése
shortcuts-previous-workspace = Előző Workspace
shortcuts-next-workspace = Következő Workspace
shortcuts-new-workspace = Új Workspace
shortcuts-move-between-areas = Váltás a címsáv, a Workspace-sáv és az oldal között
shortcuts-next-row = Következő sor
shortcuts-previous-row = Előző sor
shortcuts-first-row = Első sor
shortcuts-last-row = Utolsó sor
shortcuts-extend-down = Kijelölés kiterjesztése lefelé
shortcuts-extend-up = Kijelölés kiterjesztése felfelé
shortcuts-toggle-selected = Sor kijelölése vagy a kijelölés megszüntetése
shortcuts-clear-selection = Kijelölés törlése
shortcuts-go-to-row-by-name = Ugrás egy sorra a neve alapján
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Írja be a név első betűit
shortcuts-open-group = Csoport kinyitása
shortcuts-close-group = Csoport becsukása, vagy ugrás a sor csoportjára
shortcuts-activate-row = Lap megjelenítése, vagy csoport kinyitása és becsukása
shortcuts-rename = Átnevezés
shortcuts-close-row = Lap bezárása vagy csoport törlése
shortcuts-move-up = Mozgatás felfelé
shortcuts-move-down = Mozgatás lefelé
shortcuts-move-into-group = Áthelyezés a fölötte lévő csoportba
shortcuts-move-out-of-group = Kivétel a csoportjából
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Következő panel a Splitben
shortcuts-previous-pane = Előző panel a Splitben
shortcuts-move-pane-left = Panel áthelyezése balra a Splitben
shortcuts-move-pane-right = Panel áthelyezése jobbra a Splitben
shortcuts-row-menu = A sor menüjének megnyitása
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Workspace-sáv szélesítése vagy keskenyítése, a szélén

## Favorites' shortcuts

shortcuts-favorite-menu = Egy kedvenc menüjének megnyitása a Kedvencek menüben
shortcuts-move-between-favorites = Mozgás a kedvencek között a kezdőlapon
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Nyílbillentyűk
shortcuts-move-favorite-left = Kedvenc áthelyezése balra a kezdőlapon
shortcuts-move-favorite-right = Kedvenc áthelyezése jobbra a kezdőlapon
shortcuts-add-favorite = Az oldal hozzáadása a Kedvencekhez
shortcuts-manage-favorites = Kedvencek kezelése

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Ugrás a(z) { $number }. rögzített lapra
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Hivatkozás megnyitása Quick Peekben
shortcuts-toggle-history = Előzmények megjelenítése vagy elrejtése
shortcuts-show-history = Előzmények megjelenítése
shortcuts-full-screen = Teljes képernyő
shortcuts-reader-view = Olvasó nézet
shortcuts-search-web = Keresés a weben
shortcuts-split-tab = A lap felosztása, vagy panel hozzáadása a Splitjéhez
shortcuts-separate-split = Split szétválasztása
shortcuts-toggle-markup = Markup létrehozása vagy kilépés belőle
shortcuts-copy-clean-address = Az oldal címének másolása követési paraméterek nélkül
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } vagy { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Visszavonás
favorites-menu-redo = Újra
favorites-menu-open = Megnyitás
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Megnyitás itt
favorites-menu-open-window = Megnyitás új ablakban
favorites-menu-open-private = Megnyitás privát ablakban
# Opens every favorite in a folder.
favorites-menu-open-all = Összes megnyitása
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Rögzítés
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Áthelyezés a Kedvencekbe
favorites-menu-pin-here = Rögzítés ebbe a Workspace-be
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Megjelenítés itt
favorites-menu-rename = Átnevezés
favorites-menu-edit-address = Cím szerkesztése
favorites-menu-delete = Törlés
favorites-menu-cut = Kivágás
favorites-menu-copy = Másolás
favorites-menu-paste = Beillesztés
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Áthelyezés ide
favorites-menu-move-up = Mozgatás felfelé
favorites-menu-move-down = Mozgatás lefelé
favorites-menu-move-left = Mozgatás balra
favorites-menu-move-right = Mozgatás jobbra
favorites-menu-sort-by-name = Rendezés név szerint
favorites-menu-new-folder = Új mappa
favorites-menu-new-separator = Új elválasztó
favorites-menu-export = Exportálás…
favorites-menu-manage = Kedvencek kezelése…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Átnevezés…
favorites-menu-edit-address-dialog = Cím szerkesztése…
favorites-menu-new-folder-dialog = Új mappa…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Csak ezen az eszközön
# The folder that holds every favorite.
favorites-menu-root-folder = Kedvencek
favorites-menu-untitled-folder = Névtelen mappa
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = ebben: { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Megnyit { $count } lapot?
       *[other] Megnyit { $count } lapot?
    }
favorites-menu-open-tabs-body = Ha ennyit nyit meg egyszerre, az lelassíthatja a { -brand-short-name }t.
favorites-menu-open-tabs-warn = Figyelmeztetés, ha több lap megnyitása lelassíthatja a { -brand-short-name }t
favorites-menu-open-tabs-confirm = Lapok megnyitása

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Kedvenc átnevezése
favorites-menu-rename-folder-title = Mappa átnevezése
favorites-menu-rename-pin-title = Rögzített lap átnevezése
favorites-menu-rename-pin-folder-title = Rögzítettek mappájának átnevezése
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Név
favorites-menu-rename-confirm = Átnevezés
favorites-menu-edit-address-title = Cím szerkesztése
# The label of the field for a favorite's address.
favorites-menu-address-field = Cím
favorites-menu-address-invalid = Ez nem olyan cím, amelyet a { -brand-short-name } meg tud nyitni.
favorites-menu-edit-address-confirm = Mentés
favorites-menu-delete-folder-title = Törli a(z) „{ $name }” mappát?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] A mappában { $count } kedvenc van. A menü Visszavonás parancsa visszahozza a kedvencet.
       *[other] A mappában { $count } kedvenc van. A menü Visszavonás parancsa visszahozza a kedvenceket.
    }
favorites-menu-delete-folder-confirm = Mappa törlése
favorites-menu-new-folder-title = Új mappa
favorites-menu-new-pin-folder-title = Mappa létrehozása a rögzített lapoknak
favorites-menu-new-folder-confirm = Létrehozás

## Manage Favorites

favorites-menu-editor-empty = Még nem adott hozzá kedvenceket.
favorites-menu-editor-no-matches = Egyetlen kedvenc sem felel meg a keresésnek.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Új mappa
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Megnyitás
favorites-menu-editor-key-rename = Átnevezés
favorites-menu-editor-key-delete = Törlés
favorites-menu-editor-key-move = Mozgatás
favorites-menu-editor-key-undo = Visszavonás
favorites-menu-editor-key-close = Bezárás
# The dialog's title.
favorites-menu-editor-title = Kedvencek kezelése
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Keresés a Kedvencekben
    .aria-label = Keresés a Kedvencekben
# The button that makes a folder.
favorites-menu-editor-new-folder = Új mappa
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Név
favorites-menu-editor-column-address = Cím
favorites-menu-editor-column-folder = Mappa
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Kedvencek
favorites-menu-editor-done = Kész

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } kedvenc törölve
       *[other] { $favorites } kedvenc törölve
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } mappa törölve
       *[other] { $folders } mappa törölve
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } elválasztó törölve
       *[other] { $separators } elválasztó törölve
    }
favorites-menu-editor-deleted-favorite-folder =
    { $favorites ->
        [one] { $favorites } kedvenc
       *[other] { $favorites } kedvenc
    } és { $folders ->
        [one] { $folders } mappa
       *[other] { $folders } mappa
    } törölve
favorites-menu-editor-deleted-favorite-separator =
    { $favorites ->
        [one] { $favorites } kedvenc
       *[other] { $favorites } kedvenc
    } és { $separators ->
        [one] { $separators } elválasztó
       *[other] { $separators } elválasztó
    } törölve
favorites-menu-editor-deleted-folder-separator =
    { $folders ->
        [one] { $folders } mappa
       *[other] { $folders } mappa
    } és { $separators ->
        [one] { $separators } elválasztó
       *[other] { $separators } elválasztó
    } törölve
favorites-menu-editor-deleted-favorite-folder-separator =
    { $favorites ->
        [one] { $favorites } kedvenc
       *[other] { $favorites } kedvenc
    }, { $folders ->
        [one] { $folders } mappa
       *[other] { $folders } mappa
    } és { $separators ->
        [one] { $separators } elválasztó
       *[other] { $separators } elválasztó
    } törölve

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Engedélyezve itt:
extensions-menu-enabled-on-site = Engedélyezve itt: { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Rögzítés az eszköztárra
extensions-menu-unpin = Feloldás az eszköztárról
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Rögzítés az eszköztárra
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Rögzítés az eszköztárra itt
extensions-menu-select-all = Összes kijelölése
extensions-menu-deselect-all = Kijelölés megszüntetése
extensions-menu-view-in-sidebar = Megtekintés az oldalsávban
extensions-menu-manage = Kiegészítő kezelése
extensions-menu-disable = Kiegészítő letiltása…
extensions-menu-remove = Kiegészítő eltávolítása
extensions-menu-disable-title = Letiltja ezt: { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = A(z) { $name } eltűnik a kiegészítők menüjéből, és egyetlen webhelyen sem fog működni. A(z) { $name } kiegészítőt itt kapcsolhatja vissza: Beállítások › Kiegészítők.
extensions-menu-disable-confirm = Letiltás

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Semmit sem láthat vagy módosíthat itt: { $site }
extensions-menu-can-one = A kiegészítő { $first }
extensions-menu-can-two = A kiegészítő { $first }, valamint { $second }
extensions-menu-can-three = A kiegészítő { $first }, { $second }, valamint { $third }
extensions-menu-can-four = A kiegészítő { $first }, { $second }, { $third }, valamint { $fourth }
extensions-menu-can-pages = olvashatja és módosíthatja a(z) { $site } oldalait
extensions-menu-can-requests = láthatja a(z) { $site } oldalainak minden kapcsolatát
extensions-menu-can-block = láthatja és blokkolhatja a(z) { $site } oldalainak minden kapcsolatát
extensions-menu-can-cookies = olvashatja és módosíthatja a(z) { $site } sütijeit
extensions-menu-can-navigation = láthatja, hogy Ön a(z) { $site } mely oldalait nyitja meg

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Hivatkozás megnyitása Quick Peekben
# A Peek is a small window of its own.
page-menu-open-link-peek = Hivatkozás megnyitása Peekben
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Hivatkozás megnyitása Workspace-ben
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Hivatkozás megnyitása elszigetelt lapon
page-menu-add-link-favorite = Hivatkozás hozzáadása a Kedvencekhez
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Markup létrehozása
page-menu-exit-markup = Kilépés a Markupból

## The Reload button's menu

page-menu-reload = Újratöltés
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Teljes újratöltés
page-menu-clear-cache-reload = A webhely gyorsítótárának törlése és újratöltés

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Privát Peek
peek-tag-tooltip = Ez a Peek nincs Workspace-ben.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Ez a Peek nincs Workspace-ben, és ha { $time } nem használja, a { -brand-short-name } áthelyezi ide: Előzmények › Archivált lapok.
peek-tag-private-tooltip = Ez a privát Peek bezárul, amikor bezárja azt a privát ablakot, amelyből megnyitotta.
peek-tag-private-tooltip-idle = Ez a privát Peek bezárul, amikor bezárja azt a privát ablakot, amelyből megnyitotta, vagy ha { $time } nem használja.
peek-idle-weeks =
    { $count ->
        [one] { $count } hétig
       *[other] { $count } hétig
    }
peek-idle-days =
    { $count ->
        [one] { $count } napig
       *[other] { $count } napig
    }
peek-idle-hours =
    { $count ->
        [one] { $count } óráig
       *[other] { $count } óráig
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } percig
       *[other] { $count } percig
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peekek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = most
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Bezárás
peek-switcher-close-named = { $title } bezárása
peek-switcher-close-all = Összes Peek bezárása

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = { $name } Workspace
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Névtelen Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Megnyitás itt: { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Megnyitás itt: { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Megnyitás privát ablakban
peek-open-private-label = Megnyitás itt: { $name }
peek-open-private-name = Privát ablak
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Megnyitás másik Workspace-ben
peek-open-new-window = Megnyitás új ablakban ({ $click })
peek-open-in-new-window = Megnyitás új ablakban itt: { $workspace }
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Elszigetelt: az itteni webhelyek nem látják a többi Workspace bejelentkezéseit
peek-isolated-hint = Elszigetelt. Lehet, hogy újra be kell jelentkeznie.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Ez az oldal nem nyitható meg itt: { $workspace }
peek-cant-open-body-signed-in = Ez a Peek egy másik Workspace bejelentkezéseit használja, ezért az oldalt újra be kellene tölteni itt: { $workspace }, ez az oldal pedig így nem tölthető be.
peek-cant-open-body-isolated = A(z) { $workspace } elszigetelt, ezért az oldalt újra be kellene tölteni benne, ez az oldal pedig így nem tölthető be.
peek-cant-open-body-own-sign-ins = Ennek a Peeknek az oldala saját bejelentkezésekkel rendelkezik, ezért az oldalt újra be kellene tölteni itt: { $workspace }, ez az oldal pedig így nem tölthető be.
peek-cant-open-confirm = OK
peek-reload-title = Megnyitja itt: { $workspace }?
peek-reload-body-signed-in = Ez a Peek egy másik Workspace bejelentkezéseit használja, ezért ez az oldal a(z) { $workspace } bejelentkezéseivel töltődik újra, és lehet, hogy újra be kell jelentkeznie. Az oldal elveszíti a visszalépési előzményeit és mindazt, amit beleírt.
peek-reload-body-isolated = A(z) { $workspace } elszigetelt, ezért ez az oldal a(z) { $workspace } bejelentkezéseivel töltődik újra, és lehet, hogy újra be kell jelentkeznie. Az oldal elveszíti a visszalépési előzményeit és mindazt, amit beleírt.
peek-reload-body-own-sign-ins = Ennek a Peeknek az oldala saját bejelentkezésekkel rendelkezik, ezért ez az oldal a(z) { $workspace } bejelentkezéseivel töltődik újra, és lehet, hogy újra be kell jelentkeznie. Az oldal elveszíti a visszalépési előzményeit és mindazt, amit beleírt.
peek-reload-quiet = Ne emlékeztessen arra, hogy a hivatkozások újratöltődnek az elszigetelt Workspace-ekben
peek-reload-confirm = Megnyitás

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = A Link Docking itt nyitotta meg ezt a hivatkozást: { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Beállítások

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Cím másolása
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Megnyitás Splitben
quick-peek-open-as-tab = Megnyitás lapként
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Quick Peek bezárása
quick-peek-close-tooltip = Bezárás ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Innen: { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Az oldal megjelenítése a lap mellett, Splitben
quick-peek-split-join = Az oldal hozzáadása ehhez a Splithez
quick-peek-split-full = A Split nézetben { $count } oldal fér el, és ez a Split megtelt
quick-peek-split-pin = Nem hozhat létre Splitet, mert az oldal, amelyről ezt a Quick Peeket megnyitotta, rögzített lap

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Keresés az előzményekben
# The button that opens the menu of groupings and orders below.
history-group-by = Csoportosítás
# The name of the switch between the four lists below.
history-lists-label = Megjelenítés
history-list-all = Összes
history-list-closed = Bezárt
history-list-archived = Archivált
# Closed tabs that had text typed into their page.
history-list-drafts = Piszkozatok
# The name of the switch between the two scopes below.
history-scope-label = Megjelenítés innen
history-scope-this-workspace = Ez a Workspace
history-scope-all-workspaces = Minden Workspace
# The list's name.
history-list-label = Előzmények
# The panel's page's title.
history-panel-title = Előzmények
history-clear-recent = Előzmények törlése…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Előzmények törlése

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Dátum
history-group-site = Webhely
history-group-date-site = Dátum és webhely
history-group-none = Nincs
history-sort-recent = Legutóbbi
history-sort-visited = Leglátogatottabb

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Piszkozat
history-mark-closed = Bezárt
history-mark-archived = Archivált
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, visszaállítva
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Törölt Workspace

## The list with nothing to show

history-empty-this-workspace = Ebben a Workspace-ben nincsenek előzmények
history-empty-all = Nincsenek előzmények
# Nothing matches the search.
history-empty-matches = Nincs találat
history-empty-archived = Nincsenek archivált lapok
history-empty-closed = Nincsenek bezárt lapok
history-empty-drafts = Nincsenek piszkozatok

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Lap újranyitása
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Beírt szöveg másolása
history-menu-copy-address = Cím másolása
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Tiszta cím másolása
history-menu-delete-closed-tab = Bezárt lap törlése
history-menu-delete-archived-tab = Archivált lap törlése
history-menu-delete-page = Oldal törlése
history-menu-open-here = Megnyitás ebben a Workspace-ben
history-menu-open-there = Megnyitás itt: { $name }
history-menu-open-peek = Megnyitás Peekben
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Megnyitás Quick Peekben
history-menu-split = Split ezzel a lappal
history-menu-create-markup = Markup létrehozása
history-menu-forget-site = Webhely elfelejtése…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Előzmények törlése
history-clear-data-title = Böngészési adatok törlése
history-clear-on-close-title = Törlés a { -brand-short-name } bezárásakor
history-clear-confirm = Törlés
history-clear-on-close-confirm = Változások mentése
# On the button while the clear runs.
history-clearing = Törlés…
# The name of the menu of time ranges.
history-clear-range-label = Időtartomány
history-clear-cancel = Mégse

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Utolsó óra
history-clear-range-two-hours = Utolsó két óra
history-clear-range-four-hours = Utolsó négy óra
history-clear-range-today = { $time } óta
history-clear-range-everything = Minden

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Böngészési és letöltési előzmények
history-clear-history-note = A { -brand-short-name } elfelejti a felkeresett webhelyeket és a letöltött fájlokat.
history-clear-cookies = Sütik és oldaladatok
history-clear-cookies-note = Kijelentkezik a webhelyekről, és a bevásárlókosarai kiürülnek.
history-clear-cache = Ideiglenesen gyorsítótárazott fájlok és oldalak
history-clear-cache-note = A { -brand-short-name } törli az oldalak és fájlok mentett másolatait, amelyek segítik a webhelyek gyorsabb betöltését.
history-clear-forms = Mentett űrlap-információk
history-clear-forms-note = A { -brand-short-name } elfelejti a neveket, az e-mail-címeket és minden mást, amit űrlapokba írt.
history-clear-site-settings = Oldalbeállítások
history-clear-site-settings-note = A { -brand-short-name } visszaállítja az alapértelmezésre a webhelyeknél módosított engedélyeket és beállításokat.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = A { -brand-short-name } visszaállítja az alapértelmezésre az ebben az időtartományban a webhelyeknél módosított engedélyeket és nagyítást. A többi webhelybeállítása megmarad, hacsak nem a Minden lehetőséget választja.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Kinek az előzményei
history-clear-scope-device = Ennek az eszköznek az előzményei
history-clear-scope-all = Minden eszköz előzményei
history-clear-scope-note = Az előzmények egy része megmaradhat a többi eszközén.
history-clear-everything-warning = A { -brand-short-name } mindent töröl, amit bejelölt, és a törlés nem vonható vissza.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Jelzések
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Ez az eszköz nem szinkronizál a másik eszközével
notices-pairing-refused = A másik eszközéről származó kód nem működött.
notices-pairing-stopped = A { -brand-short-name } abbahagyta a másik eszközéről származó kód keresését.
notices-pairing-enter-code = Kód megadása újra
notices-pairing-dismiss = Most nem
notices-search-title = A keresőszolgáltatása megváltozott
notices-search-engine-removed = A(z) { $oldEngine } már nem érhető el a { -brand-short-name }ban. Mostantól ezzel keres: { $newEngine }.
notices-search-settings-reset = A { -brand-short-name } nem tudta beolvasni a keresési beállításait. Mostantól ezzel keres: { $newEngine }.
notices-search-settings = Keresési beállítások
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = A frissítés befejezéséhez zárja be a { -brand-short-name } másik példányát.
notices-update-other-copy-restart = Frissítés és újraindítás mindenképp
notices-update-other-copy-dismiss = Most nem
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Rögzítés az eszköztárra

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Előzmények
sidebar-markup-notes = Markup-jegyzetek
sidebar-close = Oldalsáv bezárása
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Oldalsáv átméretezése

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Visszavonás
# The button that closes the message.
undo-dismiss = Bezárás
