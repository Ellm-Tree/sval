# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = スペースキー
keys-name-menu = メニューキー
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Workspace の表示を切り替える
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-クリック
       *[other] { $held }クリック
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = このサイトから削除...
keys-mode-menu-snip = Snip...

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = 赤
color-name-orange = オレンジ
color-name-yellow = 黄
color-name-green = 緑
color-name-cyan = シアン
color-name-blue = 青
color-name-purple = 紫
color-name-pink = ピンク
color-name-gray = グレー
color-name-black = 黒
color-name-custom = カスタムカラー

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = 赤
color-in-sentence-orange = オレンジ
color-in-sentence-yellow = 黄
color-in-sentence-green = 緑
color-in-sentence-cyan = シアン
color-in-sentence-blue = 青
color-in-sentence-purple = 紫
color-in-sentence-pink = ピンク
color-in-sentence-gray = グレー
color-in-sentence-black = 黒
color-in-sentence-custom = カスタムカラー

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = 既定
emoji-tone-default-label = 既定の肌の色
emoji-tone-light = 明るい
emoji-tone-light-label = 明るい肌の色
emoji-tone-medium-light = やや明るい
emoji-tone-medium-light-label = やや明るい肌の色
emoji-tone-medium = 中間
emoji-tone-medium-label = 中間の肌の色
emoji-tone-medium-dark = やや濃い
emoji-tone-medium-dark-label = やや濃い肌の色
emoji-tone-dark = 濃い
emoji-tone-dark-label = 濃い肌の色

## The emoji picker's groups, as headings

emoji-group-smileys = スマイリーと感情
emoji-group-people = 人と体
emoji-group-animals = 動物と自然
emoji-group-food = 食べ物と飲み物
emoji-group-travel = 旅行と場所
emoji-group-activities = 活動
emoji-group-objects = 物
emoji-group-symbols = 記号
emoji-group-flags = 旗

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = 絵文字
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = 絵文字
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = 絵文字を検索
    .aria-label = 絵文字を検索
# The name of the row of skin tones.
emoji-tones =
    .aria-label = 肌の色
# The name of the grid of emoji.
emoji-grid =
    .aria-label = 絵文字
# Shown when a search finds no emoji.
emoji-no-match = 一致する絵文字がありません。
# The button that removes the chosen emoji.
emoji-remove = 絵文字なし
emoji-cancel = キャンセル

## The dialog that picks one item of a long list

list-picker-cancel = キャンセル

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } は変更を保存できません
critical-save-warning = これから行う変更は { -brand-short-name } に保存されません。
critical-save-try-again = 再試行
critical-open-title = { -brand-short-name } は Workspace を開けません
critical-open-restart = 再起動
critical-open-restore = バックアップから復元...
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } は更新前の同期データを復元できませんでした
critical-restore-before-update-body = { -brand-short-name } は更新後のデータで同期を続けます。
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = パフォーマンスを記録
profiler-save = パフォーマンスの記録を保存

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = アドレスをコピー
launcher-copies-label = コピー
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = アドレスを表示
search-flip-show-search = 検索語句を表示
# The button beside a page's address that opens the site's protections.
page-address-privacy = プライバシーとセキュリティ

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = あなたの { -brand-short-name } カード

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }、1 日目
card-label-years = { $years ->
   *[other] { $name }、{ $years } 年
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
   *[other] { $name }、Arc で { $years } 年
}
card-label-years-some-on-arc = { $years ->
   *[other] { $name }、{ $years } 年、うち { $arcYears } 年は Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = このサイトの履歴の一部は、他の端末に残ることがあります。

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } を { $count } 件中 { $position } 番目に移動しました
# The same, for a row with no name.
elements-list-item-moved = 項目を { $count } 件中 { $position } 番目に移動しました
# The tooltip of a row's grip.
elements-list-grip = ドラッグして移動します。Tab キーでこのグリップに移動して、上下の矢印キーを押しても移動できます
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = いずれかを選択してください。
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = 検索をクリア

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = { $name } に戻る
# Said to a screen reader after a favorite moves.
home-favorites-moved = { $count } 件中 { $position } 番目に移動しました

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = 新しいタブ
home-private-title = 新しいプライベートタブ
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }、プライベートウィンドウ
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = 検索
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = 移動
# The name of the row of pins.
home-favorites-row =
    .aria-label = ピン
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = この Workspace のピンがここに表示されます。
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = すべて開く
home-favorites-folder-empty = このフォルダーは空です。
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = ピンを表示する
home-private-note = プライベートウィンドウです。{ -brand-short-name } は履歴を残さず、このウィンドウのタブを記憶も同期もしません。Cookie とサイトデータは、プライベートウィンドウを閉じるまで保持されます。
