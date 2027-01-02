# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Her site için varsayılanlar
settings-sites-defaults-description = Siz bir site için tercih yapana kadar site bu varsayılanlara uyar.
settings-sites-defaults-javascript = Her sitede JavaScript çalıştır
settings-sites-defaults-javascript-description = Adres çubuğunun yanındaki JavaScript düğmesi, JavaScript’i tek bir site için açar veya kapatır.
settings-sites-defaults-media = Kendiliğinden başlayan video ve ses
settings-sites-defaults-permissions = İzinler

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name }, bu gizli pencerede her site için yaptığınız tercihleri siz pencereyi kapatana kadar saklar.
# The accessible name of the list.
settings-sites-list-label = Siteleriniz
# The heading over the list of sites.
settings-sites-heading = Siteleriniz
settings-sites-search = Site bul
settings-sites-add = Site ekle
settings-sites-empty-title = Henüz site yok
settings-sites-empty-body = Bir site, siz site için bir tercih yaptığınızda veya { -brand-short-name } sitenin yakınlaştırma düzeyini, yazım denetimi dilini, yükleme klasörünü, çerezlerini ya da başka verilerini bu cihazda sakladığında listelenir.
settings-sites-empty-body-private = Bir site, siz bu pencerede site için bir tercih yaptığınızda listelenir.
settings-sites-no-match-title = "{ $typed }" ile eşleşen site yok
settings-sites-no-match-body = Yazımı kontrol edin veya başka bir kelime deneyin.
settings-sites-no-kind-title = Bu türde site yok
settings-sites-no-kind-body = Gösterilecek başka bir site türü seçin.
settings-sites-show-all = Tüm siteleri göster
settings-sites-show-more = { $count } site daha göster
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Göster
settings-sites-filter-all = Tüm siteler
settings-sites-filter-off = Tüm korumalar kapalı
settings-sites-filter-fingerprinting = Parmak izi koruması kapalı
settings-sites-filter-exceptions = Parmak izi istisnaları
settings-sites-filter-hidden = Kaldırılan öğeler
settings-sites-filter-js-allow = JavaScript’e izin verilenler
settings-sites-filter-js-block = JavaScript engellenenler
settings-sites-filter-permissions = İzinleri olanlar
settings-sites-filter-extensions = Uzantı ayarı olanlar
settings-sites-filter-media =
    { $choice ->
        [allow] Video ve ses: Her zaman izin ver
        [ask] Video ve ses: Önce sor
       *[block] Video ve ses: Her zaman reddet
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Tüm korumalar açık
settings-sites-protections-full = Tüm korumalar açık, Mozilla’nın düzeltmesi olmadan
settings-sites-protections-fingerprinting = Parmak izi koruması kapalı
settings-sites-protections-off = Tüm korumalar kapalı

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Site veya adres
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Site ekle
settings-sites-add-empty = Bir site yazın veya bir adres yapıştırın.
settings-sites-add-invalid = ebay.co.uk gibi bir site girin veya bir adres yapıştırın.
settings-sites-add-covers = { $site } ayarları, { $site } sitesindeki her adresi kapsar.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Parmak izi istisnaları: { $list }
settings-sites-differs-insecure = Site güvenli olmadığında uyarı göstermeden açılır
settings-sites-differs-media =
    { $choice ->
        [allow] Video ve ses: her zaman izin ver
        [ask] Video ve ses: önce sor
       *[block] Video ve ses: her zaman reddet
    }
settings-sites-differs-js-allow = JavaScript’e izin verildi
settings-sites-differs-js-block = JavaScript engellendi
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } öğe kaldırıldı
       *[other] { $count } öğe kaldırıldı
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } açık
       *[off] { $name } kapalı
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } öğe yeniden gösteriliyor
       *[other] { $count } öğe yeniden gösteriliyor
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Yalnızca bu sitedeki adresler için ayarlar var
settings-sites-remove = Kaldır
# The accessible name of settings-sites-remove.
settings-sites-remove-label = { $site } tercihlerini kaldır
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = { $site } sitesini varsayılanlara döndürür. Çerezler ve oturumlar kalır.
settings-sites-remove-title-host = { $host } tercihlerini kaldırır. Her şey yeniden { $site } ayarlarından gelir.
settings-sites-remove-title-with-hosts = { $site } sitesini varsayılanlara döndürür. { $site } sitesindeki adresler kendi tercihlerini korur. Çerezler ve oturumlar kalır.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } kaldırıldı.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = { $site } tercihleri kaldırılsın mı?
settings-sites-reset-body =
    { $count ->
        [one] { $site } tercihleri varsayılanlara döner ve { -brand-short-name }, { $site } sitesinin kaldırılan öğe kuralını Filtrelerim’den siler.
       *[other] { $site } tercihleri varsayılanlara döner ve { -brand-short-name }, { $site } sitesinin { $count } kaldırılan öğe kuralını Filtrelerim’den siler.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] { $site } tercihleri ve parmak izi istisnaları varsayılanlara döner ve { -brand-short-name }, { $site } sitesinin kaldırılan öğe kuralını Filtrelerim’den siler.
       *[other] { $site } tercihleri ve parmak izi istisnaları varsayılanlara döner ve { -brand-short-name }, { $site } sitesinin { $count } kaldırılan öğe kuralını Filtrelerim’den siler.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Kaldır ve { $count } kuralı sil
       *[other] Kaldır ve { $count } kuralı sil
    }
