# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = 안전하지 않음
site-protection-label-dangerous = 위험한 사이트

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = 보호 기능 켜짐
site-protection-name-off = 이 사이트의 보호 기능 꺼짐
site-protection-name-trackers = 보호 기능: 추적기 { $trackers }개 차단됨
site-protection-name-ads = 보호 기능: 광고 { $ads }개 차단됨
site-protection-name-trackers-ads = 보호 기능: 추적기 { $trackers }개와 광고 { $ads }개 차단됨
site-protection-name-fingerprinters = 보호 기능: 디지털 지문 수집 { $fingerprinters }건 막음
site-protection-name-trackers-fingerprinters = 보호 기능: 추적기 { $trackers }개 차단됨, 디지털 지문 수집 { $fingerprinters }건 막음
site-protection-name-ads-fingerprinters = 보호 기능: 광고 { $ads }개 차단됨, 디지털 지문 수집 { $fingerprinters }건 막음
site-protection-name-trackers-ads-fingerprinters = 보호 기능: 추적기 { $trackers }개와 광고 { $ads }개 차단됨, 디지털 지문 수집 { $fingerprinters }건 막음
# What is wrong with the connection, then what the protections did.
site-protection-name-http = 연결이 안전하지 않습니다. { $protections }
site-protection-name-mixed = 이 페이지의 일부가 안전하지 않습니다. { $protections }
site-protection-name-exception = 이 사이트의 인증서를 신뢰하도록 설정했습니다. { -brand-short-name }은 인증서를 확인하지 못했습니다. { $protections }
site-protection-name-dangerous = 위험한 사이트입니다. { -brand-short-name }이 이 사이트를 차단했습니다.
site-protection-name-cert-error = 인증서 오류입니다. { -brand-short-name }이 페이지를 로드하지 않았습니다.
site-protection-name-https-only-error = 연결이 안전하지 않습니다. { -brand-short-name }이 페이지를 로드하지 않았습니다.
site-protection-name-net-error = 페이지가 로드되지 않았습니다.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · { $month }에 데이터 유출
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = 보호 기능은 웹 사이트에만 적용됩니다.
site-protection-internal-extension-name = { $extension } 확장 기능의 페이지입니다. 보호 기능은 웹 사이트에만 적용됩니다.
site-protection-internal-file-name = 로컬 파일입니다. 보호 기능은 웹 사이트에만 적용됩니다.
site-protection-internal-sval-name = { -brand-short-name } 페이지입니다. 보호 기능은 웹 사이트에만 적용됩니다.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = 웹 사이트가 아님
site-protection-internal-extension-status = 확장 기능의 페이지
site-protection-internal-extension-line = 확장 기능에서 제공
site-protection-internal-file-title = 로컬 파일
site-protection-internal-file-status = 이 기기에 있음
site-protection-internal-file-line = 이 기기에 있는 파일
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = { -brand-short-name } 자체 페이지
site-protection-internal-sval-line = { -brand-short-name }에 내장됨
site-protection-internal-well = 차단과 사이트 제어는 { -brand-short-name } 자체 페이지, 로컬 파일, 확장 기능에는 적용되지 않습니다. 이 페이지의 어떤 것도 사용자가 요청하지 않는 한 네트워크에 접속하지 않습니다.
site-protection-internal-well-other = 이 페이지에는 웹 주소가 없어서 차단과 사이트 제어가 적용되지 않습니다.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = 보호 기능
# The line under the site's name.
site-protection-status-on = 보호 기능 켜짐
site-protection-status-off = 이 사이트의 보호 기능 꺼짐
site-protection-status-not-loaded = 페이지가 로드되지 않음
# The button that goes back from a list or from the connection's details.
site-protection-back = 뒤로
site-protection-footer-sync = 여기서 고른 설정은 모든 기기에 동기화됩니다.
site-protection-footer-private = 사생활 보호 창에서 고른 설정은 창을 닫을 때까지만 유지되며 동기화되지 않습니다.
# A link to Settings' list of sites.
site-protection-manage-sites = 사이트 관리

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = 이 페이지에서
# The heading while protections are off for the site.
site-protection-rows-allowed = 이 페이지에서 허용됨
site-protection-list-trackers = 차단된 추적기
site-protection-list-trackers-on = { $site }에서 차단된 추적기
site-protection-list-ads = 차단된 광고
site-protection-list-ads-on = { $site }에서 차단된 광고
site-protection-list-fingerprinting = 막은 디지털 지문 수집
site-protection-list-fingerprinting-on = { $site }에서 막은 디지털 지문 수집
site-protection-list-allowed = 로드된 추적기
site-protection-list-allowed-on = { $site }에서 로드된 추적기
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas가 가짜 값을 돌려줌
site-protection-false-fonts = 글꼴이 가짜 값을 돌려줌
site-protection-false-canvas-fonts = Canvas와 글꼴이 가짜 값을 돌려줌
site-protection-list-empty = 지금은 이 페이지에 해당 항목이 없습니다.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = 기타
# The button that copies a listed site's addresses.
site-protection-list-copy = 복사

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = 설정
site-protection-switches-site = 이 사이트
site-protection-switches-note = 변경하면 탭이 새로 고쳐집니다
site-protection-main = 보호 기능
site-protection-main-site = 이 사이트의 보호 기능
site-protection-main-sub = 추적기와 광고를 차단하고 디지털 지문 수집을 막습니다.
site-protection-fp = 디지털 지문 수집 방지
site-protection-fp-sub = 끄면 사이트가 기기의 실제 값을 읽을 수 있습니다.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = 켜면 이 사이트에서 보호 기능이 온전히 유지됩니다.
site-protection-fp-private-fix = 사생활 보호 창은 이 사이트에서 항상 Mozilla의 수정을 사용하므로, 여기서는 온전한 보호를 켤 수 없습니다.
site-protection-fp-private = 사생활 보호 창에서는 디지털 지문 수집 방지만 따로 끌 수 없습니다. 대신 이 사이트의 모든 보호 기능을 끄세요.
site-protection-compat = Mozilla의 수정이 이 사이트에서 보호 수준을 낮추기 때문에, 사이트가 이 기기를 더 쉽게 알아볼 수 있습니다.

