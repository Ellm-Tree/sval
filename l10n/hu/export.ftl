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
export-target-other = Másik böngésző
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (teljes adatkészlet)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Névtelen Workspace
export-untitled-group = Névtelen csoport
# The title of the window that picks where to save the file.
export-pick-title = Exportálás
# The names of the file, before its extension.
export-file-name = { -brand-short-name } – { $browser } { $day }
export-file-name-complete = { -brand-short-name } adatok { $day }
export-failed = Nem sikerült menteni a fájlt. Próbálkozzon másik hellyel.
export-saved = Mentve.
export-done = Kész
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exportálás másik böngészőbe
export-lede = Minden Workspace-ből egy könyvjelzőmappa lesz, a Kedvencek pedig az új böngésző kedvencek sávjára kerülnek.
export-targets-label = A böngésző, amelyre áttér
export-choices-label = Mit exportáljon
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace-ek
export-favorites = Kedvencek
export-history = Előzmények
# Shown when export-target-complete is chosen.
export-complete-note = A fájl mindent tartalmaz, amit a { -brand-short-name } ezen az eszközön tárol, visszafejtve, egyszerű JSON-ként: a Workspace-eket, a Kedvenceket, az előzményeket és a beállításokat. A fájl egyetlen kulcsot sem tartalmaz.
export-cancel = Mégse
# The button that picks where to save the file.
export-confirm = Exportálás…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = A Chrome-ban válassza a „Könyvjelzők és listák” › „Könyvjelzők és beállítások importálása” lehetőséget, majd a „Könyvjelzőket tartalmazó HTML-fájl” elemet, és válassza ki ezt a fájlt.
export-notice-edge = Az Edge-ben nyissa meg a „Beállítások” › „Profilok” › „Böngészőadatok importálása” oldalt, válassza a „Kedvencek vagy könyvjelzők HTML-fájlja” lehetőséget, és válassza ki ezt a fájlt.
export-notice-edge-open = Ha egy Workspace-t lapcsoportként szeretne megnyitni, kattintson a jobb gombbal a mappájára, és válassza az „Összes megnyitása új lapcsoportban” parancsot. Ha a Workspace-ből Edge-munkaterületet szeretne, nyissa meg a mappát új ablakban, és válassza a „Munkaterület létrehozása” parancsot.
export-notice-brave = A Brave-ben válassza a „Könyvjelzők” › „Könyvjelzők és beállítások importálása” lehetőséget, majd a „Könyvjelzőket tartalmazó HTML-fájl” elemet, és válassza ki ezt a fájlt.
export-notice-vivaldi = A Vivaldiban válassza a „Fájl” › „Importálás alkalmazásokból vagy fájlokból” lehetőséget, majd a „Könyvjelzők HTML-fájlja” elemet, és válassza ki ezt a fájlt.
export-notice-opera = Az Operában nyissa meg a „Beállítások” › „Könyvjelzők és beállítások importálása” részt, válassza a „Könyvjelzőket tartalmazó HTML-fájl” elemet, és válassza ki ezt a fájlt.
export-notice-arc = Az Arc csak másik böngészőből importál, ezért ezt a fájlt először a Chrome-ba importálja: „Könyvjelzők és listák” › „Könyvjelzők és beállítások importálása” › „Könyvjelzőket tartalmazó HTML-fájl”. Utána az Arcban importáljon a Chrome-ból.
export-notice-dia = A Dia csak másik böngészőből importál, ezért ezt a fájlt először a Chrome-ba importálja: „Könyvjelzők és listák” › „Könyvjelzők és beállítások importálása” › „Könyvjelzőket tartalmazó HTML-fájl”. Utána a Diában importáljon a Chrome-ból.
export-notice-firefox = A Firefoxban nyissa meg a „Beállítások” › „Általános” › „Adatok importálása” részt, válassza a „Könyvjelzők HTML-fájlból” lehetőséget, és válassza ki ezt a fájlt.
export-notice-zen = A Zenben nyissa meg a „Beállítások” › „Általános” › „Adatok importálása” részt, válassza a „Könyvjelzők HTML-fájlból” lehetőséget, és válassza ki ezt a fájlt.
export-notice-safari = A Safariban válassza a „Fájl” › „Böngészési adatok importálása fájlból vagy mappából” parancsot, és válassza ki ezt a fájlt.
export-notice-safari-open = Ha egy Workspace-t lapcsoportként szeretne megnyitni, kattintson a mappájára a Control billentyűt lenyomva tartva, és válassza a „Megnyitás új lapcsoportban” parancsot.
export-notice-other = Importálja ezt a fájlt a böngészője könyvjelző-beállításaiban, ott, ahol az HTML-könyvjelzőfájlt kínál.
export-notice-other-open = Minden Workspace egy mappa, benne a csoportjai almappákként.
export-notice-complete = Ez a fájl mindent tartalmaz, amit a { -brand-short-name } tárol, egyszerű JSON-ként, egy README leírással együtt.
export-notice-complete-keep = Ez a fájl nincs titkosítva, ezért olyan helyen tartsa, amelyhez csak Ön fér hozzá.
# For Chrome and Brave.
export-notice-open-tab-group = Ha egy Workspace-t lapcsoportként szeretne megnyitni, kattintson a jobb gombbal a mappájára, és válassza az „Összes megnyitása új lapcsoportban” parancsot.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Minden Workspace egy mappa a lapjaival. A lapok visszahozásához nyissa meg a mappát.
# For Arc and Dia.
export-notice-arrives-as-folder = Minden Workspace a lapjait tartalmazó mappaként érkezik meg.
# For Firefox and Zen.
export-notice-firefox-places = A Kedvencek a Könyvjelző eszköztárra kerülnek, a Workspace-ek pedig egy-egy mappába a Más könyvjelzők alá.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Ma, { $time }
backup-when-yesterday = Tegnap, { $time }
backup-when-day = { $day }, { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, a { -brand-short-name } megnyitásakor
backup-label-before-delete = { $when }, egy csoport vagy Workspace törlése előtt
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $tabs ->
        [one] { $tabs } lap
       *[other] { $tabs } lap
    }
