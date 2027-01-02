# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = 允許
agents-ask-deny = 拒絕
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = 記住的範圍
agents-ask-site = 代理程式「{ $agent }」想要開啟 { $site }。
agents-ask-site-computer = 代理程式「{ $agent }」想要開啟 { $site }，這是此裝置上的服務。
agents-ask-site-network = 代理程式「{ $agent }」想要開啟 { $site }，這是您區域網路上的裝置。
agents-ask-allow-all-sites = 允許所有網站
agents-ask-downloads = 代理程式「{ $agent }」想要從 { $site } 下載檔案。
agents-ask-downloads-always-allow = 總是允許下載
agents-ask-downloads-always-deny = 總是拒絕下載
agents-ask-downloads-always-allow-site = 總是允許從 { $site } 下載
agents-ask-downloads-always-deny-site = 總是拒絕從 { $site } 下載
agents-ask-uploads = 代理程式「{ $agent }」想要把此裝置上的檔案上傳到 { $site }。
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = 「允許」只會傳送這些檔案。「總是允許」還會依照下方的選擇，讓 { $agent } 不必再詢問就能把 { $folders } 中的檔案傳送給 { $site }。隱藏檔仍會詢問。{ $agent } 現在要求傳送：
agents-ask-uploads-always-allow = 總是允許上傳
agents-ask-uploads-always-deny = 總是拒絕上傳
agents-ask-uploads-always-allow-site = 總是允許上傳到 { $site }
agents-ask-uploads-always-deny-site = 總是拒絕上傳到 { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = 「總是允許」的範圍
agents-ask-uploads-folder-only = 只有此資料夾
agents-ask-uploads-subfolders = 此資料夾與其中的資料夾
agents-ask-devtools = 代理程式「{ $agent }」想要在 { $site } 上使用開發者工具。
agents-ask-devtools-detail = { $agent } 可以讀取 { $site } 頁面的主控台訊息與網路流量，並在這些頁面上執行指令碼。主控台訊息、網路流量與指令碼都可能接觸到帳號資料、登入驗證碼或您輸入的內容。{ -brand-short-name } 會記住您的回答。您可以在「設定」›「代理程式」中變更回答。
agents-ask-devtools-detail-site = { $agent } 可以讀取 { $site } 頁面的主控台訊息與網路流量，並在這些頁面上執行指令碼。主控台訊息、網路流量與指令碼都可能接觸到帳號資料、登入驗證碼或您輸入的內容。{ -brand-short-name } 會記住您對 { $site } 的回答。您可以在「設定」›「代理程式」中變更回答。
agents-ask-markup = 代理程式「{ $agent }」想要在 { $site } 上讀取與新增 Markup 筆記。
agents-ask-remove-notes = 代理程式「{ $agent }」想要移除不是自己新增的 Markup 筆記。
agents-ask-remembered = { -brand-short-name } 會記住您的回答。您可以在「設定」›「代理程式」中變更回答。
agents-ask-remembered-site = { -brand-short-name } 會記住您對 { $site } 的回答。您可以在「設定」›「代理程式」中變更回答。

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
       *[other] { -brand-short-name } 封鎖了被替換的檔案
    }
agents-files-replaced =
    { $count ->
       *[other] 代理程式「{ $agent }」要求把 { $files } 上傳到 { $site }。{ -brand-short-name } 檢查過這次上傳後，{ $files } 被其他檔案替換，所以 { -brand-short-name } 封鎖了替換後的檔案。
    }
