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
settings-page-title = 設定
# The name of the list of categories, said by a screen reader.
settings-page-nav = 設定
# The search field's name and the words in it while it is empty.
settings-page-search = 在設定中尋找
# The name of the button that opens the user's Sval Card.
settings-page-card = 您的 { -brand-short-name } 卡片
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = 沒有符合的設定
settings-page-no-results-body = 請檢查拼字，或換個字詞試試。

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = 進階

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = 取消
# Adds the item typed into a row that adds to a list.
settings-ui-add = 新增
# Beside a line that says what just changed.
settings-ui-undo = 還原
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } / { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = 回到「{ $category }」

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = 一般
settings-pane-appearance = 外觀
settings-pane-tabs = 分頁
settings-pane-links = 鏈結
settings-pane-search = 搜尋與 Launcher
settings-pane-downloads = 下載
settings-pane-privacy = 隱私與保護
settings-pane-browsing-data = 瀏覽紀錄與資料
settings-pane-passwords = 密碼
settings-pane-sites = 網站
settings-pane-extensions = 擴充套件
settings-pane-agents = 代理程式
settings-pane-devices = 同步與裝置
settings-pane-keyboard = 快速鍵
settings-pane-about = 關於 { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = 瀏覽紀錄

## Headings over a group of a category's sections

settings-heading-accessibility = 輔助功能
settings-heading-blocking = 封鎖與追蹤
settings-heading-connections = 連線
settings-heading-warnings = 警告

## General: Default browser

settings-default-is = { -brand-short-name } 是您的預設瀏覽器。
settings-default-is-not = { -brand-short-name } 不是您的預設瀏覽器。
settings-default-keywords = default browser check 預設瀏覽器 檢查
settings-default-check-label = { -brand-short-name } 啟動時檢查
settings-default-check-description = 如果預設瀏覽器變成了其他瀏覽器，{ -brand-short-name } 會詢問是否要改回來。

## General: New tabs

settings-new-tabs-label = 新分頁
settings-new-tabs-description = 沒有分頁的 Workspace 也會從一個新分頁開始。
settings-new-tabs-keywords = home page homepage new tab new window blank address 首頁 新分頁 新視窗 空白 網址
settings-new-tabs-open-with = 新分頁開啟時顯示
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } 首頁
settings-new-tabs-blank = 空白頁面
settings-new-tabs-custom = 您選擇的頁面
settings-new-tabs-address = 頁面的網址
settings-new-tabs-favorites = 在 { -brand-short-name } 首頁顯示釘選項目

## General: Confirmations

settings-confirmations-label = 確認
settings-confirmations-keywords = quit warn confirm ask tabs 離開 結束 警告 確認 詢問 分頁
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = 以 { $key } 離開前先詢問
settings-confirmations-many-tabs = 一次開啟許多分頁前先詢問

## General: Sval's language, Website language and Spelling

settings-language-label = { -brand-short-name } 的語言
settings-language-description = { -brand-short-name } 的選單、訊息與通知所使用的語言。
settings-language-preferred = 語言
settings-language-keywords = language locale translation 語言 語系 翻譯 中文
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } 正在下載 { $language }（{ NUMBER($share, style: "percent") }）。
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } 無法下載 { $language }。
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } 無法載入其他語言。
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = 重試
settings-website-language-label = 網站語言
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = 提供多種語言的網站會使用這份清單上的第一個語言。若要讓網站在沒有該語言時改用其他語言，請在「隱私與保護」›「數位指紋追蹤」中開啟「告訴網站您的所有語言」。
settings-website-language-keywords = language locale websites pages 語言 語系 網站 頁面
settings-website-language-order = 語言（依順序）
settings-website-language-add = 新增語言
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = 新增語言
settings-website-language-add-placeholder = 搜尋語言
settings-website-language-add-none = 沒有符合的語言。
settings-spelling-label = 拼字
settings-spelling-keywords = spell check dictionary dictionaries 拼字 檢查 字典
settings-spelling-installed = 已安裝的字典
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = { -brand-short-name } 內建
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = 移除 { $name }
settings-spelling-more = 取得更多字典

## General: Media

settings-media-pip-label = 在影片上顯示子母畫面按鈕
settings-media-pip-description = 子母畫面會在一個小視窗中播放影片，並保持在其他視窗上方。
settings-media-pip-switching = 切換分頁時將播放中的影片移到子母畫面
settings-media-drm-label = 播放受版權保護的影片（DRM）
settings-media-drm-description = Netflix 等串流服務需要 DRM 才能播放影片。開啟 DRM 時，{ -brand-short-name } 會下載 Google 的 Widevine 軟體。
settings-media-keys-label = 用媒體鍵控制播放中的內容
settings-media-keys-description = 鍵盤或耳機上的播放、暫停與跳過鍵在 { -brand-short-name } 中都能使用，即使您正在使用其他應用程式。

## Appearance: Theme

settings-theme-label = 佈景主題
settings-theme-description = 為 { -brand-short-name } 以及有暗色版本的網站選擇亮色或暗色。
settings-theme-follow-system = 跟隨系統
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = 使用 Omarchy 的佈景主題色彩
settings-theme-omarchy-description = { -brand-short-name } 的視窗會從您 Omarchy 佈景主題的背景色開始，漸漸融入每個 Workspace 的色彩。
settings-theme-transparency-label = 顯示 Workspace 透明效果
settings-theme-transparency-description = 關閉此設定後，{ -brand-short-name } 在此裝置上的視窗、選單與對話框會變成不透明，{ -brand-short-name } 也會少用一些圖形晶片。
settings-theme-manage = 管理佈景主題

## Appearance: Accessibility

