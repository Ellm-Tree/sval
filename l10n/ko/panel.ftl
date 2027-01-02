# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = 새 탭
panel-new-group-button = 새 그룹
panel-favorites-button = 즐겨찾기
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = 즐겨찾기 관리…
panel-feedback-button = 의견 보내기
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = 패널 크기 조정
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = { $name }의 탭
panel-tree-label-no-workspace = 탭

## What stands where a name would, for a thing with no name

panel-untitled-workspace = 제목 없는 Workspace
panel-untitled-group = 제목 없는 그룹
# The name of a tab that shows a blank page.
panel-new-tab-name = 새 탭

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = 아직 Workspace 없음
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = 격리됨
panel-switcher-label = 현재 Workspace: { $name }
panel-switcher-label-agent = 현재 Workspace: { $name }, { $agent } 에이전트가 제어 중

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = 격리됨: 이 Workspace의 사이트는 다른 Workspace의 로그인 상태를 볼 수 없습니다
# A Workspace an AI app's agent works in.
panel-workspace-agent = 에이전트 Workspace
panel-workspace-elsewhere = 다른 창에서 이 Workspace를 표시하고 있습니다
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
       *[other] 탭 { $count }개
    }
panel-workspaces-agents-caption = 에이전트 Workspace
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = 다른 기기의 Workspace
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = 방금
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = 새 Workspace…
panel-workspace-open-in-new-window = 새 창에서 열기
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } 또는 { $click }
panel-workspace-stop-agent = 에이전트 중지
panel-workspace-resume-agent = 에이전트 재개
panel-workspace-permissions = 권한…
panel-workspace-agent-permissions = { $agent } 권한…
panel-workspace-edit = 편집…
panel-workspace-isolate = Workspace 격리…
panel-workspace-share = Workspace 격리 해제…
panel-workspace-delete = Workspace 삭제…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = 새 Workspace…
panel-strip-show = Workspace 줄 표시
panel-strip-hide = Workspace 줄 숨기기
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
       *[other] { $app }, Workspace { $count }개
    }