agents-files-replaced-settings = 代理程式設定
agents-files-replaced-dismiss = 關閉

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = 代理程式「{ $agent }」想要從 { $site } 開啟應用程式。
agents-ask-app-detail-named = { $site } 要求用 { $app } 開啟 { $scheme } 鏈結。「允許」只會開啟這個鏈結：
agents-ask-app-detail = { $site } 要求用其他應用程式開啟 { $scheme } 鏈結。「允許」只會開啟這個鏈結：
agents-ask-app-always-allow = 總是允許 { $scheme } 鏈結
agents-ask-app-always-deny = 總是拒絕 { $scheme } 鏈結
agents-ask-app-always-allow-site = 總是允許來自 { $site } 的 { $scheme } 鏈結
agents-ask-app-always-deny-site = 總是拒絕來自 { $site } 的 { $scheme } 鏈結

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools = { $site } 向代理程式「{ $agent }」提供了 { $count } 個工具：{ $tools }。要讓 { $agent } 看到並使用這些工具嗎？
agents-ask-tools-more = { $site } 向代理程式「{ $agent }」提供了 { $count } 個工具：{ $tools }，與另外 { $more } 個。要讓 { $agent } 看到並使用這些工具嗎？
agents-ask-tools-detail = 這些工具與其說明是由 { $site } 撰寫的。工具要傳送任何內容之前，只要您對 { $site } 的設定要求詢問，{ -brand-short-name } 仍會先詢問。
agents-ask-tool-call = 代理程式「{ $agent }」想要使用 { $site } 的工具「{ $tool }」。
agents-ask-tool-call-detail = 這個工具由 { $site } 自己的程式碼執行，您在 { $site } 的帳號能做的事，工具都能做。{ $site } 對工具的說明是：{ $description }
agents-ask-tool-call-detail-undescribed = 這個工具由 { $site } 自己的程式碼執行，您在 { $site } 的帳號能做的事，工具都能做。{ $site } 對工具的說明是：（沒有說明）
agents-ask-tool-call-sends = 工具將傳送：{ $sent }
agents-ask-tool-always-allow = 總是允許「{ $tool }」
agents-ask-tool-always-allow-site = 總是允許在 { $site } 上使用「{ $tool }」
agents-ask-tools-always-deny = 總是拒絕此網站的工具
agents-ask-tools-always-deny-site = 總是拒絕 { $site } 的工具

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = 代理程式「{ $agent }」即將傳送：
agents-ask-writes-detail = 在頁面上點擊或輸入後送出了這些請求。要允許嗎？
agents-ask-writes-detail-late = 代理程式點擊或輸入過的頁面，在代理程式完成後送出了這些請求。要允許嗎？
# The last line of the list of requests.
agents-ask-writes-more = 與另外 { $count } 個
agents-ask-writes-always-allow = 總是允許變更
agents-ask-writes-always-deny = 總是拒絕變更
agents-ask-writes-always-allow-sites = 總是允許在 { $sites } 上變更
agents-ask-writes-always-deny-sites = 總是拒絕在 { $sites } 上變更

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = 要將代理程式「{ $agent }」與 { -brand-short-name } 配對嗎？
agents-pair-detail = 代理程式會有另外的視窗與 Workspace，並可以在您的注視下於該 Workspace 中瀏覽。
agents-pair-again = 「{ $agent }」先前配對過。先前工作階段的 Workspace 與權限都會保留。
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = 已隔離
agents-pair-asked-isolated = { $agent } 要求使用隔離的 Workspace。代理程式一開始在每個網站都是登出狀態。
agents-pair-asked-shared = { $agent } 要求使用共用的 Workspace。代理程式可以在每個網站使用您的登入狀態。
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = 改為讓代理程式使用我的登入狀態
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = 改為隔離 Workspace，讓代理程式從登出狀態開始
agents-pair-deny = 拒絕
agents-pair-allow = 配對

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = 工作：{ $task }
agents-pair-fact-client = 用戶端：{ $client }
agents-pair-fact-dir = 啟動位置：{ $dir }
agents-pair-fact-started = 啟動時間：{ $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } 正在控制此 Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } 正在控制此 Workspace。
agents-overlay-stopped = 您已停止 { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = 您已停止 { $agent }。在您按下「繼續」之前，代理程式無法操作。
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } 正在等您：{ $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = 此頁面要您確認自己是真人。請接管後完成確認。
agents-overlay-take = 接管
agents-overlay-take-tooltip = 暫停代理程式，由您自己使用此 Workspace。完成後再把 Workspace 交還給代理程式。
agents-overlay-stop = 停止代理程式
agents-overlay-stop-label = 停止 { $agent }
agents-overlay-stop-tooltip = 停止代理程式並結束進行中的工作。在您按下「繼續」之前，代理程式無法再操作。
agents-overlay-resume = 繼續
agents-overlay-resume-label = 繼續 { $agent }
agents-overlay-resume-tooltip = 讓代理程式重新在此 Workspace 中操作。
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite = 保持禮貌：每個網站每秒最多 { $rate } 個動作
agents-bar-you-control = 您正在控制此 Workspace。
agents-bar-give-back = 將 Workspace 交還給 { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = 您正在控制此 Workspace。「將 Workspace 交還給 { $agent }」按鈕在頁面上方。

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = 正在點擊
agents-did-click = 已點擊
agents-doing-type = 正在輸入
agents-did-type = 已輸入
agents-doing-fill-form = 正在填寫表單
agents-did-fill-form = 已填寫表單
agents-doing-select-option = 正在選擇選項
agents-did-select-option = 已選擇選項
agents-doing-press-keys = 正在按鍵
agents-did-press-keys = 已按鍵
agents-doing-scroll = 正在捲動
agents-did-scroll = 已捲動
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = 正在回應頁面
agents-did-answer-dialog = 已回應對話框
agents-doing-upload = 正在上傳檔案
agents-did-upload = 已上傳檔案
agents-doing-read-notes = 正在讀取 Markup 筆記
agents-did-read-notes = 已讀完 Markup 筆記
agents-doing-add-note = 正在新增 Markup 筆記
agents-did-add-note = 已新增 Markup 筆記
agents-doing-reply-note = 正在回覆 Markup 筆記
agents-did-reply-note = 已回覆 Markup 筆記
agents-doing-remove-note = 正在移除 Markup 筆記
agents-did-remove-note = 已移除 Markup 筆記
agents-doing-list-requests = 正在讀取網路請求
agents-did-list-requests = 已讀完網路請求
agents-doing-read-request = 正在讀取一個網路請求
agents-did-read-request = 已讀完一個網路請求
agents-doing-read-page = 正在讀取頁面
agents-did-read-page = 已讀完頁面
# The agent takes a screenshot.
agents-doing-screenshot = 正在查看頁面
agents-did-screenshot = 已查看頁面
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = 正在讀取一個頁面
agents-did-read-new-page = 已讀取一個頁面
agents-doing-wait = 正在等待頁面
agents-did-wait = 已等待頁面
agents-doing-read-console = 正在讀取主控台
agents-did-read-console = 已讀完主控台
agents-doing-run-script = 正在執行指令碼
agents-did-run-script = 已執行指令碼
agents-doing-read-styles = 正在讀取樣式
agents-did-read-styles = 已讀完樣式
agents-doing-open-tab = 正在開啟分頁
agents-did-open-tab = 已開啟分頁
agents-doing-navigate = 正在前往頁面
agents-did-navigate = 已前往頁面
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first }{ $second }

## Settings › Agents: agent access

agents-access-heading = 代理程式存取
agents-access-switch = 讓 AI 代理程式使用 { -brand-short-name }
agents-status-off = 沒有任何 AI 代理程式可以連上 { -brand-short-name }。
agents-status-on = 已開啟。
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired = 已開啟。已配對 { $count } 個代理程式。
agents-status-on-none = 已開啟。還沒有配對任何代理程式。
agents-problem = 無法啟動代理程式存取。
agents-problem-file = 無法啟動代理程式存取：{ -brand-short-name } 無法讀取已配對代理程式的清單。
agents-problem-directory = 無法啟動代理程式存取：{ -brand-short-name } 無法將代理程式資料夾設為私人。
agents-page-tools-switch = 讓網站提供工具給代理程式
agents-page-tools-description = 網站可以提供 AI 代理程式一些動作，例如搜尋或加入購物車。
agents-page-tools-description-off = 網站可以提供 AI 代理程式一些動作，例如搜尋或加入購物車。開啟代理程式存取後才能變更此設定。
agents-tailnet-switch = 讓您 tailnet 上的 AI 代理程式使用 { -brand-short-name }
agents-tailnet-switch-off = 開啟代理程式存取後才能變更此設定。
agents-tailnet-switch-off-kept = { -brand-short-name } 會保留您的 Tailscale 登入狀態與設定。開啟代理程式存取後才能變更此設定。

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = 每個代理程式的限制
agents-polite-rate-label = 有禮貌的代理程式的速度上限
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = 代理程式的覆蓋卡片上勾選「保持禮貌」時，代理程式在單一網站上每秒最多執行這麼多個動作。
agents-polite-rate-error = 請輸入 1 到 100 的整數。
agents-wait-label = 代理程式等待您回答的時間
agents-wait-description = 代理程式要求做某件事時，{ -brand-short-name } 會顯示詢問，代理程式會等您回答這麼久。
#   $count (Number)
agents-wait-minutes = { $count } 分鐘
agents-wait-hours = { $count } 小時
agents-retention-label = 刪除沒在用的代理程式 Workspace
agents-retention-description = 如果這麼久都沒有工作階段使用代理程式的 Workspace，{ -brand-short-name } 會刪除該 Workspace 與其中的分頁。
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days = { $count } 天後
agents-retention-never = 永不
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = 讓 WebDriver 使用您 Workspace 的 Cookie
agents-webdriver-cookies-description = { -brand-short-name } 會給 WebDriver 開啟的分頁另外的 Workspace 與另外的 Cookie。開啟此設定後，WebDriver 指令碼會取得您的登入狀態。

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = 未連接。
agents-client-connected = 已連接。
agents-client-changed = 此應用程式中有一筆您修改過的 { -brand-short-name } 設定。按「連接」會取代這筆設定。
agents-client-moved = 此應用程式指向的 { -brand-short-name } 已經移動。按「連接」會更新應用程式中的設定。
agents-client-broken = 此應用程式指向的 { -brand-short-name } 不在此裝置上。按「修正」會讓應用程式指向這一份 { -brand-short-name }。
agents-client-missing = 在此裝置上找不到。
agents-client-unreadable = { -brand-short-name } 無法讀取此應用程式的設定，所以維持原狀。
agents-client-connect = 連接
agents-client-connect-label = 連接 { $app }
agents-client-disconnect = 中斷連接
agents-client-disconnect-label = 中斷與 { $app } 的連接
agents-client-fix = 修正
agents-client-fix-label = 修正 { $app }
agents-client-not-changed = { -brand-short-name } 無法變更 { $app } 的設定。請用下方的路徑或 JSON 手動加入 { -brand-short-name }。
agents-client-claude-code-connected = Claude Code 已連接。請開始新的 Claude Code 工作階段以使用 { -brand-short-name }。
agents-client-claude-code-disconnected = Claude Code 已中斷連接。請開始新的 Claude Code 工作階段，讓 Claude Code 停止使用 { -brand-short-name }。
agents-client-claude-desktop-connected = Claude Desktop 已連接。請結束並重新開啟 Claude Desktop 以使用 { -brand-short-name }。
agents-client-claude-desktop-disconnected = Claude Desktop 已中斷連接。請結束並重新開啟 Claude Desktop，讓 Claude Desktop 停止使用 { -brand-short-name }。
agents-client-chatgpt-connected = ChatGPT 桌面應用程式與 Codex 已連接。請重新啟動 ChatGPT 應用程式或 Codex 以使用 { -brand-short-name }。
agents-client-chatgpt-disconnected = ChatGPT 桌面應用程式與 Codex 已中斷連接。請重新啟動 ChatGPT 應用程式與 Codex，讓兩者停止使用 { -brand-short-name }。
agents-client-cursor-connected = Cursor 已連接。請重新啟動 Cursor 以使用 { -brand-short-name }。
agents-client-cursor-disconnected = Cursor 已中斷連接。請重新啟動 Cursor，讓 Cursor 停止使用 { -brand-short-name }。
agents-client-mistral-connected = Mistral Vibe 已連接。請開始新的 Vibe 工作階段以使用 { -brand-short-name }。
agents-client-mistral-disconnected = Mistral Vibe 已中斷連接。請開始新的 Vibe 工作階段，讓 Vibe 停止使用 { -brand-short-name }。
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME 會把每個新視窗帶到最前面，所以 AI 應用程式啟動 { -brand-short-name } 時，{ -brand-short-name } 會開在您目前的視窗上方。若要讓 { -brand-short-name } 留在您目前的視窗後方，請執行 { $command }。
# Shown on a Copy button once it has copied.
agents-copied = 已複製
agents-copy-failed = 無法複製。文字已選取。

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = 還沒有配對任何代理程式
agents-list-empty-body = 您配對的代理程式會顯示在這份清單中。
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces = { $count } 個 Workspace。
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] 此代理程式沒有網站規則。
       *[other] 此代理程式有 { $count } 條網站規則。
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    在其他網站上，「開啟頁面」為{ $open ->
        [allow] 允許
        [deny] 拒絕
       *[ask] 詢問
    }，「進行變更」為{ $changes ->
        [allow] 允許
        [deny] 拒絕
       *[ask] 詢問
    }。
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    在其他網站上，「開啟頁面」為{ $open ->
        [allow] 允許
        [deny] 拒絕
       *[ask] 詢問
    }，「進行變更」為{ $changes ->
        [allow] 允許
        [deny] 拒絕
       *[ask] 詢問
    }，「網站工具」為{ $tools ->
        [off] 關閉
        [on] 開啟
       *[ask] 詢問
    }。
