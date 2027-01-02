# Ukrainian glossary and style sheet

Rules and terms for translating Sval's UI into Ukrainian (`uk`). Ukrainian
Sval shows Mozilla's Ukrainian for every Firefox message Sval left alone, so
Sval's own Ukrainian uses Mozilla's words and register. A citation is a file
under Mozilla's `firefox-l10n/uk/` and a message id, as `file :: id`. "Sval"
in a citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "ви"**, lowercase inside a sentence, with "ваш/ваша/ваші" and "свій" where the subject is the user. Never "ти". Mozilla never capitalises "ви" mid-sentence. | "Інші люди можуть бачити, коли ви переходите на нову вкладку." (`browser/browser/browser.ftl :: sharing-warning-screen`); "Хочете побачити тут свої вкладки з інших пристроїв?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive**, verb first. | "Закрити вкладку" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Відкрити посилання в новій вкладці" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`) |
| 3 | **An instruction in a sentence is the plural imperative.** | "Перевірте інтернет-з'єднання і повторіть спробу." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on names only. | "Стерти недавню історію…" (`browser/browser/menubar.ftl :: menu-history-clear-recent-history.label`) |
| 5 | **A question in a dialog title stays a question**, an infinitive with "?". | "Дозволити { $host } встановити додаток?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`) |
| 6 | **Something in progress is a verbal noun with "…".** | "Завантаження…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "Синхронізація…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Перезапуск…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "Не вдалося …"**, or "{ -brand-short-name } не може / не зміг …" where the English names Sval. | "{ $addonName } не вдалося встановити, тому що …" (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`) |
| 8 | **The ellipsis is the single character "…"**, no space before it. | "Друкувати…" (`browser/browser/menubar.ftl :: menu-file-print.label`) |
| 9 | **Quotation marks are “…”**, as Mozilla's newer Ukrainian strings have them (185 strings, and no «…»). | "Додати пошукову систему “{ $engineName }”" (`browser/browser/browser.ftl :: search-one-offs-add-engine.aria-label`) |
| 10 | **The apostrophe is the straight "'"**: "з'єднання", "ім'я", "запам'ятати", "під'єднати". | "Запам'ятати це рішення" (`browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox`) |
| 11 | **Key names stay Latin**: Ctrl, Shift, Alt, Enter, Esc, Del, Tab, Backspace, joined with "+". Space is "Пробіл", arrow keys are "клавіші зі стрілками". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`; "Пауза (Пробіл)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 12 | **A dash between clauses is " – "** (en dash with spaces), which Mozilla uses four times as often as "—". Prefer a sentence with a verb over a dash. | Mozilla's files |
| 13 | **On and off are "увімкнути/вимкнути"** for the action and "увімкнено/вимкнено" for the state. | "DNS через HTTPS вимкнено" (`browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`) |
| 14 | **No "будь ласка"** unless the English says "please". No exclamation mark unless the English has one. | |
| 15 | **A path through Settings keeps "›"** with Sval's category names as translated: "Налаштування › Синхронізація і пристрої". | Sval |
| 16 | **"в/у" and "і/й/та" follow euphony**: "у" between consonants and at a sentence start before a consonant, "в" after a vowel. Before a Latin name choose by how the name sounds: "у Workspace", "в Quick Peek" after a vowel. | Mozilla's files |

Sval's English style rules carry over: name the thing every time, one main
idea per sentence, no slogans, say what happens and stop. Use everyday
words: "можна" over "є можливість", active verbs over "-ться" passives
where a subject exists, never the "-но/-то" form with an instrumental agent.

## 2. Firefox terms

| English | Ukrainian | Note | Citation |
|---|---|---|---|
| tab | вкладка (f) | "Нова вкладка", "Закрити вкладку" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | вікно (n) | "Нове вікно" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | приватне вікно | "Приватне вікно", "у приватних вікнах". Private Browsing is "Приватний перегляд". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | закладка (f) | Another browser's bookmarks and a bookmarks file. Sval's own are "Обране" (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Панель закладок, Меню закладок, Інші закладки | | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle` |
| history | історія (f) | "Стерти недавню історію…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| browsing data | дані перегляду | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | завантаження (n) | verb "завантажити" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | розширення (n) | | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| add-on | додаток (m) | | `browser/browser/preferences/preferences.ftl :: sync-engine-addons2.label` |
| theme | тема (f) | Light "Світла", dark "Темна" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme` |
| cookie | файл cookie, файли cookie | "Файли cookie та дані сайтів" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | дані сайтів | | same |
| cache | кеш (m) | | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | елемент стеження | Tracking protection is "захист від стеження" | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinting, fingerprinter | зчитування цифрового відбитка; засіб зчитування цифрового відбитка | A key's fingerprint is "відбиток". | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label` |
| ad | реклама (mass noun); "оголошення" for counted ads | | Mozilla's files |
| permission | дозвіл (m), дозволи | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-permissions-heading` |
| camera, microphone, location, notifications | камера, мікрофон, розташування, сповіщення | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-location2.label`, `permissions-notification2.label` |
| autoplay | автовідтворення (n) | | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | спливне вікно | | `browser/browser/preferences/preferences.ftl :: permissions-block-popups2.label` |
| virtual reality | віртуальна реальність | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| address bar | панель адреси | Mozilla's current word; "адресний рядок" is the older one. | `browser/browser/newtab/newtab.ftl :: bookmarks-toolbar-callout-1-subtitle` |
| address (URL) | адреса (f) | "Введіть адресу" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | пошукова система | | `browser/browser/browser.ftl :: search-one-offs-add-engine.aria-label` |
| search | Пошук (noun, button); "шукати" | | `browser/browser/browser.ftl :: navbar-search.title` |
| search suggestions | пошукові пропозиції | | `browser/browser/browser.ftl :: urlbar-group-search-suggestions.label` |
| keyword | ключове слово | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password | пароль (m) | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | менеджер паролів | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | увійти, вийти | | `browser/browser/preferences/preferences.ftl :: sync-sign-out2.label` |
| username | ім'я користувача | | Mozilla's files |
| passkey | ключ доступу | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | ключ безпеки | The code is "PIN-код". | Sval |
| sync | синхронізація (f); синхронізувати | "Синхронізація…", "Синхронізувати зараз" | `browser/browser/preferences/preferences.ftl :: prefs-sync-now-button-2.label` |
| device | пристрій (m), пристрої | "на цьому пристрої" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | налаштування (n) | one setting is "параметр" | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | сайт (m) | Mozilla has "сайт" three times as often as "вебсайт". | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| page | сторінка (f) | "вебсторінка" for web page | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label` |
| home page | домівка (f) | Sval Home is "Домівка { -brand-short-name }". | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | посилання (n) | "Копіювати посилання" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin, unpin (verb) | закріпити, відкріпити | "Закріпити вкладку" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | комбінація клавіш | Every "shortcut" that is keys. | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | панель інструментів | | `browser/browser/customizeMode.ftl` |
| sidebar | бічна панель | The sidebar beside the page (History, Markup). | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | меню, контекстне меню | | Mozilla's files |
| Picture-in-Picture | Зображення в зображенні | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | режим читання | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | на весь екран; повноекранний режим | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | знімок екрана | | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | масштаб (m) | "Збільшити", "Зменшити", "Дійсний розмір" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label` |
| reload | оновити (a page); "перезавантажити" in sentences | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | друкувати | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | перекласти | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | буфер обміну | | Mozilla's files |
| folder | тека (f) | Never "папка". "Нова тека", "Показати у теці" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | роздільник | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | група вкладок; "група" alone | "Нова група", "Розгрупувати вкладки" | `browser/browser/tabbrowser.ftl :: tab-context-new-group.label` |
| inactive tabs | неактивні вкладки | Sval's "idle" is "неактивний". | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | недавно закриті вкладки | Reopen is "Відновити останню закриту вкладку" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | вимкнути звук, увімкнути звук | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause | відтворити, пауза | A download: "Пауза", "Продовжити" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | типовий браузер | | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt` |
| certificate | сертифікат | | Mozilla's files |
| HTTPS-Only Mode | HTTPS-режим | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS через HTTPS | Secure DNS is "Захищений DNS" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message` |
| proxy | проксі (m, indeclinable) | | Mozilla's files |
| deceptive site, malware | шахрайський сайт, зловмисне програмне забезпечення | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| hardware acceleration | апаратне прискорення | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| scrolling | прокручування | | `browser/browser/preferences/preferences.ftl :: browsing-use-smooth-scrolling.label` |
| spelling, dictionary | правопис, словник | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| font, language | шрифт, мова | | Mozilla's files |
| developer tools, Web Console | інструменти розробника, вебконсоль | | `browser/browser/browser.ftl :: quickactions-inspector2` |
| page source, Inspect | програмний код сторінки, Дослідити | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label` |
| Troubleshoot Mode | режим усунення проблем | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | оновлення (n) | "Перевірити оновлення" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile, feedback | профіль, відгук | | Mozilla's files |
| your organization | ваша організація | | Mozilla's files |
| AI | ШІ | "модель ШІ", "програма ШІ", "помічник ШІ" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| app | програма (f) | | Mozilla's files |
| quit, restart | Закрити { -brand-short-name } / Вийти, Перезапустити | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| Forget About This Site… | Забути про цей сайт… | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| backup | резервна копія | | `browser/browser/backupSettings.ftl :: backup-file-path-label` |
| unload (a tab) | вивантажити | Mozilla's word for what Sval calls sleep; Sval's own is in section 3. | `browser/browser/tabbrowser.ftl :: tab-context-unload-tabs.label` |

Mozilla keeps branded feature names in English (Firefox View, Relay) and
translates descriptive ones (Зображення в зображенні, Домівка Firefox).
Mozilla's brand is masculine in the past tense: "{ -brand-short-name }
заблокував …" (`browser/browser/addonNotifications.ftl ::
addon-install-error-not-signed`). Sval follows both.

## 3. Sval's own terms

A kept English name is never declined and takes no ending. Ukrainian shows
the case and number on a word beside the name: a pronoun, an adjective, a
numeral or a generic noun ("цей Workspace", "в усіх Workspace", "у вікні
Peek", "режим Markup"). Kept names are masculine unless noted.

| English | Ukrainian | How it is used |
|---|---|---|
| Workspace | **Workspace** (m, plural unchanged) | "цей Workspace", "у цьому Workspace", "усі Workspace", "інші Workspace", "назва Workspace", "Workspace без назви". Where nothing beside the word can show the plural, write "простори Workspace". |
| Workspace panel | панель Workspace (f) | "приховати панель Workspace", "край панелі Workspace". Never "бічна панель", which is the sidebar beside the page. |
| Workspace switcher | перемикач Workspace | |
| strip | смуга (смуга Workspace) | A row in a list is "рядок". |
| Peek | Peek | "відкрити у вікні Peek", "Нове вікно Peek", "приватне вікно Peek" |
| Quick Peek | Quick Peek | "Відкрити посилання в Quick Peek". Never shortened to Peek, never a verb. |
| Launcher | Launcher | "відкрити Launcher", "у Launcher", "розділи Launcher" |
| Sval Commands | Команди { -brand-short-name } | "команда" for a command |
| Markup | Markup | "Почати Markup", "Завершити Markup", "бічна панель Markup" |
| Markup Note, note | нотатка Markup; нотатка (f) | |
| to-do, comment, highlight | завдання (n), коментар (m), виділення (n) | "Виконані завдання", "Позначити виконаним" |
| Colorshift | Colorshift | "Цей сайт має Colorshift" |
| Split | Split | "Створити Split…", "Додати до Split", "у Split". The verb "split" is "розділити". |
| Split View | режим Split | |
| pane | область (f) | "Перемістити область ліворуч" |
| pin (noun) | закріплений сайт (m); "закріплене" (n) as a short heading | "Перейменувати закріплений сайт", "Закріплені сайти". Verbs are Mozilla's "закріпити", "відкріпити". |
| pin folder | тека закріплених сайтів | |
| saved page (of a pin) | збережена сторінка | |
| Favorites, favorite | **Обране** (n, singular); one item is "елемент обраного" or "сторінка в обраному" | See section 4. |
| Favorites menu | меню “Обране” | |
| Crosslink Sync | Crosslink Sync | "увімкнути Crosslink Sync", "через Crosslink Sync" |
| sync folder | тека синхронізації | |
| sync key | ключ синхронізації | |
| backup key | резервний ключ | |
| backup (of the Workspaces) | резервна копія | |
| code (Add a device) | код; "одноразовий код" | |
| fingerprint (of the sync key) | відбиток | |
| Isolated Workspace | ізольований Workspace | Tag "Isolated" is "Ізольовано". "Ізолювати вкладку…", "Скасувати ізоляцію". |
| shared (Workspace), shared cookie jar | спільний Workspace; спільне сховище cookie | |
| sign-ins | входи на сайти; "входи" on second mention | "власні входи на сайти". "Signed out" is "ви вийшли". |
| agent | агент (m, animate: acc. "агента") | First mention in a section "агент ШІ". |
| agent Workspace | Workspace агента | |
| agent access | доступ агентів | |
| pair, unpair, paired | під'єднати, від'єднати, під'єднаний | "Під'єднані агенти" |
| take control, give back, hand over | перебрати керування, повернути, передати | |
| site tools | інструменти сайту | |
| rule, site rule | правило, правило для сайту | |
| tailnet | tailnet (m) | "у вашій мережі tailnet" |
| Battery Saver | Заощадження заряду | "Увімкнути заощадження заряду" |
| Archive, archived tabs, Never Archive | архівувати; Архівовані вкладки; Ніколи не архівувати; "Архів" | |
| idle | неактивний | |
| sleep, awake (tab) | сон; "приспати", "спляча вкладка", "не присипляти", "розбудити" | Sval's own words; Mozilla's "вивантажити" is about:processes jargon. |
| Satellite Feed | Satellite Feed (m) | "Новий Satellite Feed" |
| feed, post | стрічка (f), допис (m) | "адреса стрічки" |
| pull request, merge request, issue | unchanged | |
| Snip | Snip as the tool's name; verb "прибрати" | "Вирізати" is Cut. |
| Remove from this site | Вилучити з цього сайту | |
| element, removed elements | елемент, вилучені елементи | |
| Identify as Chrome | Представлятися як Chrome | |
| Copy Clean Address | Копіювати чисту адресу | |
| tracking parameters | параметри стеження | |
| Sval Card | картка { -brand-short-name } | |
| Zero-G | Zero-G | |
| Link Docking, dock | Link Docking; "спрямовувати" | |
| Home (Sval Home) | Домівка { -brand-short-name } | |
| protections | захист (m, singular) | "Захист для цього сайту" |
| blocking; No, Balanced, Strict Blocking; Custom | блокування; Без блокування, Збалансоване блокування, Суворе блокування; Власне | |
| filter list, My filters | список фільтрів, Мої фільтри | |
| trusted scriptlets | довірені скриптлети | |
| allowed domains | дозволені домени | |
| fingerprinting exception | виняток із захисту від зчитування відбитка | |
| notices | повідомлення | "сповіщення" is a site's notifications. |
| prompt | запит | |
| choices (for a site) | налаштування | |
| Drafts | Чернетки | |
| share (SMB) | спільна тека | |
| Keychain, keyring, Credential Manager | В'язка ключів (macOS), в'язка ключів (Linux), Диспетчер облікових даних (Windows) | |
| release candidate | реліз-кандидат | |
| Privacy Pass, Session Link | unchanged | |

## 4. Favorites and Mozilla's "закладки"

- Sval's English calls its own bookmarks Favorites, and the Ukrainian calls
  them **Обране**, the word Mozilla has for another browser's favorites
  (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`).
  "Додати до обраного", "Вилучити з обраного", "Керувати обраним…".
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **закладки**.
- The places Firefox built and Sval left alone still say "Закладки". Don't
  explain this in the UI.
- A bookmarklet is "букмарклет".

## 5. Recurring phrases

| English | Ukrainian | Citation |
|---|---|---|
| Learn more | Докладніше | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more2` |
| Try again | Повторити спробу; "… і повторіть спробу." | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| Not now | Не зараз | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Дозволити / Не дозволяти / Ніколи не дозволяти | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label` |
| Deny / Always allow / Always deny / Allow Once | Заборонити / Завжди дозволяти / Завжди забороняти / Дозволити один раз | Sval |
| Block / Allowed / Blocked | Блокувати / Дозволено / Заблоковано | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed` |
| Ask / Always ask / Ask first | Запитувати / Завжди запитувати / Спершу запитувати | Mozilla's files |
| Remember | запам'ятати | `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save / Close | Скасувати / OK / Готово / Зберегти / Закрити | `browser/browser/browser.ftl :: bookmark-panel-cancel.label` |
| Dismiss | Закрити | Sval |
| Remove | Вилучити | Mozilla's files |
| Delete | Видалити | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | Стерти ("Очистити" for a field or list) | `browser/browser/customkeys.ftl :: customkeys-clear` |
| Forget | Забути | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Change / Rename | Додати / Змінити / Змінити / Перейменувати | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Choose… | Вибрати… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open in New Tab / New Window / Private Window | Відкрити в новій вкладці / в новому вікні / в приватному вікні | `browser/browser/places.ftl :: places-open-in-tab.label` |
| Back / Continue / Next / Skip | Назад / Продовжити / Далі / Пропустити | `browser/browser/sync.ftl :: sync-setup-verify-continue` |
| Undo / Redo | Повернути / Повторити | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label` |
| "You can't undo this." | Цю дію неможливо скасувати. | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied / Select All | Вирізати / Копіювати / Вставити / Скопійовано / Вибрати все | `toolkit/toolkit/global/textActions.ftl` |
| Show / Hide | Показати / Приховати | Mozilla's files |
| Turn on / Turn off; On / Off | Увімкнути / Вимкнути; Увімкнено / Вимкнено | `browser/browser/preferences/permissions.ftl :: permissions-button-off.label` |
| Default / Custom / Always / Never / None | Типово (типовий) / Власне / Завжди / Ніколи / Немає | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-custom.label` |
| Yes / No | Так / Ні | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Скинути / Відновити / Перезапустити | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Import / Export… / Send | Імпортувати / Експортувати… / Надіслати | Mozilla's files |
| Loading… / Syncing… | Завантаження… / Синхронізація… | rule 6 |
| Sort by Name | Впорядкувати за назвою | `browser/browser/places.ftl :: places-view-sortby-name.label` |
| this site / on this site / every site | цей сайт / на цьому сайті / кожен сайт | Mozilla's files |
| this device / on this device / another device / your other devices | цей пристрій / на цьому пристрої / інший пристрій / ваші інші пристрої | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| Something went wrong. | Щось пішло не так. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | … без назви | `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | { $count } хв тому | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Сьогодні / Вчора | Mozilla's files |
| Welcome to { -brand-short-name } | Вітаємо в { -brand-short-name } | Sval |

**The kind of device.** Write "цей пристрій", "інший пристрій", "ваші інші
пристрої". Never "комп'ютер", "телефон" or "планшет", unless the English
names something of one platform's own, such as Finder or a key.

## 6. Fluent mechanics for Ukrainian

- **Unchanged:** message ids, attribute names, variables, selector keys,
  term and message references, `PLATFORM()`, literals such as `{ " " }`,
  tags, " · " and "›", product and service names, technical tokens, example
  addresses and codes.
- **Access keys:** Mozilla's Ukrainian uses a Cyrillic letter that occurs in
  the translated label (`browser/browser/menubar.ftl ::
  menu-file-new-tab.accesskey` is "л"). Do the same, unique within a menu.
- **Search keywords and synonyms** are matched, never shown: write the
  Ukrainian words a user would type, lowercase, and keep the English ones a
  Ukrainian user also types ("pdf", "url", "workspace").
- **Plurals:** four CLDR categories. `one` (1, 21, 31…): nominative
  singular. `few` (2–4, 22–24…): nominative plural. `many` (0, 5–20,
  25–30…): genitive plural. `*[other]` (fractions): genitive singular in
  theory; counts are whole numbers, so it is the default and carries the
  `many` text. "{ $count } вкладка / вкладки / вкладок". Keep every
  numeric key the English has (`[0]`, `[1]`). `one` also matches 21, so a
  variant that leaves the number out ("цю вкладку") goes under `[1]`, with
  `[one]` beside it carrying the number.
- **Case after a number changes with the sentence:** after a verb the
  `one` form is accusative ("закрити { $count } вкладку"), and a participle
  agrees ("закрито { $count } вкладку / вкладки / вкладок").
- **A variable can't be declined**, so build the sentence so it stays in
  the nominative: put a generic noun before it and decline the noun
  ("видалити групу “{ $name }”", "розширення { $name }", "агент
  “{ $agent }”"), or keep it after a preposition that Mozilla also uses
  with a bare host ("з { $host }", "для { $site }", "на { $site }").
- **No possessive from a variable:** "{ $site }'s tools" is "інструменти
  сайту { $site }".
- **Past tense needs a gender.** With a variable as subject, use the
  present, an impersonal form ("не вдалося", "закрито") or a generic noun
  subject ("сайт { $site } попросив"). Sval itself is masculine.
- **Fragments joined in code** are translated to fit their frame; for "The
  agent can { $can }." the frame is "Агент може { $can }." and each
  fragment is an infinitive phrase.
- **The brand** `{ -brand-short-name }` is "Sval", undeclined, masculine:
  "{ -brand-short-name } не може зберегти зміни", "налаштування
  { -brand-short-name }", "Про { -brand-short-name }". `brand.ftl` repeats
  the English values.
- **Length:** prefer the shorter of two correct wordings in the panel,
  menus and buttons, and never abbreviate a word to fit, apart from "хв"
  where Mozilla does.
