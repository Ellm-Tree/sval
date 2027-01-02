# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Új lap
panel-new-group-button = Új csoport
panel-favorites-button = Kedvencek
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Kedvencek kezelése…
panel-feedback-button = Visszajelzés küldése
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Sáv átméretezése
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Lapok itt: { $name }
panel-tree-label-no-workspace = Lapok

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Névtelen Workspace
panel-untitled-group = Névtelen csoport
# The name of a tab that shows a blank page.
panel-new-tab-name = Új lap

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Még nincs Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Elszigetelt
panel-switcher-label = Jelenlegi Workspace: { $name }
panel-switcher-label-agent = Jelenlegi Workspace: { $name }, irányítja: { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Elszigetelt: az itteni webhelyek nem látják a többi Workspace bejelentkezéseit
# A Workspace an AI app's agent works in.
panel-workspace-agent = Ügynök-Workspace
panel-workspace-elsewhere = Ezt a Workspace-t egy másik ablak mutatja
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } lap
       *[other] { $count } lap
    }
panel-workspaces-agents-caption = Ügynök-Workspace-ek
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Eszközök Workspace-ei
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = éppen most
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Új Workspace…
panel-workspace-open-in-new-window = Megnyitás új ablakban
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } vagy { $click }
panel-workspace-stop-agent = Ügynök leállítása
panel-workspace-resume-agent = Ügynök folytatása
panel-workspace-permissions = Engedélyek…
panel-workspace-agent-permissions = { $agent } engedélyei…
panel-workspace-edit = Szerkesztés…
panel-workspace-isolate = Workspace elszigetelése…
panel-workspace-share = Workspace elszigetelésének megszüntetése…
panel-workspace-delete = Workspace törlése…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace-ek
# The heading over the strip.
panel-strip-heading = Workspace-ek
panel-strip-new-workspace = Új Workspace…
panel-strip-show = Workspace-sor megjelenítése
panel-strip-hide = Workspace-sor elrejtése
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspace
    }
