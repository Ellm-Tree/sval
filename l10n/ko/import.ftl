# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = 다른 브라우저를 찾는 중…
import-none-found = 이 기기에서 다른 브라우저를 찾지 못했습니다.
# The name of the list of browsers.
import-sources-label = 브라우저
# Said to a screen reader once the list is ready.
import-found = 가져올 수 있는 브라우저 { $count }개를 찾았습니다.
import-add-file = 북마크 파일 가져오기…
# "Export" is a command in the other browser.
import-add-file-hint = 북마크 파일을 받으려면 다른 브라우저의 북마크 관리자를 열고 내보내기를 선택하세요.
# The title of the window that picks a bookmarks file.
import-pick-file-title = 북마크 파일 가져오기
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc 내보내기 파일
import-could-not-read = { $name } 파일을 읽지 못했습니다.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = 업무용과 집용처럼 나눈 탭 묶음입니다.
import-term-favorites = 즐겨찾기
import-term-favorites-meaning = 어느 Workspace에서든 열 수 있는 링크입니다.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = 북마크 파일
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = { $title } 세부 정보 숨기기
import-row-show-details = { $title } 세부 정보 표시
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = { $browser }에서 가져오려면 시스템 설정 › 개인정보 보호 및 보안 › 전체 디스크 접근 권한에서 { -brand-short-name }을 허용하세요.
import-row-open-system-settings = 시스템 설정 열기
import-row-unreadable-file = 이 파일을 읽지 못했습니다.
import-row-unreadable-browser = 이 브라우저를 읽지 못했습니다.
import-row-quit-first = { $browser } 브라우저가 열려 있는 동안에는 데이터를 읽을 수 없습니다. { $browser } 브라우저를 종료한 후 다시 시도하세요.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces = Workspace { $windows }개, 탭 { $tabs }개
import-summary-workspaces-bookmarks = Workspace { $windows }개, 탭 { $tabs }개, 북마크 { $bookmarks }개
import-summary-spaces = Space { $windows }개, 탭 { $tabs }개
import-summary-spaces-bookmarks = Space { $windows }개, 탭 { $tabs }개, 북마크 { $bookmarks }개
import-summary-bookmarks = 북마크 { $bookmarks }개
import-summary-nothing = 가져올 항목 없음
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted = 북마크 { $bookmarks }개. 열린 탭은 암호화되어 있습니다.
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread = { $summary }. 프로필 { $count }개를 읽지 못했습니다.
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. { $browser } 브라우저를 종료한 후 다시 시도하세요.
# Both of the above.
import-summary-unread-held = { $summary }. 프로필 { $count }개를 읽지 못했습니다. { $browser } 브라우저를 종료한 후 다시 시도하세요.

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
import-folded-no-workspace = Workspace 없음
import-folded-no-space = Space 없음
import-folded-workspaces = Workspace { $total }개 중 { $kept }개
import-folded-spaces = Space { $total }개 중 { $kept }개
import-folded-bookmarks-favorites = 북마크를 즐겨찾기로
import-folded-bookmarks-favorites-later = 북마크를 즐겨찾기로
import-folded-bookmarks-workspace = 북마크를 “{ $name }”(으)로
import-folded-bookmarks-workspace-later = 북마크를 “{ $name }”(으)로
import-folded-no-bookmarks = 북마크 없음
import-folded-no-bookmarks-later = 북마크 없음
import-folded-history = 기록
import-folded-history-later = 기록
import-folded-no-history = 기록 없음
import-folded-no-history-later = 기록 없음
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
import-encrypted-note = { $browser } 브라우저는 열린 탭을 암호화해서 보관하므로 열린 탭은 가져올 수 없습니다. 열린 탭을 가져오려면 { $browser }에서 모든 탭 북마크…를 선택한 다음, 그 폴더를 Workspace로 가져오세요.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = Space는 각각 Workspace가 됩니다
import-isolated-hint = 격리된 Workspace는 별도의 로그인 상태를 가집니다. 한 Workspace의 사이트는 다른 Workspace에서 같은 사이트에 로그인했는지 알 수 없습니다.
# A switch on each Workspace's line.
import-isolated = 격리
import-isolated-title = 격리: 이 Workspace의 사이트는 다른 Workspace의 로그인 상태를 볼 수 없습니다
# The names of the field that holds a Workspace's name.
import-window-name-label = { $source } Workspace { $number }의 Workspace 이름
import-window-name-label-space = { $source } Space { $number }의 Workspace 이름
# The name of the checkbox that chooses a Workspace.
import-window-tick = { $name } 가져오기
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } 창 { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs = 탭 { $count }개
import-window-tabs-groups = 탭 { $count }개, 그룹 { $groups }개
import-window-tabs-folders = 탭 { $count }개, 폴더 { $groups }개
import-history = { $browser }의 기록도 가져오기
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = { $browser }에서처럼 사용하지 않은 탭 보관
# The name of the list of times beside import-archive.
import-archive-after = 다음 기간 동안 사용하지 않은 탭 보관

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = 그룹
import-preview-folders = 폴더
import-preview-picked = { $path } · 탭 { $count }개
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = 그룹에 없는 탭 · { $count }
import-preview-loose-folder = 폴더에 없는 탭 · { $count }
import-preview-pick-group = 그룹을 선택하면 그룹의 탭이 표시됩니다.
import-preview-pick-folder = 폴더를 선택하면 폴더의 탭이 표시됩니다.
# Ends a list that shows only its first few tabs.
import-preview-more = 외 { $count }개

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend = { $browser }의 북마크 { $count }개를 가져올 방법을 선택하세요:
import-bookmarks-legend-file = 파일의 북마크 { $count }개를 가져올 방법을 선택하세요:
import-bookmarks-favorites = 즐겨찾기로
import-bookmarks-workspace = Workspace로
import-bookmarks-none = 가져오지 않음
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = { $browser } 북마크의 Workspace 이름
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } 북마크

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = 옮길 저장된 비밀번호 없음
import-logins-none-sub =
    { $noneCount ->
       *[other] { $noneNames }에는 저장된 비밀번호가 없습니다.
    }
