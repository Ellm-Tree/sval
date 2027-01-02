# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nový panel
panel-new-group-button = Nová skupina
panel-favorites-button = Oblíbené
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Spravovat oblíbené…
panel-feedback-button = Odeslat zpětnou vazbu
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Změnit šířku lišty
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Panely ve Workspacu { $name }
panel-tree-label-no-workspace = Panely

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace bez názvu
panel-untitled-group = Skupina bez názvu
# The name of a tab that shows a blank page.
panel-new-tab-name = Nový panel

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Zatím žádný Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Izolovaný
panel-switcher-label = Aktuální Workspace: { $name }
panel-switcher-label-agent = Aktuální Workspace: { $name }, ovládá ho { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Izolovaný: weby tady nevidí přihlášení z jiných Workspaců
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace agenta
panel-workspace-elsewhere = Tento Workspace zobrazuje jiné okno
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } panel
        [few] { $count } panely
        [many] { $count } panelu
       *[other] { $count } panelů
    }
panel-workspaces-agents-caption = Workspacy agentů
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspacy zařízení
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = právě teď
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Nový Workspace…
panel-workspace-open-in-new-window = Otevřít v novém okně
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } nebo { $click }
panel-workspace-stop-agent = Zastavit agenta
panel-workspace-resume-agent = Nechat agenta pokračovat
panel-workspace-permissions = Oprávnění…
panel-workspace-agent-permissions = Oprávnění agenta { $agent }…
panel-workspace-edit = Upravit…
panel-workspace-isolate = Izolovat Workspace…
panel-workspace-share = Zrušit izolaci Workspacu…
panel-workspace-delete = Smazat Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspacy
# The heading over the strip.
panel-strip-heading = Workspacy
panel-strip-new-workspace = Nový Workspace…
panel-strip-show = Zobrazit řadu Workspaců
panel-strip-hide = Skrýt řadu Workspaců
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
        [few] { $app }, { $count } Workspacy
        [many] { $app }, { $count } Workspacu
       *[other] { $app }, { $count } Workspaců
    }
