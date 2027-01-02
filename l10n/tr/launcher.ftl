# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Açık sekmeler
launcher-section-favorites =
    .label = Pinler ve Favoriler
launcher-section-history =
    .label = Geçmiş
launcher-section-suggestions =
    .label = Arama önerileri

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Son sekmeler

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Sık ziyaret edilen siteler

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Son aramalar

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Hesap makinesi
launcher-section-convert =
    .label = Dönüştür
launcher-section-date =
    .label = Tarih
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Arama
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Son hesaplamalar

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, { $workspace } içinde
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name } komutları

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Git: { $name }
launcher-command-go-to-workspace-synonyms = workspace, çalışma alanı, geç, değiştir, switch
launcher-command-go-to-workspace-description = Workspace’in sekmelerini bu pencerede göster
launcher-command-next-workspace = Sonraki Workspace
launcher-command-next-workspace-synonyms = workspace değiştir, ileri, sonraki, çalışma alanı, space, switch workspace
launcher-command-next-workspace-description = Listenizdeki sonraki Workspace’i bu pencerede göster
launcher-command-previous-workspace = Önceki Workspace
launcher-command-previous-workspace-synonyms = workspace değiştir, geri, önceki, çalışma alanı, space, switch workspace
launcher-command-previous-workspace-description = Listenizdeki önceki Workspace’i bu pencerede göster
launcher-command-new-workspace = Yeni Workspace
launcher-command-new-workspace-synonyms = workspace ekle, workspace oluştur, çalışma alanı, yeni, space, add workspace, create workspace
launcher-command-new-workspace-description = Yeni bir sekme kümesi için boş bir Workspace başlat
launcher-command-rename-workspace = Workspace’i yeniden adlandır
launcher-command-rename-workspace-synonyms = workspace düzenle, ad, isim, renk, emoji, çalışma alanı, edit workspace, name, color
launcher-command-rename-workspace-description = Bu Workspace’in adını, rengini ve emojisini değiştir
launcher-command-move-tab = Bu sekmeyi taşı…
launcher-command-move-tab-synonyms = sekme gönder, taşı, workspace, çalışma alanı, send tab
launcher-command-move-tab-description = Bulunduğunuz sekmeyi başka bir Workspace’e gönder
launcher-command-rename-tab = Bu sekmeyi yeniden adlandır
launcher-command-rename-tab-synonyms = ad, isim, başlık, etiket, name, title, label
launcher-command-rename-tab-description = Sekmeye kendi seçtiğiniz bir ad ver
launcher-command-remove-tab-name = Bu sekmenin adını kaldır
launcher-command-remove-tab-name-synonyms = adı temizle, adı sıfırla, adlandırmayı geri al, sayfa başlığı, başlığı kullan, clear name, reset name, page title
launcher-command-remove-tab-name-description = Sekmede yeniden sayfanın başlığını göster
launcher-command-pin = Bu sekmeyi sabitle
launcher-command-pin-synonyms = pin, sabitle, tut, iğnele, keep, stick
launcher-command-pin-description = Sekmeyi her Workspace’te sekmelerinizin üstünde duran bir pin yap
launcher-command-pin-here = Bu sekmeyi bu Workspace’e sabitle
launcher-command-pin-here-synonyms = pin, sabitle, tut, yalnızca burada, bu workspace, keep, stick, only here
launcher-command-pin-here-description = Sekmeyi yalnızca bu Workspace’te sekmelerinizin üstünde duran bir pin yap
launcher-command-unpin = Bu pini Favorilere taşı
launcher-command-unpin-synonyms = sabitlemeyi kaldır, pini kaldır, favori, unpin, remove pin, favorite
launcher-command-unpin-description = Pini kaldır ve sayfayı Favorilerde tut
launcher-command-add-favorite = Favorilere ekle
launcher-command-add-favorite-synonyms = yer imi, yıldız, favori, sayfayı kaydet, bookmark, star, favorite, save page
launcher-command-add-favorite-description = Sayfayı Favorilerinize kaydet
launcher-command-manage-favorites = Favorileri yönet
launcher-command-manage-favorites-synonyms = yer imleri, düzenle, favorileri düzenle, kitaplık, bookmarks, organize, library
launcher-command-manage-favorites-description = Birçok Favoriyi aynı anda taşı, yeniden adlandır ve sil
launcher-command-copy-address = Adresi kopyala
launcher-command-copy-address-synonyms = url, bağlantı, link, bağlantıyı kopyala, copy link
launcher-command-copy-address-description = Sayfanın adresini panoya kopyala
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Adres kopyalandı
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Adresler kopyalandı
launcher-command-copy-clean-address = Temiz adresi kopyala
launcher-command-copy-clean-address-synonyms = url, bağlantı, link, bağlantıyı kopyala, temiz bağlantı, temizle, takip, utm, copy link, clean link, strip, tracking
launcher-command-copy-clean-address-description = Sayfanın adresini takip parametreleri olmadan kopyala
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Temiz adres kopyalandı
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Temiz adresler kopyalandı
launcher-command-copy-markdown-link = Markdown bağlantısını kopyala
launcher-command-copy-markdown-link-synonyms = md, bağlantı, link, bağlantıyı kopyala, başlık, copy link, title
launcher-command-copy-markdown-link-description = Sayfanın başlığını ve adresini Markdown bağlantısı olarak kopyala
launcher-command-unload-tab = Bu sekmeyi uyut
launcher-command-unload-tab-synonyms = uyku, uyut, bellek, boşalt, askıya al, unload, memory, free up, suspend, discard
launcher-command-unload-tab-description = Sekmeye dönene kadar sekmenin belleğini boşalt
launcher-command-keep-tab-loaded = Bu sekmeyi uyanık tut
launcher-command-keep-tab-loaded-synonyms = yüklü tut, asla uyutma, uyanık, bellek, arka plan, keep loaded, never sleep, stay loaded, memory, background
launcher-command-keep-tab-loaded-description = { -brand-short-name } bu sekmeyi uyutmasın
launcher-command-let-tab-unload = Bu sekmenin uyumasına izin ver
launcher-command-let-tab-unload-synonyms = uyanık tut, yüklü tut, uyku, uyut, bellek, keep awake, keep loaded, sleep, memory, unload
launcher-command-let-tab-unload-description = { -brand-short-name } bellek kazanmak için bu sekmeyi uyutabilsin
launcher-command-duplicate = Sekmeyi çoğalt
launcher-command-duplicate-synonyms = sekmeyi kopyala, kopya, klon, sekme, copy tab, clone, tab
launcher-command-duplicate-description = Sayfanın ikinci bir kopyasını yeni sekmede aç
launcher-command-archive = Bu sekmeyi arşivle
launcher-command-archive-synonyms = arşiv, kaldır, pasif, sonra, put away, idle, later
launcher-command-archive-description = Sekmeyi Geçmiş › Arşivlenen sekmeler’e taşı
launcher-command-reopen-tab = Kapatılan sekmeyi yeniden aç
launcher-command-reopen-tab-synonyms = kapatmayı geri al, sekmeyi geri yükle, kapatılan sekme, undo close, restore tab, closed tab
launcher-command-reopen-tab-description = Son kapattığınız sekmeyi geri getir
launcher-command-mute = Sekmenin sesini kapat
launcher-command-mute-synonyms = ses, sessiz, sustur, sound, audio, silence, quiet, mute
launcher-command-mute-description = Sekmeden gelen sesi kapat
launcher-command-unmute = Sekmenin sesini aç
launcher-command-unmute-synonyms = ses, sound, audio, unmute
launcher-command-unmute-description = Sekmenin sesini yeniden aç
launcher-command-reader-view = Okuyucu Görünümü
launcher-command-reader-view-synonyms = okuma, makale, oku, reading, article, read, reader
launcher-command-reader-view-description = Makaleyi, sitenin çevresindeki diğer her şey olmadan göster
launcher-command-split-with = Şununla böl…
launcher-command-split-with-synonyms = döşe, yan yana, bölme, ayrık görünüm, split, tile, side by side, pane, split view
launcher-command-split-with-description = Sekmeyi bir Split’te başka bir sekmenin yanında göster
launcher-command-close-split = Split’i kapat
launcher-command-close-split-synonyms = ayır, bölmeyi kaldır, split’i bitir, separate, unsplit, end split
launcher-command-close-split-description = Split’i tek tek sekmelere ayır
launcher-command-swap-panes = Bölmeleri değiştir
launcher-command-swap-panes-synonyms = ters çevir, yer değiştir, split, reverse, flip, swap
launcher-command-swap-panes-description = Split’teki iki sekmenin yerlerini değiştir
launcher-command-toggle-panel = Workspace panelini göster veya gizle
launcher-command-toggle-panel-synonyms = kenar çubuğu, panel, workspace paneli, sekmeler, sidebar, workspace panel, tabs
launcher-command-toggle-panel-description = Pencerenin kenarındaki sekme listenizi göster veya gizle
launcher-command-enter-full-screen = Tam ekrana geç
launcher-command-enter-full-screen-synonyms = tam ekran, sunum, fullscreen, presentation
launcher-command-enter-full-screen-description = Pencereyle tüm ekranı doldur
launcher-command-exit-full-screen = Tam ekrandan çık
launcher-command-exit-full-screen-synonyms = tam ekran, çık, geri yükle, fullscreen, leave, restore
launcher-command-exit-full-screen-description = Pencereyi tam ekrandan eski boyutuna döndür
launcher-command-create-markup = Markup oluştur
launcher-command-create-markup-synonyms = markup, açıklama, işaretle, vurgu, vurgula, not, notlar, yorum, yapılacak, geri bildirim, annotate, mark up, callouts, highlight, note, notes, comment, to-do, todo, feedback
launcher-command-create-markup-description = Bu sayfada metin vurgula, yapılacaklar ve yorumlar iliştir
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Bağlantı Markup notlarıyla kopyalandı
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Bu sayfada paylaşılamayacak kadar çok not veya yanıt var
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name }, bir sayfadan en fazla { $notes } not ve { $replies } yanıt paylaşabilir.
launcher-command-exit-markup = Markup’tan çık
launcher-command-exit-markup-synonyms = markup, açıklama, işaretle, tamam, çık, annotate, mark up, done, leave
launcher-command-exit-markup-description = Bu sayfaya Markup eklemeyi bırak
launcher-command-enter-zero-g = Zero-G’ye geç
launcher-command-enter-zero-g-synonyms = zero g, zerog, yüzen adres çubuğu, sürükleyici, dikkat dağıtmayan, odak, cam, floating address bar, immersive, distraction free, focus, glass
launcher-command-enter-zero-g-description = Workspace panelini gizle ve adres çubuğunu sayfanın üzerinde yüzdür
launcher-command-exit-zero-g = Zero-G’den çık
launcher-command-exit-zero-g-synonyms = zero g, zerog, yüzen adres çubuğu, çık, geri yükle, araç çubuğu, floating address bar, leave, restore, toolbar
launcher-command-exit-zero-g-description = Araç çubuğunu ve Workspace panelini Zero-G’den önceki hâline döndür
launcher-command-site-privacy = Gizlilik ve güvenlik
launcher-command-site-privacy-synonyms = site, takip kodları, izinler, kalkan, korumalar, trackers, permissions, shield, protections
launcher-command-site-privacy-description = { -brand-short-name } tarayıcısının sitede neleri engellediğini gör ve sitenin korumalarını değiştir
launcher-command-site-settings = Site ayarları
launcher-command-site-settings-synonyms = izinler, kamera, mikrofon, konum, bildirimler, medya, otomatik oynatma, javascript, permissions, camera, microphone, location, notifications, media, autoplay
launcher-command-site-settings-description = Sitenin kamera ve konumunuz gibi nelere erişebileceğini seç
launcher-command-style-site = Bu siteye Colorshift uygula
launcher-command-style-site-synonyms = colorshift, stil, renkler, koyu mod, karanlık mod, yazı tipi, tema, görünüm, style, boost, colors, dark mode, font, theme, appearance
launcher-command-style-site-description = Sitenin renklerini ve yazı tiplerini değiştir
launcher-command-clear-site-data = Site verilerini temizle
launcher-command-clear-site-data-synonyms = çerezler, çıkış yap, siteyi unut, cookies, sign out, forget site
launcher-command-clear-site-data-description = Sitenin çerezlerini ve depoladığı verileri sil
launcher-command-block-javascript = JavaScript’i engelle
launcher-command-block-javascript-description = Sitede betiklerin çalışmasını durdur
launcher-command-allow-javascript = JavaScript’e izin ver
launcher-command-allow-javascript-description = Sitede betiklerin yeniden çalışmasına izin ver
launcher-command-javascript-synonyms = js, betikler, betik, scripts, javascript
launcher-command-give-back = Workspace’i geri ver
launcher-command-give-back-synonyms = ajan, kontrolü geri ver, agent, return control
launcher-command-give-back-description = Workspace’i, kontrolünü aldığınız ajana geri ver
launcher-command-agent-settings = Ajan erişimi ayarları
launcher-command-agent-settings-synonyms = ajanlar, ajan, mcp, eşleştirme, agents, pairing
launcher-command-agent-settings-description = Ajan erişimini aç, yapay zekâ uygulamalarını bağla ve eşleştirilmiş her ajanın neler yapabileceğini seç
launcher-command-settings-general = Genel ayarları
launcher-command-settings-general-description = { -brand-short-name } tarayıcısını varsayılan tarayıcınız yap, giriş sayfasını, dilleri ve performansı değiştir
launcher-command-settings-appearance = Görünüm ayarları
launcher-command-settings-appearance-description = Temayı, pencere düzenini, adres çubuğunu, yakınlaştırmayı, yazı tiplerini ve kontrastı değiştir
launcher-command-settings-tabs = Sekme ayarları
launcher-command-settings-tabs-description = Pasif sekmelerin ne zaman arşivleneceğini ve sekmeler arasında nasıl geçiş yaptığınızı değiştir
launcher-command-settings-links = Bağlantı ayarları
launcher-command-settings-links-description = Diğer uygulamalardan gelen ve sayfalardaki bağlantıların nerede açılacağını seç
launcher-command-settings-search = Arama ve Launcher ayarları
launcher-command-settings-search-description = Arama motorunuzu ve Launcher’ın neler önereceğini seç
launcher-command-settings-downloads = İndirme ayarları
launcher-command-settings-downloads-description = Dosyaların nereye kaydedileceğini ve her dosya türünü neyin açacağını seç
launcher-command-settings-privacy = Gizlilik ve koruma ayarları
launcher-command-settings-privacy-description = Reklam ve takip kodu engellemeyi, parmak izi korumasını ve güvenli bağlantıları değiştir
launcher-command-settings-history = Geçmiş ve veri ayarları
launcher-command-settings-history-description = { -brand-short-name } tarayıcısının neleri hatırlayacağını seç, çerezleri ve site verilerini temizle
launcher-command-settings-passwords = Parola ayarları
launcher-command-settings-passwords-description = Parola yöneticinizi seç ve güvenlik anahtarlarını yönet
launcher-command-settings-sites = Site ayarları (tüm siteler)
launcher-command-settings-sites-description = Her sitenin nelere erişebileceğini gör ve değiştir
launcher-command-settings-sync = Eşitleme ve cihaz ayarları
launcher-command-settings-sync-description = Workspace’lerinizi eşitle ve cihazlarınızı gör
launcher-command-settings-keyboard = Klavye kısayolu ayarları
launcher-command-settings-keyboard-description = { -brand-short-name } klavye kısayollarını gör ve değiştir
launcher-command-settings-synonyms = ayarlar, tercihler, seçenekler, preferences, options
launcher-command-downloads = İndirilenler
launcher-command-downloads-synonyms = dosyalar, indirilen, indirme, files, downloaded
launcher-command-downloads-description = İndirdiğiniz dosyaları gör
launcher-command-extensions = Uzantılar
launcher-command-extensions-synonyms = eklentiler, eklenti, add-ons, addons, plugins
launcher-command-extensions-description = Uzantılarınızı ekle, kaldır ve ayarla
launcher-command-new-peek = Yeni Peek penceresi
launcher-command-new-peek-synonyms = Peek, geçici, kullan at, throwaway, temporary
launcher-command-new-peek-description = Bir Workspace’te tutmayacağınız bir sayfa için boş bir Peek aç
launcher-command-private-window = Yeni gizli pencere
launcher-command-private-window-synonyms = gizli, gizli gezinti, incognito, private browsing
launcher-command-private-window-description = Pencereyi kapattığınızda geçmiş veya çerez bırakmadan gezin
launcher-command-print = Yazdır
launcher-command-print-synonyms = yazıcı, printer
launcher-command-print-description = Sayfayı bir yazıcıya gönder
launcher-command-save-pdf = PDF olarak kaydet
launcher-command-save-pdf-synonyms = pdf, dışa aktar, export
launcher-command-save-pdf-description = Baskı önizlemeyi, sayfayı PDF olarak kaydedecek şekilde aç
launcher-command-screenshot = Ekran görüntüsü al
launcher-command-screenshot-synonyms = yakala, ekran görüntüsü, capture, screen shot, screenshot
launcher-command-screenshot-description = Sayfanın tamamını veya bir bölümünü resim olarak yakala
launcher-command-translate = Metin çevir
launcher-command-translate-synonyms = dil, çeviri, language, translation
launcher-command-translate-description = Yazdığınız veya yapıştırdığınız metni çeviren bir sekme aç
launcher-command-clear-history = Geçmişi temizle
launcher-command-clear-history-synonyms = geçmişi sil, unut, önbellek, çerezler, delete history, forget, cache, cookies
launcher-command-clear-history-description = Hangi geçmişin, çerezlerin ve önbelleğin silineceğini seç
launcher-command-restart = { -brand-short-name } tarayıcısını yeniden başlat
launcher-command-restart-synonyms = yeniden başlat, yeniden aç, reboot, relaunch, restart
launcher-command-restart-description = { -brand-short-name } tarayıcısını kapatıp sekmelerinizle yeniden aç
launcher-command-inspect = Sayfayı denetle
launcher-command-inspect-synonyms = geliştirici araçları, denetçi, devtools, developer tools, inspector
launcher-command-inspect-description = Sayfada geliştirici araçlarını aç
launcher-command-view-source = Sayfa kaynağını göster
launcher-command-view-source-synonyms = kaynak, html, source
launcher-command-view-source-description = Sayfanın HTML’sini göster
launcher-command-color-picker = Renk seçici
launcher-command-color-picker-synonyms = renk, damlalık, color, colour, eyedropper
launcher-command-color-picker-description = Sayfanın herhangi bir yerinden bir renk seç
launcher-command-history = Geçmiş
launcher-command-history-synonyms = ziyaret edilen, eski sayfalar, arşiv, visited, past pages, archive
launcher-command-history-description = Ziyaret ettiğiniz sayfalarda ara

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Bir Workspace seçin
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Bir sekme seçin
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspace’ler
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Sekmeler
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Geçerli
launcher-choice-new-workspace = Yeni Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Yeni Workspace “{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Geri
    .title = Geri

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Aç
launcher-hint-search = Ara
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Yeni sekmede aç
launcher-hint-search-new-tab = Yeni sekmede ara
launcher-hint-switch-tab = Sekmeye geç
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Geç: { $workspace }
launcher-hint-pin = Pine git
launcher-hint-favorite = Favoriye git
launcher-hint-run = Çalıştır
launcher-hint-choose = Seç
launcher-hint-move-here = Buraya taşı
launcher-hint-split = Böl
launcher-hint-create = Oluştur
# On the answer card, which Enter copies.
launcher-hint-copy = Kopyala
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Kullan

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Seç
launcher-foot-open = Aç
launcher-foot-new-tab = Yeni sekme
launcher-foot-new-peek = Yeni Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Workspace’i yeni pencerede aç
launcher-foot-split = Böl
launcher-foot-split-with-tab = Bu sekmeyle böl
launcher-foot-remove = Kaldır
launcher-foot-runs-anywhere = Bu komutu her yerden çalıştırır
launcher-foot-no-shortcut = Kısayol yok
launcher-foot-opens-list = Bir liste açar
launcher-foot-back = Geri
launcher-foot-close = Kapat
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Diğer biçimler
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Son hesaplamalar

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Kopyala
    .aria-label = Yanıtı kopyala
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Kopyalandı
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Yanıtı güncellemek için işlemi tamamlayın

# The small labels of the answer's other forms.
launcher-answer-form-hex = Onaltılık
launcher-answer-form-binary = İkili
launcher-answer-form-fraction = Kesir
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Yuvarlanmış
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Bilimsel
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Hafta
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = İş günü

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Uzunluk
launcher-answer-kind-mass = Ağırlık
launcher-answer-kind-speed = Hız
launcher-answer-kind-angle = Açı
launcher-answer-kind-force = Kuvvet
launcher-answer-kind-temperature = Sıcaklık
launcher-answer-kind-timezone = Saat dilimi
launcher-answer-kind-data = Veri boyutu

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] gün
       *[other] gün
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } hafta
       *[other] { $weeks } hafta
    }, { $days ->
        [one] { $days } gün
       *[other] { $days } gün
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, { $agent } ajanının Workspace’inde
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Arayın, bir sekmeye gidin veya komut çalıştırın

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Launcher’ı aç
launcher-keys-new-tab = Yeni sekmede aç
launcher-keys-new-peek = Peek’te aç
launcher-keys-split = Bu sekmenin yanında bir Split’te aç

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = İpucu: Arama yapmak, sekme değiştirmek veya komut çalıştırmak için <kbd>{ $key }</kbd> tuşlarına basın.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Siz yazarken Launcher’ın neleri listeleyeceğini ve her birinden kaç satır göstereceğini seçin. Sırayı değiştirmek için bir satırı sürükleyin.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Satır sayısı: { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name }, yazdıklarınızı varsayılan arama motorunuza gönderir.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = { -brand-short-name } tarayıcısının yapabildiği şeyler, örneğin “Yeni Workspace” veya “Temiz adresi kopyala”.
# The switch under Search suggestions.
launcher-settings-private = Arama önerilerini gizli pencerelerde de göster
