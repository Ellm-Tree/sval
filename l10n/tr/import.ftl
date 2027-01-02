# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Diğer tarayıcılar aranıyor…
import-none-found = Bu cihazda başka tarayıcı bulunamadı.
# The name of the list of browsers.
import-sources-label = Tarayıcılar
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] İçe aktarılabilecek { $count } tarayıcı bulundu.
       *[other] İçe aktarılabilecek { $count } tarayıcı bulundu.
    }
import-add-file = Yer imi dosyasını içe aktar…
# "Export" is a command in the other browser.
import-add-file-hint = Yer imi dosyası almak için diğer tarayıcınızın yer imi yöneticisini açıp “Dışa aktar”ı seçin.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Yer imi dosyasını içe aktar
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Arc dışa aktarımı
import-could-not-read = { $name } okunamadı.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace’ler
import-term-workspaces-meaning = Biri iş, biri ev için olabilen sekme kümeleri.
import-term-favorites = Favoriler
import-term-favorites-meaning = Her Workspace’ten açabileceğiniz bağlantılar.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Yer imi dosyası
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = { $title } ayrıntılarını gizle
import-row-show-details = { $title } ayrıntılarını göster
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = { $browser } tarayıcısından içe aktarmak için Sistem Ayarları › Gizlilik ve Güvenlik › Tam Disk Erişimi bölümünde { -brand-short-name } için izin verin.
import-row-open-system-settings = Sistem Ayarları’nı aç
import-row-unreadable-file = Bu dosya okunamadı.
import-row-unreadable-browser = Bu tarayıcı okunamadı.
import-row-quit-first = { $browser } açıkken { $browser } okunamıyor. { $browser } uygulamasından çıkıp yeniden deneyin.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } sekme
       *[other] { $tabs } sekme
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } sekme
       *[other] { $tabs } sekme
    }, { $bookmarks ->
        [one] { $bookmarks } yer imi
       *[other] { $bookmarks } yer imi
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } sekme
       *[other] { $tabs } sekme
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } sekme
       *[other] { $tabs } sekme
    }, { $bookmarks ->
        [one] { $bookmarks } yer imi
       *[other] { $bookmarks } yer imi
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } yer imi
       *[other] { $bookmarks } yer imi
    }
import-summary-nothing = İçe aktarılacak bir şey yok
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } yer imi. Açık sekmeler şifreli.
       *[other] { $bookmarks } yer imi. Açık sekmeler şifreli.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. { $count } profil okunamadı.
       *[other] { $summary }. { $count } profil okunamadı.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. { $browser } uygulamasından çıkıp yeniden deneyin.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. { $count } profil okunamadı. { $browser } uygulamasından çıkıp yeniden deneyin.
       *[other] { $summary }. { $count } profil okunamadı. { $browser } uygulamasından çıkıp yeniden deneyin.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = “{ $name }”
import-folded-no-workspace = Workspace yok
import-folded-no-space = Space yok
import-folded-workspaces = { $total } Workspace’ten { $kept } tanesi
import-folded-spaces = { $total } Space’ten { $kept } tanesi
import-folded-bookmarks-favorites = Yer imleri Favorilere
import-folded-bookmarks-favorites-later = yer imleri Favorilere
import-folded-bookmarks-workspace = Yer imleri “{ $name }” içine
import-folded-bookmarks-workspace-later = yer imleri “{ $name }” içine
import-folded-no-bookmarks = Yer imi yok
import-folded-no-bookmarks-later = yer imi yok
import-folded-history = Geçmiş
import-folded-history-later = geçmiş
import-folded-no-history = Geçmiş yok
import-folded-no-history-later = geçmiş yok
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } açık sekmeleri şifreli tuttuğu için bu sekmeler içe aktarılmaz. Açık sekmeleri getirmek için { $browser } tarayıcısında “Tüm sekmelere yer işareti koy…” komutunu seçin, ardından o klasörü bir Workspace’e aktarın.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace’ler
import-windows-title-spaces = Her Space bir Workspace olur
import-isolated-hint = Yalıtılmış Workspace’lerin kendi oturumları vardır. Yalıtılmış bir Workspace’teki site, aynı siteye başka bir Workspace’te giriş yaptığınızı bilmez.
# A switch on each Workspace's line.
import-isolated = Yalıtılmış
import-isolated-title = Yalıtılmış: Buradaki siteler diğer Workspace’lerdeki oturumları göremez
# The names of the field that holds a Workspace's name.
import-window-name-label = { $source }, { $number }. Workspace için Workspace adı
import-window-name-label-space = { $source }, { $number }. Space için Workspace adı
# The name of the checkbox that chooses a Workspace.
import-window-tick = İçe aktar: { $name }
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser } penceresi { $number }
import-workspace-default-name = { $browser } Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } sekme
       *[other] { $count } sekme
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } sekme
       *[other] { $count } sekme
    }, { $groups ->
        [one] { $groups } grup
       *[other] { $groups } grup
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } sekme
       *[other] { $count } sekme
    }, { $groups ->
        [one] { $groups } klasör
       *[other] { $groups } klasör
    }
