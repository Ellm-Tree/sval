# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = 他のブラウザーを探しています...
import-none-found = この端末に他のブラウザーは見つかりませんでした。
# The name of the list of browsers.
import-sources-label = ブラウザー
# Said to a screen reader once the list is ready.
import-found = インポートできるブラウザーが { $count } 個見つかりました。
import-add-file = ブックマークファイルをインポート...
# "Export" is a command in the other browser.
import-add-file-hint = ブックマークファイルを用意するには、他のブラウザーのブックマークマネージャーを開いてエクスポートを選択してください。
# The title of the window that picks a bookmarks file.
import-pick-file-title = ブックマークファイルをインポート
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc のエクスポート
import-could-not-read = { $name } を読み取れませんでした。

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = 仕事用と自宅用のように分けた、タブのまとまりです。
import-term-favorites = お気に入り
import-term-favorites-meaning = どの Workspace からでも開けるリンクです。

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = ブックマークファイル
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = { $title } の詳細を隠す
import-row-show-details = { $title } の詳細を表示
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = { $browser } からインポートするには、[システム設定] › [プライバシーとセキュリティ] › [フルディスクアクセス] で { -brand-short-name } を許可してください。
import-row-open-system-settings = システム設定を開く
import-row-unreadable-file = このファイルを読み取れませんでした。
import-row-unreadable-browser = このブラウザーを読み取れませんでした。
import-row-quit-first = { $browser } が開いている間は { $browser } を読み取れません。{ $browser } を終了して、もう一度試してください。
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces = { $windows } 個の Workspace、{ $tabs } 個のタブ
import-summary-workspaces-bookmarks = { $windows } 個の Workspace、{ $tabs } 個のタブ、{ $bookmarks } 件のブックマーク
import-summary-spaces = { $windows } 個のスペース、{ $tabs } 個のタブ
import-summary-spaces-bookmarks = { $windows } 個のスペース、{ $tabs } 個のタブ、{ $bookmarks } 件のブックマーク
import-summary-bookmarks = { $bookmarks } 件のブックマーク
import-summary-nothing = インポートするものがありません
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted = { $bookmarks } 件のブックマーク。開いているタブは暗号化されています。
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread = { $summary }。{ $count } 個のプロファイルを読み取れませんでした。
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }。{ $browser } を終了して、もう一度試してください。
# Both of the above.
import-summary-unread-held = { $summary }。{ $count } 個のプロファイルを読み取れませんでした。{ $browser } を終了して、もう一度試してください。

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = “{ $name }”
import-folded-no-workspace = Workspace なし
import-folded-no-space = スペースなし
import-folded-workspaces = Workspace { $total } 個中 { $kept } 個
import-folded-spaces = スペース { $total } 個中 { $kept } 個
import-folded-bookmarks-favorites = ブックマークをお気に入りへ
import-folded-bookmarks-favorites-later = ブックマークをお気に入りへ
import-folded-bookmarks-workspace = ブックマークを “{ $name }” へ
import-folded-bookmarks-workspace-later = ブックマークを “{ $name }” へ
import-folded-no-bookmarks = ブックマークなし
import-folded-no-bookmarks-later = ブックマークなし
import-folded-history = 履歴
import-folded-history-later = 履歴
import-folded-no-history = 履歴なし
import-folded-no-history-later = 履歴なし
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } は開いているタブを暗号化して保存しているため、それらのタブはインポートされません。開いているタブを持ち込むには、{ $browser } で [すべてのタブをブックマークに追加...] を選択してから、そのフォルダーを Workspace にインポートしてください。
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = スペースはそれぞれ Workspace になります
import-isolated-hint = 隔離 Workspace には専用のログイン状態があります。ある隔離 Workspace のサイトには、別の Workspace で同じサイトにログインしていることがわかりません。
# A switch on each Workspace's line.
import-isolated = 隔離
import-isolated-title = 隔離: ここのサイトからは他の Workspace のログイン状態が見えません
# The names of the field that holds a Workspace's name.
import-window-name-label = { $source } の Workspace { $number } の Workspace 名
import-window-name-label-space = { $source } のスペース { $number } の Workspace 名
# The name of the checkbox that chooses a Workspace.
import-window-tick = { $name } をインポート
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } ウィンドウ { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs = { $count } 個のタブ
import-window-tabs-groups = { $count } 個のタブ、{ $groups } 個のグループ
import-window-tabs-folders = { $count } 個のタブ、{ $groups } 個のフォルダー
import-history = { $browser } の履歴もインポートする
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = { $browser } と同じように、使っていないタブをアーカイブする
# The name of the list of times beside import-archive.
import-archive-after = タブをアーカイブするまでの未使用期間

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = グループ
import-preview-folders = フォルダー
import-preview-picked = { $path } · { $count } 個のタブ
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = グループ外 · { $count }
import-preview-loose-folder = フォルダー外 · { $count }
import-preview-pick-group = グループを選ぶと、そのタブが表示されます。
import-preview-pick-folder = フォルダーを選ぶと、そのタブが表示されます。
# Ends a list that shows only its first few tabs.
import-preview-more = 他 { $count } 個

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend = { $browser } の { $count } 件のブックマークのインポート方法を選択してください:
import-bookmarks-legend-file = ファイルの { $count } 件のブックマークのインポート方法を選択してください:
import-bookmarks-favorites = お気に入りへ
import-bookmarks-workspace = Workspace へ
import-bookmarks-none = インポートしない
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = { $browser } のブックマークの Workspace 名
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } のブックマーク

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = 移行する保存済みパスワードはありません
import-logins-none-sub = { $noneCount ->
       *[other] { $noneNames } に保存されたパスワードはありません。
    }
