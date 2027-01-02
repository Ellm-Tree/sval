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
export-target-other = 다른 브라우저
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (전체 데이터)
# What a Workspace or a group with no name is called.
export-untitled-workspace = 제목 없는 Workspace
export-untitled-group = 제목 없는 그룹
# The title of the window that picks where to save the file.
export-pick-title = 내보내기
# The names of the file, before its extension.
export-file-name = { $browser }용 { -brand-short-name } { $day }
export-file-name-complete = { -brand-short-name } 데이터 { $day }
export-failed = 파일을 저장하지 못했습니다. 다른 위치를 선택해 보세요.
export-saved = 저장했습니다.
export-done = 완료
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = 다른 브라우저로 내보내기
export-lede = Workspace는 각각 북마크 폴더가 되고, 즐겨찾기는 새 브라우저의 즐겨찾기 모음으로 들어갑니다.
export-targets-label = 옮겨 갈 브라우저
export-choices-label = 내보낼 항목
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = 즐겨찾기
export-history = 기록
# Shown when export-target-complete is chosen.
export-complete-note = 이 파일에는 { -brand-short-name }이 이 기기에 보관하는 Workspace, 즐겨찾기, 기록, 설정이 모두 암호가 풀린 일반 JSON으로 들어갑니다. 키는 파일에 들어가지 않습니다.
export-cancel = 취소
# The button that picks where to save the file.
export-confirm = 내보내기…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Chrome에서 북마크 및 목록 › 북마크 및 설정 가져오기를 선택한 다음, 북마크 HTML 파일을 선택하고 이 파일을 고르세요.
export-notice-edge = Edge에서 설정 › 프로필 › 브라우저 데이터 가져오기를 열고, 즐겨찾기 또는 책갈피 HTML 파일을 선택한 다음 이 파일을 고르세요.
export-notice-edge-open = Workspace를 탭 그룹으로 열려면 Workspace의 폴더를 마우스 오른쪽 버튼으로 클릭하고 새 탭 그룹에서 모두 열기를 선택하세요. Workspace를 Edge 작업 영역으로 만들려면 폴더를 새 창에서 연 다음 작업 영역 만들기를 선택하세요.
export-notice-brave = Brave에서 북마크 › 북마크 및 설정 가져오기를 선택한 다음, 북마크 HTML 파일을 선택하고 이 파일을 고르세요.
export-notice-vivaldi = Vivaldi에서 파일 › 애플리케이션이나 파일에서 가져오기를 선택한 다음, 북마크 HTML 파일을 선택하고 이 파일을 고르세요.
export-notice-opera = Opera에서 설정 › 북마크 및 설정 가져오기를 열고, 북마크 HTML 파일을 선택한 다음 이 파일을 고르세요.
export-notice-arc = Arc는 다른 브라우저에서만 가져올 수 있으므로, 먼저 이 파일을 Chrome으로 가져오세요: 북마크 및 목록 › 북마크 및 설정 가져오기 › 북마크 HTML 파일. 그런 다음 Arc에서 Chrome의 데이터를 가져오세요.
export-notice-dia = Dia는 다른 브라우저에서만 가져올 수 있으므로, 먼저 이 파일을 Chrome으로 가져오세요: 북마크 및 목록 › 북마크 및 설정 가져오기 › 북마크 HTML 파일. 그런 다음 Dia에서 Chrome의 데이터를 가져오세요.
export-notice-firefox = Firefox에서 설정 › 일반 › 데이터 가져오기를 열고, HTML 파일의 북마크를 선택한 다음 이 파일을 고르세요.
export-notice-zen = Zen에서 설정 › 일반 › 데이터 가져오기를 열고, HTML 파일의 북마크를 선택한 다음 이 파일을 고르세요.
export-notice-safari = Safari에서 파일 › 파일 또는 폴더에서 브라우징 데이터 가져오기를 선택하고 이 파일을 고르세요.
export-notice-safari-open = Workspace를 탭 그룹으로 열려면 Workspace의 폴더를 Control-클릭하고 새로운 탭 그룹에서 열기를 선택하세요.
export-notice-other = 브라우저의 북마크 설정에서 북마크 HTML 파일을 가져오는 항목을 찾아 이 파일을 가져오세요.
export-notice-other-open = Workspace는 각각 폴더 하나이고, Workspace의 그룹은 그 안의 폴더입니다.
export-notice-complete = 이 파일에는 { -brand-short-name }이 보관하는 모든 것이 일반 JSON으로 들어 있고, 내용을 설명하는 README가 함께 있습니다.
export-notice-complete-keep = 이 파일은 암호화되어 있지 않으므로 본인만 접근할 수 있는 곳에 보관하세요.
# For Chrome and Brave.
export-notice-open-tab-group = Workspace를 탭 그룹으로 열려면 Workspace의 폴더를 마우스 오른쪽 버튼으로 클릭하고 새 탭 그룹에서 모두 열기를 선택하세요.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Workspace는 각각 탭이 담긴 폴더입니다. 폴더를 열면 탭을 되찾을 수 있습니다.
# For Arc and Dia.
export-notice-arrives-as-folder = Workspace는 각각 탭이 담긴 폴더로 들어옵니다.
# For Firefox and Zen.
export-notice-firefox-places = 즐겨찾기는 북마크 도구 모음에 들어가고, Workspace는 각각 기타 북마크 아래의 폴더가 됩니다.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = 오늘 { $time }
backup-when-yesterday = 어제 { $time }
backup-when-day = { $day } { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, { -brand-short-name }을 열었을 때
backup-label-before-delete = { $when }, 그룹 또는 Workspace를 삭제하기 전
backup-description =
    { $workspaces ->
       *[other] Workspace { $workspaces }개
    }, { $tabs ->
       *[other] 탭 { $tabs }개
    }
backup-none-title = { -brand-short-name }에 복원할 백업이 없습니다
backup-none-body = { -brand-short-name }은 하루에 한 번 Workspace를 백업합니다.
backup-ok = 확인
backup-restore-title = Workspace를 복원하시겠습니까?
backup-restore-body = 모든 기기의 Workspace가 선택한 백업으로 바뀝니다. 되돌릴 수 있도록 { -brand-short-name }이 먼저 현재 Workspace를 백업합니다.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name }이 선택한 백업의 Workspace로 다시 시작합니다.
# The label of the list of backups.
backup-choices-label = 백업 시점
backup-restore = 복원
backup-failed-title = { -brand-short-name }이 백업을 복원하지 못했습니다
backup-failed-body = Workspace는 바뀌지 않았습니다.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = 지문 { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = 동기화 키 저장
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } 동기화 키
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } 동기화 키
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = 동기화 키는 동기화된 { -brand-short-name } Workspace를 여는 열쇠입니다. 동기화 키는 내 기기에만 있습니다. 동기화 키를 비밀번호 관리자의 보안 메모에 보관하세요. 동기화 키를 동기화 폴더에 보관하면 안 됩니다. 기기를 모두 잃어버렸다면 새 기기에서 { -brand-short-name }을 설정하세요. “다른 기기에서 { -brand-short-name }을 사용하고 있습니다”를 선택하고, 동기화 폴더를 선택한 다음 “백업에서 복원”을 선택하세요. 위의 코드를 붙여넣으세요.
backup-key-save-failed = { -brand-short-name }이 선택한 위치에 동기화 키를 저장하지 못했습니다. 다른 위치를 선택하거나 동기화 키를 복사하세요.
# Shown on the Copy button once the key is copied.
backup-key-copied = 복사됨
backup-key-copied-status = { -brand-short-name }이 동기화 키를 복사했습니다. 동기화 키를 비밀번호 관리자의 보안 메모에 붙여넣으세요.
backup-key-refused = { -brand-short-name }은 동기화 키를 동기화 폴더에 저장할 수 없습니다. 동기화 폴더를 열 수 있는 사람이라면 누구나 그 키로 Workspace를 읽을 수 있기 때문입니다. 다른 위치를 선택하세요.
backup-key-warned = { -brand-short-name }이 동기화 키를 저장했습니다. 이 파일은 동기화 폴더와 같은 클라우드 계정에 있습니다. 클라우드 계정에 들어온 사람은 누구나 Workspace를 읽을 수 있습니다. 동기화 키는 비밀번호 관리자에 두는 편이 더 안전합니다.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = 동기화 키 백업
backup-key-body = 동기화 키는 동기화된 Workspace를 여는 열쇠입니다. 동기화 키는 내 기기에만 있습니다. 사본을 안전한 곳에 보관하세요.
# The button that copies the sync key.
backup-key-copy = 복사
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = 동기화 키를 비밀번호 관리자에 보관하기
backup-key-step-copy = 복사를 누르세요.
backup-key-step-note = 1Password, Bitwarden, Apple 암호 또는 다른 비밀번호 관리자에서 “{ -brand-short-name } 동기화 키”라는 보안 메모를 만드세요. 코드를 메모에 붙여넣으세요.
backup-key-step-restore = 기기를 모두 잃어버렸다면 새 기기에서 { -brand-short-name }을 설정하세요. 동기화 폴더를 선택한 다음 “백업에서 복원”을 선택하세요.
backup-key-other-ways = 동기화 키를 파일로 저장하거나 인쇄할 수도 있습니다. 동기화 키를 동기화 폴더에 보관하면 안 됩니다.
backup-key-print = 인쇄…
backup-key-save = 파일로 저장…
backup-key-done = 완료
