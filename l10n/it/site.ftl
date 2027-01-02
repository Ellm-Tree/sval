# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Non sicuro
site-protection-label-dangerous = Sito pericoloso

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Protezioni attive
site-protection-name-off = Protezioni disattivate per questo sito
site-protection-name-trackers =
    Protezioni: { $trackers ->
        [one] { $trackers } elemento tracciante bloccato
       *[other] { $trackers } elementi traccianti bloccati
    }
site-protection-name-ads =
    Protezioni: { $ads ->
        [one] { $ads } pubblicità bloccata
       *[other] { $ads } pubblicità bloccate
    }
site-protection-name-trackers-ads =
    Protezioni: { $trackers ->
        [one] { $trackers } elemento tracciante
       *[other] { $trackers } elementi traccianti
    } e { $ads ->
        [one] { $ads } pubblicità
       *[other] { $ads } pubblicità
    } bloccati
site-protection-name-fingerprinters =
    Protezioni: { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter neutralizzato
       *[other] { $fingerprinters } fingerprinter neutralizzati
    }
site-protection-name-trackers-fingerprinters =
    Protezioni: { $trackers ->
        [one] { $trackers } elemento tracciante bloccato
       *[other] { $trackers } elementi traccianti bloccati
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter neutralizzato
       *[other] { $fingerprinters } fingerprinter neutralizzati
    }
site-protection-name-ads-fingerprinters =
    Protezioni: { $ads ->
        [one] { $ads } pubblicità bloccata
       *[other] { $ads } pubblicità bloccate
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter neutralizzato
       *[other] { $fingerprinters } fingerprinter neutralizzati
    }
