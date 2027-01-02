# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Type
feeds-kind-group = Groupe
feeds-kind-feed = Flux Satellite
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Un flux Satellite est un groupe qui se remplit tout seul, avec un onglet pour chaque article, pull request ou issue que le flux suit.{ " " }
feeds-about-learn-more = En savoir plus

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Service
feeds-address-label = Adresse du flux
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Serveur
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Afficher
feeds-search-label = Recherche
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Catégorie
feeds-token-label = Jeton d’accès
# A button that opens the service's page for making an access token.
feeds-token-page = Ouvrir la page des jetons
# The label of the menu of the lengths of time below.
feeds-every-label = Actualiser toutes les
feeds-hide-read = Masquer les articles une fois lus

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Demandes de revue
feeds-preset-my-pull-requests = Mes pull requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Mes merge requests
feeds-preset-assigned-to-me = Assignées à moi
feeds-preset-mentions = Mentions
feeds-show-custom = Recherche personnalisée

## The kind of item a custom search finds

feeds-type-pulls = Pull requests
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requests
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } minute
   *[other] { $minutes } minutes
}
feeds-every-hours = { $hours ->
    [one] { $hours } heure
   *[other] { $hours } heures
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Saisissez des termes de recherche GitHub, par exemple is:issue is:open label:bug ou is:pr is:open author:@me.
feeds-search-note-words = Saisissez les mots à rechercher, par exemple crash.
feeds-token-note-github = Utilisez un jeton « fine-grained » avec un accès en lecture aux issues et aux pull requests.
feeds-token-note-forgejo = Le jeton a besoin de read:issue et de read:repository.
feeds-token-note-gitlab = Le jeton a besoin de la portée read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Nom d’utilisateur et mot de passe
feeds-user-label = Nom d’utilisateur
feeds-password-label = Mot de passe
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Enregistré sur cet appareil
feeds-sign-in-insecure = { -brand-short-name } ne peut pas se connecter à un flux dont l’adresse commence par http://, car { -brand-short-name } n’envoie un nom d’utilisateur et un mot de passe que via https://.
feeds-sign-in-forget = Supprimer la connexion enregistrée

## What a field still lacks, shown under the field

feeds-error-address-missing = Saisissez l’adresse du flux.
feeds-error-address-scheme = Saisissez une adresse qui commence par http:// ou https://.
feeds-error-server = Saisissez seulement le nom du serveur, par exemple codeberg.org.
feeds-error-search = Saisissez une recherche.
feeds-error-token = Collez un jeton d’accès.
