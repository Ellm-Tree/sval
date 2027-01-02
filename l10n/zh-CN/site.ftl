# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = 不安全
site-protection-label-dangerous = 危险网站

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

site-protection-name-on = 保护已开启
site-protection-name-off = 此网站的保护已关闭
site-protection-name-trackers =
    保护：已拦截 { $trackers ->
       *[other] { $trackers } 个跟踪器
    }
site-protection-name-ads =
    保护：已拦截 { $ads ->
       *[other] { $ads } 个广告
    }
site-protection-name-trackers-ads =
    保护：已拦截 { $trackers ->
       *[other] { $trackers } 个跟踪器
    }和 { $ads ->
       *[other] { $ads } 个广告
    }
site-protection-name-fingerprinters =
    保护：已抵御 { $fingerprinters ->
       *[other] { $fingerprinters } 个数字指纹跟踪程序
    }
site-protection-name-trackers-fingerprinters =
    保护：已拦截 { $trackers ->
       *[other] { $trackers } 个跟踪器
    }，已抵御 { $fingerprinters ->
       *[other] { $fingerprinters } 个数字指纹跟踪程序
    }
site-protection-name-ads-fingerprinters =
    保护：已拦截 { $ads ->
       *[other] { $ads } 个广告
    }，已抵御 { $fingerprinters ->
       *[other] { $fingerprinters } 个数字指纹跟踪程序
    }
