# German glossary and style sheet

Rules and terms for translating Sval's UI into German (`de`). German Sval
shows Mozilla's German for every Firefox message Sval left alone, so Sval's
own German uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/de/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The German keeps the short, direct sentences and
takes Mozilla's formal address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "Sie"**, capitalised, with "Ihr/Ihre". Never "du". Mozilla's browser and toolkit files hold "Sie" about 2,500 times and "du/dein" 4 times. | "Sie sind nicht angemeldet" (`browser/browser/preferences/preferences.ftl :: account-placeholder2.label`); "Überprüfen Sie Ihre Internetverbindung und versuchen Sie es erneut." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Wollen Sie Ihre Tabs von Ihren anderen Geräten hier angezeigt bekommen?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive phrase, object first, verb last.** No "Sie", no imperative. | "Tab schließen" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Link in neuem Tab öffnen" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Hardwarebeschleunigung verwenden, wenn verfügbar" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`); "Ein neues privates Fenster öffnen ({ $shortcut })" (`browser/browser/browser.ftl :: toolbar-button-new-private-window.tooltiptext`) |
| 3 | **An instruction in a sentence is the "Sie" imperative.** | "Klicken Sie auf "Aktivieren" und versuchen Sie es dann erneut." (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`); "Aktivieren Sie das Synchronisieren von Tabs, um …" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 4 | **Sentence case everywhere.** English Title Case becomes German capitalisation: nouns and the first word only. Adjectives stay lowercase inside a label. | "Neues privates Fenster" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Zuletzt geschlossenen Tab wiederherstellen" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Cookies und Website-Daten" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**, usually an infinitive with "?" or "Soll … werden?". Don't add "wirklich" where the English has no "Are you sure". | "{ $host } das Installieren eines Add-ons erlauben?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "{ -brand-short-name } als Standardbrowser festlegen?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`); "Eine andere Tastenkombination entfernen?" (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-title`) |
| 6 | **Something in progress is "Wird …" with "…".** | "Wird geladen…" (`browser/browser/newtab/newtab.ftl :: newtab-discovery-empty-section-topstories-loading`); "Wird synchronisiert…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Wird neu gestartet…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "konnte nicht …" with the thing as subject**, or active with Sval as subject where the English has "{ -brand-short-name } couldn't …". | "{ $addonName } konnte nicht installiert werden, da …" (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`); "Sprachen konnten nicht geladen werden." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`); "{ -brand-short-name } hat diese Website am Installieren eines nicht verifizierten Add-ons gehindert." (`browser/browser/addonNotifications.ftl :: addon-install-error-not-signed`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "Drucken…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Seite durchsuchen…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`); "Lesezeichen bearbeiten…" (`browser/browser/places.ftl :: places-edit-bookmark.label`) |
| 9 | **quotation marks are „…“** (U+201E, U+201C) wherever the English has “…” or "…". Mozilla's German uses straight "…" in about 570 strings and „…“ in 11, all in its newest files. Recommendation „…“: correct German, and it matches Sval's curly English. Inner quotes are ‚…‘. | Newest: "Wählen Sie in den Einstellungen „Als Standard festlegen“ für { -brand-short-name } aus." (`browser/browser/defaultBrowserNotification.ftl :: default-browser-guidance-notification-v2-body`); "Tab-Auswahl für „{ $tabTitle }“ umschalten" (`browser/browser/aiWindow.ftl :: ai-smart-form-fill-tab-select-toggle.aria-label`). Older: "Suchmaschine "{ $engineName }" hinzufügen" (`browser/browser/browser.ftl :: search-one-offs-add-engine.aria-label`) |
| 10 | **Keys on Windows and Linux take their German names:** Strg, Umschalt, Alt, Eingabe, Esc, Entf, Einfg, Rücktaste, Tab, Leertaste, Pos 1, Ende, Bild auf, Bild ab, Pfeil nach oben/unten/links/rechts, joined with "+". macOS symbols (⌘ ⌥ ⌃ ⇧) stay as they are. Most shortcuts reach Sval's messages as a variable, already spelled. | "Strg+Umschalt+2" (`browser/browser/appmenu.ftl :: profiler-popup-capture-shortcut`); `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_HOME`, `VK_UP`; "Anhalten (Leertaste)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 11 | **Compound nouns: an English or mixed compound takes a hyphen, a native compound is one word.** A compound with a variable, a brand term or an abbreviation always takes a hyphen. Never leave two nouns side by side with a space. | Hyphen: "Website-Daten", "Lesezeichen-Symbolleiste" (`browser/browser/browser.ftl :: bookmarks-toolbar.toolbarname`), "Tab-Gruppen" (`browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`), "{ $engine }-Vorschläge" (`browser/browser/browser.ftl :: urlbar-group-search-suggestions.label`), "{ $scheme }-Links" (`toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`). One word: "Standardsuchmaschine" (`browser/browser/browser.ftl :: urlbar-searchmode-default2.title`), "Standardbrowser", "Tastenkombinationen", "Lesezeichenordner" |
| 12 | **No gender marks.** Mozilla uses no "*innen", ":innen" or "Innen" (0 strings) and writes the generic form: "Benutzer", "Benutzername", "Autor". Prefer a wording with no person noun: "Sie", "jeder, der …", "Personen". | "Entscheiden, ob der Benutzer { -brand-short-name } als Standardbrowser festlegen kann." (`browser/browser/policies/policies-descriptions.ftl :: policy-DefaultBrowserSettingEnabled`); "Jeder, der dieses Gerät verwendet, kann Downloads sehen, …" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`); "Andere Personen können sehen, wenn Sie zu einem neuen Tab wechseln." (`browser/browser/browser.ftl :: sharing-warning-screen`) |
| 13 | **On and off are "aktivieren/deaktivieren" for the action and "aktiviert/deaktiviert" for the state.** A bare switch value is "Ein"/"Aus". | "Synchronisation aktivieren…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "Benachrichtigungen deaktivieren" (`browser/browser/newtab/newtab.ftl :: newtab-widget-timer-menu-notifications`); "DNS über HTTPS ist deaktiviert" (`browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`); "Aus" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 14 | **No "bitte"** unless the English says "please". No exclamation mark unless the English has one. | Sval's English has "Please" once (`first-run-welcome-body`). |
| 15 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Einstellungen › Synchronisation und Geräte". A path through another product's menus uses the labels that product shows in German (see the comments in `export.ftl` and `import.ftl`). | Sval |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "es/sie/dieser" standing in for a device, folder, Workspace
or site; one main idea per sentence; no slogans; no em-dash asides; say what
happens and stop. German has no contractions, so keep the light tone with
short active sentences, "Sie können" over "Es ist möglich", and everyday
words: "verwenden" or "nutzen" over "verwendet werden kann".

## 2. Firefox terms

Use these for the general browser concepts. Gender: m, f, n. "Pl." is the
plural.

| English | German | Gender, plural | Note | Citation |
|---|---|---|---|---|
| tab | Tab | m, Pl. Tabs | "Neuer Tab", "Tab schließen", "Offene Tabs" | `browser/browser/menubar.ftl :: menu-file-new-tab.label`; `browser/browser/preferences/preferences.ftl :: sync-engine-tabs.label` |
| window | Fenster | n, Pl. Fenster | "Neues Fenster" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | privates Fenster | n | "Neues privates Fenster", "in privaten Fenstern". The adjective declines. "Private Browsing" is "Privater Modus". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | Lesezeichen | n, Pl. Lesezeichen | For another browser's bookmarks and a bookmarks file. Sval's own are Favoriten (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| bookmarks file | Lesezeichendatei | f | "Lesezeichendatei importieren" | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Lesezeichen-Symbolleiste, Lesezeichen-Menü, Weitere Lesezeichen | f, n, Pl. | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle`, `BookmarksMenuFolderTitle`, `OtherBookmarksFolderTitle` |
| history | Chronik | f | Never "Verlauf". "Chronik durchsuchen", "Neueste Chronik löschen…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing and download history | Besuchte Seiten und Download-Chronik | | | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | Surf-Daten | Pl. | "Surf-Daten löschen" | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | Download | m, Pl. Downloads | Verb "herunterladen" | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | Erweiterung | f, Pl. Erweiterungen | "Erweiterung verwalten", "Erweiterung entfernen" | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label`; `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| add-on | Add-on | n, Pl. Add-ons | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme (an add-on, and light/dark) | Theme | n, Pl. Themes | "System-Theme". Light is "Hell", dark is "Dunkel". | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | Cookie | m, Pl. Cookies | "Cookies und Website-Daten" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | Website-Daten | Pl. | | `browser/browser/pageInfo.ftl :: security-view-privacy-clearsitedata.label` |
| cache | Cache | m | "Zwischengespeicherte Dateien und Seiten" for "cached files and pages" | `browser/browser/sanitize.ftl :: item-cache.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | Gespeicherte Formularinformationen | Pl. | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | Tracker | m, Pl. Tracker, dative Pl. Trackern | Mozilla's older "Element zur Aktivitätenverfolgung" is not used. Tracking protection is "Tracking-Schutz". | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`; `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.label` |
| fingerprinter | Identifizierer (Fingerprinter) | m | Sval's "fingerprinting" as the technique stays "Fingerprinting" (n), which Mozilla also writes in "Resist Fingerprinting". "Fingerprinting protection" is "Fingerprinting-Schutz". A certificate's or key's fingerprint is "Fingerabdruck". | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | Werbung (mass noun), Werbeanzeige (one ad) | f | "{ $ads } Werbeanzeigen blockiert" | "gruselige Werbung" in `browser/browser/preferences/preferences.ftl :: preferences-etp-advanced-settings-group.description` |
| permission | Berechtigung | f, Pl. Berechtigungen | "Website-Berechtigungen für { $host }" | `browser/browser/preferences/preferences.ftl :: permissions-header3.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-sitepermission-host` |
| camera, microphone, location, notifications | Kamera, Mikrofon, Standort, Benachrichtigungen | f, n, m, Pl. | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label`; `browser/browser/newtab/newtab.ftl :: newtab-clock-widget-search-location-input.label` |
| autoplay | Automatische Wiedergabe | f | Sval's "Video and audio" is "Video und Audio" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | Pop-up | n, Pl. Pop-ups | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-and-framebusting.label` |
| virtual reality | Virtuelle Realität, VR- | f | "VR-Headset" | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage (a site's) | Speicher | m | "dauerhafter Speicher" for persistent storage | `browser/browser/preferences/siteDataSettings.ftl :: site-data-column-storage.label` |
| address bar | Adressleiste | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | Adresse | f, Pl. Adressen | Never "URL" where the English says address. "Adresse eingeben" | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | Suchmaschine | f, Pl. Suchmaschinen | "Standardsuchmaschine" | `browser/browser/browser.ftl :: search-one-offs-add-engine-menu.label`, `urlbar-searchmode-default2.title` |
| search (verb, button) | Suchen; "… durchsuchen" with an object | | "Das Web durchsuchen", "Mit { $engine } suchen" | `browser/browser/browser.ftl :: navbar-search.title`, `urlbar-placeholder-search-mode-web-2.placeholder` |
| search suggestions | Suchvorschläge | Pl. | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| keyword (of a search engine) | Schlüsselwort | n, Pl. Schlüsselwörter | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password | Passwort | n, Pl. Passwörter | Never "Kennwort" | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | Passwortverwaltung (Firefox's own); **Passwort-Manager** for the outside app Sval hands passwords to | f; m | Mozilla has the word only for Firefox's built-in store. Sval means 1Password, Bitwarden and the like, which call themselves Passwort-Manager. | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled`; Sval |
| logins (saved) | Zugangsdaten | Pl. | Not for Sval's "sign-ins" (section 3) | `toolkit/chrome/passwordmgr/passwordmgr.properties :: loginsDescriptionAll2` |
| sign in, sign out | anmelden, abmelden | | "Sie sind nicht angemeldet" | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| username | Benutzername | m | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | Passkey | m, Pl. Passkeys | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | Sicherheitsschlüssel | m | Mozilla's files have no entry under that English. The PIN is "die PIN". | Sval; "eine PIN" in `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| sync (noun) | Synchronisation | f | The verb is "synchronisieren", in progress "Wird synchronisiert…", "Jetzt synchronisieren". Short compounds use "Sync-" (section 3). | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | Gerät | n, Pl. Geräte | "auf diesem Gerät", "Geräte verwalten…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | Einstellungen | Pl. | One setting is "Einstellung" (f). Never "Optionen". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | Website-Einstellungen | Pl. | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | Website | f, Pl. Websites | Sval's "site" and "website" are both "Website". Never "Seite" for a site, though Mozilla's older strings do. | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label`; `browser/browser/addonNotifications.ftl :: addon-install-error-not-signed` |
| page | Seite | f, Pl. Seiten | "Web page" is "Webseite". "Leere Seite" for a blank page. | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label`; `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | Startseite | f | Sval Home is "{ -brand-short-name }-Startseite", as Mozilla's "Firefox-Startseite". | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label`; `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | Link | m, Pl. Links | "Link in neuem Tab öffnen", "Link kopieren" | `browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`; `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | anheften, ablösen | | "Tab anheften", "Tab ablösen", "An Symbolleiste anheften", "Angeheftet". Sval's noun is in section 3. | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab`; `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-pin-to-toolbar.label` |
| keyboard shortcut | Tastenkombination | f, Pl. Tastenkombinationen | For every "shortcut" that is keys. Mozilla's "Verknüpfungen" is the New Tab page's site tiles: don't use it. | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | Symbolleiste | f, Pl. Symbolleisten | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | Sidebar | f, Pl. Sidebars | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | Menü, Kontextmenü | n | | `browser/browser/newtab/newtab.ftl :: newtab-menu-content-tooltip.aria-label` |
| Picture-in-Picture | Bild-im-Bild | n, no article in use | "In Bild-im-Bild ansehen" | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title`; `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | Leseansicht | f | "Leseansicht öffnen", "Leseansicht beenden" | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label`, `menu-view-close-readerview.label` |
| full screen | Vollbild | n | "Vollbild", "Vollbild beenden" | `browser/browser/menubar.ftl :: menu-view-full-screen.label`; `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-exit-fullscreen-btn2.tooltip` |
| screenshot | Bildschirmfoto | n, Pl. Bildschirmfotos | "Bildschirmfoto aufnehmen" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | Zoom | m | "Vergrößern", "Verkleinern", "Standard-Zoom", "Tatsächliche Größe" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`, `menu-view-full-zoom-actual-size.label`; `browser/browser/preferences/preferences.ftl :: preferences-default-zoom-label.label` |
| reload | Neu laden | | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | Drucken | | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | Übersetzen | | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | Zwischenablage | f | | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label` |
| folder | Ordner | m, Pl. Ordner | "Neuer Ordner", "In Ordner anzeigen" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | Trennlinie | f | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | Tab-Gruppe | f, Pl. Tab-Gruppen | Sval's "group" alone is "Gruppe" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view | Geteilte Ansicht (Mozilla's) | f | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| inactive tabs | Inaktive Tabs | | Use "inaktiv" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | Kürzlich geschlossene Tabs | | "Reopen Last Closed Tab" is "Zuletzt geschlossenen Tab wiederherstellen" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Tab stummschalten, Stummschaltung für Tab aufheben; for media "Ton aus", "Ton an" | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label`; `toolkit/toolkit/global/videocontrols.ftl :: videocontrols-mute-button.aria-label` |
| play, pause (media) | Abspielen, Anhalten | | A download pauses with "Pause" and resumes with "Fortsetzen" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`, `main-context-menu-media-pause.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | Standardbrowser | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | Zertifikat | n, Pl. Zertifikate | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode | Nur-HTTPS-Modus | m | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS über HTTPS | | Sval's "Secure DNS" is "Sicheres DNS" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message` |
| proxy | Proxy | m | | `browser/browser/preferences/connection.ftl :: connection-proxy-https` |
| deceptive site, malware | betrügerische Website, Schadsoftware | | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label`; `browser/browser/safebrowsing/blockedSite.ftl :: safeb-blocked-harmful-page-title` |
| Global Privacy Control, Do Not Track | unchanged | | | `browser/browser/preferences/preferences.ftl :: global-privacy-control-search`, `do-not-track-removal3.message` |
| hardware acceleration | Hardwarebeschleunigung | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| DRM | DRM-Kopierschutz | m | | `browser/browser/browserContext.ftl :: main-context-menu-eme-learn-more.label` |
| autoscrolling, smooth scrolling | automatischer Bildlauf, sanfter Bildlauf | m | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary | Rechtschreibung, Wörterbuch (Pl. Wörterbücher) | f, n | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-dictionary` |
| font | Schriftart | f, Pl. Schriftarten | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| language | Sprache | f, Pl. Sprachen | | `browser/browser/translations.ftl :: translations-settings-languages-column.label` |
| developer tools, Web Console | Entwicklerwerkzeuge, Web-Konsole | Pl., f | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source | Seitenquelltext | m | "Seitenquelltext anzeigen", "Untersuchen" for Inspect | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode, troubleshooting information | Fehlerbehebungsmodus, Informationen zur Fehlerbehebung | m, Pl. | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label`; `toolkit/toolkit/about/aboutSupport.ftl :: page-title` |
| update | Update | n, Pl. Updates | "Nach Updates suchen" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | Profil | n | | `toolkit/chrome/mozapps/profile/profileSelection.properties :: renameProfileTitle` |
| feedback | Feedback | n | | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | Ihre Organisation | f | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | KI | f | "KI-Modelle". So "AI app" is "KI-App", "AI assistant" is "KI-Assistent". | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| General, Help, About | Allgemein, Hilfe, Über { -brand-short-name } | | | `browser/browser/pageInfo.ftl :: general-tab.label`; `browser/browser/menubar.ftl :: menu-help.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | { -brand-short-name } beenden, { -brand-short-name } neu starten | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Gesamte Website vergessen… | | Sval's "Forget this site" is "Diese Website vergessen", "Forget { $site }?" is "{ $site } vergessen?" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage (of an extension) | Autor, Version, Zuletzt aktualisiert, Homepage | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | In privaten Fenstern ausführen | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | Hervorhebung (verb hervorheben), Kommentar (verb kommentieren) | f, m | | `toolkit/chrome/global/viewSource.properties :: context_highlightSyntax_label`; `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-comment-floating-button-label` |

### How Mozilla's German treats its own feature names

Checked in `toolkit/toolkit/branding/brandings.ftl` and the browser files,
as the model for section 3.

| Name | Mozilla's German | What it shows |
|---|---|---|
| Firefox View | Firefox View (`-firefoxview-brand-name`) | A branded feature keeps its English name. |
| Pocket, Relay | Pocket, Relay / Firefox Relay (`-pocket-brand-name`, `-relay-brand-short-name`) | Product names stay. |
| Firefox Home, Firefox Suggest | Firefox-Startseite, Firefox-Vorschläge (`-firefox-home-brand-name`, `-firefox-suggest-brand-name`) | A descriptive name is translated and hyphenated to the brand. |
| Picture-in-Picture | Bild-im-Bild (`pictureinpicture-player-title`) | A generic feature is translated. |
| Sync | "Synchronisation" as the feature, "Sync" in a short status: "Sync ist deaktiviert" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`) | Both forms exist. |
| Container Tabs | Tab-Umgebungen (`browser/browser/preferences/preferences.ftl :: browser-containers-enabled-2.label`) | A coined feature name was translated. Sval has no containers in its UI. |
| Split View | Geteilte Ansicht | Translated. |

The pattern: a name that works as a brand stays English, and a name that
describes what the feature does is translated.

## 3. Sval's own terms

Capitalise a kept name as the English does. Every kept name is a German
noun, so it is capitalised anyway. Kept English names take the genitive
"-s" only where it sounds natural ("des Workspace" and "des Workspaces" are
both correct: write "des Workspace"), and plural "-s".

| English | What it is | German | Gender, plural | How it compounds and declines | Reason |
|---|---|---|---|---|---|
| Workspace | A named set of tabs, groups and Splits that a window shows | **Workspace** | m, Pl. Workspaces | "dieser Workspace", "in diesem Workspace", "des Workspace", "in allen Workspaces". Compounds with a hyphen: "Workspace-Name", "Workspace-Farbe". "Untitled Workspace" is "Unbenannter Workspace". | The product's central name, about 270 times in the UI. "Arbeitsbereich" is the alternative: it is longer in a narrow panel and says "work" about a Workspace named Home. Mozilla keeps "Google Workspace" as is. |
| Workspace panel | The sidebar that lists the Workspace's tabs | **Workspace-Leiste** | f | "die Workspace-Leiste ausblenden", "in der Workspace-Leiste", "am Rand der Workspace-Leiste". "Panel" alone, as a place for the address bar, is "Workspace-Leiste" too. | "Sidebar" is taken by the sidebar beside the page, which Mozilla's German also calls Sidebar. "Leiste" matches Adressleiste and Symbolleiste. |
| Workspace switcher | The control at the top of the panel that moves between Workspaces | Workspace-Umschalter | m | "der Umschalter" on second mention | Mozilla writes "Umschalter für …" (`browser/browser/aiWindow.ftl :: toolbar-switcher-customizable-label-v2.label`). |
| strip (Workspace strip) | The switcher shown as a row of all Workspaces | Reihe (Workspace-Reihe) | f | "als Reihe anzeigen", "die Reihe ausblenden" | "Leiste" is the panel. A list row (a tab, a group, "rows of pins") is "Zeile". |
| Peek | The small window of its own that a link from another app opens in | Peek | m, Pl. Peeks | "in einem Peek öffnen", "Neues Peek-Fenster", "Privater Peek", "inaktive Peeks" | A brand-like name. "Vorschau" is taken by tab previews and the print preview. |
| Quick Peek | A link shown over the current tab, inside the window | Quick Peek | m, Pl. Quick Peeks | "Link in Quick Peek öffnen", "in einem Quick Peek". Never shorten to "Peek", and never use either as a verb. | Same. The two features must stay distinguishable. |
| Launcher | The box that searches, switches tabs and runs commands | Launcher | m | "den Launcher öffnen", "im Launcher", "Launcher-Abschnitte" | Common in German software, and it names the feature in the docs. |
| Sval Commands | The Launcher's commands | { -brand-short-name }-Befehle | Pl. | "Befehl" (m) for a command | Descriptive. |
| Markup | The mode that adds to-dos, comments and highlights to a page | **Markup** | n, no plural | "Markup erstellen", "Markup beenden", "Markup-Sidebar". The verb "mark up" becomes a phrase with the noun: "Auf dieser Seite ist kein Markup möglich". | A feature name. "Anmerkungen" is the alternative, and would make Markup Notes "Anmerkungen" too. |
| Markup Note, note | One to-do, comment or highlight pinned to a page | Markup-Notiz; Notiz | f, Pl. Markup-Notizen | "{ $count } Markup-Notizen", "Alle Markup-Notizen öffnen" | Follows Markup. |
| to-do, comment, highlight | The three kinds of note | To-do, Kommentar, Hervorhebung | n Pl. To-dos; m Pl. Kommentare; f Pl. Hervorhebungen | "Erledigte To-dos", "Als erledigt markieren", "Wieder öffnen" | Duden spells "To-do". |
| Text, Element, Page (Markup tools) | The tools that add a note to words, a part of the page, or the page | Text, Element, Seite | | | |
| Colorshift | A saved change to one site's colors, theme and font | Colorshift | m, Pl. Colorshifts | "Diese Website hat einen Colorshift", "Noch kein Colorshift". The verb "Colorshift this site" is "Colorshift für diese Website…". | A coined name with no German equivalent. |
| Split | Several tabs shown side by side as one row of the Workspace | **Split** | m, Pl. Splits | "Split erstellen…", "Zum Split hinzufügen", "im Split", "Split trennen" for Separate. The verb "split" is "teilen". | Short, and consistent with the other kept names. Mozilla's own split view is "Geteilte Ansicht": choose that for full agreement with Mozilla, at the cost of declining it in every message ("zur geteilten Ansicht hinzufügen"). |
| Split View | The Split as the toolbar and a screen reader name it | Split-Ansicht | f | "Split-Ansicht: { $titles }" | Follows Split. |
| pane | One page's part of a Split | Bereich | m, Pl. Bereiche | "Bereich nach links verschieben", "Bereiche tauschen" | |
| pin (noun), Pins | A site kept above the tabs, one click away | Pin, Pins | m, Pl. Pins | "Pin umbenennen", "Zu Pin { $number } gehen", "Unbenannter Pin". Verbs from Mozilla: "anheften", "ablösen". "Pin to This Workspace" is "An diesen Workspace anheften". | Mozilla has the verbs and no noun. "Pin" is short and understood. The security key's code is "PIN", all capitals. |
| pin folder | A folder in the row of pins | Pin-Ordner | m, Pl. Pin-Ordner | "Neuer Pin-Ordner…" | |
| saved page (of a pin) | The page a pin goes back to | gespeicherte Seite | f | "Zurück zur gespeicherten Seite" | |
| Favorites, favorite | Sval's bookmarks | **Favoriten, Favorit** | m, Pl. Favoriten | "Zu Favoriten hinzufügen", "Aus Favoriten entfernen", "Favoriten verwalten…", "{ $count } Favoriten". See section 4. | Mirrors the English choice of Favorites over Bookmarks. Mozilla already uses "Favoriten" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | The menu at the top of the Workspace panel that holds Favorites | Favoriten-Menü | n | "im Favoriten-Menü" | As Mozilla's "Lesezeichen-Menü". |
| Manage Favorites | The view that moves, renames and deletes Favorites | Favoriten verwalten | | | As "Lesezeichen verwalten" (`browser/browser/places.ftl :: places-manage-bookmarks.label`). |
| Crosslink Sync | Direct sync between devices on the same or a private network | Crosslink Sync | no article | "Crosslink Sync aktivieren", "mit Crosslink Sync". Where grammar needs a gender: "die Funktion Crosslink Sync". | A brand name. |
| sync (Sval's) | Syncing Workspaces through a folder the user picks | Synchronisation; synchronisieren | f | "Synchronisation und Geräte", "Wird synchronisiert…", "Jetzt synchronisieren", "Synchronisation beenden" for Stop syncing. Status lines: "Synchronisiert vor { $count } Minuten". | Mozilla's words. |
| sync folder, shared folder | The folder every device reads and writes | **Sync-Ordner** | m | "den Sync-Ordner wählen", "im Sync-Ordner". "The folder your devices share" is "der Ordner, den Ihre Geräte gemeinsam nutzen". | "Synchronisationsordner" is too long for the panel's footer. Mozilla writes "Sync" in short statuses. |
| sync key | The key that unlocks the synced Workspaces | Sync-Schlüssel | m | "Sync-Schlüssel sichern", "einen neuen Sync-Schlüssel" | Follows Sync-Ordner. |
| backup key | The sync key in the 52-character form the user saves | Backup-Schlüssel | m | "Backup-Schlüssel eingeben" | Mozilla has "Lesezeichen-Backup". |
| backup (of the Workspaces) | A daily copy of the Workspaces on this device | Sicherung | f, Pl. Sicherungen | "Aus Sicherung wiederherstellen…", "Sicherung vom". The verb is "sichern". | Mozilla: "Sicherungsdatei" (`browser/browser/backupSettings.ftl :: backup-file-path-label`), "Sichern…" (`browser/browser/places.ftl :: places-cmd-backup.label`). |
| code (Add a device) | The one-time code a new device types | Code | m, Pl. Codes | "Code eingeben…", "Einmalcode" for One-time code | |
| fingerprint (of the sync key) | Letters that tell one key from another | Fingerabdruck | m | | Mozilla's word for a certificate's. |
| Isolated Workspace | A Workspace with sign-ins and cookies of its own | isolierter Workspace | m | The adjective declines and is lowercase inside a sentence: "ein isolierter Workspace", "in einem isolierten Workspace", "Isolierte Workspaces". The tag "Isolated" is "Isoliert". "Isolate Tab…" is "Tab isolieren…", "Stop isolating" is "Isolierung aufheben". | An adjective and a noun can't be kept as a fixed capitalised pair in German. |
| shared (Workspace), shared cookie jar | A Workspace that uses the common sign-ins, and that store | gemeinsam genutzter Workspace; Gemeinsamer Cookie-Speicher | m; m | | |
| sign-ins | Being signed in to sites, as a Workspace or tab holds it | Anmeldungen | f Pl., singular Anmeldung | "eigene Anmeldungen", "Ihre Anmeldungen aus anderen Workspaces". "Signed out" is "Abgemeldet". | "Zugangsdaten" is Mozilla's word for saved logins, which Sval doesn't keep. |
| agent | An AI app's session that drives Sval | **Agent** | m, Pl. Agenten | Weak noun: every form but the nominative singular ends in "-en": "den Agenten stoppen", "dem Agenten erlauben", "des Agenten". First mention in a section: "KI-Agent". "Agent „{ $agent }“ möchte …" keeps the nominative. | The word the AI apps themselves use in German. |
| agent Workspace | A Workspace an agent works in | Agenten-Workspace | m, Pl. Agenten-Workspaces | | |
| agent access | The switch that lets AI agents use Sval | Agentenzugriff | m | "Agentenzugriff über Tailscale" | |
| pair, unpair, paired | Linking an agent to Sval | koppeln, Kopplung aufheben, gekoppelt | | "Agent „{ $agent }“ mit { -brand-short-name } koppeln?", "Gekoppelte Agenten" | The usual German for pairing devices. |
| take control, give back, hand over | Passing a Workspace or tab between user and agent | Steuerung übernehmen, Workspace zurückgeben, Übergeben | | "{ $agent } steuert diesen Workspace" | |
| site tools | Actions a site offers to agents | Website-Tools | n Pl. | "Tools von { $site }" | "Tool" is established. "Werkzeuge" would collide with Entwicklerwerkzeuge. |
| rule, site rule | A saved answer for one site | Regel, Website-Regel | f, Pl. Regeln | | |
| Open pages, Make changes | The two per-site agent settings | Seiten öffnen, Änderungen vornehmen | | | |
| tailnet | Tailscale's private network | Tailnet | n | "in Ihrem Tailnet" | Tailscale's own word. |
| Battery Saver | The mode that draws fewer frames and slows background tabs | **Energiesparmodus** | m | "Energiesparmodus aktivieren", "Der Energiesparmodus ist aktiviert" | Descriptive, like Picture-in-Picture, so translated. |
| Archive, archived tabs, Never Archive | Sval moves idle tabs out of the Workspace into History | archivieren; Archivierte Tabs; Nie archivieren; menu item "Archiv" | n (Archiv) | "Tab archivieren", "Inaktive Tabs archivieren" | |
| idle (tab, Peek) | Not used for a set time | inaktiv | | "Ein Tab ist inaktiv nach" | Mozilla's "Inaktive Tabs". |
| sleep, awake (tab) | A sleeping tab has given back its memory | Ruhezustand; wach | m | "In den Ruhezustand versetzen", "Wach halten", "Tab im Ruhezustand" | Mozilla has only "Tabs entladen" in about:processes, which is not Sval's term. |
| Satellite Feed | A group that fills itself with a tab per post, pull request or issue | **Satelliten-Feed** | m, Pl. Satelliten-Feeds | "Neuer Satelliten-Feed" | Two English nouns need a hyphen in German, and "Satelliten-" reads naturally. "Satellite Feed" unchanged is the alternative. |
| feed, post | An RSS feed and its items | Feed, Beitrag | m Pl. Feeds; m Pl. Beiträge | "Feed-Adresse" | |
| pull request, merge request, issue | The services' own words | unchanged | | | Service terms. |
| Snip | Removes part of the open page until reload | **Snip** as the tool's name, "wegschneiden" as the verb | no article | "Snip…", "Klicken Sie auf das, was Sie wegschneiden möchten", "Weggeschnitten." | "Ausschneiden" is Cut. The name stays so the button and the docs match. |
| Remove from this site | Removes part of a site on every visit, as a rule | Von dieser Website entfernen | | "Von { $site } entfernen" | |
| element, removed elements | A part of a page | Element, Entfernte Elemente | n, Pl. Elemente | "Regel für entfernte Elemente", "Entfernungsregeln" for removal rules | |
| Identify as Chrome | Tells a site the browser is Chrome | Als Chrome ausgeben | | | |
| Copy Clean Address, clean address | The page's address without tracking parameters | Bereinigte Adresse kopieren, bereinigte Adresse | f | "Bereinigte Adresse kopiert" | |
| tracking parameters | Codes sites add to links | Tracking-Parameter | m Pl. | | As Mozilla's "Tracking-Schutz". |
| Sval Card, card | The memento card with the user's years and counts | { -brand-short-name }-Karte | f | "Ihre { -brand-short-name }-Karte", "Arc-Karte" | As Mozilla's "{ -brand-short-name }-Sidebar" (`browser/browser/featureCallout.ftl :: sidebar-callout-survey-productive-question`). |
| device card, Sync card | A device's box, and sync's box, in Settings › Sync and devices (words from the comments) | Karte | f | | Only if a message needs the word. |
| Your devices, This device's name | The list of syncing devices | Ihre Geräte, Name dieses Geräts | | | |
| Zero-G | The layout that floats the address bar over the page | Zero-G | no article | "Zero-G aktivieren", "Zero-G beenden" | Brand name. |
| Link Docking, dock | Rules that send a site's links from other apps to a Workspace | Link-Docking; andocken | n | "Regel hinzufügen, um Links einer Website in einem Workspace anzudocken" | Kept, with the hyphen German needs. |
| Home (Sval Home) | The page a new tab shows | { -brand-short-name }-Startseite | f | | Mozilla's "Firefox-Startseite". |
| protections | Blocking and fingerprinting protection, for a site | Schutzmaßnahmen | f Pl. | "Schutzmaßnahmen für diese Website", "Alle Schutzmaßnahmen aktiviert" | Mozilla: "Stärkere Schutzmaßnahmen" (`browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description`). |
| blocking; No, Balanced, Strict Blocking; Custom | Ad and tracker blocking and its levels | Blockierung; Keine Blockierung, Ausgewogene Blockierung, Strenge Blockierung; Benutzerdefiniert | f | "Blocking level" is "Blockierungsstufe" | "Streng" and "Benutzerdefiniert" are Mozilla's (`preferences-etp-level-strict.label`, `preferences-contrast-control-custom.label`). |
| filter list, My filters | Lists of what to block, and the user's own rules | Filterliste, Meine Filter | f Pl. Filterlisten; Pl. | | |
| trusted scriptlets | uBlock Origin's term | vertrauenswürdige Scriptlets | n Pl. | | |
| allowed domains | Domains blocking lets through | Erlaubte Domains | f Pl. | | |
| fingerprinting exception | A protection lifted for one site | Fingerprinting-Ausnahme | f, Pl. -n | | Mozilla: "Ausnahmen". |
| notices | The toolbar's list of what Sval says about itself | Hinweise | m Pl. | | |
| prompt | A question Sval shows | Abfrage | f | | |
| choices (for a site) | What the user set for a site | Einstellungen | | "Einstellungen für { $site } entfernen" | "Auswahl" has no usable plural. |
| Drafts | Closed pages that held typed text | Entwürfe | m Pl. | | |
| share (SMB) | A folder a server offers | Freigabe | f | | |
| keyring, Keychain, Credential Manager | The system's secret store | The name each system shows in German. Look each one up in the system: macOS and GNOME show "Schlüsselbund", Windows "Anmeldeinformationsverwaltung". | m; f | | Not checked against the systems. |
| release candidate | A pre-release build | Release Candidate | m | | Usual in German. |
| Privacy Pass, Session Link | Kagi's names | unchanged | | | The comments say so. |

## 4. Favorites and Mozilla's "Lesezeichen"

- Sval's English calls its own bookmarks Favorites, and the German calls
  them **Favoriten**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **Lesezeichen**:
  "Lesezeichen in Favoriten" for "Bookmarks into Favorites",
  "Lesezeichendatei importieren…".
- The places Firefox built and Sval left alone still say "Lesezeichen" in
  German, as they say "Bookmarks" in English. Favoriten and Lesezeichen are
  the same objects there. Don't explain this in the UI, and don't write
  "Favoriten (Lesezeichen)".
- A bookmarklet is "Bookmarklet" (n).

## 5. Recurring phrases

| English | German | Citation |
|---|---|---|
| on this device | auf diesem Gerät | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| this device | dieses Gerät | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| on your other devices / your other devices | auf Ihren anderen Geräten / Ihre anderen Geräte | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| on all your devices / every device | auf allen Ihren Geräten / jedes Gerät | Sval |
| another device | ein anderes Gerät | Sval |
| Learn more | Weitere Informationen | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| More information | Weitere Informationen | `toolkit/toolkit/about/aboutCompat.ftl :: label-more-information` |
| Try again / Try Again | Erneut versuchen | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "… und versuchen Sie es erneut." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now / Not Now | Nicht jetzt | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow | Erlauben | `browser/browser/preferences/permissions.ftl :: permissions-allow.label` |
| Don't Allow | Nicht erlauben | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label` |
| Deny | Ablehnen | Sval. Mozilla has no "Deny" button. |
| Always allow | Immer erlauben | "immer erlauben" in `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember` |
| Always deny | Immer ablehnen | Sval |
| Never Allow | Nie erlauben | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-never-allow.label` |
| Allow Once | Einmal erlauben | Sval |
| Allow for this visit | Für diesen Besuch erlauben | Sval |
| Block | Blockieren | `browser/browser/preferences/permissions.ftl :: permissions-block.label` |
| Allowed / Blocked | Erlaubt / Blockiert | `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Fragen / Immer fragen / Erst fragen | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember (an answer) | merken | "Entscheidung merken" in `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel | Abbrechen | `browser/browser/browser.ftl :: bookmark-panel-cancel.label` |
| OK | OK | `toolkit/chrome/global/dialog.properties :: button-accept` |
| Done | Fertig | `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Save | Speichern | `browser/browser/browser.ftl :: bookmark-panel-save-button.label` |
| Close | Schließen | `browser/browser/browser.ftl :: qrcode-close-button.aria-label` |
| Dismiss | Schließen | Mozilla's "Ignorieren" (`browser/browser/appMenuNotifications.ftl :: appmenu-update-available2.secondarybuttonlabel`) fits an update prompt. Sval's Dismiss closes a notice. |
| Remove | Entfernen | `browser/browser/preferences/applicationManager.ftl :: app-manager-remove.label` |
| Delete | Löschen | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | Löschen ("Leeren" for a list or a field) | `browser/browser/sanitize.ftl :: sanitize-button-ok2.label`; `toolkit/toolkit/about/url-classifier.ftl :: url-classifier-cache-clear-btn` |
| Forget | Vergessen | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add | Hinzufügen | `browser/browser/addonNotifications.ftl :: addon-install-accept-button.label` |
| Edit / Edit… | Bearbeiten / Bearbeiten… | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Rename | Umbenennen | "Profil umbenennen" in `toolkit/chrome/mozapps/profile/profileSelection.properties :: renameProfileTitle` |
| Change… | Ändern… | Sval |
| Choose… / Choose | Wählen… / Wählen | `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open | Öffnen | `browser/browser/places.ftl :: places-open.label` |
| Open in New Tab / New Window / Private Window | In neuem Tab öffnen / In neuem Fenster öffnen / In neuem privaten Fenster öffnen | `browser/browser/places.ftl :: places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Open All | Alle öffnen | "Alle in Tabs öffnen" in `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back | Zurück | `browser/browser/customkeys.ftl :: customkeys-nav-back` |
| Continue / Next | Weiter | `browser/browser/sync.ftl :: sync-setup-verify-continue`; `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label` |
| Skip | Überspringen | `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Rückgängig / Wiederherstellen | `browser/browser/customizeMode.ftl :: customize-mode-undo-cmd.label`; `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| "You can't undo …" | "… kann nicht rückgängig gemacht werden." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste | Ausschneiden / Kopieren / Einfügen | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label`, `text-action-paste.label`; `browser/browser/browser.ftl :: qrcode-copy-button.label` |
| Copied | Kopiert | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Select All / Deselect all | Alles auswählen / Auswahl aufheben | `browser/browser/pageInfo.ftl :: menu-select-all.label`; Sval |
| Show / Hide | Anzeigen / Ausblenden | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-showmore.label`; `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Show { $count } more | { $count } weitere anzeigen | "Weitere Tabs anzeigen", same id |
| Search | Suchen | `browser/browser/browser.ftl :: navbar-search.title` |
| Sign In / Sign out | Anmelden / Abmelden | `browser/browser/appmenu.ftl :: appmenu-fxa-signed-in-label`; `browser/browser/sync.ftl :: fxa-signout-dialog2-button` |
| Turn on / Turn Off | Aktivieren / Deaktivieren | `browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync-new`; `browser/browser/preferences/permissions.ftl :: permissions-button-off.label` |
| On / Off (a value) | Ein / Aus | `toolkit/toolkit/about/aboutAddons.ftl :: detail-update-automatic.label`; `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label` |
| "X is on" / "X is off" | "X ist aktiviert" / "X ist deaktiviert" | `browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title` |
| Default | Standard | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label` |
| Custom | Benutzerdefiniert | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-custom.label` |
| Always / Never | Immer / Nie | "Nie erlauben", above |
| None | Keine (Keiner, Keines by the noun meant) | `browser/browser/preferences/fonts.ftl :: fonts-minsize-none.label` |
| Yes / No | Ja / Nein | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label`, `webext-default-search-no.label` |
| Reset | Zurücksetzen | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Restore | Wiederherstellen | "Diesen Tab wiederherstellen" in `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button` |
| Restart | Neu starten | `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Import / Export… | Importieren / Exportieren… | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-export` |
| Send | Senden | `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… | Wird geladen… | `toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading` |
| Syncing… | Wird synchronisiert… | `browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label` |
| Show in Folder | In Ordner anzeigen | `browser/browser/places.ftl :: places-show-in-folder.label` |
| New Folder | Neuer Ordner | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label` |
| Sort by Name | Sortieren nach Name | `browser/browser/places.ftl :: places-view-sortby-name.label` |
| this site / on this site | diese Website / auf dieser Website | `browser/browser/addonNotifications.ftl :: site-permission-install-first-prompt-midi-message` |
| every site / on every site | jede Website / auf jeder Website | Sval |
| all sites | alle Websites | Sval |
| the whole site | die gesamte Website | "Gesamte Website vergessen…", above |
| for { $site } / on { $site } | für { $site } / auf { $site } | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-list`; `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| this page / on this page | diese Seite / auf dieser Seite | "Diese Seite drucken…" in `browser/browser/browser.ftl :: navbar-print.tooltiptext` |
| in private windows | in privaten Fenstern | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| this Workspace / in every Workspace / All Workspaces | dieser Workspace / in jedem Workspace / Alle Workspaces | Sval |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } konnte … nicht …" | rule 7 |
| Check your internet connection | Überprüfen Sie Ihre Internetverbindung | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Es trat ein Problem auf. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | Unbenannter/Unbenannte/Unbenanntes … | "Unbenannte Seite:" in `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | vor { $count } Minuten | "Aktualisiert vor { $minutes } Minuten" in `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Heute / Gestern | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | und { $count } weitere | Sval |
| Welcome to { -brand-short-name } | Willkommen bei { -brand-short-name } | Sval |
| Send Feedback… | Feedback senden… | "Feedback senden…" in `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |
| Send Report… | Bericht senden… | "Berichte … senden" in `browser/browser/aboutTabCrashed.ftl :: crashed-request-auto-submit-title` |

**The kind of device.** Write "dieses Gerät", "ein anderes Gerät", "Ihre
anderen Geräte". Never write "Computer", "Rechner", "Handy", "Telefon" or
"Tablet". A platform's name stays only where the English names something of
the platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for German

### What stays exactly as it is

- **Message ids, attribute names** (`.label`, `.aria-label`,
  `.placeholder`…), and the file's comments' structure. Translate values
  only. A translated file may drop the comments or keep them in English.
- **Variables** `{ $name }`: never renamed, translated or dropped. Every
  variable in the English appears in the German, unless a plural variant
  writes the number as a word.
- **Selector keys**: `[one]`, `*[other]`, `[0]`, `[1]`…`[10]`, `[macosx]`,
  `[win]`, `[macos]`, `[allow]`, `[deny]`, `[ask]`, `[on]`, `[off]`,
  `[video]`, `[exact]`, `[Setup]` and the rest. Translate the text after
  the key, never the key. Keep the `*` on the default variant.
- **Terms and message references**: `{ -brand-short-name }`,
  `{ settings-blocking-trust-warning }` and the like.
- **Functions**: `PLATFORM()`.
- **Literals**: `{ " " }` (a kept trailing space, as in `feeds-about`) and
  `{ "" }`.
- **Markup**: `<kbd>{ $key }</kbd>` in `launcher-tour-tip`. Keep the tag
  and translate around it. Sval's files hold no other tags and no
  placeholder characters such as U+FFFC: don't add any.
- **Separators** " · " and "›", and symbols such as ⋮ ⋯ ☰ ⌘ ⌥.
- **Product, company and service names**: Sval, Mozilla, Arc, Chrome,
  Edge, Safari, Firefox, Zen, Brave, Vivaldi, Opera, Dia, Kagi, Tailscale,
  Claude Code, Claude Desktop, ChatGPT, Codex, Cursor, Mistral Vibe,
  1Password, Bitwarden, Dropbox, OneDrive, iCloud Drive, GitHub, GitLab,
  Forgejo, Reddit, Bluesky, uBlock Origin, Have I Been Pwned, Omarchy,
  GNOME, Rosetta, Widevine, WebDriver.
- **Technical tokens**: MCP, JSON, HTML, CSV, RSS, SMB, DNS, HTTPS, DRM,
  PDF, WebGL, WebGPU, WebRTC, Canvas, UTC, `about:config`, `about:support`,
  `about:logins`, `sval-mcp`, `mcp.json`, `config.toml`, hosts such as
  `feedback.sval.app`, example sites and addresses (`example.com`,
  `192.168.1.7`, `K7Q4-8MTZ-3RJW`), filter syntax, a service's search terms
  and token scopes (`is:issue`, `read:issue`, `read_api`), and the pref
  example `browser.startup.page = 3`.

### What is translated though it looks fixed

- **Access keys** (`…-accesskey = W`): pick a letter that occurs in the
  German label, unique within its menu. The three answers of
  `site-media-ask-*` need three different letters.
- **Search keywords** (`…-keywords`, the Launcher's `…-synonyms`): they are
  matched, never shown. Write the German words a user would type, in
  lowercase, and keep the English ones a German user also types ("pdf",
  "url", "tab", "dark mode", "incognito"). Include the kept feature name and
  its German near-synonyms: "workspace, arbeitsbereich", "favoriten,
  lesezeichen".
- **Sample content** in first run's pictures: localise freely, as the
  comments say. Keep `first-run-scene-launcher-query` inside the titles and
  suggestions it must match.
- **Key names** written into a message: "Space" is "Leertaste", "Esc" stays,
  "Arrow keys" is "Pfeiltasten", "Menu key" is "Menütaste".

### Plurals

German has two plural categories, `one` and `other`. Zero takes `other`.

    some-tab-count =
        { $count ->
            [one] { $count } Tab
           *[other] { $count } Tabs
        }

- Keep every numeric key the English has (`[0]`, `[1]`…): they match the
  exact number before the category.
- The noun's case can differ by sentence: "vor { $count } Tagen" (dative
  plural with -n), "{ $count } Tage". Check each sentence.
- Adjectives and participles agree with the number: "{ $count } Tab
  geschlossen" / "{ $count } Tabs geschlossen", "{ $count } entferntes
  Element" / "{ $count } entfernte Elemente".
- Where the English `[one]` variant writes "this tab" without the number,
  the German may do the same.
- A message with two selectors (`{ $tabs }` and `{ $groups }`) needs each
  noun to agree with its own number. Write all the variants out, as the
  English does.

### Gender, case and inserted variables

A variable's text can't be declined, and its gender is unknown. Build the
sentence so the variable needs neither.

- **Put a generic noun in front** and decline the noun: "den Workspace
  „{ $name }“ löschen?", "die Gruppe „{ $name }“", "die Erweiterung
  { $name }", "der Agent „{ $agent }“", "die Website { $site }". A user's
  name for a Workspace, group, pin or folder goes in „…“ wherever the
  English quotes it.
- **A site, a host or an app name stands without an article**, after a
  preposition or as the subject: "auf { $site }", "für { $site }", "von
  { $site }", "{ $site } möchte ein Video abspielen."
- **No genitive on a variable.** "{ $site }'s tools" is "Tools von
  { $site }", "{ $browser }'s history" is "Chronik von { $browser }",
  "{ $agent }'s Workspace" is "Workspace von { $agent }".
- **No compound from a variable** unless a hyphen makes it readable:
  "{ $scheme }-Links" is Mozilla's own pattern
  (`toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`).
  "{ $name } Workspace" (`peek-workspace-title`) becomes "Workspace
  „{ $name }“", and the messages that take it as `$workspace` are written to
  fit: "In { $workspace } öffnen".
- **Pronouns that would need the variable's gender are replaced by the
  noun**: "Its connection is closed" is "Die Verbindung des Agenten ist
  geschlossen", never "Seine/Ihre".
- **Lists built from a variable** ("{ $names } has / have saved passwords"):
  the verb agrees through the `$count` selector the English already has.
- **Sentence fragments joined in code** (`agents-rule-can-*`,
  `extensions-menu-access-*`, the `-first` and `-later` pairs,
  `site-scope-kind-*`): translate each fragment so it fits its frame. For
  "The agent can { $can }." write the frame as "Der Agent darf { $can }."
  and each fragment as an infinitive phrase with the verb last: "Seiten der
  Website öffnen", "Dateien herunterladen". The frame with both lists is
  "Der Agent darf { $can }, aber nicht { $cannot }." A `-first` and
  `-later` pair differs in English by a capital letter: in German a noun
  keeps its capital in both, an adjective or verb form takes it only in
  `-first`.
- **Color names** have two sets in `common.ftl`: standing alone ("Rot") and
  inside a sentence ("rot").
- **A status word that describes a variable** ("Isolated", "Blocked") is the
  uninflected form: "Isoliert", "Blockiert".

### The brand

`{ -brand-short-name }` is "Sval". It takes no article and no ending:

- "{ -brand-short-name } kann Ihre Änderungen nicht speichern"
- Genitive with "von": "die Einstellungen von { -brand-short-name }", as
  Mozilla writes "beim Beenden von { -brand-short-name }"
  (`browser/browser/policies/policies-descriptions.ftl :: policy-ClearOnShutdown`).
  Never "{ -brand-short-name }s".
- Compounds with a hyphen: "{ -brand-short-name }-Karte",
  "{ -brand-short-name }-Startseite", "{ -brand-short-name }-Befehle",
  "{ -brand-short-name }-Dokumentation".
- "Welcome to { -brand-short-name }" is "Willkommen bei
  { -brand-short-name }". "About { -brand-short-name }" is "Über
  { -brand-short-name }" (`browser/browser/appmenu.ftl :: appmenu-about.label`).
- `l10n/de/brand.ftl` repeats the English values unchanged.

### Length

German runs about a third longer than English. The Workspace panel's rows,
its footer's sync status, menu items and the address bar's buttons are
narrow. Prefer the shorter of two correct wordings there, drop the article
in labels ("Tab schließen", never "Den Tab schließen"), and never
abbreviate a word to make it fit.
