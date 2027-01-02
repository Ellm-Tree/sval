# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = 모든 사이트의 기본값
settings-sites-defaults-description = 사이트는 따로 설정하기 전까지 이 기본값을 따릅니다.
settings-sites-defaults-javascript = 모든 사이트에서 JavaScript 실행
settings-sites-defaults-javascript-description = 주소 표시줄 옆의 JavaScript 버튼으로 사이트 하나의 JavaScript를 켜거나 끌 수 있습니다.
settings-sites-defaults-media = 저절로 시작되는 동영상 및 오디오
settings-sites-defaults-permissions = 권한

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name }은 이 사생활 보호 창에서 사이트마다 고른 설정을 창을 닫을 때까지 유지합니다.
# The accessible name of the list.
settings-sites-list-label = 내 사이트
# The heading over the list of sites.
settings-sites-heading = 내 사이트
settings-sites-search = 사이트 찾기
settings-sites-add = 사이트 추가
settings-sites-empty-title = 아직 사이트 없음
settings-sites-empty-body = 사이트에 대한 설정을 바꾸거나, { -brand-short-name }이 사이트의 확대/축소 수준, 맞춤법 언어, 업로드 폴더, 쿠키 또는 다른 데이터를 이 기기에 보관하면 사이트가 목록에 표시됩니다.
settings-sites-empty-body-private = 이 창에서 사이트에 대한 설정을 바꾸면 사이트가 목록에 표시됩니다.
settings-sites-no-match-title = "{ $typed }" 검색어와 일치하는 사이트 없음
settings-sites-no-match-body = 철자를 확인하거나 다른 단어로 검색해 보세요.
settings-sites-no-kind-title = 이 종류의 사이트 없음
settings-sites-no-kind-body = 표시할 다른 사이트 종류를 선택하세요.
settings-sites-show-all = 모든 사이트 표시
settings-sites-show-more = { $count }개 더 보기
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = 표시
settings-sites-filter-all = 모든 사이트
settings-sites-filter-off = 모든 보호 기능 꺼짐
settings-sites-filter-fingerprinting = 디지털 지문 수집 방지 꺼짐
settings-sites-filter-exceptions = 디지털 지문 수집 방지 예외
settings-sites-filter-hidden = 제거된 요소
settings-sites-filter-js-allow = JavaScript 허용됨
settings-sites-filter-js-block = JavaScript 차단됨
settings-sites-filter-permissions = 권한 있음
settings-sites-filter-extensions = 확장 기능 스위치 있음
settings-sites-filter-media =
    { $choice ->
        [allow] 동영상 및 오디오: 항상 허용
        [ask] 동영상 및 오디오: 먼저 확인
       *[block] 동영상 및 오디오: 항상 거부
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = 모든 보호 기능 켜짐
settings-sites-protections-full = 모든 보호 기능 켜짐, Mozilla의 수정 제외
settings-sites-protections-fingerprinting = 디지털 지문 수집 방지 꺼짐
settings-sites-protections-off = 모든 보호 기능 꺼짐

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = 사이트 또는 주소
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = 사이트 추가
settings-sites-add-empty = 사이트를 입력하거나 주소를 붙여넣으세요.
settings-sites-add-invalid = ebay.co.uk 같은 사이트를 입력하거나 주소를 붙여넣으세요.
settings-sites-add-covers = { $site }의 설정은 { $site }의 모든 주소에 적용됩니다.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = 디지털 지문 수집 방지 예외: { $list }
settings-sites-differs-insecure = 사이트가 안전하지 않아도 경고 없이 열림
settings-sites-differs-media =
    { $choice ->
        [allow] 동영상 및 오디오: 항상 허용
        [ask] 동영상 및 오디오: 먼저 확인
       *[block] 동영상 및 오디오: 항상 거부
    }
settings-sites-differs-js-allow = JavaScript 허용됨
settings-sites-differs-js-block = JavaScript 차단됨
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
       *[other] 제거된 요소 { $count }개
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } 켜짐
       *[off] { $name } 꺼짐
    }
