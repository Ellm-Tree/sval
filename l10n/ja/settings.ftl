# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = 設定
# The name of the list of categories, said by a screen reader.
settings-page-nav = 設定
# The search field's name and the words in it while it is empty.
settings-page-search = 設定を検索
# The name of the button that opens the user's Sval Card.
settings-page-card = あなたの { -brand-short-name } カード
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = 一致する設定はありません
settings-page-no-results-body = 入力内容を確認するか、別の語句を試してください。

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = 詳細設定

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = キャンセル
# Adds the item typed into a row that adds to a list.
settings-ui-add = 追加
# Beside a line that says what just changed.
settings-ui-undo = 元に戻す
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $total } 件中 { $shown } 件
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = { $category } に戻る

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = 一般
settings-pane-appearance = 外観
settings-pane-tabs = タブ
settings-pane-links = リンク
settings-pane-search = 検索とランチャー
settings-pane-downloads = ダウンロード
settings-pane-privacy = プライバシーと保護
settings-pane-browsing-data = 履歴とデータ
settings-pane-passwords = パスワード
settings-pane-sites = サイト
settings-pane-extensions = 拡張機能
settings-pane-agents = エージェント
settings-pane-devices = 同期と端末
settings-pane-keyboard = キーボードショートカット
settings-pane-about = { -brand-short-name } について
# A page that opens from History and data.
settings-pane-history = 履歴

## Headings over a group of a category's sections

settings-heading-accessibility = アクセシビリティ
settings-heading-blocking = ブロックと追跡
settings-heading-connections = 接続
settings-heading-warnings = 警告

## General: Default browser

settings-default-is = { -brand-short-name } は既定のブラウザーに設定されています。
settings-default-is-not = { -brand-short-name } は既定のブラウザーに設定されていません。
settings-default-keywords = 既定のブラウザー デフォルト 標準 確認 default browser check
settings-default-check-label = { -brand-short-name } の起動時に確認する
settings-default-check-description = 他のブラウザーが既定になっていた場合、{ -brand-short-name } が既定に戻すかどうかを尋ねます。

## General: New tabs

settings-new-tabs-label = 新しいタブ
settings-new-tabs-description = タブのない Workspace も、新しいタブから始まります。
settings-new-tabs-keywords = ホームページ ホーム 新しいタブ 新しいウィンドウ 空白 アドレス home page homepage new tab new window blank address
settings-new-tabs-open-with = 新しいタブに表示するページ
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } ホーム
settings-new-tabs-blank = 空白ページ
settings-new-tabs-custom = 指定したページ
settings-new-tabs-address = ページのアドレス
settings-new-tabs-favorites = { -brand-short-name } ホームにピンを表示する

## General: Confirmations

settings-confirmations-label = 確認
settings-confirmations-keywords = 終了 警告 確認 尋ねる タブ quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = { $key } で終了する前に確認する
settings-confirmations-many-tabs = 一度に多数のタブを開く前に確認する

## General: Sval's language, Website language and Spelling

settings-language-label = { -brand-short-name } の言語
settings-language-description = { -brand-short-name } のメニュー、メッセージ、通知に使う言語です。
settings-language-preferred = 言語
settings-language-keywords = 言語 ロケール 翻訳 日本語 language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } が { $language } をダウンロードしています ({ NUMBER($share, style: "percent") })。
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } は { $language } をダウンロードできませんでした。
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } は他の言語を読み込めませんでした。
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = 再試行
settings-website-language-label = ウェブサイトの言語
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = 複数の言語に対応したウェブサイトは、この一覧の最初の言語を使います。ウェブサイトが他の言語も代わりに使えるようにするには、[プライバシーと保護] › [フィンガープリント採取] で [すべての言語をサイトに伝える] をオンにしてください。
settings-website-language-keywords = 言語 ロケール ウェブサイト ページ language locale websites pages
settings-website-language-order = 言語 (優先順)
settings-website-language-add = 言語を追加
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = 言語を追加
settings-website-language-add-placeholder = 言語を検索
settings-website-language-add-none = 一致する言語はありません。
settings-spelling-label = スペルチェック
settings-spelling-keywords = スペルチェック スペル 辞書 spell check dictionary dictionaries
settings-spelling-installed = インストール済みの辞書
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = { -brand-short-name } に付属
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = { $name } を削除
settings-spelling-more = 他の辞書を入手

## General: Media

settings-media-pip-label = 動画にピクチャーインピクチャーボタンを表示する
settings-media-pip-description = ピクチャーインピクチャーでは、他のウィンドウより手前に表示され続ける小さなウィンドウで動画を再生します。
settings-media-pip-switching = タブを切り替えたときに、再生中の動画をピクチャーインピクチャーに移す
settings-media-drm-label = コピー保護された動画 (DRM) を再生する
settings-media-drm-description = Netflix などのストリーミングサービスでは、動画の再生に DRM が必要です。DRM をオンにすると、{ -brand-short-name } は Google の Widevine ソフトウェアをダウンロードします。
settings-media-keys-label = メディアキーで再生中のメディアを操作する
settings-media-keys-description = キーボードやヘッドセットの再生、一時停止、スキップのキーが、他のアプリを使っている間も { -brand-short-name } で機能します。

## Appearance: Theme

settings-theme-label = テーマ
settings-theme-description = { -brand-short-name } と、ダーク版のあるウェブサイトを、ライトとダークのどちらで表示するかを選択します。
settings-theme-follow-system = システムに合わせる
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Omarchy のテーマカラーを使用する
settings-theme-omarchy-description = { -brand-short-name } のウィンドウは、Omarchy テーマの背景色から始まり、各 Workspace の色へと変化します。
settings-theme-transparency-label = Workspace の透明度を表示する
settings-theme-transparency-description = この設定をオフにすると、この端末で { -brand-short-name } のウィンドウ、メニュー、ダイアログが不透明になり、{ -brand-short-name } のグラフィックチップ使用量が減ります。
settings-theme-manage = テーマを管理

