# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Başka bir tarayıcı
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (tüm veriler)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Adsız Workspace
export-untitled-group = Adsız grup
# The title of the window that picks where to save the file.
export-pick-title = Dışa aktar
# The names of the file, before its extension.
export-file-name = { $browser } için { -brand-short-name } { $day }
export-file-name-complete = { -brand-short-name } verileri { $day }
export-failed = Dosya kaydedilemedi. Başka bir yer deneyin.
export-saved = Kaydedildi.
export-done = Tamam
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Başka bir tarayıcıya aktar
export-lede = Her Workspace bir yer imi klasörü olur, Favoriler de yeni tarayıcının sık kullanılanlar çubuğuna gider.
export-targets-label = Geçtiğiniz tarayıcı
export-choices-label = Dışa aktarılacaklar
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace’ler
export-favorites = Favoriler
export-history = Geçmiş
# Shown when export-target-complete is chosen.
export-complete-note = Dosya, { -brand-short-name } tarayıcısının bu cihazda tuttuğu her şeyi şifresi çözülmüş düz JSON olarak içerir: Workspace’ler, Favoriler, geçmiş ve ayarlar. Dosyada hiçbir anahtar yer almaz.
export-cancel = Vazgeç
# The button that picks where to save the file.
export-confirm = Dışa aktar…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = Chrome’da “Yer işaretleri ve listeler” › “Yer işaretlerini ve ayarları içe aktar”ı, ardından “Yer İşaretleri HTML Dosyası”nı seçip bu dosyayı seçin.
export-notice-edge = Edge’de “Ayarlar” › “Profiller” › “Tarayıcı verilerini içeri aktar”ı açın, “Sık kullanılanlar veya yer işaretleri HTML dosyası”nı seçip bu dosyayı seçin.
export-notice-edge-open = Bir Workspace’i sekme grubu olarak açmak için klasörüne sağ tıklayıp “Tümünü yeni sekme grubunda aç”ı seçin. Workspace’i bir Edge çalışma alanına dönüştürmek için klasörü yeni pencerede açıp “Çalışma alanı oluştur”u seçin.
export-notice-brave = Brave’de “Yer işaretleri” › “Yer işaretlerini ve ayarları içe aktar”ı, ardından “Yer İşaretleri HTML Dosyası”nı seçip bu dosyayı seçin.
export-notice-vivaldi = Vivaldi’de “Dosya” › “Uygulamalardan veya dosyalardan içe aktar”ı, ardından “Yer İmleri HTML Dosyası”nı seçip bu dosyayı seçin.
export-notice-opera = Opera’da “Ayarlar” › “Yer imlerini ve ayarları içe aktar”ı açın, “Yer İmleri HTML Dosyası”nı seçip bu dosyayı seçin.
export-notice-arc = Arc yalnızca başka bir tarayıcıdan içe aktarır. Bu yüzden dosyayı önce Chrome’a aktarın: “Yer işaretleri ve listeler” › “Yer işaretlerini ve ayarları içe aktar” › “Yer İşaretleri HTML Dosyası”. Sonra Arc’ta Chrome’dan içe aktarın.
export-notice-dia = Dia yalnızca başka bir tarayıcıdan içe aktarır. Bu yüzden dosyayı önce Chrome’a aktarın: “Yer işaretleri ve listeler” › “Yer işaretlerini ve ayarları içe aktar” › “Yer İşaretleri HTML Dosyası”. Sonra Dia’da Chrome’dan içe aktarın.
export-notice-firefox = Firefox’ta “Ayarlar” › “Genel” › “Verileri içe aktar”ı açın, “HTML dosyasındaki yer imleri”ni seçip bu dosyayı seçin.
export-notice-zen = Zen’de “Ayarlar” › “Genel” › “Verileri içe aktar”ı açın, “HTML dosyasındaki yer imleri”ni seçip bu dosyayı seçin.
export-notice-safari = Safari’de “Dosya” › “Tarama Verilerini Dosyadan veya Klasörden İçe Aktar”ı seçip bu dosyayı seçin.
export-notice-safari-open = Bir Workspace’i Sekme Grubu olarak açmak için klasörüne Kontrol tuşuyla tıklayıp “Yeni Sekme Grubunda Aç”ı seçin.
export-notice-other = Bu dosyayı, tarayıcınızın yer imi ayarlarında yer imi HTML dosyası seçeneğinin sunulduğu yerden içe aktarın.
export-notice-other-open = Her Workspace bir klasördür, Workspace’in grupları da bu klasörün içindeki klasörlerdir.
export-notice-complete = Bu dosya, { -brand-short-name } tarayıcısının tuttuğu her şeyi düz JSON olarak ve bunu açıklayan bir README ile birlikte içerir.
export-notice-complete-keep = Bu dosya şifrelenmemiştir. Dosyayı yalnızca sizin ulaşabileceğiniz bir yerde saklayın.
# For Chrome and Brave.
export-notice-open-tab-group = Bir Workspace’i sekme grubu olarak açmak için klasörüne sağ tıklayıp “Tümünü yeni sekme grubunda aç”ı seçin.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Her Workspace, sekmelerinin bulunduğu bir klasördür. Sekmeleri geri getirmek için klasörü açın.
# For Arc and Dia.
export-notice-arrives-as-folder = Her Workspace, sekmelerinin bulunduğu bir klasör olarak gelir.
# For Firefox and Zen.
export-notice-firefox-places = Favoriler yer imleri araç çubuğuna gelir, her Workspace de “Diğer yer imleri” altında bir klasör olur.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Bugün { $time }
backup-when-yesterday = Dün { $time }
backup-when-day = { $day } { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, { -brand-short-name } açılırken
backup-label-before-delete = { $when }, siz bir grubu veya Workspace’i silmeden önce
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $tabs ->
        [one] { $tabs } sekme
       *[other] { $tabs } sekme
    }