## The connection's line in the protection panel

site-connection-line-secure = 연결이 안전함
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = 보안 소프트웨어나 IT 팀이 이 사이트를 볼 수 있음
site-connection-line-blocked-parts = { -brand-short-name }이 이 페이지의 안전하지 않은 부분을 차단함
site-connection-line-associated = 다른 페이지에서 열림
site-connection-line-http = 연결이 안전하지 않음
site-connection-line-mixed = 이 페이지의 일부가 안전하지 않음
site-connection-line-exception = 인증서 예외
site-connection-line-cert-error = 인증서 오류
site-connection-line-https-only-error = 연결이 안전하지 않음
site-connection-line-dangerous = 위험한 사이트
site-connection-line-net-error = 연결되지 않음
site-connection-line-local = 표시할 연결 없음
site-connection-note-custom-root = 백신 소프트웨어나 회사에서 흔히 이런 방식으로 웹 사이트를 검사합니다.
site-connection-note-blocked-parts = 이 페이지가 다른 사람이 조작할 수 있는 방식으로 일부를 로드하려고 해서 { -brand-short-name }이 그 부분을 차단했습니다. 페이지에서 작동하지 않는 것이 있다면 이 때문일 가능성이 큽니다.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = 이 연결은 비공개가 아닙니다
site-connection-card-http-body = 비밀번호나 카드 번호처럼 여기에 입력하는 내용을 같은 네트워크의 다른 사람이 읽거나 바꿀 수 있습니다.
site-connection-card-mixed-title = 이 페이지의 일부는 비공개가 아닙니다
site-connection-card-mixed-body = 이 페이지의 일부 이미지나 미디어가 암호화 없이 로드되어, 같은 네트워크의 다른 사람이 보거나 바꿀 수 있습니다.
site-connection-card-exception-title = 이 인증서를 신뢰하기로 선택했습니다
site-connection-card-exception-body = { -brand-short-name }은 이 사이트를 누가 운영하는지 확인하지 못했습니다.
site-connection-card-cert-error-title = { -brand-short-name }이 이 페이지를 로드하지 않았습니다
site-connection-card-cert-error-body = { -brand-short-name }이 이 사이트의 인증서를 확인하지 못했습니다. 누군가 이 사이트인 척하고 있을 수 있습니다.
site-connection-card-https-only-error-title = { -brand-short-name }이 이 페이지를 로드하지 않았습니다
site-connection-card-https-only-error-body = 이 사이트는 보안 연결을 제공하지 않는데, HTTPS 전용 모드가 켜져 있습니다.
site-connection-card-dangerous-title = { -brand-short-name }이 이 사이트를 차단했습니다
site-connection-card-dangerous-body = 이 사이트는 정보를 훔치거나 유해한 소프트웨어를 설치하는 것으로 신고되었습니다.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = 연결이 안전함
site-connection-view-secure-sub = 이 사이트는 { $site }이(가) 맞으며, 보내는 내용은 암호화됩니다.
site-connection-view-mixed-title = 이 페이지의 일부가 안전하지 않음
site-connection-view-mixed-sub = 페이지는 암호화되어 있지만 일부 이미지나 미디어는 암호화되어 있지 않습니다.
site-connection-view-exception-title = 이 인증서를 신뢰함
site-connection-view-exception-sub = { -brand-short-name }은 인증서를 확인하지 못했습니다. 이 사이트에 대한 예외를 직접 추가했습니다.
site-connection-view-http-title = 연결이 안전하지 않음
site-connection-view-http-sub = { $site } 사이트는 HTTPS를 사용하지 않습니다. 보내는 모든 내용을 네트워크에서 읽을 수 있습니다.
site-connection-view-cert-error-title = 인증서 오류
site-connection-view-cert-error-sub = { -brand-short-name }이 이 사이트의 인증서를 확인하지 못해서 페이지를 로드하지 않았습니다.
site-connection-view-https-only-error-title = 연결이 안전하지 않음
site-connection-view-https-only-error-sub = { $site } 사이트에는 보안 버전이 없어서 { -brand-short-name }이 사이트를 열지 않았습니다.
site-connection-view-dangerous-title = 위험한 사이트
site-connection-view-dangerous-sub = 이 사이트는 유해한 것으로 신고되어 { -brand-short-name }이 로드하지 않았습니다.
# Opens the page's details in a window of their own.
site-connection-more = 추가 정보
# Under "More information": the name of the window that opens.
site-connection-more-sub = 페이지 정보

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = 확인된 소유자
site-cert-not-verified = 확인되지 않음
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (EU에서 확인됨)
site-cert-issued-by = 발급자
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (자체 서명)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (이 기기에 설치됨)
# The dates the certificate is good for.
site-cert-valid = 유효 기간
site-cert-encryption = 암호화
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = 없음
site-cert-remove-exception = 인증서 예외 제거
site-cert-remove-exception-hint = { -brand-short-name }이 다시 경고하고 이 사이트의 로드를 중단합니다.

## HTTPS-Only Mode in the connection's details

