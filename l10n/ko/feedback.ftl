# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = 의견 보내기
# The name of the field the message is typed in.
feedback-message-label = 메시지
feedback-message-placeholder = 문제, 아이디어 등 무엇이든 좋습니다. 문제가 생겼다면 무엇을 하고 있었는지 알려 주세요.
feedback-email = 이메일 (선택 사항)
feedback-reply-title = 도움이 필요하면 이메일을 적어 주세요
feedback-reply-body = 이메일 주소가 없으면 답장을 보내거나 문제 해결을 도울 수 없습니다. 이메일 주소를 적은 모든 분께 답장을 드립니다.
feedback-privacy-note = { -brand-short-name }은 여기에 나열된 것만 보냅니다. 이메일을 적지 않는 한 보고서에는 사용자를 식별할 수 있는 정보가 없으며, { -brand-short-name }의 서버는 IP 주소를 보관하지 않습니다.
feedback-cancel = 취소
feedback-send = 보내기
feedback-sending = 보내는 중…
# The Send button after a send has failed.
feedback-send-again = 다시 보내기
feedback-close = 닫기
feedback-thanks = 감사합니다. 의견을 보냈습니다.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = 참조 번호: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = 보고서 보내기…
feedback-report-sent = 보고서 보냄

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = 의견과 함께 보내는 항목
feedback-list-meta =
    { $count ->
       *[other] 항목 { $count }개 · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = 항상 보냄
# A mark on a crash that was sent before.
feedback-tag-sent = 보냄
feedback-too-large = 너무 커서 보낼 수 없음
# Opens an item to show exactly what would be sent.
feedback-view = 보기

## An item opened with View

feedback-back = 뒤로
feedback-view-meta = { $size } · 보내는 내용 그대로
feedback-view-meta-too-large = { $size } · 너무 커서 보낼 수 없음
feedback-crash-explanation = 충돌 스냅샷은 바이너리 파일이므로 여기에는 스냅샷에 들어 있는 내용을 표시합니다. 스냅샷을 보낼 때는 디스크에 있는 그대로 보냅니다.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = 크기
feedback-crash-time = 시간
# The kind of process that crashed.
feedback-crash-process = 프로세스
feedback-crash-id = 충돌 ID
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = 프로세스가 로드한 라이브러리
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = 프로세스가 로드한 라이브러리 · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = 충돌 주석, 스냅샷과 함께 extra.json으로 보냄

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = { -brand-short-name }의 의견 서버에 연결하지 못했습니다
feedback-unreachable-body = { -brand-short-name }이 feedback.sval.app에 연결하지 못했습니다. 인터넷 연결과 프록시 또는 방화벽 설정을 확인한 후 다시 보내세요.
feedback-offline-title = 오프라인 상태입니다
feedback-offline-body = 인터넷에 연결한 후 다시 보내세요. 메시지와 선택한 항목은 그대로 남아 있습니다.
feedback-server-title = { -brand-short-name }의 의견 서버에 문제가 발생했습니다
feedback-server-body = feedback.sval.app이 { $status } 오류로 응답했습니다. { -brand-short-name } 쪽의 문제입니다. 몇 분 후에 다시 시도하세요.
feedback-server-body-no-status = feedback.sval.app이 응답하지 않았습니다. { -brand-short-name } 쪽의 문제입니다. 몇 분 후에 다시 시도하세요.
feedback-rejected-title = { -brand-short-name }의 의견 서버가 보고서를 받지 않았습니다
# Under feedback-rejected-title.
feedback-rejected-body = 의견 서버가 { $status } 오류로 응답했습니다.
feedback-rejected-body-no-status = 의견 서버가 보고서를 받지 않았습니다.
feedback-collect-title = 보고서를 준비하지 못했습니다
feedback-collect-body = { -brand-short-name }이 의견과 함께 보낼 항목을 모으지 못했습니다.
feedback-try-again = 다시 시도

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name } 버전 및 시스템
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, 빌드 { $build }, { $channel } 채널 · { $rosetta ->
        [true] { $os }, { $arch }, Rosetta에서 실행
       *[false] { $os }, { $arch }
    } · { $troubleshoot ->
        [true] 문제 해결 모드
       *[false] 문제 해결 모드 아님
    } · { $locale }