panel-strip-names-all = Zobrazit název každého Workspacu
panel-strip-names-none = Skrýt názvy Workspaců
# A submenu that holds the two entries below.
panel-strip-names-show = Zobrazit názvy Workspaců
panel-strip-names-show-all = U každého Workspacu
panel-strip-names-show-current = U aktuálního Workspacu

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Obnovit
panel-row-show-hidden = Zobrazit skryté položky
panel-row-open-feed-site = Otevřít web
panel-row-back-to-item = Přejít na původní stránku
panel-row-open-in-new-tab = Otevřít v novém panelu
panel-row-mark-unread = Označit jako nepřečtené
panel-row-add-tab = Nový panel
panel-row-add-group = Nová skupina
panel-row-rename = Přejmenovat
# Removes the name the user gave a tab.
panel-row-clear-label = Odebrat název
panel-row-edit = Upravit…
panel-row-duplicate = Duplikovat
panel-row-copy-markdown-link = Kopírovat odkaz v Markdownu
panel-row-copy-clean-address = Kopírovat čistou adresu
panel-row-pin = Připnout
panel-row-pin-here = Připnout k tomuto Workspacu
panel-row-favorite-add = Přidat do oblíbených
panel-row-favorite-remove = Odebrat z oblíbených
panel-row-move-group-to-favorites = Přesunout skupinu do oblíbených
panel-row-move-before = Posunout výše
panel-row-move-after = Posunout níže
# A submenu that lists groups.
panel-row-move-to-group = Přesunout do skupiny
# In the Move to Group submenu: out of every group.
panel-row-no-group = Bez skupiny
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Nová skupina…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = ve skupině { $name }
panel-row-group-selection = Nová skupina z výběru
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Přesunout do Workspacu
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Přesunout do Peeku
panel-row-create-split = Vytvořit Split…
# A submenu that lists splits.
panel-row-add-to-split = Přidat do Splitu
panel-row-add-tab-to-split = Přidat panel do Splitu…
# Takes a split apart into tabs.
panel-row-separate = Zrušit Split
panel-row-move-pane-left = Posunout podokno doleva
panel-row-move-pane-right = Posunout podokno doprava
panel-row-rename-split = Přejmenovat Split…
panel-row-unload = Uspat
panel-row-keep-loaded = Nechat vzhůru
panel-row-never-archive = Nikdy nearchivovat
panel-row-isolate-tab = Izolovat panel…
panel-row-share-tab = Zrušit izolaci panelu…
panel-row-archive-tab = Archivovat panel
panel-row-archive-split = Archivovat Split
panel-row-archive-tabs = Archivovat panely
panel-row-close = Zavřít
# Closes every page of a split.
panel-row-close-all = Zavřít vše
# Closes both pages of a split of two.
panel-row-close-both = Zavřít oba
panel-row-reopen-tab = Znovu otevřít naposledy zavřený panel
panel-row-delete-group = Smazat skupinu…
panel-row-delete-workspace = Smazat Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplikovat panel
panel-tab-menu-rename = Přejmenovat panel…
panel-tab-menu-clear-label = Odebrat název panelu
panel-tab-menu-pin = Připnout panel
panel-tab-menu-move-pin-to-favorites = Přesunout pin do oblíbených
panel-tab-menu-unpin = Odepnout
panel-tab-menu-pin-here = Připnout panel k tomuto Workspacu
panel-tab-menu-move-before = Posunout panel výše
panel-tab-menu-move-after = Posunout panel níže
panel-tab-menu-unload = Uspat panel
panel-tab-menu-keep-loaded = Nechat panel vzhůru

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Obnovit
panel-row-back-to-item-tooltip = Přejít na původní stránku
panel-row-new-tab-tooltip = Nový panel
panel-row-close-tab-tooltip = Zavřít panel ({ $shortcut })
panel-row-isolated-tooltip = Izolovaný: weby v tomto panelu nevidí vaše ostatní přihlášení
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Na tomto zařízení nelze otevřít
panel-row-described-not-loaded = nenačteno
panel-row-described-isolated = izolovaný
panel-row-described-unread = nepřečteno
panel-row-described-you-control = tento Workspace ovládáte vy
panel-row-described-agent-controls = ovládá { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = skupina
panel-row-described-unread-count = nepřečtených: { $count }
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } panel
        [few] { $count } panely
        [many] { $count } panelu
       *[other] { $count } panelů
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = zobrazuje jen vybraný panel
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Zobrazení Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Vyberte stránku
panel-split-pane-choose-tooltip = Nové podokno: vyberte stránku

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Odhlášeno
panel-feed-offline = Nelze se připojit
panel-feed-service-error = Chyba služby
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = odhlášeno
panel-feed-offline-described = nelze se připojit
panel-feed-service-error-described = chyba služby
panel-feed-sign-in = Přihlásit se
panel-feed-try-again = Zkusit znovu
panel-feed-updated = Aktualizováno { $ago }.
panel-feed-updated-just-now = Aktualizováno před méně než minutou.
panel-feed-site-sign-in = Pro otevření položek se přihlaste k tomuto webu.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Žádné příspěvky
# Any other feed with no items.
panel-feed-empty = Vše vyřízeno

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Nová skupina
panel-drop-create-split = Vytvořit Split
panel-drop-join-split = Přidat do Splitu
panel-drop-merge-splits = Sloučit Splity
# The split under the pointer is full.
panel-drop-split-full = Nejvýše { $count } stránek
panel-drag-tab-count =
    { $count ->
        [one] { $count } panel
        [few] { $count } panely
        [many] { $count } panelu
       *[other] { $count } panelů
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Pozastavit média
panel-media-play = Přehrát média
panel-media-mute = Vypnout zvuk
panel-media-unmute = Zapnout zvuk
panel-media-pause-named = Pozastavit: { $name }
panel-media-play-named = Přehrát: { $name }
panel-media-mute-named = Vypnout zvuk: { $name }
panel-media-unmute-named = Zapnout zvuk: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = a další ({ $count })
# The card's name.
panel-media-card-label = Právě hraje
panel-media-go-to-tab = Přejít na panel
panel-media-go-to-tab-named = Přejít na panel: { $name }, { $place }
panel-media-in-workspace = Ve Workspacu { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Pozice
panel-media-position-value = { $position } z { $length }
panel-media-picture-in-picture = Sledovat v režimu Obraz v obraze
panel-media-toggle-pause = Pozastavit
panel-media-toggle-play = Přehrát
panel-media-previous = Předchozí stopa
panel-media-next = Další stopa
panel-media-stop = Zastavit

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Piny
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Puštěním připnete
panel-pins-untitled = Pin bez názvu
# The name a new pin folder starts with.
panel-pins-untitled-folder = Složka pinů bez názvu
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } další pin
        [few] { $count } další piny
        [many] { $count } dalšího pinu
       *[other] { $count } dalších pinů
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Zpět do { $name }
panel-pins-back-to-saved-page = Zpět na uloženou stránku
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = izolovaný
panel-pins-described-isolated = { $description }, izolovaný
panel-pins-new-folder = Nová složka pinů…
panel-pins-menu-reset = Zpět na uloženou stránku
panel-pins-menu-save-current = Uložit aktuální stránku jako tento pin
panel-pins-menu-rename = Přejmenovat…
panel-pins-menu-edit-address = Upravit adresu…
panel-pins-menu-duplicate = Duplikovat
panel-pins-menu-copy-markdown-link = Kopírovat odkaz v Markdownu
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Zobrazit pin ve
panel-pins-show-folder-in = Zobrazit složku ve
panel-pins-show-in-all = Vybrat vše
panel-pins-show-in-none = Zrušit výběr
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Přesunout do složky pinů
panel-pins-menu-unload = Uspat
panel-pins-menu-keep-loaded = Nechat vzhůru
panel-pins-menu-close-page = Zavřít stránku (pin ponechat)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Přesunout obsah do řady
panel-pins-menu-unpin = Odepnout
panel-pins-menu-move-to-favorites = Přesunout do oblíbených
panel-pins-menu-delete = Smazat
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Vytvořit složku pinů
panel-pins-create-folder-name = Název
panel-pins-create-folder-confirm = Vytvořit
# The three below are shown with an Undo button.
panel-pins-deleted = Pin „{ $name }“ byl smazán
panel-pins-moved-to-favorites = Pin „{ $name }“ byl přesunut do oblíbených
panel-pins-unpinned = Pin „{ $name }“ byl odepnut

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Nedávné panely ve Workspacu { $workspace }
panel-tab-switcher-heading-no-workspace = Nedávné panely
panel-tab-switcher-next = Další
panel-tab-switcher-previous = Předchozí
panel-tab-switcher-browse = Procházet
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Uvolnit { $key } Přepnout
panel-tab-switcher-switch = Přepnout
panel-tab-switcher-cancel = Zrušit
panel-tab-switcher-close-tab = Zavřít panel
panel-tab-switcher-close-both = Zavřít oba
panel-tab-switcher-close-all = Zavřít vše
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Zavřen { $count } panel
        [few] Zavřeny { $count } panely
        [many] Zavřeno { $count } panelu
       *[other] Zavřeno { $count } panelů
    }
