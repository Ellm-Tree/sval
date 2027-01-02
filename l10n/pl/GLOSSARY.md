# Polish glossary and style sheet

Rules and terms for translating Sval's UI into Polish (`pl`). Polish Sval
shows Mozilla's Polish for every Firefox message Sval left alone, so Sval's
own Polish uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/pl/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "ty"**, second person singular, with the pronouns capitalised: "Ty", "Cię", "Ci", "Twój", "Twoje". Never "Pan/Pani", never "Państwo", and no "proszę" unless the English says "please". | "Sprawdź połączenie z Internetem i spróbuj ponownie." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "… dostępne wszędzie tam, gdzie używasz …" (`browser/browser/preferences/preferences.ftl :: account-placeholder2.description`); "… aby śledzić Cię w Internecie" (`browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description`) |
| 2 | **No form that shows the user's gender.** Never "zalogowany/zalogowana", "zrobiłeś/zrobiłaś", "jesteś pewien". Use the impersonal "-no/-to" form, the present tense, or a noun: "Nie zalogowano", "Skopiowano", "Masz 3 karty". | "Nie zalogowano" (`browser/browser/preferences/preferences.ftl :: account-placeholder2.label`); "Skopiowano" (`browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label`); "Zezwolono", "Zablokowano" (`browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked`) |
| 3 | **A button, menu item or tooltip that names an action is the singular imperative**, verb first. | "Zamknij kartę „{ $tabTitle }”" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab-button.title`); "Otwórz w nowej karcie" (`browser/browser/places.ftl :: places-open-in-tab.label`); "Przypnij kartę" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`) |
| 4 | **A checkbox or switch that sets a lasting behaviour is the imperfective imperative**: "Używaj", "Pokazuj", "Zezwalaj", "Blokuj". | "Używaj płynnego przewijania" (`browser/browser/preferences/preferences.ftl :: browsing-use-smooth-scrolling.label`); "Zezwalaj", "Blokuj" (`browser/browser/preferences/permissions.ftl :: permissions-allow.label`, `permissions-block.label`) |
| 5 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on names only. | "Nowe okno prywatne" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Ciasteczka i dane witryn" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 6 | **A question in a dialog title stays a question**, opened with "Czy" or a bare infinitive. No "na pewno" where the English has no "Are you sure". | "Czy zezwolić witrynie { $host } na zainstalowanie dodatku?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "Ustawić przeglądarkę { -brand-short-name } jako domyślną?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`); "Czy usunąć drugi skrót?" (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-title`) |
| 7 | **Something in progress is a verbal noun with "…"**: "Wczytywanie…", "Synchronizowanie…". | `toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`; `browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`; "Ponowne uruchamianie…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 8 | **A failure is "Nie można …" or "Nie udało się …"**, or active with Sval as the subject where the English has "{ -brand-short-name } couldn't …". The brand is masculine: "{ -brand-short-name } nie mógł", "zablokował". | "Nie można wczytać języków." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`); "{ -brand-short-name } uniemożliwił tej stronie …" (`browser/browser/addonNotifications.ftl :: addon-install-error-not-signed`) |
| 9 | **The ellipsis is the single character "…"**, with no space before it. | "Znajdź na stronie…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 10 | **Quotation marks are „…”** (U+201E, U+201D). A user's name for a thing goes in them wherever the English quotes it. | "Zamknij kartę „{ $tabTitle }”" (above); "Oglądaj w trybie „Obraz w obrazie”" (`browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label`) |
| 11 | **Keys keep their English names**: Ctrl, Shift, Alt, Enter, Esc, Del, Home, Tab, joined with "+". Space is "spacja", arrows are "strzałka w górę/w dół/w lewo/w prawo". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_UP`; "Wstrzymaj (spacja)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 12 | **On and off are "Włącz/Wyłącz"** for the action and "włączone/wyłączone" (agreeing with the noun) for the state. | "Włącz synchronizację…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "Synchronizacja jest wyłączona" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`) |
| 13 | **A path through Settings keeps "›"** and the category names as translated: "Ustawienia › Synchronizacja i urządzenia". | Sval |
| 14 | **"Internet" has a capital**, as Mozilla writes it. No exclamation mark unless the English has one. | "Szukaj w Internecie" (`browser/browser/browser.ftl :: urlbar-placeholder-search-mode-web-2.placeholder`) |

