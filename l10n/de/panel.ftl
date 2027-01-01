# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Neuer Tab
panel-new-group-button = Neue Gruppe
panel-favorites-button = Favoriten
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Favoriten verwalten…
panel-feedback-button = Feedback senden
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Breite der Workspace-Leiste ändern
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Tabs in { $name }
panel-tree-label-no-workspace = Tabs

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Unbenannter Workspace
panel-untitled-group = Unbenannte Gruppe
# The name of a tab that shows a blank page.
panel-new-tab-name = Neuer Tab

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Noch kein Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Isoliert
panel-switcher-label = Aktueller Workspace: { $name }
panel-switcher-label-agent = Aktueller Workspace: { $name }, gesteuert von { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Isoliert: Websites sehen hier keine Anmeldungen aus anderen Workspaces
# A Workspace an AI app's agent works in.
panel-workspace-agent = Agenten-Workspace
panel-workspace-elsewhere = Ein anderes Fenster zeigt diesen Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } Tab
       *[other] { $count } Tabs
    }
panel-workspaces-agents-caption = Agenten-Workspaces
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Geräte-Workspaces
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = gerade eben
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Neuer Workspace…
panel-workspace-open-in-new-window = In neuem Fenster öffnen
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } oder { $click }
panel-workspace-stop-agent = Agenten stoppen
panel-workspace-resume-agent = Agenten fortsetzen
panel-workspace-permissions = Berechtigungen…
panel-workspace-agent-permissions = Berechtigungen für { $agent }…
panel-workspace-edit = Bearbeiten…
panel-workspace-isolate = Workspace isolieren…
panel-workspace-share = Isolierung des Workspace aufheben…
panel-workspace-delete = Workspace löschen…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = Neuer Workspace…
panel-strip-show = Reihe anzeigen
panel-strip-hide = Reihe ausblenden
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Namen aller Workspaces anzeigen
panel-strip-names-none = Workspace-Namen ausblenden
# A submenu that holds the two entries below.
panel-strip-names-show = Workspace-Namen anzeigen
panel-strip-names-show-all = Bei jedem Workspace
panel-strip-names-show-current = Beim aktuellen Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Aktualisieren
panel-row-show-hidden = Ausgeblendete Einträge anzeigen
panel-row-open-feed-site = Website öffnen
panel-row-back-to-item = Zur ursprünglichen Seite gehen
panel-row-open-in-new-tab = In neuem Tab öffnen
panel-row-mark-unread = Als ungelesen markieren
panel-row-add-tab = Neuer Tab
panel-row-add-group = Neue Gruppe
panel-row-rename = Umbenennen
# Removes the name the user gave a tab.
panel-row-clear-label = Namen entfernen
panel-row-edit = Bearbeiten…
panel-row-duplicate = Duplizieren
panel-row-copy-markdown-link = Markdown-Link kopieren
panel-row-copy-clean-address = Bereinigte Adresse kopieren
panel-row-pin = Anheften
panel-row-pin-here = An diesen Workspace anheften
panel-row-favorite-add = Zu Favoriten hinzufügen
panel-row-favorite-remove = Aus Favoriten entfernen
panel-row-move-group-to-favorites = Gruppe in Favoriten verschieben
panel-row-move-before = Nach oben verschieben
panel-row-move-after = Nach unten verschieben
# A submenu that lists groups.
panel-row-move-to-group = In Gruppe verschieben
# In the Move to Group submenu: out of every group.
panel-row-no-group = Keine Gruppe
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Neue Gruppe…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = in { $name }
panel-row-group-selection = Neue Gruppe aus Auswahl
# A submenu that lists Workspaces.
panel-row-move-to-workspace = In Workspace verschieben
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = In Peek verschieben
panel-row-create-split = Split erstellen…
# A submenu that lists splits.
panel-row-add-to-split = Zum Split hinzufügen
panel-row-add-tab-to-split = Tab zum Split hinzufügen…
# Takes a split apart into tabs.
panel-row-separate = Split trennen
panel-row-move-pane-left = Bereich nach links verschieben
panel-row-move-pane-right = Bereich nach rechts verschieben
panel-row-rename-split = Split umbenennen…
panel-row-unload = In den Ruhezustand versetzen
panel-row-keep-loaded = Wach halten
panel-row-never-archive = Nie archivieren
panel-row-isolate-tab = Tab isolieren…
panel-row-share-tab = Isolierung des Tabs aufheben…
panel-row-archive-tab = Tab archivieren
panel-row-archive-split = Split archivieren
panel-row-archive-tabs = Tabs archivieren
panel-row-close = Schließen
# Closes every page of a split.
panel-row-close-all = Alle schließen
# Closes both pages of a split of two.
panel-row-close-both = Beide schließen
panel-row-reopen-tab = Zuletzt geschlossenen Tab wiederherstellen
panel-row-delete-group = Gruppe löschen…
panel-row-delete-workspace = Workspace löschen…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Tab duplizieren
panel-tab-menu-rename = Tab umbenennen…
panel-tab-menu-clear-label = Tab-Namen entfernen
panel-tab-menu-pin = Tab anheften
panel-tab-menu-move-pin-to-favorites = Pin in Favoriten verschieben
panel-tab-menu-unpin = Ablösen
panel-tab-menu-pin-here = Tab an diesen Workspace anheften
panel-tab-menu-move-before = Tab nach oben verschieben
panel-tab-menu-move-after = Tab nach unten verschieben
panel-tab-menu-unload = Tab in den Ruhezustand versetzen
panel-tab-menu-keep-loaded = Tab wach halten

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Aktualisieren
panel-row-back-to-item-tooltip = Zur ursprünglichen Seite gehen
panel-row-new-tab-tooltip = Neuer Tab
panel-row-close-tab-tooltip = Tab schließen ({ $shortcut })
panel-row-isolated-tooltip = Isoliert: Websites in diesem Tab sehen Ihre anderen Anmeldungen nicht
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Kann auf diesem Gerät nicht geöffnet werden
panel-row-described-not-loaded = nicht geladen
panel-row-described-isolated = isoliert
panel-row-described-unread = ungelesen
panel-row-described-you-control = Sie steuern diesen Workspace
panel-row-described-agent-controls = gesteuert von { $agent }
panel-row-described-feed = Satelliten-Feed
panel-row-described-group = Gruppe
panel-row-described-unread-count = { $count } ungelesen
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } Tab
       *[other] { $count } Tabs
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = zeigt nur den ausgewählten Tab
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split-Ansicht: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Seite wählen
panel-split-pane-choose-tooltip = Neuer Bereich: Seite wählen

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Abgemeldet
panel-feed-offline = Keine Verbindung
panel-feed-service-error = Dienstfehler
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = abgemeldet
panel-feed-offline-described = keine Verbindung
panel-feed-service-error-described = Dienstfehler
panel-feed-sign-in = Anmelden
panel-feed-try-again = Erneut versuchen
panel-feed-updated = Aktualisiert { $ago }.
panel-feed-updated-just-now = Vor weniger als einer Minute aktualisiert.
panel-feed-site-sign-in = Melden Sie sich bei dieser Website an, um die Einträge der Website zu öffnen.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Keine Beiträge
# Any other feed with no items.
panel-feed-empty = Alles erledigt

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Neue Gruppe
panel-drop-create-split = Split erstellen
panel-drop-join-split = Zum Split hinzufügen
panel-drop-merge-splits = Splits zusammenführen
# The split under the pointer is full.
panel-drop-split-full = Maximal { $count } Seiten
panel-drag-tab-count =
    { $count ->
        [one] { $count } Tab
       *[other] { $count } Tabs
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Medien anhalten
panel-media-play = Medien abspielen
panel-media-mute = Stummschalten
panel-media-unmute = Stummschaltung aufheben
panel-media-pause-named = { $name } anhalten
panel-media-play-named = { $name } abspielen
panel-media-mute-named = { $name } stummschalten
panel-media-unmute-named = Stummschaltung für { $name } aufheben
# The last line of a tooltip that names three of the tabs.
panel-media-more = und { $count } weitere
# The card's name.
panel-media-card-label = Aktuelle Wiedergabe
panel-media-go-to-tab = Zum Tab gehen
panel-media-go-to-tab-named = Zum Tab gehen: { $name }, { $place }
panel-media-in-workspace = In { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Position
panel-media-position-value = { $position } von { $length }
panel-media-picture-in-picture = In Bild-im-Bild ansehen
panel-media-toggle-pause = Anhalten
panel-media-toggle-play = Abspielen
panel-media-previous = Vorheriger Titel
panel-media-next = Nächster Titel
panel-media-stop = Stoppen

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pins
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Zum Anheften ablegen
panel-pins-untitled = Unbenannter Pin
# The name a new pin folder starts with.
panel-pins-untitled-folder = Unbenannter Pin-Ordner
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } weiterer Pin
       *[other] { $count } weitere Pins
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Zurück zu { $name }
panel-pins-back-to-saved-page = Zurück zur gespeicherten Seite
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = isoliert
panel-pins-described-isolated = { $description }, isoliert
panel-pins-new-folder = Neuer Pin-Ordner…
panel-pins-menu-reset = Zurück zur gespeicherten Seite
panel-pins-menu-save-current = Aktuelle Seite als diesen Pin speichern
panel-pins-menu-rename = Umbenennen…
panel-pins-menu-edit-address = Adresse bearbeiten…
panel-pins-menu-duplicate = Duplizieren
panel-pins-menu-copy-markdown-link = Markdown-Link kopieren
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Pin anzeigen in
panel-pins-show-folder-in = Ordner anzeigen in
panel-pins-show-in-all = Alles auswählen
panel-pins-show-in-none = Auswahl aufheben
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = In Pin-Ordner verschieben
panel-pins-menu-unload = In den Ruhezustand versetzen
panel-pins-menu-keep-loaded = Wach halten
panel-pins-menu-close-page = Seite schließen (Pin behalten)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Inhalt in die Pin-Zeile verschieben
panel-pins-menu-unpin = Ablösen
panel-pins-menu-move-to-favorites = In Favoriten verschieben
panel-pins-menu-delete = Löschen
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Pin-Ordner erstellen
panel-pins-create-folder-name = Name
panel-pins-create-folder-confirm = Erstellen
# The three below are shown with an Undo button.
panel-pins-deleted = Pin „{ $name }“ gelöscht
panel-pins-moved-to-favorites = „{ $name }“ in Favoriten verschoben
panel-pins-unpinned = „{ $name }“ abgelöst

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Letzte Tabs in { $workspace }
panel-tab-switcher-heading-no-workspace = Letzte Tabs
panel-tab-switcher-next = Nächster
panel-tab-switcher-previous = Vorheriger
panel-tab-switcher-browse = Blättern
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = { $key } loslassen zum Wechseln
panel-tab-switcher-switch = Wechseln
panel-tab-switcher-cancel = Abbrechen
panel-tab-switcher-close-tab = Tab schließen
panel-tab-switcher-close-both = Beide schließen
panel-tab-switcher-close-all = Alle schließen
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } Tab geschlossen
       *[other] { $count } Tabs geschlossen
    }