panel-undo-closed-isolated-tab = Zavřen izolovaný panel
panel-undo-closed-typed-page = Zavřena stránka, do které jste psali
panel-undo-closed-split = Zavřen Split
panel-undo-deleted-group = Skupina „{ $name }“ byla smazána
panel-undo-moved-group-to-favorites = Skupina „{ $name }“ byla přesunuta do oblíbených
panel-undo-pinned-group = Skupina „{ $name }“ byla připnuta
panel-undo-deleted-workspace = Workspace „{ $name }“ byl smazán

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Přejmenovat Workspace
panel-rename-title-group = Přejmenovat skupinu
panel-rename-tab-title = Přejmenovat panel
panel-rename-tab-body = Panel bez názvu zobrazuje titulek své stránky.
panel-rename-split-title = Přejmenovat Split
panel-rename-split-body = Split bez názvu zobrazuje titulky svých stránek.
# The label of a name's text field.
panel-name-field = Název
panel-rename-confirm = Přejmenovat

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Nový Workspace
panel-new-group-title = Nová skupina
panel-new-feed-title = Nový Satellite Feed
panel-edit-title-workspace = Upravit Workspace
panel-edit-title-group = Upravit skupinu
panel-edit-title-tab = Upravit panel
panel-edit-feed-title = Upravit Satellite Feed
panel-container-create = Vytvořit
panel-container-save = Uložit
panel-container-cancel = Zrušit
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Izolovat tento Workspace
panel-form-isolate-note = Weby v tomto Workspacu dostanou vlastní přihlášení a neuvidí vaše přihlášení z jiných Workspaců.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Archivovat neaktivní panely
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Přidat…
panel-form-name-empty = Název nesmí být prázdný.
panel-edit-agent-color-locked = Workspacy agentů si nechávají vlastní barvu.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Použít výchozí ({ $choice })
panel-form-colors-overridden = Tyto barvy přepisuje rozšíření { $extension }. Průhlednost se použije i tak.
panel-form-color-overridden = Tuto barvu přepisuje rozšíření { $extension }.
panel-form-look-not-saved = Barvu nebo emoji se nepodařilo uložit.
panel-form-not-saved = Vaše změny se nepodařilo uložit.
panel-delete-workspace-confirm = Smazat Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Barva
panel-color-default = Výchozí barva aplikace { -brand-short-name }
panel-color-custom = Vlastní barva
panel-color-white = Bílá
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, tmavá
panel-color-preset-light = { $color }, světlá
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Odstín a sytost
panel-color-wheel-value = odstín { $hue }°, sytost { $intensity } %
# The name of the ring that turns a gradient.
panel-color-angle-label = Úhel přechodu
panel-color-gradient = Přechod
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Začátek
panel-color-end = Konec
panel-color-start-label = Počáteční barva
panel-color-end-label = Koncová barva
panel-color-add-end = Přidat koncovou barvu
panel-color-remove-end = Odebrat koncovou barvu
# A slider that makes the color lighter or darker.
panel-color-shade = Stínování
# The Shade slider's value.
panel-color-shade-dark = Tmavá { $percent } %
panel-color-shade-light = Světlá { $percent } %
panel-color-transparency = Průhlednost
# The Transparency slider's value.
panel-color-transparency-value = { $percent } %
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Vyjít z vašeho motivu Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Změnit v Nastavení

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = Aplikace { -brand-short-name } ještě není připravena. Složka se nezměnila.
panel-folder-key-not-saved = Synchronizační klíč se na toto zařízení nepodařilo uložit. Synchronizační složka se nezměnila.
panel-folder-key-found = Byl nalezen váš synchronizační klíč z dřívější instalace. Vaše Workspacy se znovu synchronizují.
panel-folder-not-found = { -brand-short-name } nemůže složku najít. Pokud je složka na disku, připojte ho.
panel-folder-not-reached = Složka je nedostupná. { -brand-short-name } začne synchronizovat, jakmile bude složka dostupná.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Začít znovu s novým synchronizačním klíčem?
panel-start-over-body = { -brand-short-name } vytvoří pro toto zařízení nový synchronizační klíč. Ostatní zařízení přestanou synchronizovat, dokud každé z nich nepřidáte znovu. Pokud toto zařízení ještě má starý synchronizační klíč, { -brand-short-name } smaže ze synchronizační složky soubory starého klíče.
panel-start-over-confirm = Začít znovu
panel-restore-not-a-key = Tento text není záložní klíč. Zkontrolujte záložní klíč.
panel-restore-no-folder = Nejdřív vyberte synchronizační složku.
panel-restore-unreachable = Synchronizační složka je nedostupná. Zkuste to znovu, až bude dostupná.
panel-restore-mismatch = Záložní klíč neodpovídá Workspacům v synchronizační složce.
panel-restore-done = Vaše Workspacy jsou obnovené a synchronizují se.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Smazat Workspace „{ $name }“?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Zavře se i { $count } panel uvnitř Workspacu.
        [few] Zavřou se i { $count } panely uvnitř Workspacu.
        [many] Zavře se i { $count } panelu uvnitř Workspacu.
       *[other] Zavře se i { $count } panelů uvnitř Workspacu.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Zavře se i { $count } skupina uvnitř Workspacu.
        [few] Zavřou se i { $count } skupiny uvnitř Workspacu.
        [many] Zavře se i { $count } skupiny uvnitř Workspacu.
       *[other] Zavře se i { $count } skupin uvnitř Workspacu.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Izolovat Workspace „{ $name }“?