panel-strip-names-all = 모든 Workspace의 이름 표시
panel-strip-names-none = Workspace 이름 숨기기
# A submenu that holds the two entries below.
panel-strip-names-show = Workspace 이름 표시
panel-strip-names-show-all = 모든 Workspace에
panel-strip-names-show-current = 현재 Workspace에만

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = 새로 고침
panel-row-show-hidden = 숨겨진 항목 표시
panel-row-open-feed-site = 웹 사이트 열기
panel-row-back-to-item = 원래 페이지로 이동
panel-row-open-in-new-tab = 새 탭에서 열기
panel-row-mark-unread = 읽지 않음으로 표시
panel-row-add-tab = 새 탭
panel-row-add-group = 새 그룹
panel-row-rename = 이름 변경
# Removes the name the user gave a tab.
panel-row-clear-label = 이름 제거
panel-row-edit = 편집…
panel-row-duplicate = 복제
panel-row-copy-markdown-link = Markdown 링크 복사
panel-row-copy-clean-address = 정리된 주소 복사
panel-row-pin = 고정
panel-row-pin-here = 이 Workspace에 고정
panel-row-favorite-add = 즐겨찾기에 추가
panel-row-favorite-remove = 즐겨찾기에서 제거
panel-row-move-group-to-favorites = 그룹을 즐겨찾기로 이동
panel-row-move-before = 위로 이동
panel-row-move-after = 아래로 이동
# A submenu that lists groups.
panel-row-move-to-group = 그룹으로 이동
# In the Move to Group submenu: out of every group.
panel-row-no-group = 그룹 없음
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = 새 그룹…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = { $name } 그룹 안
panel-row-group-selection = 선택한 항목으로 새 그룹
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Workspace로 이동
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Peek으로 이동
panel-row-create-split = 분할 화면 만들기…
# A submenu that lists splits.
panel-row-add-to-split = 분할 화면에 추가
panel-row-add-tab-to-split = 분할 화면에 탭 추가…
# Takes a split apart into tabs.
panel-row-separate = 분할 해제
panel-row-move-pane-left = 화면을 왼쪽으로 이동
panel-row-move-pane-right = 화면을 오른쪽으로 이동
panel-row-rename-split = 분할 화면 이름 변경…
panel-row-unload = 절전 상태로 전환
panel-row-keep-loaded = 깨워 두기
panel-row-never-archive = 보관 안 함
panel-row-isolate-tab = 탭 격리…
panel-row-share-tab = 탭 격리 해제…
panel-row-archive-tab = 탭 보관
panel-row-archive-split = 분할 화면 보관
panel-row-archive-tabs = 탭 보관
panel-row-close = 닫기
# Closes every page of a split.
panel-row-close-all = 모두 닫기
# Closes both pages of a split of two.
panel-row-close-both = 둘 다 닫기
panel-row-reopen-tab = 마지막으로 닫은 탭 다시 열기
panel-row-delete-group = 그룹 삭제…
panel-row-delete-workspace = Workspace 삭제…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = 탭 복제
panel-tab-menu-rename = 탭 이름 변경…
panel-tab-menu-clear-label = 탭 이름 제거
panel-tab-menu-pin = 탭 고정
panel-tab-menu-move-pin-to-favorites = 핀을 즐겨찾기로 이동
panel-tab-menu-unpin = 고정 해제
panel-tab-menu-pin-here = 탭을 이 Workspace에 고정
panel-tab-menu-move-before = 탭을 위로 이동
panel-tab-menu-move-after = 탭을 아래로 이동
panel-tab-menu-unload = 탭을 절전 상태로 전환
panel-tab-menu-keep-loaded = 탭 깨워 두기

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = 새로 고침
panel-row-back-to-item-tooltip = 원래 페이지로 이동
panel-row-new-tab-tooltip = 새 탭
panel-row-close-tab-tooltip = 탭 닫기 ({ $shortcut })
panel-row-isolated-tooltip = 격리됨: 이 탭의 사이트는 다른 로그인 상태를 볼 수 없습니다
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = 이 기기에서 열 수 없음
panel-row-described-not-loaded = 로드되지 않음
panel-row-described-isolated = 격리됨
panel-row-described-unread = 읽지 않음
panel-row-described-you-control = 내가 이 Workspace를 제어 중
panel-row-described-agent-controls = { $agent } 에이전트가 제어 중
panel-row-described-feed = Satellite Feed
panel-row-described-group = 그룹
panel-row-described-unread-count = 읽지 않음 { $count }개
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
       *[other] 탭 { $count }개
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = 선택한 탭만 표시 중
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = 분할 화면: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = 페이지 선택
panel-split-pane-choose-tooltip = 새 화면: 페이지 선택

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = 로그아웃됨
panel-feed-offline = 연결할 수 없음
panel-feed-service-error = 서비스 오류
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = 로그아웃됨
panel-feed-offline-described = 연결할 수 없음
panel-feed-service-error-described = 서비스 오류
panel-feed-sign-in = 로그인
panel-feed-try-again = 다시 시도
panel-feed-updated = { $ago } 업데이트됨.
panel-feed-updated-just-now = 1분 이내에 업데이트됨.
panel-feed-site-sign-in = 항목을 열려면 이 웹 사이트에 로그인하세요.
# A feed of a site's posts that has none.
panel-feed-empty-rss = 게시물 없음
# Any other feed with no items.
panel-feed-empty = 모두 확인함

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = 새 그룹
panel-drop-create-split = 분할 화면 만들기
panel-drop-join-split = 분할 화면에 추가
panel-drop-merge-splits = 분할 화면 합치기
# The split under the pointer is full.
panel-drop-split-full = 최대 { $count }페이지
panel-drag-tab-count =
    { $count ->
       *[other] 탭 { $count }개
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = 미디어 일시 정지
panel-media-play = 미디어 재생
panel-media-mute = 음소거
panel-media-unmute = 음소거 해제
panel-media-pause-named = { $name } 일시 정지
panel-media-play-named = { $name } 재생
panel-media-mute-named = { $name } 음소거
panel-media-unmute-named = { $name } 음소거 해제
# The last line of a tooltip that names three of the tabs.
panel-media-more = 외 { $count }개
# The card's name.
panel-media-card-label = 지금 재생 중
panel-media-go-to-tab = 탭으로 이동
panel-media-go-to-tab-named = 탭으로 이동: { $name }, { $place }
panel-media-in-workspace = { $workspace }에 있음
# The name of the slider that shows how far the media has played.
panel-media-position-label = 재생 위치
panel-media-position-value = { $position } / { $length }
panel-media-picture-in-picture = 화면 속 화면에서 보기
panel-media-toggle-pause = 일시 정지
panel-media-toggle-play = 재생
panel-media-previous = 이전 트랙
panel-media-next = 다음 트랙
panel-media-stop = 중지

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = 핀
# Shown in the row while a tab is dragged over it.
panel-pins-drop = 놓아서 고정
panel-pins-untitled = 제목 없는 핀
# The name a new pin folder starts with.
panel-pins-untitled-folder = 제목 없는 핀 폴더
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
       *[other] 핀 { $count }개 더
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = { $name }(으)로 돌아가기
panel-pins-back-to-saved-page = 저장된 페이지로 돌아가기
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = 격리됨
panel-pins-described-isolated = { $description }, 격리됨
panel-pins-new-folder = 새 핀 폴더…
panel-pins-menu-reset = 저장된 페이지로 돌아가기
panel-pins-menu-save-current = 현재 페이지를 이 핀으로 저장
panel-pins-menu-rename = 이름 변경…
panel-pins-menu-edit-address = 주소 편집…
panel-pins-menu-duplicate = 복제
panel-pins-menu-copy-markdown-link = Markdown 링크 복사
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = 핀을 표시할 Workspace
panel-pins-show-folder-in = 폴더를 표시할 Workspace
panel-pins-show-in-all = 모두 선택
panel-pins-show-in-none = 모두 선택 해제
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = 핀 폴더로 이동
panel-pins-menu-unload = 절전 상태로 전환
panel-pins-menu-keep-loaded = 깨워 두기
panel-pins-menu-close-page = 페이지 닫기 (핀 유지)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = 내용을 핀 줄로 꺼내기
panel-pins-menu-unpin = 고정 해제
panel-pins-menu-move-to-favorites = 즐겨찾기로 이동
panel-pins-menu-delete = 삭제
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = 핀 폴더 만들기
panel-pins-create-folder-name = 이름
panel-pins-create-folder-confirm = 만들기
# The three below are shown with an Undo button.
panel-pins-deleted = “{ $name }” 핀 삭제됨
panel-pins-moved-to-favorites = “{ $name }” 핀을 즐겨찾기로 이동함
panel-pins-unpinned = “{ $name }” 고정 해제됨

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = { $workspace }의 최근 탭
panel-tab-switcher-heading-no-workspace = 최근 탭
panel-tab-switcher-next = 다음
panel-tab-switcher-previous = 이전
panel-tab-switcher-browse = 둘러보기
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = { $key } 놓으면 전환
panel-tab-switcher-switch = 전환
panel-tab-switcher-cancel = 취소
panel-tab-switcher-close-tab = 탭 닫기
panel-tab-switcher-close-both = 둘 다 닫기
panel-tab-switcher-close-all = 모두 닫기
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = 핀

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
       *[other] 탭 { $count }개 닫음
    }
