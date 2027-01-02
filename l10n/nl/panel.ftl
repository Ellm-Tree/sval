# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nieuw tabblad
panel-new-group-button = Nieuwe groep
panel-favorites-button = Favorieten
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Favorieten beheren…
panel-feedback-button = Feedback verzenden
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Paneelgrootte wijzigen
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Tabbladen in { $name }
panel-tree-label-no-workspace = Tabbladen

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Naamloze Workspace
panel-untitled-group = Naamloze groep
# The name of a tab that shows a blank page.
panel-new-tab-name = Nieuw tabblad

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Nog geen Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Geïsoleerd
panel-switcher-label = Huidige Workspace: { $name }
panel-switcher-label-agent = Huidige Workspace: { $name }, bestuurd door { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Geïsoleerd: websites hier kunnen geen aanmeldingen uit andere Workspaces zien
# A Workspace an AI app's agent works in.
panel-workspace-agent = Agent-Workspace
panel-workspace-elsewhere = Een ander venster toont deze Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } tabblad
       *[other] { $count } tabbladen
    }
panel-workspaces-agents-caption = Agent-Workspaces
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspaces van apparaten
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = zojuist
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Nieuwe Workspace…
panel-workspace-open-in-new-window = Openen in nieuw venster
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } of { $click }
panel-workspace-stop-agent = Agent stoppen
panel-workspace-resume-agent = Agent hervatten
panel-workspace-permissions = Toestemmingen…
panel-workspace-agent-permissions = Toestemmingen voor { $agent }…
panel-workspace-edit = Bewerken…
panel-workspace-isolate = Workspace isoleren…
panel-workspace-share = Isoleren van Workspace stoppen…
panel-workspace-delete = Workspace verwijderen…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = Nieuwe Workspace…
panel-strip-show = De strook tonen
panel-strip-hide = De strook verbergen
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Naam van elke Workspace tonen
panel-strip-names-none = Workspace-namen verbergen
# A submenu that holds the two entries below.
panel-strip-names-show = Workspace-namen tonen
panel-strip-names-show-all = Bij elke Workspace
panel-strip-names-show-current = Bij de huidige Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Vernieuwen
panel-row-show-hidden = Verborgen items tonen
panel-row-open-feed-site = Website openen
panel-row-back-to-item = Naar oorspronkelijke pagina
panel-row-open-in-new-tab = Openen in nieuw tabblad
panel-row-mark-unread = Markeren als ongelezen
panel-row-add-tab = Nieuw tabblad
panel-row-add-group = Nieuwe groep
panel-row-rename = Hernoemen
# Removes the name the user gave a tab.
panel-row-clear-label = Naam verwijderen
panel-row-edit = Bewerken…
panel-row-duplicate = Dupliceren
panel-row-copy-markdown-link = Markdown-koppeling kopiëren
panel-row-copy-clean-address = Opgeschoond adres kopiëren
panel-row-pin = Vastmaken
panel-row-pin-here = Vastmaken aan deze Workspace
panel-row-favorite-add = Toevoegen aan Favorieten
panel-row-favorite-remove = Verwijderen uit Favorieten
panel-row-move-group-to-favorites = Groep verplaatsen naar Favorieten
panel-row-move-before = Omhoog verplaatsen
panel-row-move-after = Omlaag verplaatsen
# A submenu that lists groups.
panel-row-move-to-group = Verplaatsen naar groep
# In the Move to Group submenu: out of every group.
panel-row-no-group = Geen groep
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Nieuwe groep…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = in { $name }
panel-row-group-selection = Nieuwe groep met selectie
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Verplaatsen naar Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Verplaatsen naar Peek
panel-row-create-split = Split maken…
# A submenu that lists splits.
panel-row-add-to-split = Toevoegen aan Split
panel-row-add-tab-to-split = Tabblad toevoegen aan Split…
# Takes a split apart into tabs.
panel-row-separate = Scheiden
panel-row-move-pane-left = Deelvenster naar links verplaatsen
panel-row-move-pane-right = Deelvenster naar rechts verplaatsen
panel-row-rename-split = Split hernoemen…
panel-row-unload = In slaapstand zetten
panel-row-keep-loaded = Wakker houden
panel-row-never-archive = Nooit archiveren
panel-row-isolate-tab = Tabblad isoleren…
panel-row-share-tab = Isoleren van tabblad stoppen…
panel-row-archive-tab = Tabblad archiveren
panel-row-archive-split = Split archiveren
panel-row-archive-tabs = Tabbladen archiveren
panel-row-close = Sluiten
# Closes every page of a split.
panel-row-close-all = Alle sluiten
# Closes both pages of a split of two.
panel-row-close-both = Beide sluiten
panel-row-reopen-tab = Laatst gesloten tabblad opnieuw openen
panel-row-delete-group = Groep verwijderen…
panel-row-delete-workspace = Workspace verwijderen…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Tabblad dupliceren
panel-tab-menu-rename = Tabblad hernoemen…
panel-tab-menu-clear-label = Tabbladnaam verwijderen
panel-tab-menu-pin = Tabblad vastmaken
panel-tab-menu-move-pin-to-favorites = Pin verplaatsen naar Favorieten
panel-tab-menu-unpin = Losmaken
panel-tab-menu-pin-here = Tabblad vastmaken aan deze Workspace
panel-tab-menu-move-before = Tabblad omhoog verplaatsen
panel-tab-menu-move-after = Tabblad omlaag verplaatsen
panel-tab-menu-unload = Tabblad in slaapstand zetten
panel-tab-menu-keep-loaded = Tabblad wakker houden

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Vernieuwen
panel-row-back-to-item-tooltip = Naar oorspronkelijke pagina
panel-row-new-tab-tooltip = Nieuw tabblad
panel-row-close-tab-tooltip = Tabblad sluiten ({ $shortcut })
panel-row-isolated-tooltip = Geïsoleerd: websites in dit tabblad kunnen uw andere aanmeldingen niet zien
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Kan niet worden geopend op dit apparaat
panel-row-described-not-loaded = niet geladen
panel-row-described-isolated = geïsoleerd
panel-row-described-unread = ongelezen
panel-row-described-you-control = u bestuurt deze Workspace
panel-row-described-agent-controls = bestuurd door { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = groep
panel-row-described-unread-count = { $count } ongelezen
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } tabblad
       *[other] { $count } tabbladen
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = toont alleen het geselecteerde tabblad
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split-weergave: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Kies een pagina
panel-split-pane-choose-tooltip = Nieuw deelvenster: kies een pagina

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Afgemeld
panel-feed-offline = Kan geen verbinding maken
panel-feed-service-error = Fout bij dienst
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = afgemeld
panel-feed-offline-described = kan geen verbinding maken
panel-feed-service-error-described = fout bij dienst
panel-feed-sign-in = Aanmelden
panel-feed-try-again = Opnieuw proberen
panel-feed-updated = Bijgewerkt: { $ago }.
panel-feed-updated-just-now = Minder dan een minuut geleden bijgewerkt.
panel-feed-site-sign-in = Meld u aan bij deze website om de items te openen.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Geen berichten
# Any other feed with no items.
panel-feed-empty = Helemaal bij

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Nieuwe groep
panel-drop-create-split = Split maken
panel-drop-join-split = Toevoegen aan Split
panel-drop-merge-splits = Splits samenvoegen
# The split under the pointer is full.
panel-drop-split-full = Max. { $count } pagina’s
panel-drag-tab-count =
    { $count ->
        [one] { $count } tabblad
       *[other] { $count } tabbladen
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Media pauzeren
panel-media-play = Media afspelen
panel-media-mute = Dempen
panel-media-unmute = Dempen opheffen
panel-media-pause-named = { $name } pauzeren
panel-media-play-named = { $name } afspelen
panel-media-mute-named = { $name } dempen
panel-media-unmute-named = Dempen van { $name } opheffen
# The last line of a tooltip that names three of the tabs.
panel-media-more = en nog { $count }
# The card's name.
panel-media-card-label = Wordt afgespeeld
panel-media-go-to-tab = Naar tabblad
panel-media-go-to-tab-named = Naar tabblad: { $name }, { $place }
panel-media-in-workspace = In { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Positie
panel-media-position-value = { $position } van { $length }
panel-media-picture-in-picture = Picture-in-picture bekijken
panel-media-toggle-pause = Pauzeren
panel-media-toggle-play = Afspelen
panel-media-previous = Vorig nummer
panel-media-next = Volgend nummer
panel-media-stop = Stoppen

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pins
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Laat los om vast te maken
panel-pins-untitled = Naamloze pin
# The name a new pin folder starts with.
panel-pins-untitled-folder = Naamloze pinmap
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] Nog { $count } pin
       *[other] Nog { $count } pins
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Terug naar { $name }
panel-pins-back-to-saved-page = Terug naar opgeslagen pagina
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = geïsoleerd
panel-pins-described-isolated = { $description }, geïsoleerd
panel-pins-new-folder = Nieuwe pinmap…
panel-pins-menu-reset = Terug naar opgeslagen pagina
panel-pins-menu-save-current = Huidige pagina opslaan als deze pin
panel-pins-menu-rename = Hernoemen…
panel-pins-menu-edit-address = Adres bewerken…
panel-pins-menu-duplicate = Dupliceren
panel-pins-menu-copy-markdown-link = Markdown-koppeling kopiëren
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = De pin tonen in
panel-pins-show-folder-in = De map tonen in
panel-pins-show-in-all = Alles selecteren
panel-pins-show-in-none = Alles deselecteren
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Verplaatsen naar pinmap
panel-pins-menu-unload = In slaapstand zetten
panel-pins-menu-keep-loaded = Wakker houden
panel-pins-menu-close-page = Pagina sluiten (pin behouden)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Inhoud verplaatsen naar rij
panel-pins-menu-unpin = Losmaken
panel-pins-menu-move-to-favorites = Verplaatsen naar Favorieten
panel-pins-menu-delete = Verwijderen
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Pinmap maken
panel-pins-create-folder-name = Naam
panel-pins-create-folder-confirm = Maken
# The three below are shown with an Undo button.
panel-pins-deleted = De pin ‘{ $name }’ is verwijderd
panel-pins-moved-to-favorites = ‘{ $name }’ is verplaatst naar Favorieten
panel-pins-unpinned = ‘{ $name }’ is losgemaakt

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Recente tabbladen in { $workspace }
panel-tab-switcher-heading-no-workspace = Recente tabbladen
panel-tab-switcher-next = Volgende
panel-tab-switcher-previous = Vorige
panel-tab-switcher-browse = Bladeren
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = { $key } loslaten om te wisselen
panel-tab-switcher-switch = Wisselen
panel-tab-switcher-cancel = Annuleren
panel-tab-switcher-close-tab = Tabblad sluiten
panel-tab-switcher-close-both = Beide sluiten
panel-tab-switcher-close-all = Alle sluiten
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } tabblad gesloten
       *[other] { $count } tabbladen gesloten
    }
