# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = 開新分頁
panel-new-group-button = 新增群組
panel-favorites-button = 我的最愛
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = 管理我的最愛…
panel-feedback-button = 送出意見回饋
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = 調整面板大小
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = 「{ $name }」中的分頁
panel-tree-label-no-workspace = 分頁

## What stands where a name would, for a thing with no name

panel-untitled-workspace = 未命名的 Workspace
panel-untitled-group = 未命名的群組
# The name of a tab that shows a blank page.
panel-new-tab-name = 新分頁

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = 還沒有 Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = 已隔離
panel-switcher-label = 目前的 Workspace：{ $name }
panel-switcher-label-agent = 目前的 Workspace：{ $name }，由 { $agent } 控制

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = 已隔離：這裡的網站看不到其他 Workspace 的登入狀態
# A Workspace an AI app's agent works in.
panel-workspace-agent = 代理程式的 Workspace
panel-workspace-elsewhere = 另一個視窗正在顯示此 Workspace
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }。{ $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count = { $count } 個分頁
panel-workspaces-agents-caption = 代理程式的 Workspace
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = 裝置的 Workspace
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = 剛剛
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = 新增 Workspace…
panel-workspace-open-in-new-window = 用新視窗開啟
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } 或 { $click }
panel-workspace-stop-agent = 停止代理程式
panel-workspace-resume-agent = 繼續代理程式
panel-workspace-permissions = 權限…
panel-workspace-agent-permissions = { $agent } 的權限…
panel-workspace-edit = 編輯…
panel-workspace-isolate = 隔離 Workspace…
panel-workspace-share = 停止隔離 Workspace…
panel-workspace-delete = 刪除 Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = 新增 Workspace…
panel-strip-show = 顯示 Workspace 列
panel-strip-hide = 隱藏 Workspace 列
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label = { $app }，{ $count } 個 Workspace
panel-strip-names-all = 顯示每個 Workspace 的名稱
panel-strip-names-none = 隱藏 Workspace 名稱
# A submenu that holds the two entries below.
panel-strip-names-show = 顯示 Workspace 名稱
panel-strip-names-show-all = 每個 Workspace
panel-strip-names-show-current = 目前的 Workspace

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = 重新整理
panel-row-show-hidden = 顯示隱藏的項目
panel-row-open-feed-site = 開啟網站
panel-row-back-to-item = 前往原始頁面
panel-row-open-in-new-tab = 用新分頁開啟
panel-row-mark-unread = 標為未讀
panel-row-add-tab = 開新分頁
panel-row-add-group = 新增群組
panel-row-rename = 重新命名
# Removes the name the user gave a tab.
panel-row-clear-label = 移除名稱
panel-row-edit = 編輯…
panel-row-duplicate = 複製一份
panel-row-copy-markdown-link = 複製 Markdown 鏈結
panel-row-copy-clean-address = 複製乾淨網址
panel-row-pin = 釘選
panel-row-pin-here = 釘選到此 Workspace
panel-row-favorite-add = 加入我的最愛
panel-row-favorite-remove = 從我的最愛移除
panel-row-move-group-to-favorites = 將群組移到我的最愛
panel-row-move-before = 上移
panel-row-move-after = 下移
# A submenu that lists groups.
panel-row-move-to-group = 移到群組
# In the Move to Group submenu: out of every group.
panel-row-no-group = 不放入群組
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = 新增群組…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = 位於「{ $name }」
panel-row-group-selection = 用選取的項目新增群組
# A submenu that lists Workspaces.
panel-row-move-to-workspace = 移到 Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = 移到 Peek
panel-row-create-split = 建立 Split…
# A submenu that lists splits.
panel-row-add-to-split = 加入 Split
panel-row-add-tab-to-split = 將分頁加入 Split…
# Takes a split apart into tabs.
panel-row-separate = 拆開
panel-row-move-pane-left = 將窗格左移
panel-row-move-pane-right = 將窗格右移
panel-row-rename-split = 重新命名 Split…
panel-row-unload = 休眠
panel-row-keep-loaded = 保持喚醒
panel-row-never-archive = 永不封存
panel-row-isolate-tab = 隔離分頁…
panel-row-share-tab = 停止隔離分頁…
panel-row-archive-tab = 封存分頁
panel-row-archive-split = 封存 Split
panel-row-archive-tabs = 封存分頁
panel-row-close = 關閉
# Closes every page of a split.
panel-row-close-all = 全部關閉
# Closes both pages of a split of two.
panel-row-close-both = 關閉兩者
panel-row-reopen-tab = 回復上次關閉的分頁
panel-row-delete-group = 刪除群組…
panel-row-delete-workspace = 刪除 Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = 複製分頁
panel-tab-menu-rename = 重新命名分頁…
panel-tab-menu-clear-label = 移除分頁名稱
panel-tab-menu-pin = 釘選分頁
panel-tab-menu-move-pin-to-favorites = 將釘選項目移到我的最愛
panel-tab-menu-unpin = 取消釘選
panel-tab-menu-pin-here = 將分頁釘選到此 Workspace
panel-tab-menu-move-before = 將分頁上移
panel-tab-menu-move-after = 將分頁下移
panel-tab-menu-unload = 讓分頁休眠
panel-tab-menu-keep-loaded = 讓分頁保持喚醒

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = 重新整理
panel-row-back-to-item-tooltip = 前往原始頁面
panel-row-new-tab-tooltip = 開新分頁
panel-row-close-tab-tooltip = 關閉分頁（{ $shortcut }）
panel-row-isolated-tooltip = 已隔離：此分頁中的網站看不到您其他的登入狀態
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = 無法在此裝置上開啟
panel-row-described-not-loaded = 未載入
panel-row-described-isolated = 已隔離
panel-row-described-unread = 未讀
panel-row-described-you-control = 您正在控制此 Workspace
panel-row-described-agent-controls = 由 { $agent } 控制
panel-row-described-feed = Satellite Feed
panel-row-described-group = 群組
panel-row-described-unread-count = { $count } 則未讀
# How many tabs a collapsed group holds.
panel-row-described-tabs = { $count } 個分頁
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = 只顯示選取的分頁
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }，{ $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split 畫面：{ $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = 選擇頁面
panel-split-pane-choose-tooltip = 新窗格：選擇頁面

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = 已登出
panel-feed-offline = 無法連線
panel-feed-service-error = 服務發生錯誤
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = 已登出
panel-feed-offline-described = 無法連線
panel-feed-service-error-described = 服務發生錯誤
panel-feed-sign-in = 登入
panel-feed-try-again = 重試
panel-feed-updated = 更新於 { $ago }。
panel-feed-updated-just-now = 不到一分鐘前更新。
panel-feed-site-sign-in = 請登入此網站以開啟其中的項目。
# A feed of a site's posts that has none.
panel-feed-empty-rss = 沒有文章
# Any other feed with no items.
panel-feed-empty = 全部處理完了

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = 新增群組
panel-drop-create-split = 建立 Split
panel-drop-join-split = 加入 Split
panel-drop-merge-splits = 合併 Split
# The split under the pointer is full.
panel-drop-split-full = 最多 { $count } 個頁面
panel-drag-tab-count = { $count } 個分頁

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = 暫停媒體
panel-media-play = 播放媒體
panel-media-mute = 靜音
panel-media-unmute = 取消靜音
panel-media-pause-named = 暫停「{ $name }」
panel-media-play-named = 播放「{ $name }」
panel-media-mute-named = 將「{ $name }」靜音
panel-media-unmute-named = 取消「{ $name }」的靜音
# The last line of a tooltip that names three of the tabs.
panel-media-more = 與另外 { $count } 個
# The card's name.
panel-media-card-label = 正在播放
panel-media-go-to-tab = 前往分頁
panel-media-go-to-tab-named = 前往分頁：{ $name }，{ $place }
panel-media-in-workspace = 位於「{ $workspace }」
# The name of the slider that shows how far the media has played.
panel-media-position-label = 播放位置
panel-media-position-value = { $position } / { $length }
panel-media-picture-in-picture = 以子母畫面觀看
panel-media-toggle-pause = 暫停
panel-media-toggle-play = 播放
panel-media-previous = 上一首
panel-media-next = 下一首
panel-media-stop = 停止

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = 釘選項目
# Shown in the row while a tab is dragged over it.
panel-pins-drop = 放開即可釘選
panel-pins-untitled = 未命名的釘選項目
# The name a new pin folder starts with.
panel-pins-untitled-folder = 未命名的釘選資料夾
# The tile that stands for the pins the row has no room to show.
panel-pins-more = 還有 { $count } 個釘選項目
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = 回到「{ $name }」
panel-pins-back-to-saved-page = 回到儲存的頁面
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = 已隔離
panel-pins-described-isolated = { $description }，已隔離
panel-pins-new-folder = 新增釘選資料夾…
panel-pins-menu-reset = 回到儲存的頁面
panel-pins-menu-save-current = 將目前頁面儲存為此釘選項目
panel-pins-menu-rename = 重新命名…
panel-pins-menu-edit-address = 編輯網址…
panel-pins-menu-duplicate = 複製一份
panel-pins-menu-copy-markdown-link = 複製 Markdown 鏈結
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = 顯示釘選項目的 Workspace
panel-pins-show-folder-in = 顯示資料夾的 Workspace
panel-pins-show-in-all = 全選
panel-pins-show-in-none = 取消全選
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = 移到釘選資料夾
panel-pins-menu-unload = 休眠
panel-pins-menu-keep-loaded = 保持喚醒
panel-pins-menu-close-page = 關閉頁面（保留釘選項目）
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = 將內容移到釘選列
panel-pins-menu-unpin = 取消釘選
panel-pins-menu-move-to-favorites = 移到我的最愛
panel-pins-menu-delete = 刪除
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = 建立釘選資料夾
panel-pins-create-folder-name = 名稱
panel-pins-create-folder-confirm = 建立
# The three below are shown with an Undo button.
panel-pins-deleted = 已刪除釘選項目「{ $name }」
panel-pins-moved-to-favorites = 已將「{ $name }」移到我的最愛
panel-pins-unpinned = 已取消釘選「{ $name }」

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = 「{ $workspace }」中最近的分頁
panel-tab-switcher-heading-no-workspace = 最近的分頁
panel-tab-switcher-next = 下一個
panel-tab-switcher-previous = 上一個
panel-tab-switcher-browse = 瀏覽
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = 放開 { $key } 切換
panel-tab-switcher-switch = 切換
panel-tab-switcher-cancel = 取消
panel-tab-switcher-close-tab = 關閉分頁
panel-tab-switcher-close-both = 關閉兩者
panel-tab-switcher-close-all = 全部關閉
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = 釘選項目

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs = 已關閉 { $count } 個分頁
panel-undo-closed-isolated-tab = 已關閉一個隔離的分頁
panel-undo-closed-typed-page = 已關閉一個您輸入過內容的頁面
panel-undo-closed-split = 已關閉一個 Split
panel-undo-deleted-group = 已刪除群組「{ $name }」
panel-undo-moved-group-to-favorites = 已將群組「{ $name }」移到我的最愛
panel-undo-pinned-group = 已釘選群組「{ $name }」
panel-undo-deleted-workspace = 已刪除 Workspace「{ $name }」

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = 重新命名 Workspace
panel-rename-title-group = 重新命名群組
panel-rename-tab-title = 重新命名分頁
panel-rename-tab-body = 沒有名稱的分頁會顯示頁面的標題。
panel-rename-split-title = 重新命名 Split
panel-rename-split-body = 沒有名稱的 Split 會顯示其中各頁面的標題。
# The label of a name's text field.
panel-name-field = 名稱
panel-rename-confirm = 重新命名

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = 新增 Workspace
panel-new-group-title = 新增群組
panel-new-feed-title = 新增 Satellite Feed
panel-edit-title-workspace = 編輯 Workspace
panel-edit-title-group = 編輯群組
panel-edit-title-tab = 編輯分頁
panel-edit-feed-title = 編輯 Satellite Feed
panel-container-create = 建立
panel-container-save = 儲存
panel-container-cancel = 取消
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = 隔離此 Workspace
panel-form-isolate-note = 此 Workspace 中的網站有自己的登入狀態，看不到您在其他 Workspace 的登入狀態。
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = 封存閒置分頁
panel-form-emoji = 表情符號
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = 新增…
panel-form-name-empty = 名稱不能空白。
panel-edit-agent-color-locked = 代理程式的 Workspace 會保留自己的色彩。
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = 使用預設值（{ $choice }）
panel-form-colors-overridden = { $extension } 正在覆蓋這些色彩。透明度仍然有效。
panel-form-color-overridden = { $extension } 正在覆蓋此色彩。
panel-form-look-not-saved = 無法儲存色彩或表情符號。
panel-form-not-saved = 無法儲存您的變更。
panel-delete-workspace-confirm = 刪除 Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = 色彩
panel-color-default = { -brand-short-name } 預設
panel-color-custom = 自訂色彩
panel-color-white = 白色
# A color's dark and light swatches.
panel-color-preset-dark = { $color }，深
panel-color-preset-light = { $color }，淺
# The name of the wheel that picks a custom color.
panel-color-wheel-label = 色相與強度
panel-color-wheel-value = 色相 { $hue }°，強度 { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = 漸層角度
panel-color-gradient = 漸層
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = 起點
panel-color-end = 終點
panel-color-start-label = 起點色彩
panel-color-end-label = 終點色彩
panel-color-add-end = 新增終點色彩
panel-color-remove-end = 移除終點色彩
# A slider that makes the color lighter or darker.
panel-color-shade = 明暗
# The Shade slider's value.
panel-color-shade-dark = 暗 { $percent }%
panel-color-shade-light = 亮 { $percent }%
panel-color-transparency = 透明度
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = 從您的 Omarchy 佈景主題開始
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = 在設定中變更

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } 還沒準備好。資料夾沒有變更。
panel-folder-key-not-saved = { -brand-short-name } 無法在此裝置上儲存同步金鑰。同步資料夾沒有變更。
panel-folder-key-found = { -brand-short-name } 找到了您先前安裝時的同步金鑰。您的 Workspace 已恢復同步。
panel-folder-not-found = { -brand-short-name } 找不到資料夾。如果資料夾位於磁碟上，請連接該磁碟。
panel-folder-not-reached = { -brand-short-name } 無法連上資料夾。資料夾可以連上後，{ -brand-short-name } 就會同步。

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = 要用新的同步金鑰重新開始嗎？
panel-start-over-body = { -brand-short-name } 會為此裝置建立新的同步金鑰。其他裝置會停止同步，直到您重新加入每一台裝置。如果此裝置還有舊的同步金鑰，{ -brand-short-name } 會從同步資料夾刪除舊同步金鑰的檔案。
panel-start-over-confirm = 重新開始
panel-restore-not-a-key = 這段文字不是備份金鑰。請檢查備份金鑰。
panel-restore-no-folder = 請先選擇同步資料夾。
panel-restore-unreachable = { -brand-short-name } 無法連上同步資料夾。請等同步資料夾可以連上後再試一次。
panel-restore-mismatch = 備份金鑰與同步資料夾中的 Workspace 不相符。
panel-restore-done = 您的 Workspace 已還原，並正在同步。

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = 某個代理程式
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = 要刪除 Workspace「{ $name }」嗎？
panel-delete-workspace-body-tabs = 此 Workspace 中的 { $count } 個分頁也會關閉。
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups = 此 Workspace 中的 { $count } 個群組也會關閉。

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = 要隔離 Workspace「{ $name }」嗎？
panel-isolate-workspace-body = 此 Workspace 中的網站將看不到您在其他 Workspace 的登入狀態。此 Workspace 的每個分頁都會重新載入，您需要重新登入在這裡使用的網站。
panel-isolate-workspace-confirm = 隔離 Workspace
panel-share-workspace-title = 要停止隔離 Workspace「{ $name }」嗎？
panel-share-workspace-body = 此 Workspace 的分頁將與您的其他 Workspace 共用登入狀態。此 Workspace 的每個分頁都會重新載入，只保存在這裡的登入狀態與網站資料會被刪除。
panel-share-workspace-confirm = 停止隔離
panel-isolate-tab-title = 要隔離此分頁嗎？
panel-isolate-tab-body = 隔離的分頁會將登入狀態與 Workspace 分開保存。
panel-isolate-tab-confirm = 隔離
# The name of the three choices below.
panel-isolate-tab-sign-ins = { $site } 的登入狀態
panel-isolate-tab-sign-ins-move = 將 { $site } 的登入狀態移到此分頁
panel-isolate-tab-sign-ins-copy = 將 { $site } 的登入狀態複製到此分頁
panel-isolate-tab-sign-ins-signed-out = 以登出 { $site } 的狀態開始
panel-share-tab-title = 要停止隔離此分頁嗎？
panel-share-tab-body = 此分頁會以 Workspace 的登入狀態重新載入，{ -brand-short-name } 會刪除此分頁自己的登入狀態與網站資料。
panel-share-tab-confirm = 停止隔離

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] 要將此分頁移到「{ $name }」嗎？
       *[other] 要將 { $count } 個分頁移到「{ $name }」嗎？
    }
