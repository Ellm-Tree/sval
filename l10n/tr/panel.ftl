# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Workspace panel: its tree of groups and tabs, the pins row, the
### Workspace switcher and strip, their menus and dialogs, the footer's
### media card and sync indicator, and what Settings says about sync.

## The panel's own controls

panel-new-tab-button = Yeni sekme
panel-new-group-button = Yeni grup
panel-favorites-button = Favoriler
# The last entry of the menu the Favorites button opens.
panel-favorites-manage = Favorileri yönet…
panel-feedback-button = Geri bildirim gönder
# The name of the edge that is dragged to make the panel wider or narrower.
panel-resize-label = Paneli yeniden boyutlandır
# The name of the tree of groups and tabs.
#   $name (String) - The name of the Workspace the tree shows.
panel-tree-label = { $name } sekmeleri
panel-tree-label-no-workspace = Sekmeler

## What stands where a name would, for a thing with no name

panel-untitled-workspace = Adsız Workspace
panel-untitled-group = Adsız grup
# The name of a tab that shows a blank page.
panel-new-tab-name = Yeni sekme

## The button that names the Workspace the window shows and opens the list
## of Workspaces.
## Variables:
##   $name (String) - The Workspace's name.
##   $agent (String) - The name of the AI app's agent that works in it.

# Shown before the first Workspace is made.
panel-switcher-no-workspace = Henüz Workspace yok
# A mark beside the name of an isolated Workspace.
panel-switcher-isolated = Yalıtılmış
panel-switcher-label = Geçerli Workspace: { $name }
panel-switcher-label-agent = Geçerli Workspace: { $name }, kontrol eden: { $agent }

## A Workspace in a list of Workspaces: what its marks mean, in its tooltip
## and to a screen reader, and the headings of the list's parts.

panel-workspace-isolated = Yalıtılmış: Buradaki siteler diğer Workspace’lerdeki oturumları göremez
# A Workspace an AI app's agent works in.
panel-workspace-agent = Ajan Workspace’i
panel-workspace-elsewhere = Bu Workspace başka bir pencerede gösteriliyor
# Two of the statements above, or a tab count and one of them, said together.
#   $first, $second (String) - The two statements.
panel-workspace-described-both = { $first }. { $second }
# How many tabs a Workspace on another device holds.
#   $count (Number) - How many tabs.
panel-workspace-tab-count =
    { $count ->
        [one] { $count } sekme
       *[other] { $count } sekme
    }
panel-workspaces-agents-caption = Ajan Workspace’leri
# The Workspaces of the user's other devices.
panel-workspaces-devices-caption = Cihaz Workspace’leri
# When an agent last used its Workspace, in place of a time such as
# "5 minutes ago".
panel-agent-used-just-now = az önce
# An agent's Workspace in its app's menu: its task, then the folder its
# session ran in, the model, and when a session last used it, as in "Fix the
# build · notes · 5 minutes ago". This adds one of those at a time.
#   $label (String) - The entry's words so far.
#   $part (String) - The next of them.
panel-agent-entry-join = { $label } · { $part }

## The menu of one Workspace, and the entries of the list of Workspaces.
## Variables:
##   $agent (String) - The name of the AI app's agent.

panel-workspace-new = Yeni Workspace…
panel-workspace-open-in-new-window = Yeni pencerede aç
# The two ways to Open in New Window, shown beside it where a menu shows a
# shortcut.
#   $shortcut (String) - A key combination.
#   $click (String) - A click with a key held.
panel-workspace-open-keys = { $shortcut } veya { $click }
panel-workspace-stop-agent = Ajanı durdur
panel-workspace-resume-agent = Ajanı devam ettir
panel-workspace-permissions = İzinler…
panel-workspace-agent-permissions = { $agent } izinleri…
panel-workspace-edit = Düzenle…
panel-workspace-isolate = Workspace’i yalıt…
panel-workspace-share = Workspace’in yalıtımını kaldır…
panel-workspace-delete = Workspace’i sil…

## The Workspace strip: the row of Workspaces that can stand in for the
## switcher.
## Variables:
##   $app (String) - An AI app's name.
##   $count (Number) - How many Workspaces the app's agents have.

# The name of the row of Workspaces.
panel-strip-label = Workspace’ler
# The heading over the strip.
panel-strip-heading = Workspace’ler
panel-strip-new-workspace = Yeni Workspace…
panel-strip-show = Şeridi göster
panel-strip-hide = Şeridi gizle
# One item that stands for all of an AI app's Workspaces.
panel-strip-agent-app-label =
    { $count ->
        [one] { $app }, { $count } Workspace
       *[other] { $app }, { $count } Workspace
    }
panel-strip-names-all = Her Workspace’in adını göster
panel-strip-names-none = Workspace adlarını gizle
# A submenu that holds the two entries below.
panel-strip-names-show = Workspace adlarını göster
panel-strip-names-show-all = Her Workspace’te
panel-strip-names-show-current = Geçerli Workspace’te

## The menu of a row of the tree: a tab, a group, a split or an item of a
## Satellite Feed. A Satellite Feed is a group that a service fills with
## items. A split shows several pages side by side, each in a pane.

