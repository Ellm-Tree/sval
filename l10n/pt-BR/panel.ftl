# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Nova aba
panel-new-group-button = Novo grupo
panel-favorites-button = Favoritos
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Gerenciar favoritos…
panel-feedback-button = Enviar opinião
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Redimensionar painel
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Abas em { $name }
panel-tree-label-no-workspace = Abas

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace sem título
panel-untitled-group = Grupo sem título
# The name of a tab that shows a blank page.
panel-new-tab-name = Nova aba

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Nenhum Workspace ainda
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Isolado
panel-switcher-label = Workspace atual: { $name }
panel-switcher-label-agent = Workspace atual: { $name }, controlado por { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Isolado: os sites aqui não veem os logins de outros Workspaces
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace de agente
panel-workspace-elsewhere = Outra janela está mostrando este Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } aba
       *[other] { $count } abas
    }
panel-workspaces-agents-caption = Workspaces de agentes
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspaces de dispositivos
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = agora mesmo
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Novo Workspace…
panel-workspace-open-in-new-window = Abrir em nova janela
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } ou { $click }
panel-workspace-stop-agent = Parar agente
panel-workspace-resume-agent = Retomar agente
panel-workspace-permissions = Permissões…
panel-workspace-agent-permissions = Permissões de { $agent }…
panel-workspace-edit = Editar…
panel-workspace-isolate = Isolar Workspace…
panel-workspace-share = Parar de isolar o Workspace…
panel-workspace-delete = Excluir Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspaces
# The heading over the strip.
panel-strip-heading = Workspaces
panel-strip-new-workspace = Novo Workspace…
panel-strip-show = Mostrar a faixa
panel-strip-hide = Ocultar a faixa
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspaces
    }
