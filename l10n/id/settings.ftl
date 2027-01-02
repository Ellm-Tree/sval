# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Pengaturan
# The name of the list of categories, said by a screen reader.
settings-page-nav = Pengaturan
# The search field's name and the words in it while it is empty.
settings-page-search = Cari di Pengaturan
# The name of the button that opens the user's Sval Card.
settings-page-card = Kartu { -brand-short-name } Anda
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Tidak ada pengaturan yang cocok
settings-page-no-results-body = Periksa ejaannya, atau coba kata lain.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Lanjutan

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Batal
# Adds the item typed into a row that adds to a list.
settings-ui-add = Tambahkan
# Beside a line that says what just changed.
settings-ui-undo = Urungkan
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } dari { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Kembali ke { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Umum
settings-pane-appearance = Tampilan
settings-pane-tabs = Tab
settings-pane-links = Tautan
settings-pane-search = Pencarian dan Launcher
settings-pane-downloads = Unduhan
settings-pane-privacy = Privasi dan perlindungan
settings-pane-browsing-data = Riwayat dan data
settings-pane-passwords = Sandi
settings-pane-sites = Situs
settings-pane-extensions = Ekstensi
settings-pane-agents = Agen
settings-pane-devices = Sinkronisasi dan perangkat
settings-pane-keyboard = Pintasan papan ketik
settings-pane-about = Tentang { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Riwayat

## Headings over a group of a category's sections

settings-heading-accessibility = Aksesibilitas
settings-heading-blocking = Pemblokiran dan pelacakan
settings-heading-connections = Sambungan
settings-heading-warnings = Peringatan

## General: Default browser

settings-default-is = { -brand-short-name } adalah peramban baku Anda.
settings-default-is-not = { -brand-short-name } bukan peramban baku Anda.
settings-default-keywords = peramban baku browser default bawaan periksa default browser check
settings-default-check-label = Periksa saat { -brand-short-name } dimulai
settings-default-check-description = Jika peramban lain menjadi peramban baku, { -brand-short-name } bertanya apakah akan beralih kembali.

## General: New tabs

settings-new-tabs-label = Tab baru
settings-new-tabs-description = Workspace tanpa tab juga dimulai dengan tab baru.
settings-new-tabs-keywords = beranda laman awal tab baru jendela baru kosong alamat home page homepage new tab
settings-new-tabs-open-with = Tab baru dibuka dengan
# The page Sval shows in a new tab.
settings-new-tabs-home = Beranda { -brand-short-name }
settings-new-tabs-blank = Laman kosong
settings-new-tabs-custom = Laman pilihan Anda
settings-new-tabs-address = Alamat laman
settings-new-tabs-favorites = Tampilkan sematan di Beranda { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Konfirmasi
settings-confirmations-keywords = keluar peringatkan konfirmasi tanya tab quit warn confirm
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Tanyakan sebelum keluar dengan { $key }
settings-confirmations-many-tabs = Tanyakan sebelum membuka banyak tab sekaligus

## General: Sval's language, Website language and Spelling

settings-language-label = Bahasa { -brand-short-name }
settings-language-description = Bahasa untuk menu, pesan, dan notifikasi { -brand-short-name }.
settings-language-preferred = Bahasa
settings-language-keywords = bahasa lokal terjemahan language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } sedang mengunduh { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } tidak dapat mengunduh { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } tidak dapat memuat bahasa lainnya.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Coba lagi
settings-website-language-label = Bahasa situs web
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Situs web yang tersedia dalam beberapa bahasa menggunakan bahasa pertama dalam daftar ini. Agar situs web dapat beralih ke bahasa lainnya, aktifkan Beri tahu situs semua bahasa Anda di Privasi dan perlindungan › Pelacakan sidik jari.
settings-website-language-keywords = bahasa lokal situs web laman language locale websites pages
settings-website-language-order = Bahasa, sesuai urutan
settings-website-language-add = Tambahkan bahasa
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Tambahkan bahasa
settings-website-language-add-placeholder = Cari bahasa
settings-website-language-add-none = Tidak ada bahasa yang cocok.
settings-spelling-label = Ejaan
settings-spelling-keywords = ejaan periksa ejaan kamus spell check dictionary
settings-spelling-installed = Kamus terpasang
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Disertakan dengan { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Hapus { $name }
settings-spelling-more = Dapatkan kamus lainnya

## General: Media

settings-media-pip-label = Tampilkan tombol Gambar-dalam-Gambar pada video
settings-media-pip-description = Gambar-dalam-Gambar memutar video di jendela kecil yang tetap berada di atas jendela Anda yang lain.
settings-media-pip-switching = Pindahkan video yang sedang diputar ke Gambar-dalam-Gambar saat Anda berpindah tab
settings-media-drm-label = Putar video yang dilindungi hak cipta (DRM)
settings-media-drm-description = Layanan streaming seperti Netflix memerlukan DRM untuk memutar video. { -brand-short-name } mengunduh perangkat lunak Widevine dari Google saat Anda mengaktifkan DRM.
settings-media-keys-label = Kendalikan yang sedang diputar dengan tombol media
settings-media-keys-description = Tombol putar, jeda, dan lewati di papan ketik atau headset Anda berfungsi di { -brand-short-name }, bahkan saat Anda berada di aplikasi lain.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = Pilih terang atau gelap untuk { -brand-short-name } dan untuk situs web yang memiliki versi gelap.
settings-theme-follow-system = Ikuti sistem
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Gunakan warna tema Omarchy
settings-theme-omarchy-description = Jendela { -brand-short-name } berawal dari latar belakang tema Omarchy Anda dan berangsur menjadi warna tiap Workspace.
settings-theme-transparency-label = Tampilkan transparansi Workspace
settings-theme-transparency-description = Nonaktifkan pengaturan ini agar jendela, menu, dan dialog { -brand-short-name } menjadi padat di perangkat ini, sehingga { -brand-short-name } lebih sedikit memakai cip grafis.
settings-theme-manage = Kelola tema

## Appearance: Accessibility

settings-text-size-label = Ukuran teks
settings-text-size-description = Pilih seberapa besar teks di jendela, menu, dan dialog { -brand-short-name }. Ukuran situs web tetap sama.
settings-text-size-keywords = lebih besar besar fon huruf aksesibilitas bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent }%
settings-zoom-label = Perbesaran
settings-zoom-description = Situs web dibuka pada ukuran ini.
settings-zoom-default = Perbesaran baku
settings-fonts-label = Fon
settings-fonts-description = Situs web menggunakan fon dan ukuran ini jika tidak memilih sendiri.
settings-fonts-font = Fon
settings-fonts-size = Ukuran
settings-fonts-more = Pengaturan fon lainnya
settings-colors-label = Warna dan tautan
settings-colors-description = Untuk kontras yang lebih stabil, { -brand-short-name } dapat menampilkan setiap situs web dengan warna pilihan Anda.
settings-colors-replace = Ganti warna situs web dengan warna Anda
settings-colors-replace-auto = Hanya saat sistem Anda meminta kontras lebih tinggi
settings-colors-replace-never = Tidak pernah
settings-colors-replace-always = Selalu
settings-colors-choose = Pilih warna…
settings-scrolling-label = Penggeseran
settings-scrolling-keywords = geser mulus penggeseran otomatis gulir smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Gunakan penggeseran otomatis
settings-scrolling-autoscroll-description = Klik tombol tengah tetikus pada laman, lalu gerakkan penunjuk untuk menggeser.
settings-keyboard-nav-label = Papan ketik di laman web
settings-keyboard-nav-keywords = tombol tab fokus kursor caret cari saat mengetik tab key focus cursor keys find as you type
settings-keyboard-nav-caret-label = Jelajahi laman dengan kursor teks
settings-keyboard-nav-caret-description = Tombol panah menggerakkan kursor di dalam teks laman, seperti di dokumen.
settings-keyboard-nav-find-typing = Cari teks di laman begitu Anda mulai mengetik

## Search and Launcher

settings-search-before-label = Sebelum Anda mengetik
settings-search-before-description = Pilih apa yang ditampilkan Launcher bersama tab terkini Anda sebelum Anda mengetik.
settings-search-before-keywords = bilah alamat launcher kosong situs sering terkini address bar empty frequent sites recent
settings-search-before-frequent = Situs yang sering dikunjungi
settings-search-before-recent = Pencarian terkini
settings-search-engines-label = Mesin pencari
settings-search-engines-description = Untuk mencari dengan mesin lain, ketik kata kunci mesin itu di Launcher, lalu pencarian Anda.
settings-search-engines-keywords = mesin pencari baku pintasan kata kunci default search engine shortcuts keywords
settings-search-engines-default = Mesin pencari baku

## Downloads

settings-downloads-folder-label = Menyimpan unduhan
settings-downloads-folder-description = { -brand-short-name } menyimpan unduhan di folder ini.
settings-downloads-always-ask = Tanyakan tempat menyimpan setiap berkas
settings-file-types-label = Berkas dan aplikasi
settings-file-types-description = Pilih apa yang dilakukan { -brand-short-name } terhadap setiap jenis berkas, dan terhadap tautan yang membuka aplikasi lain, seperti tautan email.
settings-file-types-other = Untuk setiap jenis berkas lainnya
settings-file-types-other-save = Simpan berkas
settings-file-types-other-ask = Tanyakan apakah berkas dibuka atau disimpan

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Sambungan aman
settings-https-description = Sambungan aman mencegah orang lain di jaringan Anda membaca atau mengubah laman. Bertanya sebelum situs dimuat tanpa sambungan aman disebut Mode Hanya HTTPS.
settings-https-ask = Tanyakan sebelum memuat situs yang tidak memiliki sambungan aman
settings-https-ask-every-window = Di setiap jendela
settings-https-ask-private = Hanya di jendela pribadi
settings-https-ask-never = Tidak pernah
settings-https-ask-never-description = { -brand-short-name } tetap menggunakan sambungan aman untuk beberapa situs.
settings-https-exceptions = Situs yang diizinkan dimuat tanpa sambungan aman
settings-dangerous-label = Situs dan unduhan berbahaya
settings-dangerous-description = { -brand-short-name } memeriksa situs dan unduhan terhadap daftar penipuan dan perangkat lunak berbahaya yang sudah dikenal.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Jika salah satu dari ini nonaktif, perlindungan Anda dari penipuan, situs berbahaya, dan unduhan berbahaya berkurang.
settings-dangerous-sites = Blokir situs berbahaya dan situs tipuan
settings-dangerous-downloads = Blokir unduhan berbahaya
settings-dangerous-uncommon = Peringatkan tentang perangkat lunak yang tidak diinginkan dan tidak umum

## History and data: History

settings-history-label = Riwayat
settings-history-description = Pilih apa yang diingat { -brand-short-name } setelah Anda menutupnya.
settings-history-remember = Ingat riwayat
settings-history-custom = Ingat hanya yang Anda pilih
settings-history-never = Jangan pernah ingat riwayat
settings-history-never-description = { -brand-short-name } berhenti menyimpan laman yang Anda kunjungi, unduhan Anda, dan apa yang Anda ketik di kotak pencarian dan formulir. Riwayat yang sudah tersimpan tetap ada sampai Anda membersihkannya.
settings-history-choices-label = Yang diingat { -brand-short-name }
settings-history-choices-description = Pilih apakah { -brand-short-name } menyimpan riwayat penjelajahan, unduhan, pencarian, dan formulir Anda.

## Privacy and protection: Advanced

settings-certificates-label = Sertifikat
settings-certificates-description = Sertifikat membuktikan bahwa sambungan aman sampai ke situs web yang asli.
settings-certificates-third-party-label = Percayai sertifikat akar yang terpasang di perangkat ini
settings-certificates-third-party-description = Perangkat lunak keamanan dan tempat kerja memasang sertifikat mereka sendiri untuk memeriksa sambungan aman.
settings-proxy-label = Proksi
settings-proxy-description = Proksi berada di antara { -brand-short-name } dan internet, misalnya proksi yang dijalankan tempat kerja Anda.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Memasang pembaruan
settings-help-label = Bantuan
settings-help-docs = Dokumentasi { -brand-short-name }
settings-help-privacy = Kebijakan privasi
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval di Reddit
settings-help-bluesky = { -brand-short-name } di Bluesky
settings-import-export-label = Impor dan ekspor
settings-import-export-description = Bawa tab, Favorit, dan riwayat Anda dari peramban lain, atau bawa ke peramban lain.

## General: Battery and performance

settings-battery-label = Baterai dan kinerja
settings-battery-keywords = penghemat baterai daya energi dicolok dicabut kinerja akselerasi perangkat keras battery saver power performance hardware acceleration
settings-battery-saver-label = Aktifkan Penghemat Baterai
settings-battery-saver-description = Penghemat Baterai membuat baterai Anda lebih tahan lama. Selagi Penghemat Baterai aktif, { -brand-short-name } menggambar lebih sedikit bingkai pada layar cepat, memperlambat tab di latar belakang, dan menidurkan Workspace 30 menit setelah Anda meninggalkannya.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Saat perangkat ini memakai baterai
settings-battery-saver-always = Selalu
settings-battery-saver-never = Tidak pernah
settings-battery-acceleration-label = Gunakan akselerasi perangkat keras
settings-battery-acceleration-description = { -brand-short-name } menggambar laman dan video dengan cip grafis perangkat ini. Jika laman tampak salah atau video tersendat, nonaktifkan akselerasi perangkat keras dan mulai ulang { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Penghemat Baterai aktif
settings-battery-notice-body = { -brand-short-name } menggambar lebih sedikit bingkai pada layar cepat, memperlambat tab di latar belakang, dan menidurkan Workspace 30 menit setelah Anda meninggalkannya.
settings-battery-notice-settings = Pengaturan Penghemat Baterai
settings-battery-notice-off = Nonaktifkan untuk Saat Ini

## Appearance: Workspace panel

settings-panel-label = Panel Workspace
settings-panel-description = Panel Workspace adalah tempat tab dan grup Anda disimpan.
settings-panel-keywords = panel sisi kiri kanan tepi sematan baris pin side left right edge rows
settings-panel-side-label = Sisi jendela
settings-panel-side-left = Kiri
settings-panel-side-right = Kanan
settings-panel-side-failed = Tidak dapat memindahkan panel Workspace.
settings-panel-reveal-label = Tampilkan panel Workspace yang tersembunyi di tepi jendela
settings-panel-reveal-description = Tahan penunjuk di tepi jendela untuk memunculkan kembali panel Workspace.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Menahan penunjuk di tepi jendela juga merupakan cara menjangkau bilah alat dengan tetikus selagi panel Workspace tersembunyi.
settings-panel-pins-rows = Jumlah baris sematan yang ditampilkan

## Appearance: Workspace switcher

settings-switcher-label = Pengalih Workspace
settings-switcher-description = Pengalih berada di bagian atas panel Workspace dan membawa Anda dari satu Workspace ke Workspace lain.
settings-switcher-keywords = pengalih deretan menu nama geser workspace ruang kerja switcher strip names scroll
settings-switcher-show-as = Tampilkan Workspace Anda sebagai
settings-switcher-menu = Menu
settings-switcher-menu-description = Tombol yang menampilkan nama Workspace tempat Anda berada dan membuka daftar Workspace Anda.
settings-switcher-strip = Deretan
settings-switcher-strip-description = Satu baris berisi semua Workspace Anda.
settings-switcher-names-label = Nama Workspace di deretan
settings-switcher-names-all = Setiap Workspace
settings-switcher-names-current = Hanya Workspace saat ini
settings-switcher-names-none = Tidak ada
settings-switcher-names-none-description = Arahkan penunjuk ke ikon sebuah Workspace untuk melihat nama Workspace itu.
settings-switcher-name-place-label = Letak nama Workspace
settings-switcher-name-place-below = Di bawah ikon
settings-switcher-name-place-beside = Di sebelah ikon
settings-switcher-wheel-label = Menggeser di atas deretan dengan tetikus atau trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Menggeser deretan
settings-switcher-wheel-switch = Berpindah Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Bilah alamat dan bilah alat
settings-toolbar-keywords = alamat bilah alat zero-g melayang layar penuh address toolbar floating full screen
settings-toolbar-place-label = Letak bilah alamat dan bilah alat
settings-toolbar-place-above = Di bagian atas jendela
settings-toolbar-place-above-description = Bilah alamat dan tombol bilah alat berada dalam satu baris di bagian atas jendela.
settings-toolbar-place-panel = Di panel Workspace
settings-toolbar-place-panel-description = Bilah alamat dan tombol bilah alat berada di bagian atas panel Workspace, dan laman memenuhi seluruh tinggi jendela.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Panel Workspace disembunyikan, dan bilah alamat serta kontrol situs melayang dalam bilah kaca di atas laman.
settings-toolbar-fullscreen-autohide = Sembunyikan bilah alat dalam layar penuh

## Appearance: Addresses in the address bar

settings-address-display-label = Alamat di bilah alamat
settings-address-display-keywords = alamat url domain jalur lengkap kata pencarian address path full search terms
settings-address-display-how-much = Seberapa banyak alamat laman yang ditampilkan
settings-address-display-domain = Nama situs
settings-address-display-path = Situs dan jalur
settings-address-display-full = Alamat lengkap
settings-address-display-search-terms = Di laman hasil pencarian, tampilkan kata pencarian Anda sebagai ganti alamat

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Tombol bilah alamat
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Pilih tombol yang berada di bilah alamat di setiap situs. Anda juga dapat menyematkan tombol dari menu Pengaturan situs.
settings-address-pins-keywords = sematkan pin bilah alat tombol javascript snip hapus markup colorshift alamat bersih toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Mengaktifkan atau menonaktifkan JavaScript untuk situs yang sedang Anda buka, lalu memuat ulang tab.
settings-address-pin-remove = Hapus dari situs ini
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Menghapus bagian sebuah situs setiap kali Anda berkunjung, sebagai aturan di Filter saya.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Membuang bagian laman yang terbuka sampai Anda memuat ulang.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Tambahkan tugas, komentar, dan sorotan ke laman, lalu bagikan.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Mengubah tampilan situs yang sedang Anda buka untuk Anda.
settings-address-pin-clean-address = Salin Alamat Bersih
settings-address-pin-clean-address-description = Menyalin alamat laman tanpa kode pelacakan yang ditambahkan situs ke tautan.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = Pengaturan Kurangi transparansi di macOS sedang aktif.
settings-transparency-system-windows = Pengaturan Efek transparansi di Windows sedang nonaktif.
settings-transparency-system-linux = Pengaturan kontras tinggi di desktop Anda sedang aktif.
settings-transparency-unsupported-windows = Transparansi memerlukan Windows 11 versi 22H2 atau yang lebih baru.
settings-transparency-unsupported-linux = Transparansi tidak berfungsi di desktop Linux Anda.
# settings-theme-transparency-label is off.
settings-transparency-off = Transparansi dinonaktifkan di perangkat ini.

## Tabs: Idle tabs

settings-archive-label = Tab yang menganggur
# "Archived Tabs" is a part of the History window.
settings-archive-description = Tab yang tidak Anda gunakan di perangkat mana pun meninggalkan Workspace-nya. Anda dapat menemukan tab itu di Riwayat, di bawah Tab Terarsip.
settings-archive-keywords = arsip arsipkan menganggur tab tutup otomatis tidak digunakan grup split jangan pernah archive idle tabs auto close unused never
settings-archive-tabs = Arsipkan tab yang menganggur di Workspace
# A menu of the four times below follows this label.
settings-archive-tabs-after = Tab dianggap menganggur setelah
settings-archive-tabs-after-12h = 12 jam
settings-archive-tabs-after-24h = 24 jam
settings-archive-tabs-after-7d = 7 hari
settings-archive-tabs-after-30d = 30 hari
settings-archive-groups-label = Arsipkan juga tab di dalam grup dan Split
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Tab yang Anda setel ke Jangan Pernah Arsipkan tetap berada di Workspace-nya.
# A menu of numbers of days follows this label.
settings-archive-keep = Simpan tab terarsip selama
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
       *[other] { $days } hari
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Arsipkan Peek yang menganggur
# A menu of the four times below follows this label.
settings-archive-peeks-after = Peek dianggap menganggur setelah
settings-archive-peeks-after-hour = 1 jam
settings-archive-peeks-after-six-hours = 6 jam
settings-archive-peeks-after-day = 1 hari
settings-archive-peeks-after-week = 1 minggu

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed
settings-feeds-keywords = satellite feed rss atom baca sembunyikan kiriman read hide posts
settings-feeds-hide-read = Sembunyikan kiriman RSS setelah Anda membacanya

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Berpindah tab dan Workspace
settings-tab-switching-keywords = pratinjau tab arahkan ctrl tab terkini usap workspace preview hover recent swipe
settings-tab-switching-preview-label = Tampilkan pratinjau saat Anda mengarahkan penunjuk ke tab
settings-tab-switching-preview-description = Pratinjau juga muncul saat Anda berpindah ke tab dengan papan ketik.
settings-tab-switching-recent-label = { $keys } beralih ke tab yang baru-baru ini digunakan
settings-tab-switching-recent-description = Tetap tahan tombol pertama dan tekan Tab lagi untuk mundur lebih jauh. Jika ini nonaktif, { $keys } membuka tab berikutnya di Workspace.
settings-tab-switching-swipe-label = Usap ke samping di atas panel Workspace untuk berpindah Workspace
settings-tab-switching-swipe-description = Usap ke kiri atau kanan dengan dua jari atau geser ke samping dengan tetikus, dan setiap usapan memindahkan jendela sejauh satu Workspace. Untuk menggunakan roda utama tetikus, tahan Shift sambil menggeser.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Perintah
settings-keyboard-column-shortcut = Pintasan
settings-keyboard-column-actions = Tindakan
# The buttons beside a shortcut.
settings-keyboard-change = Ubah
settings-keyboard-cancel = Batal
settings-keyboard-clear = Bersihkan
settings-keyboard-reset = Setel Ulang
# In a shortcut's place for a command that has none.
settings-keyboard-none = Tidak ada
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Nonaktif
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Pintasan baru untuk { $command }
settings-keyboard-new-shortcut-placeholder = Tekan tombol baru
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Klik baru untuk { $command }
settings-keyboard-new-click-placeholder = Tahan tombol dan klik di sini
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Bukan tombol pintasan

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Klik tengah membuka tab baru
settings-keyboard-click-menu = { $click } membuka menu konteks
settings-keyboard-click-tab = { $click } membuka tab baru
settings-keyboard-click-peek = { $click } membuka Peek
settings-keyboard-click-other = { $click } tidak dapat membuka Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Pindahkan { $shortcut } ke { $command }?
settings-keyboard-conflict-body = { $shortcut } adalah pintasan untuk { $other }, yang akan menjadi tanpa pintasan.
settings-keyboard-conflict-ok = Pindahkan pintasan

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Setel ulang setiap pintasan?
settings-keyboard-reset-all-body = Setiap pintasan yang Anda ubah kembali ke pengaturan baku { -brand-short-name }.
settings-keyboard-reset-all-ok = Setel ulang semua
# The button that asks the question.
settings-keyboard-reset-all = Setel ulang semua pintasan
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Ekstensi Anda menambahkan pintasan berikut.

## Links: Links from other apps

settings-links-apps-label = Tautan dari aplikasi lain
settings-links-apps-keywords = peek tautan eksternal peringatkan muat ulang terisolasi arsip menganggur external links warn reload isolated archive idle
settings-links-peek-label = Buka tautan dari aplikasi lain di Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek terbuka di jendela kecil di atas aplikasi itu dan bukan bagian dari Workspace mana pun. Untuk menyimpan lamannya, buka laman itu di sebuah Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Tautan dari aplikasi lain terbuka sebagai tab baru di jendela paling depan.
settings-links-peek-warn-label = Peringatkan sebelum laman di Peek dimuat ulang
settings-links-peek-warn-description = Laman di Peek harus dimuat ulang untuk dibuka di Workspace dengan sesi masuk yang berbeda, seperti Workspace terisolasi. Laman itu kehilangan apa yang Anda ketik, dan Anda mungkin perlu masuk lagi.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Tautan di laman
settings-links-pages-keywords = quick peek sematan tab baru latar belakang fokus pins new tab background focus
settings-links-quick-peek-label = Buka tautan di Quick Peek dengan { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Tautan terbuka di atas tab saat ini, dengan sesi masuk tab itu. Untuk mengubah kliknya, buka Pengaturan › Pintasan papan ketik.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Jika sakelar ini nonaktif, { $click } berfungsi seperti biasanya tanpa { -brand-short-name }.
settings-links-pins-quick-peek = Buka tautan sebuah sematan di Quick Peek saat tautan itu menuju situs lain atau membuka tab baru
settings-links-switch-to-new-tabs = Saat tautan terbuka di tab baru, beralih ke tab baru itu

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Sebuah aturan mengirim tautan suatu situs dari aplikasi lain ke Workspace yang Anda pilih. Tautan yang cocok terbuka di Peek dengan sesi masuk Workspace itu, dan tombol pada Peek memindahkan lamannya ke Workspace itu. Jika Peek nonaktif atau Lewati Peek aktif pada aturan itu, tautan terbuka sebagai tab baru di Workspace itu. { -brand-short-name } menggunakan aturan pertama yang cocok.
settings-links-rules-keywords = aturan perutean tambat dock workspace rules routing
settings-links-rules-empty-title = Belum ada aturan
settings-links-rules-empty-body = Tambahkan aturan untuk menambatkan tautan suatu situs dari aplikasi lain di sebuah Workspace.
# The name of the list of rules.
settings-links-rules-list = Aturan, sesuai urutan
settings-links-rules-add = Tambahkan aturan

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Situs
settings-links-rule-kind-contains = Alamat mengandung
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Pindahkan aturan { $number }, { $value }
settings-links-rule-edit = Edit aturan { $number }
settings-links-rule-edit-tooltip = Edit aturan
settings-links-rule-delete = Hapus aturan { $number }
settings-links-rule-delete-tooltip = Hapus aturan
settings-links-rule-deleted = Aturan { $number }, { $rule }, dihapus.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Aturan ini tidak pernah berlaku.
settings-links-rule-never-applies-why = Aturan { $number }, { $rule }, selalu cocok lebih dulu.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Terbuka sebagai tab
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Terisolasi: situs di sini tidak dapat melihat sesi masuk dari Workspace lain
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Tanpa Workspace
settings-links-rule-no-workspace-peek = Workspace aturan ini sudah dihapus. Pilih Workspace lain, atau tautan akan terbuka di Peek.
settings-links-rule-no-workspace-tab = Workspace aturan ini sudah dihapus. Pilih Workspace lain, atau tautan akan terbuka sebagai tab baru di jendela paling depan.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Situs atau bagian dari alamat
settings-links-form-add-name = Tambahkan aturan
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Cocokkan berdasarkan
settings-links-form-open-in = Buka di
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Pilih Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (terisolasi)
settings-links-rule-skip-peek = Lewati Peek
settings-links-form-save = Simpan
settings-links-form-hint-site = Ketik situs, seperti notion.so, atau tempel sebuah alamat.
settings-links-form-hint-contains = Ketik bagian dari alamat, seperti github.com/acme.
settings-links-form-invalid-site = Masukkan situs seperti notion.so, atau tempel sebuah alamat.
settings-links-form-invalid-contains = Gunakan sedikitnya 3 karakter, tanpa spasi.
settings-links-form-duplicate = Aturan { $number } sudah untuk { $rule }.
settings-links-form-needs-workspace = Pilih Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Saat aplikasi lain membuka tautan ke { $value } atau subdomain { $value }, { -brand-short-name } membuka lamannya di Peek yang masuk sebagai { $workspace }.
settings-links-form-preview-site-tab = Saat aplikasi lain membuka tautan ke { $value } atau subdomain { $value }, { -brand-short-name } membuka lamannya sebagai tab baru di { $workspace }.
settings-links-form-preview-site-skip = Saat aplikasi lain membuka tautan ke { $value } atau subdomain { $value }, { -brand-short-name } membuka lamannya sebagai tab baru di { $workspace }, tanpa melalui jendela Peek seperti biasanya.
settings-links-form-preview-contains-peek = Saat aplikasi lain membuka tautan dengan "{ $value }" di alamatnya, { -brand-short-name } membuka lamannya di Peek yang masuk sebagai { $workspace }.
settings-links-form-preview-contains-tab = Saat aplikasi lain membuka tautan dengan "{ $value }" di alamatnya, { -brand-short-name } membuka lamannya sebagai tab baru di { $workspace }.
settings-links-form-preview-contains-skip = Saat aplikasi lain membuka tautan dengan "{ $value }" di alamatnya, { -brand-short-name } membuka lamannya sebagai tab baru di { $workspace }, tanpa melalui jendela Peek seperti biasanya.
settings-links-form-isolated = { $workspace } terisolasi.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Aturan { $number }, { $rule }, selalu cocok lebih dulu, sehingga aturan ini tidak akan pernah berlaku. Anda tetap dapat menyimpan aturan ini, lalu menyeretnya ke atas aturan { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
       *[other] Aturan { $numbers } tidak akan pernah berlaku setelah ini.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } dan { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Aturan { $number } ditambahkan.
settings-links-form-saved = Aturan { $number } disimpan.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Tersimpan.
settings-kagi-link-not-set = Belum disetel.
settings-kagi-link-refused = Itu bukan Session Link Kagi. Salin lagi tautannya dari Kagi.
settings-kagi-signed-in = Sudah masuk ke Kagi.
settings-kagi-sign-in-opened = Masuk ke Kagi di jendela yang terbuka.
settings-kagi-sign-in = Masuk ke Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Periksa lagi
settings-kagi-link-lead = Jika paket Kagi Anda tidak memiliki Privacy Pass, tempel Session Link Anda untuk mencari di jendela pribadi.
settings-kagi-link-label = Session Link Kagi
settings-kagi-link-save = Simpan
settings-kagi-link-clear = Bersihkan

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
       *[other] Jendela pribadi: masuk dengan Privacy Pass. { $count } pencarian tersisa.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Jendela pribadi: pencarian Privacy Pass bulan ini sudah Anda habiskan. Jatah disetel ulang pada { $date }.
settings-kagi-private-unsupported-link = Paket Kagi Anda tidak mencakup Privacy Pass, sehingga jendela pribadi menggunakan Session Link Anda.
settings-kagi-private-unsupported = Paket Kagi Anda tidak mencakup Privacy Pass, sehingga jendela pribadi dalam keadaan keluar.
settings-kagi-private-link = Jendela pribadi menggunakan Session Link Anda.
settings-kagi-private-waiting = Jendela pribadi akan masuk setelah Kagi mengirim pencarian Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Jendela pribadi masuk ke Kagi dengan Privacy Pass, dan Kagi mengizinkan jumlah tertentu setiap bulan. Jatah disetel ulang pada { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Pencarian Kagi habis
settings-kagi-tokens-heading = Pencarian Kagi pribadi bulan ini sudah habis
settings-kagi-tokens-allowance = Jendela pribadi masuk ke Kagi dengan Privacy Pass, dan Kagi mengizinkan jumlah tertentu setiap bulan.
settings-kagi-tokens-normal = Jendela biasa tetap mencari di Kagi seperti biasa.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Pemblokiran iklan dan pelacak
settings-blocking-description = { -brand-short-name } memblokir iklan dan pelacak yang mengikuti Anda dari situs ke situs. Perubahan berlaku saat laman dimuat berikutnya.
settings-blocking-keywords = iklan pemblokir iklan pelacak daftar filter ublock domain diizinkan ads adblock trackers filter lists allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Tanpa Pemblokiran
settings-blocking-level-off-description = Pemblokiran iklan dan pelacak { -brand-short-name } nonaktif.
settings-blocking-level-balanced = Pemblokiran Seimbang
settings-blocking-level-balanced-description = Memblokir iklan dan pelacak, dan jarang mengganggu fungsi situs.
settings-blocking-level-strict = Pemblokiran Ketat
settings-blocking-level-strict-description = Memblokir lebih banyak, seperti tombol media sosial dan situs penipuan. Beberapa situs mungkin tidak berfungsi.
settings-blocking-level-custom = Khusus
settings-blocking-level-custom-description = Anda memilih daftar iklan dan pelacak mana yang diblokir { -brand-short-name }, dan dapat menambahkan daftar sendiri.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Tingkat pemblokiran
settings-blocking-level-option-off = Nonaktif
settings-blocking-level-option-balanced = Seimbang
settings-blocking-level-option-strict = Ketat
settings-blocking-level-option-custom = Khusus

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Kini Khusus, berawal dari daftar { $level }.
settings-blocking-now-custom-added = Kini Khusus, berawal dari daftar { $level }. { $host } ditambahkan.
settings-blocking-list-added = { $host } ditambahkan.
settings-blocking-change-failed = Tidak dapat mengubah pemblokiran.
settings-blocking-switched = Beralih ke { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Beralih ke { $level }?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Daftar { $level } menggantikan kumpulan khusus Anda.
        [1] Daftar { $level } menggantikan kumpulan khusus Anda. Daftar yang Anda tambahkan dihapus.
       *[other] Daftar { $level } menggantikan kumpulan khusus Anda. { $added } daftar yang Anda tambahkan dihapus.
    }
settings-blocking-leave-custom-ok = Gunakan { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Daftar filter
settings-blocking-lists-add = Tambahkan daftar
settings-blocking-lists-empty-title = Belum ada daftar
settings-blocking-lists-empty-body = Tidak ada yang diblokir sampai Anda menambahkan daftar dengan alamatnya.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Ditambahkan oleh Anda
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
       *[other] Tidak dapat memuat daftar ini hari ini. { -brand-short-name } menggunakan salinan dari { $days } hari yang lalu.
    }
settings-blocking-list-never-loaded = Tidak dapat memuat daftar ini. Belum ada apa pun dari daftar ini yang diblokir.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Anda menambahkan daftar ini di perangkat lain. { -brand-short-name } mengunduh daftar ini di sini setelah Anda mengizinkannya.
settings-blocking-list-allow = Izinkan di perangkat ini
settings-blocking-list-trusted-elsewhere = Anda memercayai daftar ini di perangkat lain. Percayai juga daftar ini di sini agar daftar ini dapat menjalankan scriptlet tepercaya di perangkat ini.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Percayai daftar ini
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Percayai daftar ini: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Hapus { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } dihapus.

## Adding a list by its address

settings-blocking-add-list-label = Alamat daftar
settings-blocking-add-list-name = Tambahkan daftar filter
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Yang diblokir daftar ini
settings-blocking-add-list-empty = Tempel alamat sebuah daftar filter.
settings-blocking-add-list-not-https = Masukkan alamat daftar yang diawali https://.
settings-blocking-add-list-known = { -brand-short-name } sudah mengenal daftar ini. Aktifkan daftar ini di bawah.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } mengambil daftar dari alamat ini, menamainya sesuai judulnya, dan terus memperbaruinya. Daftar ini masuk ke kategori { $category }.
settings-blocking-add-list-failed = Alamat itu bukan daftar yang dapat ditambahkan { -brand-short-name }.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Percayai { $name }?
settings-blocking-trust-warning = Setelah itu, penerbit daftar ini dapat menyetel kuki, mengeklik tombol, dan menulis ulang respons di situs mana pun.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Setelah itu, Filter saya dapat menyetel kuki, mengeklik tombol, dan menulis ulang respons di situs mana pun.
settings-blocking-trust-ok-filters = Percayai filter
settings-blocking-trust-ok-list = Percayai daftar
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Filter saya berubah di perangkat lain selagi Anda ditanya. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Izinkan dan percayai { $name }?
settings-blocking-allow-body = Daftar ini dipercayai di perangkat lain. { settings-blocking-trust-warning } Jika Anda mengizinkan daftar ini tanpa memercayainya, daftar ini kehilangan kepercayaan di setiap perangkat.
settings-blocking-allow-ok = Izinkan dan percayai
settings-blocking-allow-untrusted = Izinkan tanpa memercayai

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Domain yang diizinkan
settings-blocking-allowed-add = Tambahkan domain
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } meloloskan semua hal dari domain dalam daftar ini, di situs mana pun Anda berada. Untuk menonaktifkan pemblokiran untuk satu situs, buka Pengaturan › Situs dan buka situs itu.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Pemblokiran nonaktif, sehingga domain yang diizinkan tidak berpengaruh saat ini. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Belum ada domain yang diizinkan
settings-blocking-allowed-empty-body = Tambahkan domain saat pemblokiran mengganggu sesuatu yang diperlukan sebuah situs.
settings-blocking-allowed-remove = Hapus { $domain }
settings-blocking-allowed-removed = { $domain } dihapus. Daftar dapat memblokir { $domain } lagi.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Baru ditambahkan
settings-blocking-allowed-add-label = Domain
settings-blocking-allowed-add-name = Tambahkan domain yang diizinkan
settings-blocking-allowed-add-preview = { -brand-short-name } tidak pernah memblokir permintaan ke domain ini atau alamat apa pun di bawah domain ini.
settings-blocking-allowed-add-empty = Ketik domain, atau tempel sebuah alamat.
settings-blocking-allowed-add-invalid = Masukkan domain seperti cdn.example.com.
settings-blocking-allowed-already = { $domain } sudah diizinkan.
settings-blocking-allowed-added = { $domain } diizinkan.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Filter saya
settings-blocking-my-filters-trusted = Izinkan Filter saya menggunakan scriptlet tepercaya
settings-blocking-my-filters-note = Tulis aturan Anda sendiri di sini, satu per baris, dalam sintaks uBlock Origin. { -brand-short-name } menggunakan aturan Anda bersama daftar-daftar tadi.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Pemblokiran nonaktif, sehingga Filter saya tidak berpengaruh saat ini. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Aturan Anda berubah di perangkat lain, jadi percayai lagi Filter saya di sini agar aturan Anda dapat menjalankan scriptlet tepercaya.
settings-blocking-my-filters-note-off-changed = Pemblokiran nonaktif, sehingga Filter saya tidak berpengaruh saat ini. { settings-blocking-my-filters-note } Aturan Anda berubah di perangkat lain, jadi percayai lagi Filter saya di sini agar aturan Anda dapat menjalankan scriptlet tepercaya.
settings-blocking-my-filters-too-long = Filter ini terlalu panjang untuk disimpan.
settings-blocking-my-filters-not-text = Filter hanya dapat berisi teks biasa.
settings-blocking-my-filters-saved = Tersimpan.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Filter saya
    .placeholder = Satu aturan per baris, seperti ||ads.example.com^ atau example.com##.banner
settings-blocking-my-filters-save = Simpan

## The section's Advanced switches

settings-blocking-page-rules = Sembunyikan elemen laman dan terapkan perbaikan situs dari daftar
settings-blocking-trusted-scriptlets = Gunakan scriptlet tepercaya dari daftar uBlock Origin dan daftar yang Anda percayai

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Iklan
settings-blocking-category-trackers = Pelacak
settings-blocking-category-annoyances = Gangguan
settings-blocking-category-malware = Penipuan dan perangkat perusak
settings-blocking-category-fixes = Perbaikan situs
settings-blocking-category-other = Lainnya

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Pelacakan sidik jari
settings-fingerprinting-description = Pelacakan sidik jari adalah cara situs mengenali perangkat Anda tanpa kuki, dari detail seperti ukuran layar, fon, dan grafis. Perlindungan { -brand-short-name } membuat perangkat Anda tampak seperti perangkat orang lain, dan jarang mengganggu fungsi situs.
settings-fingerprinting-keywords = sidik jari pelacakan sidik fingerprinting rfp canvas webgl ketat strict
settings-fingerprinting-windows-label = Perlindungan sidik jari
settings-fingerprinting-windows-all = Di setiap jendela
settings-fingerprinting-windows-private = Hanya di jendela pribadi
settings-fingerprinting-windows-off = Nonaktif
settings-fingerprinting-strict-label = Perlindungan sidik jari ketat
settings-fingerprinting-restore = Pulihkan pengaturan baku { -brand-short-name }
settings-fingerprinting-restored = Pengaturan baku { -brand-short-name } dipulihkan.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Beberapa pengaturan berbeda dari pengaturan baku { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Sakelar ini berbeda dari pengaturan baku { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Mengaktifkan semua { $total } pengaturan ketat, yang lebih melindungi Anda dan dapat mengganggu lebih banyak situs.
settings-fingerprinting-strict-all = Semua { $total } pengaturan ketat aktif, dan beberapa situs mungkin tidak berfungsi.
settings-fingerprinting-strict-some = { $on } dari { $total } pengaturan ketat aktif. Aktifkan sakelar ini untuk menggunakan setiap pengaturan ketat.
settings-fingerprinting-strict-some-off-one = { $on } dari { $total } pengaturan ketat aktif. { $name } nonaktif. Aktifkan sakelar ini untuk menggunakan setiap pengaturan ketat.
settings-fingerprinting-strict-some-off-two = { $on } dari { $total } pengaturan ketat aktif. { $first } dan { $second } nonaktif. Aktifkan sakelar ini untuk menggunakan setiap pengaturan ketat.
settings-fingerprinting-strict-some-on-one = { $on } dari { $total } pengaturan ketat aktif. Hanya { $name } yang aktif. Aktifkan sakelar ini untuk menggunakan setiap pengaturan ketat.
settings-fingerprinting-strict-some-on-two = { $on } dari { $total } pengaturan ketat aktif. Hanya { $first } dan { $second } yang aktif. Aktifkan sakelar ini untuk menggunakan setiap pengaturan ketat.

## Privacy and protection: Tracking

settings-tracking-label = Pelacakan
settings-tracking-keywords = gpc global privacy control do not track dnt pelacakan parameter kueri pengalihan perujuk tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Buang parameter pelacakan dari alamat yang Anda buka
settings-tracking-bounce = Blokir pelacakan pengalihan
settings-tracking-referrer-trim = Jangan pernah kirim alamat lengkap sebuah laman ke situs berikutnya yang Anda tuju

## Privacy and protection: Data breach warnings

settings-breaches-label = Peringatan pembobolan data
settings-breaches-keywords = pembobolan bocor kebocoran breach pwned leak
settings-breaches-warn-label = Peringatkan tentang situs yang mengalami pembobolan data dalam setahun terakhir
settings-breaches-warn-description = { -brand-short-name } memeriksa situs terhadap daftar pembobolan dari Have I Been Pwned, yang diunduh { -brand-short-name } dari Mozilla hanya selagi peringatan ini aktif.

## History and data: Private windows

settings-private-label = Jendela pribadi
settings-private-keywords = pribadi notifikasi unduhan selalu mode penjelajahan pribadi private notifications downloads always private browsing mode
settings-private-always-label = Buka setiap jendela baru sebagai jendela pribadi
settings-private-always-description = Jendela pribadi memiliki Favorit Anda dan tidak menyertakan Workspace serta sematan Anda. Jendela yang sudah terbuka tidak berubah.
settings-private-notifications-label = Izinkan situs web mengirim notifikasi dari jendela pribadi
settings-private-notifications-description = Sistem Anda menampilkan setiap notifikasi di luar jendela pribadi, dan menyimpan notifikasi itu setelah jendela ditutup.
settings-private-delete-downloads = Hapus berkas yang diunduh di jendela pribadi saat jendela itu ditutup

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklet
settings-bookmarklets-keywords = bookmarklet javascript favorit favorites
settings-bookmarklets-run = Jalankan bookmarklet dari Favorit

## Privacy and protection: Secure DNS

settings-dns-label = DNS aman
settings-dns-description = Pilih cara { -brand-short-name } mencari alamat setiap situs yang Anda kunjungi.
settings-dns-keywords = dns doh trr dns melalui https dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Nama internal
settings-dns-exceptions-description = Domain berikut selalu menggunakan DNS jaringan Anda, seperti nama di jaringan rumah atau kantor.

# The three ways to look sites up, each with the line under it.
settings-dns-network = DNS jaringan Anda
settings-dns-network-description = Berfungsi dengan nama internal, VPN, dan filter di router. Jaringan Anda dapat melihat situs yang Anda cari.
settings-dns-fallback = Terenkripsi, dengan cadangan
settings-dns-fallback-description = Mencari situs melalui resolver di bawah, dan melalui DNS jaringan Anda jika resolver itu gagal.
settings-dns-strict = Hanya terenkripsi
settings-dns-strict-description = Mencari situs hanya melalui resolver di bawah. Jika resolver tidak dapat dijangkau, situs tidak dimuat.

## History and data: Cookies and site data

settings-cookies-label = Kuki dan data situs
settings-cookies-keywords = kuki cookie data situs penyimpanan pihak ketiga cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Kuki
settings-cookies-allow-all = Izinkan setiap kuki
settings-cookies-partition = Batasi kuki setiap situs hanya untuk situs itu
settings-cookies-block-trackers = Blokir kuki dari pelacak
settings-cookies-block-unvisited = Blokir kuki dari situs yang belum pernah Anda kunjungi
settings-cookies-block-other-sites = Blokir kuki dari situs lain
settings-cookies-block-all = Blokir setiap kuki

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Bukan salah satu dari ini
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Tambahkan ekstensi
settings-passwords-save = Simpan
settings-passwords-adding = Menambahkan ekstensi pengelola sandi…
settings-passwords-install-failed = Tidak dapat memasang ekstensi. { -brand-short-name } mencoba lagi saat dimulai berikutnya.
settings-passwords-saved = Tersimpan.
settings-passwords-failed = Tidak dapat mengubah pengelola sandi.
settings-passwords-heading = Pengelola sandi
settings-passwords-lead = { -brand-short-name } tidak menyimpan sandi. Pilih pengelola sandi Anda, dan { -brand-short-name } menambahkan ekstensi pengelola sandi itu.

## Passwords: Security keys

settings-security-keys-heading = Kunci keamanan
settings-security-keys-lead = Setel PIN kunci keamanan perangkat keras, lihat dan hapus kunci sandi yang tersimpan di dalamnya, dan tambahkan sidik jari.
settings-security-keys-open = Kelola kunci keamanan

## About: Release candidates

settings-release-candidates-label = Kandidat rilis
settings-release-candidates-keywords = kandidat rilis beta pembaruan release candidate updates
settings-release-candidates-receive-label = Terima pembaruan kandidat rilis
settings-release-candidates-receive-description = Coba setiap rilis sebelum rilis itu diluncurkan. Rilis reguler tetap datang apa pun pilihan Anda.

## About: Advanced

settings-log-level-label = Tingkat log diagnostik
settings-log-level-keywords = log konsol debug diagnostik console diagnostics
settings-log-level-choose = Pilih seberapa banyak yang ditulis { -brand-short-name } ke Konsol Peramban
settings-log-level-off = Nonaktif
settings-log-level-error = Kesalahan
settings-log-level-warn = Peringatan
settings-log-level-info = Info
settings-log-level-debug = Debug
settings-log-level-all = Semuanya
settings-about-config-label = Preferensi lanjutan
settings-about-config-description = Nilai yang salah di about:config dapat merusak { -brand-short-name }.
settings-about-config-keywords = about:config preferensi preferences
settings-about-config-open = Buka about:config
settings-troubleshooting-label = Informasi pemecahan masalah
settings-troubleshooting-description = Lihat detail tentang { -brand-short-name } dan perangkat ini untuk dibagikan saat Anda melaporkan masalah.
settings-troubleshooting-keywords = about:support pemecahan masalah dukungan diagnostik troubleshooting support diagnostics
settings-troubleshooting-open = Buka about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Laman
settings-console-page-tooltip = Pesan dari skrip milik laman itu sendiri
settings-console-extensions = Ekstensi
settings-console-extensions-tooltip = Pesan dari ekstensi
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Pesan dari { -brand-short-name } sendiri
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Tampilkan pesan dari satu ekstensi
settings-console-all-extensions = Semua ekstensi
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Ekstensi { $id }
