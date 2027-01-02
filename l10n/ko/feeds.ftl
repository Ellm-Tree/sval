# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Satellite Feed part of the New group and Edit dialogs: the switch
### between a group and a Satellite Feed, the feed's service and the fields
### each service asks for.

## The switch at the top of the dialog

# The name of the switch between the two kinds below.
feeds-kind-label = 종류
feeds-kind-group = 그룹
feeds-kind-feed = Satellite Feed
# The link feeds-about-learn-more follows this sentence on the same line.
feeds-about = Satellite Feed는 팔로우하는 게시물, pull request 또는 이슈마다 탭을 하나씩 만들어 스스로 채워지는 그룹입니다.{ " " }
feeds-about-learn-more = 더 알아보기

## The fields. The services are RSS, GitHub, Forgejo and GitLab.

# The name of the switch between the services.
feeds-service-label = 서비스
feeds-address-label = 피드 주소
# The server a Forgejo or GitLab feed reads from.
feeds-server-label = 서버
# The label of the menu of what the feed shows: one of the presets below or
# feeds-show-custom.
feeds-show-label = 표시할 항목
feeds-search-label = 검색
# The label of the menu between feeds-type-pulls and feeds-type-issues.
feeds-type-label = 유형
feeds-token-label = 액세스 토큰
# A button that opens the service's page for making an access token.
feeds-token-page = 토큰 페이지 열기
# The label of the menu of the lengths of time below.
feeds-every-label = 새로 고침 간격
feeds-hide-read = 읽은 게시물 숨기기

## What a feed shows. A new feed takes the choice's text as its name until
## the user types one.

feeds-preset-review-requests = 리뷰 요청
feeds-preset-my-pull-requests = 내 pull request
# GitLab's name for a pull request is a merge request.
feeds-preset-my-merge-requests = 내 merge request
feeds-preset-assigned-to-me = 나에게 할당됨
feeds-preset-mentions = 멘션
feeds-show-custom = 사용자 지정 검색

## The kind of item a custom search finds

feeds-type-pulls = Pull request
# GitLab's name for pull requests.
feeds-type-merge-requests = Merge request
feeds-type-issues = 이슈

## How often a feed refreshes, after feeds-every-label.
## Variables:
##   $minutes, $hours (Number)

feeds-every-minutes = { $minutes ->
   *[other] { $minutes }분
}
feeds-every-hours = { $hours ->
   *[other] { $hours }시간
}

## Notes under the search and token fields. The search terms and the token's
## permissions are the service's own words and stay as they are.

feeds-search-note-github = is:issue is:open label:bug 또는 is:pr is:open author:@me 같은 GitHub 검색어를 입력하세요.
feeds-search-note-words = crash처럼 찾을 단어를 입력하세요.
feeds-token-note-github = 이슈와 pull request에 대한 읽기 권한이 있는 fine-grained 토큰을 사용하세요.
feeds-token-note-forgejo = 토큰에 read:issue와 read:repository가 필요합니다.
feeds-token-note-gitlab = 토큰에 read_api 스코프가 필요합니다.

## An RSS feed's sign-in

# The heading of the section that holds the two fields below.
feeds-sign-in-heading = 사용자 이름 및 비밀번호
feeds-user-label = 사용자 이름
feeds-password-label = 비밀번호
# Stands in the token or password field while this device holds one.
feeds-secret-saved = 이 기기에 저장됨
feeds-sign-in-insecure = { -brand-short-name }은 주소가 http://로 시작하는 피드에 로그인할 수 없습니다. { -brand-short-name }은 사용자 이름과 비밀번호를 https://로만 보내기 때문입니다.
feeds-sign-in-forget = 저장된 로그인 정보 삭제

## What a field still lacks, shown under the field

feeds-error-address-missing = 피드 주소를 입력하세요.
feeds-error-address-scheme = http:// 또는 https://로 시작하는 주소를 입력하세요.
feeds-error-server = codeberg.org처럼 서버 이름만 입력하세요.
feeds-error-search = 검색어를 입력하세요.
feeds-error-token = 액세스 토큰을 붙여넣으세요.