## Appearance: Accessibility

settings-text-size-label = 文字サイズ
settings-text-size-description = { -brand-short-name } のウィンドウ、メニュー、ダイアログの文字の大きさを選択します。ウェブサイトの大きさは変わりません。
settings-text-size-keywords = 大きく 拡大 文字サイズ フォント アクセシビリティ bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = ズーム
settings-zoom-description = ウェブサイトはこの大きさで開きます。
settings-zoom-default = 既定のズーム
settings-fonts-label = フォント
settings-fonts-description = ウェブサイトが独自のフォントを指定していない場合に、このフォントとサイズが使われます。
settings-fonts-font = フォント
settings-fonts-size = サイズ
settings-fonts-more = その他のフォント設定
settings-colors-label = 色とリンク
settings-colors-description = コントラストを安定させるために、{ -brand-short-name } はすべてのウェブサイトをあなたが選んだ色で表示できます。
settings-colors-replace = ウェブサイトの色を自分の色に置き換える
settings-colors-replace-auto = システムがコントラストを上げるよう求めたときのみ
settings-colors-replace-never = しない
settings-colors-replace-always = 常に
settings-colors-choose = 色を選択...
settings-scrolling-label = スクロール
settings-scrolling-keywords = スムーズスクロール 自動スクロール スクロール smooth scrolling autoscroll
settings-scrolling-autoscroll-label = 自動スクロール機能を使用する
settings-scrolling-autoscroll-description = ページ上でマウスの中ボタンをクリックしてから、ポインターを動かしてスクロールします。
settings-keyboard-nav-label = ウェブページでのキーボード操作
settings-keyboard-nav-keywords = タブキー フォーカス カーソルキー キャレット 入力で検索 tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = テキストカーソルでページ内を移動する
settings-keyboard-nav-caret-description = 文書を編集するときと同じように、矢印キーでページのテキスト内をカーソルが移動します。
settings-keyboard-nav-find-typing = キー入力を始めたらすぐにページ内のテキストを検索する

## Search and Launcher

settings-search-before-label = 入力前の表示
settings-search-before-description = 入力を始める前に、最近使ったタブと一緒にランチャーに表示するものを選択します。
settings-search-before-keywords = アドレスバー ランチャー 空 よく見るサイト 最近 address bar launcher empty frequent sites recent
settings-search-before-frequent = よく見るサイト
settings-search-before-recent = 最近の検索
settings-search-engines-label = 検索エンジン
settings-search-engines-description = 別の検索エンジンで検索するには、ランチャーにその検索エンジンのキーワードを入力してから、検索語句を入力します。
settings-search-engines-keywords = 既定の検索エンジン 検索エンジン ショートカット キーワード default search engine shortcuts keywords
settings-search-engines-default = 既定の検索エンジン

## Downloads

settings-downloads-folder-label = ダウンロードの保存先
settings-downloads-folder-description = { -brand-short-name } はダウンロードをこのフォルダーに保存します。
settings-downloads-always-ask = ファイルごとに保存先を確認する
settings-file-types-label = ファイルとアプリ
settings-file-types-description = ファイルの種類ごと、およびメールリンクのように別のアプリを開くリンクごとに、{ -brand-short-name } の動作を選択します。
settings-file-types-other = その他の種類のファイル
settings-file-types-other-save = ファイルを保存する
settings-file-types-other-ask = ファイルを開くか保存するかを確認する

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = 安全な接続
settings-https-description = 安全な接続では、同じネットワーク上の他者がページを読み取ったり書き換えたりできません。安全な接続なしでサイトを読み込む前に確認する機能を、HTTPS-Only モードと呼びます。
settings-https-ask = 安全な接続のないサイトを読み込む前に確認する
settings-https-ask-every-window = すべてのウィンドウ
settings-https-ask-private = プライベートウィンドウのみ
settings-https-ask-never = しない
settings-https-ask-never-description = その場合も、{ -brand-short-name } は一部のサイトで安全な接続を使用します。
settings-https-exceptions = 安全な接続なしでの読み込みを許可したサイト
settings-dangerous-label = 危険なサイトとダウンロード
settings-dangerous-description = { -brand-short-name } は、既知の詐欺や有害なソフトウェアのリストと照らし合わせて、サイトとダウンロードを確認します。
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = これらのいずれかがオフになっていると、詐欺、有害なサイト、危険なダウンロードに対する保護が弱くなります。
settings-dangerous-sites = 危険なサイトと詐欺サイトをブロックする
settings-dangerous-downloads = 危険なダウンロードをブロックする
settings-dangerous-uncommon = 不要なソフトウェアや一般的でないソフトウェアについて警告する

## History and data: History

settings-history-label = 履歴
settings-history-description = { -brand-short-name } を閉じた後に記憶しておくものを選択します。
settings-history-remember = 履歴を記憶する
settings-history-custom = 選択したものだけを記憶する
settings-history-never = 履歴を一切記憶しない
settings-history-never-description = { -brand-short-name } は、訪れたページ、ダウンロード、検索ボックスやフォームへの入力内容を保存しなくなります。すでに保存されている履歴は、消去するまで残ります。
settings-history-choices-label = { -brand-short-name } が記憶するもの
settings-history-choices-description = { -brand-short-name } が閲覧、ダウンロード、検索、フォームの履歴を保存するかどうかを選択します。

## Privacy and protection: Advanced

settings-certificates-label = 証明書
settings-certificates-description = 証明書は、安全な接続が本物のウェブサイトにつながっていることを証明します。
settings-certificates-third-party-label = この端末にインストールされたルート証明書を信頼する
settings-certificates-third-party-description = セキュリティソフトウェアや職場は、安全な接続を検査するために独自の証明書をインストールします。
settings-proxy-label = プロキシー
settings-proxy-description = プロキシーは、職場が運用するものなど、{ -brand-short-name } とインターネットの間に入るサーバーです。

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = 更新のインストール
settings-help-label = ヘルプ
settings-help-docs = { -brand-short-name } のドキュメント
settings-help-privacy = プライバシーポリシー
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = Reddit の r/Sval
settings-help-bluesky = Bluesky の { -brand-short-name }
settings-import-export-label = インポートとエクスポート
settings-import-export-description = タブ、お気に入り、履歴を他のブラウザーから取り込んだり、他のブラウザーへ持ち出したりします。

