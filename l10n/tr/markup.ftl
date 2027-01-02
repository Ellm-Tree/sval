# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Markup: the notes a person pins to a page, the card a note opens in, the
### tab at the window's edge that counts a page's notes, and the Markup
### sidebar's rows.

## Choosing part of the page to pin a note to. The page shows an outline
## around what the pointer is over, with a bar of hints.

markup-pointing-title = Sayfanın bir bölümüne tıklayın
# Beside the Enter key in the bar: Enter chooses the outlined part.
markup-pointing-choose = Seç
# Stands before the outlined part's name in the outline's label, as in
# "Mark up button".
markup-pointing-verb = Markup ekle:
# The name of the slider that widens or narrows the outlined part.
markup-depth-label = Sayfanın ne kadarı

## A note's card on the page

# The card's name, said to a screen reader.
markup-card-label = Not
# The name of the switch between the two kinds of note below.
markup-kind-label = Tür
# The two kinds of note. Each also names a note's tab and bubble on the page.
markup-kind-todo = Yapılacak
markup-kind-comment = Yorum
markup-delete = Sil
markup-close = Kapat
# The Close button's tooltip, with the key that closes the card.
markup-close-tooltip = Kapat (Esc)
# The name of the field the note is typed in.
markup-field-label = Not
markup-placeholder-todo = Ne yapılması gerekiyor?
markup-placeholder-comment = Yorum ekleyin
markup-save = Kaydet
# The Save button's tooltip, with the key that saves.
markup-save-tooltip = Kaydet (Enter)
# The reply field's name and its placeholder.
markup-reply = Yanıtla
markup-send-reply = Yanıtı gönder
markup-send-reply-tooltip = Yanıtı gönder (Enter)
markup-delete-reply = Yanıtı sil
# The button on a to-do, by the to-do's state.
markup-mark-done = Tamamlandı olarak işaretle
markup-reopen = Yeniden aç
# What a reply says when it only changed a to-do's state.
markup-marked-done = Tamamlandı olarak işaretlendi
markup-reopened = Yeniden açıldı
# Stands where a name would, beside a reply this person wrote.
markup-you = Siz

## What a card and a sidebar row say of a note whose place the page doesn't
## show.
## Variables:
##   $what (String) - The name of the part of the page the note is pinned to.
##   $quote (String) - The page's text the note highlights, cut short.

markup-away-lost = Bu sayfada bulunamadı
markup-away-hidden = Şu anda sayfada gizli
markup-pinned-hidden = Şuna iliştirildi: { $what }, şu anda gizli
markup-pinned-quote-hidden = Şuna iliştirildi: “{ $quote }”, şu anda gizli

## What stands for a note that has no words of its own, and who wrote a note.
## Variables:
##   $quote (String) - The page's text the note highlights.
##   $name (String) - The name the note's writer gave.

markup-quote = “{ $quote }”
markup-part-of-page = Sayfanın bir bölümü
markup-note-on-page = Sayfadaki not
markup-by-you = Yazan: Siz
markup-by-name = Yazan: { $name }
markup-by-someone-else = Başka biri yazdı
# In the sidebar, under a note that came in a link someone shared.
markup-shared-by = Paylaşan: { $name }

## The tab at the window's edge on a page with notes.
## Variables:
##   $count (Number) - How many notes the page has.

markup-tab-count = { $count ->
    [one] { $count } Markup notu
   *[other] { $count } Markup notu
}
markup-tab-open-all = Tüm Markup notlarını aç
markup-tab-close-all = Tüm Markup notlarını kapat
markup-tab-show = Markup notlarını göster
markup-tab-hide = Markup notlarını gizle
markup-tab-share = Markup notlarını paylaş

## Saving a page's notes as a file.
## Variables:
##   $title (String) - The page's title.

# The title of the system's save window.
markup-save-file-title = Markup notlarını dosya olarak kaydet
# The kind of file, in the save window's list of kinds.
markup-save-file-kind = { -brand-short-name } Markup notları
# The name the file starts with.
markup-file-name = { $title } - Markup notları
markup-file-name-untitled = Markup notları

## The sidebar's question before it deletes every note on the page.
## Variables:
##   $count (Number) - How many notes will be deleted.

markup-clear-title = Bu sayfadaki Markup notları temizlensin mi?
markup-clear-body = { $count ->
    [one] { $count } not ve notun yanıtları her cihazdan silinecek.
   *[other] { $count } not ve notların yanıtları her cihazdan silinecek.
}
markup-clear-confirm = Temizle
markup-clear-cancel = Vazgeç

## The Markup sidebar's own parts. Text, Element and Page are the three
## tools that add a note: to words dragged across, to a part of the page, or
## to the page as a whole.

# The sidebar's title.
markup-sidebar-title = Markup notları
markup-sidebar-share =
    .aria-label = Markup notlarını paylaş
    .title = Markup notlarını paylaş
markup-sidebar-save =
    .aria-label = Markup notlarını dosya olarak kaydet…
    .title = Markup notlarını dosya olarak kaydet…
# The button that leaves Markup mode.
markup-sidebar-done = Tamam
# The name of the row of tools.
markup-sidebar-tools =
    .aria-label = Araç
# Each tool's tooltip, then its name on its button.
markup-sidebar-tool-text =
    .title = Metin
markup-sidebar-tool-text-name = Metin
markup-sidebar-tool-element =
    .title = Öğe
markup-sidebar-tool-element-name = Öğe
markup-sidebar-tool-page =
    .title = Sayfa
markup-sidebar-tool-page-name = Sayfa
# The switch that shows or hides the page's notes.
markup-sidebar-show =
    .label = Markup’ı göster
# The switch that opens every note's card on the page.
markup-sidebar-open-all =
    .label = Tüm Markup notlarını aç
# The heading over notes that came with a shared link, and the button that
# keeps them.
markup-sidebar-shared = Paylaşılan notlar
markup-sidebar-keep = Sakla
# Shown while the page has no note. Text and Element are
# markup-sidebar-tool-text-name and markup-sidebar-tool-element-name.
markup-sidebar-empty = Metin aracıyla metnin üzerinde sürükleyin veya Öğe aracıyla sayfanın bir bölümüne tıklayın.
# The headings over the kinds of notes.
markup-sidebar-todos = Yapılacaklar
markup-sidebar-comments = Yorumlar
markup-sidebar-highlights = Vurgular
markup-sidebar-done-todos = Tamamlanan yapılacaklar
# The switch beside markup-sidebar-done-todos.
markup-sidebar-show-done =
    .aria-label = Tamamlanan yapılacakları sayfada göster
    .title = Sayfada göster
# The button that deletes every note on the page.
markup-sidebar-clear = Markup notlarını temizle
