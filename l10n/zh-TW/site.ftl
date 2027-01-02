# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = 不安全
site-protection-label-dangerous = 危險網站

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

site-protection-name-on = 保護已開啟
site-protection-name-off = 此網站的保護已關閉
site-protection-name-trackers = 保護：已封鎖 { $trackers } 個追蹤器
site-protection-name-ads = 保護：已封鎖 { $ads } 則廣告
site-protection-name-trackers-ads = 保護：已封鎖 { $trackers } 個追蹤器與 { $ads } 則廣告
site-protection-name-fingerprinters = 保護：已反制 { $fingerprinters } 個數位指紋追蹤程式
site-protection-name-trackers-fingerprinters = 保護：已封鎖 { $trackers } 個追蹤器，已反制 { $fingerprinters } 個數位指紋追蹤程式
site-protection-name-ads-fingerprinters = 保護：已封鎖 { $ads } 則廣告，已反制 { $fingerprinters } 個數位指紋追蹤程式
site-protection-name-trackers-ads-fingerprinters = 保護：已封鎖 { $trackers } 個追蹤器與 { $ads } 則廣告，已反制 { $fingerprinters } 個數位指紋追蹤程式
# What is wrong with the connection, then what the protections did.
site-protection-name-http = 連線不安全。{ $protections }
site-protection-name-mixed = 此頁面有部分內容不安全。{ $protections }
site-protection-name-exception = 您信任此網站的憑證。{ -brand-short-name } 無法驗證該憑證。{ $protections }
site-protection-name-dangerous = 危險網站。{ -brand-short-name } 已封鎖此網站。
site-protection-name-cert-error = 憑證錯誤。{ -brand-short-name } 沒有載入此頁面。
site-protection-name-https-only-error = 連線不安全。{ -brand-short-name } 沒有載入此頁面。
site-protection-name-net-error = 頁面未載入。
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · { $month }發生資料外洩
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = 保護只適用於網站。
site-protection-internal-extension-name = { $extension }，擴充套件的頁面。保護只適用於網站。
site-protection-internal-file-name = 本機檔案。保護只適用於網站。
site-protection-internal-sval-name = { -brand-short-name } 頁面。保護只適用於網站。

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = 不是網站
site-protection-internal-extension-status = 擴充套件的頁面
site-protection-internal-extension-line = 來自擴充套件
site-protection-internal-file-title = 本機檔案
site-protection-internal-file-status = 在此裝置上
site-protection-internal-file-line = 此裝置上的檔案
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = { -brand-short-name } 自己的頁面
site-protection-internal-sval-line = { -brand-short-name } 內建
site-protection-internal-well = 封鎖與網站控制項不適用於 { -brand-short-name } 自己的頁面、本機檔案或擴充套件。除非您要求，否則此頁面上的任何內容都不會連上網路。
site-protection-internal-well-other = 此頁面沒有網址，所以封鎖與網站控制項不適用。

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = 保護
# The line under the site's name.
site-protection-status-on = 保護已開啟
site-protection-status-off = 此網站的保護已關閉
site-protection-status-not-loaded = 頁面未載入
# The button that goes back from a list or from the connection's details.
site-protection-back = 返回
site-protection-footer-sync = 您的選擇會同步到您的所有裝置。
site-protection-footer-private = 在隱私視窗中做的選擇會保留到您關閉視窗為止，而且永不同步。
# A link to Settings' list of sites.
site-protection-manage-sites = 管理網站

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = 在此頁面上
# The heading while protections are off for the site.
site-protection-rows-allowed = 在此頁面上允許
site-protection-list-trackers = 已封鎖的追蹤器
site-protection-list-trackers-on = 在 { $site } 上封鎖的追蹤器
site-protection-list-ads = 已封鎖的廣告
site-protection-list-ads-on = 在 { $site } 上封鎖的廣告
site-protection-list-fingerprinting = 已反制的數位指紋追蹤
site-protection-list-fingerprinting-on = 在 { $site } 上反制的數位指紋追蹤
site-protection-list-allowed = 已載入的追蹤器
site-protection-list-allowed-on = 在 { $site } 上載入的追蹤器
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas 給了假的答案
site-protection-false-fonts = 字型給了假的答案
site-protection-false-canvas-fonts = Canvas 與字型給了假的答案
site-protection-list-empty = 此頁面目前沒有任何項目。
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = 其他
# The button that copies a listed site's addresses.
site-protection-list-copy = 複製

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = 選擇
site-protection-switches-site = 此網站
site-protection-switches-note = 變更會重新載入分頁
site-protection-main = 保護
site-protection-main-site = 此網站的保護
site-protection-main-sub = 封鎖追蹤器與廣告，並抵擋數位指紋追蹤。
site-protection-fp = 數位指紋保護
site-protection-fp-sub = 關閉後，網站可以讀取您裝置的真實數值。
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = 開啟後，可在此網站維持完整保護。
site-protection-fp-private-fix = 隱私視窗在此網站一律使用 Mozilla 的修正，所以無法在這裡開啟完整保護。
site-protection-fp-private = 隱私視窗無法單獨關閉數位指紋保護。請改為關閉此網站的所有保護。
site-protection-compat = Mozilla 的修正會減弱此網站的保護，所以網站比較容易認出您的裝置。