## General: Battery and performance

settings-battery-label = バッテリーとパフォーマンス
settings-battery-keywords = バッテリーセーバー バッテリー 省電力 電源 電力 パフォーマンス ハードウェアアクセラレーション battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = バッテリーセーバーをオンにする
settings-battery-saver-description = バッテリーセーバーはバッテリーを長持ちさせます。バッテリーセーバーがオンの間、{ -brand-short-name } は高速な画面で描画するフレーム数を減らし、バックグラウンドのタブの動作を遅くし、Workspace を離れてから 30 分後にスリープさせます。
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = この端末がバッテリーで動作しているとき
settings-battery-saver-always = 常に
settings-battery-saver-never = しない
settings-battery-acceleration-label = ハードウェアアクセラレーション機能を使用する
settings-battery-acceleration-description = { -brand-short-name } は、この端末のグラフィックチップでページと動画を描画します。ページの表示がおかしい場合や動画がカクつく場合は、ハードウェアアクセラレーションをオフにして { -brand-short-name } を再起動してください。

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = バッテリーセーバーはオンです
settings-battery-notice-body = { -brand-short-name } は高速な画面で描画するフレーム数を減らし、バックグラウンドのタブの動作を遅くし、Workspace を離れてから 30 分後にスリープさせます。
settings-battery-notice-settings = バッテリーセーバーの設定
settings-battery-notice-off = 今はオフにする

## Appearance: Workspace panel

settings-panel-label = Workspace パネル
settings-panel-description = Workspace パネルは、タブとグループが置かれる場所です。
settings-panel-keywords = パネル サイド 左 右 端 ピン 行 panel side left right edge pins rows lines
settings-panel-side-label = ウィンドウ内の位置
settings-panel-side-left = 左
settings-panel-side-right = 右
settings-panel-side-failed = Workspace パネルを移動できませんでした。
settings-panel-reveal-label = 隠した Workspace パネルをウィンドウの端で表示する
settings-panel-reveal-description = ウィンドウの端にポインターを置いたままにすると、Workspace パネルが再び表示されます。
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Workspace パネルを隠している間は、端にポインターを置いたままにすることで、マウスでツールバーも使えます。
settings-panel-pins-rows = 表示するピンの行数

## Appearance: Workspace switcher

settings-switcher-label = Workspace スイッチャー
settings-switcher-description = スイッチャーは Workspace パネルの一番上にあり、Workspace を切り替えるために使います。
settings-switcher-keywords = スイッチャー ストリップ メニュー 名前 スクロール ワークスペース switcher strip menu names scroll workspaces
settings-switcher-show-as = Workspace の表示方法
settings-switcher-menu = メニュー
settings-switcher-menu-description = 現在の Workspace の名前が表示され、Workspace の一覧を開くボタンです。
settings-switcher-strip = ストリップ
settings-switcher-strip-description = すべての Workspace を横一列に並べます。
settings-switcher-names-label = ストリップ内の Workspace 名
settings-switcher-names-all = すべての Workspace
settings-switcher-names-current = 現在の Workspace のみ
settings-switcher-names-none = なし
settings-switcher-names-none-description = Workspace のアイコンにポインターを合わせると、Workspace の名前が表示されます。
settings-switcher-name-place-label = Workspace 名の位置
settings-switcher-name-place-below = アイコンの下
settings-switcher-name-place-beside = アイコンの横
settings-switcher-wheel-label = マウスやトラックパッドでストリップ上をスクロールしたときの動作
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = ストリップをスライド
settings-switcher-wheel-switch = Workspace を切り替え

## Appearance: Address bar and toolbar

settings-toolbar-label = アドレスバーとツールバー
settings-toolbar-keywords = アドレス ツールバー フローティング 全画面 address toolbar zero-g floating full screen
settings-toolbar-place-label = アドレスバーとツールバーの位置
settings-toolbar-place-above = ウィンドウの上部
settings-toolbar-place-above-description = アドレスバーとツールバーのボタンが、ウィンドウの上部に横一列に並びます。
settings-toolbar-place-panel = Workspace パネル内
settings-toolbar-place-panel-description = アドレスバーとツールバーのボタンが Workspace パネルの一番上に置かれ、ページがウィンドウの高さいっぱいに表示されます。
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Workspace パネルが隠れ、アドレスバーとサイトの操作ボタンが、ページ上部に浮かぶガラスのバーに表示されます。
settings-toolbar-fullscreen-autohide = 全画面表示でツールバーを隠す

## Appearance: Addresses in the address bar

settings-address-display-label = アドレスバーのアドレス表示
settings-address-display-keywords = アドレス ドメイン パス 完全 検索語句 address url domain path full search terms
settings-address-display-how-much = ページのアドレスを表示する範囲
settings-address-display-domain = サイト名
settings-address-display-path = サイトとパス
settings-address-display-full = 完全なアドレス
settings-address-display-search-terms = 検索結果ページでは、アドレスの代わりに検索語句を表示する

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = アドレスバーのボタン
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = すべてのサイトでアドレスバーに表示するボタンを選択します。[サイトの設定] メニューからボタンをピン留めすることもできます。
settings-address-pins-keywords = ピン留め ツールバー ボタン 削除 マークアップ カラーシフト クリーンなアドレス pin toolbar buttons javascript snip remove markup colorshift clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = 表示中のサイトの JavaScript をオンまたはオフにして、タブを再読み込みします。
settings-address-pin-remove = このサイトから削除
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = サイトの一部を、マイフィルターのルールとして、訪問するたびに毎回削除します。
settings-address-pin-snip = Snip
settings-address-pin-snip-description = 開いているページの一部を、再読み込みするまで取り除きます。
settings-address-pin-markup = Markup
settings-address-pin-markup-description = ページに ToDo、コメント、ハイライトを追加して共有します。
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = 表示中のサイトの見た目を、あなた向けに変更します。
settings-address-pin-clean-address = クリーンなアドレスをコピー
settings-address-pin-clean-address-description = サイトがリンクに追加する追跡コードを除いた、ページのアドレスをコピーします。

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = macOS の [透明度を下げる] 設定がオンになっています。
settings-transparency-system-windows = Windows の [透明効果] 設定がオフになっています。
settings-transparency-system-linux = デスクトップのハイコントラスト設定がオンになっています。
settings-transparency-unsupported-windows = 透明度には Windows 11 バージョン 22H2 以降が必要です。
settings-transparency-unsupported-linux = お使いの Linux デスクトップでは透明度が機能しません。
# settings-theme-transparency-label is off.
settings-transparency-off = この端末では透明度がオフになっています。

