# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Padrões para todos os sites
settings-sites-defaults-description = Um site segue estes padrões até você fazer uma escolha para o site.
settings-sites-defaults-javascript = Executar JavaScript em todos os sites
settings-sites-defaults-javascript-description = O botão JavaScript ao lado da barra de endereços ativa ou desativa o JavaScript em um site.
settings-sites-defaults-media = Vídeo e áudio que começam sozinhos
settings-sites-defaults-permissions = Permissões

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = O { -brand-short-name } mantém as escolhas desta janela privativa para cada site até você fechar a janela.
# The accessible name of the list.
settings-sites-list-label = Seus sites
# The heading over the list of sites.
settings-sites-heading = Seus sites
settings-sites-search = Procurar um site
settings-sites-add = Adicionar site
settings-sites-empty-title = Ainda não há sites
settings-sites-empty-body = Um site entra na lista quando você faz uma escolha para o site, ou quando o { -brand-short-name } guarda neste dispositivo o nível de zoom, o idioma da ortografia, a pasta de envio, os cookies ou outros dados do site.
settings-sites-empty-body-private = Um site entra na lista quando você faz uma escolha para o site nesta janela.
settings-sites-no-match-title = Nenhum site corresponde a “{ $typed }”
settings-sites-no-match-body = Confira a grafia ou tente outra palavra.
settings-sites-no-kind-title = Nenhum site deste tipo
settings-sites-no-kind-body = Escolha outro tipo de site para mostrar.
settings-sites-show-all = Mostrar todos os sites
settings-sites-show-more = Mostrar mais { $count }
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Mostrar
settings-sites-filter-all = Todos os sites
settings-sites-filter-off = Todas as proteções desativadas
settings-sites-filter-fingerprinting = Proteção contra fingerprinting desativada
settings-sites-filter-exceptions = Exceções de fingerprinting
settings-sites-filter-hidden = Elementos removidos
settings-sites-filter-js-allow = JavaScript permitido
settings-sites-filter-js-block = JavaScript bloqueado
settings-sites-filter-permissions = Com permissões
settings-sites-filter-extensions = Com ajustes de extensões
settings-sites-filter-media =
    { $choice ->
        [allow] Vídeo e áudio: Sempre permitir
        [ask] Vídeo e áudio: Perguntar antes
       *[block] Vídeo e áudio: Sempre negar
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Todas as proteções ativadas
settings-sites-protections-full = Todas as proteções ativadas, sem a correção da Mozilla
settings-sites-protections-fingerprinting = Proteção contra fingerprinting desativada
settings-sites-protections-off = Todas as proteções desativadas

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Site ou endereço
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Adicionar um site
settings-sites-add-empty = Digite um site ou cole um endereço.
settings-sites-add-invalid = Digite um site, como ebay.co.uk, ou cole um endereço.
settings-sites-add-covers = As configurações de { $site } valem para todos os endereços em { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Exceções de fingerprinting: { $list }
settings-sites-differs-insecure = Abre sem aviso quando o site não é seguro
settings-sites-differs-media =
    { $choice ->
        [allow] Vídeo e áudio: sempre permitir
        [ask] Vídeo e áudio: perguntar antes
       *[block] Vídeo e áudio: sempre negar
    }
settings-sites-differs-js-allow = JavaScript permitido
settings-sites-differs-js-block = JavaScript bloqueado
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } elemento removido
       *[other] { $count } elementos removidos
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } ativada
       *[off] { $name } desativada
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } elemento mostrado novamente
       *[other] { $count } elementos mostrados novamente
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Configurações só para endereços deste site
settings-sites-remove = Remover
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Remover escolhas de { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Faz { $site } voltar aos padrões. Os cookies e os logins continuam.
settings-sites-remove-title-host = Remove as escolhas de { $host }. Tudo volta a vir de { $site }.
settings-sites-remove-title-with-hosts = Faz { $site } voltar aos padrões. Os endereços em { $site } mantêm as escolhas próprias. Os cookies e os logins continuam.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } foi removido.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Remover escolhas de { $site }?
settings-sites-reset-body =
    { $count ->
        [one] As escolhas de { $site } voltam aos padrões, e o { -brand-short-name } exclui de Meus filtros a regra de elemento removido de { $site }.
       *[other] As escolhas de { $site } voltam aos padrões, e o { -brand-short-name } exclui de Meus filtros as { $count } regras de elementos removidos de { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] As escolhas e as exceções de fingerprinting de { $site } voltam aos padrões, e o { -brand-short-name } exclui de Meus filtros a regra de elemento removido de { $site }.
       *[other] As escolhas e as exceções de fingerprinting de { $site } voltam aos padrões, e o { -brand-short-name } exclui de Meus filtros as { $count } regras de elementos removidos de { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Remover e excluir { $count } regra
       *[other] Remover e excluir { $count } regras
    }
settings-sites-reset-keeps = Os cookies, os logins e os dados do site continuam. Você continua conectado.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Impede um download
settings-sites-hidden-show = Mostrar novamente
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Mostrar { $rule } novamente
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Abrir em Meus filtros

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } e mais { $count } escolha
       *[other] { $first } e mais { $count } escolhas
    }
