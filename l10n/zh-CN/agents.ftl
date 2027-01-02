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

agents-ask-allow = 允许
agents-ask-deny = 拒绝
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = 记住范围
agents-ask-site = 智能体“{ $agent }”想打开 { $site }。
agents-ask-site-computer = 智能体“{ $agent }”想打开 { $site }，这是此设备上的一项服务。
agents-ask-site-network = 智能体“{ $agent }”想打开 { $site }，这是您本地网络中的一台设备。
agents-ask-allow-all-sites = 允许所有网站
agents-ask-downloads = 智能体“{ $agent }”想从 { $site } 下载文件。
agents-ask-downloads-always-allow = 一律允许下载
agents-ask-downloads-always-deny = 一律拒绝下载
agents-ask-downloads-always-allow-site = 一律允许从 { $site } 下载
agents-ask-downloads-always-deny-site = 一律拒绝从 { $site } 下载
agents-ask-uploads = 智能体“{ $agent }”想将此设备上的文件上传到 { $site }。
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = “允许”只发送以下文件。“一律允许”还会按下方所选的范围，让 { $agent } 以后无需再次询问就能将 { $folders } 中的文件发送到 { $site }。隐藏文件仍会询问。{ $agent } 现在请求发送：
agents-ask-uploads-always-allow = 一律允许上传
agents-ask-uploads-always-deny = 一律拒绝上传
agents-ask-uploads-always-allow-site = 一律允许上传到 { $site }
agents-ask-uploads-always-deny-site = 一律拒绝上传到 { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = “一律允许”的范围
agents-ask-uploads-folder-only = 仅此文件夹
agents-ask-uploads-subfolders = 此文件夹及其中的文件夹
agents-ask-devtools = 智能体“{ $agent }”想在 { $site } 上使用开发者工具。
agents-ask-devtools-detail = { $agent } 可以读取 { $site } 页面的控制台消息和网络流量，并在这些页面上运行脚本。控制台消息、网络流量和脚本都可能接触到账户详情、登录验证码或您输入的内容。{ -brand-short-name } 会记住您的回答。您可以在“设置”›“智能体”中更改回答。
agents-ask-devtools-detail-site = { $agent } 可以读取 { $site } 页面的控制台消息和网络流量，并在这些页面上运行脚本。控制台消息、网络流量和脚本都可能接触到账户详情、登录验证码或您输入的内容。{ -brand-short-name } 会记住您对 { $site } 的回答。您可以在“设置”›“智能体”中更改回答。
agents-ask-markup = 智能体“{ $agent }”想在 { $site } 上读取和添加 Markup 笔记。
agents-ask-remove-notes = 智能体“{ $agent }”想移除不是由该智能体添加的 Markup 笔记。
agents-ask-remembered = { -brand-short-name } 会记住您的回答。您可以在“设置”›“智能体”中更改回答。
agents-ask-remembered-site = { -brand-short-name } 会记住您对 { $site } 的回答。您可以在“设置”›“智能体”中更改回答。

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
       *[other] { -brand-short-name } 拦截了被替换的文件
    }
agents-files-replaced =
    { $count ->
       *[other] 智能体“{ $agent }”请求将 { $files } 上传到 { $site }。在 { -brand-short-name } 检查过这次上传之后，{ $files } 被其他文件替换了，因此 { -brand-short-name } 拦截了替换后的文件。
    }
agents-files-replaced-settings = 智能体设置
agents-files-replaced-dismiss = 关闭

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = 智能体“{ $agent }”想从 { $site } 打开一个应用。
agents-ask-app-detail-named = { $site } 请求用 { $app } 打开一个 { $scheme } 链接。“允许”只打开这一个链接：
agents-ask-app-detail = { $site } 请求在其他应用中打开一个 { $scheme } 链接。“允许”只打开这一个链接：
agents-ask-app-always-allow = 一律允许 { $scheme } 链接
agents-ask-app-always-deny = 一律拒绝 { $scheme } 链接
agents-ask-app-always-allow-site = 一律允许来自 { $site } 的 { $scheme } 链接
agents-ask-app-always-deny-site = 一律拒绝来自 { $site } 的 { $scheme } 链接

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

agents-ask-tools =
    { $count ->
       *[other] { $site } 向智能体“{ $agent }”提供 { $count } 个工具：{ $tools }。要让 { $agent } 查看和使用这些工具吗？
    }