settings-text-size-label = 文字大小
settings-text-size-description = 選擇 { -brand-short-name } 的視窗、選單與對話框中的文字大小。網站的大小不變。
settings-text-size-keywords = bigger larger font accessibility 放大 變大 字型 字體 輔助功能 無障礙 文字大小
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = 縮放
settings-zoom-description = 網站會以這個大小開啟。
settings-zoom-default = 預設縮放
settings-fonts-label = 字型
settings-fonts-description = 網站沒有指定字型與大小時，會使用這裡的字型與大小。
settings-fonts-font = 字型
settings-fonts-size = 大小
settings-fonts-more = 更多字型設定
settings-colors-label = 色彩與鏈結
settings-colors-description = 為了讓對比更穩定，{ -brand-short-name } 可以用您選擇的色彩顯示每個網站。
settings-colors-replace = 用您的色彩取代網站的色彩
settings-colors-replace-auto = 只在系統要求提高對比時
settings-colors-replace-never = 永不
settings-colors-replace-always = 總是
settings-colors-choose = 選擇色彩…
settings-scrolling-label = 捲動
settings-scrolling-keywords = smooth scrolling autoscroll 平滑捲動 自動捲動 捲動
settings-scrolling-autoscroll-label = 使用自動捲動
settings-scrolling-autoscroll-description = 在頁面上按一下滑鼠中鍵，再移動游標即可捲動。
settings-keyboard-nav-label = 網頁上的鍵盤操作
settings-keyboard-nav-keywords = tab key focus cursor keys caret find as you type tab 鍵 焦點 游標 方向鍵 鍵盤瀏覽 打字即尋找
settings-keyboard-nav-caret-label = 用文字游標在頁面中移動
settings-keyboard-nav-caret-description = 方向鍵會在頁面的文字中移動游標，就像在文件中一樣。
settings-keyboard-nav-find-typing = 一開始打字就在頁面中尋找文字

## Search and Launcher

settings-search-before-label = 輸入之前
settings-search-before-description = 選擇您輸入之前，Launcher 除了最近的分頁外還要列出什麼。
settings-search-before-keywords = address bar launcher empty frequent sites recent 網址列 空白 常用網站 最近
settings-search-before-frequent = 常用網站
settings-search-before-recent = 最近的搜尋
settings-search-engines-label = 搜尋引擎
settings-search-engines-description = 若要用其他引擎搜尋，請在 Launcher 中輸入該引擎的關鍵字，再輸入要搜尋的內容。
settings-search-engines-keywords = default search engine shortcuts keywords 預設搜尋引擎 搜尋引擎 捷徑 關鍵字
settings-search-engines-default = 預設搜尋引擎

## Downloads

settings-downloads-folder-label = 儲存下載項目
settings-downloads-folder-description = { -brand-short-name } 會把下載的檔案儲存在此資料夾。
settings-downloads-always-ask = 每個檔案都詢問要存到哪裡
settings-file-types-label = 檔案與應用程式
settings-file-types-description = 選擇 { -brand-short-name } 如何處理每種檔案，以及會開啟其他應用程式的鏈結，例如電子郵件鏈結。
settings-file-types-other = 其他所有種類的檔案
settings-file-types-other-save = 儲存檔案
settings-file-types-other-ask = 詢問要開啟還是儲存檔案

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = 安全連線
settings-https-description = 安全連線可以防止與您在同一個網路上的人讀取或更動頁面。在網站以不安全的連線載入前先詢問，稱為「純 HTTPS 模式」。
settings-https-ask = 載入沒有安全連線的網站前先詢問
settings-https-ask-every-window = 在每個視窗
settings-https-ask-private = 只在隱私視窗
settings-https-ask-never = 永不
settings-https-ask-never-description = { -brand-short-name } 仍會對某些網站使用安全連線。
settings-https-exceptions = 允許不使用安全連線載入的網站
settings-dangerous-label = 危險網站與下載
settings-dangerous-description = { -brand-short-name } 會用已知詐騙與有害軟體的清單檢查網站與下載項目。
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = 只要關閉其中任何一項，您對詐騙、有害網站與危險下載的防護就會減少。
settings-dangerous-sites = 封鎖危險與詐騙網站
settings-dangerous-downloads = 封鎖危險的下載項目
settings-dangerous-uncommon = 遇到不需要或不常見的軟體時警告

## History and data: History

settings-history-label = 瀏覽紀錄
settings-history-description = 選擇關閉 { -brand-short-name } 後要記住什麼。
settings-history-remember = 記住瀏覽紀錄
settings-history-custom = 只記住您選擇的項目
settings-history-never = 永不記住瀏覽紀錄
settings-history-never-description = { -brand-short-name } 會停止儲存您造訪的頁面、您的下載項目，以及您在搜尋框與表單中輸入的內容。已經儲存的瀏覽紀錄會保留到您清除為止。
settings-history-choices-label = { -brand-short-name } 要記住什麼
settings-history-choices-description = 選擇 { -brand-short-name } 是否儲存您的瀏覽、下載、搜尋與表單紀錄。

## Privacy and protection: Advanced

settings-certificates-label = 憑證
settings-certificates-description = 憑證可以證明安全連線連到的是真正的網站。
settings-certificates-third-party-label = 信任此裝置上安裝的根憑證
settings-certificates-third-party-description = 安全軟體與工作場所會安裝自己的憑證來檢查安全連線。
settings-proxy-label = Proxy
settings-proxy-description = Proxy 代理伺服器位於 { -brand-short-name } 與網際網路之間，例如您工作場所架設的伺服器。

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = 安裝更新
settings-help-label = 說明
settings-help-docs = { -brand-short-name } 文件
settings-help-privacy = 隱私權政策
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = Reddit 上的 r/Sval
settings-help-bluesky = Bluesky 上的 { -brand-short-name }
settings-import-export-label = 匯入與匯出
settings-import-export-description = 從其他瀏覽器帶入您的分頁、我的最愛與瀏覽紀錄，或把這些資料帶到其他瀏覽器。