panel-strip-names-all = Minden Workspace nevének megjelenítése
panel-strip-names-none = Workspace-nevek elrejtése
# A submenu that holds the two entries below.
panel-strip-names-show = Workspace-nevek megjelenítése
panel-strip-names-show-all = Minden Workspace-en
panel-strip-names-show-current = A jelenlegi Workspace-en

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Frissítés
panel-row-show-hidden = Rejtett elemek megjelenítése
panel-row-open-feed-site = Webhely megnyitása
panel-row-back-to-item = Ugrás az eredeti oldalra
panel-row-open-in-new-tab = Megnyitás új lapon
panel-row-mark-unread = Megjelölés olvasatlanként
panel-row-add-tab = Új lap
panel-row-add-group = Új csoport
panel-row-rename = Átnevezés
# Removes the name the user gave a tab.
panel-row-clear-label = Név eltávolítása
panel-row-edit = Szerkesztés…
panel-row-duplicate = Megkettőzés
panel-row-copy-markdown-link = Markdown-hivatkozás másolása
panel-row-copy-clean-address = Tiszta cím másolása
panel-row-pin = Rögzítés
panel-row-pin-here = Rögzítés ebbe a Workspace-be
panel-row-favorite-add = Hozzáadás a Kedvencekhez
panel-row-favorite-remove = Eltávolítás a Kedvencek közül
panel-row-move-group-to-favorites = Csoport áthelyezése a Kedvencekbe
panel-row-move-before = Mozgatás felfelé
panel-row-move-after = Mozgatás lefelé
# A submenu that lists groups.
panel-row-move-to-group = Áthelyezés csoportba
# In the Move to Group submenu: out of every group.
panel-row-no-group = Nincs csoport
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Új csoport…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = ebben: { $name }
panel-row-group-selection = Új csoport a kijelölésből
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Áthelyezés Workspace-be
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Áthelyezés Peekbe
panel-row-create-split = Split létrehozása…
# A submenu that lists splits.
panel-row-add-to-split = Hozzáadás Splithez
panel-row-add-tab-to-split = Lap hozzáadása a Splithez…
# Takes a split apart into tabs.
panel-row-separate = Szétválasztás
panel-row-move-pane-left = Panel áthelyezése balra
panel-row-move-pane-right = Panel áthelyezése jobbra
panel-row-rename-split = Split átnevezése…
panel-row-unload = Elaltatás
panel-row-keep-loaded = Ébren tartás
panel-row-never-archive = Soha ne archiválja
panel-row-isolate-tab = Lap elszigetelése…
panel-row-share-tab = Lap elszigetelésének megszüntetése…
panel-row-archive-tab = Lap archiválása
panel-row-archive-split = Split archiválása
panel-row-archive-tabs = Lapok archiválása
panel-row-close = Bezárás
# Closes every page of a split.
panel-row-close-all = Összes bezárása
# Closes both pages of a split of two.
panel-row-close-both = Mindkettő bezárása
panel-row-reopen-tab = Legutóbb bezárt lap újranyitása
panel-row-delete-group = Csoport törlése…
panel-row-delete-workspace = Workspace törlése…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Lap megkettőzése
panel-tab-menu-rename = Lap átnevezése…
panel-tab-menu-clear-label = Lap nevének eltávolítása
panel-tab-menu-pin = Lap rögzítése
panel-tab-menu-move-pin-to-favorites = Rögzített lap áthelyezése a Kedvencekbe
panel-tab-menu-unpin = Rögzítés feloldása
panel-tab-menu-pin-here = Lap rögzítése ebbe a Workspace-be
panel-tab-menu-move-before = Lap mozgatása felfelé
panel-tab-menu-move-after = Lap mozgatása lefelé
panel-tab-menu-unload = Lap elaltatása
panel-tab-menu-keep-loaded = Lap ébren tartása

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Frissítés
panel-row-back-to-item-tooltip = Ugrás az eredeti oldalra
panel-row-new-tab-tooltip = Új lap
panel-row-close-tab-tooltip = Lap bezárása ({ $shortcut })
panel-row-isolated-tooltip = Elszigetelt: az ezen a lapon lévő webhelyek nem látják a többi bejelentkezését
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Ezen az eszközön nem nyitható meg
panel-row-described-not-loaded = nincs betöltve
panel-row-described-isolated = elszigetelt
panel-row-described-unread = olvasatlan
panel-row-described-you-control = ezt a Workspace-t Ön irányítja
panel-row-described-agent-controls = irányítja: { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = csoport
panel-row-described-unread-count = { $count } olvasatlan
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } lap
       *[other] { $count } lap
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = csak a kijelölt lap látszik
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split nézet: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Válasszon oldalt
panel-split-pane-choose-tooltip = Új panel: válasszon oldalt

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Kijelentkezve
panel-feed-offline = Nem lehet csatlakozni
panel-feed-service-error = Szolgáltatási hiba
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = kijelentkezve
panel-feed-offline-described = nem lehet csatlakozni
panel-feed-service-error-described = szolgáltatási hiba
panel-feed-sign-in = Bejelentkezés
panel-feed-try-again = Újrapróbálkozás
panel-feed-updated = Frissítve: { $ago }.
panel-feed-updated-just-now = Frissítve: kevesebb mint egy perce.
panel-feed-site-sign-in = Az elemek megnyitásához jelentkezzen be erre a webhelyre.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Nincs bejegyzés
# Any other feed with no items.
panel-feed-empty = Minden elintézve

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Új csoport
panel-drop-create-split = Split létrehozása
panel-drop-join-split = Hozzáadás a Splithez
panel-drop-merge-splits = Splitek egyesítése
# The split under the pointer is full.
panel-drop-split-full = Legfeljebb { $count } oldal
panel-drag-tab-count =
    { $count ->
        [one] { $count } lap
       *[other] { $count } lap
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Média szüneteltetése
panel-media-play = Média lejátszása
panel-media-mute = Némítás
panel-media-unmute = Visszahangosítás
panel-media-pause-named = Szünet: { $name }
panel-media-play-named = Lejátszás: { $name }
panel-media-mute-named = Némítás: { $name }
panel-media-unmute-named = Visszahangosítás: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = és még { $count }
# The card's name.
panel-media-card-label = Most szól
panel-media-go-to-tab = Ugrás a lapra
panel-media-go-to-tab-named = Ugrás a lapra: { $name }, { $place }
panel-media-in-workspace = Itt: { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Pozíció
panel-media-position-value = { $position } / { $length }
panel-media-picture-in-picture = Megtekintés Kép a képben módban
panel-media-toggle-pause = Szünet
panel-media-toggle-play = Lejátszás
panel-media-previous = Előző szám
panel-media-next = Következő szám
panel-media-stop = Leállítás

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Rögzített lapok
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Engedje el a rögzítéshez
panel-pins-untitled = Névtelen rögzített lap
# The name a new pin folder starts with.
panel-pins-untitled-folder = Névtelen mappa
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } további rögzített lap
       *[other] { $count } további rögzített lap
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Vissza ide: { $name }
panel-pins-back-to-saved-page = Vissza a mentett oldalra
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = elszigetelt
panel-pins-described-isolated = { $description }, elszigetelt
panel-pins-new-folder = Új mappa a rögzített lapoknak…
panel-pins-menu-reset = Vissza a mentett oldalra
panel-pins-menu-save-current = A jelenlegi oldal mentése ebbe a rögzített lapba
panel-pins-menu-rename = Átnevezés…
panel-pins-menu-edit-address = Cím szerkesztése…
panel-pins-menu-duplicate = Megkettőzés
panel-pins-menu-copy-markdown-link = Markdown-hivatkozás másolása
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = A rögzített lap megjelenítése itt
panel-pins-show-folder-in = A mappa megjelenítése itt
panel-pins-show-in-all = Összes kijelölése
panel-pins-show-in-none = Kijelölés megszüntetése
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Áthelyezés mappába
panel-pins-menu-unload = Elaltatás
panel-pins-menu-keep-loaded = Ébren tartás
panel-pins-menu-close-page = Oldal bezárása (a rögzítés megmarad)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Tartalom áthelyezése a sorba
panel-pins-menu-unpin = Rögzítés feloldása
panel-pins-menu-move-to-favorites = Áthelyezés a Kedvencekbe
panel-pins-menu-delete = Törlés
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Mappa létrehozása a rögzített lapoknak
panel-pins-create-folder-name = Név
panel-pins-create-folder-confirm = Létrehozás
# The three below are shown with an Undo button.
panel-pins-deleted = A(z) „{ $name }” rögzített lap törölve
panel-pins-moved-to-favorites = A(z) „{ $name }” áthelyezve a Kedvencekbe
panel-pins-unpinned = A(z) „{ $name }” rögzítése feloldva

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Legutóbbi lapok itt: { $workspace }
panel-tab-switcher-heading-no-workspace = Legutóbbi lapok
panel-tab-switcher-next = Következő
panel-tab-switcher-previous = Előző
panel-tab-switcher-browse = Böngészés
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = { $key } felengedése: váltás
panel-tab-switcher-switch = Váltás
panel-tab-switcher-cancel = Mégse
panel-tab-switcher-close-tab = Lap bezárása
panel-tab-switcher-close-both = Mindkettő bezárása
panel-tab-switcher-close-all = Összes bezárása
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Rögzített lap

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } lap bezárva
       *[other] { $count } lap bezárva
    }
