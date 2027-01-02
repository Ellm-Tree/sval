# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = 发送反馈
# The name of the field the message is typed in.
feedback-message-label = 留言
feedback-message-placeholder = 遇到的问题、想法，什么都可以。如果出了问题，您当时在做什么？
feedback-email = 邮箱（可选）
feedback-reply-title = 如需帮助，请留下邮箱地址
feedback-reply-body = 没有您的邮箱地址，我们就无法回复或帮您排查问题。只要留下邮箱地址，我们都会回复。
feedback-privacy-note = { -brand-short-name } 只发送此处列出的内容。除非您留下邮箱地址，否则报告中没有任何可识别您身份的信息，{ -brand-short-name } 的服务器也不会保留您的 IP 地址。
feedback-cancel = 取消
feedback-send = 发送
feedback-sending = 正在发送…
# The Send button after a send has failed.
feedback-send-again = 重新发送
feedback-close = 关闭
feedback-thanks = 谢谢，您的反馈已发送。
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = 参考编号：{ $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = 发送报告…
feedback-report-sent = 报告已发送

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = 随反馈一同发送
feedback-list-meta =
    { $count ->
       *[other] { $count } 项 · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = 始终发送
# A mark on a crash that was sent before.
feedback-tag-sent = 已发送
feedback-too-large = 太大，无法发送
# Opens an item to show exactly what would be sent.
feedback-view = 查看

## An item opened with View

feedback-back = 返回
feedback-view-meta = { $size } · 与发送内容完全一致
feedback-view-meta-too-large = { $size } · 太大，无法发送
feedback-crash-explanation = 崩溃快照是二进制文件，因此这里显示的是快照中包含的内容。如果发送快照，会按磁盘上的原样发送。
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = 大小
feedback-crash-time = 时间
# The kind of process that crashed.
feedback-crash-process = 进程
feedback-crash-id = 崩溃 ID
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = 进程已加载的库
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = 进程已加载的库 · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = 崩溃的附注信息，作为 extra.json 随快照一同发送

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = 无法连接 { -brand-short-name } 的反馈服务器
feedback-unreachable-body = { -brand-short-name } 无法连接到 feedback.sval.app。请检查您的互联网连接以及代理或防火墙设置，然后重新发送。
feedback-offline-title = 您处于离线状态
feedback-offline-body = 请连接互联网，然后重新发送。您的留言和所选内容都已保留。
feedback-server-title = { -brand-short-name } 的反馈服务器出了问题
feedback-server-body = feedback.sval.app 返回了错误 { $status }。问题出在 { -brand-short-name } 这边。请过几分钟再试。
feedback-server-body-no-status = feedback.sval.app 没有响应。问题出在 { -brand-short-name } 这边。请过几分钟再试。
feedback-rejected-title = { -brand-short-name } 的反馈服务器未接受此报告
# Under feedback-rejected-title.
feedback-rejected-body = 反馈服务器返回了错误 { $status }。
feedback-rejected-body-no-status = 反馈服务器未接受此报告。
feedback-collect-title = 无法收集报告内容
feedback-collect-body = { -brand-short-name } 无法整理随反馈一同发送的内容。
feedback-try-again = 重试

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name } 版本和您的系统
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }，构建 { $build }，{ $channel } 通道 · { $rosetta ->
        [true] { $os }，{ $arch }，通过 Rosetta 运行
       *[false] { $os }，{ $arch }
    } · { $troubleshoot ->
        [true] 处于排障模式
       *[false] 未处于排障模式
    } · { $locale }
feedback-part-log = { -brand-short-name } 的错误日志
feedback-part-log-description = { -brand-short-name } 和浏览器自身代码最近写入的警告与错误。不含地址、文件路径或名称。
feedback-part-state = { -brand-short-name } 的状态
feedback-part-state-description = 同步和 Crosslink Sync 是否正常、您的保护设置、上次更新，以及 { -brand-short-name } 已运行多久。您的设备、窗口、Workspace、群组、Split、标签页、固定项、收藏和已配对智能体的数量。不含名称、标题或地址。
feedback-part-system = 内存、磁盘和桌面
feedback-part-system-description = 此设备取整后的内存和可用磁盘空间，以及 { -brand-short-name } 的进程数量和内存占用。在 Linux 上，还包括您的桌面环境、Wayland 或 X11，以及 { -brand-short-name } 的软件包。
feedback-part-prefs = 您更改过的浏览器设置
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = 每项已偏离默认值的设置的名称和值，例如 browser.startup.page = 3。保存文本的设置（例如您的主页）只显示为“(changed)”。
feedback-part-extensions = 已安装的扩展 · { $count }
feedback-part-extensions-description = 名称、ID、版本、是否开启，以及是否兼容 { -brand-short-name }。不含扩展的文件或设置。
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }。名称、ID、版本、是否开启，以及是否兼容 { -brand-short-name }。不含扩展的文件或设置。
feedback-part-extensions-description-more = { $names }，以及另外 { $more } 个。名称、ID、版本、是否开启，以及是否兼容 { -brand-short-name }。不含扩展的文件或设置。
feedback-part-graphics = 显卡和驱动程序
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } 和 { $compositor }，以及显卡驱动程序版本。哪些硬件加速功能已关闭或出错，以及每台显示器的尺寸、刷新率、缩放比例和 HDR 状态。
feedback-part-graphics-description-no-gpu = 您的显卡和 { $compositor }，以及显卡驱动程序版本。哪些硬件加速功能已关闭或出错，以及每台显示器的尺寸、刷新率、缩放比例和 HDR 状态。
feedback-part-graphics-description-no-compositor = { $gpu } 及其合成器，以及显卡驱动程序版本。哪些硬件加速功能已关闭或出错，以及每台显示器的尺寸、刷新率、缩放比例和 HDR 状态。
feedback-part-graphics-description-unknown = 您的显卡及其合成器，以及显卡驱动程序版本。哪些硬件加速功能已关闭或出错，以及每台显示器的尺寸、刷新率、缩放比例和 HDR 状态。
feedback-part-crashes = 崩溃列表 · { $count }
feedback-part-crashes-description = 最近每次崩溃的 ID 和时间。不含快照本身。

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = 浏览器崩溃快照 · { $time }
feedback-crash-title-content = 标签页崩溃快照 · { $time }
feedback-crash-title-other = { $process } 进程崩溃快照 · { $time }
feedback-crash-description-main = { -brand-short-name } 主进程内存的副本，以及主进程已加载的库。
feedback-crash-description-content = 崩溃标签页内存的副本，以及该标签页已加载的库。
feedback-crash-description-other = 崩溃的 { $process } 进程内存的副本，以及该进程已加载的库。
# A warning under a crash snapshot's description.
feedback-crash-warning = 可能包含您当时打开的页面的部分内容。
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = 崩溃 · { $time }
feedback-crash-sent-description = 已在此次崩溃后出现的崩溃对话框中发送。
