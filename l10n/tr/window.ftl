# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The window: its menu bar, toolbar and keyboard shortcuts, Favorites,
### history, Peeks and Quick Peeks, and the menus and small popovers around
### them.

## The menu bar. Its other items take their words from the app's own files.

menubar-new-peek-window = Yeni Peek penceresi
menubar-launcher = Launcher…
menubar-restore-backup = Workspace’leri yedekten geri yükle…
# Zero-G hides the window's panel and toolbar. The one item reads Enter or
# Exit by what choosing it does.
menubar-enter-zero-g = Zero-G’ye geç
menubar-exit-zero-g = Zero-G’den çık
menubar-card = { -brand-short-name } kartınız
# The Workspaces menu's name, and the letter that opens the menu with Alt.
menubar-workspaces = Workspace’ler
menubar-workspaces-accesskey = W
menubar-new-workspace = Yeni Workspace…
# The one item reads Hide or Show by what choosing it does.
menubar-hide-panel = Workspace panelini gizle
menubar-show-panel = Workspace panelini göster
menubar-previous-workspace = Önceki Workspace
menubar-next-workspace = Sonraki Workspace
# The Favorites menu's name, and the letter that opens the menu with Alt.
menubar-favorites = Favoriler
menubar-favorites-accesskey = F
# The one item adds the page, or removes a page that is a favorite.
menubar-add-to-favorites = Favorilere ekle
menubar-remove-from-favorites = Favorilerden kaldır
# In the History menu: shows the tabs { -brand-short-name } archived.
menubar-archive = Arşiv
# The Tab menu's name, and the letter that opens the menu with Alt.
menubar-tab = Sekme
menubar-tab-accesskey = S
menubar-reopen-last-closed-tab = Son kapatılan sekmeyi yeniden aç
menubar-copy-address = Adresi kopyala
# Copies the page's address without its tracking parameters.
menubar-copy-clean-address = Temiz adresi kopyala
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
menubar-create-markup = Markup oluştur
menubar-exit-markup = Markup’tan çık
menubar-take-screenshot = Ekran görüntüsü al
# In the Tools menu, with the letter that chooses the item.
menubar-extensions = Uzantılar
menubar-extensions-accesskey = U
menubar-battery-saver = Pil tasarrufu
# In the Help menu, with the letter that chooses the item.
menubar-documentation = { -brand-short-name } belgeleri
menubar-documentation-accesskey = b
menubar-send-feedback = Geri bildirim gönder…
menubar-reddit = Reddit’te { -brand-short-name }
menubar-bluesky = Bluesky’da { -brand-short-name }
# The menu at the end of a menu bar too narrow for all its menus, which
# holds the rest.
menubar-more-menus = Diğer menüler

## The toolbar's buttons. A button's name is also its tooltip unless a
## tooltip of its own follows.

# The toolbar's name, said by a screen reader.
toolbar-label = Araç çubuğu
# The name a screen reader says for the group of extension buttons the user
# pinned to the toolbar.
toolbar-pinned-extensions = Sabitlenen uzantılar
# Shows and hides the Workspace panel.
toolbar-workspaces = Workspace’ler
toolbar-workspaces-tooltip = Workspace’leri göster veya gizle
# The mark a private window shows.
toolbar-private-badge = Gizli
# The group of marks for the camera, microphone and screen a site uses.
toolbar-devices = Cihazlar
toolbar-media = Video ve ses
# Markup is the mode for drawing and writing notes on a page.
toolbar-markup = Markup
# Colorshift changes a site's colors.
toolbar-colorshift = Colorshift
toolbar-site-settings = Site ayarları
toolbar-translate = Çevir
toolbar-reader-view = Okuyucu Görünümü
# The Reader View button's tooltip, by what a click does.
toolbar-reader-view-enter = Okuyucu Görünümü’ne geç
toolbar-reader-view-close = Okuyucu Görünümü’nü kapat
# The button that adds the page to Favorites or removes it, with its tooltip
# by what a click does.
toolbar-favorite = Favori
toolbar-favorite-add = Favorilere ekle
toolbar-favorite-remove = Favorilerden kaldır
toolbar-split-view = Split görünümü
toolbar-battery-saver = Pil tasarrufu
toolbar-history = Geçmiş
toolbar-downloads = İndirilenler
toolbar-notices = Uyarılar
# The button that holds the buttons a narrow toolbar has no room for.
toolbar-more-tools = Diğer araçlar

## The names of the toolbar's groups of buttons, said by a screen reader.

# The buttons that close, minimize and zoom the window.
toolbar-set-window = Pencere
toolbar-set-navigation = Gezinme
toolbar-set-private-window = Gizli pencere
toolbar-set-privacy = Gizlilik ve güvenlik
toolbar-set-address = Adres
toolbar-set-site-controls = Site denetimleri
toolbar-set-page = Sayfa
toolbar-set-more-tools = Diğer araçlar
toolbar-set-battery-saver = Pil tasarrufu
toolbar-set-extensions = Uzantılar
toolbar-set-split-view = Split görünümü
toolbar-set-records = İndirilenler ve geçmiş