panel-undo-closed-isolated-tab = 격리된 탭 닫음
panel-undo-closed-typed-page = 내용을 입력한 페이지 닫음
panel-undo-closed-split = 분할 화면 닫음
panel-undo-deleted-group = “{ $name }” 그룹 삭제됨
panel-undo-moved-group-to-favorites = “{ $name }” 그룹을 즐겨찾기로 이동함
panel-undo-pinned-group = “{ $name }” 그룹 고정됨
panel-undo-deleted-workspace = “{ $name }” Workspace 삭제됨

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Workspace 이름 변경
panel-rename-title-group = 그룹 이름 변경
panel-rename-tab-title = 탭 이름 변경
panel-rename-tab-body = 이름이 없는 탭에는 페이지 제목이 표시됩니다.
panel-rename-split-title = 분할 화면 이름 변경
panel-rename-split-body = 이름이 없는 분할 화면에는 페이지들의 제목이 표시됩니다.
# The label of a name's text field.
panel-name-field = 이름
panel-rename-confirm = 이름 변경

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = 새 Workspace
panel-new-group-title = 새 그룹
panel-new-feed-title = 새 Satellite Feed
panel-edit-title-workspace = Workspace 편집
panel-edit-title-group = 그룹 편집
panel-edit-title-tab = 탭 편집
panel-edit-feed-title = Satellite Feed 편집
panel-container-create = 만들기
panel-container-save = 저장
panel-container-cancel = 취소
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = 이 Workspace 격리
panel-form-isolate-note = 이 Workspace의 사이트는 별도의 로그인 상태를 가지며, 다른 Workspace의 로그인 상태를 볼 수 없습니다.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = 비활성 탭 보관
panel-form-emoji = 이모지
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = 추가…
panel-form-name-empty = 이름은 비워 둘 수 없습니다.
panel-edit-agent-color-locked = 에이전트 Workspace는 고유한 색을 유지합니다.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = 기본값 사용 ({ $choice })
panel-form-colors-overridden = { $extension } 확장 기능이 이 색들을 덮어쓰고 있습니다. 투명도는 그대로 적용됩니다.
panel-form-color-overridden = { $extension } 확장 기능이 이 색을 덮어쓰고 있습니다.
panel-form-look-not-saved = 색이나 이모지를 저장하지 못했습니다.
panel-form-not-saved = 변경 내용을 저장하지 못했습니다.
panel-delete-workspace-confirm = Workspace 삭제

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = 색
panel-color-default = { -brand-short-name } 기본값
panel-color-custom = 사용자 지정 색
panel-color-white = 흰색
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, 어둡게
panel-color-preset-light = { $color }, 밝게
# The name of the wheel that picks a custom color.
panel-color-wheel-label = 색조 및 강도
panel-color-wheel-value = 색조 { $hue }°, 강도 { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = 그라데이션 각도
panel-color-gradient = 그라데이션
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = 시작
panel-color-end = 끝
panel-color-start-label = 시작 색
panel-color-end-label = 끝 색
panel-color-add-end = 끝 색 추가
panel-color-remove-end = 끝 색 제거
# A slider that makes the color lighter or darker.
panel-color-shade = 음영
# The Shade slider's value.
panel-color-shade-dark = 어둡게 { $percent }%
panel-color-shade-light = 밝게 { $percent }%
panel-color-transparency = 투명도
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Omarchy 테마에서 시작
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = 설정에서 변경

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name }이 아직 준비되지 않았습니다. 폴더는 바뀌지 않았습니다.
panel-folder-key-not-saved = { -brand-short-name }이 이 기기에 동기화 키를 저장하지 못했습니다. 동기화 폴더는 바뀌지 않았습니다.
panel-folder-key-found = { -brand-short-name }이 이전에 설치했을 때의 동기화 키를 찾았습니다. Workspace가 다시 동기화되고 있습니다.
panel-folder-not-found = { -brand-short-name }이 폴더를 찾을 수 없습니다. 폴더가 드라이브에 있다면 드라이브를 연결하세요.
panel-folder-not-reached = { -brand-short-name }이 폴더에 접근할 수 없습니다. 폴더에 접근할 수 있게 되면 { -brand-short-name }이 동기화합니다.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = 새 동기화 키로 처음부터 다시 시작하시겠습니까?
panel-start-over-body = { -brand-short-name }이 이 기기에 새 동기화 키를 만듭니다. 다른 기기는 하나씩 다시 추가할 때까지 동기화를 멈춥니다. 이 기기에 이전 동기화 키가 남아 있다면 { -brand-short-name }이 동기화 폴더에서 이전 동기화 키의 파일을 삭제합니다.
panel-start-over-confirm = 처음부터 다시 시작
panel-restore-not-a-key = 입력한 내용은 백업 키가 아닙니다. 백업 키를 확인하세요.
panel-restore-no-folder = 먼저 동기화 폴더를 선택하세요.
panel-restore-unreachable = { -brand-short-name }이 동기화 폴더에 접근할 수 없습니다. 동기화 폴더에 접근할 수 있게 되면 다시 시도하세요.
panel-restore-mismatch = 백업 키가 동기화 폴더의 Workspace와 맞지 않습니다.
panel-restore-done = Workspace를 복원했고 동기화하고 있습니다.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = 에이전트
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = “{ $name }” Workspace를 삭제하시겠습니까?
panel-delete-workspace-body-tabs =
    { $count ->
       *[other] Workspace 안의 탭 { $count }개도 함께 닫힙니다.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
       *[other] Workspace 안의 그룹 { $count }개도 함께 닫힙니다.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = “{ $name }” Workspace를 격리하시겠습니까?
panel-isolate-workspace-body = 이 Workspace의 사이트는 다른 Workspace의 로그인 상태를 볼 수 없게 됩니다. Workspace의 모든 탭이 다시 로드되며, 여기서 쓰는 사이트에는 다시 로그인해야 합니다.
panel-isolate-workspace-confirm = Workspace 격리
panel-share-workspace-title = “{ $name }” Workspace의 격리를 해제하시겠습니까?
panel-share-workspace-body = 이 Workspace의 탭이 다른 Workspace와 로그인 상태를 공유하게 됩니다. Workspace의 모든 탭이 다시 로드되며, 여기에만 있던 로그인 상태와 사이트 데이터는 삭제됩니다.
panel-share-workspace-confirm = 격리 해제
panel-isolate-tab-title = 이 탭을 격리하시겠습니까?
panel-isolate-tab-body = 격리된 탭은 로그인 상태를 Workspace와 따로 유지합니다.
panel-isolate-tab-confirm = 격리
# The name of the three choices below.
panel-isolate-tab-sign-ins = { $site }의 로그인 상태
panel-isolate-tab-sign-ins-move = { $site }의 로그인 상태를 탭으로 옮기기
panel-isolate-tab-sign-ins-copy = { $site }의 로그인 상태를 탭으로 복사
panel-isolate-tab-sign-ins-signed-out = { $site }에서 로그아웃된 상태로 시작
panel-share-tab-title = 이 탭의 격리를 해제하시겠습니까?
panel-share-tab-body = 탭이 Workspace의 로그인 상태로 다시 로드되고, { -brand-short-name }이 탭에만 있던 로그인 상태와 사이트 데이터를 삭제합니다.
panel-share-tab-confirm = 격리 해제

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] 이 탭을 “{ $name }” Workspace로 이동하시겠습니까?
       *[other] 탭 { $count }개를 “{ $name }” Workspace로 이동하시겠습니까?
    }
