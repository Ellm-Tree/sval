# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = 正在尋找其他瀏覽器…
import-none-found = 在此裝置上找不到其他瀏覽器。
# The name of the list of browsers.
import-sources-label = 瀏覽器
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
       *[other] 找到 { $count } 個可匯入的瀏覽器。
    }
import-add-file = 匯入書籤檔…
# "Export" is a command in the other browser.
import-add-file-hint = 若要取得書籤檔，請開啟其他瀏覽器的書籤管理員並選擇「匯出」。
# The title of the window that picks a bookmarks file.
import-pick-file-title = 匯入書籤檔
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc 匯出檔
import-could-not-read = 無法讀取 { $name }。

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = 一組一組的分頁，例如工作一組、家裡一組。
import-term-favorites = 我的最愛
import-term-favorites-meaning = 可以從任何 Workspace 開啟的鏈結。

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = 書籤檔
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = 隱藏 { $title } 的詳細資訊
import-row-show-details = 顯示 { $title } 的詳細資訊
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = 若要從 { $browser } 匯入，請在「系統設定」›「隱私權與安全性」›「完整取用磁碟」中允許 { -brand-short-name }。
import-row-open-system-settings = 開啟系統設定
import-row-unreadable-file = 無法讀取此檔案。
import-row-unreadable-browser = 無法讀取此瀏覽器。
import-row-quit-first = { $browser } 開啟時無法讀取 { $browser }。請結束 { $browser } 後再試一次。
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }：{ $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces = { $windows } 個 Workspace、{ $tabs } 個分頁
import-summary-workspaces-bookmarks = { $windows } 個 Workspace、{ $tabs } 個分頁、{ $bookmarks } 個書籤
import-summary-spaces = { $windows } 個 Space、{ $tabs } 個分頁
import-summary-spaces-bookmarks = { $windows } 個 Space、{ $tabs } 個分頁、{ $bookmarks } 個書籤
import-summary-bookmarks = { $bookmarks } 個書籤
import-summary-nothing = 沒有可匯入的項目
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted = { $bookmarks } 個書籤。開啟的分頁已加密。
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread = { $summary }。有 { $count } 個設定檔無法讀取。
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }。請結束 { $browser } 後再試一次。
# Both of the above.
import-summary-unread-held = { $summary }。有 { $count } 個設定檔無法讀取。請結束 { $browser } 後再試一次。

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = 「{ $name }」
import-folded-no-workspace = 不匯入 Workspace
import-folded-no-space = 不匯入 Space
import-folded-workspaces = { $total } 個 Workspace 中的 { $kept } 個
import-folded-spaces = { $total } 個 Space 中的 { $kept } 個
import-folded-bookmarks-favorites = 書籤匯入我的最愛
import-folded-bookmarks-favorites-later = 書籤匯入我的最愛
import-folded-bookmarks-workspace = 書籤匯入「{ $name }」
import-folded-bookmarks-workspace-later = 書籤匯入「{ $name }」
import-folded-no-bookmarks = 不匯入書籤
import-folded-no-bookmarks-later = 不匯入書籤
import-folded-history = 瀏覽紀錄
import-folded-history-later = 瀏覽紀錄
import-folded-no-history = 不匯入瀏覽紀錄
import-folded-no-history-later = 不匯入瀏覽紀錄
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } 會將開啟的分頁加密保存，所以這些分頁無法匯入。若要帶入開啟的分頁，請在 { $browser } 中選擇「將所有分頁加入書籤…」，再把該資料夾匯入 Workspace。
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = 每個 Space 會變成一個 Workspace
import-isolated-hint = 隔離的 Workspace 有自己的登入狀態。其中的網站不會知道您在另一個 Workspace 登入了同一個網站。
# A switch on each Workspace's line.
import-isolated = 隔離
import-isolated-title = 隔離：這裡的網站看不到其他 Workspace 的登入狀態
# The names of the field that holds a Workspace's name.
import-window-name-label = { $source } 第 { $number } 個 Workspace 的 Workspace 名稱
import-window-name-label-space = { $source } 第 { $number } 個 Space 的 Workspace 名稱
# The name of the checkbox that chooses a Workspace.
import-window-tick = 匯入「{ $name }」
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } 視窗 { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs = { $count } 個分頁
import-window-tabs-groups = { $count } 個分頁、{ $groups } 個群組
import-window-tabs-folders = { $count } 個分頁、{ $groups } 個資料夾
import-history = 同時匯入 { $browser } 的瀏覽紀錄
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = 像 { $browser } 一樣封存沒在用的分頁
# The name of the list of times beside import-archive.
import-archive-after = 封存閒置超過以下時間的分頁

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = 群組
import-preview-folders = 資料夾
import-preview-picked = { $path } · { $count } 個分頁
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = 不在群組中 · { $count }
import-preview-loose-folder = 不在資料夾中 · { $count }
import-preview-pick-group = 選一個群組來查看其中的分頁。
import-preview-pick-folder = 選一個資料夾來查看其中的分頁。
# Ends a list that shows only its first few tabs.
import-preview-more = 與另外 { $count } 個

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend = 選擇如何匯入 { $browser } 的 { $count } 個書籤：
import-bookmarks-legend-file = 選擇如何匯入檔案中的 { $count } 個書籤：
import-bookmarks-favorites = 匯入我的最愛
import-bookmarks-workspace = 匯入 Workspace
import-bookmarks-none = 不匯入
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = { $browser } 書籤的 Workspace 名稱
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } 書籤

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = 沒有可搬移的已存密碼
import-logins-none-sub =
    { $noneCount ->
       *[other] { $noneNames } 沒有已儲存的密碼。
    }
