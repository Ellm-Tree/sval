# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = 歡迎使用 { -brand-short-name }
first-run-back = 返回
first-run-later = 略過設定
first-run-quit = 離開 { -brand-short-name }
first-run-continue = 繼續
first-run-start-browsing = 開始瀏覽
first-run-try-again = 重試
first-run-cancel = 取消
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = 設定進度
# "Continue" is the label of first-run-continue.
first-run-step-failed = 發生錯誤。請按「繼續」再試一次。

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = 語言
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = 下載進度
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } 無法下載 { $language }。

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = 歡迎使用 { -brand-short-name }
first-run-intro-welcome-body = 先快速看看 { -brand-short-name } 怎麼運作。
first-run-intro-workspaces-heading = 您的分頁都放在 Workspace 裡
first-run-intro-workspaces-body = Workspace 收納您手邊每件事要用的分頁與群組。用分頁上方的切換器在 Workspace 之間切換，用 Split 並排顯示分頁。
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = 按 { $keys } 開啟 Launcher
first-run-intro-launcher-body = 輸入文字就能搜尋網路、跳到任何 Workspace 中開著的分頁，或執行指令。用 @ 捷徑可以搜尋特定網站。
first-run-intro-data-heading = 您的資料屬於您
first-run-intro-data-body = { -brand-short-name } 會封鎖企業追蹤您的各種手法。分頁透過您掌控的儲存空間同步，{ -brand-short-name } 不收集任何個人資料。此裝置上的 AI 助理只有在您同意時才能使用 { -brand-short-name }，您也可以完全關閉 AI。
first-run-intro-next = 下一步
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = 開始使用
first-run-intro-skip = 略過

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = 新分頁
first-run-scene-work-name = 工作
first-run-scene-work-tab-roadmap = 第三季規劃
first-run-scene-work-tab-inbox = 收件匣
# Two tabs shown side by side.
first-run-scene-work-split-review = 設計審查
first-run-scene-work-split-spec = 規格草稿
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = 上線
first-run-scene-work-group-tab-press = 新聞資料
first-run-scene-work-group-tab-status = 狀態頁面
first-run-scene-home-name = 家裡
first-run-scene-home-tab-groceries = 買菜清單
first-run-scene-home-tab-bill = 電費帳單
first-run-scene-home-tab-recipes = 平日晚餐食譜
first-run-scene-home-group-name = 陽台菜園
first-run-scene-home-group-tab-seeds = 種子訂單
first-run-scene-home-group-tab-tomato = 番茄照顧
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = 京都之旅
first-run-scene-trip-tab-flights = 機票
first-run-scene-trip-tab-apartment = 祇園民宿
first-run-scene-trip-tab-tram = 嵐電時刻表
first-run-scene-trip-group-name = 美食
first-run-scene-trip-group-tab-pasteis = 抹茶甜點
first-run-scene-trip-group-tab-market = 錦市場

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = 京都
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = 京
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = 京都祇園民宿
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = 嵐電 · 京都路面電車
first-run-scene-launcher-suggestion-weather = 京都五月天氣
first-run-scene-launcher-suggestion-train = 京都到大阪電車
# What the picture types to search a map site.
first-run-scene-launcher-site-query = 祇園

## The first step's question

