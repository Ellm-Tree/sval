# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Installation von Websites
extensions-install-warn = Warnen, wenn eine Website versucht, eine Erweiterung zu installieren
extensions-updates-heading = Updates für Erweiterungen
extensions-updates-wait = Wartezeit in Tagen, bevor Updates für Erweiterungen installiert werden
extensions-updates-wait-description = Durch das Warten hat Mozilla Zeit, ein schädliches Update zu deaktivieren, bevor das Update Sie erreicht.
extensions-empty-title = Noch keine Erweiterungen
extensions-empty-body = Erweiterungen, die Sie installieren, erscheinen in dieser Liste.
extensions-themes-empty-title = Noch keine Themes
extensions-themes-empty-body = Themes, die Sie installieren, erscheinen in dieser Liste.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Erweiterung aus Datei installieren
# The kind of file that dialog lists.
extensions-file-picker-filter = Erweiterungen

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Entfernen
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = { $name } entfernen
extensions-other-add = Hinzufügen
# The button while the extension is being added.
extensions-other-adding = Wird hinzugefügt…
# The accessible name of extensions-other-add.
extensions-other-add-label = { $name } hinzufügen
extensions-other-add-failed = { -brand-short-name } konnte { $name } nicht hinzufügen. Überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = { $name } entfernen?
extensions-remove-body = { -brand-short-name } löscht { $name } und die zugehörigen Daten von diesem Gerät.
extensions-remove-confirm = Entfernen
# The status line once the extension or theme is gone.
extensions-removed = { $name } wurde entfernt.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Erweiterungen
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Einstellungen
# The heading of the page's first card.
extensions-page-general-card = Erweiterung
extensions-page-run = Diese Erweiterung ausführen
extensions-page-private = In privaten Fenstern ausführen
extensions-page-private-description = { $name } kann sehen, was Sie in privaten Fenstern tun
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Nie
extensions-page-private-never-description = Diese Erweiterung kann nicht in privaten Fenstern ausgeführt werden
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Immer
extensions-page-private-always-description = { $name } muss in privaten Fenstern ausgeführt werden
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = In diesen Workspaces ausführen
extensions-page-workspaces-description = { $name } kann die Seiten in Ihren Tabs nur in den Workspaces lesen und ändern, die Sie aktivieren
extensions-page-workspaces-all-on = Alle aktivieren
extensions-page-workspaces-all-off = Alle deaktivieren
# The row that opens the extension's own settings.
extensions-page-options = Einstellungen der Erweiterung
extensions-page-options-open = Öffnen
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Einstellungen der Erweiterung
extensions-page-options-show = Einstellungen anzeigen
extensions-page-options-private = { $name } kann nicht in privaten Fenstern ausgeführt werden. Die Einstellungen der Erweiterung erscheinen deshalb nur, wenn Sie die Einstellungen in einem Fenster öffnen, das nicht privat ist.
extensions-page-remove = { $name } entfernen
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Entfernen
extensions-page-remove-note = Wenn Sie { $name } entfernen, werden die Erweiterung und die zugehörigen Daten von diesem Gerät gelöscht.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Diese Erweiterung automatisch aktualisieren
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Update wartet
extensions-page-update-installs-on = Version { $version } wird am { $date } installiert
extensions-page-update-failed = { -brand-short-name } konnte das Update nicht installieren. Versuchen Sie es später erneut.
extensions-page-update-now = Jetzt aktualisieren
extensions-page-check = Nach einer neueren Version dieser Erweiterung suchen
extensions-page-check-now = Jetzt suchen
extensions-page-check-checking = Wird gesucht…
extensions-page-check-installed = { -brand-short-name } hat Version { $version } installiert
extensions-page-check-none = Version { $version } ist die neueste
extensions-page-check-failed = { -brand-short-name } konnte nicht nach einem Update suchen oder das Update nicht installieren. Versuchen Sie es später erneut.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Autor
extensions-page-fact-version = Version
extensions-page-fact-updated = Zuletzt aktualisiert
extensions-page-fact-homepage = Homepage

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Berechtigungen
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Optional
extensions-page-permissions-empty-title = Keine Berechtigungen
extensions-page-permissions-empty-body = { $name } fordert keine Berechtigungen an.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Websites, auf denen { $name } ausgeführt wird
extensions-page-sites-every = Jede Website
extensions-page-sites-except = Jede Website außer diesen
extensions-page-sites-only = Nur diese Websites
extensions-page-sites-private-note = In einem privaten Fenster können Sie diese Websites nicht ändern.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = { $site } entfernen
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Eine Website, auf der { $name } ausgeführt wird
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Eine Website, auf der { $name } nicht ausgeführt wird
extensions-page-sites-add = Hinzufügen
extensions-page-sites-invalid = Geben Sie eine Website wie wikipedia.org ein oder fügen Sie eine Adresse ein.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Tastenkombinationen für diese Erweiterung
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Ändern
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Keine
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Neue Tastenkombination für { $command }
extensions-shortcut-placeholder = Neue Tastenkombination drücken
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } verwendet { $shortcut }
extensions-shortcut-used-by-extension = { $name } verwendet { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Halten Sie ⌘, ⌥ oder ⌃ gedrückt, während Sie die Taste drücken
       *[other] Halten Sie Strg oder Alt gedrückt, während Sie die Taste drücken
    }
