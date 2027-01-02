# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Nova janela Peek
menubar-launcher = Launcher…
menubar-restore-backup = Restaurar Workspaces de um backup…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Entrar no Zero-G
menubar-exit-zero-g = Sair do Zero-G
menubar-card = Seu Cartão do { -brand-short-name }
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspaces
menubar-workspaces-accesskey = W
menubar-new-workspace = Novo Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Ocultar painel do Workspace
menubar-show-panel = Mostrar painel do Workspace
menubar-previous-workspace = Workspace anterior
menubar-next-workspace = Próximo Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favoritos
menubar-favorites-accesskey = v
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Adicionar aos Favoritos
menubar-remove-from-favorites = Remover dos Favoritos
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Abas arquivadas
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Aba
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = Reabrir última aba fechada
menubar-copy-address = Copiar endereço
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Copiar endereço limpo
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Criar Markup
menubar-exit-markup = Sair do Markup
menubar-take-screenshot = Capturar tela
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Extensões
menubar-extensions-accesskey = E
menubar-battery-saver = Economia de bateria
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Documentação do { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Enviar opinião…
menubar-reddit = { -brand-short-name } no Reddit
menubar-bluesky = { -brand-short-name } no Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Mais menus

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Barra de ferramentas
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Extensões fixadas
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspaces
toolbar-workspaces-tooltip = Mostrar ou ocultar Workspaces
# The mark a private window shows.
toolbar-private-badge = Privativa
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Dispositivos
toolbar-media = Vídeo e áudio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Configurações do site
toolbar-translate = Traduzir
toolbar-reader-view = Modo de leitura
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Ativar modo de leitura
toolbar-reader-view-close = Fechar modo de leitura
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favorito
toolbar-favorite-add = Adicionar aos Favoritos
toolbar-favorite-remove = Remover dos Favoritos
toolbar-split-view = Exibição em Split
toolbar-battery-saver = Economia de bateria
toolbar-history = Histórico
toolbar-downloads = Downloads
toolbar-notices = Avisos
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Mais ferramentas

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Janela
toolbar-set-navigation = Navegação
toolbar-set-private-window = Janela privativa
toolbar-set-privacy = Privacidade e segurança
toolbar-set-address = Endereço
toolbar-set-site-controls = Controles do site
toolbar-set-page = Página
toolbar-set-more-tools = Mais ferramentas
toolbar-set-battery-saver = Economia de bateria
toolbar-set-extensions = Extensões
toolbar-set-split-view = Exibição em Split
toolbar-set-records = Downloads e histórico

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (só em sites)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: ativado. Clique para desativar o JavaScript neste site e recarregar.
       *[off] JavaScript: desativado. Clique para ativar o JavaScript neste site e recarregar.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: ativado. Clique para desativar o JavaScript em { $host } e recarregar.
       *[off] JavaScript: desativado. Clique para ativar o JavaScript em { $host } e recarregar.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: ativado neste site por uma regra sua. Clique para desativar o JavaScript e recarregar.
       *[off] JavaScript: desativado neste site por uma regra sua. Clique para ativar o JavaScript e recarregar.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: ativado em { $host } por uma regra sua. Clique para desativar o JavaScript e recarregar.
       *[off] JavaScript: desativado em { $host } por uma regra sua. Clique para ativar o JavaScript e recarregar.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: ativado (não pode ser alterado em uma janela privativa)
       *[off] JavaScript: desativado (não pode ser alterado em uma janela privativa)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: ativado neste site por uma regra sua (não pode ser alterado em uma janela privativa)
       *[off] JavaScript: desativado neste site por uma regra sua (não pode ser alterado em uma janela privativa)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: ativado em { $host } por uma regra sua (não pode ser alterado em uma janela privativa)
       *[off] JavaScript: desativado em { $host } por uma regra sua (não pode ser alterado em uma janela privativa)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Mostrar painel do Workspace
toolbar-show-panel-named = Mostrar painel do Workspace, { $name }
toolbar-devices-in-use = Em uso: { $devices }. Clique para mostrar o painel do Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] câmera
        [microphone] microfone
        [screen] tela
        [xr] headset de realidade virtual
       *[serial] dispositivo serial
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] câmera
        [microphone] microfone
        [screen] tela
        [xr] headset de realidade virtual
       *[serial] dispositivo serial
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Painel do Workspace
shortcuts-group-favorites = Favoritos
shortcuts-group-pins = Pins
shortcuts-group-links = Links

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Mostrar ou ocultar o painel do Workspace
shortcuts-previous-workspace = Workspace anterior
shortcuts-next-workspace = Próximo Workspace
shortcuts-new-workspace = Novo Workspace
shortcuts-move-between-areas = Passar entre a barra de endereços, o painel do Workspace e a página
shortcuts-next-row = Próxima linha
shortcuts-previous-row = Linha anterior
shortcuts-first-row = Primeira linha
shortcuts-last-row = Última linha
shortcuts-extend-down = Estender a seleção para baixo
shortcuts-extend-up = Estender a seleção para cima
shortcuts-toggle-selected = Selecionar a linha ou desfazer a seleção
shortcuts-clear-selection = Limpar a seleção
shortcuts-go-to-row-by-name = Ir para uma linha pelo nome
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Digite as primeiras letras do nome
shortcuts-open-group = Abrir um grupo
shortcuts-close-group = Fechar um grupo, ou ir para o grupo da linha
shortcuts-activate-row = Mostrar a aba, ou abrir ou fechar o grupo
shortcuts-rename = Renomear
shortcuts-close-row = Fechar a aba, ou excluir o grupo
shortcuts-move-up = Mover para cima
shortcuts-move-down = Mover para baixo
shortcuts-move-into-group = Mover para dentro do grupo acima
shortcuts-move-out-of-group = Mover para fora do grupo
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Próximo quadro de um Split
shortcuts-previous-pane = Quadro anterior de um Split
shortcuts-move-pane-left = Mover o quadro para a esquerda no Split
shortcuts-move-pane-right = Mover o quadro para a direita no Split
shortcuts-row-menu = Abrir o menu da linha
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Alargar ou estreitar o painel do Workspace, na borda do painel

