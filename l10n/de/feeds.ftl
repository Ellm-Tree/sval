# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Art
feeds-kind-group = Gruppe
feeds-kind-feed = Satelliten-Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Ein Satelliten-Feed ist eine Gruppe, die sich selbst füllt: Für jeden Beitrag, jeden Pull Request und jedes Issue im Feed kommt ein Tab hinzu.{ " " }
feeds-about-learn-more = Weitere Informationen

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Dienst
feeds-address-label = Feed-Adresse
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Anzeigen
feeds-search-label = Suche
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Typ
feeds-token-label = Zugriffstoken
# A button that opens the service's page for making an access token.
feeds-token-page = Token-Seite öffnen
# The label of the menu of the lengths of time below.
feeds-every-label = Aktualisierungsintervall
feeds-hide-read = Gelesene Beiträge ausblenden

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Review-Anfragen
feeds-preset-my-pull-requests = Meine Pull Requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Meine Merge Requests
feeds-preset-assigned-to-me = Mir zugewiesen
feeds-preset-mentions = Erwähnungen
feeds-show-custom = Benutzerdefinierte Suche

## The kind of item a custom search finds

feeds-type-pulls = Pull Requests
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge Requests
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } Minute
   *[other] { $minutes } Minuten
}
feeds-every-hours = { $hours ->
    [one] { $hours } Stunde
   *[other] { $hours } Stunden
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Geben Sie GitHub-Suchbegriffe ein, zum Beispiel is:issue is:open label:bug oder is:pr is:open author:@me.
feeds-search-note-words = Geben Sie Wörter ein, nach denen gesucht werden soll, zum Beispiel Absturz.
feeds-token-note-github = Verwenden Sie ein Fine-grained-Token mit Lesezugriff auf Issues und Pull Requests.
feeds-token-note-forgejo = Das Token benötigt read:issue und read:repository.
feeds-token-note-gitlab = Das Token benötigt den Scope read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Benutzername und Passwort
feeds-user-label = Benutzername
feeds-password-label = Passwort
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Auf diesem Gerät gespeichert
feeds-sign-in-insecure = { -brand-short-name } kann sich nicht bei einem Feed anmelden, dessen Adresse mit http:// beginnt, weil { -brand-short-name } Benutzername und Passwort nur über https:// sendet.
feeds-sign-in-forget = Gespeicherte Anmeldedaten löschen

## What a field still lacks, shown under the field

feeds-error-address-missing = Geben Sie die Adresse des Feeds ein.
feeds-error-address-scheme = Geben Sie eine Adresse ein, die mit http:// oder https:// beginnt.
feeds-error-server = Geben Sie nur den Namen des Servers ein, zum Beispiel codeberg.org.
feeds-error-search = Geben Sie eine Suche ein.
feeds-error-token = Fügen Sie ein Zugriffstoken ein.
