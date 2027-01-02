# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = 新建标签页
panel-new-group-button = 新建群组
panel-favorites-button = 收藏夹
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = 管理收藏夹…
panel-feedback-button = 发送反馈
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = 调整面板大小
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = “{ $name }”中的标签页
panel-tree-label-no-workspace = 标签页

## What stands where a name would, for a thing with no name

panel-untitled-workspace = 未命名 Workspace
panel-untitled-group = 未命名群组
# The name of a tab that shows a blank page.
panel-new-tab-name = 新标签页

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = 尚无 Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = 已隔离
panel-switcher-label = 当前 Workspace：{ $name }
panel-switcher-label-agent = 当前 Workspace：{ $name }，由 { $agent } 控制

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = 已隔离：这里的网站看不到其他 Workspace 的登录状态
# A Workspace an AI app's agent works in.
panel-workspace-agent = 智能体 Workspace
panel-workspace-elsewhere = 另一个窗口正在显示此 Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }。{ $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
       *[other] { $count } 个标签页
    }
panel-workspaces-agents-caption = 智能体 Workspace
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = 设备 Workspace
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = 刚刚
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = 新建 Workspace…
panel-workspace-open-in-new-window = 在新窗口中打开
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } 或 { $click }
panel-workspace-stop-agent = 停止智能体
panel-workspace-resume-agent = 恢复智能体
panel-workspace-permissions = 权限…
panel-workspace-agent-permissions = { $agent } 的权限…
panel-workspace-edit = 编辑…
panel-workspace-isolate = 隔离 Workspace…
panel-workspace-share = 停止隔离 Workspace…
panel-workspace-delete = 删除 Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = 新建 Workspace…
panel-strip-show = 显示横条
panel-strip-hide = 隐藏横条
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
       *[other] { $app }，{ $count } 个 Workspace
    }
