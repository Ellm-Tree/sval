# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Ny flik
panel-new-group-button = Ny grupp
panel-favorites-button = Favoriter
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Hantera Favoriter…
panel-feedback-button = Skicka feedback
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Ändra panelens storlek
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Flikar i { $name }
panel-tree-label-no-workspace = Flikar

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Namnlös Workspace
panel-untitled-group = Namnlös grupp
# The name of a tab that shows a blank page.
panel-new-tab-name = Ny flik

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Ingen Workspace än
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Isolerad
panel-switcher-label = Aktuell Workspace: { $name }
panel-switcher-label-agent = Aktuell Workspace: { $name }, styrs av { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Isolerad: webbplatser här kan inte se inloggningar från andra Workspaces
# A Workspace an AI app's agent works in.
panel-workspace-agent = Agent-Workspace
panel-workspace-elsewhere = Ett annat fönster visar denna Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } flik
       *[other] { $count } flikar
    }
panel-workspaces-agents-caption = Agent-Workspaces
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspaces på enheter
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = alldeles nyss
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Ny Workspace…
panel-workspace-open-in-new-window = Öppna i nytt fönster
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } eller { $click }
panel-workspace-stop-agent = Stoppa agent
panel-workspace-resume-agent = Återuppta agent
panel-workspace-permissions = Behörigheter…
panel-workspace-agent-permissions = Behörigheter för { $agent }…
panel-workspace-edit = Redigera…
panel-workspace-isolate = Isolera Workspace…
panel-workspace-share = Sluta isolera Workspace…
panel-workspace-delete = Ta bort Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = Ny Workspace…
panel-strip-show = Visa remsan
panel-strip-hide = Dölj remsan
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Visa namn på alla Workspaces
panel-strip-names-none = Dölj Workspace-namn
# A submenu that holds the two entries below.
panel-strip-names-show = Visa Workspace-namn
panel-strip-names-show-all = På alla Workspaces
panel-strip-names-show-current = På aktuell Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Uppdatera
panel-row-show-hidden = Visa dolda objekt
panel-row-open-feed-site = Öppna webbplats
panel-row-back-to-item = Gå till ursprunglig sida
panel-row-open-in-new-tab = Öppna i ny flik
panel-row-mark-unread = Markera som oläst
panel-row-add-tab = Ny flik
panel-row-add-group = Ny grupp
panel-row-rename = Byt namn
# Removes the name the user gave a tab.
panel-row-clear-label = Ta bort namn
panel-row-edit = Redigera…
panel-row-duplicate = Duplicera
panel-row-copy-markdown-link = Kopiera Markdown-länk
panel-row-copy-clean-address = Kopiera ren adress
panel-row-pin = Fäst
panel-row-pin-here = Fäst i denna Workspace
panel-row-favorite-add = Lägg till i Favoriter
panel-row-favorite-remove = Ta bort från Favoriter
panel-row-move-group-to-favorites = Flytta grupp till Favoriter
panel-row-move-before = Flytta upp
panel-row-move-after = Flytta ner
# A submenu that lists groups.
panel-row-move-to-group = Flytta till grupp
# In the Move to Group submenu: out of every group.
panel-row-no-group = Ingen grupp
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Ny grupp…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = i { $name }
panel-row-group-selection = Ny grupp med markerade
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Flytta till Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Flytta till Peek
panel-row-create-split = Skapa Split…
# A submenu that lists splits.
panel-row-add-to-split = Lägg till i Split
panel-row-add-tab-to-split = Lägg till flik i Split…
# Takes a split apart into tabs.
panel-row-separate = Dela upp
panel-row-move-pane-left = Flytta ruta åt vänster
panel-row-move-pane-right = Flytta ruta åt höger
panel-row-rename-split = Byt namn på Split…
panel-row-unload = Försätt i viloläge
panel-row-keep-loaded = Håll vaken
panel-row-never-archive = Arkivera aldrig
panel-row-isolate-tab = Isolera flik…
panel-row-share-tab = Sluta isolera flik…
panel-row-archive-tab = Arkivera flik
panel-row-archive-split = Arkivera Split
panel-row-archive-tabs = Arkivera flikar
panel-row-close = Stäng
# Closes every page of a split.
panel-row-close-all = Stäng alla
# Closes both pages of a split of two.
panel-row-close-both = Stäng båda
panel-row-reopen-tab = Återställ senast stängda flik
panel-row-delete-group = Ta bort grupp…
panel-row-delete-workspace = Ta bort Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplicera flik
panel-tab-menu-rename = Byt namn på flik…
panel-tab-menu-clear-label = Ta bort flikens namn
panel-tab-menu-pin = Fäst flik
panel-tab-menu-move-pin-to-favorites = Flytta pin till Favoriter
panel-tab-menu-unpin = Lösgör
panel-tab-menu-pin-here = Fäst flik i denna Workspace
panel-tab-menu-move-before = Flytta flik uppåt
panel-tab-menu-move-after = Flytta flik nedåt
panel-tab-menu-unload = Försätt flik i viloläge
panel-tab-menu-keep-loaded = Håll flik vaken

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Uppdatera
panel-row-back-to-item-tooltip = Gå till ursprunglig sida
panel-row-new-tab-tooltip = Ny flik
panel-row-close-tab-tooltip = Stäng flik ({ $shortcut })
panel-row-isolated-tooltip = Isolerad: webbplatser i den här fliken kan inte se dina andra inloggningar
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Kan inte öppnas på den här enheten
panel-row-described-not-loaded = inte laddad
panel-row-described-isolated = isolerad
panel-row-described-unread = oläst
panel-row-described-you-control = du styr denna Workspace
panel-row-described-agent-controls = styrs av { $agent }
panel-row-described-feed = Satellitflöde
panel-row-described-group = grupp
panel-row-described-unread-count = { $count } olästa
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } flik
       *[other] { $count } flikar
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = visar bara den valda fliken
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split-vy: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Välj en sida
panel-split-pane-choose-tooltip = Ny ruta: välj en sida

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Utloggad
panel-feed-offline = Kan inte ansluta
panel-feed-service-error = Tjänstefel
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = utloggad
panel-feed-offline-described = kan inte ansluta
panel-feed-service-error-described = tjänstefel
panel-feed-sign-in = Logga in
panel-feed-try-again = Försök igen
panel-feed-updated = Uppdaterades { $ago }.
panel-feed-updated-just-now = Uppdaterades för mindre än en minut sedan.
panel-feed-site-sign-in = Logga in på den här webbplatsen för att öppna dess objekt.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Inga inlägg
# Any other feed with no items.
panel-feed-empty = Allt klart

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Ny grupp
panel-drop-create-split = Skapa Split
panel-drop-join-split = Lägg till i Split
panel-drop-merge-splits = Slå ihop Splits
# The split under the pointer is full.
panel-drop-split-full = Högst { $count } sidor
panel-drag-tab-count =
    { $count ->
        [one] { $count } flik
       *[other] { $count } flikar
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Pausa media
panel-media-play = Spela upp media
panel-media-mute = Ljud av
panel-media-unmute = Ljud på
panel-media-pause-named = Pausa { $name }
panel-media-play-named = Spela upp { $name }
panel-media-mute-named = Ljud av för { $name }
panel-media-unmute-named = Ljud på för { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = och { $count } till
# The card's name.
panel-media-card-label = Spelas nu
panel-media-go-to-tab = Gå till flik
panel-media-go-to-tab-named = Gå till flik: { $name }, { $place }
panel-media-in-workspace = I { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Position
panel-media-position-value = { $position } av { $length }
panel-media-picture-in-picture = Titta i bild-i-bild
panel-media-toggle-pause = Pausa
panel-media-toggle-play = Spela upp
panel-media-previous = Föregående spår
panel-media-next = Nästa spår
panel-media-stop = Stoppa

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pins
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Släpp för att fästa
panel-pins-untitled = Namnlös pin
# The name a new pin folder starts with.
panel-pins-untitled-folder = Namnlös pin-mapp
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } pin till
       *[other] { $count } pins till
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Tillbaka till { $name }
panel-pins-back-to-saved-page = Tillbaka till den sparade sidan
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = isolerad
panel-pins-described-isolated = { $description }, isolerad
panel-pins-new-folder = Ny pin-mapp…
panel-pins-menu-reset = Tillbaka till den sparade sidan
panel-pins-menu-save-current = Spara aktuell sida som denna pin
panel-pins-menu-rename = Byt namn…
panel-pins-menu-edit-address = Redigera adress…
panel-pins-menu-duplicate = Duplicera
panel-pins-menu-copy-markdown-link = Kopiera Markdown-länk
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Visa pin i
panel-pins-show-folder-in = Visa mapp i
panel-pins-show-in-all = Markera alla
panel-pins-show-in-none = Avmarkera alla
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Flytta till pin-mapp
panel-pins-menu-unload = Försätt i viloläge
panel-pins-menu-keep-loaded = Håll vaken
panel-pins-menu-close-page = Stäng sida (behåll pin)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Flytta innehållet till raden
panel-pins-menu-unpin = Lösgör
panel-pins-menu-move-to-favorites = Flytta till Favoriter
panel-pins-menu-delete = Ta bort
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Skapa pin-mapp
panel-pins-create-folder-name = Namn
panel-pins-create-folder-confirm = Skapa
# The three below are shown with an Undo button.
panel-pins-deleted = Tog bort ”{ $name }” från pins
panel-pins-moved-to-favorites = Flyttade ”{ $name }” till Favoriter
panel-pins-unpinned = Lösgjorde ”{ $name }”

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Senaste flikar i { $workspace }
panel-tab-switcher-heading-no-workspace = Senaste flikar
panel-tab-switcher-next = Nästa
panel-tab-switcher-previous = Föregående
panel-tab-switcher-browse = Bläddra
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Släpp { $key } Växla
panel-tab-switcher-switch = Växla
panel-tab-switcher-cancel = Avbryt
panel-tab-switcher-close-tab = Stäng flik
panel-tab-switcher-close-both = Stäng båda
panel-tab-switcher-close-all = Stäng alla
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] Stängde { $count } flik
       *[other] Stängde { $count } flikar
    }