backup-none-title = { -brand-short-name } tarayıcısında geri yüklenecek yedek yok
backup-none-body = { -brand-short-name }, Workspace’lerinizi günde bir kez yedekler.
backup-ok = Tamam
backup-restore-title = Workspace’leriniz geri yüklensin mi?
backup-restore-body = Tüm cihazlardaki Workspace’leriniz seçilen yedekle değiştirilir. Bu işlemi geri alabilmeniz için { -brand-short-name } önce şimdiki Workspace’lerinizin yedeğini alır.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name }, seçtiğiniz yedekteki Workspace’lerle yeniden başlar.
# The label of the list of backups.
backup-choices-label = Yedeğin tarihi
backup-restore = Geri yükle
backup-failed-title = { -brand-short-name } yedeği geri yükleyemedi
backup-failed-body = Workspace’leriniz değişmedi.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Parmak izi { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Eşitleme anahtarınızı kaydedin
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } eşitleme anahtarı
# The first line of the saved file.
backup-key-file-title = { -brand-short-name } eşitleme anahtarı
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Eşitleme anahtarı, eşitlenen { -brand-short-name } Workspace’lerinizin kilidini açar. Eşitleme anahtarı yalnızca sizin cihazlarınızda bulunur. Eşitleme anahtarını bir parola yöneticisindeki güvenli bir notta saklayın. Eşitleme anahtarını asla eşitleme klasöründe tutmayın. Tüm cihazlarınızı kaybederseniz { -brand-short-name } tarayıcısını yeni bir cihaza kurun. Önce “{ -brand-short-name } tarayıcısını başka bir cihazda kullanıyorum”u, sonra eşitleme klasörünü, sonra da “Yedekten geri yükle”yi seçin. Yukarıdaki kodu yapıştırın.
backup-key-save-failed = { -brand-short-name } eşitleme anahtarını seçilen yere kaydedemedi. Başka bir yer seçin veya eşitleme anahtarını kopyalayın.
# Shown on the Copy button once the key is copied.
backup-key-copied = Kopyalandı
backup-key-copied-status = { -brand-short-name } eşitleme anahtarını kopyaladı. Eşitleme anahtarını bir parola yöneticisindeki güvenli bir nota yapıştırın.
backup-key-refused = { -brand-short-name } eşitleme anahtarını eşitleme klasörüne kaydedemez. Eşitleme klasörünü açabilen herkes anahtarla Workspace’lerinizi okuyabilir. Başka bir yer seçin.
backup-key-warned = { -brand-short-name } eşitleme anahtarını kaydetti. Dosya, eşitleme klasörüyle aynı bulut hesabında duruyor. Bulut hesabına giren herkes Workspace’lerinizi okuyabilir. Eşitleme anahtarı için parola yöneticisi daha güvenli bir yerdir.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Eşitleme anahtarınızı yedekleyin
backup-key-body = Eşitleme anahtarı, eşitlenen Workspace’lerinizin kilidini açar. Eşitleme anahtarı yalnızca sizin cihazlarınızda bulunur. Bir kopyasını güvenli bir yerde saklayın.
# The button that copies the sync key.
backup-key-copy = Kopyala
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Eşitleme anahtarını bir parola yöneticisinde saklayın
backup-key-step-copy = Kopyala’ya basın.
backup-key-step-note = 1Password, Bitwarden, Apple Parolalar veya başka bir parola yöneticisinde “{ -brand-short-name } eşitleme anahtarı” adlı güvenli bir not oluşturun. Kodu nota yapıştırın.
backup-key-step-restore = Tüm cihazlarınızı kaybederseniz { -brand-short-name } tarayıcısını yeni bir cihaza kurun. Önce eşitleme klasörünü, sonra “Yedekten geri yükle”yi seçin.
backup-key-other-ways = Eşitleme anahtarını bir dosyaya kaydedebilir veya yazdırabilirsiniz. Eşitleme anahtarını asla eşitleme klasöründe tutmayın.
backup-key-print = Yazdır…
backup-key-save = Dosyaya kaydet…
backup-key-done = Tamam