panel-isolate-workspace-body = Weby ve Workspacu neuvidí vaše přihlášení z jiných Workspaců. Každý panel ve Workspacu se znovu načte a na webech, které tady používáte, se budete muset přihlásit znovu.
panel-isolate-workspace-confirm = Izolovat Workspace
panel-share-workspace-title = Zrušit izolaci Workspacu „{ $name }“?
panel-share-workspace-body = Panely Workspacu budou sdílet přihlášení s vašimi ostatními Workspacy. Každý panel ve Workspacu se znovu načte a přihlášení a data stránek uložená jen tady se smažou.
panel-share-workspace-confirm = Zrušit izolaci
panel-isolate-tab-title = Izolovat tento panel?
panel-isolate-tab-body = Izolovaný panel má přihlášení oddělená od Workspacu.
panel-isolate-tab-confirm = Izolovat
# The name of the three choices below.
panel-isolate-tab-sign-ins = Přihlášení na { $site }
panel-isolate-tab-sign-ins-move = Přesunout přihlášení na { $site } do panelu
panel-isolate-tab-sign-ins-copy = Zkopírovat přihlášení na { $site } do panelu
panel-isolate-tab-sign-ins-signed-out = Začít na { $site } odhlášeně
panel-share-tab-title = Zrušit izolaci tohoto panelu?
panel-share-tab-body = Panel se znovu načte s přihlášeními vašeho Workspacu a { -brand-short-name } smaže vlastní přihlášení a data stránek panelu.
panel-share-tab-confirm = Zrušit izolaci

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Přesunout tento panel do „{ $name }“?
        [few] Přesunout { $count } panely do „{ $name }“?
        [many] Přesunout { $count } panelu do „{ $name }“?
       *[other] Přesunout { $count } panelů do „{ $name }“?
    }
