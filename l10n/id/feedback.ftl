# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Kirim Umpan Balik
# The name of the field the message is typed in.
feedback-message-label = Pesan
feedback-message-placeholder = Masalah, ide, apa saja. Jika terjadi kesalahan, apa yang sedang Anda lakukan?
feedback-email = Email (opsional)
feedback-reply-title = Tambahkan email jika Anda ingin dibantu
feedback-reply-body = Tanpa alamat email Anda, kami tidak dapat membalas atau membantu memecahkan masalah. Kami membalas semua orang yang menambahkan alamat email.
feedback-privacy-note = { -brand-short-name } hanya mengirim apa yang tercantum di sini. Tidak ada apa pun dalam laporan yang mengidentifikasi Anda kecuali Anda menambahkan email, dan server { -brand-short-name } tidak menyimpan alamat IP Anda.
feedback-cancel = Batal
feedback-send = Kirim
feedback-sending = Mengirim…
# The Send button after a send has failed.
feedback-send-again = Kirim Lagi
feedback-close = Tutup
feedback-thanks = Terima kasih, umpan balik Anda sudah terkirim.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referensi: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Kirim Laporan…
feedback-report-sent = Laporan Terkirim

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Dikirim bersama umpan balik Anda
feedback-list-meta =
    { $count ->
       *[other] { $count } item · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Selalu dikirim
# A mark on a crash that was sent before.
feedback-tag-sent = Terkirim
feedback-too-large = Terlalu besar untuk dikirim
# Opens an item to show exactly what would be sent.
feedback-view = Lihat

## An item opened with View

feedback-back = Kembali
feedback-view-meta = { $size } · persis seperti yang dikirim
feedback-view-meta-too-large = { $size } · terlalu besar untuk dikirim
feedback-crash-explanation = Snapshot kerusakan berbentuk biner, jadi yang ditampilkan di sini adalah isi snapshot. Jika dikirim, snapshot dikirim persis seperti yang ada di disk.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Ukuran
feedback-crash-time = Waktu
# The kind of process that crashed.
feedback-crash-process = Proses
feedback-crash-id = ID kerusakan
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Pustaka yang dimuat proses
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Pustaka yang dimuat proses · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Anotasi kerusakan, dikirim bersama snapshot sebagai extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Tidak dapat menjangkau server umpan balik { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } tidak dapat tersambung ke feedback.sval.app. Periksa sambungan internet Anda serta pengaturan proksi atau firewall, lalu kirim lagi.
feedback-offline-title = Anda sedang luring
feedback-offline-body = Sambungkan ke internet, lalu kirim lagi. Pesan dan pilihan Anda tetap tersimpan.
feedback-server-title = Server umpan balik { -brand-short-name } mengalami masalah
feedback-server-body = feedback.sval.app menjawab dengan kesalahan { $status }. Masalah ini ada di pihak { -brand-short-name }. Coba lagi beberapa menit lagi.
feedback-server-body-no-status = feedback.sval.app tidak menjawab. Masalah ini ada di pihak { -brand-short-name }. Coba lagi beberapa menit lagi.
feedback-rejected-title = Server umpan balik { -brand-short-name } tidak menerima laporan
# Under feedback-rejected-title.
feedback-rejected-body = Server umpan balik menjawab dengan kesalahan { $status }.
feedback-rejected-body-no-status = Server umpan balik tidak menerima laporan.
feedback-collect-title = Tidak dapat mengumpulkan laporan
feedback-collect-body = { -brand-short-name } tidak dapat menyusun apa yang dikirim bersama umpan balik Anda.
feedback-try-again = Coba Lagi

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Versi { -brand-short-name } dan sistem Anda
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, build { $build }, kanal { $channel } · { $rosetta ->
        [true] { $os } pada { $arch }, melalui Rosetta
       *[false] { $os } pada { $arch }
    } · { $troubleshoot ->
        [true] dalam Mode Pemecahan Masalah
       *[false] tidak dalam Mode Pemecahan Masalah
    } · { $locale }
feedback-part-log = Log kesalahan { -brand-short-name }
feedback-part-log-description = Peringatan dan kesalahan terbaru yang ditulis oleh { -brand-short-name } dan oleh kode peramban itu sendiri. Tanpa alamat, jalur berkas, atau nama.
feedback-part-state = Keadaan { -brand-short-name }
feedback-part-state-description = Apakah sinkronisasi dan Crosslink Sync berfungsi, pengaturan perlindungan Anda, pembaruan terakhir Anda, dan berapa lama { -brand-short-name } sudah berjalan. Jumlah perangkat, jendela, Workspace, grup, Split, tab, sematan, Favorit, dan agen tersanding Anda. Tanpa nama, judul, atau alamat.
feedback-part-system = Memori, disk, dan desktop
feedback-part-system-description = Memori dan ruang disk kosong perangkat ini yang dibulatkan, serta jumlah dan penggunaan memori proses { -brand-short-name }. Di Linux, lingkungan desktop Anda, Wayland atau X11, dan paket { -brand-short-name }.
feedback-part-prefs = Pengaturan peramban yang Anda ubah
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Nama dan nilai setiap pengaturan yang tidak lagi bernilai baku, seperti browser.startup.page = 3. Pengaturan yang berisi teks, seperti beranda Anda, hanya ditampilkan sebagai "(changed)".
feedback-part-extensions = Ekstensi terpasang · { $count }
feedback-part-extensions-description = Nama, ID, versi, apakah setiap ekstensi aktif, dan apakah ekstensi berfungsi dengan { -brand-short-name }. Bukan berkas ekstensi atau pengaturannya.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Nama, ID, versi, apakah setiap ekstensi aktif, dan apakah ekstensi berfungsi dengan { -brand-short-name }. Bukan berkas ekstensi atau pengaturannya.
feedback-part-extensions-description-more = { $names }, dan { $more } lainnya. Nama, ID, versi, apakah setiap ekstensi aktif, dan apakah ekstensi berfungsi dengan { -brand-short-name }. Bukan berkas ekstensi atau pengaturannya.
feedback-part-graphics = Kartu grafis dan driver
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } dengan { $compositor }, beserta versi drivernya. Fitur akselerasi perangkat keras mana yang nonaktif atau gagal, serta ukuran, laju penyegaran, penskalaan, dan status HDR setiap layar.
feedback-part-graphics-description-no-gpu = Kartu grafis Anda dengan { $compositor }, beserta versi drivernya. Fitur akselerasi perangkat keras mana yang nonaktif atau gagal, serta ukuran, laju penyegaran, penskalaan, dan status HDR setiap layar.
feedback-part-graphics-description-no-compositor = { $gpu } dengan kompositornya, beserta versi drivernya. Fitur akselerasi perangkat keras mana yang nonaktif atau gagal, serta ukuran, laju penyegaran, penskalaan, dan status HDR setiap layar.
feedback-part-graphics-description-unknown = Kartu grafis Anda dengan kompositornya, beserta versi drivernya. Fitur akselerasi perangkat keras mana yang nonaktif atau gagal, serta ukuran, laju penyegaran, penskalaan, dan status HDR setiap layar.
feedback-part-crashes = Daftar kerusakan · { $count }
feedback-part-crashes-description = ID dan waktu setiap kerusakan terbaru. Bukan snapshotnya.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Snapshot kerusakan peramban · { $time }
feedback-crash-title-content = Snapshot kerusakan tab · { $time }
feedback-crash-title-other = Snapshot kerusakan proses { $process } · { $time }
feedback-crash-description-main = Salinan memori proses utama { -brand-short-name }, dan pustaka yang dimuat proses itu.
feedback-crash-description-content = Salinan memori tab yang rusak, dan pustaka yang dimuat tab itu.
feedback-crash-description-other = Salinan memori proses { $process } yang rusak, dan pustaka yang dimuat proses itu.
# A warning under a crash snapshot's description.
feedback-crash-warning = Mungkin berisi bagian dari laman yang sedang Anda buka.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Kerusakan · { $time }
feedback-crash-sent-description = Sudah dikirim dari dialog kerusakan yang muncul setelah kerusakan ini.