panel-row-refresh = Yenile
panel-row-show-hidden = Gizli öğeleri göster
panel-row-open-feed-site = Web sitesini aç
panel-row-back-to-item = Asıl sayfaya git
panel-row-open-in-new-tab = Yeni sekmede aç
panel-row-mark-unread = Okunmadı olarak işaretle
panel-row-add-tab = Yeni sekme
panel-row-add-group = Yeni grup
panel-row-rename = Yeniden adlandır
# Removes the name the user gave a tab.
panel-row-clear-label = Adı kaldır
panel-row-edit = Düzenle…
panel-row-duplicate = Çoğalt
panel-row-copy-markdown-link = Markdown bağlantısını kopyala
panel-row-copy-clean-address = Temiz adresi kopyala
panel-row-pin = Sabitle
panel-row-pin-here = Bu Workspace’e sabitle
panel-row-favorite-add = Favorilere ekle
panel-row-favorite-remove = Favorilerden kaldır
panel-row-move-group-to-favorites = Grubu Favorilere taşı
panel-row-move-before = Yukarı taşı
panel-row-move-after = Aşağı taşı
# A submenu that lists groups.
panel-row-move-to-group = Gruba taşı
# In the Move to Group submenu: out of every group.
panel-row-no-group = Grup yok
# In the Move to Group submenu: into a group made for the tabs.
panel-row-new-group-named = Yeni grup…
# Said by a screen reader after a group in the Move to Group submenu.
#   $name (String) - The name of the group that holds the group.
panel-row-in-group = { $name } içinde
panel-row-group-selection = Seçilenlerle yeni grup
# A submenu that lists Workspaces.
panel-row-move-to-workspace = Workspace’e taşı
# Peek is the small window a link from another app opens in.
panel-row-move-to-peek = Peek’e taşı
panel-row-create-split = Split oluştur…
# A submenu that lists splits.
panel-row-add-to-split = Split’e ekle
panel-row-add-tab-to-split = Split’e sekme ekle…
# Takes a split apart into tabs.
panel-row-separate = Ayır
panel-row-move-pane-left = Bölmeyi sola taşı
panel-row-move-pane-right = Bölmeyi sağa taşı
panel-row-rename-split = Split’i yeniden adlandır…
panel-row-unload = Uyut
panel-row-keep-loaded = Uyanık tut
panel-row-never-archive = Asla arşivleme
panel-row-isolate-tab = Sekmeyi yalıt…
panel-row-share-tab = Sekmenin yalıtımını kaldır…
panel-row-archive-tab = Sekmeyi arşivle
panel-row-archive-split = Split’i arşivle
panel-row-archive-tabs = Sekmeleri arşivle
panel-row-close = Kapat
# Closes every page of a split.
panel-row-close-all = Tümünü kapat
# Closes both pages of a split of two.
panel-row-close-both = İkisini de kapat
panel-row-reopen-tab = Son kapatılan sekmeyi yeniden aç
panel-row-delete-group = Grubu sil…
panel-row-delete-workspace = Workspace’i sil…

## The menu bar's Tab menu, where its label differs from the row menu's

panel-tab-menu-duplicate = Sekmeyi çoğalt
panel-tab-menu-rename = Sekmeyi yeniden adlandır…
panel-tab-menu-clear-label = Sekme adını kaldır
panel-tab-menu-pin = Sekmeyi sabitle
panel-tab-menu-move-pin-to-favorites = Pini Favorilere taşı
panel-tab-menu-unpin = Sabitlemeyi kaldır
panel-tab-menu-pin-here = Sekmeyi bu Workspace’e sabitle
panel-tab-menu-move-before = Sekmeyi yukarı taşı
panel-tab-menu-move-after = Sekmeyi aşağı taşı
panel-tab-menu-unload = Sekmeyi uyut
panel-tab-menu-keep-loaded = Sekmeyi uyanık tut

## A row of the tree: its buttons' tooltips, and what a screen reader says
## after the row's name. Each of the "described" messages is one item of a
## list that is joined with commas.
## Variables:
##   $shortcut (String) - The key that closes the tab.
##   $agent (String) - The name of the AI app's agent.
##   $count (Number) - How many unread items, or tabs.

panel-row-refresh-tooltip = Yenile
panel-row-back-to-item-tooltip = Asıl sayfaya git
panel-row-new-tab-tooltip = Yeni sekme
panel-row-close-tab-tooltip = Sekmeyi kapat ({ $shortcut })
panel-row-isolated-tooltip = Yalıtılmış: Bu sekmedeki siteler diğer oturumlarınızı göremez
# A tab that { -brand-short-name } will not open on this device.
panel-row-unopenable = Bu cihazda açılamaz
panel-row-described-not-loaded = yüklenmedi
panel-row-described-isolated = yalıtılmış
panel-row-described-unread = okunmadı
panel-row-described-you-control = bu Workspace’i siz kontrol ediyorsunuz
panel-row-described-agent-controls = kontrol eden: { $agent }
panel-row-described-feed = Satellite Feed
panel-row-described-group = grup
panel-row-described-unread-count = { $count } okunmamış
# How many tabs a collapsed group holds.
panel-row-described-tabs =
    { $count ->
        [one] { $count } sekme
       *[other] { $count } sekme
    }
# A collapsed group that still shows the tab the window shows.
panel-row-described-shows-selection = yalnızca seçili sekme gösteriliyor
# Joins the phrases above that apply to a row, one at a time, as in "group,
# red, 3 tabs".
#   $described (String) - The phrases so far.
#   $part (String) - The next phrase.
panel-row-described-join = { $described }, { $part }

## A split's row.
## Variables:
##   $titles (String) - The titles of the split's pages, joined with commas.

# The name of a split that the user gave no name.
panel-split-label = Split görünümü: { $titles }
# A pane that waits for the user to choose its page.
panel-split-pane-choose = Bir sayfa seçin
panel-split-pane-choose-tooltip = Yeni bölme: Bir sayfa seçin

## A Satellite Feed's status line under its row.
## Variables:
##   $ago (String) - A length of time, such as "40 minutes ago".

panel-feed-signed-out = Oturum kapalı
panel-feed-offline = Bağlanılamıyor
panel-feed-service-error = Hizmet hatası
# The same three as items of a row's "described" list.
panel-feed-signed-out-described = oturum kapalı
panel-feed-offline-described = bağlanılamıyor
panel-feed-service-error-described = hizmet hatası
panel-feed-sign-in = Giriş yap
panel-feed-try-again = Yeniden dene
panel-feed-updated = Güncellendi: { $ago }.
panel-feed-updated-just-now = Bir dakikadan kısa süre önce güncellendi.
panel-feed-site-sign-in = Öğelerini açmak için bu web sitesine giriş yapın.
# A feed of a site's posts that has none.
panel-feed-empty-rss = Gönderi yok
# Any other feed with no items.
panel-feed-empty = Hepsi tamam

## What is drawn on a row while something is dragged over it, and beside
## what is dragged.
## Variables:
##   $count (Number) - How many pages a split can hold, or how many tabs
##     are dragged.