panel-move-across-confirm =
    { $count ->
        [one] Přesunout
        [few] Přesunout panely
        [many] Přesunout panely
       *[other] Přesunout panely
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] „{ $name }“ je izolovaný Workspace, kde weby nevidí přihlášení z vašich ostatních Workspaců. Panel se v „{ $name }“ znovu načte a možná se budete muset přihlásit znovu.
        [few] „{ $name }“ je izolovaný Workspace, kde weby nevidí přihlášení z vašich ostatních Workspaců. Panely se v „{ $name }“ znovu načtou a možná se budete muset přihlásit znovu.
        [many] „{ $name }“ je izolovaný Workspace, kde weby nevidí přihlášení z vašich ostatních Workspaců. Panely se v „{ $name }“ znovu načtou a možná se budete muset přihlásit znovu.
       *[other] „{ $name }“ je izolovaný Workspace, kde weby nevidí přihlášení z vašich ostatních Workspaců. Panely se v „{ $name }“ znovu načtou a možná se budete muset přihlásit znovu.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Tento panel opouští izolovaný Workspace a znovu se načte v „{ $name }“ s vašimi přihlášeními. Možná se budete muset přihlásit znovu.
        [few] { $count } panely opouštějí izolovaný Workspace a znovu se načtou v „{ $name }“ s vašimi přihlášeními. Možná se budete muset přihlásit znovu.
        [many] { $count } panelu opouští izolovaný Workspace a znovu se načte v „{ $name }“ s vašimi přihlášeními. Možná se budete muset přihlásit znovu.
       *[other] { $count } panelů opouští izolovaný Workspace a znovu se načte v „{ $name }“ s vašimi přihlášeními. Možná se budete muset přihlásit znovu.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Tento panel se znovu načte v „{ $name }“, kde jsou oddělená přihlášení. Možná se budete muset přihlásit znovu.
        [few] { $count } panely se znovu načtou v „{ $name }“, kde jsou oddělená přihlášení. Možná se budete muset přihlásit znovu.
        [many] { $count } panelu se znovu načte v „{ $name }“, kde jsou oddělená přihlášení. Možná se budete muset přihlásit znovu.
       *[other] { $count } panelů se znovu načte v „{ $name }“, kde jsou oddělená přihlášení. Možná se budete muset přihlásit znovu.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Předat tento panel agentovi { $agent }?
        [few] Předat { $count } panely agentovi { $agent }?
        [many] Předat { $count } panelu agentovi { $agent }?
       *[other] Předat { $count } panelů agentovi { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } může panel číst a pracovat v něm.
        [few] { $agent } může panely číst a pracovat v nich.
        [many] { $agent } může panely číst a pracovat v nich.
       *[other] { $agent } může panely číst a pracovat v nich.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Panel si ponechá vaše přihlášení, takže je { $agent } může používat.
        [few] Panely si ponechají vaše přihlášení, takže je { $agent } může používat.
        [many] Panely si ponechají vaše přihlášení, takže je { $agent } může používat.
       *[other] Panely si ponechají vaše přihlášení, takže je { $agent } může používat.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Panel se znovu načte ve Workspacu s oddělenými přihlášeními, takže { $agent } nemůže používat ta vaše.
        [few] Panely se znovu načtou ve Workspacu s oddělenými přihlášeními, takže { $agent } nemůže používat ta vaše.
        [many] Panely se znovu načtou ve Workspacu s oddělenými přihlášeními, takže { $agent } nemůže používat ta vaše.
       *[other] Panely se znovu načtou ve Workspacu s oddělenými přihlášeními, takže { $agent } nemůže používat ta vaše.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Panel se znovu načte s vašimi přihlášeními, takže je { $agent } může používat.
        [few] Panely se znovu načtou s vašimi přihlášeními, takže je { $agent } může používat.
        [many] Panely se znovu načtou s vašimi přihlášeními, takže je { $agent } může používat.
       *[other] Panely se znovu načtou s vašimi přihlášeními, takže je { $agent } může používat.
    }
