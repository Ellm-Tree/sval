# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Güvenli değil
site-protection-label-dangerous = Tehlikeli site

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Korumalar açık
site-protection-name-off = Korumalar bu site için kapalı
site-protection-name-trackers =
    Korumalar: { $trackers ->
        [one] { $trackers } takip kodu
       *[other] { $trackers } takip kodu
    } engellendi
site-protection-name-ads =
    Korumalar: { $ads ->
        [one] { $ads } reklam
       *[other] { $ads } reklam
    } engellendi
site-protection-name-trackers-ads =
    Korumalar: { $trackers ->
        [one] { $trackers } takip kodu
       *[other] { $trackers } takip kodu
    } ve { $ads ->
        [one] { $ads } reklam
       *[other] { $ads } reklam
    } engellendi
site-protection-name-fingerprinters =
    Korumalar: { $fingerprinters ->
        [one] { $fingerprinters } parmak izi toplayıcı
       *[other] { $fingerprinters } parmak izi toplayıcı
    } boşa çıkarıldı
site-protection-name-trackers-fingerprinters =
    Korumalar: { $trackers ->
        [one] { $trackers } takip kodu
       *[other] { $trackers } takip kodu
    } engellendi, { $fingerprinters ->
        [one] { $fingerprinters } parmak izi toplayıcı
       *[other] { $fingerprinters } parmak izi toplayıcı
    } boşa çıkarıldı
site-protection-name-ads-fingerprinters =
    Korumalar: { $ads ->
        [one] { $ads } reklam
       *[other] { $ads } reklam
    } engellendi, { $fingerprinters ->
        [one] { $fingerprinters } parmak izi toplayıcı
       *[other] { $fingerprinters } parmak izi toplayıcı
    } boşa çıkarıldı
site-protection-name-trackers-ads-fingerprinters =
    Korumalar: { $trackers ->
        [one] { $trackers } takip kodu
       *[other] { $trackers } takip kodu
    } ve { $ads ->
        [one] { $ads } reklam
       *[other] { $ads } reklam
    } engellendi, { $fingerprinters ->
        [one] { $fingerprinters } parmak izi toplayıcı
       *[other] { $fingerprinters } parmak izi toplayıcı
    } boşa çıkarıldı
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Bağlantı güvenli değil. { $protections }
site-protection-name-mixed = Bu sayfanın bazı bölümleri güvenli değil. { $protections }
site-protection-name-exception = Bu sitenin sertifikasına güveniyorsunuz. { -brand-short-name } sertifikayı doğrulayamadı. { $protections }
site-protection-name-dangerous = Tehlikeli site. { -brand-short-name } bu siteyi engelledi.
site-protection-name-cert-error = Sertifika hatası. { -brand-short-name } sayfayı yüklemedi.
site-protection-name-https-only-error = Bağlantı güvenli değil. { -brand-short-name } sayfayı yüklemedi.
site-protection-name-net-error = Sayfa yüklenmedi.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · { $month } tarihinde veri ihlali
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Korumalar yalnızca web sitelerinde geçerlidir.
site-protection-internal-extension-name = { $extension }, bir uzantının sayfası. Korumalar yalnızca web sitelerinde geçerlidir.
site-protection-internal-file-name = Yerel dosya. Korumalar yalnızca web sitelerinde geçerlidir.
site-protection-internal-sval-name = { -brand-short-name } sayfası. Korumalar yalnızca web sitelerinde geçerlidir.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Web sitesi değil
site-protection-internal-extension-status = Bir uzantının sayfası
site-protection-internal-extension-line = Bir uzantıdan
site-protection-internal-file-title = Yerel dosya
site-protection-internal-file-status = Bu cihazda
site-protection-internal-file-line = Bu cihazdaki bir dosya
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = { -brand-short-name } tarayıcısının kendi sayfası
site-protection-internal-sval-line = { -brand-short-name } tarayıcısında yerleşik
site-protection-internal-well = Engelleme ve site denetimleri { -brand-short-name } tarayıcısının kendi sayfalarında, yerel dosyalarda ve uzantılarda geçerli değildir. Siz istemedikçe bu sayfadaki hiçbir şey ağa ulaşmaz.
site-protection-internal-well-other = Bu sayfanın web adresi olmadığı için engelleme ve site denetimleri bu sayfada geçerli değildir.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Korumalar
# The line under the site's name.
site-protection-status-on = Korumalar açık
site-protection-status-off = Korumalar bu site için kapalı
site-protection-status-not-loaded = Sayfa yüklenmedi
# The button that goes back from a list or from the connection's details.
site-protection-back = Geri
site-protection-footer-sync = Tercihleriniz tüm cihazlarınıza eşitlenir.
site-protection-footer-private = Gizli pencerelerde yapılan tercihler pencereleri kapatana kadar geçerlidir ve asla eşitlenmez.
# A link to Settings' list of sites.
site-protection-manage-sites = Siteleri yönet

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Bu sayfada
# The heading while protections are off for the site.
site-protection-rows-allowed = Bu sayfada izin verilenler
site-protection-list-trackers = Engellenen takip kodları
site-protection-list-trackers-on = { $site } sitesinde engellenen takip kodları
site-protection-list-ads = Engellenen reklamlar
site-protection-list-ads-on = { $site } sitesinde engellenen reklamlar
site-protection-list-fingerprinting = Boşa çıkarılan parmak izi toplama
site-protection-list-fingerprinting-on = { $site } sitesinde boşa çıkarılan parmak izi toplama
site-protection-list-allowed = Yüklenen takip kodları
site-protection-list-allowed-on = { $site } sitesinde yüklenen takip kodları
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas yanlış yanıt verdi
site-protection-false-fonts = Yazı tipleri yanlış yanıt verdi
site-protection-false-canvas-fonts = Canvas ve yazı tipleri yanlış yanıt verdi
site-protection-list-empty = Şu anda bu sayfada bir şey yok.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Diğer
# The button that copies a listed site's addresses.
site-protection-list-copy = Kopyala

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Tercihler
site-protection-switches-site = Bu site
site-protection-switches-note = Değişiklikler sekmeyi tazeler
site-protection-main = Korumalar
site-protection-main-site = Bu site için korumalar
site-protection-main-sub = Takip kodlarını ve reklamları engeller, parmak izi toplamaya karşı koyar.
site-protection-fp = Parmak izi koruması
site-protection-fp-sub = Sitenin gerçek cihaz değerlerinizi okuyabilmesi için kapatın.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Bu sitede tam korumayı sürdürmek için açın.
site-protection-fp-private-fix = Gizli pencereler bu sitede her zaman Mozilla’nın düzeltmesini kullanır, bu yüzden burada tam korumayı açamazsınız.
site-protection-fp-private = Gizli pencerede parmak izi koruması tek başına kapatılamaz. Bunun yerine bu site için tüm korumaları kapatın.
site-protection-compat = Mozilla’nın düzeltmesi bu sitede korumayı zayıflatır, bu yüzden site cihazınızı daha kolay tanıyabilir.