panel-move-across-confirm =
    { $count ->
        [1] 移動
       *[other] 移動分頁
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
       *[other] 「{ $name }」是隔離的 Workspace，其中的網站看不到您在其他 Workspace 的登入狀態。分頁會在「{ $name }」中重新載入，您可能需要重新登入。
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] 此分頁將離開隔離的 Workspace，並在「{ $name }」中以您的登入狀態重新載入，您可能需要重新登入。
       *[other] 這 { $count } 個分頁將離開隔離的 Workspace，並在「{ $name }」中以您的登入狀態重新載入，您可能需要重新登入。
    }
panel-move-across-body-separate =
    { $count ->
        [1] 此分頁會在「{ $name }」中重新載入，而「{ $name }」有另外的登入狀態。您可能需要重新登入。
       *[other] 這 { $count } 個分頁會在「{ $name }」中重新載入，而「{ $name }」有另外的登入狀態。您可能需要重新登入。
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] 要將此分頁交給 { $agent } 嗎？
       *[other] 要將 { $count } 個分頁交給 { $agent } 嗎？
    }
panel-hand-over-body =
    { $count ->
       *[other] { $agent } 可以讀取分頁並在其中操作。
    }
panel-hand-over-warning-kept =
    { $count ->
       *[other] 分頁會保留您的登入狀態，所以 { $agent } 可以使用這些登入狀態。
    }
