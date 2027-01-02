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
export-target-other = Un altro browser
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (dati completi)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace senza nome
export-untitled-group = Gruppo senza nome
# The title of the window that picks where to save the file.
export-pick-title = Esporta
# The names of the file, before its extension.
export-file-name = { -brand-short-name } per { $browser } { $day }
export-file-name-complete = Dati di { -brand-short-name } { $day }
export-failed = Impossibile salvare il file. Prova in un’altra posizione.
export-saved = Salvato.
export-done = Fatto
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Esporta verso un altro browser
export-lede = Ogni Workspace diventa una cartella di segnalibri, e i Preferiti finiscono nella barra dei preferiti del nuovo browser.
export-targets-label = Il browser a cui stai passando
export-choices-label = Che cosa esportare
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = Preferiti
export-history = Cronologia
# Shown when export-target-complete is chosen.
export-complete-note = Il file contiene tutto ciò che { -brand-short-name } conserva su questo dispositivo, decrittato in semplice JSON: Workspace, Preferiti, cronologia e impostazioni. Il file non include alcuna chiave.
export-cancel = Annulla
# The button that picks where to save the file.
export-confirm = Esporta…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = In Chrome, scegli “Preferiti ed elenchi” › “Importa preferiti e impostazioni”, poi “File HTML preferiti”, e seleziona questo file.
export-notice-edge = In Edge, apri “Impostazioni” › “Profili” › “Importa dati del browser”, scegli “File HTML preferiti o segnalibri” e seleziona questo file.
export-notice-edge-open = Per aprire un Workspace come gruppo di schede, fai clic con il tasto destro sulla cartella del Workspace e scegli “Apri tutto in un nuovo gruppo di schede”. Per trasformare il Workspace in un’area di lavoro di Edge, apri la cartella in una nuova finestra e scegli “Crea area di lavoro”.
export-notice-brave = In Brave, scegli “Segnalibri” › “Importa segnalibri e impostazioni”, poi “File HTML segnalibri”, e seleziona questo file.
export-notice-vivaldi = In Vivaldi, scegli “File” › “Importa da applicazioni o file”, poi “File HTML dei segnalibri”, e seleziona questo file.
export-notice-opera = In Opera, apri “Impostazioni” › “Importa segnalibri e impostazioni”, scegli “File HTML dei segnalibri” e seleziona questo file.
export-notice-arc = Arc importa solo da un altro browser, quindi importa prima questo file in Chrome: “Preferiti ed elenchi” › “Importa preferiti e impostazioni” › “File HTML preferiti”. Poi, in Arc, importa da Chrome.
export-notice-dia = Dia importa solo da un altro browser, quindi importa prima questo file in Chrome: “Preferiti ed elenchi” › “Importa preferiti e impostazioni” › “File HTML preferiti”. Poi, in Dia, importa da Chrome.
export-notice-firefox = In Firefox, apri “Impostazioni” › “Generale” › “Importa dati”, scegli “Segnalibri da file HTML” e seleziona questo file.
export-notice-zen = In Zen, apri “Impostazioni” › “Generale” › “Importa dati”, scegli “Segnalibri da file HTML” e seleziona questo file.
export-notice-safari = In Safari, scegli “File” › “Importa dati di navigazione da file o cartella” e seleziona questo file.
export-notice-safari-open = Per aprire un Workspace come gruppo di pannelli, fai clic sulla cartella del Workspace tenendo premuto Control e scegli “Apri in nuovo gruppo di pannelli”.
export-notice-other = Importa questo file dalle impostazioni dei segnalibri del tuo browser, dove viene proposto un file HTML di segnalibri.
export-notice-other-open = Ogni Workspace è una cartella, con i gruppi del Workspace come cartelle al suo interno.
export-notice-complete = Questo file contiene tutto ciò che { -brand-short-name } conserva, in semplice JSON, con un README che lo descrive.
export-notice-complete-keep = Questo file non è crittografato, quindi conservalo in un posto a cui puoi accedere solo tu.
# For Chrome and Brave.
export-notice-open-tab-group = Per aprire un Workspace come gruppo di schede, fai clic con il tasto destro sulla cartella del Workspace e scegli “Apri tutti in un nuovo gruppo di schede”.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Ogni Workspace è una cartella con le schede del Workspace. Apri una cartella per riavere le schede.
# For Arc and Dia.
export-notice-arrives-as-folder = Ogni Workspace arriva come cartella con le schede del Workspace.
# For Firefox and Zen.
export-notice-firefox-places = I Preferiti finiscono nella barra dei segnalibri, e ogni Workspace è una cartella in Altri segnalibri.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Oggi alle { $time }
backup-when-yesterday = Ieri alle { $time }
backup-when-day = { $day } alle { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, all’apertura di { -brand-short-name }
backup-label-before-delete = { $when }, prima dell’eliminazione di un gruppo o di un Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $tabs ->
        [one] { $tabs } scheda
       *[other] { $tabs } schede
    }
