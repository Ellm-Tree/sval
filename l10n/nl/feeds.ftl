# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Soort
feeds-kind-group = Groep
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Een Satellite Feed is een groep die zichzelf vult met een tabblad voor elk bericht, elke pull request of elk issue dat de feed volgt.{ " " }
feeds-about-learn-more = Meer info

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Dienst
feeds-address-label = Feedadres
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Tonen
feeds-search-label = Zoeken
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Type
feeds-token-label = Toegangstoken
# A button that opens the service's page for making an access token.
feeds-token-page = De tokenpagina openen
# The label of the menu of the lengths of time below.
feeds-every-label = Vernieuwen elke
feeds-hide-read = Berichten verbergen nadat u ze hebt gelezen

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Reviewverzoeken
feeds-preset-my-pull-requests = Mijn pull requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Mijn merge requests
feeds-preset-assigned-to-me = Aan mij toegewezen
feeds-preset-mentions = Vermeldingen
feeds-show-custom = Aangepaste zoekopdracht

## The kind of item a custom search finds

feeds-type-pulls = Pull requests
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requests
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } minuut
   *[other] { $minutes } minuten
}
feeds-every-hours = { $hours ->
    [one] { $hours } uur
   *[other] { $hours } uur
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Typ zoektermen van GitHub, zoals is:issue is:open label:bug of is:pr is:open author:@me.
feeds-search-note-words = Typ woorden om te zoeken, zoals crash.
feeds-token-note-github = Gebruik een fine-grained token met leestoegang tot issues en pull requests.
feeds-token-note-forgejo = Het token heeft read:issue en read:repository nodig.
feeds-token-note-gitlab = Het token heeft de scope read_api nodig.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Gebruikersnaam en wachtwoord
feeds-user-label = Gebruikersnaam
feeds-password-label = Wachtwoord
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Opgeslagen op dit apparaat
feeds-sign-in-insecure = { -brand-short-name } kan zich niet aanmelden bij een feed waarvan het adres met http:// begint, omdat { -brand-short-name } een gebruikersnaam en wachtwoord alleen via https:// verzendt.
feeds-sign-in-forget = Opgeslagen aanmelding verwijderen

## What a field still lacks, shown under the field

feeds-error-address-missing = Typ het adres van de feed.
feeds-error-address-scheme = Typ een adres dat met http:// of https:// begint.
feeds-error-server = Typ alleen de naam van de server, zoals codeberg.org.
feeds-error-search = Typ een zoekopdracht.
feeds-error-token = Plak een toegangstoken.
