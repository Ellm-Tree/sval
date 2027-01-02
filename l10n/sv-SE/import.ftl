# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Söker efter andra webbläsare…
import-none-found = Inga andra webbläsare hittades på den här enheten.
# The name of the list of browsers.
import-sources-label = Webbläsare
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Hittade { $count } webbläsare att importera från.
       *[other] Hittade { $count } webbläsare att importera från.
    }
import-add-file = Importera en bokmärkesfil…
# "Export" is a command in the other browser.
import-add-file-hint = För att få en bokmärkesfil öppnar du bokmärkeshanteraren i din andra webbläsare och väljer Exportera.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Importera en bokmärkesfil
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Export från Arc
import-could-not-read = Det gick inte att läsa { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Grupper av flikar, till exempel en för jobbet och en för hemmet.
import-term-favorites = Favoriter
import-term-favorites-meaning = Länkar som du kan öppna från vilken Workspace som helst.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Bokmärkesfil
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Dölj detaljer för { $title }
import-row-show-details = Visa detaljer för { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Om du vill importera från { $browser } tillåter du { -brand-short-name } i Systeminställningar › Integritet och säkerhet › Full skivåtkomst.
import-row-open-system-settings = Öppna Systeminställningar
import-row-unreadable-file = Det gick inte att läsa den här filen.
import-row-unreadable-browser = Det gick inte att läsa den här webbläsaren.
import-row-quit-first = { $browser } kan inte läsas medan { $browser } är öppen. Avsluta { $browser } och försök igen.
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
        [one] { $tabs } flik
       *[other] { $tabs } flikar
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } flik
       *[other] { $tabs } flikar
    }, { $bookmarks ->
        [one] { $bookmarks } bokmärke
       *[other] { $bookmarks } bokmärken
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } flik
       *[other] { $tabs } flikar
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } flik
       *[other] { $tabs } flikar
    }, { $bookmarks ->
        [one] { $bookmarks } bokmärke
       *[other] { $bookmarks } bokmärken
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } bokmärke
       *[other] { $bookmarks } bokmärken
    }
import-summary-nothing = Inget att importera
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } bokmärke. Öppna flikar är krypterade.
       *[other] { $bookmarks } bokmärken. Öppna flikar är krypterade.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Det gick inte att läsa { $count } profil.
       *[other] { $summary }. Det gick inte att läsa { $count } profiler.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Avsluta { $browser } och försök igen.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Det gick inte att läsa { $count } profil. Avsluta { $browser } och försök igen.
       *[other] { $summary }. Det gick inte att läsa { $count } profiler. Avsluta { $browser } och försök igen.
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

import-folded-one = ”{ $name }”
import-folded-no-workspace = Ingen Workspace
import-folded-no-space = Inget Space
import-folded-workspaces = { $kept } av { $total } Workspaces
import-folded-spaces = { $kept } av { $total } Spaces
import-folded-bookmarks-favorites = Bokmärken till Favoriter
import-folded-bookmarks-favorites-later = bokmärken till Favoriter
import-folded-bookmarks-workspace = Bokmärken till ”{ $name }”
import-folded-bookmarks-workspace-later = bokmärken till ”{ $name }”
import-folded-no-bookmarks = Inga bokmärken
import-folded-no-bookmarks-later = inga bokmärken
import-folded-history = Historik
import-folded-history-later = historik
import-folded-no-history = Ingen historik
import-folded-no-history-later = ingen historik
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
import-encrypted-note = { $browser } sparar öppna flikar krypterat, så de flikarna importeras inte. Så här får du med de öppna flikarna: välj Bokmärk alla flikar… i { $browser } och importera sedan den mappen till en Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Varje Space blir en Workspace
import-isolated-hint = Isolerade Workspaces har egna inloggningar. En webbplats i en isolerad Workspace vet inte att du är inloggad på samma webbplats i en annan.
# A switch on each Workspace's line.
import-isolated = Isolerad
import-isolated-title = Isolerad: webbplatser här kan inte se inloggningar från andra Workspaces
# The names of the field that holds a Workspace's name.
import-window-name-label = Workspace-namn för Workspace { $number } från { $source }
import-window-name-label-space = Workspace-namn för Space { $number } från { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importera { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser }-fönster { $number }
import-workspace-default-name = { $browser }-Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } flik
       *[other] { $count } flikar
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } flik
       *[other] { $count } flikar
    }, { $groups ->
        [one] { $groups } grupp
       *[other] { $groups } grupper
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } flik
       *[other] { $count } flikar
    }, { $groups ->
        [one] { $groups } mapp
       *[other] { $groups } mappar
    }
import-history = Importera även historik från { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Arkivera flikar som du inte har använt, som { $browser } gjorde
# The name of the list of times beside import-archive.
import-archive-after = Arkivera flikar som inte har använts på

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Grupper
import-preview-folders = Mappar
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } flik
       *[other] { $path } · { $count } flikar
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Inte i någon grupp · { $count }
import-preview-loose-folder = Inte i någon mapp · { $count }
import-preview-pick-group = Välj en grupp för att se gruppens flikar.
import-preview-pick-folder = Välj en mapp för att se mappens flikar.
# Ends a list that shows only its first few tabs.
import-preview-more = och { $count } till

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Välj hur { $count } bokmärke från { $browser } ska importeras:
       *[other] Välj hur { $count } bokmärken från { $browser } ska importeras:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Välj hur filens { $count } bokmärke ska importeras:
       *[other] Välj hur filens { $count } bokmärken ska importeras:
    }