panel-drop-new-group = Yeni grup
panel-drop-create-split = Split oluştur
panel-drop-join-split = Split’e kat
panel-drop-merge-splits = Split’leri birleştir
# The split under the pointer is full.
panel-drop-split-full = En fazla { $count } sayfa
panel-drag-tab-count =
    { $count ->
        [one] { $count } sekme
       *[other] { $count } sekme
    }

## Media: the button on a row whose tab plays, its menu entries, and the
## footer's card for what plays in another tab.
## Variables:
##   $name (String) - What plays, such as a song's title.
##   $count (Number) - How many more tabs play than the tooltip names.
##   $place (String) - Where it plays: panel-media-in-workspace, or a site.
##   $workspace (String) - A Workspace's name.
##   $position, $length (String) - Times, such as "1:05".

panel-media-pause = Medyayı duraklat
panel-media-play = Medyayı oynat
panel-media-mute = Sesi kapat
panel-media-unmute = Sesi aç
panel-media-pause-named = Duraklat: { $name }
panel-media-play-named = Oynat: { $name }
panel-media-mute-named = Sesi kapat: { $name }
panel-media-unmute-named = Sesi aç: { $name }
# The last line of a tooltip that names three of the tabs.
panel-media-more = ve { $count } sekme daha
# The card's name.
panel-media-card-label = Şimdi oynatılıyor
panel-media-go-to-tab = Sekmeye git
panel-media-go-to-tab-named = Sekmeye git: { $name }, { $place }
panel-media-in-workspace = { $workspace } içinde
# The name of the slider that shows how far the media has played.
panel-media-position-label = Konum
panel-media-position-value = { $position } / { $length }
panel-media-picture-in-picture = Görüntü içinde görüntü modunda izle
panel-media-toggle-pause = Duraklat
panel-media-toggle-play = Oynat
panel-media-previous = Önceki parça
panel-media-next = Sonraki parça
panel-media-stop = Durdur

## The pins row: its tiles, pin folders and their menus.
## Variables:
##   $name (String) - A pin's or a pin folder's name.
##   $count (Number) - How many pins the row has no room to show.
##   $description (String) - What a screen reader already says of the pin.

# The row's name.
panel-pins-label = Pinler
# Shown in the row while a tab is dragged over it.
panel-pins-drop = Sabitlemek için bırakın
panel-pins-untitled = Adsız pin
# The name a new pin folder starts with.
panel-pins-untitled-folder = Adsız pin klasörü
# The tile that stands for the pins the row has no room to show.
panel-pins-more =
    { $count ->
        [one] { $count } pin daha
       *[other] { $count } pin daha
    }
# A button on a pin that shows a page other than the one it saved, and the
# button that goes back to the pin folder above.
panel-pins-back-to = Geri: { $name }
panel-pins-back-to-saved-page = Kayıtlı sayfaya dön
# Said by a screen reader of a pin that keeps its own sign-ins.
panel-pins-isolated = yalıtılmış
panel-pins-described-isolated = { $description }, yalıtılmış
panel-pins-new-folder = Yeni pin klasörü…
panel-pins-menu-reset = Kayıtlı sayfaya dön
panel-pins-menu-save-current = Geçerli sayfayı bu pin olarak kaydet
panel-pins-menu-rename = Yeniden adlandır…
panel-pins-menu-edit-address = Adresi düzenle…
panel-pins-menu-duplicate = Çoğalt
panel-pins-menu-copy-markdown-link = Markdown bağlantısını kopyala
# A submenu that lists Workspaces, each with a checkbox.
panel-pins-show-pin-in = Pini şurada göster
panel-pins-show-folder-in = Klasörü şurada göster
panel-pins-show-in-all = Tümünü seç
panel-pins-show-in-none = Seçimi kaldır
# A submenu that lists pin folders.
panel-pins-menu-move-to-folder = Pin klasörüne taşı
panel-pins-menu-unload = Uyut
panel-pins-menu-keep-loaded = Uyanık tut
panel-pins-menu-close-page = Sayfayı kapat (pin kalsın)
# Moves a pin folder's pins out into the row.
panel-pins-menu-move-contents = İçindekileri satıra taşı
panel-pins-menu-unpin = Sabitlemeyi kaldır
panel-pins-menu-move-to-favorites = Favorilere taşı
panel-pins-menu-delete = Sil
# The dialog that opens when one pin is dropped on another.
panel-pins-create-folder-title = Pin klasörü oluştur
panel-pins-create-folder-name = Ad
panel-pins-create-folder-confirm = Oluştur
# The three below are shown with an Undo button.
panel-pins-deleted = “{ $name }” pini silindi
panel-pins-moved-to-favorites = “{ $name }” Favorilere taşındı
panel-pins-unpinned = “{ $name }” sabitlemesi kaldırıldı

## The tab switcher: the row of recent tabs that Control+Tab shows, and the
## keys listed under it. Each key is drawn before what it does.
## Variables:
##   $workspace (String) - The name of the Workspace the window shows.

panel-tab-switcher-heading = { $workspace } içindeki son sekmeler
panel-tab-switcher-heading-no-workspace = Son sekmeler
panel-tab-switcher-next = Sonraki
panel-tab-switcher-previous = Önceki
panel-tab-switcher-browse = Gezin
# Letting go of the Control key switches to the tab, as in "Release ⌃
# Switch".
#   $key - The Control key, drawn as a key cap. The key cap can stand
#     anywhere in the message, at either end included.
panel-tab-switcher-release-to-switch = Geçmek için { $key } tuşunu bırakın
panel-tab-switcher-switch = Geç
panel-tab-switcher-cancel = Vazgeç
panel-tab-switcher-close-tab = Sekmeyi kapat
panel-tab-switcher-close-both = İkisini de kapat
panel-tab-switcher-close-all = Tümünü kapat
# Said by a screen reader of a tab that is a pin's page.
panel-tab-switcher-pin = Pin

## The message shown with an Undo button after something is closed, deleted
## or moved.
## Variables:
##   $name (String) - The group's or the Workspace's name.
##   $count (Number) - How many tabs were closed.

panel-undo-closed-tabs =
    { $count ->
        [one] { $count } sekme kapatıldı
       *[other] { $count } sekme kapatıldı
    }
