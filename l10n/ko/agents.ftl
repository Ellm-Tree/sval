# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = 허용
agents-ask-deny = 거부
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = 기억할 대상
agents-ask-site = “{ $agent }” 에이전트가 { $site } 사이트를 열려고 합니다.
agents-ask-site-computer = “{ $agent }” 에이전트가 이 기기의 서비스인 { $site }에 접속하려고 합니다.
agents-ask-site-network = “{ $agent }” 에이전트가 로컬 네트워크의 기기인 { $site }에 접속하려고 합니다.
agents-ask-allow-all-sites = 모든 사이트 허용
agents-ask-downloads = “{ $agent }” 에이전트가 { $site }에서 파일을 다운로드하려고 합니다.
agents-ask-downloads-always-allow = 다운로드 항상 허용
agents-ask-downloads-always-deny = 다운로드 항상 거부
agents-ask-downloads-always-allow-site = { $site }에서 다운로드 항상 허용
agents-ask-downloads-always-deny-site = { $site }에서 다운로드 항상 거부
agents-ask-uploads = “{ $agent }” 에이전트가 이 기기의 파일을 { $site }에 업로드하려고 합니다.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = 허용을 선택하면 이 파일들만 보냅니다. 항상 허용을 선택하면 아래에서 고른 범위에 따라 { $agent } 에이전트가 { $folders }의 파일을 다시 묻지 않고 { $site }에 보낼 수도 있습니다. 숨김 파일은 그래도 묻습니다. 지금 { $agent } 에이전트가 보내려는 파일:
agents-ask-uploads-always-allow = 업로드 항상 허용
agents-ask-uploads-always-deny = 업로드 항상 거부
agents-ask-uploads-always-allow-site = { $site }에 업로드 항상 허용
agents-ask-uploads-always-deny-site = { $site }에 업로드 항상 거부
# The name of the choice between the two answers below.
agents-ask-uploads-covers = 항상 허용의 범위
agents-ask-uploads-folder-only = 이 폴더만
agents-ask-uploads-subfolders = 이 폴더와 그 안의 폴더
agents-ask-devtools = “{ $agent }” 에이전트가 { $site }에서 개발자 도구를 사용하려고 합니다.
agents-ask-devtools-detail = { $agent } 에이전트가 { $site } 페이지의 콘솔 메시지와 네트워크 트래픽을 읽고, 그 페이지에서 스크립트를 실행할 수 있습니다. 콘솔 메시지, 네트워크 트래픽, 스크립트는 모두 계정 정보, 로그인 코드, 입력한 내용에 닿을 수 있습니다. { -brand-short-name }이 답을 기억합니다. 답은 설정 › 에이전트에서 바꿀 수 있습니다.
agents-ask-devtools-detail-site = { $agent } 에이전트가 { $site } 페이지의 콘솔 메시지와 네트워크 트래픽을 읽고, 그 페이지에서 스크립트를 실행할 수 있습니다. 콘솔 메시지, 네트워크 트래픽, 스크립트는 모두 계정 정보, 로그인 코드, 입력한 내용에 닿을 수 있습니다. { -brand-short-name }이 { $site }에 대한 답을 기억합니다. 답은 설정 › 에이전트에서 바꿀 수 있습니다.
agents-ask-markup = “{ $agent }” 에이전트가 { $site }에서 마크업 메모를 읽고 추가하려고 합니다.
agents-ask-remove-notes = “{ $agent }” 에이전트가 자신이 추가하지 않은 마크업 메모를 제거하려고 합니다.
agents-ask-remembered = { -brand-short-name }이 답을 기억합니다. 답은 설정 › 에이전트에서 바꿀 수 있습니다.
agents-ask-remembered-site = { -brand-short-name }이 { $site }에 대한 답을 기억합니다. 답은 설정 › 에이전트에서 바꿀 수 있습니다.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
       *[other] { -brand-short-name }이 바뀐 파일을 차단했습니다
    }
agents-files-replaced =
    { $count ->
       *[other] “{ $agent }” 에이전트가 { $files } 파일을 { $site }에 업로드하겠다고 요청했습니다. { -brand-short-name }이 업로드를 확인한 뒤에 다른 파일이 { $files } 파일을 대신했기 때문에, { -brand-short-name }이 바뀐 파일을 차단했습니다.
    }
agents-files-replaced-settings = 에이전트 설정
agents-files-replaced-dismiss = 닫기

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = “{ $agent }” 에이전트가 { $site }에서 앱을 열려고 합니다.
agents-ask-app-detail-named = { $site } 사이트가 { $scheme } 링크를 { $app } 앱으로 열겠다고 요청합니다. 허용을 선택하면 이 링크만 엽니다:
agents-ask-app-detail = { $site } 사이트가 { $scheme } 링크를 다른 앱에서 열겠다고 요청합니다. 허용을 선택하면 이 링크만 엽니다:
agents-ask-app-always-allow = { $scheme } 링크 항상 허용
agents-ask-app-always-deny = { $scheme } 링크 항상 거부
agents-ask-app-always-allow-site = { $site }의 { $scheme } 링크 항상 허용
agents-ask-app-always-deny-site = { $site }의 { $scheme } 링크 항상 거부

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
       *[other] { $site } 사이트가 “{ $agent }” 에이전트에 도구 { $count }개를 제공합니다: { $tools }. { $agent } 에이전트가 도구를 보고 사용하도록 허용하시겠습니까?
    }