## The connection's line in the protection panel

site-connection-line-secure = 連線安全
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = 您的安全軟體或 IT 團隊看得到此網站
site-connection-line-blocked-parts = { -brand-short-name } 封鎖了此頁面不安全的部分
site-connection-line-associated = 從另一個頁面開啟
site-connection-line-http = 連線不安全
site-connection-line-mixed = 此頁面有部分內容不安全
site-connection-line-exception = 憑證例外
site-connection-line-cert-error = 憑證錯誤
site-connection-line-https-only-error = 連線不安全
site-connection-line-dangerous = 危險網站
site-connection-line-net-error = 未連線
site-connection-line-local = 沒有可顯示的連線
site-connection-note-custom-root = 防毒軟體與工作場所經常用這種方式檢查網站。
site-connection-note-blocked-parts = 此頁面嘗試用可能被他人竄改的方式載入部分內容，所以 { -brand-short-name } 封鎖了那些部分。如果頁面上有東西無法運作，原因可能就在這裡。

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = 此連線不具隱私
site-connection-card-http-body = 您在這裡輸入的任何內容（例如密碼或卡號）都可能被網路上的其他人讀取或更動。
site-connection-card-mixed-title = 此頁面有部分內容不具隱私
site-connection-card-mixed-body = 此頁面上的部分圖片或媒體未經加密就載入，所以網路上的其他人看得到，也可以更動。
site-connection-card-exception-title = 您選擇信任此憑證
site-connection-card-exception-body = { -brand-short-name } 無法驗證此網站由誰經營。
site-connection-card-cert-error-title = { -brand-short-name } 沒有載入此頁面
site-connection-card-cert-error-body = { -brand-short-name } 無法驗證此網站的憑證。可能有人在冒充此網站。
site-connection-card-https-only-error-title = { -brand-short-name } 沒有載入此頁面
site-connection-card-https-only-error-body = 此網站不提供安全連線，而純 HTTPS 模式已開啟。
site-connection-card-dangerous-title = { -brand-short-name } 已封鎖此網站
site-connection-card-dangerous-body = 此網站被檢舉會竊取資訊或安裝有害軟體。

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = 連線安全
site-connection-view-secure-sub = 這是 { $site }，您傳送的內容都經過加密。
site-connection-view-mixed-title = 此頁面有部分內容不安全
site-connection-view-mixed-sub = 頁面經過加密，但其中部分圖片或媒體沒有。
site-connection-view-exception-title = 您信任此憑證
site-connection-view-exception-sub = { -brand-short-name } 無法驗證憑證。您為此網站新增了例外。
site-connection-view-http-title = 連線不安全
site-connection-view-http-sub = { $site } 未使用 HTTPS。您傳送的任何內容都可能在網路上被讀取。
site-connection-view-cert-error-title = 憑證錯誤
site-connection-view-cert-error-sub = { -brand-short-name } 無法驗證此網站的憑證，所以沒有載入頁面。
site-connection-view-https-only-error-title = 連線不安全
site-connection-view-https-only-error-sub = { $site } 沒有安全版本，所以 { -brand-short-name } 沒有開啟此網站。
site-connection-view-dangerous-title = 危險網站
site-connection-view-dangerous-sub = 此網站被檢舉為有害，所以 { -brand-short-name } 沒有載入。
# Opens the page's details in a window of their own.
site-connection-more = 更多資訊
# Under "More information": the name of the window that opens.
site-connection-more-sub = 頁面資訊

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = 驗證為
site-cert-not-verified = 未驗證
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner }（已在歐盟驗證）
site-cert-issued-by = 簽發者
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name }（自我簽署）
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer }（安裝在此裝置上）
# The dates the certificate is good for.
site-cert-valid = 有效期間
site-cert-encryption = 加密
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = 無
site-cert-remove-exception = 移除憑證例外
site-cert-remove-exception-hint = { -brand-short-name } 會再次警告您，並停止載入此網站。

## HTTPS-Only Mode in the connection's details