settings-sites-reset-keeps = Çerezler, oturumlar ve site verileri kalır. Oturumunuz açık kalır.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Bir indirmeyi durdurur
settings-sites-hidden-show = Yeniden göster
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Yeniden göster: { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Filtrelerim’de aç

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } ve { $count } tercih daha
       *[other] { $first } ve { $count } tercih daha
    }
settings-sites-page-stored-zoom-first = Yakınlaştırma %{ $percent }
settings-sites-page-stored-zoom-later = yakınlaştırma %{ $percent }
settings-sites-page-stored-spellcheck-first = Yazım denetimi dili: { $language }
settings-sites-page-stored-spellcheck-later = yazım denetimi dili: { $language }
settings-sites-page-stored-upload-first = Yükleme klasörü hatırlanıyor
settings-sites-page-stored-upload-later = yükleme klasörü hatırlanıyor
settings-sites-page-stored-data-first = { $size } site verisi
settings-sites-page-stored-data-later = { $size } site verisi
settings-sites-page-stored-cookies-first = Çerezler
settings-sites-page-stored-cookies-later = çerezler
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Siteler
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Ayarlar
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Diğer
# The accessible name of that button.
settings-sites-page-more-label = Bu site için diğer seçenekler
# The menu's item.
settings-sites-page-add-address-item = Adres ekle…
settings-sites-page-private-note = Bu sitede yapılan değişiklikler siz bu gizli pencereyi kapatana kadar geçerlidir
settings-sites-page-nothing-saved = { $site } için kayıtlı bir şey yok.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Geçerli olduğu yer
settings-sites-page-scope-whole = Tüm site
# The last choice in that menu.
settings-sites-page-scope-add-address = Adres ekle…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = { $site } sitesindeki adres
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Adres ekle
settings-sites-page-add-address-covers-host = İzinler yalnızca { $address } için kaydedilir. Diğer ayarlar { $host } adresini kapsar.
settings-sites-page-add-address-covers-site = İzinler yalnızca { $address } için kaydedilir. Diğer ayarlar tüm siteyi kapsar.
settings-sites-page-add-address-empty = { $site } sitesindeki bir adresi yazın.
settings-sites-page-add-address-invalid = { $site } sitesindeki bir adresi girin.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Tüm site
settings-sites-page-whole-note = Bu ayarlar { $site } sitesindeki her adresi kapsar.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = { $host } için
settings-sites-page-host-note = { $host } için ayarlanmamış her şey tüm sitenin ayarına uyar.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Varsayılan
settings-sites-page-protections = Korumalar
settings-sites-page-protections-description = Korumalar takip kodlarını ve reklamları engeller, parmak izi toplamaya karşı koyar.
settings-sites-page-media = Video ve ses
settings-sites-page-media-default =
    { $choice ->
        [allow] Tüm siteler için varsayılan: Her zaman izin ver
        [ask] Tüm siteler için varsayılan: Önce sor
       *[block] Tüm siteler için varsayılan: Her zaman reddet
    }
settings-sites-page-exceptions = Parmak izi istisnaları
settings-sites-page-exceptions-description = Bu listedeki betikler cihazınızın ayrıntılarını okuyabilir.
settings-sites-page-exceptions-protection-off = Bu site için parmak izi koruması kapalı olduğundan site her değeri okuyabilir.
settings-sites-page-exceptions-private = Gizli pencereler parmak izi istisnalarını saklayamaz.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = İzin verildi
settings-sites-page-javascript-blocked = Engellendi
settings-sites-page-javascript-default-allowed = Tüm siteler için varsayılan: izin verildi
settings-sites-page-javascript-default-blocked = Tüm siteler için varsayılan: engellendi
settings-sites-page-keep-links = Bağlantıları bu sekmede tut
settings-sites-page-keep-links-description = { $site } sayfaları arasındaki bağlantılar yeni sekme veya pencere açamaz.
settings-sites-page-identify-as-chrome = Chrome olarak tanıt
settings-sites-page-identify-as-chrome-description = Bu siteye Chrome kullandığınızı söyler. Bazı siteler diğer tarayıcıları engeller veya diğer tarayıcılarda düzgün çalışmaz. Bu ayarı değiştirmek sitenin açık sekmelerini tazeler.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Uzantılar

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = İzinler
settings-sites-page-permissions-description = Bu izinler her Workspace’te geçerlidir.
settings-sites-page-permissions-none = { $site } için kayıtlı izin yok.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label }, { $scheme } sayfalarında
settings-sites-page-permission-name-address = { $label }, { $address } için
settings-sites-page-permission-name-scheme-address = { $label }, { $scheme } sayfalarında, { $address } için
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Varsayılan ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = İzin ver
settings-sites-page-cookie-block = Engelle
settings-sites-page-permission-granted-by-default = { -brand-short-name } bu izni varsayılan olarak verir
settings-sites-page-permission-cookie-exception = Çerez ayarınıza bir istisna

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Kaldırılan öğeler
settings-sites-page-hidden-every-port = Kaldırılan öğeler, { $host } adresinin her bağlantı noktasında kaldırılmış kalır.
settings-sites-page-hidden-empty-title = Henüz bir şey kaldırılmadı
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = “Bu siteden kaldır” ile bu siteden kaldırdığınız bölümler burada görünür.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } ayrıca tüm site için geçerli { $count } kurala uyar.
       *[other] { $host } ayrıca tüm site için geçerli { $count } kurala uyar.
    }
