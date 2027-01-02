# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = 安全ではありません
site-protection-label-dangerous = 危険なサイト

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = 保護はオンです
site-protection-name-off = このサイトでは保護がオフです
site-protection-name-trackers = 保護: { $trackers } 個のトラッカーをブロック
site-protection-name-ads = 保護: { $ads } 個の広告をブロック
site-protection-name-trackers-ads = 保護: { $trackers } 個のトラッカーと { $ads } 個の広告をブロック
site-protection-name-fingerprinters = 保護: { $fingerprinters } 件のフィンガープリント採取を阻止
site-protection-name-trackers-fingerprinters = 保護: { $trackers } 個のトラッカーをブロック、{ $fingerprinters } 件のフィンガープリント採取を阻止
site-protection-name-ads-fingerprinters = 保護: { $ads } 個の広告をブロック、{ $fingerprinters } 件のフィンガープリント採取を阻止
site-protection-name-trackers-ads-fingerprinters = 保護: { $trackers } 個のトラッカーと { $ads } 個の広告をブロック、{ $fingerprinters } 件のフィンガープリント採取を阻止
# What is wrong with the connection, then what the protections did.
site-protection-name-http = 接続は安全ではありません。{ $protections }
site-protection-name-mixed = このページの一部は安全ではありません。{ $protections }
site-protection-name-exception = このサイトの証明書はあなたが信頼したものです。{ -brand-short-name } は証明書を検証できませんでした。{ $protections }
site-protection-name-dangerous = 危険なサイトです。{ -brand-short-name } がこのサイトをブロックしました。
site-protection-name-cert-error = 証明書エラーです。{ -brand-short-name } はページを読み込みませんでした。
site-protection-name-https-only-error = 接続は安全ではありません。{ -brand-short-name } はページを読み込みませんでした。
site-protection-name-net-error = ページは読み込まれていません。
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · { $month } にデータ漏洩
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = 保護はウェブサイトにのみ適用されます。
site-protection-internal-extension-name = { $extension } (拡張機能のページ)。保護はウェブサイトにのみ適用されます。
site-protection-internal-file-name = ローカルファイル。保護はウェブサイトにのみ適用されます。
site-protection-internal-sval-name = { -brand-short-name } のページ。保護はウェブサイトにのみ適用されます。

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = ウェブサイトではありません
site-protection-internal-extension-status = 拡張機能のページ
site-protection-internal-extension-line = 拡張機能のページです
site-protection-internal-file-title = ローカルファイル
site-protection-internal-file-status = この端末上
site-protection-internal-file-line = この端末上のファイルです
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = { -brand-short-name } 自身のページ
site-protection-internal-sval-line = { -brand-short-name } に組み込まれています
site-protection-internal-well = ブロックとサイトの操作は、{ -brand-short-name } 自身のページ、ローカルファイル、拡張機能には適用されません。あなたが求めない限り、このページの内容がネットワークに出ることはありません。
site-protection-internal-well-other = このページにはウェブアドレスがないため、ブロックとサイトの操作は適用されません。

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = 保護
# The line under the site's name.
site-protection-status-on = 保護はオンです
site-protection-status-off = このサイトでは保護がオフです
site-protection-status-not-loaded = ページは読み込まれていません
# The button that goes back from a list or from the connection's details.
site-protection-back = 戻る
site-protection-footer-sync = あなたの設定はすべての端末に同期されます。
site-protection-footer-private = プライベートウィンドウでの設定は、ウィンドウを閉じるまで有効で、同期されることはありません。
# A link to Settings' list of sites.
site-protection-manage-sites = サイトを管理

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = このページ
# The heading while protections are off for the site.
site-protection-rows-allowed = このページで許可したもの
site-protection-list-trackers = ブロックしたトラッカー
site-protection-list-trackers-on = { $site } でブロックしたトラッカー
site-protection-list-ads = ブロックした広告
site-protection-list-ads-on = { $site } でブロックした広告
site-protection-list-fingerprinting = 阻止したフィンガープリント採取
site-protection-list-fingerprinting-on = { $site } で阻止したフィンガープリント採取
site-protection-list-allowed = 読み込まれたトラッカー
site-protection-list-allowed-on = { $site } で読み込まれたトラッカー
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas が偽の値を返しました
site-protection-false-fonts = フォントが偽の値を返しました
site-protection-false-canvas-fonts = Canvas とフォントが偽の値を返しました
site-protection-list-empty = 現在、このページには何もありません。
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = その他
# The button that copies a listed site's addresses.
site-protection-list-copy = コピー

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = 設定
site-protection-switches-site = このサイト
site-protection-switches-note = 変更するとタブが再読み込みされます
site-protection-main = 保護
site-protection-main-site = このサイトの保護
site-protection-main-sub = トラッカーと広告をブロックし、フィンガープリント採取を防ぎます。
site-protection-fp = フィンガープリント採取防止
site-protection-fp-sub = オフにすると、サイトが端末の実際の値を読み取れるようになります。
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = オンにすると、このサイトで完全な保護を維持します。
site-protection-fp-private-fix = プライベートウィンドウでは、このサイトに常に Mozilla の修正が使われるため、ここで完全な保護をオンにすることはできません。
site-protection-fp-private = プライベートウィンドウでは、フィンガープリント採取防止だけをオフにすることはできません。代わりに、このサイトのすべての保護をオフにしてください。
site-protection-compat = Mozilla の修正によりこのサイトでの保護が弱まるため、サイトはあなたの端末を識別しやすくなります。