panel-undo-closed-isolated-tab = Stängde en isolerad flik
panel-undo-closed-typed-page = Stängde en sida som du hade skrivit på
panel-undo-closed-split = Stängde en Split
panel-undo-deleted-group = Tog bort gruppen ”{ $name }”
panel-undo-moved-group-to-favorites = Flyttade gruppen ”{ $name }” till Favoriter
panel-undo-pinned-group = Fäste gruppen ”{ $name }”
panel-undo-deleted-workspace = Tog bort Workspacen ”{ $name }”

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Byt namn på Workspace
panel-rename-title-group = Byt namn på grupp
panel-rename-tab-title = Byt namn på flik
panel-rename-tab-body = En flik utan namn visar sidans titel.
panel-rename-split-title = Byt namn på Split
panel-rename-split-body = En Split utan namn visar sidornas titlar.
# The label of a name's text field.
panel-name-field = Namn
panel-rename-confirm = Byt namn

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Ny Workspace
panel-new-group-title = Ny grupp
panel-new-feed-title = Nytt Satellitflöde
panel-edit-title-workspace = Redigera Workspace
panel-edit-title-group = Redigera grupp
panel-edit-title-tab = Redigera flik
panel-edit-feed-title = Redigera Satellitflöde
panel-container-create = Skapa
panel-container-save = Spara
panel-container-cancel = Avbryt
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Isolera denna Workspace
panel-form-isolate-note = Webbplatser i denna Workspace får egna inloggningar och kan inte se dina inloggningar från andra Workspaces.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Arkivera inaktiva flikar
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Lägg till…
panel-form-name-empty = Namnet får inte vara tomt.
panel-edit-agent-color-locked = Agent-Workspaces behåller sin egen färg.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Använd standard ({ $choice })
panel-form-colors-overridden = { $extension } åsidosätter de här färgerna. Genomskinligheten gäller fortfarande.
panel-form-color-overridden = { $extension } åsidosätter den här färgen.
panel-form-look-not-saved = Det gick inte att spara färgen eller emojin.
panel-form-not-saved = Det gick inte att spara dina ändringar.
panel-delete-workspace-confirm = Ta bort Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Färg
panel-color-default = Standard i { -brand-short-name }
panel-color-custom = Anpassad färg
panel-color-white = Vit
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, mörk
panel-color-preset-light = { $color }, ljus
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Nyans och intensitet
panel-color-wheel-value = nyans { $hue }°, intensitet { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Toningens vinkel
panel-color-gradient = Toning
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Start
panel-color-end = Slut
panel-color-start-label = Startfärg
panel-color-end-label = Slutfärg
panel-color-add-end = Lägg till slutfärg
panel-color-remove-end = Ta bort slutfärg
# A slider that makes the color lighter or darker.
panel-color-shade = Ljushet
# The Shade slider's value.
panel-color-shade-dark = Mörk { $percent }%
panel-color-shade-light = Ljus { $percent }%
panel-color-transparency = Genomskinlighet
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Utgå från ditt Omarchy-tema
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Ändra i Inställningar

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } är inte redo än. Mappen ändrades inte.
panel-folder-key-not-saved = { -brand-short-name } kunde inte spara en synknyckel på den här enheten. Synkmappen ändrades inte.
panel-folder-key-found = { -brand-short-name } hittade din synknyckel från en tidigare installation. Dina Workspaces synkroniseras igen.
panel-folder-not-found = { -brand-short-name } hittar inte mappen. Om mappen ligger på en extern enhet ansluter du den enheten.
panel-folder-not-reached = { -brand-short-name } kan inte nå mappen. { -brand-short-name } synkroniserar när mappen går att nå.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Börja om med en ny synknyckel?
panel-start-over-body = { -brand-short-name } skapar en ny synknyckel för den här enheten. Andra enheter slutar synkronisera tills du lägger till var och en av dem igen. Om den här enheten fortfarande har den gamla synknyckeln tar { -brand-short-name } bort den gamla synknyckelns filer från synkmappen.
panel-start-over-confirm = Börja om
panel-restore-not-a-key = Texten är ingen reservnyckel. Kontrollera reservnyckeln.
panel-restore-no-folder = Välj synkmappen först.
panel-restore-unreachable = { -brand-short-name } kan inte nå synkmappen. Försök igen när synkmappen går att nå.
panel-restore-mismatch = Reservnyckeln matchar inte de Workspaces som finns i synkmappen.
panel-restore-done = Dina Workspaces är återställda och synkroniseras.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = En agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Ta bort Workspacen ”{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Den { $count } fliken i Workspacen stängs också.
       *[other] De { $count } flikarna i Workspacen stängs också.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Den { $count } gruppen i Workspacen stängs också.
       *[other] De { $count } grupperna i Workspacen stängs också.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Isolera Workspacen ”{ $name }”?
panel-isolate-workspace-body = Webbplatser i Workspacen ser inte dina inloggningar från andra Workspaces. Alla flikar i Workspacen uppdateras, och du behöver logga in igen på de webbplatser du använder här.
panel-isolate-workspace-confirm = Isolera Workspace
panel-share-workspace-title = Sluta isolera Workspacen ”{ $name }”?
panel-share-workspace-body = Workspacens flikar delar inloggningar med dina andra Workspaces. Alla flikar i Workspacen uppdateras, och inloggningar och webbplatsdata som bara finns här tas bort.
panel-share-workspace-confirm = Sluta isolera
panel-isolate-tab-title = Isolera den här fliken?
panel-isolate-tab-body = En isolerad flik håller sina inloggningar skilda från Workspacen.
panel-isolate-tab-confirm = Isolera
# The name of the three choices below.
panel-isolate-tab-sign-ins = Inloggningar på { $site }
panel-isolate-tab-sign-ins-move = Flytta inloggningarna på { $site } till fliken
panel-isolate-tab-sign-ins-copy = Kopiera inloggningarna på { $site } till fliken
panel-isolate-tab-sign-ins-signed-out = Börja utloggad från { $site }
panel-share-tab-title = Sluta isolera den här fliken?
panel-share-tab-body = Fliken uppdateras med Workspacens inloggningar, och { -brand-short-name } tar bort flikens egna inloggningar och webbplatsdata.
panel-share-tab-confirm = Sluta isolera

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Flytta den här fliken till ”{ $name }”?
       *[other] Flytta { $count } flikar till ”{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Flytta
       *[other] Flytta flikar
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] ”{ $name }” är en isolerad Workspace, där webbplatser inte kan se inloggningar från dina andra Workspaces. Fliken uppdateras i ”{ $name }”, och du kan behöva logga in igen.
       *[other] ”{ $name }” är en isolerad Workspace, där webbplatser inte kan se inloggningar från dina andra Workspaces. Flikarna uppdateras i ”{ $name }”, och du kan behöva logga in igen.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Den här fliken lämnar en isolerad Workspace och uppdateras i ”{ $name }” med dina inloggningar, och du kan behöva logga in igen.
       *[other] De { $count } flikarna lämnar en isolerad Workspace och uppdateras i ”{ $name }” med dina inloggningar, och du kan behöva logga in igen.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Den här fliken uppdateras i ”{ $name }”, som har separata inloggningar. Du kan behöva logga in igen.
       *[other] De { $count } flikarna uppdateras i ”{ $name }”, som har separata inloggningar. Du kan behöva logga in igen.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Lämna över den här fliken till { $agent }?
       *[other] Lämna över { $count } flikar till { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } kan läsa fliken och agera i den.
       *[other] { $agent } kan läsa flikarna och agera i dem.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Fliken behåller dina inloggningar, så { $agent } kan använda dem.
       *[other] Flikarna behåller dina inloggningar, så { $agent } kan använda dem.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Fliken uppdateras i en Workspace med separata inloggningar, så { $agent } kan inte använda dina.
       *[other] Flikarna uppdateras i en Workspace med separata inloggningar, så { $agent } kan inte använda dina.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Fliken uppdateras med dina inloggningar, så { $agent } kan använda dem.
       *[other] Flikarna uppdateras med dina inloggningar, så { $agent } kan använda dem.
    }
