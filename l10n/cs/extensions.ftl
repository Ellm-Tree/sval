# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Instalace z webových stránek
extensions-install-warn = Varovat, když se web pokusí nainstalovat rozšíření
extensions-updates-heading = Aktualizace rozšíření
extensions-updates-wait = Počet dní čekání před instalací aktualizací rozšíření
extensions-updates-wait-description = Čekání dává Mozille čas vypnout škodlivou aktualizaci dřív, než se dostane k vám.
extensions-empty-title = Zatím žádná rozšíření
extensions-empty-body = V tomto seznamu se zobrazí rozšíření, která nainstalujete.
extensions-themes-empty-title = Zatím žádné motivy vzhledu
extensions-themes-empty-body = V tomto seznamu se zobrazí motivy vzhledu, které nainstalujete.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Nainstalovat rozšíření ze souboru
# The kind of file that dialog lists.
extensions-file-picker-filter = Rozšíření

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Odebrat
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Odebrat { $name }
extensions-other-add = Přidat
# The button while the extension is being added.
extensions-other-adding = Přidávání…
# The accessible name of extensions-other-add.
extensions-other-add-label = Přidat { $name }
extensions-other-add-failed = Nepodařilo se přidat { $name }. Zkontrolujte připojení k internetu a zkuste to znovu.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Odebrat { $name }?
extensions-remove-body = { -brand-short-name } smaže { $name } i s daty z tohoto zařízení.
extensions-remove-confirm = Odebrat
# The status line once the extension or theme is gone.
extensions-removed = Odebráno: { $name }.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Rozšíření
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Nastavení
# The heading of the page's first card.
extensions-page-general-card = Rozšíření
extensions-page-run = Spouštět toto rozšíření
extensions-page-private = Spouštět v anonymních oknech
extensions-page-private-description = Rozšíření { $name } vidí, co děláte v anonymních oknech
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Nikdy
extensions-page-private-never-description = Toto rozšíření nemůže běžet v anonymních oknech
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Vždy
extensions-page-private-always-description = Rozšíření { $name } musí běžet v anonymních oknech
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Spouštět v těchto Workspacech
extensions-page-workspaces-description = Rozšíření { $name } může číst a měnit stránky ve vašich panelech jen ve Workspacech, které zapnete
extensions-page-workspaces-all-on = Zapnout všechny
extensions-page-workspaces-all-off = Vypnout všechny
# The row that opens the extension's own settings.
extensions-page-options = Nastavení rozšíření
extensions-page-options-open = Otevřít
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Nastavení rozšíření
extensions-page-options-show = Zobrazit nastavení
extensions-page-options-private = Rozšíření { $name } nemůže běžet v anonymních oknech, takže se jeho nastavení zobrazí, jen když Nastavení otevřete v okně, které není anonymní.
extensions-page-remove = Odebrat { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Odebrat
extensions-page-remove-note = Odebráním se rozšíření { $name } i s daty smaže z tohoto zařízení.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Aktualizovat toto rozšíření automaticky
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Aktualizace čeká
extensions-page-update-installs-on = Verze { $version } se nainstaluje { $date }
extensions-page-update-failed = Aktualizaci se nepodařilo nainstalovat. Zkuste to později.
extensions-page-update-now = Aktualizovat hned
extensions-page-check = Vyhledat novější verzi tohoto rozšíření
extensions-page-check-now = Zkontrolovat
extensions-page-check-checking = Kontrola…
extensions-page-check-installed = Nainstalována verze { $version }
extensions-page-check-none = Verze { $version } je nejnovější
extensions-page-check-failed = Aktualizaci se nepodařilo vyhledat nebo nainstalovat. Zkuste to později.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Autor
extensions-page-fact-version = Verze
extensions-page-fact-updated = Poslední aktualizace
extensions-page-fact-homepage = Domovská stránka

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Oprávnění
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Volitelné
extensions-page-permissions-empty-title = Žádná oprávnění
extensions-page-permissions-empty-body = Rozšíření { $name } nežádá o žádná oprávnění.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Weby, na kterých běží { $name }
extensions-page-sites-every = Každý web
extensions-page-sites-except = Každý web kromě těchto
extensions-page-sites-only = Jen tyto weby
extensions-page-sites-private-note = V anonymním okně tyto weby nemůžete měnit.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Odebrat { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Web, na kterém { $name } běží
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Web, na kterém { $name } neběží
extensions-page-sites-add = Přidat
extensions-page-sites-invalid = Zadejte web, například wikipedia.org, nebo vložte adresu.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Klávesové zkratky tohoto rozšíření
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Změnit
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Žádná
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Nová zkratka pro { $command }
extensions-shortcut-placeholder = Stiskněte novou zkratku
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = Zkratku { $shortcut } používá { -brand-short-name }
extensions-shortcut-used-by-extension = Zkratku { $shortcut } používá { $name }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Při stisku klávesy držte ⌘, ⌥ nebo ⌃
       *[other] Při stisku klávesy držte Ctrl nebo Alt
    }
extensions-shortcut-invalid = Tuto klávesu { -brand-short-name } ve zkratce použít nemůže

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Drobečková navigace
# The round back button's tooltip and accessible name.
extensions-addons-back = Zpět do Nastavení
# The link to Settings, beside the back button.
extensions-addons-crumb = Nastavení
extensions-addons-source = { -brand-short-name } používá katalog doplňků Mozilly, takže hledání nebo instalace doplňku otevře addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = Rozšíření { $name } není v tomto Workspacu dostupné
extensions-off-on-site = Rozšíření { $name } je na webu { $site } vypnuté

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = Rozšíření { $name } nemusí v aplikaci { -brand-short-name } fungovat podle očekávání. { $name } vidí jen panely v aktuálním Workspacu.
extensions-compat-remove = Odebrat
extensions-compat-keep = Ponechat

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Na ostatních zařízeních máte rozšíření, která na tomto zařízení nejsou.
extensions-sync-notice-themes = Na ostatních zařízeních máte motivy vzhledu, které na tomto zařízení nejsou.
extensions-sync-notice-both = Na ostatních zařízeních máte rozšíření a motivy vzhledu, které na tomto zařízení nejsou.
extensions-sync-notice-show-extensions = Zobrazit rozšíření
extensions-sync-notice-show-themes = Zobrazit motivy vzhledu
extensions-sync-notice-off = Příště nezobrazovat
extensions-sync-remove-title = Odebrat { $name }?
extensions-sync-remove-body-extension = Na ostatních zařízeních rozšíření zůstane, pokud ho neodeberete ze všech zařízení.
extensions-sync-remove-warning-extension = Odebráním rozšíření ze všech zařízení se smaže i jeho synchronizované nastavení.
extensions-sync-remove-body-theme = Na ostatních zařízeních motiv vzhledu zůstane, pokud ho neodeberete ze všech zařízení.
extensions-sync-remove-here = Odebrat z tohoto zařízení
extensions-sync-remove-everywhere = Odebrat ze všech zařízení

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } se nepodařilo nainstalovat: jste offline.
extensions-password-manager-install-failed-download = { $name } se nepodařilo nainstalovat: stahování se nezdařilo.
extensions-password-manager-try-again = Zkusit znovu

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = V aplikaci zvolte Soubor › Importovat (ve Windows a Linuxu ⋯ › Importovat) a potom vyberte prohlížeč, ze kterého soubor pochází.
extensions-password-manager-import-bitwarden = Ve webovém trezoru zvolte Nástroje › Importovat data a potom jako formát vyberte prohlížeč, ze kterého soubor pochází.
extensions-password-manager-import-dashlane = Ve webové aplikaci Dashlane zvolte Import data.
extensions-password-manager-import-icloud = V aplikaci Hesla zvolte Soubor › Importovat hesla ze souboru…
extensions-password-manager-import-keepassxc = Databáze › Importovat… › CSV a potom zkontrolujte sloupce.
extensions-password-manager-import-lastpass = Ve webovém trezoru zvolte Advanced options › Import a potom vyberte prohlížeč, ze kterého soubor pochází.
extensions-password-manager-import-nordpass = Nastavení › Importovat položky a potom vyberte prohlížeč, ze kterého soubor pochází.
extensions-password-manager-import-protonpass = V rozšíření zvolte Nastavení › Import a potom vyberte prohlížeč, ze kterého soubor pochází.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Nainstalovaná rozšíření
extensions-install-file = Nainstalovat ze souboru…
extensions-find-more = Najít další rozšíření
extensions-other-heading = Na vašich ostatních zařízeních
extensions-other-note = { -brand-short-name } nainstaluje rozšíření nebo motiv vzhledu z vašich ostatních zařízení, jen když ho na tomto zařízení přidáte.
extensions-themes-heading = Motivy vzhledu
extensions-themes-find-more = Najít další motivy vzhledu
