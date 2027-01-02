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
export-target-other = 其他浏览器
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name }（完整数据）
# What a Workspace or a group with no name is called.
export-untitled-workspace = 未命名 Workspace
export-untitled-group = 未命名群组
# The title of the window that picks where to save the file.
export-pick-title = 导出
# The names of the file, before its extension.
export-file-name = { -brand-short-name } 导出到 { $browser } { $day }
export-file-name-complete = { -brand-short-name } 数据 { $day }
export-failed = 无法保存文件。请换个位置重试。
export-saved = 已保存。
export-done = 完成
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = 导出到其他浏览器
export-lede = 每个 Workspace 会变成一个书签文件夹，收藏夹则会进入新浏览器的收藏夹栏。
export-targets-label = 您要换用的浏览器
export-choices-label = 要导出的内容
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = 收藏夹
export-history = 历史记录
# Shown when export-target-complete is chosen.
export-complete-note = 文件包含 { -brand-short-name } 保存在此设备上的全部内容，并已解密为纯 JSON：Workspace、收藏夹、历史记录和设置。文件不包含任何密钥。
export-cancel = 取消
# The button that picks where to save the file.
export-confirm = 导出…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = 在 Chrome 中，依次选择“书签和清单”›“导入书签和设置”，再选择“以前导出的书签（HTML 文件）”，然后选取此文件。
export-notice-edge = 在 Edge 中，打开“设置”›“个人资料”›“导入浏览器数据”，选择“收藏夹或书签 HTML 文件”，然后选取此文件。
export-notice-edge-open = 要将某个 Workspace 作为标签页组打开，请右键点击对应的文件夹，然后选择“在新标签页组中全部打开”。要将此 Workspace 变成 Edge 工作区，请在新窗口中打开此文件夹，然后选择“创建工作区”。
export-notice-brave = 在 Brave 中，依次选择“书签”›“导入书签和设置”，再选择“以前导出的书签（HTML 文件）”，然后选取此文件。
export-notice-vivaldi = 在 Vivaldi 中，依次选择“文件”›“从应用程序或文件导入”，再选择“书签 HTML 文件”，然后选取此文件。
export-notice-opera = 在 Opera 中，打开“设置”›“导入书签和设置”，选择“书签 HTML 文件”，然后选取此文件。
export-notice-arc = Arc 只能从其他浏览器导入，因此请先将此文件导入 Chrome：“书签和清单”›“导入书签和设置”›“以前导出的书签（HTML 文件）”。然后在 Arc 中从 Chrome 导入。
export-notice-dia = Dia 只能从其他浏览器导入，因此请先将此文件导入 Chrome：“书签和清单”›“导入书签和设置”›“以前导出的书签（HTML 文件）”。然后在 Dia 中从 Chrome 导入。
export-notice-firefox = 在 Firefox 中，打开“设置”›“常规”›“导入数据”，选择“HTML 文件中的书签”，然后选取此文件。
export-notice-zen = 在 Zen 中，打开“设置”›“常规”›“导入数据”，选择“HTML 文件中的书签”，然后选取此文件。
export-notice-safari = 在 Safari 中，选择“文件”›“从文件或文件夹导入浏览数据”，然后选取此文件。
export-notice-safari-open = 要将某个 Workspace 作为标签页组打开，请按住 Control 键点击对应的文件夹，然后选择“在新标签页组中打开”。
export-notice-other = 请在您浏览器的书签设置中找到导入 HTML 书签文件的选项，然后导入此文件。
export-notice-other-open = 每个 Workspace 是一个文件夹，Workspace 中的群组是其中的子文件夹。
export-notice-complete = 此文件以纯 JSON 形式包含 { -brand-short-name } 保存的全部内容，并附有一份说明文件内容的 README。
export-notice-complete-keep = 此文件未加密，请将文件存放在只有您能访问的地方。
# For Chrome and Brave.
export-notice-open-tab-group = 要将某个 Workspace 作为标签页组打开，请右键点击对应的文件夹，然后选择“在新标签页组中全部打开”。
# For Vivaldi and Opera.
export-notice-folder-of-tabs = 每个 Workspace 是一个装有其标签页的文件夹。打开文件夹即可找回这些标签页。
# For Arc and Dia.
export-notice-arrives-as-folder = 每个 Workspace 导入后是一个装有其标签页的文件夹。
# For Firefox and Zen.
export-notice-firefox-places = 收藏夹会放入书签工具栏，每个 Workspace 则是“其他书签”下的一个文件夹。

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
backup-label-session = { $when }，{ -brand-short-name } 启动时
backup-label-before-delete = { $when }，您删除群组或 Workspace 之前
backup-description =
    { $workspaces ->
       *[other] { $workspaces } 个 Workspace
    }，{ $tabs ->
       *[other] { $tabs } 个标签页
    }