settings-sites-page-stored-zoom-first = Zoom em { $percent }%
settings-sites-page-stored-zoom-later = zoom em { $percent }%
settings-sites-page-stored-spellcheck-first = Ortografia verificada em { $language }
settings-sites-page-stored-spellcheck-later = ortografia verificada em { $language }
settings-sites-page-stored-upload-first = Pasta de envio memorizada
settings-sites-page-stored-upload-later = pasta de envio memorizada
settings-sites-page-stored-data-first = { $size } de dados do site
settings-sites-page-stored-data-later = com { $size } de dados do site
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = com cookies
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Sites
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Configurações
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Mais
# The accessible name of that button.
settings-sites-page-more-label = Mais para este site
# The menu's item.
settings-sites-page-add-address-item = Adicionar um endereço…
settings-sites-page-private-note = As alterações neste site duram até você fechar esta janela privativa
settings-sites-page-nothing-saved = Nada está salvo para { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Vale para
settings-sites-page-scope-whole = Site inteiro
# The last choice in that menu.
settings-sites-page-scope-add-address = Adicionar um endereço…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Endereço em { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Adicionar um endereço
settings-sites-page-add-address-covers-host = As permissões são salvas só para { $address }. As outras configurações valem para { $host }.
settings-sites-page-add-address-covers-site = As permissões são salvas só para { $address }. As outras configurações valem para o site inteiro.
settings-sites-page-add-address-empty = Digite um endereço em { $site }.
settings-sites-page-add-address-invalid = Digite um endereço em { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Site inteiro
settings-sites-page-whole-note = Estas configurações valem para todos os endereços em { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Para { $host }
settings-sites-page-host-note = O que não estiver definido para { $host } segue o site inteiro.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Padrão
settings-sites-page-protections = Proteções
settings-sites-page-protections-description = As proteções bloqueiam rastreadores e anúncios e resistem ao fingerprinting.
settings-sites-page-media = Vídeo e áudio
settings-sites-page-media-default =
    { $choice ->
        [allow] Padrão para todos os sites: Sempre permitir
        [ask] Padrão para todos os sites: Perguntar antes
       *[block] Padrão para todos os sites: Sempre negar
    }
settings-sites-page-exceptions = Exceções de fingerprinting
settings-sites-page-exceptions-description = Os scripts desta lista podem ler detalhes do seu dispositivo.
settings-sites-page-exceptions-protection-off = A proteção contra fingerprinting está desativada para este site, então o site pode ler todos os valores.
settings-sites-page-exceptions-private = Janelas privativas não podem guardar exceções de fingerprinting.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Permitido
settings-sites-page-javascript-blocked = Bloqueado
settings-sites-page-javascript-default-allowed = Padrão para todos os sites: permitido
settings-sites-page-javascript-default-blocked = Padrão para todos os sites: bloqueado
settings-sites-page-keep-links = Manter links nesta aba
settings-sites-page-keep-links-description = Links entre páginas de { $site } não podem abrir uma nova aba ou janela.
settings-sites-page-identify-as-chrome = Identificar-se como Chrome
settings-sites-page-identify-as-chrome-description = Diz a este site que você está usando o Chrome. Alguns sites bloqueiam outros navegadores ou não funcionam direito neles. Alterar esta opção recarrega as abas abertas do site.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Extensões

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Permissões
settings-sites-page-permissions-description = Valem em todos os Workspaces.
settings-sites-page-permissions-none = Nenhuma permissão está salva para { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } em páginas { $scheme }
settings-sites-page-permission-name-address = { $label } para { $address }
settings-sites-page-permission-name-scheme-address = { $label } em páginas { $scheme } para { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Padrão ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Permitir
settings-sites-page-cookie-block = Bloquear
settings-sites-page-permission-granted-by-default = O { -brand-short-name } concede esta permissão por padrão
settings-sites-page-permission-cookie-exception = Uma exceção à sua configuração de cookies

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Elementos removidos
settings-sites-page-hidden-every-port = Os elementos removidos continuam removidos em todas as portas de { $host }.
settings-sites-page-hidden-empty-title = Nada removido ainda
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = As partes deste site que você remover com Remover deste site aparecem aqui.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } também segue { $count } regra do site inteiro.
       *[other] { $host } também segue { $count } regras do site inteiro.
    }
settings-sites-page-markup = Notas de Markup
settings-sites-page-markup-empty-title = Nenhuma nota de Markup
settings-sites-page-markup-empty-body = As notas que você fizer nas páginas deste site com o Markup aparecem aqui.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } nota
       *[other] { $count } notas
    }
settings-sites-page-markup-open = Abrir
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Abrir { $page }
settings-sites-page-markup-clear = Limpar notas de Markup
settings-sites-page-markup-clear-title = Limpar as notas de Markup em { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } nota e as respostas da nota serão excluídas de todos os dispositivos.
       *[other] { $count } notas e as respostas das notas serão excluídas de todos os dispositivos.
    }