panel-hand-over-confirm = Lämna över
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Ta med sidorna du besökte tidigare i den här fliken
       *[other] Ta med sidorna du besökte tidigare i de här flikarna
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Låt { $agent } läsa och lägga till Markup-anteckningar på den här sidans webbplats
       *[other] Låt { $agent } läsa och lägga till Markup-anteckningar på de här sidornas webbplatser
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Ta bort ”{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Behåll eller stäng fliken i gruppen.
       *[other] Behåll eller stäng de { $count } flikarna i gruppen.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Behåll flik
       *[other] Behåll flikar
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Stäng flik
       *[other] Stäng flikar
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Behåll eller ta bort gruppen i gruppen.
       *[other] Behåll eller ta bort de { $count } grupperna i gruppen.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Behåll grupp
       *[other] Behåll grupper
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Ta bort grupp
       *[other] Ta bort grupper
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Behåll eller ta bort { $tabs } flik och { $groups } grupp i gruppen.
               *[other] Behåll eller ta bort { $tabs } flik och { $groups } grupper i gruppen.
            }
       *[other]
            { $groups ->
                [one] Behåll eller ta bort { $tabs } flikar och { $groups } grupp i gruppen.
               *[other] Behåll eller ta bort { $tabs } flikar och { $groups } grupper i gruppen.
            }
    }
