# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Ricerca di altri browser in corso…
import-none-found = Nessun altro browser trovato su questo dispositivo.
# The name of the list of browsers.
import-sources-label = Browser
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Trovato { $count } browser da cui importare.
       *[other] Trovati { $count } browser da cui importare.
    }
import-add-file = Importa un file di segnalibri…
# "Export" is a command in the other browser.
import-add-file-hint = Per ottenere un file di segnalibri, apri il gestore dei segnalibri dell’altro browser e scegli Esporta.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Importa un file di segnalibri
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Esportazione di Arc
import-could-not-read = Impossibile leggere { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = Gruppi di schede, ad esempio uno per il lavoro e uno per casa.
import-term-favorites = Preferiti
import-term-favorites-meaning = Link che puoi aprire da qualsiasi Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = File di segnalibri
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Nascondi dettagli di { $title }
import-row-show-details = Mostra dettagli di { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Per importare da { $browser }, consenti { -brand-short-name } in Impostazioni di Sistema › Privacy e sicurezza › Accesso completo al disco.
import-row-open-system-settings = Apri Impostazioni di Sistema
import-row-unreadable-file = Impossibile leggere questo file.
import-row-unreadable-browser = Impossibile leggere questo browser.
import-row-quit-first = Impossibile leggere { $browser } mentre { $browser } è aperto. Chiudi { $browser } e riprova.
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
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } scheda
       *[other] { $tabs } schede
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } scheda
       *[other] { $tabs } schede
    }, { $bookmarks ->
        [one] { $bookmarks } segnalibro
       *[other] { $bookmarks } segnalibri
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } scheda
       *[other] { $tabs } schede
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } scheda
       *[other] { $tabs } schede
    }, { $bookmarks ->
        [one] { $bookmarks } segnalibro
       *[other] { $bookmarks } segnalibri
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } segnalibro
       *[other] { $bookmarks } segnalibri
    }
import-summary-nothing = Niente da importare
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } segnalibro. Le schede aperte sono crittografate.
       *[other] { $bookmarks } segnalibri. Le schede aperte sono crittografate.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Impossibile leggere { $count } profilo.
       *[other] { $summary }. Impossibile leggere { $count } profili.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Chiudi { $browser } e riprova.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Impossibile leggere { $count } profilo. Chiudi { $browser } e riprova.
       *[other] { $summary }. Impossibile leggere { $count } profili. Chiudi { $browser } e riprova.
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

import-folded-one = “{ $name }”
import-folded-no-workspace = Nessun Workspace
import-folded-no-space = Nessuno Space
import-folded-workspaces = { $kept } Workspace su { $total }
import-folded-spaces = { $kept } Space su { $total }
import-folded-bookmarks-favorites = Segnalibri nei Preferiti
import-folded-bookmarks-favorites-later = segnalibri nei Preferiti
import-folded-bookmarks-workspace = Segnalibri in “{ $name }”
import-folded-bookmarks-workspace-later = segnalibri in “{ $name }”
import-folded-no-bookmarks = Nessun segnalibro
import-folded-no-bookmarks-later = nessun segnalibro
import-folded-history = Cronologia
import-folded-history-later = cronologia
import-folded-no-history = Nessuna cronologia
import-folded-no-history-later = nessuna cronologia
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
import-encrypted-note = { $browser } conserva le schede aperte in forma crittografata, quindi quelle schede non vengono importate. Per portare con te le schede aperte: in { $browser }, scegli “Aggiungi tutte le schede ai preferiti…”, poi importa quella cartella in un Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = Ogni Space diventa un Workspace
import-isolated-hint = I Workspace isolati hanno accessi propri. Un sito in un Workspace isolato non sa che hai effettuato l’accesso allo stesso sito in un altro Workspace.
# A switch on each Workspace's line.
import-isolated = Isolato
import-isolated-title = Isolato: i siti qui non possono vedere gli accessi degli altri Workspace
# The names of the field that holds a Workspace's name.
import-window-name-label = Nome del Workspace per il Workspace { $number } di { $source }
import-window-name-label-space = Nome del Workspace per lo Space { $number } di { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importa { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = Finestra { $number } di { $browser }
import-workspace-default-name = Workspace { $number } di { $browser }
import-window-tabs =
    { $count ->
        [one] { $count } scheda
       *[other] { $count } schede
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } scheda
       *[other] { $count } schede
    }, { $groups ->
        [one] { $groups } gruppo
       *[other] { $groups } gruppi
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } scheda
       *[other] { $count } schede
    }, { $groups ->
        [one] { $groups } cartella
       *[other] { $groups } cartelle
    }
