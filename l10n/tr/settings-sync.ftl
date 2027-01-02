# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sync and devices category: the sync folder, the user's
### devices, adding a device with a code, restoring from a backup key and
### Crosslink Sync. Also what Sval says about syncing outside Settings: the
### offer of Crosslink Sync, a page scrolled to where another device left
### off, and the question asked when Sval's data moved to another device.

## The sync folder's card.
## Variables:
##   $platform (String) - "macosx", "win" or another system's name.

# The button that shows the sync folder in the system's file manager.
settings-sync-reveal =
    { $platform ->
        [macosx] Finder’da göster
        [win] Dosya Gezgini’nde göster
       *[other] Dosyalar’da göster
    }
# The button that confirms the dialog that asks whether to stop syncing.
settings-sync-stop-confirm = Eşitlemeyi durdur
# The title of the system's dialog that picks a folder.
settings-sync-folder-picker-title = Bir eşitleme klasörü seçin
settings-sync-folder-not-changed = { -brand-short-name } eşitleme klasörünü değiştiremedi.
settings-sync-folder-not-opened = { -brand-short-name } klasörü açamadı.
settings-sync-sync-failed = { -brand-short-name } eşitleme yapamadı.
# Said once sync is set up again with a new sync key.
settings-sync-set-up-again-done = Bu cihazın yeni bir eşitleme anahtarı var. Diğer cihazlarınızın her birini yeniden ekleyin.
# The button beside settings-sync-set-up-again-done.
settings-sync-set-up-again-add-device = Cihaz ekle…

## A sync folder on a file server or with a cloud provider: signing in and
## the dialog that browses for the folder.
## Variables:
##   $service (String) - The cloud provider's name, such as "Dropbox".
##   $host (String) - The file server's name or address.
##   $where (String) - The cloud provider's or the file server's name.
##   $name (String) - The name the user typed for a new folder.

settings-sync-sign-in-failed = { -brand-short-name }, { $service } hesabına giriş yapamadı.
settings-sync-sign-in-not-saved = { -brand-short-name }, { $service } oturumunu kaydedemediği için eşitleme klasörü değişmedi.
settings-sync-password-not-saved = { -brand-short-name } parolayı kaydedemediği için eşitleme klasörü değişmedi.
settings-sync-connect-nextcloud-title = Nextcloud’a bağlan
settings-sync-connect-webdav-title = WebDAV sunucusuna bağlan
settings-sync-connecting = Bağlanılıyor: { $where }…
settings-sync-browser-title-server = { $host } sunucusunda bir klasör seçin
settings-sync-browser-title-cloud = Bir { $service } klasörü seçin
settings-sync-browser-loading = Yükleniyor…
# Shown while the provider makes the user's storage ready for its first use.
settings-sync-browser-setting-up = { $service } hesabınız hazırlanıyor…
settings-sync-browser-empty = Klasör yok
# Google shows an app only the files the app made.
settings-sync-browser-empty-googledrive = Henüz klasör yok. { -brand-short-name }, Google Drive’ınızda yalnızca kendi oluşturduğu klasörleri görebilir.
settings-sync-browser-creating = “{ $name }” oluşturuluyor…
# The name a new folder's field starts with.
settings-sync-browser-new-folder-name = { -brand-short-name }

## The dialog that restores sync from a backup key.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-restore-title = Yedekten geri yükle
settings-sync-restore-body = Yedek anahtarını yapıştırın. { -brand-short-name }, yedek anahtarını şu klasörle karşılaştırarak doğrular: { $folder }.
# The name of the field that takes the backup key.
settings-sync-restore-field = Yedek anahtarı
settings-sync-restore-invalid = Yedek anahtarı 52 harf ve rakamdan oluşur.
settings-sync-restore-confirm = Geri yükle
settings-sync-restore-checking = Yedek anahtarı doğrulanıyor…

## Going back to the sync data this device had before an update.