first-run-question-heading = 這是您第一次使用 { -brand-short-name } 嗎？
first-run-question-new = 我是第一次用 { -brand-short-name }
first-run-question-new-detail = 在此裝置上設定 { -brand-short-name }。
first-run-question-join = 我在另一台裝置上使用 { -brand-short-name }
first-run-question-join-detail = 把您的 Workspace 帶到此裝置。

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = 選擇您另一台裝置同步的資料夾
first-run-join-folder-body = { -brand-short-name } 會在該資料夾中尋找您的 Workspace。
first-run-choose-folder = 選擇資料夾…
first-run-connect-smb = 連線到 SMB 伺服器…
first-run-connect-webdav = 連線到 WebDAV 伺服器…
first-run-connect-cloud = 連線到 { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = 正在透過 { $where } 設定同步…
first-run-connecting = 正在連線到 { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = 已連線到 { $where }
first-run-folder-chosen = 已選擇資料夾
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = 變更
first-run-choose-another = 選擇其他資料夾
first-run-send-report = 傳送報告…
first-run-start-new-instead = 改為重新開始
first-run-start-syncing-here = 從這裡開始同步
first-run-folder-empty = 沒有其他裝置正在同步到此資料夾。
first-run-folder-empty-icloud = 沒有其他裝置正在同步到此資料夾。如果您剛在此裝置上設定 iCloud Drive，檔案可能還在下載中。

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = 連線到 WebDAV 伺服器
first-run-nextcloud-heading = 連線到 Nextcloud
first-run-smb-heading = 連線到 SMB 伺服器
first-run-smb-host = 伺服器位址
# The name of a shared folder on the server.
first-run-smb-share = 共用資料夾
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = 共用
first-run-smb-user = 使用者名稱
first-run-smb-password = 密碼
first-run-smb-connect = 連線
first-run-smb-choose = 選擇 { $host } 上的資料夾
first-run-smb-not-kept = { -brand-short-name } 無法儲存密碼，所以沒有使用該資料夾。

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = 選擇 { $name } 資料夾
# Goes up to the folder that holds the one shown.
first-run-cloud-up = 返回
first-run-cloud-new-folder = 新增資料夾…
first-run-cloud-folder-name = 資料夾名稱
first-run-cloud-create = 建立
first-run-cloud-use = 使用此資料夾
first-run-cloud-loading = 載入中…
first-run-cloud-creating = 正在建立「{ $name }」…
first-run-cloud-setting-up = 正在設定您的 { $name }…
first-run-cloud-empty = 沒有資料夾
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = 還沒有資料夾。{ -brand-short-name } 只能看到自己在您的 Google Drive 中建立的資料夾。
first-run-cloud-sign-in-failed = { -brand-short-name } 無法登入 { $name }。
first-run-cloud-not-kept = { -brand-short-name } 無法儲存 { $name } 的登入狀態，所以沒有使用該資料夾。

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = 輸入另一台裝置上的代碼
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = 在您的另一台裝置上，前往「設定」›「同步與裝置」›「您的裝置」，選擇「新增裝置…」來顯示代碼。
first-run-code-label = 代碼
first-run-code-wrong = 代碼不正確。請確認另一台裝置上的代碼後再輸入一次。
first-run-waiting-for-service = 正在等待 { $service } 從您的另一台裝置同步…
first-run-waiting = 正在等待您的另一台裝置…
first-run-waiting-note-service = 可能需要幾分鐘。您的另一台裝置也必須儲存到 { $folder }。
first-run-waiting-note = 您的另一台裝置也必須儲存到 { $folder }。
first-run-use-backup = 從備份還原
first-run-join-backup-heading = 輸入您的備份金鑰
first-run-join-backup-body = 您設定同步時，{ -brand-short-name } 曾顯示這把金鑰。請在密碼管理工具中，或在您儲存的檔案或列印的紙本上尋找金鑰。
first-run-backup-label = 備份金鑰
first-run-adopting = 正在開啟您的分頁與設定…
first-run-joined = 您的分頁與設定都到齊了。

## What is wrong with the folder, when joining fails

first-run-problem-gone = 資料夾已經不存在。如果資料夾位於網路磁碟或 USB 磁碟上，請重新連接磁碟。
first-run-problem-denied = { -brand-short-name } 沒有變更資料夾中檔案的權限。
first-run-problem-offline = { -brand-short-name } 無法讀取資料夾。如果資料夾位於網路磁碟上，請確認您已連上網路。
first-run-problem-too-large = { -brand-short-name } 無法開啟資料夾中的某個檔案，因為檔案太大。
first-run-problem-bug = { -brand-short-name } 無法開啟您的分頁與設定。這是 { -brand-short-name } 的問題。請傳送報告，讓問題得以修正。

## Importing from another browser

first-run-import-heading = 從其他瀏覽器帶入您的資料
first-run-import-body = 您開啟的分頁會放進 Workspace。每個設定檔或 Space 會變成一個 { -brand-short-name } Workspace。您的書籤會放進 { -brand-short-name } 的我的最愛選單。
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = 您的 Arc 卡片也會一起帶過來，包含您使用 Arc 的年資。設定完成後就能看到卡片。

## The first Workspace

first-run-workspace-heading = 為您的第一個 Workspace 命名
first-run-workspace-body = Workspace 收納您手邊每件事要用的分頁與群組。
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = 預設 Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = 表情符號

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = 選擇搜尋引擎
first-run-search-join-body = 您的另一台裝置使用 { $engine }，所以 { -brand-short-name } 在這裡也預設使用 { $engine }。
first-run-search-detail-ddg = 不追蹤您。廣告只依搜尋內容顯示。
first-run-search-detail-startpage = Google 的搜尋結果，但沒有 Google 的追蹤。
first-run-search-detail-brave = Brave 自己的搜尋結果。不建立您的個人檔案。
first-run-search-detail-kagi = 付費、無廣告。您可以調高或調低網站的排名。
first-run-search-detail-google = 結果最多。會追蹤您以顯示廣告。
first-run-search-detail-bing = Microsoft 的搜尋。會追蹤您以顯示廣告。
first-run-search-detail-ecosia = 用獲利來種樹。
first-run-search-detail-qwant = 總部在歐洲。不保留您的搜尋紀錄。
first-run-search-detail-perplexity = AI 回答，附上來源鏈結。
first-run-search-detail-wikipedia = 只搜尋 Wikipedia。
first-run-search-kagi = Kagi 需要帳號。
first-run-search-kagi-sign-in = 登入 Kagi
first-run-search-kagi-open = 已開啟新視窗。請在新視窗中登入 Kagi。
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = 再次開啟
first-run-search-kagi-signed-in = 已登入 Kagi。
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = 請登入或註冊 Kagi。完成後此視窗會自動關閉。

## How much to block

first-run-privacy-heading = { -brand-short-name } 應該封鎖多少？
first-run-privacy-off = 不封鎖
first-run-privacy-off-detail = 網站會載入所要求的每個廣告與追蹤器。
first-run-privacy-balanced = 平衡封鎖
first-run-privacy-balanced-detail = 封鎖廣告與追蹤器。大多數網站可照常運作。
first-run-privacy-strict = 嚴格封鎖
first-run-privacy-strict-detail = 還會封鎖 Cookie 彈出視窗、社群媒體按鈕與鏈結中的追蹤器。某些網站可能會故障。
first-run-privacy-always-on = 不論您選哪一個，{ -brand-short-name } 仍會在遇到詐騙與惡意軟體網站時警告您。

## The password manager

first-run-password-manager-heading = 您使用哪一款密碼管理工具？
first-run-password-manager-body = { -brand-short-name } 不會保存您的密碼。選擇您的密碼管理工具，{ -brand-short-name } 就會安裝對應的擴充套件。
# The last choice, after the password managers' names.
first-run-password-manager-none = 以上皆非
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = 未安裝任何密碼擴充套件。您之後可以在「設定」›「密碼」›「密碼管理工具」中選擇。

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = 還有幾件事
first-run-more-body = 您之後可以在「設定」中變更這些選擇。
first-run-more-on = 開啟
first-run-more-off = 關閉
first-run-more-panel-side-title = Workspace 面板
first-run-more-panel-side-text = 選擇 Workspace 面板要放在視窗的哪一側。
first-run-more-panel-side-left = 左側
first-run-more-panel-side-right = 右側
first-run-more-toolbar-title = 網址列
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = 選擇網址列的位置。Zero-G 會讓網址列浮在頁面上方，並隱藏 Workspace 面板。
# The address bar goes above the page.
first-run-more-toolbar-above = 頂端
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = 面板
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI 助理
first-run-more-agents-text = 讓此裝置上的 AI 助理使用 { -brand-short-name }。每個助理仍須先經過您核准。
# A checkbox under the AI assistants setting.
first-run-more-tools = 讓網站提供工具給 AI 助理
first-run-more-tools-detail = 網站可以提供工具給代理程式，例如搜尋商店或比較商品。每個網站都須先經過您核准。
first-run-more-default-browser-title = 預設瀏覽器
first-run-more-default-browser-text = 將 { -brand-short-name } 設為您的預設瀏覽器。
first-run-more-default-browser-yes = 是
first-run-more-default-browser-no = 否
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = 直接與您的其他裝置同步 Workspace，在同一個網路或 Tailscale 這類私人網路上，變更幾秒內就會送達。

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = 歡迎，{ $title }。
first-run-welcome-card = 歡迎使用 { -brand-short-name }！這是您的 { -brand-short-name } 卡片，紀念您加入 { -brand-short-name } 的小禮物。希望您喜歡這張 { -brand-short-name } 卡片。有任何意見都歡迎告訴我們。
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = 歡迎使用 { -brand-short-name }！這是您的 { -brand-short-name } 卡片，紀念您加入 { -brand-short-name } 的小禮物。您曾是 Arc 的使用者，所以我們把您 Arc 卡片上的資料也帶了過來。希望您喜歡這張 { -brand-short-name } 卡片。有任何意見都歡迎告訴我們。
first-run-welcome-sync-new = 您的分頁目前只儲存在此裝置上。
first-run-welcome-sync-join = 您的 Workspace 會透過您選擇的資料夾與另一台裝置同步。
first-run-welcome-sync-here = 您的 Workspace 會透過您選擇的資料夾同步。
first-run-welcome-set-up-sync = 設定同步
first-run-welcome-importing = { -brand-short-name } 正在從 { $browser } 帶入您的資料。
first-run-welcome-imported = { -brand-short-name } 已從 { $browsers } 帶入您的資料。

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = 選擇您的裝置共用的資料夾

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } 卡片
first-run-card-saved = 已儲存到您的下載資料夾，檔名為 { $file }。
first-run-card-save-failed = 無法儲存圖片。
# The dialog's title.
first-run-card-dialog-title = 您的 { -brand-short-name } 卡片
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = 開始使用 Arc
first-run-card-fact-sval = 開始使用 { -brand-short-name }
first-run-card-fact-next = 下一顆星
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = 開啟的分頁
first-run-card-stat-favorites = 我的最愛
first-run-card-stat-pins = 釘選項目
first-run-card-stat-devices = 同步過的裝置
first-run-card-stat-rules = 「我的過濾規則」中的規則
first-run-card-stat-blocked = 此裝置上封鎖的追蹤器與廣告
# The button that saves the card's picture.
first-run-card-save = 儲存圖片
first-run-card-done = 完成

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } 不接受您輸入的使用者名稱與密碼。
first-run-remote-cloud-sign-in = { $name } 不接受 { -brand-short-name } 的登入。
first-run-remote-smb-denied-folder = { $host } 接受了使用者名稱與密碼，但該帳號無權存取您選擇的資料夾。
first-run-remote-smb-denied-share = { $host } 接受了使用者名稱與密碼，但該帳號無權存取您輸入的共用資料夾。
first-run-remote-cloud-denied = 您的 { $name } 不允許 { -brand-short-name } 開啟您選擇的資料夾。
first-run-remote-smb-gone-folder = { -brand-short-name } 在 { $host } 上找不到您選擇的資料夾。
first-run-remote-smb-gone-share = { -brand-short-name } 在 { $host } 上找不到您輸入的共用資料夾。
first-run-remote-cloud-gone-folder = { -brand-short-name } 在您的 { $name } 中找不到您選擇的資料夾。
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } 在您的 { $name } 中找不到任何儲存空間。請在瀏覽器分頁中開啟 { $name } 設定儲存空間後再試一次。
first-run-remote-cloud-refused = { -brand-short-name } 無法開啟您的 { $name }，因為 { $name } 傳回了錯誤：{ $code }。
first-run-remote-cloud-unreadable = { -brand-short-name } 無法開啟您的 { $name }，因為 { -brand-short-name } 讀不懂 { $name } 傳回的內容。
first-run-remote-cloud-setting-up = { $name } 還在設定您的儲存空間。請過幾分鐘再試一次。
first-run-remote-smb-unreachable = { -brand-short-name } 無法連上 { $host }。請檢查伺服器位址，並確認此裝置與伺服器在同一個網路上。
first-run-remote-cloud-unreachable = { -brand-short-name } 無法連上 { $name }。請檢查網路連線。
first-run-remote-webdav-sign-in = { $host } 不接受您輸入的使用者名稱與密碼。
first-run-remote-webdav-denied = { $name } 不允許 { -brand-short-name } 開啟該資料夾。
first-run-remote-webdav-gone = { -brand-short-name } 在 { $host } 找不到 WebDAV 資料夾。請檢查伺服器位址。
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } 在 { $name } 上找不到資料夾「{ $folder }」。
first-run-remote-webdav-not-webdav = { $host } 在您輸入的位址沒有提供 WebDAV。請檢查伺服器位址。
first-run-remote-webdav-certificate = 此裝置不信任 { $host } 使用的憑證。
first-run-remote-webdav-refused = { -brand-short-name } 無法開啟該資料夾，因為 { $name } 傳回了錯誤：{ $code }。
first-run-remote-webdav-unreachable = { -brand-short-name } 無法透過 HTTPS 連上 { $host }。請檢查伺服器位址與您的網路連線。
first-run-remote-nextcloud-gone = { -brand-short-name } 在 { $name } 上找不到您的檔案。
first-run-remote-nextcloud-not-webdav = { -brand-short-name } 無法開啟 Nextcloud 上的資料夾。
first-run-remote-nextcloud-missing = { -brand-short-name } 在 { $host } 找不到 Nextcloud。請檢查伺服器位址。
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } 無法登入 Nextcloud。
first-run-remote-make-refused = { -brand-short-name } 無法建立資料夾，因為 { $name } 傳回了錯誤：{ $code }。
first-run-remote-make-not-made = { $name } 無法用該名稱建立資料夾。請換個名稱再試。
first-run-remote-make-denied = { $name } 不允許 { -brand-short-name } 建立該資料夾。
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = 如果 macOS 詢問是否允許 { -brand-short-name } 使用「{ $label }」，請選擇「永遠允許」。