panel-delete-group-keep-all = Behåll alla
panel-delete-group-delete-all = Ta bort alla

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Den här enheten synkroniserar med dina andra enheter.
panel-pairing-failed =
    { $verb ->
        [Setup] Konfigurationen misslyckades: { $reason }
        [Restore] Återställningen misslyckades: { $reason }
       *[Join] Anslutningen misslyckades: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } kan inte nå din synkmapp.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } behöver åtkomst till nyckelringen.
        [win] { -brand-short-name } behöver åtkomst till Autentiseringshanteraren i Windows.
       *[other] { -brand-short-name } behöver din nyckelring.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } kan inte låsa upp den sparade synknyckeln på den här enheten.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = välj en synkmapp först.
panel-pairing-reason-own-unreadable = { -brand-short-name } kan inte läsa de Workspaces som finns på den här enheten.
panel-pairing-try-again = Försök igen
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Tillåt åtkomst
panel-pairing-send-report = Skicka rapport…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Filerna i din synkmapp är för stora för att synkroniseras.
panel-synced-never = Inte synkroniserad än
panel-synced-now = Synkroniserad alldeles nyss
panel-synced-minutes =
    { $count ->
        [one] Synkroniserad för { $count } minut sedan
       *[other] Synkroniserad för { $count } minuter sedan
    }
