# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Тип
feeds-kind-group = Група
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed – це група, яка сама наповнюється вкладками: по одній на кожен допис, pull request чи issue, за якими вона стежить.{ " " }
feeds-about-learn-more = Докладніше

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Сервіс
feeds-address-label = Адреса стрічки
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Сервер
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Показувати
feeds-search-label = Пошук
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Вид
feeds-token-label = Токен доступу
# A button that opens the service's page for making an access token.
feeds-token-page = Відкрити сторінку токенів
# The label of the menu of the lengths of time below.
feeds-every-label = Оновлювати раз на
feeds-hide-read = Приховувати прочитані дописи

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Запити на рецензію
feeds-preset-my-pull-requests = Мої pull request
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Мої merge request
feeds-preset-assigned-to-me = Призначено мені
feeds-preset-mentions = Згадки
feeds-show-custom = Власний пошук

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } хвилину
    [few] { $minutes } хвилини
    [many] { $minutes } хвилин
   *[other] { $minutes } хвилин
}
feeds-every-hours = { $hours ->
    [one] { $hours } годину
    [few] { $hours } години
    [many] { $hours } годин
   *[other] { $hours } годин
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Введіть умови пошуку GitHub, наприклад is:issue is:open label:bug або is:pr is:open author:@me.
feeds-search-note-words = Введіть слова для пошуку, наприклад crash.
feeds-token-note-github = Використайте fine-grained токен із доступом на читання до issues і pull requests.
feeds-token-note-forgejo = Токену потрібні дозволи read:issue і read:repository.
feeds-token-note-gitlab = Токену потрібна область read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Ім'я користувача і пароль
feeds-user-label = Ім'я користувача
feeds-password-label = Пароль
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Збережено на цьому пристрої
feeds-sign-in-insecure = { -brand-short-name } не може увійти до стрічки, адреса якої починається з http://, бо { -brand-short-name } надсилає ім'я користувача і пароль лише через https://.
feeds-sign-in-forget = Видалити збережені дані входу

## What a field still lacks, shown under the field

feeds-error-address-missing = Введіть адресу стрічки.
feeds-error-address-scheme = Введіть адресу, що починається з http:// або https://.
feeds-error-server = Введіть лише назву сервера, наприклад codeberg.org.
feeds-error-search = Введіть пошуковий запит.
feeds-error-token = Вставте токен доступу.
