# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Jendela Peek Baru
menubar-launcher = Launcher…
menubar-restore-backup = Pulihkan Workspace dari Cadangan…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Masuk ke Zero-G
menubar-exit-zero-g = Keluar dari Zero-G
menubar-card = Kartu { -brand-short-name } Anda
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace
menubar-workspaces-accesskey = W
menubar-new-workspace = Workspace Baru…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Sembunyikan Panel Workspace
menubar-show-panel = Tampilkan Panel Workspace
menubar-previous-workspace = Workspace Sebelumnya
menubar-next-workspace = Workspace Berikutnya
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favorit
menubar-favorites-accesskey = F
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Tambahkan ke Favorit
menubar-remove-from-favorites = Hapus dari Favorit
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Arsip
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Tab
menubar-tab-accesskey = b
menubar-reopen-last-closed-tab = Buka kembali Tab yang Terakhir Ditutup
menubar-copy-address = Salin Alamat
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Salin Alamat Bersih
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Buat Markup
menubar-exit-markup = Keluar dari Markup
menubar-take-screenshot = Buat Tangkapan Layar
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Ekstensi
menubar-extensions-accesskey = E
menubar-battery-saver = Penghemat Baterai
# In the Help menu, with the letter that chooses the item.
menubar-documentation = Dokumentasi { -brand-short-name }
menubar-documentation-accesskey = D
menubar-send-feedback = Kirim Umpan Balik…
menubar-reddit = { -brand-short-name } di Reddit
menubar-bluesky = { -brand-short-name } di Bluesky
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Menu lainnya

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Bilah alat
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Ekstensi yang disematkan
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace
toolbar-workspaces-tooltip = Tampilkan atau sembunyikan Workspace
# The mark a private window shows.
toolbar-private-badge = Pribadi
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Perangkat
toolbar-media = Video dan audio
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Pengaturan situs
toolbar-translate = Terjemahkan
toolbar-reader-view = Tampilan Baca
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Masuk ke Tampilan Baca
toolbar-reader-view-close = Tutup Tampilan Baca
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favorit
toolbar-favorite-add = Tambahkan ke Favorit
toolbar-favorite-remove = Hapus dari Favorit
toolbar-split-view = Tampilan Split
toolbar-battery-saver = Penghemat Baterai
toolbar-history = Riwayat
toolbar-downloads = Unduhan
toolbar-notices = Pemberitahuan
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Alat lainnya

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Jendela
toolbar-set-navigation = Navigasi
toolbar-set-private-window = Jendela pribadi
toolbar-set-privacy = Privasi dan Keamanan
toolbar-set-address = Alamat
toolbar-set-site-controls = Kontrol situs
toolbar-set-page = Laman
toolbar-set-more-tools = Alat lainnya
toolbar-set-battery-saver = Penghemat Baterai
toolbar-set-extensions = Ekstensi
toolbar-set-split-view = Tampilan Split
toolbar-set-records = Unduhan dan riwayat

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (hanya di situs web)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: aktif. Klik untuk menonaktifkan JavaScript untuk situs ini dan memuat ulang.
       *[off] JavaScript: nonaktif. Klik untuk mengaktifkan JavaScript untuk situs ini dan memuat ulang.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: aktif. Klik untuk menonaktifkan JavaScript untuk { $host } dan memuat ulang.
       *[off] JavaScript: nonaktif. Klik untuk mengaktifkan JavaScript untuk { $host } dan memuat ulang.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: aktif untuk situs ini menurut aturan Anda. Klik untuk menonaktifkan JavaScript dan memuat ulang.
       *[off] JavaScript: nonaktif untuk situs ini menurut aturan Anda. Klik untuk mengaktifkan JavaScript dan memuat ulang.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: aktif untuk { $host } menurut aturan Anda. Klik untuk menonaktifkan JavaScript dan memuat ulang.
       *[off] JavaScript: nonaktif untuk { $host } menurut aturan Anda. Klik untuk mengaktifkan JavaScript dan memuat ulang.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: aktif (tidak dapat diubah di jendela pribadi)
       *[off] JavaScript: nonaktif (tidak dapat diubah di jendela pribadi)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: aktif untuk situs ini menurut aturan Anda (tidak dapat diubah di jendela pribadi)
       *[off] JavaScript: nonaktif untuk situs ini menurut aturan Anda (tidak dapat diubah di jendela pribadi)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: aktif untuk { $host } menurut aturan Anda (tidak dapat diubah di jendela pribadi)
       *[off] JavaScript: nonaktif untuk { $host } menurut aturan Anda (tidak dapat diubah di jendela pribadi)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Tampilkan Panel Workspace
