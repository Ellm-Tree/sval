# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Nyitott lapok
launcher-section-favorites =
    .label = Rögzített lapok és Kedvencek
launcher-section-history =
    .label = Előzmények
launcher-section-suggestions =
    .label = Keresési javaslatok

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Legutóbbi lapok

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Gyakori webhelyek

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Legutóbbi keresések

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Számológép
launcher-section-convert =
    .label = Átváltás
launcher-section-date =
    .label = Dátum
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Keresés
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Legutóbbi számítások

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, itt: { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name }-parancsok

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Ugrás ide: { $name }
launcher-command-go-to-workspace-synonyms = workspace, munkaterület, váltás, ugrás
launcher-command-go-to-workspace-description = A Workspace lapjainak megjelenítése ebben az ablakban
launcher-command-next-workspace = Következő Workspace
launcher-command-next-workspace-synonyms = workspace váltás, munkaterület, előre, következő, space
launcher-command-next-workspace-description = A lista következő Workspace-ének megjelenítése ebben az ablakban
launcher-command-previous-workspace = Előző Workspace
launcher-command-previous-workspace-synonyms = workspace váltás, munkaterület, vissza, előző, space
launcher-command-previous-workspace-description = A lista előző Workspace-ének megjelenítése ebben az ablakban
launcher-command-new-workspace = Új Workspace
launcher-command-new-workspace-synonyms = workspace hozzáadása, workspace létrehozása, munkaterület, space
launcher-command-new-workspace-description = Üres Workspace indítása új lapoknak
launcher-command-rename-workspace = Workspace átnevezése
launcher-command-rename-workspace-synonyms = workspace szerkesztése, munkaterület, név, szín, emodzsi, emoji
launcher-command-rename-workspace-description = A Workspace nevének, színének és emodzsijának módosítása
launcher-command-move-tab = Lap áthelyezése ide…
launcher-command-move-tab-synonyms = lap küldése, áthelyezés, workspace, munkaterület
launcher-command-move-tab-description = Az aktuális lap átküldése egy másik Workspace-be
launcher-command-rename-tab = Lap átnevezése
launcher-command-rename-tab-synonyms = név, cím, címke
launcher-command-rename-tab-description = Saját név adása a lapnak
launcher-command-remove-tab-name = Lap nevének eltávolítása
launcher-command-remove-tab-name-synonyms = név törlése, név visszaállítása, átnevezés visszavonása, oldal címe
launcher-command-remove-tab-name-description = A lapon újra az oldal címe jelenik meg
launcher-command-pin = Lap rögzítése
launcher-command-pin-synonyms = rögzítés, megtartás, kitűzés, pin
launcher-command-pin-description = A lap rögzítése a lapok fölé, minden Workspace-ben
launcher-command-pin-here = Lap rögzítése ebbe a Workspace-be
launcher-command-pin-here-synonyms = rögzítés, megtartás, kitűzés, csak itt, ez a workspace, pin
launcher-command-pin-here-description = A lap rögzítése a lapok fölé, csak ebben a Workspace-ben
launcher-command-unpin = Rögzített lap áthelyezése a Kedvencekbe
launcher-command-unpin-synonyms = feloldás, rögzítés megszüntetése, kedvenc, unpin
launcher-command-unpin-description = A rögzítés megszüntetése, az oldal megtartása a Kedvencekben
launcher-command-add-favorite = Hozzáadás a Kedvencekhez
launcher-command-add-favorite-synonyms = könyvjelző, csillag, kedvenc, oldal mentése, bookmark
launcher-command-add-favorite-description = Az oldal mentése a Kedvencek közé
launcher-command-manage-favorites = Kedvencek kezelése
launcher-command-manage-favorites-synonyms = könyvjelzők, rendezés, kedvencek szerkesztése, könyvtár
launcher-command-manage-favorites-description = Több kedvenc áthelyezése, átnevezése és törlése egyszerre
launcher-command-copy-address = Cím másolása
launcher-command-copy-address-synonyms = url, link, hivatkozás, hivatkozás másolása
launcher-command-copy-address-description = Az oldal címének vágólapra másolása
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Cím másolva
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Címek másolva
launcher-command-copy-clean-address = Tiszta cím másolása
launcher-command-copy-clean-address-synonyms = url, link, hivatkozás, hivatkozás másolása, tiszta link, követés, utm
launcher-command-copy-clean-address-description = Az oldal címének másolása követési paraméterek nélkül
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Tiszta cím másolva
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Tiszta címek másolva
launcher-command-copy-markdown-link = Markdown-hivatkozás másolása
launcher-command-copy-markdown-link-synonyms = md, link, hivatkozás, hivatkozás másolása, cím
launcher-command-copy-markdown-link-description = Az oldal címének és webcímének másolása Markdown-hivatkozásként
launcher-command-unload-tab = Lap elaltatása
launcher-command-unload-tab-synonyms = alvás, altatás, memória, felszabadítás, felfüggesztés, unload
launcher-command-unload-tab-description = A lap memóriájának felszabadítása, amíg vissza nem tér a lapra
launcher-command-keep-tab-loaded = Lap ébren tartása
launcher-command-keep-tab-loaded-synonyms = ébren, betöltve tartás, ne aludjon, memória, háttér
launcher-command-keep-tab-loaded-description = A { -brand-short-name } nem altatja el a lapot
launcher-command-let-tab-unload = A lap elaludhat
launcher-command-let-tab-unload-synonyms = ébren tartás, alvás, altatás, memória, unload
launcher-command-let-tab-unload-description = A { -brand-short-name } elaltathatja a lapot, hogy memóriát takarítson meg
launcher-command-duplicate = Lap megkettőzése
launcher-command-duplicate-synonyms = lap másolása, klónozás, duplikálás, lap
launcher-command-duplicate-description = Az oldal második példányának megnyitása új lapon
launcher-command-archive = Lap archiválása
launcher-command-archive-synonyms = elrakás, inaktív, később, archívum
launcher-command-archive-description = A lap áthelyezése ide: Előzmények › Archivált lapok
launcher-command-reopen-tab = Bezárt lap újranyitása
launcher-command-reopen-tab-synonyms = bezárás visszavonása, lap visszaállítása, bezárt lap
launcher-command-reopen-tab-description = A legutóbb bezárt lap visszahozása
launcher-command-mute = Lap némítása
launcher-command-mute-synonyms = hang, audió, csend, halk
launcher-command-mute-description = A lap hangjának kikapcsolása
launcher-command-unmute = Lap visszahangosítása
launcher-command-unmute-synonyms = hang, audió
launcher-command-unmute-description = A lap hangjának visszakapcsolása
launcher-command-reader-view = Olvasó nézet
launcher-command-reader-view-synonyms = olvasás, cikk, olvasó
launcher-command-reader-view-description = A cikk megjelenítése a webhely többi része nélkül
launcher-command-split-with = Split ezzel…
launcher-command-split-with-synonyms = csempe, egymás mellett, panel, osztott nézet, felosztás, split view
launcher-command-split-with-description = A lap megjelenítése egy másik lap mellett, Splitben
launcher-command-close-split = Split bezárása
launcher-command-close-split-synonyms = szétválasztás, felosztás megszüntetése, split vége
launcher-command-close-split-description = A Split szétválasztása önálló lapokra
launcher-command-swap-panes = Panelek felcserélése
launcher-command-swap-panes-synonyms = megfordítás, csere, split
launcher-command-swap-panes-description = A Split két lapjának oldalcseréje
launcher-command-toggle-panel = Workspace-sáv megjelenítése vagy elrejtése
launcher-command-toggle-panel-synonyms = oldalsáv, sáv, panel, workspace-sáv, lapok
launcher-command-toggle-panel-description = Az ablak szélén lévő laplista megjelenítése vagy elrejtése
launcher-command-enter-full-screen = Teljes képernyő
launcher-command-enter-full-screen-synonyms = fullscreen, teljes képernyős, bemutató
launcher-command-enter-full-screen-description = Az ablak kitölti a teljes képernyőt
launcher-command-exit-full-screen = Kilépés a teljes képernyős módból
launcher-command-exit-full-screen-synonyms = fullscreen, teljes képernyő, kilépés, visszaállítás
launcher-command-exit-full-screen-description = Az ablak visszaáll a teljes képernyős méretről
launcher-command-create-markup = Markup létrehozása
launcher-command-create-markup-synonyms = markup, jegyzetelés, megjelölés, kiemelés, jegyzet, jegyzetek, megjegyzés, teendő, todo, visszajelzés
launcher-command-create-markup-description = Szöveg kiemelése, teendők és megjegyzések rögzítése az oldalhoz
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Hivatkozás másolva a Markup-jegyzetekkel
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Ezen az oldalon túl sok a jegyzet vagy a válasz a megosztáshoz
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = A { -brand-short-name } egy oldalról legfeljebb { $notes } jegyzetet és { $replies } választ tud megosztani.
launcher-command-exit-markup = Kilépés a Markupból
launcher-command-exit-markup-synonyms = markup, jegyzetelés, megjelölés, kész, kilépés
launcher-command-exit-markup-description = Az oldal jegyzetelésének befejezése
launcher-command-enter-zero-g = Belépés a Zero-G-be
launcher-command-enter-zero-g-synonyms = zero g, zerog, lebegő címsáv, zavartalan, fókusz, üveg
launcher-command-enter-zero-g-description = A Workspace-sáv elrejtése és a címsáv lebegtetése az oldal fölött
launcher-command-exit-zero-g = Kilépés a Zero-G-ből
launcher-command-exit-zero-g-synonyms = zero g, zerog, lebegő címsáv, kilépés, visszaállítás, eszköztár
launcher-command-exit-zero-g-description = Az eszköztár és a Workspace-sáv visszaállítása a Zero-G előtti állapotba
launcher-command-site-privacy = Adatvédelem és biztonság
launcher-command-site-privacy-synonyms = webhely, követők, engedélyek, pajzs, védelmek, védelem
launcher-command-site-privacy-description = Megnézheti, mit blokkol a { -brand-short-name } a webhelyen, és módosíthatja a webhely védelmeit
launcher-command-site-settings = Webhelybeállítások
launcher-command-site-settings-synonyms = engedélyek, kamera, mikrofon, hely, értesítések, média, automatikus lejátszás, javascript
launcher-command-site-settings-description = Kiválaszthatja, mit használhat a webhely, például a kamerát és az Ön helyét
launcher-command-style-site = Colorshift ehhez a webhelyhez
launcher-command-style-site-synonyms = colorshift, stílus, színek, sötét mód, dark mode, betűkészlet, téma, megjelenés
launcher-command-style-site-description = A webhely színeinek és betűkészleteinek módosítása
launcher-command-clear-site-data = Oldaladatok törlése
launcher-command-clear-site-data-synonyms = sütik, cookie, kijelentkezés, webhely elfelejtése
launcher-command-clear-site-data-description = A webhely sütijeinek és tárolt adatainak törlése
launcher-command-block-javascript = JavaScript tiltása
launcher-command-block-javascript-description = A parancsfájlok futásának leállítása a webhelyen
launcher-command-allow-javascript = JavaScript engedélyezése
launcher-command-allow-javascript-description = A parancsfájlok újra futhatnak a webhelyen
launcher-command-javascript-synonyms = js, parancsfájlok, szkriptek, javascript
launcher-command-give-back = Workspace visszaadása
launcher-command-give-back-synonyms = ügynök, irányítás visszaadása, agent
launcher-command-give-back-description = A Workspace visszaadása annak az ügynöknek, amelytől átvette az irányítást
launcher-command-agent-settings = Ügynökhozzáférés beállításai
launcher-command-agent-settings-synonyms = ügynökök, agent, mcp, párosítás
launcher-command-agent-settings-description = Az ügynökhozzáférés bekapcsolása, MI-alkalmazások csatlakoztatása, és annak megadása, hogy az egyes párosított ügynökök mit tehetnek
launcher-command-settings-general = Általános beállítások
launcher-command-settings-general-description = A { -brand-short-name } beállítása alapértelmezett böngészőként, valamint a kezdőlap, a nyelvek és a teljesítmény módosítása
launcher-command-settings-appearance = Megjelenés beállításai
launcher-command-settings-appearance-description = A téma, az ablakelrendezés, a címsáv, a nagyítás, a betűkészletek és a kontraszt módosítása
launcher-command-settings-tabs = Lapok beállításai
launcher-command-settings-tabs-description = Annak módosítása, hogy mikor archiválódnak az inaktív lapok, és hogyan vált a lapok között
launcher-command-settings-links = Hivatkozások beállításai
launcher-command-settings-links-description = Annak megadása, hogy hol nyíljanak meg a más alkalmazásokból és az oldalakról érkező hivatkozások
launcher-command-settings-search = Keresés és Launcher beállításai
launcher-command-settings-search-description = A keresőszolgáltatás és a Launcher javaslatainak megadása
launcher-command-settings-downloads = Letöltések beállításai
launcher-command-settings-downloads-description = Annak megadása, hogy hová kerüljenek a fájlok, és mi nyissa meg az egyes fájltípusokat
launcher-command-settings-privacy = Magánszféra és védelem beállításai
launcher-command-settings-privacy-description = A hirdetés- és követőblokkolás, az ujjlenyomat-készítés elleni védelem és a biztonságos kapcsolatok módosítása
launcher-command-settings-history = Előzmények és adatok beállításai
launcher-command-settings-history-description = Annak megadása, hogy mit jegyezzen meg a { -brand-short-name }, valamint a sütik és az oldaladatok törlése
launcher-command-settings-passwords = Jelszavak beállításai
launcher-command-settings-passwords-description = A jelszókezelő kiválasztása és a biztonsági kulcsok kezelése
launcher-command-settings-sites = Webhelyek beállításai
launcher-command-settings-sites-description = Megnézheti és módosíthatja, hogy az egyes webhelyek mit használhatnak
launcher-command-settings-sync = Szinkronizálás és eszközök beállításai
launcher-command-settings-sync-description = A Workspace-ek szinkronizálása és az eszközei megtekintése
launcher-command-settings-keyboard = Gyorsbillentyűk beállításai
launcher-command-settings-keyboard-description = A { -brand-short-name } gyorsbillentyűinek megtekintése és módosítása
launcher-command-settings-synonyms = beállítások, preferenciák, opciók, settings
launcher-command-downloads = Letöltések
launcher-command-downloads-synonyms = fájlok, letöltött
launcher-command-downloads-description = A letöltött fájlok megtekintése
launcher-command-extensions = Kiegészítők
launcher-command-extensions-synonyms = bővítmények, add-on, addon, pluginek, extension
launcher-command-extensions-description = Kiegészítők hozzáadása, eltávolítása és beállítása
launcher-command-new-peek = Új Peek ablak
launcher-command-new-peek-synonyms = Peek, eldobható, ideiglenes
launcher-command-new-peek-description = Üres Peek megnyitása olyan oldalnak, amelyet nem tart meg egy Workspace-ben
launcher-command-private-window = Új privát ablak
launcher-command-private-window-synonyms = inkognitó, incognito, privát böngészés
launcher-command-private-window-description = Böngészés úgy, hogy az ablak bezárása után nem maradnak előzmények és sütik
launcher-command-print = Nyomtatás
launcher-command-print-synonyms = nyomtató
launcher-command-print-description = Az oldal elküldése egy nyomtatóra
launcher-command-save-pdf = Mentés PDF-ként
launcher-command-save-pdf-synonyms = pdf, exportálás
launcher-command-save-pdf-description = A nyomtatási kép megnyitása, az oldal PDF-ként való mentésére beállítva
launcher-command-screenshot = Képernyőkép készítése
launcher-command-screenshot-synonyms = képernyőfotó, rögzítés, screenshot
launcher-command-screenshot-description = Az oldal egészének vagy egy részének rögzítése képként
launcher-command-translate = Szöveg fordítása
launcher-command-translate-synonyms = nyelv, fordítás
launcher-command-translate-description = Megnyit egy lapot, amely lefordítja a beírt vagy beillesztett szöveget
launcher-command-clear-history = Előzmények törlése
launcher-command-clear-history-synonyms = előzmények törlése, elfelejtés, gyorsítótár, cache, sütik
launcher-command-clear-history-description = Kiválaszthatja, mely előzményeket, sütiket és gyorsítótárat törli
launcher-command-restart = A { -brand-short-name } újraindítása
launcher-command-restart-synonyms = újraindítás, restart
launcher-command-restart-description = A { -brand-short-name } bezárása és újranyitása a lapjaival együtt
launcher-command-inspect = Oldal vizsgálata
launcher-command-inspect-synonyms = devtools, fejlesztői eszközök, vizsgáló, inspector
launcher-command-inspect-description = A fejlesztői eszközök megnyitása az oldalon
launcher-command-view-source = Oldal forrása
launcher-command-view-source-synonyms = forrás, html
launcher-command-view-source-description = Az oldal HTML-kódjának megjelenítése
launcher-command-color-picker = Színválasztó
launcher-command-color-picker-synonyms = szín, pipetta
launcher-command-color-picker-description = Szín kiválasztása az oldal bármely pontjáról
launcher-command-history = Előzmények
launcher-command-history-synonyms = látogatott, korábbi oldalak, archívum
launcher-command-history-description = Keresés a felkeresett oldalak között

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Válasszon Workspace-t
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Válasszon lapot
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace-ek
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Lapok
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Jelenlegi
launcher-choice-new-workspace = Új Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Új Workspace: „{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Vissza
    .title = Vissza

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Megnyitás
launcher-hint-search = Keresés
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Megnyitás új lapon
launcher-hint-search-new-tab = Keresés új lapon
launcher-hint-switch-tab = Váltás a lapra
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Váltás ide: { $workspace }
launcher-hint-pin = Ugrás a rögzített lapra
launcher-hint-favorite = Ugrás a kedvencre
launcher-hint-run = Futtatás
launcher-hint-choose = Kiválasztás
launcher-hint-move-here = Áthelyezés ide
launcher-hint-split = Split
launcher-hint-create = Létrehozás
# On the answer card, which Enter copies.
launcher-hint-copy = Másolás
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Használat

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Kiválasztás
launcher-foot-open = Megnyitás
launcher-foot-new-tab = Új lap
launcher-foot-new-peek = Új Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Workspace megnyitása új ablakban
launcher-foot-split = Split
launcher-foot-split-with-tab = Split ezzel a lappal
launcher-foot-remove = Eltávolítás
launcher-foot-runs-anywhere = Bárhonnan futtatja ezt a parancsot
launcher-foot-no-shortcut = Nincs gyorsbillentyű
launcher-foot-opens-list = Listát nyit meg
launcher-foot-back = Vissza
launcher-foot-close = Bezárás
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = További alakok
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Legutóbbi számítások

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Másolás
    .aria-label = Eredmény másolása
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Másolva
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Fejezze be a műveletet az eredmény frissítéséhez

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hexa
launcher-answer-form-binary = Bináris
launcher-answer-form-fraction = Tört
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Kerekítve
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Tud.
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Hetek
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Munkanapok

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Hosszúság
launcher-answer-kind-mass = Tömeg
launcher-answer-kind-speed = Sebesség
launcher-answer-kind-angle = Szög
launcher-answer-kind-force = Erő
launcher-answer-kind-temperature = Hőmérséklet
launcher-answer-kind-timezone = Időzóna
launcher-answer-kind-data = Adatméret

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] nap
       *[other] nap
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } hét
       *[other] { $weeks } hét
    }, { $days ->
        [one] { $days } nap
       *[other] { $days } nap
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, a(z) { $agent } ügynök Workspace-ében
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Keressen, ugorjon egy lapra, vagy futtasson parancsot

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = A Launcher megnyitása
launcher-keys-new-tab = Megnyitás új lapon
launcher-keys-new-peek = Megnyitás Peekben
launcher-keys-split = Megnyitás a lap mellett, Splitben

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tipp: A <kbd>{ $key }</kbd> megnyomásával kereshet, lapot válthat vagy parancsot futtathat.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Válassza ki, mit listázzon a Launcher gépelés közben, és mindegyikből hány sort. A sorrend módosításához húzzon át egy sort.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Sorok száma: { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = A { -brand-short-name } elküldi az alapértelmezett keresőszolgáltatásának, amit beír.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Amit a { -brand-short-name } meg tud tenni, például Új Workspace vagy Tiszta cím másolása.
# The switch under Search suggestions.
launcher-settings-private = Keresési javaslatok megjelenítése privát ablakokban is
