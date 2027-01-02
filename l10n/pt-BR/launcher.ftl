# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Abas abertas
launcher-section-favorites =
    .label = Pins e Favoritos
launcher-section-history =
    .label = Histórico
launcher-section-suggestions =
    .label = Sugestões de pesquisa

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Abas recentes

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Sites frequentes

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Pesquisas recentes

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Calculadora
launcher-section-convert =
    .label = Conversão
launcher-section-date =
    .label = Data
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Pesquisa
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Cálculos recentes

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, em { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Comandos do { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Ir para { $name }
launcher-command-go-to-workspace-synonyms = workspace, trocar, mudar, alternar, espaço de trabalho, switch
launcher-command-go-to-workspace-description = Mostrar as abas do Workspace nesta janela
launcher-command-next-workspace = Próximo Workspace
launcher-command-next-workspace-synonyms = trocar workspace, mudar workspace, avançar, seguinte, proximo, espaço, space
launcher-command-next-workspace-description = Mostrar nesta janela o próximo Workspace da sua lista
launcher-command-previous-workspace = Workspace anterior
launcher-command-previous-workspace-synonyms = trocar workspace, mudar workspace, voltar, espaço, space
launcher-command-previous-workspace-description = Mostrar nesta janela o Workspace anterior da sua lista
launcher-command-new-workspace = Novo Workspace
launcher-command-new-workspace-synonyms = adicionar workspace, criar workspace, espaço de trabalho, espaço, space
launcher-command-new-workspace-description = Começar um Workspace vazio para um novo conjunto de abas
launcher-command-rename-workspace = Renomear Workspace
launcher-command-rename-workspace-synonyms = editar workspace, nome, cor, emoji
launcher-command-rename-workspace-description = Alterar o nome, a cor e o emoji deste Workspace
launcher-command-move-tab = Mover esta aba para…
launcher-command-move-tab-synonyms = enviar aba, mandar aba, workspace
launcher-command-move-tab-description = Enviar a aba atual para outro Workspace
launcher-command-rename-tab = Renomear esta aba
launcher-command-rename-tab-synonyms = nome, título, titulo, rótulo, rotulo
launcher-command-rename-tab-description = Dar à aba um nome escolhido por você
launcher-command-remove-tab-name = Remover o nome desta aba
launcher-command-remove-tab-name-synonyms = limpar nome, redefinir nome, desfazer renomear, título da página, titulo da pagina, usar título
launcher-command-remove-tab-name-description = Voltar a mostrar o título da página na aba
launcher-command-pin = Fixar esta aba
launcher-command-pin-synonyms = pin, manter, prender, guardar
launcher-command-pin-description = Transformar a aba em um pin acima das suas abas em todos os Workspaces
launcher-command-pin-here = Fixar esta aba neste Workspace
launcher-command-pin-here-synonyms = pin, manter, prender, só aqui, so aqui, este workspace
launcher-command-pin-here-description = Transformar a aba em um pin acima das suas abas só neste Workspace
launcher-command-unpin = Mover este pin para os Favoritos
launcher-command-unpin-synonyms = desafixar, remover pin, favorito, unpin
launcher-command-unpin-description = Tirar o pin e manter a página nos Favoritos
launcher-command-add-favorite = Adicionar aos Favoritos
launcher-command-add-favorite-synonyms = favorito, favoritar, estrela, marcador, salvar página, salvar pagina, bookmark
launcher-command-add-favorite-description = Salvar a página nos seus Favoritos
launcher-command-manage-favorites = Gerenciar favoritos
launcher-command-manage-favorites-synonyms = favoritos, marcadores, organizar, editar favoritos, biblioteca, bookmarks
launcher-command-manage-favorites-description = Mover, renomear e excluir vários Favoritos de uma vez
launcher-command-copy-address = Copiar endereço
launcher-command-copy-address-synonyms = url, link, copiar link, endereco
launcher-command-copy-address-description = Colocar o endereço da página na área de transferência
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Endereço copiado
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Endereços copiados
launcher-command-copy-clean-address = Copiar endereço limpo
launcher-command-copy-clean-address-synonyms = url, link, copiar link, link limpo, limpar, rastreamento, tracking, utm
launcher-command-copy-clean-address-description = Copiar o endereço da página sem parâmetros de rastreamento
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Endereço limpo copiado
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Endereços limpos copiados
launcher-command-copy-markdown-link = Copiar link em Markdown
launcher-command-copy-markdown-link-synonyms = md, link, copiar link, título, titulo
launcher-command-copy-markdown-link-description = Copiar o título e o endereço da página como um link em Markdown
launcher-command-unload-tab = Suspender esta aba
launcher-command-unload-tab-synonyms = descarregar, memória, memoria, liberar, suspender, dormir, descartar, unload
launcher-command-unload-tab-description = Liberar a memória da aba até você voltar para a aba
launcher-command-keep-tab-loaded = Manter esta aba acordada
launcher-command-keep-tab-loaded-synonyms = manter carregada, nunca suspender, não dormir, nao dormir, memória, memoria, segundo plano
launcher-command-keep-tab-loaded-description = Impedir que o { -brand-short-name } suspenda a aba
launcher-command-let-tab-unload = Deixar esta aba ser suspensa
launcher-command-let-tab-unload-synonyms = manter acordada, manter carregada, suspender, dormir, memória, memoria, descarregar
launcher-command-let-tab-unload-description = Deixar o { -brand-short-name } suspender a aba para economizar memória
launcher-command-duplicate = Duplicar aba
launcher-command-duplicate-synonyms = copiar aba, clonar, aba
launcher-command-duplicate-description = Abrir uma segunda cópia da página em uma nova aba
launcher-command-archive = Arquivar esta aba
launcher-command-archive-synonyms = guardar, inativa, depois, mais tarde
launcher-command-archive-description = Mover a aba para Histórico › Abas arquivadas
launcher-command-reopen-tab = Reabrir aba fechada
launcher-command-reopen-tab-synonyms = desfazer fechar, restaurar aba, aba fechada
launcher-command-reopen-tab-description = Trazer de volta a última aba que você fechou
launcher-command-mute = Silenciar aba
launcher-command-mute-synonyms = som, áudio, audio, silêncio, silencio, mudo
launcher-command-mute-description = Desativar o som da aba
launcher-command-unmute = Ativar som da aba
launcher-command-unmute-synonyms = som, áudio, audio
launcher-command-unmute-description = Voltar a ativar o som da aba
launcher-command-reader-view = Modo de leitura
launcher-command-reader-view-synonyms = leitura, artigo, ler, leitor
launcher-command-reader-view-description = Mostrar o artigo sem o resto do site em volta
launcher-command-split-with = Dividir com…
launcher-command-split-with-synonyms = split, lado a lado, quadro, exibição dividida, exibicao dividida, dividir tela
launcher-command-split-with-description = Mostrar a aba ao lado de outra aba em um Split
launcher-command-close-split = Fechar Split
launcher-command-close-split-synonyms = separar, desfazer split, encerrar split
launcher-command-close-split-description = Separar o Split em abas individuais
launcher-command-swap-panes = Trocar quadros
launcher-command-swap-panes-synonyms = inverter, trocar lados, split
launcher-command-swap-panes-description = Trocar de lado as duas abas do Split
launcher-command-toggle-panel = Mostrar ou ocultar o painel do Workspace
launcher-command-toggle-panel-synonyms = painel lateral, barra lateral, painel, painel do workspace, abas, sidebar
launcher-command-toggle-panel-description = Mostrar ou ocultar a lista das suas abas na lateral da janela
launcher-command-enter-full-screen = Entrar em tela inteira
launcher-command-enter-full-screen-synonyms = tela cheia, fullscreen, apresentação, apresentacao
launcher-command-enter-full-screen-description = Fazer a janela ocupar a tela inteira
launcher-command-exit-full-screen = Sair da tela inteira
launcher-command-exit-full-screen-synonyms = tela cheia, fullscreen, sair, restaurar
launcher-command-exit-full-screen-description = Fazer a janela deixar de ocupar a tela inteira
launcher-command-create-markup = Criar Markup
launcher-command-create-markup-synonyms = markup, anotar, anotação, anotacao, destacar, destaque, nota, notas, comentário, comentario, tarefa, to-do, todo, feedback
launcher-command-create-markup-description = Destacar texto e fixar tarefas e comentários nesta página
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Link copiado com as notas de Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Esta página tem notas ou respostas demais para compartilhar
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = O { -brand-short-name } compartilha até { $notes } notas e { $replies } respostas de uma página.
launcher-command-exit-markup = Sair do Markup
launcher-command-exit-markup-synonyms = markup, anotar, anotação, anotacao, pronto, sair
launcher-command-exit-markup-description = Parar de usar o Markup nesta página
launcher-command-enter-zero-g = Entrar no Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, barra de endereços flutuante, imersivo, sem distrações, sem distracoes, foco, vidro
launcher-command-enter-zero-g-description = Ocultar o painel do Workspace e fazer a barra de endereços flutuar sobre a página
launcher-command-exit-zero-g = Sair do Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, barra de endereços flutuante, sair, restaurar, barra de ferramentas
launcher-command-exit-zero-g-description = Voltar a barra de ferramentas e o painel do Workspace para como estavam antes do Zero-G
launcher-command-site-privacy = Privacidade e segurança
launcher-command-site-privacy-synonyms = site, rastreadores, permissões, permissoes, escudo, proteções, protecoes
launcher-command-site-privacy-description = Ver o que o { -brand-short-name } bloqueia no site e alterar as proteções do site
launcher-command-site-settings = Configurações do site
launcher-command-site-settings-synonyms = permissões, permissoes, câmera, camera, microfone, localização, localizacao, notificações, notificacoes, mídia, midia, reprodução automática, autoplay, javascript
launcher-command-site-settings-description = Escolher o que o site pode usar, como a câmera e sua localização
launcher-command-style-site = Aplicar Colorshift a este site
launcher-command-style-site-synonyms = colorshift, estilo, boost, cores, modo escuro, dark mode, fonte, tema, aparência, aparencia
launcher-command-style-site-description = Alterar as cores e as fontes do site
launcher-command-clear-site-data = Limpar dados do site
launcher-command-clear-site-data-synonyms = cookies, sair, desconectar, esquecer site
launcher-command-clear-site-data-description = Excluir os cookies e os dados armazenados do site
launcher-command-block-javascript = Bloquear JavaScript
launcher-command-block-javascript-description = Impedir a execução de scripts no site
launcher-command-allow-javascript = Permitir JavaScript
launcher-command-allow-javascript-description = Voltar a permitir a execução de scripts no site
launcher-command-javascript-synonyms = js, scripts, javascript
launcher-command-give-back = Devolver Workspace
launcher-command-give-back-synonyms = agente, devolver controle
launcher-command-give-back-description = Devolver o Workspace ao agente de quem você assumiu o controle
launcher-command-agent-settings = Configurações de acesso de agentes
launcher-command-agent-settings-synonyms = agentes, mcp, pareamento, parear, ia
launcher-command-agent-settings-description = Ativar o acesso de agentes, conectar aplicativos de IA e escolher o que cada agente pareado pode fazer
launcher-command-settings-general = Configurações gerais
launcher-command-settings-general-description = Definir o { -brand-short-name } como navegador padrão e alterar a página inicial, os idiomas e o desempenho
launcher-command-settings-appearance = Configurações de aparência
launcher-command-settings-appearance-description = Alterar o tema, a disposição da janela, a barra de endereços, o zoom, as fontes e o contraste
launcher-command-settings-tabs = Configurações de abas
launcher-command-settings-tabs-description = Alterar quando as abas inativas são arquivadas e como você passa de uma aba a outra
launcher-command-settings-links = Configurações de links
launcher-command-settings-links-description = Escolher onde abrem os links de outros aplicativos e os links das páginas
launcher-command-settings-search = Configurações de pesquisa e do Launcher
launcher-command-settings-search-description = Escolher seu mecanismo de pesquisa e o que o Launcher sugere
launcher-command-settings-downloads = Configurações de downloads
launcher-command-settings-downloads-description = Escolher onde os arquivos são salvos e o que abre cada tipo de arquivo
launcher-command-settings-privacy = Configurações de privacidade e proteção
launcher-command-settings-privacy-description = Alterar o bloqueio de anúncios e rastreadores, a proteção contra fingerprinting e as conexões seguras
launcher-command-settings-history = Configurações de histórico e dados
launcher-command-settings-history-description = Escolher o que o { -brand-short-name } memoriza e limpar cookies e dados de sites
launcher-command-settings-passwords = Configurações de senhas
launcher-command-settings-passwords-description = Escolher seu gerenciador de senhas e gerenciar chaves de segurança
launcher-command-settings-sites = Configurações de sites
launcher-command-settings-sites-description = Ver e alterar o que cada site pode usar
launcher-command-settings-sync = Configurações de sincronização e dispositivos
launcher-command-settings-sync-description = Sincronizar seus Workspaces e ver seus dispositivos
launcher-command-settings-keyboard = Configurações de atalhos de teclado
launcher-command-settings-keyboard-description = Ver e alterar os atalhos de teclado do { -brand-short-name }
launcher-command-settings-synonyms = preferências, preferencias, opções, opcoes, ajustes, configuracoes
launcher-command-downloads = Downloads
launcher-command-downloads-synonyms = arquivos, baixados, baixar
launcher-command-downloads-description = Ver os arquivos que você baixou
launcher-command-extensions = Extensões
launcher-command-extensions-synonyms = complementos, add-ons, addons, plugins, extensoes
launcher-command-extensions-description = Adicionar, remover e configurar suas extensões
launcher-command-new-peek = Nova janela Peek
launcher-command-new-peek-synonyms = Peek, descartável, descartavel, temporária, temporaria
launcher-command-new-peek-description = Abrir um Peek vazio para uma página que você não vai guardar em um Workspace
launcher-command-private-window = Nova janela privativa
launcher-command-private-window-synonyms = anônima, anonima, privada, incognito, navegação privativa, navegacao privativa
launcher-command-private-window-description = Navegar sem guardar histórico nem cookies depois que você fechar a janela
launcher-command-print = Imprimir
launcher-command-print-synonyms = impressora
launcher-command-print-description = Enviar a página para uma impressora
launcher-command-save-pdf = Salvar como PDF
launcher-command-save-pdf-synonyms = pdf, exportar
launcher-command-save-pdf-description = Abrir a visualização de impressão, pronta para salvar a página como PDF
launcher-command-screenshot = Capturar tela
launcher-command-screenshot-synonyms = captura, captura de tela, print, screenshot
launcher-command-screenshot-description = Capturar a página inteira ou uma parte como imagem
launcher-command-translate = Traduzir texto
launcher-command-translate-synonyms = idioma, língua, lingua, tradução, traducao
launcher-command-translate-description = Abrir uma aba que traduz o texto que você digitar ou colar
launcher-command-clear-history = Limpar histórico
launcher-command-clear-history-synonyms = excluir histórico, apagar historico, esquecer, cache, cookies
launcher-command-clear-history-description = Escolher quais itens do histórico, cookies e cache excluir
launcher-command-restart = Reiniciar o { -brand-short-name }
launcher-command-restart-synonyms = reiniciar, reabrir, reboot
launcher-command-restart-description = Fechar e reabrir o { -brand-short-name } com suas abas
launcher-command-inspect = Inspecionar página
launcher-command-inspect-synonyms = devtools, ferramentas de desenvolvimento, inspetor
launcher-command-inspect-description = Abrir as ferramentas de desenvolvimento na página
launcher-command-view-source = Ver código-fonte da página
launcher-command-view-source-synonyms = código-fonte, codigo fonte, fonte, html
launcher-command-view-source-description = Mostrar o HTML da página
launcher-command-color-picker = Seletor de cores
launcher-command-color-picker-synonyms = cor, conta-gotas, eyedropper
launcher-command-color-picker-description = Selecionar uma cor de qualquer lugar da página
launcher-command-history = Histórico
launcher-command-history-synonyms = visitadas, páginas anteriores, paginas anteriores, arquivo, historico
launcher-command-history-description = Pesquisar nas páginas que você visitou

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Escolha um Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Escolha uma aba
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Abas
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Atual
launcher-choice-new-workspace = Novo Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Novo Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Voltar
    .title = Voltar

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Abrir
launcher-hint-search = Pesquisar
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Abrir em nova aba
launcher-hint-search-new-tab = Pesquisar em nova aba
launcher-hint-switch-tab = Ir para a aba
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Ir para { $workspace }
launcher-hint-pin = Ir para o pin
launcher-hint-favorite = Ir para o favorito
launcher-hint-run = Executar
launcher-hint-choose = Escolher
launcher-hint-move-here = Mover para cá
launcher-hint-split = Dividir
launcher-hint-create = Criar
# On the answer card, which Enter copies.
launcher-hint-copy = Copiar
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Usar

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Escolher
launcher-foot-open = Abrir
launcher-foot-new-tab = Nova aba
launcher-foot-new-peek = Novo Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Abrir Workspace em nova janela
launcher-foot-split = Dividir
launcher-foot-split-with-tab = Dividir com esta aba
launcher-foot-remove = Remover
launcher-foot-runs-anywhere = Executa este comando de qualquer lugar
launcher-foot-no-shortcut = Sem atalho
launcher-foot-opens-list = Abre uma lista
launcher-foot-back = Voltar
launcher-foot-close = Fechar
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Outras formas
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Cálculos recentes

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Copiar
    .aria-label = Copiar resposta
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Copiado
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Termine a conta para atualizar a resposta

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binário
launcher-answer-form-fraction = Fração
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Arredondado
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Científica
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Semanas
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Dias úteis

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Comprimento
launcher-answer-kind-mass = Peso
launcher-answer-kind-speed = Velocidade
launcher-answer-kind-angle = Ângulo
launcher-answer-kind-force = Força
launcher-answer-kind-temperature = Temperatura
launcher-answer-kind-timezone = Fuso horário
launcher-answer-kind-data = Tamanho de dados

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] dia
       *[other] dias
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } semana
       *[other] { $weeks } semanas
    }, { $days ->
        [one] { $days } dia
       *[other] { $days } dias
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, no Workspace de { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Pesquise, vá para uma aba ou execute um comando

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Abrir o Launcher
launcher-keys-new-tab = Abrir em nova aba
launcher-keys-new-peek = Abrir em um Peek
launcher-keys-split = Abrir ao lado desta aba em um Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Dica: pressione <kbd>{ $key }</kbd> para pesquisar, trocar de aba ou executar um comando.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Escolha o que o Launcher lista enquanto você digita e quantas linhas de cada seção. Arraste uma linha para mudar a ordem.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Linhas de { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = O { -brand-short-name } envia o que você digita ao seu mecanismo de pesquisa padrão.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Coisas que o { -brand-short-name } pode fazer, como Novo Workspace ou Copiar endereço limpo.
# The switch under Search suggestions.
launcher-settings-private = Mostrar sugestões de pesquisa também em janelas privativas