settings-sites-page-markup-clear-confirm = Limpar
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Remover
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Removido
settings-sites-page-style-undo = Desfazer
settings-sites-page-style-inherited-site = { $style }. Este Colorshift está salvo para o site inteiro.
settings-sites-page-style-inherited-host = { $style }. Este Colorshift está salvo para { $host }.
settings-sites-page-style-empty-title = Ainda não há Colorshift
settings-sites-page-style-empty-body = As cores, o tema e a fonte que você escolher com o Colorshift aparecem aqui.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Dados do site
settings-sites-page-data-reading = Ainda lendo os dados armazenados. Os Workspaces e os tamanhos aparecem aqui quando a leitura terminar.
settings-sites-page-data-reading-slow = A leitura dos dados armazenados está demorando.
settings-sites-page-data-empty-title = Nenhum cookie ou dado de site
settings-sites-page-data-empty-body = O que este site armazena neste dispositivo aparece aqui.
settings-sites-page-data-shared = Cookies compartilhados
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Isolado
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace sem título
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Workspace removido
settings-sites-page-data-removed-description = O Workspace foi excluído
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Só cookies
settings-sites-page-data-clear = Limpar
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Limpar: { $name }
settings-sites-page-data-not-cleared = Não foi limpo. O { -brand-short-name } não conseguiu gravar no disco.
settings-sites-page-data-clear-again = Tentar novamente
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Tentar limpar novamente: { $name }
settings-sites-page-data-clear-everywhere = Limpar em todos os lugares
settings-sites-page-clear-everywhere-title = Limpar { $site } em todos os lugares?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = A limpeza desconecta você de { $site } em todos os Workspaces.
settings-sites-page-clear-everywhere-body = A limpeza desconecta você de { $site } em todos os Workspaces e exclui os cookies e os dados do site.
settings-sites-page-clear-everywhere-body-size = A limpeza desconecta você de { $site } em todos os Workspaces e exclui { $size } de cookies e dados do site.
settings-sites-page-clear-everywhere-body-places = A limpeza desconecta você de { $site } em todos os Workspaces e exclui os cookies e os dados do site de { $places }.
settings-sites-page-clear-everywhere-body-size-places = A limpeza desconecta você de { $site } em todos os Workspaces e exclui { $size } de cookies e dados do site de { $places }.
settings-sites-page-clear-everywhere-confirm = Limpar e desconectar
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = cookies compartilhados
settings-sites-page-data-place-removed = um Workspace removido

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Esquecer este site
settings-sites-page-forget-description = Limpa tudo o que o { -brand-short-name } guarda de { $site }, em todos os Workspaces.
settings-sites-page-forget-nothing = Nada para esquecer.
settings-sites-page-forget-button = Esquecer…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } foi esquecido
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Tentar novamente
