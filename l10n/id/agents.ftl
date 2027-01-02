# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Izinkan
agents-ask-deny = Tolak
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Ingat untuk
agents-ask-site = Agen “{ $agent }” ingin membuka { $site }.
agents-ask-site-computer = Agen “{ $agent }” ingin membuka { $site }, sebuah layanan di perangkat ini.
agents-ask-site-network = Agen “{ $agent }” ingin membuka { $site }, sebuah perangkat di jaringan lokal Anda.
agents-ask-allow-all-sites = Izinkan semua situs
agents-ask-downloads = Agen “{ $agent }” ingin mengunduh berkas dari { $site }.
agents-ask-downloads-always-allow = Selalu izinkan unduhan
agents-ask-downloads-always-deny = Selalu tolak unduhan
agents-ask-downloads-always-allow-site = Selalu izinkan unduhan dari { $site }
agents-ask-downloads-always-deny-site = Selalu tolak unduhan dari { $site }
agents-ask-uploads = Agen “{ $agent }” ingin mengunggah berkas dari perangkat ini ke { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Izinkan hanya mengirim berkas-berkas ini. Selalu izinkan juga mengizinkan { $agent } mengirim berkas dari { $folders } ke { $site } tanpa bertanya lagi, sesuai pilihan di bawah. Berkas tersembunyi tetap ditanyakan. Sekarang { $agent } meminta untuk mengirim:
agents-ask-uploads-always-allow = Selalu izinkan unggahan
agents-ask-uploads-always-deny = Selalu tolak unggahan
agents-ask-uploads-always-allow-site = Selalu izinkan unggahan ke { $site }
agents-ask-uploads-always-deny-site = Selalu tolak unggahan ke { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Selalu izinkan mencakup
agents-ask-uploads-folder-only = Hanya folder ini
agents-ask-uploads-subfolders = Folder ini dan folder di dalamnya
agents-ask-devtools = Agen “{ $agent }” ingin menggunakan alat pengembang di { $site }.
agents-ask-devtools-detail = { $agent } dapat membaca pesan konsol dan lalu lintas jaringan laman { $site }, serta menjalankan skrip di laman itu. Pesan konsol, lalu lintas jaringan, dan skrip semuanya dapat menjangkau detail akun, kode masuk, atau apa yang Anda ketik. { -brand-short-name } mengingat jawaban Anda. Anda dapat mengubah jawaban Anda di Pengaturan › Agen.
agents-ask-devtools-detail-site = { $agent } dapat membaca pesan konsol dan lalu lintas jaringan laman { $site }, serta menjalankan skrip di laman itu. Pesan konsol, lalu lintas jaringan, dan skrip semuanya dapat menjangkau detail akun, kode masuk, atau apa yang Anda ketik. { -brand-short-name } mengingat jawaban Anda untuk { $site }. Anda dapat mengubah jawaban Anda di Pengaturan › Agen.
agents-ask-markup = Agen “{ $agent }” ingin membaca dan menambahkan Catatan Markup di { $site }.
agents-ask-remove-notes = Agen “{ $agent }” ingin menghapus Catatan Markup yang tidak ditambahkan agen itu.
agents-ask-remembered = { -brand-short-name } mengingat jawaban Anda. Anda dapat mengubah jawaban Anda di Pengaturan › Agen.
agents-ask-remembered-site = { -brand-short-name } mengingat jawaban Anda untuk { $site }. Anda dapat mengubah jawaban Anda di Pengaturan › Agen.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [1] { -brand-short-name } memblokir sebuah berkas pengganti
       *[other] { -brand-short-name } memblokir berkas-berkas pengganti
    }
agents-files-replaced =
    { $count ->
        [1] Agen “{ $agent }” meminta untuk mengunggah { $files } ke { $site }. Berkas lain menggantikan { $files } setelah { -brand-short-name } memeriksa unggahan itu, sehingga { -brand-short-name } memblokir berkas pengganti itu.
       *[other] Agen “{ $agent }” meminta untuk mengunggah { $files } ke { $site }. Berkas-berkas lain menggantikan { $files } setelah { -brand-short-name } memeriksa unggahan itu, sehingga { -brand-short-name } memblokir berkas-berkas pengganti itu.
    }
agents-files-replaced-settings = Pengaturan agen
agents-files-replaced-dismiss = Tutup

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agen “{ $agent }” ingin membuka aplikasi dari { $site }.
agents-ask-app-detail-named = { $site } meminta untuk membuka tautan { $scheme } dengan { $app }. Izinkan hanya membuka tautan ini:
agents-ask-app-detail = { $site } meminta untuk membuka tautan { $scheme } di aplikasi lain. Izinkan hanya membuka tautan ini:
agents-ask-app-always-allow = Selalu izinkan tautan { $scheme }
agents-ask-app-always-deny = Selalu tolak tautan { $scheme }
agents-ask-app-always-allow-site = Selalu izinkan tautan { $scheme } dari { $site }
agents-ask-app-always-deny-site = Selalu tolak tautan { $scheme } dari { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
       *[other] { $site } menawarkan { $count } alat kepada agen “{ $agent }”: { $tools }. Izinkan { $agent } melihat dan menggunakan alat itu?
    }
agents-ask-tools-more = { $site } menawarkan { $count } alat kepada agen “{ $agent }”: { $tools } dan { $more } lainnya. Izinkan { $agent } melihat dan menggunakan alat itu?
agents-ask-tools-detail = { $site } menulis alat-alat ini beserta deskripsinya. { -brand-short-name } tetap bertanya sebelum sebuah alat mengirim apa pun yang menurut pengaturan Anda untuk { $site } perlu ditanyakan.
agents-ask-tool-call = Agen “{ $agent }” ingin menggunakan alat “{ $tool }” dari { $site }.
agents-ask-tool-call-detail = Kode milik { $site } sendiri yang menjalankan alat ini, dan alat ini dapat melakukan apa pun yang dapat dilakukan akun Anda di { $site }. { $site } mendeskripsikan alat ini sebagai: { $description }
agents-ask-tool-call-detail-undescribed = Kode milik { $site } sendiri yang menjalankan alat ini, dan alat ini dapat melakukan apa pun yang dapat dilakukan akun Anda di { $site }. { $site } mendeskripsikan alat ini sebagai: (tanpa deskripsi)
agents-ask-tool-call-sends = Alat ini akan mengirim: { $sent }
agents-ask-tool-always-allow = Selalu izinkan “{ $tool }”
agents-ask-tool-always-allow-site = Selalu izinkan “{ $tool }” di { $site }
agents-ask-tools-always-deny = Selalu tolak alat situs ini
agents-ask-tools-always-deny-site = Selalu tolak alat dari { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agen “{ $agent }” akan mengirim:
agents-ask-writes-detail = Klik atau ketikan di laman mengirim permintaan-permintaan ini. Izinkan?
agents-ask-writes-detail-late = Laman tempat agen mengeklik atau mengetik mengirim permintaan-permintaan ini setelah agen selesai. Izinkan?
# The last line of the list of requests.
agents-ask-writes-more = dan { $count } lainnya
agents-ask-writes-always-allow = Selalu izinkan penulisan
agents-ask-writes-always-deny = Selalu tolak penulisan
agents-ask-writes-always-allow-sites = Selalu izinkan penulisan di { $sites }
agents-ask-writes-always-deny-sites = Selalu tolak penulisan di { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Sandingkan agen “{ $agent }” dengan { -brand-short-name }?
agents-pair-detail = Agen mendapat jendela dan Workspace terpisah, dan dapat menjelajah di Workspace itu sambil Anda mengawasi.
agents-pair-again = “{ $agent }” pernah disandingkan. Workspace dan izin dari sesi sebelumnya dipertahankan.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Terisolasi
agents-pair-asked-isolated = { $agent } meminta Workspace terisolasi. Agen mulai dalam keadaan keluar dari setiap situs.
agents-pair-asked-shared = { $agent } meminta Workspace bersama. Agen dapat menggunakan sesi masuk Anda di setiap situs.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Izinkan agen menggunakan sesi masuk saya saja
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Isolasi Workspace itu saja, agar agen mulai dalam keadaan keluar
agents-pair-deny = Tolak
agents-pair-allow = Sandingkan

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Tugas: { $task }
agents-pair-fact-client = Klien: { $client }
agents-pair-fact-dir = Dijalankan di: { $dir }
agents-pair-fact-started = Dimulai: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } mengendalikan Workspace ini
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } mengendalikan Workspace ini.
agents-overlay-stopped = Anda menghentikan { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Anda menghentikan { $agent }. Agen tidak dapat bertindak sampai Anda menekan Lanjutkan.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } menunggu Anda: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Laman ini ingin Anda mengonfirmasi bahwa Anda manusia. Ambil kendali untuk melakukannya.
agents-overlay-take = Ambil kendali
agents-overlay-take-tooltip = Jeda agen dan gunakan sendiri Workspace ini. Kembalikan Workspace kepada agen setelah Anda selesai.
agents-overlay-stop = Hentikan agen
agents-overlay-stop-label = Hentikan { $agent }
agents-overlay-stop-tooltip = Hentikan agen dan akhiri apa yang sedang dikerjakannya. Agen tidak dapat bertindak lagi sampai Anda menekan Lanjutkan.
agents-overlay-resume = Lanjutkan
agents-overlay-resume-label = Lanjutkan { $agent }
agents-overlay-resume-tooltip = Izinkan agen bertindak lagi di Workspace ini.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
       *[other] Bersikap sopan: paling banyak { $rate } tindakan per detik di setiap situs
    }
