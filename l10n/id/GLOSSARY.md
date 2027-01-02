# Indonesian glossary and style sheet

Rules and terms for translating Sval's UI into Indonesian (`id`). Indonesian
Sval shows Mozilla's Indonesian for every Firefox message Sval left alone, so
Sval's own Indonesian uses Mozilla's words and register. A citation is a file
under Mozilla's `firefox-l10n/id/` and a message id, as `file :: id`. "Sval"
in a citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Indonesian keeps the short, direct sentences
and takes Mozilla's polite address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "Anda"**, capitalised. Never "kamu", "kau" or "-mu". Mozilla's browser files hold "Anda" in more than 800 lines and "kamu" in none. Drop "Anda" where the sentence is clear without it: Indonesian repeats the pronoun less than English repeats "you/your". | "Ingin melihat tab dari perangkat Anda yang lain di sini?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`); "Periksa sambungan internet Anda dan coba lagi." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is the bare imperative verb, verb first.** No "Anda", no "-lah", no "Silakan". | "Tutup Tab" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Buka Tautan di Tab Baru" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Gunakan akselerasi perangkat keras jika tersedia" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a sentence is the same bare imperative.** | "Klik Aktifkan dan coba lagi." (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`); "Aktifkan sinkronisasi tab untuk melihat daftar tab dari perangkat Anda lainnya." (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 4 | **Capitalisation follows the English message.** Where the English label is in Title Case (menu items, commands), write Indonesian Title Case as Mozilla's menus do, with "di", "ke", "dari", "dan", "yang", "untuk", "dengan", "sebagai" lowercase. Where the English is sentence case (settings, descriptions, buttons in dialogs), write sentence case. | Title: "Jendela Mode Pribadi Baru" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`), "Tab yang Baru Saja Ditutup" (`menu-history-undo-menu.label`). Sentence: "Grup tab" (`browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`), "Jangan sekarang" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary`) |
| 5 | **A question in a dialog title stays a question**, verb first with "?". No "Apakah Anda yakin" where the English has no "Are you sure". | "Izinkan { $host } untuk memasang pengaya?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "Jadikan { -brand-short-name } peramban baku Anda?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`) |
| 6 | **Something in progress is the "me-" verb with "…".** | "Memuat…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "Menyinkronkan…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Memulai ulang…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "tidak dapat …"**, with the thing or Sval as subject. | "{ $addonName } tidak dapat dipasang karena { -brand-short-name } tidak dapat mengubah berkas yang dibutuhkan." (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`); "Tidak dapat memuat bahasa." (`browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "Cetak…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Temukan di Laman…" (`menu-edit-find-in-page.label`) |
| 9 | **Quotation marks are “…”**, as Sval's English and Mozilla's newer files. Inner quotes are ‘…’. | "Klik “Pulihkan data Anda”, lalu pilih berkas ini" (`browser/browser/backupSettings.ftl :: backup-file-moz-browser-restore-step-2-1`); "Tambahkan “{ $host }” sebagai aplikasi tautan { $protocol }?" (`browser/browser/webProtocolHandler.ftl :: protocolhandler-add-handler-message`) |
| 10 | **Key names stay as Mozilla writes them:** Ctrl, Shift, Alt, Enter, Esc, Tab, Backspace, Del, Home, joined with "+". Arrow keys are "tombol panah" ("Panah Atas"). Space is "Spasi". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_UP`, `VK_DELETE`, `VK_ESCAPE`; "Ctrl+Shift+1" (`browser/browser/appmenu.ftl :: profiler-popup-capture-shortcut`) |
| 11 | **Head noun first, modifier after.** "tab baru", "jendela pribadi", "folder sinkronisasi", "Workspace ini". A kept English name follows the same order: "panel Workspace", "jendela Peek", "catatan Markup". | "Tab Baru" (`browser/browser/menubar.ftl :: menu-file-new-tab.label`); "Bilah Alat Markah" (`browser/browser/browser.ftl :: bookmarks-toolbar.toolbarname`) |
| 12 | **No plural by doubling after a number or "semua", "beberapa", "banyak".** "{ $count } tab", "semua tab". Double a noun ("tab-tab") only when nothing else marks the plural and it matters. | "Daftar tab terbuka di semua peranti yang disinkronkan" (`browser/browser/preferences/preferences.ftl :: sync-engine-tabs.tooltiptext`) |
| 13 | **On and off are "Aktifkan/Nonaktifkan" for the action and "aktif/nonaktif" for the state.** A bare switch value is "Aktif"/"Nonaktif". | "Aktifkan Sinkronisasi…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "Nonaktifkan" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`); "Sinkronisasi nonaktif" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`) |
| 14 | **No "mohon", "silakan" or "harap"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 15 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Pengaturan › Sinkronisasi dan perangkat". A path through another product's menus uses the labels that product shows (see the comments in `export.ftl` and `import.ftl`). | Sval |
| 16 | **Loanwords Mozilla uses stay:** tab, folder, panel, menu, ekstensi, tema, sinkronisasi, edit, impor, ekspor, AI. Mozilla's Indonesian words stay too: laman, markah, kuki, tembolok, unduh, tautan, sandi, peramban, berkas, baku, sambungan, luring, daring, pengaya, papan klip, bilah. | see section 2 |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "itu/-nya/mereka" standing in for a device, folder, Workspace
or site where the reader could lose track ("-nya" is fine as the ordinary
possessive or definite marker right after its noun); one main idea per
sentence; no slogans; no em-dash asides; say what happens and stop. Prefer
active sentences with Sval or "Anda" as subject, and the passive "di-" only
where Indonesian uses it naturally ("Tab ditutup", "Disalin").

## 2. Firefox terms

| English | Indonesian | Note | Citation |
|---|---|---|---|
| tab | tab | "Tab Baru", "Tutup Tab", "Tab terbuka" | `browser/browser/menubar.ftl :: menu-file-new-tab.label`; `browser/browser/preferences/preferences.ftl :: sync-engine-tabs.label` |
| window | jendela | "Jendela Baru" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | jendela pribadi | "Jendela Pribadi Baru", "di jendela pribadi". Private browsing is "Penjelajahan Pribadi". | `browser/browser/downloads.ftl :: downloads-private-browsing-message`; `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| browser | peramban | "peramban baku", "peramban lain" | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt` |
| bookmark | markah | For another browser's bookmarks and a bookmarks file. Sval's own are Favorit (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| bookmarks file | berkas markah | "Impor Berkas Markah" | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Bilah Alat Markah, Menu Markah, Markah Lain | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle`, `BookmarksMenuFolderTitle`, `OtherBookmarksFolderTitle` |
| history | riwayat | "Bersihkan Riwayat Terakhir" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing and download history | riwayat penjelajahan dan unduhan | "browse" is "menjelajah" | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| download | unduhan; verb unduh | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | ekstensi | "Kelola Ekstensi", "Hapus Ekstensi" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| add-on | pengaya | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| install | pasang | "memasang pengaya", "terpasang" | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-header` |
| theme | tema | Light is "Terang", dark is "Gelap" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | kuki | "Kuki dan Data Situs" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | data situs | | same |
| cache | tembolok | "cached files and pages" is "berkas dan laman tersinggah" | `browser/browser/sanitize.ftl :: item-cache.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | info formulir tersimpan | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | pelacak | "memblokir pelacak" | `browser/browser/protections.ftl :: graph-private-window` |
| fingerprinter | pelacak sidik | Fingerprinting as the technique is "pelacakan sidik jari". Fingerprinting protection is "perlindungan sidik jari". A key's or certificate's fingerprint is "sidik jari". | `browser/browser/protections.ftl :: fingerprinter-tab-title`; `browser/browser/preferences/preferences.ftl :: content-blocking-rfp-incompatibility-warning` |
| ad | iklan | | `browser/browser/protections.ftl :: cookie-tab-content` |
| permission | izin | "Izin situs" | `browser/browser/preferences/permissions.ftl` |
| camera, microphone, location, notifications | kamera, mikrofon, lokasi, notifikasi | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` |
| autoplay | putar otomatis | Sval's "Video and audio" is "Video dan audio" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | pop-up | | `browser/browser/preferences/preferences.ftl` ("pop-up dan pengalihan pihak ketiga") |
| virtual reality | realitas virtual | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage (a site's) | penyimpanan | "Penyimpanan Persisten" | `browser/chrome/browser/sitePermissions.properties` |
| address bar | bilah alamat | | `browser/browser/featureCallout.ftl :: bookmarks-toolbar-callout-1-subtitle` |
| address (URL) | alamat | "Masukkan alamat". Never "URL" where the English says address. | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | mesin pencari | "Mesin pencari baku" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search (verb, noun) | cari; pencarian | "Cari", "saran pencarian" | `browser/browser/browser.ftl :: navbar-search.title` |
| keyword | kata kunci | | `browser/browser/search.ftl :: add-engine-keyword2` |
| password | sandi | Not "kata sandi" in labels; Mozilla has both and "sandi" is the commoner. | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | pengelola sandi | The outside app Sval hands passwords to (1Password, Bitwarden). | Sval, after "Pengelola Profil" (`browser/browser/linuxDesktopEntry.ftl :: desktop-action-open-profile-manager`) |
| sign in, sign out | masuk, keluar | | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`, `sync-sign-out2.label` |
| username | nama pengguna | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | kunci sandi | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | kunci keamanan | The code is "PIN". | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt` |
| sync (noun, verb) | sinkronisasi; sinkronkan | "Sinkronkan Sekarang", "Menyinkronkan…", "yang disinkronkan" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | perangkat | "di perangkat ini", "Kelola Perangkat…". Not "peranti", which Mozilla's older strings use. | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | pengaturan | One setting is "pengaturan" too. | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | pengaturan situs | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | situs; situs web | Sval's "site" is "situs", "website" is "situs web". | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label` |
| page | laman | "Laman Kosong". Never "halaman". | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label`; `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page, Home | beranda | Sval Home is "Beranda { -brand-short-name }". | `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | tautan | "Salin Tautan" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | sematkan, lepas sematan | "Sematkan Tab", "Lepas Sematan Tab", "Disematkan" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | pintasan papan ketik; pintasan | Keyboard is "papan ketik". | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | bilah alat | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | bilah samping | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu | menu | "menu konteks" | `toolkit/chrome/places/places.properties :: BookmarksMenuFolderTitle` |
| Picture-in-Picture | Gambar-dalam-Gambar | | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title` |
| Reader View | Tampilan Baca | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | layar penuh | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | tangkapan layar | "Buat Tangkapan Layar" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | perbesaran; Perbesar, Perkecil, Ukuran Asli | "Perbesaran baku" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`; `browser/browser/preferences/preferences.ftl :: preferences-default-zoom-label.label` |
| reload | muat ulang | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | cetak | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | terjemahkan | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | papan klip | | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label` |
| folder | folder | "Tampilkan di Folder" | `browser/browser/places.ftl :: places-show-in-folder.label` |
| file | berkas | "Berkas HTML" | `browser/browser/migrationWizard.ftl :: migration-wizard-migrator-display-name-file-bookmarks` |
| separator | pemisah | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | grup tab | Sval's "group" alone is "grup". An unnamed one is "Grup tanpa nama". | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`; `browser/browser/browser.ftl :: urlbar-result-action-tab-group-unnamed` |
| split view | tampilan terbelah (Mozilla's) | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| recently closed tabs | Tab yang Baru Saja Ditutup | "Reopen Last Closed Tab" is "Buka kembali Tab yang Terakhir Ditutup" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | bisukan, suarakan | "Bisukan Tab", "Suarakan Tab" | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label`, `tabbrowser-context-unmute-tab.label` |
| play, pause (media) | mainkan, tunda | A download pauses with "Jeda" and resumes with "Lanjutkan" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`, `main-context-menu-media-pause.label`; `browser/browser/downloads.ftl :: downloads-cmd-pause.label` |
| default | baku | "peramban baku", "mesin pencari baku" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| certificate | sertifikat | | `browser/browser/preferences/preferences.ftl` ("Tampilkan Sertifikat") |
| HTTPS-Only Mode | Mode Hanya HTTPS | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS melalui HTTPS | Sval's "Secure DNS" is "DNS aman" | `browser/browser/preferences/permissions.ftl :: permissions-exceptions-manage-doh-desc` |
| connection | sambungan | "sambungan internet", "sambungan aman", "tersambung" | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| proxy | proksi | | `browser/chrome/overrides/appstrings.properties :: proxyConnectFailure` |
| deceptive site, malware | situs tipuan, perangkat perusak | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label`; `browser/browser/downloads.ftl :: downloads-blocked-malware` |
| hardware acceleration | akselerasi perangkat keras | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| scrolling | penggeseran; geser | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label` |
| spelling, dictionary | ejaan, kamus | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label`; `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-dictionary` |
| font | fon | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| developer tools, Web Console | alat pengembang, Konsol Web | | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableDeveloperTools`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | kode sumber laman, Inspeksi | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode | Mode Pemecahan Masalah | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | pembaruan; perbarui | Mozilla's older "pemutakhiran" is not used. | `browser/browser/policies/policies-descriptions.ftl :: policy-OverridePostUpdatePage` |
| profile | profil | | `browser/browser/migrationWizard.ftl :: migration-no-permissions-message` |
| feedback | umpan balik | | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | organisasi Anda | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | AI | "aplikasi AI", "agen AI" | Mozilla's `browser/browser/aiWindow.ftl` writes "AI" throughout |
| offline, online | luring, daring | | `browser/chrome/overrides/appstrings.properties :: netOffline` |
| quit, restart | Keluar dari { -brand-short-name }, Mulai ulang { -brand-short-name } | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Lupakan Tentang Situs Ini… | Sval's "Forget this site" is "Lupakan situs ini", "Forget { $site }?" is "Lupakan { $site }?" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, last updated, homepage (of an extension) | Penyusun, Terakhir Diperbarui, Beranda | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | Jalankan di Jendela Pribadi | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | sorotan (verb sorot), komentar | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-find-highlight-checkbox` |

How Mozilla's Indonesian treats its own feature names
(`toolkit/toolkit/branding/brandings.ftl`): "Firefox View" stays, "Firefox
Home" is "Beranda Firefox", "Firefox Suggest" is "Saran Firefox",
Picture-in-Picture is "Gambar-dalam-Gambar". A name that works as a brand
stays English, and a name that describes what the feature does is translated,
with the brand after the noun.

## 3. Sval's own terms

A kept English name keeps its capital and takes no ending: no "-nya" glued
to it where a plain wording works, plural by context. The head noun comes
first: "panel Workspace", "jendela Peek".

| English | Indonesian | How it is used | Reason |
|---|---|---|---|
| Workspace | **Workspace** | "Workspace ini", "di Workspace ini", "semua Workspace", "nama Workspace", "warna Workspace". "Untitled Workspace" is "Workspace Tanpa Judul". | The product's central name. "Ruang kerja" is longer and Mozilla has no such term. |
| Workspace panel | panel Workspace | "sembunyikan panel Workspace", "di panel Workspace". "Panel" alone, as a place for the address bar, is "panel Workspace" too. | "Bilah samping" is the sidebar beside the page. |
| Workspace switcher | pengalih Workspace | | Descriptive. |
| strip (Workspace strip) | deretan (deretan Workspace) | "tampilkan sebagai deretan". A list row (a tab, a group, rows of pins) is "baris". | |
| Peek | Peek | "buka di Peek", "Jendela Peek Baru", "Peek pribadi", "Peek yang menganggur" | Brand-like name. "Pratinjau" is the print preview and tab previews. |
| Quick Peek | Quick Peek | "Buka Tautan di Quick Peek". Never shortened to "Peek", never a verb. | Same. The two features stay distinguishable. |
| Launcher | Launcher | "buka Launcher", "di Launcher" | Feature name. |
| Sval Commands | Perintah { -brand-short-name } | "perintah" for a command | Mozilla: "perintah menu" (`browser/browser/policies/policies-descriptions.ftl :: policy-DisableProfileImport`). |
| Markup | Markup | "Buat Markup", "Keluar dari Markup", "bilah samping Markup". The verb "mark up" becomes a phrase with the noun. | Feature name. |
| Markup Note, note | catatan Markup; catatan | "{ $count } catatan Markup" | Follows Markup. |
| to-do, comment, highlight | tugas, komentar, sorotan | "Tugas selesai", "Tandai selesai", "Buka kembali" | |
| Text, Element, Page (Markup tools) | Teks, Elemen, Laman | | |
| Colorshift | Colorshift, spelled as the English spells it | "Situs ini memiliki Colorshift" | Coined name. |
| Split | **Split** | "Buat Split…", "Tambahkan ke Split", "di Split", "Pisahkan Split" for Separate. The verb "split" is "belah" or a phrase with the noun. | Short, consistent with the other kept names. Mozilla's own split view is "Tampilan Terbelah". |
| Split View | Tampilan Split | | Follows Split. |
| pane | **bagian** | "Pindahkan bagian ke kiri", "Tukar bagian" | "Panel" is the Workspace panel. |
| pin (noun), Pins | **sematan** | "Ganti Nama Sematan", "Ke Sematan { $number }", "Sematan Tanpa Judul". Verbs from Mozilla: "sematkan", "lepas sematan". "Pin to This Workspace" is "Sematkan ke Workspace Ini". | Mozilla's own noun in "Lepas Sematan Tab". It can't be mistaken for a security key's PIN. |
| pin folder | folder sematan | "Folder Sematan Baru…" | |
| saved page (of a pin) | laman tersimpan | "Kembali ke laman tersimpan" | |
| Favorites, favorite | **Favorit** | "Tambahkan ke Favorit", "Hapus dari Favorit", "Kelola Favorit…", "{ $count } favorit". See section 4. | Mirrors the English choice. Mozilla uses "Favorit" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | menu Favorit | | As "Menu Markah". |
| Crosslink Sync | Crosslink Sync | "Aktifkan Crosslink Sync", "dengan Crosslink Sync" | Brand name. |
| sync folder, shared folder | folder sinkronisasi | "pilih folder sinkronisasi". "The folder your devices share" is "folder yang dipakai bersama oleh perangkat Anda". | |
| sync key | kunci sinkronisasi | | |
| backup key | kunci cadangan | | |
| backup (of the Workspaces) | cadangan; verb cadangkan | "Pulihkan dari Cadangan…" | Mozilla: "Buat Cadangan…" (`browser/browser/places.ftl :: places-cmd-backup.label`). |
| code (Add a device) | kode | "Masukkan kode…", "kode sekali pakai" | |
| fingerprint (of the sync key) | sidik jari | | Mozilla's word for a certificate's. |
| Isolated Workspace | Workspace terisolasi | The tag "Isolated" is "Terisolasi". "Isolate Tab…" is "Isolasi Tab…", "Stop isolating" is "Berhenti mengisolasi". | |
| shared (Workspace), shared cookie jar | Workspace bersama; penyimpanan kuki bersama | | |
| sign-ins | sesi masuk | "sesi masuk tersendiri", "sesi masuk Anda dari Workspace lain". "Signed out" is "Sudah keluar". | Mozilla's "info masuk" is saved logins, which Sval doesn't keep. |
| sign-in (kept for a server, a feed or a cloud service) | info masuk | "info masuk { $service }", "Hapus info masuk tersimpan" | Here the thing kept is the credential, which is what Mozilla's "info masuk" names. |
| agent | **agen** | "agen AI" at first mention in a section. "Agen “{ $agent }” ingin …" | The usual Indonesian word. |
| agent Workspace | Workspace agen | | |
| agent access | akses agen | | |
| pair, unpair, paired | sandingkan, lepas sandingan, tersanding | "Sandingkan agen “{ $agent }” dengan { -brand-short-name }?", "Agen tersanding" | The usual Indonesian for pairing devices. |
| take control, give back, hand over | ambil kendali, kembalikan, serahkan | "{ $agent } mengendalikan Workspace ini" | |
| site tools | alat situs | "alat dari { $site }" | |
| rule, site rule | aturan, aturan situs | | |
| Open pages, Make changes | Membuka laman, Membuat perubahan | | |
| tailnet | tailnet | | Tailscale's own word. |
| Battery Saver | Penghemat Baterai | "Aktifkan Penghemat Baterai" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | arsipkan; Tab Terarsip; Jangan Pernah Arsipkan; menu item "Arsip" | | |
| idle (tab, Peek) | menganggur | "Tab dianggap menganggur setelah" | Mozilla's "tab nonaktif" would read as "turned off" next to Sval's switches. |
| sleep, awake (tab) | tidur; terjaga | "Tidurkan Tab", "Biarkan Terjaga", "tab yang tidur" | Mozilla: "mode tidur" (`toolkit/toolkit/neterror/netError.ftl :: neterror-dns-not-found-system-sleep`). |
| Satellite Feed | Satellite Feed | "Satellite Feed Baru" | Kept as a feature name. |
| feed, post | feed, kiriman | "alamat feed" | |
| pull request, merge request, issue | unchanged | | Service terms. |
| Snip | **Snip** as the tool's name, "buang" as the verb | "Klik bagian yang ingin dibuang" | "Potong" is Cut. |
| Remove from this site | Hapus dari situs ini | | |
| element, removed elements | elemen, elemen yang dihapus | | |
| Identify as Chrome | Mengaku sebagai Chrome | | |
| Copy Clean Address, clean address | Salin Alamat Bersih, alamat bersih | | |
| tracking parameters | parameter pelacakan | | |
| Sval Card, card | Kartu { -brand-short-name }, kartu | | |
| Zero-G | Zero-G | | Brand name. |
| Link Docking, dock | Link Docking; verb "tambatkan" | | Kept name. |
| protections | perlindungan | "Perlindungan untuk situs ini" | Mozilla: "Dasbor Perlindungan" (`browser/browser/protections.ftl :: protection-report-page-content-title`). |
| blocking; No, Balanced, Strict Blocking; Custom | pemblokiran; Tanpa Pemblokiran, Pemblokiran Seimbang, Pemblokiran Ketat; Khusus | "Blocking level" is "tingkat pemblokiran" | "Ketat" and "Khusus" are Mozilla's (`browser/browser/protectionsPanel.ftl :: protections-popup-footer-protection-label-strict`; `browser/browser/search.ftl :: add-engine-button`). |
| filter list, My filters | daftar filter, Filter saya | | |
| trusted scriptlets | scriptlet tepercaya | | |
| allowed domains | domain yang diizinkan | | |
| fingerprinting exception | pengecualian sidik jari | | Mozilla: "Pengecualian". |
| notices | pemberitahuan | Notifications (the site permission) stay "notifikasi". | |
| prompt | pertanyaan | | |
| overlay (an agent's) | overlay | | Kept: no settled Indonesian word. |
| writes (an agent's requests that change something) | penulisan | "Selalu izinkan penulisan" | |
| helper (sync helper, Tailscale helper) | pembantu | "pembantu sinkronisasi { -brand-short-name }" | |
| choices (for a site) | pilihan | | |
| Drafts | Draf | | |
| share (SMB) | folder berbagi | | |
| keyring, Keychain, Credential Manager | Rantai Kunci (macOS), keyring (Linux), Pengelola Kredensial (Windows) | | The names the systems show in Indonesian. |
| release candidate | kandidat rilis | | |
| Privacy Pass, Session Link | unchanged | | Kagi's names. |

## 4. Favorites and Mozilla's "Markah"

- Sval's English calls its own bookmarks Favorites, and the Indonesian calls
  them **Favorit**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **markah**:
  "Markah ke Favorit", "Impor Berkas Markah…".
- The places Firefox built and Sval left alone still say "Markah" in
  Indonesian, as they say "Bookmarks" in English. Favorit and markah are the
  same objects there. Don't explain this in the UI, and don't write "Favorit
  (Markah)".
- A bookmarklet is "bookmarklet".

## 5. Recurring phrases

| English | Indonesian | Citation |
|---|---|---|
| on this device / this device | di perangkat ini / perangkat ini | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| your other devices | perangkat Anda yang lain | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients` |
| all your devices / every device / another device | semua perangkat Anda / setiap perangkat / perangkat lain | Sval |
| Learn more | Pelajari lebih lanjut | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Coba lagi | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "…, lalu coba lagi." | `browser/browser/translations.ftl :: select-translations-panel-init-failure-message.message` |
| Not now | Jangan sekarang | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Izinkan / Jangan Izinkan / Jangan Pernah Izinkan | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Always allow / Always deny / Deny | Selalu izinkan / Selalu tolak / Tolak | "Selalu Izinkan di { $domain }" in Mozilla's `browser/browser/originControls.ftl`; Sval |
| Allow Once / Allow for this visit | Izinkan Sekali / Izinkan untuk kunjungan ini | Sval |
| Block / Allowed / Blocked | Blokir / Diizinkan / Diblokir | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Tanyakan / Selalu tanyakan / Tanyakan dulu | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember (an answer) | ingat | Sval |
| Cancel / OK / Done / Save / Close | Batal / OK / Selesai / Simpan / Tutup | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`, `bookmark-panel-save-button.label`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | Tutup | Sval |
| Remove / Delete | Hapus | `toolkit/toolkit/about/aboutAddons.ftl :: remove-addon-button`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | Bersihkan | `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Forget | Lupakan | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add | Tambahkan | `browser/browser/addonNotifications.ftl :: addon-install-accept-button.label` |
| Edit / Rename / Change… / Choose… | Edit / Ganti Nama / Ubah… / Pilih… | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites`; `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open in New Tab / New Window / Private Window | Buka / Buka di Tab Baru / Buka di Jendela Baru / Buka di Jendela Pribadi Baru | `browser/browser/places.ftl :: places-open.label`, `places-open-in-tab.label`, `places-open-in-window.label` |
| Open All | Buka Semua | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue, Next / Skip | Kembali / Lanjutkan / Lewati | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/sync.ftl :: sync-setup-verify-continue` |
| Undo / Redo | Urungkan / Ulangi | `toolkit/toolkit/global/textActions.ftl :: text-action-undo.label`, `text-action-redo.label` |
| "You can't undo …" | "… tidak dapat diurungkan." | `browser/browser/backupSettings.ftl :: turn-off-scheduled-backups-description` |
| Cut / Copy / Paste / Copied | Potong / Salin / Tempel / Disalin | `toolkit/toolkit/global/textActions.ftl`; `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Select All | Pilih Semua | `toolkit/toolkit/global/textActions.ftl :: text-action-select-all.label` |
| Show / Hide | Tampilkan / Sembunyikan | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Search | Cari | `browser/browser/browser.ftl :: navbar-search.title` |
| Sign in / Sign out | Masuk / Keluar | `browser/browser/sync.ftl :: fxa-signout-dialog2-button` |
| Turn on / Turn off; On / Off | Aktifkan / Nonaktifkan; Aktif / Nonaktif | rule 13 |
| Default / Custom | Baku / Khusus | section 2 and 3 |
| Always / Never / None | Selalu / Jangan pernah (a command), Tidak pernah (a value) / Tidak ada | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-never-allow.label` |
| Yes / No | Ya / Tidak | `browser/browser/backupSettings.ftl :: backup-file-encryption-state-value-encrypted` |
| Reset / Restore / Restart | Setel Ulang / Pulihkan / Mulai Ulang | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button` |
| Import / Export… / Send | Impor / Ekspor… / Kirim | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Loading… / Syncing… | Memuat… / Menyinkronkan… | rule 6 |
| New Folder / Sort by Name | Folder Baru / Urut berdasarkan Nama | `browser/browser/places.ftl :: places-view-sortby-name.label` |
| this site / every site / all sites / the whole site | situs ini / setiap situs / semua situs / seluruh situs | Sval |
| for { $site } / on { $site } | untuk { $site } / di { $site } | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-list` |
| this page / on this page | laman ini / di laman ini | Sval |
| in private windows | di jendela pribadi | `browser/browser/protections.ftl :: graph-private-window` |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } tidak dapat …" | rule 7 |
| Check your internet connection | Periksa sambungan internet Anda | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Terjadi kesalahan. | `browser/browser/backupSettings.ftl :: settings-data-create-backup-error` |
| Untitled … | … Tanpa Judul; "tanpa nama" for a group | `browser/browser/placesPrompts.ftl :: places-no-title` |
| { $count } minutes ago | { $count } menit yang lalu | `toolkit/toolkit/about/aboutSupport.ftl :: crashes-time-minutes` |
| Today / Yesterday | Hari ini / Kemarin | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | dan { $count } lainnya | Sval |
| Welcome to { -brand-short-name } | Selamat datang di { -brand-short-name } | Sval |
| Send Feedback… | Kirim Umpan Balik… | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |

**The kind of device.** Write "perangkat ini", "perangkat lain", "perangkat
Anda yang lain". Never write "komputer", "ponsel", "HP", "telepon" or
"tablet". A platform's name stays only where the English names something of
the platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for Indonesian

### What stays exactly as it is

Message ids, attribute names, variables, selector keys (`[one]`, `*[other]`,
`[0]`, `[macos]`, `[allow]`…), term and message references, `PLATFORM()`,
literals such as `{ " " }`, markup such as `<kbd>{ $key }</kbd>`, the
separators " · " and "›", symbols, product, company and service names, and
technical tokens (MCP, JSON, HTML, RSS, SMB, DNS, HTTPS, `about:config`,
example hosts and codes, filter syntax, search terms and token scopes).
Comments stay in English.

### What is translated though it looks fixed

- **Access keys**: a letter that occurs in the Indonesian label, unique
  within its menu, as Mozilla's Indonesian does ("Tab Baru" takes T).
- **Search keywords** (`…-keywords`, the Launcher's `…-synonyms`): matched,
  never shown. Write the Indonesian words a user would type, in lowercase,
  and keep the English ones an Indonesian user also types ("pdf", "url",
  "tab", "dark mode", "incognito", "bookmark", "history", "download",
  "setting"). Include the kept feature name and its Indonesian near-synonyms.
- **Sample content** in first run's pictures: localise freely, as the
  comments say.
- **Key names** written into a message: "Space" is "Spasi", "Esc" stays,
  "Arrow keys" is "tombol panah".

### Plurals

Indonesian has one CLDR plural category, `other`. A selector on a number
keeps only `*[other]`, plus every exact numeric key the English has (`[0]`,
`[1]`…) where the English text for that number differs in more than
grammatical number. The noun never changes with the count: "{ $count } tab".
Where the English `[one]` variant writes "this tab" without the number and
the `[other]` writes "{ $count } tabs", keep that distinction with a `[1]`
key, which matches the exact number.

### Word order, affixes and inserted variables

- **Head first.** "{ $name } Workspace" becomes "Workspace { $name }";
  "{ $site }'s tools" becomes "alat dari { $site }"; "{ $agent }'s
  Workspace" becomes "Workspace { $agent }".
- **No affix on a variable or a kept name.** Never "{ $name }-nya" or
  "di-Split". Put a generic noun in front when a verb or possessive needs
  one: "Hapus Workspace “{ $name }”?", "grup “{ $name }”", "ekstensi
  { $name }", "agen “{ $agent }”", "situs { $site }".
- **A site, host or app name stands bare** after a preposition or as the
  subject: "di { $site }", "untuk { $site }", "{ $site } ingin memutar
  video."
- **No gender, case or article.** "sebuah/seorang" only where the sentence
  needs "one".
- **Sentence fragments joined in code** (`agents-rule-can-*`, the `-first`
  and `-later` pairs, `site-scope-kind-*`): translate each fragment so it
  fits its frame. For "The agent can { $can }." the frame is "Agen dapat
  { $can }." and each fragment is a bare verb phrase: "membuka laman situs",
  "mengunduh berkas". A `-first` fragment takes a capital, a `-later` one
  is lowercase.
- **Color names** are the same word standing alone and in a sentence,
  capitalised only when alone.
- **A status word that describes a variable** is the plain "ter-" or "di-"
  form: "Terisolasi", "Diblokir".

### The brand

`{ -brand-short-name }` is "Sval". It takes no affix. Possession puts it
after the noun: "pengaturan { -brand-short-name }", "Beranda
{ -brand-short-name }", "Kartu { -brand-short-name }", "dokumentasi
{ -brand-short-name }". "Welcome to { -brand-short-name }" is "Selamat
datang di { -brand-short-name }", "About { -brand-short-name }" is "Tentang
{ -brand-short-name }" (`browser/browser/appmenu.ftl :: appmenu-about.label`).
`l10n/id/brand.ftl` repeats the English values unchanged.

### Length

Indonesian runs a little longer than English. The Workspace panel's rows,
its footer's sync status, menu items and the address bar's buttons are
narrow. Prefer the shorter of two correct wordings there ("Hapus" over
"Menghapus", "tidak dapat" over "tidak bisa dilakukan"), drop "Anda" and
"yang" where the label stays clear, and never abbreviate a word ("yg",
"dgn", "tdk") to make it fit.
