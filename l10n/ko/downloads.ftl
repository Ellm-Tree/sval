# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = 다운로드
downloads-clear-list = 목록 지우기
# The name of the switch between the two views below.
downloads-views-label = 다운로드를 표시할 범위
downloads-view-this-workspace = 이 Workspace
downloads-view-all-workspaces = 모든 Workspace

## The panel with no downloads to list

downloads-empty-title = 아직 다운로드 없음
downloads-empty-title-this-workspace = 이 Workspace에 다운로드 없음
downloads-empty-body-any-workspace = 어느 Workspace에서든 다운로드한 파일이 이 목록에 표시됩니다.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = 이 창에서 다운로드한 파일이 이 목록에 표시됩니다.
downloads-empty-body-elsewhere = 다른 Workspace에 다운로드가 있습니다.
downloads-empty-show-all = 모든 Workspace 표시

## The button beside a download, and the row's menu

downloads-action-show = 폴더에서 보기
downloads-action-cancel = 다운로드 취소
downloads-action-retry = 다시 시도
downloads-action-review = 다운로드 검토
downloads-remove-from-list = 목록에서 제거
downloads-menu-pause = 일시 중지
downloads-menu-resume = 계속
downloads-menu-open = 열기
downloads-menu-go-to-page = 다운로드 페이지로 이동
downloads-menu-copy-link = 다운로드 링크 복사
downloads-menu-delete-file = 파일 삭제

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = 시작하는 중
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = { $time } 남음
downloads-status-left-rate = { $time } 남음, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = 몇 초 남음
downloads-status-left-soon-rate = 몇 초 남음, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = { $time } 후에 열림
downloads-status-opens-soon = 몇 초 후에 열림
downloads-status-opens-when-done = 완료되면 열림
downloads-status-paused = { $transfer }에서 일시 중지됨
downloads-status-done = 완료
downloads-status-done-size-site = { $size }, { $site }에서 받음
downloads-status-done-site = { $site }에서 받음
downloads-status-missing = 파일이 이동되었거나 없음
downloads-status-deleted = 파일 삭제됨
downloads-status-failed = 다운로드 실패
downloads-status-canceled = 취소됨

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/초
downloads-duration-seconds = { $seconds }초
downloads-duration-minutes = { $minutes }분
downloads-duration-hours = { $hours }시간
downloads-duration-hours-minutes = { $hours }시간 { $minutes }분

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = { $name } Workspace에서 받음
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = { $name } Workspace(에이전트 Workspace)에서 받음
downloads-from-deleted-workspace = 삭제된 Workspace에서 받음
downloads-from-unknown-tab = { -brand-short-name }이 찾지 못한 탭에서 받음
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = 알 수 없는 Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } 사이트가 여러 파일을 다운로드하려고 합니다.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } 사이트는 다운로드가 “항상 허용 안 함”으로 설정되어 있습니다.
downloads-stopped-status = { -brand-short-name }이 다운로드를 중지했습니다.
downloads-stopped-allow-once = 한 번만 허용
downloads-stopped-always-allow = 항상 허용
downloads-stopped-dont-allow = 허용 안 함
downloads-stopped-never-allow = 항상 허용 안 함
downloads-stopped-site-settings = 사이트 설정

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = 뒤로
downloads-review-learn-more = 더 알아보기
downloads-review-delete = 파일 삭제
downloads-review-open = 파일 열기
downloads-review-allow = 다운로드 허용
downloads-blocked-parental-status = 자녀 보호 기능으로 차단됨
downloads-blocked-parental-title = 자녀 보호 기능으로 차단됨
downloads-blocked-parental-body = 이 기기의 자녀 보호 기능이 이 파일을 허용하지 않습니다.
downloads-blocked-organization-status = 조직에서 차단함
downloads-blocked-organization-title = 조직에서 이 파일을 차단했습니다
downloads-blocked-organization-body = 조직의 보안 소프트웨어가 이 기기에서 이 파일을 허용하지 않습니다.
downloads-flagged-organization-status = 조직에서 경고함
downloads-flagged-organization-title = 조직에서 이 파일에 경고를 표시했습니다
downloads-flagged-organization-body = 조직의 보안 소프트웨어가 이 파일에 대해 경고합니다. 파일을 받은 사이트를 신뢰하는 경우에만 다운로드를 허용하세요.
downloads-uncommon-status = 흔히 다운로드되지 않음
downloads-uncommon-title = 이 파일은 흔히 다운로드되는 파일이 아닙니다
downloads-uncommon-body = 이 파일을 다운로드하는 사람이 적어서 { -brand-short-name }이 파일의 안전 여부를 알 수 없습니다. 파일을 받은 사이트를 신뢰하는 경우에만 다운로드를 허용하세요.
downloads-unwanted-status = 원치 않는 소프트웨어일 수 있음
downloads-unwanted-title = 이 파일은 원치 않는 소프트웨어일 수 있습니다
downloads-unwanted-body = 원치 않는 소프트웨어는 요청하지 않은 방식으로 기기나 설정을 바꿀 수 있습니다.
downloads-insecure-status = 암호화 없이 다운로드됨
downloads-insecure-title = 이 파일은 암호화되지 않은 연결로 전송되었습니다
downloads-insecure-body = 같은 네트워크에 있는 누군가가 전송 중에 파일을 바꿨을 수 있습니다. 사이트가 https 주소로 파일을 제공한다면 그 주소에서 파일을 다운로드하세요.
downloads-harmful-status = 유해한 것으로 알려짐
downloads-harmful-title = 이 파일은 기기에 해를 끼칠 수 있습니다
downloads-harmful-body = 이 파일은 유해한 것으로 알려져 있습니다.
