# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Geri bildirim gönder
# The name of the field the message is typed in.
feedback-message-label = Mesaj
feedback-message-placeholder = Bir sorun, bir fikir, aklınıza ne gelirse. Bir şeyler ters gittiyse o sırada ne yapıyordunuz?
feedback-email = E-posta (isteğe bağlı)
feedback-reply-title = Yardım istiyorsanız e-postanızı ekleyin
feedback-reply-body = E-posta adresiniz olmadan size yanıt veremeyiz, sorunu gidermenize de yardım edemeyiz. E-posta adresi ekleyen herkese yanıt veriyoruz.
feedback-privacy-note = { -brand-short-name } yalnızca burada listelenenleri gönderir. E-postanızı eklemediğiniz sürece rapordaki hiçbir şey kimliğinizi belli etmez, { -brand-short-name } sunucusu da IP adresinizi saklamaz.
feedback-cancel = Vazgeç
feedback-send = Gönder
feedback-sending = Gönderiliyor…
# The Send button after a send has failed.
feedback-send-again = Yeniden gönder
feedback-close = Kapat
feedback-thanks = Teşekkürler, geri bildiriminiz gönderildi.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referans: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Rapor gönder…
feedback-report-sent = Rapor gönderildi

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Geri bildiriminizle birlikte gönderilenler
feedback-list-meta =
    { $count ->
        [one] { $count } öğe · { $size }
       *[other] { $count } öğe · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Her zaman gönderilir
# A mark on a crash that was sent before.
feedback-tag-sent = Gönderildi
feedback-too-large = Gönderilemeyecek kadar büyük
# Opens an item to show exactly what would be sent.
feedback-view = Göster

## An item opened with View

feedback-back = Geri
feedback-view-meta = { $size } · tam olarak gönderileceği gibi
feedback-view-meta-too-large = { $size } · gönderilemeyecek kadar büyük
feedback-crash-explanation = Çökme anlık görüntüsü ikili bir dosya olduğundan burada anlık görüntünün içinde neler olduğu gösterilir. Anlık görüntü gönderilirse diskte durduğu hâliyle gönderilir.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Boyut
feedback-crash-time = Zaman
# The kind of process that crashed.
feedback-crash-process = İşlem
feedback-crash-id = Çökme kimliği
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = İşlemin yüklediği kitaplıklar
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = İşlemin yüklediği kitaplıklar · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Çökmenin, anlık görüntüyle birlikte extra.json olarak gönderilen ek bilgileri

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = { -brand-short-name } geri bildirim sunucusuna ulaşılamadı
feedback-unreachable-body = { -brand-short-name }, feedback.sval.app adresine bağlanamadı. İnternet bağlantınızı ve varsa vekil sunucu veya güvenlik duvarı ayarlarınızı kontrol edip yeniden gönderin.
feedback-offline-title = Çevrimdışısınız
feedback-offline-body = İnternete bağlanıp yeniden gönderin. Mesajınız ve seçimleriniz saklanıyor.
feedback-server-title = { -brand-short-name } geri bildirim sunucusunda bir sorun oluştu
feedback-server-body = feedback.sval.app { $status } hatasıyla yanıt verdi. Sorun { -brand-short-name } tarafında. Birkaç dakika sonra yeniden deneyin.
feedback-server-body-no-status = feedback.sval.app yanıt vermedi. Sorun { -brand-short-name } tarafında. Birkaç dakika sonra yeniden deneyin.
feedback-rejected-title = { -brand-short-name } geri bildirim sunucusu raporu kabul etmedi
# Under feedback-rejected-title.
feedback-rejected-body = Geri bildirim sunucusu { $status } hatasıyla yanıt verdi.
feedback-rejected-body-no-status = Geri bildirim sunucusu raporu kabul etmedi.
feedback-collect-title = Rapor hazırlanamadı
feedback-collect-body = { -brand-short-name }, geri bildiriminizle birlikte gönderilecekleri bir araya getiremedi.
feedback-try-again = Yeniden dene

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name } sürümü ve sisteminiz
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, yapı { $build }, { $channel } kanalı · { $rosetta ->
        [true] { $os }, { $arch }, Rosetta ile
       *[false] { $os }, { $arch }
    } · { $troubleshoot ->
        [true] Sorun giderme modunda
       *[false] Sorun giderme modunda değil
    } · { $locale }
