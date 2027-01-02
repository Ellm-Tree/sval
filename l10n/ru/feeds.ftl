# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Вид
feeds-kind-group = Группа
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed — это группа, которая сама наполняется вкладками: по одной на каждый пост, pull request или issue, за которыми следит.{ " " }
feeds-about-learn-more = Подробнее

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Сервис
feeds-address-label = Адрес ленты
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Сервер
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Показывать
feeds-search-label = Поиск
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Тип
feeds-token-label = Токен доступа
# A button that opens the service's page for making an access token.
feeds-token-page = Открыть страницу токенов
# The label of the menu of the lengths of time below.
feeds-every-label = Обновлять каждые
feeds-hide-read = Скрывать посты после прочтения

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Запросы на ревью
feeds-preset-my-pull-requests = Мои pull request
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Мои merge request
feeds-preset-assigned-to-me = Назначено мне
feeds-preset-mentions = Упоминания
feeds-show-custom = Свой поиск

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } минуту
    [few] { $minutes } минуты
    [many] { $minutes } минут
   *[other] { $minutes } минут
}
feeds-every-hours = { $hours ->
    [one] { $hours } час
    [few] { $hours } часа
    [many] { $hours } часов
   *[other] { $hours } часов
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Введите условия поиска GitHub, например is:issue is:open label:bug или is:pr is:open author:@me.
feeds-search-note-words = Введите слова для поиска, например crash.
feeds-token-note-github = Используйте fine-grained токен с доступом на чтение к issue и pull request.
feeds-token-note-forgejo = Токену нужны права read:issue и read:repository.
feeds-token-note-gitlab = Токену нужна область read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Имя пользователя и пароль
feeds-user-label = Имя пользователя
feeds-password-label = Пароль
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Сохранено на этом устройстве
feeds-sign-in-insecure = { -brand-short-name } не может войти в ленту, адрес которой начинается с http://, потому что { -brand-short-name } отправляет имя пользователя и пароль только по https://.
feeds-sign-in-forget = Удалить сохранённые данные для входа

## What a field still lacks, shown under the field

feeds-error-address-missing = Введите адрес ленты.
feeds-error-address-scheme = Введите адрес, который начинается с http:// или https://.
feeds-error-server = Введите только имя сервера, например codeberg.org.
feeds-error-search = Введите поисковый запрос.
feeds-error-token = Вставьте токен доступа.