site-protection-name-trackers-ads-fingerprinters =
    保护：已拦截 { $trackers ->
       *[other] { $trackers } 个跟踪器
    }和 { $ads ->
       *[other] { $ads } 个广告
    }，已抵御 { $fingerprinters ->
       *[other] { $fingerprinters } 个数字指纹跟踪程序
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = 连接不安全。{ $protections }
site-protection-name-mixed = 此页面的部分内容不安全。{ $protections }
site-protection-name-exception = 您信任此网站的证书。{ -brand-short-name } 无法验证该证书。{ $protections }
site-protection-name-dangerous = 危险网站。{ -brand-short-name } 已拦截此网站。
site-protection-name-cert-error = 证书错误。{ -brand-short-name } 没有加载此页面。
site-protection-name-https-only-error = 连接不安全。{ -brand-short-name } 没有加载此页面。
site-protection-name-net-error = 页面未加载。
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · { $month }发生过数据泄露
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = 保护仅适用于网站。
site-protection-internal-extension-name = { $extension }，扩展的页面。保护仅适用于网站。
site-protection-internal-file-name = 本地文件。保护仅适用于网站。
site-protection-internal-sval-name = { -brand-short-name } 页面。保护仅适用于网站。

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = 不是网站
site-protection-internal-extension-status = 扩展的页面
site-protection-internal-extension-line = 来自扩展
site-protection-internal-file-title = 本地文件
site-protection-internal-file-status = 在此设备上
site-protection-internal-file-line = 此设备上的文件
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = { -brand-short-name } 自己的页面
site-protection-internal-sval-line = 内置于 { -brand-short-name }
site-protection-internal-well = 拦截和网站控制不适用于 { -brand-short-name } 自己的页面、本地文件或扩展。除非您主动要求，否则此页面上的任何内容都不会访问网络。
site-protection-internal-well-other = 此页面没有网络地址，因此拦截和网站控制对此页面不适用。

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = 保护
# The line under the site's name.
site-protection-status-on = 保护已开启
site-protection-status-off = 此网站的保护已关闭
site-protection-status-not-loaded = 页面未加载
# The button that goes back from a list or from the connection's details.
site-protection-back = 返回
site-protection-footer-sync = 您的选择会同步到您的所有设备。
site-protection-footer-private = 在隐私窗口中所做的选择会保留到您关闭隐私窗口为止，且永不同步。
# A link to Settings' list of sites.
site-protection-manage-sites = 管理网站

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = 在此页面上
# The heading while protections are off for the site.
site-protection-rows-allowed = 此页面上已允许
site-protection-list-trackers = 已拦截的跟踪器
site-protection-list-trackers-on = 在 { $site } 上拦截的跟踪器
site-protection-list-ads = 已拦截的广告
site-protection-list-ads-on = 在 { $site } 上拦截的广告
site-protection-list-fingerprinting = 已抵御的数字指纹跟踪
site-protection-list-fingerprinting-on = 在 { $site } 上抵御的数字指纹跟踪
site-protection-list-allowed = 已加载的跟踪器
site-protection-list-allowed-on = 在 { $site } 上加载的跟踪器
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas 返回了虚假结果
site-protection-false-fonts = 字体返回了虚假结果
site-protection-false-canvas-fonts = Canvas 和字体返回了虚假结果
site-protection-list-empty = 此页面上目前没有内容。
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = 其他
# The button that copies a listed site's addresses.
site-protection-list-copy = 复制

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = 选择
site-protection-switches-site = 此网站
site-protection-switches-note = 更改后会重新加载标签页
site-protection-main = 保护
site-protection-main-site = 此网站的保护
site-protection-main-sub = 拦截跟踪器和广告，并抵御数字指纹跟踪。
site-protection-fp = 数字指纹跟踪保护
site-protection-fp-sub = 关闭后，此网站可以读取您设备的真实数值。
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = 开启后，在此网站上保持完整保护。
site-protection-fp-private-fix = 隐私窗口在此网站上始终使用 Mozilla 的修复，因此无法在这里开启完整保护。
site-protection-fp-private = 隐私窗口无法单独关闭数字指纹跟踪保护。请改为关闭此网站的所有保护。
site-protection-compat = Mozilla 的修复会削弱此网站上的保护，因此此网站更容易识别出您的设备。

## The connection's line in the protection panel

site-connection-line-secure = 连接安全
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = 您的安全软件或 IT 团队可以看到此网站
site-connection-line-blocked-parts = { -brand-short-name } 已拦截此页面上不安全的部分
site-connection-line-associated = 从其他页面打开
site-connection-line-http = 连接不安全
site-connection-line-mixed = 此页面的部分内容不安全
site-connection-line-exception = 证书例外
site-connection-line-cert-error = 证书错误
site-connection-line-https-only-error = 连接不安全
site-connection-line-dangerous = 危险网站
site-connection-line-net-error = 未连接
site-connection-line-local = 没有可显示的连接
site-connection-note-custom-root = 杀毒软件和工作单位常常用这种方式检查网站。
site-connection-note-blocked-parts = 此页面试图以可能被他人篡改的方式加载部分内容，因此 { -brand-short-name } 拦截了这些内容。如果页面上有什么不能正常使用，很可能就是这个原因。

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = 此连接不私密
site-connection-card-http-body = 您在这里输入的任何内容（例如密码或卡号）都可能被网络上的其他人读取或更改。
site-connection-card-mixed-title = 此页面的部分内容不私密
site-connection-card-mixed-body = 此页面上的部分图像或媒体在加载时未加密，因此网络上的其他人可以查看或更改这些内容。
site-connection-card-exception-title = 您选择了信任此证书
site-connection-card-exception-body = { -brand-short-name } 无法验证此网站的运营者。
site-connection-card-cert-error-title = { -brand-short-name } 没有加载此页面
site-connection-card-cert-error-body = { -brand-short-name } 无法验证此网站的证书。可能有人在冒充此网站。
site-connection-card-https-only-error-title = { -brand-short-name } 没有加载此页面
site-connection-card-https-only-error-body = 此网站不提供安全连接，而 HTTPS-Only 模式已开启。
site-connection-card-dangerous-title = { -brand-short-name } 已拦截此网站
site-connection-card-dangerous-body = 据报告，此网站会窃取信息或安装有害软件。

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = 连接安全
site-connection-view-secure-sub = 这是 { $site }，您发送的内容已加密。
site-connection-view-mixed-title = 此页面的部分内容不安全
site-connection-view-mixed-sub = 页面已加密，但其中的部分图像或媒体未加密。
site-connection-view-exception-title = 您信任此证书
site-connection-view-exception-sub = { -brand-short-name } 无法验证该证书。您为此网站添加了例外。
site-connection-view-http-title = 连接不安全
site-connection-view-http-sub = { $site } 未使用 HTTPS。您发送的任何内容都可能在网络上被读取。
site-connection-view-cert-error-title = 证书错误
site-connection-view-cert-error-sub = { -brand-short-name } 无法验证此网站的证书，因此没有加载此页面。
site-connection-view-https-only-error-title = 连接不安全
site-connection-view-https-only-error-sub = { $site } 没有安全版本，因此 { -brand-short-name } 没有打开此网站。
site-connection-view-dangerous-title = 危险网站
site-connection-view-dangerous-sub = 此网站被报告为有害网站，因此 { -brand-short-name } 没有加载。
# Opens the page's details in a window of their own.
site-connection-more = 更多信息
# Under "More information": the name of the window that opens.
site-connection-more-sub = 页面信息

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = 已验证为
site-cert-not-verified = 未验证
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner }（已在欧盟验证）
site-cert-issued-by = 颁发者
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name }（自签名）
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer }（已安装在此设备上）
# The dates the certificate is good for.
site-cert-valid = 有效期
site-cert-encryption = 加密
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = 无
site-cert-remove-exception = 移除证书例外
site-cert-remove-exception-hint = { -brand-short-name } 会再次向您发出警告，并停止加载此网站。

## HTTPS-Only Mode in the connection's details