import-logins-title = 비밀번호를 비밀번호 관리자로 옮기기
import-logins-sub = { -brand-short-name }은 비밀번호를 가져오지 않습니다.
import-logins-sub-have =
    { -brand-short-name }은 비밀번호를 가져오지 않습니다. { $count ->
       *[other] { $names }에 저장된 비밀번호가 있습니다.
    }
import-logins-sub-none =
    { -brand-short-name }은 비밀번호를 가져오지 않습니다. { $noneCount ->
       *[other] { $noneNames }에는 저장된 비밀번호가 없습니다.
    }
import-logins-sub-have-none =
    { -brand-short-name }은 비밀번호를 가져오지 않습니다. { $count ->
       *[other] { $names }에 저장된 비밀번호가 있습니다.
    } { $noneCount ->
       *[other] { $noneNames }에는 저장된 비밀번호가 없습니다.
    }
import-logins-hide-steps = 단계 숨기기
import-logins-show-steps = 단계 표시
import-logins-step-export = { $names }에서 비밀번호 내보내기
import-logins-step-import-into = 파일을 { $manager }(으)로 가져오기
import-logins-step-import = 사용하는 비밀번호 관리자로 파일을 가져오세요.
import-logins-step-delete = 내보낸 파일을 삭제하세요. 파일을 여는 사람은 누구나 비밀번호를 읽을 수 있습니다.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } 및 { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › 비밀번호 및 자동 완성 › Google 비밀번호 관리자 › 설정 › 비밀번호 내보내기
import-export-steps-edge = ⋯ › 비밀번호 › ⋯ › 비밀번호 내보내기
import-export-steps-brave = brave://password-manager/settings를 연 다음 비밀번호 내보내기
import-export-steps-vivaldi = vivaldi://password-manager/settings를 연 다음 비밀번호 내보내기
import-export-steps-arc = arc://password-manager/settings를 연 다음 비밀번호 내보내기
import-export-steps-dia = chrome://password-manager/settings를 연 다음 비밀번호 내보내기
import-export-steps-safari = 암호 앱에서 파일 › 모든 암호를 파일로 내보내기…
import-export-steps-firefox = ☰ › 비밀번호, 그런 다음 ⋯ › 비밀번호 내보내기…
import-export-steps-zen = about:logins를 연 다음 ⋯ › 비밀번호 내보내기…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , 가져오는 중
import-progress-done = , 가져옴
import-progress-failed = , 실패
# Buttons at the foot of the import.
import-start-browsing = 탐색 시작
import-close = 닫기
import-cancel = 취소
# The button that starts the import.
import-confirm = 가져오기
import-done = 완료
# The dialog's title.
import-title = 다른 브라우저에서 가져오기
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = 브라우저
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = 가져오기 진행률
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = { -brand-short-name }에 오신 것을 환영합니다! Arc에 보내는 헌사로, Arc에서 보낸 모든 해가 담긴 Arc 카드를 함께 가져왔습니다. { -brand-short-name }이 Arc만큼 웹을 즐거운 곳으로 만들어 주기를 바랍니다.
import-report-nothing = 새로 가져올 항목이 없습니다.
import-report-workspaces = Workspace { $workspaces }개를 { -brand-short-name }로 가져왔습니다.
import-report-favorites = 즐겨찾기 { $favorites }개를 { -brand-short-name }로 가져왔습니다.
import-report-history = 방문 기록을 { -brand-short-name }로 가져왔습니다.
import-report-workspaces-favorites = Workspace { $workspaces }개와 즐겨찾기 { $favorites }개를 { -brand-short-name }로 가져왔습니다.
import-report-workspaces-history = Workspace { $workspaces }개와 방문 기록을 { -brand-short-name }로 가져왔습니다.
import-report-favorites-history = 즐겨찾기 { $favorites }개와 방문 기록을 { -brand-short-name }로 가져왔습니다.
import-report-all = Workspace { $workspaces }개, 즐겨찾기 { $favorites }개, 방문 기록을 { -brand-short-name }로 가져왔습니다.
import-failed-history = { $browser }의 기록을 가져오지 못했습니다.
import-failed-open = { $browser }의 데이터를 열지 못했습니다. { $browser }에서 북마크를 HTML 파일로 내보낸 다음 그 파일을 가져오세요.
import-failed-read = { $browser }의 데이터를 읽지 못했습니다. { $browser }에서 북마크를 HTML 파일로 내보낸 다음 그 파일을 가져오세요.
import-try-again = 다시 시도
import-bookmarks-file = 북마크 파일 가져오기…
import-send-report = 보고서 보내기…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = 북마크 메뉴
import-folder-other-bookmarks = 기타 북마크