## Tabs: Idle tabs

settings-archive-label = 未使用のタブ
# "Archived Tabs" is a part of the History window.
settings-archive-description = どの端末でも使っていないタブは、Workspace から外れます。外れたタブは、[履歴] の [アーカイブしたタブ] にあります。
settings-archive-keywords = アーカイブ 未使用 タブ 自動で閉じる グループ スプリット しない archive idle tabs auto close unused groups splits never
settings-archive-tabs = Workspace の未使用のタブをアーカイブする
# A menu of the four times below follows this label.
settings-archive-tabs-after = タブを未使用とみなすまでの時間
settings-archive-tabs-after-12h = 12 時間
settings-archive-tabs-after-24h = 24 時間
settings-archive-tabs-after-7d = 7 日
settings-archive-tabs-after-30d = 30 日
settings-archive-groups-label = グループと Split 内のタブもアーカイブする
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = [アーカイブしない] に設定したタブは、Workspace に残ります。
# A menu of numbers of days follows this label.
settings-archive-keep = アーカイブしたタブの保持期間
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days = { $days } 日

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = 未使用の Peek をアーカイブする
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek を未使用とみなすまでの時間
settings-archive-peeks-after-hour = 1 時間
settings-archive-peeks-after-six-hours = 6 時間
settings-archive-peeks-after-day = 1 日
settings-archive-peeks-after-week = 1 週間

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = サテライト フィード 既読 隠す 投稿 satellite feeds rss atom read hide posts
settings-feeds-hide-read = RSS の投稿を読んだ後に隠す

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = タブと Workspace の切り替え
settings-tab-switching-keywords = タブ プレビュー ホバー 最近 スワイプ ワークスペース tab preview hover ctrl tab recent swipe workspaces
settings-tab-switching-preview-label = タブにポインターを合わせたときにプレビューを表示する
settings-tab-switching-preview-description = プレビューは、キーボードでタブに移動したときにも表示されます。
settings-tab-switching-recent-label = { $keys } で最近使ったタブに切り替える
settings-tab-switching-recent-description = 最初のキーを押したまま Tab をもう一度押すと、さらに前のタブに戻ります。オフの場合、{ $keys } は Workspace 内の次のタブに移動します。
settings-tab-switching-swipe-label = Workspace パネル上で横にスワイプして Workspace を切り替える
settings-tab-switching-swipe-description = 2 本指で左右にスワイプするか、マウスで横にスクロールすると、スワイプ 1 回につきウィンドウが Workspace 1 つ分移動します。マウスのメインホイールを使うには、Shift を押しながらスクロールしてください。

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = コマンド
settings-keyboard-column-shortcut = ショートカット
settings-keyboard-column-actions = 操作
# The buttons beside a shortcut.
settings-keyboard-change = 変更
settings-keyboard-cancel = キャンセル
settings-keyboard-clear = 消去
settings-keyboard-reset = リセット
# In a shortcut's place for a command that has none.
settings-keyboard-none = なし
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = オフ
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = { $command } の新しいショートカット
settings-keyboard-new-shortcut-placeholder = 新しいキーを押してください
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = { $command } の新しいクリック操作
settings-keyboard-new-click-placeholder = キーを押しながらここをクリックしてください
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = ショートカットに使えないキーです

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = 中クリックは新しいタブを開きます
settings-keyboard-click-menu = { $click } はコンテキストメニューを開きます
settings-keyboard-click-tab = { $click } は新しいタブを開きます
settings-keyboard-click-peek = { $click } は Peek を開きます
settings-keyboard-click-other = { $click } では Quick Peek を開けません

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = { $shortcut } を { $command } に移しますか？
settings-keyboard-conflict-body = { $shortcut } は { $other } のショートカットです。移すと、{ $other } のショートカットはなくなります。
settings-keyboard-conflict-ok = ショートカットを移す

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = すべてのショートカットをリセットしますか？
settings-keyboard-reset-all-body = 変更したすべてのショートカットが { -brand-short-name } の既定に戻ります。
settings-keyboard-reset-all-ok = すべてリセット
# The button that asks the question.
settings-keyboard-reset-all = すべてのショートカットをリセット
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = これらのショートカットは拡張機能が追加したものです。

## Links: Links from other apps