panel-hand-over-warning-separate =
    { $count ->
       *[other] 分頁會在登入狀態另外保存的 Workspace 中重新載入，所以 { $agent } 無法使用您的登入狀態。
    }
panel-hand-over-warning-shared =
    { $count ->
       *[other] 分頁會以您的登入狀態重新載入，所以 { $agent } 可以使用這些登入狀態。
    }
panel-hand-over-confirm = 交給代理程式
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] 包含您先前在此分頁造訪過的頁面
       *[other] 包含您先前在這些分頁造訪過的頁面
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] 允許 { $agent } 在此頁面的網站上讀取與新增 Markup 筆記
       *[other] 允許 { $agent } 在這些頁面的網站上讀取與新增 Markup 筆記
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = 要刪除「{ $name }」嗎？
panel-delete-group-body-tabs =
    { $count ->
        [1] 保留或關閉其中的分頁。
       *[other] 保留或關閉其中的 { $count } 個分頁。
    }
panel-delete-group-keep-tabs =
    { $count ->
       *[other] 保留分頁
    }
panel-delete-group-close-tabs =
    { $count ->
       *[other] 關閉分頁
    }
panel-delete-group-body-groups =
    { $count ->
        [1] 保留或刪除其中的群組。
       *[other] 保留或刪除其中的 { $count } 個群組。
    }
