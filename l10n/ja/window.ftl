# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = 新しい Peek ウィンドウ
menubar-launcher = ランチャー...
menubar-restore-backup = バックアップから Workspace を復元...
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Zero-G を開始
menubar-exit-zero-g = Zero-G を終了
menubar-card = あなたの { -brand-short-name } カード
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = 新しい Workspace...
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Workspace パネルを隠す
menubar-show-panel = Workspace パネルを表示
menubar-previous-workspace = 前の Workspace
menubar-next-workspace = 次の Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = お気に入り
menubar-favorites-accesskey = a
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = お気に入りに追加
menubar-remove-from-favorites = お気に入りから削除
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = アーカイブ
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = タブ
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = 最後に閉じたタブを開き直す
menubar-copy-address = アドレスをコピー
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = クリーンなアドレスをコピー
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Markup を作成
menubar-exit-markup = Markup を終了
menubar-take-screenshot = スクリーンショットを撮影
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = 拡張機能
menubar-extensions-accesskey = E
menubar-battery-saver = バッテリーセーバー
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } ドキュメント
menubar-documentation-accesskey = D
menubar-send-feedback = フィードバックを送信...
menubar-reddit = Reddit の { -brand-short-name }
menubar-bluesky = Bluesky の { -brand-short-name }
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = その他のメニュー

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = ツールバー
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = ピン留めした拡張機能
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Workspace の表示を切り替える
# The mark a private window shows.
toolbar-private-badge = プライベート
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = デバイス
toolbar-media = 動画と音声
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = サイトの設定
toolbar-translate = 翻訳
toolbar-reader-view = リーダービュー
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = リーダービューで開く
toolbar-reader-view-close = リーダービューを閉じる
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = お気に入り
toolbar-favorite-add = お気に入りに追加
toolbar-favorite-remove = お気に入りから削除
toolbar-split-view = Split ビュー
toolbar-battery-saver = バッテリーセーバー
toolbar-history = 履歴
toolbar-downloads = ダウンロード
toolbar-notices = お知らせ
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = その他のツール

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = ウィンドウ
toolbar-set-navigation = ナビゲーション
toolbar-set-private-window = プライベートウィンドウ
toolbar-set-privacy = プライバシーとセキュリティ
toolbar-set-address = アドレス
toolbar-set-site-controls = サイトの操作
toolbar-set-page = ページ
toolbar-set-more-tools = その他のツール
toolbar-set-battery-saver = バッテリーセーバー
toolbar-set-extensions = 拡張機能
toolbar-set-split-view = Split ビュー
toolbar-set-records = ダウンロードと履歴

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (ウェブサイトのみ)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: オン。クリックすると、このサイトの JavaScript をオフにして再読み込みします。
       *[off] JavaScript: オフ。クリックすると、このサイトの JavaScript をオンにして再読み込みします。
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: オン。クリックすると、{ $host } の JavaScript をオフにして再読み込みします。
       *[off] JavaScript: オフ。クリックすると、{ $host } の JavaScript をオンにして再読み込みします。
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: あなたのルールにより、このサイトではオン。クリックすると、JavaScript をオフにして再読み込みします。
       *[off] JavaScript: あなたのルールにより、このサイトではオフ。クリックすると、JavaScript をオンにして再読み込みします。
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: あなたのルールにより、{ $host } ではオン。クリックすると、JavaScript をオフにして再読み込みします。
       *[off] JavaScript: あなたのルールにより、{ $host } ではオフ。クリックすると、JavaScript をオンにして再読み込みします。
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: オン (プライベートウィンドウでは変更できません)
       *[off] JavaScript: オフ (プライベートウィンドウでは変更できません)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: あなたのルールにより、このサイトではオン (プライベートウィンドウでは変更できません)
       *[off] JavaScript: あなたのルールにより、このサイトではオフ (プライベートウィンドウでは変更できません)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: あなたのルールにより、{ $host } ではオン (プライベートウィンドウでは変更できません)
       *[off] JavaScript: あなたのルールにより、{ $host } ではオフ (プライベートウィンドウでは変更できません)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Workspace パネルを表示