feedback-part-log = { -brand-short-name } hata günlüğü
feedback-part-log-description = { -brand-short-name } tarayıcısının ve tarayıcının kendi kodunun yazdığı son uyarılar ve hatalar. Adres, dosya yolu veya ad içermez.
feedback-part-state = { -brand-short-name } durumu
feedback-part-state-description = Eşitlemenin ve Crosslink Sync’in çalışıp çalışmadığı, koruma ayarlarınız, son güncellemeniz ve { -brand-short-name } tarayıcısının ne kadar süredir açık olduğu. Cihazlarınızın, pencerelerinizin, Workspace’lerinizin, gruplarınızın, Split’lerinizin, sekmelerinizin, pinlerinizin, Favorilerinizin ve eşleştirilmiş ajanlarınızın sayısı. Ad, başlık veya adres içermez.
feedback-part-system = Bellek, disk ve masaüstü
feedback-part-system-description = Bu cihazın yuvarlanmış bellek miktarı ve boş disk alanı, ayrıca { -brand-short-name } işlemlerinin sayısı ve bellek kullanımı. Linux’ta masaüstü ortamınız, Wayland veya X11 ve { -brand-short-name } paketi.
feedback-part-prefs = Değiştirdiğiniz tarayıcı ayarları
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Varsayılan değerinde olmayan her ayarın adı ve değeri, örneğin browser.startup.page = 3. Giriş sayfanız gibi metin içeren bir ayar yalnızca "(changed)" olarak görünür.
feedback-part-extensions = Yüklü uzantılar · { $count }
feedback-part-extensions-description = Her uzantının adı, kimliği, sürümü, açık olup olmadığı ve { -brand-short-name } ile çalışıp çalışmadığı. Uzantıların dosyaları veya ayarları gönderilmez.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Her uzantının adı, kimliği, sürümü, açık olup olmadığı ve { -brand-short-name } ile çalışıp çalışmadığı. Uzantıların dosyaları veya ayarları gönderilmez.
feedback-part-extensions-description-more = { $names } ve { $more } uzantı daha. Her uzantının adı, kimliği, sürümü, açık olup olmadığı ve { -brand-short-name } ile çalışıp çalışmadığı. Uzantıların dosyaları veya ayarları gönderilmez.
feedback-part-graphics = Ekran kartı ve sürücüsü
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $compositor } kullanan { $gpu } ve sürücü sürümü. Hangi donanım ivmelenmesi özelliklerinin kapalı olduğu veya çalışmadığı, ayrıca her ekranın boyutu, yenileme hızı, ölçeği ve HDR durumu.
feedback-part-graphics-description-no-gpu = { $compositor } kullanan ekran kartınız ve sürücü sürümü. Hangi donanım ivmelenmesi özelliklerinin kapalı olduğu veya çalışmadığı, ayrıca her ekranın boyutu, yenileme hızı, ölçeği ve HDR durumu.
feedback-part-graphics-description-no-compositor = { $gpu }, bileştiricisi ve sürücü sürümü. Hangi donanım ivmelenmesi özelliklerinin kapalı olduğu veya çalışmadığı, ayrıca her ekranın boyutu, yenileme hızı, ölçeği ve HDR durumu.
feedback-part-graphics-description-unknown = Ekran kartınız, bileştiricisi ve sürücü sürümü. Hangi donanım ivmelenmesi özelliklerinin kapalı olduğu veya çalışmadığı, ayrıca her ekranın boyutu, yenileme hızı, ölçeği ve HDR durumu.
feedback-part-crashes = Çökme listesi · { $count }
feedback-part-crashes-description = Son çökmelerin her birinin kimliği ve zamanı. Anlık görüntüler gönderilmez.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Tarayıcı çökmesinin anlık görüntüsü · { $time }
feedback-crash-title-content = Sekme çökmesinin anlık görüntüsü · { $time }
feedback-crash-title-other = { $process } işlemi çökmesinin anlık görüntüsü · { $time }
feedback-crash-description-main = { -brand-short-name } ana işleminin belleğinin bir kopyası ve işlemin yüklediği kitaplıklar.
feedback-crash-description-content = Çöken sekmenin belleğinin bir kopyası ve sekmenin yüklediği kitaplıklar.
feedback-crash-description-other = Çöken { $process } işleminin belleğinin bir kopyası ve işlemin yüklediği kitaplıklar.
# A warning under a crash snapshot's description.
feedback-crash-warning = Açık olan sayfalarınızdan parçalar içerebilir.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Çökme · { $time }
feedback-crash-sent-description = Bu çökmeden sonra açılan çökme penceresinden zaten gönderildi.
