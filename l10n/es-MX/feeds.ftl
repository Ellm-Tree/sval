# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = Tipo
feeds-kind-group = Grupo
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Un Satellite Feed es un grupo que se llena solo, con una pestaña por cada publicación, pull request o issue que sigue.{ " " }
feeds-about-learn-more = Más información

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Servicio
feeds-address-label = Dirección del feed
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Servidor
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Mostrar
feeds-search-label = Búsqueda
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Tipo
feeds-token-label = Token de acceso
# A button that opens the service's page for making an access token.
feeds-token-page = Abrir la página de tokens
# The label of the menu of the lengths of time below.
feeds-every-label = Actualizar cada
feeds-hide-read = Ocultar las publicaciones después de leerlas

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Solicitudes de revisión
feeds-preset-my-pull-requests = Mis pull requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Mis merge requests
feeds-preset-assigned-to-me = Asignados a mí
feeds-preset-mentions = Menciones
feeds-show-custom = Búsqueda personalizada

## The kind of item a custom search finds

feeds-type-pulls = Pull requests
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge requests
feeds-type-issues = Issues

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
    [one] { $minutes } minuto
   *[other] { $minutes } minutos
}
feeds-every-hours = { $hours ->
    [one] { $hours } hora
   *[other] { $hours } horas
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = Escribe términos de búsqueda de GitHub, como is:issue is:open label:bug o is:pr is:open author:@me.
feeds-search-note-words = Escribe las palabras que quieres encontrar, como crash.
feeds-token-note-github = Usa un token detallado (fine-grained) con acceso de lectura a issues y pull requests.
feeds-token-note-forgejo = El token necesita read:issue y read:repository.
feeds-token-note-gitlab = El token necesita el alcance read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Nombre de usuario y contraseña
feeds-user-label = Nombre de usuario
feeds-password-label = Contraseña
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Guardado en este dispositivo
feeds-sign-in-insecure = { -brand-short-name } no puede iniciar sesión en un feed cuya dirección empieza con http://, porque { -brand-short-name } solo envía el nombre de usuario y la contraseña por https://.
feeds-sign-in-forget = Eliminar el inicio de sesión guardado

## What a field still lacks, shown under the field

feeds-error-address-missing = Escribe la dirección del feed.
feeds-error-address-scheme = Escribe una dirección que empiece con http:// o https://.
feeds-error-server = Escribe solo el nombre del servidor, como codeberg.org.
feeds-error-search = Escribe una búsqueda.
feeds-error-token = Pega un token de acceso.