panel-move-across-confirm =
    { $count ->
        [1] 이동
       *[other] 탭 이동
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
       *[other] “{ $name }” Workspace는 격리된 Workspace여서, 이곳의 사이트는 다른 Workspace의 로그인 상태를 볼 수 없습니다. 탭이 “{ $name }” Workspace에서 다시 로드되며 다시 로그인해야 할 수 있습니다.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] 이 탭은 격리된 Workspace를 떠나 “{ $name }” Workspace에서 내 로그인 상태로 다시 로드되며, 다시 로그인해야 할 수 있습니다.
       *[other] 탭 { $count }개가 격리된 Workspace를 떠나 “{ $name }” Workspace에서 내 로그인 상태로 다시 로드되며, 다시 로그인해야 할 수 있습니다.
    }
panel-move-across-body-separate =
    { $count ->
        [1] 이 탭은 로그인 상태가 따로 있는 “{ $name }” Workspace에서 다시 로드됩니다. 다시 로그인해야 할 수 있습니다.
       *[other] 탭 { $count }개가 로그인 상태가 따로 있는 “{ $name }” Workspace에서 다시 로드됩니다. 다시 로그인해야 할 수 있습니다.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] 이 탭을 { $agent } 에이전트에 넘겨주시겠습니까?
       *[other] 탭 { $count }개를 { $agent } 에이전트에 넘겨주시겠습니까?
    }