panel-undo-closed-isolated-tab = Yalıtılmış bir sekme kapatıldı
panel-undo-closed-typed-page = Yazı yazdığınız bir sayfa kapatıldı
panel-undo-closed-split = Bir Split kapatıldı
panel-undo-deleted-group = “{ $name }” grubu silindi
panel-undo-moved-group-to-favorites = “{ $name }” grubu Favorilere taşındı
panel-undo-pinned-group = “{ $name }” grubu sabitlendi
panel-undo-deleted-workspace = “{ $name }” Workspace’i silindi

## The dialogs that rename a tab, a group, a Workspace or a split

panel-rename-title-workspace = Workspace’i yeniden adlandır
panel-rename-title-group = Grubu yeniden adlandır
panel-rename-tab-title = Sekmeyi yeniden adlandır
panel-rename-tab-body = Adı olmayan bir sekme, sayfasının başlığını gösterir.
panel-rename-split-title = Split’i yeniden adlandır
panel-rename-split-body = Adı olmayan bir Split, sayfalarının başlıklarını gösterir.
# The label of a name's text field.
panel-name-field = Ad
panel-rename-confirm = Yeniden adlandır

## The dialog that makes or edits a Workspace, a group or a Satellite Feed:
## a name, an emoji and a color.
## Variables:
##   $choice (String) - The choice made in Settings, such as "7 Days" or
##     "Never".
##   $extension (String) - An extension's name.

panel-new-workspace-title = Yeni Workspace
panel-new-group-title = Yeni grup
panel-new-feed-title = Yeni Satellite Feed
panel-edit-title-workspace = Workspace’i düzenle
panel-edit-title-group = Grubu düzenle
panel-edit-title-tab = Sekmeyi düzenle
panel-edit-feed-title = Satellite Feed’i düzenle
panel-container-create = Oluştur
panel-container-save = Kaydet
panel-container-cancel = Vazgeç
# The checkbox that gives a new Workspace its own sign-ins, and the line
# under it.
panel-form-isolate = Bu Workspace’i yalıt
panel-form-isolate-note = Bu Workspace’teki sitelerin kendi oturumları olur ve siteler diğer Workspace’lerdeki oturumlarınızı göremez.
# The name of the menu that chooses when the Workspace's idle tabs are
# archived.
panel-form-archive-label = Pasif sekmeleri arşivle
panel-form-emoji = Emoji
# On the Emoji button while no emoji is chosen.
panel-form-emoji-add = Ekle…
panel-form-name-empty = Ad boş olamaz.
panel-edit-agent-color-locked = Ajan Workspace’leri kendi renklerini korur.
# A choice of when the Workspace's idle tabs are archived: as Settings says.
panel-archive-use-default = Varsayılanı kullan ({ $choice })
panel-form-colors-overridden = { $extension } bu renkleri geçersiz kılıyor. Saydamlık yine de uygulanır.
panel-form-color-overridden = { $extension } bu rengi geçersiz kılıyor.
panel-form-look-not-saved = Renk veya emoji kaydedilemedi.
panel-form-not-saved = Değişiklikleriniz kaydedilemedi.
panel-delete-workspace-confirm = Workspace’i sil

## The color section of that dialog.
## Variables:
##   $color (String) - A color's name, such as "Red".
##   $hue (Number) - A hue in degrees.
##   $intensity, $percent (Number) - A percentage.

# The section's name.
panel-color-label = Renk
panel-color-default = { -brand-short-name } varsayılanı
panel-color-custom = Özel renk
panel-color-white = Beyaz
# A color's dark and light swatches.
panel-color-preset-dark = { $color }, koyu
panel-color-preset-light = { $color }, açık
# The name of the wheel that picks a custom color.
panel-color-wheel-label = Ton ve yoğunluk
panel-color-wheel-value = ton { $hue }°, yoğunluk %{ $intensity }
# The name of the ring that turns a gradient.
panel-color-angle-label = Gradyan açısı
panel-color-gradient = Gradyan
# The gradient's two colors, on the buttons that choose which one to edit.
panel-color-start = Başlangıç
panel-color-end = Bitiş
panel-color-start-label = Başlangıç rengi
panel-color-end-label = Bitiş rengi
panel-color-add-end = Bitiş rengi ekle
panel-color-remove-end = Bitiş rengini kaldır
# A slider that makes the color lighter or darker.
panel-color-shade = Gölge
# The Shade slider's value.
panel-color-shade-dark = Koyu %{ $percent }
panel-color-shade-light = Açık %{ $percent }
panel-color-transparency = Saydamlık
# The Transparency slider's value.
panel-color-transparency-value = %{ $percent }
# Omarchy is the name of a Linux system.
panel-color-desktop-theme = Omarchy temanızdan başla
# A link after the line that says why Transparency is off.
panel-color-change-in-settings = Ayarlar’da değiştir

## What choosing a sync folder answers, in Settings and in first run.

panel-folder-not-ready = { -brand-short-name } henüz hazır değil. Klasör değişmedi.
panel-folder-key-not-saved = { -brand-short-name } bu cihaza eşitleme anahtarı kaydedemedi. Eşitleme klasörü değişmedi.
panel-folder-key-found = { -brand-short-name }, önceki bir kurulumdan kalan eşitleme anahtarınızı buldu. Workspace’leriniz yeniden eşitleniyor.
panel-folder-not-found = { -brand-short-name } klasörü bulamıyor. Klasör bir sürücüde duruyorsa sürücüyü bağlayın.
panel-folder-not-reached = { -brand-short-name } klasöre ulaşamıyor. Klasöre ulaşılabildiğinde { -brand-short-name } eşitleme yapar.

## The dialog that confirms starting over with a new sync key, and what
## restoring from a backup key answers.

