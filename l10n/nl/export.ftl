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
export-target-other = Een andere browser
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (volledige gegevens)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Naamloze Workspace
export-untitled-group = Naamloze groep
# The title of the window that picks where to save the file.
export-pick-title = Exporteren
# The names of the file, before its extension.
export-file-name = { -brand-short-name } voor { $browser } { $day }
export-file-name-complete = { -brand-short-name }-gegevens { $day }
export-failed = Kan het bestand niet opslaan. Probeer een andere plek.
export-saved = Opgeslagen.
export-done = Gereed
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exporteren naar een andere browser
export-lede = Elke Workspace wordt een map met bladwijzers, en Favorieten gaan naar de favorietenbalk van de nieuwe browser.
export-targets-label = De browser waarnaar u overstapt
export-choices-label = Wat u wilt exporteren
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favorieten
export-history = Geschiedenis
# Shown when export-target-complete is chosen.
export-complete-note = Het bestand bevat alles wat { -brand-short-name } op dit apparaat bewaart, ontsleuteld naar platte JSON: Workspaces, Favorieten, geschiedenis en instellingen. Het bestand bevat geen enkele sleutel.
export-cancel = Annuleren
# The button that picks where to save the file.
export-confirm = Exporteren…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Kies in Chrome Bladwijzers en lijsten › Bladwijzers en instellingen importeren, daarna HTML-bestand met bladwijzers, en kies dit bestand.
export-notice-edge = Open in Edge Instellingen › Profielen › Browsergegevens importeren, kies HTML-bestand met favorieten of bladwijzers, en kies dit bestand.
export-notice-edge-open = Als u een Workspace als tabbladgroep wilt openen, klikt u met de rechtermuisknop op de map van de Workspace en kiest u Alles openen in nieuwe tabbladgroep. Als u van de Workspace een Edge-werkruimte wilt maken, opent u de map in een nieuw venster en kiest u Werkruimte maken.
export-notice-brave = Kies in Brave Bladwijzers › Bladwijzers en instellingen importeren, daarna HTML-bestand met bladwijzers, en kies dit bestand.
export-notice-vivaldi = Kies in Vivaldi Bestand › Importeren uit applicaties of bestanden, daarna HTML-bestand met bladwijzers, en kies dit bestand.
export-notice-opera = Open in Opera Instellingen › Bladwijzers en instellingen importeren, kies HTML-bestand met bladwijzers, en kies dit bestand.
export-notice-arc = Arc importeert alleen uit een andere browser, dus importeer dit bestand eerst in Chrome: Bladwijzers en lijsten › Bladwijzers en instellingen importeren › HTML-bestand met bladwijzers. Importeer daarna in Arc vanuit Chrome.
export-notice-dia = Dia importeert alleen uit een andere browser, dus importeer dit bestand eerst in Chrome: Bladwijzers en lijsten › Bladwijzers en instellingen importeren › HTML-bestand met bladwijzers. Importeer daarna in Dia vanuit Chrome.
export-notice-firefox = Open in Firefox Instellingen › Algemeen › Gegevens importeren, kies Bladwijzers uit HTML-bestand, en kies dit bestand.
export-notice-zen = Open in Zen Instellingen › Algemeen › Gegevens importeren, kies Bladwijzers uit HTML-bestand, en kies dit bestand.
export-notice-safari = Kies in Safari Archief › Importeer browsergegevens uit bestand of map, en kies dit bestand.
export-notice-safari-open = Als u een Workspace als tabgroep wilt openen, klikt u met de Control-toets ingedrukt op de map van de Workspace en kiest u Open in nieuwe tabgroep.
export-notice-other = Importeer dit bestand vanuit de bladwijzerinstellingen van uw browser, waar de browser een HTML-bestand met bladwijzers aanbiedt.
export-notice-other-open = Elke Workspace is een map, met de groepen van de Workspace als mappen daarin.
export-notice-complete = Dit bestand bevat alles wat { -brand-short-name } bewaart, als platte JSON, met een README die de inhoud beschrijft.
export-notice-complete-keep = Dit bestand is niet versleuteld, dus bewaar het bestand op een plek waar alleen u bij kunt.
# For Chrome and Brave.
export-notice-open-tab-group = Als u een Workspace als tabbladgroep wilt openen, klikt u met de rechtermuisknop op de map van de Workspace en kiest u Alles openen in nieuwe tabbladgroep.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Elke Workspace is een map met de tabbladen van de Workspace. Open een map om de tabbladen terug te krijgen.
# For Arc and Dia.
export-notice-arrives-as-folder = Elke Workspace komt aan als een map met de tabbladen van de Workspace.
# For Firefox and Zen.
export-notice-firefox-places = Favorieten komen op de bladwijzerwerkbalk terecht, en elke Workspace is een map onder Andere bladwijzers.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Vandaag om { $time }
backup-when-yesterday = Gisteren om { $time }
backup-when-day = { $day } om { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, toen { -brand-short-name } werd geopend
backup-label-before-delete = { $when }, voordat u een groep of Workspace verwijderde
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } tabblad
       *[other] { $tabs } tabbladen
    }
