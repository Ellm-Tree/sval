# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = { -brand-short-name } tarayıcısına hoş geldiniz
first-run-back = Geri
first-run-later = Kurulumu atla
first-run-quit = { -brand-short-name } uygulamasından çık
first-run-continue = Devam et
first-run-start-browsing = Gezinmeye başla
first-run-try-again = Yeniden dene
first-run-cancel = Vazgeç
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Kurulum ilerlemesi
# "Continue" is the label of first-run-continue.
first-run-step-failed = Bir hata oluştu. Yeniden denemek için “Devam et”e tıklayın.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Dil
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = İndirme ilerlemesi
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } şu dili indiremedi: { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = { -brand-short-name } tarayıcısına hoş geldiniz
first-run-intro-welcome-body = { -brand-short-name } tarayıcısının nasıl çalıştığına kısaca göz atalım.
first-run-intro-workspaces-heading = Sekmeleriniz Workspace’lerde durur
first-run-intro-workspaces-body = Bir Workspace, üzerinde çalıştığınız konunun sekmelerini ve gruplarını bir arada tutar. Workspace’ler arasında geçiş yapmak için sekmelerinizin üstündeki değiştiriciyi kullanın. Split’lerle sekmeleri yan yana gösterin.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Launcher’ı açmak için { $keys } tuşlarına basın
first-run-intro-launcher-body = Web’de arama yapmak, herhangi bir Workspace’teki açık bir sekmeye atlamak veya bir komut çalıştırmak için yazmaya başlayın. Belirli sitelerde arama yapmak için @ kısayollarını kullanın.
first-run-intro-data-heading = Verileriniz sizde kalır
first-run-intro-data-body = { -brand-short-name }, şirketlerin sizi takip etme yollarını engeller. Sekmeleriniz sizin kontrolünüzdeki bir depolama alanı üzerinden eşitlenir, { -brand-short-name } de hiçbir kişisel veri toplamaz. Bu cihazdaki bir yapay zekâ asistanı { -brand-short-name } tarayıcısını yalnızca siz isterseniz kullanabilir. İstemezseniz yapay zekâ tamamen kapalı kalabilir.
first-run-intro-next = İleri
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Başla
first-run-intro-skip = Atla

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Yeni sekme
first-run-scene-work-name = İş
first-run-scene-work-tab-roadmap = 3. çeyrek yol haritası
first-run-scene-work-tab-inbox = Gelen kutusu
# Two tabs shown side by side.
first-run-scene-work-split-review = Tasarım incelemesi
first-run-scene-work-split-spec = Şartname taslağı
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lansman
first-run-scene-work-group-tab-press = Basın kiti
first-run-scene-work-group-tab-status = Durum sayfası
first-run-scene-home-name = Ev
first-run-scene-home-tab-groceries = Market alışverişi
first-run-scene-home-tab-bill = Elektrik faturası
first-run-scene-home-tab-recipes = Pratik akşam yemekleri
first-run-scene-home-group-name = Bahçe
first-run-scene-home-group-tab-seeds = Tohum siparişi
first-run-scene-home-group-tab-tomato = Domates bakımı
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Lizbon gezisi
first-run-scene-trip-tab-flights = Uçuşlar
first-run-scene-trip-tab-apartment = Alfama’da daire
first-run-scene-trip-tab-tram = 28 numaralı tramvay saatleri
first-run-scene-trip-group-name = Yemek
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lizbon
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lizb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lizbon Alfama’da kiralık daire
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = 28 numaralı tramvay · Lizbon tramvayları
first-run-scene-launcher-suggestion-weather = lizbon mayıs hava durumu
first-run-scene-launcher-suggestion-train = lizbon porto tren
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = { -brand-short-name } tarayıcısını ilk kez mi kullanıyorsunuz?
first-run-question-new = { -brand-short-name } tarayıcısında yeniyim
first-run-question-new-detail = { -brand-short-name } tarayıcısını bu cihaza kurun.
first-run-question-join = { -brand-short-name } tarayıcısını başka bir cihazda kullanıyorum
first-run-question-join-detail = Workspace’lerinizi bu cihaza getirin.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Diğer cihazınızın eşitleme yaptığı klasörü seçin
first-run-join-folder-body = { -brand-short-name }, Workspace’lerinizi o klasörde arar.
first-run-choose-folder = Klasör seç…
first-run-connect-smb = SMB sunucusuna bağlan…
first-run-connect-webdav = WebDAV sunucusuna bağlan…
first-run-connect-cloud = Bağlan: { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = { $where } üzerinden eşitleme kuruluyor…
first-run-connecting = Bağlanılıyor: { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Bağlanıldı: { $where }
first-run-folder-chosen = Klasör seçildi
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Değiştir
first-run-choose-another = Başka bir klasör seç
first-run-send-report = Rapor gönder…
first-run-start-new-instead = Bunun yerine yeni başla
first-run-start-syncing-here = Eşitlemeyi burada başlat
first-run-folder-empty = Bu klasörle eşitleme yapan başka cihaz yok.
first-run-folder-empty-icloud = Bu klasörle eşitleme yapan başka cihaz yok. iCloud Drive’ı bu cihazda yeni kurduysanız dosyalarınız hâlâ iniyor olabilir.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = WebDAV sunucusuna bağlan
first-run-nextcloud-heading = Nextcloud’a bağlan
first-run-smb-heading = SMB sunucusuna bağlan
first-run-smb-host = Sunucu adresi
# The name of a shared folder on the server.
first-run-smb-share = Paylaşım
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Ortak
first-run-smb-user = Kullanıcı adı
first-run-smb-password = Parola
first-run-smb-connect = Bağlan
first-run-smb-choose = { $host } sunucusunda bir klasör seçin
first-run-smb-not-kept = { -brand-short-name } parolayı kaydedemediği için klasörü kullanmadı.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Bir { $name } klasörü seçin
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Geri
first-run-cloud-new-folder = Yeni klasör…
first-run-cloud-folder-name = Klasör adı
first-run-cloud-create = Oluştur
first-run-cloud-use = Bu klasörü kullan
first-run-cloud-loading = Yükleniyor…
first-run-cloud-creating = “{ $name }” oluşturuluyor…
first-run-cloud-setting-up = { $name } hesabınız hazırlanıyor…
first-run-cloud-empty = Klasör yok
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Henüz klasör yok. { -brand-short-name }, Google Drive’ınızda yalnızca kendi oluşturduğu klasörleri görebilir.
first-run-cloud-sign-in-failed = { -brand-short-name }, { $name } hesabına giriş yapamadı.
first-run-cloud-not-kept = { -brand-short-name }, { $name } oturumunu kaydedemediği için klasörü kullanmadı.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Diğer cihazınızdaki kodu yazın
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Diğer cihazınızda Ayarlar › Eşitleme ve cihazlar › Cihazlarınız bölümüne gidin ve kodu görmek için “Cihaz ekle…”yi seçin.
first-run-code-label = Kod
first-run-code-wrong = Bu kod işe yaramadı. Diğer cihazınızdaki kodu kontrol edip yeniden yazın.
first-run-waiting-for-service = { $service } hizmetinin diğer cihazınızdan eşitleme yapması bekleniyor…
first-run-waiting = Diğer cihazınız bekleniyor…
first-run-waiting-note-service = Bu işlem birkaç dakika sürebilir. Diğer cihazınız da şu klasöre kaydediyor olmalı: { $folder }.
first-run-waiting-note = Diğer cihazınız da şu klasöre kaydediyor olmalı: { $folder }.
first-run-use-backup = Yedekten geri yükle
first-run-join-backup-heading = Yedek anahtarınızı yazın
first-run-join-backup-body = { -brand-short-name }, eşitlemeyi kurduğunuzda bu anahtarı size gösterdi. Anahtarı parola yöneticinizde veya kaydettiğiniz dosyada ya da çıktıda arayın.
first-run-backup-label = Yedek anahtarı
first-run-adopting = Sekmeleriniz ve ayarlarınız açılıyor…
first-run-joined = Sekmeleriniz ve ayarlarınız burada.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Klasör artık yerinde değil. Klasör bir ağ sürücüsünde veya USB sürücüde duruyorsa sürücüyü yeniden bağlayın.
first-run-problem-denied = { -brand-short-name } tarayıcısının klasördeki dosyaları değiştirme izni yok.
first-run-problem-offline = { -brand-short-name } klasörü okuyamıyor. Klasör bir ağ sürücüsünde duruyorsa ağa bağlı olduğunuzu kontrol edin.
first-run-problem-too-large = { -brand-short-name }, klasördeki bir dosyayı çok büyük olduğu için açamıyor.
first-run-problem-bug = { -brand-short-name } sekmelerinizi ve ayarlarınızı açamıyor. Bu, { -brand-short-name } tarayıcısındaki bir sorundur. Sorunun düzeltilebilmesi için rapor gönderin.

## Importing from another browser

first-run-import-heading = Bilgilerinizi başka bir tarayıcıdan getirin
first-run-import-body = Açık sekmeleriniz Workspace’lere yerleşir. Her profil veya Space bir { -brand-short-name } Workspace’i olur. Yer imleriniz { -brand-short-name } Favoriler menüsüne gider.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Arc kartınız da Arc’ta geçirdiğiniz yıllarla birlikte gelir. Kartı kurulum bitince görebilirsiniz.

## The first Workspace

first-run-workspace-heading = İlk Workspace’inize ad verin
first-run-workspace-body = Bir Workspace, üzerinde çalıştığınız konunun sekmelerini ve gruplarını bir arada tutar.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Varsayılan Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Bir arama motoru seçin
first-run-search-join-body = Diğer cihazınız { $engine } kullandığı için { -brand-short-name } burada da varsayılan olarak { $engine } arama motorunu seçti.
first-run-search-detail-ddg = Sizi takip etmez. Reklamlar yalnızca aradığınız şeyle ilgilidir.
first-run-search-detail-startpage = Google’ın sonuçları, Google’ın takibi olmadan.
first-run-search-detail-brave = Brave’in kendi sonuçları. Hakkınızda profil oluşturmaz.
first-run-search-detail-kagi = Ücretli ve reklamsız. Siteleri üst veya alt sıralara alabilirsiniz.
first-run-search-detail-google = En çok sonuç. Reklam göstermek için sizi takip eder.
first-run-search-detail-bing = Microsoft’un arama motoru. Reklam göstermek için sizi takip eder.
first-run-search-detail-ecosia = Kârını ağaç dikmek için kullanır.
first-run-search-detail-qwant = Avrupa merkezli. Arama geçmişinizi saklamaz.
first-run-search-detail-perplexity = Kaynak bağlantılarıyla yapay zekâ yanıtları.
first-run-search-detail-wikipedia = Yalnızca Wikipedia’da arar.
first-run-search-kagi = Kagi için hesap gerekir.
first-run-search-kagi-sign-in = Kagi’ye giriş yap
first-run-search-kagi-open = Yeni bir pencere açıldı. Kagi’ye o pencerede giriş yapın.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Yeniden aç
first-run-search-kagi-signed-in = Kagi’ye giriş yapıldı.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Kagi’ye giriş yapın veya kaydolun. İşiniz bitince bu pencere kendiliğinden kapanır.

## How much to block

first-run-privacy-heading = { -brand-short-name } ne kadarını engellesin?
first-run-privacy-off = Engelleme yok
first-run-privacy-off-detail = Siteler istedikleri her reklamı ve takip kodunu yükler.
first-run-privacy-balanced = Dengeli engelleme
first-run-privacy-balanced-detail = Reklamları ve takip kodlarını engeller. Çoğu site her zamanki gibi çalışır.
first-run-privacy-strict = Sıkı engelleme
first-run-privacy-strict-detail = Çerez pencerelerini, sosyal medya düğmelerini ve bağlantılardaki takip kodlarını da engeller. Bazı siteler bozulabilir.
first-run-privacy-always-on = Hangisini seçerseniz seçin { -brand-short-name }, dolandırıcılık ve kötü amaçlı yazılım siteleri konusunda sizi yine uyarır.

## The password manager

first-run-password-manager-heading = Hangi parola yöneticisini kullanıyorsunuz?
first-run-password-manager-body = { -brand-short-name } parolalarınızı saklamaz. Parola yöneticinizi seçin, { -brand-short-name } de uzantısını yüklesin.
# The last choice, after the password managers' names.
first-run-password-manager-none = Hiçbiri
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Hiçbir parola uzantısı yüklenmedi. Daha sonra Ayarlar › Parolalar › Parola yöneticisi bölümünden birini seçebilirsiniz.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Birkaç şey daha
first-run-more-body = Bu tercihleri daha sonra Ayarlar’dan değiştirebilirsiniz.
first-run-more-on = Açık
first-run-more-off = Kapalı
first-run-more-panel-side-title = Workspace paneli
first-run-more-panel-side-text = Workspace panelinin pencerenin hangi tarafında duracağını seçin.
first-run-more-panel-side-left = Sol
first-run-more-panel-side-right = Sağ
first-run-more-toolbar-title = Adres çubuğu
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Adres çubuğunun nerede duracağını seçin. Zero-G, adres çubuğunu sayfanın üzerinde yüzdürür ve Workspace panelini gizler.
# The address bar goes above the page.
first-run-more-toolbar-above = Üst
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panel
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Yapay zekâ asistanları
first-run-more-agents-text = Bu cihazdaki yapay zekâ asistanlarının { -brand-short-name } tarayıcısını kullanmasına izin verin. Her asistanı önce yine siz onaylarsınız.
# A checkbox under the AI assistants setting.
first-run-more-tools = Web sitelerinin yapay zekâ asistanlarına araç sunmasına izin ver
first-run-more-tools-detail = Bir web sitesi ajanlara mağazada arama yapmak veya ürünleri karşılaştırmak gibi araçlar sunabilir. Her web sitesini önce siz onaylarsınız.
first-run-more-default-browser-title = Varsayılan tarayıcı
first-run-more-default-browser-text = { -brand-short-name } varsayılan web tarayıcınız olsun.
first-run-more-default-browser-yes = Evet
first-run-more-default-browser-no = Hayır
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Workspace’lerinizi diğer cihazlarınızla doğrudan eşitleyin. Böylece değişiklikler aynı ağda veya Tailscale gibi özel bir ağda birkaç saniye içinde ulaşır.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Hoş geldiniz, { $title }.
first-run-welcome-card = { -brand-short-name } tarayıcısına hoş geldiniz! Bu sizin { -brand-short-name } kartınız: { -brand-short-name } kullanmaya başlamanızın eğlenceli bir hatırası. Umarız { -brand-short-name } kartınızı beğenirsiniz. Bir geri bildiriminiz olursa lütfen bize iletin.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = { -brand-short-name } tarayıcısına hoş geldiniz! Bu sizin { -brand-short-name } kartınız: { -brand-short-name } kullanmaya başlamanızın eğlenceli bir hatırası. Daha önce Arc kullandığınız için Arc kartınızdaki bilgileri buraya taşıdık. Umarız { -brand-short-name } kartınızı beğenirsiniz. Bir geri bildiriminiz olursa lütfen bize iletin.
first-run-welcome-sync-new = Sekmeleriniz şimdilik yalnızca bu cihazda saklanıyor.
first-run-welcome-sync-join = Workspace’leriniz, seçtiğiniz klasör üzerinden diğer cihazınızla eşitleniyor.
first-run-welcome-sync-here = Workspace’leriniz seçtiğiniz klasör üzerinden eşitleniyor.
first-run-welcome-set-up-sync = Eşitlemeyi kur
first-run-welcome-importing = { -brand-short-name }, bilgilerinizi { $browser } tarayıcısından getiriyor.
first-run-welcome-imported = { -brand-short-name }, bilgilerinizi şuradan getirdi: { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Cihazlarınızın ortak kullanacağı klasörü seçin

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } kartı
first-run-card-saved = İndirilenler klasörünüze { $file } adıyla kaydedildi.
first-run-card-save-failed = Resim kaydedilemedi.
# The dialog's title.
first-run-card-dialog-title = { -brand-short-name } kartınız
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Arc’ta başlangıç
first-run-card-fact-sval = { -brand-short-name } başlangıcı
first-run-card-fact-next = Sonraki yıldız
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace’ler
first-run-card-stat-tabs = Açık sekmeler
first-run-card-stat-favorites = Favoriler
first-run-card-stat-pins = Pinler
first-run-card-stat-devices = Eşitleme yapmış cihazlar
first-run-card-stat-rules = Filtrelerim’deki kurallar
first-run-card-stat-blocked = Bu cihazda engellenen takip kodları ve reklamlar
# The button that saves the card's picture.
first-run-card-save = Resmi kaydet
first-run-card-done = Tamam

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host }, girdiğiniz kullanıcı adını ve parolayı kabul etmedi.
first-run-remote-cloud-sign-in = { $name }, { -brand-short-name } oturumunu kabul etmedi.
first-run-remote-smb-denied-folder = { $host } kullanıcı adını ve parolayı kabul etti ama hesabın seçtiğiniz klasöre erişimi yok.
first-run-remote-smb-denied-share = { $host } kullanıcı adını ve parolayı kabul etti ama hesabın girdiğiniz paylaşıma erişimi yok.
first-run-remote-cloud-denied = { $name } hesabınız, { -brand-short-name } tarayıcısının seçtiğiniz klasörü açmasına izin vermiyor.
first-run-remote-smb-gone-folder = { -brand-short-name }, seçtiğiniz klasörü { $host } sunucusunda bulamıyor.
first-run-remote-smb-gone-share = { -brand-short-name }, girdiğiniz paylaşımı { $host } sunucusunda bulamıyor.
first-run-remote-cloud-gone-folder = { -brand-short-name }, seçtiğiniz klasörü { $name } hesabınızda bulamıyor.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name }, { $name } hesabınızda depolama alanı bulamıyor. Depolama alanınızı kurmak için { $name } hizmetini bir tarayıcı sekmesinde açıp yeniden deneyin.
first-run-remote-cloud-refused = { $name } şu hatayı döndürdüğü için { -brand-short-name }, { $name } hesabınızı açamadı: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name }, { $name } hizmetinin döndürdüğü yanıtı okuyamadığı için { $name } hesabınızı açamadı.
first-run-remote-cloud-setting-up = { $name } depolama alanınızı hâlâ hazırlıyor. Birkaç dakika sonra yeniden deneyin.
first-run-remote-smb-unreachable = { -brand-short-name }, { $host } sunucusuna ulaşamıyor. Sunucu adresini kontrol edin ve bu cihazın sunucuyla aynı ağda olduğundan emin olun.
first-run-remote-cloud-unreachable = { -brand-short-name }, { $name } hizmetine ulaşamıyor. İnternet bağlantınızı kontrol edin.
first-run-remote-webdav-sign-in = { $host }, girdiğiniz kullanıcı adını ve parolayı kabul etmedi.
first-run-remote-webdav-denied = { $name }, { -brand-short-name } tarayıcısının klasörü açmasına izin vermiyor.
first-run-remote-webdav-gone = { -brand-short-name }, { $host } adresinde bir WebDAV klasörü bulamıyor. Sunucu adresini kontrol edin.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name }, “{ $folder }” klasörünü { $name } üzerinde bulamıyor.
first-run-remote-webdav-not-webdav = { $host }, girdiğiniz adreste WebDAV sunmuyor. Sunucu adresini kontrol edin.
first-run-remote-webdav-certificate = Bu cihaz, { $host } sunucusunun kullandığı sertifikaya güvenmiyor.
first-run-remote-webdav-refused = { $name } şu hatayı döndürdüğü için { -brand-short-name } klasörü açamadı: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name }, { $host } sunucusuna HTTPS üzerinden ulaşamıyor. Sunucu adresini ve ağ bağlantınızı kontrol edin.
first-run-remote-nextcloud-gone = { -brand-short-name }, dosyalarınızı { $name } üzerinde bulamıyor.
first-run-remote-nextcloud-not-webdav = { -brand-short-name }, Nextcloud’daki klasörü açamadı.
first-run-remote-nextcloud-missing = { -brand-short-name }, { $host } adresinde bir Nextcloud bulamıyor. Sunucu adresini kontrol edin.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name }, Nextcloud’a giriş yapamadı.
first-run-remote-make-refused = { $name } şu hatayı döndürdüğü için { -brand-short-name } klasörü oluşturamadı: { $code }.
first-run-remote-make-not-made = { $name } bu adla bir klasör oluşturamadı. Başka bir ad deneyin.
first-run-remote-make-denied = { $name }, { -brand-short-name } tarayıcısının klasörü oluşturmasına izin vermiyor.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = macOS, { -brand-short-name } uygulamasının “{ $label }” öğesini kullanıp kullanamayacağını sorarsa “Her Zaman İzin Ver”i seçin.
