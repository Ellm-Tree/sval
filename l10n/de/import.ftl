# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Andere Browser werden gesucht…
import-none-found = Auf diesem Gerät wurden keine anderen Browser gefunden.
# The name of the list of browsers.
import-sources-label = Browser
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] { $count } Browser gefunden, aus dem importiert werden kann.
       *[other] { $count } Browser gefunden, aus denen importiert werden kann.
    }
import-add-file = Lesezeichendatei importieren…
# "Export" is a command in the other browser.
import-add-file-hint = Um eine Lesezeichendatei zu erhalten, öffnen Sie die Lesezeichenverwaltung Ihres anderen Browsers und wählen Sie „Exportieren“.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Lesezeichendatei importieren
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc-Export
import-could-not-read = { $name } konnte nicht gelesen werden.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Gruppen von Tabs, zum Beispiel eine für die Arbeit und eine für zu Hause.
import-term-favorites = Favoriten
import-term-favorites-meaning = Links, die Sie aus jedem Workspace öffnen können.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Lesezeichendatei
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Details zu { $title } ausblenden
import-row-show-details = Details zu { $title } anzeigen
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Um aus { $browser } zu importieren, erlauben Sie { -brand-short-name } unter Systemeinstellungen › Datenschutz & Sicherheit › Festplattenvollzugriff.
import-row-open-system-settings = Systemeinstellungen öffnen
import-row-unreadable-file = Diese Datei konnte nicht gelesen werden.
import-row-unreadable-browser = Dieser Browser konnte nicht gelesen werden.
import-row-quit-first = { $browser } kann nicht gelesen werden, solange { $browser } geöffnet ist. Beenden Sie { $browser } und versuchen Sie es erneut.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } Tab
       *[other] { $tabs } Tabs
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } Tab
       *[other] { $tabs } Tabs
    }, { $bookmarks ->
        [one] { $bookmarks } Lesezeichen
       *[other] { $bookmarks } Lesezeichen
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } Tab
       *[other] { $tabs } Tabs
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } Tab
       *[other] { $tabs } Tabs
    }, { $bookmarks ->
        [one] { $bookmarks } Lesezeichen
       *[other] { $bookmarks } Lesezeichen
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } Lesezeichen
       *[other] { $bookmarks } Lesezeichen
    }
import-summary-nothing = Nichts zu importieren
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } Lesezeichen. Offene Tabs sind verschlüsselt.
       *[other] { $bookmarks } Lesezeichen. Offene Tabs sind verschlüsselt.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. { $count } Profil konnte nicht gelesen werden.
       *[other] { $summary }. { $count } Profile konnten nicht gelesen werden.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Beenden Sie { $browser } und versuchen Sie es erneut.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. { $count } Profil konnte nicht gelesen werden. Beenden Sie { $browser } und versuchen Sie es erneut.
       *[other] { $summary }. { $count } Profile konnten nicht gelesen werden. Beenden Sie { $browser } und versuchen Sie es erneut.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = „{ $name }“