panel-start-over-title = Yeni bir eşitleme anahtarıyla baştan başlansın mı?
panel-start-over-body = { -brand-short-name } bu cihaz için yeni bir eşitleme anahtarı oluşturur. Diğer cihazlar, siz her birini yeniden ekleyene kadar eşitleme yapmaz. Eski eşitleme anahtarı hâlâ bu cihazdaysa { -brand-short-name }, eski eşitleme anahtarının dosyalarını eşitleme klasöründen siler.
panel-start-over-confirm = Baştan başla
panel-restore-not-a-key = Bu metin bir yedek anahtarı değil. Yedek anahtarını kontrol edin.
panel-restore-no-folder = Önce eşitleme klasörünü seçin.
panel-restore-unreachable = { -brand-short-name } eşitleme klasörüne ulaşamıyor. Eşitleme klasörüne ulaşılabildiğinde yeniden deneyin.
panel-restore-mismatch = Yedek anahtarı eşitleme klasöründeki Workspace’lerle eşleşmiyor.
panel-restore-done = Workspace’leriniz geri yüklendi ve eşitleniyor.

## An AI app's agent, by name

# Stands where an agent's name would, for an agent that gave none.
panel-agent-unnamed = Bir ajan
# An agent that runs on another of the user's devices.
#   $agent (String) - The agent's name.
#   $device (String) - The other device's name.
panel-agent-on-device = { $agent } · { $device }

## The dialog that confirms Delete Workspace.
## Variables:
##   $name (String) - The Workspace's name.
##   $count (Number) - How many tabs, or groups, the Workspace holds.

panel-delete-workspace-title = “{ $name }” Workspace’i silinsin mi?
panel-delete-workspace-body-tabs =
    { $count ->
        [one] Workspace’in içindeki { $count } sekme de kapanacak.
       *[other] Workspace’in içindeki { $count } sekme de kapanacak.
    }
# Shown for a Workspace that holds groups and no tabs.
panel-delete-workspace-body-groups =
    { $count ->
        [one] Workspace’in içindeki { $count } grup da kapanacak.
       *[other] Workspace’in içindeki { $count } grup da kapanacak.
    }

## The dialogs that confirm isolating a Workspace or a tab, and stopping.
## An isolated Workspace or tab keeps its own sign-ins.
## Variables:
##   $name (String) - The Workspace's name.
##   $site (String) - The tab's site, such as "example.com".

panel-isolate-workspace-title = “{ $name }” Workspace’i yalıtılsın mı?
panel-isolate-workspace-body = Workspace’teki siteler diğer Workspace’lerdeki oturumlarınızı göremez. Workspace’teki her sekme yeniden yüklenir ve burada kullandığınız sitelere yeniden giriş yapmanız gerekir.
panel-isolate-workspace-confirm = Workspace’i yalıt
panel-share-workspace-title = “{ $name }” Workspace’inin yalıtımı kaldırılsın mı?
panel-share-workspace-body = Workspace’in sekmeleri oturumları diğer Workspace’lerinizle paylaşır. Workspace’teki her sekme yeniden yüklenir ve yalnızca burada tutulan oturumlar ve site verileri silinir.
panel-share-workspace-confirm = Yalıtımı kaldır
panel-isolate-tab-title = Bu sekme yalıtılsın mı?
panel-isolate-tab-body = Yalıtılmış bir sekme oturumları Workspace’ten ayrı tutar.
panel-isolate-tab-confirm = Yalıt
# The name of the three choices below.
panel-isolate-tab-sign-ins = { $site } oturumları
panel-isolate-tab-sign-ins-move = { $site } oturumlarını sekmeye taşı
panel-isolate-tab-sign-ins-copy = { $site } oturumlarını sekmeye kopyala
panel-isolate-tab-sign-ins-signed-out = { $site } oturumu kapalı olarak başla
panel-share-tab-title = Bu sekmenin yalıtımı kaldırılsın mı?
panel-share-tab-body = Sekme Workspace’inizin oturumlarıyla yeniden yüklenir, { -brand-short-name } de sekmenin kendi oturumlarını ve site verilerini siler.
panel-share-tab-confirm = Yalıtımı kaldır

## The dialog that confirms moving tabs to a Workspace with other sign-ins.
## Variables:
##   $name (String) - The name of the Workspace the tabs move to.
##   $count (Number) - How many tabs move.

panel-move-across-title =
    { $count ->
        [one] Bu sekme “{ $name }” Workspace’ine taşınsın mı?
       *[other] { $count } sekme “{ $name }” Workspace’ine taşınsın mı?
    }
panel-move-across-confirm =
    { $count ->
        [one] Taşı
       *[other] Sekmeleri taşı
    }
# The tabs move into an Isolated Workspace.
panel-move-across-body-into-isolated =
    { $count ->
        [one] “{ $name }” yalıtılmış bir Workspace’tir. Buradaki siteler diğer Workspace’lerinizdeki oturumları göremez. Sekme “{ $name }” içinde yeniden yüklenir ve yeniden giriş yapmanız gerekebilir.
       *[other] “{ $name }” yalıtılmış bir Workspace’tir. Buradaki siteler diğer Workspace’lerinizdeki oturumları göremez. Sekmeler “{ $name }” içinde yeniden yüklenir ve yeniden giriş yapmanız gerekebilir.
    }
# The tabs move out of an Isolated Workspace.
panel-move-across-body-from-isolated =
    { $count ->
        [one] Bu sekme yalıtılmış bir Workspace’ten çıkıyor ve “{ $name }” içinde sizin oturumlarınızla yeniden yükleniyor. Yeniden giriş yapmanız gerekebilir.
       *[other] { $count } sekme yalıtılmış bir Workspace’ten çıkıyor ve “{ $name }” içinde sizin oturumlarınızla yeniden yükleniyor. Yeniden giriş yapmanız gerekebilir.
    }
panel-move-across-body-separate =
    { $count ->
        [one] Bu sekme, oturumları ayrı olan “{ $name }” Workspace’inde yeniden yüklenir. Yeniden giriş yapmanız gerekebilir.
       *[other] { $count } sekme, oturumları ayrı olan “{ $name }” Workspace’inde yeniden yüklenir. Yeniden giriş yapmanız gerekebilir.
    }

## The dialog that confirms handing tabs to an AI app's agent.
## Variables:
##   $agent (String) - The agent's name.
##   $count (Number) - How many tabs are handed over.

