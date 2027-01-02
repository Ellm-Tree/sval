# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Andere browsers zoeken…
import-none-found = Geen andere browsers gevonden op dit apparaat.
# The name of the list of browsers.
import-sources-label = Browsers
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] { $count } browser gevonden om uit te importeren.
       *[other] { $count } browsers gevonden om uit te importeren.
    }
import-add-file = Bladwijzerbestand importeren…
# "Export" is a command in the other browser.
import-add-file-hint = Open voor een bladwijzerbestand het bladwijzerbeheer van uw andere browser en kies Exporteren.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Bladwijzerbestand importeren
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc-export
import-could-not-read = Kan { $name } niet lezen.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Groepen tabbladen, zoals één voor werk en één voor thuis.
import-term-favorites = Favorieten
import-term-favorites-meaning = Koppelingen die u vanuit elke Workspace kunt openen.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Bladwijzerbestand
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Details van { $title } verbergen
import-row-show-details = Details van { $title } tonen
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Sta { -brand-short-name } toe in Systeeminstellingen › Privacy en beveiliging › Volledige schijftoegang om uit { $browser } te importeren.
import-row-open-system-settings = Systeeminstellingen openen
import-row-unreadable-file = Kan dit bestand niet lezen.
import-row-unreadable-browser = Kan deze browser niet lezen.
import-row-quit-first = Kan { $browser } niet lezen terwijl { $browser } is geopend. Sluit { $browser } af en probeer het opnieuw.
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
        [one] { $tabs } tabblad
       *[other] { $tabs } tabbladen
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } tabblad
       *[other] { $tabs } tabbladen
    }, { $bookmarks ->
        [one] { $bookmarks } bladwijzer
       *[other] { $bookmarks } bladwijzers
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } tabblad
       *[other] { $tabs } tabbladen
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } tabblad
       *[other] { $tabs } tabbladen
    }, { $bookmarks ->
        [one] { $bookmarks } bladwijzer
       *[other] { $bookmarks } bladwijzers
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } bladwijzer
       *[other] { $bookmarks } bladwijzers
    }
import-summary-nothing = Niets om te importeren
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } bladwijzer. Open tabbladen zijn versleuteld.
       *[other] { $bookmarks } bladwijzers. Open tabbladen zijn versleuteld.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Kan { $count } profiel niet lezen.
       *[other] { $summary }. Kan { $count } profielen niet lezen.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Sluit { $browser } af en probeer het opnieuw.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Kan { $count } profiel niet lezen. Sluit { $browser } af en probeer het opnieuw.
       *[other] { $summary }. Kan { $count } profielen niet lezen. Sluit { $browser } af en probeer het opnieuw.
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

import-folded-one = ‘{ $name }’
import-folded-no-workspace = Geen Workspace
import-folded-no-space = Geen Space
import-folded-workspaces = { $kept } van { $total } Workspaces
import-folded-spaces = { $kept } van { $total } Spaces
import-folded-bookmarks-favorites = Bladwijzers naar Favorieten
import-folded-bookmarks-favorites-later = bladwijzers naar Favorieten
import-folded-bookmarks-workspace = Bladwijzers naar ‘{ $name }’
import-folded-bookmarks-workspace-later = bladwijzers naar ‘{ $name }’
import-folded-no-bookmarks = Geen bladwijzers
import-folded-no-bookmarks-later = geen bladwijzers
import-folded-history = Geschiedenis
import-folded-history-later = geschiedenis
import-folded-no-history = Geen geschiedenis
import-folded-no-history-later = geen geschiedenis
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
import-encrypted-note = { $browser } bewaart open tabbladen versleuteld, dus die tabbladen worden niet geïmporteerd. Zo neemt u de open tabbladen mee: kies in { $browser } Bladwijzer voor alle tabbladen maken… en importeer die map daarna in een Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Elke Space wordt een Workspace
import-isolated-hint = Geïsoleerde Workspaces hebben eigen aanmeldingen. Een website in de ene Workspace weet niet dat u in een andere Workspace bij dezelfde website bent aangemeld.
# A switch on each Workspace's line.
import-isolated = Geïsoleerd
import-isolated-title = Geïsoleerd: websites hier kunnen geen aanmeldingen uit andere Workspaces zien
# The names of the field that holds a Workspace's name.
import-window-name-label = Workspace-naam voor Workspace { $number } van { $source }
import-window-name-label-space = Workspace-naam voor Space { $number } van { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = { $name } importeren
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser }-venster { $number }
import-workspace-default-name = { $browser }-Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } tabblad
       *[other] { $count } tabbladen
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } tabblad
       *[other] { $count } tabbladen
    }, { $groups ->
        [one] { $groups } groep
       *[other] { $groups } groepen
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } tabblad
       *[other] { $count } tabbladen
    }, { $groups ->
        [one] { $groups } map
       *[other] { $groups } mappen
    }
import-history = Ook geschiedenis uit { $browser } importeren
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Tabbladen die u niet hebt gebruikt archiveren, zoals { $browser } deed
# The name of the list of times beside import-archive.
import-archive-after = Tabbladen archiveren die ongebruikt zijn gedurende

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Groepen
import-preview-folders = Mappen
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } tabblad
       *[other] { $path } · { $count } tabbladen
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Niet in een groep · { $count }
import-preview-loose-folder = Niet in een map · { $count }
import-preview-pick-group = Kies een groep om de tabbladen van de groep te zien.
import-preview-pick-folder = Kies een map om de tabbladen van de map te zien.
# Ends a list that shows only its first few tabs.
import-preview-more = en nog { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Kies hoe u de { $count } bladwijzer van { $browser } wilt importeren:
       *[other] Kies hoe u de { $count } bladwijzers van { $browser } wilt importeren:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Kies hoe u de { $count } bladwijzer uit het bestand wilt importeren:
       *[other] Kies hoe u de { $count } bladwijzers uit het bestand wilt importeren:
    }