panel-hand-over-body =
    { $count ->
       *[other] { $agent } 에이전트가 탭을 읽고 탭 안에서 작업할 수 있습니다.
    }
panel-hand-over-warning-kept =
    { $count ->
       *[other] 탭에 내 로그인 상태가 그대로 남으므로 { $agent } 에이전트가 이를 사용할 수 있습니다.
    }
panel-hand-over-warning-separate =
    { $count ->
       *[other] 탭이 로그인 상태가 따로 있는 Workspace에서 다시 로드되므로 { $agent } 에이전트는 내 로그인 상태를 사용할 수 없습니다.
    }
panel-hand-over-warning-shared =
    { $count ->
       *[other] 탭이 내 로그인 상태로 다시 로드되므로 { $agent } 에이전트가 이를 사용할 수 있습니다.
    }
panel-hand-over-confirm = 넘겨주기
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] 이 탭에서 이전에 방문한 페이지 포함
       *[other] 이 탭들에서 이전에 방문한 페이지 포함
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] { $agent } 에이전트가 이 페이지의 사이트에서 마크업 메모를 읽고 추가하도록 허용
       *[other] { $agent } 에이전트가 이 페이지들의 사이트에서 마크업 메모를 읽고 추가하도록 허용
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = “{ $name }” 그룹을 삭제하시겠습니까?
panel-delete-group-body-tabs =
    { $count ->
        [1] 안에 있는 탭을 유지하거나 닫으세요.
       *[other] 안에 있는 탭 { $count }개를 유지하거나 닫으세요.
    }
