# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Permitir
agents-ask-deny = Negar
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Lembrar para
agents-ask-site = O agente “{ $agent }” quer abrir { $site }.
agents-ask-site-computer = O agente “{ $agent }” quer abrir { $site }, um serviço neste dispositivo.
agents-ask-site-network = O agente “{ $agent }” quer abrir { $site }, um dispositivo na sua rede local.
agents-ask-allow-all-sites = Permitir todos os sites
agents-ask-downloads = O agente “{ $agent }” quer baixar arquivos de { $site }.
agents-ask-downloads-always-allow = Sempre permitir downloads
agents-ask-downloads-always-deny = Sempre negar downloads
agents-ask-downloads-always-allow-site = Sempre permitir downloads de { $site }
agents-ask-downloads-always-deny-site = Sempre negar downloads de { $site }
agents-ask-uploads = O agente “{ $agent }” quer enviar arquivos deste dispositivo para { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Permitir envia só estes arquivos. Sempre permitir também deixa { $agent } enviar para { $site } arquivos de { $folders } sem perguntar de novo, conforme a escolha abaixo. Arquivos ocultos continuam perguntando. Agora { $agent } pede para enviar:
agents-ask-uploads-always-allow = Sempre permitir envios
agents-ask-uploads-always-deny = Sempre negar envios
agents-ask-uploads-always-allow-site = Sempre permitir envios para { $site }
agents-ask-uploads-always-deny-site = Sempre negar envios para { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Sempre permitir vale para
agents-ask-uploads-folder-only = Só esta pasta
agents-ask-uploads-subfolders = Esta pasta e as pastas dentro dela
agents-ask-devtools = O agente “{ $agent }” quer usar as ferramentas de desenvolvimento em { $site }.
agents-ask-devtools-detail = { $agent } pode ler as mensagens do console e o tráfego de rede das páginas de { $site } e executar scripts nessas páginas. As mensagens do console, o tráfego de rede e os scripts podem alcançar dados de contas, códigos de login ou o que você digita. O { -brand-short-name } lembra sua resposta. Você pode mudar sua resposta em Configurações › Agentes.
agents-ask-devtools-detail-site = { $agent } pode ler as mensagens do console e o tráfego de rede das páginas de { $site } e executar scripts nessas páginas. As mensagens do console, o tráfego de rede e os scripts podem alcançar dados de contas, códigos de login ou o que você digita. O { -brand-short-name } lembra sua resposta para { $site }. Você pode mudar sua resposta em Configurações › Agentes.
agents-ask-markup = O agente “{ $agent }” quer ler e adicionar notas de Markup em { $site }.
agents-ask-remove-notes = O agente “{ $agent }” quer remover notas de Markup que ele não adicionou.
agents-ask-remembered = O { -brand-short-name } lembra sua resposta. Você pode mudar sua resposta em Configurações › Agentes.
agents-ask-remembered-site = O { -brand-short-name } lembra sua resposta para { $site }. Você pode mudar sua resposta em Configurações › Agentes.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] O { -brand-short-name } bloqueou um arquivo substituído
       *[other] O { -brand-short-name } bloqueou arquivos substituídos
    }
agents-files-replaced =
    { $count ->
        [one] O agente “{ $agent }” pediu para enviar { $files } para { $site }. Outro arquivo substituiu { $files } depois que o { -brand-short-name } conferiu o envio, então o { -brand-short-name } bloqueou a substituição.
       *[other] O agente “{ $agent }” pediu para enviar { $files } para { $site }. Outros arquivos substituíram { $files } depois que o { -brand-short-name } conferiu o envio, então o { -brand-short-name } bloqueou as substituições.
    }
agents-files-replaced-settings = Configurações de agentes
agents-files-replaced-dismiss = Descartar

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = O agente “{ $agent }” quer abrir um aplicativo a partir de { $site }.
agents-ask-app-detail-named = { $site } pede para abrir um link { $scheme } com { $app }. Permitir abre só este link:
agents-ask-app-detail = { $site } pede para abrir um link { $scheme } em outro aplicativo. Permitir abre só este link:
agents-ask-app-always-allow = Sempre permitir links { $scheme }
agents-ask-app-always-deny = Sempre negar links { $scheme }
agents-ask-app-always-allow-site = Sempre permitir links { $scheme } de { $site }
agents-ask-app-always-deny-site = Sempre negar links { $scheme } de { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [one] { $site } oferece { $count } ferramenta ao agente “{ $agent }”: { $tools }. Deixar { $agent } ver e usar a ferramenta?
       *[other] { $site } oferece { $count } ferramentas ao agente “{ $agent }”: { $tools }. Deixar { $agent } ver e usar as ferramentas?
    }