settings-links-apps-label = 他のアプリからのリンク
settings-links-apps-keywords = ピーク 外部リンク 警告 再読み込み 隔離 アーカイブ 未使用 peek external links warn reload isolated archive idle
settings-links-peek-label = 他のアプリからのリンクを Peek で開く
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek はアプリの上に小さなウィンドウで開き、どの Workspace にも属しません。ページを残すには、ページを Workspace で開いてください。
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = 他のアプリからのリンクは、最前面のウィンドウに新しいタブとして開きます。
settings-links-peek-warn-label = Peek のページが再読み込みされる前に警告する
settings-links-peek-warn-description = 隔離 Workspace のようにログイン状態が異なる Workspace で開くには、Peek のページを再読み込みする必要があります。ページに入力した内容は失われ、再度ログインが必要な場合があります。

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = ページ内のリンク
settings-links-pages-keywords = クイックピーク ピン 新しいタブ バックグラウンド フォーカス quick peek pins new tab background focus
settings-links-quick-peek-label = { $click } でリンクを Quick Peek で開く
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = リンクは、現在のタブの上に、タブのログイン状態で開きます。クリック操作を変更するには、[設定] › [キーボードショートカット] に移動してください。
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = このスイッチがオフの場合、{ $click } は { -brand-short-name } を使わないときと同じように動作します。
settings-links-pins-quick-peek = ピンのリンクが別のサイトに移動するか新しいタブを開く場合は、Quick Peek で開く
settings-links-switch-to-new-tabs = リンクを新しいタブで開いたら、その新しいタブに切り替える

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = ルールを作ると、他のアプリから開かれたサイトのリンクが、選択した Workspace に送られます。一致するリンクは、その Workspace のログイン状態で Peek に開き、Peek のボタンでページを Workspace に移せます。Peek がオフの場合、またはルールで [Peek を省略] がオンの場合、リンクは Workspace に新しいタブとして開きます。{ -brand-short-name } は最初に一致したルールを使います。
settings-links-rules-keywords = ルール 振り分け ドッキング ワークスペース rules routing dock workspace
settings-links-rules-empty-title = ルールはまだありません
settings-links-rules-empty-body = ルールを追加して、他のアプリから開かれたサイトのリンクを Workspace にドッキングします。
# The name of the list of rules.
settings-links-rules-list = ルール (優先順)
settings-links-rules-add = ルールを追加

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = サイト
settings-links-rule-kind-contains = アドレスに含む
# The name of the handle that drags a rule to another place.
settings-links-rule-move = ルール { $number } ({ $value }) を移動
settings-links-rule-edit = ルール { $number } を編集
settings-links-rule-edit-tooltip = ルールを編集
settings-links-rule-delete = ルール { $number } を削除
settings-links-rule-delete-tooltip = ルールを削除
settings-links-rule-deleted = ルール { $number } ({ $rule }) を削除しました。
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = このルールは適用されることがありません。
settings-links-rule-never-applies-why = 常にルール { $number } ({ $rule }) が先に一致します。
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = タブとして開く
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = 隔離: ここのサイトからは他の Workspace のログイン状態が見えません
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Workspace なし
settings-links-rule-no-workspace-peek = このルールの Workspace は削除されました。別の Workspace を選択しないと、リンクは Peek で開きます。
settings-links-rule-no-workspace-tab = このルールの Workspace は削除されました。別の Workspace を選択しないと、リンクは最前面のウィンドウに新しいタブとして開きます。

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = サイトまたはアドレスの一部
settings-links-form-add-name = ルールを追加
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = 一致条件
settings-links-form-open-in = 開く場所
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Workspace を選択
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (隔離)
settings-links-rule-skip-peek = Peek を省略
settings-links-form-save = 保存
settings-links-form-hint-site = notion.so のようなサイトを入力するか、アドレスを貼り付けてください。
settings-links-form-hint-contains = github.com/acme のように、アドレスの一部を入力してください。
settings-links-form-invalid-site = notion.so のようなサイトを入力するか、アドレスを貼り付けてください。
settings-links-form-invalid-contains = スペースを含まない 3 文字以上を入力してください。
settings-links-form-duplicate = ルール { $number } がすでに { $rule } を対象にしています。
settings-links-form-needs-workspace = Workspace を選択してください。
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = 他のアプリが { $value } または { $value } のサブドメインへのリンクを開くと、{ -brand-short-name } は { $workspace } としてログインした Peek でページを開きます。
settings-links-form-preview-site-tab = 他のアプリが { $value } または { $value } のサブドメインへのリンクを開くと、{ -brand-short-name } は { $workspace } に新しいタブとしてページを開きます。
settings-links-form-preview-site-skip = 他のアプリが { $value } または { $value } のサブドメインへのリンクを開くと、{ -brand-short-name } は通常の Peek ウィンドウを省略して、{ $workspace } に新しいタブとしてページを開きます。
settings-links-form-preview-contains-peek = 他のアプリがアドレスに “{ $value }” を含むリンクを開くと、{ -brand-short-name } は { $workspace } としてログインした Peek でページを開きます。
settings-links-form-preview-contains-tab = 他のアプリがアドレスに “{ $value }” を含むリンクを開くと、{ -brand-short-name } は { $workspace } に新しいタブとしてページを開きます。
settings-links-form-preview-contains-skip = 他のアプリがアドレスに “{ $value }” を含むリンクを開くと、{ -brand-short-name } は通常の Peek ウィンドウを省略して、{ $workspace } に新しいタブとしてページを開きます。
settings-links-form-isolated = { $workspace } は隔離されています。
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = 常にルール { $number } ({ $rule }) が先に一致するため、このルールは適用されることがありません。このルールを保存してから、ルール { $number } の上にドラッグすることはできます。
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
       *[other] これ以降、ルール { $numbers } は適用されなくなります。
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers }、{ $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words }{ $sentence }
settings-links-form-added = ルール { $number } を追加しました。
settings-links-form-saved = ルール { $number } を保存しました。

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = 保存済み。
settings-kagi-link-not-set = 未設定。
settings-kagi-link-refused = これは Kagi の Session Link ではありません。Kagi からリンクをコピーし直してください。
settings-kagi-signed-in = Kagi にログインしました。
settings-kagi-sign-in-opened = 開いたウィンドウで Kagi にログインしてください。
settings-kagi-sign-in = Kagi にログイン
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = 再確認
settings-kagi-link-lead = Kagi のプランに Privacy Pass がない場合は、Session Link を貼り付けると、プライベートウィンドウで検索できます。
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = 保存
settings-kagi-link-clear = 消去

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready = プライベートウィンドウ: Privacy Pass でログインしています。残り { $count } 回検索できます。
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = プライベートウィンドウ: 今月分の Privacy Pass 検索を使い切りました。{ $date } にリセットされます。
settings-kagi-private-unsupported-link = Kagi のプランに Privacy Pass が含まれていないため、プライベートウィンドウでは Session Link を使用します。
settings-kagi-private-unsupported = Kagi のプランに Privacy Pass が含まれていないため、プライベートウィンドウではログアウトした状態になります。
settings-kagi-private-link = プライベートウィンドウでは Session Link を使用します。
settings-kagi-private-waiting = Kagi から Privacy Pass 検索が届くと、プライベートウィンドウでログインします。

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = プライベートウィンドウは Privacy Pass で Kagi にログインします。Kagi が許可する回数は毎月決まっています。回数は { $date } にリセットされます。
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi の検索回数を使い切りました
settings-kagi-tokens-heading = 今月分のプライベートな Kagi 検索を使い切りました
settings-kagi-tokens-allowance = プライベートウィンドウは Privacy Pass で Kagi にログインします。Kagi が許可する回数は毎月決まっています。
settings-kagi-tokens-normal = 通常のウィンドウでは、引き続きいつもどおり Kagi で検索できます。

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = 広告とトラッカーのブロック
settings-blocking-description = { -brand-short-name } は、広告と、サイトからサイトへあなたを追いかけるトラッカーをブロックします。変更は、次にページを読み込んだときから適用されます。
settings-blocking-keywords = 広告 広告ブロック トラッカー フィルターリスト 許可したドメイン ads adblock trackers filter lists ublock allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = ブロックなし
settings-blocking-level-off-description = { -brand-short-name } の広告とトラッカーのブロックはオフです。
settings-blocking-level-balanced = バランス
settings-blocking-level-balanced-description = 広告とトラッカーをブロックします。サイトが正しく動作しなくなることはほとんどありません。
settings-blocking-level-strict = 厳格
settings-blocking-level-strict-description = ソーシャルメディアのボタンや詐欺サイトなど、さらに多くをブロックします。一部のサイトが正しく動作しなくなる可能性があります。
settings-blocking-level-custom = カスタム
settings-blocking-level-custom-description = { -brand-short-name } がブロックする広告とトラッカーのリストを自分で選び、独自のリストも追加できます。
# The name of the choice of level, and its four choices.
settings-blocking-level-label = ブロックレベル
settings-blocking-level-option-off = オフ
settings-blocking-level-option-balanced = バランス
settings-blocking-level-option-strict = 厳格
settings-blocking-level-option-custom = カスタム

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = [カスタム] になりました。[{ $level }] のリストから始めます。
settings-blocking-now-custom-added = [カスタム] になりました。[{ $level }] のリストから始めます。{ $host } を追加しました。
settings-blocking-list-added = { $host } を追加しました。
settings-blocking-change-failed = ブロックを変更できませんでした。
settings-blocking-switched = [{ $level }] に切り替えました。

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = [{ $level }] に切り替えますか？
settings-blocking-leave-custom-body =
    { $added ->
        [0] カスタムのリスト構成が [{ $level }] のリストに置き換わります。
       *[other] カスタムのリスト構成が [{ $level }] のリストに置き換わります。追加した { $added } 件のリストは削除されます。
    }
