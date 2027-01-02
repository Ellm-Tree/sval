# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Não seguro
site-protection-label-dangerous = Site perigoso

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Proteções ativadas
site-protection-name-off = Proteções desativadas para este site
site-protection-name-trackers =
    Proteções: { $trackers ->
        [one] { $trackers } rastreador bloqueado
       *[other] { $trackers } rastreadores bloqueados
    }
site-protection-name-ads =
    Proteções: { $ads ->
        [one] { $ads } anúncio bloqueado
       *[other] { $ads } anúncios bloqueados
    }
site-protection-name-trackers-ads =
    Proteções: bloqueio de { $trackers ->
        [one] { $trackers } rastreador
       *[other] { $trackers } rastreadores
    } e { $ads ->
        [one] { $ads } anúncio
       *[other] { $ads } anúncios
    }
site-protection-name-fingerprinters =
    Proteções: { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter frustrado
       *[other] { $fingerprinters } fingerprinters frustrados
    }
site-protection-name-trackers-fingerprinters =
    Proteções: { $trackers ->
        [one] { $trackers } rastreador bloqueado
       *[other] { $trackers } rastreadores bloqueados
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter frustrado
       *[other] { $fingerprinters } fingerprinters frustrados
    }
site-protection-name-ads-fingerprinters =
    Proteções: { $ads ->
        [one] { $ads } anúncio bloqueado
       *[other] { $ads } anúncios bloqueados
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter frustrado
       *[other] { $fingerprinters } fingerprinters frustrados
    }
