# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Tür
feeds-kind-group = Grup
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed, takip ettiği her gönderi, pull request veya issue için bir sekme açarak kendi kendine dolan bir gruptur.{ " " }
feeds-about-learn-more = Daha fazla bilgi al

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Hizmet
feeds-address-label = Akış adresi
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Sunucu
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Göster
feeds-search-label = Arama
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Tür
feeds-token-label = Erişim jetonu
# A button that opens the service's page for making an access token.
feeds-token-page = Jeton sayfasını aç
# The label of the menu of the lengths of time below.
feeds-every-label = Yenileme sıklığı
feeds-hide-read = Gönderileri okuduktan sonra gizle

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = İnceleme istekleri
feeds-preset-my-pull-requests = Pull request’lerim
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Merge request’lerim
feeds-preset-assigned-to-me = Bana atananlar
feeds-preset-mentions = Bahsedilmeler
feeds-show-custom = Özel arama

## The kind of item a custom search finds

feeds-type-pulls = Pull request’ler
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request’ler
feeds-type-issues = Issue’lar

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } dakika
   *[other] { $minutes } dakika
}
feeds-every-hours = { $hours ->
    [one] { $hours } saat
   *[other] { $hours } saat
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = GitHub arama terimleri yazın, örneğin is:issue is:open label:bug veya is:pr is:open author:@me.
feeds-search-note-words = Aranacak kelimeleri yazın, örneğin crash.
feeds-token-note-github = Issue’lara ve pull request’lere okuma erişimi olan bir fine-grained token kullanın.
feeds-token-note-forgejo = Jetonun read:issue ve read:repository izinleri olmalı.
feeds-token-note-gitlab = Jetonun read_api kapsamı olmalı.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Kullanıcı adı ve parola
feeds-user-label = Kullanıcı adı
feeds-password-label = Parola
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Bu cihazda kayıtlı
feeds-sign-in-insecure = { -brand-short-name }, adresi http:// ile başlayan bir akışa giriş yapamaz, çünkü { -brand-short-name } kullanıcı adını ve parolayı yalnızca https:// üzerinden gönderir.
feeds-sign-in-forget = Kayıtlı giriş bilgilerini sil

## What a field still lacks, shown under the field

feeds-error-address-missing = Akışın adresini yazın.
feeds-error-address-scheme = http:// veya https:// ile başlayan bir adres yazın.
feeds-error-server = Yalnızca sunucunun adını yazın, örneğin codeberg.org.
feeds-error-search = Bir arama yazın.
feeds-error-token = Bir erişim jetonu yapıştırın.
