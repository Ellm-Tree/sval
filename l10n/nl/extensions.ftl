# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Installeren vanaf websites
extensions-install-warn = Waarschuwen wanneer een website een extensie probeert te installeren
extensions-updates-heading = Extensie-updates
extensions-updates-wait = Aantal dagen wachten voordat extensie-updates worden geïnstalleerd
extensions-updates-wait-description = Door te wachten krijgt Mozilla de tijd om een schadelijke update uit te schakelen voordat de update u bereikt.
extensions-empty-title = Nog geen extensies
extensions-empty-body = Extensies die u installeert, verschijnen in deze lijst.
extensions-themes-empty-title = Nog geen thema’s
extensions-themes-empty-body = Thema’s die u installeert, verschijnen in deze lijst.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Een extensie installeren vanuit een bestand
# The kind of file that dialog lists.
extensions-file-picker-filter = Extensies

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Verwijderen
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = { $name } verwijderen
extensions-other-add = Toevoegen
# The button while the extension is being added.
extensions-other-adding = Toevoegen…
# The accessible name of extensions-other-add.
extensions-other-add-label = { $name } toevoegen
extensions-other-add-failed = { -brand-short-name } kon { $name } niet toevoegen. Controleer uw internetverbinding en probeer het opnieuw.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = { $name } verwijderen?
extensions-remove-body = { -brand-short-name } verwijdert { $name } en de bijbehorende gegevens van dit apparaat.
extensions-remove-confirm = Verwijderen
# The status line once the extension or theme is gone.
extensions-removed = { $name } is verwijderd.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Extensies
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Instellingen
# The heading of the page's first card.
extensions-page-general-card = Extensie
extensions-page-run = Deze extensie uitvoeren
extensions-page-private = Uitvoeren in privévensters
extensions-page-private-description = { $name } kan zien wat u in privévensters doet
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Nooit
extensions-page-private-never-description = Deze extensie kan niet in privévensters worden uitgevoerd
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Altijd
extensions-page-private-always-description = { $name } moet in privévensters worden uitgevoerd
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Uitvoeren in deze Workspaces
extensions-page-workspaces-description = { $name } kan de pagina’s in uw tabbladen alleen lezen en wijzigen in de Workspaces die u inschakelt
extensions-page-workspaces-all-on = Alle inschakelen
extensions-page-workspaces-all-off = Alle uitschakelen
# The row that opens the extension's own settings.
extensions-page-options = Extensie-instellingen
extensions-page-options-open = Openen
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Extensie-instellingen
extensions-page-options-show = Instellingen tonen
extensions-page-options-private = { $name } kan niet in privévensters worden uitgevoerd, dus de instellingen van de extensie verschijnen alleen wanneer u Instellingen opent in een venster dat geen privévenster is.
extensions-page-remove = { $name } verwijderen
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Verwijderen
extensions-page-remove-note = Als u { $name } verwijdert, worden de extensie en de bijbehorende gegevens van dit apparaat verwijderd.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Deze extensie automatisch bijwerken
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Update wacht
extensions-page-update-installs-on = Versie { $version } wordt op { $date } geïnstalleerd
extensions-page-update-failed = { -brand-short-name } kon de update niet installeren. Probeer het later opnieuw.
extensions-page-update-now = Nu bijwerken
extensions-page-check = Zoeken naar een nieuwere versie van deze extensie
extensions-page-check-now = Nu controleren
extensions-page-check-checking = Controleren…
extensions-page-check-installed = { -brand-short-name } heeft versie { $version } geïnstalleerd
extensions-page-check-none = Versie { $version } is de nieuwste
extensions-page-check-failed = { -brand-short-name } kon niet op een update controleren of de update niet installeren. Probeer het later opnieuw.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Schrijver
extensions-page-fact-version = Versie
extensions-page-fact-updated = Laatst bijgewerkt
extensions-page-fact-homepage = Startpagina

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Toestemmingen
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Optioneel
extensions-page-permissions-empty-title = Geen toestemmingen
extensions-page-permissions-empty-body = { $name } vraagt geen toestemmingen.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Websites waarop { $name } wordt uitgevoerd
extensions-page-sites-every = Elke website
extensions-page-sites-except = Elke website behalve deze
extensions-page-sites-only = Alleen deze websites
extensions-page-sites-private-note = U kunt deze websites niet wijzigen in een privévenster.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = { $site } verwijderen
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Een website waarop { $name } wordt uitgevoerd
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Een website waarop { $name } niet wordt uitgevoerd
extensions-page-sites-add = Toevoegen
extensions-page-sites-invalid = Voer een website in zoals wikipedia.org, of plak een adres.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Sneltoetsen voor deze extensie
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Wijzigen
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Geen
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Nieuwe sneltoets voor { $command }
extensions-shortcut-placeholder = Druk op de nieuwe sneltoets
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } gebruikt { $shortcut }
extensions-shortcut-used-by-extension = { $name } gebruikt { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Houd ⌘, ⌥ of ⌃ ingedrukt terwijl u op de toets drukt
       *[other] Houd Ctrl of Alt ingedrukt terwijl u op de toets drukt
    }
