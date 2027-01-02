# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Tampilkan di Finder
        [win] Tampilkan di File Explorer
       *[other] Tampilkan di Berkas
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Hentikan sinkronisasi
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Pilih folder sinkronisasi
settings-sync-folder-not-changed = { -brand-short-name } tidak dapat mengubah folder sinkronisasi.
settings-sync-folder-not-opened = { -brand-short-name } tidak dapat membuka folder itu.
settings-sync-sync-failed = { -brand-short-name } tidak dapat melakukan sinkronisasi.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Perangkat ini memiliki kunci sinkronisasi baru. Tambahkan lagi setiap perangkat lain.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Tambahkan perangkat…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name } tidak dapat masuk ke { $service }.
settings-sync-sign-in-not-saved = { -brand-short-name } tidak dapat menyimpan info masuk { $service }, sehingga folder sinkronisasi tidak berubah.
settings-sync-password-not-saved = { -brand-short-name } tidak dapat menyimpan sandi, sehingga folder sinkronisasi tidak berubah.
settings-sync-connect-nextcloud-title = Sambungkan ke Nextcloud
settings-sync-connect-webdav-title = Sambungkan ke server WebDAV
settings-sync-connecting = Menyambungkan ke { $where }…
settings-sync-browser-title-server = Pilih folder di { $host }
settings-sync-browser-title-cloud = Pilih folder { $service }
settings-sync-browser-loading = Memuat…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = Menyiapkan { $service } Anda…
settings-sync-browser-empty = Tidak ada folder
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Belum ada folder. { -brand-short-name } hanya dapat melihat folder yang dibuat { -brand-short-name } di Google Drive Anda.
settings-sync-browser-creating = Membuat “{ $name }”…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Pulihkan dari cadangan
settings-sync-restore-body = Tempel kunci cadangan. { -brand-short-name } mencocokkan kunci cadangan dengan { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Kunci cadangan
settings-sync-restore-invalid = Kunci cadangan terdiri atas 52 huruf dan angka.
settings-sync-restore-confirm = Pulihkan
settings-sync-restore-checking = Memeriksa kunci cadangan…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Pulihkan data dari sebelum pembaruan?
settings-sync-restore-update-body = { -brand-short-name } dimulai ulang dengan data sinkronisasi yang dimiliki perangkat ini sebelum pembaruan. Perubahan yang Anda buat di perangkat ini sejak pembaruan, termasuk tab yang ditutup, akan hilang kecuali perangkat lain dengan pembaruan ini sudah menyinkronkan perubahan itu.
settings-sync-restore-update-confirm = Pulihkan dan Mulai Ulang
settings-sync-restore-update-no-restart-title = { -brand-short-name } tidak dapat dimulai ulang saat ini
settings-sync-restore-update-no-restart-body = Data sinkronisasi Anda dari sebelum pembaruan tidak dipulihkan.
settings-sync-restore-update-no-restart-ok = OK

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Sinkronisasi: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Hanya di perangkat ini

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Workspace Anda dapat disinkronkan langsung dengan perangkat Anda yang lain, sehingga perubahan tiba dalam beberapa detik di jaringan yang sama atau jaringan pribadi seperti Tailscale. { -brand-short-name } juga tetap menyinkronkan melalui folder sinkronisasi.
settings-sync-crosslink-switch = Aktifkan Crosslink Sync
settings-sync-crosslink-switch-description = Crosslink Sync perlu diaktifkan di setiap perangkat.
settings-sync-places-switch = Lanjutkan dari posisi terakhir
settings-sync-places-switch-description = Saat Anda membuka tab yang terus Anda baca di perangkat lain, laman bergeser ke posisi terakhir Anda.
settings-sync-devices-heading = Perangkat Anda
settings-sync-devices-description = Perangkat berikut sedang menyinkronkan Workspace Anda. Perangkat Anda yang lain menampilkan nama yang Anda ketik untuk perangkat ini.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Nama perangkat ini
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Perangkat ini
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Tersambung langsung
settings-sync-devices-none = Belum ada perangkat lain yang menyinkronkan dengan perangkat ini.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Perangkat ini

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name } menampilkan kode untuk diketik di perangkat baru. Kedua perangkat harus menyinkronkan dengan { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Di perangkat baru, buka Pengaturan › Sinkronisasi dan perangkat, pilih Masukkan kode…, lalu ketik kode ini.
settings-sync-offer-making = Membuat kode…
settings-sync-offer-ready = Kode ini berlaku selama satu jam.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Kedaluwarsa dalam { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Kode sudah kedaluwarsa. Untuk kode baru, pilih Tambahkan perangkat… sekali lagi.
settings-sync-offer-used = Perangkat baru sudah menggunakan kode itu.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Disalin
settings-sync-offer-not-copied = { -brand-short-name } tidak dapat menyalin kode. Kode sudah dipilih.
settings-sync-offer-not-withdrawn = { -brand-short-name } tidak dapat membatalkan kode. Kode akan kedaluwarsa dalam satu jam.
settings-sync-offer-folder-gone = { -brand-short-name } tidak dapat menemukan folder sinkronisasi.
settings-sync-offer-folder-unreachable = { -brand-short-name } tidak dapat menjangkau folder sinkronisasi.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Masukkan kode
settings-sync-claim-body = Di perangkat yang sedang menyinkronkan ke lokasi ini, buka Pengaturan › Sinkronisasi dan perangkat › Tambahkan perangkat. Kedua perangkat harus menyinkronkan dengan { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Kode
settings-sync-claim-invalid = Kode terdiri atas 12 huruf dan angka, seperti K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Masukkan kode
settings-sync-claim-looking = Mencari kode…
settings-sync-claim-joining = Bergabung…
settings-sync-claim-no-match = Kode itu tidak berhasil. Periksa kodenya, atau minta kode baru.
settings-sync-claim-unreadable = { -brand-short-name } tidak dapat membaca folder sinkronisasi.
settings-sync-claim-folder-gone = { -brand-short-name } tidak dapat menemukan { $folder }. Jika { $folder } berada di sebuah drive, sambungkan drive itu.
settings-sync-claim-folder-unreachable = { -brand-short-name } tidak dapat menjangkau { $folder }. { -brand-short-name } terus mencari kode sampai { $folder } dapat dijangkau.
settings-sync-claim-waiting = { -brand-short-name } belum menemukan kode di { $folder }. Kode bisa memerlukan beberapa menit untuk sampai di { $folder }.
settings-sync-claim-found-key = { -brand-short-name } menemukan kunci sinkronisasi Anda di folder sinkronisasi.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Sinkronkan lebih cepat dengan Crosslink Sync
settings-sync-direct-offer-body = Workspace Anda dapat disinkronkan langsung dengan perangkat Anda yang lain di jaringan yang sama, sehingga perubahan tiba dalam beberapa detik. Sambungannya aman dan terenkripsi.
settings-sync-direct-offer-turn-on = Aktifkan
settings-sync-direct-offer-not-now = Jangan sekarang

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] Digeser ke posisi terakhir Anda di { $device }
       *[near] Digeser ke dekat posisi terakhir Anda di { $device }
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Digeser ke posisi terakhir Anda di perangkat Anda yang lain
       *[near] Digeser ke dekat posisi terakhir Anda di perangkat Anda yang lain
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Kembali

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = Apakah Anda memindahkan { -brand-short-name } ke perangkat ini?
settings-sync-moved-body = { -brand-short-name } terakhir digunakan di perangkat lain. Jika Anda memindahkan { -brand-short-name } ke perangkat ini, { -brand-short-name } terus menyinkronkan sebagai perangkat asal. Jika Anda akan tetap menggunakan kedua perangkat, { -brand-short-name } menyinkronkan perangkat ini sebagai perangkat baru.
settings-sync-moved-same-device = Perangkat yang sama
settings-sync-moved-new-device = Perangkat baru

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Akses agen melalui Tailscale

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Sinkronisasi
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Folder di perangkat ini…
settings-sync-choose-smb = Folder di server SMB…
settings-sync-choose-webdav = Folder di server WebDAV…
settings-sync-choose-nextcloud = Folder di Nextcloud…
settings-sync-choose-dropbox = Folder di Dropbox…
settings-sync-choose-onedrive = Folder di OneDrive…
settings-sync-choose-googledrive = Folder di Google Drive…
settings-sync-folder-label = Folder sinkronisasi
settings-sync-folder-change = Ubah…
settings-sync-backup-missing = Anda belum menyimpan cadangan kunci sinkronisasi.
settings-sync-backup-save = Simpan cadangan…
# The title of the dialog that lists the places.
settings-sync-location-title = Ke mana { -brand-short-name } sebaiknya menyinkronkan?
settings-sync-location-cancel = Batal

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Pilih folder
settings-sync-browser-new-folder = Folder baru…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Nama folder
settings-sync-browser-create = Buat
settings-sync-browser-retry = Coba lagi
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Kembali
settings-sync-browser-cancel = Batal
settings-sync-browser-use = Gunakan folder ini

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = Sambungkan ke server SMB
settings-sync-server-host = Alamat server
settings-sync-server-share = Folder berbagi
settings-sync-server-user = Nama pengguna
settings-sync-server-password = Sandi
settings-sync-server-cancel = Batal
settings-sync-server-connect = Sambungkan

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Data sinkronisasi Anda pindah ke sistem baru
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15 menyinkronkan Workspace Anda dengan cara baru, dan memindahkan data sinkronisasi Anda ke sistem baru saat Anda memperbarui. Jika ada yang tampak salah, pilih Bantuan › Kirim Umpan Balik… dan beri tahu kami. Jika sinkronisasi berhenti berfungsi, Anda dapat memulihkan data sinkronisasi yang dimiliki perangkat ini sebelum Anda memperbarui.
settings-sync-before-update-restore = Pulihkan data dari sebelum pembaruan…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Perangkat Anda
settings-sync-offer-open = Tambahkan perangkat…
settings-sync-offer-heading = Tambahkan perangkat
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Kode sekali pakai
settings-sync-offer-copy = Salin
settings-sync-offer-wait = Kode bisa memerlukan beberapa menit untuk sampai di perangkat baru. Biarkan Pengaturan tetap terbuka sampai perangkat baru mulai menyinkronkan.
settings-sync-offer-warning = Siapa pun yang memiliki kode itu dan folder sinkronisasi dapat membaca dan mengubah Workspace Anda.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Batalkan kode

## The Sync key card

settings-sync-key-heading = Kunci sinkronisasi
settings-sync-key-start-over = Mulai dari awal dengan kunci sinkronisasi baru…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Perangkat ini tidak memiliki keyring. { -brand-short-name } menyimpan kunci sinkronisasi di profil { -brand-short-name }.
