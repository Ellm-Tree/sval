# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Tidak aman
site-protection-label-dangerous = Situs berbahaya

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Perlindungan aktif
site-protection-name-off = Perlindungan nonaktif untuk situs ini
site-protection-name-trackers =
    Perlindungan: { $trackers ->
       *[other] { $trackers } pelacak
    } diblokir
site-protection-name-ads =
    Perlindungan: { $ads ->
       *[other] { $ads } iklan
    } diblokir
site-protection-name-trackers-ads =
    Perlindungan: { $trackers ->
       *[other] { $trackers } pelacak
    } dan { $ads ->
       *[other] { $ads } iklan
    } diblokir
site-protection-name-fingerprinters =
    Perlindungan: { $fingerprinters ->
       *[other] { $fingerprinters } pelacak sidik
    } digagalkan
site-protection-name-trackers-fingerprinters =
    Perlindungan: { $trackers ->
       *[other] { $trackers } pelacak
    } diblokir, { $fingerprinters ->
       *[other] { $fingerprinters } pelacak sidik
    } digagalkan
site-protection-name-ads-fingerprinters =
    Perlindungan: { $ads ->
       *[other] { $ads } iklan
    } diblokir, { $fingerprinters ->
       *[other] { $fingerprinters } pelacak sidik
    } digagalkan