site-protection-name-trackers-ads-fingerprinters =
    Protezioni: { $trackers ->
        [one] { $trackers } elemento tracciante
       *[other] { $trackers } elementi traccianti
    } e { $ads ->
        [one] { $ads } pubblicità
       *[other] { $ads } pubblicità
    } bloccati, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter neutralizzato
       *[other] { $fingerprinters } fingerprinter neutralizzati
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Connessione non sicura. { $protections }
site-protection-name-mixed = Alcune parti di questa pagina non sono sicure. { $protections }
site-protection-name-exception = Hai scelto di considerare attendibile il certificato di questo sito. { -brand-short-name } non è riuscito a verificare il certificato. { $protections }
site-protection-name-dangerous = Sito pericoloso. { -brand-short-name } ha bloccato questo sito.
site-protection-name-cert-error = Errore del certificato. { -brand-short-name } non ha caricato la pagina.
site-protection-name-https-only-error = Connessione non sicura. { -brand-short-name } non ha caricato la pagina.
site-protection-name-net-error = Pagina non caricata.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Violazione di dati a { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Le protezioni si applicano solo ai siti web.
site-protection-internal-extension-name = { $extension }, pagina di un’estensione. Le protezioni si applicano solo ai siti web.
site-protection-internal-file-name = File locale. Le protezioni si applicano solo ai siti web.
site-protection-internal-sval-name = Pagina di { -brand-short-name }. Le protezioni si applicano solo ai siti web.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Non è un sito web
site-protection-internal-extension-status = Pagina di un’estensione
site-protection-internal-extension-line = Da un’estensione
site-protection-internal-file-title = File locale
site-protection-internal-file-status = Su questo dispositivo
site-protection-internal-file-line = Un file su questo dispositivo
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Pagina propria di { -brand-short-name }
site-protection-internal-sval-line = Integrata in { -brand-short-name }
site-protection-internal-well = Il blocco e i controlli del sito non si applicano alle pagine proprie di { -brand-short-name }, ai file locali o alle estensioni. Niente in questa pagina raggiunge la rete, a meno che non sia tu a chiederlo.
site-protection-internal-well-other = Questa pagina non ha un indirizzo web, quindi il blocco e i controlli del sito non si applicano.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Protezioni
# The line under the site's name.
site-protection-status-on = Protezioni attive
site-protection-status-off = Protezioni disattivate per questo sito
site-protection-status-not-loaded = Pagina non caricata
# The button that goes back from a list or from the connection's details.
site-protection-back = Indietro
site-protection-footer-sync = Le tue scelte si sincronizzano su tutti i tuoi dispositivi.
site-protection-footer-private = Le scelte fatte nelle finestre anonime durano finché non le chiudi, e non vengono mai sincronizzate.
# A link to Settings' list of sites.
site-protection-manage-sites = Gestisci siti

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = In questa pagina
# The heading while protections are off for the site.
site-protection-rows-allowed = Consentiti in questa pagina
site-protection-list-trackers = Elementi traccianti bloccati
site-protection-list-trackers-on = Elementi traccianti bloccati su { $site }
site-protection-list-ads = Pubblicità bloccate
site-protection-list-ads-on = Pubblicità bloccate su { $site }
site-protection-list-fingerprinting = Fingerprinting neutralizzato
site-protection-list-fingerprinting-on = Fingerprinting neutralizzato su { $site }
site-protection-list-allowed = Elementi traccianti caricati
site-protection-list-allowed-on = Elementi traccianti caricati su { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas ha dato risposte false
site-protection-false-fonts = I caratteri hanno dato risposte false
site-protection-false-canvas-fonts = Canvas e caratteri hanno dato risposte false
site-protection-list-empty = Al momento niente in questa pagina.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Altro
# The button that copies a listed site's addresses.
site-protection-list-copy = Copia

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Scelte
site-protection-switches-site = Questo sito
site-protection-switches-note = Le modifiche ricaricano la scheda
site-protection-main = Protezioni
site-protection-main-site = Protezioni per questo sito
site-protection-main-sub = Blocca elementi traccianti e pubblicità e contrasta il fingerprinting.
site-protection-fp = Protezione dal fingerprinting
site-protection-fp-sub = Disattiva per lasciare che il sito legga i valori reali del tuo dispositivo.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Attiva per mantenere la protezione completa su questo sito.
site-protection-fp-private-fix = Le finestre anonime usano sempre la correzione di Mozilla su questo sito, quindi qui non puoi attivare la protezione completa.
site-protection-fp-private = Una finestra anonima non può disattivare da sola la protezione dal fingerprinting. Disattiva invece tutte le protezioni per questo sito.
site-protection-compat = La correzione di Mozilla indebolisce la protezione su questo sito, quindi il sito può riconoscere più facilmente il tuo dispositivo.

## The connection's line in the protection panel

site-connection-line-secure = Connessione sicura
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Il tuo software di sicurezza o il reparto IT può vedere questo sito
site-connection-line-blocked-parts = { -brand-short-name } ha bloccato parti non sicure di questa pagina
site-connection-line-associated = Aperta da un’altra pagina
site-connection-line-http = Connessione non sicura
site-connection-line-mixed = Alcune parti di questa pagina non sono sicure
site-connection-line-exception = Eccezione per il certificato
site-connection-line-cert-error = Errore del certificato
site-connection-line-https-only-error = Connessione non sicura
site-connection-line-dangerous = Sito pericoloso
site-connection-line-net-error = Non connesso
site-connection-line-local = Nessuna connessione da mostrare
site-connection-note-custom-root = I software antivirus e i luoghi di lavoro controllano spesso i siti web in questo modo.
site-connection-note-blocked-parts = Questa pagina ha cercato di caricare alcune parti in un modo che altri avrebbero potuto manomettere, quindi { -brand-short-name } le ha bloccate. Se qualcosa nella pagina non funziona, probabilmente il motivo è questo.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Questa connessione non è privata
site-connection-card-http-body = Tutto ciò che digiti qui, come password o numeri di carta, può essere letto o modificato da altri sulla rete.
site-connection-card-mixed-title = Alcune parti di questa pagina non sono private
site-connection-card-mixed-body = Alcune immagini o contenuti multimediali di questa pagina vengono caricati senza crittografia, quindi altri sulla rete possono vederli o modificarli.
site-connection-card-exception-title = Hai scelto di considerare attendibile questo certificato
site-connection-card-exception-body = { -brand-short-name } non è riuscito a verificare chi gestisce questo sito.
site-connection-card-cert-error-title = { -brand-short-name } non ha caricato questa pagina
site-connection-card-cert-error-body = { -brand-short-name } non è riuscito a verificare il certificato di questo sito. Qualcuno potrebbe fingere di essere il sito.
site-connection-card-https-only-error-title = { -brand-short-name } non ha caricato questa pagina
site-connection-card-https-only-error-body = Questo sito non offre una connessione sicura, e la Modalità solo HTTPS è attiva.
site-connection-card-dangerous-title = { -brand-short-name } ha bloccato questo sito
site-connection-card-dangerous-body = Questo sito è segnalato perché ruba informazioni o installa software dannoso.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Connessione sicura
site-connection-view-secure-sub = Questo è { $site }, e ciò che invii è crittografato.
site-connection-view-mixed-title = Alcune parti di questa pagina non sono sicure
site-connection-view-mixed-sub = La pagina è crittografata, ma alcune immagini o contenuti multimediali non lo sono.
site-connection-view-exception-title = Consideri attendibile questo certificato
site-connection-view-exception-sub = { -brand-short-name } non è riuscito a verificare il certificato. Hai aggiunto un’eccezione per questo sito.
site-connection-view-http-title = Connessione non sicura
site-connection-view-http-sub = { $site } non usa HTTPS. Tutto ciò che invii può essere letto sulla rete.
site-connection-view-cert-error-title = Errore del certificato
site-connection-view-cert-error-sub = { -brand-short-name } non è riuscito a verificare il certificato di questo sito, quindi non ha caricato la pagina.
site-connection-view-https-only-error-title = Connessione non sicura
site-connection-view-https-only-error-sub = { $site } non ha una versione sicura, quindi { -brand-short-name } non ha aperto il sito.
site-connection-view-dangerous-title = Sito pericoloso
site-connection-view-dangerous-sub = Questo sito è segnalato come dannoso, quindi { -brand-short-name } non lo ha caricato.
# Opens the page's details in a window of their own.
site-connection-more = Ulteriori informazioni
# Under "More information": the name of the window that opens.
site-connection-more-sub = Informazioni sulla pagina

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Verificato come
site-cert-not-verified = Non verificato
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (verificato nell’UE)
site-cert-issued-by = Emesso da
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (autofirmato)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (installato su questo dispositivo)
# The dates the certificate is good for.
site-cert-valid = Validità
site-cert-encryption = Crittografia
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Nessuna
site-cert-remove-exception = Rimuovi eccezione per il certificato
site-cert-remove-exception-hint = { -brand-short-name } ti avviserà di nuovo e interromperà il caricamento di questo sito.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Solo HTTPS su questo sito
site-https-only-note = Disattivato perché hai creato un’eccezione. Attiva per provare prima HTTPS. Ricarica la scheda.
site-https-only-note-private = Disattivato perché hai creato un’eccezione per questo sito. Una finestra anonima non può rimuovere l’eccezione.
site-https-only-note-saved = Disattivato per questo sito su ogni dispositivo. Attiva per vedere di nuovo l’avviso. Ricarica la scheda.
site-https-only-open = Apri il sito
site-https-only-always-devices = Apri sempre su tutti i tuoi dispositivi
site-https-only-always = Apri sempre questo sito senza avviso

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Questo sito ha subito una violazione di dati
site-breach-meta-accounts = { $month } · { $accounts } account
site-breach-body = Se hai un account qui, cambiane la password.
site-breach-body-exposed = Dati esposti: { $classes }. Se hai un account qui, cambiane la password.
site-breach-source = Dati di { $source }
site-breach-dismiss = Chiudi

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Impostazioni del sito
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Impostazioni del sito. Questo sito ha un Colorshift.
site-controls-remove-name = Rimuovi da questo sito
site-controls-remove-count =
    { $count ->
        [one] Rimuovi da questo sito ({ $count } regola che rimuove elementi qui)
       *[other] Rimuovi da questo sito ({ $count } regole che rimuovono elementi qui)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Rimuovi da questo sito: attivo. Fai clic per uscire.
site-controls-remove-off-private = Rimuovi da questo sito (non disponibile nelle finestre anonime)
site-controls-remove-off-no-site = Rimuovi da questo sito (solo sui siti web)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } tagliati fino al ricaricamento)
site-controls-snip-on = Snip: attivo. Fai clic per uscire.
site-controls-snip-off-no-site = Snip (solo sui siti web)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (non disponibile in questa pagina)
site-controls-markup-on = Markup: attivo. Fai clic per uscire.
site-controls-colorshift-name = Applica Colorshift a questo sito
site-controls-colorshift-off-private = Applica Colorshift a questo sito (non disponibile nelle finestre anonime)
site-controls-colorshift-off-no-site = Applica Colorshift a questo sito (solo sui siti web)
site-controls-clean-address-name = Copia indirizzo pulito

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video e audio
site-controls-media-sharing-screen = Video e audio: in riproduzione. Non puoi interrompere video e audio mentre questa pagina condivide il tuo schermo.
site-controls-media-using-device = Video e audio: in riproduzione. Non puoi interrompere video e audio mentre questa pagina usa la fotocamera o il microfono.
site-controls-media-allowed-visit = Video e audio: consentiti per questa visita. Fai clic per interrompere.
site-controls-media-allowed-always = Video e audio: sempre consentiti su questo sito. Fai clic per interrompere.
site-controls-media-allowed = Video e audio: consentiti. Fai clic per interrompere.
site-controls-media-asked =
    { $what ->
        [video] Video e audio: questa pagina ha cercato di riprodurre un video. Fai clic per consentire per questa visita.
        [audio] Video e audio: questa pagina ha cercato di riprodurre un audio. Fai clic per consentire per questa visita.
       *[media] Video e audio: questa pagina ha cercato di riprodurre contenuti multimediali. Fai clic per consentire per questa visita.
    }
site-controls-media-stopped-visit = Video e audio: interrotti per questa visita. Fai clic per consentire per questa visita.
site-controls-media-blocked-always = Video e audio: mai consentiti su questo sito. Fai clic per consentire per questa visita.
site-controls-media-blocked = Video e audio: bloccati. Fai clic per consentire per questa visita.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } vuole riprodurre un video.
        [audio] { $host } vuole riprodurre un audio.
       *[media] { $host } vuole riprodurre contenuti multimediali.
    }
