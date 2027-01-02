# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Ayarlar
# The name of the list of categories, said by a screen reader.
settings-page-nav = Ayarlar
# The search field's name and the words in it while it is empty.
settings-page-search = Ayarlarda bul
# The name of the button that opens the user's Sval Card.
settings-page-card = { -brand-short-name } kartınız
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Eşleşen ayar yok
settings-page-no-results-body = Yazımı kontrol edin veya başka bir kelime deneyin.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Gelişmiş

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Vazgeç
# Adds the item typed into a row that adds to a list.
settings-ui-add = Ekle
# Beside a line that says what just changed.
settings-ui-undo = Geri al
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } / { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Geri: { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Genel
settings-pane-appearance = Görünüm
settings-pane-tabs = Sekmeler
settings-pane-links = Bağlantılar
settings-pane-search = Arama ve Launcher
settings-pane-downloads = İndirilenler
settings-pane-privacy = Gizlilik ve koruma
settings-pane-browsing-data = Geçmiş ve veriler
settings-pane-passwords = Parolalar
settings-pane-sites = Siteler
settings-pane-extensions = Uzantılar
settings-pane-agents = Ajanlar
settings-pane-devices = Eşitleme ve cihazlar
settings-pane-keyboard = Klavye kısayolları
settings-pane-about = { -brand-short-name } hakkında
# A page that opens from History and data.
settings-pane-history = Geçmiş

## Headings over a group of a category's sections

settings-heading-accessibility = Erişilebilirlik
settings-heading-blocking = Engelleme ve takip
settings-heading-connections = Bağlantılar
settings-heading-warnings = Uyarılar

## General: Default browser

settings-default-is = { -brand-short-name } varsayılan tarayıcınız.
settings-default-is-not = { -brand-short-name } varsayılan tarayıcınız değil.
settings-default-keywords = varsayılan tarayıcı denetimi kontrol default browser check
settings-default-check-label = { -brand-short-name } açılırken denetle
settings-default-check-description = Başka bir tarayıcı varsayılan olduysa { -brand-short-name } geri dönmek isteyip istemediğinizi sorar.

## General: New tabs

settings-new-tabs-label = Yeni sekmeler
settings-new-tabs-description = Hiç sekmesi olmayan bir Workspace de yeni bir sekmeyle başlar.
settings-new-tabs-keywords = giriş sayfası ana sayfa başlangıç yeni sekme yeni pencere boş adres home page homepage new tab new window blank address
settings-new-tabs-open-with = Yeni sekmelerde açılacak sayfa
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name } Başlangıç
settings-new-tabs-blank = Boş sayfa
settings-new-tabs-custom = Sizin seçtiğiniz bir sayfa
settings-new-tabs-address = Sayfanın adresi
settings-new-tabs-favorites = Pinleri { -brand-short-name } Başlangıç sayfasında göster

## General: Confirmations

settings-confirmations-label = Onaylar
settings-confirmations-keywords = çık çıkış uyar onayla sor sekmeler quit warn confirm ask tabs
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = { $key } ile çıkmadan önce sor
settings-confirmations-many-tabs = Aynı anda çok sayıda sekme açmadan önce sor

## General: Sval's language, Website language and Spelling

settings-language-label = { -brand-short-name } dili
settings-language-description = { -brand-short-name } menülerinin, mesajlarının ve bildirimlerinin dili.
settings-language-preferred = Dil
settings-language-keywords = dil yerel çeviri language locale translation
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } şu dili indiriyor: { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } şu dili indiremedi: { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } diğer dilleri yükleyemedi.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Yeniden dene
settings-website-language-label = Web sitesi dili
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Birkaç dilde sunulan web siteleri bu listedeki ilk dili kullanır. Web sitelerinin diğer dillere de başvurabilmesi için Gizlilik ve koruma › Parmak izi bölümünde “Sitelere tüm dillerinizi bildir”i açın.
settings-website-language-keywords = dil yerel web siteleri sayfalar language locale websites pages
settings-website-language-order = Sırasıyla diller
settings-website-language-add = Dil ekle
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Dil ekle
settings-website-language-add-placeholder = Dillerde ara
settings-website-language-add-none = Eşleşen dil yok.
settings-spelling-label = Yazım denetimi
settings-spelling-keywords = yazım denetimi imla sözlük sözlükler spell check dictionary dictionaries
settings-spelling-installed = Yüklü sözlükler
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = { -brand-short-name } ile birlikte gelir
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Kaldır: { $name }
settings-spelling-more = Daha fazla sözlük al

## General: Media

settings-media-pip-label = Videolarda görüntü içinde görüntü düğmesini göster
settings-media-pip-description = Görüntü içinde görüntü, bir videoyu diğer pencerelerinizin üstünde duran küçük bir pencerede oynatır.
settings-media-pip-switching = Sekme değiştirdiğinizde oynayan videoyu görüntü içinde görüntü moduna al
settings-media-drm-label = Kopya korumalı videoları oynat (DRM)
settings-media-drm-description = Netflix gibi yayın hizmetleri video oynatmak için DRM’ye ihtiyaç duyar. DRM’yi açtığınızda { -brand-short-name }, Google’ın Widevine yazılımını indirir.
settings-media-keys-label = Oynatılan medyayı medya tuşlarıyla kontrol et
settings-media-keys-description = Klavyenizdeki veya kulaklığınızdaki oynat, duraklat ve atla tuşları, siz başka bir uygulamadayken bile { -brand-short-name } tarayıcısında çalışır.

## Appearance: Theme

settings-theme-label = Tema
settings-theme-description = { -brand-short-name } ve koyu sürümü olan web siteleri için açık veya koyu temayı seçin.
settings-theme-follow-system = Sisteme uy
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Omarchy tema renklerini kullan
settings-theme-omarchy-description = { -brand-short-name } pencereleri Omarchy temanızın arka planından başlar ve her Workspace’in rengine doğru geçiş yapar.
settings-theme-transparency-label = Workspace saydamlığını göster
settings-theme-transparency-description = { -brand-short-name } pencerelerini, menülerini ve iletişim kutularını bu cihazda opak yapmak için bu ayarı kapatın. Böylece { -brand-short-name } grafik yongasını daha az kullanır.
settings-theme-manage = Temaları yönet

## Appearance: Accessibility

