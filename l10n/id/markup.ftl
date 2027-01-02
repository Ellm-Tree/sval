# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Klik bagian laman
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Pilih
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup untuk
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Seberapa banyak bagian laman

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Catatan
# The name of the switch between the two kinds of note below.
markup-kind-label = Jenis
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Tugas
markup-kind-comment = Komentar
markup-delete = Hapus
markup-close = Tutup
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Tutup (Esc)
# The name of the field the note is typed in.
markup-field-label = Catatan
markup-placeholder-todo = Apa yang perlu dikerjakan?
markup-placeholder-comment = Tambahkan komentar
markup-save = Simpan
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Simpan (Enter)
# The reply field's name and its placeholder.
markup-reply = Balas
markup-send-reply = Kirim balasan
markup-send-reply-tooltip = Kirim balasan (Enter)
markup-delete-reply = Hapus balasan
# The button on a to-do, by the to-do's state.
markup-mark-done = Tandai selesai
markup-reopen = Buka kembali
# What a reply says when it only changed a to-do's state.
markup-marked-done = Ditandai selesai
markup-reopened = Dibuka kembali
# Stands where a name would, beside a reply this person wrote.
markup-you = Anda

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Tidak ditemukan di laman ini
markup-away-hidden = Sedang tersembunyi di laman
markup-pinned-hidden = Disematkan ke { $what }, sedang tersembunyi
markup-pinned-quote-hidden = Disematkan ke “{ $quote }”, sedang tersembunyi

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Bagian laman
markup-note-on-page = Catatan di laman
markup-by-you = Oleh Anda
markup-by-name = Oleh { $name }
markup-by-someone-else = Oleh orang lain
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Dibagikan oleh { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
   *[other] { $count } Catatan Markup
}
markup-tab-open-all = Buka Semua Catatan Markup
markup-tab-close-all = Tutup Semua Catatan Markup
markup-tab-show = Tampilkan Catatan Markup
markup-tab-hide = Sembunyikan Catatan Markup
markup-tab-share = Bagikan Catatan Markup

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Simpan Catatan Markup sebagai Berkas
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = Catatan Markup { -brand-short-name }
# The name the file starts with.
markup-file-name = { $title } - Catatan Markup
markup-file-name-untitled = Catatan Markup

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Bersihkan Catatan Markup di laman ini?
markup-clear-body = { $count ->
   *[other] { $count } catatan beserta balasannya akan dihapus dari setiap perangkat.
}
markup-clear-confirm = Bersihkan
markup-clear-cancel = Batal

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Catatan Markup
markup-sidebar-share =
    .aria-label = Bagikan Catatan Markup
    .title = Bagikan Catatan Markup
markup-sidebar-save =
    .aria-label = Simpan Catatan Markup sebagai Berkas…
    .title = Simpan Catatan Markup sebagai Berkas…
# The button that leaves Markup mode.
markup-sidebar-done = Selesai
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Alat
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Teks
markup-sidebar-tool-text-name = Teks
markup-sidebar-tool-element =
    .title = Elemen
markup-sidebar-tool-element-name = Elemen
markup-sidebar-tool-page =
    .title = Laman
markup-sidebar-tool-page-name = Laman
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Tampilkan Markup
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Buka Semua Catatan Markup
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Catatan yang dibagikan
markup-sidebar-keep = Simpan
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Seret melintasi teks dengan Teks, atau klik bagian laman dengan Elemen.
# The headings over the kinds of notes.
markup-sidebar-todos = Tugas
markup-sidebar-comments = Komentar
markup-sidebar-highlights = Sorotan
markup-sidebar-done-todos = Tugas Selesai
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Tampilkan tugas selesai di laman
    .title = Tampilkan di laman
# The button that deletes every note on the page.
markup-sidebar-clear = Bersihkan Catatan Markup
