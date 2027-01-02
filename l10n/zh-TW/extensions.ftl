# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = 從網站安裝
extensions-install-warn = 網站嘗試安裝擴充套件時警告
extensions-updates-heading = 擴充套件更新
extensions-updates-wait = 安裝擴充套件更新前等待的天數
extensions-updates-wait-description = 等待可以讓 Mozilla 有時間在有害的更新送到您手上之前將更新關閉。
extensions-empty-title = 還沒有擴充套件
extensions-empty-body = 您安裝的擴充套件會顯示在這份清單中。
extensions-themes-empty-title = 還沒有佈景主題
extensions-themes-empty-body = 您安裝的佈景主題會顯示在這份清單中。
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = 從檔案安裝擴充套件
# The kind of file that dialog lists.
extensions-file-picker-filter = 擴充套件

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = 移除
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = 移除 { $name }
extensions-other-add = 新增
# The button while the extension is being added.
extensions-other-adding = 新增中…
# The accessible name of extensions-other-add.
extensions-other-add-label = 新增 { $name }
extensions-other-add-failed = { -brand-short-name } 無法新增 { $name }。請檢查網路連線後再試一次。

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = 要移除 { $name } 嗎？
extensions-remove-body = { -brand-short-name } 會從此裝置刪除 { $name } 及其資料。
extensions-remove-confirm = 移除
# The status line once the extension or theme is gone.
extensions-removed = 已移除 { $name }。

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = 擴充套件
# The tab's title while the page shows.
extensions-page-document-title = { $name } · 設定
# The heading of the page's first card.
extensions-page-general-card = 擴充套件
extensions-page-run = 執行此擴充套件
extensions-page-private = 於隱私視窗中執行
extensions-page-private-description = { $name } 可以看到您在隱私視窗中做的事
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = 永不
extensions-page-private-never-description = 此擴充套件無法在隱私視窗中執行
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = 總是
extensions-page-private-always-description = { $name } 必須在隱私視窗中執行
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = 在這些 Workspace 中執行
extensions-page-workspaces-description = { $name } 只能在您開啟的 Workspace 中讀取與變更分頁裡的頁面
extensions-page-workspaces-all-on = 全部開啟
extensions-page-workspaces-all-off = 全部關閉
# The row that opens the extension's own settings.
extensions-page-options = 擴充套件設定
extensions-page-options-open = 開啟
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = 擴充套件設定
extensions-page-options-show = 顯示設定
extensions-page-options-private = { $name } 無法在隱私視窗中執行，所以只有在非隱私視窗中開啟「設定」時，才會顯示此擴充套件的設定。
extensions-page-remove = 移除 { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = 移除
extensions-page-remove-note = 移除 { $name } 會從此裝置刪除該擴充套件及其資料。

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = 自動更新此擴充套件
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = 更新等待中
extensions-page-update-installs-on = { $version } 版將於 { $date } 安裝
extensions-page-update-failed = { -brand-short-name } 無法安裝更新。請稍後再試。
extensions-page-update-now = 立刻更新
extensions-page-check = 檢查此擴充套件是否有新版本
extensions-page-check-now = 立刻檢查
extensions-page-check-checking = 檢查中…
extensions-page-check-installed = { -brand-short-name } 已安裝 { $version } 版
extensions-page-check-none = { $version } 版已是最新版本
extensions-page-check-failed = { -brand-short-name } 無法檢查或安裝更新。請稍後再試。

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = 作者
extensions-page-fact-version = 版本
extensions-page-fact-updated = 最近更新時間
extensions-page-fact-homepage = 首頁

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = 權限
# Under a permission the user can turn on or off.
extensions-page-permission-optional = 選用
extensions-page-permissions-empty-title = 沒有權限
extensions-page-permissions-empty-body = { $name } 沒有要求任何權限。

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = { $name } 執行的網站
extensions-page-sites-every = 每個網站
extensions-page-sites-except = 除了這些以外的每個網站
extensions-page-sites-only = 僅限這些網站
extensions-page-sites-private-note = 您無法在隱私視窗中變更這些網站。
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = 移除 { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = { $name } 要執行的網站
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = { $name } 不執行的網站
extensions-page-sites-add = 新增
extensions-page-sites-invalid = 請輸入像 wikipedia.org 這樣的網站，或貼上網址。

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = 此擴充套件的快速鍵
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = 變更
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = 無
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = 「{ $command }」的新快速鍵
extensions-shortcut-placeholder = 請按下新的快速鍵
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } 已使用 { $shortcut }
extensions-shortcut-used-by-extension = { $name } 已使用 { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] 按鍵時請同時按住 ⌘、⌥ 或 ⌃
       *[other] 按鍵時請同時按住 Ctrl 或 Alt
    }
