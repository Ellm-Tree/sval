# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Mencari peramban lain…
import-none-found = Tidak ada peramban lain yang ditemukan di perangkat ini.
# The name of the list of browsers.
import-sources-label = Peramban
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
       *[other] Ditemukan { $count } peramban untuk diimpor.
    }
import-add-file = Impor berkas markah…
# "Export" is a command in the other browser.
import-add-file-hint = Untuk mendapatkan berkas markah, buka pengelola markah di peramban Anda yang lain dan pilih Ekspor.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Impor berkas markah
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Ekspor Arc
import-could-not-read = Tidak dapat membaca { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = Kumpulan tab, misalnya satu untuk kantor dan satu untuk rumah.
import-term-favorites = Favorit
import-term-favorites-meaning = Tautan yang dapat Anda buka dari Workspace mana pun.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Berkas markah
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Sembunyikan detail { $title }
import-row-show-details = Tampilkan detail { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Untuk mengimpor dari { $browser }, izinkan { -brand-short-name } di Pengaturan Sistem › Privasi & Keamanan › Akses Disk Penuh.
import-row-open-system-settings = Buka Pengaturan Sistem
import-row-unreadable-file = Tidak dapat membaca berkas ini.
import-row-unreadable-browser = Tidak dapat membaca peramban ini.
import-row-quit-first = { $browser } tidak dapat dibaca selagi { $browser } terbuka. Keluar dari { $browser }, lalu coba lagi.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
       *[other] { $windows } Workspace
    }, { $tabs ->
       *[other] { $tabs } tab
    }
import-summary-workspaces-bookmarks =
    { $windows ->
       *[other] { $windows } Workspace
    }, { $tabs ->
       *[other] { $tabs } tab
    }, { $bookmarks ->
       *[other] { $bookmarks } markah
    }
import-summary-spaces =
    { $windows ->
       *[other] { $windows } Space
    }, { $tabs ->
       *[other] { $tabs } tab
    }
import-summary-spaces-bookmarks =
    { $windows ->
       *[other] { $windows } Space
    }, { $tabs ->
       *[other] { $tabs } tab
    }, { $bookmarks ->
       *[other] { $bookmarks } markah
    }
import-summary-bookmarks =
    { $bookmarks ->
       *[other] { $bookmarks } markah
    }
import-summary-nothing = Tidak ada yang dapat diimpor
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
       *[other] { $bookmarks } markah. Tab terbuka dienkripsi.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
       *[other] { $summary }. { $count } profil tidak dapat dibaca.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Keluar dari { $browser }, lalu coba lagi.
# Both of the above.
import-summary-unread-held =
    { $count ->
       *[other] { $summary }. { $count } profil tidak dapat dibaca. Keluar dari { $browser }, lalu coba lagi.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = “{ $name }”
import-folded-no-workspace = Tanpa Workspace
import-folded-no-space = Tanpa Space
import-folded-workspaces = { $kept } dari { $total } Workspace
import-folded-spaces = { $kept } dari { $total } Space
import-folded-bookmarks-favorites = Markah ke Favorit
import-folded-bookmarks-favorites-later = markah ke Favorit
import-folded-bookmarks-workspace = Markah ke “{ $name }”
import-folded-bookmarks-workspace-later = markah ke “{ $name }”
import-folded-no-bookmarks = Tanpa markah
import-folded-no-bookmarks-later = tanpa markah
import-folded-history = Riwayat
import-folded-history-later = riwayat
import-folded-no-history = Tanpa riwayat
import-folded-no-history-later = tanpa riwayat
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } menyimpan tab terbuka dalam bentuk terenkripsi, sehingga tab itu tidak diimpor. Untuk membawa tab terbuka: di { $browser }, pilih Bookmark All Tabs…, lalu impor folder itu ke sebuah Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = Setiap Space menjadi satu Workspace
import-isolated-hint = Workspace terisolasi memiliki sesi masuk tersendiri. Situs di satu Workspace terisolasi tidak tahu bahwa Anda sudah masuk ke situs yang sama di Workspace lain.
# A switch on each Workspace's line.
import-isolated = Terisolasi
import-isolated-title = Terisolasi: situs di sini tidak dapat melihat sesi masuk dari Workspace lain
# The names of the field that holds a Workspace's name.
import-window-name-label = Nama Workspace untuk Workspace { $number } dari { $source }
import-window-name-label-space = Nama Workspace untuk Space { $number } dari { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Impor { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = Jendela { $browser } { $number }
import-workspace-default-name = Workspace { $browser } { $number }
import-window-tabs =
    { $count ->
       *[other] { $count } tab
    }
import-window-tabs-groups =
    { $count ->
       *[other] { $count } tab
    }, { $groups ->
       *[other] { $groups } grup
    }
import-window-tabs-folders =
    { $count ->
       *[other] { $count } tab
    }, { $groups ->
       *[other] { $groups } folder
    }
import-history = Impor juga riwayat dari { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Arsipkan tab yang tidak Anda gunakan, seperti yang dilakukan { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Arsipkan tab yang tidak digunakan selama

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Grup
import-preview-folders = Folder
import-preview-picked =
    { $count ->
       *[other] { $path } · { $count } tab
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Tidak dalam grup · { $count }
import-preview-loose-folder = Tidak dalam folder · { $count }
import-preview-pick-group = Pilih grup untuk melihat tabnya.
import-preview-pick-folder = Pilih folder untuk melihat tabnya.
# Ends a list that shows only its first few tabs.
import-preview-more = dan { $count } lainnya

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
       *[other] Pilih cara mengimpor { $count } markah dari { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
       *[other] Pilih cara mengimpor { $count } markah dari berkas:
    }
import-bookmarks-favorites = Ke Favorit
import-bookmarks-workspace = Ke sebuah Workspace
import-bookmarks-none = Jangan impor
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Nama Workspace untuk markah { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Markah { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Tidak ada sandi tersimpan untuk dipindahkan
import-logins-none-sub =
    { $noneCount ->
       *[other] { $noneNames } tidak memiliki sandi tersimpan.
    }
import-logins-title = Pindahkan sandi Anda ke pengelola sandi
import-logins-sub = { -brand-short-name } tidak mengimpor sandi.
import-logins-sub-have =
    { -brand-short-name } tidak mengimpor sandi. { $count ->
       *[other] { $names } memiliki sandi tersimpan.
    }
import-logins-sub-none =
    { -brand-short-name } tidak mengimpor sandi. { $noneCount ->
       *[other] { $noneNames } tidak memiliki sandi tersimpan.
    }
import-logins-sub-have-none =
    { -brand-short-name } tidak mengimpor sandi. { $count ->
       *[other] { $names } memiliki sandi tersimpan.
    } { $noneCount ->
       *[other] { $noneNames } tidak memiliki sandi tersimpan.
    }
import-logins-hide-steps = Sembunyikan langkah
import-logins-show-steps = Tampilkan langkah
import-logins-step-export = Ekspor sandi Anda dari { $names }
import-logins-step-import-into = Impor berkas itu ke { $manager }
import-logins-step-import = Impor berkas itu ke pengelola sandi yang Anda gunakan.
import-logins-step-delete = Hapus berkas hasil ekspor. Siapa pun yang membuka berkas itu dapat membaca sandi Anda.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } dan { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Sandi dan isi otomatis › Pengelola Sandi Google › Setelan › Ekspor sandi
import-export-steps-edge = ⋯ › Kata sandi › ⋯ › Ekspor kata sandi
import-export-steps-brave = Buka brave://password-manager/settings, lalu Ekspor sandi
import-export-steps-vivaldi = Buka vivaldi://password-manager/settings, lalu Ekspor sandi
import-export-steps-arc = Buka arc://password-manager/settings, lalu Ekspor sandi
import-export-steps-dia = Buka chrome://password-manager/settings, lalu Ekspor sandi
import-export-steps-safari = Di app Kata Sandi, File › Ekspor Semua Kata Sandi ke File…
import-export-steps-firefox = ☰ › Kata Sandi, lalu ⋯ › Ekspor Kata Sandi…
import-export-steps-zen = Buka about:logins, lalu ⋯ › Ekspor Kata Sandi…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , Mengimpor
import-progress-done = , Sudah diimpor
import-progress-failed = , Gagal
# Buttons at the foot of the import.
import-start-browsing = Mulai menjelajah
import-close = Tutup
import-cancel = Batal
# The button that starts the import.
import-confirm = Impor
import-done = Selesai
# The dialog's title.
import-title = Impor dari peramban lain
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Peramban
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Kemajuan impor
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Selamat datang di { -brand-short-name }! Sebagai penghormatan untuk Arc, kartu Arc Anda ikut serta, lengkap dengan setiap tahun yang Anda habiskan di sana. Semoga { -brand-short-name } membuat web senyaman yang dulu dilakukan Arc.
import-report-nothing = Tidak ada hal baru untuk diimpor.
import-report-workspaces =
    { $workspaces ->
       *[other] { $workspaces } Workspace diimpor ke { -brand-short-name }.
    }
import-report-favorites =
    { $favorites ->
       *[other] { $favorites } favorit diimpor ke { -brand-short-name }.
    }
import-report-history = Riwayat penjelajahan Anda diimpor ke { -brand-short-name }.
import-report-workspaces-favorites =
    { $workspaces ->
       *[other] { $workspaces } Workspace
    } dan { $favorites ->
       *[other] { $favorites } favorit
    } diimpor ke { -brand-short-name }.
import-report-workspaces-history =
    { $workspaces ->
       *[other] { $workspaces } Workspace dan riwayat penjelajahan Anda diimpor ke { -brand-short-name }.
    }
import-report-favorites-history =
    { $favorites ->
       *[other] { $favorites } favorit dan riwayat penjelajahan Anda diimpor ke { -brand-short-name }.
    }
import-report-all =
    { $workspaces ->
       *[other] { $workspaces } Workspace
    }, { $favorites ->
       *[other] { $favorites } favorit
    }, dan riwayat penjelajahan Anda diimpor ke { -brand-short-name }.
import-failed-history = Tidak dapat mengimpor riwayat { $browser }.
import-failed-open = Tidak dapat membuka data { $browser }. Ekspor markah Anda dari { $browser } sebagai berkas HTML, lalu impor berkas itu.
import-failed-read = Tidak dapat membaca data { $browser }. Ekspor markah Anda dari { $browser } sebagai berkas HTML, lalu impor berkas itu.
import-try-again = Coba Lagi
import-bookmarks-file = Impor Berkas Markah…
import-send-report = Kirim Laporan…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Menu Markah
import-folder-other-bookmarks = Markah Lain