Sval's English style rules carry over: name the thing every time, one main
idea per sentence, no slogans, say what happens and stop. Polish has no
contractions, so the light tone comes from short active sentences and
everyday words ("możesz", "żeby" or "aby", "przy", "obok").

## 2. Firefox terms

| English | Polish | Note | Citation |
|---|---|---|---|
| tab | karta (f) | "Nowa karta", "Zamknij kartę", "Otwarte karty" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window, private window | okno (n), okno prywatne | "Nowe okno prywatne", "w oknach prywatnych" | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| bookmark | zakładka (f) | Another browser's bookmarks and a bookmarks file. Sval's own are "Ulubione" (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| history | historia (f) | "Wyczyść historię przeglądania…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing data | dane przeglądania | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | pobieranie; "Pobrane" as the list; "pobrany plik" for one | Verb "pobierz" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension, add-on, theme | rozszerzenie (n), dodatek (m), motyw (m) | Light is "Jasny", dark is "Ciemny" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-extension`, `addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie, site data | ciasteczko (n, Pl. ciasteczka), dane witryn | | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | pamięć podręczna | | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | element śledzący (Pl. elementy śledzące) | | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinting | "zbieranie informacji o konfiguracji" is Mozilla's. Sval writes **fingerprinting** (m), "ochrona przed fingerprintingiem", because Mozilla's phrase is too long for a label. A key's fingerprint is "odcisk". | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | reklama (f) | | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | uprawnienie (n) | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | kamera, mikrofon, położenie, powiadomienia | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` |
| autoplay | automatyczne odtwarzanie | | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | wyskakujące okno | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| address bar, address | pasek adresu, adres | Never "URL" where the English says address | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label`; `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine, search | wyszukiwarka (f); "Szukaj" | "Domyślna wyszukiwarka", "podpowiedzi wyszukiwania" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title`, `navbar-search.title` |
| password, password manager | hasło (n), menedżer haseł | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label`; `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out | Zaloguj się, Wyloguj się | | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| passkey, security key | klucz dostępu, klucz zabezpieczający | The code is "kod PIN" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label`, `webauthn-pin-not-set-prompt` |
| sync | synchronizacja (f); "Synchronizuj teraz"; "Synchronizowanie…" | | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | urządzenie (n) | "na tym urządzeniu", "Zarządzaj urządzeniami…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | ustawienia (Pl.) | | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | witryna (f) | Both English words. Never "strona" for a site. | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label` |
| page | strona (f) | "pusta strona" | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | strona startowa | Sval Home is "strona startowa { -brand-short-name(case: "gen") }" | `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | odnośnik (m) | "Kopiuj odnośnik". Never "link". | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin, unpin (verbs) | przypnij, odepnij | | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | skrót klawiaturowy | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar, sidebar | pasek narzędzi, panel boczny | "Panel boczny" is the sidebar beside the page | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label`; `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | „Obraz w obrazie” | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | tryb czytania; the command is "Popraw czytelność" | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | tryb pełnoekranowy | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | zrzut ekranu | | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | powiększenie; "Powiększ", "Pomniejsz", "Rozmiar oryginalny" | | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`, `menu-view-full-zoom-actual-size.label` |
| reload, print, translate | Odśwież, Drukuj, Przetłumacz | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label`; `browser/browser/browser.ftl :: navbar-print.label`, `quickactions-translate` |
| clipboard, folder, separator | schowek, folder, separator | | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label`; `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | grupa kart; Sval's "group" alone is "grupa" | | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view (Mozilla's) | podzielony widok | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view-2.label` |
| inactive, idle | nieaktywny | | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Ostatnio zamknięte karty; "Przywróć ostatnią zamkniętą kartę" | | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Wycisz, Włącz dźwięk | | `toolkit/toolkit/global/videocontrols.ftl :: videocontrols-mute-button.aria-label`, `videocontrols-unmute-button.aria-label` |
| play, pause, resume | Odtwórz, Wstrzymaj, Wznów | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | domyślna przeglądarka | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate, proxy, DNS over HTTPS | certyfikat, proxy, DNS poprzez HTTPS | HTTPS-Only Mode is "tryb używania wyłącznie protokołu HTTPS" | `browser/browser/preferences/preferences.ftl :: certs-description3.label`, `preferences-doh-status-item-off.message`, `httpsonly-group.label` |
| hardware acceleration | sprzętowe przyspieszanie | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| developer tools, page source, Inspect | narzędzia dla programistów, źródło strony, Zbadaj | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode, troubleshooting information | tryb rozwiązywania problemów, informacje do rozwiązywania problemów | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label`; `toolkit/toolkit/about/aboutSupport.ftl :: page-title` |
| update, profile, feedback | aktualizacja, profil, opinia | "Sprawdź dostępność aktualizacji" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label`; `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | Twoja organizacja | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | sztuczna inteligencja; **AI** in compounds and labels ("aplikacja AI", "agent AI") | Mozilla spells it out in sentences. The short form is what the AI apps show. | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading`; Sval |
| quit, restart | Zakończ { -brand-short-name(case: "acc") }, Uruchom { -brand-short-name(case: "acc") } ponownie | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Usuń całą witrynę… | Sval's "Forget this site" is "Zapomnij tę witrynę" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| highlight, comment | wyróżnienie (verb "Wyróżnij"), komentarz | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label` |

A name that works as a brand stays English in Mozilla's Polish and a name
that describes the feature is translated: "Firefox View" stays, Firefox Home
is "Strona startowa Firefoksa", Picture-in-Picture is „Obraz w obrazie”,
Split View is "Podzielony widok".

## 3. Sval's own terms

A kept English name keeps its capital and declines like a Polish noun. A
name that ends in a silent "e" takes an apostrophe before the ending.

| English | Polish | Gender and forms | Reason |
|---|---|---|---|
| Workspace | **Workspace** | m. Workspace’a, Workspace’owi, Workspace, Workspace’em, w Workspace’ie. Pl. Workspace’y, Workspace’ów, Workspace’om, Workspace’ami, Workspace’ach. "Workspace bez nazwy" for Untitled. | The product's central name. "Obszar roboczy" is longer and says "work" about a Workspace named Home. The locative keeps the apostrophe so the name stays readable. |
| Workspace panel | panel Workspace’ów | m. "Ukryj panel Workspace’ów", "w panelu Workspace’ów" | "Panel boczny" is the sidebar beside the page. |
| Workspace switcher | przełącznik Workspace’ów | m | |
| strip | pasek Workspace’ów | m. A list row is "wiersz". | |
| Peek | Peek | m. Peeka, w Peeku, Pl. Peeki. "Nowe okno Peek", "Prywatny Peek" | Brand-like. "Podgląd" is taken by tab and print previews. |
| Quick Peek | Quick Peek | m. "Otwórz odnośnik w Quick Peeku". Never shortened to Peek, never a verb. | Same. |
| Launcher | Launcher | m. Launchera, w Launcherze | |
| Sval Commands | Polecenia { -brand-short-name(case: "gen") } | "polecenie" (n) for a command | Descriptive. |
| Markup | Markup | m, used after "tryb" where a case is needed: "w trybie Markup", "panel Markup". "Utwórz Markup", "Zakończ Markup". | A feature name. |
| Markup Note, note | notatka Markup; notatka | f | |
| to-do, comment, highlight | zadanie, komentarz, wyróżnienie | n, m, n. "Oznacz jako wykonane", "Otwórz ponownie" | |
| Text, Element, Page (Markup tools) | Tekst, Element, Strona | | |
| Colorshift | Colorshift | m. Colorshiftu, Pl. Colorshifty | Coined name. |
| Split | Split | m. Splitu, w Splicie, Pl. Splity. The verb "split" is "podziel". "Separate" is "Rozdziel". | Short, consistent with the other kept names. Mozilla's own feature is "Podzielony widok". |
| Split View | Widok Split | m | |
| pane | część (f) | "Przenieś część w lewo", "Zamień części" | "Panel" is taken. |
| pin (noun), Pins | Pin, Piny | m. Pina, Pin, Pinem, w Pinie, Pl. Piny, Pinów. Verbs "przypnij", "odepnij". | Mozilla has the verbs and no noun. The security code is "kod PIN". |
| pin folder | folder Pinów | m | |
| saved page (of a pin) | zapisana strona | | |
| Favorites, favorite | **Ulubione**; one is "ulubiona strona" or "pozycja" | Plural adjective used as a noun: Ulubionych, do Ulubionych, w Ulubionych. Capital as the feature and the menu. | Mozilla's word for another browser's Favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). See section 4. |
| Favorites menu | menu Ulubione | | |
| Manage Favorites | Zarządzaj Ulubionymi | | As "Zarządzaj zakładkami" (`browser/browser/places.ftl :: places-manage-bookmarks.label`). |
| Crosslink Sync | Crosslink Sync | Not declined. "funkcja Crosslink Sync" where a case is needed. | Brand name. |
| sync folder, shared folder | folder synchronizacji | "folder wspólny dla Twoich urządzeń" | |
| sync key, backup key | klucz synchronizacji, klucz zapasowy | | |
| backup (of the Workspaces) | kopia zapasowa | "Przywróć z kopii zapasowej…" | `browser/browser/places.ftl :: places-cmd-backup.label` |
| code | kod; "kod jednorazowy" | | |
| fingerprint (of the sync key) | odcisk | | Mozilla's word for a certificate's. |
| Isolated Workspace | izolowany Workspace | The adjective declines. The tag is "Izolowany". "Izoluj kartę…", "Wyłącz izolację". | |
| shared (Workspace), shared cookie jar | wspólny; wspólny magazyn ciasteczek | | |
| sign-ins | logowania (Pl.) | "własne logowania", "Wylogowano" for Signed out | "Dane logowania" is Mozilla's word for saved logins, which Sval doesn't keep. |
| agent | agent | m, animate: agenta, agentowi, Pl. agenci, agentów. First mention in a section: "agent AI". | The word the AI apps use. |
| agent Workspace | Workspace agenta | | |
| agent access | dostęp agentów | | |
| pair, unpair, paired | sparuj, usuń sparowanie, sparowany | "Sparowani agenci". "Rozłącz" is Disconnect, for an AI app. | |
| take control, give back, hand over | przejmij kontrolę, oddaj, przekaż | | |
| site tools | narzędzia witryny | | |
| rule, site rule | reguła, reguła witryny | f | |
| tailnet | tailnet | m. w tailnecie | Tailscale's word. |
| Battery Saver | Oszczędzanie baterii | n | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | archiwizuj; Zarchiwizowane karty; Nigdy nie archiwizuj; "Archiwum" | | |
| sleep, awake (tab) | uśpij, uśpiona karta; "Nie usypiaj" | | Mozilla: "usypiaj nieużywane karty" (`browser/browser/preferences/preferences.ftl :: experimental-features-resource-monitor-description`). |
| Satellite Feed | Satellite Feed | m. Pl. Satellite Feedy, gen. Satellite Feeda | Kept, as Peek and Split are. |
| feed, post | kanał, wpis | | |
| pull request, merge request, issue | unchanged | | Service terms. |
| Snip | **Snip** as the tool's name, "odetnij" as the verb | "Kliknij to, co chcesz odciąć", "Odcięto." | "Wytnij" is Cut. |
| Remove from this site | Usuń z tej witryny | | |
| element, removed elements | element, usunięte elementy | | |
| Identify as Chrome | Przedstawiaj się jako Chrome | | |
| Copy Clean Address | Kopiuj czysty adres | | |
| tracking parameters | parametry śledzące | | |
| Sval Card, card | wizytówka { -brand-short-name(case: "gen") }; wizytówka | f | "Karta" is a tab in Polish. |
| Zero-G | Zero-G | Not declined | Brand name. |
| Link Docking, dock | Link Docking; "dokuj" | Not declined: "funkcja Link Docking" | |
| protections | ochrona (f) | "Ochrona na tej witrynie" | Mozilla: "Silniejsza ochrona" (`preferences-etp-level-strict.description`). |
| blocking; No, Balanced, Strict Blocking; Custom | blokowanie; Bez blokowania, Zrównoważone blokowanie, Ścisłe blokowanie; Własne | "poziom blokowania" | "Ścisła" is Mozilla's (`preferences-etp-level-strict.label`). |
| filter list, My filters | lista filtrów, Moje filtry | | |
| allowed domains | dozwolone domeny | | |
| notices | komunikaty | | "Powiadomienia" are notifications. |
| prompt | pytanie | | |
| Drafts | Wersje robocze | | |
| share (SMB) | udział | | |
| Keychain, keyring, Credential Manager | Pęk kluczy, baza kluczy, Menedżer poświadczeń | | The names the systems show in Polish. |
| release candidate | wersja kandydująca | | |