site-https-only-label = 在此網站使用純 HTTPS
site-https-only-note = 因為您設了例外，所以目前關閉。開啟後會先嘗試 HTTPS。會重新載入分頁。
site-https-only-note-private = 因為您為此網站設了例外，所以目前關閉。隱私視窗無法移除例外。
site-https-only-note-saved = 已在每台裝置上為此網站關閉。開啟後會再次看到警告。會重新載入分頁。
site-https-only-open = 開啟網站
site-https-only-always-devices = 在您的所有裝置上一律開啟
site-https-only-always = 一律直接開啟此網站，不顯示警告

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = 此網站曾發生資料外洩
site-breach-meta-accounts = { $month } · { $accounts } 個帳號
site-breach-body = 如果您在這裡有帳號，請變更密碼。
site-breach-body-exposed = 外洩的內容：{ $classes }。如果您在這裡有帳號，請變更密碼。
site-breach-source = 資料來自 { $source }
site-breach-dismiss = 關閉

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = 網站設定
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = 網站設定。此網站有 Colorshift。
site-controls-remove-name = 從此網站移除
site-controls-remove-count = 從此網站移除（這裡有 { $count } 條移除元素的規則）
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = 從此網站移除：已開啟。點擊即可離開。
site-controls-remove-off-private = 從此網站移除（隱私視窗中無法使用）
site-controls-remove-off-no-site = 從此網站移除（只能用於網站）
site-controls-snip-name = Snip
site-controls-snip-count = Snip（已剪掉 { $count } 個，重新載入後復原）
site-controls-snip-on = Snip：已開啟。點擊即可離開。
site-controls-snip-off-no-site = Snip（只能用於網站）
site-controls-markup-name = Markup
site-controls-markup-off = Markup（無法用於此頁面）
site-controls-markup-on = Markup：已開啟。點擊即可離開。
site-controls-colorshift-name = 為此網站設定 Colorshift
site-controls-colorshift-off-private = 為此網站設定 Colorshift（隱私視窗中無法使用）
site-controls-colorshift-off-no-site = 為此網站設定 Colorshift（只能用於網站）
site-controls-clean-address-name = 複製乾淨網址

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = 影片與音訊
site-controls-media-sharing-screen = 影片與音訊：播放中。此頁面分享您的螢幕時，無法停止影片與音訊。
site-controls-media-using-device = 影片與音訊：播放中。此頁面使用您的攝影機或麥克風時，無法停止影片與音訊。
site-controls-media-allowed-visit = 影片與音訊：此次造訪允許。點擊即可停止。
site-controls-media-allowed-always = 影片與音訊：此網站總是允許。點擊即可停止。
site-controls-media-allowed = 影片與音訊：已允許。點擊即可停止。
site-controls-media-asked =
    { $what ->
        [video] 影片與音訊：此頁面嘗試播放影片。點擊即可在此次造訪允許。
        [audio] 影片與音訊：此頁面嘗試播放音訊。點擊即可在此次造訪允許。
       *[media] 影片與音訊：此頁面嘗試播放媒體。點擊即可在此次造訪允許。
    }
site-controls-media-stopped-visit = 影片與音訊：此次造訪已停止。點擊即可在此次造訪允許。
site-controls-media-blocked-always = 影片與音訊：此網站永不允許。點擊即可在此次造訪允許。
site-controls-media-blocked = 影片與音訊：已封鎖。點擊即可在此次造訪允許。

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } 想要播放影片。
        [audio] { $host } 想要播放音訊。
       *[media] { $host } 想要播放媒體。
    }
site-media-ask-allow-visit = 此次造訪允許
site-media-ask-allow-visit-accesskey = A
site-media-ask-block-visit = 此次造訪不允許
site-media-ask-block-visit-accesskey = D
site-media-ask-allow-always = 總是允許
site-media-ask-allow-always-accesskey = L

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = 攝影機
site-kind-microphone = 麥克風
site-kind-screen = 螢幕
site-kind-geo = 位置
site-kind-xr = VR 頭戴裝置
site-kind-serial = 序列裝置
site-kind-desktop-notification = 通知
site-kind-persistent-storage = 儲存空間
site-kind-storage-access = Cookie
# Stands for a kind that has no name of its own.
site-kind-other = 權限

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = 攝影機：使用中。點擊即可關閉畫面。
site-controls-live-camera-muted = 攝影機：畫面已關閉。點擊即可重新開啟。
site-controls-live-microphone = 麥克風：使用中。點擊即可靜音。
site-controls-live-microphone-muted = 麥克風：已靜音。點擊即可取消靜音。
site-controls-live-screen = 正在分享您的螢幕。點擊即可停止或變更。
site-controls-live-xr = VR 頭戴裝置：使用中。點擊可開啟網站設定。
site-controls-live-serial = 序列裝置：使用中。點擊可開啟網站設定。
site-controls-location-asking = 位置：此網站正在要求。詢問視窗已開啟。
site-controls-location-waiting = 位置：此網站正在要求。點擊即可回答。
site-controls-location-live = 位置：使用中。點擊即可在此網站封鎖位置並重新載入頁面。
site-controls-location-blocked = 位置：已封鎖。此頁面嘗試使用您的位置。點擊即可在此網站允許位置並重新載入頁面。

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }：此網站正在要求。詢問視窗已開啟。
site-controls-ask-waiting = { $name }：此網站正在要求。點擊即可回答。
site-controls-ask-blocked = { $name }：已在此網站封鎖。此頁面嘗試使用這項權限。點擊可開啟網站設定。
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said }{ $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = 網站設定
# Under the site's name at the top of the menu.
site-menu-status = 網站設定
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = 會重新載入分頁
# A button on a row that puts the row's button beside the address.
site-menu-pin = 釘選到網址列
site-menu-unpin = 從網址列取消釘選
# Under a setting that a private window shows and can't change.
site-menu-private-setting = 隱私視窗無法變更此設定。

## The site menu's section for the devices a page is using

site-menu-in-use-heading = 目前使用中
site-menu-sharing-screen = 正在分享螢幕
site-menu-sharing-window = 正在分享視窗
site-menu-sharing-tab = 正在分享分頁
site-menu-stop = 停止
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = 停止分享
site-menu-mute = 靜音
site-menu-unmute = 取消靜音
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = 關閉攝影機畫面
site-menu-unmute-camera = 重新開啟攝影機畫面
site-menu-mute-microphone = 將麥克風靜音
site-menu-unmute-microphone = 取消麥克風靜音

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = 變更此網站的色彩、佈景主題與字型
site-menu-colorshift-off-private = 隱私視窗中無法使用，因為 Colorshift 會儲存您的變更。
site-menu-address-heading = 網址
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = 不含追蹤參數
site-menu-clean-address-untracked = 沒有 { -brand-short-name } 認得的追蹤參數
site-menu-markup-heading = Markup
site-menu-markup-create = 開始 Markup
site-menu-markup-exit = 結束 Markup
site-menu-markup-sub = 此頁面上的強調、待辦事項與註解
site-menu-markup-off = 此頁面無法使用 Markup

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = 元素
site-menu-remove-label = 從此網站移除…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = 移除元素…
site-menu-remove-sub = 每次造訪時
site-menu-remove-off-private = 隱私視窗中無法使用，因為移除元素會儲存規則。
site-menu-snip-label = Snip…
site-menu-snip-sub = 直到您重新載入

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = 此網站的移除規則
site-rules-label-scope = { $scope } 的移除規則
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = 在設定中查看全部 { $count } 條
site-rules-manage = 在設定中管理
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] 目前沒有移除此頁面上的任何內容
       *[other] 移除此頁面上的 { $count } 個元素
    }