agents-ask-tools-more = { $site } 向智能体“{ $agent }”提供 { $count } 个工具：{ $tools }，以及另外 { $more } 个。要让 { $agent } 查看和使用这些工具吗？
agents-ask-tools-detail = 这些工具及其说明都是 { $site } 编写的。如果工具要发送的内容属于您对 { $site } 的设置中需要询问的范围，{ -brand-short-name } 仍会先询问您。
agents-ask-tool-call = 智能体“{ $agent }”想使用 { $site } 的工具“{ $tool }”。
agents-ask-tool-call-detail = 此工具由 { $site } 自己的代码运行，您在 { $site } 上的账户能做的事，此工具都能做。{ $site } 对此工具的说明是：{ $description }
agents-ask-tool-call-detail-undescribed = 此工具由 { $site } 自己的代码运行，您在 { $site } 上的账户能做的事，此工具都能做。{ $site } 对此工具的说明是：（无说明）
agents-ask-tool-call-sends = 此工具将发送：{ $sent }
agents-ask-tool-always-allow = 一律允许“{ $tool }”
agents-ask-tool-always-allow-site = 在 { $site } 上一律允许“{ $tool }”
agents-ask-tools-always-deny = 一律拒绝此网站的工具
agents-ask-tools-always-deny-site = 一律拒绝 { $site } 的工具

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = 智能体“{ $agent }”即将发送：
agents-ask-writes-detail = 在页面中点击或输入后，页面发出了这些请求。要允许吗？
agents-ask-writes-detail-late = 智能体点击或输入过的页面，在智能体操作结束后发出了这些请求。要允许吗？
# The last line of the list of requests.
agents-ask-writes-more = 以及另外 { $count } 个
agents-ask-writes-always-allow = 一律允许写入
agents-ask-writes-always-deny = 一律拒绝写入
agents-ask-writes-always-allow-sites = 一律允许在 { $sites } 上写入
agents-ask-writes-always-deny-sites = 一律拒绝在 { $sites } 上写入

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = 要将智能体“{ $agent }”与 { -brand-short-name } 配对吗？
agents-pair-detail = 智能体会得到一个单独的窗口和 Workspace，并可以在该 Workspace 中浏览，您可以在一旁观看。
agents-pair-again = “{ $agent }”以前配对过。之前会话的 Workspace 和权限都已保留。
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = 已隔离
agents-pair-asked-isolated = { $agent } 请求使用隔离的 Workspace。智能体开始时在所有网站上都未登录。
agents-pair-asked-shared = { $agent } 请求使用共享的 Workspace。智能体可以在所有网站上使用您的登录状态。
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = 改为让智能体使用我的登录状态
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = 改为隔离 Workspace，让智能体以未登录状态开始
agents-pair-deny = 拒绝
agents-pair-allow = 配对

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = 任务：{ $task }
agents-pair-fact-client = 客户端：{ $client }
agents-pair-fact-dir = 启动位置：{ $dir }
agents-pair-fact-started = 启动时间：{ $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } 正在控制此 Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } 正在控制此 Workspace。
agents-overlay-stopped = 您已停止 { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = 您已停止 { $agent }。在您按“恢复”之前，智能体无法操作。
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } 正在等您：{ $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = 此页面要求您确认自己是真人。请接管后完成确认。
agents-overlay-take = 接管
agents-overlay-take-tooltip = 暂停智能体，由您自己使用此 Workspace。用完后再将 Workspace 交还给智能体。
agents-overlay-stop = 停止智能体
agents-overlay-stop-label = 停止 { $agent }
agents-overlay-stop-tooltip = 停止智能体并结束它正在做的事。在您按“恢复”之前，智能体无法再操作。
agents-overlay-resume = 恢复
agents-overlay-resume-label = 恢复 { $agent }
agents-overlay-resume-tooltip = 让智能体重新在此 Workspace 中操作。
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
       *[other] 礼貌模式：在每个网站上每秒最多 { $rate } 次操作
    }
