# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = 其他瀏覽器
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name }（完整資料）
# What a Workspace or a group with no name is called.
export-untitled-workspace = 未命名的 Workspace
export-untitled-group = 未命名的群組
# The title of the window that picks where to save the file.
export-pick-title = 匯出
# The names of the file, before its extension.
export-file-name = { -brand-short-name } 匯出給 { $browser } { $day }
export-file-name-complete = { -brand-short-name } 資料 { $day }
export-failed = 無法儲存檔案。請換個位置再試。
export-saved = 已儲存。
export-done = 完成
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = 匯出到其他瀏覽器
export-lede = 每個 Workspace 會變成一個書籤資料夾，我的最愛則會放到新瀏覽器的書籤列。
export-targets-label = 您要改用的瀏覽器
export-choices-label = 要匯出的項目
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = 我的最愛
export-history = 瀏覽紀錄
# Shown when export-target-complete is chosen.
export-complete-note = 檔案包含 { -brand-short-name } 在此裝置上保存的所有資料，並已解密為純 JSON：Workspace、我的最愛、瀏覽紀錄與設定。檔案不含任何金鑰。
export-cancel = 取消
# The button that picks where to save the file.
export-confirm = 匯出…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = 在 Chrome 中選擇「書籤和清單」›「匯入書籤和設定」，再選「以 HTML 檔案格式儲存的書籤」，然後選取此檔案。
export-notice-edge = 在 Edge 中開啟「設定」›「設定檔」›「匯入瀏覽器資料」，選擇「我的最愛或書籤 HTML 檔案」，然後選取此檔案。
export-notice-edge-open = 若要把 Workspace 開成分頁群組，請在該資料夾上按右鍵，選擇「在新索引標籤群組中全部開啟」。若要把 Workspace 變成 Edge 工作區，請用新視窗開啟該資料夾，再選擇「建立工作區」。
export-notice-brave = 在 Brave 中選擇「書籤」›「匯入書籤和設定」，再選「以 HTML 檔案格式儲存的書籤」，然後選取此檔案。
export-notice-vivaldi = 在 Vivaldi 中選擇「檔案」›「從應用程式或檔案匯入」，再選「書籤 HTML 檔案」，然後選取此檔案。
export-notice-opera = 在 Opera 中開啟「設定」›「匯入書籤和設定」，選擇「書籤 HTML 檔案」，然後選取此檔案。
export-notice-arc = Arc 只能從其他瀏覽器匯入，所以請先把此檔案匯入 Chrome：「書籤和清單」›「匯入書籤和設定」›「以 HTML 檔案格式儲存的書籤」。接著在 Arc 中從 Chrome 匯入。
export-notice-dia = Dia 只能從其他瀏覽器匯入，所以請先把此檔案匯入 Chrome：「書籤和清單」›「匯入書籤和設定」›「以 HTML 檔案格式儲存的書籤」。接著在 Dia 中從 Chrome 匯入。
export-notice-firefox = 在 Firefox 中開啟「設定」›「一般」›「匯入資料」，選擇「HTML 檔案裡的書籤」，然後選取此檔案。
export-notice-zen = 在 Zen 中開啟「設定」›「一般」›「匯入資料」，選擇「HTML 檔案裡的書籤」，然後選取此檔案。
export-notice-safari = 在 Safari 中選擇「檔案」›「從檔案或檔案夾輸入瀏覽資料」，然後選取此檔案。
export-notice-safari-open = 若要把 Workspace 開成標籤頁群組，請按住 Control 鍵點擊該檔案夾，選擇「在新標籤頁群組中打開」。
export-notice-other = 請從您瀏覽器的書籤設定中，找到可匯入書籤 HTML 檔案的地方，匯入此檔案。
export-notice-other-open = 每個 Workspace 是一個資料夾，其中的群組是裡面的子資料夾。
export-notice-complete = 此檔案以純 JSON 保存 { -brand-short-name } 保留的所有資料，並附有說明內容的 README。
export-notice-complete-keep = 此檔案未加密，請放在只有您能存取的地方。
# For Chrome and Brave.
export-notice-open-tab-group = 若要把 Workspace 開成分頁群組，請在該資料夾上按右鍵，選擇「在新分頁群組中開啟所有書籤」。
# For Vivaldi and Opera.
export-notice-folder-of-tabs = 每個 Workspace 是一個放著分頁的資料夾。開啟資料夾就能取回分頁。
# For Arc and Dia.
export-notice-arrives-as-folder = 每個 Workspace 匯入後會是一個放著分頁的資料夾。
# For Firefox and Zen.
export-notice-firefox-places = 我的最愛會放在書籤工具列，每個 Workspace 則是「其他書籤」底下的一個資料夾。

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = 今天 { $time }
backup-when-yesterday = 昨天 { $time }
backup-when-day = { $day } { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }，{ -brand-short-name } 開啟時
backup-label-before-delete = { $when }，您刪除群組或 Workspace 之前
backup-description = { $workspaces } 個 Workspace、{ $tabs } 個分頁
backup-none-title = { -brand-short-name } 沒有可還原的備份
backup-none-body = { -brand-short-name } 每天會備份一次您的 Workspace。
backup-ok = 確定
backup-restore-title = 要還原您的 Workspace 嗎？
backup-restore-body = 會在所有裝置上用選取的備份取代您的 Workspace。{ -brand-short-name } 會先備份目前的 Workspace，讓您可以還原這項操作。
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } 會重新啟動，並使用您選擇的備份中的 Workspace。
# The label of the list of backups.
backup-choices-label = 備份時間
backup-restore = 還原
backup-failed-title = { -brand-short-name } 無法還原備份
backup-failed-body = 您的 Workspace 沒有變動。

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = 指紋 { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = 儲存您的同步金鑰
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } 同步金鑰
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } 同步金鑰
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = 同步金鑰可以解鎖您已同步的 { -brand-short-name } Workspace。只有您的裝置擁有同步金鑰。請把同步金鑰存在密碼管理工具的安全筆記中。絕對不要把同步金鑰放在同步資料夾裡。如果您失去了所有裝置，請在新裝置上設定 { -brand-short-name }。選擇「我在另一台裝置上使用 { -brand-short-name }」，再選同步資料夾，然後選「從備份還原」。貼上上方的代碼。
backup-key-save-failed = { -brand-short-name } 無法把同步金鑰儲存到選擇的位置。請選擇其他位置，或複製同步金鑰。
# Shown on the Copy button once the key is copied.
backup-key-copied = 已複製
backup-key-copied-status = { -brand-short-name } 已複製同步金鑰。請把同步金鑰貼到密碼管理工具的安全筆記中。
backup-key-refused = { -brand-short-name } 不能把同步金鑰儲存在同步資料夾裡。任何能開啟同步資料夾的人，都可以用這把金鑰讀取您的 Workspace。請選擇其他位置。
backup-key-warned = { -brand-short-name } 已儲存同步金鑰。檔案與同步資料夾位在同一個雲端帳號中。任何進入該雲端帳號的人都可以讀取您的 Workspace。把同步金鑰放在密碼管理工具裡比較安全。

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = 備份您的同步金鑰
backup-key-body = 同步金鑰可以解鎖您已同步的 Workspace。只有您的裝置擁有同步金鑰。請在安全的地方保留一份。
# The button that copies the sync key.
backup-key-copy = 複製
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = 把同步金鑰存在密碼管理工具中
backup-key-step-copy = 按下「複製」。
backup-key-step-note = 在 1Password、Bitwarden、Apple 密碼或其他密碼管理工具中，建立名為「{ -brand-short-name } 同步金鑰」的安全筆記。把代碼貼到筆記中。
backup-key-step-restore = 如果您失去了所有裝置，請在新裝置上設定 { -brand-short-name }。選擇同步資料夾，再選「從備份還原」。
backup-key-other-ways = 您也可以把同步金鑰儲存成檔案或列印出來。絕對不要把同步金鑰放在同步資料夾裡。
backup-key-print = 列印…
backup-key-save = 儲存成檔案…
backup-key-done = 完成
