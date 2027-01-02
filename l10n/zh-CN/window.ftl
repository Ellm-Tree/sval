# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = 新建 Peek 窗口
menubar-launcher = Launcher…
menubar-restore-backup = 从备份恢复 Workspace…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = 进入 Zero-G
menubar-exit-zero-g = 退出 Zero-G
menubar-card = 您的 { -brand-short-name } 卡片
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = 新建 Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = 隐藏 Workspace 面板
menubar-show-panel = 显示 Workspace 面板
menubar-previous-workspace = 上一个 Workspace
menubar-next-workspace = 下一个 Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = 收藏夹
menubar-favorites-accesskey = a
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = 添加到收藏夹
menubar-remove-from-favorites = 从收藏夹移除
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = 归档
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = 标签页
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = 重新打开上次关闭的标签页
menubar-copy-address = 复制地址
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = 复制干净地址
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = 开始 Markup
menubar-exit-markup = 结束 Markup
menubar-take-screenshot = 截图
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = 扩展
menubar-extensions-accesskey = E
menubar-battery-saver = 省电模式
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } 文档
menubar-documentation-accesskey = D
menubar-send-feedback = 发送反馈…
menubar-reddit = Reddit 上的 { -brand-short-name }
menubar-bluesky = Bluesky 上的 { -brand-short-name }
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = 更多菜单

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = 工具栏
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = 已固定的扩展
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = 显示或隐藏 Workspace
# The mark a private window shows.
toolbar-private-badge = 隐私
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = 设备
toolbar-media = 视频和音频
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = 网站设置
toolbar-translate = 翻译
toolbar-reader-view = 阅读模式
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = 进入阅读模式
toolbar-reader-view-close = 关闭阅读模式
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = 收藏
toolbar-favorite-add = 添加到收藏夹
toolbar-favorite-remove = 从收藏夹移除
toolbar-split-view = Split 视图
toolbar-battery-saver = 省电模式
toolbar-history = 历史记录
toolbar-downloads = 下载
toolbar-notices = 通知
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = 更多工具

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = 窗口
toolbar-set-navigation = 导航
toolbar-set-private-window = 隐私窗口
toolbar-set-privacy = 隐私与安全
toolbar-set-address = 地址
toolbar-set-site-controls = 网站控制
toolbar-set-page = 页面
toolbar-set-more-tools = 更多工具
toolbar-set-battery-saver = 省电模式
toolbar-set-extensions = 扩展
toolbar-set-split-view = Split 视图
toolbar-set-records = 下载和历史记录

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript（仅适用于网站）
toolbar-javascript-site =
    { $state ->
        [on] JavaScript：已开启。点击可对此网站关闭 JavaScript 并重新加载。
       *[off] JavaScript：已关闭。点击可对此网站开启 JavaScript 并重新加载。
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript：已开启。点击可对 { $host } 关闭 JavaScript 并重新加载。
       *[off] JavaScript：已关闭。点击可对 { $host } 开启 JavaScript 并重新加载。
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript：已按您的规则对此网站开启。点击可关闭 JavaScript 并重新加载。
       *[off] JavaScript：已按您的规则对此网站关闭。点击可开启 JavaScript 并重新加载。
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript：已按您的规则对 { $host } 开启。点击可关闭 JavaScript 并重新加载。
       *[off] JavaScript：已按您的规则对 { $host } 关闭。点击可开启 JavaScript 并重新加载。
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript：已开启（在隐私窗口中无法更改）
       *[off] JavaScript：已关闭（在隐私窗口中无法更改）
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript：已按您的规则对此网站开启（在隐私窗口中无法更改）
       *[off] JavaScript：已按您的规则对此网站关闭（在隐私窗口中无法更改）
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript：已按您的规则对 { $host } 开启（在隐私窗口中无法更改）
       *[off] JavaScript：已按您的规则对 { $host } 关闭（在隐私窗口中无法更改）
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = 显示 Workspace 面板
toolbar-show-panel-named = 显示 Workspace 面板，{ $name }
toolbar-devices-in-use = 正在使用{ $devices }。点击可显示 Workspace 面板。
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] 摄像头
        [microphone] 麦克风
        [screen] 屏幕
        [xr] 虚拟现实设备
       *[serial] 串行设备
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] 摄像头
        [microphone] 麦克风
        [screen] 屏幕
        [xr] 虚拟现实设备
       *[serial] 串行设备
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace 面板
shortcuts-group-favorites = 收藏夹
shortcuts-group-pins = 固定项
shortcuts-group-links = 链接

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = 显示或隐藏 Workspace 面板
shortcuts-previous-workspace = 上一个 Workspace
shortcuts-next-workspace = 下一个 Workspace
shortcuts-new-workspace = 新建 Workspace
shortcuts-move-between-areas = 在地址栏、Workspace 面板和页面之间移动
shortcuts-next-row = 下一行
shortcuts-previous-row = 上一行
shortcuts-first-row = 第一行
shortcuts-last-row = 最后一行
shortcuts-extend-down = 向下扩展选择
shortcuts-extend-up = 向上扩展选择
shortcuts-toggle-selected = 选择或取消选择此行
shortcuts-clear-selection = 清除选择
shortcuts-go-to-row-by-name = 按名称转到某一行
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = 输入名称的开头几个字
shortcuts-open-group = 展开群组
shortcuts-close-group = 收起群组，或转到此行所在的群组
shortcuts-activate-row = 显示标签页，或展开、收起群组
shortcuts-rename = 重命名
shortcuts-close-row = 关闭标签页，或删除群组
shortcuts-move-up = 上移
shortcuts-move-down = 下移
shortcuts-move-into-group = 移入上方的群组
shortcuts-move-out-of-group = 移出所在群组
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Split 中的下一个窗格
shortcuts-previous-pane = Split 中的上一个窗格
shortcuts-move-pane-left = 在 Split 中向左移动窗格
shortcuts-move-pane-right = 在 Split 中向右移动窗格
shortcuts-row-menu = 打开此行的菜单
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = 在 Workspace 面板边缘上调宽或调窄面板

