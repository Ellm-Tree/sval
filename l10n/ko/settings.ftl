# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = 설정
# The name of the list of categories, said by a screen reader.
settings-page-nav = 설정
# The search field's name and the words in it while it is empty.
settings-page-search = 설정에서 찾기
# The name of the button that opens the user's Sval Card.
settings-page-card = 내 { -brand-short-name } 카드
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = 일치하는 설정 없음
settings-page-no-results-body = 철자를 확인하거나 다른 단어로 검색해 보세요.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = 고급

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = 취소
# Adds the item typed into a row that adds to a list.
settings-ui-add = 추가
# Beside a line that says what just changed.
settings-ui-undo = 실행 취소
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $total }개 중 { $shown }개
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = { $category }(으)로 돌아가기

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = 일반
settings-pane-appearance = 모양
settings-pane-tabs = 탭
settings-pane-links = 링크
settings-pane-search = 검색 및 런처
settings-pane-downloads = 다운로드
settings-pane-privacy = 개인 정보 및 보호
settings-pane-browsing-data = 기록 및 데이터
settings-pane-passwords = 비밀번호
settings-pane-sites = 사이트
settings-pane-extensions = 확장 기능
settings-pane-agents = 에이전트
settings-pane-devices = 동기화 및 기기
settings-pane-keyboard = 키보드 단축키
settings-pane-about = { -brand-short-name } 정보
# A page that opens from History and data.
settings-pane-history = 기록

## Headings over a group of a category's sections

settings-heading-accessibility = 접근성
settings-heading-blocking = 차단 및 추적
settings-heading-connections = 연결
settings-heading-warnings = 경고

## General: Default browser

settings-default-is = { -brand-short-name }이 기본 브라우저입니다.
settings-default-is-not = { -brand-short-name }이 기본 브라우저가 아닙니다.
settings-default-keywords = 기본 브라우저 확인 default browser check
settings-default-check-label = { -brand-short-name }을 시작할 때 확인
settings-default-check-description = 다른 브라우저가 기본 브라우저가 되었으면 { -brand-short-name }이 다시 바꿀지 묻습니다.

## General: New tabs

settings-new-tabs-label = 새 탭
settings-new-tabs-description = 탭이 없는 Workspace도 새 탭으로 시작합니다.
settings-new-tabs-keywords = 홈 페이지 홈페이지 시작 페이지 새 탭 새 창 빈 페이지 주소 home page homepage new tab new window blank address
settings-new-tabs-open-with = 새 탭에 표시할 페이지
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } 홈
settings-new-tabs-blank = 빈 페이지
settings-new-tabs-custom = 직접 고른 페이지
settings-new-tabs-address = 페이지 주소
settings-new-tabs-favorites = { -brand-short-name } 홈에 핀 표시

## General: Confirmations

settings-confirmations-label = 확인
settings-confirmations-keywords = 종료 경고 확인 묻기 탭 quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = { $key } 키로 종료하기 전에 묻기
settings-confirmations-many-tabs = 한꺼번에 많은 탭을 열기 전에 묻기

## General: Sval's language, Website language and Spelling

settings-language-label = { -brand-short-name }의 언어
settings-language-description = { -brand-short-name }의 메뉴, 메시지, 알림에 쓰이는 언어입니다.
settings-language-preferred = 언어
settings-language-keywords = 언어 로캘 번역 한국어 language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name }이 { $language } 언어를 다운로드하는 중입니다 ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name }이 { $language } 언어를 다운로드하지 못했습니다.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name }이 다른 언어 목록을 로드하지 못했습니다.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = 다시 시도
settings-website-language-label = 웹 사이트 언어
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = 여러 언어로 제공되는 웹 사이트는 이 목록의 첫 번째 언어를 사용합니다. 웹 사이트가 나머지 언어도 쓸 수 있게 하려면 개인 정보 및 보호 › 디지털 지문 수집에서 사이트에 내 언어를 모두 알리기를 켜세요.
settings-website-language-keywords = 언어 로캘 웹 사이트 웹사이트 페이지 language locale websites pages
settings-website-language-order = 언어 (우선순위순)
settings-website-language-add = 언어 추가
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = 언어 추가
settings-website-language-add-placeholder = 언어 검색
settings-website-language-add-none = 일치하는 언어가 없습니다.
settings-spelling-label = 맞춤법
settings-spelling-keywords = 맞춤법 검사 철자 사전 spell check dictionary dictionaries
settings-spelling-installed = 설치된 사전
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = { -brand-short-name }에 포함됨
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = { $name } 제거
settings-spelling-more = 사전 더 받기

## General: Media

settings-media-pip-label = 동영상에 화면 속 화면 버튼 표시
settings-media-pip-description = 화면 속 화면은 다른 창 위에 항상 떠 있는 작은 창에서 동영상을 재생합니다.
settings-media-pip-switching = 탭을 전환하면 재생 중인 동영상을 화면 속 화면으로 옮기기
settings-media-drm-label = 복사 방지된 동영상 (DRM) 재생
settings-media-drm-description = Netflix 같은 스트리밍 서비스는 동영상을 재생하는 데 DRM이 필요합니다. DRM을 켜면 { -brand-short-name }이 Google의 Widevine 소프트웨어를 다운로드합니다.
settings-media-keys-label = 미디어 키로 재생 제어
settings-media-keys-description = 키보드나 헤드셋의 재생, 일시 정지, 건너뛰기 키가 다른 앱을 쓰는 동안에도 { -brand-short-name }에서 작동합니다.

## Appearance: Theme

settings-theme-label = 테마
settings-theme-description = { -brand-short-name }과 어두운 버전이 있는 웹 사이트를 밝게 표시할지 어둡게 표시할지 선택하세요.
settings-theme-follow-system = 시스템 설정 따르기
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Omarchy의 테마 색 사용
settings-theme-omarchy-description = { -brand-short-name }의 창이 Omarchy 테마의 배경에서 시작해 각 Workspace의 색으로 자연스럽게 이어집니다.
settings-theme-transparency-label = Workspace 투명도 표시
settings-theme-transparency-description = 이 설정을 끄면 이 기기에서 { -brand-short-name }의 창, 메뉴, 대화 상자가 불투명해져서 { -brand-short-name }이 그래픽 칩을 덜 사용합니다.
settings-theme-manage = 테마 관리

## Appearance: Accessibility