panel-undo-closed-isolated-tab = Egy elszigetelt lap bezárva
panel-undo-closed-typed-page = Egy oldal bezárva, amelybe gépelt
panel-undo-closed-split = Egy Split bezárva
panel-undo-deleted-group = A(z) „{ $name }” csoport törölve
panel-undo-moved-group-to-favorites = A(z) „{ $name }” csoport áthelyezve a Kedvencekbe
panel-undo-pinned-group = A(z) „{ $name }” csoport rögzítve
panel-undo-deleted-workspace = A(z) „{ $name }” Workspace törölve

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Workspace átnevezése
panel-rename-title-group = Csoport átnevezése
panel-rename-tab-title = Lap átnevezése
panel-rename-tab-body = A név nélküli lap az oldala címét mutatja.
panel-rename-split-title = Split átnevezése
panel-rename-split-body = A név nélküli Split az oldalai címét mutatja.
# The label of a name's text field.
panel-name-field = Név
panel-rename-confirm = Átnevezés

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Új Workspace
panel-new-group-title = Új csoport
panel-new-feed-title = Új Satellite Feed
panel-edit-title-workspace = Workspace szerkesztése
panel-edit-title-group = Csoport szerkesztése
panel-edit-title-tab = Lap szerkesztése
panel-edit-feed-title = Satellite Feed szerkesztése
panel-container-create = Létrehozás
panel-container-save = Mentés
panel-container-cancel = Mégse
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = A Workspace elszigetelése
panel-form-isolate-note = Az ebben a Workspace-ben lévő webhelyek saját bejelentkezéseket kapnak, és nem látják a többi Workspace-ben lévő bejelentkezéseit.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Inaktív lapok archiválása
panel-form-emoji = Emodzsi
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Hozzáadás…
panel-form-name-empty = A név nem lehet üres.
panel-edit-agent-color-locked = Az ügynök-Workspace-ek megtartják a saját színüket.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Alapértelmezett ({ $choice })
panel-form-colors-overridden = A(z) { $extension } felülírja ezeket a színeket. Az átlátszóság továbbra is érvényes.
panel-form-color-overridden = A(z) { $extension } felülírja ezt a színt.
panel-form-look-not-saved = Nem sikerült menteni a színt vagy az emodzsit.
panel-form-not-saved = Nem sikerült menteni a változtatásait.
panel-delete-workspace-confirm = Workspace törlése

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Szín
panel-color-default = { -brand-short-name } alapértelmezés
panel-color-custom = Egyéni szín
panel-color-white = Fehér
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, sötét
panel-color-preset-light = { $color }, világos
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Színárnyalat és intenzitás
panel-color-wheel-value = színárnyalat: { $hue }°, intenzitás: { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Színátmenet szöge
panel-color-gradient = Színátmenet
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Kezdő
panel-color-end = Záró
panel-color-start-label = Kezdőszín
panel-color-end-label = Zárószín
panel-color-add-end = Zárószín hozzáadása
panel-color-remove-end = Zárószín eltávolítása
# A slider that makes the color lighter or darker.
panel-color-shade = Tónus
# The Shade slider's value.
panel-color-shade-dark = Sötét { $percent }%
panel-color-shade-light = Világos { $percent }%
panel-color-transparency = Átlátszóság
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Kiindulás az Omarchy-témájából
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Módosítás a Beállításokban

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = A { -brand-short-name } még nem áll készen. A mappa nem változott.
panel-folder-key-not-saved = A { -brand-short-name } nem tudott szinkronizálási kulcsot menteni ezen az eszközön. A szinkronizálási mappa nem változott.
panel-folder-key-found = A { -brand-short-name } megtalálta egy korábbi telepítésből származó szinkronizálási kulcsát. A Workspace-ei újra szinkronizálnak.
panel-folder-not-found = A { -brand-short-name } nem találja a mappát. Ha a mappa egy meghajtón van, csatlakoztassa a meghajtót.
panel-folder-not-reached = A { -brand-short-name } nem éri el a mappát. A { -brand-short-name } szinkronizál, amint a mappa elérhető.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Újrakezdi új szinkronizálási kulccsal?
panel-start-over-body = A { -brand-short-name } új szinkronizálási kulcsot készít ennek az eszköznek. A többi eszköz nem szinkronizál, amíg újra hozzá nem adja mindegyiket. Ha ezen az eszközön még megvan a régi szinkronizálási kulcs, a { -brand-short-name } törli a régi kulcs fájljait a szinkronizálási mappából.
panel-start-over-confirm = Újrakezdés
panel-restore-not-a-key = Ez a szöveg nem mentési kulcs. Ellenőrizze a mentési kulcsot.
panel-restore-no-folder = Először válassza ki a szinkronizálási mappát.
panel-restore-unreachable = A { -brand-short-name } nem éri el a szinkronizálási mappát. Próbálja újra, amint a szinkronizálási mappa elérhető.
panel-restore-mismatch = A mentési kulcs nem egyezik a szinkronizálási mappában lévő Workspace-ekkel.
panel-restore-done = A Workspace-ei helyreálltak, és szinkronizálnak.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Egy ügynök
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Törli a(z) „{ $name }” Workspace-t?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] A Workspace-ben lévő { $count } lap is bezárul.
       *[other] A Workspace-ben lévő { $count } lap is bezárul.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] A Workspace-ben lévő { $count } csoport is bezárul.
       *[other] A Workspace-ben lévő { $count } csoport is bezárul.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Elszigeteli a(z) „{ $name }” Workspace-t?
