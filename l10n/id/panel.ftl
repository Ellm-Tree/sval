# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Tab baru
panel-new-group-button = Grup baru
panel-favorites-button = Favorit
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Kelola Favorit…
panel-feedback-button = Kirim Umpan Balik
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Ubah ukuran panel
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = Tab di { $name }
panel-tree-label-no-workspace = Tab

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Workspace Tanpa Judul
panel-untitled-group = Grup tanpa nama
# The name of a tab that shows a blank page.
panel-new-tab-name = Tab baru

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Belum ada Workspace
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Terisolasi
panel-switcher-label = Workspace saat ini: { $name }
panel-switcher-label-agent = Workspace saat ini: { $name }, dikendalikan oleh { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Terisolasi: situs di sini tidak dapat melihat sesi masuk dari Workspace lain
# A Workspace an AI app's agent works in.
panel-workspace-agent = Workspace agen
panel-workspace-elsewhere = Jendela lain sedang menampilkan Workspace ini
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
       *[other] { $count } tab
    }
panel-workspaces-agents-caption = Workspace Agen
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Workspace Perangkat
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = baru saja
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Workspace Baru…
panel-workspace-open-in-new-window = Buka di Jendela Baru
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } atau { $click }
panel-workspace-stop-agent = Hentikan Agen
panel-workspace-resume-agent = Lanjutkan Agen
panel-workspace-permissions = Izin…
panel-workspace-agent-permissions = Izin { $agent }…
panel-workspace-edit = Edit…
panel-workspace-isolate = Isolasi Workspace…
panel-workspace-share = Berhenti Mengisolasi Workspace…
panel-workspace-delete = Hapus Workspace…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace
# The heading over the strip.
panel-strip-heading = Workspace
panel-strip-new-workspace = Workspace Baru…
panel-strip-show = Tampilkan deretan
panel-strip-hide = Sembunyikan deretan
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
       *[other] { $app }, { $count } Workspace
    }
