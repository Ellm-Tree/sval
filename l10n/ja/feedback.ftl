# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = フィードバックを送信
# The name of the field the message is typed in.
feedback-message-label = メッセージ
feedback-message-placeholder = 問題、アイデアなど、何でもお書きください。何か問題が起きた場合は、そのとき何をしていましたか？
feedback-email = メールアドレス (任意)
feedback-reply-title = サポートが必要な場合はメールアドレスを入力してください
feedback-reply-body = メールアドレスがないと、返信や問題解決のお手伝いができません。メールアドレスを入力した方には必ず返信します。
feedback-privacy-note = { -brand-short-name } が送信するのは、ここに記載されたものだけです。メールアドレスを入力しない限り、レポートにあなたを特定する情報は含まれません。{ -brand-short-name } のサーバーはあなたの IP アドレスを保存しません。
feedback-cancel = キャンセル
feedback-send = 送信
feedback-sending = 送信中...
# The Send button after a send has failed.
feedback-send-again = 再送信
feedback-close = 閉じる
feedback-thanks = ありがとうございます。フィードバックを送信しました。
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = 参照番号: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = レポートを送信...
feedback-report-sent = レポートを送信しました

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = フィードバックと一緒に送信されるもの
feedback-list-meta =
    { $count ->
       *[other] { $count } 項目 · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = 常に送信
# A mark on a crash that was sent before.
feedback-tag-sent = 送信済み
feedback-too-large = 大きすぎて送信できません
# Opens an item to show exactly what would be sent.
feedback-view = 表示

## An item opened with View

feedback-back = 戻る
feedback-view-meta = { $size } · 送信される内容そのまま
feedback-view-meta-too-large = { $size } · 大きすぎて送信できません
feedback-crash-explanation = クラッシュスナップショットはバイナリーのため、ここにはスナップショットの内容を表示しています。スナップショットを送信する場合は、ディスク上のファイルがそのまま送信されます。
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = サイズ
feedback-crash-time = 日時
# The kind of process that crashed.
feedback-crash-process = プロセス
feedback-crash-id = クラッシュ ID
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = プロセスが読み込んでいたライブラリー
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = プロセスが読み込んでいたライブラリー · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = クラッシュの注釈 (スナップショットと一緒に extra.json として送信されます)

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = { -brand-short-name } のフィードバックサーバーに接続できませんでした
feedback-unreachable-body = { -brand-short-name } は feedback.sval.app に接続できませんでした。インターネット接続と、プロキシーやファイアウォールの設定を確認して、もう一度送信してください。
feedback-offline-title = オフラインです
feedback-offline-body = インターネットに接続して、もう一度送信してください。メッセージと選択内容は保持されています。
feedback-server-title = { -brand-short-name } のフィードバックサーバーで問題が発生しました
feedback-server-body = feedback.sval.app がエラー { $status } を返しました。これは { -brand-short-name } 側の問題です。数分後にもう一度試してください。
feedback-server-body-no-status = feedback.sval.app から応答がありませんでした。これは { -brand-short-name } 側の問題です。数分後にもう一度試してください。
feedback-rejected-title = { -brand-short-name } のフィードバックサーバーがレポートを受け付けませんでした
# Under feedback-rejected-title.
feedback-rejected-body = フィードバックサーバーがエラー { $status } を返しました。
feedback-rejected-body-no-status = フィードバックサーバーがレポートを受け付けませんでした。
feedback-collect-title = レポートを収集できませんでした
feedback-collect-body = { -brand-short-name } は、フィードバックと一緒に送信する内容をまとめられませんでした。
feedback-try-again = 再試行

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name } のバージョンとお使いのシステム
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }、ビルド { $build }、{ $channel } チャンネル · { $rosetta ->
        [true] { $os } ({ $arch }、Rosetta 上)
       *[false] { $os } ({ $arch })
    } · { $troubleshoot ->
        [true] トラブルシューティングモード中
       *[false] トラブルシューティングモードではない
    } · { $locale }
