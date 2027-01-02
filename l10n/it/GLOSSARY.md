# Italian glossary and style sheet

Rules and terms for translating Sval's UI into Italian (`it`). Italian Sval
shows Mozilla's Italian for every Firefox message Sval left alone, so Sval's
own Italian uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/it/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Italian keeps the short, direct sentences.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "tu"**, with "tuo/tua/tuoi/tue". Never "Lei" or "voi". Mozilla's browser and toolkit files hold "tuo/tua/tuoi/tue" about 750 times and "vostro" never. Mozilla's older strings use the impersonal infinitive ("Fare clic su Attiva e riprovare"): don't copy that form. | "Non hai effettuato l’accesso" (`browser/browser/preferences/preferences.ftl :: account-placeholder2.label`); "Verifica la connessione a Internet e riprova." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "bloccato dalla tua organizzazione" (`browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is the "tu" imperative**, verb first, usually with no article on the object. | "Chiudi scheda" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Apri in nuova scheda" (`browser/browser/places.ftl :: places-open-in-tab.label`); "Utilizza l’accelerazione hardware quando disponibile" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`); "Apri una nuova finestra anonima ({ $shortcut })" (`browser/browser/browser.ftl :: toolbar-button-new-private-window.tooltiptext`) |
| 3 | **An instruction in a sentence is the "tu" imperative too.** "Fai clic", "Scegli", "Premi". | "Fai clic con il tasto destro per rilasciare la scheda." (`browser/browser/browser.ftl :: confirmation-hint-pin-tab-description`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on proper names only. | "Nuova finestra anonima" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Riapri l’ultima scheda chiusa" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Cookie e dati dei siti web" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title is an infinitive with "?"**. No "davvero" or "sicuro" where the English has no "Are you sure". | "Consentire a { $host } di installare un componente aggiuntivo?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "Impostare { -brand-short-name } come browser predefinito?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`); "Rimuovere un’altra scorciatoia?" (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-title`) |
| 6 | **Something in progress is a noun with "in corso…"**, or the bare noun with "…" when short. | "Sincronizzazione in corso…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Caricamento in corso…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "Riavvio…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "Impossibile …" with an infinitive**, or active with Sval as subject where the English has "{ -brand-short-name } couldn't …": "{ -brand-short-name } non è riuscito a …". | "Impossibile installare { $addonName } in quanto …" (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`); "Si è verificato un errore. Riprova." (`browser/browser/backupSettings.ftl :: backup-error-retry`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Stampa…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Trova nella pagina…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 9 | **The apostrophe is "’"** (U+2019) and **quotation marks are “…”** (U+201C, U+201D), as in Mozilla's current strings. Never "«»". | "Questo tasto è già utilizzato da “{ $conflict }”." (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-body`); "L’installazione di software …" (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`) |
| 10 | **Keys on Windows and Linux take their Italian names:** Ctrl, Maiusc, Alt, Invio, Esc, Canc, Ins, Backspace, Tab, barra spaziatrice, Home, Fine, Pag. Su, Pag. Giù, Freccia su/giù/sinistra/destra, joined with "+". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_UP`; "Pausa (barra spaziatrice)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 11 | **Elision and articles follow the sound of the next word**, also before a kept English name: "lo Split", "uno Split", "gli Split", "il Workspace", "l’agente", "un’estensione". Kept English nouns are invariable in the plural: "i Workspace", "i Peek", "gli Split", "i pin". | "i cookie", "i link" throughout Mozilla's files |
| 12 | **No gender marks** (no "ə", "*", "o/a"). Prefer a wording with no person noun: "chiunque utilizzi …", "altre persone". | "Chiunque utilizzi questo dispositivo può vedere i download, …" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`) |
| 13 | **On and off are "Attiva/Disattiva"** for the action and "attivo/disattivato" or "è attivo/è disattivato" for the state. A bare switch value is "Attivo"/"Disattivato". | "Attiva sincronizzazione…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "La sincronizzazione è disattivata" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Disattivato" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 14 | **No "per favore"** unless the English says "please". No exclamation mark unless the English has one. | |
| 15 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Impostazioni › Sincronizzazione e dispositivi". A path through another product's menus uses the labels that product shows in Italian. | Sval |
| 16 | **"e" becomes "ed" and "a" becomes "ad" only before the same vowel.** | |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid a pronoun standing in for a device, folder, Workspace or
site; one main idea per sentence; no slogans; no em-dash asides; say what
happens and stop. Prefer everyday words: "usa" over "utilizza" in running
text, "puoi" over "è possibile".

## 2. Firefox terms

Gender: m, f. Foreign nouns are invariable in the plural.

| English | Italian | Gender | Note | Citation |
|---|---|---|---|---|
| tab | scheda | f, pl. schede | "Nuova scheda", "Chiudi scheda", "Schede aperte" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | finestra | f | "Nuova finestra" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | finestra anonima | f | "Nuova finestra anonima", "in finestre anonime". Private Browsing is "Navigazione anonima". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | segnalibro | m, pl. segnalibri | For another browser's bookmarks and a bookmarks file. Sval's own are Preferiti (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Barra dei segnalibri, Menu segnalibri, Altri segnalibri | | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle` |
| history | cronologia | f | "Cancella la cronologia recente…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing and download history | Cronologia di navigazione e download | | | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | dati di navigazione | m pl. | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | download | m | Verb "scaricare" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | estensione | f | "Gestisci estensione", "Rimuovi estensione" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| add-on | componente aggiuntivo | m | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | tema | m, pl. temi | Light "Chiaro", dark "Scuro", "tema di sistema" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | cookie | m | "Cookie e dati dei siti web" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | dati dei siti web; "dati del sito" for one site | m pl. | | same |
| cache | cache | f | "File e pagine memorizzati nella cache" | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | Informazioni salvate nei moduli | | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | elemento tracciante | m, pl. elementi traccianti | Tracking protection is "protezione antitracciamento". | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`, `preferences-etp-status-header.label` |
| fingerprinter, fingerprinting | fingerprinter (m), fingerprinting (m) | | "protezione dal fingerprinting". A key's or certificate's fingerprint is "impronta digitale". | `browser/browser/protections.ftl :: fingerprinter-tab-title` |
| ad | pubblicità | f, invariable | "{ $ads } pubblicità bloccate" | `browser/browser/protections.ftl :: tracker-tab-description` |
| permission | permesso | m, pl. permessi | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | fotocamera, microfono, posizione, notifiche | | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` |
| autoplay | riproduzione automatica | f | "Video e audio" for Sval's "Video and audio" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | finestra pop-up | f | | `browser/browser/browser.ftl :: popups-infobar-dont-show-message2.label` |
| virtual reality | realtà virtuale | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| address bar | barra degli indirizzi | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | indirizzo | m | Never "URL" where the English says address. "Inserisci un indirizzo" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | motore di ricerca | m | "Motore di ricerca predefinito" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search | Cerca; "ricerca" as noun | | "Suggerimenti di ricerca" | `browser/browser/browser.ftl :: navbar-search.title` |
| keyword | parola chiave | f | | `browser/browser/search.ftl :: add-engine-keyword-exists` |
| password | password | f, invariable | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | gestore di password | m | For the outside app (1Password, Bitwarden). | Sval |
| logins (saved) | credenziali | f pl. | Not for Sval's "sign-ins" (section 3) | `browser/browser/browser.ftl :: quickactions-cmd-logins` |
| sign in, sign out | accedi, disconnetti; "effettuare l’accesso", "uscire" | | "Non hai effettuato l’accesso" | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| username | nome utente | m | | `browser/browser/aboutLogins.ftl :: login-list-item-subtitle-missing-username` |
| passkey | passkey | f, invariable | "una passkey" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | chiave di sicurezza | f | The code is "il PIN". | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt`, `webauthn-pin-not-set-prompt` |
| sync | sincronizzazione; sincronizzare | f | "Sincronizza adesso", "Sincronizzazione in corso…" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | dispositivo | m | "su questo dispositivo", "Gestisci dispositivi…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | impostazioni | f pl. | One is "impostazione". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | sito; "sito web" where Mozilla's label has it | m, pl. siti | | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label` |
| page | pagina | f | "Pagina vuota" | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | pagina iniziale | f | | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | link | m, invariable | "Copia link", "Apri link in …" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | appunta, rilascia | | "Appunta scheda", "Rilascia scheda" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | scorciatoia da tastiera; "scorciatoia" | f | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | barra degli strumenti | f | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | barra laterale | f | For the sidebar beside the page. Not the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | menu, menu contestuale | m | | |
| Picture-in-Picture | Picture-in-Picture | | "Guarda in Picture-in-Picture" | `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | Modalità lettura | f | "Attiva Modalità lettura", "Chiudi Modalità lettura" | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | schermo intero | m | "Esci da schermo intero" | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | schermata | f | "Cattura schermata" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | zoom; ingrandimento | m | "Aumenta zoom", "Riduci zoom", "Dimensioni effettive", "Ingrandimento predefinito" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`; `browser/browser/preferences/preferences.ftl :: preferences-default-zoom-label.label` |
| reload | Ricarica | | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | Stampa | | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | Traduci | | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | appunti | m pl. | "copiato negli appunti" | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label` |
| folder | cartella | f | "Nuova cartella", "Mostra nella cartella" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | separatore | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | gruppo di schede | m | Sval's "group" alone is "gruppo" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view (Mozilla's) | schermo diviso | m | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| inactive tabs | schede inattive | | "inattivo" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Schede chiuse di recente | | "Riapri l’ultima scheda chiusa" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Disattiva audio nella scheda, Attiva audio nella scheda | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause | Riproduci, Pausa | | A download resumes with "Riprendi" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | browser predefinito | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | certificato | m | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode | Modalità solo HTTPS | f | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS su HTTPS | | Secure DNS is "DNS sicuro" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`, `preferences-doh-radio-default.description` |
| deceptive site, malware | sito ingannevole, malware | | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| Global Privacy Control, Do Not Track | unchanged | | | |
| hardware acceleration | accelerazione hardware | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | scorrimento automatico, scorrimento fluido | m | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label` |
| spelling, dictionary | ortografia (controllo ortografico), dizionario | | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| font | carattere | m, pl. caratteri | | `browser/browser/preferences/fonts.ftl` |
| developer tools, Web Console | strumenti di sviluppo, Console web | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | sorgente pagina, Analizza | | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode, troubleshooting information | Modalità risoluzione problemi, Informazioni per la risoluzione dei problemi | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | aggiornamento | m | "Controlla aggiornamenti" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | profilo | m | | |
| feedback | feedback | m | | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | la tua organizzazione | f | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | IA | f | "app di IA", "assistente IA", "agente IA" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| Help, About | Aiuto, Informazioni su { -brand-short-name } | | | `browser/browser/menubar.ftl :: menu-help.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | Chiudi { -brand-short-name }, Riavvia { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| Forget About This Site… | Dimentica questo sito… | | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | Autore, Versione, Ultimo aggiornamento, Sito web | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label` |
| run in private windows | Funzionamento in finestre anonime | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment | evidenziazione (verb evidenzia), commento | f, m | | `toolkit/toolkit/pdfviewer/viewer.ftl` |

Mozilla's Italian keeps its branded feature names in English (Firefox View,
Firefox Home, Firefox Suggest, Picture-in-Picture) and translates the
descriptive ones (Modalità lettura, schede contenitore, schermo diviso).
Sval's names follow the same pattern.

## 3. Sval's own terms

A kept name is capitalised as the English has it and never takes a plural
ending. Its article follows its sound.

| English | Italian | Gender | How it is used | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | m | "questo Workspace", "nel Workspace", "in tutti i Workspace", "Workspace senza nome" | The product's central name. "Area di lavoro" is long and says "work". |
| Workspace panel | **pannello del Workspace** | m | "nascondi il pannello del Workspace", "il bordo del pannello del Workspace". "Panel" alone as a place is the same. | "Barra laterale" is the sidebar beside the page. |
| Workspace switcher | selettore dei Workspace | m | "il selettore" on second mention | |
| strip (Workspace strip) | striscia | f | "mostra come striscia" | A list row is "riga". |
| Peek | Peek | m | "in un Peek", "Nuova finestra Peek", "Peek anonimo" | Brand-like. "Anteprima" is taken by tab and print previews. |
| Quick Peek | Quick Peek | m | "Apri link in Quick Peek", "in un Quick Peek". Never shortened, never a verb. | Same. |
| Launcher | Launcher | m | "apri il Launcher", "nel Launcher" | |
| Sval Commands | Comandi di { -brand-short-name } | m pl. | "comando" | |
| Markup | **Markup** | m | "Crea Markup", "Esci da Markup", "barra laterale di Markup" | Feature name. |
| Markup Note, note | nota di Markup; nota | f | "{ $count } note di Markup" | |
| to-do, comment, highlight | attività, commento, evidenziazione | f, m, f | "Attività completate", "Segna come completata", "Riapri" | "Attività" is what Italian to-do apps show. |
| Text, Element, Page (Markup tools) | Testo, Elemento, Pagina | | | |
| Colorshift | Colorshift | m | "Questo sito ha un Colorshift". The verb is "Applica Colorshift a questo sito". | Coined name. |
| Split | **Split** | m | "lo Split", "uno Split", "gli Split", "Crea Split…", "Aggiungi allo Split". The verb "split" is "dividere"; Separate is "Separa". | Short and kept like the other names. Mozilla's own feature is "schermo diviso". |
| Split View | Split | | "Split: { $titles }" | |
| pane | riquadro | m | "Sposta riquadro a sinistra", "Scambia riquadri" | |
| pin (noun) | **pin** | m | lowercase, "un pin", "i pin", "Rinomina pin", "Pin senza nome". Verbs from Mozilla: "appunta", "rilascia". "Pin to This Workspace" is "Appunta a questo Workspace". | Mozilla has the verbs and no noun. The security key's code is "PIN" in capitals. |
| pin folder | cartella di pin | f | "Nuova cartella di pin…" | |
| saved page (of a pin) | pagina salvata | f | "Torna alla pagina salvata" | |
| Favorites, favorite | **Preferiti, preferito** | m | "Aggiungi ai Preferiti", "Rimuovi dai Preferiti", "Gestisci Preferiti…". Capital when it names the collection, lowercase for one item ("questo preferito"). See section 4. | Mozilla uses "Preferiti" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | menu Preferiti | m | | As Mozilla's "Menu segnalibri". |
| Crosslink Sync | Crosslink Sync | no article | "Attiva Crosslink Sync", "con Crosslink Sync" | Brand name. |
| sync folder, shared folder | **cartella di sincronizzazione**; "cartella condivisa" where the English says shared folder | f | | |
| sync key | chiave di sincronizzazione | f | | |
| backup key | chiave di backup | f | | Mozilla writes "backup". |
| backup (of the Workspaces) | backup | m | "Ripristina da backup…" | `browser/browser/backupSettings.ftl` |
| code (Add a device) | codice | m | "codice monouso" | |
| fingerprint (of the sync key) | impronta | f | | |
| Isolated Workspace | Workspace isolato | m | Tag "Isolato". "Isolate Tab…" is "Isola scheda…", "Stop isolating" is "Non isolare più". | |
| shared (Workspace), shared cookie jar | condiviso; archivio dei cookie condiviso | | | |
| sign-ins | accessi | m pl. | "accessi propri", "i tuoi accessi negli altri Workspace". "Signed out" is "Disconnesso". | "Credenziali" is Mozilla's word for saved logins. |
| agent | **agente** | m | "l’agente", "gli agenti", "agente IA" on first mention | |
| agent Workspace | Workspace dell’agente | m | | |
| agent access | accesso degli agenti | m | | |
| pair, unpair, paired | associa, dissocia, associato | | "Agenti associati" | Mozilla: "associare un dispositivo". |
| take control, give back, hand over | prendi il controllo, restituisci, passa | | "{ $agent } controlla questo Workspace" | |
| site tools | strumenti del sito | m pl. | "strumenti di { $site }" | |
| rule, site rule | regola, regola del sito | f | | |
| Open pages, Make changes | Aprire pagine, Apportare modifiche | | Infinitives, also as setting names: "Aprire pagine è su Consenti". The setting "Site tools" is "Strumenti dei siti". | |
| tailnet | tailnet | f | "nella tua tailnet" | Tailscale's own word. |
| Battery Saver | **Risparmio energetico** | m | "Attiva Risparmio energetico" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | archivia; schede archiviate; Non archiviare mai | | | |
| idle | inattivo | | | Mozilla's "Schede inattive". |
| sleep, awake (tab) | sospensione; "Sospendi scheda", "scheda sospesa", "Mantieni attiva" | | | |
| Satellite Feed | **Satellite Feed** | m | "un Satellite Feed", "i Satellite Feed", "Nuovo Satellite Feed" | Kept as a name. |
| feed, post | feed, post | m | "indirizzo del feed" | |
| pull request, merge request, issue | unchanged | f, f, f | | Service terms. |
| Snip | **Snip** as the tool's name, "ritagliare via" avoided: the verb is "tagliare" | | "Snip…", "Fai clic su ciò che vuoi tagliare" | |
| Remove from this site | Rimuovi da questo sito | | | |
| element, removed elements | elemento, elementi rimossi | m | "regole di rimozione" | |
| Identify as Chrome | Identifica come Chrome | | | |
| Copy Clean Address | Copia indirizzo pulito | | "indirizzo pulito" | |
| tracking parameters | parametri di tracciamento | m pl. | | |
| Sval Card, card | Card di { -brand-short-name }; card | f | | "Scheda" is a tab in Italian, so the English word stays. |
| Your devices, This device's name | I tuoi dispositivi, Nome di questo dispositivo | | | |
| Zero-G | Zero-G | no article | "Attiva Zero-G", "Esci da Zero-G" | Brand name. |
| Link Docking, dock | Link Docking; agganciare | m | | |
| Home (Sval Home) | { -brand-short-name } Home | f | | As Mozilla's "Firefox Home". |
| protections | protezioni | f pl. | "Protezioni per questo sito" | Mozilla's word. |
| blocking; No, Balanced, Strict Blocking; Custom | blocco; Nessun blocco, Blocco bilanciato, Blocco restrittivo; Personalizzato | m | "livello di blocco" | "Restrittiva", "Personalizzato" are Mozilla's. |
| filter list, My filters | elenco di filtri, I miei filtri | m | | |
| trusted scriptlets | scriptlet attendibili | m pl. | | |
| allowed domains | domini consentiti | m pl. | | |
| fingerprinting exception | eccezione al fingerprinting | f | | |
| notices | avvisi | m pl. | | |
| prompt | richiesta | f | | |
| choices (for a site) | scelte | f pl. | | |
| Drafts | Bozze | f pl. | | |
| share (SMB) | condivisione | f | | |
| keyring, Keychain, Credential Manager | portachiavi (macOS "Portachiavi", GNOME "portachiavi"), "Gestione credenziali" on Windows | | | The systems' own Italian names. |
| release candidate | release candidate | f | | |
| Privacy Pass, Session Link | unchanged | | | Kagi's names. |

## 4. Favorites and Mozilla's "segnalibri"

- Sval's English calls its own bookmarks Favorites, and the Italian calls
  them **Preferiti**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **segnalibri**:
  "Segnalibri nei Preferiti", "Importa file di segnalibri…".
- The places Firefox built and Sval left alone still say "segnalibri".
  Preferiti and segnalibri are the same objects there. Don't explain this in
  the UI.
- A bookmarklet is "bookmarklet" (m).

## 5. Recurring phrases

| English | Italian | Citation |
|---|---|---|
| on this device / this device | su questo dispositivo / questo dispositivo | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices / another device | gli altri tuoi dispositivi / un altro dispositivo | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-connectdevice.label` |
| Learn more / More information | Ulteriori informazioni | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Riprova | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint-button.label` |
| Not now | Non adesso | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Deny | Consenti / Non consentire / Nega | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`; Sval |
| Always allow / Always deny / Never Allow | Consenti sempre / Nega sempre / Non consentire mai | Sval |
| Allow Once / Allow for this visit | Consenti una volta / Consenti per questa visita | Sval |
| Block / Allowed / Blocked | Blocca / Consentito / Bloccato | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed` |
| Ask / Always ask / Ask first | Chiedi / Chiedi sempre / Chiedi prima | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Cancel / OK / Done / Save / Close | Annulla / OK / Fatto / Salva / Chiudi | `toolkit/chrome/global/dialog.properties`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | Ignora (an offer), Chiudi (a notice) | `browser/browser/ipProtection.ftl` |
| Remove / Delete / Clear / Forget | Rimuovi / Elimina / Cancella / Dimentica | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Add / Edit / Rename / Change… / Choose… | Aggiungi / Modifica / Rinomina / Cambia… / Scegli… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open in New Tab / New Window / Private Window | Apri / Apri in nuova scheda / Apri in nuova finestra / Apri in nuova finestra anonima | `browser/browser/places.ftl :: places-open-in-tab.label` |
| Open All | Apri tutti | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Forward / Continue / Next / Skip | Indietro / Avanti / Continua / Avanti / Salta | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Annulla / Ripeti | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "Questa operazione non può essere annullata." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | Taglia / Copia / Incolla / Copiato | `toolkit/toolkit/global/textActions.ftl` |
| Select All / Deselect all | Seleziona tutto / Deseleziona tutto | `toolkit/toolkit/global/textActions.ftl :: text-action-select-all.label` |
| Show / Hide | Mostra / Nascondi | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Sign In / Sign out | Accedi / Disconnetti | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label` |
| Turn on / Turn off | Attiva / Disattiva | `browser/browser/preferences/permissions.ftl :: permissions-button-off.label` |
| On / Off (a value) | Attivo / Disattivato | `toolkit/toolkit/about/aboutAddons.ftl :: detail-update-automatic.label` |
| Default / Custom / Always / Never / None | Predefinito / Personalizzato / Sempre / Mai / Nessuno (Nessuna) | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label` |
| Reset / Restore / Restart | Ripristina / Ripristina / Riavvia | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Import / Export… / Send | Importa / Esporta… / Invia | |
| Loading… / Syncing… | Caricamento in corso… / Sincronizzazione in corso… | rule 6 |
| Show in Folder / New Folder | Mostra nella cartella / Nuova cartella | `browser/browser/places.ftl :: places-show-in-folder.label` |
| this site / every site / all sites | questo sito / ogni sito / tutti i siti | |
| for { $site } / on { $site } | per { $site } / su { $site } | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-list` |
| in private windows | in finestre anonime | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } non è riuscito a …" | rule 7 |
| Check your internet connection | Verifica la connessione a Internet | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Si è verificato un errore. | `browser/browser/backupSettings.ftl :: backup-error-retry` |
| Untitled … | … senza nome (senza titolo for a page) | Sval |
| { $count } minutes ago | { $count } minuti fa | `browser/browser/newtab/newtab.ftl` |
| Today / Yesterday | Oggi / Ieri | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | e altri { $count } | Sval |
| Welcome to { -brand-short-name } | Ti diamo il benvenuto in { -brand-short-name } (no gendered "Benvenuto/a") | Sval |
| "{ $name } Workspace" (`peek-workspace-title`) | Workspace “{ $name }”. Messages that take it as `$workspace` are the one place a preposition fuses with a variable, because the value opens on "Workspace": "Apri nel { $workspace }", "Il { $workspace } è isolato". The first Workspace's starting name is "Primo Workspace", which ends in the word `peek-workspace-word` looks for. | Sval |
| Sign in again | effettuare di nuovo l’accesso | Sval |
| "… (off in private windows)" | "… (non disponibile nelle finestre anonime)" | Sval |
| Send Feedback… | Invia feedback… | |
| Click / Right-click | Fai clic / Fai clic con il tasto destro | `browser/browser/browser.ftl :: confirmation-hint-pin-tab-description` |

**The kind of device.** Write "questo dispositivo", "un altro dispositivo",
"gli altri tuoi dispositivi". Never "computer", "telefono" or "tablet". A
platform's name stays only where the English names something of the
platform's own, such as Finder or a key.

## 6. Fluent mechanics for Italian

- **Unchanged:** message ids, attribute names, variables, selector keys,
  term and message references, `PLATFORM()`, literals, `<kbd>` markup,
  " · " and "›", product and service names, technical tokens, example
  addresses and codes. Comments stay in English.
- **Access keys:** a letter that occurs in the Italian label, unique within
  its menu, as Mozilla does (`browser/browser/menubar.ftl`).
- **Search keywords and synonyms:** matched, never shown. Italian words a
  user would type, lowercase, plus the English ones Italians also type
  ("tab", "pdf", "url", "dark mode", "incognito"), plus the kept feature
  name.
- **Plurals:** Mozilla's Italian writes `[one]` and `*[other]` only, and so
  does Sval's. CLDR's `many` category for Italian covers exact millions and
  takes the same text as `other`, which `*[other]` supplies. Keep every
  numeric key the English has. Adjectives and participles agree with the
  noun: "{ $count } scheda chiusa" / "{ $count } schede chiuse". Where the
  English puts a verb before a count ("Deleted 2 Favorites"), the Italian
  puts the participle inside each variant or opens with "Eliminati:".
- **Gender of a variable is unknown.** Put a generic noun in front and
  agree with the noun: "il Workspace “{ $name }”", "il gruppo “{ $name }”",
  "l’estensione { $name }", "l’agente “{ $agent }”". A site, host or app
  name stands without an article: "su { $site }", "{ $site } vuole …".
  Past participles about a bare variable are avoided or take the generic
  noun.
- **No possessive on a variable:** "{ $site }'s tools" is "strumenti di
  { $site }". Prepositions never fuse with a variable: "di { $name }", "in
  { $workspace }", never "nel { $workspace }".
- **Fragments joined in code** (`agents-rule-can-*`, `-first`/`-later`
  pairs): each fragment is written to fit its frame. "The agent can
  { $can }." is "L’agente può { $can }." with infinitive fragments.
- **The brand** `{ -brand-short-name }` is "Sval": masculine, no article
  ("{ -brand-short-name } non è riuscito a …", "le impostazioni di
  { -brand-short-name }", "Benvenuto in { -brand-short-name }").
  `brand.ftl` repeats the English values.
- **Length:** Italian runs about a fifth longer than English. In the
  Workspace panel, menus and buttons, drop the article ("Chiudi scheda")
  and take the shorter of two correct wordings. Never abbreviate a word.
