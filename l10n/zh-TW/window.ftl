# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = 新增 Peek 視窗
menubar-launcher = Launcher…
menubar-restore-backup = 從備份還原 Workspace…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = 進入 Zero-G
menubar-exit-zero-g = 離開 Zero-G
menubar-card = 您的 { -brand-short-name } 卡片
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = 新增 Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = 隱藏 Workspace 面板
menubar-show-panel = 顯示 Workspace 面板
menubar-previous-workspace = 上一個 Workspace
menubar-next-workspace = 下一個 Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = 我的最愛
menubar-favorites-accesskey = a
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = 加入我的最愛
menubar-remove-from-favorites = 從我的最愛移除
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = 封存
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = 分頁
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = 回復上次關閉的分頁
menubar-copy-address = 複製網址
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = 複製乾淨網址
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = 開始 Markup
menubar-exit-markup = 結束 Markup
menubar-take-screenshot = 拍攝畫面擷圖
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = 擴充套件
menubar-extensions-accesskey = E
menubar-battery-saver = 省電模式
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } 文件
menubar-documentation-accesskey = D
menubar-send-feedback = 送出意見回饋…
menubar-reddit = Reddit 上的 { -brand-short-name }
menubar-bluesky = Bluesky 上的 { -brand-short-name }
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = 更多選單

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = 工具列
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = 已釘選的擴充套件
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = 顯示或隱藏 Workspace
# The mark a private window shows.
toolbar-private-badge = 隱私
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = 裝置
toolbar-media = 影片與音訊
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = 網站設定
toolbar-translate = 翻譯
toolbar-reader-view = 閱讀畫面
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = 進入閱讀畫面
toolbar-reader-view-close = 關閉閱讀畫面
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = 我的最愛
toolbar-favorite-add = 加入我的最愛
toolbar-favorite-remove = 從我的最愛移除
toolbar-split-view = Split 畫面
toolbar-battery-saver = 省電模式
toolbar-history = 瀏覽紀錄
toolbar-downloads = 下載
toolbar-notices = 提示
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = 更多工具

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = 視窗
toolbar-set-navigation = 導覽
toolbar-set-private-window = 隱私視窗
toolbar-set-privacy = 隱私權與安全性
toolbar-set-address = 網址
toolbar-set-site-controls = 網站控制項
toolbar-set-page = 頁面
toolbar-set-more-tools = 更多工具
toolbar-set-battery-saver = 省電模式
toolbar-set-extensions = 擴充套件
toolbar-set-split-view = Split 畫面
toolbar-set-records = 下載與瀏覽紀錄

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript（只能用於網站）
toolbar-javascript-site =
    { $state ->
        [on] JavaScript：已開啟。點擊即可為此網站關閉 JavaScript 並重新載入。
       *[off] JavaScript：已關閉。點擊即可為此網站開啟 JavaScript 並重新載入。
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript：已開啟。點擊即可為 { $host } 關閉 JavaScript 並重新載入。
       *[off] JavaScript：已關閉。點擊即可為 { $host } 開啟 JavaScript 並重新載入。
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript：依您的規則在此網站開啟。點擊即可關閉 JavaScript 並重新載入。
       *[off] JavaScript：依您的規則在此網站關閉。點擊即可開啟 JavaScript 並重新載入。
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript：依您的規則在 { $host } 開啟。點擊即可關閉 JavaScript 並重新載入。
       *[off] JavaScript：依您的規則在 { $host } 關閉。點擊即可開啟 JavaScript 並重新載入。
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript：已開啟（無法在隱私視窗中變更）
       *[off] JavaScript：已關閉（無法在隱私視窗中變更）
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript：依您的規則在此網站開啟（無法在隱私視窗中變更）
       *[off] JavaScript：依您的規則在此網站關閉（無法在隱私視窗中變更）
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript：依您的規則在 { $host } 開啟（無法在隱私視窗中變更）
       *[off] JavaScript：依您的規則在 { $host } 關閉（無法在隱私視窗中變更）
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = 顯示 Workspace 面板
toolbar-show-panel-named = 顯示 Workspace 面板，{ $name }
toolbar-devices-in-use = { $devices }使用中。點擊即可顯示 Workspace 面板。
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] 攝影機
        [microphone] 麥克風
        [screen] 螢幕
        [xr] VR 頭戴裝置
       *[serial] 序列裝置
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] 攝影機
        [microphone] 麥克風
        [screen] 螢幕
        [xr] VR 頭戴裝置
       *[serial] 序列裝置
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace 面板
shortcuts-group-favorites = 我的最愛
shortcuts-group-pins = 釘選項目
shortcuts-group-links = 鏈結

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = 顯示或隱藏 Workspace 面板
shortcuts-previous-workspace = 上一個 Workspace
shortcuts-next-workspace = 下一個 Workspace
shortcuts-new-workspace = 新增 Workspace
shortcuts-move-between-areas = 在網址列、Workspace 面板與頁面之間移動
shortcuts-next-row = 下一列
shortcuts-previous-row = 上一列
shortcuts-first-row = 第一列
shortcuts-last-row = 最後一列
shortcuts-extend-down = 向下延伸選取範圍
shortcuts-extend-up = 向上延伸選取範圍
shortcuts-toggle-selected = 選取或取消選取該列
shortcuts-clear-selection = 清除選取
shortcuts-go-to-row-by-name = 依名稱前往某一列
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = 輸入名稱開頭的字
shortcuts-open-group = 展開群組
shortcuts-close-group = 收起群組，或前往該列所屬的群組
shortcuts-activate-row = 顯示分頁，或展開、收起群組
shortcuts-rename = 重新命名
shortcuts-close-row = 關閉分頁，或刪除群組
shortcuts-move-up = 上移
shortcuts-move-down = 下移
shortcuts-move-into-group = 移入上方的群組
shortcuts-move-out-of-group = 移出所屬群組
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Split 中的下一個窗格
shortcuts-previous-pane = Split 中的上一個窗格
shortcuts-move-pane-left = 在 Split 中將窗格左移
shortcuts-move-pane-right = 在 Split 中將窗格右移
shortcuts-row-menu = 開啟該列的選單
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = 在 Workspace 面板邊緣加寬或縮窄面板