import-history = Importa anche la cronologia da { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Archivia le schede che non hai usato, come faceva { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Archivia le schede non usate da

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Gruppi
import-preview-folders = Cartelle
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } scheda
       *[other] { $path } · { $count } schede
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Fuori dai gruppi · { $count }
import-preview-loose-folder = Fuori dalle cartelle · { $count }
import-preview-pick-group = Scegli un gruppo per vederne le schede.
import-preview-pick-folder = Scegli una cartella per vederne le schede.
# Ends a list that shows only its first few tabs.
import-preview-more = e altre { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Scegli come importare { $count } segnalibro di { $browser }:
       *[other] Scegli come importare i { $count } segnalibri di { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Scegli come importare { $count } segnalibro del file:
       *[other] Scegli come importare i { $count } segnalibri del file:
    }
import-bookmarks-favorites = Nei Preferiti
import-bookmarks-workspace = In un Workspace
import-bookmarks-none = Non importare
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Nome del Workspace per i segnalibri di { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Segnalibri di { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Nessuna password salvata da spostare
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } non ha password salvate.
       *[other] { $noneNames } non hanno password salvate.
    }
import-logins-title = Sposta le tue password nel tuo gestore di password
import-logins-sub = { -brand-short-name } non importa le password.
import-logins-sub-have =
    { -brand-short-name } non importa le password. { $count ->
        [one] { $names } ha password salvate.
       *[other] { $names } hanno password salvate.
    }
import-logins-sub-none =
    { -brand-short-name } non importa le password. { $noneCount ->
        [one] { $noneNames } non ha password salvate.
       *[other] { $noneNames } non hanno password salvate.
    }
import-logins-sub-have-none =
    { -brand-short-name } non importa le password. { $count ->
        [one] { $names } ha password salvate.
       *[other] { $names } hanno password salvate.
    } { $noneCount ->
        [one] { $noneNames } non ha password salvate.
       *[other] { $noneNames } non hanno password salvate.
    }
import-logins-hide-steps = Nascondi passaggi
import-logins-show-steps = Mostra passaggi
import-logins-step-export = Esporta le password da { $names }
import-logins-step-import-into = Importa il file in { $manager }
import-logins-step-import = Importa il file nel gestore di password che usi.
import-logins-step-delete = Elimina il file esportato. Chiunque apra il file può leggere le tue password.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } e { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Password e compilazione automatica › Gestore delle password di Google › Impostazioni › Esporta password
import-export-steps-edge = ⋯ › Password › ⋯ › Esporta password
import-export-steps-brave = Apri brave://password-manager/settings, poi Esporta password
import-export-steps-vivaldi = Apri vivaldi://password-manager/settings, poi Esporta password
import-export-steps-arc = Apri arc://password-manager/settings, poi Esporta password
import-export-steps-dia = Apri chrome://password-manager/settings, poi Esporta password
import-export-steps-safari = Nell’app Password, File › Esporta tutte le password su file…
import-export-steps-firefox = ☰ › Password, poi ⋯ › Esporta password…
import-export-steps-zen = Apri about:logins, poi ⋯ › Esporta password…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importazione in corso
import-progress-done = , importato
import-progress-failed = , non riuscito
# Buttons at the foot of the import.
import-start-browsing = Inizia a navigare
import-close = Chiudi
import-cancel = Annulla
# The button that starts the import.
import-confirm = Importa
import-done = Fatto
# The dialog's title.
import-title = Importa da un altro browser
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Browser
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Avanzamento dell’importazione
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Ti diamo il benvenuto in{ -brand-short-name }! Come omaggio ad Arc, la tua card di Arc è venuta con te, con tutti gli anni che hai passato lì. Speriamo che { -brand-short-name } renda il Web piacevole quanto lo rendeva Arc.
import-report-nothing = Niente di nuovo da importare.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace importato in { -brand-short-name }.
       *[other] { $workspaces } Workspace importati in { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } preferito importato in { -brand-short-name }.
       *[other] { $favorites } preferiti importati in { -brand-short-name }.
    }
import-report-history = La cronologia di navigazione è stata importata in { -brand-short-name }.
import-report-workspaces-favorites =
    Importati in { -brand-short-name }: { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    } e { $favorites ->
        [one] { $favorites } preferito
       *[other] { $favorites } preferiti
    }.
import-report-workspaces-history =
    { $workspaces ->
        [one] Importati in { -brand-short-name }: { $workspaces } Workspace e la cronologia di navigazione.
       *[other] Importati in { -brand-short-name }: { $workspaces } Workspace e la cronologia di navigazione.
    }
import-report-favorites-history =
    { $favorites ->
        [one] Importati in { -brand-short-name }: { $favorites } preferito e la cronologia di navigazione.
       *[other] Importati in { -brand-short-name }: { $favorites } preferiti e la cronologia di navigazione.
    }
import-report-all =
    Importati in { -brand-short-name }: { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $favorites ->
        [one] { $favorites } preferito
       *[other] { $favorites } preferiti
    } e la cronologia di navigazione.
import-failed-history = Impossibile importare la cronologia di { $browser }.
import-failed-open = Impossibile aprire i dati di { $browser }. Esporta i segnalibri da { $browser } come file HTML e importa quel file.
import-failed-read = Impossibile leggere i dati di { $browser }. Esporta i segnalibri da { $browser } come file HTML e importa quel file.
import-try-again = Riprova
import-bookmarks-file = Importa file di segnalibri…
import-send-report = Invia segnalazione…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Menu segnalibri
import-folder-other-bookmarks = Altri segnalibri