extensions-shortcut-invalid = { -brand-short-name } kann diese Taste nicht in einer Tastenkombination verwenden

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Navigationspfad
# The round back button's tooltip and accessible name.
extensions-addons-back = Zurück zu den Einstellungen
# The link to Settings, beside the back button.
extensions-addons-crumb = Einstellungen
extensions-addons-source = { -brand-short-name } verwendet den Add-on-Katalog von Mozilla. Wenn Sie ein Add-on suchen oder installieren, wird deshalb addons.mozilla.org geöffnet.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } ist in diesem Workspace nicht verfügbar
extensions-off-on-site = { $name } ist auf { $site } deaktiviert

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } funktioniert in { -brand-short-name } möglicherweise nicht wie erwartet. Die Erweiterung sieht nur die Tabs im aktuellen Workspace.
extensions-compat-remove = Entfernen
extensions-compat-keep = Behalten

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Auf Ihren anderen Geräten gibt es Erweiterungen, die auf diesem Gerät fehlen.
extensions-sync-notice-themes = Auf Ihren anderen Geräten gibt es Themes, die auf diesem Gerät fehlen.
extensions-sync-notice-both = Auf Ihren anderen Geräten gibt es Erweiterungen und Themes, die auf diesem Gerät fehlen.
extensions-sync-notice-show-extensions = Erweiterungen anzeigen
extensions-sync-notice-show-themes = Themes anzeigen
extensions-sync-notice-off = Nicht mehr anzeigen
extensions-sync-remove-title = { $name } entfernen?
extensions-sync-remove-body-extension = Ihre anderen Geräte behalten die Erweiterung, solange Sie die Erweiterung nicht von allen Geräten entfernen.
extensions-sync-remove-warning-extension = Wenn Sie die Erweiterung von allen Geräten entfernen, werden auch die synchronisierten Einstellungen der Erweiterung gelöscht.
extensions-sync-remove-body-theme = Ihre anderen Geräte behalten das Theme, solange Sie das Theme nicht von allen Geräten entfernen.
extensions-sync-remove-here = Von diesem Gerät entfernen
extensions-sync-remove-everywhere = Von allen Geräten entfernen

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } konnte nicht installiert werden: Sie sind offline.
extensions-password-manager-install-failed-download = { $name } konnte nicht installiert werden: Der Download ist fehlgeschlagen.
extensions-password-manager-try-again = Erneut versuchen

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = In der App Datei › Importieren (unter Windows und Linux ⋯ › Importieren), dann den Browser wählen, aus dem die Datei stammt.
extensions-password-manager-import-bitwarden = Im Web-Tresor Werkzeuge › Daten importieren, dann als Format den Browser wählen, aus dem die Datei stammt.
extensions-password-manager-import-dashlane = In der Web-App von Dashlane Daten importieren.
extensions-password-manager-import-icloud = In der App „Passwörter“ Ablage › Passwörter aus Datei importieren…
extensions-password-manager-import-keepassxc = Datenbank › Importieren… › CSV, dann die Spalten prüfen.
extensions-password-manager-import-lastpass = Im Web-Tresor Erweiterte Optionen › Importieren, dann den Browser wählen, aus dem die Datei stammt.
extensions-password-manager-import-nordpass = Einstellungen › Elemente importieren, dann den Browser wählen, aus dem die Datei stammt.
extensions-password-manager-import-protonpass = In der Erweiterung Einstellungen › Importieren, dann den Browser wählen, aus dem die Datei stammt.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Installierte Erweiterungen
extensions-install-file = Aus Datei installieren…
extensions-find-more = Weitere Erweiterungen finden
extensions-other-heading = Auf Ihren anderen Geräten
extensions-other-note = { -brand-short-name } installiert eine Erweiterung oder ein Theme von Ihren anderen Geräten nur, wenn Sie die Erweiterung oder das Theme auf diesem Gerät hinzufügen.
extensions-themes-heading = Themes
extensions-themes-find-more = Weitere Themes finden
