# Greek glossary and style sheet

Rules and terms for translating Sval's UI into Greek (`el`). Greek Sval
shows Mozilla's Greek for every Firefox message Sval left alone, so Sval's
own Greek uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/el/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Greek keeps the short, direct sentences and
takes Mozilla's polite plural.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user in the polite plural** ("εσείς", "σας", verbs in the second person plural), lowercase. Never the singular "εσύ". | "Θέλετε να δείτε εδώ τις καρτέλες σας από άλλες συσκευές;" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`); "Ελέγξτε τη σύνδεσή σας στο διαδίκτυο και δοκιμάστε ξανά." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is a verbal noun with its object in the genitive.** No imperative, no article. | "Κλείσιμο καρτέλας" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Άνοιγμα συνδέσμου σε νέα καρτέλα" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Χρήση επιτάχυνσης υλικού όταν είναι διαθέσιμη" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a sentence is the plural imperative.** "Click" is "κάντε κλικ", "select" and "choose" are "επιλέξτε", "press" is "πατήστε". | "Κάντε κλικ στο «Ενεργοποίηση» και δοκιμάστε ξανά." (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`); "Ενεργοποιήστε τον συγχρονισμό καρτελών για να δείτε …" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word only. Kept names keep their capitals. | "Νέο ιδιωτικό παράθυρο" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Cookie και δεδομένα ιστοτόπων" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **The question mark is the Greek ";"** (U+003B). A question in a dialog title stays a question, usually a verbal noun with ";" or "Να …;". | "Ορισμός { -brand-short-name } ως προεπιλεγμένου προγράμματος περιήγησης;" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`); "Να επιτραπεί στο { $host } η εγκατάσταση ενός προσθέτου;" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`) |
| 6 | **Something in progress is the verbal noun with "…".** | "Φόρτωση…" (`browser/browser/newtab/newtab.ftl :: newtab-discovery-empty-section-topstories-loading`); "Συγχρονισμός…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Επανεκκίνηση…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "Δεν ήταν δυνατή η …"**, or active with Sval as subject where the English has "{ -brand-short-name } couldn't …": "Το { -brand-short-name } δεν μπόρεσε να …". | "Δεν ήταν δυνατή η φόρτωση των γλωσσών." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`); "Το { -brand-short-name } δεν μπόρεσε να εγκαταστήσει τη μηχανή αναζήτησης από το: …" (`browser/browser/search.ftl :: opensearch-error-format-desc`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Εκτύπωση…" (`browser/browser/menubar.ftl :: menu-file-print.label`) |
| 9 | **Quotation marks are «…»**, wherever the English has “…” or "…". | "Κλείσιμο του «{ $tabTitle }»" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab-button.title`); "Λειτουργία «Μόνο HTTPS»" (`browser/browser/preferences/preferences.ftl :: httpsonly-group.label`) |
| 10 | **Keys keep their Latin names:** Ctrl, Shift, Alt, Enter, Esc, Del, Tab, Backspace, Home, End, joined with "+". Arrows are "Επάνω/Κάτω/Αριστερό/Δεξί βέλος", Space is "Διάστημα". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_UP`, `VK_DELETE` |
| 11 | **Final ν** of "τον, την, έναν, αυτόν, αυτήν, δεν, μην" is always written, as Mozilla does. The enclitic accent is written: "τη σύνδεσή σας", "ο φάκελός σας". | "Εμφάνιση στον φάκελο" (`browser/browser/places.ftl :: places-show-in-folder.label`); "αυτήν τη συσκευή" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`); "να μην διατηρεί" (`browser/browser/preferences/preferences.ftl`) |
| 12 | **On and off are "ενεργοποίηση/απενεργοποίηση" for the action and "ενεργός/ανενεργός" (agreeing) for the state.** | "Ενεργοποίηση Sync…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "Ο συγχρονισμός είναι ανενεργός" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Ανενεργή" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 13 | **No "παρακαλώ"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 14 | **A path through Settings keeps "›"** and Sval's category names as translated: "Ρυθμίσεις › Συγχρονισμός και συσκευές". A path through another product's menus uses the labels that product shows in Greek. | Sval |
| 15 | **Numbers, lists and the comma.** No Oxford comma before "και". A decimal is written with a comma. | Sval |

Sval's English style rules that carry over unchanged: name the thing every
time, one main idea per sentence, no slogans, no dash asides, say what
happens and stop. Prefer active sentences and everyday words: "μπορείτε να"
over "είναι δυνατόν να", "χρησιμοποιεί" over "κάνει χρήση".

## 2. Firefox terms

Gender: m, f, n. Loanwords Mozilla keeps in Latin letters (cookie, proxy)
are neuter and never take a plural "-s": "τα cookie".

| English | Greek | Gender, plural | Note | Citation |
|---|---|---|---|---|
| tab | καρτέλα | f, καρτέλες, gen. pl. καρτελών | "Νέα καρτέλα", "Κλείσιμο καρτέλας" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | παράθυρο | n, παράθυρα | | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | ιδιωτικό παράθυρο | n | "σε ιδιωτικά παράθυρα". Private browsing is "ιδιωτική περιήγηση". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| bookmark | σελιδοδείκτης | m, σελιδοδείκτες | For another browser's bookmarks and a bookmarks file. Sval's own are Αγαπημένα (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| history | ιστορικό | n | "Απαλοιφή πρόσφατου ιστορικού…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label` |
| browsing data | δεδομένα περιήγησης | n pl. | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | λήψη | f, λήψεις | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | επέκταση | f, επεκτάσεις | | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| add-on | πρόσθετο | n, πρόσθετα | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | θέμα | n, θέματα | Light is "ανοιχτόχρωμο", dark is "σκουρόχρωμο" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | cookie | n, τα cookie | "Cookie και δεδομένα ιστοτόπων" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | δεδομένα ιστοτόπου / ιστοτόπων | n pl. | | same |
| cache | προσωρινή μνήμη | f | | `browser/browser/sanitize.ftl :: item-cache.label` |
| tracker | ιχνηλάτης | m, ιχνηλάτες | Tracking is "καταγραφή": "προστασία από καταγραφή" | `browser/browser/preferences/preferences.ftl :: content-blocking-social-media-trackers`, `preferences-etp-status-header.label` |
| fingerprinter, fingerprinting | fingerprinter (n); for the technique "ψηφιακό αποτύπωμα": "προστασία από ψηφιακό αποτύπωμα" | | A key's or certificate's fingerprint is "αποτύπωμα". | `browser/browser/protections.ftl :: fingerprinter-tab-content`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | διαφήμιση | f, διαφημίσεις | | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | δικαίωμα | n, δικαιώματα | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | κάμερα, μικρόφωνο, τοποθεσία, ειδοποιήσεις | f, n, f, f pl. | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` |
| autoplay | αυτόματη αναπαραγωγή | f | "Video and audio" is "Βίντεο και ήχος" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | αναδυόμενο παράθυρο | n, αναδυόμενα παράθυρα | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-only.label` |
| virtual reality | εικονική πραγματικότητα | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| address bar | γραμμή διευθύνσεων | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | διεύθυνση | f, διευθύνσεις | Never "URL" where the English says address | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | μηχανή αναζήτησης | f | | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search | αναζήτηση | f | | `browser/browser/browser.ftl :: navbar-search.title` |
| password | κωδικός πρόσβασης | m, κωδικοί πρόσβασης | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | διαχείριση κωδικών πρόσβασης (Firefox's own); **εφαρμογή διαχείρισης κωδικών πρόσβασης** for the outside app | f | | `browser/browser/protections.ftl :: passwords-title-logged-in`; Sval |
| sign in, sign out | σύνδεση, αποσύνδεση; συνδέεστε, αποσυνδέεστε | | | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| passkey | κλειδί πρόσβασης | n | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-specific-passkey-label` |
| security key | κλειδί ασφαλείας | n | The PIN is "το PIN" | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt` |
| sync | συγχρονισμός; verb συγχρονίζω | m | "Συγχρονισμός τώρα", "Συγχρονισμός…" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | συσκευή | f, συσκευές | "σε αυτήν τη συσκευή" | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| settings | ρυθμίσεις | f pl.; one is ρύθμιση | | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | ιστότοπος | m, ιστότοποι, gen. ιστοτόπου, acc. pl. ιστοτόπους | | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label` |
| page | σελίδα | f | Blank page is "κενή σελίδα" | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | αρχική σελίδα | f | Sval Home is "Αρχική { -brand-short-name }" (f), as Mozilla's "Αρχική Firefox" | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | σύνδεσμος | m, σύνδεσμοι | "Αντιγραφή συνδέσμου" | `browser/browser/browserContext.ftl :: main-context-menu-copy-link-simple.label` |
| pin (verb), unpin | καρφίτσωμα, ξεκαρφίτσωμα | n | "Καρφίτσωμα καρτέλας" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | συντόμευση πληκτρολογίου; συντόμευση | f | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | γραμμή εργαλείων | f | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | πλαϊνή γραμμή | f | For the sidebar beside the page. Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu | μενού | n, indeclinable | | |
| Picture-in-Picture | «Εικόνα εντός εικόνας» | f | | `browser/browser/customkeys.ftl :: customkeys-view-picture-in-picture` |
| Reader View | προβολή ανάγνωσης | f | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | πλήρης οθόνη | f | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | στιγμιότυπο | n | "Λήψη στιγμιότυπου" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | ζουμ; Μεγέθυνση, Σμίκρυνση, Πραγματικό μέγεθος | n | | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label` |
| reload | ανανέωση | f | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print, translate | εκτύπωση, μετάφραση | | | `browser/browser/menubar.ftl :: menu-file-print.label`; `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | πρόχειρο | n | | `browser/browser/newtab/newtab.ftl :: newtab-widget-lists-menu-copy` |
| folder | φάκελος | m, φάκελοι | "Εμφάνιση στον φάκελο" | `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | διαχωριστικό | n | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | ομάδα καρτελών | f | Sval's "group" alone is "ομάδα" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| inactive tabs | ανενεργές καρτέλες | | "ανενεργός" is also Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | πρόσφατα κλεισμένες καρτέλες | | "Reopen Last Closed Tab" is "Επαναφορά τελευταίας κλειστής καρτέλας" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | σίγαση, άρση σίγασης | | | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-mute-tab`, `fxviewtabrow-unmute-tab` |
| play, pause | αναπαραγωγή, παύση | | A download resumes with "Συνέχεια" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | προεπιλεγμένο πρόγραμμα περιήγησης | n | "browser" is "πρόγραμμα περιήγησης" | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | πιστοποιητικό | n | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode | λειτουργία «Μόνο HTTPS» | f | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS, secure DNS | DNS μέσω HTTPS, ασφαλές DNS | n | | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`, `preferences-doh-default-desc` |
| proxy | διακομιστής μεσολάβησης | m | | `browser/browser/preferences/connection.ftl :: connection-proxy-noproxy-localhost-desc-2` |
| hardware acceleration | επιτάχυνση υλικού | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | αυτόματη κύλιση, ομαλή κύλιση | f | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label` |
| spelling, dictionary | ορθογραφία, λεξικό | | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| developer tools, Web Console | εργαλεία ανάπτυξης, κονσόλα ιστού | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | πηγαίος κώδικας σελίδας, Επιθεώρηση | | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label` |
| Troubleshoot Mode, troubleshooting information | λειτουργία επίλυσης προβλημάτων, πληροφορίες επίλυσης προβλημάτων | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | ενημέρωση | f, ενημερώσεις | "Έλεγχος για ενημερώσεις" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | προφίλ | n, indeclinable | | `browser/browser/preferences/preferences.ftl` |
| your organization | ο οργανισμός σας | m | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | τεχνητή νοημοσύνη; **ΤΝ** in labels and compounds | f | "εφαρμογή ΤΝ", "βοηθός ΤΝ" | `browser/browser/preferences/preferences.ftl :: pane-ai-controls-title2` |
| quit, restart | Τερματισμός του { -brand-short-name }, Επανεκκίνηση του { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Διαγραφή δεδομένων ιστοτόπου… | | Sval's "Forget this site" is "Διαγραφή δεδομένων αυτού του ιστοτόπου", "Forget" alone is "Διαγραφή δεδομένων" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, last updated, homepage (of an extension) | Δημιουργός, Τελευταία ενημέρωση, Αρχική σελίδα | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label` |
| run in private windows | Εκτέλεση σε ιδιωτικά παράθυρα | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| feedback | σχόλια | n pl. | "Αποστολή σχολίων…" | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| crash | κατάρρευση | f | "αναφορά κατάρρευσης" | `browser/browser/preferences/preferences.ftl` ("Αυτόματη αποστολή αναφορών κατάρρευσης") |
| upload | μεταφόρτωση | f | | `browser/browser/profiles.ftl :: avatar-selector-upload-file` |
| script | σενάριο | n | | `browser/browser/preferences/preferences.ftl :: content-blocking-etp-custom-desc` |
| text cursor, caret | κέρσορας | m | | `browser/browser/pageInfo.ftl :: media-cursor` |
| dialog | παράθυρο διαλόγου | n | | `browser/browser/browser.ftl :: file-picker-crashed-open` |
| Duplicate Tab | Αντιγραφή καρτέλας; a bare "Duplicate" is "Δημιουργία αντιγράφου" | | | `browser/browser/tabContextMenu.ftl :: duplicate-tab` |
| highlight, comment | επισήμανση, σχόλιο | f, n | | `toolkit/chrome/global/viewSource.properties :: context_highlightSyntax_label`; `browser/browser/featureCallout.ftl :: callout-pdfjs-edit-body-a` |
| backup | αντίγραφο ασφαλείας | n, αντίγραφα ασφαλείας | | `browser/browser/backupSettings.ftl :: settings-data-backup-last-backup-date` |
| unload (a tab) | εκφόρτωση | | Not Sval's "sleep" | `browser/browser/tabContextMenu.ftl :: tab-context-unload-n-tabs` |
| split view (Mozilla's) | διαχωρισμός προβολής | m | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |

The pattern in Mozilla's Greek for feature names: a brand stays in Latin
letters (Firefox View, Pocket, Sync as a product), and a descriptive name is
translated, often in «…» («Εικόνα εντός εικόνας», «Μόνο HTTPS»).

## 3. Sval's own terms

A kept English name is a neuter, indeclinable noun, as Mozilla treats
"cookie": the article and adjectives carry case and number ("το Workspace",
"του Workspace", "τα Workspace", "των Workspace"), and the name never takes
"-s". It keeps its capital.

| English | Greek | Gender | How it is used | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | n | "αυτό το Workspace", "σε κάθε Workspace", "όλα τα Workspace", "Workspace χωρίς τίτλο" | The product's central name. |
| Workspace panel | **πλαίσιο Workspace** | n | "απόκρυψη του πλαισίου Workspace", "στο πλαίσιο Workspace". "Panel" alone, as a place for the address bar, is the same. | "Πλαϊνή γραμμή" is the sidebar beside the page. |
| Workspace switcher | εναλλαγή Workspace | f | | |
| strip | λωρίδα | f | "εμφάνιση ως λωρίδα". A list row is "γραμμή". | |
| Peek | Peek | n | "άνοιγμα σε Peek", "Νέο παράθυρο Peek", "ιδιωτικό Peek" | Brand-like name. |
| Quick Peek | Quick Peek | n | "Άνοιγμα συνδέσμου σε Quick Peek". Never shortened to Peek, never a verb. | Same. |
| Launcher | Launcher | n | "άνοιγμα του Launcher", "στο Launcher" | Feature name. |
| Sval Commands | Εντολές του { -brand-short-name } | f pl. | "εντολή" for a command | Descriptive. |
| Markup | Markup | n | "Έναρξη Markup", "Τερματισμός Markup", "πλαϊνή γραμμή Markup" | Feature name. |
| Markup Note, note | σημείωση Markup; σημείωση | f | "{ $count } σημειώσεις Markup" | |
| to-do, comment, highlight | εκκρεμότητα, σχόλιο, επισήμανση | f, n, f | "Ολοκληρωμένες εκκρεμότητες", "Σήμανση ως ολοκληρωμένης" | |
| Text, Element, Page (Markup tools) | Κείμενο, Στοιχείο, Σελίδα | | | |
| Colorshift | Colorshift | n | "Αυτός ο ιστότοπος έχει Colorshift" | Coined name. |
| Split | **Split** | n | "Δημιουργία Split…", "Προσθήκη στο Split", "στο Split". The verb "split" is "διαχωρίζω", "Separate" is "Διάλυση Split". | Kept like the other names. |
| Split View | Προβολή Split | f | | |
| pane | τμήμα | n, τμήματα | "Μετακίνηση τμήματος αριστερά" | |
| pin (noun), Pins | **καρφίτσα, καρφίτσες** | f | "Μετονομασία καρφίτσας", "Καρφίτσα χωρίς τίτλο". Verbs from Mozilla: καρφίτσωμα, ξεκαρφίτσωμα. | The noun behind Mozilla's verb. The security key's code is "PIN". |
| pin folder | φάκελος καρφιτσών | m | | |
| saved page (of a pin) | αποθηκευμένη σελίδα | f | | |
| Favorites, favorite | **Αγαπημένα, αγαπημένο** | n | "Προσθήκη στα Αγαπημένα", "Αφαίρεση από τα Αγαπημένα", "Διαχείριση Αγαπημένων". Capital when it names the collection. | Mozilla uses "Αγαπημένα" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | μενού Αγαπημένων | n | | |
| Crosslink Sync | Crosslink Sync | n | "Ενεργοποίηση Crosslink Sync", "με το Crosslink Sync" | Brand name. |
| sync folder, shared folder | φάκελος συγχρονισμού | m | "ο φάκελος που μοιράζονται οι συσκευές σας" | |
| sync key | κλειδί συγχρονισμού | n | | |
| backup key | εφεδρικό κλειδί | n | | |
| backup (of the Workspaces) | αντίγραφο ασφαλείας | n | "Επαναφορά από αντίγραφο ασφαλείας…" | Mozilla's. |
| code (Add a device) | κωδικός | m | "Εισαγωγή κωδικού…", "κωδικός μίας χρήσης" | |
| fingerprint (of the sync key) | αποτύπωμα | n | | Mozilla's word for a certificate's. |
| Isolated Workspace | απομονωμένο Workspace | n | The tag "Isolated" is "Απομονωμένο" (or agreeing with the noun shown). "Isolate Tab…" is "Απομόνωση καρτέλας…", "Stop isolating" is "Διακοπή απομόνωσης". | |
| shared (Workspace), shared cookie jar | κοινόχρηστο Workspace; κοινόχρηστος χώρος cookie | | | |
| sign-ins | συνδέσεις (σε ιστοτόπους) | f pl. | "δικές του συνδέσεις", "Αποσυνδεδεμένο" for Signed out | Mozilla's "σύνδεση" for sign in. Add "σε ιστοτόπους" or "λογαριασμών" where "συνδέσεις" could read as network connections. |
| agent | **πράκτορας** | m, πράκτορες, gen. πράκτορα | First mention in a section: "πράκτορας ΤΝ". "Ο πράκτορας «{ $agent }» θέλει …" | Mozilla's word for agent (`toolkit/toolkit/about/aboutSupport.ftl :: app-basics-user-agent`). |
| agent Workspace | Workspace πράκτορα | n | | |
| agent access | πρόσβαση πρακτόρων | f | | |
| pair, unpair, paired | σύζευξη, κατάργηση σύζευξης, συζευγμένος | | | Mozilla: "Ανεπιτυχής σύζευξη." (`browser/browser/preferences/fxaPairDevice.ftl :: fxa-qrcode-error-title`) |
| take control, give back, hand over | Ανάληψη ελέγχου, Επιστροφή, Παράδοση | | "Ο πράκτορας { $agent } ελέγχει αυτό το Workspace" | |
| site tools | εργαλεία ιστοτόπου | n pl. | | |
| rule, site rule | κανόνας, κανόνας ιστοτόπου | m | | |
| tailnet | tailnet | n | "στο tailnet σας" | Tailscale's word. |
| Battery Saver | Εξοικονόμηση μπαταρίας | f | | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | αρχειοθέτηση; αρχειοθετημένες καρτέλες; Να μην αρχειοθετείται ποτέ | | | |
| idle (tab, Peek) | ανενεργός | | | Mozilla's "Ανενεργές καρτέλες". |
| sleep, awake (tab) | αδράνεια: "Θέση σε αδράνεια", "καρτέλα σε αδράνεια"; "Διατήρηση σε λειτουργία" for Keep awake | f | | Mozilla's "εκφόρτωση" is its own feature. |
| Satellite Feed | **Satellite Feed** | n | "Νέο Satellite Feed", "τα Satellite Feed" | Kept name. |
| feed, post | ροή, δημοσίευση | f, f | "διεύθυνση ροής" | Mozilla's "ροή". |
| pull request, merge request, issue | unchanged | n | | Service terms. |
| Snip | **Snip** as the tool's name, "κόβω" as the verb | n | "Κάντε κλικ σε ό,τι θέλετε να κόψετε", "Κόπηκε." | "Αποκοπή" is Cut. |
| Remove from this site | Αφαίρεση από αυτόν τον ιστότοπο | | | |
| element, removed elements | στοιχείο, αφαιρεμένα στοιχεία | n | | |
| Identify as Chrome | Παρουσίαση ως Chrome | | | |
| Copy Clean Address | Αντιγραφή καθαρής διεύθυνσης | | | |
| tracking parameters | παράμετροι καταγραφής | f pl. | | Mozilla's "καταγραφή". |
| Sval Card, card | Κάρτα { -brand-short-name }; κάρτα | f | | |
| Zero-G | Zero-G | n | | Brand name. |
| Link Docking, dock | Link Docking; verb "αγκυρώνω", noun "αγκύρωση" | n | | |
| Home (Sval Home) | Αρχική { -brand-short-name } | f | "στην Αρχική { -brand-short-name }" | Mozilla's "Αρχική Firefox" (`toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name`), whose strings call the term with `case` and `capitalization`. |
| protections | προστασίες | f pl. | "Προστασίες για αυτόν τον ιστότοπο" | |
| blocking; No, Balanced, Strict Blocking; Custom | φραγή; Χωρίς φραγή, Ισορροπημένη φραγή, Αυστηρή φραγή; Προσαρμοσμένη | f | Verb: "φράσσει", or "αποκλείει" as Mozilla's sentences do. | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `preferences-etp-level-strict.label` |
| filter list, My filters | λίστα φίλτρων, Τα φίλτρα μου | | | |
| trusted scriptlets | αξιόπιστα scriptlet | n pl. | | |
| allowed domains | επιτρεπόμενοι τομείς | m pl. | Domain is "τομέας" | Mozilla: "όνομα τομέα". |
| exception | εξαίρεση | f | | Mozilla: "Εξαιρέσεις". |
| notices | ενημερώσεις is "updates", so: **μηνύματα** | n pl. | | |
| prompt | ερώτηση | f | | |
| Drafts | Πρόχειρα κείμενα | n pl. | | "Πρόχειρο" alone is the clipboard. |
| share (SMB) | κοινόχρηστος φάκελος | m | | |
| keyring, Keychain, Credential Manager | κλειδοθήκη; macOS "Κλειδοθήκη"; Windows "Διαχείριση διαπιστευτηρίων" | f | | The systems' Greek names. |
| release candidate | υποψήφια έκδοση | f | | |
| Privacy Pass, Session Link | unchanged | | | Kagi's names. |

## 4. Favorites and Mozilla's "σελιδοδείκτες"

- Sval's English calls its own bookmarks Favorites, and the Greek calls them
  **Αγαπημένα**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays
  **σελιδοδείκτες**: "Εισαγωγή αρχείου σελιδοδεικτών…".
- The places Firefox built and Sval left alone still say "Σελιδοδείκτες".
  They are the same objects. Don't explain this in the UI.
- A bookmarklet is "bookmarklet" (n).

## 5. Recurring phrases

| English | Greek | Citation |
|---|---|---|
| on this device / this device | σε αυτήν τη συσκευή / αυτή η συσκευή | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| your other devices | οι άλλες σας συσκευές | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-welcome` |
| another device | άλλη συσκευή | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-connectdevice.label` |
| Learn more | Μάθετε περισσότερα | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Δοκιμή ξανά; in a sentence "… και δοκιμάστε ξανά." | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| Not now | Όχι τώρα | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Block | Αποδοχή / Φραγή | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`, `permissions-block.label` |
| Don't Allow, Deny | Απόρριψη | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label` |
| Always allow / Always deny / Never allow | Πάντα αποδοχή / Πάντα απόρριψη / Οριστική απόρριψη | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-never-allow.label` |
| Allow once | Αποδοχή μία φορά | Sval |
| Allowed / Blocked | Επιτρέπεται / Απαγορεύεται | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Ερώτηση / Ερώτηση πάντα / Ερώτηση πρώτα | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Cancel / OK / Done | Ακύρωση / OK / Τέλος | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Save / Close | Αποθήκευση / Κλείσιμο | `browser/browser/browser.ftl :: bookmark-panel-save-button.label` |
| Dismiss | Απόρριψη for a prompt, Κλείσιμο for a notice | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-dismiss-tab-button.title` |
| Remove / Delete / Clear | Αφαίρεση / Διαγραφή / Απαλοιφή | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Add / Edit / Rename | Προσθήκη / Επεξεργασία / Μετονομασία | `browser/browser/addonNotifications.ftl :: addon-install-accept-button.label`; `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Change… / Choose… | Αλλαγή… / Επιλογή… | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open; in New Tab / New Window / Private Window | Άνοιγμα; Άνοιγμα σε νέα καρτέλα / σε νέο παράθυρο / σε νέο ιδιωτικό παράθυρο | `browser/browser/places.ftl :: places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Open All | Άνοιγμα όλων | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue, Next / Skip | Πίσω / Συνέχεια / Παράλειψη | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/sync.ftl :: sync-setup-verify-continue`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Αναίρεση / Επανάληψη | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "Δεν είναι δυνατή η αναίρεση αυτής της ενέργειας." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Select All | Αποκοπή / Αντιγραφή / Επικόλληση / Επιλογή όλων | `toolkit/toolkit/global/textActions.ftl` |
| Copied | Αντιγράφηκε | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Show / Hide | Εμφάνιση / Απόκρυψη | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Turn on / Turn off | Ενεργοποίηση / Απενεργοποίηση | `browser/browser/preferences/permissions.ftl :: permissions-button-off.label` |
| On / Off (a value) | Ενεργό / Ανενεργό, agreeing with the noun meant | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label` |
| Default / Custom | Προεπιλογή / Προσαρμοσμένο (agreeing) | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label`, `preferences-contrast-control-custom.label` |
| Always / Never / None | Πάντα / Ποτέ / Κανένα (agreeing) | Sval |
| Yes / No | Ναι / Όχι | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Επαναφορά / Επαναφορά / Επανεκκίνηση | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutDialog.ftl :: update-restarting` |
| Import / Export | Εισαγωγή / Εξαγωγή | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-export` |
| Send | Αποστολή | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-send-to-device` |
| Loading… / Syncing… | Φόρτωση… / Συγχρονισμός… | rule 6 |
| Show in Folder / New Folder | Εμφάνιση στον φάκελο / Νέος φάκελος | `browser/browser/places.ftl :: places-show-in-folder.label` |
| this site / every site / all sites | αυτός ο ιστότοπος / κάθε ιστότοπος / όλοι οι ιστότοποι | Sval |
| for { $site } / on { $site } | για το { $site } / στο { $site } | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-specific-passkey-label` |
| in private windows | σε ιδιωτικά παράθυρα | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| "{ -brand-short-name } couldn't …" | "Το { -brand-short-name } δεν μπόρεσε να …" | rule 7 |
| Check your internet connection | Ελέγξτε τη σύνδεσή σας στο διαδίκτυο | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Κάτι πήγε στραβά. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | … χωρίς τίτλο | `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | πριν από { $count } λεπτά | `browser/browser/browser.ftl` ("πριν από { $daysAgo } ημέρες") |
| Today / Yesterday | Σήμερα / Χθες | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | και { $count } ακόμη | Sval |
| Welcome to { -brand-short-name } | Καλώς ήλθατε στο { -brand-short-name } | Sval |

**The kind of device.** Write "αυτή η συσκευή", "άλλη συσκευή", "οι άλλες
σας συσκευές". Never write "υπολογιστής", "κινητό", "τηλέφωνο" or "tablet".
A platform's name stays only where the English names something of the
platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for Greek

### What stays exactly as it is

Message ids, attribute names, variables, selector keys, term and message
references, functions, literals such as `{ " " }`, the `<kbd>` tag,
separators " · " and "›", symbols, product, company and service names, and
technical tokens (MCP, JSON, HTML, RSS, SMB, DNS, HTTPS, PDF, `about:config`,
host names, sample addresses and codes, filter syntax, search terms and
token scopes). Comments stay in English.

### What is translated though it looks fixed

- **Access keys**: a Greek letter that occurs in the Greek label, unique
  within its menu, as Mozilla does ("Νέα καρτέλα", access key "τ":
  `browser/browser/menubar.ftl :: menu-file-new-tab`). Prefer an unaccented
  letter. A label that is a kept Latin name takes a Latin letter from it.
- **Search keywords and synonyms**: matched, never shown. Write the Greek
  words a user would type, in lowercase, with and without accents where
  that matters, and keep the English ones a Greek user also types ("pdf",
  "url", "tab", "dark mode", "incognito", the kept feature names).
- **Sample content** in first run's pictures: localised freely.
- **Key names** in a message: "Space" is "Διάστημα", "Esc" stays, "Arrow
  keys" is "πλήκτρα βέλους".

### Plurals

Greek has two plural categories, `one` and `other`. Zero takes `other`.

    some-tab-count =
        { $count ->
            [one] { $count } καρτέλα
           *[other] { $count } καρτέλες
        }

- Keep every numeric key the English has (`[0]`, `[1]`…).
- The noun's case follows the sentence: "{ $count } καρτέλες" (nominative
  or accusative), "{ $count } καρτελών" after a verbal noun ("Κλείσιμο
  { $count } καρτελών").
- Participles and adjectives agree in gender and number: "Έκλεισε
  { $count } καρτέλα" / "Έκλεισαν { $count } καρτέλες", "{ $count }
  αφαιρεμένο στοιχείο" / "{ $count } αφαιρεμένα στοιχεία".
- The numerals 1, 3 and 4 decline by gender when written as words. Keep
  them as digits from the variable.

### Gender, case and inserted variables

A variable's text can't be declined, and its gender is unknown.

- **A site, host, app, extension or browser name takes the neuter article**,
  as Mozilla does: "το { $host }", "στο { $site }", "για το { $site }",
  "του { $browser }". The neuter article carries the case, so the genitive
  is "του { $site }" ("τα εργαλεία του { $site }").
- **A user's name for a Workspace, group, pin or folder goes in «…» after a
  generic noun that carries the case**: "το Workspace «{ $name }»", "την
  ομάδα «{ $name }»", "ο πράκτορας «{ $agent }»".
- **An agent's name** follows "ο πράκτορας" in quotes where the English
  says Agent “{ $agent }”. A bare { $agent } is an app's name and takes the
  neuter article: "Το { $agent } ελέγχει αυτό το Workspace".
- **A Workspace's name as `peek-workspace-title` gives it** is "Workspace
  «{ $name }»", so messages that take it as `$workspace` read "Άνοιγμα στο
  { $workspace }".
- **Pronouns that would need the variable's gender are replaced by the
  noun.**
- **Sentence fragments joined in code** (`agents-rule-can-*`,
  `agents-tailnet-site-can-*`, the `-first` and `-later` pairs,
  `site-scope-kind-*`): translate each fragment to fit its frame. A list the
  code joins with "and" can't repeat "να", so for "The agent can { $can }."
  the frame is "Επιτρέπεται στον πράκτορα: { $can }." and each fragment is
  a verbal noun phrase: "άνοιγμα των σελίδων του ιστοτόπου", "λήψη
  αρχείων". Where the message itself writes the "and"
  (`extensions-menu-can-*`), the frame is "Μπορεί να { $first } και να
  { $second }" and each fragment is a verb phrase without its first "να":
  "διαβάζει και να αλλάζει σελίδες στο { $site }". `site-scope-kind-*`
  follow "για:" and are accusative. A `-first` and `-later` pair differs
  only in its capital letter.
- **Color names** have two sets in `common.ftl`: standing alone ("Κόκκινο")
  and inside a sentence ("κόκκινο"). Both are neuter, as "χρώμα".
- **A status word that describes a variable** is neuter singular unless the
  noun is shown: "Απομονωμένο", "Απαγορεύεται".

### The brand

`{ -brand-short-name }` is "Sval", neuter, with the article: "το
{ -brand-short-name }", "του { -brand-short-name }", "στο
{ -brand-short-name }". A label may drop the article where Mozilla does
("Ορισμός { -brand-short-name } ως …"). "About { -brand-short-name }" is
"Σχετικά με το { -brand-short-name }". `l10n/el/brand.ftl` repeats the
English values unchanged.

### Length

Greek runs about a quarter longer than English. In the Workspace panel's
rows, menu items and the address bar's buttons, prefer the shorter of two
correct wordings and drop the article in labels. Never abbreviate a word.