## The JavaScript button's tooltip. A rule is the user's own setting for a
## site.
## Variables:
##   $state (String) - "on" or "off": whether JavaScript runs on the site.
##   $host (String) - The part of the site the setting is for, such as
##     "mail.example.com".

# On a page that is not a website.
toolbar-javascript-unavailable = JavaScript (yalnızca web sitelerinde)
toolbar-javascript-site =
    { $state ->
        [on] JavaScript: açık. Bu sitede JavaScript’i kapatıp sayfayı tazelemek için tıklayın.
       *[off] JavaScript: kapalı. Bu sitede JavaScript’i açıp sayfayı tazelemek için tıklayın.
    }
toolbar-javascript-host =
    { $state ->
        [on] JavaScript: açık. { $host } için JavaScript’i kapatıp sayfayı tazelemek için tıklayın.
       *[off] JavaScript: kapalı. { $host } için JavaScript’i açıp sayfayı tazelemek için tıklayın.
    }
toolbar-javascript-rule-site =
    { $state ->
        [on] JavaScript: kuralınız gereği bu sitede açık. JavaScript’i kapatıp sayfayı tazelemek için tıklayın.
       *[off] JavaScript: kuralınız gereği bu sitede kapalı. JavaScript’i açıp sayfayı tazelemek için tıklayın.
    }
toolbar-javascript-rule-host =
    { $state ->
        [on] JavaScript: kuralınız gereği { $host } için açık. JavaScript’i kapatıp sayfayı tazelemek için tıklayın.
       *[off] JavaScript: kuralınız gereği { $host } için kapalı. JavaScript’i açıp sayfayı tazelemek için tıklayın.
    }
toolbar-javascript-private =
    { $state ->
        [on] JavaScript: açık (gizli pencerede değiştirilemez)
       *[off] JavaScript: kapalı (gizli pencerede değiştirilemez)
    }
toolbar-javascript-private-rule-site =
    { $state ->
        [on] JavaScript: kuralınız gereği bu sitede açık (gizli pencerede değiştirilemez)
       *[off] JavaScript: kuralınız gereği bu sitede kapalı (gizli pencerede değiştirilemez)
    }
toolbar-javascript-private-rule-host =
    { $state ->
        [on] JavaScript: kuralınız gereği { $host } için açık (gizli pencerede değiştirilemez)
       *[off] JavaScript: kuralınız gereği { $host } için kapalı (gizli pencerede değiştirilemez)
    }

## The button that stands in the page's corner while the Workspace panel is
## hidden, and the mark beside it.
## Variables:
##   $name (String) - The name of the Workspace the window shows.
##   $devices (String) - What the site uses, as a list in the language's own
##     form, such as "Camera and microphone": toolbar-device-first, then a
##     toolbar-device-later for each one after it.
##   $kind (String) - Which thing the site uses.

toolbar-show-panel = Workspace panelini göster
toolbar-show-panel-named = Workspace panelini göster, { $name }
toolbar-devices-in-use = { $devices } kullanılıyor. Workspace panelini göstermek için tıklayın.
# The first thing in $devices, which opens the sentence.
toolbar-device-first =
    { $kind ->
        [camera] Kamera
        [microphone] Mikrofon
        [screen] Ekran
        [xr] VR başlığı
       *[serial] Seri cihaz
    }
# Each later thing in $devices, inside the sentence.
toolbar-device-later =
    { $kind ->
        [camera] kamera
        [microphone] mikrofon
        [screen] ekran
        [xr] VR başlığı
       *[serial] seri cihaz
    }

## Settings' Keyboard shortcuts pane: the groups of shortcuts, and what each
## shortcut does.

shortcuts-group-panel = Workspace paneli
shortcuts-group-favorites = Favoriler
shortcuts-group-pins = Pinler
shortcuts-group-links = Bağlantılar

## The Workspace panel's shortcuts. A row is a tab or a group in the panel.

shortcuts-panel-toggle = Workspace panelini göster veya gizle
shortcuts-previous-workspace = Önceki Workspace
shortcuts-next-workspace = Sonraki Workspace
shortcuts-new-workspace = Yeni Workspace
shortcuts-move-between-areas = Adres çubuğu, Workspace paneli ve sayfa arasında geç
shortcuts-next-row = Sonraki satır
shortcuts-previous-row = Önceki satır
shortcuts-first-row = İlk satır
shortcuts-last-row = Son satır
shortcuts-extend-down = Seçimi aşağı doğru genişlet
shortcuts-extend-up = Seçimi yukarı doğru genişlet
shortcuts-toggle-selected = Satırı seç veya seçimini kaldır
shortcuts-clear-selection = Seçimi temizle
shortcuts-go-to-row-by-name = Adıyla bir satıra git
# Stands where the keys would, for shortcuts-go-to-row-by-name.
shortcuts-type-first-letters = Adın ilk harflerini yazın
shortcuts-open-group = Grubu aç
shortcuts-close-group = Grubu kapat veya satırın grubuna git
shortcuts-activate-row = Sekmeyi göster veya grubu aç ya da kapat
shortcuts-rename = Yeniden adlandır
shortcuts-close-row = Sekmeyi kapat veya grubu sil
shortcuts-move-up = Yukarı taşı
shortcuts-move-down = Aşağı taşı
shortcuts-move-into-group = Üstteki gruba taşı
shortcuts-move-out-of-group = Grubundan çıkar
# A Split shows several pages side by side in one tab, each in a pane.
shortcuts-next-pane = Split’te sonraki bölme
shortcuts-previous-pane = Split’te önceki bölme
shortcuts-move-pane-left = Bölmeyi Split’inde sola taşı
shortcuts-move-pane-right = Bölmeyi Split’inde sağa taşı
shortcuts-row-menu = Satırın menüsünü aç
# The keys work while the panel's edge has the focus.
shortcuts-resize-panel = Workspace panelini kenarından genişlet veya daralt

