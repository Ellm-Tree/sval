# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = 正在查找其他浏览器…
import-none-found = 在此设备上未找到其他浏览器。
# The name of the list of browsers.
import-sources-label = 浏览器
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
       *[other] 找到 { $count } 个可导入的浏览器。
    }
import-add-file = 导入书签文件…
# "Export" is a command in the other browser.
import-add-file-hint = 要获取书签文件，请打开另一个浏览器的书签管理器，然后选择“导出”。
# The title of the window that picks a bookmarks file.
import-pick-file-title = 导入书签文件
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc 导出文件
import-could-not-read = 无法读取 { $name }。

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = 成组的标签页，比如工作一组、家里一组。
import-term-favorites = 收藏夹
import-term-favorites-meaning = 在任何 Workspace 中都能打开的链接。

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = 书签文件
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = 隐藏 { $title } 的详情
import-row-show-details = 显示 { $title } 的详情
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = 要从 { $browser } 导入，请在“系统设置”›“隐私与安全性”›“完全磁盘访问权限”中允许 { -brand-short-name }。
import-row-open-system-settings = 打开系统设置
import-row-unreadable-file = 无法读取此文件。
import-row-unreadable-browser = 无法读取此浏览器。
import-row-quit-first = { $browser } 打开时无法读取 { $browser }。请退出 { $browser }，然后重试。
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

import-summary-workspaces =
    { $windows ->
       *[other] { $windows } 个 Workspace
    }，{ $tabs ->
       *[other] { $tabs } 个标签页
    }
import-summary-workspaces-bookmarks =
    { $windows ->
       *[other] { $windows } 个 Workspace
    }，{ $tabs ->
       *[other] { $tabs } 个标签页
    }，{ $bookmarks ->
       *[other] { $bookmarks } 个书签
    }
import-summary-spaces =
    { $windows ->
       *[other] { $windows } 个 Space
    }，{ $tabs ->
       *[other] { $tabs } 个标签页
    }
import-summary-spaces-bookmarks =
    { $windows ->
       *[other] { $windows } 个 Space
    }，{ $tabs ->
       *[other] { $tabs } 个标签页
    }，{ $bookmarks ->
       *[other] { $bookmarks } 个书签
    }
import-summary-bookmarks =
    { $bookmarks ->
       *[other] { $bookmarks } 个书签
    }
import-summary-nothing = 没有可导入的内容
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
       *[other] { $bookmarks } 个书签。打开的标签页已加密。
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
       *[other] { $summary }。有 { $count } 个配置文件无法读取。
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }。请退出 { $browser }，然后重试。
# Both of the above.
import-summary-unread-held =
    { $count ->
       *[other] { $summary }。有 { $count } 个配置文件无法读取。请退出 { $browser }，然后重试。
    }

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

import-folded-one = “{ $name }”
import-folded-no-workspace = 不导入 Workspace
import-folded-no-space = 不导入 Space
import-folded-workspaces = { $total } 个 Workspace 中的 { $kept } 个
import-folded-spaces = { $total } 个 Space 中的 { $kept } 个
import-folded-bookmarks-favorites = 书签导入收藏夹
import-folded-bookmarks-favorites-later = 书签导入收藏夹
import-folded-bookmarks-workspace = 书签导入“{ $name }”
import-folded-bookmarks-workspace-later = 书签导入“{ $name }”
import-folded-no-bookmarks = 不导入书签
import-folded-no-bookmarks-later = 不导入书签
import-folded-history = 历史记录
import-folded-history-later = 历史记录
import-folded-no-history = 不导入历史记录
import-folded-no-history-later = 不导入历史记录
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
import-encrypted-note = { $browser } 会加密保存打开的标签页，因此这些标签页无法导入。要带上打开的标签页：请在 { $browser } 中选择“为所有标签页添加书签…”，然后将生成的文件夹导入某个 Workspace。
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = 每个 Space 会变成一个 Workspace
import-isolated-hint = 隔离的 Workspace 有独立的登录状态。即使您在另一个 Workspace 中登录了同一网站，隔离的 Workspace 中的网站也不会知道。
# A switch on each Workspace's line.
import-isolated = 隔离
import-isolated-title = 隔离：这里的网站看不到其他 Workspace 的登录状态
# The names of the field that holds a Workspace's name.
import-window-name-label = { $source } 的 Workspace { $number } 的 Workspace 名称
import-window-name-label-space = { $source } 的 Space { $number } 的 Workspace 名称
# The name of the checkbox that chooses a Workspace.
import-window-tick = 导入 { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } 窗口 { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs =
    { $count ->
       *[other] { $count } 个标签页
    }
import-window-tabs-groups =
    { $count ->
       *[other] { $count } 个标签页
    }，{ $groups ->
       *[other] { $groups } 个群组
    }
import-window-tabs-folders =
    { $count ->
       *[other] { $count } 个标签页
    }，{ $groups ->
       *[other] { $groups } 个文件夹
    }
import-history = 同时导入 { $browser } 的历史记录
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = 像 { $browser } 那样，归档您没有用过的标签页
# The name of the list of times beside import-archive.
import-archive-after = 标签页未使用多久后归档

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = 群组
import-preview-folders = 文件夹
import-preview-picked =
    { $count ->
       *[other] { $path } · { $count } 个标签页
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = 不在群组中 · { $count }
import-preview-loose-folder = 不在文件夹中 · { $count }
import-preview-pick-group = 选择一个群组即可查看其中的标签页。
import-preview-pick-folder = 选择一个文件夹即可查看其中的标签页。
# Ends a list that shows only its first few tabs.
import-preview-more = 以及另外 { $count } 个

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
       *[other] 选择如何导入 { $browser } 的 { $count } 个书签：
    }
import-bookmarks-legend-file =
    { $count ->
       *[other] 选择如何导入文件中的 { $count } 个书签：
    }
import-bookmarks-favorites = 导入收藏夹
import-bookmarks-workspace = 导入一个 Workspace
import-bookmarks-none = 不导入
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = { $browser } 书签的 Workspace 名称
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } 书签

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = 没有需要转移的已保存密码
import-logins-none-sub =
    { $noneCount ->
       *[other] { $noneNames } 没有已保存的密码。
    }