import-history = { $browser } geçmişini de içe aktar
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Kullanmadığınız sekmeleri { $browser } gibi arşivle
# The name of the list of times beside import-archive.
import-archive-after = Şu kadar süredir kullanılmayan sekmeleri arşivle

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Gruplar
import-preview-folders = Klasörler
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } sekme
       *[other] { $path } · { $count } sekme
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Grupta olmayanlar · { $count }
import-preview-loose-folder = Klasörde olmayanlar · { $count }
import-preview-pick-group = Sekmelerini görmek için bir grup seçin.
import-preview-pick-folder = Sekmelerini görmek için bir klasör seçin.
# Ends a list that shows only its first few tabs.
import-preview-more = ve { $count } sekme daha

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] { $browser } tarayıcısındaki { $count } yer iminin nasıl içe aktarılacağını seçin:
       *[other] { $browser } tarayıcısındaki { $count } yer iminin nasıl içe aktarılacağını seçin:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Dosyadaki { $count } yer iminin nasıl içe aktarılacağını seçin:
       *[other] Dosyadaki { $count } yer iminin nasıl içe aktarılacağını seçin:
    }
import-bookmarks-favorites = Favorilere
import-bookmarks-workspace = Bir Workspace’e
import-bookmarks-none = İçe aktarma
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = { $browser } yer imleri için Workspace adı
# The name that Workspace starts with.
import-bookmarks-default-name = { $browser } yer imleri

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Taşınacak kayıtlı parola yok
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } tarayıcısında kayıtlı parola yok.
       *[other] { $noneNames } tarayıcılarında kayıtlı parola yok.
    }
import-logins-title = Parolalarınızı parola yöneticinize taşıyın
import-logins-sub = { -brand-short-name } parolaları içe aktarmaz.
import-logins-sub-have =
    { -brand-short-name } parolaları içe aktarmaz. { $count ->
        [one] { $names } tarayıcısında kayıtlı parolalar var.
       *[other] { $names } tarayıcılarında kayıtlı parolalar var.
    }
import-logins-sub-none =
    { -brand-short-name } parolaları içe aktarmaz. { $noneCount ->
        [one] { $noneNames } tarayıcısında kayıtlı parola yok.
       *[other] { $noneNames } tarayıcılarında kayıtlı parola yok.
    }
import-logins-sub-have-none =
    { -brand-short-name } parolaları içe aktarmaz. { $count ->
        [one] { $names } tarayıcısında kayıtlı parolalar var.
       *[other] { $names } tarayıcılarında kayıtlı parolalar var.
    } { $noneCount ->
        [one] { $noneNames } tarayıcısında kayıtlı parola yok.
       *[other] { $noneNames } tarayıcılarında kayıtlı parola yok.
    }
