# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = 許可
agents-ask-deny = 拒否
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = 記憶する対象
agents-ask-site = エージェント “{ $agent }” が { $site } を開こうとしています。
agents-ask-site-computer = エージェント “{ $agent }” が、この端末上のサービスである { $site } を開こうとしています。
agents-ask-site-network = エージェント “{ $agent }” が、ローカルネットワーク上の機器である { $site } を開こうとしています。
agents-ask-allow-all-sites = すべてのサイトを許可
agents-ask-downloads = エージェント “{ $agent }” が { $site } からファイルをダウンロードしようとしています。
agents-ask-downloads-always-allow = ダウンロードを常に許可
agents-ask-downloads-always-deny = ダウンロードを常に拒否
agents-ask-downloads-always-allow-site = { $site } からのダウンロードを常に許可
agents-ask-downloads-always-deny-site = { $site } からのダウンロードを常に拒否
agents-ask-uploads = エージェント “{ $agent }” が、この端末のファイルを { $site } にアップロードしようとしています。
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = [許可] では、これらのファイルだけを送信します。[常に許可] では、下で選んだ範囲に従い、{ $agent } が今後 { $folders } のファイルを確認なしで { $site } に送信できるようにもなります。隠しファイルは引き続き確認されます。今回 { $agent } が送信しようとしているファイル:
agents-ask-uploads-always-allow = アップロードを常に許可
agents-ask-uploads-always-deny = アップロードを常に拒否
agents-ask-uploads-always-allow-site = { $site } へのアップロードを常に許可
agents-ask-uploads-always-deny-site = { $site } へのアップロードを常に拒否
# The name of the choice between the two answers below.
agents-ask-uploads-covers = [常に許可] の範囲
agents-ask-uploads-folder-only = このフォルダーのみ
agents-ask-uploads-subfolders = このフォルダーとその中のフォルダー
agents-ask-devtools = エージェント “{ $agent }” が { $site } で開発ツールを使おうとしています。
agents-ask-devtools-detail = { $agent } は、{ $site } のページのコンソールメッセージとネットワーク通信を読み取り、それらのページでスクリプトを実行できるようになります。コンソールメッセージ、ネットワーク通信、スクリプトはいずれも、アカウント情報、ログインコード、あなたの入力内容に触れる可能性があります。{ -brand-short-name } はあなたの回答を記憶します。回答は [設定] › [エージェント] で変更できます。
agents-ask-devtools-detail-site = { $agent } は、{ $site } のページのコンソールメッセージとネットワーク通信を読み取り、それらのページでスクリプトを実行できるようになります。コンソールメッセージ、ネットワーク通信、スクリプトはいずれも、アカウント情報、ログインコード、あなたの入力内容に触れる可能性があります。{ -brand-short-name } は { $site } についてのあなたの回答を記憶します。回答は [設定] › [エージェント] で変更できます。
agents-ask-markup = エージェント “{ $agent }” が { $site } で Markup メモを読み取り、追加しようとしています。
agents-ask-remove-notes = エージェント “{ $agent }” が、自分で追加していない Markup メモを削除しようとしています。
agents-ask-remembered = { -brand-short-name } はあなたの回答を記憶します。回答は [設定] › [エージェント] で変更できます。
agents-ask-remembered-site = { -brand-short-name } は { $site } についてのあなたの回答を記憶します。回答は [設定] › [エージェント] で変更できます。

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
       *[other] { -brand-short-name } がすり替えられたファイルをブロックしました
    }
agents-files-replaced =
    { $count ->
       *[other] エージェント “{ $agent }” が { $files } を { $site } にアップロードしようとしました。{ -brand-short-name } がアップロードを確認した後に { $files } が別のファイルにすり替えられたため、{ -brand-short-name } はすり替えられたファイルをブロックしました。
    }
agents-files-replaced-settings = エージェントの設定
agents-files-replaced-dismiss = 閉じる

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = エージェント “{ $agent }” が { $site } からアプリを開こうとしています。
agents-ask-app-detail-named = { $site } が { $scheme } リンクを { $app } で開こうとしています。[許可] では、このリンクだけを開きます:
agents-ask-app-detail = { $site } が { $scheme } リンクを別のアプリで開こうとしています。[許可] では、このリンクだけを開きます:
agents-ask-app-always-allow = { $scheme } リンクを常に許可
agents-ask-app-always-deny = { $scheme } リンクを常に拒否
agents-ask-app-always-allow-site = { $site } からの { $scheme } リンクを常に許可
agents-ask-app-always-deny-site = { $site } からの { $scheme } リンクを常に拒否

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
       *[other] { $site } がエージェント “{ $agent }” に { $count } 個のツールを提供しています: { $tools }。{ $agent } がツールを見て使えるようにしますか？
    }
