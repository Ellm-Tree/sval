# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Espaço
keys-name-menu = Tecla Menu
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Mostrar ou ocultar Workspaces
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-clique
       *[other] { $held }clique
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Remover deste site…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Vermelho
color-name-orange = Laranja
color-name-yellow = Amarelo
color-name-green = Verde
color-name-cyan = Ciano
color-name-blue = Azul
color-name-purple = Roxo
color-name-pink = Rosa
color-name-gray = Cinza
color-name-black = Preto
color-name-custom = Cor personalizada

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = vermelho
color-in-sentence-orange = laranja
color-in-sentence-yellow = amarelo
color-in-sentence-green = verde
color-in-sentence-cyan = ciano
color-in-sentence-blue = azul
color-in-sentence-purple = roxo
color-in-sentence-pink = rosa
color-in-sentence-gray = cinza
color-in-sentence-black = preto
color-in-sentence-custom = cor personalizada

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Padrão
emoji-tone-default-label = Tom de pele padrão
emoji-tone-light = Claro
emoji-tone-light-label = Tom de pele claro
emoji-tone-medium-light = Médio-claro
emoji-tone-medium-light-label = Tom de pele médio-claro
emoji-tone-medium = Médio
emoji-tone-medium-label = Tom de pele médio
emoji-tone-medium-dark = Médio-escuro
emoji-tone-medium-dark-label = Tom de pele médio-escuro
emoji-tone-dark = Escuro
emoji-tone-dark-label = Tom de pele escuro

## The emoji picker's groups, as headings

emoji-group-smileys = Carinhas e emoções
emoji-group-people = Pessoas e corpo
emoji-group-animals = Animais e natureza
emoji-group-food = Comidas e bebidas
emoji-group-travel = Viagens e lugares
emoji-group-activities = Atividades
emoji-group-objects = Objetos
emoji-group-symbols = Símbolos
emoji-group-flags = Bandeiras

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Pesquisar emoji
    .aria-label = Pesquisar emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Tom de pele
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Nenhum emoji encontrado.
# The button that removes the chosen emoji.
emoji-remove = Sem emoji
emoji-cancel = Cancelar

## The dialog that picks one item of a long list

list-picker-cancel = Cancelar

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = O { -brand-short-name } não consegue salvar suas alterações
critical-save-warning = O { -brand-short-name } não vai manter as alterações que você fizer.
critical-save-try-again = Tentar novamente
critical-open-title = O { -brand-short-name } não consegue abrir seus Workspaces
critical-open-restart = Reiniciar
critical-open-restore = Restaurar de um backup…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = O { -brand-short-name } não conseguiu restaurar os dados de sincronização de antes da atualização
critical-restore-before-update-body = O { -brand-short-name } continua sincronizando com seus dados de depois da atualização.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Gravar desempenho
profiler-save = Salvar gravação de desempenho

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Copiar endereço
launcher-copies-label = Copiar
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Mostrar endereço
search-flip-show-search = Mostrar pesquisa
# The button beside a page's address that opens the site's protections.
page-address-privacy = Privacidade e segurança

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Seu Cartão do { -brand-short-name }

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, primeiro dia
card-label-years = { $years ->
    [one] { $name }, { $years } ano
   *[other] { $name }, { $years } anos
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, { $years } ano no Arc
   *[other] { $name }, { $years } anos no Arc
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } ano, { $arcYears } deles no Arc
   *[other] { $name }, { $years } anos, { $arcYears } deles no Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Parte do histórico deste site pode continuar nos seus outros dispositivos.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } foi para a posição { $position } de { $count }
# The same, for a row with no name.
elements-list-item-moved = O item foi para a posição { $position } de { $count }
# The tooltip of a row's grip.
elements-list-grip = Arraste para mover, ou use Tab até esta alça e pressione a seta para cima ou para baixo
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Escolha uma destas opções.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Limpar pesquisa

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Voltar para { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Movido para a posição { $position } de { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Nova aba
home-private-title = Nova aba privativa
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, janela privativa
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Pesquisar
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Ir
# The name of the row of pins.
home-favorites-row =
    .aria-label = Pins
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Os pins deste Workspace aparecem aqui.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Abrir tudo
home-favorites-folder-empty = Esta pasta está vazia.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Mostrar pins
home-private-note = Janela privativa. O { -brand-short-name } não guarda histórico e não memoriza nem sincroniza nenhuma aba desta janela. Os cookies e dados de sites duram até você fechar a janela privativa.