settings-sync-restore-update-title = Yükseltme öncesindeki veriler geri yüklensin mi?
settings-sync-restore-update-body = { -brand-short-name }, bu cihazın güncellemeden önce sahip olduğu eşitleme verileriyle yeniden başlar. Güncellemeden sonra bu cihazda yaptığınız değişiklikler, kapatılan sekmeler de dahil, bu güncellemeyi almış başka bir cihaz değişiklikleri eşitlemediyse kaybolur.
settings-sync-restore-update-confirm = Geri yükle ve yeniden başlat
settings-sync-restore-update-no-restart-title = { -brand-short-name } şu anda yeniden başlatılamıyor
settings-sync-restore-update-no-restart-body = Güncelleme öncesindeki eşitleme verileriniz geri yüklenmedi.
settings-sync-restore-update-no-restart-ok = Tamam

## What a report about a sync failure, sent from Settings, starts with.
## Variables:
##   $failure (String) - The failure's line in Settings, a whole sentence.
##   $state (String) - What the sync indicator shows, or
##     settings-sync-report-on-this-device-only.

settings-sync-report-context = { $failure } Eşitleme: { $state }.
# In place of the sync indicator's state on a device with no sync folder.
settings-sync-report-on-this-device-only = Yalnızca bu cihazda

## Crosslink Sync's section and the list of the user's devices.

settings-sync-crosslink-heading = Crosslink Sync
settings-sync-crosslink-description = Workspace’leriniz diğer cihazlarınızla doğrudan eşitlenebilir. Böylece değişiklikler aynı ağda veya Tailscale gibi özel bir ağda birkaç saniye içinde ulaşır. { -brand-short-name } eşitleme klasörü üzerinden eşitlemeyi de sürdürür.
settings-sync-crosslink-switch = Crosslink Sync’i aç
settings-sync-crosslink-switch-description = Crosslink Sync her cihazda açık olmalıdır.
settings-sync-places-switch = Kalınan yerden devam et
settings-sync-places-switch-description = Başka bir cihazda okumayı sürdürdüğünüz bir sekmeye geçtiğinizde sayfa kaldığınız yere kayar.
settings-sync-devices-heading = Cihazlarınız
settings-sync-devices-description = Bu cihazlar Workspace’lerinizi eşitliyor. Bu cihaz için yazdığınız ad diğer cihazlarınızda görünür.
# The accessible name of the field that holds this device's name.
settings-sync-device-name-label = Bu cihazın adı
# Beside that field, to tell this device's row from the others.
settings-sync-device-this = Bu cihaz
# Beside another device that Crosslink Sync is connected to.
settings-sync-device-connected = Doğrudan bağlı
settings-sync-devices-none = Bu cihazla eşitleme yapan başka bir cihaz henüz yok.
# This device's name where the system reports none.
settings-sync-device-name-unknown = Bu cihaz

## Add a device: the code this device shows for a new device to type.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".
##   $minutes (String) - The minutes left, such as "59".
##   $seconds (String) - The seconds left, in two digits, such as "07".

settings-sync-offer-folder = { -brand-short-name }, yeni cihazda yazılacak bir kod gösterir. İki cihaz da şu klasörle eşitleme yapmalıdır: { $folder }.
# "Enter code…" is the button of settings-sync-claim-title on the other
# device.
settings-sync-offer-where = Yeni cihazda Ayarlar › Eşitleme ve cihazlar bölümüne gidin, “Kodu gir…”i seçin ve bu kodu yazın.
settings-sync-offer-making = Kod oluşturuluyor…
settings-sync-offer-ready = Kod bir saat boyunca geçerlidir.
# The time left, as minutes and seconds.
settings-sync-offer-expires = Kalan süre: { $minutes }:{ $seconds }
# "Add a device…" is the button that makes a code.
settings-sync-offer-expired = Kodun süresi doldu. Yeni bir kod için yeniden “Cihaz ekle…”yi seçin.
settings-sync-offer-used = Yeni cihaz kodu kullandı.
# Shown on the copy button once the code is copied.
settings-sync-offer-copied = Kopyalandı
settings-sync-offer-not-copied = { -brand-short-name } kodu kopyalayamadı. Kod seçili durumda.
settings-sync-offer-not-withdrawn = { -brand-short-name } kodu iptal edemedi. Kodun süresi bir saat içinde dolacak.
settings-sync-offer-folder-gone = { -brand-short-name } eşitleme klasörünü bulamıyor.
settings-sync-offer-folder-unreachable = { -brand-short-name } eşitleme klasörüne ulaşamıyor.