panel-delete-group-keep-tabs =
    { $count ->
       *[other] 탭 유지
    }
panel-delete-group-close-tabs =
    { $count ->
       *[other] 탭 닫기
    }
panel-delete-group-body-groups =
    { $count ->
        [1] 안에 있는 그룹을 유지하거나 삭제하세요.
       *[other] 안에 있는 그룹 { $count }개를 유지하거나 삭제하세요.
    }
panel-delete-group-keep-groups =
    { $count ->
       *[other] 그룹 유지
    }
panel-delete-group-delete-groups =
    { $count ->
       *[other] 그룹 삭제
    }
panel-delete-group-body-both = 안에 있는 탭 { $tabs }개와 그룹 { $groups }개를 유지하거나 삭제하세요.
panel-delete-group-keep-all = 모두 유지
panel-delete-group-delete-all = 모두 삭제

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = 이 기기가 다른 기기와 동기화하고 있습니다.
panel-pairing-failed =
    { $verb ->
        [Setup] 설정 실패: { $reason }
        [Restore] 복원 실패: { $reason }
       *[Join] 참여 실패: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name }이 동기화 폴더에 접근할 수 없습니다.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name }에 키체인 접근 권한이 필요합니다.
        [win] { -brand-short-name }에 Windows 자격 증명 관리자 접근 권한이 필요합니다.
       *[other] { -brand-short-name }에 키링이 필요합니다.
    }
panel-pairing-reason-key-sealed = { -brand-short-name }이 이 기기에 저장된 동기화 키의 잠금을 풀 수 없습니다.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = 먼저 동기화 폴더를 선택하세요.
panel-pairing-reason-own-unreadable = { -brand-short-name }이 이 기기의 Workspace를 읽을 수 없습니다.
panel-pairing-try-again = 다시 시도
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = 접근 허용
panel-pairing-send-report = 보고서 보내기…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = 동기화 폴더의 파일이 너무 커서 동기화할 수 없습니다.
panel-synced-never = 아직 동기화 안 됨
panel-synced-now = 방금 동기화됨
panel-synced-minutes =
    { $count ->
       *[other] { $count }분 전 동기화됨
    }
panel-synced-hours =
    { $count ->
       *[other] { $count }시간 전 동기화됨
    }
panel-synced-days =
    { $count ->
       *[other] { $count }일 전 동기화됨
    }
panel-last-synced-now = 마지막 동기화: 방금
panel-last-synced-minutes =
    { $count ->
       *[other] 마지막 동기화: { $count }분 전
    }
panel-last-synced-hours =
    { $count ->
       *[other] 마지막 동기화: { $count }시간 전
    }
panel-last-synced-days =
    { $count ->
       *[other] 마지막 동기화: { $count }일 전
    }