panel-strip-names-all = Mostrar o nome de todos os Workspaces
panel-strip-names-none = Ocultar nomes dos Workspaces
# A submenu that holds the two entries below.
panel-strip-names-show = Mostrar nomes dos Workspaces
panel-strip-names-show-all = Em todos os Workspaces
panel-strip-names-show-current = No Workspace atual

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Atualizar
panel-row-show-hidden = Mostrar itens ocultos
panel-row-open-feed-site = Abrir site
panel-row-back-to-item = Ir para a página original
panel-row-open-in-new-tab = Abrir em nova aba
panel-row-mark-unread = Marcar como não lido
panel-row-add-tab = Nova aba
panel-row-add-group = Novo grupo
panel-row-rename = Renomear
# Removes the name the user gave a tab.
panel-row-clear-label = Remover nome
panel-row-edit = Editar…
panel-row-duplicate = Duplicar
panel-row-copy-markdown-link = Copiar link em Markdown
panel-row-copy-clean-address = Copiar endereço limpo
panel-row-pin = Fixar
panel-row-pin-here = Fixar neste Workspace
panel-row-favorite-add = Adicionar aos Favoritos
panel-row-favorite-remove = Remover dos Favoritos
panel-row-move-group-to-favorites = Mover grupo para os Favoritos
panel-row-move-before = Mover para cima
panel-row-move-after = Mover para baixo
# A submenu that lists groups.
panel-row-move-to-group = Mover para o grupo
# In the Move to Group submenu: out of every group.
panel-row-no-group = Nenhum grupo
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Novo grupo…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = em { $name }
panel-row-group-selection = Novo grupo com a seleção
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Mover para o Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Mover para um Peek
panel-row-create-split = Criar Split…
# A submenu that lists splits.
panel-row-add-to-split = Adicionar ao Split
panel-row-add-tab-to-split = Adicionar aba ao Split…
# Takes a split apart into tabs.
panel-row-separate = Separar
panel-row-move-pane-left = Mover quadro para a esquerda
panel-row-move-pane-right = Mover quadro para a direita
panel-row-rename-split = Renomear Split…
panel-row-unload = Suspender
panel-row-keep-loaded = Manter acordada
panel-row-never-archive = Nunca arquivar
panel-row-isolate-tab = Isolar aba…
panel-row-share-tab = Parar de isolar a aba…
panel-row-archive-tab = Arquivar aba
panel-row-archive-split = Arquivar Split
panel-row-archive-tabs = Arquivar abas
panel-row-close = Fechar
# Closes every page of a split.
panel-row-close-all = Fechar todas
# Closes both pages of a split of two.
panel-row-close-both = Fechar as duas
panel-row-reopen-tab = Reabrir última aba fechada
panel-row-delete-group = Excluir grupo…
panel-row-delete-workspace = Excluir Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Duplicar aba
panel-tab-menu-rename = Renomear aba…
panel-tab-menu-clear-label = Remover nome da aba
panel-tab-menu-pin = Fixar aba
panel-tab-menu-move-pin-to-favorites = Mover pin para os Favoritos
panel-tab-menu-unpin = Desafixar
panel-tab-menu-pin-here = Fixar aba neste Workspace
panel-tab-menu-move-before = Mover aba para cima
panel-tab-menu-move-after = Mover aba para baixo
panel-tab-menu-unload = Suspender aba
panel-tab-menu-keep-loaded = Manter aba acordada

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Atualizar
panel-row-back-to-item-tooltip = Ir para a página original
panel-row-new-tab-tooltip = Nova aba
panel-row-close-tab-tooltip = Fechar aba ({ $shortcut })
panel-row-isolated-tooltip = Isolada: os sites nesta aba não veem seus outros logins
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Não pode ser aberta neste dispositivo
panel-row-described-not-loaded = não carregada
panel-row-described-isolated = isolada
panel-row-described-unread = não lido
panel-row-described-you-control = você controla este Workspace
panel-row-described-agent-controls = controlado por { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = grupo
panel-row-described-unread-count =
    { $count ->
        [one] { $count } não lido
       *[other] { $count } não lidos
    }
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } aba
       *[other] { $count } abas
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = mostrando só a aba selecionada
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Exibição em Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Escolha uma página
panel-split-pane-choose-tooltip = Novo quadro: escolha uma página

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Desconectado
panel-feed-offline = Sem conexão
panel-feed-service-error = Erro do serviço
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = desconectado
panel-feed-offline-described = sem conexão
panel-feed-service-error-described = erro do serviço
panel-feed-sign-in = Entrar
panel-feed-try-again = Tentar novamente
panel-feed-updated = Atualizado { $ago }.
panel-feed-updated-just-now = Atualizado há menos de um minuto.
panel-feed-site-sign-in = Entre neste site para abrir os itens do feed.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Nenhuma publicação
# Any other feed with no items.
panel-feed-empty = Tudo em dia

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Novo grupo
panel-drop-create-split = Criar Split
panel-drop-join-split = Entrar no Split
panel-drop-merge-splits = Juntar Splits
# The split under the pointer is full.
panel-drop-split-full = Máximo de { $count } páginas
panel-drag-tab-count =
    { $count ->
        [one] { $count } aba
       *[other] { $count } abas
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Pausar mídia
panel-media-play = Reproduzir mídia
panel-media-mute = Silenciar
panel-media-unmute = Ativar som
panel-media-pause-named = Pausar { $name }
panel-media-play-named = Reproduzir { $name }
panel-media-mute-named = Silenciar { $name }
panel-media-unmute-named = Ativar som de { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = e mais { $count }
# The card's name.
panel-media-card-label = Reproduzindo agora
panel-media-go-to-tab = Ir para a aba
panel-media-go-to-tab-named = Ir para a aba: { $name }, { $place }
panel-media-in-workspace = Em { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Posição
panel-media-position-value = { $position } de { $length }
panel-media-picture-in-picture = Assistir em picture-in-picture
panel-media-toggle-pause = Pausar
panel-media-toggle-play = Reproduzir
panel-media-previous = Faixa anterior
panel-media-next = Próxima faixa
panel-media-stop = Parar

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pins
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Solte para fixar
panel-pins-untitled = Pin sem título
# The name a new pin folder starts with.
panel-pins-untitled-folder = Pasta de pins sem título
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] Mais { $count } pin
       *[other] Mais { $count } pins
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Voltar para { $name }
panel-pins-back-to-saved-page = Voltar à página salva
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = isolado
panel-pins-described-isolated = { $description }, isolado
panel-pins-new-folder = Nova pasta de pins…
panel-pins-menu-reset = Voltar à página salva
panel-pins-menu-save-current = Salvar a página atual como este pin
panel-pins-menu-rename = Renomear…
panel-pins-menu-edit-address = Editar endereço…
panel-pins-menu-duplicate = Duplicar
panel-pins-menu-copy-markdown-link = Copiar link em Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Mostrar o pin em
panel-pins-show-folder-in = Mostrar a pasta em
panel-pins-show-in-all = Selecionar tudo
panel-pins-show-in-none = Desmarcar tudo
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Mover para a pasta de pins
panel-pins-menu-unload = Suspender
panel-pins-menu-keep-loaded = Manter acordado
panel-pins-menu-close-page = Fechar página (manter pin)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Mover conteúdo para a linha de pins
panel-pins-menu-unpin = Desafixar
panel-pins-menu-move-to-favorites = Mover para os Favoritos
panel-pins-menu-delete = Excluir
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Criar pasta de pins
panel-pins-create-folder-name = Nome
panel-pins-create-folder-confirm = Criar
# The three below are shown with an Undo button.
panel-pins-deleted = O pin “{ $name }” foi excluído
panel-pins-moved-to-favorites = “{ $name }” foi movido para os Favoritos
panel-pins-unpinned = “{ $name }” foi desafixado

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Abas recentes em { $workspace }
panel-tab-switcher-heading-no-workspace = Abas recentes
panel-tab-switcher-next = Próxima
panel-tab-switcher-previous = Anterior
panel-tab-switcher-browse = Percorrer
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Solte { $key } para trocar
panel-tab-switcher-switch = Trocar
panel-tab-switcher-cancel = Cancelar
panel-tab-switcher-close-tab = Fechar aba
panel-tab-switcher-close-both = Fechar as duas
panel-tab-switcher-close-all = Fechar todas
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } aba fechada
       *[other] { $count } abas fechadas
    }