site-https-only-label = 이 사이트에서 HTTPS 전용 모드
site-https-only-note = 예외를 추가해서 꺼져 있습니다. 켜면 HTTPS를 먼저 시도합니다. 탭이 새로 고쳐집니다.
site-https-only-note-private = 이 사이트에 예외를 추가해서 꺼져 있습니다. 사생활 보호 창에서는 예외를 제거할 수 없습니다.
site-https-only-note-saved = 모든 기기에서 이 사이트에 대해 꺼져 있습니다. 켜면 경고가 다시 표시됩니다. 탭이 새로 고쳐집니다.
site-https-only-open = 사이트 열기
site-https-only-always-devices = 모든 기기에서 항상 열기
site-https-only-always = 이 사이트를 항상 경고 없이 열기

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = 이 사이트에서 데이터 유출이 있었습니다
site-breach-meta-accounts = { $month } · 계정 { $accounts }개
site-breach-body = 이 사이트에 계정이 있다면 비밀번호를 바꾸세요.
site-breach-body-exposed = 유출된 정보: { $classes }. 이 사이트에 계정이 있다면 비밀번호를 바꾸세요.
site-breach-source = 데이터 출처: { $source }
site-breach-dismiss = 닫기

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = 사이트 설정
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = 사이트 설정. 이 사이트에 Colorshift가 있습니다.
site-controls-remove-name = 이 사이트에서 제거
site-controls-remove-count =
    { $count ->
       *[other] 이 사이트에서 제거 (여기서 요소를 제거하는 규칙 { $count }개)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = 이 사이트에서 제거: 켜짐. 클릭하면 끝냅니다.
site-controls-remove-off-private = 이 사이트에서 제거 (사생활 보호 창에서는 꺼짐)
site-controls-remove-off-no-site = 이 사이트에서 제거 (웹 사이트에서만)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (새로 고칠 때까지 { $count }개 잘라 없앰)
site-controls-snip-on = Snip: 켜짐. 클릭하면 끝냅니다.
site-controls-snip-off-no-site = Snip (웹 사이트에서만)
site-controls-markup-name = 마크업
site-controls-markup-off = 마크업 (이 페이지에서는 사용할 수 없음)
site-controls-markup-on = 마크업: 켜짐. 클릭하면 끝냅니다.
site-controls-colorshift-name = 이 사이트에 Colorshift 적용
site-controls-colorshift-off-private = 이 사이트에 Colorshift 적용 (사생활 보호 창에서는 꺼짐)
site-controls-colorshift-off-no-site = 이 사이트에 Colorshift 적용 (웹 사이트에서만)
site-controls-clean-address-name = 정리된 주소 복사

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = 동영상 및 오디오
site-controls-media-sharing-screen = 동영상 및 오디오: 재생 중. 이 페이지가 화면을 공유하는 동안에는 동영상과 오디오를 중지할 수 없습니다.
site-controls-media-using-device = 동영상 및 오디오: 재생 중. 이 페이지가 카메라나 마이크를 사용하는 동안에는 동영상과 오디오를 중지할 수 없습니다.
site-controls-media-allowed-visit = 동영상 및 오디오: 이번 방문에 허용됨. 클릭하면 중지합니다.
site-controls-media-allowed-always = 동영상 및 오디오: 이 사이트에서 항상 허용됨. 클릭하면 중지합니다.
site-controls-media-allowed = 동영상 및 오디오: 허용됨. 클릭하면 중지합니다.
site-controls-media-asked =
    { $what ->
        [video] 동영상 및 오디오: 이 페이지가 동영상을 재생하려고 했습니다. 클릭하면 이번 방문에 허용합니다.
        [audio] 동영상 및 오디오: 이 페이지가 오디오를 재생하려고 했습니다. 클릭하면 이번 방문에 허용합니다.
       *[media] 동영상 및 오디오: 이 페이지가 미디어를 재생하려고 했습니다. 클릭하면 이번 방문에 허용합니다.
    }
site-controls-media-stopped-visit = 동영상 및 오디오: 이번 방문에 중지됨. 클릭하면 이번 방문에 허용합니다.
site-controls-media-blocked-always = 동영상 및 오디오: 이 사이트에서 항상 거부됨. 클릭하면 이번 방문에 허용합니다.
site-controls-media-blocked = 동영상 및 오디오: 차단됨. 클릭하면 이번 방문에 허용합니다.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } 사이트가 동영상을 재생하려고 합니다.
        [audio] { $host } 사이트가 오디오를 재생하려고 합니다.
       *[media] { $host } 사이트가 미디어를 재생하려고 합니다.
    }
site-media-ask-allow-visit = 이번 방문에만 허용
site-media-ask-allow-visit-accesskey = A
site-media-ask-block-visit = 이번 방문에 허용 안 함
site-media-ask-block-visit-accesskey = D
site-media-ask-allow-always = 항상 허용
site-media-ask-allow-always-accesskey = L

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = 카메라
site-kind-microphone = 마이크
site-kind-screen = 화면
site-kind-geo = 위치
site-kind-xr = VR 헤드셋
site-kind-serial = 직렬 장치
site-kind-desktop-notification = 알림
site-kind-persistent-storage = 저장소
site-kind-storage-access = 쿠키
# Stands for a kind that has no name of its own.
site-kind-other = 권한

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = 카메라: 사용 중. 클릭하면 끕니다.
site-controls-live-camera-muted = 카메라: 꺼짐. 클릭하면 다시 켭니다.
site-controls-live-microphone = 마이크: 사용 중. 클릭하면 음소거합니다.
site-controls-live-microphone-muted = 마이크: 음소거됨. 클릭하면 음소거를 해제합니다.
site-controls-live-screen = 화면을 공유하고 있습니다. 클릭하면 중지하거나 변경합니다.
site-controls-live-xr = VR 헤드셋: 사용 중. 클릭하면 사이트 설정이 열립니다.
site-controls-live-serial = 직렬 장치: 사용 중. 클릭하면 사이트 설정이 열립니다.
site-controls-location-asking = 위치: 이 사이트가 요청하고 있습니다. 확인 창이 열려 있습니다.
site-controls-location-waiting = 위치: 이 사이트가 요청하고 있습니다. 클릭하면 답할 수 있습니다.
site-controls-location-live = 위치: 사용 중. 클릭하면 이 사이트의 위치 접근을 차단하고 페이지를 새로 고칩니다.
site-controls-location-blocked = 위치: 차단됨. 이 페이지가 위치를 사용하려고 했습니다. 클릭하면 이 사이트의 위치 접근을 허용하고 페이지를 새로 고칩니다.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: 이 사이트가 요청하고 있습니다. 확인 창이 열려 있습니다.
site-controls-ask-waiting = { $name }: 이 사이트가 요청하고 있습니다. 클릭하면 답할 수 있습니다.
site-controls-ask-blocked = { $name }: 이 사이트에서 차단됨. 이 페이지가 사용하려고 했습니다. 클릭하면 사이트 설정이 열립니다.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = 사이트 설정
# Under the site's name at the top of the menu.
site-menu-status = 사이트 설정
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = 탭이 새로 고쳐집니다
# A button on a row that puts the row's button beside the address.
site-menu-pin = 주소 표시줄에 고정
site-menu-unpin = 주소 표시줄에서 고정 해제
# Under a setting that a private window shows and can't change.
site-menu-private-setting = 사생활 보호 창에서는 이 설정을 바꿀 수 없습니다.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = 지금 사용 중
site-menu-sharing-screen = 화면 공유 중
site-menu-sharing-window = 창 공유 중
site-menu-sharing-tab = 탭 공유 중
site-menu-stop = 중지
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = 공유 중지
site-menu-mute = 음소거
site-menu-unmute = 음소거 해제
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = 카메라 끄기
site-menu-unmute-camera = 카메라 켜기
site-menu-mute-microphone = 마이크 음소거
site-menu-unmute-microphone = 마이크 음소거 해제

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = 이 사이트의 색, 테마, 글꼴 변경
site-menu-colorshift-off-private = Colorshift는 변경 내용을 저장하므로 사생활 보호 창에서는 꺼져 있습니다.
site-menu-address-heading = 주소
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = 추적 매개변수 제외
site-menu-clean-address-untracked = { -brand-short-name }이 아는 추적 매개변수 없음
site-menu-markup-heading = 마크업
site-menu-markup-create = 마크업 시작
site-menu-markup-exit = 마크업 종료
site-menu-markup-sub = 이 페이지의 강조 표시, 할 일, 댓글
site-menu-markup-off = 이 페이지에는 마크업할 수 없습니다

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = 요소
site-menu-remove-label = 이 사이트에서 제거…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = 요소 제거…
site-menu-remove-sub = 방문할 때마다
site-menu-remove-off-private = 요소를 제거하면 규칙이 저장되므로 사생활 보호 창에서는 꺼져 있습니다.
site-menu-snip-label = Snip…
site-menu-snip-sub = 새로 고칠 때까지

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = 이 사이트의 제거 규칙
site-rules-label-scope = { $scope }의 제거 규칙
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = 설정에서 { $count }개 모두 보기
site-rules-manage = 설정에서 관리
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] 지금은 이 페이지에서 아무것도 제거하지 않음
       *[other] 이 페이지에서 요소 { $count }개 제거
    }
