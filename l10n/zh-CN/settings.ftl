# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = 设置
# The name of the list of categories, said by a screen reader.
settings-page-nav = 设置
# The search field's name and the words in it while it is empty.
settings-page-search = 在设置中查找
# The name of the button that opens the user's Sval Card.
settings-page-card = 您的 { -brand-short-name } 卡片
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = 没有匹配的设置
settings-page-no-results-body = 请检查拼写，或换一个词试试。

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = 高级

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = 取消
# Adds the item typed into a row that adds to a list.
settings-ui-add = 添加
# Beside a line that says what just changed.
settings-ui-undo = 撤销
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } / { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = 返回“{ $category }”

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = 常规
settings-pane-appearance = 外观
settings-pane-tabs = 标签页
settings-pane-links = 链接
settings-pane-search = 搜索与 Launcher
settings-pane-downloads = 下载
settings-pane-privacy = 隐私与保护
settings-pane-browsing-data = 历史记录与数据
settings-pane-passwords = 密码
settings-pane-sites = 网站
settings-pane-extensions = 扩展
settings-pane-agents = 智能体
settings-pane-devices = 同步与设备
settings-pane-keyboard = 键盘快捷键
settings-pane-about = 关于 { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = 历史记录

## Headings over a group of a category's sections

settings-heading-accessibility = 无障碍
settings-heading-blocking = 拦截与跟踪
settings-heading-connections = 连接
settings-heading-warnings = 警告

## General: Default browser

settings-default-is = { -brand-short-name } 是您的默认浏览器。
settings-default-is-not = { -brand-short-name } 不是您的默认浏览器。
settings-default-keywords = 默认浏览器 检查 default browser check
settings-default-check-label = { -brand-short-name } 启动时检查
settings-default-check-description = 如果其他浏览器成了默认浏览器，{ -brand-short-name } 会询问是否换回来。

## General: New tabs

settings-new-tabs-label = 新标签页
settings-new-tabs-description = 没有标签页的 Workspace 也会以一个新标签页开始。
settings-new-tabs-keywords = 主页 首页 新标签页 新窗口 空白 地址 home page homepage new tab new window blank address
settings-new-tabs-open-with = 新标签页打开时显示
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } 主页
settings-new-tabs-blank = 空白页
settings-new-tabs-custom = 您选择的页面
settings-new-tabs-address = 页面的地址
settings-new-tabs-favorites = 在 { -brand-short-name } 主页上显示固定项

## General: Confirmations

settings-confirmations-label = 确认
settings-confirmations-keywords = 退出 警告 确认 询问 标签页 quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = 用 { $key } 退出前询问
settings-confirmations-many-tabs = 一次打开多个标签页前询问

## General: Sval's language, Website language and Spelling

settings-language-label = { -brand-short-name } 的语言
settings-language-description = { -brand-short-name } 的菜单、消息和通知所用的语言。
settings-language-preferred = 语言
settings-language-keywords = 语言 区域 翻译 language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } 正在下载 { $language }（{ NUMBER($share, style: "percent") }）。
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } 无法下载 { $language }。
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } 无法加载其他语言。
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = 重试
settings-website-language-label = 网站语言
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = 提供多种语言的网站会使用此列表中的第一种语言。要让网站可以退而使用其他语言，请在“隐私与保护”›“数字指纹跟踪”中开启“告诉网站您的所有语言”。
settings-website-language-keywords = 语言 区域 网站 页面 language locale websites pages
settings-website-language-order = 语言（按顺序）
settings-website-language-add = 添加语言
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = 添加语言
settings-website-language-add-placeholder = 搜索语言
settings-website-language-add-none = 没有匹配的语言。
settings-spelling-label = 拼写
settings-spelling-keywords = 拼写 检查 字典 词典 spell check dictionary dictionaries
settings-spelling-installed = 已安装的字典
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = { -brand-short-name } 自带
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = 移除 { $name }
settings-spelling-more = 获取更多字典

## General: Media

settings-media-pip-label = 在视频上显示画中画按钮
settings-media-pip-description = 画中画会在一个小窗口中播放视频，小窗口始终位于其他窗口之上。
settings-media-pip-switching = 切换标签页时，将正在播放的视频移到画中画
settings-media-drm-label = 播放受版权保护的视频（DRM）
settings-media-drm-description = Netflix 等流媒体服务需要 DRM 才能播放视频。开启 DRM 后，{ -brand-short-name } 会下载 Google 的 Widevine 软件。
settings-media-keys-label = 用媒体键控制正在播放的内容
settings-media-keys-description = 键盘或耳机上的播放、暂停和切歌键在 { -brand-short-name } 中可用，即使您正在使用其他应用。

## Appearance: Theme

settings-theme-label = 主题
settings-theme-description = 为 { -brand-short-name } 和有深色版本的网站选择浅色或深色。
settings-theme-follow-system = 跟随系统
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = 使用 Omarchy 的主题颜色
settings-theme-omarchy-description = { -brand-short-name } 的窗口以您的 Omarchy 主题背景为起点，渐变到每个 Workspace 的颜色。
settings-theme-transparency-label = 显示 Workspace 透明效果
settings-theme-transparency-description = 关闭此设置后，{ -brand-short-name } 的窗口、菜单和对话框在此设备上将不再透明，这样 { -brand-short-name } 占用的图形芯片资源更少。
settings-theme-manage = 管理主题

## Appearance: Accessibility