panel-undo-closed-isolated-tab = Een geïsoleerd tabblad gesloten
panel-undo-closed-typed-page = Een pagina gesloten waarop u hebt getypt
panel-undo-closed-split = Een Split gesloten
panel-undo-deleted-group = De groep ‘{ $name }’ is verwijderd
panel-undo-moved-group-to-favorites = De groep ‘{ $name }’ is verplaatst naar Favorieten
panel-undo-pinned-group = De groep ‘{ $name }’ is vastgemaakt
panel-undo-deleted-workspace = De Workspace ‘{ $name }’ is verwijderd

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Workspace hernoemen
panel-rename-title-group = Groep hernoemen
panel-rename-tab-title = Tabblad hernoemen
panel-rename-tab-body = Een tabblad zonder naam toont de titel van de pagina.
panel-rename-split-title = Split hernoemen
panel-rename-split-body = Een Split zonder naam toont de titels van de pagina’s.
# The label of a name's text field.
panel-name-field = Naam
panel-rename-confirm = Hernoemen

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Nieuwe Workspace
panel-new-group-title = Nieuwe groep
panel-new-feed-title = Nieuwe Satellite Feed
panel-edit-title-workspace = Workspace bewerken
panel-edit-title-group = Groep bewerken
panel-edit-title-tab = Tabblad bewerken
panel-edit-feed-title = Satellite Feed bewerken
panel-container-create = Maken
panel-container-save = Opslaan
panel-container-cancel = Annuleren
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Deze Workspace isoleren
panel-form-isolate-note = Websites in deze Workspace krijgen eigen aanmeldingen en kunnen uw aanmeldingen uit andere Workspaces niet zien.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Inactieve tabbladen archiveren
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Toevoegen…
panel-form-name-empty = De naam mag niet leeg zijn.
panel-edit-agent-color-locked = Agent-Workspaces behouden hun eigen kleur.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Standaard gebruiken ({ $choice })
panel-form-colors-overridden = { $extension } overschrijft deze kleuren. Transparantie blijft van toepassing.
panel-form-color-overridden = { $extension } overschrijft deze kleur.
panel-form-look-not-saved = Kan de kleur of emoji niet opslaan.
panel-form-not-saved = Kan uw wijzigingen niet opslaan.
panel-delete-workspace-confirm = Workspace verwijderen

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Kleur
panel-color-default = Standaard van { -brand-short-name }
panel-color-custom = Aangepaste kleur
panel-color-white = Wit
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, donker
panel-color-preset-light = { $color }, licht
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Tint en intensiteit
panel-color-wheel-value = tint { $hue }°, intensiteit { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Hoek van kleurverloop
panel-color-gradient = Kleurverloop
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Begin
panel-color-end = Einde
panel-color-start-label = Beginkleur
panel-color-end-label = Eindkleur
panel-color-add-end = Eindkleur toevoegen
panel-color-remove-end = Eindkleur verwijderen
# A slider that makes the color lighter or darker.
panel-color-shade = Schakering
# The Shade slider's value.
panel-color-shade-dark = Donker { $percent }%
panel-color-shade-light = Licht { $percent }%
panel-color-transparency = Transparantie
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Uitgaan van uw Omarchy-thema
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Wijzigen in Instellingen

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } is nog niet gereed. De map is niet gewijzigd.
panel-folder-key-not-saved = { -brand-short-name } kon geen synchronisatiesleutel op dit apparaat opslaan. De synchronisatiemap is niet gewijzigd.
panel-folder-key-found = { -brand-short-name } heeft uw synchronisatiesleutel van een eerdere installatie gevonden. Uw Workspaces worden weer gesynchroniseerd.
panel-folder-not-found = { -brand-short-name } kan de map niet vinden. Als de map op een schijf staat, sluit de schijf dan aan.
panel-folder-not-reached = { -brand-short-name } kan de map niet bereiken. { -brand-short-name } synchroniseert zodra de map bereikbaar is.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Opnieuw beginnen met een nieuwe synchronisatiesleutel?
panel-start-over-body = { -brand-short-name } maakt een nieuwe synchronisatiesleutel voor dit apparaat. Andere apparaten stoppen met synchroniseren tot u elk ander apparaat opnieuw toevoegt. Als dit apparaat de oude synchronisatiesleutel nog heeft, verwijdert { -brand-short-name } de bestanden van de oude synchronisatiesleutel uit de synchronisatiemap.
panel-start-over-confirm = Opnieuw beginnen
panel-restore-not-a-key = De tekst is geen reservesleutel. Controleer de reservesleutel.
panel-restore-no-folder = Kies eerst de synchronisatiemap.
panel-restore-unreachable = { -brand-short-name } kan de synchronisatiemap niet bereiken. Probeer het opnieuw zodra de synchronisatiemap bereikbaar is.
panel-restore-mismatch = De reservesleutel komt niet overeen met de Workspaces in de synchronisatiemap.
panel-restore-done = Uw Workspaces zijn hersteld en worden gesynchroniseerd.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Een agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = De Workspace ‘{ $name }’ verwijderen?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Het { $count } tabblad in de Workspace wordt ook gesloten.
       *[other] De { $count } tabbladen in de Workspace worden ook gesloten.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] De { $count } groep in de Workspace wordt ook gesloten.
       *[other] De { $count } groepen in de Workspace worden ook gesloten.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = De Workspace ‘{ $name }’ isoleren?