site-media-ask-allow-visit = Consenti per questa visita
site-media-ask-allow-visit-accesskey = C
site-media-ask-block-visit = Non consentire per questa visita
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Consenti sempre
site-media-ask-allow-always-accesskey = S

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Fotocamera
site-kind-microphone = Microfono
site-kind-screen = Schermo
site-kind-geo = Posizione
site-kind-xr = Visore VR
site-kind-serial = Dispositivo seriale
site-kind-desktop-notification = Notifiche
site-kind-persistent-storage = Archiviazione
site-kind-storage-access = Cookie
# Stands for a kind that has no name of its own.
site-kind-other = Permesso

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Fotocamera: in uso. Fai clic per disattivarla.
site-controls-live-camera-muted = Fotocamera: disattivata. Fai clic per riattivarla.
site-controls-live-microphone = Microfono: in uso. Fai clic per disattivarlo.
site-controls-live-microphone-muted = Microfono: disattivato. Fai clic per riattivarlo.
site-controls-live-screen = Stai condividendo lo schermo. Fai clic per interrompere o cambiare.
site-controls-live-xr = Visore VR: in uso. Fai clic per le impostazioni del sito.
site-controls-live-serial = Dispositivo seriale: in uso. Fai clic per le impostazioni del sito.
site-controls-location-asking = Posizione: questo sito la sta chiedendo. La richiesta è aperta.
site-controls-location-waiting = Posizione: questo sito la sta chiedendo. Fai clic per rispondere.
site-controls-location-live = Posizione: in uso. Fai clic per bloccare la posizione su questo sito e ricaricare la pagina.
site-controls-location-blocked = Posizione: bloccata. Questa pagina ha cercato di usare la tua posizione. Fai clic per consentire la posizione su questo sito e ricaricare la pagina.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: richiesta da questo sito. La richiesta è aperta.
site-controls-ask-waiting = { $name }: richiesta da questo sito. Fai clic per rispondere.
site-controls-ask-blocked = { $name }: blocco attivo su questo sito. Questa pagina ha cercato di usare il permesso. Fai clic per le impostazioni del sito.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Impostazioni del sito
# Under the site's name at the top of the menu.
site-menu-status = Impostazioni del sito
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Ricarica la scheda
# A button on a row that puts the row's button beside the address.
site-menu-pin = Aggiungi alla barra degli indirizzi
site-menu-unpin = Rimuovi dalla barra degli indirizzi
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Una finestra anonima non può cambiare questa impostazione.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = In uso adesso
site-menu-sharing-screen = Condivisione di uno schermo
site-menu-sharing-window = Condivisione di una finestra
site-menu-sharing-tab = Condivisione di una scheda
site-menu-stop = Interrompi
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Interrompi condivisione
site-menu-mute = Disattiva
site-menu-unmute = Riattiva
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Disattiva fotocamera
site-menu-unmute-camera = Riattiva fotocamera
site-menu-mute-microphone = Disattiva microfono
site-menu-unmute-microphone = Riattiva microfono

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Cambia i colori, il tema e il carattere di questo sito
site-menu-colorshift-off-private = Non disponibile nelle finestre anonime, perché Colorshift salva le tue modifiche.
site-menu-address-heading = Indirizzo
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Senza i parametri di tracciamento
site-menu-clean-address-untracked = Nessun parametro di tracciamento noto a { -brand-short-name }
site-menu-markup-heading = Markup
site-menu-markup-create = Crea Markup
site-menu-markup-exit = Esci da Markup
site-menu-markup-sub = Evidenziazioni, attività e commenti su questa pagina
site-menu-markup-off = Non puoi usare Markup su questa pagina

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elementi
site-menu-remove-label = Rimuovi da questo sito…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Rimuovi un elemento…
site-menu-remove-sub = A ogni visita
site-menu-remove-off-private = Non disponibile nelle finestre anonime, perché rimuovere un elemento salva una regola.
site-menu-snip-label = Snip…
site-menu-snip-sub = Fino al ricaricamento

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Regole di rimozione per questo sito
site-rules-label-scope = Regole di rimozione per { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Vedi tutte e { $count } in Impostazioni
site-rules-manage = Gestisci in Impostazioni
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Al momento non rimuove niente in questa pagina
        [one] Rimuove { $count } elemento in questa pagina
       *[other] Rimuove { $count } elementi in questa pagina
    }