panel-sync-syncing = 동기화 중…
panel-sync-private-window = 사생활 보호 창의 탭은 저장되거나 동기화되지 않습니다.
# An automated window is one a testing tool drives.
panel-sync-automated-window = 자동화된 창의 탭은 저장되거나 동기화되지 않습니다.
# The footer has room for a few words.
panel-sync-footer-stopped = 동기화 중지됨
panel-sync-footer-unreachable = 동기화 폴더에 접근 불가
panel-sync-footer-check-devices = 기기를 확인하세요
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = 닫기
panel-sync-off-title = 동기화 꺼짐
panel-sync-stopped-title = 동기화 중지됨
panel-sync-joining-title = 동기화 키를 기다리는 중
panel-sync-folder-missing-title = { $name } 폴더를 찾을 수 없음
panel-sync-folder-missing-title-unnamed = 동기화 폴더를 찾을 수 없음
panel-sync-folder-gone-title = { $name } 폴더에 { -brand-short-name }의 파일이 없음
panel-sync-folder-gone-title-unnamed = 동기화 폴더에 { -brand-short-name }의 파일이 없음
panel-sync-folder-denied-title = 동기화 폴더에 접근할 수 없음
panel-sync-folder-sign-in-title = 동기화 폴더에 로그인할 수 없음
panel-sync-unpaired-title = 다른 기기가 { $name } 폴더를 사용하고 있음
panel-sync-unpaired-title-unnamed = 다른 기기가 동기화 폴더를 사용하고 있음
panel-sync-newer-title = 다른 기기와 동기화할 수 없음
panel-sync-newer-own-title = 이 기기를 동기화할 수 없음
panel-sync-clock-ahead-title = { $device } 기기의 시계가 빠름
panel-sync-clocks-title = 기기들의 시계를 확인하세요
panel-sync-key-unreadable-title = 동기화에 접근 권한이 필요함
panel-sync-offline-title = { $name } 폴더에 접근할 수 없음
panel-sync-offline-title-unnamed = 동기화 폴더에 접근할 수 없음
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = { -brand-short-name }의 동기화 도우미가 응답하지 않음

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = 열린 창이 모두 사생활 보호 창일 때는 동기화 설정을 바꿀 수 없습니다
panel-sync-not-ready-title = { -brand-short-name }이 창을 열면 동기화 설정이 표시됩니다
# Shown while a sync folder the user chose is set up.
panel-sync-working = { $name } 폴더로 동기화를 설정하는 중…
panel-sync-no-folder-detail = Workspace가 이 기기에만 있습니다. 동기화하려면 모든 기기가 접근할 수 있는 폴더를 선택하세요.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Workspace는 이 기기에 그대로 있습니다. { $name } 폴더에 접근할 수 있게 되면 { -brand-short-name }이 다시 동기화합니다.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Workspace는 이 기기에 그대로 있습니다. { $name } 폴더에 접근할 수 있게 되면 { -brand-short-name }이 동기화합니다.
panel-sync-helper-detail = { -brand-short-name }이 계속 시도하는 동안 Workspace는 이 기기에 그대로 있습니다.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = { $name } 폴더가 있는 드라이브를 연결하거나, 변경…을 선택해 새 위치의 { $name } 폴더를 선택하세요.
panel-sync-folder-gone-detail = { $name } 폴더를 옮겼다면 새 위치의 폴더를 선택하세요. 옮기지 않았다면 { $name } 폴더를 다시 설정하세요.
panel-sync-folder-denied-page-title = { -brand-short-name }이 { $name } 폴더를 열 수 없습니다
panel-sync-folder-denied-detail = { -brand-short-name }에 { $name } 폴더를 읽고 쓸 권한이 필요합니다.
panel-sync-sign-in-cloud-title = { $service }에 다시 로그인하세요
panel-sync-sign-in-cloud-detail = { $service } 서비스가 { -brand-short-name }의 로그인을 더 이상 받아들이지 않습니다. { $service }에 다시 로그인할 때까지 이 기기는 동기화할 수 없습니다.
panel-sync-sign-in-server-title = { $server } 서버가 로그인을 받아들이지 않았습니다
panel-sync-sign-in-server-detail = { $server } 서버의 사용자 이름과 비밀번호를 확인하세요.
panel-sync-too-large-detail = { $name } 폴더의 파일이 너무 커서 동기화할 수 없습니다. 다른 폴더를 선택하세요.
panel-sync-key-gone-title = 이 기기에서 동기화가 꺼져 있습니다
panel-sync-key-gone-detail = 이 기기에는 { $name } 폴더의 Workspace에 맞는 동기화 키가 없습니다. Workspace는 이 기기에 안전하게 있습니다.
panel-sync-key-sealed-title = { -brand-short-name }이 이 기기에 저장된 동기화 키의 잠금을 풀 수 없습니다
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] { -brand-short-name }이 이 기기에 저장한 내용을 여는 키체인 항목이 없거나 다른 { -brand-short-name } 사본의 것이어서, 이 기기에서 동기화가 꺼져 있습니다.
        [win] { -brand-short-name }이 이 기기에 저장한 내용을 여는 Windows 자격 증명 관리자 항목이 없거나 다른 { -brand-short-name } 사본의 것이어서, 이 기기에서 동기화가 꺼져 있습니다.
       *[other] { -brand-short-name }이 이 기기에 저장한 내용을 여는 키링 항목이 없거나 다른 { -brand-short-name } 사본의 것이어서, 이 기기에서 동기화가 꺼져 있습니다.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] 동기화에 키체인 접근 권한이 필요합니다
        [win] 동기화에 자격 증명 관리자 접근 권한이 필요합니다
       *[other] 동기화에 키링이 필요합니다
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] macOS가 물으면 항상 허용을 선택하세요.
        [win] 다시 시도하거나 이 기기를 다시 시작하세요.
       *[other] 요청이 나타나면 키링의 잠금을 푸세요.
    }