panel-isolate-workspace-body = A Workspace-ben lévő webhelyek nem fogják látni a többi Workspace-ben lévő bejelentkezéseit. A Workspace minden lapja újratöltődik, és az itt használt webhelyekre újra be kell jelentkeznie.
panel-isolate-workspace-confirm = Workspace elszigetelése
panel-share-workspace-title = Megszünteti a(z) „{ $name }” Workspace elszigetelését?
panel-share-workspace-body = A Workspace lapjai közös bejelentkezéseket fognak használni a többi Workspace-ével. A Workspace minden lapja újratöltődik, a csak itt tárolt bejelentkezések és oldaladatok pedig törlődnek.
panel-share-workspace-confirm = Elszigetelés megszüntetése
panel-isolate-tab-title = Elszigeteli ezt a lapot?
panel-isolate-tab-body = Az elszigetelt lap a Workspace-től elkülönítve tartja a bejelentkezéseket.
panel-isolate-tab-confirm = Elszigetelés
# The name of the three choices below.
panel-isolate-tab-sign-ins = Bejelentkezések itt: { $site }
panel-isolate-tab-sign-ins-move = A(z) { $site } bejelentkezéseinek áthelyezése a lapra
panel-isolate-tab-sign-ins-copy = A(z) { $site } bejelentkezéseinek másolása a lapra
panel-isolate-tab-sign-ins-signed-out = Kezdés kijelentkezve innen: { $site }
panel-share-tab-title = Megszünteti a lap elszigetelését?
panel-share-tab-body = A lap újratöltődik a Workspace bejelentkezéseivel, és a { -brand-short-name } törli a lap saját bejelentkezéseit és oldaladatait.
panel-share-tab-confirm = Elszigetelés megszüntetése

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Áthelyezi ezt a lapot ide: „{ $name }”?
       *[other] Áthelyez { $count } lapot ide: „{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Áthelyezés
       *[other] Lapok áthelyezése
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] A(z) „{ $name }” elszigetelt Workspace, ahol a webhelyek nem látják a többi Workspace-ben lévő bejelentkezéseit. A lap újratöltődik a(z) „{ $name }” Workspace-ben, és lehet, hogy újra be kell jelentkeznie.
       *[other] A(z) „{ $name }” elszigetelt Workspace, ahol a webhelyek nem látják a többi Workspace-ben lévő bejelentkezéseit. A lapok újratöltődnek a(z) „{ $name }” Workspace-ben, és lehet, hogy újra be kell jelentkeznie.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Ez a lap elhagy egy elszigetelt Workspace-t, és a(z) „{ $name }” Workspace-ben az Ön bejelentkezéseivel töltődik újra. Lehet, hogy újra be kell jelentkeznie.
       *[other] A(z) { $count } lap elhagy egy elszigetelt Workspace-t, és a(z) „{ $name }” Workspace-ben az Ön bejelentkezéseivel töltődik újra. Lehet, hogy újra be kell jelentkeznie.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Ez a lap a(z) „{ $name }” Workspace-ben töltődik újra, amelynek külön bejelentkezései vannak. Lehet, hogy újra be kell jelentkeznie.
       *[other] A(z) { $count } lap a(z) „{ $name }” Workspace-ben töltődik újra, amelynek külön bejelentkezései vannak. Lehet, hogy újra be kell jelentkeznie.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Átadja ezt a lapot a(z) { $agent } ügynöknek?
       *[other] Átad { $count } lapot a(z) { $agent } ügynöknek?
    }
