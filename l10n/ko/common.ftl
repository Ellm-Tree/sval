# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = 스페이스바
keys-name-menu = 메뉴 키
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Workspace 표시 또는 숨기기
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
        [macos] { $held }-클릭
       *[other] { $held }클릭
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = 이 사이트에서 제거…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = 빨간색
color-name-orange = 주황색
color-name-yellow = 노란색
color-name-green = 초록색
color-name-cyan = 청록색
color-name-blue = 파란색
color-name-purple = 보라색
color-name-pink = 분홍색
color-name-gray = 회색
color-name-black = 검은색
color-name-custom = 사용자 지정 색

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = 빨간색
color-in-sentence-orange = 주황색
color-in-sentence-yellow = 노란색
color-in-sentence-green = 초록색
color-in-sentence-cyan = 청록색
color-in-sentence-blue = 파란색
color-in-sentence-purple = 보라색
color-in-sentence-pink = 분홍색
color-in-sentence-gray = 회색
color-in-sentence-black = 검은색
color-in-sentence-custom = 사용자 지정 색

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = 기본
emoji-tone-default-label = 기본 피부색
emoji-tone-light = 밝은 색
emoji-tone-light-label = 밝은 피부색
emoji-tone-medium-light = 약간 밝은 색
emoji-tone-medium-light-label = 약간 밝은 피부색
emoji-tone-medium = 중간 색
emoji-tone-medium-label = 중간 피부색
emoji-tone-medium-dark = 약간 어두운 색
emoji-tone-medium-dark-label = 약간 어두운 피부색
emoji-tone-dark = 어두운 색
emoji-tone-dark-label = 어두운 피부색

## The emoji picker's groups, as headings

emoji-group-smileys = 스마일리 및 감정
emoji-group-people = 사람 및 신체
emoji-group-animals = 동물 및 자연
emoji-group-food = 음식 및 음료
emoji-group-travel = 여행 및 장소
emoji-group-activities = 활동
emoji-group-objects = 사물
emoji-group-symbols = 기호
emoji-group-flags = 깃발

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = 이모지
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = 이모지
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = 이모지 검색
    .aria-label = 이모지 검색
# The name of the row of skin tones.
emoji-tones =
    .aria-label = 피부색
# The name of the grid of emoji.
emoji-grid =
    .aria-label = 이모지
# Shown when a search finds no emoji.
emoji-no-match = 일치하는 이모지가 없습니다.
# The button that removes the chosen emoji.
emoji-remove = 이모지 없음
emoji-cancel = 취소

## The dialog that picks one item of a long list

list-picker-cancel = 취소

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name }이 변경 내용을 저장할 수 없습니다
critical-save-warning = 지금부터 바꾸는 내용은 { -brand-short-name }에 남지 않습니다.
critical-save-try-again = 다시 시도
critical-open-title = { -brand-short-name }이 Workspace를 열 수 없습니다
critical-open-restart = 다시 시작
critical-open-restore = 백업에서 복원…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name }이 업데이트 전의 동기화 데이터를 복원하지 못했습니다
critical-restore-before-update-body = { -brand-short-name }은 업데이트 후의 데이터로 계속 동기화합니다.
critical-restore-before-update-ok = 확인

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = 성능 기록
profiler-save = 성능 기록 저장

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = 주소 복사
launcher-copies-label = 복사
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = 주소 표시
search-flip-show-search = 검색어 표시
# The button beside a page's address that opens the site's protections.
page-address-privacy = 개인 정보 및 보안

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = 내 { -brand-short-name } 카드

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, 첫날
card-label-years = { $years ->
   *[other] { $name }, { $years }년
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
   *[other] { $name }, Arc에서 { $years }년
}
card-label-years-some-on-arc = { $years ->
   *[other] { $name }, { $years }년, 그중 { $arcYears }년은 Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = 이 사이트의 기록 일부는 다른 기기에 남을 수 있습니다.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } 항목이 { $count }개 중 { $position }번째로 이동됨
# The same, for a row with no name.
elements-list-item-moved = 항목이 { $count }개 중 { $position }번째로 이동됨
# The tooltip of a row's grip.
elements-list-grip = 끌어서 옮기거나, Tab 키로 이 손잡이에 온 다음 위쪽 또는 아래쪽 화살표 키를 누르세요
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = 이 옵션 중 하나를 선택하세요.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = 검색어 지우기

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = { $name } 폴더로 돌아가기
# Said to a screen reader after a favorite moves.
home-favorites-moved = { $count }개 중 { $position }번째로 이동됨

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = 새 탭
home-private-title = 새 사생활 보호 탭
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, 사생활 보호 창
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = 검색
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = 이동
# The name of the row of pins.
home-favorites-row =
    .aria-label = 핀
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = 이 Workspace의 핀이 여기에 표시됩니다.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = 모두 열기
home-favorites-folder-empty = 이 폴더는 비어 있습니다.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = 핀 표시
home-private-note = 사생활 보호 창입니다. { -brand-short-name }은 기록을 남기지 않으며, 이 창의 탭을 기억하거나 동기화하지 않습니다. 쿠키와 사이트 데이터는 사생활 보호 창을 닫을 때까지만 유지됩니다.
