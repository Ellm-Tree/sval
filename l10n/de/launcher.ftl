# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Offene Tabs
launcher-section-favorites =
    .label = Pins und Favoriten
launcher-section-history =
    .label = Chronik
launcher-section-suggestions =
    .label = Suchvorschläge

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Zuletzt verwendete Tabs

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Häufig besuchte Websites

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Letzte Suchen

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Rechner
launcher-section-convert =
    .label = Umrechnen
launcher-section-date =
    .label = Datum
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Suche
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Letzte Berechnungen

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, in { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name }-Befehle

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Zu { $name } gehen
launcher-command-go-to-workspace-synonyms = workspace, arbeitsbereich, wechseln, switch
launcher-command-go-to-workspace-description = Die Tabs des Workspace in diesem Fenster anzeigen
launcher-command-next-workspace = Nächster Workspace
launcher-command-next-workspace-synonyms = workspace wechseln, arbeitsbereich, weiter, vor, space
launcher-command-next-workspace-description = Den nächsten Workspace Ihrer Liste in diesem Fenster anzeigen
launcher-command-previous-workspace = Vorheriger Workspace
launcher-command-previous-workspace-synonyms = workspace wechseln, arbeitsbereich, zurück, space
launcher-command-previous-workspace-description = Den vorherigen Workspace Ihrer Liste in diesem Fenster anzeigen
launcher-command-new-workspace = Neuer Workspace
launcher-command-new-workspace-synonyms = workspace hinzufügen, workspace erstellen, workspace anlegen, arbeitsbereich, space
launcher-command-new-workspace-description = Einen leeren Workspace für neue Tabs anlegen
launcher-command-rename-workspace = Workspace umbenennen
launcher-command-rename-workspace-synonyms = workspace bearbeiten, arbeitsbereich, name, farbe, emoji
launcher-command-rename-workspace-description = Name, Farbe und Emoji dieses Workspace ändern
launcher-command-move-tab = Diesen Tab verschieben nach…
launcher-command-move-tab-synonyms = tab senden, tab verschieben, workspace, arbeitsbereich
launcher-command-move-tab-description = Den aktuellen Tab in einen anderen Workspace verschieben
launcher-command-rename-tab = Diesen Tab umbenennen
launcher-command-rename-tab-synonyms = name, titel, beschriftung
launcher-command-rename-tab-description = Dem Tab einen eigenen Namen geben
launcher-command-remove-tab-name = Namen dieses Tabs entfernen
launcher-command-remove-tab-name-synonyms = name löschen, name zurücksetzen, umbenennen rückgängig, seitentitel, titel verwenden
launcher-command-remove-tab-name-description = Auf dem Tab wieder den Titel der Seite anzeigen
launcher-command-pin = Diesen Tab anheften
launcher-command-pin-synonyms = pin, anpinnen, behalten, festmachen
launcher-command-pin-description = Den Tab zu einem Pin über Ihren Tabs in jedem Workspace machen
launcher-command-pin-here = Diesen Tab an diesen Workspace anheften
launcher-command-pin-here-synonyms = pin, anpinnen, behalten, festmachen, nur hier, dieser workspace
launcher-command-pin-here-description = Den Tab zu einem Pin über Ihren Tabs nur in diesem Workspace machen
launcher-command-unpin = Diesen Pin in die Favoriten verschieben
launcher-command-unpin-synonyms = ablösen, pin entfernen, lösen, favorit, lesezeichen
launcher-command-unpin-description = Den Pin entfernen und die Seite in den Favoriten behalten
launcher-command-add-favorite = Zu Favoriten hinzufügen
launcher-command-add-favorite-synonyms = lesezeichen, bookmark, stern, favorit, seite speichern
launcher-command-add-favorite-description = Die Seite in Ihren Favoriten speichern
launcher-command-manage-favorites = Favoriten verwalten
launcher-command-manage-favorites-synonyms = lesezeichen, ordnen, organisieren, favoriten bearbeiten, bibliothek
launcher-command-manage-favorites-description = Viele Favoriten auf einmal verschieben, umbenennen und löschen
launcher-command-copy-address = Adresse kopieren
launcher-command-copy-address-synonyms = url, link, link kopieren
launcher-command-copy-address-description = Die Adresse der Seite in die Zwischenablage kopieren
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Adresse kopiert
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Adressen kopiert
launcher-command-copy-clean-address = Bereinigte Adresse kopieren
launcher-command-copy-clean-address-synonyms = url, link, link kopieren, sauberer link, bereinigen, säubern, tracking, utm
launcher-command-copy-clean-address-description = Die Adresse der Seite ohne Tracking-Parameter kopieren
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Bereinigte Adresse kopiert
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Bereinigte Adressen kopiert
launcher-command-copy-markdown-link = Markdown-Link kopieren
launcher-command-copy-markdown-link-synonyms = md, link, link kopieren, titel
launcher-command-copy-markdown-link-description = Titel und Adresse der Seite als Markdown-Link kopieren
launcher-command-unload-tab = Diesen Tab in den Ruhezustand versetzen
launcher-command-unload-tab-synonyms = entladen, speicher, freigeben, schlafen, schlafen legen, suspend, verwerfen
launcher-command-unload-tab-description = Den Speicher des Tabs freigeben, bis Sie zum Tab zurückkehren
launcher-command-keep-tab-loaded = Diesen Tab wach halten
launcher-command-keep-tab-loaded-synonyms = geladen lassen, nie schlafen, kein ruhezustand, speicher, hintergrund
launcher-command-keep-tab-loaded-description = { -brand-short-name } daran hindern, den Tab in den Ruhezustand zu versetzen
launcher-command-let-tab-unload = Ruhezustand für diesen Tab zulassen
launcher-command-let-tab-unload-synonyms = wach halten, geladen lassen, schlafen, speicher, entladen
launcher-command-let-tab-unload-description = Zulassen, dass { -brand-short-name } den Tab in den Ruhezustand versetzt, um Speicher zu sparen
launcher-command-duplicate = Tab klonen
launcher-command-duplicate-synonyms = tab kopieren, duplizieren, verdoppeln, tab
launcher-command-duplicate-description = Eine zweite Kopie der Seite in einem neuen Tab öffnen
launcher-command-archive = Diesen Tab archivieren
launcher-command-archive-synonyms = weglegen, archiv, inaktiv, später
launcher-command-archive-description = Den Tab nach Chronik › Archivierte Tabs verschieben
launcher-command-reopen-tab = Geschlossenen Tab wiederherstellen
launcher-command-reopen-tab-synonyms = schließen rückgängig, tab wiederherstellen, geschlossener tab, wieder öffnen
launcher-command-reopen-tab-description = Den zuletzt geschlossenen Tab zurückholen
launcher-command-mute = Tab stummschalten
launcher-command-mute-synonyms = ton, audio, stumm, leise, ruhe
launcher-command-mute-description = Den Ton des Tabs ausschalten
launcher-command-unmute = Stummschaltung für Tab aufheben
launcher-command-unmute-synonyms = ton, audio, laut
launcher-command-unmute-description = Den Ton des Tabs wieder einschalten
launcher-command-reader-view = Leseansicht
launcher-command-reader-view-synonyms = lesen, artikel, lesemodus
launcher-command-reader-view-description = Den Artikel ohne den Rest der Website anzeigen
launcher-command-split-with = Split mit…
launcher-command-split-with-synonyms = teilen, kacheln, nebeneinander, bereich, split-ansicht, geteilte ansicht
launcher-command-split-with-description = Den Tab neben einem anderen Tab in einem Split anzeigen
launcher-command-close-split = Split schließen
launcher-command-close-split-synonyms = trennen, split auflösen, split beenden
launcher-command-close-split-description = Den Split in einzelne Tabs trennen
launcher-command-swap-panes = Bereiche tauschen
launcher-command-swap-panes-synonyms = umkehren, vertauschen, wechseln, split
launcher-command-swap-panes-description = Die Seiten tauschen, auf denen die beiden Tabs des Splits stehen
launcher-command-toggle-panel = Workspace-Leiste anzeigen oder ausblenden
launcher-command-toggle-panel-synonyms = sidebar, seitenleiste, leiste, workspace-leiste, tabs
launcher-command-toggle-panel-description = Die Liste Ihrer Tabs am Fensterrand anzeigen oder ausblenden
launcher-command-enter-full-screen = Vollbild aktivieren
launcher-command-enter-full-screen-synonyms = vollbild, fullscreen, präsentation
launcher-command-enter-full-screen-description = Den ganzen Bildschirm mit dem Fenster füllen
launcher-command-exit-full-screen = Vollbild beenden
launcher-command-exit-full-screen-synonyms = vollbild, fullscreen, verlassen, wiederherstellen
launcher-command-exit-full-screen-description = Das Fenster vom Vollbild wieder verkleinern
launcher-command-create-markup = Markup erstellen
launcher-command-create-markup-synonyms = markup, anmerken, anmerkung, markieren, hervorheben, notiz, notizen, kommentar, to-do, todo, aufgabe, feedback
launcher-command-create-markup-description = Text hervorheben und To-dos und Kommentare an diese Seite anheften
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Link mit Markup-Notizen kopiert
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Diese Seite hat zu viele Notizen oder Antworten zum Teilen
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } kann von einer Seite bis zu { $notes } Notizen und { $replies } Antworten teilen.
launcher-command-exit-markup = Markup beenden
launcher-command-exit-markup-synonyms = markup, anmerken, markieren, fertig, verlassen
launcher-command-exit-markup-description = Den Markup-Modus auf dieser Seite verlassen
launcher-command-enter-zero-g = Zero-G aktivieren
launcher-command-enter-zero-g-synonyms = zero g, zerog, schwebende adressleiste, immersiv, ablenkungsfrei, fokus, glas
launcher-command-enter-zero-g-description = Die Workspace-Leiste ausblenden und die Adressleiste über der Seite schweben lassen
launcher-command-exit-zero-g = Zero-G beenden
launcher-command-exit-zero-g-synonyms = zero g, zerog, schwebende adressleiste, verlassen, wiederherstellen, symbolleiste
launcher-command-exit-zero-g-description = Symbolleiste und Workspace-Leiste wieder so anzeigen wie vor Zero-G
launcher-command-site-privacy = Datenschutz und Sicherheit
launcher-command-site-privacy-synonyms = website, tracker, berechtigungen, schild, schutz, schutzmaßnahmen
launcher-command-site-privacy-description = Sehen, was { -brand-short-name } auf der Website blockiert, und die Schutzmaßnahmen für die Website ändern
launcher-command-site-settings = Website-Einstellungen
launcher-command-site-settings-synonyms = berechtigungen, kamera, mikrofon, standort, benachrichtigungen, medien, automatische wiedergabe, autoplay, javascript
launcher-command-site-settings-description = Wählen, was die Website verwenden darf, etwa die Kamera und Ihren Standort
launcher-command-style-site = Colorshift für diese Website
launcher-command-style-site-synonyms = colorshift, stil, farben, dunkler modus, dark mode, schriftart, theme, aussehen, erscheinungsbild
launcher-command-style-site-description = Farben und Schriftarten der Website ändern
launcher-command-clear-site-data = Website-Daten löschen
launcher-command-clear-site-data-synonyms = cookies, abmelden, website vergessen
launcher-command-clear-site-data-description = Cookies und gespeicherte Daten der Website löschen
launcher-command-block-javascript = JavaScript blockieren
launcher-command-block-javascript-description = Skripte auf der Website nicht mehr ausführen lassen
launcher-command-allow-javascript = JavaScript erlauben
launcher-command-allow-javascript-description = Skripte auf der Website wieder ausführen lassen
launcher-command-javascript-synonyms = js, skripte, scripts, javascript
launcher-command-give-back = Workspace zurückgeben
launcher-command-give-back-synonyms = agent, ki, steuerung zurückgeben, kontrolle
launcher-command-give-back-description = Den Workspace an den Agenten zurückgeben, von dem Sie die Steuerung übernommen haben
launcher-command-agent-settings = Einstellungen für Agentenzugriff
launcher-command-agent-settings-synonyms = agenten, ki, mcp, kopplung, koppeln
launcher-command-agent-settings-description = Agentenzugriff aktivieren, KI-Apps verbinden und wählen, was jeder gekoppelte Agent tun darf
launcher-command-settings-general = Einstellungen › Allgemein
launcher-command-settings-general-description = { -brand-short-name } als Standardbrowser festlegen und Startseite, Sprachen und Leistung ändern
launcher-command-settings-appearance = Einstellungen › Erscheinungsbild
launcher-command-settings-appearance-description = Theme, Fensterlayout, Adressleiste, Zoom, Schriftarten und Kontrast ändern
launcher-command-settings-tabs = Einstellungen › Tabs
launcher-command-settings-tabs-description = Ändern, wann inaktive Tabs archiviert werden und wie Sie zwischen Tabs wechseln
launcher-command-settings-links = Einstellungen › Links
launcher-command-settings-links-description = Wählen, wo Links aus anderen Apps und Links in Seiten geöffnet werden
launcher-command-settings-search = Einstellungen › Suche und Launcher
launcher-command-settings-search-description = Suchmaschine wählen und festlegen, was der Launcher vorschlägt
launcher-command-settings-downloads = Einstellungen › Downloads
launcher-command-settings-downloads-description = Wählen, wo Dateien gespeichert werden und womit jeder Dateityp geöffnet wird
launcher-command-settings-privacy = Einstellungen › Privatsphäre und Schutz
launcher-command-settings-privacy-description = Blockierung von Werbung und Trackern, Fingerprinting-Schutz und sichere Verbindungen ändern
launcher-command-settings-history = Einstellungen › Chronik und Daten
launcher-command-settings-history-description = Wählen, was { -brand-short-name } sich merkt, und Cookies und Website-Daten löschen
launcher-command-settings-passwords = Einstellungen › Passwörter
launcher-command-settings-passwords-description = Passwort-Manager wählen und Sicherheitsschlüssel verwalten
launcher-command-settings-sites = Einstellungen › Websites
launcher-command-settings-sites-description = Sehen und ändern, was jede Website verwenden darf
launcher-command-settings-sync = Einstellungen › Synchronisation und Geräte
launcher-command-settings-sync-description = Workspaces synchronisieren und Ihre Geräte ansehen
launcher-command-settings-keyboard = Einstellungen › Tastenkombinationen
launcher-command-settings-keyboard-description = Tastenkombinationen von { -brand-short-name } ansehen und ändern
launcher-command-settings-synonyms = einstellungen, präferenzen, optionen, preferences
launcher-command-downloads = Downloads
launcher-command-downloads-synonyms = dateien, heruntergeladen
launcher-command-downloads-description = Die heruntergeladenen Dateien ansehen
launcher-command-extensions = Erweiterungen
launcher-command-extensions-synonyms = add-ons, addons, plugins, extensions
launcher-command-extensions-description = Erweiterungen hinzufügen, entfernen und einrichten
launcher-command-new-peek = Neues Peek-Fenster
launcher-command-new-peek-synonyms = peek, wegwerf, temporär, vorübergehend
launcher-command-new-peek-description = Einen leeren Peek für eine Seite öffnen, die Sie nicht in einem Workspace behalten
launcher-command-private-window = Neues privates Fenster
launcher-command-private-window-synonyms = inkognito, incognito, privater modus, privat
launcher-command-private-window-description = Surfen, ohne dass Chronik oder Cookies nach dem Schließen des Fensters erhalten bleiben
launcher-command-print = Drucken
launcher-command-print-synonyms = drucker
launcher-command-print-description = Die Seite an einen Drucker senden
launcher-command-save-pdf = Als PDF speichern
launcher-command-save-pdf-synonyms = pdf, exportieren, export
launcher-command-save-pdf-description = Die Druckvorschau öffnen, eingestellt auf das Speichern der Seite als PDF
launcher-command-screenshot = Bildschirmfoto aufnehmen
launcher-command-screenshot-synonyms = screenshot, aufnahme, aufnehmen, bildschirm
launcher-command-screenshot-description = Die ganze Seite oder einen Teil der Seite als Bild aufnehmen
launcher-command-translate = Text übersetzen
launcher-command-translate-synonyms = sprache, übersetzung
launcher-command-translate-description = Einen Tab öffnen, der Text übersetzt, den Sie eingeben oder einfügen
launcher-command-clear-history = Chronik löschen
launcher-command-clear-history-synonyms = verlauf löschen, verlauf, vergessen, cache, cookies
launcher-command-clear-history-description = Wählen, welche Teile von Chronik, Cookies und Cache gelöscht werden
launcher-command-restart = { -brand-short-name } neu starten
launcher-command-restart-synonyms = neustart, neu starten, reboot
launcher-command-restart-description = { -brand-short-name } schließen und mit Ihren Tabs wieder öffnen
launcher-command-inspect = Seite untersuchen
launcher-command-inspect-synonyms = devtools, entwicklerwerkzeuge, inspektor
launcher-command-inspect-description = Die Entwicklerwerkzeuge für die Seite öffnen
launcher-command-view-source = Seitenquelltext anzeigen
launcher-command-view-source-synonyms = quelltext, quellcode, html
launcher-command-view-source-description = Das HTML der Seite anzeigen
launcher-command-color-picker = Farbwähler
launcher-command-color-picker-synonyms = farbe, farbpipette, pipette
launcher-command-color-picker-description = Eine Farbe von einer beliebigen Stelle der Seite aufnehmen
launcher-command-history = Chronik
launcher-command-history-synonyms = verlauf, besucht, besuchte seiten, archiv
launcher-command-history-description = Die besuchten Seiten durchsuchen

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Workspace wählen
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Tab wählen
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Tabs
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Aktuell
launcher-choice-new-workspace = Neuer Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Neuer Workspace „{ $name }“…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Zurück
    .title = Zurück

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Öffnen
launcher-hint-search = Suchen
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = In neuem Tab öffnen
launcher-hint-search-new-tab = In neuem Tab suchen
launcher-hint-switch-tab = Zum Tab wechseln
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Zu { $workspace } wechseln
launcher-hint-pin = Zum Pin gehen
launcher-hint-favorite = Zum Favoriten gehen
launcher-hint-run = Ausführen
launcher-hint-choose = Wählen
launcher-hint-move-here = Hierher verschieben
launcher-hint-split = Teilen
launcher-hint-create = Erstellen
# On the answer card, which Enter copies.
launcher-hint-copy = Kopieren
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Verwenden

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Wählen
launcher-foot-open = Öffnen
launcher-foot-new-tab = Neuer Tab
launcher-foot-new-peek = Neuer Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Workspace in neuem Fenster öffnen
launcher-foot-split = Teilen
launcher-foot-split-with-tab = Mit diesem Tab teilen
launcher-foot-remove = Entfernen
launcher-foot-runs-anywhere = Führt diesen Befehl von überall aus
launcher-foot-no-shortcut = Keine Tastenkombination
launcher-foot-opens-list = Öffnet eine Liste
launcher-foot-back = Zurück
launcher-foot-close = Schließen
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Andere Darstellungen
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Letzte Berechnungen

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Kopieren
    .aria-label = Ergebnis kopieren
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Kopiert
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Vervollständigen Sie die Rechnung, um das Ergebnis zu aktualisieren

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binär
launcher-answer-form-fraction = Bruch
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Gerundet
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Wiss.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Wochen
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Arbeitstage

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Länge
launcher-answer-kind-mass = Gewicht
launcher-answer-kind-speed = Geschwindigkeit
launcher-answer-kind-angle = Winkel
launcher-answer-kind-force = Kraft
launcher-answer-kind-temperature = Temperatur
launcher-answer-kind-timezone = Zeitzone
launcher-answer-kind-data = Datenmenge

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] Tag
       *[other] Tage
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } Woche
       *[other] { $weeks } Wochen
    }, { $days ->
        [one] { $days } Tag
       *[other] { $days } Tage
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, im Workspace von { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Suchen, zu einem Tab gehen oder einen Befehl ausführen

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Launcher öffnen
launcher-keys-new-tab = In neuem Tab öffnen
launcher-keys-new-peek = In einem Peek öffnen
launcher-keys-split = Neben diesem Tab in einem Split öffnen

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tipp: Drücken Sie <kbd>{ $key }</kbd>, um zu suchen, Tabs zu wechseln oder einen Befehl auszuführen.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Wählen Sie, was der Launcher beim Tippen auflistet und wie viele Zeilen jeder Abschnitt bekommt. Ziehen Sie eine Zeile, um die Reihenfolge zu ändern.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Zeilen für { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } sendet, was Sie eingeben, an Ihre Standardsuchmaschine.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Was { -brand-short-name } tun kann, zum Beispiel „Neuer Workspace“ oder „Bereinigte Adresse kopieren“.
# The switch under Search suggestions.
launcher-settings-private = Suchvorschläge auch in privaten Fenstern anzeigen
