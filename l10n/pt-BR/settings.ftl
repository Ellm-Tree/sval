# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Configurações
# The name of the list of categories, said by a screen reader.
settings-page-nav = Configurações
# The search field's name and the words in it while it is empty.
settings-page-search = Procurar nas Configurações
# The name of the button that opens the user's Sval Card.
settings-page-card = Seu Cartão do { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Nenhuma configuração encontrada
settings-page-no-results-body = Confira a grafia ou tente outra palavra.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Avançado

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Cancelar
# Adds the item typed into a row that adds to a list.
settings-ui-add = Adicionar
# Beside a line that says what just changed.
settings-ui-undo = Desfazer
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } de { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Voltar para { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Geral
settings-pane-appearance = Aparência
settings-pane-tabs = Abas
settings-pane-links = Links
settings-pane-search = Pesquisa e Launcher
settings-pane-downloads = Downloads
settings-pane-privacy = Privacidade e proteção
settings-pane-browsing-data = Histórico e dados
settings-pane-passwords = Senhas
settings-pane-sites = Sites
settings-pane-extensions = Extensões
settings-pane-agents = Agentes
settings-pane-devices = Sincronização e dispositivos
settings-pane-keyboard = Atalhos de teclado
settings-pane-about = Sobre o { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Histórico

## Headings over a group of a category's sections

settings-heading-accessibility = Acessibilidade
settings-heading-blocking = Bloqueio e rastreamento
settings-heading-connections = Conexões
settings-heading-warnings = Alertas

## General: Default browser

settings-default-is = O { -brand-short-name } é seu navegador padrão.
settings-default-is-not = O { -brand-short-name } não é seu navegador padrão.
settings-default-keywords = navegador padrão padrao verificar default browser
settings-default-check-label = Verificar quando o { -brand-short-name } iniciar
settings-default-check-description = Se outro navegador tiver virado o padrão, o { -brand-short-name } pergunta se você quer voltar.

## General: New tabs

settings-new-tabs-label = Novas abas
settings-new-tabs-description = Um Workspace sem abas também começa com uma nova aba.
settings-new-tabs-keywords = página inicial pagina inicial home homepage nova aba nova janela em branco endereço endereco
settings-new-tabs-open-with = Novas abas abrem com
# The page Sval shows in a new tab.
settings-new-tabs-home = Página inicial do { -brand-short-name }
settings-new-tabs-blank = Uma página em branco
settings-new-tabs-custom = Uma página que você escolhe
settings-new-tabs-address = Endereço da página
settings-new-tabs-favorites = Mostrar pins na Página inicial do { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Confirmações
settings-confirmations-keywords = sair fechar avisar confirmar perguntar abas quit
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Perguntar antes de sair com { $key }
settings-confirmations-many-tabs = Perguntar antes de abrir muitas abas de uma vez

## General: Sval's language, Website language and Spelling

settings-language-label = Idioma do { -brand-short-name }
settings-language-description = O idioma dos menus, das mensagens e das notificações do { -brand-short-name }.
settings-language-preferred = Idioma
settings-language-keywords = idioma língua lingua linguagem tradução traducao language locale
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = O { -brand-short-name } está baixando { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = O { -brand-short-name } não conseguiu baixar { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = O { -brand-short-name } não conseguiu carregar os outros idiomas.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Tentar novamente
settings-website-language-label = Idioma dos sites
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Os sites disponíveis em vários idiomas usam o primeiro idioma desta lista. Para deixar os sites recorrerem aos outros, ative Informar aos sites todos os seus idiomas em Privacidade e proteção › Fingerprinting.
settings-website-language-keywords = idioma língua lingua sites páginas paginas language locale
settings-website-language-order = Idiomas, em ordem
settings-website-language-add = Adicionar idioma
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Adicionar um idioma
settings-website-language-add-placeholder = Pesquisar idiomas
settings-website-language-add-none = Nenhum idioma encontrado.
settings-spelling-label = Ortografia
settings-spelling-keywords = ortografia corretor verificação ortográfica dicionário dicionario dicionários spell check
settings-spelling-installed = Dicionários instalados
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Vem com o { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Remover { $name }
settings-spelling-more = Obter mais dicionários

## General: Media

settings-media-pip-label = Mostrar o botão de picture-in-picture nos vídeos
settings-media-pip-description = O picture-in-picture reproduz um vídeo em uma janela pequena que fica por cima das suas outras janelas.
settings-media-pip-switching = Passar um vídeo em reprodução para picture-in-picture quando você troca de aba
settings-media-drm-label = Reproduzir vídeo protegido contra cópia (DRM)
settings-media-drm-description = Serviços de streaming como a Netflix precisam de DRM para reproduzir vídeo. O { -brand-short-name } baixa o software Widevine do Google quando você ativa o DRM.
settings-media-keys-label = Controlar o que está tocando com as teclas de mídia
settings-media-keys-description = As teclas de reproduzir, pausar e pular do seu teclado ou fone funcionam no { -brand-short-name }, mesmo enquanto você está em outro aplicativo.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = Escolha claro ou escuro para o { -brand-short-name } e para os sites que têm versão escura.
settings-theme-follow-system = Seguir o sistema
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Usar as cores do tema do Omarchy
settings-theme-omarchy-description = As janelas do { -brand-short-name } partem do fundo do seu tema do Omarchy e vão passando para a cor de cada Workspace.
settings-theme-transparency-label = Mostrar a transparência dos Workspaces
settings-theme-transparency-description = Desative esta configuração para deixar as janelas, os menus e os diálogos do { -brand-short-name } opacos neste dispositivo, e assim o { -brand-short-name } usa menos o chip gráfico.
settings-theme-manage = Gerenciar temas

## Appearance: Accessibility

settings-text-size-label = Tamanho do texto
settings-text-size-description = Escolha o tamanho do texto nas janelas, nos menus e nos diálogos do { -brand-short-name }. Os sites continuam do mesmo tamanho.
settings-text-size-keywords = maior aumentar fonte letra acessibilidade bigger larger font
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Zoom
settings-zoom-description = Os sites abrem neste tamanho.
settings-zoom-default = Zoom padrão
settings-fonts-label = Fontes
settings-fonts-description = Os sites usam esta fonte e este tamanho quando não escolhem os próprios.
settings-fonts-font = Fonte
settings-fonts-size = Tamanho
settings-fonts-more = Mais configurações de fontes
settings-colors-label = Cores e links
settings-colors-description = Para um contraste mais estável, o { -brand-short-name } pode mostrar todos os sites nas cores que você escolher.
settings-colors-replace = Substituir as cores dos sites pelas suas
settings-colors-replace-auto = Só quando seu sistema pedir mais contraste
settings-colors-replace-never = Nunca
settings-colors-replace-always = Sempre
settings-colors-choose = Escolher cores…
settings-scrolling-label = Rolagem
settings-scrolling-keywords = rolagem suave rolagem automática automatica smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Usar rolagem automática
settings-scrolling-autoscroll-description = Clique com o botão do meio do mouse em uma página e mova o ponteiro para rolar.
settings-keyboard-nav-label = Teclado nas páginas web
settings-keyboard-nav-keywords = tecla tab foco teclas de cursor cursor de texto procurar ao digitar caret
settings-keyboard-nav-caret-label = Percorrer as páginas com um cursor de texto
settings-keyboard-nav-caret-description = As teclas de seta movem um cursor pelo texto da página, como em um documento.
settings-keyboard-nav-find-typing = Procurar texto na página assim que você começar a digitar

## Search and Launcher

settings-search-before-label = Antes de você digitar
settings-search-before-description = Escolha o que o Launcher lista junto com suas abas recentes antes de você digitar.
settings-search-before-keywords = barra de endereços enderecos launcher vazio sites frequentes recentes address bar
settings-search-before-frequent = Sites frequentes
settings-search-before-recent = Pesquisas recentes
settings-search-engines-label = Mecanismos de pesquisa
settings-search-engines-description = Para pesquisar com outro mecanismo, digite no Launcher a palavra-chave do mecanismo e depois sua pesquisa.
settings-search-engines-keywords = mecanismo de pesquisa padrão padrao buscador busca atalhos palavras-chave search engine
settings-search-engines-default = Mecanismo de pesquisa padrão

## Downloads

settings-downloads-folder-label = Onde salvar downloads
settings-downloads-folder-description = O { -brand-short-name } salva os downloads nesta pasta.
settings-downloads-always-ask = Perguntar onde salvar cada arquivo
settings-file-types-label = Arquivos e aplicativos
settings-file-types-description = Escolha o que o { -brand-short-name } faz com cada tipo de arquivo e com links que abrem outro aplicativo, como links de email.
settings-file-types-other = Para todos os outros tipos de arquivo
settings-file-types-other-save = Salvar o arquivo
settings-file-types-other-ask = Perguntar se é para abrir ou salvar o arquivo

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Conexões seguras
settings-https-description = Uma conexão segura impede que outras pessoas na sua rede leiam ou alterem uma página. Perguntar antes de um site carregar sem conexão segura se chama Modo somente HTTPS.
settings-https-ask = Perguntar antes de carregar um site sem conexão segura
settings-https-ask-every-window = Em todas as janelas
settings-https-ask-private = Só em janelas privativas
settings-https-ask-never = Nunca
settings-https-ask-never-description = O { -brand-short-name } continua usando conexão segura em alguns sites.
settings-https-exceptions = Sites que podem carregar sem conexão segura
settings-dangerous-label = Sites e downloads perigosos
settings-dangerous-description = O { -brand-short-name } compara sites e downloads com listas de golpes e softwares nocivos conhecidos.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Com qualquer uma destas opções desativada, você tem menos proteção contra golpes, sites nocivos e downloads perigosos.
settings-dangerous-sites = Bloquear sites perigosos e enganosos
settings-dangerous-downloads = Bloquear downloads perigosos
settings-dangerous-uncommon = Avisar sobre software indesejado e incomum

## History and data: History

settings-history-label = Histórico
settings-history-description = Escolha o que o { -brand-short-name } memoriza depois que você fecha o navegador.
settings-history-remember = Memorizar o histórico
settings-history-custom = Memorizar só o que você escolher
settings-history-never = Nunca memorizar o histórico
settings-history-never-description = O { -brand-short-name } para de salvar as páginas que você visita, seus downloads e o que você digita em campos de pesquisa e formulários. O histórico já salvo continua até você limpar.
settings-history-choices-label = O que o { -brand-short-name } memoriza
settings-history-choices-description = Escolha se o { -brand-short-name } salva seu histórico de navegação, de downloads, de pesquisas e de formulários.

## Privacy and protection: Advanced

settings-certificates-label = Certificados
settings-certificates-description = Um certificado comprova que uma conexão segura chega ao site verdadeiro.
settings-certificates-third-party-label = Confiar nos certificados raiz instalados neste dispositivo
settings-certificates-third-party-description = Softwares de segurança e empresas instalam certificados próprios para verificar conexões seguras.
settings-proxy-label = Proxy
settings-proxy-description = Um proxy fica entre o { -brand-short-name } e a internet, como o que sua empresa mantém.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Instalação de atualizações
settings-help-label = Ajuda
settings-help-docs = Documentação do { -brand-short-name }
settings-help-privacy = Política de privacidade
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval no Reddit
settings-help-bluesky = { -brand-short-name } no Bluesky
settings-import-export-label = Importar e exportar
settings-import-export-description = Traga suas abas, seus Favoritos e seu histórico de outro navegador, ou leve tudo para outro navegador.

## General: Battery and performance

settings-battery-label = Bateria e desempenho
settings-battery-keywords = economia de bateria energia tomada carregador desempenho performance aceleração de hardware aceleracao battery saver
settings-battery-saver-label = Ativar a Economia de bateria
settings-battery-saver-description = A Economia de bateria faz sua bateria durar mais. Com a Economia de bateria ativada, o { -brand-short-name } desenha menos quadros em uma tela rápida, desacelera as abas em segundo plano e suspende um Workspace 30 minutos depois que você sai dele.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Quando este dispositivo estiver na bateria
settings-battery-saver-always = Sempre
settings-battery-saver-never = Nunca
settings-battery-acceleration-label = Usar aceleração de hardware
settings-battery-acceleration-description = O { -brand-short-name } desenha páginas e vídeos com o chip gráfico deste dispositivo. Se as páginas aparecerem erradas ou o vídeo travar, desative a aceleração de hardware e reinicie o { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = A Economia de bateria está ativada
settings-battery-notice-body = O { -brand-short-name } desenha menos quadros em uma tela rápida, desacelera as abas em segundo plano e suspende um Workspace 30 minutos depois que você sai dele.
settings-battery-notice-settings = Configurações da Economia de bateria
settings-battery-notice-off = Desativar por enquanto

## Appearance: Workspace panel

settings-panel-label = Painel do Workspace
settings-panel-description = O painel do Workspace é onde ficam suas abas e seus grupos.
settings-panel-keywords = painel lado esquerda direita borda pins linhas fileiras panel
settings-panel-side-label = Lado da janela
settings-panel-side-left = Esquerda
settings-panel-side-right = Direita
settings-panel-side-failed = Não foi possível mover o painel do Workspace.
settings-panel-reveal-label = Mostrar o painel do Workspace oculto na borda da janela
settings-panel-reveal-description = Deixe o ponteiro na borda da janela para trazer o painel do Workspace de volta.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Deixar o ponteiro na borda também é como você alcança a barra de ferramentas com o mouse enquanto o painel do Workspace está oculto.
settings-panel-pins-rows = Linhas de pins a mostrar

## Appearance: Workspace switcher

settings-switcher-label = Seletor de Workspaces
settings-switcher-description = O seletor fica no alto do painel do Workspace e leva você de um Workspace a outro.
settings-switcher-keywords = seletor alternador faixa menu nomes rolar workspaces switcher strip
settings-switcher-show-as = Mostrar seus Workspaces como
settings-switcher-menu = Menu
settings-switcher-menu-description = Um botão que mostra o nome do Workspace em que você está e abre a lista dos seus Workspaces.
settings-switcher-strip = Faixa
settings-switcher-strip-description = Uma fileira com todos os seus Workspaces.
settings-switcher-names-label = Nomes dos Workspaces na faixa
settings-switcher-names-all = Todos os Workspaces
settings-switcher-names-current = Só o Workspace atual
settings-switcher-names-none = Nenhum
settings-switcher-names-none-description = Aponte para o ícone de um Workspace para ver o nome do Workspace.
settings-switcher-name-place-label = Onde fica o nome de um Workspace
settings-switcher-name-place-below = Abaixo do ícone
settings-switcher-name-place-beside = Ao lado do ícone
settings-switcher-wheel-label = Rolar sobre a faixa com o mouse ou o trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Desliza a faixa
settings-switcher-wheel-switch = Troca de Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Barra de endereços e barra de ferramentas
settings-toolbar-keywords = endereço endereco barra de ferramentas zero-g flutuante tela inteira tela cheia toolbar
settings-toolbar-place-label = Onde ficam a barra de endereços e a barra de ferramentas
settings-toolbar-place-above = No alto da janela
settings-toolbar-place-above-description = A barra de endereços e os botões da barra de ferramentas ficam em uma fileira no alto da janela.
settings-toolbar-place-panel = No painel do Workspace
settings-toolbar-place-panel-description = A barra de endereços e os botões da barra de ferramentas ficam no alto do painel do Workspace, e a página ocupa toda a altura da janela.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = O painel do Workspace fica oculto, e a barra de endereços e os controles do site flutuam em uma barra de vidro sobre o alto da página.
settings-toolbar-fullscreen-autohide = Ocultar a barra de ferramentas em tela inteira

## Appearance: Addresses in the address bar

settings-address-display-label = Endereços na barra de endereços
settings-address-display-keywords = endereço endereco url domínio dominio caminho completo termos de pesquisa address
settings-address-display-how-much = Quanto do endereço de uma página mostrar
settings-address-display-domain = Nome do site
settings-address-display-path = Site e caminho
settings-address-display-full = Endereço completo
settings-address-display-search-terms = Em uma página de resultados de pesquisa, mostrar as palavras pesquisadas no lugar do endereço

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Botões da barra de endereços
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Escolha os botões que ficam na barra de endereços em todos os sites. Você também pode fixar um botão pelo menu Configurações do site.
settings-address-pins-keywords = fixar barra de ferramentas botões botoes javascript snip remover markup colorshift endereço limpo endereco pin
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Ativa ou desativa o JavaScript no site em que você está e recarrega a aba.
settings-address-pin-remove = Remover deste site
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Remove uma parte de um site toda vez que você visita, como uma regra em Meus filtros.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Remove uma parte da página aberta até você recarregar.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Adicione tarefas, comentários e destaques à página e compartilhe.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Muda a aparência, para você, do site em que você está.
settings-address-pin-clean-address = Copiar endereço limpo
settings-address-pin-clean-address-description = Copia o endereço da página sem os códigos de rastreamento que os sites adicionam aos links.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = O ajuste Reduzir transparência do macOS está ativado.
settings-transparency-system-windows = A configuração Efeitos de transparência do Windows está desativada.
settings-transparency-system-linux = A configuração de alto contraste do seu ambiente de trabalho está ativada.
settings-transparency-unsupported-windows = A transparência precisa do Windows 11 versão 22H2 ou posterior.
settings-transparency-unsupported-linux = A transparência não funciona no seu ambiente de trabalho Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = A transparência está desativada neste dispositivo.

## Tabs: Idle tabs

settings-archive-label = Abas inativas
# "Archived Tabs" is a part of the History window.
settings-archive-description = As abas que você não usou em nenhum dispositivo saem do Workspace. Você encontra as abas no Histórico, em Abas arquivadas.
settings-archive-keywords = arquivar abas inativas fechar automaticamente sem uso grupos splits nunca archive idle
settings-archive-tabs = Arquivar abas inativas nos Workspaces
# A menu of the four times below follows this label.
settings-archive-tabs-after = Uma aba fica inativa depois de
settings-archive-tabs-after-12h = 12 horas
settings-archive-tabs-after-24h = 24 horas
settings-archive-tabs-after-7d = 7 dias
settings-archive-tabs-after-30d = 30 dias
settings-archive-groups-label = Arquivar também abas em grupos e Splits
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Uma aba que você definir como Nunca arquivar continua no Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Manter abas arquivadas por
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } dia
       *[other] { $days } dias
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Arquivar Peeks inativos
# A menu of the four times below follows this label.
settings-archive-peeks-after = Um Peek fica inativo depois de
settings-archive-peeks-after-hour = 1 hora
settings-archive-peeks-after-six-hours = 6 horas
settings-archive-peeks-after-day = 1 dia
settings-archive-peeks-after-week = 1 semana

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feeds
settings-feeds-keywords = satellite feeds rss atom lidos ocultar publicações publicacoes posts
settings-feeds-hide-read = Ocultar publicações de RSS depois que você ler

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Troca de abas e de Workspaces
settings-tab-switching-keywords = prévia previa de aba apontar ctrl tab recentes deslizar workspaces preview swipe
settings-tab-switching-preview-label = Mostrar uma prévia quando você aponta para uma aba
settings-tab-switching-preview-description = A prévia também aparece quando você vai para uma aba pelo teclado.
settings-tab-switching-recent-label = { $keys } passa pelas abas usadas recentemente
settings-tab-switching-recent-description = Continue segurando a primeira tecla e pressione Tab de novo para voltar mais. Com esta opção desativada, { $keys } vai para a próxima aba do Workspace.
settings-tab-switching-swipe-label = Deslizar para os lados sobre o painel do Workspace para trocar de Workspace
settings-tab-switching-swipe-description = Deslize para a esquerda ou para a direita com dois dedos, ou role para os lados com o mouse, e cada gesto move a janela um Workspace. Para usar a roda principal do mouse, segure Shift enquanto rola.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Comando
settings-keyboard-column-shortcut = Atalho
settings-keyboard-column-actions = Ações
# The buttons beside a shortcut.
settings-keyboard-change = Alterar
settings-keyboard-cancel = Cancelar
settings-keyboard-clear = Limpar
settings-keyboard-reset = Redefinir
# In a shortcut's place for a command that has none.
settings-keyboard-none = Nenhum
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Desativado
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Novo atalho para { $command }
settings-keyboard-new-shortcut-placeholder = Pressione a nova tecla
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Novo clique para { $command }
settings-keyboard-new-click-placeholder = Segure as teclas e clique aqui
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Não é uma tecla de atalho

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = O clique com o botão do meio abre uma nova aba
settings-keyboard-click-menu = { $click } abre o menu de contexto
settings-keyboard-click-tab = { $click } abre uma nova aba
settings-keyboard-click-peek = { $click } abre um Peek
settings-keyboard-click-other = { $click } não pode abrir um Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Passar { $shortcut } para { $command }?
settings-keyboard-conflict-body = { $shortcut } é o atalho de { $other }, que vai ficar sem atalho.
settings-keyboard-conflict-ok = Passar atalho

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Redefinir todos os atalhos?
settings-keyboard-reset-all-body = Todos os atalhos que você alterou voltam ao padrão do { -brand-short-name }.
settings-keyboard-reset-all-ok = Redefinir tudo
# The button that asks the question.
settings-keyboard-reset-all = Redefinir todos os atalhos
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Suas extensões adicionam estes atalhos.

## Links: Links from other apps

settings-links-apps-label = Links de outros aplicativos
settings-links-apps-keywords = peek links externos avisar recarregar isolado arquivar inativo
settings-links-peek-label = Abrir links de outros aplicativos em um Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Um Peek abre em uma janela pequena sobre o aplicativo e não faz parte de nenhum Workspace. Para guardar a página, abra a página em um Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Os links de outros aplicativos abrem como uma nova aba na janela que está à frente.
settings-links-peek-warn-label = Avisar antes de a página de um Peek recarregar
settings-links-peek-warn-description = A página de um Peek precisa recarregar para abrir em um Workspace com logins diferentes, como um Workspace isolado. A página perde o que você digitou, e talvez você precise entrar novamente.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Links nas páginas
settings-links-pages-keywords = quick peek pins nova aba segundo plano foco
settings-links-quick-peek-label = Abrir um link em um Quick Peek com { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = O link abre sobre a aba atual, com os logins da aba. Para mudar o clique, vá em Configurações › Atalhos de teclado.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Com esta opção desativada, { $click } funciona como funciona sem o { -brand-short-name }.
settings-links-pins-quick-peek = Abrir os links de um pin em um Quick Peek quando o link leva a outro site ou abre uma nova aba
settings-links-switch-to-new-tabs = Quando um link abrir em uma nova aba, ir para a nova aba

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Uma regra envia os links de um site vindos de outros aplicativos para o Workspace que você escolher. Um link que corresponde à regra abre em um Peek com os logins do Workspace, e o botão do Peek passa a página para o Workspace. Quando os Peeks estão desativados ou a regra tem Pular o Peek ativado, o link abre como uma nova aba no Workspace. O { -brand-short-name } usa a primeira regra que corresponder.
settings-links-rules-keywords = regras direcionar encaminhar roteamento dock docking workspace
settings-links-rules-empty-title = Ainda não há regras
settings-links-rules-empty-body = Adicione uma regra para direcionar a um Workspace os links de um site vindos de outros aplicativos.
# The name of the list of rules.
settings-links-rules-list = Regras, em ordem
settings-links-rules-add = Adicionar regra

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Site
settings-links-rule-kind-contains = Endereço contém
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Mover a regra { $number }, { $value }
settings-links-rule-edit = Editar a regra { $number }
settings-links-rule-edit-tooltip = Editar regra
settings-links-rule-delete = Excluir a regra { $number }
settings-links-rule-delete-tooltip = Excluir regra
settings-links-rule-deleted = A regra { $number }, { $rule }, foi excluída.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Esta regra nunca é aplicada.
settings-links-rule-never-applies-why = A regra { $number }, { $rule }, sempre corresponde antes.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Abre como aba
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Isolado: os sites aqui não veem os logins de outros Workspaces
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Nenhum Workspace
settings-links-rule-no-workspace-peek = O Workspace desta regra foi excluído. Escolha outro Workspace, ou os links abrem em um Peek.
settings-links-rule-no-workspace-tab = O Workspace desta regra foi excluído. Escolha outro Workspace, ou os links abrem como uma nova aba na janela que está à frente.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Site ou parte de um endereço
settings-links-form-add-name = Adicionar uma regra
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Corresponder por
settings-links-form-open-in = Abrir em
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Escolha um Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (isolado)
settings-links-rule-skip-peek = Pular o Peek
settings-links-form-save = Salvar
settings-links-form-hint-site = Digite um site, como notion.so, ou cole um endereço.
settings-links-form-hint-contains = Digite parte de um endereço, como github.com/acme.
settings-links-form-invalid-site = Digite um site, como notion.so, ou cole um endereço.
settings-links-form-invalid-contains = Use pelo menos 3 caracteres, sem espaços.
settings-links-form-duplicate = A regra { $number } já é para { $rule }.
settings-links-form-needs-workspace = Escolha um Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Quando outro aplicativo abre um link para { $value } ou um subdomínio de { $value }, o { -brand-short-name } abre a página em um Peek com os logins de “{ $workspace }”.
settings-links-form-preview-site-tab = Quando outro aplicativo abre um link para { $value } ou um subdomínio de { $value }, o { -brand-short-name } abre a página como uma nova aba em “{ $workspace }”.
settings-links-form-preview-site-skip = Quando outro aplicativo abre um link para { $value } ou um subdomínio de { $value }, o { -brand-short-name } abre a página como uma nova aba em “{ $workspace }”, sem passar pela janela Peek de costume.
settings-links-form-preview-contains-peek = Quando outro aplicativo abre um link com “{ $value }” no endereço, o { -brand-short-name } abre a página em um Peek com os logins de “{ $workspace }”.
settings-links-form-preview-contains-tab = Quando outro aplicativo abre um link com “{ $value }” no endereço, o { -brand-short-name } abre a página como uma nova aba em “{ $workspace }”.
settings-links-form-preview-contains-skip = Quando outro aplicativo abre um link com “{ $value }” no endereço, o { -brand-short-name } abre a página como uma nova aba em “{ $workspace }”, sem passar pela janela Peek de costume.
settings-links-form-isolated = “{ $workspace }” é um Workspace isolado.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = A regra { $number }, { $rule }, sempre corresponde antes, então esta regra nunca seria aplicada. Você ainda pode salvar esta regra e depois arrastar a regra para cima da regra { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] A regra { $numbers } nunca seria aplicada depois disso.
       *[other] As regras { $numbers } nunca seriam aplicadas depois disso.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } e { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = A regra { $number } foi adicionada.
settings-links-form-saved = A regra { $number } foi salva.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Salvo.
settings-kagi-link-not-set = Não definido.
settings-kagi-link-refused = Isso não é um Session Link do Kagi. Copie o link novamente no Kagi.
settings-kagi-signed-in = Conectado ao Kagi.
settings-kagi-sign-in-opened = Entre no Kagi na janela que abriu.
settings-kagi-sign-in = Entrar no Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Verificar novamente
settings-kagi-link-lead = Se seu plano do Kagi não tem Privacy Pass, cole seu Session Link para pesquisar em janelas privativas.
settings-kagi-link-label = Session Link do Kagi
settings-kagi-link-save = Salvar
settings-kagi-link-clear = Limpar

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Janelas privativas: conectadas com Privacy Pass. Resta { $count } pesquisa.
       *[other] Janelas privativas: conectadas com Privacy Pass. Restam { $count } pesquisas.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Janelas privativas: você usou as pesquisas com Privacy Pass deste mês. As pesquisas são renovadas em { $date }.
settings-kagi-private-unsupported-link = Seu plano do Kagi não inclui Privacy Pass, então as janelas privativas usam seu Session Link.
settings-kagi-private-unsupported = Seu plano do Kagi não inclui Privacy Pass, então as janelas privativas ficam desconectadas.
settings-kagi-private-link = As janelas privativas usam seu Session Link.
settings-kagi-private-waiting = As janelas privativas se conectam assim que o Kagi enviar pesquisas com Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = As janelas privativas entram no Kagi com Privacy Pass, e o Kagi permite um número fixo de pesquisas por mês. As pesquisas são renovadas em { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Pesquisas do Kagi esgotadas
settings-kagi-tokens-heading = As pesquisas privativas do Kagi deste mês acabaram
settings-kagi-tokens-allowance = As janelas privativas entram no Kagi com Privacy Pass, e o Kagi permite um número fixo de pesquisas por mês.
settings-kagi-tokens-normal = As janelas normais continuam pesquisando no Kagi como sempre.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Bloqueio de anúncios e rastreadores
settings-blocking-description = O { -brand-short-name } bloqueia anúncios e os rastreadores que seguem você de um site para outro. As alterações valem na próxima vez que uma página carregar.
settings-blocking-keywords = anúncios anuncios propaganda adblock rastreadores listas de filtros ublock domínios dominios permitidos ads trackers

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Sem bloqueio
settings-blocking-level-off-description = O bloqueio de anúncios e rastreadores do { -brand-short-name } está desativado.
settings-blocking-level-balanced = Bloqueio equilibrado
settings-blocking-level-balanced-description = Bloqueia anúncios e rastreadores e raramente atrapalha um site.
settings-blocking-level-strict = Bloqueio rigoroso
settings-blocking-level-strict-description = Bloqueia mais, como botões de redes sociais e sites de golpe. Alguns sites podem não funcionar direito.
settings-blocking-level-custom = Personalizado
settings-blocking-level-custom-description = Você escolhe quais listas de anúncios e rastreadores o { -brand-short-name } bloqueia e pode adicionar as suas.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Nível de bloqueio
settings-blocking-level-option-off = Desativado
settings-blocking-level-option-balanced = Equilibrado
settings-blocking-level-option-strict = Rigoroso
settings-blocking-level-option-custom = Personalizado

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Agora em Personalizado, a partir das listas de { $level }.
settings-blocking-now-custom-added = Agora em Personalizado, a partir das listas de { $level }. { $host } foi adicionado.
settings-blocking-list-added = { $host } foi adicionado.
settings-blocking-change-failed = Não foi possível alterar o bloqueio.
settings-blocking-switched = Alterado para { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Mudar para { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] As listas de { $level } substituem seu conjunto personalizado.
        [one] As listas de { $level } substituem seu conjunto personalizado. A lista que você adicionou é removida.
       *[other] As listas de { $level } substituem seu conjunto personalizado. As { $added } listas que você adicionou são removidas.
    }
settings-blocking-leave-custom-ok = Usar { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Listas de filtros
settings-blocking-lists-add = Adicionar lista
settings-blocking-lists-empty-title = Ainda não há listas
settings-blocking-lists-empty-body = Nada é bloqueado até você adicionar uma lista pelo endereço.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Adicionada por você
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Não foi possível carregar esta lista hoje. O { -brand-short-name } está usando a cópia de { $days } dia atrás.
       *[other] Não foi possível carregar esta lista hoje. O { -brand-short-name } está usando a cópia de { $days } dias atrás.
    }
settings-blocking-list-never-loaded = Não foi possível carregar esta lista. Nada desta lista está bloqueado ainda.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Você adicionou esta lista em outro dispositivo. O { -brand-short-name } baixa a lista aqui depois que você permitir.
settings-blocking-list-allow = Permitir neste dispositivo
settings-blocking-list-trusted-elsewhere = Você confiou nesta lista em outro dispositivo. Confie na lista aqui também para que ela possa executar scriptlets confiáveis neste dispositivo.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Confiar nesta lista
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Confiar nesta lista: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Remover { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } foi removida.

## Adding a list by its address

settings-blocking-add-list-label = Endereço da lista
settings-blocking-add-list-name = Adicionar uma lista de filtros
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = O que a lista bloqueia
settings-blocking-add-list-empty = Cole o endereço de uma lista de filtros.
settings-blocking-add-list-not-https = Digite um endereço de lista que comece com https://.
settings-blocking-add-list-known = O { -brand-short-name } já conhece esta lista. Ative a lista abaixo.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = O { -brand-short-name } busca a lista neste endereço, dá a ela o nome que está no título da lista e mantém a lista atualizada. A lista entra em { $category }.
settings-blocking-add-list-failed = Esse endereço não é uma lista que o { -brand-short-name } consiga adicionar.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Confiar em { $name }?
settings-blocking-trust-warning = Quem publica a lista poderia então definir cookies, clicar em botões e reescrever respostas em qualquer site.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Meus filtros poderia então definir cookies, clicar em botões e reescrever respostas em qualquer site.
settings-blocking-trust-ok-filters = Confiar nos filtros
settings-blocking-trust-ok-list = Confiar na lista
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Meus filtros mudou em outro dispositivo enquanto a pergunta estava aberta. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Permitir e confiar em { $name }?
settings-blocking-allow-body = Esta lista é confiável em outro dispositivo. { settings-blocking-trust-warning } Se você permitir a lista sem confiar nela, a lista deixa de ser confiável em todos os dispositivos.
settings-blocking-allow-ok = Permitir e confiar
settings-blocking-allow-untrusted = Permitir sem confiar

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Domínios permitidos
settings-blocking-allowed-add = Adicionar domínio
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = O { -brand-short-name } deixa passar tudo o que vem dos domínios desta lista, em qualquer site em que você esteja. Para desativar o bloqueio em um site, vá em Configurações › Sites e abra o site.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = O bloqueio está desativado, então os domínios permitidos não têm efeito agora. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Ainda não há domínios permitidos
settings-blocking-allowed-empty-body = Adicione um domínio quando o bloqueio atrapalhar algo de que um site precisa.
settings-blocking-allowed-remove = Remover { $domain }
settings-blocking-allowed-removed = { $domain } foi removido. As listas podem bloquear { $domain } de novo.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Recém-adicionado
settings-blocking-allowed-add-label = Domínio
settings-blocking-allowed-add-name = Adicionar um domínio permitido
settings-blocking-allowed-add-preview = O { -brand-short-name } nunca bloqueia requisições para este domínio nem para qualquer endereço abaixo do domínio.
settings-blocking-allowed-add-empty = Digite um domínio ou cole um endereço.
settings-blocking-allowed-add-invalid = Digite um domínio, como cdn.example.com.
settings-blocking-allowed-already = { $domain } já está permitido.
settings-blocking-allowed-added = { $domain } foi permitido.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Meus filtros
settings-blocking-my-filters-trusted = Deixar Meus filtros usar scriptlets confiáveis
settings-blocking-my-filters-note = Escreva aqui suas próprias regras, uma por linha, na sintaxe do uBlock Origin. O { -brand-short-name } usa suas regras junto com as listas.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = O bloqueio está desativado, então Meus filtros não tem efeito agora. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Suas regras mudaram em outro dispositivo, então confie em Meus filtros aqui de novo para que suas regras possam executar scriptlets confiáveis.
settings-blocking-my-filters-note-off-changed = O bloqueio está desativado, então Meus filtros não tem efeito agora. { settings-blocking-my-filters-note } Suas regras mudaram em outro dispositivo, então confie em Meus filtros aqui de novo para que suas regras possam executar scriptlets confiáveis.
settings-blocking-my-filters-too-long = Estes filtros são longos demais para salvar.
settings-blocking-my-filters-not-text = Os filtros só podem conter texto simples.
settings-blocking-my-filters-saved = Salvo.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Meus filtros
    .placeholder = Uma regra por linha, como ||ads.example.com^ ou example.com##.banner
settings-blocking-my-filters-save = Salvar

## The section's Advanced switches

settings-blocking-page-rules = Ocultar elementos das páginas e aplicar as correções de sites das listas
settings-blocking-trusted-scriptlets = Usar scriptlets confiáveis das listas do uBlock Origin e das listas em que você confia

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Anúncios
settings-blocking-category-trackers = Rastreadores
settings-blocking-category-annoyances = Incômodos
settings-blocking-category-malware = Golpes e malware
settings-blocking-category-fixes = Correções de sites
settings-blocking-category-other = Outros

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingerprinting
settings-fingerprinting-description = Fingerprinting é como um site reconhece seu dispositivo sem cookies, por detalhes como tamanho da tela, fontes e gráficos. A proteção do { -brand-short-name } faz seu dispositivo parecer com os de outras pessoas e raramente atrapalha um site.
settings-fingerprinting-keywords = fingerprinting impressão digital impressao identidade digital rfp canvas webgl rigoroso strict
settings-fingerprinting-windows-label = Proteção contra fingerprinting
settings-fingerprinting-windows-all = Em todas as janelas
settings-fingerprinting-windows-private = Só em janelas privativas
settings-fingerprinting-windows-off = Desativada
settings-fingerprinting-strict-label = Proteção rigorosa contra fingerprinting
settings-fingerprinting-restore = Restaurar os padrões do { -brand-short-name }
settings-fingerprinting-restored = Os padrões do { -brand-short-name } foram restaurados.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Algumas configurações são diferentes dos padrões do { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Esta opção é diferente do padrão do { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Ativa todas as { $total } configurações rigorosas, que protegem mais você e podem atrapalhar mais sites.
settings-fingerprinting-strict-all = Todas as { $total } configurações rigorosas estão ativadas, e alguns sites podem não funcionar direito.
settings-fingerprinting-strict-some = { $on } de { $total } configurações rigorosas estão ativadas. Ative a opção para usar todas as configurações rigorosas.
settings-fingerprinting-strict-some-off-one = { $on } de { $total } configurações rigorosas estão ativadas. { $name } está desativada. Ative a opção para usar todas as configurações rigorosas.
settings-fingerprinting-strict-some-off-two = { $on } de { $total } configurações rigorosas estão ativadas. { $first } e { $second } estão desativadas. Ative a opção para usar todas as configurações rigorosas.
settings-fingerprinting-strict-some-on-one = { $on } de { $total } configurações rigorosas está ativada. Só { $name } está ativada. Ative a opção para usar todas as configurações rigorosas.
settings-fingerprinting-strict-some-on-two = { $on } de { $total } configurações rigorosas estão ativadas. Só { $first } e { $second } estão ativadas. Ative a opção para usar todas as configurações rigorosas.

## Privacy and protection: Tracking

settings-tracking-label = Rastreamento
settings-tracking-keywords = gpc global privacy control do not track dnt não rastrear nao rastrear rastreamento parâmetros parametros redirecionamento referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Retirar parâmetros de rastreamento dos endereços que você abre
settings-tracking-bounce = Bloquear rastreamento por redirecionamento
settings-tracking-referrer-trim = Nunca enviar o endereço completo de uma página para o próximo site que você abrir

## Privacy and protection: Data breach warnings

settings-breaches-label = Alertas de vazamento de dados
settings-breaches-keywords = vazamento violação violacao dados pwned breach leak
settings-breaches-warn-label = Avisar sobre sites com vazamento de dados no último ano
settings-breaches-warn-description = O { -brand-short-name } compara os sites com a lista de vazamentos do Have I Been Pwned, que o { -brand-short-name } só baixa da Mozilla enquanto este alerta está ativado.

## History and data: Private windows

settings-private-label = Janelas privativas
settings-private-keywords = privativa privada anônima anonima notificações notificacoes downloads sempre navegação privativa private
settings-private-always-label = Abrir toda nova janela como janela privativa
settings-private-always-description = As janelas privativas têm seus Favoritos e não mostram seus Workspaces nem seus pins. As janelas que já estão abertas não mudam.
settings-private-notifications-label = Permitir que sites enviem notificações a partir de janelas privativas
settings-private-notifications-description = Seu sistema mostra cada notificação fora da janela privativa e mantém a notificação depois que a janela fecha.
settings-private-delete-downloads = Excluir os arquivos baixados em uma janela privativa quando a janela fechar

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet javascript favoritos
settings-bookmarklets-run = Executar bookmarklets dos Favoritos

## Privacy and protection: Secure DNS

settings-dns-label = DNS seguro
settings-dns-description = Escolha como o { -brand-short-name } consulta o endereço de cada site que você visita.
settings-dns-keywords = dns doh trr dns sobre https dns over https resolvedor resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolvedor
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Nomes internos
settings-dns-exceptions-description = Estes domínios sempre usam o DNS da sua rede, como os nomes de uma rede de casa ou do trabalho.

# The three ways to look sites up, each with the line under it.
settings-dns-network = O DNS da sua rede
settings-dns-network-description = Funciona com nomes internos, VPNs e filtros do roteador. Sua rede pode ver os sites que você consulta.
settings-dns-fallback = Criptografado, com alternativa
settings-dns-fallback-description = Consulta os sites pelo resolvedor abaixo e, quando isso falha, pelo DNS da sua rede.
settings-dns-strict = Só criptografado
settings-dns-strict-description = Consulta os sites só pelo resolvedor abaixo. Se o resolvedor estiver inacessível, os sites não carregam.

## History and data: Cookies and site data

settings-cookies-label = Cookies e dados de sites
settings-cookies-keywords = cookies dados de sites armazenamento terceiros third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Permitir todos os cookies
settings-cookies-partition = Manter os cookies de cada site só nesse site
settings-cookies-block-trackers = Bloquear cookies de rastreadores
settings-cookies-block-unvisited = Bloquear cookies de sites que você não visitou
settings-cookies-block-other-sites = Bloquear cookies de outros sites
settings-cookies-block-all = Bloquear todos os cookies

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Nenhum destes
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Adicionar extensão
settings-passwords-save = Salvar
settings-passwords-adding = Adicionando a extensão do gerenciador de senhas…
settings-passwords-install-failed = Não foi possível instalar a extensão. O { -brand-short-name } tenta de novo na próxima vez que iniciar.
settings-passwords-saved = Salvo.
settings-passwords-failed = Não foi possível alterar o gerenciador de senhas.
settings-passwords-heading = Gerenciador de senhas
settings-passwords-lead = O { -brand-short-name } não guarda senhas. Escolha seu gerenciador de senhas, e o { -brand-short-name } adiciona a extensão do gerenciador de senhas.

## Passwords: Security keys

settings-security-keys-heading = Chaves de segurança
settings-security-keys-lead = Defina o PIN de uma chave de segurança física, veja e remova as chaves de acesso que ela guarda e adicione impressões digitais.
settings-security-keys-open = Gerenciar chaves de segurança

## About: Release candidates

settings-release-candidates-label = Versões candidatas
settings-release-candidates-keywords = versão candidata versao release candidate beta atualizações atualizacoes
settings-release-candidates-receive-label = Receber atualizações de versões candidatas (release candidates)
settings-release-candidates-receive-description = Experimente cada versão antes do lançamento. As versões normais continuam chegando de qualquer jeito.

## About: Advanced

settings-log-level-label = Nível do registro de diagnóstico
settings-log-level-keywords = registro log console depuração depuracao debug diagnóstico diagnostico
settings-log-level-choose = Escolha quanto o { -brand-short-name } escreve no Console do navegador
settings-log-level-off = Desativado
settings-log-level-error = Erros
settings-log-level-warn = Alertas
settings-log-level-info = Informações
settings-log-level-debug = Depuração
settings-log-level-all = Tudo
settings-about-config-label = Preferências avançadas
settings-about-config-description = Um valor errado em about:config pode fazer o { -brand-short-name } parar de funcionar.
settings-about-config-keywords = about:config preferências preferencias
settings-about-config-open = Abrir about:config
settings-troubleshooting-label = Informações técnicas
settings-troubleshooting-description = Veja detalhes sobre o { -brand-short-name } e este dispositivo para compartilhar quando você relatar um problema.
settings-troubleshooting-keywords = about:support solução de problemas solucao suporte diagnóstico diagnostico informações técnicas
settings-troubleshooting-open = Abrir about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Página
settings-console-page-tooltip = Mensagens dos scripts da própria página
settings-console-extensions = Extensões
settings-console-extensions-tooltip = Mensagens de extensões
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Mensagens do próprio { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Mostrar mensagens de uma extensão
settings-console-all-extensions = Todas as extensões
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Extensão { $id }