import-logins-hide-steps = Adımları gizle
import-logins-show-steps = Adımları göster
import-logins-step-export = Parolalarınızı şuradan dışa aktarın: { $names }
import-logins-step-import-into = Dosyayı { $manager } içine aktarın
import-logins-step-import = Dosyayı kullandığınız parola yöneticisine aktarın.
import-logins-step-delete = Dışa aktarılan dosyayı silin. Dosyayı açan herkes parolalarınızı okuyabilir.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } ve { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Şifreler ve otomatik doldurma › Google Şifre Yöneticisi › Ayarlar › Şifreleri dışa aktar
import-export-steps-edge = ⋯ › Parolalar › ⋯ › Parolaları dışarı aktar
import-export-steps-brave = brave://password-manager/settings adresini açın, ardından “Şifreleri dışa aktar”ı seçin
import-export-steps-vivaldi = vivaldi://password-manager/settings adresini açın, ardından “Parolaları dışa aktar”ı seçin
import-export-steps-arc = arc://password-manager/settings adresini açın, ardından “Şifreleri dışa aktar”ı seçin
import-export-steps-dia = chrome://password-manager/settings adresini açın, ardından “Şifreleri dışa aktar”ı seçin
import-export-steps-safari = Parolalar uygulamasında Dosya › Tüm Parolaları Dosyaya Aktar…
import-export-steps-firefox = ☰ › Parolalar, ardından ⋯ › Parolaları dışa aktar…
import-export-steps-zen = about:logins adresini açın, ardından ⋯ › Parolaları dışa aktar…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , içe aktarılıyor
import-progress-done = , içe aktarıldı
import-progress-failed = , başarısız
# Buttons at the foot of the import.
import-start-browsing = Gezinmeye başla
import-close = Kapat
import-cancel = Vazgeç
# The button that starts the import.
import-confirm = İçe aktar
import-done = Tamam
# The dialog's title.
import-title = Başka bir tarayıcıdan içe aktar
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Tarayıcılar
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = İçe aktarma ilerlemesi
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = { -brand-short-name } tarayıcısına hoş geldiniz! Arc’a bir selam olarak Arc kartınız, orada geçirdiğiniz her yılla birlikte sizinle geldi. Umarız { -brand-short-name } de web’i Arc kadar keyifli kılar.
import-report-nothing = İçe aktarılacak yeni bir şey yok.
import-report-workspaces =
    { $workspaces ->
        [one] { $workspaces } Workspace { -brand-short-name } tarayıcısına aktarıldı.
       *[other] { $workspaces } Workspace { -brand-short-name } tarayıcısına aktarıldı.
    }
import-report-favorites =
    { $favorites ->
        [one] { $favorites } favori { -brand-short-name } tarayıcısına aktarıldı.
       *[other] { $favorites } favori { -brand-short-name } tarayıcısına aktarıldı.
    }
import-report-history = Gezinti geçmişiniz { -brand-short-name } tarayıcısına aktarıldı.
import-report-workspaces-favorites =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    } ve { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favori
    } { -brand-short-name } tarayıcısına aktarıldı.
import-report-workspaces-history =
    { $workspaces ->
        [one] { $workspaces } Workspace ve gezinti geçmişiniz { -brand-short-name } tarayıcısına aktarıldı.
       *[other] { $workspaces } Workspace ve gezinti geçmişiniz { -brand-short-name } tarayıcısına aktarıldı.
    }
import-report-favorites-history =
    { $favorites ->
        [one] { $favorites } favori ve gezinti geçmişiniz { -brand-short-name } tarayıcısına aktarıldı.
       *[other] { $favorites } favori ve gezinti geçmişiniz { -brand-short-name } tarayıcısına aktarıldı.
    }
import-report-all =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $favorites ->
        [one] { $favorites } favori
       *[other] { $favorites } favori
    } ve gezinti geçmişiniz { -brand-short-name } tarayıcısına aktarıldı.
import-failed-history = { $browser } geçmişi içe aktarılamadı.
import-failed-open = { $browser } verileri açılamadı. Yer imlerinizi { $browser } tarayıcısından HTML dosyası olarak dışa aktarıp o dosyayı içe aktarın.
import-failed-read = { $browser } verileri okunamadı. Yer imlerinizi { $browser } tarayıcısından HTML dosyası olarak dışa aktarıp o dosyayı içe aktarın.
import-try-again = Yeniden dene
import-bookmarks-file = Yer imi dosyasını içe aktar…
import-send-report = Rapor gönder…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Yer imleri menüsü
import-folder-other-bookmarks = Diğer yer imleri