agents-ask-tools-more = { $site } がエージェント “{ $agent }” に { $count } 個のツールを提供しています: { $tools }、他 { $more } 個。{ $agent } がツールを見て使えるようにしますか？
agents-ask-tools-detail = これらのツールとその説明は { $site } が書いたものです。{ $site } の設定で確認が必要になっているものをツールが送信する前には、{ -brand-short-name } が引き続き確認します。
agents-ask-tool-call = エージェント “{ $agent }” が { $site } のツール “{ $tool }” を使おうとしています。
agents-ask-tool-call-detail = このツールは { $site } 自身のコードが実行し、{ $site } のあなたのアカウントでできることなら何でもできます。{ $site } によるツールの説明: { $description }
agents-ask-tool-call-detail-undescribed = このツールは { $site } 自身のコードが実行し、{ $site } のあなたのアカウントでできることなら何でもできます。{ $site } によるツールの説明: (説明なし)
agents-ask-tool-call-sends = ツールが送信する内容: { $sent }
agents-ask-tool-always-allow = “{ $tool }” を常に許可
agents-ask-tool-always-allow-site = { $site } の “{ $tool }” を常に許可
agents-ask-tools-always-deny = このサイトのツールを常に拒否
agents-ask-tools-always-deny-site = { $site } のツールを常に拒否

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = エージェント “{ $agent }” が次の内容を送信しようとしています:
agents-ask-writes-detail = ページ内でのクリックまたは入力により、これらのリクエストが送信されようとしています。許可しますか？
agents-ask-writes-detail-late = エージェントがクリックまたは入力したページが、エージェントの操作の完了後にこれらのリクエストを送信しようとしています。許可しますか？
# The last line of the list of requests.
agents-ask-writes-more = 他 { $count } 件
agents-ask-writes-always-allow = 書き込みを常に許可
agents-ask-writes-always-deny = 書き込みを常に拒否
agents-ask-writes-always-allow-sites = { $sites } での書き込みを常に許可
agents-ask-writes-always-deny-sites = { $sites } での書き込みを常に拒否

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = エージェント “{ $agent }” を { -brand-short-name } とペアリングしますか？
agents-pair-detail = エージェントには専用のウィンドウと Workspace が用意され、あなたが見ている間、その Workspace でブラウジングできます。
agents-pair-again = “{ $agent }” は以前ペアリングされていました。以前のセッションの Workspace と権限は保持されています。
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = 隔離
agents-pair-asked-isolated = { $agent } は隔離 Workspace を求めています。エージェントは、すべてのサイトからログアウトした状態で始めます。
agents-pair-asked-shared = { $agent } は共有 Workspace を求めています。エージェントは、すべてのサイトであなたのログイン状態を利用できます。
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = 代わりに、エージェントが私のログイン状態を使えるようにする
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = 代わりに Workspace を隔離して、エージェントがログアウトした状態で始めるようにする
agents-pair-deny = 拒否
agents-pair-allow = ペアリング

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = タスク: { $task }
agents-pair-fact-client = クライアント: { $client }
agents-pair-fact-dir = 起動フォルダー: { $dir }
agents-pair-fact-started = 開始: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } がこの Workspace を操作しています
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } がこの Workspace を操作しています。
agents-overlay-stopped = { $agent } を停止しました
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = { $agent } を停止しました。[再開] を押すまで、エージェントは操作できません。
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } があなたを待っています: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = このページは、あなたが人間であることの確認を求めています。操作を引き継いで確認してください。
agents-overlay-take = 操作を引き継ぐ
agents-overlay-take-tooltip = エージェントを一時停止して、この Workspace を自分で使います。終わったら、Workspace をエージェントに返してください。
agents-overlay-stop = エージェントを停止
agents-overlay-stop-label = { $agent } を停止
agents-overlay-stop-tooltip = エージェントを停止して、実行中の作業を終了します。[再開] を押すまで、エージェントは操作できません。
agents-overlay-resume = 再開
agents-overlay-resume-label = { $agent } を再開
agents-overlay-resume-tooltip = エージェントがこの Workspace で再び操作できるようにします。
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
       *[other] 控えめに動作: 各サイトで 1 秒あたり最大 { $rate } 回の操作
    }
