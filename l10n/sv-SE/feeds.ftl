# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Typ
feeds-kind-group = Grupp
feeds-kind-feed = Satellitflöde
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Ett Satellitflöde är en grupp som fyller sig själv med en flik för varje inlägg, pull request eller issue som flödet följer.{ " " }
feeds-about-learn-more = Läs mer

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Tjänst
feeds-address-label = Flödets adress
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Visa
feeds-search-label = Sökning
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Typ
feeds-token-label = Åtkomsttoken
# A button that opens the service's page for making an access token.
feeds-token-page = Öppna sidan för token
# The label of the menu of the lengths of time below.
feeds-every-label = Uppdateringsintervall
feeds-hide-read = Dölj inlägg när du har läst dem

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Granskningsförfrågningar
feeds-preset-my-pull-requests = Mina pull requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Mina merge requests
feeds-preset-assigned-to-me = Tilldelade till mig
feeds-preset-mentions = Omnämnanden
feeds-show-custom = Anpassad sökning

## The kind of item a custom search finds

feeds-type-pulls = Pull requests
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requests
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } minut
   *[other] { $minutes } minuter
}
feeds-every-hours = { $hours ->
    [one] { $hours } timme
   *[other] { $hours } timmar
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Skriv söktermer för GitHub, till exempel is:issue is:open label:bug eller is:pr is:open author:@me.
feeds-search-note-words = Skriv ord att söka efter, till exempel crash.
feeds-token-note-github = Använd en fine-grained token med läsåtkomst till issues och pull requests.
feeds-token-note-forgejo = Token behöver read:issue och read:repository.
feeds-token-note-gitlab = Token behöver scopet read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Användarnamn och lösenord
feeds-user-label = Användarnamn
feeds-password-label = Lösenord
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Sparat på den här enheten
feeds-sign-in-insecure = { -brand-short-name } kan inte logga in på ett flöde vars adress börjar med http://, eftersom { -brand-short-name } bara skickar användarnamn och lösenord över https://.
feeds-sign-in-forget = Ta bort sparad inloggning

## What a field still lacks, shown under the field

feeds-error-address-missing = Skriv flödets adress.
feeds-error-address-scheme = Skriv en adress som börjar med http:// eller https://.
feeds-error-server = Skriv bara serverns namn, till exempel codeberg.org.
feeds-error-search = Skriv en sökning.
feeds-error-token = Klistra in en åtkomsttoken.