agents-ask-tools-more = { $site } oferece { $count } ferramentas ao agente “{ $agent }”: { $tools } e mais { $more }. Deixar { $agent } ver e usar as ferramentas?
agents-ask-tools-detail = { $site } escreveu estas ferramentas e as descrições delas. O { -brand-short-name } continua perguntando antes que uma ferramenta envie algo sobre o qual suas configurações de { $site } mandam perguntar.
agents-ask-tool-call = O agente “{ $agent }” quer usar a ferramenta “{ $tool }” de { $site }.
agents-ask-tool-call-detail = O código do próprio { $site } executa esta ferramenta, e a ferramenta pode fazer tudo o que sua conta em { $site } pode fazer. { $site } descreve a ferramenta assim: { $description }
agents-ask-tool-call-detail-undescribed = O código do próprio { $site } executa esta ferramenta, e a ferramenta pode fazer tudo o que sua conta em { $site } pode fazer. { $site } descreve a ferramenta assim: (sem descrição)
agents-ask-tool-call-sends = A ferramenta enviaria: { $sent }
agents-ask-tool-always-allow = Sempre permitir “{ $tool }”
agents-ask-tool-always-allow-site = Sempre permitir “{ $tool }” em { $site }
agents-ask-tools-always-deny = Sempre negar as ferramentas deste site
agents-ask-tools-always-deny-site = Sempre negar as ferramentas de { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = O agente “{ $agent }” está prestes a enviar:
agents-ask-writes-detail = Clicar ou digitar na página enviou estas requisições. Permitir?
agents-ask-writes-detail-late = Uma página em que o agente clicou ou digitou enviou estas requisições depois que o agente terminou. Permitir?
# The last line of the list of requests.
agents-ask-writes-more = e mais { $count }
agents-ask-writes-always-allow = Sempre permitir alterações
agents-ask-writes-always-deny = Sempre negar alterações
agents-ask-writes-always-allow-sites = Sempre permitir alterações em { $sites }
agents-ask-writes-always-deny-sites = Sempre negar alterações em { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Parear o agente “{ $agent }” com o { -brand-short-name }?
agents-pair-detail = O agente ganha uma janela e um Workspace separados e pode navegar no Workspace enquanto você acompanha.
agents-pair-again = “{ $agent }” já foi pareado antes. Os Workspaces e as permissões das sessões anteriores foram mantidos.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Isolado
agents-pair-asked-isolated = { $agent } pediu um Workspace isolado. O agente começa desconectado de todos os sites.
agents-pair-asked-shared = { $agent } pediu um Workspace compartilhado. O agente pode usar seus logins em todos os sites.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Deixar o agente usar meus logins
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Isolar o Workspace, para que o agente comece desconectado
agents-pair-deny = Negar
agents-pair-allow = Parear

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Tarefa: { $task }
agents-pair-fact-client = Cliente: { $client }
agents-pair-fact-dir = Iniciado em: { $dir }
agents-pair-fact-started = Início: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } está controlando este Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } está controlando este Workspace.
agents-overlay-stopped = Você parou { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Você parou { $agent }. O agente não pode agir até você pressionar Retomar.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } está esperando por você: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Esta página quer que você confirme que é uma pessoa. Assuma o controle para confirmar.
agents-overlay-take = Assumir o controle
agents-overlay-take-tooltip = Pausar o agente e usar você este Workspace. Devolva o Workspace ao agente quando terminar.
agents-overlay-stop = Parar agente
agents-overlay-stop-label = Parar { $agent }
agents-overlay-stop-tooltip = Parar o agente e encerrar o que o agente está fazendo. O agente não pode agir de novo até você pressionar Retomar.
agents-overlay-resume = Retomar
agents-overlay-resume-label = Retomar { $agent }
agents-overlay-resume-tooltip = Deixar o agente agir neste Workspace novamente.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Ir com calma: no máximo { $rate } ação por segundo em cada site
       *[other] Ir com calma: no máximo { $rate } ações por segundo em cada site
    }