## General: Battery and performance

settings-battery-label = 電池與效能
settings-battery-keywords = battery saver power energy plugged unplugged performance hardware acceleration 電池 省電 省電模式 電源 耗電 插電 效能 硬體加速
settings-battery-saver-label = 開啟省電模式
settings-battery-saver-description = 省電模式可以讓電池用得更久。省電模式開啟時，{ -brand-short-name } 在高更新率螢幕上會少畫一些畫格、放慢背景分頁，並在您離開 Workspace 30 分鐘後讓該 Workspace 休眠。
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = 此裝置使用電池時
settings-battery-saver-always = 總是
settings-battery-saver-never = 永不
settings-battery-acceleration-label = 使用硬體加速
settings-battery-acceleration-description = { -brand-short-name } 會用此裝置的圖形晶片繪製頁面與影片。如果頁面看起來不對或影片卡頓，請關閉硬體加速並重新啟動 { -brand-short-name }。

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = 省電模式已開啟
settings-battery-notice-body = { -brand-short-name } 在高更新率螢幕上會少畫一些畫格、放慢背景分頁，並在您離開 Workspace 30 分鐘後讓該 Workspace 休眠。
settings-battery-notice-settings = 省電模式設定
settings-battery-notice-off = 暫時關閉

## Appearance: Workspace panel

settings-panel-label = Workspace 面板
settings-panel-description = Workspace 面板是放您的分頁與群組的地方。
settings-panel-keywords = panel side left right edge pins rows lines 面板 側邊 左 右 邊緣 釘選 列
settings-panel-side-label = 位於視窗的哪一側
settings-panel-side-left = 左側
settings-panel-side-right = 右側
settings-panel-side-failed = 無法移動 Workspace 面板。
settings-panel-reveal-label = 在視窗邊緣顯示隱藏的 Workspace 面板
settings-panel-reveal-description = 把游標停在視窗邊緣，就能叫回 Workspace 面板。
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Workspace 面板隱藏時，把游標停在邊緣也是用滑鼠叫出工具列的方式。
settings-panel-pins-rows = 要顯示幾列釘選項目

## Appearance: Workspace switcher

settings-switcher-label = Workspace 切換器
settings-switcher-description = 切換器位於 Workspace 面板頂端，帶您從一個 Workspace 換到另一個。
settings-switcher-keywords = switcher strip menu names scroll workspaces 切換器 列 選單 名稱 捲動 工作區
settings-switcher-show-as = Workspace 的顯示方式
settings-switcher-menu = 選單
settings-switcher-menu-description = 一個按鈕，顯示您所在 Workspace 的名稱，按下會開啟 Workspace 清單。
settings-switcher-strip = Workspace 列
settings-switcher-strip-description = 一列排出您所有的 Workspace。
settings-switcher-names-label = Workspace 列中的 Workspace 名稱
settings-switcher-names-all = 每個 Workspace
settings-switcher-names-current = 只有目前的 Workspace
settings-switcher-names-none = 無
settings-switcher-names-none-description = 把游標移到 Workspace 的圖示上即可看到該 Workspace 的名稱。
settings-switcher-name-place-label = Workspace 名稱的位置
settings-switcher-name-place-below = 圖示下方
settings-switcher-name-place-beside = 圖示旁邊
settings-switcher-wheel-label = 用滑鼠或觸控板在 Workspace 列上捲動時
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = 滑動 Workspace 列
settings-switcher-wheel-switch = 切換 Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = 網址列與工具列
settings-toolbar-keywords = address toolbar zero-g floating full screen 網址列 工具列 浮動 全螢幕
settings-toolbar-place-label = 網址列與工具列的位置
settings-toolbar-place-above = 視窗頂端
settings-toolbar-place-above-description = 網址列與工具列按鈕排成一列，橫跨視窗頂端。
settings-toolbar-place-panel = Workspace 面板中
settings-toolbar-place-panel-description = 網址列與工具列按鈕位於 Workspace 面板頂端，頁面則佔滿整個視窗高度。
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Workspace 面板會隱藏，網址列與網站控制項則浮在頁面頂端的玻璃列中。
settings-toolbar-fullscreen-autohide = 全螢幕時隱藏工具列

## Appearance: Addresses in the address bar

settings-address-display-label = 網址列中的網址
settings-address-display-keywords = address url domain path full search terms 網址 網域 路徑 完整 搜尋字詞
settings-address-display-how-much = 頁面網址要顯示多少
settings-address-display-domain = 網站名稱
settings-address-display-path = 網站與路徑
settings-address-display-full = 完整網址
settings-address-display-search-terms = 在搜尋結果頁面上顯示您的搜尋字詞，而非網址

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = 網址列按鈕
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = 選擇在每個網站都要放在網址列中的按鈕。您也可以從「網站設定」選單釘選按鈕。
settings-address-pins-keywords = pin toolbar buttons javascript snip remove markup colorshift clean address 釘選 工具列 按鈕 移除 剪掉 乾淨網址
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = 為您所在的網站開啟或關閉 JavaScript，然後重新載入分頁。
settings-address-pin-remove = 從此網站移除
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = 每次造訪時都移除網站的某個部分，並存成「我的過濾規則」中的一條規則。
settings-address-pin-snip = Snip
settings-address-pin-snip-description = 移除目前頁面的某個部分，直到您重新載入。
settings-address-pin-markup = Markup
settings-address-pin-markup-description = 在頁面上加入待辦事項、註解與強調，並分享出去。
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = 變更您所在的網站在您眼中的樣子。
settings-address-pin-clean-address = 複製乾淨網址
settings-address-pin-clean-address-description = 複製頁面的網址，但不含網站加在鏈結上的追蹤碼。

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = macOS 的「減少透明度」設定已開啟。
settings-transparency-system-windows = Windows 的「透明效果」設定已關閉。
settings-transparency-system-linux = 您桌面的高對比設定已開啟。
settings-transparency-unsupported-windows = 透明效果需要 Windows 11 版本 22H2 或更新版本。
settings-transparency-unsupported-linux = 透明效果無法在您的 Linux 桌面上運作。
# settings-theme-transparency-label is off.
settings-transparency-off = 此裝置已關閉透明效果。

