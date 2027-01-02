# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = 新しいタブ
panel-new-group-button = 新しいグループ
panel-favorites-button = お気に入り
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = お気に入りを管理...
panel-feedback-button = フィードバックを送信
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = パネルの幅を変更
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = { $name } のタブ
panel-tree-label-no-workspace = タブ

## What stands where a name would, for a thing with no name

panel-untitled-workspace = 名称未設定の Workspace
panel-untitled-group = 名称未設定のグループ
# The name of a tab that shows a blank page.
panel-new-tab-name = 新しいタブ

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Workspace はまだありません
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = 隔離
panel-switcher-label = 現在の Workspace: { $name }
panel-switcher-label-agent = 現在の Workspace: { $name }、{ $agent } が操作中

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = 隔離: ここのサイトからは他の Workspace のログイン状態が見えません
# A Workspace an AI app's agent works in.
panel-workspace-agent = エージェントの Workspace
panel-workspace-elsewhere = 別のウィンドウがこの Workspace を表示しています
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }。{ $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count = { $count } 個のタブ
panel-workspaces-agents-caption = エージェントの Workspace
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = 端末の Workspace
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = たった今
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = 新しい Workspace...
panel-workspace-open-in-new-window = 新しいウィンドウで開く
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } または { $click }
panel-workspace-stop-agent = エージェントを停止
panel-workspace-resume-agent = エージェントを再開
panel-workspace-permissions = 権限...
panel-workspace-agent-permissions = { $agent } の権限...
panel-workspace-edit = 編集...
panel-workspace-isolate = Workspace を隔離...
panel-workspace-share = Workspace の隔離を解除...
panel-workspace-delete = Workspace を削除...

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = 新しい Workspace...
panel-strip-show = ストリップを表示
panel-strip-hide = ストリップを隠す
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label = { $app }、{ $count } 個の Workspace
panel-strip-names-all = すべての Workspace の名前を表示
panel-strip-names-none = Workspace の名前を隠す
# A submenu that holds the two entries below.
panel-strip-names-show = Workspace の名前を表示
panel-strip-names-show-all = すべての Workspace
panel-strip-names-show-current = 現在の Workspace のみ

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = 更新
panel-row-show-hidden = 隠した項目を表示
panel-row-open-feed-site = ウェブサイトを開く
panel-row-back-to-item = 元のページに移動
panel-row-open-in-new-tab = 新しいタブで開く
panel-row-mark-unread = 未読にする
panel-row-add-tab = 新しいタブ
panel-row-add-group = 新しいグループ
panel-row-rename = 名前を変更
# Removes the name the user gave a tab.
panel-row-clear-label = 名前を削除
panel-row-edit = 編集...
panel-row-duplicate = 複製
panel-row-copy-markdown-link = Markdown リンクをコピー
panel-row-copy-clean-address = クリーンなアドレスをコピー
panel-row-pin = ピン留め
panel-row-pin-here = この Workspace にピン留め
panel-row-favorite-add = お気に入りに追加
panel-row-favorite-remove = お気に入りから削除
panel-row-move-group-to-favorites = グループをお気に入りに移動
panel-row-move-before = 上に移動
panel-row-move-after = 下に移動
# A submenu that lists groups.
panel-row-move-to-group = グループに移動
# In the Move to Group submenu: out of every group.
panel-row-no-group = グループなし
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = 新しいグループ...
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = { $name } 内
panel-row-group-selection = 選択したタブで新しいグループ
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Workspace に移動
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Peek に移動
panel-row-create-split = Split を作成...
# A submenu that lists splits.
panel-row-add-to-split = Split に追加
panel-row-add-tab-to-split = Split にタブを追加...
# Takes a split apart into tabs.
panel-row-separate = 分ける
panel-row-move-pane-left = ペインを左に移動
panel-row-move-pane-right = ペインを右に移動
panel-row-rename-split = Split の名前を変更...
panel-row-unload = スリープさせる
panel-row-keep-loaded = スリープさせない
panel-row-never-archive = アーカイブしない
panel-row-isolate-tab = タブを隔離...
panel-row-share-tab = タブの隔離を解除...
panel-row-archive-tab = タブをアーカイブ
panel-row-archive-split = Split をアーカイブ
panel-row-archive-tabs = タブをアーカイブ
panel-row-close = 閉じる
# Closes every page of a split.
panel-row-close-all = すべて閉じる
# Closes both pages of a split of two.
panel-row-close-both = 両方閉じる
panel-row-reopen-tab = 最後に閉じたタブを開き直す
panel-row-delete-group = グループを削除...
panel-row-delete-workspace = Workspace を削除...

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = タブを複製
panel-tab-menu-rename = タブの名前を変更...
panel-tab-menu-clear-label = タブの名前を削除
panel-tab-menu-pin = タブをピン留め
panel-tab-menu-move-pin-to-favorites = ピンをお気に入りに移動
panel-tab-menu-unpin = ピン留めを外す
panel-tab-menu-pin-here = タブをこの Workspace にピン留め
panel-tab-menu-move-before = タブを上に移動
panel-tab-menu-move-after = タブを下に移動
panel-tab-menu-unload = タブをスリープさせる
panel-tab-menu-keep-loaded = タブをスリープさせない

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = 更新
panel-row-back-to-item-tooltip = 元のページに移動
panel-row-new-tab-tooltip = 新しいタブ
panel-row-close-tab-tooltip = タブを閉じる ({ $shortcut })
panel-row-isolated-tooltip = 隔離: このタブのサイトからは他のログイン状態が見えません
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = この端末では開けません
panel-row-described-not-loaded = 未読み込み
panel-row-described-isolated = 隔離
panel-row-described-unread = 未読
panel-row-described-you-control = あなたがこの Workspace を操作中
panel-row-described-agent-controls = { $agent } が操作中
panel-row-described-feed = Satellite Feed
panel-row-described-group = グループ
panel-row-described-unread-count = 未読 { $count } 件
# How many tabs a collapsed group holds.
panel-row-described-tabs = { $count } 個のタブ
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = 選択中のタブのみ表示
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }、{ $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split ビュー: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = ページを選択
panel-split-pane-choose-tooltip = 新しいペイン: ページを選択

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = ログアウト中
panel-feed-offline = 接続できません
panel-feed-service-error = サービスエラー
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = ログアウト中
panel-feed-offline-described = 接続できません
panel-feed-service-error-described = サービスエラー
panel-feed-sign-in = ログイン
panel-feed-try-again = 再試行
panel-feed-updated = { $ago } に更新。
panel-feed-updated-just-now = 1 分以内に更新。
panel-feed-site-sign-in = 項目を開くには、このウェブサイトにログインしてください。
# A feed of a site's posts that has none.
panel-feed-empty-rss = 投稿はありません
# Any other feed with no items.
panel-feed-empty = すべて確認済み

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = 新しいグループ
panel-drop-create-split = Split を作成
panel-drop-join-split = Split に追加
panel-drop-merge-splits = Split を結合
# The split under the pointer is full.
panel-drop-split-full = 最大 { $count } ページ
panel-drag-tab-count = { $count } 個のタブ

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = メディアを一時停止
panel-media-play = メディアを再生
panel-media-mute = ミュート
panel-media-unmute = ミュートを解除
panel-media-pause-named = { $name } を一時停止
panel-media-play-named = { $name } を再生
panel-media-mute-named = { $name } をミュート
panel-media-unmute-named = { $name } のミュートを解除
# The last line of a tooltip that names three of the tabs.
panel-media-more = 他 { $count } 個
# The card's name.
panel-media-card-label = 再生中
panel-media-go-to-tab = タブに移動
panel-media-go-to-tab-named = タブに移動: { $name }、{ $place }
panel-media-in-workspace = { $workspace } 内
# The name of the slider that shows how far the media has played.
panel-media-position-label = 再生位置
panel-media-position-value = { $position } / { $length }
panel-media-picture-in-picture = ピクチャーインピクチャーで視聴
panel-media-toggle-pause = 一時停止
panel-media-toggle-play = 再生
panel-media-previous = 前のトラック
panel-media-next = 次のトラック
panel-media-stop = 停止

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = ピン
# Shown in the row while a tab is dragged over it.
panel-pins-drop = ドロップしてピン留め
panel-pins-untitled = 名称未設定のピン
# The name a new pin folder starts with.
panel-pins-untitled-folder = 名称未設定のピンフォルダー
# The tile that stands for the pins the row has no room to show.
panel-pins-more = 他 { $count } 個のピン
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = { $name } に戻る
panel-pins-back-to-saved-page = 保存したページに戻る
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = 隔離
panel-pins-described-isolated = { $description }、隔離
panel-pins-new-folder = 新しいピンフォルダー...
panel-pins-menu-reset = 保存したページに戻る
panel-pins-menu-save-current = 現在のページをこのピンとして保存
panel-pins-menu-rename = 名前を変更...
panel-pins-menu-edit-address = アドレスを編集...
panel-pins-menu-duplicate = 複製
panel-pins-menu-copy-markdown-link = Markdown リンクをコピー
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = ピンを表示する Workspace
panel-pins-show-folder-in = フォルダーを表示する Workspace
panel-pins-show-in-all = すべて選択
panel-pins-show-in-none = すべて選択解除
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = ピンフォルダーに移動
panel-pins-menu-unload = スリープさせる
panel-pins-menu-keep-loaded = スリープさせない
panel-pins-menu-close-page = ページを閉じる (ピンは残す)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = 中身を行に移動
panel-pins-menu-unpin = ピン留めを外す
panel-pins-menu-move-to-favorites = お気に入りに移動
panel-pins-menu-delete = 削除
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = ピンフォルダーを作成
panel-pins-create-folder-name = 名前
panel-pins-create-folder-confirm = 作成
# The three below are shown with an Undo button.
panel-pins-deleted = ピン “{ $name }” を削除しました
panel-pins-moved-to-favorites = “{ $name }” をお気に入りに移動しました
panel-pins-unpinned = “{ $name }” のピン留めを外しました

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = { $workspace } の最近使ったタブ
panel-tab-switcher-heading-no-workspace = 最近使ったタブ
panel-tab-switcher-next = 次へ
panel-tab-switcher-previous = 前へ
panel-tab-switcher-browse = 移動
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = { $key } を離して切り替え
panel-tab-switcher-switch = 切り替え
panel-tab-switcher-cancel = キャンセル
panel-tab-switcher-close-tab = タブを閉じる
panel-tab-switcher-close-both = 両方閉じる
panel-tab-switcher-close-all = すべて閉じる
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = ピン

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs = { $count } 個のタブを閉じました
panel-undo-closed-isolated-tab = 隔離タブを閉じました
panel-undo-closed-typed-page = 入力のあったページを閉じました
panel-undo-closed-split = Split を閉じました
panel-undo-deleted-group = グループ “{ $name }” を削除しました
panel-undo-moved-group-to-favorites = グループ “{ $name }” をお気に入りに移動しました
panel-undo-pinned-group = グループ “{ $name }” をピン留めしました
panel-undo-deleted-workspace = Workspace “{ $name }” を削除しました

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Workspace の名前を変更
panel-rename-title-group = グループの名前を変更
panel-rename-tab-title = タブの名前を変更
panel-rename-tab-body = 名前のないタブには、ページのタイトルが表示されます。
panel-rename-split-title = Split の名前を変更
panel-rename-split-body = 名前のない Split には、各ページのタイトルが表示されます。
# The label of a name's text field.
panel-name-field = 名前
panel-rename-confirm = 名前を変更

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = 新しい Workspace
panel-new-group-title = 新しいグループ
panel-new-feed-title = 新しい Satellite Feed
panel-edit-title-workspace = Workspace を編集
panel-edit-title-group = グループを編集
panel-edit-title-tab = タブを編集
panel-edit-feed-title = Satellite Feed を編集
panel-container-create = 作成
panel-container-save = 保存
panel-container-cancel = キャンセル
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = この Workspace を隔離する
panel-form-isolate-note = この Workspace のサイトは専用のログイン状態を持ち、他の Workspace のログイン状態は見えません。
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = 未使用のタブをアーカイブ
panel-form-emoji = 絵文字
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = 追加...
panel-form-name-empty = 名前は空にできません。
panel-edit-agent-color-locked = エージェントの Workspace の色は変更できません。
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = 既定を使用 ({ $choice })
panel-form-colors-overridden = { $extension } がこれらの色を上書きしています。透明度は引き続き適用されます。
panel-form-color-overridden = { $extension } がこの色を上書きしています。
panel-form-look-not-saved = 色または絵文字を保存できませんでした。
panel-form-not-saved = 変更を保存できませんでした。
panel-delete-workspace-confirm = Workspace を削除

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = 色
panel-color-default = { -brand-short-name } の既定
panel-color-custom = カスタムカラー
panel-color-white = 白
# A color's dark and light swatches.
panel-color-preset-dark = { $color }、暗め
panel-color-preset-light = { $color }、明るめ
# The name of the wheel that picks a custom color.
panel-color-wheel-label = 色相と彩度
panel-color-wheel-value = 色相 { $hue }°、彩度 { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = グラデーションの角度
panel-color-gradient = グラデーション
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = 開始
panel-color-end = 終了
panel-color-start-label = 開始色
panel-color-end-label = 終了色
panel-color-add-end = 終了色を追加
panel-color-remove-end = 終了色を削除
# A slider that makes the color lighter or darker.
panel-color-shade = 明暗
# The Shade slider's value.
panel-color-shade-dark = 暗め { $percent }%
panel-color-shade-light = 明るめ { $percent }%
panel-color-transparency = 透明度
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Omarchy のテーマから始める
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = 設定で変更

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } の準備がまだできていません。フォルダーは変更されていません。
panel-folder-key-not-saved = { -brand-short-name } はこの端末に同期キーを保存できませんでした。同期フォルダーは変更されていません。
panel-folder-key-found = { -brand-short-name } が以前のインストールの同期キーを見つけました。Workspace の同期が再開しました。
panel-folder-not-found = { -brand-short-name } はフォルダーを見つけられません。フォルダーがドライブ上にある場合は、ドライブを接続してください。
panel-folder-not-reached = { -brand-short-name } はフォルダーにアクセスできません。フォルダーにアクセスできるようになると、{ -brand-short-name } は同期します。

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = 新しい同期キーでやり直しますか？
panel-start-over-body = { -brand-short-name } がこの端末用に新しい同期キーを作成します。他の端末は、それぞれ追加し直すまで同期が止まります。この端末に古い同期キーが残っている場合、{ -brand-short-name } は古い同期キーのファイルを同期フォルダーから削除します。
panel-start-over-confirm = やり直す
panel-restore-not-a-key = 入力されたテキストはバックアップキーではありません。バックアップキーを確認してください。
panel-restore-no-folder = 先に同期フォルダーを選択してください。
panel-restore-unreachable = { -brand-short-name } は同期フォルダーにアクセスできません。同期フォルダーにアクセスできるようになってから、もう一度試してください。
panel-restore-mismatch = バックアップキーが同期フォルダーの Workspace と一致しません。
panel-restore-done = Workspace が復元され、同期しています。

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = エージェント
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Workspace “{ $name }” を削除しますか？
panel-delete-workspace-body-tabs = Workspace 内の { $count } 個のタブも閉じます。
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups = Workspace 内の { $count } 個のグループも閉じます。

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Workspace “{ $name }” を隔離しますか？
panel-isolate-workspace-body = この Workspace のサイトからは、他の Workspace のログイン状態が見えなくなります。Workspace 内のすべてのタブが再読み込みされ、ここで使うサイトには再度ログインが必要になります。
panel-isolate-workspace-confirm = Workspace を隔離
panel-share-workspace-title = Workspace “{ $name }” の隔離を解除しますか？
panel-share-workspace-body = この Workspace のタブは、他の Workspace とログイン状態を共有するようになります。Workspace 内のすべてのタブが再読み込みされ、ここだけに保存されていたログイン状態とサイトデータは削除されます。
panel-share-workspace-confirm = 隔離を解除
panel-isolate-tab-title = このタブを隔離しますか？
panel-isolate-tab-body = 隔離タブは、Workspace とは別にログイン状態を保持します。
panel-isolate-tab-confirm = 隔離
# The name of the three choices below.
panel-isolate-tab-sign-ins = { $site } のログイン状態
panel-isolate-tab-sign-ins-move = { $site } のログイン状態をタブに移動
panel-isolate-tab-sign-ins-copy = { $site } のログイン状態をタブにコピー
panel-isolate-tab-sign-ins-signed-out = { $site } からログアウトした状態で始める
panel-share-tab-title = このタブの隔離を解除しますか？
panel-share-tab-body = タブは Workspace のログイン状態で再読み込みされ、{ -brand-short-name } はタブ専用のログイン状態とサイトデータを削除します。
panel-share-tab-confirm = 隔離を解除

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] このタブを “{ $name }” に移動しますか？
       *[other] { $count } 個のタブを “{ $name }” に移動しますか？
    }
