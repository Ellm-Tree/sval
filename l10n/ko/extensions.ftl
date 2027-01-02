# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = 웹 사이트에서 설치
extensions-install-warn = 웹 사이트가 확장 기능을 설치하려고 할 때 경고
extensions-updates-heading = 확장 기능 업데이트
extensions-updates-wait = 확장 기능 업데이트를 설치하기 전에 기다릴 일수
extensions-updates-wait-description = 기다리는 동안 Mozilla가 유해한 업데이트를 막을 시간이 생겨, 그런 업데이트가 이 기기에 설치되지 않습니다.
extensions-empty-title = 아직 확장 기능 없음
extensions-empty-body = 설치한 확장 기능이 이 목록에 표시됩니다.
extensions-themes-empty-title = 아직 테마 없음
extensions-themes-empty-body = 설치한 테마가 이 목록에 표시됩니다.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = 파일에서 확장 기능 설치
# The kind of file that dialog lists.
extensions-file-picker-filter = 확장 기능

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = 제거
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = { $name } 제거
extensions-other-add = 추가
# The button while the extension is being added.
extensions-other-adding = 추가하는 중…
# The accessible name of extensions-other-add.
extensions-other-add-label = { $name } 추가
extensions-other-add-failed = { -brand-short-name }이 { $name } 항목을 추가하지 못했습니다. 인터넷 연결을 확인한 후 다시 시도하세요.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = { $name } 항목을 제거하시겠습니까?
extensions-remove-body = { -brand-short-name }이 { $name } 항목과 그 데이터를 이 기기에서 삭제합니다.
extensions-remove-confirm = 제거
# The status line once the extension or theme is gone.
extensions-removed = { $name } 제거됨.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = 확장 기능
# The tab's title while the page shows.
extensions-page-document-title = { $name } · 설정
# The heading of the page's first card.
extensions-page-general-card = 확장 기능
extensions-page-run = 이 확장 기능 실행
extensions-page-private = 사생활 보호 창에서 실행
extensions-page-private-description = { $name } 확장 기능이 사생활 보호 창에서 하는 일을 볼 수 있습니다
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = 안 함
extensions-page-private-never-description = 이 확장 기능은 사생활 보호 창에서 실행할 수 없습니다
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = 항상
extensions-page-private-always-description = { $name } 확장 기능은 사생활 보호 창에서 실행되어야 합니다
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = 실행할 Workspace
extensions-page-workspaces-description = { $name } 확장 기능은 켜 둔 Workspace에서만 탭의 페이지를 읽고 바꿀 수 있습니다
extensions-page-workspaces-all-on = 모두 켜기
extensions-page-workspaces-all-off = 모두 끄기
# The row that opens the extension's own settings.
extensions-page-options = 확장 기능 설정
extensions-page-options-open = 열기
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = 확장 기능 설정
extensions-page-options-show = 설정 표시
extensions-page-options-private = { $name } 확장 기능은 사생활 보호 창에서 실행할 수 없으므로, 사생활 보호 창이 아닌 창에서 설정을 열어야 확장 기능의 설정이 표시됩니다.
extensions-page-remove = { $name } 제거
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = 제거
extensions-page-remove-note = { $name } 확장 기능을 제거하면 확장 기능과 그 데이터가 이 기기에서 삭제됩니다.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = 이 확장 기능 자동 업데이트
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = 업데이트 대기 중
extensions-page-update-installs-on = { $version } 버전이 { $date }에 설치됩니다
extensions-page-update-failed = { -brand-short-name }이 업데이트를 설치하지 못했습니다. 나중에 다시 시도하세요.
extensions-page-update-now = 지금 업데이트
extensions-page-check = 이 확장 기능의 새 버전 찾기
extensions-page-check-now = 지금 확인
extensions-page-check-checking = 확인하는 중…
extensions-page-check-installed = { -brand-short-name }이 { $version } 버전을 설치했습니다
extensions-page-check-none = { $version } 버전이 최신입니다
extensions-page-check-failed = { -brand-short-name }이 업데이트를 확인하거나 설치하지 못했습니다. 나중에 다시 시도하세요.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = 제작자
extensions-page-fact-version = 버전
extensions-page-fact-updated = 최근 업데이트
extensions-page-fact-homepage = 홈페이지

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = 권한
# Under a permission the user can turn on or off.
extensions-page-permission-optional = 선택 사항
extensions-page-permissions-empty-title = 권한 없음
extensions-page-permissions-empty-body = { $name } 확장 기능은 요청하는 권한이 없습니다.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = { $name } 확장 기능이 실행되는 사이트
extensions-page-sites-every = 모든 사이트
extensions-page-sites-except = 다음을 제외한 모든 사이트
extensions-page-sites-only = 다음 사이트만
extensions-page-sites-private-note = 사생활 보호 창에서는 이 사이트 목록을 바꿀 수 없습니다.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = { $site } 제거
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = { $name } 확장 기능이 실행되는 사이트
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = { $name } 확장 기능이 실행되지 않는 사이트
extensions-page-sites-add = 추가
extensions-page-sites-invalid = wikipedia.org 같은 사이트를 입력하거나 주소를 붙여넣으세요.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = 이 확장 기능의 키보드 단축키
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = 변경
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = 없음
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = { $command } 명령의 새 단축키
extensions-shortcut-placeholder = 새 단축키를 누르세요
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name }이 { $shortcut } 단축키를 사용하고 있습니다
extensions-shortcut-used-by-extension = { $name } 확장 기능이 { $shortcut } 단축키를 사용하고 있습니다
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] ⌘, ⌥ 또는 ⌃ 키를 누른 채로 키를 누르세요
       *[other] Ctrl 또는 Alt 키를 누른 채로 키를 누르세요
    }
