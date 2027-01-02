# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = 所有网站的默认设置
settings-sites-defaults-description = 在您为某个网站单独做出选择之前，该网站会遵循这些默认设置。
settings-sites-defaults-javascript = 在每个网站上运行 JavaScript
settings-sites-defaults-javascript-description = 地址栏旁的 JavaScript 按钮可以为单个网站开启或关闭 JavaScript。
settings-sites-defaults-media = 自动开始播放的视频和音频
settings-sites-defaults-permissions = 权限

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = 在您关闭此隐私窗口之前，{ -brand-short-name } 会保留您在此窗口中为各网站所做的选择。
# The accessible name of the list.
settings-sites-list-label = 您的网站
# The heading over the list of sites.
settings-sites-heading = 您的网站
settings-sites-search = 查找网站
settings-sites-add = 添加网站
settings-sites-empty-title = 尚无网站
settings-sites-empty-body = 当您为某个网站做出选择，或 { -brand-short-name } 在此设备上保存了该网站的缩放比例、拼写检查语言、上传文件夹、Cookie 或其他数据后，该网站就会列在这里。
settings-sites-empty-body-private = 当您在此窗口中为某个网站做出选择后，该网站就会列在这里。
settings-sites-no-match-title = 没有与“{ $typed }”匹配的网站
settings-sites-no-match-body = 请检查拼写，或换一个词试试。
settings-sites-no-kind-title = 没有这类网站
settings-sites-no-kind-body = 请选择显示其他类型的网站。
settings-sites-show-all = 显示所有网站
settings-sites-show-more = 再显示 { $count } 个
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = 显示
settings-sites-filter-all = 所有网站
settings-sites-filter-off = 已关闭所有保护
settings-sites-filter-fingerprinting = 已关闭数字指纹跟踪保护
settings-sites-filter-exceptions = 有数字指纹跟踪例外
settings-sites-filter-hidden = 有已移除的元素
settings-sites-filter-js-allow = 已允许 JavaScript
settings-sites-filter-js-block = 已阻止 JavaScript
settings-sites-filter-permissions = 有权限设置
settings-sites-filter-extensions = 有扩展开关
settings-sites-filter-media =
    { $choice ->
        [allow] 视频和音频：一律允许
        [ask] 视频和音频：先询问
       *[block] 视频和音频：一律拒绝
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = 开启所有保护
settings-sites-protections-full = 开启所有保护，不使用 Mozilla 的修复
settings-sites-protections-fingerprinting = 关闭数字指纹跟踪保护
settings-sites-protections-off = 关闭所有保护

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = 网站或地址
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = 添加网站
settings-sites-add-empty = 请输入网站，或粘贴一个地址。
settings-sites-add-invalid = 请输入 ebay.co.uk 这样的网站，或粘贴一个地址。
settings-sites-add-covers = { $site } 的设置适用于 { $site } 上的每个地址。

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

settings-sites-differs-exceptions = 数字指纹跟踪例外：{ $list }
settings-sites-differs-insecure = 网站不安全时直接打开，不显示警告
settings-sites-differs-media =
    { $choice ->
        [allow] 视频和音频：一律允许
        [ask] 视频和音频：先询问
       *[block] 视频和音频：一律拒绝
    }
settings-sites-differs-js-allow = 已允许 JavaScript
settings-sites-differs-js-block = 已阻止 JavaScript
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
       *[other] 已移除 { $count } 个元素
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } 已开启
       *[off] { $name } 已关闭
    }