panel-move-across-confirm =
    { $count ->
       *[other] 移動
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
       *[other] “{ $name }” は隔離 Workspace で、サイトからは他の Workspace のログイン状態が見えません。タブは “{ $name }” で再読み込みされ、再度ログインが必要な場合があります。
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] このタブは隔離 Workspace を離れ、“{ $name }” であなたのログイン状態で再読み込みされます。再度ログインが必要な場合があります。
       *[other] { $count } 個のタブは隔離 Workspace を離れ、“{ $name }” であなたのログイン状態で再読み込みされます。再度ログインが必要な場合があります。
    }
panel-move-across-body-separate =
    { $count ->
        [1] このタブは、ログイン状態が別になっている “{ $name }” で再読み込みされます。再度ログインが必要な場合があります。
       *[other] { $count } 個のタブは、ログイン状態が別になっている “{ $name }” で再読み込みされます。再度ログインが必要な場合があります。
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] このタブを { $agent } に渡しますか？
       *[other] { $count } 個のタブを { $agent } に渡しますか？
    }
panel-hand-over-body =
    { $count ->
       *[other] { $agent } はタブを読み取り、タブ内で操作できるようになります。
    }
panel-hand-over-warning-kept =
    { $count ->
       *[other] タブにはあなたのログイン状態が残るため、{ $agent } はログイン状態を利用できます。
    }