panel-undo-closed-isolated-tab = Isolierten Tab geschlossen
panel-undo-closed-typed-page = Seite mit eingegebenem Text geschlossen
panel-undo-closed-split = Split geschlossen
panel-undo-deleted-group = Gruppe „{ $name }“ gelöscht
panel-undo-moved-group-to-favorites = Gruppe „{ $name }“ in Favoriten verschoben
panel-undo-pinned-group = Gruppe „{ $name }“ angeheftet
panel-undo-deleted-workspace = Workspace „{ $name }“ gelöscht

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Workspace umbenennen
panel-rename-title-group = Gruppe umbenennen
panel-rename-tab-title = Tab umbenennen
panel-rename-tab-body = Ein Tab ohne Namen zeigt den Titel der Seite.
panel-rename-split-title = Split umbenennen
panel-rename-split-body = Ein Split ohne Namen zeigt die Titel seiner Seiten.
# The label of a name's text field.
panel-name-field = Name
panel-rename-confirm = Umbenennen

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Neuer Workspace
panel-new-group-title = Neue Gruppe
panel-new-feed-title = Neuer Satelliten-Feed
panel-edit-title-workspace = Workspace bearbeiten
panel-edit-title-group = Gruppe bearbeiten
panel-edit-title-tab = Tab bearbeiten
panel-edit-feed-title = Satelliten-Feed bearbeiten
panel-container-create = Erstellen
panel-container-save = Speichern
panel-container-cancel = Abbrechen
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Diesen Workspace isolieren
panel-form-isolate-note = Websites in diesem Workspace erhalten eigene Anmeldungen und sehen Ihre Anmeldungen aus anderen Workspaces nicht.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Inaktive Tabs archivieren
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Hinzufügen…
panel-form-name-empty = Der Name darf nicht leer sein.
panel-edit-agent-color-locked = Agenten-Workspaces behalten die eigene Farbe.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Standard verwenden ({ $choice })
panel-form-colors-overridden = { $extension } überschreibt diese Farben. Die Transparenz gilt weiterhin.
panel-form-color-overridden = { $extension } überschreibt diese Farbe.
panel-form-look-not-saved = Farbe oder Emoji konnte nicht gespeichert werden.
panel-form-not-saved = Ihre Änderungen konnten nicht gespeichert werden.
panel-delete-workspace-confirm = Workspace löschen

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Farbe
panel-color-default = { -brand-short-name }-Standard
panel-color-custom = Benutzerdefinierte Farbe
panel-color-white = Weiß
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, dunkel
panel-color-preset-light = { $color }, hell
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Farbton und Intensität
panel-color-wheel-value = Farbton { $hue }°, Intensität { $intensity } %
# The name of the ring that turns a gradient.
panel-color-angle-label = Verlaufswinkel
panel-color-gradient = Farbverlauf
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Start
panel-color-end = Ende
panel-color-start-label = Startfarbe
panel-color-end-label = Endfarbe
panel-color-add-end = Endfarbe hinzufügen
panel-color-remove-end = Endfarbe entfernen
# A slider that makes the color lighter or darker.
panel-color-shade = Schattierung
# The Shade slider's value.
panel-color-shade-dark = Dunkel { $percent } %
panel-color-shade-light = Hell { $percent } %
panel-color-transparency = Transparenz
# The Transparency slider's value.
panel-color-transparency-value = { $percent } %
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Mit Ihrem Omarchy-Theme beginnen
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = In den Einstellungen ändern

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } ist noch nicht bereit. Der Ordner wurde nicht geändert.
panel-folder-key-not-saved = { -brand-short-name } konnte auf diesem Gerät keinen Sync-Schlüssel speichern. Der Sync-Ordner wurde nicht geändert.
panel-folder-key-found = { -brand-short-name } hat Ihren Sync-Schlüssel aus einer früheren Installation gefunden. Ihre Workspaces werden wieder synchronisiert.
panel-folder-not-found = { -brand-short-name } kann den Ordner nicht finden. Wenn der Ordner auf einem Laufwerk liegt, schließen Sie das Laufwerk an.
panel-folder-not-reached = { -brand-short-name } kann den Ordner nicht erreichen. { -brand-short-name } synchronisiert, sobald der Ordner erreichbar ist.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Mit einem neuen Sync-Schlüssel neu beginnen?
panel-start-over-body = { -brand-short-name } erstellt einen neuen Sync-Schlüssel für dieses Gerät. Andere Geräte synchronisieren nicht mehr, bis Sie jedes andere Gerät erneut hinzufügen. Wenn dieses Gerät noch den alten Sync-Schlüssel hat, löscht { -brand-short-name } die Dateien des alten Sync-Schlüssels aus dem Sync-Ordner.
panel-start-over-confirm = Neu beginnen
panel-restore-not-a-key = Der Text ist kein Backup-Schlüssel. Überprüfen Sie den Backup-Schlüssel.
panel-restore-no-folder = Wählen Sie zuerst den Sync-Ordner.
panel-restore-unreachable = { -brand-short-name } kann den Sync-Ordner nicht erreichen. Versuchen Sie es erneut, sobald der Sync-Ordner erreichbar ist.
panel-restore-mismatch = Der Backup-Schlüssel passt nicht zu den Workspaces im Sync-Ordner.
panel-restore-done = Ihre Workspaces sind wiederhergestellt und werden synchronisiert.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Ein Agent
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Workspace „{ $name }“ löschen?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Der { $count } Tab in diesem Workspace wird ebenfalls geschlossen.
       *[other] Die { $count } Tabs in diesem Workspace werden ebenfalls geschlossen.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Die { $count } Gruppe in diesem Workspace wird ebenfalls geschlossen.
       *[other] Die { $count } Gruppen in diesem Workspace werden ebenfalls geschlossen.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Workspace „{ $name }“ isolieren?
