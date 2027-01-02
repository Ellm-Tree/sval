# Korean glossary and style sheet

Rules and terms for translating Sval's UI into Korean (`ko`). Korean Sval
shows Mozilla's Korean for every Firefox message Sval left alone, so Sval's
own Korean uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/ko/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Korean keeps the short, direct sentences and
takes Mozilla's polite register.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Statements end in the formal polite "-습니다/-ㅂ니다"**, and an instruction ends in "-하세요". Never "-하십시오", never the plain "-한다", never banmal. Mozilla's files hold "하세요" about 640 times and "하십시오" 0 times. | "탭이 다시 열립니다." (`browser/browser/appmenu.ftl :: appmenu-nova-update-description`); "인터넷 연결을 확인하고 다시 시도하세요." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 2 | **No pronoun for "you".** Drop the subject. Where a noun is needed, write "사용자". Never "당신" or "귀하". "Your X" is plain "X", or "내 X" in a label. | "다른 기기의 탭 목록을 보려면 탭 동기화를 켜세요." (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`); "사용자가 { -brand-short-name }를 기본 브라우저로 설정할 수 있는지 제어합니다." (`browser/browser/policies/policies-descriptions.ftl :: policy-DefaultBrowserSettingEnabled`) |
| 3 | **A button, menu item or tooltip that names an action is a noun phrase ending in "-기" or an action noun**, object first: "탭 닫기", "링크 복사", "이름 변경". No "-하세요" on a button. | "탭 닫기" (`browser/browser/tabbrowser.ftl :: tabbrowser-menuitem-close-tab.label`); "링크를 새 탭에서 열기" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "확장 기능 제거" (`browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label`) |
| 4 | **A checkbox or switch label is a noun phrase** ending in a noun, "-기" or "사용/표시/허용": "입력할 때 맞춤법 검사". A description under it is a full "-습니다" sentence. | "하드웨어 가속이 가능하면 사용" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`); "부드러운 스크롤 사용" (same file `:: browsing-use-smooth-scrolling.label`) |
| 5 | **A question in a dialog title ends in "-하시겠습니까?"**. A lighter question the English asks ("Want to…?") may end in "-할까요?" only where "-하시겠습니까?" is too long for the place. | "탭 { $tabCount }개를 닫으시겠습니까?" (`browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-title`); "연결을 끊으시겠습니까?" (`browser/browser/sync.ftl :: sync-disconnect-dialog-title2`) |
| 6 | **Something in progress is "… 중…"**, with a space before "중". | "동기화 중…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "로드 중…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "다시 시작하는 중…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A short status is a nominal ending**: "-됨", "-함", "없음", "켜짐/꺼짐". A status that is a full sentence in English is a "-습니다" sentence. | "동기화 꺼짐" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "복사됨" (`browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label`); "열린 탭이 없음" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-notabs`) |
| 8 | **A failure is "…할 수 없습니다"** for what can't be done and "…하지 못했습니다" for what was tried and failed, with Sval as subject where the English has "{ -brand-short-name } couldn't …". "Something went wrong" is "문제가 발생했습니다." | "{ -brand-short-name }가 이 사이트에서 확인되지 않은 부가 기능을 설치하지 못하게 막았습니다." (`browser/browser/addonNotifications.ftl :: addon-install-error-not-signed`); "문제가 발생했습니다." (`toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title`) |
| 9 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "인쇄…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "페이지에서 찾기…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 10 | **Quotation marks are “…”** wherever the English has “…” or "…". Mozilla's newer files use the curly pair. Inner quotes are ‘…’. Never 「…」 or 《…》. | "“{ $label }” 그룹을 생성하고 탭 { $count }개를 추가했습니다." (`browser/browser/aiWindowContent.ftl :: smart-window-grouped-tabs-summary`); "“{ $query }” 검색어와 일치하는 탭 없음" (`toolkit/toolkit/about/aboutProcesses.ftl :: about-processes-search-no-results`) |
| 11 | **Western punctuation, half-width**: ". , ? ! : ( )". A colon has no space before it and one after. Lists use ", " and "및" or "와/과", never "・". | "쿠키 및 사이트 데이터" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 12 | **Keys keep their Latin names**: Ctrl, Shift, Alt, Enter, Esc, Del, Backspace, Tab, Home, joined with "+". "Space" is "스페이스바", arrow keys are "화살표 키". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_ESCAPE` |
| 13 | **On and off are "켜기/끄기" for the action and "켜짐/꺼짐" for the state.** In a sentence: "켜세요", "켜져 있습니다", "꺼져 있습니다". | "Sync 켜기…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "동기화 켜짐", "동기화 꺼짐" (`browser/browser/appmenu.ftl :: fxa-menu-sync-status-on`, `fxa-menu-sync-status-off`); "DNS over HTTPS가 꺼짐" (`browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`) |
| 14 | **A counted thing is noun, number, counter**: "탭 { $count }개", "{ $count }분 전", "기기 { $count }대", "{ $count }일". | "탭 { $tabCount }개 닫기" (`browser/browser/tabbrowser.ftl :: tabbrowser-close-tabs-button.tooltiptext`); "{ $minutes }분 전 업데이트됨" (`browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp`) |
| 15 | **No "죄송합니다" and no "-해 주세요"** unless the English says sorry or please. No exclamation mark unless the English has one. | Sval's English has "Please" once (`first-run-welcome-body`). |
| 16 | **Spacing**: "웹 사이트" is Mozilla's spelling, but Sval's "site" is plain "사이트". Write "사생활 보호 창", "주소 표시줄", "도구 모음", "확장 기능", "새로 고침", "다시 시작", "붙여넣기", "잘라내기", "바로 가기" as Mozilla spaces them. | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `toolkit/toolkit/global/textActions.ftl :: text-action-paste.label` |
| 17 | **A path through Settings keeps "›"** and Sval's own category names as translated: "설정 › 동기화 및 기기". A path through another product's menus uses the labels that product shows in Korean (see the comments in `export.ftl` and `import.ftl`). | Sval |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "그것", "해당", "이것" standing in for a device, folder,
Workspace or site; one main idea per sentence; no slogans; say what happens
and stop. Korean has no contractions, so the light tone comes from short
active sentences, "-할 수 있습니다" over "-하는 것이 가능합니다", and
everyday words: "쓰다/사용하다", "고르다/선택하다", "~하려면" for "to …".
Avoid translationese: no "~에 의해", no "~을 가지고 있습니다" for "has", no
stacked "~의 ~의".

## 2. Firefox terms

| English | Korean | Note | Citation |
|---|---|---|---|
| tab | 탭 | "새 탭", "탭 닫기", "열린 탭" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | 창 | "새 창" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window, Private Browsing | 사생활 보호 창, 사생활 보호 모드 | "새 사생활 보호 창", "사생활 보호 창에서" | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | 북마크 | For another browser's bookmarks and a bookmarks file. Sval's own are 즐겨찾기 (section 4). "북마크 파일 가져오기" | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | 북마크 도구 모음, 북마크 메뉴, 기타 북마크 | Folder names of an imported file | `browser/browser/browser.ftl :: bookmarks-toolbar-menu.label` |
| history | 기록 | "최근 기록 지우기…", "방문 기록" for browsing history, "방문 및 다운로드 기록" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | 탐색 데이터 | "탐색 데이터 지우기" | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | 다운로드 | Verb "다운로드하다" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | 확장 기능 | "확장 기능 관리", "확장 기능 제거" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-manage-extension.label` |
| add-on | 부가 기능 | Only where the English says add-on | `browser/browser/addonNotifications.ftl :: addon-install-error-not-signed` |
| theme | 테마 | Light is "밝게", dark is "어둡게". "Dark Mode" is "다크 모드". | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie, site data | 쿠키, 사이트 데이터 | "쿠키 및 사이트 데이터" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | 캐시 | "임시 캐시된 파일 및 페이지" | `browser/browser/sanitize.ftl :: item-cache.label` |
| saved form info | 저장된 양식 정보 | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | 추적기 | Tracking protection is "추적 방지". | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| fingerprinting, fingerprinter | 디지털 지문 수집, 디지털 지문 | "디지털 지문 수집 방지" for fingerprinting protection. A certificate's or key's fingerprint is "지문". | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | 광고 | "광고 { $ads }개 차단됨" | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | 권한 | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | 카메라, 마이크, 위치, 알림 | | `browser/chrome/browser/sitePermissions.properties :: permission.camera.label`, `permission.geo.label`, `permission.desktop-notification3.label` |
| autoplay | 자동 재생 | Sval's "Video and audio" is "동영상 및 오디오" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | 팝업 | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-only.label` |
| virtual reality | 가상 현실 | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| persistent storage | 영구 저장소 | A site's storage is "저장소" | `browser/chrome/browser/sitePermissions.properties :: permission.persistent-storage.label` |
| address bar | 주소 표시줄 | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | 주소 | Never "URL" where the English says address. "주소 입력" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | 검색 엔진 | "기본 검색 엔진" | `browser/browser/extensionsUI.ftl :: webext-default-search-description` |
| search | 검색 | "페이지에서 찾기" for find in page | `browser/browser/browser.ftl :: navbar-search.title` |
| search suggestions | 검색 제안 | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| keyword | 키워드 | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password | 비밀번호 | Never "암호" for a password. "암호화" is encryption. | `browser/browser/appmenu.ftl :: appmenuitem-passwords.label` |
| password manager | 비밀번호 관리자 | Also for the outside app (1Password, Bitwarden) Sval hands passwords to | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | 로그인, 로그아웃 | "로그인하다", "로그아웃됨" | `browser/browser/appmenu.ftl :: appmenu-nova-fxa-sign-in`; `browser/browser/preferences/preferences.ftl :: sync-sign-out2.label` |
| username | 사용자 이름 | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | 패스키 | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | 보안 키 | Its code is "PIN" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| sync | 동기화 | "지금 동기화", "동기화 중…". Mozilla's "Sync" in Latin is the Firefox service and is not used for Sval's. | `browser/browser/appmenu.ftl :: appmenuitem-fxa-toolbar-sync-now2`; `browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2` |
| device | 기기 | "이 기기", "다른 기기", "기기 관리". Counter "대". | `browser/browser/appmenu.ftl :: fxa-menu-manage-devices.label` |
| settings | 설정 | | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | 사이트 설정 | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | 사이트 | Sval's "site" and "website" are both "사이트". Mozilla writes both "사이트" and "웹 사이트". | `browser/browser/addonNotifications.ftl :: addon-install-error-not-signed` |
| page | 페이지 | "빈 페이지" for a blank page | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | 홈페이지 | Sval Home is "{ -brand-short-name } 홈", as "Firefox 홈". | `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | 링크 | "링크를 새 탭에서 열기", "링크 복사" | `browser/browser/browserContext.ftl :: main-context-menu-copy-link-simple.label` |
| pin (verb), unpin | 고정, 고정 해제 | "탭 고정", "탭 고정 해제", "도구 모음에 고정". Sval's noun is in section 3. | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | 키보드 단축키, 단축키 | Mozilla's "바로 가기" is the New Tab page's site tiles: don't use it for keys. | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | 도구 모음 | | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-pin-to-toolbar.label` |
| sidebar | 사이드바 | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | 메뉴, 컨텍스트 메뉴 | | `browser/browser/appmenu.ftl :: appmenu-menu-button-closed2.tooltiptext` |
| Picture-in-Picture | 화면 속 화면 | "화면 속 화면에서 보기" | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | 읽기 모드 | "읽기 모드 닫기" | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | 전체 화면 | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | 스크린샷 | | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | 확대/축소 | "확대", "축소", "실제 크기", "기본 확대/축소" | `browser/browser/appmenu.ftl :: appmenuitem-zoom.value`; `browser/browser/menubar.ftl :: menu-view-full-zoom-actual-size.label` |
| reload | 새로 고침 | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | 인쇄 | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | 번역 | "페이지 번역…" | `browser/browser/appmenu.ftl :: appmenuitem-translate.label` |
| clipboard | 클립보드 | | Mozilla uses it 19 times, e.g. `browser/browser/preferences/preferences.ftl` |
| folder | 폴더 | "새 폴더", "폴더에서 보기" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | 구분자 | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | 탭 그룹 | Sval's "group" alone is "그룹" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view | 분할 화면 | Sval's Split takes the same word (section 3) | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| inactive tabs | 비활성 탭 | Use "비활성" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | 최근에 닫은 탭 | "Reopen Closed Tab" is "닫은 탭 다시 열기" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | 음소거, 음소거 해제 | "탭 음소거" | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause (media) | 재생, 일시 정지 | A download pauses with "일시 중지" and resumes with "계속" | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.aria-label`; `browser/browser/downloads.ftl :: downloads-cmd-pause.label`, `downloads-cmd-resume.label` |
| default browser | 기본 브라우저 | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | 인증서 | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode | HTTPS 전용 모드 | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS over HTTPS | Sval's "Secure DNS" is "보안 DNS" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message` |
| proxy | 프록시 | | Mozilla uses it 33 times |
| deceptive site, malware | 가짜 사이트, 악성 소프트웨어 | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| Global Privacy Control, Do Not Track | unchanged | | `browser/browser/preferences/preferences.ftl :: global-privacy-control-search` |
| hardware acceleration | 하드웨어 가속 | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | 자동 스크롤, 부드러운 스크롤 | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary | 맞춤법, 사전 | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-dictionary` |
| font, language | 글꼴, 언어 | | Mozilla uses "글꼴" 17 times |
| developer tools | 개발자 도구 | "페이지 소스 보기", "검사" for Inspect | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode | 문제 해결 모드 | "문제 해결 정보" | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | 업데이트 | "업데이트 확인" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | 프로필 | | Mozilla uses it 227 times |
| feedback | 의견 | "의견 보내기" | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |
| your organization | 조직 | | `browser/browser/addonNotifications.ftl :: xpinstall-disabled-by-policy` |
| AI | AI | "AI 앱", "AI 에이전트" | Mozilla uses "AI" 122 times |
| Help, About | 도움말, { -brand-short-name } 정보 | | `browser/browser/appmenu.ftl :: appmenuitem-help.label`, `appmenu-about.label` |
| quit, restart | { -brand-short-name } 종료, { -brand-short-name } 다시 시작 | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | 이 사이트 기록 삭제… | Sval's "Forget this site" is "이 사이트 기록 삭제", "Forget { $site }?" is "{ $site } 사이트 기록을 삭제하시겠습니까?". Bare "Forget" on a button is "기록 삭제". | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage (of an extension) | 제작자, 버전, 최근 업데이트, 홈페이지 | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | 사생활 보호 창에서 실행 | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | 강조 표시, 주석 | Sval's Markup comment is "댓글" (section 3): a person's remark on a page, where pdf.js's "주석" is an annotation object. PDF strings keep "주석". | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label`, `pdfjs-comment-floating-button-label` |

