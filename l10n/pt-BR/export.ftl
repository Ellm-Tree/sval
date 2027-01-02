# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Outro navegador
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (dados completos)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace sem título
export-untitled-group = Grupo sem título
# The title of the window that picks where to save the file.
export-pick-title = Exportar
# The names of the file, before its extension.
export-file-name = { -brand-short-name } para { $browser } { $day }
export-file-name-complete = Dados do { -brand-short-name } { $day }
export-failed = Não foi possível salvar o arquivo. Tente outro local.
export-saved = Salvo.
export-done = Pronto
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exportar para outro navegador
export-lede = Cada Workspace vira uma pasta de favoritos, e os Favoritos do { -brand-short-name } vão para a barra de favoritos do novo navegador.
export-targets-label = O navegador para onde você está mudando
export-choices-label = O que exportar
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favoritos
export-history = Histórico
# Shown when export-target-complete is chosen.
export-complete-note = O arquivo contém tudo o que o { -brand-short-name } guarda neste dispositivo, descriptografado em JSON simples: Workspaces, Favoritos, histórico e configurações. O arquivo não inclui nenhuma chave.
export-cancel = Cancelar
# The button that picks where to save the file.
export-confirm = Exportar…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = No Chrome, escolha “Favoritos e listas” › “Importar favoritos e configurações”, depois “Arquivo HTML com favoritos”, e selecione este arquivo.
export-notice-edge = No Edge, abra “Configurações” › “Perfis” › “Importar dados do navegador”, escolha “Arquivo HTML de favoritos ou indicadores” e selecione este arquivo.
export-notice-edge-open = Para abrir um Workspace como grupo de guias, clique com o botão direito na pasta do Workspace e escolha “Abrir tudo em um novo grupo de guias”. Para transformar o Workspace em um espaço de trabalho do Edge, abra a pasta em uma nova janela e escolha “Criar espaço de trabalho”.
export-notice-brave = No Brave, escolha “Favoritos” › “Importar favoritos e configurações”, depois “Arquivo HTML com favoritos”, e selecione este arquivo.
export-notice-vivaldi = No Vivaldi, escolha “Arquivo” › “Importar de aplicativos ou arquivos”, depois “Arquivo HTML de favoritos”, e selecione este arquivo.
export-notice-opera = No Opera, abra “Configurações” › “Importar favoritos e configurações”, escolha “Arquivo HTML com favoritos” e selecione este arquivo.
export-notice-arc = O Arc só importa de outro navegador, então importe este arquivo primeiro no Chrome: “Favoritos e listas” › “Importar favoritos e configurações” › “Arquivo HTML com favoritos”. Depois, no Arc, importe do Chrome.
export-notice-dia = O Dia só importa de outro navegador, então importe este arquivo primeiro no Chrome: “Favoritos e listas” › “Importar favoritos e configurações” › “Arquivo HTML com favoritos”. Depois, no Dia, importe do Chrome.
export-notice-firefox = No Firefox, abra “Configurações” › “Geral” › “Importar dados”, escolha “Favoritos de arquivo HTML” e selecione este arquivo.
export-notice-zen = No Zen, abra “Configurações” › “Geral” › “Importar dados”, escolha “Favoritos de arquivo HTML” e selecione este arquivo.
export-notice-safari = No Safari, escolha “Arquivo” › “Importar Dados de Navegação de Arquivo ou Pasta” e selecione este arquivo.
export-notice-safari-open = Para abrir um Workspace como Grupo de Abas, clique na pasta do Workspace com a tecla Control pressionada e escolha “Abrir em Novo Grupo de Abas”.
export-notice-other = Importe este arquivo pelas configurações de favoritos do seu navegador, onde ele oferece um arquivo HTML de favoritos.
export-notice-other-open = Cada Workspace é uma pasta, com os grupos do Workspace como pastas dentro dela.
export-notice-complete = Este arquivo contém tudo o que o { -brand-short-name } guarda, em JSON simples, com um README que descreve o conteúdo.
export-notice-complete-keep = Este arquivo não é criptografado, então guarde o arquivo em um lugar que só você consiga acessar.
# For Chrome and Brave.
export-notice-open-tab-group = Para abrir um Workspace como grupo de guias, clique com o botão direito na pasta do Workspace e escolha “Abrir tudo em um novo grupo de guias”.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Cada Workspace é uma pasta com as abas do Workspace. Abra uma pasta para ter as abas de volta.
# For Arc and Dia.
export-notice-arrives-as-folder = Cada Workspace chega como uma pasta com as abas do Workspace.
# For Firefox and Zen.
export-notice-firefox-places = Os Favoritos ficam na barra de favoritos, e cada Workspace é uma pasta em Outros favoritos.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Hoje às { $time }
backup-when-yesterday = Ontem às { $time }
backup-when-day = { $day } às { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, quando o { -brand-short-name } abriu
backup-label-before-delete = { $when }, antes de você excluir um grupo ou Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } aba
       *[other] { $tabs } abas
    }
