# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Más böngészők keresése…
import-none-found = Ezen az eszközön nem található más böngésző.
# The name of the list of browsers.
import-sources-label = Böngészők
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] { $count } böngészőből lehet importálni.
       *[other] { $count } böngészőből lehet importálni.
    }
import-add-file = Könyvjelzőfájl importálása…
# "Export" is a command in the other browser.
import-add-file-hint = Könyvjelzőfájlhoz nyissa meg a másik böngészője könyvjelzőkezelőjét, és válassza az Exportálás parancsot.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Könyvjelzőfájl importálása
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc-exportfájl
import-could-not-read = Nem sikerült beolvasni ezt: { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace-ek
import-term-workspaces-meaning = Lapok csoportjai, például egy a munkához és egy az otthoni dolgokhoz.
import-term-favorites = Kedvencek
import-term-favorites-meaning = Hivatkozások, amelyeket bármelyik Workspace-ből megnyithat.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Könyvjelzőfájl
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = { $title } részleteinek elrejtése
import-row-show-details = { $title } részleteinek megjelenítése
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = A(z) { $browser } böngészőből való importáláshoz engedélyezze a { -brand-short-name }t itt: Rendszerbeállítások › Adatvédelem és biztonság › Teljes lemezelérés.
import-row-open-system-settings = Rendszerbeállítások megnyitása
import-row-unreadable-file = Nem sikerült beolvasni ezt a fájlt.
import-row-unreadable-browser = Nem sikerült beolvasni ezt a böngészőt.
import-row-quit-first = A(z) { $browser } nem olvasható be, amíg nyitva van. Lépjen ki a(z) { $browser } böngészőből, majd próbálja újra.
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
        [one] { $tabs } lap
       *[other] { $tabs } lap
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } lap
       *[other] { $tabs } lap
    }, { $bookmarks ->
        [one] { $bookmarks } könyvjelző
       *[other] { $bookmarks } könyvjelző
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } lap
       *[other] { $tabs } lap
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } lap
       *[other] { $tabs } lap
    }, { $bookmarks ->
        [one] { $bookmarks } könyvjelző
       *[other] { $bookmarks } könyvjelző
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } könyvjelző
       *[other] { $bookmarks } könyvjelző
    }
import-summary-nothing = Nincs mit importálni
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } könyvjelző. A nyitott lapok titkosítva vannak.
       *[other] { $bookmarks } könyvjelző. A nyitott lapok titkosítva vannak.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. { $count } profilt nem sikerült beolvasni.
       *[other] { $summary }. { $count } profilt nem sikerült beolvasni.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Lépjen ki a(z) { $browser } böngészőből, majd próbálja újra.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. { $count } profilt nem sikerült beolvasni. Lépjen ki a(z) { $browser } böngészőből, majd próbálja újra.
       *[other] { $summary }. { $count } profilt nem sikerült beolvasni. Lépjen ki a(z) { $browser } böngészőből, majd próbálja újra.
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

