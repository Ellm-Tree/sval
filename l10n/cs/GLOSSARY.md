# Czech glossary and style sheet

Rules and terms for translating Sval's UI into Czech (`cs`). Czech Sval
shows Mozilla's Czech for every Firefox message Sval left alone, so Sval's
own Czech uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/cs/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Czech keeps the short, direct sentences and
takes Mozilla's polite plural.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user with "vy" (vykání), lowercase**: "vy", "váš", "svůj". Never "ty", never a capital "Vy". | "Zkontrolujte své připojení k internetu a zkuste to znovu." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Chcete zde vidět své panely z ostatních zařízení?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive**, verb first. No imperative. | "Zavřít panel" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Otevřít v novém anonymním okně" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-open-in-private-window`); "Použít hardwarovou akceleraci, je-li dostupná" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a sentence is the plural imperative.** | "Zapněte synchronizaci panelů pro zobrazení seznamu panelů z vašich ostatních zařízení." (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word only. Kept English feature names keep their capitals. | "Nové anonymní okno" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Naposledy zavřené panely" (`browser/browser/menubar.ftl :: menu-history-undo-menu.label`) |
| 5 | **A question in a dialog title stays a question**, an infinitive with "?". Don't add "Opravdu" where the English has no "Are you sure". | "Přidat { $engineName } jako vyhledávač?" (`browser/browser/search.ftl :: install-search-engine`) |
| 6 | **Something in progress is a verbal noun or "Probíhá …", with "…".** | "Načítání…" (`browser/browser/newtab/newtab.ftl :: newtab-discovery-empty-section-topstories-loading`); "Probíhá synchronizace…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`) |
| 7 | **A failure is impersonal: "Nepodařilo se …" or "Nelze …".** This avoids a past-tense verb that would need the gender of the brand or of a variable. Where the English's subject matters, "Aplikace { -brand-short-name } nemohla …". | "Nelze načíst jazyky." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`); "Nastala chyba." (`toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "Nastavení…" (`browser/browser/menubar.ftl :: menu-application-settings.label`); "Otevřít soubor…" (`browser/browser/menubar.ftl :: menu-file-open-file.label`) |
| 9 | **Quotation marks are „…“** (U+201E, U+201C) wherever the English has “…” or "…". Inner quotes are ‚…‘. | "Režim „pouze HTTPS“" (`browser/browser/preferences/preferences.ftl :: httpsonly-group.label`); "Certifikát „{ $certName }“ představuje Certifikační autoritu." (`security/manager/security/certificates/certManager.ftl :: edit-trust-ca`) |
| 10 | **Keys keep the names on a Czech keyboard**: Ctrl, Shift, Alt, Enter, Esc, Del, Ins, Backspace, Tab, Home, End, Page Up, Page Down, "Šipka nahoru/dolů/vlevo/vpravo", joined with "+". Space is "mezerník". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_UP`; "Pozastavit (mezerník)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 11 | **On and off are "zapnout/vypnout" for the action and "zapnuto/vypnuto" for the state.** "Povolit/zakázat" is for allowing something (a permission, an extension). | "Zapnout" (`browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync-new`); "Vypnout" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`); "Vypnuto" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 12 | **No "prosím"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 13 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Nastavení › Synchronizace a zařízení". A path through another product's menus uses the labels that product shows in Czech. | Sval |
| 14 | **No dash asides.** Mozilla's Czech uses " — " in places. Sval's English bans it, so the Czech uses a comma or a second sentence. | Sval |
| 15 | **One-letter prepositions and "a", "i" never end a line** is a typesetting rule the UI can't keep, so no non-breaking spaces are added. | Sval |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "to/on/ten" standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; say what happens and stop.
Czech has no contractions, so the light tone comes from short active
sentences and everyday words: "můžete" over "je možné", "použít" over
"využít".

## 2. Firefox terms

Gender: m, f, n. Every one is Mozilla's word.