panel-isolate-workspace-body = Websites in diesem Workspace sehen Ihre Anmeldungen aus anderen Workspaces nicht. Jeder Tab im Workspace wird neu geladen, und Sie müssen sich auf Websites, die Sie hier nutzen, erneut anmelden.
panel-isolate-workspace-confirm = Workspace isolieren
panel-share-workspace-title = Isolierung des Workspace „{ $name }“ aufheben?
panel-share-workspace-body = Die Tabs dieses Workspace teilen dann Anmeldungen mit Ihren anderen Workspaces. Jeder Tab im Workspace wird neu geladen, und Anmeldungen und Website-Daten, die nur hier gespeichert sind, werden gelöscht.
panel-share-workspace-confirm = Isolierung aufheben
panel-isolate-tab-title = Diesen Tab isolieren?
panel-isolate-tab-body = Ein isolierter Tab hält Anmeldungen vom Workspace getrennt.
panel-isolate-tab-confirm = Isolieren
# The name of the three choices below.
panel-isolate-tab-sign-ins = Anmeldungen auf { $site }
panel-isolate-tab-sign-ins-move = Anmeldungen auf { $site } in den Tab verschieben
panel-isolate-tab-sign-ins-copy = Anmeldungen auf { $site } in den Tab kopieren
panel-isolate-tab-sign-ins-signed-out = Auf { $site } abgemeldet beginnen
panel-share-tab-title = Isolierung dieses Tabs aufheben?
panel-share-tab-body = Der Tab wird mit den Anmeldungen Ihres Workspace neu geladen, und { -brand-short-name } löscht die eigenen Anmeldungen und Website-Daten des Tabs.
panel-share-tab-confirm = Isolierung aufheben

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Diesen Tab nach „{ $name }“ verschieben?
       *[other] { $count } Tabs nach „{ $name }“ verschieben?
    }