## Enter code: the dialog on a new device that takes another device's code.
## Variables:
##   $folder (String) - The sync folder's name, such as "Dropbox › Sval".

settings-sync-claim-title = Kodu gir
settings-sync-claim-body = Şu anda bu konumla eşitleme yapan bir cihazda Ayarlar › Eşitleme ve cihazlar › Cihaz ekle bölümüne gidin. İki cihaz da şu klasörle eşitleme yapmalıdır: { $folder }.
# The name of the field that takes the code.
settings-sync-claim-field = Kod
settings-sync-claim-invalid = Kod 12 harf ve rakamdan oluşur, örneğin K7Q4-8MTZ-3RJW.
settings-sync-claim-confirm = Kodu gir
settings-sync-claim-looking = Kod aranıyor…
settings-sync-claim-joining = Katılınıyor…
settings-sync-claim-no-match = Kod işe yaramadı. Kodu kontrol edin veya yeni bir kod alın.
settings-sync-claim-unreadable = { -brand-short-name } eşitleme klasörünü okuyamıyor.
settings-sync-claim-folder-gone = { -brand-short-name } şu klasörü bulamıyor: { $folder }. Klasör bir sürücüde duruyorsa sürücüyü bağlayın.
settings-sync-claim-folder-unreachable = { -brand-short-name } şu klasöre ulaşamıyor: { $folder }. { -brand-short-name }, klasöre ulaşılana kadar kodu aramayı sürdürür.
settings-sync-claim-waiting = { -brand-short-name } kodu şu klasörde henüz bulamadı: { $folder }. Kodun klasöre ulaşması birkaç dakika sürebilir.
settings-sync-claim-found-key = { -brand-short-name }, eşitleme anahtarınızı eşitleme klasöründe buldu.

## The notice that offers Crosslink Sync.

settings-sync-direct-offer-title = Crosslink Sync ile daha hızlı eşitleyin
settings-sync-direct-offer-body = Workspace’leriniz aynı ağdaki diğer cihazlarınızla doğrudan eşitlenebilir. Böylece değişiklikler birkaç saniye içinde ulaşır. Bağlantı güvenli ve şifrelidir.
settings-sync-direct-offer-turn-on = Aç
settings-sync-direct-offer-not-now = Şimdi değil

## The message over a page that Sval scrolled to where the user was reading
## on another device.
## Variables:
##   $place (String) - "exact" when the page is at the place itself, "near"
##     when it is close to it.
##   $device (String) - The other device's name.

settings-sync-place-scrolled =
    { $place ->
        [exact] { $device } cihazında kaldığınız yere kaydırıldı
       *[near] { $device } cihazında kaldığınız yerin yakınına kaydırıldı
    }
# For a device with no name.
settings-sync-place-scrolled-unnamed =
    { $place ->
        [exact] Diğer cihazınızda kaldığınız yere kaydırıldı
       *[near] Diğer cihazınızda kaldığınız yerin yakınına kaydırıldı
    }
# The button that puts the page back where it was.
settings-sync-place-go-back = Geri dön

## The dialog that asks whether Sval's data moved to this device.

settings-sync-moved-title = { -brand-short-name } tarayıcısını bu cihaza mı taşıdınız?
settings-sync-moved-body = { -brand-short-name } en son başka bir cihazda kullanıldı. { -brand-short-name } tarayıcısını bu cihaza taşıdıysanız { -brand-short-name }, taşıdığınız cihaz olarak eşitlemeyi sürdürür. İki cihazı da kullanmaya devam edecekseniz { -brand-short-name } bu cihazı yeni bir cihaz olarak eşitler.
settings-sync-moved-same-device = Aynı cihaz
settings-sync-moved-new-device = Yeni cihaz

## Agent access through Tailscale.

# The name Settings shows for the pairing that agents on the user's tailnet
# connect through.
settings-sync-tailnet-pairing-label = Tailscale üzerinden ajan erişimi

## The Sync card's own words: its heading, the places to sync through, the
## sync folder's row and the reminder to back up the sync key.

