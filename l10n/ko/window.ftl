# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = 새 Peek 창
menubar-launcher = 런처…
menubar-restore-backup = 백업에서 Workspace 복원…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Zero-G 시작
menubar-exit-zero-g = Zero-G 종료
menubar-card = 내 { -brand-short-name } 카드
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = 새 Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Workspace 패널 숨기기
menubar-show-panel = Workspace 패널 표시
menubar-previous-workspace = 이전 Workspace
menubar-next-workspace = 다음 Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = 즐겨찾기
menubar-favorites-accesskey = a
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = 즐겨찾기에 추가
menubar-remove-from-favorites = 즐겨찾기에서 제거
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = 보관함
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = 탭
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = 마지막으로 닫은 탭 다시 열기
menubar-copy-address = 주소 복사
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = 정리된 주소 복사
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = 마크업 시작
menubar-exit-markup = 마크업 종료
menubar-take-screenshot = 스크린샷 찍기
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = 확장 기능
menubar-extensions-accesskey = E
menubar-battery-saver = 배터리 절약 모드
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } 문서
menubar-documentation-accesskey = D
menubar-send-feedback = 의견 보내기…
menubar-reddit = Reddit의 { -brand-short-name }
menubar-bluesky = Bluesky의 { -brand-short-name }
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = 메뉴 더 보기

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = 도구 모음
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = 고정된 확장 기능
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Workspace 표시 또는 숨기기
# The mark a private window shows.
toolbar-private-badge = 사생활 보호
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = 장치
toolbar-media = 동영상 및 오디오
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = 마크업
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = 사이트 설정
toolbar-translate = 번역
toolbar-reader-view = 읽기 모드
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = 읽기 모드 시작
toolbar-reader-view-close = 읽기 모드 닫기
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = 즐겨찾기
toolbar-favorite-add = 즐겨찾기에 추가
toolbar-favorite-remove = 즐겨찾기에서 제거
toolbar-split-view = 분할 화면
toolbar-battery-saver = 배터리 절약 모드
toolbar-history = 기록
toolbar-downloads = 다운로드
toolbar-notices = 안내
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = 기타 도구

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = 창
toolbar-set-navigation = 탐색
toolbar-set-private-window = 사생활 보호 창
toolbar-set-privacy = 개인 정보 및 보안
toolbar-set-address = 주소
toolbar-set-site-controls = 사이트 제어
toolbar-set-page = 페이지
toolbar-set-more-tools = 기타 도구
toolbar-set-battery-saver = 배터리 절약 모드
toolbar-set-extensions = 확장 기능
toolbar-set-split-view = 분할 화면
toolbar-set-records = 다운로드 및 기록

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (웹 사이트에서만)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: 켜짐. 클릭하면 이 사이트의 JavaScript를 끄고 새로 고칩니다.
       *[off] JavaScript: 꺼짐. 클릭하면 이 사이트의 JavaScript를 켜고 새로 고칩니다.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: 켜짐. 클릭하면 { $host }의 JavaScript를 끄고 새로 고칩니다.
       *[off] JavaScript: 꺼짐. 클릭하면 { $host }의 JavaScript를 켜고 새로 고칩니다.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: 내 규칙에 따라 이 사이트에서 켜짐. 클릭하면 JavaScript를 끄고 새로 고칩니다.
       *[off] JavaScript: 내 규칙에 따라 이 사이트에서 꺼짐. 클릭하면 JavaScript를 켜고 새로 고칩니다.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: 내 규칙에 따라 { $host }에서 켜짐. 클릭하면 JavaScript를 끄고 새로 고칩니다.
       *[off] JavaScript: 내 규칙에 따라 { $host }에서 꺼짐. 클릭하면 JavaScript를 켜고 새로 고칩니다.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: 켜짐 (사생활 보호 창에서는 변경할 수 없음)
       *[off] JavaScript: 꺼짐 (사생활 보호 창에서는 변경할 수 없음)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: 내 규칙에 따라 이 사이트에서 켜짐 (사생활 보호 창에서는 변경할 수 없음)
       *[off] JavaScript: 내 규칙에 따라 이 사이트에서 꺼짐 (사생활 보호 창에서는 변경할 수 없음)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: 내 규칙에 따라 { $host }에서 켜짐 (사생활 보호 창에서는 변경할 수 없음)
       *[off] JavaScript: 내 규칙에 따라 { $host }에서 꺼짐 (사생활 보호 창에서는 변경할 수 없음)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Workspace 패널 표시