import-folded-no-workspace = Kein Workspace
import-folded-no-space = Kein Space
import-folded-workspaces = { $kept } von { $total } Workspaces
import-folded-spaces = { $kept } von { $total } Spaces
import-folded-bookmarks-favorites = Lesezeichen in Favoriten
import-folded-bookmarks-favorites-later = Lesezeichen in Favoriten
import-folded-bookmarks-workspace = Lesezeichen in „{ $name }“
import-folded-bookmarks-workspace-later = Lesezeichen in „{ $name }“
import-folded-no-bookmarks = Keine Lesezeichen
import-folded-no-bookmarks-later = keine Lesezeichen
import-folded-history = Chronik
import-folded-history-later = Chronik
import-folded-no-history = Keine Chronik
import-folded-no-history-later = keine Chronik
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } speichert offene Tabs verschlüsselt, daher werden diese Tabs nicht importiert. So nehmen Sie die Tabs mit: Wählen Sie in { $browser } „Alle Tabs als Lesezeichen speichern…“ und importieren Sie dann diesen Ordner in einen Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Aus jedem Space wird ein Workspace
import-isolated-hint = Isolierte Workspaces haben eigene Anmeldungen. Eine Website in einem isolierten Workspace weiß nicht, dass Sie in einem anderen Workspace bei derselben Website angemeldet sind.
# A switch on each Workspace's line.
import-isolated = Isoliert
import-isolated-title = Isoliert: Websites in diesem Workspace sehen keine Anmeldungen aus anderen Workspaces
# The names of the field that holds a Workspace's name.
import-window-name-label = Workspace-Name für Workspace { $number } aus { $source }
import-window-name-label-space = Workspace-Name für Space { $number } aus { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = { $name } importieren
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser }-Fenster { $number }
import-workspace-default-name = { $browser }-Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } Tab
       *[other] { $count } Tabs
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } Tab
       *[other] { $count } Tabs
    }, { $groups ->
        [one] { $groups } Gruppe
       *[other] { $groups } Gruppen
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } Tab
       *[other] { $count } Tabs
    }, { $groups ->
        [one] { $groups } Ordner
       *[other] { $groups } Ordner
    }
import-history = Auch die Chronik von { $browser } importieren
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Nicht verwendete Tabs archivieren, wie in { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Ungenutzte Tabs archivieren nach

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Gruppen
import-preview-folders = Ordner
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } Tab
       *[other] { $path } · { $count } Tabs
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = In keiner Gruppe · { $count }
import-preview-loose-folder = In keinem Ordner · { $count }
import-preview-pick-group = Wählen Sie eine Gruppe, um die Tabs der Gruppe zu sehen.
import-preview-pick-folder = Wählen Sie einen Ordner, um die Tabs des Ordners zu sehen.
# Ends a list that shows only its first few tabs.
import-preview-more = und { $count } weitere

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Wählen Sie, wie das { $count } Lesezeichen von { $browser } importiert werden soll:
       *[other] Wählen Sie, wie die { $count } Lesezeichen von { $browser } importiert werden sollen:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Wählen Sie, wie das { $count } Lesezeichen der Datei importiert werden soll:
       *[other] Wählen Sie, wie die { $count } Lesezeichen der Datei importiert werden sollen:
    }
import-bookmarks-favorites = In Favoriten
import-bookmarks-workspace = In einen Workspace
import-bookmarks-none = Nicht importieren
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Workspace-Name für die Lesezeichen von { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser }-Lesezeichen

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Keine gespeicherten Passwörter zu übertragen
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } hat keine gespeicherten Passwörter.
       *[other] { $noneNames } haben keine gespeicherten Passwörter.
    }
import-logins-title = Passwörter in Ihren Passwort-Manager übertragen
import-logins-sub = { -brand-short-name } importiert keine Passwörter.
import-logins-sub-have =
    { -brand-short-name } importiert keine Passwörter. { $count ->
        [one] { $names } hat gespeicherte Passwörter.
       *[other] { $names } haben gespeicherte Passwörter.
    }
import-logins-sub-none =
    { -brand-short-name } importiert keine Passwörter. { $noneCount ->
        [one] { $noneNames } hat keine gespeicherten Passwörter.
       *[other] { $noneNames } haben keine gespeicherten Passwörter.
    }
import-logins-sub-have-none =
    { -brand-short-name } importiert keine Passwörter. { $count ->
        [one] { $names } hat gespeicherte Passwörter.
       *[other] { $names } haben gespeicherte Passwörter.
    } { $noneCount ->
        [one] { $noneNames } hat keine gespeicherten Passwörter.
       *[other] { $noneNames } haben keine gespeicherten Passwörter.
    }