import-logins-title = 把密碼搬到您的密碼管理工具
import-logins-sub = { -brand-short-name } 不會匯入密碼。
import-logins-sub-have =
    { -brand-short-name } 不會匯入密碼。{ $count ->
       *[other] { $names } 有已儲存的密碼。
    }
import-logins-sub-none =
    { -brand-short-name } 不會匯入密碼。{ $noneCount ->
       *[other] { $noneNames } 沒有已儲存的密碼。
    }
import-logins-sub-have-none =
    { -brand-short-name } 不會匯入密碼。{ $count ->
       *[other] { $names } 有已儲存的密碼。
    }{ $noneCount ->
       *[other] { $noneNames } 沒有已儲存的密碼。
    }
import-logins-hide-steps = 隱藏步驟
import-logins-show-steps = 顯示步驟
import-logins-step-export = 從 { $names } 匯出密碼
import-logins-step-import-into = 把檔案匯入 { $manager }
import-logins-step-import = 把檔案匯入您使用的密碼管理工具。
import-logins-step-delete = 刪除匯出的檔案。任何開啟該檔案的人都能讀到您的密碼。

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }、{ $name }
# Adds the last name.
import-list-last = { $list } 與 { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ ›「密碼和自動填入」›「Google 密碼管理工具」›「設定」›「匯出密碼」
import-export-steps-edge = ⋯ ›「密碼」› ⋯ ›「匯出密碼」
import-export-steps-brave = 開啟 brave://password-manager/settings，再選擇「匯出密碼」
import-export-steps-vivaldi = 開啟 vivaldi://password-manager/settings，再選擇「匯出密碼」
import-export-steps-arc = 開啟 arc://password-manager/settings，再選擇「匯出密碼」
import-export-steps-dia = 開啟 chrome://password-manager/settings，再選擇「匯出密碼」
import-export-steps-safari = 在「密碼」App 中選擇「檔案」›「將所有密碼輸出到檔案…」
import-export-steps-firefox = ☰ ›「密碼」，再選 ⋯ ›「匯出密碼…」
import-export-steps-zen = 開啟 about:logins，再選 ⋯ ›「匯出密碼…」

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = ，匯入中
import-progress-done = ，已匯入
import-progress-failed = ，失敗
# Buttons at the foot of the import.
import-start-browsing = 開始瀏覽
import-close = 關閉
import-cancel = 取消
# The button that starts the import.
import-confirm = 匯入
import-done = 完成
# The dialog's title.
import-title = 從其他瀏覽器匯入
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = 瀏覽器
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = 匯入進度
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = 歡迎使用 { -brand-short-name }！為了向 Arc 致敬，您的 Arc 卡片也跟著您一起來了，連同您在 Arc 度過的每一年。希望 { -brand-short-name } 能像 Arc 一樣，讓上網成為一件愉快的事。
import-report-nothing = 沒有新的項目可匯入。
import-report-workspaces = 已將 { $workspaces } 個 Workspace 匯入 { -brand-short-name }。
import-report-favorites = 已將 { $favorites } 個我的最愛項目匯入 { -brand-short-name }。
import-report-history = 已將您的瀏覽紀錄匯入 { -brand-short-name }。
import-report-workspaces-favorites = 已將 { $workspaces } 個 Workspace 與 { $favorites } 個我的最愛項目匯入 { -brand-short-name }。
import-report-workspaces-history = 已將 { $workspaces } 個 Workspace 與您的瀏覽紀錄匯入 { -brand-short-name }。
import-report-favorites-history = 已將 { $favorites } 個我的最愛項目與您的瀏覽紀錄匯入 { -brand-short-name }。
import-report-all = 已將 { $workspaces } 個 Workspace、{ $favorites } 個我的最愛項目與您的瀏覽紀錄匯入 { -brand-short-name }。
import-failed-history = 無法匯入 { $browser } 的瀏覽紀錄。
import-failed-open = 無法開啟 { $browser } 的資料。請改從 { $browser } 將書籤匯出成 HTML 檔案，再匯入該檔案。
import-failed-read = 無法讀取 { $browser } 的資料。請改從 { $browser } 將書籤匯出成 HTML 檔案，再匯入該檔案。
import-try-again = 重試
import-bookmarks-file = 匯入書籤檔…
import-send-report = 傳送報告…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = 書籤選單
import-folder-other-bookmarks = 其他書籤