panel-isolate-workspace-body = Websites in de Workspace zien uw aanmeldingen uit andere Workspaces niet. Elk tabblad in de Workspace wordt vernieuwd, en u moet zich opnieuw aanmelden bij websites die u hier gebruikt.
panel-isolate-workspace-confirm = Workspace isoleren
panel-share-workspace-title = Isoleren van de Workspace ‘{ $name }’ stoppen?
panel-share-workspace-body = De tabbladen van de Workspace delen aanmeldingen met uw andere Workspaces. Elk tabblad in de Workspace wordt vernieuwd, en aanmeldingen en websitegegevens die alleen hier worden bewaard, worden verwijderd.
panel-share-workspace-confirm = Isoleren stoppen
panel-isolate-tab-title = Dit tabblad isoleren?
panel-isolate-tab-body = Een geïsoleerd tabblad houdt aanmeldingen gescheiden van de Workspace.
panel-isolate-tab-confirm = Isoleren
# The name of the three choices below.
panel-isolate-tab-sign-ins = Aanmeldingen bij { $site }
panel-isolate-tab-sign-ins-move = Aanmeldingen bij { $site } naar het tabblad verplaatsen
panel-isolate-tab-sign-ins-copy = Aanmeldingen bij { $site } naar het tabblad kopiëren
panel-isolate-tab-sign-ins-signed-out = Afgemeld bij { $site } beginnen
panel-share-tab-title = Isoleren van dit tabblad stoppen?
panel-share-tab-body = Het tabblad wordt vernieuwd met de aanmeldingen van uw Workspace, en { -brand-short-name } verwijdert de eigen aanmeldingen en websitegegevens van het tabblad.
panel-share-tab-confirm = Isoleren stoppen

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Dit tabblad verplaatsen naar ‘{ $name }’?
       *[other] { $count } tabbladen verplaatsen naar ‘{ $name }’?
    }