## The connection's line in the protection panel

site-connection-line-secure = Bağlantı güvenli
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Güvenlik yazılımınız veya BT ekibiniz bu siteyi görebilir
site-connection-line-blocked-parts = { -brand-short-name } bu sayfanın güvensiz bölümlerini engelledi
site-connection-line-associated = Başka bir sayfadan açıldı
site-connection-line-http = Bağlantı güvenli değil
site-connection-line-mixed = Bu sayfanın bazı bölümleri güvenli değil
site-connection-line-exception = Sertifika istisnası
site-connection-line-cert-error = Sertifika hatası
site-connection-line-https-only-error = Bağlantı güvenli değil
site-connection-line-dangerous = Tehlikeli site
site-connection-line-net-error = Bağlı değil
site-connection-line-local = Gösterilecek bağlantı yok
site-connection-note-custom-root = Antivirüs yazılımları ve iş yerleri web sitelerini çoğu zaman bu şekilde denetler.
site-connection-note-blocked-parts = Bu sayfa bazı bölümleri başkalarının kurcalayabileceği bir şekilde yüklemeye çalıştı, bu yüzden { -brand-short-name } o bölümleri engelledi. Sayfada bir şey çalışmıyorsa nedeni büyük olasılıkla budur.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Bu bağlantı gizli değil
site-connection-card-http-body = Buraya yazdığınız parola veya kart numarası gibi her şey ağdaki başkaları tarafından okunabilir veya değiştirilebilir.
site-connection-card-mixed-title = Bu sayfanın bazı bölümleri gizli değil
site-connection-card-mixed-body = Bu sayfadaki bazı resimler veya medya dosyaları şifrelenmeden yükleniyor, bu yüzden ağdaki başkaları bunları görebilir veya değiştirebilir.
site-connection-card-exception-title = Bu sertifikaya güvenmeyi seçtiniz
site-connection-card-exception-body = { -brand-short-name } bu siteyi kimin işlettiğini doğrulayamadı.
site-connection-card-cert-error-title = { -brand-short-name } bu sayfayı yüklemedi
site-connection-card-cert-error-body = { -brand-short-name } bu sitenin sertifikasını doğrulayamadı. Birisi kendini bu site gibi gösteriyor olabilir.
site-connection-card-https-only-error-title = { -brand-short-name } bu sayfayı yüklemedi
site-connection-card-https-only-error-body = Bu site güvenli bağlantı sunmuyor ve Yalnızca HTTPS modu açık.
site-connection-card-dangerous-title = { -brand-short-name } bu siteyi engelledi
site-connection-card-dangerous-body = Bu sitenin bilgi çaldığı veya zararlı yazılım yüklediği bildirildi.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Bağlantı güvenli
site-connection-view-secure-sub = Bu site { $site } ve gönderdikleriniz şifreleniyor.
site-connection-view-mixed-title = Bu sayfanın bazı bölümleri güvenli değil
site-connection-view-mixed-sub = Sayfa şifreli ama bazı resimleri veya medya dosyaları şifreli değil.
site-connection-view-exception-title = Bu sertifikaya güveniyorsunuz
site-connection-view-exception-sub = { -brand-short-name } sertifikayı doğrulayamadı. Bu site için bir istisna eklediniz.
site-connection-view-http-title = Bağlantı güvenli değil
site-connection-view-http-sub = { $site } HTTPS kullanmıyor. Gönderdiğiniz her şey ağda okunabilir.
site-connection-view-cert-error-title = Sertifika hatası
site-connection-view-cert-error-sub = { -brand-short-name } bu sitenin sertifikasını doğrulayamadığı için sayfayı yüklemedi.
site-connection-view-https-only-error-title = Bağlantı güvenli değil
site-connection-view-https-only-error-sub = { $site } sitesinin güvenli bir sürümü olmadığı için { -brand-short-name } siteyi açmadı.
site-connection-view-dangerous-title = Tehlikeli site
site-connection-view-dangerous-sub = Bu sitenin zararlı olduğu bildirildiği için { -brand-short-name } siteyi yüklemedi.
# Opens the page's details in a window of their own.
site-connection-more = Daha fazla bilgi
# Under "More information": the name of the window that opens.
site-connection-more-sub = Sayfa bilgileri

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Doğrulanan kimlik
site-cert-not-verified = Doğrulanmadı
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (AB’de doğrulandı)
site-cert-issued-by = Düzenleyen
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (kendinden imzalı)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (bu cihaza yüklenmiş)
# The dates the certificate is good for.
site-cert-valid = Geçerlilik
site-cert-encryption = Şifreleme
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Yok
site-cert-remove-exception = Sertifika istisnasını kaldır
site-cert-remove-exception-hint = { -brand-short-name } sizi yeniden uyarır ve bu siteyi yüklemeyi bırakır.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Bu sitede Yalnızca HTTPS
site-https-only-note = İstisna eklediğiniz için kapalı. Önce HTTPS’i denemek için açın. Sekme tazelenir.
site-https-only-note-private = Bu site için istisna eklediğiniz için kapalı. Gizli pencerede istisna kaldırılamaz.
site-https-only-note-saved = Bu site için her cihazda kapalı. Uyarıyı yeniden görmek için açın. Sekme tazelenir.
site-https-only-open = Siteyi aç
site-https-only-always-devices = Tüm cihazlarınızda her zaman aç
site-https-only-always = Bu siteyi her zaman uyarı göstermeden aç

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Bu sitede veri ihlali yaşandı
site-breach-meta-accounts = { $month } · { $accounts } hesap
site-breach-body = Burada hesabınız varsa hesabın parolasını değiştirin.
site-breach-body-exposed = Açığa çıkanlar: { $classes }. Burada hesabınız varsa hesabın parolasını değiştirin.
site-breach-source = Veri kaynağı: { $source }
site-breach-dismiss = Kapat

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Site ayarları
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Site ayarları. Bu sitede Colorshift var.
site-controls-remove-name = Bu siteden kaldır
site-controls-remove-count =
    { $count ->
        [one] Bu siteden kaldır (burada öğe kaldıran { $count } kural var)
       *[other] Bu siteden kaldır (burada öğe kaldıran { $count } kural var)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Bu siteden kaldır: açık. Çıkmak için tıklayın.
site-controls-remove-off-private = Bu siteden kaldır (gizli pencerelerde kapalı)
site-controls-remove-off-no-site = Bu siteden kaldır (yalnızca web sitelerinde)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (siz sayfayı tazeleyene kadar { $count } öğe kesilip atıldı)
site-controls-snip-on = Snip: açık. Çıkmak için tıklayın.
site-controls-snip-off-no-site = Snip (yalnızca web sitelerinde)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (bu sayfada kullanılamaz)
site-controls-markup-on = Markup: açık. Çıkmak için tıklayın.
site-controls-colorshift-name = Bu siteye Colorshift uygula
site-controls-colorshift-off-private = Bu siteye Colorshift uygula (gizli pencerelerde kapalı)
site-controls-colorshift-off-no-site = Bu siteye Colorshift uygula (yalnızca web sitelerinde)
site-controls-clean-address-name = Temiz adresi kopyala

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video ve ses
site-controls-media-sharing-screen = Video ve ses: oynatılıyor. Bu sayfa ekranınızı paylaşırken video ve sesi durduramazsınız.
site-controls-media-using-device = Video ve ses: oynatılıyor. Bu sayfa kameranızı veya mikrofonunuzu kullanırken video ve sesi durduramazsınız.
site-controls-media-allowed-visit = Video ve ses: bu ziyaret için izin verildi. Durdurmak için tıklayın.
site-controls-media-allowed-always = Video ve ses: bu sitede her zaman izinli. Durdurmak için tıklayın.
site-controls-media-allowed = Video ve ses: izin verildi. Durdurmak için tıklayın.
site-controls-media-asked =
    { $what ->
        [video] Video ve ses: Bu sayfa bir video oynatmaya çalıştı. Bu ziyaret için izin vermek üzere tıklayın.
        [audio] Video ve ses: Bu sayfa ses çalmaya çalıştı. Bu ziyaret için izin vermek üzere tıklayın.
       *[media] Video ve ses: Bu sayfa medya oynatmaya çalıştı. Bu ziyaret için izin vermek üzere tıklayın.
    }
site-controls-media-stopped-visit = Video ve ses: bu ziyaret için durduruldu. Bu ziyaret için izin vermek üzere tıklayın.
site-controls-media-blocked-always = Video ve ses: bu sitede asla izinli değil. Bu ziyaret için izin vermek üzere tıklayın.
site-controls-media-blocked = Video ve ses: engellendi. Bu ziyaret için izin vermek üzere tıklayın.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } bir video oynatmak istiyor.
        [audio] { $host } ses çalmak istiyor.
       *[media] { $host } medya oynatmak istiyor.
    }