agents-bar-you-control = Anda mengendalikan Workspace ini.
agents-bar-give-back = Kembalikan Workspace kepada { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Anda mengendalikan Workspace ini. Tombol Kembalikan Workspace kepada { $agent } ada di atas laman.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Mengeklik
agents-did-click = Sudah mengeklik
agents-doing-type = Mengetik
agents-did-type = Sudah mengetik
agents-doing-fill-form = Mengisi formulir
agents-did-fill-form = Sudah mengisi formulir
agents-doing-select-option = Memilih opsi
agents-did-select-option = Sudah memilih opsi
agents-doing-press-keys = Menekan tombol
agents-did-press-keys = Sudah menekan tombol
agents-doing-scroll = Menggeser
agents-did-scroll = Sudah menggeser
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Menjawab laman
agents-did-answer-dialog = Sudah menjawab dialog
agents-doing-upload = Mengunggah berkas
agents-did-upload = Sudah mengunggah berkas
agents-doing-read-notes = Membaca Catatan Markup
agents-did-read-notes = Selesai membaca Catatan Markup
agents-doing-add-note = Menambahkan Catatan Markup
agents-did-add-note = Sudah menambahkan Catatan Markup
agents-doing-reply-note = Membalas Catatan Markup
agents-did-reply-note = Sudah membalas Catatan Markup
agents-doing-remove-note = Menghapus Catatan Markup
agents-did-remove-note = Sudah menghapus Catatan Markup
agents-doing-list-requests = Membaca permintaan jaringan
agents-did-list-requests = Selesai membaca permintaan jaringan
agents-doing-read-request = Membaca sebuah permintaan jaringan
agents-did-read-request = Selesai membaca sebuah permintaan jaringan
agents-doing-read-page = Membaca laman
agents-did-read-page = Selesai membaca laman
# The agent takes a screenshot.
agents-doing-screenshot = Melihat laman
agents-did-screenshot = Sudah melihat laman
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Membaca sebuah laman
agents-did-read-new-page = Sudah membaca sebuah laman
agents-doing-wait = Menunggu laman
agents-did-wait = Sudah menunggu laman
agents-doing-read-console = Membaca konsol
agents-did-read-console = Selesai membaca konsol
agents-doing-run-script = Menjalankan skrip
agents-did-run-script = Sudah menjalankan skrip
agents-doing-read-styles = Membaca gaya
agents-did-read-styles = Selesai membaca gaya
agents-doing-open-tab = Membuka tab
agents-did-open-tab = Sudah membuka tab
agents-doing-navigate = Menuju sebuah laman
agents-did-navigate = Sudah menuju sebuah laman
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Akses agen
agents-access-switch = Izinkan agen AI menggunakan { -brand-short-name }
agents-status-off = Tidak ada agen AI yang dapat tersambung ke { -brand-short-name }.
agents-status-on = Aktif.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
       *[other] Aktif. { $count } agen tersanding.
    }
