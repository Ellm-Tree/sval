# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Hledání dalších prohlížečů…
import-none-found = Na tomto zařízení nebyly nalezeny žádné další prohlížeče.
# The name of the list of browsers.
import-sources-label = Prohlížeče
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Nalezen { $count } prohlížeč, ze kterého lze importovat.
        [few] Nalezeny { $count } prohlížeče, ze kterých lze importovat.
        [many] Nalezeno { $count } prohlížeče, ze kterých lze importovat.
       *[other] Nalezeno { $count } prohlížečů, ze kterých lze importovat.
    }
import-add-file = Importovat soubor záložek…
# "Export" is a command in the other browser.
import-add-file-hint = Soubor záložek získáte tak, že ve svém druhém prohlížeči otevřete správce záložek a zvolíte Exportovat.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Import souboru záložek
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Export z Arcu
import-could-not-read = Soubor { $name } se nepodařilo přečíst.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspacy
import-term-workspaces-meaning = Skupiny panelů, například jedna na práci a jedna na doma.
import-term-favorites = Oblíbené
import-term-favorites-meaning = Odkazy, které můžete otevřít z kteréhokoli Workspacu.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Soubor záložek
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Skrýt podrobnosti: { $title }
import-row-show-details = Zobrazit podrobnosti: { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Pokud chcete importovat z prohlížeče { $browser }, povolte { -brand-short-name } v Nastavení systému › Soukromí a zabezpečení › Plný přístup k disku.
import-row-open-system-settings = Otevřít Nastavení systému
import-row-unreadable-file = Tento soubor se nepodařilo přečíst.
import-row-unreadable-browser = Tento prohlížeč se nepodařilo přečíst.
import-row-quit-first = Prohlížeč { $browser } nelze číst, dokud je otevřený. Ukončete { $browser } a zkuste to znovu.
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
        [few] { $windows } Workspacy
        [many] { $windows } Workspacu
       *[other] { $windows } Workspaců
    }, { $tabs ->
        [one] { $tabs } panel
        [few] { $tabs } panely
        [many] { $tabs } panelu
       *[other] { $tabs } panelů
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
        [few] { $windows } Workspacy
        [many] { $windows } Workspacu
       *[other] { $windows } Workspaců
    }, { $tabs ->
        [one] { $tabs } panel
        [few] { $tabs } panely
        [many] { $tabs } panelu
       *[other] { $tabs } panelů
    }, { $bookmarks ->
        [one] { $bookmarks } záložka
        [few] { $bookmarks } záložky
        [many] { $bookmarks } záložky
       *[other] { $bookmarks } záložek
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
        [few] { $windows } Spacy
        [many] { $windows } Spacu
       *[other] { $windows } Spaců
    }, { $tabs ->
        [one] { $tabs } panel
        [few] { $tabs } panely
        [many] { $tabs } panelu
       *[other] { $tabs } panelů
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
        [few] { $windows } Spacy
        [many] { $windows } Spacu
       *[other] { $windows } Spaců
    }, { $tabs ->
        [one] { $tabs } panel
        [few] { $tabs } panely
        [many] { $tabs } panelu
       *[other] { $tabs } panelů
    }, { $bookmarks ->
        [one] { $bookmarks } záložka
        [few] { $bookmarks } záložky
        [many] { $bookmarks } záložky
       *[other] { $bookmarks } záložek
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } záložka
        [few] { $bookmarks } záložky
        [many] { $bookmarks } záložky
       *[other] { $bookmarks } záložek
    }
