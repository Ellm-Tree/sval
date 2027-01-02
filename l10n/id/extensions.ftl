# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Pemasangan dari situs web
extensions-install-warn = Peringatkan saat situs web mencoba memasang ekstensi
extensions-updates-heading = Pembaruan ekstensi
extensions-updates-wait = Jumlah hari menunggu sebelum memasang pembaruan ekstensi
extensions-updates-wait-description = Menunggu memberi Mozilla waktu untuk mematikan pembaruan berbahaya sebelum pembaruan itu sampai kepada Anda.
extensions-empty-title = Belum ada ekstensi
extensions-empty-body = Ekstensi yang Anda pasang muncul di daftar ini.
extensions-themes-empty-title = Belum ada tema
extensions-themes-empty-body = Tema yang Anda pasang muncul di daftar ini.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Pasang ekstensi dari berkas
# The kind of file that dialog lists.
extensions-file-picker-filter = Ekstensi

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Hapus
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Hapus { $name }
extensions-other-add = Tambahkan
# The button while the extension is being added.
extensions-other-adding = Menambahkan…
# The accessible name of extensions-other-add.
extensions-other-add-label = Tambahkan { $name }
extensions-other-add-failed = { -brand-short-name } tidak dapat menambahkan { $name }. Periksa sambungan internet Anda, lalu coba lagi.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Hapus { $name }?
extensions-remove-body = { -brand-short-name } menghapus { $name } beserta datanya dari perangkat ini.
extensions-remove-confirm = Hapus
# The status line once the extension or theme is gone.
extensions-removed = { $name } dihapus.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Ekstensi
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Pengaturan
# The heading of the page's first card.
extensions-page-general-card = Ekstensi
extensions-page-run = Jalankan ekstensi ini
extensions-page-private = Jalankan di jendela pribadi
extensions-page-private-description = { $name } dapat melihat apa yang Anda lakukan di jendela pribadi
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Tidak pernah
extensions-page-private-never-description = Ekstensi ini tidak dapat berjalan di jendela pribadi
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Selalu
extensions-page-private-always-description = { $name } perlu berjalan di jendela pribadi
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Jalankan di Workspace ini
extensions-page-workspaces-description = { $name } dapat membaca dan mengubah laman di tab Anda hanya di Workspace yang Anda aktifkan
extensions-page-workspaces-all-on = Aktifkan semua
extensions-page-workspaces-all-off = Nonaktifkan semua
# The row that opens the extension's own settings.
extensions-page-options = Pengaturan Ekstensi
extensions-page-options-open = Buka
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Pengaturan Ekstensi
extensions-page-options-show = Tampilkan pengaturan
extensions-page-options-private = { $name } tidak dapat berjalan di jendela pribadi, sehingga pengaturan ekstensi ini hanya muncul saat Anda membuka Pengaturan di jendela yang bukan jendela pribadi.
extensions-page-remove = Hapus { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Hapus
extensions-page-remove-note = Menghapus { $name } akan menghapus ekstensi itu beserta datanya dari perangkat ini.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Perbarui ekstensi ini secara otomatis
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Pembaruan menunggu
extensions-page-update-installs-on = Versi { $version } dipasang pada { $date }
extensions-page-update-failed = { -brand-short-name } tidak dapat memasang pembaruan. Coba lagi nanti.
extensions-page-update-now = Perbarui sekarang
extensions-page-check = Cari versi ekstensi ini yang lebih baru
extensions-page-check-now = Periksa sekarang
extensions-page-check-checking = Memeriksa…
extensions-page-check-installed = { -brand-short-name } memasang versi { $version }
extensions-page-check-none = Versi { $version } adalah yang terbaru
extensions-page-check-failed = { -brand-short-name } tidak dapat memeriksa atau memasang pembaruan. Coba lagi nanti.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Penyusun
extensions-page-fact-version = Versi
extensions-page-fact-updated = Terakhir diperbarui
extensions-page-fact-homepage = Beranda

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Izin
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Opsional
extensions-page-permissions-empty-title = Tanpa izin
extensions-page-permissions-empty-body = { $name } tidak meminta izin apa pun.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Situs tempat { $name } berjalan
extensions-page-sites-every = Setiap situs
extensions-page-sites-except = Setiap situs kecuali ini
extensions-page-sites-only = Hanya situs ini
extensions-page-sites-private-note = Anda tidak dapat mengubah daftar situs ini di jendela pribadi.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Hapus { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Situs tempat { $name } berjalan
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Situs tempat { $name } tidak berjalan
extensions-page-sites-add = Tambahkan
extensions-page-sites-invalid = Masukkan situs seperti wikipedia.org, atau tempel sebuah alamat.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Pintasan papan ketik untuk ekstensi ini
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Ubah
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Tidak ada
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Pintasan baru untuk { $command }
extensions-shortcut-placeholder = Tekan pintasan baru
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { -brand-short-name } menggunakan { $shortcut }
extensions-shortcut-used-by-extension = { $name } menggunakan { $shortcut }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Tahan ⌘, ⌥, atau ⌃ sambil menekan tombol
       *[other] Tahan Ctrl atau Alt sambil menekan tombol
    }
extensions-shortcut-invalid = { -brand-short-name } tidak dapat menggunakan tombol itu dalam pintasan

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Jejak navigasi
# The round back button's tooltip and accessible name.
extensions-addons-back = Kembali ke Pengaturan
# The link to Settings, beside the back button.
extensions-addons-crumb = Pengaturan
extensions-addons-source = { -brand-short-name } menggunakan katalog pengaya Mozilla, sehingga mencari atau memasang pengaya akan membuka addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } tidak tersedia di Workspace ini
extensions-off-on-site = { $name } dinonaktifkan di { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } mungkin tidak berfungsi seperti yang diharapkan di { -brand-short-name }. { $name } hanya melihat tab di Workspace saat ini.
extensions-compat-remove = Hapus
extensions-compat-keep = Pertahankan

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Ada ekstensi di perangkat Anda yang lain yang tidak ada di perangkat ini.
extensions-sync-notice-themes = Ada tema di perangkat Anda yang lain yang tidak ada di perangkat ini.
extensions-sync-notice-both = Ada ekstensi dan tema di perangkat Anda yang lain yang tidak ada di perangkat ini.
extensions-sync-notice-show-extensions = Tampilkan Ekstensi
extensions-sync-notice-show-themes = Tampilkan Tema
extensions-sync-notice-off = Jangan Tampilkan Lagi
extensions-sync-remove-title = Hapus { $name }?
extensions-sync-remove-body-extension = Perangkat Anda yang lain tetap menyimpan ekstensi ini kecuali Anda menghapusnya dari semua perangkat.
extensions-sync-remove-warning-extension = Menghapus ekstensi dari semua perangkat juga menghapus pengaturan ekstensi yang disinkronkan.
extensions-sync-remove-body-theme = Perangkat Anda yang lain tetap menyimpan tema ini kecuali Anda menghapusnya dari semua perangkat.
extensions-sync-remove-here = Hapus dari Perangkat Ini
extensions-sync-remove-everywhere = Hapus dari Semua Perangkat

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } tidak dapat dipasang: Anda sedang luring.
extensions-password-manager-install-failed-download = { $name } tidak dapat dipasang: unduhan gagal.
extensions-password-manager-try-again = Coba Lagi

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = Di aplikasi, File › Import (di Windows dan Linux, ⋯ › Import), lalu pilih peramban asal berkas itu.
extensions-password-manager-import-bitwarden = Di brankas web, Alat › Impor, lalu pilih peramban asal berkas itu sebagai format.
extensions-password-manager-import-dashlane = Di aplikasi web Dashlane, Import data.
extensions-password-manager-import-icloud = Di app Kata Sandi, File › Impor Kata Sandi dari File…
extensions-password-manager-import-keepassxc = Database › Import… › CSV, lalu periksa kolomnya.
extensions-password-manager-import-lastpass = Di brankas web, Advanced options › Import, lalu pilih peramban asal berkas itu.
extensions-password-manager-import-nordpass = Settings › Import items, lalu pilih peramban asal berkas itu.
extensions-password-manager-import-protonpass = Di ekstensi, Pengaturan › Impor, lalu pilih peramban asal berkas itu.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Ekstensi terpasang
extensions-install-file = Pasang dari berkas…
extensions-find-more = Cari ekstensi lainnya
extensions-other-heading = Di perangkat Anda yang lain
extensions-other-note = { -brand-short-name } memasang ekstensi atau tema dari perangkat Anda yang lain hanya jika Anda menambahkan ekstensi atau tema itu di perangkat ini.
extensions-themes-heading = Tema
extensions-themes-find-more = Cari tema lainnya