agents-bar-you-control = あなたがこの Workspace を操作しています。
agents-bar-give-back = Workspace を { $agent } に返す
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = あなたがこの Workspace を操作しています。[Workspace を { $agent } に返す] はページの上にあります。

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = クリック中
agents-did-click = クリックしました
agents-doing-type = 入力中
agents-did-type = 入力しました
agents-doing-fill-form = フォームに入力中
agents-did-fill-form = フォームに入力しました
agents-doing-select-option = 選択肢を選択中
agents-did-select-option = 選択肢を選びました
agents-doing-press-keys = キーを押しています
agents-did-press-keys = キーを押しました
agents-doing-scroll = スクロール中
agents-did-scroll = スクロールしました
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = ページに応答中
agents-did-answer-dialog = ダイアログに応答しました
agents-doing-upload = ファイルをアップロード中
agents-did-upload = ファイルをアップロードしました
agents-doing-read-notes = Markup メモを読み取り中
agents-did-read-notes = Markup メモを読み取りました
agents-doing-add-note = Markup メモを追加中
agents-did-add-note = Markup メモを追加しました
agents-doing-reply-note = Markup メモに返信中
agents-did-reply-note = Markup メモに返信しました
agents-doing-remove-note = Markup メモを削除中
agents-did-remove-note = Markup メモを削除しました
agents-doing-list-requests = ネットワークリクエストを読み取り中
agents-did-list-requests = ネットワークリクエストを読み取りました
agents-doing-read-request = ネットワークリクエストを読み取り中
agents-did-read-request = ネットワークリクエストを読み取りました
agents-doing-read-page = ページを読み取り中
agents-did-read-page = ページを読み取りました
# The agent takes a screenshot.
agents-doing-screenshot = ページを確認中
agents-did-screenshot = ページを確認しました
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = ページを読み取り中
agents-did-read-new-page = ページを読み取りました
agents-doing-wait = ページを待機中
agents-did-wait = ページを待機しました
agents-doing-read-console = コンソールを読み取り中
agents-did-read-console = コンソールを読み取りました
agents-doing-run-script = スクリプトを実行中
agents-did-run-script = スクリプトを実行しました
agents-doing-read-styles = スタイルを読み取り中
agents-did-read-styles = スタイルを読み取りました
agents-doing-open-tab = タブを開いています
agents-did-open-tab = タブを開きました
agents-doing-navigate = ページに移動中
agents-did-navigate = ページに移動しました
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first }{ $second }

## Settings › Agents: agent access

