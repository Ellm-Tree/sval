# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Impostazioni predefinite per ogni sito
settings-sites-defaults-description = Un sito segue queste impostazioni predefinite finché non fai una scelta per quel sito.
settings-sites-defaults-javascript = Esegui JavaScript su ogni sito
settings-sites-defaults-javascript-description = Il pulsante JavaScript accanto alla barra degli indirizzi attiva o disattiva JavaScript per un singolo sito.
settings-sites-defaults-media = Video e audio che partono da soli
settings-sites-defaults-permissions = Permessi

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } conserva le scelte fatte per ogni sito in questa finestra anonima finché non chiudi la finestra.
# The accessible name of the list.
settings-sites-list-label = I tuoi siti
# The heading over the list of sites.
settings-sites-heading = I tuoi siti
settings-sites-search = Trova un sito
settings-sites-add = Aggiungi sito
settings-sites-empty-title = Ancora nessun sito
settings-sites-empty-body = Un sito compare in elenco quando fai una scelta per quel sito, oppure quando { -brand-short-name } conserva su questo dispositivo il livello di zoom, la lingua del controllo ortografico, la cartella di caricamento, i cookie o altri dati del sito.
settings-sites-empty-body-private = Un sito compare in elenco quando fai una scelta per quel sito in questa finestra.
settings-sites-no-match-title = Nessun sito corrisponde a “{ $typed }”
settings-sites-no-match-body = Controlla l’ortografia, oppure prova con un’altra parola.
settings-sites-no-kind-title = Nessun sito di questo tipo
settings-sites-no-kind-body = Scegli un altro tipo di sito da mostrare.
settings-sites-show-all = Mostra tutti i siti
settings-sites-show-more = Mostra altri { $count }
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Mostra
settings-sites-filter-all = Tutti i siti
settings-sites-filter-off = Tutte le protezioni disattivate
settings-sites-filter-fingerprinting = Protezione dal fingerprinting disattivata
settings-sites-filter-exceptions = Eccezioni al fingerprinting
settings-sites-filter-hidden = Elementi rimossi
settings-sites-filter-js-allow = JavaScript consentito
settings-sites-filter-js-block = JavaScript bloccato
settings-sites-filter-permissions = Con permessi
settings-sites-filter-extensions = Con interruttori delle estensioni
settings-sites-filter-media =
    { $choice ->
        [allow] Video e audio: Consenti sempre
        [ask] Video e audio: Chiedi prima
       *[block] Video e audio: Nega sempre
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Tutte le protezioni attive
settings-sites-protections-full = Tutte le protezioni attive, senza la correzione di Mozilla
settings-sites-protections-fingerprinting = Protezione dal fingerprinting disattivata
settings-sites-protections-off = Tutte le protezioni disattivate

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Sito o indirizzo
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Aggiungi un sito
settings-sites-add-empty = Digita un sito, oppure incolla un indirizzo.
settings-sites-add-invalid = Inserisci un sito come ebay.co.uk, oppure incolla un indirizzo.
settings-sites-add-covers = Le impostazioni per { $site } valgono per ogni indirizzo di { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Eccezioni al fingerprinting: { $list }
settings-sites-differs-insecure = Si apre senza avviso quando il sito non è sicuro
settings-sites-differs-media =
    { $choice ->
        [allow] Video e audio: consenti sempre
        [ask] Video e audio: chiedi prima
       *[block] Video e audio: nega sempre
    }
settings-sites-differs-js-allow = JavaScript consentito
settings-sites-differs-js-block = JavaScript bloccato
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } elemento rimosso
       *[other] { $count } elementi rimossi
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name }: attiva
       *[off] { $name }: disattivata
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } elemento di nuovo visibile
       *[other] { $count } elementi di nuovo visibili
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Impostazioni solo per indirizzi di questo sito
settings-sites-remove = Rimuovi
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Rimuovi le scelte per { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Riporta { $site } alle impostazioni predefinite. Cookie e accessi restano.
settings-sites-remove-title-host = Rimuove le scelte per { $host }. Tutto torna a dipendere da { $site }.
settings-sites-remove-title-with-hosts = Riporta { $site } alle impostazioni predefinite. Gli indirizzi di { $site } mantengono le proprie scelte. Cookie e accessi restano.
# The status line once a site's choices are removed.
settings-sites-removed = Rimozione di { $site } completata.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Rimuovere le scelte per { $site }?
settings-sites-reset-body =
    { $count ->
        [one] Le scelte per { $site } tornano alle impostazioni predefinite, e { -brand-short-name } elimina da I miei filtri la regola sugli elementi rimossi di { $site }.
       *[other] Le scelte per { $site } tornano alle impostazioni predefinite, e { -brand-short-name } elimina da I miei filtri le { $count } regole sugli elementi rimossi di { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Le scelte e le eccezioni al fingerprinting per { $site } tornano alle impostazioni predefinite, e { -brand-short-name } elimina da I miei filtri la regola sugli elementi rimossi di { $site }.
       *[other] Le scelte e le eccezioni al fingerprinting per { $site } tornano alle impostazioni predefinite, e { -brand-short-name } elimina da I miei filtri le { $count } regole sugli elementi rimossi di { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Rimuovi ed elimina { $count } regola
       *[other] Rimuovi ed elimina { $count } regole
    }
settings-sites-reset-keeps = Cookie, accessi e dati del sito restano. Non vieni disconnesso.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Impedisce un download
settings-sites-hidden-show = Mostra di nuovo
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Mostra di nuovo { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Apri in I miei filtri

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } e { $count } altra scelta
       *[other] { $first } e altre { $count } scelte
    }
settings-sites-page-stored-zoom-first = Zoom al { $percent }%
settings-sites-page-stored-zoom-later = zoom al { $percent }%
settings-sites-page-stored-spellcheck-first = Controllo ortografico in { $language }
settings-sites-page-stored-spellcheck-later = controllo ortografico in { $language }
settings-sites-page-stored-upload-first = Cartella di caricamento ricordata
settings-sites-page-stored-upload-later = cartella di caricamento ricordata
settings-sites-page-stored-data-first = { $size } di dati del sito
settings-sites-page-stored-data-later = con { $size } di dati del sito
settings-sites-page-stored-cookies-first = Cookie
settings-sites-page-stored-cookies-later = con cookie
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Siti
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Impostazioni
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Altro
# The accessible name of that button.
settings-sites-page-more-label = Altro per questo sito
# The menu's item.
settings-sites-page-add-address-item = Aggiungi un indirizzo…
settings-sites-page-private-note = Le modifiche a questo sito durano finché non chiudi questa finestra anonima
settings-sites-page-nothing-saved = Non c’è niente di salvato per { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Si applica a
settings-sites-page-scope-whole = Tutto il sito
# The last choice in that menu.
settings-sites-page-scope-add-address = Aggiungi un indirizzo…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Indirizzo di { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Aggiungi un indirizzo
settings-sites-page-add-address-covers-host = I permessi vengono salvati solo per { $address }. Le altre impostazioni valgono per { $host }.
settings-sites-page-add-address-covers-site = I permessi vengono salvati solo per { $address }. Le altre impostazioni valgono per tutto il sito.
settings-sites-page-add-address-empty = Digita un indirizzo di { $site }.
settings-sites-page-add-address-invalid = Inserisci un indirizzo di { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Tutto il sito
settings-sites-page-whole-note = Queste impostazioni valgono per ogni indirizzo di { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Per { $host }
settings-sites-page-host-note = Ciò che non è impostato per { $host } segue tutto il sito.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Predefinito
settings-sites-page-protections = Protezioni
settings-sites-page-protections-description = Le protezioni bloccano elementi traccianti e pubblicità e contrastano il fingerprinting.
settings-sites-page-media = Video e audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Predefinito per tutti i siti: Consenti sempre
        [ask] Predefinito per tutti i siti: Chiedi prima
       *[block] Predefinito per tutti i siti: Nega sempre
    }
settings-sites-page-exceptions = Eccezioni al fingerprinting
settings-sites-page-exceptions-description = Gli script in questo elenco possono leggere dettagli del tuo dispositivo.
settings-sites-page-exceptions-protection-off = La protezione dal fingerprinting è disattivata per questo sito, che quindi può leggere ogni valore.
settings-sites-page-exceptions-private = Le finestre anonime non possono conservare eccezioni al fingerprinting.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Consentito
settings-sites-page-javascript-blocked = Bloccato
settings-sites-page-javascript-default-allowed = Predefinito per tutti i siti: consentito
settings-sites-page-javascript-default-blocked = Predefinito per tutti i siti: bloccato
settings-sites-page-keep-links = Mantieni i link in questa scheda
settings-sites-page-keep-links-description = I link tra le pagine di { $site } non possono aprire una nuova scheda o finestra.
settings-sites-page-identify-as-chrome = Identifica come Chrome
settings-sites-page-identify-as-chrome-description = Dice a questo sito che stai usando Chrome. Alcuni siti bloccano gli altri browser o non funzionano bene con gli altri browser. Questa modifica ricarica le schede aperte del sito.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Estensioni

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Permessi
settings-sites-page-permissions-description = Valgono in ogni Workspace.
settings-sites-page-permissions-none = Nessun permesso salvato per { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } sulle pagine { $scheme }
settings-sites-page-permission-name-address = { $label } per { $address }
settings-sites-page-permission-name-scheme-address = { $label } sulle pagine { $scheme } per { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Predefinito ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Consenti
settings-sites-page-cookie-block = Blocca
settings-sites-page-permission-granted-by-default = { -brand-short-name } lo concede per impostazione predefinita
settings-sites-page-permission-cookie-exception = Un’eccezione alla tua impostazione dei cookie

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Elementi rimossi
settings-sites-page-hidden-every-port = Gli elementi rimossi restano rimossi su ogni porta di { $host }.
settings-sites-page-hidden-empty-title = Ancora niente di rimosso
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Le parti di questo sito che rimuovi con Rimuovi da questo sito compaiono qui.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } segue anche { $count } regola valida per tutto il sito.
       *[other] { $host } segue anche { $count } regole valide per tutto il sito.
    }
settings-sites-page-markup = Note di Markup
settings-sites-page-markup-empty-title = Nessuna nota di Markup
settings-sites-page-markup-empty-body = Le note che scrivi con Markup sulle pagine di questo sito compaiono qui.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } nota
       *[other] { $count } note
    }
settings-sites-page-markup-open = Apri
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Apri { $page }
settings-sites-page-markup-clear = Cancella le note di Markup
settings-sites-page-markup-clear-title = Cancellare le note di Markup su { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } nota e le relative risposte verranno eliminate da tutti i dispositivi.
       *[other] { $count } note e le relative risposte verranno eliminate da tutti i dispositivi.
    }
settings-sites-page-markup-clear-confirm = Cancella
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Rimuovi
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Rimosso
settings-sites-page-style-undo = Annulla
settings-sites-page-style-inherited-site = { $style }. Questo Colorshift è salvato per tutto il sito.
settings-sites-page-style-inherited-host = { $style }. Questo Colorshift è salvato per { $host }.
settings-sites-page-style-empty-title = Ancora nessun Colorshift
settings-sites-page-style-empty-body = I colori, il tema e il carattere che scegli con Colorshift compaiono qui.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Dati del sito
settings-sites-page-data-reading = Lettura dei dati salvati ancora in corso. Workspace e dimensioni compariranno qui al termine.
settings-sites-page-data-reading-slow = La lettura dei dati salvati sta richiedendo un po’ di tempo.
settings-sites-page-data-empty-title = Nessun cookie o dato del sito
settings-sites-page-data-empty-body = Ciò che questo sito salva su questo dispositivo compare qui.
settings-sites-page-data-shared = Archivio dei cookie condiviso
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Isolato
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace senza nome
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Workspace rimosso
settings-sites-page-data-removed-description = Il Workspace è stato eliminato
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Solo cookie
settings-sites-page-data-clear = Cancella
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Cancella: { $name }
settings-sites-page-data-not-cleared = Non cancellato. { -brand-short-name } non è riuscito a scrivere sul disco.
settings-sites-page-data-clear-again = Riprova
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Riprova a cancellare: { $name }
settings-sites-page-data-clear-everywhere = Cancella ovunque
settings-sites-page-clear-everywhere-title = Cancellare { $site } ovunque?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = La cancellazione ti disconnette da { $site } in ogni Workspace.
settings-sites-page-clear-everywhere-body = La cancellazione ti disconnette da { $site } in ogni Workspace ed elimina i cookie e i dati del sito.
settings-sites-page-clear-everywhere-body-size = La cancellazione ti disconnette da { $site } in ogni Workspace ed elimina { $size } di cookie e dati del sito.
settings-sites-page-clear-everywhere-body-places = La cancellazione ti disconnette da { $site } in ogni Workspace ed elimina i cookie e i dati del sito da: { $places }.
settings-sites-page-clear-everywhere-body-size-places = La cancellazione ti disconnette da { $site } in ogni Workspace ed elimina { $size } di cookie e dati del sito da: { $places }.
settings-sites-page-clear-everywhere-confirm = Cancella e disconnetti
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = l’archivio dei cookie condiviso
settings-sites-page-data-place-removed = un Workspace rimosso

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Dimentica questo sito
settings-sites-page-forget-description = Cancella tutto ciò che { -brand-short-name } conserva per { $site }, in ogni Workspace.
settings-sites-page-forget-nothing = Niente da dimenticare.
settings-sites-page-forget-button = Dimentica…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } è stato dimenticato
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Riprova