## The connection's line in the protection panel

site-connection-line-secure = 安全な接続
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = セキュリティソフトウェアまたは IT 部門がこのサイトを見ることができます
site-connection-line-blocked-parts = { -brand-short-name } がこのページの安全でない部分をブロックしました
site-connection-line-associated = 別のページから開かれました
site-connection-line-http = 安全でない接続
site-connection-line-mixed = このページの一部は安全ではありません
site-connection-line-exception = 証明書の例外
site-connection-line-cert-error = 証明書エラー
site-connection-line-https-only-error = 安全でない接続
site-connection-line-dangerous = 危険なサイト
site-connection-line-net-error = 未接続
site-connection-line-local = 表示する接続はありません
site-connection-note-custom-root = ウイルス対策ソフトウェアや職場では、この方法でウェブサイトを検査することがよくあります。
site-connection-note-blocked-parts = このページは、他者が改ざんできる方法で一部を読み込もうとしたため、{ -brand-short-name } がその部分をブロックしました。ページの一部が動作しない場合は、おそらくこれが原因です。

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = この接続はプライベートではありません
site-connection-card-http-body = パスワードやカード番号など、ここで入力する内容は、ネットワーク上の他者に読み取られたり書き換えられたりする可能性があります。
site-connection-card-mixed-title = このページの一部はプライベートではありません
site-connection-card-mixed-body = このページの一部の画像やメディアは暗号化なしで読み込まれるため、ネットワーク上の他者が見たり書き換えたりできます。
site-connection-card-exception-title = この証明書を信頼することを選択しました
site-connection-card-exception-body = { -brand-short-name } は、このサイトの運営者を検証できませんでした。
site-connection-card-cert-error-title = { -brand-short-name } はこのページを読み込みませんでした
site-connection-card-cert-error-body = { -brand-short-name } はこのサイトの証明書を検証できませんでした。誰かがこのサイトになりすましている可能性があります。
site-connection-card-https-only-error-title = { -brand-short-name } はこのページを読み込みませんでした
site-connection-card-https-only-error-body = このサイトは安全な接続を提供しておらず、HTTPS-Only モードがオンになっています。
site-connection-card-dangerous-title = { -brand-short-name } がこのサイトをブロックしました
site-connection-card-dangerous-body = このサイトは、情報を盗んだり有害なソフトウェアをインストールしたりすると報告されています。

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = 安全な接続
site-connection-view-secure-sub = このサイトは { $site } で、送信する内容は暗号化されます。
site-connection-view-mixed-title = このページの一部は安全ではありません
site-connection-view-mixed-sub = ページは暗号化されていますが、一部の画像やメディアは暗号化されていません。
site-connection-view-exception-title = この証明書を信頼しています
site-connection-view-exception-sub = { -brand-short-name } は証明書を検証できませんでした。あなたがこのサイトに例外を追加しました。
site-connection-view-http-title = 安全でない接続
site-connection-view-http-sub = { $site } は HTTPS を使用していません。送信する内容はネットワーク上で読み取られる可能性があります。
site-connection-view-cert-error-title = 証明書エラー
site-connection-view-cert-error-sub = { -brand-short-name } はこのサイトの証明書を検証できなかったため、ページを読み込みませんでした。
site-connection-view-https-only-error-title = 安全でない接続
site-connection-view-https-only-error-sub = { $site } には安全なバージョンがないため、{ -brand-short-name } はサイトを開きませんでした。
site-connection-view-dangerous-title = 危険なサイト
site-connection-view-dangerous-sub = このサイトは有害と報告されているため、{ -brand-short-name } はサイトを読み込みませんでした。
# Opens the page's details in a window of their own.
site-connection-more = 詳細情報
# Under "More information": the name of the window that opens.
site-connection-more-sub = ページ情報

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = 検証された運営者
site-cert-not-verified = 未検証
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (EU で検証済み)
site-cert-issued-by = 発行者
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (自己署名)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (この端末にインストール済み)
# The dates the certificate is good for.
site-cert-valid = 有効期間
site-cert-encryption = 暗号化
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = なし
site-cert-remove-exception = 証明書の例外を削除
site-cert-remove-exception-hint = { -brand-short-name } は再び警告を表示し、このサイトの読み込みを止めます。

## HTTPS-Only Mode in the connection's details