site-protection-name-trackers-ads-fingerprinters =
    Proteções: bloqueio de { $trackers ->
        [one] { $trackers } rastreador
       *[other] { $trackers } rastreadores
    } e { $ads ->
        [one] { $ads } anúncio
       *[other] { $ads } anúncios
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter frustrado
       *[other] { $fingerprinters } fingerprinters frustrados
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Conexão não segura. { $protections }
site-protection-name-mixed = Partes desta página não são seguras. { $protections }
site-protection-name-exception = Você confia no certificado deste site. O { -brand-short-name } não conseguiu verificar o certificado. { $protections }
site-protection-name-dangerous = Site perigoso. O { -brand-short-name } bloqueou este site.
site-protection-name-cert-error = Erro de certificado. O { -brand-short-name } não carregou a página.
site-protection-name-https-only-error = Conexão não segura. O { -brand-short-name } não carregou a página.
site-protection-name-net-error = Página não carregada.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Vazamento de dados em { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = As proteções só valem para sites.
site-protection-internal-extension-name = { $extension }, página de uma extensão. As proteções só valem para sites.
site-protection-internal-file-name = Arquivo local. As proteções só valem para sites.
site-protection-internal-sval-name = Página do { -brand-short-name }. As proteções só valem para sites.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Não é um site
site-protection-internal-extension-status = Página de uma extensão
site-protection-internal-extension-line = De uma extensão
site-protection-internal-file-title = Arquivo local
site-protection-internal-file-status = Neste dispositivo
site-protection-internal-file-line = Um arquivo neste dispositivo
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Página do próprio { -brand-short-name }
site-protection-internal-sval-line = Integrada ao { -brand-short-name }
site-protection-internal-well = O bloqueio e os controles do site não valem para as páginas do próprio { -brand-short-name }, arquivos locais ou extensões. Nada nesta página chega à rede a menos que você peça.
site-protection-internal-well-other = Esta página não tem endereço na web, então o bloqueio e os controles do site não valem para ela.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Proteções
# The line under the site's name.
site-protection-status-on = Proteções ativadas
site-protection-status-off = Proteções desativadas para este site
site-protection-status-not-loaded = Página não carregada
# The button that goes back from a list or from the connection's details.
site-protection-back = Voltar
site-protection-footer-sync = Suas escolhas sincronizam com todos os seus dispositivos.
site-protection-footer-private = As escolhas feitas em janelas privativas duram até você fechar as janelas e nunca sincronizam.
# A link to Settings' list of sites.
site-protection-manage-sites = Gerenciar sites

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Nesta página
# The heading while protections are off for the site.
site-protection-rows-allowed = Permitido nesta página
site-protection-list-trackers = Rastreadores bloqueados
site-protection-list-trackers-on = Rastreadores bloqueados em { $site }
site-protection-list-ads = Anúncios bloqueados
site-protection-list-ads-on = Anúncios bloqueados em { $site }
site-protection-list-fingerprinting = Fingerprinting frustrado
site-protection-list-fingerprinting-on = Fingerprinting frustrado em { $site }
site-protection-list-allowed = Rastreadores carregados
site-protection-list-allowed-on = Rastreadores carregados em { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = O canvas deu respostas falsas
site-protection-false-fonts = As fontes deram respostas falsas
site-protection-false-canvas-fonts = O canvas e as fontes deram respostas falsas
site-protection-list-empty = Nada nesta página agora.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Outros
# The button that copies a listed site's addresses.
site-protection-list-copy = Copiar

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Escolhas
site-protection-switches-site = Este site
site-protection-switches-note = As alterações recarregam a aba
site-protection-main = Proteções
site-protection-main-site = Proteções para este site
site-protection-main-sub = Bloqueia rastreadores e anúncios e resiste ao fingerprinting.
site-protection-fp = Proteção contra fingerprinting
site-protection-fp-sub = Desative para deixar o site ler os valores reais do seu dispositivo.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Ative para manter a proteção completa neste site.
site-protection-fp-private-fix = Janelas privativas sempre usam a correção da Mozilla neste site, então você não pode ativar a proteção completa aqui.
site-protection-fp-private = Uma janela privativa não pode desativar só a proteção contra fingerprinting. Em vez disso, desative todas as proteções para este site.
site-protection-compat = A correção da Mozilla enfraquece a proteção neste site, então o site reconhece seu dispositivo com mais facilidade.

## The connection's line in the protection panel

site-connection-line-secure = Conexão segura
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Seu software de segurança ou sua equipe de TI pode ver este site
site-connection-line-blocked-parts = O { -brand-short-name } bloqueou partes não seguras desta página
site-connection-line-associated = Aberta a partir de outra página
site-connection-line-http = Conexão não segura
site-connection-line-mixed = Partes desta página não são seguras
site-connection-line-exception = Exceção de certificado
site-connection-line-cert-error = Erro de certificado
site-connection-line-https-only-error = Conexão não segura
site-connection-line-dangerous = Site perigoso
site-connection-line-net-error = Sem conexão
site-connection-line-local = Nenhuma conexão para mostrar
site-connection-note-custom-root = Programas antivírus e empresas costumam verificar os sites desse jeito.
site-connection-note-blocked-parts = Esta página tentou carregar algumas partes de um jeito que outras pessoas poderiam adulterar, então o { -brand-short-name } bloqueou essas partes. Se algo na página não funcionar, provavelmente é por isso.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Esta conexão não é privada
site-connection-card-http-body = Tudo o que você digitar aqui, como senhas ou números de cartão, pode ser lido ou alterado por outras pessoas na rede.
site-connection-card-mixed-title = Partes desta página não são privadas
site-connection-card-mixed-body = Algumas imagens ou mídias desta página carregam sem criptografia, então outras pessoas na rede podem ver ou alterar esse conteúdo.
site-connection-card-exception-title = Você escolheu confiar neste certificado
site-connection-card-exception-body = O { -brand-short-name } não conseguiu verificar quem mantém este site.
site-connection-card-cert-error-title = O { -brand-short-name } não carregou esta página
site-connection-card-cert-error-body = O { -brand-short-name } não conseguiu verificar o certificado deste site. Alguém pode estar se passando pelo site.
site-connection-card-https-only-error-title = O { -brand-short-name } não carregou esta página
site-connection-card-https-only-error-body = Este site não oferece uma conexão segura, e o Modo somente HTTPS está ativado.
site-connection-card-dangerous-title = O { -brand-short-name } bloqueou este site
site-connection-card-dangerous-body = Há denúncias de que este site rouba informações ou instala software nocivo.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Conexão segura
site-connection-view-secure-sub = Este é { $site }, e o que você envia é criptografado.
site-connection-view-mixed-title = Partes desta página não são seguras
site-connection-view-mixed-sub = A página é criptografada, mas algumas imagens ou mídias dela não são.
site-connection-view-exception-title = Você confia neste certificado
site-connection-view-exception-sub = O { -brand-short-name } não conseguiu verificar o certificado. Você adicionou uma exceção para este site.
site-connection-view-http-title = Conexão não segura
site-connection-view-http-sub = { $site } não usa HTTPS. Tudo o que você enviar pode ser lido na rede.
site-connection-view-cert-error-title = Erro de certificado
site-connection-view-cert-error-sub = O { -brand-short-name } não conseguiu verificar o certificado deste site, então não carregou a página.
site-connection-view-https-only-error-title = Conexão não segura
site-connection-view-https-only-error-sub = { $site } não tem versão segura, então o { -brand-short-name } não abriu o site.
site-connection-view-dangerous-title = Site perigoso
site-connection-view-dangerous-sub = Este site foi denunciado como nocivo, então o { -brand-short-name } não carregou o site.
# Opens the page's details in a window of their own.
site-connection-more = Mais informações
# Under "More information": the name of the window that opens.
site-connection-more-sub = Informações da página

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Verificado como
site-cert-not-verified = Não verificado
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (verificado na UE)
site-cert-issued-by = Emitido por
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (autoassinado)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (instalado neste dispositivo)
# The dates the certificate is good for.
site-cert-valid = Validade
site-cert-encryption = Criptografia
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Nenhuma
site-cert-remove-exception = Remover exceção de certificado
site-cert-remove-exception-hint = O { -brand-short-name } vai avisar você de novo e deixar de carregar este site.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Somente HTTPS neste site
site-https-only-note = Desativado porque você criou uma exceção. Ative para tentar HTTPS primeiro. Recarrega a aba.
site-https-only-note-private = Desativado porque você criou uma exceção para este site. Uma janela privativa não pode remover a exceção.
site-https-only-note-saved = Desativado para este site em todos os dispositivos. Ative para voltar a ver o aviso. Recarrega a aba.
site-https-only-open = Abrir o site
site-https-only-always-devices = Sempre abrir em todos os seus dispositivos
site-https-only-always = Sempre abrir este site sem aviso

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Este site teve um vazamento de dados
site-breach-meta-accounts = { $month } · { $accounts } contas
site-breach-body = Se você tem uma conta aqui, troque a senha da conta.
site-breach-body-exposed = Dados expostos: { $classes }. Se você tem uma conta aqui, troque a senha da conta.
site-breach-source = Dados de { $source }
site-breach-dismiss = Descartar

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Configurações do site
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Configurações do site. Este site tem um Colorshift.
site-controls-remove-name = Remover deste site
site-controls-remove-count =
    { $count ->
        [one] Remover deste site ({ $count } regra removendo elementos aqui)
       *[other] Remover deste site ({ $count } regras removendo elementos aqui)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Remover deste site: ativado. Clique para sair.
site-controls-remove-off-private = Remover deste site (desativado em janelas privativas)
site-controls-remove-off-no-site = Remover deste site (só em sites)
site-controls-snip-name = Snip
site-controls-snip-count =
    { $count ->
        [one] Snip ({ $count } elemento recortado até você recarregar)
       *[other] Snip ({ $count } elementos recortados até você recarregar)
    }
site-controls-snip-on = Snip: ativado. Clique para sair.
site-controls-snip-off-no-site = Snip (só em sites)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (indisponível nesta página)
site-controls-markup-on = Markup: ativado. Clique para sair.
site-controls-colorshift-name = Aplicar Colorshift a este site
site-controls-colorshift-off-private = Aplicar Colorshift a este site (desativado em janelas privativas)
site-controls-colorshift-off-no-site = Aplicar Colorshift a este site (só em sites)
site-controls-clean-address-name = Copiar endereço limpo

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Vídeo e áudio
site-controls-media-sharing-screen = Vídeo e áudio: reproduzindo. Você não pode parar o vídeo e o áudio enquanto esta página compartilha sua tela.
site-controls-media-using-device = Vídeo e áudio: reproduzindo. Você não pode parar o vídeo e o áudio enquanto esta página usa sua câmera ou seu microfone.
site-controls-media-allowed-visit = Vídeo e áudio: permitidos nesta visita. Clique para parar.
site-controls-media-allowed-always = Vídeo e áudio: sempre permitidos neste site. Clique para parar.
site-controls-media-allowed = Vídeo e áudio: permitidos. Clique para parar.
site-controls-media-asked =
    { $what ->
        [video] Vídeo e áudio: esta página tentou reproduzir um vídeo. Clique para permitir nesta visita.
        [audio] Vídeo e áudio: esta página tentou reproduzir áudio. Clique para permitir nesta visita.
       *[media] Vídeo e áudio: esta página tentou reproduzir mídia. Clique para permitir nesta visita.
    }
site-controls-media-stopped-visit = Vídeo e áudio: parados nesta visita. Clique para permitir nesta visita.
site-controls-media-blocked-always = Vídeo e áudio: nunca permitidos neste site. Clique para permitir nesta visita.
site-controls-media-blocked = Vídeo e áudio: bloqueados. Clique para permitir nesta visita.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } quer reproduzir um vídeo.
        [audio] { $host } quer reproduzir áudio.
       *[media] { $host } quer reproduzir mídia.
    }
site-media-ask-allow-visit = Permitir nesta visita
site-media-ask-allow-visit-accesskey = P
site-media-ask-block-visit = Não permitir nesta visita
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Sempre permitir
site-media-ask-allow-always-accesskey = S

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Câmera
site-kind-microphone = Microfone
site-kind-screen = Tela
site-kind-geo = Localização
site-kind-xr = Headset de realidade virtual
site-kind-serial = Dispositivo serial
site-kind-desktop-notification = Notificações
site-kind-persistent-storage = Armazenamento
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Permissão

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Câmera: em uso. Clique para desativar.
site-controls-live-camera-muted = Câmera: desativada. Clique para reativar.
site-controls-live-microphone = Microfone: em uso. Clique para silenciar.
site-controls-live-microphone-muted = Microfone: silenciado. Clique para reativar.
site-controls-live-screen = Compartilhando sua tela. Clique para parar ou alterar.
site-controls-live-xr = Headset de realidade virtual: em uso. Clique para ver as configurações do site.
site-controls-live-serial = Dispositivo serial: em uso. Clique para ver as configurações do site.
site-controls-location-asking = Localização: este site está pedindo. A pergunta está aberta.
site-controls-location-waiting = Localização: este site está pedindo. Clique para responder.
site-controls-location-live = Localização: em uso. Clique para bloquear a localização neste site e recarregar a página.
site-controls-location-blocked = Localização: bloqueada. Esta página tentou usar sua localização. Clique para permitir a localização neste site e recarregar a página.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: este site está pedindo. A pergunta está aberta.
site-controls-ask-waiting = { $name }: este site está pedindo. Clique para responder.
site-controls-ask-blocked = { $name }: acesso bloqueado neste site. Esta página tentou usar essa permissão. Clique para ver as configurações do site.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Configurações do site
# Under the site's name at the top of the menu.
site-menu-status = Configurações do site
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Recarrega a aba
# A button on a row that puts the row's button beside the address.
site-menu-pin = Fixar na barra de endereços
site-menu-unpin = Desafixar da barra de endereços
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Uma janela privativa não pode alterar esta configuração.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Em uso agora
site-menu-sharing-screen = Compartilhando uma tela
site-menu-sharing-window = Compartilhando uma janela
site-menu-sharing-tab = Compartilhando uma aba
site-menu-stop = Parar
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Parar de compartilhar
site-menu-mute = Silenciar
site-menu-unmute = Reativar
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Desativar câmera
site-menu-unmute-camera = Reativar câmera
site-menu-mute-microphone = Silenciar microfone
site-menu-unmute-microphone = Reativar microfone

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Altere as cores, o tema e a fonte deste site
site-menu-colorshift-off-private = Desativado em janelas privativas, porque o Colorshift salva suas alterações.
site-menu-address-heading = Endereço
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Sem os parâmetros de rastreamento
site-menu-clean-address-untracked = Nenhum parâmetro de rastreamento que o { -brand-short-name } conheça
site-menu-markup-heading = Markup
site-menu-markup-create = Criar Markup
site-menu-markup-exit = Sair do Markup
site-menu-markup-sub = Destaques, tarefas e comentários nesta página
site-menu-markup-off = Você não pode usar o Markup nesta página

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elementos
site-menu-remove-label = Remover deste site…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Remover um elemento…
site-menu-remove-sub = Toda vez que você visitar
site-menu-remove-off-private = Desativado em janelas privativas, porque remover um elemento salva uma regra.
site-menu-snip-label = Snip…
site-menu-snip-sub = Até você recarregar

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Regras de remoção deste site
site-rules-label-scope = Regras de remoção de { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Ver todas as { $count } nas Configurações
site-rules-manage = Gerenciar nas Configurações
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Não está removendo nada nesta página no momento
        [one] Remove { $count } elemento nesta página
       *[other] Remove { $count } elementos nesta página
    }
site-rule-stops-download = Impede um download neste site
site-rule-turned-off-on = Desativada em { $host }
site-rule-set-for-site = Definida para o site inteiro
site-rule-set-for-scope = Definida para { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Excluir esta regra
site-rule-delete-named = Excluir esta regra: { $rule }
site-rule-delete-or-turn-on = Excluir esta regra ou reativar a regra
site-rule-delete-or-turn-on-named = Excluir esta regra ou reativar a regra: { $rule }
site-rule-delete-or-turn-off = Excluir ou desativar esta regra
site-rule-delete-or-turn-off-named = Excluir ou desativar esta regra: { $rule }
site-rule-delete-for-site = Excluir a regra do site inteiro
site-rule-delete-for-scope = Excluir a regra de { $scope }
site-rule-turn-on-for = Reativar a regra em { $host }
site-rule-turn-off-on = Desativar a regra em { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Vídeo e áudio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Vídeo e áudio neste site
site-menu-media-label-scope = Vídeo e áudio em { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript neste site
site-menu-javascript-label-scope = JavaScript em { $scope }
site-menu-javascript-on = O JavaScript está ativado
site-menu-javascript-off = O JavaScript está desativado
site-menu-javascript-note = Desativar o JavaScript faz alguns sites pararem de funcionar.
site-menu-javascript-private = Uma janela privativa não pode alterar esta configuração.
site-menu-links-heading = Links
site-menu-keep-links = Manter links nesta aba
site-menu-keep-links-note = Links entre páginas de { $scope } não podem abrir uma nova aba ou janela.
site-menu-compatibility-heading = Compatibilidade
site-menu-identify-as-chrome = Identificar-se como Chrome
site-menu-identify-as-chrome-note = Diz a este site que você está usando o Chrome. Alguns sites bloqueiam outros navegadores ou não funcionam direito neles.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Redefinir
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Permissões
site-menu-permissions-scope = Estas permissões valem só para { $host }.
site-menu-storage-grants-heading = Sites incorporados que podem manter você conectado neste site
# The permission to open one kind of link in another app.
site-permission-open-links = Abrir links { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Limpar { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Em uso
site-permission-allowed-visit = Permitido nesta visita
# Under the pop-ups permission.
site-permission-popups-blocked =
    { $count ->
        [one] { $count } bloqueado nesta página
       *[other] { $count } bloqueados nesta página
    }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Limpar cookies e dados do site
site-menu-clear-data-title = Limpar os cookies e os dados do site { $site }?
site-menu-clear-data-body = Você vai ser desconectado deste site, e a aba vai recarregar.
site-menu-clear-data-cancel = Cancelar
site-menu-clear-data-go = Limpar e recarregar

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Só este endereço
site-scope-wide-sub = Site inteiro

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = O que não estiver definido para { $name } segue o site inteiro.
site-scope-follows-host = O que não estiver definido para a porta { $port } segue { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = As configurações de { $name } valem para todos os endereços abaixo de { $name }. O que não estiver definido para { $name } segue o site inteiro.
site-scope-covers-port = As configurações de { $name } valem só para a porta { $port }. O que não estiver definido para a porta { $port } segue { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] { $host } mantém uma escolha própria para { $list }.
       *[other] { $host } mantém escolhas próprias para { $list }.
    }
site-scope-kind-style = estilo
site-scope-kind-fingerprinting = fingerprinting
site-scope-kind-protections = proteções
site-scope-kind-javascript = JavaScript
site-scope-kind-links = links
site-scope-kind-identify-as-chrome = Identificar-se como Chrome
site-scope-kind-media = vídeo e áudio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Permitir
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Permitir nesta sessão
site-permission-block = Bloquear
site-permission-ask = Perguntar
# The permission that lets a site offer to install an extension.
site-permission-install = Instalar extensões

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Pode instalar extensões
site-permission-install-blocked = Não pode instalar extensões
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: permitido
        [session] { $label }: permitido nesta sessão
        [ask] { $label }: sempre perguntar
       *[blocked] { $label }: bloqueado
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } em { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (padrão)

## Whether a site may play video and audio by itself

site-media-allow = Sempre permitir
site-media-ask = Perguntar antes
site-media-block = Sempre negar

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Aplicar Colorshift a este site…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Permite mudar a aparência do site. As alterações sincronizam com todos os seus dispositivos.
site-style-close = Fechar
site-style-reset = Redefinir
site-style-cancel = Cancelar
site-style-save = Salvar
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Este site tem um Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Cor
site-style-wheel-line = Arraste o ponto grande para tingir a página. Quanto mais longe do centro o ponto estiver, mais forte é a tonalidade.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Cores claras
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Cores escuras
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Vermelho, intensidade de { $strength } por cento
        [orange] Laranja, intensidade de { $strength } por cento
        [yellow] Amarelo, intensidade de { $strength } por cento
        [green] Verde, intensidade de { $strength } por cento
        [teal] Verde-azulado, intensidade de { $strength } por cento
        [blue] Azul, intensidade de { $strength } por cento
        [purple] Roxo, intensidade de { $strength } por cento
       *[pink] Rosa, intensidade de { $strength } por cento
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Vermelho
        [orange] Laranja
        [yellow] Amarelo
        [green] Verde
        [teal] Verde-azulado
        [blue] Azul
        [purple] Roxo
       *[pink] Rosa
    }
site-style-tint-none = Sem tonalidade
site-style-contrast = Contraste
site-style-brightness = Brilho
site-style-saturation = Saturação
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Sem alteração
site-style-adjustment-more = { $percent } por cento a mais
site-style-adjustment-less = { $percent } por cento a menos

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Tema
site-style-theme-auto = Automático
site-style-theme-light = Claro
site-style-theme-dark = Escuro
site-style-font = Fonte
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Fonte: { $font }
# The page's own font.
site-style-font-original = Original
site-style-font-system = Sistema
site-style-font-serif = Serifada
site-style-font-mono = Monoespaçada
# A font that is easy to read.
site-style-font-readable = Legível

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Tonalidade vermelha
        [orange] Tonalidade laranja
        [yellow] Tonalidade amarela
        [green] Tonalidade verde
        [teal] Tonalidade verde-azulada
        [blue] Tonalidade azul
        [purple] Tonalidade roxa
       *[pink] Tonalidade rosa
    }
site-style-summary-contrast-first = Contraste { $value }
site-style-summary-contrast = contraste { $value }
site-style-summary-brightness-first = Brilho { $value }
site-style-summary-brightness = brilho { $value }
site-style-summary-saturation-first = Saturação { $value }
site-style-summary-saturation = saturação { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Tema claro
       *[dark] Tema escuro
    }
site-style-summary-theme =
    { $theme ->
        [light] tema claro
       *[dark] tema escuro
    }
site-style-summary-font-first =
    { $font ->
        [system] Fonte do sistema
        [serif] Fonte serifada
        [mono] Fonte monoespaçada
       *[readable] Fonte legível
    }
site-style-summary-font =
    { $font ->
        [system] fonte do sistema
        [serif] fonte serifada
        [mono] fonte monoespaçada
       *[readable] fonte legível
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Clique no que você quer remover
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Escolher
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Remover { $element }
site-picker-snip-title = Clique no que você quer recortar
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Recortar
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Recortar { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Imagem
site-picker-element-link = Link
site-picker-element-frame = Frame
site-picker-element-video = Vídeo
site-picker-element-audio = Áudio
site-picker-element-sidebar = Barra lateral
site-picker-element-navigation = Navegação
site-picker-element-header = Cabeçalho
site-picker-element-footer = Rodapé
site-picker-element-section = Seção
site-picker-element-button = Botão
site-picker-element-dialog = Diálogo
# Any other element.
site-picker-element-box = Bloco

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Remover deste site
# The card's title, and the button that saves the rule.
site-picker-remove-from = Remover de { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Remover de
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Quanto remover
site-picker-count =
    { $count ->
        [one] Remove { $count } elemento nesta página
       *[other] Remove { $count } elementos nesta página
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Impedir também o download
site-picker-download-sub-image = A imagem não vai nem carregar neste site.
site-picker-download-sub-frame = O frame não vai nem carregar neste site.
site-picker-download-sub-video = O vídeo não vai nem carregar neste site.
site-picker-download-sub-audio = O áudio não vai nem carregar neste site.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Salvo em Meus filtros. Sincroniza com seus dispositivos.
site-picker-cancel = Cancelar
site-picker-remove = Remover

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Removido de { $site }
site-picker-snipped = Recortado. Recarregar traz o elemento de volta.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Remover deste site está desativado aqui.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Esquecer { $site }?
# The list of parts follows.
site-forget-body = Em todos os Workspaces, isso limpa:
# The button that forgets the site.
site-forget-ok = Esquecer { $site }
site-forget-cancel = Cancelar
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Em todos os dispositivos
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Neste dispositivo
site-forget-foot = O { -brand-short-name } remove as partes sincronizadas também dos seus outros dispositivos. Esquecer { $site } não pode ser desfeito.
site-forget-foot-unsynced = O { -brand-short-name } remove as partes sincronizadas também dos seus outros dispositivos. Esquecer { $site } não pode ser desfeito. Parte do histórico de { $site } pode continuar nos seus outros dispositivos.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Configurações deste site
site-forget-part-exceptions = Exceções de fingerprinting
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Regras de elementos removidos
site-forget-part-favorites = Favoritos e pins
site-forget-part-archive = Abas arquivadas
site-forget-part-history = Histórico
site-forget-part-downloads = Downloads
site-forget-part-data = Cookies e dados do site
site-forget-part-caches = Caches
site-forget-part-permissions = Permissões
site-forget-part-cert-exceptions = Exceções de certificado
# The settings saved for single addresses of the site.
site-forget-part-hosts = Configurações de endereços em { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } visita
       *[other] { $count } visitas
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } endereço
       *[other] { $count } endereços
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Só cookies
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Contando…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Uma parte de { $site } não foi esquecida
        [2] Duas partes de { $site } não foram esquecidas
        [3] Três partes de { $site } não foram esquecidas
        [4] Quatro partes de { $site } não foram esquecidas
        [5] Cinco partes de { $site } não foram esquecidas
        [6] Seis partes de { $site } não foram esquecidas
        [7] Sete partes de { $site } não foram esquecidas
        [8] Oito partes de { $site } não foram esquecidas
        [9] Nove partes de { $site } não foram esquecidas
        [10] Dez partes de { $site } não foram esquecidas
       *[other] { $count } partes de { $site } não foram esquecidas
    }
site-forget-failed-reason = O { -brand-short-name } não conseguiu gravar no disco.
site-forget-try-again = Tentar novamente

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Gráficos
site-fp-canvas-noise-label = Ruído no canvas
site-fp-canvas-noise-note = Adiciona um ruído leve às imagens que os sites leem de volta de um canvas. Editores de imagem podem mostrar pequenas variações de cor.
site-fp-webgl-bucket-label = Agrupamento de fabricantes no WebGL
site-fp-webgl-bucket-note = Informa sua placa de vídeo como uma família comum. Alguns jogos podem escolher uma qualidade mais baixa.
site-fp-webgpu-flag-label = Indicador de fallback do WebGPU oculto
site-fp-webgpu-flag-note = Oculta se o WebGPU roda por software. Os sites podem tentar gráficos que seu dispositivo não consegue rodar com rapidez.
site-fp-webgpu-timestamps-label = Consultas de tempo do WebGPU ocultas
site-fp-webgpu-timestamps-note = Oculta a medição precisa de tempo da GPU. Ferramentas de análise de desempenho da GPU perdem os tempos exatos.
site-fp-canvas-3p-label = Leituras de canvas por terceiros bloqueadas
site-fp-canvas-3p-note = Frames incorporados não podem ler imagens de canvas. Mapas, captchas ou editores incorporados podem falhar.
site-fp-webgl-fixed-label = Textos fixos do WebGL
site-fp-webgl-fixed-note = Todo { -brand-short-name } informa os mesmos textos de gráficos. Sites 3D podem escolher shaders errados ou se recusar a funcionar.
site-fp-gl-limits-label = Limites do WebGL e do WebGPU restringidos
site-fp-gl-limits-note = Informa limites gráficos comuns. Sites 3D exigentes podem reduzir os detalhes ou falhar.
site-fp-gl-noise-label = Ruído na leitura do WebGL
site-fp-gl-noise-note = Adiciona ruído aos pixels lidos de volta do WebGL. Capturas de tela de ferramentas 3D podem parecer granuladas.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Fontes e texto
site-fp-lang-fonts-label = Só fontes dos pacotes de idioma
site-fp-lang-fonts-note = Os sites veem só as fontes que vêm com os idiomas do seu sistema. As fontes que você instalou não aparecem.
site-fp-math-label = Resultados matemáticos padronizados
site-fp-math-note = As funções matemáticas dão os mesmos resultados em todos os dispositivos. Ferramentas científicas podem diferir no último dígito.
site-fp-emoji-label = Fonte de emoji incluída
site-fp-emoji-note = Os emoji usam a fonte do próprio { -brand-short-name }, igual em todos os dispositivos. Os emoji ficam diferentes dos emoji do seu sistema, e os mais novos podem aparecer no estilo do seu sistema.
site-fp-generics-label = Fontes genéricas restritas
site-fp-generics-note = Serifada, sem serifa e monoespaçada apontam para fontes fixas. As páginas podem ficar mais simples do que o previsto.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Aparência
site-fp-accent-label = Cor de destaque do sistema oculta
site-fp-accent-note = Os sites recebem uma cor de destaque padrão. Os controles de formulário não vão combinar com a cor do seu sistema.
site-fp-a11y-hidden-label = Transparência reduzida e cores invertidas ocultas
site-fp-a11y-hidden-note = Os sites não conseguem saber que essas configurações do sistema estão ativadas, então os sites não se adaptam às configurações.
site-fp-srgb-label = sRGB e faixa padrão
site-fp-srgb-note = Informa uma tela padrão. Imagens HDR e de gama ampla de cores aparecem em cores padrão.
site-fp-sys-colours-label = Cores do sistema substitutas
site-fp-sys-colours-note = Os sites recebem cores de sistema padrão. Alguns controles podem destoar do tema.
site-fp-motion-label = Movimento reduzido e contraste ocultos
site-fp-motion-note = Os sites não conseguem ver que você pediu movimento reduzido ou mais contraste. Se você depende de movimento reduzido ou de mais contraste, deixe esta opção desativada, porque os sites não vão respeitar nenhuma das duas configurações.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Tela e janela
site-fp-size-label = Tamanho da tela agrupado
site-fp-size-note = Informa sua tela como um tamanho comum igual ou maior que o real. Pop-ups podem abrir um pouco fora do lugar.
site-fp-avail-label = Tela disponível
site-fp-avail-note = Informa a tela disponível como a tela inteira. Pop-ups podem abrir um pouco fora do lugar.
site-fp-outer-label = Tamanho externo da janela
site-fp-outer-note = Informa a janela como a página mais uma barra de ferramentas padrão. Pop-ups dimensionados pela janela podem ficar um pouco desalinhados.
site-fp-pos-label = Posição da janela em 0,0
site-fp-pos-note = Os sites veem a janela no canto superior esquerdo. Pop-ups posicionados ao lado da janela podem aparecer em outro lugar.
site-fp-depth-label = Profundidade de cor
site-fp-depth-note = Informa a profundidade de cor que a maioria das telas do seu sistema informa. Nenhum problema conhecido.
site-fp-size-tight-label = Grupos de tela mais restritos
site-fp-size-tight-note = Informa sua tela como um de poucos tamanhos muito comuns, igual ou maior que o real. Pop-ups podem abrir mais fora do lugar.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Adiciona margens para que a página tenha um tamanho comum. Você vai ver faixas em volta das páginas.
site-fp-dpr-label = Proporção de pixels do dispositivo fixa
site-fp-dpr-note = Informa uma escala de tela de 2 no zoom normal. Textos e imagens podem parecer um pouco borrados.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Áudio, vídeo e mídia
site-fp-audio-noise-label = Ruído no áudio
site-fp-audio-noise-note = Adiciona uma alteração inaudível ao áudio que os sites analisam ou renderizam offline. Ferramentas de áudio podem medir níveis um pouquinho mais baixos.
site-fp-voices-label = Só as vozes padrão do sistema
site-fp-voices-note = A leitura em voz alta usa as vozes do próprio sistema para o seu idioma. As vozes que você adicionou, ou as de outros idiomas, não são oferecidas.
site-fp-vstats-label = Estatísticas de quadros de vídeo
site-fp-vstats-note = Oculta a contagem de quadros perdidos. Sites de streaming podem escolher a qualidade com menos acerto.
site-fp-merr-label = Texto de erros de mídia
site-fp-merr-note = Os erros de mídia dão mensagens genéricas. Os reprodutores podem mostrar erros menos úteis.
site-fp-captions-label = Carregamento de legendas
site-fp-captions-note = Os arquivos de legenda carregam como o resto do conteúdo da página. As legendas de alguns reprodutores podem não aparecer.
site-fp-devices-label = Lista fixa de dispositivos antes da permissão
site-fp-devices-note = Os sites veem uma câmera e um microfone até você permitir esse tipo de dispositivo. Os seletores de dispositivo só mostram a lista completa de um tipo depois que você permite.
site-fp-hwdec-label = Decodificação por hardware e DRM normalizados
site-fp-hwdec-note = Informa decodificação de vídeo padrão e oculta o DRM por hardware. Serviços de streaming podem escolher qualidade ou resolução mais baixa.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Idioma e região
site-fp-all-languages-label = Informar aos sites todos os seus idiomas
site-fp-all-languages-note = Deixa os sites oferecerem seus outros idiomas e torna você mais fácil de rastrear. Com a opção desativada, os sites veem só seu primeiro idioma.
site-fp-tz-label = Fuso horário falso
site-fp-tz-note = Informa seu fuso horário como UTC. Calendários e sites de reservas podem mostrar horários errados.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware e dispositivos
site-fp-real-cores-label = Informar o número real de núcleos da CPU
site-fp-real-cores-note = Aplicativos web pesados podem rodar mais rápido, e você fica mais fácil de rastrear. Com a opção desativada, cada site vê um número diferente, entre a metade e o total dos seus núcleos.
site-fp-touch-label = Pontos de toque reduzidos
site-fp-touch-note = Informa o suporte a toque como sim ou não. Nenhum problema conhecido.
site-fp-radius-label = Raio e força do toque zerados
site-fp-radius-note = Oculta o tamanho do dedo e a pressão. Aplicativos de desenho perdem a pressão do toque.
site-fp-pdf-label = Indicador de visualizador de PDF
site-fp-pdf-note = Os sites sempre veem um visualizador de PDF integrado. Nenhum problema conhecido.
site-fp-gp-id-label = IDs genéricos de controle
site-fp-gp-id-note = Controles padrão informam um nome genérico. Um jogo pode não mostrar o nome do seu controle.
site-fp-perm-states-label = Estados de permissão
site-fp-perm-states-note = As permissões que você bloqueia para todos os sites aparecem como ainda não perguntadas. Um site pode pedir uma permissão que você bloqueia em todos os lugares.
site-fp-gp-block-label = Controles bloqueados
site-fp-gp-block-note = Os sites não podem usar controles de jogo. Jogos no navegador não vão ver seu controle.
site-fp-pen-label = Pressão e inclinação da caneta normalizadas
site-fp-pen-note = As canetas informam pressão e inclinação fixas. Aplicativos de desenho perdem a pressão da caneta.
site-fp-kb-label = Layout de teclado falso
site-fp-kb-note = Informa um layout de teclado padrão. Jogos e atalhos podem mostrar as teclas erradas.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Tempo
site-fp-timers-label = Temporizadores menos precisos
site-fp-timers-note = Arredonda mais os temporizadores. Animações, jogos e benchmarks podem travar.
site-fp-fps-label = Limite de quadros em 60 Hz
site-fp-fps-note = Limita as animações a 60 quadros por segundo. Telas de alta taxa de atualização ficam menos fluidas.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Rede
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (chamadas no navegador)
site-fp-webrtc-on-label = Permitir chamadas
site-fp-webrtc-on-note = Chamadas e conversas por vídeo funcionam. Os sites não veem seu endereço na rede local.
site-fp-webrtc-proxy-label = Só pelo seu proxy
site-fp-webrtc-proxy-note = As chamadas só conectam pelo seu proxy, e só quando o serviço oferece um relay acessível por ele. Sem proxy, as chamadas não conectam.
site-fp-webrtc-off-label = Bloquear
site-fp-webrtc-off-note = Os sites não podem usar WebRTC. Chamadas e conversas por vídeo no navegador não funcionam.
site-fp-rtc-proxy-label = O WebRTC nunca contorna um proxy
site-fp-rtc-proxy-note = As chamadas também passam pelo seu proxy. As chamadas podem demorar mais para conectar atrás de um proxy.
site-fp-partition-label = Conexões por proxy particionadas
site-fp-partition-note = Cada site tem suas próprias conexões por proxy. As páginas podem carregar um pouco mais devagar.
site-fp-prefetch-label = Pré-carregamento desativado
site-fp-prefetch-note = O { -brand-short-name } não carrega links antes de você clicar neles. As páginas podem abrir um instante depois.
site-fp-encrypted-dns-label = DNS criptografado
site-fp-encrypted-dns-note = O { -brand-short-name } consulta os sites por um resolvedor criptografado. Os filtros do roteador param de funcionar, e um nome da sua rede de casa ou do trabalho também, até você adicionar o nome em DNS seguro › Nomes internos.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Sinais de privacidade
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Diz aos sites para não vender nem compartilhar seus dados. Em alguns lugares, a lei obriga os sites a respeitar o pedido.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Pede aos sites que não rastreiem você. Nada obriga os sites a respeitar o pedido, e poucos respeitam.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Compatibilidade
site-fp-moz-compat-label = Correções de compatibilidade da Mozilla
site-fp-moz-compat-note = Enfraquece a proteção nos sites do Google e do Bing, seguindo uma lista que a Mozilla publica. Isso pode melhorar o funcionamento desses sites, mas eles também reconhecem seu dispositivo com mais facilidade.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = O site lê imagens de canvas e WebGL sem ruído.
site-fp-exception-fonts-label = Fontes instaladas
site-fp-exception-fonts-note = O site vê as fontes que você instalou.
site-fp-exception-voices-label = Todas as vozes de fala
site-fp-exception-voices-note = O site pode ler em voz alta com todas as vozes do seu sistema.
site-fp-exception-languages-label = Todos os seus idiomas
site-fp-exception-languages-note = O site vê todos os idiomas que você definiu.
site-fp-exception-gpu-timing-label = Consultas de tempo do WebGPU
site-fp-exception-gpu-timing-note = O site pode medir com precisão o tempo do trabalho da GPU.
site-fp-exception-audio-label = Hardware de áudio padrão
site-fp-exception-audio-note = O site vê uma taxa de amostragem, uma latência de saída e um número de canais padrão.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = As exceções de fingerprinting só funcionam para sites com nome, e não para um endereço como este.