toolbar-show-panel-named = Workspace 패널 표시, { $name }
toolbar-devices-in-use = { $devices } 사용 중. 클릭하면 Workspace 패널이 표시됩니다.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] 카메라
        [microphone] 마이크
        [screen] 화면
        [xr] VR 헤드셋
       *[serial] 직렬 장치
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] 카메라
        [microphone] 마이크
        [screen] 화면
        [xr] VR 헤드셋
       *[serial] 직렬 장치
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace 패널
shortcuts-group-favorites = 즐겨찾기
shortcuts-group-pins = 핀
shortcuts-group-links = 링크

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Workspace 패널 표시 또는 숨기기
shortcuts-previous-workspace = 이전 Workspace
shortcuts-next-workspace = 다음 Workspace
shortcuts-new-workspace = 새 Workspace
shortcuts-move-between-areas = 주소 표시줄, Workspace 패널, 페이지 사이 이동
shortcuts-next-row = 다음 행
shortcuts-previous-row = 이전 행
shortcuts-first-row = 첫 행
shortcuts-last-row = 마지막 행
shortcuts-extend-down = 선택 영역을 아래로 확장
shortcuts-extend-up = 선택 영역을 위로 확장
shortcuts-toggle-selected = 행 선택 또는 선택 해제
shortcuts-clear-selection = 선택 해제
shortcuts-go-to-row-by-name = 이름으로 행 찾아가기
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = 이름의 첫 글자들을 입력
shortcuts-open-group = 그룹 열기
shortcuts-close-group = 그룹 닫기 또는 행이 속한 그룹으로 이동
shortcuts-activate-row = 탭 표시 또는 그룹 열기/닫기
shortcuts-rename = 이름 변경
shortcuts-close-row = 탭 닫기 또는 그룹 삭제
shortcuts-move-up = 위로 이동
shortcuts-move-down = 아래로 이동
shortcuts-move-into-group = 위의 그룹 안으로 이동
shortcuts-move-out-of-group = 그룹 밖으로 이동
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = 분할 화면의 다음 화면
shortcuts-previous-pane = 분할 화면의 이전 화면
shortcuts-move-pane-left = 분할 화면에서 화면을 왼쪽으로 이동
shortcuts-move-pane-right = 분할 화면에서 화면을 오른쪽으로 이동
shortcuts-row-menu = 행의 메뉴 열기
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = 가장자리에서 Workspace 패널 넓히기 또는 좁히기

## Favorites' shortcuts

shortcuts-favorite-menu = 즐겨찾기 메뉴에서 즐겨찾기의 메뉴 열기
shortcuts-move-between-favorites = 홈 페이지에서 즐겨찾기 사이 이동
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = 화살표 키
shortcuts-move-favorite-left = 홈 페이지에서 즐겨찾기를 왼쪽으로 이동
shortcuts-move-favorite-right = 홈 페이지에서 즐겨찾기를 오른쪽으로 이동
shortcuts-add-favorite = 페이지를 즐겨찾기에 추가
shortcuts-manage-favorites = 즐겨찾기 관리

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = 핀 { $number }번으로 이동
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = 링크를 Quick Peek으로 열기
shortcuts-toggle-history = 기록 표시 또는 숨기기
shortcuts-show-history = 기록 표시
shortcuts-full-screen = 전체 화면
shortcuts-reader-view = 읽기 모드
shortcuts-search-web = 웹 검색
shortcuts-split-tab = 탭 분할 또는 분할 화면에 화면 추가
shortcuts-separate-split = 분할 화면 해제
shortcuts-toggle-markup = 마크업 시작 또는 종료
shortcuts-copy-clean-address = 추적 매개변수를 뺀 페이지 주소 복사
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } 또는 { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = 실행 취소
favorites-menu-redo = 다시 실행
favorites-menu-open = 열기
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = 다음에서 열기
favorites-menu-open-window = 새 창에서 열기
favorites-menu-open-private = 사생활 보호 창에서 열기
# Opens every favorite in a folder.
favorites-menu-open-all = 모두 열기
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = 고정
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = 즐겨찾기로 이동
favorites-menu-pin-here = 이 Workspace에 고정
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = 표시할 Workspace
favorites-menu-rename = 이름 변경
favorites-menu-edit-address = 주소 편집
favorites-menu-delete = 삭제
favorites-menu-cut = 잘라내기
favorites-menu-copy = 복사
favorites-menu-paste = 붙여넣기
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = 다음으로 이동
favorites-menu-move-up = 위로 이동
favorites-menu-move-down = 아래로 이동
favorites-menu-move-left = 왼쪽으로 이동
favorites-menu-move-right = 오른쪽으로 이동
favorites-menu-sort-by-name = 이름순 정렬
favorites-menu-new-folder = 새 폴더
favorites-menu-new-separator = 새 구분자
favorites-menu-export = 내보내기…
favorites-menu-manage = 즐겨찾기 관리…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = 이름 변경…
favorites-menu-edit-address-dialog = 주소 편집…
favorites-menu-new-folder-dialog = 새 폴더…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = 이 기기에만 있음
# The folder that holds every favorite.
favorites-menu-root-folder = 즐겨찾기
favorites-menu-untitled-folder = 제목 없는 폴더
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = { $folder } 폴더 안

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
       *[other] 탭 { $count }개를 여시겠습니까?
    }