site-rule-stops-download = 이 사이트에서 다운로드를 막음
site-rule-turned-off-on = { $host }에서 꺼짐
site-rule-set-for-site = 사이트 전체에 설정됨
site-rule-set-for-scope = { $scope }에 설정됨
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = 이 규칙 삭제
site-rule-delete-named = 이 규칙 삭제: { $rule }
site-rule-delete-or-turn-on = 이 규칙 삭제 또는 다시 켜기
site-rule-delete-or-turn-on-named = 이 규칙 삭제 또는 다시 켜기: { $rule }
site-rule-delete-or-turn-off = 이 규칙 삭제 또는 끄기
site-rule-delete-or-turn-off-named = 이 규칙 삭제 또는 끄기: { $rule }
site-rule-delete-for-site = 사이트 전체의 규칙 삭제
site-rule-delete-for-scope = { $scope }의 규칙 삭제
site-rule-turn-on-for = { $host }에서 규칙 다시 켜기
site-rule-turn-off-on = { $host }에서 규칙 끄기

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = 동영상 및 오디오
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = 이 사이트의 동영상 및 오디오
site-menu-media-label-scope = { $scope }의 동영상 및 오디오
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = 이 사이트의 JavaScript
site-menu-javascript-label-scope = { $scope }의 JavaScript
site-menu-javascript-on = JavaScript 켜짐
site-menu-javascript-off = JavaScript 꺼짐
site-menu-javascript-note = JavaScript를 끄면 일부 사이트가 제대로 작동하지 않습니다.
site-menu-javascript-private = 사생활 보호 창에서는 이 설정을 바꿀 수 없습니다.
site-menu-links-heading = 링크
site-menu-keep-links = 링크를 이 탭에서 열기
site-menu-keep-links-note = { $scope }의 페이지 사이를 오가는 링크가 새 탭이나 새 창을 열 수 없습니다.
site-menu-compatibility-heading = 호환성
site-menu-identify-as-chrome = Chrome으로 표시
site-menu-identify-as-chrome-note = 이 사이트에 Chrome을 사용한다고 알립니다. 일부 사이트는 다른 브라우저를 막거나 다른 브라우저에서 제대로 작동하지 않습니다.
# The section's heading and the slider's name.
site-menu-zoom = 확대/축소
site-menu-zoom-reset = 재설정
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = 권한
site-menu-permissions-scope = 이 권한은 { $host }에만 적용됩니다.
site-menu-storage-grants-heading = 이 사이트에서 로그인 상태를 유지할 수 있는 삽입된 사이트
# The permission to open one kind of link in another app.
site-permission-open-links = { $type } 링크 열기
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = { $label } 지우기
# Beside a camera or microphone the page is using.
site-permission-in-use = 사용 중
site-permission-allowed-visit = 이번 방문에 허용됨
# Under the pop-ups permission.
site-permission-popups-blocked = 이 페이지에서 { $count }개 차단됨

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = 쿠키 및 사이트 데이터 지우기
site-menu-clear-data-title = { $site }의 쿠키와 사이트 데이터를 지우시겠습니까?
site-menu-clear-data-body = 이 사이트에서 로그아웃되고 탭이 새로 고쳐집니다.
site-menu-clear-data-cancel = 취소
site-menu-clear-data-go = 지우고 새로 고침

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = 이 주소만
site-scope-wide-sub = 사이트 전체

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = { $name }에 따로 설정하지 않은 항목은 사이트 전체의 설정을 따릅니다.
site-scope-follows-host = 포트 { $port }에 따로 설정하지 않은 항목은 { $host }의 설정을 따릅니다.
# Shown under a field that takes the address.
site-scope-covers-host = { $name }의 설정은 { $name } 아래의 모든 주소에 적용됩니다. { $name }에 따로 설정하지 않은 항목은 사이트 전체의 설정을 따릅니다.
site-scope-covers-port = { $name }의 설정은 포트 { $port }에만 적용됩니다. 포트 { $port }에 따로 설정하지 않은 항목은 { $host }의 설정을 따릅니다.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
       *[other] { $host } 주소에는 다음 항목에 대한 별도 설정이 있습니다: { $list }.
    }