panel-delete-group-keep-groups =
    { $count ->
       *[other] 保留群組
    }
panel-delete-group-delete-groups =
    { $count ->
       *[other] 刪除群組
    }
panel-delete-group-body-both = 保留或刪除其中的 { $tabs } 個分頁與 { $groups } 個群組。
panel-delete-group-keep-all = 全部保留
panel-delete-group-delete-all = 全部刪除

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = 此裝置正在與您的其他裝置同步。
panel-pairing-failed =
    { $verb ->
        [Setup] 設定失敗：{ $reason }
        [Restore] 還原失敗：{ $reason }
       *[Join] 加入失敗：{ $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } 無法連上您的同步資料夾。
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } 需要取用鑰匙圈。
        [win] { -brand-short-name } 需要存取 Windows 認證管理員。
       *[other] { -brand-short-name } 需要您的鑰匙圈。
    }
panel-pairing-reason-key-sealed = { -brand-short-name } 無法解鎖此裝置上儲存的同步金鑰。
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = 請先選擇同步資料夾。
panel-pairing-reason-own-unreadable = { -brand-short-name } 無法讀取此裝置上的 Workspace。
panel-pairing-try-again = 重試
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = 允許存取
panel-pairing-send-report = 傳送報告…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = 同步資料夾中的檔案太大，無法同步。
panel-synced-never = 尚未同步
panel-synced-now = 剛剛同步
panel-synced-minutes = { $count } 分鐘前同步
panel-synced-hours = { $count } 小時前同步
panel-synced-days = { $count } 天前同步
panel-last-synced-now = 上次同步：剛剛
panel-last-synced-minutes = 上次同步：{ $count } 分鐘前
panel-last-synced-hours = 上次同步：{ $count } 小時前
panel-last-synced-days = 上次同步：{ $count } 天前
panel-sync-syncing = 同步中…
panel-sync-private-window = 隱私視窗中的分頁不會儲存或同步。
# An automated window is one a testing tool drives.
panel-sync-automated-window = 自動化視窗中的分頁不會儲存或同步。
# The footer has room for a few words.
panel-sync-footer-stopped = 同步已停止
panel-sync-footer-unreachable = 無法連上同步資料夾
panel-sync-footer-check-devices = 請檢查您的裝置
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = 關閉
panel-sync-off-title = 同步已關閉
panel-sync-stopped-title = 同步已停止
panel-sync-joining-title = 正在等待同步金鑰
panel-sync-folder-missing-title = 找不到 { $name }
panel-sync-folder-missing-title-unnamed = 找不到同步資料夾
panel-sync-folder-gone-title = { $name } 中缺少 { -brand-short-name } 的檔案
panel-sync-folder-gone-title-unnamed = 同步資料夾中缺少 { -brand-short-name } 的檔案
panel-sync-folder-denied-title = 無法存取同步資料夾
panel-sync-folder-sign-in-title = 無法登入同步資料夾
panel-sync-unpaired-title = 另一台裝置正在使用 { $name }
panel-sync-unpaired-title-unnamed = 另一台裝置正在使用同步資料夾
panel-sync-newer-title = 無法與另一台裝置同步
panel-sync-newer-own-title = 無法同步此裝置
panel-sync-clock-ahead-title = { $device } 的時鐘太快
panel-sync-clocks-title = 請檢查您裝置的時鐘
panel-sync-key-unreadable-title = 同步需要存取權限
panel-sync-offline-title = 無法連上 { $name }
panel-sync-offline-title-unnamed = 無法連上同步資料夾
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = { -brand-short-name } 的同步輔助程式沒有回應

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = 所有開啟的視窗都是隱私視窗時，無法變更同步設定
panel-sync-not-ready-title = { -brand-short-name } 開啟視窗後才會顯示同步設定
# Shown while a sync folder the user chose is set up.
panel-sync-working = 正在設定與 { $name } 的同步…
panel-sync-no-folder-detail = 您的 Workspace 只在此裝置上。若要同步，請選擇每台裝置都能連上的資料夾。
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }。{ $detail }
panel-sync-offline-detail = 您的 Workspace 會留在此裝置上。{ $name } 可以連上後，{ -brand-short-name } 就會恢復同步。
# This device has never synced with the folder.
panel-sync-offline-never-detail = 您的 Workspace 會留在此裝置上。{ $name } 可以連上後，{ -brand-short-name } 就會同步。
panel-sync-helper-detail = { -brand-short-name } 持續重試期間，您的 Workspace 會留在此裝置上。
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = 請連接存放 { $name } 的磁碟，或選擇「變更…」到新位置選擇 { $name }。
panel-sync-folder-gone-detail = 如果您移動了 { $name }，請到新位置選擇該資料夾。否則請重新設定 { $name }。
panel-sync-folder-denied-page-title = { -brand-short-name } 無法開啟 { $name }
panel-sync-folder-denied-detail = { -brand-short-name } 需要讀取與寫入 { $name } 的權限。
panel-sync-sign-in-cloud-title = 請重新登入 { $service }
panel-sync-sign-in-cloud-detail = { $service } 已不再接受 { -brand-short-name } 的登入。在您重新登入 { $service } 之前，此裝置無法同步。
panel-sync-sign-in-server-title = { $server } 伺服器不接受登入
panel-sync-sign-in-server-detail = 請檢查 { $server } 伺服器的使用者名稱與密碼。
panel-sync-too-large-detail = { $name } 中的檔案太大，無法同步。請選擇其他資料夾。
panel-sync-key-gone-title = 此裝置的同步已關閉
panel-sync-key-gone-detail = 此裝置沒有 { $name } 中 Workspace 的同步金鑰。您的 Workspace 在此裝置上安全無虞。
panel-sync-key-sealed-title = { -brand-short-name } 無法解鎖此裝置上儲存的同步金鑰
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] 用來開啟 { -brand-short-name } 在此裝置上所存資料的鑰匙圈項目不見了，或屬於另一份 { -brand-short-name }，所以此裝置的同步已關閉。
        [win] 用來開啟 { -brand-short-name } 在此裝置上所存資料的 Windows 認證管理員項目不見了，或屬於另一份 { -brand-short-name }，所以此裝置的同步已關閉。
       *[other] 用來開啟 { -brand-short-name } 在此裝置上所存資料的鑰匙圈項目不見了，或屬於另一份 { -brand-short-name }，所以此裝置的同步已關閉。
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] 同步需要取用鑰匙圈
        [win] 同步需要存取認證管理員
       *[other] 同步需要鑰匙圈
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] macOS 詢問時請選擇「永遠允許」。
        [win] 請再試一次，或重新啟動此裝置。
       *[other] 系統詢問時請解鎖鑰匙圈。
    }
