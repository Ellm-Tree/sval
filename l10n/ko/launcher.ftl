# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = 열린 탭
launcher-section-favorites =
    .label = 핀 및 즐겨찾기
launcher-section-history =
    .label = 기록
launcher-section-suggestions =
    .label = 검색 제안

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = 최근 탭

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = 자주 방문한 사이트

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = 최근 검색

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = 계산기
launcher-section-convert =
    .label = 변환
launcher-section-date =
    .label = 날짜
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = 검색
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = 최근 계산

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, 위치: { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name } 명령

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = { $name } Workspace로 이동
launcher-command-go-to-workspace-synonyms = workspace, 워크스페이스, 전환, 이동, switch
launcher-command-go-to-workspace-description = 이 창에 Workspace의 탭 표시
launcher-command-next-workspace = 다음 Workspace
launcher-command-next-workspace-synonyms = workspace 전환, 워크스페이스 전환, 다음, 앞으로, switch workspace, space
launcher-command-next-workspace-description = 이 창에 목록의 다음 Workspace 표시
launcher-command-previous-workspace = 이전 Workspace
launcher-command-previous-workspace-synonyms = workspace 전환, 워크스페이스 전환, 이전, 뒤로, switch workspace, space
launcher-command-previous-workspace-description = 이 창에 목록의 이전 Workspace 표시
launcher-command-new-workspace = 새 Workspace
launcher-command-new-workspace-synonyms = workspace 추가, workspace 만들기, 워크스페이스 추가, 워크스페이스 만들기, add workspace, space
launcher-command-new-workspace-description = 새 탭 묶음을 위한 빈 Workspace 시작
launcher-command-rename-workspace = Workspace 이름 변경
launcher-command-rename-workspace-synonyms = workspace 편집, 워크스페이스 편집, 이름, 색, 색상, 이모지, name, color, emoji
launcher-command-rename-workspace-description = 이 Workspace의 이름, 색, 이모지 변경
launcher-command-move-tab = 이 탭을 다음으로 이동…
launcher-command-move-tab-synonyms = 탭 보내기, 탭 옮기기, workspace, 워크스페이스, send tab
launcher-command-move-tab-description = 지금 보는 탭을 다른 Workspace로 보내기
launcher-command-rename-tab = 이 탭 이름 변경
launcher-command-rename-tab-synonyms = 이름, 제목, 레이블, name, title
launcher-command-rename-tab-description = 탭에 원하는 이름 붙이기
launcher-command-remove-tab-name = 이 탭의 이름 제거
launcher-command-remove-tab-name-synonyms = 이름 지우기, 이름 재설정, 이름 변경 취소, 페이지 제목, 제목 사용, clear name, reset name
launcher-command-remove-tab-name-description = 탭에 다시 페이지 제목 표시
launcher-command-pin = 이 탭 고정
launcher-command-pin-synonyms = 핀, 고정, 유지, pin, keep
launcher-command-pin-description = 탭을 모든 Workspace의 탭 위에 핀으로 고정
launcher-command-pin-here = 이 탭을 이 Workspace에 고정
launcher-command-pin-here-synonyms = 핀, 고정, 유지, 여기만, 이 workspace, 이 워크스페이스, pin, keep
launcher-command-pin-here-description = 탭을 이 Workspace에서만 탭 위에 핀으로 고정
launcher-command-unpin = 이 핀을 즐겨찾기로 이동
launcher-command-unpin-synonyms = 고정 해제, 핀 제거, 즐겨찾기, unpin, favorite
launcher-command-unpin-description = 핀을 없애고 페이지를 즐겨찾기에 보관
launcher-command-add-favorite = 즐겨찾기에 추가
launcher-command-add-favorite-synonyms = 북마크, 즐겨찾기, 별표, 페이지 저장, bookmark, star, favorite
launcher-command-add-favorite-description = 페이지를 즐겨찾기에 저장
launcher-command-manage-favorites = 즐겨찾기 관리
launcher-command-manage-favorites-synonyms = 북마크, 정리, 즐겨찾기 편집, 라이브러리, bookmarks, favorites
launcher-command-manage-favorites-description = 여러 즐겨찾기를 한꺼번에 이동, 이름 변경, 삭제
launcher-command-copy-address = 주소 복사
launcher-command-copy-address-synonyms = url, 링크, 링크 복사, link, copy link
launcher-command-copy-address-description = 페이지의 주소를 클립보드에 복사
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = 주소 복사됨
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = 주소 복사됨
launcher-command-copy-clean-address = 정리된 주소 복사
launcher-command-copy-clean-address-synonyms = url, 링크, 링크 복사, 정리된 링크, 깨끗한 주소, 추적, 제거, link, copy link, clean link, tracking, utm
launcher-command-copy-clean-address-description = 추적 매개변수를 뺀 페이지 주소 복사
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = 정리된 주소 복사됨
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = 정리된 주소 복사됨
launcher-command-copy-markdown-link = Markdown 링크 복사
launcher-command-copy-markdown-link-synonyms = md, 마크다운, 링크, 링크 복사, 제목, link, copy link, title
launcher-command-copy-markdown-link-description = 페이지의 제목과 주소를 Markdown 링크로 복사
launcher-command-unload-tab = 이 탭을 절전 상태로 전환
launcher-command-unload-tab-synonyms = 절전, 잠자기, 재우기, 언로드, 메모리, 확보, 일시 중단, unload, memory, suspend, discard, sleep
launcher-command-unload-tab-description = 탭으로 돌아갈 때까지 탭의 메모리 비우기
launcher-command-keep-tab-loaded = 이 탭 깨워 두기
launcher-command-keep-tab-loaded-synonyms = 깨워 두기, 절전 안 함, 로드 유지, 메모리, 백그라운드, keep loaded, never sleep, memory, background
launcher-command-keep-tab-loaded-description = { -brand-short-name }이 탭을 절전 상태로 전환하지 않게 하기
launcher-command-let-tab-unload = 이 탭의 절전 허용
launcher-command-let-tab-unload-synonyms = 깨워 두기, 절전, 잠자기, 메모리, 언로드, keep awake, keep loaded, sleep, memory, unload
launcher-command-let-tab-unload-description = 메모리를 아끼도록 { -brand-short-name }이 탭을 절전 상태로 전환하게 하기
launcher-command-duplicate = 탭 복제
launcher-command-duplicate-synonyms = 탭 복사, 복제, 탭, copy tab, clone, tab
launcher-command-duplicate-description = 페이지의 사본을 새 탭에서 열기
launcher-command-archive = 이 탭 보관
launcher-command-archive-synonyms = 보관, 치우기, 비활성, 나중에, archive, idle, later
launcher-command-archive-description = 탭을 기록 › 보관된 탭으로 이동
launcher-command-reopen-tab = 닫은 탭 다시 열기
launcher-command-reopen-tab-synonyms = 닫기 취소, 탭 복원, 닫은 탭, undo close, restore tab, closed tab
launcher-command-reopen-tab-description = 마지막으로 닫은 탭 되살리기
launcher-command-mute = 탭 음소거
launcher-command-mute-synonyms = 소리, 오디오, 무음, 조용히, sound, audio, mute
launcher-command-mute-description = 탭에서 나는 소리 끄기
launcher-command-unmute = 탭 음소거 해제
launcher-command-unmute-synonyms = 소리, 오디오, sound, audio, unmute
launcher-command-unmute-description = 탭의 소리 다시 켜기
launcher-command-reader-view = 읽기 모드
launcher-command-reader-view-synonyms = 읽기, 리더, 기사, 글, reader, reading, article
launcher-command-reader-view-description = 사이트의 나머지 부분 없이 글만 표시
launcher-command-split-with = 다음과 분할…
launcher-command-split-with-synonyms = 분할, 분할 화면, 나란히, 타일, 화면, split, split view, side by side, tile
launcher-command-split-with-description = 분할 화면에서 탭을 다른 탭 옆에 표시
launcher-command-close-split = 분할 화면 닫기
launcher-command-close-split-synonyms = 분할 해제, 분리, 분할 끝내기, separate, unsplit, end split
launcher-command-close-split-description = 분할 화면을 낱개 탭으로 분리
launcher-command-swap-panes = 화면 바꾸기
launcher-command-swap-panes-synonyms = 뒤집기, 좌우 바꾸기, 분할, 분할 화면, reverse, flip, split, swap
launcher-command-swap-panes-description = 분할 화면의 두 탭 위치를 서로 바꾸기
launcher-command-toggle-panel = Workspace 패널 표시 또는 숨기기
launcher-command-toggle-panel-synonyms = 사이드바, 패널, workspace 패널, 워크스페이스 패널, 탭, sidebar, panel, tabs
launcher-command-toggle-panel-description = 창 옆쪽의 탭 목록 표시 또는 숨기기
launcher-command-enter-full-screen = 전체 화면 시작
launcher-command-enter-full-screen-synonyms = 전체 화면, 전체화면, 프레젠테이션, fullscreen, presentation
launcher-command-enter-full-screen-description = 창으로 화면 전체 채우기
launcher-command-exit-full-screen = 전체 화면 종료
launcher-command-exit-full-screen-synonyms = 전체 화면, 전체화면, 나가기, 복원, fullscreen, leave, restore
launcher-command-exit-full-screen-description = 화면을 채운 창을 원래 크기로 되돌리기
launcher-command-create-markup = 마크업 시작
launcher-command-create-markup-synonyms = 마크업, 주석, 강조, 강조 표시, 하이라이트, 메모, 노트, 댓글, 할 일, 의견, markup, annotate, mark up, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = 이 페이지의 텍스트를 강조 표시하고 할 일과 댓글 고정
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = 마크업 메모와 함께 링크 복사됨
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = 이 페이지에는 메모나 답글이 너무 많아 공유할 수 없습니다
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name }은 한 페이지에서 메모 { $notes }개와 답글 { $replies }개까지 공유할 수 있습니다.
launcher-command-exit-markup = 마크업 종료
launcher-command-exit-markup-synonyms = 마크업, 주석, 완료, 나가기, markup, annotate, mark up, done, leave
launcher-command-exit-markup-description = 이 페이지의 마크업 끝내기
launcher-command-enter-zero-g = Zero-G 시작
launcher-command-enter-zero-g-synonyms = zero g, zerog, 제로지, 떠 있는 주소 표시줄, 몰입, 방해 없이, 집중, 유리, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = Workspace 패널을 숨기고 주소 표시줄을 페이지 위에 띄우기
launcher-command-exit-zero-g = Zero-G 종료
launcher-command-exit-zero-g-synonyms = zero g, zerog, 제로지, 떠 있는 주소 표시줄, 나가기, 복원, 도구 모음, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = 도구 모음과 Workspace 패널을 Zero-G 이전 상태로 되돌리기
launcher-command-site-privacy = 개인 정보 및 보안
launcher-command-site-privacy-synonyms = 사이트, 추적기, 권한, 방패, 보호 기능, 보호, site, trackers, permissions, shield, protections
launcher-command-site-privacy-description = { -brand-short-name }이 사이트에서 차단하는 항목을 보고 사이트의 보호 기능 변경
launcher-command-site-settings = 사이트 설정
launcher-command-site-settings-synonyms = 권한, 카메라, 마이크, 위치, 알림, 미디어, 자동 재생, 자바스크립트, permissions, camera, microphone, location, notifications, media, autoplay, javascript
launcher-command-site-settings-description = 카메라와 위치처럼 사이트가 사용할 수 있는 항목 선택
launcher-command-style-site = 이 사이트에 Colorshift 적용
launcher-command-style-site-synonyms = colorshift, 컬러시프트, 스타일, 부스트, 색, 색상, 다크 모드, 글꼴, 테마, 모양, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = 사이트의 색과 글꼴 변경
launcher-command-clear-site-data = 사이트 데이터 지우기
launcher-command-clear-site-data-synonyms = 쿠키, 로그아웃, 사이트 기록 삭제, cookies, sign out, forget site
launcher-command-clear-site-data-description = 사이트의 쿠키와 저장된 데이터 삭제
launcher-command-block-javascript = JavaScript 차단
launcher-command-block-javascript-description = 사이트에서 스크립트가 실행되지 않게 하기
launcher-command-allow-javascript = JavaScript 허용
launcher-command-allow-javascript-description = 사이트에서 스크립트가 다시 실행되게 하기
launcher-command-javascript-synonyms = js, 스크립트, 자바스크립트, scripts, javascript
launcher-command-give-back = Workspace 돌려주기
launcher-command-give-back-synonyms = 에이전트, 제어권 돌려주기, agent, return control
launcher-command-give-back-description = 제어권을 가져왔던 에이전트에 Workspace 돌려주기
launcher-command-agent-settings = 에이전트 접근 설정
launcher-command-agent-settings-synonyms = 에이전트, 페어링, agents, mcp, pairing
launcher-command-agent-settings-description = 에이전트 접근을 켜고, AI 앱을 연결하고, 페어링된 에이전트마다 할 수 있는 일 선택
launcher-command-settings-general = 일반 설정
launcher-command-settings-general-description = { -brand-short-name }을 기본 브라우저로 설정하고 홈페이지, 언어, 성능 변경
launcher-command-settings-appearance = 모양 설정
launcher-command-settings-appearance-description = 테마, 창 레이아웃, 주소 표시줄, 확대/축소, 글꼴, 대비 변경
launcher-command-settings-tabs = 탭 설정
launcher-command-settings-tabs-description = 비활성 탭을 보관하는 시점과 탭 전환 방식 변경
launcher-command-settings-links = 링크 설정
launcher-command-settings-links-description = 다른 앱의 링크와 페이지 안의 링크가 열리는 위치 선택
launcher-command-settings-search = 검색 및 런처 설정
launcher-command-settings-search-description = 검색 엔진과 런처가 제안하는 항목 선택
launcher-command-settings-downloads = 다운로드 설정
launcher-command-settings-downloads-description = 파일을 저장할 위치와 파일 종류별로 열 앱 선택
launcher-command-settings-privacy = 개인 정보 및 보호 설정
launcher-command-settings-privacy-description = 광고 및 추적기 차단, 디지털 지문 수집 방지, 보안 연결 변경
launcher-command-settings-history = 기록 및 데이터 설정
launcher-command-settings-history-description = { -brand-short-name }이 기억할 항목을 선택하고 쿠키와 사이트 데이터 지우기
launcher-command-settings-passwords = 비밀번호 설정
launcher-command-settings-passwords-description = 비밀번호 관리자를 선택하고 보안 키 관리
launcher-command-settings-sites = 사이트 설정
launcher-command-settings-sites-description = 사이트마다 사용할 수 있는 항목을 보고 변경
launcher-command-settings-sync = 동기화 및 기기 설정
launcher-command-settings-sync-description = Workspace를 동기화하고 내 기기 보기
launcher-command-settings-keyboard = 키보드 단축키 설정
launcher-command-settings-keyboard-description = { -brand-short-name }의 키보드 단축키를 보고 변경
launcher-command-settings-synonyms = 설정, 환경 설정, 옵션, preferences, options, settings
launcher-command-downloads = 다운로드
launcher-command-downloads-synonyms = 파일, 다운로드한 파일, 받은 파일, files, downloaded
launcher-command-downloads-description = 다운로드한 파일 보기
launcher-command-extensions = 확장 기능
launcher-command-extensions-synonyms = 부가 기능, 애드온, 플러그인, 확장 프로그램, add-ons, addons, plugins, extensions
launcher-command-extensions-description = 확장 기능 추가, 제거, 설정
launcher-command-new-peek = 새 Peek 창
launcher-command-new-peek-synonyms = Peek, 피크, 임시, 일회용, throwaway, temporary
launcher-command-new-peek-description = Workspace에 남기지 않을 페이지를 위한 빈 Peek 열기
launcher-command-private-window = 새 사생활 보호 창
launcher-command-private-window-synonyms = 시크릿, 시크릿 모드, 사생활 보호, 비공개, incognito, private browsing
launcher-command-private-window-description = 창을 닫으면 기록과 쿠키가 남지 않게 탐색
launcher-command-print = 인쇄
launcher-command-print-synonyms = 프린터, 프린트, 출력, printer, print
launcher-command-print-description = 페이지를 프린터로 보내기
launcher-command-save-pdf = PDF로 저장
launcher-command-save-pdf-synonyms = pdf, 내보내기, export
launcher-command-save-pdf-description = 페이지를 PDF로 저장하도록 설정된 인쇄 미리 보기 열기
launcher-command-screenshot = 스크린샷 찍기
launcher-command-screenshot-synonyms = 캡처, 화면 캡처, 스크린샷, capture, screen shot, screenshot
launcher-command-screenshot-description = 페이지 전체나 일부를 이미지로 캡처
launcher-command-translate = 텍스트 번역
launcher-command-translate-synonyms = 언어, 번역, language, translation, translate
launcher-command-translate-description = 입력하거나 붙여넣은 텍스트를 번역하는 탭 열기
launcher-command-clear-history = 기록 지우기
launcher-command-clear-history-synonyms = 기록 삭제, 방문 기록, 캐시, 쿠키, delete history, forget, cache, cookies
launcher-command-clear-history-description = 삭제할 기록, 쿠키, 캐시 선택
launcher-command-restart = { -brand-short-name } 다시 시작
launcher-command-restart-synonyms = 재시작, 재부팅, 다시 실행, restart, reboot, relaunch
launcher-command-restart-description = { -brand-short-name }을 닫았다가 탭과 함께 다시 열기
launcher-command-inspect = 페이지 검사
launcher-command-inspect-synonyms = devtools, 개발자 도구, 검사기, 개발자, developer tools, inspector
launcher-command-inspect-description = 페이지에서 개발자 도구 열기
launcher-command-view-source = 페이지 소스 보기
launcher-command-view-source-synonyms = 소스, 소스 코드, html, source
launcher-command-view-source-description = 페이지의 HTML 표시
launcher-command-color-picker = 색 선택 도구
launcher-command-color-picker-synonyms = 색, 색상, 스포이트, 컬러 피커, color, colour, eyedropper
launcher-command-color-picker-description = 페이지의 어느 곳에서든 색 고르기
launcher-command-history = 기록
launcher-command-history-synonyms = 방문 기록, 방문한 페이지, 지난 페이지, 보관, visited, past pages, archive, history
launcher-command-history-description = 방문한 페이지 검색

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Workspace 선택
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = 탭 선택
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = 탭
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = 현재
launcher-choice-new-workspace = 새 Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = 새 Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = 뒤로
    .title = 뒤로

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = 열기
launcher-hint-search = 검색
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = 새 탭에서 열기
launcher-hint-search-new-tab = 새 탭에서 검색
launcher-hint-switch-tab = 탭으로 전환
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = { $workspace }(으)로 전환
launcher-hint-pin = 핀으로 이동
launcher-hint-favorite = 즐겨찾기로 이동
launcher-hint-run = 실행
launcher-hint-choose = 선택
launcher-hint-move-here = 여기로 이동
launcher-hint-split = 분할
launcher-hint-create = 만들기
# On the answer card, which Enter copies.
launcher-hint-copy = 복사
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = 사용

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = 선택
launcher-foot-open = 열기
launcher-foot-new-tab = 새 탭
launcher-foot-new-peek = 새 Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Workspace를 새 창에서 열기
launcher-foot-split = 분할
launcher-foot-split-with-tab = 이 탭과 분할
launcher-foot-remove = 제거
launcher-foot-runs-anywhere = 어디서든 이 명령 실행
launcher-foot-no-shortcut = 단축키 없음
launcher-foot-opens-list = 목록 열기
launcher-foot-back = 뒤로
launcher-foot-close = 닫기
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = 다른 형식
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = 최근 계산

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = 복사
    .aria-label = 답 복사
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = 복사됨
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = 식을 마저 입력하면 답이 바뀝니다