site-rule-stops-download = 阻止此網站的某個下載
site-rule-turned-off-on = 已在 { $host } 上關閉
site-rule-set-for-site = 為整個網站設定
site-rule-set-for-scope = 為 { $scope } 設定
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = 刪除這條規則
site-rule-delete-named = 刪除這條規則：{ $rule }
site-rule-delete-or-turn-on = 刪除這條規則或重新開啟
site-rule-delete-or-turn-on-named = 刪除這條規則或重新開啟：{ $rule }
site-rule-delete-or-turn-off = 刪除或關閉這條規則
site-rule-delete-or-turn-off-named = 刪除或關閉這條規則：{ $rule }
site-rule-delete-for-site = 刪除整個網站的這條規則
site-rule-delete-for-scope = 刪除 { $scope } 的這條規則
site-rule-turn-on-for = 為 { $host } 重新開啟這條規則
site-rule-turn-off-on = 在 { $host } 上關閉這條規則

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = 影片與音訊
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = 此網站的影片與音訊
site-menu-media-label-scope = { $scope } 的影片與音訊
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = 此網站的 JavaScript
site-menu-javascript-label-scope = { $scope } 的 JavaScript
site-menu-javascript-on = JavaScript 已開啟
site-menu-javascript-off = JavaScript 已關閉
site-menu-javascript-note = 關閉 JavaScript 會讓某些網站故障。
site-menu-javascript-private = 隱私視窗無法變更此設定。
site-menu-links-heading = 鏈結
site-menu-keep-links = 讓鏈結留在此分頁
site-menu-keep-links-note = { $scope } 頁面之間的鏈結無法開啟新分頁或新視窗。
site-menu-compatibility-heading = 相容性
site-menu-identify-as-chrome = 偽裝成 Chrome
site-menu-identify-as-chrome-note = 告訴此網站您使用的是 Chrome。有些網站會擋掉其他瀏覽器，或在其他瀏覽器中無法正常運作。
# The section's heading and the slider's name.
site-menu-zoom = 縮放
site-menu-zoom-reset = 重設
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = 權限
site-menu-permissions-scope = 這些權限只適用於 { $host }。
site-menu-storage-grants-heading = 可以讓您在此網站保持登入的內嵌網站
# The permission to open one kind of link in another app.
site-permission-open-links = 開啟 { $type } 鏈結
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }：{ $value }
# The name of the button that removes the site's answer.
site-permission-clear = 清除「{ $label }」
# Beside a camera or microphone the page is using.
site-permission-in-use = 使用中
site-permission-allowed-visit = 此次造訪已允許
# Under the pop-ups permission.
site-permission-popups-blocked = 此頁面上已封鎖 { $count } 個

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = 清除 Cookie 與網站資料
site-menu-clear-data-title = 要清除 { $site } 的 Cookie 與網站資料嗎？
site-menu-clear-data-body = 您將登出此網站，分頁也會重新載入。
site-menu-clear-data-cancel = 取消
site-menu-clear-data-go = 清除並重新載入

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = 只有此網址
site-scope-wide-sub = 整個網站

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = 沒有為 { $name } 設定的項目會依照整個網站的設定。
site-scope-follows-host = 沒有為連接埠 { $port } 設定的項目會依照 { $host } 的設定。
# Shown under a field that takes the address.
site-scope-covers-host = { $name } 的設定涵蓋 { $name } 底下的每個網址。沒有為 { $name } 設定的項目會依照整個網站的設定。
site-scope-covers-port = { $name } 的設定只涵蓋連接埠 { $port }。沒有為連接埠 { $port } 設定的項目會依照 { $host } 的設定。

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
       *[other] { $host } 保有自己的設定：{ $list }。
    }