toolbar-show-panel-named = Workspace パネルを表示、{ $name }
toolbar-devices-in-use = { $devices } を使用中です。クリックすると Workspace パネルを表示します。
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] カメラ
        [microphone] マイク
        [screen] 画面
        [xr] VR ヘッドセット
       *[serial] シリアルデバイス
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] カメラ
        [microphone] マイク
        [screen] 画面
        [xr] VR ヘッドセット
       *[serial] シリアルデバイス
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace パネル
shortcuts-group-favorites = お気に入り
shortcuts-group-pins = ピン
shortcuts-group-links = リンク

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Workspace パネルの表示を切り替える
shortcuts-previous-workspace = 前の Workspace
shortcuts-next-workspace = 次の Workspace
shortcuts-new-workspace = 新しい Workspace
shortcuts-move-between-areas = アドレスバー、Workspace パネル、ページの間を移動
shortcuts-next-row = 次の行
shortcuts-previous-row = 前の行
shortcuts-first-row = 最初の行
shortcuts-last-row = 最後の行
shortcuts-extend-down = 選択範囲を下に広げる
shortcuts-extend-up = 選択範囲を上に広げる
shortcuts-toggle-selected = 行を選択または選択解除
shortcuts-clear-selection = 選択を解除
shortcuts-go-to-row-by-name = 名前で行に移動
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = 名前の最初の数文字を入力
shortcuts-open-group = グループを開く
shortcuts-close-group = グループを閉じる、または行のグループに移動
shortcuts-activate-row = タブを表示、またはグループを開閉
shortcuts-rename = 名前を変更
shortcuts-close-row = タブを閉じる、またはグループを削除
shortcuts-move-up = 上に移動
shortcuts-move-down = 下に移動
shortcuts-move-into-group = 上のグループに入れる
shortcuts-move-out-of-group = グループから出す
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Split の次のペイン
shortcuts-previous-pane = Split の前のペイン
shortcuts-move-pane-left = Split 内でペインを左に移動
shortcuts-move-pane-right = Split 内でペインを右に移動
shortcuts-row-menu = 行のメニューを開く
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Workspace パネルの幅を広げる、または狭める (パネルの端で)

## Favorites' shortcuts