panel-strip-names-all = Tampilkan Nama Setiap Workspace
panel-strip-names-none = Sembunyikan Nama Workspace
# A submenu that holds the two entries below.
panel-strip-names-show = Tampilkan Nama Workspace
panel-strip-names-show-all = Di Setiap Workspace
panel-strip-names-show-current = Di Workspace Saat Ini

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Segarkan
panel-row-show-hidden = Tampilkan Item Tersembunyi
panel-row-open-feed-site = Buka Situs Web
panel-row-back-to-item = Ke Laman Asli
panel-row-open-in-new-tab = Buka di Tab Baru
panel-row-mark-unread = Tandai Belum Dibaca
panel-row-add-tab = Tab Baru
panel-row-add-group = Grup Baru
panel-row-rename = Ganti Nama
# Removes the name the user gave a tab.
panel-row-clear-label = Hapus Nama
panel-row-edit = Edit…
panel-row-duplicate = Gandakan
panel-row-copy-markdown-link = Salin Tautan Markdown
panel-row-copy-clean-address = Salin Alamat Bersih
panel-row-pin = Sematkan
panel-row-pin-here = Sematkan ke Workspace Ini
panel-row-favorite-add = Tambahkan ke Favorit
panel-row-favorite-remove = Hapus dari Favorit
panel-row-move-group-to-favorites = Pindahkan Grup ke Favorit
panel-row-move-before = Pindahkan ke Atas
panel-row-move-after = Pindahkan ke Bawah
# A submenu that lists groups.
panel-row-move-to-group = Pindahkan ke Grup
# In the Move to Group submenu: out of every group.
panel-row-no-group = Tanpa Grup
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Grup Baru…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = di { $name }
panel-row-group-selection = Grup Baru dari Pilihan
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Pindahkan ke Workspace
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Pindahkan ke Peek
panel-row-create-split = Buat Split…
# A submenu that lists splits.
panel-row-add-to-split = Tambahkan ke Split
panel-row-add-tab-to-split = Tambahkan Tab ke Split…
# Takes a split apart into tabs.
panel-row-separate = Pisahkan
panel-row-move-pane-left = Pindahkan Bagian ke Kiri
panel-row-move-pane-right = Pindahkan Bagian ke Kanan
panel-row-rename-split = Ganti Nama Split…
panel-row-unload = Tidurkan
panel-row-keep-loaded = Biarkan Terjaga
panel-row-never-archive = Jangan Pernah Arsipkan
panel-row-isolate-tab = Isolasi Tab…
panel-row-share-tab = Berhenti Mengisolasi Tab…
panel-row-archive-tab = Arsipkan Tab
panel-row-archive-split = Arsipkan Split
panel-row-archive-tabs = Arsipkan Tab
panel-row-close = Tutup
# Closes every page of a split.
panel-row-close-all = Tutup Semua
# Closes both pages of a split of two.
panel-row-close-both = Tutup Keduanya
panel-row-reopen-tab = Buka kembali Tab yang Terakhir Ditutup
panel-row-delete-group = Hapus Grup…
panel-row-delete-workspace = Hapus Workspace…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Gandakan Tab
panel-tab-menu-rename = Ganti Nama Tab…
panel-tab-menu-clear-label = Hapus Nama Tab
panel-tab-menu-pin = Sematkan Tab
panel-tab-menu-move-pin-to-favorites = Pindahkan Sematan ke Favorit
panel-tab-menu-unpin = Lepas Sematan
panel-tab-menu-pin-here = Sematkan Tab ke Workspace Ini
panel-tab-menu-move-before = Pindahkan Tab ke Atas
panel-tab-menu-move-after = Pindahkan Tab ke Bawah
panel-tab-menu-unload = Tidurkan Tab
panel-tab-menu-keep-loaded = Biarkan Tab Terjaga

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Segarkan
panel-row-back-to-item-tooltip = Ke Laman Asli
panel-row-new-tab-tooltip = Tab baru
panel-row-close-tab-tooltip = Tutup tab ({ $shortcut })
panel-row-isolated-tooltip = Terisolasi: situs di tab ini tidak dapat melihat sesi masuk Anda yang lain
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Tidak dapat dibuka di perangkat ini
panel-row-described-not-loaded = belum dimuat
panel-row-described-isolated = terisolasi
panel-row-described-unread = belum dibaca
panel-row-described-you-control = Anda mengendalikan Workspace ini
panel-row-described-agent-controls = dikendalikan oleh { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = grup
panel-row-described-unread-count = { $count } belum dibaca
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
       *[other] { $count } tab
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = hanya menampilkan tab yang dipilih
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Tampilan Split: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Pilih laman
panel-split-pane-choose-tooltip = Bagian baru: pilih laman

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Sudah keluar
panel-feed-offline = Tidak dapat tersambung
panel-feed-service-error = Kesalahan layanan
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = sudah keluar
panel-feed-offline-described = tidak dapat tersambung
panel-feed-service-error-described = kesalahan layanan
panel-feed-sign-in = Masuk
panel-feed-try-again = Coba Lagi
panel-feed-updated = Diperbarui { $ago }.
panel-feed-updated-just-now = Diperbarui kurang dari semenit yang lalu.
panel-feed-site-sign-in = Masuk ke situs web ini untuk membuka itemnya.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Tidak ada kiriman
# Any other feed with no items.
panel-feed-empty = Semua beres

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Grup baru
panel-drop-create-split = Buat Split
panel-drop-join-split = Gabung ke Split
panel-drop-merge-splits = Gabungkan Split
# The split under the pointer is full.
panel-drop-split-full = Maks. { $count } laman
panel-drag-tab-count =
    { $count ->
       *[other] { $count } tab
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Tunda Media
panel-media-play = Mainkan Media
panel-media-mute = Bisukan
panel-media-unmute = Suarakan
panel-media-pause-named = Tunda { $name }
panel-media-play-named = Mainkan { $name }
panel-media-mute-named = Bisukan { $name }
panel-media-unmute-named = Suarakan { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = dan { $count } lainnya
# The card's name.
panel-media-card-label = Sedang Diputar
panel-media-go-to-tab = Ke Tab
panel-media-go-to-tab-named = Ke Tab: { $name }, { $place }
panel-media-in-workspace = Di { $workspace }
# The name of the slider that shows how far the media has played.
panel-media-position-label = Posisi
panel-media-position-value = { $position } dari { $length }
panel-media-picture-in-picture = Tonton dalam Gambar-dalam-Gambar
panel-media-toggle-pause = Tunda
panel-media-toggle-play = Mainkan
panel-media-previous = Trek Sebelumnya
panel-media-next = Trek Berikutnya
panel-media-stop = Hentikan

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Sematan
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Lepaskan untuk menyematkan
panel-pins-untitled = Sematan tanpa judul
# The name a new pin folder starts with.
panel-pins-untitled-folder = Folder sematan tanpa judul
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
       *[other] { $count } sematan lainnya
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Kembali ke { $name }
panel-pins-back-to-saved-page = Kembali ke laman tersimpan
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = terisolasi
panel-pins-described-isolated = { $description }, terisolasi
panel-pins-new-folder = Folder Sematan Baru…
panel-pins-menu-reset = Kembali ke Laman Tersimpan
panel-pins-menu-save-current = Simpan Laman Saat Ini sebagai Sematan Ini
panel-pins-menu-rename = Ganti Nama…
panel-pins-menu-edit-address = Edit Alamat…
panel-pins-menu-duplicate = Gandakan
panel-pins-menu-copy-markdown-link = Salin Tautan Markdown
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Tampilkan Sematan di
panel-pins-show-folder-in = Tampilkan Folder di
panel-pins-show-in-all = Pilih semua
panel-pins-show-in-none = Batalkan semua pilihan
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Pindahkan ke Folder Sematan
panel-pins-menu-unload = Tidurkan
panel-pins-menu-keep-loaded = Biarkan Terjaga
panel-pins-menu-close-page = Tutup Laman (Pertahankan Sematan)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = Pindahkan Isi ke Baris
panel-pins-menu-unpin = Lepas Sematan
panel-pins-menu-move-to-favorites = Pindahkan ke Favorit
panel-pins-menu-delete = Hapus
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Buat Folder Sematan
panel-pins-create-folder-name = Nama
panel-pins-create-folder-confirm = Buat
# The three below are shown with an Undo button.
panel-pins-deleted = Sematan “{ $name }” dihapus
panel-pins-moved-to-favorites = “{ $name }” dipindahkan ke Favorit
panel-pins-unpinned = Sematan “{ $name }” dilepas

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = Tab terkini di { $workspace }
panel-tab-switcher-heading-no-workspace = Tab terkini
panel-tab-switcher-next = Berikutnya
panel-tab-switcher-previous = Sebelumnya
panel-tab-switcher-browse = Telusuri
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Lepas { $key } Beralih
panel-tab-switcher-switch = Beralih
panel-tab-switcher-cancel = Batal
panel-tab-switcher-close-tab = Tutup tab
panel-tab-switcher-close-both = Tutup Keduanya
panel-tab-switcher-close-all = Tutup Semua
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Sematkan

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
       *[other] { $count } tab ditutup
    }
panel-undo-closed-isolated-tab = Tab terisolasi ditutup
panel-undo-closed-typed-page = Laman yang berisi ketikan Anda ditutup
panel-undo-closed-split = Split ditutup
panel-undo-deleted-group = Grup “{ $name }” dihapus
panel-undo-moved-group-to-favorites = Grup “{ $name }” dipindahkan ke Favorit
panel-undo-pinned-group = Grup “{ $name }” disematkan
panel-undo-deleted-workspace = Workspace “{ $name }” dihapus

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Ganti Nama Workspace
panel-rename-title-group = Ganti nama grup
panel-rename-tab-title = Ganti Nama Tab
panel-rename-tab-body = Tab tanpa nama menampilkan judul lamannya.
panel-rename-split-title = Ganti Nama Split
panel-rename-split-body = Split tanpa nama menampilkan judul laman-lamannya.
# The label of a name's text field.
panel-name-field = Nama
panel-rename-confirm = Ganti Nama

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Workspace Baru
panel-new-group-title = Grup baru
panel-new-feed-title = Satellite Feed Baru
panel-edit-title-workspace = Edit Workspace
panel-edit-title-group = Edit grup
panel-edit-title-tab = Edit tab
panel-edit-feed-title = Edit Satellite Feed
panel-container-create = Buat
panel-container-save = Simpan
panel-container-cancel = Batal
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Isolasi Workspace ini
panel-form-isolate-note = Situs di Workspace ini mendapat sesi masuk tersendiri dan tidak dapat melihat sesi masuk Anda dari Workspace lain.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Arsipkan tab yang menganggur
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Tambahkan…
panel-form-name-empty = Nama tidak boleh kosong.
panel-edit-agent-color-locked = Workspace agen mempertahankan warnanya sendiri.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Gunakan Baku ({ $choice })
panel-form-colors-overridden = { $extension } menimpa warna-warna ini. Transparansi tetap berlaku.
panel-form-color-overridden = { $extension } menimpa warna ini.
panel-form-look-not-saved = Tidak dapat menyimpan warna atau emoji.
panel-form-not-saved = Tidak dapat menyimpan perubahan Anda.
panel-delete-workspace-confirm = Hapus Workspace

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Warna
panel-color-default = Baku { -brand-short-name }
panel-color-custom = Warna khusus
panel-color-white = Putih
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, gelap
panel-color-preset-light = { $color }, terang
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Rona dan intensitas
panel-color-wheel-value = rona { $hue }°, intensitas { $intensity }%
# The name of the ring that turns a gradient.
panel-color-angle-label = Sudut gradien
panel-color-gradient = Gradien
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Awal
panel-color-end = Akhir
panel-color-start-label = Warna awal
panel-color-end-label = Warna akhir
panel-color-add-end = Tambahkan warna akhir
panel-color-remove-end = Hapus warna akhir
# A slider that makes the color lighter or darker.
panel-color-shade = Corak
# The Shade slider's value.
panel-color-shade-dark = Gelap { $percent }%
panel-color-shade-light = Terang { $percent }%
panel-color-transparency = Transparansi
# The Transparency slider's value.
panel-color-transparency-value = { $percent }%
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Mulai dari tema Omarchy Anda
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Ubah di Pengaturan

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } belum siap. Folder tidak berubah.
panel-folder-key-not-saved = { -brand-short-name } tidak dapat menyimpan kunci sinkronisasi di perangkat ini. Folder sinkronisasi tidak berubah.
panel-folder-key-found = { -brand-short-name } menemukan kunci sinkronisasi Anda dari pemasangan sebelumnya. Workspace Anda disinkronkan lagi.
panel-folder-not-found = { -brand-short-name } tidak dapat menemukan folder itu. Jika folder berada di sebuah drive, sambungkan drive itu.
panel-folder-not-reached = { -brand-short-name } tidak dapat menjangkau folder itu. { -brand-short-name } menyinkronkan setelah folder dapat dijangkau.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Mulai dari awal dengan kunci sinkronisasi baru?
panel-start-over-body = { -brand-short-name } membuat kunci sinkronisasi baru untuk perangkat ini. Perangkat lain berhenti menyinkronkan sampai Anda menambahkan lagi setiap perangkat lain. Jika perangkat ini masih memiliki kunci sinkronisasi lama, { -brand-short-name } menghapus berkas kunci sinkronisasi lama dari folder sinkronisasi.
panel-start-over-confirm = Mulai dari awal
panel-restore-not-a-key = Teks itu bukan kunci cadangan. Periksa kunci cadangan Anda.
panel-restore-no-folder = Pilih folder sinkronisasi lebih dulu.
panel-restore-unreachable = { -brand-short-name } tidak dapat menjangkau folder sinkronisasi. Coba lagi setelah folder sinkronisasi dapat dijangkau.
panel-restore-mismatch = Kunci cadangan tidak cocok dengan Workspace di folder sinkronisasi.
panel-restore-done = Workspace Anda sudah dipulihkan dan sedang disinkronkan.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Sebuah agen
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = Hapus Workspace “{ $name }”?
panel-delete-workspace-body-tabs =
    { $count ->
       *[other] { $count } tab di dalam Workspace ini juga akan ditutup.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
       *[other] { $count } grup di dalam Workspace ini juga akan ditutup.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = Isolasi Workspace “{ $name }”?
panel-isolate-workspace-body = Situs di Workspace ini tidak akan melihat sesi masuk Anda dari Workspace lain. Setiap tab di Workspace ini dimuat ulang, dan Anda perlu masuk lagi di situs yang Anda gunakan di sini.
panel-isolate-workspace-confirm = Isolasi Workspace
panel-share-workspace-title = Berhenti mengisolasi Workspace “{ $name }”?
panel-share-workspace-body = Tab di Workspace ini akan berbagi sesi masuk dengan Workspace Anda yang lain. Setiap tab di Workspace ini dimuat ulang, dan sesi masuk serta data situs yang hanya disimpan di sini dihapus.
panel-share-workspace-confirm = Berhenti mengisolasi
panel-isolate-tab-title = Isolasi tab ini?
panel-isolate-tab-body = Tab terisolasi menyimpan sesi masuk terpisah dari Workspace.
panel-isolate-tab-confirm = Isolasi
# The name of the three choices below.
panel-isolate-tab-sign-ins = Sesi masuk di { $site }
panel-isolate-tab-sign-ins-move = Pindahkan sesi masuk { $site } ke tab ini
panel-isolate-tab-sign-ins-copy = Salin sesi masuk { $site } ke tab ini
panel-isolate-tab-sign-ins-signed-out = Mulai dalam keadaan keluar dari { $site }
panel-share-tab-title = Berhenti mengisolasi tab ini?
panel-share-tab-body = Tab ini dimuat ulang dengan sesi masuk Workspace Anda, dan { -brand-short-name } menghapus sesi masuk serta data situs milik tab ini sendiri.
panel-share-tab-confirm = Berhenti mengisolasi

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [1] Pindahkan tab ini ke “{ $name }”?
       *[other] Pindahkan { $count } tab ke “{ $name }”?
    }
panel-move-across-confirm =
    { $count ->
        [1] Pindahkan
       *[other] Pindahkan tab
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [1] “{ $name }” adalah Workspace terisolasi, tempat situs tidak dapat melihat sesi masuk dari Workspace Anda yang lain. Tab ini dimuat ulang di “{ $name }”, dan Anda mungkin perlu masuk lagi.
       *[other] “{ $name }” adalah Workspace terisolasi, tempat situs tidak dapat melihat sesi masuk dari Workspace Anda yang lain. Tab-tab ini dimuat ulang di “{ $name }”, dan Anda mungkin perlu masuk lagi.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [1] Tab ini meninggalkan Workspace terisolasi dan dimuat ulang di “{ $name }” dengan sesi masuk Anda, dan Anda mungkin perlu masuk lagi.
       *[other] { $count } tab ini meninggalkan Workspace terisolasi dan dimuat ulang di “{ $name }” dengan sesi masuk Anda, dan Anda mungkin perlu masuk lagi.
    }
panel-move-across-body-separate =
    { $count ->
        [1] Tab ini dimuat ulang di “{ $name }”, yang memiliki sesi masuk terpisah. Anda mungkin perlu masuk lagi.
       *[other] { $count } tab ini dimuat ulang di “{ $name }”, yang memiliki sesi masuk terpisah. Anda mungkin perlu masuk lagi.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [1] Serahkan tab ini kepada { $agent }?
       *[other] Serahkan { $count } tab kepada { $agent }?
    }
panel-hand-over-body =
    { $count ->
        [1] { $agent } dapat membaca tab ini dan bertindak di dalamnya.
       *[other] { $agent } dapat membaca tab-tab ini dan bertindak di dalamnya.
    }
panel-hand-over-warning-kept =
    { $count ->
        [1] Tab ini mempertahankan sesi masuk Anda, sehingga { $agent } dapat menggunakan sesi masuk itu.
       *[other] Tab-tab ini mempertahankan sesi masuk Anda, sehingga { $agent } dapat menggunakan sesi masuk itu.
    }
panel-hand-over-warning-separate =
    { $count ->
        [1] Tab ini dimuat ulang di Workspace dengan sesi masuk terpisah, sehingga { $agent } tidak dapat menggunakan sesi masuk Anda.
       *[other] Tab-tab ini dimuat ulang di Workspace dengan sesi masuk terpisah, sehingga { $agent } tidak dapat menggunakan sesi masuk Anda.
    }
panel-hand-over-warning-shared =
    { $count ->
        [1] Tab ini dimuat ulang dengan sesi masuk Anda, sehingga { $agent } dapat menggunakan sesi masuk itu.
       *[other] Tab-tab ini dimuat ulang dengan sesi masuk Anda, sehingga { $agent } dapat menggunakan sesi masuk itu.
    }
panel-hand-over-confirm = Serahkan
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [1] Sertakan laman yang Anda kunjungi sebelumnya di tab ini
       *[other] Sertakan laman yang Anda kunjungi sebelumnya di tab-tab ini
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [1] Izinkan { $agent } membaca dan menambahkan Catatan Markup di situs laman ini
       *[other] Izinkan { $agent } membaca dan menambahkan Catatan Markup di situs laman-laman ini
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = Hapus “{ $name }”?
panel-delete-group-body-tabs =
    { $count ->
        [1] Pertahankan atau tutup tab di dalamnya.
       *[other] Pertahankan atau tutup { $count } tab di dalamnya.
    }
panel-delete-group-keep-tabs =
    { $count ->
       *[other] Pertahankan tab
    }
panel-delete-group-close-tabs =
    { $count ->
       *[other] Tutup tab
    }
panel-delete-group-body-groups =
    { $count ->
        [1] Pertahankan atau hapus grup di dalamnya.
       *[other] Pertahankan atau hapus { $count } grup di dalamnya.
    }
panel-delete-group-keep-groups =
    { $count ->
       *[other] Pertahankan grup
    }
panel-delete-group-delete-groups =
    { $count ->
       *[other] Hapus grup
    }
panel-delete-group-body-both =
    { $tabs ->
       *[other]
            { $groups ->
               *[other] Pertahankan atau hapus { $tabs } tab dan { $groups } grup di dalamnya.
            }
    }
panel-delete-group-keep-all = Pertahankan semua
panel-delete-group-delete-all = Hapus semua

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Perangkat ini sedang menyinkronkan dengan perangkat Anda yang lain.
panel-pairing-failed =
    { $verb ->
        [Setup] Penyiapan gagal: { $reason }
        [Restore] Pemulihan gagal: { $reason }
       *[Join] Gagal bergabung: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } tidak dapat menjangkau folder sinkronisasi Anda.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } memerlukan akses Rantai Kunci.
        [win] { -brand-short-name } memerlukan akses Pengelola Kredensial Windows.
       *[other] { -brand-short-name } memerlukan keyring Anda.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } tidak dapat membuka kunci sinkronisasi yang tersimpan di perangkat ini.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = pilih folder sinkronisasi lebih dulu.