# A link to the agent's page.
agents-row-permissions = 權限
agents-row-permissions-label = { $agent } 的權限
agents-row-unpair = 取消配對
agents-row-unpair-label = 取消與 { $agent } 的配對
# The agent page's Back button, which names the category it goes back to.
agents-page-back = 代理程式
# The window's title while an agent's page shows.
agents-page-title = { $agent } · 設定
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = 權限
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = 取消配對
agents-page-unpair-note = 取消配對會中斷代理程式的連線，並刪除其權限。
agents-page-unpair = 取消與 { $agent } 的配對
agents-unpair-title = 要取消與 { $agent } 的配對嗎？
agents-unpair-body = { $agent } 會立刻中斷連線，{ -brand-short-name } 也會刪除該代理程式的權限。代理程式必須重新配對才能再使用 { -brand-short-name }。
agents-unpair-ok = 取消配對
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces = 同時刪除此代理程式的 { $count } 個 Workspace 與其中的分頁
agents-unpaired = 已取消與 { $agent } 的配對。代理程式的連線已關閉。
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = 未命名的 Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = 詢問
agents-setting-allow = 允許
agents-setting-deny = 拒絕
agents-every-site = 每個網站
agents-every-site-note = 下方有自己規則的網站，會在規則變更的每項設定上依照該規則。
agents-open-name = 開啟頁面
agents-open-every-label = 在每個網站開啟頁面
agents-open-every-ask = 代理程式第一次開啟某個網站時，{ -brand-short-name } 會詢問您，您的回答會成為該網站自己的規則。
agents-open-every-allow = 代理程式不必詢問就能開啟並讀取網站的頁面，但此裝置上的服務與您區域網路上的其他裝置除外。
agents-open-every-deny = 代理程式無法開啟沒有自己規則的網站。
agents-changes-name = 進行變更
agents-changes-every-label = 在每個網站進行變更
agents-changes-every-ask = 代理程式在網站上送出表單或進行其他變更之前，{ -brand-short-name } 會先詢問您。
agents-changes-every-allow = 代理程式不必詢問就能在網站上送出表單並進行其他變更。
agents-changes-every-deny = 代理程式無法在網站上送出表單或進行其他變更。
agents-tools-heading = 網站工具
agents-tools-label = 此代理程式的網站工具
agents-tools-off = 關閉
agents-tools-ask = 詢問
agents-tools-on = 開啟
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = 關閉：此代理程式永遠看不到任何網站的工具。{ -brand-short-name } 會保留此代理程式的個別網站設定與已記住的工具。
agents-tools-ask-note = 詢問：此代理程式每次呼叫工具之前，{ -brand-short-name } 都會詢問您。下方網站自己的規則可以允許或封鎖該網站的工具。
agents-tools-on-note = 開啟：工具呼叫會依照網站的存取層級。已記住的工具不必詢問就會執行。下方網站自己的規則可以允許或封鎖該網站的工具。
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = 請開啟「讓網站提供工具給代理程式」，此代理程式才能使用網站提供的工具。
agents-tools-hint-go = 前往「設定」›「代理程式」
agents-notes-heading = Markup 筆記
agents-notes-remove-label = 移除不是代理程式新增的筆記
agents-notes-remove-what = 代理程式是否可以移除您、其他人或其他代理程式新增的筆記。

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = 有自己規則的網站
agents-rules-add = 新增網站
agents-rules-empty-title = 還沒有網站規則
agents-rules-empty-body = 您對 { -brand-short-name } 詢問的回答會以規則的形式顯示在這裡。
agents-rules-search = 尋找網站規則
# The name of the choice of which rules the list shows.
agents-rules-filter = 顯示
agents-rules-filter-all = 所有規則
agents-rules-filter-open-allowed = 允許開啟頁面
agents-rules-filter-open-denied = 拒絕開啟頁面
agents-rules-filter-changes-allowed = 允許進行變更
agents-rules-filter-changes-denied = 拒絕進行變更
agents-rules-filter-files = 有檔案、開發者工具或應用程式規則
agents-rules-filter-tools = 允許網站工具
#   $query (String) - What the user typed in the search.
agents-rules-no-match = 沒有符合「{ $query }」的規則。
agents-rules-none-of-kind = 沒有這類規則。
agents-rules-clear = 清除
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = 再顯示 { $count } 條
# A mark on a rule the user added since the page opened.
agents-rule-just-added = 剛剛新增
# Opens a rule's settings.
agents-rule-change = 變更規則
agents-rule-label = { $site } 的規則
agents-rule-remove = 移除規則
agents-rule-remove-label = 移除 { $site } 的規則
agents-rule-removed = 已移除 { $site } 的規則。該網站現在套用預設值。
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = 已移除 { $site } 的規則。該網址現在套用 { $parent } 的規則。
agents-not-saved = { -brand-short-name } 無法儲存該項變更。

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = 代理程式可以{ $can }。
agents-rule-summary-cannot = 代理程式不能{ $cannot }。
agents-rule-summary-both = 代理程式可以{ $can }，但不能{ $cannot }。
agents-rule-can-open = 開啟此網站的頁面
agents-rule-cannot-open = 開啟此網站的頁面
agents-rule-can-changes = 進行變更
agents-rule-cannot-changes = 進行變更
agents-rule-can-download = 下載檔案
agents-rule-cannot-download = 下載檔案
agents-rule-can-upload = 從 { $count } 個資料夾上傳
agents-rule-cannot-upload = 上傳檔案
agents-rule-can-devtools = 使用開發者工具
agents-rule-cannot-devtools = 使用開發者工具
agents-rule-can-markup = 使用 Markup 筆記
agents-rule-cannot-markup = 使用 Markup 筆記
agents-rule-can-apps = 開啟 { $count } 個其他應用程式
agents-rule-cannot-apps = 開啟 { $count } 個其他應用程式
agents-rule-cannot-any-app = 開啟其他應用程式
agents-rule-can-tools = 使用此網站的工具
agents-rule-cannot-tools = 使用此網站的工具
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } 記住了此網站的 { $count } 個工具。

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    與每個網站相同（{ $answer ->
        [allow] 允許
        [deny] 拒絕
       *[ask] 詢問
    }）
