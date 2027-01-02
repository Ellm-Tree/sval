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
feeds-about = Um Satellite Feed é um grupo que se preenche sozinho, com uma aba para cada publicação, pull request ou issue que ele acompanha.{ " " }
feeds-about-learn-more = Saiba mais

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = Serviço
feeds-address-label = Endereço do feed
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = Servidor
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = Mostrar
feeds-search-label = Pesquisa
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = Tipo
feeds-token-label = Token de acesso
# A button that opens the service's page for making an access token.
feeds-token-page = Abrir a página de tokens
# The label of the menu of the lengths of time below.
feeds-every-label = Atualizar a cada
feeds-hide-read = Ocultar publicações depois que você ler

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = Pedidos de revisão
feeds-preset-my-pull-requests = Meus pull requests
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = Meus merge requests
feeds-preset-assigned-to-me = Atribuídos a mim
feeds-preset-mentions = Menções
feeds-show-custom = Pesquisa personalizada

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

feeds-search-note-github = Digite termos de pesquisa do GitHub, como is:issue is:open label:bug ou is:pr is:open author:@me.
feeds-search-note-words = Digite as palavras a procurar, como crash.
feeds-token-note-github = Use um token fine-grained com acesso de leitura a issues e pull requests.
feeds-token-note-forgejo = O token precisa de read:issue e read:repository.
feeds-token-note-gitlab = O token precisa do escopo read_api.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = Nome de usuário e senha
feeds-user-label = Nome de usuário
feeds-password-label = Senha
# Stands in the token or password field while this device holds one.
feeds-secret-saved = Salvo neste dispositivo
feeds-sign-in-insecure = O { -brand-short-name } não consegue entrar em um feed cujo endereço começa com http://, porque o { -brand-short-name } só envia nome de usuário e senha por https://.
feeds-sign-in-forget = Excluir login salvo

## What a field still lacks, shown under the field

feeds-error-address-missing = Digite o endereço do feed.
feeds-error-address-scheme = Digite um endereço que comece com http:// ou https://.
feeds-error-server = Digite só o nome do servidor, como codeberg.org.
feeds-error-search = Digite uma pesquisa.
feeds-error-token = Cole um token de acesso.
