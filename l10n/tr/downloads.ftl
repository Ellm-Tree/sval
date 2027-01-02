# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = İndirilenler
downloads-clear-list = Listeyi temizle
# The name of the switch between the two views below.
downloads-views-label = Gösterilen indirmeler
downloads-view-this-workspace = Bu Workspace
downloads-view-all-workspaces = Tüm Workspace’ler

## The panel with no downloads to list

downloads-empty-title = Henüz indirme yok
downloads-empty-title-this-workspace = Bu Workspace’te indirme yok
downloads-empty-body-any-workspace = Herhangi bir Workspace’te indirdiğiniz dosyalar bu listede görünür.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = Bu pencerede indirdiğiniz dosyalar bu listede görünür.
downloads-empty-body-elsewhere = Diğer Workspace’lerinizde indirmeler var.
downloads-empty-show-all = Tüm Workspace’leri göster

## The button beside a download, and the row's menu

downloads-action-show = Klasörde göster
downloads-action-cancel = İndirmeyi iptal et
downloads-action-retry = Yeniden dene
downloads-action-review = İndirmeyi incele
downloads-remove-from-list = Listeden kaldır
downloads-menu-pause = Duraklat
downloads-menu-resume = Devam et
downloads-menu-open = Aç
downloads-menu-go-to-page = İndirme sayfasına git
downloads-menu-copy-link = İndirme bağlantısını kopyala
downloads-menu-delete-file = Dosyayı sil

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Başlatılıyor
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = { $time } kaldı
downloads-status-left-rate = { $time } kaldı, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Birkaç saniye kaldı
downloads-status-left-soon-rate = Birkaç saniye kaldı, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = { $time } sonra açılacak
downloads-status-opens-soon = Birkaç saniye sonra açılacak
downloads-status-opens-when-done = Bitince açılacak
downloads-status-paused = Duraklatıldı: { $transfer }
downloads-status-done = Tamamlandı
downloads-status-done-size-site = { $size }, { $site }
downloads-status-done-site = Kaynak: { $site }
downloads-status-missing = Dosya taşınmış veya kayıp
downloads-status-deleted = Dosya silindi
downloads-status-failed = İndirme başarısız
downloads-status-canceled = İptal edildi

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/sn
downloads-duration-seconds = { $seconds } sn
downloads-duration-minutes = { $minutes } dk
downloads-duration-hours = { $hours } sa
downloads-duration-hours-minutes = { $hours } sa { $minutes } dk

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Kaynak: { $name }
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Kaynak: { $name } (ajan Workspace’i)
downloads-from-deleted-workspace = Silinmiş bir Workspace’ten
downloads-from-unknown-tab = { -brand-short-name } tarayıcısının bulamadığı bir sekmeden
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Bilinmeyen Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } birden fazla dosya indirmeye çalışıyor.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = { $site } için indirmeler “Asla izin verme” olarak ayarlı.
downloads-stopped-status = { -brand-short-name } indirmeyi durdurdu.
downloads-stopped-allow-once = Bir kez izin ver
downloads-stopped-always-allow = Her zaman izin ver
downloads-stopped-dont-allow = İzin verme
downloads-stopped-never-allow = Asla izin verme
downloads-stopped-site-settings = Site ayarları

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Geri
downloads-review-learn-more = Daha fazla bilgi al
downloads-review-delete = Dosyayı sil
downloads-review-open = Dosyayı aç
downloads-review-allow = İndirmeye izin ver
downloads-blocked-parental-status = Ebeveyn denetimleri engelledi
downloads-blocked-parental-title = Ebeveyn denetimleri engelledi
downloads-blocked-parental-body = Bu cihazdaki ebeveyn denetimleri bu dosyaya izin vermiyor.
downloads-blocked-organization-status = Kuruluşunuz engelledi
downloads-blocked-organization-title = Kuruluşunuz bu dosyayı engelledi
downloads-blocked-organization-body = Kuruluşunuzun güvenlik yazılımı bu cihazda bu dosyaya izin vermiyor.
downloads-flagged-organization-status = Kuruluşunuz işaretledi
downloads-flagged-organization-title = Kuruluşunuz bu dosyayı işaretledi
downloads-flagged-organization-body = Kuruluşunuzun güvenlik yazılımı bu dosya hakkında uyarıyor. İndirmeye yalnızca dosyanın geldiği siteye güveniyorsanız izin verin.
downloads-uncommon-status = Yaygın olarak indirilmiyor
downloads-uncommon-title = Bu dosya yaygın olarak indirilmiyor
downloads-uncommon-body = Bu dosyayı çok az kişi indirdiği için { -brand-short-name } dosyanın güvenli olup olmadığını bilemiyor. İndirmeye yalnızca dosyanın geldiği siteye güveniyorsanız izin verin.
downloads-unwanted-status = İstenmeyen yazılım olabilir
downloads-unwanted-title = Bu dosya istenmeyen yazılım olabilir
downloads-unwanted-body = İstenmeyen yazılımlar cihazınızı veya ayarlarınızı sizin istemediğiniz şekilde değiştirebilir.
downloads-insecure-status = Şifrelenmeden indirildi
downloads-insecure-title = Bu dosya şifrelenmemiş bir bağlantı üzerinden geldi
downloads-insecure-body = Ağınızdaki biri dosyayı size ulaşmadan önce değiştirmiş olabilir. Site dosyayı bir https adresinde sunuyorsa dosyayı o adresten indirin.
downloads-harmful-status = Zararlı olduğu biliniyor
downloads-harmful-title = Bu dosya cihazınıza zarar verebilir
downloads-harmful-body = Bu dosyanın zararlı olduğu biliniyor.