settings-sites-differs-shown =
    { $count ->
       *[other] 已重新显示 { $count } 个元素
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = 仅对此网站上的个别地址有设置
settings-sites-remove = 移除
# The accessible name of settings-sites-remove.
settings-sites-remove-label = 移除对 { $site } 的选择
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = 将 { $site } 恢复为默认设置。Cookie 和登录状态会保留。
settings-sites-remove-title-host = 移除对 { $host } 的选择。一切重新遵循 { $site } 的设置。
settings-sites-remove-title-with-hosts = 将 { $site } 恢复为默认设置。{ $site } 上各地址的选择会保留。Cookie 和登录状态会保留。
# The status line once a site's choices are removed.
settings-sites-removed = 已移除 { $site }。

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = 移除对 { $site } 的选择？
settings-sites-reset-body =
    { $count ->
       *[other] 对 { $site } 的选择将恢复为默认设置，{ -brand-short-name } 还会从“我的过滤规则”中删除 { $site } 的 { $count } 条元素移除规则。
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
       *[other] 对 { $site } 的选择和数字指纹跟踪例外将恢复为默认设置，{ -brand-short-name } 还会从“我的过滤规则”中删除 { $site } 的 { $count } 条元素移除规则。
    }
settings-sites-reset-confirm =
    { $count ->
       *[other] 移除并删除 { $count } 条规则
    }
settings-sites-reset-keeps = Cookie、登录状态和网站数据会保留。您不会退出登录。

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = 阻止一项下载
settings-sites-hidden-show = 重新显示
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = 重新显示 { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = 在“我的过滤规则”中打开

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

settings-sites-page-row-more-choices =
    { $count ->
       *[other] { $first }，以及另外 { $count } 项选择
    }
settings-sites-page-stored-zoom-first = 缩放至 { $percent }%
settings-sites-page-stored-zoom-later = 缩放至 { $percent }%
settings-sites-page-stored-spellcheck-first = 拼写检查语言为{ $language }
settings-sites-page-stored-spellcheck-later = 拼写检查语言为{ $language }
settings-sites-page-stored-upload-first = 已记住上传文件夹
settings-sites-page-stored-upload-later = 已记住上传文件夹
settings-sites-page-stored-data-first = { $size } 网站数据
settings-sites-page-stored-data-later = { $size } 网站数据
settings-sites-page-stored-cookies-first = 有 Cookie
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
settings-sites-page-back = 网站
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · 设置
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = 更多
# The accessible name of that button.
settings-sites-page-more-label = 此网站的更多操作
# The menu's item.
settings-sites-page-add-address-item = 添加地址…
settings-sites-page-private-note = 对此网站的更改会保留到您关闭此隐私窗口为止
settings-sites-page-nothing-saved = 没有为 { $site } 保存任何内容。
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = 适用于
settings-sites-page-scope-whole = 整个网站
# The last choice in that menu.
settings-sites-page-scope-add-address = 添加地址…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = { $site } 上的地址
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = 添加地址
settings-sites-page-add-address-covers-host = 权限仅为 { $address } 保存。其他设置适用于 { $host }。
settings-sites-page-add-address-covers-site = 权限仅为 { $address } 保存。其他设置适用于整个网站。
settings-sites-page-add-address-empty = 请输入 { $site } 上的地址。
settings-sites-page-add-address-invalid = 请输入 { $site } 上的地址。
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = 整个网站
settings-sites-page-whole-note = 这些设置适用于 { $site } 上的每个地址。
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = 针对 { $host }
settings-sites-page-host-note = 未针对 { $host } 设置的项目会遵循整个网站的设置。

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = 默认
settings-sites-page-protections = 保护
settings-sites-page-protections-description = 保护功能会拦截跟踪器和广告，并抵御数字指纹跟踪。
settings-sites-page-media = 视频和音频
settings-sites-page-media-default =
    { $choice ->
        [allow] 所有网站的默认设置：一律允许
        [ask] 所有网站的默认设置：先询问
       *[block] 所有网站的默认设置：一律拒绝
    }
settings-sites-page-exceptions = 数字指纹跟踪例外
settings-sites-page-exceptions-description = 此列表中的脚本可以读取您设备的详细信息。
settings-sites-page-exceptions-protection-off = 此网站的数字指纹跟踪保护已关闭，因此此网站可以读取所有值。
settings-sites-page-exceptions-private = 隐私窗口无法保存数字指纹跟踪例外。
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = 已允许
settings-sites-page-javascript-blocked = 已阻止
settings-sites-page-javascript-default-allowed = 所有网站的默认设置：已允许
settings-sites-page-javascript-default-blocked = 所有网站的默认设置：已阻止
settings-sites-page-keep-links = 链接留在此标签页中打开
settings-sites-page-keep-links-description = { $site } 页面之间的链接不能打开新标签页或新窗口。
settings-sites-page-identify-as-chrome = 标识为 Chrome
settings-sites-page-identify-as-chrome-description = 告诉此网站您在使用 Chrome。有些网站会屏蔽其他浏览器，或在其他浏览器中无法正常工作。更改此设置会重新加载此网站已打开的标签页。
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = 扩展

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = 权限
settings-sites-page-permissions-description = 这些权限在每个 Workspace 中都适用。
settings-sites-page-permissions-none = 没有为 { $site } 保存任何权限。
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label }（{ $scheme } 页面）
settings-sites-page-permission-name-address = { $label }（{ $address }）
settings-sites-page-permission-name-scheme-address = { $label }（{ $address } 的 { $scheme } 页面）
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = 默认（{ $state }）
# The cookie permission's choices.
settings-sites-page-cookie-allow = 允许
settings-sites-page-cookie-block = 阻止
settings-sites-page-permission-granted-by-default = { -brand-short-name } 默认授予此权限
settings-sites-page-permission-cookie-exception = 您的 Cookie 设置的例外

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = 已移除的元素
settings-sites-page-hidden-every-port = 已移除的元素在 { $host } 的每个端口上都保持移除。
settings-sites-page-hidden-empty-title = 尚未移除任何内容
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = 您用“从此网站移除”移除的网站内容会显示在这里。
settings-sites-page-hidden-inherited =
    { $count ->
       *[other] { $host } 还遵循整个网站的 { $count } 条规则。
    }
settings-sites-page-markup = Markup 笔记
settings-sites-page-markup-empty-title = 没有 Markup 笔记
settings-sites-page-markup-empty-body = 您用 Markup 在此网站的页面上做的笔记会显示在这里。
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
       *[other] { $count } 条笔记
    }