## 4. Favorites and Mozilla's "zakładki"

- Sval's own bookmarks are **Ulubione**, everywhere Sval's English says
  Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **zakładki**:
  "Zakładki do Ulubionych", "Importuj plik zakładek…".
- The places Firefox built and Sval left alone still say "Zakładki".
  Ulubione and zakładki are the same objects there. Don't explain this in
  the UI.

## 5. Recurring phrases

| English | Polish | Citation |
|---|---|---|
| on this device / this device | na tym urządzeniu / to urządzenie | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices / another device | Twoje inne urządzenia / inne urządzenie | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| Learn more / More information | Więcej informacji | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Spróbuj ponownie | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| Not now | Nie teraz | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Zezwól / Nie zezwalaj / Nigdy nie zezwalaj | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always allow / Always deny / Allow Once | Odmów / Zawsze zezwalaj / Zawsze odmawiaj / Zezwól raz | "Zawsze zezwalaj" in `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`; Sval |
| Block / Allowed / Blocked | Blokuj (a setting), Zablokuj (once) / Zezwolono / Zablokowano | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed` |
| Ask / Always ask / Ask first | Pytaj / Zawsze pytaj / Najpierw pytaj | "Zawsze pytaj" in `browser/browser/preferences/preferences.ftl` |
| Cancel / OK / Done | Anuluj / OK / Gotowe | `toolkit/chrome/global/dialog.properties :: button-cancel`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Save | Zachowaj for a setting or an answer; Zapisz for a file | `browser/browser/browser.ftl :: bookmark-panel-save-button.label` |
| Close / Dismiss | Zamknij / Odrzuć (a suggestion), Zamknij (a notice) | `browser/browser/browser.ftl :: qrcode-close-button.aria-label`, `urlbar-result-menu-dismiss-suggestion2` |
| Remove / Delete / Clear | Usuń / Usuń / Wyczyść | `toolkit/toolkit/about/aboutAddons.ftl :: remove-addon-button`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Add / Edit / Rename / Change… | Dodaj / Edytuj / Zmień nazwę / Zmień… | `browser/browser/addonNotifications.ftl :: addon-install-accept-button.label`; `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Choose… / Open | Wybierz… / Otwórz | `browser/browser/preferences/preferences.ftl :: choose-button.label`; `browser/browser/places.ftl :: places-open.label` |
| Open in New Tab / New Window / Private Window | Otwórz w nowej karcie / w nowym oknie / w nowym oknie prywatnym | `browser/browser/places.ftl :: places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Back / Continue / Next / Skip | Wstecz / Kontynuuj / Dalej / Pomiń | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/sync.ftl :: sync-setup-verify-continue`; `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label` |
| Undo / Redo | Cofnij / Ponów | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "Tej czynności nie można cofnąć." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Select All | Wytnij / Kopiuj / Wklej / Zaznacz wszystko | `toolkit/toolkit/global/textActions.ftl` |
| Copied | Skopiowano | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Show / Hide | Pokaż / Ukryj | `browser/browser/places.ftl :: places-show-in-folder.label`; `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Turn on / Turn off; On / Off | Włącz / Wyłącz; Włączone / Wyłączone | `toolkit/toolkit/about/aboutAddons.ftl :: enable-addon-button`, `disable-addon-button` |
| Default / Custom / Always / Never / None | Domyślne / Własne / Zawsze / Nigdy / Brak | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label` |
| Yes / No | Tak / Nie | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Przywróć domyślne / Przywróć / Uruchom ponownie | `browser/browser/customkeys.ftl :: customkeys-reset-all-button`, `customkeys-reset` |
| Import / Export / Send | Importuj / Eksportuj / Wyślij | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-export` |
| Loading… / Syncing… | Wczytywanie… / Synchronizowanie… | rule 7 |
| Show in Folder / New Folder | Pokaż w folderze (macOS: Pokaż w Finderze) / Nowy folder | `browser/browser/places.ftl :: places-show-in-folder.label`; `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label` |
| this site / every site / for { $site } | ta witryna / każda witryna / dla witryny { $site } | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-list` |
| in private windows | w oknach prywatnych | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| Check your internet connection | Sprawdź połączenie z Internetem | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Coś się nie powiodło. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | … bez nazwy | Sval |
| { $count } minutes ago | { $count } min temu | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Dzisiaj / Wczoraj | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| Welcome to { -brand-short-name } | Witamy w { -brand-short-name(case: "loc") } | Sval |