## Tabs: Idle tabs

settings-archive-label = 閒置分頁
# "Archived Tabs" is a part of the History window.
settings-archive-description = 您在所有裝置上都沒用過的分頁會離開 Workspace。您可以在「瀏覽紀錄」的「已封存的分頁」下找到這些分頁。
settings-archive-keywords = archive idle tabs auto close unused groups splits never 封存 閒置 分頁 自動關閉 未使用 群組 永不
settings-archive-tabs = 封存 Workspace 中的閒置分頁
# A menu of the four times below follows this label.
settings-archive-tabs-after = 分頁多久沒用算閒置
settings-archive-tabs-after-12h = 12 小時
settings-archive-tabs-after-24h = 24 小時
settings-archive-tabs-after-7d = 7 天
settings-archive-tabs-after-30d = 30 天
settings-archive-groups-label = 也封存群組與 Split 中的分頁
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = 設為「永不封存」的分頁會留在 Workspace 中。
# A menu of numbers of days follows this label.
settings-archive-keep = 已封存的分頁保留
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days = { $days } 天

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = 封存閒置的 Peek
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek 多久沒用算閒置
settings-archive-peeks-after-hour = 1 小時
settings-archive-peeks-after-six-hours = 6 小時
settings-archive-peeks-after-day = 1 天
settings-archive-peeks-after-week = 1 週

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = satellite feeds rss atom read hide posts 訊息來源 訂閱 已讀 隱藏 文章
settings-feeds-hide-read = RSS 文章讀過後隱藏

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = 切換分頁與 Workspace
settings-tab-switching-keywords = tab preview hover ctrl tab recent swipe workspaces 分頁預覽 滑鼠停留 最近 滑動 切換 工作區
settings-tab-switching-preview-label = 游標移到分頁上時顯示預覽
settings-tab-switching-preview-description = 用鍵盤移到分頁時也會顯示預覽。
settings-tab-switching-recent-label = { $keys } 切換到最近使用的分頁
settings-tab-switching-recent-description = 按住第一個鍵不放，再按一次 Tab 可以回到更早的分頁。關閉時，{ $keys } 會前往 Workspace 中的下一個分頁。
settings-tab-switching-swipe-label = 在 Workspace 面板上左右滑動來切換 Workspace
settings-tab-switching-swipe-description = 用兩指左右滑動，或用滑鼠橫向捲動，每滑一次視窗就切換一個 Workspace。若要使用滑鼠的主滾輪，請在捲動時按住 Shift。

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = 指令
settings-keyboard-column-shortcut = 快速鍵
settings-keyboard-column-actions = 動作
# The buttons beside a shortcut.
settings-keyboard-change = 變更
settings-keyboard-cancel = 取消
settings-keyboard-clear = 清除
settings-keyboard-reset = 重設
# In a shortcut's place for a command that has none.
settings-keyboard-none = 無
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = 關閉
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = 「{ $command }」的新快速鍵
settings-keyboard-new-shortcut-placeholder = 請按下新的按鍵
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = 「{ $command }」的新點擊方式
settings-keyboard-new-click-placeholder = 按住按鍵並點擊這裡
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = 不能當作快速鍵的按鍵

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = 按滑鼠中鍵會開啟新分頁
settings-keyboard-click-menu = { $click } 會開啟右鍵選單
settings-keyboard-click-tab = { $click } 會開啟新分頁
settings-keyboard-click-peek = { $click } 會開啟 Peek
settings-keyboard-click-other = { $click } 無法開啟 Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = 要將 { $shortcut } 改給「{ $command }」嗎？
settings-keyboard-conflict-body = { $shortcut } 是「{ $other }」的快速鍵，改了之後「{ $other }」將沒有快速鍵。
settings-keyboard-conflict-ok = 移動快速鍵

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = 要重設所有快速鍵嗎？
settings-keyboard-reset-all-body = 您變更過的每個快速鍵都會恢復為 { -brand-short-name } 的預設值。
settings-keyboard-reset-all-ok = 全部重設
# The button that asks the question.
settings-keyboard-reset-all = 重設所有快速鍵
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = 您的擴充套件新增了這些快速鍵。

## Links: Links from other apps