site-protection-name-trackers-ads-fingerprinters =
    Perlindungan: { $trackers ->
       *[other] { $trackers } pelacak
    } dan { $ads ->
       *[other] { $ads } iklan
    } diblokir, { $fingerprinters ->
       *[other] { $fingerprinters } pelacak sidik
    } digagalkan
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Sambungan tidak aman. { $protections }
site-protection-name-mixed = Sebagian laman ini tidak aman. { $protections }
site-protection-name-exception = Anda memercayai sertifikat situs ini. { -brand-short-name } tidak dapat memverifikasi sertifikat itu. { $protections }
site-protection-name-dangerous = Situs berbahaya. { -brand-short-name } memblokir situs ini.
site-protection-name-cert-error = Kesalahan sertifikat. { -brand-short-name } tidak memuat laman ini.
site-protection-name-https-only-error = Sambungan tidak aman. { -brand-short-name } tidak memuat laman ini.
site-protection-name-net-error = Laman tidak dimuat.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Pembobolan data pada { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Perlindungan hanya berlaku untuk situs web.
site-protection-internal-extension-name = { $extension }, laman sebuah ekstensi. Perlindungan hanya berlaku untuk situs web.
site-protection-internal-file-name = Berkas lokal. Perlindungan hanya berlaku untuk situs web.
site-protection-internal-sval-name = Laman { -brand-short-name }. Perlindungan hanya berlaku untuk situs web.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Bukan situs web
site-protection-internal-extension-status = Laman sebuah ekstensi
site-protection-internal-extension-line = Dari sebuah ekstensi
site-protection-internal-file-title = Berkas lokal
site-protection-internal-file-status = Di perangkat ini
site-protection-internal-file-line = Berkas di perangkat ini
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Laman milik { -brand-short-name } sendiri
site-protection-internal-sval-line = Bawaan { -brand-short-name }
site-protection-internal-well = Pemblokiran dan kontrol situs tidak berlaku untuk laman milik { -brand-short-name } sendiri, berkas lokal, atau ekstensi. Tidak ada apa pun di laman ini yang menjangkau jaringan kecuali Anda memintanya.
site-protection-internal-well-other = Laman ini tidak memiliki alamat web, sehingga pemblokiran dan kontrol situs tidak berlaku untuk laman ini.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Perlindungan
# The line under the site's name.
site-protection-status-on = Perlindungan aktif
site-protection-status-off = Perlindungan nonaktif untuk situs ini
site-protection-status-not-loaded = Laman tidak dimuat
# The button that goes back from a list or from the connection's details.
site-protection-back = Kembali
site-protection-footer-sync = Pilihan Anda disinkronkan ke semua perangkat Anda.
site-protection-footer-private = Pilihan yang dibuat di jendela pribadi bertahan sampai Anda menutup jendela itu, dan tidak pernah disinkronkan.
# A link to Settings' list of sites.
site-protection-manage-sites = Kelola situs

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Di laman ini
# The heading while protections are off for the site.
site-protection-rows-allowed = Diizinkan di laman ini
site-protection-list-trackers = Pelacak diblokir
site-protection-list-trackers-on = Pelacak diblokir di { $site }
site-protection-list-ads = Iklan diblokir
site-protection-list-ads-on = Iklan diblokir di { $site }
site-protection-list-fingerprinting = Pelacakan sidik jari digagalkan
site-protection-list-fingerprinting-on = Pelacakan sidik jari digagalkan di { $site }
site-protection-list-allowed = Pelacak dimuat
site-protection-list-allowed-on = Pelacak dimuat di { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas memberi jawaban palsu
site-protection-false-fonts = Fon memberi jawaban palsu
site-protection-false-canvas-fonts = Canvas dan fon memberi jawaban palsu
site-protection-list-empty = Saat ini tidak ada apa pun di laman ini.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Lainnya
# The button that copies a listed site's addresses.
site-protection-list-copy = Salin

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Pilihan
site-protection-switches-site = Situs ini
site-protection-switches-note = Perubahan memuat ulang tab
site-protection-main = Perlindungan
site-protection-main-site = Perlindungan untuk situs ini
site-protection-main-sub = Memblokir pelacak dan iklan serta menangkal pelacakan sidik jari.
site-protection-fp = Perlindungan sidik jari
site-protection-fp-sub = Nonaktifkan agar situs ini dapat membaca nilai asli perangkat Anda.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Aktifkan untuk mempertahankan perlindungan penuh di situs ini.
site-protection-fp-private-fix = Jendela pribadi selalu menggunakan perbaikan dari Mozilla di situs ini, sehingga Anda tidak dapat mengaktifkan perlindungan penuh di sini.
site-protection-fp-private = Jendela pribadi tidak dapat menonaktifkan perlindungan sidik jari saja. Sebagai gantinya, nonaktifkan semua perlindungan untuk situs ini.
site-protection-compat = Perbaikan dari Mozilla melemahkan perlindungan di situs ini, sehingga situs ini lebih mudah mengenali perangkat Anda.

## The connection's line in the protection panel

site-connection-line-secure = Sambungan aman
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Perangkat lunak keamanan atau tim TI Anda dapat melihat situs ini
site-connection-line-blocked-parts = { -brand-short-name } memblokir bagian yang tidak aman di laman ini
site-connection-line-associated = Dibuka dari laman lain
site-connection-line-http = Sambungan tidak aman
site-connection-line-mixed = Sebagian laman ini tidak aman
site-connection-line-exception = Pengecualian sertifikat
site-connection-line-cert-error = Kesalahan sertifikat
site-connection-line-https-only-error = Sambungan tidak aman
site-connection-line-dangerous = Situs berbahaya
site-connection-line-net-error = Tidak tersambung
site-connection-line-local = Tidak ada sambungan untuk ditampilkan
site-connection-note-custom-root = Perangkat lunak antivirus dan tempat kerja sering memeriksa situs web dengan cara ini.
site-connection-note-blocked-parts = Laman ini mencoba memuat beberapa bagian dengan cara yang bisa diubah pihak lain, sehingga { -brand-short-name } memblokir bagian itu. Jika ada yang tidak berfungsi di laman ini, kemungkinan itulah penyebabnya.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Sambungan ini tidak privat
site-connection-card-http-body = Apa pun yang Anda ketik di sini, seperti sandi atau nomor kartu, dapat dibaca atau diubah oleh orang lain di jaringan.
site-connection-card-mixed-title = Sebagian laman ini tidak privat
site-connection-card-mixed-body = Beberapa gambar atau media di laman ini dimuat tanpa enkripsi, sehingga orang lain di jaringan dapat melihat atau mengubahnya.
site-connection-card-exception-title = Anda memilih untuk memercayai sertifikat ini
site-connection-card-exception-body = { -brand-short-name } tidak dapat memverifikasi siapa yang menjalankan situs ini.
site-connection-card-cert-error-title = { -brand-short-name } tidak memuat laman ini
site-connection-card-cert-error-body = { -brand-short-name } tidak dapat memverifikasi sertifikat situs ini. Seseorang mungkin sedang menyamar sebagai situs ini.
site-connection-card-https-only-error-title = { -brand-short-name } tidak memuat laman ini
site-connection-card-https-only-error-body = Situs ini tidak menyediakan sambungan aman, dan Mode Hanya HTTPS sedang aktif.
site-connection-card-dangerous-title = { -brand-short-name } memblokir situs ini
site-connection-card-dangerous-body = Situs ini dilaporkan mencuri informasi atau memasang perangkat lunak berbahaya.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Sambungan aman
site-connection-view-secure-sub = Ini benar { $site }, dan apa yang Anda kirim dienkripsi.
site-connection-view-mixed-title = Sebagian laman ini tidak aman
site-connection-view-mixed-sub = Laman ini dienkripsi, tetapi beberapa gambar atau medianya tidak.
site-connection-view-exception-title = Anda memercayai sertifikat ini
site-connection-view-exception-sub = { -brand-short-name } tidak dapat memverifikasi sertifikat itu. Anda menambahkan pengecualian untuk situs ini.
site-connection-view-http-title = Sambungan tidak aman
site-connection-view-http-sub = { $site } tidak menggunakan HTTPS. Apa pun yang Anda kirim dapat dibaca di jaringan.
site-connection-view-cert-error-title = Kesalahan sertifikat
site-connection-view-cert-error-sub = { -brand-short-name } tidak dapat memverifikasi sertifikat situs ini, sehingga { -brand-short-name } tidak memuat laman ini.
site-connection-view-https-only-error-title = Sambungan tidak aman
site-connection-view-https-only-error-sub = { $site } tidak memiliki versi aman, sehingga { -brand-short-name } tidak membuka situs itu.
site-connection-view-dangerous-title = Situs berbahaya
site-connection-view-dangerous-sub = Situs ini dilaporkan berbahaya, sehingga { -brand-short-name } tidak memuatnya.
# Opens the page's details in a window of their own.
site-connection-more = Informasi lebih lanjut
# Under "More information": the name of the window that opens.
site-connection-more-sub = Info Laman

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Diverifikasi sebagai
site-cert-not-verified = Tidak diverifikasi
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (diverifikasi di UE)
site-cert-issued-by = Diterbitkan oleh
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (ditandatangani sendiri)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (terpasang di perangkat ini)
# The dates the certificate is good for.
site-cert-valid = Berlaku
site-cert-encryption = Enkripsi
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Tidak ada
site-cert-remove-exception = Hapus pengecualian sertifikat
site-cert-remove-exception-hint = { -brand-short-name } akan memperingatkan Anda lagi dan berhenti memuat situs ini.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Hanya HTTPS di situs ini
site-https-only-note = Nonaktif karena Anda membuat pengecualian. Aktifkan untuk mencoba HTTPS lebih dulu. Memuat ulang tab.
site-https-only-note-private = Nonaktif karena Anda membuat pengecualian untuk situs ini. Jendela pribadi tidak dapat menghapus pengecualian itu.
site-https-only-note-saved = Nonaktif untuk situs ini di setiap perangkat. Aktifkan untuk melihat peringatan lagi. Memuat ulang tab.
site-https-only-open = Buka situs
site-https-only-always-devices = Selalu buka di semua perangkat Anda
site-https-only-always = Selalu buka situs ini tanpa peringatan

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Situs ini pernah mengalami pembobolan data
site-breach-meta-accounts = { $month } · { $accounts } akun
site-breach-body = Jika Anda memiliki akun di sini, ganti sandinya.
site-breach-body-exposed = { $classes } terungkap. Jika Anda memiliki akun di sini, ganti sandinya.
site-breach-source = Data dari { $source }
site-breach-dismiss = Tutup

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Pengaturan situs
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Pengaturan situs. Situs ini memiliki Colorshift.
site-controls-remove-name = Hapus dari situs ini
site-controls-remove-count =
    { $count ->
       *[other] Hapus dari situs ini ({ $count } aturan menghapus elemen di sini)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Hapus dari situs ini: aktif. Klik untuk keluar.
site-controls-remove-off-private = Hapus dari situs ini (nonaktif di jendela pribadi)
site-controls-remove-off-no-site = Hapus dari situs ini (hanya di situs web)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } dibuang sampai Anda memuat ulang)
site-controls-snip-on = Snip: aktif. Klik untuk keluar.
site-controls-snip-off-no-site = Snip (hanya di situs web)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (tidak di laman ini)
site-controls-markup-on = Markup: aktif. Klik untuk keluar.
site-controls-colorshift-name = Colorshift situs ini
site-controls-colorshift-off-private = Colorshift situs ini (nonaktif di jendela pribadi)
site-controls-colorshift-off-no-site = Colorshift situs ini (hanya di situs web)
site-controls-clean-address-name = Salin Alamat Bersih

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video dan audio
site-controls-media-sharing-screen = Video dan audio: sedang diputar. Anda tidak dapat menghentikan video dan audio selagi laman ini membagikan layar Anda.
site-controls-media-using-device = Video dan audio: sedang diputar. Anda tidak dapat menghentikan video dan audio selagi laman ini menggunakan kamera atau mikrofon Anda.
site-controls-media-allowed-visit = Video dan audio: diizinkan untuk kunjungan ini. Klik untuk menghentikan.
site-controls-media-allowed-always = Video dan audio: selalu diizinkan di situs ini. Klik untuk menghentikan.
site-controls-media-allowed = Video dan audio: diizinkan. Klik untuk menghentikan.
site-controls-media-asked =
    { $what ->
        [video] Video dan audio: laman ini mencoba memutar video. Klik untuk mengizinkan untuk kunjungan ini.
        [audio] Video dan audio: laman ini mencoba memutar audio. Klik untuk mengizinkan untuk kunjungan ini.
       *[media] Video dan audio: laman ini mencoba memutar media. Klik untuk mengizinkan untuk kunjungan ini.
    }
site-controls-media-stopped-visit = Video dan audio: dihentikan untuk kunjungan ini. Klik untuk mengizinkan untuk kunjungan ini.
site-controls-media-blocked-always = Video dan audio: tidak pernah diizinkan di situs ini. Klik untuk mengizinkan untuk kunjungan ini.
site-controls-media-blocked = Video dan audio: diblokir. Klik untuk mengizinkan untuk kunjungan ini.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } ingin memutar video.
        [audio] { $host } ingin memutar audio.
       *[media] { $host } ingin memutar media.
    }