backup-none-title = { -brand-short-name } non ha backup da ripristinare
backup-none-body = { -brand-short-name } esegue il backup dei tuoi Workspace una volta al giorno.
backup-ok = OK
backup-restore-title = Ripristinare i tuoi Workspace?
backup-restore-body = I tuoi Workspace vengono sostituiti con il backup selezionato su tutti i dispositivi. { -brand-short-name } creerà prima un backup dei Workspace attuali, così potrai annullare l’operazione.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } si riavvia con i Workspace del backup che scegli.
# The label of the list of backups.
backup-choices-label = Backup di
backup-restore = Ripristina
backup-failed-title = { -brand-short-name } non è riuscito a ripristinare il backup
backup-failed-body = I tuoi Workspace non sono cambiati.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Impronta { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Salva la chiave di sincronizzazione
# The name of the saved file, before its extension.
backup-key-file-name = Chiave di sincronizzazione di { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Chiave di sincronizzazione di { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = La chiave di sincronizzazione sblocca i tuoi Workspace sincronizzati di { -brand-short-name }. Solo i tuoi dispositivi hanno la chiave di sincronizzazione. Conserva la chiave di sincronizzazione in una nota sicura di un gestore di password. Non tenere mai la chiave di sincronizzazione nella cartella di sincronizzazione. Se perdi tutti i dispositivi, configura { -brand-short-name } su un nuovo dispositivo. Scegli “Uso { -brand-short-name } su un altro dispositivo”, poi la cartella di sincronizzazione, poi “Ripristina da un backup”. Incolla il codice qui sopra.
backup-key-save-failed = { -brand-short-name } non è riuscito a salvare la chiave di sincronizzazione nella posizione scelta. Scegli un’altra posizione, oppure copia la chiave di sincronizzazione.
# Shown on the Copy button once the key is copied.
backup-key-copied = Copiata
backup-key-copied-status = { -brand-short-name } ha copiato la chiave di sincronizzazione. Incolla la chiave di sincronizzazione in una nota sicura di un gestore di password.
backup-key-refused = { -brand-short-name } non può salvare la chiave di sincronizzazione nella cartella di sincronizzazione. Chiunque possa aprire la cartella di sincronizzazione potrebbe leggere i tuoi Workspace con la chiave. Scegli un’altra posizione.
backup-key-warned = { -brand-short-name } ha salvato la chiave di sincronizzazione. Il file si trova nello stesso account cloud della cartella di sincronizzazione. Chiunque entri nell’account cloud potrebbe leggere i tuoi Workspace. Un gestore di password è un posto più sicuro per la chiave di sincronizzazione.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Fai una copia della chiave di sincronizzazione
backup-key-body = La chiave di sincronizzazione sblocca i tuoi Workspace sincronizzati. Solo i tuoi dispositivi hanno la chiave di sincronizzazione. Conservane una copia in un posto sicuro.
# The button that copies the sync key.
backup-key-copy = Copia
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Conserva la chiave di sincronizzazione in un gestore di password
backup-key-step-copy = Premi Copia.
backup-key-step-note = In 1Password, Bitwarden, Password di Apple o un altro gestore di password, crea una nota sicura chiamata “Chiave di sincronizzazione di { -brand-short-name }”. Incolla il codice nella nota.
backup-key-step-restore = Se perdi tutti i dispositivi, configura { -brand-short-name } su un nuovo dispositivo. Scegli la cartella di sincronizzazione, poi “Ripristina da un backup”.
backup-key-other-ways = Puoi anche salvare la chiave di sincronizzazione in un file o stamparla. Non tenere mai la chiave di sincronizzazione nella cartella di sincronizzazione.
backup-key-print = Stampa…
backup-key-save = Salva in un file…
backup-key-done = Fatto