settings-text-size-label = 文字大小
settings-text-size-description = 选择 { -brand-short-name } 的窗口、菜单和对话框中文字的大小。网站的大小保持不变。
settings-text-size-keywords = 更大 放大 字体 字号 无障碍 bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = 缩放
settings-zoom-description = 网站以此大小打开。
settings-zoom-default = 默认缩放
settings-fonts-label = 字体
settings-fonts-description = 网站没有指定字体时，使用此字体和字号。
settings-fonts-font = 字体
settings-fonts-size = 字号
settings-fonts-more = 更多字体设置
settings-colors-label = 颜色和链接
settings-colors-description = 为了让对比度更稳定，{ -brand-short-name } 可以用您选择的颜色显示每个网站。
settings-colors-replace = 用您的颜色替换网站的颜色
settings-colors-replace-auto = 仅当您的系统要求增强对比度时
settings-colors-replace-never = 永不
settings-colors-replace-always = 始终
settings-colors-choose = 选择颜色…
settings-scrolling-label = 滚动
settings-scrolling-keywords = 平滑滚动 自动滚屏 smooth scrolling autoscroll
settings-scrolling-autoscroll-label = 使用自动滚屏
settings-scrolling-autoscroll-description = 在页面上点击鼠标中键，然后移动指针即可滚动。
settings-keyboard-nav-label = 网页中的键盘操作
settings-keyboard-nav-keywords = tab 键 焦点 光标 方向键 查找 tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = 用文本光标在页面中移动
settings-keyboard-nav-caret-description = 方向键会在页面文字中移动光标，就像在文档中一样。
settings-keyboard-nav-find-typing = 一开始输入就在页面中查找文字

## Search and Launcher

settings-search-before-label = 输入之前
settings-search-before-description = 选择在您输入之前，Launcher 除最近的标签页外还列出什么。
settings-search-before-keywords = 地址栏 launcher 空 常用网站 最近 address bar empty frequent sites recent
settings-search-before-frequent = 常用网站
settings-search-before-recent = 最近的搜索
settings-search-engines-label = 搜索引擎
settings-search-engines-description = 要用其他引擎搜索，请先在 Launcher 中输入该引擎的关键词，再输入搜索内容。
settings-search-engines-keywords = 默认搜索引擎 快捷方式 关键词 default search engine shortcuts keywords
settings-search-engines-default = 默认搜索引擎

## Downloads

settings-downloads-folder-label = 保存下载
settings-downloads-folder-description = { -brand-short-name } 会将下载的文件保存在此文件夹中。
settings-downloads-always-ask = 每次都询问文件保存位置
settings-file-types-label = 文件和应用
settings-file-types-description = 选择 { -brand-short-name } 如何处理每种文件，以及会打开其他应用的链接（例如电子邮件链接）。
settings-file-types-other = 对于其他各种文件
settings-file-types-other-save = 保存文件
settings-file-types-other-ask = 询问是打开还是保存文件

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = 安全连接
settings-https-description = 安全连接可以防止您网络上的其他人读取或更改页面。在网站以非安全连接加载之前先询问，这叫作 HTTPS-Only 模式。
settings-https-ask = 加载没有安全连接的网站前询问
settings-https-ask-every-window = 在每个窗口中
settings-https-ask-private = 仅在隐私窗口中
settings-https-ask-never = 永不
settings-https-ask-never-description = { -brand-short-name } 仍会对部分网站使用安全连接。
settings-https-exceptions = 允许不使用安全连接加载的网站
settings-dangerous-label = 危险网站和下载
settings-dangerous-description = { -brand-short-name } 会对照已知诈骗和有害软件的列表检查网站和下载。
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = 只要关闭其中任何一项，您受到的针对诈骗、有害网站和危险下载的保护就会减少。
settings-dangerous-sites = 拦截危险网站和诈骗网站
settings-dangerous-downloads = 拦截危险的下载
settings-dangerous-uncommon = 对流氓软件和不常见的软件发出警告

## History and data: History

settings-history-label = 历史记录
settings-history-description = 选择您关闭 { -brand-short-name } 后，{ -brand-short-name } 记住哪些内容。
settings-history-remember = 记住历史记录
settings-history-custom = 只记住您选择的内容
settings-history-never = 永不记住历史记录
settings-history-never-description = { -brand-short-name } 不再保存您访问的页面、您的下载，以及您在搜索框和表单中输入的内容。已保存的历史记录会保留到您清除为止。
settings-history-choices-label = { -brand-short-name } 记住的内容
settings-history-choices-description = 选择 { -brand-short-name } 是否保存您的浏览、下载、搜索和表单历史。

## Privacy and protection: Advanced

settings-certificates-label = 证书
settings-certificates-description = 证书用于证明安全连接到达的是真正的网站。
settings-certificates-third-party-label = 信任此设备上安装的根证书
settings-certificates-third-party-description = 安全软件和工作单位会安装自己的证书来检查安全连接。
settings-proxy-label = 代理
settings-proxy-description = 代理位于 { -brand-short-name } 和互联网之间，例如您工作单位运行的代理。

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = 安装更新
settings-help-label = 帮助
settings-help-docs = { -brand-short-name } 的文档
settings-help-privacy = 隐私政策
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = Reddit 上的 r/Sval
settings-help-bluesky = Bluesky 上的 { -brand-short-name }
settings-import-export-label = 导入和导出
settings-import-export-description = 从其他浏览器带来您的标签页、收藏夹和历史记录，或将这些内容带到其他浏览器。

## General: Battery and performance