favorites-menu-open-tabs-body = 한꺼번에 이렇게 많이 열면 { -brand-short-name }이 느려질 수 있습니다.
favorites-menu-open-tabs-warn = 여러 탭을 열어 { -brand-short-name }이 느려질 수 있을 때 경고
favorites-menu-open-tabs-confirm = 탭 열기

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = 즐겨찾기 이름 변경
favorites-menu-rename-folder-title = 폴더 이름 변경
favorites-menu-rename-pin-title = 핀 이름 변경
favorites-menu-rename-pin-folder-title = 핀 폴더 이름 변경
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = 이름
favorites-menu-rename-confirm = 이름 변경
favorites-menu-edit-address-title = 주소 편집
# The label of the field for a favorite's address.
favorites-menu-address-field = 주소
favorites-menu-address-invalid = { -brand-short-name }이 열 수 있는 주소가 아닙니다.
favorites-menu-edit-address-confirm = 저장
favorites-menu-delete-folder-title = “{ $name }” 폴더를 삭제하시겠습니까?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
       *[other] 이 폴더에는 즐겨찾기 { $count }개가 있습니다. 이 메뉴의 실행 취소로 즐겨찾기를 되살릴 수 있습니다.
    }
favorites-menu-delete-folder-confirm = 폴더 삭제
favorites-menu-new-folder-title = 새 폴더
favorites-menu-new-pin-folder-title = 핀 폴더 만들기
favorites-menu-new-folder-confirm = 만들기

## Manage Favorites

favorites-menu-editor-empty = 아직 추가한 즐겨찾기가 없습니다.
favorites-menu-editor-no-matches = 검색과 일치하는 즐겨찾기가 없습니다.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = 새 폴더
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = 열기
favorites-menu-editor-key-rename = 이름 변경
favorites-menu-editor-key-delete = 삭제
favorites-menu-editor-key-move = 이동
favorites-menu-editor-key-undo = 실행 취소
favorites-menu-editor-key-close = 닫기
# The dialog's title.
favorites-menu-editor-title = 즐겨찾기 관리
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = 즐겨찾기 검색
    .aria-label = 즐겨찾기 검색
# The button that makes a folder.
favorites-menu-editor-new-folder = 새 폴더
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = 이름
favorites-menu-editor-column-address = 주소
favorites-menu-editor-column-folder = 폴더
# The list's name.
favorites-menu-editor-tree =
    .aria-label = 즐겨찾기
favorites-menu-editor-done = 완료

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
       *[other] 즐겨찾기 { $favorites }개 삭제됨
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
       *[other] 폴더 { $folders }개 삭제됨
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
       *[other] 구분자 { $separators }개 삭제됨
    }
