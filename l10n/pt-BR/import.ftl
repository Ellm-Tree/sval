# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Procurando outros navegadores…
import-none-found = Nenhum outro navegador encontrado neste dispositivo.
# The name of the list of browsers.
import-sources-label = Navegadores
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] { $count } navegador encontrado para importar.
       *[other] { $count } navegadores encontrados para importar.
    }
import-add-file = Importar um arquivo de favoritos…
# "Export" is a command in the other browser.
import-add-file-hint = Para conseguir um arquivo de favoritos, abra o gerenciador de favoritos do seu outro navegador e escolha Exportar.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Importar um arquivo de favoritos
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Exportação do Arc
import-could-not-read = Não foi possível ler { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspaces
import-term-workspaces-meaning = Grupos de abas, como um para o trabalho e outro para casa.
import-term-favorites = Favoritos
import-term-favorites-meaning = Links que você pode abrir de qualquer Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Arquivo de favoritos
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Ocultar detalhes de { $title }
import-row-show-details = Mostrar detalhes de { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Para importar de { $browser }, permita o { -brand-short-name } em Ajustes do Sistema › Privacidade e Segurança › Acesso Total ao Disco.
import-row-open-system-settings = Abrir os Ajustes do Sistema
import-row-unreadable-file = Não foi possível ler este arquivo.
import-row-unreadable-browser = Não foi possível ler este navegador.
import-row-quit-first = Não é possível ler { $browser } enquanto { $browser } está aberto. Saia de { $browser } e tente novamente.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } aba
       *[other] { $tabs } abas
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspaces
    }, { $tabs ->
        [one] { $tabs } aba
       *[other] { $tabs } abas
    }, { $bookmarks ->
        [one] { $bookmarks } favorito
       *[other] { $bookmarks } favoritos
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } aba
       *[other] { $tabs } abas
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Spaces
    }, { $tabs ->
        [one] { $tabs } aba
       *[other] { $tabs } abas
    }, { $bookmarks ->
        [one] { $bookmarks } favorito
       *[other] { $bookmarks } favoritos
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } favorito
       *[other] { $bookmarks } favoritos
    }
import-summary-nothing = Nada para importar
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } favorito. As abas abertas estão criptografadas.
       *[other] { $bookmarks } favoritos. As abas abertas estão criptografadas.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Não foi possível ler { $count } perfil.
       *[other] { $summary }. Não foi possível ler { $count } perfis.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Saia de { $browser } e tente novamente.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Não foi possível ler { $count } perfil. Saia de { $browser } e tente novamente.
       *[other] { $summary }. Não foi possível ler { $count } perfis. Saia de { $browser } e tente novamente.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = “{ $name }”
import-folded-no-workspace = Nenhum Workspace
import-folded-no-space = Nenhum Space
import-folded-workspaces = { $kept } de { $total } Workspaces
import-folded-spaces = { $kept } de { $total } Spaces
import-folded-bookmarks-favorites = Favoritos no menu Favoritos
import-folded-bookmarks-favorites-later = favoritos no menu Favoritos
import-folded-bookmarks-workspace = Favoritos em “{ $name }”
import-folded-bookmarks-workspace-later = favoritos em “{ $name }”
import-folded-no-bookmarks = Sem favoritos
import-folded-no-bookmarks-later = sem favoritos
import-folded-history = Histórico
import-folded-history-later = histórico
import-folded-no-history = Sem histórico
import-folded-no-history-later = sem histórico
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } guarda as abas abertas criptografadas, então essas abas não são importadas. Para trazer as abas abertas: em { $browser }, escolha “Adicionar todas as guias aos favoritos…” e depois importe essa pasta para um Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspaces
import-windows-title-spaces = Cada Space vira um Workspace
import-isolated-hint = Workspaces isolados têm logins próprios. Um site em um Workspace isolado não sabe que você está conectado ao mesmo site em outro Workspace.
# A switch on each Workspace's line.
import-isolated = Isolado
import-isolated-title = Isolado: os sites aqui não veem os logins de outros Workspaces
# The names of the field that holds a Workspace's name.
import-window-name-label = Nome do Workspace para o Workspace { $number } de { $source }
import-window-name-label-space = Nome do Workspace para o Space { $number } de { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Importar { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = Janela { $number } de { $browser }
import-workspace-default-name = Workspace { $number } de { $browser }
import-window-tabs =
    { $count ->
        [one] { $count } aba
       *[other] { $count } abas
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } aba
       *[other] { $count } abas
    }, { $groups ->
        [one] { $groups } grupo
       *[other] { $groups } grupos
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } aba
       *[other] { $count } abas
    }, { $groups ->
        [one] { $groups } pasta
       *[other] { $groups } pastas
    }