## Favorites' shortcuts

shortcuts-favorite-menu = Favoriler menüsünde bir favorinin menüsünü aç
shortcuts-move-between-favorites = Giriş sayfasında favoriler arasında gezin
# Stands where the keys would, for shortcuts-move-between-favorites.
shortcuts-arrow-keys = Ok tuşları
shortcuts-move-favorite-left = Giriş sayfasında bir favoriyi sola taşı
shortcuts-move-favorite-right = Giriş sayfasında bir favoriyi sağa taşı
shortcuts-add-favorite = Sayfayı Favorilere ekle
shortcuts-manage-favorites = Favorileri yönet

## The other shortcuts
## Variables:
##   $number (Number) - A pin's place in the row of pins, from 1 to 9.
##   $first, $second (String) - A key each, such as "F6" and "Shift+F6".

shortcuts-go-to-pin = { $number }. pine git
# A Quick Peek shows a link over the current tab.
shortcuts-quick-peek-link = Bağlantıyı Quick Peek’te aç
shortcuts-toggle-history = Geçmişi göster veya gizle
shortcuts-show-history = Geçmişi göster
shortcuts-full-screen = Tam ekran
shortcuts-reader-view = Okuyucu Görünümü
shortcuts-search-web = Web’de ara
shortcuts-split-tab = Sekmeyi böl veya Split’ine bölme ekle
shortcuts-separate-split = Split’i ayır
shortcuts-toggle-markup = Markup oluştur veya Markup’tan çık
shortcuts-copy-clean-address = Sayfanın adresini takip parametreleri olmadan kopyala
shortcuts-zero-g = Zero-G
# Two keys that do the same thing, shown where one key would be.
shortcuts-either-key = { $first } veya { $second }

## The menu that opens on a favorite, a folder or a pin in the Favorites
## menu, and Manage Favorites' menu, which lists the same commands.

favorites-menu-undo = Geri al
favorites-menu-redo = Yinele
favorites-menu-open = Aç
# A submenu that lists the Workspaces to open the favorite in.
favorites-menu-open-in = Şurada aç
favorites-menu-open-window = Yeni pencerede aç
favorites-menu-open-private = Gizli pencerede aç
# Opens every favorite in a folder.
favorites-menu-open-all = Tümünü aç
# Makes a favorite a pin. A pin is a favorite kept in the row of pins.
favorites-menu-pin-home = Sabitle
# Stands where favorites-menu-pin-home would, for a pin.
favorites-menu-move-to-favorites = Favorilere taşı
favorites-menu-pin-here = Bu Workspace’e sabitle
# A submenu that lists the Workspaces a pin shows in.
favorites-menu-show-in = Şurada göster
favorites-menu-rename = Yeniden adlandır
favorites-menu-edit-address = Adresi düzenle
favorites-menu-delete = Sil
favorites-menu-cut = Kes
favorites-menu-copy = Kopyala
favorites-menu-paste = Yapıştır
# A submenu that lists the folders to move the favorite to.
favorites-menu-move-to = Şuraya taşı
favorites-menu-move-up = Yukarı taşı
favorites-menu-move-down = Aşağı taşı
favorites-menu-move-left = Sola taşı
favorites-menu-move-right = Sağa taşı
favorites-menu-sort-by-name = Ada göre sırala
favorites-menu-new-folder = Yeni klasör
favorites-menu-new-separator = Yeni ayırıcı
favorites-menu-export = Dışa aktar…
favorites-menu-manage = Favorileri yönet…
# The three commands that open a dialog from the Favorites menu.
favorites-menu-rename-dialog = Yeniden adlandır…
favorites-menu-edit-address-dialog = Adresi düzenle…
favorites-menu-new-folder-dialog = Yeni klasör…

## The folders that favorites-menu-move-to lists.
## Variables:
##   $folder (String) - The name of the folder that holds the listed folder.

# The last line of the tooltip of a favorite or a pin whose address stays
# on this device and syncs to no other.
favorites-local-tooltip = Yalnızca bu cihazda
# The folder that holds every favorite.
favorites-menu-root-folder = Favoriler
favorites-menu-untitled-folder = Adsız klasör
# Said by a screen reader after a folder's name.
favorites-menu-folder-in = { $folder } içinde

## The question before many favorites open at once.
## Variables:
##   $count (Number) - How many tabs would open.