agents-bar-you-control = 您正在控制此 Workspace。
agents-bar-give-back = 将 Workspace 交还给 { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = 您正在控制此 Workspace。“将 Workspace 交还给 { $agent }”按钮位于页面上方。

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = 正在点击
agents-did-click = 已点击
agents-doing-type = 正在输入
agents-did-type = 已输入
agents-doing-fill-form = 正在填写表单
agents-did-fill-form = 已填写表单
agents-doing-select-option = 正在选择选项
agents-did-select-option = 已选择选项
agents-doing-press-keys = 正在按键
agents-did-press-keys = 已按键
agents-doing-scroll = 正在滚动
agents-did-scroll = 已滚动
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = 正在回应页面
agents-did-answer-dialog = 已回应对话框
agents-doing-upload = 正在上传文件
agents-did-upload = 已上传文件
agents-doing-read-notes = 正在读取 Markup 笔记
agents-did-read-notes = 已读完 Markup 笔记
agents-doing-add-note = 正在添加 Markup 笔记
agents-did-add-note = 已添加 Markup 笔记
agents-doing-reply-note = 正在回复 Markup 笔记
agents-did-reply-note = 已回复 Markup 笔记
agents-doing-remove-note = 正在移除 Markup 笔记
agents-did-remove-note = 已移除 Markup 笔记
agents-doing-list-requests = 正在读取网络请求
agents-did-list-requests = 已读完网络请求
agents-doing-read-request = 正在读取一个网络请求
agents-did-read-request = 已读完一个网络请求
agents-doing-read-page = 正在读取页面
agents-did-read-page = 已读完页面
# The agent takes a screenshot.
agents-doing-screenshot = 正在查看页面
agents-did-screenshot = 已查看页面
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = 正在读取一个页面
agents-did-read-new-page = 已读取一个页面
agents-doing-wait = 正在等待页面
agents-did-wait = 已等待页面
agents-doing-read-console = 正在读取控制台
agents-did-read-console = 已读完控制台
agents-doing-run-script = 正在运行脚本
agents-did-run-script = 已运行脚本
agents-doing-read-styles = 正在读取样式
agents-did-read-styles = 已读完样式
agents-doing-open-tab = 正在打开标签页
agents-did-open-tab = 已打开标签页
agents-doing-navigate = 正在前往页面
agents-did-navigate = 已前往页面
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

agents-access-heading = 智能体访问
agents-access-switch = 允许 AI 智能体使用 { -brand-short-name }
agents-status-off = 任何 AI 智能体都无法连接 { -brand-short-name }。
agents-status-on = 已开启。
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
       *[other] 已开启。已配对 { $count } 个智能体。
    }
agents-status-on-none = 已开启。尚未配对任何智能体。
agents-problem = 智能体访问无法启动。
agents-problem-file = 智能体访问无法启动：{ -brand-short-name } 无法读取已配对智能体的列表。
agents-problem-directory = 智能体访问无法启动：{ -brand-short-name } 无法将其智能体文件夹设为私有。
agents-page-tools-switch = 允许网站向智能体提供工具
agents-page-tools-description = 网站可以向 AI 智能体提供搜索、加入购物车之类的操作。
agents-page-tools-description-off = 网站可以向 AI 智能体提供搜索、加入购物车之类的操作。开启智能体访问后才能更改此设置。
agents-tailnet-switch = 允许您 tailnet 中的 AI 智能体使用 { -brand-short-name }
agents-tailnet-switch-off = 开启智能体访问后才能更改此设置。
agents-tailnet-switch-off-kept = { -brand-short-name } 会保留您的 Tailscale 登录和设置。开启智能体访问后才能更改此设置。

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = 对所有智能体的限制
agents-polite-rate-label = 礼貌模式下智能体的速度上限
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = 在智能体的浮层上勾选“礼貌模式”后，智能体在一个网站上每秒最多执行这么多次操作。
agents-polite-rate-error = 请输入 1 到 100 之间的整数。
agents-wait-label = 智能体等待您回答的时间
agents-wait-description = 智能体请求做某件事时，{ -brand-short-name } 会显示提示，智能体会在这段时间内等待您的回答。
#   $count (Number)
agents-wait-minutes =
    { $count ->
       *[other] { $count } 分钟
    }
agents-wait-hours =
    { $count ->
       *[other] { $count } 小时
    }
agents-retention-label = 删除闲置的智能体 Workspace
agents-retention-description = 如果某个智能体的 Workspace 这么长时间没有任何会话使用，{ -brand-short-name } 会删除该 Workspace 及其中的标签页。
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
       *[other] { $count } 天后
    }