settings-text-size-label = 텍스트 크기
settings-text-size-description = { -brand-short-name }의 창, 메뉴, 대화 상자에 표시되는 텍스트의 크기를 선택하세요. 웹 사이트의 크기는 바뀌지 않습니다.
settings-text-size-keywords = 크게 더 크게 글꼴 글자 크기 접근성 bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = 확대/축소
settings-zoom-description = 웹 사이트가 이 크기로 열립니다.
settings-zoom-default = 기본 확대/축소
settings-fonts-label = 글꼴
settings-fonts-description = 웹 사이트가 글꼴을 직접 정하지 않으면 이 글꼴과 크기를 사용합니다.
settings-fonts-font = 글꼴
settings-fonts-size = 크기
settings-fonts-more = 글꼴 설정 더 보기
settings-colors-label = 색 및 링크
settings-colors-description = 대비를 일정하게 유지하도록 { -brand-short-name }이 모든 웹 사이트를 직접 고른 색으로 표시할 수 있습니다.
settings-colors-replace = 웹 사이트의 색을 내 색으로 바꾸기
settings-colors-replace-auto = 시스템이 대비 증가를 요청할 때만
settings-colors-replace-never = 안 함
settings-colors-replace-always = 항상
settings-colors-choose = 색 선택…
settings-scrolling-label = 스크롤
settings-scrolling-keywords = 부드러운 스크롤 자동 스크롤 smooth scrolling autoscroll
settings-scrolling-autoscroll-label = 자동 스크롤 사용
settings-scrolling-autoscroll-description = 페이지에서 마우스 가운데 버튼을 클릭한 다음 포인터를 움직이면 스크롤됩니다.
settings-keyboard-nav-label = 웹 페이지에서의 키보드
settings-keyboard-nav-keywords = 탭 키 포커스 커서 키 캐럿 입력하면 바로 찾기 tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = 텍스트 커서로 페이지 탐색
settings-keyboard-nav-caret-description = 문서에서처럼 화살표 키로 페이지의 텍스트 사이에서 커서를 움직입니다.
settings-keyboard-nav-find-typing = 입력을 시작하면 바로 페이지에서 텍스트 찾기

## Search and Launcher

settings-search-before-label = 입력하기 전
settings-search-before-description = 입력하기 전에 런처가 최근 탭과 함께 나열할 항목을 선택하세요.
settings-search-before-keywords = 주소 표시줄 런처 비어 있음 자주 방문한 사이트 최근 address bar launcher empty frequent sites recent
settings-search-before-frequent = 자주 방문한 사이트
settings-search-before-recent = 최근 검색
settings-search-engines-label = 검색 엔진
settings-search-engines-description = 다른 검색 엔진으로 검색하려면 런처에 검색 엔진의 키워드를 입력한 다음 검색어를 입력하세요.
settings-search-engines-keywords = 기본 검색 엔진 단축어 키워드 default search engine shortcuts keywords
settings-search-engines-default = 기본 검색 엔진

## Downloads

settings-downloads-folder-label = 다운로드 저장
settings-downloads-folder-description = { -brand-short-name }이 다운로드한 파일을 이 폴더에 저장합니다.
settings-downloads-always-ask = 파일마다 저장할 위치 묻기
settings-file-types-label = 파일 및 앱
settings-file-types-description = 파일 종류별로, 그리고 이메일 링크처럼 다른 앱을 여는 링크에 대해 { -brand-short-name }이 할 일을 선택하세요.
settings-file-types-other = 그 밖의 모든 파일 종류
settings-file-types-other-save = 파일 저장
settings-file-types-other-ask = 파일을 열지 저장할지 묻기

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = 보안 연결
settings-https-description = 보안 연결은 같은 네트워크의 다른 사람이 페이지를 읽거나 바꾸지 못하게 합니다. 보안 연결 없이 사이트를 로드하기 전에 묻는 기능을 HTTPS 전용 모드라고 합니다.
settings-https-ask = 보안 연결이 없는 사이트를 로드하기 전에 묻기
settings-https-ask-every-window = 모든 창에서
settings-https-ask-private = 사생활 보호 창에서만
settings-https-ask-never = 안 함
settings-https-ask-never-description = { -brand-short-name }은 일부 사이트에 여전히 보안 연결을 사용합니다.
settings-https-exceptions = 보안 연결 없이 로드하도록 허용된 사이트
settings-dangerous-label = 위험한 사이트 및 다운로드
settings-dangerous-description = { -brand-short-name }이 사이트와 다운로드를 알려진 사기 및 유해 소프트웨어 목록과 대조합니다.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = 이 중 하나라도 끄면 사기, 유해한 사이트, 위험한 다운로드로부터 덜 보호됩니다.
settings-dangerous-sites = 위험한 사이트와 가짜 사이트 차단
settings-dangerous-downloads = 위험한 다운로드 차단
settings-dangerous-uncommon = 원치 않는 소프트웨어와 흔하지 않은 소프트웨어 경고

## History and data: History

settings-history-label = 기록
settings-history-description = { -brand-short-name }을 닫은 뒤에도 기억할 항목을 선택하세요.
settings-history-remember = 기록 기억
settings-history-custom = 선택한 항목만 기억
settings-history-never = 기록 기억 안 함
settings-history-never-description = { -brand-short-name }이 방문한 페이지, 다운로드, 검색 상자와 양식에 입력한 내용을 더 이상 저장하지 않습니다. 이미 저장된 기록은 지울 때까지 남습니다.
settings-history-choices-label = { -brand-short-name }이 기억하는 항목
settings-history-choices-description = { -brand-short-name }이 방문, 다운로드, 검색, 양식 기록을 저장할지 선택하세요.

## Privacy and protection: Advanced

settings-certificates-label = 인증서
settings-certificates-description = 인증서는 보안 연결이 진짜 웹 사이트에 닿았음을 증명합니다.
settings-certificates-third-party-label = 이 기기에 설치된 루트 인증서 신뢰
settings-certificates-third-party-description = 보안 소프트웨어와 회사에서는 보안 연결을 검사하려고 자체 인증서를 설치합니다.
settings-proxy-label = 프록시
settings-proxy-description = 프록시는 회사에서 운영하는 것처럼 { -brand-short-name }과 인터넷 사이에 놓이는 서버입니다.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = 업데이트 설치
settings-help-label = 도움말
settings-help-docs = { -brand-short-name } 문서
settings-help-privacy = 개인정보처리방침
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = Reddit의 r/Sval
settings-help-bluesky = Bluesky의 { -brand-short-name }
settings-import-export-label = 가져오기 및 내보내기
settings-import-export-description = 다른 브라우저에서 탭, 즐겨찾기, 기록을 가져오거나 다른 브라우저로 가져갑니다.

## General: Battery and performance

