# Swedish glossary and style sheet

Rules and terms for translating Sval's UI into Swedish (`sv-SE`). Swedish
Sval shows Mozilla's Swedish for every Firefox message Sval left alone, so
Sval's own Swedish uses Mozilla's words and register. A citation is a file
under Mozilla's `firefox-l10n/sv-SE/` and a message id, as `file :: id`.
"Sval" in a citation column means the term is Sval's choice and Mozilla has
none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Swedish keeps the short, direct sentences.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "du"**, lowercase, with "din/ditt/dina". Never "ni" or "Ni". Mozilla's browser and toolkit files hold "du" about 1,200 times and "ni" 4 times. | "Kontrollera din internetanslutning och försök igen." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Kontrollera stavning medan du skriver" (`browser/browser/preferences/preferences.ftl :: check-user-spelling.label`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an imperative, verb first.** | "Stäng flik" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Öppna länk i delad vy" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label`); "Använd mjuk rullning" (`browser/browser/preferences/preferences.ftl :: browsing-use-smooth-scrolling.label`) |
| 3 | **Labels drop the article and the definite ending**: "Stäng flik", "Fäst i verktygsfält". A sentence keeps normal Swedish definiteness: "den här fliken", "fliken stängs". | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-pin-to-toolbar.label` |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on names only. Kept feature names keep their capital (section 3). | "Nytt privat fönster" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Återställ senast stängda flik" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Kakor och webbplatsdata" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**, as an imperative with "?" or "Vill du …?". | "Tillåt { $host } att installera ett tillägg?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "Gör { -brand-short-name } till din standardwebbläsare?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`) |
| 6 | **Something in progress is the present tense with "…".** | "Synkroniserar…" (`browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label`); "Laddar…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`) |
| 7 | **A failure is "{ -brand-short-name } kunde inte …"** where the English names Sval, and "Det gick inte att …" or "… kunde inte …" otherwise. | "{ -brand-short-name } kunde inte installera sökmodulen …" (`browser/browser/search.ftl :: opensearch-error-duplicate-desc`); "Det gick inte att verifiera din identitet. Försök igen." (73 and 45 strings) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Skriv ut…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Hantera enheter…" (`browser/browser/accounts.ftl :: account-manage-devices`) |
| 9 | **Quotation marks are ”…”** (U+201D on both sides), the Swedish form, wherever the English has “…” or "…". Mozilla's Swedish is mixed: straight "…" in its older strings, English-style “…” in about 140, ”…” in a few. | "Välj “…” för att hantera dem" (`browser/browser/unifiedExtensions.ftl :: unified-extensions-empty-content-explain-manage2`) |
| 10 | **Keys take Mozilla's Swedish names:** Ctrl, Skift, Alt, Enter, Esc, Del, Ins, Backsteg, Tabb, Mellanslag, Home, End, Page Up, Page Down, Uppåtpil, Nedåtpil, joined with "+". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_SHIFT`, `VK_CONTROL`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_UP`, `VK_BACK`, `VK_TAB` |
| 11 | **Compounds are one word.** A compound with a kept English name, a variable, a brand or an abbreviation takes a hyphen: "Workspace-panelen", "Peek-fönster", "{ -brand-short-name }-kort", "AI-app", "HTTPS-läge". Never two nouns side by side with a space. | "Standardwebbläsare", "Flikgrupper" (`browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`), "AI-chattinställningar", "Popup-fönster" |
| 12 | **On and off.** The action is "Slå på" / "Stäng av" for a short button and everyday sentence; the state is "på" / "av" / "avstängd". "Aktivera" / "inaktivera" is kept for a feature that is enabled once, such as agent access in a settings sentence. | "Stäng av" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`); "Slå på fliksynkronisering …" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`); "Synkronisering är avstängd" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Av" (`preferences-contrast-control-off.label`) |
| 13 | **No "vänligen"** unless the English says "please". No exclamation mark unless the English has one. | |
| 14 | **"This" before a Swedish noun is "den här / det här" with the definite form**: "den här webbplatsen", "den här enheten", "det här fönstret". Before a kept English name it is "denna" with the bare name, which avoids a Swedish ending on an English word: "denna Workspace", "denna Split". Mozilla uses both forms. | "den här enheten" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`); "Återställ denna flik" (`browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button`) |
| 15 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Inställningar › Synkronisering och enheter". A path through another product's menus uses the labels that product shows in Swedish. | Sval |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "den/det/de" standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; say what happens and stop.
Swedish has no contractions, so the light tone comes from short active
sentences, "du kan" over "det är möjligt att", and everyday words.

## 2. Firefox terms

Gender: "en" (utrum) or "ett" (neutrum). "Pl." is the plural.

| English | Swedish | Gender, plural | Note | Citation |
|---|---|---|---|---|
| tab | flik | en, Pl. flikar | "Ny flik", "Stäng flik" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | fönster | ett, Pl. fönster | "Nytt fönster" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | privat fönster | ett | "Nytt privat fönster", "i privata fönster" | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| bookmark | bokmärke | ett, Pl. bokmärken | For another browser's bookmarks and a bookmarks file ("bokmärkesfil"). Sval's own are Favoriter (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label`; `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Bokmärkesfältet, Bokmärkesmenyn, Andra bokmärken | | | `toolkit/chrome/places/places.properties` |
| history | historik | en | "Rensa ut tidigare historik…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| browsing data | webbläsardata | | "Rensa webbläsardata" | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | nedladdning; verb "ladda ner" | en, Pl. nedladdningar | Mozilla's menu name "Filhämtaren" is not used in Sval's own text. | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| extension | tillägg | ett, Pl. tillägg | "Hantera tillägg", "Ta bort tillägg". Add-on is "tillägg" too. | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| theme | tema | ett, Pl. teman | Light "Ljust", dark "Mörkt" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme` |
| cookie | kaka | en, Pl. kakor | "Kakor och webbplatsdata" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | webbplatsdata | | | same |
| cache | cache | en | "Cachade filer och sidor" | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | Sparad formulärinfo | | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | spårare | en, Pl. spårare | Tracking protection is "spårningsskydd". | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.label` |
| fingerprinter, fingerprinting | fingeravtrycksspårare; fingeravtrycksspårning | | Fingerprinting protection is "skydd mot fingeravtrycksspårning". A key's or certificate's fingerprint is "fingeravtryck". | `preferences-etp-custom-known-fingerprinting-protection-enabled.label`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | annons | en, Pl. annonser | | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | behörighet | en, Pl. behörigheter | "Webbplatsbehörigheter för { $host }" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-sitepermission-host` |
| camera, microphone, location, notifications | kamera, mikrofon, position, aviseringar | | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-notification2.label`; `browser/chrome/browser/sitePermissions.properties :: permission.geo.label` |
| autoplay | automatisk uppspelning | en | "Video and audio" is "Video och ljud" | `permissions-autoplay2.label` |
| pop-up | popup-fönster | ett | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| virtual reality | virtuell verklighet, VR- | | | `permissions-xr2.label` |
| storage (a site's) | lagring | en | | `browser/browser/preferences/siteDataSettings.ftl :: site-data-column-storage.label` |
| address bar | adressfält | ett | | `addressbar-header-1.label` |
| address (URL) | adress | en, Pl. adresser | "Ange adress" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | sökmotor | en, Pl. sökmotorer | "Standardsökmotor" | `urlbar-searchmode-default2.title` |
| search | Sök | | | `navbar-search.title` |
| search suggestions | sökförslag | Pl. | | `search-show-suggestions-private-windows-2.label` |
| keyword | nyckelord | ett | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-2.value` |
| password | lösenord | ett, Pl. lösenord | | `sync-engine-passwords.label` |
| password manager | lösenordshanterare | en | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled2` |
| sign in, sign out | logga in, logga ut | | | `sync-sign-in.label`, `sync-sign-out2.label` |
| username | användarnamn | ett | | |
| passkey | lösenordsnyckel | en, Pl. lösenordsnycklar | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | säkerhetsnyckel | en | The PIN is "PIN-kod". | `webauthn-user-presence-prompt`, `webauthn-pin-not-set-prompt` |
| sync | synkronisering; synkronisera | en | "Synkronisera nu", "Synkroniserar…". Short compounds use "synk-" (section 3). | `sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | enhet | en, Pl. enheter | "Hantera enheter…" | `account-manage-devices` |
| settings | inställningar | Pl. | One setting is "inställning" (en). | `appmenuitem-settings.label` |
| site settings | webbplatsinställningar | | | `item-site-settings.label` |
| site, website | webbplats | en, Pl. webbplatser | Never "sajt" or "sida" for a site. | 633 strings |
| page | sida | en, Pl. sidor | Web page is "webbsida". Blank page is "Tom sida". | `home-mode-choice-blank.label` |
| home page | startsida | en | | `home-homepage-title.label` |
| link | länk | en, Pl. länkar | "Kopiera länk" | `fxviewtabrow-copy-link` |
| pin (verb), unpin | fäst, lösgör | | "Fäst flik", "Lösgör flik", "Fäst i verktygsfält". Sval's noun is in section 3. | `fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | tangentbordsgenväg | en, Pl. -ar | "genväg" on second mention | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | verktygsfält | ett | | `customize-mode-toolbars.label` |
| sidebar | sidofält | ett | The sidebar beside the page. Not the Workspace panel. | `menu-view-sidebar.label` |
| menu | meny | en | "snabbmeny" for context menu | |
| Picture-in-Picture | bild-i-bild | | | `pictureinpicture-player-title` |
| Reader View | läsarvy | en | "Öppna läsarvy", "Stäng läsarvy" | `menu-view-enter-readerview.label` |
| full screen | helskärm | | "Avsluta helskärm" | `menu-view-full-screen.label` |
| screenshot | skärmdump | en | "Ta skärmdump" | `main-context-menu-take-screenshot.label` |
| zoom | zoom | | "Zooma in", "Zooma ut", "Verklig storlek", "Standardzoom" | `menu-view-full-zoom-enlarge.label` |
| reload | Uppdatera | | "Uppdatera flik" | `main-context-menu-reload-mac.label` |
| print | Skriv ut | | | `menu-file-print.label` |
| translate | Översätt | | | `quickactions-translate` |
| clipboard | urklipp | | | |
| folder | mapp | en, Pl. mappar | "Ny mapp", "Visa i mapp" | `places-show-in-folder.label` |
| separator | avskiljare | en | | `places-add-separator.label` |
| tab group | flikgrupp | en, Pl. flikgrupper | Sval's "group" alone is "grupp" | `appmenuitem-tab-groups.label` |
| split view (Mozilla's) | delad vy | en | Sval's Split is in section 3 | `main-context-menu-open-link-split-view.label` |
| inactive tabs | inaktiva flikar | | "inaktiv" for Sval's "idle" | `appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Nyligen stängda flikar | | "Återställ senast stängda flik" | `menu-history-undo-menu.label` |
| mute, unmute | Ljud av för flik, Ljud på för flik; "Ljud av", "Ljud på" | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause, resume | Spela upp, Pausa, Återuppta | | | `main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | standardwebbläsare | en | | `home-default-browser-title.label` |
| certificate | certifikat | ett | | |
| HTTPS-Only Mode | Endast HTTPS-läge | | | `httpsonly-group.label` |
| DNS over HTTPS | DNS över HTTPS | | "Secure DNS" is "Säker DNS" | `preferences-doh-status-item-off.message` |
| deceptive site, malware | vilseledande webbplats, skadlig programvara | | | `appmenu-help-report-deceptive-site.label` |
| hardware acceleration | hårdvaruacceleration | | | `performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | autorullning, mjuk rullning | | | `browsing-use-autoscroll.label` |
| spelling, dictionary | stavning, ordlista | | | `check-user-spelling.label`; `addon-category-dictionary` |
| font | teckensnitt | ett | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| developer tools, Web Console | utvecklarverktyg, webbkonsol | | | `quickactions-inspector2` |
| page source, Inspect | källkod ("Visa källkod"), Inspektera | | | `main-context-menu-view-page-source.label` |
| Troubleshoot Mode | felsökningsläge | ett | | `appmenu-help-enter-troubleshoot-mode2.label` |
| update | uppdatering | en | "Sök efter uppdateringar" | `update-checkForUpdatesButton.label` |
| profile | profil | en | | |
| feedback | feedback | | "Skicka feedback…" | `appmenu-help-share-ideas.label` |
| your organization | din organisation | | | `addon-installation-blocked-by-policy` |
| AI | AI | | "AI-app", "AI-agent" | 239 strings |
| quit, restart | Avsluta { -brand-short-name }, Starta om { -brand-short-name } | | | `tabbrowser-confirm-close-tabs-with-key-button`; `restart-button-label` |
| Forget About This Site… | Glöm den här webbplatsen… | | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage (extension) | Utvecklare, Version, Senast uppdaterad, Startsida | | | `addon-detail-author-label` |
| run in private windows | Kör i privata fönster | | | `detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | markera / markering, kommentar | | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label`, `pdfjs-comment-floating-button-label` |
| backup | säkerhetskopia (en), säkerhetskopiera | | | `browser/browser/backupSettings.ftl` |

Mozilla's Swedish keeps a branded feature's English name and translates a
descriptive one ("Bild-i-bild", "delad vy", "läsarvy"). Section 3 follows
that.

## 3. Sval's own terms

A kept English name keeps its capital, as in the English. It takes Swedish
grammar around it: the indefinite article, "denna" for "this" (rule 14),
"din/dina", a genitive "-s" and the English plural "-s". A definite ending
on a kept name ("Workspacen") is written only where no rewording avoids it.

| English | Swedish | Gender, plural | How it is used | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | en, Pl. Workspaces | "en Workspace", "denna Workspace", "i denna Workspace", "dina Workspaces", "alla Workspaces", "Workspacens flikar". "Untitled Workspace" is "Namnlös Workspace". | The product's central name. |
| Workspace panel | Workspace-panelen | en | "dölj Workspace-panelen", "i Workspace-panelen". "Panel" alone as a place is "Workspace-panelen" too. | "Sidofält" is the sidebar beside the page. |
| Workspace switcher | Workspace-växlaren | en | | Mozilla's "växlare" (`browser/browser/aiWindow.ftl :: toolbar-switcher-customizable-label-v2.label`). |
| strip | remsa | en | "visa som remsa". A list row is "rad". | |
| Peek | Peek | en, Pl. Peeks | "öppna i en Peek", "Nytt Peek-fönster", "Privat Peek" | Brand-like name. |
| Quick Peek | Quick Peek | en | "Öppna länk i Quick Peek". Never shortened to Peek, never a verb. | Same. |
| Launcher | Launcher | en | "öppna Launchern", "i Launchern" | Names the feature in the docs. |
| Sval Commands | { -brand-short-name }-kommandon | Pl. | "kommando" (ett) | Descriptive. |
| Markup | Markup | no article | "Starta Markup", "Avsluta Markup", "Markup-sidofältet" | Feature name. |
| Markup Note, note | Markup-anteckning; anteckning | en, Pl. -ar | | Mozilla's "anteckning". |
| to-do, comment, highlight | uppgift, kommentar, markering | en; en; en | "Klara uppgifter", "Markera som klar", "Öppna igen" | |
| Text, Element, Page (Markup tools) | Text, Element, Sida | | | |
| Colorshift | Colorshift | en, Pl. Colorshifts | "Den här webbplatsen har en Colorshift" | Coined name. |
| Split | **Split** | en, Pl. Splits | "Skapa Split…", "Lägg till i Split", "i denna Split". The verb "split" is a phrase with the noun ("Split med…", "Skapa en Split"), because "dela" reads as "share". "Separate" is "Dela upp". | Kept like the other names. Mozilla's own "delad vy" is a different feature's name. |
| Split View | Split-vy | en | | |
| pane | ruta | en, Pl. rutor | "Flytta ruta åt vänster", "Byt plats på rutor" | |
| pin (noun), Pins | pin, pins | en, Pl. pins | Lowercase inside a sentence, as the English. "Byt namn på pin", "Gå till pin { $number }", "Namnlös pin", "denna pin", "dina pins". Verbs from Mozilla: "fäst", "lösgör". | Mozilla has the verbs and no noun. |
| pin folder | pin-mapp | en | | |
| saved page (of a pin) | sparad sida | en | "Tillbaka till den sparade sidan" | |
| Favorites, favorite | **Favoriter, favorit** | en, Pl. favoriter | "Lägg till i Favoriter", "Ta bort från Favoriter", "Hantera Favoriter…". Capital where it names the feature or its menu, lowercase for one item. | Mozilla uses "Favoriter" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Crosslink Sync | Crosslink Sync | no article | "Slå på Crosslink Sync" | Brand name. |
| sync (Sval's) | synkronisering; synkronisera | | "Synkronisering och enheter", "Sluta synkronisera" | Mozilla's words. |
| sync folder, shared folder | synkmapp | en | "i synkmappen". "The folder your devices share" is "mappen som dina enheter delar". | "Synkroniseringsmapp" is too long for the panel's footer. |
| sync key | synknyckel | en | | |
| backup key | reservnyckel | en | "Ange reservnyckel" | Short, and says what the key is for. |
| backup (of the Workspaces) | säkerhetskopia | en, Pl. -kopior | "Återställ från säkerhetskopia…" | Mozilla. |
| code (Add a device) | kod | en | "engångskod" | |
| fingerprint (of the sync key) | fingeravtryck | ett | | Mozilla's word for a certificate's. |
| Isolated Workspace | isolerad Workspace | | "en isolerad Workspace", "isolerade Workspaces". Tag "Isolerad". "Isolate Tab…" is "Isolera flik…", "Stop isolating" is "Sluta isolera". | |
| shared (Workspace), shared cookie jar | delad Workspace; delad kakburk | | | |
| sign-ins | inloggningar | Pl. | "egna inloggningar". "Signed out" is "Utloggad". | |
| agent | agent | en, Pl. agenter | "AI-agent" on first mention | |
| agent Workspace | agent-Workspace | en | | |
| agent access | agentåtkomst | en | | |
| pair, unpair, paired | parkoppla, ta bort parkoppling, parkopplad | | | The usual Swedish for pairing devices. |
| take control, give back, hand over | ta över, lämna tillbaka, lämna över | | "{ $agent } styr denna Workspace" | |
| site tools | webbplatsverktyg | Pl. | "verktyg från { $site }" | |
| rule, site rule | regel, webbplatsregel | en, Pl. regler | | |
| tailnet | tailnet | ett | | Tailscale's word. |
| Battery Saver | Batterisparläge | ett | | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | arkivera; Arkiverade flikar; Arkivera aldrig; "Arkiv" | | | |
| idle | inaktiv | | | Mozilla's "Inaktiva flikar". |
| sleep, awake (tab) | viloläge; vaken | | "Försätt i viloläge", "Håll vaken", "Flik i viloläge" | |
| Satellite Feed | Satellitflöde | ett, Pl. -n | | A descriptive compound reads naturally. |
| feed, post | flöde, inlägg | ett; ett | | Mozilla's "flöde". |
| pull request, merge request, issue | unchanged | | | Service terms. |
| Snip | Snip as the tool's name, "klipp bort" as the verb | | "Klipp ut" is Cut. | |
| Remove from this site | Ta bort från den här webbplatsen | | | |
| element | element | ett, Pl. element | "Borttagna element" | |
| Identify as Chrome | Identifiera som Chrome | | | |
| Copy Clean Address | Kopiera ren adress | | | |
| tracking parameters | spårningsparametrar | | | |
| Sval Card, card | { -brand-short-name }-kort; kort | ett | | |
| Zero-G | Zero-G | | | Brand name. |
| Link Docking, dock | Länkdockning; docka | en | | Descriptive compound. |
| Home (Sval Home) | startsidan | | | |
| protections | skydd | ett, Pl. skydd | "Skydd för den här webbplatsen" | |
| blocking; No, Balanced, Strict Blocking; Custom | blockering; Ingen blockering, Balanserad blockering, Strikt blockering; Anpassad | | | "Strikt", "Anpassad" are Mozilla's. |
| filter list, My filters | filterlista, Mina filter | | | |
| allowed domains | tillåtna domäner | | | |
| exception | undantag | ett | | |
| notices | meddelanden | | | |
| prompt | fråga | en | | |
| Drafts | Utkast | | | |
| share (SMB) | delad mapp | | | |
| keyring, Keychain, Credential Manager | nyckelring (macOS: Nyckelring, Windows: Autentiseringshanteraren) | | | The systems' own Swedish names. |

## 4. Favorites and Mozilla's "bokmärken"

- Sval's English calls its own bookmarks Favorites, and the Swedish calls
  them **Favoriter**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **bokmärke**:
  "Bokmärken till Favoriter", "Importera bokmärkesfil…".
- The places Firefox built and Sval left alone still say "Bokmärken" in
  Swedish. Favoriter and bokmärken are the same objects there. The UI does
  not explain this.
- A bookmarklet is "bookmarklet" (en, Pl. bookmarklets).

## 5. Recurring phrases

| English | Swedish | Citation |
|---|---|---|
| on this device / this device | på den här enheten / den här enheten | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| your other devices / another device | dina andra enheter / en annan enhet | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| Learn more | Läs mer | `urlbar-result-menu-learn-more.label` |
| Try again | Försök igen | `select-translations-panel-try-again-button.label` |
| Not now | Inte nu | `default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Tillåt / Tillåt inte / Tillåt aldrig | `permissions-allow.label`, `xpinstall-prompt-dont-allow.label` |
| Deny / Always allow / Always deny / Allow Once | Neka / Tillåt alltid / Neka alltid / Tillåt en gång | Sval |
| Block / Allowed / Blocked | Blockera / Tillåten / Blockerad | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed` |
| Ask / Always ask / Ask first | Fråga / Fråga alltid / Fråga först | `state.current.prompt` |
| Remember | Kom ihåg | `webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save / Close | Avbryt / OK / Klar / Spara / Stäng | `bookmark-panel-cancel.label`, `customize-mode-done.label` |
| Dismiss | Stäng | Sval |
| Remove / Delete | Ta bort | `app-manager-remove.label`, `downloads-cmd-delete-file.label` |
| Clear / Forget | Rensa / Glöm | `sanitize-button-ok2.label` |
| Add / Edit / Rename / Change… / Choose… | Lägg till / Redigera / Byt namn / Ändra… / Välj… | `choose-button.label` |
| Open / in New Tab / New Window / Private Window | Öppna / Öppna i ny flik / Öppna i nytt fönster / Öppna i nytt privat fönster | `browser/browser/places.ftl :: places-open-in-tab.label` |
| Back / Continue / Next / Skip | Tillbaka / Fortsätt / Nästa / Hoppa över | `sync-setup-verify-continue` |
| Undo / Redo | Ångra / Gör om | `customize-mode-undo-cmd.label` |
| "You can't undo …" | "… kan inte ångras." | `sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | Klipp ut / Kopiera / Klistra in / Kopierad | `text-action-cut.label` |
| Select All | Markera allt | `menu-select-all.label` |
| Show / Hide | Visa / Dölj | `full-screen-autohide.label` |
| Turn on / Turn off; On / Off | Slå på / Stäng av; På / Av | rule 12 |
| Default / Custom / Always / Never / None | Standard / Anpassad / Alltid / Aldrig / Ingen (Inget, Inga) | |
| Reset / Restore / Restart | Återställ / Återställ / Starta om | `customkeys-reset` |
| Import / Export… / Send | Importera / Exportera… / Skicka | |
| Loading… / Syncing… | Laddar… / Synkroniserar… | rule 6 |
| this site / every site | den här webbplatsen / alla webbplatser | |
| this page | den här sidan | |
| in private windows | i privata fönster | `content-blocking-option-private.label` |
| Check your internet connection | Kontrollera din internetanslutning | `translations-panel-error-load-languages-hint` |
| Something went wrong. | Något gick fel. | `certificate-viewer-error-title` |
| Untitled … | Namnlös … | `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | för { $count } minuter sedan | `newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Idag / Igår | `urlbar-result-dates-today` |
| Welcome to { -brand-short-name } | Välkommen till { -brand-short-name } | `preonboarding-title` |

**The kind of device.** Write "den här enheten", "en annan enhet", "dina
andra enheter". Never "dator", "mobil", "telefon" or "surfplatta". A
platform's name stays only where the English names something of the
platform's own.

## 6. Fluent mechanics for Swedish

- **Unchanged:** message ids, attribute names, variables, selector keys,
  term and message references, `PLATFORM()`, literals such as `{ " " }`,
  `<kbd>` tags, " · " and "›", product and service names, technical tokens.
- **Access keys:** a letter that occurs in the Swedish label, unique within
  its menu, as Mozilla does (`browser/browser/menubar.ftl`).
- **Search keywords and synonyms** are matched, never shown: Swedish words a
  user would type, lowercase, plus the English ones a Swedish user also
  types and the kept feature name.
- **Plurals:** Swedish has `one` and `other`. Zero takes `other`. Keep every
  numeric key the English has. Adjectives and participles agree with number
  and gender: "{ $count } flik stängd" / "{ $count } flikar stängda",
  "{ $count } element borttaget" / "{ $count } element borttagna".
- **Gender:** a variable's gender is unknown, so a participle that would
  agree with it is avoided or a noun is put in front: "Workspacen
  ”{ $name }”", "gruppen ”{ $name }”", "tillägget { $name }".
- **Definiteness:** a user's name or a site stands bare after a preposition:
  "på { $site }", "för { $site }".
- **Genitive:** no ending on a variable or on the brand. Write "verktyg från
  { $site }", "inställningarna i { -brand-short-name }". Mozilla's
  "{ -brand-short-name }:s" is the fallback where a genitive can't be
  avoided.
- **Word order:** Swedish is verb-second. A sentence that opens on an
  adverbial or a subordinate clause puts the verb before the subject: "När
  du stänger fönstret tar { -brand-short-name } bort …".
- **Sentence fragments joined in code** are written to fit their frame: a
  fragment after "Agenten kan { $can }." is an infinitive phrase.
- **Color names** standing alone take a capital ("Röd"), inside a sentence
  none ("röd").
- **The brand** takes no article. Compounds take a hyphen:
  "{ -brand-short-name }-kort". `brand.ftl` repeats the English values.
- **Length:** Swedish runs slightly longer than English. Prefer the shorter
  of two correct wordings in the Workspace panel, menus and buttons.