panel-move-across-confirm =
    { $count ->
        [one] Verschieben
       *[other] Tabs verschieben
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] „{ $name }“ ist ein isolierter Workspace, in dem Websites keine Anmeldungen aus Ihren anderen Workspaces sehen. Der Tab wird in „{ $name }“ neu geladen, und Sie müssen sich möglicherweise erneut anmelden.
       *[other] „{ $name }“ ist ein isolierter Workspace, in dem Websites keine Anmeldungen aus Ihren anderen Workspaces sehen. Die Tabs werden in „{ $name }“ neu geladen, und Sie müssen sich möglicherweise erneut anmelden.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Dieser Tab verlässt einen isolierten Workspace und wird in „{ $name }“ mit Ihren Anmeldungen neu geladen. Sie müssen sich möglicherweise erneut anmelden.
       *[other] Die { $count } Tabs verlassen einen isolierten Workspace und werden in „{ $name }“ mit Ihren Anmeldungen neu geladen. Sie müssen sich möglicherweise erneut anmelden.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Dieser Tab wird in „{ $name }“ neu geladen. Der Workspace „{ $name }“ hat getrennte Anmeldungen. Sie müssen sich möglicherweise erneut anmelden.
       *[other] Die { $count } Tabs werden in „{ $name }“ neu geladen. Der Workspace „{ $name }“ hat getrennte Anmeldungen. Sie müssen sich möglicherweise erneut anmelden.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Diesen Tab an { $agent } übergeben?
       *[other] { $count } Tabs an { $agent } übergeben?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } kann den Tab lesen und im Tab handeln.
       *[other] { $agent } kann die Tabs lesen und in den Tabs handeln.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Der Tab behält Ihre Anmeldungen, sodass { $agent } Ihre Anmeldungen nutzen kann.
       *[other] Die Tabs behalten Ihre Anmeldungen, sodass { $agent } Ihre Anmeldungen nutzen kann.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Der Tab wird in einem Workspace mit getrennten Anmeldungen neu geladen, sodass { $agent } Ihre Anmeldungen nicht nutzen kann.
       *[other] Die Tabs werden in einem Workspace mit getrennten Anmeldungen neu geladen, sodass { $agent } Ihre Anmeldungen nicht nutzen kann.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Der Tab wird mit Ihren Anmeldungen neu geladen, sodass { $agent } Ihre Anmeldungen nutzen kann.
       *[other] Die Tabs werden mit Ihren Anmeldungen neu geladen, sodass { $agent } Ihre Anmeldungen nutzen kann.
    }