## Favorites' shortcuts

shortcuts-favorite-menu = Abrir o menu de um favorito, no menu Favoritos
shortcuts-move-between-favorites = Passar de um favorito a outro na página inicial
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Teclas de seta
shortcuts-move-favorite-left = Mover um favorito para a esquerda na página inicial
shortcuts-move-favorite-right = Mover um favorito para a direita na página inicial
shortcuts-add-favorite = Adicionar a página aos Favoritos
shortcuts-manage-favorites = Gerenciar favoritos

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Ir para o pin { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Abrir um link em um Quick Peek
shortcuts-toggle-history = Mostrar ou ocultar o histórico
shortcuts-show-history = Mostrar o histórico
shortcuts-full-screen = Tela inteira
shortcuts-reader-view = Modo de leitura
shortcuts-search-web = Pesquisar na web
shortcuts-split-tab = Dividir a aba, ou adicionar um quadro ao Split da aba
shortcuts-separate-split = Separar o Split
shortcuts-toggle-markup = Criar Markup ou sair do Markup
shortcuts-copy-clean-address = Copiar o endereço da página sem parâmetros de rastreamento
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } ou { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Desfazer
favorites-menu-redo = Refazer
favorites-menu-open = Abrir
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Abrir em
favorites-menu-open-window = Abrir em nova janela
favorites-menu-open-private = Abrir em janela privativa
# Opens every favorite in a folder.
favorites-menu-open-all = Abrir tudo
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Fixar
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Mover para os Favoritos
favorites-menu-pin-here = Fixar neste Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Mostrar em
favorites-menu-rename = Renomear
favorites-menu-edit-address = Editar endereço
favorites-menu-delete = Excluir
favorites-menu-cut = Cortar
favorites-menu-copy = Copiar
favorites-menu-paste = Colar
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Mover para
favorites-menu-move-up = Mover para cima
favorites-menu-move-down = Mover para baixo
favorites-menu-move-left = Mover para a esquerda
favorites-menu-move-right = Mover para a direita
favorites-menu-sort-by-name = Ordenar por nome
favorites-menu-new-folder = Nova pasta
favorites-menu-new-separator = Novo separador
favorites-menu-export = Exportar…
favorites-menu-manage = Gerenciar favoritos…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Renomear…
favorites-menu-edit-address-dialog = Editar endereço…
favorites-menu-new-folder-dialog = Nova pasta…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Só neste dispositivo
# The folder that holds every favorite.
favorites-menu-root-folder = Favoritos
favorites-menu-untitled-folder = Pasta sem título
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = em { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] Abrir { $count } aba?
       *[other] Abrir { $count } abas?
    }