site-media-ask-allow-visit = Bu ziyaret için izin ver
site-media-ask-allow-visit-accesskey = B
site-media-ask-block-visit = Bu ziyaret için izin verme
site-media-ask-block-visit-accesskey = m
site-media-ask-allow-always = Her zaman izin ver
site-media-ask-allow-always-accesskey = H

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Ekran
site-kind-geo = Konum
site-kind-xr = VR başlığı
site-kind-serial = Seri cihaz
site-kind-desktop-notification = Bildirimler
site-kind-persistent-storage = Depolama
site-kind-storage-access = Çerezler
# Stands for a kind that has no name of its own.
site-kind-other = İzin

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: kullanılıyor. Kapatmak için tıklayın.
site-controls-live-camera-muted = Kamera: kapatıldı. Açmak için tıklayın.
site-controls-live-microphone = Mikrofon: kullanılıyor. Sessize almak için tıklayın.
site-controls-live-microphone-muted = Mikrofon: sessizde. Sesini açmak için tıklayın.
site-controls-live-screen = Ekranınız paylaşılıyor. Durdurmak veya değiştirmek için tıklayın.
site-controls-live-xr = VR başlığı: kullanılıyor. Site ayarları için tıklayın.
site-controls-live-serial = Seri cihaz: kullanılıyor. Site ayarları için tıklayın.
site-controls-location-asking = Konum: Bu site izin istiyor. Soru açık.
site-controls-location-waiting = Konum: Bu site izin istiyor. Yanıtlamak için tıklayın.
site-controls-location-live = Konum: kullanılıyor. Bu sitede konumu engelleyip sayfayı tazelemek için tıklayın.
site-controls-location-blocked = Konum: engellendi. Bu sayfa konumunuzu kullanmaya çalıştı. Bu sitede konuma izin verip sayfayı tazelemek için tıklayın.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: Bu site izin istiyor. Soru açık.
site-controls-ask-waiting = { $name }: Bu site izin istiyor. Yanıtlamak için tıklayın.
site-controls-ask-blocked = { $name }: Bu sitede engellendi. Bu sayfa bu izni kullanmaya çalıştı. Site ayarları için tıklayın.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Site ayarları
# Under the site's name at the top of the menu.
site-menu-status = Site ayarları
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Sekmeyi tazeler
# A button on a row that puts the row's button beside the address.
site-menu-pin = Adres çubuğuna sabitle
site-menu-unpin = Adres çubuğundan kaldır
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Gizli pencerede bu ayar değiştirilemez.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Şu anda kullanılanlar
site-menu-sharing-screen = Bir ekran paylaşılıyor
site-menu-sharing-window = Bir pencere paylaşılıyor
site-menu-sharing-tab = Bir sekme paylaşılıyor
site-menu-stop = Durdur
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Paylaşımı durdur
site-menu-mute = Kapat
site-menu-unmute = Aç
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Kamerayı kapat
site-menu-unmute-camera = Kamerayı aç
site-menu-mute-microphone = Mikrofonu sessize al
site-menu-unmute-microphone = Mikrofonun sesini aç

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Bu sitenin renklerini, temasını ve yazı tipini değiştirin
site-menu-colorshift-off-private = Colorshift değişikliklerinizi kaydettiği için gizli pencerelerde kapalıdır.
site-menu-address-heading = Adres
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Takip parametreleri olmadan
site-menu-clean-address-untracked = { -brand-short-name } tarayıcısının bildiği bir takip parametresi yok
site-menu-markup-heading = Markup
site-menu-markup-create = Markup oluştur
site-menu-markup-exit = Markup’tan çık
site-menu-markup-sub = Bu sayfadaki vurgular, yapılacaklar ve yorumlar
site-menu-markup-off = Bu sayfaya Markup ekleyemezsiniz

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Öğeler
site-menu-remove-label = Bu siteden kaldır…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Bir öğeyi kaldır…
site-menu-remove-sub = Her ziyaretinizde
site-menu-remove-off-private = Öğe kaldırmak bir kural kaydettiği için gizli pencerelerde kapalıdır.
site-menu-snip-label = Snip…
site-menu-snip-sub = Siz sayfayı tazeleyene kadar

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Bu sitenin kaldırma kuralları
site-rules-label-scope = { $scope } için kaldırma kuralları
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = { $count } kuralın tümünü Ayarlar’da gör
site-rules-manage = Ayarlar’da yönet
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Şu anda bu sayfada hiçbir şeyi kaldırmıyor
        [one] Bu sayfada { $count } öğeyi kaldırıyor
       *[other] Bu sayfada { $count } öğeyi kaldırıyor
    }
