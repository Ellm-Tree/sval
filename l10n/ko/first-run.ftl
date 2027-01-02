# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = { -brand-short-name }에 오신 것을 환영합니다
first-run-back = 뒤로
first-run-later = 설정 건너뛰기
first-run-quit = { -brand-short-name } 종료
first-run-continue = 계속
first-run-start-browsing = 탐색 시작
first-run-try-again = 다시 시도
first-run-cancel = 취소
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = 설정 진행률
# "Continue" is the label of first-run-continue.
first-run-step-failed = 문제가 발생했습니다. 계속을 클릭해 다시 시도하세요.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = 언어
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = 다운로드 진행률
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name }이 { $language } 언어를 다운로드하지 못했습니다.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = { -brand-short-name }에 오신 것을 환영합니다
first-run-intro-welcome-body = { -brand-short-name }이 어떻게 작동하는지 간단히 살펴보겠습니다.
first-run-intro-workspaces-heading = 탭은 Workspace 안에 있습니다
first-run-intro-workspaces-body = Workspace에는 지금 하는 일에 필요한 탭과 그룹이 담깁니다. 탭 위에 있는 전환기로 Workspace 사이를 오갈 수 있습니다. 분할 화면으로 탭을 나란히 볼 수도 있습니다.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = { $keys } 키를 눌러 런처 열기
first-run-intro-launcher-body = 입력해서 웹을 검색하거나, 어느 Workspace에 있든 열린 탭으로 바로 이동하거나, 명령을 실행하세요. @ 단축어를 쓰면 특정 사이트에서 검색할 수 있습니다.
first-run-intro-data-heading = 내 데이터는 내 것입니다
first-run-intro-data-body = { -brand-short-name }은 기업이 사용자를 추적하는 수단을 차단합니다. 탭은 사용자가 관리하는 저장 공간을 통해 동기화되고, { -brand-short-name }은 개인 데이터를 수집하지 않습니다. 이 기기의 AI 어시스턴트는 사용자가 원할 때만 { -brand-short-name }을 사용할 수 있고, 원하지 않으면 AI를 완전히 꺼 둘 수 있습니다.
first-run-intro-next = 다음
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = 시작하기
first-run-intro-skip = 건너뛰기

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = 새 탭
first-run-scene-work-name = 업무
first-run-scene-work-tab-roadmap = 3분기 로드맵
first-run-scene-work-tab-inbox = 받은편지함
# Two tabs shown side by side.
first-run-scene-work-split-review = 디자인 검토
first-run-scene-work-split-spec = 기획서 초안
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = 출시
first-run-scene-work-group-tab-press = 보도 자료
first-run-scene-work-group-tab-status = 상태 페이지
first-run-scene-home-name = 집
first-run-scene-home-tab-groceries = 장보기
first-run-scene-home-tab-bill = 전기 요금
first-run-scene-home-tab-recipes = 평일 저녁 레시피
first-run-scene-home-group-name = 텃밭
first-run-scene-home-group-tab-seeds = 씨앗 주문
first-run-scene-home-group-tab-tomato = 토마토 키우기
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = 리스본 여행
first-run-scene-trip-tab-flights = 항공권
first-run-scene-trip-tab-apartment = 알파마 숙소
first-run-scene-trip-tab-tram = 28번 트램 시간표
first-run-scene-trip-group-name = 맛집
first-run-scene-trip-group-tab-pasteis = 파스테이스 드 벨렝
first-run-scene-trip-group-tab-market = 타임아웃 마켓

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = 리스본
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = 리스
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = 알파마의 리스본 숙소
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = 28번 트램 · 리스본 트램
first-run-scene-launcher-suggestion-weather = 리스본 5월 날씨
first-run-scene-launcher-suggestion-train = 리스본 포르투 기차
# What the picture types to search a map site.
first-run-scene-launcher-site-query = 알파마

## The first step's question

