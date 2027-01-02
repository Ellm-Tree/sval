# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Jenis
feeds-kind-group = Grup
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed adalah grup yang terisi sendiri dengan satu tab untuk setiap kiriman, pull request, atau issue yang diikuti.{ " " }
feeds-about-learn-more = Pelajari lebih lanjut

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Layanan
feeds-address-label = Alamat feed
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Server
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Tampilkan
feeds-search-label = Pencarian
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Tipe
feeds-token-label = Token akses
# A button that opens the service's page for making an access token.
feeds-token-page = Buka laman token
# The label of the menu of the lengths of time below.
feeds-every-label = Segarkan setiap
feeds-hide-read = Sembunyikan kiriman setelah Anda membacanya

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Permintaan tinjauan
feeds-preset-my-pull-requests = Pull request saya
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Merge request saya
feeds-preset-assigned-to-me = Ditugaskan kepada saya
feeds-preset-mentions = Sebutan
feeds-show-custom = Pencarian khusus

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
   *[other] { $minutes } menit
}
feeds-every-hours = { $hours ->
   *[other] { $hours } jam
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Ketik istilah pencarian GitHub, seperti is:issue is:open label:bug atau is:pr is:open author:@me.
feeds-search-note-words = Ketik kata yang ingin dicari, seperti crash.
feeds-token-note-github = Gunakan token fine-grained dengan akses baca ke issue dan pull request.
feeds-token-note-forgejo = Token memerlukan read:issue dan read:repository.
feeds-token-note-gitlab = Token memerlukan cakupan read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Nama pengguna dan sandi
feeds-user-label = Nama pengguna
feeds-password-label = Sandi
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Tersimpan di perangkat ini
feeds-sign-in-insecure = { -brand-short-name } tidak dapat masuk ke feed yang alamatnya diawali http://, karena { -brand-short-name } hanya mengirim nama pengguna dan sandi melalui https://.
feeds-sign-in-forget = Hapus info masuk tersimpan

## What a field still lacks, shown under the field

feeds-error-address-missing = Ketik alamat feed.
feeds-error-address-scheme = Ketik alamat yang diawali http:// atau https://.
feeds-error-server = Ketik nama server saja, seperti codeberg.org.
feeds-error-search = Ketik pencarian.
feeds-error-token = Tempel token akses.
