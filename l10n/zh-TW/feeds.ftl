# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = 類型
feeds-kind-group = 群組
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed 是一種會自動填入分頁的群組，追蹤的每篇文章、pull request 或 issue 各有一個分頁。{ " " }
feeds-about-learn-more = 了解更多

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = 服務
feeds-address-label = 訊息來源網址
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = 伺服器
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = 顯示
feeds-search-label = 搜尋
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = 類型
feeds-token-label = 存取權杖
# A button that opens the service's page for making an access token.
feeds-token-page = 開啟權杖頁面
# The label of the menu of the lengths of time below.
feeds-every-label = 重新整理間隔
feeds-hide-read = 文章讀過後隱藏

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = 審查請求
feeds-preset-my-pull-requests = 我的 pull request
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = 我的 merge request
feeds-preset-assigned-to-me = 指派給我
feeds-preset-mentions = 提及我
feeds-show-custom = 自訂搜尋

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes } 分鐘
feeds-every-hours = { $hours } 小時

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = 請輸入 GitHub 搜尋語法，例如 is:issue is:open label:bug 或 is:pr is:open author:@me。
feeds-search-note-words = 請輸入要尋找的字詞，例如 crash。
feeds-token-note-github = 請使用對 issue 與 pull request 有讀取權限的 fine-grained token。
feeds-token-note-forgejo = 權杖需要 read:issue 與 read:repository。
feeds-token-note-gitlab = 權杖需要 read_api 範圍。

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = 使用者名稱與密碼
feeds-user-label = 使用者名稱
feeds-password-label = 密碼
# Stands in the token or password field while this device holds one.
feeds-secret-saved = 已儲存在此裝置上
feeds-sign-in-insecure = { -brand-short-name } 無法登入網址開頭為 http:// 的訊息來源，因為 { -brand-short-name } 只會透過 https:// 傳送使用者名稱與密碼。
feeds-sign-in-forget = 刪除已儲存的登入資料

## What a field still lacks, shown under the field

feeds-error-address-missing = 請輸入訊息來源的網址。
feeds-error-address-scheme = 請輸入開頭為 http:// 或 https:// 的網址。
feeds-error-server = 請只輸入伺服器名稱，例如 codeberg.org。
feeds-error-search = 請輸入搜尋內容。
feeds-error-token = 請貼上存取權杖。