panel-undo-closed-isolated-tab = Uma aba isolada foi fechada
panel-undo-closed-typed-page = Uma página em que você digitou foi fechada
panel-undo-closed-split = Um Split foi fechado
panel-undo-deleted-group = O grupo “{ $name }” foi excluído
panel-undo-moved-group-to-favorites = O grupo “{ $name }” foi movido para os Favoritos
panel-undo-pinned-group = O grupo “{ $name }” foi fixado
panel-undo-deleted-workspace = O Workspace “{ $name }” foi excluído

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Renomear Workspace
panel-rename-title-group = Renomear grupo
panel-rename-tab-title = Renomear aba
panel-rename-tab-body = Uma aba sem nome mostra o título da página.
panel-rename-split-title = Renomear Split
panel-rename-split-body = Um Split sem nome mostra os títulos das páginas.
# The label of a name's text field.
panel-name-field = Nome
panel-rename-confirm = Renomear

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Novo Workspace
panel-new-group-title = Novo grupo
panel-new-feed-title = Novo Satellite Feed
panel-edit-title-workspace = Editar Workspace
panel-edit-title-group = Editar grupo
panel-edit-title-tab = Editar aba
panel-edit-feed-title = Editar Satellite Feed
panel-container-create = Criar
panel-container-save = Salvar
panel-container-cancel = Cancelar
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Isolar este Workspace
panel-form-isolate-note = Os sites neste Workspace têm logins próprios e não veem os seus logins de outros Workspaces.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Arquivar abas inativas
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Adicionar…
panel-form-name-empty = O nome não pode ficar vazio.
panel-edit-agent-color-locked = Workspaces de agentes mantêm a cor própria.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Usar o padrão ({ $choice })
panel-form-colors-overridden = { $extension } está substituindo estas cores. A transparência continua valendo.
panel-form-color-overridden = { $extension } está substituindo esta cor.
panel-form-look-not-saved = Não foi possível salvar a cor ou o emoji.
panel-form-not-saved = Não foi possível salvar suas alterações.
panel-delete-workspace-confirm = Excluir Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Cor
panel-color-default = Padrão do { -brand-short-name }
panel-color-custom = Cor personalizada
panel-color-white = Branco
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, escuro
panel-color-preset-light = { $color }, claro
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Matiz e intensidade
panel-color-wheel-value = matiz { $hue }°, intensidade { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Ângulo do gradiente
panel-color-gradient = Gradiente
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Início
panel-color-end = Fim
panel-color-start-label = Cor inicial
panel-color-end-label = Cor final
panel-color-add-end = Adicionar cor final
panel-color-remove-end = Remover cor final
# A slider that makes the color lighter or darker.
panel-color-shade = Tom
# The Shade slider's value.
panel-color-shade-dark = Escuro { $percent }%
panel-color-shade-light = Claro { $percent }%
panel-color-transparency = Transparência
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Começar pelo seu tema do Omarchy
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Alterar nas Configurações

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = O { -brand-short-name } ainda não está pronto. A pasta não mudou.
panel-folder-key-not-saved = O { -brand-short-name } não conseguiu salvar uma chave de sincronização neste dispositivo. A pasta de sincronização não mudou.
panel-folder-key-found = O { -brand-short-name } encontrou sua chave de sincronização de uma instalação anterior. Seus Workspaces estão sincronizando de novo.
panel-folder-not-found = O { -brand-short-name } não encontra a pasta. Se a pasta fica em uma unidade externa, conecte a unidade.
panel-folder-not-reached = O { -brand-short-name } não consegue acessar a pasta. O { -brand-short-name } sincroniza assim que a pasta estiver acessível.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Recomeçar com uma nova chave de sincronização?
panel-start-over-body = O { -brand-short-name } cria uma nova chave de sincronização para este dispositivo. Os outros dispositivos param de sincronizar até você adicionar cada um deles novamente. Se este dispositivo ainda tiver a chave de sincronização antiga, o { -brand-short-name } exclui da pasta de sincronização os arquivos da chave antiga.
panel-start-over-confirm = Recomeçar
panel-restore-not-a-key = O texto não é uma chave de backup. Confira a chave de backup.
panel-restore-no-folder = Escolha primeiro a pasta de sincronização.
panel-restore-unreachable = O { -brand-short-name } não consegue acessar a pasta de sincronização. Tente novamente quando a pasta de sincronização estiver acessível.
panel-restore-mismatch = A chave de backup não corresponde aos Workspaces da pasta de sincronização.
panel-restore-done = Seus Workspaces foram restaurados e estão sincronizando.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Um agente
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Excluir o Workspace “{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] A aba dentro do Workspace também será fechada.
       *[other] As { $count } abas dentro do Workspace também serão fechadas.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] O grupo dentro do Workspace também será fechado.
       *[other] Os { $count } grupos dentro do Workspace também serão fechados.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Isolar o Workspace “{ $name }”?