settings-battery-label = 배터리 및 성능
settings-battery-keywords = 배터리 절약 절전 전원 에너지 충전 성능 하드웨어 가속 battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = 배터리 절약 모드 켜기
settings-battery-saver-description = 배터리 절약 모드는 배터리를 더 오래 쓰게 해 줍니다. 배터리 절약 모드가 켜져 있는 동안 { -brand-short-name }은 주사율이 높은 화면에서 프레임을 덜 그리고, 백그라운드 탭의 속도를 늦추고, Workspace를 떠난 지 30분이 지나면 절전 상태로 전환합니다.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = 이 기기가 배터리로 작동할 때
settings-battery-saver-always = 항상
settings-battery-saver-never = 안 함
settings-battery-acceleration-label = 하드웨어 가속 사용
settings-battery-acceleration-description = { -brand-short-name }이 이 기기의 그래픽 칩으로 페이지와 동영상을 그립니다. 페이지가 이상하게 보이거나 동영상이 끊기면 하드웨어 가속을 끄고 { -brand-short-name }을 다시 시작하세요.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = 배터리 절약 모드가 켜져 있습니다
settings-battery-notice-body = { -brand-short-name }이 주사율이 높은 화면에서 프레임을 덜 그리고, 백그라운드 탭의 속도를 늦추고, Workspace를 떠난 지 30분이 지나면 절전 상태로 전환합니다.
settings-battery-notice-settings = 배터리 절약 모드 설정
settings-battery-notice-off = 지금은 끄기

## Appearance: Workspace panel

settings-panel-label = Workspace 패널
settings-panel-description = Workspace 패널은 탭과 그룹이 있는 곳입니다.
settings-panel-keywords = 패널 옆 왼쪽 오른쪽 가장자리 핀 행 줄 panel side left right edge pins rows lines
settings-panel-side-label = 창에서의 위치
settings-panel-side-left = 왼쪽
settings-panel-side-right = 오른쪽
settings-panel-side-failed = Workspace 패널을 옮기지 못했습니다.
settings-panel-reveal-label = 숨겨진 Workspace 패널을 창 가장자리에서 표시
settings-panel-reveal-description = 포인터를 창 가장자리에 대고 있으면 Workspace 패널이 다시 나타납니다.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Workspace 패널이 숨겨져 있는 동안 마우스로 도구 모음을 쓸 때도 포인터를 가장자리에 대고 있으면 됩니다.
settings-panel-pins-rows = 표시할 핀 줄 수

## Appearance: Workspace switcher

settings-switcher-label = Workspace 전환기
settings-switcher-description = 전환기는 Workspace 패널 맨 위에 있으며, 한 Workspace에서 다른 Workspace로 이동하게 해 줍니다.
settings-switcher-keywords = 전환기 줄 스트립 메뉴 이름 스크롤 워크스페이스 switcher strip menu names scroll workspaces
settings-switcher-show-as = Workspace 표시 방식
settings-switcher-menu = 메뉴
settings-switcher-menu-description = 지금 있는 Workspace의 이름을 보여 주고 Workspace 목록을 여는 버튼입니다.
settings-switcher-strip = 한 줄
settings-switcher-strip-description = 모든 Workspace를 한 줄로 늘어놓습니다.
settings-switcher-names-label = Workspace 줄의 Workspace 이름
settings-switcher-names-all = 모든 Workspace
settings-switcher-names-current = 현재 Workspace만
settings-switcher-names-none = 없음
settings-switcher-names-none-description = Workspace의 아이콘을 가리키면 Workspace의 이름이 보입니다.
settings-switcher-name-place-label = Workspace 이름의 위치
settings-switcher-name-place-below = 아이콘 아래
settings-switcher-name-place-beside = 아이콘 옆
settings-switcher-wheel-label = 마우스나 트랙패드로 Workspace 줄 위에서 스크롤할 때
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Workspace 줄을 밀기
settings-switcher-wheel-switch = Workspace 전환

## Appearance: Address bar and toolbar

settings-toolbar-label = 주소 표시줄 및 도구 모음
settings-toolbar-keywords = 주소 도구 모음 제로지 떠 있는 전체 화면 address toolbar zero-g floating full screen
settings-toolbar-place-label = 주소 표시줄과 도구 모음의 위치
settings-toolbar-place-above = 창 위쪽
settings-toolbar-place-above-description = 주소 표시줄과 도구 모음 버튼이 창 위쪽에 가로로 한 줄로 놓입니다.
settings-toolbar-place-panel = Workspace 패널 안
settings-toolbar-place-panel-description = 주소 표시줄과 도구 모음 버튼이 Workspace 패널 맨 위에 놓이고, 페이지가 창의 높이 전체를 차지합니다.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Workspace 패널이 숨겨지고, 주소 표시줄과 사이트 제어가 페이지 위쪽의 유리 같은 막대에 떠 있습니다.
settings-toolbar-fullscreen-autohide = 전체 화면에서 도구 모음 숨기기

## Appearance: Addresses in the address bar

settings-address-display-label = 주소 표시줄의 주소
settings-address-display-keywords = 주소 도메인 경로 전체 검색어 address url domain path full search terms
settings-address-display-how-much = 페이지 주소를 얼마나 표시할지
settings-address-display-domain = 사이트 이름
settings-address-display-path = 사이트 및 경로
settings-address-display-full = 전체 주소
settings-address-display-search-terms = 검색 결과 페이지에서는 주소 대신 검색어 표시

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = 주소 표시줄 버튼
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = 모든 사이트에서 주소 표시줄에 둘 버튼을 선택하세요. 사이트 설정 메뉴에서 버튼을 고정할 수도 있습니다.
settings-address-pins-keywords = 고정 도구 모음 버튼 자바스크립트 스닙 제거 마크업 컬러시프트 정리된 주소 pin toolbar buttons javascript snip remove markup colorshift clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = 지금 보는 사이트의 JavaScript를 켜거나 끈 다음 탭을 새로 고칩니다.
settings-address-pin-remove = 이 사이트에서 제거
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = 내 필터의 규칙으로, 방문할 때마다 사이트의 일부를 제거합니다.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = 새로 고칠 때까지 열린 페이지의 일부를 없앱니다.
settings-address-pin-markup = 마크업
settings-address-pin-markup-description = 페이지에 할 일, 댓글, 강조 표시를 추가하고 공유합니다.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = 지금 보는 사이트가 나에게 보이는 모습을 바꿉니다.
settings-address-pin-clean-address = 정리된 주소 복사
settings-address-pin-clean-address-description = 사이트가 링크에 덧붙이는 추적 코드를 뺀 페이지 주소를 복사합니다.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = macOS의 투명도 줄이기 설정이 켜져 있습니다.
settings-transparency-system-windows = Windows의 투명 효과 설정이 꺼져 있습니다.
settings-transparency-system-linux = 데스크톱의 고대비 설정이 켜져 있습니다.
settings-transparency-unsupported-windows = 투명도를 쓰려면 Windows 11 버전 22H2 이상이 필요합니다.
settings-transparency-unsupported-linux = 이 Linux 데스크톱에서는 투명도가 작동하지 않습니다.
# settings-theme-transparency-label is off.
settings-transparency-off = 이 기기에서 투명도가 꺼져 있습니다.