site-scope-kind-style = 스타일
site-scope-kind-fingerprinting = 디지털 지문 수집 방지
site-scope-kind-protections = 보호 기능
site-scope-kind-javascript = JavaScript
site-scope-kind-links = 링크
site-scope-kind-identify-as-chrome = Chrome으로 표시
site-scope-kind-media = 동영상 및 오디오

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = 허용
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = 세션 동안 허용
site-permission-block = 차단
site-permission-ask = 확인
# The permission that lets a site offer to install an extension.
site-permission-install = 확장 기능 설치

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = 확장 기능을 설치할 수 있음
site-permission-install-blocked = 확장 기능을 설치할 수 없음
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: 허용됨
        [session] { $label }: 세션 동안 허용됨
        [ask] { $label }: 항상 확인
       *[blocked] { $label }: 차단됨
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } ({ $host })
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (기본값)

## Whether a site may play video and audio by itself

site-media-allow = 항상 허용
site-media-ask = 먼저 확인
site-media-block = 항상 거부

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = 이 사이트에 Colorshift 적용…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = 사이트의 모양과 느낌을 바꿀 수 있습니다. 변경 내용은 모든 기기에 동기화됩니다.
site-style-close = 닫기
site-style-reset = 재설정
site-style-cancel = 취소
site-style-save = 저장
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = 이 사이트에 Colorshift가 있습니다.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = 색
site-style-wheel-line = 큰 점을 끌어 페이지에 색조를 입히세요. 점이 가운데에서 멀어질수록 색조가 강해집니다.
# The name of the dot that tints the page's light colors.
site-style-light-colors = 밝은 색
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = 어두운 색
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] 빨간색, 강도 { $strength }퍼센트
        [orange] 주황색, 강도 { $strength }퍼센트
        [yellow] 노란색, 강도 { $strength }퍼센트
        [green] 초록색, 강도 { $strength }퍼센트
        [teal] 청록색, 강도 { $strength }퍼센트
        [blue] 파란색, 강도 { $strength }퍼센트
        [purple] 보라색, 강도 { $strength }퍼센트
       *[pink] 분홍색, 강도 { $strength }퍼센트
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] 빨간색
        [orange] 주황색
        [yellow] 노란색
        [green] 초록색
        [teal] 청록색
        [blue] 파란색
        [purple] 보라색
       *[pink] 분홍색
    }
site-style-tint-none = 색조 없음
site-style-contrast = 대비
site-style-brightness = 밝기
site-style-saturation = 채도
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = 변경 없음
site-style-adjustment-more = { $percent }퍼센트 높임
site-style-adjustment-less = { $percent }퍼센트 낮춤

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = 테마
site-style-theme-auto = 자동
site-style-theme-light = 밝게
site-style-theme-dark = 어둡게
site-style-font = 글꼴
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = 글꼴: { $font }
# The page's own font.
site-style-font-original = 원래 글꼴
site-style-font-system = 시스템
site-style-font-serif = 세리프
site-style-font-mono = 고정폭
# A font that is easy to read.
site-style-font-readable = 읽기 쉬움

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] 빨간색 색조
        [orange] 주황색 색조
        [yellow] 노란색 색조
        [green] 초록색 색조
        [teal] 청록색 색조
        [blue] 파란색 색조
        [purple] 보라색 색조
       *[pink] 분홍색 색조
    }
site-style-summary-contrast-first = 대비 { $value }
site-style-summary-contrast = 대비 { $value }
site-style-summary-brightness-first = 밝기 { $value }
site-style-summary-brightness = 밝기 { $value }
site-style-summary-saturation-first = 채도 { $value }
site-style-summary-saturation = 채도 { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] 밝은 테마
       *[dark] 어두운 테마
    }
site-style-summary-theme =
    { $theme ->
        [light] 밝은 테마
       *[dark] 어두운 테마
    }
site-style-summary-font-first =
    { $font ->
        [system] 시스템 글꼴
        [serif] 세리프 글꼴
        [mono] 고정폭 글꼴
       *[readable] 읽기 쉬운 글꼴
    }
