# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Pengaturan baku untuk setiap situs
settings-sites-defaults-description = Situs mengikuti pengaturan baku ini sampai Anda membuat pilihan untuk situs itu.
settings-sites-defaults-javascript = Jalankan JavaScript di setiap situs
settings-sites-defaults-javascript-description = Tombol JavaScript di sebelah bilah alamat mengaktifkan atau menonaktifkan JavaScript untuk satu situs.
settings-sites-defaults-media = Video dan audio yang diputar sendiri
settings-sites-defaults-permissions = Izin

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } menyimpan pilihan jendela pribadi ini untuk setiap situs sampai Anda menutup jendela ini.
# The accessible name of the list.
settings-sites-list-label = Situs Anda
# The heading over the list of sites.
settings-sites-heading = Situs Anda
settings-sites-search = Cari situs
settings-sites-add = Tambahkan situs
settings-sites-empty-title = Belum ada situs
settings-sites-empty-body = Situs masuk ke daftar setelah Anda membuat pilihan untuk situs itu, atau setelah { -brand-short-name } menyimpan tingkat perbesaran, bahasa ejaan, folder unggahan, kuki, atau data lain milik situs itu di perangkat ini.
settings-sites-empty-body-private = Situs masuk ke daftar setelah Anda membuat pilihan untuk situs itu di jendela ini.
settings-sites-no-match-title = Tidak ada situs yang cocok dengan "{ $typed }"
settings-sites-no-match-body = Periksa ejaannya, atau coba kata lain.
settings-sites-no-kind-title = Tidak ada situs jenis ini
settings-sites-no-kind-body = Pilih jenis situs lain untuk ditampilkan.
settings-sites-show-all = Tampilkan semua situs
settings-sites-show-more = Tampilkan { $count } lainnya
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Tampilkan
settings-sites-filter-all = Semua situs
settings-sites-filter-off = Semua perlindungan nonaktif
settings-sites-filter-fingerprinting = Perlindungan sidik jari nonaktif
settings-sites-filter-exceptions = Pengecualian sidik jari
settings-sites-filter-hidden = Elemen yang dihapus
settings-sites-filter-js-allow = JavaScript diizinkan
settings-sites-filter-js-block = JavaScript diblokir
settings-sites-filter-permissions = Dengan izin
settings-sites-filter-extensions = Dengan sakelar ekstensi
settings-sites-filter-media =
    { $choice ->
        [allow] Video dan audio: Selalu izinkan
        [ask] Video dan audio: Tanyakan dulu
       *[block] Video dan audio: Selalu tolak
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Semua perlindungan aktif
settings-sites-protections-full = Semua perlindungan aktif, tanpa perbaikan dari Mozilla
settings-sites-protections-fingerprinting = Perlindungan sidik jari nonaktif
settings-sites-protections-off = Semua perlindungan nonaktif

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Situs atau alamat
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Tambahkan situs
settings-sites-add-empty = Ketik situs, atau tempel sebuah alamat.
settings-sites-add-invalid = Masukkan situs seperti ebay.co.uk, atau tempel sebuah alamat.
settings-sites-add-covers = Pengaturan untuk { $site } mencakup setiap alamat di { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Pengecualian sidik jari: { $list }
settings-sites-differs-insecure = Dibuka tanpa peringatan saat situs tidak aman
settings-sites-differs-media =
    { $choice ->
        [allow] Video dan audio: selalu izinkan
        [ask] Video dan audio: tanyakan dulu
       *[block] Video dan audio: selalu tolak
    }
settings-sites-differs-js-allow = JavaScript diizinkan
settings-sites-differs-js-block = JavaScript diblokir
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
       *[other] { $count } elemen dihapus
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } aktif
       *[off] { $name } nonaktif
    }