panel-hand-over-confirm = Předat
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Zahrnout stránky, které jste v tomto panelu navštívili dříve
        [few] Zahrnout stránky, které jste v těchto panelech navštívili dříve
        [many] Zahrnout stránky, které jste v těchto panelech navštívili dříve
       *[other] Zahrnout stránky, které jste v těchto panelech navštívili dříve
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Umožnit agentovi { $agent } číst a přidávat poznámky Markupu na webu této stránky
        [few] Umožnit agentovi { $agent } číst a přidávat poznámky Markupu na webech těchto stránek
        [many] Umožnit agentovi { $agent } číst a přidávat poznámky Markupu na webech těchto stránek
       *[other] Umožnit agentovi { $agent } číst a přidávat poznámky Markupu na webech těchto stránek
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Smazat „{ $name }“?
panel-delete-group-body-tabs =
    { $count ->
        [one] Panel uvnitř můžete ponechat, nebo zavřít.
        [few] { $count } panely uvnitř můžete ponechat, nebo zavřít.
        [many] { $count } panelu uvnitř můžete ponechat, nebo zavřít.
       *[other] { $count } panelů uvnitř můžete ponechat, nebo zavřít.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Ponechat panel
        [few] Ponechat panely
        [many] Ponechat panely
       *[other] Ponechat panely
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Zavřít panel
        [few] Zavřít panely
        [many] Zavřít panely
       *[other] Zavřít panely
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Skupinu uvnitř můžete ponechat, nebo smazat.
        [few] { $count } skupiny uvnitř můžete ponechat, nebo smazat.
        [many] { $count } skupiny uvnitř můžete ponechat, nebo smazat.
       *[other] { $count } skupin uvnitř můžete ponechat, nebo smazat.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Ponechat skupinu
        [few] Ponechat skupiny
        [many] Ponechat skupiny
       *[other] Ponechat skupiny
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Smazat skupinu
        [few] Smazat skupiny
        [many] Smazat skupiny
       *[other] Smazat skupiny
    }
panel-delete-group-body-both =
    Skupina obsahuje { $tabs ->
        [one] { $tabs } panel
        [few] { $tabs } panely
        [many] { $tabs } panelu
       *[other] { $tabs } panelů
    } a { $groups ->
        [one] { $groups } skupinu
        [few] { $groups } skupiny
        [many] { $groups } skupiny
       *[other] { $groups } skupin
    }. Můžete je ponechat, nebo smazat.
panel-delete-group-keep-all = Ponechat vše
panel-delete-group-delete-all = Smazat vše

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Toto zařízení se synchronizuje s vašimi ostatními zařízeními.
panel-pairing-failed =
    { $verb ->
        [Setup] Nastavení se nezdařilo: { $reason }
        [Restore] Obnovení se nezdařilo: { $reason }
       *[Join] Připojení se nezdařilo: { $reason }
    }
panel-pairing-reason-folder = Vaše synchronizační složka je nedostupná.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } potřebuje přístup ke Klíčence.
        [win] { -brand-short-name } potřebuje přístup ke Správci pověření systému Windows.
       *[other] { -brand-short-name } potřebuje vaši klíčenku.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } nemůže na tomto zařízení odemknout uložený synchronizační klíč.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = nejdřív vyberte synchronizační složku.
panel-pairing-reason-own-unreadable = { -brand-short-name } nemůže přečíst Workspacy na tomto zařízení.
panel-pairing-try-again = Zkusit znovu
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Povolit přístup
panel-pairing-send-report = Odeslat hlášení…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Soubory ve vaší synchronizační složce jsou na synchronizaci příliš velké.
panel-synced-never = Zatím nesynchronizováno
panel-synced-now = Právě synchronizováno
panel-synced-minutes =
    { $count ->
        [one] Synchronizováno před { $count } minutou
        [few] Synchronizováno před { $count } minutami
        [many] Synchronizováno před { $count } minuty
       *[other] Synchronizováno před { $count } minutami
    }
panel-synced-hours =
    { $count ->
        [one] Synchronizováno před { $count } hodinou
        [few] Synchronizováno před { $count } hodinami
        [many] Synchronizováno před { $count } hodiny
       *[other] Synchronizováno před { $count } hodinami
    }
panel-synced-days =
    { $count ->
        [one] Synchronizováno před { $count } dnem
        [few] Synchronizováno před { $count } dny
        [many] Synchronizováno před { $count } dne
       *[other] Synchronizováno před { $count } dny
    }
panel-last-synced-now = Naposledy synchronizováno právě teď
panel-last-synced-minutes =
    { $count ->
        [one] Naposledy synchronizováno před { $count } minutou
        [few] Naposledy synchronizováno před { $count } minutami
        [many] Naposledy synchronizováno před { $count } minuty
       *[other] Naposledy synchronizováno před { $count } minutami
    }