panel-hand-over-warning-separate =
    { $count ->
       *[other] タブはログイン状態が別になっている Workspace で再読み込みされるため、{ $agent } はあなたのログイン状態を利用できません。
    }
panel-hand-over-warning-shared =
    { $count ->
       *[other] タブはあなたのログイン状態で再読み込みされるため、{ $agent } はログイン状態を利用できます。
    }
panel-hand-over-confirm = 渡す
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] このタブで以前に訪れたページを含める
       *[other] これらのタブで以前に訪れたページを含める
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] このページのサイトで、{ $agent } が Markup メモを読み取って追加できるようにする
       *[other] これらのページのサイトで、{ $agent } が Markup メモを読み取って追加できるようにする
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = “{ $name }” を削除しますか？
panel-delete-group-body-tabs =
    { $count ->
        [1] 中のタブを残すか閉じるかを選んでください。
       *[other] 中の { $count } 個のタブを残すか閉じるかを選んでください。
    }
panel-delete-group-keep-tabs =
    { $count ->
       *[other] タブを残す
    }
panel-delete-group-close-tabs =
    { $count ->
       *[other] タブを閉じる
    }
panel-delete-group-body-groups =
    { $count ->
        [1] 中のグループを残すか削除するかを選んでください。
       *[other] 中の { $count } 個のグループを残すか削除するかを選んでください。
    }
