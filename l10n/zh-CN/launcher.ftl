# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = 打开的标签页
launcher-section-favorites =
    .label = 固定项和收藏夹
launcher-section-history =
    .label = 历史记录
launcher-section-suggestions =
    .label = 搜索建议

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = 最近的标签页

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = 常用网站

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = 最近的搜索

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = 计算器
launcher-section-convert =
    .label = 换算
launcher-section-date =
    .label = 日期
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = 搜索
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = 最近的计算

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }，在 { $workspace } 中
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name } 命令

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = 前往 { $name }
launcher-command-go-to-workspace-synonyms = workspace, 工作区, 切换, switch
launcher-command-go-to-workspace-description = 在此窗口中显示该 Workspace 的标签页
launcher-command-next-workspace = 下一个 Workspace
launcher-command-next-workspace-synonyms = 切换 workspace, 切换工作区, 向前, 下一个, switch workspace, space
launcher-command-next-workspace-description = 在此窗口中显示列表中的下一个 Workspace
launcher-command-previous-workspace = 上一个 Workspace
launcher-command-previous-workspace-synonyms = 切换 workspace, 切换工作区, 向后, 上一个, switch workspace, space
launcher-command-previous-workspace-description = 在此窗口中显示列表中的上一个 Workspace
launcher-command-new-workspace = 新建 Workspace
launcher-command-new-workspace-synonyms = 添加 workspace, 创建 workspace, 新建工作区, 添加工作区, add workspace, create workspace, space
launcher-command-new-workspace-description = 为一组新的标签页开一个空的 Workspace
launcher-command-rename-workspace = 重命名 Workspace
launcher-command-rename-workspace-synonyms = 编辑 workspace, 编辑工作区, 名称, 改名, 颜色, 表情符号, edit workspace, name, color, emoji
launcher-command-rename-workspace-description = 更改此 Workspace 的名称、颜色和表情符号
launcher-command-move-tab = 将此标签页移到…
launcher-command-move-tab-synonyms = 发送标签页, 移动标签页, workspace, 工作区, send tab
launcher-command-move-tab-description = 将当前标签页发送到另一个 Workspace
launcher-command-rename-tab = 重命名此标签页
launcher-command-rename-tab-synonyms = 名称, 改名, 标题, 标签, name, title, label
launcher-command-rename-tab-description = 为标签页起一个您自己的名称
launcher-command-remove-tab-name = 移除此标签页的名称
launcher-command-remove-tab-name-synonyms = 清除名称, 重置名称, 撤销重命名, 页面标题, 使用标题, clear name, reset name, page title
launcher-command-remove-tab-name-description = 让标签页重新显示页面的标题
launcher-command-pin = 固定此标签页
launcher-command-pin-synonyms = 固定, 保留, 置顶, pin, keep, stick
launcher-command-pin-description = 将此标签页变成固定项，显示在每个 Workspace 的标签页上方
launcher-command-pin-here = 将此标签页固定到此 Workspace
launcher-command-pin-here-synonyms = 固定, 保留, 置顶, 仅此处, 此 workspace, 此工作区, pin, keep, only here, this workspace
launcher-command-pin-here-description = 将此标签页变成固定项，仅显示在此 Workspace 的标签页上方
launcher-command-unpin = 将此固定项移到收藏夹
launcher-command-unpin-synonyms = 取消固定, 移除固定项, 收藏, unpin, remove pin, favorite
launcher-command-unpin-description = 去掉固定项，并将页面保留在收藏夹中
launcher-command-add-favorite = 添加到收藏夹
launcher-command-add-favorite-synonyms = 收藏, 书签, 星标, 保存页面, bookmark, star, favorite, save page
launcher-command-add-favorite-description = 将页面保存到您的收藏夹
launcher-command-manage-favorites = 管理收藏夹
launcher-command-manage-favorites-synonyms = 收藏夹, 收藏, 书签, 整理, 编辑收藏夹, bookmarks, organize, edit favorites, library
launcher-command-manage-favorites-description = 一次移动、重命名和删除多项收藏
launcher-command-copy-address = 复制地址
launcher-command-copy-address-synonyms = url, 网址, 链接, 复制链接, link, copy link
launcher-command-copy-address-description = 将页面的地址放到剪贴板
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = 地址已复制
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = 地址已复制
launcher-command-copy-clean-address = 复制干净地址
launcher-command-copy-clean-address-synonyms = url, 网址, 链接, 复制链接, 干净链接, 去除, 跟踪, 追踪, link, copy link, clean link, strip, tracking, utm
launcher-command-copy-clean-address-description = 复制不含跟踪参数的页面地址
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = 干净地址已复制
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = 干净地址已复制
launcher-command-copy-markdown-link = 复制 Markdown 链接
launcher-command-copy-markdown-link-synonyms = md, 链接, 复制链接, 标题, link, copy link, title
launcher-command-copy-markdown-link-description = 将页面的标题和地址复制为 Markdown 链接
launcher-command-unload-tab = 让此标签页休眠
launcher-command-unload-tab-synonyms = 休眠, 卸载, 内存, 释放, 挂起, 丢弃, unload, memory, free up, suspend, discard
launcher-command-unload-tab-description = 释放标签页占用的内存，直到您回到此标签页
launcher-command-keep-tab-loaded = 让此标签页保持唤醒
launcher-command-keep-tab-loaded-synonyms = 保持加载, 永不休眠, 保持唤醒, 内存, 后台, keep loaded, never sleep, stay loaded, memory, background
launcher-command-keep-tab-loaded-description = 不让 { -brand-short-name } 使此标签页休眠
launcher-command-let-tab-unload = 允许此标签页休眠
launcher-command-let-tab-unload-synonyms = 保持唤醒, 保持加载, 休眠, 内存, 卸载, keep awake, keep loaded, sleep, memory, unload
launcher-command-let-tab-unload-description = 允许 { -brand-short-name } 让此标签页休眠以节省内存
launcher-command-duplicate = 复制标签页
launcher-command-duplicate-synonyms = 复制标签页, 克隆, 标签页, copy tab, clone, tab
launcher-command-duplicate-description = 在新标签页中再打开一份此页面
launcher-command-archive = 归档此标签页
launcher-command-archive-synonyms = 归档, 收起, 闲置, 稍后, archive, put away, idle, later
launcher-command-archive-description = 将标签页移到“历史记录”›“已归档的标签页”
launcher-command-reopen-tab = 重新打开关闭的标签页
launcher-command-reopen-tab-synonyms = 撤销关闭, 恢复标签页, 已关闭的标签页, undo close, restore tab, closed tab
launcher-command-reopen-tab-description = 找回您上次关闭的标签页
launcher-command-mute = 静音标签页
launcher-command-mute-synonyms = 声音, 音频, 静音, 安静, sound, audio, silence, quiet
launcher-command-mute-description = 关闭此标签页的声音
launcher-command-unmute = 取消静音标签页
launcher-command-unmute-synonyms = 声音, 音频, sound, audio
launcher-command-unmute-description = 重新打开此标签页的声音
launcher-command-reader-view = 阅读模式
launcher-command-reader-view-synonyms = 阅读, 文章, 阅读器, reading, article, read
launcher-command-reader-view-description = 只显示文章，不显示网站上的其他内容
launcher-command-split-with = 与…并排显示
launcher-command-split-with-synonyms = 平铺, 并排, 窗格, 分屏, split, tile, side by side, pane, split view
launcher-command-split-with-description = 在 Split 中将此标签页与另一个标签页并排显示
launcher-command-close-split = 关闭 Split
launcher-command-close-split-synonyms = 拆开, 取消分屏, 结束 split, separate, unsplit, end split
launcher-command-close-split-description = 将 Split 拆成单独的标签页
launcher-command-swap-panes = 交换窗格
launcher-command-swap-panes-synonyms = 反转, 翻转, 对调, reverse, flip, split
launcher-command-swap-panes-description = 对调 Split 中两个标签页的左右位置
launcher-command-toggle-panel = 显示或隐藏 Workspace 面板
launcher-command-toggle-panel-synonyms = 侧栏, 侧边栏, 面板, workspace 面板, 标签页, sidebar, panel, workspace panel, tabs
launcher-command-toggle-panel-description = 显示或隐藏窗口一侧的标签页列表
launcher-command-enter-full-screen = 进入全屏
launcher-command-enter-full-screen-synonyms = 全屏, 演示, fullscreen, presentation
launcher-command-enter-full-screen-description = 让窗口占满整个屏幕
launcher-command-exit-full-screen = 退出全屏
launcher-command-exit-full-screen-synonyms = 全屏, 离开, 恢复, fullscreen, leave, restore
launcher-command-exit-full-screen-description = 让窗口不再占满屏幕
launcher-command-create-markup = 开始 Markup
launcher-command-create-markup-synonyms = markup, 标注, 批注, 注释, 高亮, 笔记, 评论, 待办, 反馈, annotate, mark up, callouts, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = 高亮文字，并在此页面上添加待办和批注
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = 已复制带 Markup 笔记的链接
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = 此页面的笔记或回复太多，无法分享
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } 每个页面最多可分享 { $notes } 条笔记和 { $replies } 条回复。
launcher-command-exit-markup = 结束 Markup
launcher-command-exit-markup-synonyms = markup, 标注, 批注, 完成, 离开, annotate, mark up, done, leave
launcher-command-exit-markup-description = 停止在此页面上使用 Markup
launcher-command-enter-zero-g = 进入 Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, 浮动地址栏, 沉浸, 免打扰, 专注, 玻璃, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = 隐藏 Workspace 面板，并让地址栏浮在页面上方
launcher-command-exit-zero-g = 退出 Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, 浮动地址栏, 离开, 恢复, 工具栏, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = 将工具栏和 Workspace 面板恢复到进入 Zero-G 之前的样子
launcher-command-site-privacy = 隐私与安全
launcher-command-site-privacy-synonyms = 网站, 跟踪器, 权限, 盾牌, 保护, site, trackers, permissions, shield, protections
launcher-command-site-privacy-description = 查看 { -brand-short-name } 在此网站上拦截的内容，并更改此网站的保护设置
launcher-command-site-settings = 网站设置
launcher-command-site-settings-synonyms = 权限, 摄像头, 麦克风, 位置, 通知, 媒体, 自动播放, permissions, camera, microphone, location, notifications, media, autoplay, javascript
launcher-command-site-settings-description = 选择此网站可以使用什么，例如摄像头和您的位置
launcher-command-style-site = 为此网站设置 Colorshift
launcher-command-style-site-synonyms = colorshift, 样式, 颜色, 深色模式, 字体, 主题, 外观, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = 更改此网站的颜色和字体
launcher-command-clear-site-data = 清除网站数据
launcher-command-clear-site-data-synonyms = cookie, cookies, 退出登录, 抹去网站, sign out, forget site
launcher-command-clear-site-data-description = 删除此网站的 Cookie 和存储的数据
launcher-command-block-javascript = 阻止 JavaScript
launcher-command-block-javascript-description = 不让脚本在此网站上运行
launcher-command-allow-javascript = 允许 JavaScript
launcher-command-allow-javascript-description = 让脚本重新在此网站上运行
launcher-command-javascript-synonyms = js, 脚本, scripts, javascript
launcher-command-give-back = 交还 Workspace
launcher-command-give-back-synonyms = 智能体, 交还控制, agent, return control
launcher-command-give-back-description = 将 Workspace 交还给之前被您接管的智能体
launcher-command-agent-settings = 智能体访问设置
launcher-command-agent-settings-synonyms = 智能体, 配对, agents, mcp, pairing
launcher-command-agent-settings-description = 开启智能体访问、连接 AI 应用，并选择每个已配对的智能体可以做什么
launcher-command-settings-general = 常规设置
launcher-command-settings-general-description = 将 { -brand-short-name } 设为默认浏览器，并更改主页、语言和性能设置
launcher-command-settings-appearance = 外观设置
launcher-command-settings-appearance-description = 更改主题、窗口布局、地址栏、缩放、字体和对比度
launcher-command-settings-tabs = 标签页设置
launcher-command-settings-tabs-description = 更改闲置标签页何时归档，以及如何在标签页之间切换
launcher-command-settings-links = 链接设置
launcher-command-settings-links-description = 选择来自其他应用的链接和页面中的链接在哪里打开
launcher-command-settings-search = 搜索与 Launcher 设置
launcher-command-settings-search-description = 选择您的搜索引擎以及 Launcher 提供的建议
launcher-command-settings-downloads = 下载设置
launcher-command-settings-downloads-description = 选择文件保存的位置，以及每种文件用什么打开
launcher-command-settings-privacy = 隐私与保护设置
launcher-command-settings-privacy-description = 更改广告和跟踪器拦截、数字指纹跟踪保护以及安全连接设置
launcher-command-settings-history = 历史记录与数据设置
launcher-command-settings-history-description = 选择 { -brand-short-name } 记住哪些内容，并清除 Cookie 和网站数据
launcher-command-settings-passwords = 密码设置
launcher-command-settings-passwords-description = 选择您的密码管理器并管理安全密钥
launcher-command-settings-sites = 网站设置
launcher-command-settings-sites-description = 查看和更改每个网站可以使用什么
launcher-command-settings-sync = 同步与设备设置
launcher-command-settings-sync-description = 同步您的 Workspace 并查看您的设备
launcher-command-settings-keyboard = 键盘快捷键设置
launcher-command-settings-keyboard-description = 查看和更改 { -brand-short-name } 的键盘快捷键
launcher-command-settings-synonyms = 设置, 首选项, 选项, preferences, options
launcher-command-downloads = 下载
launcher-command-downloads-synonyms = 文件, 已下载, files, downloaded
launcher-command-downloads-description = 查看您下载的文件
launcher-command-extensions = 扩展
launcher-command-extensions-synonyms = 附加组件, 插件, add-ons, addons, plugins
launcher-command-extensions-description = 添加、移除和设置您的扩展
launcher-command-new-peek = 新建 Peek 窗口
launcher-command-new-peek-synonyms = Peek, 临时, 一次性, throwaway, temporary
launcher-command-new-peek-description = 打开一个空的 Peek，用于不打算留在 Workspace 中的页面
launcher-command-private-window = 新建隐私窗口
launcher-command-private-window-synonyms = 无痕, 隐身, 隐私浏览, incognito, private browsing
launcher-command-private-window-description = 浏览时不保留历史记录，关闭窗口后也不保留 Cookie
launcher-command-print = 打印
launcher-command-print-synonyms = 打印机, printer
launcher-command-print-description = 将页面发送到打印机
launcher-command-save-pdf = 保存为 PDF
launcher-command-save-pdf-synonyms = pdf, 导出, export
launcher-command-save-pdf-description = 打开打印预览，并设为将页面保存为 PDF
launcher-command-screenshot = 截图
launcher-command-screenshot-synonyms = 截屏, 抓图, capture, screen shot
launcher-command-screenshot-description = 将页面的全部或部分截取为图像
launcher-command-translate = 翻译文本
launcher-command-translate-synonyms = 语言, 翻译, language, translation
launcher-command-translate-description = 打开一个标签页，翻译您输入或粘贴的文本
launcher-command-clear-history = 清除历史记录
launcher-command-clear-history-synonyms = 删除历史记录, 抹去, 缓存, cookie, delete history, forget, cache, cookies
launcher-command-clear-history-description = 选择要删除哪些历史记录、Cookie 和缓存
launcher-command-restart = 重启 { -brand-short-name }
launcher-command-restart-synonyms = 重启, 重新启动, reboot, relaunch
launcher-command-restart-description = 关闭并重新打开 { -brand-short-name }，标签页会保留
launcher-command-inspect = 检查页面
launcher-command-inspect-synonyms = 开发者工具, 查看器, devtools, developer tools, inspector
launcher-command-inspect-description = 在此页面上打开开发者工具
launcher-command-view-source = 查看页面源代码
launcher-command-view-source-synonyms = 源代码, 源码, source, html
launcher-command-view-source-description = 显示页面的 HTML
launcher-command-color-picker = 取色器
launcher-command-color-picker-synonyms = 颜色, 吸管, color, eyedropper
launcher-command-color-picker-description = 从页面上的任意位置取色
launcher-command-history = 历史记录
launcher-command-history-synonyms = 访问过, 浏览过的页面, 归档, visited, past pages, archive
launcher-command-history-description = 搜索您访问过的页面

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = 选择 Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = 选择标签页
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = 标签页
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = 当前
launcher-choice-new-workspace = 新建 Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = 新建 Workspace“{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = 返回
    .title = 返回

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = 打开
launcher-hint-search = 搜索
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = 在新标签页中打开
launcher-hint-search-new-tab = 在新标签页中搜索
launcher-hint-switch-tab = 切换到标签页
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = 切换到 { $workspace }
launcher-hint-pin = 转到固定项
launcher-hint-favorite = 转到收藏
launcher-hint-run = 运行
launcher-hint-choose = 选择
launcher-hint-move-here = 移到这里
launcher-hint-split = 并排显示
launcher-hint-create = 创建
# On the answer card, which Enter copies.
launcher-hint-copy = 复制
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = 使用

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = 选择
launcher-foot-open = 打开
launcher-foot-new-tab = 新标签页
launcher-foot-new-peek = 新 Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = 在新窗口中打开 Workspace
launcher-foot-split = 并排显示
launcher-foot-split-with-tab = 与此标签页并排显示
launcher-foot-remove = 移除
launcher-foot-runs-anywhere = 在任何地方运行此命令
launcher-foot-no-shortcut = 无快捷键
launcher-foot-opens-list = 打开列表
launcher-foot-back = 返回
launcher-foot-close = 关闭
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = 其他形式
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = 最近的计算

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = 复制
    .aria-label = 复制答案
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = 已复制
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = 输入完整算式后更新答案

# The small labels of the answer's other forms.
launcher-answer-form-hex = 十六进制
launcher-answer-form-binary = 二进制
launcher-answer-form-fraction = 分数
# The answer rounded to two decimal places.
launcher-answer-form-rounded = 四舍五入
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = 科学计数
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = 周
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = 工作日

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = 长度
launcher-answer-kind-mass = 重量
launcher-answer-kind-speed = 速度
launcher-answer-kind-angle = 角度
launcher-answer-kind-force = 力
launcher-answer-kind-temperature = 温度
launcher-answer-kind-timezone = 时区
launcher-answer-kind-data = 数据大小

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
       *[other] 天
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
       *[other] { $weeks } 周
    }{ $days ->
       *[other] { $days } 天
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }，在 { $agent } 的 Workspace 中
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = 搜索、转到标签页或运行命令

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = 打开 Launcher
launcher-keys-new-tab = 在新标签页中打开
launcher-keys-new-peek = 在 Peek 中打开
launcher-keys-split = 在 Split 中与此标签页并排打开

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = 提示：按 <kbd>{ $key }</kbd> 即可搜索、切换标签页或运行命令。

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = 选择 Launcher 在您输入时列出哪些内容，以及每种内容显示几行。拖动某一行即可更改顺序。
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = “{ $section }”的行数
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } 会将您输入的内容发送给默认搜索引擎。
# Under Sval Commands: what a command is.
launcher-settings-commands-note = { -brand-short-name } 能做的事，例如“新建 Workspace”或“复制干净地址”。
# The switch under Search suggestions.
launcher-settings-private = 在隐私窗口中也显示搜索建议
