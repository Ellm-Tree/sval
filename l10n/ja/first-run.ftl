# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = { -brand-short-name } へようこそ
first-run-back = 戻る
first-run-later = セットアップをスキップ
first-run-quit = { -brand-short-name } を終了
first-run-continue = 続行
first-run-start-browsing = ブラウジングを始める
first-run-try-again = 再試行
first-run-cancel = キャンセル
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = セットアップの進行状況
# "Continue" is the label of first-run-continue.
first-run-step-failed = 何か問題が発生しました。[続行] をクリックして、もう一度試してください。

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = 言語
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = ダウンロードの進行状況
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } は { $language } をダウンロードできませんでした。

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = { -brand-short-name } へようこそ
first-run-intro-welcome-body = { -brand-short-name } の使い方を簡単にご紹介します。
first-run-intro-workspaces-heading = タブは Workspace の中にあります
first-run-intro-workspaces-body = Workspace には、取り組んでいることごとにタブとグループをまとめておけます。タブの上にあるスイッチャーで Workspace を切り替えます。Split を使えば、タブを並べて表示できます。
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = { $keys } を押してランチャーを開く
first-run-intro-launcher-body = 入力するだけで、ウェブの検索、すべての Workspace の開いているタブへの移動、コマンドの実行ができます。@ ショートカットを使うと、特定のサイトを検索できます。
first-run-intro-data-heading = あなたのデータはあなたのもの
first-run-intro-data-body = { -brand-short-name } は、企業があなたを追跡する手段をブロックします。タブはあなたが管理するストレージを通じて同期され、{ -brand-short-name } は個人データを一切収集しません。この端末の AI アシスタントが { -brand-short-name } を使えるのは、あなたが望んだ場合だけです。望まなければ、AI を完全にオフにできます。
first-run-intro-next = 次へ
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = 始める
first-run-intro-skip = スキップ

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = 新しいタブ
first-run-scene-work-name = 仕事
first-run-scene-work-tab-roadmap = 第 3 四半期の計画
first-run-scene-work-tab-inbox = 受信トレイ
# Two tabs shown side by side.
first-run-scene-work-split-review = デザインレビュー
first-run-scene-work-split-spec = 仕様書の下書き
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = リリース
first-run-scene-work-group-tab-press = プレスキット
first-run-scene-work-group-tab-status = ステータスページ
first-run-scene-home-name = 自宅
first-run-scene-home-tab-groceries = 買い物リスト
first-run-scene-home-tab-bill = 電気料金
first-run-scene-home-tab-recipes = 平日の晩ごはんレシピ
first-run-scene-home-group-name = 家庭菜園
first-run-scene-home-group-tab-seeds = 種の注文
first-run-scene-home-group-tab-tomato = トマトの育て方
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = リスボン旅行
first-run-scene-trip-tab-flights = 航空券
first-run-scene-trip-tab-apartment = アルファマのアパート
first-run-scene-trip-tab-tram = 28 番トラムの時刻表
first-run-scene-trip-group-name = グルメ
first-run-scene-trip-group-tab-pasteis = パステイス・デ・ベレン
first-run-scene-trip-group-tab-market = タイムアウトマーケット

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = リスボン
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = リス
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = リスボン アルファマのアパート
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = 28 番トラム · リスボンの路面電車
first-run-scene-launcher-suggestion-weather = リスボン 天気 5月
first-run-scene-launcher-suggestion-train = リスボン ポルト 電車
# What the picture types to search a map site.
first-run-scene-launcher-site-query = アルファマ

## The first step's question