settings-text-size-label = Metin boyutu
settings-text-size-description = { -brand-short-name } pencerelerindeki, menülerindeki ve iletişim kutularındaki metnin ne kadar büyük olacağını seçin. Web siteleri aynı boyutta kalır.
settings-text-size-keywords = büyük daha büyük yazı tipi erişilebilirlik bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = %{ $percent }
settings-zoom-label = Yakınlaştırma
settings-zoom-description = Web siteleri bu boyutta açılır.
settings-zoom-default = Varsayılan yakınlaştırma
settings-fonts-label = Yazı tipleri
settings-fonts-description = Web siteleri kendi yazı tiplerini seçmediğinde bu yazı tipini ve boyutu kullanır.
settings-fonts-font = Yazı tipi
settings-fonts-size = Boyut
settings-fonts-more = Diğer yazı tipi ayarları
settings-colors-label = Renkler ve bağlantılar
settings-colors-description = Daha tutarlı bir kontrast için { -brand-short-name } her web sitesini sizin seçtiğiniz renklerle gösterebilir.
settings-colors-replace = Web sitelerinin renklerini sizinkilerle değiştir
settings-colors-replace-auto = Yalnızca sisteminiz daha fazla kontrast istediğinde
settings-colors-replace-never = Asla
settings-colors-replace-always = Her zaman
settings-colors-choose = Renkleri seç…
settings-scrolling-label = Kaydırma
settings-scrolling-keywords = akıcı kaydırma otomatik kaydırma smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Otomatik kaydırmayı kullan
settings-scrolling-autoscroll-description = Bir sayfada farenin orta düğmesine tıklayın, ardından kaydırmak için işaretçiyi hareket ettirin.
settings-keyboard-nav-label = Web sayfalarında klavye
settings-keyboard-nav-keywords = tab tuşu odak imleç tuşları metin imleci yazarken bul tab key focus cursor keys caret find as you type
settings-keyboard-nav-caret-label = Sayfalarda metin imleciyle gezin
settings-keyboard-nav-caret-description = Ok tuşları, bir belgedeki gibi imleci sayfanın metni içinde hareket ettirir.
settings-keyboard-nav-find-typing = Yazmaya başlar başlamaz sayfada metin bul

## Search and Launcher

settings-search-before-label = Yazmadan önce
settings-search-before-description = Siz yazmadan önce Launcher’ın son sekmelerinizle birlikte neleri listeleyeceğini seçin.
settings-search-before-keywords = adres çubuğu launcher boş sık ziyaret edilen siteler son address bar empty frequent sites recent
settings-search-before-frequent = Sık ziyaret edilen siteler
settings-search-before-recent = Son aramalar
settings-search-engines-label = Arama motorları
settings-search-engines-description = Başka bir arama motoruyla aramak için Launcher’a önce motorun anahtar kelimesini, sonra aramanızı yazın.
settings-search-engines-keywords = varsayılan arama motoru kısayollar anahtar kelimeler default search engine shortcuts keywords
settings-search-engines-default = Varsayılan arama motoru

## Downloads

settings-downloads-folder-label = İndirmeleri kaydetme
settings-downloads-folder-description = { -brand-short-name } indirmeleri bu klasöre kaydeder.
settings-downloads-always-ask = Her dosyanın nereye kaydedileceğini sor
settings-file-types-label = Dosyalar ve uygulamalar
settings-file-types-description = { -brand-short-name } tarayıcısının her dosya türüyle ve e-posta bağlantıları gibi başka bir uygulamayı açan bağlantılarla ne yapacağını seçin.
settings-file-types-other = Diğer tüm dosya türleri için
settings-file-types-other-save = Dosyayı kaydet
settings-file-types-other-ask = Dosyanın açılacağını mı kaydedileceğini mi sor

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Güvenli bağlantılar
settings-https-description = Güvenli bağlantı, ağınızdaki başkalarının bir sayfayı okumasını veya değiştirmesini önler. Bir site güvenli bağlantı olmadan yüklenmeden önce sorulmasına Yalnızca HTTPS modu denir.
settings-https-ask = Güvenli bağlantısı olmayan bir siteyi yüklemeden önce sor
settings-https-ask-every-window = Her pencerede
settings-https-ask-private = Yalnızca gizli pencerelerde
settings-https-ask-never = Asla
settings-https-ask-never-description = { -brand-short-name } bazı siteler için yine de güvenli bağlantı kullanır.
settings-https-exceptions = Güvenli bağlantı olmadan yüklenmesine izin verilen siteler
settings-dangerous-label = Tehlikeli siteler ve indirmeler
settings-dangerous-description = { -brand-short-name }, siteleri ve indirmeleri bilinen dolandırıcılık ve zararlı yazılım listeleriyle karşılaştırır.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Bunlardan herhangi biri kapalıyken dolandırıcılığa, zararlı sitelere ve tehlikeli indirmelere karşı daha az korunursunuz.
settings-dangerous-sites = Tehlikeli ve aldatıcı siteleri engelle
settings-dangerous-downloads = Tehlikeli indirmeleri engelle
settings-dangerous-uncommon = İstenmeyen ve bilinmeyen yazılımlar hakkında uyar

## History and data: History

settings-history-label = Geçmiş
settings-history-description = Siz kapattıktan sonra { -brand-short-name } tarayıcısının neleri hatırlayacağını seçin.
settings-history-remember = Geçmişi hatırla
settings-history-custom = Yalnızca seçtiklerinizi hatırla
settings-history-never = Geçmişi asla hatırlama
settings-history-never-description = { -brand-short-name } ziyaret ettiğiniz sayfaları, indirmelerinizi ve arama kutularına ve formlara yazdıklarınızı kaydetmeyi bırakır. Daha önce kaydedilen geçmiş, siz temizleyene kadar kalır.
settings-history-choices-label = { -brand-short-name } neleri hatırlasın
settings-history-choices-description = { -brand-short-name } tarayıcısının gezinti, indirme, arama ve form geçmişinizi kaydedip kaydetmeyeceğini seçin.

## Privacy and protection: Advanced

settings-certificates-label = Sertifikalar
settings-certificates-description = Sertifika, güvenli bir bağlantının gerçek web sitesine ulaştığını kanıtlar.
settings-certificates-third-party-label = Bu cihazda yüklü kök sertifikalara güven
settings-certificates-third-party-description = Güvenlik yazılımları ve iş yerleri, güvenli bağlantıları denetlemek için kendi sertifikalarını yükler.
settings-proxy-label = Vekil sunucu
settings-proxy-description = Vekil sunucu, { -brand-short-name } ile internet arasında durur. İş yerinizin çalıştırdığı bir vekil sunucu buna örnektir.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Güncellemeleri yükleme
settings-help-label = Yardım
settings-help-docs = { -brand-short-name } belgeleri
settings-help-privacy = Gizlilik politikası
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = Reddit’te r/Sval
settings-help-bluesky = Bluesky’da { -brand-short-name }
settings-import-export-label = İçe ve dışa aktarma
settings-import-export-description = Sekmelerinizi, Favorilerinizi ve geçmişinizi başka bir tarayıcıdan getirin veya başka bir tarayıcıya götürün.