panel-move-across-confirm =
    { $count ->
        [one] Verplaatsen
       *[other] Tabbladen verplaatsen
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] ‘{ $name }’ is een geïsoleerde Workspace, waar websites geen aanmeldingen uit uw andere Workspaces kunnen zien. Het tabblad wordt vernieuwd in ‘{ $name }’, en u moet zich mogelijk opnieuw aanmelden.
       *[other] ‘{ $name }’ is een geïsoleerde Workspace, waar websites geen aanmeldingen uit uw andere Workspaces kunnen zien. De tabbladen worden vernieuwd in ‘{ $name }’, en u moet zich mogelijk opnieuw aanmelden.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Dit tabblad verlaat een geïsoleerde Workspace en wordt vernieuwd in ‘{ $name }’ met uw aanmeldingen, en u moet zich mogelijk opnieuw aanmelden.
       *[other] De { $count } tabbladen verlaten een geïsoleerde Workspace en worden vernieuwd in ‘{ $name }’ met uw aanmeldingen, en u moet zich mogelijk opnieuw aanmelden.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Dit tabblad wordt vernieuwd in ‘{ $name }’, waar aparte aanmeldingen gelden. U moet zich mogelijk opnieuw aanmelden.
       *[other] De { $count } tabbladen worden vernieuwd in ‘{ $name }’, waar aparte aanmeldingen gelden. U moet zich mogelijk opnieuw aanmelden.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Dit tabblad overdragen aan { $agent }?
       *[other] { $count } tabbladen overdragen aan { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } kan het tabblad lezen en erin handelen.
       *[other] { $agent } kan de tabbladen lezen en erin handelen.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Het tabblad behoudt uw aanmeldingen, dus { $agent } kan uw aanmeldingen gebruiken.
       *[other] De tabbladen behouden uw aanmeldingen, dus { $agent } kan uw aanmeldingen gebruiken.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Het tabblad wordt vernieuwd in een Workspace met aparte aanmeldingen, dus { $agent } kan uw aanmeldingen niet gebruiken.
       *[other] De tabbladen worden vernieuwd in een Workspace met aparte aanmeldingen, dus { $agent } kan uw aanmeldingen niet gebruiken.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Het tabblad wordt vernieuwd met uw aanmeldingen, dus { $agent } kan uw aanmeldingen gebruiken.
       *[other] De tabbladen worden vernieuwd met uw aanmeldingen, dus { $agent } kan uw aanmeldingen gebruiken.
    }