settings-blocking-leave-custom-ok = [{ $level }] を使用

## The filter lists, shown under Custom

settings-blocking-lists-heading = フィルターリスト
settings-blocking-lists-add = リストを追加
settings-blocking-lists-empty-title = リストはまだありません
settings-blocking-lists-empty-body = アドレスを指定してリストを追加するまで、何もブロックされません。
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = 自分で追加
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale = 今日はこのリストを読み込めませんでした。{ -brand-short-name } は { $days } 日前のコピーを使用しています。
settings-blocking-list-never-loaded = このリストを読み込めませんでした。このリストによるブロックはまだ行われていません。
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = このリストは別の端末で追加したものです。許可すると、{ -brand-short-name } がこの端末にリストをダウンロードします。
settings-blocking-list-allow = この端末で許可
settings-blocking-list-trusted-elsewhere = このリストは別の端末で信頼したものです。この端末でも信頼すると、リストがこの端末で信頼済みスクリプトレットを実行できるようになります。
# The label of the switch under a list the user added.
settings-blocking-list-trust = このリストを信頼する
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = このリストを信頼する: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = { $name } を削除
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } を削除しました。

## Adding a list by its address

settings-blocking-add-list-label = リストのアドレス
settings-blocking-add-list-name = フィルターリストを追加
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = リストがブロックするもの
settings-blocking-add-list-empty = フィルターリストのアドレスを貼り付けてください。
settings-blocking-add-list-not-https = https:// で始まるリストのアドレスを入力してください。
settings-blocking-add-list-known = このリストは { -brand-short-name } にすでに登録されています。下でリストをオンにしてください。
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } はこのアドレスからリストを取得し、リストのタイトルを名前にして、最新の状態に保ちます。リストは [{ $category }] に入ります。
settings-blocking-add-list-failed = このアドレスは、{ -brand-short-name } が追加できるリストではありません。

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = { $name } を信頼しますか？
settings-blocking-trust-warning = 信頼すると、リストの発行者は、あらゆるサイトで Cookie を設定し、ボタンをクリックし、応答を書き換えられるようになります。
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = 信頼すると、マイフィルターは、あらゆるサイトで Cookie を設定し、ボタンをクリックし、応答を書き換えられるようになります。
settings-blocking-trust-ok-filters = フィルターを信頼
settings-blocking-trust-ok-list = リストを信頼
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = 確認中に、別の端末でマイフィルターが変更されました。{ settings-blocking-trust-warning-filters }
settings-blocking-allow-title = { $name } を許可して信頼しますか？
settings-blocking-allow-body = このリストは別の端末で信頼されています。{ settings-blocking-trust-warning }信頼せずに許可すると、このリストはすべての端末で信頼されなくなります。
settings-blocking-allow-ok = 許可して信頼
settings-blocking-allow-untrusted = 信頼せずに許可

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = 許可したドメイン
settings-blocking-allowed-add = ドメインを追加
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } は、どのサイトを表示していても、この一覧にあるドメインからのものをすべて通します。1 つのサイトでブロックをオフにするには、[設定] › [サイト] に移動して、そのサイトを開いてください。
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = ブロックがオフのため、許可したドメインは現在効果がありません。{ settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = 許可したドメインはまだありません
settings-blocking-allowed-empty-body = ブロックによってサイトに必要なものが動かなくなったときに、ドメインを追加してください。
settings-blocking-allowed-remove = { $domain } を削除
settings-blocking-allowed-removed = { $domain } を削除しました。リストは再び { $domain } をブロックできます。
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = 追加済み
settings-blocking-allowed-add-label = ドメイン
settings-blocking-allowed-add-name = 許可するドメインを追加
settings-blocking-allowed-add-preview = { -brand-short-name } は、このドメインとその配下のアドレスへのリクエストを一切ブロックしません。
settings-blocking-allowed-add-empty = ドメインを入力するか、アドレスを貼り付けてください。
settings-blocking-allowed-add-invalid = cdn.example.com のようなドメインを入力してください。
settings-blocking-allowed-already = { $domain } はすでに許可されています。
settings-blocking-allowed-added = { $domain } を許可しました。

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = マイフィルター
settings-blocking-my-filters-trusted = マイフィルターが信頼済みスクリプトレットを使えるようにする
settings-blocking-my-filters-note = uBlock Origin の構文で、独自のルールを 1 行に 1 つずつ書いてください。{ -brand-short-name } は、あなたのルールをリストと併せて使用します。
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = ブロックがオフのため、マイフィルターは現在効果がありません。{ settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note }別の端末でルールが変更されたため、ルールが信頼済みスクリプトレットを実行できるようにするには、この端末でマイフィルターをもう一度信頼してください。
settings-blocking-my-filters-note-off-changed = ブロックがオフのため、マイフィルターは現在効果がありません。{ settings-blocking-my-filters-note }別の端末でルールが変更されたため、ルールが信頼済みスクリプトレットを実行できるようにするには、この端末でマイフィルターをもう一度信頼してください。
settings-blocking-my-filters-too-long = フィルターが長すぎて保存できません。
settings-blocking-my-filters-not-text = フィルターにはプレーンテキストしか保存できません。
settings-blocking-my-filters-saved = 保存しました。
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = マイフィルター
    .placeholder = 1 行に 1 ルール (例: ||ads.example.com^ や example.com##.banner)
settings-blocking-my-filters-save = 保存

## The section's Advanced switches

settings-blocking-page-rules = リストに従ってページの要素を隠し、サイトの修正を適用する
settings-blocking-trusted-scriptlets = uBlock Origin のリストと信頼したリストの信頼済みスクリプトレットを使用する

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = 広告
settings-blocking-category-trackers = トラッカー
settings-blocking-category-annoyances = 迷惑要素
settings-blocking-category-malware = 詐欺とマルウェア
settings-blocking-category-fixes = サイトの修正
settings-blocking-category-other = その他

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = フィンガープリント採取
settings-fingerprinting-description = フィンガープリント採取とは、画面サイズ、フォント、グラフィックなどの詳細情報から、サイトが Cookie を使わずに端末を識別する手法です。{ -brand-short-name } の保護は、あなたの端末を他の人の端末と同じように見せます。サイトが正しく動作しなくなることはほとんどありません。
settings-fingerprinting-keywords = フィンガープリント 指紋 厳格 fingerprinting rfp canvas webgl strict
settings-fingerprinting-windows-label = フィンガープリント採取防止
settings-fingerprinting-windows-all = すべてのウィンドウ
settings-fingerprinting-windows-private = プライベートウィンドウのみ
settings-fingerprinting-windows-off = オフ
settings-fingerprinting-strict-label = 厳格なフィンガープリント採取防止
settings-fingerprinting-restore = { -brand-short-name } の既定値に戻す
settings-fingerprinting-restored = { -brand-short-name } の既定値に戻しました。
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = 一部の設定が { -brand-short-name } の既定値と異なっています
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = このスイッチは { -brand-short-name } の既定値と異なっています。{ $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = 全 { $total } 件の厳格な設定をオンにします。保護が強くなりますが、正しく動作しなくなるサイトが増える可能性があります。
settings-fingerprinting-strict-all = 全 { $total } 件の厳格な設定がオンになっており、一部のサイトが正しく動作しなくなる可能性があります。
settings-fingerprinting-strict-some = 厳格な設定 { $total } 件中 { $on } 件がオンです。スイッチをオンにすると、すべての厳格な設定を使用します。
settings-fingerprinting-strict-some-off-one = 厳格な設定 { $total } 件中 { $on } 件がオンです。[{ $name }] はオフです。スイッチをオンにすると、すべての厳格な設定を使用します。
settings-fingerprinting-strict-some-off-two = 厳格な設定 { $total } 件中 { $on } 件がオンです。[{ $first }] と [{ $second }] はオフです。スイッチをオンにすると、すべての厳格な設定を使用します。
settings-fingerprinting-strict-some-on-one = 厳格な設定 { $total } 件中 { $on } 件がオンです。オンなのは [{ $name }] だけです。スイッチをオンにすると、すべての厳格な設定を使用します。
settings-fingerprinting-strict-some-on-two = 厳格な設定 { $total } 件中 { $on } 件がオンです。オンなのは [{ $first }] と [{ $second }] だけです。スイッチをオンにすると、すべての厳格な設定を使用します。

## Privacy and protection: Tracking

settings-tracking-label = 追跡
settings-tracking-keywords = 追跡 トラッキング クエリーパラメーター リダイレクト リファラー gpc global privacy control do not track dnt tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = 開くアドレスから追跡パラメーターを取り除く
settings-tracking-bounce = リダイレクトによる追跡をブロックする
settings-tracking-referrer-trim = 次に移動するサイトにページの完全なアドレスを送信しない

## Privacy and protection: Data breach warnings

settings-breaches-label = データ漏洩の警告
settings-breaches-keywords = 漏洩 流出 データ漏洩 breach pwned leak
settings-breaches-warn-label = 過去 1 年以内にデータ漏洩があったサイトについて警告する
settings-breaches-warn-description = { -brand-short-name } は、Have I Been Pwned の漏洩リストと照らし合わせてサイトを確認します。このリストは、この警告がオンの間だけ、{ -brand-short-name } が Mozilla からダウンロードします。

## History and data: Private windows

settings-private-label = プライベートウィンドウ
settings-private-keywords = プライベート 通知 ダウンロード 常に プライベートブラウジング private notifications downloads always private browsing mode
settings-private-always-label = 新しいウィンドウをすべてプライベートウィンドウとして開く
settings-private-always-description = プライベートウィンドウでは、お気に入りは使えますが、Workspace とピンは表示されません。すでに開いているウィンドウは変わりません。
settings-private-notifications-label = ウェブサイトがプライベートウィンドウから通知を送信できるようにする
settings-private-notifications-description = 通知はシステムによってプライベートウィンドウの外に表示され、ウィンドウを閉じた後もシステムに残ります。
settings-private-delete-downloads = プライベートウィンドウでダウンロードしたファイルを、ウィンドウを閉じたときに削除する

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = ブックマークレット
settings-bookmarklets-keywords = ブックマークレット お気に入り bookmarklet javascript favorites
settings-bookmarklets-run = お気に入りのブックマークレットを実行する

## Privacy and protection: Secure DNS

settings-dns-label = 安全な DNS
settings-dns-description = 訪れるすべてのサイトのアドレスを { -brand-short-name } がどのように調べるかを選択します。
settings-dns-keywords = リゾルバー 名前解決 dns doh trr dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = リゾルバー
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = 内部の名前
settings-dns-exceptions-description = これらのドメインは、自宅や職場のネットワーク上の名前のように、常にネットワークの DNS を使用します。

# The three ways to look sites up, each with the line under it.
settings-dns-network = ネットワークの DNS
settings-dns-network-description = 内部の名前、VPN、ルーターのフィルターと併用できます。調べたサイトはネットワークから見えます。
settings-dns-fallback = 暗号化 (フォールバックあり)
settings-dns-fallback-description = 下のリゾルバーを通じてサイトを調べ、失敗した場合はネットワークの DNS を使用します。
settings-dns-strict = 暗号化のみ
settings-dns-strict-description = 下のリゾルバーだけを通じてサイトを調べます。リゾルバーに接続できない場合、サイトは読み込まれません。

## History and data: Cookies and site data

settings-cookies-label = Cookie とサイトデータ
settings-cookies-keywords = クッキー サイトデータ ストレージ サードパーティ cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookie
settings-cookies-allow-all = すべての Cookie を許可
settings-cookies-partition = 各サイトの Cookie をそのサイト内に限定
settings-cookies-block-trackers = トラッカーの Cookie をブロック
settings-cookies-block-unvisited = 訪れたことのないサイトの Cookie をブロック
settings-cookies-block-other-sites = 他のサイトの Cookie をブロック
settings-cookies-block-all = すべての Cookie をブロック

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = どれでもない
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = 拡張機能を追加
settings-passwords-save = 保存
settings-passwords-adding = パスワードマネージャーの拡張機能を追加中...
settings-passwords-install-failed = 拡張機能をインストールできませんでした。{ -brand-short-name } は次回の起動時にもう一度試します。
settings-passwords-saved = 保存しました。
settings-passwords-failed = パスワードマネージャーを変更できませんでした。
settings-passwords-heading = パスワードマネージャー
settings-passwords-lead = { -brand-short-name } はパスワードを保存しません。お使いのパスワードマネージャーを選ぶと、{ -brand-short-name } がその拡張機能を追加します。

## Passwords: Security keys

settings-security-keys-heading = セキュリティキー
settings-security-keys-lead = ハードウェアセキュリティキーの PIN の設定、キーに保存されたパスキーの確認と削除、指紋の追加ができます。
settings-security-keys-open = セキュリティキーを管理

## About: Release candidates

settings-release-candidates-label = リリース候補版
settings-release-candidates-keywords = リリース候補 ベータ 更新 アップデート release candidate beta updates
settings-release-candidates-receive-label = リリース候補版の更新を受け取る
settings-release-candidates-receive-description = 各リリースを、正式に公開される前に試せます。どちらの場合も、通常のリリースは引き続き届きます。

## About: Advanced

settings-log-level-label = 診断ログのレベル
settings-log-level-keywords = ログ コンソール デバッグ 診断 log console debug diagnostics
settings-log-level-choose = { -brand-short-name } がブラウザーコンソールに書き出す量を選択します
settings-log-level-off = オフ
settings-log-level-error = エラー
settings-log-level-warn = 警告
settings-log-level-info = 情報
settings-log-level-debug = デバッグ
settings-log-level-all = すべて
settings-about-config-label = 高度な設定
settings-about-config-description = about:config の値を誤ると、{ -brand-short-name } が正しく動作しなくなる可能性があります。
settings-about-config-keywords = 高度な設定 設定 about:config preferences
settings-about-config-open = about:config を開く
settings-troubleshooting-label = トラブルシューティング情報
settings-troubleshooting-description = 問題を報告するときに共有できる、{ -brand-short-name } とこの端末の詳細情報を確認します。
settings-troubleshooting-keywords = トラブルシューティング サポート 診断 about:support troubleshooting support diagnostics
settings-troubleshooting-open = about:support を開く

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = ページ
settings-console-page-tooltip = ページ自身のスクリプトからのメッセージ
settings-console-extensions = 拡張機能
settings-console-extensions-tooltip = 拡張機能からのメッセージ
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = { -brand-short-name } 自身からのメッセージ
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = 1 つの拡張機能のメッセージを表示
settings-console-all-extensions = すべての拡張機能
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = 拡張機能 { $id }