favorites-menu-editor-deleted-favorite-folder = 즐겨찾기 { $favorites }개와 폴더 { $folders }개 삭제됨
favorites-menu-editor-deleted-favorite-separator = 즐겨찾기 { $favorites }개와 구분자 { $separators }개 삭제됨
favorites-menu-editor-deleted-folder-separator = 폴더 { $folders }개와 구분자 { $separators }개 삭제됨
favorites-menu-editor-deleted-favorite-folder-separator = 즐겨찾기 { $favorites }개, 폴더 { $folders }개, 구분자 { $separators }개 삭제됨

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = 다음에서 사용:
extensions-menu-enabled-on-site = { $site }에서 사용
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = 도구 모음에 고정
extensions-menu-unpin = 도구 모음에서 고정 해제
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = 도구 모음에 고정
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = 도구 모음에 고정할 Workspace
extensions-menu-select-all = 모두 선택
extensions-menu-deselect-all = 모두 선택 해제
extensions-menu-view-in-sidebar = 사이드바에서 보기
extensions-menu-manage = 확장 기능 관리
extensions-menu-disable = 확장 기능 사용 안 함…
extensions-menu-remove = 확장 기능 제거
extensions-menu-disable-title = { $name } 확장 기능을 사용 중지하시겠습니까?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } 확장 기능이 확장 기능 메뉴에서 사라지고 어느 사이트에서도 작동하지 않습니다. 설정 › 확장 기능에서 { $name } 확장 기능을 다시 켤 수 있습니다.
extensions-menu-disable-confirm = 사용 안 함

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = { $site }에서 아무것도 보거나 변경할 수 없음
extensions-menu-can-one = { $first } 가능
extensions-menu-can-two = { $first }, { $second } 가능
extensions-menu-can-three = { $first }, { $second }, { $third } 가능
extensions-menu-can-four = { $first }, { $second }, { $third }, { $fourth } 가능
extensions-menu-can-pages = { $site }의 페이지 읽기 및 변경
extensions-menu-can-requests = { $site }의 페이지가 맺는 모든 연결 보기
extensions-menu-can-block = { $site }의 페이지가 맺는 모든 연결 보기 및 차단
extensions-menu-can-cookies = { $site }의 쿠키 읽기 및 변경
extensions-menu-can-navigation = { $site }에서 여는 페이지 보기

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = 링크를 Quick Peek으로 열기
# A Peek is a small window of its own.
page-menu-open-link-peek = 링크를 Peek에서 열기
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = 링크를 Workspace에서 열기
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = 링크를 격리된 탭에서 열기
page-menu-add-link-favorite = 링크를 즐겨찾기에 추가
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = 마크업 시작
page-menu-exit-markup = 마크업 종료

## The Reload button's menu

page-menu-reload = 새로 고침
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = 강력 새로 고침
page-menu-clear-cache-reload = 사이트 캐시 지우고 새로 고침

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = 사생활 보호 Peek
peek-tag-tooltip = 이 Peek은 Workspace에 속해 있지 않습니다.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = 이 Peek은 Workspace에 속해 있지 않으며, { $time } 동안 사용하지 않으면 { -brand-short-name }이 Peek을 기록 › 보관된 탭으로 옮깁니다.
peek-tag-private-tooltip = 이 사생활 보호 Peek은 Peek을 연 사생활 보호 창을 닫으면 함께 닫힙니다.
peek-tag-private-tooltip-idle = 이 사생활 보호 Peek은 Peek을 연 사생활 보호 창을 닫거나 { $time } 동안 사용하지 않으면 닫힙니다.
peek-idle-weeks =
    { $count ->
       *[other] { $count }주
    }
peek-idle-days =
    { $count ->
       *[other] { $count }일
    }
peek-idle-hours =
    { $count ->
       *[other] { $count }시간
    }
