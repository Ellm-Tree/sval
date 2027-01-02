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
        [macosx] Finder に表示
        [win] エクスプローラーで表示
       *[other] ファイルマネージャーで表示
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = 同期を停止
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = 同期フォルダーを選択
settings-sync-folder-not-changed = { -brand-short-name } は同期フォルダーを変更できませんでした。
settings-sync-folder-not-opened = { -brand-short-name } はフォルダーを開けませんでした。
settings-sync-sync-failed = { -brand-short-name } は同期できませんでした。
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = この端末に新しい同期キーが設定されました。他の端末をそれぞれ追加し直してください。
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = 端末を追加...

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } は { $service } にログインできませんでした。
settings-sync-sign-in-not-saved = { -brand-short-name } が { $service } のログイン情報を保存できなかったため、同期フォルダーは変更されていません。
settings-sync-password-not-saved = { -brand-short-name } がパスワードを保存できなかったため、同期フォルダーは変更されていません。
settings-sync-connect-nextcloud-title = Nextcloud に接続
settings-sync-connect-webdav-title = WebDAV サーバーに接続
settings-sync-connecting = { $where } に接続中...
settings-sync-browser-title-server = { $host } 上のフォルダーを選択
settings-sync-browser-title-cloud = { $service } のフォルダーを選択
settings-sync-browser-loading = 読み込み中...
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = { $service } を準備中...
settings-sync-browser-empty = フォルダーがありません
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = フォルダーはまだありません。{ -brand-short-name } に見えるのは、{ -brand-short-name } が Google Drive に作成したフォルダーだけです。
settings-sync-browser-creating = “{ $name }” を作成中...
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = バックアップから復元
settings-sync-restore-body = バックアップキーを貼り付けてください。{ -brand-short-name } がバックアップキーを { $folder } と照合します。
# The name of the field that takes the backup key.
settings-sync-restore-field = バックアップキー
settings-sync-restore-invalid = バックアップキーは 52 文字の英数字です。
settings-sync-restore-confirm = 復元
settings-sync-restore-checking = バックアップキーを確認中...

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = アップグレード前のデータを復元しますか？
settings-sync-restore-update-body = { -brand-short-name } は、更新前にこの端末にあった同期データで再起動します。更新後にこの端末で行った変更は、閉じたタブも含め、この更新を適用した別の端末が同期していない限り失われます。
settings-sync-restore-update-confirm = 復元して再起動
settings-sync-restore-update-no-restart-title = { -brand-short-name } は今すぐ再起動できません
settings-sync-restore-update-no-restart-body = 更新前の同期データは復元されませんでした。
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } 同期: { $state }。
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = この端末のみ

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Workspace を他の端末と直接同期できます。同じネットワーク内や Tailscale のようなプライベートネットワーク内では、変更が数秒以内に届きます。{ -brand-short-name } は同期フォルダーを通じた同期も続けます。
settings-sync-crosslink-switch = Crosslink Sync をオンにする
settings-sync-crosslink-switch-description = それぞれの端末で Crosslink Sync をオンにする必要があります。
settings-sync-places-switch = 続きから読む
settings-sync-places-switch-description = 別の端末で読み進めていたタブに移動すると、読んでいた位置までページがスクロールします。
settings-sync-devices-heading = あなたの端末
settings-sync-devices-description = これらの端末が Workspace を同期しています。この端末に付けた名前が、他の端末に表示されます。
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = この端末の名前
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = この端末
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = 直接接続中
settings-sync-devices-none = この端末と同期している他の端末はまだありません。
# This device's name where the system reports none.
settings-sync-device-name-unknown = この端末

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } が、新しい端末で入力するコードを表示します。どちらの端末も { $folder } と同期している必要があります。
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = 新しい端末で [設定] › [同期と端末] に移動し、[コードを入力...] を選択して、このコードを入力してください。
settings-sync-offer-making = コードを作成中...
settings-sync-offer-ready = コードは 1 時間有効です。
# The time left, as minutes and seconds.
settings-sync-offer-expires = 有効期限まで { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = コードの有効期限が切れました。新しいコードが必要な場合は、もう一度 [端末を追加...] を選択してください。
settings-sync-offer-used = 新しい端末がコードを使用しました。
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = コピーしました
settings-sync-offer-not-copied = { -brand-short-name } はコードをコピーできませんでした。コードは選択されています。
settings-sync-offer-not-withdrawn = { -brand-short-name } はコードを取り消せませんでした。コードは 1 時間以内に期限切れになります。
settings-sync-offer-folder-gone = { -brand-short-name } は同期フォルダーを見つけられません。
settings-sync-offer-folder-unreachable = { -brand-short-name } は同期フォルダーにアクセスできません。

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = コードを入力
settings-sync-claim-body = この場所と現在同期している端末で、[設定] › [同期と端末] › [端末を追加] に移動してください。どちらの端末も { $folder } と同期している必要があります。
# The name of the field that takes the code.
settings-sync-claim-field = コード
settings-sync-claim-invalid = コードは K7Q4-8MTZ-3RJW のような 12 文字の英数字です。
settings-sync-claim-confirm = コードを入力
settings-sync-claim-looking = コードを探しています...
settings-sync-claim-joining = 参加中...
settings-sync-claim-no-match = コードが使えませんでした。コードを確認するか、新しいコードを取得してください。
settings-sync-claim-unreadable = { -brand-short-name } は同期フォルダーを読み取れません。
settings-sync-claim-folder-gone = { -brand-short-name } は { $folder } を見つけられません。{ $folder } がドライブ上にある場合は、ドライブを接続してください。
settings-sync-claim-folder-unreachable = { -brand-short-name } は { $folder } にアクセスできません。{ $folder } にアクセスできるようになるまで、{ -brand-short-name } はコードを探し続けます。
settings-sync-claim-waiting = { -brand-short-name } は { $folder } でまだコードを見つけていません。コードが { $folder } に届くまで数分かかることがあります。
settings-sync-claim-found-key = { -brand-short-name } が同期フォルダーで同期キーを見つけました。

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Crosslink Sync でもっと速く同期
settings-sync-direct-offer-body = 同じネットワーク上の他の端末と Workspace を直接同期できるため、変更が数秒以内に届きます。接続は安全で、暗号化されています。
settings-sync-direct-offer-turn-on = オンにする
settings-sync-direct-offer-not-now = 後で

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] { $device } で読んでいた位置までスクロールしました
       *[near] { $device } で読んでいた位置の近くまでスクロールしました
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] 別の端末で読んでいた位置までスクロールしました
       *[near] 別の端末で読んでいた位置の近くまでスクロールしました
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = 元の位置に戻る

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = { -brand-short-name } をこの端末に移しましたか？
settings-sync-moved-body = { -brand-short-name } は前回、別の端末で使用されていました。{ -brand-short-name } をこの端末に移した場合は、移行元の端末として同期を続けます。両方の端末を使い続ける場合は、この端末を新しい端末として同期します。
settings-sync-moved-same-device = 同じ端末
settings-sync-moved-new-device = 新しい端末

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Tailscale 経由のエージェントアクセス

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = 同期
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = この端末のフォルダー...
settings-sync-choose-smb = SMB サーバーのフォルダー...
settings-sync-choose-webdav = WebDAV サーバーのフォルダー...
settings-sync-choose-nextcloud = Nextcloud のフォルダー...
settings-sync-choose-dropbox = Dropbox のフォルダー...
settings-sync-choose-onedrive = OneDrive のフォルダー...
settings-sync-choose-googledrive = Google Drive のフォルダー...
settings-sync-folder-label = 同期フォルダー
settings-sync-folder-change = 変更...
settings-sync-backup-missing = 同期キーのバックアップをまだ保存していません。
settings-sync-backup-save = バックアップを保存...
# The title of the dialog that lists the places.
settings-sync-location-title = { -brand-short-name } の同期先を選んでください
settings-sync-location-cancel = キャンセル

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = フォルダーを選択
settings-sync-browser-new-folder = 新しいフォルダー...
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = フォルダー名
settings-sync-browser-create = 作成
settings-sync-browser-retry = 再試行
# The button that goes to the folder around the one shown.
settings-sync-browser-back = 戻る
settings-sync-browser-cancel = キャンセル
settings-sync-browser-use = このフォルダーを使用

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = SMB サーバーに接続
settings-sync-server-host = サーバーのアドレス
settings-sync-server-share = 共有フォルダー
settings-sync-server-user = ユーザー名
settings-sync-server-password = パスワード
settings-sync-server-cancel = キャンセル
settings-sync-server-connect = 接続

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = 同期データが新しい方式に移行しました
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 では Workspace の同期方法が新しくなり、更新時に同期データを新しい方式に移行しました。おかしな点があれば、[ヘルプ] › [フィードバックを送信...] を選んでお知らせください。同期が動かなくなった場合は、更新前にこの端末にあった同期データを復元できます。
settings-sync-before-update-restore = アップグレード前のデータを復元...

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = あなたの端末
settings-sync-offer-open = 端末を追加...
settings-sync-offer-heading = 端末を追加
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = ワンタイムコード
settings-sync-offer-copy = コピー
settings-sync-offer-wait = コードが新しい端末に届くまで数分かかることがあります。新しい端末が同期を始めるまで、設定を開いたままにしてください。
settings-sync-offer-warning = コードと同期フォルダーの両方を持つ人は誰でも、あなたの Workspace を読み取って変更できます。
# The button that makes the code stop working.
settings-sync-offer-withdraw = コードを取り消す

## The Sync key card

settings-sync-key-heading = 同期キー
settings-sync-key-start-over = 新しい同期キーでやり直す...
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = この端末にはキーリングがありません。{ -brand-short-name } は同期キーを { -brand-short-name } のプロファイルに保存します。