panel-hand-over-body =
    { $count ->
        [one] A(z) { $agent } olvashatja a lapot, és műveleteket végezhet rajta.
       *[other] A(z) { $agent } olvashatja a lapokat, és műveleteket végezhet rajtuk.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] A lap megtartja az Ön bejelentkezéseit, így a(z) { $agent } használhatja őket.
       *[other] A lapok megtartják az Ön bejelentkezéseit, így a(z) { $agent } használhatja őket.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] A lap egy külön bejelentkezésekkel rendelkező Workspace-ben töltődik újra, így a(z) { $agent } nem használhatja az Ön bejelentkezéseit.
       *[other] A lapok egy külön bejelentkezésekkel rendelkező Workspace-ben töltődnek újra, így a(z) { $agent } nem használhatja az Ön bejelentkezéseit.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] A lap az Ön bejelentkezéseivel töltődik újra, így a(z) { $agent } használhatja őket.
       *[other] A lapok az Ön bejelentkezéseivel töltődnek újra, így a(z) { $agent } használhatja őket.
    }
panel-hand-over-confirm = Átadás
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] A lapon korábban felkeresett oldalak átadása is
       *[other] A lapokon korábban felkeresett oldalak átadása is
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] A(z) { $agent } olvashat és hozzáadhat Markup-jegyzeteket az oldal webhelyén
       *[other] A(z) { $agent } olvashat és hozzáadhat Markup-jegyzeteket az oldalak webhelyein
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Törli ezt: „{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Megtarthatja vagy bezárhatja a benne lévő lapot.
       *[other] Megtarthatja vagy bezárhatja a benne lévő { $count } lapot.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Lap megtartása
       *[other] Lapok megtartása
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Lap bezárása
       *[other] Lapok bezárása
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Megtarthatja vagy törölheti a benne lévő csoportot.
       *[other] Megtarthatja vagy törölheti a benne lévő { $count } csoportot.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Csoport megtartása
       *[other] Csoportok megtartása
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Csoport törlése
       *[other] Csoportok törlése
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Megtarthatja vagy törölheti a benne lévő { $tabs } lapot és { $groups } csoportot.
               *[other] Megtarthatja vagy törölheti a benne lévő { $tabs } lapot és { $groups } csoportot.
            }
       *[other]
            { $groups ->
                [one] Megtarthatja vagy törölheti a benne lévő { $tabs } lapot és { $groups } csoportot.
               *[other] Megtarthatja vagy törölheti a benne lévő { $tabs } lapot és { $groups } csoportot.
            }
    }
