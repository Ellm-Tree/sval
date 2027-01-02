# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = 開啟的分頁
launcher-section-favorites =
    .label = 釘選項目與我的最愛
launcher-section-history =
    .label = 瀏覽紀錄
launcher-section-suggestions =
    .label = 搜尋建議

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = 最近的分頁

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = 常用網站

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = 最近的搜尋

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = 計算機
launcher-section-convert =
    .label = 換算
launcher-section-date =
    .label = 日期
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = 搜尋
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = 最近的計算

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }，位於 { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name } 指令

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = 前往 { $name }
launcher-command-go-to-workspace-synonyms = workspace, switch, 工作區, 切換
launcher-command-go-to-workspace-description = 在此視窗顯示該 Workspace 的分頁
launcher-command-next-workspace = 下一個 Workspace
launcher-command-next-workspace-synonyms = switch workspace, forward, space, 切換 workspace, 工作區, 下一個, 往後
launcher-command-next-workspace-description = 在此視窗顯示清單中的下一個 Workspace
launcher-command-previous-workspace = 上一個 Workspace
launcher-command-previous-workspace-synonyms = switch workspace, back, space, 切換 workspace, 工作區, 上一個, 往前
launcher-command-previous-workspace-description = 在此視窗顯示清單中的上一個 Workspace
launcher-command-new-workspace = 新增 Workspace
launcher-command-new-workspace-synonyms = add workspace, create workspace, space, 新增工作區, 建立工作區, 建立 workspace
launcher-command-new-workspace-description = 開一個空的 Workspace 來放新的一組分頁
launcher-command-rename-workspace = 重新命名 Workspace
launcher-command-rename-workspace-synonyms = edit workspace, name, colour, color, emoji, 編輯 workspace, 工作區, 名稱, 改名, 顏色, 色彩, 表情符號
launcher-command-rename-workspace-description = 變更此 Workspace 的名稱、色彩與表情符號
launcher-command-move-tab = 將此分頁移到…
launcher-command-move-tab-synonyms = send tab, workspace, 移動分頁, 傳送分頁, 工作區
launcher-command-move-tab-description = 把您目前所在的分頁送到另一個 Workspace
launcher-command-rename-tab = 重新命名此分頁
launcher-command-rename-tab-synonyms = name, title, label, 名稱, 標題, 改名, 標籤
launcher-command-rename-tab-description = 為分頁取一個自己的名稱
launcher-command-remove-tab-name = 移除此分頁的名稱
launcher-command-remove-tab-name-synonyms = clear name, reset name, undo rename, page title, use title, 清除名稱, 重設名稱, 還原名稱, 頁面標題, 使用標題
launcher-command-remove-tab-name-description = 讓分頁重新顯示頁面的標題
launcher-command-pin = 釘選此分頁
launcher-command-pin-synonyms = keep, stick, pin, 釘選, 保留, 固定
launcher-command-pin-description = 把分頁變成釘選項目，在每個 Workspace 都顯示於分頁上方
launcher-command-pin-here = 將此分頁釘選到此 Workspace
launcher-command-pin-here-synonyms = keep, stick, only here, this workspace, pin, 釘選, 保留, 固定, 只在這裡, 此 workspace
launcher-command-pin-here-description = 把分頁變成釘選項目，只在此 Workspace 顯示於分頁上方
launcher-command-unpin = 將此釘選項目移到我的最愛
launcher-command-unpin-synonyms = unpin, remove pin, favorite, 取消釘選, 移除釘選, 我的最愛
launcher-command-unpin-description = 拿掉釘選項目，並把頁面留在我的最愛
launcher-command-add-favorite = 加入我的最愛
launcher-command-add-favorite-synonyms = bookmark, star, favourite, favorite, save page, 書籤, 星號, 我的最愛, 最愛, 收藏, 儲存頁面
launcher-command-add-favorite-description = 把頁面儲存到我的最愛
launcher-command-manage-favorites = 管理我的最愛
launcher-command-manage-favorites-synonyms = bookmarks, organize, edit favorites, library, 書籤, 整理, 編輯我的最愛, 收藏庫
launcher-command-manage-favorites-description = 一次移動、重新命名與刪除多個我的最愛項目
launcher-command-copy-address = 複製網址
launcher-command-copy-address-synonyms = url, link, copy link, 網址, 鏈結, 連結, 複製鏈結, 複製連結
launcher-command-copy-address-description = 把頁面的網址放到剪貼簿
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = 已複製網址
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = 已複製網址
launcher-command-copy-clean-address = 複製乾淨網址
launcher-command-copy-clean-address-synonyms = url, link, copy link, clean link, strip, tracking, utm, 網址, 鏈結, 連結, 複製鏈結, 乾淨鏈結, 乾淨連結, 去除, 追蹤
launcher-command-copy-clean-address-description = 複製不含追蹤參數的頁面網址
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = 已複製乾淨網址
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = 已複製乾淨網址
launcher-command-copy-markdown-link = 複製 Markdown 鏈結
launcher-command-copy-markdown-link-synonyms = md, link, copy link, title, markdown, 鏈結, 連結, 複製鏈結, 標題
launcher-command-copy-markdown-link-description = 把頁面的標題與網址複製成 Markdown 鏈結
launcher-command-unload-tab = 讓此分頁休眠
launcher-command-unload-tab-synonyms = unload, memory, free up, suspend, discard, sleep, 休眠, 卸載, 記憶體, 釋放, 暫停, 捨棄
launcher-command-unload-tab-description = 釋放分頁的記憶體，直到您回到該分頁
launcher-command-keep-tab-loaded = 讓此分頁保持喚醒
launcher-command-keep-tab-loaded-synonyms = keep loaded, never sleep, stay loaded, memory, background, 保持載入, 不要休眠, 永不休眠, 記憶體, 背景
launcher-command-keep-tab-loaded-description = 不讓 { -brand-short-name } 將分頁休眠
launcher-command-let-tab-unload = 允許此分頁休眠
launcher-command-let-tab-unload-synonyms = keep awake, keep loaded, sleep, memory, unload, 保持喚醒, 保持載入, 休眠, 記憶體, 卸載
launcher-command-let-tab-unload-description = 允許 { -brand-short-name } 將分頁休眠以節省記憶體
launcher-command-duplicate = 複製分頁
launcher-command-duplicate-synonyms = copy tab, clone, tab, duplicate, 複製分頁, 再製, 分頁
launcher-command-duplicate-description = 用新分頁再開一份相同的頁面
launcher-command-archive = 封存此分頁
launcher-command-archive-synonyms = put away, idle, later, archive, 封存, 收起來, 閒置, 稍後
launcher-command-archive-description = 把分頁移到「瀏覽紀錄」›「已封存的分頁」
launcher-command-reopen-tab = 回復關閉的分頁
launcher-command-reopen-tab-synonyms = undo close, restore tab, closed tab, 復原關閉, 還原分頁, 關閉的分頁, 重新開啟
launcher-command-reopen-tab-description = 把您最後關閉的分頁找回來
launcher-command-mute = 將分頁靜音
launcher-command-mute-synonyms = sound, audio, silence, quiet, mute, 聲音, 音訊, 靜音, 安靜
launcher-command-mute-description = 關閉分頁的聲音
launcher-command-unmute = 取消分頁靜音
launcher-command-unmute-synonyms = sound, audio, unmute, 聲音, 音訊, 取消靜音
launcher-command-unmute-description = 重新開啟分頁的聲音
launcher-command-reader-view = 閱讀畫面
launcher-command-reader-view-synonyms = reading, article, read, reader, 閱讀, 文章, 閱讀模式
launcher-command-reader-view-description = 只顯示文章，不顯示網站的其他部分
launcher-command-split-with = 與…Split
launcher-command-split-with-synonyms = tile, side by side, pane, split view, split, 並排, 分割, 窗格, 分割畫面
launcher-command-split-with-description = 在 Split 中把此分頁與另一個分頁並排顯示
launcher-command-close-split = 關閉 Split
launcher-command-close-split-synonyms = separate, unsplit, end split, 拆開, 取消分割, 結束 split
launcher-command-close-split-description = 把 Split 拆回單獨的分頁
launcher-command-swap-panes = 交換窗格
launcher-command-swap-panes-synonyms = reverse, flip, split, 反轉, 對調, 交換
launcher-command-swap-panes-description = 對調 Split 中兩個分頁的左右位置
launcher-command-toggle-panel = 顯示或隱藏 Workspace 面板
launcher-command-toggle-panel-synonyms = sidebar, panel, workspace panel, tabs, 側邊欄, 面板, workspace 面板, 分頁
launcher-command-toggle-panel-description = 顯示或隱藏視窗側邊的分頁清單
launcher-command-enter-full-screen = 進入全螢幕
launcher-command-enter-full-screen-synonyms = fullscreen, presentation, 全螢幕, 簡報
launcher-command-enter-full-screen-description = 讓視窗填滿整個螢幕
launcher-command-exit-full-screen = 離開全螢幕
launcher-command-exit-full-screen-synonyms = fullscreen, leave, restore, 全螢幕, 離開, 還原
launcher-command-exit-full-screen-description = 讓視窗從填滿螢幕縮回原來的大小
launcher-command-create-markup = 開始 Markup
launcher-command-create-markup-synonyms = markup, annotate, mark up, callouts, highlight, note, notes, comment, to-do, todo, feedback, 標註, 註記, 強調, 螢光筆, 筆記, 註解, 待辦事項, 待辦, 意見
launcher-command-create-markup-description = 在此頁面上強調文字，並釘上待辦事項與註解
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = 已複製含 Markup 筆記的鏈結
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = 此頁面的筆記或回覆太多，無法分享
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } 最多可以分享一個頁面的 { $notes } 則筆記與 { $replies } 則回覆。
launcher-command-exit-markup = 結束 Markup
launcher-command-exit-markup-synonyms = markup, annotate, mark up, done, leave, 標註, 註記, 完成, 離開, 結束
launcher-command-exit-markup-description = 停止在此頁面上使用 Markup
launcher-command-enter-zero-g = 進入 Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, floating address bar, immersive, distraction free, focus, glass, 浮動網址列, 沉浸, 無干擾, 專注, 玻璃
launcher-command-enter-zero-g-description = 隱藏 Workspace 面板，讓網址列浮在頁面上方
launcher-command-exit-zero-g = 離開 Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, floating address bar, leave, restore, toolbar, 浮動網址列, 離開, 還原, 工具列
launcher-command-exit-zero-g-description = 把工具列與 Workspace 面板恢復成進入 Zero-G 之前的樣子
launcher-command-site-privacy = 隱私權與安全性
launcher-command-site-privacy-synonyms = site, trackers, permissions, shield, protections, privacy, 網站, 追蹤器, 權限, 盾牌, 保護, 隱私, 安全
launcher-command-site-privacy-description = 查看 { -brand-short-name } 在此網站封鎖了什麼，並變更此網站的保護
launcher-command-site-settings = 網站設定
launcher-command-site-settings-synonyms = permissions, camera, microphone, location, notifications, media, autoplay, javascript, 權限, 攝影機, 麥克風, 位置, 通知, 媒體, 自動播放
launcher-command-site-settings-description = 選擇此網站可以使用什麼，例如攝影機與您的位置
launcher-command-style-site = 為此網站設定 Colorshift
launcher-command-style-site-synonyms = colorshift, style, boost, colors, dark mode, font, theme, appearance, 樣式, 色彩, 顏色, 暗色模式, 深色模式, 字型, 佈景主題, 外觀
launcher-command-style-site-description = 變更此網站的色彩與字型
launcher-command-clear-site-data = 清除網站資料
launcher-command-clear-site-data-synonyms = cookies, sign out, forget site, cookie, 登出, 忘記網站, 清除資料
launcher-command-clear-site-data-description = 刪除此網站的 Cookie 與儲存的資料
launcher-command-block-javascript = 封鎖 JavaScript
launcher-command-block-javascript-description = 不讓指令碼在此網站執行
launcher-command-allow-javascript = 允許 JavaScript
launcher-command-allow-javascript-description = 讓指令碼重新在此網站執行
launcher-command-javascript-synonyms = js, scripts, javascript, 指令碼, 腳本
launcher-command-give-back = 交還 Workspace
launcher-command-give-back-synonyms = agent, return control, 代理程式, 代理, 交還控制, 歸還
launcher-command-give-back-description = 把 Workspace 交還給您接管前的代理程式
launcher-command-agent-settings = 代理程式存取設定
launcher-command-agent-settings-synonyms = agents, mcp, pairing, agent, 代理程式, 代理, 配對
launcher-command-agent-settings-description = 開啟代理程式存取、連接 AI 應用程式，並選擇每個已配對的代理程式可以做什麼
launcher-command-settings-general = 一般設定
launcher-command-settings-general-description = 將 { -brand-short-name } 設為預設瀏覽器，並變更首頁、語言與效能
launcher-command-settings-appearance = 外觀設定
launcher-command-settings-appearance-description = 變更佈景主題、視窗版面、網址列、縮放、字型與對比
launcher-command-settings-tabs = 分頁設定
launcher-command-settings-tabs-description = 變更閒置分頁何時封存，以及切換分頁的方式
launcher-command-settings-links = 鏈結設定
launcher-command-settings-links-description = 選擇來自其他應用程式與頁面中的鏈結要在哪裡開啟
launcher-command-settings-search = 搜尋與 Launcher 設定
launcher-command-settings-search-description = 選擇您的搜尋引擎，以及 Launcher 要建議什麼
launcher-command-settings-downloads = 下載設定
launcher-command-settings-downloads-description = 選擇檔案的儲存位置，以及每種檔案要用什麼開啟
launcher-command-settings-privacy = 隱私與保護設定
launcher-command-settings-privacy-description = 變更廣告與追蹤器封鎖、數位指紋保護與安全連線
launcher-command-settings-history = 瀏覽紀錄與資料設定
launcher-command-settings-history-description = 選擇 { -brand-short-name } 要記住什麼，並清除 Cookie 與網站資料
launcher-command-settings-passwords = 密碼設定
launcher-command-settings-passwords-description = 選擇您的密碼管理工具並管理安全金鑰
launcher-command-settings-sites = 網站設定
launcher-command-settings-sites-description = 查看並變更每個網站可以使用什麼
launcher-command-settings-sync = 同步與裝置設定
launcher-command-settings-sync-description = 同步您的 Workspace 並查看您的裝置
launcher-command-settings-keyboard = 快速鍵設定
launcher-command-settings-keyboard-description = 查看並變更 { -brand-short-name } 的快速鍵
launcher-command-settings-synonyms = preferences, options, settings, 偏好設定, 選項, 設定
launcher-command-downloads = 下載
launcher-command-downloads-synonyms = files, downloaded, 檔案, 已下載, 下載項目
launcher-command-downloads-description = 查看您下載的檔案
launcher-command-extensions = 擴充套件
launcher-command-extensions-synonyms = add-ons, addons, plugins, extensions, 附加元件, 外掛, 擴充功能
launcher-command-extensions-description = 新增、移除與設定您的擴充套件
launcher-command-new-peek = 新增 Peek 視窗
launcher-command-new-peek-synonyms = Peek, throwaway, temporary, 用完即丟, 暫時, 臨時
launcher-command-new-peek-description = 開一個空的 Peek，用來看不打算留在 Workspace 的頁面
launcher-command-private-window = 開新隱私視窗
launcher-command-private-window-synonyms = incognito, private browsing, 無痕, 隱私瀏覽, 私密瀏覽
launcher-command-private-window-description = 瀏覽時不在關閉視窗後留下瀏覽紀錄或 Cookie
launcher-command-print = 列印
launcher-command-print-synonyms = printer, 印表機
launcher-command-print-description = 把頁面送到印表機
launcher-command-save-pdf = 儲存為 PDF
launcher-command-save-pdf-synonyms = pdf, export, 匯出
launcher-command-save-pdf-description = 開啟預覽列印，並設定為將頁面儲存為 PDF
launcher-command-screenshot = 拍攝畫面擷圖
launcher-command-screenshot-synonyms = capture, screen shot, screenshot, 擷圖, 截圖, 螢幕截圖
launcher-command-screenshot-description = 把整個頁面或其中一部分擷取成圖片
launcher-command-translate = 翻譯文字
launcher-command-translate-synonyms = language, translation, 語言, 翻譯
launcher-command-translate-description = 開啟一個分頁，翻譯您輸入或貼上的文字
launcher-command-clear-history = 清除瀏覽紀錄
launcher-command-clear-history-synonyms = delete history, forget, cache, cookies, 刪除瀏覽紀錄, 歷史記錄, 忘記, 快取
launcher-command-clear-history-description = 選擇要刪除哪些瀏覽紀錄、Cookie 與快取
launcher-command-restart = 重新啟動 { -brand-short-name }
launcher-command-restart-synonyms = reboot, relaunch, restart, 重開, 重新開啟
launcher-command-restart-description = 關閉 { -brand-short-name } 後連同您的分頁重新開啟
launcher-command-inspect = 檢測頁面
launcher-command-inspect-synonyms = devtools, developer tools, inspector, 開發者工具, 檢測器
launcher-command-inspect-description = 在此頁面開啟開發者工具
launcher-command-view-source = 檢視原始碼
launcher-command-view-source-synonyms = source, html, 原始碼
launcher-command-view-source-description = 顯示頁面的 HTML
launcher-command-color-picker = 色彩選擇器
launcher-command-color-picker-synonyms = colour, color, eyedropper, 顏色, 色彩, 滴管
launcher-command-color-picker-description = 從頁面上任何地方挑選色彩
launcher-command-history = 瀏覽紀錄
launcher-command-history-synonyms = visited, past pages, archive, history, 造訪過, 看過的頁面, 封存, 歷史記錄
launcher-command-history-description = 搜尋您造訪過的頁面

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = 選擇 Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = 選擇分頁
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = 分頁
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = 目前
launcher-choice-new-workspace = 新增 Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = 新增 Workspace「{ $name }」…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = 返回
    .title = 返回

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = 開啟
launcher-hint-search = 搜尋
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = 用新分頁開啟
launcher-hint-search-new-tab = 用新分頁搜尋
launcher-hint-switch-tab = 切換到分頁
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = 切換到 { $workspace }
launcher-hint-pin = 前往釘選項目
launcher-hint-favorite = 前往我的最愛項目
launcher-hint-run = 執行
launcher-hint-choose = 選擇
launcher-hint-move-here = 移到這裡
launcher-hint-split = Split
launcher-hint-create = 建立
# On the answer card, which Enter copies.
launcher-hint-copy = 複製
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = 使用

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = 選擇
launcher-foot-open = 開啟
launcher-foot-new-tab = 新分頁
launcher-foot-new-peek = 新 Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = 用新視窗開啟 Workspace
launcher-foot-split = Split
launcher-foot-split-with-tab = 與此分頁 Split
launcher-foot-remove = 移除
launcher-foot-runs-anywhere = 在任何地方都能執行此指令
launcher-foot-no-shortcut = 沒有快速鍵
launcher-foot-opens-list = 開啟清單
launcher-foot-back = 返回
launcher-foot-close = 關閉
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = 其他形式
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = 最近的計算

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = 複製
    .aria-label = 複製答案
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = 已複製
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = 完成算式即可更新答案

