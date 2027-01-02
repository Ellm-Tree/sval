# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Instalação a partir de sites
extensions-install-warn = Avisar quando um site tentar instalar uma extensão
extensions-updates-heading = Atualizações de extensões
extensions-updates-wait = Dias de espera antes de instalar atualizações de extensões
extensions-updates-wait-description = A espera dá tempo para a Mozilla desativar uma atualização nociva antes que a atualização chegue até você.
extensions-empty-title = Ainda não há extensões
extensions-empty-body = As extensões que você instalar aparecem nesta lista.
extensions-themes-empty-title = Ainda não há temas
extensions-themes-empty-body = Os temas que você instalar aparecem nesta lista.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Instalar uma extensão a partir de um arquivo
# The kind of file that dialog lists.
extensions-file-picker-filter = Extensões

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Remover
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Remover { $name }
extensions-other-add = Adicionar
# The button while the extension is being added.
extensions-other-adding = Adicionando…
# The accessible name of extensions-other-add.
extensions-other-add-label = Adicionar { $name }
extensions-other-add-failed = O { -brand-short-name } não conseguiu adicionar { $name }. Verifique sua conexão com a internet e tente novamente.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Remover { $name }?
extensions-remove-body = O { -brand-short-name } exclui { $name } e os dados correspondentes deste dispositivo.
extensions-remove-confirm = Remover
# The status line once the extension or theme is gone.
extensions-removed = { $name } foi removido.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Extensões
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Configurações
# The heading of the page's first card.
extensions-page-general-card = Extensão
extensions-page-run = Executar esta extensão
extensions-page-private = Funcionar em janelas privativas
extensions-page-private-description = { $name } pode ver o que você faz em janelas privativas
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Nunca
extensions-page-private-never-description = Esta extensão não pode funcionar em janelas privativas
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Sempre
extensions-page-private-always-description = { $name } precisa funcionar em janelas privativas
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Executar nestes Workspaces
extensions-page-workspaces-description = { $name } só pode ler e alterar as páginas das suas abas nos Workspaces que você ativar
extensions-page-workspaces-all-on = Ativar todos
extensions-page-workspaces-all-off = Desativar todos
# The row that opens the extension's own settings.
extensions-page-options = Configurações da extensão
extensions-page-options-open = Abrir
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Configurações da extensão
extensions-page-options-show = Mostrar configurações
extensions-page-options-private = { $name } não pode funcionar em janelas privativas, então as configurações da extensão só aparecem quando você abre as Configurações em uma janela que não seja privativa.
extensions-page-remove = Remover { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Remover
extensions-page-remove-note = Remover { $name } exclui a extensão e os dados da extensão deste dispositivo.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Atualizar esta extensão automaticamente
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Atualização em espera
extensions-page-update-installs-on = A versão { $version } será instalada em { $date }
extensions-page-update-failed = O { -brand-short-name } não conseguiu instalar a atualização. Tente novamente mais tarde.
extensions-page-update-now = Atualizar agora
extensions-page-check = Procurar uma versão mais nova desta extensão
extensions-page-check-now = Verificar agora
extensions-page-check-checking = Verificando…
extensions-page-check-installed = O { -brand-short-name } instalou a versão { $version }
extensions-page-check-none = A versão { $version } é a mais nova
extensions-page-check-failed = O { -brand-short-name } não conseguiu verificar ou instalar uma atualização. Tente novamente mais tarde.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Autor
extensions-page-fact-version = Versão
extensions-page-fact-updated = Última atualização
extensions-page-fact-homepage = Página web

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Permissões
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Opcional
extensions-page-permissions-empty-title = Nenhuma permissão
extensions-page-permissions-empty-body = { $name } não pede nenhuma permissão.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Sites em que { $name } funciona
extensions-page-sites-every = Todos os sites
extensions-page-sites-except = Todos os sites, exceto estes
extensions-page-sites-only = Só estes sites
extensions-page-sites-private-note = Você não pode alterar estes sites em uma janela privativa.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Remover { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Um site em que { $name } funciona
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Um site em que { $name } não funciona
extensions-page-sites-add = Adicionar
extensions-page-sites-invalid = Digite um site, como wikipedia.org, ou cole um endereço.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Atalhos de teclado desta extensão
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Alterar
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Nenhum
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Novo atalho para { $command }
extensions-shortcut-placeholder = Pressione o novo atalho
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = O { -brand-short-name } usa { $shortcut }
extensions-shortcut-used-by-extension = { $name } usa { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Segure ⌘, ⌥ ou ⌃ enquanto pressiona a tecla
       *[other] Segure Ctrl ou Alt enquanto pressiona a tecla
    }
extensions-shortcut-invalid = O { -brand-short-name } não pode usar essa tecla em um atalho

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Trilha de navegação
# The round back button's tooltip and accessible name.
extensions-addons-back = Voltar às Configurações
# The link to Settings, beside the back button.
extensions-addons-crumb = Configurações
extensions-addons-source = O { -brand-short-name } usa o catálogo de extensões da Mozilla, então procurar ou instalar uma extensão abre addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } não está disponível neste Workspace
extensions-off-on-site = { $name } está desativada em { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } pode não funcionar como esperado no { -brand-short-name }. { $name } só vê as abas do Workspace atual.
extensions-compat-remove = Remover
extensions-compat-keep = Manter

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Seus outros dispositivos têm extensões que não estão neste dispositivo.
extensions-sync-notice-themes = Seus outros dispositivos têm temas que não estão neste dispositivo.
extensions-sync-notice-both = Seus outros dispositivos têm extensões e temas que não estão neste dispositivo.
extensions-sync-notice-show-extensions = Mostrar extensões
extensions-sync-notice-show-themes = Mostrar temas
extensions-sync-notice-off = Não mostrar novamente
extensions-sync-remove-title = Remover { $name }?
extensions-sync-remove-body-extension = Seus outros dispositivos mantêm a extensão, a menos que você remova a extensão de todos os dispositivos.
extensions-sync-remove-warning-extension = Remover a extensão de todos os dispositivos também exclui as configurações sincronizadas da extensão.
extensions-sync-remove-body-theme = Seus outros dispositivos mantêm o tema, a menos que você remova o tema de todos os dispositivos.
extensions-sync-remove-here = Remover deste dispositivo
extensions-sync-remove-everywhere = Remover de todos os dispositivos

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = Não foi possível instalar { $name }: você está offline.
extensions-password-manager-install-failed-download = Não foi possível instalar { $name }: o download falhou.
extensions-password-manager-try-again = Tentar novamente

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = No aplicativo, Arquivo › Importar (no Windows e no Linux, ⋯ › Importar), depois escolha o navegador de onde o arquivo veio.
extensions-password-manager-import-bitwarden = No cofre web, Ferramentas › Importar dados, depois escolha como formato o navegador de onde o arquivo veio.
extensions-password-manager-import-dashlane = No aplicativo web do Dashlane, Importar dados.
extensions-password-manager-import-icloud = No app Senhas, Arquivo › Importar Senhas de Arquivo…
extensions-password-manager-import-keepassxc = Banco de dados › Importar… › CSV, depois confira as colunas.
extensions-password-manager-import-lastpass = No cofre web, Opções avançadas › Importar, depois escolha o navegador de onde o arquivo veio.
extensions-password-manager-import-nordpass = Configurações › Importar itens, depois escolha o navegador de onde o arquivo veio.
extensions-password-manager-import-protonpass = Na extensão, Configurações › Importar, depois escolha o navegador de onde o arquivo veio.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Extensões instaladas
extensions-install-file = Instalar a partir de arquivo…
extensions-find-more = Encontrar mais extensões
extensions-other-heading = Nos seus outros dispositivos
extensions-other-note = O { -brand-short-name } só instala uma extensão ou um tema dos seus outros dispositivos quando você adiciona a extensão ou o tema neste dispositivo.
extensions-themes-heading = Temas
extensions-themes-find-more = Encontrar mais temas