extensions-shortcut-invalid = { -brand-short-name } 無法在快速鍵中使用該按鍵

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = 導覽路徑
# The round back button's tooltip and accessible name.
extensions-addons-back = 回到設定
# The link to Settings, beside the back button.
extensions-addons-crumb = 設定
extensions-addons-source = { -brand-short-name } 使用 Mozilla 的附加元件目錄，所以尋找或安裝附加元件時會開啟 addons.mozilla.org。

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } 無法在此 Workspace 中使用
extensions-off-on-site = { $name } 已在 { $site } 上關閉

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } 在 { -brand-short-name } 中可能無法正常運作。{ $name } 只能看到目前 Workspace 中的分頁。
extensions-compat-remove = 移除
extensions-compat-keep = 保留

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = 您的其他裝置上有此裝置沒有的擴充套件。
extensions-sync-notice-themes = 您的其他裝置上有此裝置沒有的佈景主題。
extensions-sync-notice-both = 您的其他裝置上有此裝置沒有的擴充套件與佈景主題。
extensions-sync-notice-show-extensions = 顯示擴充套件
extensions-sync-notice-show-themes = 顯示佈景主題
extensions-sync-notice-off = 不要再顯示
extensions-sync-remove-title = 要移除 { $name } 嗎？
extensions-sync-remove-body-extension = 除非您從所有裝置移除此擴充套件，否則您的其他裝置會保留此擴充套件。
extensions-sync-remove-warning-extension = 從所有裝置移除擴充套件時，也會刪除該擴充套件已同步的設定。
extensions-sync-remove-body-theme = 除非您從所有裝置移除此佈景主題，否則您的其他裝置會保留此佈景主題。
extensions-sync-remove-here = 從此裝置移除
extensions-sync-remove-everywhere = 從所有裝置移除

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = 無法安裝 { $name }：您目前離線。
extensions-password-manager-install-failed-download = 無法安裝 { $name }：下載失敗。
extensions-password-manager-try-again = 重試

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = 在應用程式中選擇「檔案」›「匯入」（在 Windows 與 Linux 上為 ⋯ ›「匯入」），再選擇檔案來源的瀏覽器。
extensions-password-manager-import-bitwarden = 在網頁版密碼庫中選擇「工具」›「匯入」，再選擇檔案來源的瀏覽器作為格式。
extensions-password-manager-import-dashlane = 在 Dashlane 網頁版應用程式中選擇「匯入資料」。
extensions-password-manager-import-icloud = 在「密碼」App 中選擇「檔案」›「從檔案輸入密碼…」
extensions-password-manager-import-keepassxc = 選擇「資料庫」›「匯入…」›「CSV」，再檢查各欄位。
extensions-password-manager-import-lastpass = 在網頁版密碼庫中選擇「進階選項」›「匯入」，再選擇檔案來源的瀏覽器。
extensions-password-manager-import-nordpass = 選擇「設定」›「匯入項目」，再選擇檔案來源的瀏覽器。
extensions-password-manager-import-protonpass = 在擴充套件中選擇「設定」›「匯入」，再選擇檔案來源的瀏覽器。

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = 已安裝的擴充套件
extensions-install-file = 從檔案安裝…
extensions-find-more = 尋找更多擴充套件
extensions-other-heading = 在您的其他裝置上
extensions-other-note = 只有當您在此裝置上新增時，{ -brand-short-name } 才會安裝其他裝置上的擴充套件或佈景主題。
extensions-themes-heading = 佈景主題
extensions-themes-find-more = 尋找更多佈景主題
