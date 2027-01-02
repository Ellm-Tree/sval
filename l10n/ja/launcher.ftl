# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = 開いているタブ
launcher-section-favorites =
    .label = ピンとお気に入り
launcher-section-history =
    .label = 履歴
launcher-section-suggestions =
    .label = 検索候補

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = 最近使ったタブ

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = よく見るサイト

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = 最近の検索

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = 電卓
launcher-section-convert =
    .label = 変換
launcher-section-date =
    .label = 日付
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = 検索
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = 最近の計算

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }、{ $workspace } 内
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name } コマンド

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = { $name } に移動
launcher-command-go-to-workspace-synonyms = workspace, switch, ワークスペース, 切り替え, 移動
launcher-command-go-to-workspace-description = この Workspace のタブをこのウィンドウに表示します
launcher-command-next-workspace = 次の Workspace
launcher-command-next-workspace-synonyms = switch workspace, forward, space, ワークスペース, 切り替え, 次, 進む
launcher-command-next-workspace-description = 一覧の次の Workspace をこのウィンドウに表示します
launcher-command-previous-workspace = 前の Workspace
launcher-command-previous-workspace-synonyms = switch workspace, back, space, ワークスペース, 切り替え, 前, 戻る
launcher-command-previous-workspace-description = 一覧の前の Workspace をこのウィンドウに表示します
launcher-command-new-workspace = 新しい Workspace
launcher-command-new-workspace-synonyms = add workspace, create workspace, space, ワークスペース, 追加, 作成, 新規
launcher-command-new-workspace-description = 新しいタブのまとまり用に、空の Workspace を作ります
launcher-command-rename-workspace = Workspace の名前を変更
launcher-command-rename-workspace-synonyms = edit workspace, name, colour, color, emoji, ワークスペース, 編集, 名前, 色, 絵文字
launcher-command-rename-workspace-description = この Workspace の名前、色、絵文字を変更します
launcher-command-move-tab = このタブを移動...
launcher-command-move-tab-synonyms = send tab, workspace, タブ, 移動, 送る, ワークスペース
launcher-command-move-tab-description = 表示中のタブを別の Workspace に送ります
launcher-command-rename-tab = このタブの名前を変更
launcher-command-rename-tab-synonyms = name, title, label, 名前, タイトル, ラベル
launcher-command-rename-tab-description = タブに自分で決めた名前を付けます
launcher-command-remove-tab-name = このタブの名前を削除
launcher-command-remove-tab-name-synonyms = clear name, reset name, undo rename, page title, use title, 名前, リセット, 元に戻す, タイトル
launcher-command-remove-tab-name-description = タブにページのタイトルを再び表示します
launcher-command-pin = このタブをピン留め
launcher-command-pin-synonyms = keep, stick, ピン, 固定
launcher-command-pin-description = タブを、すべての Workspace でタブの上に表示されるピンにします
launcher-command-pin-here = このタブをこの Workspace にピン留め
launcher-command-pin-here-synonyms = keep, stick, only here, this workspace, ピン, 固定, ここだけ, ワークスペース
launcher-command-pin-here-description = タブを、この Workspace だけでタブの上に表示されるピンにします
launcher-command-unpin = このピンをお気に入りに移動
launcher-command-unpin-synonyms = unpin, remove pin, favorite, ピン留めを外す, ピン, お気に入り
launcher-command-unpin-description = ピンをなくして、ページをお気に入りに残します
launcher-command-add-favorite = お気に入りに追加
launcher-command-add-favorite-synonyms = bookmark, star, favourite, save page, ブックマーク, お気に入り, スター, 保存
launcher-command-add-favorite-description = ページをお気に入りに保存します
launcher-command-manage-favorites = お気に入りを管理
launcher-command-manage-favorites-synonyms = bookmarks, organize, edit favorites, library, ブックマーク, お気に入り, 整理, 編集, ライブラリー
launcher-command-manage-favorites-description = 多数のお気に入りをまとめて移動、名前変更、削除します
launcher-command-copy-address = アドレスをコピー
launcher-command-copy-address-synonyms = url, link, copy link, アドレス, リンク, コピー
launcher-command-copy-address-description = ページのアドレスをクリップボードにコピーします
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = アドレスをコピーしました
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = アドレスをコピーしました
launcher-command-copy-clean-address = クリーンなアドレスをコピー
launcher-command-copy-clean-address-synonyms = url, link, copy link, clean link, strip, tracking, utm, アドレス, リンク, クリーン, 追跡, トラッキング
launcher-command-copy-clean-address-description = 追跡パラメーターを除いたページのアドレスをコピーします
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = クリーンなアドレスをコピーしました
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = クリーンなアドレスをコピーしました
launcher-command-copy-markdown-link = Markdown リンクをコピー
launcher-command-copy-markdown-link-synonyms = md, link, copy link, title, マークダウン, リンク, タイトル
launcher-command-copy-markdown-link-description = ページのタイトルとアドレスを Markdown リンクとしてコピーします
launcher-command-unload-tab = このタブをスリープさせる
launcher-command-unload-tab-synonyms = unload, memory, free up, suspend, discard, スリープ, メモリー, 解放, 休止
launcher-command-unload-tab-description = タブに戻るまで、タブのメモリーを解放します
launcher-command-keep-tab-loaded = このタブをスリープさせない
launcher-command-keep-tab-loaded-synonyms = keep loaded, never sleep, stay loaded, memory, background, スリープ, メモリー, バックグラウンド, 起こしたまま
launcher-command-keep-tab-loaded-description = { -brand-short-name } がこのタブをスリープさせないようにします
launcher-command-let-tab-unload = このタブのスリープを許可
launcher-command-let-tab-unload-synonyms = keep awake, keep loaded, sleep, memory, unload, スリープ, メモリー, 解放
launcher-command-let-tab-unload-description = メモリー節約のために { -brand-short-name } がこのタブをスリープさせられるようにします
launcher-command-duplicate = タブを複製
launcher-command-duplicate-synonyms = copy tab, clone, tab, タブ, 複製, コピー
launcher-command-duplicate-description = ページのコピーを新しいタブで開きます
launcher-command-archive = このタブをアーカイブ
launcher-command-archive-synonyms = put away, idle, later, アーカイブ, 片付ける, 後で
launcher-command-archive-description = タブを [履歴] › [アーカイブしたタブ] に移動します
launcher-command-reopen-tab = 閉じたタブを開き直す
launcher-command-reopen-tab-synonyms = undo close, restore tab, closed tab, 閉じたタブ, 復元, 元に戻す
launcher-command-reopen-tab-description = 最後に閉じたタブを開き直します
launcher-command-mute = タブをミュート
launcher-command-mute-synonyms = sound, audio, silence, quiet, 音, 音声, ミュート, 消音
launcher-command-mute-description = タブの音を消します
launcher-command-unmute = タブのミュートを解除
launcher-command-unmute-synonyms = sound, audio, 音, 音声, ミュート解除
launcher-command-unmute-description = タブの音を再び出します
launcher-command-reader-view = リーダービュー
launcher-command-reader-view-synonyms = reading, article, read, 読む, 記事, リーダー
launcher-command-reader-view-description = サイトの他の部分を除いて、記事だけを表示します
launcher-command-split-with = Split の相手を選択...
launcher-command-split-with-synonyms = tile, side by side, pane, split view, スプリット, 分割, 並べる, ペイン
launcher-command-split-with-description = タブを別のタブと並べて Split で表示します
launcher-command-close-split = Split を閉じる
launcher-command-close-split-synonyms = separate, unsplit, end split, スプリット, 分割, 解除, 分ける
launcher-command-close-split-description = Split を個別のタブに分けます
launcher-command-swap-panes = ペインを入れ替え
launcher-command-swap-panes-synonyms = reverse, flip, split, スプリット, 入れ替え, 反転
launcher-command-swap-panes-description = Split の 2 つのタブの左右を入れ替えます
launcher-command-toggle-panel = Workspace パネルの表示を切り替える
launcher-command-toggle-panel-synonyms = sidebar, panel, workspace panel, tabs, サイドバー, パネル, ワークスペース, タブ
launcher-command-toggle-panel-description = ウィンドウの横にあるタブの一覧を表示または隠します
launcher-command-enter-full-screen = 全画面表示にする
launcher-command-enter-full-screen-synonyms = fullscreen, presentation, 全画面, フルスクリーン, プレゼンテーション
launcher-command-enter-full-screen-description = ウィンドウを画面全体に広げます
launcher-command-exit-full-screen = 全画面表示を終了
launcher-command-exit-full-screen-synonyms = fullscreen, leave, restore, 全画面, フルスクリーン, 終了, 元に戻す
launcher-command-exit-full-screen-description = 画面全体に広げたウィンドウを元に戻します
launcher-command-create-markup = Markup を作成
launcher-command-create-markup-synonyms = markup, annotate, mark up, callouts, highlight, note, notes, comment, to-do, todo, feedback, マークアップ, 注釈, ハイライト, メモ, コメント, フィードバック
launcher-command-create-markup-description = このページのテキストをハイライトし、ToDo やコメントを付けます
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Markup メモ付きのリンクをコピーしました
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = このページはメモまたは返信が多すぎて共有できません
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } が 1 ページから共有できるのは、メモ { $notes } 件、返信 { $replies } 件までです。
launcher-command-exit-markup = Markup を終了
launcher-command-exit-markup-synonyms = markup, annotate, mark up, done, leave, マークアップ, 注釈, 完了, 終了
launcher-command-exit-markup-description = このページの Markup を終了します
launcher-command-enter-zero-g = Zero-G を開始
launcher-command-enter-zero-g-synonyms = zero g, zerog, floating address bar, immersive, distraction free, focus, glass, ゼロジー, フローティング, 没入, 集中
launcher-command-enter-zero-g-description = Workspace パネルを隠し、アドレスバーをページの上に浮かべます
launcher-command-exit-zero-g = Zero-G を終了
launcher-command-exit-zero-g-synonyms = zero g, zerog, floating address bar, leave, restore, toolbar, ゼロジー, フローティング, 終了, 元に戻す, ツールバー
launcher-command-exit-zero-g-description = ツールバーと Workspace パネルを Zero-G の前の状態に戻します
launcher-command-site-privacy = プライバシーとセキュリティ
launcher-command-site-privacy-synonyms = site, trackers, permissions, shield, protections, サイト, トラッカー, 許可設定, 保護, シールド
launcher-command-site-privacy-description = { -brand-short-name } がサイトでブロックしているものを確認し、サイトの保護を変更します
launcher-command-site-settings = サイトの設定
launcher-command-site-settings-synonyms = permissions, camera, microphone, location, notifications, media, autoplay, javascript, 許可設定, 権限, カメラ, マイク, 位置情報, 通知, メディア, 自動再生
launcher-command-site-settings-description = カメラや位置情報など、サイトが使えるものを選択します
launcher-command-style-site = このサイトを Colorshift...
launcher-command-style-site-synonyms = colorshift, style, boost, colors, dark mode, font, theme, appearance, カラーシフト, スタイル, 色, ダークモード, フォント, テーマ, 外観
launcher-command-style-site-description = サイトの色とフォントを変更します
launcher-command-clear-site-data = サイトデータを消去
launcher-command-clear-site-data-synonyms = cookies, sign out, forget site, クッキー, ログアウト, サイトを忘れる, 消去
launcher-command-clear-site-data-description = サイトの Cookie と保存されたデータを削除します
launcher-command-block-javascript = JavaScript をブロック
launcher-command-block-javascript-description = サイトでスクリプトが実行されないようにします
launcher-command-allow-javascript = JavaScript を許可
launcher-command-allow-javascript-description = サイトで再びスクリプトを実行できるようにします
launcher-command-javascript-synonyms = js, scripts, javascript, スクリプト
launcher-command-give-back = Workspace を返す
launcher-command-give-back-synonyms = agent, return control, エージェント, 返す, 操作
launcher-command-give-back-description = 操作を引き継いだエージェントに Workspace を返します
launcher-command-agent-settings = エージェントアクセスの設定
launcher-command-agent-settings-synonyms = agents, mcp, pairing, エージェント, ペアリング
launcher-command-agent-settings-description = エージェントアクセスをオンにし、AI アプリを接続し、ペアリング済みの各エージェントにできることを選択します
launcher-command-settings-general = 一般の設定
launcher-command-settings-general-description = { -brand-short-name } を既定のブラウザーに設定し、ホームページ、言語、パフォーマンスを変更します
launcher-command-settings-appearance = 外観の設定
launcher-command-settings-appearance-description = テーマ、ウィンドウのレイアウト、アドレスバー、ズーム、フォント、コントラストを変更します
launcher-command-settings-tabs = タブの設定
launcher-command-settings-tabs-description = 未使用のタブをアーカイブするタイミングと、タブの切り替え方を変更します
launcher-command-settings-links = リンクの設定
launcher-command-settings-links-description = 他のアプリからのリンクやページ内のリンクを開く場所を選択します
launcher-command-settings-search = 検索とランチャーの設定
launcher-command-settings-search-description = 検索エンジンと、ランチャーが提案するものを選択します
launcher-command-settings-downloads = ダウンロードの設定
launcher-command-settings-downloads-description = ファイルの保存先と、ファイルの種類ごとに開くアプリを選択します
launcher-command-settings-privacy = プライバシーと保護の設定
launcher-command-settings-privacy-description = 広告とトラッカーのブロック、フィンガープリント採取防止、安全な接続を変更します
launcher-command-settings-history = 履歴とデータの設定
launcher-command-settings-history-description = { -brand-short-name } が記憶するものを選択し、Cookie とサイトデータを消去します
launcher-command-settings-passwords = パスワードの設定
launcher-command-settings-passwords-description = パスワードマネージャーを選択し、セキュリティキーを管理します
launcher-command-settings-sites = サイトの設定一覧
launcher-command-settings-sites-description = 各サイトが使えるものを確認、変更します
launcher-command-settings-sync = 同期と端末の設定
launcher-command-settings-sync-description = Workspace を同期し、端末を確認します
launcher-command-settings-keyboard = キーボードショートカットの設定
launcher-command-settings-keyboard-description = { -brand-short-name } のキーボードショートカットを確認、変更します
launcher-command-settings-synonyms = preferences, options, 設定, 環境設定, オプション
launcher-command-downloads = ダウンロード
launcher-command-downloads-synonyms = files, downloaded, ファイル, ダウンロード済み
launcher-command-downloads-description = ダウンロードしたファイルを確認します
launcher-command-extensions = 拡張機能
launcher-command-extensions-synonyms = add-ons, addons, plugins, アドオン, プラグイン, 拡張
launcher-command-extensions-description = 拡張機能の追加、削除、設定を行います
launcher-command-new-peek = 新しい Peek ウィンドウ
launcher-command-new-peek-synonyms = Peek, throwaway, temporary, ピーク, 一時的, 使い捨て
launcher-command-new-peek-description = Workspace に残さないページ用に、空の Peek を開きます
launcher-command-private-window = 新しいプライベートウィンドウ
launcher-command-private-window-synonyms = incognito, private browsing, シークレット, プライベートブラウジング, プライベート
launcher-command-private-window-description = ウィンドウを閉じた後に履歴や Cookie を残さずにブラウジングします
launcher-command-print = 印刷
launcher-command-print-synonyms = printer, プリンター, プリント
launcher-command-print-description = ページをプリンターに送ります
launcher-command-save-pdf = PDF として保存
launcher-command-save-pdf-synonyms = pdf, export, エクスポート, 書き出し
launcher-command-save-pdf-description = ページを PDF として保存する設定で印刷プレビューを開きます
launcher-command-screenshot = スクリーンショットを撮影
launcher-command-screenshot-synonyms = capture, screen shot, キャプチャ, スクショ, 画面
launcher-command-screenshot-description = ページの全体または一部を画像として保存します
launcher-command-translate = テキストを翻訳
launcher-command-translate-synonyms = language, translation, 言語, 翻訳
launcher-command-translate-description = 入力または貼り付けたテキストを翻訳するタブを開きます
launcher-command-clear-history = 履歴を消去
launcher-command-clear-history-synonyms = delete history, forget, cache, cookies, 履歴, 削除, キャッシュ, クッキー, 忘れる
launcher-command-clear-history-description = 削除する履歴、Cookie、キャッシュを選択します
launcher-command-restart = { -brand-short-name } を再起動
launcher-command-restart-synonyms = reboot, relaunch, 再起動, リスタート
launcher-command-restart-description = { -brand-short-name } を閉じて、タブを保ったまま開き直します
launcher-command-inspect = ページを調査
launcher-command-inspect-synonyms = devtools, developer tools, inspector, 開発ツール, インスペクター, 調査
launcher-command-inspect-description = ページで開発ツールを開きます
launcher-command-view-source = ページのソースを表示
launcher-command-view-source-synonyms = source, html, ソース
launcher-command-view-source-description = ページの HTML を表示します
launcher-command-color-picker = カラーピッカー
launcher-command-color-picker-synonyms = colour, eyedropper, 色, スポイト
launcher-command-color-picker-description = ページ上の好きな場所から色を取得します
launcher-command-history = 履歴
launcher-command-history-synonyms = visited, past pages, archive, 訪問, 過去のページ, アーカイブ
launcher-command-history-description = 訪れたページを検索します

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Workspace を選択
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = タブを選択
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = タブ
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = 現在
launcher-choice-new-workspace = 新しい Workspace...
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = 新しい Workspace “{ $name }”...
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = 戻る
    .title = 戻る

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = 開く
launcher-hint-search = 検索
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = 新しいタブで開く
launcher-hint-search-new-tab = 新しいタブで検索
launcher-hint-switch-tab = タブに切り替え
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = { $workspace } に切り替え
launcher-hint-pin = ピンに移動
launcher-hint-favorite = お気に入りに移動
launcher-hint-run = 実行
launcher-hint-choose = 選択
launcher-hint-move-here = ここに移動
launcher-hint-split = Split
launcher-hint-create = 作成
# On the answer card, which Enter copies.
launcher-hint-copy = コピー
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = 使用

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = 選択
launcher-foot-open = 開く
launcher-foot-new-tab = 新しいタブ
launcher-foot-new-peek = 新しい Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Workspace を新しいウィンドウで開く
launcher-foot-split = Split
launcher-foot-split-with-tab = このタブと Split
launcher-foot-remove = 削除
launcher-foot-runs-anywhere = どこからでもこのコマンドを実行
launcher-foot-no-shortcut = ショートカットなし
launcher-foot-opens-list = 一覧を開く
launcher-foot-back = 戻る
launcher-foot-close = 閉じる
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = 他の形式
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = 最近の計算

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = コピー
    .aria-label = 答えをコピー
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = コピーしました
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = 式を最後まで入力すると答えが更新されます

