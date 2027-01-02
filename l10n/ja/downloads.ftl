# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = ダウンロード
downloads-clear-list = リストを消去
# The name of the switch between the two views below.
downloads-views-label = 表示するダウンロード
downloads-view-this-workspace = この Workspace
downloads-view-all-workspaces = すべての Workspace

## The panel with no downloads to list

downloads-empty-title = ダウンロードはまだありません
downloads-empty-title-this-workspace = この Workspace にダウンロードはありません
downloads-empty-body-any-workspace = どの Workspace でダウンロードしたファイルも、このリストに表示されます。
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = このウィンドウでダウンロードしたファイルが、このリストに表示されます。
downloads-empty-body-elsewhere = 他の Workspace にはダウンロードがあります。
downloads-empty-show-all = すべての Workspace を表示

## The button beside a download, and the row's menu

downloads-action-show = フォルダーで表示
downloads-action-cancel = ダウンロードを中止
downloads-action-retry = 再試行
downloads-action-review = ダウンロードを確認
downloads-remove-from-list = リストから削除
downloads-menu-pause = 一時停止
downloads-menu-resume = 再開
downloads-menu-open = 開く
downloads-menu-go-to-page = ダウンロード元のページを開く
downloads-menu-copy-link = ダウンロードリンクをコピー
downloads-menu-delete-file = ファイルを削除

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = 開始中
downloads-status-transfer-rate = { $transfer } ({ $rate })
downloads-status-left = 残り { $time }
downloads-status-left-rate = 残り { $time } ({ $rate })
# Less than five seconds are left.
downloads-status-left-soon = 残り数秒
downloads-status-left-soon-rate = 残り数秒 ({ $rate })
# The file opens by itself once it has downloaded.
downloads-status-opens-in = { $time } 後に開きます
downloads-status-opens-soon = 数秒後に開きます
downloads-status-opens-when-done = 完了後に開きます
downloads-status-paused = { $transfer } で一時停止中
downloads-status-done = 完了
downloads-status-done-size-site = { $size } · { $site }
downloads-status-done-site = { $site } から
downloads-status-missing = ファイルが移動されたか見つかりません
downloads-status-deleted = ファイルは削除されました
downloads-status-failed = ダウンロードに失敗しました
downloads-status-canceled = キャンセル済み

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/秒
downloads-duration-seconds = { $seconds } 秒
downloads-duration-minutes = { $minutes } 分
downloads-duration-hours = { $hours } 時間
downloads-duration-hours-minutes = { $hours } 時間 { $minutes } 分

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = { $name } から
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = { $name } (エージェントの Workspace) から
downloads-from-deleted-workspace = 削除された Workspace から
downloads-from-unknown-tab = { -brand-short-name } が見つけられなかったタブから
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = 不明な Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } が複数のファイルをダウンロードしようとしています。
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } のダウンロードは [常に許可しない] に設定されています。
downloads-stopped-status = { -brand-short-name } がダウンロードを停止しました。
downloads-stopped-allow-once = 今回だけ許可
downloads-stopped-always-allow = 常に許可
downloads-stopped-dont-allow = 許可しない
downloads-stopped-never-allow = 常に許可しない
downloads-stopped-site-settings = サイトの設定

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = 戻る
downloads-review-learn-more = 詳細情報
downloads-review-delete = ファイルを削除
downloads-review-open = ファイルを開く
downloads-review-allow = ダウンロードを許可
downloads-blocked-parental-status = ペアレンタルコントロールによりブロック
downloads-blocked-parental-title = ペアレンタルコントロールによりブロックされました
downloads-blocked-parental-body = この端末のペアレンタルコントロールは、このファイルを許可していません。
downloads-blocked-organization-status = 所属組織によりブロック
downloads-blocked-organization-title = 所属組織がこのファイルをブロックしました
downloads-blocked-organization-body = 所属組織のセキュリティソフトウェアは、この端末でこのファイルを許可していません。
downloads-flagged-organization-status = 所属組織により警告
downloads-flagged-organization-title = 所属組織がこのファイルに警告を出しています
downloads-flagged-organization-body = 所属組織のセキュリティソフトウェアが、このファイルについて警告しています。ファイルの提供元のサイトを信頼できる場合にのみ、ダウンロードを許可してください。
downloads-uncommon-status = 一般的にダウンロードされていません
downloads-uncommon-title = このファイルは一般的にダウンロードされていません
downloads-uncommon-body = このファイルをダウンロードする人が少ないため、{ -brand-short-name } はファイルが安全かどうかを判断できません。ファイルの提供元のサイトを信頼できる場合にのみ、ダウンロードを許可してください。
downloads-unwanted-status = 不要なソフトウェアの可能性があります
downloads-unwanted-title = このファイルは不要なソフトウェアの可能性があります
downloads-unwanted-body = 不要なソフトウェアは、あなたが望まない形で端末や設定を変更することがあります。
downloads-insecure-status = 暗号化なしでダウンロード
downloads-insecure-title = このファイルは暗号化されていない接続で届きました
downloads-insecure-body = 同じネットワーク上の誰かが、届く途中でファイルを書き換えた可能性があります。サイトが https のアドレスでファイルを提供している場合は、そのアドレスからダウンロードしてください。
downloads-harmful-status = 有害であることが判明しています
downloads-harmful-title = このファイルは端末に害を与えるおそれがあります
downloads-harmful-body = このファイルは有害であることが判明しています。