first-run-question-heading = { -brand-short-name }을 처음 사용하시나요?
first-run-question-new = { -brand-short-name }을 처음 사용합니다
first-run-question-new-detail = 이 기기에 { -brand-short-name }을 설정합니다.
first-run-question-join = 다른 기기에서 { -brand-short-name }을 사용하고 있습니다
first-run-question-join-detail = 내 Workspace를 이 기기로 가져옵니다.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = 다른 기기가 동기화하는 폴더를 선택하세요
first-run-join-folder-body = { -brand-short-name }이 그 폴더에서 Workspace를 찾습니다.
first-run-choose-folder = 폴더 선택…
first-run-connect-smb = SMB 서버에 연결…
first-run-connect-webdav = WebDAV 서버에 연결…
first-run-connect-cloud = { $name }에 연결…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = { $where }에서 동기화를 설정하는 중…
first-run-connecting = { $where }에 연결하는 중…
# Shown above the place of the folder that was chosen.
first-run-connected-to = { $where }에 연결됨
first-run-folder-chosen = 폴더 선택됨
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = 변경
first-run-choose-another = 다른 폴더 선택
first-run-send-report = 보고서 보내기…
first-run-start-new-instead = 새로 시작하기
first-run-start-syncing-here = 여기서 동기화 시작
first-run-folder-empty = 이 폴더로 동기화하는 다른 기기가 없습니다.
first-run-folder-empty-icloud = 이 폴더로 동기화하는 다른 기기가 없습니다. 이 기기에 iCloud Drive를 방금 설정했다면 파일이 아직 다운로드되는 중일 수 있습니다.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = WebDAV 서버에 연결
first-run-nextcloud-heading = Nextcloud에 연결
first-run-smb-heading = SMB 서버에 연결
first-run-smb-host = 서버 주소
# The name of a shared folder on the server.
first-run-smb-share = 공유 폴더
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Shared
first-run-smb-user = 사용자 이름
first-run-smb-password = 비밀번호
first-run-smb-connect = 연결
first-run-smb-choose = { $host }에서 폴더 선택
first-run-smb-not-kept = { -brand-short-name }이 비밀번호를 저장하지 못해서 이 폴더를 사용하지 않았습니다.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = { $name } 폴더 선택
# Goes up to the folder that holds the one shown.
first-run-cloud-up = 뒤로
first-run-cloud-new-folder = 새 폴더…
first-run-cloud-folder-name = 폴더 이름
first-run-cloud-create = 만들기
first-run-cloud-use = 이 폴더 사용
first-run-cloud-loading = 로드 중…
first-run-cloud-creating = “{ $name }” 폴더를 만드는 중…
first-run-cloud-setting-up = { $name } 저장 공간을 설정하는 중…
first-run-cloud-empty = 폴더 없음
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = 아직 폴더가 없습니다. { -brand-short-name }은 Google Drive에서 직접 만든 폴더만 볼 수 있습니다.
first-run-cloud-sign-in-failed = { -brand-short-name }이 { $name }에 로그인하지 못했습니다.
first-run-cloud-not-kept = { -brand-short-name }이 { $name } 로그인을 저장하지 못해서 이 폴더를 사용하지 않았습니다.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = 다른 기기에 표시된 코드를 입력하세요
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = 다른 기기에서 설정 › 동기화 및 기기 › 내 기기로 이동한 다음 기기 추가…를 선택하면 코드가 표시됩니다.
first-run-code-label = 코드
first-run-code-wrong = 코드가 맞지 않습니다. 다른 기기의 코드를 확인하고 다시 입력하세요.
first-run-waiting-for-service = { $service }에서 다른 기기의 데이터가 동기화되기를 기다리는 중…
first-run-waiting = 다른 기기를 기다리는 중…
first-run-waiting-note-service = 몇 분 정도 걸릴 수 있습니다. 다른 기기도 { $folder } 폴더에 저장하고 있어야 합니다.
first-run-waiting-note = 다른 기기도 { $folder } 폴더에 저장하고 있어야 합니다.
first-run-use-backup = 백업에서 복원
first-run-join-backup-heading = 백업 키를 입력하세요
first-run-join-backup-body = 동기화를 설정할 때 { -brand-short-name }이 이 키를 보여 주었습니다. 비밀번호 관리자나 저장해 둔 파일 또는 인쇄물에서 키를 찾아보세요.
first-run-backup-label = 백업 키
first-run-adopting = 탭과 설정을 여는 중…
first-run-joined = 탭과 설정을 가져왔습니다.

## What is wrong with the folder, when joining fails

