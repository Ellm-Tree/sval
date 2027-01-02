# Japanese glossary and style sheet

Rules and terms for translating Sval's UI into Japanese (`ja`). Japanese Sval
shows Mozilla's Japanese for every Firefox message Sval left alone, so Sval's
own Japanese uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/ja/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Japanese keeps the short, direct sentences and
takes Mozilla's polite です・ます register.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Sentences are です・ます体.** No だ・である, no casual forms, no 尊敬語 beyond "ください". | "タブの同期をオンにすると、あなたの他の端末のタブ一覧が表示されます。" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 2 | **"You" is left out.** Where a possessive is needed, write "あなたの". Never "お客様", "君". "Your other devices" is "他の端末". | "あなたの他の端末" (same id); "この端末を使用する人は…" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`) |
| 3 | **A button, menu item or tab label that names an action is a noun or a dictionary-form verb phrase**, with no period: "タブを閉じる", "追加", "保存", "リンクをコピー". A サ変 verb drops する in a label ("タブをピン留め", "ブックマークを管理"). | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`, `fxviewtabrow-pin-tab`; `browser/browser/places.ftl :: places-manage-bookmarks.label` |
| 4 | **A checkbox or switch label ends in "…する"**: "プライベートウィンドウで検索候補を表示する". | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| 5 | **A tooltip that describes an action ends in "…します"**, with no period. A one-sentence description under a setting also may go without a period when Mozilla's pattern is a fragment. A description of two or more sentences ends each with "。". | "新しいプライベートブラウジングウィンドウを開きます ({ $shortcut })" (`browser/browser/browser.ftl :: toolbar-button-new-private-window.tooltiptext`) |
| 6 | **An instruction is "…してください。"** | "インターネット接続を確認して、もう一度試してください。" (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 7 | **A question is "…しますか？"** with the full-width "？". No "本当に" unless the English says "Are you sure". | "{ -brand-short-name } を既定のブラウザーに設定しますか？" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`) |
| 8 | **Something in progress is "…中..."**: "同期中...", "読み込み中...", "再起動中...". | `browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label`; `browser/browser/aboutDialog.ftl :: update-restarting` |
| 9 | **A failure is "…できませんでした。"**, with the thing or Sval as the topic. A standing limit is "…できません。" | "言語ファイルを読み込めませんでした。" (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`) |
| 10 | **The ellipsis is three ASCII periods "..."** wherever the English has "…". | "印刷..." (`browser/browser/menubar.ftl :: menu-file-print.label`) |
| 11 | **Quotation marks around a name or a variable are “…”**, with a half-width space outside each mark when Japanese text adjoins. A UI label quoted inside a sentence goes in half-width square brackets: [設定]. | "検索エンジン “{ $engineName }” を追加します" (`browser/browser/browser.ftl :: search-one-offs-add-engine.tooltiptext`); "[データを復元] をクリックして…" (`browser/browser/backupSettings.ftl :: backup-file-moz-browser-restore-step-2-1`) |
| 12 | **A half-width space separates Japanese text from Latin letters, digits and placeables** on both sides: "{ -brand-short-name } を再起動", "Cookie とサイトデータ", "{ $count } 個のタブ". No space next to 、。？！ or inside brackets. | `browser/browser/aboutRestartRequired.ftl :: restart-button-label`; `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| 13 | **Punctuation:** "、" and "。" in sentences, full-width "？" and "！", half-width parentheses with a space outside "… (可能な場合)", half-width colon ":". | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`; "これは { $site } の以下のデータをすべて消去します:" (`browser/browser/clearDataForSite.ftl :: clear-data-for-site-list`) |
| 14 | **Katakana loanwords keep the final long vowel**: ユーザー, ブラウザー, フォルダー, サーバー, コンピューター, メモリー, パラメーター, フィルター. | "既定のブラウザー" (`browser/browser/preferences/preferences.ftl :: home-default-browser-title.label`); "新しいフォルダー" (`browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`) |
| 15 | **Keys keep their Latin names**: Ctrl, Shift, Alt, Enter, Esc, Del, Backspace, Tab. Space is "スペースキー", arrows "矢印キー". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`; "一時停止 (スペースキー)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 16 | **On and off are "オンにする/オフにする"**, the state "オンです/オフです", a bare value "オン/オフ". | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`, `appmenuitem-fxa-sync-off-title`; `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label` |
| 17 | **No "お願いします", no "！"** unless the English has "please" or "!". | |
| 18 | **A path through Settings keeps "›"** with Sval's category names as translated: "設定 › 同期と端末". Another product's menus use the labels that product shows in Japanese. | Sval |

Sval's English style rules that carry over: name the thing every time
(Japanese repeats the noun naturally; avoid "それ", "これら"), one main idea
per sentence, no slogans, say what happens and stop.

## 2. Firefox terms

| English | Japanese | Citation |
|---|---|---|
| tab | タブ. "新しいタブ", "タブを閉じる", "開いているタブ" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | ウィンドウ | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | プライベートウィンドウ. Private Browsing is "プライベートブラウジング" | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| bookmark | ブックマーク (another browser's, and a bookmarks file). Sval's own are お気に入り (section 4) | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| Bookmarks Toolbar | ブックマークツールバー | `browser/browser/browser.ftl :: bookmarks-toolbar.toolbarname` |
| history | 履歴. "最近の履歴を消去...", "閲覧履歴" | `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| browsing data | 閲覧データ | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | ダウンロード | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension, add-on, theme | 拡張機能, アドオン, テーマ. Light "ライト", dark "ダーク" | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme` |
| cookie, site data, cache | Cookie, サイトデータ, キャッシュ | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`; `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | トラッカー. Tracking is "追跡" | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinting | フィンガープリント採取. Protection: "フィンガープリント採取防止". A key's or certificate's fingerprint is "フィンガープリント" | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | 広告 | |
| permission | 許可設定 (a site's settings), 権限 (what an extension or agent may do) | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | カメラ, マイク, 位置情報, 通知 | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-location2.label` |
| autoplay | 自動再生. Sval's "Video and audio" is "動画と音声" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | ポップアップ | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| address bar, address | アドレスバー, アドレス. "URL" only where the English says URL | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| search engine, search suggestions | 検索エンジン, 検索候補 | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| search (verb) | 検索 | `browser/browser/browser.ftl :: navbar-search.title` |
| password, password manager | パスワード, パスワードマネージャー | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | ログイン, ログアウト. Never サインイン | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| passkey, security key | パスキー, セキュリティキー. "PIN" stays | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| sync | 同期. "今すぐ同期", "同期中..." | `browser/browser/preferences/preferences.ftl :: prefs-sync-now-button-2.label` |
| device | **端末**. "この端末", "他の端末". Never デバイス for the user's device (Mozilla keeps デバイス for hardware such as "VR デバイス") | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | 設定 | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | サイト; ウェブサイト where the English says website or the sentence needs the full word | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| page, blank page, home page | ページ, 空白ページ, ホームページ | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| link | リンク. "リンクを新しいタブで開く" | `browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label` |
| pin, unpin (verb) | ピン留め, ピン留めを外す | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | キーボードショートカット, ショートカット | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar, sidebar, menu | ツールバー, サイドバー, メニュー. Sidebar is the one beside the page, never the Workspace panel | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | ピクチャーインピクチャー | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | リーダービュー | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | 全画面表示 | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | スクリーンショット | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | ズーム, 拡大, 縮小, 等倍 | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label` |
| reload | 再読み込み | `browser/browser/customkeys.ftl :: customkeys-nav-reload` |
| print, translate | 印刷, 翻訳 | `browser/browser/menubar.ftl :: menu-file-print.label` |
| clipboard | クリップボード | |
| folder, separator | フォルダー, 区切り | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | タブグループ. Sval's "group" alone is "グループ" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view (Mozilla's) | 分割ビュー. Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| recently closed tabs | 最近閉じたタブ; "最後に閉じたタブを開き直す" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | タブをミュート, タブのミュートを解除 | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause, resume | 再生, 一時停止, 再開 | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | 既定のブラウザー. "Default" is "既定" | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | 証明書 | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode, DNS over HTTPS | HTTPS-Only モード, DNS over HTTPS. "Secure DNS" is "安全な DNS" | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label`, `preferences-doh-radio-default.description` |
| hardware acceleration | ハードウェアアクセラレーション | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| developer tools, Web Console, page source, Inspect | 開発ツール, ウェブコンソール, ページのソース, 調査 | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/browserContext.ftl :: main-context-menu-inspect.label` |
| update, restart, quit | 更新, 再起動, 終了 | `browser/browser/aboutRestartRequired.ftl :: restart-button-label`; `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| profile | プロファイル | |
| your organization | 所属組織 | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | AI | |
| Forget About This Site… | このサイトのデータを消去... Sval's "Forget this site" is "このサイトを忘れる" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | 作者, バージョン, 最終更新日, ホームページ | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label` |
| highlight, comment | ハイライト (Markup), コメント. In the PDF toolbar a highlight is "強調", Mozilla's word there | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label`, `pdfjs-comment-floating-button-label` |
| to-do | ToDo | `browser/browser/newtab/newtab.ftl :: newtab-widget-message-copy` |

How Mozilla's Japanese treats feature names: a branded name stays in Latin
letters (Firefox View, Pocket, Firefox Home, Firefox Suggest in
`toolkit/toolkit/branding/brandings.ftl`), and a descriptive name becomes
katakana or Japanese (リーダービュー, ピクチャーインピクチャー, コンテナータブ,
分割ビュー).

## 3. Sval's own terms

A kept Latin name takes Japanese particles with a half-width space on each
side: "この Workspace を削除", "Quick Peek で開く". It has no plural form.

| English | Japanese | Notes |
|---|---|---|
| Workspace | **Workspace** | "この Workspace", "すべての Workspace", "Workspace 名". "Untitled Workspace" is "名称未設定の Workspace" |
| Workspace panel | Workspace パネル | "panel" alone is the same. Never サイドバー |
| Workspace switcher; strip | Workspace スイッチャー; ストリップ | A list row is "行" |
| Peek, Quick Peek | Peek, Quick Peek | "Peek で開く", "新しい Peek ウィンドウ". Never shortened, never a verb |
| Launcher | **ランチャー** | An everyday Japanese loanword, so katakana as Mozilla does for descriptive names |
| Sval Commands | { -brand-short-name } コマンド | "command" is コマンド |
| Markup; Markup Note, note | Markup; Markup メモ, メモ | "Markup を開始", "Markup サイドバー" |
| to-do, comment, highlight | ToDo, コメント, ハイライト | "完了した ToDo" |
| Colorshift | Colorshift | "このサイトには Colorshift があります" |
| Split; Split View; pane | Split; Split ビュー; ペイン | The verb "split" is "分割". "Split を作成...", "Split に追加" |
| pin (noun), pin folder | ピン, ピンフォルダー | Verbs from Mozilla: ピン留め, ピン留めを外す |
| saved page (of a pin) | 保存したページ | |
| Favorites | **お気に入り** | Section 4. "お気に入りに追加", "お気に入りを管理..." |
| Crosslink Sync | Crosslink Sync | |
| sync folder, sync key, backup key | 同期フォルダー, 同期キー, バックアップキー | |
| backup (of Workspaces) | バックアップ | "バックアップから復元..." |
| code, one-time code | コード, ワンタイムコード | |
| Isolated Workspace | 隔離 Workspace | Tag "隔離". "タブを隔離...", "隔離を解除". Shared: "共有" |
| sign-ins | ログイン状態; "ログイン" in compounds | |
| agent, AI agent | エージェント, AI エージェント | "エージェントの Workspace", "エージェントアクセス" |
| pair, unpair, paired | ペアリング, ペアリングを解除, ペアリング済み | |
| take control, give back, hand over | 操作を引き継ぐ, 返す, 渡す | |
| site tools | サイトツール | |
| rule, site rule | ルール, サイトルール | |
| tailnet | tailnet | Tailscale's word |
| Battery Saver | バッテリーセーバー | |
| Archive, archived tabs | アーカイブ, アーカイブしたタブ | |
| idle | 未使用 ("使っていない" in a sentence) | Mozilla's "休止中" is left for its inactive tabs |
| sleep, awake | スリープ, スリープさせない | |
| Satellite Feed; feed, post | Satellite Feed; フィード, 投稿 | |
| pull request, merge request, issue | unchanged services' words: プルリクエスト, マージリクエスト, Issue | |
| Snip | Snip as the name; the verb is "取り除く" | "切り取り" is Cut |
| Remove from this site | このサイトから削除 | |
| element, removed elements | 要素, 削除した要素 | |
| Identify as Chrome | Chrome として認識させる | |
| Copy Clean Address | クリーンなアドレスをコピー | |
| tracking parameters | 追跡パラメーター | |
| Sval Card | { -brand-short-name } カード | |
| Zero-G | Zero-G | |
| Link Docking, dock | Link Docking, ドッキング | |
| Home (Sval Home) | { -brand-short-name } ホーム | |
| protections | 保護 | |
| blocking; No, Balanced, Strict Blocking; Custom | ブロック; ブロックなし, バランス, 厳格; カスタム | Mozilla: "厳格モード", "カスタム" |
| filter list, My filters | フィルターリスト, マイフィルター | |
| allowed domains | 許可したドメイン | |
| fingerprinting exception | フィンガープリント採取防止の例外 | |
| notices; prompt; choices | お知らせ; 確認; 設定 | |
| Drafts | 下書き | |
| share (SMB) | 共有フォルダー | |
| Keychain, Credential Manager, keyring | キーチェーン, 資格情報マネージャー, キーリング | The systems' own Japanese names |
| release candidate | リリース候補版 | |

## 4. Favorites and Mozilla's "ブックマーク"

- Sval's own bookmarks are **お気に入り** wherever Sval's English says
  Favorites or favorite. Mozilla uses the same word for another browser's
  favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`).
- Where Sval's English says **bookmark** (another browser's bookmarks, a
  bookmarks file, an HTML export) the Japanese says **ブックマーク**.
- Firefox's own untouched pages still say ブックマーク. The two words name the
  same objects there. Never explain this in the UI and never write
  "お気に入り (ブックマーク)".

## 5. Recurring phrases

| English | Japanese | Citation |
|---|---|---|
| this device / another device / your other devices | この端末 / 別の端末 / 他の端末 | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| Learn more / More information | 詳細情報 | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | 再試行; in a sentence "もう一度試してください" | `browser/browser/downloads.ftl :: downloads-cmd-retry.tooltiptext` |
| Not now | 後で | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Deny | 許可 / 許可しない / 拒否 | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label` |
| Always allow / Always deny / Ask first | 常に許可 / 常に拒否 / 毎回確認 | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Block / Allowed / Blocked | ブロック / 許可 / ブロック | `browser/chrome/browser/sitePermissions.properties :: state.current.blocked` |
| Cancel, OK, Done, Save, Close | キャンセル, OK, 完了, 保存, 閉じる | `browser/browser/browser.ftl :: bookmark-panel-cancel.label` |
| Dismiss | 閉じる | Sval |
| Remove / Delete / Clear | 削除 / 削除 / 消去 | `toolkit/toolkit/about/aboutAddons.ftl :: remove-addon-button`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Add, Edit, Rename, Change… | 追加, 編集, 名前を変更, 変更... | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Choose… | 選択... | Sval |
| Open, Open in New Tab / Window / Private Window | 開く, 新しいタブで開く / 新しいウィンドウで開く / 新しいプライベートウィンドウで開く | `browser/browser/places.ftl :: places-open-in-tab.label` |
| Back, Continue, Next, Skip | 戻る, 続行, 次へ, スキップ | `browser/browser/sync.ftl :: sync-setup-verify-continue` |
| Undo / Redo | 元に戻す / やり直し | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label` |
| "You can't undo this." | この操作は取り消せません。 | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Select All | 切り取り / コピー / 貼り付け / すべて選択 | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label` |
| Copied | コピーしました | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Show / Hide | 表示 / 隠す | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Turn on / Turn off; On / Off | オンにする / オフにする; オン / オフ | rule 16 |
| Default, Custom, Always, Never, None | 既定, カスタム, 常に, しない, なし | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-custom.label` |
| Reset, Restore, Restart | リセット, 復元, 再起動 | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Import / Export | インポート / エクスポート | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-export` |
| Send | 送信 | |
| Loading… / Syncing… | 読み込み中... / 同期中... | `browser/browser/newtab/newtab.ftl :: newtab-discovery-empty-section-topstories-loading` |
| Show in Folder; Show in Finder | フォルダーで表示; Finder に表示 | `browser/browser/places.ftl :: places-show-in-folder.label` |
| New Folder | 新しいフォルダー | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label` |
| this site / every site / for { $site } | このサイト / すべてのサイト / { $site } の | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-list` |
| in private windows | プライベートウィンドウで | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } は…できませんでした。" or "…できませんでした。" | rule 9 |
| Check your internet connection | インターネット接続を確認してください | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | 何か問題が発生しました。 | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | 名称未設定の… | Sval |
| { $count } minutes ago | { $count } 分前 | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | 今日 / 昨日 | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| Welcome to { -brand-short-name } | { -brand-short-name } へようこそ | Sval |

**The kind of device.** Write "この端末", "別の端末", "他の端末". Never
"コンピューター", "パソコン", "スマートフォン", "携帯" or "タブレット", except
where the English names one specific thing of a platform (Finder, a Mac).

## 6. Fluent mechanics for Japanese

- **Unchanged:** message and term ids, attribute names, variables, selector
  keys, `PLATFORM()`, literals such as `{ " " }`, `<kbd>` tags, " · ", "›",
  symbols, product and service names, technical tokens, example addresses.
- **Plurals:** Japanese has one CLDR category. A selector on a number keeps
  only `*[other]`, plus any exact-number key (`[0]`, `[1]`) whose English
  says something different from the counted form. A `[one]` key is dropped,
  because Japanese never selects it. Every variable still appears in the
  remaining variant.
- **Counters:** "{ $count } 個のタブ" (`browser/browser/tabbrowser.ftl ::
  tabbrowser-confirm-close-tabs-title`), "{ $count } 件" for rules, notes,
  results and other items, "{ $count } 台の端末", "{ $count } 分前 / 時間前 /
  日前". The number comes before the counter with a half-width space on each
  side of the placeable.
- **No case, gender or article.** A variable takes a particle directly:
  "{ $site } の", "“{ $name }” を削除しますか？". Possessive "X's" is "X の".
- **Word order:** the verb comes last, so a variable that ends an English
  sentence moves inside. Fragments joined in code (`agents-rule-can-*`,
  `-first`/`-later` pairs) are written to fit their frame: the frame is
  "エージェントは { $can }できます。" style only if every fragment fits it.
  Otherwise each fragment is a noun phrase and the frame lists them.
- **Access keys:** Mozilla's Japanese keeps the Latin letter of the English
  label, and Gecko appends it as "(N)" when the label lacks the letter
  (`browser/browser/menubar.ftl :: menu-file-new-tab`). Copy the English
  access key unchanged.
- **Search keywords and synonyms** are matched, never shown: give Japanese
  words a user would type (kana and kanji), and keep the English ones.
- **The brand:** `{ -brand-short-name }` takes particles with a space:
  "{ -brand-short-name } を", "{ -brand-short-name } について"
  (`browser/browser/appmenu.ftl :: appmenu-about.label`). `brand.ftl` repeats
  the English values.
- **Firefox messages Mozilla's Japanese names Mozilla or Firefox in** where
  the English names neither need Sval's own text: `--check` lists them as
  missing. Japanese has three that German lacks, in
  `firefox/browser/browser/profile/default-bookmarks.ftl` and
  `firefox/browser/langpack-metadata.ftl`.
- **Length:** Japanese is compact, but the Workspace panel is narrow. Drop
  particles only where Mozilla does (labels such as "今すぐ同期").