import-summary-nothing = Nic k importu
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } záložka. Otevřené panely jsou zašifrované.
        [few] { $bookmarks } záložky. Otevřené panely jsou zašifrované.
        [many] { $bookmarks } záložky. Otevřené panely jsou zašifrované.
       *[other] { $bookmarks } záložek. Otevřené panely jsou zašifrované.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. { $count } profil se nepodařilo přečíst.
        [few] { $summary }. { $count } profily se nepodařilo přečíst.
        [many] { $summary }. { $count } profilu se nepodařilo přečíst.
       *[other] { $summary }. { $count } profilů se nepodařilo přečíst.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Ukončete { $browser } a zkuste to znovu.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. { $count } profil se nepodařilo přečíst. Ukončete { $browser } a zkuste to znovu.
        [few] { $summary }. { $count } profily se nepodařilo přečíst. Ukončete { $browser } a zkuste to znovu.
        [many] { $summary }. { $count } profilu se nepodařilo přečíst. Ukončete { $browser } a zkuste to znovu.
       *[other] { $summary }. { $count } profilů se nepodařilo přečíst. Ukončete { $browser } a zkuste to znovu.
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
import-folded-no-workspace = Žádný Workspace
import-folded-no-space = Žádný Space
import-folded-workspaces = Workspacy: { $kept } z { $total }
import-folded-spaces = Spacy: { $kept } z { $total }
import-folded-bookmarks-favorites = Záložky do oblíbených
import-folded-bookmarks-favorites-later = záložky do oblíbených
import-folded-bookmarks-workspace = Záložky do „{ $name }“
import-folded-bookmarks-workspace-later = záložky do „{ $name }“
import-folded-no-bookmarks = Bez záložek
import-folded-no-bookmarks-later = bez záložek
import-folded-history = Historie
import-folded-history-later = historie
import-folded-no-history = Bez historie
import-folded-no-history-later = bez historie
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
import-encrypted-note = Prohlížeč { $browser } uchovává otevřené panely zašifrované, takže se neimportují. Pokud chcete otevřené panely přenést, zvolte v prohlížeči { $browser } příkaz „Přidat všechny panely do záložek…“ a potom tuto složku importujte do Workspacu.
# The heading over the list of Workspaces to import.
import-windows-title = Workspacy
import-windows-title-spaces = Z každého Spacu se stane Workspace
import-isolated-hint = Izolované Workspacy mají vlastní přihlášení. Web v jednom z nich neví, že jste ke stejnému webu přihlášeni v jiném.
# A switch on each Workspace's line.
import-isolated = Izolovaný
import-isolated-title = Izolovaný: weby tady nevidí přihlášení z jiných Workspaců
# The names of the field that holds a Workspace's name.
import-window-name-label = Název Workspacu pro { $source }, Workspace { $number }
import-window-name-label-space = Název Workspacu pro { $source }, Space { $number }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importovat { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } okno { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } panel
        [few] { $count } panely
        [many] { $count } panelu
       *[other] { $count } panelů
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } panel
        [few] { $count } panely
        [many] { $count } panelu
       *[other] { $count } panelů
    }, { $groups ->
        [one] { $groups } skupina
        [few] { $groups } skupiny
        [many] { $groups } skupiny
       *[other] { $groups } skupin
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } panel
        [few] { $count } panely
        [many] { $count } panelu
       *[other] { $count } panelů
    }, { $groups ->
        [one] { $groups } složka
        [few] { $groups } složky
        [many] { $groups } složky
       *[other] { $groups } složek
    }