## Favorites' shortcuts

shortcuts-favorite-menu = 在收藏夹菜单中打开某项收藏的菜单
shortcuts-move-between-favorites = 在主页上的收藏之间移动
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = 方向键
shortcuts-move-favorite-left = 在主页上向左移动收藏
shortcuts-move-favorite-right = 在主页上向右移动收藏
shortcuts-add-favorite = 将页面添加到收藏夹
shortcuts-manage-favorites = 管理收藏夹

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = 转到固定项 { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = 在 Quick Peek 中打开链接
shortcuts-toggle-history = 显示或隐藏历史记录
shortcuts-show-history = 显示历史记录
shortcuts-full-screen = 全屏
shortcuts-reader-view = 阅读模式
shortcuts-search-web = 搜索网络
shortcuts-split-tab = 拆分标签页，或向标签页所在的 Split 添加窗格
shortcuts-separate-split = 拆开 Split
shortcuts-toggle-markup = 开始或结束 Markup
shortcuts-copy-clean-address = 复制不含跟踪参数的页面地址
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } 或 { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = 撤销
favorites-menu-redo = 重做
favorites-menu-open = 打开
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = 打开于
favorites-menu-open-window = 在新窗口中打开
favorites-menu-open-private = 在隐私窗口中打开
# Opens every favorite in a folder.
favorites-menu-open-all = 全部打开
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = 固定
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = 移到收藏夹
favorites-menu-pin-here = 固定到此 Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = 显示于
favorites-menu-rename = 重命名
favorites-menu-edit-address = 编辑地址
favorites-menu-delete = 删除
favorites-menu-cut = 剪切
favorites-menu-copy = 复制
favorites-menu-paste = 粘贴
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = 移动到
favorites-menu-move-up = 上移
favorites-menu-move-down = 下移
favorites-menu-move-left = 左移
favorites-menu-move-right = 右移
favorites-menu-sort-by-name = 按名称排序
favorites-menu-new-folder = 新建文件夹
favorites-menu-new-separator = 新建分隔条
favorites-menu-export = 导出…
favorites-menu-manage = 管理收藏夹…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = 重命名…
favorites-menu-edit-address-dialog = 编辑地址…
favorites-menu-new-folder-dialog = 新建文件夹…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = 仅在此设备上
# The folder that holds every favorite.
favorites-menu-root-folder = 收藏夹
favorites-menu-untitled-folder = 未命名文件夹
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = 位于“{ $folder }”中

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
       *[other] 打开 { $count } 个标签页？
    }
favorites-menu-open-tabs-body = 一次打开这么多标签页可能会让 { -brand-short-name } 变慢。
favorites-menu-open-tabs-warn = 打开多个标签页可能让 { -brand-short-name } 变慢时警告我
favorites-menu-open-tabs-confirm = 打开标签页

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = 重命名收藏
favorites-menu-rename-folder-title = 重命名文件夹
favorites-menu-rename-pin-title = 重命名固定项
favorites-menu-rename-pin-folder-title = 重命名固定项文件夹
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = 名称
favorites-menu-rename-confirm = 重命名
favorites-menu-edit-address-title = 编辑地址
# The label of the field for a favorite's address.
favorites-menu-address-field = 地址
favorites-menu-address-invalid = 这不是 { -brand-short-name } 能打开的地址。
favorites-menu-edit-address-confirm = 保存
favorites-menu-delete-folder-title = 删除文件夹“{ $name }”？
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
       *[other] 此文件夹中有 { $count } 项收藏。用此菜单中的“撤销”可以找回这些收藏。
    }