site-scope-kind-style = 樣式
site-scope-kind-fingerprinting = 數位指紋追蹤
site-scope-kind-protections = 保護
site-scope-kind-javascript = JavaScript
site-scope-kind-links = 鏈結
site-scope-kind-identify-as-chrome = 偽裝成 Chrome
site-scope-kind-media = 影片與音訊

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = 允許
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = 此次瀏覽階段允許
site-permission-block = 封鎖
site-permission-ask = 詢問
# The permission that lets a site offer to install an extension.
site-permission-install = 安裝擴充套件

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = 可以安裝擴充套件
site-permission-install-blocked = 不能安裝擴充套件
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }：已允許
        [session] { $label }：此次瀏覽階段允許
        [ask] { $label }：總是詢問
       *[blocked] { $label }：已封鎖
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase }（{ $host }）
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase }（預設）

## Whether a site may play video and audio by itself

site-media-allow = 總是允許
site-media-ask = 先詢問
site-media-block = 總是拒絕

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = 為此網站設定 Colorshift…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = 讓您變更此網站的外觀。變更會同步到您的所有裝置。
site-style-close = 關閉
site-style-reset = 重設
site-style-cancel = 取消
site-style-save = 儲存
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = 此網站有 Colorshift。

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = 色彩
site-style-wheel-line = 拖曳大圓點為頁面染色。圓點離中心越遠，染色越強。
# The name of the dot that tints the page's light colors.
site-style-light-colors = 淺色
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = 深色
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] 紅色，強度百分之 { $strength }
        [orange] 橘色，強度百分之 { $strength }
        [yellow] 黃色，強度百分之 { $strength }
        [green] 綠色，強度百分之 { $strength }
        [teal] 藍綠色，強度百分之 { $strength }
        [blue] 藍色，強度百分之 { $strength }
        [purple] 紫色，強度百分之 { $strength }
       *[pink] 粉紅色，強度百分之 { $strength }
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] 紅色
        [orange] 橘色
        [yellow] 黃色
        [green] 綠色
        [teal] 藍綠色
        [blue] 藍色
        [purple] 紫色
       *[pink] 粉紅色
    }
site-style-tint-none = 不染色
site-style-contrast = 對比
site-style-brightness = 亮度
site-style-saturation = 飽和度
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = 沒有變更
site-style-adjustment-more = 增加百分之 { $percent }
site-style-adjustment-less = 減少百分之 { $percent }

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = 佈景主題
site-style-theme-auto = 自動
site-style-theme-light = 亮色
site-style-theme-dark = 暗色
site-style-font = 字型
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = 字型：{ $font }
# The page's own font.
site-style-font-original = 原始
site-style-font-system = 系統
site-style-font-serif = 襯線
site-style-font-mono = 等寬
# A font that is easy to read.
site-style-font-readable = 易讀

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
        [red] 紅色染色
        [orange] 橘色染色
        [yellow] 黃色染色
        [green] 綠色染色
        [teal] 藍綠色染色
        [blue] 藍色染色
        [purple] 紫色染色
       *[pink] 粉紅色染色
    }
site-style-summary-contrast-first = 對比 { $value }
site-style-summary-contrast = 對比 { $value }
site-style-summary-brightness-first = 亮度 { $value }
site-style-summary-brightness = 亮度 { $value }
site-style-summary-saturation-first = 飽和度 { $value }
site-style-summary-saturation = 飽和度 { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] 亮色佈景主題
       *[dark] 暗色佈景主題
    }
site-style-summary-theme =
    { $theme ->
        [light] 亮色佈景主題
       *[dark] 暗色佈景主題
    }
site-style-summary-font-first =
    { $font ->
        [system] 系統字型
        [serif] 襯線字型
        [mono] 等寬字型
       *[readable] 易讀字型
    }
