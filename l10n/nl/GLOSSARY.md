# Dutch glossary and style sheet

Rules and terms for translating Sval's UI into Dutch (`nl`). Dutch Sval
shows Mozilla's Dutch for every Firefox message Sval left alone, so Sval's
own Dutch uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/nl/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Dutch keeps the short, direct sentences and
takes Mozilla's formal address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "u"**, lowercase, with "uw". Never "je", "jij" or "jouw". Mozilla's browser and toolkit files hold "u" about 1,300 times and "je" once. Verb forms: "u kunt", "u hebt", "u bent", "u wilt". | "U bent niet aangemeld" (`browser/browser/preferences/preferences.ftl :: account-placeholder2.label`); "Wilt u hier uw tabbladen van andere apparaten zien?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive phrase: object first, verb last.** A prepositional part comes after the verb. No "u", no imperative. | "Tabblad sluiten" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Koppeling kopiëren" (`browser/browser/browserContext.ftl :: main-context-menu-copy-link-simple.label`); "Openen in nieuw tabblad" (`browser/browser/places.ftl :: places-open-in-tab.label`); "Hardwareversnelling gebruiken wanneer beschikbaar" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`); "Een nieuw privénavigatievenster openen ({ $shortcut })" (`browser/browser/browser.ftl :: toolbar-button-new-private-window.tooltiptext`) |
| 3 | **An instruction in a sentence is the bare imperative**, with "u/uw" where a pronoun is needed. | "Controleer uw internetverbinding en probeer het opnieuw." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Klik op Inschakelen en probeer het opnieuw." (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`); "Zet tabbladsynchronisatie aan om …" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on names only. | "Nieuw privévenster" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Laatst gesloten tabblad opnieuw openen" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Cookies en websitegegevens" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**: an infinitive phrase with "?", or "Mag … ?". Don't add "Weet u zeker" where the English has no "Are you sure". | "{ $tabCount } tabbladen sluiten?" (`browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-title`); "Mag { $host } een add-on installeren?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "{ -brand-short-name } uw standaardbrowser maken?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`) |
| 6 | **Something in progress is the infinitive with "…".** | "Laden…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "Synchroniseren…" (`browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label`); "Herstellen…" (`browser/browser/backupSettings.ftl :: restore-from-backup-restoring-button`) |
| 7 | **A failure is "Kan … niet …"**, or "… kon niet worden …" with the thing as subject, or active with Sval as subject where the English has "{ -brand-short-name } couldn't …". | "Kan talen niet laden." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`); "{ $addonName } kon niet worden geïnstalleerd, omdat …" (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`); "{ -brand-short-name } heeft voorkomen dat deze website …" (`browser/browser/addonNotifications.ftl :: addon-install-error-not-signed`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "Zoeken op pagina…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`); "Bladwijzer bewerken…" (`browser/browser/places.ftl :: places-edit-bookmark.label`) |
| 9 | **Quotation marks are ‘…’** (U+2018, U+2019) wherever the English has “…” or "…". The apostrophe is ’ (U+2019): "thema’s", "menu’s", "foto’s". | "Selecteer ‘Als standaard instellen’ voor { -brand-short-name } in Instellingen." (`browser/browser/defaultBrowserNotification.ftl :: default-browser-guidance-notification-v2-body`); "Deze toets wordt al door ‘{ $conflict }’ gebruikt." (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-body`); "Extensies en thema’s" (`browser/browser/appmenu.ftl :: appmenuitem-extensions-and-themes.label`) |
| 10 | **Keys keep the names on a Dutch keyboard:** Ctrl, Shift, Alt, Enter, Esc, Del, Ins, Backspace, Tab, Home, End, joined with "+". Written out: "spatiebalk", "pijltoetsen", "Pijl omhoog", "Pagina omhoog". macOS symbols (⌘ ⌥ ⌃ ⇧) stay as they are. Most shortcuts reach Sval's messages as a variable, already spelled. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_UP`, `VK_PAGE_UP` |
| 11 | **Compound nouns are one word.** A compound with a variable, a brand term, a kept English name or an abbreviation takes a hyphen. Never leave two nouns side by side with a space. | One word: "Standaardzoekmachine" (`browser/browser/browser.ftl :: urlbar-searchmode-default2.title`), "Tabbladgroepen" (`browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`), "websitegegevens", "bladwijzerwerkbalk". Hyphen: "{ $engine }-suggesties" (`browser/browser/browser.ftl :: urlbar-group-search-suggestions.label`), "{ $scheme }-koppelingen" (`toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`), "Firefox-startpagina" (`toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name`), "Alleen-HTTPS-modus" |
| 12 | **On and off are "inschakelen/uitschakelen" for the action and "ingeschakeld/uitgeschakeld" for the state.** A bare switch value is "Aan"/"Uit". | "Inschakelen" (`browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync-new`); "Synchronisatie is uitgeschakeld" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Uit" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`); "Aan" (`toolkit/toolkit/about/aboutAddons.ftl :: detail-update-automatic.label`) |
| 13 | **No "alstublieft"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 14 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Instellingen › Synchronisatie en apparaten". A path through another product's menus uses the labels that product shows in Dutch. | Sval |
| 15 | **No person nouns that need a gender.** Write "u", "iedereen die …", "anderen". | "Iedereen die dit apparaat gebruikt, kan downloads zien, …" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`); "Anderen kunnen zien wanneer u naar een nieuw tabblad wisselt." (`browser/browser/browser.ftl :: sharing-warning-screen`) |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "het/deze/die" standing in for a device, folder, Workspace
or site; one main idea per sentence; no slogans; no dash asides; say what
happens and stop. Dutch has no contractions, so keep the light tone with
short active sentences, "u kunt" over "het is mogelijk", and everyday
words: "gebruiken" over "benutten", "tonen" over "weergeven" in labels.

## 2. Firefox terms

Use these for the general browser concepts. "de"/"het" is the article.

| English | Dutch | Article, plural | Note | Citation |
|---|---|---|---|---|
| tab | tabblad | het, tabbladen | "Nieuw tabblad", "Tabblad sluiten". Never "tab", which is the key. | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | venster | het, vensters | | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | privévenster | het | "Nieuw privévenster", "in privévensters". Private Browsing is "Privénavigatie". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | bladwijzer | de, bladwijzers | For another browser's bookmarks and a bookmarks file. Sval's own are Favorieten (section 4). "bladwijzerbestand", "Bladwijzerwerkbalk", "Bladwijzermenu", "Andere bladwijzers". | `browser/browser/places.ftl :: places-manage-bookmarks.label` |
| history | geschiedenis | de | "Recente geschiedenis wissen…". Browsing history is "navigatiegeschiedenis". | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label`; `browser/browser/migrationWizard.ftl :: migration-history-option-label` |
| browsing data | navigatiegegevens | | "Navigatiegegevens wissen" | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | download | de, downloads | Verb "downloaden" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | extensie | de, extensies | | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| add-on | add-on | de, add-ons | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons2.label` |
| theme | thema | het, thema’s | Light is "Licht", dark is "Donker" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie, site data | cookie, websitegegevens | de, cookies | "Cookies en websitegegevens" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | buffer | de | | `browser/browser/sanitize.ftl :: item-cache.label` |
| saved form info | opgeslagen formuliergegevens | | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker, fingerprinter | tracker, fingerprinter | de, trackers | The technique stays "fingerprinting". A key's or certificate's fingerprint is "vingerafdruk". | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | advertentie | de, advertenties | | "advertenties en trackers" in `browser/browser/aboutPrivateBrowsing.ftl :: about-private-browsing-focus-promo-text-c` |
| permission | toestemming | de, toestemmingen | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | camera, microfoon, locatie, notificaties | | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-location2.label`, `permissions-notification2.label` |
| autoplay | automatisch afspelen | | | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | pop-up, pop-upvenster | de, pop-ups | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| address bar, address | adresbalk, adres | de; het, adressen | "Voer adres in". Never "URL" where the English says address. | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label`; `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | zoekmachine | de, zoekmachines | "Standaardzoekmachine"; "Zoeken", "Zoeken op het web", "Zoeken met { $name }" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title`, `urlbar-placeholder-search-mode-web-2.placeholder` |
| search suggestions | zoeksuggesties | | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| password | wachtwoord | het, wachtwoorden | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | wachtwoordbeheerder | de | Also for the outside app Sval hands passwords to | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled2` |
| sign in, sign out | aanmelden, afmelden | | "U bent niet aangemeld" | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| passkey | wachtwoordsleutel | de, wachtwoordsleutels | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | beveiligingssleutel | de | The code is "pincode" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt` |
| sync | synchronisatie; synchroniseren | de | "Nu synchroniseren", "Synchroniseren…" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | apparaat | het, apparaten | "op dit apparaat", "uw andere apparaten" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | instellingen | | One setting is "instelling" (de). "Website-instellingen". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label`; `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | website | de, websites | Both English words. Never "site" alone. | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label` |
| page, home page | pagina, startpagina | de, pagina’s | Sval Home is "{ -brand-short-name }-startpagina" | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label`; `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | koppeling | de, koppelingen | "Koppeling kopiëren". Never "link". | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | vastmaken, losmaken | | "Tabblad vastmaken", "Tabblad losmaken" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | sneltoets | de, sneltoetsen | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar, sidebar, menu | werkbalk, zijbalk, menu | de, de, het | "Zijbalk" is the sidebar beside the page, never the Workspace panel. "contextmenu". | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label`; `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | Picture-in-picture | | | `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | Lezerweergave | de | "Lezerweergave openen", "Lezerweergave sluiten" | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | volledig scherm | het | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | schermafbeelding | de | "Schermafbeelding maken" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | zoom; Inzoomen, Uitzoomen, Werkelijke grootte, Standaardzoom | | | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`, `menu-view-full-zoom-actual-size.label` |
| reload, print, translate | Vernieuwen, Afdrukken, Vertalen | | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label`; `browser/browser/browser.ftl :: navbar-print.label`, `quickactions-translate` |
| clipboard | klembord | het | | `browser/browser/browser.ftl :: qrcode-copy-success.message` |
| folder, separator | map, scheidingsteken | de, mappen; het | "Nieuwe map", "In map tonen" | `browser/browser/places.ftl :: places-show-in-folder.label`, `places-add-separator.label` |
| tab group | tabbladgroep | de, tabbladgroepen | Sval's "group" alone is "groep". "Naamloze groep". | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`; `browser/browser/tabbrowser.ftl :: tab-group-name-default` |
| split view | gesplitste weergave (Mozilla's) | | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view-2.label` |
| inactive tabs | inactieve tabbladen | | "inactief" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | onlangs gesloten tabbladen | | "Laatst gesloten tabblad opnieuw openen" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Tabblad dempen, Tabblad dempen opheffen | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label`, `tabbrowser-context-unmute-tab.label` |
| play, pause, resume | Afspelen, Pauzeren, Hervatten | | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | standaardbrowser | de | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | certificaat | het, certificaten | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode, DNS over HTTPS | Alleen-HTTPS-modus, DNS over HTTPS | | Secure DNS is "Veilige DNS" | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label`, `preferences-doh-status-item-off.message`, `preferences-doh-radio-default.description` |
| deceptive site, malware | misleidende website, malware | | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label`; `browser/browser/downloads.ftl :: downloads-blocked-malware` |
| hardware acceleration | hardwareversnelling | de | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | automatisch scrollen, vloeiend scrollen | | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary, font, language | spelling, woordenboek, lettertype, taal | | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-dictionary` |
| developer tools, Web Console, page source, Inspect | ontwikkelaarshulpmiddelen, Webconsole, paginabron, Inspecteren | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole`; `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label` |
| Troubleshoot Mode, troubleshooting information | Probleemoplossingsmodus, probleemoplossingsinformatie | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update, profile, feedback | update, profiel, feedback | de; het; de | "Controleren op updates", "Feedback verzenden" | `browser/browser/aboutDialog.ftl :: aboutdialog-submit-feedback` |
| your organization | uw organisatie | | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | AI | | "AI-app", "AI-agent" | `browser/browser/genai.ftl :: genai-settings-chat-copilot-links` |
| quit, restart | { -brand-short-name } afsluiten, Herstarten | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label2` |
| Forget About This Site… | Deze website vergeten… | | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage (of an extension) | Schrijver, Versie, Laatst bijgewerkt, Startpagina | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | Uitvoeren in privévensters | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | markering (verb markeren), opmerking | de, de | | `browser/browser/featureCallout.ftl :: callout-pdfjs-edit-body-a` |
| backup | reservekopie | de | "Reservekopie maken…" | `browser/browser/places.ftl :: places-cmd-backup.label` |

Mozilla's Dutch keeps a branded feature's English name ("Firefox View") and
translates a descriptive one, joined to the brand with a hyphen
("Firefox-startpagina"). Section 3 follows that pattern.

## 3. Sval's own terms

A kept English name keeps its English capital, takes "de" unless noted,
and the plural "-s". A compound with a kept name takes a hyphen.

| English | Dutch | Article, plural | How it is used | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | de, Workspaces | "deze Workspace", "in elke Workspace", "Naamloze Workspace", "Workspace-naam" | The product's central name. "Werkruimte" says "work" about a Workspace named Home. |
| Workspace panel | **Workspace-paneel** | het | "het Workspace-paneel verbergen", "de rand van het Workspace-paneel" | "Zijbalk" is the sidebar beside the page. |
| Workspace switcher | Workspace-wisselaar | de | | |
| strip (Workspace strip) | strook | de | "als strook tonen". A list row is "rij". | |
| Peek | Peek | de, Peeks | "openen in een Peek", "Nieuw Peek-venster", "Privé-Peek" | Brand-like name. "Voorbeeld" is taken by previews. |
| Quick Peek | Quick Peek | de, Quick Peeks | "Koppeling openen in Quick Peek". Never shortened to "Peek", never a verb. | Same. |
| Launcher | Launcher | de | "de Launcher openen", "in de Launcher" | Names the feature in the docs. |
| Sval Commands | { -brand-short-name }-opdrachten | | "opdracht" (de) for a command | Mozilla's "Opdrachten" (`browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands`). |
| Markup | **Markup** | de, no plural | "Markup starten", "Markup afsluiten", "Markup-zijbalk" | Feature name. |
| Markup Note, note | Markup-notitie; notitie | de, notities | | |
| to-do, comment, highlight | taak, opmerking, markering | de; taken, opmerkingen, markeringen | "Voltooide taken", "Markeren als voltooid", "Heropenen" | Native words that stay short. |
| Text, Element, Page (Markup tools) | Tekst, Element, Pagina | | | |
| Colorshift | Colorshift | de, Colorshifts | Spelled as the English file spells it. "Deze website heeft een Colorshift". | Coined name. |
| Split | **Split** | de, Splits | "Split maken…", "Toevoegen aan Split", "in de Split", "Split scheiden" for Separate. The verb "split" is "splitsen". | Short, and consistent with the other kept names. |
| Split View | Split-weergave | de | | Follows Split. |
| pane | deelvenster | het, deelvensters | "Deelvenster naar links verplaatsen", "Deelvensters omwisselen" | Mozilla's word for a pane in its tools. |
| pin (noun), Pins | pin, pins | de | "Pin hernoemen", "Naar pin { $number }", "Naamloze pin". Verbs from Mozilla: "vastmaken", "losmaken". "Pin to This Workspace" is "Vastmaken aan deze Workspace". The security key's code is "pincode". | Mozilla has the verbs and no noun. |
| pin folder | pinmap | de, pinmappen | "Nieuwe pinmap…" | |
| saved page (of a pin) | opgeslagen pagina | de | "Terug naar opgeslagen pagina" | |
| Favorites, favorite | **Favorieten, favoriet** | de, favorieten | "Toevoegen aan Favorieten", "Verwijderen uit Favorieten", "Favorieten beheren…". Capital where the English has one. Section 4. | Mirrors the English choice. Mozilla uses "Favorieten" for another browser's (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | Favorietenmenu | het | | As "Bladwijzermenu". |
| Crosslink Sync | Crosslink Sync | no article | "Crosslink Sync inschakelen", "met Crosslink Sync" | Brand name. |
| sync (Sval's) | synchronisatie; synchroniseren | de | "Synchronisatie en apparaten", "Synchroniseren…", "Nu synchroniseren", "Synchronisatie stoppen". Status: "{ $count } minuten geleden gesynchroniseerd". | Mozilla's words. |
| sync folder, shared folder | **synchronisatiemap** | de | "de map die uw apparaten delen" for "the folder your devices share" | Mozilla's Dutch has no short "sync" noun. |
| sync key | synchronisatiesleutel | de | | |
| backup key | reservesleutel | de | "Reservesleutel invoeren" | Follows Mozilla's "reservekopie". "Herstelsleutel" is Mozilla's account recovery key. |
| backup (of the Workspaces) | reservekopie | de, reservekopieën | "Herstellen uit reservekopie…" | Mozilla's word. |
| code (Add a device) | code | de, codes | "Code invoeren…", "eenmalige code" | |
| fingerprint (of the sync key) | vingerafdruk | de | | Mozilla's word for a certificate's. |
| Isolated Workspace | geïsoleerde Workspace | de | Lowercase adjective inside a sentence. The tag "Isolated" is "Geïsoleerd". "Isolate Tab…" is "Tabblad isoleren…", "Stop isolating" is "Isoleren stoppen". | |
| shared (Workspace), shared cookie jar | gedeelde Workspace; gedeelde cookieopslag | de | | |
| sign-ins | aanmeldingen | de, singular aanmelding | "eigen aanmeldingen". "Signed out" is "Afgemeld". | |
| agent | **agent** | de, agents | First mention in a section: "AI-agent". "Agent ‘{ $agent }’ wil …". | The word the AI apps use in Dutch. |
| agent Workspace | agent-Workspace | de | | |
| agent access | agenttoegang | de | | |
| pair, unpair, paired | koppelen, ontkoppelen, gekoppeld | | "Gekoppelde agents". The noun "koppeling" is a link, so pairing as a noun is "het koppelen". | The usual Dutch for pairing devices. |
| take control, give back, hand over | besturing overnemen, teruggeven, overdragen | | "{ $agent } bestuurt deze Workspace" | |
| site tools | websitetools | de | "tools van { $site }" | "Hulpmiddelen" is Mozilla's developer tools. |
| rule, site rule | regel, websiteregel | de, regels | | |
| Open pages, Make changes | Pagina’s openen, Wijzigingen aanbrengen | | | |
| tailnet | tailnet | het | "in uw tailnet" | Tailscale's own word. |
| Battery Saver | **Batterijbesparing** | de | "Batterijbesparing inschakelen", "Batterijbesparing is ingeschakeld" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | archiveren; Gearchiveerde tabbladen; Nooit archiveren; "Archief" | het (archief) | | |
| idle (tab, Peek) | inactief | | | Mozilla's "Inactieve tabbladen". |
| sleep, awake (tab) | slaapstand; wakker | de | "In slaapstand zetten", "Wakker houden", "slapend tabblad" | Mozilla writes "slaapstand" for a computer. |
| Satellite Feed | **Satellite Feed** | de, Satellite Feeds | "Nieuwe Satellite Feed" | Kept as a feature name. |
| feed, post | feed, bericht | de; het, berichten | "feedadres" | |
| pull request, merge request, issue | unchanged | | | Service terms. |
| Snip | **Snip** as the tool's name, "wegknippen" as the verb | no article | "Klik op wat u wilt wegknippen", "Weggeknipt." | "Knippen" is Cut. |
| Remove from this site | Verwijderen van deze website | | | |
| element, removed elements | element, Verwijderde elementen | het, elementen | "verwijderregels" for removal rules | |
| Identify as Chrome | Voordoen als Chrome | | | |
| Copy Clean Address, clean address | Opgeschoond adres kopiëren, opgeschoond adres | het | | |
| tracking parameters | trackingparameters | | | |
| Sval Card, card | { -brand-short-name }-kaart | de | | Hyphen as in "Firefox-startpagina". |
| Zero-G | Zero-G | no article | "Zero-G inschakelen" | Brand name. |
| Link Docking, dock | Link Docking; "naar een Workspace sturen" as the verb | no article | "Voeg een regel toe om de koppelingen van een website uit andere apps naar een Workspace te sturen" | Kept name, plain verb. |
| Home (Sval Home) | { -brand-short-name }-startpagina | de | | Mozilla's "Firefox-startpagina". |
| protections | bescherming | de, mass noun | "Bescherming voor deze website", "Alle bescherming ingeschakeld" | Mozilla: "Sterkere bescherming" (`browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`). |
| blocking; No, Balanced, Strict Blocking; Custom | blokkering; Geen blokkering, Gebalanceerde blokkering, Strenge blokkering; Aangepast | de | "blokkeringsniveau" | "Streng" and "Aangepast" are Mozilla's (`preferences-etp-level-strict.label`, `preferences-contrast-control-custom.label`). |
| filter list, My filters | filterlijst, Mijn filters | de, filterlijsten | | |
| trusted scriptlets | vertrouwde scriptlets | | | |
| allowed domains | Toegestane domeinen | | | |
| fingerprinting exception | fingerprinting-uitzondering | de, -en | | |
| notices | meldingen | de | | Mozilla's "notificaties" are a site's notifications. |
| prompt | vraag | de | | |
| choices (for a site) | keuzes | | | |
| Drafts | Concepten | | | |
| share (SMB) | share | de | | The word network tools show. |
| keyring, Keychain, Credential Manager | sleutelbos (GNOME), Sleutelhanger (macOS), Referentiebeheer (Windows) | | | The names each system shows in Dutch. |
| release candidate | release candidate | de | | |
| Privacy Pass, Session Link | unchanged | | | Kagi's names. |

## 4. Favorites and Mozilla's "bladwijzers"

- Sval's English calls its own bookmarks Favorites, and the Dutch calls
  them **Favorieten**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **bladwijzer**:
  "Bladwijzers naar Favorieten", "Bladwijzerbestand importeren…".
- The places Firefox built and Sval left alone still say "Bladwijzers" in
  Dutch, as they say "Bookmarks" in English. Favorieten and bladwijzers are
  the same objects there. Don't explain this in the UI.
- A bookmarklet is "bookmarklet" (de).

## 5. Recurring phrases

| English | Dutch | Citation |
|---|---|---|
| on this device / this device | op dit apparaat / dit apparaat | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices / another device | uw andere apparaten / een ander apparaat | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`, `appmenu-remote-tabs-connectdevice.label` |
| every device / all your devices | elk apparaat / al uw apparaten | Sval |
| Learn more / More information | Meer info | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more2` |
| Try again | Opnieuw proberen | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "… en probeer het opnieuw." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Niet nu | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Toestaan / Niet toestaan / Nooit toestaan | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always deny | Weigeren / Altijd weigeren | Sval |
| Always allow / Allow Once / Allow for this visit | Altijd toestaan / Eenmalig toestaan / Toestaan voor dit bezoek | "Altijd toestaan dat …" in `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`; Sval |
| Block / Allowed / Blocked | Blokkeren / Toegestaan / Geblokkeerd | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Vragen / Altijd vragen / Eerst vragen | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember (an answer) | onthouden | `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save | Annuleren / OK / Gereed / Opslaan | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`, `bookmark-panel-save-button2.label`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Close / Dismiss | Sluiten | `browser/browser/browser.ftl :: reader-view-close-button.aria-label` |
| Remove / Delete | Verwijderen | `toolkit/toolkit/about/aboutAddons.ftl :: remove-addon-button`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | Wissen | `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Forget | Vergeten | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Rename / Change… / Choose… | Toevoegen / Bewerken / Hernoemen / Wijzigen… / Kiezen… | `browser/browser/addonNotifications.ftl :: addon-install-accept-button.label`; `browser/browser/profiles.ftl :: profiles-rename`; `browser/browser/customkeys.ftl :: customkeys-change`; `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open in New Tab / New Window / Private Window / Open All | Openen / Openen in nieuw tabblad / Openen in nieuw venster / Openen in nieuw privévenster / Alle openen | `browser/browser/places.ftl :: places-open.label`, `places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window2.label`, `places-open-all-in-tabs.label` |
| Back / Continue / Next / Skip | Terug / Doorgaan / Volgende / Overslaan | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/migrationWizard.ftl :: migration-continue-button-label`, `migration-manual-password-import-skip-button` |
| Undo / Redo | Ongedaan maken / Opnieuw uitvoeren | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "Dit kan niet ongedaan worden gemaakt." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning2` |
| Cut / Copy / Paste / Copied | Knippen / Kopiëren / Plakken / Gekopieerd | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label`; `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Select All / Deselect all | Alles selecteren / Alles deselecteren | `toolkit/toolkit/global/textActions.ftl :: text-action-select-all.label` |
| Show / Hide | Tonen / Verbergen | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Search | Zoeken | `browser/browser/browser.ftl :: navbar-search.title` |
| Turn on / Turn off | Inschakelen / Uitschakelen | rule 12 |
| Default / Custom / Always / Never / None / Yes / No | Standaard / Aangepast / Altijd / Nooit / Geen / Ja / Nee | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label`, `preferences-contrast-control-custom.label` |
| Reset | Terugzetten (to defaults); Herstellen | "naar de standaardwaarden terugzetten" in `browser/browser/customkeys.ftl :: customkeys-reset-all` |
| Restore / Restart | Herstellen / Herstarten | `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label2` |
| Import / Export… / Send | Importeren / Exporteren… / Verzenden | `browser/browser/migrationWizard.ftl :: migration-import-button-label` |
| Loading… / Syncing… | Laden… / Synchroniseren… | rule 6 |
| Show in Folder / New Folder | In map tonen / Nieuwe map | `browser/browser/places.ftl :: places-show-in-folder.label` |
| this site / every site / all sites | deze website / elke website / alle websites | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-forget-about-this-site` |
| for { $site } / on { $site } | voor { $site } / op { $site } | "Altijd toestaan op { $domain }" |
| this page / in private windows | deze pagina / in privévensters | `browser/browser/browser.ftl :: navbar-print.tooltiptext` |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } kon … niet …" | rule 7 |
| Check your internet connection | Controleer uw internetverbinding | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Er is iets misgegaan. | `browser/browser/genai.ftl :: link-preview-generation-error-unexpected` |
| Untitled … | Naamloos/Naamloze … | `browser/browser/tabbrowser.ftl :: tab-group-name-default` |
| { $count } minutes ago | { $count } minuten geleden | `browser/browser/newtab/newtab.ftl` |
| Today / Yesterday | Vandaag / Gisteren | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | en nog { $count } | Sval |
| Welcome to { -brand-short-name } | Welkom bij { -brand-short-name } | `browser/browser/newtab/onboarding.ftl :: onboarding-welcome-header` |
| Send Feedback… / Send Report… | Feedback verzenden… / Rapport verzenden… | `browser/browser/aboutDialog.ftl :: aboutdialog-submit-feedback` |

**The kind of device.** Write "dit apparaat", "een ander apparaat", "uw
andere apparaten". Never write "computer", "telefoon" or "tablet". A
platform's name stays only where the English names something of the
platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for Dutch

### What stays exactly as it is

Message ids, attribute names, variables `{ $name }`, selector keys
(`[one]`, `*[other]`, `[macos]`, `[allow]`…), term and message references,
`PLATFORM()`, literals such as `{ " " }`, markup such as `<kbd>`, the
separators " · " and "›", symbols, every product, company and service
name, and technical tokens (MCP, JSON, RSS, `about:config`, file names,
hosts, example addresses, filter syntax, pref names).

### What is translated though it looks fixed

- **Access keys**: a letter that occurs in the Dutch label, unique within
  its menu, as Mozilla's Dutch does.
- **Search keywords** (`…-keywords`, `…-synonyms`): matched, never shown.
  Write the Dutch words a user would type, in lowercase, and keep the
  English ones a Dutch user also types ("pdf", "url", "tab", "dark mode",
  "incognito"). Include the kept feature name and its Dutch near-synonyms:
  "workspace, werkruimte", "favorieten, bladwijzers".
- **Sample content** in first run's pictures: localised freely, as the
  comments say.
- **Key names** written into a message: "Space" is "spatiebalk", "Esc"
  stays, "Arrow keys" is "pijltoetsen".

### Plurals

Dutch has two plural categories, `one` and `other`. Zero takes `other`.

    some-tab-count =
        { $count ->
            [one] { $count } tabblad
           *[other] { $count } tabbladen
        }

Keep every numeric key the English has. Dutch keeps the singular after a
few measure words ("3 jaar", "2 uur") but not after "minuten", "dagen",
"weken", "maanden". Participles and adjectives don't change with number in
predicate position: "{ $count } tabbladen gesloten".

### Gender, articles and inserted variables

A variable's text has an unknown article ("de" or "het") and can't be
inflected. Build the sentence so the variable needs neither.

- **Put a generic noun in front**: "de Workspace ‘{ $name }’ verwijderen?",
  "de groep ‘{ $name }’", "de extensie { $name }", "de agent ‘{ $agent }’".
  A user's name for a Workspace, group, pin or folder goes in ‘…’ wherever
  the English quotes it.
- **A site, a host or an app name stands without an article**: "op
  { $site }", "voor { $site }", "{ $site } wil een video afspelen."
- **No possessive "-s" on a variable.** "{ $site }'s tools" is "tools van
  { $site }", "{ $agent }'s Workspace" is "Workspace van { $agent }".
- **No compound from a variable** unless a hyphen makes it readable:
  "{ $scheme }-koppelingen" is Mozilla's own pattern.
- **Pronouns that would need the variable's gender are replaced by the
  noun.**
- **Sentence fragments joined in code**: translate each fragment so it fits
  its frame. "The agent can { $can }." is "De agent mag { $can }." with
  each fragment an infinitive phrase, verb last: "pagina’s van de website
  openen". A `-first` and `-later` pair differs by the capital alone.
- **Word order in subordinate clauses** puts the verb last, so a variable
  in mid-sentence is fine, but a fragment meant to end a main clause can't
  be reused inside "omdat …" or "dat …".

### The brand

`{ -brand-short-name }` is "Sval". No article, no ending. Possession is
"van { -brand-short-name }". Compounds take a hyphen:
"{ -brand-short-name }-kaart", "{ -brand-short-name }-startpagina". "About
{ -brand-short-name }" is "Over { -brand-short-name }"
(`browser/browser/appmenu.ftl :: appmenu-about.label`). `l10n/nl/brand.ftl`
repeats the English values unchanged.

### Length

Dutch runs about a fifth longer than English. The Workspace panel's rows,
its footer's sync status, menu items and the address bar's buttons are
narrow. Prefer the shorter of two correct wordings there, drop the article
in labels ("Tabblad sluiten"), and never abbreviate a word to make it fit.