agents-retention-never = 永不
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = 允许 WebDriver 使用您 Workspace 的 Cookie
agents-webdriver-cookies-description = { -brand-short-name } 会为 WebDriver 打开的标签页提供一个单独的 Workspace，使用单独的 Cookie。开启此设置后，WebDriver 脚本可以获得您的登录状态。

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = 未连接。
agents-client-connected = 已连接。
agents-client-changed = 此应用中有一条您修改过的 { -brand-short-name } 条目。“连接”会替换该条目。
agents-client-moved = 此应用指向的 { -brand-short-name } 已移动位置。“连接”会更新此应用中的条目。
agents-client-broken = 此应用指向的 { -brand-short-name } 不在此设备上。“修复”会让此应用指向这个 { -brand-short-name }。
agents-client-missing = 在此设备上未找到。
agents-client-unreadable = { -brand-short-name } 无法读取此应用的设置，因此不会改动这些设置。
agents-client-connect = 连接
agents-client-connect-label = 连接 { $app }
agents-client-disconnect = 断开连接
agents-client-disconnect-label = 断开 { $app } 的连接
agents-client-fix = 修复
agents-client-fix-label = 修复 { $app }
agents-client-not-changed = { -brand-short-name } 无法更改 { $app } 的设置。请使用下面的路径或 JSON 手动添加 { -brand-short-name }。
agents-client-claude-code-connected = Claude Code 已连接。请开始新的 Claude Code 会话以使用 { -brand-short-name }。
agents-client-claude-code-disconnected = Claude Code 已断开连接。请开始新的 Claude Code 会话，让 Claude Code 停止使用 { -brand-short-name }。
agents-client-claude-desktop-connected = Claude Desktop 已连接。请退出并重新打开 Claude Desktop 以使用 { -brand-short-name }。
agents-client-claude-desktop-disconnected = Claude Desktop 已断开连接。请退出并重新打开 Claude Desktop，让 Claude Desktop 停止使用 { -brand-short-name }。
agents-client-chatgpt-connected = ChatGPT 桌面应用和 Codex 已连接。请重启 ChatGPT 应用或 Codex 以使用 { -brand-short-name }。
agents-client-chatgpt-disconnected = ChatGPT 桌面应用和 Codex 已断开连接。请重启 ChatGPT 应用和 Codex，让两者都停止使用 { -brand-short-name }。
agents-client-cursor-connected = Cursor 已连接。请重启 Cursor 以使用 { -brand-short-name }。
agents-client-cursor-disconnected = Cursor 已断开连接。请重启 Cursor，让 Cursor 停止使用 { -brand-short-name }。
agents-client-mistral-connected = Mistral Vibe 已连接。请开始新的 Vibe 会话以使用 { -brand-short-name }。
agents-client-mistral-disconnected = Mistral Vibe 已断开连接。请开始新的 Vibe 会话，让 Vibe 停止使用 { -brand-short-name }。
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME 会将每个新窗口都放到最前面，因此 AI 应用启动 { -brand-short-name } 时，{ -brand-short-name } 会盖住您正在使用的窗口。要让 { -brand-short-name } 留在您正在使用的窗口后面，请运行 { $command }。
# Shown on a Copy button once it has copied.
agents-copied = 已复制
agents-copy-failed = 无法复制。文本已选中。

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = 尚未配对任何智能体
agents-list-empty-body = 您配对的智能体会显示在此列表中。
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
       *[other] { $count } 个 Workspace。
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] 此智能体没有网站规则。
       *[other] 此智能体有 { $count } 条网站规则。
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    在其他网站上，“打开页面”为{ $open ->
        [allow] “允许”
        [deny] “拒绝”
       *[ask] “询问”
    }，“进行更改”为{ $changes ->
        [allow] “允许”
        [deny] “拒绝”
       *[ask] “询问”
    }。
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    在其他网站上，“打开页面”为{ $open ->
        [allow] “允许”
        [deny] “拒绝”
       *[ask] “询问”
    }，“进行更改”为{ $changes ->
        [allow] “允许”
        [deny] “拒绝”
       *[ask] “询问”
    }，“网站工具”为{ $tools ->
        [off] “关闭”
        [on] “开启”
       *[ask] “询问”
    }。
# A link to the agent's page.
agents-row-permissions = 权限
agents-row-permissions-label = { $agent } 的权限
agents-row-unpair = 取消配对
agents-row-unpair-label = 取消配对 { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = 智能体
# The window's title while an agent's page shows.
agents-page-title = { $agent } · 设置
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = 权限
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = 取消配对
agents-page-unpair-note = 取消配对会断开智能体的连接，并删除智能体的权限。
agents-page-unpair = 取消配对 { $agent }
agents-unpair-title = 取消配对 { $agent }？
agents-unpair-body = { $agent } 会立即断开连接，{ -brand-short-name } 会删除该智能体的权限。要再次使用 { -brand-short-name }，该智能体必须重新配对。
agents-unpair-ok = 取消配对
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [1] 同时删除此智能体的 Workspace 及其中的标签页
       *[other] 同时删除此智能体的 { $count } 个 Workspace 及其中的标签页
    }
