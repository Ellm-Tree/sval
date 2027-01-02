# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = 空白鍵
keys-name-menu = 選單鍵
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = 顯示或隱藏 Workspace
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label }（{ $shortcut }）
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-點擊
       *[other] { $held }點擊
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = 從此網站移除…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = 紅色
color-name-orange = 橘色
color-name-yellow = 黃色
color-name-green = 綠色
color-name-cyan = 青色
color-name-blue = 藍色
color-name-purple = 紫色
color-name-pink = 粉紅色
color-name-gray = 灰色
color-name-black = 黑色
color-name-custom = 自訂色彩

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = 紅色
color-in-sentence-orange = 橘色
color-in-sentence-yellow = 黃色
color-in-sentence-green = 綠色
color-in-sentence-cyan = 青色
color-in-sentence-blue = 藍色
color-in-sentence-purple = 紫色
color-in-sentence-pink = 粉紅色
color-in-sentence-gray = 灰色
color-in-sentence-black = 黑色
color-in-sentence-custom = 自訂色彩

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = 預設
emoji-tone-default-label = 預設膚色
emoji-tone-light = 淺
emoji-tone-light-label = 淺膚色
emoji-tone-medium-light = 中淺
emoji-tone-medium-light-label = 中淺膚色
emoji-tone-medium = 中等
emoji-tone-medium-label = 中等膚色
emoji-tone-medium-dark = 中深
emoji-tone-medium-dark-label = 中深膚色
emoji-tone-dark = 深
emoji-tone-dark-label = 深膚色

## The emoji picker's groups, as headings

emoji-group-smileys = 表情與情緒
emoji-group-people = 人物與身體
emoji-group-animals = 動物與自然
emoji-group-food = 食物與飲料
emoji-group-travel = 旅行與地點
emoji-group-activities = 活動
emoji-group-objects = 物品
emoji-group-symbols = 符號
emoji-group-flags = 旗幟

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = 表情符號
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = 表情符號
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = 搜尋表情符號
    .aria-label = 搜尋表情符號
# The name of the row of skin tones.
emoji-tones =
    .aria-label = 膚色
# The name of the grid of emoji.
emoji-grid =
    .aria-label = 表情符號
# Shown when a search finds no emoji.
emoji-no-match = 找不到符合的表情符號。
# The button that removes the chosen emoji.
emoji-remove = 不使用表情符號
emoji-cancel = 取消

## The dialog that picks one item of a long list

list-picker-cancel = 取消

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } 無法儲存您的變更
critical-save-warning = { -brand-short-name } 不會保留您所做的變更。
critical-save-try-again = 重試
critical-open-title = { -brand-short-name } 無法開啟您的 Workspace
critical-open-restart = 重新啟動
critical-open-restore = 從備份還原…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } 無法還原更新前的同步資料
critical-restore-before-update-body = { -brand-short-name } 會繼續用更新後的資料同步。
critical-restore-before-update-ok = 確定

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = 記錄效能
profiler-save = 儲存效能記錄

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = 複製網址
launcher-copies-label = 複製
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = 顯示網址
search-flip-show-search = 顯示搜尋內容
# The button beside a page's address that opens the site's protections.
page-address-privacy = 隱私權與安全性

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = 您的 { -brand-short-name } 卡片

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }，第一天
card-label-years = { $name }，{ $years } 年
# Every year was on Arc.
card-label-years-on-arc = { $name }，在 Arc 上 { $years } 年
card-label-years-some-on-arc = { $name }，{ $years } 年，其中 { $arcYears } 年在 Arc 上

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = 此網站的部分瀏覽紀錄可能還留在您的其他裝置上。

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } 已移到第 { $position } 個位置，共 { $count } 個
# The same, for a row with no name.
elements-list-item-moved = 項目已移到第 { $position } 個位置，共 { $count } 個
# The tooltip of a row's grip.
elements-list-grip = 拖曳即可移動，或按 Tab 移到此控點後按向上鍵或向下鍵
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = 請選擇其中一個選項。
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = 清除搜尋

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = 回到「{ $name }」
# Said to a screen reader after a favorite moves.
home-favorites-moved = 已移到第 { $position } 個位置，共 { $count } 個

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = 新分頁
home-private-title = 新隱私分頁
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }，隱私視窗
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = 搜尋
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = 前往
# The name of the row of pins.
home-favorites-row =
    .aria-label = 釘選項目
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = 此 Workspace 的釘選項目會顯示在這裡。
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = 全部開啟
home-favorites-folder-empty = 此資料夾是空的。
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = 顯示釘選項目
home-private-note = 隱私視窗。{ -brand-short-name } 不會保留瀏覽紀錄，也不會記住或同步此視窗的任何分頁。Cookie 與網站資料會保留到您關閉隱私視窗為止。