favorites-menu-open-tabs-title =
    { $count ->
        [one] { $count } sekme açılsın mı?
       *[other] { $count } sekme açılsın mı?
    }
favorites-menu-open-tabs-body = Bu kadar çok sekmeyi aynı anda açmak { -brand-short-name } tarayıcısını yavaşlatabilir.
favorites-menu-open-tabs-warn = Birden çok sekme açmak { -brand-short-name } tarayıcısını yavaşlatabilecekse beni uyar
favorites-menu-open-tabs-confirm = Sekmeleri aç

## The dialogs that rename a favorite, edit its address, delete a folder and
## make a folder. A pin folder is a folder in the row of pins.
## Variables:
##   $name (String) - The folder's name.
##   $count (Number) - How many favorites the folder holds, never none.

favorites-menu-rename-favorite-title = Favoriyi yeniden adlandır
favorites-menu-rename-folder-title = Klasörü yeniden adlandır
favorites-menu-rename-pin-title = Pini yeniden adlandır
favorites-menu-rename-pin-folder-title = Pin klasörünü yeniden adlandır
# The label of the field for a favorite's or a folder's name.
favorites-menu-name-field = Ad
favorites-menu-rename-confirm = Yeniden adlandır
favorites-menu-edit-address-title = Adresi düzenle
# The label of the field for a favorite's address.
favorites-menu-address-field = Adres
favorites-menu-address-invalid = Bu, { -brand-short-name } tarayıcısının açabileceği bir adres değil.
favorites-menu-edit-address-confirm = Kaydet
favorites-menu-delete-folder-title = “{ $name }” klasörü silinsin mi?
# "Undo" is the label of favorites-menu-undo.
favorites-menu-delete-folder-body =
    { $count ->
        [one] Klasörde { $count } favori var. Bu menüdeki “Geri al” favoriyi geri getirir.
       *[other] Klasörde { $count } favori var. Bu menüdeki “Geri al” favorileri geri getirir.
    }
favorites-menu-delete-folder-confirm = Klasörü sil
favorites-menu-new-folder-title = Yeni klasör
favorites-menu-new-pin-folder-title = Pin klasörü oluştur
favorites-menu-new-folder-confirm = Oluştur

## Manage Favorites

favorites-menu-editor-empty = Hiç Favori eklemediniz.
favorites-menu-editor-no-matches = Aramanızla eşleşen Favori yok.
# The name a folder gets when the New Folder button makes it.
favorites-menu-editor-new-folder-name = Yeni klasör
# What each key does, in the row of keys under the list.
favorites-menu-editor-key-open = Aç
favorites-menu-editor-key-rename = Yeniden adlandır
favorites-menu-editor-key-delete = Sil
favorites-menu-editor-key-move = Taşı
favorites-menu-editor-key-undo = Geri al
favorites-menu-editor-key-close = Kapat
# The dialog's title.
favorites-menu-editor-title = Favorileri yönet
# The search field's name and the words in it while it is empty.
favorites-menu-editor-search =
    .placeholder = Favorilerde ara
    .aria-label = Favorilerde ara
# The button that makes a folder.
favorites-menu-editor-new-folder = Yeni klasör
# The headings over the list's columns. The Folder column shows in a
# search, and names the folder each match is in.
favorites-menu-editor-column-name = Ad
favorites-menu-editor-column-address = Adres
favorites-menu-editor-column-folder = Klasör
# The list's name.
favorites-menu-editor-tree =
    .aria-label = Favoriler
favorites-menu-editor-done = Tamam

## What Manage Favorites says after a delete, beside an Undo button. One
## message for each mix of what was deleted.
## Variables:
##   $favorites, $folders, $separators (Number) - How many of each were
##     deleted. A message uses the ones in its id, which are never 0.

favorites-menu-editor-deleted-favorite =
    { $favorites ->
        [one] { $favorites } Favori silindi
       *[other] { $favorites } Favori silindi
    }
favorites-menu-editor-deleted-folder =
    { $folders ->
        [one] { $folders } klasör silindi
       *[other] { $folders } klasör silindi
    }
favorites-menu-editor-deleted-separator =
    { $separators ->
        [one] { $separators } ayırıcı silindi
       *[other] { $separators } ayırıcı silindi
    }
favorites-menu-editor-deleted-favorite-folder =
    { $favorites ->
        [one] { $favorites } Favori
       *[other] { $favorites } Favori
    } ve { $folders ->
        [one] { $folders } klasör
       *[other] { $folders } klasör
    } silindi
favorites-menu-editor-deleted-favorite-separator =
    { $favorites ->
        [one] { $favorites } Favori
       *[other] { $favorites } Favori
    } ve { $separators ->
        [one] { $separators } ayırıcı
       *[other] { $separators } ayırıcı
    } silindi
favorites-menu-editor-deleted-folder-separator =
    { $folders ->
        [one] { $folders } klasör
       *[other] { $folders } klasör
    } ve { $separators ->
        [one] { $separators } ayırıcı
       *[other] { $separators } ayırıcı
    } silindi