agents-ask-tools-more = { $site } 사이트가 “{ $agent }” 에이전트에 도구 { $count }개를 제공합니다: { $tools } 외 { $more }개. { $agent } 에이전트가 도구를 보고 사용하도록 허용하시겠습니까?
agents-ask-tools-detail = 이 도구와 설명은 { $site } 사이트가 작성했습니다. { $site }에 대한 설정에서 묻도록 한 것을 도구가 보내려고 하면 { -brand-short-name }이 그때도 먼저 묻습니다.
agents-ask-tool-call = “{ $agent }” 에이전트가 { $site }의 “{ $tool }” 도구를 사용하려고 합니다.
agents-ask-tool-call-detail = 이 도구는 { $site } 사이트의 자체 코드로 실행되며, { $site }의 내 계정으로 할 수 있는 모든 일을 할 수 있습니다. { $site } 사이트의 도구 설명: { $description }
agents-ask-tool-call-detail-undescribed = 이 도구는 { $site } 사이트의 자체 코드로 실행되며, { $site }의 내 계정으로 할 수 있는 모든 일을 할 수 있습니다. { $site } 사이트의 도구 설명: (설명 없음)
agents-ask-tool-call-sends = 도구가 보낼 내용: { $sent }
agents-ask-tool-always-allow = “{ $tool }” 항상 허용
agents-ask-tool-always-allow-site = { $site }에서 “{ $tool }” 항상 허용
agents-ask-tools-always-deny = 이 사이트의 도구 항상 거부
agents-ask-tools-always-deny-site = { $site }의 도구 항상 거부

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = “{ $agent }” 에이전트가 다음을 보내려고 합니다:
agents-ask-writes-detail = 페이지에서 클릭하거나 입력하자 이 요청들이 전송되려고 합니다. 허용하시겠습니까?
agents-ask-writes-detail-late = 에이전트가 클릭하거나 입력했던 페이지가 에이전트의 작업이 끝난 뒤에 이 요청들을 보내려고 합니다. 허용하시겠습니까?
# The last line of the list of requests.
agents-ask-writes-more = 외 { $count }개
agents-ask-writes-always-allow = 쓰기 항상 허용
agents-ask-writes-always-deny = 쓰기 항상 거부
agents-ask-writes-always-allow-sites = { $sites }에서 쓰기 항상 허용
agents-ask-writes-always-deny-sites = { $sites }에서 쓰기 항상 거부

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = “{ $agent }” 에이전트를 { -brand-short-name }과 페어링하시겠습니까?
agents-pair-detail = 에이전트는 별도의 창과 Workspace를 받으며, 사용자가 지켜보는 동안 그 Workspace에서 탐색할 수 있습니다.
agents-pair-again = “{ $agent }” 에이전트는 이전에 페어링한 적이 있습니다. Workspace와 권한은 이전 세션의 것이 그대로 유지됩니다.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = 격리됨
agents-pair-asked-isolated = { $agent } 에이전트가 격리된 Workspace를 요청했습니다. 에이전트는 모든 사이트에서 로그아웃된 상태로 시작합니다.
agents-pair-asked-shared = { $agent } 에이전트가 공유 Workspace를 요청했습니다. 에이전트는 모든 사이트에서 내 로그인 상태를 사용할 수 있습니다.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = 대신 에이전트가 내 로그인 상태를 사용하도록 허용
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = 대신 Workspace를 격리해서 에이전트가 로그아웃된 상태로 시작
agents-pair-deny = 거부
agents-pair-allow = 페어링

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = 작업: { $task }
agents-pair-fact-client = 클라이언트: { $client }
agents-pair-fact-dir = 실행 위치: { $dir }
agents-pair-fact-started = 시작 시각: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } 에이전트가 이 Workspace를 제어하고 있습니다
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } 에이전트가 이 Workspace를 제어하고 있습니다.
agents-overlay-stopped = { $agent } 에이전트를 중지했습니다
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = { $agent } 에이전트를 중지했습니다. 재개를 누를 때까지 에이전트는 작업할 수 없습니다.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } 에이전트가 기다리고 있습니다: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = 이 페이지가 사람인지 확인해 달라고 요청합니다. 제어권을 가져와서 확인하세요.
agents-overlay-take = 제어권 가져오기
agents-overlay-take-tooltip = 에이전트를 일시 중지하고 이 Workspace를 직접 사용합니다. 다 쓰면 Workspace를 에이전트에 돌려주세요.
agents-overlay-stop = 에이전트 중지
agents-overlay-stop-label = { $agent } 중지
agents-overlay-stop-tooltip = 에이전트를 중지하고 하던 작업을 끝냅니다. 재개를 누를 때까지 에이전트는 다시 작업할 수 없습니다.
agents-overlay-resume = 재개
agents-overlay-resume-label = { $agent } 재개
agents-overlay-resume-tooltip = 에이전트가 이 Workspace에서 다시 작업하게 합니다.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
       *[other] 예의 지키기: 사이트마다 초당 최대 { $rate }회 동작
    }
