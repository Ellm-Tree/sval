# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Web sitelerinden yükleme
extensions-install-warn = Bir web sitesi uzantı yüklemeye çalıştığında uyar
extensions-updates-heading = Uzantı güncellemeleri
extensions-updates-wait = Uzantı güncellemelerini yüklemeden önce beklenecek gün sayısı
extensions-updates-wait-description = Beklemek, zararlı bir güncelleme size ulaşmadan önce Mozilla’ya güncellemeyi devre dışı bırakması için zaman tanır.
extensions-empty-title = Henüz uzantı yok
extensions-empty-body = Yüklediğiniz uzantılar bu listede görünür.
extensions-themes-empty-title = Henüz tema yok
extensions-themes-empty-body = Yüklediğiniz temalar bu listede görünür.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Dosyadan uzantı yükle
# The kind of file that dialog lists.
extensions-file-picker-filter = Uzantılar

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Kaldır
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Kaldır: { $name }
extensions-other-add = Ekle
# The button while the extension is being added.
extensions-other-adding = Ekleniyor…
# The accessible name of extensions-other-add.
extensions-other-add-label = Ekle: { $name }
extensions-other-add-failed = { -brand-short-name }, { $name } öğesini ekleyemedi. İnternet bağlantınızı kontrol edip yeniden deneyin.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = { $name } kaldırılsın mı?
extensions-remove-body = { -brand-short-name }, { $name } öğesini ve verilerini bu cihazdan siler.
extensions-remove-confirm = Kaldır
# The status line once the extension or theme is gone.
extensions-removed = { $name } kaldırıldı.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Uzantılar
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Ayarlar
# The heading of the page's first card.
extensions-page-general-card = Uzantı
extensions-page-run = Bu uzantıyı çalıştır
extensions-page-private = Gizli pencerelerde çalıştır
extensions-page-private-description = { $name }, gizli pencerelerde yaptıklarınızı görebilir
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Asla
extensions-page-private-never-description = Bu uzantı gizli pencerelerde çalışamaz
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Her zaman
extensions-page-private-always-description = { $name } uzantısının gizli pencerelerde çalışması gerekiyor
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Bu Workspace’lerde çalıştır
extensions-page-workspaces-description = { $name }, sekmelerinizdeki sayfaları yalnızca açtığınız Workspace’lerde okuyabilir ve değiştirebilir
extensions-page-workspaces-all-on = Tümünü aç
extensions-page-workspaces-all-off = Tümünü kapat
# The row that opens the extension's own settings.
extensions-page-options = Uzantı ayarları
extensions-page-options-open = Aç
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Uzantı ayarları
extensions-page-options-show = Ayarları göster
extensions-page-options-private = { $name } gizli pencerelerde çalışamadığı için uzantının ayarları yalnızca Ayarlar’ı gizli olmayan bir pencerede açtığınızda görünür.
extensions-page-remove = { $name } uzantısını kaldır
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Kaldır
extensions-page-remove-note = { $name } kaldırılırsa uzantı ve verileri bu cihazdan silinir.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Bu uzantıyı otomatik güncelle
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Güncelleme bekliyor
extensions-page-update-installs-on = { $version } sürümünün yükleneceği tarih: { $date }
extensions-page-update-failed = { -brand-short-name } güncellemeyi yükleyemedi. Daha sonra yeniden deneyin.
extensions-page-update-now = Şimdi güncelle
extensions-page-check = Bu uzantının daha yeni bir sürümünü ara
extensions-page-check-now = Şimdi denetle
extensions-page-check-checking = Denetleniyor…
extensions-page-check-installed = { -brand-short-name }, { $version } sürümünü yükledi
extensions-page-check-none = En yeni sürüm { $version }
extensions-page-check-failed = { -brand-short-name } güncellemeyi denetleyemedi veya yükleyemedi. Daha sonra yeniden deneyin.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Geliştiren
extensions-page-fact-version = Sürüm
extensions-page-fact-updated = Son güncelleme
extensions-page-fact-homepage = Ana sayfa

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = İzinler
# Under a permission the user can turn on or off.
extensions-page-permission-optional = İsteğe bağlı
extensions-page-permissions-empty-title = İzin yok
extensions-page-permissions-empty-body = { $name } hiçbir izin istemiyor.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = { $name } uzantısının çalıştığı siteler
extensions-page-sites-every = Her site
extensions-page-sites-except = Bunlar dışındaki her site
extensions-page-sites-only = Yalnızca bu siteler
extensions-page-sites-private-note = Bu siteleri gizli pencerede değiştiremezsiniz.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Kaldır: { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = { $name } uzantısının çalışacağı bir site
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = { $name } uzantısının çalışmayacağı bir site
extensions-page-sites-add = Ekle
extensions-page-sites-invalid = wikipedia.org gibi bir site girin veya bir adres yapıştırın.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Bu uzantının klavye kısayolları
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Değiştir
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Yok
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Yeni kısayol: { $command }
extensions-shortcut-placeholder = Yeni kısayola basın
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { $shortcut } kısayolunu { -brand-short-name } kullanıyor
extensions-shortcut-used-by-extension = { $shortcut } kısayolunu { $name } kullanıyor
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Tuşa basarken ⌘, ⌥ veya ⌃ tuşunu basılı tutun
       *[other] Tuşa basarken Ctrl veya Alt tuşunu basılı tutun
    }