panel-synced-hours =
    { $count ->
        [one] Synkroniserad för { $count } timme sedan
       *[other] Synkroniserad för { $count } timmar sedan
    }
panel-synced-days =
    { $count ->
        [one] Synkroniserad för { $count } dag sedan
       *[other] Synkroniserad för { $count } dagar sedan
    }
panel-last-synced-now = Senast synkroniserad alldeles nyss
panel-last-synced-minutes =
    { $count ->
        [one] Senast synkroniserad för { $count } minut sedan
       *[other] Senast synkroniserad för { $count } minuter sedan
    }
panel-last-synced-hours =
    { $count ->
        [one] Senast synkroniserad för { $count } timme sedan
       *[other] Senast synkroniserad för { $count } timmar sedan
    }
panel-last-synced-days =
    { $count ->
        [one] Senast synkroniserad för { $count } dag sedan
       *[other] Senast synkroniserad för { $count } dagar sedan
    }
panel-sync-syncing = Synkroniserar…
panel-sync-private-window = Flikar i privata fönster sparas eller synkroniseras inte.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Flikar i automatiserade fönster sparas eller synkroniseras inte.
# The footer has room for a few words.
panel-sync-footer-stopped = Synkronisering stoppad
panel-sync-footer-unreachable = Kan inte nå synkmappen
panel-sync-footer-check-devices = Kontrollera dina enheter
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Stäng
panel-sync-off-title = Synkronisering är avstängd
panel-sync-stopped-title = Synkroniseringen har stoppats
panel-sync-joining-title = Väntar på synknyckeln
panel-sync-folder-missing-title = Hittar inte { $name }
panel-sync-folder-missing-title-unnamed = Hittar inte synkmappen
panel-sync-folder-gone-title = Filerna från { -brand-short-name } saknas i { $name }
panel-sync-folder-gone-title-unnamed = Filerna från { -brand-short-name } saknas i synkmappen
panel-sync-folder-denied-title = Ingen åtkomst till synkmappen
panel-sync-folder-sign-in-title = Kan inte logga in på synkmappen
panel-sync-unpaired-title = En annan enhet använder { $name }
panel-sync-unpaired-title-unnamed = En annan enhet använder synkmappen
panel-sync-newer-title = Kan inte synkronisera med en annan enhet
panel-sync-newer-own-title = Kan inte synkronisera den här enheten
panel-sync-clock-ahead-title = Klockan på { $device } går före
panel-sync-clocks-title = Kontrollera klockorna på dina enheter
panel-sync-key-unreadable-title = Synkroniseringen behöver åtkomst
panel-sync-offline-title = Kan inte nå { $name }
panel-sync-offline-title-unnamed = Kan inte nå synkmappen
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Synkhjälparen i { -brand-short-name } svarar inte

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Du kan inte ändra synkroniseringsinställningarna medan alla öppna fönster är privata
panel-sync-not-ready-title = Synkroniseringsinställningarna visas när { -brand-short-name } har öppnat ett fönster
# Shown while a sync folder the user chose is set up.
panel-sync-working = Konfigurerar synkronisering med { $name }…
panel-sync-no-folder-detail = Dina Workspaces finns bara på den här enheten. För att synkronisera väljer du en mapp som alla enheter kan nå.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Dina Workspaces finns kvar på den här enheten. { -brand-short-name } synkroniserar igen när { $name } går att nå.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Dina Workspaces finns kvar på den här enheten. { -brand-short-name } synkroniserar när { $name } går att nå.
panel-sync-helper-detail = Dina Workspaces finns kvar på den här enheten medan { -brand-short-name } fortsätter att försöka.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Anslut enheten som { $name } ligger på, eller välj Ändra… för att välja { $name } på den nya platsen.
panel-sync-folder-gone-detail = Om du har flyttat { $name } väljer du mappen på den nya platsen. Annars konfigurerar du { $name } igen.
panel-sync-folder-denied-page-title = { -brand-short-name } kan inte öppna { $name }
panel-sync-folder-denied-detail = { -brand-short-name } behöver behörighet att läsa och skriva i { $name }.
panel-sync-sign-in-cloud-title = Logga in på { $service } igen
panel-sync-sign-in-cloud-detail = { $service } godtar inte längre inloggningen från { -brand-short-name }. Den här enheten kan inte synkronisera förrän du loggar in på { $service } igen.
panel-sync-sign-in-server-title = { $server }-servern godtog inte inloggningen
panel-sync-sign-in-server-detail = Kontrollera användarnamnet och lösenordet för { $server }-servern.
panel-sync-too-large-detail = Filerna i { $name } är för stora för att synkroniseras. Välj en annan mapp.
panel-sync-key-gone-title = Synkronisering är avstängd på den här enheten
panel-sync-key-gone-detail = Den här enheten har ingen synknyckel för de Workspaces som finns i { $name }. Dina Workspaces är säkra på den här enheten.
panel-sync-key-sealed-title = { -brand-short-name } kan inte låsa upp den sparade synknyckeln på den här enheten
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Objektet i nyckelringen som öppnar det som { -brand-short-name } har sparat på den här enheten saknas eller tillhör en annan kopia av { -brand-short-name }, så synkroniseringen är avstängd på den här enheten.
        [win] Objektet i Autentiseringshanteraren i Windows som öppnar det som { -brand-short-name } har sparat på den här enheten saknas eller tillhör en annan kopia av { -brand-short-name }, så synkroniseringen är avstängd på den här enheten.
       *[other] Objektet i nyckelringen som öppnar det som { -brand-short-name } har sparat på den här enheten saknas eller tillhör en annan kopia av { -brand-short-name }, så synkroniseringen är avstängd på den här enheten.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Synkroniseringen behöver åtkomst till nyckelringen
        [win] Synkroniseringen behöver åtkomst till Autentiseringshanteraren
       *[other] Synkroniseringen behöver nyckelringen
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Välj Tillåt alltid när macOS frågar.
        [win] Försök igen eller starta om den här enheten.
       *[other] Lås upp nyckelringen när du blir tillfrågad.
    }
