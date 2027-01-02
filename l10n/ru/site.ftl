# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Не защищено
site-protection-label-dangerous = Опасный сайт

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

site-protection-name-on = Защита включена
site-protection-name-off = Защита для этого сайта отключена
site-protection-name-trackers =
    Защита: { $trackers ->
        [one] заблокирован { $trackers } трекер
        [few] заблокировано { $trackers } трекера
        [many] заблокировано { $trackers } трекеров
       *[other] заблокировано { $trackers } трекеров
    }
site-protection-name-ads =
    Защита: { $ads ->
        [one] заблокировано { $ads } рекламное объявление
        [few] заблокировано { $ads } рекламных объявления
        [many] заблокировано { $ads } рекламных объявлений
       *[other] заблокировано { $ads } рекламных объявлений
    }
site-protection-name-trackers-ads =
    Защита: заблокированы { $trackers ->
        [one] { $trackers } трекер
        [few] { $trackers } трекера
        [many] { $trackers } трекеров
       *[other] { $trackers } трекеров
    } и { $ads ->
        [one] { $ads } рекламное объявление
        [few] { $ads } рекламных объявления
        [many] { $ads } рекламных объявлений
       *[other] { $ads } рекламных объявлений
    }
site-protection-name-fingerprinters =
    Защита: { $fingerprinters ->
        [one] остановлен { $fingerprinters } сборщик цифровых отпечатков
        [few] остановлено { $fingerprinters } сборщика цифровых отпечатков
        [many] остановлено { $fingerprinters } сборщиков цифровых отпечатков
       *[other] остановлено { $fingerprinters } сборщиков цифровых отпечатков
    }
site-protection-name-trackers-fingerprinters =
    Защита: { $trackers ->
        [one] заблокирован { $trackers } трекер
        [few] заблокировано { $trackers } трекера
        [many] заблокировано { $trackers } трекеров
       *[other] заблокировано { $trackers } трекеров
    }, { $fingerprinters ->
        [one] остановлен { $fingerprinters } сборщик цифровых отпечатков
        [few] остановлено { $fingerprinters } сборщика цифровых отпечатков
        [many] остановлено { $fingerprinters } сборщиков цифровых отпечатков
       *[other] остановлено { $fingerprinters } сборщиков цифровых отпечатков
    }
site-protection-name-ads-fingerprinters =
    Защита: { $ads ->
        [one] заблокировано { $ads } рекламное объявление
        [few] заблокировано { $ads } рекламных объявления
        [many] заблокировано { $ads } рекламных объявлений
       *[other] заблокировано { $ads } рекламных объявлений
    }, { $fingerprinters ->
        [one] остановлен { $fingerprinters } сборщик цифровых отпечатков
        [few] остановлено { $fingerprinters } сборщика цифровых отпечатков
        [many] остановлено { $fingerprinters } сборщиков цифровых отпечатков
       *[other] остановлено { $fingerprinters } сборщиков цифровых отпечатков
    }
