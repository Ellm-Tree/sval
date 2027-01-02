# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Downloads
downloads-clear-list = Limpar lista
# The name of the switch between the two views below.
downloads-views-label = Mostrar downloads de
downloads-view-this-workspace = Este Workspace
downloads-view-all-workspaces = Todos os Workspaces

## The panel with no downloads to list

downloads-empty-title = Ainda não há downloads
downloads-empty-title-this-workspace = Nenhum download neste Workspace
downloads-empty-body-any-workspace = Os arquivos que você baixar em qualquer Workspace aparecem nesta lista.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Os arquivos que você baixar nesta janela aparecem nesta lista.
downloads-empty-body-elsewhere = Seus outros Workspaces têm downloads.
downloads-empty-show-all = Mostrar todos os Workspaces

## The button beside a download, and the row's menu

downloads-action-show = Mostrar na pasta
downloads-action-cancel = Cancelar download
downloads-action-retry = Tentar novamente
downloads-action-review = Revisar download
downloads-remove-from-list = Remover da lista
downloads-menu-pause = Pausar
downloads-menu-resume = Continuar
downloads-menu-open = Abrir
downloads-menu-go-to-page = Ir para a página do download
downloads-menu-copy-link = Copiar link do download
downloads-menu-delete-file = Excluir arquivo

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Iniciando
downloads-status-transfer-rate = { $transfer } a { $rate }
downloads-status-left = Faltam { $time }
downloads-status-left-rate = Faltam { $time } a { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Faltam alguns segundos
downloads-status-left-soon-rate = Faltam alguns segundos a { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Abre em { $time }
downloads-status-opens-soon = Abre em alguns segundos
downloads-status-opens-when-done = Abre ao terminar
downloads-status-paused = Pausado em { $transfer }
downloads-status-done = Concluído
downloads-status-done-size-site = { $size } de { $site }
downloads-status-done-site = De { $site }
downloads-status-missing = Arquivo movido ou ausente
downloads-status-deleted = Arquivo excluído
downloads-status-failed = Falha no download
downloads-status-canceled = Cancelado

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/s
downloads-duration-seconds = { $seconds } s
downloads-duration-minutes = { $minutes } min
downloads-duration-hours = { $hours } h
downloads-duration-hours-minutes = { $hours } h { $minutes } min

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = De { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = De { $name } (Workspace de agente)
downloads-from-deleted-workspace = De um Workspace que foi excluído
downloads-from-unknown-tab = De uma aba que o { -brand-short-name } não conseguiu encontrar
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Workspace desconhecido

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } está tentando baixar vários arquivos.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } está definido como Nunca permitir para downloads.
downloads-stopped-status = O { -brand-short-name } interrompeu o download.
downloads-stopped-allow-once = Permitir uma vez
downloads-stopped-always-allow = Sempre permitir
downloads-stopped-dont-allow = Não permitir
downloads-stopped-never-allow = Nunca permitir
downloads-stopped-site-settings = Configurações do site

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Voltar
downloads-review-learn-more = Saiba mais
downloads-review-delete = Excluir arquivo
downloads-review-open = Abrir arquivo
downloads-review-allow = Permitir download
downloads-blocked-parental-status = Bloqueado pelo controle parental
downloads-blocked-parental-title = Bloqueado pelo controle parental
downloads-blocked-parental-body = O controle parental deste dispositivo não permite este arquivo.
downloads-blocked-organization-status = Bloqueado pela sua organização
downloads-blocked-organization-title = Sua organização bloqueou este arquivo
downloads-blocked-organization-body = O software de segurança da sua organização não permite este arquivo neste dispositivo.
downloads-flagged-organization-status = Sinalizado pela sua organização
downloads-flagged-organization-title = Sua organização sinalizou este arquivo
downloads-flagged-organization-body = O software de segurança da sua organização alerta sobre este arquivo. Só permita o download se você confia no site de onde o arquivo veio.
downloads-uncommon-status = Download pouco comum
downloads-uncommon-title = Este arquivo não costuma ser baixado
downloads-uncommon-body = Poucas pessoas baixam este arquivo, então o { -brand-short-name } não consegue saber se o arquivo é seguro. Só permita o download se você confia no site de onde o arquivo veio.
downloads-unwanted-status = Pode ser um software indesejado
downloads-unwanted-title = Este arquivo pode ser um software indesejado
downloads-unwanted-body = Um software indesejado pode alterar seu dispositivo ou suas configurações de maneiras que você não pediu.
downloads-insecure-status = Baixado sem criptografia
downloads-insecure-title = Este arquivo veio por uma conexão sem criptografia
downloads-insecure-body = Alguém na sua rede pode ter alterado o arquivo no caminho até você. Se o site oferece o arquivo em um endereço https, baixe o arquivo por esse endereço.
downloads-harmful-status = Reconhecido como nocivo
downloads-harmful-title = Este arquivo pode danificar seu dispositivo
downloads-harmful-body = Este arquivo é reconhecido como nocivo.