agents-access-heading = エージェントアクセス
agents-access-switch = AI エージェントが { -brand-short-name } を使えるようにする
agents-status-off = AI エージェントは { -brand-short-name } に接続できません。
agents-status-on = オン。
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired = オン。{ $count } 個のエージェントがペアリング済みです。
agents-status-on-none = オン。ペアリング済みのエージェントはまだありません。
agents-problem = エージェントアクセスを開始できませんでした。
agents-problem-file = エージェントアクセスを開始できませんでした: { -brand-short-name } がペアリング済みエージェントの一覧を読み取れません。
agents-problem-directory = エージェントアクセスを開始できませんでした: { -brand-short-name } がエージェント用フォルダーを非公開にできません。
agents-page-tools-switch = サイトがエージェントにツールを提供できるようにする
agents-page-tools-description = サイトは、検索やカートへの追加といった操作を AI エージェントに提供できます。
agents-page-tools-description-off = サイトは、検索やカートへの追加といった操作を AI エージェントに提供できます。この設定を変更するには、エージェントアクセスをオンにしてください。
agents-tailnet-switch = tailnet 上の AI エージェントが { -brand-short-name } を使えるようにする
agents-tailnet-switch-off = この設定を変更するには、エージェントアクセスをオンにしてください。
agents-tailnet-switch-off-kept = { -brand-short-name } は Tailscale のログイン情報と設定を保持しています。この設定を変更するには、エージェントアクセスをオンにしてください。

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = すべてのエージェントの制限
agents-polite-rate-label = 控えめに動作するエージェントの速度制限
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = エージェントのオーバーレイで [控えめに動作] にチェックが入っている間、エージェントが 1 つのサイトで行う操作は 1 秒あたり最大この回数になります。
agents-polite-rate-error = 1 から 100 までの整数を入力してください。
agents-wait-label = エージェントがあなたの回答を待つ時間
agents-wait-description = エージェントが何かをしようとすると、{ -brand-short-name } が確認を表示し、エージェントはこの時間だけあなたの回答を待ちます。
#   $count (Number)
agents-wait-minutes = { $count } 分
agents-wait-hours = { $count } 時間
agents-retention-label = 使われていないエージェントの Workspace を削除
agents-retention-description = どのセッションもエージェントの Workspace をこの期間使わなかった場合、{ -brand-short-name } は Workspace とその中のタブを削除します。
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days = { $count } 日後
agents-retention-never = しない
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = WebDriver が Workspace の Cookie を使えるようにする
agents-webdriver-cookies-description = { -brand-short-name } は、WebDriver が開くタブに、Cookie が別になった専用の Workspace を用意します。この設定をオンにすると、WebDriver のスクリプトがあなたのログイン状態を利用できます。

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = 未接続。
agents-client-connected = 接続済み。
agents-client-changed = このアプリには、あなたが変更した { -brand-short-name } の項目があります。[接続] を押すと、その項目が置き換えられます。
agents-client-moved = このアプリは、移動済みの { -brand-short-name } を指しています。[接続] を押すと、アプリの項目が更新されます。
agents-client-broken = このアプリは、この端末にない { -brand-short-name } を指しています。[修正] を押すと、アプリがこの { -brand-short-name } を指すようになります。
agents-client-missing = この端末に見つかりません。
agents-client-unreadable = { -brand-short-name } はこのアプリの設定を読み取れないため、設定をそのままにします。
agents-client-connect = 接続
agents-client-connect-label = { $app } を接続
agents-client-disconnect = 接続を解除
agents-client-disconnect-label = { $app } の接続を解除
agents-client-fix = 修正
agents-client-fix-label = { $app } を修正
agents-client-not-changed = { -brand-short-name } は { $app } の設定を変更できませんでした。下のパスまたは JSON を使って、{ -brand-short-name } を手動で追加してください。
agents-client-claude-code-connected = Claude Code を接続しました。{ -brand-short-name } を使うには、Claude Code の新しいセッションを開始してください。
agents-client-claude-code-disconnected = Claude Code の接続を解除しました。{ -brand-short-name } を使わせないようにするには、Claude Code の新しいセッションを開始してください。
agents-client-claude-desktop-connected = Claude Desktop を接続しました。{ -brand-short-name } を使うには、Claude Desktop を終了して開き直してください。
agents-client-claude-desktop-disconnected = Claude Desktop の接続を解除しました。{ -brand-short-name } を使わせないようにするには、Claude Desktop を終了して開き直してください。
agents-client-chatgpt-connected = ChatGPT デスクトップアプリと Codex を接続しました。{ -brand-short-name } を使うには、ChatGPT アプリまたは Codex を再起動してください。
agents-client-chatgpt-disconnected = ChatGPT デスクトップアプリと Codex の接続を解除しました。どちらにも { -brand-short-name } を使わせないようにするには、ChatGPT アプリと Codex を再起動してください。
agents-client-cursor-connected = Cursor を接続しました。{ -brand-short-name } を使うには、Cursor を再起動してください。
agents-client-cursor-disconnected = Cursor の接続を解除しました。{ -brand-short-name } を使わせないようにするには、Cursor を再起動してください。
agents-client-mistral-connected = Mistral Vibe を接続しました。{ -brand-short-name } を使うには、Vibe の新しいセッションを開始してください。
agents-client-mistral-disconnected = Mistral Vibe の接続を解除しました。{ -brand-short-name } を使わせないようにするには、Vibe の新しいセッションを開始してください。
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME は新しいウィンドウをすべて前面に表示するため、AI アプリが { -brand-short-name } を起動すると、{ -brand-short-name } が作業中のウィンドウの上に開きます。{ -brand-short-name } を作業中のウィンドウの後ろに留めるには、{ $command } を実行してください。
# Shown on a Copy button once it has copied.
agents-copied = コピーしました
agents-copy-failed = コピーできませんでした。テキストは選択されています。

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = ペアリング済みのエージェントはまだありません
agents-list-empty-body = ペアリングしたエージェントがこのリストに表示されます。
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces = { $count } 個の Workspace。
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] このエージェントにサイトルールはありません。
       *[other] このエージェントには { $count } 件のサイトルールがあります。
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    その他のサイトでは、[ページを開く] は{ $open ->
        [allow] 許可
        [deny] 拒否
       *[ask] 確認
    }、[変更を加える] は{ $changes ->
        [allow] 許可
        [deny] 拒否
       *[ask] 確認
    }です。
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    その他のサイトでは、[ページを開く] は{ $open ->
        [allow] 許可
        [deny] 拒否
       *[ask] 確認
    }、[変更を加える] は{ $changes ->
        [allow] 許可
        [deny] 拒否
       *[ask] 確認
    }、[サイトツール] は{ $tools ->
        [off] オフ
        [on] オン
       *[ask] 確認
    }です。
# A link to the agent's page.
agents-row-permissions = 権限
agents-row-permissions-label = { $agent } の権限
agents-row-unpair = ペアリングを解除
agents-row-unpair-label = { $agent } のペアリングを解除
# The agent page's Back button, which names the category it goes back to.
agents-page-back = エージェント
# The window's title while an agent's page shows.
agents-page-title = { $agent } · 設定
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = 権限
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = ペアリングを解除
agents-page-unpair-note = ペアリングを解除すると、エージェントの接続が切れ、エージェントの権限が削除されます。
agents-page-unpair = { $agent } のペアリングを解除
agents-unpair-title = { $agent } のペアリングを解除しますか？
agents-unpair-body = { $agent } の接続はすぐに切れ、{ -brand-short-name } はエージェントの権限を削除します。{ -brand-short-name } を再び使うには、エージェントがもう一度ペアリングする必要があります。
agents-unpair-ok = ペアリングを解除
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [1] このエージェントの Workspace と、その中のタブも削除する
       *[other] このエージェントの { $count } 個の Workspace と、その中のタブも削除する
    }