site-style-summary-font =
    { $font ->
        [system] 시스템 글꼴
        [serif] 세리프 글꼴
        [mono] 고정폭 글꼴
       *[readable] 읽기 쉬운 글꼴
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = 제거할 부분을 클릭하세요
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = 선택
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = { $element } 제거
site-picker-snip-title = 없앨 부분을 클릭하세요
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = 잘라 없애기
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = { $element } 잘라 없애기

## The kinds of element the label and the slider name.

site-picker-element-image = 이미지
site-picker-element-link = 링크
site-picker-element-frame = 프레임
site-picker-element-video = 동영상
site-picker-element-audio = 오디오
site-picker-element-sidebar = 사이드바
site-picker-element-navigation = 탐색 메뉴
site-picker-element-header = 머리글
site-picker-element-footer = 바닥글
site-picker-element-section = 섹션
site-picker-element-button = 버튼
site-picker-element-dialog = 대화 상자
# Any other element.
site-picker-element-box = 상자

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = 이 사이트에서 제거
# The card's title, and the button that saves the rule.
site-picker-remove-from = { $site }에서 제거
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = 제거할 곳:
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = 제거할 범위
site-picker-count =
    { $count ->
       *[other] 이 페이지에서 요소 { $count }개 제거
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = 다운로드도 막기
site-picker-download-sub-image = 이 사이트에서 이 이미지를 아예 로드하지 않습니다.
site-picker-download-sub-frame = 이 사이트에서 이 프레임을 아예 로드하지 않습니다.
site-picker-download-sub-video = 이 사이트에서 이 동영상을 아예 로드하지 않습니다.
site-picker-download-sub-audio = 이 사이트에서 이 오디오를 아예 로드하지 않습니다.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = 내 필터에 저장됩니다. 내 기기에 동기화됩니다.
site-picker-cancel = 취소
site-picker-remove = 제거

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = { $site }에서 제거됨
site-picker-snipped = 잘라 없앴습니다. 새로 고치면 요소가 다시 나타납니다.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = 여기서는 이 사이트에서 제거를 사용할 수 없습니다.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = { $site } 사이트 기록을 삭제하시겠습니까?
# The list of parts follows.
site-forget-body = 모든 Workspace에서 다음 항목을 지웁니다:
# The button that forgets the site.
site-forget-ok = { $site } 기록 삭제
site-forget-cancel = 취소
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = 모든 기기에서
# The heading over the parts kept on this device alone.
site-forget-on-this-device = 이 기기에서
site-forget-foot = { -brand-short-name }은 동기화된 항목을 다른 기기에서도 제거합니다. { $site } 사이트 기록 삭제는 되돌릴 수 없습니다.
site-forget-foot-unsynced = { -brand-short-name }은 동기화된 항목을 다른 기기에서도 제거합니다. { $site } 사이트 기록 삭제는 되돌릴 수 없습니다. { $site }의 방문 기록 일부는 다른 기기에 남을 수 있습니다.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = 이 사이트의 설정
site-forget-part-exceptions = 디지털 지문 수집 방지 예외
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = 요소 제거 규칙
site-forget-part-favorites = 즐겨찾기 및 핀
site-forget-part-archive = 보관된 탭
site-forget-part-history = 방문 기록
site-forget-part-downloads = 다운로드
site-forget-part-data = 쿠키 및 사이트 데이터
site-forget-part-caches = 캐시
site-forget-part-permissions = 권한
site-forget-part-cert-exceptions = 인증서 예외
# The settings saved for single addresses of the site.
site-forget-part-hosts = { $site }의 주소별 설정

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
       *[other] 방문 { $count }회
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
       *[other] 호스트 { $count }개
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = 쿠키만 있음
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = 계산하는 중…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] { $site }의 항목 한 개가 삭제되지 않았습니다
        [2] { $site }의 항목 두 개가 삭제되지 않았습니다
        [3] { $site }의 항목 세 개가 삭제되지 않았습니다
        [4] { $site }의 항목 네 개가 삭제되지 않았습니다
        [5] { $site }의 항목 다섯 개가 삭제되지 않았습니다
        [6] { $site }의 항목 여섯 개가 삭제되지 않았습니다
        [7] { $site }의 항목 일곱 개가 삭제되지 않았습니다
        [8] { $site }의 항목 여덟 개가 삭제되지 않았습니다
        [9] { $site }의 항목 아홉 개가 삭제되지 않았습니다
        [10] { $site }의 항목 열 개가 삭제되지 않았습니다
       *[other] { $site }의 항목 { $count }개가 삭제되지 않았습니다
    }
