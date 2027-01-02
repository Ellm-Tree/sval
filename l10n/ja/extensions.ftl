# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = ウェブサイトからのインストール
extensions-install-warn = ウェブサイトが拡張機能をインストールしようとしたときに警告する
extensions-updates-heading = 拡張機能の更新
extensions-updates-wait = 拡張機能の更新をインストールするまで待つ日数
extensions-updates-wait-description = 待つことで、有害な更新が届く前に Mozilla がその更新を無効にする時間ができます。
extensions-empty-title = 拡張機能はまだありません
extensions-empty-body = インストールした拡張機能がこのリストに表示されます。
extensions-themes-empty-title = テーマはまだありません
extensions-themes-empty-body = インストールしたテーマがこのリストに表示されます。
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = ファイルから拡張機能をインストール
# The kind of file that dialog lists.
extensions-file-picker-filter = 拡張機能

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = 削除
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = { $name } を削除
extensions-other-add = 追加
# The button while the extension is being added.
extensions-other-adding = 追加中...
# The accessible name of extensions-other-add.
extensions-other-add-label = { $name } を追加
extensions-other-add-failed = { -brand-short-name } は { $name } を追加できませんでした。インターネット接続を確認して、もう一度試してください。

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = { $name } を削除しますか？
extensions-remove-body = { -brand-short-name } は { $name } とそのデータをこの端末から削除します。
extensions-remove-confirm = 削除
# The status line once the extension or theme is gone.
extensions-removed = { $name } を削除しました。

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = 拡張機能
# The tab's title while the page shows.
extensions-page-document-title = { $name } · 設定
# The heading of the page's first card.
extensions-page-general-card = 拡張機能
extensions-page-run = この拡張機能を実行する
extensions-page-private = プライベートウィンドウでの実行
extensions-page-private-description = { $name } はプライベートウィンドウでのあなたの操作を見ることができます
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = 実行しない
extensions-page-private-never-description = この拡張機能はプライベートウィンドウでは実行できません
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = 常に実行
extensions-page-private-always-description = { $name } はプライベートウィンドウで実行する必要があります
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = 実行する Workspace
extensions-page-workspaces-description = { $name } は、オンにした Workspace でのみ、タブのページを読み取って変更できます
extensions-page-workspaces-all-on = すべてオンにする
extensions-page-workspaces-all-off = すべてオフにする
# The row that opens the extension's own settings.
extensions-page-options = 拡張機能の設定
extensions-page-options-open = 開く
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = 拡張機能の設定
extensions-page-options-show = 設定を表示
extensions-page-options-private = { $name } はプライベートウィンドウでは実行できないため、拡張機能の設定は、プライベートではないウィンドウで設定を開いたときにのみ表示されます。
extensions-page-remove = { $name } を削除
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = 削除
extensions-page-remove-note = { $name } を削除すると、拡張機能とそのデータがこの端末から削除されます。

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = この拡張機能を自動的に更新する
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = 更新が待機中
extensions-page-update-installs-on = バージョン { $version } は { $date } にインストールされます
extensions-page-update-failed = { -brand-short-name } は更新をインストールできませんでした。後でもう一度試してください。
extensions-page-update-now = 今すぐ更新
extensions-page-check = この拡張機能の新しいバージョンを確認する
extensions-page-check-now = 今すぐ確認
extensions-page-check-checking = 確認中...
extensions-page-check-installed = { -brand-short-name } がバージョン { $version } をインストールしました
extensions-page-check-none = バージョン { $version } が最新です
extensions-page-check-failed = { -brand-short-name } は更新の確認またはインストールができませんでした。後でもう一度試してください。

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = 作者
extensions-page-fact-version = バージョン
extensions-page-fact-updated = 最終更新日
extensions-page-fact-homepage = ホームページ

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = 権限
# Under a permission the user can turn on or off.
extensions-page-permission-optional = 任意
extensions-page-permissions-empty-title = 権限なし
extensions-page-permissions-empty-body = { $name } は権限を要求していません。

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = { $name } を実行するサイト
extensions-page-sites-every = すべてのサイト
extensions-page-sites-except = 以下を除くすべてのサイト
extensions-page-sites-only = 以下のサイトのみ
extensions-page-sites-private-note = プライベートウィンドウでは、これらのサイトを変更できません。
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = { $site } を削除
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = { $name } を実行するサイト
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = { $name } を実行しないサイト
extensions-page-sites-add = 追加
extensions-page-sites-invalid = wikipedia.org のようなサイトを入力するか、アドレスを貼り付けてください。

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = この拡張機能のキーボードショートカット
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = 変更
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = なし
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = { $command } の新しいショートカット
extensions-shortcut-placeholder = 新しいショートカットを押してください
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { $shortcut } は { -brand-short-name } が使用しています
extensions-shortcut-used-by-extension = { $shortcut } は { $name } が使用しています
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] ⌘、⌥、⌃ のいずれかを押しながらキーを押してください
       *[other] Ctrl または Alt を押しながらキーを押してください
    }