panel-hand-over-confirm = Overdragen
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] De pagina’s meenemen die u eerder in dit tabblad hebt bezocht
       *[other] De pagina’s meenemen die u eerder in deze tabbladen hebt bezocht
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] { $agent } Markup-notities laten lezen en toevoegen op de website van deze pagina
       *[other] { $agent } Markup-notities laten lezen en toevoegen op de websites van deze pagina’s
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = ‘{ $name }’ verwijderen?
panel-delete-group-body-tabs =
    { $count ->
        [one] Behoud of sluit het tabblad in de groep.
       *[other] Behoud of sluit de { $count } tabbladen in de groep.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Tabblad behouden
       *[other] Tabbladen behouden
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Tabblad sluiten
       *[other] Tabbladen sluiten
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Behoud of verwijder de onderliggende groep.
       *[other] Behoud of verwijder de { $count } onderliggende groepen.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Groep behouden
       *[other] Groepen behouden
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Groep verwijderen
       *[other] Groepen verwijderen
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Behoud of verwijder het { $tabs } tabblad en de { $groups } groep in deze groep.
               *[other] Behoud of verwijder het { $tabs } tabblad en de { $groups } groepen in deze groep.
            }
       *[other]
            { $groups ->
                [one] Behoud of verwijder de { $tabs } tabbladen en de { $groups } groep in deze groep.
               *[other] Behoud of verwijder de { $tabs } tabbladen en de { $groups } groepen in deze groep.
            }
    }
