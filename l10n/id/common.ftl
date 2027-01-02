# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Spasi
keys-name-menu = Tombol menu
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Tampilkan atau sembunyikan Workspace
# A button's tooltip when its command has a keyboard shortcut.
# Variables:
#   $label (String) - The button's name.
#   $shortcut (String) - The shortcut, such as "Ctrl+Shift+C".
keys-tooltip-with-shortcut = { $label } ({ $shortcut })
# A click made with keys held down, as Settings' Keyboard shortcuts pane and
# a link's menu name one: "⌥-click" on macOS, "Alt+click" elsewhere.
# Variables:
#   $held (String) - The keys held. On macOS they are glyphs, such as "⌥".
#     Elsewhere they are words that end in "+", such as "Ctrl+Alt+".
keys-click =
    { PLATFORM() ->
        [macos] { $held }-klik
       *[other] { $held }klik
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Hapus dari situs ini…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Merah
color-name-orange = Jingga
color-name-yellow = Kuning
color-name-green = Hijau
color-name-cyan = Sian
color-name-blue = Biru
color-name-purple = Ungu
color-name-pink = Merah muda
color-name-gray = Abu-abu
color-name-black = Hitam
color-name-custom = Warna khusus

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = merah
color-in-sentence-orange = jingga
color-in-sentence-yellow = kuning
color-in-sentence-green = hijau
color-in-sentence-cyan = sian
color-in-sentence-blue = biru
color-in-sentence-purple = ungu
color-in-sentence-pink = merah muda
color-in-sentence-gray = abu-abu
color-in-sentence-black = hitam
color-in-sentence-custom = warna khusus

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Baku
emoji-tone-default-label = Warna kulit baku
emoji-tone-light = Terang
emoji-tone-light-label = Warna kulit terang
emoji-tone-medium-light = Agak terang
emoji-tone-medium-light-label = Warna kulit agak terang
emoji-tone-medium = Sedang
emoji-tone-medium-label = Warna kulit sedang
emoji-tone-medium-dark = Agak gelap
emoji-tone-medium-dark-label = Warna kulit agak gelap
emoji-tone-dark = Gelap
emoji-tone-dark-label = Warna kulit gelap

## The emoji picker's groups, as headings

emoji-group-smileys = Wajah & Emosi
emoji-group-people = Orang & Tubuh
emoji-group-animals = Hewan & Alam
emoji-group-food = Makanan & Minuman
emoji-group-travel = Perjalanan & Tempat
emoji-group-activities = Aktivitas
emoji-group-objects = Benda
emoji-group-symbols = Simbol
emoji-group-flags = Bendera

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Cari emoji
    .aria-label = Cari emoji
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Warna kulit
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Tidak ada emoji yang cocok.
# The button that removes the chosen emoji.
emoji-remove = Tanpa emoji
emoji-cancel = Batal

## The dialog that picks one item of a long list

list-picker-cancel = Batal

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } tidak dapat menyimpan perubahan Anda
critical-save-warning = { -brand-short-name } tidak akan menyimpan perubahan yang Anda buat.
critical-save-try-again = Coba Lagi
critical-open-title = { -brand-short-name } tidak dapat membuka Workspace Anda
critical-open-restart = Mulai Ulang
critical-open-restore = Pulihkan dari Cadangan…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } tidak dapat memulihkan data sinkronisasi dari sebelum pembaruan
critical-restore-before-update-body = { -brand-short-name } terus menyinkronkan dengan data Anda dari setelah pembaruan.
critical-restore-before-update-ok = OK

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Rekam Kinerja
profiler-save = Simpan Rekaman Kinerja

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Salin Alamat
launcher-copies-label = Salin
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Tampilkan alamat
search-flip-show-search = Tampilkan pencarian
# The button beside a page's address that opens the site's protections.
page-address-privacy = Privasi dan Keamanan

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = Kartu { -brand-short-name } Anda

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, hari pertama
card-label-years = { $years ->
   *[other] { $name }, { $years } tahun
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
   *[other] { $name }, { $years } tahun di Arc
}
card-label-years-some-on-arc = { $years ->
   *[other] { $name }, { $years } tahun, { $arcYears } di antaranya di Arc
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Sebagian riwayat situs ini bisa tetap ada di perangkat Anda yang lain.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } dipindahkan ke posisi { $position } dari { $count }
# The same, for a row with no name.
elements-list-item-moved = Item dipindahkan ke posisi { $position } dari { $count }
# The tooltip of a row's grip.
elements-list-grip = Seret untuk memindahkan, atau tekan Tab ke pegangan ini lalu tekan tombol Panah Atas atau Panah Bawah
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Pilih salah satu opsi ini.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Bersihkan pencarian

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Kembali ke { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Dipindahkan ke posisi { $position } dari { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Tab baru
home-private-title = Tab pribadi baru
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, jendela pribadi
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Cari
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Buka
# The name of the row of pins.
home-favorites-row =
    .aria-label = Sematan
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Sematan di Workspace ini muncul di sini.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Buka semua
home-favorites-folder-empty = Folder ini kosong.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Tampilkan Sematan
home-private-note = Jendela pribadi. { -brand-short-name } tidak menyimpan riwayat, serta tidak mengingat atau menyinkronkan tab apa pun di jendela ini. Kuki dan data situs bertahan sampai Anda menutup jendela pribadi.