site-rule-stops-download = Bu sitede bir indirmeyi durdurur
site-rule-turned-off-on = { $host } adresinde kapalı
site-rule-set-for-site = Tüm site için ayarlı
site-rule-set-for-scope = { $scope } için ayarlı
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Bu kuralı sil
site-rule-delete-named = Bu kuralı sil: { $rule }
site-rule-delete-or-turn-on = Bu kuralı sil veya yeniden aç
site-rule-delete-or-turn-on-named = Bu kuralı sil veya yeniden aç: { $rule }
site-rule-delete-or-turn-off = Bu kuralı sil veya kapat
site-rule-delete-or-turn-off-named = Bu kuralı sil veya kapat: { $rule }
site-rule-delete-for-site = Kuralı tüm site için sil
site-rule-delete-for-scope = Kuralı { $scope } için sil
site-rule-turn-on-for = Kuralı { $host } için yeniden aç
site-rule-turn-off-on = Kuralı { $host } adresinde kapat

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video ve ses
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Bu sitede video ve ses
site-menu-media-label-scope = { $scope } adresinde video ve ses
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = Bu sitede JavaScript
site-menu-javascript-label-scope = { $scope } adresinde JavaScript
site-menu-javascript-on = JavaScript açık
site-menu-javascript-off = JavaScript kapalı
site-menu-javascript-note = JavaScript’i kapatmak bazı siteleri bozar.
site-menu-javascript-private = Gizli pencerede bu ayar değiştirilemez.
site-menu-links-heading = Bağlantılar
site-menu-keep-links = Bağlantıları bu sekmede tut
site-menu-keep-links-note = { $scope } sayfaları arasındaki bağlantılar yeni sekme veya pencere açamaz.
site-menu-compatibility-heading = Uyumluluk
site-menu-identify-as-chrome = Chrome olarak tanıt
site-menu-identify-as-chrome-note = Bu siteye Chrome kullandığınızı söyler. Bazı siteler diğer tarayıcıları engeller veya diğer tarayıcılarda düzgün çalışmaz.
# The section's heading and the slider's name.
site-menu-zoom = Yakınlaştırma
site-menu-zoom-reset = Sıfırla
site-menu-zoom-percent = %{ $percent }

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = İzinler
site-menu-permissions-scope = Bu izinler yalnızca { $host } için geçerlidir.
site-menu-storage-grants-heading = Bu sitede oturumunuzu açık tutabilen gömülü siteler
# The permission to open one kind of link in another app.
site-permission-open-links = { $type } bağlantılarını açma
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Temizle: { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Kullanılıyor
site-permission-allowed-visit = Bu ziyaret için izin verildi
# Under the pop-ups permission.
site-permission-popups-blocked = Bu sayfada { $count } açılır pencere engellendi

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Çerezleri ve site verilerini temizle
site-menu-clear-data-title = { $site } için çerezler ve site verileri temizlensin mi?
site-menu-clear-data-body = Bu sitedeki oturumunuz kapanır ve sekme tazelenir.
site-menu-clear-data-cancel = Vazgeç
site-menu-clear-data-go = Temizle ve tazele

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Yalnızca bu adres
site-scope-wide-sub = Tüm site

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = { $name } için ayarlanmamış her şey tüm sitenin ayarına uyar.
site-scope-follows-host = { $port } numaralı bağlantı noktası için ayarlanmamış her şey { $host } ayarına uyar.
# Shown under a field that takes the address.
site-scope-covers-host = { $name } ayarları, { $name } altındaki her adresi kapsar. { $name } için ayarlanmamış her şey tüm sitenin ayarına uyar.
site-scope-covers-port = { $name } ayarları yalnızca { $port } numaralı bağlantı noktasını kapsar. { $port } numaralı bağlantı noktası için ayarlanmamış her şey { $host } ayarına uyar.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] { $host } şunun için kendi tercihini korur: { $list }.
       *[other] { $host } şunlar için kendi tercihlerini korur: { $list }.
    }