backup-none-title = O { -brand-short-name } não tem backups para restaurar
backup-none-body = O { -brand-short-name } faz backup dos seus Workspaces uma vez por dia.
backup-ok = OK
backup-restore-title = Restaurar seus Workspaces?
backup-restore-body = Substitui seus Workspaces pelo backup selecionado em todos os dispositivos. Antes, o { -brand-short-name } cria um backup dos seus Workspaces atuais, para que você possa desfazer.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = O { -brand-short-name } reinicia com os Workspaces do backup que você escolher.
# The label of the list of backups.
backup-choices-label = Backup de
backup-restore = Restaurar
backup-failed-title = O { -brand-short-name } não conseguiu restaurar o backup
backup-failed-body = Seus Workspaces não mudaram.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Impressão digital { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Salvar sua chave de sincronização
# The name of the saved file, before its extension.
backup-key-file-name = Chave de sincronização do { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Chave de sincronização do { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = A chave de sincronização desbloqueia seus Workspaces sincronizados do { -brand-short-name }. Só os seus dispositivos têm a chave de sincronização. Guarde a chave de sincronização em uma nota segura de um gerenciador de senhas. Nunca guarde a chave de sincronização na pasta de sincronização. Se você perder todos os dispositivos, configure o { -brand-short-name } em um novo dispositivo. Escolha “Uso o { -brand-short-name } em outro dispositivo”, depois a pasta de sincronização e então “Restaurar de um backup”. Cole o código acima.
backup-key-save-failed = O { -brand-short-name } não conseguiu salvar a chave de sincronização no local escolhido. Escolha outro local ou copie a chave de sincronização.
# Shown on the Copy button once the key is copied.
backup-key-copied = Copiado
backup-key-copied-status = O { -brand-short-name } copiou a chave de sincronização. Cole a chave de sincronização em uma nota segura de um gerenciador de senhas.
backup-key-refused = O { -brand-short-name } não pode salvar a chave de sincronização na pasta de sincronização. Qualquer pessoa que consiga abrir a pasta de sincronização poderia ler seus Workspaces com a chave. Escolha outro local.
backup-key-warned = O { -brand-short-name } salvou a chave de sincronização. O arquivo está na mesma conta de nuvem que a pasta de sincronização. Qualquer pessoa que entre na conta de nuvem poderia ler seus Workspaces. Um gerenciador de senhas é um lugar mais seguro para a chave de sincronização.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Faça backup da sua chave de sincronização
backup-key-body = A chave de sincronização desbloqueia seus Workspaces sincronizados. Só os seus dispositivos têm a chave de sincronização. Guarde uma cópia em um lugar seguro.
# The button that copies the sync key.
backup-key-copy = Copiar
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Guarde a chave de sincronização em um gerenciador de senhas
backup-key-step-copy = Pressione Copiar.
backup-key-step-note = No 1Password, no Bitwarden, no app Senhas da Apple ou em outro gerenciador de senhas, crie uma nota segura chamada “Chave de sincronização do { -brand-short-name }”. Cole o código na nota.
backup-key-step-restore = Se você perder todos os dispositivos, configure o { -brand-short-name } em um novo dispositivo. Escolha a pasta de sincronização e depois “Restaurar de um backup”.
backup-key-other-ways = Você também pode salvar a chave de sincronização em um arquivo ou imprimir a chave de sincronização. Nunca guarde a chave de sincronização na pasta de sincronização.
backup-key-print = Imprimir…
backup-key-save = Salvar em um arquivo…
backup-key-done = Pronto
