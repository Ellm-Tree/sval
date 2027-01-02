# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Otevřené panely
launcher-section-favorites =
    .label = Piny a oblíbené
launcher-section-history =
    .label = Historie
launcher-section-suggestions =
    .label = Návrhy vyhledávání

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Nedávné panely

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Časté weby

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Nedávná hledání

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Kalkulačka
launcher-section-convert =
    .label = Převod
launcher-section-date =
    .label = Datum
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Vyhledat
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Nedávné výpočty

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, ve Workspacu { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Příkazy aplikace { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Přejít na { $name }
launcher-command-go-to-workspace-synonyms = workspace, pracovní prostor, přepnout, switch
launcher-command-go-to-workspace-description = Zobrazit panely Workspacu v tomto okně
launcher-command-next-workspace = Další Workspace
launcher-command-next-workspace-synonyms = přepnout workspace, pracovní prostor, vpřed, následující, switch workspace, space
launcher-command-next-workspace-description = Zobrazit v tomto okně další Workspace ze seznamu
launcher-command-previous-workspace = Předchozí Workspace
launcher-command-previous-workspace-synonyms = přepnout workspace, pracovní prostor, zpět, switch workspace, space
launcher-command-previous-workspace-description = Zobrazit v tomto okně předchozí Workspace ze seznamu
launcher-command-new-workspace = Nový Workspace
launcher-command-new-workspace-synonyms = přidat workspace, vytvořit workspace, pracovní prostor, add workspace, create workspace, space
launcher-command-new-workspace-description = Založit prázdný Workspace pro novou sadu panelů
launcher-command-rename-workspace = Přejmenovat Workspace
launcher-command-rename-workspace-synonyms = upravit workspace, název, jméno, barva, emoji, edit workspace, color
launcher-command-rename-workspace-description = Změnit název, barvu a emoji tohoto Workspacu
launcher-command-move-tab = Přesunout tento panel do…
launcher-command-move-tab-synonyms = poslat panel, workspace, pracovní prostor, send tab
launcher-command-move-tab-description = Poslat aktuální panel do jiného Workspacu
launcher-command-rename-tab = Přejmenovat tento panel
launcher-command-rename-tab-synonyms = název, jméno, titulek, popisek, name, title
launcher-command-rename-tab-description = Dát panelu vlastní název
launcher-command-remove-tab-name = Odebrat název tohoto panelu
launcher-command-remove-tab-name-synonyms = vymazat název, obnovit název, zrušit přejmenování, titulek stránky, clear name, reset name
launcher-command-remove-tab-name-description = Znovu zobrazovat na panelu titulek stránky
launcher-command-pin = Připnout tento panel
launcher-command-pin-synonyms = pin, ponechat, přišpendlit, keep, stick
launcher-command-pin-description = Udělat z panelu pin nad panely v každém Workspacu
launcher-command-pin-here = Připnout tento panel k tomuto Workspacu
launcher-command-pin-here-synonyms = pin, ponechat, jen tady, tento workspace, keep, stick, only here
launcher-command-pin-here-description = Udělat z panelu pin nad panely jen v tomto Workspacu
launcher-command-unpin = Přesunout tento pin do oblíbených
launcher-command-unpin-synonyms = odepnout, odebrat pin, oblíbené, unpin, remove pin, favorite
launcher-command-unpin-description = Odebrat pin a ponechat stránku v oblíbených
launcher-command-add-favorite = Přidat do oblíbených
launcher-command-add-favorite-synonyms = záložka, hvězdička, oblíbené, uložit stránku, bookmark, star, favorite
launcher-command-add-favorite-description = Uložit stránku do oblíbených
launcher-command-manage-favorites = Spravovat oblíbené
launcher-command-manage-favorites-synonyms = záložky, uspořádat, upravit oblíbené, knihovna, bookmarks, favorites
launcher-command-manage-favorites-description = Přesouvat, přejmenovávat a mazat více oblíbených položek najednou
launcher-command-copy-address = Kopírovat adresu
launcher-command-copy-address-synonyms = url, odkaz, kopírovat odkaz, link, copy link
launcher-command-copy-address-description = Vložit adresu stránky do schránky
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Adresa zkopírována
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Adresy zkopírovány
launcher-command-copy-clean-address = Kopírovat čistou adresu
launcher-command-copy-clean-address-synonyms = url, odkaz, kopírovat odkaz, čistý odkaz, sledování, link, copy link, clean link, tracking, utm
launcher-command-copy-clean-address-description = Zkopírovat adresu stránky bez sledovacích parametrů
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Čistá adresa zkopírována
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Čisté adresy zkopírovány
launcher-command-copy-markdown-link = Kopírovat odkaz v Markdownu
launcher-command-copy-markdown-link-synonyms = md, markdown, odkaz, kopírovat odkaz, titulek, link, copy link, title
launcher-command-copy-markdown-link-description = Zkopírovat titulek a adresu stránky jako odkaz v Markdownu
launcher-command-unload-tab = Uspat tento panel
launcher-command-unload-tab-synonyms = uvolnit, paměť, spánek, pozastavit, unload, memory, suspend, discard, sleep
launcher-command-unload-tab-description = Uvolnit paměť panelu, dokud se na něj nevrátíte
launcher-command-keep-tab-loaded = Nechat tento panel vzhůru
launcher-command-keep-tab-loaded-synonyms = neuspávat, nechat načtený, paměť, pozadí, keep loaded, never sleep, memory, background
launcher-command-keep-tab-loaded-description = Zabránit aplikaci { -brand-short-name } v uspání panelu
launcher-command-let-tab-unload = Povolit uspání tohoto panelu
launcher-command-let-tab-unload-synonyms = nechat vzhůru, uspat, spánek, paměť, keep awake, keep loaded, sleep, memory, unload
launcher-command-let-tab-unload-description = Dovolit aplikaci { -brand-short-name } uspat panel kvůli úspoře paměti
launcher-command-duplicate = Duplikovat panel
launcher-command-duplicate-synonyms = kopírovat panel, klonovat, panel, copy tab, clone, tab
launcher-command-duplicate-description = Otevřít druhou kopii stránky v novém panelu
launcher-command-archive = Archivovat tento panel
launcher-command-archive-synonyms = odložit, neaktivní, později, archiv, put away, idle, later
launcher-command-archive-description = Přesunout panel do Historie › Archivované panely
launcher-command-reopen-tab = Znovu otevřít zavřený panel
launcher-command-reopen-tab-synonyms = vrátit zavření, obnovit panel, zavřený panel, undo close, restore tab, closed tab
launcher-command-reopen-tab-description = Vrátit panel, který jste zavřeli naposledy
launcher-command-mute = Vypnout zvuk panelu
launcher-command-mute-synonyms = zvuk, audio, ztlumit, ticho, sound, mute, silence
launcher-command-mute-description = Vypnout zvuk z panelu
launcher-command-unmute = Zapnout zvuk panelu
launcher-command-unmute-synonyms = zvuk, audio, sound, unmute
launcher-command-unmute-description = Znovu zapnout zvuk panelu
launcher-command-reader-view = Zobrazení čtečky
launcher-command-reader-view-synonyms = čtečka, čtení, článek, číst, reader, reading, article
launcher-command-reader-view-description = Zobrazit článek bez zbytku webu okolo
launcher-command-split-with = Rozdělit s…
launcher-command-split-with-synonyms = split, dlaždice, vedle sebe, podokno, rozdělené zobrazení, tile, side by side, pane, split view
launcher-command-split-with-description = Zobrazit panel vedle jiného panelu ve Splitu
launcher-command-close-split = Zavřít Split
launcher-command-close-split-synonyms = oddělit, zrušit split, ukončit split, separate, unsplit, end split
launcher-command-close-split-description = Rozdělit Split na jednotlivé panely
launcher-command-swap-panes = Prohodit podokna
launcher-command-swap-panes-synonyms = obrátit, přehodit, split, reverse, flip
launcher-command-swap-panes-description = Prohodit strany, na kterých jsou dva panely Splitu
launcher-command-toggle-panel = Zobrazit nebo skrýt lištu Workspacu
launcher-command-toggle-panel-synonyms = postranní lišta, lišta, lišta workspacu, panely, sidebar, panel, workspace panel, tabs
launcher-command-toggle-panel-description = Zobrazit nebo skrýt seznam panelů na straně okna
launcher-command-enter-full-screen = Přejít na celou obrazovku
launcher-command-enter-full-screen-synonyms = celá obrazovka, prezentace, fullscreen, presentation
launcher-command-enter-full-screen-description = Vyplnit oknem celou obrazovku
launcher-command-exit-full-screen = Ukončit režim celé obrazovky
launcher-command-exit-full-screen-synonyms = celá obrazovka, opustit, obnovit, fullscreen, leave, restore
launcher-command-exit-full-screen-description = Zmenšit okno zpět z celé obrazovky
launcher-command-create-markup = Spustit Markup
launcher-command-create-markup-synonyms = markup, anotace, anotovat, poznámka, poznámky, zvýraznit, komentář, úkol, zpětná vazba, annotate, mark up, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = Zvýrazňovat text a připínat k této stránce úkoly a komentáře
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Odkaz zkopírován i s poznámkami Markupu
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Tato stránka má příliš mnoho poznámek nebo odpovědí na sdílení
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } může z jedné stránky sdílet nejvýše { $notes } poznámek a { $replies } odpovědí.
launcher-command-exit-markup = Ukončit Markup
launcher-command-exit-markup-synonyms = markup, anotace, hotovo, opustit, annotate, mark up, done, leave
launcher-command-exit-markup-description = Přestat přidávat poznámky k této stránce
launcher-command-enter-zero-g = Zapnout Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, plovoucí adresní řádek, bez rozptylování, soustředění, sklo, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = Skrýt lištu Workspacu a nechat adresní řádek vznášet se nad stránkou
launcher-command-exit-zero-g = Ukončit Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, plovoucí adresní řádek, opustit, obnovit, nástrojová lišta, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = Vrátit nástrojovou lištu a lištu Workspacu tak, jak jste je měli před Zero-G
launcher-command-site-privacy = Soukromí a zabezpečení
launcher-command-site-privacy-synonyms = web, sledovací prvky, oprávnění, štít, ochrana, site, trackers, permissions, shield, protections
launcher-command-site-privacy-description = Zjistit, co { -brand-short-name } na webu blokuje, a změnit ochranu na webu
launcher-command-site-settings = Nastavení webu
launcher-command-site-settings-synonyms = oprávnění, kamera, mikrofon, poloha, oznámení, média, automatické přehrávání, javascript, permissions, camera, microphone, location, notifications, media, autoplay
launcher-command-site-settings-description = Zvolit, co může web používat, například kameru a vaši polohu
launcher-command-style-site = Nastavit Colorshift pro tento web
launcher-command-style-site-synonyms = colorshift, styl, barvy, tmavý režim, písmo, motiv, vzhled, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = Změnit barvy a písma webu
launcher-command-clear-site-data = Vymazat data stránek
launcher-command-clear-site-data-synonyms = cookies, odhlásit, zapomenout web, sign out, forget site
launcher-command-clear-site-data-description = Smazat cookies a uložená data webu
launcher-command-block-javascript = Blokovat JavaScript
launcher-command-block-javascript-description = Zabránit spouštění skriptů na webu
launcher-command-allow-javascript = Povolit JavaScript
launcher-command-allow-javascript-description = Znovu povolit spouštění skriptů na webu
launcher-command-javascript-synonyms = js, skripty, scripts, javascript
launcher-command-give-back = Vrátit Workspace
launcher-command-give-back-synonyms = agent, vrátit ovládání, return control
launcher-command-give-back-description = Předat Workspace zpět agentovi, od kterého jste převzali ovládání
launcher-command-agent-settings = Nastavení přístupu agentů
launcher-command-agent-settings-synonyms = agenti, mcp, párování, agents, pairing
launcher-command-agent-settings-description = Zapnout přístup agentů, připojit AI aplikace a zvolit, co může každý spárovaný agent dělat
launcher-command-settings-general = Nastavení: Obecné
launcher-command-settings-general-description = Nastavit { -brand-short-name } jako výchozí prohlížeč a změnit domovskou stránku, jazyky a výkon
launcher-command-settings-appearance = Nastavení: Vzhled
launcher-command-settings-appearance-description = Změnit motiv, rozložení okna, adresní řádek, velikost stránky, písma a kontrast
launcher-command-settings-tabs = Nastavení: Panely
launcher-command-settings-tabs-description = Změnit, kdy se archivují neaktivní panely a jak mezi panely přepínáte
launcher-command-settings-links = Nastavení: Odkazy
launcher-command-settings-links-description = Zvolit, kde se otevírají odkazy z jiných aplikací a odkazy na stránkách
launcher-command-settings-search = Nastavení: Vyhledávání a Launcher
launcher-command-settings-search-description = Zvolit vyhledávač a to, co Launcher navrhuje
launcher-command-settings-downloads = Nastavení: Stahování
launcher-command-settings-downloads-description = Zvolit, kam se ukládají soubory a čím se otevírá každý druh souboru
launcher-command-settings-privacy = Nastavení: Soukromí a ochrana
launcher-command-settings-privacy-description = Změnit blokování reklam a sledovacích prvků, ochranu před vytvářením otisku prohlížeče a zabezpečená spojení
launcher-command-settings-history = Nastavení: Historie a data
launcher-command-settings-history-description = Zvolit, co si { -brand-short-name } pamatuje, a vymazat cookies a data stránek
launcher-command-settings-passwords = Nastavení: Hesla
launcher-command-settings-passwords-description = Zvolit správce hesel a spravovat bezpečnostní klíče
launcher-command-settings-sites = Nastavení: Weby
launcher-command-settings-sites-description = Zobrazit a změnit, co může každý web používat
launcher-command-settings-sync = Nastavení: Synchronizace a zařízení
launcher-command-settings-sync-description = Synchronizovat Workspacy a zobrazit vaše zařízení
launcher-command-settings-keyboard = Nastavení: Klávesové zkratky
launcher-command-settings-keyboard-description = Zobrazit a změnit klávesové zkratky aplikace { -brand-short-name }
launcher-command-settings-synonyms = předvolby, možnosti, nastavení, preferences, options, settings
launcher-command-downloads = Stahování
launcher-command-downloads-synonyms = soubory, stažené, stažené soubory, files, downloaded, downloads
launcher-command-downloads-description = Zobrazit soubory, které jste stáhli
launcher-command-extensions = Rozšíření
launcher-command-extensions-synonyms = doplňky, pluginy, add-ons, addons, plugins, extensions
launcher-command-extensions-description = Přidat, odebrat a nastavit rozšíření
launcher-command-new-peek = Nové okno Peek
launcher-command-new-peek-synonyms = Peek, jednorázové, dočasné, throwaway, temporary
launcher-command-new-peek-description = Otevřít prázdný Peek pro stránku, kterou si ve Workspacu nenecháte
launcher-command-private-window = Nové anonymní okno
launcher-command-private-window-synonyms = anonymní, anonymní prohlížení, soukromé, inkognito, incognito, private browsing
launcher-command-private-window-description = Prohlížet bez uchování historie a cookies po zavření okna
launcher-command-print = Vytisknout
launcher-command-print-synonyms = tisk, tiskárna, printer, print
launcher-command-print-description = Odeslat stránku na tiskárnu
launcher-command-save-pdf = Uložit jako PDF
launcher-command-save-pdf-synonyms = pdf, export, exportovat
launcher-command-save-pdf-description = Otevřít náhled tisku nastavený na uložení stránky jako PDF
launcher-command-screenshot = Pořídit snímek obrazovky
launcher-command-screenshot-synonyms = snímek, screenshot, zachytit, capture, screen shot
launcher-command-screenshot-description = Zachytit celou stránku nebo její část jako obrázek
launcher-command-translate = Přeložit text
launcher-command-translate-synonyms = jazyk, překlad, language, translation
launcher-command-translate-description = Otevřít panel, který překládá text, jenž napíšete nebo vložíte
launcher-command-clear-history = Vymazat historii
launcher-command-clear-history-synonyms = smazat historii, zapomenout, mezipaměť, cookies, delete history, forget, cache
launcher-command-clear-history-description = Zvolit, kterou historii, cookies a mezipaměť smazat
launcher-command-restart = Restartovat aplikaci { -brand-short-name }
launcher-command-restart-synonyms = restart, znovu spustit, reboot, relaunch
launcher-command-restart-description = Zavřít a znovu otevřít { -brand-short-name } i s vašimi panely
launcher-command-inspect = Prozkoumat stránku
launcher-command-inspect-synonyms = devtools, nástroje pro vývojáře, inspektor, developer tools, inspector
launcher-command-inspect-description = Otevřít na stránce nástroje pro vývojáře
launcher-command-view-source = Zobrazit zdrojový kód stránky
launcher-command-view-source-synonyms = zdroj, zdrojový kód, source, html
launcher-command-view-source-description = Zobrazit HTML stránky
launcher-command-color-picker = Výběr barvy
launcher-command-color-picker-synonyms = barva, kapátko, color, colour, eyedropper
launcher-command-color-picker-description = Vybrat barvu odkudkoli ze stránky
launcher-command-history = Historie
launcher-command-history-synonyms = navštívené, minulé stránky, archiv, visited, past pages, archive, history
launcher-command-history-description = Prohledat stránky, které jste navštívili

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Vyberte Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Vyberte panel
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspacy
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Panely
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Aktuální
launcher-choice-new-workspace = Nový Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Nový Workspace „{ $name }“…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Zpět
    .title = Zpět

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Otevřít
launcher-hint-search = Vyhledat
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Otevřít v novém panelu
launcher-hint-search-new-tab = Vyhledat v novém panelu
launcher-hint-switch-tab = Přepnout na panel
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Přepnout na { $workspace }
launcher-hint-pin = Přejít na pin
launcher-hint-favorite = Přejít na oblíbenou položku
launcher-hint-run = Spustit
launcher-hint-choose = Vybrat
launcher-hint-move-here = Přesunout sem
launcher-hint-split = Rozdělit
launcher-hint-create = Vytvořit
# On the answer card, which Enter copies.
launcher-hint-copy = Kopírovat
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Použít

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Vybrat
launcher-foot-open = Otevřít
launcher-foot-new-tab = Nový panel
launcher-foot-new-peek = Nový Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Otevřít Workspace v novém okně
launcher-foot-split = Rozdělit
launcher-foot-split-with-tab = Rozdělit s tímto panelem
launcher-foot-remove = Odebrat
launcher-foot-runs-anywhere = Spustí tento příkaz odkudkoli
launcher-foot-no-shortcut = Bez zkratky
launcher-foot-opens-list = Otevře seznam
launcher-foot-back = Zpět
launcher-foot-close = Zavřít
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Další tvary
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Nedávné výpočty

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Kopírovat
    .aria-label = Kopírovat výsledek
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Zkopírováno
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Dopište výpočet a výsledek se aktualizuje

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binárně
launcher-answer-form-fraction = Zlomek
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Zaokrouhleno
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Věd.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Týdny
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Pracovní dny

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Délka
launcher-answer-kind-mass = Hmotnost
launcher-answer-kind-speed = Rychlost
launcher-answer-kind-angle = Úhel
launcher-answer-kind-force = Síla
launcher-answer-kind-temperature = Teplota
launcher-answer-kind-timezone = Časové pásmo
launcher-answer-kind-data = Velikost dat

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] den
        [few] dny
        [many] dne
       *[other] dní
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } týden
        [few] { $weeks } týdny
        [many] { $weeks } týdne
       *[other] { $weeks } týdnů
    }, { $days ->
        [one] { $days } den
        [few] { $days } dny
        [many] { $days } dne
       *[other] { $days } dní
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, ve Workspacu agenta { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Hledejte, přejděte na panel nebo spusťte příkaz

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Otevřít Launcher
launcher-keys-new-tab = Otevřít v novém panelu
launcher-keys-new-peek = Otevřít v Peeku
launcher-keys-split = Otevřít vedle tohoto panelu ve Splitu

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tip: Stiskem <kbd>{ $key }</kbd> můžete hledat, přepínat panely nebo spustit příkaz.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Zvolte, co Launcher při psaní zobrazuje a kolik řádků od každé sekce. Pořadí změníte přetažením řádku.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Počet řádků sekce { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } odesílá to, co píšete, vašemu výchozímu vyhledávači.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Věci, které { -brand-short-name } umí, například Nový Workspace nebo Kopírovat čistou adresu.
# The switch under Search suggestions.
launcher-settings-private = Zobrazovat návrhy vyhledávání i v anonymních oknech