import-logins-title = パスワードをパスワードマネージャーに移行する
import-logins-sub = { -brand-short-name } はパスワードをインポートしません。
import-logins-sub-have =
    { -brand-short-name } はパスワードをインポートしません。{ $count ->
       *[other] { $names } にはパスワードが保存されています。
    }
import-logins-sub-none =
    { -brand-short-name } はパスワードをインポートしません。{ $noneCount ->
       *[other] { $noneNames } に保存されたパスワードはありません。
    }
import-logins-sub-have-none =
    { -brand-short-name } はパスワードをインポートしません。{ $count ->
       *[other] { $names } にはパスワードが保存されています。
    }{ $noneCount ->
       *[other] { $noneNames } に保存されたパスワードはありません。
    }
import-logins-hide-steps = 手順を隠す
import-logins-show-steps = 手順を表示
import-logins-step-export = { $names } からパスワードをエクスポートします
import-logins-step-import-into = ファイルを { $manager } にインポートします
import-logins-step-import = お使いのパスワードマネージャーにファイルをインポートします。
import-logins-step-delete = エクスポートしたファイルを削除します。このファイルを開いた人は誰でもパスワードを読めてしまいます。

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }、{ $name }
# Adds the last name.
import-list-last = { $list } と { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › [パスワードと自動入力] › [Google パスワード マネージャー] › [設定] › [パスワードをエクスポート]
import-export-steps-edge = ⋯ › [パスワード] › ⋯ › [パスワードのエクスポート]
import-export-steps-brave = brave://password-manager/settings を開き、[パスワードをエクスポート] を選択
import-export-steps-vivaldi = vivaldi://password-manager/settings を開き、[パスワードをエクスポート] を選択
import-export-steps-arc = arc://password-manager/settings を開き、[パスワードをエクスポート] を選択
import-export-steps-dia = chrome://password-manager/settings を開き、[パスワードをエクスポート] を選択
import-export-steps-safari = パスワードアプリで [ファイル] › [すべてのパスワードをファイルに書き出す...]
import-export-steps-firefox = ☰ › [パスワード] を開き、⋯ › [パスワードをエクスポート...]
import-export-steps-zen = about:logins を開き、⋯ › [パスワードをエクスポート...]

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = 、インポート中
import-progress-done = 、インポート済み
import-progress-failed = 、失敗
# Buttons at the foot of the import.
import-start-browsing = ブラウジングを始める
import-close = 閉じる
import-cancel = キャンセル
# The button that starts the import.
import-confirm = インポート
import-done = 完了
# The dialog's title.
import-title = 他のブラウザーからインポート
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = ブラウザー
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = インポートの進行状況
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = { -brand-short-name } へようこそ！Arc への敬意を込めて、あなたの Arc カードを、Arc で過ごしたすべての年とともに引き継ぎました。{ -brand-short-name } でも、Arc と同じくらい快適にウェブを楽しめますように。
import-report-nothing = 新しくインポートするものはありません。
import-report-workspaces = { $workspaces } 個の Workspace を { -brand-short-name } にインポートしました。
import-report-favorites = { $favorites } 件のお気に入りを { -brand-short-name } にインポートしました。
import-report-history = 閲覧履歴を { -brand-short-name } にインポートしました。
import-report-workspaces-favorites = { $workspaces } 個の Workspace と { $favorites } 件のお気に入りを { -brand-short-name } にインポートしました。
import-report-workspaces-history = { $workspaces } 個の Workspace と閲覧履歴を { -brand-short-name } にインポートしました。
import-report-favorites-history = { $favorites } 件のお気に入りと閲覧履歴を { -brand-short-name } にインポートしました。
import-report-all = { $workspaces } 個の Workspace、{ $favorites } 件のお気に入り、閲覧履歴を { -brand-short-name } にインポートしました。
import-failed-history = { $browser } の履歴をインポートできませんでした。
import-failed-open = { $browser } のデータを開けませんでした。代わりに、{ $browser } からブックマークを HTML ファイルとしてエクスポートして、そのファイルをインポートしてください。
import-failed-read = { $browser } のデータを読み取れませんでした。代わりに、{ $browser } からブックマークを HTML ファイルとしてエクスポートして、そのファイルをインポートしてください。
import-try-again = 再試行
import-bookmarks-file = ブックマークファイルをインポート...
import-send-report = レポートを送信...

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = ブックマークメニュー
import-folder-other-bookmarks = 他のブックマーク