## Tabs: Idle tabs

settings-archive-label = 비활성 탭
# "Archived Tabs" is a part of the History window.
settings-archive-description = 어느 기기에서도 사용하지 않은 탭은 Workspace에서 빠집니다. 이런 탭은 기록의 보관된 탭에서 찾을 수 있습니다.
settings-archive-keywords = 보관 비활성 탭 자동 닫기 사용하지 않은 그룹 분할 화면 안 함 archive idle tabs auto close unused groups splits never
settings-archive-tabs = Workspace의 비활성 탭 보관
# A menu of the four times below follows this label.
settings-archive-tabs-after = 탭을 비활성으로 보는 기준
settings-archive-tabs-after-12h = 12시간
settings-archive-tabs-after-24h = 24시간
settings-archive-tabs-after-7d = 7일
settings-archive-tabs-after-30d = 30일
settings-archive-groups-label = 그룹과 분할 화면의 탭도 보관
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = 보관 안 함으로 설정한 탭은 Workspace에 그대로 남습니다.
# A menu of numbers of days follows this label.
settings-archive-keep = 보관된 탭 유지 기간
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
       *[other] { $days }일
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = 비활성 Peek 보관
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek을 비활성으로 보는 기준
settings-archive-peeks-after-hour = 1시간
settings-archive-peeks-after-six-hours = 6시간
settings-archive-peeks-after-day = 1일
settings-archive-peeks-after-week = 1주

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = 새틀라이트 피드 위성 피드 읽음 숨기기 게시물 satellite feeds rss atom read hide posts
settings-feeds-hide-read = 읽은 RSS 게시물 숨기기

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = 탭 및 Workspace 전환
settings-tab-switching-keywords = 탭 미리 보기 가리키기 최근 스와이프 쓸어 넘기기 워크스페이스 tab preview hover ctrl tab recent swipe workspaces
settings-tab-switching-preview-label = 탭을 가리키면 미리 보기 표시
settings-tab-switching-preview-description = 키보드로 탭에 이동할 때도 미리 보기가 표시됩니다.
settings-tab-switching-recent-label = { $keys } 키로 최근에 사용한 탭으로 전환
settings-tab-switching-recent-description = 첫 번째 키를 계속 누른 채 Tab을 다시 누르면 더 이전 탭으로 갑니다. 이 설정을 끄면 { $keys } 키는 Workspace의 다음 탭으로 이동합니다.
settings-tab-switching-swipe-label = Workspace 패널 위에서 옆으로 쓸어 넘겨 Workspace 전환
settings-tab-switching-swipe-description = 두 손가락으로 왼쪽이나 오른쪽으로 쓸어 넘기거나 마우스로 옆으로 스크롤하면, 한 번에 Workspace 하나씩 창이 넘어갑니다. 마우스의 기본 휠을 쓰려면 Shift를 누른 채 스크롤하세요.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = 명령
settings-keyboard-column-shortcut = 단축키
settings-keyboard-column-actions = 작업
# The buttons beside a shortcut.
settings-keyboard-change = 변경
settings-keyboard-cancel = 취소
settings-keyboard-clear = 지우기
settings-keyboard-reset = 재설정
# In a shortcut's place for a command that has none.
settings-keyboard-none = 없음
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = 꺼짐
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = { $command } 명령의 새 단축키
settings-keyboard-new-shortcut-placeholder = 새 키를 누르세요
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = { $command } 명령의 새 클릭
settings-keyboard-new-click-placeholder = 키를 누른 채 여기를 클릭하세요
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = 단축키로 쓸 수 없는 키

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = 가운데 클릭은 새 탭을 엽니다
settings-keyboard-click-menu = { $click }은(는) 컨텍스트 메뉴를 엽니다
settings-keyboard-click-tab = { $click }은(는) 새 탭을 엽니다
settings-keyboard-click-peek = { $click }은(는) Peek을 엽니다
settings-keyboard-click-other = { $click }(으)로는 Quick Peek을 열 수 없습니다

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = { $shortcut } 단축키를 { $command } 명령으로 옮기시겠습니까?
settings-keyboard-conflict-body = { $shortcut } 단축키는 { $other } 명령의 단축키이며, 옮기면 그 명령에는 단축키가 없어집니다.
settings-keyboard-conflict-ok = 단축키 옮기기

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = 모든 단축키를 재설정하시겠습니까?
settings-keyboard-reset-all-body = 변경한 모든 단축키가 { -brand-short-name }의 기본값으로 돌아갑니다.
settings-keyboard-reset-all-ok = 모두 재설정
# The button that asks the question.
settings-keyboard-reset-all = 모든 단축키 재설정
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = 확장 기능이 추가한 단축키입니다.

## Links: Links from other apps

