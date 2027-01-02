# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Telepítés webhelyekről
extensions-install-warn = Figyelmeztetés, ha egy webhely kiegészítőt próbál telepíteni
extensions-updates-heading = Kiegészítők frissítései
extensions-updates-wait = Ennyi napot várjon a kiegészítők frissítéseinek telepítése előtt
extensions-updates-wait-description = A várakozás időt ad a Mozillának, hogy letiltson egy ártalmas frissítést, mielőtt az eljutna Önhöz.
extensions-empty-title = Még nincs kiegészítő
extensions-empty-body = Itt jelennek meg a telepített kiegészítői.
extensions-themes-empty-title = Még nincs téma
extensions-themes-empty-body = Itt jelennek meg a telepített témái.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Kiegészítő telepítése fájlból
# The kind of file that dialog lists.
extensions-file-picker-filter = Kiegészítők

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Eltávolítás
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = { $name } eltávolítása
extensions-other-add = Hozzáadás
# The button while the extension is being added.
extensions-other-adding = Hozzáadás…
# The accessible name of extensions-other-add.
extensions-other-add-label = { $name } hozzáadása
extensions-other-add-failed = A { -brand-short-name } nem tudta hozzáadni ezt: { $name }. Ellenőrizze az internetkapcsolatát, és próbálja újra.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Eltávolítja ezt: { $name }?
extensions-remove-body = A { -brand-short-name } törli a(z) { $name } elemet és annak adatait erről az eszközről.
extensions-remove-confirm = Eltávolítás
# The status line once the extension or theme is gone.
extensions-removed = { $name } eltávolítva.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Kiegészítők
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Beállítások
# The heading of the page's first card.
extensions-page-general-card = Kiegészítő
extensions-page-run = A kiegészítő futtatása
extensions-page-private = Futtatás privát ablakokban
extensions-page-private-description = A(z) { $name } láthatja, mit csinál a privát ablakokban
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Soha
extensions-page-private-never-description = Ez a kiegészítő nem futhat privát ablakokban
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Mindig
extensions-page-private-always-description = A(z) { $name } kiegészítőnek futnia kell a privát ablakokban
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Futtatás ezekben a Workspace-ekben
extensions-page-workspaces-description = A(z) { $name } csak azokban a Workspace-ekben olvashatja és módosíthatja a lapjain lévő oldalakat, amelyeket bekapcsol
extensions-page-workspaces-all-on = Összes bekapcsolása
extensions-page-workspaces-all-off = Összes kikapcsolása
# The row that opens the extension's own settings.
extensions-page-options = A kiegészítő beállításai
extensions-page-options-open = Megnyitás
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = A kiegészítő beállításai
extensions-page-options-show = Beállítások megjelenítése
extensions-page-options-private = A(z) { $name } nem futhat privát ablakokban, ezért a kiegészítő beállításai csak akkor jelennek meg, ha a Beállításokat nem privát ablakban nyitja meg.
extensions-page-remove = { $name } eltávolítása
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Eltávolítás
extensions-page-remove-note = A(z) { $name } eltávolítása törli a kiegészítőt és annak adatait erről az eszközről.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = A kiegészítő automatikus frissítése
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Frissítés várakozik
extensions-page-update-installs-on = A(z) { $version } verzió telepítésének napja: { $date }
extensions-page-update-failed = A { -brand-short-name } nem tudta telepíteni a frissítést. Próbálja újra később.
extensions-page-update-now = Frissítés most
extensions-page-check = Újabb verzió keresése ehhez a kiegészítőhöz
extensions-page-check-now = Keresés most
extensions-page-check-checking = Keresés…
extensions-page-check-installed = A { -brand-short-name } telepítette a(z) { $version } verziót
extensions-page-check-none = A(z) { $version } a legújabb verzió
extensions-page-check-failed = A { -brand-short-name } nem tudott frissítést keresni vagy telepíteni. Próbálja újra később.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Szerző
extensions-page-fact-version = Verzió
extensions-page-fact-updated = Utoljára frissítve
extensions-page-fact-homepage = Honlap

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Engedélyek
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Nem kötelező
extensions-page-permissions-empty-title = Nincsenek engedélyek
extensions-page-permissions-empty-body = A(z) { $name } nem kér engedélyt.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Webhelyek, amelyeken a(z) { $name } fut
extensions-page-sites-every = Minden webhely
extensions-page-sites-except = Minden webhely, kivéve ezeket
extensions-page-sites-only = Csak ezek a webhelyek
extensions-page-sites-private-note = Ezeket a webhelyeket privát ablakban nem módosíthatja.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = { $site } eltávolítása
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Webhely, amelyen a(z) { $name } fut
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Webhely, amelyen a(z) { $name } nem fut
extensions-page-sites-add = Hozzáadás
extensions-page-sites-invalid = Adjon meg egy webhelyet, például wikipedia.org, vagy illesszen be egy címet.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = A kiegészítő gyorsbillentyűi
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Módosítás
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Nincs
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Új gyorsbillentyű ehhez: { $command }
extensions-shortcut-placeholder = Nyomja meg az új gyorsbillentyűt
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = A(z) { $shortcut } gyorsbillentyűt a { -brand-short-name } használja
extensions-shortcut-used-by-extension = A(z) { $shortcut } gyorsbillentyűt a(z) { $name } használja
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] A billentyű lenyomása közben tartsa nyomva a ⌘, a ⌥ vagy a ⌃ billentyűt
       *[other] A billentyű lenyomása közben tartsa nyomva a Ctrl vagy az Alt billentyűt
    }