panel-hand-over-confirm = Übergeben
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Seiten einbeziehen, die Sie zuvor in diesem Tab besucht haben
       *[other] Seiten einbeziehen, die Sie zuvor in diesen Tabs besucht haben
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] { $agent } erlauben, Markup-Notizen auf der Website dieser Seite zu lesen und hinzuzufügen
       *[other] { $agent } erlauben, Markup-Notizen auf den Websites dieser Seiten zu lesen und hinzuzufügen
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Gruppe „{ $name }“ löschen?
panel-delete-group-body-tabs =
    { $count ->
        [one] Behalten oder schließen Sie den Tab in der Gruppe.
       *[other] Behalten oder schließen Sie die { $count } Tabs in der Gruppe.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Tab behalten
       *[other] Tabs behalten
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Tab schließen
       *[other] Tabs schließen
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Behalten oder löschen Sie die Gruppe in der Gruppe.
       *[other] Behalten oder löschen Sie die { $count } Gruppen in der Gruppe.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Gruppe behalten
       *[other] Gruppen behalten
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Gruppe löschen
       *[other] Gruppen löschen
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Behalten oder löschen Sie den { $tabs } Tab und die { $groups } Gruppe in der Gruppe.
               *[other] Behalten oder löschen Sie den { $tabs } Tab und die { $groups } Gruppen in der Gruppe.
            }
       *[other]
            { $groups ->
                [one] Behalten oder löschen Sie die { $tabs } Tabs und die { $groups } Gruppe in der Gruppe.
               *[other] Behalten oder löschen Sie die { $tabs } Tabs und die { $groups } Gruppen in der Gruppe.
            }
    }
