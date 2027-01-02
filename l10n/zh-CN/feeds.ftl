# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = 类型
feeds-kind-group = 群组
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed 是一种会自动填充的群组：所关注的每个帖子、pull request 或 issue 各占一个标签页。{ " " }
feeds-about-learn-more = 详细了解

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = 服务
feeds-address-label = 订阅源地址
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = 服务器
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = 显示
feeds-search-label = 搜索
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = 类别
feeds-token-label = 访问令牌
# A button that opens the service's page for making an access token.
feeds-token-page = 打开令牌页面
# The label of the menu of the lengths of time below.
feeds-every-label = 刷新间隔
feeds-hide-read = 读过的帖子自动隐藏

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = 审查请求
feeds-preset-my-pull-requests = 我的 pull request
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = 我的 merge request
feeds-preset-assigned-to-me = 分配给我的
feeds-preset-mentions = 提及我的
feeds-show-custom = 自定义搜索

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
   *[other] { $minutes } 分钟
}
feeds-every-hours = { $hours ->
   *[other] { $hours } 小时
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = 输入 GitHub 搜索词，例如 is:issue is:open label:bug 或 is:pr is:open author:@me。
feeds-search-note-words = 输入要查找的词，例如 crash。
feeds-token-note-github = 请使用对 issue 和 pull request 有读取权限的细粒度令牌（fine-grained token）。
feeds-token-note-forgejo = 令牌需要 read:issue 和 read:repository 权限。
feeds-token-note-gitlab = 令牌需要 read_api 范围。

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = 用户名和密码
feeds-user-label = 用户名
feeds-password-label = 密码
# Stands in the token or password field while this device holds one.
feeds-secret-saved = 已保存在此设备上
feeds-sign-in-insecure = { -brand-short-name } 无法登录地址以 http:// 开头的订阅源，因为 { -brand-short-name } 只通过 https:// 发送用户名和密码。
feeds-sign-in-forget = 删除已保存的登录凭据

## What a field still lacks, shown under the field

feeds-error-address-missing = 请输入订阅源的地址。
feeds-error-address-scheme = 请输入以 http:// 或 https:// 开头的地址。
feeds-error-server = 只需输入服务器名称，例如 codeberg.org。
feeds-error-search = 请输入搜索内容。
feeds-error-token = 请粘贴访问令牌。