shortcuts-favorite-menu = お気に入りのメニューを開く (お気に入りメニュー内)
shortcuts-move-between-favorites = ホームページのお気に入りの間を移動
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = 矢印キー
shortcuts-move-favorite-left = ホームページでお気に入りを左に移動
shortcuts-move-favorite-right = ホームページでお気に入りを右に移動
shortcuts-add-favorite = ページをお気に入りに追加
shortcuts-manage-favorites = お気に入りを管理

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = ピン { $number } に移動
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = リンクを Quick Peek で開く
shortcuts-toggle-history = 履歴の表示を切り替える
shortcuts-show-history = 履歴を表示
shortcuts-full-screen = 全画面表示
shortcuts-reader-view = リーダービュー
shortcuts-search-web = ウェブを検索
shortcuts-split-tab = タブを分割、または Split にペインを追加
shortcuts-separate-split = Split を分ける
shortcuts-toggle-markup = Markup を作成または終了
shortcuts-copy-clean-address = 追跡パラメーターを除いたページのアドレスをコピー
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } または { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = 元に戻す
favorites-menu-redo = やり直し
favorites-menu-open = 開く
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = 開く場所
favorites-menu-open-window = 新しいウィンドウで開く
favorites-menu-open-private = プライベートウィンドウで開く
# Opens every favorite in a folder.
favorites-menu-open-all = すべて開く
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = ピン留め
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = お気に入りに移動
favorites-menu-pin-here = この Workspace にピン留め
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = 表示する Workspace
favorites-menu-rename = 名前を変更
favorites-menu-edit-address = アドレスを編集
favorites-menu-delete = 削除
favorites-menu-cut = 切り取り
favorites-menu-copy = コピー
favorites-menu-paste = 貼り付け
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = 移動先
favorites-menu-move-up = 上に移動
favorites-menu-move-down = 下に移動
favorites-menu-move-left = 左に移動
favorites-menu-move-right = 右に移動
favorites-menu-sort-by-name = 名前順に並べ替え
favorites-menu-new-folder = 新しいフォルダー
favorites-menu-new-separator = 新しい区切り
favorites-menu-export = エクスポート...
favorites-menu-manage = お気に入りを管理...
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = 名前を変更...
favorites-menu-edit-address-dialog = アドレスを編集...
favorites-menu-new-folder-dialog = 新しいフォルダー...

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = この端末のみ
# The folder that holds every favorite.
favorites-menu-root-folder = お気に入り
favorites-menu-untitled-folder = 名称未設定のフォルダー
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = { $folder } 内

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title = { $count } 個のタブを開きますか？
favorites-menu-open-tabs-body = 一度にこれだけ開くと、{ -brand-short-name } の動作が遅くなる可能性があります。
favorites-menu-open-tabs-warn = 同時に複数のタブを開いて { -brand-short-name } の動作が遅くなるときは警告する
favorites-menu-open-tabs-confirm = タブを開く

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = お気に入りの名前を変更
favorites-menu-rename-folder-title = フォルダーの名前を変更
favorites-menu-rename-pin-title = ピンの名前を変更
favorites-menu-rename-pin-folder-title = ピンフォルダーの名前を変更
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = 名前
favorites-menu-rename-confirm = 名前を変更
favorites-menu-edit-address-title = アドレスを編集
# The label of the field for a favorite's address.
favorites-menu-address-field = アドレス
favorites-menu-address-invalid = { -brand-short-name } で開けるアドレスではありません。
favorites-menu-edit-address-confirm = 保存
favorites-menu-delete-folder-title = フォルダー “{ $name }” を削除しますか？
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body = このフォルダーには { $count } 件のお気に入りが入っています。このメニューの [元に戻す] でお気に入りを元に戻せます。
favorites-menu-delete-folder-confirm = フォルダーを削除
favorites-menu-new-folder-title = 新しいフォルダー
favorites-menu-new-pin-folder-title = ピンフォルダーを作成
favorites-menu-new-folder-confirm = 作成

## Manage Favorites

favorites-menu-editor-empty = お気に入りはまだ追加されていません。
favorites-menu-editor-no-matches = 検索に一致するお気に入りはありません。
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = 新しいフォルダー
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = 開く
favorites-menu-editor-key-rename = 名前を変更
favorites-menu-editor-key-delete = 削除
favorites-menu-editor-key-move = 移動
favorites-menu-editor-key-undo = 元に戻す
favorites-menu-editor-key-close = 閉じる
# The dialog's title.
favorites-menu-editor-title = お気に入りを管理
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = お気に入りを検索
    .aria-label = お気に入りを検索
# The button that makes a folder.
favorites-menu-editor-new-folder = 新しいフォルダー
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = 名前
favorites-menu-editor-column-address = アドレス
favorites-menu-editor-column-folder = フォルダー
# The list's name.
favorites-menu-editor-tree =
    .aria-label = お気に入り
favorites-menu-editor-done = 完了

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite = { $favorites } 件のお気に入りを削除しました
favorites-menu-editor-deleted-folder = { $folders } 個のフォルダーを削除しました
favorites-menu-editor-deleted-separator = { $separators } 個の区切りを削除しました
favorites-menu-editor-deleted-favorite-folder = { $favorites } 件のお気に入りと { $folders } 個のフォルダーを削除しました
favorites-menu-editor-deleted-favorite-separator = { $favorites } 件のお気に入りと { $separators } 個の区切りを削除しました
favorites-menu-editor-deleted-folder-separator = { $folders } 個のフォルダーと { $separators } 個の区切りを削除しました
favorites-menu-editor-deleted-favorite-folder-separator = { $favorites } 件のお気に入り、{ $folders } 個のフォルダー、{ $separators } 個の区切りを削除しました

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = 有効にするサイト:
extensions-menu-enabled-on-site = { $site } で有効
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = ツールバーにピン留め
extensions-menu-unpin = ツールバーからピン留めを外す
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = ツールバーにピン留め
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = ツールバーにピン留めする Workspace
extensions-menu-select-all = すべて選択
extensions-menu-deselect-all = すべて選択解除
extensions-menu-view-in-sidebar = サイドバーで表示
extensions-menu-manage = 拡張機能を管理
extensions-menu-disable = 拡張機能を無効化...
extensions-menu-remove = 拡張機能を削除
extensions-menu-disable-title = { $name } を無効にしますか？
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } は拡張機能メニューから消え、どのサイトでも動作しなくなります。{ $name } は [設定] › [拡張機能] で再びオンにできます。
extensions-menu-disable-confirm = 無効化

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = { $site } では何も見ることも変更することもできません
extensions-menu-can-one = できること: { $first }
extensions-menu-can-two = できること: { $first }、{ $second }
extensions-menu-can-three = できること: { $first }、{ $second }、{ $third }
extensions-menu-can-four = できること: { $first }、{ $second }、{ $third }、{ $fourth }
extensions-menu-can-pages = { $site } のページの読み取りと変更
extensions-menu-can-requests = { $site } のページが行うすべての接続の確認
extensions-menu-can-block = { $site } のページが行うすべての接続の確認とブロック
extensions-menu-can-cookies = { $site } の Cookie の読み取りと変更
extensions-menu-can-navigation = { $site } であなたが開くページの確認

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = リンクを Quick Peek で開く
# A Peek is a small window of its own.
page-menu-open-link-peek = リンクを Peek で開く
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = リンクを Workspace で開く
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = リンクを隔離タブで開く
page-menu-add-link-favorite = リンクをお気に入りに追加
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Markup を作成
page-menu-exit-markup = Markup を終了