panel-strip-names-all = 显示每个 Workspace 的名称
panel-strip-names-none = 隐藏 Workspace 名称
# A submenu that holds the two entries below.
panel-strip-names-show = 显示 Workspace 名称
panel-strip-names-show-all = 每个 Workspace
panel-strip-names-show-current = 仅当前 Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = 刷新
panel-row-show-hidden = 显示已隐藏的条目
panel-row-open-feed-site = 打开网站
panel-row-back-to-item = 转到原始页面
panel-row-open-in-new-tab = 在新标签页中打开
panel-row-mark-unread = 标为未读
panel-row-add-tab = 新建标签页
panel-row-add-group = 新建群组
panel-row-rename = 重命名
# Removes the name the user gave a tab.
panel-row-clear-label = 移除名称
panel-row-edit = 编辑…
panel-row-duplicate = 复制
panel-row-copy-markdown-link = 复制 Markdown 链接
panel-row-copy-clean-address = 复制干净地址
panel-row-pin = 固定
panel-row-pin-here = 固定到此 Workspace
panel-row-favorite-add = 添加到收藏夹
panel-row-favorite-remove = 从收藏夹移除
panel-row-move-group-to-favorites = 将群组移到收藏夹
panel-row-move-before = 上移
panel-row-move-after = 下移
# A submenu that lists groups.
panel-row-move-to-group = 移到群组
# In the Move to Group submenu: out of every group.
panel-row-no-group = 不在群组中
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = 新建群组…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = 位于“{ $name }”中
panel-row-group-selection = 用所选标签页新建群组
# A submenu that lists Workspaces.
panel-row-move-to-workspace = 移到 Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = 移到 Peek
panel-row-create-split = 创建 Split…
# A submenu that lists splits.
panel-row-add-to-split = 添加到 Split
panel-row-add-tab-to-split = 向 Split 添加标签页…
# Takes a split apart into tabs.
panel-row-separate = 拆开
panel-row-move-pane-left = 向左移动窗格
panel-row-move-pane-right = 向右移动窗格
panel-row-rename-split = 重命名 Split…
panel-row-unload = 休眠
panel-row-keep-loaded = 保持唤醒
panel-row-never-archive = 永不归档
panel-row-isolate-tab = 隔离标签页…
panel-row-share-tab = 停止隔离标签页…
panel-row-archive-tab = 归档标签页
panel-row-archive-split = 归档 Split
panel-row-archive-tabs = 归档标签页
panel-row-close = 关闭
# Closes every page of a split.
panel-row-close-all = 全部关闭
# Closes both pages of a split of two.
panel-row-close-both = 关闭两个页面
panel-row-reopen-tab = 重新打开上次关闭的标签页
panel-row-delete-group = 删除群组…
panel-row-delete-workspace = 删除 Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = 复制标签页
panel-tab-menu-rename = 重命名标签页…
panel-tab-menu-clear-label = 移除标签页名称
panel-tab-menu-pin = 固定标签页
panel-tab-menu-move-pin-to-favorites = 将固定项移到收藏夹
panel-tab-menu-unpin = 取消固定
panel-tab-menu-pin-here = 将标签页固定到此 Workspace
panel-tab-menu-move-before = 上移标签页
panel-tab-menu-move-after = 下移标签页
panel-tab-menu-unload = 让标签页休眠
panel-tab-menu-keep-loaded = 让标签页保持唤醒

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = 刷新
panel-row-back-to-item-tooltip = 转到原始页面
panel-row-new-tab-tooltip = 新建标签页
panel-row-close-tab-tooltip = 关闭标签页 ({ $shortcut })
panel-row-isolated-tooltip = 已隔离：此标签页中的网站看不到您的其他登录状态
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = 无法在此设备上打开
panel-row-described-not-loaded = 未加载
panel-row-described-isolated = 已隔离
panel-row-described-unread = 未读
panel-row-described-you-control = 您正在控制此 Workspace
panel-row-described-agent-controls = 由 { $agent } 控制
panel-row-described-feed = Satellite Feed
panel-row-described-group = 群组
panel-row-described-unread-count = { $count } 条未读
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
       *[other] { $count } 个标签页
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = 仅显示选中的标签页
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }，{ $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split 视图：{ $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = 选择页面
panel-split-pane-choose-tooltip = 新窗格：选择页面

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = 已退出登录
panel-feed-offline = 无法连接
panel-feed-service-error = 服务出错
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = 已退出登录
panel-feed-offline-described = 无法连接
panel-feed-service-error-described = 服务出错
panel-feed-sign-in = 登录
panel-feed-try-again = 重试
panel-feed-updated = { $ago }更新。
panel-feed-updated-just-now = 不到一分钟前更新。
panel-feed-site-sign-in = 请登录此网站以打开其中的条目。
# A feed of a site's posts that has none.
panel-feed-empty-rss = 没有帖子
# Any other feed with no items.
panel-feed-empty = 全部处理完了

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = 新建群组
panel-drop-create-split = 创建 Split
panel-drop-join-split = 加入 Split
panel-drop-merge-splits = 合并 Split
# The split under the pointer is full.
panel-drop-split-full = 最多 { $count } 个页面
panel-drag-tab-count =
    { $count ->
       *[other] { $count } 个标签页
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = 暂停媒体
panel-media-play = 播放媒体
panel-media-mute = 静音
panel-media-unmute = 取消静音
panel-media-pause-named = 暂停“{ $name }”
panel-media-play-named = 播放“{ $name }”
panel-media-mute-named = 将“{ $name }”静音
panel-media-unmute-named = 取消“{ $name }”的静音
# The last line of a tooltip that names three of the tabs.
panel-media-more = 以及另外 { $count } 个
# The card's name.
panel-media-card-label = 正在播放
panel-media-go-to-tab = 转到标签页
panel-media-go-to-tab-named = 转到标签页：{ $name }，{ $place }
panel-media-in-workspace = 在“{ $workspace }”中
# The name of the slider that shows how far the media has played.
panel-media-position-label = 播放位置
panel-media-position-value = { $position } / { $length }
panel-media-picture-in-picture = 画中画观看
panel-media-toggle-pause = 暂停
panel-media-toggle-play = 播放
panel-media-previous = 上一曲
panel-media-next = 下一曲
panel-media-stop = 停止

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = 固定项
# Shown in the row while a tab is dragged over it.
panel-pins-drop = 拖放到此处即可固定
panel-pins-untitled = 未命名固定项
# The name a new pin folder starts with.
panel-pins-untitled-folder = 未命名固定项文件夹
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
       *[other] 另外 { $count } 个固定项
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = 返回“{ $name }”
panel-pins-back-to-saved-page = 返回保存的页面
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = 已隔离
panel-pins-described-isolated = { $description }，已隔离
panel-pins-new-folder = 新建固定项文件夹…
panel-pins-menu-reset = 返回保存的页面
panel-pins-menu-save-current = 将当前页面保存为此固定项
panel-pins-menu-rename = 重命名…
panel-pins-menu-edit-address = 编辑地址…
panel-pins-menu-duplicate = 复制
panel-pins-menu-copy-markdown-link = 复制 Markdown 链接
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = 在以下 Workspace 中显示此固定项
panel-pins-show-folder-in = 在以下 Workspace 中显示此文件夹
panel-pins-show-in-all = 全选
panel-pins-show-in-none = 取消全选
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = 移到固定项文件夹
panel-pins-menu-unload = 休眠
panel-pins-menu-keep-loaded = 保持唤醒
panel-pins-menu-close-page = 关闭页面（保留固定项）
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = 将内容移到固定项行
panel-pins-menu-unpin = 取消固定
panel-pins-menu-move-to-favorites = 移到收藏夹
panel-pins-menu-delete = 删除
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = 新建固定项文件夹
panel-pins-create-folder-name = 名称
panel-pins-create-folder-confirm = 创建
# The three below are shown with an Undo button.
panel-pins-deleted = 已删除固定项“{ $name }”
panel-pins-moved-to-favorites = 已将“{ $name }”移到收藏夹
panel-pins-unpinned = 已取消固定“{ $name }”

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = “{ $workspace }”中最近的标签页
panel-tab-switcher-heading-no-workspace = 最近的标签页
panel-tab-switcher-next = 下一个
panel-tab-switcher-previous = 上一个
panel-tab-switcher-browse = 浏览
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = 松开 { $key } 切换
panel-tab-switcher-switch = 切换
panel-tab-switcher-cancel = 取消
panel-tab-switcher-close-tab = 关闭标签页
panel-tab-switcher-close-both = 关闭两个页面
panel-tab-switcher-close-all = 全部关闭
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = 固定项

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
       *[other] 已关闭 { $count } 个标签页
    }
panel-undo-closed-isolated-tab = 已关闭一个隔离的标签页
panel-undo-closed-typed-page = 已关闭一个您输入过内容的页面
panel-undo-closed-split = 已关闭一个 Split
panel-undo-deleted-group = 已删除群组“{ $name }”
panel-undo-moved-group-to-favorites = 已将群组“{ $name }”移到收藏夹
panel-undo-pinned-group = 已固定群组“{ $name }”
panel-undo-deleted-workspace = 已删除 Workspace“{ $name }”

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = 重命名 Workspace
panel-rename-title-group = 重命名群组
panel-rename-tab-title = 重命名标签页
panel-rename-tab-body = 没有名称的标签页会显示页面的标题。
panel-rename-split-title = 重命名 Split
panel-rename-split-body = 没有名称的 Split 会显示其中各页面的标题。
# The label of a name's text field.
panel-name-field = 名称
panel-rename-confirm = 重命名

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = 新建 Workspace
panel-new-group-title = 新建群组
panel-new-feed-title = 新建 Satellite Feed
panel-edit-title-workspace = 编辑 Workspace
panel-edit-title-group = 编辑群组
panel-edit-title-tab = 编辑标签页
panel-edit-feed-title = 编辑 Satellite Feed
panel-container-create = 创建
panel-container-save = 保存
panel-container-cancel = 取消
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = 隔离此 Workspace
panel-form-isolate-note = 此 Workspace 中的网站有独立的登录状态，看不到您在其他 Workspace 中的登录状态。
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = 归档闲置标签页
panel-form-emoji = 表情符号
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = 添加…
panel-form-name-empty = 名称不能为空。
panel-edit-agent-color-locked = 智能体 Workspace 使用自己的颜色。
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = 使用默认设置（{ $choice }）
panel-form-colors-overridden = { $extension } 正在覆盖这些颜色。透明度仍然有效。
panel-form-color-overridden = { $extension } 正在覆盖此颜色。
panel-form-look-not-saved = 无法保存颜色或表情符号。
panel-form-not-saved = 无法保存您的更改。
panel-delete-workspace-confirm = 删除 Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = 颜色
panel-color-default = { -brand-short-name } 默认
panel-color-custom = 自定义颜色
panel-color-white = 白色
# A color's dark and light swatches.
panel-color-preset-dark = { $color }，深
panel-color-preset-light = { $color }，浅
# The name of the wheel that picks a custom color.
panel-color-wheel-label = 色相和饱和度
panel-color-wheel-value = 色相 { $hue }°，饱和度 { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = 渐变角度
panel-color-gradient = 渐变
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = 起始
panel-color-end = 结束
panel-color-start-label = 起始颜色
panel-color-end-label = 结束颜色
panel-color-add-end = 添加结束颜色
panel-color-remove-end = 移除结束颜色
# A slider that makes the color lighter or darker.
panel-color-shade = 明暗
# The Shade slider's value.
panel-color-shade-dark = 暗 { $percent }%
panel-color-shade-light = 亮 { $percent }%
panel-color-transparency = 透明度
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = 从您的 Omarchy 主题开始
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = 在设置中更改

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } 尚未准备就绪。文件夹没有更改。
panel-folder-key-not-saved = { -brand-short-name } 无法在此设备上保存同步密钥。同步文件夹没有更改。
panel-folder-key-found = { -brand-short-name } 找到了您之前安装时的同步密钥。您的 Workspace 已恢复同步。
panel-folder-not-found = { -brand-short-name } 找不到此文件夹。如果文件夹位于某个驱动器上，请连接该驱动器。
panel-folder-not-reached = { -brand-short-name } 无法访问此文件夹。文件夹可以访问后，{ -brand-short-name } 就会同步。

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = 使用新的同步密钥重新开始？
panel-start-over-body = { -brand-short-name } 会为此设备生成新的同步密钥。其他设备会停止同步，直到您重新添加每台设备。如果此设备上仍有旧的同步密钥，{ -brand-short-name } 会从同步文件夹中删除旧同步密钥的文件。
panel-start-over-confirm = 重新开始
panel-restore-not-a-key = 这段文字不是备份密钥。请检查备份密钥。
panel-restore-no-folder = 请先选择同步文件夹。
panel-restore-unreachable = { -brand-short-name } 无法访问同步文件夹。请在同步文件夹可以访问后重试。
panel-restore-mismatch = 备份密钥与同步文件夹中的 Workspace 不匹配。
panel-restore-done = 您的 Workspace 已恢复并正在同步。

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = 某个智能体
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = 删除 Workspace“{ $name }”？
panel-delete-workspace-body-tabs =
    { $count ->
       *[other] 此 Workspace 中的 { $count } 个标签页也会关闭。
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
       *[other] 此 Workspace 中的 { $count } 个群组也会关闭。
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = 隔离 Workspace“{ $name }”？
panel-isolate-workspace-body = 此 Workspace 中的网站将看不到您在其他 Workspace 中的登录状态。此 Workspace 中的每个标签页都会重新加载，您需要在这里用到的网站上重新登录。
panel-isolate-workspace-confirm = 隔离 Workspace
panel-share-workspace-title = 停止隔离 Workspace“{ $name }”？
panel-share-workspace-body = 此 Workspace 的标签页将与您的其他 Workspace 共享登录状态。此 Workspace 中的每个标签页都会重新加载，仅保存在这里的登录状态和网站数据会被删除。
panel-share-workspace-confirm = 停止隔离
panel-isolate-tab-title = 隔离此标签页？
panel-isolate-tab-body = 隔离的标签页有独立的登录状态，与所在的 Workspace 分开。
panel-isolate-tab-confirm = 隔离
# The name of the three choices below.
panel-isolate-tab-sign-ins = { $site } 的登录状态
panel-isolate-tab-sign-ins-move = 将 { $site } 的登录状态移到此标签页
panel-isolate-tab-sign-ins-copy = 将 { $site } 的登录状态复制到此标签页
panel-isolate-tab-sign-ins-signed-out = 以未登录 { $site } 的状态开始
panel-share-tab-title = 停止隔离此标签页？
panel-share-tab-body = 此标签页会使用您 Workspace 的登录状态重新加载，{ -brand-short-name } 会删除此标签页自己的登录状态和网站数据。
panel-share-tab-confirm = 停止隔离

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] 将此标签页移到“{ $name }”？
       *[other] 将 { $count } 个标签页移到“{ $name }”？
    }
panel-move-across-confirm =
    { $count ->
        [1] 移动
       *[other] 移动标签页
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
       *[other] “{ $name }”是隔离的 Workspace，其中的网站看不到您在其他 Workspace 中的登录状态。标签页会在“{ $name }”中重新加载，您可能需要重新登录。
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] 此标签页将离开隔离的 Workspace，并使用您的登录状态在“{ $name }”中重新加载，您可能需要重新登录。
       *[other] 这 { $count } 个标签页将离开隔离的 Workspace，并使用您的登录状态在“{ $name }”中重新加载，您可能需要重新登录。
    }