extensions-shortcut-invalid = そのキーは { -brand-short-name } のショートカットに使用できません

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = パンくずリスト
# The round back button's tooltip and accessible name.
extensions-addons-back = 設定に戻る
# The link to Settings, beside the back button.
extensions-addons-crumb = 設定
extensions-addons-source = { -brand-short-name } は Mozilla のアドオンカタログを使用しているため、アドオンを探したりインストールしたりすると addons.mozilla.org が開きます。

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } はこの Workspace では利用できません
extensions-off-on-site = { $name } は { $site } でオフになっています

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } は { -brand-short-name } で期待どおりに動作しない可能性があります。{ $name } には現在の Workspace のタブしか見えません。
extensions-compat-remove = 削除
extensions-compat-keep = 残す

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = 他の端末に、この端末にない拡張機能があります。
extensions-sync-notice-themes = 他の端末に、この端末にないテーマがあります。
extensions-sync-notice-both = 他の端末に、この端末にない拡張機能とテーマがあります。
extensions-sync-notice-show-extensions = 拡張機能を表示
extensions-sync-notice-show-themes = テーマを表示
extensions-sync-notice-off = 今後表示しない
extensions-sync-remove-title = { $name } を削除しますか？
extensions-sync-remove-body-extension = すべての端末から削除しない限り、拡張機能は他の端末に残ります。
extensions-sync-remove-warning-extension = すべての端末から拡張機能を削除すると、拡張機能の同期された設定も削除されます。
extensions-sync-remove-body-theme = すべての端末から削除しない限り、テーマは他の端末に残ります。
extensions-sync-remove-here = この端末から削除
extensions-sync-remove-everywhere = すべての端末から削除

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } をインストールできませんでした: オフラインです。
extensions-password-manager-install-failed-download = { $name } をインストールできませんでした: ダウンロードに失敗しました。
extensions-password-manager-try-again = 再試行

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = アプリで [ファイル] › [インポート] (Windows と Linux では ⋯ › [インポート]) を選び、ファイルの書き出し元のブラウザーを選択します。
extensions-password-manager-import-bitwarden = ウェブ保管庫で [ツール] › [データをインポート] を選び、形式としてファイルの書き出し元のブラウザーを選択します。
extensions-password-manager-import-dashlane = Dashlane のウェブアプリで [データをインポート] を選びます。
extensions-password-manager-import-icloud = パスワードアプリで [ファイル] › [ファイルからパスワードを読み込む...] を選びます。
extensions-password-manager-import-keepassxc = [データベース] › [インポート...] › [CSV] を選び、列を確認します。
extensions-password-manager-import-lastpass = ウェブ保管庫で [詳細オプション] › [インポート] を選び、ファイルの書き出し元のブラウザーを選択します。
extensions-password-manager-import-nordpass = [設定] › [アイテムをインポート] を選び、ファイルの書き出し元のブラウザーを選択します。
extensions-password-manager-import-protonpass = 拡張機能で [設定] › [インポート] を選び、ファイルの書き出し元のブラウザーを選択します。

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = インストール済みの拡張機能
extensions-install-file = ファイルからインストール...
extensions-find-more = 他の拡張機能を探す
extensions-other-heading = 他の端末にあるもの
extensions-other-note = { -brand-short-name } は、この端末で追加したときにのみ、他の端末の拡張機能やテーマをインストールします。
extensions-themes-heading = テーマ
extensions-themes-find-more = 他のテーマを探す