panel-pairing-reason-own-unreadable = { -brand-short-name } tidak dapat membaca Workspace di perangkat ini.
panel-pairing-try-again = Coba Lagi
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Izinkan Akses
panel-pairing-send-report = Kirim Laporan…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Berkas di folder sinkronisasi Anda terlalu besar untuk disinkronkan.
panel-synced-never = Belum disinkronkan
panel-synced-now = Disinkronkan baru saja
panel-synced-minutes =
    { $count ->
       *[other] Disinkronkan { $count } menit yang lalu
    }
panel-synced-hours =
    { $count ->
       *[other] Disinkronkan { $count } jam yang lalu
    }
panel-synced-days =
    { $count ->
       *[other] Disinkronkan { $count } hari yang lalu
    }
panel-last-synced-now = Terakhir disinkronkan baru saja
panel-last-synced-minutes =
    { $count ->
       *[other] Terakhir disinkronkan { $count } menit yang lalu
    }
panel-last-synced-hours =
    { $count ->
       *[other] Terakhir disinkronkan { $count } jam yang lalu
    }
panel-last-synced-days =
    { $count ->
       *[other] Terakhir disinkronkan { $count } hari yang lalu
    }
panel-sync-syncing = Menyinkronkan…
panel-sync-private-window = Tab di jendela pribadi tidak disimpan atau disinkronkan.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Tab di jendela otomatis tidak disimpan atau disinkronkan.
# The footer has room for a few words.
panel-sync-footer-stopped = Sinkronisasi berhenti
panel-sync-footer-unreachable = Folder sinkronisasi tidak terjangkau
panel-sync-footer-check-devices = Periksa perangkat Anda
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Tutup
panel-sync-off-title = Sinkronisasi nonaktif
panel-sync-stopped-title = Sinkronisasi berhenti
panel-sync-joining-title = Menunggu kunci sinkronisasi
panel-sync-folder-missing-title = { $name } tidak ditemukan
panel-sync-folder-missing-title-unnamed = Folder sinkronisasi tidak ditemukan
panel-sync-folder-gone-title = Berkas { -brand-short-name } hilang dari { $name }
panel-sync-folder-gone-title-unnamed = Berkas { -brand-short-name } hilang dari folder sinkronisasi
panel-sync-folder-denied-title = Folder sinkronisasi tidak dapat diakses
panel-sync-folder-sign-in-title = Tidak dapat masuk ke folder sinkronisasi
panel-sync-unpaired-title = Perangkat lain sedang menggunakan { $name }
panel-sync-unpaired-title-unnamed = Perangkat lain sedang menggunakan folder sinkronisasi
panel-sync-newer-title = Tidak dapat menyinkronkan dengan perangkat lain
panel-sync-newer-own-title = Tidak dapat menyinkronkan perangkat ini
panel-sync-clock-ahead-title = Jam di { $device } terlalu cepat
panel-sync-clocks-title = Periksa jam di perangkat Anda
panel-sync-key-unreadable-title = Sinkronisasi memerlukan akses
panel-sync-offline-title = { $name } tidak terjangkau
panel-sync-offline-title-unnamed = Folder sinkronisasi tidak terjangkau
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = Pembantu sinkronisasi { -brand-short-name } tidak merespons

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Anda tidak dapat mengubah pengaturan sinkronisasi selagi semua jendela yang terbuka adalah jendela pribadi
panel-sync-not-ready-title = Pengaturan sinkronisasi muncul setelah { -brand-short-name } membuka sebuah jendela
# Shown while a sync folder the user chose is set up.
panel-sync-working = Menyiapkan sinkronisasi dengan { $name }…
panel-sync-no-folder-detail = Workspace Anda hanya ada di perangkat ini. Untuk menyinkronkan, pilih folder yang dapat dijangkau setiap perangkat.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Workspace Anda tetap ada di perangkat ini. { -brand-short-name } menyinkronkan lagi setelah { $name } dapat dijangkau.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Workspace Anda tetap ada di perangkat ini. { -brand-short-name } menyinkronkan setelah { $name } dapat dijangkau.
panel-sync-helper-detail = Workspace Anda tetap ada di perangkat ini selagi { -brand-short-name } terus mencoba.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = Sambungkan drive yang berisi { $name }, atau pilih Ubah… untuk memilih { $name } di tempat barunya.
panel-sync-folder-gone-detail = Jika Anda memindahkan { $name }, pilih folder itu di tempat barunya. Jika tidak, siapkan lagi { $name }.
panel-sync-folder-denied-page-title = { -brand-short-name } tidak dapat membuka { $name }
panel-sync-folder-denied-detail = { -brand-short-name } memerlukan izin untuk membaca dan menulis { $name }.
panel-sync-sign-in-cloud-title = Masuk lagi ke { $service }
panel-sync-sign-in-cloud-detail = { $service } berhenti menerima info masuk dari { -brand-short-name }. Perangkat ini tidak dapat menyinkronkan sampai Anda masuk lagi ke { $service }.
panel-sync-sign-in-server-title = Server { $server } tidak menerima info masuk
panel-sync-sign-in-server-detail = Periksa nama pengguna dan sandi untuk server { $server }.
panel-sync-too-large-detail = Berkas di { $name } terlalu besar untuk disinkronkan. Pilih folder lain.
panel-sync-key-gone-title = Sinkronisasi nonaktif di perangkat ini
panel-sync-key-gone-detail = Perangkat ini tidak memiliki kunci sinkronisasi untuk Workspace di { $name }. Workspace Anda aman di perangkat ini.
panel-sync-key-sealed-title = { -brand-short-name } tidak dapat membuka kunci sinkronisasi yang tersimpan di perangkat ini
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] Item Rantai Kunci yang membuka apa yang disimpan { -brand-short-name } di perangkat ini hilang atau milik salinan { -brand-short-name } yang lain, sehingga sinkronisasi nonaktif di perangkat ini.
        [win] Item Pengelola Kredensial Windows yang membuka apa yang disimpan { -brand-short-name } di perangkat ini hilang atau milik salinan { -brand-short-name } yang lain, sehingga sinkronisasi nonaktif di perangkat ini.
       *[other] Item keyring yang membuka apa yang disimpan { -brand-short-name } di perangkat ini hilang atau milik salinan { -brand-short-name } yang lain, sehingga sinkronisasi nonaktif di perangkat ini.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Sinkronisasi memerlukan akses Rantai Kunci
        [win] Sinkronisasi memerlukan akses Pengelola Kredensial
       *[other] Sinkronisasi memerlukan keyring
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] Pilih Selalu Izinkan saat macOS bertanya.
        [win] Coba lagi, atau mulai ulang perangkat ini.
       *[other] Buka kunci keyring saat diminta.
    }