panel-delete-group-keep-groups =
    { $count ->
       *[other] グループを残す
    }
panel-delete-group-delete-groups =
    { $count ->
       *[other] グループを削除
    }
panel-delete-group-body-both = 中の { $tabs } 個のタブと { $groups } 個のグループを残すか削除するかを選んでください。
panel-delete-group-keep-all = すべて残す
panel-delete-group-delete-all = すべて削除

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = この端末は他の端末と同期しています。
panel-pairing-failed =
    { $verb ->
        [Setup] セットアップに失敗しました: { $reason }
        [Restore] 復元に失敗しました: { $reason }
       *[Join] 参加に失敗しました: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } は同期フォルダーにアクセスできません。
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } にはキーチェーンへのアクセスが必要です。
        [win] { -brand-short-name } には Windows 資格情報マネージャーへのアクセスが必要です。
       *[other] { -brand-short-name } にはキーリングが必要です。
    }
panel-pairing-reason-key-sealed = { -brand-short-name } は、この端末に保存された同期キーのロックを解除できません。
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = 先に同期フォルダーを選択してください。
panel-pairing-reason-own-unreadable = { -brand-short-name } はこの端末の Workspace を読み取れません。
panel-pairing-try-again = 再試行
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = アクセスを許可
panel-pairing-send-report = レポートを送信...

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = 同期フォルダー内のファイルが大きすぎて同期できません。
panel-synced-never = 未同期
panel-synced-now = たった今同期
panel-synced-minutes = { $count } 分前に同期
panel-synced-hours = { $count } 時間前に同期
panel-synced-days = { $count } 日前に同期
panel-last-synced-now = 最終同期: たった今
panel-last-synced-minutes = 最終同期: { $count } 分前
panel-last-synced-hours = 最終同期: { $count } 時間前
panel-last-synced-days = 最終同期: { $count } 日前
panel-sync-syncing = 同期中...
panel-sync-private-window = プライベートウィンドウのタブは保存も同期もされません。
# An automated window is one a testing tool drives.
panel-sync-automated-window = 自動操作ウィンドウのタブは保存も同期もされません。
# The footer has room for a few words.
panel-sync-footer-stopped = 同期が停止
panel-sync-footer-unreachable = 同期フォルダーに接続不可
panel-sync-footer-check-devices = 端末を確認
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = 閉じる
panel-sync-off-title = 同期はオフです
panel-sync-stopped-title = 同期が停止しました
panel-sync-joining-title = 同期キーを待っています
panel-sync-folder-missing-title = { $name } が見つかりません
panel-sync-folder-missing-title-unnamed = 同期フォルダーが見つかりません
panel-sync-folder-gone-title = { $name } に { -brand-short-name } のファイルがありません
panel-sync-folder-gone-title-unnamed = 同期フォルダーに { -brand-short-name } のファイルがありません
panel-sync-folder-denied-title = 同期フォルダーにアクセスできません
panel-sync-folder-sign-in-title = 同期フォルダーにログインできません
panel-sync-unpaired-title = 別の端末が { $name } を使用しています
panel-sync-unpaired-title-unnamed = 別の端末が同期フォルダーを使用しています
panel-sync-newer-title = 別の端末と同期できません
panel-sync-newer-own-title = この端末を同期できません
panel-sync-clock-ahead-title = { $device } の時計が進んでいます
panel-sync-clocks-title = 端末の時計を確認してください
panel-sync-key-unreadable-title = 同期にはアクセス許可が必要です
panel-sync-offline-title = { $name } に接続できません
panel-sync-offline-title-unnamed = 同期フォルダーに接続できません
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = { -brand-short-name } の同期ヘルパーが応答していません

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = 開いているウィンドウがすべてプライベートの間は、同期設定を変更できません
panel-sync-not-ready-title = 同期設定は、{ -brand-short-name } がウィンドウを開くと表示されます
# Shown while a sync folder the user chose is set up.
panel-sync-working = { $name } との同期を設定中...
panel-sync-no-folder-detail = Workspace はこの端末にのみあります。同期するには、すべての端末からアクセスできるフォルダーを選択してください。
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }。{ $detail }
panel-sync-offline-detail = Workspace はこの端末に残ります。{ $name } に接続できるようになると、{ -brand-short-name } は同期を再開します。
# This device has never synced with the folder.
panel-sync-offline-never-detail = Workspace はこの端末に残ります。{ $name } に接続できるようになると、{ -brand-short-name } は同期します。
panel-sync-helper-detail = { -brand-short-name } が再試行を続ける間、Workspace はこの端末に残ります。
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = { $name } のあるドライブを接続するか、[変更...] を選択して新しい場所の { $name } を選んでください。
panel-sync-folder-gone-detail = { $name } を移動した場合は、新しい場所のフォルダーを選択してください。そうでない場合は、{ $name } をもう一度設定してください。
panel-sync-folder-denied-page-title = { -brand-short-name } は { $name } を開けません
panel-sync-folder-denied-detail = { -brand-short-name } には { $name } の読み取りと書き込みの権限が必要です。
panel-sync-sign-in-cloud-title = { $service } にもう一度ログインしてください
panel-sync-sign-in-cloud-detail = { $service } が { -brand-short-name } のログインを受け付けなくなりました。{ $service } にもう一度ログインするまで、この端末は同期できません。
panel-sync-sign-in-server-title = { $server } サーバーがログインを受け付けませんでした
panel-sync-sign-in-server-detail = { $server } サーバーのユーザー名とパスワードを確認してください。
panel-sync-too-large-detail = { $name } 内のファイルが大きすぎて同期できません。別のフォルダーを選択してください。
panel-sync-key-gone-title = この端末では同期がオフです
panel-sync-key-gone-detail = この端末には、{ $name } の Workspace 用の同期キーがありません。Workspace はこの端末に安全に残っています。
panel-sync-key-sealed-title = { -brand-short-name } は、この端末に保存された同期キーのロックを解除できません
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] { -brand-short-name } がこの端末に保存したものを開くためのキーチェーン項目が見つからないか、別の { -brand-short-name } のものになっているため、この端末では同期がオフです。
        [win] { -brand-short-name } がこの端末に保存したものを開くための Windows 資格情報マネージャーの項目が見つからないか、別の { -brand-short-name } のものになっているため、この端末では同期がオフです。
       *[other] { -brand-short-name } がこの端末に保存したものを開くためのキーリング項目が見つからないか、別の { -brand-short-name } のものになっているため、この端末では同期がオフです。
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] 同期にはキーチェーンへのアクセスが必要です
        [win] 同期には資格情報マネージャーへのアクセスが必要です
       *[other] 同期にはキーリングが必要です
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] macOS に尋ねられたら [常に許可] を選択してください。
        [win] もう一度試すか、この端末を再起動してください。
       *[other] 求められたらキーリングのロックを解除してください。
    }