agents-unpaired = { $agent } のペアリングを解除しました。エージェントの接続は切断されました。
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = 名称未設定の Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = 確認
agents-setting-allow = 許可
agents-setting-deny = 拒否
agents-every-site = すべてのサイト
agents-every-site-note = 下に独自のルールがあるサイトは、そのルールで変更されている設定についてはルールに従います。
agents-open-name = ページを開く
agents-open-every-label = すべてのサイトでページを開く
agents-open-every-ask = エージェントが初めてサイトを開くときに { -brand-short-name } が確認し、あなたの回答がそのサイト独自のルールになります。
agents-open-every-allow = エージェントは確認なしでサイトのページを開いて読み取ります。ただし、この端末上のサービスと、ローカルネットワーク上の他の機器は除きます。
agents-open-every-deny = エージェントは、独自のルールがないサイトを開けません。
agents-changes-name = 変更を加える
agents-changes-every-label = すべてのサイトで変更を加える
agents-changes-every-ask = エージェントがサイトでフォームを送信したり、その他の変更を加えたりする前に、{ -brand-short-name } が確認します。
agents-changes-every-allow = エージェントは確認なしでサイトのフォームを送信し、その他の変更を加えます。
agents-changes-every-deny = エージェントは、サイトでフォームを送信したり、その他の変更を加えたりできません。
agents-tools-heading = サイトツール
agents-tools-label = このエージェントのサイトツール
agents-tools-off = オフ
agents-tools-ask = 確認
agents-tools-on = オン
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = オフ: このエージェントには、どのサイトのツールも見えません。{ -brand-short-name } は、このエージェントのサイトごとの設定と記憶したツールを保持します。
agents-tools-ask-note = 確認: このエージェントがツールを呼び出すたびに、{ -brand-short-name } が事前に確認します。下のサイト独自のルールで、そのサイトのツールを許可またはブロックできます。
agents-tools-on-note = オン: ツールの呼び出しは、サイトのアクセスレベルに従います。記憶したツールは確認なしで実行されます。下のサイト独自のルールで、そのサイトのツールを許可またはブロックできます。
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = サイトが提供するツールをこのエージェントが使えるようにするには、[サイトがエージェントにツールを提供できるようにする] をオンにしてください。
agents-tools-hint-go = [設定] › [エージェント] に移動
agents-notes-heading = Markup メモ
agents-notes-remove-label = エージェントが追加していないメモの削除
agents-notes-remove-what = あなた、他の人、他のエージェントが追加したメモを、エージェントが削除できるかどうか。

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = 独自のルールがあるサイト
agents-rules-add = サイトを追加
agents-rules-empty-title = サイトルールはまだありません
agents-rules-empty-body = { -brand-short-name } の確認に対するあなたの回答が、ルールとしてここに表示されます。
agents-rules-search = サイトルールを検索
# The name of the choice of which rules the list shows.
agents-rules-filter = 表示
agents-rules-filter-all = すべてのルール
agents-rules-filter-open-allowed = [ページを開く] が許可
agents-rules-filter-open-denied = [ページを開く] が拒否
agents-rules-filter-changes-allowed = [変更を加える] が許可
agents-rules-filter-changes-denied = [変更を加える] が拒否
agents-rules-filter-files = ファイル、開発ツール、アプリのルールあり
agents-rules-filter-tools = サイトツールが許可
#   $query (String) - What the user typed in the search.
agents-rules-no-match = “{ $query }” に一致するルールはありません。
agents-rules-none-of-kind = この種類のルールはありません。
agents-rules-clear = クリア
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = さらに { $count } 件表示
# A mark on a rule the user added since the page opened.
agents-rule-just-added = 追加済み
# Opens a rule's settings.
agents-rule-change = ルールを変更
agents-rule-label = { $site } のルール
agents-rule-remove = ルールを削除
agents-rule-remove-label = { $site } のルールを削除
agents-rule-removed = { $site } のルールを削除しました。今後は既定の設定が適用されます。
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = { $site } のルールを削除しました。今後は { $parent } のルールが適用されます。
agents-not-saved = { -brand-short-name } はその変更を保存できませんでした。

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = エージェントにできること: { $can }。
agents-rule-summary-cannot = エージェントにできないこと: { $cannot }。
agents-rule-summary-both = エージェントにできること: { $can }。できないこと: { $cannot }。
agents-rule-can-open = サイトのページを開く
agents-rule-cannot-open = サイトのページを開く
agents-rule-can-changes = 変更を加える
agents-rule-cannot-changes = 変更を加える
agents-rule-can-download = ファイルをダウンロードする
agents-rule-cannot-download = ファイルをダウンロードする
agents-rule-can-upload = { $count } 個のフォルダーからアップロードする
agents-rule-cannot-upload = ファイルをアップロードする
agents-rule-can-devtools = 開発ツールを使う
agents-rule-cannot-devtools = 開発ツールを使う
agents-rule-can-markup = Markup メモを使う
agents-rule-cannot-markup = Markup メモを使う
agents-rule-can-apps = 他の { $count } 個のアプリを開く
agents-rule-cannot-apps = 他の { $count } 個のアプリを開く
agents-rule-cannot-any-app = 他のアプリを開く
agents-rule-can-tools = サイトツールを使う
agents-rule-cannot-tools = サイトツールを使う
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } は、このサイトのツールを { $count } 個記憶しています。

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    すべてのサイトと同じ ({ $answer ->
        [allow] 許可
        [deny] 拒否
       *[ask] 確認
    })