backup-none-title = { -brand-short-name } 没有可恢复的备份
backup-none-body = { -brand-short-name } 每天备份一次您的 Workspace。
backup-ok = 确定
backup-restore-title = 恢复您的 Workspace？
backup-restore-body = 将在所有设备上用所选备份替换您的 Workspace。{ -brand-short-name } 会先备份您当前的 Workspace，以便您撤销此操作。
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } 将重启，并载入您所选备份中的 Workspace。
# The label of the list of backups.
backup-choices-label = 备份时间
backup-restore = 恢复
backup-failed-title = { -brand-short-name } 无法恢复备份
backup-failed-body = 您的 Workspace 没有变化。

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = 指纹 { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = 保存您的同步密钥
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } 同步密钥
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } 同步密钥
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = 同步密钥用于解锁您已同步的 { -brand-short-name } Workspace。只有您的设备拥有同步密钥。请将同步密钥保存在密码管理器的安全备注中。切勿将同步密钥存放在同步文件夹中。如果您丢失了所有设备，请在新设备上设置 { -brand-short-name }。选择“我在其他设备上使用 { -brand-short-name }”，再选择同步文件夹，然后选择“从备份恢复”。粘贴上面的代码。
backup-key-save-failed = { -brand-short-name } 无法将同步密钥保存到所选位置。请选择其他位置，或复制同步密钥。
# Shown on the Copy button once the key is copied.
backup-key-copied = 已复制
backup-key-copied-status = { -brand-short-name } 已复制同步密钥。请将同步密钥粘贴到密码管理器的安全备注中。
backup-key-refused = { -brand-short-name } 不能将同步密钥保存在同步文件夹中。任何能打开同步文件夹的人都可以用密钥读取您的 Workspace。请选择其他位置。
backup-key-warned = { -brand-short-name } 已保存同步密钥。文件与同步文件夹位于同一个云账户中。任何进入该云账户的人都可以读取您的 Workspace。将同步密钥存放在密码管理器中更安全。

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = 备份您的同步密钥
backup-key-body = 同步密钥用于解锁您已同步的 Workspace。只有您的设备拥有同步密钥。请在安全的地方保留一份副本。
# The button that copies the sync key.
backup-key-copy = 复制
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = 将同步密钥保存在密码管理器中
backup-key-step-copy = 按“复制”。
backup-key-step-note = 在 1Password、Bitwarden、Apple 密码或其他密码管理器中，新建一条名为“{ -brand-short-name } 同步密钥”的安全备注。将代码粘贴到备注中。
backup-key-step-restore = 如果您丢失了所有设备，请在新设备上设置 { -brand-short-name }。选择同步文件夹，然后选择“从备份恢复”。
backup-key-other-ways = 您也可以将同步密钥保存到文件或打印出来。切勿将同步密钥存放在同步文件夹中。
backup-key-print = 打印…
backup-key-save = 保存到文件…
backup-key-done = 完成