backup-none-title = { -brand-short-name } heeft geen reservekopieën om te herstellen
backup-none-body = { -brand-short-name } maakt één keer per dag een reservekopie van uw Workspaces.
backup-ok = OK
backup-restore-title = Uw Workspaces herstellen?
backup-restore-body = Vervangt uw Workspaces op alle apparaten door de geselecteerde reservekopie. { -brand-short-name } maakt eerst een reservekopie van uw huidige Workspaces, zodat u dit ongedaan kunt maken.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } herstart met de Workspaces uit de reservekopie die u kiest.
# The label of the list of backups.
backup-choices-label = Reservekopie van
backup-restore = Herstellen
backup-failed-title = { -brand-short-name } kon de reservekopie niet herstellen
backup-failed-body = Uw Workspaces zijn niet gewijzigd.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Vingerafdruk { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Uw synchronisatiesleutel opslaan
# The name of the saved file, before its extension.
backup-key-file-name = Synchronisatiesleutel van { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Synchronisatiesleutel van { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = De synchronisatiesleutel ontgrendelt uw gesynchroniseerde Workspaces van { -brand-short-name }. Alleen uw apparaten hebben de synchronisatiesleutel. Bewaar de synchronisatiesleutel in een beveiligde notitie in een wachtwoordbeheerder. Bewaar de synchronisatiesleutel nooit in de synchronisatiemap. Als u elk apparaat kwijtraakt, stel { -brand-short-name } dan in op een nieuw apparaat. Kies ‘Ik gebruik { -brand-short-name } op een ander apparaat’, daarna de synchronisatiemap en daarna ‘Herstellen uit een reservekopie’. Plak de bovenstaande code.
backup-key-save-failed = { -brand-short-name } kon de synchronisatiesleutel niet op de gekozen plek opslaan. Kies een andere plek of kopieer de synchronisatiesleutel.
# Shown on the Copy button once the key is copied.
backup-key-copied = Gekopieerd
backup-key-copied-status = { -brand-short-name } heeft de synchronisatiesleutel gekopieerd. Plak de synchronisatiesleutel in een beveiligde notitie in een wachtwoordbeheerder.
backup-key-refused = { -brand-short-name } kan de synchronisatiesleutel niet in de synchronisatiemap opslaan. Iedereen die de synchronisatiemap kan openen, zou met de sleutel uw Workspaces kunnen lezen. Kies een andere plek.
backup-key-warned = { -brand-short-name } heeft de synchronisatiesleutel opgeslagen. Het bestand staat in hetzelfde cloudaccount als de synchronisatiemap. Iedereen die toegang krijgt tot het cloudaccount, zou uw Workspaces kunnen lezen. Een wachtwoordbeheerder is een veiligere plek voor de synchronisatiesleutel.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Maak een reservekopie van uw synchronisatiesleutel
backup-key-body = De synchronisatiesleutel ontgrendelt uw gesynchroniseerde Workspaces. Alleen uw apparaten hebben de synchronisatiesleutel. Bewaar een kopie op een veilige plek.
# The button that copies the sync key.
backup-key-copy = Kopiëren
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Bewaar de synchronisatiesleutel in een wachtwoordbeheerder
backup-key-step-copy = Druk op Kopiëren.
backup-key-step-note = Maak in 1Password, Bitwarden, Apple Wachtwoorden of een andere wachtwoordbeheerder een beveiligde notitie met de naam ‘Synchronisatiesleutel van { -brand-short-name }’. Plak de code in de notitie.
backup-key-step-restore = Als u elk apparaat kwijtraakt, stel { -brand-short-name } dan in op een nieuw apparaat. Kies de synchronisatiemap en daarna ‘Herstellen uit een reservekopie’.
backup-key-other-ways = U kunt de synchronisatiesleutel ook in een bestand opslaan of afdrukken. Bewaar de synchronisatiesleutel nooit in de synchronisatiemap.
backup-key-print = Afdrukken…
backup-key-save = Opslaan in een bestand…
backup-key-done = Gereed