panel-delete-group-keep-all = Összes megtartása
panel-delete-group-delete-all = Összes törlése

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Ez az eszköz szinkronizál a többi eszközével.
panel-pairing-failed =
    { $verb ->
        [Setup] A beállítás nem sikerült: { $reason }
        [Restore] A helyreállítás nem sikerült: { $reason }
       *[Join] A csatlakozás nem sikerült: { $reason }
    }
panel-pairing-reason-folder = A { -brand-short-name } nem éri el a szinkronizálási mappáját.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] A { -brand-short-name }nak hozzáférés kell a Kulcskarikához.
        [win] A { -brand-short-name }nak hozzáférés kell a Windows Hitelesítőadat-kezelőhöz.
       *[other] A { -brand-short-name }nak szüksége van a kulcstartójára.
    }
panel-pairing-reason-key-sealed = A { -brand-short-name } nem tudja feloldani az ezen az eszközön mentett szinkronizálási kulcsot.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = először válasszon szinkronizálási mappát.
panel-pairing-reason-own-unreadable = A { -brand-short-name } nem tudja olvasni az ezen az eszközön lévő Workspace-eket.
panel-pairing-try-again = Újrapróbálkozás
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Hozzáférés engedélyezése
panel-pairing-send-report = Jelentés küldése…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = A szinkronizálási mappájában lévő fájlok túl nagyok a szinkronizáláshoz.
panel-synced-never = Még nem szinkronizált
panel-synced-now = Szinkronizálva éppen most
panel-synced-minutes =
    { $count ->
        [one] Szinkronizálva { $count } perce
       *[other] Szinkronizálva { $count } perce
    }
panel-synced-hours =
    { $count ->
        [one] Szinkronizálva { $count } órája
       *[other] Szinkronizálva { $count } órája
    }
panel-synced-days =
    { $count ->
        [one] Szinkronizálva { $count } napja
       *[other] Szinkronizálva { $count } napja
    }
panel-last-synced-now = Utoljára szinkronizálva éppen most
panel-last-synced-minutes =
    { $count ->
        [one] Utoljára szinkronizálva { $count } perce
       *[other] Utoljára szinkronizálva { $count } perce
    }
panel-last-synced-hours =
    { $count ->
        [one] Utoljára szinkronizálva { $count } órája
       *[other] Utoljára szinkronizálva { $count } órája
    }
panel-last-synced-days =
    { $count ->
        [one] Utoljára szinkronizálva { $count } napja
       *[other] Utoljára szinkronizálva { $count } napja
    }