site-https-only-label = このサイトで HTTPS-Only
site-https-only-note = 例外を設定したためオフになっています。オンにすると、まず HTTPS を試します。タブが再読み込みされます。
site-https-only-note-private = このサイトに例外を設定したためオフになっています。プライベートウィンドウでは例外を削除できません。
site-https-only-note-saved = このサイトでは、すべての端末でオフになっています。オンにすると、再び警告が表示されます。タブが再読み込みされます。
site-https-only-open = サイトを開く
site-https-only-always-devices = すべての端末で常に開く
site-https-only-always = このサイトを常に警告なしで開く

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = このサイトでデータ漏洩がありました
site-breach-meta-accounts = { $month } · { $accounts } 件のアカウント
site-breach-body = このサイトにアカウントがある場合は、パスワードを変更してください。
site-breach-body-exposed = 流出した情報: { $classes }。このサイトにアカウントがある場合は、パスワードを変更してください。
site-breach-source = データ提供: { $source }
site-breach-dismiss = 閉じる

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = サイトの設定
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = サイトの設定。このサイトには Colorshift があります。
site-controls-remove-name = このサイトから削除
site-controls-remove-count = このサイトから削除 (ここで要素を削除しているルール: { $count } 件)
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = このサイトから削除: オン。クリックすると終了します。
site-controls-remove-off-private = このサイトから削除 (プライベートウィンドウではオフ)
site-controls-remove-off-no-site = このサイトから削除 (ウェブサイトのみ)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (再読み込みするまで { $count } 個を取り除いています)
site-controls-snip-on = Snip: オン。クリックすると終了します。
site-controls-snip-off-no-site = Snip (ウェブサイトのみ)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (このページでは使えません)
site-controls-markup-on = Markup: オン。クリックすると終了します。
site-controls-colorshift-name = このサイトを Colorshift
site-controls-colorshift-off-private = このサイトを Colorshift (プライベートウィンドウではオフ)
site-controls-colorshift-off-no-site = このサイトを Colorshift (ウェブサイトのみ)
site-controls-clean-address-name = クリーンなアドレスをコピー

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = 動画と音声
site-controls-media-sharing-screen = 動画と音声: 再生中。このページが画面を共有している間は、動画と音声を停止できません。
site-controls-media-using-device = 動画と音声: 再生中。このページがカメラまたはマイクを使用している間は、動画と音声を停止できません。
site-controls-media-allowed-visit = 動画と音声: 今回の訪問では許可。クリックすると停止します。
site-controls-media-allowed-always = 動画と音声: このサイトでは常に許可。クリックすると停止します。
site-controls-media-allowed = 動画と音声: 許可。クリックすると停止します。
site-controls-media-asked =
    { $what ->
        [video] 動画と音声: このページが動画を再生しようとしました。クリックすると今回の訪問で許可します。
        [audio] 動画と音声: このページが音声を再生しようとしました。クリックすると今回の訪問で許可します。
       *[media] 動画と音声: このページがメディアを再生しようとしました。クリックすると今回の訪問で許可します。
    }
site-controls-media-stopped-visit = 動画と音声: 今回の訪問では停止。クリックすると今回の訪問で許可します。
site-controls-media-blocked-always = 動画と音声: このサイトでは常に拒否。クリックすると今回の訪問で許可します。
site-controls-media-blocked = 動画と音声: ブロック。クリックすると今回の訪問で許可します。

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } が動画を再生しようとしています。
        [audio] { $host } が音声を再生しようとしています。
       *[media] { $host } がメディアを再生しようとしています。
    }
site-media-ask-allow-visit = 今回の訪問で許可
site-media-ask-allow-visit-accesskey = A
site-media-ask-block-visit = 今回の訪問では許可しない
site-media-ask-block-visit-accesskey = D
site-media-ask-allow-always = 常に許可
site-media-ask-allow-always-accesskey = L

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = カメラ
site-kind-microphone = マイク
site-kind-screen = 画面
site-kind-geo = 位置情報
site-kind-xr = VR ヘッドセット
site-kind-serial = シリアルデバイス
site-kind-desktop-notification = 通知
site-kind-persistent-storage = ストレージ
site-kind-storage-access = Cookie
# Stands for a kind that has no name of its own.
site-kind-other = 許可設定

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = カメラ: 使用中。クリックするとミュートします。
site-controls-live-camera-muted = カメラ: ミュート中。クリックするとミュートを解除します。
site-controls-live-microphone = マイク: 使用中。クリックするとミュートします。
site-controls-live-microphone-muted = マイク: ミュート中。クリックするとミュートを解除します。
site-controls-live-screen = 画面を共有中です。クリックすると停止または変更できます。
site-controls-live-xr = VR ヘッドセット: 使用中。クリックするとサイトの設定を開きます。
site-controls-live-serial = シリアルデバイス: 使用中。クリックするとサイトの設定を開きます。
site-controls-location-asking = 位置情報: このサイトが許可を求めています。確認が開いています。
site-controls-location-waiting = 位置情報: このサイトが許可を求めています。クリックすると回答できます。
site-controls-location-live = 位置情報: 使用中。クリックすると、このサイトの位置情報をブロックしてページを再読み込みします。
site-controls-location-blocked = 位置情報: ブロック。このページが位置情報を使おうとしました。クリックすると、このサイトの位置情報を許可してページを再読み込みします。

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: このサイトが許可を求めています。確認が開いています。
site-controls-ask-waiting = { $name }: このサイトが許可を求めています。クリックすると回答できます。
site-controls-ask-blocked = { $name }: このサイトではブロック。このページが使おうとしました。クリックするとサイトの設定を開きます。
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said }{ $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = サイトの設定
# Under the site's name at the top of the menu.
site-menu-status = サイトの設定
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = タブが再読み込みされます
# A button on a row that puts the row's button beside the address.
site-menu-pin = アドレスバーにピン留め
site-menu-unpin = アドレスバーからピン留めを外す
# Under a setting that a private window shows and can't change.
site-menu-private-setting = プライベートウィンドウでは、この設定を変更できません。

## The site menu's section for the devices a page is using

site-menu-in-use-heading = 現在使用中
site-menu-sharing-screen = 画面を共有中
site-menu-sharing-window = ウィンドウを共有中
site-menu-sharing-tab = タブを共有中
site-menu-stop = 停止
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = 共有を停止
site-menu-mute = ミュート
site-menu-unmute = ミュートを解除
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = カメラをミュート
site-menu-unmute-camera = カメラのミュートを解除
site-menu-mute-microphone = マイクをミュート
site-menu-unmute-microphone = マイクのミュートを解除

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = このサイトの色、テーマ、フォントを変更します
site-menu-colorshift-off-private = Colorshift は変更を保存するため、プライベートウィンドウではオフです。
site-menu-address-heading = アドレス
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = 追跡パラメーターを除きます
site-menu-clean-address-untracked = { -brand-short-name } が知っている追跡パラメーターはありません
site-menu-markup-heading = Markup
site-menu-markup-create = Markup を作成
site-menu-markup-exit = Markup を終了
site-menu-markup-sub = このページのハイライト、ToDo、コメント
site-menu-markup-off = このページでは Markup を使えません

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = 要素
site-menu-remove-label = このサイトから削除...
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = 要素を削除...
site-menu-remove-sub = 訪問するたびに毎回
site-menu-remove-off-private = 要素の削除はルールを保存するため、プライベートウィンドウではオフです。
site-menu-snip-label = Snip...
site-menu-snip-sub = 再読み込みするまで

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = このサイトの削除ルール
site-rules-label-scope = { $scope } の削除ルール
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = 全 { $count } 件を設定で表示
site-rules-manage = 設定で管理
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] 現在、このページでは何も削除していません
       *[other] このページで { $count } 個の要素を削除しています
    }