favorites-menu-editor-deleted-favorite-folder-separator =
    { $favorites ->
        [one] { $favorites } Favori
       *[other] { $favorites } Favori
    }, { $folders ->
        [one] { $folders } klasör
       *[other] { $folders } klasör
    } ve { $separators ->
        [one] { $separators } ayırıcı
       *[other] { $separators } ayırıcı
    } silindi

## The extensions menu, and the menu of an extension's button in the
## toolbar.
## Variables:
##   $site (String) - A site, such as "example.com".
##   $name (String) - The extension's name.

# Beside a checkbox, before a menu that names the site.
extensions-menu-enabled-on = Şurada etkin:
extensions-menu-enabled-on-site = { $site } sitesinde etkin
# The tooltip of the pin button in an extension's row, by what a click does.
extensions-menu-pin = Araç çubuğuna sabitle
extensions-menu-unpin = Araç çubuğundan kaldır
# A ticked item: choosing it takes the button off the toolbar.
extensions-menu-pin-to-toolbar = Araç çubuğuna sabitle
# A submenu that lists the Workspaces whose toolbar shows the button, under
# the two items below.
extensions-menu-pin-in = Araç çubuğuna şurada sabitle
extensions-menu-select-all = Tümünü seç
extensions-menu-deselect-all = Seçimi kaldır
extensions-menu-view-in-sidebar = Kenar çubuğunda göster
extensions-menu-manage = Uzantıyı yönet
extensions-menu-disable = Uzantıyı devre dışı bırak…
extensions-menu-remove = Uzantıyı kaldır
extensions-menu-disable-title = { $name } devre dışı bırakılsın mı?
# "Settings › Extensions" is the Extensions page of Settings.
extensions-menu-disable-body = { $name } uzantılar menüsünden çıkar ve hiçbir sitede çalışmaz. { $name } uzantısını Ayarlar › Uzantılar bölümünden yeniden açabilirsiniz.
extensions-menu-disable-confirm = Devre dışı bırak

## What an extension can do on the site, under its name in the extensions
## menu. A sentence lists one to four of the phrases below.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $first, $second, $third, $fourth (String) - A phrase each, from the
##     five that follow the sentences.

extensions-menu-can-nothing = { $site } sitesinde hiçbir şeyi göremez veya değiştiremez
extensions-menu-can-one = Yapabildikleri: { $first }
extensions-menu-can-two = Yapabildikleri: { $first } ve { $second }
extensions-menu-can-three = Yapabildikleri: { $first }, { $second } ve { $third }
extensions-menu-can-four = Yapabildikleri: { $first }, { $second }, { $third } ve { $fourth }
extensions-menu-can-pages = { $site } sayfalarını okuma ve değiştirme
extensions-menu-can-requests = { $site } sayfalarının kurduğu her bağlantıyı görme
extensions-menu-can-block = { $site } sayfalarının kurduğu her bağlantıyı görme ve engelleme
extensions-menu-can-cookies = { $site } çerezlerini okuma ve değiştirme
extensions-menu-can-navigation = { $site } sitesinde hangi sayfaları açtığınızı görme

## The menu that opens on a page or a link. Its other items take their words
## from the app's own files.

# A Quick Peek shows the link over the current tab.
page-menu-open-link-quick-peek = Bağlantıyı Quick Peek’te aç
# A Peek is a small window of its own.
page-menu-open-link-peek = Bağlantıyı Peek’te aç
# A submenu that lists the Workspaces to open the link in.
page-menu-open-link-workspace = Bağlantıyı Workspace’te aç
# An isolated tab keeps sign-ins of its own.
page-menu-open-link-isolated = Bağlantıyı yalıtılmış sekmede aç
page-menu-add-link-favorite = Bağlantıyı Favorilere ekle
# Markup is the mode for drawing and writing notes on a page. The one item
# reads Create or Exit by what choosing it does.
page-menu-create-markup = Markup oluştur
page-menu-exit-markup = Markup’tan çık

## The Reload button's menu

page-menu-reload = Tazele
# Reloads the page without the copies the browser saved of its files.
page-menu-hard-reload = Önbelleksiz tazele
page-menu-clear-cache-reload = Sitenin önbelleğini temizle ve tazele

## A Peek: a small window of its own, which a link from another app opens
## in. Its tag stands before the address bar and lists the open Peeks.
## Variables:
##   $time (String) - A length of time from the messages below, such as
##     "6 hours".
##   $count (Number) - How many weeks, days, hours or minutes.

peek-tag = Peek
# A Peek opened from a private window.
peek-tag-private = Gizli Peek
peek-tag-tooltip = Bu Peek bir Workspace’te değil.
# "History › Archived Tabs" is the History panel's Archived list.
peek-tag-tooltip-idle = Bu Peek bir Workspace’te değil. Peek’i { $time } boyunca kullanmazsanız { -brand-short-name }, Peek’i Geçmiş › Arşivlenen sekmeler’e taşır.
peek-tag-private-tooltip = Bu gizli Peek, onu açtığınız gizli pencereyi kapattığınızda kapanır.
peek-tag-private-tooltip-idle = Bu gizli Peek, onu açtığınız gizli pencereyi kapattığınızda veya Peek’i { $time } boyunca kullanmadığınızda kapanır.
peek-idle-weeks =
    { $count ->
        [one] { $count } hafta
       *[other] { $count } hafta
    }