site-forget-failed-reason = { -brand-short-name }이 디스크에 쓸 수 없었습니다.
site-forget-try-again = 다시 시도

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = 그래픽
site-fp-canvas-noise-label = Canvas 노이즈
site-fp-canvas-noise-note = 사이트가 Canvas에서 다시 읽어 가는 이미지에 옅은 노이즈를 더합니다. 이미지 편집기에서 색이 아주 조금 달라 보일 수 있습니다.
site-fp-webgl-bucket-label = WebGL 제조사 묶음 처리
site-fp-webgl-bucket-note = 그래픽 카드를 흔한 제품군으로 알립니다. 일부 게임이 낮은 품질을 고를 수 있습니다.
site-fp-webgpu-flag-label = WebGPU 대체 플래그 숨김
site-fp-webgpu-flag-note = WebGPU가 소프트웨어로 실행되는지 숨깁니다. 사이트가 이 기기에서 빠르게 돌릴 수 없는 그래픽을 시도할 수 있습니다.
site-fp-webgpu-timestamps-label = WebGPU 타임스탬프 쿼리 숨김
site-fp-webgpu-timestamps-note = 정밀한 GPU 타이밍을 숨깁니다. GPU 프로파일링 도구가 정확한 시간을 잴 수 없습니다.
site-fp-canvas-3p-label = 제3자 Canvas 읽기 차단
site-fp-canvas-3p-note = 삽입된 프레임이 Canvas 이미지를 읽을 수 없습니다. 삽입된 지도, 캡차, 편집기가 작동하지 않을 수 있습니다.
site-fp-webgl-fixed-label = 고정된 WebGL 문자열
site-fp-webgl-fixed-note = 모든 { -brand-short-name }이 같은 그래픽 문자열을 알립니다. 3D 사이트가 맞지 않는 셰이더를 고르거나 실행을 거부할 수 있습니다.
site-fp-gl-limits-label = WebGL 및 WebGPU 한계값 제한
site-fp-gl-limits-note = 흔한 그래픽 한계값을 알립니다. 사양이 높은 3D 사이트가 세부 표현을 낮추거나 작동하지 않을 수 있습니다.
site-fp-gl-noise-label = WebGL 다시 읽기 노이즈
site-fp-gl-noise-note = WebGL에서 다시 읽어 가는 픽셀에 노이즈를 더합니다. 3D 도구의 스크린샷이 거칠어 보일 수 있습니다.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = 글꼴 및 텍스트
site-fp-lang-fonts-label = 언어 팩 글꼴만 사용
site-fp-lang-fonts-note = 사이트에는 시스템 언어와 함께 제공되는 글꼴만 보입니다. 직접 설치한 글꼴은 보이지 않습니다.
site-fp-math-label = 표준 Math 결과
site-fp-math-note = Math 함수가 모든 기기에서 같은 결과를 냅니다. 과학 도구에서 마지막 자릿수가 다를 수 있습니다.
site-fp-emoji-label = 내장 이모지 글꼴
site-fp-emoji-note = 이모지에 모든 기기에서 똑같은 { -brand-short-name } 자체 글꼴을 씁니다. 이모지가 시스템의 이모지와 다르게 보이고, 최신 이모지는 시스템 스타일로 표시될 수 있습니다.
site-fp-generics-label = 일반 글꼴 이름 제한
site-fp-generics-note = serif, sans-serif, monospace가 정해진 글꼴로 연결됩니다. 페이지가 의도보다 단순해 보일 수 있습니다.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = 모양
site-fp-accent-label = OS 강조 색 숨김
site-fp-accent-note = 사이트가 표준 강조 색을 받습니다. 양식 컨트롤이 시스템 색과 맞지 않습니다.
site-fp-a11y-hidden-label = 투명도 줄이기 및 색상 반전 숨김
site-fp-a11y-hidden-note = 사이트가 이 시스템 설정이 켜져 있는지 알 수 없으므로, 설정에 맞춰 바뀌지 않습니다.
site-fp-srgb-label = sRGB 및 표준 범위
site-fp-srgb-note = 표준 디스플레이로 알립니다. HDR과 넓은 색 영역 이미지가 표준 색으로 표시됩니다.
site-fp-sys-colours-label = 대체 시스템 색
site-fp-sys-colours-note = 사이트가 표준 시스템 색을 받습니다. 일부 컨트롤이 테마와 어울리지 않아 보일 수 있습니다.
site-fp-motion-label = 동작 줄이기 및 대비 설정 숨김
site-fp-motion-note = 사이트가 동작 줄이기나 대비 증가를 요청했는지 알 수 없습니다. 동작 줄이기나 대비 증가가 꼭 필요하다면 이 설정을 꺼 두세요. 켜 두면 사이트가 두 설정을 따르지 않습니다.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = 화면 및 창
site-fp-size-label = 화면 크기 묶음 처리
site-fp-size-note = 화면을 실제 크기와 같거나 더 큰 흔한 크기로 알립니다. 팝업이 약간 어긋난 위치에 열릴 수 있습니다.
site-fp-avail-label = 사용 가능한 화면
site-fp-avail-note = 사용 가능한 화면을 화면 전체로 알립니다. 팝업이 약간 어긋난 위치에 열릴 수 있습니다.
site-fp-outer-label = 창 바깥 크기
site-fp-outer-note = 창을 페이지에 표준 도구 모음을 더한 크기로 알립니다. 창 크기에 맞춘 팝업이 약간 어긋날 수 있습니다.
site-fp-pos-label = 창 위치 0,0
site-fp-pos-note = 사이트에는 창이 왼쪽 위에 있는 것으로 보입니다. 창 옆에 놓이는 팝업이 다른 곳에 나타날 수 있습니다.
site-fp-depth-label = 색 심도
site-fp-depth-note = 이 시스템의 화면 대부분이 알리는 색 심도를 알립니다. 알려진 문제는 없습니다.
site-fp-size-tight-label = 더 촘촘한 화면 크기 묶음
site-fp-size-tight-note = 화면을 실제 크기와 같거나 더 큰, 아주 흔한 몇 가지 크기 중 하나로 알립니다. 팝업이 더 많이 어긋난 위치에 열릴 수 있습니다.
site-fp-letterbox-label = 레터박스
site-fp-letterbox-note = 페이지가 흔한 크기가 되도록 여백을 더합니다. 페이지 둘레에 띠가 보입니다.
site-fp-dpr-label = 기기 픽셀 비율 고정
site-fp-dpr-note = 기본 확대/축소에서 디스플레이 배율을 2로 알립니다. 텍스트와 이미지가 약간 흐려 보일 수 있습니다.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = 오디오, 동영상 및 미디어
site-fp-audio-noise-label = 오디오 노이즈
site-fp-audio-noise-note = 사이트가 분석하거나 오프라인으로 렌더링하는 오디오에 들리지 않는 변화를 더합니다. 오디오 도구가 음량을 아주 조금 낮게 잴 수 있습니다.
site-fp-voices-label = OS 기본 음성만 사용
site-fp-voices-note = 소리 내어 읽기에 사용 언어의 시스템 기본 음성을 씁니다. 직접 추가한 음성이나 다른 언어의 음성은 제공되지 않습니다.
site-fp-vstats-label = 동영상 프레임 통계
site-fp-vstats-note = 누락된 프레임 수를 숨깁니다. 스트리밍 사이트가 화질을 덜 정확하게 고를 수 있습니다.
site-fp-merr-label = 미디어 오류 문구
site-fp-merr-note = 미디어 오류가 일반적인 메시지로 나옵니다. 플레이어가 덜 도움이 되는 오류를 표시할 수 있습니다.
site-fp-captions-label = 자막 로드
site-fp-captions-note = 자막 파일이 페이지의 다른 콘텐츠처럼 로드됩니다. 일부 플레이어에서 자막이 나타나지 않을 수 있습니다.
site-fp-devices-label = 권한 허용 전 고정된 장치 목록
site-fp-devices-note = 해당 종류의 장치를 허용하기 전까지 사이트에는 카메라 한 대와 마이크 한 대만 보입니다. 장치 선택 목록은 허용한 뒤에야 그 종류의 전체 목록을 보여 줍니다.
site-fp-hwdec-label = 하드웨어 디코딩 및 DRM 표준화
site-fp-hwdec-note = 표준 동영상 디코딩으로 알리고 하드웨어 DRM을 숨깁니다. 스트리밍 서비스가 더 낮은 화질이나 해상도를 고를 수 있습니다.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = 언어 및 지역
site-fp-all-languages-label = 사이트에 내 언어를 모두 알리기
site-fp-all-languages-note = 사이트가 내 다른 언어를 제공할 수 있게 되지만, 추적당하기 쉬워집니다. 꺼 두면 사이트에는 첫 번째 언어만 보입니다.
site-fp-tz-label = 시간대 위장
site-fp-tz-note = 시간대를 UTC로 알립니다. 캘린더와 예약 사이트가 잘못된 시간을 표시할 수 있습니다.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = 하드웨어 및 장치
site-fp-real-cores-label = 실제 CPU 코어 수 알리기
site-fp-real-cores-note = 무거운 웹 앱이 더 빨리 돌아갈 수 있지만, 추적당하기 쉬워집니다. 꺼 두면 사이트마다 실제 코어 수의 절반에서 전체 사이의 서로 다른 수가 보입니다.
site-fp-touch-label = 터치 포인트 단순화
site-fp-touch-note = 터치 지원 여부를 예 또는 아니요로만 알립니다. 알려진 문제는 없습니다.
site-fp-radius-label = 터치 반경 및 압력을 0으로
site-fp-radius-note = 손가락 크기와 누르는 힘을 숨깁니다. 그리기 앱에서 터치 압력을 쓸 수 없습니다.
site-fp-pdf-label = PDF 뷰어 플래그
site-fp-pdf-note = 사이트에는 항상 내장 PDF 뷰어가 있는 것으로 보입니다. 알려진 문제는 없습니다.
site-fp-gp-id-label = 일반 게임패드 ID
site-fp-gp-id-note = 표준 게임패드가 일반적인 이름을 알립니다. 게임에 컨트롤러 이름이 표시되지 않을 수 있습니다.
site-fp-perm-states-label = 권한 상태
site-fp-perm-states-note = 모든 사이트에 대해 차단한 권한이 아직 묻지 않은 것으로 읽힙니다. 사이트가 모든 곳에서 차단한 권한을 요청할 수 있습니다.
site-fp-gp-block-label = 게임패드 차단
site-fp-gp-block-note = 사이트가 게임패드를 사용할 수 없습니다. 브라우저 게임이 컨트롤러를 인식하지 못합니다.
site-fp-pen-label = 펜 압력 및 기울기 표준화
site-fp-pen-note = 펜이 고정된 압력과 기울기를 알립니다. 그리기 앱에서 펜 압력을 쓸 수 없습니다.
site-fp-kb-label = 키보드 레이아웃 위장
site-fp-kb-note = 표준 키보드 레이아웃을 알립니다. 게임과 단축키가 잘못된 키를 표시할 수 있습니다.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = 타이밍
site-fp-timers-label = 덜 정밀한 타이머
site-fp-timers-note = 타이머 값을 더 거칠게 반올림합니다. 애니메이션, 게임, 벤치마크가 끊길 수 있습니다.
site-fp-fps-label = 60 Hz 프레임 제한
site-fp-fps-note = 애니메이션을 초당 60프레임으로 제한합니다. 주사율이 높은 화면에서 덜 부드러워 보입니다.