panel-move-across-body-separate =
    { $count ->
        [1] 此标签页会在“{ $name }”中重新加载，而“{ $name }”有独立的登录状态。您可能需要重新登录。
       *[other] 这 { $count } 个标签页会在“{ $name }”中重新加载，而“{ $name }”有独立的登录状态。您可能需要重新登录。
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] 将此标签页移交给 { $agent }？
       *[other] 将 { $count } 个标签页移交给 { $agent }？
    }
panel-hand-over-body =
    { $count ->
       *[other] { $agent } 可以读取标签页并在其中操作。
    }
panel-hand-over-warning-kept =
    { $count ->
       *[other] 标签页会保留您的登录状态，因此 { $agent } 可以使用您的登录状态。
    }
panel-hand-over-warning-separate =
    { $count ->
       *[other] 标签页会在一个登录状态独立的 Workspace 中重新加载，因此 { $agent } 无法使用您的登录状态。
    }
panel-hand-over-warning-shared =
    { $count ->
       *[other] 标签页会使用您的登录状态重新加载，因此 { $agent } 可以使用您的登录状态。
    }
panel-hand-over-confirm = 移交
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] 包含您之前在此标签页中访问过的页面
       *[other] 包含您之前在这些标签页中访问过的页面
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] 允许 { $agent } 在此页面所属的网站上读取和添加 Markup 笔记
       *[other] 允许 { $agent } 在这些页面所属的网站上读取和添加 Markup 笔记
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = 删除“{ $name }”？
panel-delete-group-body-tabs =
    { $count ->
        [1] 保留还是关闭其中的标签页？
       *[other] 保留还是关闭其中的 { $count } 个标签页？
    }