agents-status-on-none = Aktif. Belum ada agen tersanding.
agents-problem = Akses agen tidak dapat dimulai.
agents-problem-file = Akses agen tidak dapat dimulai: { -brand-short-name } tidak dapat membaca daftar agen tersandingnya.
agents-problem-directory = Akses agen tidak dapat dimulai: { -brand-short-name } tidak dapat menjadikan folder agennya privat.
agents-page-tools-switch = Izinkan situs menawarkan alat kepada agen
agents-page-tools-description = Situs dapat menawarkan tindakan kepada agen AI, seperti mencari atau menambahkan ke keranjang.
agents-page-tools-description-off = Situs dapat menawarkan tindakan kepada agen AI, seperti mencari atau menambahkan ke keranjang. Aktifkan akses agen untuk mengubah pengaturan ini.
agents-tailnet-switch = Izinkan agen AI di tailnet Anda menggunakan { -brand-short-name }
agents-tailnet-switch-off = Aktifkan akses agen untuk mengubah pengaturan ini.
agents-tailnet-switch-off-kept = { -brand-short-name } menyimpan info masuk dan pengaturan Tailscale Anda. Aktifkan akses agen untuk mengubah pengaturan ini.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Batas untuk setiap agen
agents-polite-rate-label = Batas kecepatan untuk agen yang sopan
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Selagi Bersikap sopan dicentang pada overlay sebuah agen, agen itu melakukan paling banyak sejumlah ini tindakan per detik di satu situs.
agents-polite-rate-error = Masukkan bilangan bulat dari 1 sampai 100.
agents-wait-label = Berapa lama agen menunggu jawaban Anda
agents-wait-description = Saat agen meminta untuk melakukan sesuatu, { -brand-short-name } menampilkan pertanyaan dan agen menunggu jawaban Anda selama ini.
#   $count (Number)
agents-wait-minutes =
    { $count ->
       *[other] { $count } menit
    }
agents-wait-hours =
    { $count ->
       *[other] { $count } jam
    }
agents-retention-label = Hapus Workspace agen yang tidak digunakan
agents-retention-description = Jika tidak ada sesi yang menggunakan Workspace sebuah agen selama ini, { -brand-short-name } menghapus Workspace itu beserta tab di dalamnya.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
       *[other] Setelah { $count } hari
    }