agents-unpaired = 已取消配对 { $agent }。智能体的连接已关闭。
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = 未命名 Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = 询问
agents-setting-allow = 允许
agents-setting-deny = 拒绝
agents-every-site = 每个网站
agents-every-site-note = 下方有自己规则的网站，凡是规则更改过的设置，都以该规则为准。
agents-open-name = 打开页面
agents-open-every-label = 在每个网站上打开页面
agents-open-every-ask = 智能体第一次打开某个网站时，{ -brand-short-name } 会询问您，您的回答会成为该网站自己的规则。
agents-open-every-allow = 智能体无需询问即可打开和读取网站的页面，但此设备上的服务和本地网络中的其他设备除外。
agents-open-every-deny = 智能体无法打开没有自己规则的网站。
agents-changes-name = 进行更改
agents-changes-every-label = 在每个网站上进行更改
agents-changes-every-ask = 智能体在网站上提交表单或进行其他更改之前，{ -brand-short-name } 会询问您。
agents-changes-every-allow = 智能体无需询问即可在网站上提交表单和进行其他更改。
agents-changes-every-deny = 智能体无法在网站上提交表单或进行其他更改。
agents-tools-heading = 网站工具
agents-tools-label = 此智能体的网站工具
agents-tools-off = 关闭
agents-tools-ask = 询问
agents-tools-on = 开启
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = 关闭：此智能体看不到任何网站的工具。{ -brand-short-name } 会保留此智能体针对各网站的设置和已记住的工具。
agents-tools-ask-note = 询问：此智能体每次调用工具之前，{ -brand-short-name } 都会询问您。下方某个网站自己的规则可以允许或阻止该网站的工具。
agents-tools-on-note = 开启：工具调用遵循网站的访问级别。已记住的工具无需询问即可运行。下方某个网站自己的规则可以允许或阻止该网站的工具。
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = 请开启“允许网站向智能体提供工具”，这样此智能体才能使用网站提供的工具。
agents-tools-hint-go = 前往“设置”›“智能体”
agents-notes-heading = Markup 笔记
agents-notes-remove-label = 移除不是由智能体添加的笔记
agents-notes-remove-what = 智能体能否移除由您、其他人或其他智能体添加的笔记。

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = 有自己规则的网站
agents-rules-add = 添加网站
agents-rules-empty-title = 尚无网站规则
agents-rules-empty-body = 您对 { -brand-short-name } 提示的回答会作为规则显示在这里。
agents-rules-search = 查找网站规则
# The name of the choice of which rules the list shows.
agents-rules-filter = 显示
agents-rules-filter-all = 所有规则
agents-rules-filter-open-allowed = 允许打开页面
agents-rules-filter-open-denied = 拒绝打开页面
agents-rules-filter-changes-allowed = 允许进行更改
agents-rules-filter-changes-denied = 拒绝进行更改
agents-rules-filter-files = 有文件、开发者工具或应用规则
agents-rules-filter-tools = 允许网站工具
#   $query (String) - What the user typed in the search.
agents-rules-no-match = 没有与“{ $query }”匹配的规则。
agents-rules-none-of-kind = 没有这类规则。
agents-rules-clear = 清除
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = 再显示 { $count } 条
# A mark on a rule the user added since the page opened.
agents-rule-just-added = 刚刚添加
# Opens a rule's settings.
agents-rule-change = 更改规则
agents-rule-label = { $site } 的规则
agents-rule-remove = 移除规则
agents-rule-remove-label = 移除 { $site } 的规则
agents-rule-removed = 已移除 { $site } 的规则。现在该网站适用默认设置。
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = 已移除 { $site } 的规则。现在该地址适用 { $parent } 的规则。
agents-not-saved = { -brand-short-name } 无法保存这项更改。

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = 智能体可以{ $can }。
agents-rule-summary-cannot = 智能体不能{ $cannot }。
agents-rule-summary-both = 智能体可以{ $can }，但不能{ $cannot }。
agents-rule-can-open = 打开此网站的页面
agents-rule-cannot-open = 打开此网站的页面
agents-rule-can-changes = 进行更改
agents-rule-cannot-changes = 进行更改
agents-rule-can-download = 下载文件
agents-rule-cannot-download = 下载文件
agents-rule-can-upload =
    { $count ->
       *[other] 从 { $count } 个文件夹上传
    }
agents-rule-cannot-upload = 上传文件
agents-rule-can-devtools = 使用开发者工具
agents-rule-cannot-devtools = 使用开发者工具
agents-rule-can-markup = 使用 Markup 笔记
agents-rule-cannot-markup = 使用 Markup 笔记
agents-rule-can-apps =
    { $count ->
       *[other] 打开 { $count } 个其他应用
    }
agents-rule-cannot-apps =
    { $count ->
       *[other] 打开 { $count } 个其他应用
    }