extensions-shortcut-invalid = A { -brand-short-name } ezt a billentyűt nem használhatja gyorsbillentyűben

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Navigációs útvonal
# The round back button's tooltip and accessible name.
extensions-addons-back = Vissza a Beállításokhoz
# The link to Settings, beside the back button.
extensions-addons-crumb = Beállítások
extensions-addons-source = A { -brand-short-name } a Mozilla kiegészítőkatalógusát használja, ezért a kiegészítők keresése és telepítése az addons.mozilla.org oldalt nyitja meg.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = A(z) { $name } nem érhető el ebben a Workspace-ben
extensions-off-on-site = A(z) { $name } ki van kapcsolva itt: { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = Előfordulhat, hogy a(z) { $name } nem a várt módon működik a { -brand-short-name }ban. A(z) { $name } csak az aktuális Workspace lapjait látja.
extensions-compat-remove = Eltávolítás
extensions-compat-keep = Megtartás

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = A többi eszközén vannak olyan kiegészítők, amelyek ezen az eszközön nincsenek meg.
extensions-sync-notice-themes = A többi eszközén vannak olyan témák, amelyek ezen az eszközön nincsenek meg.
extensions-sync-notice-both = A többi eszközén vannak olyan kiegészítők és témák, amelyek ezen az eszközön nincsenek meg.
extensions-sync-notice-show-extensions = Kiegészítők megjelenítése
extensions-sync-notice-show-themes = Témák megjelenítése
extensions-sync-notice-off = Ne jelenjen meg többé
extensions-sync-remove-title = Eltávolítja ezt: { $name }?
extensions-sync-remove-body-extension = A többi eszközén megmarad a kiegészítő, hacsak nem távolítja el minden eszközről.
extensions-sync-remove-warning-extension = Ha minden eszközről eltávolítja a kiegészítőt, a kiegészítő szinkronizált beállításai is törlődnek.
extensions-sync-remove-body-theme = A többi eszközén megmarad a téma, hacsak nem távolítja el minden eszközről.
extensions-sync-remove-here = Eltávolítás erről az eszközről
extensions-sync-remove-everywhere = Eltávolítás minden eszközről

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = A(z) { $name } telepítése nem sikerült: nincs internetkapcsolat.
extensions-password-manager-install-failed-download = A(z) { $name } telepítése nem sikerült: a letöltés sikertelen.
extensions-password-manager-try-again = Újrapróbálkozás

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = Az alkalmazásban: Fájl › Importálás (Windowson és Linuxon: ⋯ › Importálás), majd válassza ki a böngészőt, amelyből a fájl származik.
extensions-password-manager-import-bitwarden = A webes széfben: Eszközök › Importálás, majd formátumként válassza ki a böngészőt, amelyből a fájl származik.
extensions-password-manager-import-dashlane = A Dashlane webalkalmazásban: Adatok importálása.
extensions-password-manager-import-icloud = A Jelszavak alkalmazásban: Fájl › Jelszavak importálása fájlból…
extensions-password-manager-import-keepassxc = Adatbázis › Importálás… › CSV, majd ellenőrizze az oszlopokat.
extensions-password-manager-import-lastpass = A webes széfben: Speciális beállítások › Importálás, majd válassza ki a böngészőt, amelyből a fájl származik.
extensions-password-manager-import-nordpass = Beállítások › Elemek importálása, majd válassza ki a böngészőt, amelyből a fájl származik.
extensions-password-manager-import-protonpass = A kiegészítőben: Beállítások › Importálás, majd válassza ki a böngészőt, amelyből a fájl származik.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Telepített kiegészítők
extensions-install-file = Telepítés fájlból…
extensions-find-more = További kiegészítők keresése
extensions-other-heading = A többi eszközén
extensions-other-note = A { -brand-short-name } csak akkor telepít kiegészítőt vagy témát a többi eszközéről, ha Ön hozzáadja ezen az eszközön.
extensions-themes-heading = Témák
extensions-themes-find-more = További témák keresése