site-rule-stops-download = このサイトでダウンロードを止めます
site-rule-turned-off-on = { $host } ではオフ
site-rule-set-for-site = サイト全体に設定
site-rule-set-for-scope = { $scope } に設定
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = このルールを削除
site-rule-delete-named = このルールを削除: { $rule }
site-rule-delete-or-turn-on = このルールを削除、またはオンに戻す
site-rule-delete-or-turn-on-named = このルールを削除、またはオンに戻す: { $rule }
site-rule-delete-or-turn-off = このルールを削除、またはオフにする
site-rule-delete-or-turn-off-named = このルールを削除、またはオフにする: { $rule }
site-rule-delete-for-site = サイト全体のルールを削除
site-rule-delete-for-scope = { $scope } のルールを削除
site-rule-turn-on-for = { $host } でルールをオンに戻す
site-rule-turn-off-on = { $host } でルールをオフにする

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = 動画と音声
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = このサイトの動画と音声
site-menu-media-label-scope = { $scope } の動画と音声
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = このサイトの JavaScript
site-menu-javascript-label-scope = { $scope } の JavaScript
site-menu-javascript-on = JavaScript はオンです
site-menu-javascript-off = JavaScript はオフです
site-menu-javascript-note = JavaScript をオフにすると、一部のサイトが正しく動作しなくなります。
site-menu-javascript-private = プライベートウィンドウでは、この設定を変更できません。
site-menu-links-heading = リンク
site-menu-keep-links = リンクをこのタブ内で開く
site-menu-keep-links-note = { $scope } のページ間のリンクは、新しいタブやウィンドウを開けなくなります。
site-menu-compatibility-heading = 互換性
site-menu-identify-as-chrome = Chrome として認識させる
site-menu-identify-as-chrome-note = このサイトに、Chrome を使っていると伝えます。他のブラウザーをブロックしたり、他のブラウザーでは正しく動作しなかったりするサイトがあります。
# The section's heading and the slider's name.
site-menu-zoom = ズーム
site-menu-zoom-reset = リセット
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = 許可設定
site-menu-permissions-scope = これらの許可設定は { $host } だけのものです。
site-menu-storage-grants-heading = このサイトでログイン状態を維持できる埋め込みサイト
# The permission to open one kind of link in another app.
site-permission-open-links = { $type } リンクを開く
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = { $label } を消去
# Beside a camera or microphone the page is using.
site-permission-in-use = 使用中
site-permission-allowed-visit = 今回の訪問で許可
# Under the pop-ups permission.
site-permission-popups-blocked = このページで { $count } 個をブロック

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Cookie とサイトデータを消去
site-menu-clear-data-title = { $site } の Cookie とサイトデータを消去しますか？
site-menu-clear-data-body = このサイトからログアウトし、タブが再読み込みされます。
site-menu-clear-data-cancel = キャンセル
site-menu-clear-data-go = 消去して再読み込み

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = このアドレスのみ
site-scope-wide-sub = サイト全体

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = { $name } に設定していない項目は、サイト全体の設定に従います。
site-scope-follows-host = ポート { $port } に設定していない項目は、{ $host } の設定に従います。
# Shown under a field that takes the address.
site-scope-covers-host = { $name } の設定は、{ $name } 配下のすべてのアドレスに適用されます。{ $name } に設定していない項目は、サイト全体の設定に従います。
site-scope-covers-port = { $name } の設定は、ポート { $port } だけに適用されます。ポート { $port } に設定していない項目は、{ $host } の設定に従います。

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
       *[other] { $host } には次の項目について独自の設定があります: { $list }
    }