panel-delete-group-keep-all = Alle behalten
panel-delete-group-delete-all = Alle löschen

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Dieses Gerät synchronisiert mit Ihren anderen Geräten.
panel-pairing-failed =
    { $verb ->
        [Setup] Einrichtung fehlgeschlagen: { $reason }
        [Restore] Wiederherstellung fehlgeschlagen: { $reason }
       *[Join] Hinzufügen fehlgeschlagen: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } kann Ihren Sync-Ordner nicht erreichen.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } benötigt Zugriff auf den Schlüsselbund.
        [win] { -brand-short-name } benötigt Zugriff auf die Anmeldeinformationsverwaltung von Windows.
       *[other] { -brand-short-name } benötigt Ihren Schlüsselbund.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } kann den gespeicherten Sync-Schlüssel auf diesem Gerät nicht entsperren.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = Wählen Sie zuerst einen Sync-Ordner.
panel-pairing-reason-own-unreadable = { -brand-short-name } kann die Workspaces auf diesem Gerät nicht lesen.
panel-pairing-try-again = Erneut versuchen
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Zugriff erlauben
panel-pairing-send-report = Bericht senden…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Die Dateien in Ihrem Sync-Ordner sind zu groß zum Synchronisieren.
panel-synced-never = Noch nicht synchronisiert
panel-synced-now = Gerade synchronisiert
panel-synced-minutes =
    { $count ->
        [one] Synchronisiert vor { $count } Minute
       *[other] Synchronisiert vor { $count } Minuten
    }
panel-synced-hours =
    { $count ->
        [one] Synchronisiert vor { $count } Stunde
       *[other] Synchronisiert vor { $count } Stunden
    }
panel-synced-days =
    { $count ->
        [one] Synchronisiert vor { $count } Tag
       *[other] Synchronisiert vor { $count } Tagen
    }
panel-last-synced-now = Zuletzt gerade eben synchronisiert
panel-last-synced-minutes =
    { $count ->
        [one] Zuletzt vor { $count } Minute synchronisiert
       *[other] Zuletzt vor { $count } Minuten synchronisiert
    }
panel-last-synced-hours =
    { $count ->
        [one] Zuletzt vor { $count } Stunde synchronisiert
       *[other] Zuletzt vor { $count } Stunden synchronisiert
    }
panel-last-synced-days =
    { $count ->
        [one] Zuletzt vor { $count } Tag synchronisiert
       *[other] Zuletzt vor { $count } Tagen synchronisiert
    }