panel-delete-group-keep-tabs =
    { $count ->
       *[other] 保留标签页
    }
panel-delete-group-close-tabs =
    { $count ->
       *[other] 关闭标签页
    }
panel-delete-group-body-groups =
    { $count ->
        [1] 保留还是删除其中的群组？
       *[other] 保留还是删除其中的 { $count } 个群组？
    }
panel-delete-group-keep-groups =
    { $count ->
       *[other] 保留群组
    }
panel-delete-group-delete-groups =
    { $count ->
       *[other] 删除群组
    }
panel-delete-group-body-both =
    { $tabs ->
       *[other]
            { $groups ->
               *[other] 保留还是删除其中的 { $tabs } 个标签页和 { $groups } 个群组？
            }
    }
panel-delete-group-keep-all = 全部保留
panel-delete-group-delete-all = 全部删除

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = 此设备正在与您的其他设备同步。
panel-pairing-failed =
    { $verb ->
        [Setup] 设置失败：{ $reason }
        [Restore] 恢复失败：{ $reason }
       *[Join] 加入失败：{ $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } 无法访问您的同步文件夹。
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } 需要访问钥匙串。
        [win] { -brand-short-name } 需要访问 Windows 凭据管理器。
       *[other] { -brand-short-name } 需要使用您的密钥环。
    }