agents-bar-you-control = 내가 이 Workspace를 제어하고 있습니다.
agents-bar-give-back = { $agent } 에이전트에 Workspace 돌려주기
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = 내가 이 Workspace를 제어하고 있습니다. { $agent } 에이전트에 Workspace 돌려주기 버튼이 페이지 위에 있습니다.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = 클릭하는 중
agents-did-click = 클릭함
agents-doing-type = 입력하는 중
agents-did-type = 입력함
agents-doing-fill-form = 양식을 채우는 중
agents-did-fill-form = 양식을 채움
agents-doing-select-option = 옵션을 선택하는 중
agents-did-select-option = 옵션을 선택함
agents-doing-press-keys = 키를 누르는 중
agents-did-press-keys = 키를 누름
agents-doing-scroll = 스크롤하는 중
agents-did-scroll = 스크롤함
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = 페이지에 답하는 중
agents-did-answer-dialog = 대화 상자에 답함
agents-doing-upload = 파일을 업로드하는 중
agents-did-upload = 파일을 업로드함
agents-doing-read-notes = 마크업 메모를 읽는 중
agents-did-read-notes = 마크업 메모를 다 읽음
agents-doing-add-note = 마크업 메모를 추가하는 중
agents-did-add-note = 마크업 메모를 추가함
agents-doing-reply-note = 마크업 메모에 답글을 다는 중
agents-did-reply-note = 마크업 메모에 답글을 닮
agents-doing-remove-note = 마크업 메모를 제거하는 중
agents-did-remove-note = 마크업 메모를 제거함
agents-doing-list-requests = 네트워크 요청을 읽는 중
agents-did-list-requests = 네트워크 요청을 다 읽음
agents-doing-read-request = 네트워크 요청 하나를 읽는 중
agents-did-read-request = 네트워크 요청 하나를 다 읽음
agents-doing-read-page = 페이지를 읽는 중
agents-did-read-page = 페이지를 다 읽음
# The agent takes a screenshot.
agents-doing-screenshot = 페이지를 보는 중
agents-did-screenshot = 페이지를 봄
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = 새 페이지를 읽는 중
agents-did-read-new-page = 새 페이지를 읽음
agents-doing-wait = 페이지를 기다리는 중
agents-did-wait = 페이지를 기다림
agents-doing-read-console = 콘솔을 읽는 중
agents-did-read-console = 콘솔을 다 읽음
agents-doing-run-script = 스크립트를 실행하는 중
agents-did-run-script = 스크립트를 실행함
agents-doing-read-styles = 스타일을 읽는 중
agents-did-read-styles = 스타일을 다 읽음
agents-doing-open-tab = 탭을 여는 중
agents-did-open-tab = 탭을 엶
agents-doing-navigate = 페이지로 이동하는 중
agents-did-navigate = 페이지로 이동함
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = 에이전트 접근
agents-access-switch = AI 에이전트가 { -brand-short-name }을 사용하도록 허용
agents-status-off = 어떤 AI 에이전트도 { -brand-short-name }에 연결할 수 없습니다.
agents-status-on = 켜짐.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
       *[other] 켜짐. 에이전트 { $count }개 페어링됨.
    }
agents-status-on-none = 켜짐. 아직 페어링된 에이전트 없음.
agents-problem = 에이전트 접근을 시작하지 못했습니다.
agents-problem-file = 에이전트 접근을 시작하지 못했습니다. { -brand-short-name }이 페어링된 에이전트 목록을 읽을 수 없습니다.
agents-problem-directory = 에이전트 접근을 시작하지 못했습니다. { -brand-short-name }이 에이전트 폴더를 비공개로 만들 수 없습니다.
agents-page-tools-switch = 사이트가 에이전트에 도구를 제공하도록 허용
agents-page-tools-description = 사이트는 검색이나 장바구니에 담기 같은 동작을 AI 에이전트에 제공할 수 있습니다.
agents-page-tools-description-off = 사이트는 검색이나 장바구니에 담기 같은 동작을 AI 에이전트에 제공할 수 있습니다. 이 설정을 바꾸려면 에이전트 접근을 켜세요.
agents-tailnet-switch = 내 tailnet의 AI 에이전트가 { -brand-short-name }을 사용하도록 허용
agents-tailnet-switch-off = 이 설정을 바꾸려면 에이전트 접근을 켜세요.
agents-tailnet-switch-off-kept = { -brand-short-name }이 Tailscale 로그인과 설정을 그대로 보관합니다. 이 설정을 바꾸려면 에이전트 접근을 켜세요.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = 모든 에이전트에 적용되는 제한
agents-polite-rate-label = 예의 지키는 에이전트의 속도 제한
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = 에이전트의 오버레이에서 예의 지키기가 선택되어 있는 동안, 에이전트는 한 사이트에서 초당 이 횟수까지만 동작합니다.
agents-polite-rate-error = 1부터 100까지의 정수를 입력하세요.
agents-wait-label = 에이전트가 답을 기다리는 시간
agents-wait-description = 에이전트가 무언가를 하겠다고 요청하면 { -brand-short-name }이 확인 창을 표시하고, 에이전트는 이 시간 동안 답을 기다립니다.
#   $count (Number)
agents-wait-minutes =
    { $count ->
       *[other] { $count }분
    }
agents-wait-hours =
    { $count ->
       *[other] { $count }시간
    }
agents-retention-label = 사용하지 않는 에이전트 Workspace 삭제
agents-retention-description = 어떤 세션도 에이전트의 Workspace를 이 기간 동안 사용하지 않으면 { -brand-short-name }이 Workspace와 그 안의 탭을 삭제합니다.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
       *[other] { $count }일 후
    }
