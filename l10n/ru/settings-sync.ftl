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
        [macosx] Показать в Finder
        [win] Показать в Проводнике
       *[other] Показать в «Файлах»
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Остановить синхронизацию
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Выберите папку синхронизации
settings-sync-folder-not-changed = { -brand-short-name } не смог сменить папку синхронизации.
settings-sync-folder-not-opened = { -brand-short-name } не смог открыть папку.
settings-sync-sync-failed = { -brand-short-name } не смог выполнить синхронизацию.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = У этого устройства новый ключ синхронизации. Добавьте заново каждое из остальных устройств.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Добавить устройство…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } не смог войти в { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } не смог сохранить данные для входа в { $service }, поэтому папка синхронизации не изменилась.
settings-sync-password-not-saved = { -brand-short-name } не смог сохранить пароль, поэтому папка синхронизации не изменилась.
settings-sync-connect-nextcloud-title = Подключение к Nextcloud
settings-sync-connect-webdav-title = Подключение к серверу WebDAV
settings-sync-connecting = Подключение к { $where }…
settings-sync-browser-title-server = Выберите папку на { $host }
settings-sync-browser-title-cloud = Выберите папку в { $service }
settings-sync-browser-loading = Загрузка…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Настройка вашего хранилища { $service }…
settings-sync-browser-empty = Нет папок
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Папок пока нет. { -brand-short-name } видит в вашем Google Drive только те папки, которые создал сам.
settings-sync-browser-creating = Создание папки «{ $name }»…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Восстановление из резервной копии
settings-sync-restore-body = Вставьте резервный ключ. { -brand-short-name } сверит резервный ключ с папкой { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Резервный ключ
settings-sync-restore-invalid = Резервный ключ состоит из 52 букв и цифр.
settings-sync-restore-confirm = Восстановить
settings-sync-restore-checking = Проверка резервного ключа…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Восстановить данные, сохранённые до обновления?
settings-sync-restore-update-body = { -brand-short-name } перезапустится с данными синхронизации, которые были на этом устройстве до обновления. Изменения, сделанные на этом устройстве после обновления, включая закрытые вкладки, будут потеряны, если эти изменения не успело синхронизировать другое устройство с этим обновлением.
settings-sync-restore-update-confirm = Восстановить и перезапустить
settings-sync-restore-update-no-restart-title = { -brand-short-name } сейчас не может перезапуститься
settings-sync-restore-update-no-restart-body = Ваши данные синхронизации, сохранённые до обновления, не восстановлены.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Синхронизация: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Только на этом устройстве

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Ваши Workspace могут синхронизироваться с другими вашими устройствами напрямую, и тогда изменения доходят за несколько секунд — в одной сети или в частной сети, такой как Tailscale. { -brand-short-name } при этом продолжает синхронизацию и через папку синхронизации.
settings-sync-crosslink-switch = Включить Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync нужно включить на каждом устройстве.
settings-sync-places-switch = Продолжать с того же места
settings-sync-places-switch-description = Когда вы переходите на вкладку, которую продолжали читать на другом устройстве, страница прокручивается туда, где вы остановились.
settings-sync-devices-heading = Ваши устройства
settings-sync-devices-description = Эти устройства синхронизируют ваши Workspace. Имя, которое вы введёте для этого устройства, видно на других ваших устройствах.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Имя этого устройства
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Это устройство
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Подключено напрямую
settings-sync-devices-none = С этим устройством пока не синхронизируется ни одно другое устройство.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Это устройство

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } покажет код, который нужно ввести на новом устройстве. Оба устройства должны синхронизироваться с папкой { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = На новом устройстве перейдите в «Настройки» › «Синхронизация и устройства», выберите «Ввести код…» и введите этот код.
settings-sync-offer-making = Создание кода…
settings-sync-offer-ready = Код действует один час.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Истекает через { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Срок действия кода истёк. Чтобы получить новый код, снова выберите «Добавить устройство…».
settings-sync-offer-used = Новое устройство использовало код.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Скопировано
settings-sync-offer-not-copied = { -brand-short-name } не смог скопировать код. Код выделен.
settings-sync-offer-not-withdrawn = { -brand-short-name } не смог отменить код. Срок действия кода истечёт в течение часа.
settings-sync-offer-folder-gone = { -brand-short-name } не может найти папку синхронизации.
settings-sync-offer-folder-unreachable = { -brand-short-name } не может получить доступ к папке синхронизации.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Ввод кода
settings-sync-claim-body = На устройстве, которое сейчас синхронизируется с этим местом, перейдите в «Настройки» › «Синхронизация и устройства» › «Добавить устройство». Оба устройства должны синхронизироваться с папкой { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Код
settings-sync-claim-invalid = Код состоит из 12 букв и цифр, например K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Ввести код
settings-sync-claim-looking = Поиск кода…
settings-sync-claim-joining = Подключение…
settings-sync-claim-no-match = Код не подошёл. Проверьте код или получите новый.
settings-sync-claim-unreadable = { -brand-short-name } не может прочитать папку синхронизации.
settings-sync-claim-folder-gone = { -brand-short-name } не может найти папку { $folder }. Если папка { $folder } находится на диске, подключите этот диск.
settings-sync-claim-folder-unreachable = { -brand-short-name } не может получить доступ к папке { $folder }. { -brand-short-name } продолжит искать код, пока папка { $folder } не станет доступна.
settings-sync-claim-waiting = { -brand-short-name } пока не нашёл код в папке { $folder }. Код может дойти до папки { $folder } через несколько минут.
settings-sync-claim-found-key = { -brand-short-name } нашёл ваш ключ синхронизации в папке синхронизации.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Синхронизируйте быстрее с Crosslink Sync
settings-sync-direct-offer-body = Ваши Workspace могут синхронизироваться напрямую с другими вашими устройствами в той же сети, и тогда изменения доходят за несколько секунд. Соединение защищено и зашифровано.
settings-sync-direct-offer-turn-on = Включить
settings-sync-direct-offer-not-now = Не сейчас

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Прокручено туда, где вы остановились на устройстве «{ $device }»
       *[near] Прокручено примерно туда, где вы остановились на устройстве «{ $device }»
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Прокручено туда, где вы остановились на другом устройстве
       *[near] Прокручено примерно туда, где вы остановились на другом устройстве
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Вернуться

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Вы перенесли { -brand-short-name } на это устройство?
settings-sync-moved-body = В последний раз { -brand-short-name } использовался на другом устройстве. Если вы перенесли { -brand-short-name } на это устройство, { -brand-short-name } продолжит синхронизацию как то устройство, с которого вы его перенесли. Если вы будете пользоваться обоими устройствами, { -brand-short-name } будет синхронизировать это устройство как новое.
settings-sync-moved-same-device = То же устройство
settings-sync-moved-new-device = Новое устройство

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Доступ агентов через Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Синхронизация
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Папка на этом устройстве…
settings-sync-choose-smb = Папка на сервере SMB…
settings-sync-choose-webdav = Папка на сервере WebDAV…
settings-sync-choose-nextcloud = Папка в Nextcloud…
settings-sync-choose-dropbox = Папка в Dropbox…
settings-sync-choose-onedrive = Папка в OneDrive…
settings-sync-choose-googledrive = Папка в Google Drive…
settings-sync-folder-label = Папка синхронизации
settings-sync-folder-change = Изменить…
settings-sync-backup-missing = Вы не сохранили резервную копию ключа синхронизации.
settings-sync-backup-save = Сохранить резервную копию…
# The title of the dialog that lists the places.
settings-sync-location-title = Через что { -brand-short-name } должен синхронизировать?
settings-sync-location-cancel = Отмена

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Выберите папку
settings-sync-browser-new-folder = Новая папка…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Имя папки
settings-sync-browser-create = Создать
settings-sync-browser-retry = Попробовать снова
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Назад
settings-sync-browser-cancel = Отмена
settings-sync-browser-use = Использовать эту папку

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Подключение к серверу SMB
settings-sync-server-host = Адрес сервера
settings-sync-server-share = Общая папка
settings-sync-server-user = Имя пользователя
settings-sync-server-password = Пароль
settings-sync-server-cancel = Отмена
settings-sync-server-connect = Подключиться

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Ваши данные синхронизации перенесены в новую систему
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 синхронизирует ваши Workspace по-новому и при обновлении перенёс ваши данные синхронизации в новую систему. Если что-то выглядит не так, выберите «Справка» › «Отправить отзыв…» и расскажите нам. Если синхронизация перестала работать, можно восстановить данные синхронизации, которые были на этом устройстве до обновления.
settings-sync-before-update-restore = Восстановить данные, сохранённые до обновления…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Ваши устройства
settings-sync-offer-open = Добавить устройство…
settings-sync-offer-heading = Добавление устройства
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Одноразовый код
settings-sync-offer-copy = Копировать
settings-sync-offer-wait = Код может дойти до нового устройства через несколько минут. Не закрывайте «Настройки», пока новое устройство не начнёт синхронизацию.
settings-sync-offer-warning = Любой, у кого есть код и папка синхронизации, может читать и менять ваши Workspace.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Отменить код

## The Sync key card

settings-sync-key-heading = Ключ синхронизации
settings-sync-key-start-over = Начать заново с новым ключом синхронизации…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = На этом устройстве нет связки ключей. { -brand-short-name } хранит ключ синхронизации в профиле { -brand-short-name }.