# The small labels of the answer's other forms.
launcher-answer-form-hex = 十六進位
launcher-answer-form-binary = 二進位
launcher-answer-form-fraction = 分數
# The answer rounded to two decimal places.
launcher-answer-form-rounded = 四捨五入
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = 科學記號
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = 週數
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = 工作日

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = 長度
launcher-answer-kind-mass = 重量
launcher-answer-kind-speed = 速度
launcher-answer-kind-angle = 角度
launcher-answer-kind-force = 力
launcher-answer-kind-temperature = 溫度
launcher-answer-kind-timezone = 時區
launcher-answer-kind-data = 資料大小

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
launcher-answer-weeks-days = { $weeks } 週又 { $days } 天

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }，位於 { $agent } 的 Workspace
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = 搜尋、前往分頁或執行指令

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = 開啟 Launcher
launcher-keys-new-tab = 用新分頁開啟
launcher-keys-new-peek = 用 Peek 開啟
launcher-keys-split = 在 Split 中開在此分頁旁邊

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = 提示：按 <kbd>{ $key }</kbd> 即可搜尋、切換分頁或執行指令。

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = 選擇 Launcher 在您輸入時要列出什麼，以及每一類要列幾列。拖曳列可以變更順序。
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = 「{ $section }」的列數
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } 會把您輸入的內容傳送給預設搜尋引擎。
# Under Sval Commands: what a command is.
launcher-settings-commands-note = { -brand-short-name } 可以做的事，例如「新增 Workspace」或「複製乾淨網址」。
# The switch under Search suggestions.
launcher-settings-private = 在隱私視窗中也顯示搜尋建議