settings-sites-page-markup-open = 打开
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = 打开 { $page }
settings-sites-page-markup-clear = 清除 Markup 笔记
settings-sites-page-markup-clear-title = 清除 { $site } 上的 Markup 笔记？
settings-sites-page-markup-clear-body =
    { $count ->
       *[other] 将从所有设备上删除 { $count } 条笔记及其回复。
    }
settings-sites-page-markup-clear-confirm = 清除
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = 移除
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = 已移除
settings-sites-page-style-undo = 撤销
settings-sites-page-style-inherited-site = { $style }。此 Colorshift 是为整个网站保存的。
settings-sites-page-style-inherited-host = { $style }。此 Colorshift 是为 { $host } 保存的。
settings-sites-page-style-empty-title = 尚无 Colorshift
settings-sites-page-style-empty-body = 您用 Colorshift 选择的颜色、主题和字体会显示在这里。

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = 网站数据
settings-sites-page-data-reading = 仍在读取存储的数据。读取完成后，Workspace 和大小会显示在这里。
settings-sites-page-data-reading-slow = 读取存储的数据需要一些时间。
settings-sites-page-data-empty-title = 没有 Cookie 或网站数据
settings-sites-page-data-empty-body = 此网站存储在此设备上的内容会显示在这里。
settings-sites-page-data-shared = 共享 Cookie 存储
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = 已隔离
# A Workspace with no name.
settings-sites-page-data-untitled = 未命名 Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = 已移除的 Workspace
settings-sites-page-data-removed-description = 此 Workspace 已被删除
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = 仅 Cookie
settings-sites-page-data-clear = 清除
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = 清除：{ $name }
settings-sites-page-data-not-cleared = 未清除。{ -brand-short-name } 无法写入磁盘。
settings-sites-page-data-clear-again = 重试
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = 重试清除：{ $name }
settings-sites-page-data-clear-everywhere = 全部清除
settings-sites-page-clear-everywhere-title = 在所有位置清除 { $site }？
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = 清除后，您将在每个 Workspace 中退出 { $site } 的登录。
settings-sites-page-clear-everywhere-body = 清除后，您将在每个 Workspace 中退出 { $site } 的登录，此网站的 Cookie 和网站数据也会被删除。
settings-sites-page-clear-everywhere-body-size = 清除后，您将在每个 Workspace 中退出 { $site } 的登录，{ $size } 的 Cookie 和网站数据也会被删除。
settings-sites-page-clear-everywhere-body-places = 清除后，您将在每个 Workspace 中退出 { $site } 的登录，{ $places }中此网站的 Cookie 和网站数据也会被删除。
settings-sites-page-clear-everywhere-body-size-places = 清除后，您将在每个 Workspace 中退出 { $site } 的登录，{ $places }中 { $size } 的 Cookie 和网站数据也会被删除。
settings-sites-page-clear-everywhere-confirm = 清除并退出登录
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = 共享 Cookie 存储
settings-sites-page-data-place-removed = 已移除的 Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = 抹去此网站
settings-sites-page-forget-description = 清除 { -brand-short-name } 在每个 Workspace 中为 { $site } 保存的一切。
settings-sites-page-forget-nothing = 没有可抹去的内容。
settings-sites-page-forget-button = 抹去…
# Announced once the site is forgotten.
settings-sites-page-forgotten = 已抹去 { $site }
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = 重试