settings-sites-page-markup = Markup notları
settings-sites-page-markup-empty-title = Markup notu yok
settings-sites-page-markup-empty-body = Bu sitenin sayfalarında Markup ile oluşturduğunuz notlar burada görünür.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } not
       *[other] { $count } not
    }
settings-sites-page-markup-open = Aç
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Aç: { $page }
settings-sites-page-markup-clear = Markup notlarını temizle
settings-sites-page-markup-clear-title = { $site } sitesindeki Markup notları temizlensin mi?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } not ve notun yanıtları her cihazdan silinecek.
       *[other] { $count } not ve notların yanıtları her cihazdan silinecek.
    }
settings-sites-page-markup-clear-confirm = Temizle
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Kaldır
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Kaldırıldı
settings-sites-page-style-undo = Geri al
settings-sites-page-style-inherited-site = { $style }. Bu Colorshift tüm site için kayıtlı.
settings-sites-page-style-inherited-host = { $style }. Bu Colorshift { $host } için kayıtlı.
settings-sites-page-style-empty-title = Henüz Colorshift yok
settings-sites-page-style-empty-body = Colorshift ile seçtiğiniz renkler, tema ve yazı tipi burada görünür.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Site verileri
settings-sites-page-data-reading = Depolanan veriler hâlâ okunuyor. Okuma bitince Workspace’ler ve boyutlar burada görünür.
settings-sites-page-data-reading-slow = Depolanan verilerin okunması biraz zaman alıyor.
settings-sites-page-data-empty-title = Çerez veya site verisi yok
settings-sites-page-data-empty-body = Bu sitenin bu cihazda depoladıkları burada görünür.
settings-sites-page-data-shared = Ortak çerez deposu
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Yalıtılmış
# A Workspace with no name.
settings-sites-page-data-untitled = Adsız Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Kaldırılmış Workspace
settings-sites-page-data-removed-description = Workspace silindi
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Yalnızca çerezler
settings-sites-page-data-clear = Temizle
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Temizle: { $name }
settings-sites-page-data-not-cleared = Temizlenmedi. { -brand-short-name } diske yazamadı.
settings-sites-page-data-clear-again = Yeniden dene
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Temizlemeyi yeniden dene: { $name }
settings-sites-page-data-clear-everywhere = Her yerde temizle
settings-sites-page-clear-everywhere-title = { $site } her yerde temizlensin mi?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Temizlerseniz her Workspace’te { $site } oturumunuz kapanır.
settings-sites-page-clear-everywhere-body = Temizlerseniz her Workspace’te { $site } oturumunuz kapanır ve sitenin çerezleri ile site verileri silinir.
settings-sites-page-clear-everywhere-body-size = Temizlerseniz her Workspace’te { $site } oturumunuz kapanır ve { $size } çerez ve site verisi silinir.
settings-sites-page-clear-everywhere-body-places = Temizlerseniz her Workspace’te { $site } oturumunuz kapanır ve sitenin çerezleri ile site verileri şu yerlerden silinir: { $places }.
settings-sites-page-clear-everywhere-body-size-places = Temizlerseniz her Workspace’te { $site } oturumunuz kapanır ve { $size } çerez ve site verisi şu yerlerden silinir: { $places }.
settings-sites-page-clear-everywhere-confirm = Temizle ve oturumu kapat
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = ortak çerez deposu
settings-sites-page-data-place-removed = kaldırılmış bir Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Bu siteyi unut
settings-sites-page-forget-description = { -brand-short-name } tarayıcısının { $site } için her Workspace’te tuttuğu her şeyi temizler.
settings-sites-page-forget-nothing = Unutulacak bir şey yok.
settings-sites-page-forget-button = Unut…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } unutuldu
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Yeniden dene