site-scope-kind-style = スタイル
site-scope-kind-fingerprinting = フィンガープリント採取防止
site-scope-kind-protections = 保護
site-scope-kind-javascript = JavaScript
site-scope-kind-links = リンク
site-scope-kind-identify-as-chrome = Chrome として認識させる
site-scope-kind-media = 動画と音声

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = 許可
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = セッション中のみ許可
site-permission-block = ブロック
site-permission-ask = 毎回確認
# The permission that lets a site offer to install an extension.
site-permission-install = 拡張機能のインストール

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = 拡張機能をインストールできます
site-permission-install-blocked = 拡張機能をインストールできません
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: 許可
        [session] { $label }: セッション中のみ許可
        [ask] { $label }: 毎回確認
       *[blocked] { $label }: ブロック
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } ({ $host })
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (既定)

## Whether a site may play video and audio by itself

site-media-allow = 常に許可
site-media-ask = 毎回確認
site-media-block = 常に拒否

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = このサイトを Colorshift...
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = サイトの見た目を変更できます。変更はすべての端末に同期されます。
site-style-close = 閉じる
site-style-reset = リセット
site-style-cancel = キャンセル
site-style-save = 保存
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = このサイトには Colorshift があります。

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = 色
site-style-wheel-line = 大きい点をドラッグすると、ページに色合いが付きます。点が中心から離れるほど、色合いが強くなります。
# The name of the dot that tints the page's light colors.
site-style-light-colors = 明るい色
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = 暗い色
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] 赤、強さ { $strength } パーセント
        [orange] オレンジ、強さ { $strength } パーセント
        [yellow] 黄、強さ { $strength } パーセント
        [green] 緑、強さ { $strength } パーセント
        [teal] 青緑、強さ { $strength } パーセント
        [blue] 青、強さ { $strength } パーセント
        [purple] 紫、強さ { $strength } パーセント
       *[pink] ピンク、強さ { $strength } パーセント
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] 赤
        [orange] オレンジ
        [yellow] 黄
        [green] 緑
        [teal] 青緑
        [blue] 青
        [purple] 紫
       *[pink] ピンク
    }
site-style-tint-none = 色合いなし
site-style-contrast = コントラスト
site-style-brightness = 明るさ
site-style-saturation = 彩度
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = 変更なし
site-style-adjustment-more = { $percent } パーセント増
site-style-adjustment-less = { $percent } パーセント減

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = テーマ
site-style-theme-auto = 自動
site-style-theme-light = ライト
site-style-theme-dark = ダーク
site-style-font = フォント
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = フォント: { $font }
# The page's own font.
site-style-font-original = オリジナル
site-style-font-system = システム
site-style-font-serif = セリフ
site-style-font-mono = 等幅
# A font that is easy to read.
site-style-font-readable = 読みやすい

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] 赤の色合い
        [orange] オレンジの色合い
        [yellow] 黄の色合い
        [green] 緑の色合い
        [teal] 青緑の色合い
        [blue] 青の色合い
        [purple] 紫の色合い
       *[pink] ピンクの色合い
    }
site-style-summary-contrast-first = コントラスト { $value }
site-style-summary-contrast = コントラスト { $value }
site-style-summary-brightness-first = 明るさ { $value }
site-style-summary-brightness = 明るさ { $value }
site-style-summary-saturation-first = 彩度 { $value }
site-style-summary-saturation = 彩度 { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] ライトテーマ
       *[dark] ダークテーマ
    }
site-style-summary-theme =
    { $theme ->
        [light] ライトテーマ
       *[dark] ダークテーマ
    }
site-style-summary-font-first =
    { $font ->
        [system] システムフォント
        [serif] セリフフォント
        [mono] 等幅フォント
       *[readable] 読みやすいフォント
    }