import-history = Importovat i historii z prohlížeče { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Archivovat panely, které jste nepoužili, jako to dělal { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Archivovat panely nepoužité déle než

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Skupiny
import-preview-folders = Složky
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } panel
        [few] { $path } · { $count } panely
        [many] { $path } · { $count } panelu
       *[other] { $path } · { $count } panelů
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Mimo skupiny · { $count }
import-preview-loose-folder = Mimo složky · { $count }
import-preview-pick-group = Vyberte skupinu a zobrazí se její panely.
import-preview-pick-folder = Vyberte složku a zobrazí se její panely.
# Ends a list that shows only its first few tabs.
import-preview-more = a další ({ $count })

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Vyberte, jak importovat { $count } záložku z prohlížeče { $browser }:
        [few] Vyberte, jak importovat { $count } záložky z prohlížeče { $browser }:
        [many] Vyberte, jak importovat { $count } záložky z prohlížeče { $browser }:
       *[other] Vyberte, jak importovat { $count } záložek z prohlížeče { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Vyberte, jak importovat { $count } záložku ze souboru:
        [few] Vyberte, jak importovat { $count } záložky ze souboru:
        [many] Vyberte, jak importovat { $count } záložky ze souboru:
       *[other] Vyberte, jak importovat { $count } záložek ze souboru:
    }
import-bookmarks-favorites = Do oblíbených
import-bookmarks-workspace = Do Workspacu
import-bookmarks-none = Neimportovat
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Název Workspacu pro záložky z prohlížeče { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } záložky

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Žádná uložená hesla k přesunutí
import-logins-none-sub =
    { $noneCount ->
        [one] V prohlížeči { $noneNames } nejsou žádná uložená hesla.
        [few] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
        [many] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
       *[other] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
    }
import-logins-title = Přesuňte svá hesla do svého správce hesel
import-logins-sub = { -brand-short-name } hesla neimportuje.
import-logins-sub-have =
    { -brand-short-name } hesla neimportuje. { $count ->
        [one] V prohlížeči { $names } jsou uložená hesla.
        [few] V prohlížečích { $names } jsou uložená hesla.
        [many] V prohlížečích { $names } jsou uložená hesla.
       *[other] V prohlížečích { $names } jsou uložená hesla.
    }
import-logins-sub-none =
    { -brand-short-name } hesla neimportuje. { $noneCount ->
        [one] V prohlížeči { $noneNames } nejsou žádná uložená hesla.
        [few] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
        [many] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
       *[other] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
    }
import-logins-sub-have-none =
    { -brand-short-name } hesla neimportuje. { $count ->
        [one] V prohlížeči { $names } jsou uložená hesla.
        [few] V prohlížečích { $names } jsou uložená hesla.
        [many] V prohlížečích { $names } jsou uložená hesla.
       *[other] V prohlížečích { $names } jsou uložená hesla.
    } { $noneCount ->
        [one] V prohlížeči { $noneNames } nejsou žádná uložená hesla.
        [few] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
        [many] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
       *[other] V prohlížečích { $noneNames } nejsou žádná uložená hesla.
    }
import-logins-hide-steps = Skrýt postup
import-logins-show-steps = Zobrazit postup
import-logins-step-export = Exportujte svá hesla z: { $names }
import-logins-step-import-into = Importujte soubor do správce hesel { $manager }
import-logins-step-import = Importujte soubor do správce hesel, který používáte.
import-logins-step-delete = Exportovaný soubor smažte. Kdokoli, kdo soubor otevře, si může vaše hesla přečíst.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } a { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Hesla a automatické vyplňování › Správce hesel Google › Nastavení › Exportovat hesla
import-export-steps-edge = ⋯ › Hesla › ⋯ › Exportovat hesla
import-export-steps-brave = Otevřete brave://password-manager/settings a potom Exportovat hesla
import-export-steps-vivaldi = Otevřete vivaldi://password-manager/settings a potom Exportovat hesla
import-export-steps-arc = Otevřete arc://password-manager/settings a potom Export passwords
import-export-steps-dia = Otevřete chrome://password-manager/settings a potom Export passwords
import-export-steps-safari = V aplikaci Hesla zvolte Soubor › Exportovat všechna hesla do souboru…
import-export-steps-firefox = ☰ › Hesla, potom ⋯ › Exportovat hesla…
import-export-steps-zen = Otevřete about:logins, potom ⋯ › Exportovat hesla…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , probíhá import
import-progress-done = , importováno
import-progress-failed = , nezdařilo se
# Buttons at the foot of the import.
import-start-browsing = Začít prohlížet
import-close = Zavřít
import-cancel = Zrušit
# The button that starts the import.
import-confirm = Importovat
import-done = Hotovo
# The dialog's title.
import-title = Import z jiného prohlížeče
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Prohlížeče
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Průběh importu
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Vítá vás { -brand-short-name }! Jako poctu Arcu jsme s vámi přenesli i vaši kartu Arc se všemi roky, které jste tam strávili. Doufáme, že vám { -brand-short-name } web zpříjemní stejně jako Arc.
import-report-nothing = Nic nového k importu.
import-report-workspaces =
    { $workspaces ->
        [one] Do aplikace { -brand-short-name } byl importován { $workspaces } Workspace.
        [few] Do aplikace { -brand-short-name } byly importovány { $workspaces } Workspacy.
        [many] Do aplikace { -brand-short-name } bylo importováno { $workspaces } Workspacu.
       *[other] Do aplikace { -brand-short-name } bylo importováno { $workspaces } Workspaců.
    }
import-report-favorites =
    { $favorites ->
        [one] Do aplikace { -brand-short-name } byla importována { $favorites } oblíbená položka.
        [few] Do aplikace { -brand-short-name } byly importovány { $favorites } oblíbené položky.
        [many] Do aplikace { -brand-short-name } bylo importováno { $favorites } oblíbené položky.
       *[other] Do aplikace { -brand-short-name } bylo importováno { $favorites } oblíbených položek.
    }
import-report-history = Do aplikace { -brand-short-name } byla importována vaše historie prohlížení.
import-report-workspaces-favorites =
    Importováno do aplikace { -brand-short-name }: { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspacy
        [many] { $workspaces } Workspacu
       *[other] { $workspaces } Workspaců
    } a { $favorites ->
        [one] { $favorites } oblíbená položka
        [few] { $favorites } oblíbené položky
        [many] { $favorites } oblíbené položky
       *[other] { $favorites } oblíbených položek
    }.
import-report-workspaces-history =
    Importováno do aplikace { -brand-short-name }: { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspacy
        [many] { $workspaces } Workspacu
       *[other] { $workspaces } Workspaců
    } a vaše historie prohlížení.
import-report-favorites-history =
    Importováno do aplikace { -brand-short-name }: { $favorites ->
        [one] { $favorites } oblíbená položka
        [few] { $favorites } oblíbené položky
        [many] { $favorites } oblíbené položky
       *[other] { $favorites } oblíbených položek
    } a vaše historie prohlížení.
import-report-all =
    Importováno do aplikace { -brand-short-name }: { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspacy
        [many] { $workspaces } Workspacu
       *[other] { $workspaces } Workspaců
    }, { $favorites ->
        [one] { $favorites } oblíbená položka
        [few] { $favorites } oblíbené položky
        [many] { $favorites } oblíbené položky
       *[other] { $favorites } oblíbených položek
    } a vaše historie prohlížení.
import-failed-history = Historii prohlížeče { $browser } se nepodařilo importovat.
import-failed-open = Data prohlížeče { $browser } se nepodařilo otevřít. Exportujte z prohlížeče { $browser } záložky jako soubor HTML a importujte ho.
import-failed-read = Data prohlížeče { $browser } se nepodařilo přečíst. Exportujte z prohlížeče { $browser } záložky jako soubor HTML a importujte ho.
import-try-again = Zkusit znovu
import-bookmarks-file = Importovat soubor záložek…
import-send-report = Odeslat hlášení…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Nabídka záložek
import-folder-other-bookmarks = Ostatní záložky