site-https-only-label = 在此网站上使用 HTTPS-Only
site-https-only-note = 已关闭，因为您设置了例外。开启后会先尝试 HTTPS。会重新加载标签页。
site-https-only-note-private = 已关闭，因为您为此网站设置了例外。隐私窗口无法移除该例外。
site-https-only-note-saved = 已在所有设备上对此网站关闭。开启后会再次显示警告。会重新加载标签页。
site-https-only-open = 打开此网站
site-https-only-always-devices = 在您的所有设备上始终打开
site-https-only-always = 始终打开此网站，不显示警告

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = 此网站发生过数据泄露
site-breach-meta-accounts = { $month } · { $accounts } 个账户
site-breach-body = 如果您在这里有账户，请更改账户密码。
site-breach-body-exposed = 泄露的内容包括：{ $classes }。如果您在这里有账户，请更改账户密码。
site-breach-source = 数据来自 { $source }
site-breach-dismiss = 关闭

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = 网站设置
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = 网站设置。此网站有 Colorshift。
site-controls-remove-name = 从此网站移除
site-controls-remove-count =
    { $count ->
       *[other] 从此网站移除（这里有 { $count } 条移除元素的规则）
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = 从此网站移除：已开启。点击可退出。
site-controls-remove-off-private = 从此网站移除（在隐私窗口中不可用）
site-controls-remove-off-no-site = 从此网站移除（仅适用于网站）
site-controls-snip-name = Snip
site-controls-snip-count = Snip（已剪掉 { $count } 个，重新加载后恢复）
site-controls-snip-on = Snip：已开启。点击可退出。
site-controls-snip-off-no-site = Snip（仅适用于网站）
site-controls-markup-name = Markup
site-controls-markup-off = Markup（此页面不可用）
site-controls-markup-on = Markup：已开启。点击可退出。
site-controls-colorshift-name = 为此网站设置 Colorshift
site-controls-colorshift-off-private = 为此网站设置 Colorshift（在隐私窗口中不可用）
site-controls-colorshift-off-no-site = 为此网站设置 Colorshift（仅适用于网站）
site-controls-clean-address-name = 复制干净地址

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = 视频和音频
site-controls-media-sharing-screen = 视频和音频：正在播放。此页面共享您的屏幕时，无法停止视频和音频。
site-controls-media-using-device = 视频和音频：正在播放。此页面使用您的摄像头或麦克风时，无法停止视频和音频。
site-controls-media-allowed-visit = 视频和音频：本次访问已允许。点击可停止。
site-controls-media-allowed-always = 视频和音频：在此网站上一律允许。点击可停止。
site-controls-media-allowed = 视频和音频：已允许。点击可停止。
site-controls-media-asked =
    { $what ->
        [video] 视频和音频：此页面曾尝试播放视频。点击可在本次访问中允许。
        [audio] 视频和音频：此页面曾尝试播放音频。点击可在本次访问中允许。
       *[media] 视频和音频：此页面曾尝试播放媒体。点击可在本次访问中允许。
    }
site-controls-media-stopped-visit = 视频和音频：本次访问已停止。点击可在本次访问中允许。
site-controls-media-blocked-always = 视频和音频：在此网站上一律拒绝。点击可在本次访问中允许。
site-controls-media-blocked = 视频和音频：已阻止。点击可在本次访问中允许。

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } 想播放视频。
        [audio] { $host } 想播放音频。
       *[media] { $host } 想播放媒体。
    }
