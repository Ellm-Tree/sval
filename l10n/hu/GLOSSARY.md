# Hungarian glossary and style sheet

Rules and terms for translating Sval's UI into Hungarian (`hu`). Hungarian
Sval shows Mozilla's Hungarian for every Firefox message Sval left alone, so
Sval's own Hungarian uses Mozilla's words and register. A citation is a file
under Mozilla's `firefox-l10n/hu/` and a message id, as `file :: id`. "Sval"
in a citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Formal address, third person singular**, as Mozilla: "Válassza", "Kattintson", "próbálja újra", "az eszközei". The pronoun "Ön" is capitalised and written only where the sentence needs it. Never "te", "kattints". | "Ellenőrizze az internetkapcsolatát, és próbálja újra." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Amíg Ön böngészik, …" (`browser/browser/protections.ftl :: protection-report-page-summary`) |
| 2 | **A button, menu item or tooltip that names an action is a verbal noun in -ás/-és** with its object in the possessive: "Lap bezárása", "Megnyitás új lapon". No imperative on a control. | "Lap bezárása" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Megnyitás új lapon" (`browser/browser/places.ftl :: places-open-in-tab.label`); "Hivatkozás másolása" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link`) |
| 3 | **An instruction in a sentence is the formal imperative.** | "Kattintson az „Adatok helyreállítása” gombra és válassza ki ezt a fájlt" (`browser/browser/backupSettings.ftl :: backup-file-moz-browser-restore-step-2-1`) |
| 4 | **Sentence case everywhere.** Only the first word and proper names take a capital: "Új privát ablak". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| 5 | **A question in a dialog title stays a question**, with the verb in the formal second person: "Törli a(z) „{ $name }” Workspace-t?". "Biztos, hogy …?" only where the English has "Are you sure". | "Engedélyezi, hogy a(z) { $host } egy kiegészítőt telepítsen?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "Eltávolít egy másik gyorsbillentyűt?" (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-title`) |
| 6 | **Something in progress is the verbal noun with "…"**: "Betöltés…", "Szinkronizálás…". | `toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`; `browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2` |
| 7 | **A failure is "A { -brand-short-name } nem tudta …" or "Nem sikerült …".** | "A { -brand-short-name } nem tudta letölteni …" (`browser/browser/search.ftl :: opensearch-error-download-desc`); "Nem sikerült ellenőrizni a személyazonosságát." |
| 8 | **The ellipsis is "…"**, with no space before it. | "Nyomtatás…" (`browser/browser/menubar.ftl :: menu-file-print.label`) |
| 9 | **Quotation marks are „…”** (U+201E, U+201D). Inner quotes are »…«. | "… a(z) „{ $conflict }” használja" (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-body`) |
| 10 | **Key names stay as the keyboard shows them:** Ctrl, Shift, Alt, Enter, Esc, Del, Backspace, Tab, Home, End. Space is "Szóköz", arrow keys are "nyílbillentyűk". Joined with "+". | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`; `toolkit/chrome/global/keys.properties :: VK_DELETE` |
| 11 | **The article before a variable is "a(z)"**, since its first sound is unknown. Before a kept name the article follows the sound: "a Workspace", "a Sval", "a Peek", "az MI". | "A(z) { $addonName } nem telepíthető" (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`) |
| 12 | **On and off are "bekapcsolás/kikapcsolás"** for the action, "be van kapcsolva/ki van kapcsolva" for the state, "Be"/"Ki" for a bare value. | "Szinkronizálás bekapcsolása…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "A Sync ki van kapcsolva" (`appmenuitem-fxa-sync-off-title`); "Ki" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 13 | **No "kérem/kérjük"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 14 | **A comma goes before "hogy", "mert", "ha", "amely", "és" joining two clauses with their own verbs**, as Hungarian spelling requires. | Mozilla throughout |
| 15 | **A path through Settings keeps "›"** with Sval's category names as translated: "Beállítások › Szinkronizálás és eszközök". | Sval |

Sval's English style carries over: name the thing every time, one idea per
sentence, no slogans, say what happens and stop. Prefer the active voice and
"-hat/-het" ("megnyithatja") over "lehetséges". Avoid the "-ásra/-ésre
kerül" officialese.

## 2. Firefox terms

| English | Hungarian | Note | Citation |
|---|---|---|---|
| tab | lap | "Új lap", "Lap bezárása", "Nyitott lapok" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window, private window | ablak, privát ablak | "Új privát ablak", "privát ablakokban". Private Browsing is "privát böngészés". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| bookmark | könyvjelző | For another browser's bookmarks and a bookmarks file ("könyvjelzőfájl"). Sval's own are Kedvencek (section 4). Folder names: "Könyvjelzők eszköztár", "Könyvjelzők menü", "Más könyvjelzők". | `browser/browser/browser.ftl :: library-bookmarks-menu.label`; `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle` |
| history | előzmények | "Előzmények törlése…", "Böngészési és letöltési előzmények" | `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| browsing data | böngészési adatok | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | letöltés | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension, add-on | kiegészítő | Mozilla uses one word for both. | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| theme | téma | Light "Világos", dark "Sötét", system "Rendszer" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme` |
| cookie, site data | süti, oldaladatok | "Sütik és oldaladatok" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | gyorsítótár | | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | követő | Tracking is "követés", tracking protection "követés elleni védelem". | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinter, fingerprinting | ujjlenyomat-készítő, ujjlenyomat-készítés | A key's fingerprint is "ujjlenyomat". | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label` |
| ad | hirdetés | | Mozilla has "hirdetés" and "reklám"; Sval uses the first. |
| permission | engedély | The Settings heading is "Jogosultságok". | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | kamera, mikrofon, hely, értesítések | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-location2.label` |
| autoplay | automatikus lejátszás | | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | felugró ablak | | `browser/browser/browser.ftl :: popups-infobar-dont-show-message2.label` |
| virtual reality | virtuális valóság | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage | tárhely | | `browser/browser/preferences/siteDataSettings.ftl :: site-data-column-storage.label` |
| address bar, address | címsáv, cím | "Cím megadása" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | keresőszolgáltatás | "Alapértelmezett keresőszolgáltatás" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search, search suggestions | keresés, keresési javaslatok | | `browser/browser/browser.ftl :: navbar-search.title` |
| keyword | kulcsszó | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password, password manager | jelszó, jelszókezelő | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| sign in, sign out, username | bejelentkezés, kijelentkezés, felhasználónév | | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label` |
| passkey, security key | jelkulcs, biztonsági kulcs | PIN stays "PIN-kód". | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| sync | szinkronizálás | "Szinkronizálás most", "Szinkronizálás…" | `browser/browser/preferences/preferences.ftl :: prefs-sync-now-button-2.label` |
| device | eszköz | "ezen az eszközön", "Eszközök kezelése…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | beállítások | | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | webhely | Never "oldal" for a site, though Mozilla's older strings do. | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| page, home page | oldal, kezdőlap | | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label`; `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | hivatkozás | | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin, unpin (verb) | rögzítés, feloldás | "Lap rögzítése", "Rögzítés az eszköztárra" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | gyorsbillentyű | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar, sidebar, menu | eszköztár, oldalsáv, menü | Context menu is "helyi menü". | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | Kép a képben | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | olvasó nézet | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | teljes képernyő | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | képernyőkép | | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | nagyítás | "Nagyítás", "Kicsinyítés", "Valódi méret" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label` |
| reload | újratöltés | Mozilla also has "Frissítés"; Sval keeps that word for updates. | `browser/browser/browser.ftl :: reduced-protection-infobar-reload-button` |
| print, translate, clipboard | nyomtatás, fordítás, vágólap | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| folder, separator | mappa, elválasztó | "Új mappa", "Megjelenítés mappában" | `browser/browser/places.ftl :: places-show-in-folder.label` |
| tab group, group | lapcsoport, csoport | | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| inactive tabs | inaktív lapok | Sval's "idle" is "inaktív". | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Nemrég bezárt lapok; "Legutóbb bezárt lap újranyitása" | | `browser/browser/menubar.ftl :: menu-history-undo-menu.label` |
| mute, unmute | némítás, visszahangosítás | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause | lejátszás, szünet | Resume is "folytatás". | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label` |
| default browser | alapértelmezett böngésző | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate, proxy | tanúsítvány, proxy | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| DNS over HTTPS | HTTPS feletti DNS | "Secure DNS" is "biztonságos DNS". HTTPS-Only Mode is "Csak HTTPS mód". | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message` |
| hardware acceleration | hardveres gyorsítás | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | automatikus görgetés, finom görgetés | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label` |
| spelling, dictionary, font, language | helyesírás, szótár, betűkészlet, nyelv | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| developer tools, Web Console, page source, Inspect | fejlesztői eszközök, webkonzol, oldal forrása, vizsgálat | | `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| Troubleshoot Mode | hibaelhárítási mód | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | frissítés | "Frissítések keresése" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile, feedback | profil, visszajelzés | | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | a szervezete | | `browser/browser/downloads.ftl :: downloads-blocked-by-content-analysis` |
| AI | MI | "MI-alkalmazás", "MI-ügynök" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| About, Help | A { -brand-short-name } névjegye, Súgó | | `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | Kilépés a { -brand-short-name }ból; újraindítás | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| Forget About This Site… | Webhely elfelejtése… | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| highlight, comment | kiemelés, megjegyzés | | `toolkit/toolkit/pdfviewer/viewer.ftl` |
| backup, restore | biztonsági mentés, helyreállítás | Restoring a tab or a default is "visszaállítás". | `browser/browser/backupSettings.ftl :: backup-file-path-label` |

Mozilla's Hungarian keeps branded features in English (Firefox View, Pocket)
and translates descriptive ones ("Kép a képben", "Osztott nézet"). Section 3
follows that.

## 3. Sval's own terms

A kept English name takes Hungarian suffixes. After a written vowel that is
silent the suffix joins with a hyphen ("Workspace-ek", "Workspace-ben"),
otherwise directly ("Peekben", "Launchert", "Splitek"). Vowel harmony follows
the pronunciation.

| English | Hungarian | Forms and notes |
|---|---|---|
| Workspace | **Workspace** | a Workspace, Workspace-t, Workspace-ek, Workspace-ben, Workspace-be, Workspace-ből, Workspace-hez, Workspace-re, Workspace-nek, Workspace-szel, Workspace-e (possessed). "Névtelen Workspace". Compounds take a hyphen: "Workspace-név", "Workspace-váltó". |
| Workspace panel, panel | **Workspace-sáv** | Matches címsáv and oldalsáv. "Oldalsáv" is the sidebar beside the page. |
| Workspace switcher | Workspace-váltó | |
| strip | sor (Workspace-sor) | A list row is also "sor". |
| Peek | Peek | Peeket, Peekben, Peekek. "Új Peek ablak", "Privát Peek". |
| Quick Peek | Quick Peek | "Hivatkozás megnyitása Quick Peekben". Never shortened to Peek. |
| Launcher | Launcher | Launchert, Launcherben. |
| Sval Commands, command | { -brand-short-name }-parancsok, parancs | |
| Markup | Markup | Markupot, Markupban. "Markup-oldalsáv". The verb becomes a phrase: "Markup hozzáadása". |
| Markup Note, note | Markup-jegyzet, jegyzet | |
| to-do, comment, highlight | teendő, megjegyzés, kiemelés | "Kész" for done, "Megjelölés készként", "Újranyitás". |
| Colorshift | Colorshift | Colorshiftet, Colorshiftek. |
| Split | Split | Splitet, Splitben, Splitek. The verb "split" is "felosztás". Split View is "Split nézet". |
| pane | panel | "Panel áthelyezése balra", "Panelek felcserélése". |
| pin (noun), Pins | rögzített lap, rögzített lapok | Mozilla's "Rögzített lapok" (`browser/browser/tabbrowser.ftl`). Short form in a count or heading: "rögzített". Verbs "rögzítés", "feloldás". |
| pin folder | "mappa a rögzített lapoknak", "rögzítettek mappája"; "mappa" where the pins row is the context | |
| saved page (of a pin) | mentett oldal | |
| Favorites, favorite | **Kedvencek, kedvenc** | Section 4. "Hozzáadás a Kedvencekhez", "Kedvencek kezelése…". Capitalised when it names the feature or its menu. |
| Crosslink Sync | Crosslink Sync | "a Crosslink Sync", Crosslink Syncet, Crosslink Synckel. |
| sync (Sval's) | szinkronizálás | "Szinkronizálás és eszközök", "Szinkronizálás leállítása". |
| sync folder, shared folder | szinkronizálási mappa, megosztott mappa | |
| sync key, backup key | szinkronizálási kulcs, mentési kulcs | "Biztonsági kulcs" is the hardware security key, so the backup key is "mentési kulcs". |
| backup (of the Workspaces) | biztonsági mentés | "Helyreállítás biztonsági mentésből…" |
| code, one-time code | kód, egyszer használatos kód | |
| fingerprint (of the key) | ujjlenyomat | |
| Isolated Workspace, isolate | elszigetelt Workspace, elszigetelés | Tag "Elszigetelt". "Stop isolating" is "Elszigetelés megszüntetése". |
| shared (sign-ins, cookie jar) | közös | "Közös sütitároló" |
| sign-ins | bejelentkezések | |
| agent | **ügynök** | "MI-ügynök" on first mention. "Ügynök-Workspace" for an agent's Workspace, "ügynökhozzáférés" for agent access. |
| pair, unpair, paired | párosítás, párosítás megszüntetése, párosított | Mozilla: "A párosítás sikertelen." (`browser/browser/accounts.ftl :: fxa-qrcode-error-title`) |
| take control, give back, hand over | irányítás átvétele, visszaadás, átadás | |
| site tools | Webhelyeszközök as the setting's name, "a webhely eszközei" in a sentence | |
| rule, site rule | szabály, webhelyszabály | |
| tailnet | tailnet | Tailscale's word. |
| Battery Saver | Energiatakarékos mód | Descriptive, so translated. |
| Archive, archived tabs | archiválás, archivált lapok | "Soha ne archiválja" |
| idle | inaktív | |
| sleep, awake | alvás (alvó lap, elaltatás), ébren tartás | |
| Satellite Feed | Satellite Feed | Satellite Feedet, Satellite Feedek. |
| feed, post | hírforrás, bejegyzés | |
| pull request, merge request, issue | unchanged | The services' own words. |
| Snip | Snip as the tool's name, "levágás" as the verb | "Kivágás" is Cut. |
| Remove from this site | Eltávolítás erről a webhelyről | |
| element, removed elements | elem, eltávolított elemek | |
| Identify as Chrome | Azonosítás Chrome-ként | |
| Copy Clean Address | Tiszta cím másolása | |
| tracking parameters | követési paraméterek | |
| Sval Card | { -brand-short-name }-kártya | |
| Zero-G | Zero-G | |
| Link Docking, dock | Link Docking; "dokkolás" as the verb | |
| Home (Sval Home) | { -brand-short-name } kezdőlap | |
| protections | védelmek | |
| Privacy and protection (Settings category) | Magánszféra és védelem | "Adatvédelem és védelem" would repeat "védelem". "Privacy and Security" stays Mozilla's "Adatvédelem és biztonság". |
| blocking; No, Balanced, Strict Blocking; Custom | blokkolás; Nincs blokkolás, Kiegyensúlyozott blokkolás, Szigorú blokkolás; Egyéni | Mozilla: "Szigorú", "Egyéni". |
| filter list, My filters | szűrőlista, Saját szűrők | |
| allowed domains | engedélyezett domainek | |
| exception | kivétel | |
| notices | Jelzések (the toolbar's list). "Értesítések" is a site's notifications. | |
| prompt | kérdés | |
| Drafts | Piszkozatok | |
| share (SMB) | megosztás | |
| Keychain, keyring, Credential Manager | Kulcskarika (macOS), kulcstartó (Linux), Hitelesítőadat-kezelő (Windows) | The names the systems show in Hungarian. |
| release candidate | kiadásra jelölt változat | |

## 4. Favorites and Mozilla's "Könyvjelzők"

- Sval's own bookmarks are **Kedvencek** wherever the English says Favorites.
  Mozilla uses the word for another browser's favorites
  (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`).
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks or a bookmarks file: **könyvjelző**, "könyvjelzőfájl".
- The Firefox surfaces Sval left alone still say "Könyvjelzők". The UI does
  not explain this, and never writes "Kedvencek (könyvjelzők)".

## 5. Recurring phrases

| English | Hungarian | Citation |
|---|---|---|
| on this device / this device | ezen az eszközön / ez az eszköz | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| another device / your other devices | egy másik eszköz / a többi eszköze | Sval |
| Learn more | További tudnivalók | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Újrapróbálkozás; in a sentence "próbálja újra" | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| Not now | Most nem | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow, Block / Deny | Engedélyezés / Tiltás / Elutasítás | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`, `permissions-block.label` |
| Always allow / Never allow / Always deny | Mindig engedélyezze / Sosem engedélyezze / Mindig utasítsa el | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-never-allow.label` |
| Allowed / Blocked / Ask | Engedélyezve / Tiltva / Rákérdezés | `browser/chrome/browser/sitePermissions.properties` |
| Cancel / OK / Done / Save / Close | Mégse / OK / Kész / Mentés / Bezárás | `browser/browser/browser.ftl :: bookmark-panel-cancel.label` |
| Dismiss | Bezárás | Sval |
| Remove / Delete / Clear | Eltávolítás / Törlés / Törlés | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Forget | Elfelejtés | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Rename / Change… | Hozzáadás / Szerkesztés / Átnevezés / Módosítás… | `browser/browser/customkeys.ftl :: customkeys-change` |
| Choose… | Tallózás… for a file or folder, otherwise Kiválasztás… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open All | Megnyitás / Összes megnyitása | `browser/browser/places.ftl :: places-open.label` |
| Back / Continue, Next / Skip | Vissza / Tovább / Kihagyás | `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label` |
| Undo / Redo | Visszavonás / Újra | `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| You can't undo this. | Ez a művelet nem vonható vissza. | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | Kivágás / Másolás / Beillesztés / Másolva | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label` |
| Select All | Minden kijelölése | `browser/browser/pageInfo.ftl :: menu-select-all.label` |
| Show / Hide | Megjelenítés / Elrejtés | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Turn on / Turn off; On / Off | Bekapcsolás / Kikapcsolás; Be / Ki | rule 12 |
| Default / Custom / None | Alapértelmezett / Egyéni / Nincs | `browser/browser/preferences/fonts.ftl :: fonts-minsize-none.label` |
| Always / Never / Yes / No | Mindig / Soha / Igen / Nem | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Visszaállítás / Visszaállítás (helyreállítás from a backup) / Újraindítás | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Import / Export… / Send | Importálás / Exportálás… / Küldés | `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… / Syncing… | Betöltés… / Szinkronizálás… | rule 6 |
| this site / every site | ez a webhely / minden webhely | Sval |
| Something went wrong. | Valami hiba történt. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | Névtelen … | `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | { $count } perce | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Ma / Tegnap | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| Welcome to { -brand-short-name } | Üdvözli a { -brand-short-name } | `browser/browser/preonboarding.ftl :: preonboarding-title` |
| Check your internet connection | Ellenőrizze az internetkapcsolatát | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |

**The kind of device.** Write "ez az eszköz", "egy másik eszköz", "a többi
eszköze". Never "számítógép", "telefon" or "táblagép". A platform's name
stays only where the English names something of the platform's own.

## 6. Fluent mechanics for Hungarian

- **Unchanged:** message ids, attribute names, variables, selector keys,
  terms, functions, literals, markup tags, " · " and "›", product and
  service names, technical tokens, comments (in English).
- **Plurals.** Hungarian has `one` and `other`. A noun after a number stays
  singular ("{ $count } lap"), so the two variants often differ only where
  the English `[one]` drops the number ("ez a lap") or the verb agrees.
  Keep both categories and every numeric key the English has.
- **Cases on a variable.** A variable can't take a suffix reliably. Put a
  generic noun after it and suffix the noun: "a(z) „{ $name }” Workspace-ben",
  "a(z) { $site } webhelyen", "a(z) { $agent } ügynök". Where no noun fits,
  use a postposition or "itt: { $site }", "innen: { $site }", as Mozilla
  does (`browser/browser/search.ftl :: opensearch-error-download-desc`).
  Possession by a variable: "a(z) { $site } eszközei".
- **No gender.** Hungarian has none, so pronouns need no care.
- **Word order.** The focus stands before the verb. Build each sentence
  around the placeable instead of copying the English order.
- **Sentence fragments joined in code** are written to fit their frame, and
  a `-first`/`-later` pair differs by the capital alone.
- **The brand.** "a { -brand-short-name }", with suffixes written straight
  after the placeable for "Sval": "{ -brand-short-name }t",
  "{ -brand-short-name }ban", "{ -brand-short-name }ba",
  "{ -brand-short-name }ból", "{ -brand-short-name }hoz",
  "{ -brand-short-name }nak", "{ -brand-short-name }lal",
  "{ -brand-short-name }ra", as Mozilla writes "{ -brand-short-name }ból"
  (`browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`).
  Compounds take a hyphen: "{ -brand-short-name }-kártya". `brand.ftl`
  repeats the English values.
- **Access keys.** A letter of the Hungarian label, unique in its menu, as
  Mozilla does.
- **Search keywords** (`-keywords`, `-synonyms`) are matched, never shown:
  Hungarian words a user would type, lowercase, plus the English ones a
  Hungarian user also types.
- **Length.** Hungarian runs longer than English. In the Workspace-sáv,
  menus and buttons prefer the shorter correct wording and never abbreviate.