agents-retention-never = 안 함
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = WebDriver가 내 Workspace의 쿠키를 사용하도록 허용
agents-webdriver-cookies-description = { -brand-short-name }은 WebDriver가 여는 탭에 쿠키가 따로 있는 별도의 Workspace를 줍니다. 이 설정을 켜면 WebDriver 스크립트가 내 로그인 상태를 사용합니다.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = 연결되지 않음.
agents-client-connected = 연결됨.
agents-client-changed = 이 앱에는 직접 변경한 { -brand-short-name } 항목이 있습니다. 연결을 누르면 그 항목이 대체됩니다.
agents-client-moved = 이 앱이 위치가 바뀐 { -brand-short-name }을 가리키고 있습니다. 연결을 누르면 앱의 항목이 업데이트됩니다.
agents-client-broken = 이 앱이 이 기기에 없는 { -brand-short-name }을 가리키고 있습니다. 수정을 누르면 앱이 이 { -brand-short-name }을 가리키게 됩니다.
agents-client-missing = 이 기기에서 찾을 수 없음.
agents-client-unreadable = { -brand-short-name }이 이 앱의 설정을 읽을 수 없어서 설정을 그대로 둡니다.
agents-client-connect = 연결
agents-client-connect-label = { $app } 연결
agents-client-disconnect = 연결 해제
agents-client-disconnect-label = { $app } 연결 해제
agents-client-fix = 수정
agents-client-fix-label = { $app } 수정
agents-client-not-changed = { -brand-short-name }이 { $app } 앱의 설정을 바꾸지 못했습니다. 아래의 경로나 JSON으로 { -brand-short-name }을 직접 추가하세요.
agents-client-claude-code-connected = Claude Code가 연결되었습니다. { -brand-short-name }을 사용하려면 새 Claude Code 세션을 시작하세요.
agents-client-claude-code-disconnected = Claude Code의 연결이 해제되었습니다. { -brand-short-name } 사용을 멈추게 하려면 새 Claude Code 세션을 시작하세요.
agents-client-claude-desktop-connected = Claude Desktop이 연결되었습니다. { -brand-short-name }을 사용하려면 Claude Desktop을 종료했다가 다시 여세요.
agents-client-claude-desktop-disconnected = Claude Desktop의 연결이 해제되었습니다. { -brand-short-name } 사용을 멈추게 하려면 Claude Desktop을 종료했다가 다시 여세요.
agents-client-chatgpt-connected = ChatGPT 데스크톱 앱과 Codex가 연결되었습니다. { -brand-short-name }을 사용하려면 ChatGPT 앱이나 Codex를 다시 시작하세요.
agents-client-chatgpt-disconnected = ChatGPT 데스크톱 앱과 Codex의 연결이 해제되었습니다. 둘 다 { -brand-short-name } 사용을 멈추게 하려면 ChatGPT 앱과 Codex를 다시 시작하세요.
agents-client-cursor-connected = Cursor가 연결되었습니다. { -brand-short-name }을 사용하려면 Cursor를 다시 시작하세요.
agents-client-cursor-disconnected = Cursor의 연결이 해제되었습니다. { -brand-short-name } 사용을 멈추게 하려면 Cursor를 다시 시작하세요.
agents-client-mistral-connected = Mistral Vibe가 연결되었습니다. { -brand-short-name }을 사용하려면 새 Vibe 세션을 시작하세요.
agents-client-mistral-disconnected = Mistral Vibe의 연결이 해제되었습니다. { -brand-short-name } 사용을 멈추게 하려면 새 Vibe 세션을 시작하세요.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME은 새 창을 모두 맨 앞으로 가져오기 때문에, AI 앱이 { -brand-short-name }을 시작하면 { -brand-short-name }이 지금 쓰는 창 위에 열립니다. { -brand-short-name }을 지금 쓰는 창 뒤에 두려면 { $command } 명령을 실행하세요.
# Shown on a Copy button once it has copied.
agents-copied = 복사됨
agents-copy-failed = 복사하지 못했습니다. 텍스트가 선택되어 있습니다.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = 아직 페어링된 에이전트 없음
agents-list-empty-body = 페어링한 에이전트가 이 목록에 표시됩니다.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
       *[other] Workspace { $count }개.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] 이 에이전트에는 사이트 규칙이 없습니다.
       *[other] 이 에이전트에는 사이트 규칙이 { $count }개 있습니다.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    다른 사이트에서는 페이지 열기가 “{ $open ->
        [allow] 허용
        [deny] 거부
       *[ask] 확인
    }”, 변경하기가 “{ $changes ->
        [allow] 허용
        [deny] 거부
       *[ask] 확인
    }”(으)로 설정되어 있습니다.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    다른 사이트에서는 페이지 열기가 “{ $open ->
        [allow] 허용
        [deny] 거부
       *[ask] 확인
    }”, 변경하기가 “{ $changes ->
        [allow] 허용
        [deny] 거부
       *[ask] 확인
    }”, 사이트 도구가 “{ $tools ->
        [off] 끄기
        [on] 켜기
       *[ask] 확인
    }”(으)로 설정되어 있습니다.
# A link to the agent's page.
agents-row-permissions = 권한
agents-row-permissions-label = { $agent } 권한
agents-row-unpair = 페어링 해제
agents-row-unpair-label = { $agent } 페어링 해제
# The agent page's Back button, which names the category it goes back to.
agents-page-back = 에이전트
# The window's title while an agent's page shows.
agents-page-title = { $agent } · 설정
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = 권한
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = 페어링 해제
agents-page-unpair-note = 페어링을 해제하면 에이전트의 연결이 끊기고 에이전트의 권한이 삭제됩니다.
agents-page-unpair = { $agent } 페어링 해제
agents-unpair-title = { $agent } 에이전트의 페어링을 해제하시겠습니까?
agents-unpair-body = { $agent } 에이전트의 연결이 지금 끊기고, { -brand-short-name }이 에이전트의 권한을 삭제합니다. { -brand-short-name }을 다시 사용하려면 에이전트가 다시 페어링해야 합니다.
agents-unpair-ok = 페어링 해제
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [1] 이 에이전트의 Workspace와 그 안의 탭도 삭제
       *[other] 이 에이전트의 Workspace { $count }개와 그 안의 탭도 삭제
    }