favorites-menu-open-tabs-body = Abrir tantas abas de uma vez pode deixar o { -brand-short-name } lento.
favorites-menu-open-tabs-warn = Avisar quando abrir várias abas puder deixar o { -brand-short-name } lento
favorites-menu-open-tabs-confirm = Abrir abas

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Renomear favorito
favorites-menu-rename-folder-title = Renomear pasta
favorites-menu-rename-pin-title = Renomear pin
favorites-menu-rename-pin-folder-title = Renomear pasta de pins
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Nome
favorites-menu-rename-confirm = Renomear
favorites-menu-edit-address-title = Editar endereço
# The label of the field for a favorite's address.
favorites-menu-address-field = Endereço
favorites-menu-address-invalid = Esse não é um endereço que o { -brand-short-name } consiga abrir.
favorites-menu-edit-address-confirm = Salvar
favorites-menu-delete-folder-title = Excluir a pasta “{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] A pasta tem { $count } favorito. Desfazer, neste menu, traz o favorito de volta.
       *[other] A pasta tem { $count } favoritos. Desfazer, neste menu, traz os favoritos de volta.
    }
favorites-menu-delete-folder-confirm = Excluir pasta
favorites-menu-new-folder-title = Nova pasta
favorites-menu-new-pin-folder-title = Criar pasta de pins
favorites-menu-new-folder-confirm = Criar

## Manage Favorites

favorites-menu-editor-empty = Você ainda não adicionou nenhum favorito.
favorites-menu-editor-no-matches = Nenhum favorito corresponde à sua pesquisa.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Nova pasta
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Abrir
favorites-menu-editor-key-rename = Renomear
favorites-menu-editor-key-delete = Excluir
favorites-menu-editor-key-move = Mover
favorites-menu-editor-key-undo = Desfazer
favorites-menu-editor-key-close = Fechar
# The dialog's title.
favorites-menu-editor-title = Gerenciar favoritos
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Pesquisar nos Favoritos
    .aria-label = Pesquisar nos Favoritos
# The button that makes a folder.
favorites-menu-editor-new-folder = Nova pasta
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Nome
favorites-menu-editor-column-address = Endereço
favorites-menu-editor-column-folder = Pasta
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favoritos
favorites-menu-editor-done = Pronto

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } favorito excluído
       *[other] { $favorites } favoritos excluídos
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } pasta excluída
       *[other] { $folders } pastas excluídas
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } separador excluído
       *[other] { $separators } separadores excluídos
    }
favorites-menu-editor-deleted-favorite-folder =
    Itens excluídos: { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } e { $folders ->
        [one] { $folders } pasta
       *[other] { $folders } pastas
    }
favorites-menu-editor-deleted-favorite-separator =
    Itens excluídos: { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } e { $separators ->
        [one] { $separators } separador
       *[other] { $separators } separadores
    }