# The small labels of the answer's other forms.
launcher-answer-form-hex = 16진수
launcher-answer-form-binary = 2진수
launcher-answer-form-fraction = 분수
# The answer rounded to two decimal places.
launcher-answer-form-rounded = 반올림
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = 지수
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = 주
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = 평일

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = 길이
launcher-answer-kind-mass = 무게
launcher-answer-kind-speed = 속도
launcher-answer-kind-angle = 각도
launcher-answer-kind-force = 힘
launcher-answer-kind-temperature = 온도
launcher-answer-kind-timezone = 시간대
launcher-answer-kind-data = 데이터 크기

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
       *[other] 일
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days = { $weeks }주 { $days }일

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, { $agent } 에이전트의 Workspace에 있음
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = 검색, 탭으로 이동 또는 명령 실행

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = 런처
launcher-keys-open = 런처 열기
launcher-keys-new-tab = 새 탭에서 열기
launcher-keys-new-peek = Peek에서 열기
launcher-keys-split = 분할 화면에서 이 탭 옆에 열기

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = 팁: <kbd>{ $key }</kbd> 키를 누르면 검색하거나, 탭을 전환하거나, 명령을 실행할 수 있습니다.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = 런처
launcher-settings-note = 입력할 때 런처에 나열할 항목과 항목별 행 수를 선택하세요. 행을 끌어서 순서를 바꿀 수 있습니다.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = { $section } 행 수
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name }이 입력한 내용을 기본 검색 엔진으로 보냅니다.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = 새 Workspace나 정리된 주소 복사처럼 { -brand-short-name }이 할 수 있는 일입니다.
# The switch under Search suggestions.
launcher-settings-private = 사생활 보호 창에서도 검색 제안 표시
