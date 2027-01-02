# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Enviar opinião
# The name of the field the message is typed in.
feedback-message-label = Mensagem
feedback-message-placeholder = Um problema, uma ideia, qualquer coisa. Se algo deu errado, o que você estava fazendo?
feedback-email = Email (opcional)
feedback-reply-title = Adicione seu email se quiser ajuda
feedback-reply-body = Sem o seu endereço de email, não conseguimos responder nem ajudar você a resolver o problema. Respondemos a todos que adicionam um endereço de email.
feedback-privacy-note = O { -brand-short-name } envia só o que está listado aqui. Nada no relatório identifica você, a menos que você adicione seu email, e o servidor do { -brand-short-name } não guarda seu endereço IP.
feedback-cancel = Cancelar
feedback-send = Enviar
feedback-sending = Enviando…
# The Send button after a send has failed.
feedback-send-again = Enviar novamente
feedback-close = Fechar
feedback-thanks = Obrigado, sua opinião foi enviada.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referência: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Enviar relatório…
feedback-report-sent = Relatório enviado

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Enviado com sua opinião
feedback-list-meta =
    { $count ->
        [one] { $count } item · { $size }
       *[other] { $count } itens · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Sempre enviado
# A mark on a crash that was sent before.
feedback-tag-sent = Enviado
feedback-too-large = Grande demais para enviar
# Opens an item to show exactly what would be sent.
feedback-view = Ver

## An item opened with View

feedback-back = Voltar
feedback-view-meta = { $size } · exatamente como é enviado
feedback-view-meta-too-large = { $size } · grande demais para enviar
feedback-crash-explanation = Um instantâneo de falha é binário, então aqui aparece o que o instantâneo contém. Se o instantâneo for enviado, ele vai exatamente como está no disco.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Tamanho
feedback-crash-time = Hora
# The kind of process that crashed.
feedback-crash-process = Processo
feedback-crash-id = ID da falha
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Bibliotecas que o processo tinha carregado
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Bibliotecas que o processo tinha carregado · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = As anotações da falha, enviadas com o instantâneo como extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Não foi possível acessar o servidor de feedback do { -brand-short-name }
feedback-unreachable-body = O { -brand-short-name } não conseguiu se conectar a feedback.sval.app. Verifique sua conexão com a internet e as configurações de proxy ou firewall e envie novamente.
feedback-offline-title = Você está offline
feedback-offline-body = Conecte-se à internet e envie novamente. Sua mensagem e suas escolhas foram mantidas.
feedback-server-title = O servidor de feedback do { -brand-short-name } teve um problema
feedback-server-body = feedback.sval.app respondeu com o erro { $status }. O problema é do lado do { -brand-short-name }. Tente novamente em alguns minutos.
feedback-server-body-no-status = feedback.sval.app não respondeu. O problema é do lado do { -brand-short-name }. Tente novamente em alguns minutos.
feedback-rejected-title = O servidor de feedback do { -brand-short-name } não aceitou o relatório
# Under feedback-rejected-title.
feedback-rejected-body = O servidor de feedback respondeu com o erro { $status }.
feedback-rejected-body-no-status = O servidor de feedback não aceitou o relatório.
feedback-collect-title = Não foi possível montar o relatório
feedback-collect-body = O { -brand-short-name } não conseguiu reunir o que é enviado com sua opinião.
feedback-try-again = Tentar novamente

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Versão do { -brand-short-name } e seu sistema
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, build { $build }, canal { $channel } · { $rosetta ->
        [true] { $os } em { $arch }, com o Rosetta
       *[false] { $os } em { $arch }
    } · { $troubleshoot ->
        [true] no modo de solução de problemas
       *[false] fora do modo de solução de problemas
    } · { $locale }
feedback-part-log = Registro de erros do { -brand-short-name }
feedback-part-log-description = Alertas e erros recentes escritos pelo { -brand-short-name } e pelo código do próprio navegador. Sem endereços, caminhos de arquivos nem nomes.
feedback-part-state = Estado do { -brand-short-name }
feedback-part-state-description = Se a sincronização e o Crosslink Sync estão funcionando, suas configurações de proteção, sua última atualização e há quanto tempo o { -brand-short-name } está aberto. Quantos dispositivos, janelas, Workspaces, grupos, Splits, abas, pins, Favoritos e agentes pareados você tem. Sem nomes, títulos nem endereços.
feedback-part-system = Memória, disco e ambiente de trabalho
feedback-part-system-description = A memória e o espaço livre em disco deste dispositivo, arredondados, e o número de processos do { -brand-short-name } e a memória que eles usam. No Linux, seu ambiente de trabalho, Wayland ou X11, e o pacote do { -brand-short-name }.
feedback-part-prefs = Configurações do navegador que você alterou
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = O nome e o valor de cada configuração que não está mais no padrão, como browser.startup.page = 3. Uma configuração que guarda texto, como sua página inicial, aparece só como "(changed)".
feedback-part-extensions = Extensões instaladas · { $count }
feedback-part-extensions-description = Nome, ID, versão, se cada uma está ativada e se funciona com o { -brand-short-name }. Não inclui os arquivos das extensões nem as configurações delas.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Nome, ID, versão, se cada uma está ativada e se funciona com o { -brand-short-name }. Não inclui os arquivos das extensões nem as configurações delas.
feedback-part-extensions-description-more = { $names } e mais { $more }. Nome, ID, versão, se cada uma está ativada e se funciona com o { -brand-short-name }. Não inclui os arquivos das extensões nem as configurações delas.
feedback-part-graphics = Placa de vídeo e driver
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } com { $compositor }, e a versão do driver. Quais recursos de aceleração de hardware estão desativados ou falhando, e o tamanho, a taxa de atualização, a escala e o estado do HDR de cada tela.
feedback-part-graphics-description-no-gpu = Sua placa de vídeo com { $compositor }, e a versão do driver. Quais recursos de aceleração de hardware estão desativados ou falhando, e o tamanho, a taxa de atualização, a escala e o estado do HDR de cada tela.
feedback-part-graphics-description-no-compositor = { $gpu } com o compositor, e a versão do driver. Quais recursos de aceleração de hardware estão desativados ou falhando, e o tamanho, a taxa de atualização, a escala e o estado do HDR de cada tela.
feedback-part-graphics-description-unknown = Sua placa de vídeo com o compositor, e a versão do driver. Quais recursos de aceleração de hardware estão desativados ou falhando, e o tamanho, a taxa de atualização, a escala e o estado do HDR de cada tela.
feedback-part-crashes = Lista de falhas · { $count }
feedback-part-crashes-description = O ID e a hora de cada falha recente. Não inclui os instantâneos.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Instantâneo de falha do navegador · { $time }
feedback-crash-title-content = Instantâneo de falha de aba · { $time }
feedback-crash-title-other = Instantâneo de falha do processo { $process } · { $time }
feedback-crash-description-main = Uma cópia da memória do processo principal do { -brand-short-name } e as bibliotecas que o processo tinha carregado.
feedback-crash-description-content = Uma cópia da memória da aba que falhou e as bibliotecas que a aba tinha carregado.
feedback-crash-description-other = Uma cópia da memória do processo { $process } que falhou e as bibliotecas que o processo tinha carregado.
# A warning under a crash snapshot's description.
feedback-crash-warning = Pode incluir partes de páginas que você tinha abertas.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Falha · { $time }
feedback-crash-sent-description = Já enviado pelo diálogo de falha que apareceu depois desta falha.