panel-isolate-workspace-body = Os sites no Workspace não vão ver seus logins de outros Workspaces. Todas as abas do Workspace recarregam, e você vai precisar entrar novamente nos sites que usa aqui.
panel-isolate-workspace-confirm = Isolar Workspace
panel-share-workspace-title = Parar de isolar o Workspace “{ $name }”?
panel-share-workspace-body = As abas do Workspace vão compartilhar logins com seus outros Workspaces. Todas as abas do Workspace recarregam, e os logins e dados de sites guardados só aqui são excluídos.
panel-share-workspace-confirm = Parar de isolar
panel-isolate-tab-title = Isolar esta aba?
panel-isolate-tab-body = Uma aba isolada mantém logins separados do Workspace.
panel-isolate-tab-confirm = Isolar
# The name of the three choices below.
panel-isolate-tab-sign-ins = Logins em { $site }
panel-isolate-tab-sign-ins-move = Mover os logins de { $site } para a aba
panel-isolate-tab-sign-ins-copy = Copiar os logins de { $site } para a aba
panel-isolate-tab-sign-ins-signed-out = Começar desconectado de { $site }
panel-share-tab-title = Parar de isolar esta aba?
panel-share-tab-body = A aba recarrega com os logins do seu Workspace, e o { -brand-short-name } exclui os logins e os dados de sites próprios da aba.
panel-share-tab-confirm = Parar de isolar

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Mover esta aba para “{ $name }”?
       *[other] Mover { $count } abas para “{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [one] Mover
       *[other] Mover abas
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] “{ $name }” é um Workspace isolado, onde os sites não veem os logins dos seus outros Workspaces. A aba recarrega em “{ $name }”, e talvez você precise entrar novamente.
       *[other] “{ $name }” é um Workspace isolado, onde os sites não veem os logins dos seus outros Workspaces. As abas recarregam em “{ $name }”, e talvez você precise entrar novamente.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Esta aba está saindo de um Workspace isolado e recarrega em “{ $name }” com seus logins, e talvez você precise entrar novamente.
       *[other] As { $count } abas estão saindo de um Workspace isolado e recarregam em “{ $name }” com seus logins, e talvez você precise entrar novamente.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Esta aba recarrega em “{ $name }”, que tem logins separados. Talvez você precise entrar novamente.
       *[other] As { $count } abas recarregam em “{ $name }”, que tem logins separados. Talvez você precise entrar novamente.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Entregar esta aba a { $agent }?
       *[other] Entregar { $count } abas a { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } pode ler a aba e agir nela.
       *[other] { $agent } pode ler as abas e agir nelas.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] A aba mantém seus logins, então { $agent } pode usar seus logins.
       *[other] As abas mantêm seus logins, então { $agent } pode usar seus logins.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] A aba recarrega em um Workspace com logins separados, então { $agent } não pode usar os seus.
       *[other] As abas recarregam em um Workspace com logins separados, então { $agent } não pode usar os seus.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] A aba recarrega com seus logins, então { $agent } pode usar seus logins.
       *[other] As abas recarregam com seus logins, então { $agent } pode usar seus logins.
    }