settings-links-apps-label = 다른 앱의 링크
settings-links-apps-keywords = 피크 외부 링크 경고 새로 고침 격리 보관 비활성 peek external links warn reload isolated archive idle
settings-links-peek-label = 다른 앱의 링크를 Peek에서 열기
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek은 앱 위의 작은 창에서 열리며 어느 Workspace에도 속하지 않습니다. 페이지를 남겨 두려면 Workspace에서 여세요.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = 다른 앱의 링크가 맨 앞 창의 새 탭으로 열립니다.
settings-links-peek-warn-label = Peek의 페이지가 다시 로드되기 전에 경고
settings-links-peek-warn-description = 격리된 Workspace처럼 로그인 상태가 다른 Workspace에서 Peek의 페이지를 열려면 페이지를 다시 로드해야 합니다. 페이지에 입력한 내용이 사라지고, 다시 로그인해야 할 수 있습니다.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = 페이지 안의 링크
settings-links-pages-keywords = 퀵 피크 핀 새 탭 백그라운드 포커스 quick peek pins new tab background focus
settings-links-quick-peek-label = { $click }(으)로 링크를 Quick Peek으로 열기
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = 링크가 현재 탭 위에서 탭의 로그인 상태로 열립니다. 클릭 방식을 바꾸려면 설정 › 키보드 단축키로 이동하세요.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = 이 스위치가 꺼져 있으면 { $click }은(는) { -brand-short-name }이 없을 때와 똑같이 작동합니다.
settings-links-pins-quick-peek = 핀의 링크가 다른 사이트로 가거나 새 탭을 열 때 Quick Peek으로 열기
settings-links-switch-to-new-tabs = 링크가 새 탭에서 열리면 새 탭으로 전환

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = 링크 도킹
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = 규칙은 다른 앱에서 연 사이트의 링크를 선택한 Workspace로 보냅니다. 규칙에 맞는 링크는 그 Workspace의 로그인 상태로 Peek에서 열리고, Peek의 버튼으로 페이지를 Workspace로 옮길 수 있습니다. Peek이 꺼져 있거나 규칙에 Peek 건너뛰기가 켜져 있으면 링크가 Workspace의 새 탭으로 열립니다. { -brand-short-name }은 맞는 규칙 중 첫 번째를 사용합니다.
settings-links-rules-keywords = 규칙 라우팅 도킹 워크스페이스 rules routing dock workspace
settings-links-rules-empty-title = 아직 규칙 없음
settings-links-rules-empty-body = 규칙을 추가하면 다른 앱에서 연 사이트의 링크를 Workspace에 도킹할 수 있습니다.
# The name of the list of rules.
settings-links-rules-list = 규칙 (적용 순서)
settings-links-rules-add = 규칙 추가

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = 사이트
settings-links-rule-kind-contains = 주소에 포함
# The name of the handle that drags a rule to another place.
settings-links-rule-move = 규칙 { $number }, { $value } 이동
settings-links-rule-edit = 규칙 { $number } 편집
settings-links-rule-edit-tooltip = 규칙 편집
settings-links-rule-delete = 규칙 { $number } 삭제
settings-links-rule-delete-tooltip = 규칙 삭제
settings-links-rule-deleted = 규칙 { $number }, { $rule }, 삭제됨.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = 이 규칙은 적용되는 일이 없습니다.
settings-links-rule-never-applies-why = 규칙 { $number }, { $rule }이(가) 항상 먼저 맞습니다.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = 탭으로 열림
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = 격리됨: 이 Workspace의 사이트는 다른 Workspace의 로그인 상태를 볼 수 없습니다
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Workspace 없음
settings-links-rule-no-workspace-peek = 이 규칙의 Workspace가 삭제되었습니다. 다른 Workspace를 선택하지 않으면 링크가 Peek에서 열립니다.
settings-links-rule-no-workspace-tab = 이 규칙의 Workspace가 삭제되었습니다. 다른 Workspace를 선택하지 않으면 링크가 맨 앞 창의 새 탭으로 열립니다.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = 사이트 또는 주소의 일부
settings-links-form-add-name = 규칙 추가
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = 일치 기준
settings-links-form-open-in = 열 위치
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Workspace 선택
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (격리됨)
settings-links-rule-skip-peek = Peek 건너뛰기
settings-links-form-save = 저장
settings-links-form-hint-site = notion.so 같은 사이트를 입력하거나 주소를 붙여넣으세요.
settings-links-form-hint-contains = github.com/acme처럼 주소의 일부를 입력하세요.
settings-links-form-invalid-site = notion.so 같은 사이트를 입력하거나 주소를 붙여넣으세요.
settings-links-form-invalid-contains = 공백 없이 3자 이상 입력하세요.
settings-links-form-duplicate = 규칙 { $number }이(가) 이미 { $rule }에 대한 규칙입니다.
settings-links-form-needs-workspace = Workspace를 선택하세요.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = 다른 앱이 { $value } 또는 { $value }의 하위 도메인으로 가는 링크를 열면, { -brand-short-name }이 { $workspace }의 로그인 상태로 Peek에서 페이지를 엽니다.
settings-links-form-preview-site-tab = 다른 앱이 { $value } 또는 { $value }의 하위 도메인으로 가는 링크를 열면, { -brand-short-name }이 { $workspace }의 새 탭으로 페이지를 엽니다.
settings-links-form-preview-site-skip = 다른 앱이 { $value } 또는 { $value }의 하위 도메인으로 가는 링크를 열면, { -brand-short-name }이 평소의 Peek 창을 건너뛰고 { $workspace }의 새 탭으로 페이지를 엽니다.
settings-links-form-preview-contains-peek = 다른 앱이 주소에 "{ $value }"이(가) 들어간 링크를 열면, { -brand-short-name }이 { $workspace }의 로그인 상태로 Peek에서 페이지를 엽니다.
settings-links-form-preview-contains-tab = 다른 앱이 주소에 "{ $value }"이(가) 들어간 링크를 열면, { -brand-short-name }이 { $workspace }의 새 탭으로 페이지를 엽니다.
settings-links-form-preview-contains-skip = 다른 앱이 주소에 "{ $value }"이(가) 들어간 링크를 열면, { -brand-short-name }이 평소의 Peek 창을 건너뛰고 { $workspace }의 새 탭으로 페이지를 엽니다.
settings-links-form-isolated = { $workspace } Workspace는 격리되어 있습니다.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = 규칙 { $number }, { $rule }이(가) 항상 먼저 맞기 때문에 이 규칙은 적용되는 일이 없습니다. 그래도 이 규칙을 저장한 다음 규칙 { $number } 위로 끌어 옮길 수 있습니다.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
       *[other] 이 규칙을 추가하면 규칙 { $numbers }은(는) 적용되는 일이 없어집니다.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers }, { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = 규칙 { $number } 추가됨.
settings-links-form-saved = 규칙 { $number } 저장됨.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = 저장됨.
settings-kagi-link-not-set = 설정되지 않음.
settings-kagi-link-refused = Kagi Session Link가 아닙니다. Kagi에서 링크를 다시 복사하세요.
settings-kagi-signed-in = Kagi에 로그인했습니다.
settings-kagi-sign-in-opened = 열린 창에서 Kagi에 로그인하세요.
settings-kagi-sign-in = Kagi에 로그인
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = 다시 확인
settings-kagi-link-lead = Kagi 요금제에 Privacy Pass가 없다면, 사생활 보호 창에서 검색할 수 있도록 Session Link를 붙여넣으세요.
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = 저장
settings-kagi-link-clear = 지우기

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
       *[other] 사생활 보호 창: Privacy Pass로 로그인됨. 검색 { $count }회 남음.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = 사생활 보호 창: 이번 달 Privacy Pass 검색을 모두 사용했습니다. { $date }에 다시 채워집니다.
settings-kagi-private-unsupported-link = Kagi 요금제에 Privacy Pass가 없어서 사생활 보호 창은 Session Link를 사용합니다.
settings-kagi-private-unsupported = Kagi 요금제에 Privacy Pass가 없어서 사생활 보호 창은 로그아웃 상태입니다.
settings-kagi-private-link = 사생활 보호 창은 Session Link를 사용합니다.
settings-kagi-private-waiting = Kagi가 Privacy Pass 검색을 보내 주면 사생활 보호 창이 로그인됩니다.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = 사생활 보호 창은 Privacy Pass로 Kagi에 로그인하며, Kagi는 매달 정해진 횟수만 허용합니다. { $date }에 다시 채워집니다.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi 검색 횟수 소진
settings-kagi-tokens-heading = 이번 달 사생활 보호 Kagi 검색을 모두 사용했습니다
settings-kagi-tokens-allowance = 사생활 보호 창은 Privacy Pass로 Kagi에 로그인하며, Kagi는 매달 정해진 횟수만 허용합니다.
settings-kagi-tokens-normal = 일반 창에서는 평소처럼 Kagi로 검색할 수 있습니다.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = 광고 및 추적기 차단
settings-blocking-description = { -brand-short-name }은 광고와, 사이트를 옮겨 다니며 사용자를 따라다니는 추적기를 차단합니다. 변경 내용은 다음에 페이지를 로드할 때 적용됩니다.
settings-blocking-keywords = 광고 광고 차단 추적기 필터 목록 허용된 도메인 ads adblock trackers filter lists ublock allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = 차단 안 함
settings-blocking-level-off-description = { -brand-short-name }의 광고 및 추적기 차단이 꺼져 있습니다.
settings-blocking-level-balanced = 균형 차단
settings-blocking-level-balanced-description = 광고와 추적기를 차단하며, 사이트가 깨지는 일이 드뭅니다.
settings-blocking-level-strict = 엄격 차단
settings-blocking-level-strict-description = 소셜 미디어 버튼과 사기 사이트 등 더 많은 것을 차단합니다. 일부 사이트가 제대로 작동하지 않을 수 있습니다.
settings-blocking-level-custom = 사용자 지정
settings-blocking-level-custom-description = { -brand-short-name }이 차단할 광고 및 추적기 목록을 직접 고르고, 나만의 목록을 추가할 수 있습니다.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = 차단 수준
settings-blocking-level-option-off = 끄기
settings-blocking-level-option-balanced = 균형
settings-blocking-level-option-strict = 엄격
settings-blocking-level-option-custom = 사용자 지정

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = 이제 사용자 지정입니다. { $level }의 목록에서 시작합니다.
settings-blocking-now-custom-added = 이제 사용자 지정입니다. { $level }의 목록에서 시작합니다. { $host } 추가됨.
settings-blocking-list-added = { $host } 추가됨.
settings-blocking-change-failed = 차단 설정을 바꾸지 못했습니다.
settings-blocking-switched = { $level }(으)로 전환했습니다.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = { $level }(으)로 전환하시겠습니까?
settings-blocking-leave-custom-body =
    { $added ->
        [0] { $level }의 목록이 사용자 지정 목록을 대체합니다.
        [1] { $level }의 목록이 사용자 지정 목록을 대체합니다. 직접 추가한 목록은 제거됩니다.
       *[other] { $level }의 목록이 사용자 지정 목록을 대체합니다. 직접 추가한 목록 { $added }개는 제거됩니다.
    }
settings-blocking-leave-custom-ok = { $level } 사용

## The filter lists, shown under Custom

settings-blocking-lists-heading = 필터 목록
settings-blocking-lists-add = 목록 추가
settings-blocking-lists-empty-title = 아직 목록 없음
settings-blocking-lists-empty-body = 주소로 목록을 추가하기 전까지는 아무것도 차단되지 않습니다.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = 직접 추가함
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
       *[other] 오늘 이 목록을 로드하지 못했습니다. { -brand-short-name }이 { $days }일 전의 사본을 사용하고 있습니다.
    }
