# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = 他のブラウザー
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (完全なデータ)
# What a Workspace or a group with no name is called.
export-untitled-workspace = 名称未設定の Workspace
export-untitled-group = 名称未設定のグループ
# The title of the window that picks where to save the file.
export-pick-title = エクスポート
# The names of the file, before its extension.
export-file-name = { -brand-short-name } から { $browser } へ { $day }
export-file-name-complete = { -brand-short-name } データ { $day }
export-failed = ファイルを保存できませんでした。別の場所を試してください。
export-saved = 保存しました。
export-done = 完了
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = 他のブラウザーへエクスポート
export-lede = Workspace はそれぞれブックマークのフォルダーになり、お気に入りは移行先ブラウザーのお気に入りバーに入ります。
export-targets-label = 移行先のブラウザー
export-choices-label = エクスポートする内容
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = お気に入り
export-history = 履歴
# Shown when export-target-complete is chosen.
export-complete-note = このファイルには、{ -brand-short-name } がこの端末に保持しているすべてのデータ (Workspace、お気に入り、履歴、設定) が、復号された平文の JSON で入ります。鍵は含まれません。
export-cancel = キャンセル
# The button that picks where to save the file.
export-confirm = エクスポート...

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Chrome で [ブックマークとリスト] › [ブックマークと設定をインポート] を選び、[HTML ファイルをブックマークに登録] を選択して、このファイルを指定してください。
export-notice-edge = Edge で [設定] › [プロファイル] › [ブラウザー データのインポート] を開き、[お気に入りまたはブックマークの HTML ファイル] を選択して、このファイルを指定してください。
export-notice-edge-open = Workspace をタブグループとして開くには、Workspace のフォルダーを右クリックして [すべて新しいタブ グループで開く] を選択してください。Workspace を Edge のワークスペースにするには、フォルダーを新しいウィンドウで開いて [ワークスペースの作成] を選択してください。
export-notice-brave = Brave で [ブックマーク] › [ブックマークと設定をインポート] を選び、[HTML ファイルをブックマークに登録] を選択して、このファイルを指定してください。
export-notice-vivaldi = Vivaldi で [ファイル] › [アプリケーションやファイルからインポート] を選び、[ブックマーク HTML ファイル] を選択して、このファイルを指定してください。
export-notice-opera = Opera で [設定] › [ブックマークと設定をインポート] を開き、[ブックマーク HTML ファイル] を選択して、このファイルを指定してください。
export-notice-arc = Arc は他のブラウザーからしかインポートできないため、まずこのファイルを Chrome にインポートしてください: [ブックマークとリスト] › [ブックマークと設定をインポート] › [HTML ファイルをブックマークに登録]。その後、Arc で Chrome からインポートしてください。
export-notice-dia = Dia は他のブラウザーからしかインポートできないため、まずこのファイルを Chrome にインポートしてください: [ブックマークとリスト] › [ブックマークと設定をインポート] › [HTML ファイルをブックマークに登録]。その後、Dia で Chrome からインポートしてください。
export-notice-firefox = Firefox で [設定] › [一般] › [データをインポート] を開き、[ブックマーク (HTML ファイルから)] を選択して、このファイルを指定してください。
export-notice-zen = Zen で [設定] › [一般] › [データをインポート] を開き、[ブックマーク (HTML ファイルから)] を選択して、このファイルを指定してください。
export-notice-safari = Safari で [ファイル] › [ファイルまたはフォルダからブラウズデータを読み込む] を選び、このファイルを指定してください。
export-notice-safari-open = Workspace をタブグループとして開くには、Workspace のフォルダーを Control キーを押しながらクリックして [新規タブグループで開く] を選択してください。
export-notice-other = ブラウザーのブックマーク設定で、ブックマークの HTML ファイルを読み込む項目からこのファイルをインポートしてください。
export-notice-other-open = Workspace はそれぞれフォルダーになり、その中に Workspace のグループがフォルダーとして入ります。
export-notice-complete = このファイルには、{ -brand-short-name } が保持しているすべてのデータが平文の JSON で入っており、内容を説明する README が付いています。
export-notice-complete-keep = このファイルは暗号化されていないため、あなただけがアクセスできる場所に保管してください。
# For Chrome and Brave.
export-notice-open-tab-group = Workspace をタブグループとして開くには、Workspace のフォルダーを右クリックして [すべてを新しいタブグループで開く] を選択してください。
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Workspace はそれぞれ、タブの入ったフォルダーになります。フォルダーを開くとタブが戻ります。
# For Arc and Dia.
export-notice-arrives-as-folder = Workspace はそれぞれ、タブの入ったフォルダーとして届きます。
# For Firefox and Zen.
export-notice-firefox-places = お気に入りはブックマークツールバーに入り、Workspace はそれぞれ [他のブックマーク] の下のフォルダーになります。

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = 今日 { $time }
backup-when-yesterday = 昨日 { $time }
backup-when-day = { $day } { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when } ({ -brand-short-name } の起動時)
backup-label-before-delete = { $when } (グループまたは Workspace の削除前)
backup-description =
    { $workspaces ->
       *[other] { $workspaces } 個の Workspace
    }、{ $tabs ->
       *[other] { $tabs } 個のタブ
    }