panel-sync-syncing = Wird synchronisiert…
panel-sync-private-window = Tabs in privaten Fenstern werden weder gespeichert noch synchronisiert.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Tabs in automatisierten Fenstern werden weder gespeichert noch synchronisiert.
# The footer has room for a few words.
panel-sync-footer-stopped = Sync gestoppt
panel-sync-footer-unreachable = Sync-Ordner nicht erreichbar
panel-sync-footer-check-devices = Geräte überprüfen
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Schließen
panel-sync-off-title = Sync ist deaktiviert
panel-sync-stopped-title = Sync gestoppt
panel-sync-joining-title = Warten auf den Sync-Schlüssel
panel-sync-folder-missing-title = { $name } nicht gefunden
panel-sync-folder-missing-title-unnamed = Sync-Ordner nicht gefunden
panel-sync-folder-gone-title = Die Dateien von { -brand-short-name } fehlen in { $name }
panel-sync-folder-gone-title-unnamed = Die Dateien von { -brand-short-name } fehlen im Sync-Ordner
panel-sync-folder-denied-title = Kein Zugriff auf den Sync-Ordner
panel-sync-folder-sign-in-title = Anmeldung beim Sync-Ordner nicht möglich
panel-sync-unpaired-title = Ein anderes Gerät verwendet { $name }
panel-sync-unpaired-title-unnamed = Ein anderes Gerät verwendet den Sync-Ordner
panel-sync-newer-title = Synchronisation mit einem anderen Gerät nicht möglich
panel-sync-newer-own-title = Dieses Gerät kann nicht synchronisieren
panel-sync-clock-ahead-title = Die Uhr von { $device } geht vor
panel-sync-clocks-title = Uhren Ihrer Geräte überprüfen
panel-sync-key-unreadable-title = Sync benötigt Zugriff
panel-sync-offline-title = { $name } nicht erreichbar
panel-sync-offline-title-unnamed = Sync-Ordner nicht erreichbar
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Der Sync-Helfer von { -brand-short-name } reagiert nicht

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Sie können die Sync-Einstellungen nicht ändern, solange jedes offene Fenster privat ist
panel-sync-not-ready-title = Die Sync-Einstellungen erscheinen, sobald { -brand-short-name } ein Fenster geöffnet hat
# Shown while a sync folder the user chose is set up.
panel-sync-working = Synchronisation mit { $name } wird eingerichtet…
panel-sync-no-folder-detail = Ihre Workspaces sind nur auf diesem Gerät. Wählen Sie zum Synchronisieren einen Ordner, den jedes Gerät erreichen kann.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Ihre Workspaces bleiben auf diesem Gerät. { -brand-short-name } synchronisiert wieder, sobald { $name } erreichbar ist.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Ihre Workspaces bleiben auf diesem Gerät. { -brand-short-name } synchronisiert, sobald { $name } erreichbar ist.
panel-sync-helper-detail = Ihre Workspaces bleiben auf diesem Gerät, während { -brand-short-name } es weiter versucht.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Schließen Sie das Laufwerk mit { $name } an, oder wählen Sie „Ändern…“, um { $name } am neuen Ort zu wählen.
panel-sync-folder-gone-detail = Wenn Sie { $name } verschoben haben, wählen Sie den Ordner am neuen Ort. Andernfalls richten Sie { $name } neu ein.
panel-sync-folder-denied-page-title = { -brand-short-name } kann { $name } nicht öffnen
panel-sync-folder-denied-detail = { -brand-short-name } benötigt die Berechtigung, in { $name } zu lesen und zu schreiben.
panel-sync-sign-in-cloud-title = Erneut bei { $service } anmelden
panel-sync-sign-in-cloud-detail = { $service } akzeptiert die Anmeldung von { -brand-short-name } nicht mehr. Dieses Gerät kann erst wieder synchronisieren, wenn Sie sich erneut bei { $service } anmelden.
panel-sync-sign-in-server-title = Der { $server }-Server hat die Anmeldung nicht akzeptiert
panel-sync-sign-in-server-detail = Überprüfen Sie Benutzername und Passwort für den { $server }-Server.
panel-sync-too-large-detail = Die Dateien in { $name } sind zu groß zum Synchronisieren. Wählen Sie einen anderen Ordner.
panel-sync-key-gone-title = Sync ist auf diesem Gerät deaktiviert
panel-sync-key-gone-detail = Dieses Gerät hat keinen Sync-Schlüssel für die Workspaces in { $name }. Ihre Workspaces sind auf diesem Gerät sicher.
panel-sync-key-sealed-title = { -brand-short-name } kann den gespeicherten Sync-Schlüssel auf diesem Gerät nicht entsperren
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Der Schlüsselbund-Eintrag, der öffnet, was { -brand-short-name } auf diesem Gerät gespeichert hat, fehlt oder gehört zu einer anderen Kopie von { -brand-short-name }. Deshalb ist Sync auf diesem Gerät deaktiviert.
        [win] Der Eintrag der Anmeldeinformationsverwaltung von Windows, der öffnet, was { -brand-short-name } auf diesem Gerät gespeichert hat, fehlt oder gehört zu einer anderen Kopie von { -brand-short-name }. Deshalb ist Sync auf diesem Gerät deaktiviert.
       *[other] Der Schlüsselbund-Eintrag, der öffnet, was { -brand-short-name } auf diesem Gerät gespeichert hat, fehlt oder gehört zu einer anderen Kopie von { -brand-short-name }. Deshalb ist Sync auf diesem Gerät deaktiviert.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Sync benötigt Zugriff auf den Schlüsselbund
        [win] Sync benötigt Zugriff auf die Anmeldeinformationsverwaltung
       *[other] Sync benötigt den Schlüsselbund
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Wählen Sie „Immer erlauben“, wenn macOS fragt.
        [win] Versuchen Sie es erneut oder starten Sie dieses Gerät neu.
       *[other] Entsperren Sie den Schlüsselbund, wenn Sie dazu aufgefordert werden.
    }
