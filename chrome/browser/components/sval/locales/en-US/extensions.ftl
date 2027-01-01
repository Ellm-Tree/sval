# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Installing from websites
extensions-install-warn = Warn when a website tries to install an extension
extensions-updates-heading = Extension updates
extensions-updates-wait = Days to wait before installing extension updates
extensions-updates-wait-description = Waiting gives Mozilla time to turn off a harmful update before the update reaches you.
extensions-empty-title = No extensions yet
extensions-empty-body = Extensions you install show in this list.
extensions-themes-empty-title = No themes yet
extensions-themes-empty-body = Themes you install show in this list.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Install an extension from a file
# The kind of file that dialog lists.
extensions-file-picker-filter = Extensions

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Remove
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Remove { $name }
extensions-other-add = Add
# The button while the extension is being added.
extensions-other-adding = Adding…
# The accessible name of extensions-other-add.
extensions-other-add-label = Add { $name }
extensions-other-add-failed = { -brand-short-name } couldn't add { $name }. Check your internet connection, then try again.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Remove { $name }?
extensions-remove-body = { -brand-short-name } deletes { $name } and its data from this device.
extensions-remove-confirm = Remove
# The status line once the extension or theme is gone.
extensions-removed = Removed { $name }.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Extensions
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Settings
# The heading of the page's first card.
extensions-page-general-card = Extension
extensions-page-run = Run this extension
extensions-page-private = Run in private windows
extensions-page-private-description = { $name } can see what you do in private windows
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Never
extensions-page-private-never-description = This extension can't run in private windows
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Always
extensions-page-private-always-description = { $name } needs to run in private windows
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Run in these Workspaces
extensions-page-workspaces-description = { $name } can read and change the pages in your tabs only in the Workspaces you turn on
extensions-page-workspaces-all-on = Turn all on
extensions-page-workspaces-all-off = Turn all off
# The row that opens the extension's own settings.
extensions-page-options = Extension Settings
extensions-page-options-open = Open
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Extension Settings
extensions-page-options-show = Show settings
extensions-page-options-private = { $name } can't run in private windows, so the extension's settings show only when you open Settings in a window that isn't private.
extensions-page-remove = Remove { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Remove
extensions-page-remove-note = Removing { $name } deletes the extension and its data from this device.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Update this extension automatically
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Update waiting
extensions-page-update-installs-on = Version { $version } installs on { $date }
extensions-page-update-failed = { -brand-short-name } couldn't install the update. Try again later.
extensions-page-update-now = Update now
extensions-page-check = Look for a newer version of this extension
extensions-page-check-now = Check now
extensions-page-check-checking = Checking…
extensions-page-check-installed = { -brand-short-name } installed version { $version }
extensions-page-check-none = Version { $version } is the newest
extensions-page-check-failed = { -brand-short-name } couldn't check for or install an update. Try again later.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Author
extensions-page-fact-version = Version
extensions-page-fact-updated = Last updated
extensions-page-fact-homepage = Homepage

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Permissions
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Optional
extensions-page-permissions-empty-title = No permissions
extensions-page-permissions-empty-body = { $name } asks for no permissions.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Sites { $name } runs on
extensions-page-sites-every = Every site
extensions-page-sites-except = Every site except these
extensions-page-sites-only = Only these sites
extensions-page-sites-private-note = You can't change these sites in a private window.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Remove { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = A site { $name } runs on
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = A site { $name } doesn't run on
extensions-page-sites-add = Add
extensions-page-sites-invalid = Enter a site like wikipedia.org, or paste an address.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Keyboard shortcuts for this extension
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Change
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = None
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = New shortcut for { $command }
extensions-shortcut-placeholder = Press the new shortcut
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } uses { $shortcut }
extensions-shortcut-used-by-extension = { $name } uses { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Hold ⌘, ⌥, or ⌃ while you press the key
       *[other] Hold Ctrl or Alt while you press the key
    }
extensions-shortcut-invalid = { -brand-short-name } can't use that key in a shortcut

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Breadcrumb
# The round back button's tooltip and accessible name.
extensions-addons-back = Back to Settings
# The link to Settings, beside the back button.
extensions-addons-crumb = Settings
extensions-addons-source = { -brand-short-name } uses Mozilla's add-on catalog, so finding or installing an add-on opens addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } isn't available in this Workspace
extensions-off-on-site = { $name } is turned off on { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } may not work as expected in { -brand-short-name }. { $name } only sees tabs in the current Workspace.
extensions-compat-remove = Remove
extensions-compat-keep = Keep

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = You have extensions on your other devices that aren't on this device.
extensions-sync-notice-themes = You have themes on your other devices that aren't on this device.
extensions-sync-notice-both = You have extensions and themes on your other devices that aren't on this device.
extensions-sync-notice-show-extensions = Show Extensions
extensions-sync-notice-show-themes = Show Themes
extensions-sync-notice-off = Don't Show Again
extensions-sync-remove-title = Remove { $name }?
extensions-sync-remove-body-extension = Your other devices keep the extension unless you remove the extension from all devices.
extensions-sync-remove-warning-extension = Removing the extension from all devices also deletes the extension's synced settings.
extensions-sync-remove-body-theme = Your other devices keep the theme unless you remove the theme from all devices.
extensions-sync-remove-here = Remove from This Device
extensions-sync-remove-everywhere = Remove from All Devices

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } couldn't be installed: you're offline.
extensions-password-manager-install-failed-download = { $name } couldn't be installed: the download failed.
extensions-password-manager-try-again = Try Again

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = In the app, File › Import (on Windows and Linux, ⋯ › Import), then choose the browser the file came from.
extensions-password-manager-import-bitwarden = In the web vault, Tools › Import, then choose the browser the file came from as the format.
extensions-password-manager-import-dashlane = In the Dashlane web app, Import data.
extensions-password-manager-import-icloud = In the Passwords app, File › Import Passwords from File…
extensions-password-manager-import-keepassxc = Database › Import… › CSV, then check the columns.
extensions-password-manager-import-lastpass = In the web vault, Advanced options › Import, then choose the browser the file came from.
extensions-password-manager-import-nordpass = Settings › Import items, then choose the browser the file came from.
extensions-password-manager-import-protonpass = In the extension, Settings › Import, then choose the browser the file came from.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Installed extensions
extensions-install-file = Install from file…
extensions-find-more = Find more extensions
extensions-other-heading = On your other devices
extensions-other-note = { -brand-short-name } installs an extension or theme from your other devices only when you add the extension or theme on this device.
extensions-themes-heading = Themes
extensions-themes-find-more = Find more themes
