# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Unduhan
downloads-clear-list = Bersihkan daftar
# The name of the switch between the two views below.
downloads-views-label = Tampilkan unduhan dari
downloads-view-this-workspace = Workspace Ini
downloads-view-all-workspaces = Semua Workspace

## The panel with no downloads to list

downloads-empty-title = Belum ada unduhan
downloads-empty-title-this-workspace = Tidak ada unduhan di Workspace ini
downloads-empty-body-any-workspace = Berkas yang Anda unduh di Workspace mana pun muncul di daftar ini.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Berkas yang Anda unduh di jendela ini muncul di daftar ini.
downloads-empty-body-elsewhere = Workspace Anda yang lain memiliki unduhan.
downloads-empty-show-all = Tampilkan semua Workspace

## The button beside a download, and the row's menu

downloads-action-show = Tampilkan di Folder
downloads-action-cancel = Batalkan Unduhan
downloads-action-retry = Coba Lagi
downloads-action-review = Tinjau Unduhan
downloads-remove-from-list = Hapus dari daftar
downloads-menu-pause = Jeda
downloads-menu-resume = Lanjutkan
downloads-menu-open = Buka
downloads-menu-go-to-page = Buka Laman Unduhan
downloads-menu-copy-link = Salin Tautan Unduhan
downloads-menu-delete-file = Hapus Berkas

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Memulai
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = { $time } tersisa
downloads-status-left-rate = { $time } tersisa, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Beberapa detik tersisa
downloads-status-left-soon-rate = Beberapa detik tersisa, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Dibuka dalam { $time }
downloads-status-opens-soon = Dibuka dalam beberapa detik
downloads-status-opens-when-done = Dibuka setelah selesai
downloads-status-paused = Dijeda pada { $transfer }
downloads-status-done = Selesai
downloads-status-done-size-site = { $size } dari { $site }
downloads-status-done-site = Dari { $site }
downloads-status-missing = Berkas dipindahkan atau hilang
downloads-status-deleted = Berkas dihapus
downloads-status-failed = Unduhan gagal
downloads-status-canceled = Dibatalkan

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/dtk
downloads-duration-seconds = { $seconds } dtk
downloads-duration-minutes = { $minutes } mnt
downloads-duration-hours = { $hours } jam
downloads-duration-hours-minutes = { $hours } jam { $minutes } mnt

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Dari { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Dari { $name } (Workspace agen)
downloads-from-deleted-workspace = Dari Workspace yang sudah dihapus
downloads-from-unknown-tab = Dari tab yang tidak dapat ditemukan { -brand-short-name }
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Workspace Tidak Dikenal

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } mencoba mengunduh beberapa berkas.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Unduhan dari { $site } disetel ke Jangan Pernah Izinkan.
downloads-stopped-status = { -brand-short-name } menghentikan unduhan.
downloads-stopped-allow-once = Izinkan Sekali
downloads-stopped-always-allow = Selalu Izinkan
downloads-stopped-dont-allow = Jangan Izinkan
downloads-stopped-never-allow = Jangan Pernah Izinkan
downloads-stopped-site-settings = Pengaturan Situs

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Kembali
downloads-review-learn-more = Pelajari lebih lanjut
downloads-review-delete = Hapus Berkas
downloads-review-open = Buka Berkas
downloads-review-allow = Izinkan Unduhan
downloads-blocked-parental-status = Diblokir oleh kontrol orang tua
downloads-blocked-parental-title = Diblokir oleh kontrol orang tua
downloads-blocked-parental-body = Kontrol orang tua di perangkat ini tidak mengizinkan berkas ini.
downloads-blocked-organization-status = Diblokir oleh organisasi Anda
downloads-blocked-organization-title = Organisasi Anda memblokir berkas ini
downloads-blocked-organization-body = Perangkat lunak keamanan organisasi Anda tidak mengizinkan berkas ini di perangkat ini.
downloads-flagged-organization-status = Ditandai oleh organisasi Anda
downloads-flagged-organization-title = Organisasi Anda menandai berkas ini
downloads-flagged-organization-body = Perangkat lunak keamanan organisasi Anda memperingatkan tentang berkas ini. Izinkan unduhan hanya jika Anda memercayai situs asal berkas ini.
downloads-uncommon-status = Tidak umum diunduh
downloads-uncommon-title = Berkas ini tidak umum diunduh
downloads-uncommon-body = Hanya sedikit orang yang mengunduh berkas ini, sehingga { -brand-short-name } tidak dapat memastikan apakah berkas ini aman. Izinkan unduhan hanya jika Anda memercayai situs asal berkas ini.
downloads-unwanted-status = Mungkin perangkat lunak yang tidak diinginkan
downloads-unwanted-title = Berkas ini mungkin perangkat lunak yang tidak diinginkan
downloads-unwanted-body = Perangkat lunak yang tidak diinginkan dapat mengubah perangkat atau pengaturan Anda dengan cara yang tidak Anda minta.
downloads-insecure-status = Diunduh tanpa enkripsi
downloads-insecure-title = Berkas ini datang melalui sambungan tanpa enkripsi
downloads-insecure-body = Seseorang di jaringan Anda bisa saja mengubah berkas ini dalam perjalanan ke Anda. Jika situs menyediakan berkas ini di alamat https, unduh berkas dari alamat tersebut.
downloads-harmful-status = Diketahui berbahaya
downloads-harmful-title = Berkas ini dapat membahayakan perangkat Anda
downloads-harmful-body = Berkas ini diketahui berbahaya.