## General: Battery and performance

settings-battery-label = Pil ve performans
settings-battery-keywords = pil tasarrufu güç enerji şarj prizde performans donanım ivmelenmesi battery saver power energy plugged unplugged performance hardware acceleration
settings-battery-saver-label = Pil tasarrufunu aç
settings-battery-saver-description = Pil tasarrufu pilinizin daha uzun dayanmasını sağlar. Pil tasarrufu açıkken { -brand-short-name } hızlı ekranlarda daha az kare çizer, arka plandaki sekmeleri yavaşlatır ve bir Workspace’i siz ayrıldıktan 30 dakika sonra uyutur.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Bu cihaz pille çalışırken
settings-battery-saver-always = Her zaman
settings-battery-saver-never = Asla
settings-battery-acceleration-label = Donanım ivmelenmesini kullan
settings-battery-acceleration-description = { -brand-short-name }, sayfaları ve videoları bu cihazın grafik yongasıyla çizer. Sayfalar yanlış görünüyorsa veya video takılıyorsa donanım ivmelenmesini kapatıp { -brand-short-name } tarayıcısını yeniden başlatın.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Pil tasarrufu açık
settings-battery-notice-body = { -brand-short-name } hızlı ekranlarda daha az kare çizer, arka plandaki sekmeleri yavaşlatır ve bir Workspace’i siz ayrıldıktan 30 dakika sonra uyutur.
settings-battery-notice-settings = Pil tasarrufu ayarları
settings-battery-notice-off = Şimdilik kapat

## Appearance: Workspace panel

settings-panel-label = Workspace paneli
settings-panel-description = Workspace paneli, sekmelerinizin ve gruplarınızın durduğu yerdir.
settings-panel-keywords = panel taraf sol sağ kenar pinler satırlar çizgiler side left right edge pins rows lines
settings-panel-side-label = Pencerenin tarafı
settings-panel-side-left = Sol
settings-panel-side-right = Sağ
settings-panel-side-failed = Workspace paneli taşınamadı.
settings-panel-reveal-label = Gizli Workspace panelini pencerenin kenarında göster
settings-panel-reveal-description = Workspace panelini geri getirmek için işaretçiyi pencerenin kenarında tutun.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Workspace paneli gizliyken araç çubuğuna fareyle ulaşmanın yolu da işaretçiyi kenarda tutmaktır.
settings-panel-pins-rows = Gösterilecek pin satırı sayısı

## Appearance: Workspace switcher

settings-switcher-label = Workspace değiştirici
settings-switcher-description = Değiştirici, Workspace panelinin en üstünde durur ve sizi bir Workspace’ten diğerine götürür.
settings-switcher-keywords = değiştirici şerit menü adlar kaydır workspace çalışma alanı switcher strip menu names scroll workspaces
settings-switcher-show-as = Workspace’lerinizin gösterim şekli
settings-switcher-menu = Menü
settings-switcher-menu-description = Bulunduğunuz Workspace’in adını gösteren ve Workspace listenizi açan bir düğme.
settings-switcher-strip = Şerit
settings-switcher-strip-description = Tüm Workspace’lerinizin bulunduğu bir satır.
settings-switcher-names-label = Şeritteki Workspace adları
settings-switcher-names-all = Her Workspace
settings-switcher-names-current = Yalnızca geçerli Workspace
settings-switcher-names-none = Yok
settings-switcher-names-none-description = Workspace’in adını görmek için işaretçiyi Workspace’in simgesine getirin.
settings-switcher-name-place-label = Workspace adının duracağı yer
settings-switcher-name-place-below = Simgenin altında
settings-switcher-name-place-beside = Simgenin yanında
settings-switcher-wheel-label = Şeridin üzerinde fare veya dokunmatik yüzeyle kaydırma
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Şeridi kaydırır
settings-switcher-wheel-switch = Workspace değiştirir

## Appearance: Address bar and toolbar

settings-toolbar-label = Adres çubuğu ve araç çubuğu
settings-toolbar-keywords = adres araç çubuğu zero-g yüzen tam ekran address toolbar floating full screen
settings-toolbar-place-label = Adres çubuğunun ve araç çubuğunun duracağı yer
settings-toolbar-place-above = Pencerenin üstünde
settings-toolbar-place-above-description = Adres çubuğu ve araç çubuğu düğmeleri pencerenin üstünde bir sıra hâlinde durur.
settings-toolbar-place-panel = Workspace panelinde
settings-toolbar-place-panel-description = Adres çubuğu ve araç çubuğu düğmeleri Workspace panelinin üstünde durur, sayfa da pencerenin tüm yüksekliğini kaplar.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Workspace paneli gizlenir, adres çubuğu ve site denetimleri de sayfanın üst kısmında cam bir çubukta yüzer.
settings-toolbar-fullscreen-autohide = Tam ekranda araç çubuğunu gizle

## Appearance: Addresses in the address bar

settings-address-display-label = Adres çubuğundaki adresler
settings-address-display-keywords = adres url alan adı yol tam arama terimleri address domain path full search terms
settings-address-display-how-much = Sayfa adresinin ne kadarı gösterilsin
settings-address-display-domain = Site adı
settings-address-display-path = Site ve yol
settings-address-display-full = Tam adres
settings-address-display-search-terms = Arama sonuçları sayfasında adres yerine arama kelimelerinizi göster

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Adres çubuğu düğmeleri
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Her sitede adres çubuğunda duracak düğmeleri seçin. Bir düğmeyi Site ayarları menüsünden de sabitleyebilirsiniz.
settings-address-pins-keywords = sabitle araç çubuğu düğmeler javascript snip kaldır markup colorshift temiz adres pin toolbar buttons remove clean address
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Bulunduğunuz site için JavaScript’i açar veya kapatır, ardından sekmeyi tazeler.
settings-address-pin-remove = Bu siteden kaldır
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Filtrelerim’deki bir kural olarak, bir sitenin bir bölümünü her ziyaretinizde kaldırır.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Açık sayfanın bir bölümünü siz sayfayı tazeleyene kadar kaldırır.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Sayfaya yapılacaklar, yorumlar ve vurgular ekleyin ve bunları paylaşın.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Bulunduğunuz sitenin sizin için nasıl göründüğünü değiştirir.
settings-address-pin-clean-address = Temiz adresi kopyala
settings-address-pin-clean-address-description = Sayfanın adresini, sitelerin bağlantılara eklediği takip kodları olmadan kopyalar.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = macOS’teki “Saydamlığı azalt” ayarı açık.
settings-transparency-system-windows = Windows’taki “Saydamlık efektleri” ayarı kapalı.
settings-transparency-system-linux = Masaüstünüzün yüksek kontrast ayarı açık.
settings-transparency-unsupported-windows = Saydamlık için Windows 11 sürüm 22H2 veya sonrası gerekir.
settings-transparency-unsupported-linux = Saydamlık Linux masaüstünüzde çalışmıyor.
# settings-theme-transparency-label is off.
settings-transparency-off = Saydamlık bu cihazda kapalı.