import-folded-one = „{ $name }”
import-folded-no-workspace = Nincs Workspace
import-folded-no-space = Nincs Space
import-folded-workspaces = { $total } Workspace-ből { $kept }
import-folded-spaces = { $total } Space-ből { $kept }
import-folded-bookmarks-favorites = Könyvjelzők a Kedvencekbe
import-folded-bookmarks-favorites-later = könyvjelzők a Kedvencekbe
import-folded-bookmarks-workspace = Könyvjelzők ide: „{ $name }”
import-folded-bookmarks-workspace-later = könyvjelzők ide: „{ $name }”
import-folded-no-bookmarks = Könyvjelzők nélkül
import-folded-no-bookmarks-later = könyvjelzők nélkül
import-folded-history = Előzmények
import-folded-history-later = előzmények
import-folded-no-history = Előzmények nélkül
import-folded-no-history-later = előzmények nélkül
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
import-encrypted-note = A(z) { $browser } titkosítva tárolja a nyitott lapokat, ezért azok nem importálhatók. A nyitott lapok áthozásához válassza a(z) { $browser } böngészőben a Minden lap könyvjelzőzése… parancsot, majd importálja azt a mappát egy Workspace-be.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace-ek
import-windows-title-spaces = Minden Space-ből egy Workspace lesz
import-isolated-hint = Az elszigetelt Workspace-eknek saját bejelentkezéseik vannak. Az egyikben megnyitott webhely nem tudja, hogy egy másikban be van jelentkezve ugyanarra a webhelyre.
# A switch on each Workspace's line.
import-isolated = Elszigetelt
import-isolated-title = Elszigetelt: az itteni webhelyek nem látják a többi Workspace bejelentkezéseit
# The names of the field that holds a Workspace's name.
import-window-name-label = Workspace-név ehhez: { $source }, { $number }. Workspace
import-window-name-label-space = Workspace-név ehhez: { $source }, { $number }. Space
# The name of the checkbox that chooses a Workspace.
import-window-tick = { $name } importálása
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } – { $number }. ablak
import-workspace-default-name = { $browser } – { $number }. Workspace
import-window-tabs =
    { $count ->
        [one] { $count } lap
       *[other] { $count } lap
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } lap
       *[other] { $count } lap
    }, { $groups ->
        [one] { $groups } csoport
       *[other] { $groups } csoport
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } lap
       *[other] { $count } lap
    }, { $groups ->
        [one] { $groups } mappa
       *[other] { $groups } mappa
    }
import-history = Az előzmények importálása is innen: { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = A nem használt lapok archiválása, ahogyan a(z) { $browser } tette
# The name of the list of times beside import-archive.
import-archive-after = Archiválás, ha a lap ennyi ideje nincs használva

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Csoportok
import-preview-folders = Mappák
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } lap
       *[other] { $path } · { $count } lap
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Csoporton kívül · { $count }
import-preview-loose-folder = Mappán kívül · { $count }
import-preview-pick-group = Válasszon egy csoportot a lapjai megtekintéséhez.
import-preview-pick-folder = Válasszon egy mappát a lapjai megtekintéséhez.
# Ends a list that shows only its first few tabs.
import-preview-more = és még { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Válassza ki, hogyan importálja a(z) { $browser } { $count } könyvjelzőjét:
       *[other] Válassza ki, hogyan importálja a(z) { $browser } { $count } könyvjelzőjét:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Válassza ki, hogyan importálja a fájl { $count } könyvjelzőjét:
       *[other] Válassza ki, hogyan importálja a fájl { $count } könyvjelzőjét:
    }
import-bookmarks-favorites = A Kedvencekbe
import-bookmarks-workspace = Egy Workspace-be
import-bookmarks-none = Ne importálja
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Workspace-név a(z) { $browser } könyvjelzőinek
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } könyvjelzők

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Nincs áthelyezhető mentett jelszó
import-logins-none-sub =
    { $noneCount ->
        [one] Itt nincs mentett jelszó: { $noneNames }.
       *[other] Itt nincs mentett jelszó: { $noneNames }.
    }
import-logins-title = Helyezze át a jelszavait a jelszókezelőjébe
import-logins-sub = A { -brand-short-name } nem importál jelszavakat.
import-logins-sub-have =
    A { -brand-short-name } nem importál jelszavakat. { $count ->
        [one] Itt vannak mentett jelszavak: { $names }.
       *[other] Itt vannak mentett jelszavak: { $names }.
    }
import-logins-sub-none =
    A { -brand-short-name } nem importál jelszavakat. { $noneCount ->
        [one] Itt nincs mentett jelszó: { $noneNames }.
       *[other] Itt nincs mentett jelszó: { $noneNames }.
    }
import-logins-sub-have-none =
    A { -brand-short-name } nem importál jelszavakat. { $count ->
        [one] Itt vannak mentett jelszavak: { $names }.
       *[other] Itt vannak mentett jelszavak: { $names }.
    } { $noneCount ->
        [one] Itt nincs mentett jelszó: { $noneNames }.
       *[other] Itt nincs mentett jelszó: { $noneNames }.
    }
