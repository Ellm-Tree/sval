# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Druh
feeds-kind-group = Skupina
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed je skupina, která se sama plní panely: jeden pro každý příspěvek, pull request nebo issue, které sleduje.{ " " }
feeds-about-learn-more = Zjistit více

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Služba
feeds-address-label = Adresa kanálu
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Zobrazit
feeds-search-label = Hledání
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Typ
feeds-token-label = Přístupový token
# A button that opens the service's page for making an access token.
feeds-token-page = Otevřít stránku s tokeny
# The label of the menu of the lengths of time below.
feeds-every-label = Interval obnovování
feeds-hide-read = Skrývat příspěvky po přečtení

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Žádosti o revizi
feeds-preset-my-pull-requests = Moje pull requesty
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Moje merge requesty
feeds-preset-assigned-to-me = Přiřazeno mně
feeds-preset-mentions = Zmínky
feeds-show-custom = Vlastní hledání

## The kind of item a custom search finds

feeds-type-pulls = Pull requesty
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requesty
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes =
    { $minutes ->
        [one] { $minutes } minuta
        [few] { $minutes } minuty
        [many] { $minutes } minuty
       *[other] { $minutes } minut
    }
feeds-every-hours =
    { $hours ->
        [one] { $hours } hodina
        [few] { $hours } hodiny
        [many] { $hours } hodiny
       *[other] { $hours } hodin
    }

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Zadejte hledané výrazy GitHubu, například is:issue is:open label:bug nebo is:pr is:open author:@me.
feeds-search-note-words = Zadejte hledaná slova, například crash.
feeds-token-note-github = Použijte token typu fine-grained s přístupem ke čtení issues a pull requestů.
feeds-token-note-forgejo = Token potřebuje oprávnění read:issue a read:repository.
feeds-token-note-gitlab = Token potřebuje rozsah read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Uživatelské jméno a heslo
feeds-user-label = Uživatelské jméno
feeds-password-label = Heslo
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Uloženo na tomto zařízení
feeds-sign-in-insecure = { -brand-short-name } se nemůže přihlásit ke kanálu, jehož adresa začíná na http://, protože uživatelské jméno a heslo posílá jen přes https://.
feeds-sign-in-forget = Smazat uložené přihlášení

## What a field still lacks, shown under the field

feeds-error-address-missing = Zadejte adresu kanálu.
feeds-error-address-scheme = Zadejte adresu, která začíná na http:// nebo https://.
feeds-error-server = Zadejte jen název serveru, například codeberg.org.
feeds-error-search = Zadejte hledání.
feeds-error-token = Vložte přístupový token.
