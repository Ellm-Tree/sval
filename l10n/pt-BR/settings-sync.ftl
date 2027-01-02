# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Mostrar no Finder
        [win] Mostrar no Explorador de Arquivos
       *[other] Mostrar em Arquivos
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Parar de sincronizar
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Escolher uma pasta de sincronização
settings-sync-folder-not-changed = O { -brand-short-name } não conseguiu alterar a pasta de sincronização.
settings-sync-folder-not-opened = O { -brand-short-name } não conseguiu abrir a pasta.
settings-sync-sync-failed = O { -brand-short-name } não conseguiu sincronizar.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Este dispositivo tem uma nova chave de sincronização. Adicione novamente cada um dos outros dispositivos.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Adicionar um dispositivo…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = O { -brand-short-name } não conseguiu entrar em { $service }.
settings-sync-sign-in-not-saved = O { -brand-short-name } não conseguiu salvar o login de { $service }, então a pasta de sincronização não mudou.
settings-sync-password-not-saved = O { -brand-short-name } não conseguiu salvar a senha, então a pasta de sincronização não mudou.
settings-sync-connect-nextcloud-title = Conectar ao Nextcloud
settings-sync-connect-webdav-title = Conectar a um servidor WebDAV
settings-sync-connecting = Conectando a { $where }…
settings-sync-browser-title-server = Escolha uma pasta em { $host }
settings-sync-browser-title-cloud = Escolha uma pasta em { $service }
settings-sync-browser-loading = Carregando…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Preparando sua conta em { $service }…
settings-sync-browser-empty = Nenhuma pasta
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Ainda não há pastas. O { -brand-short-name } só consegue ver as pastas que o próprio { -brand-short-name } cria no seu Google Drive.
settings-sync-browser-creating = Criando “{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Restaurar de um backup
settings-sync-restore-body = Cole a chave de backup. O { -brand-short-name } confere a chave de backup com { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Chave de backup
settings-sync-restore-invalid = Uma chave de backup tem 52 letras e números.
settings-sync-restore-confirm = Restaurar
settings-sync-restore-checking = Conferindo a chave de backup…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Restaurar os dados de antes da atualização?
settings-sync-restore-update-body = O { -brand-short-name } reinicia com os dados de sincronização que este dispositivo tinha antes da atualização. As alterações que você fez neste dispositivo desde a atualização, inclusive abas fechadas, são perdidas, a menos que outro dispositivo com esta atualização tenha sincronizado as alterações.
settings-sync-restore-update-confirm = Restaurar e reiniciar
settings-sync-restore-update-no-restart-title = O { -brand-short-name } não pode reiniciar agora
settings-sync-restore-update-no-restart-body = Seus dados de sincronização de antes da atualização não foram restaurados.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Sincronização: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Só neste dispositivo

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Seus Workspaces podem sincronizar diretamente com seus outros dispositivos, e assim as alterações chegam em poucos segundos na mesma rede ou em uma rede privada como o Tailscale. O { -brand-short-name } continua sincronizando também pela pasta de sincronização.
settings-sync-crosslink-switch = Ativar o Crosslink Sync
settings-sync-crosslink-switch-description = O Crosslink Sync precisa estar ativado em cada dispositivo.
settings-sync-places-switch = Continuar de onde você parou
settings-sync-places-switch-description = Quando você vai para uma aba que continuou lendo em outro dispositivo, a página rola até onde você parou.
settings-sync-devices-heading = Seus dispositivos
settings-sync-devices-description = Estes dispositivos estão sincronizando seus Workspaces. Seus outros dispositivos mostram o nome que você digitar para este dispositivo.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Nome deste dispositivo
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Este dispositivo
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Conectado diretamente
settings-sync-devices-none = Nenhum outro dispositivo está sincronizando com este dispositivo ainda.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Este dispositivo

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = O { -brand-short-name } mostra um código para digitar no novo dispositivo. Os dois dispositivos precisam sincronizar com { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = No novo dispositivo, vá em Configurações › Sincronização e dispositivos, escolha Digitar código… e digite este código.
settings-sync-offer-making = Criando o código…
settings-sync-offer-ready = O código vale por uma hora.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Expira em { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = O código expirou. Para um novo código, selecione Adicionar um dispositivo… outra vez.
settings-sync-offer-used = O novo dispositivo usou o código.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Copiado
settings-sync-offer-not-copied = O { -brand-short-name } não conseguiu copiar o código. O código está selecionado.
settings-sync-offer-not-withdrawn = O { -brand-short-name } não conseguiu cancelar o código. O código expira dentro de uma hora.
settings-sync-offer-folder-gone = O { -brand-short-name } não encontra a pasta de sincronização.
settings-sync-offer-folder-unreachable = O { -brand-short-name } não consegue acessar a pasta de sincronização.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Digitar código
settings-sync-claim-body = Em um dispositivo que esteja sincronizando com este local, vá em Configurações › Sincronização e dispositivos › Adicionar um dispositivo. Os dois dispositivos precisam sincronizar com { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Código
settings-sync-claim-invalid = Um código tem 12 letras e números, como K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Digitar código
settings-sync-claim-looking = Procurando o código…
settings-sync-claim-joining = Entrando…
settings-sync-claim-no-match = O código não funcionou. Confira o código ou obtenha um novo código.
settings-sync-claim-unreadable = O { -brand-short-name } não consegue ler a pasta de sincronização.
settings-sync-claim-folder-gone = O { -brand-short-name } não encontra { $folder }. Se { $folder } fica em uma unidade externa, conecte a unidade.
settings-sync-claim-folder-unreachable = O { -brand-short-name } não consegue acessar { $folder }. O { -brand-short-name } continua procurando o código até que { $folder } esteja acessível.
settings-sync-claim-waiting = O { -brand-short-name } ainda não encontrou o código em { $folder }. O código pode levar alguns minutos para chegar a { $folder }.
settings-sync-claim-found-key = O { -brand-short-name } encontrou sua chave de sincronização na pasta de sincronização.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Sincronize mais rápido com o Crosslink Sync
settings-sync-direct-offer-body = Seus Workspaces podem sincronizar diretamente com seus outros dispositivos na mesma rede, e assim as alterações chegam em poucos segundos. A conexão é segura e criptografada.
settings-sync-direct-offer-turn-on = Ativar
settings-sync-direct-offer-not-now = Agora não

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Rolou até onde você parou em { $device }
       *[near] Rolou até perto de onde você parou em { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Rolou até onde você parou no seu outro dispositivo
       *[near] Rolou até perto de onde você parou no seu outro dispositivo
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Voltar

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Você moveu o { -brand-short-name } para este dispositivo?
settings-sync-moved-body = O { -brand-short-name } foi usado pela última vez em outro dispositivo. Se você moveu o { -brand-short-name } para este dispositivo, o { -brand-short-name } continua sincronizando como o dispositivo de onde você veio. Se você vai continuar usando os dois dispositivos, o { -brand-short-name } sincroniza este dispositivo como um novo dispositivo.
settings-sync-moved-same-device = Mesmo dispositivo
settings-sync-moved-new-device = Novo dispositivo

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Acesso de agentes pelo Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Sincronização
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Uma pasta neste dispositivo…
settings-sync-choose-smb = Uma pasta em um servidor SMB…
settings-sync-choose-webdav = Uma pasta em um servidor WebDAV…
settings-sync-choose-nextcloud = Uma pasta no Nextcloud…
settings-sync-choose-dropbox = Uma pasta no Dropbox…
settings-sync-choose-onedrive = Uma pasta no OneDrive…
settings-sync-choose-googledrive = Uma pasta no Google Drive…
settings-sync-folder-label = Pasta de sincronização
settings-sync-folder-change = Alterar…
settings-sync-backup-missing = Você ainda não salvou um backup da sua chave de sincronização.
settings-sync-backup-save = Salvar um backup…
# The title of the dialog that lists the places.
settings-sync-location-title = Por onde o { -brand-short-name } deve sincronizar?
settings-sync-location-cancel = Cancelar

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Escolha uma pasta
settings-sync-browser-new-folder = Nova pasta…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Nome da pasta
settings-sync-browser-create = Criar
settings-sync-browser-retry = Tentar novamente
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Voltar
settings-sync-browser-cancel = Cancelar
settings-sync-browser-use = Usar esta pasta

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Conectar a um servidor SMB
settings-sync-server-host = Endereço do servidor
settings-sync-server-share = Compartilhamento
settings-sync-server-user = Nome de usuário
settings-sync-server-password = Senha
settings-sync-server-cancel = Cancelar
settings-sync-server-connect = Conectar

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Seus dados de sincronização passaram para um novo sistema
settings-sync-before-update-note = O { -brand-short-name } 0.1.0-rc.15 sincroniza seus Workspaces de um jeito novo e passou seus dados de sincronização para o novo sistema quando você atualizou. Se algo parecer errado, escolha Ajuda › Enviar opinião… e conte para nós. Se a sincronização parou de funcionar, você pode restaurar os dados de sincronização que este dispositivo tinha antes de você atualizar.
settings-sync-before-update-restore = Restaurar os dados de antes da atualização…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Seus dispositivos
settings-sync-offer-open = Adicionar um dispositivo…
settings-sync-offer-heading = Adicionar um dispositivo
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Código de uso único
settings-sync-offer-copy = Copiar
settings-sync-offer-wait = O código pode levar alguns minutos para chegar ao novo dispositivo. Mantenha as Configurações abertas até que o novo dispositivo esteja sincronizando.
settings-sync-offer-warning = Qualquer pessoa com o código e a pasta de sincronização pode ler e alterar seus Workspaces.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Cancelar código

## The Sync key card

settings-sync-key-heading = Chave de sincronização
settings-sync-key-start-over = Recomeçar com uma nova chave de sincronização…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Este dispositivo não tem chaveiro. O { -brand-short-name } guarda a chave de sincronização no perfil do { -brand-short-name }.
