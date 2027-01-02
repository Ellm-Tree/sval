# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Tab terbuka
launcher-section-favorites =
    .label = Sematan dan Favorit
launcher-section-history =
    .label = Riwayat
launcher-section-suggestions =
    .label = Saran pencarian

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Tab terkini

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Situs yang sering dikunjungi

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Pencarian terkini

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Kalkulator
launcher-section-convert =
    .label = Konversi
launcher-section-date =
    .label = Tanggal
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Cari
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Perhitungan terkini

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, di { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Perintah { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Ke { $name }
launcher-command-go-to-workspace-synonyms = workspace, ruang kerja, pindah, beralih, switch
launcher-command-go-to-workspace-description = Tampilkan tab Workspace itu di jendela ini
launcher-command-next-workspace = Workspace Berikutnya
launcher-command-next-workspace-synonyms = pindah workspace, beralih workspace, maju, selanjutnya, ruang kerja, space
launcher-command-next-workspace-description = Tampilkan Workspace berikutnya dalam daftar Anda di jendela ini
launcher-command-previous-workspace = Workspace Sebelumnya
launcher-command-previous-workspace-synonyms = pindah workspace, beralih workspace, mundur, kembali, ruang kerja, space
launcher-command-previous-workspace-description = Tampilkan Workspace sebelumnya dalam daftar Anda di jendela ini
launcher-command-new-workspace = Workspace Baru
launcher-command-new-workspace-synonyms = tambah workspace, buat workspace, ruang kerja, space
launcher-command-new-workspace-description = Mulai Workspace kosong untuk sekumpulan tab baru
launcher-command-rename-workspace = Ganti Nama Workspace
launcher-command-rename-workspace-synonyms = edit workspace, ubah nama, nama, warna, emoji, color
launcher-command-rename-workspace-description = Ubah nama, warna, dan emoji Workspace ini
launcher-command-move-tab = Pindahkan tab ini ke…
launcher-command-move-tab-synonyms = kirim tab, workspace, ruang kerja
launcher-command-move-tab-description = Kirim tab yang sedang Anda buka ke Workspace lain
launcher-command-rename-tab = Ganti nama tab ini
launcher-command-rename-tab-synonyms = nama, judul, label, ubah nama
launcher-command-rename-tab-description = Beri tab ini nama buatan Anda sendiri
launcher-command-remove-tab-name = Hapus nama tab ini
launcher-command-remove-tab-name-synonyms = bersihkan nama, setel ulang nama, urungkan ganti nama, judul laman, pakai judul
launcher-command-remove-tab-name-description = Tampilkan lagi judul laman pada tab
launcher-command-pin = Sematkan tab ini
launcher-command-pin-synonyms = pin, simpan, tempel, sematan
launcher-command-pin-description = Jadikan tab ini sematan di atas tab Anda di setiap Workspace
launcher-command-pin-here = Sematkan tab ini ke Workspace ini
launcher-command-pin-here-synonyms = pin, simpan, tempel, hanya di sini, workspace ini
launcher-command-pin-here-description = Jadikan tab ini sematan di atas tab Anda hanya di Workspace ini
launcher-command-unpin = Pindahkan sematan ini ke Favorit
launcher-command-unpin-synonyms = lepas sematan, hapus sematan, unpin, favorit
launcher-command-unpin-description = Lepas sematan dan simpan lamannya di Favorit
launcher-command-add-favorite = Tambahkan ke Favorit
launcher-command-add-favorite-synonyms = markah, bookmark, bintang, favorit, simpan laman
launcher-command-add-favorite-description = Simpan laman ini ke Favorit Anda
launcher-command-manage-favorites = Kelola Favorit
launcher-command-manage-favorites-synonyms = markah, bookmark, atur, edit favorit, pustaka
launcher-command-manage-favorites-description = Pindahkan, ganti nama, dan hapus banyak Favorit sekaligus
launcher-command-copy-address = Salin alamat
launcher-command-copy-address-synonyms = url, tautan, link, salin tautan
launcher-command-copy-address-description = Taruh alamat laman di papan klip
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Alamat disalin
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Alamat disalin
launcher-command-copy-clean-address = Salin alamat bersih
launcher-command-copy-clean-address-synonyms = url, tautan, link, salin tautan, tautan bersih, pelacakan, tracking, utm
launcher-command-copy-clean-address-description = Salin alamat laman tanpa parameter pelacakan
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Alamat bersih disalin
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Alamat bersih disalin
launcher-command-copy-markdown-link = Salin tautan Markdown
launcher-command-copy-markdown-link-synonyms = md, tautan, link, salin tautan, judul
launcher-command-copy-markdown-link-description = Salin judul dan alamat laman sebagai tautan Markdown
launcher-command-unload-tab = Tidurkan tab ini
launcher-command-unload-tab-synonyms = tidur, memori, bebaskan, tangguhkan, unload, suspend, sleep
launcher-command-unload-tab-description = Bebaskan memori tab ini sampai Anda kembali ke tab ini
launcher-command-keep-tab-loaded = Biarkan tab ini terjaga
launcher-command-keep-tab-loaded-synonyms = tetap dimuat, jangan tidur, terjaga, memori, latar belakang
launcher-command-keep-tab-loaded-description = Cegah { -brand-short-name } menidurkan tab ini
launcher-command-let-tab-unload = Izinkan tab ini tidur
launcher-command-let-tab-unload-synonyms = terjaga, tetap dimuat, tidur, memori, unload, sleep
launcher-command-let-tab-unload-description = Izinkan { -brand-short-name } menidurkan tab ini untuk menghemat memori
launcher-command-duplicate = Gandakan tab
launcher-command-duplicate-synonyms = salin tab, duplikat, klon, tab
launcher-command-duplicate-description = Buka salinan kedua laman ini di tab baru
launcher-command-archive = Arsipkan tab ini
launcher-command-archive-synonyms = simpan, singkirkan, menganggur, nanti, arsip
launcher-command-archive-description = Pindahkan tab ini ke Riwayat › Tab Terarsip
launcher-command-reopen-tab = Buka kembali tab yang ditutup
launcher-command-reopen-tab-synonyms = urungkan tutup, pulihkan tab, tab tertutup
launcher-command-reopen-tab-description = Kembalikan tab yang terakhir Anda tutup
launcher-command-mute = Bisukan tab
launcher-command-mute-synonyms = suara, audio, senyap, diam, mute
launcher-command-mute-description = Matikan suara dari tab ini
launcher-command-unmute = Suarakan tab
launcher-command-unmute-synonyms = suara, audio, unmute
launcher-command-unmute-description = Nyalakan lagi suara tab ini
launcher-command-reader-view = Tampilan baca
launcher-command-reader-view-synonyms = membaca, artikel, baca, reader
launcher-command-reader-view-description = Tampilkan artikel tanpa bagian situs lain di sekitarnya
launcher-command-split-with = Split dengan…
launcher-command-split-with-synonyms = berdampingan, bersebelahan, bagian, belah, tampilan split, split view
launcher-command-split-with-description = Tampilkan tab ini di sebelah tab lain dalam Split
launcher-command-close-split = Tutup Split
launcher-command-close-split-synonyms = pisahkan, akhiri split, lepas split
launcher-command-close-split-description = Pisahkan Split menjadi tab tunggal
launcher-command-swap-panes = Tukar bagian
launcher-command-swap-panes-synonyms = balik, tukar, split
launcher-command-swap-panes-description = Tukar sisi kedua tab dalam Split
launcher-command-toggle-panel = Tampilkan atau sembunyikan panel Workspace
launcher-command-toggle-panel-synonyms = bilah samping, sidebar, panel, panel workspace, tab
launcher-command-toggle-panel-description = Tampilkan atau sembunyikan daftar tab Anda di sisi jendela
launcher-command-enter-full-screen = Masuk ke layar penuh
launcher-command-enter-full-screen-synonyms = layar penuh, fullscreen, presentasi
launcher-command-enter-full-screen-description = Penuhi seluruh layar dengan jendela ini
launcher-command-exit-full-screen = Keluar dari layar penuh
launcher-command-exit-full-screen-synonyms = layar penuh, fullscreen, keluar, pulihkan
launcher-command-exit-full-screen-description = Kecilkan kembali jendela dari memenuhi layar
launcher-command-create-markup = Buat Markup
launcher-command-create-markup-synonyms = markup, anotasi, tandai, sorot, sorotan, catatan, komentar, tugas, to-do, todo, umpan balik
launcher-command-create-markup-description = Sorot teks dan sematkan tugas serta komentar ke laman ini
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Tautan disalin beserta Catatan Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Laman ini memiliki terlalu banyak catatan atau balasan untuk dibagikan
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } dapat membagikan hingga { $notes } catatan dan { $replies } balasan dari satu laman.
launcher-command-exit-markup = Keluar dari Markup
launcher-command-exit-markup-synonyms = markup, anotasi, tandai, selesai, keluar
launcher-command-exit-markup-description = Berhenti membuat Markup di laman ini
launcher-command-enter-zero-g = Masuk ke Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, bilah alamat melayang, imersif, bebas gangguan, fokus, kaca
launcher-command-enter-zero-g-description = Sembunyikan panel Workspace dan buat bilah alamat melayang di atas laman
launcher-command-exit-zero-g = Keluar dari Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, bilah alamat melayang, keluar, pulihkan, bilah alat
launcher-command-exit-zero-g-description = Kembalikan bilah alat dan panel Workspace seperti sebelum Zero-G
launcher-command-site-privacy = Privasi dan Keamanan
launcher-command-site-privacy-synonyms = situs, pelacak, izin, perisai, perlindungan
launcher-command-site-privacy-description = Lihat apa yang diblokir { -brand-short-name } di situs ini dan ubah perlindungan situs ini
launcher-command-site-settings = Pengaturan situs
launcher-command-site-settings-synonyms = izin, kamera, mikrofon, lokasi, notifikasi, media, putar otomatis, autoplay, javascript
launcher-command-site-settings-description = Pilih apa yang boleh digunakan situs ini, seperti kamera dan lokasi Anda
launcher-command-style-site = Colorshift situs ini
launcher-command-style-site-synonyms = colorshift, gaya, warna, mode gelap, dark mode, fon, font, tema, tampilan
launcher-command-style-site-description = Ubah warna dan fon situs ini
launcher-command-clear-site-data = Bersihkan data situs
launcher-command-clear-site-data-synonyms = kuki, cookie, keluar, lupakan situs
launcher-command-clear-site-data-description = Hapus kuki dan data tersimpan situs ini
launcher-command-block-javascript = Blokir JavaScript
launcher-command-block-javascript-description = Hentikan skrip berjalan di situs ini
launcher-command-allow-javascript = Izinkan JavaScript
launcher-command-allow-javascript-description = Izinkan skrip berjalan lagi di situs ini
launcher-command-javascript-synonyms = js, skrip, script, javascript
launcher-command-give-back = Kembalikan Workspace
launcher-command-give-back-synonyms = agen, agent, kembalikan kendali
launcher-command-give-back-description = Serahkan kembali Workspace ini kepada agen yang kendalinya Anda ambil
launcher-command-agent-settings = Pengaturan akses agen
launcher-command-agent-settings-synonyms = agen, agent, mcp, penyandingan, pairing
launcher-command-agent-settings-description = Aktifkan akses agen, sambungkan aplikasi AI, dan pilih apa yang boleh dilakukan setiap agen tersanding
launcher-command-settings-general = Pengaturan umum
launcher-command-settings-general-description = Jadikan { -brand-short-name } peramban baku Anda, serta ubah beranda, bahasa, dan kinerja
launcher-command-settings-appearance = Pengaturan tampilan
launcher-command-settings-appearance-description = Ubah tema, tata letak jendela, bilah alamat, perbesaran, fon, dan kontras
launcher-command-settings-tabs = Pengaturan tab
launcher-command-settings-tabs-description = Ubah kapan tab yang menganggur diarsipkan dan cara Anda berpindah antartab
launcher-command-settings-links = Pengaturan tautan
launcher-command-settings-links-description = Pilih tempat terbukanya tautan dari aplikasi lain dan tautan di dalam laman
launcher-command-settings-search = Pengaturan pencarian dan Launcher
launcher-command-settings-search-description = Pilih mesin pencari Anda dan apa yang disarankan Launcher
launcher-command-settings-downloads = Pengaturan unduhan
launcher-command-settings-downloads-description = Pilih tempat berkas disimpan dan apa yang membuka setiap jenis berkas
launcher-command-settings-privacy = Pengaturan privasi dan perlindungan
launcher-command-settings-privacy-description = Ubah pemblokiran iklan dan pelacak, perlindungan sidik jari, dan sambungan aman
launcher-command-settings-history = Pengaturan riwayat dan data
launcher-command-settings-history-description = Pilih apa yang diingat { -brand-short-name }, serta bersihkan kuki dan data situs
launcher-command-settings-passwords = Pengaturan sandi
launcher-command-settings-passwords-description = Pilih pengelola sandi Anda dan kelola kunci keamanan
launcher-command-settings-sites = Pengaturan semua situs
launcher-command-settings-sites-description = Lihat dan ubah apa yang boleh digunakan setiap situs
launcher-command-settings-sync = Pengaturan sinkronisasi dan perangkat
launcher-command-settings-sync-description = Sinkronkan Workspace Anda dan lihat perangkat Anda
launcher-command-settings-keyboard = Pengaturan pintasan papan ketik
launcher-command-settings-keyboard-description = Lihat dan ubah pintasan papan ketik { -brand-short-name }
launcher-command-settings-synonyms = preferensi, opsi, setelan, settings, preferences, options
launcher-command-downloads = Unduhan
launcher-command-downloads-synonyms = berkas, file, diunduh, download
launcher-command-downloads-description = Lihat berkas yang sudah Anda unduh
launcher-command-extensions = Ekstensi
launcher-command-extensions-synonyms = pengaya, add-on, addon, plugin
launcher-command-extensions-description = Tambahkan, hapus, dan atur ekstensi Anda
launcher-command-new-peek = Jendela Peek Baru
launcher-command-new-peek-synonyms = Peek, sekali pakai, sementara
launcher-command-new-peek-description = Buka Peek kosong untuk laman yang tidak akan Anda simpan di Workspace
launcher-command-private-window = Jendela pribadi baru
launcher-command-private-window-synonyms = incognito, penyamaran, penjelajahan pribadi, mode pribadi
launcher-command-private-window-description = Menjelajah tanpa menyimpan riwayat atau kuki setelah jendela ditutup
launcher-command-print = Cetak
launcher-command-print-synonyms = pencetak, printer, print
launcher-command-print-description = Kirim laman ini ke pencetak
launcher-command-save-pdf = Simpan sebagai PDF
launcher-command-save-pdf-synonyms = pdf, ekspor
launcher-command-save-pdf-description = Buka pratinjau cetak, disetel untuk menyimpan laman sebagai PDF
launcher-command-screenshot = Buat tangkapan layar
launcher-command-screenshot-synonyms = tangkap layar, screenshot, ss
launcher-command-screenshot-description = Tangkap seluruh atau sebagian laman sebagai gambar
launcher-command-translate = Terjemahkan teks
launcher-command-translate-synonyms = bahasa, terjemahan, translate
launcher-command-translate-description = Buka tab yang menerjemahkan teks yang Anda ketik atau tempel
launcher-command-clear-history = Bersihkan riwayat
launcher-command-clear-history-synonyms = hapus riwayat, lupakan, tembolok, cache, kuki, cookie
launcher-command-clear-history-description = Pilih riwayat, kuki, dan tembolok mana yang akan dihapus
launcher-command-restart = Mulai ulang { -brand-short-name }
launcher-command-restart-synonyms = restart, reboot, buka ulang
launcher-command-restart-description = Tutup dan buka kembali { -brand-short-name } beserta tab Anda
launcher-command-inspect = Inspeksi laman
launcher-command-inspect-synonyms = devtools, alat pengembang, inspektur, inspector
launcher-command-inspect-description = Buka alat pengembang di laman ini
launcher-command-view-source = Lihat kode sumber laman
launcher-command-view-source-synonyms = sumber, kode sumber, source, html
launcher-command-view-source-description = Tampilkan HTML laman ini
launcher-command-color-picker = Pemilih warna
launcher-command-color-picker-synonyms = warna, pipet, color, eyedropper
launcher-command-color-picker-description = Ambil warna dari mana saja di laman ini
launcher-command-history = Riwayat
launcher-command-history-synonyms = dikunjungi, laman lama, arsip, history
launcher-command-history-description = Cari laman yang pernah Anda kunjungi

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Pilih Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Pilih tab
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Tab
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Saat ini
launcher-choice-new-workspace = Workspace Baru…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Workspace Baru “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Kembali
    .title = Kembali

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Buka
launcher-hint-search = Cari
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Buka di tab baru
launcher-hint-search-new-tab = Cari di tab baru
launcher-hint-switch-tab = Beralih ke tab
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Beralih ke { $workspace }
launcher-hint-pin = Ke sematan
launcher-hint-favorite = Ke Favorit
launcher-hint-run = Jalankan
launcher-hint-choose = Pilih
launcher-hint-move-here = Pindahkan ke sini
launcher-hint-split = Split
launcher-hint-create = Buat
# On the answer card, which Enter copies.
launcher-hint-copy = Salin
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Gunakan

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Pilih
launcher-foot-open = Buka
launcher-foot-new-tab = Tab baru
launcher-foot-new-peek = Peek baru
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Buka Workspace di jendela baru
launcher-foot-split = Split
launcher-foot-split-with-tab = Split dengan tab ini
launcher-foot-remove = Hapus
launcher-foot-runs-anywhere = Menjalankan perintah ini dari mana saja
launcher-foot-no-shortcut = Tanpa pintasan
launcher-foot-opens-list = Membuka daftar
launcher-foot-back = Kembali
launcher-foot-close = Tutup
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Bentuk lain
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Perhitungan terkini

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Salin
    .aria-label = Salin jawaban
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Disalin
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Selesaikan hitungan untuk memperbarui jawaban

# The small labels of the answer's other forms.
launcher-answer-form-hex = Heksa
launcher-answer-form-binary = Biner
launcher-answer-form-fraction = Pecahan
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Dibulatkan
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Ilmiah
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Minggu
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Hari kerja

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Panjang
launcher-answer-kind-mass = Berat
launcher-answer-kind-speed = Kecepatan
launcher-answer-kind-angle = Sudut
launcher-answer-kind-force = Gaya
launcher-answer-kind-temperature = Suhu
launcher-answer-kind-timezone = Zona waktu
launcher-answer-kind-data = Ukuran data

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
       *[other] hari
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
       *[other] { $weeks } minggu
    }, { $days ->
       *[other] { $days } hari
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, di Workspace { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Cari, buka tab, atau jalankan perintah

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Buka Launcher
launcher-keys-new-tab = Buka di tab baru
launcher-keys-new-peek = Buka di Peek
launcher-keys-split = Buka di sebelah tab ini dalam Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tip: Tekan <kbd>{ $key }</kbd> untuk mencari, berpindah tab, atau menjalankan perintah.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Pilih apa yang ditampilkan Launcher saat Anda mengetik, dan berapa baris untuk tiap bagian. Seret baris untuk mengubah urutan.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Jumlah baris { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } mengirim apa yang Anda ketik ke mesin pencari baku Anda.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Hal-hal yang dapat dilakukan { -brand-short-name }, seperti Workspace Baru atau Salin alamat bersih.
# The switch under Search suggestions.
launcher-settings-private = Tampilkan saran pencarian di jendela pribadi juga
