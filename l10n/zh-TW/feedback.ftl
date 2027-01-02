# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = 送出意見回饋
# The name of the field the message is typed in.
feedback-message-label = 訊息
feedback-message-placeholder = 問題、點子，什麼都可以。如果出了狀況，您當時在做什麼？
feedback-email = 電子郵件（選填）
feedback-reply-title = 需要協助的話請留下電子郵件
feedback-reply-body = 沒有您的電子郵件地址，我們就無法回覆或協助您排解問題。只要留下電子郵件地址，我們都會回覆。
feedback-privacy-note = { -brand-short-name } 只會傳送這裡列出的內容。除非您留下電子郵件，否則報告中沒有任何可識別您身分的資訊，{ -brand-short-name } 的伺服器也不會保留您的 IP 位址。
feedback-cancel = 取消
feedback-send = 傳送
feedback-sending = 傳送中…
# The Send button after a send has failed.
feedback-send-again = 再傳送一次
feedback-close = 關閉
feedback-thanks = 謝謝，已送出您的意見回饋。
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = 參考編號：{ $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = 傳送報告…
feedback-report-sent = 已傳送報告

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = 隨意見回饋一起傳送
feedback-list-meta = { $count } 個項目 · { $size }
# A mark on an item that can't be left out.
feedback-tag-always = 一律傳送
# A mark on a crash that was sent before.
feedback-tag-sent = 已傳送
feedback-too-large = 太大，無法傳送
# Opens an item to show exactly what would be sent.
feedback-view = 檢視

## An item opened with View

feedback-back = 返回
feedback-view-meta = { $size } · 與傳送內容完全相同
feedback-view-meta-too-large = { $size } · 太大，無法傳送
feedback-crash-explanation = 當機快照是二進位資料，所以這裡顯示的是快照的內容。如果傳送快照，會以磁碟上的原樣傳送。
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = 大小
feedback-crash-time = 時間
# The kind of process that crashed.
feedback-crash-process = 處理程序
feedback-crash-id = 當機 ID
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = 處理程序已載入的程式庫
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = 處理程序已載入的程式庫 · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = 當機的附註，會以 extra.json 隨快照一起傳送

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = 無法連上 { -brand-short-name } 的意見回饋伺服器
feedback-unreachable-body = { -brand-short-name } 無法連線到 feedback.sval.app。請檢查網路連線以及 Proxy 或防火牆設定後再傳送一次。
feedback-offline-title = 您目前離線
feedback-offline-body = 請連上網路後再傳送一次。您的訊息與選擇都會保留。
feedback-server-title = { -brand-short-name } 的意見回饋伺服器發生問題
feedback-server-body = feedback.sval.app 回應了錯誤 { $status }。這是 { -brand-short-name } 這邊的問題。請過幾分鐘再試一次。
feedback-server-body-no-status = feedback.sval.app 沒有回應。這是 { -brand-short-name } 這邊的問題。請過幾分鐘再試一次。
feedback-rejected-title = { -brand-short-name } 的意見回饋伺服器沒有接受報告
# Under feedback-rejected-title.
feedback-rejected-body = 意見回饋伺服器回應了錯誤 { $status }。
feedback-rejected-body-no-status = 意見回饋伺服器沒有接受報告。
feedback-collect-title = 無法收集報告內容
feedback-collect-body = { -brand-short-name } 無法整理要隨意見回饋一起傳送的內容。
feedback-try-again = 重試

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name } 版本與您的系統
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
    { -brand-short-name } { $version }，build { $build }，{ $channel } 頻道 · { $rosetta ->
        [true] { $arch } 上的 { $os }，透過 Rosetta 執行
       *[false] { $arch } 上的 { $os }
    } · { $troubleshoot ->
        [true] 處於疑難排解模式
       *[false] 未處於疑難排解模式
    } · { $locale }
feedback-part-log = { -brand-short-name } 的錯誤記錄
feedback-part-log-description = { -brand-short-name } 與瀏覽器本身的程式碼最近寫下的警告與錯誤。不含網址、檔案路徑或名稱。
feedback-part-state = { -brand-short-name } 的狀態
feedback-part-state-description = 同步與 Crosslink Sync 是否正常運作、您的保護設定、上次更新，以及 { -brand-short-name } 已執行多久。還有您的裝置、視窗、Workspace、群組、Split、分頁、釘選項目、我的最愛與已配對代理程式的數量。不含名稱、標題或網址。
feedback-part-system = 記憶體、磁碟與桌面
feedback-part-system-description = 此裝置的記憶體與可用磁碟空間（取概數），以及 { -brand-short-name } 處理程序的數量與記憶體用量。在 Linux 上還包含您的桌面環境、Wayland 或 X11，以及 { -brand-short-name } 的套件。
feedback-part-prefs = 您變更過的瀏覽器設定
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = 每個不是預設值的設定名稱與值，例如 browser.startup.page = 3。內容為文字的設定（例如您的首頁）只會顯示為 「(changed)」。
feedback-part-extensions = 已安裝的擴充套件 · { $count }
feedback-part-extensions-description = 名稱、ID、版本、是否開啟，以及是否能與 { -brand-short-name } 搭配運作。不含擴充套件的檔案或設定。
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }。名稱、ID、版本、是否開啟，以及是否能與 { -brand-short-name } 搭配運作。不含擴充套件的檔案或設定。
feedback-part-extensions-description-more = { $names }，與另外 { $more } 個。名稱、ID、版本、是否開啟，以及是否能與 { -brand-short-name } 搭配運作。不含擴充套件的檔案或設定。
feedback-part-graphics = 顯示卡與驅動程式
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } 搭配 { $compositor }，以及驅動程式版本。還有哪些硬體加速功能已關閉或失敗，以及每台顯示器的大小、更新頻率、縮放比例與 HDR 狀態。
feedback-part-graphics-description-no-gpu = 您的顯示卡搭配 { $compositor }，以及驅動程式版本。還有哪些硬體加速功能已關閉或失敗，以及每台顯示器的大小、更新頻率、縮放比例與 HDR 狀態。
feedback-part-graphics-description-no-compositor = { $gpu } 搭配其合成器，以及驅動程式版本。還有哪些硬體加速功能已關閉或失敗，以及每台顯示器的大小、更新頻率、縮放比例與 HDR 狀態。
feedback-part-graphics-description-unknown = 您的顯示卡搭配其合成器，以及驅動程式版本。還有哪些硬體加速功能已關閉或失敗，以及每台顯示器的大小、更新頻率、縮放比例與 HDR 狀態。
feedback-part-crashes = 當機清單 · { $count }
feedback-part-crashes-description = 最近每次當機的 ID 與時間。不含快照本身。

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = 瀏覽器當機快照 · { $time }
feedback-crash-title-content = 分頁當機快照 · { $time }
feedback-crash-title-other = { $process } 處理程序當機快照 · { $time }
feedback-crash-description-main = { -brand-short-name } 主處理程序的記憶體副本，以及該處理程序已載入的程式庫。
feedback-crash-description-content = 當機分頁的記憶體副本，以及該分頁已載入的程式庫。
feedback-crash-description-other = 當機的 { $process } 處理程序的記憶體副本，以及該處理程序已載入的程式庫。
# A warning under a crash snapshot's description.
feedback-crash-warning = 可能包含您當時開啟的頁面的部分內容。
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = 當機 · { $time }
feedback-crash-sent-description = 已從這次當機後出現的當機對話框傳送。