backup-none-title = { -brand-short-name } に復元できるバックアップがありません
backup-none-body = { -brand-short-name } は 1 日に 1 回、Workspace をバックアップします。
backup-ok = OK
backup-restore-title = Workspace を復元しますか？
backup-restore-body = すべての端末で、Workspace が選択したバックアップに置き換わります。元に戻せるように、{ -brand-short-name } は先に現在の Workspace のバックアップを作成します。
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } は、選択したバックアップの Workspace で再起動します。
# The label of the list of backups.
backup-choices-label = バックアップの日時
backup-restore = 復元
backup-failed-title = { -brand-short-name } はバックアップを復元できませんでした
backup-failed-body = Workspace は変更されていません。

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = フィンガープリント { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = 同期キーを保存
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } 同期キー
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } 同期キー
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = 同期キーは、同期された { -brand-short-name } の Workspace のロックを解除します。同期キーを持っているのはあなたの端末だけです。同期キーはパスワードマネージャーのセキュアノートに保管してください。同期キーを同期フォルダーに置いてはいけません。すべての端末を失った場合は、新しい端末で { -brand-short-name } をセットアップしてください。[別の端末で { -brand-short-name } を使っています] を選び、同期フォルダーを選んでから、[バックアップから復元] を選択してください。上のコードを貼り付けます。
backup-key-save-failed = { -brand-short-name } は選択した場所に同期キーを保存できませんでした。別の場所を選択するか、同期キーをコピーしてください。
# Shown on the Copy button once the key is copied.
backup-key-copied = コピーしました
backup-key-copied-status = { -brand-short-name } が同期キーをコピーしました。パスワードマネージャーのセキュアノートに同期キーを貼り付けてください。
backup-key-refused = { -brand-short-name } は同期キーを同期フォルダーに保存できません。同期フォルダーを開ける人なら誰でも、同期キーを使って Workspace を読めてしまいます。別の場所を選択してください。
backup-key-warned = { -brand-short-name } が同期キーを保存しました。このファイルは同期フォルダーと同じクラウドアカウントにあります。クラウドアカウントに入り込んだ人は Workspace を読めてしまいます。同期キーの保管場所としては、パスワードマネージャーのほうが安全です。

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = 同期キーをバックアップ
backup-key-body = 同期キーは、同期された Workspace のロックを解除します。同期キーを持っているのはあなたの端末だけです。安全な場所に控えを保管してください。
# The button that copies the sync key.
backup-key-copy = コピー
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = 同期キーをパスワードマネージャーに保管する
backup-key-step-copy = [コピー] を押します。
backup-key-step-note = 1Password、Bitwarden、Apple のパスワード、またはその他のパスワードマネージャーで、“{ -brand-short-name } 同期キー” という名前のセキュアノートを作成します。ノートにコードを貼り付けます。
backup-key-step-restore = すべての端末を失った場合は、新しい端末で { -brand-short-name } をセットアップしてください。同期フォルダーを選んでから、[バックアップから復元] を選択します。
backup-key-other-ways = 同期キーをファイルに保存したり、印刷したりすることもできます。同期キーを同期フォルダーに置いてはいけません。
backup-key-print = 印刷...
backup-key-save = ファイルに保存...
backup-key-done = 完了