settings-battery-label = 电池和性能
settings-battery-keywords = 省电模式 电池 电源 节能 接通电源 性能 硬件加速 battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = 开启省电模式
settings-battery-saver-description = 省电模式可以延长电池续航。省电模式开启时，{ -brand-short-name } 在高刷新率屏幕上会绘制更少的帧、减慢后台标签页，并在您离开某个 Workspace 30 分钟后让该 Workspace 休眠。
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = 此设备使用电池供电时
settings-battery-saver-always = 始终
settings-battery-saver-never = 永不
settings-battery-acceleration-label = 使用硬件加速
settings-battery-acceleration-description = { -brand-short-name } 使用此设备的图形芯片绘制页面和视频。如果页面显示异常或视频卡顿，请关闭硬件加速并重启 { -brand-short-name }。

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = 省电模式已开启
settings-battery-notice-body = { -brand-short-name } 在高刷新率屏幕上会绘制更少的帧、减慢后台标签页，并在您离开某个 Workspace 30 分钟后让该 Workspace 休眠。
settings-battery-notice-settings = 省电模式设置
settings-battery-notice-off = 暂时关闭

## Appearance: Workspace panel

settings-panel-label = Workspace 面板
settings-panel-description = Workspace 面板是存放您的标签页和群组的地方。
settings-panel-keywords = 面板 侧边 左 右 边缘 固定项 行 panel side left right edge pins rows lines
settings-panel-side-label = 位于窗口的哪一侧
settings-panel-side-left = 左侧
settings-panel-side-right = 右侧
settings-panel-side-failed = 无法移动 Workspace 面板。
settings-panel-reveal-label = 在窗口边缘显示隐藏的 Workspace 面板
settings-panel-reveal-description = 将指针停在窗口边缘，即可让 Workspace 面板重新出现。
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Workspace 面板隐藏时，将指针停在边缘也是用鼠标使用工具栏的方法。
settings-panel-pins-rows = 固定项显示的行数

## Appearance: Workspace switcher

settings-switcher-label = Workspace 切换器
settings-switcher-description = 切换器位于 Workspace 面板顶部，用于从一个 Workspace 切换到另一个。
settings-switcher-keywords = 切换器 横条 菜单 名称 滚动 workspace 工作区 switcher strip menu names scroll workspaces
settings-switcher-show-as = Workspace 的显示方式
settings-switcher-menu = 菜单
settings-switcher-menu-description = 一个按钮，显示您所在 Workspace 的名称，点击可打开 Workspace 列表。
settings-switcher-strip = 横条
settings-switcher-strip-description = 将您的所有 Workspace 排成一行。
settings-switcher-names-label = 横条中的 Workspace 名称
settings-switcher-names-all = 每个 Workspace
settings-switcher-names-current = 仅当前 Workspace
settings-switcher-names-none = 无
settings-switcher-names-none-description = 将指针指向 Workspace 的图标，即可看到该 Workspace 的名称。
settings-switcher-name-place-label = Workspace 名称的位置
settings-switcher-name-place-below = 图标下方
settings-switcher-name-place-beside = 图标旁边
settings-switcher-wheel-label = 用鼠标或触控板在横条上滚动时
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = 滑动横条
settings-switcher-wheel-switch = 切换 Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = 地址栏和工具栏
settings-toolbar-keywords = 地址 工具栏 zero-g 浮动 全屏 address toolbar floating full screen
settings-toolbar-place-label = 地址栏和工具栏的位置
settings-toolbar-place-above = 窗口顶部
settings-toolbar-place-above-description = 地址栏和工具栏按钮在窗口顶部排成一行。
settings-toolbar-place-panel = Workspace 面板中
settings-toolbar-place-panel-description = 地址栏和工具栏按钮位于 Workspace 面板顶部，页面占满窗口的整个高度。
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Workspace 面板会隐藏，地址栏和网站控制按钮浮在页面顶部的一条玻璃栏中。
settings-toolbar-fullscreen-autohide = 全屏时隐藏工具栏

## Appearance: Addresses in the address bar

settings-address-display-label = 地址栏中的地址
settings-address-display-keywords = 地址 网址 域名 路径 完整 搜索词 address url domain path full search terms
settings-address-display-how-much = 页面地址显示多少
settings-address-display-domain = 网站名称
settings-address-display-path = 网站和路径
settings-address-display-full = 完整地址
settings-address-display-search-terms = 在搜索结果页上，显示您的搜索词而不是地址

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = 地址栏按钮
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = 选择在每个网站上都显示在地址栏中的按钮。您也可以从“网站设置”菜单固定按钮。
settings-address-pins-keywords = 固定 工具栏 按钮 javascript snip 移除 markup colorshift 干净地址 pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = 为您所在的网站开启或关闭 JavaScript，然后重新加载标签页。
settings-address-pin-remove = 从此网站移除
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = 每次访问时都移除网站的某个部分，并作为规则保存在“我的过滤规则”中。
settings-address-pin-snip = Snip
settings-address-pin-snip-description = 移除当前页面的某个部分，重新加载后恢复。
settings-address-pin-markup = Markup
settings-address-pin-markup-description = 为页面添加待办、批注和高亮，并分享给他人。
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = 更改您所在网站在您这里的外观。
settings-address-pin-clean-address = 复制干净地址
settings-address-pin-clean-address-description = 复制页面的地址，不含网站添加到链接中的跟踪代码。

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = macOS 中的“降低透明度”设置已开启。
settings-transparency-system-windows = Windows 中的“透明效果”设置已关闭。
settings-transparency-system-linux = 您桌面的高对比度设置已开启。
settings-transparency-unsupported-windows = 透明效果需要 Windows 11 版本 22H2 或更高版本。
settings-transparency-unsupported-linux = 透明效果在您的 Linux 桌面上无法使用。
# settings-theme-transparency-label is off.
settings-transparency-off = 透明效果已在此设备上关闭。