agents-rule-cannot-any-app = 打开其他应用
agents-rule-can-tools = 使用此网站的工具
agents-rule-cannot-tools = 使用此网站的工具
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } 记住了此网站的 { $count } 个工具。

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    与每个网站相同（{ $answer ->
        [allow] 允许
        [deny] 拒绝
       *[ask] 询问
    }）
agents-rule-open-what = 智能体能否打开和读取此网站的页面。
agents-rule-open-label = 在 { $site } 上打开页面
agents-rule-changes-what = 智能体能否在此网站上提交表单和进行其他更改。
agents-rule-changes-label = 在 { $site } 上进行更改
agents-rule-downloads-name = 下载
agents-rule-downloads-what = 智能体能否将此网站的文件保存到此设备。
agents-rule-downloads-label = { $site } 上的下载
agents-rule-uploads-name = 上传
agents-rule-uploads-what = 智能体能否将此设备上的文件发送到此网站。
agents-rule-uploads-label = { $site } 上的上传
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
       *[other] 允许从 { $count } 个文件夹上传
    }
agents-rule-devtools-name = 开发者工具
agents-rule-devtools-what = 智能体能否读取此网站页面的控制台消息和网络流量，并在这些页面上运行脚本。
agents-rule-devtools-label = { $site } 上的开发者工具
agents-rule-markup-name = Markup 笔记
agents-rule-markup-what = 智能体能否读取此网站页面上的笔记、添加笔记和回复、勾掉待办，以及移除智能体自己的笔记。
agents-rule-markup-label = { $site } 上的 Markup 笔记
agents-rule-apps-name = 应用
agents-rule-apps-what = 智能体能否在其他应用（例如 Zoom）中打开此网站的链接。
agents-rule-apps-label = { $site } 上的应用
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
       *[other] { $count } 个应用
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = 来自 { $site } 的 { $scheme } 链接
agents-rule-tools-name = 网站工具
agents-rule-tools-what = 智能体能否使用此网站向智能体提供的工具。
agents-rule-tools-label = { $site } 上的网站工具
agents-rule-tools-allowed = 已允许
agents-rule-tools-blocked = 已阻止
agents-rule-tools-cannot-open = 智能体无法打开 { $site }，因此 { $site } 无法向智能体提供工具。
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
       *[other] 已阻止 { $site } 上的工具。已忘掉 { $count } 个记住的工具。
    }
