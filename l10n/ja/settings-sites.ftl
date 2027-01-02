# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = すべてのサイトの既定値
settings-sites-defaults-description = サイトごとに設定するまで、サイトはこの既定値に従います。
settings-sites-defaults-javascript = すべてのサイトで JavaScript を実行する
settings-sites-defaults-javascript-description = アドレスバーの横の JavaScript ボタンで、サイトごとに JavaScript をオンまたはオフにできます。
settings-sites-defaults-media = 自動的に始まる動画と音声
settings-sites-defaults-permissions = 許可設定

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } は、このプライベートウィンドウでのサイトごとの設定を、ウィンドウを閉じるまで保持します。
# The accessible name of the list.
settings-sites-list-label = あなたのサイト
# The heading over the list of sites.
settings-sites-heading = あなたのサイト
settings-sites-search = サイトを検索
settings-sites-add = サイトを追加
settings-sites-empty-title = サイトはまだありません
settings-sites-empty-body = サイトに対して設定を行うか、{ -brand-short-name } がサイトのズーム倍率、スペルチェックの言語、アップロードフォルダー、Cookie などのデータをこの端末に保存すると、サイトが一覧に表示されます。
settings-sites-empty-body-private = このウィンドウでサイトに対して設定を行うと、サイトが一覧に表示されます。
settings-sites-no-match-title = “{ $typed }” に一致するサイトはありません
settings-sites-no-match-body = 入力内容を確認するか、別の語句を試してください。
settings-sites-no-kind-title = この種類のサイトはありません
settings-sites-no-kind-body = 表示するサイトの種類を変えてください。
settings-sites-show-all = すべてのサイトを表示
settings-sites-show-more = さらに { $count } 件表示
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = 表示
settings-sites-filter-all = すべてのサイト
settings-sites-filter-off = すべての保護がオフ
settings-sites-filter-fingerprinting = フィンガープリント採取防止がオフ
settings-sites-filter-exceptions = フィンガープリント採取防止の例外
settings-sites-filter-hidden = 削除した要素
settings-sites-filter-js-allow = JavaScript を許可
settings-sites-filter-js-block = JavaScript をブロック
settings-sites-filter-permissions = 許可設定あり
settings-sites-filter-extensions = 拡張機能のスイッチあり
settings-sites-filter-media =
    { $choice ->
        [allow] 動画と音声: 常に許可
        [ask] 動画と音声: 毎回確認
       *[block] 動画と音声: 常に拒否
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = すべての保護がオン
settings-sites-protections-full = すべての保護がオン (Mozilla の修正なし)
settings-sites-protections-fingerprinting = フィンガープリント採取防止がオフ
settings-sites-protections-off = すべての保護がオフ

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = サイトまたはアドレス
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = サイトを追加
settings-sites-add-empty = サイトを入力するか、アドレスを貼り付けてください。
settings-sites-add-invalid = ebay.co.uk のようなサイトを入力するか、アドレスを貼り付けてください。
settings-sites-add-covers = { $site } の設定は、{ $site } のすべてのアドレスに適用されます。

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = フィンガープリント採取防止の例外: { $list }
settings-sites-differs-insecure = サイトが安全でなくても警告なしで開く
settings-sites-differs-media =
    { $choice ->
        [allow] 動画と音声: 常に許可
        [ask] 動画と音声: 毎回確認
       *[block] 動画と音声: 常に拒否
    }
settings-sites-differs-js-allow = JavaScript を許可
settings-sites-differs-js-block = JavaScript をブロック
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed = 削除した要素 { $count } 件
settings-sites-differs-extension =
    { $state ->
        [on] { $name } オン
       *[off] { $name } オフ
    }
settings-sites-differs-shown = 再表示した要素 { $count } 件
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = このサイトの個別のアドレスにのみ設定あり
settings-sites-remove = 削除
# The accessible name of settings-sites-remove.
settings-sites-remove-label = { $site } の設定を削除
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = { $site } を既定値に戻します。Cookie とログイン情報は残ります。
settings-sites-remove-title-host = { $host } の設定を削除します。すべて { $site } の設定に従うようになります。
settings-sites-remove-title-with-hosts = { $site } を既定値に戻します。{ $site } の個別のアドレスの設定は残ります。Cookie とログイン情報は残ります。
# The status line once a site's choices are removed.
settings-sites-removed = { $site } を削除しました。

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = { $site } の設定を削除しますか？
settings-sites-reset-body =
    { $count ->
        [1] { $site } の設定が既定値に戻り、{ -brand-short-name } は { $site } の要素削除ルールをマイフィルターから削除します。
       *[other] { $site } の設定が既定値に戻り、{ -brand-short-name } は { $site } の要素削除ルール { $count } 件をマイフィルターから削除します。
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [1] { $site } の設定とフィンガープリント採取防止の例外が既定値に戻り、{ -brand-short-name } は { $site } の要素削除ルールをマイフィルターから削除します。
       *[other] { $site } の設定とフィンガープリント採取防止の例外が既定値に戻り、{ -brand-short-name } は { $site } の要素削除ルール { $count } 件をマイフィルターから削除します。
    }
settings-sites-reset-confirm = 削除してルール { $count } 件を消去
settings-sites-reset-keeps = Cookie、ログイン情報、サイトデータは残ります。ログインしたままになります。

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = ダウンロードを止めます
settings-sites-hidden-show = 再表示
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = { $rule } を再表示
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = マイフィルターで開く

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices = { $first }、他 { $count } 件の設定
settings-sites-page-stored-zoom-first = ズーム { $percent }%
settings-sites-page-stored-zoom-later = ズーム { $percent }%
settings-sites-page-stored-spellcheck-first = スペルチェック: { $language }
settings-sites-page-stored-spellcheck-later = スペルチェック: { $language }
settings-sites-page-stored-upload-first = アップロードフォルダーを記憶
settings-sites-page-stored-upload-later = アップロードフォルダーを記憶
settings-sites-page-stored-data-first = サイトデータ { $size }
settings-sites-page-stored-data-later = サイトデータ { $size }
settings-sites-page-stored-cookies-first = Cookie あり
settings-sites-page-stored-cookies-later = Cookie あり
# Adds a part to the line.
settings-sites-page-row-join = { $line }、{ $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = サイト
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · 設定
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = その他
# The accessible name of that button.
settings-sites-page-more-label = このサイトのその他の操作
# The menu's item.
settings-sites-page-add-address-item = アドレスを追加...
settings-sites-page-private-note = このサイトへの変更は、このプライベートウィンドウを閉じるまで有効です
settings-sites-page-nothing-saved = { $site } について保存されているものはありません。
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = 適用先
settings-sites-page-scope-whole = サイト全体
# The last choice in that menu.
settings-sites-page-scope-add-address = アドレスを追加...
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = { $site } のアドレス
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = アドレスを追加
settings-sites-page-add-address-covers-host = 許可設定は { $address } だけに保存されます。その他の設定は { $host } に適用されます。
settings-sites-page-add-address-covers-site = 許可設定は { $address } だけに保存されます。その他の設定はサイト全体に適用されます。
settings-sites-page-add-address-empty = { $site } のアドレスを入力してください。
settings-sites-page-add-address-invalid = { $site } のアドレスを入力してください。
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = サイト全体
settings-sites-page-whole-note = これらの設定は、{ $site } のすべてのアドレスに適用されます。
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = { $host } の設定
settings-sites-page-host-note = { $host } に設定していない項目は、サイト全体の設定に従います。

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = 既定
settings-sites-page-protections = 保護
settings-sites-page-protections-description = 保護はトラッカーと広告をブロックし、フィンガープリント採取を防ぎます。
settings-sites-page-media = 動画と音声
settings-sites-page-media-default =
    { $choice ->
        [allow] すべてのサイトの既定値: 常に許可
        [ask] すべてのサイトの既定値: 毎回確認
       *[block] すべてのサイトの既定値: 常に拒否
    }
settings-sites-page-exceptions = フィンガープリント採取防止の例外
settings-sites-page-exceptions-description = この一覧にあるスクリプトは、端末の詳細情報を読み取れます。
settings-sites-page-exceptions-protection-off = このサイトではフィンガープリント採取防止がオフのため、サイトはすべての値を読み取れる可能性があります。
settings-sites-page-exceptions-private = プライベートウィンドウでは、フィンガープリント採取防止の例外を保持できません。
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = 許可
settings-sites-page-javascript-blocked = ブロック
settings-sites-page-javascript-default-allowed = すべてのサイトの既定値: 許可
settings-sites-page-javascript-default-blocked = すべてのサイトの既定値: ブロック
settings-sites-page-keep-links = リンクをこのタブ内で開く
settings-sites-page-keep-links-description = { $site } のページ間のリンクは、新しいタブやウィンドウを開けなくなります。
settings-sites-page-identify-as-chrome = Chrome として認識させる
settings-sites-page-identify-as-chrome-description = このサイトに、Chrome を使っていると伝えます。他のブラウザーをブロックしたり、他のブラウザーでは正しく動作しなかったりするサイトがあります。この設定を変更すると、サイトの開いているタブが再読み込みされます。
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = 拡張機能

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = 許可設定
settings-sites-page-permissions-description = これらはすべての Workspace に適用されます。
settings-sites-page-permissions-none = { $site } に保存された許可設定はありません。
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } ({ $scheme } ページ)
settings-sites-page-permission-name-address = { $label } ({ $address })
settings-sites-page-permission-name-scheme-address = { $label } ({ $address } の { $scheme } ページ)
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = 既定 ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = 許可
settings-sites-page-cookie-block = ブロック
settings-sites-page-permission-granted-by-default = { -brand-short-name } が既定で許可しています
settings-sites-page-permission-cookie-exception = Cookie 設定の例外

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = 削除した要素
settings-sites-page-hidden-every-port = 削除した要素は、{ $host } のすべてのポートで削除されたままになります。
settings-sites-page-hidden-empty-title = 削除したものはまだありません
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = [このサイトから削除] で削除したサイトの部分がここに表示されます。
settings-sites-page-hidden-inherited = { $host } は、サイト全体のルール { $count } 件にも従います。
settings-sites-page-markup = Markup メモ
settings-sites-page-markup-empty-title = Markup メモはありません
settings-sites-page-markup-empty-body = このサイトのページに Markup で作成したメモがここに表示されます。
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes = { $count } 件のメモ
settings-sites-page-markup-open = 開く
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = { $page } を開く
settings-sites-page-markup-clear = Markup メモを消去
settings-sites-page-markup-clear-title = { $site } の Markup メモを消去しますか？
settings-sites-page-markup-clear-body = { $count } 件のメモとその返信が、すべての端末から削除されます。
settings-sites-page-markup-clear-confirm = 消去
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = 削除
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = 削除しました
settings-sites-page-style-undo = 元に戻す
settings-sites-page-style-inherited-site = { $style }。この Colorshift はサイト全体に保存されています。
settings-sites-page-style-inherited-host = { $style }。この Colorshift は { $host } に保存されています。
settings-sites-page-style-empty-title = Colorshift はまだありません
settings-sites-page-style-empty-body = Colorshift で選んだ色、テーマ、フォントがここに表示されます。

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = サイトデータ
settings-sites-page-data-reading = 保存されたデータを読み取っています。完了すると、Workspace とサイズがここに表示されます。
settings-sites-page-data-reading-slow = 保存されたデータの読み取りに時間がかかっています。
settings-sites-page-data-empty-title = Cookie とサイトデータはありません
settings-sites-page-data-empty-body = このサイトがこの端末に保存したものがここに表示されます。
settings-sites-page-data-shared = 共有 Cookie ジャー
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = 隔離
# A Workspace with no name.
settings-sites-page-data-untitled = 名称未設定の Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = 削除された Workspace
settings-sites-page-data-removed-description = Workspace は削除されました
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Cookie のみ
settings-sites-page-data-clear = 消去
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = 消去: { $name }
settings-sites-page-data-not-cleared = 消去されていません。{ -brand-short-name } はディスクに書き込めませんでした。
settings-sites-page-data-clear-again = 再試行
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = もう一度消去: { $name }
settings-sites-page-data-clear-everywhere = すべての場所で消去
settings-sites-page-clear-everywhere-title = { $site } をすべての場所で消去しますか？
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = 消去すると、すべての Workspace で { $site } からログアウトします。
settings-sites-page-clear-everywhere-body = 消去すると、すべての Workspace で { $site } からログアウトし、サイトの Cookie とサイトデータが削除されます。
settings-sites-page-clear-everywhere-body-size = 消去すると、すべての Workspace で { $site } からログアウトし、{ $size } の Cookie とサイトデータが削除されます。
settings-sites-page-clear-everywhere-body-places = 消去すると、すべての Workspace で { $site } からログアウトし、{ $places } からサイトの Cookie とサイトデータが削除されます。
settings-sites-page-clear-everywhere-body-size-places = 消去すると、すべての Workspace で { $site } からログアウトし、{ $places } から { $size } の Cookie とサイトデータが削除されます。
settings-sites-page-clear-everywhere-confirm = 消去してログアウト
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = 共有 Cookie ジャー
settings-sites-page-data-place-removed = 削除された Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = このサイトを忘れる
settings-sites-page-forget-description = { -brand-short-name } が { $site } について保持しているものを、すべての Workspace で消去します。
settings-sites-page-forget-nothing = 忘れるものはありません。
settings-sites-page-forget-button = 忘れる...
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } を忘れました
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = 再試行