site-style-summary-font =
    { $font ->
        [system] 系統字型
        [serif] 襯線字型
        [mono] 等寬字型
       *[readable] 易讀字型
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = 點擊要移除的部分
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = 選擇
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = 移除{ $element }
site-picker-snip-title = 點擊要剪掉的部分
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = 剪掉
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = 剪掉{ $element }

## The kinds of element the label and the slider name.

site-picker-element-image = 圖片
site-picker-element-link = 鏈結
site-picker-element-frame = 頁框
site-picker-element-video = 影片
site-picker-element-audio = 音訊
site-picker-element-sidebar = 側邊欄
site-picker-element-navigation = 導覽列
site-picker-element-header = 頁首
site-picker-element-footer = 頁尾
site-picker-element-section = 區段
site-picker-element-button = 按鈕
site-picker-element-dialog = 對話框
# Any other element.
site-picker-element-box = 區塊

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = 從此網站移除
# The card's title, and the button that saves the rule.
site-picker-remove-from = 從 { $site } 移除
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = 移除來源
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = 移除範圍大小
site-picker-count = 移除此頁面上的 { $count } 個元素
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = 同時阻止下載
site-picker-download-sub-image = 此圖片在此網站完全不會載入。
site-picker-download-sub-frame = 此頁框在此網站完全不會載入。
site-picker-download-sub-video = 此影片在此網站完全不會載入。
site-picker-download-sub-audio = 此音訊在此網站完全不會載入。
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = 已儲存到「我的過濾規則」。會同步到您的裝置。
site-picker-cancel = 取消
site-picker-remove = 移除

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = 已從 { $site } 移除
site-picker-snipped = 已剪掉。重新載入後元素就會回來。
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = 這裡無法使用「從此網站移除」。

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = 要忘記 { $site } 嗎？
# The list of parts follows.
site-forget-body = 這會在每個 Workspace 清除：
# The button that forgets the site.
site-forget-ok = 忘記 { $site }
site-forget-cancel = 取消
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = 在每台裝置上
# The heading over the parts kept on this device alone.
site-forget-on-this-device = 在此裝置上
site-forget-foot = { -brand-short-name } 也會從您的其他裝置移除已同步的部分。忘記 { $site } 後無法復原。
site-forget-foot-unsynced = { -brand-short-name } 也會從您的其他裝置移除已同步的部分。忘記 { $site } 後無法復原。{ $site } 的部分瀏覽紀錄可能還留在您的其他裝置上。

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = 此網站的設定
site-forget-part-exceptions = 數位指紋保護例外
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = 移除元素規則
site-forget-part-favorites = 我的最愛與釘選項目
site-forget-part-archive = 已封存的分頁
site-forget-part-history = 瀏覽紀錄
site-forget-part-downloads = 下載項目
site-forget-part-data = Cookie 與網站資料
site-forget-part-caches = 快取
site-forget-part-permissions = 權限
site-forget-part-cert-exceptions = 憑證例外
# The settings saved for single addresses of the site.
site-forget-part-hosts = { $site } 上個別網址的設定

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits = { $count } 次造訪
# How many addresses of the site have settings of their own.
site-forget-hosts = { $count } 個主機
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = 只有 Cookie
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = 計算中…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] { $site } 有一個部分沒有忘記
        [2] { $site } 有兩個部分沒有忘記
        [3] { $site } 有三個部分沒有忘記
        [4] { $site } 有四個部分沒有忘記
        [5] { $site } 有五個部分沒有忘記
        [6] { $site } 有六個部分沒有忘記
        [7] { $site } 有七個部分沒有忘記
        [8] { $site } 有八個部分沒有忘記
        [9] { $site } 有九個部分沒有忘記
        [10] { $site } 有十個部分沒有忘記
       *[other] { $site } 有 { $count } 個部分沒有忘記
    }