## Favorites' shortcuts

shortcuts-favorite-menu = 在我的最愛選單中開啟某個項目的選單
shortcuts-move-between-favorites = 在首頁的我的最愛項目之間移動
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = 方向鍵
shortcuts-move-favorite-left = 在首頁將我的最愛項目左移
shortcuts-move-favorite-right = 在首頁將我的最愛項目右移
shortcuts-add-favorite = 將頁面加入我的最愛
shortcuts-manage-favorites = 管理我的最愛

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = 前往釘選項目 { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = 用 Quick Peek 開啟鏈結
shortcuts-toggle-history = 顯示或隱藏瀏覽紀錄
shortcuts-show-history = 顯示瀏覽紀錄
shortcuts-full-screen = 全螢幕
shortcuts-reader-view = 閱讀畫面
shortcuts-search-web = 搜尋網路
shortcuts-split-tab = 分割分頁，或在其 Split 中加入窗格
shortcuts-separate-split = 拆開 Split
shortcuts-toggle-markup = 開始或結束 Markup
shortcuts-copy-clean-address = 複製不含追蹤參數的頁面網址
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } 或 { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = 還原
favorites-menu-redo = 重做
favorites-menu-open = 開啟
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = 開啟於
favorites-menu-open-window = 用新視窗開啟
favorites-menu-open-private = 用隱私視窗開啟
# Opens every favorite in a folder.
favorites-menu-open-all = 全部開啟
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = 釘選
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = 移到我的最愛
favorites-menu-pin-here = 釘選到此 Workspace
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = 顯示於
favorites-menu-rename = 重新命名
favorites-menu-edit-address = 編輯網址
favorites-menu-delete = 刪除
favorites-menu-cut = 剪下
favorites-menu-copy = 複製
favorites-menu-paste = 貼上
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = 移到
favorites-menu-move-up = 上移
favorites-menu-move-down = 下移
favorites-menu-move-left = 左移
favorites-menu-move-right = 右移
favorites-menu-sort-by-name = 依名稱排序
favorites-menu-new-folder = 新增資料夾
favorites-menu-new-separator = 新增分隔線
favorites-menu-export = 匯出…
favorites-menu-manage = 管理我的最愛…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = 重新命名…
favorites-menu-edit-address-dialog = 編輯網址…
favorites-menu-new-folder-dialog = 新增資料夾…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = 只在此裝置上
# The folder that holds every favorite.
favorites-menu-root-folder = 我的最愛
favorites-menu-untitled-folder = 未命名的資料夾
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = 位於「{ $folder }」

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title = 要開啟 { $count } 個分頁嗎？
favorites-menu-open-tabs-body = 一次開啟這麼多分頁可能會讓 { -brand-short-name } 變慢。
favorites-menu-open-tabs-warn = 開啟多個分頁可能讓 { -brand-short-name } 變慢時警告我
favorites-menu-open-tabs-confirm = 開啟分頁

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = 重新命名我的最愛項目
favorites-menu-rename-folder-title = 重新命名資料夾
favorites-menu-rename-pin-title = 重新命名釘選項目
favorites-menu-rename-pin-folder-title = 重新命名釘選資料夾
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = 名稱
favorites-menu-rename-confirm = 重新命名
favorites-menu-edit-address-title = 編輯網址
# The label of the field for a favorite's address.
favorites-menu-address-field = 網址
favorites-menu-address-invalid = 這不是 { -brand-short-name } 可以開啟的網址。
favorites-menu-edit-address-confirm = 儲存
favorites-menu-delete-folder-title = 要刪除資料夾「{ $name }」嗎？
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body = 此資料夾有 { $count } 個我的最愛項目。用此選單中的「還原」可以把項目找回來。
favorites-menu-delete-folder-confirm = 刪除資料夾
favorites-menu-new-folder-title = 新增資料夾
favorites-menu-new-pin-folder-title = 建立釘選資料夾
favorites-menu-new-folder-confirm = 建立

## Manage Favorites

favorites-menu-editor-empty = 您還沒有加入任何我的最愛。
favorites-menu-editor-no-matches = 沒有符合搜尋的我的最愛項目。
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = 新資料夾
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = 開啟
favorites-menu-editor-key-rename = 重新命名
favorites-menu-editor-key-delete = 刪除
favorites-menu-editor-key-move = 移動
favorites-menu-editor-key-undo = 還原
favorites-menu-editor-key-close = 關閉
# The dialog's title.
favorites-menu-editor-title = 管理我的最愛
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = 搜尋我的最愛
    .aria-label = 搜尋我的最愛
# The button that makes a folder.
favorites-menu-editor-new-folder = 新增資料夾
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = 名稱
favorites-menu-editor-column-address = 網址
favorites-menu-editor-column-folder = 資料夾
# The list's name.
favorites-menu-editor-tree =
    .aria-label = 我的最愛
favorites-menu-editor-done = 完成

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite = 已刪除 { $favorites } 個我的最愛項目
favorites-menu-editor-deleted-folder = 已刪除 { $folders } 個資料夾
favorites-menu-editor-deleted-separator = 已刪除 { $separators } 條分隔線
favorites-menu-editor-deleted-favorite-folder = 已刪除 { $favorites } 個我的最愛項目與 { $folders } 個資料夾
favorites-menu-editor-deleted-favorite-separator = 已刪除 { $favorites } 個我的最愛項目與 { $separators } 條分隔線
favorites-menu-editor-deleted-folder-separator = 已刪除 { $folders } 個資料夾與 { $separators } 條分隔線
favorites-menu-editor-deleted-favorite-folder-separator = 已刪除 { $favorites } 個我的最愛項目、{ $folders } 個資料夾與 { $separators } 條分隔線

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = 啟用於
extensions-menu-enabled-on-site = 在 { $site } 上啟用
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = 釘選到工具列
extensions-menu-unpin = 從工具列取消釘選
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = 釘選到工具列
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = 釘選到以下 Workspace 的工具列
extensions-menu-select-all = 全選
extensions-menu-deselect-all = 取消全選
extensions-menu-view-in-sidebar = 在側邊欄中檢視
extensions-menu-manage = 管理擴充套件
extensions-menu-disable = 停用擴充套件…
extensions-menu-remove = 移除擴充套件
extensions-menu-disable-title = 要停用 { $name } 嗎？
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } 會從擴充套件選單消失，在任何網站都不會運作。您可以在「設定」›「擴充套件」中重新開啟 { $name }。
extensions-menu-disable-confirm = 停用

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = 無法查看或變更 { $site } 上的任何內容
extensions-menu-can-one = 可以{ $first }
extensions-menu-can-two = 可以{ $first }，以及{ $second }
extensions-menu-can-three = 可以{ $first }、{ $second }，以及{ $third }
extensions-menu-can-four = 可以{ $first }、{ $second }、{ $third }，以及{ $fourth }
extensions-menu-can-pages = 讀取與變更 { $site } 上的頁面
extensions-menu-can-requests = 查看 { $site } 上的頁面建立的每個連線
extensions-menu-can-block = 查看與封鎖 { $site } 上的頁面建立的每個連線
extensions-menu-can-cookies = 讀取與變更 { $site } 的 Cookie
extensions-menu-can-navigation = 查看您開啟了 { $site } 上的哪些頁面

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = 用 Quick Peek 開啟鏈結
# A Peek is a small window of its own.
page-menu-open-link-peek = 用 Peek 開啟鏈結
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = 用 Workspace 開啟鏈結
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = 用隔離的分頁開啟鏈結
page-menu-add-link-favorite = 將鏈結加入我的最愛
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = 開始 Markup
page-menu-exit-markup = 結束 Markup