site-style-summary-font =
    { $font ->
        [system] システムフォント
        [serif] セリフフォント
        [mono] 等幅フォント
       *[readable] 読みやすいフォント
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = 削除したい部分をクリックしてください
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = 選択
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = { $element } を削除
site-picker-snip-title = 取り除きたい部分をクリックしてください
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Snip
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = { $element } を取り除く

## The kinds of element the label and the slider name.

site-picker-element-image = 画像
site-picker-element-link = リンク
site-picker-element-frame = フレーム
site-picker-element-video = 動画
site-picker-element-audio = 音声
site-picker-element-sidebar = サイドバー
site-picker-element-navigation = ナビゲーション
site-picker-element-header = ヘッダー
site-picker-element-footer = フッター
site-picker-element-section = セクション
site-picker-element-button = ボタン
site-picker-element-dialog = ダイアログ
# Any other element.
site-picker-element-box = ボックス

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = このサイトから削除
# The card's title, and the button that saves the rule.
site-picker-remove-from = { $site } から削除
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = 削除するサイト:
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = 削除する範囲
site-picker-count = このページで { $count } 個の要素を削除します
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = ダウンロードも止める
site-picker-download-sub-image = この画像は、このサイトでまったく読み込まれなくなります。
site-picker-download-sub-frame = このフレームは、このサイトでまったく読み込まれなくなります。
site-picker-download-sub-video = この動画は、このサイトでまったく読み込まれなくなります。
site-picker-download-sub-audio = この音声は、このサイトでまったく読み込まれなくなります。
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = マイフィルターに保存されます。あなたの端末に同期されます。
site-picker-cancel = キャンセル
site-picker-remove = 削除

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = { $site } から削除しました
site-picker-snipped = 取り除きました。再読み込みすると要素が元に戻ります。
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = ここでは [このサイトから削除] はオフです。

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = { $site } を忘れますか？
# The list of parts follows.
site-forget-body = すべての Workspace で、次のものを消去します:
# The button that forgets the site.
site-forget-ok = { $site } を忘れる
site-forget-cancel = キャンセル
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = すべての端末
# The heading over the parts kept on this device alone.
site-forget-on-this-device = この端末
site-forget-foot = { -brand-short-name } は、同期されているものを他の端末からも削除します。{ $site } を忘れる操作は取り消せません。
site-forget-foot-unsynced = { -brand-short-name } は、同期されているものを他の端末からも削除します。{ $site } を忘れる操作は取り消せません。{ $site } の履歴の一部は、他の端末に残ることがあります。

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = このサイトの設定
site-forget-part-exceptions = フィンガープリント採取防止の例外
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = 要素削除ルール
site-forget-part-favorites = お気に入りとピン
site-forget-part-archive = アーカイブしたタブ
site-forget-part-history = 履歴
site-forget-part-downloads = ダウンロード
site-forget-part-data = Cookie とサイトデータ
site-forget-part-caches = キャッシュ
site-forget-part-permissions = 許可設定
site-forget-part-cert-exceptions = 証明書の例外
# The settings saved for single addresses of the site.
site-forget-part-hosts = { $site } の個別のアドレスの設定

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits = { $count } 回の訪問
# How many addresses of the site have settings of their own.
site-forget-hosts = { $count } 個のホスト
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Cookie のみ
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = 集計中...

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
       *[other] { $site } の { $count } 項目を忘れられませんでした
    }