panel-hand-over-confirm = Entregar
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Incluir as páginas que você visitou antes nesta aba
       *[other] Incluir as páginas que você visitou antes nestas abas
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] Permitir que { $agent } leia e adicione notas de Markup no site desta página
       *[other] Permitir que { $agent } leia e adicione notas de Markup nos sites destas páginas
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Excluir “{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [one] Mantenha ou feche a aba que está dentro.
       *[other] Mantenha ou feche as { $count } abas que estão dentro.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Manter aba
       *[other] Manter abas
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Fechar aba
       *[other] Fechar abas
    }
panel-delete-group-body-groups =
    { $count ->
        [one] Mantenha ou exclua o grupo que está dentro.
       *[other] Mantenha ou exclua os { $count } grupos que estão dentro.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Manter grupo
       *[other] Manter grupos
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Excluir grupo
       *[other] Excluir grupos
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] Mantenha ou exclua { $tabs } aba e { $groups } grupo que estão dentro.
               *[other] Mantenha ou exclua { $tabs } aba e { $groups } grupos que estão dentro.
            }
       *[other]
            { $groups ->
                [one] Mantenha ou exclua { $tabs } abas e { $groups } grupo que estão dentro.
               *[other] Mantenha ou exclua { $tabs } abas e { $groups } grupos que estão dentro.
            }
    }
panel-delete-group-keep-all = Manter tudo
panel-delete-group-delete-all = Excluir tudo

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Este dispositivo está sincronizando com seus outros dispositivos.
panel-pairing-failed =
    { $verb ->
        [Setup] A configuração falhou: { $reason }
        [Restore] A restauração falhou: { $reason }
       *[Join] A entrada na sincronização falhou: { $reason }
    }
panel-pairing-reason-folder = O { -brand-short-name } não consegue acessar sua pasta de sincronização.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] O { -brand-short-name } precisa de acesso às Chaves.
        [win] O { -brand-short-name } precisa de acesso ao Gerenciador de Credenciais do Windows.
       *[other] O { -brand-short-name } precisa do seu chaveiro.
    }
panel-pairing-reason-key-sealed = O { -brand-short-name } não consegue desbloquear a chave de sincronização salva neste dispositivo.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = escolha primeiro uma pasta de sincronização.
panel-pairing-reason-own-unreadable = O { -brand-short-name } não consegue ler os Workspaces deste dispositivo.
panel-pairing-try-again = Tentar novamente
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Permitir acesso
panel-pairing-send-report = Enviar relatório…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Os arquivos da sua pasta de sincronização são grandes demais para sincronizar.
panel-synced-never = Ainda não sincronizado
panel-synced-now = Sincronizado agora mesmo
panel-synced-minutes =
    { $count ->
        [one] Sincronizado há { $count } minuto
       *[other] Sincronizado há { $count } minutos
    }
panel-synced-hours =
    { $count ->
        [one] Sincronizado há { $count } hora
       *[other] Sincronizado há { $count } horas
    }
panel-synced-days =
    { $count ->
        [one] Sincronizado há { $count } dia
       *[other] Sincronizado há { $count } dias
    }
