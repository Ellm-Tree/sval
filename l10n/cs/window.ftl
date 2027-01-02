# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nové okno Peek
menubar-launcher = Launcher…
menubar-restore-backup = Obnovit Workspacy ze zálohy…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Zapnout Zero-G
menubar-exit-zero-g = Ukončit Zero-G
menubar-card = Vaše karta { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspacy
menubar-workspaces-accesskey = W
menubar-new-workspace = Nový Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Skrýt lištu Workspacu
menubar-show-panel = Zobrazit lištu Workspacu
menubar-previous-workspace = Předchozí Workspace
menubar-next-workspace = Další Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Oblíbené
menubar-favorites-accesskey = b
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Přidat do oblíbených
menubar-remove-from-favorites = Odebrat z oblíbených
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Archiv
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Panel
menubar-tab-accesskey = P
menubar-reopen-last-closed-tab = Znovu otevřít naposledy zavřený panel
menubar-copy-address = Kopírovat adresu
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Kopírovat čistou adresu
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Spustit Markup
menubar-exit-markup = Ukončit Markup
menubar-take-screenshot = Pořídit snímek
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Rozšíření
menubar-extensions-accesskey = R
menubar-battery-saver = Úsporný režim
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Dokumentace aplikace { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Odeslat zpětnou vazbu…
menubar-reddit = { -brand-short-name } na Redditu
menubar-bluesky = { -brand-short-name } na Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Další nabídky

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Nástrojová lišta
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Připnutá rozšíření
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspacy
toolbar-workspaces-tooltip = Zobrazit nebo skrýt Workspacy
# The mark a private window shows.
toolbar-private-badge = Anonymní
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Zařízení
toolbar-media = Video a zvuk
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Nastavení webu
toolbar-translate = Přeložit
toolbar-reader-view = Zobrazení čtečky
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Zapnout zobrazení čtečky
toolbar-reader-view-close = Zavřít zobrazení čtečky
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Oblíbené
toolbar-favorite-add = Přidat do oblíbených
toolbar-favorite-remove = Odebrat z oblíbených
toolbar-split-view = Zobrazení Split
toolbar-battery-saver = Úsporný režim
toolbar-history = Historie
toolbar-downloads = Stahování
toolbar-notices = Upozornění
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Další nástroje

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Okno
toolbar-set-navigation = Navigace
toolbar-set-private-window = Anonymní okno
toolbar-set-privacy = Soukromí a zabezpečení
toolbar-set-address = Adresa
toolbar-set-site-controls = Ovládání webu
toolbar-set-page = Stránka
toolbar-set-more-tools = Další nástroje
toolbar-set-battery-saver = Úsporný režim
toolbar-set-extensions = Rozšíření
toolbar-set-split-view = Zobrazení Split
toolbar-set-records = Stahování a historie

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (jen na webových stránkách)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: zapnuto. Kliknutím JavaScript pro tento web vypnete a stránku znovu načtete.
       *[off] JavaScript: vypnuto. Kliknutím JavaScript pro tento web zapnete a stránku znovu načtete.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: zapnuto. Kliknutím JavaScript pro { $host } vypnete a stránku znovu načtete.
       *[off] JavaScript: vypnuto. Kliknutím JavaScript pro { $host } zapnete a stránku znovu načtete.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: pro tento web zapnuto vaším pravidlem. Kliknutím JavaScript vypnete a stránku znovu načtete.
       *[off] JavaScript: pro tento web vypnuto vaším pravidlem. Kliknutím JavaScript zapnete a stránku znovu načtete.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: pro { $host } zapnuto vaším pravidlem. Kliknutím JavaScript vypnete a stránku znovu načtete.
       *[off] JavaScript: pro { $host } vypnuto vaším pravidlem. Kliknutím JavaScript zapnete a stránku znovu načtete.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: zapnuto (v anonymním okně nelze změnit)
       *[off] JavaScript: vypnuto (v anonymním okně nelze změnit)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: pro tento web zapnuto vaším pravidlem (v anonymním okně nelze změnit)
       *[off] JavaScript: pro tento web vypnuto vaším pravidlem (v anonymním okně nelze změnit)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: pro { $host } zapnuto vaším pravidlem (v anonymním okně nelze změnit)
       *[off] JavaScript: pro { $host } vypnuto vaším pravidlem (v anonymním okně nelze změnit)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Zobrazit lištu Workspacu
toolbar-show-panel-named = Zobrazit lištu Workspacu, { $name }
toolbar-devices-in-use = { $devices }: právě se používá. Kliknutím zobrazíte lištu Workspacu.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Obrazovka
        [xr] VR headset
       *[serial] Sériové zařízení
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] kamera
        [microphone] mikrofon
        [screen] obrazovka
        [xr] VR headset
       *[serial] sériové zařízení
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Lišta Workspacu
shortcuts-group-favorites = Oblíbené
shortcuts-group-pins = Piny
shortcuts-group-links = Odkazy

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Zobrazit nebo skrýt lištu Workspacu
shortcuts-previous-workspace = Předchozí Workspace
shortcuts-next-workspace = Další Workspace
shortcuts-new-workspace = Nový Workspace
shortcuts-move-between-areas = Přecházet mezi adresním řádkem, lištou Workspacu a stránkou
shortcuts-next-row = Další řádek
shortcuts-previous-row = Předchozí řádek
shortcuts-first-row = První řádek
shortcuts-last-row = Poslední řádek
shortcuts-extend-down = Rozšířit výběr dolů
shortcuts-extend-up = Rozšířit výběr nahoru
shortcuts-toggle-selected = Vybrat řádek nebo zrušit jeho výběr
shortcuts-clear-selection = Zrušit výběr
shortcuts-go-to-row-by-name = Přejít na řádek podle názvu
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Napište první písmena názvu
shortcuts-open-group = Otevřít skupinu
shortcuts-close-group = Zavřít skupinu nebo přejít na skupinu řádku
shortcuts-activate-row = Zobrazit panel nebo otevřít či zavřít skupinu
shortcuts-rename = Přejmenovat
shortcuts-close-row = Zavřít panel nebo smazat skupinu
shortcuts-move-up = Posunout výše
shortcuts-move-down = Posunout níže
shortcuts-move-into-group = Přesunout do skupiny nad řádkem
shortcuts-move-out-of-group = Přesunout ze skupiny
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Další podokno ve Splitu
shortcuts-previous-pane = Předchozí podokno ve Splitu
shortcuts-move-pane-left = Posunout podokno ve Splitu doleva
shortcuts-move-pane-right = Posunout podokno ve Splitu doprava
shortcuts-row-menu = Otevřít nabídku řádku
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Rozšířit nebo zúžit lištu Workspacu, na jejím okraji

## Favorites' shortcuts

shortcuts-favorite-menu = Otevřít nabídku oblíbené položky, v nabídce Oblíbené
shortcuts-move-between-favorites = Přecházet mezi oblíbenými položkami na domovské stránce
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Šipky
shortcuts-move-favorite-left = Posunout oblíbenou položku na domovské stránce doleva
shortcuts-move-favorite-right = Posunout oblíbenou položku na domovské stránce doprava
shortcuts-add-favorite = Přidat stránku do oblíbených
shortcuts-manage-favorites = Spravovat oblíbené

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Přejít na pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Otevřít odkaz v Quick Peeku
shortcuts-toggle-history = Zobrazit nebo skrýt historii
shortcuts-show-history = Zobrazit historii
shortcuts-full-screen = Celá obrazovka
shortcuts-reader-view = Zobrazení čtečky
shortcuts-search-web = Vyhledat na webu
shortcuts-split-tab = Rozdělit panel nebo přidat podokno do jeho Splitu
shortcuts-separate-split = Zrušit Split
shortcuts-toggle-markup = Spustit nebo ukončit Markup
shortcuts-copy-clean-address = Zkopírovat adresu stránky bez sledovacích parametrů
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } nebo { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Zpět
favorites-menu-redo = Znovu
favorites-menu-open = Otevřít
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Otevřít v
favorites-menu-open-window = Otevřít v novém okně
favorites-menu-open-private = Otevřít v anonymním okně
# Opens every favorite in a folder.
favorites-menu-open-all = Otevřít vše
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Připnout
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Přesunout do oblíbených
favorites-menu-pin-here = Připnout k tomuto Workspacu
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Zobrazit v
favorites-menu-rename = Přejmenovat
favorites-menu-edit-address = Upravit adresu
favorites-menu-delete = Smazat
favorites-menu-cut = Vyjmout
favorites-menu-copy = Kopírovat
favorites-menu-paste = Vložit
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Přesunout do
favorites-menu-move-up = Posunout výše
favorites-menu-move-down = Posunout níže
favorites-menu-move-left = Posunout doleva
favorites-menu-move-right = Posunout doprava
favorites-menu-sort-by-name = Seřadit podle názvu
favorites-menu-new-folder = Nová složka
favorites-menu-new-separator = Nový oddělovač
favorites-menu-export = Exportovat…
favorites-menu-manage = Spravovat oblíbené…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Přejmenovat…
favorites-menu-edit-address-dialog = Upravit adresu…
favorites-menu-new-folder-dialog = Nová složka…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Jen na tomto zařízení
# The folder that holds every favorite.
favorites-menu-root-folder = Oblíbené
favorites-menu-untitled-folder = Složka bez názvu
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = ve složce { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Otevřít { $count } panel?
        [few] Otevřít { $count } panely?
        [many] Otevřít { $count } panelu?
       *[other] Otevřít { $count } panelů?
    }
favorites-menu-open-tabs-body = Otevření tolika panelů najednou může { -brand-short-name } zpomalit.
favorites-menu-open-tabs-warn = Varovat, pokud by otevření více panelů mohlo { -brand-short-name } zpomalit
favorites-menu-open-tabs-confirm = Otevřít panely

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Přejmenovat oblíbenou položku
favorites-menu-rename-folder-title = Přejmenovat složku
favorites-menu-rename-pin-title = Přejmenovat pin
favorites-menu-rename-pin-folder-title = Přejmenovat složku pinů
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Název
favorites-menu-rename-confirm = Přejmenovat
favorites-menu-edit-address-title = Upravit adresu
# The label of the field for a favorite's address.
favorites-menu-address-field = Adresa
favorites-menu-address-invalid = Tuto adresu { -brand-short-name } nemůže otevřít.
favorites-menu-edit-address-confirm = Uložit
favorites-menu-delete-folder-title = Smazat složku „{ $name }“?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Složka obsahuje { $count } oblíbenou položku. Příkazem Zpět v této nabídce ji vrátíte.
        [few] Složka obsahuje { $count } oblíbené položky. Příkazem Zpět v této nabídce je vrátíte.
        [many] Složka obsahuje { $count } oblíbené položky. Příkazem Zpět v této nabídce je vrátíte.
       *[other] Složka obsahuje { $count } oblíbených položek. Příkazem Zpět v této nabídce je vrátíte.
    }