settings-blocking-list-never-loaded = 이 목록을 로드하지 못했습니다. 아직 이 목록으로 차단되는 것이 없습니다.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = 다른 기기에서 추가한 목록입니다. 허용하면 { -brand-short-name }이 이 기기에 목록을 다운로드합니다.
settings-blocking-list-allow = 이 기기에서 허용
settings-blocking-list-trusted-elsewhere = 다른 기기에서 신뢰한 목록입니다. 이 기기에서도 신뢰할 수 있는 스크립틀릿을 실행하게 하려면 여기서도 목록을 신뢰하세요.
# The label of the switch under a list the user added.
settings-blocking-list-trust = 이 목록 신뢰
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = 이 목록 신뢰: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = { $name } 제거
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } 제거됨.

## Adding a list by its address

settings-blocking-add-list-label = 목록 주소
settings-blocking-add-list-name = 필터 목록 추가
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = 목록이 차단하는 대상
settings-blocking-add-list-empty = 필터 목록의 주소를 붙여넣으세요.
settings-blocking-add-list-not-https = https://로 시작하는 목록 주소를 입력하세요.
settings-blocking-add-list-known = { -brand-short-name }이 이미 알고 있는 목록입니다. 아래에서 목록을 켜세요.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name }이 이 주소에서 목록을 가져와 목록의 제목으로 이름을 붙이고 최신 상태로 유지합니다. 목록은 { $category } 아래에 들어갑니다.
settings-blocking-add-list-failed = 이 주소는 { -brand-short-name }이 추가할 수 있는 목록이 아닙니다.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = { $name } 목록을 신뢰하시겠습니까?
settings-blocking-trust-warning = 신뢰하면 목록의 게시자가 어느 사이트에서든 쿠키를 설정하고, 버튼을 클릭하고, 응답을 고쳐 쓸 수 있습니다.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = 신뢰하면 내 필터가 어느 사이트에서든 쿠키를 설정하고, 버튼을 클릭하고, 응답을 고쳐 쓸 수 있습니다.
settings-blocking-trust-ok-filters = 필터 신뢰
settings-blocking-trust-ok-list = 목록 신뢰
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = 질문이 열려 있는 동안 다른 기기에서 내 필터가 바뀌었습니다. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = { $name } 목록을 허용하고 신뢰하시겠습니까?
settings-blocking-allow-body = 이 목록은 다른 기기에서 신뢰하고 있습니다. { settings-blocking-trust-warning } 신뢰하지 않고 허용하면 모든 기기에서 이 목록의 신뢰가 해제됩니다.
settings-blocking-allow-ok = 허용하고 신뢰
settings-blocking-allow-untrusted = 신뢰하지 않고 허용

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = 허용된 도메인
settings-blocking-allowed-add = 도메인 추가
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name }은 어느 사이트에 있든 이 목록의 도메인에서 오는 것은 모두 통과시킵니다. 사이트 하나에서만 차단을 끄려면 설정 › 사이트로 이동해 그 사이트를 여세요.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = 차단이 꺼져 있어서 지금은 허용된 도메인이 아무 효과가 없습니다. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = 아직 허용된 도메인 없음
settings-blocking-allowed-empty-body = 차단 때문에 사이트에 필요한 것이 작동하지 않을 때 도메인을 추가하세요.
settings-blocking-allowed-remove = { $domain } 제거
settings-blocking-allowed-removed = { $domain } 제거됨. 목록이 { $domain } 도메인을 다시 차단할 수 있습니다.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = 방금 추가됨
settings-blocking-allowed-add-label = 도메인
settings-blocking-allowed-add-name = 허용된 도메인 추가
settings-blocking-allowed-add-preview = { -brand-short-name }은 이 도메인과 그 아래의 모든 주소로 가는 요청을 차단하지 않습니다.
settings-blocking-allowed-add-empty = 도메인을 입력하거나 주소를 붙여넣으세요.
settings-blocking-allowed-add-invalid = cdn.example.com 같은 도메인을 입력하세요.
settings-blocking-allowed-already = { $domain } 도메인은 이미 허용되어 있습니다.
settings-blocking-allowed-added = { $domain } 허용됨.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = 내 필터
settings-blocking-my-filters-trusted = 내 필터가 신뢰할 수 있는 스크립틀릿을 사용하도록 허용
settings-blocking-my-filters-note = uBlock Origin 문법으로 나만의 규칙을 한 줄에 하나씩 적으세요. { -brand-short-name }이 목록과 함께 이 규칙을 사용합니다.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = 차단이 꺼져 있어서 지금은 내 필터가 아무 효과가 없습니다. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } 다른 기기에서 규칙이 바뀌었으므로, 규칙이 신뢰할 수 있는 스크립틀릿을 실행하게 하려면 여기서 내 필터를 다시 신뢰하세요.
settings-blocking-my-filters-note-off-changed = 차단이 꺼져 있어서 지금은 내 필터가 아무 효과가 없습니다. { settings-blocking-my-filters-note } 다른 기기에서 규칙이 바뀌었으므로, 규칙이 신뢰할 수 있는 스크립틀릿을 실행하게 하려면 여기서 내 필터를 다시 신뢰하세요.
settings-blocking-my-filters-too-long = 필터가 너무 길어서 저장할 수 없습니다.
settings-blocking-my-filters-not-text = 필터에는 일반 텍스트만 넣을 수 있습니다.
settings-blocking-my-filters-saved = 저장했습니다.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = 내 필터
    .placeholder = ||ads.example.com^ 또는 example.com##.banner처럼 한 줄에 규칙 하나