panel-sync-joining-detail = 此裝置需要 { $name } 的同步金鑰。
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = 另一台裝置使用不同的同步金鑰。請在另一台裝置上前往「設定」›「同步與裝置」›「新增裝置」，再到此裝置輸入代碼。
panel-sync-newer-device-detail = { $device } 執行的 { -brand-short-name } 版本較新，所以此裝置無法與 { $device } 同步。請更新此裝置上的 { -brand-short-name }。
panel-sync-newer-devices-detail = { $devices } 執行的 { -brand-short-name } 版本較新，所以此裝置無法與較新的版本同步。請更新此裝置上的 { -brand-short-name }。
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = 另一台裝置執行的 { -brand-short-name } 版本較新，所以此裝置無法與較新的版本同步。請更新此裝置上的 { -brand-short-name }。
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = 此裝置上的 Workspace 是由較新版的 { -brand-short-name } 儲存的。請更新此裝置上的 { -brand-short-name } 以繼續同步。
panel-sync-clock-ahead-detail = 請在 { $device } 上設定正確的時間。
panel-sync-clocks-detail = 請在您的每台裝置上確認時鐘顯示正確的時間。

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = 顯示詳細資訊
panel-sync-now = 立刻同步
panel-sync-try-again = 重試
panel-sync-enter-code = 輸入代碼…
panel-sync-restore = 從備份還原…
panel-sync-choose-folder = 選擇資料夾…
panel-sync-choose-another = 選擇其他資料夾…
panel-sync-set-up-again = 重新設定資料夾
panel-sync-sign-in-cloud-action = 登入 { $service }…
panel-sync-edit-connection = 編輯連線…
panel-sync-start-over = 用新的同步金鑰重新開始…
panel-sync-dismiss = 關閉
panel-sync-check-updates = 檢查更新…
panel-sync-stop-label = 停止同步
panel-sync-stop-title = 要停止與 { $name } 同步嗎？
panel-sync-stop-body = 您的 Workspace 會留在此裝置上。在您重新選擇同步資料夾之前，此裝置會停止同步。
panel-sync-stop-body-server = 您的 Workspace 會留在此裝置上。在您重新選擇同步資料夾之前，此裝置會停止同步。{ -brand-short-name } 也會忘記 { $server } 伺服器的登入資料。
panel-sync-stop-body-cloud = 您的 Workspace 會留在此裝置上。在您重新選擇同步資料夾之前，此裝置會停止同步。{ -brand-short-name } 也會忘記 { $service } 的登入資料。

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = 您的磁碟已滿。
panel-local-cause-denied = { -brand-short-name } 沒有儲存到設定檔的權限。
panel-local-cause-disk = 您的磁碟有問題。