first-run-problem-gone = 폴더가 더 이상 없습니다. 폴더가 네트워크 드라이브나 USB 드라이브에 있다면 드라이브를 다시 연결하세요.
first-run-problem-denied = { -brand-short-name }에 이 폴더의 파일을 변경할 권한이 없습니다.
first-run-problem-offline = { -brand-short-name }이 폴더를 읽을 수 없습니다. 폴더가 네트워크 드라이브에 있다면 네트워크에 연결되어 있는지 확인하세요.
first-run-problem-too-large = 폴더에 있는 파일이 너무 커서 { -brand-short-name }이 열 수 없습니다.
first-run-problem-bug = { -brand-short-name }이 탭과 설정을 열 수 없습니다. { -brand-short-name }의 문제입니다. 문제를 고칠 수 있도록 보고서를 보내 주세요.

## Importing from another browser

first-run-import-heading = 다른 브라우저에서 내 정보 가져오기
first-run-import-body = 열려 있던 탭은 Workspace로 들어옵니다. 프로필이나 Space는 각각 { -brand-short-name } Workspace가 됩니다. 북마크는 { -brand-short-name }의 즐겨찾기 메뉴로 들어갑니다.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Arc에서 보낸 햇수와 함께 Arc 카드도 가져옵니다. 설정이 끝나면 카드를 볼 수 있습니다.

## The first Workspace

first-run-workspace-heading = 첫 Workspace의 이름을 정하세요
first-run-workspace-body = Workspace에는 지금 하는 일에 필요한 탭과 그룹이 담깁니다.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = 기본 Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = 이모지

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = 검색 엔진 선택
first-run-search-join-body = 다른 기기에서 { $engine } 검색 엔진을 사용하고 있어서, { -brand-short-name }이 이 기기에서도 같은 검색 엔진을 기본값으로 정했습니다.
first-run-search-detail-ddg = 사용자를 추적하지 않습니다. 광고는 검색어에만 맞춰 표시됩니다.
first-run-search-detail-startpage = Google의 검색 결과를 Google의 추적 없이 보여 줍니다.
first-run-search-detail-brave = Brave의 자체 검색 결과입니다. 사용자 프로필을 만들지 않습니다.
first-run-search-detail-kagi = 유료이며 광고가 없습니다. 사이트 순위를 직접 올리거나 내릴 수 있습니다.
first-run-search-detail-google = 검색 결과가 가장 많습니다. 광고를 표시하려고 사용자를 추적합니다.
first-run-search-detail-bing = Microsoft의 검색입니다. 광고를 표시하려고 사용자를 추적합니다.
first-run-search-detail-ecosia = 수익으로 나무를 심습니다.
first-run-search-detail-qwant = 유럽에 기반을 두고 있습니다. 검색 기록을 보관하지 않습니다.
first-run-search-detail-perplexity = 출처 링크가 달린 AI 답변을 보여 줍니다.
first-run-search-detail-wikipedia = Wikipedia만 검색합니다.
first-run-search-kagi = Kagi는 계정이 필요합니다.
first-run-search-kagi-sign-in = Kagi에 로그인
first-run-search-kagi-open = 새 창이 열렸습니다. 그 창에서 Kagi에 로그인하세요.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = 다시 열기
first-run-search-kagi-signed-in = Kagi에 로그인했습니다.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Kagi에 로그인하거나 가입하세요. 완료하면 이 창은 자동으로 닫힙니다.

## How much to block

first-run-privacy-heading = { -brand-short-name }이 얼마나 차단할까요?
first-run-privacy-off = 차단 안 함
first-run-privacy-off-detail = 사이트가 요청하는 광고와 추적기를 모두 로드합니다.
first-run-privacy-balanced = 균형 차단
first-run-privacy-balanced-detail = 광고와 추적기를 차단합니다. 대부분의 사이트가 평소대로 작동합니다.
first-run-privacy-strict = 엄격 차단
first-run-privacy-strict-detail = 쿠키 팝업, 소셜 미디어 버튼, 링크에 든 추적기도 차단합니다. 일부 사이트가 제대로 작동하지 않을 수 있습니다.
first-run-privacy-always-on = 무엇을 선택하든 { -brand-short-name }은 사기 사이트와 악성 소프트웨어 사이트에 대해 계속 경고합니다.

## The password manager