site-forget-failed-reason = { -brand-short-name } はディスクに書き込めませんでした。
site-forget-try-again = 再試行

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = グラフィック
site-fp-canvas-noise-label = Canvas ノイズ
site-fp-canvas-noise-note = サイトが canvas から読み戻す画像に、わずかなノイズを加えます。画像エディターで、ごく小さな色のずれが出ることがあります。
site-fp-webgl-bucket-label = WebGL ベンダーの丸め
site-fp-webgl-bucket-note = グラフィックカードを一般的な系列として報告します。一部のゲームが低い画質を選ぶことがあります。
site-fp-webgpu-flag-label = WebGPU フォールバックフラグを隠す
site-fp-webgpu-flag-note = WebGPU がソフトウェアで動作しているかどうかを隠します。サイトが、端末では速く動かせないグラフィックを試すことがあります。
site-fp-webgpu-timestamps-label = WebGPU タイムスタンプクエリーを隠す
site-fp-webgpu-timestamps-note = GPU の精密なタイミングを隠します。GPU プロファイリングツールで正確な時間が得られなくなります。
site-fp-canvas-3p-label = サードパーティの canvas 読み取りをブロック
site-fp-canvas-3p-note = 埋め込みフレームは canvas の画像を読み取れません。埋め込みの地図、CAPTCHA、エディターが動作しないことがあります。
site-fp-webgl-fixed-label = WebGL 文字列を固定
site-fp-webgl-fixed-note = すべての { -brand-short-name } が同じグラフィック文字列を報告します。3D サイトが誤ったシェーダーを選んだり、動作を拒否したりすることがあります。
site-fp-gl-limits-label = WebGL と WebGPU の上限を制限
site-fp-gl-limits-note = 一般的なグラフィックの上限値を報告します。負荷の高い 3D サイトが描画の細かさを下げたり、動作しなかったりすることがあります。
site-fp-gl-noise-label = WebGL 読み戻しノイズ
site-fp-gl-noise-note = WebGL から読み戻すピクセルにノイズを加えます。3D ツールのスクリーンショットが粗く見えることがあります。

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = フォントとテキスト
site-fp-lang-fonts-label = 言語パックのフォントのみ
site-fp-lang-fonts-note = サイトには、システムの言語に付属するフォントだけが見えます。自分でインストールしたフォントは見えません。
site-fp-math-label = 標準の Math 結果
site-fp-math-note = 数学関数がどの端末でも同じ結果を返します。科学技術ツールで最後の桁が異なることがあります。
site-fp-emoji-label = 同梱の絵文字フォント
site-fp-emoji-note = 絵文字には、どの端末でも同じ { -brand-short-name } 独自のフォントが使われます。絵文字の見た目がシステムのものと異なり、最新の絵文字はシステムのスタイルで表示されることがあります。
site-fp-generics-label = 総称フォントを制限
site-fp-generics-note = セリフ、サンセリフ、等幅を固定のフォントに割り当てます。ページが意図より簡素に見えることがあります。

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = 外観
site-fp-accent-label = OS のアクセントカラーを隠す
site-fp-accent-note = サイトには標準のアクセントカラーが伝わります。フォームのコントロールがシステムの色と一致しなくなります。
site-fp-a11y-hidden-label = 透明度を下げる設定と色の反転を隠す
site-fp-a11y-hidden-note = サイトは、これらのシステム設定がオンであることを判別できないため、設定に合わせた表示をしません。
site-fp-srgb-label = sRGB と標準レンジ
site-fp-srgb-note = 標準的なディスプレイとして報告します。HDR や広色域の画像は標準の色で表示されます。
site-fp-sys-colours-label = 代替のシステムカラー
site-fp-sys-colours-note = サイトには標準のシステムカラーが伝わります。一部のコントロールがテーマと合わなく見えることがあります。
site-fp-motion-label = 視差効果を減らす設定とコントラストを隠す
site-fp-motion-note = 視差効果を減らす設定やコントラストを上げる設定にしていることが、サイトに見えなくなります。これらの設定に頼っている場合は、サイトがどちらの設定にも従わなくなるため、オフのままにしてください。

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = 画面とウィンドウ
site-fp-size-label = 画面サイズの丸め
site-fp-size-note = 画面を、実際と同じかそれより大きい一般的なサイズとして報告します。ポップアップが少しずれた位置に開くことがあります。
site-fp-avail-label = 利用可能な画面領域
site-fp-avail-note = 利用可能な画面領域を画面全体として報告します。ポップアップが少しずれた位置に開くことがあります。
site-fp-outer-label = ウィンドウの外寸
site-fp-outer-note = ウィンドウを、ページに標準的なツールバーを加えた大きさとして報告します。ウィンドウに合わせた大きさのポップアップが少しずれることがあります。
site-fp-pos-label = ウィンドウ位置 0,0
site-fp-pos-note = サイトにはウィンドウが左上にあるように見えます。ウィンドウの隣に配置されるポップアップが別の場所に開くことがあります。
site-fp-depth-label = 色深度
site-fp-depth-note = お使いのシステムでほとんどの画面が報告する色深度を報告します。既知の不具合はありません。
site-fp-size-tight-label = より厳しい画面サイズの丸め
site-fp-size-tight-note = 画面を、実際と同じかそれより大きい、ごく一般的な数種類のサイズのいずれかとして報告します。ポップアップがさらにずれた位置に開くことがあります。
site-fp-letterbox-label = レターボックス
site-fp-letterbox-note = ページが一般的なサイズになるように余白を加えます。ページの周囲に帯が表示されます。
site-fp-dpr-label = デバイスピクセル比を固定
site-fp-dpr-note = 通常のズームで表示倍率を 2 として報告します。テキストや画像が少しぼやけて見えることがあります。

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = 音声、動画、メディア
site-fp-audio-noise-label = 音声ノイズ
site-fp-audio-noise-note = サイトが解析またはオフラインでレンダリングする音声に、聞き取れない程度の変化を加えます。音声ツールで測定されるレベルがわずかに低くなることがあります。
site-fp-voices-label = OS の既定の音声のみ
site-fp-voices-note = 読み上げには、あなたの言語用のシステム標準の音声が使われます。自分で追加した音声や他の言語の音声は提供されません。
site-fp-vstats-label = 動画フレームの統計
site-fp-vstats-note = 落としたフレームの数を隠します。ストリーミングサイトの画質選択の精度が下がることがあります。
site-fp-merr-label = メディアエラーのテキスト
site-fp-merr-note = メディアエラーが一般的なメッセージになります。プレーヤーのエラー表示がわかりにくくなることがあります。
site-fp-captions-label = 字幕の読み込み
site-fp-captions-note = 字幕ファイルは、ページの他のコンテンツと同じように読み込まれます。一部のプレーヤーで字幕が表示されないことがあります。
site-fp-devices-label = 許可前のデバイス一覧を一定にする
site-fp-devices-note = その種類のデバイスを許可するまで、サイトにはカメラ 1 台とマイク 1 台だけが見えます。デバイスの選択画面に全一覧が表示されるのは、その種類を許可した後です。
site-fp-hwdec-label = ハードウェアデコードと DRM を標準化
site-fp-hwdec-note = 標準的な動画デコードとして報告し、ハードウェア DRM を隠します。ストリーミングサービスが低い画質や解像度を選ぶことがあります。

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = 言語と地域
site-fp-all-languages-label = すべての言語をサイトに伝える
site-fp-all-languages-note = サイトがあなたの他の言語でも表示できるようになりますが、追跡されやすくなります。オフの間、サイトには第一言語だけが見えます。
site-fp-tz-label = タイムゾーンの偽装
site-fp-tz-note = タイムゾーンを UTC として報告します。カレンダーや予約サイトで誤った時刻が表示されることがあります。

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = ハードウェアとデバイス
site-fp-real-cores-label = 実際の CPU コア数を報告する
site-fp-real-cores-note = 重いウェブアプリが速く動くことがありますが、追跡されやすくなります。オフの間、各サイトには、コア数の半分から全部までの間の異なる数が見えます。
site-fp-touch-label = タッチポイント数を簡略化
site-fp-touch-note = タッチ対応を、ありかなしかだけで報告します。既知の不具合はありません。
site-fp-radius-label = タッチの半径と圧力をゼロにする
site-fp-radius-note = 指の大きさと圧力を隠します。描画アプリでタッチの筆圧が使えなくなります。
site-fp-pdf-label = PDF ビューアーのフラグ
site-fp-pdf-note = サイトには常に内蔵 PDF ビューアーがあるように見えます。既知の不具合はありません。
site-fp-gp-id-label = 汎用のゲームパッド ID
site-fp-gp-id-note = 標準的なゲームパッドが汎用の名前を報告します。ゲームにコントローラーの名前が表示されないことがあります。
site-fp-perm-states-label = 許可設定の状態
site-fp-perm-states-note = すべてのサイトでブロックしている許可設定が、まだ確認されていない状態として読み取られます。どこでもブロックしている許可を、サイトが求めてくることがあります。
site-fp-gp-block-label = ゲームパッドをブロック
site-fp-gp-block-note = サイトはゲームパッドを使えません。ブラウザーゲームがコントローラーを認識しなくなります。
site-fp-pen-label = ペンの筆圧と傾きを標準化
site-fp-pen-note = ペンが固定の筆圧と傾きを報告します。描画アプリでペンの筆圧が使えなくなります。
site-fp-kb-label = キーボードレイアウトの偽装
site-fp-kb-note = 標準的なキーボードレイアウトを報告します。ゲームやショートカットで誤ったキーが表示されることがあります。

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = タイミング
site-fp-timers-label = タイマーの精度を下げる
site-fp-timers-note = タイマーをより粗く丸めます。アニメーション、ゲーム、ベンチマークがカクつくことがあります。
site-fp-fps-label = 60 Hz のフレーム上限
site-fp-fps-note = アニメーションを毎秒 60 フレームに制限します。高リフレッシュレートの画面で滑らかさが下がります。