import-logins-hide-steps = Lépések elrejtése
import-logins-show-steps = Lépések megjelenítése
import-logins-step-export = Exportálja a jelszavait innen: { $names }
import-logins-step-import-into = Importálja a fájlt ide: { $manager }
import-logins-step-import = Importálja a fájlt az Ön által használt jelszókezelőbe.
import-logins-step-delete = Törölje az exportált fájlt. Aki megnyitja a fájlt, elolvashatja a jelszavait.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } és { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Jelszavak és automatikus kitöltés › Google Jelszókezelő › Beállítások › Jelszavak exportálása
import-export-steps-edge = ⋯ › Jelszavak › ⋯ › Jelszavak exportálása
import-export-steps-brave = Nyissa meg a brave://password-manager/settings oldalt, majd válassza a Jelszavak exportálása lehetőséget
import-export-steps-vivaldi = Nyissa meg a vivaldi://password-manager/settings oldalt, majd válassza a Jelszavak exportálása lehetőséget
import-export-steps-arc = Nyissa meg az arc://password-manager/settings oldalt, majd válassza a Jelszavak exportálása lehetőséget
import-export-steps-dia = Nyissa meg a chrome://password-manager/settings oldalt, majd válassza a Jelszavak exportálása lehetőséget
import-export-steps-safari = A Jelszavak alkalmazásban: Fájl › Összes jelszó exportálása fájlba…
import-export-steps-firefox = ☰ › Jelszavak, majd ⋯ › Jelszavak exportálása…
import-export-steps-zen = Nyissa meg az about:logins oldalt, majd ⋯ › Jelszavak exportálása…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importálás
import-progress-done = , importálva
import-progress-failed = , sikertelen
# Buttons at the foot of the import.
import-start-browsing = Böngészés indítása
import-close = Bezárás
import-cancel = Mégse
# The button that starts the import.
import-confirm = Importálás
import-done = Kész
# The dialog's title.
import-title = Importálás másik böngészőből
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Böngészők
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Az importálás állapota
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Üdvözli a { -brand-short-name }! Az Arc előtti tisztelgésként az Arc-kártyája is Önnel jött, minden ott töltött évével együtt. Reméljük, a { -brand-short-name } ugyanolyan kellemessé teszi a webet, mint az Arc tette.
import-report-nothing = Nincs új importálnivaló.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace importálva a { -brand-short-name }ba.
       *[other] { $workspaces } Workspace importálva a { -brand-short-name }ba.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } kedvenc importálva a { -brand-short-name }ba.
       *[other] { $favorites } kedvenc importálva a { -brand-short-name }ba.
    }
import-report-history = A böngészési előzményei importálva a { -brand-short-name }ba.
import-report-workspaces-favorites =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    } és { $favorites ->
        [one] { $favorites } kedvenc
       *[other] { $favorites } kedvenc
    } importálva a { -brand-short-name }ba.
import-report-workspaces-history =
    { $workspaces ->
        [one] { $workspaces } Workspace és a böngészési előzményei importálva a { -brand-short-name }ba.
       *[other] { $workspaces } Workspace és a böngészési előzményei importálva a { -brand-short-name }ba.
    }
import-report-favorites-history =
    { $favorites ->
        [one] { $favorites } kedvenc és a böngészési előzményei importálva a { -brand-short-name }ba.
       *[other] { $favorites } kedvenc és a böngészési előzményei importálva a { -brand-short-name }ba.
    }
import-report-all =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $favorites ->
        [one] { $favorites } kedvenc
       *[other] { $favorites } kedvenc
    } és a böngészési előzményei importálva a { -brand-short-name }ba.
import-failed-history = Nem sikerült importálni a(z) { $browser } előzményeit.
import-failed-open = Nem sikerült megnyitni a(z) { $browser } adatait. Exportálja a könyvjelzőit a(z) { $browser } böngészőből HTML-fájlként, és inkább azt importálja.
import-failed-read = Nem sikerült beolvasni a(z) { $browser } adatait. Exportálja a könyvjelzőit a(z) { $browser } böngészőből HTML-fájlként, és inkább azt importálja.
import-try-again = Újrapróbálkozás
import-bookmarks-file = Könyvjelzőfájl importálása…
import-send-report = Jelentés küldése…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Könyvjelzők menü
import-folder-other-bookmarks = Más könyvjelzők