peek-idle-minutes =
    { $count ->
       *[other] { $count }분
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = 방금
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = 닫기
peek-switcher-close-named = { $title } 닫기
peek-switcher-close-all = 모든 Peek 닫기

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = { $name } Workspace
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = 제목 없는 Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = { $name }에서 열기
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = { $workspace }에서 열기
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = 사생활 보호 창에서 열기
peek-open-private-label = { $name }에서 열기
peek-open-private-name = 사생활 보호 창
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = 다른 Workspace에서 열기
peek-open-new-window = 새 창에서 열기 ({ $click })
peek-open-in-new-window = { $workspace }에서 새 창으로 열기
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = 격리됨: 이 Workspace의 사이트는 다른 Workspace의 로그인 상태를 볼 수 없습니다
peek-isolated-hint = 격리됨. 다시 로그인해야 할 수 있습니다.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = 이 페이지는 { $workspace }에서 열 수 없습니다
peek-cant-open-body-signed-in = 이 Peek은 다른 Workspace의 로그인 상태를 쓰고 있어서 { $workspace }에서 페이지를 다시 로드해야 하는데, 이 페이지는 그렇게 로드할 수 없습니다.
peek-cant-open-body-isolated = { $workspace }는 격리되어 있어서 { $workspace }에서 페이지를 다시 로드해야 하는데, 이 페이지는 그렇게 로드할 수 없습니다.
peek-cant-open-body-own-sign-ins = 이 Peek의 페이지는 별도의 로그인 상태를 가지고 있어서 { $workspace }에서 페이지를 다시 로드해야 하는데, 이 페이지는 그렇게 로드할 수 없습니다.
peek-cant-open-confirm = 확인
peek-reload-title = { $workspace }에서 여시겠습니까?
peek-reload-body-signed-in = 이 Peek은 다른 Workspace의 로그인 상태를 쓰고 있어서, 이 페이지는 { $workspace }의 로그인 상태로 다시 로드되며 다시 로그인해야 할 수 있습니다. 페이지의 뒤로 가기 기록과 입력한 내용은 사라집니다.
peek-reload-body-isolated = { $workspace }는 격리되어 있어서, 이 페이지는 { $workspace }의 로그인 상태로 다시 로드되며 다시 로그인해야 할 수 있습니다. 페이지의 뒤로 가기 기록과 입력한 내용은 사라집니다.
peek-reload-body-own-sign-ins = 이 Peek의 페이지는 별도의 로그인 상태를 가지고 있어서, 이 페이지는 { $workspace }의 로그인 상태로 다시 로드되며 다시 로그인해야 할 수 있습니다. 페이지의 뒤로 가기 기록과 입력한 내용은 사라집니다.
peek-reload-quiet = 격리된 Workspace에서 링크가 다시 로드된다는 알림을 다시 표시 안 함
peek-reload-confirm = 열기

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = 링크 도킹이 이 링크를 { $workspace }에서 열었습니다
# The button that opens Link Docking's settings.
peek-docked-settings = 설정

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = 주소 복사
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = 분할 화면에서 열기
quick-peek-open-as-tab = 탭으로 열기
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Quick Peek 닫기
quick-peek-close-tooltip = 닫기 ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = 출처: { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = 분할 화면에서 이 페이지를 이 탭 옆에 표시
quick-peek-split-join = 이 페이지를 이 분할 화면에 추가
quick-peek-split-full = 분할 화면에는 페이지를 { $count }개까지 둘 수 있는데, 이 분할 화면은 가득 찼습니다
quick-peek-split-pin = 이 Quick Peek을 연 페이지가 핀이어서 분할 화면을 만들 수 없습니다

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = 기록 검색
# The button that opens the menu of groupings and orders below.
history-group-by = 그룹 기준
# The name of the switch between the four lists below.
history-lists-label = 표시
history-list-all = 전체
history-list-closed = 닫은 탭
history-list-archived = 보관된 탭
# Closed tabs that had text typed into their page.
history-list-drafts = 작성 중인 글
# The name of the switch between the two scopes below.
history-scope-label = 표시 범위
history-scope-this-workspace = 이 Workspace
history-scope-all-workspaces = 모든 Workspace
# The list's name.
history-list-label = 기록
# The panel's page's title.
history-panel-title = 기록
history-clear-recent = 최근 기록 지우기…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = 최근 기록 지우기

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = 날짜
history-group-site = 사이트
history-group-date-site = 날짜 및 사이트
history-group-none = 없음
history-sort-recent = 최근 방문순
history-sort-visited = 자주 방문순

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = 작성 중
history-mark-closed = 닫음
history-mark-archived = 보관됨
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, 복원됨
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = 삭제된 Workspace

## The list with nothing to show

history-empty-this-workspace = 이 Workspace에 기록 없음
history-empty-all = 기록 없음
# Nothing matches the search.
history-empty-matches = 일치하는 항목 없음
history-empty-archived = 보관된 탭 없음
history-empty-closed = 닫은 탭 없음
history-empty-drafts = 작성 중인 글 없음

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = 탭 다시 열기
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = 입력한 텍스트 복사
history-menu-copy-address = 주소 복사
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = 정리된 주소 복사
history-menu-delete-closed-tab = 닫은 탭 삭제
history-menu-delete-archived-tab = 보관된 탭 삭제
history-menu-delete-page = 페이지 삭제
history-menu-open-here = 이 Workspace에서 열기
history-menu-open-there = { $name }에서 열기
history-menu-open-peek = Peek에서 열기
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Quick Peek으로 열기
history-menu-split = 이 탭과 분할
history-menu-create-markup = 마크업 시작
history-menu-forget-site = 이 사이트 기록 삭제…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = 최근 기록 지우기
history-clear-data-title = 탐색 데이터 지우기
history-clear-on-close-title = { -brand-short-name }을 닫을 때 지우기
history-clear-confirm = 지우기
history-clear-on-close-confirm = 변경 내용 저장
# On the button while the clear runs.
history-clearing = 지우는 중…
# The name of the menu of time ranges.
history-clear-range-label = 기간
history-clear-cancel = 취소

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = 지난 1시간
history-clear-range-two-hours = 지난 2시간
history-clear-range-four-hours = 지난 4시간
history-clear-range-today = { $time } 이후
history-clear-range-everything = 전체

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = 방문 및 다운로드 기록
history-clear-history-note = { -brand-short-name }이 방문한 사이트와 다운로드한 파일의 기록을 지웁니다.
history-clear-cookies = 쿠키 및 사이트 데이터
history-clear-cookies-note = 사이트에서 로그아웃되고 장바구니가 비워집니다.
history-clear-cache = 임시 캐시된 파일 및 페이지
history-clear-cache-note = { -brand-short-name }이 사이트를 더 빨리 로드하려고 저장해 둔 페이지와 파일의 사본을 삭제합니다.
history-clear-forms = 저장된 양식 정보
history-clear-forms-note = { -brand-short-name }이 양식에 입력한 이름, 이메일 주소 등 모든 내용을 지웁니다.
history-clear-site-settings = 사이트 설정
history-clear-site-settings-note = { -brand-short-name }이 사이트별로 바꾼 권한과 설정을 기본값으로 되돌립니다.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name }이 이 기간에 사이트별로 바꾼 권한과 확대/축소를 기본값으로 되돌립니다. 전체를 선택하지 않으면 다른 사이트 설정은 그대로 남습니다.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = 지울 기록
history-clear-scope-device = 이 기기의 기록
history-clear-scope-all = 모든 기기의 기록
history-clear-scope-note = 일부 기록은 다른 기기에 남을 수 있습니다.
history-clear-everything-warning = { -brand-short-name }이 선택한 항목을 모두 지우며, 지운 뒤에는 되돌릴 수 없습니다.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = 안내
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = 이 기기가 다른 기기와 동기화되고 있지 않습니다
notices-pairing-refused = 다른 기기의 코드가 맞지 않았습니다.
notices-pairing-stopped = { -brand-short-name }이 다른 기기의 코드 찾기를 중단했습니다.
notices-pairing-enter-code = 코드 다시 입력
notices-pairing-dismiss = 나중에
notices-search-title = 검색 엔진이 변경되었습니다
notices-search-engine-removed = { $oldEngine } 검색 엔진은 { -brand-short-name }에서 더 이상 사용할 수 없습니다. 이제 { $newEngine } 검색 엔진으로 검색합니다.
notices-search-settings-reset = { -brand-short-name }이 검색 설정을 읽지 못했습니다. 이제 { $newEngine } 검색 엔진으로 검색합니다.
notices-search-settings = 검색 설정
notices-search-dismiss = 확인
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = 업데이트를 마치려면 실행 중인 다른 { -brand-short-name }을 닫으세요.
notices-update-other-copy-restart = 그래도 업데이트하고 다시 시작
notices-update-other-copy-dismiss = 나중에
# The buttons on the notice that an extension was added.
notices-extension-confirm = 확인
notices-extension-pin = 도구 모음에 고정

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = 기록
sidebar-markup-notes = 마크업 메모
sidebar-close = 사이드바 닫기
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = 사이드바 크기 조정

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = 실행 취소
# The button that closes the message.
undo-dismiss = 닫기
