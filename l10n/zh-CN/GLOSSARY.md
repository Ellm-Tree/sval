# Simplified Chinese glossary and style sheet

Rules and terms for translating Sval's UI into Simplified Chinese (`zh-CN`).
Chinese Sval shows Mozilla's Chinese for every Firefox message Sval left
alone, so Sval's own Chinese uses Mozilla's words and register. A citation
is a file under Mozilla's `firefox-l10n/zh-CN/` and a message id, as
`file :: id`. "Sval" in a citation column means the term is Sval's choice
and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Chinese keeps the short, direct sentences and
takes Mozilla's polite address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "您"**, never "你". Mozilla's browser and toolkit files hold "您" about 1,440 times and "你" 27 times. Drop the pronoun where Chinese doesn't need one: "您的标签页" is fine, a "您" in every clause is not. | "想查看您在其他设备上的标签页吗？" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`); "请检查您的互联网连接，然后重试。" (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is a verb phrase, verb first.** No "您", no "请". | "关闭标签页" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "新建标签页打开链接" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "固定到工具栏" (`browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-pin-to-toolbar.label`) |
| 3 | **An instruction in a sentence may open with "请"**, as Mozilla's does, where a bare imperative would read as curt. Never in a label. | "软件安装已被禁用。请单击“启用”并重试。" (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`) |
| 4 | **"New X" is "新建 X"** for a thing the command creates. | "新建标签页", "新建隐私窗口" (`browser/browser/menubar.ftl :: menu-file-new-tab.label`, `menu-file-new-private-window.label`); "新建文件夹" (`browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`) |
| 5 | **A question in a dialog title stays a question**, with "？", as "要…吗？" or a bare verb phrase with "？". | "允许 { $host } 安装附加组件？" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "要将 { -brand-short-name } 设为默认浏览器吗？" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-notification-message`) |
| 6 | **Something in progress is "正在…" with "…".** | "正在加载…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "正在重启浏览器…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "无法…" or "未能…"**, with Sval as subject where the English has "{ -brand-short-name } couldn't …". | "“{ $addonName }”未能安装，因为 { -brand-short-name } 无法修改所需的文件。" (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. Never "……" or "...". Mozilla has "…" 311 times and "……" never. | "打印…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "在页面中查找…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 9 | **Quotation marks are “…”** (U+201C, U+201D), with no space between the mark and Chinese text. Inner quotes are ‘…’. Never 「…」. | "请单击“启用”并重试。" (`xpinstall-disabled`, above) |
| 10 | **Punctuation is full-width** in Chinese text: ，。：；？！（）、. A list inside a sentence uses "、", and the last item takes "和" or "及". A colon or parenthesis between two Latin or numeric pieces stays half-width. A shortcut in a tooltip stands in half-width parentheses after a space, as Mozilla writes it. | "新建一个隐私浏览窗口 ({ $shortcut })" (`browser/browser/browser.ftl :: toolbar-button-new-private-window.tooltiptext`); "详细了解数字版权管理（DRM）…" (`browser/browser/browserContext.ftl :: main-context-menu-eme-learn-more.label`) |
| 11 | **One space between Chinese and a Latin word, a number or a placeable.** No space next to full-width punctuation or a quotation mark. | "关于 { -brand-shorter-name }" (`browser/browser/appmenu.ftl :: appmenu-about.label`); "Cookie 和网站数据" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`); "{ $minutes } 分钟前" (`toolkit/toolkit/about/aboutSupport.ftl :: crashes-time-minutes`) |
| 12 | **Keys keep their English names**: Ctrl, Shift, Alt, Enter, Esc, Tab, Delete, joined with "+". "Space" is "空格键", "Arrow keys" is "方向键". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. | Mozilla's Chinese keeps "Ctrl+Shift+2"-style shortcuts. |
| 13 | **On and off are "开启/关闭" for the action and "已开启/已关闭" for the state.** A bare switch value is "开启"/"关闭". | "开启同步…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "同步已关闭" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "基于 HTTPS 的 DNS 已关闭" (`browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`) |
| 14 | **No exclamation mark unless the English has one.** No "哦", "啦" or other chatty particles. | |
| 15 | **A path through Settings keeps "›".** Inside a sentence each label stands in “…” and the labels are joined by "›" with no spaces: "前往“设置”›“同步与设备”". A path that is a whole message, or a run of symbols, keeps spaces around "›": "⋯ › 密码 › ⋯ › 导出密码". Sval's own category names are used as translated. A path through another product's menus uses the labels that product shows in Chinese (see the comments in `export.ftl` and `import.ftl`). | Sval |
| 16 | **No measure-word padding and no "进行", "对…进行" or "被" where a plain verb does.** Chinese passive is unmarked or "已…": "已拦截 3 个跟踪器", never "3 个跟踪器被拦截了". | "{ -brand-short-name } 已拦截" in `browser/browser/safebrowsing/blockedSite.ftl :: safeb-blocked-phishing-page-short-desc` |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "它/其/该" standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; say what happens and stop.
"此" goes directly before its noun for the object on screen: "此
Workspace", "此网站".