settings-sites-differs-shown =
    { $count ->
       *[other] 다시 표시된 요소 { $count }개
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = 이 사이트의 일부 주소에만 설정 있음
settings-sites-remove = 제거
# The accessible name of settings-sites-remove.
settings-sites-remove-label = { $site }의 설정 제거
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = { $site } 사이트를 기본값으로 되돌립니다. 쿠키와 로그인 상태는 그대로 남습니다.
settings-sites-remove-title-host = { $host }의 설정을 제거합니다. 다시 모든 설정이 { $site }에서 옵니다.
settings-sites-remove-title-with-hosts = { $site } 사이트를 기본값으로 되돌립니다. { $site }의 주소별 설정은 그대로 남습니다. 쿠키와 로그인 상태도 그대로 남습니다.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } 제거됨.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = { $site }의 설정을 제거하시겠습니까?
settings-sites-reset-body =
    { $count ->
        [1] { $site }의 설정이 기본값으로 돌아가고, { -brand-short-name }이 내 필터에서 { $site }의 요소 제거 규칙을 삭제합니다.
       *[other] { $site }의 설정이 기본값으로 돌아가고, { -brand-short-name }이 내 필터에서 { $site }의 요소 제거 규칙 { $count }개를 삭제합니다.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [1] { $site }의 설정과 디지털 지문 수집 방지 예외가 기본값으로 돌아가고, { -brand-short-name }이 내 필터에서 { $site }의 요소 제거 규칙을 삭제합니다.
       *[other] { $site }의 설정과 디지털 지문 수집 방지 예외가 기본값으로 돌아가고, { -brand-short-name }이 내 필터에서 { $site }의 요소 제거 규칙 { $count }개를 삭제합니다.
    }
settings-sites-reset-confirm =
    { $count ->
       *[other] 제거하고 규칙 { $count }개 삭제
    }
settings-sites-reset-keeps = 쿠키, 로그인 상태, 사이트 데이터는 그대로 남습니다. 로그인도 유지됩니다.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = 다운로드를 막음
settings-sites-hidden-show = 다시 표시
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = { $rule } 다시 표시
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = 내 필터에서 열기

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
       *[other] { $first } 외 설정 { $count }개
    }
settings-sites-page-stored-zoom-first = { $percent }%로 확대/축소
settings-sites-page-stored-zoom-later = { $percent }%로 확대/축소
settings-sites-page-stored-spellcheck-first = 맞춤법 검사 언어: { $language }
settings-sites-page-stored-spellcheck-later = 맞춤법 검사 언어: { $language }
settings-sites-page-stored-upload-first = 업로드 폴더 기억됨
settings-sites-page-stored-upload-later = 업로드 폴더 기억됨
settings-sites-page-stored-data-first = 사이트 데이터 { $size }
settings-sites-page-stored-data-later = 사이트 데이터 { $size }
settings-sites-page-stored-cookies-first = 쿠키
settings-sites-page-stored-cookies-later = 쿠키 있음
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = 사이트
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · 설정
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = 더 보기
# The accessible name of that button.
settings-sites-page-more-label = 이 사이트의 추가 옵션
# The menu's item.
settings-sites-page-add-address-item = 주소 추가…
settings-sites-page-private-note = 이 사이트에 대한 변경은 이 사생활 보호 창을 닫을 때까지만 유지됩니다
settings-sites-page-nothing-saved = { $site }에 대해 저장된 것이 없습니다.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = 적용 대상
settings-sites-page-scope-whole = 사이트 전체
# The last choice in that menu.
settings-sites-page-scope-add-address = 주소 추가…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = { $site }의 주소
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = 주소 추가
settings-sites-page-add-address-covers-host = 권한은 { $address }에만 저장됩니다. 다른 설정은 { $host }에 적용됩니다.
settings-sites-page-add-address-covers-site = 권한은 { $address }에만 저장됩니다. 다른 설정은 사이트 전체에 적용됩니다.
settings-sites-page-add-address-empty = { $site }의 주소를 입력하세요.
settings-sites-page-add-address-invalid = { $site }의 주소를 입력하세요.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = 사이트 전체
settings-sites-page-whole-note = 이 설정은 { $site }의 모든 주소에 적용됩니다.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = { $host }에만 적용
settings-sites-page-host-note = { $host }에 따로 설정하지 않은 항목은 사이트 전체의 설정을 따릅니다.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = 기본값
settings-sites-page-protections = 보호 기능
settings-sites-page-protections-description = 보호 기능은 추적기와 광고를 차단하고 디지털 지문 수집을 막습니다.
settings-sites-page-media = 동영상 및 오디오
settings-sites-page-media-default =
    { $choice ->
        [allow] 모든 사이트의 기본값: 항상 허용
        [ask] 모든 사이트의 기본값: 먼저 확인
       *[block] 모든 사이트의 기본값: 항상 거부
    }