panel-pairing-reason-key-sealed = { -brand-short-name } 无法解锁此设备上保存的同步密钥。
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = 请先选择同步文件夹。
panel-pairing-reason-own-unreadable = { -brand-short-name } 无法读取此设备上的 Workspace。
panel-pairing-try-again = 重试
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = 允许访问
panel-pairing-send-report = 发送报告…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = 同步文件夹中的文件太大，无法同步。
panel-synced-never = 尚未同步
panel-synced-now = 刚刚已同步
panel-synced-minutes =
    { $count ->
       *[other] { $count } 分钟前已同步
    }
panel-synced-hours =
    { $count ->
       *[other] { $count } 小时前已同步
    }
panel-synced-days =
    { $count ->
       *[other] { $count } 天前已同步
    }
panel-last-synced-now = 上次同步：刚刚
panel-last-synced-minutes =
    { $count ->
       *[other] 上次同步：{ $count } 分钟前
    }
panel-last-synced-hours =
    { $count ->
       *[other] 上次同步：{ $count } 小时前
    }
panel-last-synced-days =
    { $count ->
       *[other] 上次同步：{ $count } 天前
    }
panel-sync-syncing = 正在同步…
panel-sync-private-window = 隐私窗口中的标签页不会保存或同步。
# An automated window is one a testing tool drives.
panel-sync-automated-window = 自动化窗口中的标签页不会保存或同步。
# The footer has room for a few words.
panel-sync-footer-stopped = 同步已停止
panel-sync-footer-unreachable = 无法访问同步文件夹
panel-sync-footer-check-devices = 请检查您的设备
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = 关闭
panel-sync-off-title = 同步已关闭
panel-sync-stopped-title = 同步已停止
panel-sync-joining-title = 正在等待同步密钥
panel-sync-folder-missing-title = 找不到 { $name }
panel-sync-folder-missing-title-unnamed = 找不到同步文件夹
panel-sync-folder-gone-title = { $name } 中缺少 { -brand-short-name } 的文件
panel-sync-folder-gone-title-unnamed = 同步文件夹中缺少 { -brand-short-name } 的文件
panel-sync-folder-denied-title = 无法访问同步文件夹
panel-sync-folder-sign-in-title = 无法登录同步文件夹
panel-sync-unpaired-title = 另一台设备正在使用 { $name }
panel-sync-unpaired-title-unnamed = 另一台设备正在使用同步文件夹
panel-sync-newer-title = 无法与另一台设备同步
panel-sync-newer-own-title = 无法同步此设备
panel-sync-clock-ahead-title = { $device } 的时钟快了
panel-sync-clocks-title = 请检查各设备的时钟
panel-sync-key-unreadable-title = 同步需要访问权限
panel-sync-offline-title = 无法访问 { $name }
panel-sync-offline-title-unnamed = 无法访问同步文件夹
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = { -brand-short-name } 的同步助手没有响应

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = 所有打开的窗口都是隐私窗口时，无法更改同步设置
panel-sync-not-ready-title = { -brand-short-name } 打开一个窗口后，才会显示同步设置
# Shown while a sync folder the user chose is set up.
panel-sync-working = 正在设置与 { $name } 的同步…
panel-sync-no-folder-detail = 您的 Workspace 只保存在此设备上。要同步，请选择一个每台设备都能访问的文件夹。
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }。{ $detail }
panel-sync-offline-detail = 您的 Workspace 仍保留在此设备上。{ $name } 可以访问后，{ -brand-short-name } 会恢复同步。
# This device has never synced with the folder.
panel-sync-offline-never-detail = 您的 Workspace 仍保留在此设备上。{ $name } 可以访问后，{ -brand-short-name } 就会同步。
panel-sync-helper-detail = { -brand-short-name } 会继续尝试，在此期间您的 Workspace 仍保留在此设备上。
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = 请连接 { $name } 所在的驱动器，或选择“更改…”，在新位置选取 { $name }。
panel-sync-folder-gone-detail = 如果您移动了 { $name }，请在新位置选择该文件夹。否则，请重新设置 { $name }。
panel-sync-folder-denied-page-title = { -brand-short-name } 无法打开 { $name }
panel-sync-folder-denied-detail = { -brand-short-name } 需要读写 { $name } 的权限。
panel-sync-sign-in-cloud-title = 重新登录 { $service }
panel-sync-sign-in-cloud-detail = { $service } 不再接受 { -brand-short-name } 的登录。在您重新登录 { $service } 之前，此设备无法同步。
panel-sync-sign-in-server-title = { $server } 服务器未接受登录
panel-sync-sign-in-server-detail = 请检查 { $server } 服务器的用户名和密码。
panel-sync-too-large-detail = { $name } 中的文件太大，无法同步。请选择其他文件夹。
panel-sync-key-gone-title = 此设备上的同步已关闭
panel-sync-key-gone-detail = 此设备没有 { $name } 中 Workspace 的同步密钥。您的 Workspace 在此设备上安然无恙。
panel-sync-key-sealed-title = { -brand-short-name } 无法解锁此设备上保存的同步密钥
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] 用于打开 { -brand-short-name } 在此设备上所存内容的钥匙串项目已丢失，或属于另一份 { -brand-short-name }，因此此设备上的同步已关闭。
        [win] 用于打开 { -brand-short-name } 在此设备上所存内容的 Windows 凭据管理器项目已丢失，或属于另一份 { -brand-short-name }，因此此设备上的同步已关闭。
       *[other] 用于打开 { -brand-short-name } 在此设备上所存内容的密钥环项目已丢失，或属于另一份 { -brand-short-name }，因此此设备上的同步已关闭。
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] 同步需要访问钥匙串
        [win] 同步需要访问凭据管理器
       *[other] 同步需要使用密钥环
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] macOS 询问时，请选择“始终允许”。
        [win] 请重试，或重启此设备。
       *[other] 出现提示时，请解锁密钥环。
    }