toolbar-show-panel-named = Tampilkan Panel Workspace, { $name }
toolbar-devices-in-use = { $devices } sedang digunakan. Klik untuk menampilkan panel Workspace.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Layar
        [xr] Headset VR
       *[serial] Perangkat serial
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] kamera
        [microphone] mikrofon
        [screen] layar
        [xr] headset VR
       *[serial] perangkat serial
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Panel Workspace
shortcuts-group-favorites = Favorit
shortcuts-group-pins = Sematan
shortcuts-group-links = Tautan

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Tampilkan atau sembunyikan panel Workspace
shortcuts-previous-workspace = Workspace Sebelumnya
shortcuts-next-workspace = Workspace Berikutnya
shortcuts-new-workspace = Workspace Baru
shortcuts-move-between-areas = Berpindah antara bilah alamat, panel Workspace, dan laman
shortcuts-next-row = Baris berikutnya
shortcuts-previous-row = Baris sebelumnya
shortcuts-first-row = Baris pertama
shortcuts-last-row = Baris terakhir
shortcuts-extend-down = Perluas pilihan ke bawah
shortcuts-extend-up = Perluas pilihan ke atas
shortcuts-toggle-selected = Pilih atau batalkan pilihan baris
shortcuts-clear-selection = Kosongkan pilihan
shortcuts-go-to-row-by-name = Ke baris berdasarkan namanya
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Ketik huruf-huruf pertama namanya
shortcuts-open-group = Buka grup
shortcuts-close-group = Tutup grup, atau ke grup baris itu
shortcuts-activate-row = Tampilkan tab, atau buka atau tutup grup
shortcuts-rename = Ganti nama
shortcuts-close-row = Tutup tab, atau hapus grup
shortcuts-move-up = Pindahkan ke atas
shortcuts-move-down = Pindahkan ke bawah
shortcuts-move-into-group = Pindahkan ke dalam grup di atasnya
shortcuts-move-out-of-group = Pindahkan ke luar grupnya
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Bagian berikutnya dalam Split
shortcuts-previous-pane = Bagian sebelumnya dalam Split
shortcuts-move-pane-left = Pindahkan bagian ke kiri dalam Split
shortcuts-move-pane-right = Pindahkan bagian ke kanan dalam Split
shortcuts-row-menu = Buka menu baris
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Lebarkan atau sempitkan panel Workspace, di tepinya

## Favorites' shortcuts

shortcuts-favorite-menu = Buka menu sebuah favorit, di menu Favorit
shortcuts-move-between-favorites = Berpindah antarfavorit di beranda
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Tombol panah
shortcuts-move-favorite-left = Pindahkan favorit ke kiri di beranda
shortcuts-move-favorite-right = Pindahkan favorit ke kanan di beranda
shortcuts-add-favorite = Tambahkan laman ke Favorit
shortcuts-manage-favorites = Kelola Favorit

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = Ke sematan { $number }
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Buka tautan di Quick Peek
shortcuts-toggle-history = Tampilkan atau sembunyikan riwayat
shortcuts-show-history = Tampilkan riwayat
shortcuts-full-screen = Layar penuh
shortcuts-reader-view = Tampilan Baca
shortcuts-search-web = Cari di web
shortcuts-split-tab = Buat Split dari tab, atau tambahkan bagian ke Split-nya
shortcuts-separate-split = Pisahkan Split
shortcuts-toggle-markup = Buat atau keluar dari Markup
shortcuts-copy-clean-address = Salin alamat laman tanpa parameter pelacakan
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } atau { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Urungkan
favorites-menu-redo = Ulangi
favorites-menu-open = Buka
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Buka di
favorites-menu-open-window = Buka di Jendela Baru
favorites-menu-open-private = Buka di Jendela Pribadi
# Opens every favorite in a folder.
favorites-menu-open-all = Buka Semua
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Sematkan
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Pindahkan ke Favorit
favorites-menu-pin-here = Sematkan ke Workspace Ini
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Tampilkan di
favorites-menu-rename = Ganti Nama
favorites-menu-edit-address = Edit Alamat
favorites-menu-delete = Hapus
favorites-menu-cut = Potong
favorites-menu-copy = Salin
favorites-menu-paste = Tempel
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Pindahkan ke
favorites-menu-move-up = Pindahkan ke Atas
favorites-menu-move-down = Pindahkan ke Bawah
favorites-menu-move-left = Pindahkan ke Kiri
favorites-menu-move-right = Pindahkan ke Kanan
favorites-menu-sort-by-name = Urut berdasarkan Nama
favorites-menu-new-folder = Folder Baru
favorites-menu-new-separator = Pemisah Baru
favorites-menu-export = Ekspor…
favorites-menu-manage = Kelola Favorit…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Ganti Nama…
favorites-menu-edit-address-dialog = Edit Alamat…
favorites-menu-new-folder-dialog = Folder Baru…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Hanya di perangkat ini
# The folder that holds every favorite.
favorites-menu-root-folder = Favorit
favorites-menu-untitled-folder = Folder tanpa judul
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = di { $folder }

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
       *[other] Buka { $count } tab?
    }