panel-sync-joining-detail = Perangkat ini memerlukan kunci sinkronisasi untuk { $name }.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Perangkat lain itu memiliki kunci sinkronisasi yang berbeda. Di perangkat lain itu, buka Pengaturan › Sinkronisasi dan perangkat › Tambahkan perangkat. Lalu masukkan kodenya di perangkat ini.
panel-sync-newer-device-detail = { $device } menjalankan versi { -brand-short-name } yang lebih baru, sehingga perangkat ini tidak dapat menyinkronkan dengan { $device }. Perbarui { -brand-short-name } di perangkat ini.
panel-sync-newer-devices-detail = { $devices } menjalankan versi { -brand-short-name } yang lebih baru, sehingga perangkat ini tidak dapat menyinkronkan dengan versi yang lebih baru itu. Perbarui { -brand-short-name } di perangkat ini.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Perangkat lain menjalankan versi { -brand-short-name } yang lebih baru, sehingga perangkat ini tidak dapat menyinkronkan dengan versi yang lebih baru itu. Perbarui { -brand-short-name } di perangkat ini.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = { -brand-short-name } versi lebih baru menyimpan Workspace di perangkat ini. Perbarui { -brand-short-name } di perangkat ini agar tetap dapat menyinkronkan.
panel-sync-clock-ahead-detail = Di { $device }, setel waktu yang benar.
panel-sync-clocks-detail = Di setiap perangkat Anda, pastikan jam menunjukkan waktu yang benar.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Tampilkan detail
panel-sync-now = Sinkronkan sekarang
panel-sync-try-again = Coba lagi
panel-sync-enter-code = Masukkan kode…
panel-sync-restore = Pulihkan dari cadangan…
panel-sync-choose-folder = Pilih folder…
panel-sync-choose-another = Pilih folder lain…
panel-sync-set-up-again = Siapkan folder lagi
panel-sync-sign-in-cloud-action = Masuk ke { $service }…
panel-sync-edit-connection = Edit sambungan…
panel-sync-start-over = Mulai dari awal dengan kunci sinkronisasi baru…
panel-sync-dismiss = Tutup
panel-sync-check-updates = Periksa pembaruan…
panel-sync-stop-label = Hentikan sinkronisasi
panel-sync-stop-title = Hentikan sinkronisasi dengan { $name }?
panel-sync-stop-body = Workspace Anda tetap ada di perangkat ini. Perangkat ini berhenti menyinkronkan sampai Anda memilih folder sinkronisasi lagi.
panel-sync-stop-body-server = Workspace Anda tetap ada di perangkat ini. Perangkat ini berhenti menyinkronkan sampai Anda memilih folder sinkronisasi lagi. { -brand-short-name } juga melupakan info masuk untuk server { $server }.
panel-sync-stop-body-cloud = Workspace Anda tetap ada di perangkat ini. Perangkat ini berhenti menyinkronkan sampai Anda memilih folder sinkronisasi lagi. { -brand-short-name } juga melupakan info masuk { $service }.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Disk Anda penuh.
panel-local-cause-denied = { -brand-short-name } tidak memiliki izin untuk menyimpan ke profilnya.
panel-local-cause-disk = Ada masalah dengan disk Anda.