settings-links-apps-label = 來自其他應用程式的鏈結
settings-links-apps-keywords = peek external links warn reload isolated archive idle 外部鏈結 連結 警告 重新載入 隔離 封存 閒置
settings-links-peek-label = 用 Peek 開啟來自其他應用程式的鏈結
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek 會在該應用程式上方的小視窗中開啟，不屬於任何 Workspace。若要保留頁面，請在 Workspace 中開啟該頁面。
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = 來自其他應用程式的鏈結會在最前面的視窗中以新分頁開啟。
settings-links-peek-warn-label = Peek 的頁面重新載入前先警告
settings-links-peek-warn-description = Peek 的頁面要在登入狀態不同的 Workspace（例如隔離的 Workspace）中開啟時，必須重新載入。頁面會失去您輸入的內容，您也可能需要重新登入。

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = 頁面中的鏈結
settings-links-pages-keywords = quick peek pins new tab background focus 釘選 新分頁 背景 焦點
settings-links-quick-peek-label = 以 { $click } 用 Quick Peek 開啟鏈結
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = 鏈結會開在目前分頁的上方，並使用該分頁的登入狀態。若要變更點擊方式，請前往「設定」›「快速鍵」。
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = 此開關關閉時，{ $click } 的行為與沒有 { -brand-short-name } 時相同。
settings-links-pins-quick-peek = 釘選項目中的鏈結通往其他網站或要開新分頁時，用 Quick Peek 開啟
settings-links-switch-to-new-tabs = 鏈結用新分頁開啟時，切換到新分頁

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = 規則會把某個網站從其他應用程式開啟的鏈結送到您選擇的 Workspace。符合的鏈結會在 Peek 中以該 Workspace 的登入狀態開啟，Peek 上的按鈕可以把頁面移進 Workspace。如果 Peek 已關閉，或規則開啟了「略過 Peek」，鏈結會在該 Workspace 中以新分頁開啟。{ -brand-short-name } 會使用第一條符合的規則。
settings-links-rules-keywords = rules routing dock workspace 規則 導向 停靠 工作區
settings-links-rules-empty-title = 還沒有規則
settings-links-rules-empty-body = 新增規則，把某個網站從其他應用程式開啟的鏈結停靠到 Workspace。
# The name of the list of rules.
settings-links-rules-list = 規則（依順序）
settings-links-rules-add = 新增規則

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = 網站
settings-links-rule-kind-contains = 網址包含
# The name of the handle that drags a rule to another place.
settings-links-rule-move = 移動規則 { $number }，{ $value }
settings-links-rule-edit = 編輯規則 { $number }
settings-links-rule-edit-tooltip = 編輯規則
settings-links-rule-delete = 刪除規則 { $number }
settings-links-rule-delete-tooltip = 刪除規則
settings-links-rule-deleted = 已刪除規則 { $number }（{ $rule }）。
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = 這條規則永遠不會套用。
settings-links-rule-never-applies-why = 規則 { $number }（{ $rule }）一定會先符合。
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = 以分頁開啟
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = 已隔離：這裡的網站看不到其他 Workspace 的登入狀態
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = 沒有 Workspace
settings-links-rule-no-workspace-peek = 這條規則的 Workspace 已被刪除。請選擇其他 Workspace，否則鏈結會在 Peek 中開啟。
settings-links-rule-no-workspace-tab = 這條規則的 Workspace 已被刪除。請選擇其他 Workspace，否則鏈結會在最前面的視窗中以新分頁開啟。

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = 網站或部分網址
settings-links-form-add-name = 新增規則
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = 比對方式
settings-links-form-open-in = 開啟於
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = 選擇 Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace }（已隔離）
settings-links-rule-skip-peek = 略過 Peek
settings-links-form-save = 儲存
settings-links-form-hint-site = 請輸入網站，例如 notion.so，或貼上網址。
settings-links-form-hint-contains = 請輸入部分網址，例如 github.com/acme。
settings-links-form-invalid-site = 請輸入像 notion.so 這樣的網站，或貼上網址。
settings-links-form-invalid-contains = 請至少輸入 3 個字元，且不含空格。
settings-links-form-duplicate = 規則 { $number } 已經用於 { $rule }。
settings-links-form-needs-workspace = 請選擇 Workspace。
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = 其他應用程式開啟通往 { $value } 或 { $value } 子網域的鏈結時，{ -brand-short-name } 會在 Peek 中以「{ $workspace }」的登入狀態開啟頁面。
settings-links-form-preview-site-tab = 其他應用程式開啟通往 { $value } 或 { $value } 子網域的鏈結時，{ -brand-short-name } 會在「{ $workspace }」中以新分頁開啟頁面。
settings-links-form-preview-site-skip = 其他應用程式開啟通往 { $value } 或 { $value } 子網域的鏈結時，{ -brand-short-name } 會略過平常的 Peek 視窗，在「{ $workspace }」中以新分頁開啟頁面。
settings-links-form-preview-contains-peek = 其他應用程式開啟網址中含有「{ $value }」的鏈結時，{ -brand-short-name } 會在 Peek 中以「{ $workspace }」的登入狀態開啟頁面。
settings-links-form-preview-contains-tab = 其他應用程式開啟網址中含有「{ $value }」的鏈結時，{ -brand-short-name } 會在「{ $workspace }」中以新分頁開啟頁面。
settings-links-form-preview-contains-skip = 其他應用程式開啟網址中含有「{ $value }」的鏈結時，{ -brand-short-name } 會略過平常的 Peek 視窗，在「{ $workspace }」中以新分頁開啟頁面。
settings-links-form-isolated = 「{ $workspace }」已隔離。
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = 規則 { $number }（{ $rule }）一定會先符合，所以這條規則永遠不會套用。您還是可以先儲存這條規則，再把規則拖到規則 { $number } 上方。
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
       *[other] 儲存後，規則 { $numbers } 將永遠不會套用。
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
settings-links-form-added = 已新增規則 { $number }。
settings-links-form-saved = 已儲存規則 { $number }。

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = 已儲存。
settings-kagi-link-not-set = 尚未設定。
settings-kagi-link-refused = 這不是 Kagi Session Link。請從 Kagi 重新複製鏈結。
settings-kagi-signed-in = 已登入 Kagi。
settings-kagi-sign-in-opened = 請在開啟的視窗中登入 Kagi。
settings-kagi-sign-in = 登入 Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = 再檢查一次
settings-kagi-link-lead = 如果您的 Kagi 方案沒有 Privacy Pass，請貼上您的 Session Link，才能在隱私視窗中搜尋。
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = 儲存
settings-kagi-link-clear = 清除

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready = 隱私視窗：已用 Privacy Pass 登入。還剩 { $count } 次搜尋。
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = 隱私視窗：您已用完這個月的 Privacy Pass 搜尋次數。次數會在 { $date } 重設。
settings-kagi-private-unsupported-link = 您的 Kagi 方案不含 Privacy Pass，所以隱私視窗會使用您的 Session Link。
settings-kagi-private-unsupported = 您的 Kagi 方案不含 Privacy Pass，所以隱私視窗處於登出狀態。
settings-kagi-private-link = 隱私視窗會使用您的 Session Link。
settings-kagi-private-waiting = Kagi 送來 Privacy Pass 搜尋次數後，隱私視窗就會登入。

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = 隱私視窗用 Privacy Pass 登入 Kagi，而 Kagi 每個月允許固定的次數。次數會在 { $date } 重設。
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi 搜尋次數已用完
settings-kagi-tokens-heading = 這個月的 Kagi 隱私搜尋次數已用完
settings-kagi-tokens-allowance = 隱私視窗用 Privacy Pass 登入 Kagi，而 Kagi 每個月允許固定的次數。
settings-kagi-tokens-normal = 一般視窗仍可照常搜尋 Kagi。

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = 廣告與追蹤器封鎖
settings-blocking-description = { -brand-short-name } 會封鎖廣告，以及跟著您從一個網站到另一個網站的追蹤器。變更會在下次載入頁面時生效。
settings-blocking-keywords = ads adblock trackers filter lists ublock allowed domains 廣告 擋廣告 追蹤器 過濾清單 允許的網域

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = 不封鎖
settings-blocking-level-off-description = { -brand-short-name } 的廣告與追蹤器封鎖已關閉。
settings-blocking-level-balanced = 平衡封鎖
settings-blocking-level-balanced-description = 封鎖廣告與追蹤器，很少讓網站故障。
settings-blocking-level-strict = 嚴格封鎖
settings-blocking-level-strict-description = 封鎖更多內容，例如社群媒體按鈕與詐騙網站。某些網站可能會故障。
settings-blocking-level-custom = 自訂
settings-blocking-level-custom-description = 由您選擇 { -brand-short-name } 要用哪些廣告與追蹤器清單來封鎖，也可以加入自己的清單。
# The name of the choice of level, and its four choices.
settings-blocking-level-label = 封鎖等級
settings-blocking-level-option-off = 關閉
settings-blocking-level-option-balanced = 平衡
settings-blocking-level-option-strict = 嚴格
settings-blocking-level-option-custom = 自訂

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = 已改為「自訂」，從「{ $level }」的清單開始。
settings-blocking-now-custom-added = 已改為「自訂」，從「{ $level }」的清單開始。已新增 { $host }。
settings-blocking-list-added = 已新增 { $host }。
settings-blocking-change-failed = 無法變更封鎖設定。
settings-blocking-switched = 已切換為「{ $level }」。

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = 要切換為「{ $level }」嗎？
settings-blocking-leave-custom-body =
    { $added ->
        [0] 「{ $level }」的清單會取代您自訂的組合。
       *[other] 「{ $level }」的清單會取代您自訂的組合。您新增的 { $added } 份清單會被移除。
    }