settings-sites-page-exceptions = 디지털 지문 수집 방지 예외
settings-sites-page-exceptions-description = 이 목록의 스크립트는 기기의 세부 정보를 읽을 수 있습니다.
settings-sites-page-exceptions-protection-off = 이 사이트는 디지털 지문 수집 방지가 꺼져 있어서 모든 값을 읽을 수 있습니다.
settings-sites-page-exceptions-private = 사생활 보호 창에서는 디지털 지문 수집 방지 예외를 유지할 수 없습니다.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = 허용됨
settings-sites-page-javascript-blocked = 차단됨
settings-sites-page-javascript-default-allowed = 모든 사이트의 기본값: 허용됨
settings-sites-page-javascript-default-blocked = 모든 사이트의 기본값: 차단됨
settings-sites-page-keep-links = 링크를 이 탭에서 열기
settings-sites-page-keep-links-description = { $site }의 페이지 사이를 오가는 링크가 새 탭이나 새 창을 열 수 없습니다.
settings-sites-page-identify-as-chrome = Chrome으로 표시
settings-sites-page-identify-as-chrome-description = 이 사이트에 Chrome을 사용한다고 알립니다. 일부 사이트는 다른 브라우저를 막거나 다른 브라우저에서 제대로 작동하지 않습니다. 이 설정을 바꾸면 이 사이트의 열린 탭이 새로 고쳐집니다.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = 확장 기능

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = 권한
settings-sites-page-permissions-description = 모든 Workspace에 적용됩니다.
settings-sites-page-permissions-none = { $site }에 대해 저장된 권한이 없습니다.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label }, { $scheme } 페이지
settings-sites-page-permission-name-address = { $label }, { $address }
settings-sites-page-permission-name-scheme-address = { $label }, { $address }의 { $scheme } 페이지
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = 기본값 ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = 허용
settings-sites-page-cookie-block = 차단
settings-sites-page-permission-granted-by-default = { -brand-short-name }이 기본으로 허용하는 권한입니다
settings-sites-page-permission-cookie-exception = 쿠키 설정의 예외입니다

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = 제거된 요소
settings-sites-page-hidden-every-port = 제거된 요소는 { $host }의 모든 포트에서 제거된 상태로 유지됩니다.
settings-sites-page-hidden-empty-title = 아직 제거한 것 없음
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = 이 사이트에서 제거로 없앤 이 사이트의 부분이 여기에 표시됩니다.
settings-sites-page-hidden-inherited =
    { $count ->
       *[other] { $host } 주소는 사이트 전체의 규칙 { $count }개도 따릅니다.
    }
settings-sites-page-markup = 마크업 메모
settings-sites-page-markup-empty-title = 마크업 메모 없음
settings-sites-page-markup-empty-body = 마크업으로 이 사이트의 페이지에 남긴 메모가 여기에 표시됩니다.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
       *[other] 메모 { $count }개
    }