settings-blocking-my-filters-save = 저장

## The section's Advanced switches

settings-blocking-page-rules = 목록에 따라 페이지 요소를 숨기고 사이트 수정 적용
settings-blocking-trusted-scriptlets = uBlock Origin의 목록과 신뢰하는 목록의 신뢰할 수 있는 스크립틀릿 사용

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = 광고
settings-blocking-category-trackers = 추적기
settings-blocking-category-annoyances = 성가신 요소
settings-blocking-category-malware = 사기 및 악성 소프트웨어
settings-blocking-category-fixes = 사이트 수정
settings-blocking-category-other = 기타

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = 디지털 지문 수집
settings-fingerprinting-description = 디지털 지문 수집은 사이트가 화면 크기, 글꼴, 그래픽 같은 세부 정보로 쿠키 없이 기기를 알아보는 방법입니다. { -brand-short-name }의 보호 기능은 이 기기가 다른 사람의 기기와 비슷해 보이게 하며, 사이트가 깨지는 일은 드뭅니다.
settings-fingerprinting-keywords = 디지털 지문 핑거프린팅 지문 수집 엄격 fingerprinting rfp canvas webgl strict
settings-fingerprinting-windows-label = 디지털 지문 수집 방지
settings-fingerprinting-windows-all = 모든 창에서
settings-fingerprinting-windows-private = 사생활 보호 창에서만
settings-fingerprinting-windows-off = 끄기
settings-fingerprinting-strict-label = 엄격한 디지털 지문 수집 방지
settings-fingerprinting-restore = { -brand-short-name }의 기본값 복원
settings-fingerprinting-restored = { -brand-short-name }의 기본값을 복원했습니다.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = 일부 설정이 { -brand-short-name }의 기본값과 다름
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = 이 스위치는 { -brand-short-name }의 기본값과 다릅니다. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = 엄격 설정 { $total }개를 모두 켭니다. 더 강하게 보호하지만 더 많은 사이트가 깨질 수 있습니다.
settings-fingerprinting-strict-all = 엄격 설정 { $total }개가 모두 켜져 있으며, 일부 사이트가 깨질 수 있습니다.
settings-fingerprinting-strict-some = 엄격 설정 { $total }개 중 { $on }개가 켜져 있습니다. 모든 엄격 설정을 쓰려면 스위치를 켜세요.
settings-fingerprinting-strict-some-off-one = 엄격 설정 { $total }개 중 { $on }개가 켜져 있습니다. 꺼진 설정: { $name }. 모든 엄격 설정을 쓰려면 스위치를 켜세요.
settings-fingerprinting-strict-some-off-two = 엄격 설정 { $total }개 중 { $on }개가 켜져 있습니다. 꺼진 설정: { $first }, { $second }. 모든 엄격 설정을 쓰려면 스위치를 켜세요.
settings-fingerprinting-strict-some-on-one = 엄격 설정 { $total }개 중 { $on }개가 켜져 있습니다. 켜진 설정: { $name }뿐. 모든 엄격 설정을 쓰려면 스위치를 켜세요.
settings-fingerprinting-strict-some-on-two = 엄격 설정 { $total }개 중 { $on }개가 켜져 있습니다. 켜진 설정: { $first }, { $second }뿐. 모든 엄격 설정을 쓰려면 스위치를 켜세요.

## Privacy and protection: Tracking

settings-tracking-label = 추적
settings-tracking-keywords = 추적 방지 추적 매개변수 리디렉션 리퍼러 gpc global privacy control do not track dnt tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = 여는 주소에서 추적 매개변수 제거
settings-tracking-bounce = 리디렉션 추적 차단
settings-tracking-referrer-trim = 다음에 가는 사이트에 페이지의 전체 주소를 보내지 않음