peek-idle-days =
    { $count ->
        [one] { $count } gün
       *[other] { $count } gün
    }
peek-idle-hours =
    { $count ->
        [one] { $count } saat
       *[other] { $count } saat
    }
peek-idle-minutes =
    { $count ->
        [one] { $count } dakika
       *[other] { $count } dakika
    }

## The list of open Peeks, which the tag opens.
## Variables:
##   $site (String) - The site a Peek shows, such as "example.com".
##   $when (String) - When the Peek was last used, such as "5 min. ago", or
##     peek-last-used-now.
##   $title (String) - The title of the page a Peek shows.

# The list's name and its heading.
peek-switcher-label = Peek’ler
peek-switcher-detail = { $site } · { $when }
# Stands where a time would, for a Peek used in the last minute.
peek-last-used-now = şimdi
# The button that closes one Peek: its tooltip, and its name for a screen
# reader.
peek-switcher-close = Kapat
peek-switcher-close-named = Kapat: { $title }
peek-switcher-close-all = Tüm Peek’leri kapat

## The button that moves a Peek's page into a Workspace, and the menu of
## other Workspaces beside it.
## Variables:
##   $name (String) - A Workspace's name, such as "Home".
##   $workspace (String) - A Workspace's name as peek-workspace-title gives
##     it, such as "Home Workspace".
##   $click (String) - A click with its key, such as "Shift+click".

# How a Workspace is named here. A name that already begins or ends with
# peek-workspace-word stands as it is.
peek-workspace-title = { $name } Workspace
# The word peek-workspace-title adds, which { -brand-short-name } looks for
# at the start and the end of a Workspace's name, in capitals or not, so that
# "Default Workspace" is not named "Default Workspace Workspace".
peek-workspace-word = Workspace
peek-untitled-workspace = Adsız Workspace
# The words on the button. A narrow window shows $name alone and leaves the
# other words out, so put $name where it reads best.
peek-open-label = { $name } içinde aç
# The button's name, said to a screen reader and shown in its tooltip.
peek-open-in = { $workspace } içinde aç
# A private Peek's button: its name, the words on it, and the $name of
# those words.
peek-open-private = Gizli pencerede aç
peek-open-private-label = { $name } içinde aç
peek-open-private-name = Gizli pencere
# The name of the button that opens the menu, and of the menu.
peek-open-elsewhere = Başka bir Workspace’te aç
peek-open-new-window = Yeni pencerede aç ({ $click })
peek-open-in-new-window = { $workspace } içinde, yeni pencerede aç
# An isolated Workspace keeps its own sign-ins.
peek-isolated-tooltip = Yalıtılmış: Buradaki siteler diğer Workspace’lerdeki oturumları göremez
peek-isolated-hint = Yalıtılmış. Yeniden giriş yapmanız gerekebilir.

## What { -brand-short-name } asks or says when a Peek's page would have to
## load again to open in a Workspace. Each body has three openings, by why
## the page reloads.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-cant-open-title = Bu sayfa { $workspace } içinde açılamıyor
peek-cant-open-body-signed-in = Bu Peek başka bir Workspace’in oturumlarını kullanıyor. Bu yüzden sayfanın { $workspace } içinde yeniden yüklenmesi gerekir ama bu sayfa o şekilde yüklenemez.
peek-cant-open-body-isolated = { $workspace } yalıtılmış. Bu yüzden sayfanın { $workspace } içinde yeniden yüklenmesi gerekir ama bu sayfa o şekilde yüklenemez.
peek-cant-open-body-own-sign-ins = Bu Peek’teki sayfanın kendi oturumları var. Bu yüzden sayfanın { $workspace } içinde yeniden yüklenmesi gerekir ama bu sayfa o şekilde yüklenemez.
peek-cant-open-confirm = Tamam
peek-reload-title = { $workspace } içinde açılsın mı?
peek-reload-body-signed-in = Bu Peek başka bir Workspace’in oturumlarını kullanıyor. Bu yüzden sayfa { $workspace } oturumlarıyla yeniden yüklenir ve yeniden giriş yapmanız gerekebilir. Sayfanın geri geçmişi ve sayfaya yazdıklarınız kaybolur.
peek-reload-body-isolated = { $workspace } yalıtılmış. Bu yüzden sayfa { $workspace } oturumlarıyla yeniden yüklenir ve yeniden giriş yapmanız gerekebilir. Sayfanın geri geçmişi ve sayfaya yazdıklarınız kaybolur.
peek-reload-body-own-sign-ins = Bu Peek’teki sayfanın kendi oturumları var. Bu yüzden sayfa { $workspace } oturumlarıyla yeniden yüklenir ve yeniden giriş yapmanız gerekebilir. Sayfanın geri geçmişi ve sayfaya yazdıklarınız kaybolur.
peek-reload-quiet = Yalıtılmış Workspace’lerde yeniden yüklenen bağlantıları bana hatırlatma
peek-reload-confirm = Aç