panel-last-synced-now = Última sincronização agora mesmo
panel-last-synced-minutes =
    { $count ->
        [one] Última sincronização há { $count } minuto
       *[other] Última sincronização há { $count } minutos
    }
panel-last-synced-hours =
    { $count ->
        [one] Última sincronização há { $count } hora
       *[other] Última sincronização há { $count } horas
    }
panel-last-synced-days =
    { $count ->
        [one] Última sincronização há { $count } dia
       *[other] Última sincronização há { $count } dias
    }
panel-sync-syncing = Sincronizando…
panel-sync-private-window = As abas de janelas privativas não são salvas nem sincronizadas.
# An automated window is one a testing tool drives.
panel-sync-automated-window = As abas de janelas automatizadas não são salvas nem sincronizadas.
# The footer has room for a few words.
panel-sync-footer-stopped = Sincronização parada
panel-sync-footer-unreachable = Pasta inacessível
panel-sync-footer-check-devices = Verifique seus dispositivos
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Descartar
panel-sync-off-title = A sincronização está desativada
panel-sync-stopped-title = A sincronização parou
panel-sync-joining-title = Aguardando a chave de sincronização
panel-sync-folder-missing-title = Não foi possível encontrar { $name }
panel-sync-folder-missing-title-unnamed = Não foi possível encontrar a pasta de sincronização
panel-sync-folder-gone-title = Os arquivos do { -brand-short-name } sumiram de { $name }
panel-sync-folder-gone-title-unnamed = Os arquivos do { -brand-short-name } sumiram da pasta de sincronização
panel-sync-folder-denied-title = Sem acesso à pasta de sincronização
panel-sync-folder-sign-in-title = Não foi possível entrar na pasta de sincronização
panel-sync-unpaired-title = Outro dispositivo está usando { $name }
panel-sync-unpaired-title-unnamed = Outro dispositivo está usando a pasta de sincronização
panel-sync-newer-title = Não é possível sincronizar com outro dispositivo
panel-sync-newer-own-title = Não é possível sincronizar este dispositivo
panel-sync-clock-ahead-title = O relógio de { $device } está adiantado
panel-sync-clocks-title = Verifique os relógios dos seus dispositivos
panel-sync-key-unreadable-title = A sincronização precisa de acesso
panel-sync-offline-title = Não foi possível acessar { $name }
panel-sync-offline-title-unnamed = Não foi possível acessar a pasta de sincronização
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = O auxiliar de sincronização do { -brand-short-name } não está respondendo

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Você não pode alterar as configurações de sincronização enquanto todas as janelas abertas forem privativas
panel-sync-not-ready-title = As configurações de sincronização aparecem depois que o { -brand-short-name } abrir uma janela
# Shown while a sync folder the user chose is set up.
panel-sync-working = Configurando a sincronização com { $name }…
panel-sync-no-folder-detail = Seus Workspaces estão só neste dispositivo. Para sincronizar, escolha uma pasta que todos os dispositivos consigam acessar.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Seus Workspaces continuam neste dispositivo. O { -brand-short-name } volta a sincronizar assim que { $name } estiver acessível.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Seus Workspaces continuam neste dispositivo. O { -brand-short-name } sincroniza assim que { $name } estiver acessível.
panel-sync-helper-detail = Seus Workspaces continuam neste dispositivo enquanto o { -brand-short-name } continua tentando.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Conecte a unidade que contém { $name }, ou selecione Alterar… para escolher { $name } no novo local.
panel-sync-folder-gone-detail = Se você moveu { $name }, escolha a pasta no novo local. Caso contrário, configure { $name } novamente.
panel-sync-folder-denied-page-title = O { -brand-short-name } não consegue abrir { $name }
panel-sync-folder-denied-detail = O { -brand-short-name } precisa de permissão para ler e gravar em { $name }.
panel-sync-sign-in-cloud-title = Entre em { $service } novamente
panel-sync-sign-in-cloud-detail = { $service } parou de aceitar o login do { -brand-short-name }. Este dispositivo não pode sincronizar até você entrar em { $service } novamente.
panel-sync-sign-in-server-title = O servidor { $server } não aceitou o login
panel-sync-sign-in-server-detail = Confira o nome de usuário e a senha do servidor { $server }.
panel-sync-too-large-detail = Os arquivos em { $name } são grandes demais para sincronizar. Escolha outra pasta.
panel-sync-key-gone-title = A sincronização está desativada neste dispositivo
panel-sync-key-gone-detail = Este dispositivo não tem chave de sincronização para os Workspaces em { $name }. Seus Workspaces estão seguros neste dispositivo.
panel-sync-key-sealed-title = O { -brand-short-name } não consegue desbloquear a chave de sincronização salva neste dispositivo
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] O item das Chaves que abre o que o { -brand-short-name } salvou neste dispositivo sumiu ou pertence a outra cópia do { -brand-short-name }, então a sincronização está desativada neste dispositivo.
        [win] O item do Gerenciador de Credenciais do Windows que abre o que o { -brand-short-name } salvou neste dispositivo sumiu ou pertence a outra cópia do { -brand-short-name }, então a sincronização está desativada neste dispositivo.
       *[other] O item do chaveiro que abre o que o { -brand-short-name } salvou neste dispositivo sumiu ou pertence a outra cópia do { -brand-short-name }, então a sincronização está desativada neste dispositivo.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] A sincronização precisa de acesso às Chaves
        [win] A sincronização precisa de acesso ao Gerenciador de Credenciais
       *[other] A sincronização precisa do chaveiro
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Escolha Permitir Sempre quando o macOS perguntar.
        [win] Tente novamente ou reinicie este dispositivo.
       *[other] Desbloqueie o chaveiro quando for pedido.
    }