favorites-menu-open-tabs-body = Membuka sebanyak ini sekaligus dapat memperlambat { -brand-short-name }.
favorites-menu-open-tabs-warn = Peringatkan saya saat membuka banyak tab dapat memperlambat { -brand-short-name }
favorites-menu-open-tabs-confirm = Buka tab

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Ganti nama favorit
favorites-menu-rename-folder-title = Ganti nama folder
favorites-menu-rename-pin-title = Ganti Nama Sematan
favorites-menu-rename-pin-folder-title = Ganti Nama Folder Sematan
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Nama
favorites-menu-rename-confirm = Ganti Nama
favorites-menu-edit-address-title = Edit alamat
# The label of the field for a favorite's address.
favorites-menu-address-field = Alamat
favorites-menu-address-invalid = Itu bukan alamat yang dapat dibuka { -brand-short-name }.
favorites-menu-edit-address-confirm = Simpan
favorites-menu-delete-folder-title = Hapus folder “{ $name }”?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
       *[other] Folder ini berisi { $count } favorit. Urungkan di menu ini mengembalikan favorit itu.
    }
favorites-menu-delete-folder-confirm = Hapus folder
favorites-menu-new-folder-title = Folder baru
favorites-menu-new-pin-folder-title = Buat Folder Sematan
favorites-menu-new-folder-confirm = Buat

## Manage Favorites

favorites-menu-editor-empty = Anda belum menambahkan Favorit apa pun.
favorites-menu-editor-no-matches = Tidak ada Favorit yang cocok dengan pencarian Anda.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Folder Baru
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Buka
favorites-menu-editor-key-rename = Ganti Nama
favorites-menu-editor-key-delete = Hapus
favorites-menu-editor-key-move = Pindahkan
favorites-menu-editor-key-undo = Urungkan
favorites-menu-editor-key-close = Tutup
# The dialog's title.
favorites-menu-editor-title = Kelola Favorit
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Cari Favorit
    .aria-label = Cari Favorit
# The button that makes a folder.
favorites-menu-editor-new-folder = Folder Baru
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Nama
favorites-menu-editor-column-address = Alamat
favorites-menu-editor-column-folder = Folder
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favorit
favorites-menu-editor-done = Selesai

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
       *[other] { $favorites } Favorit dihapus
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
       *[other] { $folders } folder dihapus
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
       *[other] { $separators } pemisah dihapus
    }
favorites-menu-editor-deleted-favorite-folder =
    { $favorites ->
       *[other] { $favorites } Favorit
    } dan { $folders ->
       *[other] { $folders } folder
    } dihapus
favorites-menu-editor-deleted-favorite-separator =
    { $favorites ->
       *[other] { $favorites } Favorit
    } dan { $separators ->
       *[other] { $separators } pemisah
    } dihapus
favorites-menu-editor-deleted-folder-separator =
    { $folders ->
       *[other] { $folders } folder
    } dan { $separators ->
       *[other] { $separators } pemisah
    } dihapus
