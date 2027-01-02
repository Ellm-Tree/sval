# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = 每個網站的預設值
settings-sites-defaults-description = 在您為某個網站做出選擇之前，該網站會依照這些預設值。
settings-sites-defaults-javascript = 在每個網站執行 JavaScript
settings-sites-defaults-javascript-description = 網址列旁的 JavaScript 按鈕可以為單一網站開啟或關閉 JavaScript。
settings-sites-defaults-media = 自動開始播放的影片與音訊
settings-sites-defaults-permissions = 權限

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } 會保留此隱私視窗對每個網站的選擇，直到您關閉視窗。
# The accessible name of the list.
settings-sites-list-label = 您的網站
# The heading over the list of sites.
settings-sites-heading = 您的網站
settings-sites-search = 尋找網站
settings-sites-add = 新增網站
settings-sites-empty-title = 還沒有網站
settings-sites-empty-body = 當您為網站做出選擇，或 { -brand-short-name } 在此裝置上保存了網站的縮放比例、拼字語言、上傳資料夾、Cookie 或其他資料時，該網站就會列在這裡。
settings-sites-empty-body-private = 當您在此視窗為網站做出選擇時，該網站就會列在這裡。
settings-sites-no-match-title = 沒有符合「{ $typed }」的網站
settings-sites-no-match-body = 請檢查拼字，或換個字詞試試。
settings-sites-no-kind-title = 沒有這類網站
settings-sites-no-kind-body = 請選擇顯示其他類型的網站。
settings-sites-show-all = 顯示所有網站
settings-sites-show-more = 再顯示 { $count } 個
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = 顯示
settings-sites-filter-all = 所有網站
settings-sites-filter-off = 已關閉所有保護
settings-sites-filter-fingerprinting = 已關閉數位指紋保護
settings-sites-filter-exceptions = 數位指紋保護例外
settings-sites-filter-hidden = 已移除的元素
settings-sites-filter-js-allow = 允許 JavaScript
settings-sites-filter-js-block = 封鎖 JavaScript
settings-sites-filter-permissions = 有權限設定
settings-sites-filter-extensions = 有擴充套件開關
settings-sites-filter-media =
    { $choice ->
        [allow] 影片與音訊：總是允許
        [ask] 影片與音訊：先詢問
       *[block] 影片與音訊：總是拒絕
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = 已開啟所有保護
settings-sites-protections-full = 已開啟所有保護，不套用 Mozilla 的修正
settings-sites-protections-fingerprinting = 已關閉數位指紋保護
settings-sites-protections-off = 已關閉所有保護

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = 網站或網址
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = 新增網站
settings-sites-add-empty = 請輸入網站，或貼上網址。
settings-sites-add-invalid = 請輸入像 ebay.co.uk 這樣的網站，或貼上網址。
settings-sites-add-covers = { $site } 的設定涵蓋 { $site } 上的每個網址。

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

settings-sites-differs-exceptions = 數位指紋保護例外：{ $list }
settings-sites-differs-insecure = 網站不安全時不顯示警告就開啟
settings-sites-differs-media =
    { $choice ->
        [allow] 影片與音訊：總是允許
        [ask] 影片與音訊：先詢問
       *[block] 影片與音訊：總是拒絕
    }
settings-sites-differs-js-allow = 允許 JavaScript
settings-sites-differs-js-block = 封鎖 JavaScript
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed = { $count } 個已移除的元素
settings-sites-differs-extension =
    { $state ->
        [on] { $name } 開啟
       *[off] { $name } 關閉
    }
settings-sites-differs-shown = { $count } 個元素已重新顯示
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = 只有此網站上的個別網址有設定
settings-sites-remove = 移除
# The accessible name of settings-sites-remove.
settings-sites-remove-label = 移除 { $site } 的設定
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = 將 { $site } 恢復為預設值。Cookie 與登入狀態會保留。
settings-sites-remove-title-host = 移除 { $host } 的設定。一切重新依照 { $site }。
settings-sites-remove-title-with-hosts = 將 { $site } 恢復為預設值。{ $site } 上的個別網址會保留各自的設定。Cookie 與登入狀態會保留。
# The status line once a site's choices are removed.
settings-sites-removed = 已移除 { $site }。

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = 要移除 { $site } 的設定嗎？
settings-sites-reset-body = { $site } 的設定會恢復為預設值，{ -brand-short-name } 也會從「我的過濾規則」刪除 { $site } 的 { $count } 條移除元素規則。
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions = { $site } 的設定與數位指紋保護例外會恢復為預設值，{ -brand-short-name } 也會從「我的過濾規則」刪除 { $site } 的 { $count } 條移除元素規則。
settings-sites-reset-confirm = 移除並刪除 { $count } 條規則
settings-sites-reset-keeps = Cookie、登入狀態與網站資料會保留。您會維持登入。

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = 阻止下載
settings-sites-hidden-show = 重新顯示
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = 重新顯示 { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = 在「我的過濾規則」中開啟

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

settings-sites-page-row-more-choices = { $first }，與另外 { $count } 項設定
settings-sites-page-stored-zoom-first = 縮放至 { $percent }%
settings-sites-page-stored-zoom-later = 縮放至 { $percent }%
settings-sites-page-stored-spellcheck-first = 以{ $language }檢查拼字
settings-sites-page-stored-spellcheck-later = 以{ $language }檢查拼字
settings-sites-page-stored-upload-first = 已記住上傳資料夾
settings-sites-page-stored-upload-later = 已記住上傳資料夾
settings-sites-page-stored-data-first = { $size } 的網站資料
settings-sites-page-stored-data-later = 有 { $size } 的網站資料
settings-sites-page-stored-cookies-first = Cookie
settings-sites-page-stored-cookies-later = 有 Cookie
# Adds a part to the line.
settings-sites-page-row-join = { $line }，{ $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = 網站
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · 設定
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = 更多
# The accessible name of that button.
settings-sites-page-more-label = 此網站的更多選項
# The menu's item.
settings-sites-page-add-address-item = 新增網址…
settings-sites-page-private-note = 對此網站的變更會保留到您關閉此隱私視窗為止
settings-sites-page-nothing-saved = 沒有為 { $site } 儲存任何內容。
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = 套用範圍
settings-sites-page-scope-whole = 整個網站
# The last choice in that menu.
settings-sites-page-scope-add-address = 新增網址…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = { $site } 上的網址
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = 新增網址
settings-sites-page-add-address-covers-host = 權限只會為 { $address } 儲存。其他設定涵蓋 { $host }。
settings-sites-page-add-address-covers-site = 權限只會為 { $address } 儲存。其他設定涵蓋整個網站。
settings-sites-page-add-address-empty = 請輸入 { $site } 上的網址。
settings-sites-page-add-address-invalid = 請輸入 { $site } 上的網址。
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = 整個網站
settings-sites-page-whole-note = 這些設定涵蓋 { $site } 上的每個網址。
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = 針對 { $host }
settings-sites-page-host-note = 沒有為 { $host } 設定的項目會依照整個網站的設定。

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = 預設
settings-sites-page-protections = 保護
settings-sites-page-protections-description = 保護功能會封鎖追蹤器與廣告，並抵擋數位指紋追蹤。
settings-sites-page-media = 影片與音訊
settings-sites-page-media-default =
    { $choice ->
        [allow] 所有網站的預設值：總是允許
        [ask] 所有網站的預設值：先詢問
       *[block] 所有網站的預設值：總是拒絕
    }
settings-sites-page-exceptions = 數位指紋保護例外
settings-sites-page-exceptions-description = 這份清單上的指令碼可以讀取您裝置的詳細資訊。
settings-sites-page-exceptions-protection-off = 此網站的數位指紋保護已關閉，所以網站可能讀取每一項數值。
settings-sites-page-exceptions-private = 隱私視窗無法保留數位指紋保護例外。
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = 已允許
settings-sites-page-javascript-blocked = 已封鎖
settings-sites-page-javascript-default-allowed = 所有網站的預設值：允許
settings-sites-page-javascript-default-blocked = 所有網站的預設值：封鎖
settings-sites-page-keep-links = 讓鏈結留在此分頁
settings-sites-page-keep-links-description = { $site } 頁面之間的鏈結無法開啟新分頁或新視窗。
settings-sites-page-identify-as-chrome = 偽裝成 Chrome
settings-sites-page-identify-as-chrome-description = 告訴此網站您使用的是 Chrome。有些網站會擋掉其他瀏覽器，或在其他瀏覽器中無法正常運作。變更此設定會重新載入此網站已開啟的分頁。
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = 擴充套件

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = 權限
settings-sites-page-permissions-description = 這些權限適用於每個 Workspace。
settings-sites-page-permissions-none = 沒有為 { $site } 儲存任何權限。
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label }（{ $scheme } 頁面）
settings-sites-page-permission-name-address = { $label }（{ $address }）
settings-sites-page-permission-name-scheme-address = { $label }（{ $address } 的 { $scheme } 頁面）
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = 預設（{ $state }）
# The cookie permission's choices.
settings-sites-page-cookie-allow = 允許
settings-sites-page-cookie-block = 封鎖
settings-sites-page-permission-granted-by-default = { -brand-short-name } 預設授予此權限
settings-sites-page-permission-cookie-exception = 您的 Cookie 設定的例外

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = 已移除的元素
settings-sites-page-hidden-every-port = 已移除的元素在 { $host } 的每個連接埠上都會保持移除。
settings-sites-page-hidden-empty-title = 還沒有移除任何內容
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = 您用「從此網站移除」移除的網站內容會顯示在這裡。
settings-sites-page-hidden-inherited = { $host } 也會依照整個網站的 { $count } 條規則。
settings-sites-page-markup = Markup 筆記
settings-sites-page-markup-empty-title = 沒有 Markup 筆記
settings-sites-page-markup-empty-body = 您用 Markup 在此網站頁面上做的筆記會顯示在這裡。
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes = { $count } 則筆記
settings-sites-page-markup-open = 開啟
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = 開啟 { $page }
settings-sites-page-markup-clear = 清除 Markup 筆記
settings-sites-page-markup-clear-title = 要清除 { $site } 上的 Markup 筆記嗎？
settings-sites-page-markup-clear-body = 將從每台裝置刪除 { $count } 則筆記及其回覆。
settings-sites-page-markup-clear-confirm = 清除
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = 移除
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = 已移除
settings-sites-page-style-undo = 還原
settings-sites-page-style-inherited-site = { $style }。此 Colorshift 是為整個網站儲存的。
settings-sites-page-style-inherited-host = { $style }。此 Colorshift 是為 { $host } 儲存的。
settings-sites-page-style-empty-title = 還沒有 Colorshift
settings-sites-page-style-empty-body = 您用 Colorshift 選擇的色彩、佈景主題與字型會顯示在這裡。

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = 網站資料
settings-sites-page-data-reading = 仍在讀取儲存的資料。完成後這裡會顯示 Workspace 與大小。
settings-sites-page-data-reading-slow = 讀取儲存的資料需要一點時間。
settings-sites-page-data-empty-title = 沒有 Cookie 或網站資料
settings-sites-page-data-empty-body = 此網站在此裝置上儲存的內容會顯示在這裡。
settings-sites-page-data-shared = 共用 Cookie 儲存區
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = 已隔離
# A Workspace with no name.
settings-sites-page-data-untitled = 未命名的 Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = 已移除的 Workspace
settings-sites-page-data-removed-description = 該 Workspace 已被刪除
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = 只有 Cookie
settings-sites-page-data-clear = 清除
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = 清除：{ $name }
settings-sites-page-data-not-cleared = 未清除。{ -brand-short-name } 無法寫入磁碟。
settings-sites-page-data-clear-again = 重試
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = 再試一次清除：{ $name }
settings-sites-page-data-clear-everywhere = 全部清除
settings-sites-page-clear-everywhere-title = 要清除 { $site } 在所有地方的資料嗎？
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = 清除後，您會在每個 Workspace 登出 { $site }。
settings-sites-page-clear-everywhere-body = 清除後，您會在每個 Workspace 登出 { $site }，此網站的 Cookie 與網站資料也會被刪除。
settings-sites-page-clear-everywhere-body-size = 清除後，您會在每個 Workspace 登出 { $site }，並刪除 { $size } 的 Cookie 與網站資料。
settings-sites-page-clear-everywhere-body-places = 清除後，您會在每個 Workspace 登出 { $site }，並從 { $places } 刪除此網站的 Cookie 與網站資料。
settings-sites-page-clear-everywhere-body-size-places = 清除後，您會在每個 Workspace 登出 { $site }，並從 { $places } 刪除 { $size } 的 Cookie 與網站資料。
settings-sites-page-clear-everywhere-confirm = 清除並登出
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = 共用 Cookie 儲存區
settings-sites-page-data-place-removed = 已移除的 Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = 忘記此網站
settings-sites-page-forget-description = 清除 { -brand-short-name } 在每個 Workspace 為 { $site } 保存的所有內容。
settings-sites-page-forget-nothing = 沒有可忘記的內容。
settings-sites-page-forget-button = 忘記…
# Announced once the site is forgotten.
settings-sites-page-forgotten = 已忘記 { $site }
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = 重試
