# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Selamat datang di { -brand-short-name }
first-run-back = Kembali
first-run-later = Lewati penyiapan
first-run-quit = Keluar dari { -brand-short-name }
first-run-continue = Lanjutkan
first-run-start-browsing = Mulai menjelajah
first-run-try-again = Coba lagi
first-run-cancel = Batal
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Kemajuan penyiapan
# "Continue" is the label of first-run-continue.
first-run-step-failed = Terjadi kesalahan. Klik Lanjutkan untuk mencoba lagi.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Bahasa
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Kemajuan unduhan
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } tidak dapat mengunduh { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Selamat datang di { -brand-short-name }
first-run-intro-welcome-body = Berikut sekilas cara kerja { -brand-short-name }.
first-run-intro-workspaces-heading = Tab Anda berada di Workspace
first-run-intro-workspaces-body = Sebuah Workspace menampung tab dan grup untuk apa pun yang sedang Anda kerjakan. Gunakan pengalih di atas tab untuk berpindah antar-Workspace. Tampilkan tab berdampingan dengan Split.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Tekan { $keys } untuk membuka Launcher
first-run-intro-launcher-body = Ketik untuk mencari di web, melompat ke tab terbuka mana pun di Workspace mana pun, atau menjalankan perintah. Gunakan pintasan @ untuk mencari di situs tertentu.
first-run-intro-data-heading = Data Anda tetap milik Anda
first-run-intro-data-body = { -brand-short-name } memblokir cara-cara perusahaan melacak Anda. Tab Anda disinkronkan melalui penyimpanan yang Anda kendalikan, dan { -brand-short-name } tidak mengumpulkan data pribadi. Asisten AI di perangkat ini hanya dapat menggunakan { -brand-short-name } jika Anda menghendakinya. Jika tidak, AI dapat dinonaktifkan sepenuhnya.
first-run-intro-next = Lanjutkan
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Mulai
first-run-intro-skip = Lewati

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Tab baru
first-run-scene-work-name = Kantor
first-run-scene-work-tab-roadmap = Rencana kuartal 3
first-run-scene-work-tab-inbox = Kotak masuk
# Two tabs shown side by side.
first-run-scene-work-split-review = Tinjauan desain
first-run-scene-work-split-spec = Draf spesifikasi
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Peluncuran
first-run-scene-work-group-tab-press = Bahan pers
first-run-scene-work-group-tab-status = Laman status
first-run-scene-home-name = Rumah
first-run-scene-home-tab-groceries = Belanja dapur
first-run-scene-home-tab-bill = Tagihan listrik
first-run-scene-home-tab-recipes = Resep harian
first-run-scene-home-group-name = Kebun
first-run-scene-home-group-tab-seeds = Pesanan bibit
first-run-scene-home-group-tab-tomato = Merawat tomat
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Liburan ke Jogja
first-run-scene-trip-tab-flights = Tiket pesawat
first-run-scene-trip-tab-apartment = Penginapan Malioboro
first-run-scene-trip-tab-tram = Jadwal KRL ke Solo
first-run-scene-trip-group-name = Kuliner
first-run-scene-trip-group-tab-pasteis = Gudeg Wijilan
first-run-scene-trip-group-tab-market = Pasar Beringharjo

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = jogja
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = jog
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Penginapan Jogja dekat Malioboro
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = KRL Jogja–Solo · Jadwal kereta
first-run-scene-launcher-suggestion-weather = cuaca jogja bulan mei
first-run-scene-launcher-suggestion-train = kereta jogja ke solo
# What the picture types to search a map site.
first-run-scene-launcher-site-query = malioboro

## The first step's question

first-run-question-heading = Apakah ini pertama kalinya Anda menggunakan { -brand-short-name }?
first-run-question-new = Saya baru menggunakan { -brand-short-name }
first-run-question-new-detail = Siapkan { -brand-short-name } di perangkat ini.
first-run-question-join = Saya menggunakan { -brand-short-name } di perangkat lain
first-run-question-join-detail = Bawa Workspace Anda ke perangkat ini.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Pilih folder tujuan sinkronisasi perangkat Anda yang lain
first-run-join-folder-body = { -brand-short-name } mencari Workspace Anda di folder itu.
first-run-choose-folder = Pilih folder…
first-run-connect-smb = Sambungkan ke server SMB…
first-run-connect-webdav = Sambungkan ke server WebDAV…
first-run-connect-cloud = Sambungkan ke { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Menyiapkan sinkronisasi melalui { $where }…
first-run-connecting = Menyambungkan ke { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Tersambung ke { $where }
first-run-folder-chosen = Folder dipilih
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Ubah
first-run-choose-another = Pilih folder lain
first-run-send-report = Kirim laporan…
first-run-start-new-instead = Mulai dari awal saja
first-run-start-syncing-here = Mulai menyinkronkan di sini
first-run-folder-empty = Tidak ada perangkat lain yang menyinkronkan ke folder ini.
first-run-folder-empty-icloud = Tidak ada perangkat lain yang menyinkronkan ke folder ini. Jika Anda baru saja menyiapkan iCloud Drive di perangkat ini, berkas Anda mungkin masih diunduh.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Sambungkan ke server WebDAV
first-run-nextcloud-heading = Sambungkan ke Nextcloud
first-run-smb-heading = Sambungkan ke server SMB
first-run-smb-host = Alamat server
# The name of a shared folder on the server.
first-run-smb-share = Folder berbagi
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Bersama
first-run-smb-user = Nama pengguna
first-run-smb-password = Sandi
first-run-smb-connect = Sambungkan
first-run-smb-choose = Pilih folder di { $host }
first-run-smb-not-kept = { -brand-short-name } tidak dapat menyimpan sandi, sehingga { -brand-short-name } tidak menggunakan folder itu.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Pilih folder { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Kembali
first-run-cloud-new-folder = Folder baru…
first-run-cloud-folder-name = Nama folder
first-run-cloud-create = Buat
first-run-cloud-use = Gunakan folder ini
first-run-cloud-loading = Memuat…
first-run-cloud-creating = Membuat “{ $name }”…
first-run-cloud-setting-up = Menyiapkan { $name } Anda…
first-run-cloud-empty = Tidak ada folder
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Belum ada folder. { -brand-short-name } hanya dapat melihat folder yang dibuat { -brand-short-name } di Google Drive Anda.
first-run-cloud-sign-in-failed = { -brand-short-name } tidak dapat masuk ke { $name }.
first-run-cloud-not-kept = { -brand-short-name } tidak dapat menyimpan info masuk { $name }, sehingga { -brand-short-name } tidak menggunakan folder itu.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Ketik kode dari perangkat Anda yang lain
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Di perangkat Anda yang lain, buka Pengaturan › Sinkronisasi dan perangkat › Perangkat Anda, lalu pilih Tambahkan perangkat… untuk menampilkan kode.
first-run-code-label = Kode
first-run-code-wrong = Kode itu tidak berhasil. Periksa kode di perangkat Anda yang lain, lalu ketik lagi.
first-run-waiting-for-service = Menunggu { $service } menyinkronkan dari perangkat Anda yang lain…
first-run-waiting = Menunggu perangkat Anda yang lain…
first-run-waiting-note-service = Ini bisa memakan waktu beberapa menit. Perangkat Anda yang lain juga harus menyimpan ke { $folder }.
first-run-waiting-note = Perangkat Anda yang lain juga harus menyimpan ke { $folder }.
first-run-use-backup = Pulihkan dari cadangan
first-run-join-backup-heading = Ketik kunci cadangan Anda
first-run-join-backup-body = { -brand-short-name } menampilkan kunci ini saat Anda menyiapkan sinkronisasi. Cari kunci itu di pengelola sandi Anda, atau di berkas atau cetakan yang Anda simpan.
first-run-backup-label = Kunci cadangan
first-run-adopting = Membuka tab dan pengaturan Anda…
first-run-joined = Tab dan pengaturan Anda sudah ada di sini.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Folder itu sudah tidak ada. Jika folder berada di drive jaringan atau drive USB, sambungkan kembali drive itu.
first-run-problem-denied = { -brand-short-name } tidak memiliki izin untuk mengubah berkas di folder itu.
first-run-problem-offline = { -brand-short-name } tidak dapat membaca folder itu. Jika folder berada di drive jaringan, pastikan Anda tersambung ke jaringan.
first-run-problem-too-large = { -brand-short-name } tidak dapat membuka sebuah berkas di folder itu karena berkasnya terlalu besar.
first-run-problem-bug = { -brand-short-name } tidak dapat membuka tab dan pengaturan Anda. Ini masalah pada { -brand-short-name }. Kirim laporan agar masalah ini dapat diperbaiki.

## Importing from another browser

first-run-import-heading = Bawa info Anda dari peramban lain
first-run-import-body = Tab terbuka Anda tiba di Workspace. Setiap profil atau Space menjadi satu Workspace { -brand-short-name }. Markah Anda masuk ke menu Favorit { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Kartu Arc Anda ikut dibawa, beserta tahun-tahun Anda di Arc. Anda dapat melihat kartu itu setelah penyiapan selesai.

## The first Workspace

first-run-workspace-heading = Beri nama Workspace pertama Anda
first-run-workspace-body = Sebuah Workspace menampung tab dan grup untuk apa pun yang sedang Anda kerjakan.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Workspace Baku
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Pilih mesin pencari
first-run-search-join-body = Perangkat Anda yang lain menggunakan { $engine }, jadi { -brand-short-name } menjadikan { $engine } pilihan baku di sini.
first-run-search-detail-ddg = Tidak melacak Anda. Iklan hanya mengikuti apa yang Anda cari.
first-run-search-detail-startpage = Hasil dari Google, tanpa dilacak Google.
first-run-search-detail-brave = Hasil milik Brave sendiri. Tidak menyusun profil tentang Anda.
first-run-search-detail-kagi = Berbayar, tanpa iklan. Anda dapat menaikkan atau menurunkan peringkat situs.
first-run-search-detail-google = Hasil terbanyak. Melacak Anda untuk menampilkan iklan.
first-run-search-detail-bing = Pencarian dari Microsoft. Melacak Anda untuk menampilkan iklan.
first-run-search-detail-ecosia = Menggunakan keuntungannya untuk menanam pohon.
first-run-search-detail-qwant = Berbasis di Eropa. Tidak menyimpan riwayat pencarian Anda.
first-run-search-detail-perplexity = Jawaban AI, dengan tautan ke sumber.
first-run-search-detail-wikipedia = Hanya mencari di Wikipedia.
first-run-search-kagi = Kagi memerlukan akun.
first-run-search-kagi-sign-in = Masuk ke Kagi
first-run-search-kagi-open = Jendela baru sudah terbuka. Masuk ke Kagi di jendela itu.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Buka Lagi
first-run-search-kagi-signed-in = Sudah masuk ke Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Masuk atau daftar ke Kagi. Jendela ini tertutup sendiri setelah Anda selesai.

## How much to block

first-run-privacy-heading = Seberapa banyak yang perlu diblokir { -brand-short-name }?
first-run-privacy-off = Tanpa Pemblokiran
first-run-privacy-off-detail = Situs memuat setiap iklan dan pelacak yang dimintanya.
first-run-privacy-balanced = Pemblokiran Seimbang
first-run-privacy-balanced-detail = Memblokir iklan dan pelacak. Sebagian besar situs berfungsi seperti biasa.
first-run-privacy-strict = Pemblokiran Ketat
first-run-privacy-strict-detail = Juga memblokir pop-up kuki, tombol media sosial, dan pelacak dalam tautan. Beberapa situs mungkin tidak berfungsi.
first-run-privacy-always-on = Apa pun pilihan Anda, { -brand-short-name } tetap memperingatkan Anda tentang situs penipuan dan situs perangkat perusak.

## The password manager

first-run-password-manager-heading = Pengelola sandi mana yang Anda gunakan?
first-run-password-manager-body = { -brand-short-name } tidak menyimpan sandi Anda. Pilih pengelola sandi Anda, dan { -brand-short-name } akan memasang ekstensinya.
# The last choice, after the password managers' names.
first-run-password-manager-none = Bukan salah satu dari ini
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Tidak ada ekstensi sandi yang dipasang. Anda dapat memilihnya nanti di Pengaturan › Sandi › Pengelola sandi.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Beberapa hal lagi
first-run-more-body = Anda dapat mengubah pilihan ini nanti di Pengaturan.
first-run-more-on = Aktif
first-run-more-off = Nonaktif
first-run-more-panel-side-title = Panel Workspace
first-run-more-panel-side-text = Pilih sisi jendela tempat panel Workspace berada.
first-run-more-panel-side-left = Kiri
first-run-more-panel-side-right = Kanan
first-run-more-toolbar-title = Bilah alamat
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Pilih letak bilah alamat. Zero-G membuat bilah alamat melayang di atas laman dan menyembunyikan panel Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = Atas
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Asisten AI
first-run-more-agents-text = Izinkan asisten AI di perangkat ini menggunakan { -brand-short-name }. Anda tetap menyetujui setiap asisten lebih dulu.
# A checkbox under the AI assistants setting.
first-run-more-tools = Izinkan situs web menawarkan alat kepada asisten AI
first-run-more-tools-detail = Situs web dapat menawarkan alat kepada agen, seperti mencari di toko atau membandingkan produk. Anda menyetujui setiap situs web lebih dulu.
first-run-more-default-browser-title = Peramban baku
first-run-more-default-browser-text = Jadikan { -brand-short-name } peramban web baku Anda.
first-run-more-default-browser-yes = Ya
first-run-more-default-browser-no = Tidak
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Sinkronkan Workspace Anda langsung dengan perangkat Anda yang lain, sehingga perubahan tiba dalam beberapa detik di jaringan yang sama atau jaringan pribadi seperti Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Selamat datang, { $title }.
first-run-welcome-card = Selamat datang di { -brand-short-name }! Ini Kartu { -brand-short-name } Anda, kenang-kenangan kecil karena telah bergabung dengan { -brand-short-name }. Semoga Anda menyukai Kartu { -brand-short-name } Anda. Mohon sampaikan umpan balik jika ada.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Selamat datang di { -brand-short-name }! Ini Kartu { -brand-short-name } Anda, kenang-kenangan kecil karena telah bergabung dengan { -brand-short-name }. Karena Anda sebelumnya pengguna Arc, kami membawa serta detail Kartu Arc Anda. Semoga Anda menyukai Kartu { -brand-short-name } Anda. Mohon sampaikan umpan balik jika ada.
first-run-welcome-sync-new = Untuk saat ini, tab Anda hanya disimpan di perangkat ini.
first-run-welcome-sync-join = Workspace Anda disinkronkan dengan perangkat Anda yang lain melalui folder yang Anda pilih.
first-run-welcome-sync-here = Workspace Anda disinkronkan melalui folder yang Anda pilih.
first-run-welcome-set-up-sync = Siapkan sinkronisasi
first-run-welcome-importing = { -brand-short-name } sedang membawa informasi Anda dari { $browser }.
first-run-welcome-imported = { -brand-short-name } sudah membawa informasi Anda dari { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Pilih folder yang dipakai bersama oleh perangkat Anda

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Kartu { -brand-short-name }
first-run-card-saved = Tersimpan di folder unduhan Anda sebagai { $file }.
first-run-card-save-failed = Tidak dapat menyimpan gambar.
# The dialog's title.
first-run-card-dialog-title = Kartu { -brand-short-name } Anda
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Di Arc sejak
first-run-card-fact-sval = Di { -brand-short-name } sejak
first-run-card-fact-next = Bintang berikutnya
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = Tab terbuka
first-run-card-stat-favorites = Favorit
first-run-card-stat-pins = Sematan
first-run-card-stat-devices = Perangkat yang pernah disinkronkan
first-run-card-stat-rules = Aturan di Filter saya
first-run-card-stat-blocked = Pelacak dan iklan yang diblokir di perangkat ini
# The button that saves the card's picture.
first-run-card-save = Simpan gambar
first-run-card-done = Selesai

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } tidak menerima nama pengguna dan sandi yang Anda masukkan.
first-run-remote-cloud-sign-in = { $name } tidak menerima info masuk dari { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } menerima nama pengguna dan sandi, tetapi akun itu tidak memiliki akses ke folder yang Anda pilih.
first-run-remote-smb-denied-share = { $host } menerima nama pengguna dan sandi, tetapi akun itu tidak memiliki akses ke folder berbagi yang Anda masukkan.
first-run-remote-cloud-denied = { $name } Anda tidak mengizinkan { -brand-short-name } membuka folder yang Anda pilih.
first-run-remote-smb-gone-folder = { -brand-short-name } tidak dapat menemukan folder yang Anda pilih di { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } tidak dapat menemukan folder berbagi yang Anda masukkan di { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } tidak dapat menemukan folder yang Anda pilih di { $name } Anda.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } tidak dapat menemukan penyimpanan apa pun di { $name } Anda. Buka { $name } di tab peramban untuk menyiapkan penyimpanan Anda, lalu coba lagi.
first-run-remote-cloud-refused = { -brand-short-name } tidak dapat membuka { $name } Anda karena { $name } mengirim balik kesalahan: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } tidak dapat membuka { $name } Anda karena { -brand-short-name } tidak dapat membaca apa yang dikirim balik { $name }.
first-run-remote-cloud-setting-up = { $name } masih menyiapkan penyimpanan Anda. Coba lagi beberapa menit lagi.
first-run-remote-smb-unreachable = { -brand-short-name } tidak dapat menjangkau { $host }. Periksa alamat server dan pastikan perangkat ini berada di jaringan yang sama dengan server.
first-run-remote-cloud-unreachable = { -brand-short-name } tidak dapat menjangkau { $name }. Periksa sambungan internet Anda.
first-run-remote-webdav-sign-in = { $host } tidak menerima nama pengguna dan sandi yang Anda masukkan.
first-run-remote-webdav-denied = { $name } tidak mengizinkan { -brand-short-name } membuka folder itu.
first-run-remote-webdav-gone = { -brand-short-name } tidak dapat menemukan folder WebDAV di { $host }. Periksa alamat server.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } tidak dapat menemukan folder “{ $folder }” di { $name }.
first-run-remote-webdav-not-webdav = { $host } tidak menyediakan WebDAV di alamat yang Anda masukkan. Periksa alamat server.
first-run-remote-webdav-certificate = Perangkat ini tidak memercayai sertifikat yang digunakan { $host }.
first-run-remote-webdav-refused = { -brand-short-name } tidak dapat membuka folder itu karena { $name } mengirim balik kesalahan: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } tidak dapat menjangkau { $host } melalui HTTPS. Periksa alamat server dan sambungan jaringan Anda.
first-run-remote-nextcloud-gone = { -brand-short-name } tidak dapat menemukan berkas Anda di { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } tidak dapat membuka folder di Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } tidak dapat menemukan Nextcloud di { $host }. Periksa alamat server.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } tidak dapat masuk ke Nextcloud.
first-run-remote-make-refused = { -brand-short-name } tidak dapat membuat folder itu karena { $name } mengirim balik kesalahan: { $code }.
first-run-remote-make-not-made = { $name } tidak dapat membuat folder dengan nama itu. Coba nama lain.
first-run-remote-make-denied = { $name } tidak mengizinkan { -brand-short-name } membuat folder itu.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Jika macOS bertanya apakah { -brand-short-name } boleh menggunakan “{ $label }”, pilih Selalu Izinkan.
