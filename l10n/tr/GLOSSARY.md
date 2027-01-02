# Turkish glossary and style sheet

Rules and terms for translating Sval's UI into Turkish (`tr`). Turkish Sval
shows Mozilla's Turkish for every Firefox message Sval left alone, so Sval's
own Turkish uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/tr/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Turkish keeps the short, direct sentences and
takes Mozilla's two registers: "siz" in sentences, the bare imperative on
controls.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "siz" in every sentence**: "-ınız", "-abilirsiniz", imperative "-ın/-in". Never "sen" in a sentence. | "İnternet bağlantınızı kontrol edip yeniden deneyin." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Diğer cihazlarınızdaki sekmeleri burada görmek ister misiniz?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is the bare imperative (second person singular), object first, verb last.** A definite object takes the accusative. | "Sekmeyi kapat" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Yeni sekmede aç" (`browser/browser/browser.ftl :: urlbar-view-context-menu-open-in-tab.label`); "Mümkün olduğunda donanım ivmelenmesini kullan" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`); "Şimdi eşitle" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-toolbar-sync-now2`) |
| 3 | **An instruction in a sentence is the "siz" imperative.** Two steps join with "-ıp/-ip". | "Etkinleştir düğmesine tıklayıp yeniden deneyin." (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`); "Seçmek için Tab tuşuna basın:" (`browser/browser/browser.ftl :: press-tab-label`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on proper names only. | "Yeni gizli pencere" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Son kapatılan sekmeyi yeniden aç" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Çerezleri ve site verilerini temizle" (`browser/browser/pageInfo.ftl :: security-view-privacy-clearsitedata.label`) |
| 5 | **A question in a dialog title is the third-person "-sın mı?" form**, with the thing as subject. No "emin misiniz" where the English has no "Are you sure". | "{ $host } eklenti yükleyebilsin mi?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "{ -brand-short-name } varsayılan tarayıcınız olarak ayarlansın mı?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-notification-message`); "Hesabınızdan çıkış yapılsın mı?" (`browser/browser/sync.ftl :: fxa-signout-dialog-title2`) |
| 6 | **Something in progress is "-ıyor…".** | "Yükleniyor…" (`browser/browser/newtab/newtab.ftl :: newtab-discovery-empty-section-topstories-loading`); "Eşitleniyor…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Yeniden başlatılıyor…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is the passive "-emedi/-amadı" with the thing as subject**, or the active "-emedi" with Sval as subject where the English has "{ -brand-short-name } couldn't …". | "Diller yüklenemedi." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`); "{ -brand-shorter-name } otomatik olarak güncellenemedi." (`browser/browser/appMenuNotifications.ftl :: appmenu-update-manual-message2`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Yazdır…" (`browser/browser/appmenu.ftl :: appmenuitem-print.label`); "Sayfada bul…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 9 | **Quotation marks are “…”** wherever the English has “…” or "…". Mozilla's newer Turkish files use them. The apostrophe before a suffix is "’". | "“{ $query }” için sonuç yok" (`browser/browser/firefoxView.ftl :: firefoxview-search-results-empty`); "Finder’da göster" (`browser/browser/downloads.ftl :: downloads-cmd-show-menuitem-2.label`) |
| 10 | **Keys keep their keyboard names:** Ctrl, Shift, Alt, Enter, Esc, Del, Tab, Backspace, Home, End, Page Up, joined with "+". Arrows are "Yukarı Ok", "Sol Ok", the space bar is "Boşluk". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. A key in a sentence is "Tab tuşu". | "Ctrl+Shift+1" (`browser/browser/appmenu.ftl :: profiler-popup-start-shortcut`); `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`; `toolkit/chrome/global/keys.properties :: VK_UP`, `VK_DELETE` |
| 11 | **On and off are "aç/kapat" for the action and "açık/kapalı" for the state.** "Etkinleştir/devre dışı bırak" is for a feature the text says is enabled or disabled. | "Eşitlemeyi aç…" (`browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync.label`); "Kapat" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`); "Açık" (`toolkit/toolkit/about/aboutAddons.ftl :: detail-update-automatic.label`); "Kapalı" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 12 | **No "lütfen"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 13 | **A path through Settings keeps "›"** and Sval's category names as translated: "Ayarlar › Eşitleme ve cihazlar". A path through another product's menus uses the labels that product shows in Turkish. | Sval |
| 14 | **A comma follows a long subject**, and always the brand as subject of a full sentence, as Mozilla does. | "{ -brand-short-name }, sekme gruplarınıza isim önermek için bunu kullanır" (`toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-smart-tab-topic-engine`) |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "o/bu/bunlar" standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; no dash asides; say what
happens and stop. Turkish has no contractions, so the light tone comes from
short active sentences and everyday words: "kullan" over "kullanım sağla",
"-abilirsiniz" over "mümkündür".

## 2. Firefox terms

| English | Turkish | Note | Citation |
|---|---|---|---|
| tab | sekme | "Yeni sekme", "Sekmeyi kapat" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | pencere | "Yeni pencere" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | gizli pencere | "Yeni gizli pencere", "gizli pencerelerde". Private Browsing is "Gizli Gezinti". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | yer imi | For another browser's bookmarks and a bookmarks file. Sval's own are Favoriler (section 4). "yer imi dosyası" | `browser/browser/browser.ftl :: bookmarks-sidebar-content.aria-label`; `browser/browser/placesPrompts.ftl :: places-bookmarks-export` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Yer imleri araç çubuğu, Yer imleri menüsü, Diğer yer imleri | | `browser/browser/browser.ftl :: bookmarks-menu-button.label`, `bookmarks-other-bookmarks-menu.label` |
| history | geçmiş | "Yakın geçmişi temizle…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing data | gezinti verileri | | `browser/browser/sanitize.ftl :: sanitize-dialog-title2.title` |
| download, Downloads | indirme (one download), İndirilenler (the list); verb "indir" | "Tüm indirmeleri göster" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label`; `browser/browser/downloads.ftl :: downloads-history.label` |
| extension | uzantı | | `browser/browser/addonNotifications.ftl :: webext-imported-addons` |
| add-on | eklenti | Only where the English says add-on | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-header` |
| theme | tema | Light is "Açık", dark is "Koyu", automatic is "Sistem" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie, site data | çerez, site verileri | "Çerezler ve site verileri" | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cookies` |
| cache | önbellek | "Önbelleğe alınmış dosyalar ve sayfalar" | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | takip kodu | Tracking is "takip", "izlenme". | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| fingerprinter, fingerprinting | parmak izi toplayıcı, parmak izi (toplama) | "parmak izi koruması". A key's fingerprint is "parmak izi" too. | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label`, `preferences-etp-rfp-warning-message.message` |
| ad | reklam | | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | izin | | `browser/browser/pageInfo.ftl :: perm-tab.label` |
| camera, microphone, location, notifications | kamera, mikrofon, konum, bildirimler | | `browser/browser/webrtcIndicator.ftl :: webrtc-item-camera`; `browser/browser/preferences/preferences.ftl :: permissions-notification2.label` |
| autoplay | otomatik oynatma | Sval's "Video and audio" is "Video ve ses" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | açılır pencere | | `browser/browser/browser.ftl :: popups-infobar-allow2.label` |
| virtual reality | sanal gerçeklik | | `browser/browser/browser.ftl :: urlbar-xr-notification-anchor.tooltiptext` |
| storage | depolama; kalıcı depolama alanı | | `browser/browser/browser.ftl :: urlbar-persistent-storage-notification-anchor.tooltiptext` |
| address bar, address | adres çubuğu, adres | Never "URL" where the English says address | `browser/browser/browser.ftl :: urlbar-result-action-tabtosearch-web`; `browser/browser/aboutPrivateBrowsing.ftl :: about-private-browsing-handoff-no-engine.title` |
| search engine | arama motoru | "Varsayılan arama motoru" | `browser/browser/browser.ftl :: search-one-offs-context-set-as-default.label` |
| search | Ara (button), arama (noun), "arama yapın" in a sentence | | `browser/browser/browser.ftl :: navbar-search.title` |
| search suggestions | arama önerileri | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-option.label` |
| keyword | anahtar kelime | | `browser/browser/search.ftl :: add-engine-keyword2` |
| password, password manager | parola, parola yöneticisi | Never "şifre" | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label`; `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | giriş yap, çıkış yap | | `browser/browser/appmenu.ftl :: appmenu-fxa-signed-in-label`; `browser/browser/sync.ftl :: fxa-signout-dialog2-button` |
| username | kullanıcı adı | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey, security key | geçiş anahtarı, güvenlik anahtarı | The code is "PIN" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label`, `webauthn-register-direct-prompt` |
| sync | eşitleme; verb "eşitle" | "Eşitleniyor…", "Şimdi eşitle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label` |
| device | cihaz | "bu cihazda", "Cihazları yönet…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | ayarlar | one setting is "ayar" | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | site ayarları | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | site; "web sitesi" where the English says website | | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label`; `browser/browser/places.ftl :: places-forget-domain-data.label` |
| page | sayfa | | `browser/browser/appmenu.ftl :: appmenuitem-find-in-page.label` |
| home page, Home | giriş sayfası; Başlangıç | Sval Home is "{ -brand-short-name } Başlangıç", as "Firefox Başlangıç" | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label`; `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | bağlantı | "Bağlantıyı kopyala" | `browser/browser/browserContext.ftl :: main-context-menu-copy-link-simple.label` |
| pin (verb), unpin | sabitle; sabitlemeyi kaldır | "Sekmeyi sabitle", "Sabitlendi". Mozilla's "Normal sekmeye dönüştür" fits only a tab. | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`; `browser/browser/confirmationHints.ftl :: confirmation-hint-pin-tab` |
| keyboard shortcut | klavye kısayolu; "kısayol" | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | araç çubuğu | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | kenar çubuğu | The sidebar beside the page. Not the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | menü, sağ tıklama menüsü | | `browser/browser/newtab/newtab.ftl :: newtab-menu-content-tooltip.aria-label` |
| Picture-in-Picture | görüntü içinde görüntü | | `browser/browser/customkeys.ftl :: customkeys-view-picture-in-picture` |
| Reader View | Okuyucu Görünümü | | `browser/browser/browser.ftl :: reader-view-enter-button.aria-label` |
| full screen | tam ekran | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | ekran görüntüsü | "Ekran görüntüsü al" | `browser/browser/browser.ftl :: quickactions-screenshot3` |
| zoom | yakınlaştırma; Yakınlaştır, Uzaklaştır | | `browser/browser/appmenu.ftl :: appmenuitem-zoom.value` |
| reload | Tazele | | `browser/browser/browserContext.ftl :: main-context-menu-reload.aria-label` |
| print | Yazdır | | `browser/browser/appmenu.ftl :: appmenuitem-print.label` |
| translate | çevir | | `browser/browser/appmenu.ftl :: appmenuitem-translate.label` |
| clipboard | pano | | `browser/browser/browser.ftl :: qrcode-copy-success.message` |
| folder | klasör | "Yeni klasör", "Klasörde göster" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label` |
| tab group | sekme grubu | Sval's "group" alone is "grup" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-smart-tab-topic-engine` |
| split view | ayrık görünüm (Mozilla's) | Sval's Split is in section 3 | `browser/browser/browser.ftl :: urlbar-split-view-button.tooltiptext` |
| inactive tabs | pasif sekmeler | "pasif" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Son kapatılan sekmeler | "Son kapatılan sekmeyi yeniden aç" | `browser/browser/appmenu.ftl :: appmenu-recently-closed-tabs.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Sekmenin sesini kapat, Sekmenin sesini aç; media "Sesi kapat", "Sesi aç" | | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-mute-tab`; `browser/browser/browserContext.ftl :: main-context-menu-media-unmute.label` |
| play, pause, resume | Oynat, Duraklat, Devam et | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | varsayılan tarayıcı | | `browser/browser/defaultBrowserNotification.ftl :: default-browser-notification-message` |
| certificate | sertifika | | `browser/browser/pageInfo.ftl :: security-view.label` |
| HTTPS-Only Mode | Yalnızca HTTPS modu | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | HTTPS üzerinden DNS | Sval's "Secure DNS" is "Güvenli DNS" | `browser/browser/preferences/connection.ftl :: connection-dns-over-https-url-custom.tooltiptext` |
| proxy | vekil sunucu | | `browser/browser/preferences/connection.ftl :: connection-proxy-option-no.label` |
| deceptive site, malware | aldatıcı site, kötü amaçlı yazılım | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label`; `browser/browser/safebrowsing/blockedSite.ftl :: safeb-blocked-harmful-page-title` |
| Global Privacy Control, Do Not Track | unchanged | | `browser/browser/preferences/preferences.ftl :: global-privacy-control-search` |
| hardware acceleration | donanım ivmelenmesi | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| DRM | DRM | "DRM yazılımı" | `browser/browser/browser.ftl :: urlbar-eme-notification-anchor.tooltiptext` |
| autoscrolling, smooth scrolling | otomatik kaydırma, akıcı kaydırma | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary | yazım denetimi, sözlük | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label`, `spellcheck-download-dictionaries.label` |
| font | yazı tipi | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| language | dil | | `browser/browser/translations.ftl :: translations-settings-languages-column.label` |
| developer tools, Web Console | geliştirici araçları, Web konsolu | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | sayfa kaynağı, Denetle | | `browser/browser/browser.ftl :: quickactions-viewsource2`; `browser/browser/browserContext.ftl :: main-context-menu-inspect.label` |
| Troubleshoot Mode, troubleshooting information | Sorun giderme modu, Sorun giderme bilgileri | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label`; `toolkit/toolkit/about/aboutSupport.ftl :: page-title` |
| update | güncelleme | "Güncellemeleri denetle" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| feedback | geri bildirim | "Geri bildirim gönder" | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |
| crash report | çökme raporu | | `browser/browser/aboutTabCrashed.ftl :: crashed-send-report-2` |
| your organization | kuruluşunuz | | `browser/browser/aboutDialog.ftl :: update-policy-disabled` |
| AI | yapay zekâ | "yapay zekâ uygulaması" | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-new-alt-text-ai-model-downloading-progress` |
| General, Help, About | Genel, Yardım, { -brand-short-name } hakkında | | `browser/browser/pageInfo.ftl :: general-tab.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | { -brand-short-name } uygulamasından çık; Yeniden başlat | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| Forget About This Site… | Bu siteyi unut… | "{ $site } unutulsun mu?" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, last updated, homepage (extension) | Geliştiren, Son güncelleme, Ana sayfa | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `detail-home.label` |
| run in private windows | gizli pencerelerde çalış | | `browser/browser/browser.ftl :: popup-notification-addon-privatebrowsing-checkbox2.label` |
| highlight, comment | vurgu (verb vurgula), yorum | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button.title`, `pdfjs-comment-floating-button.title` |
| exceptions | istisnalar | | `browser/browser/preferences/permissions.ftl :: permissions-window2.title` |

### How Mozilla's Turkish treats its own feature names

| Name | Mozilla's Turkish | What it shows |
|---|---|---|
| Firefox View | Firefox View (`toolkit/toolkit/branding/brandings.ftl :: -firefoxview-brand-name`) | A branded feature keeps its English name. |
| Firefox Home, Firefox Suggest | Firefox Başlangıç, Firefox Önerileri (`-firefox-home-brand-name`, `-firefox-suggest-brand-name`) | A descriptive name is translated after the brand. |
| Picture-in-Picture, Split View | görüntü içinde görüntü, ayrık görünüm | A generic feature is translated. |
| Global Privacy Control | unchanged | A standard's name stays. |

The pattern: a name that works as a brand stays English, and a name that
describes what the feature does is translated.

## 3. Sval's own terms

A kept English name keeps its capital and takes Turkish suffixes after an
apostrophe ("’"), by the way the word is said: Workspace’i, Workspace’e,
Workspace’te, Workspace’ten, Workspace’in, Workspace’ler. Inside a noun
compound the head word carries the ending and the name takes none:
"Workspace paneli", "Peek penceresi".

| English | Turkish | How it inflects and compounds | Reason |
|---|---|---|---|
| Workspace | **Workspace** | "bu Workspace", "bu Workspace’te", "Workspace’i sil", "tüm Workspace’ler", "Workspace’lerinizi". "Workspace adı", "Workspace rengi". "Untitled Workspace" is "Adsız Workspace". | The product's central name. "Çalışma alanı" is long and says "work" about a Workspace named Home. |
| Workspace panel | **Workspace paneli** | "Workspace panelini gizle", "Workspace panelinde" | "Kenar çubuğu" is the sidebar beside the page. Mozilla uses "panel" for its own panels. |
| Workspace switcher | Workspace değiştirici | | |
| strip (Workspace strip) | şerit (Workspace şeridi) | A list row is "satır". | |
| Peek | Peek | "Peek’te aç", "Yeni Peek penceresi", "gizli Peek", "pasif Peek’ler" | Brand-like name. "Önizleme" is tab and print preview. |
| Quick Peek | Quick Peek | "Bağlantıyı Quick Peek’te aç". Never shortened to Peek, never a verb. | Same. |
| Launcher | Launcher | "Launcher’ı aç", "Launcher’da" | Feature name used in the docs. |
| Sval Commands | { -brand-short-name } komutları | command is "komut" | Descriptive. |
| Markup | **Markup** | "Markup’ı başlat", "Markup’tan çık", "Markup kenar çubuğu". The verb "mark up" is "Markup ekle". | Feature name. |
| Markup Note, note | Markup notu; not | "{ $count } Markup notu" | |
| to-do, comment, highlight | yapılacak, yorum, vurgu | "Tamamlanan yapılacaklar", "Tamamlandı olarak işaretle", "Yeniden aç" | |
| Text, Element, Page (Markup tools) | Metin, Öğe, Sayfa | | |
| Colorshift | Colorshift | "Bu sitede Colorshift var", "Bu siteye Colorshift uygula…" | Coined name. |
| Split | **Split** | "Split oluştur…", "Split’e ekle", "Split’te", "Split’i ayır". The verb "split" is "böl". | Short, consistent with the other kept names. Mozilla's own feature is "ayrık görünüm". |
| Split View | Split görünümü | | |
| pane | bölme | "Bölmeyi sola taşı", "Bölmeleri değiştir" | |
| pin (noun) | **pin** | A common noun, lowercase in a sentence, suffixes with no apostrophe: "pini yeniden adlandır", "pinler", "{ $number }. pine git", "Adsız pin". Verbs are Mozilla's: "sabitle", "sabitlemeyi kaldır". "Pin to This Workspace" is "Bu Workspace’e sabitle". | Mozilla has the verb and no noun for Sval's object. The security key's code is "PIN", all capitals. |
| pin folder | pin klasörü | | |
| saved page (of a pin) | kayıtlı sayfa | "Kayıtlı sayfaya dön" | |
| Favorites, favorite | **Favoriler, favori** | "Favorilere ekle", "Favorilerden kaldır", "Favorileri yönet…". See section 4. | Mirrors the English choice. Mozilla's "Sık kullanılanlar" names Internet Explorer's and Edge's (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`) and is too long for a menu title. |
| Favorites menu | Favoriler menüsü | | |
| Crosslink Sync | Crosslink Sync | No suffix on the name: "Crosslink Sync özelliği", "Crosslink Sync ile", "Crosslink Sync’i aç". | Brand name. |
| sync (Sval's) | eşitleme; eşitle | "Eşitleme ve cihazlar", "Eşitleniyor…", "Şimdi eşitle", "Eşitlemeyi durdur" | Mozilla's words. |
| sync folder, shared folder | eşitleme klasörü; ortak klasör | "The folder your devices share" is "cihazlarınızın ortak kullandığı klasör". | |
| sync key | eşitleme anahtarı | | |
| backup key | yedek anahtarı | | |
| backup (of the Workspaces) | yedek; verb "yedekle" | "Yedekten geri yükle…" | `browser/browser/places.ftl :: places-maintenance-button.tooltiptext` |
| code (Add a device) | kod | "Kodu gir…", "Tek kullanımlık kod" | |
| Isolated Workspace | yalıtılmış Workspace | Tag "Isolated" is "Yalıtılmış". "Isolate Tab…" is "Sekmeyi yalıt…", "Stop isolating" is "Yalıtımı kaldır". | Mozilla's "izole et" is for cookies. "Yalıt" is the plain Turkish word. |
| shared (Workspace), shared cookie jar | ortak Workspace; ortak çerez deposu | | |
| sign-ins | oturumlar | "kendi oturumları", "diğer Workspace’lerdeki oturumlarınız". "Signed out" is "Oturum kapalı". | Mozilla: "Etkin oturumlar" (`browser/browser/sanitize.ftl :: item-active-logins.label`). |
| agent | **ajan** | "ajanı durdur", "ajana izin ver", "ajanlar". First mention in a section: "yapay zekâ ajanı". | The word Turkish AI writing uses. |
| agent Workspace | ajan Workspace’i | | |
| agent access | ajan erişimi | | |
| pair, unpair, paired | eşleştir, eşleştirmeyi kaldır, eşleştirilmiş | | The usual Turkish for pairing devices. |
| take control, give back, hand over | kontrolü al, geri ver, devret | | |
| site tools | site araçları | | |
| rule, site rule | kural, site kuralı | | |
| Open pages, Make changes | Sayfa açma, Değişiklik yapma | | |
| tailnet | tailnet | | Tailscale's own word. |
| Battery Saver | **Pil tasarrufu** | "Pil tasarrufunu aç" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | arşivle; Arşivlenen sekmeler; Asla arşivleme; "Arşiv" | | |
| idle (tab, Peek) | pasif | | Mozilla's "Pasif sekmeler". |
| sleep, awake (tab) | uyku; uyut, uyanık tut | "Sekmeyi uyut", "Uyuyan sekme" | |
| Satellite Feed | **Satellite Feed** | "Yeni Satellite Feed", "Satellite Feed’ler" | Kept, like the other branded features. |
| feed, post | akış, gönderi | "akış adresi" | |
| pull request, merge request, issue | unchanged | | Service terms. |
| Snip | **Snip** as the tool's name, "kesip at" as the verb | "Snip…", "Kesilip atıldı." | "Kes" is Cut. |
| Remove from this site | Bu siteden kaldır | | |
| element, removed elements | öğe, kaldırılan öğeler | | |
| Identify as Chrome | Chrome olarak tanıt | | |
| Copy Clean Address | Temiz adresi kopyala | | |
| tracking parameters | takip parametreleri | | |
| Sval Card, card | { -brand-short-name } kartı, kart | | |
| Zero-G | Zero-G | "Zero-G’yi aç" | Brand name. |
| Link Docking, dock | Link Docking; "yönlendir" | "bir sitenin bağlantılarını bir Workspace’e yönlendir" | Kept name, plain verb. "Bağla" would sit badly beside "bağlantı". |
| protections | korumalar | "Bu site için korumalar" | |
| blocking; No, Balanced, Strict Blocking; Custom | engelleme; Engelleme yok, Dengeli engelleme, Sıkı engelleme; Özel | "engelleme düzeyi" | "Sıkı", "Özel": `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.label`; `browser/browser/preferences/connection.ftl :: connection-dns-over-https-url-custom.label` |
| filter list, My filters | filtre listesi, Filtrelerim | | |
| trusted scriptlets | güvenilir scriptlet’ler | | uBlock Origin's term. |
| allowed domains | izin verilen alan adları | | |
| fingerprinting exception | parmak izi istisnası | | |
| notices | bildirimler → "uyarılar" | Sval's notices are "uyarılar", so "bildirimler" stays a site's notifications. | |
| prompt | soru | | |
| choices (for a site) | tercihler | | Mozilla: "İzinler ve tercihler". |
| Drafts | Taslaklar | | |
| share (SMB) | paylaşım | | |
| keyring, Keychain, Credential Manager | anahtarlık; Anahtar Zinciri; Kimlik Bilgileri Yöneticisi | The name each system shows in Turkish. | |
| release candidate | sürüm adayı | | |
| Privacy Pass, Session Link | unchanged | | Kagi's names. |

## 4. Favorites and Mozilla's "yer imleri"

- Sval's English calls its own bookmarks Favorites, and the Turkish calls
  them **Favoriler**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **yer imi**:
  "Yer imlerini Favorilere", "Yer imi dosyasını içe aktar…".
- The places Firefox built and Sval left alone still say "yer imleri", as
  they say "Bookmarks" in English. Don't explain this in the UI, and don't
  write "Favoriler (yer imleri)".
- A bookmarklet is "bookmarklet".

## 5. Recurring phrases

| English | Turkish | Citation |
|---|---|---|
| on this device / this device | bu cihazda / bu cihaz | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices | diğer cihazlarınız | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients` |
| another device / every device | başka bir cihaz / her cihaz | Sval |
| Learn more | Daha fazla bilgi al | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Yeniden dene | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "…-ıp yeniden deneyin." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Şimdi değil | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | İzin ver / İzin verme / Asla izin verme | `browser/browser/browser.ftl :: refresh-blocked-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always deny | Reddet / Her zaman reddet | Sval |
| Always allow / Allow Once | Her zaman izin ver / Bir kez izin ver | Sval |
| Block / Blocked / Allowed | Engelle / Engellendi / İzin verildi | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/browser/newtab/newtab.ftl :: newtab-section-blocked-button` |
| Ask / Always ask / Ask first | Sor / Her zaman sor / Önce sor | `browser/browser/preferences/preferences.ftl :: applications-always-ask.label` |
| Cancel | Vazgeç | `browser/browser/browser.ftl :: bookmark-panel-cancel.label` |
| OK / Done | Tamam | `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Save / Close | Kaydet / Kapat | `browser/browser/browser.ftl :: bookmark-panel-save-button.label` |
| Dismiss | Kapat | Mozilla's "Ertele" fits an update prompt. Sval's Dismiss closes a notice. |
| Remove / Delete / Clear | Kaldır / Sil / Temizle | `browser/browser/addonNotifications.ftl :: addon-removal-button`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Forget | Unut | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Rename | Ekle / Düzenle / Yeniden adlandır | `browser/browser/search.ftl :: install-search-engine-add` |
| Change… / Choose… | Değiştir… / Seç… | Sval |
| Open / Open in New Tab | Aç / Yeni sekmede aç | `browser/browser/places.ftl :: places-open.label` |
| Back / Continue / Next / Skip | Geri / Devam et / İleri / Atla | `browser/browser/identityCredentialNotification.ftl :: identity-credential-accept-button.label`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Geri al / Yinele | `browser/browser/customizeMode.ftl :: customize-mode-undo-cmd.label`; `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| "You can't undo this." | "Bu işlem geri alınamaz." | Sval |
| Copy / Paste / Copied | Kopyala / Yapıştır / Kopyalandı | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Select All | Tümünü seç | `browser/browser/pageInfo.ftl :: menu-select-all.label` |
| Show / Hide | Göster / Gizle | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-folders-expander-hide.tooltiptext` |
| Turn on / Turn off | Aç / Kapat | rule 11 |
| On / Off | Açık / Kapalı | rule 11 |
| Default / Custom / None | Varsayılan / Özel / Yok | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label` |
| Always / Never | Her zaman / Asla | "Her zaman sor", above |
| Yes / No | Evet / Hayır | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Sıfırla / Geri yükle / Yeniden başlat | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/places.ftl :: places-cmd-restore.label` |
| Import / Export | İçe aktar / Dışa aktar | `browser/browser/menubar.ftl :: menu-file-import-from-another-browser.label` |
| Send | Gönder | `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… / Syncing… | Yükleniyor… / Eşitleniyor… | rule 6 |
| Show in Folder / Show in Finder | Klasörde göster / Finder’da göster | `browser/browser/downloads.ftl :: downloads-cmd-show-menuitem-2.label` |
| this site / every site | bu site / her site | Sval |
| for { $site } / on { $site } | { $site } için / { $site } sitesinde | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt` |
| in private windows | gizli pencerelerde | `browser/browser/browser.ftl :: popup-notification-addon-privatebrowsing-checkbox2.label` |
| Something went wrong. | Bir hata oluştu. | `browser/browser/newtab/newtab.ftl :: newtab-error-fallback-info` |
| Untitled … | Adsız … (Başlıksız for a page) | `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | { $count } dakika önce | `toolkit/toolkit/about/aboutSupport.ftl :: crashes-time-minutes` |
| Today / Yesterday | Bugün / Dün | `browser/browser/sanitize.ftl :: clear-time-duration-value-today.label` |
| Welcome to { -brand-short-name } | { -brand-short-name } tarayıcısına hoş geldiniz | Sval |
| Send Feedback… | Geri bildirim gönder… | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |

**The kind of device.** Write "bu cihaz", "başka bir cihaz", "diğer
cihazlarınız". Never "bilgisayar", "telefon" or "tablet". A platform's name
stays only where the English names something of the platform's own, such as
Finder, the Keychain or a key.

## 6. Fluent mechanics for Turkish

### What stays exactly as it is

Message ids, attribute names, variables, selector keys, terms and message
references, functions, literals such as `{ " " }`, markup such as
`<kbd>{ $key }</kbd>`, the separators " · " and "›", symbols, product,
company and service names, and technical tokens (MCP, JSON, RSS, SMB,
`about:config`, hosts, example addresses, filter syntax, search terms and
token scopes). Comments stay in English.

### What is translated though it looks fixed

- **Access keys**: a letter that occurs in the Turkish label, unique within
  its menu, as Mozilla does ("Yeni sekme" with `s`). Mind dotted and
  dotless i: the key must be the exact letter in the label.
- **Search keywords and synonyms**: the Turkish words a user would type, in
  lowercase, plus the English ones Turkish users also type ("pdf", "url",
  "tab", "dark mode") and the kept feature name.
- **Sample content** in first run's pictures: localised freely.
- **Key names** in a message: "Space" is "Boşluk", "Arrow keys" is "ok
  tuşları", "Esc" stays.

### Plurals

Turkish nouns stay singular after a number ("3 sekme"), and verbs and
adjectives don't agree with it, so one `*[other]` variant serves every
number. Keep an `[one]` variant only where the English one says something
else without the number ("this tab" against "{ $count } tabs"), and keep
every numeric key the English has (`[0]`, `[1]`). Mozilla writes the same
text in both variants (`toolkit/toolkit/about/aboutSupport.ftl ::
crashes-time-minutes`).

### Cases and inserted variables

Turkish suffixes follow vowel harmony and the last sound of the word, which
a variable hides. Build the sentence so the variable takes no suffix.

- **Put a generic noun after the variable** and inflect the noun:
  "{ $site } sitesinde", "“{ $name }” Workspace’i silinsin mi?", "“{ $name }”
  grubu", "{ $name } uzantısı", "“{ $agent }” ajanı". A user's name for a
  Workspace, group, pin or folder goes in “…” wherever the English quotes
  it. Mozilla: "{ $hostname } sitesine" (`toolkit/toolkit/webauthnDialog.ftl
  :: webauthn-user-presence-prompt`), "{ $host } adresinden"
  (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-message`).
- **A variable stands bare** as a subject, or before a postposition:
  "{ $site } için", "{ $agent } ile", "{ $site } bir video oynatmak istiyor".
- **No possessive on a variable.** "{ $site }'s tools" is "{ $site } sitesinin
  araçları", "{ $agent }'s Workspace" is "{ $agent } ajanının Workspace’i".
- **Word order**: the verb goes last, so a variable English puts last
  usually moves to the front: "Open in { $workspace }" is "{ $workspace }
  içinde aç".
- **Sentence fragments joined in code**: translate each fragment to fit its
  frame. Turkish is verb-final, so a frame "The agent can { $can }." is
  written "Ajanın yapabilecekleri: { $can }." with each fragment a verbal
  noun phrase ("sayfa açma", "dosya indirme").
- **Numbers with a suffix** are avoided the same way: "{ $number }. pin"
  for an ordinal, a noun after a count.

### The brand

`{ -brand-short-name }` is "Sval". It takes no suffix:

- As a subject it stands bare, with a comma in a full sentence:
  "{ -brand-short-name }, değişikliklerinizi kaydedemiyor".
- Every other case goes on "tarayıcısı" or "uygulaması", as Mozilla does:
  "{ -brand-short-name } tarayıcısını", "{ -brand-short-name } tarayıcısının
  ayarları", "{ -brand-short-name } uygulamasından çık"
  (`browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`).
  Postpositions need nothing: "{ -brand-short-name } ile", "{ -brand-short-name } için".
- "About { -brand-short-name }" is "{ -brand-short-name } hakkında".
- `l10n/tr/brand.ftl` repeats the English values unchanged.

### Length

Turkish runs a little longer than English. Prefer the shorter of two
correct wordings in the Workspace panel's rows, menu items and buttons, and
never abbreviate a word to make it fit.
