# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = 欢迎使用 { -brand-short-name }
first-run-back = 返回
first-run-later = 跳过设置
first-run-quit = 退出 { -brand-short-name }
first-run-continue = 继续
first-run-start-browsing = 开始浏览
first-run-try-again = 重试
first-run-cancel = 取消
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = 设置进度
# "Continue" is the label of first-run-continue.
first-run-step-failed = 出了点问题。请点击“继续”重试。

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = 语言
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = 下载进度
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } 无法下载 { $language }。

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = 欢迎使用 { -brand-short-name }
first-run-intro-welcome-body = 先来快速了解一下 { -brand-short-name } 的用法。
first-run-intro-workspaces-heading = 标签页都放在 Workspace 里
first-run-intro-workspaces-body = 手头在忙的每件事，都可以用一个 Workspace 来存放相关的标签页和群组。用标签页上方的切换器在 Workspace 之间切换。用 Split 并排显示标签页。
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = 按 { $keys } 打开 Launcher
first-run-intro-launcher-body = 输入文字即可搜索网络、跳转到任何 Workspace 中打开的标签页，或运行命令。用 @ 快捷方式可以搜索特定网站。
first-run-intro-data-heading = 您的数据始终属于您
first-run-intro-data-body = { -brand-short-name } 会拦截各家公司跟踪您的手段。您的标签页通过您自己掌控的存储空间同步，{ -brand-short-name } 不收集任何个人数据。此设备上的 AI 助手只有在您愿意时才能使用 { -brand-short-name }，否则 AI 可以完全关闭。
first-run-intro-next = 下一步
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = 开始设置
first-run-intro-skip = 跳过

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = 新标签页
first-run-scene-work-name = 工作
first-run-scene-work-tab-roadmap = 第三季度路线图
first-run-scene-work-tab-inbox = 收件箱
# Two tabs shown side by side.
first-run-scene-work-split-review = 设计评审
first-run-scene-work-split-spec = 方案草稿
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = 发布
first-run-scene-work-group-tab-press = 媒体资料
first-run-scene-work-group-tab-status = 状态页
first-run-scene-home-name = 生活
first-run-scene-home-tab-groceries = 买菜清单
first-run-scene-home-tab-bill = 电费账单
first-run-scene-home-tab-recipes = 家常菜谱
first-run-scene-home-group-name = 阳台种菜
first-run-scene-home-group-tab-seeds = 种子订单
first-run-scene-home-group-tab-tomato = 番茄养护
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = 里斯本之旅
first-run-scene-trip-tab-flights = 机票
first-run-scene-trip-tab-apartment = 阿尔法玛公寓
first-run-scene-trip-tab-tram = 28 路电车时刻表
first-run-scene-trip-group-name = 美食
first-run-scene-trip-group-tab-pasteis = 贝伦蛋挞店
first-run-scene-trip-group-tab-market = Time Out 市场

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = 里斯本
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = 里斯
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = 里斯本阿尔法玛公寓
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = 28 路电车 · 里斯本电车
first-run-scene-launcher-suggestion-weather = 里斯本 5 月天气
first-run-scene-launcher-suggestion-train = 里斯本到波尔图火车
# What the picture types to search a map site.
first-run-scene-launcher-site-query = 阿尔法玛

## The first step's question