favorites-menu-editor-deleted-favorite-folder-separator =
    { $favorites ->
       *[other] { $favorites } Favorit
    }, { $folders ->
       *[other] { $folders } folder
    }, dan { $separators ->
       *[other] { $separators } pemisah
    } dihapus

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Aktif di
extensions-menu-enabled-on-site = Aktif di { $site }
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Sematkan ke bilah alat
extensions-menu-unpin = Lepas sematan dari bilah alat
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Sematkan ke Bilah Alat
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Sematkan ke Bilah Alat di
extensions-menu-select-all = Pilih semua
extensions-menu-deselect-all = Batalkan semua pilihan
extensions-menu-view-in-sidebar = Lihat di Bilah Samping
extensions-menu-manage = Kelola Ekstensi
extensions-menu-disable = Nonaktifkan Ekstensi…
extensions-menu-remove = Hapus Ekstensi
extensions-menu-disable-title = Nonaktifkan { $name }?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } akan hilang dari menu ekstensi dan tidak berfungsi di situs mana pun. Anda dapat mengaktifkan kembali { $name } di Pengaturan › Ekstensi.
extensions-menu-disable-confirm = Nonaktifkan

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = Tidak dapat melihat atau mengubah apa pun di { $site }
extensions-menu-can-one = Dapat { $first }
extensions-menu-can-two = Dapat { $first } dan { $second }
extensions-menu-can-three = Dapat { $first }, { $second }, dan { $third }
extensions-menu-can-four = Dapat { $first }, { $second }, { $third }, dan { $fourth }
extensions-menu-can-pages = membaca dan mengubah laman di { $site }
extensions-menu-can-requests = melihat setiap sambungan yang dibuat laman di { $site }
extensions-menu-can-block = melihat dan memblokir setiap sambungan yang dibuat laman di { $site }
extensions-menu-can-cookies = membaca dan mengubah kuki dari { $site }
extensions-menu-can-navigation = melihat laman mana di { $site } yang Anda buka

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Buka Tautan di Quick Peek
# A Peek is a small window of its own.
page-menu-open-link-peek = Buka Tautan di Peek
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Buka Tautan di Workspace
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Buka Tautan di Tab Terisolasi
page-menu-add-link-favorite = Tambahkan Tautan ke Favorit
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Buat Markup
page-menu-exit-markup = Keluar dari Markup

## The Reload button's menu

page-menu-reload = Muat ulang
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Muat ulang paksa
page-menu-clear-cache-reload = Bersihkan tembolok situs dan muat ulang

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Peek Pribadi
peek-tag-tooltip = Peek ini tidak berada di Workspace.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Peek ini tidak berada di Workspace, dan { -brand-short-name } memindahkan Peek ini ke Riwayat › Tab Terarsip jika Anda tidak menggunakannya selama { $time }.
peek-tag-private-tooltip = Peek Pribadi ini tertutup saat Anda menutup jendela pribadi tempat Anda membukanya.
peek-tag-private-tooltip-idle = Peek Pribadi ini tertutup saat Anda menutup jendela pribadi tempat Anda membukanya, atau jika Anda tidak menggunakannya selama { $time }.
peek-idle-weeks =
    { $count ->
       *[other] { $count } minggu
    }
peek-idle-days =
    { $count ->
       *[other] { $count } hari
    }
peek-idle-hours =
    { $count ->
       *[other] { $count } jam
    }