## The message over a page that a Link Docking rule opened in a Workspace.
## Link Docking is the setting that sends links from other apps to a
## Workspace.
## Variables:
##   $workspace (String) - The Workspace's name as peek-workspace-title
##     gives it.

peek-docked = Link Docking bu bağlantıyı { $workspace } içinde açtı
# The button that opens Link Docking's settings.
peek-docked-settings = Ayarlar

## A Quick Peek: a link shown over the current tab, with a bar of buttons
## over the page.
## Variables:
##   $key (String) - The key that closes the Quick Peek, such as "Esc".
##   $count (Number) - How many pages a Split holds at most, more than one.

# The bar's name, said by a screen reader.
quick-peek-bar = Quick Peek
quick-peek-copy-address = Adresi kopyala
# A Split shows several pages side by side in one tab.
quick-peek-open-in-split = Split’te aç
quick-peek-open-as-tab = Sekme olarak aç
# The close button: its name for a screen reader, and its tooltip.
quick-peek-close = Quick Peek’i kapat
quick-peek-close-tooltip = Kapat ({ $key })
# Names the pin whose link the Quick Peek shows.
#   $name (String) - The pin's name, such as "Gmail", drawn in bold.
quick-peek-from = Kaynak: { $name }
# The tooltips of quick-peek-open-in-split. "This page" is the Quick Peek's.
quick-peek-split-new = Bu sayfayı bir Split’te bu sekmenin yanında göster
quick-peek-split-join = Bu sayfayı bu Split’e ekle
quick-peek-split-full = Split görünümü en fazla { $count } sayfa alır ve bu Split dolu
quick-peek-split-pin = Bu Quick Peek’i açtığınız sayfa bir pin olduğu için Split oluşturamazsınız

## The History panel, in the window's sidebar

# The search field's name and the words in it while it is empty.
history-search = Geçmişte ara
# The button that opens the menu of groupings and orders below.
history-group-by = Gruplandır
# The name of the switch between the four lists below.
history-lists-label = Göster
history-list-all = Tümü
history-list-closed = Kapatılanlar
history-list-archived = Arşivlenenler
# Closed tabs that had text typed into their page.
history-list-drafts = Taslaklar
# The name of the switch between the two scopes below.
history-scope-label = Gösterilen yer
history-scope-this-workspace = Bu Workspace
history-scope-all-workspaces = Tüm Workspace’ler
# The list's name.
history-list-label = Geçmiş
# The panel's page's title.
history-panel-title = Geçmiş
history-clear-recent = Yakın geçmişi temizle…
# The same button's tooltip, which names its key after these words.
history-clear-recent-tooltip = Yakın geçmişi temizle

## The Group By menu: how the list is grouped, then how it is ordered.

history-group-date = Tarih
history-group-site = Site
history-group-date-site = Tarih ve site
history-group-none = Yok
history-sort-recent = En son ziyaret edilenler
history-sort-visited = En çok ziyaret edilenler

## A row of the list
## Variables:
##   $time (String) - When the tab was archived, such as "3:15 PM".

# Marks on a page's row: a tab of the page was closed with typed text in it,
# closed, or archived.
history-mark-draft = Taslak
history-mark-closed = Kapatıldı
history-mark-archived = Arşivlendi
# Stands where a Workspace's name would, for a tab archived from a Peek. A
# Peek is a small window of its own.
history-peek-chip = Peek
# An archived tab that was opened again since.
history-time-restored = { $time }, geri yüklendi
# Stands where a Workspace's name would, for a Workspace that was deleted.
history-deleted-workspace = Silinmiş Workspace

## The list with nothing to show

history-empty-this-workspace = Bu Workspace’te geçmiş yok
history-empty-all = Geçmiş yok
# Nothing matches the search.
history-empty-matches = Eşleşme yok
history-empty-archived = Arşivlenen sekme yok
history-empty-closed = Kapatılan sekme yok
history-empty-drafts = Taslak yok

## A row's menu
## Variables:
##   $name (String) - A Workspace's name.

history-menu-reopen-tab = Sekmeyi yeniden aç
# Copies what was typed into the closed tab's page.
history-menu-copy-typed-text = Yazılan metni kopyala
history-menu-copy-address = Adresi kopyala
# Copies the address without its tracking parameters.
history-menu-copy-clean-address = Temiz adresi kopyala
history-menu-delete-closed-tab = Kapatılan sekmeyi sil
history-menu-delete-archived-tab = Arşivlenen sekmeyi sil
history-menu-delete-page = Sayfayı sil
history-menu-open-here = Bu Workspace’te aç
history-menu-open-there = { $name } içinde aç
history-menu-open-peek = Peek’te aç
# A Quick Peek shows the page over the current tab.
history-menu-open-quick-peek = Quick Peek’te aç
history-menu-split = Bu sekmeyle böl
history-menu-create-markup = Markup oluştur
history-menu-forget-site = Bu siteyi unut…

## The dialog that clears history and other browsing data. It has three
## uses, each with a title and a button of its own.