first-run-password-manager-heading = 어떤 비밀번호 관리자를 사용하시나요?
first-run-password-manager-body = { -brand-short-name }은 비밀번호를 보관하지 않습니다. 사용하는 비밀번호 관리자를 선택하면 { -brand-short-name }이 그 확장 기능을 설치합니다.
# The last choice, after the password managers' names.
first-run-password-manager-none = 해당 없음
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = 비밀번호 확장 기능을 설치하지 않습니다. 나중에 설정 › 비밀번호 › 비밀번호 관리자에서 선택할 수 있습니다.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = 몇 가지만 더
first-run-more-body = 이 선택은 나중에 설정에서 바꿀 수 있습니다.
first-run-more-on = 켜기
first-run-more-off = 끄기
first-run-more-panel-side-title = Workspace 패널
first-run-more-panel-side-text = Workspace 패널을 창의 어느 쪽에 둘지 선택하세요.
first-run-more-panel-side-left = 왼쪽
first-run-more-panel-side-right = 오른쪽
first-run-more-toolbar-title = 주소 표시줄
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = 주소 표시줄을 둘 위치를 선택하세요. Zero-G는 주소 표시줄을 페이지 위에 띄우고 Workspace 패널을 숨깁니다.
# The address bar goes above the page.
first-run-more-toolbar-above = 위쪽
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = 패널
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI 어시스턴트
first-run-more-agents-text = 이 기기의 AI 어시스턴트가 { -brand-short-name }을 사용하도록 허용합니다. 어시스턴트마다 먼저 사용자의 승인을 받습니다.
# A checkbox under the AI assistants setting.
first-run-more-tools = 웹 사이트가 AI 어시스턴트에 도구를 제공하도록 허용
first-run-more-tools-detail = 웹 사이트는 상점 검색이나 제품 비교 같은 도구를 에이전트에 제공할 수 있습니다. 웹 사이트마다 먼저 사용자의 승인을 받습니다.
first-run-more-default-browser-title = 기본 브라우저
first-run-more-default-browser-text = { -brand-short-name }을 기본 웹 브라우저로 설정합니다.
first-run-more-default-browser-yes = 예
first-run-more-default-browser-no = 아니요
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Workspace를 다른 기기와 직접 동기화합니다. 같은 네트워크나 Tailscale 같은 사설 네트워크에서는 변경 내용이 몇 초 안에 도착합니다.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = { $title } 님, 환영합니다.
first-run-welcome-card = { -brand-short-name }에 오신 것을 환영합니다! 이 카드는 { -brand-short-name }과 함께하게 된 것을 기념하는 { -brand-short-name } 카드입니다. { -brand-short-name } 카드가 마음에 드셨으면 좋겠습니다. 의견이 있다면 꼭 알려 주세요.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = { -brand-short-name }에 오신 것을 환영합니다! 이 카드는 { -brand-short-name }과 함께하게 된 것을 기념하는 { -brand-short-name } 카드입니다. Arc를 사용하셨기에 Arc 카드의 내용을 그대로 옮겨 왔습니다. { -brand-short-name } 카드가 마음에 드셨으면 좋겠습니다. 의견이 있다면 꼭 알려 주세요.
first-run-welcome-sync-new = 지금은 탭이 이 기기에만 저장되어 있습니다.
first-run-welcome-sync-join = Workspace가 선택한 폴더를 통해 다른 기기와 동기화됩니다.
first-run-welcome-sync-here = Workspace가 선택한 폴더를 통해 동기화됩니다.
first-run-welcome-set-up-sync = 동기화 설정
first-run-welcome-importing = { -brand-short-name }이 { $browser }에서 정보를 가져오고 있습니다.
first-run-welcome-imported = { -brand-short-name }이 { $browsers }에서 정보를 가져왔습니다.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = 기기들이 함께 쓸 폴더 선택

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } 카드
first-run-card-saved = 다운로드 폴더에 { $file } 파일로 저장했습니다.
first-run-card-save-failed = 이미지를 저장하지 못했습니다.
# The dialog's title.
first-run-card-dialog-title = 내 { -brand-short-name } 카드
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Arc 사용 시작
first-run-card-fact-sval = { -brand-short-name } 사용 시작
first-run-card-fact-next = 다음 별
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = 열린 탭
first-run-card-stat-favorites = 즐겨찾기
first-run-card-stat-pins = 핀
first-run-card-stat-devices = 동기화한 기기
first-run-card-stat-rules = 내 필터의 규칙
first-run-card-stat-blocked = 이 기기에서 차단한 추적기 및 광고
# The button that saves the card's picture.
first-run-card-save = 이미지 저장
first-run-card-done = 완료

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } 서버가 입력한 사용자 이름과 비밀번호를 받아들이지 않았습니다.
first-run-remote-cloud-sign-in = { $name } 서비스가 { -brand-short-name }의 로그인을 받아들이지 않았습니다.
first-run-remote-smb-denied-folder = { $host } 서버가 사용자 이름과 비밀번호는 받아들였지만, 이 계정에는 선택한 폴더에 접근할 권한이 없습니다.
first-run-remote-smb-denied-share = { $host } 서버가 사용자 이름과 비밀번호는 받아들였지만, 이 계정에는 입력한 공유 폴더에 접근할 권한이 없습니다.
first-run-remote-cloud-denied = { $name } 계정에서 { -brand-short-name }이 선택한 폴더를 여는 것을 허용하지 않습니다.
first-run-remote-smb-gone-folder = { -brand-short-name }이 { $host }에서 선택한 폴더를 찾을 수 없습니다.
first-run-remote-smb-gone-share = { -brand-short-name }이 { $host }에서 입력한 공유 폴더를 찾을 수 없습니다.
first-run-remote-cloud-gone-folder = { -brand-short-name }이 { $name }에서 선택한 폴더를 찾을 수 없습니다.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name }이 { $name }에서 저장 공간을 찾을 수 없습니다. 브라우저 탭에서 { $name } 사이트를 열어 저장 공간을 설정한 후 다시 시도하세요.
first-run-remote-cloud-refused = { $name } 서비스가 오류를 보내서 { -brand-short-name }이 { $name } 저장 공간을 열지 못했습니다: { $code }.
first-run-remote-cloud-unreadable = { $name } 서비스가 보낸 응답을 읽을 수 없어서 { -brand-short-name }이 { $name } 저장 공간을 열지 못했습니다.
first-run-remote-cloud-setting-up = { $name } 서비스가 아직 저장 공간을 설정하고 있습니다. 몇 분 후에 다시 시도하세요.
first-run-remote-smb-unreachable = { -brand-short-name }이 { $host }에 연결할 수 없습니다. 서버 주소를 확인하고, 이 기기가 서버와 같은 네트워크에 있는지 확인하세요.
first-run-remote-cloud-unreachable = { -brand-short-name }이 { $name }에 연결할 수 없습니다. 인터넷 연결을 확인하세요.
first-run-remote-webdav-sign-in = { $host } 서버가 입력한 사용자 이름과 비밀번호를 받아들이지 않았습니다.
first-run-remote-webdav-denied = { $name }에서 { -brand-short-name }이 폴더를 여는 것을 허용하지 않습니다.
first-run-remote-webdav-gone = { -brand-short-name }이 { $host }에서 WebDAV 폴더를 찾을 수 없습니다. 서버 주소를 확인하세요.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name }이 { $name }에서 “{ $folder }” 폴더를 찾을 수 없습니다.
first-run-remote-webdav-not-webdav = { $host } 서버는 입력한 주소에서 WebDAV를 제공하지 않습니다. 서버 주소를 확인하세요.
first-run-remote-webdav-certificate = 이 기기는 { $host } 서버가 사용하는 인증서를 신뢰하지 않습니다.
first-run-remote-webdav-refused = { $name }에서 오류를 보내서 { -brand-short-name }이 폴더를 열지 못했습니다: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name }이 HTTPS로 { $host }에 연결할 수 없습니다. 서버 주소와 네트워크 연결을 확인하세요.
first-run-remote-nextcloud-gone = { -brand-short-name }이 { $name }에서 파일을 찾을 수 없습니다.
first-run-remote-nextcloud-not-webdav = { -brand-short-name }이 Nextcloud의 폴더를 열지 못했습니다.
first-run-remote-nextcloud-missing = { -brand-short-name }이 { $host }에서 Nextcloud를 찾을 수 없습니다. 서버 주소를 확인하세요.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name }이 Nextcloud에 로그인하지 못했습니다.
first-run-remote-make-refused = { $name }에서 오류를 보내서 { -brand-short-name }이 폴더를 만들지 못했습니다: { $code }.
first-run-remote-make-not-made = { $name }에서 그 이름으로 폴더를 만들지 못했습니다. 다른 이름으로 시도해 보세요.
first-run-remote-make-denied = { $name }에서 { -brand-short-name }이 폴더를 만드는 것을 허용하지 않습니다.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = macOS가 { -brand-short-name }이 “{ $label }” 항목을 사용해도 되는지 물으면 항상 허용을 선택하세요.