extensions-shortcut-invalid = { -brand-short-name } bu tuşu kısayolda kullanamaz

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Yol göstergeleri
# The round back button's tooltip and accessible name.
extensions-addons-back = Ayarlar’a dön
# The link to Settings, beside the back button.
extensions-addons-crumb = Ayarlar
extensions-addons-source = { -brand-short-name }, Mozilla’nın eklenti kataloğunu kullanır. Bu yüzden eklenti aradığınızda veya yüklediğinizde addons.mozilla.org açılır.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = { $name } bu Workspace’te kullanılamıyor
extensions-off-on-site = { $name }, { $site } sitesinde kapalı

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name }, { -brand-short-name } tarayıcısında beklendiği gibi çalışmayabilir. { $name } yalnızca geçerli Workspace’teki sekmeleri görür.
extensions-compat-remove = Kaldır
extensions-compat-keep = Kalsın

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = Diğer cihazlarınızda, bu cihazda olmayan uzantılar var.
extensions-sync-notice-themes = Diğer cihazlarınızda, bu cihazda olmayan temalar var.
extensions-sync-notice-both = Diğer cihazlarınızda, bu cihazda olmayan uzantılar ve temalar var.
extensions-sync-notice-show-extensions = Uzantıları göster
extensions-sync-notice-show-themes = Temaları göster
extensions-sync-notice-off = Bir daha gösterme
extensions-sync-remove-title = { $name } kaldırılsın mı?
extensions-sync-remove-body-extension = Uzantıyı tüm cihazlardan kaldırmadığınız sürece uzantı diğer cihazlarınızda kalır.
extensions-sync-remove-warning-extension = Uzantıyı tüm cihazlardan kaldırırsanız uzantının eşitlenen ayarları da silinir.
extensions-sync-remove-body-theme = Temayı tüm cihazlardan kaldırmadığınız sürece tema diğer cihazlarınızda kalır.
extensions-sync-remove-here = Bu cihazdan kaldır
extensions-sync-remove-everywhere = Tüm cihazlardan kaldır

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = { $name } yüklenemedi: Çevrimdışısınız.
extensions-password-manager-install-failed-download = { $name } yüklenemedi: İndirme başarısız oldu.
extensions-password-manager-try-again = Yeniden dene

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = Uygulamada “Dosya” › “İçe Aktar”ı (Windows ve Linux’ta ⋯ › “İçe Aktar”) açın, ardından dosyanın geldiği tarayıcıyı seçin.
extensions-password-manager-import-bitwarden = Web kasasında “Araçlar” › “Verileri içe aktar”ı açın, ardından biçim olarak dosyanın geldiği tarayıcıyı seçin.
extensions-password-manager-import-dashlane = Dashlane web uygulamasında “Import data”yı seçin.
extensions-password-manager-import-icloud = Parolalar uygulamasında “Dosya” › “Parolaları Dosyadan İçe Aktar…”ı seçin.
extensions-password-manager-import-keepassxc = “Veritabanı” › “İçe Aktar…” › “CSV”yi seçin, ardından sütunları kontrol edin.
extensions-password-manager-import-lastpass = Web kasasında “Advanced options” › “Import”u açın, ardından dosyanın geldiği tarayıcıyı seçin.
extensions-password-manager-import-nordpass = “Ayarlar” › “Öğeleri içe aktar”ı açın, ardından dosyanın geldiği tarayıcıyı seçin.
extensions-password-manager-import-protonpass = Uzantıda “Ayarlar” › “İçe aktar”ı açın, ardından dosyanın geldiği tarayıcıyı seçin.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Yüklü uzantılar
extensions-install-file = Dosyadan yükle…
extensions-find-more = Daha fazla uzantı bul
extensions-other-heading = Diğer cihazlarınızda
extensions-other-note = { -brand-short-name }, diğer cihazlarınızdaki bir uzantıyı veya temayı yalnızca siz bu cihazda eklediğinizde yükler.
extensions-themes-heading = Temalar
extensions-themes-find-more = Daha fazla tema bul