## Tabs: Idle tabs

settings-archive-label = Pasif sekmeler
# "Archived Tabs" is a part of the History window.
settings-archive-description = Hiçbir cihazda kullanmadığınız sekmeler Workspace’lerinden çıkar. Bu sekmeleri Geçmiş’te, Arşivlenen sekmeler altında bulursunuz.
settings-archive-keywords = arşiv arşivle pasif sekmeler otomatik kapat kullanılmayan gruplar split asla archive idle tabs auto close unused groups splits never
settings-archive-tabs = Workspace’lerdeki pasif sekmeleri arşivle
# A menu of the four times below follows this label.
settings-archive-tabs-after = Bir sekmenin pasif sayılacağı süre
settings-archive-tabs-after-12h = 12 saat
settings-archive-tabs-after-24h = 24 saat
settings-archive-tabs-after-7d = 7 gün
settings-archive-tabs-after-30d = 30 gün
settings-archive-groups-label = Gruplardaki ve Split’lerdeki sekmeleri de arşivle
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = “Asla arşivleme” olarak ayarladığınız bir sekme Workspace’inde kalır.
# A menu of numbers of days follows this label.
settings-archive-keep = Arşivlenen sekmelerin saklanacağı süre
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } gün
       *[other] { $days } gün
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Pasif Peek’leri arşivle
# A menu of the four times below follows this label.
settings-archive-peeks-after = Bir Peek’in pasif sayılacağı süre
settings-archive-peeks-after-hour = 1 saat
settings-archive-peeks-after-six-hours = 6 saat
settings-archive-peeks-after-day = 1 gün
settings-archive-peeks-after-week = 1 hafta

## Tabs: Satellite Feeds

settings-feeds-label = Satellite Feed’ler
settings-feeds-keywords = satellite feed akış rss atom okundu gizle gönderiler feeds read hide posts
settings-feeds-hide-read = RSS gönderilerini okuduktan sonra gizle

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Sekme ve Workspace değiştirme
settings-tab-switching-keywords = sekme önizleme üzerine gelme ctrl tab son kaydırma workspace çalışma alanı preview hover recent swipe workspaces
settings-tab-switching-preview-label = İşaretçiyi bir sekmenin üzerine getirdiğinizde önizleme göster
settings-tab-switching-preview-description = Önizleme, bir sekmeye klavyeyle geçtiğinizde de görünür.
settings-tab-switching-recent-label = { $keys } son kullanılan sekmelere geçsin
settings-tab-switching-recent-description = Daha geriye gitmek için ilk tuşu basılı tutup yeniden Tab tuşuna basın. Bu ayar kapalıyken { $keys } Workspace’teki sonraki sekmeye gider.
settings-tab-switching-swipe-label = Workspace değiştirmek için Workspace panelinin üzerinde yana kaydır
settings-tab-switching-swipe-description = İki parmakla sola veya sağa kaydırın ya da farenizle yana kaydırın. Her kaydırma pencereyi bir Workspace ilerletir. Farenin ana tekerleğini kullanmak için kaydırırken Shift tuşunu basılı tutun.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Komut
settings-keyboard-column-shortcut = Kısayol
settings-keyboard-column-actions = Eylemler
# The buttons beside a shortcut.
settings-keyboard-change = Değiştir
settings-keyboard-cancel = Vazgeç
settings-keyboard-clear = Temizle
settings-keyboard-reset = Sıfırla
# In a shortcut's place for a command that has none.
settings-keyboard-none = Yok
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Kapalı
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Yeni kısayol: { $command }
settings-keyboard-new-shortcut-placeholder = Yeni tuşa basın
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Yeni tıklama: { $command }
settings-keyboard-new-click-placeholder = Tuşları basılı tutup buraya tıklayın
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Kısayol tuşu değil

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Orta tıklama yeni sekme açar
settings-keyboard-click-menu = { $click } sağ tıklama menüsünü açar
settings-keyboard-click-tab = { $click } yeni sekme açar
settings-keyboard-click-peek = { $click } bir Peek açar
settings-keyboard-click-other = { $click } Quick Peek açamaz

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = { $shortcut } kısayolu “{ $command }” komutuna taşınsın mı?
settings-keyboard-conflict-body = { $shortcut } şu anda “{ $other }” komutunun kısayolu. Bu komutun kısayolu kalmayacak.
settings-keyboard-conflict-ok = Kısayolu taşı

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Tüm kısayollar sıfırlansın mı?
settings-keyboard-reset-all-body = Değiştirdiğiniz her kısayol { -brand-short-name } varsayılanına döner.
settings-keyboard-reset-all-ok = Tümünü sıfırla
# The button that asks the question.
settings-keyboard-reset-all = Tüm kısayolları sıfırla
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Bu kısayolları uzantılarınız ekliyor.

## Links: Links from other apps

