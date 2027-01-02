# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Boas-vindas ao { -brand-short-name }
first-run-back = Voltar
first-run-later = Pular configuração
first-run-quit = Sair do { -brand-short-name }
first-run-continue = Avançar
first-run-start-browsing = Começar a navegar
first-run-try-again = Tentar novamente
first-run-cancel = Cancelar
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Progresso da configuração
# "Continue" is the label of first-run-continue.
first-run-step-failed = Algo deu errado. Clique em Avançar para tentar novamente.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Idioma
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Progresso do download
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = O { -brand-short-name } não conseguiu baixar { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Boas-vindas ao { -brand-short-name }
first-run-intro-welcome-body = Veja rapidamente como o { -brand-short-name } funciona.
first-run-intro-workspaces-heading = Suas abas ficam em Workspaces
first-run-intro-workspaces-body = Um Workspace guarda as abas e os grupos do que você estiver fazendo. Use o seletor acima das abas para passar de um Workspace a outro. Mostre abas lado a lado com Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Pressione { $keys } para abrir o Launcher
first-run-intro-launcher-body = Digite para pesquisar na web, ir para qualquer aba aberta em qualquer Workspace ou executar um comando. Use os atalhos com @ para pesquisar em sites específicos.
first-run-intro-data-heading = Seus dados continuam sendo seus
first-run-intro-data-body = O { -brand-short-name } bloqueia os meios que as empresas usam para rastrear você. Suas abas sincronizam por um armazenamento que você controla, e o { -brand-short-name } não coleta nenhum dado pessoal. Um assistente de IA neste dispositivo só pode usar o { -brand-short-name } se você quiser, e a IA pode ficar totalmente desativada.
first-run-intro-next = Avançar
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Começar
first-run-intro-skip = Pular

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nova aba
first-run-scene-work-name = Trabalho
first-run-scene-work-tab-roadmap = Metas do trimestre
first-run-scene-work-tab-inbox = Caixa de entrada
# Two tabs shown side by side.
first-run-scene-work-split-review = Revisão de design
first-run-scene-work-split-spec = Rascunho da proposta
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lançamento
first-run-scene-work-group-tab-press = Kit de imprensa
first-run-scene-work-group-tab-status = Página de status
first-run-scene-home-name = Casa
first-run-scene-home-tab-groceries = Lista do mercado
first-run-scene-home-tab-bill = Conta de luz
first-run-scene-home-tab-recipes = Receitas rápidas
first-run-scene-home-group-name = Horta
first-run-scene-home-group-tab-seeds = Pedido de sementes
first-run-scene-home-group-tab-tomato = Cuidados com tomate
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Viagem a Lisboa
first-run-scene-trip-tab-flights = Voos
first-run-scene-trip-tab-apartment = Apartamento em Alfama
first-run-scene-trip-tab-tram = Horários do bonde 28
first-run-scene-trip-group-name = Comida
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisboa
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lisb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Apartamento em Lisboa, Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Bonde 28 · Bondes de Lisboa
first-run-scene-launcher-suggestion-weather = lisboa clima em maio
first-run-scene-launcher-suggestion-train = lisboa porto de trem
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = É a primeira vez que você usa o { -brand-short-name }?
first-run-question-new = Nunca usei o { -brand-short-name }
first-run-question-new-detail = Configure o { -brand-short-name } neste dispositivo.
first-run-question-join = Uso o { -brand-short-name } em outro dispositivo
first-run-question-join-detail = Traga seus Workspaces para este dispositivo.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Escolha a pasta com que seu outro dispositivo sincroniza
first-run-join-folder-body = O { -brand-short-name } procura seus Workspaces nessa pasta.
first-run-choose-folder = Escolher pasta…
first-run-connect-smb = Conectar a um servidor SMB…
first-run-connect-webdav = Conectar a um servidor WebDAV…
first-run-connect-cloud = Conectar a { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Configurando a sincronização por { $where }…
first-run-connecting = Conectando a { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Conectado a { $where }
first-run-folder-chosen = Pasta escolhida
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Alterar
first-run-choose-another = Escolher outra pasta
first-run-send-report = Enviar relatório…
first-run-start-new-instead = Começar do zero
first-run-start-syncing-here = Começar a sincronizar aqui
first-run-folder-empty = Nenhum outro dispositivo está sincronizando com esta pasta.
first-run-folder-empty-icloud = Nenhum outro dispositivo está sincronizando com esta pasta. Se você acabou de configurar o iCloud Drive neste dispositivo, seus arquivos talvez ainda estejam sendo baixados.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Conectar a um servidor WebDAV
first-run-nextcloud-heading = Conectar ao Nextcloud
first-run-smb-heading = Conectar a um servidor SMB
first-run-smb-host = Endereço do servidor
# The name of a shared folder on the server.
first-run-smb-share = Compartilhamento
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Compartilhado
first-run-smb-user = Nome de usuário
first-run-smb-password = Senha
first-run-smb-connect = Conectar
first-run-smb-choose = Escolha uma pasta em { $host }
first-run-smb-not-kept = O { -brand-short-name } não conseguiu salvar a senha, então o { -brand-short-name } não usou a pasta.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Escolha uma pasta em { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Voltar
first-run-cloud-new-folder = Nova pasta…
first-run-cloud-folder-name = Nome da pasta
first-run-cloud-create = Criar
first-run-cloud-use = Usar esta pasta
first-run-cloud-loading = Carregando…
first-run-cloud-creating = Criando “{ $name }”…
first-run-cloud-setting-up = Preparando sua conta em { $name }…
first-run-cloud-empty = Nenhuma pasta
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Ainda não há pastas. O { -brand-short-name } só consegue ver as pastas que o próprio { -brand-short-name } cria no seu Google Drive.
first-run-cloud-sign-in-failed = O { -brand-short-name } não conseguiu entrar em { $name }.
first-run-cloud-not-kept = O { -brand-short-name } não conseguiu salvar o login de { $name }, então o { -brand-short-name } não usou a pasta.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Digite o código do seu outro dispositivo
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = No seu outro dispositivo, vá em Configurações › Sincronização e dispositivos › Seus dispositivos e escolha Adicionar um dispositivo… para mostrar um código.
first-run-code-label = Código
first-run-code-wrong = Esse código não funcionou. Confira o código no seu outro dispositivo e digite de novo.
first-run-waiting-for-service = Aguardando { $service } sincronizar a partir do seu outro dispositivo…
first-run-waiting = Aguardando seu outro dispositivo…
first-run-waiting-note-service = Isso pode levar alguns minutos. Seu outro dispositivo também precisa salvar em { $folder }.
first-run-waiting-note = Seu outro dispositivo também precisa salvar em { $folder }.
first-run-use-backup = Restaurar de um backup
first-run-join-backup-heading = Digite sua chave de backup
first-run-join-backup-body = O { -brand-short-name } mostrou essa chave quando você configurou a sincronização. Procure a chave no seu gerenciador de senhas, ou no arquivo ou na folha impressa que você guardou.
first-run-backup-label = Chave de backup
first-run-adopting = Abrindo suas abas e configurações…
first-run-joined = Suas abas e configurações estão aqui.

## What is wrong with the folder, when joining fails

first-run-problem-gone = A pasta não está mais lá. Se a pasta fica em uma unidade de rede ou USB, reconecte a unidade.
first-run-problem-denied = O { -brand-short-name } não tem permissão para alterar arquivos na pasta.
first-run-problem-offline = O { -brand-short-name } não consegue ler a pasta. Se a pasta fica em uma unidade de rede, verifique se você está conectado à rede.
first-run-problem-too-large = O { -brand-short-name } não consegue abrir um arquivo da pasta porque o arquivo é grande demais.
first-run-problem-bug = O { -brand-short-name } não consegue abrir suas abas e configurações. Este é um problema do { -brand-short-name }. Envie um relatório para que o problema possa ser corrigido.

## Importing from another browser

first-run-import-heading = Traga suas informações de outro navegador
first-run-import-body = Suas abas abertas chegam em Workspaces. Cada perfil ou Space vira um Workspace do { -brand-short-name }. Seus favoritos vão para o menu Favoritos do { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Seu cartão do Arc vem junto, com seus anos no Arc. Você pode ver o cartão quando a configuração terminar.

## The first Workspace

first-run-workspace-heading = Dê um nome ao seu primeiro Workspace
first-run-workspace-body = Um Workspace guarda as abas e os grupos do que você estiver fazendo.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Workspace padrão
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Escolha um mecanismo de pesquisa
first-run-search-join-body = Seu outro dispositivo usa { $engine }, então o { -brand-short-name } definiu { $engine } como padrão aqui.
first-run-search-detail-ddg = Não rastreia você. Os anúncios só têm a ver com o que você pesquisa.
first-run-search-detail-startpage = Os resultados do Google, sem o Google rastrear você.
first-run-search-detail-brave = Resultados próprios do Brave. Não monta um perfil seu.
first-run-search-detail-kagi = Pago, sem anúncios. Você pode subir ou descer sites nos resultados.
first-run-search-detail-google = O maior número de resultados. Rastreia você para mostrar anúncios.
first-run-search-detail-bing = A pesquisa da Microsoft. Rastreia você para mostrar anúncios.
first-run-search-detail-ecosia = Usa os lucros para plantar árvores.
first-run-search-detail-qwant = Sediado na Europa. Não guarda seu histórico de pesquisa.
first-run-search-detail-perplexity = Respostas de IA, com links para as fontes.
first-run-search-detail-wikipedia = Pesquisa só na Wikipédia.
first-run-search-kagi = O Kagi precisa de uma conta.
first-run-search-kagi-sign-in = Entrar no Kagi
first-run-search-kagi-open = Uma nova janela abriu. Entre no Kagi por lá.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Abrir novamente
first-run-search-kagi-signed-in = Conectado ao Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Entre ou crie uma conta no Kagi. Esta janela fecha sozinha quando você terminar.

## How much to block

first-run-privacy-heading = Quanto o { -brand-short-name } deve bloquear?
first-run-privacy-off = Sem bloqueio
first-run-privacy-off-detail = Os sites carregam todos os anúncios e rastreadores que pedirem.
first-run-privacy-balanced = Bloqueio equilibrado
first-run-privacy-balanced-detail = Bloqueia anúncios e rastreadores. A maioria dos sites funciona normalmente.
first-run-privacy-strict = Bloqueio rigoroso
first-run-privacy-strict-detail = Também bloqueia avisos de cookies, botões de redes sociais e rastreadores em links. Alguns sites podem não funcionar direito.
first-run-privacy-always-on = Seja qual for a sua escolha, o { -brand-short-name } continua avisando sobre sites de golpe e de malware.

## The password manager

first-run-password-manager-heading = Qual gerenciador de senhas você usa?
first-run-password-manager-body = O { -brand-short-name } não guarda suas senhas. Escolha seu gerenciador de senhas, e o { -brand-short-name } instala a extensão dele.
# The last choice, after the password managers' names.
first-run-password-manager-none = Nenhum destes
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Nenhuma extensão de senhas instalada. Você pode escolher uma depois em Configurações › Senhas › Gerenciador de senhas.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Mais algumas coisas
first-run-more-body = Você pode mudar essas escolhas depois nas Configurações.
first-run-more-on = Ativado
first-run-more-off = Desativado
first-run-more-panel-side-title = Painel do Workspace
first-run-more-panel-side-text = Escolha em que lado da janela fica o painel do Workspace.
first-run-more-panel-side-left = Esquerda
first-run-more-panel-side-right = Direita
first-run-more-toolbar-title = Barra de endereços
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Escolha onde fica a barra de endereços. O Zero-G faz a barra de endereços flutuar sobre a página e oculta o painel do Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = No alto
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = No painel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Assistentes de IA
first-run-more-agents-text = Permita que assistentes de IA neste dispositivo usem o { -brand-short-name }. Você ainda aprova cada assistente antes.
# A checkbox under the AI assistants setting.
first-run-more-tools = Permitir que sites ofereçam ferramentas a assistentes de IA
first-run-more-tools-detail = Um site pode oferecer ferramentas aos agentes, como pesquisar em uma loja ou comparar produtos. Você aprova cada site antes.
first-run-more-default-browser-title = Navegador padrão
first-run-more-default-browser-text = Torne o { -brand-short-name } seu navegador padrão.
first-run-more-default-browser-yes = Sim
first-run-more-default-browser-no = Não
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Sincronize seus Workspaces diretamente com seus outros dispositivos, para que as alterações cheguem em poucos segundos na mesma rede ou em uma rede privada como o Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Boas-vindas, { $title }.
first-run-welcome-card = Boas-vindas ao { -brand-short-name }! Este é o seu Cartão do { -brand-short-name }, uma lembrança divertida da sua chegada ao { -brand-short-name }. Esperamos que você goste do seu Cartão do { -brand-short-name }. Por favor, envie sua opinião, se tiver alguma.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Boas-vindas ao { -brand-short-name }! Este é o seu Cartão do { -brand-short-name }, uma lembrança divertida da sua chegada ao { -brand-short-name }. Como você já usava o Arc, trouxemos os dados do seu cartão do Arc. Esperamos que você goste do seu Cartão do { -brand-short-name }. Por favor, envie sua opinião, se tiver alguma.
first-run-welcome-sync-new = Por enquanto, suas abas ficam guardadas só neste dispositivo.
first-run-welcome-sync-join = Seus Workspaces sincronizam com seu outro dispositivo pela pasta que você escolheu.
first-run-welcome-sync-here = Seus Workspaces sincronizam pela pasta que você escolheu.
first-run-welcome-set-up-sync = Configurar sincronização
first-run-welcome-importing = O { -brand-short-name } está trazendo suas informações de { $browser }.
first-run-welcome-imported = O { -brand-short-name } trouxe suas informações de { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Escolha a pasta que seus dispositivos compartilham

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Cartão do { -brand-short-name }
first-run-card-saved = Salvo na sua pasta de downloads como { $file }.
first-run-card-save-failed = Não foi possível salvar a imagem.
# The dialog's title.
first-run-card-dialog-title = Seu Cartão do { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = No Arc desde
first-run-card-fact-sval = No { -brand-short-name } desde
first-run-card-fact-next = Próxima estrela
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Abas abertas
first-run-card-stat-favorites = Favoritos
first-run-card-stat-pins = Pins
first-run-card-stat-devices = Dispositivos que já sincronizaram
first-run-card-stat-rules = Regras em Meus filtros
first-run-card-stat-blocked = Rastreadores e anúncios bloqueados neste dispositivo
# The button that saves the card's picture.
first-run-card-save = Salvar imagem
first-run-card-done = Pronto

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } não aceitou o nome de usuário e a senha que você digitou.
first-run-remote-cloud-sign-in = { $name } não aceitou o login do { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } aceitou o nome de usuário e a senha, mas a conta não tem acesso à pasta que você escolheu.
first-run-remote-smb-denied-share = { $host } aceitou o nome de usuário e a senha, mas a conta não tem acesso ao compartilhamento que você digitou.
first-run-remote-cloud-denied = Sua conta em { $name } não deixa o { -brand-short-name } abrir a pasta que você escolheu.
first-run-remote-smb-gone-folder = O { -brand-short-name } não encontra em { $host } a pasta que você escolheu.
first-run-remote-smb-gone-share = O { -brand-short-name } não encontra em { $host } o compartilhamento que você digitou.
first-run-remote-cloud-gone-folder = O { -brand-short-name } não encontra na sua conta em { $name } a pasta que você escolheu.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = O { -brand-short-name } não encontra nenhum armazenamento na sua conta em { $name }. Abra { $name } em uma aba do navegador para configurar seu armazenamento e tente novamente.
first-run-remote-cloud-refused = O { -brand-short-name } não conseguiu abrir sua conta em { $name } porque { $name } devolveu um erro: { $code }.
first-run-remote-cloud-unreadable = O { -brand-short-name } não conseguiu abrir sua conta em { $name } porque o { -brand-short-name } não conseguiu ler o que { $name } devolveu.
first-run-remote-cloud-setting-up = { $name } ainda está preparando seu armazenamento. Tente novamente em alguns minutos.
first-run-remote-smb-unreachable = O { -brand-short-name } não consegue acessar { $host }. Confira o endereço do servidor e verifique se este dispositivo está na mesma rede que o servidor.
first-run-remote-cloud-unreachable = O { -brand-short-name } não consegue acessar { $name }. Verifique sua conexão com a internet.
first-run-remote-webdav-sign-in = { $host } não aceitou o nome de usuário e a senha que você digitou.
first-run-remote-webdav-denied = { $name } não deixa o { -brand-short-name } abrir a pasta.
first-run-remote-webdav-gone = O { -brand-short-name } não encontra uma pasta WebDAV em { $host }. Confira o endereço do servidor.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = O { -brand-short-name } não encontra a pasta “{ $folder }” em { $name }.
first-run-remote-webdav-not-webdav = { $host } não oferece WebDAV no endereço que você digitou. Confira o endereço do servidor.
first-run-remote-webdav-certificate = Este dispositivo não confia no certificado que { $host } usa.
first-run-remote-webdav-refused = O { -brand-short-name } não conseguiu abrir a pasta porque { $name } devolveu um erro: { $code }.
first-run-remote-webdav-unreachable = O { -brand-short-name } não consegue acessar { $host } por HTTPS. Confira o endereço do servidor e sua conexão de rede.
first-run-remote-nextcloud-gone = O { -brand-short-name } não encontra seus arquivos em { $name }.
first-run-remote-nextcloud-not-webdav = O { -brand-short-name } não conseguiu abrir a pasta no Nextcloud.
first-run-remote-nextcloud-missing = O { -brand-short-name } não encontra um Nextcloud em { $host }. Confira o endereço do servidor.
first-run-remote-nextcloud-sign-in-failed = O { -brand-short-name } não conseguiu entrar no Nextcloud.
first-run-remote-make-refused = O { -brand-short-name } não conseguiu criar a pasta porque { $name } devolveu um erro: { $code }.
first-run-remote-make-not-made = { $name } não conseguiu criar uma pasta com esse nome. Tente outro nome.
first-run-remote-make-denied = { $name } não deixa o { -brand-short-name } criar a pasta.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Se o macOS perguntar se o { -brand-short-name } pode usar “{ $label }”, escolha Permitir Sempre.