panel-sync-joining-detail = 이 기기에 { $name } 폴더의 동기화 키가 필요합니다.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = 다른 기기의 동기화 키가 이 기기와 다릅니다. 다른 기기에서 설정 › 동기화 및 기기 › 기기 추가로 이동하세요. 그런 다음 이 기기에 코드를 입력하세요.
panel-sync-newer-device-detail = { $device } 기기가 더 새로운 버전의 { -brand-short-name }을 실행하고 있어서 이 기기는 { $device } 기기와 동기화할 수 없습니다. 이 기기의 { -brand-short-name }을 업데이트하세요.
panel-sync-newer-devices-detail = { $devices } 기기가 더 새로운 버전의 { -brand-short-name }을 실행하고 있어서 이 기기는 새 버전과 동기화할 수 없습니다. 이 기기의 { -brand-short-name }을 업데이트하세요.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = 다른 기기가 더 새로운 버전의 { -brand-short-name }을 실행하고 있어서 이 기기는 새 버전과 동기화할 수 없습니다. 이 기기의 { -brand-short-name }을 업데이트하세요.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = 더 새로운 버전의 { -brand-short-name }이 이 기기의 Workspace를 저장했습니다. 계속 동기화하려면 이 기기의 { -brand-short-name }을 업데이트하세요.
panel-sync-clock-ahead-detail = { $device } 기기에서 시간을 올바르게 맞추세요.
panel-sync-clocks-detail = 기기마다 시계가 올바른 시간을 가리키는지 확인하세요.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = 세부 정보 표시
panel-sync-now = 지금 동기화
panel-sync-try-again = 다시 시도
panel-sync-enter-code = 코드 입력…
panel-sync-restore = 백업에서 복원…
panel-sync-choose-folder = 폴더 선택…
panel-sync-choose-another = 다른 폴더 선택…
panel-sync-set-up-again = 폴더 다시 설정
panel-sync-sign-in-cloud-action = { $service }에 로그인…
panel-sync-edit-connection = 연결 편집…
panel-sync-start-over = 새 동기화 키로 처음부터 다시 시작…
panel-sync-dismiss = 닫기
panel-sync-check-updates = 업데이트 확인…
panel-sync-stop-label = 동기화 중지
panel-sync-stop-title = { $name } 폴더와의 동기화를 중지하시겠습니까?
panel-sync-stop-body = Workspace는 이 기기에 그대로 있습니다. 동기화 폴더를 다시 선택할 때까지 이 기기는 동기화하지 않습니다.
panel-sync-stop-body-server = Workspace는 이 기기에 그대로 있습니다. 동기화 폴더를 다시 선택할 때까지 이 기기는 동기화하지 않습니다. { -brand-short-name }은 { $server } 서버의 로그인 정보도 지웁니다.
panel-sync-stop-body-cloud = Workspace는 이 기기에 그대로 있습니다. 동기화 폴더를 다시 선택할 때까지 이 기기는 동기화하지 않습니다. { -brand-short-name }은 { $service } 로그인 정보도 지웁니다.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = 디스크가 가득 찼습니다.
panel-local-cause-denied = { -brand-short-name }에 프로필에 저장할 권한이 없습니다.
panel-local-cause-disk = 디스크에 문제가 있습니다.
