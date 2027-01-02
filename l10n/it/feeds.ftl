# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Tipo
feeds-kind-group = Gruppo
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Un Satellite Feed è un gruppo che si riempie da solo con una scheda per ogni post, pull request o issue che segue.{ " " }
feeds-about-learn-more = Ulteriori informazioni

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Servizio
feeds-address-label = Indirizzo del feed
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Mostra
feeds-search-label = Ricerca
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Tipo
feeds-token-label = Token di accesso
# A button that opens the service's page for making an access token.
feeds-token-page = Apri la pagina dei token
# The label of the menu of the lengths of time below.
feeds-every-label = Aggiorna ogni
feeds-hide-read = Nascondi i post dopo averli letti

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Richieste di revisione
feeds-preset-my-pull-requests = Le mie pull request
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Le mie merge request
feeds-preset-assigned-to-me = Assegnate a me
feeds-preset-mentions = Menzioni
feeds-show-custom = Ricerca personalizzata

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } minuto
   *[other] { $minutes } minuti
}
feeds-every-hours = { $hours ->
    [one] { $hours } ora
   *[other] { $hours } ore
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Digita i termini di ricerca di GitHub, come is:issue is:open label:bug oppure is:pr is:open author:@me.
feeds-search-note-words = Digita le parole da cercare, come crash.
feeds-token-note-github = Usa un token fine-grained con accesso in lettura a issue e pull request.
feeds-token-note-forgejo = Il token richiede read:issue e read:repository.
feeds-token-note-gitlab = Il token richiede l’ambito read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Nome utente e password
feeds-user-label = Nome utente
feeds-password-label = Password
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Salvato su questo dispositivo
feeds-sign-in-insecure = { -brand-short-name } non può accedere a un feed il cui indirizzo inizia con http://, perché { -brand-short-name } invia nome utente e password solo tramite https://.
feeds-sign-in-forget = Elimina l’accesso salvato

## What a field still lacks, shown under the field

feeds-error-address-missing = Digita l’indirizzo del feed.
feeds-error-address-scheme = Digita un indirizzo che inizia con http:// o https://.
feeds-error-server = Digita solo il nome del server, come codeberg.org.
feeds-error-search = Digita una ricerca.
feeds-error-token = Incolla un token di accesso.