peek-idle-minutes =
    { $count ->
       *[other] { $count } menit
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = sekarang
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Tutup
peek-switcher-close-named = Tutup { $title }
peek-switcher-close-all = Tutup semua Peek

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = Workspace { $name }
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Workspace Tanpa Judul
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = Buka di { $name }
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = Buka di { $workspace }
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Buka di Jendela Pribadi
peek-open-private-label = Buka di { $name }
peek-open-private-name = Jendela Pribadi
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Buka di Workspace lain
peek-open-new-window = Buka di Jendela Baru ({ $click })
peek-open-in-new-window = Buka di { $workspace } di jendela baru
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Terisolasi: situs di sini tidak dapat melihat sesi masuk dari Workspace lain
peek-isolated-hint = Terisolasi. Anda mungkin perlu masuk lagi.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Laman ini tidak dapat dibuka di { $workspace }
peek-cant-open-body-signed-in = Peek ini masuk sebagai Workspace lain, sehingga laman harus dimuat lagi di { $workspace }, dan laman ini tidak dapat dimuat dengan cara itu.
peek-cant-open-body-isolated = { $workspace } terisolasi, sehingga laman harus dimuat lagi di { $workspace }, dan laman ini tidak dapat dimuat dengan cara itu.
peek-cant-open-body-own-sign-ins = Laman di Peek ini memiliki sesi masuk tersendiri, sehingga laman harus dimuat lagi di { $workspace }, dan laman ini tidak dapat dimuat dengan cara itu.
peek-cant-open-confirm = OK
peek-reload-title = Buka di { $workspace }?
peek-reload-body-signed-in = Peek ini masuk sebagai Workspace lain, sehingga laman ini dimuat ulang dengan sesi masuk { $workspace }, dan Anda mungkin perlu masuk lagi. Laman ini kehilangan riwayat mundurnya dan apa pun yang sudah diketik di dalamnya.
peek-reload-body-isolated = { $workspace } terisolasi, sehingga laman ini dimuat ulang dengan sesi masuk { $workspace }, dan Anda mungkin perlu masuk lagi. Laman ini kehilangan riwayat mundurnya dan apa pun yang sudah diketik di dalamnya.
peek-reload-body-own-sign-ins = Laman di Peek ini memiliki sesi masuk tersendiri, sehingga laman ini dimuat ulang dengan sesi masuk { $workspace }, dan Anda mungkin perlu masuk lagi. Laman ini kehilangan riwayat mundurnya dan apa pun yang sudah diketik di dalamnya.
peek-reload-quiet = Jangan ingatkan saya tentang tautan yang dimuat ulang di Workspace terisolasi
peek-reload-confirm = Buka

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking membuka tautan ini di { $workspace }
# The button that opens Link Docking's settings.
peek-docked-settings = Pengaturan

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Salin Alamat
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Buka di Split
quick-peek-open-as-tab = Buka sebagai tab
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Tutup Quick Peek
quick-peek-close-tooltip = Tutup ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Dari { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Tampilkan laman ini di sebelah tab ini dalam Split
quick-peek-split-join = Tambahkan laman ini ke Split ini
quick-peek-split-full = Tampilan Split memuat { $count } laman, dan Split ini sudah penuh
quick-peek-split-pin = Anda tidak dapat membuat Split karena laman tempat Anda membuka Quick Peek ini adalah sematan

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Cari Riwayat
# The button that opens the menu of groupings and orders below.
history-group-by = Kelompokkan Menurut
# The name of the switch between the four lists below.
history-lists-label = Tampilkan
history-list-all = Semua
history-list-closed = Ditutup
history-list-archived = Terarsip
# Closed tabs that had text typed into their page.
history-list-drafts = Draf
# The name of the switch between the two scopes below.
history-scope-label = Tampilkan dari
history-scope-this-workspace = Workspace Ini
history-scope-all-workspaces = Semua Workspace
# The list's name.
history-list-label = Riwayat
# The panel's page's title.
history-panel-title = Riwayat
history-clear-recent = Bersihkan Riwayat Terakhir…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Bersihkan Riwayat Terakhir

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Tanggal
history-group-site = Situs
history-group-date-site = Tanggal dan Situs
history-group-none = Tidak Ada
history-sort-recent = Terbaru
history-sort-visited = Paling Sering Dikunjungi

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Draf
history-mark-closed = Ditutup
history-mark-archived = Terarsip
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, dipulihkan
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Workspace yang Dihapus

## The list with nothing to show

history-empty-this-workspace = Tidak ada riwayat di Workspace ini
history-empty-all = Tidak ada riwayat
# Nothing matches the search.
history-empty-matches = Tidak ada yang cocok
history-empty-archived = Tidak ada tab terarsip
history-empty-closed = Tidak ada tab yang ditutup
history-empty-drafts = Tidak ada draf

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Buka Kembali Tab
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Salin Teks yang Diketik
history-menu-copy-address = Salin Alamat
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Salin Alamat Bersih
history-menu-delete-closed-tab = Hapus Tab yang Ditutup
history-menu-delete-archived-tab = Hapus Tab Terarsip
history-menu-delete-page = Hapus Laman
history-menu-open-here = Buka di Workspace Ini
history-menu-open-there = Buka di { $name }
history-menu-open-peek = Buka di Peek
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Buka di Quick Peek
history-menu-split = Split dengan Tab Ini
history-menu-create-markup = Buat Markup
history-menu-forget-site = Lupakan Tentang Situs Ini…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Bersihkan Riwayat Terakhir
history-clear-data-title = Bersihkan Data Penjelajahan
history-clear-on-close-title = Bersihkan Saat { -brand-short-name } Ditutup
history-clear-confirm = Bersihkan
history-clear-on-close-confirm = Simpan Perubahan
# On the button while the clear runs.
history-clearing = Membersihkan…
# The name of the menu of time ranges.
history-clear-range-label = Rentang waktu
history-clear-cancel = Batal

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Satu jam terakhir
history-clear-range-two-hours = Dua jam terakhir
history-clear-range-four-hours = Empat jam terakhir
history-clear-range-today = Sejak { $time }
history-clear-range-everything = Semuanya

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Riwayat penjelajahan dan unduhan
history-clear-history-note = { -brand-short-name } melupakan situs yang Anda kunjungi dan berkas yang Anda unduh.
history-clear-cookies = Kuki dan data situs
history-clear-cookies-note = Anda dikeluarkan dari situs, dan keranjang belanja Anda dikosongkan.
history-clear-cache = Berkas dan laman sementara yang tersinggah
history-clear-cache-note = { -brand-short-name } menghapus salinan tersimpan laman dan berkas yang membantu situs dimuat lebih cepat.
history-clear-forms = Info formulir tersimpan
history-clear-forms-note = { -brand-short-name } melupakan nama, alamat email, dan apa pun lainnya yang Anda ketik di formulir.
history-clear-site-settings = Pengaturan situs
history-clear-site-settings-note = { -brand-short-name } mengembalikan izin dan pengaturan yang Anda ubah untuk situs ke pengaturan baku.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name } mengembalikan izin dan perbesaran yang Anda ubah untuk situs dalam rentang waktu ini ke pengaturan baku. Pengaturan situs Anda yang lain tetap ada kecuali Anda memilih Semuanya.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Riwayat milik siapa
history-clear-scope-device = Riwayat perangkat ini
history-clear-scope-all = Riwayat semua perangkat
history-clear-scope-note = Sebagian riwayat bisa tetap ada di perangkat Anda yang lain.
history-clear-everything-warning = { -brand-short-name } membersihkan semua yang Anda centang, dan pembersihan ini tidak dapat diurungkan.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Pemberitahuan
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Perangkat ini tidak menyinkronkan dengan perangkat Anda yang lain
notices-pairing-refused = Kode dari perangkat Anda yang lain tidak berhasil.
notices-pairing-stopped = { -brand-short-name } berhenti mencari kode dari perangkat Anda yang lain.
notices-pairing-enter-code = Masukkan kode lagi
notices-pairing-dismiss = Jangan sekarang
notices-search-title = Mesin pencari Anda berubah
notices-search-engine-removed = { $oldEngine } tidak lagi tersedia di { -brand-short-name }. Kini Anda mencari dengan { $newEngine }.
notices-search-settings-reset = { -brand-short-name } tidak dapat membaca pengaturan pencarian Anda. Kini Anda mencari dengan { $newEngine }.
notices-search-settings = Pengaturan pencarian
notices-search-dismiss = OK
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Tutup salinan { -brand-short-name } yang lain untuk menyelesaikan pembaruan.
notices-update-other-copy-restart = Tetap Perbarui dan Mulai Ulang
notices-update-other-copy-dismiss = Jangan Sekarang
# The buttons on the notice that an extension was added.
notices-extension-confirm = OK
notices-extension-pin = Sematkan ke bilah alat

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Riwayat
sidebar-markup-notes = Catatan Markup
sidebar-close = Tutup Bilah Samping
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Ubah ukuran bilah samping

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Urungkan
# The button that closes the message.
undo-dismiss = Tutup