backup-none-title = A { -brand-short-name }nak nincs helyreállítható biztonsági mentése
backup-none-body = A { -brand-short-name } naponta egyszer készít biztonsági mentést a Workspace-eiről.
backup-ok = OK
backup-restore-title = Helyreállítja a Workspace-eit?
backup-restore-body = A Workspace-eit minden eszközön a kiválasztott biztonsági mentés váltja fel. A { -brand-short-name } előbb biztonsági mentést készít a jelenlegi Workspace-eiről, így ezt visszavonhatja.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = A { -brand-short-name } a kiválasztott biztonsági mentés Workspace-eivel indul újra.
# The label of the list of backups.
backup-choices-label = Biztonsági mentés időpontja
backup-restore = Helyreállítás
backup-failed-title = A { -brand-short-name } nem tudta helyreállítani a biztonsági mentést
backup-failed-body = A Workspace-ei nem változtak.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Ujjlenyomat: { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = A szinkronizálási kulcs mentése
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } szinkronizálási kulcs
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } szinkronizálási kulcs
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = A szinkronizálási kulcs nyitja a szinkronizált { -brand-short-name } Workspace-eit. A szinkronizálási kulcs csak az Ön eszközein van meg. Tartsa a szinkronizálási kulcsot egy jelszókezelő biztonságos jegyzetében. Soha ne tartsa a szinkronizálási kulcsot a szinkronizálási mappában. Ha minden eszközét elveszíti, állítsa be a { -brand-short-name }t egy új eszközön. Válassza a „Már használom a { -brand-short-name }t egy másik eszközön” lehetőséget, majd a szinkronizálási mappát, végül a „Helyreállítás biztonsági mentésből” lehetőséget. Illessze be a fenti kódot.
backup-key-save-failed = A { -brand-short-name } nem tudta menteni a szinkronizálási kulcsot a kiválasztott helyre. Válasszon másik helyet, vagy másolja ki a szinkronizálási kulcsot.
# Shown on the Copy button once the key is copied.
backup-key-copied = Másolva
backup-key-copied-status = A { -brand-short-name } kimásolta a szinkronizálási kulcsot. Illessze be a szinkronizálási kulcsot egy jelszókezelő biztonságos jegyzetébe.
backup-key-refused = A { -brand-short-name } nem mentheti a szinkronizálási kulcsot a szinkronizálási mappába. Aki meg tudja nyitni a szinkronizálási mappát, a kulccsal elolvashatná a Workspace-eit. Válasszon másik helyet.
backup-key-warned = A { -brand-short-name } mentette a szinkronizálási kulcsot. A fájl ugyanabban a felhőfiókban van, mint a szinkronizálási mappa. Aki bejut a felhőfiókba, elolvashatná a Workspace-eit. A szinkronizálási kulcsnak biztonságosabb hely egy jelszókezelő.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Készítsen másolatot a szinkronizálási kulcsáról
backup-key-body = A szinkronizálási kulcs nyitja a szinkronizált Workspace-eit. A szinkronizálási kulcs csak az Ön eszközein van meg. Tartson belőle egy másolatot biztonságos helyen.
# The button that copies the sync key.
backup-key-copy = Másolás
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Tartsa a szinkronizálási kulcsot egy jelszókezelőben
backup-key-step-copy = Nyomja meg a Másolás gombot.
backup-key-step-note = Az 1Password, a Bitwarden, az Apple Jelszavak vagy más jelszókezelő alkalmazásban hozzon létre egy biztonságos jegyzetet „{ -brand-short-name } szinkronizálási kulcs” néven. Illessze be a kódot a jegyzetbe.
backup-key-step-restore = Ha minden eszközét elveszíti, állítsa be a { -brand-short-name }t egy új eszközön. Válassza ki a szinkronizálási mappát, majd a „Helyreállítás biztonsági mentésből” lehetőséget.
backup-key-other-ways = A szinkronizálási kulcsot fájlba is mentheti, vagy ki is nyomtathatja. Soha ne tartsa a szinkronizálási kulcsot a szinkronizálási mappában.
backup-key-print = Nyomtatás…
backup-key-save = Mentés fájlba…
backup-key-done = Kész