panel-sync-joining-detail = Den här enheten behöver synknyckeln för { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Den andra enheten har en annan synknyckel. På den andra enheten går du till Inställningar › Synkronisering och enheter › Lägg till en enhet. Ange sedan koden på den här enheten.
panel-sync-newer-device-detail = { $device } kör en nyare version av { -brand-short-name }, så den här enheten kan inte synkronisera med { $device }. Uppdatera { -brand-short-name } på den här enheten.
panel-sync-newer-devices-detail = { $devices } kör en nyare version av { -brand-short-name }, så den här enheten kan inte synkronisera med den nyare versionen. Uppdatera { -brand-short-name } på den här enheten.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = En annan enhet kör en nyare version av { -brand-short-name }, så den här enheten kan inte synkronisera med den nyare versionen. Uppdatera { -brand-short-name } på den här enheten.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = En nyare version av { -brand-short-name } har sparat de Workspaces som finns på den här enheten. Uppdatera { -brand-short-name } på den här enheten för att fortsätta synkronisera.
panel-sync-clock-ahead-detail = Ställ in rätt tid på { $device }.
panel-sync-clocks-detail = Kontrollera att klockan visar rätt tid på var och en av dina enheter.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Visa detaljer
panel-sync-now = Synkronisera nu
panel-sync-try-again = Försök igen
panel-sync-enter-code = Ange kod…
panel-sync-restore = Återställ från en säkerhetskopia…
panel-sync-choose-folder = Välj mapp…
panel-sync-choose-another = Välj en annan mapp…
panel-sync-set-up-again = Konfigurera mappen igen
panel-sync-sign-in-cloud-action = Logga in på { $service }…
panel-sync-edit-connection = Redigera anslutning…
panel-sync-start-over = Börja om med en ny synknyckel…
panel-sync-dismiss = Stäng
panel-sync-check-updates = Sök efter uppdateringar…
panel-sync-stop-label = Sluta synkronisera
panel-sync-stop-title = Sluta synkronisera med { $name }?
panel-sync-stop-body = Dina Workspaces finns kvar på den här enheten. Den här enheten slutar synkronisera tills du väljer en synkmapp igen.
panel-sync-stop-body-server = Dina Workspaces finns kvar på den här enheten. Den här enheten slutar synkronisera tills du väljer en synkmapp igen. { -brand-short-name } glömmer också inloggningen till { $server }-servern.
panel-sync-stop-body-cloud = Dina Workspaces finns kvar på den här enheten. Den här enheten slutar synkronisera tills du väljer en synkmapp igen. { -brand-short-name } glömmer också inloggningen till { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Din disk är full.
panel-local-cause-denied = { -brand-short-name } har inte behörighet att spara i sin profil.
panel-local-cause-disk = Det är något problem med din disk.