import-logins-title = 将密码转移到您的密码管理器
import-logins-sub = { -brand-short-name } 不导入密码。
import-logins-sub-have =
    { -brand-short-name } 不导入密码。{ $count ->
       *[other] { $names } 中有已保存的密码。
    }
import-logins-sub-none =
    { -brand-short-name } 不导入密码。{ $noneCount ->
       *[other] { $noneNames } 没有已保存的密码。
    }
import-logins-sub-have-none =
    { -brand-short-name } 不导入密码。{ $count ->
       *[other] { $names } 中有已保存的密码。
    }{ $noneCount ->
       *[other] { $noneNames } 没有已保存的密码。
    }
import-logins-hide-steps = 隐藏步骤
import-logins-show-steps = 显示步骤
import-logins-step-export = 从 { $names } 导出您的密码
import-logins-step-import-into = 将文件导入 { $manager }
import-logins-step-import = 将文件导入您使用的密码管理器。
import-logins-step-delete = 删除导出的文件。任何打开此文件的人都能读取您的密码。

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }、{ $name }
# Adds the last name.
import-list-last = { $list } 和 { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › 密码和自动填充 › Google 密码管理工具 › 设置 › 导出密码
import-export-steps-edge = ⋯ › 密码 › ⋯ › 导出密码
import-export-steps-brave = 打开 brave://password-manager/settings，然后选择“导出密码”
import-export-steps-vivaldi = 打开 vivaldi://password-manager/settings，然后选择“导出密码”
import-export-steps-arc = 打开 arc://password-manager/settings，然后选择“导出密码”
import-export-steps-dia = 打开 chrome://password-manager/settings，然后选择“导出密码”
import-export-steps-safari = 在“密码”应用中选择“文件”›“将所有密码导出到文件…”
import-export-steps-firefox = ☰ › 密码，然后 ⋯ › 导出密码…
import-export-steps-zen = 打开 about:logins，然后 ⋯ › 导出密码…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = ，正在导入
import-progress-done = ，已导入
import-progress-failed = ，失败
# Buttons at the foot of the import.
import-start-browsing = 开始浏览
import-close = 关闭
import-cancel = 取消
# The button that starts the import.
import-confirm = 导入
import-done = 完成
# The dialog's title.
import-title = 从其他浏览器导入
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = 浏览器
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = 导入进度
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = 欢迎使用 { -brand-short-name }！为了向 Arc 致敬，您的 Arc 卡片也一并带来了，上面记着您在 Arc 度过的每一年。希望 { -brand-short-name } 能像 Arc 一样，让上网成为一件愉快的事。
import-report-nothing = 没有新内容可导入。
import-report-workspaces =
    { $workspaces ->
       *[other] 已将 { $workspaces } 个 Workspace 导入 { -brand-short-name }。
    }
import-report-favorites =
    { $favorites ->
       *[other] 已将 { $favorites } 项收藏导入 { -brand-short-name }。
    }
import-report-history = 已将您的浏览历史导入 { -brand-short-name }。
import-report-workspaces-favorites =
    已将 { $workspaces ->
       *[other] { $workspaces } 个 Workspace
    } 和 { $favorites ->
       *[other] { $favorites } 项收藏
    }导入 { -brand-short-name }。
import-report-workspaces-history =
    { $workspaces ->
       *[other] 已将 { $workspaces } 个 Workspace 和您的浏览历史导入 { -brand-short-name }。
    }
import-report-favorites-history =
    { $favorites ->
       *[other] 已将 { $favorites } 项收藏和您的浏览历史导入 { -brand-short-name }。
    }
import-report-all =
    已将 { $workspaces ->
       *[other] { $workspaces } 个 Workspace
    }、{ $favorites ->
       *[other] { $favorites } 项收藏
    }和您的浏览历史导入 { -brand-short-name }。
import-failed-history = 无法导入 { $browser } 的历史记录。
import-failed-open = 无法打开 { $browser } 的数据。请改为从 { $browser } 将书签导出为 HTML 文件，再导入该文件。
import-failed-read = 无法读取 { $browser } 的数据。请改为从 { $browser } 将书签导出为 HTML 文件，再导入该文件。
import-try-again = 重试
import-bookmarks-file = 导入书签文件…
import-send-report = 发送报告…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = 书签菜单
import-folder-other-bookmarks = 其他书签