agents-rule-open-what = エージェントがサイトのページを開いて読み取れるかどうか。
agents-rule-open-label = { $site } でページを開く
agents-rule-changes-what = エージェントがサイトでフォームを送信し、その他の変更を加えられるかどうか。
agents-rule-changes-label = { $site } で変更を加える
agents-rule-downloads-name = ダウンロード
agents-rule-downloads-what = エージェントがサイトのファイルをこの端末に保存できるかどうか。
agents-rule-downloads-label = { $site } でのダウンロード
agents-rule-uploads-name = アップロード
agents-rule-uploads-what = エージェントがこの端末のファイルをサイトに送信できるかどうか。
agents-rule-uploads-label = { $site } へのアップロード
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from = { $count } 個のフォルダーから許可
agents-rule-devtools-name = 開発ツール
agents-rule-devtools-what = エージェントがサイトのページのコンソールメッセージとネットワーク通信を読み取り、それらのページでスクリプトを実行できるかどうか。
agents-rule-devtools-label = { $site } での開発ツール
agents-rule-markup-name = Markup メモ
agents-rule-markup-what = エージェントがサイトのページのメモを読み取り、メモと返信を追加し、ToDo を完了にし、エージェント自身のメモを削除できるかどうか。
agents-rule-markup-label = { $site } での Markup メモ
agents-rule-apps-name = アプリ
agents-rule-apps-what = エージェントがサイトのリンクを Zoom などの別のアプリで開けるかどうか。
agents-rule-apps-label = { $site } でのアプリ
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count = { $count } 個のアプリ
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $site } からの { $scheme } リンク
agents-rule-tools-name = サイトツール
agents-rule-tools-what = サイトがエージェントに提供するツールを、エージェントが使えるかどうか。
agents-rule-tools-label = { $site } のサイトツール
agents-rule-tools-allowed = 許可
agents-rule-tools-blocked = ブロック
agents-rule-tools-cannot-open = エージェントは { $site } を開けないため、{ $site } はエージェントにツールを提供できません。
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot = { $site } のツールをブロックしました。記憶していた { $count } 個のツールを消去しました。
agents-rule-tools-forgot = { $site } で記憶していた { $count } 個のツールを消去しました。

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = 記憶したツール
agents-remembered-label = { $site } で記憶したツール
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = まだありません。ツールの確認で [常に許可] を選ぶと、{ -brand-short-name } がそのツールを記憶します。確認は、このエージェントのサイトツール設定が [オン] の間に表示されます。
agents-remembered-only-on = { -brand-short-name } が記憶したツールを使うのは、このエージェントのサイトツール設定が [オン] の間だけです。
agents-remembered-remove-label = { $site } から { $tool } を削除
agents-remembered-forgot = { $site } の { $tool } を消去しました。次回は { -brand-short-name } が確認します。
agents-upload-folders-title = アップロードフォルダー
agents-upload-folders-label = { $site } のアップロードフォルダー
agents-upload-folder-remove-label = { $site } から { $path } を削除
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = とその中のフォルダー
agents-upload-folder-only = このフォルダーのみ
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = このフォルダーのみ
agents-upload-folder-narrow-label = { $path } の直下のファイルのみ許可

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = サイトまたはアドレス
agents-add-name = サイトルールを追加
agents-add-error = ebay.co.uk のようなサイトを入力するか、アドレスを貼り付けてください。
agents-add-open-label = 新しいサイトでページを開く
agents-add-open-allow = ページを開く: 許可
agents-add-open-deny = ページを開く: 拒否
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = 適用先
agents-add-scope-site = サイト全体
agents-add-empty = サイトを入力するか、エージェントのタブからアドレスを貼り付けてください。
agents-add-exists = { $name } にはすでにルールがあります。
agents-add-show-rule = ルールを表示
agents-add-covers-host = このルールは、{ $name } とその配下のすべてのアドレスに適用されます。
agents-add-covers-suffix = このルールは { $site } だけに適用されます。example.{ $site } のような { $site } 配下の各サイトには、それぞれ独自のルールがあります。
agents-add-covers-site = このルールは、{ $site } とその配下のすべてのアドレスに適用されます。
agents-add-covers-site-example = このルールは、{ $site } と、www.{ $site } のようなその配下のすべてのアドレスに適用されます。
agents-add-covers-site-unless = このルールは、独自のルールがあるアドレスを除き、{ $site } とその配下のすべてのアドレスに適用されます。
agents-add-covers-site-example-unless = このルールは、独自のルールがあるアドレスを除き、{ $site } と、www.{ $site } のようなその配下のすべてのアドレスに適用されます。
# Stands before one of the four sentences above.
agents-add-part-of = { $host } は { $site } の一部です。
agents-added = { $name } を追加しました。

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = オン。{ $tailnet } に接続しています。
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = オン。{ $login } として { $tailnet } に接続しています。
agents-tailnet-connecting = tailnet に接続中...
agents-tailnet-failed = { -brand-short-name } の Tailscale ヘルパーは tailnet に接続できませんでした。
agents-tailnet-sign-in = Tailscale にログイン
agents-tailnet-sign-in-key = 認証キーファイルでログイン...
agents-tailnet-sign-in-failed = { -brand-short-name } は Tailscale からログインリンクを取得できませんでした。もう一度試してください。
# The title of the window that chooses the file.
agents-tailnet-key-pick = Tailscale の認証キーファイルを選択
agents-tailnet-key-failed = { -brand-short-name } は認証キーでログインできませんでした。もう一度試してください。
agents-tailnet-turn-on-failed = Tailscale 経由のエージェントアクセスをオンにできませんでした。この端末が、ログイン時に { -brand-short-name } の Tailscale ヘルパーの起動を許可しているか確認して、もう一度試してください。
agents-tailnet-turn-off-failed = { -brand-short-name } は Tailscale 経由のエージェントアクセスを完全にはオフにできませんでした。もう一度試してください。
agents-tailnet-off-title = Tailscale 経由のエージェントアクセスをオフにしますか？
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } は tailnet から離脱し、ログイン情報と [Tailscale の詳細] のすべての設定を消去します。消去されるのは、接続できる相手、エージェントがサイトでできること、[詳細設定] のサイト、接続したことのあるアプリです。
agents-tailnet-off-ok = オフにして消去
agents-tailnet-helper-note = { -brand-short-name } の Tailscale ヘルパーは、{ -brand-short-name } の終了後も Tailscale 経由のエージェントアクセスをオンのままにし、この端末にログインすると再び起動します。
agents-tailnet-save-failed = { -brand-short-name } は変更を保存できませんでした。もう一度試してください。
agents-tailnet-list-not-sent = { -brand-short-name } は変更を保存しましたが、接続できる相手の新しい一覧が { -brand-short-name } の Tailscale ヘルパーに届きませんでした。もう一度試してください。

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = tailnet 上のエージェントは、このアドレスで { -brand-short-name } に接続できます:
agents-tailnet-address-label = { -brand-short-name } の tailnet アドレス
agents-tailnet-address-copy-label = { -brand-short-name } の tailnet アドレスをコピー
agents-tailnet-copy = コピー
agents-tailnet-apps-setup = AI アプリの設定手順
agents-tailnet-app-claude-code-note = このコマンドをターミナルで実行してください。
agents-tailnet-app-cursor-note = これを Cursor の mcp.json ファイルに追加してください。
agents-tailnet-app-codex-note = これを Codex の config.toml ファイルに追加してください。
# Stands where an app's name would.
agents-tailnet-app-other = その他のアプリ
agents-tailnet-app-other-note = ローカルの MCP サーバーしか実行できないアプリでは、このコマンドを実行するサーバーを追加してください。
agents-tailnet-config-label = { $app } の設定
agents-tailnet-config-copy-label = { $app } の設定をコピー

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = 接続できる相手
agents-tailnet-who-people = 次の人の端末
agents-tailnet-who-devices = 追加の端末
agents-tailnet-who-select-all = すべて選択
agents-tailnet-who-select-none = なし
agents-tailnet-who-you = あなた
agents-tailnet-who-you-login = あなた ({ $login })
agents-tailnet-who-tag = タグ { $tag } の端末
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = タグ { $tag } の端末 ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = なし
agents-tailnet-picked-none-added = 追加なし
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people = { $count } 人
agents-tailnet-picked-tags = { $count } 個のタグ
agents-tailnet-picked-devices = { $count } 台の端末
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first }、{ $second }
agents-tailnet-picked-three = { $first }、{ $second }、{ $third }
agents-tailnet-tag-warning = このタグが付いた端末は、後から追加された端末も含めて、どれでも接続できます。
agents-tailnet-user-warning = この人の端末には、あなたの端末と同じアクセス権が与えられます。

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = エージェントがサイトでできること
agents-tailnet-access-full = 読み取りと操作
agents-tailnet-access-full-description = エージェントは、ブロックしていないサイトをどれでも開き、クリック、入力、フォームの送信ができます。
agents-tailnet-access-read-only = 読み取りのみ
agents-tailnet-access-read-only-description = エージェントは、ブロックしていないサイトをどれでも開いてページを読み取れますが、クリック、入力、フォームの送信は一切できません。
agents-tailnet-downloads-switch = エージェントがファイルをダウンロードできるようにする
agents-tailnet-uploads-switch = エージェントが選択したフォルダーからファイルをアップロードできるようにする
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = エージェントがファイルをアップロードできるフォルダーを選択
agents-tailnet-uploads-folder = エージェントは { $folder } からファイルをアップロードできます。
agents-tailnet-devtools-switch = エージェントが開発ツールを使えるようにする
agents-tailnet-isolated-switch = エージェントは隔離 Workspace で作業する
agents-tailnet-isolated-note = 隔離 Workspace には専用のログイン状態と Cookie があるため、エージェントはあなたのものを利用できません。
agents-tailnet-combination-warning = エージェントはあなたのログイン状態でサイトを操作します。そのため、エージェントが読み取ったページがエージェントをだまして、誰も見ていない間にあなたのアカウントで操作をさせるおそれがあります。

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = エージェントが使えるサイト
agents-tailnet-sites-use-empty = エージェントは、すべてのサイトで上の設定に従います。サイトを追加すると、そのサイトに独自の設定を指定できます。
agents-tailnet-sites-local-note = エージェントがローカルネットワーク上の機器に接続できるようにするには、192.168.1.7 のような機器のアドレスを追加してください。
agents-tailnet-sites-blocked-heading = エージェントが開けないサイト
agents-tailnet-sites-blocked-empty = ブロックしているサイトはありません。
agents-tailnet-sites-add = サイトを追加...
agents-tailnet-sites-edit = 編集...
agents-tailnet-sites-edit-label = { $site } を編集
agents-tailnet-sites-remove = 削除
agents-tailnet-sites-remove-label = { $site } を削除
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }。エージェントにできること: { $allowed }。
agents-tailnet-site-summary-none = { $level }。ダウンロード、アップロード、開発ツールは不可。
agents-tailnet-site-can-download = ファイルをダウンロードする
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = { $folder } からファイルをアップロードする
agents-tailnet-site-can-devtools = サイトで開発ツールを使う
agents-tailnet-dialog-use-title = エージェントが使えるサイト
agents-tailnet-dialog-blocked-title = エージェントが開けないサイト
agents-tailnet-dialog-site = サイト
agents-tailnet-dialog-site-error = example.com のようなサイトか、192.168.1.7 のようなアドレスを入力してください。
agents-tailnet-dialog-access = アクセス
agents-tailnet-dialog-downloads = ダウンロード
agents-tailnet-dialog-uploads = アップロード
agents-tailnet-dialog-devtools = 開発ツール
agents-tailnet-dialog-allow = 許可
agents-tailnet-dialog-deny = 拒否
agents-tailnet-dialog-add = 追加
agents-tailnet-dialog-save = 保存
agents-tailnet-dialog-cancel = キャンセル

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = 接続したことのあるアプリ
agents-tailnet-entries-empty = 接続したアプリはまだありません。
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $device } の { $client }
agents-tailnet-entry-workspaces = { $count } 個の Workspace
agents-tailnet-entry-stop = 停止
agents-tailnet-entry-stop-label = { $name } を停止
agents-tailnet-entry-resume = 再開
agents-tailnet-entry-resume-label = { $name } を再開
agents-tailnet-entry-delete = Workspace を削除
agents-tailnet-entry-delete-label = { $name } の Workspace を削除
agents-tailnet-delete-title =
    { $count ->
        [1] { $name } の Workspace を削除しますか？
       *[other] { $name } の { $count } 個の Workspace を削除しますか？
    }
agents-tailnet-delete-body =
    { $count ->
       *[other] { -brand-short-name } は Workspace 内のすべてのタブも削除します。
    }
agents-tailnet-delete-ok = 削除

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = AI アプリを接続
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = AI アプリの設定手順
# Connect is the button beside each app in the list.
agents-clients-note = [接続] を押すと、アプリの設定に { -brand-short-name } が追加され、エージェントアクセスがオンの間、アプリが { -brand-short-name } を使えるようになります。
agents-clients-other-heading = その他のアプリ
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = ローカルの MCP サーバーを実行できる他のアプリでは、このファイルを実行する sval という名前のサーバーを追加するか、この JSON をアプリの設定に貼り付けてください。
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = sval-mcp のパス
agents-clients-copy-path = コピー
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = { -brand-short-name } 用の MCP 設定
agents-clients-copy-json = JSON をコピー
agents-paired-heading = ペアリング済みのエージェント
agents-paired-off = エージェントアクセスはオフです。ペアリング済みのエージェントを確認、変更するには、エージェントアクセスをオンにしてください。{ -brand-short-name } はエージェントのペアリングと権限を保持しています。
agents-paired-loading = エージェントを読み込み中...
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale の詳細