## Privacy and protection: Data breach warnings

settings-breaches-label = 데이터 유출 경고
settings-breaches-keywords = 유출 침해 누출 breach pwned leak
settings-breaches-warn-label = 지난 1년 안에 데이터 유출이 있었던 사이트 경고
settings-breaches-warn-description = { -brand-short-name }이 사이트를 Have I Been Pwned의 유출 목록과 대조합니다. 이 경고가 켜져 있는 동안에만 { -brand-short-name }이 Mozilla에서 목록을 다운로드합니다.

## History and data: Private windows

settings-private-label = 사생활 보호 창
settings-private-keywords = 사생활 보호 비공개 시크릿 알림 다운로드 항상 private notifications downloads always private browsing mode
settings-private-always-label = 새 창을 모두 사생활 보호 창으로 열기
settings-private-always-description = 사생활 보호 창에는 즐겨찾기가 있고, Workspace와 핀은 없습니다. 이미 열려 있는 창은 바뀌지 않습니다.
settings-private-notifications-label = 웹 사이트가 사생활 보호 창에서 알림을 보내도록 허용
settings-private-notifications-description = 시스템이 알림을 사생활 보호 창 밖에 표시하며, 창을 닫은 뒤에도 알림이 남습니다.
settings-private-delete-downloads = 사생활 보호 창에서 다운로드한 파일을 창을 닫을 때 삭제

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = 북마클릿
settings-bookmarklets-keywords = 북마클릿 자바스크립트 즐겨찾기 bookmarklet javascript favorites
settings-bookmarklets-run = 즐겨찾기의 북마클릿 실행

## Privacy and protection: Secure DNS

settings-dns-label = 보안 DNS
settings-dns-description = 방문하는 모든 사이트의 주소를 { -brand-short-name }이 어떻게 찾을지 선택하세요.
settings-dns-keywords = 보안 암호화 리졸버 dns doh trr dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = 리졸버
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = 내부 이름
settings-dns-exceptions-description = 집이나 회사 네트워크의 이름처럼, 이 도메인들은 항상 네트워크의 DNS를 사용합니다.

# The three ways to look sites up, each with the line under it.
settings-dns-network = 네트워크의 DNS
settings-dns-network-description = 내부 이름, VPN, 공유기 필터와 함께 작동합니다. 어떤 사이트를 찾는지 네트워크에서 볼 수 있습니다.
settings-dns-fallback = 암호화 (대체 사용)
settings-dns-fallback-description = 아래 리졸버로 사이트를 찾고, 실패하면 네트워크의 DNS로 찾습니다.
settings-dns-strict = 암호화만
settings-dns-strict-description = 아래 리졸버로만 사이트를 찾습니다. 리졸버에 연결할 수 없으면 사이트가 로드되지 않습니다.

## History and data: Cookies and site data

settings-cookies-label = 쿠키 및 사이트 데이터
settings-cookies-keywords = 쿠키 사이트 데이터 저장소 제3자 서드파티 cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = 쿠키
settings-cookies-allow-all = 모든 쿠키 허용
settings-cookies-partition = 각 사이트의 쿠키를 그 사이트 안에만 두기
settings-cookies-block-trackers = 추적기의 쿠키 차단
settings-cookies-block-unvisited = 방문한 적 없는 사이트의 쿠키 차단
settings-cookies-block-other-sites = 다른 사이트의 쿠키 차단
settings-cookies-block-all = 모든 쿠키 차단

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = 해당 없음
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = 확장 기능 추가
settings-passwords-save = 저장
settings-passwords-adding = 비밀번호 관리자의 확장 기능을 추가하는 중…
settings-passwords-install-failed = 확장 기능을 설치하지 못했습니다. { -brand-short-name }이 다음에 시작할 때 다시 시도합니다.
settings-passwords-saved = 저장했습니다.
settings-passwords-failed = 비밀번호 관리자를 바꾸지 못했습니다.
settings-passwords-heading = 비밀번호 관리자
settings-passwords-lead = { -brand-short-name }은 비밀번호를 보관하지 않습니다. 사용하는 비밀번호 관리자를 선택하면 { -brand-short-name }이 그 확장 기능을 추가합니다.

## Passwords: Security keys

settings-security-keys-heading = 보안 키
settings-security-keys-lead = 하드웨어 보안 키의 PIN을 설정하고, 보안 키에 든 패스키를 보거나 제거하고, 지문을 추가합니다.
settings-security-keys-open = 보안 키 관리

## About: Release candidates

settings-release-candidates-label = 릴리스 후보
settings-release-candidates-keywords = 릴리스 후보 베타 업데이트 release candidate beta updates
settings-release-candidates-receive-label = 릴리스 후보 업데이트 받기
settings-release-candidates-receive-description = 릴리스가 정식으로 나오기 전에 먼저 써 봅니다. 어느 쪽이든 정식 릴리스는 그대로 받습니다.

## About: Advanced

settings-log-level-label = 진단 로그 수준
settings-log-level-keywords = 로그 콘솔 디버그 진단 log console debug diagnostics
settings-log-level-choose = { -brand-short-name }이 브라우저 콘솔에 얼마나 기록할지 선택하세요
settings-log-level-off = 끄기
settings-log-level-error = 오류
settings-log-level-warn = 경고
settings-log-level-info = 정보
settings-log-level-debug = 디버그
settings-log-level-all = 전체
settings-about-config-label = 고급 환경 설정
settings-about-config-description = about:config에 잘못된 값을 넣으면 { -brand-short-name }이 제대로 작동하지 않을 수 있습니다.
settings-about-config-keywords = about:config 환경 설정 고급 preferences
settings-about-config-open = about:config 열기
settings-troubleshooting-label = 문제 해결 정보
settings-troubleshooting-description = 문제를 신고할 때 공유할 수 있도록 { -brand-short-name }과 이 기기에 대한 세부 정보를 봅니다.
settings-troubleshooting-keywords = about:support 문제 해결 지원 진단 troubleshooting support diagnostics
settings-troubleshooting-open = about:support 열기

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = 페이지
settings-console-page-tooltip = 페이지 자체 스크립트의 메시지
settings-console-extensions = 확장 기능
settings-console-extensions-tooltip = 확장 기능의 메시지
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = { -brand-short-name } 자체의 메시지
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = 확장 기능 하나의 메시지만 표시
settings-console-all-extensions = 모든 확장 기능
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = 확장 기능 { $id }
