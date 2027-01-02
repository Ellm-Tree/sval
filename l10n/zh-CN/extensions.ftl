# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = 从网站安装
extensions-install-warn = 网站尝试安装扩展时发出警告
extensions-updates-heading = 扩展更新
extensions-updates-wait = 安装扩展更新前等待的天数
extensions-updates-wait-description = 多等几天，Mozilla 就有时间在有害更新到达您之前将其停用。
extensions-empty-title = 尚无扩展
extensions-empty-body = 您安装的扩展会显示在此列表中。
extensions-themes-empty-title = 尚无主题
extensions-themes-empty-body = 您安装的主题会显示在此列表中。
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = 从文件安装扩展
# The kind of file that dialog lists.
extensions-file-picker-filter = 扩展

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = 移除
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = 移除 { $name }
extensions-other-add = 添加
# The button while the extension is being added.
extensions-other-adding = 正在添加…
# The accessible name of extensions-other-add.
extensions-other-add-label = 添加 { $name }
extensions-other-add-failed = { -brand-short-name } 无法添加 { $name }。请检查您的互联网连接，然后重试。

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = 移除 { $name }？
extensions-remove-body = { -brand-short-name } 会从此设备上删除 { $name } 及其数据。
extensions-remove-confirm = 移除
# The status line once the extension or theme is gone.
extensions-removed = 已移除 { $name }。

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = 扩展
# The tab's title while the page shows.
extensions-page-document-title = { $name } · 设置
# The heading of the page's first card.
extensions-page-general-card = 扩展
extensions-page-run = 运行此扩展
extensions-page-private = 在隐私窗口中运行
extensions-page-private-description = { $name } 可以看到您在隐私窗口中的操作
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = 永不
extensions-page-private-never-description = 此扩展无法在隐私窗口中运行
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = 始终
extensions-page-private-always-description = { $name } 需要在隐私窗口中运行
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = 在这些 Workspace 中运行
extensions-page-workspaces-description = 只有在您开启的 Workspace 中，{ $name } 才能读取和更改标签页中的页面
extensions-page-workspaces-all-on = 全部开启
extensions-page-workspaces-all-off = 全部关闭
# The row that opens the extension's own settings.
extensions-page-options = 扩展设置
extensions-page-options-open = 打开
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = 扩展设置
extensions-page-options-show = 显示设置
extensions-page-options-private = { $name } 无法在隐私窗口中运行，因此只有在非隐私窗口中打开“设置”时，才会显示此扩展的设置。
extensions-page-remove = 移除 { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = 移除
extensions-page-remove-note = 移除 { $name } 会从此设备上删除此扩展及其数据。

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = 自动更新此扩展
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = 更新等待中
extensions-page-update-installs-on = 版本 { $version } 将于 { $date } 安装
extensions-page-update-failed = { -brand-short-name } 无法安装更新。请稍后再试。
extensions-page-update-now = 立即更新
extensions-page-check = 查找此扩展的更新版本
extensions-page-check-now = 立即检查
extensions-page-check-checking = 正在检查…
extensions-page-check-installed = { -brand-short-name } 已安装版本 { $version }
extensions-page-check-none = 版本 { $version } 已是最新
extensions-page-check-failed = { -brand-short-name } 无法检查或安装更新。请稍后再试。

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = 作者
extensions-page-fact-version = 版本
extensions-page-fact-updated = 上次更新
extensions-page-fact-homepage = 主页

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = 权限
# Under a permission the user can turn on or off.
extensions-page-permission-optional = 可选
extensions-page-permissions-empty-title = 无权限
extensions-page-permissions-empty-body = { $name } 未请求任何权限。

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = { $name } 运行的网站
extensions-page-sites-every = 每个网站
extensions-page-sites-except = 除以下网站外的每个网站
extensions-page-sites-only = 仅以下网站
extensions-page-sites-private-note = 在隐私窗口中无法更改这些网站。
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = 移除 { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = { $name } 运行的网站
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = { $name } 不运行的网站
extensions-page-sites-add = 添加
extensions-page-sites-invalid = 请输入 wikipedia.org 这样的网站，或粘贴一个地址。

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = 此扩展的键盘快捷键
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = 更改
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = 无
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = “{ $command }”的新快捷键
extensions-shortcut-placeholder = 按下新的快捷键
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } 正在使用 { $shortcut }
extensions-shortcut-used-by-extension = { $name } 正在使用 { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] 按键时请按住 ⌘、⌥ 或 ⌃
       *[other] 按键时请按住 Ctrl 或 Alt
    }
extensions-shortcut-invalid = { -brand-short-name } 无法在快捷键中使用这个键

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = 导航路径
# The round back button's tooltip and accessible name.
extensions-addons-back = 返回设置
# The link to Settings, beside the back button.
extensions-addons-crumb = 设置
extensions-addons-source = { -brand-short-name } 使用 Mozilla 的附加组件目录，因此查找或安装附加组件时会打开 addons.mozilla.org。

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } 在此 Workspace 中不可用
extensions-off-on-site = { $name } 已在 { $site } 上关闭

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } 在 { -brand-short-name } 中可能无法正常工作。{ $name } 只能看到当前 Workspace 中的标签页。
extensions-compat-remove = 移除
extensions-compat-keep = 保留

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = 您的其他设备上有此设备没有的扩展。
extensions-sync-notice-themes = 您的其他设备上有此设备没有的主题。
extensions-sync-notice-both = 您的其他设备上有此设备没有的扩展和主题。
extensions-sync-notice-show-extensions = 显示扩展
extensions-sync-notice-show-themes = 显示主题
extensions-sync-notice-off = 不再显示
extensions-sync-remove-title = 移除 { $name }？
extensions-sync-remove-body-extension = 除非您从所有设备上移除此扩展，否则您的其他设备会保留此扩展。
extensions-sync-remove-warning-extension = 从所有设备上移除此扩展，也会删除此扩展已同步的设置。
extensions-sync-remove-body-theme = 除非您从所有设备上移除此主题，否则您的其他设备会保留此主题。
extensions-sync-remove-here = 从此设备移除
extensions-sync-remove-everywhere = 从所有设备移除

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = 无法安装 { $name }：您处于离线状态。
extensions-password-manager-install-failed-download = 无法安装 { $name }：下载失败。
extensions-password-manager-try-again = 重试

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = 在应用中选择“文件”›“导入”（在 Windows 和 Linux 上为 ⋯ ›“导入”），然后选择文件来自的浏览器。
extensions-password-manager-import-bitwarden = 在网页密码库中选择“工具”›“导入”，然后将文件来自的浏览器选为格式。
extensions-password-manager-import-dashlane = 在 Dashlane 网页应用中选择“导入数据”。
extensions-password-manager-import-icloud = 在“密码”应用中选择“文件”›“从文件导入密码…”
extensions-password-manager-import-keepassxc = 选择“数据库”›“导入…”›“CSV”，然后核对各列。
extensions-password-manager-import-lastpass = 在网页密码库中选择“高级选项”›“导入”，然后选择文件来自的浏览器。
extensions-password-manager-import-nordpass = 选择“设置”›“导入项目”，然后选择文件来自的浏览器。
extensions-password-manager-import-protonpass = 在扩展中选择“设置”›“导入”，然后选择文件来自的浏览器。

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = 已安装的扩展
extensions-install-file = 从文件安装…
extensions-find-more = 查找更多扩展
extensions-other-heading = 在您的其他设备上
extensions-other-note = 只有当您在此设备上添加时，{ -brand-short-name } 才会安装来自您其他设备的扩展或主题。
extensions-themes-heading = 主题
extensions-themes-find-more = 查找更多主题