site-rule-stops-download = Impedisce un download su questo sito
site-rule-turned-off-on = Disattivata su { $host }
site-rule-set-for-site = Impostata per tutto il sito
site-rule-set-for-scope = Impostata per { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Elimina questa regola
site-rule-delete-named = Elimina questa regola: { $rule }
site-rule-delete-or-turn-on = Elimina o riattiva questa regola
site-rule-delete-or-turn-on-named = Elimina o riattiva questa regola: { $rule }
site-rule-delete-or-turn-off = Elimina o disattiva questa regola
site-rule-delete-or-turn-off-named = Elimina o disattiva questa regola: { $rule }
site-rule-delete-for-site = Elimina la regola per tutto il sito
site-rule-delete-for-scope = Elimina la regola per { $scope }
site-rule-turn-on-for = Riattiva la regola per { $host }
site-rule-turn-off-on = Disattiva la regola su { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video e audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video e audio su questo sito
site-menu-media-label-scope = Video e audio su { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript su questo sito
site-menu-javascript-label-scope = JavaScript su { $scope }
site-menu-javascript-on = JavaScript è attivo
site-menu-javascript-off = JavaScript è disattivato
site-menu-javascript-note = Disattivare JavaScript compromette il funzionamento di alcuni siti.
site-menu-javascript-private = Una finestra anonima non può cambiare questa impostazione.
site-menu-links-heading = Link
site-menu-keep-links = Mantieni i link in questa scheda
site-menu-keep-links-note = I link tra le pagine di { $scope } non possono aprire una nuova scheda o finestra.
site-menu-compatibility-heading = Compatibilità
site-menu-identify-as-chrome = Identifica come Chrome
site-menu-identify-as-chrome-note = Dice a questo sito che stai usando Chrome. Alcuni siti bloccano gli altri browser o non funzionano bene con gli altri browser.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Ripristina
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Permessi
site-menu-permissions-scope = Questi permessi valgono solo per { $host }.
site-menu-storage-grants-heading = Siti incorporati che possono mantenere il tuo accesso su questo sito
# The permission to open one kind of link in another app.
site-permission-open-links = Aprire i link { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Cancella { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = In uso
site-permission-allowed-visit = Consentito per questa visita
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } bloccate in questa pagina

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Cancella cookie e dati del sito
site-menu-clear-data-title = Cancellare cookie e dati del sito per { $site }?
site-menu-clear-data-body = Verrai disconnesso da questo sito e la scheda verrà ricaricata.
site-menu-clear-data-cancel = Annulla
site-menu-clear-data-go = Cancella e ricarica

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Solo questo indirizzo
site-scope-wide-sub = Tutto il sito

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Ciò che non è impostato per { $name } segue tutto il sito.
site-scope-follows-host = Ciò che non è impostato per la porta { $port } segue { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Le impostazioni per { $name } valgono per ogni indirizzo sotto { $name }. Ciò che non è impostato per { $name } segue tutto il sito.
site-scope-covers-port = Le impostazioni per { $name } valgono solo per la porta { $port }. Ciò che non è impostato per la porta { $port } segue { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] { $host } mantiene la propria scelta per: { $list }.
       *[other] { $host } mantiene le proprie scelte per: { $list }.
    }
site-scope-kind-style = stile
site-scope-kind-fingerprinting = fingerprinting
site-scope-kind-protections = protezioni
site-scope-kind-javascript = JavaScript
site-scope-kind-links = link
site-scope-kind-identify-as-chrome = Identifica come Chrome
site-scope-kind-media = video e audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Consenti
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Consenti per la sessione
site-permission-block = Blocca
site-permission-ask = Chiedi
# The permission that lets a site offer to install an extension.
site-permission-install = Installare estensioni

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Può installare estensioni
site-permission-install-blocked = Non può installare estensioni
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: consentito
        [session] { $label }: consentito per la sessione
        [ask] { $label }: chiedi sempre
       *[blocked] { $label }: bloccato
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } su { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (predefinito)

## Whether a site may play video and audio by itself

site-media-allow = Consenti sempre
site-media-ask = Chiedi prima
site-media-block = Nega sempre

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Applica Colorshift a questo sito…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Ti permette di cambiare l’aspetto del sito. Le modifiche si sincronizzano su tutti i tuoi dispositivi.
site-style-close = Chiudi
site-style-reset = Ripristina
site-style-cancel = Annulla
site-style-save = Salva
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Questo sito ha un Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Colore
site-style-wheel-line = Trascina il punto grande per colorare la pagina. Più il punto è lontano dal centro, più la tinta è intensa.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Colori chiari
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Colori scuri
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Rosso, intensità { $strength } percento
        [orange] Arancione, intensità { $strength } percento
        [yellow] Giallo, intensità { $strength } percento
        [green] Verde, intensità { $strength } percento
        [teal] Verde acqua, intensità { $strength } percento
        [blue] Blu, intensità { $strength } percento
        [purple] Viola, intensità { $strength } percento
       *[pink] Rosa, intensità { $strength } percento
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Rosso
        [orange] Arancione
        [yellow] Giallo
        [green] Verde
        [teal] Verde acqua
        [blue] Blu
        [purple] Viola
       *[pink] Rosa
    }
site-style-tint-none = Nessuna tinta
site-style-contrast = Contrasto
site-style-brightness = Luminosità
site-style-saturation = Saturazione
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Nessuna modifica
site-style-adjustment-more = { $percent } percento in più
site-style-adjustment-less = { $percent } percento in meno

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Tema
site-style-theme-auto = Automatico
site-style-theme-light = Chiaro
site-style-theme-dark = Scuro
site-style-font = Carattere
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Carattere: { $font }
# The page's own font.
site-style-font-original = Originale
site-style-font-system = Sistema
site-style-font-serif = Con grazie
site-style-font-mono = Monospazio
# A font that is easy to read.
site-style-font-readable = Leggibile

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Tinta rossa
        [orange] Tinta arancione
        [yellow] Tinta gialla
        [green] Tinta verde
        [teal] Tinta verde acqua
        [blue] Tinta blu
        [purple] Tinta viola
       *[pink] Tinta rosa
    }
site-style-summary-contrast-first = Contrasto { $value }
site-style-summary-contrast = contrasto { $value }
site-style-summary-brightness-first = Luminosità { $value }
site-style-summary-brightness = luminosità { $value }
site-style-summary-saturation-first = Saturazione { $value }
site-style-summary-saturation = saturazione { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Tema chiaro
       *[dark] Tema scuro
    }
site-style-summary-theme =
    { $theme ->
        [light] tema chiaro
       *[dark] tema scuro
    }
site-style-summary-font-first =
    { $font ->
        [system] Carattere di sistema
        [serif] Carattere con grazie
        [mono] Carattere monospazio
       *[readable] Carattere leggibile
    }
site-style-summary-font =
    { $font ->
        [system] carattere di sistema
        [serif] carattere con grazie
        [mono] carattere monospazio
       *[readable] carattere leggibile
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Fai clic su ciò che vuoi rimuovere
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Scegli
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Rimuovi: { $element }
site-picker-snip-title = Fai clic su ciò che vuoi tagliare
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Taglia
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Taglia: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Immagine
site-picker-element-link = Link
site-picker-element-frame = Riquadro
site-picker-element-video = Video
site-picker-element-audio = Audio
site-picker-element-sidebar = Barra laterale
site-picker-element-navigation = Navigazione
site-picker-element-header = Intestazione
site-picker-element-footer = Piè di pagina
site-picker-element-section = Sezione
site-picker-element-button = Pulsante
site-picker-element-dialog = Finestra di dialogo
# Any other element.
site-picker-element-box = Blocco

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Rimuovi da questo sito
# The card's title, and the button that saves the rule.
site-picker-remove-from = Rimuovi da { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Rimuovi da
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Quanto rimuovere
site-picker-count =
    { $count ->
        [one] Rimuove { $count } elemento in questa pagina
       *[other] Rimuove { $count } elementi in questa pagina
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Impedisci anche il download
site-picker-download-sub-image = L’immagine non verrà caricata affatto su questo sito.
site-picker-download-sub-frame = Il riquadro non verrà caricato affatto su questo sito.
site-picker-download-sub-video = Il video non verrà caricato affatto su questo sito.
site-picker-download-sub-audio = L’audio non verrà caricato affatto su questo sito.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Salvato in I miei filtri. Si sincronizza sui tuoi dispositivi.
site-picker-cancel = Annulla
site-picker-remove = Rimuovi

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Rimosso da { $site }
site-picker-snipped = Tagliato. Ricaricando la pagina l’elemento ritorna.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Rimuovi da questo sito non è disponibile qui.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Dimenticare { $site }?
# The list of parts follows.
site-forget-body = In ogni Workspace, verranno cancellati:
# The button that forgets the site.
site-forget-ok = Dimentica { $site }
site-forget-cancel = Annulla
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Su ogni dispositivo
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Su questo dispositivo
site-forget-foot = { -brand-short-name } rimuove le parti sincronizzate anche dagli altri tuoi dispositivi. Dopo aver dimenticato { $site } non puoi annullare l’operazione.
site-forget-foot-unsynced = { -brand-short-name } rimuove le parti sincronizzate anche dagli altri tuoi dispositivi. Dopo aver dimenticato { $site } non puoi annullare l’operazione. Parte della cronologia di { $site } può restare sugli altri tuoi dispositivi.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Impostazioni per questo sito
site-forget-part-exceptions = Eccezioni al fingerprinting
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Regole sugli elementi rimossi
site-forget-part-favorites = Preferiti e pin
site-forget-part-archive = Schede archiviate
site-forget-part-history = Cronologia
site-forget-part-downloads = Download
site-forget-part-data = Cookie e dati del sito
site-forget-part-caches = Cache
site-forget-part-permissions = Permessi
site-forget-part-cert-exceptions = Eccezioni per i certificati
# The settings saved for single addresses of the site.
site-forget-part-hosts = Impostazioni per indirizzi di { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } visita
       *[other] { $count } visite
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } host
       *[other] { $count } host
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Solo cookie
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Conteggio in corso…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Una parte di { $site } non è stata dimenticata
        [2] Due parti di { $site } non sono state dimenticate
        [3] Tre parti di { $site } non sono state dimenticate
        [4] Quattro parti di { $site } non sono state dimenticate
        [5] Cinque parti di { $site } non sono state dimenticate
        [6] Sei parti di { $site } non sono state dimenticate
        [7] Sette parti di { $site } non sono state dimenticate
        [8] Otto parti di { $site } non sono state dimenticate
        [9] Nove parti di { $site } non sono state dimenticate
        [10] Dieci parti di { $site } non sono state dimenticate
       *[other] { $count } parti di { $site } non sono state dimenticate
    }
site-forget-failed-reason = { -brand-short-name } non è riuscito a scrivere sul disco.
site-forget-try-again = Riprova

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafica
site-fp-canvas-noise-label = Rumore su canvas
site-fp-canvas-noise-note = Aggiunge un lieve rumore alle immagini che i siti rileggono da un canvas. Gli editor di immagini possono mostrare minime variazioni di colore.
site-fp-webgl-bucket-label = Raggruppamento dei produttori WebGL
site-fp-webgl-bucket-note = Dichiara la tua scheda grafica come una famiglia comune. Alcuni giochi potrebbero scegliere una qualità inferiore.
site-fp-webgpu-flag-label = Indicatore di fallback WebGPU nascosto
site-fp-webgpu-flag-note = Nasconde se WebGPU viene eseguito via software. I siti potrebbero provare una grafica che il tuo dispositivo non riesce a eseguire velocemente.
site-fp-webgpu-timestamps-label = Query di timestamp WebGPU nascoste
site-fp-webgpu-timestamps-note = Nasconde i tempi precisi della GPU. Gli strumenti di profilazione della GPU perdono i tempi esatti.
site-fp-canvas-3p-label = Letture di canvas di terze parti bloccate
site-fp-canvas-3p-note = I riquadri incorporati non possono leggere le immagini dei canvas. Mappe, captcha o editor incorporati potrebbero non funzionare.
site-fp-webgl-fixed-label = Stringhe WebGL fisse
site-fp-webgl-fixed-note = Ogni { -brand-short-name } dichiara le stesse stringhe grafiche. I siti 3D potrebbero scegliere shader sbagliati o rifiutarsi di funzionare.
site-fp-gl-limits-label = Limiti WebGL e WebGPU uniformati
site-fp-gl-limits-note = Dichiara limiti grafici comuni. I siti 3D più esigenti potrebbero ridurre i dettagli o non funzionare.
site-fp-gl-noise-label = Rumore sulla rilettura WebGL
site-fp-gl-noise-note = Aggiunge rumore ai pixel riletti da WebGL. Le schermate degli strumenti 3D potrebbero apparire sgranate.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Caratteri e testo
site-fp-lang-fonts-label = Solo caratteri dei pacchetti lingua
site-fp-lang-fonts-note = I siti vedono solo i caratteri forniti con le lingue del tuo sistema. I caratteri che hai installato non compaiono.
site-fp-math-label = Risultati matematici standard
site-fp-math-note = Le funzioni matematiche danno gli stessi risultati su ogni dispositivo. Gli strumenti scientifici potrebbero differire nell’ultima cifra.
site-fp-emoji-label = Carattere emoji incluso
site-fp-emoji-note = Le emoji usano il carattere proprio di { -brand-short-name }, uguale su ogni dispositivo. Le emoji hanno un aspetto diverso da quelle del tuo sistema, e le più recenti potrebbero comparire nello stile del sistema.
site-fp-generics-label = Famiglie generiche di caratteri limitate
site-fp-generics-note = Serif, sans-serif e monospace corrispondono a caratteri fissi. Le pagine potrebbero apparire più semplici del previsto.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Aspetto
site-fp-accent-label = Colore di accento del sistema nascosto
site-fp-accent-note = I siti ricevono un colore di accento standard. I controlli dei moduli non corrisponderanno al colore del tuo sistema.
site-fp-a11y-hidden-label = Trasparenza ridotta e colori invertiti nascosti
site-fp-a11y-hidden-note = I siti non possono sapere che queste impostazioni di sistema sono attive, quindi non si adatteranno alle impostazioni.
site-fp-srgb-label = sRGB e gamma standard
site-fp-srgb-note = Dichiara uno schermo standard. Le immagini HDR e ad ampia gamma cromatica vengono mostrate con colori standard.
site-fp-sys-colours-label = Colori di sistema sostitutivi
site-fp-sys-colours-note = I siti ricevono colori di sistema standard. Alcuni controlli potrebbero non essere in linea con il tema.
site-fp-motion-label = Riduzione del movimento e contrasto nascosti
site-fp-motion-note = I siti non possono vedere che hai chiesto meno movimento o più contrasto. Se hai bisogno di meno movimento o di più contrasto, lascia disattivata questa opzione, perché i siti non rispetteranno nessuna delle due impostazioni.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Schermo e finestra
site-fp-size-label = Dimensioni dello schermo arrotondate
site-fp-size-note = Dichiara lo schermo come una dimensione comune, pari o superiore a quella reale. Le finestre pop-up potrebbero aprirsi leggermente fuori posto.
site-fp-avail-label = Schermo disponibile
site-fp-avail-note = Dichiara lo schermo disponibile come l’intero schermo. Le finestre pop-up potrebbero aprirsi leggermente fuori posto.
site-fp-outer-label = Dimensioni esterne della finestra
site-fp-outer-note = Dichiara la finestra come la pagina più una barra degli strumenti standard. Le finestre pop-up dimensionate in base alla finestra potrebbero risultare leggermente sfalsate.
site-fp-pos-label = Posizione della finestra 0,0
site-fp-pos-note = I siti vedono la finestra in alto a sinistra. Le finestre pop-up posizionate accanto alla finestra potrebbero finire altrove.
site-fp-depth-label = Profondità di colore
site-fp-depth-note = Dichiara la profondità di colore dichiarata dalla maggior parte degli schermi sul tuo sistema. Nessun problema noto.
site-fp-size-tight-label = Dimensioni dello schermo arrotondate di più
site-fp-size-tight-note = Dichiara lo schermo come una delle poche dimensioni molto comuni, pari o superiore a quella reale. Le finestre pop-up potrebbero aprirsi ancora più fuori posto.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Aggiunge margini in modo che la pagina abbia una dimensione comune. Vedrai delle bande intorno alle pagine.
site-fp-dpr-label = Rapporto pixel del dispositivo fisso
site-fp-dpr-note = Dichiara una scala dello schermo pari a 2 con zoom normale. Testo e immagini potrebbero apparire leggermente sfocati.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, video e contenuti multimediali
site-fp-audio-noise-label = Rumore audio
site-fp-audio-noise-note = Aggiunge una variazione impercettibile all’audio che i siti analizzano o elaborano offline. Gli strumenti audio potrebbero misurare livelli appena più bassi.
site-fp-voices-label = Solo voci predefinite del sistema
site-fp-voices-note = La lettura ad alta voce usa le voci del tuo sistema per la tua lingua. Le voci che hai aggiunto, o quelle per altre lingue, non vengono proposte.
site-fp-vstats-label = Statistiche sui fotogrammi video
site-fp-vstats-note = Nasconde il conteggio dei fotogrammi persi. I siti di streaming potrebbero scegliere la qualità in modo meno preciso.
site-fp-merr-label = Testo degli errori multimediali
site-fp-merr-note = Gli errori multimediali danno messaggi generici. I lettori potrebbero mostrare errori meno utili.
site-fp-captions-label = Caricamento dei sottotitoli
site-fp-captions-note = I file dei sottotitoli vengono caricati come gli altri contenuti della pagina. I sottotitoli di alcuni lettori potrebbero non comparire.
site-fp-devices-label = Elenco dispositivi costante prima del permesso
site-fp-devices-note = I siti vedono una fotocamera e un microfono finché non consenti quel tipo di dispositivo. I selettori di dispositivi mostrano l’elenco completo di un tipo solo dopo che lo hai consentito.
site-fp-hwdec-label = Decodifica hardware e DRM uniformati
site-fp-hwdec-note = Dichiara una decodifica video standard e nasconde il DRM hardware. I servizi di streaming potrebbero scegliere una qualità o una risoluzione inferiore.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Lingua e regione
site-fp-all-languages-label = Comunica ai siti tutte le tue lingue
site-fp-all-languages-note = Permette ai siti di proporre le altre tue lingue, e ti rende più facile da tracciare. Finché è disattivata, i siti vedono solo la tua prima lingua.
site-fp-tz-label = Fuso orario falsificato
site-fp-tz-note = Dichiara UTC come tuo fuso orario. Calendari e siti di prenotazione potrebbero mostrare orari sbagliati.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware e dispositivi
site-fp-real-cores-label = Dichiara il numero reale di core della CPU
site-fp-real-cores-note = Le app web pesanti potrebbero funzionare più velocemente, e diventi più facile da tracciare. Finché è disattivata, ogni sito vede un numero diverso, compreso tra la metà e la totalità dei tuoi core.
site-fp-touch-label = Punti di tocco ridotti
site-fp-touch-note = Dichiara il supporto al tocco come sì o no. Nessun problema noto.
site-fp-radius-label = Raggio e forza del tocco azzerati
site-fp-radius-note = Nasconde la dimensione e la pressione del dito. Le app di disegno perdono la pressione del tocco.
site-fp-pdf-label = Indicatore del visualizzatore PDF
site-fp-pdf-note = I siti vedono sempre un visualizzatore PDF integrato. Nessun problema noto.
site-fp-gp-id-label = ID generici dei gamepad
site-fp-gp-id-note = I gamepad standard dichiarano un nome generico. Un gioco potrebbe non mostrare il nome del tuo controller.
site-fp-perm-states-label = Stati dei permessi
site-fp-perm-states-note = I permessi che blocchi per ogni sito risultano come non ancora richiesti. Un sito potrebbe chiedere un permesso che blocchi ovunque.
site-fp-gp-block-label = Gamepad bloccati
site-fp-gp-block-note = I siti non possono usare i gamepad. I giochi nel browser non vedranno il tuo controller.
site-fp-pen-label = Pressione e inclinazione della penna uniformate
site-fp-pen-note = Le penne dichiarano pressione e inclinazione fisse. Le app di disegno perdono la pressione della penna.
site-fp-kb-label = Layout di tastiera falsificato
site-fp-kb-note = Dichiara un layout di tastiera standard. Giochi e scorciatoie potrebbero mostrare i tasti sbagliati.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Temporizzazione
site-fp-timers-label = Timer meno precisi
site-fp-timers-note = Arrotonda i timer in modo più grossolano. Animazioni, giochi e benchmark potrebbero andare a scatti.
site-fp-fps-label = Limite di 60 Hz
site-fp-fps-note = Limita le animazioni a 60 fotogrammi al secondo. Gli schermi ad alta frequenza di aggiornamento appaiono meno fluidi.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Rete
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (chiamate nel browser)
site-fp-webrtc-on-label = Consenti chiamate
site-fp-webrtc-on-note = Chiamate e videochat funzionano. I siti non vedono il tuo indirizzo di rete locale.
site-fp-webrtc-proxy-label = Solo tramite il tuo proxy
site-fp-webrtc-proxy-note = Le chiamate si connettono solo tramite il tuo proxy, e solo quando il servizio offre un relay raggiungibile tramite il proxy. Senza proxy, le chiamate non si connettono.
site-fp-webrtc-off-label = Blocca
site-fp-webrtc-off-note = I siti non possono usare WebRTC. Chiamate e videochat nel browser non funzioneranno.
site-fp-rtc-proxy-label = WebRTC non aggira mai un proxy
site-fp-rtc-proxy-note = Anche le chiamate passano dal tuo proxy. Dietro un proxy le chiamate potrebbero connettersi più lentamente.
site-fp-partition-label = Connessioni tramite proxy partizionate
site-fp-partition-note = Ogni sito ha le proprie connessioni tramite proxy. Le pagine potrebbero caricarsi leggermente più lentamente.
site-fp-prefetch-label = Precaricamento disattivato
site-fp-prefetch-note = { -brand-short-name } non carica i link prima che tu faccia clic. Le pagine potrebbero aprirsi un attimo dopo.
site-fp-encrypted-dns-label = DNS crittografato
site-fp-encrypted-dns-note = { -brand-short-name } cerca i siti tramite un resolver crittografato. I filtri del router smettono di funzionare, e lo stesso vale per un nome sulla tua rete di casa o di lavoro finché non lo aggiungi in DNS sicuro › Nomi interni.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Segnali di privacy
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Chiede ai siti di non vendere né condividere i tuoi dati. In alcuni luoghi la legge impone ai siti di rispettare la richiesta.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Chiede ai siti di non tracciarti. Nulla obbliga i siti a rispettare la richiesta, e pochi lo fanno.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Compatibilità
site-fp-moz-compat-label = Correzioni di compatibilità di Mozilla
site-fp-moz-compat-note = Indebolisce la protezione sui siti di Google e di Bing, seguendo un elenco pubblicato da Mozilla. Questo può migliorare il funzionamento di quei siti, che però possono anche riconoscere più facilmente il tuo dispositivo.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Il sito legge le immagini di canvas e WebGL senza rumore.
site-fp-exception-fonts-label = Caratteri installati
site-fp-exception-fonts-note = Il sito vede i caratteri che hai installato.
site-fp-exception-voices-label = Tutte le voci di sintesi vocale
site-fp-exception-voices-note = Il sito può leggere ad alta voce con ogni voce del tuo sistema.
site-fp-exception-languages-label = Tutte le tue lingue
site-fp-exception-languages-note = Il sito vede ogni lingua che hai impostato.
site-fp-exception-gpu-timing-label = Query di timestamp WebGPU
site-fp-exception-gpu-timing-note = Il sito può misurare con precisione i tempi del lavoro della GPU.
site-fp-exception-audio-label = Hardware audio standard
site-fp-exception-audio-note = Il sito vede una frequenza di campionamento, una latenza di uscita e un numero di canali standard.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Le eccezioni al fingerprinting funzionano solo per i siti con un nome di dominio. Un indirizzo come questo non può averne.