## The Reload button's menu

page-menu-reload = 重新載入
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = 強制重新載入
page-menu-clear-cache-reload = 清除網站快取並重新載入

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = 隱私 Peek
peek-tag-tooltip = 此 Peek 不在 Workspace 中。
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = 此 Peek 不在 Workspace 中。如果您 { $time } 沒有使用此 Peek，{ -brand-short-name } 會將 Peek 移到「瀏覽紀錄」›「已封存的分頁」。
peek-tag-private-tooltip = 當您關閉開啟此隱私 Peek 的隱私視窗時，此隱私 Peek 就會關閉。
peek-tag-private-tooltip-idle = 當您關閉開啟此隱私 Peek 的隱私視窗，或 { $time } 沒有使用此 Peek 時，此隱私 Peek 就會關閉。
peek-idle-weeks = { $count } 週
peek-idle-days = { $count } 天
peek-idle-hours = { $count } 小時
peek-idle-minutes = { $count } 分鐘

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
peek-last-used-now = 剛剛
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = 關閉
peek-switcher-close-named = 關閉「{ $title }」
peek-switcher-close-all = 關閉所有 Peek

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
peek-untitled-workspace = 未命名的 Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = 在 { $name } 開啟
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = 在 { $workspace } 開啟
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = 用隱私視窗開啟
peek-open-private-label = 在 { $name } 開啟
peek-open-private-name = 隱私視窗
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = 在其他 Workspace 開啟
peek-open-new-window = 用新視窗開啟（{ $click }）
peek-open-in-new-window = 用新視窗在 { $workspace } 開啟
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = 已隔離：這裡的網站看不到其他 Workspace 的登入狀態
peek-isolated-hint = 已隔離。您可能需要重新登入。

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = 此頁面無法在 { $workspace } 開啟
peek-cant-open-body-signed-in = 此 Peek 是以另一個 Workspace 的登入狀態登入的，所以頁面必須在 { $workspace } 重新載入，而此頁面無法這樣載入。
peek-cant-open-body-isolated = { $workspace } 已隔離，所以頁面必須在 { $workspace } 重新載入，而此頁面無法這樣載入。
peek-cant-open-body-own-sign-ins = 此 Peek 的頁面有自己的登入狀態，所以頁面必須在 { $workspace } 重新載入，而此頁面無法這樣載入。
peek-cant-open-confirm = 確定
peek-reload-title = 要在 { $workspace } 開啟嗎？
peek-reload-body-signed-in = 此 Peek 是以另一個 Workspace 的登入狀態登入的，所以此頁面會以 { $workspace } 的登入狀態重新載入，您可能需要重新登入。頁面會失去上一頁紀錄與輸入的所有內容。
peek-reload-body-isolated = { $workspace } 已隔離，所以此頁面會以 { $workspace } 的登入狀態重新載入，您可能需要重新登入。頁面會失去上一頁紀錄與輸入的所有內容。
peek-reload-body-own-sign-ins = 此 Peek 的頁面有自己的登入狀態，所以此頁面會以 { $workspace } 的登入狀態重新載入，您可能需要重新登入。頁面會失去上一頁紀錄與輸入的所有內容。
peek-reload-quiet = 不要再提醒我鏈結會在隔離的 Workspace 中重新載入
peek-reload-confirm = 開啟

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking 已在 { $workspace } 開啟此鏈結
# The button that opens Link Docking's settings.
peek-docked-settings = 設定

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = 複製網址
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = 用 Split 開啟
quick-peek-open-as-tab = 開成分頁
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = 關閉 Quick Peek
quick-peek-close-tooltip = 關閉（{ $key }）
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = 來自 { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = 在 Split 中把此頁面顯示在此分頁旁邊
quick-peek-split-join = 將此頁面加入此 Split
quick-peek-split-full = Split 畫面最多容納 { $count } 個頁面，而此 Split 已滿
quick-peek-split-pin = 無法建立 Split，因為您開啟此 Quick Peek 的頁面是釘選項目

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = 搜尋瀏覽紀錄
# The button that opens the menu of groupings and orders below.
history-group-by = 分組方式
# The name of the switch between the four lists below.
history-lists-label = 顯示
history-list-all = 全部
history-list-closed = 已關閉
history-list-archived = 已封存
# Closed tabs that had text typed into their page.
history-list-drafts = 草稿
# The name of the switch between the two scopes below.
history-scope-label = 顯示範圍
history-scope-this-workspace = 此 Workspace
history-scope-all-workspaces = 所有 Workspace
# The list's name.
history-list-label = 瀏覽紀錄
# The panel's page's title.
history-panel-title = 瀏覽紀錄
history-clear-recent = 清除最近的歷史記錄…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = 清除最近的歷史記錄

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = 日期
history-group-site = 網站
history-group-date-site = 日期與網站
history-group-none = 無
history-sort-recent = 最近瀏覽
history-sort-visited = 最常瀏覽

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = 草稿
history-mark-closed = 已關閉
history-mark-archived = 已封存
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }，已還原
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = 已刪除的 Workspace