settings-links-apps-label = Diğer uygulamalardan gelen bağlantılar
settings-links-apps-keywords = peek dış bağlantılar uyar tazele yalıtılmış arşiv pasif external links warn reload isolated archive idle
settings-links-peek-label = Diğer uygulamalardan gelen bağlantıları Peek’te aç
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Peek, uygulamanın üzerinde küçük bir pencerede açılır ve hiçbir Workspace’in parçası değildir. Sayfayı saklamak için sayfayı bir Workspace’te açın.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Diğer uygulamalardan gelen bağlantılar en öndeki pencerede yeni sekme olarak açılır.
settings-links-peek-warn-label = Peek’teki sayfa yeniden yüklenmeden önce uyar
settings-links-peek-warn-description = Peek’teki bir sayfanın, yalıtılmış bir Workspace gibi oturumları farklı olan bir Workspace’te açılabilmesi için yeniden yüklenmesi gerekir. Sayfaya yazdıklarınız kaybolur ve yeniden giriş yapmanız gerekebilir.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Sayfalardaki bağlantılar
settings-links-pages-keywords = quick peek pinler yeni sekme arka plan odak pins new tab background focus
settings-links-quick-peek-label = { $click } ile bağlantıyı Quick Peek’te aç
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Bağlantı geçerli sekmenin üzerinde, sekmenin oturumlarıyla açılır. Tıklamayı değiştirmek için Ayarlar › Klavye kısayolları bölümüne gidin.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Bu ayar kapalıyken { $click }, { -brand-short-name } olmadan nasıl çalışıyorsa öyle çalışır.
settings-links-pins-quick-peek = Bir pindeki bağlantı başka bir siteye gidiyorsa veya yeni sekme açıyorsa bağlantıyı Quick Peek’te aç
settings-links-switch-to-new-tabs = Bir bağlantı yeni sekmede açıldığında yeni sekmeye geç

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Bir kural, bir sitenin diğer uygulamalardan gelen bağlantılarını seçtiğiniz Workspace’e yönlendirir. Eşleşen bir bağlantı, Workspace’in oturumlarıyla bir Peek’te açılır ve Peek’teki düğme sayfayı Workspace’e taşır. Peek’ler kapalıyken veya kuralda “Peek’i atla” açıkken bağlantı Workspace’te yeni sekme olarak açılır. { -brand-short-name } eşleşen ilk kuralı kullanır.
settings-links-rules-keywords = kurallar yönlendirme link docking workspace çalışma alanı rules routing dock
settings-links-rules-empty-title = Henüz kural yok
settings-links-rules-empty-body = Bir sitenin diğer uygulamalardan gelen bağlantılarını bir Workspace’e yönlendirmek için kural ekleyin.
# The name of the list of rules.
settings-links-rules-list = Sırasıyla kurallar
settings-links-rules-add = Kural ekle

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Site
settings-links-rule-kind-contains = Adres şunu içeriyor
# The name of the handle that drags a rule to another place.
settings-links-rule-move = { $number }. kuralı taşı, { $value }
settings-links-rule-edit = { $number }. kuralı düzenle
settings-links-rule-edit-tooltip = Kuralı düzenle
settings-links-rule-delete = { $number }. kuralı sil
settings-links-rule-delete-tooltip = Kuralı sil
settings-links-rule-deleted = { $number }. kural ({ $rule }) silindi.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Bu kural hiçbir zaman uygulanmaz.
settings-links-rule-never-applies-why = { $number }. kural ({ $rule }) her zaman önce eşleşir.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Sekme olarak açılır
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Yalıtılmış: Buradaki siteler diğer Workspace’lerdeki oturumları göremez
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Workspace yok
settings-links-rule-no-workspace-peek = Bu kuralın Workspace’i silindi. Başka bir Workspace seçin, yoksa bağlantılar bir Peek’te açılır.
settings-links-rule-no-workspace-tab = Bu kuralın Workspace’i silindi. Başka bir Workspace seçin, yoksa bağlantılar en öndeki pencerede yeni sekme olarak açılır.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Site veya adresin bir bölümü
settings-links-form-add-name = Kural ekle
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Eşleşme ölçütü
settings-links-form-open-in = Açılacağı yer
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Bir Workspace seçin
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (yalıtılmış)
settings-links-rule-skip-peek = Peek’i atla
settings-links-form-save = Kaydet
settings-links-form-hint-site = notion.so gibi bir site yazın veya bir adres yapıştırın.
settings-links-form-hint-contains = github.com/acme gibi bir adres bölümü yazın.
settings-links-form-invalid-site = notion.so gibi bir site girin veya bir adres yapıştırın.
settings-links-form-invalid-contains = Boşluk olmadan en az 3 karakter kullanın.
settings-links-form-duplicate = { $number }. kural zaten { $rule } için.
settings-links-form-needs-workspace = Bir Workspace seçin.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Başka bir uygulama { $value } sitesine veya { $value } alt alan adlarından birine giden bir bağlantı açtığında { -brand-short-name }, sayfayı “{ $workspace }” oturumlarıyla bir Peek’te açar.
settings-links-form-preview-site-tab = Başka bir uygulama { $value } sitesine veya { $value } alt alan adlarından birine giden bir bağlantı açtığında { -brand-short-name }, sayfayı “{ $workspace }” içinde yeni sekme olarak açar.
settings-links-form-preview-site-skip = Başka bir uygulama { $value } sitesine veya { $value } alt alan adlarından birine giden bir bağlantı açtığında { -brand-short-name }, her zamanki Peek penceresini atlayarak sayfayı “{ $workspace }” içinde yeni sekme olarak açar.
settings-links-form-preview-contains-peek = Başka bir uygulama, adresinde "{ $value }" geçen bir bağlantı açtığında { -brand-short-name }, sayfayı “{ $workspace }” oturumlarıyla bir Peek’te açar.
settings-links-form-preview-contains-tab = Başka bir uygulama, adresinde "{ $value }" geçen bir bağlantı açtığında { -brand-short-name }, sayfayı “{ $workspace }” içinde yeni sekme olarak açar.
settings-links-form-preview-contains-skip = Başka bir uygulama, adresinde "{ $value }" geçen bir bağlantı açtığında { -brand-short-name }, her zamanki Peek penceresini atlayarak sayfayı “{ $workspace }” içinde yeni sekme olarak açar.
settings-links-form-isolated = “{ $workspace }” yalıtılmış.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = { $number }. kural ({ $rule }) her zaman önce eşleştiği için bu kural hiçbir zaman uygulanmaz. Bu kuralı yine de kaydedip { $number }. kuralın üstüne sürükleyebilirsiniz.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Bundan sonra { $numbers } numaralı kural hiçbir zaman uygulanmaz.
       *[other] Bundan sonra { $numbers } numaralı kurallar hiçbir zaman uygulanmaz.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } ve { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = { $number }. kural eklendi.
settings-links-form-saved = { $number }. kural kaydedildi.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Kaydedildi.
settings-kagi-link-not-set = Ayarlanmadı.
settings-kagi-link-refused = Bu bir Kagi Session Link değil. Bağlantıyı Kagi’den yeniden kopyalayın.
settings-kagi-signed-in = Kagi’ye giriş yapıldı.
settings-kagi-sign-in-opened = Açılan pencerede Kagi’ye giriş yapın.
settings-kagi-sign-in = Kagi’ye giriş yap
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Yeniden denetle
settings-kagi-link-lead = Kagi planınızda Privacy Pass yoksa gizli pencerelerde arama yapmak için Session Link’inizi yapıştırın.
settings-kagi-link-label = Kagi Session Link
settings-kagi-link-save = Kaydet
settings-kagi-link-clear = Temizle

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Gizli pencereler: Privacy Pass ile giriş yapıldı. { $count } arama kaldı.
       *[other] Gizli pencereler: Privacy Pass ile giriş yapıldı. { $count } arama kaldı.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Gizli pencereler: Bu ayın Privacy Pass aramalarını kullandınız. Aramalar şu tarihte yenilenir: { $date }.
settings-kagi-private-unsupported-link = Kagi planınızda Privacy Pass olmadığı için gizli pencereler Session Link’inizi kullanır.
settings-kagi-private-unsupported = Kagi planınızda Privacy Pass olmadığı için gizli pencerelerde oturum kapalıdır.
settings-kagi-private-link = Gizli pencereler Session Link’inizi kullanır.
settings-kagi-private-waiting = Kagi Privacy Pass aramalarını gönderdiğinde gizli pencereler giriş yapar.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Gizli pencereler Kagi’ye Privacy Pass ile giriş yapar ve Kagi her ay belirli sayıda aramaya izin verir. Aramalar şu tarihte yenilenir: { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi aramaları tükendi
settings-kagi-tokens-heading = Bu ayın gizli Kagi aramaları tükendi
settings-kagi-tokens-allowance = Gizli pencereler Kagi’ye Privacy Pass ile giriş yapar ve Kagi her ay belirli sayıda aramaya izin verir.
settings-kagi-tokens-normal = Normal pencereler Kagi’de her zamanki gibi arama yapmayı sürdürür.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Reklam ve takip kodu engelleme
settings-blocking-description = { -brand-short-name }, reklamları ve sizi siteden siteye izleyen takip kodlarını engeller. Değişiklikler bir sayfa bir sonraki yüklenişinde geçerli olur.
settings-blocking-keywords = reklam reklamlar reklam engelleyici takip kodları filtre listeleri ublock izin verilen alan adları ads adblock trackers filter lists allowed domains

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Engelleme yok
settings-blocking-level-off-description = { -brand-short-name } reklam ve takip kodu engellemesi kapalı.
settings-blocking-level-balanced = Dengeli engelleme
settings-blocking-level-balanced-description = Reklamları ve takip kodlarını engeller, siteleri nadiren bozar.
settings-blocking-level-strict = Sıkı engelleme
settings-blocking-level-strict-description = Sosyal medya düğmeleri ve dolandırıcılık siteleri gibi daha fazlasını engeller. Bazı siteler bozulabilir.
settings-blocking-level-custom = Özel
settings-blocking-level-custom-description = { -brand-short-name } tarayıcısının hangi reklam ve takip kodu listelerini engelleyeceğini siz seçersiniz ve kendi listelerinizi ekleyebilirsiniz.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Engelleme düzeyi
settings-blocking-level-option-off = Kapalı
settings-blocking-level-option-balanced = Dengeli
settings-blocking-level-option-strict = Sıkı
settings-blocking-level-option-custom = Özel

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Düzey artık Özel ve “{ $level }” listeleriyle başlıyor.
settings-blocking-now-custom-added = Düzey artık Özel ve “{ $level }” listeleriyle başlıyor. { $host } eklendi.
settings-blocking-list-added = { $host } eklendi.
settings-blocking-change-failed = Engelleme değiştirilemedi.
settings-blocking-switched = “{ $level }” düzeyine geçildi.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = “{ $level }” düzeyine geçilsin mi?
settings-blocking-leave-custom-body =
    { $added ->
        [0] “{ $level }” listeleri özel kümenizin yerini alır.
        [one] “{ $level }” listeleri özel kümenizin yerini alır. Eklediğiniz liste kaldırılır.
       *[other] “{ $level }” listeleri özel kümenizin yerini alır. Eklediğiniz { $added } liste kaldırılır.
    }
settings-blocking-leave-custom-ok = “{ $level }” kullan

## The filter lists, shown under Custom

settings-blocking-lists-heading = Filtre listeleri
settings-blocking-lists-add = Liste ekle
settings-blocking-lists-empty-title = Henüz liste yok
settings-blocking-lists-empty-body = Siz adresiyle bir liste ekleyene kadar hiçbir şey engellenmez.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Siz eklediniz
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Bu liste bugün yüklenemedi. { -brand-short-name } { $days } gün önceki kopyayı kullanıyor.
       *[other] Bu liste bugün yüklenemedi. { -brand-short-name } { $days } gün önceki kopyayı kullanıyor.
    }
settings-blocking-list-never-loaded = Bu liste yüklenemedi. Bu listeden henüz hiçbir şey engellenmiyor.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Bu listeyi başka bir cihazda eklediniz. Siz izin verdiğinizde { -brand-short-name } listeyi buraya indirir.
settings-blocking-list-allow = Bu cihazda izin ver
settings-blocking-list-trusted-elsewhere = Bu listeye başka bir cihazda güvendiniz. Listenin bu cihazda güvenilir scriptlet’ler çalıştırabilmesi için listeye burada da güvenin.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Bu listeye güven
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Bu listeye güven: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Kaldır: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } kaldırıldı.

