# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Rodzaj
feeds-kind-group = Grupa
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed to grupa, która sama się wypełnia: każdy obserwowany wpis, pull request lub issue dostaje własną kartę.{ " " }
feeds-about-learn-more = Więcej informacji

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Usługa
feeds-address-label = Adres kanału
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Serwer
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Pokazuj
feeds-search-label = Wyszukiwanie
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Typ
feeds-token-label = Token dostępu
# A button that opens the service's page for making an access token.
feeds-token-page = Otwórz stronę tokenów
# The label of the menu of the lengths of time below.
feeds-every-label = Odświeżaj co
feeds-hide-read = Ukrywaj przeczytane wpisy

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Prośby o review
feeds-preset-my-pull-requests = Moje pull requesty
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Moje merge requesty
feeds-preset-assigned-to-me = Przypisane do mnie
feeds-preset-mentions = Wzmianki
feeds-show-custom = Własne wyszukiwanie

## The kind of item a custom search finds

feeds-type-pulls = Pull requesty
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requesty
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } minutę
    [few] { $minutes } minuty
   *[many] { $minutes } minut
}
feeds-every-hours = { $hours ->
    [one] { $hours } godzinę
    [few] { $hours } godziny
   *[many] { $hours } godzin
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Wpisz wyrażenia wyszukiwania GitHuba, na przykład is:issue is:open label:bug albo is:pr is:open author:@me.
feeds-search-note-words = Wpisz szukane słowa, na przykład crash.
feeds-token-note-github = Użyj tokenu typu fine-grained z dostępem do odczytu issues i pull requestów.
feeds-token-note-forgejo = Token potrzebuje uprawnień read:issue i read:repository.
feeds-token-note-gitlab = Token potrzebuje zakresu read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Nazwa użytkownika i hasło
feeds-user-label = Nazwa użytkownika
feeds-password-label = Hasło
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Zachowano na tym urządzeniu
feeds-sign-in-insecure = { -brand-short-name } nie może się zalogować do kanału, którego adres zaczyna się od http://, ponieważ { -brand-short-name } wysyła nazwę użytkownika i hasło tylko przez https://.
feeds-sign-in-forget = Usuń zachowane dane logowania

## What a field still lacks, shown under the field

feeds-error-address-missing = Wpisz adres kanału.
feeds-error-address-scheme = Wpisz adres, który zaczyna się od http:// lub https://.
feeds-error-server = Wpisz samą nazwę serwera, na przykład codeberg.org.
feeds-error-search = Wpisz wyszukiwanie.
feeds-error-token = Wklej token dostępu.