## The Reload button's menu

page-menu-reload = 再読み込み
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = 強制再読み込み
page-menu-clear-cache-reload = サイトのキャッシュを消去して再読み込み

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = プライベート Peek
peek-tag-tooltip = この Peek は Workspace に入っていません。
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = この Peek は Workspace に入っていません。{ $time } 使わないと、{ -brand-short-name } が Peek を [履歴] › [アーカイブしたタブ] に移動します。
peek-tag-private-tooltip = このプライベート Peek は、開いた元のプライベートウィンドウを閉じると閉じます。
peek-tag-private-tooltip-idle = このプライベート Peek は、開いた元のプライベートウィンドウを閉じるか、{ $time } 使わないと閉じます。
peek-idle-weeks = { $count } 週間
peek-idle-days = { $count } 日間
peek-idle-hours = { $count } 時間
peek-idle-minutes = { $count } 分間

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = たった今
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = 閉じる
peek-switcher-close-named = { $title } を閉じる
peek-switcher-close-all = すべての Peek を閉じる

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = { $name } Workspace
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = 名称未設定の Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = { $name } で開く
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = { $workspace } で開く
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = プライベートウィンドウで開く
peek-open-private-label = { $name } で開く
peek-open-private-name = プライベートウィンドウ
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = 別の Workspace で開く
peek-open-new-window = 新しいウィンドウで開く ({ $click })
peek-open-in-new-window = { $workspace } を新しいウィンドウにして開く
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = 隔離: ここのサイトからは他の Workspace のログイン状態が見えません
peek-isolated-hint = 隔離されています。再度ログインが必要な場合があります。

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = このページは { $workspace } で開けません
peek-cant-open-body-signed-in = この Peek は別の Workspace としてログインしているため、{ $workspace } ではページを読み込み直す必要がありますが、このページはその方法で読み込めません。
peek-cant-open-body-isolated = { $workspace } は隔離されているため、{ $workspace } ではページを読み込み直す必要がありますが、このページはその方法で読み込めません。
peek-cant-open-body-own-sign-ins = この Peek のページには専用のログイン状態があるため、{ $workspace } ではページを読み込み直す必要がありますが、このページはその方法で読み込めません。
peek-cant-open-confirm = OK
peek-reload-title = { $workspace } で開きますか？
peek-reload-body-signed-in = この Peek は別の Workspace としてログインしているため、このページは { $workspace } のログイン状態で再読み込みされ、再度ログインが必要な場合があります。ページの戻る履歴と入力した内容は失われます。
peek-reload-body-isolated = { $workspace } は隔離されているため、このページは { $workspace } のログイン状態で再読み込みされ、再度ログインが必要な場合があります。ページの戻る履歴と入力した内容は失われます。
peek-reload-body-own-sign-ins = この Peek のページには専用のログイン状態があるため、このページは { $workspace } のログイン状態で再読み込みされ、再度ログインが必要な場合があります。ページの戻る履歴と入力した内容は失われます。
peek-reload-quiet = 隔離 Workspace でリンクが再読み込みされることを今後知らせない
peek-reload-confirm = 開く

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking がこのリンクを { $workspace } で開きました
# The button that opens Link Docking's settings.
peek-docked-settings = 設定

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = アドレスをコピー
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Split で開く
quick-peek-open-as-tab = タブとして開く
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Quick Peek を閉じる
quick-peek-close-tooltip = 閉じる ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = { $name } から
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = このページをこのタブの隣に Split で表示します
quick-peek-split-join = このページをこの Split に追加します
quick-peek-split-full = Split ビューに入るのは { $count } ページまでで、この Split はいっぱいです
quick-peek-split-pin = この Quick Peek を開いた元のページがピンのため、Split を作成できません

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = 履歴を検索
# The button that opens the menu of groupings and orders below.
history-group-by = グループ化
# The name of the switch between the four lists below.
history-lists-label = 表示
history-list-all = すべて
history-list-closed = 閉じたタブ
history-list-archived = アーカイブ
# Closed tabs that had text typed into their page.
history-list-drafts = 下書き
# The name of the switch between the two scopes below.
history-scope-label = 表示範囲
history-scope-this-workspace = この Workspace
history-scope-all-workspaces = すべての Workspace
# The list's name.
history-list-label = 履歴
# The panel's page's title.
history-panel-title = 履歴
history-clear-recent = 最近の履歴を消去...
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = 最近の履歴を消去

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = 日付
history-group-site = サイト
history-group-date-site = 日付とサイト
history-group-none = なし
history-sort-recent = 新しい順
history-sort-visited = 訪問回数順

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = 下書き
history-mark-closed = 閉じたタブ
history-mark-archived = アーカイブ
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }、復元済み
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = 削除された Workspace