history-clear-recent-title = Yakın geçmişi temizle
history-clear-data-title = Gezinti verilerini temizle
history-clear-on-close-title = { -brand-short-name } kapanınca temizle
history-clear-confirm = Temizle
history-clear-on-close-confirm = Değişiklikleri kaydet
# On the button while the clear runs.
history-clearing = Temizleniyor…
# The name of the menu of time ranges.
history-clear-range-label = Zaman aralığı
history-clear-cancel = Vazgeç

## The time ranges the dialog offers.
## Variables:
##   $time (String) - Midnight as this device writes it, such as "12:00 AM".

history-clear-range-hour = Son bir saat
history-clear-range-two-hours = Son iki saat
history-clear-range-four-hours = Son dört saat
history-clear-range-today = Saat { $time } sonrası
history-clear-range-everything = Her şey

## What the dialog can clear, each with the line under it.
## Variables:
##   $title (String) - One of the titles below.
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

history-clear-history = Gezinti ve indirme geçmişi
history-clear-history-note = { -brand-short-name }, ziyaret ettiğiniz siteleri ve indirdiğiniz dosyaları unutur.
history-clear-cookies = Çerezler ve site verileri
history-clear-cookies-note = Sitelerdeki oturumlarınız kapanır ve alışveriş sepetleriniz boşalır.
history-clear-cache = Önbelleğe alınmış geçici dosyalar ve sayfalar
history-clear-cache-note = { -brand-short-name }, sitelerin daha hızlı yüklenmesini sağlayan kayıtlı sayfa ve dosya kopyalarını siler.
history-clear-forms = Kayıtlı form bilgileri
history-clear-forms-note = { -brand-short-name }, formlara yazdığınız adları, e-posta adreslerini ve diğer her şeyi unutur.
history-clear-site-settings = Site ayarları
history-clear-site-settings-note = { -brand-short-name }, siteler için değiştirdiğiniz izinleri ve ayarları varsayılanlara döndürür.
# Shown for a time range other than Everything. "Everything" is the label
# of history-clear-range-everything.
history-clear-site-settings-range-note = { -brand-short-name }, bu zaman aralığında siteler için değiştirdiğiniz izinleri ve yakınlaştırmayı varsayılanlara döndürür. “Her şey”i seçmediğiniz sürece diğer site ayarlarınız kalır.
# A title with how much the clear would free.
history-clear-item-size = { $title } ({ $size } { $unit })

## Whose history the dialog clears

# The name of the switch between the two choices below.
history-clear-scope-label = Kimin geçmişi
history-clear-scope-device = Bu cihazın geçmişi
history-clear-scope-all = Tüm cihazların geçmişi
history-clear-scope-note = Geçmişin bir kısmı diğer cihazlarınızda kalabilir.
history-clear-everything-warning = { -brand-short-name } işaretlediğiniz her şeyi temizler ve bu işlem geri alınamaz.

## The notices button's list: what { -brand-short-name } says about itself,
## each with its buttons.
## Variables:
##   $oldEngine (String) - The search engine that is gone, such as "Bing".
##   $newEngine (String) - The search engine used from here on.

# The list's name, said by a screen reader.
notices-panel-label = Uyarılar
# Pairing joins this device to the user's other devices with a code.
notices-pairing-title = Bu cihaz diğer cihazınızla eşitleme yapmıyor
notices-pairing-refused = Diğer cihazınızdaki kod işe yaramadı.
notices-pairing-stopped = { -brand-short-name }, diğer cihazınızdaki kodu aramayı bıraktı.
notices-pairing-enter-code = Kodu yeniden gir
notices-pairing-dismiss = Şimdi değil
notices-search-title = Arama motorunuz değişti
notices-search-engine-removed = { $oldEngine } artık { -brand-short-name } tarayıcısında kullanılamıyor. Artık { $newEngine } ile arama yapıyorsunuz.
notices-search-settings-reset = { -brand-short-name } arama ayarlarınızı okuyamadı. Artık { $newEngine } ile arama yapıyorsunuz.
notices-search-settings = Arama ayarları
notices-search-dismiss = Tamam
# An update waits because { -brand-short-name } is open twice.
notices-update-other-copy = Güncellemeyi tamamlamak için diğer { -brand-short-name } kopyasını kapatın.
notices-update-other-copy-restart = Yine de güncelle ve yeniden başlat
notices-update-other-copy-dismiss = Şimdi değil
# The buttons on the notice that an extension was added.
notices-extension-confirm = Tamam
notices-extension-pin = Araç çubuğuna sabitle

## The sidebar beside the page

# The names of the two sidebars that are { -brand-short-name }'s own, in
# the sidebar's header and its menu.
sidebar-history = Geçmiş
sidebar-markup-notes = Markup notları
sidebar-close = Kenar çubuğunu kapat
# The name of the sidebar's edge, which is dragged to change its width.
sidebar-resize = Kenar çubuğunu yeniden boyutlandır

## The message that offers Undo for a few seconds after a change.

# The button that undoes the change.
undo-action = Geri al
# The button that closes the message.
undo-dismiss = Kapat