## Adding a list by its address

settings-blocking-add-list-label = Liste adresi
settings-blocking-add-list-name = Filtre listesi ekle
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Listenin engelledikleri
settings-blocking-add-list-empty = Bir filtre listesinin adresini yapıştırın.
settings-blocking-add-list-not-https = https:// ile başlayan bir liste adresi girin.
settings-blocking-add-list-known = { -brand-short-name } bu listeyi zaten biliyor. Listeyi aşağıdan açın.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } listeyi bu adresten alır, listeye başlığındaki adı verir ve listeyi güncel tutar. Liste şu kategoriye girer: { $category }.
settings-blocking-add-list-failed = Bu adres, { -brand-short-name } tarayıcısının ekleyebileceği bir liste değil.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = “{ $name }” güvenilir sayılsın mı?
settings-blocking-trust-warning = Listeyi yayımlayan kişi o zaman her sitede çerez ayarlayabilir, düğmelere tıklayabilir ve yanıtları yeniden yazabilir.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Filtrelerim o zaman her sitede çerez ayarlayabilir, düğmelere tıklayabilir ve yanıtları yeniden yazabilir.
settings-blocking-trust-ok-filters = Filtrelere güven
settings-blocking-trust-ok-list = Listeye güven
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Size sorulurken Filtrelerim başka bir cihazda değişti. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = “{ $name }” listesine izin verilip güvenilsin mi?
settings-blocking-allow-body = Bu liste başka bir cihazda güvenilir sayılıyor. { settings-blocking-trust-warning } Listeye güvenmeden izin verirseniz liste her cihazda güvenilir olmaktan çıkar.
settings-blocking-allow-ok = İzin ver ve güven
settings-blocking-allow-untrusted = Güvenmeden izin ver

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = İzin verilen alan adları
settings-blocking-allowed-add = Alan adı ekle
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name }, hangi sitede olursanız olun bu listedeki alan adlarından gelen her şeye izin verir. Engellemeyi tek bir site için kapatmak isterseniz Ayarlar › Siteler bölümüne gidip siteyi açın.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Engelleme kapalı olduğu için izin verilen alan adlarının şu anda bir etkisi yok. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Henüz izin verilen alan adı yok
settings-blocking-allowed-empty-body = Engelleme bir sitenin ihtiyaç duyduğu bir şeyi bozduğunda bir alan adı ekleyin.
settings-blocking-allowed-remove = Kaldır: { $domain }
settings-blocking-allowed-removed = { $domain } kaldırıldı. Listeler { $domain } alan adını yeniden engelleyebilir.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Yeni eklendi
settings-blocking-allowed-add-label = Alan adı
settings-blocking-allowed-add-name = İzin verilen alan adı ekle
settings-blocking-allowed-add-preview = { -brand-short-name }, bu alan adına veya alan adının altındaki herhangi bir adrese giden istekleri asla engellemez.
settings-blocking-allowed-add-empty = Bir alan adı yazın veya bir adres yapıştırın.
settings-blocking-allowed-add-invalid = cdn.example.com gibi bir alan adı girin.
settings-blocking-allowed-already = { $domain } alan adına zaten izin veriliyor.
settings-blocking-allowed-added = { $domain } alan adına izin verildi.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Filtrelerim
settings-blocking-my-filters-trusted = Filtrelerim güvenilir scriptlet’leri kullanabilsin
settings-blocking-my-filters-note = Kendi kurallarınızı buraya, her satıra bir kural gelecek şekilde uBlock Origin söz dizimiyle yazın. { -brand-short-name } kurallarınızı listelerle birlikte kullanır.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Engelleme kapalı olduğu için Filtrelerim’in şu anda bir etkisi yok. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Kurallarınız başka bir cihazda değişti. Kurallarınızın güvenilir scriptlet’ler çalıştırabilmesi için Filtrelerim’e burada yeniden güvenin.
settings-blocking-my-filters-note-off-changed = Engelleme kapalı olduğu için Filtrelerim’in şu anda bir etkisi yok. { settings-blocking-my-filters-note } Kurallarınız başka bir cihazda değişti. Kurallarınızın güvenilir scriptlet’ler çalıştırabilmesi için Filtrelerim’e burada yeniden güvenin.
settings-blocking-my-filters-too-long = Bu filtreler kaydedilemeyecek kadar uzun.
settings-blocking-my-filters-not-text = Filtreler yalnızca düz metin içerebilir.
settings-blocking-my-filters-saved = Kaydedildi.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Filtrelerim
    .placeholder = Her satıra bir kural, örneğin ||ads.example.com^ veya example.com##.banner
