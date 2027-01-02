# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Text that several parts of the browser share, and small pieces with no
### file of their own: keys and shortcuts, color names, the emoji picker,
### the message that the browser can't save, the list and choice controls,
### and Home's Favorites.

## Keys and shortcuts

# The name of the Space key and of the Menu key, where a shortcut is shown.
keys-name-space = Boşluk
keys-name-menu = Menü tuşu
# The tooltip of the button that shows or hides the Workspace panel.
keys-panel-toggle = Workspace’leri göster veya gizle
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
        [macos] { $held }-tıklama
       *[other] { $held }tıklama
    }
# Items of the Tab menu. Each is the name of a command in the site menu,
# site-controls-remove-name and site-controls-snip-name, with an ellipsis
# because the command waits for a choice in the page.
keys-mode-menu-remove = Bu siteden kaldır…
keys-mode-menu-snip = Snip…

## The names of the colors a Workspace or a group can take, where the name
## stands alone, as on a swatch.

color-name-red = Kırmızı
color-name-orange = Turuncu
color-name-yellow = Sarı
color-name-green = Yeşil
color-name-cyan = Camgöbeği
color-name-blue = Mavi
color-name-purple = Mor
color-name-pink = Pembe
color-name-gray = Gri
color-name-black = Siyah
color-name-custom = Özel renk

## The same names inside a sentence, as in a row's description read by a
## screen reader: "group, red, 3 tabs".

color-in-sentence-red = kırmızı
color-in-sentence-orange = turuncu
color-in-sentence-yellow = sarı
color-in-sentence-green = yeşil
color-in-sentence-cyan = camgöbeği
color-in-sentence-blue = mavi
color-in-sentence-purple = mor
color-in-sentence-pink = pembe
color-in-sentence-gray = gri
color-in-sentence-black = siyah
color-in-sentence-custom = özel renk

## The emoji picker's skin tones. Each tone has its name, shown as a tooltip,
## and the name a screen reader says.

emoji-tone-default = Varsayılan
emoji-tone-default-label = Varsayılan ten rengi
emoji-tone-light = Açık
emoji-tone-light-label = Açık ten rengi
emoji-tone-medium-light = Orta açık
emoji-tone-medium-light-label = Orta açık ten rengi
emoji-tone-medium = Orta
emoji-tone-medium-label = Orta ten rengi
emoji-tone-medium-dark = Orta koyu
emoji-tone-medium-dark-label = Orta koyu ten rengi
emoji-tone-dark = Koyu
emoji-tone-dark-label = Koyu ten rengi

## The emoji picker's groups, as headings

emoji-group-smileys = Yüzler ve duygular
emoji-group-people = İnsanlar ve beden
emoji-group-animals = Hayvanlar ve doğa
emoji-group-food = Yiyecek ve içecek
emoji-group-travel = Seyahat ve yerler
emoji-group-activities = Etkinlikler
emoji-group-objects = Nesneler
emoji-group-symbols = Semboller
emoji-group-flags = Bayraklar

## The emoji picker's own parts

# The picker's title.
emoji-picker-title = Emoji
# The picker's name, said by a screen reader.
emoji-picker =
    .aria-label = Emoji
# The search field's name and the words in it while it is empty.
emoji-search =
    .placeholder = Emoji ara
    .aria-label = Emoji ara
# The name of the row of skin tones.
emoji-tones =
    .aria-label = Ten rengi
# The name of the grid of emoji.
emoji-grid =
    .aria-label = Emoji
# Shown when a search finds no emoji.
emoji-no-match = Eşleşen emoji yok.
# The button that removes the chosen emoji.
emoji-remove = Emoji yok
emoji-cancel = Vazgeç

## The dialog that picks one item of a long list

list-picker-cancel = Vazgeç

## The message that interrupts when the browser can't save or open this
## device's own copy of the Workspaces. Each title also shows in the
## Workspace panel's footer.

critical-save-title = { -brand-short-name } değişikliklerinizi kaydedemiyor
critical-save-warning = { -brand-short-name }, yaptığınız değişiklikleri saklamayacak.
critical-save-try-again = Yeniden dene
critical-open-title = { -brand-short-name } Workspace’lerinizi açamıyor
critical-open-restart = Yeniden başlat
critical-open-restore = Yedekten geri yükle…
# Shown once after an update, when Restore Sync Data From Before the Update
# failed.
critical-restore-before-update-title = { -brand-short-name } güncelleme öncesindeki eşitleme verilerini geri yükleyemedi
critical-restore-before-update-body = { -brand-short-name }, güncelleme sonrasındaki verilerinizle eşitlemeyi sürdürüyor.
critical-restore-before-update-ok = Tamam