site-media-ask-allow-visit = Izinkan untuk kunjungan ini
site-media-ask-allow-visit-accesskey = I
site-media-ask-block-visit = Jangan izinkan untuk kunjungan ini
site-media-ask-block-visit-accesskey = J
site-media-ask-allow-always = Selalu izinkan
site-media-ask-allow-always-accesskey = S

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Layar
site-kind-geo = Lokasi
site-kind-xr = Headset VR
site-kind-serial = Perangkat serial
site-kind-desktop-notification = Notifikasi
site-kind-persistent-storage = Penyimpanan
site-kind-storage-access = Kuki
# Stands for a kind that has no name of its own.
site-kind-other = Izin

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: sedang digunakan. Klik untuk mematikan sementara.
site-controls-live-camera-muted = Kamera: dimatikan sementara. Klik untuk menyalakan lagi.
site-controls-live-microphone = Mikrofon: sedang digunakan. Klik untuk membisukan.
site-controls-live-microphone-muted = Mikrofon: dibisukan. Klik untuk menyuarakan.
site-controls-live-screen = Membagikan layar Anda. Klik untuk menghentikan atau mengubah.
site-controls-live-xr = Headset VR: sedang digunakan. Klik untuk membuka pengaturan situs.
site-controls-live-serial = Perangkat serial: sedang digunakan. Klik untuk membuka pengaturan situs.
site-controls-location-asking = Lokasi: situs ini sedang meminta. Pertanyaannya sedang terbuka.
site-controls-location-waiting = Lokasi: situs ini sedang meminta. Klik untuk menjawab.
site-controls-location-live = Lokasi: sedang digunakan. Klik untuk memblokir lokasi di situs ini dan memuat ulang laman.
site-controls-location-blocked = Lokasi: diblokir. Laman ini mencoba menggunakan lokasi Anda. Klik untuk mengizinkan lokasi di situs ini dan memuat ulang laman.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: situs ini sedang meminta. Pertanyaannya sedang terbuka.
site-controls-ask-waiting = { $name }: situs ini sedang meminta. Klik untuk menjawab.
site-controls-ask-blocked = { $name }: diblokir di situs ini. Laman ini mencoba menggunakannya. Klik untuk membuka pengaturan situs.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Pengaturan situs
# Under the site's name at the top of the menu.
site-menu-status = Pengaturan situs
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Memuat ulang tab
# A button on a row that puts the row's button beside the address.
site-menu-pin = Sematkan ke bilah alamat
site-menu-unpin = Lepas sematan dari bilah alamat
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Jendela pribadi tidak dapat mengubah pengaturan ini.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Sedang digunakan
site-menu-sharing-screen = Membagikan layar
site-menu-sharing-window = Membagikan jendela
site-menu-sharing-tab = Membagikan tab
site-menu-stop = Hentikan
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Berhenti membagikan
site-menu-mute = Bisukan
site-menu-unmute = Suarakan
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Matikan kamera sementara
site-menu-unmute-camera = Nyalakan kamera lagi
site-menu-mute-microphone = Bisukan mikrofon
site-menu-unmute-microphone = Suarakan mikrofon

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Ubah warna, tema, dan fon situs ini
site-menu-colorshift-off-private = Nonaktif di jendela pribadi, karena Colorshift menyimpan perubahan Anda.
site-menu-address-heading = Alamat
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Tanpa parameter pelacakan
site-menu-clean-address-untracked = Tidak ada parameter pelacakan yang dikenal { -brand-short-name }
site-menu-markup-heading = Markup
site-menu-markup-create = Buat Markup
site-menu-markup-exit = Keluar dari Markup
site-menu-markup-sub = Sorotan, tugas, dan komentar di laman ini
site-menu-markup-off = Markup tidak dapat dibuat di laman ini

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elemen
site-menu-remove-label = Hapus dari situs ini…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Hapus sebuah elemen…
site-menu-remove-sub = Setiap kali Anda berkunjung
site-menu-remove-off-private = Nonaktif di jendela pribadi, karena menghapus elemen menyimpan sebuah aturan.
site-menu-snip-label = Snip…
site-menu-snip-sub = Sampai Anda memuat ulang

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Aturan penghapusan untuk situs ini
site-rules-label-scope = Aturan penghapusan untuk { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Lihat semua ({ $count }) di Pengaturan
site-rules-manage = Kelola di Pengaturan
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Saat ini tidak menghapus apa pun di laman ini
       *[other] Menghapus { $count } elemen di laman ini
    }