import-bookmarks-favorites = Naar Favorieten
import-bookmarks-workspace = Naar een Workspace
import-bookmarks-none = Niet importeren
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Workspace-naam voor bladwijzers van { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser }-bladwijzers

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Geen opgeslagen wachtwoorden om te verplaatsen
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } heeft geen opgeslagen wachtwoorden.
       *[other] { $noneNames } hebben geen opgeslagen wachtwoorden.
    }
import-logins-title = Verplaats uw wachtwoorden naar uw wachtwoordbeheerder
import-logins-sub = { -brand-short-name } importeert geen wachtwoorden.
import-logins-sub-have =
    { -brand-short-name } importeert geen wachtwoorden. { $count ->
        [one] { $names } heeft opgeslagen wachtwoorden.
       *[other] { $names } hebben opgeslagen wachtwoorden.
    }
import-logins-sub-none =
    { -brand-short-name } importeert geen wachtwoorden. { $noneCount ->
        [one] { $noneNames } heeft geen opgeslagen wachtwoorden.
       *[other] { $noneNames } hebben geen opgeslagen wachtwoorden.
    }
import-logins-sub-have-none =
    { -brand-short-name } importeert geen wachtwoorden. { $count ->
        [one] { $names } heeft opgeslagen wachtwoorden.
       *[other] { $names } hebben opgeslagen wachtwoorden.
    } { $noneCount ->
        [one] { $noneNames } heeft geen opgeslagen wachtwoorden.
       *[other] { $noneNames } hebben geen opgeslagen wachtwoorden.
    }
import-logins-hide-steps = Stappen verbergen
import-logins-show-steps = Stappen tonen
import-logins-step-export = Exporteer uw wachtwoorden uit { $names }
import-logins-step-import-into = Importeer het bestand in { $manager }
import-logins-step-import = Importeer het bestand in de wachtwoordbeheerder die u gebruikt.
import-logins-step-delete = Verwijder het geëxporteerde bestand. Iedereen die het bestand opent, kan uw wachtwoorden lezen.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } en { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Wachtwoorden en automatisch invullen › Google Wachtwoordmanager › Instellingen › Wachtwoorden exporteren
import-export-steps-edge = ⋯ › Wachtwoorden › ⋯ › Wachtwoorden exporteren
import-export-steps-brave = Open brave://password-manager/settings en kies Wachtwoorden exporteren
import-export-steps-vivaldi = Open vivaldi://password-manager/settings en kies Wachtwoorden exporteren
import-export-steps-arc = Open arc://password-manager/settings en kies Wachtwoorden exporteren
import-export-steps-dia = Open chrome://password-manager/settings en kies Wachtwoorden exporteren
import-export-steps-safari = In de app Wachtwoorden: Archief › Exporteer alle wachtwoorden naar bestand…
import-export-steps-firefox = ☰ › Wachtwoorden, daarna ⋯ › Wachtwoorden exporteren…
import-export-steps-zen = Open about:logins, daarna ⋯ › Wachtwoorden exporteren…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , bezig met importeren
import-progress-done = , geïmporteerd
import-progress-failed = , mislukt
# Buttons at the foot of the import.
import-start-browsing = Beginnen met surfen
import-close = Sluiten
import-cancel = Annuleren
# The button that starts the import.
import-confirm = Importeren
import-done = Gereed
# The dialog's title.
import-title = Importeren uit een andere browser
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Browsers
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Voortgang van het importeren
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Welkom bij { -brand-short-name }! Als eerbetoon aan Arc is uw Arc-kaart met u meegekomen, met elk jaar dat u daar hebt doorgebracht. We hopen dat { -brand-short-name } het web net zo prettig maakt als Arc deed.
import-report-nothing = Niets nieuws om te importeren.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace geïmporteerd in { -brand-short-name }.
       *[other] { $workspaces } Workspaces geïmporteerd in { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } favoriet geïmporteerd in { -brand-short-name }.
       *[other] { $favorites } favorieten geïmporteerd in { -brand-short-name }.
    }
import-report-history = Uw navigatiegeschiedenis is geïmporteerd in { -brand-short-name }.
import-report-workspaces-favorites =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } en { $favorites ->
        [one] { $favorites } favoriet
       *[other] { $favorites } favorieten
    } geïmporteerd in { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
        [one] { $workspaces } Workspace en uw navigatiegeschiedenis geïmporteerd in { -brand-short-name }.
       *[other] { $workspaces } Workspaces en uw navigatiegeschiedenis geïmporteerd in { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
        [one] { $favorites } favoriet en uw navigatiegeschiedenis geïmporteerd in { -brand-short-name }.
       *[other] { $favorites } favorieten en uw navigatiegeschiedenis geïmporteerd in { -brand-short-name }.
    }
import-report-all =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } favoriet
       *[other] { $favorites } favorieten
    } en uw navigatiegeschiedenis geïmporteerd in { -brand-short-name }.
import-failed-history = Kan de geschiedenis van { $browser } niet importeren.
import-failed-open = Kan de gegevens van { $browser } niet openen. Exporteer uw bladwijzers uit { $browser } als HTML-bestand en importeer dat bestand.
import-failed-read = Kan de gegevens van { $browser } niet lezen. Exporteer uw bladwijzers uit { $browser } als HTML-bestand en importeer dat bestand.
import-try-again = Opnieuw proberen
import-bookmarks-file = Bladwijzerbestand importeren…
import-send-report = Rapport verzenden…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Bladwijzermenu
import-folder-other-bookmarks = Andere bladwijzers