site-protection-name-trackers-ads-fingerprinters =
    Защита: заблокированы { $trackers ->
        [one] { $trackers } трекер
        [few] { $trackers } трекера
        [many] { $trackers } трекеров
       *[other] { $trackers } трекеров
    } и { $ads ->
        [one] { $ads } рекламное объявление
        [few] { $ads } рекламных объявления
        [many] { $ads } рекламных объявлений
       *[other] { $ads } рекламных объявлений
    }, { $fingerprinters ->
        [one] остановлен { $fingerprinters } сборщик цифровых отпечатков
        [few] остановлено { $fingerprinters } сборщика цифровых отпечатков
        [many] остановлено { $fingerprinters } сборщиков цифровых отпечатков
       *[other] остановлено { $fingerprinters } сборщиков цифровых отпечатков
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Соединение не защищено. { $protections }
site-protection-name-mixed = Части этой страницы не защищены. { $protections }
site-protection-name-exception = Вы доверяете сертификату этого сайта. { -brand-short-name } не смог проверить сертификат. { $protections }
site-protection-name-dangerous = Опасный сайт. { -brand-short-name } заблокировал этот сайт.
site-protection-name-cert-error = Ошибка сертификата. { -brand-short-name } не загрузил страницу.
site-protection-name-https-only-error = Соединение не защищено. { -brand-short-name } не загрузил страницу.
site-protection-name-net-error = Страница не загружена.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Утечка данных: { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Защита действует только на сайтах.
site-protection-internal-extension-name = { $extension }, страница расширения. Защита действует только на сайтах.
site-protection-internal-file-name = Локальный файл. Защита действует только на сайтах.
site-protection-internal-sval-name = Страница { -brand-short-name }. Защита действует только на сайтах.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Не сайт
site-protection-internal-extension-status = Страница расширения
site-protection-internal-extension-line = Из расширения
site-protection-internal-file-title = Локальный файл
site-protection-internal-file-status = На этом устройстве
site-protection-internal-file-line = Файл на этом устройстве
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Собственная страница { -brand-short-name }
site-protection-internal-sval-line = Встроена в { -brand-short-name }
site-protection-internal-well = Блокировка и управление сайтом не действуют на собственные страницы { -brand-short-name }, локальные файлы и расширения. Ничто на этой странице не обращается к сети, пока вы сами об этом не попросите.
site-protection-internal-well-other = У этой страницы нет веб-адреса, поэтому блокировка и управление сайтом на неё не действуют.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Защита
# The line under the site's name.
site-protection-status-on = Защита включена
site-protection-status-off = Защита для этого сайта отключена
site-protection-status-not-loaded = Страница не загружена
# The button that goes back from a list or from the connection's details.
site-protection-back = Назад
site-protection-footer-sync = Ваши настройки синхронизируются со всеми вашими устройствами.
site-protection-footer-private = Настройки, сделанные в приватных окнах, действуют, пока вы не закроете эти окна, и не синхронизируются.
# A link to Settings' list of sites.
site-protection-manage-sites = Управление сайтами

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = На этой странице
# The heading while protections are off for the site.
site-protection-rows-allowed = Разрешено на этой странице
site-protection-list-trackers = Заблокированные трекеры
site-protection-list-trackers-on = Трекеры, заблокированные на { $site }
site-protection-list-ads = Заблокированная реклама
site-protection-list-ads-on = Реклама, заблокированная на { $site }
site-protection-list-fingerprinting = Сбор цифровых отпечатков остановлен
site-protection-list-fingerprinting-on = Сбор цифровых отпечатков остановлен на { $site }
site-protection-list-allowed = Загруженные трекеры
site-protection-list-allowed-on = Трекеры, загруженные на { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas выдал ложные ответы
site-protection-false-fonts = Шрифты выдали ложные ответы
site-protection-false-canvas-fonts = Canvas и шрифты выдали ложные ответы
site-protection-list-empty = Сейчас на этой странице ничего нет.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Другое
# The button that copies a listed site's addresses.
site-protection-list-copy = Копировать

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Настройки
site-protection-switches-site = Этот сайт
site-protection-switches-note = При изменении вкладка обновляется
site-protection-main = Защита
site-protection-main-site = Защита для этого сайта
site-protection-main-sub = Блокирует трекеры и рекламу и противодействует сборщикам цифровых отпечатков.
site-protection-fp = Защита от сборщиков цифровых отпечатков
site-protection-fp-sub = Отключите, чтобы сайт мог читать настоящие значения вашего устройства.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Включите, чтобы сохранить на этом сайте полную защиту.
site-protection-fp-private-fix = Приватные окна всегда используют на этом сайте исправление от Mozilla, поэтому включить здесь полную защиту нельзя.
site-protection-fp-private = Приватное окно не может отключить защиту от сборщиков цифровых отпечатков отдельно. Вместо этого отключите всю защиту для этого сайта.
site-protection-compat = Исправление от Mozilla ослабляет защиту на этом сайте, поэтому сайту проще распознать ваше устройство.

## The connection's line in the protection panel

site-connection-line-secure = Соединение защищено
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Этот сайт видят ваше защитное ПО или ИТ-отдел
site-connection-line-blocked-parts = { -brand-short-name } заблокировал небезопасные части этой страницы
site-connection-line-associated = Открыта с другой страницы
site-connection-line-http = Соединение не защищено
site-connection-line-mixed = Части этой страницы не защищены
site-connection-line-exception = Исключение для сертификата
site-connection-line-cert-error = Ошибка сертификата
site-connection-line-https-only-error = Соединение не защищено
site-connection-line-dangerous = Опасный сайт
site-connection-line-net-error = Нет соединения
site-connection-line-local = Нет соединения, которое можно показать
site-connection-note-custom-root = Антивирусы и организации часто проверяют сайты таким способом.
site-connection-note-blocked-parts = Эта страница пыталась загрузить некоторые части способом, при котором их могли бы подменить посторонние, поэтому { -brand-short-name } заблокировал эти части. Если что-то на странице не работает, причина, скорее всего, в этом.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Это соединение не приватное
site-connection-card-http-body = Всё, что вы здесь вводите, например пароли или номера карт, могут прочитать или изменить другие люди в сети.
site-connection-card-mixed-title = Части этой страницы не приватные
site-connection-card-mixed-body = Некоторые изображения или медиафайлы на этой странице загружаются без шифрования, поэтому другие люди в сети могут их видеть или менять.
site-connection-card-exception-title = Вы решили доверять этому сертификату
site-connection-card-exception-body = { -brand-short-name } не смог проверить, кому принадлежит этот сайт.
site-connection-card-cert-error-title = { -brand-short-name } не загрузил эту страницу
site-connection-card-cert-error-body = { -brand-short-name } не смог проверить сертификат этого сайта. Возможно, кто-то выдаёт себя за этот сайт.
site-connection-card-https-only-error-title = { -brand-short-name } не загрузил эту страницу
site-connection-card-https-only-error-body = Этот сайт не предлагает защищённого соединения, а режим «Только HTTPS» включён.
site-connection-card-dangerous-title = { -brand-short-name } заблокировал этот сайт
site-connection-card-dangerous-body = По имеющимся сообщениям, этот сайт крадёт информацию или устанавливает вредоносные программы.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Соединение защищено
site-connection-view-secure-sub = Это { $site }, и то, что вы отправляете, шифруется.
site-connection-view-mixed-title = Части этой страницы не защищены
site-connection-view-mixed-sub = Страница зашифрована, но некоторые изображения или медиафайлы на ней — нет.
site-connection-view-exception-title = Вы доверяете этому сертификату
site-connection-view-exception-sub = { -brand-short-name } не смог проверить сертификат. Вы добавили исключение для этого сайта.
site-connection-view-http-title = Соединение не защищено
site-connection-view-http-sub = { $site } не использует HTTPS. Всё, что вы отправляете, можно прочитать в сети.
site-connection-view-cert-error-title = Ошибка сертификата
site-connection-view-cert-error-sub = { -brand-short-name } не смог проверить сертификат этого сайта и поэтому не загрузил страницу.
site-connection-view-https-only-error-title = Соединение не защищено
site-connection-view-https-only-error-sub = У { $site } нет защищённой версии, поэтому { -brand-short-name } не открыл этот сайт.
site-connection-view-dangerous-title = Опасный сайт
site-connection-view-dangerous-sub = Об этом сайте сообщают как о вредоносном, поэтому { -brand-short-name } не загрузил его.
# Opens the page's details in a window of their own.
site-connection-more = Подробнее
# Under "More information": the name of the window that opens.
site-connection-more-sub = Информация о странице

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Подтверждён как
site-cert-not-verified = Не подтверждён
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (подтверждено в ЕС)
site-cert-issued-by = Кем выдан
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (самоподписанный)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (установлен на этом устройстве)
# The dates the certificate is good for.
site-cert-valid = Действителен
site-cert-encryption = Шифрование
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Нет
site-cert-remove-exception = Удалить исключение для сертификата
site-cert-remove-exception-hint = { -brand-short-name } снова предупредит вас и перестанет загружать этот сайт.

## HTTPS-Only Mode in the connection's details

site-https-only-label = «Только HTTPS» на этом сайте
site-https-only-note = Отключено, потому что вы сделали исключение. Включите, чтобы сначала пробовать HTTPS. Вкладка обновится.
site-https-only-note-private = Отключено, потому что вы сделали исключение для этого сайта. Приватное окно не может удалить исключение.
site-https-only-note-saved = Отключено для этого сайта на всех устройствах. Включите, чтобы снова видеть предупреждение. Вкладка обновится.
site-https-only-open = Открыть сайт
site-https-only-always-devices = Всегда открывать на всех ваших устройствах
site-https-only-always = Всегда открывать этот сайт без предупреждения

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = На этом сайте была утечка данных
site-breach-meta-accounts = { $month } · аккаунтов: { $accounts }
site-breach-body = Если у вас здесь есть аккаунт, смените его пароль.
site-breach-body-exposed = Раскрытые данные: { $classes }. Если у вас здесь есть аккаунт, смените его пароль.
site-breach-source = Данные { $source }
site-breach-dismiss = Закрыть

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Настройки сайта
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Настройки сайта. У этого сайта есть Colorshift.
site-controls-remove-name = Убирать с этого сайта
site-controls-remove-count =
    { $count ->
        [one] Убирать с этого сайта ({ $count } правило убирает элементы здесь)
        [few] Убирать с этого сайта ({ $count } правила убирают элементы здесь)
        [many] Убирать с этого сайта ({ $count } правил убирают элементы здесь)
       *[other] Убирать с этого сайта ({ $count } правил убирают элементы здесь)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Убирать с этого сайта: включено. Щёлкните, чтобы выйти.
site-controls-remove-off-private = Убирать с этого сайта (отключено в приватных окнах)
site-controls-remove-off-no-site = Убирать с этого сайта (только на сайтах)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (убрано до обновления страницы: { $count })
site-controls-snip-on = Snip: включён. Щёлкните, чтобы выйти.
site-controls-snip-off-no-site = Snip (только на сайтах)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (недоступен на этой странице)
site-controls-markup-on = Markup: включён. Щёлкните, чтобы выйти.
site-controls-colorshift-name = Colorshift для этого сайта
site-controls-colorshift-off-private = Colorshift для этого сайта (отключён в приватных окнах)
site-controls-colorshift-off-no-site = Colorshift для этого сайта (только на сайтах)
site-controls-clean-address-name = Копировать чистый адрес

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Видео и звук
site-controls-media-sharing-screen = Видео и звук: воспроизводятся. Остановить видео и звук нельзя, пока эта страница показывает ваш экран.
site-controls-media-using-device = Видео и звук: воспроизводятся. Остановить видео и звук нельзя, пока эта страница использует вашу камеру или микрофон.
site-controls-media-allowed-visit = Видео и звук: разрешены на это посещение. Щёлкните, чтобы остановить.
site-controls-media-allowed-always = Видео и звук: всегда разрешены на этом сайте. Щёлкните, чтобы остановить.
site-controls-media-allowed = Видео и звук: разрешены. Щёлкните, чтобы остановить.
site-controls-media-asked =
    { $what ->
        [video] Видео и звук: эта страница пыталась воспроизвести видео. Щёлкните, чтобы разрешить на это посещение.
        [audio] Видео и звук: эта страница пыталась воспроизвести звук. Щёлкните, чтобы разрешить на это посещение.
       *[media] Видео и звук: эта страница пыталась воспроизвести медиа. Щёлкните, чтобы разрешить на это посещение.
    }
site-controls-media-stopped-visit = Видео и звук: остановлены на это посещение. Щёлкните, чтобы разрешить на это посещение.
site-controls-media-blocked-always = Видео и звук: никогда не разрешены на этом сайте. Щёлкните, чтобы разрешить на это посещение.
site-controls-media-blocked = Видео и звук: заблокированы. Щёлкните, чтобы разрешить на это посещение.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } хочет воспроизвести видео.
        [audio] { $host } хочет воспроизвести звук.
       *[media] { $host } хочет воспроизвести медиа.
    }
site-media-ask-allow-visit = Разрешить на это посещение
site-media-ask-allow-visit-accesskey = Р
site-media-ask-block-visit = Не разрешать на это посещение
site-media-ask-block-visit-accesskey = Н
site-media-ask-allow-always = Всегда разрешать
site-media-ask-allow-always-accesskey = В

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Камера
site-kind-microphone = Микрофон
site-kind-screen = Экран
site-kind-geo = Местоположение
site-kind-xr = VR-гарнитура
site-kind-serial = Последовательное устройство
site-kind-desktop-notification = Уведомления
site-kind-persistent-storage = Хранилище
site-kind-storage-access = Куки
# Stands for a kind that has no name of its own.
site-kind-other = Разрешение

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Камера используется. Щёлкните, чтобы отключить.
site-controls-live-camera-muted = Камера отключена. Щёлкните, чтобы включить.
site-controls-live-microphone = Микрофон используется. Щёлкните, чтобы отключить.
site-controls-live-microphone-muted = Микрофон отключён. Щёлкните, чтобы включить.
site-controls-live-screen = Идёт показ вашего экрана. Щёлкните, чтобы остановить или изменить.
site-controls-live-xr = VR-гарнитура используется. Щёлкните, чтобы открыть настройки сайта.
site-controls-live-serial = Последовательное устройство используется. Щёлкните, чтобы открыть настройки сайта.
site-controls-location-asking = Местоположение: этот сайт запрашивает разрешение. Запрос открыт.
site-controls-location-waiting = Местоположение: этот сайт запрашивает разрешение. Щёлкните, чтобы ответить.
site-controls-location-live = Местоположение используется. Щёлкните, чтобы заблокировать местоположение на этом сайте и обновить страницу.
site-controls-location-blocked = Местоположение заблокировано. Эта страница пыталась использовать ваше местоположение. Щёлкните, чтобы разрешить местоположение на этом сайте и обновить страницу.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: этот сайт запрашивает разрешение. Запрос открыт.
site-controls-ask-waiting = { $name }: этот сайт запрашивает разрешение. Щёлкните, чтобы ответить.
site-controls-ask-blocked = { $name }: заблокировано на этом сайте. Эта страница пыталась получить это разрешение. Щёлкните, чтобы открыть настройки сайта.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Настройки сайта
# Under the site's name at the top of the menu.
site-menu-status = Настройки сайта
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Вкладка обновится
# A button on a row that puts the row's button beside the address.
site-menu-pin = Закрепить у адресной строки
site-menu-unpin = Открепить от адресной строки
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Приватное окно не может изменить эту настройку.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Сейчас используется
site-menu-sharing-screen = Идёт показ экрана
site-menu-sharing-window = Идёт показ окна
site-menu-sharing-tab = Идёт показ вкладки
site-menu-stop = Остановить
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Остановить показ
site-menu-mute = Отключить
site-menu-unmute = Включить
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Отключить камеру
site-menu-unmute-camera = Включить камеру
site-menu-mute-microphone = Отключить микрофон
site-menu-unmute-microphone = Включить микрофон

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Изменить цвета, тему и шрифт этого сайта
site-menu-colorshift-off-private = Отключён в приватных окнах, потому что Colorshift сохраняет ваши изменения.
site-menu-address-heading = Адрес
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Без параметров отслеживания
site-menu-clean-address-untracked = Параметров отслеживания, известных { -brand-short-name }, нет
site-menu-markup-heading = Markup
site-menu-markup-create = Создать Markup
site-menu-markup-exit = Выйти из Markup
site-menu-markup-sub = Выделения, задачи и комментарии на этой странице
site-menu-markup-off = На этой странице Markup недоступен

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Элементы
site-menu-remove-label = Убирать с этого сайта…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Убрать элемент…
site-menu-remove-sub = При каждом посещении
site-menu-remove-off-private = Отключено в приватных окнах, потому что при удалении элемента сохраняется правило.
site-menu-snip-label = Snip…
site-menu-snip-sub = До обновления страницы

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Правила для убранных элементов на этом сайте
site-rules-label-scope = Правила для убранных элементов на { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Показать все ({ $count }) в настройках
site-rules-manage = Управлять в настройках
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Сейчас ничего не убирает на этой странице
        [one] Убирает { $count } элемент на этой странице
        [few] Убирает { $count } элемента на этой странице
        [many] Убирает { $count } элементов на этой странице
       *[other] Убирает { $count } элементов на этой странице
    }
site-rule-stops-download = Останавливает загрузку на этом сайте
site-rule-turned-off-on = Отключено на { $host }
site-rule-set-for-site = Задано для всего сайта
site-rule-set-for-scope = Задано для { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Удалить это правило
site-rule-delete-named = Удалить это правило: { $rule }
site-rule-delete-or-turn-on = Удалить это правило или снова включить
site-rule-delete-or-turn-on-named = Удалить это правило или снова включить: { $rule }
site-rule-delete-or-turn-off = Удалить или отключить это правило
site-rule-delete-or-turn-off-named = Удалить или отключить это правило: { $rule }
site-rule-delete-for-site = Удалить правило для всего сайта
site-rule-delete-for-scope = Удалить правило для { $scope }
site-rule-turn-on-for = Снова включить правило для { $host }
site-rule-turn-off-on = Отключить правило на { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Видео и звук
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Видео и звук на этом сайте
site-menu-media-label-scope = Видео и звук на { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript на этом сайте
site-menu-javascript-label-scope = JavaScript на { $scope }
site-menu-javascript-on = JavaScript включён
site-menu-javascript-off = JavaScript отключён
site-menu-javascript-note = При отключении JavaScript некоторые сайты перестают работать.
site-menu-javascript-private = Приватное окно не может изменить эту настройку.
site-menu-links-heading = Ссылки
site-menu-keep-links = Оставлять ссылки в этой вкладке
site-menu-keep-links-note = Ссылки между страницами { $scope } не могут открывать новую вкладку или окно.
site-menu-compatibility-heading = Совместимость
site-menu-identify-as-chrome = Представляться как Chrome
site-menu-identify-as-chrome-note = Сообщает этому сайту, что вы используете Chrome. Некоторые сайты блокируют другие браузеры или неправильно в них работают.
# The section's heading and the slider's name.
site-menu-zoom = Масштаб
site-menu-zoom-reset = Сбросить
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Разрешения
site-menu-permissions-scope = Эти разрешения действуют только для { $host }.
site-menu-storage-grants-heading = Встроенные сайты, которые могут сохранять ваш вход на этом сайте
# The permission to open one kind of link in another app.
site-permission-open-links = Открывать ссылки { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Сбросить: { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Используется
site-permission-allowed-visit = Разрешено на это посещение
# Under the pop-ups permission.
site-permission-popups-blocked = Заблокировано на этой странице: { $count }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Удалить куки и данные сайта
site-menu-clear-data-title = Удалить куки и данные сайта { $site }?
site-menu-clear-data-body = Вы выйдете из аккаунта на этом сайте, а вкладка обновится.
site-menu-clear-data-cancel = Отмена
site-menu-clear-data-go = Удалить и обновить

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Только этот адрес
site-scope-wide-sub = Весь сайт

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Всё, что не задано для { $name }, берётся от всего сайта.
site-scope-follows-host = Всё, что не задано для порта { $port }, берётся от { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Настройки для { $name } действуют на все адреса внутри { $name }. Всё, что не задано для { $name }, берётся от всего сайта.
site-scope-covers-port = Настройки для { $name } действуют только на порт { $port }. Всё, что не задано для порта { $port }, берётся от { $host }.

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
        [1] У { $host } своя настройка: { $list }.
        [one] У { $host } свои настройки: { $list }.
        [few] У { $host } свои настройки: { $list }.
        [many] У { $host } свои настройки: { $list }.
       *[other] У { $host } свои настройки: { $list }.
    }
site-scope-kind-style = стиль
site-scope-kind-fingerprinting = цифровые отпечатки
site-scope-kind-protections = защита
site-scope-kind-javascript = JavaScript
site-scope-kind-links = ссылки
site-scope-kind-identify-as-chrome = «Представляться как Chrome»
site-scope-kind-media = видео и звук

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Разрешить
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Разрешить на сеанс
site-permission-block = Блокировать
site-permission-ask = Спрашивать
# The permission that lets a site offer to install an extension.
site-permission-install = Устанавливать расширения

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Может устанавливать расширения
site-permission-install-blocked = Не может устанавливать расширения
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: разрешено
        [session] { $label }: разрешено на сеанс
        [ask] { $label }: всегда спрашивать
       *[blocked] { $label }: заблокировано
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } на { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (по умолчанию)

## Whether a site may play video and audio by itself

site-media-allow = Всегда разрешать
site-media-ask = Сначала спрашивать
site-media-block = Всегда запрещать

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift для этого сайта…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Позволяет изменить внешний вид сайта. Изменения синхронизируются со всеми вашими устройствами.
site-style-close = Закрыть
site-style-reset = Сбросить
site-style-cancel = Отмена
site-style-save = Сохранить
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = У этого сайта есть Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Цвет
site-style-wheel-line = Перетащите большую точку, чтобы придать странице оттенок. Чем дальше точка от центра, тем сильнее оттенок.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Светлые цвета
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Тёмные цвета
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Красный, сила { $strength } процентов
        [orange] Оранжевый, сила { $strength } процентов
        [yellow] Жёлтый, сила { $strength } процентов
        [green] Зелёный, сила { $strength } процентов
        [teal] Бирюзовый, сила { $strength } процентов
        [blue] Синий, сила { $strength } процентов
        [purple] Фиолетовый, сила { $strength } процентов
       *[pink] Розовый, сила { $strength } процентов
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Красный
        [orange] Оранжевый
        [yellow] Жёлтый
        [green] Зелёный
        [teal] Бирюзовый
        [blue] Синий
        [purple] Фиолетовый
       *[pink] Розовый
    }
site-style-tint-none = Без оттенка
site-style-contrast = Контрастность
site-style-brightness = Яркость
site-style-saturation = Насыщенность
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Без изменений
site-style-adjustment-more = Больше на { $percent } %
site-style-adjustment-less = Меньше на { $percent } %

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Тема
site-style-theme-auto = Автоматически
site-style-theme-light = Светлая
site-style-theme-dark = Тёмная
site-style-font = Шрифт
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Шрифт: { $font }
# The page's own font.
site-style-font-original = Исходный
site-style-font-system = Системный
site-style-font-serif = С засечками
site-style-font-mono = Моноширинный
# A font that is easy to read.
site-style-font-readable = Удобочитаемый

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
        [red] Красный оттенок
        [orange] Оранжевый оттенок
        [yellow] Жёлтый оттенок
        [green] Зелёный оттенок
        [teal] Бирюзовый оттенок
        [blue] Синий оттенок
        [purple] Фиолетовый оттенок
       *[pink] Розовый оттенок
    }
site-style-summary-contrast-first = Контрастность { $value }
site-style-summary-contrast = контрастность { $value }
site-style-summary-brightness-first = Яркость { $value }
site-style-summary-brightness = яркость { $value }
site-style-summary-saturation-first = Насыщенность { $value }
site-style-summary-saturation = насыщенность { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Светлая тема
       *[dark] Тёмная тема
    }
site-style-summary-theme =
    { $theme ->
        [light] светлая тема
       *[dark] тёмная тема
    }
site-style-summary-font-first =
    { $font ->
        [system] Системный шрифт
        [serif] Шрифт с засечками
        [mono] Моноширинный шрифт
       *[readable] Удобочитаемый шрифт
    }
site-style-summary-font =
    { $font ->
        [system] системный шрифт
        [serif] шрифт с засечками
        [mono] моноширинный шрифт
       *[readable] удобочитаемый шрифт
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Щёлкните то, что хотите убрать
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Выбрать
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Убрать: { $element }
site-picker-snip-title = Щёлкните то, что хотите убрать через Snip
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Убрать
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Snip: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Изображение
site-picker-element-link = Ссылка
site-picker-element-frame = Фрейм
site-picker-element-video = Видео
site-picker-element-audio = Аудио
site-picker-element-sidebar = Боковая панель
site-picker-element-navigation = Навигация
site-picker-element-header = Шапка
site-picker-element-footer = Подвал
site-picker-element-section = Раздел
site-picker-element-button = Кнопка
site-picker-element-dialog = Диалог
# Any other element.
site-picker-element-box = Блок

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Убирать с этого сайта
# The card's title, and the button that saves the rule.
site-picker-remove-from = Убирать с { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Убирать с
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Сколько убирать
site-picker-count =
    { $count ->
        [one] Убирает { $count } элемент на этой странице
        [few] Убирает { $count } элемента на этой странице
        [many] Убирает { $count } элементов на этой странице
       *[other] Убирает { $count } элементов на этой странице
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Останавливать и загрузку
site-picker-download-sub-image = Изображение вообще не будет загружаться на этом сайте.
site-picker-download-sub-frame = Фрейм вообще не будет загружаться на этом сайте.
site-picker-download-sub-video = Видео вообще не будет загружаться на этом сайте.
site-picker-download-sub-audio = Аудио вообще не будет загружаться на этом сайте.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Сохраняется в «Моих фильтрах». Синхронизируется с вашими устройствами.
site-picker-cancel = Отмена
site-picker-remove = Убрать

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Убрано с { $site }
site-picker-snipped = Убрано. После обновления страницы элемент вернётся.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = «Убирать с этого сайта» здесь отключено.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Забыть о { $site }?
# The list of parts follows.
site-forget-body = Во всех Workspace будет удалено:
# The button that forgets the site.
site-forget-ok = Забыть о { $site }
site-forget-cancel = Отмена
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = На всех устройствах
# The heading over the parts kept on this device alone.
site-forget-on-this-device = На этом устройстве
site-forget-foot = { -brand-short-name } удалит синхронизируемые части и с других ваших устройств. Отменить это действие нельзя: сайт { $site } будет забыт.
site-forget-foot-unsynced = { -brand-short-name } удалит синхронизируемые части и с других ваших устройств. Отменить это действие нельзя: сайт { $site } будет забыт. Часть истории { $site } может остаться на других ваших устройствах.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Настройки для этого сайта
site-forget-part-exceptions = Исключения для цифровых отпечатков
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Правила для убранных элементов
site-forget-part-favorites = Избранное и пины
site-forget-part-archive = Архивные вкладки
site-forget-part-history = Журнал
site-forget-part-downloads = Загрузки
site-forget-part-data = Куки и данные сайта
site-forget-part-caches = Кеши
site-forget-part-permissions = Разрешения
site-forget-part-cert-exceptions = Исключения для сертификатов
# The settings saved for single addresses of the site.
site-forget-part-hosts = Настройки для адресов на { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } посещение
        [few] { $count } посещения
        [many] { $count } посещений
       *[other] { $count } посещений
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } адрес
        [few] { $count } адреса
        [many] { $count } адресов
       *[other] { $count } адресов
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Только куки
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Подсчёт…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Одна часть данных { $site } не забыта
        [2] Две части данных { $site } не забыты
        [3] Три части данных { $site } не забыты
        [4] Четыре части данных { $site } не забыты
        [5] Пять частей данных { $site } не забыто
        [6] Шесть частей данных { $site } не забыто
        [7] Семь частей данных { $site } не забыто
        [8] Восемь частей данных { $site } не забыто
        [9] Девять частей данных { $site } не забыто
        [10] Десять частей данных { $site } не забыто
        [one] { $count } часть данных { $site } не забыта
        [few] { $count } части данных { $site } не забыты
        [many] { $count } частей данных { $site } не забыто
       *[other] { $count } частей данных { $site } не забыто
    }
site-forget-failed-reason = { -brand-short-name } не смог записать данные на диск.
site-forget-try-again = Попробовать снова

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Графика
site-fp-canvas-noise-label = Шум в Canvas
site-fp-canvas-noise-note = Добавляет слабый шум в изображения, которые сайты считывают из canvas. В редакторах изображений возможны едва заметные сдвиги цвета.
site-fp-webgl-bucket-label = Обобщение производителя WebGL
site-fp-webgl-bucket-note = Сообщает о вашей видеокарте как о распространённом семействе. Некоторые игры могут выбрать более низкое качество.
site-fp-webgpu-flag-label = Скрытие признака программного WebGPU
site-fp-webgpu-flag-note = Скрывает, работает ли WebGPU программно. Сайты могут пробовать графику, с которой ваше устройство не справляется быстро.
site-fp-webgpu-timestamps-label = Скрытие запросов меток времени WebGPU
site-fp-webgpu-timestamps-note = Скрывает точное время работы графического процессора. Средства профилирования GPU теряют точные замеры.
site-fp-canvas-3p-label = Блокировка чтения canvas сторонними сайтами
site-fp-canvas-3p-note = Встроенные фреймы не могут читать изображения canvas. Встроенные карты, капчи и редакторы могут не работать.
site-fp-webgl-fixed-label = Фиксированные строки WebGL
site-fp-webgl-fixed-note = Каждый { -brand-short-name } сообщает одни и те же строки о графике. 3D-сайты могут выбрать неподходящие шейдеры или отказаться работать.
site-fp-gl-limits-label = Ограниченные пределы WebGL и WebGPU
site-fp-gl-limits-note = Сообщает распространённые пределы графики. Требовательные 3D-сайты могут снизить детализацию или не работать.
site-fp-gl-noise-label = Шум при чтении из WebGL
site-fp-gl-noise-note = Добавляет шум в пиксели, считываемые из WebGL. Снимки экрана из 3D-инструментов могут выглядеть зернистыми.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Шрифты и текст
site-fp-lang-fonts-label = Только шрифты языковых пакетов
site-fp-lang-fonts-note = Сайты видят только шрифты, которые поставляются с языками вашей системы. Шрифты, установленные вами, не видны.
site-fp-math-label = Стандартные результаты Math
site-fp-math-note = Математические функции дают одинаковые результаты на всех устройствах. В научных инструментах возможны расхождения в последнем знаке.
site-fp-emoji-label = Встроенный шрифт эмодзи
site-fp-emoji-note = Для эмодзи используется собственный шрифт { -brand-short-name }, одинаковый на всех устройствах. Эмодзи выглядят не так, как в вашей системе, а самые новые могут отображаться в стиле системы.
site-fp-generics-label = Ограниченные обобщённые шрифты
site-fp-generics-note = Serif, sans-serif и monospace соответствуют фиксированным шрифтам. Страницы могут выглядеть проще, чем задумано.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Внешний вид
site-fp-accent-label = Скрытие акцентного цвета системы
site-fp-accent-note = Сайты получают стандартный акцентный цвет. Элементы форм не будут совпадать с цветом вашей системы.
site-fp-a11y-hidden-label = Скрытие уменьшенной прозрачности и инверсии цветов
site-fp-a11y-hidden-note = Сайты не могут определить, что эти настройки системы включены, и поэтому не подстраиваются под них.
site-fp-srgb-label = sRGB и стандартный диапазон
site-fp-srgb-note = Сообщает о стандартном дисплее. Изображения HDR и с широким цветовым охватом отображаются в стандартных цветах.
site-fp-sys-colours-label = Подменённые системные цвета
site-fp-sys-colours-note = Сайты получают стандартные системные цвета. Некоторые элементы управления могут выбиваться из темы.
site-fp-motion-label = Скрытие уменьшенного движения и повышенного контраста
site-fp-motion-note = Сайты не видят, что вы просили уменьшить движение или повысить контраст. Если вам нужны уменьшенное движение или повышенный контраст, оставьте эту настройку отключённой, потому что сайты не будут учитывать ни то, ни другое.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Экран и окно
site-fp-size-label = Обобщение размера экрана
site-fp-size-note = Сообщает о вашем экране как об экране распространённого размера, не меньше настоящего. Всплывающие окна могут открываться немного не на своём месте.
site-fp-avail-label = Доступная область экрана
site-fp-avail-note = Сообщает, что доступная область экрана равна всему экрану. Всплывающие окна могут открываться немного не на своём месте.
site-fp-outer-label = Внешний размер окна
site-fp-outer-note = Сообщает размер окна как страницу плюс стандартную панель инструментов. Всплывающие окна, размер которых задан по окну, могут немного не совпадать.
site-fp-pos-label = Положение окна 0,0
site-fp-pos-note = Сайты видят окно в левом верхнем углу. Всплывающие окна, которые размещаются рядом с окном, могут оказаться в другом месте.
site-fp-depth-label = Глубина цвета
site-fp-depth-note = Сообщает глубину цвета, которую сообщает большинство экранов в вашей системе. Известных проблем нет.
site-fp-size-tight-label = Более грубое обобщение размера экрана
site-fp-size-tight-note = Сообщает о вашем экране как об экране одного из немногих очень распространённых размеров, не меньше настоящего. Всплывающие окна могут открываться ещё дальше от своего места.
site-fp-letterbox-label = Леттербоксинг
site-fp-letterbox-note = Добавляет поля, чтобы страница имела распространённый размер. Вокруг страниц будут видны полосы.
site-fp-dpr-label = Фиксированное соотношение пикселей устройства
site-fp-dpr-note = Сообщает масштаб дисплея 2 при обычном масштабе страницы. Текст и изображения могут выглядеть слегка размытыми.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Звук, видео и медиа
site-fp-audio-noise-label = Шум в звуке
site-fp-audio-noise-note = Вносит неслышимое изменение в звук, который сайты анализируют или обрабатывают в фоне. Аудиоинструменты могут показывать чуть заниженные уровни.
site-fp-voices-label = Только голоса системы по умолчанию
site-fp-voices-note = Для чтения вслух используются собственные голоса системы для вашего языка. Добавленные вами голоса и голоса для других языков не предлагаются.
site-fp-vstats-label = Статистика кадров видео
site-fp-vstats-note = Скрывает число пропущенных кадров. Стриминговые сайты могут хуже подбирать качество.
site-fp-merr-label = Текст ошибок медиа
site-fp-merr-note = Ошибки медиа выдают общие сообщения. Проигрыватели могут показывать менее понятные ошибки.
site-fp-captions-label = Загрузка субтитров
site-fp-captions-note = Файлы субтитров загружаются как остальное содержимое страницы. В некоторых проигрывателях субтитры могут не появиться.
site-fp-devices-label = Постоянный список устройств до разрешения
site-fp-devices-note = Сайты видят одну камеру и один микрофон, пока вы не разрешите этот вид устройств. Полный список устройств одного вида появляется в окнах выбора только после вашего разрешения.
site-fp-hwdec-label = Нормализованные аппаратное декодирование и DRM
site-fp-hwdec-note = Сообщает о стандартном декодировании видео и скрывает аппаратный DRM. Стриминговые сервисы могут выбрать более низкое качество или разрешение.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Язык и регион
site-fp-all-languages-label = Сообщать сайтам все ваши языки
site-fp-all-languages-note = Позволяет сайтам предлагать другие ваши языки, но облегчает слежку за вами. Пока настройка отключена, сайты видят только ваш первый язык.
site-fp-tz-label = Подмена часового пояса
site-fp-tz-note = Сообщает ваш часовой пояс как UTC. Календари и сайты бронирования могут показывать неверное время.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Оборудование и устройства
site-fp-real-cores-label = Сообщать настоящее число ядер процессора
site-fp-real-cores-note = Тяжёлые веб-приложения могут работать быстрее, но следить за вами становится проще. Пока настройка отключена, каждый сайт видит своё число — от половины ваших ядер до всех.
site-fp-touch-label = Обобщение точек касания
site-fp-touch-note = Сообщает о поддержке касаний только «да» или «нет». Известных проблем нет.
site-fp-radius-label = Обнуление радиуса и силы касания
site-fp-radius-note = Скрывает размер пальца и силу нажатия. Приложения для рисования теряют силу нажатия при касании.
site-fp-pdf-label = Признак просмотрщика PDF
site-fp-pdf-note = Сайты всегда видят встроенный просмотрщик PDF. Известных проблем нет.
site-fp-gp-id-label = Обобщённые идентификаторы геймпадов
site-fp-gp-id-note = Стандартные геймпады сообщают обобщённое имя. Игра может не показать название вашего контроллера.
site-fp-perm-states-label = Состояния разрешений
site-fp-perm-states-note = Разрешения, которые вы блокируете для всех сайтов, читаются как ещё не запрошенные. Сайт может запросить разрешение, которое вы блокируете везде.
site-fp-gp-block-label = Блокировка геймпадов
site-fp-gp-block-note = Сайты не могут использовать геймпады. Браузерные игры не увидят ваш контроллер.
site-fp-pen-label = Нормализация нажима и наклона пера
site-fp-pen-note = Перья сообщают фиксированные нажим и наклон. Приложения для рисования теряют нажим пера.
site-fp-kb-label = Подмена раскладки клавиатуры
site-fp-kb-note = Сообщает о стандартной раскладке клавиатуры. Игры и сочетания клавиш могут показывать не те клавиши.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Время
site-fp-timers-label = Более грубые таймеры
site-fp-timers-note = Округляет таймеры грубее. Анимации, игры и тесты производительности могут идти рывками.
site-fp-fps-label = Ограничение в 60 Гц
site-fp-fps-note = Ограничивает анимацию 60 кадрами в секунду. На экранах с высокой частотой обновления картинка менее плавная.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Сеть
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (звонки в браузере)
site-fp-webrtc-on-label = Разрешить звонки
site-fp-webrtc-on-note = Звонки и видеочат работают. Сайты не видят ваш адрес в локальной сети.
site-fp-webrtc-proxy-label = Только через ваш прокси
site-fp-webrtc-proxy-note = Звонки соединяются только через ваш прокси и только когда сервис предлагает ретранслятор, доступный через прокси. Без прокси звонки не соединятся.
site-fp-webrtc-off-label = Блокировать
site-fp-webrtc-off-note = Сайты не могут использовать WebRTC. Звонки и видеочат в браузере не будут работать.
site-fp-rtc-proxy-label = WebRTC никогда не обходит прокси
site-fp-rtc-proxy-note = Звонки тоже идут через ваш прокси. За прокси звонки могут соединяться медленнее.
site-fp-partition-label = Разделение соединений через прокси
site-fp-partition-note = Каждый сайт получает собственные соединения через прокси. Страницы могут загружаться чуть медленнее.
site-fp-prefetch-label = Предзагрузка отключена
site-fp-prefetch-note = { -brand-short-name } не загружает ссылки до того, как вы их щёлкнете. Страницы могут открываться на мгновение позже.
site-fp-encrypted-dns-label = Зашифрованный DNS
site-fp-encrypted-dns-note = { -brand-short-name } ищет сайты через зашифрованный резолвер. Фильтры на роутере перестают работать, как и имя из вашей домашней или рабочей сети, пока вы не добавите это имя в «Защищённый DNS» › «Внутренние имена».

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Сигналы приватности
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Сообщает сайтам, что ваши данные нельзя продавать и передавать. В некоторых странах закон обязывает сайты выполнять это требование.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Просит сайты не следить за вами. Ничто не обязывает сайты выполнять эту просьбу, и мало кто её выполняет.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Совместимость
site-fp-moz-compat-label = Исправления совместимости от Mozilla
site-fp-moz-compat-note = Ослабляет защиту на сайтах Google и Bing по списку, который публикует Mozilla. Эти сайты могут работать лучше, но им также проще распознать ваше устройство.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Сайт читает изображения canvas и WebGL без шума.
site-fp-exception-fonts-label = Установленные шрифты
site-fp-exception-fonts-note = Сайт видит шрифты, установленные вами.
site-fp-exception-voices-label = Все голоса для речи
site-fp-exception-voices-note = Сайт может читать вслух любым голосом вашей системы.
site-fp-exception-languages-label = Все ваши языки
site-fp-exception-languages-note = Сайт видит все заданные вами языки.
site-fp-exception-gpu-timing-label = Запросы меток времени WebGPU
site-fp-exception-gpu-timing-note = Сайт может точно измерять время работы графического процессора.
site-fp-exception-audio-label = Стандартное звуковое оборудование
site-fp-exception-audio-note = Сайт видит стандартные частоту дискретизации, задержку вывода и число каналов.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Исключения для цифровых отпечатков работают только для сайтов с именем, но не для такого адреса, как этот.
