# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Schede aperte
launcher-section-favorites =
    .label = Pin e Preferiti
launcher-section-history =
    .label = Cronologia
launcher-section-suggestions =
    .label = Suggerimenti di ricerca

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Schede recenti

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Siti frequenti

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Ricerche recenti

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Calcolatrice
launcher-section-convert =
    .label = Conversione
launcher-section-date =
    .label = Data
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Ricerca
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Calcoli recenti

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, in { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Comandi di { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Vai a { $name }
launcher-command-go-to-workspace-synonyms = workspace, area di lavoro, spazio, passa, cambia, switch
launcher-command-go-to-workspace-description = Mostra le schede del Workspace in questa finestra
launcher-command-next-workspace = Workspace successivo
launcher-command-next-workspace-synonyms = cambia workspace, avanti, prossimo, area di lavoro, spazio, space
launcher-command-next-workspace-description = Mostra in questa finestra il Workspace successivo del tuo elenco
launcher-command-previous-workspace = Workspace precedente
launcher-command-previous-workspace-synonyms = cambia workspace, indietro, area di lavoro, spazio, space
launcher-command-previous-workspace-description = Mostra in questa finestra il Workspace precedente del tuo elenco
launcher-command-new-workspace = Nuovo Workspace
launcher-command-new-workspace-synonyms = aggiungi workspace, crea workspace, area di lavoro, spazio, space
launcher-command-new-workspace-description = Apri un Workspace vuoto per un nuovo insieme di schede
launcher-command-rename-workspace = Rinomina Workspace
launcher-command-rename-workspace-synonyms = modifica workspace, nome, colore, color, emoji, area di lavoro
launcher-command-rename-workspace-description = Cambia il nome, il colore e l’emoji di questo Workspace
launcher-command-move-tab = Sposta questa scheda in…
launcher-command-move-tab-synonyms = invia scheda, manda, workspace, area di lavoro, tab
launcher-command-move-tab-description = Manda la scheda in cui ti trovi in un altro Workspace
launcher-command-rename-tab = Rinomina questa scheda
launcher-command-rename-tab-synonyms = nome, titolo, etichetta, tab
launcher-command-rename-tab-description = Dai alla scheda un nome scelto da te
launcher-command-remove-tab-name = Rimuovi il nome di questa scheda
launcher-command-remove-tab-name-synonyms = cancella nome, ripristina nome, annulla rinomina, titolo della pagina, usa titolo
launcher-command-remove-tab-name-description = Mostra di nuovo sulla scheda il titolo della pagina
launcher-command-pin = Appunta questa scheda
launcher-command-pin-synonyms = pin, fissa, blocca, tieni
launcher-command-pin-description = Trasforma la scheda in un pin sopra le schede, in ogni Workspace
launcher-command-pin-here = Appunta questa scheda a questo Workspace
launcher-command-pin-here-synonyms = pin, fissa, blocca, tieni, solo qui, questo workspace
launcher-command-pin-here-description = Trasforma la scheda in un pin sopra le schede, solo in questo Workspace
launcher-command-unpin = Sposta questo pin nei Preferiti
launcher-command-unpin-synonyms = rilascia, unpin, rimuovi pin, preferito
launcher-command-unpin-description = Togli il pin e conserva la pagina nei Preferiti
launcher-command-add-favorite = Aggiungi ai Preferiti
launcher-command-add-favorite-synonyms = segnalibro, bookmark, stella, preferito, salva pagina
launcher-command-add-favorite-description = Salva la pagina nei tuoi Preferiti
launcher-command-manage-favorites = Gestisci Preferiti
launcher-command-manage-favorites-synonyms = segnalibri, bookmarks, organizza, modifica preferiti, libreria
launcher-command-manage-favorites-description = Sposta, rinomina ed elimina più Preferiti insieme
launcher-command-copy-address = Copia indirizzo
launcher-command-copy-address-synonyms = url, link, copia link, collegamento
launcher-command-copy-address-description = Copia negli appunti l’indirizzo della pagina
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Indirizzo copiato
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Indirizzi copiati
launcher-command-copy-clean-address = Copia indirizzo pulito
launcher-command-copy-clean-address-synonyms = url, link, copia link, link pulito, ripulisci, tracciamento, tracking, utm
launcher-command-copy-clean-address-description = Copia l’indirizzo della pagina senza parametri di tracciamento
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Indirizzo pulito copiato
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Indirizzi puliti copiati
launcher-command-copy-markdown-link = Copia link Markdown
launcher-command-copy-markdown-link-synonyms = md, link, copia link, titolo
launcher-command-copy-markdown-link-description = Copia il titolo e l’indirizzo della pagina come link Markdown
launcher-command-unload-tab = Sospendi questa scheda
launcher-command-unload-tab-synonyms = scarica, memoria, libera, sospensione, sleep, unload, suspend
launcher-command-unload-tab-description = Libera la memoria della scheda finché non torni alla scheda
launcher-command-keep-tab-loaded = Mantieni attiva questa scheda
launcher-command-keep-tab-loaded-synonyms = mantieni caricata, non sospendere, sempre attiva, memoria, sfondo, background
launcher-command-keep-tab-loaded-description = Impedisci a { -brand-short-name } di sospendere la scheda
launcher-command-let-tab-unload = Consenti la sospensione di questa scheda
launcher-command-let-tab-unload-synonyms = mantieni attiva, mantieni caricata, sospendi, sospensione, memoria, scarica, sleep
launcher-command-let-tab-unload-description = Lascia che { -brand-short-name } sospenda la scheda per risparmiare memoria
launcher-command-duplicate = Duplica scheda
launcher-command-duplicate-synonyms = copia scheda, clona, scheda, tab
launcher-command-duplicate-description = Apri una seconda copia della pagina in una nuova scheda
launcher-command-archive = Archivia questa scheda
launcher-command-archive-synonyms = metti via, inattiva, più tardi, dopo
launcher-command-archive-description = Sposta la scheda in Cronologia › Schede archiviate
launcher-command-reopen-tab = Riapri scheda chiusa
launcher-command-reopen-tab-synonyms = annulla chiusura, ripristina scheda, scheda chiusa
launcher-command-reopen-tab-description = Riporta indietro l’ultima scheda che hai chiuso
launcher-command-mute = Disattiva audio nella scheda
launcher-command-mute-synonyms = suono, audio, silenzia, muto, mute
launcher-command-mute-description = Disattiva l’audio della scheda
launcher-command-unmute = Attiva audio nella scheda
launcher-command-unmute-synonyms = suono, audio, unmute
launcher-command-unmute-description = Riattiva l’audio della scheda
launcher-command-reader-view = Modalità lettura
launcher-command-reader-view-synonyms = lettura, articolo, leggi, reader
launcher-command-reader-view-description = Mostra l’articolo senza il resto del sito intorno
launcher-command-split-with = Dividi con…
launcher-command-split-with-synonyms = split, affianca, fianco a fianco, riquadro, schermo diviso
launcher-command-split-with-description = Mostra la scheda accanto a un’altra scheda in uno Split
launcher-command-close-split = Chiudi Split
launcher-command-close-split-synonyms = separa, annulla split, termina split
launcher-command-close-split-description = Separa lo Split in schede singole
launcher-command-swap-panes = Scambia riquadri
launcher-command-swap-panes-synonyms = inverti, capovolgi, split
launcher-command-swap-panes-description = Scambia i lati su cui si trovano le due schede dello Split
launcher-command-toggle-panel = Mostra o nascondi il pannello del Workspace
launcher-command-toggle-panel-synonyms = barra laterale, sidebar, pannello, pannello del workspace, schede
launcher-command-toggle-panel-description = Mostra o nascondi l’elenco delle tue schede a lato della finestra
launcher-command-enter-full-screen = Attiva schermo intero
launcher-command-enter-full-screen-synonyms = fullscreen, schermo intero, presentazione
launcher-command-enter-full-screen-description = Riempi tutto lo schermo con la finestra
launcher-command-exit-full-screen = Esci da schermo intero
launcher-command-exit-full-screen-synonyms = fullscreen, schermo intero, esci, ripristina
launcher-command-exit-full-screen-description = Riporta la finestra alle dimensioni che aveva prima dello schermo intero
launcher-command-create-markup = Crea Markup
launcher-command-create-markup-synonyms = markup, annota, annotazioni, evidenzia, nota, note, commento, attività, to-do, todo, da fare, feedback
launcher-command-create-markup-description = Evidenzia il testo e appunta attività e commenti a questa pagina
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Link copiato con le note di Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Questa pagina ha troppe note o risposte per essere condivisa
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } può condividere fino a { $notes } note e { $replies } risposte per pagina.
launcher-command-exit-markup = Esci da Markup
launcher-command-exit-markup-synonyms = markup, annota, annotazioni, fatto, esci
launcher-command-exit-markup-description = Smetti di aggiungere Markup a questa pagina
launcher-command-enter-zero-g = Attiva Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, barra degli indirizzi fluttuante, immersivo, senza distrazioni, concentrazione, focus, vetro
launcher-command-enter-zero-g-description = Nascondi il pannello del Workspace e fai fluttuare la barra degli indirizzi sopra la pagina
launcher-command-exit-zero-g = Esci da Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, barra degli indirizzi fluttuante, esci, ripristina, barra degli strumenti
launcher-command-exit-zero-g-description = Rimetti la barra degli strumenti e il pannello del Workspace com’erano prima di Zero-G
launcher-command-site-privacy = Privacy e sicurezza
launcher-command-site-privacy-synonyms = sito, elementi traccianti, tracker, permessi, scudo, protezioni
launcher-command-site-privacy-description = Guarda che cosa blocca { -brand-short-name } sul sito e cambia le protezioni del sito
launcher-command-site-settings = Impostazioni del sito
launcher-command-site-settings-synonyms = permessi, fotocamera, microfono, posizione, notifiche, media, riproduzione automatica, autoplay, javascript
launcher-command-site-settings-description = Scegli che cosa può usare il sito, come la fotocamera e la tua posizione
launcher-command-style-site = Applica Colorshift a questo sito
launcher-command-style-site-synonyms = colorshift, stile, boost, colori, tema scuro, dark mode, carattere, font, tema, aspetto
launcher-command-style-site-description = Cambia i colori e i caratteri del sito
launcher-command-clear-site-data = Cancella i dati del sito
launcher-command-clear-site-data-synonyms = cookie, cookies, disconnetti, esci, dimentica sito
launcher-command-clear-site-data-description = Elimina i cookie e i dati salvati del sito
launcher-command-block-javascript = Blocca JavaScript
launcher-command-block-javascript-description = Impedisci l’esecuzione degli script sul sito
launcher-command-allow-javascript = Consenti JavaScript
launcher-command-allow-javascript-description = Lascia che gli script vengano di nuovo eseguiti sul sito
launcher-command-javascript-synonyms = js, script, scripts, javascript
launcher-command-give-back = Restituisci il Workspace
launcher-command-give-back-synonyms = agente, agent, restituisci il controllo
launcher-command-give-back-description = Ridai il Workspace all’agente a cui avevi tolto il controllo
launcher-command-agent-settings = Impostazioni di accesso degli agenti
launcher-command-agent-settings-synonyms = agenti, agents, mcp, associazione, pairing
launcher-command-agent-settings-description = Attiva l’accesso degli agenti, connetti app di IA e scegli che cosa può fare ogni agente associato
launcher-command-settings-general = Impostazioni generali
launcher-command-settings-general-description = Imposta { -brand-short-name } come browser predefinito e cambia pagina iniziale, lingue e prestazioni
launcher-command-settings-appearance = Impostazioni dell’aspetto
launcher-command-settings-appearance-description = Cambia il tema, la disposizione della finestra, la barra degli indirizzi, lo zoom, i caratteri e il contrasto
launcher-command-settings-tabs = Impostazioni delle schede
launcher-command-settings-tabs-description = Cambia quando vengono archiviate le schede inattive e come passi da una scheda all’altra
launcher-command-settings-links = Impostazioni dei link
launcher-command-settings-links-description = Scegli dove si aprono i link provenienti da altre app e quelli nelle pagine
launcher-command-settings-search = Impostazioni di ricerca e Launcher
launcher-command-settings-search-description = Scegli il motore di ricerca e che cosa suggerisce il Launcher
launcher-command-settings-downloads = Impostazioni dei download
launcher-command-settings-downloads-description = Scegli dove vengono salvati i file e che cosa apre ogni tipo di file
launcher-command-settings-privacy = Impostazioni di privacy e protezione
launcher-command-settings-privacy-description = Cambia il blocco di pubblicità ed elementi traccianti, la protezione dal fingerprinting e le connessioni sicure
launcher-command-settings-history = Impostazioni di cronologia e dati
launcher-command-settings-history-description = Scegli che cosa ricorda { -brand-short-name } e cancella cookie e dati dei siti
launcher-command-settings-passwords = Impostazioni delle password
launcher-command-settings-passwords-description = Scegli il gestore di password e gestisci le chiavi di sicurezza
launcher-command-settings-sites = Impostazioni dei siti
launcher-command-settings-sites-description = Guarda e cambia che cosa può usare ogni sito
launcher-command-settings-sync = Impostazioni di sincronizzazione e dispositivi
launcher-command-settings-sync-description = Sincronizza i tuoi Workspace e guarda i tuoi dispositivi
launcher-command-settings-keyboard = Impostazioni delle scorciatoie da tastiera
launcher-command-settings-keyboard-description = Guarda e cambia le scorciatoie da tastiera di { -brand-short-name }
launcher-command-settings-synonyms = preferenze, opzioni, preferences, options
launcher-command-downloads = Download
launcher-command-downloads-synonyms = file, scaricati, scaricamenti
launcher-command-downloads-description = Guarda i file che hai scaricato
launcher-command-extensions = Estensioni
launcher-command-extensions-synonyms = componenti aggiuntivi, add-on, addon, plugin
launcher-command-extensions-description = Aggiungi, rimuovi e configura le tue estensioni
launcher-command-new-peek = Nuova finestra Peek
launcher-command-new-peek-synonyms = Peek, usa e getta, temporanea
launcher-command-new-peek-description = Apri un Peek vuoto per una pagina che non vuoi tenere in un Workspace
launcher-command-private-window = Nuova finestra anonima
launcher-command-private-window-synonyms = incognito, navigazione anonima, privata, private
launcher-command-private-window-description = Naviga senza conservare cronologia o cookie dopo la chiusura della finestra
launcher-command-print = Stampa
launcher-command-print-synonyms = stampante
launcher-command-print-description = Invia la pagina a una stampante
launcher-command-save-pdf = Salva come PDF
launcher-command-save-pdf-synonyms = pdf, esporta
launcher-command-save-pdf-description = Apri l’anteprima di stampa, impostata per salvare la pagina come PDF
launcher-command-screenshot = Cattura schermata
launcher-command-screenshot-synonyms = cattura, screenshot, istantanea
launcher-command-screenshot-description = Cattura tutta la pagina o una sua parte come immagine
launcher-command-translate = Traduci testo
launcher-command-translate-synonyms = lingua, traduzione
launcher-command-translate-description = Apri una scheda che traduce il testo che digiti o incolli
launcher-command-clear-history = Cancella cronologia
launcher-command-clear-history-synonyms = elimina cronologia, dimentica, cache, cookie, cookies
launcher-command-clear-history-description = Scegli quale cronologia, quali cookie e quale cache eliminare
launcher-command-restart = Riavvia { -brand-short-name }
launcher-command-restart-synonyms = riavvio, rilancia, reboot
launcher-command-restart-description = Chiudi e riapri { -brand-short-name } con le tue schede
launcher-command-inspect = Analizza pagina
launcher-command-inspect-synonyms = devtools, strumenti di sviluppo, ispeziona, inspector
launcher-command-inspect-description = Apri gli strumenti di sviluppo sulla pagina
launcher-command-view-source = Visualizza sorgente pagina
launcher-command-view-source-synonyms = sorgente, codice, html
launcher-command-view-source-description = Mostra l’HTML della pagina
launcher-command-color-picker = Selettore colore
launcher-command-color-picker-synonyms = colore, contagocce, color picker
launcher-command-color-picker-description = Preleva un colore da qualsiasi punto della pagina
launcher-command-history = Cronologia
launcher-command-history-synonyms = visitate, pagine passate, archivio
launcher-command-history-description = Cerca tra le pagine che hai visitato

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Scegli un Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Scegli una scheda
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Schede
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Corrente
launcher-choice-new-workspace = Nuovo Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Nuovo Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Indietro
    .title = Indietro

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Apri
launcher-hint-search = Cerca
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Apri in nuova scheda
launcher-hint-search-new-tab = Cerca in nuova scheda
launcher-hint-switch-tab = Passa alla scheda
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Passa a { $workspace }
launcher-hint-pin = Vai al pin
launcher-hint-favorite = Vai al preferito
launcher-hint-run = Esegui
launcher-hint-choose = Scegli
launcher-hint-move-here = Sposta qui
launcher-hint-split = Dividi
launcher-hint-create = Crea
# On the answer card, which Enter copies.
launcher-hint-copy = Copia
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Usa

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Scegli
launcher-foot-open = Apri
launcher-foot-new-tab = Nuova scheda
launcher-foot-new-peek = Nuovo Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Apri Workspace in nuova finestra
launcher-foot-split = Dividi
launcher-foot-split-with-tab = Dividi con questa scheda
launcher-foot-remove = Rimuovi
launcher-foot-runs-anywhere = Esegue questo comando da qualsiasi punto
launcher-foot-no-shortcut = Nessuna scorciatoia
launcher-foot-opens-list = Apre un elenco
launcher-foot-back = Indietro
launcher-foot-close = Chiudi
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Altri formati
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Calcoli recenti

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Copia
    .aria-label = Copia risultato
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Copiato
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Completa il calcolo per aggiornare il risultato

# The small labels of the answer's other forms.
launcher-answer-form-hex = Esadecimale
launcher-answer-form-binary = Binario
launcher-answer-form-fraction = Frazione
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Arrotondato
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Sci
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Settimane
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Giorni feriali

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Lunghezza
launcher-answer-kind-mass = Peso
launcher-answer-kind-speed = Velocità
launcher-answer-kind-angle = Angolo
launcher-answer-kind-force = Forza
launcher-answer-kind-temperature = Temperatura
launcher-answer-kind-timezone = Fuso orario
launcher-answer-kind-data = Dimensione dei dati

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] giorno
       *[other] giorni
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } settimana
       *[other] { $weeks } settimane
    }, { $days ->
        [one] { $days } giorno
       *[other] { $days } giorni
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, nel Workspace di { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Cerca, vai a una scheda o esegui un comando

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Apri il Launcher
launcher-keys-new-tab = Apri in una nuova scheda
launcher-keys-new-peek = Apri in un Peek
launcher-keys-split = Apri accanto a questa scheda in uno Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Suggerimento: premi <kbd>{ $key }</kbd> per cercare, passare a un’altra scheda o eseguire un comando.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Scegli che cosa elenca il Launcher mentre digiti, e quante righe per ogni sezione. Trascina una riga per cambiare l’ordine.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Righe di { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } invia ciò che digiti al tuo motore di ricerca predefinito.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Cose che { -brand-short-name } può fare, come Nuovo Workspace o Copia indirizzo pulito.
# The switch under Search suggestions.
launcher-settings-private = Mostra i suggerimenti di ricerca anche nelle finestre anonime