panel-sync-joining-detail = この端末には { $name } の同期キーが必要です。
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = 別の端末の同期キーが異なっています。別の端末で [設定] › [同期と端末] › [端末を追加] に移動してください。その後、この端末でコードを入力してください。
panel-sync-newer-device-detail = { $device } が新しいバージョンの { -brand-short-name } を実行しているため、この端末は { $device } と同期できません。この端末の { -brand-short-name } を更新してください。
panel-sync-newer-devices-detail = { $devices } が新しいバージョンの { -brand-short-name } を実行しているため、この端末は新しいバージョンと同期できません。この端末の { -brand-short-name } を更新してください。
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = 別の端末が新しいバージョンの { -brand-short-name } を実行しているため、この端末は新しいバージョンと同期できません。この端末の { -brand-short-name } を更新してください。
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = この端末の Workspace は、新しいバージョンの { -brand-short-name } が保存したものです。同期を続けるには、この端末の { -brand-short-name } を更新してください。
panel-sync-clock-ahead-detail = { $device } で正しい時刻を設定してください。
panel-sync-clocks-detail = それぞれの端末で、時計が正しい時刻を示しているか確認してください。

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = 詳細を表示
panel-sync-now = 今すぐ同期
panel-sync-try-again = 再試行
panel-sync-enter-code = コードを入力...
panel-sync-restore = バックアップから復元...
panel-sync-choose-folder = フォルダーを選択...
panel-sync-choose-another = 別のフォルダーを選択...
panel-sync-set-up-again = フォルダーを再設定
panel-sync-sign-in-cloud-action = { $service } にログイン...
panel-sync-edit-connection = 接続を編集...
panel-sync-start-over = 新しい同期キーでやり直す...
panel-sync-dismiss = 閉じる
panel-sync-check-updates = 更新を確認...
panel-sync-stop-label = 同期を停止
panel-sync-stop-title = { $name } との同期を停止しますか？
panel-sync-stop-body = Workspace はこの端末に残ります。もう一度同期フォルダーを選択するまで、この端末は同期を停止します。
panel-sync-stop-body-server = Workspace はこの端末に残ります。もう一度同期フォルダーを選択するまで、この端末は同期を停止します。{ -brand-short-name } は { $server } サーバーのログイン情報も消去します。
panel-sync-stop-body-cloud = Workspace はこの端末に残ります。もう一度同期フォルダーを選択するまで、この端末は同期を停止します。{ -brand-short-name } は { $service } のログイン情報も消去します。

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = ディスクがいっぱいです。
panel-local-cause-denied = { -brand-short-name } には、プロファイルに保存する権限がありません。
panel-local-cause-disk = ディスクに問題があります。