| English | Czech | Gender, forms | Note | Citation |
|---|---|---|---|---|
| tab | **panel** | m; panelu, panely, panelů | Mozilla's Czech calls a tab "panel". So "panel" is never used for anything else (see Workspace panel, section 3). | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | okno | n; okna, oken | "Nové okno" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | anonymní okno | n | "Nové anonymní okno", "v anonymních oknech". Private Browsing is "Anonymní prohlížení". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: private-browsing-indicator-label` |
| bookmark | záložka | f; záložky, záložek | For another browser's bookmarks and a bookmarks file. Sval's own are "oblíbené" (section 4). | `browser/browser/sidebar.ftl :: sidebar-menu-bookmarks-label.label` |
| history | historie | f | "Vymazat nedávnou historii…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| download | stahování (the list and the act), stažený soubor (one item) | n; m | Verb "stáhnout" | `browser/browser/downloads.ftl :: downloads-window.title` |
| extension | rozšíření | n, same in plural | "Odebrat rozšíření" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| add-on | doplněk | m; doplňky | Only where the English says add-on | `browser/browser/appMenuNotifications.ftl :: appmenu-addon-post-install-message3` |
| theme | motiv vzhledu; "vzhled" in short labels | m | Light is "Světlý", dark is "Tmavý" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | cookie, plural cookies | f, not declined | "Cookies a data stránek" | `browser/browser/sanitize.ftl :: item-cookies-site-data.label` |
| site data | data stránek | n pl. | Mozilla's fixed pair with cookies. Elsewhere Sval's "site" is "web". | same |
| cache | mezipaměť | f | | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | sledovací prvek | m; sledovací prvky | | `browser/browser/preferences/preferences.ftl :: content-blocking-baseline-exceptions-3.description` |
| fingerprinting | vytváření otisku prohlížeče | n | "ochrana před vytvářením otisku prohlížeče". A key's or certificate's fingerprint is "otisk". | `browser/browser/preferences/preferences.ftl :: preferences-etp-rfp-warning-message.message`; `security/manager/security/certificates/certManager.ftl :: certmgr-fingerprint-sha-256.label` |
| ad | reklama | f; reklamy, reklam | | Sval |
| permission | oprávnění | n | | `browser/browser/preferences/permissions.ftl :: permissions-site-autoplay-window2.title` |
| camera, microphone, location, notifications | kamera, mikrofon, poloha, oznámení | f, m, f, n | | `browser/chrome/browser/sitePermissions.properties` |
| autoplay | automatické přehrávání | n | | `browser/browser/preferences/permissions.ftl :: permissions-site-autoplay-window2.title` |
| pop-up | vyskakovací okno | n; vyskakovací okna | | `browser/browser/browser.ftl :: popups-infobar-allow2.label` |
| virtual reality | virtuální realita | f | | `browser/browser/preferences/permissions.ftl :: permissions-site-xr-window2.title` |
| address bar | adresní řádek | m | | `browser/browser/browser.ftl :: urlbar-result-action-tabtosearch-web` |
| address (URL) | adresa | f | Never "URL" where the English says address | `browser/browser/pageInfo.ftl :: media-address.label` |
| search engine | vyhledávač | m | | `browser/browser/search.ftl :: add-engine-window.title` |
| search (verb, button) | Vyhledat; "Hledat" in a field's placeholder | | | `browser/browser/search.ftl :: searchbar-input.placeholder` |
| password | heslo | n; hesla, hesel | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | správce hesel | m | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| logins (saved) | přihlašovací údaje | m pl. | Not Sval's "sign-ins" (section 3) | `browser/browser/policies/policies-descriptions.ftl :: policy-DisablePasswordReveal2` |
| sign in, sign out | přihlásit se, odhlásit se | | | `browser/browser/sync.ftl :: fxa-avatar-sign-in`, `fxa-signout-dialog2-button` |
| username | uživatelské jméno | n | | `toolkit/chrome/passwordmgr/passwordmgr.properties :: noUsername` |
| passkey | přístupový klíč | m | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | bezpečnostní klíč | m | Its code is "PIN" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt` |
| sync | synchronizace; synchronizovat | f | "Probíhá synchronizace…", "Synchronizovat" for Sync now | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | zařízení | n, same in plural | "na tomto zařízení" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | nastavení | n | | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | **web** | m; webu, weby, webů | Mozilla's newer strings say "web" ("Odebrat celý web…"), older ones "server" or "stránka". Sval needs site and page kept apart, so site is always "web" and page is always "stránka". | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| page | stránka | f; stránky, stránek | | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label` |
| home page | domovská stránka | f | | `browser/browser/appMenuNotifications.ftl :: appmenu-homepage-controlled-changes.label` |
| link | odkaz | m; odkazy, odkazů | "Kopírovat odkaz" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | připnout, odepnout | | "Připnout panel", "Připnout na lištu" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | klávesová zkratka | f | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | nástrojová lišta; "lišta" in short labels | f | | `browser/browser/appMenuNotifications.ftl :: appmenu-addon-post-install-pin-toolbarbutton-checkbox.label` |
| sidebar | postranní lišta | f | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu | nabídka | f | Context menu is "místní nabídka" | `browser/browser/appMenuNotifications.ftl :: appmenu-addon-post-install-message3` |
| Picture-in-Picture | Obraz v obraze | m | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | zobrazení čtečky | n | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | celá obrazovka; "režim celé obrazovky" | f | | `browser/browser/appmenu.ftl :: appmenuitem-fullscreen.label`; `browser/browser/browser.ftl :: full-screen-exit.label` |
| screenshot | snímek obrazovky; snímek | m | | `browser/browser/screenshots.ftl :: screenshot-toolbar-button.label` |
| zoom | velikost stránky; Zvětšit, Zmenšit | f | | `browser/browser/menubar.ftl :: menu-view-full-zoom.label` |
| reload | Znovu načíst | | | `browser/browser/customkeys.ftl :: customkeys-nav-reload` |
| print | Vytisknout, tisk | | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | Přeložit | | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | schránka | f | | `browser/browser/browser.ftl :: urlbar-result-action-visit-from-clipboard` |
| folder | složka | f; složky, složek | "Nová složka", "Zobrazit ve složce" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label` |
| separator | oddělovač | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | skupina panelů | f | Sval's "group" alone is "skupina" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-smart-tab-topic-engine` |
| split view (Mozilla's) | rozdělené zobrazení | n | Sval's Split is in section 3 | `browser/browser/browser.ftl :: urlbar-split-view-button.tooltiptext` |
| inactive tabs | neaktivní panely | | Also Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Naposledy zavřené panely | | | `browser/browser/menubar.ftl :: menu-history-undo-menu.label` |
| mute, unmute | Vypnout zvuk panelu, Zapnout zvuk panelu | | | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-mute-tab`, `fxviewtabrow-unmute-tab` |
| play, pause | Přehrát, Pozastavit | | A download resumes with "Pokračovat" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | výchozí prohlížeč | m | | `browser/browser/menubar.ftl :: menu-application-set-as-default.label` |
| certificate | certifikát | m | | `security/manager/security/certificates/certManager.ftl :: edit-trust-ca` |
| HTTPS-Only Mode | Režim „pouze HTTPS“ | m | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| deceptive site | podvodná stránka | f | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| hardware acceleration | hardwarová akcelerace | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| developer tools, Web Console | nástroje pro vývojáře, Webová konzole | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source | zdrojový kód stránky | m | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label` |
| Troubleshoot Mode | režim řešení potíží | m | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | aktualizace | f | | `browser/browser/browser.ftl :: quickactions-cmd-update` |
| AI | AI | f, not declined | "model AI", "AI agent" | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-new-alt-text-ai-model-downloading-progress` |
| feed (RSS) | kanál | m; kanály | | `browser/browser/newtab/newtab.ftl :: newtab-section-follow-highlight-title` |
| backup | záloha | f | Verb "zálohovat" | `security/manager/security/pippki/pippki.ftl :: set-password-window.title` |
| quit, restart | Ukončit, Restartovat | | | `browser/browser/menubar.ftl :: menu-quit.label`; `browser/browser/preferences/preferences.ftl :: should-restart-ok` |
| Forget About This Site… | Odebrat celý web… | | Sval's "Forget this site" is "Zapomenout tento web", with Mozilla's "Zapomenout" for the Forget button. | `browser/browser/places.ftl :: places-forget-domain-data.label`; `browser/chrome/browser/customizableui/customizableWidgets.properties :: panic-button.label` |
| untitled | bez názvu | | "Stránka bez názvu" | `browser/browser/pageInfo.ftl :: no-page-title.value` |

How Mozilla's Czech treats its own feature names: Firefox View, Pocket and
Relay stay English and are declined as Czech masculine nouns ("Pocketu");
Picture-in-Picture and Split View, which describe what they do, are
translated. Sval's names follow the same split.

## 3. Sval's own terms

Kept English names are Czech masculine inanimate nouns and take Czech
endings, as Mozilla's do ("Pocketu", "Facebook Containeru"). A name ending
in a silent "-e" drops it before the ending, as "interface, interfacu".

| English | Czech | Forms | Note |
|---|---|---|---|
| Workspace | **Workspace** | sg. Workspace, Workspacu (gen., dat., loc.), Workspacem; pl. Workspacy, Workspaců, Workspacům, Workspacech, Workspacy | "tento Workspace", "v tomto Workspacu", "ve všech Workspacech". "Untitled Workspace" is "Workspace bez názvu". Keywords also carry "pracovní prostor". |
| Workspace panel | **lišta Workspacu** | f | "Panel" is Mozilla's Czech for a tab, and "postranní lišta" is the sidebar beside the page. "skrýt lištu Workspacu", "na okraji lišty Workspacu". |
| Workspace switcher | přepínač Workspaců | m | |
| strip (Workspace strip) | řada Workspaců | f | A list row is "řádek". |
| Peek | Peek | m; Peeku, Peeky, Peeků | "otevřít v Peeku", "Nové okno Peek", "Anonymní Peek" |
| Quick Peek | Quick Peek | m; Quick Peeku | "Otevřít odkaz v Quick Peeku". Never shortened to Peek, never a verb. |
| Launcher | Launcher | m; Launcheru | "otevřít Launcher", "v Launcheru" |
| Sval Commands | Příkazy aplikace { -brand-short-name } | m pl. | A command is "příkaz". |
| Markup | Markup | m; Markupu | "Spustit Markup", "Ukončit Markup", "postranní lišta Markupu" |
| Markup Note, note | poznámka Markupu; poznámka | f; poznámky, poznámek | |
| to-do, comment, highlight | úkol, komentář, zvýraznění | m, m, n | "Hotové úkoly", "Označit jako hotové", "Znovu otevřít" |
| Text, Element, Page (Markup tools) | Text, Prvek, Stránka | | |
| Colorshift | Colorshift | m; Colorshiftu, Colorshifty | "Tento web má Colorshift". The verb is a phrase: "Nastavit Colorshift pro tento web…". |
| Split | Split | m; Splitu, Splity, Splitů | "Vytvořit Split…", "Přidat do Splitu". Separate is "Zrušit Split". The verb "split" is "rozdělit". |
| Split View | zobrazení Split | n | |
| pane | podokno | n; podokna, podoken | |
| pin (noun) | pin | m; pinu, piny, pinů | Lowercase, as the English. Verbs are Mozilla's "připnout", "odepnout". The security key's code is "PIN". "Untitled pin" is "Pin bez názvu". |
| pin folder | složka pinů | f | |
| saved page (of a pin) | uložená stránka | f | |
| Favorites, favorite | **Oblíbené**; oblíbená položka | adjective used as a noun, pl.: oblíbené, oblíbených, oblíbeným, oblíbenými | Section 4. "Přidat do oblíbených", "Odebrat z oblíbených", "Spravovat oblíbené…". With a count: "{ $count } oblíbených položek". |
| Favorites menu | nabídka Oblíbené | f | |
| Crosslink Sync | Crosslink Sync | not declined | "Zapnout Crosslink Sync", "přes Crosslink Sync", "funkce Crosslink Sync" where a case is needed. |
| sync folder, shared folder | synchronizační složka; sdílená složka | f | |
| sync key | synchronizační klíč | m | |
| backup key | záložní klíč | m | |
| backup (of the Workspaces) | záloha | f; zálohy, záloh | "Obnovit ze zálohy…" |
| code (Add a device) | kód; jednorázový kód | m | |
| fingerprint (of the sync key) | otisk | m | |
| Isolated Workspace | izolovaný Workspace | | The tag "Isolated" is "Izolovaný" by the noun's gender. "Isolate Tab…" is "Izolovat panel…", "Stop isolating" is "Zrušit izolaci". |
| shared (Workspace), shared cookie jar | sdílený Workspace; sdílené úložiště cookies | | |
| sign-ins | přihlášení | n, same in plural | "vlastní přihlášení", "Odhlášeno" for Signed out. Not "přihlašovací údaje", which are saved logins. |
| agent | agent | m animate; agenta, agentovi, agentem; pl. agenti, agentů, agenty | First mention in a section: "AI agent". A named agent stands after the noun, in „…“ where the English quotes it: "agent „{ $agent }“". |
| agent Workspace | Workspace agenta | | |
| agent access | přístup agentů | m | |
| AI app | AI aplikace | f | |
| pair, unpair, paired | spárovat, zrušit spárování, spárovaný | | |
| take control, give back, hand over | převzít ovládání, vrátit, předat | | "{ $agent } ovládá tento Workspace" |
| stop, resume (an agent) | zastavit, pokračovat | | "Zastavit agenta", "Nechat agenta pokračovat". "Obnovit" is kept for Restore and Reset. |
| site tools | nástroje webu | m pl. | |
| rule, site rule | pravidlo, pravidlo webu | n; pravidla, pravidel | |
| Open pages, Make changes | Otevírat stránky, Provádět změny | | |
| tailnet | tailnet | m; tailnetu | Tailscale's word |
| Battery Saver | Úsporný režim | m | Descriptive, so translated, like Obraz v obraze. |
| Archive, archived tabs, Never Archive | archivovat; Archivované panely; Nikdy nearchivovat; "Archiv" | | |
| idle | neaktivní | | Mozilla's "Neaktivní panely" |
| sleep, awake (tab) | uspat, uspaný panel; probudit, "Nechat vzhůru" | | |
| Satellite Feed | Satellite Feed | m; Satellite Feedu, Satellite Feedy, Satellite Feedů | An RSS feed is "kanál", a post is "příspěvek". |
| pull request, merge request, issue | unchanged | | Service terms |
| Snip | Snip as the tool's name; "vystřihnout" as the verb | | "Vyjmout" is Cut. |
| Remove from this site | Odebrat z tohoto webu | | |
| element, removed elements | prvek, odebrané prvky | m; prvky, prvků | |
| Identify as Chrome | Vydávat se za Chrome | | |
| Copy Clean Address | Kopírovat čistou adresu | | |
| tracking parameters | sledovací parametry | m pl. | |
| Sval Card, card | karta { -brand-short-name }; karta | f | |
| Zero-G | Zero-G | not declined | "Zapnout Zero-G", "režim Zero-G" where a case is needed |
| Link Docking, dock | Link Docking; ukotvit | m; Link Dockingu | |
| Home (Sval Home) | domovská stránka aplikace { -brand-short-name } | f | Declined through Mozilla's `-firefox-home-brand-name` cases in `firefox/toolkit/toolkit/branding/brandings.ftl`. |
| protections | ochrana | f, singular | "Ochrana na tomto webu" |
| blocking; No, Balanced, Strict Blocking; Custom | blokování; Bez blokování, Vyvážené blokování, Přísné blokování; Vlastní | n | "Přísná" and "Vlastní" are Mozilla's (`browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.label`). |
| filter list, My filters | seznam filtrů, Moje filtry | m | |
| trusted scriptlets | důvěryhodné skriptlety | m pl. | |
| allowed domains | povolené domény | f pl. | |
| fingerprinting exception | výjimka z ochrany otisku prohlížeče | f | |
| notices | upozornění | n | "Oznámení" is a site's notifications. |
| prompt | dotaz | m | |
| choices (for a site) | nastavení | | |
| Drafts | Koncepty | m pl. | |
| share (SMB) | sdílená složka | f | |
| Google Drive | Disk Google | m | The name Google uses in Czech: "na Disku Google". |
| Keychain, keyring, Credential Manager | Klíčenka (macOS), klíčenka (Linux), Správce pověření (Windows) | | The names the systems show in Czech. |
| release candidate | kandidát na vydání | m | |
| Privacy Pass, Session Link | unchanged | | Kagi's names |

## 4. Favorites and Mozilla's "záložky"

- Sval's English calls its own bookmarks Favorites, and the Czech calls
  them **Oblíbené**, everywhere Sval's files say Favorites or favorite.
  Czech Windows users know the word from Internet Explorer and Edge.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **záložky**:
  "Záložky do oblíbených", "Importovat soubor záložek…" (`browser/browser/placesPrompts.ftl :: places-bookmarks-import`).
- The places Firefox built and Sval left alone still say "záložky" in
  Czech, as they say "Bookmarks" in English. Don't explain this in the UI,
  and don't write "Oblíbené (záložky)".
- A bookmarklet is "bookmarklet" (m).

## 5. Recurring phrases

| English | Czech | Citation |
|---|---|---|
| on this device / this device | na tomto zařízení / toto zařízení | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices | vaše ostatní zařízení | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| another device | jiné zařízení | Sval |
| Learn more | Zjistit více | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again / "…, then try again." | Zkusit znovu / "… a zkuste to znovu." | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label`, `translations-panel-error-load-languages-hint` |
| Not now | Teď ne | `browser/browser/webrtcIndicator.ftl :: webrtc-action-not-now.label` |
| Allow / Don't Allow / Never Allow | Povolit / Nepovolit / Nikdy nepovolovat | `browser/browser/webrtcIndicator.ftl :: webrtc-action-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always deny | Zakázat / Vždy zakázat | `toolkit/toolkit/global/extensions.ftl :: webext-perms-optional-perms-deny.label` |
| Always allow / Allow Once | Vždy povolit / Povolit jednou | Sval |
| Block / Blocked / Allowed | Blokovat / Blokováno / Povoleno | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed` |
| Always ask / Ask first | Vždy se zeptat / Nejdřív se zeptat | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Cancel / OK / Done / Save / Close | Zrušit / OK / Hotovo / Uložit / Zavřít | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`, `bookmark-panel-save-button.label`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | Zavřít | `browser/browser/appMenuNotifications.ftl :: appmenu-update-available2.secondarybuttonlabel` |
| Remove / Delete / Clear / Forget | Odebrat / Smazat / Vymazat / Zapomenout | `browser/browser/addonNotifications.ftl :: addon-removal-button`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Add / Edit / Rename / Change… / Choose… | Přidat / Upravit / Přejmenovat / Změnit… / Vybrat… | `browser/browser/search.ftl :: install-search-engine-add`; `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites`; `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-choose.label` |
| Open / Open in New Tab / New Window / New Private Window | Otevřít / Otevřít v novém panelu / v novém okně / v novém anonymním okně | `browser/browser/sidebar.ftl :: sidebar-context-menu-open-in-tab.label`, `sidebar-context-menu-open-in-window.label`, `sidebar-context-menu-open-in-private-window.label` |
| Back / Continue / Next / Skip | Zpět / Pokračovat / Další / Přeskočit | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/sync.ftl :: sync-setup-verify-continue`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Zpět / Znovu. In a sentence "vzít zpět". | `browser/browser/customizeMode.ftl :: customize-mode-undo-cmd.label`; `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| "You can't undo …" | "Tuto akci nelze vzít zpět." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | Vyjmout / Kopírovat / Vložit / Zkopírováno | `browser/browser/pageInfo.ftl :: menu-copy.label`; `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Select All | Vybrat vše | `browser/browser/pageInfo.ftl :: menu-select-all.label` |
| Show / Hide | Zobrazit / Skrýt | `browser/browser/menubar.ftl :: menu-application-hide-other.label` |
| Turn on / Turn off; On / Off | Zapnout / Vypnout; Zapnuto / Vypnuto | rule 11 |
| Default / Custom / None | Výchozí / Vlastní / Žádný (by the noun's gender) | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label`; `browser/browser/preferences/connection.ftl :: connection-dns-over-https-url-custom.label` |
| Yes / No / Always / Never | Ano / Ne / Vždy / Nikdy | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Obnovit výchozí (Obnovit) / Obnovit / Restartovat | `browser/browser/preferences/preferences.ftl :: pane-experimental-reset.label`; `browser/browser/places.ftl :: places-cmd-restore.label` |
| Import / Export… / Send | Importovat / Exportovat… / Odeslat | `security/manager/security/certificates/certManager.ftl :: certmgr-export.label`; `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… / Syncing… | Načítání… / Probíhá synchronizace… | rule 6 |
| Show in Folder / New Folder / Sort by Name | Zobrazit ve složce / Nová složka / Seřadit podle názvu | `browser/browser/browser.ftl :: file-picker-crashed-show-in-folder.label`; `browser/browser/places.ftl :: places-sortby-name.label` |
| this site / on this site / every site | tento web / na tomto webu / každý web | section 2 |
| for { $site } / on { $site } | pro { $site } / na { $site }; "web { $site }" where a case is needed | Sval |
| this page / on this page | tato stránka / na této stránce | section 2 |
| in private windows | v anonymních oknech | section 2 |
| Check your internet connection | Zkontrolujte připojení k internetu | `browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message` |
| Something went wrong. | Nastala chyba. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| { $count } minutes ago | před { $count } minutami | `toolkit/toolkit/about/aboutSupport.ftl :: crashes-time-minutes` |
| Today / Yesterday | Dnes / Včera | `browser/browser/sanitize.ftl :: clear-time-duration-value-today.label` |
| Welcome to { -brand-short-name } | Vítá vás { -brand-short-name } | `toolkit/chrome/global/wizard.properties :: default-first-title` |
| Send Feedback… | Odeslat zpětnou vazbu… | Mozilla's "zpětná vazba" |

**The kind of device.** Write "toto zařízení", "jiné zařízení", "vaše
ostatní zařízení". Never "počítač", "telefon", "mobil" or "tablet". A
platform's name stays only where the English names something of the
platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for Czech

### What stays exactly as it is

Message ids, attribute names, variables, selector keys (`[one]`, `[macos]`,
`[allow]`…, with `*` on the default), term and message references,
`PLATFORM()`, literals such as `{ " " }`, markup such as `<kbd>`, the
separators " · " and "›", symbols (⋮ ☰ ⌘ ⌥), product, company and service
names, technical tokens (MCP, JSON, RSS, SMB, DNS, `about:config`,
`sval-mcp`, example hosts and codes, filter syntax, token scopes). Comments
stay in English.

### What is translated though it looks fixed

- **Access keys**: a letter that occurs in the Czech label, unique within
  its menu, as Mozilla does ("Nový panel", accesskey "p").
- **Search keywords and the Launcher's synonyms**: matched, never shown.
  Czech words a user would type, lowercase, with and without diacritics
  where that is one common word ("zalozky" is not added: the matcher is
  given real words only), plus the English ones a Czech user also types
  ("pdf", "url", "tab", "dark mode", "workspace").
- **Sample content** in first run's pictures is localised freely.
- **Key names** written into a message: Space is "mezerník", Esc stays,
  arrow keys are "šipky".

### Plurals

Czech has four CLDR categories: `one` (1), `few` (2 to 4), `many`
(fractions) and `other` (0 and 5 up). Every numeric selector gets all four.
`many` takes the genitive singular, as after a decimal: "1,5 panelu".

    some-tab-count =
        { $count ->
            [one] { $count } panel
            [few] { $count } panely
            [many] { $count } panelu
           *[other] { $count } panelů
        }

- Keep every numeric key the English has (`[0]`, `[1]`…).
- After `few` the noun, adjective and verb are nominative plural ("2 panely
  byly zavřeny"). After `other` the noun is genitive plural and the verb is
  neuter singular ("5 panelů bylo zavřeno").
- In another case the forms change: "před { $count } minutou / minutami",
  "ve { $count } panelech".
- A message with two selectors needs each noun to agree with its own
  number.

### Gender, case and inserted variables

A variable's text can't be declined, and its gender is unknown.

- **Put a generic noun in front** and decline the noun: "smazat Workspace
  „{ $name }“?", "skupina „{ $name }“", "rozšíření { $name }", "agent
  „{ $agent }“", "web { $site }". After a preposition a host may stand
  bare: "na { $site }", "pro { $site }".
- **No possessive from a variable.** "{ $site }'s tools" is "nástroje webu
  { $site }".
- **No past tense that agrees with a variable.** "{ $agent } opened …" is
  "Agent „{ $agent }“ otevřel …", with the noun carrying the gender.
- **Fragments joined in code** are written to fit their frame: for "The
  agent can { $can }." the frame is "Agent může { $can }." and each
  fragment is an infinitive phrase.
- **A Workspace named by `peek-workspace-title`** reaches other messages as `$workspace`, already in the nominative: "Workspace „{ $name }“". Settings shows that title on its own, so the title can't carry a case. The messages that put it after "in" keep the nominative: "Otevřít ve { $workspace }".
- **Color names** standing alone are feminine, agreeing with "barva"
  ("Červená"). Inside a sentence the form fits the sentence.

### The brand

`{ -brand-short-name }` is "Sval" and is **not declined**. `brand.ftl`
repeats the English values, with no `.case-status`, so Mozilla's own Czech
messages take their `[no-cases]` variants: "Restartovat aplikaci
{ -brand-short-name }". Sval's messages do the same:

- As the subject, bare with a present-tense verb ("{ -brand-short-name }
  synchronizuje…"), or "Aplikace { -brand-short-name }" with a feminine
  past tense ("Aplikace { -brand-short-name } zablokovala…").
- In any other case, after "aplikace": "v aplikaci { -brand-short-name }",
  "nastavení aplikace { -brand-short-name }", "s aplikací
  { -brand-short-name }".
- "About { -brand-short-name }" is "O aplikaci { -brand-short-name }"
  (`browser/browser/menubar.ftl :: menu-about.label`).

### Terms and the pack's credits

`firefox/toolkit/toolkit/branding/brandings.ftl` gives Mozilla's feature
terms the `$case` and `$capitalization` variants Mozilla's Czech messages
ask for, so a message Sval left alone still declines them.
`firefox/browser/langpack-metadata.ftl` holds the pack's creator and keeps
the credit to Mozilla.cz, the community that translated Firefox.

### Length

Czech runs a little longer than English. The Workspace panel's rows, menu
items and the address bar's buttons are narrow: prefer the shorter of two
correct wordings and never abbreviate a word to make it fit.