## The fingerprinting settings in the group "Network"

site-fp-group-network = ネットワーク
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (ブラウザーでの通話)
site-fp-webrtc-on-label = 通話を許可
site-fp-webrtc-on-note = 通話とビデオチャットが使えます。サイトにローカルネットワークのアドレスは見えません。
site-fp-webrtc-proxy-label = プロキシー経由のみ
site-fp-webrtc-proxy-note = 通話はプロキシー経由でのみ接続され、サービスがプロキシー経由で到達できるリレーを提供している場合に限られます。プロキシーがない場合、通話は接続されません。
site-fp-webrtc-off-label = ブロック
site-fp-webrtc-off-note = サイトは WebRTC を使えません。ブラウザーでの通話とビデオチャットは使えなくなります。
site-fp-rtc-proxy-label = WebRTC がプロキシーを迂回しない
site-fp-rtc-proxy-note = 通話もプロキシーを経由します。プロキシーの内側では、通話の接続に時間がかかることがあります。
site-fp-partition-label = プロキシー接続を分離
site-fp-partition-note = サイトごとに専用のプロキシー接続が使われます。ページの読み込みが少し遅くなることがあります。
site-fp-prefetch-label = プリフェッチをオフ
site-fp-prefetch-note = { -brand-short-name } は、クリックする前にリンク先を読み込みません。ページが開くのが一瞬遅くなることがあります。
site-fp-encrypted-dns-label = 暗号化 DNS
site-fp-encrypted-dns-note = { -brand-short-name } は暗号化されたリゾルバーを通じてサイトを検索します。ルーターのフィルターは機能しなくなります。自宅や職場のネットワーク上の名前も、[安全な DNS] › [内部の名前] に追加するまで使えなくなります。

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = プライバシーシグナル
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = あなたのデータを販売、共有しないようサイトに伝えます。地域によっては、この要請に従うことが法律でサイトに義務付けられています。
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = あなたを追跡しないようサイトに求めます。サイトがこの要請に従う義務はなく、従うサイトはわずかです。

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = 互換性
site-fp-moz-compat-label = Mozilla の互換性修正
site-fp-moz-compat-note = Mozilla が公開しているリストに従い、Google と Bing のサイトで保護を弱めます。これらのサイトの機能が改善することがありますが、サイトがあなたの端末を識別しやすくもなります。

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = サイトは canvas と WebGL の画像をノイズなしで読み取ります。
site-fp-exception-fonts-label = インストール済みフォント
site-fp-exception-fonts-note = サイトに、自分でインストールしたフォントが見えます。
site-fp-exception-voices-label = すべての読み上げ音声
site-fp-exception-voices-note = サイトは、システムにあるすべての音声で読み上げできます。
site-fp-exception-languages-label = すべての言語
site-fp-exception-languages-note = サイトに、設定したすべての言語が見えます。
site-fp-exception-gpu-timing-label = WebGPU タイムスタンプクエリー
site-fp-exception-gpu-timing-note = サイトは GPU の処理時間を精密に計測できます。
site-fp-exception-audio-label = 標準のオーディオハードウェア
site-fp-exception-audio-note = サイトには、標準的なサンプルレート、出力レイテンシー、チャンネル数が見えます。
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = フィンガープリント採取防止の例外は、名前のあるサイトでのみ使えます。このようなアドレスでは使えません。