agents-rule-open-what = 代理程式是否可以開啟並讀取此網站的頁面。
agents-rule-open-label = 在 { $site } 開啟頁面
agents-rule-changes-what = 代理程式是否可以在此網站上送出表單並進行其他變更。
agents-rule-changes-label = 在 { $site } 進行變更
agents-rule-downloads-name = 下載
agents-rule-downloads-what = 代理程式是否可以把此網站的檔案儲存到此裝置。
agents-rule-downloads-label = { $site } 的下載
agents-rule-uploads-name = 上傳
agents-rule-uploads-what = 代理程式是否可以把此裝置上的檔案傳送到此網站。
agents-rule-uploads-label = { $site } 的上傳
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from = 允許從 { $count } 個資料夾上傳
agents-rule-devtools-name = 開發者工具
agents-rule-devtools-what = 代理程式是否可以讀取此網站頁面的主控台訊息與網路流量，並在這些頁面上執行指令碼。
agents-rule-devtools-label = { $site } 的開發者工具
agents-rule-markup-name = Markup 筆記
agents-rule-markup-what = 代理程式是否可以讀取此網站頁面上的筆記、新增筆記與回覆、勾選待辦事項，以及移除代理程式自己的筆記。
agents-rule-markup-label = { $site } 的 Markup 筆記
agents-rule-apps-name = 應用程式
agents-rule-apps-what = 代理程式是否可以用其他應用程式（例如 Zoom）開啟此網站的鏈結。
agents-rule-apps-label = { $site } 的應用程式
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count = { $count } 個應用程式
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = 來自 { $site } 的 { $scheme } 鏈結
agents-rule-tools-name = 網站工具
agents-rule-tools-what = 代理程式是否可以使用此網站提供給代理程式的工具。
agents-rule-tools-label = { $site } 的網站工具
agents-rule-tools-allowed = 已允許
agents-rule-tools-blocked = 已封鎖
agents-rule-tools-cannot-open = 代理程式無法開啟 { $site }，所以 { $site } 無法向代理程式提供工具。
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot = 已封鎖 { $site } 上的工具。已忘記 { $count } 個記住的工具。
agents-rule-tools-forgot = 已忘記 { $site } 上 { $count } 個記住的工具。

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = 已記住的工具
agents-remembered-label = { $site } 上已記住的工具
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = 還沒有。您在工具的詢問中選擇「總是允許」時，{ -brand-short-name } 就會記住該工具。此代理程式的「網站工具」設定為「開啟」時才會出現詢問。
agents-remembered-only-on = 只有在此代理程式的「網站工具」設定為「開啟」時，{ -brand-short-name } 才會使用已記住的工具。
agents-remembered-remove-label = 從 { $site } 移除 { $tool }
agents-remembered-forgot = 已忘記 { $site } 上的 { $tool }。{ -brand-short-name } 下次會再詢問。
agents-upload-folders-title = 上傳資料夾
agents-upload-folders-label = { $site } 的上傳資料夾
agents-upload-folder-remove-label = 從 { $site } 移除 { $path }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = 與其中的資料夾
agents-upload-folder-only = 僅此資料夾
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = 只有此資料夾
agents-upload-folder-narrow-label = 只允許直接位於 { $path } 中的檔案

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = 網站或網址
agents-add-name = 新增網站規則
agents-add-error = 請輸入像 ebay.co.uk 這樣的網站，或貼上網址。
agents-add-open-label = 在新網站開啟頁面
agents-add-open-allow = 開啟頁面：允許
agents-add-open-deny = 開啟頁面：拒絕
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = 套用範圍
agents-add-scope-site = 整個網站
agents-add-empty = 請輸入網站，或貼上代理程式分頁中的網址。
agents-add-exists = { $name } 已經有規則。
agents-add-show-rule = 顯示規則
agents-add-covers-host = 規則涵蓋 { $name } 與其下的每個網址。
agents-add-covers-suffix = 規則只涵蓋 { $site }。{ $site } 底下的每個網站（例如 example.{ $site }）各有自己的規則。
agents-add-covers-site = 規則涵蓋 { $site } 與其下的每個網址。
agents-add-covers-site-example = 規則涵蓋 { $site } 與其下的每個網址，例如 www.{ $site }。
agents-add-covers-site-unless = 規則涵蓋 { $site } 與其下的每個網址，除非某個網址有自己的規則。
agents-add-covers-site-example-unless = 規則涵蓋 { $site } 與其下的每個網址（例如 www.{ $site }），除非某個網址有自己的規則。
# Stands before one of the four sentences above.
agents-add-part-of = { $host } 是 { $site } 的一部分。
agents-added = 已新增 { $name }。

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = 已開啟。已連線到 { $tailnet }。
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = 已開啟。已用 { $login } 連線到 { $tailnet }。
agents-tailnet-connecting = 正在連線到您的 tailnet…
agents-tailnet-failed = { -brand-short-name } 的 Tailscale 輔助程式無法連線到您的 tailnet。
agents-tailnet-sign-in = 登入 Tailscale
agents-tailnet-sign-in-key = 用驗證金鑰檔登入…
agents-tailnet-sign-in-failed = { -brand-short-name } 無法從 Tailscale 取得登入鏈結。請再試一次。
# The title of the window that chooses the file.
agents-tailnet-key-pick = 選擇 Tailscale 驗證金鑰檔
agents-tailnet-key-failed = { -brand-short-name } 無法用驗證金鑰登入。請再試一次。
agents-tailnet-turn-on-failed = 無法開啟透過 Tailscale 的代理程式存取。請確認此裝置允許 { -brand-short-name } 的 Tailscale 輔助程式在您登入時啟動，然後再試一次。
agents-tailnet-turn-off-failed = { -brand-short-name } 無法完全關閉透過 Tailscale 的代理程式存取。請再試一次。
agents-tailnet-off-title = 要關閉透過 Tailscale 的代理程式存取嗎？
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } 會離開您的 tailnet，並清除登入狀態與「Tailscale 詳細資訊」中的每項設定：誰可以連線、代理程式可以在網站上做什麼、「進階」中的網站，以及連線過的應用程式。
agents-tailnet-off-ok = 關閉並清除
agents-tailnet-helper-note = 您離開 { -brand-short-name } 後，{ -brand-short-name } 的 Tailscale 輔助程式仍會讓透過 Tailscale 的代理程式存取保持開啟，並在您登入此裝置時重新啟動。
agents-tailnet-save-failed = { -brand-short-name } 無法儲存變更。請再試一次。
agents-tailnet-list-not-sent = { -brand-short-name } 已儲存變更，但 { -brand-short-name } 的 Tailscale 輔助程式沒有收到新的可連線名單。請再試一次。

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = 您 tailnet 上的代理程式可以透過這個位址連上 { -brand-short-name }：
agents-tailnet-address-label = { -brand-short-name } 的 tailnet 位址
agents-tailnet-address-copy-label = 複製 { -brand-short-name } 的 tailnet 位址
agents-tailnet-copy = 複製
agents-tailnet-apps-setup = AI 應用程式的設定說明
agents-tailnet-app-claude-code-note = 請在終端機中執行這個指令。
agents-tailnet-app-cursor-note = 請把這段內容加入 Cursor 的 mcp.json 檔案。
agents-tailnet-app-codex-note = 請把這段內容加入 Codex 的 config.toml 檔案。
# Stands where an app's name would.
agents-tailnet-app-other = 其他應用程式
agents-tailnet-app-other-note = 在只能執行本機 MCP 伺服器的應用程式中，請新增一個執行這個指令的伺服器。
agents-tailnet-config-label = { $app } 的設定
agents-tailnet-config-copy-label = 複製 { $app } 的設定

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = 誰可以連線
agents-tailnet-who-people = 這些人的裝置
agents-tailnet-who-devices = 以及這些裝置
agents-tailnet-who-select-all = 全選
agents-tailnet-who-select-none = 無
agents-tailnet-who-you = 您
agents-tailnet-who-you-login = 您（{ $login }）
agents-tailnet-who-tag = 標籤為 { $tag } 的裝置
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = 標籤為 { $tag } 的裝置（{ $count }）
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = 無
agents-tailnet-picked-none-added = 尚未新增
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people = { $count } 個人
agents-tailnet-picked-tags = { $count } 個標籤
agents-tailnet-picked-devices = { $count } 台裝置
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first }與 { $second }
agents-tailnet-picked-three = { $first }、{ $second }與 { $third }
agents-tailnet-tag-warning = 任何有此標籤的裝置都可以連線，包含之後才加入的裝置。
agents-tailnet-user-warning = 此人的裝置會取得與您的裝置相同的存取權。

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = 代理程式可以在網站上做什麼
agents-tailnet-access-full = 讀取並操作
agents-tailnet-access-full-description = 代理程式可以開啟任何您沒有封鎖的網站，並點擊、輸入與送出表單。
agents-tailnet-access-read-only = 只能讀取
agents-tailnet-access-read-only-description = 代理程式可以開啟任何您沒有封鎖的網站並讀取其中的頁面，但永遠不能點擊、輸入或送出表單。
agents-tailnet-downloads-switch = 代理程式可以下載檔案
agents-tailnet-uploads-switch = 代理程式可以上傳所選資料夾中的檔案
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = 選擇代理程式可以上傳檔案的資料夾
agents-tailnet-uploads-folder = 代理程式可以上傳 { $folder } 中的檔案。
agents-tailnet-devtools-switch = 代理程式可以使用開發者工具
agents-tailnet-isolated-switch = 代理程式在隔離的 Workspace 中工作
agents-tailnet-isolated-note = 隔離的 Workspace 有自己的登入狀態與 Cookie，所以代理程式無法使用您的登入狀態。
agents-tailnet-combination-warning = 代理程式會以您的登入狀態在網站上操作，所以代理程式讀到的任何頁面，都可能在沒人看著的時候誘騙代理程式在您的帳號中做事。

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = 代理程式可以使用的網站
agents-tailnet-sites-use-empty = 代理程式在每個網站都依照上方的設定。新增網站即可為該網站指定自己的設定。
agents-tailnet-sites-local-note = 若要讓代理程式連上您區域網路上的裝置，請新增該裝置的位址，例如 192.168.1.7。
agents-tailnet-sites-blocked-heading = 代理程式不能開啟的網站
agents-tailnet-sites-blocked-empty = 沒有封鎖任何網站。
agents-tailnet-sites-add = 新增網站…
agents-tailnet-sites-edit = 編輯…
agents-tailnet-sites-edit-label = 編輯 { $site }
agents-tailnet-sites-remove = 移除
agents-tailnet-sites-remove-label = 移除 { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }。代理程式可以{ $allowed }。
agents-tailnet-site-summary-none = { $level }。不能下載、上傳或使用開發者工具。
agents-tailnet-site-can-download = 下載檔案
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = 上傳 { $folder } 中的檔案
agents-tailnet-site-can-devtools = 在此網站使用開發者工具
agents-tailnet-dialog-use-title = 代理程式可以使用的網站
agents-tailnet-dialog-blocked-title = 代理程式不能開啟的網站
agents-tailnet-dialog-site = 網站
agents-tailnet-dialog-site-error = 請輸入網站（例如 example.com）或位址（例如 192.168.1.7）。
agents-tailnet-dialog-access = 存取
agents-tailnet-dialog-downloads = 下載
agents-tailnet-dialog-uploads = 上傳
agents-tailnet-dialog-devtools = 開發者工具
agents-tailnet-dialog-allow = 允許
agents-tailnet-dialog-deny = 拒絕
agents-tailnet-dialog-add = 新增
agents-tailnet-dialog-save = 儲存
agents-tailnet-dialog-cancel = 取消

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = 連線過的應用程式
agents-tailnet-entries-empty = 還沒有應用程式連線過。
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $device } 上的 { $client }
agents-tailnet-entry-workspaces = { $count } 個 Workspace
agents-tailnet-entry-stop = 停止
agents-tailnet-entry-stop-label = 停止 { $name }
agents-tailnet-entry-resume = 繼續
agents-tailnet-entry-resume-label = 繼續 { $name }
agents-tailnet-entry-delete = 刪除 Workspace
agents-tailnet-entry-delete-label = 刪除 { $name } 的 Workspace
agents-tailnet-delete-title = 要刪除 { $name } 的 { $count } 個 Workspace 嗎？
agents-tailnet-delete-body =
    { $count ->
       *[other] { -brand-short-name } 也會刪除 Workspace 中的每個分頁。
    }
agents-tailnet-delete-ok = 刪除

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = 連接 AI 應用程式
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = AI 應用程式的設定說明
# Connect is the button beside each app in the list.
agents-clients-note = 「連接」會把 { -brand-short-name } 加入應用程式的設定，讓應用程式在代理程式存取開啟時可以使用 { -brand-short-name }。
agents-clients-other-heading = 其他應用程式
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = 在其他可執行本機 MCP 伺服器的應用程式中，請新增一個名為 sval 並執行這個檔案的伺服器，或把這段 JSON 貼到應用程式的設定中。
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = sval-mcp 的路徑
agents-clients-copy-path = 複製
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = { -brand-short-name } 的 MCP 設定
agents-clients-copy-json = 複製 JSON
agents-paired-heading = 已配對的代理程式
agents-paired-off = 代理程式存取已關閉。開啟代理程式存取後，才能查看與變更已配對的代理程式。{ -brand-short-name } 會保留代理程式的配對與權限。
agents-paired-loading = 正在載入代理程式…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale 詳細資訊