site-scope-kind-style = stil
site-scope-kind-fingerprinting = parmak izi
site-scope-kind-protections = korumalar
site-scope-kind-javascript = JavaScript
site-scope-kind-links = bağlantılar
site-scope-kind-identify-as-chrome = Chrome olarak tanıt
site-scope-kind-media = video ve ses

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = İzin ver
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Oturum boyunca izin ver
site-permission-block = Engelle
site-permission-ask = Sor
# The permission that lets a site offer to install an extension.
site-permission-install = Uzantı yükleme

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Uzantı yükleyebilir
site-permission-install-blocked = Uzantı yükleyemez
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: izin verildi
        [session] { $label }: oturum boyunca izin verildi
        [ask] { $label }: her zaman sor
       *[blocked] { $label }: engellendi
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } ({ $host })
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (varsayılan)

## Whether a site may play video and audio by itself

site-media-allow = Her zaman izin ver
site-media-ask = Önce sor
site-media-block = Her zaman reddet

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Bu siteye Colorshift uygula…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Sitenin görünümünü değiştirmenizi sağlar. Değişiklikler tüm cihazlarınıza eşitlenir.
site-style-close = Kapat
site-style-reset = Sıfırla
site-style-cancel = Vazgeç
site-style-save = Kaydet
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Bu sitede Colorshift var.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Renk
site-style-wheel-line = Sayfayı renklendirmek için büyük noktayı sürükleyin. Nokta ortadan ne kadar uzaksa renk tonu o kadar güçlü olur.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Açık renkler
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Koyu renkler
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Kırmızı, güç yüzde { $strength }
        [orange] Turuncu, güç yüzde { $strength }
        [yellow] Sarı, güç yüzde { $strength }
        [green] Yeşil, güç yüzde { $strength }
        [teal] Turkuaz, güç yüzde { $strength }
        [blue] Mavi, güç yüzde { $strength }
        [purple] Mor, güç yüzde { $strength }
       *[pink] Pembe, güç yüzde { $strength }
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Kırmızı
        [orange] Turuncu
        [yellow] Sarı
        [green] Yeşil
        [teal] Turkuaz
        [blue] Mavi
        [purple] Mor
       *[pink] Pembe
    }
site-style-tint-none = Renk tonu yok
site-style-contrast = Kontrast
site-style-brightness = Parlaklık
site-style-saturation = Doygunluk
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Değişiklik yok
site-style-adjustment-more = Yüzde { $percent } daha fazla
site-style-adjustment-less = Yüzde { $percent } daha az

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Tema
site-style-theme-auto = Otomatik
site-style-theme-light = Açık
site-style-theme-dark = Koyu
site-style-font = Yazı tipi
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Yazı tipi: { $font }
# The page's own font.
site-style-font-original = Özgün
site-style-font-system = Sistem
site-style-font-serif = Serif
site-style-font-mono = Eş aralıklı
# A font that is easy to read.
site-style-font-readable = Okunaklı

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Kırmızı ton
        [orange] Turuncu ton
        [yellow] Sarı ton
        [green] Yeşil ton
        [teal] Turkuaz ton
        [blue] Mavi ton
        [purple] Mor ton
       *[pink] Pembe ton
    }
site-style-summary-contrast-first = Kontrast { $value }
site-style-summary-contrast = kontrast { $value }
site-style-summary-brightness-first = Parlaklık { $value }
site-style-summary-brightness = parlaklık { $value }
site-style-summary-saturation-first = Doygunluk { $value }
site-style-summary-saturation = doygunluk { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Açık tema
       *[dark] Koyu tema
    }
site-style-summary-theme =
    { $theme ->
        [light] açık tema
       *[dark] koyu tema
    }
site-style-summary-font-first =
    { $font ->
        [system] Sistem yazı tipi
        [serif] Serif yazı tipi
        [mono] Eş aralıklı yazı tipi
       *[readable] Okunaklı yazı tipi
    }