panel-delete-group-keep-all = Alles behouden
panel-delete-group-delete-all = Alles verwijderen

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Dit apparaat synchroniseert met uw andere apparaten.
panel-pairing-failed =
    { $verb ->
        [Setup] Instellen mislukt: { $reason }
        [Restore] Herstellen mislukt: { $reason }
       *[Join] Deelnemen mislukt: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } kan uw synchronisatiemap niet bereiken.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } heeft toegang tot Sleutelhanger nodig.
        [win] { -brand-short-name } heeft toegang tot Windows Referentiebeheer nodig.
       *[other] { -brand-short-name } heeft uw sleutelbos nodig.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } kan de opgeslagen synchronisatiesleutel op dit apparaat niet ontgrendelen.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = kies eerst een synchronisatiemap.
panel-pairing-reason-own-unreadable = { -brand-short-name } kan de Workspaces op dit apparaat niet lezen.
panel-pairing-try-again = Opnieuw proberen
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Toegang toestaan
panel-pairing-send-report = Rapport verzenden…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = De bestanden in uw synchronisatiemap zijn te groot om te synchroniseren.
panel-synced-never = Nog niet gesynchroniseerd
panel-synced-now = Zojuist gesynchroniseerd
panel-synced-minutes =
    { $count ->
        [one] { $count } minuut geleden gesynchroniseerd
       *[other] { $count } minuten geleden gesynchroniseerd
    }
panel-synced-hours =
    { $count ->
        [one] { $count } uur geleden gesynchroniseerd
       *[other] { $count } uur geleden gesynchroniseerd
    }
panel-synced-days =
    { $count ->
        [one] { $count } dag geleden gesynchroniseerd
       *[other] { $count } dagen geleden gesynchroniseerd
    }
panel-last-synced-now = Zojuist voor het laatst gesynchroniseerd
panel-last-synced-minutes =
    { $count ->
        [one] { $count } minuut geleden voor het laatst gesynchroniseerd
       *[other] { $count } minuten geleden voor het laatst gesynchroniseerd
    }
panel-last-synced-hours =
    { $count ->
        [one] { $count } uur geleden voor het laatst gesynchroniseerd
       *[other] { $count } uur geleden voor het laatst gesynchroniseerd
    }
panel-last-synced-days =
    { $count ->
        [one] { $count } dag geleden voor het laatst gesynchroniseerd
       *[other] { $count } dagen geleden voor het laatst gesynchroniseerd
    }
