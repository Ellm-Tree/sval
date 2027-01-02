# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The toolbar above a PDF.

sval-pdf-bar =
    .aria-label = PDF araç çubuğu
sval-pdf-sidebar =
    .title = Sayfa kenar çubuğu
    .aria-label = Sayfa kenar çubuğu
# The PDF has an outline, attachments or layers, which the sidebar lists. A
# dot on the button shows it.
sval-pdf-sidebar-notice =
    .title = Sayfa kenar çubuğu
    .aria-label = Sayfa kenar çubuğu; ana hat, ekler veya katmanlar içeriyor
sval-pdf-previous =
    .title = Önceki sayfa
    .aria-label = Önceki sayfa
sval-pdf-next =
    .title = Sonraki sayfa
    .aria-label = Sonraki sayfa
sval-pdf-page =
    .title = Sayfa numarası
    .aria-label = Sayfa numarası
# Follows the field with the number of the page on screen.
# Variables:
#   $count (Number) - How many pages the PDF has.
sval-pdf-pages = / { $count }
sval-pdf-zoom-out =
    .title = Uzaklaştır
    .aria-label = Uzaklaştır
sval-pdf-zoom-in =
    .title = Yakınlaştır
    .aria-label = Yakınlaştır
sval-pdf-zoom =
    .title = Yakınlaştırma
# A screen reader says it before the zoom, such as "Zoom 125%".
sval-pdf-zoom-name = Yakınlaştırma
# A screen reader says it once the user has gone to another page.
# Variables:
#   $page (String) - The page on screen.
#   $count (Number) - How many pages the PDF has.
sval-pdf-said-page = Sayfa { $page } / { $count }
sval-pdf-comment =
    .title = Yorumlar
    .aria-label = Yorumlar
sval-pdf-signature =
    .title = İmza ekle
    .aria-label = İmza ekle
sval-pdf-highlight =
    .title = Vurgula
    .aria-label = Vurgula
sval-pdf-text =
    .title = Metin ekle
    .aria-label = Metin ekle
sval-pdf-draw =
    .title = Çiz
    .aria-label = Çiz
sval-pdf-image =
    .title = Resim ekle
    .aria-label = Resim ekle
sval-pdf-print =
    .title = Yazdır
    .aria-label = Yazdır
sval-pdf-save =
    .title = Kaydet
    .aria-label = Kaydet
sval-pdf-more =
    .title = Diğer PDF araçları
    .aria-label = Diğer PDF araçları

## The zoom button's words, and its menu.

sval-pdf-zoom-auto = Otomatik
sval-pdf-zoom-page-actual = Gerçek boyut
sval-pdf-zoom-page-fit = Tüm sayfa
sval-pdf-zoom-page-width = Sayfa genişliği
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-percent = %{ $percent }
sval-pdf-zoom-item-auto =
    .label = Otomatik
sval-pdf-zoom-item-page-actual =
    .label = Gerçek boyut
sval-pdf-zoom-item-page-fit =
    .label = Tüm sayfa
sval-pdf-zoom-item-page-width =
    .label = Sayfa genişliği
# Variables:
#   $percent (Number) - The zoom, such as 125.
sval-pdf-zoom-item-percent =
    .label = %{ $percent }

## The menu at the end of the toolbar.

sval-pdf-item-comment =
    .label = Yorumlar
sval-pdf-item-signature =
    .label = İmza ekle
sval-pdf-item-highlight =
    .label = Vurgula
sval-pdf-item-text =
    .label = Metin ekle
sval-pdf-item-draw =
    .label = Çiz
sval-pdf-item-image =
    .label = Resim ekle
sval-pdf-item-print =
    .label = Yazdır…
sval-pdf-item-save =
    .label = Kaydet…
sval-pdf-item-present =
    .label = Tam ekranda sun
sval-pdf-item-first =
    .label = İlk sayfa
sval-pdf-item-last =
    .label = Son sayfa
sval-pdf-item-rotate-right =
    .label = Sağa döndür
sval-pdf-item-rotate-left =
    .label = Sola döndür
sval-pdf-item-select-text =
    .label = Metin seç
sval-pdf-item-hand =
    .label = Sürükleyerek kaydır
sval-pdf-item-scroll-vertical =
    .label = Sayfaları aşağı doğru kaydır
sval-pdf-item-scroll-horizontal =
    .label = Sayfaları yana doğru kaydır
sval-pdf-item-scroll-wrapped =
    .label = Sayfaları ızgara olarak göster
sval-pdf-item-scroll-page =
    .label = Sayfaları tek tek göster
sval-pdf-item-spread-none =
    .label = Tek sayfalar
sval-pdf-item-spread-odd =
    .label = İki sayfa yan yana
sval-pdf-item-spread-even =
    .label = İlk sayfadan sonra iki sayfa yan yana
sval-pdf-item-properties =
    .label = Belge özellikleri

## What a tool is set to, under its button.

sval-pdf-popover-comment =
    .aria-label = Yorumlar
sval-pdf-popover-signature =
    .aria-label = İmza ekle
sval-pdf-popover-highlight =
    .aria-label = Vurgula
sval-pdf-popover-text =
    .aria-label = Metin ekle
sval-pdf-popover-draw =
    .aria-label = Çiz
sval-pdf-popover-image =
    .aria-label = Resim ekle
sval-pdf-option-highlight-color =
    .aria-label = Vurgu rengi
sval-pdf-color-yellow =
    .title = Sarı
    .aria-label = Sarı
sval-pdf-color-green =
    .title = Yeşil
    .aria-label = Yeşil
sval-pdf-color-blue =
    .title = Mavi
    .aria-label = Mavi
sval-pdf-color-pink =
    .title = Pembe
    .aria-label = Pembe
sval-pdf-color-red =
    .title = Kırmızı
    .aria-label = Kırmızı
sval-pdf-option-highlight-thickness = Kalınlık
sval-pdf-option-show-highlights = Vurguları göster
sval-pdf-option-text-color = Renk
sval-pdf-option-text-size = Boyut
sval-pdf-option-draw-color = Renk
sval-pdf-option-draw-thickness = Kalınlık
sval-pdf-option-draw-opacity = Opaklık
# The Opacity slider's value.
# Variables:
#   $percent (Number) - The opacity, from 1 to 100.
sval-pdf-option-draw-opacity-value = %{ $percent }
sval-pdf-option-signature-new = Yeni imza…
# Variables:
#   $description (String) - What the user called the signature.
sval-pdf-option-signature-remove =
    .title = İmzayı sil
    .aria-label = İmzayı sil: { $description }
sval-pdf-option-image-new = Resim seç…
sval-pdf-option-no-comments = Henüz yorum yok. Bir metni vurgulayıp vurguya yorum ekleyin.