panel-sync-joining-detail = Este dispositivo precisa da chave de sincronização de { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = O outro dispositivo tem uma chave de sincronização diferente. No outro dispositivo, vá em Configurações › Sincronização e dispositivos › Adicionar um dispositivo. Depois, digite o código neste dispositivo.
panel-sync-newer-device-detail = { $device } está com uma versão mais nova do { -brand-short-name }, então este dispositivo não pode sincronizar com { $device }. Atualize o { -brand-short-name } neste dispositivo.
panel-sync-newer-devices-detail = { $devices } estão com uma versão mais nova do { -brand-short-name }, então este dispositivo não pode sincronizar com a versão mais nova. Atualize o { -brand-short-name } neste dispositivo.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Outro dispositivo está com uma versão mais nova do { -brand-short-name }, então este dispositivo não pode sincronizar com a versão mais nova. Atualize o { -brand-short-name } neste dispositivo.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Uma versão mais nova do { -brand-short-name } salvou os Workspaces deste dispositivo. Atualize o { -brand-short-name } neste dispositivo para continuar sincronizando.
panel-sync-clock-ahead-detail = Em { $device }, ajuste a hora certa.
panel-sync-clocks-detail = Em cada um dos seus dispositivos, verifique se o relógio mostra a hora certa.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Mostrar detalhes
panel-sync-now = Sincronizar agora
panel-sync-try-again = Tentar novamente
panel-sync-enter-code = Digitar código…
panel-sync-restore = Restaurar de um backup…
panel-sync-choose-folder = Escolher pasta…
panel-sync-choose-another = Escolher outra pasta…
panel-sync-set-up-again = Configurar a pasta novamente
panel-sync-sign-in-cloud-action = Entrar em { $service }…
panel-sync-edit-connection = Editar conexão…
panel-sync-start-over = Recomeçar com uma nova chave de sincronização…
panel-sync-dismiss = Descartar
panel-sync-check-updates = Verificar se há atualizações…
panel-sync-stop-label = Parar de sincronizar
panel-sync-stop-title = Parar de sincronizar com { $name }?
panel-sync-stop-body = Seus Workspaces continuam neste dispositivo. Este dispositivo para de sincronizar até você escolher uma pasta de sincronização novamente.
panel-sync-stop-body-server = Seus Workspaces continuam neste dispositivo. Este dispositivo para de sincronizar até você escolher uma pasta de sincronização novamente. O { -brand-short-name } também esquece o login do servidor { $server }.
panel-sync-stop-body-cloud = Seus Workspaces continuam neste dispositivo. Este dispositivo para de sincronizar até você escolher uma pasta de sincronização novamente. O { -brand-short-name } também esquece o login de { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Seu disco está cheio.
panel-local-cause-denied = O { -brand-short-name } não tem permissão para salvar no perfil do { -brand-short-name }.
panel-local-cause-disk = Há um problema com seu disco.