extensions-shortcut-invalid = { -brand-short-name }은 이 키를 단축키에 사용할 수 없습니다

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = 이동 경로
# The round back button's tooltip and accessible name.
extensions-addons-back = 설정으로 돌아가기
# The link to Settings, beside the back button.
extensions-addons-crumb = 설정
extensions-addons-source = { -brand-short-name }은 Mozilla의 부가 기능 카탈로그를 사용하므로, 부가 기능을 찾거나 설치하면 addons.mozilla.org가 열립니다.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = 이 Workspace에서는 { $name } 확장 기능을 사용할 수 없습니다
extensions-off-on-site = { $site }에서는 { $name } 확장 기능이 꺼져 있습니다

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } 확장 기능은 { -brand-short-name }에서 예상대로 작동하지 않을 수 있습니다. { $name } 확장 기능에는 현재 Workspace의 탭만 보입니다.
extensions-compat-remove = 제거
extensions-compat-keep = 유지

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = 다른 기기에는 있지만 이 기기에는 없는 확장 기능이 있습니다.
extensions-sync-notice-themes = 다른 기기에는 있지만 이 기기에는 없는 테마가 있습니다.
extensions-sync-notice-both = 다른 기기에는 있지만 이 기기에는 없는 확장 기능과 테마가 있습니다.
extensions-sync-notice-show-extensions = 확장 기능 보기
extensions-sync-notice-show-themes = 테마 보기
extensions-sync-notice-off = 다시 표시 안 함
extensions-sync-remove-title = { $name } 항목을 제거하시겠습니까?
extensions-sync-remove-body-extension = 모든 기기에서 제거하지 않으면 다른 기기에는 확장 기능이 그대로 남습니다.
extensions-sync-remove-warning-extension = 모든 기기에서 확장 기능을 제거하면 확장 기능의 동기화된 설정도 삭제됩니다.
extensions-sync-remove-body-theme = 모든 기기에서 제거하지 않으면 다른 기기에는 테마가 그대로 남습니다.
extensions-sync-remove-here = 이 기기에서 제거
extensions-sync-remove-everywhere = 모든 기기에서 제거

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } 확장 기능을 설치하지 못했습니다. 오프라인 상태입니다.
extensions-password-manager-install-failed-download = { $name } 확장 기능을 설치하지 못했습니다. 다운로드에 실패했습니다.
extensions-password-manager-try-again = 다시 시도

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = 앱에서 파일 › 가져오기(Windows와 Linux에서는 ⋯ › 가져오기)를 선택한 다음, 파일을 내보낸 브라우저를 선택하세요.
extensions-password-manager-import-bitwarden = 웹 보관함에서 도구 › 데이터 가져오기를 선택한 다음, 파일을 내보낸 브라우저를 형식으로 선택하세요.
extensions-password-manager-import-dashlane = Dashlane 웹 앱에서 데이터 가져오기를 선택하세요.
extensions-password-manager-import-icloud = 암호 앱에서 파일 › 파일에서 암호 가져오기…를 선택하세요.
extensions-password-manager-import-keepassxc = 데이터베이스 › 가져오기… › CSV를 선택한 다음, 열을 확인하세요.
extensions-password-manager-import-lastpass = 웹 보관함에서 고급 옵션 › 가져오기를 선택한 다음, 파일을 내보낸 브라우저를 선택하세요.
extensions-password-manager-import-nordpass = 설정 › 항목 가져오기를 선택한 다음, 파일을 내보낸 브라우저를 선택하세요.
extensions-password-manager-import-protonpass = 확장 기능에서 설정 › 가져오기를 선택한 다음, 파일을 내보낸 브라우저를 선택하세요.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = 설치된 확장 기능
extensions-install-file = 파일에서 설치…
extensions-find-more = 확장 기능 더 찾기
extensions-other-heading = 다른 기기에 있는 항목
extensions-other-note = { -brand-short-name }은 다른 기기의 확장 기능이나 테마를 이 기기에서 직접 추가할 때만 설치합니다.
extensions-themes-heading = 테마
extensions-themes-find-more = 테마 더 찾기