panel-sync-joining-detail = Dieses Gerät benötigt den Sync-Schlüssel für { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Das andere Gerät hat einen anderen Sync-Schlüssel. Gehen Sie auf dem anderen Gerät zu Einstellungen › Synchronisation und Geräte › Gerät hinzufügen. Geben Sie dann den Code auf diesem Gerät ein.
panel-sync-newer-device-detail = Auf { $device } läuft eine neuere Version von { -brand-short-name }. Deshalb kann dieses Gerät nicht mit { $device } synchronisieren. Aktualisieren Sie { -brand-short-name } auf diesem Gerät.
panel-sync-newer-devices-detail = Auf { $devices } läuft eine neuere Version von { -brand-short-name }. Deshalb kann dieses Gerät nicht mit der neueren Version synchronisieren. Aktualisieren Sie { -brand-short-name } auf diesem Gerät.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Auf einem anderen Gerät läuft eine neuere Version von { -brand-short-name }. Deshalb kann dieses Gerät nicht mit der neueren Version synchronisieren. Aktualisieren Sie { -brand-short-name } auf diesem Gerät.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Eine neuere Version von { -brand-short-name } hat die Workspaces auf diesem Gerät gespeichert. Aktualisieren Sie { -brand-short-name } auf diesem Gerät, um weiter zu synchronisieren.
panel-sync-clock-ahead-detail = Stellen Sie auf { $device } die richtige Uhrzeit ein.
panel-sync-clocks-detail = Prüfen Sie auf jedem Ihrer Geräte, ob die Uhr die richtige Uhrzeit zeigt.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Details anzeigen
panel-sync-now = Jetzt synchronisieren
panel-sync-try-again = Erneut versuchen
panel-sync-enter-code = Code eingeben…
panel-sync-restore = Aus Sicherung wiederherstellen…
panel-sync-choose-folder = Ordner wählen…
panel-sync-choose-another = Anderen Ordner wählen…
panel-sync-set-up-again = Ordner neu einrichten
panel-sync-sign-in-cloud-action = Bei { $service } anmelden…
panel-sync-edit-connection = Verbindung bearbeiten…
panel-sync-start-over = Mit neuem Sync-Schlüssel neu beginnen…
panel-sync-dismiss = Schließen
panel-sync-check-updates = Nach Updates suchen…
panel-sync-stop-label = Synchronisation beenden
panel-sync-stop-title = Synchronisation mit { $name } beenden?
panel-sync-stop-body = Ihre Workspaces bleiben auf diesem Gerät. Dieses Gerät synchronisiert nicht mehr, bis Sie wieder einen Sync-Ordner wählen.
panel-sync-stop-body-server = Ihre Workspaces bleiben auf diesem Gerät. Dieses Gerät synchronisiert nicht mehr, bis Sie wieder einen Sync-Ordner wählen. { -brand-short-name } vergisst außerdem die Anmeldung für den { $server }-Server.
panel-sync-stop-body-cloud = Ihre Workspaces bleiben auf diesem Gerät. Dieses Gerät synchronisiert nicht mehr, bis Sie wieder einen Sync-Ordner wählen. { -brand-short-name } vergisst außerdem die Anmeldung bei { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Ihr Datenträger ist voll.
panel-local-cause-denied = { -brand-short-name } hat keine Berechtigung, im eigenen Profil zu speichern.
panel-local-cause-disk = Es gibt ein Problem mit Ihrem Datenträger.