### How Mozilla's Korean treats its own feature names

| Name | Mozilla's Korean | What it shows |
|---|---|---|
| Firefox View | Firefox View (`toolkit/toolkit/branding/brandings.ftl :: -firefoxview-brand-name`) | A branded feature keeps its English name, in Latin letters. |
| Firefox Home, Firefox Suggest | Firefox 홈, Firefox 제안 (`-firefox-home-brand-name`, `-firefox-suggest-brand-name`) | A descriptive name is translated and follows the brand after a space. |
| Picture-in-Picture, Split View, Reader View | 화면 속 화면, 분할 화면, 읽기 모드 | A generic feature is translated. |
| Sync | "Sync" as the service, "동기화" as what it does | Both forms exist. |

The pattern: a name that works as a brand stays in Latin letters, and a name
that describes what the feature does is translated. Korean UI mixes Latin
brand names into Hangul sentences freely, and the particle follows the
name's pronunciation.

## 3. Sval's own terms

A kept name is written exactly as the English writes it. The particle after
it follows how a Korean reader says it: the "Reads as" column.

| English | Korean | Reads as, particles | How it is used | Reason |
|---|---|---|---|---|
| Sval | Sval (`{ -brand-short-name }`) | 스발, final consonant ㄹ: 이/은/을/과/로 | Section 6, "The brand" | |
| Workspace | **Workspace** | 워크스페이스, vowel: 가/는/를/와/로 | "이 Workspace", "Workspace에서", "모든 Workspace", "새 Workspace". "Untitled Workspace" is "제목 없는 Workspace". No plural marker. | The product's central name. |
| Workspace panel | Workspace 패널 | | "Workspace 패널 숨기기", "Workspace 패널의 가장자리". "Panel" alone is "Workspace 패널" too. | "사이드바" is the sidebar beside the page. |
| Workspace switcher | Workspace 전환기 | | | |
| strip (Workspace strip) | Workspace 줄 | | "한 줄로 표시". A list row (a tab, a group, "rows of pins") is "행" or is left out. | |
| Peek | **Peek** | 피크, consonant: 이/은/을/과/으로 | "Peek에서 열기", "새 Peek 창", "사생활 보호 Peek", "비활성 Peek" | Brand-like. "미리 보기" is taken by previews. |
| Quick Peek | **Quick Peek** | 퀵 피크, consonant: 이/은/을/과/으로 | "링크를 Quick Peek으로 열기", "Quick Peek에서". Never shortened to "Peek", never a verb. | The two features must stay distinguishable. |
| Launcher | **런처** | | "런처 열기", "런처에서", "런처 섹션" | "런처" is an everyday Korean word for this kind of box, and Mozilla transliterates generic feature words. |
| Sval Commands | { -brand-short-name } 명령 | | "명령" for a command | |
| Markup | **마크업** | | "마크업 시작", "마크업 종료", "마크업 사이드바". "Mark up this page" is "이 페이지에 마크업". | Transliteration, as Korean writes the word. |
| Markup Note, note | 마크업 메모; 메모 | | "마크업 메모 { $count }개", "모든 마크업 메모 열기" | |
| to-do, comment, highlight | 할 일, 댓글, 강조 표시 | | "완료한 할 일", "완료로 표시", "다시 열기" | |
| Text, Element, Page (Markup tools) | 텍스트, 요소, 페이지 | | | |
| Colorshift | **Colorshift** | 컬러시프트, vowel: 가/는/를/와/로 | "이 사이트에 Colorshift가 있습니다", "아직 Colorshift 없음". The verb "Colorshift this site" is "이 사이트에 Colorshift 적용…". | A coined name. |
| Split, Split View | **분할 화면** | | "분할 화면 만들기…", "분할 화면에 추가", "분할 화면 해제" for Separate. The verb "split" is "분할하다". | Mozilla's own word for the same thing, and it reads naturally in every message. |
| pane | 화면 | | "화면을 왼쪽으로 이동", "화면 바꾸기", "왼쪽 화면" | What Korean browsers call one side of a split. |
| pin (noun), Pins | **핀** | | "핀 이름 변경", "핀 { $number }번으로 이동", "제목 없는 핀". Verbs from Mozilla: "고정", "고정 해제". "Pin to This Workspace" is "이 Workspace에 고정". | Mozilla has the verbs and no noun. The security key's code is "PIN". |
| pin folder | 핀 폴더 | | "새 핀 폴더…" | |
| saved page (of a pin) | 저장된 페이지 | | "저장된 페이지로 돌아가기" | |
| Favorites, favorite | **즐겨찾기** | | "즐겨찾기에 추가", "즐겨찾기에서 제거", "즐겨찾기 관리…", "즐겨찾기 { $count }개". See section 4. | Mozilla uses "즐겨찾기" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | 즐겨찾기 메뉴 | | | |
| Crosslink Sync | **Crosslink Sync** | 크로스링크 싱크, vowel: 가/는/를/와/로 | "Crosslink Sync 켜기", "Crosslink Sync로" | A brand name. |
| sync (Sval's) | 동기화 | | "동기화 및 기기", "동기화 중…", "지금 동기화", "동기화 중지" for Stop syncing. Status: "{ $count }분 전 동기화됨". | Mozilla's words. |
| sync folder, shared folder | 동기화 폴더 | | "The folder your devices share" is "기기들이 함께 쓰는 폴더". | |
| sync key | 동기화 키 | | "동기화 키 백업" | |
| backup key | 백업 키 | | "백업 키 입력" | |
| backup (of the Workspaces) | 백업 | | "백업에서 복원…" | Mozilla: "백업 파일:" (`browser/browser/backupSettings.ftl :: backup-file-path-label`). |
| code (Add a device) | 코드 | | "코드 입력…", "일회용 코드" | |
| fingerprint (of the sync key) | 지문 | | | Mozilla's word for a certificate's. |
| Isolated Workspace | 격리된 Workspace | | The tag "Isolated" is "격리됨". "Isolate Tab…" is "탭 격리…", "Stop isolating" is "격리 해제". | Mozilla: "교차 출처 격리됨" (`toolkit/toolkit/about/aboutProcesses.ftl :: about-processes-web-isolated-property-with-coop-coep`). |
| shared (Workspace), shared cookie jar | 공유 Workspace; 공유 쿠키 저장소 | | | |
| sign-ins | 로그인 상태; 로그인 | | "별도의 로그인 상태", "다른 Workspace의 로그인 상태". "Signed out" is "로그아웃됨". | Mozilla's "로그인 정보" is saved logins, which Sval doesn't keep. |
| agent | **에이전트** | | "AI 에이전트" on first mention in a section. "{ $agent } 에이전트가 …" | The word AI apps use in Korean. |
| agent Workspace | 에이전트 Workspace | | | |
| agent access | 에이전트 접근 | | "Tailscale을 통한 에이전트 접근" | Mozilla writes "접근" for access. |
| pair, unpair, paired | 페어링, 페어링 해제, 페어링됨 | | "페어링된 에이전트" | The usual Korean for pairing. |
| take control, give back, hand over | 제어권 가져오기, Workspace 돌려주기, 넘겨주기 | | "{ $agent } 에이전트가 이 Workspace를 제어하고 있습니다" | |
| site tools | 사이트 도구 | | "{ $site }의 도구" | |
| rule, site rule | 규칙, 사이트 규칙 | | | |
| Open pages, Make changes | 페이지 열기, 변경하기 | | | |
| tailnet | tailnet | | "내 tailnet에서" | Tailscale's own word. |
| Battery Saver | **배터리 절약 모드** | | "배터리 절약 모드 켜기" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | 보관; 보관된 탭; 보관 안 함 | | "탭 보관", "비활성 탭 보관" | |
| idle (tab, Peek) | 비활성 | | | Mozilla's "비활성 탭". |
| sleep, awake (tab) | 절전; 깨어 있음 | | "절전 상태로 전환", "절전 상태인 탭", "깨워 두기" for Keep Awake | Mozilla's "언로드" in about:processes is not Sval's term. |
| Satellite Feed | **Satellite Feed** | 새틀라이트 피드, vowel: 가/는/를/와/로 | "새 Satellite Feed" | A feature name, kept as the other brand-like names. |
| feed, post | 피드, 게시물 | | "피드 주소" | |
| pull request, merge request, issue | unchanged; issue is "이슈" in running text | | | Service terms. |
| Snip | **Snip** as the tool's name, "잘라 없애다" as the verb | 스닙, consonant | "Snip…", "없앨 부분을 클릭하세요", "잘라 없앴습니다." | "잘라내기" is Cut. |
| Remove from this site | 이 사이트에서 제거 | | "{ $site }에서 제거" | |
| element, removed elements | 요소, 제거된 요소 | | "제거 규칙" for removal rules | |
| Identify as Chrome | Chrome으로 표시 | | | |
| Copy Clean Address, clean address | 정리된 주소 복사, 정리된 주소 | | | Mozilla: "링크 정리 복사" (`browser/browser/browserContext.ftl :: main-context-menu-copy-clean-link.label`). |
| tracking parameters | 추적 매개변수 | | | |
| Sval Card, card | { -brand-short-name } 카드 | | "내 { -brand-short-name } 카드" | |
| Your devices, This device's name | 내 기기, 이 기기의 이름 | | | |
| Zero-G | Zero-G | 제로지, vowel | "Zero-G 켜기", "Zero-G 종료" | Brand name. |
| Link Docking, dock | 링크 도킹; 도킹 | | | |
| Home (Sval Home) | { -brand-short-name } 홈 | | | Mozilla's "Firefox 홈". |
| protections | 보호 기능 | | "이 사이트의 보호 기능", "모든 보호 기능 켜짐" | Mozilla: "강력한 보호 기능" (`browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`). |
| blocking; No, Balanced, Strict Blocking; Custom | 차단; 차단 안 함, 균형 차단, 엄격 차단; 사용자 지정 | | "Blocking level" is "차단 수준" | "엄격" and "사용자 지정" are Mozilla's (`preferences-etp-level-strict.label`, `preferences-contrast-control-custom.label`). |
| filter list, My filters | 필터 목록, 내 필터 | | | |
| trusted scriptlets | 신뢰할 수 있는 스크립틀릿 | | | |
| allowed domains | 허용된 도메인 | | | |
| fingerprinting exception | 디지털 지문 수집 방지 예외 | | | |
| notices | 안내 | | | "알림" is notifications. |
| prompt | 확인 창; "묻기" as the verb | | | |
| choices (for a site) | 설정 | | "{ $site }의 설정 제거" | |
| Drafts | 작성 중인 글 | | | |
| share (SMB) | 공유 폴더 | | | |
| keyring, Keychain, Credential Manager | 키링, 키체인, 자격 증명 관리자 | | | The names macOS, GNOME and Windows show in Korean. |
| release candidate | 릴리스 후보 | | | |
| Privacy Pass, Session Link | unchanged | | | The comments say so. |

## 4. Favorites and Mozilla's "북마크"

- Sval's English calls its own bookmarks Favorites, and the Korean calls
  them **즐겨찾기**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **북마크**:
  "북마크를 즐겨찾기로", "북마크 파일 가져오기…".
- The places Firefox built and Sval left alone still say "북마크" in
  Korean, as they say "Bookmarks" in English. 즐겨찾기 and 북마크 are the
  same objects there. Don't explain this in the UI, and don't write
  "즐겨찾기(북마크)".
- A bookmarklet is "북마클릿".

## 5. Recurring phrases

| English | Korean | Citation |
|---|---|---|
| on this device / this device | 이 기기에서 / 이 기기 | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices / another device | 다른 기기 / 다른 기기 | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| on all your devices / every device | 모든 기기에서 / 모든 기기 | Sval |
| Learn more | 더 알아보기 | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | 다시 시도 | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "…한 후 다시 시도하세요." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | 나중에 | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | 허용 / 허용 안 함 / 항상 허용 안 함 | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always deny | 거부 / 항상 거부 | Sval |
| Always allow / Allow Once / Allow for this visit | 항상 허용 / 한 번만 허용 / 이번 방문에만 허용 | "항상 … 허용" in `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember` |
| Block / Allowed / Blocked | 차단 / 허용 / 차단 (as a state: 허용됨 / 차단됨) | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | 확인 / 항상 확인 / 먼저 확인 | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember | 기억하기 | `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save / Close | 취소 / 확인 / 완료 / 저장 / 닫기 | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | 닫기 | Sval |
| Remove / Delete | 제거 / 삭제 | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | 지우기 | `browser/browser/customkeys.ftl :: customkeys-clear` |
| Add / Edit / Rename / Change… | 추가 / 편집 / 이름 변경 / 변경… | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Choose… | 선택… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open in New Tab / New Window / New Private Window | 열기 / 새 탭에서 열기 / 새 창에서 열기 / 새 사생활 보호 창에서 열기 | `browser/browser/places.ftl :: places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Open All | 모두 열기 | "모두 탭에서 열기" in `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue / Next / Skip | 뒤로 / 계속 / 다음 / 건너뛰기 | `browser/browser/sync.ftl :: sync-setup-verify-continue`; `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label` |
| Undo / Redo | 실행 취소 / 다시 실행 | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "이 작업은 되돌릴 수 없습니다." or "…은 되돌릴 수 없습니다." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning2` |
| Cut / Copy / Paste / Select All | 잘라내기 / 복사 / 붙여넣기 / 모두 선택 | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label`, `text-action-paste.label`, `text-action-select-all.label` |
| Copied | 복사됨 | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Show / Hide | 표시 / 숨기기 | `browser/browser/menubar.ftl :: menu-application-hide-this.label` |
| Show { $count } more | { $count }개 더 보기 | "탭 더보기" in `browser/browser/appmenu.ftl :: appmenu-remote-tabs-showmore.label` |
| Turn on / Turn off; On / Off | 켜기 / 끄기; 켜짐 / 꺼짐 | rule 13 |
| Default / Custom / None | 기본값 / 사용자 지정 / 없음 | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-custom.label`; `browser/browser/preferences/fonts.ftl :: fonts-minsize-none.label` |
| Always / Never | 항상 / 안 함 | Sval |
| Yes / No | 예 / 아니요 | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label`, `webext-default-search-no.label` |
| Reset / Restore / Restart | 재설정 / 복원 / 다시 시작 | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button` |
| Import / Export… / Send | 가져오기 / 내보내기… / 보내기 | `browser/browser/placesPrompts.ftl :: places-bookmarks-import`, `places-bookmarks-export` |
| Loading… / Syncing… | 로드 중… / 동기화 중… | rule 6 |
| this site / on this site / every site | 이 사이트 / 이 사이트에서 / 모든 사이트 | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| for { $site } / on { $site } | { $site }에 대해, { $site }의 / { $site }에서 | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| this page / in private windows | 이 페이지 / 사생활 보호 창에서 | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| this Workspace / every Workspace / All Workspaces | 이 Workspace / 모든 Workspace / 모든 Workspace | Sval |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name }이 …하지 못했습니다." | rule 8 |
| Check your internet connection | 인터넷 연결을 확인하세요 | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Untitled … | 제목 없는 … / 제목 없음 | "페이지 제목 없음:" in `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | { $count }분 전 | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | 오늘 / 어제 | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | 외 { $count }개 | Sval |
| Welcome to { -brand-short-name } | { -brand-short-name }에 오신 것을 환영합니다 | Sval |
| Send Feedback… | 의견 보내기… | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |

**The kind of device.** Write "이 기기", "다른 기기". Never write "컴퓨터",
"PC", "휴대폰", "스마트폰" or "태블릿". A platform's name stays only where
the English names something of the platform's own, such as Finder, the
Keychain or a key.

## 6. Fluent mechanics for Korean

### What stays exactly as it is

Message ids, attribute names, variables `{ $name }`, selector keys
(`[macos]`, `[allow]`, `[0]`, `[1]`…), terms and message references,
`PLATFORM()`, literals such as `{ " " }`, the `<kbd>` tag, the separators
" · " and "›", symbols such as ⋮ ⋯ ☰ ⌘ ⌥, every product, company and
service name, and technical tokens (MCP, JSON, HTML, CSV, RSS, SMB, DNS,
HTTPS, PDF, WebGL, `about:config`, `sval-mcp`, example hosts and codes,
filter syntax, token scopes). Comments stay in English.

### What is translated though it looks fixed

- **Access keys** stay the Latin letter the English has. Mozilla's Korean
  keeps Latin access keys that do not occur in the label: "새 탭" with
  `.accesskey = T` (`browser/browser/menubar.ftl :: menu-file-new-tab`).
- **Search keywords** (`…-keywords`, the Launcher's `…-synonyms`) are
  matched, never shown. Write the Korean words a user would type and keep
  the English ones a Korean user also types ("pdf", "url", "tab", "dark
  mode"). Include a kept feature name in both scripts: "workspace,
  워크스페이스".
- **Sample content** in first run's pictures is localised freely. Keep
  `first-run-scene-launcher-query` inside the titles and suggestions it
  must match.

### Plurals

Korean has one CLDR plural category, `other`. A selector on a number keeps
only `*[other]`, plus every exact-number key the English has (`[0]`,
`[1]`). Where the English `[one]` variant says something different from
"1 of them" (such as "this tab"), the Korean uses the exact key `[1]`, as
Mozilla does (`browser/browser/menubar.ftl :: menu-file-close-tab.label`).
Nouns take no plural marker: "탭 { $count }개", never "탭들".

### Particles and inserted variables

A particle depends on whether the word before it ends in a consonant, and a
variable's last sound is unknown.

- **Put a generic noun after the variable** and attach the particle to the
  noun, as Mozilla does: "{ $site } 사이트가", "“{ $name }” 그룹을",
  "{ $name } 확장 기능이", "{ $agent } 에이전트가", "“{ $name }”
  Workspace를" (`toolkit/toolkit/global/handlerDialog.ftl ::
  permission-dialog-remember`; `browser/browser/extensionsUI.ftl ::
  webext-default-search-description`).
- **Particles with one form need no noun**: "에", "에서", "의", "도",
  "만", "부터", "까지", "에게": "{ $site }에서", "{ $site }의 도구".
- **Where no noun fits, write both forms** in Mozilla's order: "을(를)",
  "이(가)", "은(는)", "와(과)", "(으)로": "{ $newEngine }(으)로"
  (`browser/browser/extensionsUI.ftl :: webext-default-search-description`).
  Keep these rare.
- **Sentence fragments joined in code** (`agents-rule-can-*`, the `-first`
  and `-later` pairs, `site-scope-kind-*`): translate each fragment so it
  fits its frame. Korean has no capitals, so a `-first` and `-later` pair
  is the same text unless the grammar around it differs.
- **Word order**: the verb goes last, so a variable that ends the English
  sentence moves inside the Korean one. A frame such as "The agent can
  { $can }." becomes "에이전트는 { $can } 수 있습니다." with each fragment
  ending in the "-ㄹ" form of its verb, or a noun list with "가능:".
  Check each frame in the code before choosing.

### The brand

`{ -brand-short-name }` is "Sval", read "스발", which ends in the consonant
ㄹ. Sval's own messages write "{ -brand-short-name }이", "은", "을", "과",
and "{ -brand-short-name }로" (ㄹ takes "로"). Mozilla's unchanged messages
were written for "Firefox" and show "Sval가/는/를": those are Mozilla's
files and stay. Compounds follow the brand after a space:
"{ -brand-short-name } 카드", "{ -brand-short-name } 홈",
"{ -brand-short-name } 명령", "{ -brand-short-name } 정보".
`l10n/ko/brand.ftl` repeats the English values unchanged.

### Length

Korean labels run about as long as English ones or shorter. In the
Workspace panel's rows, menu items and the address bar's buttons, drop
particles where a label reads well without them ("탭 닫기", never "탭을
닫기"), and never abbreviate a word to make it fit.