first-run-question-heading = { -brand-short-name } を使うのは初めてですか？
first-run-question-new = { -brand-short-name } を初めて使います
first-run-question-new-detail = この端末で { -brand-short-name } をセットアップします。
first-run-question-join = 別の端末で { -brand-short-name } を使っています
first-run-question-join-detail = Workspace をこの端末に持ってきます。

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = 別の端末が同期しているフォルダーを選択してください
first-run-join-folder-body = { -brand-short-name } はそのフォルダーで Workspace を探します。
first-run-choose-folder = フォルダーを選択...
first-run-connect-smb = SMB サーバーに接続...
first-run-connect-webdav = WebDAV サーバーに接続...
first-run-connect-cloud = { $name } に接続...
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = { $where } を通じた同期を設定中...
first-run-connecting = { $where } に接続中...
# Shown above the place of the folder that was chosen.
first-run-connected-to = { $where } に接続しました
first-run-folder-chosen = フォルダーを選択しました
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = 変更
first-run-choose-another = 別のフォルダーを選択
first-run-send-report = レポートを送信...
first-run-start-new-instead = 新しく始める
first-run-start-syncing-here = ここで同期を始める
first-run-folder-empty = このフォルダーと同期している他の端末はありません。
first-run-folder-empty-icloud = このフォルダーと同期している他の端末はありません。この端末で iCloud Drive を設定したばかりの場合は、ファイルがまだダウンロード中の可能性があります。

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = WebDAV サーバーに接続
first-run-nextcloud-heading = Nextcloud に接続
first-run-smb-heading = SMB サーバーに接続
first-run-smb-host = サーバーのアドレス
# The name of a shared folder on the server.
first-run-smb-share = 共有フォルダー
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Shared
first-run-smb-user = ユーザー名
first-run-smb-password = パスワード
first-run-smb-connect = 接続
first-run-smb-choose = { $host } 上のフォルダーを選択
first-run-smb-not-kept = { -brand-short-name } はパスワードを保存できなかったため、フォルダーを使用しませんでした。

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = { $name } のフォルダーを選択
# Goes up to the folder that holds the one shown.
first-run-cloud-up = 戻る
first-run-cloud-new-folder = 新しいフォルダー...
first-run-cloud-folder-name = フォルダー名
first-run-cloud-create = 作成
first-run-cloud-use = このフォルダーを使用
first-run-cloud-loading = 読み込み中...
first-run-cloud-creating = “{ $name }” を作成中...
first-run-cloud-setting-up = { $name } を準備中...
first-run-cloud-empty = フォルダーがありません
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = フォルダーはまだありません。{ -brand-short-name } に見えるのは、{ -brand-short-name } が Google Drive に作成したフォルダーだけです。
first-run-cloud-sign-in-failed = { -brand-short-name } は { $name } にログインできませんでした。
first-run-cloud-not-kept = { -brand-short-name } は { $name } のログイン情報を保存できなかったため、フォルダーを使用しませんでした。

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = 別の端末に表示されたコードを入力してください
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = 別の端末で [設定] › [同期と端末] › [あなたの端末] に移動し、[端末を追加...] を選択してコードを表示してください。
first-run-code-label = コード
first-run-code-wrong = そのコードは使えませんでした。別の端末でコードを確認して、もう一度入力してください。
first-run-waiting-for-service = { $service } が別の端末から同期するのを待っています...
first-run-waiting = 別の端末を待っています...
first-run-waiting-note-service = 数分かかることがあります。別の端末も { $folder } に保存している必要があります。
first-run-waiting-note = 別の端末も { $folder } に保存している必要があります。
first-run-use-backup = バックアップから復元
first-run-join-backup-heading = バックアップキーを入力してください
first-run-join-backup-body = このキーは、同期を設定したときに { -brand-short-name } が表示したものです。パスワードマネージャーか、保存したファイルや印刷物の中からキーを探してください。
first-run-backup-label = バックアップキー
first-run-adopting = タブと設定を開いています...
first-run-joined = タブと設定の準備ができました。

## What is wrong with the folder, when joining fails

first-run-problem-gone = フォルダーがなくなっています。フォルダーがネットワークドライブや USB ドライブにある場合は、ドライブを接続し直してください。
first-run-problem-denied = { -brand-short-name } には、フォルダー内のファイルを変更する権限がありません。
first-run-problem-offline = { -brand-short-name } はフォルダーを読み取れません。フォルダーがネットワークドライブにある場合は、ネットワークに接続しているか確認してください。
first-run-problem-too-large = フォルダー内のファイルが大きすぎるため、{ -brand-short-name } はファイルを開けません。
first-run-problem-bug = { -brand-short-name } はタブと設定を開けません。これは { -brand-short-name } の問題です。問題を修正できるように、レポートを送信してください。

## Importing from another browser

first-run-import-heading = 他のブラウザーから情報を引き継ぐ
first-run-import-body = 開いているタブは Workspace に入ります。プロファイルやスペースはそれぞれ { -brand-short-name } の Workspace になります。ブックマークは { -brand-short-name } のお気に入りメニューに入ります。
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Arc カードも、Arc で過ごした年数と一緒に引き継がれます。カードはセットアップの完了後に見られます。

## The first Workspace

first-run-workspace-heading = 最初の Workspace に名前を付けてください
first-run-workspace-body = Workspace には、取り組んでいることごとにタブとグループをまとめておけます。
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = 既定の Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = 絵文字

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = 検索エンジンを選択してください
first-run-search-join-body = 別の端末で { $engine } を使っているため、{ -brand-short-name } はこの端末でも { $engine } を既定にしました。
first-run-search-detail-ddg = あなたを追跡しません。広告は検索語句だけに基づきます。
first-run-search-detail-startpage = Google の検索結果を、Google に追跡されずに利用できます。
first-run-search-detail-brave = Brave 独自の検索結果です。あなたのプロフィールを作成しません。
first-run-search-detail-kagi = 有料で広告なし。サイトの順位を上げ下げできます。
first-run-search-detail-google = 検索結果が最も豊富です。広告表示のためにあなたを追跡します。
first-run-search-detail-bing = Microsoft の検索です。広告表示のためにあなたを追跡します。
first-run-search-detail-ecosia = 利益を植樹に使います。
first-run-search-detail-qwant = ヨーロッパが拠点です。検索履歴を保存しません。
first-run-search-detail-perplexity = 情報源へのリンク付きの AI 回答です。
first-run-search-detail-wikipedia = Wikipedia だけを検索します。
first-run-search-kagi = Kagi にはアカウントが必要です。
first-run-search-kagi-sign-in = Kagi にログイン
first-run-search-kagi-open = 新しいウィンドウが開きました。そのウィンドウで Kagi にログインしてください。
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = もう一度開く
first-run-search-kagi-signed-in = Kagi にログインしました。
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Kagi にログインまたは登録してください。完了すると、このウィンドウは自動的に閉じます。