favorites-menu-delete-folder-confirm = Smazat složku
favorites-menu-new-folder-title = Nová složka
favorites-menu-new-pin-folder-title = Vytvořit složku pinů
favorites-menu-new-folder-confirm = Vytvořit

## Manage Favorites

favorites-menu-editor-empty = Zatím jste nepřidali žádné oblíbené položky.
favorites-menu-editor-no-matches = Vašemu hledání neodpovídají žádné oblíbené položky.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nová složka
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Otevřít
favorites-menu-editor-key-rename = Přejmenovat
favorites-menu-editor-key-delete = Smazat
favorites-menu-editor-key-move = Přesunout
favorites-menu-editor-key-undo = Zpět
favorites-menu-editor-key-close = Zavřít
# The dialog's title.
favorites-menu-editor-title = Spravovat oblíbené
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Hledat v oblíbených
    .aria-label = Hledat v oblíbených
# The button that makes a folder.
favorites-menu-editor-new-folder = Nová složka
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Název
favorites-menu-editor-column-address = Adresa
favorites-menu-editor-column-folder = Složka
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Oblíbené
favorites-menu-editor-done = Hotovo

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] Smazána { $favorites } oblíbená položka
        [few] Smazány { $favorites } oblíbené položky
        [many] Smazáno { $favorites } oblíbené položky
       *[other] Smazáno { $favorites } oblíbených položek
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] Smazána { $folders } složka
        [few] Smazány { $folders } složky
        [many] Smazáno { $folders } složky
       *[other] Smazáno { $folders } složek
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] Smazán { $separators } oddělovač
        [few] Smazány { $separators } oddělovače
        [many] Smazáno { $separators } oddělovače
       *[other] Smazáno { $separators } oddělovačů
    }
