# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = 下载
downloads-clear-list = 清空列表
# The name of the switch between the two views below.
downloads-views-label = 下载显示范围
downloads-view-this-workspace = 此 Workspace
downloads-view-all-workspaces = 所有 Workspace

## The panel with no downloads to list

downloads-empty-title = 尚无下载
downloads-empty-title-this-workspace = 此 Workspace 中没有下载
downloads-empty-body-any-workspace = 您在任何 Workspace 中下载的文件都会显示在此列表中。
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = 您在此窗口中下载的文件会显示在此列表中。
downloads-empty-body-elsewhere = 您的其他 Workspace 中有下载。
downloads-empty-show-all = 显示所有 Workspace

## The button beside a download, and the row's menu

downloads-action-show = 在文件夹中显示
downloads-action-cancel = 取消下载
downloads-action-retry = 重试
downloads-action-review = 查看下载详情
downloads-remove-from-list = 从列表中移除
downloads-menu-pause = 暂停
downloads-menu-resume = 继续
downloads-menu-open = 打开
downloads-menu-go-to-page = 前往下载页面
downloads-menu-copy-link = 复制下载链接
downloads-menu-delete-file = 删除文件

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = 正在开始
downloads-status-transfer-rate = { $transfer }，{ $rate }
downloads-status-left = 剩余 { $time }
downloads-status-left-rate = 剩余 { $time }，{ $rate }
# Less than five seconds are left.
downloads-status-left-soon = 剩余几秒
downloads-status-left-soon-rate = 剩余几秒，{ $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = { $time }后打开
downloads-status-opens-soon = 几秒后打开
downloads-status-opens-when-done = 完成后打开
downloads-status-paused = 已暂停，{ $transfer }
downloads-status-done = 已完成
downloads-status-done-size-site = { $size }，来自 { $site }
downloads-status-done-site = 来自 { $site }
downloads-status-missing = 文件已移动或丢失
downloads-status-deleted = 文件已删除
downloads-status-failed = 下载失败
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
downloads-duration-minutes = { $minutes } 分钟
downloads-duration-hours = { $hours } 小时
downloads-duration-hours-minutes = { $hours } 小时 { $minutes } 分钟

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = 来自“{ $name }”
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = 来自“{ $name }”（智能体 Workspace）
downloads-from-deleted-workspace = 来自已删除的 Workspace
downloads-from-unknown-tab = 来自 { -brand-short-name } 找不到的标签页
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = 未知 Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } 正在尝试下载多个文件。
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } 的下载已设为“永不允许”。
downloads-stopped-status = { -brand-short-name } 已阻止下载。
downloads-stopped-allow-once = 允许一次
downloads-stopped-always-allow = 一律允许
downloads-stopped-dont-allow = 不允许
downloads-stopped-never-allow = 永不允许
downloads-stopped-site-settings = 网站设置

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = 返回
downloads-review-learn-more = 详细了解
downloads-review-delete = 删除文件
downloads-review-open = 打开文件
downloads-review-allow = 允许下载
downloads-blocked-parental-status = 已被家长控制阻止
downloads-blocked-parental-title = 已被家长控制阻止
downloads-blocked-parental-body = 此设备上的家长控制不允许下载此文件。
downloads-blocked-organization-status = 已被您的组织阻止
downloads-blocked-organization-title = 您的组织阻止了此文件
downloads-blocked-organization-body = 您的组织的安全软件不允许此文件出现在此设备上。
downloads-flagged-organization-status = 已被您的组织标记
downloads-flagged-organization-title = 您的组织标记了此文件
downloads-flagged-organization-body = 您的组织的安全软件对此文件发出了警告。只有在您信任文件来源网站时才允许下载。
downloads-uncommon-status = 不常被下载
downloads-uncommon-title = 此文件不常被下载
downloads-uncommon-body = 下载此文件的人很少，因此 { -brand-short-name } 无法判断文件是否安全。只有在您信任文件来源网站时才允许下载。
downloads-unwanted-status = 可能是流氓软件
downloads-unwanted-title = 此文件可能是流氓软件
downloads-unwanted-body = 流氓软件可能会在您不知情的情况下更改您的设备或设置。
downloads-insecure-status = 下载时未加密
downloads-insecure-title = 此文件通过未加密的连接传输
downloads-insecure-body = 与您处于同一网络的人可能在传输途中篡改了文件。如果网站提供 https 地址的下载，请从 https 地址下载此文件。
downloads-harmful-status = 已知有害
downloads-harmful-title = 此文件可能损害您的设备
downloads-harmful-body = 此文件已知有害。
