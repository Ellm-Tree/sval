# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = 種類
feeds-kind-group = グループ
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed は、フォローしている投稿、プルリクエスト、Issue ごとにタブが自動で追加されるグループです。{ " " }
feeds-about-learn-more = 詳細情報

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = サービス
feeds-address-label = フィードのアドレス
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = サーバー
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = 表示
feeds-search-label = 検索
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = 種別
feeds-token-label = アクセストークン
# A button that opens the service's page for making an access token.
feeds-token-page = トークンのページを開く
# The label of the menu of the lengths of time below.
feeds-every-label = 更新間隔
feeds-hide-read = 読んだ投稿を隠す

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = レビュー依頼
feeds-preset-my-pull-requests = 自分のプルリクエスト
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = 自分のマージリクエスト
feeds-preset-assigned-to-me = 自分に割り当て
feeds-preset-mentions = メンション
feeds-show-custom = カスタム検索

## The kind of item a custom search finds

feeds-type-pulls = プルリクエスト
# GitLab's name for pull requests.
feeds-type-merge-requests = マージリクエスト
feeds-type-issues = Issue

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
   *[other] { $minutes } 分
}
feeds-every-hours = { $hours ->
   *[other] { $hours } 時間
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = GitHub の検索語句を入力してください。例: is:issue is:open label:bug や is:pr is:open author:@me
feeds-search-note-words = 探したい語句を入力してください。例: crash
feeds-token-note-github = Issue とプルリクエストの読み取りアクセス権を持つ fine-grained トークンを使用してください。
feeds-token-note-forgejo = トークンには read:issue と read:repository が必要です。
feeds-token-note-gitlab = トークンには read_api スコープが必要です。

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = ユーザー名とパスワード
feeds-user-label = ユーザー名
feeds-password-label = パスワード
# Stands in the token or password field while this device holds one.
feeds-secret-saved = この端末に保存済み
feeds-sign-in-insecure = { -brand-short-name } は、アドレスが http:// で始まるフィードにはログインできません。{ -brand-short-name } がユーザー名とパスワードを送信するのは https:// の場合だけです。
feeds-sign-in-forget = 保存したログイン情報を削除

## What a field still lacks, shown under the field

feeds-error-address-missing = フィードのアドレスを入力してください。
feeds-error-address-scheme = http:// または https:// で始まるアドレスを入力してください。
feeds-error-server = codeberg.org のように、サーバー名だけを入力してください。
feeds-error-search = 検索語句を入力してください。
feeds-error-token = アクセストークンを貼り付けてください。