agents-rule-tools-forgot =
    { $count ->
       *[other] 已忘掉 { $site } 上 { $count } 个记住的工具。
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = 已记住的工具
agents-remembered-label = { $site } 上已记住的工具
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = 暂时没有。当您在工具的提示中选择“一律允许”时，{ -brand-short-name } 会记住该工具。此智能体的“网站工具”设置为“开启”时，才会出现该提示。
agents-remembered-only-on = 只有当此智能体的“网站工具”设置为“开启”时，{ -brand-short-name } 才会使用已记住的工具。
agents-remembered-remove-label = 从 { $site } 移除 { $tool }
agents-remembered-forgot = 已忘掉 { $site } 上的 { $tool }。下次 { -brand-short-name } 会询问。
agents-upload-folders-title = 上传文件夹
agents-upload-folders-label = { $site } 的上传文件夹
agents-upload-folder-remove-label = 从 { $site } 移除 { $path }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = 含其中的文件夹
agents-upload-folder-only = 仅此文件夹
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = 仅此文件夹
agents-upload-folder-narrow-label = 只允许直接位于 { $path } 中的文件

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = 网站或地址
agents-add-name = 添加网站规则
agents-add-error = 请输入 ebay.co.uk 这样的网站，或粘贴一个地址。
agents-add-open-label = 在新网站上打开页面
agents-add-open-allow = 打开页面：允许
agents-add-open-deny = 打开页面：拒绝
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = 适用于
agents-add-scope-site = 整个网站
agents-add-empty = 请输入网站，或从智能体的标签页粘贴一个地址。
agents-add-exists = { $name } 已有规则。
agents-add-show-rule = 显示该规则
agents-add-covers-host = 此规则适用于 { $name } 及其下的每个地址。
agents-add-covers-suffix = 此规则仅适用于 { $site }。{ $site } 下的每个网站（例如 example.{ $site }）各有自己的规则。
agents-add-covers-site = 此规则适用于 { $site } 及其下的每个地址。
agents-add-covers-site-example = 此规则适用于 { $site } 及其下的每个地址，例如 www.{ $site }。
agents-add-covers-site-unless = 此规则适用于 { $site } 及其下的每个地址，有自己规则的地址除外。
agents-add-covers-site-example-unless = 此规则适用于 { $site } 及其下的每个地址（例如 www.{ $site }），有自己规则的地址除外。
# Stands before one of the four sentences above.
agents-add-part-of = { $host } 属于 { $site }。
agents-added = 已添加 { $name }。

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = 已开启。已连接到 { $tailnet }。
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = 已开启。已以 { $login } 的身份连接到 { $tailnet }。
agents-tailnet-connecting = 正在连接您的 tailnet…
agents-tailnet-failed = { -brand-short-name } 的 Tailscale 助手无法连接您的 tailnet。
agents-tailnet-sign-in = 登录 Tailscale
agents-tailnet-sign-in-key = 使用身份验证密钥文件登录…
agents-tailnet-sign-in-failed = { -brand-short-name } 无法从 Tailscale 获取登录链接。请重试。
# The title of the window that chooses the file.
agents-tailnet-key-pick = 选择 Tailscale 身份验证密钥文件
agents-tailnet-key-failed = { -brand-short-name } 无法使用该身份验证密钥登录。请重试。
agents-tailnet-turn-on-failed = 无法开启通过 Tailscale 的智能体访问。请检查此设备是否允许 { -brand-short-name } 的 Tailscale 助手在您登录时启动，然后重试。
agents-tailnet-turn-off-failed = { -brand-short-name } 无法完全关闭通过 Tailscale 的智能体访问。请重试。
agents-tailnet-off-title = 关闭通过 Tailscale 的智能体访问？
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } 会离开您的 tailnet，并清除登录信息和“Tailscale 详情”中的所有设置：谁可以连接、智能体可以在网站上做什么、“高级”中的网站，以及连接过的应用。
agents-tailnet-off-ok = 关闭并清除
agents-tailnet-helper-note = 您退出 { -brand-short-name } 后，{ -brand-short-name } 的 Tailscale 助手会让通过 Tailscale 的智能体访问保持开启，并在您登录此设备时重新启动。
agents-tailnet-save-failed = { -brand-short-name } 无法保存这项更改。请重试。
agents-tailnet-list-not-sent = { -brand-short-name } 已保存这项更改，但 { -brand-short-name } 的 Tailscale 助手没有收到新的可连接者列表。请重试。

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = 您 tailnet 中的智能体可以通过以下地址访问 { -brand-short-name }：
agents-tailnet-address-label = { -brand-short-name } 的 tailnet 地址
agents-tailnet-address-copy-label = 复制 { -brand-short-name } 的 tailnet 地址
agents-tailnet-copy = 复制
agents-tailnet-apps-setup = AI 应用的设置说明
agents-tailnet-app-claude-code-note = 在终端中运行此命令。
agents-tailnet-app-cursor-note = 将此内容添加到 Cursor 的 mcp.json 文件中。
agents-tailnet-app-codex-note = 将此内容添加到 Codex 的 config.toml 文件中。
# Stands where an app's name would.
agents-tailnet-app-other = 其他应用
agents-tailnet-app-other-note = 如果应用只能运行本地 MCP 服务器，请添加一个运行此命令的服务器。
agents-tailnet-config-label = { $app } 的配置
agents-tailnet-config-copy-label = 复制 { $app } 的配置

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = 谁可以连接
agents-tailnet-who-people = 以下人员的设备
agents-tailnet-who-devices = 以及以下设备
agents-tailnet-who-select-all = 全选
agents-tailnet-who-select-none = 无
agents-tailnet-who-you = 您
agents-tailnet-who-you-login = 您（{ $login }）
agents-tailnet-who-tag = 带有 { $tag } 标签的设备
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = 带有 { $tag } 标签的设备（{ $count }）
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = 无
agents-tailnet-picked-none-added = 未添加
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
       *[other] { $count } 人
    }
agents-tailnet-picked-tags =
    { $count ->
       *[other] { $count } 个标签
    }