site-media-ask-allow-visit = 本次访问允许
site-media-ask-allow-visit-accesskey = A
site-media-ask-block-visit = 本次访问不允许
site-media-ask-block-visit-accesskey = D
site-media-ask-allow-always = 一律允许
site-media-ask-allow-always-accesskey = L

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = 摄像头
site-kind-microphone = 麦克风
site-kind-screen = 屏幕
site-kind-geo = 位置
site-kind-xr = 虚拟现实设备
site-kind-serial = 串行设备
site-kind-desktop-notification = 通知
site-kind-persistent-storage = 存储
site-kind-storage-access = Cookie
# Stands for a kind that has no name of its own.
site-kind-other = 权限

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = 摄像头：正在使用。点击可关闭画面。
site-controls-live-camera-muted = 摄像头：画面已关闭。点击可恢复。
site-controls-live-microphone = 麦克风：正在使用。点击可静音。
site-controls-live-microphone-muted = 麦克风：已静音。点击可取消静音。
site-controls-live-screen = 正在共享您的屏幕。点击可停止或更改。
site-controls-live-xr = 虚拟现实设备：正在使用。点击可打开网站设置。
site-controls-live-serial = 串行设备：正在使用。点击可打开网站设置。
site-controls-location-asking = 位置：此网站正在请求。提示已打开。
site-controls-location-waiting = 位置：此网站正在请求。点击可作答。
site-controls-location-live = 位置：正在使用。点击可阻止此网站获取位置并重新加载页面。
site-controls-location-blocked = 位置：已阻止。此页面曾尝试使用您的位置。点击可允许此网站获取位置并重新加载页面。

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }：此网站正在请求。提示已打开。
site-controls-ask-waiting = { $name }：此网站正在请求。点击可作答。
site-controls-ask-blocked = { $name }：已在此网站上阻止。此页面曾尝试使用。点击可打开网站设置。
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said }{ $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = 网站设置
# Under the site's name at the top of the menu.
site-menu-status = 网站设置
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = 会重新加载标签页
# A button on a row that puts the row's button beside the address.
site-menu-pin = 固定到地址栏
site-menu-unpin = 从地址栏取消固定
# Under a setting that a private window shows and can't change.
site-menu-private-setting = 隐私窗口无法更改此设置。

## The site menu's section for the devices a page is using

site-menu-in-use-heading = 正在使用
site-menu-sharing-screen = 正在共享屏幕
site-menu-sharing-window = 正在共享窗口
site-menu-sharing-tab = 正在共享标签页
site-menu-stop = 停止
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = 停止共享
site-menu-mute = 静音
site-menu-unmute = 取消静音
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = 关闭摄像头画面
site-menu-unmute-camera = 恢复摄像头画面
site-menu-mute-microphone = 将麦克风静音
site-menu-unmute-microphone = 取消麦克风静音

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = 更改此网站的颜色、主题和字体
site-menu-colorshift-off-private = 在隐私窗口中不可用，因为 Colorshift 会保存您的更改。
site-menu-address-heading = 地址
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = 不含跟踪参数
site-menu-clean-address-untracked = 没有 { -brand-short-name } 已知的跟踪参数
site-menu-markup-heading = Markup
site-menu-markup-create = 开始 Markup
site-menu-markup-exit = 结束 Markup
site-menu-markup-sub = 此页面上的高亮、待办和批注
site-menu-markup-off = 此页面无法使用 Markup

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = 元素
site-menu-remove-label = 从此网站移除…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = 移除元素…
site-menu-remove-sub = 每次访问时都移除
site-menu-remove-off-private = 在隐私窗口中不可用，因为移除元素会保存一条规则。
site-menu-snip-label = Snip…
site-menu-snip-sub = 重新加载后恢复

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = 此网站的移除规则
site-rules-label-scope = { $scope } 的移除规则
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = 在设置中查看全部 { $count } 条
site-rules-manage = 在设置中管理
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] 目前没有移除此页面上的任何内容
       *[other] 移除此页面上的 { $count } 个元素
    }
site-rule-stops-download = 阻止此网站上的一项下载
site-rule-turned-off-on = 已在 { $host } 上关闭
site-rule-set-for-site = 为整个网站设置
site-rule-set-for-scope = 为 { $scope } 设置
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = 删除此规则
site-rule-delete-named = 删除此规则：{ $rule }
site-rule-delete-or-turn-on = 删除或重新开启此规则
site-rule-delete-or-turn-on-named = 删除或重新开启此规则：{ $rule }
site-rule-delete-or-turn-off = 删除或关闭此规则
site-rule-delete-or-turn-off-named = 删除或关闭此规则：{ $rule }
site-rule-delete-for-site = 删除整个网站的这条规则
site-rule-delete-for-scope = 删除 { $scope } 的这条规则
site-rule-turn-on-for = 对 { $host } 重新开启此规则
site-rule-turn-off-on = 在 { $host } 上关闭此规则

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = 视频和音频
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = 此网站上的视频和音频
site-menu-media-label-scope = { $scope } 上的视频和音频
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = 此网站上的 JavaScript
site-menu-javascript-label-scope = { $scope } 上的 JavaScript
site-menu-javascript-on = JavaScript 已开启
site-menu-javascript-off = JavaScript 已关闭
site-menu-javascript-note = 关闭 JavaScript 会导致部分网站无法正常使用。
site-menu-javascript-private = 隐私窗口无法更改此设置。
site-menu-links-heading = 链接
site-menu-keep-links = 链接留在此标签页中打开
site-menu-keep-links-note = { $scope } 页面之间的链接不能打开新标签页或新窗口。
site-menu-compatibility-heading = 兼容性
site-menu-identify-as-chrome = 标识为 Chrome
site-menu-identify-as-chrome-note = 告诉此网站您在使用 Chrome。有些网站会屏蔽其他浏览器，或在其他浏览器中无法正常工作。
# The section's heading and the slider's name.
site-menu-zoom = 缩放
site-menu-zoom-reset = 重置
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = 权限
site-menu-permissions-scope = 这些权限仅适用于 { $host }。
site-menu-storage-grants-heading = 可以让您在此网站上保持登录的嵌入网站
# The permission to open one kind of link in another app.
site-permission-open-links = 打开 { $type } 链接
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }：{ $value }
# The name of the button that removes the site's answer.
site-permission-clear = 清除“{ $label }”
# Beside a camera or microphone the page is using.
site-permission-in-use = 正在使用
site-permission-allowed-visit = 本次访问已允许
# Under the pop-ups permission.
site-permission-popups-blocked = 此页面上已拦截 { $count } 个

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = 清除 Cookie 和网站数据
site-menu-clear-data-title = 清除 { $site } 的 Cookie 和网站数据？
site-menu-clear-data-body = 您将退出此网站的登录，标签页会重新加载。
site-menu-clear-data-cancel = 取消
site-menu-clear-data-go = 清除并重新加载

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = 仅此地址
site-scope-wide-sub = 整个网站

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = 未针对 { $name } 设置的项目会遵循整个网站的设置。
site-scope-follows-host = 未针对端口 { $port } 设置的项目会遵循 { $host } 的设置。
# Shown under a field that takes the address.
site-scope-covers-host = { $name } 的设置适用于 { $name } 下的每个地址。未针对 { $name } 设置的项目会遵循整个网站的设置。
site-scope-covers-port = { $name } 的设置仅适用于端口 { $port }。未针对端口 { $port } 设置的项目会遵循 { $host } 的设置。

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
       *[other] { $host } 在以下方面保留自己的选择：{ $list }。
    }