panel-hand-over-title =
    { $count ->
        [one] Bu sekme { $agent } ajanına devredilsin mi?
       *[other] { $count } sekme { $agent } ajanına devredilsin mi?
    }
panel-hand-over-body =
    { $count ->
        [one] { $agent } sekmeyi okuyabilir ve sekmede işlem yapabilir.
       *[other] { $agent } sekmeleri okuyabilir ve sekmelerde işlem yapabilir.
    }
panel-hand-over-warning-kept =
    { $count ->
        [one] Sekme oturumlarınızı korur, bu yüzden { $agent } oturumlarınızı kullanabilir.
       *[other] Sekmeler oturumlarınızı korur, bu yüzden { $agent } oturumlarınızı kullanabilir.
    }
panel-hand-over-warning-separate =
    { $count ->
        [one] Sekme, oturumları ayrı olan bir Workspace’te yeniden yüklenir, bu yüzden { $agent } sizin oturumlarınızı kullanamaz.
       *[other] Sekmeler, oturumları ayrı olan bir Workspace’te yeniden yüklenir, bu yüzden { $agent } sizin oturumlarınızı kullanamaz.
    }
panel-hand-over-warning-shared =
    { $count ->
        [one] Sekme oturumlarınızla yeniden yüklenir, bu yüzden { $agent } oturumlarınızı kullanabilir.
       *[other] Sekmeler oturumlarınızla yeniden yüklenir, bu yüzden { $agent } oturumlarınızı kullanabilir.
    }
panel-hand-over-confirm = Devret
# A checkbox.
panel-hand-over-include-history =
    { $count ->
        [one] Bu sekmede daha önce ziyaret ettiğiniz sayfaları da dahil et
       *[other] Bu sekmelerde daha önce ziyaret ettiğiniz sayfaları da dahil et
    }
# A checkbox. Markup Notes is a feature's name.
panel-hand-over-allow-notes =
    { $count ->
        [one] { $agent } bu sayfanın sitesinde Markup notlarını okuyabilsin ve ekleyebilsin
       *[other] { $agent } bu sayfaların sitelerinde Markup notlarını okuyabilsin ve ekleyebilsin
    }

## The dialog that Delete Group opens for a group with something in it. Its
## two buttons keep or remove what the group holds.
## Variables:
##   $name (String) - The group's name.
##   $count (Number) - How many tabs, or groups, the group holds.
##   $tabs, $groups (Number) - Both counts, for a group that holds both.

panel-delete-group-title = “{ $name }” silinsin mi?
panel-delete-group-body-tabs =
    { $count ->
        [one] İçindeki sekmeyi tutun veya kapatın.
       *[other] İçindeki { $count } sekmeyi tutun veya kapatın.
    }
panel-delete-group-keep-tabs =
    { $count ->
        [one] Sekmeyi tut
       *[other] Sekmeleri tut
    }
panel-delete-group-close-tabs =
    { $count ->
        [one] Sekmeyi kapat
       *[other] Sekmeleri kapat
    }
panel-delete-group-body-groups =
    { $count ->
        [one] İçindeki grubu tutun veya silin.
       *[other] İçindeki { $count } grubu tutun veya silin.
    }
panel-delete-group-keep-groups =
    { $count ->
        [one] Grubu tut
       *[other] Grupları tut
    }
panel-delete-group-delete-groups =
    { $count ->
        [one] Grubu sil
       *[other] Grupları sil
    }
panel-delete-group-body-both =
    { $tabs ->
        [one]
            { $groups ->
                [one] İçindeki { $tabs } sekmeyi ve { $groups } grubu tutun veya silin.
               *[other] İçindeki { $tabs } sekmeyi ve { $groups } grubu tutun veya silin.
            }
       *[other]
            { $groups ->
                [one] İçindeki { $tabs } sekmeyi ve { $groups } grubu tutun veya silin.
               *[other] İçindeki { $tabs } sekmeyi ve { $groups } grubu tutun veya silin.
            }
    }
panel-delete-group-keep-all = Tümünü tut
panel-delete-group-delete-all = Tümünü sil

## The line Settings and the folder picker show after this device joins the
## user's other devices, sets up sync again or restores from a backup, and
## the button beside the line.
## Variables:
##   $verb (String) - What was tried: "Join", "Setup" or "Restore".
##   $reason (String) - One of the panel-pairing-reason messages below.
##   $platform (String) - "macosx", "win" or another system's name.

panel-pairing-joined = Bu cihaz diğer cihazlarınızla eşitleme yapıyor.
panel-pairing-failed =
    { $verb ->
        [Setup] Kurulum başarısız: { $reason }
        [Restore] Geri yükleme başarısız: { $reason }
       *[Join] Katılma başarısız: { $reason }
    }
panel-pairing-reason-folder = { -brand-short-name } eşitleme klasörünüze ulaşamıyor.
panel-pairing-reason-key-store =
    { $platform ->
        [macosx] { -brand-short-name } için Anahtar Zinciri erişimi gerekiyor.
        [win] { -brand-short-name } için Windows Kimlik Bilgileri Yöneticisi erişimi gerekiyor.
       *[other] { -brand-short-name } için anahtarlığınız gerekiyor.
    }
panel-pairing-reason-key-sealed = { -brand-short-name } bu cihazda kayıtlı eşitleme anahtarının kilidini açamıyor.
# Follows the colon of panel-pairing-failed in the same sentence.
panel-pairing-reason-no-folder = Önce bir eşitleme klasörü seçin.
panel-pairing-reason-own-unreadable = { -brand-short-name } bu cihazdaki Workspace’leri okuyamıyor.
panel-pairing-try-again = Yeniden dene
# Asks the system's key store for the sync key again.
panel-pairing-allow-access = Erişime izin ver
panel-pairing-send-report = Rapor gönder…

## Sync's state in a few words: the Workspace panel's footer and its
## tooltip, and the title of the Sync card in Settings.
## Variables:
##   $count (Number) - How many minutes, hours or days ago.
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.

panel-sync-files-too-large = Eşitleme klasörünüzdeki dosyalar eşitlenemeyecek kadar büyük.
panel-synced-never = Henüz eşitlenmedi
panel-synced-now = Az önce eşitlendi
panel-synced-minutes =
    { $count ->
        [one] { $count } dakika önce eşitlendi
       *[other] { $count } dakika önce eşitlendi
    }