import-history = Importar também o histórico de { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Arquivar abas que você não usou, como { $browser } fazia
# The name of the list of times beside import-archive.
import-archive-after = Arquivar abas sem uso há

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Grupos
import-preview-folders = Pastas
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } aba
       *[other] { $path } · { $count } abas
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Fora de grupos · { $count }
import-preview-loose-folder = Fora de pastas · { $count }
import-preview-pick-group = Escolha um grupo para ver as abas do grupo.
import-preview-pick-folder = Escolha uma pasta para ver as abas da pasta.
# Ends a list that shows only its first few tabs.
import-preview-more = e mais { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Escolha como importar { $count } favorito de { $browser }:
       *[other] Escolha como importar os { $count } favoritos de { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Escolha como importar { $count } favorito do arquivo:
       *[other] Escolha como importar os { $count } favoritos do arquivo:
    }
import-bookmarks-favorites = No menu Favoritos
import-bookmarks-workspace = Em um Workspace
import-bookmarks-none = Não importar
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Nome do Workspace para os favoritos de { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Favoritos de { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Nenhuma senha salva para mover
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } não tem senhas salvas.
       *[other] { $noneNames } não têm senhas salvas.
    }
import-logins-title = Passe suas senhas para o seu gerenciador de senhas
import-logins-sub = O { -brand-short-name } não importa senhas.
import-logins-sub-have =
    O { -brand-short-name } não importa senhas. { $count ->
        [one] { $names } tem senhas salvas.
       *[other] { $names } têm senhas salvas.
    }
import-logins-sub-none =
    O { -brand-short-name } não importa senhas. { $noneCount ->
        [one] { $noneNames } não tem senhas salvas.
       *[other] { $noneNames } não têm senhas salvas.
    }
import-logins-sub-have-none =
    O { -brand-short-name } não importa senhas. { $count ->
        [one] { $names } tem senhas salvas.
       *[other] { $names } têm senhas salvas.
    } { $noneCount ->
        [one] { $noneNames } não tem senhas salvas.
       *[other] { $noneNames } não têm senhas salvas.
    }
import-logins-hide-steps = Ocultar etapas
import-logins-show-steps = Mostrar etapas
import-logins-step-export = Exporte suas senhas de { $names }
import-logins-step-import-into = Importe o arquivo em { $manager }
import-logins-step-import = Importe o arquivo no gerenciador de senhas que você usa.
import-logins-step-delete = Exclua o arquivo exportado. Qualquer pessoa que abra o arquivo pode ler suas senhas.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } e { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Senhas e preenchimento automático › Gerenciador de senhas do Google › Configurações › Exportar senhas
import-export-steps-edge = ⋯ › Senhas › ⋯ › Exportar senhas
import-export-steps-brave = Abra brave://password-manager/settings e depois Exportar senhas
import-export-steps-vivaldi = Abra vivaldi://password-manager/settings e depois Exportar senhas
import-export-steps-arc = Abra arc://password-manager/settings e depois Exportar senhas
import-export-steps-dia = Abra chrome://password-manager/settings e depois Exportar senhas
import-export-steps-safari = No app Senhas, Arquivo › Exportar Todas as Senhas para Arquivo…
import-export-steps-firefox = ☰ › Senhas, depois ⋯ › Exportar senhas…
import-export-steps-zen = Abra about:logins, depois ⋯ › Exportar senhas…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , importando
import-progress-done = , importado
import-progress-failed = , falhou
# Buttons at the foot of the import.
import-start-browsing = Começar a navegar
import-close = Fechar
import-cancel = Cancelar
# The button that starts the import.
import-confirm = Importar
import-done = Pronto
# The dialog's title.
import-title = Importar de outro navegador
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Navegadores
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Progresso da importação
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Boas-vindas ao { -brand-short-name }! Como homenagem ao Arc, seu cartão do Arc veio com você, com cada ano que você passou lá. Esperamos que o { -brand-short-name } torne a web tão agradável quanto o Arc tornava.
import-report-nothing = Nada de novo para importar.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace importado para o { -brand-short-name }.
       *[other] { $workspaces } Workspaces importados para o { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } favorito importado para o { -brand-short-name }.
       *[other] { $favorites } favoritos importados para o { -brand-short-name }.
    }
import-report-history = Seu histórico de navegação foi importado para o { -brand-short-name }.
import-report-workspaces-favorites =
    O { -brand-short-name } importou { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    } e { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    }.
import-report-workspaces-history =
    { $workspaces ->
        [one] O { -brand-short-name } importou { $workspaces } Workspace e seu histórico de navegação.
       *[other] O { -brand-short-name } importou { $workspaces } Workspaces e seu histórico de navegação.
    }
import-report-favorites-history =
    { $favorites ->
        [one] O { -brand-short-name } importou { $favorites } favorito e seu histórico de navegação.
       *[other] O { -brand-short-name } importou { $favorites } favoritos e seu histórico de navegação.
    }
import-report-all =
    O { -brand-short-name } importou { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $favorites ->
        [one] { $favorites } favorito
       *[other] { $favorites } favoritos
    } e seu histórico de navegação.
import-failed-history = Não foi possível importar o histórico de { $browser }.
import-failed-open = Não foi possível abrir os dados de { $browser }. Exporte seus favoritos de { $browser } como um arquivo HTML e importe esse arquivo.
import-failed-read = Não foi possível ler os dados de { $browser }. Exporte seus favoritos de { $browser } como um arquivo HTML e importe esse arquivo.
import-try-again = Tentar novamente
import-bookmarks-file = Importar arquivo de favoritos…
import-send-report = Enviar relatório…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Menu de favoritos
import-folder-other-bookmarks = Outros favoritos