site-forget-failed-reason = { -brand-short-name } 無法寫入磁碟。
site-forget-try-again = 重試

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = 圖形
site-fp-canvas-noise-label = Canvas 雜訊
site-fp-canvas-noise-note = 在網站從 canvas 讀回的圖片中加入細微雜訊。圖片編輯器可能出現極小的色差。
site-fp-webgl-bucket-label = WebGL 廠商分組
site-fp-webgl-bucket-note = 把您的顯示卡回報為常見的系列。某些遊戲可能選用較低的畫質。
site-fp-webgpu-flag-label = 隱藏 WebGPU 後備旗標
site-fp-webgpu-flag-note = 隱藏 WebGPU 是否以軟體執行。網站可能嘗試使用您裝置跑不快的圖形功能。
site-fp-webgpu-timestamps-label = 隱藏 WebGPU 時間戳記查詢
site-fp-webgpu-timestamps-note = 隱藏精確的 GPU 計時。GPU 效能分析工具會失去精確的時間。
site-fp-canvas-3p-label = 封鎖第三方讀取 canvas
site-fp-canvas-3p-note = 內嵌頁框無法讀取 canvas 圖片。內嵌的地圖、驗證碼或編輯器可能失效。
site-fp-webgl-fixed-label = 固定的 WebGL 字串
site-fp-webgl-fixed-note = 每一份 { -brand-short-name } 都回報相同的圖形字串。3D 網站可能選錯著色器或拒絕執行。
site-fp-gl-limits-label = 限縮 WebGL 與 WebGPU 上限
site-fp-gl-limits-note = 回報常見的圖形上限。要求較高的 3D 網站可能降低細節或無法執行。
site-fp-gl-noise-label = WebGL 讀回雜訊
site-fp-gl-noise-note = 在從 WebGL 讀回的像素中加入雜訊。3D 工具的畫面擷圖可能看起來有顆粒感。

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = 字型與文字
site-fp-lang-fonts-label = 只提供語言套件字型
site-fp-lang-fonts-note = 網站只看得到您系統語言隨附的字型。您自己安裝的字型不會顯示。
site-fp-math-label = 標準的 Math 結果
site-fp-math-note = Math 函式在每台裝置上都給出相同的結果。科學工具的最後一位數可能不同。
site-fp-emoji-label = 內建表情符號字型
site-fp-emoji-note = 表情符號使用 { -brand-short-name } 自己的字型，每台裝置都一樣。表情符號看起來會與您系統的不同，最新的表情符號可能以系統的樣式顯示。
site-fp-generics-label = 限制通用字型
site-fp-generics-note = 襯線、無襯線與等寬會對應到固定的字型。頁面可能比原本設計的樸素。

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = 外觀
site-fp-accent-label = 隱藏作業系統強調色
site-fp-accent-note = 網站會拿到標準的強調色。表單控制項不會符合您的系統色彩。
site-fp-a11y-hidden-label = 隱藏減少透明度與反轉色彩
site-fp-a11y-hidden-note = 網站無法得知這些系統設定已開啟，所以不會配合這些設定調整。
site-fp-srgb-label = sRGB 與標準範圍
site-fp-srgb-note = 回報為標準顯示器。HDR 與廣色域圖片會以標準色彩顯示。
site-fp-sys-colours-label = 替代的系統色彩
site-fp-sys-colours-note = 網站會拿到標準的系統色彩。某些控制項可能與佈景主題不搭。
site-fp-motion-label = 隱藏減少動態效果與對比
site-fp-motion-note = 網站看不到您要求減少動態效果或提高對比。如果您需要減少動態效果或提高對比，請保持關閉，否則網站不會遵循這兩項設定。

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = 螢幕與視窗
site-fp-size-label = 螢幕大小分組
site-fp-size-note = 把您的螢幕回報為等於或大於實際大小的常見尺寸。彈出型視窗開啟的位置可能稍有偏差。
site-fp-avail-label = 可用螢幕
site-fp-avail-note = 把可用螢幕回報為整個螢幕。彈出型視窗開啟的位置可能稍有偏差。
site-fp-outer-label = 視窗外部大小
site-fp-outer-note = 把視窗回報為頁面加上標準工具列的大小。依視窗大小開啟的彈出型視窗可能稍有偏差。
site-fp-pos-label = 視窗位置 0,0
site-fp-pos-note = 網站看到的視窗位於左上角。放在視窗旁邊的彈出型視窗可能出現在別處。
site-fp-depth-label = 色彩深度
site-fp-depth-note = 回報您系統上大多數螢幕所回報的色彩深度。目前沒有已知的問題。
site-fp-size-tight-label = 更嚴格的螢幕分組
site-fp-size-tight-note = 把您的螢幕回報為少數幾種等於或大於實際大小的極常見尺寸之一。彈出型視窗開啟的位置可能偏差更多。
site-fp-letterbox-label = 加上邊框（Letterboxing）
site-fp-letterbox-note = 加入邊距，讓頁面成為常見的大小。您會在頁面周圍看到邊條。
site-fp-dpr-label = 固定裝置像素比
site-fp-dpr-note = 在正常縮放下回報顯示比例為 2。文字與圖片可能看起來稍微模糊。

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = 音訊、影片與媒體
site-fp-audio-noise-label = 音訊雜訊
site-fp-audio-noise-note = 在網站分析或離線算繪的音訊中加入聽不出來的變化。音訊工具量到的音量可能略低一點。
site-fp-voices-label = 只提供作業系統預設語音
site-fp-voices-note = 朗讀功能會使用系統中您語言的內建語音。您另外加入的語音或其他語言的語音不會提供。
site-fp-vstats-label = 影片畫格統計
site-fp-vstats-note = 隱藏掉格數。串流網站選擇畫質時可能比較不準。
site-fp-merr-label = 媒體錯誤文字
site-fp-merr-note = 媒體錯誤只給出一般性的訊息。播放器顯示的錯誤可能比較沒有幫助。
site-fp-captions-label = 字幕載入
site-fp-captions-note = 字幕檔會像其他頁面內容一樣載入。某些播放器的字幕可能不會出現。
site-fp-devices-label = 授權前提供固定的裝置清單
site-fp-devices-note = 在您允許某類裝置之前，網站只會看到一台攝影機與一支麥克風。裝置選擇器要等您允許後才會顯示該類裝置的完整清單。
site-fp-hwdec-label = 標準化硬體解碼與 DRM
site-fp-hwdec-note = 回報標準的影片解碼能力並隱藏硬體 DRM。串流服務可能選用較低的畫質或解析度。

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = 語言與地區
site-fp-all-languages-label = 告訴網站您的所有語言
site-fp-all-languages-note = 讓網站可以提供您的其他語言，但也讓您更容易被追蹤。關閉時，網站只會看到您的第一個語言。
site-fp-tz-label = 偽裝時區
site-fp-tz-note = 把您的時區回報為 UTC。行事曆與訂位網站可能顯示錯誤的時間。

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = 硬體與裝置
site-fp-real-cores-label = 回報真實的 CPU 核心數
site-fp-real-cores-note = 大型網頁應用程式可能跑得更快，但您也更容易被追蹤。關閉時，每個網站會看到不同的數量，介於您核心數的一半到全部之間。
site-fp-touch-label = 簡化觸控點數
site-fp-touch-note = 只回報是否支援觸控。目前沒有已知的問題。
site-fp-radius-label = 觸控半徑與力道歸零
site-fp-radius-note = 隱藏手指大小與壓力。繪圖應用程式會失去觸控壓力。
site-fp-pdf-label = PDF 檢視器旗標
site-fp-pdf-note = 網站一律看到內建的 PDF 檢視器。目前沒有已知的問題。
site-fp-gp-id-label = 通用遊戲控制器 ID
site-fp-gp-id-note = 標準遊戲控制器會回報通用名稱。遊戲可能不會顯示您控制器的名稱。
site-fp-perm-states-label = 權限狀態
site-fp-perm-states-note = 您對每個網站都封鎖的權限會顯示為尚未詢問。網站可能會要求您已全面封鎖的權限。
site-fp-gp-block-label = 封鎖遊戲控制器
site-fp-gp-block-note = 網站無法使用遊戲控制器。瀏覽器遊戲看不到您的控制器。
site-fp-pen-label = 標準化筆壓與傾斜
site-fp-pen-note = 觸控筆會回報固定的壓力與傾斜角度。繪圖應用程式會失去筆壓。
site-fp-kb-label = 偽裝鍵盤配置
site-fp-kb-note = 回報標準的鍵盤配置。遊戲與快速鍵可能顯示錯誤的按鍵。

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = 計時
site-fp-timers-label = 較粗略的計時器
site-fp-timers-note = 把計時器的數值捨入得更粗略。動畫、遊戲與效能測試可能會卡頓。
site-fp-fps-label = 60 Hz 畫格上限
site-fp-fps-note = 把動畫限制在每秒 60 格。高更新率螢幕看起來會比較不流暢。