## The list with nothing to show

history-empty-this-workspace = この Workspace に履歴はありません
history-empty-all = 履歴はありません
# Nothing matches the search.
history-empty-matches = 一致するものはありません
history-empty-archived = アーカイブしたタブはありません
history-empty-closed = 閉じたタブはありません
history-empty-drafts = 下書きはありません

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = タブを開き直す
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = 入力したテキストをコピー
history-menu-copy-address = アドレスをコピー
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = クリーンなアドレスをコピー
history-menu-delete-closed-tab = 閉じたタブを削除
history-menu-delete-archived-tab = アーカイブしたタブを削除
history-menu-delete-page = ページを削除
history-menu-open-here = この Workspace で開く
history-menu-open-there = { $name } で開く
history-menu-open-peek = Peek で開く
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Quick Peek で開く
history-menu-split = このタブと Split
history-menu-create-markup = Markup を作成
history-menu-forget-site = このサイトのデータを消去...

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = 最近の履歴を消去
history-clear-data-title = 閲覧データを消去
history-clear-on-close-title = { -brand-short-name } の終了時に消去
history-clear-confirm = 消去
history-clear-on-close-confirm = 変更を保存
# On the button while the clear runs.
history-clearing = 消去中...
# The name of the menu of time ranges.
history-clear-range-label = 期間
history-clear-cancel = キャンセル

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = 1 時間以内
history-clear-range-two-hours = 2 時間以内
history-clear-range-four-hours = 4 時間以内
history-clear-range-today = { $time } 以降
history-clear-range-everything = すべて

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = 閲覧履歴とダウンロード履歴
history-clear-history-note = { -brand-short-name } は、訪れたサイトとダウンロードしたファイルの記録を消去します。
history-clear-cookies = Cookie とサイトデータ
history-clear-cookies-note = サイトからログアウトし、ショッピングカートは空になります。
history-clear-cache = 一時的にキャッシュされたファイルとページ
history-clear-cache-note = { -brand-short-name } は、サイトの読み込みを速くするために保存したページとファイルのコピーを削除します。
history-clear-forms = 保存されたフォームの入力履歴
history-clear-forms-note = { -brand-short-name } は、名前、メールアドレスなど、フォームに入力した内容を消去します。
history-clear-site-settings = サイトの設定
history-clear-site-settings-note = { -brand-short-name } は、サイトごとに変更した許可設定と設定を既定値に戻します。
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } は、この期間にサイトごとに変更した許可設定とズームを既定値に戻します。[すべて] を選択しない限り、その他のサイトの設定は残ります。
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = 対象の履歴
history-clear-scope-device = この端末の履歴
history-clear-scope-all = すべての端末の履歴
history-clear-scope-note = 履歴の一部は、他の端末に残ることがあります。
history-clear-everything-warning = { -brand-short-name } はチェックを入れたものをすべて消去します。この操作は取り消せません。

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = お知らせ
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = この端末は別の端末と同期していません
notices-pairing-refused = 別の端末のコードが使えませんでした。
notices-pairing-stopped = { -brand-short-name } は、別の端末のコードを探すのをやめました。
notices-pairing-enter-code = コードを再入力
notices-pairing-dismiss = 後で
notices-search-title = 検索エンジンが変更されました
notices-search-engine-removed = { $oldEngine } は { -brand-short-name } で利用できなくなりました。今後は { $newEngine } で検索します。
notices-search-settings-reset = { -brand-short-name } は検索設定を読み取れませんでした。今後は { $newEngine } で検索します。
notices-search-settings = 検索設定
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = 更新を完了するには、起動中のもう 1 つの { -brand-short-name } を閉じてください。
notices-update-other-copy-restart = このまま更新して再起動
notices-update-other-copy-dismiss = 後で
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = ツールバーにピン留め

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = 履歴
sidebar-markup-notes = Markup メモ
sidebar-close = サイドバーを閉じる
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = サイドバーの幅を変更

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = 元に戻す
# The button that closes the message.
undo-dismiss = 閉じる