agents-retention-never = Tidak pernah
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Izinkan WebDriver menggunakan kuki Workspace Anda
agents-webdriver-cookies-description = { -brand-short-name } memberi tab yang dibuka WebDriver sebuah Workspace terpisah dengan kuki terpisah. Jika pengaturan ini aktif, skrip WebDriver mendapat sesi masuk Anda.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Tidak tersambung.
agents-client-connected = Tersambung.
agents-client-changed = Aplikasi ini memiliki entri { -brand-short-name } yang Anda ubah. Sambungkan akan mengganti entri itu.
agents-client-moved = Aplikasi ini menunjuk ke { -brand-short-name } yang sudah berpindah. Sambungkan akan memperbarui entri aplikasi ini.
agents-client-broken = Aplikasi ini menunjuk ke { -brand-short-name } yang tidak ada di perangkat ini. Perbaiki akan mengarahkan aplikasi ke { -brand-short-name } ini.
agents-client-missing = Tidak ditemukan di perangkat ini.
agents-client-unreadable = { -brand-short-name } tidak dapat membaca pengaturan aplikasi ini, sehingga { -brand-short-name } membiarkan pengaturan itu apa adanya.
agents-client-connect = Sambungkan
agents-client-connect-label = Sambungkan { $app }
agents-client-disconnect = Putuskan
agents-client-disconnect-label = Putuskan { $app }
agents-client-fix = Perbaiki
agents-client-fix-label = Perbaiki { $app }
agents-client-not-changed = { -brand-short-name } tidak dapat mengubah pengaturan { $app }. Gunakan jalur atau JSON di bawah untuk menambahkan { -brand-short-name } secara manual.
agents-client-claude-code-connected = Claude Code tersambung. Mulai sesi Claude Code baru untuk menggunakan { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code terputus. Mulai sesi Claude Code baru agar Claude Code berhenti menggunakan { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop tersambung. Keluar dari Claude Desktop lalu buka kembali untuk menggunakan { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop terputus. Keluar dari Claude Desktop lalu buka kembali agar Claude Desktop berhenti menggunakan { -brand-short-name }.
agents-client-chatgpt-connected = Aplikasi desktop ChatGPT dan Codex tersambung. Mulai ulang aplikasi ChatGPT atau Codex untuk menggunakan { -brand-short-name }.
agents-client-chatgpt-disconnected = Aplikasi desktop ChatGPT dan Codex terputus. Mulai ulang aplikasi ChatGPT dan Codex agar keduanya berhenti menggunakan { -brand-short-name }.
agents-client-cursor-connected = Cursor tersambung. Mulai ulang Cursor untuk menggunakan { -brand-short-name }.
agents-client-cursor-disconnected = Cursor terputus. Mulai ulang Cursor agar Cursor berhenti menggunakan { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe tersambung. Mulai sesi Vibe baru untuk menggunakan { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe terputus. Mulai sesi Vibe baru agar Mistral Vibe berhenti menggunakan { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME membawa setiap jendela baru ke depan, sehingga saat aplikasi AI memulai { -brand-short-name }, { -brand-short-name } terbuka di atas jendela yang sedang Anda gunakan. Agar { -brand-short-name } tetap di belakang jendela yang sedang Anda gunakan, jalankan { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Disalin
agents-copy-failed = Tidak dapat menyalin. Teks sudah dipilih.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Belum ada agen tersanding
agents-list-empty-body = Agen yang Anda sandingkan muncul di daftar ini.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
       *[other] { $count } Workspace.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Agen ini tidak memiliki aturan situs.
       *[other] Agen ini memiliki { $count } aturan situs.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Di situs lain, Membuka laman disetel ke { $open ->
        [allow] Izinkan
        [deny] Tolak
       *[ask] Tanyakan
    } dan Membuat perubahan disetel ke { $changes ->
        [allow] Izinkan
        [deny] Tolak
       *[ask] Tanyakan
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Di situs lain, Membuka laman disetel ke { $open ->
        [allow] Izinkan
        [deny] Tolak
       *[ask] Tanyakan
    }, Membuat perubahan disetel ke { $changes ->
        [allow] Izinkan
        [deny] Tolak
       *[ask] Tanyakan
    }, dan Alat situs disetel ke { $tools ->
        [off] Nonaktif
        [on] Aktif
       *[ask] Tanyakan
    }.
# A link to the agent's page.
agents-row-permissions = Izin
agents-row-permissions-label = Izin untuk { $agent }
agents-row-unpair = Lepas sandingan
agents-row-unpair-label = Lepas sandingan { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agen
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Pengaturan
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Izin
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Lepas sandingan
agents-page-unpair-note = Melepas sandingan memutus sambungan agen dan menghapus izinnya.
agents-page-unpair = Lepas sandingan { $agent }
agents-unpair-title = Lepas sandingan { $agent }?
agents-unpair-body = Sambungan { $agent } diputus sekarang, dan { -brand-short-name } menghapus izin agen itu. Untuk menggunakan { -brand-short-name } lagi, agen itu harus disandingkan lagi.
agents-unpair-ok = Lepas sandingan
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [1] Hapus juga Workspace agen ini beserta tab di dalamnya
       *[other] Hapus juga { $count } Workspace agen ini beserta tab di dalamnya
    }
agents-unpaired = Sandingan { $agent } dilepas. Sambungan agen itu sudah ditutup.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace Tanpa Judul

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Tanyakan
agents-setting-allow = Izinkan
agents-setting-deny = Tolak
agents-every-site = Setiap situs
agents-every-site-note = Situs yang memiliki aturan sendiri di bawah mengikuti aturan itu untuk setiap pengaturan yang diubah aturan tersebut.
agents-open-name = Membuka laman
agents-open-every-label = Membuka laman di setiap situs
agents-open-every-ask = { -brand-short-name } bertanya kepada Anda saat agen pertama kali membuka sebuah situs, dan jawaban Anda menjadi aturan situs itu sendiri.
agents-open-every-allow = Agen membuka dan membaca laman situs tanpa bertanya, kecuali layanan di perangkat ini atau perangkat lain di jaringan lokal Anda.
agents-open-every-deny = Agen tidak dapat membuka situs yang tidak memiliki aturan sendiri.
agents-changes-name = Membuat perubahan
agents-changes-every-label = Membuat perubahan di setiap situs
agents-changes-every-ask = { -brand-short-name } bertanya kepada Anda sebelum agen mengirim formulir atau membuat perubahan lain di sebuah situs.
agents-changes-every-allow = Agen mengirim formulir dan membuat perubahan lain di sebuah situs tanpa bertanya.
agents-changes-every-deny = Agen tidak dapat mengirim formulir atau membuat perubahan lain di sebuah situs.
agents-tools-heading = Alat situs
agents-tools-label = Alat situs untuk agen ini
agents-tools-off = Nonaktif
agents-tools-ask = Tanyakan
agents-tools-on = Aktif
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Nonaktif: Agen ini tidak pernah melihat alat situs mana pun. { -brand-short-name } tetap menyimpan pengaturan per situs dan alat yang diingat untuk agen ini.
agents-tools-ask-note = Tanyakan: { -brand-short-name } bertanya kepada Anda sebelum setiap pemanggilan alat yang dilakukan agen ini. Aturan situs itu sendiri di bawah dapat mengizinkan atau memblokir alat situs itu.
agents-tools-on-note = Aktif: Pemanggilan alat mengikuti tingkat akses situs. Alat yang diingat berjalan tanpa bertanya. Aturan situs itu sendiri di bawah dapat mengizinkan atau memblokir alat situs itu.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Aktifkan “Izinkan situs menawarkan alat kepada agen” agar agen ini dapat menggunakan alat yang ditawarkan situs.
agents-tools-hint-go = Buka Pengaturan › Agen
agents-notes-heading = Catatan Markup
agents-notes-remove-label = Menghapus catatan yang tidak ditambahkan agen
agents-notes-remove-what = Apakah agen dapat menghapus catatan yang ditambahkan oleh Anda, orang lain, atau agen lain.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Situs dengan aturan sendiri
agents-rules-add = Tambahkan situs
agents-rules-empty-title = Belum ada aturan situs
agents-rules-empty-body = Jawaban Anda atas pertanyaan { -brand-short-name } muncul di sini sebagai aturan.
agents-rules-search = Cari aturan situs
# The name of the choice of which rules the list shows.
agents-rules-filter = Tampilkan
agents-rules-filter-all = Semua aturan
agents-rules-filter-open-allowed = Membuka laman diizinkan
agents-rules-filter-open-denied = Membuka laman ditolak
agents-rules-filter-changes-allowed = Membuat perubahan diizinkan
agents-rules-filter-changes-denied = Membuat perubahan ditolak
agents-rules-filter-files = Dengan aturan berkas, alat pengembang, atau aplikasi
agents-rules-filter-tools = Alat situs diizinkan
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Tidak ada aturan yang cocok dengan “{ $query }”.
agents-rules-none-of-kind = Tidak ada aturan jenis ini.
agents-rules-clear = Bersihkan
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Tampilkan { $count } lainnya
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Baru ditambahkan
# Opens a rule's settings.
agents-rule-change = Ubah aturan
agents-rule-label = Aturan untuk { $site }
agents-rule-remove = Hapus aturan
agents-rule-remove-label = Hapus aturan untuk { $site }
agents-rule-removed = Aturan untuk { $site } dihapus. Kini pengaturan baku yang berlaku di sana.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Aturan untuk { $site } dihapus. Kini aturan untuk { $parent } yang berlaku di sana.
agents-not-saved = { -brand-short-name } tidak dapat menyimpan perubahan itu.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Agen dapat { $can }.
agents-rule-summary-cannot = Agen tidak dapat { $cannot }.
agents-rule-summary-both = Agen dapat { $can }, dan tidak dapat { $cannot }.
agents-rule-can-open = membuka laman situs
agents-rule-cannot-open = membuka laman situs
agents-rule-can-changes = membuat perubahan
agents-rule-cannot-changes = membuat perubahan
agents-rule-can-download = mengunduh berkas
agents-rule-cannot-download = mengunduh berkas
agents-rule-can-upload =
    { $count ->
       *[other] mengunggah dari { $count } folder
    }
agents-rule-cannot-upload = mengunggah berkas
agents-rule-can-devtools = menggunakan alat pengembang
agents-rule-cannot-devtools = menggunakan alat pengembang
agents-rule-can-markup = menggunakan Catatan Markup
agents-rule-cannot-markup = menggunakan Catatan Markup
agents-rule-can-apps =
    { $count ->
       *[other] membuka { $count } aplikasi lain
    }
agents-rule-cannot-apps =
    { $count ->
       *[other] membuka { $count } aplikasi lain
    }
agents-rule-cannot-any-app = membuka aplikasi lain
agents-rule-can-tools = menggunakan alat situs
agents-rule-cannot-tools = menggunakan alat situs
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } mengingat { $count } alat situs ini.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Sama seperti setiap situs ({ $answer ->
        [allow] Izinkan
        [deny] Tolak
       *[ask] Tanyakan
    })
agents-rule-open-what = Apakah agen dapat membuka dan membaca laman situs ini.
agents-rule-open-label = Membuka laman di { $site }
agents-rule-changes-what = Apakah agen dapat mengirim formulir dan membuat perubahan lain di situs ini.
agents-rule-changes-label = Membuat perubahan di { $site }
agents-rule-downloads-name = Unduhan
agents-rule-downloads-what = Apakah agen dapat menyimpan berkas dari situs ini ke perangkat ini.
agents-rule-downloads-label = Unduhan di { $site }
agents-rule-uploads-name = Unggahan
agents-rule-uploads-what = Apakah agen dapat mengirim berkas dari perangkat ini ke situs ini.
agents-rule-uploads-label = Unggahan di { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
       *[other] Izinkan dari { $count } folder
    }
agents-rule-devtools-name = Alat pengembang
agents-rule-devtools-what = Apakah agen dapat membaca pesan konsol dan lalu lintas jaringan laman situs ini, serta menjalankan skrip di laman itu.
agents-rule-devtools-label = Alat pengembang di { $site }
agents-rule-markup-name = Catatan Markup
agents-rule-markup-what = Apakah agen dapat membaca catatan di laman situs ini, menambahkan catatan dan balasan, menandai tugas selesai, dan menghapus catatan milik agen sendiri.
agents-rule-markup-label = Catatan Markup di { $site }
agents-rule-apps-name = Aplikasi
agents-rule-apps-what = Apakah agen dapat membuka tautan dari situs ini di aplikasi lain, seperti Zoom.
agents-rule-apps-label = Aplikasi di { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
       *[other] { $count } aplikasi
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Tautan { $scheme } dari { $site }
agents-rule-tools-name = Alat situs
agents-rule-tools-what = Apakah agen dapat menggunakan alat yang ditawarkan situs ini kepada agen.
agents-rule-tools-label = Alat situs di { $site }
agents-rule-tools-allowed = Diizinkan
agents-rule-tools-blocked = Diblokir
agents-rule-tools-cannot-open = Agen tidak dapat membuka { $site }, sehingga { $site } tidak dapat menawarkan alat kepada agen.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
       *[other] Alat di { $site } diblokir. { $count } alat yang diingat dilupakan.
    }
agents-rule-tools-forgot =
    { $count ->
       *[other] { $count } alat yang diingat di { $site } dilupakan.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Alat yang diingat
agents-remembered-label = Alat yang diingat di { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Belum ada. { -brand-short-name } mengingat sebuah alat saat Anda memilih Selalu izinkan pada pertanyaannya. Pertanyaan itu muncul selagi pengaturan Alat situs agen ini disetel ke Aktif.
agents-remembered-only-on = { -brand-short-name } menggunakan alat yang diingat hanya selagi pengaturan Alat situs agen ini disetel ke Aktif.
agents-remembered-remove-label = Hapus { $tool } dari { $site }
agents-remembered-forgot = { $tool } di { $site } dilupakan. { -brand-short-name } akan bertanya lain kali.
agents-upload-folders-title = Folder unggahan
agents-upload-folders-label = Folder unggahan di { $site }
agents-upload-folder-remove-label = Hapus { $path } dari { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = dan folder di dalamnya
agents-upload-folder-only = hanya folder ini
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Hanya folder ini
agents-upload-folder-narrow-label = Izinkan hanya berkas yang langsung berada di { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Situs atau alamat
agents-add-name = Tambahkan aturan situs
agents-add-error = Masukkan situs seperti ebay.co.uk, atau tempel sebuah alamat.
agents-add-open-label = Membuka laman di situs baru
agents-add-open-allow = Membuka laman: Izinkan
agents-add-open-deny = Membuka laman: Tolak
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Berlaku untuk
agents-add-scope-site = Seluruh situs
agents-add-empty = Ketik situs, atau tempel alamat dari tab agen.
agents-add-exists = { $name } sudah memiliki aturan.
agents-add-show-rule = Tampilkan aturan itu
agents-add-covers-host = Aturan ini mencakup { $name } dan setiap alamat di bawahnya.
agents-add-covers-suffix = Aturan ini hanya mencakup { $site }. Setiap situs di bawah { $site }, seperti example.{ $site }, memiliki aturannya sendiri.
agents-add-covers-site = Aturan ini mencakup { $site } dan setiap alamat di bawahnya.
agents-add-covers-site-example = Aturan ini mencakup { $site } dan setiap alamat di bawahnya, seperti www.{ $site }.
agents-add-covers-site-unless = Aturan ini mencakup { $site } dan setiap alamat di bawahnya, kecuali alamat yang memiliki aturannya sendiri.
agents-add-covers-site-example-unless = Aturan ini mencakup { $site } dan setiap alamat di bawahnya, seperti www.{ $site }, kecuali alamat yang memiliki aturannya sendiri.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } adalah bagian dari { $site }.
agents-added = { $name } ditambahkan.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Aktif. Tersambung ke { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Aktif. Tersambung ke { $tailnet } sebagai { $login }.
agents-tailnet-connecting = Menyambungkan ke tailnet Anda…
agents-tailnet-failed = Pembantu Tailscale { -brand-short-name } tidak dapat tersambung ke tailnet Anda.
agents-tailnet-sign-in = Masuk ke Tailscale
agents-tailnet-sign-in-key = Masuk dengan Berkas Kunci Autentikasi…
agents-tailnet-sign-in-failed = { -brand-short-name } tidak dapat memperoleh tautan masuk dari Tailscale. Coba lagi.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Pilih berkas kunci autentikasi Tailscale
agents-tailnet-key-failed = { -brand-short-name } tidak dapat masuk dengan kunci autentikasi itu. Coba lagi.
agents-tailnet-turn-on-failed = Akses agen melalui Tailscale tidak dapat diaktifkan. Pastikan perangkat ini mengizinkan pembantu Tailscale { -brand-short-name } berjalan saat Anda masuk ke perangkat, lalu coba lagi.
agents-tailnet-turn-off-failed = { -brand-short-name } tidak dapat menonaktifkan akses agen melalui Tailscale sepenuhnya. Coba lagi.
agents-tailnet-off-title = Nonaktifkan akses agen melalui Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } meninggalkan tailnet Anda serta menghapus info masuk dan setiap pengaturan di Detail Tailscale: siapa yang dapat tersambung, apa yang dapat dilakukan agen di situs, situs-situs di Lanjutan, dan aplikasi yang pernah tersambung.
agents-tailnet-off-ok = Nonaktifkan dan Hapus
agents-tailnet-helper-note = Pembantu Tailscale { -brand-short-name } menjaga akses agen melalui Tailscale tetap aktif setelah Anda keluar dari { -brand-short-name }, dan berjalan lagi saat Anda masuk ke perangkat ini.
agents-tailnet-save-failed = { -brand-short-name } tidak dapat menyimpan perubahan itu. Coba lagi.
agents-tailnet-list-not-sent = { -brand-short-name } sudah menyimpan perubahan itu, tetapi pembantu Tailscale { -brand-short-name } tidak menerima daftar baru tentang siapa yang dapat tersambung. Coba lagi.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agen di tailnet Anda dapat menjangkau { -brand-short-name } di alamat ini:
agents-tailnet-address-label = Alamat tailnet { -brand-short-name }
agents-tailnet-address-copy-label = Salin alamat tailnet { -brand-short-name }
agents-tailnet-copy = Salin
agents-tailnet-apps-setup = Petunjuk penyiapan untuk aplikasi AI
agents-tailnet-app-claude-code-note = Jalankan perintah ini di terminal.
agents-tailnet-app-cursor-note = Tambahkan ini ke berkas mcp.json milik Cursor.
agents-tailnet-app-codex-note = Tambahkan ini ke berkas config.toml milik Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Aplikasi lain
agents-tailnet-app-other-note = Di aplikasi yang hanya menjalankan server MCP lokal, tambahkan server yang menjalankan perintah ini.
agents-tailnet-config-label = Konfigurasi untuk { $app }
agents-tailnet-config-copy-label = Salin Konfigurasi untuk { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Siapa yang dapat tersambung
agents-tailnet-who-people = Perangkat milik orang-orang ini
agents-tailnet-who-devices = Ditambah perangkat-perangkat ini
agents-tailnet-who-select-all = Pilih Semua
agents-tailnet-who-select-none = Tidak Ada
agents-tailnet-who-you = Anda
agents-tailnet-who-you-login = Anda ({ $login })
agents-tailnet-who-tag = Perangkat dengan tag { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Perangkat dengan tag { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Tidak ada
agents-tailnet-picked-none-added = Belum ada yang ditambahkan
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
       *[other] { $count } orang
    }
agents-tailnet-picked-tags =
    { $count ->
       *[other] { $count } tag
    }
agents-tailnet-picked-devices =
    { $count ->
       *[other] { $count } perangkat
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } dan { $second }
agents-tailnet-picked-three = { $first }, { $second }, dan { $third }
agents-tailnet-tag-warning = Perangkat apa pun dengan tag ini dapat tersambung, termasuk perangkat yang ditambahkan nanti.
agents-tailnet-user-warning = Perangkat milik orang ini mendapat akses yang sama dengan perangkat Anda.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Apa yang dapat dilakukan agen di situs
agents-tailnet-access-full = Membaca dan bertindak
agents-tailnet-access-full-description = Agen dapat membuka situs apa pun yang tidak Anda blokir, serta mengeklik, mengetik, dan mengirim formulir.
agents-tailnet-access-read-only = Hanya membaca
agents-tailnet-access-read-only-description = Agen dapat membuka situs apa pun yang tidak Anda blokir dan membaca laman situs itu, tetapi tidak pernah mengeklik, mengetik, atau mengirim formulir.
agents-tailnet-downloads-switch = Agen dapat mengunduh berkas
agents-tailnet-uploads-switch = Agen dapat mengunggah berkas dari folder yang dipilih
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Pilih folder tempat agen dapat mengunggah berkas
agents-tailnet-uploads-folder = Agen dapat mengunggah berkas dari { $folder }.
agents-tailnet-devtools-switch = Agen dapat menggunakan alat pengembang
agents-tailnet-isolated-switch = Agen bekerja di Workspace terisolasi
agents-tailnet-isolated-note = Workspace terisolasi memiliki sesi masuk dan kuki tersendiri, sehingga agen tidak dapat menggunakan milik Anda.
agents-tailnet-combination-warning = Agen bertindak di situs dengan sesi masuk Anda, sehingga laman apa pun yang dibaca agen bisa memperdaya agen untuk melakukan sesuatu di akun Anda saat tidak ada yang mengawasi.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Situs yang dapat digunakan agen
agents-tailnet-sites-use-empty = Agen mengikuti pengaturan di atas di setiap situs. Tambahkan situs untuk memberi situs itu pengaturan tersendiri.
agents-tailnet-sites-local-note = Agar agen dapat menjangkau perangkat di jaringan lokal Anda, tambahkan alamat perangkat itu, seperti 192.168.1.7.
agents-tailnet-sites-blocked-heading = Situs yang tidak dapat dibuka agen
agents-tailnet-sites-blocked-empty = Tidak ada situs yang diblokir.
agents-tailnet-sites-add = Tambahkan Situs…
agents-tailnet-sites-edit = Edit…
agents-tailnet-sites-edit-label = Edit { $site }
agents-tailnet-sites-remove = Hapus
agents-tailnet-sites-remove-label = Hapus { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agen dapat { $allowed }.
agents-tailnet-site-summary-none = { $level }. Tanpa unduhan, unggahan, atau alat pengembang.
agents-tailnet-site-can-download = mengunduh berkas
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = mengunggah berkas dari { $folder }
agents-tailnet-site-can-devtools = menggunakan alat pengembang di situs ini
agents-tailnet-dialog-use-title = Situs yang dapat digunakan agen
agents-tailnet-dialog-blocked-title = Situs yang tidak dapat dibuka agen
agents-tailnet-dialog-site = Situs
agents-tailnet-dialog-site-error = Masukkan situs, seperti example.com, atau alamat, seperti 192.168.1.7.
agents-tailnet-dialog-access = Akses
agents-tailnet-dialog-downloads = Unduhan
agents-tailnet-dialog-uploads = Unggahan
agents-tailnet-dialog-devtools = Alat pengembang
agents-tailnet-dialog-allow = Izinkan
agents-tailnet-dialog-deny = Tolak
agents-tailnet-dialog-add = Tambahkan
agents-tailnet-dialog-save = Simpan
agents-tailnet-dialog-cancel = Batal

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Aplikasi yang pernah tersambung
agents-tailnet-entries-empty = Belum ada aplikasi yang tersambung.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } di { $device }
agents-tailnet-entry-workspaces =
    { $count ->
       *[other] { $count } Workspace
    }
agents-tailnet-entry-stop = Hentikan
agents-tailnet-entry-stop-label = Hentikan { $name }
agents-tailnet-entry-resume = Lanjutkan
agents-tailnet-entry-resume-label = Lanjutkan { $name }
agents-tailnet-entry-delete = Hapus Workspace
agents-tailnet-entry-delete-label = Hapus Workspace milik { $name }
agents-tailnet-delete-title =
    { $count ->
        [1] Hapus Workspace milik { $name }?
       *[other] Hapus { $count } Workspace milik { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
       *[other] { -brand-short-name } juga menghapus setiap tab di dalamnya.
    }
agents-tailnet-delete-ok = Hapus

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Sambungkan aplikasi AI
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Petunjuk penyiapan untuk aplikasi AI
# Connect is the button beside each app in the list.
agents-clients-note = Sambungkan menambahkan { -brand-short-name } ke pengaturan sebuah aplikasi, sehingga aplikasi itu dapat menggunakan { -brand-short-name } selagi akses agen aktif.
agents-clients-other-heading = Aplikasi lain
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Di aplikasi lain yang menjalankan server MCP lokal, tambahkan server bernama sval yang menjalankan berkas ini, atau tempel JSON ini ke konfigurasi aplikasi itu.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Jalur sval-mcp
agents-clients-copy-path = Salin
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Konfigurasi MCP untuk { -brand-short-name }
agents-clients-copy-json = Salin JSON
agents-paired-heading = Agen tersanding
agents-paired-off = Akses agen nonaktif. Aktifkan akses agen untuk melihat dan mengubah agen tersanding Anda. { -brand-short-name } tetap menyimpan penyandingan dan izin agen.
agents-paired-loading = Memuat agen…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Detail Tailscale