agents-unpaired = { $agent } 에이전트의 페어링을 해제했습니다. 에이전트의 연결이 끊겼습니다.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = 제목 없는 Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = 확인
agents-setting-allow = 허용
agents-setting-deny = 거부
agents-every-site = 모든 사이트
agents-every-site-note = 아래에 자체 규칙이 있는 사이트는 규칙에서 바꾼 설정에 한해 그 규칙을 따릅니다.
agents-open-name = 페이지 열기
agents-open-every-label = 모든 사이트에서 페이지 열기
agents-open-every-ask = 에이전트가 사이트를 처음 열 때 { -brand-short-name }이 묻고, 그 답이 해당 사이트의 자체 규칙이 됩니다.
agents-open-every-allow = 에이전트가 묻지 않고 사이트의 페이지를 열고 읽습니다. 이 기기의 서비스나 로컬 네트워크의 다른 기기는 예외입니다.
agents-open-every-deny = 에이전트는 자체 규칙이 없는 사이트를 열 수 없습니다.
agents-changes-name = 변경하기
agents-changes-every-label = 모든 사이트에서 변경하기
agents-changes-every-ask = 에이전트가 사이트에서 양식을 제출하거나 다른 변경을 하기 전에 { -brand-short-name }이 묻습니다.
agents-changes-every-allow = 에이전트가 묻지 않고 사이트에서 양식을 제출하고 다른 변경을 합니다.
agents-changes-every-deny = 에이전트는 사이트에서 양식을 제출하거나 다른 변경을 할 수 없습니다.
agents-tools-heading = 사이트 도구
agents-tools-label = 이 에이전트의 사이트 도구
agents-tools-off = 끄기
agents-tools-ask = 확인
agents-tools-on = 켜기
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = 끄기: 이 에이전트에는 어떤 사이트의 도구도 보이지 않습니다. { -brand-short-name }은 이 에이전트의 사이트별 설정과 기억한 도구를 그대로 보관합니다.
agents-tools-ask-note = 확인: 이 에이전트가 도구를 호출할 때마다 { -brand-short-name }이 먼저 묻습니다. 아래의 사이트 자체 규칙으로 그 사이트의 도구를 허용하거나 차단할 수 있습니다.
agents-tools-on-note = 켜기: 도구 호출이 사이트의 접근 수준을 따릅니다. 기억한 도구는 묻지 않고 실행됩니다. 아래의 사이트 자체 규칙으로 그 사이트의 도구를 허용하거나 차단할 수 있습니다.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = 이 에이전트가 사이트가 제공하는 도구를 쓸 수 있게 하려면 “사이트가 에이전트에 도구를 제공하도록 허용”을 켜세요.
agents-tools-hint-go = 설정 › 에이전트로 이동
agents-notes-heading = 마크업 메모
agents-notes-remove-label = 에이전트가 추가하지 않은 메모 제거
agents-notes-remove-what = 나, 다른 사람 또는 다른 에이전트가 추가한 메모를 에이전트가 제거할 수 있는지 정합니다.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = 자체 규칙이 있는 사이트
agents-rules-add = 사이트 추가
agents-rules-empty-title = 아직 사이트 규칙 없음
agents-rules-empty-body = { -brand-short-name }의 확인 창에 답한 내용이 여기에 규칙으로 표시됩니다.
agents-rules-search = 사이트 규칙 찾기
# The name of the choice of which rules the list shows.
agents-rules-filter = 표시
agents-rules-filter-all = 모든 규칙
agents-rules-filter-open-allowed = 페이지 열기 허용됨
agents-rules-filter-open-denied = 페이지 열기 거부됨
agents-rules-filter-changes-allowed = 변경하기 허용됨
agents-rules-filter-changes-denied = 변경하기 거부됨
agents-rules-filter-files = 파일, 개발자 도구 또는 앱 규칙 있음
agents-rules-filter-tools = 사이트 도구 허용됨
#   $query (String) - What the user typed in the search.
agents-rules-no-match = “{ $query }” 검색어와 일치하는 규칙이 없습니다.
agents-rules-none-of-kind = 이 종류의 규칙이 없습니다.
agents-rules-clear = 지우기
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = { $count }개 더 보기
# A mark on a rule the user added since the page opened.
agents-rule-just-added = 방금 추가됨
# Opens a rule's settings.
agents-rule-change = 규칙 변경
agents-rule-label = { $site }의 규칙
agents-rule-remove = 규칙 제거
agents-rule-remove-label = { $site }의 규칙 제거
agents-rule-removed = { $site }의 규칙을 제거했습니다. 이제 그곳에는 기본값이 적용됩니다.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = { $site }의 규칙을 제거했습니다. 이제 그곳에는 { $parent }의 규칙이 적용됩니다.
agents-not-saved = { -brand-short-name }이 변경 내용을 저장하지 못했습니다.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = 에이전트가 할 수 있는 일: { $can }.
agents-rule-summary-cannot = 에이전트가 할 수 없는 일: { $cannot }.
agents-rule-summary-both = 에이전트가 할 수 있는 일: { $can }. 할 수 없는 일: { $cannot }.
agents-rule-can-open = 사이트의 페이지 열기
agents-rule-cannot-open = 사이트의 페이지 열기
agents-rule-can-changes = 변경하기
agents-rule-cannot-changes = 변경하기
agents-rule-can-download = 파일 다운로드
agents-rule-cannot-download = 파일 다운로드
agents-rule-can-upload =
    { $count ->
       *[other] 폴더 { $count }개에서 업로드
    }