feedback-part-log = { -brand-short-name } のエラーログ
feedback-part-log-description = { -brand-short-name } とブラウザー本体のコードが最近書き出した警告とエラーです。アドレス、ファイルパス、名前は含まれません。
feedback-part-state = { -brand-short-name } の状態
feedback-part-state-description = 同期と Crosslink Sync が動作しているかどうか、保護の設定、最後の更新、{ -brand-short-name } の稼働時間です。端末、ウィンドウ、Workspace、グループ、Split、タブ、ピン、お気に入り、ペアリング済みエージェントの数も含まれます。名前、タイトル、アドレスは含まれません。
feedback-part-system = メモリー、ディスク、デスクトップ
feedback-part-system-description = この端末のメモリーとディスク空き容量の概数、{ -brand-short-name } のプロセスの数とメモリー使用量です。Linux では、デスクトップ環境、Wayland か X11 か、{ -brand-short-name } のパッケージも含まれます。
feedback-part-prefs = 変更したブラウザー設定
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = 既定値から変更された各設定の名前と値です (例: browser.startup.page = 3)。ホームページのようにテキストを保持する設定は、"(changed)" とだけ表示されます。
feedback-part-extensions = インストール済みの拡張機能 · { $count }
feedback-part-extensions-description = 名前、ID、バージョン、オンかどうか、{ -brand-short-name } で動作するかどうかです。拡張機能のファイルや設定は含まれません。
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }。名前、ID、バージョン、オンかどうか、{ -brand-short-name } で動作するかどうかです。拡張機能のファイルや設定は含まれません。
feedback-part-extensions-description-more = { $names }、他 { $more } 件。名前、ID、バージョン、オンかどうか、{ -brand-short-name } で動作するかどうかです。拡張機能のファイルや設定は含まれません。
feedback-part-graphics = グラフィックカードとドライバー
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } と { $compositor }、およびドライバーのバージョンです。オフまたは失敗しているハードウェアアクセラレーション機能と、各ディスプレイのサイズ、リフレッシュレート、拡大率、HDR の状態も含まれます。
feedback-part-graphics-description-no-gpu = グラフィックカードと { $compositor }、およびドライバーのバージョンです。オフまたは失敗しているハードウェアアクセラレーション機能と、各ディスプレイのサイズ、リフレッシュレート、拡大率、HDR の状態も含まれます。
feedback-part-graphics-description-no-compositor = { $gpu } とそのコンポジター、およびドライバーのバージョンです。オフまたは失敗しているハードウェアアクセラレーション機能と、各ディスプレイのサイズ、リフレッシュレート、拡大率、HDR の状態も含まれます。
feedback-part-graphics-description-unknown = グラフィックカードとそのコンポジター、およびドライバーのバージョンです。オフまたは失敗しているハードウェアアクセラレーション機能と、各ディスプレイのサイズ、リフレッシュレート、拡大率、HDR の状態も含まれます。
feedback-part-crashes = クラッシュ一覧 · { $count }
feedback-part-crashes-description = 最近の各クラッシュの ID と日時です。スナップショット自体は含まれません。

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = ブラウザーのクラッシュスナップショット · { $time }
feedback-crash-title-content = タブのクラッシュスナップショット · { $time }
feedback-crash-title-other = { $process } プロセスのクラッシュスナップショット · { $time }
feedback-crash-description-main = { -brand-short-name } のメインプロセスのメモリーのコピーと、読み込んでいたライブラリーです。
feedback-crash-description-content = クラッシュしたタブのメモリーのコピーと、読み込んでいたライブラリーです。
feedback-crash-description-other = クラッシュした { $process } プロセスのメモリーのコピーと、読み込んでいたライブラリーです。
# A warning under a crash snapshot's description.
feedback-crash-warning = 開いていたページの一部が含まれる可能性があります。
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = クラッシュ · { $time }
feedback-crash-sent-description = このクラッシュの後に表示されたクラッシュダイアログから送信済みです。
