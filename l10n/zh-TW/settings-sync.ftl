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
        [macosx] 於 Finder 顯示
        [win] 於檔案總管顯示
       *[other] 於「檔案」顯示
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = 停止同步
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = 選擇同步資料夾
settings-sync-folder-not-changed = { -brand-short-name } 無法變更同步資料夾。
settings-sync-folder-not-opened = { -brand-short-name } 無法開啟資料夾。
settings-sync-sync-failed = { -brand-short-name } 無法同步。
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = 此裝置有了新的同步金鑰。請重新加入每一台其他裝置。
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = 新增裝置…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } 無法登入 { $service }。
settings-sync-sign-in-not-saved = { -brand-short-name } 無法儲存 { $service } 的登入狀態，所以同步資料夾沒有變更。
settings-sync-password-not-saved = { -brand-short-name } 無法儲存密碼，所以同步資料夾沒有變更。
settings-sync-connect-nextcloud-title = 連線到 Nextcloud
settings-sync-connect-webdav-title = 連線到 WebDAV 伺服器
settings-sync-connecting = 正在連線到 { $where }…
settings-sync-browser-title-server = 選擇 { $host } 上的資料夾
settings-sync-browser-title-cloud = 選擇 { $service } 資料夾
settings-sync-browser-loading = 載入中…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = 正在設定您的 { $service }…
settings-sync-browser-empty = 沒有資料夾
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = 還沒有資料夾。{ -brand-short-name } 只能看到自己在您的 Google Drive 中建立的資料夾。
settings-sync-browser-creating = 正在建立「{ $name }」…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = 從備份還原
settings-sync-restore-body = 請貼上備份金鑰。{ -brand-short-name } 會比對備份金鑰與 { $folder }。
# The name of the field that takes the backup key.
settings-sync-restore-field = 備份金鑰
settings-sync-restore-invalid = 備份金鑰有 52 個字母與數字。
settings-sync-restore-confirm = 還原
settings-sync-restore-checking = 正在檢查備份金鑰…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = 要還原升級前的資料嗎？
settings-sync-restore-update-body = { -brand-short-name } 會重新啟動，並使用此裝置更新前的同步資料。更新後您在此裝置上所做的變更（包含關閉的分頁）都會遺失，除非另一台已更新的裝置同步過這些變更。
settings-sync-restore-update-confirm = 還原並重新啟動
settings-sync-restore-update-no-restart-title = { -brand-short-name } 現在無法重新啟動
settings-sync-restore-update-no-restart-body = 沒有還原您更新前的同步資料。
settings-sync-restore-update-no-restart-ok = 確定

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } 同步：{ $state }。
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = 只在此裝置上

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = 您的 Workspace 可以直接與其他裝置同步，在同一個網路或 Tailscale 這類私人網路上，變更幾秒內就會送達。{ -brand-short-name } 也會繼續透過同步資料夾同步。
settings-sync-crosslink-switch = 開啟 Crosslink Sync
settings-sync-crosslink-switch-description = 每台裝置都需要開啟 Crosslink Sync。
settings-sync-places-switch = 從上次看到的地方繼續
settings-sync-places-switch-description = 當您前往在另一台裝置上繼續閱讀過的分頁時，頁面會捲動到您上次看到的地方。
settings-sync-devices-heading = 您的裝置
settings-sync-devices-description = 這些裝置正在同步您的 Workspace。您的其他裝置會顯示您為此裝置輸入的名稱。
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = 此裝置的名稱
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = 此裝置
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = 已直接連線
settings-sync-devices-none = 還沒有其他裝置與此裝置同步。
# This device's name where the system reports none.
settings-sync-device-name-unknown = 此裝置

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } 會顯示一組代碼，供您在新裝置上輸入。兩台裝置都必須與 { $folder } 同步。
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = 在新裝置上前往「設定」›「同步與裝置」，選擇「輸入代碼…」，再輸入這組代碼。
settings-sync-offer-making = 正在產生代碼…
settings-sync-offer-ready = 代碼的有效時間為一小時。
# The time left, as minutes and seconds.
settings-sync-offer-expires = { $minutes }:{ $seconds } 後到期
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = 代碼已過期。若要取得新代碼，請再選一次「新增裝置…」。
settings-sync-offer-used = 新裝置已使用代碼。
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = 已複製
settings-sync-offer-not-copied = { -brand-short-name } 無法複製代碼。代碼已選取。
settings-sync-offer-not-withdrawn = { -brand-short-name } 無法取消代碼。代碼會在一小時內過期。
settings-sync-offer-folder-gone = { -brand-short-name } 找不到同步資料夾。
settings-sync-offer-folder-unreachable = { -brand-short-name } 無法連上同步資料夾。

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = 輸入代碼
settings-sync-claim-body = 在目前正同步到此位置的裝置上，前往「設定」›「同步與裝置」›「新增裝置」。兩台裝置都必須與 { $folder } 同步。
# The name of the field that takes the code.
settings-sync-claim-field = 代碼
settings-sync-claim-invalid = 代碼有 12 個字母與數字，例如 K7Q4-8MTZ-3RJW。
settings-sync-claim-confirm = 輸入代碼
settings-sync-claim-looking = 正在尋找代碼…
settings-sync-claim-joining = 加入中…
settings-sync-claim-no-match = 代碼不正確。請檢查代碼，或取得新代碼。
settings-sync-claim-unreadable = { -brand-short-name } 無法讀取同步資料夾。
settings-sync-claim-folder-gone = { -brand-short-name } 找不到 { $folder }。如果 { $folder } 位於磁碟上，請連接該磁碟。
settings-sync-claim-folder-unreachable = { -brand-short-name } 無法連上 { $folder }。{ -brand-short-name } 會持續尋找代碼，直到 { $folder } 可以連上。
settings-sync-claim-waiting = { -brand-short-name } 還沒在 { $folder } 中找到代碼。代碼可能需要幾分鐘才會送達 { $folder }。
settings-sync-claim-found-key = { -brand-short-name } 在同步資料夾中找到了您的同步金鑰。

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = 用 Crosslink Sync 同步得更快
settings-sync-direct-offer-body = 您的 Workspace 可以直接與同一個網路上的其他裝置同步，變更幾秒內就會送達。連線安全且經過加密。
settings-sync-direct-offer-turn-on = 開啟
settings-sync-direct-offer-not-now = 現在不要

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] 已捲動到您在 { $device } 上次看到的地方
       *[near] 已捲動到您在 { $device } 上次看到的地方附近
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] 已捲動到您在另一台裝置上次看到的地方
       *[near] 已捲動到您在另一台裝置上次看到的地方附近
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = 返回

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = 您把 { -brand-short-name } 搬到此裝置了嗎？
settings-sync-moved-body = { -brand-short-name } 上次是在另一台裝置上使用。如果您把 { -brand-short-name } 搬到了此裝置，{ -brand-short-name } 會以原本那台裝置的身分繼續同步。如果兩台裝置您都會繼續使用，{ -brand-short-name } 會把此裝置當成新裝置來同步。
settings-sync-moved-same-device = 同一台裝置
settings-sync-moved-new-device = 新裝置

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = 透過 Tailscale 的代理程式存取

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = 同步
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = 此裝置上的資料夾…
settings-sync-choose-smb = SMB 伺服器上的資料夾…
settings-sync-choose-webdav = WebDAV 伺服器上的資料夾…
settings-sync-choose-nextcloud = Nextcloud 中的資料夾…
settings-sync-choose-dropbox = Dropbox 中的資料夾…
settings-sync-choose-onedrive = OneDrive 中的資料夾…
settings-sync-choose-googledrive = Google Drive 中的資料夾…
settings-sync-folder-label = 同步資料夾
settings-sync-folder-change = 變更…
settings-sync-backup-missing = 您還沒有儲存同步金鑰的備份。
settings-sync-backup-save = 儲存備份…
# The title of the dialog that lists the places.
settings-sync-location-title = { -brand-short-name } 要透過哪裡同步？
settings-sync-location-cancel = 取消

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = 選擇資料夾
settings-sync-browser-new-folder = 新增資料夾…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = 資料夾名稱
settings-sync-browser-create = 建立
settings-sync-browser-retry = 重試
# The button that goes to the folder around the one shown.
settings-sync-browser-back = 返回
settings-sync-browser-cancel = 取消
settings-sync-browser-use = 使用此資料夾

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = 連線到 SMB 伺服器
settings-sync-server-host = 伺服器位址
settings-sync-server-share = 共用資料夾
settings-sync-server-user = 使用者名稱
settings-sync-server-password = 密碼
settings-sync-server-cancel = 取消
settings-sync-server-connect = 連線

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = 您的同步資料已移到新系統
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 改用新的方式同步您的 Workspace，並在您更新時把同步資料移到了新系統。如果有任何地方看起來不對，請選擇「說明」›「送出意見回饋…」告訴我們。如果同步停止運作，您可以還原此裝置更新前的同步資料。
settings-sync-before-update-restore = 還原升級前的資料…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = 您的裝置
settings-sync-offer-open = 新增裝置…
settings-sync-offer-heading = 新增裝置
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = 一次性代碼
settings-sync-offer-copy = 複製
settings-sync-offer-wait = 代碼可能需要幾分鐘才會送達新裝置。在新裝置開始同步之前，請讓「設定」保持開啟。
settings-sync-offer-warning = 任何擁有代碼與同步資料夾的人，都可以讀取與變更您的 Workspace。
# The button that makes the code stop working.
settings-sync-offer-withdraw = 取消代碼

## The Sync key card

settings-sync-key-heading = 同步金鑰
settings-sync-key-start-over = 用新的同步金鑰重新開始…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = 此裝置沒有鑰匙圈。{ -brand-short-name } 會把同步金鑰保存在 { -brand-short-name } 設定檔中。