# The small labels of the answer's other forms.
launcher-answer-form-hex = 16 進
launcher-answer-form-binary = 2 進
launcher-answer-form-fraction = 分数
# The answer rounded to two decimal places.
launcher-answer-form-rounded = 四捨五入
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = 指数
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = 週
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = 平日

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = 長さ
launcher-answer-kind-mass = 重さ
launcher-answer-kind-speed = 速度
launcher-answer-kind-angle = 角度
launcher-answer-kind-force = 力
launcher-answer-kind-temperature = 温度
launcher-answer-kind-timezone = タイムゾーン
launcher-answer-kind-data = データサイズ

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
       *[other] 日
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days = { $weeks } 週間と { $days } 日

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }、{ $agent } の Workspace 内
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = 検索、タブへの移動、コマンドの実行

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = ランチャー
launcher-keys-open = ランチャーを開く
launcher-keys-new-tab = 新しいタブで開く
launcher-keys-new-peek = Peek で開く
launcher-keys-split = このタブの隣に Split で開く

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = ヒント: <kbd>{ $key }</kbd> を押すと、検索、タブの切り替え、コマンドの実行ができます。

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = ランチャー
launcher-settings-note = 入力中にランチャーが一覧表示するものと、それぞれの行数を選択します。行をドラッグすると順序を変更できます。
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = { $section } の行数
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } は、入力内容を既定の検索エンジンに送信します。
# Under Sval Commands: what a command is.
launcher-settings-commands-note = [新しい Workspace] や [クリーンなアドレスをコピー] など、{ -brand-short-name } で実行できる操作です。
# The switch under Search suggestions.
launcher-settings-private = プライベートウィンドウでも検索候補を表示する