favorites-menu-delete-folder-confirm = 删除文件夹
favorites-menu-new-folder-title = 新建文件夹
favorites-menu-new-pin-folder-title = 新建固定项文件夹
favorites-menu-new-folder-confirm = 创建

## Manage Favorites

favorites-menu-editor-empty = 您还没有添加任何收藏。
favorites-menu-editor-no-matches = 没有与搜索内容匹配的收藏。
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = 新建文件夹
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = 打开
favorites-menu-editor-key-rename = 重命名
favorites-menu-editor-key-delete = 删除
favorites-menu-editor-key-move = 移动
favorites-menu-editor-key-undo = 撤销
favorites-menu-editor-key-close = 关闭
# The dialog's title.
favorites-menu-editor-title = 管理收藏夹
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = 搜索收藏夹
    .aria-label = 搜索收藏夹
# The button that makes a folder.
favorites-menu-editor-new-folder = 新建文件夹
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = 名称
favorites-menu-editor-column-address = 地址
favorites-menu-editor-column-folder = 文件夹
# The list's name.
favorites-menu-editor-tree =
    .aria-label = 收藏夹
favorites-menu-editor-done = 完成

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
       *[other] 已删除 { $favorites } 项收藏
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
       *[other] 已删除 { $folders } 个文件夹
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
       *[other] 已删除 { $separators } 个分隔条
    }
favorites-menu-editor-deleted-favorite-folder =
    已删除 { $favorites ->
       *[other] { $favorites } 项收藏
    }和 { $folders ->
       *[other] { $folders } 个文件夹
    }
favorites-menu-editor-deleted-favorite-separator =
    已删除 { $favorites ->
       *[other] { $favorites } 项收藏
    }和 { $separators ->
       *[other] { $separators } 个分隔条
    }
favorites-menu-editor-deleted-folder-separator =
    已删除 { $folders ->
       *[other] { $folders } 个文件夹
    }和 { $separators ->
       *[other] { $separators } 个分隔条
    }
favorites-menu-editor-deleted-favorite-folder-separator =
    已删除 { $favorites ->
       *[other] { $favorites } 项收藏
    }、{ $folders ->
       *[other] { $folders } 个文件夹
    }和 { $separators ->
       *[other] { $separators } 个分隔条
    }

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = 启用于
extensions-menu-enabled-on-site = 在 { $site } 上启用
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = 固定到工具栏
extensions-menu-unpin = 从工具栏取消固定
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = 固定到工具栏
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = 固定到以下 Workspace 的工具栏
extensions-menu-select-all = 全选
extensions-menu-deselect-all = 取消全选
extensions-menu-view-in-sidebar = 在侧栏中查看
extensions-menu-manage = 管理扩展
extensions-menu-disable = 禁用扩展…
extensions-menu-remove = 移除扩展
extensions-menu-disable-title = 禁用 { $name }？
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } 将从扩展菜单中消失，并且在任何网站上都不再工作。您可以在“设置”›“扩展”中重新开启 { $name }。
extensions-menu-disable-confirm = 禁用

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = 无法查看或更改 { $site } 上的任何内容
extensions-menu-can-one = 可以{ $first }
extensions-menu-can-two = 可以{ $first }，以及{ $second }
extensions-menu-can-three = 可以{ $first }、{ $second }，以及{ $third }
extensions-menu-can-four = 可以{ $first }、{ $second }、{ $third }，以及{ $fourth }
extensions-menu-can-pages = 读取和更改 { $site } 上的页面
extensions-menu-can-requests = 查看 { $site } 上的页面发起的每个连接
extensions-menu-can-block = 查看和拦截 { $site } 上的页面发起的每个连接
extensions-menu-can-cookies = 读取和更改 { $site } 的 Cookie
extensions-menu-can-navigation = 查看您打开了 { $site } 上的哪些页面

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = 在 Quick Peek 中打开链接
# A Peek is a small window of its own.
page-menu-open-link-peek = 在 Peek 中打开链接
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = 在 Workspace 中打开链接
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = 在隔离的标签页中打开链接
page-menu-add-link-favorite = 将链接添加到收藏夹
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = 开始 Markup
page-menu-exit-markup = 结束 Markup

