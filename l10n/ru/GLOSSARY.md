# Russian glossary and style sheet

Rules and terms for translating Sval's UI into Russian (`ru`). Russian Sval
shows Mozilla's Russian for every Firefox message Sval left alone, so Sval's
own Russian uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/ru/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Russian keeps the short, direct sentences and
takes Mozilla's polite plural address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "вы"**, lowercase inside a sentence, with "ваш" or "свой". Never "ты". Mozilla's browser and toolkit files hold lowercase "вы" about 440 times, "Вы" inside a sentence about 40 times and "ты" never. | "Любой, кто использует это устройство, сможет видеть загрузки, даже если вы закроете все приватные окна." (`browser/browser/downloads.ftl :: downloads-private-browsing-message`); "Сделать { -brand-short-name } вашим браузером по умолчанию?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`) |
| 2 | **A button, menu item or tooltip that names an action is an infinitive, verb first.** A checkbox or switch that names a standing behaviour is an imperfective infinitive ("Показывать…", "Использовать…"). | "Закрыть вкладку" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Открыть ссылку в новой вкладке" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Использовать плавную прокрутку" (`browser/browser/preferences/preferences.ftl :: browsing-use-smooth-scrolling.label`) |
| 3 | **An instruction in a sentence is the plural imperative.** | "Включите синхронизацию вкладок, чтобы увидеть список вкладок с других устройств." (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`); "Проверьте подключение к Интернету и повторите попытку." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on proper names only. | "Новое приватное окно" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Куки и данные сайтов" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**, an infinitive with "?". Don't add "Вы уверены" where the English has no "Are you sure". | "Разрешить { $host } выполнить установку дополнения?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`) |
| 6 | **Something in progress is a verbal noun with "…".** | "Загрузка…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "Синхронизация…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Перезапуск…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "Не удалось …"**, or active with Sval as a masculine subject where the English has "{ -brand-short-name } couldn't …": "{ -brand-short-name } не смог …". | "Не удалось произвести обновление" (`browser/browser/appMenuNotifications.ftl :: appmenu-update-unsupported2.label`); "{ -brand-short-name } заблокировал установку непроверенного дополнения с этого сайта." (`browser/browser/addonNotifications.ftl :: addon-install-error-not-signed`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Печать…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Найти на странице…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 9 | **Quotation marks are «…»** wherever the English has “…” or "…". Inner quotes are „…“. Mozilla has « about 1,100 times and a straight quote before a Russian word 25 times. | "Добавить поисковую систему «{ $engineName }»" (`browser/browser/browser.ftl :: search-one-offs-add-engine.aria-label`); "Режим «Только HTTPS»" (`browser/browser/preferences/preferences.ftl :: httpsonly-group.label`) |
| 10 | **The dash is " — "**, with spaces, for "X is Y" without a verb and between a name and its explanation. No hyphen in its place. | "{ -brand-short-name } — ваш браузер по умолчанию." (`browser/browser/preferences/preferences.ftl :: is-default-browser-2.message`) |
| 11 | **Write "ё"** wherever it is spoken. | "Тёмная", "отключён", "сохранённые" (`browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label`, `preferences-doh-status-item-off.message`) |
| 12 | **Keys keep their Latin names:** Ctrl, Shift, Alt, Enter, Esc, Del, Tab, Home, joined with "+". Space is "Пробел", the arrows are "Вверх", "Вниз", "Влево", "Вправо". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. Most shortcuts reach Sval's messages as a variable, already spelled. | "Ctrl+Shift+2" (`browser/browser/appmenu.ftl :: profiler-popup-capture-shortcut`); `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`; "Приостановить (Пробел)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 13 | **On and off are "включить/отключить" for the action and "включён/отключён" for the state**, agreeing with the noun. A bare switch value is "Включено"/"Отключено". | "Включить" (`browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync-new`); "Отключить" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`); "Синхронизация отключена" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Включено" (`toolkit/toolkit/about/aboutAddons.ftl :: detail-update-automatic.label`) |
| 14 | **No "пожалуйста"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 15 | **"Интернет" takes a capital**, as Mozilla writes it 128 times against 19. "Сайт" is the word for a site: Mozilla has it about 630 times and "веб-сайт" about 250. | "Проверьте подключение к Интернету" (rule 3) |
| 16 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Настройки › Синхронизация и устройства". A path through another product's menus uses the labels that product shows in Russian. | Sval |
| 17 | **No gender slashes.** Where a past-tense verb would need the user's gender, rephrase: "вы вошли" (plural agreement with "вы") is always safe. | "Вы добавили для этого сайта исключение безопасности." (`browser/browser/browser.ftl :: identity-cert-exception-overridden`) |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "он/она/этот" standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; no dash asides; say what
happens and stop. Russian has no contractions, so keep the light tone with
short active sentences and everyday words: "можно" and "вы можете" over
"имеется возможность", "нужно" over "необходимо", no chains of verbal nouns
("для осуществления синхронизации").

## 2. Firefox terms

Gender: m, f, n.

| English | Russian | Gender | Note | Citation |
|---|---|---|---|---|
| tab | вкладка | f | "Новая вкладка", "Закрыть вкладку" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | окно | n | "Новое окно" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | приватное окно | n | "Новое приватное окно", "в приватных окнах". Private Browsing is "Приватный просмотр". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | закладка | f | For another browser's bookmarks and a bookmarks file. Sval's own are «Избранное» (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| bookmarks file | файл закладок | m | "Импорт файла закладок" | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Панель закладок, Меню закладок, Другие закладки | | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle`, `BookmarksMenuFolderTitle`, `OtherBookmarksFolderTitle` |
| history | журнал; "история" in "Удалить недавнюю историю" | m; f | The place is "Журнал". What is deleted is "история". "Browsing history" is "журнал посещений". | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | данные веб-сёрфинга | | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | загрузка | f | Verb "загрузить" or "скачать" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | расширение | n | "Управление расширением", "Удалить расширение" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| add-on | дополнение | n | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | тема | f | Light is "Светлая", dark is "Тёмная" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | кука, plural куки | f | "Куки и данные сайтов". Genitive plural "кук". | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | данные сайтов | | | same |
| cache | кеш | m | "Кешированные файлы и страницы" | `browser/browser/sanitize.ftl :: item-cache.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| tracker | трекер | m | Tracking is "отслеживание" | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| fingerprinter, fingerprinting | сборщик цифровых отпечатков; "снятие цифрового отпечатка" for the technique; "защита от сборщиков цифровых отпечатков" for the protection | m | A key's or certificate's fingerprint is "отпечаток". | `browser/browser/protections.ftl :: fingerprinter-tab-title`; `browser/browser/preferences/preferences.ftl :: content-blocking-rfp-incompatibility-warning`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | реклама; "рекламное объявление" where ads are counted | f; n | "Заблокированная реклама", "{ $ads } рекламных объявлений" | `browser/browser/protections.ftl :: tracker-tab-description` |
| permission | разрешение | n | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | камера, микрофон, местоположение, уведомления | | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-location2.label`, `permissions-notification2.label` |
| autoplay | автовоспроизведение | n | Sval's "Video and audio" is "Видео и звук" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | всплывающее окно | n | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| virtual reality | виртуальная реальность | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage (a site's) | хранилище | n | | `browser/browser/preferences/siteDataSettings.ftl :: site-data-column-storage.label` |
| address bar | адресная строка | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | адрес | m | Never "URL" where the English says address. "Введите адрес" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | поисковая система | f | "Поисковая система по умолчанию" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search | поиск; verb "искать", "найти" | m | "Найти на странице…" | `browser/browser/browser.ftl :: navbar-search.title` |
| search suggestions | поисковые предложения | | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-option.label` |
| keyword | ключевое слово | n | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password | пароль | m | | `browser/browser/appmenu.ftl :: appmenuitem-passwords.label` |
| password manager | менеджер паролей | m | For Firefox's own and for an outside app | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | войти, выйти | | Nouns "вход", "выход" | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| account | аккаунт | m | Mozilla has "аккаунт" twice as often as "учётная запись" | `browser/browser/preferences/preferences.ftl :: account-group-label2.label` |
| username | имя пользователя | n | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | ключ доступа | m | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | ключ безопасности | m | Its code is "PIN-код" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt`, `webauthn-pin-not-set-prompt` |
| sync | синхронизация; verb "синхронизировать" | f | In progress "Синхронизация…", the button "Синхронизировать" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | устройство | n | "на этом устройстве", "с других устройств" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | настройки | pl. | One setting is "настройка" (f) | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | настройки сайтов | | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | сайт | m | Rule 15 | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| page | страница | f | "Пустая страница" | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | домашняя страница | f | Sval Home is "Домашняя страница { -brand-short-name }" | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label`; `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | ссылка | f | "Копировать ссылку" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | закрепить, открепить | | "Закрепить вкладку", "Закрепить на панели инструментов". Sval's noun is in section 3. | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | сочетание клавиш | n | Mozilla's "ярлык" is a search shortcut: don't use it for keys. | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | панель инструментов | f | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | боковая панель | f | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | «Картинка в картинке» | | "в режиме «Картинка в картинке»" | `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | режим чтения | m | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | полный экран | m | "полноэкранный режим" in a sentence | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | снимок экрана | m | "Сделать снимок экрана" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | масштаб | m | "Увеличить", "Уменьшить", "Исходный размер", "Масштаб по умолчанию" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`; `browser/browser/preferences/preferences.ftl :: preferences-default-zoom-label.label` |
| reload | обновить | | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | печать | f | "Печать…" | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | перевести | | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | буфер обмена | m | | `browser/browser/browser.ftl :: urlbar-result-action-visit-from-clipboard` |
| folder | папка | f | "Создать папку", "Показать в папке" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | разделитель | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | группа вкладок | f | Sval's "group" alone is "группа". "Безымянная группа" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`; `browser/browser/tabbrowser.ftl :: tab-group-name-default` |
| inactive tabs | неактивные вкладки | | Use "неактивный" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | недавно закрытые вкладки | | | `browser/browser/menubar.ftl :: menu-history-undo-menu.label` |
| mute, unmute | отключить звук, включить звук | | "Отключить звук вкладки" | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause | воспроизвести, приостановить | | A download resumes with "Возобновить" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | браузер по умолчанию | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | сертификат | m | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode | режим «Только HTTPS» | m | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS, secure DNS | DNS через HTTPS, защищённый DNS | | | `browser/browser/preferences/preferences.ftl :: preferences-doh-header`, `preferences-doh-radio-default.description` |
| deceptive site | поддельный сайт | m | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| hardware acceleration | аппаратное ускорение | n | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | автоматическая прокрутка, плавная прокрутка | f | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary | орфография, словарь | f, m | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-dictionary` |
| developer tools, Web Console | Инструменты разработчика, Веб-консоль | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | исходный код страницы, Исследовать | | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode, troubleshooting information | Безопасный режим, Информация для решения проблем | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label`; `toolkit/toolkit/about/aboutSupport.ftl :: page-title` |
| update | обновление | n | "Проверить наличие обновлений" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | профиль | m | | `toolkit/toolkit/about/aboutProfiles.ftl :: profiles-rename-profile-title` |
| feedback | отзыв | m | "Отправить отзыв…" | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |
| your organization | ваша организация | f | | `browser/browser/downloads.ftl :: downloads-blocked-by-content-analysis` |
| AI | ИИ | m | "ИИ-приложение", "ИИ-агент", "модели ИИ" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| Help, About | Справка, О { -brand-short-name } | | | `browser/browser/menubar.ftl :: menu-help.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | Выйти из { -brand-short-name }, Перезапустить { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Забыть об этом сайте… | | "Forget { $site }?" is "Забыть о { $site }?" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | Автор, Версия, Последнее обновление, Домашняя страница | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | Запуск в приватных окнах | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| comment (PDF and Markup) | комментарий, verb "комментировать" | m | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-comment-floating-button-label` |
| backup | резервная копия | f | "Создать резервную копию…" | `browser/browser/places.ftl :: places-cmd-backup.label` |

### How Mozilla's Russian treats its own feature names

| Name | Mozilla's Russian | What it shows |
|---|---|---|
| Firefox View | Firefox View (`toolkit/toolkit/branding/brandings.ftl :: -firefoxview-brand-name`) | A branded feature keeps its English name, in Latin letters, undeclined. |
| Firefox Home | "Домашняя страница Firefox", with a case selector (`-firefox-home-brand-name`) | A descriptive name is translated. |
| Picture-in-Picture | «Картинка в картинке» | A generic feature is translated, and put in «…» after "режим". |
| Container Tabs | "вкладки в контейнере" (`browser/browser/preferences/preferences.ftl :: browser-containers-enabled-2.label`) | A coined name was translated. |

The pattern: a name that works as a brand stays English and undeclined, and
a name that describes what the feature does is translated.

## 3. Sval's own terms

A kept English name stays in Latin letters with the English capital, never
takes a Russian ending and never takes an English plural "-s": "в этом
Workspace", "все Workspace", "три Split". Its case and number show in the
words around it: an adjective, a pronoun, a numeral or the verb. Every kept
name is masculine ("новый Workspace", "этот Peek", "Launcher открыт").
Where a sentence would leave the number unclear, add a word that shows it:
"все", "ваши", "несколько", "каждый".

| English | Russian | Gender | How it is used | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | m | "этот Workspace", "в этом Workspace", "ваши Workspace", "во всех Workspace", "имя Workspace", "цвет Workspace". "Untitled Workspace" is "Безымянный Workspace". | The product's central name. "Рабочее пространство" is three times as long in a narrow panel. |
| Workspace panel | **панель Workspace** | f | "скрыть панель Workspace", "в панели Workspace". "Panel" alone, as a place for the address bar, is "панель Workspace" too. | "Боковая панель" is the sidebar beside the page. |
| Workspace switcher | переключатель Workspace | m | | |
| strip (Workspace strip) | ряд (ряд Workspace) | m | "показывать в виде ряда". A list row (a tab, a group) is "строка". | "Лента" is a feed. |
| Peek | Peek | m | "открыть в Peek", "Новое окно Peek", "приватный Peek", "неактивные Peek" | Brand-like. "Предпросмотр" is taken by previews. |
| Quick Peek | Quick Peek | m | "Открыть ссылку в Quick Peek". Never shorten to "Peek", never a verb. | The two features must stay distinguishable. |
| Launcher | Launcher | m | "открыть Launcher", "в Launcher", "разделы Launcher" | Names the feature in the docs. |
| Sval Commands | Команды { -brand-short-name } | pl. | "команда" (f) for one | Descriptive. |
| Markup | **Markup** | m | "режим Markup" where a sentence needs a declinable noun: "выйти из режима Markup", "боковая панель Markup" | A feature name. |
| Markup Note, note | заметка Markup; заметка | f | "{ $count } заметок Markup", "Открыть все заметки Markup" | |
| to-do, comment, highlight | задача, комментарий, выделение | f, m, n | "Выполненные задачи", "Отметить как выполненную", "Открыть снова" | |
| Text, Element, Page (Markup tools) | Текст, Элемент, Страница | | | |
| Colorshift | Colorshift | m | "У этого сайта есть Colorshift", "Colorshift для этого сайта…" | A coined name. |
| Split | **Split** | m | "Создать Split…", "Добавить в Split", "в Split", "Разъединить Split" for Separate. The verb "split" is "разделить". | Short, and consistent with the other kept names. Mozilla's own split view is "разделение экрана". |
| Split View | Вид Split | m | "Вид Split: { $titles }" | |
| pane | область | f | "Переместить область влево", "Поменять области местами" | "Панель" is taken three times over. |
| pin (noun), Pins | **пин, пины** | m | Declines as a Russian noun: "пина", "пину", "пины", "пинов". "Переименовать пин", "Перейти к пину { $number }", "Безымянный пин". Verbs from Mozilla: "закрепить", "открепить". "Pin to This Workspace" is "Закрепить в этом Workspace". | Mozilla has the verbs and no noun. "Пин" is short, declines, and is the word Pinterest's Russian uses. The security key's code is "PIN-код". |
| pin folder | папка пинов | f | "Новая папка пинов…" | |
| saved page (of a pin) | сохранённая страница | f | "Вернуться к сохранённой странице" | |
| Favorites, favorite | **«Избранное»** | n, singular only | "Добавить в избранное", "Удалить из избранного", "Управление избранным…". Lowercase inside a phrase, capital and «…» as the menu's name. One favorite is "элемент избранного", and that is the noun a count takes: "{ $count } элемента избранного". See section 4. | Mirrors the English choice. Mozilla uses "Избранное" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | меню «Избранное» | n | | As Mozilla's "Меню закладок". |
| Crosslink Sync | Crosslink Sync | m | "Включить Crosslink Sync", "через Crosslink Sync" | A brand name. |
| sync (Sval's) | синхронизация; синхронизировать | f | "Синхронизация и устройства", "Синхронизация…", "Синхронизировать", "Остановить синхронизацию" for Stop syncing | Mozilla's words. |
| sync folder, shared folder | **папка синхронизации** | f | "выбрать папку синхронизации". "The folder your devices share" is "папка, общая для ваших устройств". | |
| sync key | ключ синхронизации | m | | |
| backup key | резервный ключ | m | "Введите резервный ключ" | |
| backup (of the Workspaces) | резервная копия | f | "Восстановить из резервной копии…" | Mozilla's. |
| code (Add a device) | код | m | "Ввести код…", "одноразовый код" | |
| fingerprint (of the sync key) | отпечаток | m | | Mozilla's word for a certificate's. |
| Isolated Workspace | изолированный Workspace | m | The adjective declines and is lowercase inside a sentence. The tag "Isolated" is "Изолирован". "Isolate Tab…" is "Изолировать вкладку…", "Stop isolating" is "Отменить изоляцию". | |
| shared (Workspace), shared cookie jar | общий Workspace; общее хранилище кук | m; n | | |
| sign-ins | **входы на сайты**; "вход" for one | m | "собственные входы на сайты", "Signed out" is "Выполнен выход" | "Логины" is Mozilla's word for saved logins, which Sval doesn't keep. |
| agent | **агент** | m, animate | "остановить агента", "разрешить агенту". First mention in a section: "ИИ-агент". With a name: "агент «{ $agent }»", which keeps the nominative after a declined "агент". | The word the AI apps use in Russian. |
| agent Workspace | Workspace агента | m | | |
| agent access | доступ агентов | m | "Доступ агентов через Tailscale" | |
| pair, unpair, paired | привязать, отвязать, привязанный | | "Привязать агента «{ $agent }» к { -brand-short-name }?", "Привязанные агенты" | "Сопряжение" is for radio devices and has no usable verb. |
| take control, give back, hand over | взять управление, вернуть Workspace, передать | | "{ $agent } управляет этим Workspace" | |
| site tools | инструменты сайта | pl. | "Инструменты { $site }" | |
| rule, site rule | правило, правило для сайта | n | | |
| Open pages, Make changes | Открывать страницы, Вносить изменения | | | |
| tailnet | tailnet | m | "в вашем tailnet", lowercase, Latin | Tailscale's own word. |
| Battery Saver | **режим энергосбережения** | m | "Включить режим энергосбережения" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | архивировать; архивные вкладки; Никогда не архивировать; menu item "Архив" | m (архив) | "Архивировать вкладку" | |
| idle (tab, Peek) | неактивный | | | Mozilla's "Неактивные вкладки". |
| sleep, awake (tab) | спящий режим; "спящая вкладка"; "Не усыплять" for Keep Awake; "Усыпить" for Sleep | m | "Усыпить вкладку", "Разбудить" | Mozilla's "выгрузить" is about:unloads' word, not Sval's. |
| Satellite Feed | **Satellite Feed** | m | "Новый Satellite Feed" | Kept, as the brief lists it. |
| feed, post | лента, пост | f, m | "Адрес ленты" | |
| pull request, merge request, issue | unchanged | | | Service terms. |
| Snip | **Snip** as the tool's name, "убрать" as the verb | m | "Snip…", "Щёлкните то, что хотите убрать", "Убрано." | "Вырезать" is Cut. |
| Remove from this site | Убирать с этого сайта | | "Убирать с { $site }" | Imperfective: the rule acts on every visit. |
| element, removed elements | элемент, убранные элементы | m | "правило для убранных элементов" | |
| Identify as Chrome | Представляться как Chrome | | | |
| Copy Clean Address, clean address | Копировать чистый адрес, чистый адрес | m | | |
| tracking parameters | параметры отслеживания | pl. | | |
| Sval Card, card | карточка { -brand-short-name } | f | "Ваша карточка { -brand-short-name }" | |
| Your devices, This device's name | Ваши устройства, Имя этого устройства | | | |
| Zero-G | Zero-G | m | "Включить Zero-G", "Выйти из Zero-G" | Brand name. |
| Link Docking, dock | Link Docking; "направлять" | m | "Добавьте правило, чтобы направлять ссылки сайта в нужный Workspace". "Skip the Peek" is "Без Peek". | Kept as a feature name, with a plain verb. |
| Home (Sval Home) | Домашняя страница { -brand-short-name } | f | | Mozilla's "Домашняя страница Firefox". |
| protections | защита | f, singular | "Защита на этом сайте", "Вся защита включена" | Mozilla: "какую защиту включить" (`preferences-etp-level-custom.description`). |
| blocking; No, Balanced, Strict Blocking; Custom | блокировка; Без блокировки, Сбалансированная блокировка, Строгая блокировка; Персональная | f | "Blocking level" is "Уровень блокировки" | "Строгая" and "Персональная" are Mozilla's (`preferences-etp-level-strict.label`, `preferences-etp-level-custom.label`). |
| filter list, My filters | список фильтров, Мои фильтры | m | | |
| trusted scriptlets | доверенные скриптлеты | pl. | | |
| allowed domains | Разрешённые домены | pl. | | |
| fingerprinting exception | исключение для цифровых отпечатков | n | "Исключения для цифровых отпечатков" | |
| notices | сообщения | pl. | | "Уведомления" is the site permission. |
| prompt | запрос | m | | |
| choices (for a site) | настройки | pl. | "Удалить настройки для { $site }" | |
| Drafts | Черновики | pl. | | |
| share (SMB) | общая папка | f | | |
| keyring, Keychain, Credential Manager | "Связка ключей" (macOS and GNOME), "Диспетчер учётных данных" (Windows) | | | The names the systems show in Russian. |
| release candidate | релиз-кандидат | m | | |
| Privacy Pass, Session Link | unchanged | | | Kagi's names. |

## 4. Favorites and Mozilla's "закладки"

- Sval's English calls its own bookmarks Favorites, and the Russian calls
  them **«Избранное»**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **закладки**:
  "Закладки в избранное", "Импортировать файл закладок…".
- The places Firefox built and Sval left alone still say "Закладки" in
  Russian, as they say "Bookmarks" in English. Don't explain this in the
  UI, and don't write "Избранное (закладки)".
- A bookmarklet is "букмарклет" (m).

## 5. Recurring phrases

| English | Russian | Citation |
|---|---|---|
| on this device / this device | на этом устройстве / это устройство | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| on your other devices / another device | на других ваших устройствах / другое устройство | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| Learn more | Подробнее | `browser/browser/aboutDialog.ftl :: update-unsupported` (153 times, "Узнать больше" 26) |
| Try again | Попробовать снова | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "… и повторите попытку." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Не сейчас | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Разрешить / Не разрешать / Никогда не разрешать | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always deny | Запретить / Всегда запрещать | Sval |
| Always allow / Allow Once / Allow for this visit | Всегда разрешать / Разрешить один раз / Разрешить на это посещение | `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`; Sval |
| Block / Allowed / Blocked | Блокировать / Разрешено / Заблокировано | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Спрашивать / Всегда спрашивать / Сначала спрашивать | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember | запомнить | `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save / Close | Отмена / OK / Готово / Сохранить / Закрыть | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`; `toolkit/chrome/global/dialog.properties :: button-accept`; `browser/browser/customizeMode.ftl :: customize-mode-done.label`; `browser/browser/browser.ftl :: bookmark-panel-save-button.label`, `qrcode-close-button.aria-label` |
| Dismiss | Закрыть | Mozilla's "Отклонить" fits an update prompt. Sval's Dismiss closes a notice. |
| Remove / Delete / Clear | Удалить ("Убрать" where nothing is destroyed, "Очистить" for a list or a field) | `browser/browser/preferences/applicationManager.ftl :: app-manager-remove.label`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Forget | Забыть | `browser/browser/panicButton.ftl :: panic-button-forget-button.label` |
| Add / Edit / Rename / Change… | Добавить / Изменить / Переименовать / Изменить… | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites`; `toolkit/toolkit/about/aboutProfiles.ftl :: profiles-rename`; `browser/browser/customkeys.ftl :: customkeys-change` |
| Choose… | Выбрать… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / in New Tab / New Window / Private Window | Открыть / Открыть в новой вкладке / в новом окне / в новом приватном окне | `browser/browser/places.ftl :: places-open.label`, `places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Open All | Открыть все | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue / Next / Skip | Назад / Продолжить / Далее / Пропустить | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/sync.ftl :: sync-setup-verify-continue`; `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Отменить / Повторить | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "Это действие нельзя отменить." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Select All | Вырезать / Копировать / Вставить / Выделить всё | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label`, `text-action-copy.label`, `text-action-paste.label`, `text-action-select-all.label` |
| Copied | Скопировано | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Show / Hide | Показать / Скрыть | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-showmore.label`; `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Sign In / Sign out | Войти / Выйти | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| Turn on / Turn off | Включить / Отключить | rule 13 |
| On / Off (a value) | Включено / Отключено | rule 13 |
| Default / Custom | По умолчанию / Персональная (agreeing with its noun) | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label`, `preferences-etp-level-custom.label` |
| Always / Never / None / Yes / No | Всегда / Никогда / Нет / Да / Нет | `browser/browser/preferences/fonts.ftl :: fonts-minsize-none.label`; `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Сбросить / Восстановить / Перезапустить | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button`; `toolkit/toolkit/about/aboutSupport.ftl :: restart-button-label` |
| Import / Export… / Send | Импортировать / Экспортировать… / Отправить | `browser/browser/migrationWizard.ftl :: migration-all-available-data-label`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-export`; `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… / Syncing… | Загрузка… / Синхронизация… | rule 6 |
| New Folder / Show in Folder | Создать папку (button), Новая папка (its default name) / Показать в папке | section 2 |
| this site / on this site / every site | этот сайт / на этом сайте / каждый сайт, на всех сайтах | `browser/browser/protectionsPanel.ftl :: protections-panel-cookie-banner-handling-enabled` |
| for { $site } / on { $site } | для { $site } / на { $site } | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| in private windows | в приватных окнах | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| Check your internet connection | Проверьте подключение к Интернету | rule 3 |
| Something went wrong. | Что-то пошло не так. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | Безымянный/Безымянная … | `browser/browser/tabbrowser.ftl :: tab-group-name-default` |
| { $count } minutes ago | { $count } минут назад, with the plural selector; "мин. назад" where space is short | `browser/browser/browser.ftl :: urlbar-result-explanation-last-visited-days`; `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Сегодня / Вчера | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| Welcome to { -brand-short-name } | Добро пожаловать в { -brand-short-name } | `browser/browser/newtab/onboarding.ftl :: onboarding-welcome-header` |
| Send Feedback… | Отправить отзыв… | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |

**The kind of device.** Write "это устройство", "другое устройство", "другие
ваши устройства". Never write "компьютер", "телефон", "смартфон" or
"планшет". A platform's name stays only where the English names something
of the platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for Russian

### What stays exactly as it is

Message ids, attribute names, variables, selector keys (`[macos]`,
`[allow]`, `[0]`, `[1]`…, with the `*` on the default), term and message
references, `PLATFORM()`, literals such as `{ " " }`, markup such as
`<kbd>{ $key }</kbd>`, the separators " · " and "›", symbols (⋮ ⋯ ☰ ⌘ ⌥),
product, company and service names, and technical tokens (MCP, JSON, HTML,
RSS, SMB, DNS, `about:config`, file names, hosts, example addresses, filter
syntax, a service's search terms and token scopes). The comments stay in
English.

### What is translated though it looks fixed

- **Access keys**: a Cyrillic letter that occurs in the Russian label,
  unique within its menu, as Mozilla does (864 Cyrillic access keys in
  `browser/browser`, 38 Latin).
- **Search keywords** (`…-keywords`, the Launcher's `…-synonyms`): matched,
  never shown. Write the Russian words a user would type, in lowercase, and
  keep the English ones a Russian user also types ("pdf", "url", "dark
  mode", "incognito"), along with the kept feature name: "workspace,
  воркспейс, пространство", "избранное, закладки".
- **Sample content** in first run's pictures: localise freely, as the
  comments say.
- **Key names** written into a message: "Space" is "Пробел", "Esc" stays,
  "Arrow keys" is "клавиши со стрелками".

### Plurals

Russian has four CLDR categories: `one` (1, 21, 31…), `few` (2–4, 22–24…),
`many` (0, 5–20, 25–30…) and `other` (fractions). Every selector on a
number gives all four, with `other` as the default holding the `many` text,
since Sval's counts are whole numbers.

    some-tab-count =
        { $count ->
            [one] { $count } вкладка
            [few] { $count } вкладки
            [many] { $count } вкладок
           *[other] { $count } вкладок
        }

- Keep every numeric key the English has (`[0]`, `[1]`…): they match the
  exact number before the category.
- `one` is not "exactly one": it also matches 21 and 101. A `[one]` variant
  always shows the number. Where the English `[one]` variant leaves the
  number out ("this tab", "the tab"), the Russian adds a `[1]` key for that
  wording and gives `one`, `few` and `many` a wording that fits any number:
  `[1] Вкладка обновится…`, then "Вкладки обновятся…" for the rest.
- The noun's case follows the sentence: "{ $count } вкладка" as a subject,
  "закрыть { $count } вкладку" as an object, "{ $count } минуту назад".
- Participles and verbs agree: "Закрыта { $count } вкладка", "Закрыты
  { $count } вкладки", "Закрыто { $count } вкладок". A neutral frame
  avoids that where it reads well: "Закрыто вкладок: { $count }".
- A kept English noun has one form for every category. Where only such a
  noun follows the number and nothing else agrees, the variants may be the
  same text, and the selector stays.
- A message with two selectors needs each noun to agree with its own
  number.

### Gender, case and inserted variables

A variable's text can't be declined, and its gender is unknown.

- **Put a generic noun in front** and decline the noun: "удалить Workspace
  «{ $name }»", "группа «{ $name }»", "расширение «{ $name }»", "агент
  «{ $agent }»", "сайт { $site }". A user's name for a Workspace, group,
  pin or folder goes in «…» wherever the English quotes it.
- **A site, a host or an app name stands undeclined** after a preposition
  or as a subject: "на { $site }", "для { $site }", "{ $site } хочет
  воспроизвести видео". A past-tense verb after such a subject needs a
  gender: put "сайт" in front ("Сайт { $site } запросил…") or use the
  present tense.
- **No possessive on a variable.** "{ $site }'s tools" is "Инструменты
  { $site }", "{ $agent }'s Workspace" is "Workspace агента { $agent }".
- **Pronouns that would need the variable's gender are replaced by the
  noun.**
- **Sentence fragments joined in code** (`agents-rule-can-*`, the `-first`
  and `-later` pairs, `site-scope-kind-*`): translate each fragment so it
  fits its frame. For "The agent can { $can }." the frame is "Агент может
  { $can }." and each fragment is an imperfective infinitive phrase:
  "открывать страницы сайта", "скачивать файлы".
- **Color names** have two sets in `common.ftl`: standing alone
  ("Красный") and inside a sentence ("красный"). Both are the masculine
  nominative, agreeing with "цвет".
- **A status word that describes a variable** is the short neuter or
  masculine form the noun in front calls for: "Изолирован" (Workspace),
  "Заблокировано".

### The brand

`{ -brand-short-name }` is "Sval". It is masculine, as Mozilla treats
Firefox ("{ -brand-short-name } заблокировал"), and takes no ending:
"настройки { -brand-short-name }", "в { -brand-short-name }", "Добро
пожаловать в { -brand-short-name }", "О { -brand-short-name }".
`l10n/ru/brand.ftl` repeats the English values unchanged.

`firefox/toolkit/toolkit/branding/brandings.ftl` keeps the `$case` selector
Mozilla's Russian gives `-firefox-home-brand-name`, because Mozilla's
messages ask for its cases. `firefox/browser/langpack-metadata.ftl` holds
`langpack-creator`, which Mozilla's Russian sets to a name with "Mozilla" in
it where the English has none, so the pack needs Sval's value.

### Length

Russian runs about a quarter longer than English. The Workspace panel's
rows, the footer's sync status, menu items and the address bar's buttons
are narrow. Prefer the shorter of two correct wordings there, and never
abbreviate a word to make it fit, except the units Mozilla abbreviates
("мин.").