## The list with nothing to show

history-empty-this-workspace = 此 Workspace 沒有瀏覽紀錄
history-empty-all = 沒有瀏覽紀錄
# Nothing matches the search.
history-empty-matches = 沒有符合的項目
history-empty-archived = 沒有已封存的分頁
history-empty-closed = 沒有已關閉的分頁
history-empty-drafts = 沒有草稿

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = 重新開啟分頁
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = 複製輸入過的文字
history-menu-copy-address = 複製網址
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = 複製乾淨網址
history-menu-delete-closed-tab = 刪除已關閉的分頁
history-menu-delete-archived-tab = 刪除已封存的分頁
history-menu-delete-page = 刪除頁面
history-menu-open-here = 在此 Workspace 開啟
history-menu-open-there = 在「{ $name }」開啟
history-menu-open-peek = 用 Peek 開啟
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = 用 Quick Peek 開啟
history-menu-split = 與此分頁 Split
history-menu-create-markup = 開始 Markup
history-menu-forget-site = 忘記此網站…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = 清除最近的歷史記錄
history-clear-data-title = 清除瀏覽資料
history-clear-on-close-title = { -brand-short-name } 關閉時清除
history-clear-confirm = 清除
history-clear-on-close-confirm = 儲存變更
# On the button while the clear runs.
history-clearing = 清除中…
# The name of the menu of time ranges.
history-clear-range-label = 時間範圍
history-clear-cancel = 取消

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = 一小時內
history-clear-range-two-hours = 兩小時內
history-clear-range-four-hours = 四小時內
history-clear-range-today = 自 { $time } 起
history-clear-range-everything = 全部

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = 瀏覽與下載紀錄
history-clear-history-note = { -brand-short-name } 會忘記您造訪過的網站與下載過的檔案。
history-clear-cookies = Cookie 與網站資料
history-clear-cookies-note = 您會登出網站，購物車也會清空。
history-clear-cache = 暫時快取的檔案與頁面
history-clear-cache-note = { -brand-short-name } 會刪除為了讓網站載入更快而儲存的頁面與檔案副本。
history-clear-forms = 儲存的表單資訊
history-clear-forms-note = { -brand-short-name } 會忘記您在表單中輸入的姓名、電子郵件地址與其他任何內容。
history-clear-site-settings = 網站設定
history-clear-site-settings-note = { -brand-short-name } 會把您為網站變更過的權限與設定恢復為預設值。
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } 會把您在這段時間範圍內為網站變更過的權限與縮放恢復為預設值。除非您選擇「全部」，否則其他網站設定會保留。
# A title with how much the clear would free.
history-clear-item-size = { $title }（{ $size } { $unit }）

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = 要清除誰的紀錄
history-clear-scope-device = 此裝置的瀏覽紀錄
history-clear-scope-all = 所有裝置的瀏覽紀錄
history-clear-scope-note = 部分瀏覽紀錄可能還留在您的其他裝置上。
history-clear-everything-warning = { -brand-short-name } 會清除您勾選的所有項目，而且清除後無法復原。

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = 提示
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = 此裝置沒有與您的另一台裝置同步
notices-pairing-refused = 另一台裝置上的代碼不正確。
notices-pairing-stopped = { -brand-short-name } 已停止尋找另一台裝置上的代碼。
notices-pairing-enter-code = 重新輸入代碼
notices-pairing-dismiss = 現在不要
notices-search-title = 您的搜尋引擎已變更
notices-search-engine-removed = { -brand-short-name } 已不再提供 { $oldEngine }。您現在使用 { $newEngine } 搜尋。
notices-search-settings-reset = { -brand-short-name } 無法讀取您的搜尋設定。您現在使用 { $newEngine } 搜尋。
notices-search-settings = 搜尋設定
notices-search-dismiss = 確定
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = 請關閉另一份 { -brand-short-name } 以完成更新。
notices-update-other-copy-restart = 仍要更新並重新啟動
notices-update-other-copy-dismiss = 現在不要
# The buttons on the notice that an extension was added.
notices-extension-confirm = 確定
notices-extension-pin = 釘選到工具列

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = 瀏覽紀錄
sidebar-markup-notes = Markup 筆記
sidebar-close = 關閉側邊欄
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = 調整側邊欄大小

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = 還原
# The button that closes the message.
undo-dismiss = 關閉