panel-sync-joining-detail = 此设备需要 { $name } 的同步密钥。
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = 另一台设备使用的是不同的同步密钥。在另一台设备上，前往“设置”›“同步与设备”›“添加设备”。然后在此设备上输入代码。
panel-sync-newer-device-detail = { $device } 运行的 { -brand-short-name } 版本较新，因此此设备无法与 { $device } 同步。请在此设备上更新 { -brand-short-name }。
panel-sync-newer-devices-detail = { $devices } 运行的 { -brand-short-name } 版本较新，因此此设备无法与较新的版本同步。请在此设备上更新 { -brand-short-name }。
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = 另一台设备运行的 { -brand-short-name } 版本较新，因此此设备无法与较新的版本同步。请在此设备上更新 { -brand-short-name }。
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = 此设备上的 Workspace 是由较新版本的 { -brand-short-name } 保存的。请在此设备上更新 { -brand-short-name } 以继续同步。
panel-sync-clock-ahead-detail = 请在 { $device } 上设置正确的时间。
panel-sync-clocks-detail = 请在您的每台设备上检查时钟显示的时间是否正确。

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = 显示详情
panel-sync-now = 立即同步
panel-sync-try-again = 重试
panel-sync-enter-code = 输入代码…
panel-sync-restore = 从备份恢复…
panel-sync-choose-folder = 选择文件夹…
panel-sync-choose-another = 选择其他文件夹…
panel-sync-set-up-again = 重新设置文件夹
panel-sync-sign-in-cloud-action = 登录 { $service }…
panel-sync-edit-connection = 编辑连接…
panel-sync-start-over = 使用新的同步密钥重新开始…
panel-sync-dismiss = 关闭
panel-sync-check-updates = 检查更新…
panel-sync-stop-label = 停止同步
panel-sync-stop-title = 停止与 { $name } 同步？
panel-sync-stop-body = 您的 Workspace 仍保留在此设备上。在您重新选择同步文件夹之前，此设备会停止同步。
panel-sync-stop-body-server = 您的 Workspace 仍保留在此设备上。在您重新选择同步文件夹之前，此设备会停止同步。{ -brand-short-name } 还会忘掉 { $server } 服务器的登录凭据。
panel-sync-stop-body-cloud = 您的 Workspace 仍保留在此设备上。在您重新选择同步文件夹之前，此设备会停止同步。{ -brand-short-name } 还会忘掉 { $service } 的登录凭据。

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = 您的磁盘已满。
panel-local-cause-denied = { -brand-short-name } 没有保存到其配置文件的权限。
panel-local-cause-disk = 您的磁盘有问题。
