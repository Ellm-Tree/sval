# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Anderer Browser
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (vollständige Daten)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Unbenannter Workspace
export-untitled-group = Unbenannte Gruppe
# The title of the window that picks where to save the file.
export-pick-title = Exportieren
# The names of the file, before its extension.
export-file-name = { -brand-short-name } für { $browser } { $day }
export-file-name-complete = { -brand-short-name }-Daten { $day }
export-failed = Die Datei konnte nicht gespeichert werden. Versuchen Sie einen anderen Ort.
export-saved = Gespeichert.
export-done = Fertig
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = In einen anderen Browser exportieren
export-lede = Jeder Workspace wird zu einem Lesezeichenordner, und die Favoriten kommen in die Favoritenleiste des neuen Browsers.
export-targets-label = Der Browser, zu dem Sie wechseln
export-choices-label = Was exportiert werden soll
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favoriten
export-history = Chronik
# Shown when export-target-complete is chosen.
export-complete-note = Die Datei enthält alles, was { -brand-short-name } auf diesem Gerät speichert, entschlüsselt als einfaches JSON: Workspaces, Favoriten, Chronik und Einstellungen. Die Datei enthält keinen Schlüssel.
export-cancel = Abbrechen
# The button that picks where to save the file.
export-confirm = Exportieren…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Wählen Sie in Chrome „Lesezeichen und Listen“ › „Lesezeichen und Einstellungen importieren“, dann „HTML-Datei mit Lesezeichen“ und anschließend diese Datei.
export-notice-edge = Öffnen Sie in Edge „Einstellungen“ › „Profile“ › „Browserdaten importieren“, wählen Sie „Favoriten oder Lesezeichen-HTML-Datei“ und anschließend diese Datei.
export-notice-edge-open = Um einen Workspace als Tab-Gruppe zu öffnen, klicken Sie mit der rechten Maustaste auf den Ordner des Workspace und wählen Sie „Alle in neuer Tabgruppe öffnen“. Um aus dem Workspace einen Edge-Arbeitsbereich zu machen, öffnen Sie den Ordner in einem neuen Fenster und wählen Sie „Arbeitsbereich erstellen“.
export-notice-brave = Wählen Sie in Brave „Lesezeichen“ › „Lesezeichen und Einstellungen importieren“, dann „HTML-Datei mit Lesezeichen“ und anschließend diese Datei.
export-notice-vivaldi = Wählen Sie in Vivaldi „Datei“ › „Aus Anwendungen oder Dateien importieren“, dann „HTML-Datei mit Lesezeichen“ und anschließend diese Datei.
export-notice-opera = Öffnen Sie in Opera „Einstellungen“ › „Lesezeichen und Einstellungen importieren“, wählen Sie „HTML-Datei mit Lesezeichen“ und anschließend diese Datei.
export-notice-arc = Arc importiert nur aus einem anderen Browser. Importieren Sie diese Datei daher zuerst in Chrome: „Lesezeichen und Listen“ › „Lesezeichen und Einstellungen importieren“ › „HTML-Datei mit Lesezeichen“. Importieren Sie danach in Arc aus Chrome.
export-notice-dia = Dia importiert nur aus einem anderen Browser. Importieren Sie diese Datei daher zuerst in Chrome: „Lesezeichen und Listen“ › „Lesezeichen und Einstellungen importieren“ › „HTML-Datei mit Lesezeichen“. Importieren Sie danach in Dia aus Chrome.
export-notice-firefox = Öffnen Sie in Firefox „Einstellungen“ › „Allgemein“ › „Daten importieren“, wählen Sie „Lesezeichen aus HTML-Datei“ und anschließend diese Datei.
export-notice-zen = Öffnen Sie in Zen „Einstellungen“ › „Allgemein“ › „Daten importieren“, wählen Sie „Lesezeichen aus HTML-Datei“ und anschließend diese Datei.
export-notice-safari = Wählen Sie in Safari „Ablage“ › „Browserdaten aus Datei oder Ordner importieren“ und anschließend diese Datei.
export-notice-safari-open = Um einen Workspace als Tabgruppe zu öffnen, klicken Sie bei gedrückter Control-Taste auf den Ordner des Workspace und wählen Sie „In neuer Tabgruppe öffnen“.
export-notice-other = Importieren Sie diese Datei in den Lesezeichen-Einstellungen Ihres Browsers, dort, wo der Browser eine HTML-Datei mit Lesezeichen anbietet.
export-notice-other-open = Jeder Workspace ist ein Ordner. Die Gruppen des Workspace sind Ordner darin.
export-notice-complete = Diese Datei enthält alles, was { -brand-short-name } speichert, als einfaches JSON, mit einer README-Datei, die den Inhalt beschreibt.
export-notice-complete-keep = Die Datei ist nicht verschlüsselt. Bewahren Sie die Datei deshalb an einem Ort auf, auf den nur Sie zugreifen können.
# For Chrome and Brave.
export-notice-open-tab-group = Um einen Workspace als Tab-Gruppe zu öffnen, klicken Sie mit der rechten Maustaste auf den Ordner des Workspace und wählen Sie „Alle in neuer Tabgruppe öffnen“.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Jeder Workspace ist ein Ordner mit den Tabs des Workspace. Öffnen Sie einen Ordner, um die Tabs zurückzuholen.
# For Arc and Dia.
export-notice-arrives-as-folder = Jeder Workspace kommt als Ordner mit den Tabs des Workspace an.
# For Firefox and Zen.
export-notice-firefox-places = Die Favoriten landen in der Lesezeichen-Symbolleiste, und jeder Workspace ist ein Ordner unter „Weitere Lesezeichen“.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Heute um { $time }
backup-when-yesterday = Gestern um { $time }
backup-when-day = { $day } um { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, beim Öffnen von { -brand-short-name }
backup-label-before-delete = { $when }, bevor Sie eine Gruppe oder einen Workspace gelöscht haben
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } Tab
       *[other] { $tabs } Tabs
    }