settings-sync-heading = Eşitleme
# The places, each a button. They also fill the dialog that
# settings-sync-folder-change opens.
settings-sync-choose-local = Bu cihazdaki bir klasör…
settings-sync-choose-smb = Bir SMB sunucusundaki klasör…
settings-sync-choose-webdav = Bir WebDAV sunucusundaki klasör…
settings-sync-choose-nextcloud = Nextcloud’daki bir klasör…
settings-sync-choose-dropbox = Dropbox’taki bir klasör…
settings-sync-choose-onedrive = OneDrive’daki bir klasör…
settings-sync-choose-googledrive = Google Drive’daki bir klasör…
settings-sync-folder-label = Eşitleme klasörü
settings-sync-folder-change = Değiştir…
settings-sync-backup-missing = Eşitleme anahtarınızın yedeğini kaydetmediniz.
settings-sync-backup-save = Yedek kaydet…
# The title of the dialog that lists the places.
settings-sync-location-title = { -brand-short-name } nerede eşitleme yapsın?
settings-sync-location-cancel = Vazgeç

## The dialog that browses a file server or a cloud provider for the sync
## folder.

settings-sync-browser-title = Bir klasör seçin
settings-sync-browser-new-folder = Yeni klasör…
# The name of the field that takes the new folder's name.
settings-sync-browser-new-name =
    .aria-label = Klasör adı
settings-sync-browser-create = Oluştur
settings-sync-browser-retry = Yeniden dene
# The button that goes to the folder around the one shown.
settings-sync-browser-back = Geri
settings-sync-browser-cancel = Vazgeç
settings-sync-browser-use = Bu klasörü kullan

## The dialogs that connect to an SMB server, a WebDAV server or a
## Nextcloud. A share is a folder an SMB server offers.

settings-sync-server-title = SMB sunucusuna bağlan
settings-sync-server-host = Sunucu adresi
settings-sync-server-share = Paylaşım
settings-sync-server-user = Kullanıcı adı
settings-sync-server-password = Parola
settings-sync-server-cancel = Vazgeç
settings-sync-server-connect = Bağlan

## The card shown after the update that moved the sync data. Help › Send
## Feedback… is the path through the menu bar.

settings-sync-before-update-heading = Eşitleme verileriniz yeni bir sisteme taşındı
settings-sync-before-update-note = { -brand-short-name } 0.1.0-rc.15, Workspace’lerinizi yeni bir yöntemle eşitliyor ve güncelleme sırasında eşitleme verilerinizi yeni sisteme taşıdı. Bir şey yanlış görünüyorsa Yardım › Geri bildirim gönder…’i seçip bize bildirin. Eşitleme çalışmayı bıraktıysa bu cihazın güncellemeden önce sahip olduğu eşitleme verilerini geri yükleyebilirsiniz.
settings-sync-before-update-restore = Yükseltme öncesindeki verileri geri yükle…

## The list of devices and Add a device, where Settings' own markup holds
## the words.

# The list's name.
settings-sync-devices-list =
    .aria-label = Cihazlarınız
settings-sync-offer-open = Cihaz ekle…
settings-sync-offer-heading = Cihaz ekle
# The name of the field that shows the code.
settings-sync-offer-code =
    .aria-label = Tek kullanımlık kod
settings-sync-offer-copy = Kopyala
settings-sync-offer-wait = Kodun yeni cihaza ulaşması birkaç dakika sürebilir. Yeni cihaz eşitleme yapmaya başlayana kadar Ayarlar’ı açık tutun.
settings-sync-offer-warning = Koda ve eşitleme klasörüne sahip olan herkes Workspace’lerinizi okuyabilir ve değiştirebilir.
# The button that makes the code stop working.
settings-sync-offer-withdraw = Kodu iptal et

## The Sync key card

settings-sync-key-heading = Eşitleme anahtarı
settings-sync-key-start-over = Yeni bir eşitleme anahtarıyla baştan başla…
# Shown on a system with no keyring to keep the sync key in.
settings-sync-key-no-keyring = Bu cihazda anahtarlık yok. { -brand-short-name }, eşitleme anahtarını { -brand-short-name } profilinde tutar.