agents-bar-you-control = Você controla este Workspace.
agents-bar-give-back = Devolver o Workspace a { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Você controla este Workspace. O botão Devolver o Workspace a { $agent } fica acima da página.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Clicando
agents-did-click = Clicou
agents-doing-type = Digitando
agents-did-type = Digitou
agents-doing-fill-form = Preenchendo um formulário
agents-did-fill-form = Preencheu um formulário
agents-doing-select-option = Escolhendo uma opção
agents-did-select-option = Escolheu uma opção
agents-doing-press-keys = Pressionando teclas
agents-did-press-keys = Pressionou teclas
agents-doing-scroll = Rolando
agents-did-scroll = Rolou
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Respondendo à página
agents-did-answer-dialog = Respondeu a um diálogo
agents-doing-upload = Enviando um arquivo
agents-did-upload = Enviou um arquivo
agents-doing-read-notes = Lendo notas de Markup
agents-did-read-notes = Terminou de ler notas de Markup
agents-doing-add-note = Adicionando uma nota de Markup
agents-did-add-note = Adicionou uma nota de Markup
agents-doing-reply-note = Respondendo a uma nota de Markup
agents-did-reply-note = Respondeu a uma nota de Markup
agents-doing-remove-note = Removendo uma nota de Markup
agents-did-remove-note = Removeu uma nota de Markup
agents-doing-list-requests = Lendo requisições de rede
agents-did-list-requests = Terminou de ler requisições de rede
agents-doing-read-request = Lendo uma requisição de rede
agents-did-read-request = Terminou de ler uma requisição de rede
agents-doing-read-page = Lendo a página
agents-did-read-page = Terminou de ler a página
# The agent takes a screenshot.
agents-doing-screenshot = Olhando a página
agents-did-screenshot = Olhou a página
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Lendo uma página
agents-did-read-new-page = Leu uma página
agents-doing-wait = Aguardando a página
agents-did-wait = Aguardou a página
agents-doing-read-console = Lendo o console
agents-did-read-console = Terminou de ler o console
agents-doing-run-script = Executando um script
agents-did-run-script = Executou um script
agents-doing-read-styles = Lendo estilos
agents-did-read-styles = Terminou de ler estilos
agents-doing-open-tab = Abrindo uma aba
agents-did-open-tab = Abriu uma aba
agents-doing-navigate = Indo para uma página
agents-did-navigate = Foi para uma página
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Acesso de agentes
agents-access-switch = Permitir que agentes de IA usem o { -brand-short-name }
agents-status-off = Nenhum agente de IA pode se conectar ao { -brand-short-name }.
agents-status-on = Ativado.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Ativado. { $count } agente pareado.
       *[other] Ativado. { $count } agentes pareados.
    }
agents-status-on-none = Ativado. Nenhum agente pareado ainda.
agents-problem = Não foi possível iniciar o acesso de agentes.
agents-problem-file = Não foi possível iniciar o acesso de agentes: o { -brand-short-name } não consegue ler a lista de agentes pareados.
agents-problem-directory = Não foi possível iniciar o acesso de agentes: o { -brand-short-name } não consegue tornar privada a pasta de agentes.
agents-page-tools-switch = Permitir que sites ofereçam ferramentas a agentes
agents-page-tools-description = Um site pode oferecer a agentes de IA ações como pesquisar ou adicionar ao carrinho.
agents-page-tools-description-off = Um site pode oferecer a agentes de IA ações como pesquisar ou adicionar ao carrinho. Ative o acesso de agentes para alterar esta configuração.
agents-tailnet-switch = Permitir que agentes de IA na sua tailnet usem o { -brand-short-name }
agents-tailnet-switch-off = Ative o acesso de agentes para alterar esta configuração.
agents-tailnet-switch-off-kept = O { -brand-short-name } mantém seu login e suas configurações do Tailscale. Ative o acesso de agentes para alterar esta configuração.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Limites para todos os agentes
agents-polite-rate-label = Limite de velocidade para agentes que vão com calma
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Enquanto Ir com calma estiver marcado no cartão de um agente, o agente faz no máximo este número de ações por segundo em um site.
agents-polite-rate-error = Digite um número inteiro de 1 a 100.
agents-wait-label = Quanto tempo os agentes esperam sua resposta
agents-wait-description = Quando um agente pede para fazer algo, o { -brand-short-name } mostra uma pergunta e o agente espera sua resposta por este tempo.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minuto
       *[other] { $count } minutos
    }
agents-wait-hours =
    { $count ->
        [one] { $count } hora
       *[other] { $count } horas
    }
agents-retention-label = Excluir Workspaces de agentes sem uso
agents-retention-description = Quando nenhuma sessão usa o Workspace de um agente por este tempo, o { -brand-short-name } exclui o Workspace e as abas do Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Depois de { $count } dia
       *[other] Depois de { $count } dias
    }