panel-sync-syncing = Synchroniseren…
panel-sync-private-window = Tabbladen in privévensters worden niet opgeslagen of gesynchroniseerd.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Tabbladen in geautomatiseerde vensters worden niet opgeslagen of gesynchroniseerd.
# The footer has room for a few words.
panel-sync-footer-stopped = Synchronisatie gestopt
panel-sync-footer-unreachable = Synchronisatiemap onbereikbaar
panel-sync-footer-check-devices = Controleer uw apparaten
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Sluiten
panel-sync-off-title = Synchronisatie is uitgeschakeld
panel-sync-stopped-title = Synchronisatie gestopt
panel-sync-joining-title = Wachten op de synchronisatiesleutel
panel-sync-folder-missing-title = Kan { $name } niet vinden
panel-sync-folder-missing-title-unnamed = Kan de synchronisatiemap niet vinden
panel-sync-folder-gone-title = De bestanden van { -brand-short-name } ontbreken in { $name }
panel-sync-folder-gone-title-unnamed = De bestanden van { -brand-short-name } ontbreken in de synchronisatiemap
panel-sync-folder-denied-title = Geen toegang tot synchronisatiemap
panel-sync-folder-sign-in-title = Kan niet aanmelden bij synchronisatiemap
panel-sync-unpaired-title = Een ander apparaat gebruikt { $name }
panel-sync-unpaired-title-unnamed = Een ander apparaat gebruikt de synchronisatiemap
panel-sync-newer-title = Kan niet synchroniseren met een ander apparaat
panel-sync-newer-own-title = Kan dit apparaat niet synchroniseren
panel-sync-clock-ahead-title = De klok van { $device } loopt voor
panel-sync-clocks-title = Controleer de klokken van uw apparaten
panel-sync-key-unreadable-title = Synchronisatie heeft toegang nodig
panel-sync-offline-title = Kan { $name } niet bereiken
panel-sync-offline-title-unnamed = Kan de synchronisatiemap niet bereiken
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Het synchronisatiehulpprogramma van { -brand-short-name } reageert niet

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = U kunt de synchronisatie-instellingen niet wijzigen terwijl elk open venster een privévenster is
panel-sync-not-ready-title = De synchronisatie-instellingen verschijnen zodra { -brand-short-name } een venster heeft geopend
# Shown while a sync folder the user chose is set up.
panel-sync-working = Synchronisatie met { $name } instellen…
panel-sync-no-folder-detail = Uw Workspaces staan alleen op dit apparaat. Kies om te synchroniseren een map die elk apparaat kan bereiken.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Uw Workspaces blijven op dit apparaat. { -brand-short-name } synchroniseert weer zodra { $name } bereikbaar is.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Uw Workspaces blijven op dit apparaat. { -brand-short-name } synchroniseert zodra { $name } bereikbaar is.
panel-sync-helper-detail = Uw Workspaces blijven op dit apparaat terwijl { -brand-short-name } het blijft proberen.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Sluit de schijf aan waarop { $name } staat, of selecteer Wijzigen… om { $name } op de nieuwe plek te kiezen.
panel-sync-folder-gone-detail = Als u { $name } hebt verplaatst, kies de map dan op de nieuwe plek. Stel { $name } anders opnieuw in.
panel-sync-folder-denied-page-title = { -brand-short-name } kan { $name } niet openen
panel-sync-folder-denied-detail = { -brand-short-name } heeft toestemming nodig om { $name } te lezen en ernaar te schrijven.
panel-sync-sign-in-cloud-title = Meld u opnieuw aan bij { $service }
panel-sync-sign-in-cloud-detail = { $service } accepteert de aanmelding van { -brand-short-name } niet meer. Dit apparaat kan niet synchroniseren tot u zich opnieuw aanmeldt bij { $service }.
panel-sync-sign-in-server-title = De { $server }-server heeft de aanmelding niet geaccepteerd
panel-sync-sign-in-server-detail = Controleer de gebruikersnaam en het wachtwoord voor de { $server }-server.
panel-sync-too-large-detail = De bestanden in { $name } zijn te groot om te synchroniseren. Kies een andere map.
panel-sync-key-gone-title = Synchronisatie is uitgeschakeld op dit apparaat
panel-sync-key-gone-detail = Dit apparaat heeft geen synchronisatiesleutel voor de Workspaces in { $name }. Uw Workspaces zijn veilig op dit apparaat.
panel-sync-key-sealed-title = { -brand-short-name } kan de opgeslagen synchronisatiesleutel op dit apparaat niet ontgrendelen
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Het Sleutelhanger-onderdeel dat opent wat { -brand-short-name } op dit apparaat heeft opgeslagen, ontbreekt of hoort bij een ander exemplaar van { -brand-short-name }, dus synchronisatie is op dit apparaat uitgeschakeld.
        [win] Het onderdeel in Windows Referentiebeheer dat opent wat { -brand-short-name } op dit apparaat heeft opgeslagen, ontbreekt of hoort bij een ander exemplaar van { -brand-short-name }, dus synchronisatie is op dit apparaat uitgeschakeld.
       *[other] Het sleutelbosonderdeel dat opent wat { -brand-short-name } op dit apparaat heeft opgeslagen, ontbreekt of hoort bij een ander exemplaar van { -brand-short-name }, dus synchronisatie is op dit apparaat uitgeschakeld.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Synchronisatie heeft toegang tot Sleutelhanger nodig
        [win] Synchronisatie heeft toegang tot Referentiebeheer nodig
       *[other] Synchronisatie heeft de sleutelbos nodig
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Kies Sta altijd toe wanneer macOS erom vraagt.
        [win] Probeer het opnieuw, of herstart dit apparaat.
       *[other] Ontgrendel de sleutelbos wanneer daarom wordt gevraagd.
    }