settings-sites-differs-shown =
    { $count ->
       *[other] { $count } elemen ditampilkan lagi
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Pengaturan hanya untuk alamat di situs ini
settings-sites-remove = Hapus
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Hapus pilihan untuk { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Mengembalikan { $site } ke pengaturan baku. Kuki dan sesi masuk tetap ada.
settings-sites-remove-title-host = Menghapus pilihan untuk { $host }. Semuanya kembali mengikuti { $site }.
settings-sites-remove-title-with-hosts = Mengembalikan { $site } ke pengaturan baku. Alamat di { $site } tetap memiliki pilihannya. Kuki dan sesi masuk tetap ada.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } dihapus.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Hapus pilihan untuk { $site }?
settings-sites-reset-body =
    { $count ->
        [1] Pilihan untuk { $site } kembali ke pengaturan baku, dan { -brand-short-name } menghapus aturan elemen yang dihapus milik { $site } dari Filter saya.
       *[other] Pilihan untuk { $site } kembali ke pengaturan baku, dan { -brand-short-name } menghapus { $count } aturan elemen yang dihapus milik { $site } dari Filter saya.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [1] Pilihan dan pengecualian sidik jari untuk { $site } kembali ke pengaturan baku, dan { -brand-short-name } menghapus aturan elemen yang dihapus milik { $site } dari Filter saya.
       *[other] Pilihan dan pengecualian sidik jari untuk { $site } kembali ke pengaturan baku, dan { -brand-short-name } menghapus { $count } aturan elemen yang dihapus milik { $site } dari Filter saya.
    }
settings-sites-reset-confirm =
    { $count ->
       *[other] Hapus pilihan dan { $count } aturan
    }
settings-sites-reset-keeps = Kuki, sesi masuk, dan data situs tetap ada. Anda tetap dalam keadaan masuk.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Menghentikan sebuah unduhan
settings-sites-hidden-show = Tampilkan lagi
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Tampilkan lagi { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Buka di Filter saya

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
       *[other] { $first } dan { $count } pilihan lainnya
    }
settings-sites-page-stored-zoom-first = Diperbesar ke { $percent }%
settings-sites-page-stored-zoom-later = diperbesar ke { $percent }%
settings-sites-page-stored-spellcheck-first = Ejaan diperiksa dalam { $language }
settings-sites-page-stored-spellcheck-later = ejaan diperiksa dalam { $language }
settings-sites-page-stored-upload-first = Folder unggahan diingat
settings-sites-page-stored-upload-later = folder unggahan diingat
settings-sites-page-stored-data-first = Data situs { $size }
settings-sites-page-stored-data-later = dengan data situs { $size }
settings-sites-page-stored-cookies-first = Kuki
settings-sites-page-stored-cookies-later = dengan kuki
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Situs
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Pengaturan
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Lainnya
# The accessible name of that button.
settings-sites-page-more-label = Lainnya untuk situs ini
# The menu's item.
settings-sites-page-add-address-item = Tambahkan alamat…
settings-sites-page-private-note = Perubahan pada situs ini bertahan sampai Anda menutup jendela pribadi ini
settings-sites-page-nothing-saved = Tidak ada yang disimpan untuk { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Berlaku untuk
settings-sites-page-scope-whole = Seluruh situs
# The last choice in that menu.
settings-sites-page-scope-add-address = Tambahkan alamat…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Alamat di { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Tambahkan alamat
settings-sites-page-add-address-covers-host = Izin disimpan hanya untuk { $address }. Pengaturan lain mencakup { $host }.
settings-sites-page-add-address-covers-site = Izin disimpan hanya untuk { $address }. Pengaturan lain mencakup seluruh situs.
settings-sites-page-add-address-empty = Ketik alamat di { $site }.
settings-sites-page-add-address-invalid = Masukkan alamat di { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Seluruh situs
settings-sites-page-whole-note = Pengaturan ini mencakup setiap alamat di { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Untuk { $host }
settings-sites-page-host-note = Apa pun yang tidak disetel untuk { $host } mengikuti seluruh situs.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Baku
settings-sites-page-protections = Perlindungan
settings-sites-page-protections-description = Perlindungan memblokir pelacak dan iklan, serta menangkal pelacakan sidik jari.
settings-sites-page-media = Video dan audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Baku untuk semua situs: Selalu izinkan
        [ask] Baku untuk semua situs: Tanyakan dulu
       *[block] Baku untuk semua situs: Selalu tolak
    }
settings-sites-page-exceptions = Pengecualian sidik jari
settings-sites-page-exceptions-description = Skrip dalam daftar ini dapat membaca detail perangkat Anda.
settings-sites-page-exceptions-protection-off = Perlindungan sidik jari nonaktif untuk situs ini, sehingga situs ini dapat membaca setiap nilai.
settings-sites-page-exceptions-private = Jendela pribadi tidak dapat menyimpan pengecualian sidik jari.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Diizinkan
settings-sites-page-javascript-blocked = Diblokir
settings-sites-page-javascript-default-allowed = Baku untuk semua situs: diizinkan
settings-sites-page-javascript-default-blocked = Baku untuk semua situs: diblokir
settings-sites-page-keep-links = Pertahankan tautan di tab ini
settings-sites-page-keep-links-description = Tautan antarlaman { $site } tidak dapat membuka tab atau jendela baru.
settings-sites-page-identify-as-chrome = Mengaku sebagai Chrome
settings-sites-page-identify-as-chrome-description = Memberi tahu situs ini bahwa Anda menggunakan Chrome. Beberapa situs memblokir peramban lain atau tidak berfungsi dengan baik di peramban lain. Mengubah pengaturan ini memuat ulang tab terbuka situs ini.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Ekstensi

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Izin
settings-sites-page-permissions-description = Izin ini berlaku di setiap Workspace.
settings-sites-page-permissions-none = Tidak ada izin yang disimpan untuk { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } di laman { $scheme }
settings-sites-page-permission-name-address = { $label } untuk { $address }
settings-sites-page-permission-name-scheme-address = { $label } di laman { $scheme } untuk { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Baku ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Izinkan
settings-sites-page-cookie-block = Blokir
settings-sites-page-permission-granted-by-default = { -brand-short-name } memberikan izin ini secara baku
settings-sites-page-permission-cookie-exception = Pengecualian dari pengaturan kuki Anda

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Elemen yang dihapus
settings-sites-page-hidden-every-port = Elemen yang dihapus tetap terhapus di setiap port { $host }.
settings-sites-page-hidden-empty-title = Belum ada yang dihapus
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Bagian situs ini yang Anda hapus dengan Hapus dari situs ini muncul di sini.
settings-sites-page-hidden-inherited =
    { $count ->
       *[other] { $host } juga mengikuti { $count } aturan untuk seluruh situs.
    }
settings-sites-page-markup = Catatan Markup
settings-sites-page-markup-empty-title = Tidak ada Catatan Markup
settings-sites-page-markup-empty-body = Catatan yang Anda buat di laman situs ini dengan Markup muncul di sini.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
       *[other] { $count } catatan
    }
settings-sites-page-markup-open = Buka
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Buka { $page }
settings-sites-page-markup-clear = Bersihkan Catatan Markup
settings-sites-page-markup-clear-title = Bersihkan Catatan Markup di { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
       *[other] { $count } catatan beserta balasannya akan dihapus dari setiap perangkat.
    }
settings-sites-page-markup-clear-confirm = Bersihkan
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Hapus
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Dihapus
settings-sites-page-style-undo = Urungkan
settings-sites-page-style-inherited-site = { $style }. Colorshift ini disimpan untuk seluruh situs.
settings-sites-page-style-inherited-host = { $style }. Colorshift ini disimpan untuk { $host }.
settings-sites-page-style-empty-title = Belum ada Colorshift
settings-sites-page-style-empty-body = Warna, tema, dan fon yang Anda pilih dengan Colorshift muncul di sini.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Data situs
settings-sites-page-data-reading = Masih membaca data tersimpan. Workspace dan ukuran muncul di sini setelah selesai.
settings-sites-page-data-reading-slow = Pembacaan data tersimpan memakan waktu agak lama.
settings-sites-page-data-empty-title = Tidak ada kuki atau data situs
settings-sites-page-data-empty-body = Apa yang disimpan situs ini di perangkat ini muncul di sini.
settings-sites-page-data-shared = Penyimpanan kuki bersama
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Terisolasi
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace Tanpa Judul
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Workspace yang dihapus
settings-sites-page-data-removed-description = Workspace ini sudah dihapus
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Hanya kuki
settings-sites-page-data-clear = Bersihkan
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Bersihkan: { $name }
settings-sites-page-data-not-cleared = Tidak dibersihkan. { -brand-short-name } tidak dapat menulis ke disk.
settings-sites-page-data-clear-again = Coba lagi
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Coba bersihkan lagi: { $name }
settings-sites-page-data-clear-everywhere = Bersihkan di semua tempat
settings-sites-page-clear-everywhere-title = Bersihkan { $site } di semua tempat?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Pembersihan ini mengeluarkan Anda dari { $site } di setiap Workspace.
settings-sites-page-clear-everywhere-body = Pembersihan ini mengeluarkan Anda dari { $site } di setiap Workspace serta menghapus kuki dan data situs itu.
settings-sites-page-clear-everywhere-body-size = Pembersihan ini mengeluarkan Anda dari { $site } di setiap Workspace serta menghapus { $size } kuki dan data situs.
settings-sites-page-clear-everywhere-body-places = Pembersihan ini mengeluarkan Anda dari { $site } di setiap Workspace serta menghapus kuki dan data situs itu dari { $places }.
settings-sites-page-clear-everywhere-body-size-places = Pembersihan ini mengeluarkan Anda dari { $site } di setiap Workspace serta menghapus { $size } kuki dan data situs dari { $places }.
settings-sites-page-clear-everywhere-confirm = Bersihkan dan keluar
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = penyimpanan kuki bersama
settings-sites-page-data-place-removed = Workspace yang dihapus

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Lupakan situs ini
settings-sites-page-forget-description = Membersihkan semua yang disimpan { -brand-short-name } untuk { $site }, di setiap Workspace.
settings-sites-page-forget-nothing = Tidak ada yang perlu dilupakan.
settings-sites-page-forget-button = Lupakan…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } dilupakan
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Coba lagi
