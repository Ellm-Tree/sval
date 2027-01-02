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
        [macosx] 在 Finder 中显示
        [win] 在文件资源管理器中显示
       *[other] 在文件管理器中显示
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = 停止同步
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = 选择同步文件夹
settings-sync-folder-not-changed = { -brand-short-name } 无法更改同步文件夹。
settings-sync-folder-not-opened = { -brand-short-name } 无法打开此文件夹。
settings-sync-sync-failed = { -brand-short-name } 无法同步。
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = 此设备有了新的同步密钥。请重新添加其他各台设备。
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = 添加设备…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } 无法登录 { $service }。
settings-sync-sign-in-not-saved = { -brand-short-name } 无法保存 { $service } 的登录凭据，因此同步文件夹没有更改。
settings-sync-password-not-saved = { -brand-short-name } 无法保存密码，因此同步文件夹没有更改。
settings-sync-connect-nextcloud-title = 连接到 Nextcloud
settings-sync-connect-webdav-title = 连接到 WebDAV 服务器
settings-sync-connecting = 正在连接 { $where }…
settings-sync-browser-title-server = 选择 { $host } 上的文件夹
settings-sync-browser-title-cloud = 选择 { $service } 文件夹
settings-sync-browser-loading = 正在加载…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = 正在设置您的 { $service }…
settings-sync-browser-empty = 没有文件夹
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = 尚无文件夹。{ -brand-short-name } 只能看到自己在您的 Google Drive 中创建的文件夹。
settings-sync-browser-creating = 正在创建“{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = 从备份恢复
settings-sync-restore-body = 请粘贴备份密钥。{ -brand-short-name } 会用 { $folder } 核对备份密钥。
# The name of the field that takes the backup key.
settings-sync-restore-field = 备份密钥
settings-sync-restore-invalid = 备份密钥由 52 个字母和数字组成。
settings-sync-restore-confirm = 恢复
settings-sync-restore-checking = 正在核对备份密钥…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = 恢复升级前的数据？
settings-sync-restore-update-body = { -brand-short-name } 将重启，并载入此设备在更新前的同步数据。更新后您在此设备上所做的更改（包括已关闭的标签页）将会丢失，除非另一台已更新的设备同步过这些更改。
settings-sync-restore-update-confirm = 恢复并重启
settings-sync-restore-update-no-restart-title = { -brand-short-name } 现在无法重启
settings-sync-restore-update-no-restart-body = 更新前的同步数据没有恢复。
settings-sync-restore-update-no-restart-ok = 确定

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure }同步：{ $state }。
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = 仅在此设备上

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = 您的 Workspace 可以直接与您的其他设备同步，因此在同一网络或 Tailscale 这样的私有网络中，更改几秒钟内就能到达。{ -brand-short-name } 同时也会继续通过同步文件夹同步。
settings-sync-crosslink-switch = 开启 Crosslink Sync
settings-sync-crosslink-switch-description = 每台设备都需要开启 Crosslink Sync。
settings-sync-places-switch = 从上次离开的位置继续
settings-sync-places-switch-description = 当您转到曾在另一台设备上继续阅读的标签页时，页面会滚动到您上次离开的位置。
settings-sync-devices-heading = 您的设备
settings-sync-devices-description = 这些设备正在同步您的 Workspace。您的其他设备会显示您为此设备输入的名称。
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = 此设备的名称
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = 此设备
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = 已直接连接
settings-sync-devices-none = 尚无其他设备与此设备同步。
# This device's name where the system reports none.
settings-sync-device-name-unknown = 此设备

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } 会显示一个代码，供您在新设备上输入。两台设备都必须与 { $folder } 同步。
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = 在新设备上，前往“设置”›“同步与设备”，选择“输入代码…”，然后输入此代码。
settings-sync-offer-making = 正在生成代码…
settings-sync-offer-ready = 代码一小时内有效。
# The time left, as minutes and seconds.
settings-sync-offer-expires = { $minutes }:{ $seconds } 后过期
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = 代码已过期。如需新代码，请再次选择“添加设备…”。
settings-sync-offer-used = 新设备已使用此代码。
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = 已复制
settings-sync-offer-not-copied = { -brand-short-name } 无法复制代码。代码已选中。
settings-sync-offer-not-withdrawn = { -brand-short-name } 无法取消代码。代码将在一小时内过期。
settings-sync-offer-folder-gone = { -brand-short-name } 找不到同步文件夹。
settings-sync-offer-folder-unreachable = { -brand-short-name } 无法访问同步文件夹。

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = 输入代码
settings-sync-claim-body = 在一台正在同步到此位置的设备上，前往“设置”›“同步与设备”›“添加设备”。两台设备都必须与 { $folder } 同步。
# The name of the field that takes the code.
settings-sync-claim-field = 代码
settings-sync-claim-invalid = 代码由 12 个字母和数字组成，例如 K7Q4-8MTZ-3RJW。
settings-sync-claim-confirm = 输入代码
settings-sync-claim-looking = 正在查找代码…
settings-sync-claim-joining = 正在加入…
settings-sync-claim-no-match = 代码无效。请检查代码，或获取新代码。
settings-sync-claim-unreadable = { -brand-short-name } 无法读取同步文件夹。
settings-sync-claim-folder-gone = { -brand-short-name } 找不到 { $folder }。如果 { $folder } 位于某个驱动器上，请连接该驱动器。
settings-sync-claim-folder-unreachable = { -brand-short-name } 无法访问 { $folder }。在 { $folder } 可以访问之前，{ -brand-short-name } 会一直查找代码。
settings-sync-claim-waiting = { -brand-short-name } 尚未在 { $folder } 中找到代码。代码可能需要几分钟才能到达 { $folder }。
settings-sync-claim-found-key = { -brand-short-name } 在同步文件夹中找到了您的同步密钥。

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = 用 Crosslink Sync 更快地同步
settings-sync-direct-offer-body = 您的 Workspace 可以直接与同一网络中的其他设备同步，因此更改几秒钟内就能到达。连接安全且经过加密。
settings-sync-direct-offer-turn-on = 开启
settings-sync-direct-offer-not-now = 暂不

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] 已滚动到您在 { $device } 上离开的位置
       *[near] 已滚动到您在 { $device } 上离开的位置附近
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] 已滚动到您在另一台设备上离开的位置
       *[near] 已滚动到您在另一台设备上离开的位置附近
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = 返回

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = 您是否已将 { -brand-short-name } 迁移到此设备？
settings-sync-moved-body = { -brand-short-name } 上次是在另一台设备上使用的。如果您已将 { -brand-short-name } 迁移到此设备，{ -brand-short-name } 会以原设备的身份继续同步。如果两台设备您都会继续使用，{ -brand-short-name } 会将此设备作为新设备同步。
settings-sync-moved-same-device = 同一台设备
settings-sync-moved-new-device = 新设备

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = 通过 Tailscale 的智能体访问

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = 同步
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = 此设备上的文件夹…
settings-sync-choose-smb = SMB 服务器上的文件夹…
settings-sync-choose-webdav = WebDAV 服务器上的文件夹…
settings-sync-choose-nextcloud = Nextcloud 中的文件夹…
settings-sync-choose-dropbox = Dropbox 中的文件夹…
settings-sync-choose-onedrive = OneDrive 中的文件夹…
settings-sync-choose-googledrive = Google Drive 中的文件夹…
settings-sync-folder-label = 同步文件夹
settings-sync-folder-change = 更改…
settings-sync-backup-missing = 您尚未保存同步密钥的备份。
settings-sync-backup-save = 保存备份…
# The title of the dialog that lists the places.
settings-sync-location-title = { -brand-short-name } 应该在哪里同步？
settings-sync-location-cancel = 取消

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = 选择文件夹
settings-sync-browser-new-folder = 新建文件夹…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = 文件夹名称
settings-sync-browser-create = 创建
settings-sync-browser-retry = 重试
# The button that goes to the folder around the one shown.
settings-sync-browser-back = 返回
settings-sync-browser-cancel = 取消
settings-sync-browser-use = 使用此文件夹

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = 连接到 SMB 服务器
settings-sync-server-host = 服务器地址
settings-sync-server-share = 共享
settings-sync-server-user = 用户名
settings-sync-server-password = 密码
settings-sync-server-cancel = 取消
settings-sync-server-connect = 连接

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = 您的同步数据已迁移到新系统
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 采用新的方式同步您的 Workspace，并在您更新时将同步数据迁移到了新系统。如果发现任何异常，请选择“帮助”›“发送反馈…”告诉我们。如果同步无法正常工作，您可以恢复此设备在更新前的同步数据。
settings-sync-before-update-restore = 恢复升级前的数据…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = 您的设备
settings-sync-offer-open = 添加设备…
settings-sync-offer-heading = 添加设备
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = 一次性代码
settings-sync-offer-copy = 复制
settings-sync-offer-wait = 代码可能需要几分钟才能到达新设备。在新设备开始同步之前，请保持“设置”打开。
settings-sync-offer-warning = 任何同时拥有代码和同步文件夹的人都可以读取和更改您的 Workspace。
# The button that makes the code stop working.
settings-sync-offer-withdraw = 取消代码

## The Sync key card

settings-sync-key-heading = 同步密钥
settings-sync-key-start-over = 使用新的同步密钥重新开始…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = 此设备没有密钥环。{ -brand-short-name } 会将同步密钥保存在 { -brand-short-name } 配置文件中。