## The Reload button's menu

page-menu-reload = 重新加载
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = 强制重新加载
page-menu-clear-cache-reload = 清除网站缓存并重新加载

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = 隐私 Peek
peek-tag-tooltip = 此 Peek 不在任何 Workspace 中。
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = 此 Peek 不在任何 Workspace 中，如果您连续 { $time }没有使用此 Peek，{ -brand-short-name } 会将此 Peek 移到“历史记录”›“已归档的标签页”。
peek-tag-private-tooltip = 当您关闭打开此隐私 Peek 的隐私窗口时，此隐私 Peek 会随之关闭。
peek-tag-private-tooltip-idle = 当您关闭打开此隐私 Peek 的隐私窗口时，或者您连续 { $time }没有使用此 Peek 时，此隐私 Peek 会关闭。
peek-idle-weeks =
    { $count ->
       *[other] { $count } 周
    }
peek-idle-days =
    { $count ->
       *[other] { $count } 天
    }
peek-idle-hours =
    { $count ->
       *[other] { $count } 小时
    }
peek-idle-minutes =
    { $count ->
       *[other] { $count } 分钟
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = 刚刚
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = 关闭
peek-switcher-close-named = 关闭 { $title }
peek-switcher-close-all = 关闭所有 Peek

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = { $name } Workspace
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = 未命名 Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = 在 { $name } 中打开
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = 在 { $workspace } 中打开
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = 在隐私窗口中打开
peek-open-private-label = 在{ $name }中打开
peek-open-private-name = 隐私窗口
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = 在其他 Workspace 中打开
peek-open-new-window = 在新窗口中打开 ({ $click })
peek-open-in-new-window = 在新窗口中打开 { $workspace }
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = 已隔离：这里的网站看不到其他 Workspace 的登录状态
peek-isolated-hint = 已隔离。您可能需要重新登录。

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = 此页面无法在 { $workspace } 中打开
peek-cant-open-body-signed-in = 此 Peek 使用的是另一个 Workspace 的登录状态，因此页面必须在 { $workspace } 中重新加载，而此页面无法这样加载。
peek-cant-open-body-isolated = { $workspace } 是隔离的，因此页面必须在 { $workspace } 中重新加载，而此页面无法这样加载。
peek-cant-open-body-own-sign-ins = 此 Peek 的页面有独立的登录状态，因此页面必须在 { $workspace } 中重新加载，而此页面无法这样加载。
peek-cant-open-confirm = 确定
peek-reload-title = 在 { $workspace } 中打开？
peek-reload-body-signed-in = 此 Peek 使用的是另一个 Workspace 的登录状态，因此此页面会使用 { $workspace } 的登录状态重新加载，您可能需要重新登录。页面的后退历史和已输入的内容都会丢失。
peek-reload-body-isolated = { $workspace } 是隔离的，因此此页面会使用 { $workspace } 的登录状态重新加载，您可能需要重新登录。页面的后退历史和已输入的内容都会丢失。
peek-reload-body-own-sign-ins = 此 Peek 的页面有独立的登录状态，因此此页面会使用 { $workspace } 的登录状态重新加载，您可能需要重新登录。页面的后退历史和已输入的内容都会丢失。
peek-reload-quiet = 不再提醒我链接会在隔离的 Workspace 中重新加载
peek-reload-confirm = 打开

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking 已在 { $workspace } 中打开此链接
# The button that opens Link Docking's settings.
peek-docked-settings = 设置

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = 复制地址
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = 在 Split 中打开
quick-peek-open-as-tab = 作为标签页打开
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = 关闭 Quick Peek
quick-peek-close-tooltip = 关闭 ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = 来自 { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = 在 Split 中将此页面与此标签页并排显示
quick-peek-split-join = 将此页面添加到此 Split
quick-peek-split-full = Split 视图最多容纳 { $count } 个页面，此 Split 已满
quick-peek-split-pin = 无法创建 Split，因为您打开此 Quick Peek 的页面是固定项

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = 搜索历史记录
# The button that opens the menu of groupings and orders below.
history-group-by = 分组方式
# The name of the switch between the four lists below.
history-lists-label = 显示
history-list-all = 全部
history-list-closed = 已关闭
history-list-archived = 已归档
# Closed tabs that had text typed into their page.
history-list-drafts = 草稿
# The name of the switch between the two scopes below.
history-scope-label = 显示范围
history-scope-this-workspace = 此 Workspace
history-scope-all-workspaces = 所有 Workspace
# The list's name.
history-list-label = 历史记录
# The panel's page's title.
history-panel-title = 历史记录
history-clear-recent = 清除最近的历史记录…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = 清除最近的历史记录

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = 日期
history-group-site = 网站
history-group-date-site = 日期和网站
history-group-none = 无
history-sort-recent = 最近访问
history-sort-visited = 最常访问

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = 草稿
history-mark-closed = 已关闭
history-mark-archived = 已归档
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }，已恢复
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = 已删除的 Workspace

## The list with nothing to show

history-empty-this-workspace = 此 Workspace 中没有历史记录
history-empty-all = 没有历史记录
# Nothing matches the search.
history-empty-matches = 没有匹配项
history-empty-archived = 没有已归档的标签页
history-empty-closed = 没有已关闭的标签页
history-empty-drafts = 没有草稿

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = 重新打开标签页
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = 复制已输入的文字
history-menu-copy-address = 复制地址
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = 复制干净地址
history-menu-delete-closed-tab = 删除已关闭的标签页
history-menu-delete-archived-tab = 删除已归档的标签页
history-menu-delete-page = 删除页面
history-menu-open-here = 在此 Workspace 中打开
history-menu-open-there = 在“{ $name }”中打开
history-menu-open-peek = 在 Peek 中打开
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = 在 Quick Peek 中打开
history-menu-split = 与此标签页并排显示
history-menu-create-markup = 开始 Markup
history-menu-forget-site = 抹去此网站相关数据…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = 清除最近的历史记录
history-clear-data-title = 清除浏览数据
history-clear-on-close-title = { -brand-short-name } 关闭时清除
history-clear-confirm = 清除
history-clear-on-close-confirm = 保存更改
# On the button while the clear runs.
history-clearing = 正在清除…
# The name of the menu of time ranges.
history-clear-range-label = 时间范围
history-clear-cancel = 取消

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = 最近一小时
history-clear-range-two-hours = 最近两小时
history-clear-range-four-hours = 最近四小时
history-clear-range-today = 自 { $time } 起
history-clear-range-everything = 全部

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = 浏览和下载历史
history-clear-history-note = { -brand-short-name } 会忘掉您访问过的网站和下载过的文件。
history-clear-cookies = Cookie 和网站数据
history-clear-cookies-note = 您会退出各网站的登录，购物车也会清空。
history-clear-cache = 临时缓存的文件和页面
history-clear-cache-note = { -brand-short-name } 会删除为加快网站加载而保存的页面和文件副本。
history-clear-forms = 保存的表单信息
history-clear-forms-note = { -brand-short-name } 会忘掉您在表单中输入过的姓名、邮箱地址和其他内容。
history-clear-site-settings = 网站设置
history-clear-site-settings-note = { -brand-short-name } 会将您为网站更改过的权限和设置恢复为默认值。
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } 会将您在此时间范围内为网站更改过的权限和缩放恢复为默认值。除非您选择“全部”，否则其他网站设置会保留。
# A title with how much the clear would free.
history-clear-item-size = { $title }（{ $size } { $unit }）

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = 清除谁的历史记录
history-clear-scope-device = 此设备的历史记录
history-clear-scope-all = 所有设备的历史记录
history-clear-scope-note = 部分历史记录可能仍留在您的其他设备上。
history-clear-everything-warning = { -brand-short-name } 会清除您勾选的所有内容，且清除后无法撤销。

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = 通知
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = 此设备未与您的另一台设备同步
notices-pairing-refused = 来自另一台设备的代码无效。
notices-pairing-stopped = { -brand-short-name } 已停止查找来自另一台设备的代码。
notices-pairing-enter-code = 重新输入代码
notices-pairing-dismiss = 暂不
notices-search-title = 您的搜索引擎已更改
notices-search-engine-removed = { $oldEngine } 在 { -brand-short-name } 中已不可用。现在您使用 { $newEngine } 搜索。
notices-search-settings-reset = { -brand-short-name } 无法读取您的搜索设置。现在您使用 { $newEngine } 搜索。
notices-search-settings = 搜索设置
notices-search-dismiss = 确定
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = 请关闭另一个正在运行的 { -brand-short-name } 以完成更新。
notices-update-other-copy-restart = 仍然更新并重启
notices-update-other-copy-dismiss = 暂不
# The buttons on the notice that an extension was added.
notices-extension-confirm = 确定
notices-extension-pin = 固定到工具栏

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = 历史记录
sidebar-markup-notes = Markup 笔记
sidebar-close = 关闭侧栏
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = 调整侧栏大小

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = 撤销
# The button that closes the message.
undo-dismiss = 关闭
