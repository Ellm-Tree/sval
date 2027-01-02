# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = 下載
downloads-clear-list = 清除清單
# The name of the switch between the two views below.
downloads-views-label = 下載項目的顯示範圍
downloads-view-this-workspace = 此 Workspace
downloads-view-all-workspaces = 所有 Workspace

## The panel with no downloads to list

downloads-empty-title = 還沒有下載項目
downloads-empty-title-this-workspace = 此 Workspace 沒有下載項目
downloads-empty-body-any-workspace = 您在任何 Workspace 下載的檔案都會顯示在這份清單中。
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = 您在此視窗下載的檔案會顯示在這份清單中。
downloads-empty-body-elsewhere = 您的其他 Workspace 有下載項目。
downloads-empty-show-all = 顯示所有 Workspace

## The button beside a download, and the row's menu

downloads-action-show = 於資料夾顯示
downloads-action-cancel = 取消下載
downloads-action-retry = 重試
downloads-action-review = 檢查下載項目
downloads-remove-from-list = 從清單移除
downloads-menu-pause = 暫停
downloads-menu-resume = 繼續
downloads-menu-open = 開啟
downloads-menu-go-to-page = 前往下載頁面
downloads-menu-copy-link = 複製下載鏈結
downloads-menu-delete-file = 刪除檔案

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = 開始中
downloads-status-transfer-rate = { $transfer }，{ $rate }
downloads-status-left = 剩下 { $time }
downloads-status-left-rate = 剩下 { $time }，{ $rate }
# Less than five seconds are left.
downloads-status-left-soon = 剩下幾秒
downloads-status-left-soon-rate = 剩下幾秒，{ $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = { $time } 後開啟
downloads-status-opens-soon = 幾秒後開啟
downloads-status-opens-when-done = 完成後開啟
downloads-status-paused = 已暫停，{ $transfer }
downloads-status-done = 完成
downloads-status-done-size-site = { $size }，來自 { $site }
downloads-status-done-site = 來自 { $site }
downloads-status-missing = 檔案已被移動或不存在
downloads-status-deleted = 檔案已刪除
downloads-status-failed = 下載失敗
downloads-status-canceled = 已取消

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/秒
downloads-duration-seconds = { $seconds } 秒
downloads-duration-minutes = { $minutes } 分鐘
downloads-duration-hours = { $hours } 小時
downloads-duration-hours-minutes = { $hours } 小時 { $minutes } 分鐘

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = 來自「{ $name }」
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = 來自「{ $name }」（代理程式的 Workspace）
downloads-from-deleted-workspace = 來自已刪除的 Workspace
downloads-from-unknown-tab = 來自 { -brand-short-name } 找不到的分頁
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = 未知的 Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } 正嘗試下載多個檔案。
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } 已設定為「永不允許」下載。
downloads-stopped-status = { -brand-short-name } 已停止下載。
downloads-stopped-allow-once = 允許一次
downloads-stopped-always-allow = 總是允許
downloads-stopped-dont-allow = 不允許
downloads-stopped-never-allow = 永不允許
downloads-stopped-site-settings = 網站設定

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = 返回
downloads-review-learn-more = 了解更多
downloads-review-delete = 刪除檔案
downloads-review-open = 開啟檔案
downloads-review-allow = 允許下載
downloads-blocked-parental-status = 已被家長監護功能封鎖
downloads-blocked-parental-title = 已被家長監護功能封鎖
downloads-blocked-parental-body = 此裝置的家長監護功能不允許這個檔案。
downloads-blocked-organization-status = 已被您的組織封鎖
downloads-blocked-organization-title = 您的組織封鎖了這個檔案
downloads-blocked-organization-body = 您組織的安全軟體不允許這個檔案出現在此裝置上。
downloads-flagged-organization-status = 已被您的組織標示
downloads-flagged-organization-title = 您的組織對這個檔案提出警告
downloads-flagged-organization-body = 您組織的安全軟體對這個檔案提出警告。只有在信任檔案來源網站時才允許下載。
downloads-uncommon-status = 不常被下載
downloads-uncommon-title = 這個檔案不常被下載
downloads-uncommon-body = 很少人下載這個檔案，所以 { -brand-short-name } 無法判斷檔案是否安全。只有在信任檔案來源網站時才允許下載。
downloads-unwanted-status = 可能是不需要的軟體
downloads-unwanted-title = 這個檔案可能是不需要的軟體
downloads-unwanted-body = 不需要的軟體可能會以您沒有要求的方式變更您的裝置或設定。
downloads-insecure-status = 下載時未加密
downloads-insecure-title = 這個檔案是透過未加密的連線傳來的
downloads-insecure-body = 與您在同一個網路上的人可能在傳輸途中更動了檔案。如果網站有提供 https 網址的檔案，請改從該網址下載。
downloads-harmful-status = 已知有害
downloads-harmful-title = 這個檔案可能會傷害您的裝置
downloads-harmful-body = 已知這個檔案有害。