## How much to block

first-run-privacy-heading = { -brand-short-name } でどこまでブロックしますか？
first-run-privacy-off = ブロックなし
first-run-privacy-off-detail = サイトが要求する広告とトラッカーをすべて読み込みます。
first-run-privacy-balanced = バランス
first-run-privacy-balanced-detail = 広告とトラッカーをブロックします。ほとんどのサイトは通常どおり動作します。
first-run-privacy-strict = 厳格
first-run-privacy-strict-detail = Cookie のポップアップ、ソーシャルメディアのボタン、リンク内のトラッカーもブロックします。一部のサイトが正しく動作しなくなる可能性があります。
first-run-privacy-always-on = どれを選んでも、{ -brand-short-name } は詐欺サイトやマルウェアサイトについて警告します。

## The password manager

first-run-password-manager-heading = どのパスワードマネージャーを使っていますか？
first-run-password-manager-body = { -brand-short-name } はパスワードを保存しません。お使いのパスワードマネージャーを選ぶと、{ -brand-short-name } がその拡張機能をインストールします。
# The last choice, after the password managers' names.
first-run-password-manager-none = どれでもない
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = パスワード用の拡張機能はインストールされません。後で [設定] › [パスワード] › [パスワードマネージャー] から選択できます。

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = あと少しです
first-run-more-body = これらの設定は、後で [設定] から変更できます。
first-run-more-on = オン
first-run-more-off = オフ
first-run-more-panel-side-title = Workspace パネル
first-run-more-panel-side-text = Workspace パネルをウィンドウのどちら側に置くかを選択してください。
first-run-more-panel-side-left = 左
first-run-more-panel-side-right = 右
first-run-more-toolbar-title = アドレスバー
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = アドレスバーの位置を選択してください。Zero-G では、アドレスバーがページの上に浮かび、Workspace パネルが隠れます。
# The address bar goes above the page.
first-run-more-toolbar-above = 上
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = パネル
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI アシスタント
first-run-more-agents-text = この端末の AI アシスタントが { -brand-short-name } を使えるようにします。その場合も、アシスタントごとに最初にあなたの承認が必要です。
# A checkbox under the AI assistants setting.
first-run-more-tools = ウェブサイトが AI アシスタントにツールを提供できるようにする
first-run-more-tools-detail = ウェブサイトは、ストア内の検索や商品の比較といったツールをエージェントに提供できます。ウェブサイトごとに最初にあなたの承認が必要です。
first-run-more-default-browser-title = 既定のブラウザー
first-run-more-default-browser-text = { -brand-short-name } を既定のウェブブラウザーにします。
first-run-more-default-browser-yes = はい
first-run-more-default-browser-no = いいえ
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Workspace を他の端末と直接同期します。同じネットワーク内や Tailscale のようなプライベートネットワーク内では、変更が数秒以内に届きます。

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = ようこそ、{ $title }。
first-run-welcome-card = { -brand-short-name } へようこそ！これはあなたの { -brand-short-name } カードです。{ -brand-short-name } に参加した楽しい記念としてお持ちください。{ -brand-short-name } カードを気に入っていただけたら嬉しいです。ご意見がありましたら、ぜひフィードバックをお寄せください。
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = { -brand-short-name } へようこそ！これはあなたの { -brand-short-name } カードです。{ -brand-short-name } に参加した楽しい記念としてお持ちください。Arc をお使いだったので、Arc カードの内容を引き継ぎました。{ -brand-short-name } カードを気に入っていただけたら嬉しいです。ご意見がありましたら、ぜひフィードバックをお寄せください。
first-run-welcome-sync-new = タブは今のところ、この端末にのみ保存されています。
first-run-welcome-sync-join = Workspace は、選択したフォルダーを通じて別の端末と同期されます。
first-run-welcome-sync-here = Workspace は、選択したフォルダーを通じて同期されます。
first-run-welcome-set-up-sync = 同期を設定
first-run-welcome-importing = { -brand-short-name } が { $browser } から情報を取り込んでいます。
first-run-welcome-imported = { -brand-short-name } が { $browsers } から情報を取り込みました。

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = 端末間で共有するフォルダーを選択

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } カード
first-run-card-saved = ダウンロードフォルダーに { $file } として保存しました。
first-run-card-save-failed = 画像を保存できませんでした。
# The dialog's title.
first-run-card-dialog-title = あなたの { -brand-short-name } カード
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Arc の利用開始
first-run-card-fact-sval = { -brand-short-name } の利用開始
first-run-card-fact-next = 次の星
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = 開いているタブ
first-run-card-stat-favorites = お気に入り
first-run-card-stat-pins = ピン
first-run-card-stat-devices = 同期した端末
first-run-card-stat-rules = マイフィルターのルール
first-run-card-stat-blocked = この端末でブロックしたトラッカーと広告
# The button that saves the card's picture.
first-run-card-save = 画像を保存
first-run-card-done = 完了

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } は、入力したユーザー名とパスワードを受け付けませんでした。
first-run-remote-cloud-sign-in = { $name } は { -brand-short-name } のログインを受け付けませんでした。
first-run-remote-smb-denied-folder = { $host } はユーザー名とパスワードを受け付けましたが、このアカウントには選択したフォルダーへのアクセス権がありません。
first-run-remote-smb-denied-share = { $host } はユーザー名とパスワードを受け付けましたが、このアカウントには入力した共有フォルダーへのアクセス権がありません。
first-run-remote-cloud-denied = お使いの { $name } は、選択したフォルダーを { -brand-short-name } が開くことを許可していません。
first-run-remote-smb-gone-folder = { -brand-short-name } は、選択したフォルダーを { $host } で見つけられません。
first-run-remote-smb-gone-share = { -brand-short-name } は、入力した共有フォルダーを { $host } で見つけられません。
first-run-remote-cloud-gone-folder = { -brand-short-name } は、選択したフォルダーをお使いの { $name } で見つけられません。
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } は、お使いの { $name } にストレージを見つけられません。ブラウザーのタブで { $name } を開いてストレージを設定してから、もう一度試してください。
first-run-remote-cloud-refused = { $name } がエラー { $code } を返したため、{ -brand-short-name } はお使いの { $name } を開けませんでした。
first-run-remote-cloud-unreadable = { $name } から返された内容を読み取れなかったため、{ -brand-short-name } はお使いの { $name } を開けませんでした。
first-run-remote-cloud-setting-up = { $name } はまだストレージを準備中です。数分後にもう一度試してください。
first-run-remote-smb-unreachable = { -brand-short-name } は { $host } に接続できません。サーバーのアドレスを確認し、この端末がサーバーと同じネットワークにあることを確かめてください。
first-run-remote-cloud-unreachable = { -brand-short-name } は { $name } に接続できません。インターネット接続を確認してください。
first-run-remote-webdav-sign-in = { $host } は、入力したユーザー名とパスワードを受け付けませんでした。
first-run-remote-webdav-denied = { $name } は、{ -brand-short-name } がフォルダーを開くことを許可していません。
first-run-remote-webdav-gone = { -brand-short-name } は { $host } で WebDAV フォルダーを見つけられません。サーバーのアドレスを確認してください。
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } は、フォルダー “{ $folder }” を { $name } で見つけられません。
first-run-remote-webdav-not-webdav = { $host } は、入力したアドレスで WebDAV を提供していません。サーバーのアドレスを確認してください。
first-run-remote-webdav-certificate = この端末は、{ $host } が使用している証明書を信頼していません。
first-run-remote-webdav-refused = { $name } がエラー { $code } を返したため、{ -brand-short-name } はフォルダーを開けませんでした。
first-run-remote-webdav-unreachable = { -brand-short-name } は HTTPS で { $host } に接続できません。サーバーのアドレスとネットワーク接続を確認してください。
first-run-remote-nextcloud-gone = { -brand-short-name } は { $name } であなたのファイルを見つけられません。
first-run-remote-nextcloud-not-webdav = { -brand-short-name } は Nextcloud のフォルダーを開けませんでした。
first-run-remote-nextcloud-missing = { -brand-short-name } は { $host } で Nextcloud を見つけられません。サーバーのアドレスを確認してください。
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } は Nextcloud にログインできませんでした。
first-run-remote-make-refused = { $name } がエラー { $code } を返したため、{ -brand-short-name } はフォルダーを作成できませんでした。
first-run-remote-make-not-made = { $name } はその名前のフォルダーを作成できませんでした。別の名前を試してください。
first-run-remote-make-denied = { $name } は、{ -brand-short-name } がフォルダーを作成することを許可していません。
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = { -brand-short-name } が “{ $label }” を使用してよいか macOS に尋ねられたら、[常に許可] を選択してください。