agents-retention-never = Nunca
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Permitir que o WebDriver use os cookies dos seus Workspaces
agents-webdriver-cookies-description = O { -brand-short-name } dá às abas que o WebDriver abre um Workspace separado, com cookies separados. Com esta configuração ativada, os scripts do WebDriver recebem seus logins.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Não conectado.
agents-client-connected = Conectado.
agents-client-changed = Este aplicativo tem uma entrada do { -brand-short-name } que você alterou. Conectar substitui a entrada.
agents-client-moved = Este aplicativo aponta para um { -brand-short-name } que mudou de lugar. Conectar atualiza a entrada do aplicativo.
agents-client-broken = Este aplicativo aponta para um { -brand-short-name } que não está neste dispositivo. Corrigir aponta o aplicativo para este { -brand-short-name }.
agents-client-missing = Não encontrado neste dispositivo.
agents-client-unreadable = O { -brand-short-name } não consegue ler as configurações deste aplicativo, então deixa as configurações como estão.
agents-client-connect = Conectar
agents-client-connect-label = Conectar { $app }
agents-client-disconnect = Desconectar
agents-client-disconnect-label = Desconectar { $app }
agents-client-fix = Corrigir
agents-client-fix-label = Corrigir { $app }
agents-client-not-changed = O { -brand-short-name } não conseguiu alterar as configurações de { $app }. Use o caminho ou o JSON abaixo para adicionar o { -brand-short-name } manualmente.
agents-client-claude-code-connected = O Claude Code está conectado. Inicie uma nova sessão do Claude Code para usar o { -brand-short-name }.
agents-client-claude-code-disconnected = O Claude Code está desconectado. Inicie uma nova sessão do Claude Code para que ele pare de usar o { -brand-short-name }.
agents-client-claude-desktop-connected = O Claude Desktop está conectado. Saia do Claude Desktop e abra de novo para usar o { -brand-short-name }.
agents-client-claude-desktop-disconnected = O Claude Desktop está desconectado. Saia do Claude Desktop e abra de novo para que ele pare de usar o { -brand-short-name }.
agents-client-chatgpt-connected = O aplicativo ChatGPT para desktop e o Codex estão conectados. Reinicie o aplicativo ChatGPT ou o Codex para usar o { -brand-short-name }.
agents-client-chatgpt-disconnected = O aplicativo ChatGPT para desktop e o Codex estão desconectados. Reinicie o aplicativo ChatGPT e o Codex para que os dois parem de usar o { -brand-short-name }.
agents-client-cursor-connected = O Cursor está conectado. Reinicie o Cursor para usar o { -brand-short-name }.
agents-client-cursor-disconnected = O Cursor está desconectado. Reinicie o Cursor para que ele pare de usar o { -brand-short-name }.
agents-client-mistral-connected = O Mistral Vibe está conectado. Inicie uma nova sessão do Vibe para usar o { -brand-short-name }.
agents-client-mistral-disconnected = O Mistral Vibe está desconectado. Inicie uma nova sessão do Vibe para que ele pare de usar o { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = O GNOME traz toda nova janela para a frente, então, quando um aplicativo de IA inicia o { -brand-short-name }, o { -brand-short-name } abre por cima da janela em que você está. Para manter o { -brand-short-name } atrás da janela em que você está, execute { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Copiado
agents-copy-failed = Não foi possível copiar. O texto está selecionado.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Nenhum agente pareado ainda
agents-list-empty-body = Os agentes que você parear aparecem nesta lista.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Este agente não tem regras de sites.
        [one] Este agente tem { $count } regra de site.
       *[other] Este agente tem { $count } regras de sites.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Nos outros sites, Abrir páginas está em { $open ->
        [allow] Permitir
        [deny] Negar
       *[ask] Perguntar
    } e Fazer alterações está em { $changes ->
        [allow] Permitir
        [deny] Negar
       *[ask] Perguntar
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Nos outros sites, Abrir páginas está em { $open ->
        [allow] Permitir
        [deny] Negar
       *[ask] Perguntar
    }, Fazer alterações está em { $changes ->
        [allow] Permitir
        [deny] Negar
       *[ask] Perguntar
    } e Ferramentas do site está em { $tools ->
        [off] Desativado
        [on] Ativado
       *[ask] Perguntar
    }.
# A link to the agent's page.
agents-row-permissions = Permissões
agents-row-permissions-label = Permissões de { $agent }
agents-row-unpair = Desparear
agents-row-unpair-label = Desparear { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agentes
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Configurações
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Permissões
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Desparear
agents-page-unpair-note = Desparear desconecta o agente e exclui as permissões do agente.
agents-page-unpair = Desparear { $agent }
agents-unpair-title = Desparear { $agent }?
agents-unpair-body = { $agent } é desconectado agora, e o { -brand-short-name } exclui as permissões do agente. Para usar o { -brand-short-name } de novo, o agente precisa ser pareado novamente.
agents-unpair-ok = Desparear
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Excluir também o Workspace deste agente e as abas do Workspace
       *[other] Excluir também os { $count } Workspaces deste agente e as abas dos Workspaces
    }
agents-unpaired = { $agent } foi despareado. A conexão do agente foi fechada.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace sem título

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Perguntar
agents-setting-allow = Permitir
agents-setting-deny = Negar
agents-every-site = Todos os sites
agents-every-site-note = Um site com regra própria abaixo segue essa regra em cada configuração que a regra altera.
agents-open-name = Abrir páginas
agents-open-every-label = Abrir páginas em todos os sites
agents-open-every-ask = O { -brand-short-name } pergunta a você na primeira vez que o agente abre um site, e sua resposta vira a regra própria desse site.
agents-open-every-allow = O agente abre e lê as páginas de um site sem perguntar, exceto um serviço neste dispositivo ou outro dispositivo na sua rede local.
agents-open-every-deny = O agente não pode abrir um site que não tenha regra própria.
agents-changes-name = Fazer alterações
agents-changes-every-label = Fazer alterações em todos os sites
agents-changes-every-ask = O { -brand-short-name } pergunta a você antes que o agente envie um formulário ou faça outra alteração em um site.
agents-changes-every-allow = O agente envia formulários e faz outras alterações em um site sem perguntar.
agents-changes-every-deny = O agente não pode enviar formulários nem fazer outras alterações em um site.
agents-tools-heading = Ferramentas do site
agents-tools-label = Ferramentas do site para este agente
agents-tools-off = Desativado
agents-tools-ask = Perguntar
agents-tools-on = Ativado
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Desativado: este agente nunca vê as ferramentas de nenhum site. O { -brand-short-name } mantém as configurações por site e as ferramentas lembradas deste agente.
agents-tools-ask-note = Perguntar: o { -brand-short-name } pergunta a você antes de cada chamada de ferramenta deste agente. A regra própria de um site, abaixo, pode permitir ou bloquear as ferramentas desse site.
agents-tools-on-note = Ativado: as chamadas de ferramentas seguem o nível de acesso do site. As ferramentas lembradas são executadas sem perguntar. A regra própria de um site, abaixo, pode permitir ou bloquear as ferramentas desse site.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Ative “Permitir que sites ofereçam ferramentas a agentes” para que este agente possa usar as ferramentas que os sites oferecem.
agents-tools-hint-go = Ir para Configurações › Agentes
agents-notes-heading = Notas de Markup
agents-notes-remove-label = Remover notas que o agente não adicionou
agents-notes-remove-what = Se o agente pode remover notas que você, outras pessoas ou outros agentes adicionaram.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Sites com regras próprias
agents-rules-add = Adicionar site
agents-rules-empty-title = Ainda não há regras de sites
agents-rules-empty-body = Suas respostas às perguntas do { -brand-short-name } aparecem aqui como regras.
agents-rules-search = Procurar uma regra de site
# The name of the choice of which rules the list shows.
agents-rules-filter = Mostrar
agents-rules-filter-all = Todas as regras
agents-rules-filter-open-allowed = Abrir páginas permitido
agents-rules-filter-open-denied = Abrir páginas negado
agents-rules-filter-changes-allowed = Fazer alterações permitido
agents-rules-filter-changes-denied = Fazer alterações negado
agents-rules-filter-files = Com regra de arquivos, ferramentas de desenvolvimento ou aplicativos
agents-rules-filter-tools = Ferramentas do site permitidas
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Nenhuma regra corresponde a “{ $query }”.
agents-rules-none-of-kind = Nenhuma regra deste tipo.
agents-rules-clear = Limpar
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Mostrar mais { $count }
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Recém-adicionada
# Opens a rule's settings.
agents-rule-change = Alterar regra
agents-rule-label = Regra de { $site }
agents-rule-remove = Remover regra
agents-rule-remove-label = Remover a regra de { $site }
agents-rule-removed = A regra de { $site } foi removida. Agora o padrão vale lá.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = A regra de { $site } foi removida. Agora a regra de { $parent } vale lá.
agents-not-saved = O { -brand-short-name } não conseguiu salvar essa alteração.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = O agente pode { $can }.
agents-rule-summary-cannot = O agente não pode { $cannot }.
agents-rule-summary-both = O agente pode { $can }, mas não pode { $cannot }.
agents-rule-can-open = abrir as páginas do site
agents-rule-cannot-open = abrir as páginas do site
agents-rule-can-changes = fazer alterações
agents-rule-cannot-changes = fazer alterações
agents-rule-can-download = baixar arquivos
agents-rule-cannot-download = baixar arquivos
agents-rule-can-upload =
    { $count ->
        [one] enviar arquivos de { $count } pasta
       *[other] enviar arquivos de { $count } pastas
    }
agents-rule-cannot-upload = enviar arquivos
agents-rule-can-devtools = usar as ferramentas de desenvolvimento
agents-rule-cannot-devtools = usar as ferramentas de desenvolvimento
agents-rule-can-markup = usar notas de Markup
agents-rule-cannot-markup = usar notas de Markup
agents-rule-can-apps =
    { $count ->
        [one] abrir { $count } outro aplicativo
       *[other] abrir { $count } outros aplicativos
    }
agents-rule-cannot-apps =
    { $count ->
        [one] abrir { $count } outro aplicativo
       *[other] abrir { $count } outros aplicativos
    }
agents-rule-cannot-any-app = abrir outros aplicativos
agents-rule-can-tools = usar as ferramentas do site
agents-rule-cannot-tools = usar as ferramentas do site
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered =
    { $count ->
        [one] O { -brand-short-name } lembra { $count } ferramenta do site.
       *[other] O { -brand-short-name } lembra { $count } ferramentas do site.
    }

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Igual a todos os sites ({ $answer ->
        [allow] Permitir
        [deny] Negar
       *[ask] Perguntar
    })
agents-rule-open-what = Se o agente pode abrir e ler as páginas do site.
agents-rule-open-label = Abrir páginas em { $site }
agents-rule-changes-what = Se o agente pode enviar formulários e fazer outras alterações no site.
agents-rule-changes-label = Fazer alterações em { $site }
agents-rule-downloads-name = Downloads
agents-rule-downloads-what = Se o agente pode salvar arquivos do site neste dispositivo.
agents-rule-downloads-label = Downloads em { $site }
agents-rule-uploads-name = Envios
agents-rule-uploads-what = Se o agente pode enviar arquivos deste dispositivo para o site.
agents-rule-uploads-label = Envios em { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Permitir de { $count } pasta
       *[other] Permitir de { $count } pastas
    }
agents-rule-devtools-name = Ferramentas de desenvolvimento
agents-rule-devtools-what = Se o agente pode ler as mensagens do console e o tráfego de rede das páginas do site e executar scripts nessas páginas.
agents-rule-devtools-label = Ferramentas de desenvolvimento em { $site }
agents-rule-markup-name = Notas de Markup
agents-rule-markup-what = Se o agente pode ler as notas das páginas do site, adicionar notas e respostas, marcar tarefas como concluídas e remover as notas do próprio agente.
agents-rule-markup-label = Notas de Markup em { $site }
agents-rule-apps-name = Aplicativos
agents-rule-apps-what = Se o agente pode abrir links do site em outro aplicativo, como o Zoom.
agents-rule-apps-label = Aplicativos em { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } aplicativo
       *[other] { $count } aplicativos
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Links { $scheme } de { $site }
agents-rule-tools-name = Ferramentas do site
agents-rule-tools-what = Se o agente pode usar as ferramentas que o site oferece a agentes.
agents-rule-tools-label = Ferramentas do site em { $site }
agents-rule-tools-allowed = Permitidas
agents-rule-tools-blocked = Bloqueadas
agents-rule-tools-cannot-open = O agente não pode abrir { $site }, então { $site } não pode oferecer ferramentas ao agente.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Ferramentas bloqueadas em { $site }. { $count } ferramenta lembrada foi esquecida.
       *[other] Ferramentas bloqueadas em { $site }. { $count } ferramentas lembradas foram esquecidas.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } ferramenta lembrada em { $site } foi esquecida.
       *[other] { $count } ferramentas lembradas em { $site } foram esquecidas.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Ferramentas lembradas
agents-remembered-label = Ferramentas lembradas em { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Nenhuma ainda. O { -brand-short-name } lembra uma ferramenta quando você escolhe Sempre permitir na pergunta sobre a ferramenta. A pergunta aparece enquanto a configuração Ferramentas do site deste agente está em Ativado.
agents-remembered-only-on = O { -brand-short-name } só usa as ferramentas lembradas enquanto a configuração Ferramentas do site deste agente está em Ativado.
agents-remembered-remove-label = Remover { $tool } de { $site }
agents-remembered-forgot = { $tool } em { $site } foi esquecida. O { -brand-short-name } pergunta na próxima vez.
agents-upload-folders-title = Pastas de envio
agents-upload-folders-label = Pastas de envio em { $site }
agents-upload-folder-remove-label = Remover { $path } de { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = e as pastas dentro dela
agents-upload-folder-only = só esta pasta
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Só esta pasta
agents-upload-folder-narrow-label = Permitir só arquivos diretamente em { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Site ou endereço
agents-add-name = Adicionar uma regra de site
agents-add-error = Digite um site, como ebay.co.uk, ou cole um endereço.
agents-add-open-label = Abrir páginas no novo site
agents-add-open-allow = Abrir páginas: Permitir
agents-add-open-deny = Abrir páginas: Negar
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Vale para
agents-add-scope-site = Site inteiro
agents-add-empty = Digite um site ou cole um endereço da aba do agente.
agents-add-exists = { $name } já tem uma regra.
agents-add-show-rule = Mostrar a regra
agents-add-covers-host = A regra vale para { $name } e todos os endereços abaixo dele.
agents-add-covers-suffix = A regra vale só para { $site }. Cada site abaixo de { $site }, como example.{ $site }, tem regras próprias.
agents-add-covers-site = A regra vale para { $site } e todos os endereços abaixo dele.
agents-add-covers-site-example = A regra vale para { $site } e todos os endereços abaixo dele, como www.{ $site }.
agents-add-covers-site-unless = A regra vale para { $site } e todos os endereços abaixo dele, a menos que um endereço tenha regra própria.
agents-add-covers-site-example-unless = A regra vale para { $site } e todos os endereços abaixo dele, como www.{ $site }, a menos que um endereço tenha regra própria.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } faz parte de { $site }.
agents-added = { $name } foi adicionado.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Ativado. Conectado a { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Ativado. Conectado a { $tailnet } como { $login }.
agents-tailnet-connecting = Conectando à sua tailnet…
agents-tailnet-failed = O auxiliar do Tailscale do { -brand-short-name } não conseguiu se conectar à sua tailnet.
agents-tailnet-sign-in = Entrar no Tailscale
agents-tailnet-sign-in-key = Entrar com um arquivo de chave de autenticação…
agents-tailnet-sign-in-failed = O { -brand-short-name } não conseguiu obter um link de login do Tailscale. Tente novamente.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Escolha um arquivo de chave de autenticação do Tailscale
agents-tailnet-key-failed = O { -brand-short-name } não conseguiu entrar com a chave de autenticação. Tente novamente.
agents-tailnet-turn-on-failed = Não foi possível ativar o acesso de agentes pelo Tailscale. Verifique se este dispositivo deixa o auxiliar do Tailscale do { -brand-short-name } iniciar quando você inicia a sessão e tente novamente.
agents-tailnet-turn-off-failed = O { -brand-short-name } não conseguiu desativar completamente o acesso de agentes pelo Tailscale. Tente novamente.
agents-tailnet-off-title = Desativar o acesso de agentes pelo Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = O { -brand-short-name } sai da sua tailnet e apaga o login e todas as configurações em Detalhes do Tailscale: quem pode se conectar, o que os agentes podem fazer nos sites, os sites em Avançado e os aplicativos que já se conectaram.
agents-tailnet-off-ok = Desativar e apagar
agents-tailnet-helper-note = O auxiliar do Tailscale do { -brand-short-name } mantém o acesso de agentes pelo Tailscale ativado depois que você sai do { -brand-short-name } e inicia de novo quando você inicia a sessão neste dispositivo.
agents-tailnet-save-failed = O { -brand-short-name } não conseguiu salvar a alteração. Tente novamente.
agents-tailnet-list-not-sent = O { -brand-short-name } salvou a alteração, mas o auxiliar do Tailscale do { -brand-short-name } não recebeu a nova lista de quem pode se conectar. Tente novamente.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Os agentes na sua tailnet podem acessar o { -brand-short-name } neste endereço:
agents-tailnet-address-label = Endereço do { -brand-short-name } na tailnet
agents-tailnet-address-copy-label = Copiar o endereço do { -brand-short-name } na tailnet
agents-tailnet-copy = Copiar
agents-tailnet-apps-setup = Instruções de configuração para aplicativos de IA
agents-tailnet-app-claude-code-note = Execute este comando em um terminal.
agents-tailnet-app-cursor-note = Adicione isto ao arquivo mcp.json do Cursor.
agents-tailnet-app-codex-note = Adicione isto ao arquivo config.toml do Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Outros aplicativos
agents-tailnet-app-other-note = Em um aplicativo que só executa servidores MCP locais, adicione um servidor que execute este comando.
agents-tailnet-config-label = Configuração para { $app }
agents-tailnet-config-copy-label = Copiar a configuração para { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Quem pode se conectar
agents-tailnet-who-people = Dispositivos destas pessoas
agents-tailnet-who-devices = Mais estes dispositivos
agents-tailnet-who-select-all = Selecionar tudo
agents-tailnet-who-select-none = Nenhum
agents-tailnet-who-you = Você
agents-tailnet-who-you-login = Você ({ $login })
agents-tailnet-who-tag = Dispositivos com a tag { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Dispositivos com a tag { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Nenhum
agents-tailnet-picked-none-added = Nenhum adicionado
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } pessoa
       *[other] { $count } pessoas
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tag
       *[other] { $count } tags
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } dispositivo
       *[other] { $count } dispositivos
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } e { $second }
agents-tailnet-picked-three = { $first }, { $second } e { $third }
agents-tailnet-tag-warning = Qualquer dispositivo com esta tag pode se conectar, inclusive dispositivos adicionados depois.
agents-tailnet-user-warning = Os dispositivos desta pessoa recebem o mesmo acesso que os seus dispositivos.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = O que os agentes podem fazer nos sites
agents-tailnet-access-full = Ler e agir
agents-tailnet-access-full-description = Os agentes podem abrir qualquer site que você não tenha bloqueado, além de clicar, digitar e enviar formulários.
agents-tailnet-access-read-only = Só ler
agents-tailnet-access-read-only-description = Os agentes podem abrir qualquer site que você não tenha bloqueado e ler as páginas do site, mas nunca clicar, digitar nem enviar formulários.
agents-tailnet-downloads-switch = Os agentes podem baixar arquivos
agents-tailnet-uploads-switch = Os agentes podem enviar arquivos de uma pasta selecionada
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Escolha a pasta de onde os agentes podem enviar arquivos
agents-tailnet-uploads-folder = Os agentes podem enviar arquivos de { $folder }.
agents-tailnet-devtools-switch = Os agentes podem usar as ferramentas de desenvolvimento
agents-tailnet-isolated-switch = Os agentes trabalham em um Workspace isolado
agents-tailnet-isolated-note = Um Workspace isolado tem logins e cookies próprios, então os agentes não podem usar os seus.
agents-tailnet-combination-warning = Os agentes agem nos sites com seus logins, então qualquer página que um agente leia pode enganar o agente e levá-lo a fazer coisas nas suas contas sem ninguém acompanhando.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Sites que os agentes podem usar
agents-tailnet-sites-use-empty = Os agentes seguem as configurações acima em todos os sites. Adicione um site para dar ao site configurações próprias.
agents-tailnet-sites-local-note = Para deixar os agentes acessarem um dispositivo na sua rede local, adicione o endereço do dispositivo, como 192.168.1.7.
agents-tailnet-sites-blocked-heading = Sites que os agentes não podem abrir
agents-tailnet-sites-blocked-empty = Nenhum site está bloqueado.
agents-tailnet-sites-add = Adicionar site…
agents-tailnet-sites-edit = Editar…
agents-tailnet-sites-edit-label = Editar { $site }
agents-tailnet-sites-remove = Remover
agents-tailnet-sites-remove-label = Remover { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Os agentes podem { $allowed }.
agents-tailnet-site-summary-none = { $level }. Sem downloads, envios nem ferramentas de desenvolvimento.
agents-tailnet-site-can-download = baixar arquivos
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = enviar arquivos de { $folder }
agents-tailnet-site-can-devtools = usar as ferramentas de desenvolvimento no site
agents-tailnet-dialog-use-title = Sites que os agentes podem usar
agents-tailnet-dialog-blocked-title = Sites que os agentes não podem abrir
agents-tailnet-dialog-site = Site
agents-tailnet-dialog-site-error = Digite um site, como example.com, ou um endereço, como 192.168.1.7.
agents-tailnet-dialog-access = Acesso
agents-tailnet-dialog-downloads = Downloads
agents-tailnet-dialog-uploads = Envios
agents-tailnet-dialog-devtools = Ferramentas de desenvolvimento
agents-tailnet-dialog-allow = Permitir
agents-tailnet-dialog-deny = Negar
agents-tailnet-dialog-add = Adicionar
agents-tailnet-dialog-save = Salvar
agents-tailnet-dialog-cancel = Cancelar

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Aplicativos que já se conectaram
agents-tailnet-entries-empty = Nenhum aplicativo se conectou ainda.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } em { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Parar
agents-tailnet-entry-stop-label = Parar { $name }
agents-tailnet-entry-resume = Retomar
agents-tailnet-entry-resume-label = Retomar { $name }
agents-tailnet-entry-delete = Excluir Workspaces
agents-tailnet-entry-delete-label = Excluir os Workspaces de { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Excluir o Workspace de { $name }?
       *[other] Excluir os { $count } Workspaces de { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] O { -brand-short-name } também exclui todas as abas do Workspace.
       *[other] O { -brand-short-name } também exclui todas as abas dos Workspaces.
    }
agents-tailnet-delete-ok = Excluir

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Conectar um aplicativo de IA
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Instruções de configuração para aplicativos de IA
# Connect is the button beside each app in the list.
agents-clients-note = Conectar adiciona o { -brand-short-name } às configurações de um aplicativo, para que o aplicativo possa usar o { -brand-short-name } enquanto o acesso de agentes estiver ativado.
agents-clients-other-heading = Outros aplicativos
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Em outro aplicativo que execute servidores MCP locais, adicione um servidor chamado sval que execute este arquivo, ou cole este JSON na configuração do aplicativo.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Caminho do sval-mcp
agents-clients-copy-path = Copiar
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Configuração MCP para o { -brand-short-name }
agents-clients-copy-json = Copiar JSON
agents-paired-heading = Agentes pareados
agents-paired-off = O acesso de agentes está desativado. Ative o acesso de agentes para ver e alterar seus agentes pareados. O { -brand-short-name } mantém os pareamentos e as permissões dos agentes.
agents-paired-loading = Carregando agentes…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Detalhes do Tailscale