## Tabs: Idle tabs

settings-archive-label = 闲置标签页
# "Archived Tabs" is a part of the History window.
settings-archive-description = 您在任何设备上都没有用过的标签页会离开所在的 Workspace。这些标签页可以在“历史记录”的“已归档的标签页”下找到。
settings-archive-keywords = 归档 闲置 标签页 自动关闭 未使用 群组 split 永不 archive idle tabs auto close unused groups splits never
settings-archive-tabs = 归档 Workspace 中的闲置标签页
# A menu of the four times below follows this label.
settings-archive-tabs-after = 标签页多久不用算闲置
settings-archive-tabs-after-12h = 12 小时
settings-archive-tabs-after-24h = 24 小时
settings-archive-tabs-after-7d = 7 天
settings-archive-tabs-after-30d = 30 天
settings-archive-groups-label = 同时归档群组和 Split 中的标签页
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = 设为“永不归档”的标签页会留在所在的 Workspace 中。
# A menu of numbers of days follows this label.
settings-archive-keep = 已归档标签页的保留时间
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
       *[other] { $days } 天
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = 归档闲置的 Peek
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek 多久不用算闲置
settings-archive-peeks-after-hour = 1 小时
settings-archive-peeks-after-six-hours = 6 小时
settings-archive-peeks-after-day = 1 天
settings-archive-peeks-after-week = 1 周

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = satellite feeds 订阅源 rss atom 已读 隐藏 帖子 read hide posts
settings-feeds-hide-read = RSS 帖子读过后自动隐藏

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = 切换标签页和 Workspace
settings-tab-switching-keywords = 标签页 预览 悬停 ctrl tab 最近 滑动 workspace 工作区 tab preview hover recent swipe workspaces
settings-tab-switching-preview-label = 指向标签页时显示预览
settings-tab-switching-preview-description = 用键盘移到标签页时也会显示预览。
settings-tab-switching-recent-label = { $keys } 切换到最近使用的标签页
settings-tab-switching-recent-description = 按住第一个键不放，再按 Tab 键可以继续往回切换。关闭此项时，{ $keys } 会转到 Workspace 中的下一个标签页。
settings-tab-switching-swipe-label = 在 Workspace 面板上横向滑动以切换 Workspace
settings-tab-switching-swipe-description = 用双指向左或向右滑动，或用鼠标横向滚动，每滑动一次，窗口就切换一个 Workspace。要使用鼠标的主滚轮，请在滚动时按住 Shift。

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = 命令
settings-keyboard-column-shortcut = 快捷键
settings-keyboard-column-actions = 操作
# The buttons beside a shortcut.
settings-keyboard-change = 更改
settings-keyboard-cancel = 取消
settings-keyboard-clear = 清除
settings-keyboard-reset = 重置
# In a shortcut's place for a command that has none.
settings-keyboard-none = 无
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = 关闭
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = “{ $command }”的新快捷键
settings-keyboard-new-shortcut-placeholder = 按下新的键
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = “{ $command }”的新点击方式
settings-keyboard-new-click-placeholder = 按住按键并点击这里
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = 不能用作快捷键

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = 中键点击会打开新标签页
settings-keyboard-click-menu = { $click } 会打开上下文菜单
settings-keyboard-click-tab = { $click } 会打开新标签页
settings-keyboard-click-peek = { $click } 会打开 Peek
settings-keyboard-click-other = { $click } 不能用于打开 Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = 将 { $shortcut } 改给“{ $command }”？
settings-keyboard-conflict-body = { $shortcut } 目前是“{ $other }”的快捷键，改动后“{ $other }”将没有快捷键。
settings-keyboard-conflict-ok = 移动快捷键

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = 重置所有快捷键？
settings-keyboard-reset-all-body = 您更改过的每个快捷键都会恢复为 { -brand-short-name } 的默认值。
settings-keyboard-reset-all-ok = 全部重置
# The button that asks the question.
settings-keyboard-reset-all = 重置所有快捷键
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = 您的扩展添加了这些快捷键。

## Links: Links from other apps