panel-sync-syncing = Szinkronizálás…
panel-sync-private-window = A privát ablakok lapjai nem mentődnek és nem szinkronizálódnak.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Az automatizált ablakok lapjai nem mentődnek és nem szinkronizálódnak.
# The footer has room for a few words.
panel-sync-footer-stopped = A szinkronizálás leállt
panel-sync-footer-unreachable = A mappa nem érhető el
panel-sync-footer-check-devices = Ellenőrizze az eszközeit
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Bezárás
panel-sync-off-title = A szinkronizálás ki van kapcsolva
panel-sync-stopped-title = A szinkronizálás leállt
panel-sync-joining-title = Várakozás a szinkronizálási kulcsra
panel-sync-folder-missing-title = Nem található: { $name }
panel-sync-folder-missing-title-unnamed = A szinkronizálási mappa nem található
panel-sync-folder-gone-title = A { -brand-short-name } fájljai hiányoznak innen: { $name }
panel-sync-folder-gone-title-unnamed = A { -brand-short-name } fájljai hiányoznak a szinkronizálási mappából
panel-sync-folder-denied-title = Nem lehet hozzáférni a szinkronizálási mappához
panel-sync-folder-sign-in-title = Nem lehet bejelentkezni a szinkronizálási mappába
panel-sync-unpaired-title = Egy másik eszköz használja ezt: { $name }
panel-sync-unpaired-title-unnamed = Egy másik eszköz használja a szinkronizálási mappát
panel-sync-newer-title = Nem lehet szinkronizálni egy másik eszközzel
panel-sync-newer-own-title = Ez az eszköz nem szinkronizálható
panel-sync-clock-ahead-title = A(z) { $device } órája siet
panel-sync-clocks-title = Ellenőrizze az eszközei óráját
panel-sync-key-unreadable-title = A szinkronizáláshoz hozzáférés kell
panel-sync-offline-title = Nem érhető el: { $name }
panel-sync-offline-title-unnamed = A szinkronizálási mappa nem érhető el
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = A { -brand-short-name } szinkronizálási segédprogramja nem válaszol

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = A szinkronizálási beállítások nem módosíthatók, amíg minden nyitott ablak privát
panel-sync-not-ready-title = A szinkronizálási beállítások akkor jelennek meg, amikor a { -brand-short-name } megnyitott egy ablakot
# Shown while a sync folder the user chose is set up.
panel-sync-working = Szinkronizálás beállítása ezzel: { $name }…
panel-sync-no-folder-detail = A Workspace-ei csak ezen az eszközön vannak meg. A szinkronizáláshoz válasszon olyan mappát, amelyet minden eszköze elér.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = A Workspace-ei ezen az eszközön maradnak. A { -brand-short-name } újra szinkronizál, amint a(z) { $name } mappa elérhető.
# This device has never synced with the folder.
panel-sync-offline-never-detail = A Workspace-ei ezen az eszközön maradnak. A { -brand-short-name } szinkronizál, amint a(z) { $name } mappa elérhető.
panel-sync-helper-detail = A Workspace-ei ezen az eszközön maradnak, amíg a { -brand-short-name } tovább próbálkozik.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Csatlakoztassa a meghajtót, amelyen a(z) { $name } mappa található, vagy válassza a Módosítás… gombot, és válassza ki a(z) { $name } mappát az új helyén.
panel-sync-folder-gone-detail = Ha áthelyezte a(z) { $name } mappát, válassza ki az új helyén. Különben állítsa be újra a(z) { $name } mappát.
panel-sync-folder-denied-page-title = A { -brand-short-name } nem tudja megnyitni ezt: { $name }
panel-sync-folder-denied-detail = A { -brand-short-name }nak engedély kell a(z) { $name } mappa olvasásához és írásához.
panel-sync-sign-in-cloud-title = Jelentkezzen be újra ide: { $service }
panel-sync-sign-in-cloud-detail = A(z) { $service } már nem fogadja el a { -brand-short-name } bejelentkezését. Ez az eszköz nem tud szinkronizálni, amíg újra be nem jelentkezik ide: { $service }.
panel-sync-sign-in-server-title = A(z) { $server } kiszolgáló nem fogadta el a bejelentkezést
panel-sync-sign-in-server-detail = Ellenőrizze a(z) { $server } kiszolgálóhoz tartozó felhasználónevet és jelszót.
panel-sync-too-large-detail = A(z) { $name } mappában lévő fájlok túl nagyok a szinkronizáláshoz. Válasszon másik mappát.
panel-sync-key-gone-title = A szinkronizálás ezen az eszközön ki van kapcsolva
panel-sync-key-gone-detail = Ezen az eszközön nincs szinkronizálási kulcs a(z) { $name } mappában lévő Workspace-ekhez. A Workspace-ei biztonságban vannak ezen az eszközön.
panel-sync-key-sealed-title = A { -brand-short-name } nem tudja feloldani az ezen az eszközön mentett szinkronizálási kulcsot
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] A Kulcskarika azon eleme, amely megnyitja, amit a { -brand-short-name } ezen az eszközön mentett, hiányzik, vagy a { -brand-short-name } egy másik példányához tartozik, ezért a szinkronizálás ezen az eszközön ki van kapcsolva.
        [win] A Windows Hitelesítőadat-kezelő azon eleme, amely megnyitja, amit a { -brand-short-name } ezen az eszközön mentett, hiányzik, vagy a { -brand-short-name } egy másik példányához tartozik, ezért a szinkronizálás ezen az eszközön ki van kapcsolva.
       *[other] A kulcstartó azon eleme, amely megnyitja, amit a { -brand-short-name } ezen az eszközön mentett, hiányzik, vagy a { -brand-short-name } egy másik példányához tartozik, ezért a szinkronizálás ezen az eszközön ki van kapcsolva.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] A szinkronizáláshoz hozzáférés kell a Kulcskarikához
        [win] A szinkronizáláshoz hozzáférés kell a Hitelesítőadat-kezelőhöz
       *[other] A szinkronizáláshoz kell a kulcstartó
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Amikor a macOS rákérdez, válassza a Mindig engedélyezés gombot.
        [win] Próbálja újra, vagy indítsa újra ezt az eszközt.
       *[other] Oldja fel a kulcstartót, amikor a rendszer kéri.
    }