agents-rule-cannot-upload = 파일 업로드
agents-rule-can-devtools = 개발자 도구 사용
agents-rule-cannot-devtools = 개발자 도구 사용
agents-rule-can-markup = 마크업 메모 사용
agents-rule-cannot-markup = 마크업 메모 사용
agents-rule-can-apps =
    { $count ->
       *[other] 다른 앱 { $count }개 열기
    }
agents-rule-cannot-apps =
    { $count ->
       *[other] 다른 앱 { $count }개 열기
    }
agents-rule-cannot-any-app = 다른 앱 열기
agents-rule-can-tools = 사이트의 도구 사용
agents-rule-cannot-tools = 사이트의 도구 사용
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name }이 사이트의 도구 { $count }개를 기억하고 있습니다.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    모든 사이트와 동일 ({ $answer ->
        [allow] 허용
        [deny] 거부
       *[ask] 확인
    })
agents-rule-open-what = 에이전트가 사이트의 페이지를 열고 읽을 수 있는지 정합니다.
agents-rule-open-label = { $site }에서 페이지 열기
agents-rule-changes-what = 에이전트가 사이트에서 양식을 제출하고 다른 변경을 할 수 있는지 정합니다.
agents-rule-changes-label = { $site }에서 변경하기
agents-rule-downloads-name = 다운로드
agents-rule-downloads-what = 에이전트가 사이트의 파일을 이 기기에 저장할 수 있는지 정합니다.
agents-rule-downloads-label = { $site }에서 다운로드
agents-rule-uploads-name = 업로드
agents-rule-uploads-what = 에이전트가 이 기기의 파일을 사이트로 보낼 수 있는지 정합니다.
agents-rule-uploads-label = { $site }에 업로드
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
       *[other] 폴더 { $count }개에서 허용
    }
agents-rule-devtools-name = 개발자 도구
agents-rule-devtools-what = 에이전트가 사이트 페이지의 콘솔 메시지와 네트워크 트래픽을 읽고, 그 페이지에서 스크립트를 실행할 수 있는지 정합니다.
agents-rule-devtools-label = { $site }에서 개발자 도구
agents-rule-markup-name = 마크업 메모
agents-rule-markup-what = 에이전트가 사이트 페이지의 메모를 읽고, 메모와 답글을 추가하고, 할 일을 완료로 표시하고, 자신이 추가한 메모를 제거할 수 있는지 정합니다.
agents-rule-markup-label = { $site }에서 마크업 메모
agents-rule-apps-name = 앱
agents-rule-apps-what = 에이전트가 사이트의 링크를 Zoom 같은 다른 앱에서 열 수 있는지 정합니다.
agents-rule-apps-label = { $site }에서 앱
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
       *[other] 앱 { $count }개
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $site }의 { $scheme } 링크
agents-rule-tools-name = 사이트 도구
agents-rule-tools-what = 에이전트가 사이트가 에이전트에 제공하는 도구를 사용할 수 있는지 정합니다.
agents-rule-tools-label = { $site }에서 사이트 도구
agents-rule-tools-allowed = 허용됨
agents-rule-tools-blocked = 차단됨
agents-rule-tools-cannot-open = 에이전트가 { $site } 사이트를 열 수 없으므로 { $site } 사이트는 에이전트에 도구를 제공할 수 없습니다.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
       *[other] { $site }의 도구를 차단했습니다. 기억한 도구 { $count }개를 지웠습니다.
    }
