# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Kind
feeds-kind-group = Group
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = A Satellite Feed is a group that fills itself with a tab for each post, pull request or issue it follows.{ " " }
feeds-about-learn-more = Learn more

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Service
feeds-address-label = Feed address
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Show
feeds-search-label = Search
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Type
feeds-token-label = Access token
# A button that opens the service's page for making an access token.
feeds-token-page = Open the token page
# The label of the menu of the lengths of time below.
feeds-every-label = Refresh every
feeds-hide-read = Hide posts after you read them

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Review requests
feeds-preset-my-pull-requests = My pull requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = My merge requests
feeds-preset-assigned-to-me = Assigned to me
feeds-preset-mentions = Mentions
feeds-show-custom = Custom search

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
    [one] { $hours } hour
   *[other] { $hours } hours
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Type GitHub search terms, such as is:issue is:open label:bug or is:pr is:open author:@me.
feeds-search-note-words = Type words to find, such as crash.
feeds-token-note-github = Use a fine-grained token with read access to issues and pull requests.
feeds-token-note-forgejo = The token needs read:issue and read:repository.
feeds-token-note-gitlab = The token needs the read_api scope.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = User name and password
feeds-user-label = User name
feeds-password-label = Password
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Saved on this device
feeds-sign-in-insecure = { -brand-short-name } can’t sign in to a feed whose address starts with http://, because { -brand-short-name } sends a user name and password only over https://.
feeds-sign-in-forget = Delete saved sign-in

## What a field still lacks, shown under the field

feeds-error-address-missing = Type the feed’s address.
feeds-error-address-scheme = Type an address that starts with http:// or https://.
feeds-error-server = Type only the server’s name, like codeberg.org.
feeds-error-search = Type a search.
feeds-error-token = Paste an access token.