import-bookmarks-favorites = Till Favoriter
import-bookmarks-workspace = Till en Workspace
import-bookmarks-none = Importera inte
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Workspace-namn för bokmärken från { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Bokmärken från { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Inga sparade lösenord att flytta
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } har inga sparade lösenord.
       *[other] { $noneNames } har inga sparade lösenord.
    }
import-logins-title = Flytta dina lösenord till din lösenordshanterare
import-logins-sub = { -brand-short-name } importerar inte lösenord.
import-logins-sub-have =
    { -brand-short-name } importerar inte lösenord. { $count ->
        [one] { $names } har sparade lösenord.
       *[other] { $names } har sparade lösenord.
    }
import-logins-sub-none =
    { -brand-short-name } importerar inte lösenord. { $noneCount ->
        [one] { $noneNames } har inga sparade lösenord.
       *[other] { $noneNames } har inga sparade lösenord.
    }
import-logins-sub-have-none =
    { -brand-short-name } importerar inte lösenord. { $count ->
        [one] { $names } har sparade lösenord.
       *[other] { $names } har sparade lösenord.
    } { $noneCount ->
        [one] { $noneNames } har inga sparade lösenord.
       *[other] { $noneNames } har inga sparade lösenord.
    }
import-logins-hide-steps = Dölj steg
import-logins-show-steps = Visa steg
import-logins-step-export = Exportera dina lösenord från { $names }
import-logins-step-import-into = Importera filen till { $manager }
import-logins-step-import = Importera filen till den lösenordshanterare du använder.
import-logins-step-delete = Ta bort den exporterade filen. Alla som öppnar filen kan läsa dina lösenord.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } och { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Lösenord och autofyll › Google Lösenordshanterare › Inställningar › Exportera lösenord
import-export-steps-edge = ⋯ › Lösenord › ⋯ › Exportera lösenord
import-export-steps-brave = Öppna brave://password-manager/settings, sedan Exportera lösenord
import-export-steps-vivaldi = Öppna vivaldi://password-manager/settings, sedan Exportera lösenord
import-export-steps-arc = Öppna arc://password-manager/settings, sedan Exportera lösenord
import-export-steps-dia = Öppna chrome://password-manager/settings, sedan Exportera lösenord
import-export-steps-safari = I appen Lösenord: Arkiv › Exportera alla lösenord till fil…
import-export-steps-firefox = ☰ › Lösenord, sedan ⋯ › Exportera lösenord…
import-export-steps-zen = Öppna about:logins, sedan ⋯ › Exportera lösenord…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importerar
import-progress-done = , importerad
import-progress-failed = , misslyckades
# Buttons at the foot of the import.
import-start-browsing = Börja surfa
import-close = Stäng
import-cancel = Avbryt
# The button that starts the import.
import-confirm = Importera
import-done = Klar
# The dialog's title.
import-title = Importera från en annan webbläsare
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Webbläsare
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Importförlopp
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Välkommen till { -brand-short-name }! Som en hyllning till Arc följde ditt Arc-kort med dig, med varje år du tillbringade där. Vi hoppas att { -brand-short-name } gör webben lika trevlig som Arc gjorde.
import-report-nothing = Inget nytt att importera.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace importerades till { -brand-short-name }.
       *[other] { $workspaces } Workspaces importerades till { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } favorit importerades till { -brand-short-name }.
       *[other] { $favorites } favoriter importerades till { -brand-short-name }.
    }
import-report-history = Din surfhistorik importerades till { -brand-short-name }.
import-report-workspaces-favorites =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } och { $favorites ->
        [one] { $favorites } favorit
       *[other] { $favorites } favoriter
    } importerades till { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
        [one] { $workspaces } Workspace och din surfhistorik importerades till { -brand-short-name }.
       *[other] { $workspaces } Workspaces och din surfhistorik importerades till { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] { $favorites } favorit och din surfhistorik importerades till { -brand-short-name }.
       *[other] { $favorites } favoriter och din surfhistorik importerades till { -brand-short-name }.
    }
import-report-all =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } favorit
       *[other] { $favorites } favoriter
    } och din surfhistorik importerades till { -brand-short-name }.
import-failed-history = Det gick inte att importera historiken från { $browser }.
import-failed-open = Det gick inte att öppna data från { $browser }. Exportera dina bokmärken från { $browser } som en HTML-fil och importera den filen i stället.
import-failed-read = Det gick inte att läsa data från { $browser }. Exportera dina bokmärken från { $browser } som en HTML-fil och importera den filen i stället.
import-try-again = Försök igen
import-bookmarks-file = Importera bokmärkesfil…
import-send-report = Skicka rapport…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Bokmärkesmenyn
import-folder-other-bookmarks = Andra bokmärken