agents-rule-tools-forgot =
    { $count ->
       *[other] { $site }에서 기억한 도구 { $count }개를 지웠습니다.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = 기억한 도구
agents-remembered-label = { $site }에서 기억한 도구
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = 아직 없습니다. 확인 창에서 항상 허용을 선택하면 { -brand-short-name }이 그 도구를 기억합니다. 확인 창은 이 에이전트의 사이트 도구 설정이 켜기일 때 나타납니다.
agents-remembered-only-on = { -brand-short-name }은 이 에이전트의 사이트 도구 설정이 켜기일 때만 기억한 도구를 사용합니다.
agents-remembered-remove-label = { $site }에서 { $tool } 제거
agents-remembered-forgot = { $site }에서 { $tool } 도구를 지웠습니다. 다음에는 { -brand-short-name }이 다시 묻습니다.
agents-upload-folders-title = 업로드 폴더
agents-upload-folders-label = { $site }의 업로드 폴더
agents-upload-folder-remove-label = { $site }에서 { $path } 제거
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = 및 그 안의 폴더
agents-upload-folder-only = 이 폴더만
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = 이 폴더만
agents-upload-folder-narrow-label = { $path } 바로 안에 있는 파일만 허용

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = 사이트 또는 주소
agents-add-name = 사이트 규칙 추가
agents-add-error = ebay.co.uk 같은 사이트를 입력하거나 주소를 붙여넣으세요.
agents-add-open-label = 새 사이트에서 페이지 열기
agents-add-open-allow = 페이지 열기: 허용
agents-add-open-deny = 페이지 열기: 거부
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = 적용 대상
agents-add-scope-site = 사이트 전체
agents-add-empty = 사이트를 입력하거나 에이전트의 탭에서 주소를 붙여넣으세요.
agents-add-exists = { $name }에는 이미 규칙이 있습니다.
agents-add-show-rule = 규칙 보기
agents-add-covers-host = 이 규칙은 { $name }과(와) 그 아래의 모든 주소에 적용됩니다.
agents-add-covers-suffix = 이 규칙은 { $site }에만 적용됩니다. example.{ $site }처럼 { $site } 아래의 사이트는 각각 자체 규칙을 가집니다.
agents-add-covers-site = 이 규칙은 { $site }과(와) 그 아래의 모든 주소에 적용됩니다.
agents-add-covers-site-example = 이 규칙은 { $site }과(와) www.{ $site } 같은 그 아래의 모든 주소에 적용됩니다.
agents-add-covers-site-unless = 이 규칙은 { $site }과(와) 그 아래의 모든 주소에 적용됩니다. 자체 규칙이 있는 주소는 예외입니다.
agents-add-covers-site-example-unless = 이 규칙은 { $site }과(와) www.{ $site } 같은 그 아래의 모든 주소에 적용됩니다. 자체 규칙이 있는 주소는 예외입니다.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } 주소는 { $site }에 속합니다.
agents-added = { $name } 추가됨.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = 켜짐. { $tailnet }에 연결됨.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = 켜짐. { $login } 계정으로 { $tailnet }에 연결됨.
agents-tailnet-connecting = tailnet에 연결하는 중…
agents-tailnet-failed = { -brand-short-name }의 Tailscale 도우미가 tailnet에 연결하지 못했습니다.
agents-tailnet-sign-in = Tailscale에 로그인
agents-tailnet-sign-in-key = 인증 키 파일로 로그인…
agents-tailnet-sign-in-failed = { -brand-short-name }이 Tailscale에서 로그인 링크를 받지 못했습니다. 다시 시도하세요.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Tailscale 인증 키 파일 선택
agents-tailnet-key-failed = { -brand-short-name }이 인증 키로 로그인하지 못했습니다. 다시 시도하세요.
agents-tailnet-turn-on-failed = Tailscale을 통한 에이전트 접근을 켜지 못했습니다. 이 기기에 로그인할 때 { -brand-short-name }의 Tailscale 도우미가 시작되도록 허용되어 있는지 확인한 후 다시 시도하세요.
agents-tailnet-turn-off-failed = { -brand-short-name }이 Tailscale을 통한 에이전트 접근을 완전히 끄지 못했습니다. 다시 시도하세요.
agents-tailnet-off-title = Tailscale을 통한 에이전트 접근을 끄시겠습니까?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name }이 tailnet에서 나가고, 로그인과 Tailscale 세부 정보의 모든 설정을 지웁니다. 연결할 수 있는 대상, 에이전트가 사이트에서 할 수 있는 일, 고급의 사이트, 연결한 적이 있는 앱이 모두 지워집니다.
agents-tailnet-off-ok = 끄고 지우기
agents-tailnet-helper-note = { -brand-short-name }의 Tailscale 도우미는 { -brand-short-name }을 종료한 뒤에도 Tailscale을 통한 에이전트 접근을 켜 두며, 이 기기에 로그인하면 다시 시작됩니다.
agents-tailnet-save-failed = { -brand-short-name }이 변경 내용을 저장하지 못했습니다. 다시 시도하세요.
agents-tailnet-list-not-sent = { -brand-short-name }이 변경 내용을 저장했지만, { -brand-short-name }의 Tailscale 도우미가 연결할 수 있는 대상의 새 목록을 받지 못했습니다. 다시 시도하세요.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = tailnet의 에이전트는 이 주소로 { -brand-short-name }에 접속할 수 있습니다:
agents-tailnet-address-label = { -brand-short-name }의 tailnet 주소
agents-tailnet-address-copy-label = { -brand-short-name }의 tailnet 주소 복사
agents-tailnet-copy = 복사
agents-tailnet-apps-setup = AI 앱 설정 방법
agents-tailnet-app-claude-code-note = 터미널에서 이 명령을 실행하세요.
agents-tailnet-app-cursor-note = Cursor의 mcp.json 파일에 이 내용을 추가하세요.
agents-tailnet-app-codex-note = Codex의 config.toml 파일에 이 내용을 추가하세요.
# Stands where an app's name would.
agents-tailnet-app-other = 다른 앱
agents-tailnet-app-other-note = 로컬 MCP 서버만 실행하는 앱에서는 이 명령을 실행하는 서버를 추가하세요.
agents-tailnet-config-label = { $app } 구성
agents-tailnet-config-copy-label = { $app } 구성 복사

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = 연결할 수 있는 대상
agents-tailnet-who-people = 다음 사람들의 기기
agents-tailnet-who-devices = 추가로 다음 기기
agents-tailnet-who-select-all = 모두 선택
agents-tailnet-who-select-none = 없음
agents-tailnet-who-you = 나
agents-tailnet-who-you-login = 나 ({ $login })
agents-tailnet-who-tag = { $tag } 태그가 붙은 기기
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = { $tag } 태그가 붙은 기기 ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = 없음
agents-tailnet-picked-none-added = 추가한 것 없음
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
       *[other] { $count }명
    }
agents-tailnet-picked-tags =
    { $count ->
       *[other] 태그 { $count }개
    }