agents-tailnet-picked-devices =
    { $count ->
       *[other] { $count } 台设备
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first }和 { $second }
agents-tailnet-picked-three = { $first }、{ $second }和 { $third }
agents-tailnet-tag-warning = 任何带有此标签的设备都可以连接，包括以后添加的设备。
agents-tailnet-user-warning = 此人的设备会获得与您的设备相同的访问权限。

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = 智能体可以在网站上做什么
agents-tailnet-access-full = 读取和操作
agents-tailnet-access-full-description = 智能体可以打开任何您没有阻止的网站，并可以点击、输入和提交表单。
agents-tailnet-access-read-only = 仅读取
agents-tailnet-access-read-only-description = 智能体可以打开任何您没有阻止的网站并读取网站的页面，但不能点击、输入或提交表单。
agents-tailnet-downloads-switch = 智能体可以下载文件
agents-tailnet-uploads-switch = 智能体可以从选定的文件夹上传文件
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = 选择智能体可以从中上传文件的文件夹
agents-tailnet-uploads-folder = 智能体可以从 { $folder } 上传文件。
agents-tailnet-devtools-switch = 智能体可以使用开发者工具
agents-tailnet-isolated-switch = 智能体在隔离的 Workspace 中工作
agents-tailnet-isolated-note = 隔离的 Workspace 有独立的登录状态和 Cookie，因此智能体无法使用您的登录状态和 Cookie。
agents-tailnet-combination-warning = 智能体会使用您的登录状态在网站上操作，因此智能体读取的任何页面都可能诱骗智能体在无人看管时对您的账户进行操作。

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = 智能体可以使用的网站
agents-tailnet-sites-use-empty = 智能体在每个网站上都遵循上面的设置。添加网站即可为该网站单独设置。
agents-tailnet-sites-local-note = 要让智能体访问您本地网络中的某台设备，请添加该设备的地址，例如 192.168.1.7。
agents-tailnet-sites-blocked-heading = 智能体不能打开的网站
agents-tailnet-sites-blocked-empty = 没有被阻止的网站。
agents-tailnet-sites-add = 添加网站…
agents-tailnet-sites-edit = 编辑…
agents-tailnet-sites-edit-label = 编辑 { $site }
agents-tailnet-sites-remove = 移除
agents-tailnet-sites-remove-label = 移除 { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }。智能体可以{ $allowed }。
agents-tailnet-site-summary-none = { $level }。不允许下载、上传或使用开发者工具。
agents-tailnet-site-can-download = 下载文件
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = 从 { $folder } 上传文件
agents-tailnet-site-can-devtools = 在此网站上使用开发者工具
agents-tailnet-dialog-use-title = 智能体可以使用的网站
agents-tailnet-dialog-blocked-title = 智能体不能打开的网站
agents-tailnet-dialog-site = 网站
agents-tailnet-dialog-site-error = 请输入网站（例如 example.com）或地址（例如 192.168.1.7）。
agents-tailnet-dialog-access = 访问权限
agents-tailnet-dialog-downloads = 下载
agents-tailnet-dialog-uploads = 上传
agents-tailnet-dialog-devtools = 开发者工具
agents-tailnet-dialog-allow = 允许
agents-tailnet-dialog-deny = 拒绝
agents-tailnet-dialog-add = 添加
agents-tailnet-dialog-save = 保存
agents-tailnet-dialog-cancel = 取消

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = 连接过的应用
agents-tailnet-entries-empty = 尚无应用连接过。
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $device } 上的 { $client }
agents-tailnet-entry-workspaces =
    { $count ->
       *[other] { $count } 个 Workspace
    }
agents-tailnet-entry-stop = 停止
agents-tailnet-entry-stop-label = 停止 { $name }
agents-tailnet-entry-resume = 恢复
agents-tailnet-entry-resume-label = 恢复 { $name }
agents-tailnet-entry-delete = 删除 Workspace
agents-tailnet-entry-delete-label = 删除 { $name } 的 Workspace
agents-tailnet-delete-title =
    { $count ->
        [1] 删除 { $name } 的 Workspace？
       *[other] 删除 { $name } 的 { $count } 个 Workspace？
    }
agents-tailnet-delete-body =
    { $count ->
       *[other] { -brand-short-name } 也会删除其中的每个标签页。
    }
agents-tailnet-delete-ok = 删除

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = 连接 AI 应用
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = AI 应用的设置说明
# Connect is the button beside each app in the list.
agents-clients-note = “连接”会将 { -brand-short-name } 添加到应用的设置中，这样在智能体访问开启期间，该应用就可以使用 { -brand-short-name }。
agents-clients-other-heading = 其他应用
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = 如果其他应用可以运行本地 MCP 服务器，请添加一个名为 sval 并运行此文件的服务器，或将此 JSON 粘贴到应用的配置中。
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = sval-mcp 的路径
agents-clients-copy-path = 复制
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = { -brand-short-name } 的 MCP 配置
agents-clients-copy-json = 复制 JSON
agents-paired-heading = 已配对的智能体
agents-paired-off = 智能体访问已关闭。开启智能体访问后，才能查看和更改已配对的智能体。{ -brand-short-name } 会保留这些智能体的配对和权限。
agents-paired-loading = 正在加载智能体…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale 详情