panel-synced-hours =
    { $count ->
        [one] { $count } saat önce eşitlendi
       *[other] { $count } saat önce eşitlendi
    }
panel-synced-days =
    { $count ->
        [one] { $count } gün önce eşitlendi
       *[other] { $count } gün önce eşitlendi
    }
panel-last-synced-now = Son eşitleme az önce yapıldı
panel-last-synced-minutes =
    { $count ->
        [one] Son eşitleme { $count } dakika önce yapıldı
       *[other] Son eşitleme { $count } dakika önce yapıldı
    }
panel-last-synced-hours =
    { $count ->
        [one] Son eşitleme { $count } saat önce yapıldı
       *[other] Son eşitleme { $count } saat önce yapıldı
    }
panel-last-synced-days =
    { $count ->
        [one] Son eşitleme { $count } gün önce yapıldı
       *[other] Son eşitleme { $count } gün önce yapıldı
    }
panel-sync-syncing = Eşitleniyor…
panel-sync-private-window = Gizli pencerelerdeki sekmeler kaydedilmez ve eşitlenmez.
# An automated window is one a testing tool drives.
panel-sync-automated-window = Otomasyon pencerelerindeki sekmeler kaydedilmez ve eşitlenmez.
# The footer has room for a few words.
panel-sync-footer-stopped = Eşitleme durdu
panel-sync-footer-unreachable = Eşitleme klasörüne ulaşılamıyor
panel-sync-footer-check-devices = Cihazlarınızı kontrol edin
# The footer's button that puts away the notice about another device.
panel-sync-footer-dismiss = Kapat
panel-sync-off-title = Eşitleme kapalı
panel-sync-stopped-title = Eşitleme durdu
panel-sync-joining-title = Eşitleme anahtarı bekleniyor
panel-sync-folder-missing-title = { $name } bulunamıyor
panel-sync-folder-missing-title-unnamed = Eşitleme klasörü bulunamıyor
panel-sync-folder-gone-title = { -brand-short-name } dosyaları { $name } klasöründe yok
panel-sync-folder-gone-title-unnamed = { -brand-short-name } dosyaları eşitleme klasöründe yok
panel-sync-folder-denied-title = Eşitleme klasörüne erişilemiyor
panel-sync-folder-sign-in-title = Eşitleme klasörüne giriş yapılamıyor
panel-sync-unpaired-title = { $name } klasörünü başka bir cihaz kullanıyor
panel-sync-unpaired-title-unnamed = Eşitleme klasörünü başka bir cihaz kullanıyor
panel-sync-newer-title = Başka bir cihazla eşitleme yapılamıyor
panel-sync-newer-own-title = Bu cihaz eşitlenemiyor
panel-sync-clock-ahead-title = { $device } cihazının saati ileride
panel-sync-clocks-title = Cihazlarınızın saatlerini kontrol edin
panel-sync-key-unreadable-title = Eşitleme için erişim gerekiyor
panel-sync-offline-title = { $name } klasörüne ulaşılamıyor
panel-sync-offline-title-unnamed = Eşitleme klasörüne ulaşılamıyor
# The sync helper is the program that reads and writes the sync folder.
panel-sync-helper-title = { -brand-short-name } eşitleme yardımcısı yanıt vermiyor

## What the Sync card in Settings says under its title.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $device (String) - The name of another of the user's devices.
##   $devices (String) - Several devices' names as a list, such as "A and B".
##   $service (String) - A cloud service's name, such as "Dropbox".
##   $platform (String) - "macosx", "win" or another system's name.

panel-sync-private-only-title = Açık pencerelerin hepsi gizliyken eşitleme ayarlarını değiştiremezsiniz
panel-sync-not-ready-title = Eşitleme ayarları, { -brand-short-name } bir pencere açtığında görünür
# Shown while a sync folder the user chose is set up.
panel-sync-working = { $name } ile eşitleme kuruluyor…
panel-sync-no-folder-detail = Workspace’leriniz yalnızca bu cihazda. Eşitleme yapmak için her cihazın ulaşabileceği bir klasör seçin.
# Opens a detail below with when this device last synced.
#   $lastSynced (String) - One of the panel-last-synced messages above.
#   $detail (String) - The detail's own sentences.
panel-sync-detail-after-last-synced = { $lastSynced }. { $detail }
panel-sync-offline-detail = Workspace’leriniz bu cihazda kalır. { $name } klasörüne ulaşılabildiğinde { -brand-short-name } yeniden eşitleme yapar.
# This device has never synced with the folder.
panel-sync-offline-never-detail = Workspace’leriniz bu cihazda kalır. { $name } klasörüne ulaşılabildiğinde { -brand-short-name } eşitleme yapar.
panel-sync-helper-detail = { -brand-short-name } denemeyi sürdürürken Workspace’leriniz bu cihazda kalır.
# "Change…" is the label of the card's button that chooses another folder.
panel-sync-folder-missing-detail = { $name } klasörünün bulunduğu sürücüyü bağlayın veya { $name } klasörünü yeni yerinde seçmek için “Değiştir…”i seçin.
panel-sync-folder-gone-detail = { $name } klasörünü taşıdıysanız klasörü yeni yerinde seçin. Taşımadıysanız { $name } klasörünü yeniden kurun.
panel-sync-folder-denied-page-title = { -brand-short-name }, { $name } klasörünü açamıyor
panel-sync-folder-denied-detail = { -brand-short-name } tarayıcısının { $name } klasörünü okuma ve klasöre yazma iznine ihtiyacı var.
panel-sync-sign-in-cloud-title = { $service } hesabına yeniden giriş yapın
panel-sync-sign-in-cloud-detail = { $service }, { -brand-short-name } oturumunu kabul etmeyi bıraktı. Siz { $service } hesabına yeniden giriş yapana kadar bu cihaz eşitleme yapamaz.
panel-sync-sign-in-server-title = { $server } sunucusu girişi kabul etmedi
panel-sync-sign-in-server-detail = { $server } sunucusunun kullanıcı adını ve parolasını kontrol edin.
panel-sync-too-large-detail = { $name } klasöründeki dosyalar eşitlenemeyecek kadar büyük. Başka bir klasör seçin.
panel-sync-key-gone-title = Bu cihazda eşitleme kapalı
panel-sync-key-gone-detail = Bu cihazda, { $name } klasöründeki Workspace’lerin eşitleme anahtarı yok. Workspace’leriniz bu cihazda güvende.
panel-sync-key-sealed-title = { -brand-short-name } bu cihazda kayıtlı eşitleme anahtarının kilidini açamıyor
panel-sync-key-sealed-detail =
    { $platform ->
        [macosx] { -brand-short-name } tarayıcısının bu cihaza kaydettiklerini açan Anahtar Zinciri öğesi kayıp veya başka bir { -brand-short-name } kopyasına ait. Bu yüzden bu cihazda eşitleme kapalı.
        [win] { -brand-short-name } tarayıcısının bu cihaza kaydettiklerini açan Windows Kimlik Bilgileri Yöneticisi öğesi kayıp veya başka bir { -brand-short-name } kopyasına ait. Bu yüzden bu cihazda eşitleme kapalı.
       *[other] { -brand-short-name } tarayıcısının bu cihaza kaydettiklerini açan anahtarlık öğesi kayıp veya başka bir { -brand-short-name } kopyasına ait. Bu yüzden bu cihazda eşitleme kapalı.
    }