first-run-question-heading = 这是您第一次使用 { -brand-short-name } 吗？
first-run-question-new = 我是第一次用 { -brand-short-name }
first-run-question-new-detail = 在此设备上设置 { -brand-short-name }。
first-run-question-join = 我在其他设备上使用 { -brand-short-name }
first-run-question-join-detail = 将您的 Workspace 带到此设备。

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = 选择另一台设备同步到的文件夹
first-run-join-folder-body = { -brand-short-name } 会在该文件夹中查找您的 Workspace。
first-run-choose-folder = 选择文件夹…
first-run-connect-smb = 连接到 SMB 服务器…
first-run-connect-webdav = 连接到 WebDAV 服务器…
first-run-connect-cloud = 连接到 { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = 正在设置通过 { $where } 同步…
first-run-connecting = 正在连接 { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = 已连接到 { $where }
first-run-folder-chosen = 已选择文件夹
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = 更改
first-run-choose-another = 选择其他文件夹
first-run-send-report = 发送报告…
first-run-start-new-instead = 改为全新开始
first-run-start-syncing-here = 从这里开始同步
first-run-folder-empty = 没有其他设备同步到此文件夹。
first-run-folder-empty-icloud = 没有其他设备同步到此文件夹。如果您刚在此设备上设置了 iCloud Drive，您的文件可能仍在下载。

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = 连接到 WebDAV 服务器
first-run-nextcloud-heading = 连接到 Nextcloud
first-run-smb-heading = 连接到 SMB 服务器
first-run-smb-host = 服务器地址
# The name of a shared folder on the server.
first-run-smb-share = 共享
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = 共享文件夹
first-run-smb-user = 用户名
first-run-smb-password = 密码
first-run-smb-connect = 连接
first-run-smb-choose = 选择 { $host } 上的文件夹
first-run-smb-not-kept = { -brand-short-name } 无法保存密码，因此没有使用此文件夹。

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = 选择 { $name } 文件夹
# Goes up to the folder that holds the one shown.
first-run-cloud-up = 返回
first-run-cloud-new-folder = 新建文件夹…
first-run-cloud-folder-name = 文件夹名称
first-run-cloud-create = 创建
first-run-cloud-use = 使用此文件夹
first-run-cloud-loading = 正在加载…
first-run-cloud-creating = 正在创建“{ $name }”…
first-run-cloud-setting-up = 正在设置您的 { $name }…
first-run-cloud-empty = 没有文件夹
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = 尚无文件夹。{ -brand-short-name } 只能看到自己在您的 Google Drive 中创建的文件夹。
first-run-cloud-sign-in-failed = { -brand-short-name } 无法登录 { $name }。
first-run-cloud-not-kept = { -brand-short-name } 无法保存 { $name } 的登录凭据，因此没有使用此文件夹。

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = 输入另一台设备上的代码
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = 在您的另一台设备上，前往“设置”›“同步与设备”›“您的设备”，然后选择“添加设备…”以显示代码。
first-run-code-label = 代码
first-run-code-wrong = 代码无效。请核对另一台设备上的代码，然后重新输入。
first-run-waiting-for-service = 正在等待 { $service } 从您的另一台设备同步…
first-run-waiting = 正在等待您的另一台设备…
first-run-waiting-note-service = 这可能需要几分钟。您的另一台设备也必须保存到 { $folder }。
first-run-waiting-note = 您的另一台设备也必须保存到 { $folder }。
first-run-use-backup = 从备份恢复
first-run-join-backup-heading = 输入您的备份密钥
first-run-join-backup-body = 您设置同步时，{ -brand-short-name } 向您显示过这个密钥。请在您的密码管理器中，或在您保存的文件或打印件中查找。
first-run-backup-label = 备份密钥
first-run-adopting = 正在打开您的标签页和设置…
first-run-joined = 您的标签页和设置已就绪。

## What is wrong with the folder, when joining fails

first-run-problem-gone = 文件夹已不存在。如果文件夹位于网络驱动器或 USB 驱动器上，请重新连接驱动器。
first-run-problem-denied = { -brand-short-name } 没有更改此文件夹中文件的权限。
first-run-problem-offline = { -brand-short-name } 无法读取此文件夹。如果文件夹位于网络驱动器上，请检查网络是否已连接。
first-run-problem-too-large = { -brand-short-name } 无法打开此文件夹中的某个文件，因为文件太大。
first-run-problem-bug = { -brand-short-name } 无法打开您的标签页和设置。这是 { -brand-short-name } 的问题。请发送报告，以便我们修复。

## Importing from another browser

first-run-import-heading = 从其他浏览器带来您的资料
first-run-import-body = 您打开的标签页会进入 Workspace。每个配置文件或 Space 会变成一个 { -brand-short-name } Workspace。您的书签会进入 { -brand-short-name } 的收藏夹菜单。
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = 您的 Arc 卡片也会一并带来，连同您在 Arc 的年头。设置完成后即可看到卡片。

## The first Workspace

first-run-workspace-heading = 为您的第一个 Workspace 命名
first-run-workspace-body = 手头在忙的每件事，都可以用一个 Workspace 来存放相关的标签页和群组。
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = 默认 Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = 表情符号

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = 选择搜索引擎
first-run-search-join-body = 您的另一台设备使用 { $engine }，因此 { -brand-short-name } 在这里也默认选择了 { $engine }。
first-run-search-detail-ddg = 不跟踪您。广告只与您搜索的内容相关。
first-run-search-detail-startpage = Google 的搜索结果，但 Google 不会跟踪您。
first-run-search-detail-brave = Brave 自己的搜索结果。不会为您建立画像。
first-run-search-detail-kagi = 付费，无广告。您可以调高或调低网站的排名。
first-run-search-detail-google = 搜索结果最多。会跟踪您以投放广告。
first-run-search-detail-bing = Microsoft 的搜索引擎。会跟踪您以投放广告。
first-run-search-detail-ecosia = 用利润种树。
first-run-search-detail-qwant = 总部位于欧洲。不保留您的搜索历史。
first-run-search-detail-perplexity = AI 回答，附来源链接。
first-run-search-detail-wikipedia = 只搜索 Wikipedia。
first-run-search-kagi = Kagi 需要账户。
first-run-search-kagi-sign-in = 登录 Kagi
first-run-search-kagi-open = 已打开一个新窗口。请在新窗口中登录 Kagi。
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = 再次打开
first-run-search-kagi-signed-in = 已登录 Kagi。
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = 登录或注册 Kagi。完成后此窗口会自动关闭。

## How much to block

first-run-privacy-heading = { -brand-short-name } 应该拦截多少内容？
first-run-privacy-off = 不拦截
first-run-privacy-off-detail = 网站请求的每个广告和跟踪器都会加载。
first-run-privacy-balanced = 均衡拦截
first-run-privacy-balanced-detail = 拦截广告和跟踪器。大多数网站可正常使用。
first-run-privacy-strict = 严格拦截
first-run-privacy-strict-detail = 还会拦截 Cookie 弹窗、社交媒体按钮和链接中的跟踪器。部分网站可能无法正常使用。
first-run-privacy-always-on = 无论您选择哪一项，{ -brand-short-name } 仍会就诈骗网站和恶意软件网站向您发出警告。

## The password manager

first-run-password-manager-heading = 您使用哪个密码管理器？
first-run-password-manager-body = { -brand-short-name } 不保存您的密码。请选择您的密码管理器，{ -brand-short-name } 会为您安装对应的扩展。
# The last choice, after the password managers' names.
first-run-password-manager-none = 以上都不是
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = 不安装密码扩展。您以后可以在“设置”›“密码”›“密码管理器”中选择。

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = 还有几项
first-run-more-body = 这些选择以后都可以在“设置”中更改。
first-run-more-on = 开启
first-run-more-off = 关闭
first-run-more-panel-side-title = Workspace 面板
first-run-more-panel-side-text = 选择 Workspace 面板位于窗口的哪一侧。
first-run-more-panel-side-left = 左侧
first-run-more-panel-side-right = 右侧
first-run-more-toolbar-title = 地址栏
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = 选择地址栏的位置。Zero-G 会让地址栏浮在页面上方，并隐藏 Workspace 面板。
# The address bar goes above the page.
first-run-more-toolbar-above = 顶部
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = 面板
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI 助手
first-run-more-agents-text = 允许此设备上的 AI 助手使用 { -brand-short-name }。每个助手仍需先经您批准。
# A checkbox under the AI assistants setting.
first-run-more-tools = 允许网站向 AI 助手提供工具
first-run-more-tools-detail = 网站可以向智能体提供工具，例如搜索商店或比较商品。每个网站都需先经您批准。
first-run-more-default-browser-title = 默认浏览器
first-run-more-default-browser-text = 将 { -brand-short-name } 设为您的默认浏览器。
first-run-more-default-browser-yes = 是
first-run-more-default-browser-no = 否
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = 直接与您的其他设备同步 Workspace，因此在同一网络或 Tailscale 这样的私有网络中，更改几秒钟内就能到达。

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = 欢迎，{ $title }。
first-run-welcome-card = 欢迎使用 { -brand-short-name }！这是您的 { -brand-short-name } 卡片，是您加入 { -brand-short-name } 的一份小小纪念。希望您喜欢自己的 { -brand-short-name } 卡片。如果有任何意见，请向我们反馈。
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = 欢迎使用 { -brand-short-name }！这是您的 { -brand-short-name } 卡片，是您加入 { -brand-short-name } 的一份小小纪念。您曾是 Arc 用户，所以我们把您 Arc 卡片上的信息也带了过来。希望您喜欢自己的 { -brand-short-name } 卡片。如果有任何意见，请向我们反馈。
first-run-welcome-sync-new = 您的标签页目前只保存在此设备上。
first-run-welcome-sync-join = 您的 Workspace 通过您选择的文件夹与另一台设备同步。
first-run-welcome-sync-here = 您的 Workspace 通过您选择的文件夹同步。
first-run-welcome-set-up-sync = 设置同步
first-run-welcome-importing = { -brand-short-name } 正在从 { $browser } 带来您的资料。
first-run-welcome-imported = { -brand-short-name } 已从 { $browsers } 带来您的资料。

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = 选择您的设备共用的文件夹

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } 卡片
first-run-card-saved = 已保存到您的下载文件夹，文件名为 { $file }。
first-run-card-save-failed = 无法保存图像。
# The dialog's title.
first-run-card-dialog-title = 您的 { -brand-short-name } 卡片
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = 开始使用 Arc
first-run-card-fact-sval = 开始使用 { -brand-short-name }
first-run-card-fact-next = 下一颗星
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = 打开的标签页
first-run-card-stat-favorites = 收藏
first-run-card-stat-pins = 固定项
first-run-card-stat-devices = 同步过的设备
first-run-card-stat-rules = “我的过滤规则”中的规则
first-run-card-stat-blocked = 此设备上已拦截的跟踪器和广告
# The button that saves the card's picture.
first-run-card-save = 保存图像
first-run-card-done = 完成

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } 未接受您输入的用户名和密码。
first-run-remote-cloud-sign-in = { $name } 未接受 { -brand-short-name } 的登录。
first-run-remote-smb-denied-folder = { $host } 接受了用户名和密码，但该账户无权访问您选择的文件夹。
first-run-remote-smb-denied-share = { $host } 接受了用户名和密码，但该账户无权访问您输入的共享。
first-run-remote-cloud-denied = 您的 { $name } 不允许 { -brand-short-name } 打开您选择的文件夹。
first-run-remote-smb-gone-folder = { -brand-short-name } 在 { $host } 上找不到您选择的文件夹。
first-run-remote-smb-gone-share = { -brand-short-name } 在 { $host } 上找不到您输入的共享。
first-run-remote-cloud-gone-folder = { -brand-short-name } 在您的 { $name } 中找不到您选择的文件夹。
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } 在您的 { $name } 中找不到任何存储空间。请在浏览器标签页中打开 { $name } 设置好存储空间，然后重试。
first-run-remote-cloud-refused = { -brand-short-name } 无法打开您的 { $name }，因为 { $name } 返回了错误：{ $code }。
first-run-remote-cloud-unreadable = { -brand-short-name } 无法打开您的 { $name }，因为 { -brand-short-name } 无法读取 { $name } 返回的内容。
first-run-remote-cloud-setting-up = { $name } 仍在设置您的存储空间。请过几分钟再试。
first-run-remote-smb-unreachable = { -brand-short-name } 无法连接 { $host }。请检查服务器地址，并确保此设备与服务器在同一网络中。
first-run-remote-cloud-unreachable = { -brand-short-name } 无法连接 { $name }。请检查您的互联网连接。
first-run-remote-webdav-sign-in = { $host } 未接受您输入的用户名和密码。
first-run-remote-webdav-denied = { $name } 不允许 { -brand-short-name } 打开此文件夹。
first-run-remote-webdav-gone = { -brand-short-name } 在 { $host } 上找不到 WebDAV 文件夹。请检查服务器地址。
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } 在 { $name } 上找不到文件夹“{ $folder }”。
first-run-remote-webdav-not-webdav = { $host } 在您输入的地址上不提供 WebDAV。请检查服务器地址。
first-run-remote-webdav-certificate = 此设备不信任 { $host } 使用的证书。
first-run-remote-webdav-refused = { -brand-short-name } 无法打开此文件夹，因为 { $name } 返回了错误：{ $code }。
first-run-remote-webdav-unreachable = { -brand-short-name } 无法通过 HTTPS 连接 { $host }。请检查服务器地址和您的网络连接。
first-run-remote-nextcloud-gone = { -brand-short-name } 在 { $name } 上找不到您的文件。
first-run-remote-nextcloud-not-webdav = { -brand-short-name } 无法打开 Nextcloud 上的文件夹。
first-run-remote-nextcloud-missing = { -brand-short-name } 在 { $host } 上找不到 Nextcloud。请检查服务器地址。
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } 无法登录 Nextcloud。
first-run-remote-make-refused = { -brand-short-name } 无法创建文件夹，因为 { $name } 返回了错误：{ $code }。
first-run-remote-make-not-made = { $name } 无法用这个名称创建文件夹。请换一个名称重试。
first-run-remote-make-denied = { $name } 不允许 { -brand-short-name } 创建文件夹。
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = 如果 macOS 询问是否允许 { -brand-short-name } 使用“{ $label }”，请选择“始终允许”。
