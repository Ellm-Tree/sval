# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Installazione dai siti web
extensions-install-warn = Avvisa quando un sito web tenta di installare un’estensione
extensions-updates-heading = Aggiornamenti delle estensioni
extensions-updates-wait = Giorni di attesa prima di installare gli aggiornamenti delle estensioni
extensions-updates-wait-description = L’attesa dà a Mozilla il tempo di disattivare un aggiornamento dannoso prima che ti raggiunga.
extensions-empty-title = Ancora nessuna estensione
extensions-empty-body = Le estensioni che installi compaiono in questo elenco.
extensions-themes-empty-title = Ancora nessun tema
extensions-themes-empty-body = I temi che installi compaiono in questo elenco.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Installa un’estensione da file
# The kind of file that dialog lists.
extensions-file-picker-filter = Estensioni

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Rimuovi
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Rimuovi { $name }
extensions-other-add = Aggiungi
# The button while the extension is being added.
extensions-other-adding = Aggiunta in corso…
# The accessible name of extensions-other-add.
extensions-other-add-label = Aggiungi { $name }
extensions-other-add-failed = { -brand-short-name } non è riuscito ad aggiungere { $name }. Verifica la connessione a Internet e riprova.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Rimuovere { $name }?
extensions-remove-body = { -brand-short-name } elimina { $name } e i relativi dati da questo dispositivo.
extensions-remove-confirm = Rimuovi
# The status line once the extension or theme is gone.
extensions-removed = Rimozione di { $name } completata.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Estensioni
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Impostazioni
# The heading of the page's first card.
extensions-page-general-card = Estensione
extensions-page-run = Esegui questa estensione
extensions-page-private = Funzionamento in finestre anonime
extensions-page-private-description = { $name } può vedere ciò che fai nelle finestre anonime
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Mai
extensions-page-private-never-description = Questa estensione non può funzionare nelle finestre anonime
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Sempre
extensions-page-private-always-description = { $name } deve funzionare nelle finestre anonime
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Esegui in questi Workspace
extensions-page-workspaces-description = { $name } può leggere e modificare le pagine nelle tue schede solo nei Workspace che attivi
extensions-page-workspaces-all-on = Attiva tutti
extensions-page-workspaces-all-off = Disattiva tutti
# The row that opens the extension's own settings.
extensions-page-options = Impostazioni dell’estensione
extensions-page-options-open = Apri
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Impostazioni dell’estensione
extensions-page-options-show = Mostra impostazioni
extensions-page-options-private = { $name } non può funzionare nelle finestre anonime, quindi le impostazioni dell’estensione compaiono solo quando apri Impostazioni in una finestra non anonima.
extensions-page-remove = Rimuovi { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Rimuovi
extensions-page-remove-note = Rimuovendo { $name } elimini l’estensione e i relativi dati da questo dispositivo.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Aggiorna automaticamente questa estensione
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Aggiornamento in attesa
extensions-page-update-installs-on = La versione { $version } verrà installata il { $date }
extensions-page-update-failed = { -brand-short-name } non è riuscito a installare l’aggiornamento. Riprova più tardi.
extensions-page-update-now = Aggiorna adesso
extensions-page-check = Cerca una versione più recente di questa estensione
extensions-page-check-now = Controlla adesso
extensions-page-check-checking = Controllo in corso…
extensions-page-check-installed = { -brand-short-name } ha installato la versione { $version }
extensions-page-check-none = La versione { $version } è la più recente
extensions-page-check-failed = { -brand-short-name } non è riuscito a cercare o installare un aggiornamento. Riprova più tardi.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Autore
extensions-page-fact-version = Versione
extensions-page-fact-updated = Ultimo aggiornamento
extensions-page-fact-homepage = Sito web

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Permessi
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Facoltativo
extensions-page-permissions-empty-title = Nessun permesso
extensions-page-permissions-empty-body = { $name } non richiede alcun permesso.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Siti su cui funziona { $name }
extensions-page-sites-every = Ogni sito
extensions-page-sites-except = Ogni sito tranne questi
extensions-page-sites-only = Solo questi siti
extensions-page-sites-private-note = Non puoi modificare questi siti in una finestra anonima.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Rimuovi { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Un sito su cui funziona { $name }
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Un sito su cui { $name } non funziona
extensions-page-sites-add = Aggiungi
extensions-page-sites-invalid = Inserisci un sito come wikipedia.org, oppure incolla un indirizzo.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Scorciatoie da tastiera per questa estensione
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Cambia
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Nessuna
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Nuova scorciatoia per { $command }
extensions-shortcut-placeholder = Premi la nuova scorciatoia
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } usa { $shortcut }
extensions-shortcut-used-by-extension = { $name } usa { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Tieni premuto ⌘, ⌥ o ⌃ mentre premi il tasto
       *[other] Tieni premuto Ctrl o Alt mentre premi il tasto
    }
extensions-shortcut-invalid = { -brand-short-name } non può usare quel tasto in una scorciatoia

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Percorso di navigazione
# The round back button's tooltip and accessible name.
extensions-addons-back = Torna a Impostazioni
# The link to Settings, beside the back button.
extensions-addons-crumb = Impostazioni
extensions-addons-source = { -brand-short-name } usa il catalogo di componenti aggiuntivi di Mozilla, quindi per trovare o installare un componente aggiuntivo si apre addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } non è disponibile in questo Workspace
extensions-off-on-site = { $name } è disattivata su { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } potrebbe non funzionare come previsto in { -brand-short-name }. { $name } vede solo le schede del Workspace corrente.
extensions-compat-remove = Rimuovi
extensions-compat-keep = Mantieni

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Sugli altri tuoi dispositivi ci sono estensioni che non sono su questo dispositivo.
extensions-sync-notice-themes = Sugli altri tuoi dispositivi ci sono temi che non sono su questo dispositivo.
extensions-sync-notice-both = Sugli altri tuoi dispositivi ci sono estensioni e temi che non sono su questo dispositivo.
extensions-sync-notice-show-extensions = Mostra estensioni
extensions-sync-notice-show-themes = Mostra temi
extensions-sync-notice-off = Non mostrare più
extensions-sync-remove-title = Rimuovere { $name }?
extensions-sync-remove-body-extension = Gli altri tuoi dispositivi mantengono l’estensione, a meno che tu non la rimuova da tutti i dispositivi.
extensions-sync-remove-warning-extension = Rimuovendo l’estensione da tutti i dispositivi elimini anche le impostazioni sincronizzate dell’estensione.
extensions-sync-remove-body-theme = Gli altri tuoi dispositivi mantengono il tema, a meno che tu non lo rimuova da tutti i dispositivi.
extensions-sync-remove-here = Rimuovi da questo dispositivo
extensions-sync-remove-everywhere = Rimuovi da tutti i dispositivi

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = Impossibile installare { $name }: sei offline.
extensions-password-manager-install-failed-download = Impossibile installare { $name }: il download non è riuscito.
extensions-password-manager-try-again = Riprova

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = Nell’app, File › Importa (su Windows e Linux, ⋯ › Importa), poi scegli il browser da cui proviene il file.
extensions-password-manager-import-bitwarden = Nella cassaforte web, Strumenti › Importa dati, poi scegli come formato il browser da cui proviene il file.
extensions-password-manager-import-dashlane = Nell’app web di Dashlane, Importa dati.
extensions-password-manager-import-icloud = Nell’app Password, File › Importa password da file…
extensions-password-manager-import-keepassxc = Database › Importa… › CSV, poi controlla le colonne.
extensions-password-manager-import-lastpass = Nella cassaforte web, Opzioni avanzate › Importa, poi scegli il browser da cui proviene il file.
extensions-password-manager-import-nordpass = Impostazioni › Importa elementi, poi scegli il browser da cui proviene il file.
extensions-password-manager-import-protonpass = Nell’estensione, Impostazioni › Importa, poi scegli il browser da cui proviene il file.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Estensioni installate
extensions-install-file = Installa da file…
extensions-find-more = Trova altre estensioni
extensions-other-heading = Sugli altri tuoi dispositivi
extensions-other-note = { -brand-short-name } installa un’estensione o un tema dagli altri tuoi dispositivi solo quando aggiungi l’estensione o il tema su questo dispositivo.
extensions-themes-heading = Temi
extensions-themes-find-more = Trova altri temi