panel-sync-joining-detail = Dit apparaat heeft de synchronisatiesleutel voor { $name } nodig.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Het andere apparaat heeft een andere synchronisatiesleutel. Ga op het andere apparaat naar Instellingen › Synchronisatie en apparaten › Apparaat toevoegen. Voer daarna de code in op dit apparaat.
panel-sync-newer-device-detail = Op { $device } draait een nieuwere versie van { -brand-short-name }, dus dit apparaat kan niet met { $device } synchroniseren. Werk { -brand-short-name } bij op dit apparaat.
panel-sync-newer-devices-detail = Op { $devices } draait een nieuwere versie van { -brand-short-name }, dus dit apparaat kan niet met de nieuwere versie synchroniseren. Werk { -brand-short-name } bij op dit apparaat.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Op een ander apparaat draait een nieuwere versie van { -brand-short-name }, dus dit apparaat kan niet met de nieuwere versie synchroniseren. Werk { -brand-short-name } bij op dit apparaat.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Een nieuwere versie van { -brand-short-name } heeft de Workspaces op dit apparaat opgeslagen. Werk { -brand-short-name } bij op dit apparaat om te blijven synchroniseren.
panel-sync-clock-ahead-detail = Stel op { $device } de juiste tijd in.
panel-sync-clocks-detail = Controleer op elk van uw apparaten of de klok de juiste tijd toont.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Details tonen
panel-sync-now = Nu synchroniseren
panel-sync-try-again = Opnieuw proberen
panel-sync-enter-code = Code invoeren…
panel-sync-restore = Herstellen uit een reservekopie…
panel-sync-choose-folder = Map kiezen…
panel-sync-choose-another = Andere map kiezen…
panel-sync-set-up-again = Map opnieuw instellen
panel-sync-sign-in-cloud-action = Aanmelden bij { $service }…
panel-sync-edit-connection = Verbinding bewerken…
panel-sync-start-over = Opnieuw beginnen met een nieuwe synchronisatiesleutel…
panel-sync-dismiss = Sluiten
panel-sync-check-updates = Controleren op updates…
panel-sync-stop-label = Synchronisatie stoppen
panel-sync-stop-title = Synchronisatie met { $name } stoppen?
panel-sync-stop-body = Uw Workspaces blijven op dit apparaat. Dit apparaat stopt met synchroniseren tot u opnieuw een synchronisatiemap kiest.
panel-sync-stop-body-server = Uw Workspaces blijven op dit apparaat. Dit apparaat stopt met synchroniseren tot u opnieuw een synchronisatiemap kiest. { -brand-short-name } vergeet ook de aanmelding voor de { $server }-server.
panel-sync-stop-body-cloud = Uw Workspaces blijven op dit apparaat. Dit apparaat stopt met synchroniseren tot u opnieuw een synchronisatiemap kiest. { -brand-short-name } vergeet ook de aanmelding bij { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Uw schijf is vol.
panel-local-cause-denied = { -brand-short-name } heeft geen toestemming om in het eigen profiel op te slaan.
panel-local-cause-disk = Er is een probleem met uw schijf.