extensions-shortcut-invalid = { -brand-short-name } kan die toets niet in een sneltoets gebruiken

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Kruimelpad
# The round back button's tooltip and accessible name.
extensions-addons-back = Terug naar Instellingen
# The link to Settings, beside the back button.
extensions-addons-crumb = Instellingen
extensions-addons-source = { -brand-short-name } gebruikt de add-oncatalogus van Mozilla, dus als u een add-on zoekt of installeert, wordt addons.mozilla.org geopend.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } is niet beschikbaar in deze Workspace
extensions-off-on-site = { $name } is uitgeschakeld op { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } werkt mogelijk niet zoals verwacht in { -brand-short-name }. { $name } ziet alleen tabbladen in de huidige Workspace.
extensions-compat-remove = Verwijderen
extensions-compat-keep = Behouden

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = U hebt extensies op uw andere apparaten die niet op dit apparaat staan.
extensions-sync-notice-themes = U hebt thema’s op uw andere apparaten die niet op dit apparaat staan.
extensions-sync-notice-both = U hebt extensies en thema’s op uw andere apparaten die niet op dit apparaat staan.
extensions-sync-notice-show-extensions = Extensies tonen
extensions-sync-notice-show-themes = Thema’s tonen
extensions-sync-notice-off = Niet meer tonen
extensions-sync-remove-title = { $name } verwijderen?
extensions-sync-remove-body-extension = Uw andere apparaten behouden de extensie, tenzij u de extensie van alle apparaten verwijdert.
extensions-sync-remove-warning-extension = Als u de extensie van alle apparaten verwijdert, worden ook de gesynchroniseerde instellingen van de extensie verwijderd.
extensions-sync-remove-body-theme = Uw andere apparaten behouden het thema, tenzij u het thema van alle apparaten verwijdert.
extensions-sync-remove-here = Verwijderen van dit apparaat
extensions-sync-remove-everywhere = Verwijderen van alle apparaten

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } kon niet worden geïnstalleerd: u bent offline.
extensions-password-manager-install-failed-download = { $name } kon niet worden geïnstalleerd: de download is mislukt.
extensions-password-manager-try-again = Opnieuw proberen

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = In de app: Bestand › Importeren (op Windows en Linux ⋯ › Importeren), en kies daarna de browser waar het bestand vandaan komt.
extensions-password-manager-import-bitwarden = In de webkluis: Hulpmiddelen › Gegevens importeren, en kies daarna als indeling de browser waar het bestand vandaan komt.
extensions-password-manager-import-dashlane = In de webapp van Dashlane: Gegevens importeren.
extensions-password-manager-import-icloud = In de app Wachtwoorden: Archief › Importeer wachtwoorden uit bestand…
extensions-password-manager-import-keepassxc = Database › Importeren… › CSV, en controleer daarna de kolommen.
extensions-password-manager-import-lastpass = In de webkluis: Geavanceerde opties › Importeren, en kies daarna de browser waar het bestand vandaan komt.
extensions-password-manager-import-nordpass = Instellingen › Items importeren, en kies daarna de browser waar het bestand vandaan komt.
extensions-password-manager-import-protonpass = In de extensie: Instellingen › Importeren, en kies daarna de browser waar het bestand vandaan komt.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Geïnstalleerde extensies
extensions-install-file = Installeren vanuit bestand…
extensions-find-more = Meer extensies zoeken
extensions-other-heading = Op uw andere apparaten
extensions-other-note = { -brand-short-name } installeert een extensie of thema van uw andere apparaten alleen wanneer u de extensie of het thema op dit apparaat toevoegt.
extensions-themes-heading = Thema’s
extensions-themes-find-more = Meer thema’s zoeken