## The fingerprinting settings in the group "Network"

site-fp-group-network = 網路
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC（瀏覽器中的通話）
site-fp-webrtc-on-label = 允許通話
site-fp-webrtc-on-note = 通話與視訊聊天可以使用。網站看不到您的區域網路位址。
site-fp-webrtc-proxy-label = 只透過您的 Proxy
site-fp-webrtc-proxy-note = 通話只會透過您的 Proxy 連線，而且服務必須提供可透過 Proxy 連上的中繼。沒有 Proxy 時，通話無法連線。
site-fp-webrtc-off-label = 封鎖
site-fp-webrtc-off-note = 網站無法使用 WebRTC。瀏覽器中的通話與視訊聊天無法使用。
site-fp-rtc-proxy-label = WebRTC 永不繞過 Proxy
site-fp-rtc-proxy-note = 通話也會經過您的 Proxy。在 Proxy 後方，通話連線可能比較慢。
site-fp-partition-label = 分隔經 Proxy 的連線
site-fp-partition-note = 每個網站都有自己的 Proxy 連線。頁面載入可能稍慢。
site-fp-prefetch-label = 關閉預先擷取
site-fp-prefetch-note = 您點擊鏈結之前，{ -brand-short-name } 不會先載入鏈結。頁面可能晚一點才開啟。
site-fp-encrypted-dns-label = 加密 DNS
site-fp-encrypted-dns-note = { -brand-short-name } 會透過加密的解析器查詢網站。路由器過濾功能會失效，家中或公司網路上的名稱也會失效，直到您把該名稱加入「安全 DNS」›「內部名稱」。

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = 隱私訊號
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = 告訴網站不要販售或分享您的資料。某些地區的法律要求網站遵循這項要求。
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = 要求網站不要追蹤您。沒有任何規定要求網站遵循，也很少有網站這麼做。

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = 相容性
site-fp-moz-compat-label = Mozilla 的相容性修正
site-fp-moz-compat-note = 依照 Mozilla 發布的清單，減弱在 Google 與 Bing 網站上的保護。這可能改善這些網站的功能，但網站也比較容易認出您的裝置。

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = 網站讀取的 canvas 與 WebGL 圖片不含雜訊。
site-fp-exception-fonts-label = 已安裝的字型
site-fp-exception-fonts-note = 網站看得到您安裝的字型。
site-fp-exception-voices-label = 所有語音
site-fp-exception-voices-note = 網站可以用您系統上的每一種語音朗讀。
site-fp-exception-languages-label = 您的所有語言
site-fp-exception-languages-note = 網站看得到您設定的每一種語言。
site-fp-exception-gpu-timing-label = WebGPU 時間戳記查詢
site-fp-exception-gpu-timing-note = 網站可以精確測量 GPU 工作的時間。
site-fp-exception-audio-label = 標準音訊硬體
site-fp-exception-audio-note = 網站會看到標準的取樣率、輸出延遲與聲道數。
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = 數位指紋保護例外只適用於有名稱的網站，不適用於像這樣的位址。