## The Help menu's item that records the browser's performance, by whether
## a recording is running.

profiler-record = Performansı kaydet
profiler-save = Performans kaydını sakla

## The address field

# The tooltip of the button that copies the page's address, and the name of
# the group that holds that button and Copy Clean Address.
launcher-copy-address = Adresi kopyala
launcher-copies-label = Kopyala
# The button that switches the field between a search's words and the
# address of its results page.
search-flip-show-address = Adresi göster
search-flip-show-search = Aramayı göster
# The button beside a page's address that opens the site's protections.
page-address-privacy = Gizlilik ve güvenlik

## The About window

# The button that shows the person's card, which opens the card.
about-card-button = { -brand-short-name } kartınız

## A card, said to a screen reader.
## Variables:
##   $name (String) - The card's name, such as "The Wandering Comet".
##   $years (Number) - How many years the card counts.
##   $arcYears (Number) - How many of those years were spent on Arc, another
##     browser.

# A card made today, before its first year.
card-label-day-one = { $name }, birinci gün
card-label-years = { $years ->
    [one] { $name }, { $years } yıl
   *[other] { $name }, { $years } yıl
}
# Every year was on Arc.
card-label-years-on-arc = { $years ->
    [one] { $name }, Arc’ta { $years } yıl
   *[other] { $name }, Arc’ta { $years } yıl
}
card-label-years-some-on-arc = { $years ->
    [one] { $name }, { $years } yıl, { $arcYears } yılı Arc’ta
   *[other] { $name }, { $years } yıl, { $arcYears } yılı Arc’ta
}

## Forget About This Site

# Added to the confirmation: this device can't reach a visit that another
# device has not shared yet.
history-forget-note = Bu sitenin geçmişinin bir kısmı diğer cihazlarınızda kalabilir.

## A list whose rows can be dragged into another order, a group of choices,
## and a search field.
## Variables:
##   $label (String) - The name of the row that moved.
##   $position (Number) - The row's place in the list, counted from 1.
##   $count (Number) - How many rows the list has.

# Said to a screen reader after a row moves.
elements-list-moved = { $label } taşındı: konum { $position } / { $count }
# The same, for a row with no name.
elements-list-item-moved = Öğe taşındı: konum { $position } / { $count }
# The tooltip of a row's grip.
elements-list-grip = Taşımak için sürükleyin veya Tab tuşuyla bu tutamağa gelip Yukarı Ok ya da Aşağı Ok tuşuna basın
# Shown when a form needs one of a group of choices and none is chosen.
elements-choice-missing = Bu seçeneklerden birini seçin.
# The button in a search field that empties it: its name and its tooltip.
elements-field-clear-search = Aramayı temizle

## Favorites on the Home page.
## Variables:
##   $name (String) - The name of the folder the button goes back to.
##   $position (Number) - The favorite's place in the row, counted from 1.
##   $count (Number) - How many favorites the row has.

# The button in an open folder that goes back to the folder around it.
home-favorites-back-to = Geri: { $name }
# Said to a screen reader after a favorite moves.
home-favorites-moved = Taşındı: konum { $position } / { $count }

## The Home page, which a new tab shows, and the page a new tab shows in a
## private window.

# The tab's title.
home-title = Yeni sekme
home-private-title = Yeni gizli sekme
# The page's name, said by a screen reader where the page draws its mark.
home-brand =
    .aria-label = { -brand-short-name }
home-private-brand =
    .aria-label = { -brand-short-name }, gizli pencere
# The search field's name until the address bar's own words arrive.
home-search =
    .aria-label = Ara
# The name of the button that searches for what the field holds.
home-search-go =
    .aria-label = Git
# The name of the row of pins.
home-favorites-row =
    .aria-label = Pinler
# Shown in place of the row while the Workspace has no pin.
home-favorites-empty = Bu Workspace’teki pinler burada görünür.
# The button in an open folder that opens every favorite the folder holds.
home-favorites-open-all = Tümünü aç
home-favorites-folder-empty = Bu klasör boş.
# The switch at the page's foot that shows or hides the row.
home-favorites-switch = Pinleri göster
home-private-note = Gizli pencere. { -brand-short-name } geçmiş tutmaz, bu pencerenin sekmelerini de hatırlamaz ve eşitlemez. Çerezler ve site verileri, siz gizli pencereyi kapatana kadar kalır.