site-style-summary-font =
    { $font ->
        [system] sistem yazı tipi
        [serif] serif yazı tipi
        [mono] eş aralıklı yazı tipi
       *[readable] okunaklı yazı tipi
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Kaldırmak istediğiniz şeye tıklayın
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Seç
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Kaldır: { $element }
site-picker-snip-title = Kesip atmak istediğiniz şeye tıklayın
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Kesip at
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Kesip at: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Resim
site-picker-element-link = Bağlantı
site-picker-element-frame = Çerçeve
site-picker-element-video = Video
site-picker-element-audio = Ses
site-picker-element-sidebar = Kenar çubuğu
site-picker-element-navigation = Gezinme
site-picker-element-header = Üst bilgi
site-picker-element-footer = Alt bilgi
site-picker-element-section = Bölüm
site-picker-element-button = Düğme
site-picker-element-dialog = İletişim kutusu
# Any other element.
site-picker-element-box = Kutu

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Bu siteden kaldır
# The card's title, and the button that saves the rule.
site-picker-remove-from = { $site } sitesinden kaldır
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Şuradan kaldır:
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Ne kadarı kaldırılsın
site-picker-count =
    { $count ->
        [one] Bu sayfada { $count } öğeyi kaldırır
       *[other] Bu sayfada { $count } öğeyi kaldırır
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = İndirmeyi de durdur
site-picker-download-sub-image = Resim bu sitede hiç yüklenmez.
site-picker-download-sub-frame = Çerçeve bu sitede hiç yüklenmez.
site-picker-download-sub-video = Video bu sitede hiç yüklenmez.
site-picker-download-sub-audio = Ses bu sitede hiç yüklenmez.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Filtrelerim’e kaydedilir. Cihazlarınıza eşitlenir.
site-picker-cancel = Vazgeç
site-picker-remove = Kaldır

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = { $site } sitesinden kaldırıldı
site-picker-snipped = Kesilip atıldı. Sayfayı tazelerseniz öğe geri gelir.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = “Bu siteden kaldır” burada kapalı.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = { $site } unutulsun mu?
# The list of parts follows.
site-forget-body = Her Workspace’te şunlar temizlenir:
# The button that forgets the site.
site-forget-ok = { $site } sitesini unut
site-forget-cancel = Vazgeç
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Her cihazda
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Bu cihazda
site-forget-foot = { -brand-short-name }, eşitlenen bölümleri diğer cihazlarınızdan da kaldırır. { $site } sitesini unutma işlemi geri alınamaz.
site-forget-foot-unsynced = { -brand-short-name }, eşitlenen bölümleri diğer cihazlarınızdan da kaldırır. { $site } sitesini unutma işlemi geri alınamaz. { $site } geçmişinin bir kısmı diğer cihazlarınızda kalabilir.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Bu sitenin ayarları
site-forget-part-exceptions = Parmak izi istisnaları
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Kaldırılan öğe kuralları
site-forget-part-favorites = Favoriler ve pinler
site-forget-part-archive = Arşivlenen sekmeler
site-forget-part-history = Geçmiş
site-forget-part-downloads = İndirilenler
site-forget-part-data = Çerezler ve site verileri
site-forget-part-caches = Önbellekler
site-forget-part-permissions = İzinler
site-forget-part-cert-exceptions = Sertifika istisnaları
# The settings saved for single addresses of the site.
site-forget-part-hosts = { $site } sitesindeki adreslerin ayarları

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } ziyaret
       *[other] { $count } ziyaret
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } adres
       *[other] { $count } adres
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Yalnızca çerezler
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Sayılıyor…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] { $site } sitesinin bir bölümü unutulamadı
        [2] { $site } sitesinin iki bölümü unutulamadı
        [3] { $site } sitesinin üç bölümü unutulamadı
        [4] { $site } sitesinin dört bölümü unutulamadı
        [5] { $site } sitesinin beş bölümü unutulamadı
        [6] { $site } sitesinin altı bölümü unutulamadı
        [7] { $site } sitesinin yedi bölümü unutulamadı
        [8] { $site } sitesinin sekiz bölümü unutulamadı
        [9] { $site } sitesinin dokuz bölümü unutulamadı
        [10] { $site } sitesinin on bölümü unutulamadı
       *[other] { $site } sitesinin { $count } bölümü unutulamadı
    }