## 2. Firefox terms

| English | Chinese | Note | Citation |
|---|---|---|---|
| tab | 标签页 | "新建标签页", "关闭标签页". Measure word 个. | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | 窗口 | "新建窗口" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | 隐私窗口 | "新建隐私窗口", "在隐私窗口中". Private Browsing is "隐私浏览". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | 书签 | For another browser's bookmarks and a bookmarks file. Sval's own are 收藏夹 (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| bookmarks file | 书签文件 | "导入书签文件" | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | 书签工具栏, 书签菜单, 其他书签 | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle`, `BookmarksMenuFolderTitle`, `OtherBookmarksFolderTitle` |
| history | 历史记录; 历史 as a short menu label | "清除最近的历史记录…" | `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label`; `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| browsing history | 浏览历史 | "浏览和下载历史" | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | 浏览数据 | "清除浏览数据" | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | 下载 | Noun and verb. One download is "下载项" where a noun is needed. | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | 扩展 | "移除扩展" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| add-on | 附加组件 | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme; light, dark | 主题; 浅色, 深色 | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | Cookie | No plural. "Cookie 和网站数据" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | 网站数据 | | same |
| cache | 缓存 | "缓存的文件和页面" | `browser/browser/sanitize.ftl :: item-cache.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | 保存的表单信息 | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker; block | 跟踪器; 拦截 | "拦截跟踪器". Never "追踪". A permission is "阻止"; content, ads and trackers are "拦截". | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`; `browser/chrome/browser/sitePermissions.properties :: state.current.blocked` |
| fingerprinter, fingerprinting | 数字指纹跟踪程序, 数字指纹跟踪 | Protection is "数字指纹跟踪保护". A key's or certificate's fingerprint is "指纹". | `browser/browser/preferences/preferences.ftl :: content-blocking-fingerprinters` |
| ad | 广告 | | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | 权限 | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-permissions-heading` |
| Allowed, Blocked, Always Ask | 已允许, 已阻止, 每次都问 | Sval's "Ask first" is "先询问"; "Always allow" is "一律允许", "Always deny" is "一律拒绝". | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked`, `state.current.prompt`; `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember` |
| camera, microphone, location, notifications | 摄像头, 麦克风, 位置, 通知 | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-location2.label`, `permissions-notification2.label` |
| autoplay | 自动播放 | Sval's "Video and audio" is "视频和音频" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | 弹出式窗口 | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| virtual reality, VR headset; serial device | 虚拟现实, 虚拟现实设备; 串行设备 | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage (a site's) | 存储 | | `browser/browser/preferences/siteDataSettings.ftl :: site-data-column-storage.label` |
| address bar | 地址栏 | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.description` |
| address (URL) | 地址 | "输入地址". Never "网址" or "URL" where the English says address. | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | 搜索引擎 | "默认搜索引擎" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search | 搜索 | | `browser/browser/browser.ftl :: navbar-search.title` |
| password | 密码 | | `browser/browser/appmenu.ftl :: appmenuitem-passwords.label` |
| password manager | 密码管理器 | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | 登录, 退出登录 | | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| email (address) | 邮箱 (邮箱地址) | Mozilla writes 邮箱 far more often than 电子邮件. An email link stays "电子邮件链接". | `browser/browser/safebrowsing/blockedSite.ftl` and throughout |
| username | 用户名 | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | 通行密钥 | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key; PIN | 安全密钥; PIN 码 | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt`, `webauthn-pin-not-set-prompt` |
| sync | 同步 | Noun and verb. "立即同步", "正在同步…" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | 设备 | "管理设备…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | 设置 | Never "选项" or "首选项" | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | 网站设置 | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | 网站 | Never "站点", though Mozilla's older strings have it. | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| page | 页面 | "空白页" for a blank page | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label`; `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | 主页 | Sval Home is "{ -brand-short-name } 主页" | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | 链接 | "复制链接" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | 固定, 取消固定 | "固定标签页", "固定到工具栏". Sval's noun is in section 3. | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | 快捷键 (键盘快捷键 as a heading) | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | 工具栏 | | `browser/browser/browser.ftl :: bookmarks-toolbar.toolbarname` |
| sidebar | 侧栏 | For the sidebar beside the page (History, Markup). Not the Workspace panel. Never "侧边栏". | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu | 菜单 | | `toolkit/chrome/places/places.properties :: BookmarksMenuFolderTitle` |
| Picture-in-Picture | 画中画 | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | 阅读模式 | "进入阅读模式", "关闭阅读模式" | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | 全屏 | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | 截图 | | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | 缩放; 放大, 缩小, 实际大小 | "默认缩放" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`; `browser/browser/preferences/preferences.ftl :: preferences-default-zoom-label.label` |
| reload | 重新加载 | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | 打印 | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | 翻译 | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | 剪贴板 | | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label` |
| folder | 文件夹 | "新建文件夹", "在文件夹中显示" | `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | 分隔条 | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | 标签页群组 | Sval's "group" alone is "群组". "未命名群组" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`; `browser/browser/tabbrowser.ftl :: tab-group-name-default` |
| split view | 分屏 (Mozilla's) | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| recently closed tabs | 最近关闭的标签页 | "Reopen Last Closed Tab" is "重新打开上次关闭的标签页" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | 静音标签页, 取消静音标签页 | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label`, `tabbrowser-context-unmute-tab.label` |
| play, pause, resume | 播放, 暂停, 继续 | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | 默认浏览器 | "设为默认" | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | 证书 | | `browser/browser/preferences/preferences.ftl :: certs-description3.description` |
| HTTPS-Only Mode | HTTPS-Only 模式 | | `browser/browser/preferences/permissions.ftl :: permissions-exceptions-https-only-desc2` |
| DNS over HTTPS, Secure DNS | 基于 HTTPS 的 DNS, 安全 DNS | | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`, `preferences-doh-radio-default.description` |
| malware, deceptive site, unwanted software | 恶意软件, 诈骗网站, 流氓软件 | "有害软件" for harmful software | `browser/browser/safebrowsing/blockedSite.ftl :: safeb-blocked-harmful-page-title`; `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| hardware acceleration | 硬件加速 | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| DRM | 数字版权管理（DRM） | "DRM" alone on later mentions | `browser/browser/browserContext.ftl :: main-context-menu-eme-learn-more.label` |
| autoscrolling, smooth scrolling | 自动滚屏, 平滑滚动 | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling | 拼写 | "输入时检查拼写" | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| developer tools, Web Console | 开发者工具, Web 控制台 | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | 页面源代码, 检查 | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode | 排障模式 | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | 更新 | "检查更新" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | 配置文件 | | Mozilla's word throughout `browser/browser/profiles.ftl` |
| feedback | 反馈 (意见反馈) | | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | 您的组织 | | Mozilla's word throughout `browser/browser/policies/` |
| AI | AI | "AI 模型", so "AI app" is "AI 应用". Never "人工智能". | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| General, Help, About | 常规, 帮助, 关于 { -brand-short-name } | | `browser/browser/preferences/preferences.ftl :: pane-general-title`; `browser/browser/menubar.ftl :: menu-help.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | 退出 { -brand-short-name }, 重启 { -brand-short-name } | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | 抹去此网站相关数据… | Sval's "Forget this site" is "抹去此网站", "Forget { $site }?" is "抹去 { $site }？" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | 作者, 版本, 上次更新, 主页 | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | 在隐私窗口中运行 | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | 高亮, 批注 | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label`, `pdfjs-comment-floating-button-label` |
| unload (a tab) | 卸载标签页 (Mozilla's) | Sval's sleep is in section 3 | `browser/browser/tabContextMenu.ftl :: tab-context-unload-n-tabs` |

### How Mozilla's Chinese treats its own feature names

A name that works as a brand stays English (Firefox View, Pocket, Relay,
Global Privacy Control), and a name that describes what the feature does is
translated (画中画, 阅读模式, 身份标签页 for Container Tabs, 分屏 for Split
View). Section 3 follows the same line.

## 3. Sval's own terms

A kept English name is written as the English writes it, capital included,
with one space on each side where it touches Chinese. It takes no plural
"s": "所有 Workspace", "3 个 Split".

| English | What it is | Chinese | How it is used | Reason |
|---|---|---|---|---|
| Workspace | A named set of tabs, groups and Splits that a window shows | **Workspace** | "此 Workspace", "在此 Workspace 中", "所有 Workspace", "{ $count } 个 Workspace". "Untitled Workspace" is "未命名 Workspace". | The product's central name. "工作区" would read as a generic word and lose the link to the docs. |
| Workspace panel | The sidebar that lists the Workspace's tabs | **Workspace 面板** | "隐藏 Workspace 面板", "Workspace 面板边缘". "Panel" alone, as a place for the address bar, is "Workspace 面板" too. | "侧栏" is the sidebar beside the page. |
| Workspace switcher | The control at the top of the panel that moves between Workspaces | Workspace 切换器 | | |
| strip (Workspace strip) | The switcher shown as a row of all Workspaces | 横条 (Workspace 横条) | "显示为横条" | A list row (a tab, a group, "rows of pins") is "行". |
| Peek | The small window of its own that a link from another app opens in | Peek | "在 Peek 中打开", "新建 Peek 窗口", "隐私 Peek" | A brand-like name. "预览" is taken by tab previews and the print preview. |
| Quick Peek | A link shown over the current tab, inside the window | Quick Peek | "在 Quick Peek 中打开链接". Never shortened to "Peek", and neither is a verb. | The two features must stay distinguishable. |
| Launcher | The box that searches, switches tabs and runs commands | Launcher | "打开 Launcher", "在 Launcher 中" | Sval capitalises it as a feature name, and it names the feature in the docs. |
| Sval Commands | The Launcher's commands | { -brand-short-name } 命令 | "命令" for a command | Descriptive. |
| Markup | The mode that adds to-dos, comments and highlights to a page | **Markup** | "开始 Markup", "结束 Markup", "Markup 侧栏". The verb "mark up" becomes a phrase with the noun: "此页面无法使用 Markup". | A feature name. |
| Markup Note, note | One to-do, comment or highlight pinned to a page | Markup 笔记; 笔记 | "{ $count } 条 Markup 笔记" | Follows Markup. |
| to-do, comment, highlight | The three kinds of note | 待办, 批注, 高亮 | "已完成的待办", "标为已完成", "重新打开" | 批注 and 高亮 are Mozilla's PDF words. |
| Text, Element, Page (Markup tools) | The tools that add a note to words, a part of the page, or the page | 文字, 元素, 页面 | | |
| Colorshift | A saved change to one site's colors, theme and font | Colorshift | "此网站有 Colorshift", "尚无 Colorshift". The verb "Colorshift this site" is "为此网站设置 Colorshift". | A coined name. |
| Split | Several tabs shown side by side as one row of the Workspace | **Split** | "创建 Split…", "添加到 Split", "在 Split 中", "拆开 Split" for Separate. The verb "split" is "拆分" or "并排显示" by sense. | Kept with the other feature names. Mozilla's own split view is "分屏". |
| Split View | The Split as the toolbar and a screen reader name it | Split 视图 | "Split 视图：{ $titles }" | Follows Split. |
| pane | One page's part of a Split | 窗格 | "向左移动窗格", "交换窗格" | |
| pin (noun), Pins | A site kept above the tabs, one click away | 固定项 | "重命名固定项", "转到固定项 { $number }", "未命名固定项". Verbs from Mozilla: "固定", "取消固定". "Pin to This Workspace" is "固定到此 Workspace". | Mozilla has the verb and no noun. "固定项" is the verb made a thing, and covers a pin that is no longer a tab. |
| pin folder | A folder in the row of pins | 固定项文件夹 | "新建固定项文件夹…" | |
| saved page (of a pin) | The page a pin goes back to | 保存的页面 | "返回保存的页面" | |
| Favorites, favorite | Sval's bookmarks | **收藏夹, 收藏** | See section 4. | |
| Favorites menu | The menu at the top of the Workspace panel that holds Favorites | 收藏夹菜单 | | As Mozilla's "书签菜单". |
| Manage Favorites | The view that moves, renames and deletes Favorites | 管理收藏夹 | | As "管理书签" (`browser/browser/places.ftl :: places-manage-bookmarks.label`). |
| Crosslink Sync | Direct sync between devices on the same or a private network | Crosslink Sync | "开启 Crosslink Sync", "通过 Crosslink Sync" | A brand name. |
| sync (Sval's) | Syncing Workspaces through a folder the user picks | 同步 | "同步与设备", "正在同步…", "立即同步", "停止同步". Status lines: "{ $count } 分钟前已同步". | Mozilla's word. |
| sync folder, shared folder | The folder every device reads and writes | **同步文件夹** | "选择同步文件夹". "The folder your devices share" is "您的设备共用的文件夹". | |
| sync key | The key that unlocks the synced Workspaces | 同步密钥 | | "密钥" as in 通行密钥, 安全密钥. |
| backup key | The sync key in the 52-character form the user saves | 备份密钥 | "输入备份密钥" | |
| backup (of the Workspaces) | A daily copy of the Workspaces on this device | 备份 | "从备份恢复…" | `browser/browser/backupSettings.ftl :: backup-file-path-label` |
| code (Add a device) | The one-time code a new device types | 代码 | "输入代码…", "一次性代码" | |
| fingerprint (of the sync key) | Letters that tell one key from another | 指纹 | | Mozilla's word for a certificate's. |
| Isolated Workspace | A Workspace with sign-ins and cookies of its own | 隔离的 Workspace | "新建隔离的 Workspace". The tag "Isolated" is "已隔离". "Isolate Tab…" is "隔离标签页…", "Stop isolating" is "停止隔离". | |
| shared (Workspace), shared cookie jar | A Workspace that uses the common sign-ins, and that store | 共享的 Workspace; 共享 Cookie 存储 | | |
| sign-ins | Being signed in to sites, as a Workspace or tab holds it | 登录状态 | "独立的登录状态". "Signed out" is "已退出登录". | "登录信息" is Mozilla's word for saved logins, which Sval doesn't keep. |
| agent | An AI app's session that drives Sval | **智能体** | "停止智能体", "允许智能体". First mention in a section: "AI 智能体". Measure word 个. | The word Chinese AI apps and their docs use. "代理" is Mozilla's word for a proxy. |
| agent Workspace | A Workspace an agent works in | 智能体 Workspace | | |
| agent access | The switch that lets AI agents use Sval | 智能体访问 | "通过 Tailscale 的智能体访问" | |
| pair, unpair, paired | Linking an agent to Sval | 配对, 取消配对, 已配对 | "已配对的智能体" | The usual Chinese for pairing devices. |
| take control, give back, hand over | Passing a Workspace or tab between user and agent | 接管, 交还, 移交 | "{ $agent } 正在控制此 Workspace" | |
| site tools | Actions a site offers to agents | 网站工具 | "{ $site } 的工具" | |
| rule, site rule | A saved answer for one site | 规则, 网站规则 | | |
| Open pages, Make changes | The two per-site agent settings | 打开页面, 进行更改 | | |
| tailnet | Tailscale's private network | tailnet | "在您的 tailnet 中" | Tailscale's own word, lowercase as Tailscale writes it. |
| Battery Saver | The mode that draws fewer frames and slows background tabs | **省电模式** | "开启省电模式", "省电模式已开启" | Descriptive, like Picture-in-Picture, so translated. |
| Archive, archived tabs, Never Archive | Sval moves idle tabs out of the Workspace into History | 归档; 已归档的标签页; 永不归档 | "归档标签页", "归档闲置标签页" | |
| idle (tab, Peek) | Not used for a set time | 闲置 | "标签页闲置多久后" | Mozilla's "休眠标签页" is its synced-tabs list of inactive tabs, and 休眠 is Sval's sleep. |
| sleep, awake (tab) | A sleeping tab has given back its memory | 休眠; 唤醒, 保持唤醒 | "让标签页休眠", "休眠中的标签页" | Mozilla's "卸载标签页" is not Sval's term. |
| Satellite Feed | A group that fills itself with a tab per post, pull request or issue | **Satellite Feed** | "新建 Satellite Feed" | A brand-like name, kept as the other feature names are. |
| feed, post | An RSS feed and its items | 订阅源, 帖子 | "订阅源地址" | |
| pull request, merge request, issue | The services' own words | unchanged | | Service terms. |
| Snip | Removes part of the open page until reload | **Snip** as the tool's name, "剪掉" as the verb | "Snip…", "点击要剪掉的内容", "已剪掉。" | "剪切" is Cut. |
| Remove from this site | Removes part of a site on every visit, as a rule | 从此网站移除 | "从 { $site } 移除" | |
| element, removed elements | A part of a page | 元素, 已移除的元素 | "移除规则" for removal rules | |
| Identify as Chrome | Tells a site the browser is Chrome | 标识为 Chrome | | |
| Copy Clean Address, clean address | The page's address without tracking parameters | 复制干净地址, 干净地址 | | |
| tracking parameters | Codes sites add to links | 跟踪参数 | | As Mozilla's "跟踪器". |
| Sval Card, card | The memento card with the user's years and counts | { -brand-short-name } 卡片 | "您的 { -brand-short-name } 卡片", "Arc 卡片" | |
| Your devices, This device's name | The list of syncing devices | 您的设备, 此设备的名称 | | |
| Zero-G | The layout that floats the address bar over the page | Zero-G | "开启 Zero-G", "退出 Zero-G" | Brand name. |
| Link Docking, dock | Rules that send a site's links from other apps to a Workspace | Link Docking; 停靠 | "添加规则，将某个网站的链接停靠到某个 Workspace" | Kept as a feature name. |

## 4. Favorites and bookmarks

Sval calls its own bookmarks Favorites, and the Chinese follows: **收藏夹**
for Favorites as the place and the feature, **收藏** for one favorite and
as the verb. Mozilla already writes "收藏夹" for another browser's
favorites (`browser/browser/migrationWizard.ftl ::
migration-favorites-option-label`), and Safari and Edge use the same word in
Chinese.

- "Add to Favorites" is "添加到收藏夹", "Remove from Favorites" is
  "从收藏夹移除", "Manage Favorites…" is "管理收藏夹…".
- A count is "{ $count } 项收藏".
- **书签** stays for what the English calls bookmarks: another browser's
  bookmarks in import, a bookmarks file ("书签文件"), and the folder names
  "书签工具栏", "书签菜单", "其他书签".
- Firefox's own messages that Sval left alone still say "书签". A search
  keyword list holds both words, so a user who types "书签" finds Favorites.

## 5. Recurring phrases

| English | Chinese | Citation |
|---|---|---|
| Cancel / OK / Done / Save | 取消 / 确定 / 完成 / 保存 | `browser/browser/preferences/formAutofill.ftl :: autofill-cancel-button`, `autofill-save-button`; `browser/browser/search.ftl :: remove-search-engine-button` |
| Not Now | 暂不 | Mozilla's "暂不" throughout its doorhangers |
| Close / Remove / Delete | 关闭 / 移除 / 删除 | section 2 |
| Rename… / Edit… | 重命名… / 编辑… | `browser/browser/places.ftl :: places-edit-bookmark.label` |
| Undo | 撤销 | Mozilla's "撤销", never "撤消" |
| Learn more | 详细了解 | `devtools/client/tooltips.ftl :: devtools-tooltip-learn-more` |
| Try Again / Retry | 重试 | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint-button.label` |
| Allow / Block / Don't Allow | 允许 / 阻止 / 不允许 | section 2 |
| On / Off (a value) | 开启 / 关闭 | rule 13 |
| Default / Custom / None | 默认 / 自定义 / 无 | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-custom.label`; `browser/browser/preferences/fonts.ftl :: fonts-minsize-none.label` |
| Always / Never | 始终 / 永不 | Sval |
| Yes / No | 是 / 否 | Sval |
| Reset / Restore / Restart | 重置 / 恢复 / 重启 | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button` |
| Import / Export… | 导入 / 导出… | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Send | 发送 | Sval |
| Loading… / Syncing… | 正在加载… / 正在同步… | rule 6 |
| Show in Folder | 在文件夹中显示 | `browser/browser/places.ftl :: places-show-in-folder.label` |
| New Folder / Sort by Name | 新建文件夹 / 按名称排序 | `browser/browser/places.ftl :: places-view-sortby-name.label` |
| this site / every site / all sites | 此网站 / 每个网站 / 所有网站 | Sval |
| for { $site } / on { $site } | 对 { $site } / 在 { $site } 上 | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| this page / in private windows | 此页面 / 在隐私窗口中 | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| this Workspace / every Workspace / All Workspaces | 此 Workspace / 每个 Workspace / 所有 Workspace | Sval |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } 无法…" | rule 7 |
| Check your internet connection | 请检查您的互联网连接 | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | 出了点问题。 | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | 未命名… (a page with no title is "无标题页") | `browser/browser/tabbrowser.ftl :: tab-group-name-default`; `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | { $count } 分钟前 | `toolkit/toolkit/about/aboutSupport.ftl :: crashes-time-minutes` |
| Today / Yesterday | 今天 / 昨天 | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | 以及另外 { $count } 个 | Sval |
| Welcome to { -brand-short-name } | 欢迎使用 { -brand-short-name } | Sval |
| Send Feedback… | 发送反馈… | Sval |

**The kind of device.** Write "此设备", "其他设备", "另一台设备", "您的其他
设备". Never write "电脑", "计算机", "手机" or "平板". A platform's name stays
only where the English names something of the platform's own, such as
Finder ("访达" is not used: Sval keeps "Finder"), the Keychain ("钥匙串") or
a key.

## 6. Fluent mechanics for Chinese

### What stays exactly as it is

Message ids, attribute names, variables `{ $name }`, selector keys
(`[one]`, `*[other]`, `[0]`, `[macos]`, `[allow]`…), term and message
references, `PLATFORM()`, literals such as `{ " " }` and `{ "" }`, the
`<kbd>` tag in `launcher-tour-tip`, the separators " · " and "›", symbols
such as ⋮ ⋯ ☰ ⌘ ⌥, every product, company and service name, and technical
tokens (MCP, JSON, HTML, CSV, RSS, DNS, HTTPS, PDF, WebGL, `about:config`,
`sval-mcp`, example hosts and codes, filter syntax, token scopes, pref
names). Comments stay in English.

### What is translated though it looks fixed

- **Access keys** stay the Latin letter the English has. Mozilla's Chinese
  keeps Latin access keys ("新建标签页" with `.accesskey = T` in
  `browser/browser/menubar.ftl :: menu-file-new-tab`), and Gecko shows a
  key that isn't in the label as "(T)" after it. Where the Chinese label
  holds a Latin word, a letter from that word is still not chosen: the
  English letter keeps a menu's keys unique.
- **Search keywords** (`…-keywords`, the Launcher's `…-synonyms`): they are
  matched, never shown. Write the Chinese words a user would type, and keep
  the English ones a Chinese user also types ("pdf", "url", "tab", "dark
  mode"). Include the kept feature name and its Chinese near-synonyms:
  "workspace, 工作区", "收藏夹, 收藏, 书签". Separators stay as the English
  has them (half-width comma and space).
- **Sample content** in first run's pictures: localise freely, as the
  comments say. Keep `first-run-scene-launcher-query` inside the titles and
  suggestions it must match.
- **Key names** written into a message: rule 12.

### Plurals

Chinese has one plural category, `other`. A selector on a number keeps
only `*[other]`, plus every numeric key the English has (`[0]`, `[1]`…)
where the English text for that number differs in more than its plural
form. Where the English `[one]` variant says "this tab" without the number
and `[other]` gives the count, the Chinese keeps the difference with a
`[1]` key, so one tab never reads "这 1 个标签页".

    some-tab-count =
        { $count ->
           *[other] { $count } 个标签页
        }

A count takes a measure word: 个 for tabs, windows, Workspaces, groups,
devices, sites, trackers and agents; 项 for favorites, downloads and
generic items; 条 for notes, rules and history entries; 次 for visits; 天,
小时, 分钟 take none.

### Inserted variables

- A user's name for a Workspace, group, pin or folder goes in “…” wherever
  the English quotes it, with no space inside the marks. A generic noun in
  front keeps the sentence readable: "删除 Workspace“{ $name }”？",
  "群组“{ $name }”".
- A site, a host or an app name stands bare with a space each side: "在
  { $site } 上", "{ $site } 想播放视频。"
- A possessive on a variable is "的": "{ $site } 的工具", "{ $agent } 的
  Workspace".
- "{ $name } Workspace" (`peek-workspace-title`) is "{ $name }
  Workspace": Chinese puts the name first too.
- **Sentence fragments joined in code** (`agents-rule-can-*`,
  `extensions-menu-access-*`, the `-first` and `-later` pairs,
  `site-scope-kind-*`): translate each fragment as a verb phrase that fits
  its frame, "智能体可以{ $can }。" and
  "智能体可以{ $can }，但不能{ $cannot }。" A list the code joins with its own separator is checked in
  the code. A `-first` and `-later` pair differs in English by a capital
  letter only, so the Chinese pair is the same text twice.
- **Color names** have two sets in `common.ftl`, standing alone and inside
  a sentence. Chinese writes both the same way.

### The brand

`{ -brand-short-name }` is "Sval", with a space each side next to Chinese
and none next to full-width punctuation. Possessive with "的":
"{ -brand-short-name } 的设置". "About { -brand-short-name }" is "关于
{ -brand-short-name }". `l10n/zh-CN/brand.ftl` repeats the English values
unchanged.

### Length

Chinese runs shorter than English in characters, and each character is
about two Latin letters wide. The Workspace panel's rows, its footer's sync
status, menu items and the address bar's buttons are narrow: prefer the
shorter of two correct wordings, and drop "您的" and measure words a label
doesn't need.
