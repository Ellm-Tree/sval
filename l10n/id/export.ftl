# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Peramban lain
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (data lengkap)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace Tanpa Judul
export-untitled-group = Grup tanpa nama
# The title of the window that picks where to save the file.
export-pick-title = Ekspor
# The names of the file, before its extension.
export-file-name = { -brand-short-name } untuk { $browser } { $day }
export-file-name-complete = Data { -brand-short-name } { $day }
export-failed = Tidak dapat menyimpan berkas. Coba tempat lain.
export-saved = Tersimpan.
export-done = Selesai
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Ekspor ke peramban lain
export-lede = Setiap Workspace menjadi folder markah, dan Favorit masuk ke bilah favorit peramban baru.
export-targets-label = Peramban tujuan Anda
export-choices-label = Yang diekspor
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = Favorit
export-history = Riwayat
# Shown when export-target-complete is chosen.
export-complete-note = Berkas ini berisi semua yang disimpan { -brand-short-name } di perangkat ini, didekripsi menjadi JSON biasa: Workspace, Favorit, riwayat, dan pengaturan. Berkas ini tidak menyertakan kunci apa pun.
export-cancel = Batal
# The button that picks where to save the file.
export-confirm = Ekspor…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Di Chrome, pilih Bookmark dan daftar › Impor bookmark dan setelan, lalu File HTML Bookmark, dan pilih berkas ini.
export-notice-edge = Di Edge, buka Pengaturan › Profil › Impor data browser, pilih Favorit atau bookmark file HTML, dan pilih berkas ini.
export-notice-edge-open = Untuk membuka Workspace sebagai grup tab, klik kanan folder Workspace itu dan pilih Buka semua di grup tab baru. Untuk menjadikan Workspace itu ruang kerja Edge, buka folder di jendela baru dan pilih Buat ruang kerja.
export-notice-brave = Di Brave, pilih Bookmark › Impor bookmark dan setelan, lalu File HTML Bookmark, dan pilih berkas ini.
export-notice-vivaldi = Di Vivaldi, pilih Berkas › Impor dari Aplikasi atau Berkas, lalu berkas HTML markah, dan pilih berkas ini.
export-notice-opera = Di Opera, buka Pengaturan › Impor bookmark dan pengaturan, pilih File HTML Bookmark, dan pilih berkas ini.
export-notice-arc = Arc hanya mengimpor dari peramban lain, jadi impor berkas ini ke Chrome lebih dulu: Bookmark dan daftar › Impor bookmark dan setelan › File HTML Bookmark. Setelah itu, impor dari Chrome di Arc.
export-notice-dia = Dia hanya mengimpor dari peramban lain, jadi impor berkas ini ke Chrome lebih dulu: Bookmark dan daftar › Impor bookmark dan setelan › File HTML Bookmark. Setelah itu, impor dari Chrome di Dia.
export-notice-firefox = Di Firefox, buka Pengaturan › Umum › Impor Data, pilih Markah dari berkas HTML, dan pilih berkas ini.
export-notice-zen = Di Zen, buka Pengaturan › Umum › Impor Data, pilih Markah dari berkas HTML, dan pilih berkas ini.
export-notice-safari = Di Safari, pilih File › Impor Data Penelusuran dari File atau Folder, dan pilih berkas ini.
export-notice-safari-open = Untuk membuka Workspace sebagai Grup Tab, Control-klik folder Workspace itu dan pilih Buka di Grup Tab Baru.
export-notice-other = Impor berkas ini dari pengaturan markah peramban Anda, di tempat peramban menawarkan berkas HTML markah.
export-notice-other-open = Setiap Workspace adalah satu folder, dengan grup-grupnya sebagai folder di dalamnya.
export-notice-complete = Berkas ini berisi semua yang disimpan { -brand-short-name }, sebagai JSON biasa, dengan README yang menjelaskan isinya.
export-notice-complete-keep = Berkas ini tidak dienkripsi, jadi simpan di tempat yang hanya bisa Anda jangkau.
# For Chrome and Brave.
export-notice-open-tab-group = Untuk membuka Workspace sebagai grup tab, klik kanan folder Workspace itu dan pilih Buka semua di grup tab baru.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Setiap Workspace adalah folder berisi tab-tabnya. Buka folder untuk mendapatkan kembali tab itu.
# For Arc and Dia.
export-notice-arrives-as-folder = Setiap Workspace tiba sebagai folder berisi tab-tabnya.
# For Firefox and Zen.
export-notice-firefox-places = Favorit masuk ke bilah alat markah, dan setiap Workspace menjadi folder di bawah Markah Lain.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Hari ini pukul { $time }
backup-when-yesterday = Kemarin pukul { $time }
backup-when-day = { $day } pukul { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, saat { -brand-short-name } dibuka
backup-label-before-delete = { $when }, sebelum Anda menghapus grup atau Workspace
backup-description =
    { $workspaces ->
       *[other] { $workspaces } Workspace
    }, { $tabs ->
       *[other] { $tabs } tab
    }
backup-none-title = { -brand-short-name } tidak memiliki cadangan untuk dipulihkan
backup-none-body = { -brand-short-name } mencadangkan Workspace Anda sekali sehari.
backup-ok = OK
backup-restore-title = Pulihkan Workspace Anda?
backup-restore-body = Mengganti Workspace Anda dengan cadangan yang dipilih di semua perangkat. { -brand-short-name } akan membuat cadangan Workspace Anda saat ini lebih dulu agar Anda dapat mengurungkannya.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } dimulai ulang dengan Workspace dari cadangan yang Anda pilih.
# The label of the list of backups.
backup-choices-label = Cadangan dari
backup-restore = Pulihkan
backup-failed-title = { -brand-short-name } tidak dapat memulihkan cadangan
backup-failed-body = Workspace Anda tidak berubah.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Sidik jari { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Simpan kunci sinkronisasi Anda
# The name of the saved file, before its extension.
backup-key-file-name = Kunci sinkronisasi { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Kunci sinkronisasi { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Kunci sinkronisasi membuka Workspace { -brand-short-name } Anda yang disinkronkan. Hanya perangkat Anda yang memiliki kunci sinkronisasi. Simpan kunci sinkronisasi dalam catatan aman di pengelola sandi. Jangan pernah menyimpan kunci sinkronisasi di folder sinkronisasi. Jika Anda kehilangan semua perangkat, siapkan { -brand-short-name } di perangkat baru. Pilih “Saya menggunakan { -brand-short-name } di perangkat lain”, lalu folder sinkronisasi, lalu “Pulihkan dari cadangan”. Tempel kode di atas.
backup-key-save-failed = { -brand-short-name } tidak dapat menyimpan kunci sinkronisasi di tempat yang dipilih. Pilih tempat lain, atau salin kunci sinkronisasi.
# Shown on the Copy button once the key is copied.
backup-key-copied = Disalin
backup-key-copied-status = { -brand-short-name } sudah menyalin kunci sinkronisasi. Tempel kunci sinkronisasi ke catatan aman di pengelola sandi.
backup-key-refused = { -brand-short-name } tidak dapat menyimpan kunci sinkronisasi di folder sinkronisasi. Siapa pun yang dapat membuka folder sinkronisasi bisa membaca Workspace Anda dengan kunci itu. Pilih tempat lain.
backup-key-warned = { -brand-short-name } sudah menyimpan kunci sinkronisasi. Berkas itu berada di akun cloud yang sama dengan folder sinkronisasi. Siapa pun yang masuk ke akun cloud itu bisa membaca Workspace Anda. Pengelola sandi adalah tempat yang lebih aman untuk kunci sinkronisasi.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Cadangkan kunci sinkronisasi Anda
backup-key-body = Kunci sinkronisasi membuka Workspace Anda yang disinkronkan. Hanya perangkat Anda yang memiliki kunci sinkronisasi. Simpan salinannya di tempat yang aman.
# The button that copies the sync key.
backup-key-copy = Salin
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Simpan kunci sinkronisasi di pengelola sandi
backup-key-step-copy = Tekan Salin.
backup-key-step-note = Di 1Password, Bitwarden, Apple Passwords, atau pengelola sandi lain, buat catatan aman bernama “Kunci sinkronisasi { -brand-short-name }”. Tempel kode ke dalam catatan itu.
backup-key-step-restore = Jika Anda kehilangan semua perangkat, siapkan { -brand-short-name } di perangkat baru. Pilih folder sinkronisasi, lalu “Pulihkan dari cadangan”.
backup-key-other-ways = Anda juga dapat menyimpan kunci sinkronisasi ke berkas atau mencetaknya. Jangan pernah menyimpan kunci sinkronisasi di folder sinkronisasi.
backup-key-print = Cetak…
backup-key-save = Simpan ke berkas…
backup-key-done = Selesai