settings-blocking-my-filters-save = Kaydet

## The section's Advanced switches

settings-blocking-page-rules = Listelerdeki kurallarla sayfa öğelerini gizle ve site düzeltmelerini uygula
settings-blocking-trusted-scriptlets = uBlock Origin listelerindeki ve güvendiğiniz listelerdeki güvenilir scriptlet’leri kullan

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Reklamlar
settings-blocking-category-trackers = Takip kodları
settings-blocking-category-annoyances = Rahatsız edici öğeler
settings-blocking-category-malware = Dolandırıcılık ve kötü amaçlı yazılım
settings-blocking-category-fixes = Site düzeltmeleri
settings-blocking-category-other = Diğer

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Parmak izi
settings-fingerprinting-description = Parmak izi toplama, bir sitenin cihazınızı çerez kullanmadan, ekran boyutu, yazı tipleri ve grafikler gibi ayrıntılardan tanımasıdır. { -brand-short-name } koruması cihazınızı başkalarının cihazlarına benzetir ve siteleri nadiren bozar.
settings-fingerprinting-keywords = parmak izi fingerprinting rfp canvas webgl sıkı strict
settings-fingerprinting-windows-label = Parmak izi koruması
settings-fingerprinting-windows-all = Her pencerede
settings-fingerprinting-windows-private = Yalnızca gizli pencerelerde
settings-fingerprinting-windows-off = Kapalı
settings-fingerprinting-strict-label = Sıkı parmak izi koruması
settings-fingerprinting-restore = { -brand-short-name } varsayılanlarını geri yükle
settings-fingerprinting-restored = { -brand-short-name } varsayılanları geri yüklendi.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Bazı ayarlar { -brand-short-name } varsayılanlarından farklı
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Bu ayar { -brand-short-name } varsayılanından farklı. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = { $total } sıkı ayarın tümünü açar. Bu ayarlar sizi daha fazla korur ve daha fazla siteyi bozabilir.
settings-fingerprinting-strict-all = { $total } sıkı ayarın tümü açık ve bazı siteler bozulabilir.
settings-fingerprinting-strict-some = { $total } sıkı ayardan { $on } tanesi açık. Sıkı ayarların tümünü kullanmak için bu ayarı açın.
settings-fingerprinting-strict-some-off-one = { $total } sıkı ayardan { $on } tanesi açık. “{ $name }” kapalı. Sıkı ayarların tümünü kullanmak için bu ayarı açın.
settings-fingerprinting-strict-some-off-two = { $total } sıkı ayardan { $on } tanesi açık. “{ $first }” ve “{ $second }” kapalı. Sıkı ayarların tümünü kullanmak için bu ayarı açın.
settings-fingerprinting-strict-some-on-one = { $total } sıkı ayardan { $on } tanesi açık. Yalnızca “{ $name }” açık. Sıkı ayarların tümünü kullanmak için bu ayarı açın.
settings-fingerprinting-strict-some-on-two = { $total } sıkı ayardan { $on } tanesi açık. Yalnızca “{ $first }” ve “{ $second }” açık. Sıkı ayarların tümünü kullanmak için bu ayarı açın.

## Privacy and protection: Tracking

settings-tracking-label = Takip
settings-tracking-keywords = gpc global privacy control do not track dnt takip izleme sorgu parametreleri yönlendirme tracking query parameters redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Açtığınız adreslerden takip parametrelerini çıkar
settings-tracking-bounce = Yönlendirme yoluyla takibi engelle
settings-tracking-referrer-trim = Bir sayfanın tam adresini gittiğiniz sonraki siteye asla gönderme