site-scope-kind-style = 样式
site-scope-kind-fingerprinting = 数字指纹跟踪
site-scope-kind-protections = 保护
site-scope-kind-javascript = JavaScript
site-scope-kind-links = 链接
site-scope-kind-identify-as-chrome = 标识为 Chrome
site-scope-kind-media = 视频和音频

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = 允许
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = 本次会话允许
site-permission-block = 阻止
site-permission-ask = 询问
# The permission that lets a site offer to install an extension.
site-permission-install = 安装扩展

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = 可以安装扩展
site-permission-install-blocked = 不能安装扩展
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }：已允许
        [session] { $label }：本次会话允许
        [ask] { $label }：每次都问
       *[blocked] { $label }：已阻止
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase }（{ $host }）
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase }（默认）

## Whether a site may play video and audio by itself

site-media-allow = 一律允许
site-media-ask = 先询问
site-media-block = 一律拒绝

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = 为此网站设置 Colorshift…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = 可以更改此网站的外观。更改会同步到您的所有设备。
site-style-close = 关闭
site-style-reset = 重置
site-style-cancel = 取消
site-style-save = 保存
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = 此网站有 Colorshift。

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = 颜色
site-style-wheel-line = 拖动大圆点为页面着色。圆点离中心越远，着色越浓。
# The name of the dot that tints the page's light colors.
site-style-light-colors = 浅色
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = 深色
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] 红色，强度 { $strength }%
        [orange] 橙色，强度 { $strength }%
        [yellow] 黄色，强度 { $strength }%
        [green] 绿色，强度 { $strength }%
        [teal] 青绿色，强度 { $strength }%
        [blue] 蓝色，强度 { $strength }%
        [purple] 紫色，强度 { $strength }%
       *[pink] 粉色，强度 { $strength }%
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] 红色
        [orange] 橙色
        [yellow] 黄色
        [green] 绿色
        [teal] 青绿色
        [blue] 蓝色
        [purple] 紫色
       *[pink] 粉色
    }
site-style-tint-none = 不着色
site-style-contrast = 对比度
site-style-brightness = 亮度
site-style-saturation = 饱和度
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = 无更改
site-style-adjustment-more = 增加 { $percent }%
site-style-adjustment-less = 减少 { $percent }%

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = 主题
site-style-theme-auto = 自动
site-style-theme-light = 浅色
site-style-theme-dark = 深色
site-style-font = 字体
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = 字体：{ $font }
# The page's own font.
site-style-font-original = 原始字体
site-style-font-system = 系统字体
site-style-font-serif = 衬线字体
site-style-font-mono = 等宽字体
# A font that is easy to read.
site-style-font-readable = 易读字体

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
        [red] 红色着色
        [orange] 橙色着色
        [yellow] 黄色着色
        [green] 绿色着色
        [teal] 青绿色着色
        [blue] 蓝色着色
        [purple] 紫色着色
       *[pink] 粉色着色
    }
site-style-summary-contrast-first = 对比度 { $value }
site-style-summary-contrast = 对比度 { $value }
site-style-summary-brightness-first = 亮度 { $value }
site-style-summary-brightness = 亮度 { $value }
site-style-summary-saturation-first = 饱和度 { $value }
site-style-summary-saturation = 饱和度 { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] 浅色主题
       *[dark] 深色主题
    }
site-style-summary-theme =
    { $theme ->
        [light] 浅色主题
       *[dark] 深色主题
    }
site-style-summary-font-first =
    { $font ->
        [system] 系统字体
        [serif] 衬线字体
        [mono] 等宽字体
       *[readable] 易读字体
    }