agents-tailnet-picked-devices =
    { $count ->
       *[other] 기기 { $count }대
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first }, { $second }
agents-tailnet-picked-three = { $first }, { $second }, { $third }
agents-tailnet-tag-warning = 나중에 추가되는 기기를 포함해 이 태그가 붙은 기기는 모두 연결할 수 있습니다.
agents-tailnet-user-warning = 이 사람의 기기는 내 기기와 똑같은 접근 권한을 받습니다.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = 에이전트가 사이트에서 할 수 있는 일
agents-tailnet-access-full = 읽기 및 동작
agents-tailnet-access-full-description = 에이전트가 차단하지 않은 모든 사이트를 열고, 클릭하고, 입력하고, 양식을 보낼 수 있습니다.
agents-tailnet-access-read-only = 읽기만
agents-tailnet-access-read-only-description = 에이전트가 차단하지 않은 모든 사이트를 열고 페이지를 읽을 수 있지만, 클릭하거나 입력하거나 양식을 보낼 수는 없습니다.
agents-tailnet-downloads-switch = 에이전트가 파일을 다운로드할 수 있음
agents-tailnet-uploads-switch = 에이전트가 선택한 폴더의 파일을 업로드할 수 있음
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = 에이전트가 파일을 업로드할 수 있는 폴더 선택
agents-tailnet-uploads-folder = 에이전트가 { $folder } 폴더의 파일을 업로드할 수 있습니다.
agents-tailnet-devtools-switch = 에이전트가 개발자 도구를 사용할 수 있음
agents-tailnet-isolated-switch = 에이전트가 격리된 Workspace에서 작업
agents-tailnet-isolated-note = 격리된 Workspace에는 별도의 로그인 상태와 쿠키가 있어서 에이전트가 내 것을 사용할 수 없습니다.
agents-tailnet-combination-warning = 에이전트가 내 로그인 상태로 사이트에서 동작하므로, 에이전트가 읽는 어떤 페이지든 아무도 지켜보지 않는 사이에 에이전트를 속여 내 계정에서 무언가를 하게 만들 수 있습니다.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = 에이전트가 사용할 수 있는 사이트
agents-tailnet-sites-use-empty = 에이전트는 모든 사이트에서 위의 설정을 따릅니다. 사이트에 자체 설정을 주려면 사이트를 추가하세요.
agents-tailnet-sites-local-note = 에이전트가 로컬 네트워크의 기기에 접속할 수 있게 하려면 192.168.1.7 같은 기기의 주소를 추가하세요.
agents-tailnet-sites-blocked-heading = 에이전트가 열 수 없는 사이트
agents-tailnet-sites-blocked-empty = 차단된 사이트가 없습니다.
agents-tailnet-sites-add = 사이트 추가…
agents-tailnet-sites-edit = 편집…
agents-tailnet-sites-edit-label = { $site } 편집
agents-tailnet-sites-remove = 제거
agents-tailnet-sites-remove-label = { $site } 제거
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. 에이전트가 할 수 있는 일: { $allowed }.
agents-tailnet-site-summary-none = { $level }. 다운로드, 업로드, 개발자 도구는 사용할 수 없습니다.
agents-tailnet-site-can-download = 파일 다운로드
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = { $folder } 폴더의 파일 업로드
agents-tailnet-site-can-devtools = 사이트에서 개발자 도구 사용
agents-tailnet-dialog-use-title = 에이전트가 사용할 수 있는 사이트
agents-tailnet-dialog-blocked-title = 에이전트가 열 수 없는 사이트
agents-tailnet-dialog-site = 사이트
agents-tailnet-dialog-site-error = example.com 같은 사이트나 192.168.1.7 같은 주소를 입력하세요.
agents-tailnet-dialog-access = 접근
agents-tailnet-dialog-downloads = 다운로드
agents-tailnet-dialog-uploads = 업로드
agents-tailnet-dialog-devtools = 개발자 도구
agents-tailnet-dialog-allow = 허용
agents-tailnet-dialog-deny = 거부
agents-tailnet-dialog-add = 추가
agents-tailnet-dialog-save = 저장
agents-tailnet-dialog-cancel = 취소

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = 연결한 적이 있는 앱
agents-tailnet-entries-empty = 아직 연결한 앱이 없습니다.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $device }의 { $client }
agents-tailnet-entry-workspaces =
    { $count ->
       *[other] Workspace { $count }개
    }
agents-tailnet-entry-stop = 중지
agents-tailnet-entry-stop-label = { $name } 중지
agents-tailnet-entry-resume = 재개
agents-tailnet-entry-resume-label = { $name } 재개
agents-tailnet-entry-delete = Workspace 삭제
agents-tailnet-entry-delete-label = { $name }의 Workspace 삭제
agents-tailnet-delete-title =
    { $count ->
        [1] { $name }의 Workspace를 삭제하시겠습니까?
       *[other] { $name }의 Workspace { $count }개를 삭제하시겠습니까?
    }
agents-tailnet-delete-body =
    { $count ->
       *[other] { -brand-short-name }이 Workspace 안의 탭도 모두 삭제합니다.
    }
agents-tailnet-delete-ok = 삭제

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = AI 앱 연결
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = AI 앱 설정 방법
# Connect is the button beside each app in the list.
agents-clients-note = 연결을 누르면 앱의 설정에 { -brand-short-name }이 추가되어, 에이전트 접근이 켜져 있는 동안 앱이 { -brand-short-name }을 사용할 수 있습니다.
agents-clients-other-heading = 다른 앱
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = 로컬 MCP 서버를 실행하는 다른 앱에서는 이 파일을 실행하는 sval이라는 서버를 추가하거나, 이 JSON을 앱의 구성에 붙여넣으세요.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = sval-mcp의 경로
agents-clients-copy-path = 복사
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = { -brand-short-name }의 MCP 구성
agents-clients-copy-json = JSON 복사
agents-paired-heading = 페어링된 에이전트
agents-paired-off = 에이전트 접근이 꺼져 있습니다. 페어링된 에이전트를 보고 바꾸려면 에이전트 접근을 켜세요. { -brand-short-name }은 에이전트의 페어링과 권한을 그대로 보관합니다.
agents-paired-loading = 에이전트를 로드하는 중…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale 세부 정보