favorites-menu-editor-deleted-favorite-folder =
    Smazáno: { $favorites ->
        [one] { $favorites } oblíbená položka
        [few] { $favorites } oblíbené položky
        [many] { $favorites } oblíbené položky
       *[other] { $favorites } oblíbených položek
    } a { $folders ->
        [one] { $folders } složka
        [few] { $folders } složky
        [many] { $folders } složky
       *[other] { $folders } složek
    }
favorites-menu-editor-deleted-favorite-separator =
    Smazáno: { $favorites ->
        [one] { $favorites } oblíbená položka
        [few] { $favorites } oblíbené položky
        [many] { $favorites } oblíbené položky
       *[other] { $favorites } oblíbených položek
    } a { $separators ->
        [one] { $separators } oddělovač
        [few] { $separators } oddělovače
        [many] { $separators } oddělovače
       *[other] { $separators } oddělovačů
    }
favorites-menu-editor-deleted-folder-separator =
    Smazáno: { $folders ->
        [one] { $folders } složka
        [few] { $folders } složky
        [many] { $folders } složky
       *[other] { $folders } složek
    } a { $separators ->
        [one] { $separators } oddělovač
        [few] { $separators } oddělovače
        [many] { $separators } oddělovače
       *[other] { $separators } oddělovačů
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Smazáno: { $favorites ->
        [one] { $favorites } oblíbená položka
        [few] { $favorites } oblíbené položky
        [many] { $favorites } oblíbené položky
       *[other] { $favorites } oblíbených položek
    }, { $folders ->
        [one] { $folders } složka
        [few] { $folders } složky
        [many] { $folders } složky
       *[other] { $folders } složek
    } a { $separators ->
        [one] { $separators } oddělovač
        [few] { $separators } oddělovače
        [many] { $separators } oddělovače
       *[other] { $separators } oddělovačů
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Povoleno na
extensions-menu-enabled-on-site = Povoleno na { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Připnout na lištu
extensions-menu-unpin = Odepnout z lišty
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Připnout na lištu
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Připnout na lištu ve
extensions-menu-select-all = Vybrat vše
extensions-menu-deselect-all = Zrušit výběr
extensions-menu-view-in-sidebar = Zobrazit v postranní liště
extensions-menu-manage = Nastavení tohoto rozšíření
extensions-menu-disable = Zakázat rozšíření…
extensions-menu-remove = Odebrat rozšíření
extensions-menu-disable-title = Zakázat { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = Rozšíření { $name } zmizí z nabídky rozšíření a nebude fungovat na žádném webu. Znovu ho můžete zapnout v Nastavení › Rozšíření.
extensions-menu-disable-confirm = Zakázat

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Na { $site } nic nevidí ani nemůže měnit
extensions-menu-can-one = Může { $first }
extensions-menu-can-two = Může { $first } a { $second }
extensions-menu-can-three = Může { $first }, { $second } a { $third }
extensions-menu-can-four = Může { $first }, { $second }, { $third } a { $fourth }
extensions-menu-can-pages = číst a měnit stránky na { $site }
extensions-menu-can-requests = vidět každé spojení, které stránky na { $site } navážou
extensions-menu-can-block = vidět a blokovat každé spojení, které stránky na { $site } navážou
extensions-menu-can-cookies = číst a měnit cookies z { $site }
extensions-menu-can-navigation = vidět, které stránky na { $site } otevíráte

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Otevřít odkaz v Quick Peeku
# A Peek is a small window of its own.
page-menu-open-link-peek = Otevřít odkaz v Peeku
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Otevřít odkaz ve Workspacu
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Otevřít odkaz v izolovaném panelu
page-menu-add-link-favorite = Přidat odkaz do oblíbených
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Spustit Markup
page-menu-exit-markup = Ukončit Markup

## The Reload button's menu

page-menu-reload = Znovu načíst
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Znovu načíst bez mezipaměti
page-menu-clear-cache-reload = Vymazat mezipaměť webu a znovu načíst

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Anonymní Peek
peek-tag-tooltip = Tento Peek není v žádném Workspacu.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Tento Peek není v žádném Workspacu. Pokud ho nebudete používat { $time }, { -brand-short-name } ho přesune do Historie › Archivované panely.
peek-tag-private-tooltip = Tento anonymní Peek se zavře, až zavřete anonymní okno, ze kterého jste ho otevřeli.
peek-tag-private-tooltip-idle = Tento anonymní Peek se zavře, až zavřete anonymní okno, ze kterého jste ho otevřeli, nebo pokud ho nebudete používat { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } týden
        [few] { $count } týdny
        [many] { $count } týdne
       *[other] { $count } týdnů
    }
peek-idle-days =
    { $count ->
        [one] { $count } den
        [few] { $count } dny
        [many] { $count } dne
       *[other] { $count } dní
    }
peek-idle-hours =
    { $count ->
        [one] { $count } hodinu
        [few] { $count } hodiny
        [many] { $count } hodiny
       *[other] { $count } hodin
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minutu
        [few] { $count } minuty
        [many] { $count } minuty
       *[other] { $count } minut
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeky
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = teď
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Zavřít
peek-switcher-close-named = Zavřít { $title }
peek-switcher-close-all = Zavřít všechny Peeky

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace „{ $name }“
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Bez názvu
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Otevřít v { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Otevřít ve { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Otevřít v anonymním okně
peek-open-private-label = Otevřít v: { $name }
peek-open-private-name = Anonymní okno
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Otevřít v jiném Workspacu
peek-open-new-window = Otevřít v novém okně ({ $click })
peek-open-in-new-window = Otevřít ve { $workspace } v novém okně
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Izolovaný: weby tady nevidí přihlášení z jiných Workspaců
peek-isolated-hint = Izolovaný. Možná se budete muset přihlásit znovu.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Tuto stránku nelze otevřít ve { $workspace }
peek-cant-open-body-signed-in = Tento Peek je přihlášen jako jiný Workspace, takže by se stránka musela ve { $workspace } načíst znovu, a tuto stránku tak načíst nelze.
peek-cant-open-body-isolated = { $workspace } je izolovaný, takže by se stránka musela ve { $workspace } načíst znovu, a tuto stránku tak načíst nelze.
peek-cant-open-body-own-sign-ins = Stránka tohoto Peeku má vlastní přihlášení, takže by se musela ve { $workspace } načíst znovu, a tuto stránku tak načíst nelze.
peek-cant-open-confirm = OK
peek-reload-title = Otevřít ve { $workspace }?
peek-reload-body-signed-in = Tento Peek je přihlášen jako jiný Workspace, takže se tato stránka znovu načte s přihlášeními, která má { $workspace }, a možná se budete muset přihlásit znovu. Stránka ztratí historii pro krok zpět a vše, co do ní bylo napsáno.
peek-reload-body-isolated = { $workspace } je izolovaný, takže se tato stránka znovu načte s jeho přihlášeními a možná se budete muset přihlásit znovu. Stránka ztratí historii pro krok zpět a vše, co do ní bylo napsáno.
peek-reload-body-own-sign-ins = Stránka tohoto Peeku má vlastní přihlášení, takže se znovu načte s přihlášeními, která má { $workspace }, a možná se budete muset přihlásit znovu. Stránka ztratí historii pro krok zpět a vše, co do ní bylo napsáno.
peek-reload-quiet = Nepřipomínat, že se odkazy v izolovaných Workspacech načítají znovu
peek-reload-confirm = Otevřít

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking otevřel tento odkaz ve { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Nastavení

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Kopírovat adresu
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Otevřít ve Splitu
quick-peek-open-as-tab = Otevřít jako panel
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Zavřít Quick Peek
quick-peek-close-tooltip = Zavřít ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Z pinu { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Zobrazit tuto stránku vedle tohoto panelu ve Splitu
quick-peek-split-join = Přidat tuto stránku do tohoto Splitu
quick-peek-split-full = Zobrazení Split pojme nejvýše { $count } stránek a tento Split je plný
quick-peek-split-pin = Split nelze vytvořit, protože stránka, ze které jste tento Quick Peek otevřeli, je pin

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Hledat v historii
# The button that opens the menu of groupings and orders below.
history-group-by = Seskupit podle
# The name of the switch between the four lists below.
history-lists-label = Zobrazit
history-list-all = Vše
history-list-closed = Zavřené
history-list-archived = Archivované
# Closed tabs that had text typed into their page.
history-list-drafts = Koncepty
# The name of the switch between the two scopes below.
history-scope-label = Zobrazit historii
history-scope-this-workspace = Tento Workspace
history-scope-all-workspaces = Všechny Workspacy
# The list's name.
history-list-label = Historie
# The panel's page's title.
history-panel-title = Historie
history-clear-recent = Vymazat nedávnou historii…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Vymazat nedávnou historii

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Datum
history-group-site = Web
history-group-date-site = Datum a web
history-group-none = Žádné
history-sort-recent = Nejnovější
history-sort-visited = Nejnavštěvovanější

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Koncept
history-mark-closed = Zavřeno
history-mark-archived = Archivováno
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, obnoveno
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Smazaný Workspace

## The list with nothing to show

history-empty-this-workspace = V tomto Workspacu není žádná historie
history-empty-all = Žádná historie
# Nothing matches the search.
history-empty-matches = Žádné shody
history-empty-archived = Žádné archivované panely
history-empty-closed = Žádné zavřené panely
history-empty-drafts = Žádné koncepty

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Znovu otevřít panel
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Kopírovat napsaný text
history-menu-copy-address = Kopírovat adresu
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Kopírovat čistou adresu
history-menu-delete-closed-tab = Smazat zavřený panel
history-menu-delete-archived-tab = Smazat archivovaný panel
history-menu-delete-page = Smazat stránku
history-menu-open-here = Otevřít v tomto Workspacu
history-menu-open-there = Otevřít ve Workspacu { $name }
history-menu-open-peek = Otevřít v Peeku
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Otevřít v Quick Peeku
history-menu-split = Rozdělit s tímto panelem
history-menu-create-markup = Spustit Markup
history-menu-forget-site = Odebrat celý web…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Vymazat nedávnou historii
history-clear-data-title = Vymazat data prohlížení
history-clear-on-close-title = Vymazat při zavření aplikace { -brand-short-name }
history-clear-confirm = Vymazat
history-clear-on-close-confirm = Uložit změny
# On the button while the clear runs.
history-clearing = Mazání…
# The name of the menu of time ranges.
history-clear-range-label = Časové období
history-clear-cancel = Zrušit

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Poslední hodina
history-clear-range-two-hours = Poslední dvě hodiny
history-clear-range-four-hours = Poslední čtyři hodiny
history-clear-range-today = Od { $time }
history-clear-range-everything = Vše

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Historie prohlížení a stahování
history-clear-history-note = { -brand-short-name } zapomene weby, které jste navštívili, a soubory, které jste stáhli.
history-clear-cookies = Cookies a data stránek
history-clear-cookies-note = Budete odhlášeni z webů a vyprázdní se vaše nákupní košíky.
history-clear-cache = Dočasně uložené soubory a stránky
history-clear-cache-note = { -brand-short-name } smaže uložené kopie stránek a souborů, díky kterým se weby načítají rychleji.
history-clear-forms = Uložené údaje z formulářů
history-clear-forms-note = { -brand-short-name } zapomene jména, e-mailové adresy a vše ostatní, co jste napsali do formulářů.
history-clear-site-settings = Nastavení webů
history-clear-site-settings-note = { -brand-short-name } vrátí oprávnění a nastavení, která jste pro weby změnili, na výchozí hodnoty.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } vrátí oprávnění a velikost stránky, které jste pro weby v tomto časovém období změnili, na výchozí hodnoty. Ostatní nastavení webů zůstanou, pokud nezvolíte Vše.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Čí historie
history-clear-scope-device = Historie tohoto zařízení
history-clear-scope-all = Historie všech zařízení
history-clear-scope-note = Část historie může zůstat na vašich ostatních zařízeních.
history-clear-everything-warning = { -brand-short-name } vymaže vše, co jste zaškrtli. Tuto akci nelze vzít zpět.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Upozornění
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Toto zařízení se nesynchronizuje s vaším druhým zařízením
notices-pairing-refused = Kód z vašeho druhého zařízení nefungoval.
notices-pairing-stopped = Hledání kódu z vašeho druhého zařízení bylo ukončeno.
notices-pairing-enter-code = Zadat kód znovu
notices-pairing-dismiss = Teď ne
notices-search-title = Váš vyhledávač se změnil
notices-search-engine-removed = Vyhledávač { $oldEngine } už v aplikaci { -brand-short-name } není dostupný. Teď vyhledáváte pomocí { $newEngine }.
notices-search-settings-reset = Nastavení vyhledávání se nepodařilo přečíst. Teď vyhledáváte pomocí { $newEngine }.
notices-search-settings = Nastavení vyhledávání
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Pro dokončení aktualizace zavřete druhou spuštěnou kopii aplikace { -brand-short-name }.
notices-update-other-copy-restart = Přesto aktualizovat a restartovat
notices-update-other-copy-dismiss = Teď ne
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Připnout na lištu

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Historie
sidebar-markup-notes = Poznámky Markupu
sidebar-close = Zavřít postranní lištu
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Změnit šířku postranní lišty

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Zpět
# The button that closes the message.
undo-dismiss = Zavřít