feedback-part-log = { -brand-short-name }의 오류 로그
feedback-part-log-description = { -brand-short-name }과 브라우저 자체 코드가 최근에 기록한 경고와 오류입니다. 주소, 파일 경로, 이름은 들어 있지 않습니다.
feedback-part-state = { -brand-short-name }의 상태
feedback-part-state-description = 동기화와 Crosslink Sync가 작동하는지 여부, 보호 설정, 마지막 업데이트, { -brand-short-name }이 실행된 시간입니다. 기기, 창, Workspace, 그룹, 분할 화면, 탭, 핀, 즐겨찾기, 페어링된 에이전트의 개수도 들어갑니다. 이름, 제목, 주소는 들어 있지 않습니다.
feedback-part-system = 메모리, 디스크 및 데스크톱
feedback-part-system-description = 이 기기의 대략적인 메모리와 남은 디스크 공간, { -brand-short-name } 프로세스의 수와 메모리 사용량입니다. Linux에서는 데스크톱 환경, Wayland 또는 X11 여부, { -brand-short-name }의 패키지도 들어갑니다.
feedback-part-prefs = 변경한 브라우저 설정
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = browser.startup.page = 3처럼 기본값에서 바뀐 각 설정의 이름과 값입니다. 홈페이지처럼 텍스트가 들어가는 설정은 "(changed)"로만 표시됩니다.
feedback-part-extensions = 설치된 확장 기능 · { $count }
feedback-part-extensions-description = 이름, ID, 버전, 켜져 있는지 여부, { -brand-short-name }에서 작동하는지 여부입니다. 확장 기능의 파일이나 설정은 들어 있지 않습니다.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. 이름, ID, 버전, 켜져 있는지 여부, { -brand-short-name }에서 작동하는지 여부입니다. 확장 기능의 파일이나 설정은 들어 있지 않습니다.
feedback-part-extensions-description-more = { $names } 외 { $more }개. 이름, ID, 버전, 켜져 있는지 여부, { -brand-short-name }에서 작동하는지 여부입니다. 확장 기능의 파일이나 설정은 들어 있지 않습니다.
feedback-part-graphics = 그래픽 카드 및 드라이버
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu }, { $compositor }, 드라이버 버전입니다. 꺼져 있거나 작동하지 않는 하드웨어 가속 기능, 각 디스플레이의 크기, 주사율, 배율, HDR 상태도 들어갑니다.
feedback-part-graphics-description-no-gpu = 그래픽 카드, { $compositor }, 드라이버 버전입니다. 꺼져 있거나 작동하지 않는 하드웨어 가속 기능, 각 디스플레이의 크기, 주사율, 배율, HDR 상태도 들어갑니다.
feedback-part-graphics-description-no-compositor = { $gpu }, 컴포지터, 드라이버 버전입니다. 꺼져 있거나 작동하지 않는 하드웨어 가속 기능, 각 디스플레이의 크기, 주사율, 배율, HDR 상태도 들어갑니다.
feedback-part-graphics-description-unknown = 그래픽 카드, 컴포지터, 드라이버 버전입니다. 꺼져 있거나 작동하지 않는 하드웨어 가속 기능, 각 디스플레이의 크기, 주사율, 배율, HDR 상태도 들어갑니다.
feedback-part-crashes = 충돌 목록 · { $count }
feedback-part-crashes-description = 최근 충돌 각각의 ID와 시간입니다. 스냅샷 자체는 들어 있지 않습니다.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = 브라우저 충돌 스냅샷 · { $time }
feedback-crash-title-content = 탭 충돌 스냅샷 · { $time }
feedback-crash-title-other = { $process } 프로세스 충돌 스냅샷 · { $time }
feedback-crash-description-main = { -brand-short-name } 주 프로세스의 메모리 사본과 주 프로세스가 로드한 라이브러리입니다.
feedback-crash-description-content = 충돌한 탭의 메모리 사본과 탭이 로드한 라이브러리입니다.
feedback-crash-description-other = 충돌한 { $process } 프로세스의 메모리 사본과 프로세스가 로드한 라이브러리입니다.
# A warning under a crash snapshot's description.
feedback-crash-warning = 열려 있던 페이지의 일부가 들어 있을 수 있습니다.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = 충돌 · { $time }
feedback-crash-sent-description = 이 충돌 후에 나타난 충돌 대화 상자에서 이미 보냈습니다.