site-rule-stops-download = Menghentikan sebuah unduhan di situs ini
site-rule-turned-off-on = Dinonaktifkan di { $host }
site-rule-set-for-site = Disetel untuk seluruh situs
site-rule-set-for-scope = Disetel untuk { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Hapus aturan ini
site-rule-delete-named = Hapus aturan ini: { $rule }
site-rule-delete-or-turn-on = Hapus aturan ini atau aktifkan kembali
site-rule-delete-or-turn-on-named = Hapus aturan ini atau aktifkan kembali: { $rule }
site-rule-delete-or-turn-off = Hapus atau nonaktifkan aturan ini
site-rule-delete-or-turn-off-named = Hapus atau nonaktifkan aturan ini: { $rule }
site-rule-delete-for-site = Hapus aturan untuk seluruh situs
site-rule-delete-for-scope = Hapus aturan untuk { $scope }
site-rule-turn-on-for = Aktifkan kembali aturan untuk { $host }
site-rule-turn-off-on = Nonaktifkan aturan di { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video dan audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video dan audio di situs ini
site-menu-media-label-scope = Video dan audio di { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript di situs ini
site-menu-javascript-label-scope = JavaScript di { $scope }
site-menu-javascript-on = JavaScript aktif
site-menu-javascript-off = JavaScript nonaktif
site-menu-javascript-note = Menonaktifkan JavaScript membuat beberapa situs tidak berfungsi.
site-menu-javascript-private = Jendela pribadi tidak dapat mengubah pengaturan ini.
site-menu-links-heading = Tautan
site-menu-keep-links = Pertahankan tautan di tab ini
site-menu-keep-links-note = Tautan antarlaman { $scope } tidak dapat membuka tab atau jendela baru.
site-menu-compatibility-heading = Kompatibilitas
site-menu-identify-as-chrome = Mengaku sebagai Chrome
site-menu-identify-as-chrome-note = Memberi tahu situs ini bahwa Anda menggunakan Chrome. Beberapa situs memblokir peramban lain atau tidak berfungsi dengan baik di peramban lain.
# The section's heading and the slider's name.
site-menu-zoom = Perbesaran
site-menu-zoom-reset = Setel Ulang
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Izin
site-menu-permissions-scope = Izin ini hanya untuk { $host }.
site-menu-storage-grants-heading = Situs tersemat yang dapat membuat Anda tetap masuk di situs ini
# The permission to open one kind of link in another app.
site-permission-open-links = Membuka tautan { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Bersihkan { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Sedang digunakan
site-permission-allowed-visit = Diizinkan untuk kunjungan ini
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } diblokir di laman ini

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Bersihkan kuki dan data situs
site-menu-clear-data-title = Bersihkan kuki dan data situs untuk { $site }?
site-menu-clear-data-body = Anda akan dikeluarkan dari situs ini dan tab akan dimuat ulang.
site-menu-clear-data-cancel = Batal
site-menu-clear-data-go = Bersihkan dan muat ulang

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Hanya alamat ini
site-scope-wide-sub = Seluruh situs

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Apa pun yang tidak disetel untuk { $name } mengikuti seluruh situs.
site-scope-follows-host = Apa pun yang tidak disetel untuk port { $port } mengikuti { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Pengaturan untuk { $name } mencakup setiap alamat di bawah { $name }. Apa pun yang tidak disetel untuk { $name } mengikuti seluruh situs.
site-scope-covers-port = Pengaturan untuk { $name } hanya mencakup port { $port }. Apa pun yang tidak disetel untuk port { $port } mengikuti { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
       *[other] { $host } mempertahankan pilihannya sendiri untuk { $list }.
    }
site-scope-kind-style = gaya
site-scope-kind-fingerprinting = sidik jari
site-scope-kind-protections = perlindungan
site-scope-kind-javascript = JavaScript
site-scope-kind-links = tautan
site-scope-kind-identify-as-chrome = Mengaku sebagai Chrome
site-scope-kind-media = video dan audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Izinkan
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Izinkan untuk sesi ini
site-permission-block = Blokir
site-permission-ask = Tanyakan
# The permission that lets a site offer to install an extension.
site-permission-install = Memasang ekstensi

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Dapat memasang ekstensi
site-permission-install-blocked = Tidak dapat memasang ekstensi
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: diizinkan
        [session] { $label }: diizinkan untuk sesi ini
        [ask] { $label }: selalu tanyakan
       *[blocked] { $label }: diblokir
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } di { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (baku)

## Whether a site may play video and audio by itself

site-media-allow = Selalu izinkan
site-media-ask = Tanyakan dulu
site-media-block = Selalu tolak

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift Situs Ini…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Memungkinkan Anda mengubah tampilan dan nuansa situs. Perubahan disinkronkan ke semua perangkat Anda.
site-style-close = Tutup
site-style-reset = Setel Ulang
site-style-cancel = Batal
site-style-save = Simpan
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Situs ini memiliki Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Warna
site-style-wheel-line = Seret titik besar untuk mewarnai laman. Makin jauh titik dari tengah, makin kuat warnanya.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Warna terang
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Warna gelap
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Merah, kekuatan { $strength } persen
        [orange] Jingga, kekuatan { $strength } persen
        [yellow] Kuning, kekuatan { $strength } persen
        [green] Hijau, kekuatan { $strength } persen
        [teal] Hijau kebiruan, kekuatan { $strength } persen
        [blue] Biru, kekuatan { $strength } persen
        [purple] Ungu, kekuatan { $strength } persen
       *[pink] Merah muda, kekuatan { $strength } persen
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Merah
        [orange] Jingga
        [yellow] Kuning
        [green] Hijau
        [teal] Hijau kebiruan
        [blue] Biru
        [purple] Ungu
       *[pink] Merah muda
    }
site-style-tint-none = Tanpa pewarnaan
site-style-contrast = Kontras
site-style-brightness = Kecerahan
site-style-saturation = Saturasi
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Tanpa perubahan
site-style-adjustment-more = { $percent } persen lebih banyak
site-style-adjustment-less = { $percent } persen lebih sedikit

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Tema
site-style-theme-auto = Otomatis
site-style-theme-light = Terang
site-style-theme-dark = Gelap
site-style-font = Fon
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Fon: { $font }
# The page's own font.
site-style-font-original = Asli
site-style-font-system = Sistem
site-style-font-serif = Serif
site-style-font-mono = Monospace
# A font that is easy to read.
site-style-font-readable = Mudah dibaca

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Pewarnaan merah
        [orange] Pewarnaan jingga
        [yellow] Pewarnaan kuning
        [green] Pewarnaan hijau
        [teal] Pewarnaan hijau kebiruan
        [blue] Pewarnaan biru
        [purple] Pewarnaan ungu
       *[pink] Pewarnaan merah muda
    }
site-style-summary-contrast-first = Kontras { $value }
site-style-summary-contrast = kontras { $value }
site-style-summary-brightness-first = Kecerahan { $value }
site-style-summary-brightness = kecerahan { $value }
site-style-summary-saturation-first = Saturasi { $value }
site-style-summary-saturation = saturasi { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Tema terang
       *[dark] Tema gelap
    }
site-style-summary-theme =
    { $theme ->
        [light] tema terang
       *[dark] tema gelap
    }
site-style-summary-font-first =
    { $font ->
        [system] Fon sistem
        [serif] Fon serif
        [mono] Fon monospace
       *[readable] Fon mudah dibaca
    }
site-style-summary-font =
    { $font ->
        [system] fon sistem
        [serif] fon serif
        [mono] fon monospace
       *[readable] fon mudah dibaca
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Klik bagian yang ingin dihapus
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Pilih
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Hapus { $element }
site-picker-snip-title = Klik bagian yang ingin dibuang
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Snip
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Snip { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Gambar
site-picker-element-link = Tautan
site-picker-element-frame = Bingkai
site-picker-element-video = Video
site-picker-element-audio = Audio
site-picker-element-sidebar = Bilah samping
site-picker-element-navigation = Navigasi
site-picker-element-header = Kepala laman
site-picker-element-footer = Kaki laman
site-picker-element-section = Bagian
site-picker-element-button = Tombol
site-picker-element-dialog = Dialog
# Any other element.
site-picker-element-box = Kotak

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Hapus dari situs ini
# The card's title, and the button that saves the rule.
site-picker-remove-from = Hapus dari { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Hapus dari
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Seberapa banyak yang dihapus
site-picker-count =
    { $count ->
       *[other] Menghapus { $count } elemen di laman ini
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Hentikan juga unduhannya
site-picker-download-sub-image = Gambar itu tidak akan dimuat sama sekali di situs ini.
site-picker-download-sub-frame = Bingkai itu tidak akan dimuat sama sekali di situs ini.
site-picker-download-sub-video = Video itu tidak akan dimuat sama sekali di situs ini.
site-picker-download-sub-audio = Audio itu tidak akan dimuat sama sekali di situs ini.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Disimpan ke Filter saya. Disinkronkan ke perangkat Anda.
site-picker-cancel = Batal
site-picker-remove = Hapus

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Dihapus dari { $site }
site-picker-snipped = Dibuang. Muat ulang untuk mengembalikan elemen itu.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Hapus dari situs ini nonaktif di sini.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Lupakan { $site }?
# The list of parts follows.
site-forget-body = Di setiap Workspace, ini membersihkan:
# The button that forgets the site.
site-forget-ok = Lupakan { $site }
site-forget-cancel = Batal
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Di setiap perangkat
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Di perangkat ini
site-forget-foot = { -brand-short-name } juga menghapus bagian yang disinkronkan dari perangkat Anda yang lain. Melupakan { $site } tidak dapat diurungkan.
site-forget-foot-unsynced = { -brand-short-name } juga menghapus bagian yang disinkronkan dari perangkat Anda yang lain. Melupakan { $site } tidak dapat diurungkan. Sebagian riwayat { $site } bisa tetap ada di perangkat Anda yang lain.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Pengaturan untuk situs ini
site-forget-part-exceptions = Pengecualian sidik jari
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Aturan elemen yang dihapus
site-forget-part-favorites = Favorit dan sematan
site-forget-part-archive = Tab terarsip
site-forget-part-history = Riwayat
site-forget-part-downloads = Unduhan
site-forget-part-data = Kuki dan data situs
site-forget-part-caches = Tembolok
site-forget-part-permissions = Izin
site-forget-part-cert-exceptions = Pengecualian sertifikat
# The settings saved for single addresses of the site.
site-forget-part-hosts = Pengaturan untuk alamat di { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
       *[other] { $count } kunjungan
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
       *[other] { $count } host
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Hanya kuki
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Menghitung…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Satu bagian { $site } tidak terlupakan
        [2] Dua bagian { $site } tidak terlupakan
        [3] Tiga bagian { $site } tidak terlupakan
        [4] Empat bagian { $site } tidak terlupakan
        [5] Lima bagian { $site } tidak terlupakan
        [6] Enam bagian { $site } tidak terlupakan
        [7] Tujuh bagian { $site } tidak terlupakan
        [8] Delapan bagian { $site } tidak terlupakan
        [9] Sembilan bagian { $site } tidak terlupakan
        [10] Sepuluh bagian { $site } tidak terlupakan
       *[other] { $count } bagian { $site } tidak terlupakan
    }
site-forget-failed-reason = { -brand-short-name } tidak dapat menulis ke disk.
site-forget-try-again = Coba lagi

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafis
site-fp-canvas-noise-label = Derau Canvas
site-fp-canvas-noise-note = Menambahkan derau halus pada gambar yang dibaca balik situs dari canvas. Penyunting gambar mungkin menampilkan pergeseran warna yang sangat kecil.
site-fp-webgl-bucket-label = Pengelompokan vendor WebGL
site-fp-webgl-bucket-note = Melaporkan kartu grafis Anda sebagai keluarga yang umum. Beberapa gim mungkin memilih kualitas lebih rendah.
site-fp-webgpu-flag-label = Penanda fallback WebGPU disembunyikan
site-fp-webgpu-flag-note = Menyembunyikan apakah WebGPU berjalan lewat perangkat lunak. Situs mungkin mencoba grafis yang tidak dapat dijalankan cepat oleh perangkat Anda.
site-fp-webgpu-timestamps-label = Kueri stempel waktu WebGPU disembunyikan
site-fp-webgpu-timestamps-note = Menyembunyikan pengukuran waktu GPU yang presisi. Alat pemrofilan GPU kehilangan waktu yang tepat.
site-fp-canvas-3p-label = Pembacaan canvas pihak ketiga diblokir
site-fp-canvas-3p-note = Bingkai tersemat tidak dapat membaca gambar canvas. Peta, captcha, atau penyunting tersemat mungkin gagal.
site-fp-webgl-fixed-label = String WebGL tetap
site-fp-webgl-fixed-note = Setiap { -brand-short-name } melaporkan string grafis yang sama. Situs 3D mungkin memilih shader yang salah atau menolak berjalan.
site-fp-gl-limits-label = Batas WebGL dan WebGPU dibatasi
site-fp-gl-limits-note = Melaporkan batas grafis yang umum. Situs 3D yang berat mungkin menurunkan detail atau gagal.
site-fp-gl-noise-label = Derau pembacaan balik WebGL
site-fp-gl-noise-note = Menambahkan derau pada piksel yang dibaca balik dari WebGL. Tangkapan layar dari alat 3D mungkin tampak berbintik.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Fon dan teks
site-fp-lang-fonts-label = Hanya fon paket bahasa
site-fp-lang-fonts-note = Situs hanya melihat fon yang disertakan dengan bahasa sistem Anda. Fon yang Anda pasang tidak terlihat.
site-fp-math-label = Hasil Math standar
site-fp-math-note = Fungsi Math memberi hasil yang sama di setiap perangkat. Alat ilmiah mungkin berbeda pada digit terakhir.
site-fp-emoji-label = Fon emoji bawaan
site-fp-emoji-note = Emoji menggunakan fon milik { -brand-short-name } sendiri, sama di setiap perangkat. Emoji tampak berbeda dari emoji sistem Anda, dan emoji terbaru mungkin tampil dengan gaya sistem Anda.
site-fp-generics-label = Fon generik dibatasi
site-fp-generics-note = Serif, sans-serif, dan monospace dipetakan ke fon tetap. Laman mungkin tampak lebih polos daripada yang dimaksudkan.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Tampilan
site-fp-accent-label = Warna aksen OS disembunyikan
site-fp-accent-note = Situs mendapat warna aksen standar. Kontrol formulir tidak akan cocok dengan warna sistem Anda.
site-fp-a11y-hidden-label = Kurangi transparansi dan warna terbalik disembunyikan
site-fp-a11y-hidden-note = Situs tidak dapat mengetahui bahwa pengaturan sistem ini aktif, sehingga situs tidak akan menyesuaikan diri dengan pengaturan itu.
site-fp-srgb-label = sRGB dan rentang standar
site-fp-srgb-note = Melaporkan layar standar. Gambar HDR dan gambar warna lebar tampil dalam warna standar.
site-fp-sys-colours-label = Warna sistem pengganti
site-fp-sys-colours-note = Situs mendapat warna sistem standar. Beberapa kontrol mungkin tampak tidak sesuai tema.
site-fp-motion-label = Kurangi gerakan dan kontras disembunyikan
site-fp-motion-note = Situs tidak dapat melihat bahwa Anda meminta gerakan dikurangi atau kontras ditambah. Jika Anda mengandalkan pengurangan gerakan atau penambahan kontras, biarkan ini nonaktif, karena situs tidak akan mematuhi kedua pengaturan itu.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Layar dan jendela
site-fp-size-label = Ukuran layar dikelompokkan
site-fp-size-note = Melaporkan layar Anda sebagai ukuran umum yang sama dengan atau lebih besar dari ukuran aslinya. Pop-up mungkin terbuka sedikit meleset dari tempatnya.
site-fp-avail-label = Layar yang tersedia
site-fp-avail-note = Melaporkan layar yang tersedia sebagai seluruh layar. Pop-up mungkin terbuka sedikit meleset dari tempatnya.
site-fp-outer-label = Ukuran luar jendela
site-fp-outer-note = Melaporkan jendela sebagai laman ditambah bilah alat standar. Pop-up yang ukurannya mengikuti jendela mungkin sedikit meleset.
site-fp-pos-label = Posisi jendela 0,0
site-fp-pos-note = Situs melihat jendela di kiri atas. Pop-up yang ditempatkan di sebelah jendela mungkin muncul di tempat lain.
site-fp-depth-label = Kedalaman warna
site-fp-depth-note = Melaporkan kedalaman warna yang dilaporkan sebagian besar layar di sistem Anda. Tidak ada gangguan yang diketahui.
site-fp-size-tight-label = Kelompok ukuran layar lebih ketat
site-fp-size-tight-note = Melaporkan layar Anda sebagai salah satu dari beberapa ukuran yang sangat umum, yang sama dengan atau lebih besar dari ukuran aslinya. Pop-up mungkin terbuka lebih jauh dari tempatnya.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Menambahkan margin agar laman berukuran umum. Anda akan melihat bilah di sekeliling laman.
site-fp-dpr-label = Rasio piksel perangkat tetap
site-fp-dpr-note = Melaporkan skala layar 2 pada perbesaran normal. Teks dan gambar mungkin tampak sedikit kurang tajam.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, video, dan media
site-fp-audio-noise-label = Derau audio
site-fp-audio-noise-note = Menambahkan perubahan yang tidak terdengar pada audio yang dianalisis atau dirender luring oleh situs. Alat audio mungkin mengukur level sedikit lebih rendah.
site-fp-voices-label = Hanya suara baku OS
site-fp-voices-note = Fitur baca nyaring menggunakan suara bawaan sistem untuk bahasa Anda. Suara yang Anda tambahkan, atau suara untuk bahasa lain, tidak ditawarkan.
site-fp-vstats-label = Statistik bingkai video
site-fp-vstats-note = Menyembunyikan jumlah bingkai yang terlewat. Situs streaming mungkin kurang tepat memilih kualitas.
site-fp-merr-label = Teks kesalahan media
site-fp-merr-note = Kesalahan media memberi pesan umum. Pemutar mungkin menampilkan kesalahan yang kurang membantu.
site-fp-captions-label = Pemuatan teks takarir
site-fp-captions-note = Berkas takarir dimuat seperti konten laman lainnya. Takarir di beberapa pemutar mungkin tidak muncul.
site-fp-devices-label = Daftar perangkat tetap sebelum izin
site-fp-devices-note = Situs melihat satu kamera dan satu mikrofon sampai Anda mengizinkan jenis perangkat itu. Pemilih perangkat menampilkan daftar lengkap suatu jenis hanya setelah Anda mengizinkannya.
site-fp-hwdec-label = Dekode perangkat keras dan DRM dinormalkan
site-fp-hwdec-note = Melaporkan dekode video standar dan menyembunyikan DRM perangkat keras. Layanan streaming mungkin memilih kualitas atau resolusi lebih rendah.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Bahasa dan wilayah
site-fp-all-languages-label = Beri tahu situs semua bahasa Anda
site-fp-all-languages-note = Memungkinkan situs menawarkan bahasa Anda yang lain, dan membuat Anda lebih mudah dilacak. Selagi nonaktif, situs hanya melihat bahasa pertama Anda.
site-fp-tz-label = Zona waktu disamarkan
site-fp-tz-note = Melaporkan zona waktu Anda sebagai UTC. Kalender dan situs pemesanan mungkin menampilkan waktu yang salah.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Perangkat keras dan perangkat
site-fp-real-cores-label = Laporkan jumlah inti CPU yang sebenarnya
site-fp-real-cores-note = Aplikasi web yang berat mungkin berjalan lebih cepat, dan Anda lebih mudah dilacak. Selagi nonaktif, setiap situs melihat jumlah yang berbeda, antara setengah hingga seluruh inti Anda.
site-fp-touch-label = Titik sentuh diringkas
site-fp-touch-note = Melaporkan dukungan sentuh sebagai ya atau tidak. Tidak ada gangguan yang diketahui.
site-fp-radius-label = Radius dan tekanan sentuh dinolkan
site-fp-radius-note = Menyembunyikan ukuran jari dan tekanan. Aplikasi menggambar kehilangan tekanan sentuh.
site-fp-pdf-label = Penanda penampil PDF
site-fp-pdf-note = Situs selalu melihat penampil PDF bawaan. Tidak ada gangguan yang diketahui.
site-fp-gp-id-label = ID gamepad generik
site-fp-gp-id-note = Gamepad standar melaporkan nama generik. Gim mungkin tidak menampilkan nama pengontrol Anda.
site-fp-perm-states-label = Status izin
site-fp-perm-states-note = Izin yang Anda blokir untuk setiap situs terbaca sebagai belum ditanyakan. Situs mungkin meminta izin yang Anda blokir di semua tempat.
site-fp-gp-block-label = Gamepad diblokir
site-fp-gp-block-note = Situs tidak dapat menggunakan gamepad. Gim peramban tidak akan melihat pengontrol Anda.
site-fp-pen-label = Tekanan dan kemiringan pena dinormalkan
site-fp-pen-note = Pena melaporkan tekanan dan kemiringan tetap. Aplikasi menggambar kehilangan tekanan pena.
site-fp-kb-label = Tata letak papan ketik disamarkan
site-fp-kb-note = Melaporkan tata letak papan ketik standar. Gim dan pintasan mungkin menampilkan tombol yang salah.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Pewaktuan
site-fp-timers-label = Pewaktu lebih kasar
site-fp-timers-note = Membulatkan pewaktu lebih kasar. Animasi, gim, dan tolok ukur mungkin tersendat.
site-fp-fps-label = Batas bingkai 60 Hz
site-fp-fps-note = Membatasi animasi pada 60 bingkai per detik. Layar dengan laju penyegaran tinggi tampak kurang mulus.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Jaringan
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (panggilan di peramban)
site-fp-webrtc-on-label = Izinkan panggilan
site-fp-webrtc-on-note = Panggilan dan obrolan video berfungsi. Situs tidak melihat alamat jaringan lokal Anda.
site-fp-webrtc-proxy-label = Hanya melalui proksi Anda
site-fp-webrtc-proxy-note = Panggilan hanya tersambung melalui proksi Anda, dan hanya jika layanannya menyediakan relai yang terjangkau melalui proksi itu. Tanpa proksi, panggilan tidak akan tersambung.
site-fp-webrtc-off-label = Blokir
site-fp-webrtc-off-note = Situs tidak dapat menggunakan WebRTC. Panggilan dan obrolan video di peramban tidak akan berfungsi.
site-fp-rtc-proxy-label = WebRTC tidak pernah melewati proksi
site-fp-rtc-proxy-note = Panggilan juga melewati proksi Anda. Panggilan mungkin tersambung lebih lambat di balik proksi.
site-fp-partition-label = Sambungan berproksi dipartisi
site-fp-partition-note = Setiap situs mendapat sambungan berproksi tersendiri. Laman mungkin dimuat sedikit lebih lambat.
site-fp-prefetch-label = Prefetch nonaktif
site-fp-prefetch-note = { -brand-short-name } tidak memuat tautan sebelum Anda mengekliknya. Laman mungkin terbuka sesaat lebih lambat.
site-fp-encrypted-dns-label = DNS terenkripsi
site-fp-encrypted-dns-note = { -brand-short-name } mencari situs melalui resolver terenkripsi. Filter di router berhenti berfungsi, begitu juga nama di jaringan rumah atau kantor Anda sampai Anda menambahkan nama itu ke DNS aman › Nama internal.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Sinyal privasi
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Memberi tahu situs agar tidak menjual atau membagikan data Anda. Di beberapa tempat, hukum mewajibkan situs mematuhi permintaan ini.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Meminta situs agar tidak melacak Anda. Tidak ada yang mewajibkan situs mematuhi permintaan ini, dan hanya sedikit yang mematuhinya.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Kompatibilitas
site-fp-moz-compat-label = Perbaikan kompatibilitas dari Mozilla
site-fp-moz-compat-note = Melemahkan perlindungan di situs Google dan Bing, mengikuti daftar yang diterbitkan Mozilla. Ini dapat memperbaiki fungsi di situs tersebut, tetapi situs itu juga lebih mudah mengenali perangkat Anda.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Situs membaca gambar canvas dan WebGL tanpa derau.
site-fp-exception-fonts-label = Fon terpasang
site-fp-exception-fonts-note = Situs melihat fon yang Anda pasang.
site-fp-exception-voices-label = Semua suara ucapan
site-fp-exception-voices-note = Situs dapat membaca nyaring dengan setiap suara di sistem Anda.
site-fp-exception-languages-label = Semua bahasa Anda
site-fp-exception-languages-note = Situs melihat setiap bahasa yang Anda setel.
site-fp-exception-gpu-timing-label = Kueri stempel waktu WebGPU
site-fp-exception-gpu-timing-note = Situs dapat mengukur waktu kerja GPU dengan presisi.
site-fp-exception-audio-label = Perangkat keras audio standar
site-fp-exception-audio-note = Situs melihat laju sampel, latensi keluaran, dan jumlah kanal standar.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Pengecualian sidik jari hanya berfungsi untuk situs bernama, tidak untuk alamat seperti ini.