favorites-menu-editor-deleted-folder-separator =
    Itens excluídos: { $folders ->
        [one] { $folders } pasta
       *[other] { $folders } pastas
    } e { $separators ->
        [one] { $separators } separador
       *[other] { $separators } separadores
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    Itens excluídos: { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    }, { $folders ->
        [one] { $folders } pasta
       *[other] { $folders } pastas
    } e { $separators ->
        [one] { $separators } separador
       *[other] { $separators } separadores
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Ativada em
extensions-menu-enabled-on-site = Ativada em { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Fixar na barra de ferramentas
extensions-menu-unpin = Desafixar da barra de ferramentas
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Fixar na barra de ferramentas
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Fixar na barra de ferramentas em
extensions-menu-select-all = Selecionar tudo
extensions-menu-deselect-all = Desmarcar tudo
extensions-menu-view-in-sidebar = Ver no painel lateral
extensions-menu-manage = Gerenciar extensão
extensions-menu-disable = Desativar extensão…
extensions-menu-remove = Remover extensão
extensions-menu-disable-title = Desativar { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } vai sair do menu de extensões e não vai funcionar em nenhum site. Você pode reativar { $name } em Configurações › Extensões.
extensions-menu-disable-confirm = Desativar

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Não pode ver nem alterar nada em { $site }
extensions-menu-can-one = Pode { $first }
extensions-menu-can-two = Pode { $first } e { $second }
extensions-menu-can-three = Pode { $first }, { $second } e { $third }
extensions-menu-can-four = Pode { $first }, { $second }, { $third } e { $fourth }
extensions-menu-can-pages = ler e alterar páginas de { $site }
extensions-menu-can-requests = ver todas as conexões que as páginas de { $site } fazem
extensions-menu-can-block = ver e bloquear todas as conexões que as páginas de { $site } fazem
extensions-menu-can-cookies = ler e alterar cookies de { $site }
extensions-menu-can-navigation = ver quais páginas de { $site } você abre

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Abrir link em um Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Abrir link em um Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Abrir link no Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Abrir link em aba isolada
page-menu-add-link-favorite = Adicionar link aos Favoritos
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Criar Markup
page-menu-exit-markup = Sair do Markup

## The Reload button's menu

page-menu-reload = Recarregar
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Recarregar sem cache
page-menu-clear-cache-reload = Limpar o cache do site e recarregar

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Peek privativo
peek-tag-tooltip = Este Peek não está em um Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Este Peek não está em um Workspace, e o { -brand-short-name } move o Peek para Histórico › Abas arquivadas se você não usar o Peek por { $time }.
peek-tag-private-tooltip = Este Peek privativo fecha quando você fecha a janela privativa de onde ele foi aberto.
peek-tag-private-tooltip-idle = Este Peek privativo fecha quando você fecha a janela privativa de onde ele foi aberto, ou se você não usar o Peek por { $time }.
peek-idle-weeks =
    { $count ->
        [one] { $count } semana
       *[other] { $count } semanas
    }
peek-idle-days =
    { $count ->
        [one] { $count } dia
       *[other] { $count } dias
    }
peek-idle-hours =
    { $count ->
        [one] { $count } hora
       *[other] { $count } horas
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } minuto
       *[other] { $count } minutos
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peeks
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = agora
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Fechar
peek-switcher-close-named = Fechar { $title }
peek-switcher-close-all = Fechar todos os Peeks

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = “{ $name }”
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace sem título
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Abrir em { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Abrir em { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Abrir em janela privativa
peek-open-private-label = Abrir em { $name }
peek-open-private-name = janela privativa
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Abrir em outro Workspace
peek-open-new-window = Abrir em nova janela ({ $click })
peek-open-in-new-window = Abrir em { $workspace } em uma nova janela
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Isolado: os sites aqui não veem os logins de outros Workspaces
peek-isolated-hint = Isolado. Talvez você precise entrar novamente.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Esta página não pode abrir em { $workspace }
peek-cant-open-body-signed-in = Este Peek usa os logins de outro Workspace, então a página teria que carregar de novo em { $workspace }, e esta página não pode ser carregada assim.
peek-cant-open-body-isolated = { $workspace } é um Workspace isolado, então a página teria que carregar de novo em { $workspace }, e esta página não pode ser carregada assim.
peek-cant-open-body-own-sign-ins = A página deste Peek tem logins próprios, então a página teria que carregar de novo em { $workspace }, e esta página não pode ser carregada assim.
peek-cant-open-confirm = OK
peek-reload-title = Abrir em { $workspace }?
peek-reload-body-signed-in = Este Peek usa os logins de outro Workspace, então esta página recarrega com os logins de { $workspace }, e talvez você precise entrar novamente. A página perde o histórico de voltar e tudo o que foi digitado nela.
peek-reload-body-isolated = { $workspace } é um Workspace isolado, então esta página recarrega com os logins de { $workspace }, e talvez você precise entrar novamente. A página perde o histórico de voltar e tudo o que foi digitado nela.
peek-reload-body-own-sign-ins = A página deste Peek tem logins próprios, então esta página recarrega com os logins de { $workspace }, e talvez você precise entrar novamente. A página perde o histórico de voltar e tudo o que foi digitado nela.
peek-reload-quiet = Não avisar mais sobre links que recarregam em Workspaces isolados
peek-reload-confirm = Abrir

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = O Link Docking abriu este link em { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Configurações

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Copiar endereço
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Abrir em um Split
quick-peek-open-as-tab = Abrir como aba
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Fechar Quick Peek
quick-peek-close-tooltip = Fechar ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = De { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Mostrar esta página ao lado desta aba em um Split
quick-peek-split-join = Adicionar esta página a este Split
quick-peek-split-full = Um Split comporta { $count } páginas, e este Split está cheio
quick-peek-split-pin = Você não pode criar um Split porque a página de onde você abriu este Quick Peek é um pin

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Pesquisar no histórico
# The button that opens the menu of groupings and orders below.
history-group-by = Agrupar por
# The name of the switch between the four lists below.
history-lists-label = Mostrar
history-list-all = Tudo
history-list-closed = Fechadas
history-list-archived = Arquivadas
# Closed tabs that had text typed into their page.
history-list-drafts = Rascunhos
# The name of the switch between the two scopes below.
history-scope-label = Mostrar de
history-scope-this-workspace = Este Workspace
history-scope-all-workspaces = Todos os Workspaces
# The list's name.
history-list-label = Histórico
# The panel's page's title.
history-panel-title = Histórico
history-clear-recent = Limpar histórico recente…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Limpar histórico recente

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Data
history-group-site = Site
history-group-date-site = Data e site
history-group-none = Nenhum
history-sort-recent = Mais recentes
history-sort-visited = Mais visitadas

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Rascunho
history-mark-closed = Fechada
history-mark-archived = Arquivada
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, restaurada
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Workspace excluído

## The list with nothing to show

history-empty-this-workspace = Nenhum histórico neste Workspace
history-empty-all = Nenhum histórico
# Nothing matches the search.
history-empty-matches = Nenhum resultado
history-empty-archived = Nenhuma aba arquivada
history-empty-closed = Nenhuma aba fechada
history-empty-drafts = Nenhum rascunho

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Reabrir aba
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Copiar texto digitado
history-menu-copy-address = Copiar endereço
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Copiar endereço limpo
history-menu-delete-closed-tab = Excluir aba fechada
history-menu-delete-archived-tab = Excluir aba arquivada
history-menu-delete-page = Excluir página
history-menu-open-here = Abrir neste Workspace
history-menu-open-there = Abrir em { $name }
history-menu-open-peek = Abrir em um Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Abrir em um Quick Peek
history-menu-split = Dividir com esta aba
history-menu-create-markup = Criar Markup
history-menu-forget-site = Esquecer este site…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Limpar histórico recente
history-clear-data-title = Limpar dados de navegação
history-clear-on-close-title = Limpar quando o { -brand-short-name } fechar
history-clear-confirm = Limpar
history-clear-on-close-confirm = Salvar alterações
# On the button while the clear runs.
history-clearing = Limpando…
# The name of the menu of time ranges.
history-clear-range-label = Período
history-clear-cancel = Cancelar

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Última hora
history-clear-range-two-hours = Últimas duas horas
history-clear-range-four-hours = Últimas quatro horas
history-clear-range-today = Desde { $time }
history-clear-range-everything = Tudo

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Histórico de downloads e navegação
history-clear-history-note = O { -brand-short-name } esquece os sites que você visitou e os arquivos que você baixou.
history-clear-cookies = Cookies e dados de sites
history-clear-cookies-note = Você é desconectado dos sites, e seus carrinhos de compras ficam vazios.
history-clear-cache = Arquivos e páginas temporários em cache
history-clear-cache-note = O { -brand-short-name } exclui as cópias salvas de páginas e arquivos que ajudam os sites a carregar mais rápido.
history-clear-forms = Informações salvas de formulários
history-clear-forms-note = O { -brand-short-name } esquece os nomes, os endereços de email e tudo o mais que você digitou em formulários.
history-clear-site-settings = Configurações de sites
history-clear-site-settings-note = O { -brand-short-name } faz as permissões e as configurações que você alterou nos sites voltarem aos padrões.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = O { -brand-short-name } faz as permissões e o zoom que você alterou nos sites neste período voltarem aos padrões. Suas outras configurações de sites continuam, a menos que você escolha Tudo.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Histórico de quem
history-clear-scope-device = Histórico deste dispositivo
history-clear-scope-all = Histórico de todos os dispositivos
history-clear-scope-note = Parte do histórico pode continuar nos seus outros dispositivos.
history-clear-everything-warning = O { -brand-short-name } limpa tudo o que você marcou, e a limpeza não pode ser desfeita.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Avisos
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Este dispositivo não está sincronizando com seu outro dispositivo
notices-pairing-refused = O código do seu outro dispositivo não funcionou.
notices-pairing-stopped = O { -brand-short-name } parou de procurar o código do seu outro dispositivo.
notices-pairing-enter-code = Digitar o código novamente
notices-pairing-dismiss = Agora não
notices-search-title = Seu mecanismo de pesquisa mudou
notices-search-engine-removed = { $oldEngine } não está mais disponível no { -brand-short-name }. Agora você pesquisa com { $newEngine }.
notices-search-settings-reset = O { -brand-short-name } não conseguiu ler suas configurações de pesquisa. Agora você pesquisa com { $newEngine }.
notices-search-settings = Configurações de pesquisa
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Feche a outra cópia do { -brand-short-name } para concluir a atualização.
notices-update-other-copy-restart = Atualizar e reiniciar mesmo assim
notices-update-other-copy-dismiss = Agora não
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Fixar na barra de ferramentas

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Histórico
sidebar-markup-notes = Notas de Markup
sidebar-close = Fechar painel lateral
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Redimensionar painel lateral

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Desfazer
# The button that closes the message.
undo-dismiss = Descartar