panel-sync-joining-detail = Ennek az eszköznek szüksége van a(z) { $name } mappa szinkronizálási kulcsára.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = A másik eszköznek más a szinkronizálási kulcsa. A másik eszközön nyissa meg a Beállítások › Szinkronizálás és eszközök › Eszköz hozzáadása lehetőséget. Utána adja meg a kódot ezen az eszközön.
panel-sync-newer-device-detail = A(z) { $device } eszközön a { -brand-short-name } újabb verziója fut, ezért ez az eszköz nem tud szinkronizálni a(z) { $device } eszközzel. Frissítse a { -brand-short-name }t ezen az eszközön.
panel-sync-newer-devices-detail = Ezeken az eszközökön a { -brand-short-name } újabb verziója fut: { $devices }. Ez az eszköz ezért nem tud az újabb verzióval szinkronizálni. Frissítse a { -brand-short-name }t ezen az eszközön.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Egy másik eszközön a { -brand-short-name } újabb verziója fut, ezért ez az eszköz nem tud az újabb verzióval szinkronizálni. Frissítse a { -brand-short-name }t ezen az eszközön.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Az ezen az eszközön lévő Workspace-eket egy újabb { -brand-short-name } mentette. A szinkronizálás folytatásához frissítse a { -brand-short-name }t ezen az eszközön.
panel-sync-clock-ahead-detail = Állítsa be a pontos időt a(z) { $device } eszközön.
panel-sync-clocks-detail = Ellenőrizze minden eszközén, hogy az óra a pontos időt mutatja-e.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Részletek megjelenítése
panel-sync-now = Szinkronizálás most
panel-sync-try-again = Újrapróbálkozás
panel-sync-enter-code = Kód megadása…
panel-sync-restore = Helyreállítás biztonsági mentésből…
panel-sync-choose-folder = Mappa kiválasztása…
panel-sync-choose-another = Másik mappa választása…
panel-sync-set-up-again = Mappa újbóli beállítása
panel-sync-sign-in-cloud-action = Bejelentkezés ide: { $service }…
panel-sync-edit-connection = Kapcsolat szerkesztése…
panel-sync-start-over = Újrakezdés új szinkronizálási kulccsal…
panel-sync-dismiss = Bezárás
panel-sync-check-updates = Frissítések keresése…
panel-sync-stop-label = Szinkronizálás leállítása
panel-sync-stop-title = Leállítja a szinkronizálást ezzel: { $name }?
panel-sync-stop-body = A Workspace-ei ezen az eszközön maradnak. Ez az eszköz nem szinkronizál, amíg újra ki nem választ egy szinkronizálási mappát.
panel-sync-stop-body-server = A Workspace-ei ezen az eszközön maradnak. Ez az eszköz nem szinkronizál, amíg újra ki nem választ egy szinkronizálási mappát. A { -brand-short-name } a(z) { $server } kiszolgáló bejelentkezését is elfelejti.
panel-sync-stop-body-cloud = A Workspace-ei ezen az eszközön maradnak. Ez az eszköz nem szinkronizál, amíg újra ki nem választ egy szinkronizálási mappát. A { -brand-short-name } a(z) { $service } bejelentkezést is elfelejti.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = A lemeze megtelt.
panel-local-cause-denied = A { -brand-short-name }nak nincs engedélye a profiljába menteni.
panel-local-cause-disk = Hiba van a lemezével.