settings-blocking-leave-custom-ok = 使用「{ $level }」

## The filter lists, shown under Custom

settings-blocking-lists-heading = 過濾清單
settings-blocking-lists-add = 新增清單
settings-blocking-lists-empty-title = 還沒有清單
settings-blocking-lists-empty-body = 在您用網址新增清單之前，不會封鎖任何內容。
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = 由您新增
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale = 今天無法載入這份清單。{ -brand-short-name } 正在使用 { $days } 天前的副本。
settings-blocking-list-never-loaded = 無法載入這份清單。這份清單的內容都還沒有被封鎖。
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = 您在另一台裝置上新增了這份清單。您允許後，{ -brand-short-name } 才會在這裡下載清單。
settings-blocking-list-allow = 在此裝置上允許
settings-blocking-list-trusted-elsewhere = 您在另一台裝置上信任了這份清單。在這裡也信任這份清單，清單才能在此裝置上執行受信任的 scriptlet。
# The label of the switch under a list the user added.
settings-blocking-list-trust = 信任這份清單
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = 信任這份清單：{ $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = 移除 { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = 已移除 { $name }。

## Adding a list by its address

settings-blocking-add-list-label = 清單網址
settings-blocking-add-list-name = 新增過濾清單
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = 清單封鎖的內容
settings-blocking-add-list-empty = 請貼上過濾清單的網址。
settings-blocking-add-list-not-https = 請輸入以 https:// 開頭的清單網址。
settings-blocking-add-list-known = { -brand-short-name } 已經有這份清單。請在下方開啟該清單。
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } 會從這個網址取得清單、以清單的標題命名，並保持更新。清單會放在「{ $category }」底下。
settings-blocking-add-list-failed = 這個網址不是 { -brand-short-name } 可以新增的清單。

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = 要信任「{ $name }」嗎？
settings-blocking-trust-warning = 信任後，清單的發布者就能在任何網站上設定 Cookie、點按按鈕與改寫回應。
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = 信任後，「我的過濾規則」就能在任何網站上設定 Cookie、點按按鈕與改寫回應。
settings-blocking-trust-ok-filters = 信任過濾規則
settings-blocking-trust-ok-list = 信任清單
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = 在詢問您的期間，「我的過濾規則」在另一台裝置上有了變更。{ settings-blocking-trust-warning-filters }
settings-blocking-allow-title = 要允許並信任「{ $name }」嗎？
settings-blocking-allow-body = 這份清單在另一台裝置上受到信任。{ settings-blocking-trust-warning }如果您允許清單但不信任，這份清單在每台裝置上都會失去信任。
settings-blocking-allow-ok = 允許並信任
settings-blocking-allow-untrusted = 允許但不信任

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = 允許的網域
settings-blocking-allowed-add = 新增網域
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = 不論您在哪個網站，{ -brand-short-name } 都會放行這份清單上的網域所送出的一切。若要為單一網站關閉封鎖，請前往「設定」›「網站」並開啟該網站。
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = 封鎖已關閉，所以允許的網域目前沒有作用。{ settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = 還沒有允許的網域
settings-blocking-allowed-empty-body = 當封鎖弄壞了網站需要的東西時，可以新增網域。
settings-blocking-allowed-remove = 移除 { $domain }
settings-blocking-allowed-removed = 已移除 { $domain }。清單可以再次封鎖 { $domain }。
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = 剛剛新增
settings-blocking-allowed-add-label = 網域
settings-blocking-allowed-add-name = 新增允許的網域
settings-blocking-allowed-add-preview = { -brand-short-name } 永遠不會封鎖送往此網域或此網域底下任何網址的請求。
settings-blocking-allowed-add-empty = 請輸入網域，或貼上網址。
settings-blocking-allowed-add-invalid = 請輸入像 cdn.example.com 這樣的網域。
settings-blocking-allowed-already = { $domain } 已在允許清單中。
settings-blocking-allowed-added = 已允許 { $domain }。

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = 我的過濾規則
settings-blocking-my-filters-trusted = 允許「我的過濾規則」使用受信任的 scriptlet
settings-blocking-my-filters-note = 在這裡用 uBlock Origin 的語法撰寫自己的規則，一行一條。{ -brand-short-name } 會把您的規則與清單一起使用。
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = 封鎖已關閉，所以「我的過濾規則」目前沒有作用。{ settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note }您的規則在另一台裝置上有了變更，所以請在這裡重新信任「我的過濾規則」，規則才能執行受信任的 scriptlet。
settings-blocking-my-filters-note-off-changed = 封鎖已關閉，所以「我的過濾規則」目前沒有作用。{ settings-blocking-my-filters-note }您的規則在另一台裝置上有了變更，所以請在這裡重新信任「我的過濾規則」，規則才能執行受信任的 scriptlet。
settings-blocking-my-filters-too-long = 這些過濾規則太長，無法儲存。
settings-blocking-my-filters-not-text = 過濾規則只能包含純文字。
settings-blocking-my-filters-saved = 已儲存。
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = 我的過濾規則
    .placeholder = 一行一條規則，例如 ||ads.example.com^ 或 example.com##.banner
settings-blocking-my-filters-save = 儲存

## The section's Advanced switches

settings-blocking-page-rules = 依照清單隱藏頁面元素並套用網站修正
settings-blocking-trusted-scriptlets = 使用 uBlock Origin 的清單與您信任的清單中受信任的 scriptlet

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = 廣告
settings-blocking-category-trackers = 追蹤器
settings-blocking-category-annoyances = 惱人內容
settings-blocking-category-malware = 詐騙與惡意軟體
settings-blocking-category-fixes = 網站修正
settings-blocking-category-other = 其他

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = 數位指紋追蹤
settings-fingerprinting-description = 數位指紋追蹤是網站不靠 Cookie，而是從螢幕大小、字型與圖形等細節來認出您裝置的方式。{ -brand-short-name } 的保護會讓您的裝置看起來跟別人的一樣，而且很少讓網站故障。
settings-fingerprinting-keywords = fingerprinting rfp canvas webgl strict 數位指紋 指紋 追蹤 嚴格
settings-fingerprinting-windows-label = 數位指紋保護
settings-fingerprinting-windows-all = 在每個視窗
settings-fingerprinting-windows-private = 只在隱私視窗
settings-fingerprinting-windows-off = 關閉
settings-fingerprinting-strict-label = 嚴格數位指紋保護
settings-fingerprinting-restore = 還原 { -brand-short-name } 的預設值
settings-fingerprinting-restored = 已還原 { -brand-short-name } 的預設值。
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = 有些設定與 { -brand-short-name } 的預設值不同
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = 此開關與 { -brand-short-name } 的預設值不同。{ $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = 開啟全部 { $total } 項嚴格設定，保護更強，但可能讓更多網站故障。
settings-fingerprinting-strict-all = 全部 { $total } 項嚴格設定都已開啟，某些網站可能會故障。
settings-fingerprinting-strict-some = { $total } 項嚴格設定中已開啟 { $on } 項。開啟此開關即可使用每一項嚴格設定。
settings-fingerprinting-strict-some-off-one = { $total } 項嚴格設定中已開啟 { $on } 項。「{ $name }」已關閉。開啟此開關即可使用每一項嚴格設定。
settings-fingerprinting-strict-some-off-two = { $total } 項嚴格設定中已開啟 { $on } 項。「{ $first }」與「{ $second }」已關閉。開啟此開關即可使用每一項嚴格設定。
settings-fingerprinting-strict-some-on-one = { $total } 項嚴格設定中已開啟 { $on } 項。只有「{ $name }」開啟。開啟此開關即可使用每一項嚴格設定。
settings-fingerprinting-strict-some-on-two = { $total } 項嚴格設定中已開啟 { $on } 項。只有「{ $first }」與「{ $second }」開啟。開啟此開關即可使用每一項嚴格設定。

## Privacy and protection: Tracking

settings-tracking-label = 追蹤
settings-tracking-keywords = gpc global privacy control do not track dnt tracking query parameters redirect referrer 追蹤 追蹤參數 重新導向 不要追蹤

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = 從您開啟的網址中去除追蹤參數
settings-tracking-bounce = 封鎖重新導向追蹤
settings-tracking-referrer-trim = 永不將頁面的完整網址傳給您接著前往的網站

## Privacy and protection: Data breach warnings

settings-breaches-label = 資料外洩警告
settings-breaches-keywords = breach pwned leak 資料外洩 外洩 洩漏
settings-breaches-warn-label = 遇到過去一年內發生資料外洩的網站時警告
settings-breaches-warn-description = { -brand-short-name } 會用 Have I Been Pwned 的外洩清單檢查網站。只有在此警告開啟時，{ -brand-short-name } 才會從 Mozilla 下載這份清單。

## History and data: Private windows

settings-private-label = 隱私視窗
settings-private-keywords = private notifications downloads always private browsing mode 隱私 隱私瀏覽 無痕 通知 下載
settings-private-always-label = 每個新視窗都開成隱私視窗
settings-private-always-description = 隱私視窗有您的我的最愛，但沒有您的 Workspace 與釘選項目。已經開啟的視窗不會改變。
settings-private-notifications-label = 允許網站從隱私視窗傳送通知
settings-private-notifications-description = 您的系統會在隱私視窗之外顯示每則通知，視窗關閉後通知仍會保留。
settings-private-delete-downloads = 隱私視窗關閉時刪除在其中下載的檔案

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklet
settings-bookmarklets-keywords = bookmarklet javascript favorites 我的最愛 書籤小程式
settings-bookmarklets-run = 執行我的最愛中的 Bookmarklet

## Privacy and protection: Secure DNS

settings-dns-label = 安全 DNS
settings-dns-description = 選擇 { -brand-short-name } 如何查詢您造訪的每個網站的位址。
settings-dns-keywords = dns doh trr dns over https resolver ech 安全 dns 解析器 加密
# The heading over the choice of a DNS resolver.
settings-dns-resolver = 解析器
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = 內部名稱
settings-dns-exceptions-description = 這些網域一律使用您網路的 DNS，例如家中或公司網路上的名稱。

# The three ways to look sites up, each with the line under it.
settings-dns-network = 您網路的 DNS
settings-dns-network-description = 可搭配內部名稱、VPN 與路由器過濾功能使用。您的網路看得到您查詢的網站。
settings-dns-fallback = 加密，失敗時改用備援
settings-dns-fallback-description = 透過下方的解析器查詢網站，失敗時改用您網路的 DNS。
settings-dns-strict = 只使用加密
settings-dns-strict-description = 只透過下方的解析器查詢網站。如果連不上解析器，網站就無法載入。

## History and data: Cookies and site data

settings-cookies-label = Cookie 與網站資料
settings-cookies-keywords = cookies site data storage third party cookie 網站資料 儲存空間 第三方
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookie
settings-cookies-allow-all = 允許所有 Cookie
settings-cookies-partition = 讓每個網站的 Cookie 只留在該網站
settings-cookies-block-trackers = 封鎖追蹤器的 Cookie
settings-cookies-block-unvisited = 封鎖您沒造訪過的網站的 Cookie
settings-cookies-block-other-sites = 封鎖其他網站的 Cookie
settings-cookies-block-all = 封鎖所有 Cookie

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = 以上皆非
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = 新增擴充套件
settings-passwords-save = 儲存
settings-passwords-adding = 正在新增密碼管理工具的擴充套件…
settings-passwords-install-failed = 無法安裝擴充套件。{ -brand-short-name } 下次啟動時會再試一次。
settings-passwords-saved = 已儲存。
settings-passwords-failed = 無法變更密碼管理工具。
settings-passwords-heading = 密碼管理工具
settings-passwords-lead = { -brand-short-name } 不會保存密碼。選擇您的密碼管理工具，{ -brand-short-name } 就會新增對應的擴充套件。

## Passwords: Security keys

settings-security-keys-heading = 安全金鑰
settings-security-keys-lead = 設定硬體安全金鑰的 PIN 碼、查看與移除其中的密碼金鑰，以及新增指紋。
settings-security-keys-open = 管理安全金鑰

## About: Release candidates

settings-release-candidates-label = 候選版本
settings-release-candidates-keywords = release candidate beta updates 候選版本 測試版 更新
settings-release-candidates-receive-label = 接收候選版本更新
settings-release-candidates-receive-description = 在每個版本正式推出前先試用。不論是否開啟，正式版本都還是會送達。

## About: Advanced

settings-log-level-label = 診斷記錄層級
settings-log-level-keywords = log console debug diagnostics 記錄 主控台 除錯 診斷
settings-log-level-choose = 選擇 { -brand-short-name } 要在瀏覽器主控台寫下多少內容
settings-log-level-off = 關閉
settings-log-level-error = 錯誤
settings-log-level-warn = 警告
settings-log-level-info = 資訊
settings-log-level-debug = 除錯
settings-log-level-all = 全部
settings-about-config-label = 進階偏好設定
settings-about-config-description = about:config 中的錯誤數值可能會讓 { -brand-short-name } 故障。
settings-about-config-keywords = about:config preferences 偏好設定 進階設定
settings-about-config-open = 開啟 about:config
settings-troubleshooting-label = 疑難排解資訊
settings-troubleshooting-description = 查看 { -brand-short-name } 與此裝置的詳細資訊，以便在回報問題時提供。
settings-troubleshooting-keywords = about:support troubleshooting support diagnostics 疑難排解 支援 診斷
settings-troubleshooting-open = 開啟 about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = 頁面
settings-console-page-tooltip = 來自頁面本身指令碼的訊息
settings-console-extensions = 擴充套件
settings-console-extensions-tooltip = 來自擴充套件的訊息
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = 來自 { -brand-short-name } 本身的訊息
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = 顯示來自單一擴充套件的訊息
settings-console-all-extensions = 所有擴充套件
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = 擴充套件 { $id }