settings-sites-page-markup-open = 열기
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = { $page } 열기
settings-sites-page-markup-clear = 마크업 메모 지우기
settings-sites-page-markup-clear-title = { $site }의 마크업 메모를 지우시겠습니까?
settings-sites-page-markup-clear-body =
    { $count ->
       *[other] 메모 { $count }개와 메모에 달린 답글이 모든 기기에서 삭제됩니다.
    }
settings-sites-page-markup-clear-confirm = 지우기
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = 제거
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = 제거됨
settings-sites-page-style-undo = 실행 취소
settings-sites-page-style-inherited-site = { $style }. 이 Colorshift는 사이트 전체에 저장되어 있습니다.
settings-sites-page-style-inherited-host = { $style }. 이 Colorshift는 { $host }에 저장되어 있습니다.
settings-sites-page-style-empty-title = 아직 Colorshift 없음
settings-sites-page-style-empty-body = Colorshift로 고른 색, 테마, 글꼴이 여기에 표시됩니다.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = 사이트 데이터
settings-sites-page-data-reading = 저장된 데이터를 아직 읽고 있습니다. 다 읽으면 Workspace와 크기가 여기에 표시됩니다.
settings-sites-page-data-reading-slow = 저장된 데이터를 읽는 데 시간이 걸리고 있습니다.
settings-sites-page-data-empty-title = 쿠키나 사이트 데이터 없음
settings-sites-page-data-empty-body = 이 사이트가 이 기기에 저장한 것이 여기에 표시됩니다.
settings-sites-page-data-shared = 공유 쿠키 저장소
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = 격리됨
# A Workspace with no name.
settings-sites-page-data-untitled = 제목 없는 Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = 제거된 Workspace
settings-sites-page-data-removed-description = 삭제된 Workspace입니다
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = 쿠키만 있음
settings-sites-page-data-clear = 지우기
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = 지우기: { $name }
settings-sites-page-data-not-cleared = 지우지 못했습니다. { -brand-short-name }이 디스크에 쓸 수 없었습니다.
settings-sites-page-data-clear-again = 다시 시도
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = 다시 지우기 시도: { $name }
settings-sites-page-data-clear-everywhere = 모든 곳에서 지우기
settings-sites-page-clear-everywhere-title = { $site } 데이터를 모든 곳에서 지우시겠습니까?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = 지우면 모든 Workspace에서 { $site }에서 로그아웃됩니다.
settings-sites-page-clear-everywhere-body = 지우면 모든 Workspace에서 { $site }에서 로그아웃되고, 사이트의 쿠키와 사이트 데이터가 삭제됩니다.
settings-sites-page-clear-everywhere-body-size = 지우면 모든 Workspace에서 { $site }에서 로그아웃되고, 쿠키와 사이트 데이터 { $size }가 삭제됩니다.
settings-sites-page-clear-everywhere-body-places = 지우면 모든 Workspace에서 { $site }에서 로그아웃되고, 사이트의 쿠키와 사이트 데이터가 다음 위치에서 삭제됩니다: { $places }.
settings-sites-page-clear-everywhere-body-size-places = 지우면 모든 Workspace에서 { $site }에서 로그아웃되고, 쿠키와 사이트 데이터 { $size }가 다음 위치에서 삭제됩니다: { $places }.
settings-sites-page-clear-everywhere-confirm = 지우고 로그아웃
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = 공유 쿠키 저장소
settings-sites-page-data-place-removed = 제거된 Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = 이 사이트 기록 삭제
settings-sites-page-forget-description = { -brand-short-name }이 { $site }에 대해 보관하는 모든 것을 모든 Workspace에서 지웁니다.
settings-sites-page-forget-nothing = 삭제할 것이 없습니다.
settings-sites-page-forget-button = 기록 삭제…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } 기록 삭제됨
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = 다시 시도
