# Traditional Chinese (Taiwan) glossary and style sheet

Rules and terms for translating Sval's UI into Traditional Chinese as used
in Taiwan (`zh-TW`). Sval in zh-TW shows Mozilla's zh-TW text for every
Firefox message Sval left alone, so Sval's own text uses Mozilla's words and
register. A citation is a file under Mozilla's `firefox-l10n/zh-TW/` and a
message id, as `file :: id`. "Sval" in a citation column means the term is
Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Chinese keeps the short, direct sentences and
takes Mozilla's polite address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "您"**, never "你". Mozilla's browser and toolkit files hold "您" about 900 times and "你" once. Leave the pronoun out wherever the sentence is clear without it. | "您的組織已停用更新" (`browser/browser/aboutDialog.ftl :: update-policy-disabled`); "想在這裡看到您其他裝置上開啟的分頁嗎？" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is verb first, object after, with no subject and no full stop.** | "關閉分頁" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "用新分頁開啟鏈結" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "可用時開啟硬體加速" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a full sentence may open with "請"**, as Mozilla's does, even where the English has no "please". Labels never take it. | "請檢查網路連線後再試一次。" (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 4 | **A state that has happened takes "已"**: 已允許, 已封鎖, 已複製, 已開啟, 已關閉. | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked`; "DNS over HTTPS 已關閉" (`browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`) |
| 5 | **Something in progress is "…中…"** or "正在…". | "載入中…" , "同步中…" (`browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label`) |
| 6 | **A failure is "無法…"**, with Sval as the subject where the English has "{ -brand-short-name } couldn't …". | "無法" appears about 490 times; "不能" 11. |
| 7 | **A question in a dialog title stays a question**, ending in "？", usually "要…嗎？" or "是否…？". Add "確定" only where the English has "Are you sure". | "您確定要將所有快速鍵重設回預設值嗎？" (`browser/browser/customkeys.ftl :: customkeys-reset-all-confirm`) |
| 8 | **Full-width punctuation**: ， 。 ： ； ？ ！ （ ） 、. A list of nouns joins with "、" and the last pair with "與" or "和". No Oxford comma. | "Cookie 與網站資料" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`); "（%S）" (`browser/chrome/browser/customizableui/customizableWidgets.properties :: developer-button.tooltiptext2`) |
| 9 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. Mozilla never writes "...". | "選擇…" (`browser/browser/preferences/preferences.ftl :: choose-button.label`) |
| 10 | **Quotation marks are 「…」** wherever the English has “…” or "…", and 『…』 inside them. | "把設定檔「%S」名稱改為:" (`toolkit/chrome/mozapps/profile/profileSelection.properties :: renameProfileText`) |
| 11 | **One half-width space between Chinese and Latin letters, digits or a placeable.** None next to full-width punctuation or inside 「」, and none before a variable that always holds Chinese text from Sval's own messages (a sentence fragment, an element's kind, a language's name): "可以{ $first }", "移除{ $element }". | "{ $domain } 的密碼金鑰" (`toolkit/toolkit/webauthnDialog.ftl :: webauthn-specific-passkey-label`); "純 HTTPS 模式" (`browser/browser/preferences/preferences.ftl :: httpsonly-group.label`) |
| 12 | **A label or heading ends with no punctuation. A full sentence ends with "。".** A label that ends in ":" in English ends in "：". | "作者：" (`toolkit/toolkit/about/aboutAddons.ftl`) |
| 13 | **On and off are "開啟/關閉"** for the action, "已開啟/已關閉" for the state and "開啟"/"關閉" for a bare switch value. "啟用/停用" only for enabling an extension or a rule. | "開啟同步" (`browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync-new`); "關閉" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`) |
| 14 | **Key names stay as printed on the key**: Ctrl, Shift, Alt, Enter, Esc, Tab, Delete, ⌘, ⌥. "Space" is "空白鍵", "Arrow keys" is "方向鍵". | "Tab 鍵" (`dom/chrome/accessibility/AccessFu.properties`) |
| 15 | **No exclamation mark** unless the English has one. No sentence-final particles (喔, 囉, 吧). | |
| 16 | **A path through Settings keeps "›"** and Sval's own category names as translated: "設定 › 同步與裝置". | |
| 17 | **Taiwanese vocabulary only**: 視窗, 檔案, 資料夾, 網路, 螢幕, 設定, 預設, 儲存, 軟體, 程式, 資訊, 支援, 影片, 音訊. Never 窗口, 文件夾, 屏幕, 默認, 信息, 視頻. "Save" is 儲存, and 保存 only means "keep". | |