## The fingerprinting settings in the group "Network"

site-fp-group-network = 네트워크
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (브라우저에서 하는 통화)
site-fp-webrtc-on-label = 통화 허용
site-fp-webrtc-on-note = 통화와 화상 채팅이 작동합니다. 사이트에는 로컬 네트워크 주소가 보이지 않습니다.
site-fp-webrtc-proxy-label = 프록시를 통해서만
site-fp-webrtc-proxy-note = 통화가 프록시를 통해서만, 그리고 서비스가 프록시로 닿을 수 있는 중계 서버를 제공할 때만 연결됩니다. 프록시가 없으면 통화가 연결되지 않습니다.
site-fp-webrtc-off-label = 차단
site-fp-webrtc-off-note = 사이트가 WebRTC를 사용할 수 없습니다. 브라우저에서 하는 통화와 화상 채팅이 작동하지 않습니다.
site-fp-rtc-proxy-label = WebRTC가 프록시를 우회하지 않음
site-fp-rtc-proxy-note = 통화도 프록시를 거칩니다. 프록시 뒤에서는 통화 연결이 더 느릴 수 있습니다.
site-fp-partition-label = 프록시 연결 분리
site-fp-partition-note = 사이트마다 별도의 프록시 연결을 씁니다. 페이지 로드가 약간 느려질 수 있습니다.
site-fp-prefetch-label = 미리 가져오기 끔
site-fp-prefetch-note = { -brand-short-name }이 클릭하기 전에 링크를 미리 로드하지 않습니다. 페이지가 조금 늦게 열릴 수 있습니다.
site-fp-encrypted-dns-label = 암호화된 DNS
site-fp-encrypted-dns-note = { -brand-short-name }이 암호화된 리졸버를 통해 사이트를 찾습니다. 공유기의 필터가 작동하지 않게 되고, 집이나 회사 네트워크의 이름도 보안 DNS › 내부 이름에 추가하기 전까지는 작동하지 않습니다.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = 개인 정보 보호 신호
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = 사이트에 내 데이터를 판매하거나 공유하지 말라고 알립니다. 일부 지역에서는 법에 따라 사이트가 이 요청을 따라야 합니다.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = 사이트에 추적하지 말라고 요청합니다. 사이트가 이 요청을 따라야 할 의무는 없으며, 따르는 사이트도 거의 없습니다.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = 호환성
site-fp-moz-compat-label = Mozilla의 호환성 수정
site-fp-moz-compat-note = Mozilla가 공개하는 목록에 따라 Google과 Bing의 사이트에서 보호 수준을 낮춥니다. 이 사이트들이 더 잘 작동할 수 있지만, 기기를 더 쉽게 알아볼 수도 있습니다.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = 사이트가 노이즈 없이 Canvas와 WebGL 이미지를 읽습니다.
site-fp-exception-fonts-label = 설치된 글꼴
site-fp-exception-fonts-note = 사이트에 직접 설치한 글꼴이 보입니다.
site-fp-exception-voices-label = 모든 음성
site-fp-exception-voices-note = 사이트가 시스템의 모든 음성으로 소리 내어 읽을 수 있습니다.
site-fp-exception-languages-label = 내 모든 언어
site-fp-exception-languages-note = 사이트에 설정한 모든 언어가 보입니다.
site-fp-exception-gpu-timing-label = WebGPU 타임스탬프 쿼리
site-fp-exception-gpu-timing-note = 사이트가 GPU 작업 시간을 정밀하게 잴 수 있습니다.
site-fp-exception-audio-label = 표준 오디오 하드웨어
site-fp-exception-audio-note = 사이트에 표준 샘플 레이트, 출력 지연 시간, 채널 수가 보입니다.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = 디지털 지문 수집 방지 예외는 이름이 있는 사이트에만 적용되며, 이런 주소에는 적용할 수 없습니다.
