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
        [macosx] Показати у Finder
        [win] Показати у Файловому провіднику
       *[other] Показати у Файлах
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Припинити синхронізацію
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Виберіть теку синхронізації
settings-sync-folder-not-changed = { -brand-short-name } не зміг змінити теку синхронізації.
settings-sync-folder-not-opened = { -brand-short-name } не зміг відкрити теку.
settings-sync-sync-failed = { -brand-short-name } не зміг синхронізувати.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Цей пристрій має новий ключ синхронізації. Додайте кожен інший пристрій заново.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Додати пристрій…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } не зміг увійти до { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } не зміг зберегти вхід до { $service }, тому теку синхронізації не змінено.
settings-sync-password-not-saved = { -brand-short-name } не зміг зберегти пароль, тому теку синхронізації не змінено.
settings-sync-connect-nextcloud-title = Під'єднатися до Nextcloud
settings-sync-connect-webdav-title = Під'єднатися до сервера WebDAV
settings-sync-connecting = Під'єднання до { $where }…
settings-sync-browser-title-server = Виберіть теку на { $host }
settings-sync-browser-title-cloud = Виберіть теку в { $service }
settings-sync-browser-loading = Завантаження…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Налаштування вашого сховища { $service }…
settings-sync-browser-empty = Тек немає
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Тек ще немає. { -brand-short-name } бачить лише ті теки, які сам створює на вашому Google Drive.
settings-sync-browser-creating = Створення теки “{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Відновити з резервної копії
settings-sync-restore-body = Вставте резервний ключ. { -brand-short-name } звірить резервний ключ із текою { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Резервний ключ
settings-sync-restore-invalid = Резервний ключ складається з 52 літер і цифр.
settings-sync-restore-confirm = Відновити
settings-sync-restore-checking = Перевірка резервного ключа…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Відновити дані, що були до оновлення?
settings-sync-restore-update-body = { -brand-short-name } перезапуститься з даними синхронізації, які цей пристрій мав до оновлення. Зміни, які ви внесли на цьому пристрої після оновлення, зокрема закриті вкладки, буде втрачено, якщо їх не синхронізував інший пристрій із цим оновленням.
settings-sync-restore-update-confirm = Відновити й перезапустити
settings-sync-restore-update-no-restart-title = { -brand-short-name } зараз не може перезапуститися
settings-sync-restore-update-no-restart-body = Ваші дані синхронізації, що були до оновлення, не відновлено.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Синхронізація: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Лише на цьому пристрої

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Ваші Workspace можуть синхронізуватися безпосередньо з вашими іншими пристроями, тож зміни надходять за кілька секунд у тій самій мережі або в приватній мережі на зразок Tailscale. Через теку синхронізації { -brand-short-name } теж і далі синхронізує.
settings-sync-crosslink-switch = Увімкнути Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync потрібно увімкнути на кожному пристрої.
settings-sync-places-switch = Продовжувати з того місця, де ви зупинилися
settings-sync-places-switch-description = Коли ви переходите до вкладки, яку читали на іншому пристрої, сторінка прокручується до місця, де ви зупинилися.
settings-sync-devices-heading = Ваші пристрої
settings-sync-devices-description = Ці пристрої синхронізують ваші Workspace. Назву, яку ви введете для цього пристрою, показують ваші інші пристрої.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Назва цього пристрою
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Цей пристрій
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Під'єднано безпосередньо
settings-sync-devices-none = Із цим пристроєм ще не синхронізується жоден інший пристрій.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Цей пристрій

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } покаже код, який треба ввести на новому пристрої. Обидва пристрої мають синхронізуватися з текою { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = На новому пристрої перейдіть у Налаштування › Синхронізація і пристрої, виберіть “Ввести код…” і введіть цей код.
settings-sync-offer-making = Створення коду…
settings-sync-offer-ready = Код діє одну годину.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Діє ще { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Термін дії коду минув. Щоб отримати новий код, знову виберіть “Додати пристрій…”.
settings-sync-offer-used = Новий пристрій використав код.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Скопійовано
settings-sync-offer-not-copied = { -brand-short-name } не зміг скопіювати код. Код виділено.
settings-sync-offer-not-withdrawn = { -brand-short-name } не зміг скасувати код. Термін дії коду мине протягом години.
settings-sync-offer-folder-gone = { -brand-short-name } не може знайти теку синхронізації.
settings-sync-offer-folder-unreachable = { -brand-short-name } не може дістатися до теки синхронізації.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Ввести код
settings-sync-claim-body = На пристрої, який зараз синхронізується з цим розташуванням, перейдіть у Налаштування › Синхронізація і пристрої › Додати пристрій. Обидва пристрої мають синхронізуватися з текою { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Код
settings-sync-claim-invalid = Код складається з 12 літер і цифр, наприклад K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Ввести код
settings-sync-claim-looking = Пошук коду…
settings-sync-claim-joining = Приєднання…
settings-sync-claim-no-match = Код не спрацював. Перевірте код або отримайте новий.
settings-sync-claim-unreadable = { -brand-short-name } не може прочитати теку синхронізації.
settings-sync-claim-folder-gone = { -brand-short-name } не може знайти теку { $folder }. Якщо тека { $folder } розташована на диску, під'єднайте диск.
settings-sync-claim-folder-unreachable = { -brand-short-name } не може дістатися до теки { $folder }. { -brand-short-name } шукатиме код, доки тека { $folder } не стане доступною.
settings-sync-claim-waiting = { -brand-short-name } ще не знайшов коду в теці { $folder }. Код може потрапити до теки { $folder } за кілька хвилин.
settings-sync-claim-found-key = { -brand-short-name } знайшов ваш ключ синхронізації в теці синхронізації.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Синхронізуйте швидше з Crosslink Sync
settings-sync-direct-offer-body = Ваші Workspace можуть синхронізуватися безпосередньо з вашими іншими пристроями в тій самій мережі, тож зміни надходять за кілька секунд. З'єднання захищене і зашифроване.
settings-sync-direct-offer-turn-on = Увімкнути
settings-sync-direct-offer-not-now = Не зараз

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Прокручено до місця, де ви зупинилися на пристрої “{ $device }”
       *[near] Прокручено майже до місця, де ви зупинилися на пристрої “{ $device }”
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Прокручено до місця, де ви зупинилися на іншому пристрої
       *[near] Прокручено майже до місця, де ви зупинилися на іншому пристрої
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Повернутися

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Ви перенесли { -brand-short-name } на цей пристрій?
settings-sync-moved-body = Востаннє { -brand-short-name } використовувався на іншому пристрої. Якщо ви перенесли { -brand-short-name } на цей пристрій, { -brand-short-name } і далі синхронізуватиме як той пристрій, з якого ви його перенесли. Якщо ви й надалі користуватиметеся обома пристроями, { -brand-short-name } синхронізуватиме цей пристрій як новий.
settings-sync-moved-same-device = Той самий пристрій
settings-sync-moved-new-device = Новий пристрій

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Доступ агентів через Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Синхронізація
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Тека на цьому пристрої…
settings-sync-choose-smb = Тека на сервері SMB…
settings-sync-choose-webdav = Тека на сервері WebDAV…
settings-sync-choose-nextcloud = Тека в Nextcloud…
settings-sync-choose-dropbox = Тека в Dropbox…
settings-sync-choose-onedrive = Тека в OneDrive…
settings-sync-choose-googledrive = Тека в Google Drive…
settings-sync-folder-label = Тека синхронізації
settings-sync-folder-change = Змінити…
settings-sync-backup-missing = Ви ще не зберегли резервну копію ключа синхронізації.
settings-sync-backup-save = Зберегти резервну копію…
# The title of the dialog that lists the places.
settings-sync-location-title = Де { -brand-short-name } має синхронізувати?
settings-sync-location-cancel = Скасувати

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Виберіть теку
settings-sync-browser-new-folder = Нова тека…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Назва теки
settings-sync-browser-create = Створити
settings-sync-browser-retry = Повторити спробу
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Назад
settings-sync-browser-cancel = Скасувати
settings-sync-browser-use = Використати цю теку

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Під'єднатися до сервера SMB
settings-sync-server-host = Адреса сервера
settings-sync-server-share = Спільна тека
settings-sync-server-user = Ім'я користувача
settings-sync-server-password = Пароль
settings-sync-server-cancel = Скасувати
settings-sync-server-connect = Під'єднатися

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Ваші дані синхронізації перенесено на нову систему
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 синхронізує ваші Workspace по-новому і під час оновлення переніс ваші дані синхронізації на нову систему. Якщо щось має дивний вигляд, виберіть Довідка › Надіслати відгук… і розкажіть нам. Якщо синхронізація перестала працювати, можна відновити дані синхронізації, які цей пристрій мав до оновлення.
settings-sync-before-update-restore = Відновити дані, що були до оновлення…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Ваші пристрої
settings-sync-offer-open = Додати пристрій…
settings-sync-offer-heading = Додати пристрій
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Одноразовий код
settings-sync-offer-copy = Копіювати
settings-sync-offer-wait = Код може потрапити на новий пристрій за кілька хвилин. Не закривайте “Налаштування”, доки новий пристрій не почне синхронізуватися.
settings-sync-offer-warning = Будь-хто, хто має код і теку синхронізації, може читати і змінювати ваші Workspace.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Скасувати код

## The Sync key card

settings-sync-key-heading = Ключ синхронізації
settings-sync-key-start-over = Почати заново з новим ключем синхронізації…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = На цьому пристрої немає в'язки ключів. { -brand-short-name } зберігає ключ синхронізації у профілі { -brand-short-name }.