panel-sync-key-access-title =
    { $platform ->
        [macosx] Eşitleme için Anahtar Zinciri erişimi gerekiyor
        [win] Eşitleme için Kimlik Bilgileri Yöneticisi erişimi gerekiyor
       *[other] Eşitleme için anahtarlık gerekiyor
    }
# "Always Allow" is the button of the dialog macOS shows.
panel-sync-key-access-step =
    { $platform ->
        [macosx] macOS sorduğunda “Her Zaman İzin Ver”i seçin.
        [win] Yeniden deneyin veya bu cihazı yeniden başlatın.
       *[other] İstendiğinde anahtarlığın kilidini açın.
    }
panel-sync-joining-detail = Bu cihazın { $name } klasörünün eşitleme anahtarına ihtiyacı var.
# "Settings › Sync and devices › Add a device" is the way to a button on the
# other device's Settings page.
panel-sync-unpaired-detail = Diğer cihazın eşitleme anahtarı farklı. Diğer cihazda Ayarlar › Eşitleme ve cihazlar › Cihaz ekle bölümüne gidin. Sonra kodu bu cihazda girin.
panel-sync-newer-device-detail = { $device } cihazında daha yeni bir { -brand-short-name } sürümü çalışıyor, bu yüzden bu cihaz { $device } ile eşitleme yapamıyor. Bu cihazdaki { -brand-short-name } tarayıcısını güncelleyin.
panel-sync-newer-devices-detail = { $devices } cihazlarında daha yeni bir { -brand-short-name } sürümü çalışıyor, bu yüzden bu cihaz yeni sürümle eşitleme yapamıyor. Bu cihazdaki { -brand-short-name } tarayıcısını güncelleyin.
# A device whose name has not arrived.
panel-sync-newer-unnamed-detail = Başka bir cihazda daha yeni bir { -brand-short-name } sürümü çalışıyor, bu yüzden bu cihaz yeni sürümle eşitleme yapamıyor. Bu cihazdaki { -brand-short-name } tarayıcısını güncelleyin.
# This device's own Workspaces were saved by a newer version.
panel-sync-newer-own-detail = Bu cihazdaki Workspace’leri daha yeni bir { -brand-short-name } sürümü kaydetti. Eşitlemeyi sürdürmek için bu cihazdaki { -brand-short-name } tarayıcısını güncelleyin.
panel-sync-clock-ahead-detail = { $device } cihazında saati doğru ayarlayın.
panel-sync-clocks-detail = Cihazlarınızın her birinde saatin doğru olduğunu kontrol edin.

## The Sync card's buttons in Settings, and the dialog that confirms Stop
## syncing.
## Variables:
##   $name (String) - The sync folder's name, such as "Dropbox › Sval".
##   $service (String) - A cloud service's name, such as "Dropbox".

# Opens the dialog that says what stopped sync.
panel-sync-show-details = Ayrıntıları göster
panel-sync-now = Şimdi eşitle
panel-sync-try-again = Yeniden dene
panel-sync-enter-code = Kodu gir…
panel-sync-restore = Yedekten geri yükle…
panel-sync-choose-folder = Klasör seç…
panel-sync-choose-another = Başka bir klasör seç…
panel-sync-set-up-again = Klasörü yeniden kur
panel-sync-sign-in-cloud-action = { $service } hesabına giriş yap…
panel-sync-edit-connection = Bağlantıyı düzenle…
panel-sync-start-over = Yeni bir eşitleme anahtarıyla baştan başla…
panel-sync-dismiss = Kapat
panel-sync-check-updates = Güncellemeleri denetle…
panel-sync-stop-label = Eşitlemeyi durdur
panel-sync-stop-title = { $name } ile eşitleme durdurulsun mu?
panel-sync-stop-body = Workspace’leriniz bu cihazda kalır. Siz yeniden bir eşitleme klasörü seçene kadar bu cihaz eşitleme yapmaz.
panel-sync-stop-body-server = Workspace’leriniz bu cihazda kalır. Siz yeniden bir eşitleme klasörü seçene kadar bu cihaz eşitleme yapmaz. { -brand-short-name } ayrıca { $server } sunucusunun giriş bilgilerini unutur.
panel-sync-stop-body-cloud = Workspace’leriniz bu cihazda kalır. Siz yeniden bir eşitleme klasörü seçene kadar bu cihaz eşitleme yapmaz. { -brand-short-name } ayrıca { $service } oturumunu unutur.

## Why { -brand-short-name } could not save the Workspaces on this device.

panel-local-cause-disk-full = Diskiniz dolu.
panel-local-cause-denied = { -brand-short-name } tarayıcısının kendi profiline kaydetme izni yok.
panel-local-cause-disk = Diskinizde bir sorun var.