settings-links-apps-label = 来自其他应用的链接
settings-links-apps-keywords = peek 外部 链接 警告 重新加载 隔离 归档 闲置 external links warn reload isolated archive idle
settings-links-peek-label = 在 Peek 中打开来自其他应用的链接
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek 会在应用上方的一个小窗口中打开，不属于任何 Workspace。要保留页面，请在某个 Workspace 中打开该页面。
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = 来自其他应用的链接会在最前面的窗口中作为新标签页打开。
settings-links-peek-warn-label = Peek 的页面重新加载前发出警告
settings-links-peek-warn-description = 要在登录状态不同的 Workspace（例如隔离的 Workspace）中打开，Peek 的页面必须重新加载。页面会丢失您输入的内容，您可能还需要重新登录。

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = 页面中的链接
settings-links-pages-keywords = quick peek 固定项 新标签页 后台 焦点 pins new tab background focus
settings-links-quick-peek-label = 用 { $click } 在 Quick Peek 中打开链接
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = 链接会在当前标签页上方打开，并使用该标签页的登录状态。要更改点击方式，请前往“设置”›“键盘快捷键”。
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = 此开关关闭时，{ $click } 的作用与没有 { -brand-short-name } 时相同。
settings-links-pins-quick-peek = 固定项中的链接指向其他网站或会打开新标签页时，在 Quick Peek 中打开
settings-links-switch-to-new-tabs = 链接在新标签页中打开时，切换到新标签页

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = 规则会将某个网站来自其他应用的链接发送到您选择的 Workspace。匹配的链接会在使用该 Workspace 登录状态的 Peek 中打开，Peek 上的按钮可以将页面移入该 Workspace。如果 Peek 已关闭，或规则开启了“跳过 Peek”，链接会作为新标签页在该 Workspace 中打开。{ -brand-short-name } 使用第一条匹配的规则。
settings-links-rules-keywords = 规则 路由 停靠 workspace 工作区 rules routing dock
settings-links-rules-empty-title = 尚无规则
settings-links-rules-empty-body = 添加规则，将某个网站来自其他应用的链接停靠到某个 Workspace。
# The name of the list of rules.
settings-links-rules-list = 规则（按顺序）
settings-links-rules-add = 添加规则

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = 网站
settings-links-rule-kind-contains = 地址包含
# The name of the handle that drags a rule to another place.
settings-links-rule-move = 移动规则 { $number }，{ $value }
settings-links-rule-edit = 编辑规则 { $number }
settings-links-rule-edit-tooltip = 编辑规则
settings-links-rule-delete = 删除规则 { $number }
settings-links-rule-delete-tooltip = 删除规则
settings-links-rule-deleted = 已删除规则 { $number }（{ $rule }）。
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = 此规则永远不会生效。
settings-links-rule-never-applies-why = 规则 { $number }（{ $rule }）总是先匹配。
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = 作为标签页打开
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = 已隔离：这里的网站看不到其他 Workspace 的登录状态
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = 无 Workspace
settings-links-rule-no-workspace-peek = 此规则的 Workspace 已被删除。请选择其他 Workspace，否则链接会在 Peek 中打开。
settings-links-rule-no-workspace-tab = 此规则的 Workspace 已被删除。请选择其他 Workspace，否则链接会在最前面的窗口中作为新标签页打开。

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = 网站或地址的一部分
settings-links-form-add-name = 添加规则
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = 匹配方式
settings-links-form-open-in = 打开于
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = 选择 Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace }（已隔离）
settings-links-rule-skip-peek = 跳过 Peek
settings-links-form-save = 保存
settings-links-form-hint-site = 请输入网站（例如 notion.so），或粘贴一个地址。
settings-links-form-hint-contains = 请输入地址的一部分，例如 github.com/acme。
settings-links-form-invalid-site = 请输入 notion.so 这样的网站，或粘贴一个地址。
settings-links-form-invalid-contains = 请至少输入 3 个字符，且不含空格。
settings-links-form-duplicate = 规则 { $number } 已经针对 { $rule }。
settings-links-form-needs-workspace = 请选择 Workspace。
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = 当其他应用打开指向 { $value } 或其子域名的链接时，{ -brand-short-name } 会在使用 { $workspace } 登录状态的 Peek 中打开页面。
settings-links-form-preview-site-tab = 当其他应用打开指向 { $value } 或其子域名的链接时，{ -brand-short-name } 会在 { $workspace } 中作为新标签页打开页面。
settings-links-form-preview-site-skip = 当其他应用打开指向 { $value } 或其子域名的链接时，{ -brand-short-name } 会跳过通常的 Peek 窗口，在 { $workspace } 中作为新标签页打开页面。
settings-links-form-preview-contains-peek = 当其他应用打开地址中包含“{ $value }”的链接时，{ -brand-short-name } 会在使用 { $workspace } 登录状态的 Peek 中打开页面。
settings-links-form-preview-contains-tab = 当其他应用打开地址中包含“{ $value }”的链接时，{ -brand-short-name } 会在 { $workspace } 中作为新标签页打开页面。
settings-links-form-preview-contains-skip = 当其他应用打开地址中包含“{ $value }”的链接时，{ -brand-short-name } 会跳过通常的 Peek 窗口，在 { $workspace } 中作为新标签页打开页面。
settings-links-form-isolated = { $workspace } 是隔离的。
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = 规则 { $number }（{ $rule }）总是先匹配，因此这条规则永远不会生效。您仍可以保存这条规则，然后将它拖到规则 { $number } 上方。
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
       *[other] 这样一来，规则 { $numbers } 将永远不会生效。
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers }、{ $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words }{ $sentence }
settings-links-form-added = 已添加规则 { $number }。
settings-links-form-saved = 规则 { $number } 已保存。

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = 已保存。
settings-kagi-link-not-set = 未设置。
settings-kagi-link-refused = 这不是 Kagi Session Link。请从 Kagi 重新复制链接。
settings-kagi-signed-in = 已登录 Kagi。
settings-kagi-sign-in-opened = 请在打开的窗口中登录 Kagi。
settings-kagi-sign-in = 登录 Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = 重新检查
settings-kagi-link-lead = 如果您的 Kagi 套餐不含 Privacy Pass，请粘贴您的 Session Link，以便在隐私窗口中搜索。
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = 保存
settings-kagi-link-clear = 清除

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
       *[other] 隐私窗口：已通过 Privacy Pass 登录。还剩 { $count } 次搜索。
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = 隐私窗口：您已用完本月的 Privacy Pass 搜索次数。次数将于 { $date }重置。
settings-kagi-private-unsupported-link = 您的 Kagi 套餐不含 Privacy Pass，因此隐私窗口使用您的 Session Link。
settings-kagi-private-unsupported = 您的 Kagi 套餐不含 Privacy Pass，因此隐私窗口处于未登录状态。
settings-kagi-private-link = 隐私窗口使用您的 Session Link。
settings-kagi-private-waiting = Kagi 发来 Privacy Pass 搜索次数后，隐私窗口就会登录。

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = 隐私窗口通过 Privacy Pass 登录 Kagi，而 Kagi 每月允许的次数是固定的。次数将于 { $date }重置。
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi 搜索次数已用完
settings-kagi-tokens-heading = 本月的 Kagi 隐私搜索次数已用完
settings-kagi-tokens-allowance = 隐私窗口通过 Privacy Pass 登录 Kagi，而 Kagi 每月允许的次数是固定的。
settings-kagi-tokens-normal = 普通窗口仍可照常使用 Kagi 搜索。

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = 广告和跟踪器拦截
settings-blocking-description = { -brand-short-name } 会拦截广告，以及跨网站跟踪您的跟踪器。更改会在页面下次加载时生效。
settings-blocking-keywords = 广告 广告拦截 跟踪器 追踪器 过滤列表 ublock 允许的域名 ads adblock trackers filter lists allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = 不拦截
settings-blocking-level-off-description = { -brand-short-name } 的广告和跟踪器拦截已关闭。
settings-blocking-level-balanced = 均衡拦截
settings-blocking-level-balanced-description = 拦截广告和跟踪器，很少导致网站出问题。
settings-blocking-level-strict = 严格拦截
settings-blocking-level-strict-description = 拦截更多内容，例如社交媒体按钮和诈骗网站。部分网站可能无法正常使用。
settings-blocking-level-custom = 自定义
settings-blocking-level-custom-description = 由您选择 { -brand-short-name } 使用哪些广告和跟踪器列表来拦截，还可以添加自己的列表。
# The name of the choice of level, and its four choices.
settings-blocking-level-label = 拦截级别
settings-blocking-level-option-off = 关闭
settings-blocking-level-option-balanced = 均衡
settings-blocking-level-option-strict = 严格
settings-blocking-level-option-custom = 自定义

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = 现在是“自定义”，以“{ $level }”的列表为起点。
settings-blocking-now-custom-added = 现在是“自定义”，以“{ $level }”的列表为起点。已添加 { $host }。
settings-blocking-list-added = 已添加 { $host }。
settings-blocking-change-failed = 无法更改拦截设置。
settings-blocking-switched = 已切换到“{ $level }”。

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = 切换到“{ $level }”？
settings-blocking-leave-custom-body =
    { $added ->
        [0] “{ $level }”的列表会替换您的自定义组合。
        [1] “{ $level }”的列表会替换您的自定义组合。您添加的列表会被移除。
       *[other] “{ $level }”的列表会替换您的自定义组合。您添加的 { $added } 个列表会被移除。
    }