panel-last-synced-hours =
    { $count ->
        [one] Naposledy synchronizováno před { $count } hodinou
        [few] Naposledy synchronizováno před { $count } hodinami
        [many] Naposledy synchronizováno před { $count } hodiny
       *[other] Naposledy synchronizováno před { $count } hodinami
    }
panel-last-synced-days =
    { $count ->
        [one] Naposledy synchronizováno před { $count } dnem
        [few] Naposledy synchronizováno před { $count } dny
        [many] Naposledy synchronizováno před { $count } dne
       *[other] Naposledy synchronizováno před { $count } dny
    }
panel-sync-syncing = Probíhá synchronizace…
panel-sync-private-window = Panely v anonymních oknech se neukládají ani nesynchronizují.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Panely v automatizovaných oknech se neukládají ani nesynchronizují.
# The footer has room for a few words.
panel-sync-footer-stopped = Synchronizace se zastavila
panel-sync-footer-unreachable = Synchronizační složka je nedostupná
panel-sync-footer-check-devices = Zkontrolujte svá zařízení
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Zavřít
panel-sync-off-title = Synchronizace je vypnutá
panel-sync-stopped-title = Synchronizace se zastavila
panel-sync-joining-title = Čeká se na synchronizační klíč
panel-sync-folder-missing-title = Složku { $name } nelze najít
panel-sync-folder-missing-title-unnamed = Synchronizační složku nelze najít
panel-sync-folder-gone-title = Ve složce { $name } chybí soubory aplikace { -brand-short-name }
panel-sync-folder-gone-title-unnamed = V synchronizační složce chybí soubory aplikace { -brand-short-name }
panel-sync-folder-denied-title = K synchronizační složce není přístup
panel-sync-folder-sign-in-title = K synchronizační složce se nelze přihlásit
panel-sync-unpaired-title = Složku { $name } používá jiné zařízení
panel-sync-unpaired-title-unnamed = Synchronizační složku používá jiné zařízení
panel-sync-newer-title = S jiným zařízením nelze synchronizovat
panel-sync-newer-own-title = Toto zařízení nelze synchronizovat
panel-sync-clock-ahead-title = Hodiny zařízení { $device } jdou napřed
panel-sync-clocks-title = Zkontrolujte hodiny na svých zařízeních
panel-sync-key-unreadable-title = Synchronizace potřebuje přístup
panel-sync-offline-title = Složka { $name } je nedostupná
panel-sync-offline-title-unnamed = Synchronizační složka je nedostupná
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Pomocný program synchronizace aplikace { -brand-short-name } neodpovídá

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Nastavení synchronizace nelze měnit, dokud jsou všechna otevřená okna anonymní
panel-sync-not-ready-title = Nastavení synchronizace se zobrazí, jakmile { -brand-short-name } otevře okno
# Shown while a sync folder the user chose is set up.
panel-sync-working = Nastavování synchronizace se složkou { $name }…
panel-sync-no-folder-detail = Vaše Workspacy jsou jen na tomto zařízení. Pro synchronizaci vyberte složku, ke které má přístup každé zařízení.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Vaše Workspacy zůstávají na tomto zařízení. { -brand-short-name } začne znovu synchronizovat, jakmile bude složka { $name } dostupná.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Vaše Workspacy zůstávají na tomto zařízení. { -brand-short-name } začne synchronizovat, jakmile bude složka { $name } dostupná.
panel-sync-helper-detail = Vaše Workspacy zůstávají na tomto zařízení a { -brand-short-name } to zkouší dál.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Připojte disk, na kterém je složka { $name }, nebo volbou Změnit… vyberte složku { $name } na novém místě.
panel-sync-folder-gone-detail = Pokud jste složku { $name } přesunuli, vyberte ji na novém místě. Jinak složku { $name } nastavte znovu.
panel-sync-folder-denied-page-title = { -brand-short-name } nemůže otevřít složku { $name }
panel-sync-folder-denied-detail = { -brand-short-name } potřebuje oprávnění ke čtení a zápisu do složky { $name }.
panel-sync-sign-in-cloud-title = Přihlaste se znovu ke službě { $service }
panel-sync-sign-in-cloud-detail = Služba { $service } přestala přijímat přihlášení aplikace { -brand-short-name }. Toto zařízení nemůže synchronizovat, dokud se ke službě { $service } nepřihlásíte znovu.
panel-sync-sign-in-server-title = Server { $server } nepřijal přihlášení
panel-sync-sign-in-server-detail = Zkontrolujte uživatelské jméno a heslo pro server { $server }.
panel-sync-too-large-detail = Soubory ve složce { $name } jsou na synchronizaci příliš velké. Vyberte jinou složku.
panel-sync-key-gone-title = Synchronizace je na tomto zařízení vypnutá
panel-sync-key-gone-detail = Toto zařízení nemá synchronizační klíč pro Workspacy ve složce { $name }. Vaše Workspacy jsou na tomto zařízení v bezpečí.
panel-sync-key-sealed-title = { -brand-short-name } nemůže na tomto zařízení odemknout uložený synchronizační klíč
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Položka Klíčenky, která otevírá to, co aplikace { -brand-short-name } na tomto zařízení uložila, chybí nebo patří jiné kopii aplikace { -brand-short-name }, takže je synchronizace na tomto zařízení vypnutá.
        [win] Položka Správce pověření systému Windows, která otevírá to, co aplikace { -brand-short-name } na tomto zařízení uložila, chybí nebo patří jiné kopii aplikace { -brand-short-name }, takže je synchronizace na tomto zařízení vypnutá.
       *[other] Položka klíčenky, která otevírá to, co aplikace { -brand-short-name } na tomto zařízení uložila, chybí nebo patří jiné kopii aplikace { -brand-short-name }, takže je synchronizace na tomto zařízení vypnutá.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Synchronizace potřebuje přístup ke Klíčence
        [win] Synchronizace potřebuje přístup ke Správci pověření
       *[other] Synchronizace potřebuje klíčenku
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Až se macOS zeptá, zvolte Vždy povolit.
        [win] Zkuste to znovu, nebo toto zařízení restartujte.
       *[other] Až budete vyzváni, odemkněte klíčenku.
    }