site-style-summary-font =
    { $font ->
        [system] 系统字体
        [serif] 衬线字体
        [mono] 等宽字体
       *[readable] 易读字体
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = 点击要移除的内容
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = 选择
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = 移除{ $element }
site-picker-snip-title = 点击要剪掉的内容
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = 剪掉
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = 剪掉{ $element }

## The kinds of element the label and the slider name.

site-picker-element-image = 图像
site-picker-element-link = 链接
site-picker-element-frame = 框架
site-picker-element-video = 视频
site-picker-element-audio = 音频
site-picker-element-sidebar = 侧栏
site-picker-element-navigation = 导航
site-picker-element-header = 页眉
site-picker-element-footer = 页脚
site-picker-element-section = 区块
site-picker-element-button = 按钮
site-picker-element-dialog = 对话框
# Any other element.
site-picker-element-box = 方框

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = 从此网站移除
# The card's title, and the button that saves the rule.
site-picker-remove-from = 从 { $site } 移除
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = 移除范围
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = 移除范围大小
site-picker-count =
    { $count ->
       *[other] 移除此页面上的 { $count } 个元素
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = 同时阻止下载
site-picker-download-sub-image = 此图像在此网站上将完全不会加载。
site-picker-download-sub-frame = 此框架在此网站上将完全不会加载。
site-picker-download-sub-video = 此视频在此网站上将完全不会加载。
site-picker-download-sub-audio = 此音频在此网站上将完全不会加载。
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = 已保存到“我的过滤规则”。会同步到您的设备。
site-picker-cancel = 取消
site-picker-remove = 移除

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = 已从 { $site } 移除
site-picker-snipped = 已剪掉。重新加载后元素会恢复。
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = “从此网站移除”在这里不可用。

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = 抹去 { $site }？
# The list of parts follows.
site-forget-body = 在每个 Workspace 中，将清除以下内容：
# The button that forgets the site.
site-forget-ok = 抹去 { $site }
site-forget-cancel = 取消
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = 在每台设备上
# The heading over the parts kept on this device alone.
site-forget-on-this-device = 在此设备上
site-forget-foot = { -brand-short-name } 也会从您的其他设备上移除已同步的部分。抹去 { $site } 后无法撤销。
site-forget-foot-unsynced = { -brand-short-name } 也会从您的其他设备上移除已同步的部分。抹去 { $site } 后无法撤销。{ $site } 的部分历史记录可能仍留在您的其他设备上。

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = 此网站的设置
site-forget-part-exceptions = 数字指纹跟踪例外
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = 元素移除规则
site-forget-part-favorites = 收藏和固定项
site-forget-part-archive = 已归档的标签页
site-forget-part-history = 历史记录
site-forget-part-downloads = 下载
site-forget-part-data = Cookie 和网站数据
site-forget-part-caches = 缓存
site-forget-part-permissions = 权限
site-forget-part-cert-exceptions = 证书例外
# The settings saved for single addresses of the site.
site-forget-part-hosts = { $site } 上各地址的设置

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
       *[other] { $count } 次访问
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
       *[other] { $count } 个主机
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = 仅 Cookie
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = 正在统计…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
       *[other] { $site } 有 { $count } 个部分未能抹去
    }
site-forget-failed-reason = { -brand-short-name } 无法写入磁盘。
site-forget-try-again = 重试

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = 图形
site-fp-canvas-noise-label = Canvas 噪点
site-fp-canvas-noise-note = 为网站从 Canvas 读回的图像添加微弱噪点。图像编辑器可能会出现细微的颜色偏差。
site-fp-webgl-bucket-label = WebGL 厂商归类
site-fp-webgl-bucket-note = 将您的显卡报告为常见的系列。部分游戏可能会选择较低画质。
site-fp-webgpu-flag-label = 隐藏 WebGPU 回退标志
site-fp-webgpu-flag-note = 隐藏 WebGPU 是否以软件方式运行。网站可能会尝试您的设备无法流畅运行的图形效果。
site-fp-webgpu-timestamps-label = 隐藏 WebGPU 时间戳查询
site-fp-webgpu-timestamps-note = 隐藏精确的 GPU 计时。GPU 性能分析工具将得不到精确的计时。
site-fp-canvas-3p-label = 阻止第三方读取 Canvas
site-fp-canvas-3p-note = 嵌入的框架无法读取 Canvas 图像。嵌入的地图、验证码或编辑器可能无法使用。
site-fp-webgl-fixed-label = 固定的 WebGL 字符串
site-fp-webgl-fixed-note = 每个 { -brand-short-name } 都报告相同的图形字符串。3D 网站可能会选错着色器或拒绝运行。
site-fp-gl-limits-label = 限定的 WebGL 和 WebGPU 上限
site-fp-gl-limits-note = 报告常见的图形上限。要求较高的 3D 网站可能会降低细节或无法运行。
site-fp-gl-noise-label = WebGL 读回噪点
site-fp-gl-noise-note = 为从 WebGL 读回的像素添加噪点。3D 工具的截图可能会有颗粒感。

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = 字体和文字
site-fp-lang-fonts-label = 仅语言包字体
site-fp-lang-fonts-note = 网站只能看到系统语言自带的字体。您自己安装的字体不会显示。
site-fp-math-label = 标准数学运算结果
site-fp-math-note = 数学函数在每台设备上给出相同的结果。科学计算工具的结果可能在最后一位上有出入。
site-fp-emoji-label = 内置表情符号字体
site-fp-emoji-note = 表情符号使用 { -brand-short-name } 自己的字体，在每台设备上都一样。表情符号的样子会与您系统的不同，最新的表情符号可能以系统样式显示。
site-fp-generics-label = 受限的通用字体族
site-fp-generics-note = 衬线、无衬线和等宽字体会映射到固定的字体。页面看起来可能比设计的朴素。

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = 外观
site-fp-accent-label = 隐藏系统强调色
site-fp-accent-note = 网站得到的是标准强调色。表单控件的颜色不会与您的系统颜色一致。
site-fp-a11y-hidden-label = 隐藏“降低透明度”和“反转颜色”
site-fp-a11y-hidden-note = 网站无法得知这些系统设置已开启，因此不会按这些设置调整。
site-fp-srgb-label = sRGB 和标准范围
site-fp-srgb-note = 报告为标准显示器。HDR 和广色域图像会以标准色彩显示。
site-fp-sys-colours-label = 替代的系统颜色
site-fp-sys-colours-note = 网站得到的是标准系统颜色。部分控件可能与主题不协调。
site-fp-motion-label = 隐藏“减弱动态效果”和“增强对比度”
site-fp-motion-note = 网站无法得知您要求了减弱动态效果或增强对比度。如果您依赖这两项设置，请保持此项关闭，因为开启后网站不会遵循这两项设置。

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = 屏幕和窗口
site-fp-size-label = 屏幕尺寸归类
site-fp-size-note = 将您的屏幕报告为不小于实际尺寸的常见尺寸。弹出式窗口的位置可能略有偏差。
site-fp-avail-label = 可用屏幕
site-fp-avail-note = 将可用屏幕报告为整个屏幕。弹出式窗口的位置可能略有偏差。
site-fp-outer-label = 窗口外部尺寸
site-fp-outer-note = 将窗口报告为页面加一个标准工具栏的大小。按窗口大小设置的弹出式窗口可能略有偏差。
site-fp-pos-label = 窗口位置 0,0
site-fp-pos-note = 网站看到的窗口位于左上角。紧挨窗口放置的弹出式窗口可能出现在别处。
site-fp-depth-label = 色彩深度
site-fp-depth-note = 报告您系统上大多数屏幕所报告的色彩深度。暂无已知问题。
site-fp-size-tight-label = 更严格的屏幕归类
site-fp-size-tight-note = 将您的屏幕报告为少数几种极常见尺寸之一，且不小于实际尺寸。弹出式窗口的位置可能偏差更大。
site-fp-letterbox-label = 信箱模式
site-fp-letterbox-note = 添加边距，使页面成为常见尺寸。您会在页面四周看到留白条。
site-fp-dpr-label = 固定设备像素比
site-fp-dpr-note = 在正常缩放下报告显示缩放为 2。文字和图像可能略显模糊。

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = 音频、视频和媒体
site-fp-audio-noise-label = 音频噪声
site-fp-audio-noise-note = 为网站分析或离线渲染的音频添加听不出的变化。音频工具测得的电平可能略微偏低。
site-fp-voices-label = 仅系统默认语音
site-fp-voices-note = 朗读功能使用您系统中与您的语言对应的自带语音。不提供您添加的语音或其他语言的语音。
site-fp-vstats-label = 视频帧统计
site-fp-vstats-note = 隐藏丢帧数。流媒体网站选择画质时可能不够准确。
site-fp-merr-label = 媒体错误文本
site-fp-merr-note = 媒体错误只给出通用信息。播放器显示的错误可能不够有用。
site-fp-captions-label = 字幕加载
site-fp-captions-note = 字幕文件像其他页面内容一样加载。部分播放器的字幕可能不显示。
site-fp-devices-label = 授权前设备列表恒定
site-fp-devices-note = 在您允许某类设备之前，网站只能看到一个摄像头和一个麦克风。只有在您允许之后，设备选择器才会显示该类设备的完整列表。
site-fp-hwdec-label = 统一的硬件解码和 DRM
site-fp-hwdec-note = 报告标准的视频解码能力，并隐藏硬件 DRM。流媒体服务可能会选择较低的画质或分辨率。

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = 语言和地区
site-fp-all-languages-label = 告诉网站您的所有语言
site-fp-all-languages-note = 让网站可以提供您的其他语言，但也让您更容易被跟踪。关闭时，网站只能看到您的首选语言。
site-fp-tz-label = 伪装时区
site-fp-tz-note = 将您的时区报告为 UTC。日历和预订网站可能会显示错误的时间。

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = 硬件和设备
site-fp-real-cores-label = 报告真实的 CPU 核心数
site-fp-real-cores-note = 大型 Web 应用可能运行得更快，但您也更容易被跟踪。关闭时，每个网站看到的数量各不相同，介于您核心数的一半与全部之间。
site-fp-touch-label = 合并触控点数
site-fp-touch-note = 只报告是否支持触控。暂无已知问题。
site-fp-radius-label = 触控半径和压力归零
site-fp-radius-note = 隐藏手指大小和按压力度。绘图应用将得不到触控压力。
site-fp-pdf-label = PDF 查看器标志
site-fp-pdf-note = 网站始终看到有内置 PDF 查看器。暂无已知问题。
site-fp-gp-id-label = 通用手柄 ID
site-fp-gp-id-note = 标准手柄报告通用名称。游戏可能不会显示您手柄的名称。
site-fp-perm-states-label = 权限状态
site-fp-perm-states-note = 您对所有网站都阻止的权限会显示为尚未询问。网站可能会请求您已全局阻止的权限。
site-fp-gp-block-label = 阻止手柄
site-fp-gp-block-note = 网站无法使用手柄。网页游戏将检测不到您的手柄。
site-fp-pen-label = 统一手写笔压力和倾斜角度
site-fp-pen-note = 手写笔报告固定的压力和倾斜角度。绘图应用将得不到笔的压力。
site-fp-kb-label = 伪装键盘布局
site-fp-kb-note = 报告标准键盘布局。游戏和快捷键可能会显示错误的按键。

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = 计时
site-fp-timers-label = 降低计时器精度
site-fp-timers-note = 让计时器的取整更粗。动画、游戏和基准测试可能会卡顿。
site-fp-fps-label = 60 Hz 帧率上限
site-fp-fps-note = 将动画限制在每秒 60 帧。高刷新率屏幕看起来会不那么流畅。

## The fingerprinting settings in the group "Network"

site-fp-group-network = 网络
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC（浏览器中的通话）
site-fp-webrtc-on-label = 允许通话
site-fp-webrtc-on-note = 通话和视频聊天可正常使用。网站看不到您的本地网络地址。
site-fp-webrtc-proxy-label = 仅通过您的代理
site-fp-webrtc-proxy-note = 通话只通过您的代理连接，并且仅当服务提供了可通过代理访问的中继时才能连接。没有代理时，通话无法连接。
site-fp-webrtc-off-label = 阻止
site-fp-webrtc-off-note = 网站无法使用 WebRTC。浏览器中的通话和视频聊天将无法使用。
site-fp-rtc-proxy-label = WebRTC 永不绕过代理
site-fp-rtc-proxy-note = 通话也经过您的代理。使用代理时，通话连接可能较慢。
site-fp-partition-label = 代理连接分区
site-fp-partition-note = 每个网站使用各自的代理连接。页面加载可能略慢。
site-fp-prefetch-label = 关闭预取
site-fp-prefetch-note = { -brand-short-name } 不会在您点击之前加载链接。页面打开可能会稍慢一点。
site-fp-encrypted-dns-label = 加密 DNS
site-fp-encrypted-dns-note = { -brand-short-name } 通过加密的解析器查询网站。路由器上的过滤功能会失效，家庭或工作网络中的名称也无法解析，除非您将名称添加到“安全 DNS”›“内部名称”。

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = 隐私信号
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = 告诉网站不要出售或共享您的数据。某些地区的法律要求网站遵从此请求。
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = 请求网站不要跟踪您。没有任何规定要求网站遵从此请求，实际遵从的网站也很少。

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = 兼容性
site-fp-moz-compat-label = Mozilla 的兼容性修复
site-fp-moz-compat-note = 按照 Mozilla 发布的列表，削弱在 Google 和 Bing 网站上的保护。这可能会改善这些网站的功能，但这些网站也更容易识别出您的设备。

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = 此网站读取的 Canvas 和 WebGL 图像不含噪点。
site-fp-exception-fonts-label = 已安装的字体
site-fp-exception-fonts-note = 此网站可以看到您安装的字体。
site-fp-exception-voices-label = 所有语音
site-fp-exception-voices-note = 此网站可以用您系统上的每种语音朗读。
site-fp-exception-languages-label = 您的所有语言
site-fp-exception-languages-note = 此网站可以看到您设置的每种语言。
site-fp-exception-gpu-timing-label = WebGPU 时间戳查询
site-fp-exception-gpu-timing-note = 此网站可以精确地为 GPU 工作计时。
site-fp-exception-audio-label = 标准音频硬件
site-fp-exception-audio-note = 此网站看到的是标准的采样率、输出延迟和声道数。
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = 数字指纹跟踪例外仅适用于有域名的网站，对这样的地址无效。
