# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = Bilah alat PDF
sval-pdf-sidebar =
    .title = Bilah samping laman
    .aria-label = Bilah samping laman
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Bilah samping laman
    .aria-label = Bilah samping laman, dengan kerangka, lampiran, atau lapisan
sval-pdf-previous =
    .title = Laman sebelumnya
    .aria-label = Laman sebelumnya
sval-pdf-next =
    .title = Laman berikutnya
    .aria-label = Laman berikutnya
sval-pdf-page =
    .title = Nomor laman
    .aria-label = Nomor laman
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = dari { $count }
sval-pdf-zoom-out =
    .title = Perkecil
    .aria-label = Perkecil
sval-pdf-zoom-in =
    .title = Perbesar
    .aria-label = Perbesar
sval-pdf-zoom =
    .title = Perbesaran
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Perbesaran
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Laman { $page } dari { $count }
sval-pdf-comment =
    .title = Komentar
    .aria-label = Komentar
sval-pdf-signature =
    .title = Tambahkan tanda tangan
    .aria-label = Tambahkan tanda tangan
sval-pdf-highlight =
    .title = Sorot
    .aria-label = Sorot
sval-pdf-text =
    .title = Tambahkan teks
    .aria-label = Tambahkan teks
sval-pdf-draw =
    .title = Gambar
    .aria-label = Gambar
sval-pdf-image =
    .title = Tambahkan gambar
    .aria-label = Tambahkan gambar
sval-pdf-print =
    .title = Cetak
    .aria-label = Cetak
sval-pdf-save =
    .title = Simpan
    .aria-label = Simpan
sval-pdf-more =
    .title = Alat PDF lainnya
    .aria-label = Alat PDF lainnya

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Otomatis
sval-pdf-zoom-page-actual = Ukuran asli
sval-pdf-zoom-page-fit = Seluruh laman
sval-pdf-zoom-page-width = Lebar laman
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = { $percent }%
sval-pdf-zoom-item-auto =
    .label = Otomatis
sval-pdf-zoom-item-page-actual =
    .label = Ukuran asli
sval-pdf-zoom-item-page-fit =
    .label = Seluruh laman
sval-pdf-zoom-item-page-width =
    .label = Lebar laman
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = { $percent }%

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Komentar
sval-pdf-item-signature =
    .label = Tambahkan tanda tangan
sval-pdf-item-highlight =
    .label = Sorot
sval-pdf-item-text =
    .label = Tambahkan teks
sval-pdf-item-draw =
    .label = Gambar
sval-pdf-item-image =
    .label = Tambahkan gambar
sval-pdf-item-print =
    .label = Cetak…
sval-pdf-item-save =
    .label = Simpan…
sval-pdf-item-present =
    .label = Presentasikan dalam layar penuh
sval-pdf-item-first =
    .label = Laman pertama
sval-pdf-item-last =
    .label = Laman terakhir
sval-pdf-item-rotate-right =
    .label = Putar ke kanan
sval-pdf-item-rotate-left =
    .label = Putar ke kiri
sval-pdf-item-select-text =
    .label = Pilih teks
sval-pdf-item-hand =
    .label = Seret untuk menggeser
sval-pdf-item-scroll-vertical =
    .label = Geser laman ke bawah
sval-pdf-item-scroll-horizontal =
    .label = Geser laman ke samping
sval-pdf-item-scroll-wrapped =
    .label = Tampilkan laman dalam kisi
sval-pdf-item-scroll-page =
    .label = Tampilkan satu laman setiap kali
sval-pdf-item-spread-none =
    .label = Laman tunggal
sval-pdf-item-spread-odd =
    .label = Dua laman berdampingan
sval-pdf-item-spread-even =
    .label = Dua laman berdampingan setelah laman pertama
sval-pdf-item-properties =
    .label = Properti dokumen

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Komentar
sval-pdf-popover-signature =
    .aria-label = Tambahkan tanda tangan
sval-pdf-popover-highlight =
    .aria-label = Sorot
sval-pdf-popover-text =
    .aria-label = Tambahkan teks
sval-pdf-popover-draw =
    .aria-label = Gambar
sval-pdf-popover-image =
    .aria-label = Tambahkan gambar
sval-pdf-option-highlight-color =
    .aria-label = Warna sorotan
sval-pdf-color-yellow =
    .title = Kuning
    .aria-label = Kuning
sval-pdf-color-green =
    .title = Hijau
    .aria-label = Hijau
sval-pdf-color-blue =
    .title = Biru
    .aria-label = Biru
sval-pdf-color-pink =
    .title = Merah muda
    .aria-label = Merah muda
sval-pdf-color-red =
    .title = Merah
    .aria-label = Merah
sval-pdf-option-highlight-thickness = Ketebalan
sval-pdf-option-show-highlights = Tampilkan sorotan
sval-pdf-option-text-color = Warna
sval-pdf-option-text-size = Ukuran
sval-pdf-option-draw-color = Warna
sval-pdf-option-draw-thickness = Ketebalan
sval-pdf-option-draw-opacity = Opasitas
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = { $percent }%
sval-pdf-option-signature-new = Tanda tangan baru…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = Hapus tanda tangan
    .aria-label = Hapus tanda tangan: { $description }
sval-pdf-option-image-new = Pilih gambar…
sval-pdf-option-no-comments = Belum ada komentar. Sorot sebagian teks, lalu tambahkan komentar pada sorotan itu.