## Privacy and protection: Data breach warnings

settings-breaches-label = Veri ihlali uyarıları
settings-breaches-keywords = ihlal veri ihlali sızıntı breach pwned leak
settings-breaches-warn-label = Son bir yılda veri ihlali yaşamış siteler hakkında uyar
settings-breaches-warn-description = { -brand-short-name }, siteleri Have I Been Pwned ihlal listesiyle karşılaştırır. { -brand-short-name } bu listeyi yalnızca bu uyarı açıkken Mozilla’dan indirir.

## History and data: Private windows

settings-private-label = Gizli pencereler
settings-private-keywords = gizli bildirimler indirmeler her zaman gizli gezinti modu private notifications downloads always private browsing mode
settings-private-always-label = Her yeni pencereyi gizli pencere olarak aç
settings-private-always-description = Gizli pencerelerde Favorileriniz bulunur, Workspace’leriniz ve pinleriniz bulunmaz. Zaten açık olan pencereler değişmez.
settings-private-notifications-label = Web siteleri gizli pencerelerden bildirim gönderebilsin
settings-private-notifications-description = Sisteminiz her bildirimi gizli pencerenin dışında gösterir ve pencere kapandıktan sonra da bildirimi saklar.
settings-private-delete-downloads = Gizli pencerede indirilen dosyaları pencere kapanınca sil

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklet’ler
settings-bookmarklets-keywords = bookmarklet javascript favoriler favorites
settings-bookmarklets-run = Favorilerdeki bookmarklet’leri çalıştır

## Privacy and protection: Secure DNS

settings-dns-label = Güvenli DNS
settings-dns-description = { -brand-short-name } tarayıcısının ziyaret ettiğiniz her sitenin adresini nasıl arayacağını seçin.
settings-dns-keywords = dns doh trr https üzerinden dns çözümleyici dns over https resolver ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Çözümleyici
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Dahili adlar
settings-dns-exceptions-description = Ev veya iş ağındaki adlar gibi bu alan adları her zaman ağınızın DNS’ini kullanır.

# The three ways to look sites up, each with the line under it.
settings-dns-network = Ağınızın DNS’i
settings-dns-network-description = Dahili adlarla, VPN’lerle ve yönlendirici filtreleriyle çalışır. Ağınız, aradığınız siteleri görebilir.
settings-dns-fallback = Şifreli, yedekli
settings-dns-fallback-description = Siteleri aşağıdaki çözümleyici üzerinden arar, bu başarısız olursa ağınızın DNS’ini kullanır.
settings-dns-strict = Yalnızca şifreli
settings-dns-strict-description = Siteleri yalnızca aşağıdaki çözümleyici üzerinden arar. Çözümleyiciye ulaşılamazsa siteler yüklenmez.

## History and data: Cookies and site data

settings-cookies-label = Çerezler ve site verileri
settings-cookies-keywords = çerezler site verileri depolama üçüncü taraf cookies site data storage third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Çerezler
settings-cookies-allow-all = Her çereze izin ver
settings-cookies-partition = Her sitenin çerezlerini o siteyle sınırlı tut
settings-cookies-block-trackers = Takip kodlarının çerezlerini engelle
settings-cookies-block-unvisited = Ziyaret etmediğiniz sitelerin çerezlerini engelle
settings-cookies-block-other-sites = Diğer sitelerin çerezlerini engelle
settings-cookies-block-all = Her çerezi engelle

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Hiçbiri
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Uzantıyı ekle
settings-passwords-save = Kaydet
settings-passwords-adding = Parola yöneticisinin uzantısı ekleniyor…
settings-passwords-install-failed = Uzantı yüklenemedi. { -brand-short-name } bir sonraki açılışta yeniden dener.
settings-passwords-saved = Kaydedildi.
settings-passwords-failed = Parola yöneticisi değiştirilemedi.
settings-passwords-heading = Parola yöneticisi
settings-passwords-lead = { -brand-short-name } parola saklamaz. Parola yöneticinizi seçin, { -brand-short-name } de parola yöneticisinin uzantısını eklesin.

## Passwords: Security keys

settings-security-keys-heading = Güvenlik anahtarları
settings-security-keys-lead = Bir donanım güvenlik anahtarının PIN’ini ayarlayın, anahtardaki geçiş anahtarlarını görün ve kaldırın, parmak izleri ekleyin.
settings-security-keys-open = Güvenlik anahtarlarını yönet

## About: Release candidates

settings-release-candidates-label = Sürüm adayları
settings-release-candidates-keywords = sürüm adayı beta güncellemeler release candidate updates
settings-release-candidates-receive-label = Sürüm adayı güncellemelerini al
settings-release-candidates-receive-description = Her sürümü yayımlanmadan önce deneyin. Normal sürümler her iki durumda da gelmeye devam eder.

## About: Advanced

settings-log-level-label = Tanılama günlüğü düzeyi
settings-log-level-keywords = günlük konsol hata ayıklama tanılama log console debug diagnostics
settings-log-level-choose = { -brand-short-name } tarayıcısının Tarayıcı Konsolu’na ne kadar yazacağını seçin
settings-log-level-off = Kapalı
settings-log-level-error = Hatalar
settings-log-level-warn = Uyarılar
settings-log-level-info = Bilgi
settings-log-level-debug = Hata ayıklama
settings-log-level-all = Her şey
settings-about-config-label = Gelişmiş tercihler
settings-about-config-description = about:config sayfasındaki yanlış bir değer { -brand-short-name } tarayıcısını bozabilir.
settings-about-config-keywords = about:config tercihler preferences
settings-about-config-open = about:config sayfasını aç
settings-troubleshooting-label = Sorun giderme bilgileri
settings-troubleshooting-description = Bir sorun bildirirken paylaşmak için { -brand-short-name } ve bu cihaz hakkındaki ayrıntıları görün.
settings-troubleshooting-keywords = about:support sorun giderme destek tanılama troubleshooting support diagnostics
settings-troubleshooting-open = about:support sayfasını aç

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Sayfa
settings-console-page-tooltip = Sayfanın kendi betiklerinden gelen mesajlar
settings-console-extensions = Uzantılar
settings-console-extensions-tooltip = Uzantılardan gelen mesajlar
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Doğrudan { -brand-short-name } tarayıcısından gelen mesajlar
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Tek bir uzantının mesajlarını göster
settings-console-all-extensions = Tüm uzantılar
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Uzantı { $id }