panel-sync-joining-detail = Toto zařízení potřebuje synchronizační klíč pro složku { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Druhé zařízení má jiný synchronizační klíč. Na druhém zařízení přejděte do Nastavení › Synchronizace a zařízení › Přidat zařízení. Potom zadejte kód na tomto zařízení.
panel-sync-newer-device-detail = Na zařízení { $device } běží novější verze aplikace { -brand-short-name }, takže toto zařízení se se zařízením { $device } nemůže synchronizovat. Aktualizujte { -brand-short-name } na tomto zařízení.
panel-sync-newer-devices-detail = Na zařízeních { $devices } běží novější verze aplikace { -brand-short-name }, takže toto zařízení se s novější verzí nemůže synchronizovat. Aktualizujte { -brand-short-name } na tomto zařízení.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Na jiném zařízení běží novější verze aplikace { -brand-short-name }, takže toto zařízení se s novější verzí nemůže synchronizovat. Aktualizujte { -brand-short-name } na tomto zařízení.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Workspacy na tomto zařízení uložila novější verze aplikace { -brand-short-name }. Aby synchronizace pokračovala, aktualizujte { -brand-short-name } na tomto zařízení.
panel-sync-clock-ahead-detail = Na zařízení { $device } nastavte správný čas.
panel-sync-clocks-detail = Na každém svém zařízení zkontrolujte, že hodiny ukazují správný čas.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Zobrazit podrobnosti
panel-sync-now = Synchronizovat
panel-sync-try-again = Zkusit znovu
panel-sync-enter-code = Zadat kód…
panel-sync-restore = Obnovit ze zálohy…
panel-sync-choose-folder = Vybrat složku…
panel-sync-choose-another = Vybrat jinou složku…
panel-sync-set-up-again = Nastavit složku znovu
panel-sync-sign-in-cloud-action = Přihlásit se ke službě { $service }…
panel-sync-edit-connection = Upravit připojení…
panel-sync-start-over = Začít znovu s novým synchronizačním klíčem…
panel-sync-dismiss = Zavřít
panel-sync-check-updates = Zkontrolovat aktualizace…
panel-sync-stop-label = Ukončit synchronizaci
panel-sync-stop-title = Ukončit synchronizaci se složkou { $name }?
panel-sync-stop-body = Vaše Workspacy zůstanou na tomto zařízení. Toto zařízení přestane synchronizovat, dokud znovu nevyberete synchronizační složku.
panel-sync-stop-body-server = Vaše Workspacy zůstanou na tomto zařízení. Toto zařízení přestane synchronizovat, dokud znovu nevyberete synchronizační složku. { -brand-short-name } také zapomene přihlášení k serveru { $server }.
panel-sync-stop-body-cloud = Vaše Workspacy zůstanou na tomto zařízení. Toto zařízení přestane synchronizovat, dokud znovu nevyberete synchronizační složku. { -brand-short-name } také zapomene přihlášení ke službě { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Váš disk je plný.
panel-local-cause-denied = { -brand-short-name } nemá oprávnění ukládat do svého profilu.
panel-local-cause-disk = Nastal problém s vaším diskem.