Sval's English style rules that carry over unchanged: name the thing every
time, and avoid "它" or "該" standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; say what happens and stop.
Chinese has no contractions, so the light tone comes from short active
sentences and everyday words: "可以" over "得以", "用" or "使用" over "利用",
"會" over "將會".

## 2. Firefox terms

| English | zh-TW | Note | Citation |
|---|---|---|---|
| tab | 分頁 | "開新分頁", "關閉分頁" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | 視窗 | "開新視窗" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | 隱私視窗 | "開新隱私視窗", "於隱私視窗中". Private browsing is "隱私瀏覽". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| bookmark | 書籤 | Another browser's bookmarks and a bookmarks file. Sval's own are 我的最愛 (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | 書籤工具列, 書籤選單, 其他書籤 | | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle` |
| history | 瀏覽紀錄 | Mozilla has 瀏覽紀錄 37 times, 歷史記錄 14. "清除最近的歷史記錄…" is Firefox's own menu item and is quoted as such. | `browser/browser/sidebar.ftl :: sidebar-menu-history-label.label` |
| browsing data | 瀏覽資料 | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | 下載 | noun and verb. A downloaded file is "下載的檔案". | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | 擴充套件 | | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| add-on | 附加元件 | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | 佈景主題 | Light is "亮色", dark is "暗色". | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme` |
| cookie | Cookie | No plural. "Cookie 與網站資料" | `browser/browser/sanitize.ftl :: item-cookies-site-data.label` |
| site data | 網站資料 | | same |
| cache | 快取 | | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | 追蹤器 | | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinting, fingerprinter | 數位指紋追蹤; 數位指紋追蹤程式 | "數位指紋保護" for fingerprinting protection | `browser/browser/preferences/preferences.ftl` |
| ad | 廣告 | | Sval |
| permission | 權限 | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | 攝影機, 麥克風, 位置, 通知 | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label` and its neighbours |
| autoplay | 自動播放 | Sval's "Video and audio" is "影片與音訊" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | 彈出型視窗 | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-only.label` |
| virtual reality | 虛擬實境 | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage | 儲存空間 | | `browser/browser/preferences/siteDataSettings.ftl` |
| address bar | 網址列 | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | 網址 | "搜尋或輸入網址" | `browser/browser/browser.ftl :: urlbar-placeholder.placeholder` |
| search engine | 搜尋引擎 | | `browser/browser/search.ftl :: add-engine-window.title` |
| search suggestions | 搜尋建議 | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-url-bar-option.label` |
| keyword | 關鍵字 | | `browser/browser/editBookmarkOverlay.ftl` |
| password | 密碼 | | |
| password manager | 密碼管理員 (Firefox's own); **密碼管理工具** for the outside app Sval hands passwords to | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled`; Sval |
| logins (saved) | 登入資訊 | Not for Sval's "sign-ins" (section 3) | `toolkit/chrome/passwordmgr/passwordmgr.properties :: loginsDescriptionAll2` |
| sign in, sign out | 登入, 登出 | | `browser/browser/preferences/preferences.ftl :: sync-sign-out2.label` |
| account | 帳號 | Never 帳戶 | 51 uses, 0 of 帳戶 |
| username | 使用者名稱 | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | 密碼金鑰 | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | 安全金鑰 | PIN is "PIN 碼" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-register-direct-prompt`, `webauthn-pin-not-set-prompt` |
| sync | 同步 | noun and verb. "立刻同步", "同步中…" | `browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label` |
| device | 裝置 | "此裝置", "其他裝置" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | 設定 | | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | 網站設定 | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | 網站 | | |
| page | 頁面 | "網頁" for "web page" | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label` |
| home page | 首頁 | | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | 鏈結 | Mozilla's zh-TW word (76 uses, 連結 22). "複製鏈結", "用新分頁開啟鏈結" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | 釘選, 取消釘選 | "釘選分頁" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`; `browser/browser/newtab/newtab.ftl :: newtab-menu-unpin` |
| keyboard shortcut | 快速鍵 | Never 捷徑, which is Mozilla's word for the New Tab page's tiles. | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | 工具列 | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | 側邊欄 | The sidebar beside the page (History, Markup). Not the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | 選單, 右鍵選單 | | |
| panel | 面板 | | `browser/browser/browser.ftl :: urlbar-autoplay-notification-anchor.tooltiptext` |
| Picture-in-Picture | 子母畫面 | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | 閱讀畫面 | "進入閱讀畫面", "關閉閱讀畫面" | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | 全螢幕 | "離開全螢幕模式" | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | 畫面擷圖 | "拍攝畫面擷圖" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | 縮放 | "放大", "縮小" | `browser/browser/menubar.ftl` |
| reload | 重新載入 | | `browser/browser/customkeys.ftl :: customkeys-nav-reload` |
| print, translate | 列印, 翻譯 | | |
| clipboard | 剪貼簿 | | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label` |
| folder, file | 資料夾, 檔案 | "新增資料夾", "於資料夾顯示" | `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | 分隔線 | | `browser/chrome/browser/customizableui/customizableWidgets.properties :: toolbarseparator.label` |
| tab group | 分頁群組 | Sval's "group" alone is "群組" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-smart-tab-topic-engine` |
| split view | 分割畫面 (Mozilla's) | Sval's Split is in section 3 | `browser/browser/browser.ftl :: urlbar-split-view-button.tooltiptext` |
| inactive tabs | 閒置分頁 | "閒置" is Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | 最近關閉的分頁 | "Reopen Closed Tab" is "回復關閉的分頁" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | 靜音, 取消靜音 | | `browser/browser/browserContext.ftl :: main-context-menu-media-mute.label` |
| play, pause, resume | 播放, 暫停, 繼續 | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label` |
| default browser | 預設瀏覽器 | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | 憑證 | | |
| HTTPS-Only Mode | 純 HTTPS 模式 | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS over HTTPS | Sval's "Secure DNS" is "安全 DNS" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message` |
| proxy | Proxy | "Proxy 代理伺服器" once in a sentence | `browser/browser/preferences/connection.ftl` |
| deceptive site, malware | 詐騙網站, 惡意軟體 | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| Global Privacy Control, Do Not Track, DRM | unchanged | | |
| hardware acceleration | 硬體加速 | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | 自動捲動, 平滑捲動 | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label` |
| spelling, dictionary | 拼字, 字典 | "檢查拼字" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-dictionary` |
| font, language | 字型, 語言 | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| developer tools, Web Console | 開發者工具, 網頁主控台 | "檢測" for Inspect, "檢視原始碼" for View Page Source | `browser/browser/browser.ftl :: quickactions-inspector2` |
| Troubleshoot Mode, troubleshooting information | 疑難排解模式, 疑難排解資訊 | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | 更新 | | |
| profile | 設定檔 | | `toolkit/chrome/mozapps/profile/profileSelection.properties :: renameProfileTitle` |
| feedback | 意見回饋 | "送出意見回饋" | `browser/browser/aboutDialog.ftl :: aboutdialog-submit-feedback` |
| your organization | 您的組織 | | `browser/browser/aboutDialog.ftl :: update-policy-disabled` |
| AI | AI | "AI 模型". So "AI app" is "AI 應用程式". | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| General, Help, About | 一般, 說明, 關於 { -brand-short-name } | | `browser/browser/menubar.ftl :: menu-help.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | 離開 { -brand-short-name }, 重新啟動 { -brand-short-name } | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| Forget About This Site… | 忘記此網站… | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | 作者, 版本, 最近更新時間, 首頁 | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-last-updated-label` |
| run in private windows | 於隱私視窗中執行 | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | 強調, 註解 | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label`, `pdfjs-editor-comment-button-label` |
| computer (only where the English names one) | 電腦 | | |

### How Mozilla's zh-TW treats its own feature names

Firefox View, Pocket, Relay and DNS over HTTPS stay in English. Descriptive
names are translated: 子母畫面, 閱讀畫面, 分割畫面, 隱私瀏覽. The pattern: a
name that works as a brand stays English, and a name that describes what
the feature does is translated.

## 3. Sval's own terms

A kept English name is written as the English writes it, with a half-width
space on each side inside Chinese text. Chinese adds no article, ending or
plural. A measure word goes before the name where a count needs one:
"{ $count } 個 Workspace".

| English | What it is | zh-TW | Use | Reason |
|---|---|---|---|---|
| Workspace | A named set of tabs, groups and Splits that a window shows | **Workspace** | "此 Workspace", "所有 Workspace", "新增 Workspace" | Sval's own term, kept in every language. |
| Workspace panel | The sidebar that lists the Workspace's tabs | **Workspace 面板** | "隱藏 Workspace 面板". "Panel" alone, as a place for the address bar, is "Workspace 面板" too. | Mozilla's 面板. 側邊欄 is Firefox's sidebar. |
| Workspace switcher | The control at the top of the panel that moves between Workspaces | Workspace 切換器 | | |
| strip | The switcher shown as a row of all Workspaces | Workspace 列 | "以列顯示". A list row is "列" too, and context keeps them apart. | |
| Peek | The small window of its own that a link from another app opens in | Peek | "用 Peek 開啟", "新增 Peek 視窗", "隱私 Peek" | Brand-like name. "預覽" is taken by tab and print previews. |
| Quick Peek | A link shown over the current tab, inside the window | Quick Peek | "用 Quick Peek 開啟鏈結". Never shortened to Peek, never a verb. | Same. |
| Launcher | The box that searches, switches tabs and runs commands | Launcher | "開啟 Launcher", "在 Launcher 中" | Names the feature in the docs. |
| Sval Commands | The Launcher's commands | { -brand-short-name } 指令 | "指令" for a command | Mozilla's 指令 (`policy-DisableFeedbackCommands`). |
| Markup | The mode that adds to-dos, comments and highlights to a page | **Markup** | "開始 Markup", "結束 Markup", "Markup 側邊欄" | Feature name. |
| Markup Note, note | One to-do, comment or highlight pinned to a page | Markup 筆記; 筆記 | "{ $count } 則 Markup 筆記" | |
| to-do, comment, highlight | The three kinds of note | 待辦事項, 註解, 強調 | "已完成的待辦事項", "標為完成", "重新開啟" | Mozilla's PDF words for the last two. |
| Text, Element, Page (Markup tools) | | 文字, 元素, 頁面 | | |
| Colorshift | A saved change to one site's colors, theme and font | Colorshift | "此網站有 Colorshift", "Colorshift 此網站…" becomes "為此網站設定 Colorshift…" | Coined name. |
| Split | Several tabs shown side by side as one row of the Workspace | **Split** | "建立 Split…", "加入 Split". The verb "split" is "分割", Separate is "拆開". | Kept, as the other feature names. |
| Split View | The Split as the toolbar and a screen reader name it | Split 畫面 | | Follows Mozilla's 分割畫面. |
| pane | One page's part of a Split | 窗格 | "將窗格左移", "交換窗格" | |
| pin (noun), Pins | A site kept above the tabs, one click away | **釘選項目** | "重新命名釘選項目", "前往釘選項目 { $number }", "未命名的釘選項目". Verbs: 釘選, 取消釘選. "Pin to This Workspace" is "釘選到此 Workspace". | Mozilla has only the verb 釘選. "Pin" as a Latin noun next to the Chinese verb would read as two things. |
| pin folder | A folder in the row of pins | 釘選資料夾 | | |
| saved page (of a pin) | The page a pin goes back to | 儲存的頁面 | "回到儲存的頁面" | |
| Favorites, favorite | Sval's bookmarks | **我的最愛** | "加入我的最愛", "從我的最愛移除", "管理我的最愛…", "{ $count } 個我的最愛項目". See section 4. | Taiwan's long-standing word for Favorites, as in Edge. |
| Favorites menu | | 我的最愛選單 | | |
| Crosslink Sync | Direct sync between devices | Crosslink Sync | "開啟 Crosslink Sync" | Brand name. |
| sync (Sval's) | Syncing Workspaces through a folder the user picks | 同步 | "同步與裝置", "同步中…", "立刻同步", "停止同步" | Mozilla's. |
| sync folder, shared folder | The folder every device reads and writes | 同步資料夾 | "您的裝置共用的資料夾" where the English spells it out | |
| sync key | | 同步金鑰 | | Mozilla's 金鑰. |
| backup key | The sync key in its 52-character form | 備份金鑰 | | |
| backup (of the Workspaces) | | 備份 | "從備份還原…" | `browser/browser/backupSettings.ftl` |
| code (Add a device) | | 代碼 | "輸入代碼…", "一次性代碼" | |
| fingerprint (of the sync key) | | 指紋 | | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| Isolated Workspace | A Workspace with sign-ins and cookies of its own | 隔離的 Workspace | Tag "Isolated" is "已隔離". "Isolate Tab…" is "隔離分頁…", "Stop isolating" is "停止隔離". | |
| shared (Workspace), shared cookie jar | | 共用的 Workspace; 共用 Cookie 儲存區 | | |
| sign-ins | Being signed in to sites | 登入狀態 | "擁有自己的登入狀態". "Signed out" is "已登出". | 登入資訊 is Mozilla's saved logins. |
| agent | An AI app's session that drives Sval | **代理程式** | First mention in a section: "AI 代理程式". | Keeps clear of Mozilla's "Proxy 代理伺服器". |
| agent Workspace | | 代理程式的 Workspace | | |
| agent access | The switch that lets AI agents use Sval | 代理程式存取 | | |
| pair, unpair, paired | Linking an agent to Sval | 配對, 取消配對, 已配對 | | The usual word for pairing devices. |
| take control, give back, hand over | | 接管, 交還, 交給 | "{ $agent } 正在控制此 Workspace" | |
| site tools | Actions a site offers to agents | 網站工具 | | |
| rule, site rule | A saved answer for one site | 規則, 網站規則 | | |
| Open pages, Make changes | The two per-site agent settings | 開啟頁面, 進行變更 | | |
| tailnet | Tailscale's private network | tailnet | | Tailscale's own word. |
| Battery Saver | | **省電模式** | "開啟省電模式" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | Sval moves idle tabs into History | 封存; 已封存的分頁; 永不封存 | | |
| idle | Not used for a set time | 閒置 | | Mozilla's 閒置分頁. |
| sleep, awake (tab) | A sleeping tab has given back its memory | 休眠; 保持喚醒 | "讓分頁休眠", "休眠中的分頁" | |
| Satellite Feed | A group that fills itself with a tab per post, pull request or issue | Satellite Feed | "新增 Satellite Feed" | Kept feature name. |
| feed, post | An RSS feed and its items | 訊息來源, 文章 | "訊息來源網址" | |
| pull request, merge request, issue | | unchanged | | Service terms. |
| Snip | Removes part of the open page until reload | **Snip** as the tool's name, "剪掉" as the verb | "請點一下要剪掉的部分", "已剪掉。" | "剪下" is Cut. |
| Remove from this site | Removes part of a site on every visit | 從此網站移除 | | |
| element, removed elements | | 元素, 已移除的元素 | | |
| Identify as Chrome | | 偽裝成 Chrome | | The plain word users know for a user-agent switch. |
| Copy Clean Address | | 複製乾淨網址 | "已複製乾淨網址" | |
| tracking parameters | | 追蹤參數 | | |
| Sval Card, card | | { -brand-short-name } 卡片 | | |
| Zero-G | | Zero-G | | Brand name. |
| Link Docking, dock | Rules that send a site's links to a Workspace | Link Docking; 停靠 | | Kept. |
| Home (Sval Home) | The page a new tab shows | { -brand-short-name } 首頁 | | Mozilla's "Firefox 首頁". |
| protections | | 保護 | "此網站的保護", "已開啟所有保護" | Mozilla: "保護機制更強大" (`preferences-etp-level-strict.description`). |
| blocking; No, Balanced, Strict Blocking; Custom | | 封鎖; 不封鎖, 平衡封鎖, 嚴格封鎖; 自訂 | "封鎖等級" | |
| filter list, My filters | | 過濾清單, 我的過濾規則 | | |
| trusted scriptlets | uBlock Origin's term | 受信任的 scriptlet | | |
| allowed domains | | 允許的網域 | | |
| fingerprinting exception | | 數位指紋保護例外 | | Mozilla: "例外". |
| notices | The toolbar's list of what Sval says about itself | 提示 | | 通知 is a site's notifications. |
| prompt | A question Sval shows | 詢問 | | |
| choices (for a site) | | 設定 | | |
| Drafts | Closed pages that held typed text | 草稿 | | |
| share (SMB) | | 共用資料夾 | | |
| keyring, Keychain, Credential Manager | | 鑰匙圈 (macOS and GNOME), 認證管理員 (Windows) | | The names those systems show in zh-TW. |
| release candidate | | 候選版本 | | |
| Privacy Pass, Session Link | Kagi's names | unchanged | | |

## 4. Favorites and Mozilla's "書籤"

- Sval's English calls its own bookmarks Favorites, and the Chinese calls
  them **我的最愛**, everywhere Sval's files say Favorites or favorite. One
  of them is "我的最愛項目" where a count or a single item needs a noun.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **書籤**:
  "將書籤匯入我的最愛", "匯入書籤檔…".
- The places Firefox built and Sval left alone still say "書籤", as they say
  "Bookmarks" in English. 我的最愛 and 書籤 are the same objects there. The
  UI doesn't explain this, and never writes "我的最愛（書籤）".
- A bookmarklet is "Bookmarklet".

## 5. Recurring phrases

| English | zh-TW | Citation |
|---|---|---|
| on this device / this device | 在此裝置上 / 此裝置 | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices | 您的其他裝置 | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients` |
| every device / another device | 每台裝置 / 另一台裝置 | Sval |
| Learn more / More information | 了解更多 / 更多資訊 | `browser/browser/appmenu.ftl :: profiler-popup-learn-more-button.label` |
| Try again | 重試; "…後再試一次。" in a sentence | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| Not now | 現在不要 | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Deny | 允許 / 不允許 / 拒絕 | `browser/browser/preferences/permissions.ftl :: permissions-allow.label` |
| Always allow / Always deny / Never Allow | 總是允許 / 總是拒絕 / 永不允許 | `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-never-allow.label` |
| Allow Once / Allow for this visit | 允許一次 / 此次造訪允許 | Sval |
| Block / Allowed / Blocked | 封鎖 / 已允許 / 已封鎖 | `browser/chrome/browser/sitePermissions.properties :: state.current.blocked` |
| Ask / Always ask / Ask first | 詢問 / 總是詢問 / 先詢問 | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember | 記住 | |
| Cancel / OK / Done / Save / Close | 取消 / 確定 / 完成 / 儲存 / 關閉 | `toolkit/chrome/global/dialog.properties` |
| Dismiss | 關閉 | Mozilla's "知道了！" fits a callout. Sval's Dismiss closes a notice. |
| Remove / Delete / Clear / Forget | 移除 / 刪除 / 清除 / 忘記 | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Rename / Change… | 新增 / 編輯 / 重新命名 / 變更… | |
| New … (a menu item that creates) | 新增… ("開新分頁", "開新視窗" for tabs and windows) | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| Choose… | 選擇… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open in New Tab / New Window / Private Window | 開啟 / 用新分頁開啟 / 用新視窗開啟 / 用新隱私視窗開啟 | `browser/browser/places.ftl :: places-open-in-private-window.label` |
| Open All | 全部開啟 | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue / Next / Skip | 返回 / 繼續 / 下一步 / 略過 | |
| Undo / Redo | 還原 / 重做 | `browser/browser/customizeMode.ftl :: customize-mode-undo-cmd.label` |
| "You can't undo …" | "此動作無法復原。" | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | 剪下 / 複製 / 貼上 / 已複製 | `toolkit/toolkit/global/textActions.ftl` |
| Select All / Deselect all | 全選 / 取消全選 | |
| Show / Hide | 顯示 / 隱藏 | |
| Search | 搜尋 | |
| Turn on / Turn off; On / Off | 開啟 / 關閉 | rule 13 |
| Default / Custom / Always / Never / None | 預設 / 自訂 / 總是 / 永不 / 無 | |
| Yes / No | 是 / 否 (as a value); 好的 / 不要 (answering a question) | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | 重設 / 還原 / 重新啟動 | |
| Import / Export… / Send | 匯入 / 匯出… / 傳送 | |
| Loading… / Syncing… | 載入中… / 同步中… | |
| Show in Folder / Show in Finder | 於資料夾顯示 / 於 Finder 顯示 | `browser/browser/places.ftl :: places-show-in-folder.label` |
| New Folder / Sort by Name | 新增資料夾 / 依名稱排序 | |
| this site / every site / all sites | 此網站 / 每個網站 / 所有網站 | |
| this page | 此頁面 | |
| in private windows | 於隱私視窗中 | |
| this Workspace / every Workspace / All Workspaces | 此 Workspace / 每個 Workspace / 所有 Workspace | Sval |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } 無法…" | rule 6 |
| Check your internet connection | 請檢查網路連線 | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | 發生錯誤。 | |
| Untitled … | 未命名… | `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | { $count } 分鐘前 | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | 今天 / 昨天 | |
| and { $count } more | 與另外 { $count } 個 | Sval |
| Welcome to { -brand-short-name } | 歡迎使用 { -brand-short-name } | `toolkit/chrome/mozapps/profile/profileSelection.properties` |
| Send Feedback… | 送出意見回饋… | `browser/browser/aboutDialog.ftl :: aboutdialog-submit-feedback` |

**Click.** "Click" is "點擊", Mozilla's word (40 uses). "Middle-click" is "按滑鼠中鍵".

**The kind of device.** Write "此裝置", "另一台裝置", "您的其他裝置". Never
write "電腦", "手機" or "平板" unless the English names something of one
platform's own, such as Finder on a Mac.

## 6. Fluent mechanics for zh-TW

### What stays exactly as it is

Message ids, attribute names, variables, selector keys, term and message
references, functions, `{ " " }` literals, `<kbd>` markup, the separators
" · " and "›", symbols, every product, company and service name, and every
technical token (MCP, JSON, RSS, `about:config`, hosts, example addresses,
filter syntax, pref names).

### What is translated though it looks fixed

- **Access keys** stay the English Latin letter. Mozilla's zh-TW keeps them
  (`browser/browser/menubar.ftl :: menu-file-new-tab.accesskey` is "T" under
  "開新分頁"), and Gecko shows the letter after the label as "(T)".
- **Search keywords** (`…-keywords`, the Launcher's `…-synonyms`): they are
  matched, never shown. Write the Chinese words a user would type and keep
  the English ones, since a zh-TW user types both.
- **Sample content** in first run's pictures: localised freely, as the
  comments say.

### Plurals

Chinese has one CLDR plural category, `other`. A selector on a number keeps
only `*[other]`, or becomes a plain value when every variant reads the
same. Numeric keys (`[0]`, `[1]`) stay where their text differs from the
general case. Where the English `[one]` variant drops the number ("this tab"), the Chinese gives that wording to the exact key `[1]`, since `one` never matches in Chinese. A selector stays, with `*[other]` alone, where dropping it would drop the variable from the message. A count takes a measure word: "{ $count } 個分頁",
"{ $count } 個視窗", "{ $count } 台裝置", "{ $count } 則筆記",
"{ $count } 個檔案", "{ $count } 個網站".

### Word order around placeables

- A name in a variable needs no case or gender. Put a generic noun before a
  user's own name and quote the name: "刪除 Workspace「{ $name }」？",
  "群組「{ $name }」".
- A site, host or app name stands bare: "在 { $site } 上", "{ $site } 想要…".
- A possessive is "的": "{ $site } 的工具", "{ $agent } 的 Workspace".
- Modifiers come before the noun, so an English "tabs from { $device }"
  becomes "來自 { $device } 的分頁".
- Sentence fragments joined in code (`agents-rule-can-*`, the `-first` and
  `-later` pairs): each fragment is a verb phrase that fits its frame,
  "代理程式可以{ $can }。". Lists join with "、". A `-first` and `-later`
  pair is the same text in Chinese, which has no capitals.
- Color names are the same standing alone and in a sentence.

### The brand

`{ -brand-short-name }` is "Sval", with a space on each side in Chinese
text and no ending. `l10n/zh-TW/brand.ftl` repeats the English values.

### Firefox messages only this locale needs

`firefox/browser/browser/aboutDialog.ftl :: community-2` and
`firefox/browser/langpack-metadata.ftl :: langpack-creator` are translated
here though German has neither file: Mozilla's zh-TW text names Mozilla
where the English doesn't, so `--check` asks for Sval's own wording.

### Length

Chinese runs shorter than English, so length is rarely a limit. Keep labels
to the verb and its object, and drop "您的" in labels.