backup-none-title = { -brand-short-name } hat keine Sicherungen zum Wiederherstellen
backup-none-body = { -brand-short-name } sichert Ihre Workspaces einmal am Tag.
backup-ok = OK
backup-restore-title = Ihre Workspaces wiederherstellen?
backup-restore-body = Ersetzt Ihre Workspaces auf allen Geräten durch die ausgewählte Sicherung. { -brand-short-name } erstellt vorher eine Sicherung Ihrer aktuellen Workspaces, damit Sie die Wiederherstellung rückgängig machen können.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } startet mit den Workspaces aus der Sicherung neu, die Sie wählen.
# The label of the list of backups.
backup-choices-label = Sicherung vom
backup-restore = Wiederherstellen
backup-failed-title = { -brand-short-name } konnte die Sicherung nicht wiederherstellen
backup-failed-body = Ihre Workspaces wurden nicht geändert.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Fingerabdruck { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Sync-Schlüssel speichern
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name }-Sync-Schlüssel
# The first line of the saved file.
backup-key-file-title = { -brand-short-name }-Sync-Schlüssel
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Der Sync-Schlüssel entsperrt Ihre synchronisierten { -brand-short-name }-Workspaces. Nur Ihre Geräte haben den Sync-Schlüssel. Bewahren Sie den Sync-Schlüssel in einer sicheren Notiz in einem Passwort-Manager auf. Bewahren Sie den Sync-Schlüssel nie im Sync-Ordner auf. Wenn Sie alle Geräte verlieren, richten Sie { -brand-short-name } auf einem neuen Gerät ein. Wählen Sie „Ich verwende { -brand-short-name } auf einem anderen Gerät“, dann den Sync-Ordner, dann „Aus Sicherung wiederherstellen“. Fügen Sie den Code von oben ein.
backup-key-save-failed = { -brand-short-name } konnte den Sync-Schlüssel am gewählten Ort nicht speichern. Wählen Sie einen anderen Ort oder kopieren Sie den Sync-Schlüssel.
# Shown on the Copy button once the key is copied.
backup-key-copied = Kopiert
backup-key-copied-status = { -brand-short-name } hat den Sync-Schlüssel kopiert. Fügen Sie den Sync-Schlüssel in eine sichere Notiz in einem Passwort-Manager ein.
backup-key-refused = { -brand-short-name } kann den Sync-Schlüssel nicht im Sync-Ordner speichern. Jeder, der den Sync-Ordner öffnen kann, könnte mit dem Schlüssel Ihre Workspaces lesen. Wählen Sie einen anderen Ort.
backup-key-warned = { -brand-short-name } hat den Sync-Schlüssel gespeichert. Die Datei liegt im selben Cloud-Konto wie der Sync-Ordner. Jeder, der in das Cloud-Konto gelangt, könnte Ihre Workspaces lesen. Ein Passwort-Manager ist ein sichererer Ort für den Sync-Schlüssel.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Sync-Schlüssel sichern
backup-key-body = Der Sync-Schlüssel entsperrt Ihre synchronisierten Workspaces. Nur Ihre Geräte haben den Sync-Schlüssel. Bewahren Sie eine Kopie an einem sicheren Ort auf.
# The button that copies the sync key.
backup-key-copy = Kopieren
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Sync-Schlüssel in einem Passwort-Manager aufbewahren
backup-key-step-copy = Klicken Sie auf „Kopieren“.
backup-key-step-note = Legen Sie in 1Password, Bitwarden, Apple Passwörter oder einem anderen Passwort-Manager eine sichere Notiz mit dem Namen „{ -brand-short-name }-Sync-Schlüssel“ an. Fügen Sie den Code in die Notiz ein.
backup-key-step-restore = Wenn Sie alle Geräte verlieren, richten Sie { -brand-short-name } auf einem neuen Gerät ein. Wählen Sie den Sync-Ordner, dann „Aus Sicherung wiederherstellen“.
backup-key-other-ways = Sie können den Sync-Schlüssel auch in einer Datei speichern oder drucken. Bewahren Sie den Sync-Schlüssel nie im Sync-Ordner auf.
backup-key-print = Drucken…
backup-key-save = In Datei speichern…
backup-key-done = Fertig