settings-blocking-leave-custom-ok = 使用“{ $level }”

## The filter lists, shown under Custom

settings-blocking-lists-heading = 过滤列表
settings-blocking-lists-add = 添加列表
settings-blocking-lists-empty-title = 尚无列表
settings-blocking-lists-empty-body = 在您通过地址添加列表之前，不会拦截任何内容。
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = 由您添加
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
       *[other] 今天无法加载此列表。{ -brand-short-name } 正在使用 { $days } 天前的副本。
    }
settings-blocking-list-never-loaded = 无法加载此列表。此列表中的内容尚未被拦截。
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = 您在另一台设备上添加了此列表。在您允许之后，{ -brand-short-name } 才会在这里下载此列表。
settings-blocking-list-allow = 在此设备上允许
settings-blocking-list-trusted-elsewhere = 您在另一台设备上信任了此列表。在这里也信任此列表，才能让此列表在此设备上运行受信任的脚本片段。
# The label of the switch under a list the user added.
settings-blocking-list-trust = 信任此列表
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = 信任此列表：{ $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = 移除 { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = 已移除 { $name }。

## Adding a list by its address

settings-blocking-add-list-label = 列表地址
settings-blocking-add-list-name = 添加过滤列表
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = 列表拦截的内容
settings-blocking-add-list-empty = 请粘贴过滤列表的地址。
settings-blocking-add-list-not-https = 请输入以 https:// 开头的列表地址。
settings-blocking-add-list-known = { -brand-short-name } 已经有此列表。请在下方开启此列表。
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } 会从此地址获取列表，用列表的标题为其命名，并保持更新。此列表会归入“{ $category }”。
settings-blocking-add-list-failed = 该地址不是 { -brand-short-name } 可以添加的列表。

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = 信任“{ $name }”？
settings-blocking-trust-warning = 信任后，列表的发布者可以在任何网站上设置 Cookie、点击按钮和改写响应。
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = 信任后，“我的过滤规则”可以在任何网站上设置 Cookie、点击按钮和改写响应。
settings-blocking-trust-ok-filters = 信任过滤规则
settings-blocking-trust-ok-list = 信任列表
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = 在询问您的这段时间里，“我的过滤规则”在另一台设备上发生了更改。{ settings-blocking-trust-warning-filters }
settings-blocking-allow-title = 允许并信任“{ $name }”？
settings-blocking-allow-body = 此列表在另一台设备上受信任。{ settings-blocking-trust-warning }如果您允许此列表但不信任，此列表在每台设备上都会失去信任。
settings-blocking-allow-ok = 允许并信任
settings-blocking-allow-untrusted = 允许但不信任

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = 允许的域名
settings-blocking-allowed-add = 添加域名
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = 无论您在哪个网站上，{ -brand-short-name } 都会放行来自此列表中域名的所有内容。要为某个网站关闭拦截，请前往“设置”›“网站”并打开该网站。
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = 拦截已关闭，因此允许的域名目前不起作用。{ settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = 尚无允许的域名
settings-blocking-allowed-empty-body = 当拦截导致网站需要的某些内容无法使用时，请添加域名。
settings-blocking-allowed-remove = 移除 { $domain }
settings-blocking-allowed-removed = 已移除 { $domain }。列表可以再次拦截 { $domain }。
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = 刚刚添加
settings-blocking-allowed-add-label = 域名
settings-blocking-allowed-add-name = 添加允许的域名
settings-blocking-allowed-add-preview = { -brand-short-name } 永不拦截发往此域名及其下任何地址的请求。
settings-blocking-allowed-add-empty = 请输入域名，或粘贴一个地址。
settings-blocking-allowed-add-invalid = 请输入 cdn.example.com 这样的域名。
settings-blocking-allowed-already = { $domain } 已在允许之列。
settings-blocking-allowed-added = 已允许 { $domain }。

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = 我的过滤规则
settings-blocking-my-filters-trusted = 允许“我的过滤规则”使用受信任的脚本片段
settings-blocking-my-filters-note = 在这里用 uBlock Origin 的语法编写您自己的规则，每行一条。{ -brand-short-name } 会将您的规则与列表一起使用。
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = 拦截已关闭，因此“我的过滤规则”目前不起作用。{ settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note }您的规则在另一台设备上发生了更改，因此需要在这里重新信任“我的过滤规则”，您的规则才能运行受信任的脚本片段。
settings-blocking-my-filters-note-off-changed = 拦截已关闭，因此“我的过滤规则”目前不起作用。{ settings-blocking-my-filters-note }您的规则在另一台设备上发生了更改，因此需要在这里重新信任“我的过滤规则”，您的规则才能运行受信任的脚本片段。
settings-blocking-my-filters-too-long = 这些过滤规则太长，无法保存。
settings-blocking-my-filters-not-text = 过滤规则只能包含纯文本。
settings-blocking-my-filters-saved = 已保存。
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = 我的过滤规则
    .placeholder = 每行一条规则，例如 ||ads.example.com^ 或 example.com##.banner
settings-blocking-my-filters-save = 保存

## The section's Advanced switches

settings-blocking-page-rules = 按列表隐藏页面元素并应用网站修复
settings-blocking-trusted-scriptlets = 使用来自 uBlock Origin 列表和您信任的列表的受信任脚本片段

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = 广告
settings-blocking-category-trackers = 跟踪器
settings-blocking-category-annoyances = 干扰内容
settings-blocking-category-malware = 诈骗和恶意软件
settings-blocking-category-fixes = 网站修复
settings-blocking-category-other = 其他

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = 数字指纹跟踪
settings-fingerprinting-description = 数字指纹跟踪是指网站不靠 Cookie，而是根据屏幕尺寸、字体和图形等细节识别出您的设备。{ -brand-short-name } 的保护会让您的设备看起来与其他人的一样，而且很少导致网站出问题。
settings-fingerprinting-keywords = 指纹 数字指纹 跟踪 严格 fingerprinting rfp canvas webgl strict
settings-fingerprinting-windows-label = 数字指纹跟踪保护
settings-fingerprinting-windows-all = 在每个窗口中
settings-fingerprinting-windows-private = 仅在隐私窗口中
settings-fingerprinting-windows-off = 关闭
settings-fingerprinting-strict-label = 严格的数字指纹跟踪保护
settings-fingerprinting-restore = 恢复 { -brand-short-name } 的默认设置
settings-fingerprinting-restored = 已恢复 { -brand-short-name } 的默认设置。
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = 部分设置与 { -brand-short-name } 的默认设置不同
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = 此开关与 { -brand-short-name } 的默认设置不同。{ $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = 开启全部 { $total } 项严格设置，保护更强，但可能导致更多网站出问题。
settings-fingerprinting-strict-all = 全部 { $total } 项严格设置均已开启，部分网站可能出问题。
settings-fingerprinting-strict-some = { $total } 项严格设置中已开启 { $on } 项。打开此开关即可使用所有严格设置。
settings-fingerprinting-strict-some-off-one = { $total } 项严格设置中已开启 { $on } 项。“{ $name }”已关闭。打开此开关即可使用所有严格设置。
settings-fingerprinting-strict-some-off-two = { $total } 项严格设置中已开启 { $on } 项。“{ $first }”和“{ $second }”已关闭。打开此开关即可使用所有严格设置。
settings-fingerprinting-strict-some-on-one = { $total } 项严格设置中已开启 { $on } 项。只有“{ $name }”已开启。打开此开关即可使用所有严格设置。
settings-fingerprinting-strict-some-on-two = { $total } 项严格设置中已开启 { $on } 项。只有“{ $first }”和“{ $second }”已开启。打开此开关即可使用所有严格设置。

## Privacy and protection: Tracking

settings-tracking-label = 跟踪
settings-tracking-keywords = gpc global privacy control do not track dnt 跟踪 追踪 查询参数 重定向 引荐来源 tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = 从您打开的地址中去除跟踪参数
settings-tracking-bounce = 拦截重定向跟踪
settings-tracking-referrer-trim = 永不将页面的完整地址发送给您前往的下一个网站

## Privacy and protection: Data breach warnings

settings-breaches-label = 数据泄露警告
settings-breaches-keywords = 泄露 数据泄露 breach pwned leak
settings-breaches-warn-label = 对过去一年内发生过数据泄露的网站发出警告
settings-breaches-warn-description = { -brand-short-name } 会对照 Have I Been Pwned 的泄露事件列表检查网站。只有在此警告开启时，{ -brand-short-name } 才会从 Mozilla 下载该列表。

## History and data: Private windows

settings-private-label = 隐私窗口
settings-private-keywords = 隐私 无痕 通知 下载 始终 隐私浏览 private notifications downloads always private browsing mode
settings-private-always-label = 每个新窗口都以隐私窗口打开
settings-private-always-description = 隐私窗口中有您的收藏夹，但没有您的 Workspace 和固定项。已经打开的窗口不会改变。
settings-private-notifications-label = 允许网站从隐私窗口发送通知
settings-private-notifications-description = 您的系统会在隐私窗口之外显示每条通知，并在窗口关闭后保留通知。
settings-private-delete-downloads = 隐私窗口关闭时，删除在该窗口中下载的文件

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = 小书签
settings-bookmarklets-keywords = 小书签 bookmarklet javascript 收藏夹 favorites
settings-bookmarklets-run = 运行收藏夹中的小书签

## Privacy and protection: Secure DNS

settings-dns-label = 安全 DNS
settings-dns-description = 选择 { -brand-short-name } 如何查询您访问的每个网站的地址。
settings-dns-keywords = dns doh trr 基于 https 的 dns 解析器 dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = 解析器
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = 内部名称
settings-dns-exceptions-description = 这些域名始终使用您网络的 DNS，例如家庭或工作网络中的名称。

# The three ways to look sites up, each with the line under it.
settings-dns-network = 您网络的 DNS
settings-dns-network-description = 适用于内部名称、VPN 和路由器过滤。您的网络可以看到您查询的网站。
settings-dns-fallback = 加密，可回退
settings-dns-fallback-description = 通过下方的解析器查询网站，失败时改用您网络的 DNS。
settings-dns-strict = 仅加密
settings-dns-strict-description = 只通过下方的解析器查询网站。如果无法连接解析器，网站将无法加载。

## History and data: Cookies and site data

settings-cookies-label = Cookie 和网站数据
settings-cookies-keywords = cookie cookies 网站数据 存储 第三方 site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookie
settings-cookies-allow-all = 允许所有 Cookie
settings-cookies-partition = 每个网站的 Cookie 只留在该网站内
settings-cookies-block-trackers = 阻止来自跟踪器的 Cookie
settings-cookies-block-unvisited = 阻止来自未访问过的网站的 Cookie
settings-cookies-block-other-sites = 阻止来自其他网站的 Cookie
settings-cookies-block-all = 阻止所有 Cookie

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = 以上都不是
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = 添加扩展
settings-passwords-save = 保存
settings-passwords-adding = 正在添加密码管理器的扩展…
settings-passwords-install-failed = 无法安装扩展。{ -brand-short-name } 下次启动时会重试。
settings-passwords-saved = 已保存。
settings-passwords-failed = 无法更改密码管理器。
settings-passwords-heading = 密码管理器
settings-passwords-lead = { -brand-short-name } 不保存密码。请选择您的密码管理器，{ -brand-short-name } 会添加该密码管理器的扩展。

## Passwords: Security keys

settings-security-keys-heading = 安全密钥
settings-security-keys-lead = 设置硬件安全密钥的 PIN 码、查看和移除其中的通行密钥，以及添加指纹。
settings-security-keys-open = 管理安全密钥

## About: Release candidates

settings-release-candidates-label = 候选发布版
settings-release-candidates-keywords = 候选发布版 测试版 更新 release candidate beta updates
settings-release-candidates-receive-label = 接收候选发布版更新
settings-release-candidates-receive-description = 在每个版本正式发布前抢先试用。无论是否开启，正式版本都会照常送达。

## About: Advanced

settings-log-level-label = 诊断日志级别
settings-log-level-keywords = 日志 控制台 调试 诊断 log console debug diagnostics
settings-log-level-choose = 选择 { -brand-short-name } 向浏览器控制台写入多少内容
settings-log-level-off = 关闭
settings-log-level-error = 错误
settings-log-level-warn = 警告
settings-log-level-info = 信息
settings-log-level-debug = 调试
settings-log-level-all = 全部
settings-about-config-label = 高级首选项
settings-about-config-description = about:config 中的错误值可能导致 { -brand-short-name } 无法正常工作。
settings-about-config-keywords = about:config 首选项 高级 preferences
settings-about-config-open = 打开 about:config
settings-troubleshooting-label = 排障信息
settings-troubleshooting-description = 查看 { -brand-short-name } 和此设备的详细信息，以便在报告问题时提供。
settings-troubleshooting-keywords = about:support 排障 故障排除 支持 诊断 troubleshooting support diagnostics
settings-troubleshooting-open = 打开 about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = 页面
settings-console-page-tooltip = 来自页面自身脚本的消息
settings-console-extensions = 扩展
settings-console-extensions-tooltip = 来自扩展的消息
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = 来自 { -brand-short-name } 自身的消息
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = 显示来自某个扩展的消息
settings-console-all-extensions = 所有扩展
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = 扩展 { $id }