import-logins-hide-steps = Schritte ausblenden
import-logins-show-steps = Schritte anzeigen
import-logins-step-export = Exportieren Sie Ihre Passwörter aus { $names }
import-logins-step-import-into = Importieren Sie die Datei in { $manager }
import-logins-step-import = Importieren Sie die Datei in den Passwort-Manager, den Sie verwenden.
import-logins-step-delete = Löschen Sie die exportierte Datei. Jeder, der die Datei öffnet, kann Ihre Passwörter lesen.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } und { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Passwörter und Autofill › Google Passwortmanager › Einstellungen › Passwörter exportieren
import-export-steps-edge = ⋯ › Kennwörter › ⋯ › Kennwörter exportieren
import-export-steps-brave = brave://password-manager/settings öffnen, dann „Passwörter exportieren“
import-export-steps-vivaldi = vivaldi://password-manager/settings öffnen, dann „Passwörter exportieren“
import-export-steps-arc = arc://password-manager/settings öffnen, dann „Passwörter exportieren“
import-export-steps-dia = chrome://password-manager/settings öffnen, dann „Passwörter exportieren“
import-export-steps-safari = In der App „Passwörter“: Ablage › Alle Passwörter in Datei exportieren…
import-export-steps-firefox = ☰ › Passwörter, dann ⋯ › Passwörter exportieren…
import-export-steps-zen = about:logins öffnen, dann ⋯ › Passwörter exportieren…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , wird importiert
import-progress-done = , importiert
import-progress-failed = , fehlgeschlagen
# Buttons at the foot of the import.
import-start-browsing = Jetzt surfen
import-close = Schließen
import-cancel = Abbrechen
# The button that starts the import.
import-confirm = Importieren
import-done = Fertig
# The dialog's title.
import-title = Aus einem anderen Browser importieren
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Browser
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Importfortschritt
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Willkommen bei { -brand-short-name }! Als Hommage an Arc ist Ihre Arc-Karte mitgekommen, mit jedem Jahr, das Sie bei Arc verbracht haben. Wir hoffen, { -brand-short-name } macht das Web so angenehm, wie Arc es getan hat.
import-report-nothing = Nichts Neues zu importieren.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace in { -brand-short-name } importiert.
       *[other] { $workspaces } Workspaces in { -brand-short-name } importiert.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } Favorit in { -brand-short-name } importiert.
       *[other] { $favorites } Favoriten in { -brand-short-name } importiert.
    }
import-report-history = Ihre Chronik wurde in { -brand-short-name } importiert.
import-report-workspaces-favorites =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } und { $favorites ->
        [one] { $favorites } Favorit
       *[other] { $favorites } Favoriten
    } in { -brand-short-name } importiert.
import-report-workspaces-history =
    { $workspaces ->
        [one] { $workspaces } Workspace und Ihre Chronik in { -brand-short-name } importiert.
       *[other] { $workspaces } Workspaces und Ihre Chronik in { -brand-short-name } importiert.
    }
import-report-favorites-history =
    { $favorites ->
        [one] { $favorites } Favorit und Ihre Chronik in { -brand-short-name } importiert.
       *[other] { $favorites } Favoriten und Ihre Chronik in { -brand-short-name } importiert.
    }
import-report-all =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } Favorit
       *[other] { $favorites } Favoriten
    } und Ihre Chronik in { -brand-short-name } importiert.
import-failed-history = Die Chronik von { $browser } konnte nicht importiert werden.
import-failed-open = Die Daten von { $browser } konnten nicht geöffnet werden. Exportieren Sie Ihre Lesezeichen aus { $browser } als HTML-Datei und importieren Sie stattdessen diese Datei.
import-failed-read = Die Daten von { $browser } konnten nicht gelesen werden. Exportieren Sie Ihre Lesezeichen aus { $browser } als HTML-Datei und importieren Sie stattdessen diese Datei.
import-try-again = Erneut versuchen
import-bookmarks-file = Lesezeichendatei importieren…
import-send-report = Bericht senden…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Lesezeichen-Menü
import-folder-other-bookmarks = Weitere Lesezeichen
