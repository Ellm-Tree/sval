# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Típus
feeds-kind-group = Csoport
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = A Satellite Feed olyan csoport, amely magától megtelik: minden követett bejegyzés, pull request vagy issue egy-egy lapot kap.{ " " }
feeds-about-learn-more = További tudnivalók

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Szolgáltatás
feeds-address-label = Hírforrás címe
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Kiszolgáló
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Megjelenítés
feeds-search-label = Keresés
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Fajta
feeds-token-label = Hozzáférési token
# A button that opens the service's page for making an access token.
feeds-token-page = A tokenoldal megnyitása
# The label of the menu of the lengths of time below.
feeds-every-label = Frissítés gyakorisága
feeds-hide-read = Bejegyzések elrejtése az elolvasásuk után

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Review-kérések
feeds-preset-my-pull-requests = Saját pull requestek
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Saját merge requestek
feeds-preset-assigned-to-me = Hozzám rendelve
feeds-preset-mentions = Említések
feeds-show-custom = Egyéni keresés

## The kind of item a custom search finds

feeds-type-pulls = Pull requestek
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requestek
feeds-type-issues = Issue-k

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } percenként
   *[other] { $minutes } percenként
}
feeds-every-hours = { $hours ->
    [one] { $hours } óránként
   *[other] { $hours } óránként
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Írjon be GitHub keresési kifejezéseket, például: is:issue is:open label:bug vagy is:pr is:open author:@me.
feeds-search-note-words = Írja be a keresett szavakat, például: crash.
feeds-token-note-github = Használjon finomhangolt (fine-grained) tokent, amely olvasási hozzáférést ad az issue-khoz és a pull requestekhez.
feeds-token-note-forgejo = A tokennek a read:issue és a read:repository jogosultság kell.
feeds-token-note-gitlab = A tokennek a read_api hatókör kell.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Felhasználónév és jelszó
feeds-user-label = Felhasználónév
feeds-password-label = Jelszó
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Mentve ezen az eszközön
feeds-sign-in-insecure = A { -brand-short-name } nem tud bejelentkezni olyan hírforrásba, amelynek a címe http://-rel kezdődik, mert a { -brand-short-name } csak https://-en keresztül küld felhasználónevet és jelszót.
feeds-sign-in-forget = Mentett bejelentkezés törlése

## What a field still lacks, shown under the field

feeds-error-address-missing = Írja be a hírforrás címét.
feeds-error-address-scheme = Olyan címet írjon be, amely http://-rel vagy https://-sel kezdődik.
feeds-error-server = Csak a kiszolgáló nevét írja be, például: codeberg.org.
feeds-error-search = Írjon be egy keresést.
feeds-error-token = Illesszen be egy hozzáférési tokent.
