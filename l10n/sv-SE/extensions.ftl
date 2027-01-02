# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Installation från webbplatser
extensions-install-warn = Varna när en webbplats försöker installera ett tillägg
extensions-updates-heading = Uppdateringar av tillägg
extensions-updates-wait = Antal dagar att vänta innan uppdateringar av tillägg installeras
extensions-updates-wait-description = Väntetiden ger Mozilla tid att stänga av en skadlig uppdatering innan uppdateringen når dig.
extensions-empty-title = Inga tillägg än
extensions-empty-body = Tillägg som du installerar visas i den här listan.
extensions-themes-empty-title = Inga teman än
extensions-themes-empty-body = Teman som du installerar visas i den här listan.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Installera ett tillägg från en fil
# The kind of file that dialog lists.
extensions-file-picker-filter = Tillägg

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Ta bort
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Ta bort { $name }
extensions-other-add = Lägg till
# The button while the extension is being added.
extensions-other-adding = Lägger till…
# The accessible name of extensions-other-add.
extensions-other-add-label = Lägg till { $name }
extensions-other-add-failed = { -brand-short-name } kunde inte lägga till { $name }. Kontrollera din internetanslutning och försök igen.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Ta bort { $name }?
extensions-remove-body = { -brand-short-name } tar bort { $name } och tillhörande data från den här enheten.
extensions-remove-confirm = Ta bort
# The status line once the extension or theme is gone.
extensions-removed = { $name } har tagits bort.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Tillägg
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Inställningar
# The heading of the page's first card.
extensions-page-general-card = Tillägg
extensions-page-run = Kör det här tillägget
extensions-page-private = Kör i privata fönster
extensions-page-private-description = { $name } kan se vad du gör i privata fönster
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Aldrig
extensions-page-private-never-description = Det här tillägget kan inte köras i privata fönster
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Alltid
extensions-page-private-always-description = { $name } måste köras i privata fönster
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Kör i de här Workspaces
extensions-page-workspaces-description = { $name } kan läsa och ändra sidorna i dina flikar bara i de Workspaces du slår på
extensions-page-workspaces-all-on = Slå på alla
extensions-page-workspaces-all-off = Stäng av alla
# The row that opens the extension's own settings.
extensions-page-options = Tilläggets inställningar
extensions-page-options-open = Öppna
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Tilläggets inställningar
extensions-page-options-show = Visa inställningar
extensions-page-options-private = { $name } kan inte köras i privata fönster, så tilläggets inställningar visas bara när du öppnar Inställningar i ett fönster som inte är privat.
extensions-page-remove = Ta bort { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Ta bort
extensions-page-remove-note = Om du tar bort { $name } raderas tillägget och tilläggets data från den här enheten.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Uppdatera det här tillägget automatiskt
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Uppdatering väntar
extensions-page-update-installs-on = Version { $version } installeras { $date }
extensions-page-update-failed = { -brand-short-name } kunde inte installera uppdateringen. Försök igen senare.
extensions-page-update-now = Uppdatera nu
extensions-page-check = Sök efter en nyare version av det här tillägget
extensions-page-check-now = Sök nu
extensions-page-check-checking = Söker…
extensions-page-check-installed = { -brand-short-name } installerade version { $version }
extensions-page-check-none = Version { $version } är den senaste
extensions-page-check-failed = { -brand-short-name } kunde inte söka efter eller installera en uppdatering. Försök igen senare.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Utvecklare
extensions-page-fact-version = Version
extensions-page-fact-updated = Senast uppdaterad
extensions-page-fact-homepage = Startsida

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Behörigheter
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Valfri
extensions-page-permissions-empty-title = Inga behörigheter
extensions-page-permissions-empty-body = { $name } begär inga behörigheter.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Webbplatser där { $name } körs
extensions-page-sites-every = Alla webbplatser
extensions-page-sites-except = Alla webbplatser utom de här
extensions-page-sites-only = Bara de här webbplatserna
extensions-page-sites-private-note = Du kan inte ändra de här webbplatserna i ett privat fönster.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Ta bort { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = En webbplats där { $name } körs
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = En webbplats där { $name } inte körs
extensions-page-sites-add = Lägg till
extensions-page-sites-invalid = Ange en webbplats som wikipedia.org, eller klistra in en adress.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Tangentbordsgenvägar för det här tillägget
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Ändra
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Ingen
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Ny genväg för { $command }
extensions-shortcut-placeholder = Tryck på den nya genvägen
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } använder { $shortcut }
extensions-shortcut-used-by-extension = { $name } använder { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Håll ned ⌘, ⌥ eller ⌃ medan du trycker på tangenten
       *[other] Håll ned Ctrl eller Alt medan du trycker på tangenten
    }
extensions-shortcut-invalid = { -brand-short-name } kan inte använda den tangenten i en genväg

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Sökväg
# The round back button's tooltip and accessible name.
extensions-addons-back = Tillbaka till Inställningar
# The link to Settings, beside the back button.
extensions-addons-crumb = Inställningar
extensions-addons-source = { -brand-short-name } använder Mozillas tilläggskatalog, så när du söker efter eller installerar ett tillägg öppnas addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } är inte tillgängligt i denna Workspace
extensions-off-on-site = { $name } är avstängt på { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } kanske inte fungerar som väntat i { -brand-short-name }. { $name } ser bara flikarna i den aktuella Workspacen.
extensions-compat-remove = Ta bort
extensions-compat-keep = Behåll

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Du har tillägg på dina andra enheter som inte finns på den här enheten.
extensions-sync-notice-themes = Du har teman på dina andra enheter som inte finns på den här enheten.
extensions-sync-notice-both = Du har tillägg och teman på dina andra enheter som inte finns på den här enheten.
extensions-sync-notice-show-extensions = Visa tillägg
extensions-sync-notice-show-themes = Visa teman
extensions-sync-notice-off = Visa inte igen
extensions-sync-remove-title = Ta bort { $name }?
extensions-sync-remove-body-extension = Dina andra enheter behåller tillägget om du inte tar bort tillägget från alla enheter.
extensions-sync-remove-warning-extension = Om du tar bort tillägget från alla enheter raderas också tilläggets synkroniserade inställningar.
extensions-sync-remove-body-theme = Dina andra enheter behåller temat om du inte tar bort temat från alla enheter.
extensions-sync-remove-here = Ta bort från den här enheten
extensions-sync-remove-everywhere = Ta bort från alla enheter

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } kunde inte installeras: du är offline.
extensions-password-manager-install-failed-download = { $name } kunde inte installeras: nedladdningen misslyckades.
extensions-password-manager-try-again = Försök igen

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = I appen: Arkiv › Importera (på Windows och Linux ⋯ › Importera), välj sedan webbläsaren som filen kom från.
extensions-password-manager-import-bitwarden = I webbvalvet: Verktyg › Importera data, välj sedan webbläsaren som filen kom från som format.
extensions-password-manager-import-dashlane = I Dashlanes webbapp: Importera data.
extensions-password-manager-import-icloud = I appen Lösenord: Arkiv › Importera lösenord från fil…
extensions-password-manager-import-keepassxc = Databas › Importera… › CSV, kontrollera sedan kolumnerna.
extensions-password-manager-import-lastpass = I webbvalvet: Avancerade alternativ › Importera, välj sedan webbläsaren som filen kom från.
extensions-password-manager-import-nordpass = Inställningar › Importera objekt, välj sedan webbläsaren som filen kom från.
extensions-password-manager-import-protonpass = I tillägget: Inställningar › Importera, välj sedan webbläsaren som filen kom från.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Installerade tillägg
extensions-install-file = Installera från fil…
extensions-find-more = Hitta fler tillägg
extensions-other-heading = På dina andra enheter
extensions-other-note = { -brand-short-name } installerar ett tillägg eller tema från dina andra enheter först när du lägger till tillägget eller temat på den här enheten.
extensions-themes-heading = Teman
extensions-themes-find-more = Hitta fler teman