**The kind of device.** Write "to urządzenie", "inne urządzenie", "Twoje
inne urządzenia". Never "komputer", "telefon" or "tablet". A platform's name
stays only where the English names something of the platform's own.

## 6. Fluent mechanics for Polish

- **Unchanged:** message ids, attribute names, variables, selector keys,
  term and message references, `PLATFORM()`, literals such as `{ " " }`,
  `<kbd>` markup, the separators " · " and "›", product and service names
  and technical tokens.
- **Plurals.** Polish has `one`, `few`, `many` and `other`. Every selector
  on a number gives `one`, `few` and `*[many]`, as Mozilla's do
  (`browser/browser/protections.ftl :: bar-tooltip-fingerprinter.title`):
  "1 karta", "2 karty", "5 kart". `many` is the default and serves
  fractions too. Numeric keys the English has (`[0]`, `[1]`) stay. A verb or
  participle agrees: "Zamknięto { $count } kartę / karty / kart" keeps the
  impersonal form, which needs no agreement.
- **Cases.** A variable can't be declined, so a generic noun goes in front
  and takes the case: "witryna { $site }", "na witrynie { $site }", "grupa
  „{ $name }”", "agent „{ $agent }”", "rozszerzenie { $name }". No
  possessive on a variable: "narzędzia witryny { $site }".
- **Gender.** A status word that describes a variable of unknown gender is
  the impersonal form ("Zablokowano") or agrees with the generic noun in
  front.
- **The brand.** `brand.ftl` gives each brand term the cases Mozilla's Polish
  gives Firefox: `{ -brand-short-name(case: "gen") }` is "Svala", `dat`
  "Svalowi", `acc` "Svala", `ins` "Svalem", `loc` "Svalu". Mozilla's own
  messages ask for those cases, so the terms must have them. The brand is
  masculine.
- **Access keys** are a letter of the Polish label, with no diacritic where
  another letter is free, unique within its menu.
- **Search keywords and synonyms** are matched, never shown: Polish words a
  user would type, in lowercase, with and without diacritics where the two
  differ, plus the English ones a Polish user also types.
- **Fragments joined in code** are written to fit their frame: for "The
  agent can { $can }." the frame is "Agent może { $can }." and each
  fragment is an infinitive phrase.
- **Color names** have two sets: standing alone ("Czerwony") and inside a
  sentence ("czerwony").
- **Length.** Polish runs a quarter longer than English. In the Workspace
  panel, menus and the address bar, take the shorter of two correct
  wordings and never abbreviate a word to make it fit.