site-forget-failed-reason = { -brand-short-name } diske yazamadı.
site-forget-try-again = Yeniden dene

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafikler
site-fp-canvas-noise-label = Canvas gürültüsü
site-fp-canvas-noise-note = Sitelerin bir canvas’tan geri okuduğu resimlere hafif gürültü ekler. Resim düzenleyicilerde çok küçük renk kaymaları görülebilir.
site-fp-webgl-bucket-label = WebGL üretici gruplaması
site-fp-webgl-bucket-note = Ekran kartınızı yaygın bir aile olarak bildirir. Bazı oyunlar daha düşük kalite seçebilir.
site-fp-webgpu-flag-label = WebGPU yedek işaretini gizle
site-fp-webgpu-flag-note = WebGPU’nun yazılımda çalışıp çalışmadığını gizler. Siteler cihazınızın hızlı çalıştıramayacağı grafikleri deneyebilir.
site-fp-webgpu-timestamps-label = WebGPU zaman damgası sorgularını gizle
site-fp-webgpu-timestamps-note = Hassas GPU zamanlamasını gizler. GPU profilleme araçları kesin zamanlamaları kaybeder.
site-fp-canvas-3p-label = Üçüncü taraf canvas okumalarını engelle
site-fp-canvas-3p-note = Gömülü çerçeveler canvas resimlerini okuyamaz. Gömülü haritalar, captcha’lar veya düzenleyiciler çalışmayabilir.
site-fp-webgl-fixed-label = Sabit WebGL dizgileri
site-fp-webgl-fixed-note = Her { -brand-short-name } aynı grafik dizgilerini bildirir. 3B siteler yanlış gölgelendiricileri seçebilir veya çalışmayı reddedebilir.
site-fp-gl-limits-label = Sınırlanmış WebGL ve WebGPU limitleri
site-fp-gl-limits-note = Yaygın grafik limitlerini bildirir. Ağır 3B siteler ayrıntıyı azaltabilir veya çalışmayabilir.
site-fp-gl-noise-label = WebGL geri okuma gürültüsü
site-fp-gl-noise-note = WebGL’den geri okunan piksellere gürültü ekler. 3B araçlardan alınan ekran görüntüleri kumlu görünebilir.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Yazı tipleri ve metin
site-fp-lang-fonts-label = Yalnızca dil paketi yazı tipleri
site-fp-lang-fonts-note = Siteler yalnızca sistem dillerinizle birlikte gelen yazı tiplerini görür. Sizin yüklediğiniz yazı tipleri görünmez.
site-fp-math-label = Standart matematik sonuçları
site-fp-math-note = Matematik işlevleri her cihazda aynı sonucu verir. Bilimsel araçlarda son basamak farklı çıkabilir.
site-fp-emoji-label = Birlikte gelen emoji yazı tipi
site-fp-emoji-note = Emojiler, { -brand-short-name } tarayıcısının her cihazda aynı olan kendi yazı tipini kullanır. Emojiler sisteminizdekilerden farklı görünür ve en yenileri sisteminizin stilinde görünebilir.
site-fp-generics-label = Kısıtlanmış genel yazı tipleri
site-fp-generics-note = Serif, sans-serif ve eş aralıklı, sabit yazı tiplerine karşılık gelir. Sayfalar tasarlandığından daha sade görünebilir.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Görünüm
site-fp-accent-label = İşletim sistemi vurgu rengini gizle
site-fp-accent-note = Siteler standart bir vurgu rengi alır. Form denetimleri sistem renginizle uyuşmaz.
site-fp-a11y-hidden-label = Azaltılmış saydamlığı ve ters çevrilmiş renkleri gizle
site-fp-a11y-hidden-note = Siteler bu sistem ayarlarının açık olduğunu anlayamaz, bu yüzden siteler bu ayarlara uyum sağlamaz.
site-fp-srgb-label = sRGB ve standart aralık
site-fp-srgb-note = Standart bir ekran bildirir. HDR ve geniş renk gamlı resimler standart renkte görünür.
site-fp-sys-colours-label = Yerine geçen sistem renkleri
site-fp-sys-colours-note = Siteler standart sistem renklerini alır. Bazı denetimler temayla uyumsuz görünebilir.
site-fp-motion-label = Azaltılmış hareketi ve kontrastı gizle
site-fp-motion-note = Siteler azaltılmış hareket veya daha fazla kontrast istediğinizi göremez. Azaltılmış harekete veya daha fazla kontrasta ihtiyacınız varsa bu ayarı kapalı bırakın, çünkü siteler iki ayara da uymaz.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Ekran ve pencere
site-fp-size-label = Ekran boyutunu grupla
site-fp-size-note = Ekranınızı gerçek boyutuna eşit veya ondan büyük yaygın bir boyut olarak bildirir. Açılır pencereler biraz yanlış yerde açılabilir.
site-fp-avail-label = Kullanılabilir ekran
site-fp-avail-note = Kullanılabilir ekranı tüm ekran olarak bildirir. Açılır pencereler biraz yanlış yerde açılabilir.
site-fp-outer-label = Dış pencere boyutu
site-fp-outer-note = Pencereyi sayfa artı standart bir araç çubuğu olarak bildirir. Pencereye göre boyutlanan açılır pencereler biraz kayabilir.
site-fp-pos-label = Pencere konumu 0,0
site-fp-pos-note = Siteler pencereyi sol üstte görür. Pencerenin yanına yerleştirilen açılır pencereler başka yere düşebilir.
site-fp-depth-label = Renk derinliği
site-fp-depth-note = Sisteminizdeki çoğu ekranın bildirdiği renk derinliğini bildirir. Bilinen bir soruna yol açmaz.
site-fp-size-tight-label = Daha sıkı ekran grupları
site-fp-size-tight-note = Ekranınızı gerçek boyutuna eşit veya ondan büyük birkaç çok yaygın boyuttan biri olarak bildirir. Açılır pencereler daha da yanlış yerde açılabilir.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Sayfa yaygın bir boyutta olsun diye kenar boşlukları ekler. Sayfaların çevresinde şeritler görürsünüz.
site-fp-dpr-label = Cihaz piksel oranını sabitle
site-fp-dpr-note = Normal yakınlaştırmada 2 ekran ölçeği bildirir. Metin ve resimler biraz yumuşak görünebilir.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Ses, video ve medya
site-fp-audio-noise-label = Ses gürültüsü
site-fp-audio-noise-note = Sitelerin analiz ettiği veya çevrimdışı işlediği sese duyulmayan bir değişiklik ekler. Ses araçları düzeyleri çok az düşük ölçebilir.
site-fp-voices-label = Yalnızca işletim sisteminin varsayılan sesleri
site-fp-voices-note = Sesli okuma, sisteminizin diliniz için olan kendi seslerini kullanır. Sizin eklediğiniz veya başka dillere ait sesler sunulmaz.
site-fp-vstats-label = Video kare istatistikleri
site-fp-vstats-note = Atlanan kare sayılarını gizler. Yayın siteleri kaliteyi daha kötü seçebilir.
site-fp-merr-label = Medya hata metni
site-fp-merr-note = Medya hataları genel mesajlar verir. Oynatıcılar daha az yardımcı hatalar gösterebilir.
site-fp-captions-label = Altyazı yükleme
site-fp-captions-note = Altyazı dosyaları diğer sayfa içerikleri gibi yüklenir. Bazı oynatıcıların altyazıları görünmeyebilir.
site-fp-devices-label = İzinden önce sabit cihaz listesi
site-fp-devices-note = Siz o tür cihaza izin verene kadar siteler bir kamera ve bir mikrofon görür. Cihaz seçiciler bir türün tam listesini ancak siz izin verdikten sonra gösterir.
site-fp-hwdec-label = Normalleştirilmiş donanım kod çözme ve DRM
site-fp-hwdec-note = Standart video kod çözme bildirir ve donanım DRM’sini gizler. Yayın hizmetleri daha düşük kalite veya çözünürlük seçebilir.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Dil ve bölge
site-fp-all-languages-label = Sitelere tüm dillerinizi bildir
site-fp-all-languages-note = Sitelerin diğer dillerinizi sunmasını sağlar ve takip edilmenizi kolaylaştırır. Kapalıyken siteler yalnızca ilk dilinizi görür.
site-fp-tz-label = Sahte saat dilimi
site-fp-tz-note = Saat diliminizi UTC olarak bildirir. Takvimler ve rezervasyon siteleri yanlış saatler gösterebilir.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Donanım ve cihazlar
site-fp-real-cores-label = Gerçek işlemci çekirdeği sayısını bildir
site-fp-real-cores-note = Ağır web uygulamaları daha hızlı çalışabilir ve takip edilmeniz kolaylaşır. Kapalıyken her site, çekirdeklerinizin yarısı ile tamamı arasında farklı bir sayı görür.
site-fp-touch-label = Dokunma noktalarını sadeleştir
site-fp-touch-note = Dokunma desteğini var veya yok olarak bildirir. Bilinen bir soruna yol açmaz.
site-fp-radius-label = Dokunma yarıçapını ve kuvvetini sıfırla
site-fp-radius-note = Parmak boyutunu ve basıncını gizler. Çizim uygulamaları dokunma basıncını kaybeder.
site-fp-pdf-label = PDF görüntüleyici işareti
site-fp-pdf-note = Siteler her zaman yerleşik bir PDF görüntüleyici görür. Bilinen bir soruna yol açmaz.
site-fp-gp-id-label = Genel oyun kumandası kimlikleri
site-fp-gp-id-note = Standart oyun kumandaları genel bir ad bildirir. Bir oyun kumandanızın adını göstermeyebilir.
site-fp-perm-states-label = İzin durumları
site-fp-perm-states-note = Her site için engellediğiniz izinler henüz sorulmamış olarak görünür. Bir site, her yerde engellediğiniz bir izni isteyebilir.
site-fp-gp-block-label = Oyun kumandalarını engelle
site-fp-gp-block-note = Siteler oyun kumandalarını kullanamaz. Tarayıcı oyunları kumandanızı görmez.
site-fp-pen-label = Kalem basıncını ve eğimini normalleştir
site-fp-pen-note = Kalemler sabit basınç ve eğim bildirir. Çizim uygulamaları kalem basıncını kaybeder.
site-fp-kb-label = Sahte klavye düzeni
site-fp-kb-note = Standart bir klavye düzeni bildirir. Oyunlar ve kısayollar yanlış tuşları gösterebilir.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Zamanlama
site-fp-timers-label = Daha kaba zamanlayıcılar
site-fp-timers-note = Zamanlayıcıları daha kaba yuvarlar. Animasyonlar, oyunlar ve karşılaştırma testleri takılabilir.
site-fp-fps-label = 60 Hz kare sınırı
site-fp-fps-note = Animasyonu saniyede 60 kareyle sınırlar. Yüksek yenileme hızlı ekranlar daha az akıcı görünür.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Ağ
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (tarayıcıda görüşmeler)
site-fp-webrtc-on-label = Görüşmelere izin ver
site-fp-webrtc-on-note = Görüşmeler ve görüntülü sohbet çalışır. Siteler yerel ağ adresinizi görmez.
site-fp-webrtc-proxy-label = Yalnızca vekil sunucunuz üzerinden
site-fp-webrtc-proxy-note = Görüşmeler yalnızca vekil sunucunuz üzerinden ve yalnızca hizmet vekil sunucudan ulaşılabilen bir aktarıcı sunduğunda bağlanır. Vekil sunucu yoksa görüşmeler bağlanmaz.
site-fp-webrtc-off-label = Engelle
site-fp-webrtc-off-note = Siteler WebRTC kullanamaz. Tarayıcıda görüşmeler ve görüntülü sohbet çalışmaz.
site-fp-rtc-proxy-label = WebRTC vekil sunucuyu asla atlamasın
site-fp-rtc-proxy-note = Görüşmeler de vekil sunucunuz üzerinden gider. Vekil sunucu arkasında görüşmeler daha yavaş bağlanabilir.
site-fp-partition-label = Vekil sunucu bağlantılarını bölümle
site-fp-partition-note = Her site kendi vekil sunucu bağlantılarını alır. Sayfalar biraz daha yavaş yüklenebilir.
site-fp-prefetch-label = Önceden getirme kapalı
site-fp-prefetch-note = { -brand-short-name }, bağlantıları siz tıklamadan önce yüklemez. Sayfalar bir an geç açılabilir.
site-fp-encrypted-dns-label = Şifreli DNS
site-fp-encrypted-dns-note = { -brand-short-name }, siteleri şifreli bir çözümleyici üzerinden arar. Yönlendirici filtreleri çalışmaz. Ev veya iş ağınızdaki bir ad da siz o adı Güvenli DNS › Dahili adlar’a ekleyene kadar çalışmaz.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Gizlilik sinyalleri
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Sitelere verilerinizi satmamalarını veya paylaşmamalarını söyler. Bazı yerlerde yasalar sitelerin bu isteğe uymasını zorunlu kılar.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Sitelerden sizi takip etmemelerini ister. Siteleri bu isteğe uymaya zorlayan bir şey yoktur ve çok azı uyar.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Uyumluluk
site-fp-moz-compat-label = Mozilla’nın uyumluluk düzeltmeleri
site-fp-moz-compat-note = Mozilla’nın yayımladığı bir listeye göre Google ve Bing sitelerinde korumayı zayıflatır. Bu, o sitelerin daha iyi çalışmasını sağlayabilir ama siteler cihazınızı daha kolay tanıyabilir.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Site, canvas ve WebGL resimlerini gürültü olmadan okur.
site-fp-exception-fonts-label = Yüklü yazı tipleri
site-fp-exception-fonts-note = Site, yüklediğiniz yazı tiplerini görür.
site-fp-exception-voices-label = Tüm konuşma sesleri
site-fp-exception-voices-note = Site, sisteminizdeki her sesle sesli okuma yapabilir.
site-fp-exception-languages-label = Tüm dilleriniz
site-fp-exception-languages-note = Site, ayarladığınız her dili görür.
site-fp-exception-gpu-timing-label = WebGPU zaman damgası sorguları
site-fp-exception-gpu-timing-note = Site, GPU işlerinin süresini hassas olarak ölçebilir.
site-fp-exception-audio-label = Standart ses donanımı
site-fp-exception-audio-note = Site standart bir örnekleme hızı, çıkış gecikmesi ve kanal sayısı görür.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Parmak izi istisnaları yalnızca adı olan sitelerde çalışır, bunun gibi bir adreste çalışmaz.
