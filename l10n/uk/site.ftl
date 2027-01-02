# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Незахищено
site-protection-label-dangerous = Небезпечний сайт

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

site-protection-name-on = Захист увімкнено
site-protection-name-off = Захист для цього сайту вимкнено
site-protection-name-trackers =
    Захист: заблоковано { $trackers ->
        [one] { $trackers } елемент стеження
        [few] { $trackers } елементи стеження
        [many] { $trackers } елементів стеження
       *[other] { $trackers } елементів стеження
    }
site-protection-name-ads =
    Захист: заблоковано { $ads ->
        [one] { $ads } оголошення
        [few] { $ads } оголошення
        [many] { $ads } оголошень
       *[other] { $ads } оголошень
    }
site-protection-name-trackers-ads =
    Захист: заблоковано { $trackers ->
        [one] { $trackers } елемент стеження
        [few] { $trackers } елементи стеження
        [many] { $trackers } елементів стеження
       *[other] { $trackers } елементів стеження
    } і { $ads ->
        [one] { $ads } оголошення
        [few] { $ads } оголошення
        [many] { $ads } оголошень
       *[other] { $ads } оголошень
    }
site-protection-name-fingerprinters =
    Захист: зупинено { $fingerprinters ->
        [one] { $fingerprinters } спробу зчитування відбитка
        [few] { $fingerprinters } спроби зчитування відбитка
        [many] { $fingerprinters } спроб зчитування відбитка
       *[other] { $fingerprinters } спроб зчитування відбитка
    }
site-protection-name-trackers-fingerprinters =
    Захист: заблоковано { $trackers ->
        [one] { $trackers } елемент стеження
        [few] { $trackers } елементи стеження
        [many] { $trackers } елементів стеження
       *[other] { $trackers } елементів стеження
    }, зупинено { $fingerprinters ->
        [one] { $fingerprinters } спробу зчитування відбитка
        [few] { $fingerprinters } спроби зчитування відбитка
        [many] { $fingerprinters } спроб зчитування відбитка
       *[other] { $fingerprinters } спроб зчитування відбитка
    }
site-protection-name-ads-fingerprinters =
    Захист: заблоковано { $ads ->
        [one] { $ads } оголошення
        [few] { $ads } оголошення
        [many] { $ads } оголошень
       *[other] { $ads } оголошень
    }, зупинено { $fingerprinters ->
        [one] { $fingerprinters } спробу зчитування відбитка
        [few] { $fingerprinters } спроби зчитування відбитка
        [many] { $fingerprinters } спроб зчитування відбитка
       *[other] { $fingerprinters } спроб зчитування відбитка
    }
site-protection-name-trackers-ads-fingerprinters =
    Захист: заблоковано { $trackers ->
        [one] { $trackers } елемент стеження
        [few] { $trackers } елементи стеження
        [many] { $trackers } елементів стеження
       *[other] { $trackers } елементів стеження
    } і { $ads ->
        [one] { $ads } оголошення
        [few] { $ads } оголошення
        [many] { $ads } оголошень
       *[other] { $ads } оголошень
    }, зупинено { $fingerprinters ->
        [one] { $fingerprinters } спробу зчитування відбитка
        [few] { $fingerprinters } спроби зчитування відбитка
        [many] { $fingerprinters } спроб зчитування відбитка
       *[other] { $fingerprinters } спроб зчитування відбитка
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = З'єднання незахищене. { $protections }
site-protection-name-mixed = Частини цієї сторінки незахищені. { $protections }
site-protection-name-exception = Ви довіряєте сертифікату цього сайту. { -brand-short-name } не зміг перевірити сертифікат. { $protections }
site-protection-name-dangerous = Небезпечний сайт. { -brand-short-name } заблокував цей сайт.
site-protection-name-cert-error = Помилка сертифіката. { -brand-short-name } не завантажив сторінку.
site-protection-name-https-only-error = З'єднання незахищене. { -brand-short-name } не завантажив сторінку.
site-protection-name-net-error = Сторінку не завантажено.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Витік даних: { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Захист діє лише для вебсайтів.
site-protection-internal-extension-name = { $extension }, сторінка розширення. Захист діє лише для вебсайтів.
site-protection-internal-file-name = Локальний файл. Захист діє лише для вебсайтів.
site-protection-internal-sval-name = Сторінка { -brand-short-name }. Захист діє лише для вебсайтів.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Не вебсайт
site-protection-internal-extension-status = Сторінка розширення
site-protection-internal-extension-line = Від розширення
site-protection-internal-file-title = Локальний файл
site-protection-internal-file-status = На цьому пристрої
site-protection-internal-file-line = Файл на цьому пристрої
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Власна сторінка { -brand-short-name }
site-protection-internal-sval-line = Вбудовано в { -brand-short-name }
site-protection-internal-well = Блокування і керування сайтом не діють для власних сторінок { -brand-short-name }, локальних файлів та розширень. Ніщо на цій сторінці не звертається до мережі, доки ви самі цього не попросите.
site-protection-internal-well-other = Ця сторінка не має вебадреси, тому блокування і керування сайтом для неї не діють.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Захист
# The line under the site's name.
site-protection-status-on = Захист увімкнено
site-protection-status-off = Захист для цього сайту вимкнено
site-protection-status-not-loaded = Сторінку не завантажено
# The button that goes back from a list or from the connection's details.
site-protection-back = Назад
site-protection-footer-sync = Ваш вибір синхронізується з усіма вашими пристроями.
site-protection-footer-private = Вибір, зроблений у приватних вікнах, діє, доки ви їх не закриєте, і ніколи не синхронізується.
# A link to Settings' list of sites.
site-protection-manage-sites = Керувати сайтами

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = На цій сторінці
# The heading while protections are off for the site.
site-protection-rows-allowed = Дозволено на цій сторінці
site-protection-list-trackers = Заблоковано елементів стеження
site-protection-list-trackers-on = Елементи стеження, заблоковані на { $site }
site-protection-list-ads = Заблоковано реклами
site-protection-list-ads-on = Реклама, заблокована на { $site }
site-protection-list-fingerprinting = Зупинено зчитування відбитка
site-protection-list-fingerprinting-on = Зчитування відбитка, зупинене на { $site }
site-protection-list-allowed = Завантажено елементів стеження
site-protection-list-allowed-on = Елементи стеження, завантажені на { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas дав несправжні відповіді
site-protection-false-fonts = Шрифти дали несправжні відповіді
site-protection-false-canvas-fonts = Canvas і шрифти дали несправжні відповіді
site-protection-list-empty = Зараз на цій сторінці нічого немає.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Інше
# The button that copies a listed site's addresses.
site-protection-list-copy = Копіювати

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Налаштування
site-protection-switches-site = Цей сайт
site-protection-switches-note = Зміни перезавантажують вкладку
site-protection-main = Захист
site-protection-main-site = Захист для цього сайту
site-protection-main-sub = Блокує елементи стеження і рекламу та протидіє зчитуванню цифрового відбитка.
site-protection-fp = Захист від зчитування відбитка
site-protection-fp-sub = Вимкніть, щоб сайт міг зчитувати справжні значення вашого пристрою.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Увімкніть, щоб зберегти повний захист на цьому сайті.
site-protection-fp-private-fix = Приватні вікна завжди використовують виправлення від Mozilla на цьому сайті, тому повний захист тут увімкнути не можна.
site-protection-fp-private = Приватне вікно не може вимкнути захист від зчитування відбитка саме по собі. Натомість вимкніть увесь захист для цього сайту.
site-protection-compat = Виправлення від Mozilla послаблює захист на цьому сайті, тож сайтові легше розпізнати ваш пристрій.

## The connection's line in the protection panel

site-connection-line-secure = З'єднання захищене
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Ваша програма безпеки або ІТ-відділ можуть бачити цей сайт
site-connection-line-blocked-parts = { -brand-short-name } заблокував небезпечні частини цієї сторінки
site-connection-line-associated = Відкрито з іншої сторінки
site-connection-line-http = З'єднання незахищене
site-connection-line-mixed = Частини цієї сторінки незахищені
site-connection-line-exception = Виняток для сертифіката
site-connection-line-cert-error = Помилка сертифіката
site-connection-line-https-only-error = З'єднання незахищене
site-connection-line-dangerous = Небезпечний сайт
site-connection-line-net-error = Немає з'єднання
site-connection-line-local = Немає з'єднання, яке можна показати
site-connection-note-custom-root = Антивірусні програми та роботодавці часто перевіряють вебсайти в такий спосіб.
site-connection-note-blocked-parts = Ця сторінка намагалася завантажити деякі частини так, що хтось міг би їх підмінити, тому { -brand-short-name } заблокував ці частини. Якщо щось на сторінці не працює, причина, імовірно, в цьому.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Це з'єднання не приватне
site-connection-card-http-body = Усе, що ви тут вводите, як-от паролі чи номери карток, інші люди в мережі можуть прочитати або змінити.
site-connection-card-mixed-title = Частини цієї сторінки не приватні
site-connection-card-mixed-body = Деякі зображення чи медіа на цій сторінці завантажуються без шифрування, тож інші люди в мережі можуть їх бачити або змінювати.
site-connection-card-exception-title = Ви вирішили довіряти цьому сертифікату
site-connection-card-exception-body = { -brand-short-name } не зміг перевірити, хто керує цим сайтом.
site-connection-card-cert-error-title = { -brand-short-name } не завантажив цю сторінку
site-connection-card-cert-error-body = { -brand-short-name } не зміг перевірити сертифікат цього сайту. Можливо, хтось видає себе за цей сайт.
site-connection-card-https-only-error-title = { -brand-short-name } не завантажив цю сторінку
site-connection-card-https-only-error-body = Цей сайт не пропонує захищеного з'єднання, а HTTPS-режим увімкнено.
site-connection-card-dangerous-title = { -brand-short-name } заблокував цей сайт
site-connection-card-dangerous-body = За повідомленнями, цей сайт викрадає інформацію або встановлює шкідливі програми.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = З'єднання захищене
site-connection-view-secure-sub = Це { $site }, і те, що ви надсилаєте, зашифровано.
site-connection-view-mixed-title = Частини цієї сторінки незахищені
site-connection-view-mixed-sub = Сторінку зашифровано, але деякі її зображення чи медіа – ні.
site-connection-view-exception-title = Ви довіряєте цьому сертифікату
site-connection-view-exception-sub = { -brand-short-name } не зміг перевірити сертифікат. Ви додали виняток для цього сайту.
site-connection-view-http-title = З'єднання незахищене
site-connection-view-http-sub = { $site } не використовує HTTPS. Усе, що ви надсилаєте, можна прочитати в мережі.
site-connection-view-cert-error-title = Помилка сертифіката
site-connection-view-cert-error-sub = { -brand-short-name } не зміг перевірити сертифікат цього сайту, тому не завантажив сторінку.
site-connection-view-https-only-error-title = З'єднання незахищене
site-connection-view-https-only-error-sub = { $site } не має захищеної версії, тому { -brand-short-name } не відкрив цей сайт.
site-connection-view-dangerous-title = Небезпечний сайт
site-connection-view-dangerous-sub = Про цей сайт повідомляють як про шкідливий, тому { -brand-short-name } його не завантажив.
# Opens the page's details in a window of their own.
site-connection-more = Докладніше
# Under "More information": the name of the window that opens.
site-connection-more-sub = Інформація про сторінку

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Підтверджено як
site-cert-not-verified = Не підтверджено
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (підтверджено в ЄС)
site-cert-issued-by = Видавець
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (самопідписаний)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (встановлено на цьому пристрої)
# The dates the certificate is good for.
site-cert-valid = Термін дії
site-cert-encryption = Шифрування
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Немає
site-cert-remove-exception = Вилучити виняток для сертифіката
site-cert-remove-exception-hint = { -brand-short-name } знову попереджатиме вас і припинить завантажувати цей сайт.

## HTTPS-Only Mode in the connection's details

site-https-only-label = HTTPS-режим на цьому сайті
site-https-only-note = Вимкнено, бо ви зробили виняток. Увімкніть, щоб спершу пробувати HTTPS. Вкладка перезавантажиться.
site-https-only-note-private = Вимкнено, бо ви зробили виняток для цього сайту. Приватне вікно не може вилучити виняток.
site-https-only-note-saved = Вимкнено для цього сайту на кожному пристрої. Увімкніть, щоб знову бачити попередження. Вкладка перезавантажиться.
site-https-only-open = Відкрити сайт
site-https-only-always-devices = Завжди відкривати на всіх ваших пристроях
site-https-only-always = Завжди відкривати цей сайт без попередження

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = На цьому сайті стався витік даних
site-breach-meta-accounts = { $month } · облікових записів: { $accounts }
site-breach-body = Якщо ви маєте тут обліковий запис, змініть його пароль.
site-breach-body-exposed = Розкрито такі дані: { $classes }. Якщо ви маєте тут обліковий запис, змініть його пароль.
site-breach-source = Дані від { $source }
site-breach-dismiss = Закрити

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Налаштування сайту
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Налаштування сайту. Цей сайт має Colorshift.
site-controls-remove-name = Вилучити з цього сайту
site-controls-remove-count =
    { $count ->
        [one] Вилучити з цього сайту ({ $count } правило вилучає тут елементи)
        [few] Вилучити з цього сайту ({ $count } правила вилучають тут елементи)
        [many] Вилучити з цього сайту ({ $count } правил вилучають тут елементи)
       *[other] Вилучити з цього сайту ({ $count } правил вилучають тут елементи)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Вилучити з цього сайту: увімкнено. Клацніть, щоб вийти.
site-controls-remove-off-private = Вилучити з цього сайту (вимкнено в приватних вікнах)
site-controls-remove-off-no-site = Вилучити з цього сайту (лише на вебсайтах)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (прибрано до перезавантаження: { $count })
site-controls-snip-on = Snip: увімкнено. Клацніть, щоб вийти.
site-controls-snip-off-no-site = Snip (лише на вебсайтах)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (не на цій сторінці)
site-controls-markup-on = Markup: увімкнено. Клацніть, щоб вийти.
site-controls-colorshift-name = Colorshift для цього сайту
site-controls-colorshift-off-private = Colorshift для цього сайту (вимкнено в приватних вікнах)
site-controls-colorshift-off-no-site = Colorshift для цього сайту (лише на вебсайтах)
site-controls-clean-address-name = Копіювати чисту адресу

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Відео та аудіо
site-controls-media-sharing-screen = Відео та аудіо: відтворюється. Зупинити відео та аудіо не можна, поки ця сторінка показує ваш екран.
site-controls-media-using-device = Відео та аудіо: відтворюється. Зупинити відео та аудіо не можна, поки ця сторінка використовує вашу камеру або мікрофон.
site-controls-media-allowed-visit = Відео та аудіо: дозволено на цей візит. Клацніть, щоб зупинити.
site-controls-media-allowed-always = Відео та аудіо: завжди дозволено на цьому сайті. Клацніть, щоб зупинити.
site-controls-media-allowed = Відео та аудіо: дозволено. Клацніть, щоб зупинити.
site-controls-media-asked =
    { $what ->
        [video] Відео та аудіо: ця сторінка намагалася відтворити відео. Клацніть, щоб дозволити на цей візит.
        [audio] Відео та аудіо: ця сторінка намагалася відтворити аудіо. Клацніть, щоб дозволити на цей візит.
       *[media] Відео та аудіо: ця сторінка намагалася відтворити медіа. Клацніть, щоб дозволити на цей візит.
    }
site-controls-media-stopped-visit = Відео та аудіо: зупинено на цей візит. Клацніть, щоб дозволити на цей візит.
site-controls-media-blocked-always = Відео та аудіо: ніколи не дозволено на цьому сайті. Клацніть, щоб дозволити на цей візит.
site-controls-media-blocked = Відео та аудіо: заблоковано. Клацніть, щоб дозволити на цей візит.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } хоче відтворити відео.
        [audio] { $host } хоче відтворити аудіо.
       *[media] { $host } хоче відтворити медіа.
    }
site-media-ask-allow-visit = Дозволити на цей візит
site-media-ask-allow-visit-accesskey = Д
site-media-ask-block-visit = Не дозволяти на цей візит
site-media-ask-block-visit-accesskey = Н
site-media-ask-allow-always = Завжди дозволяти
site-media-ask-allow-always-accesskey = З

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Камера
site-kind-microphone = Мікрофон
site-kind-screen = Екран
site-kind-geo = Розташування
site-kind-xr = VR-гарнітура
site-kind-serial = Послідовний пристрій
site-kind-desktop-notification = Сповіщення
site-kind-persistent-storage = Сховище
site-kind-storage-access = Файли cookie
# Stands for a kind that has no name of its own.
site-kind-other = Дозвіл

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Камера: використовується. Клацніть, щоб вимкнути.
site-controls-live-camera-muted = Камера: вимкнено. Клацніть, щоб увімкнути.
site-controls-live-microphone = Мікрофон: використовується. Клацніть, щоб вимкнути.
site-controls-live-microphone-muted = Мікрофон: вимкнено. Клацніть, щоб увімкнути.
site-controls-live-screen = Ви показуєте свій екран. Клацніть, щоб зупинити або змінити.
site-controls-live-xr = VR-гарнітура: використовується. Клацніть, щоб відкрити налаштування сайту.
site-controls-live-serial = Послідовний пристрій: використовується. Клацніть, щоб відкрити налаштування сайту.
site-controls-location-asking = Розташування: цей сайт запитує. Запит відкрито.
site-controls-location-waiting = Розташування: цей сайт запитує. Клацніть, щоб відповісти.
site-controls-location-live = Розташування: використовується. Клацніть, щоб заблокувати розташування на цьому сайті й перезавантажити сторінку.
site-controls-location-blocked = Розташування: заблоковано. Ця сторінка намагалася використати ваше розташування. Клацніть, щоб дозволити розташування на цьому сайті й перезавантажити сторінку.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: цей сайт запитує. Запит відкрито.
site-controls-ask-waiting = { $name }: цей сайт запитує. Клацніть, щоб відповісти.
site-controls-ask-blocked = { $name }: заблоковано на цьому сайті. Ця сторінка намагалася скористатися цим дозволом. Клацніть, щоб відкрити налаштування сайту.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Налаштування сайту
# Under the site's name at the top of the menu.
site-menu-status = Налаштування сайту
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Перезавантажує вкладку
# A button on a row that puts the row's button beside the address.
site-menu-pin = Закріпити на панелі адреси
site-menu-unpin = Відкріпити від панелі адреси
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Приватне вікно не може змінити цей параметр.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Зараз використовується
site-menu-sharing-screen = Показ екрана
site-menu-sharing-window = Показ вікна
site-menu-sharing-tab = Показ вкладки
site-menu-stop = Зупинити
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Зупинити показ
site-menu-mute = Вимкнути
site-menu-unmute = Увімкнути
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Вимкнути камеру
site-menu-unmute-camera = Увімкнути камеру
site-menu-mute-microphone = Вимкнути мікрофон
site-menu-unmute-microphone = Увімкнути мікрофон

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Змінити кольори, тему і шрифт цього сайту
site-menu-colorshift-off-private = Вимкнено в приватних вікнах, бо Colorshift зберігає ваші зміни.
site-menu-address-heading = Адреса
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Без параметрів стеження
site-menu-clean-address-untracked = Немає параметрів стеження, відомих { -brand-short-name }
site-menu-markup-heading = Markup
site-menu-markup-create = Почати Markup
site-menu-markup-exit = Завершити Markup
site-menu-markup-sub = Виділення, завдання і коментарі на цій сторінці
site-menu-markup-off = На цій сторінці Markup недоступний

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Елементи
site-menu-remove-label = Вилучити з цього сайту…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Вилучити елемент…
site-menu-remove-sub = Під час кожного відвідування
site-menu-remove-off-private = Вимкнено в приватних вікнах, бо вилучення елемента зберігає правило.
site-menu-snip-label = Snip…
site-menu-snip-sub = До перезавантаження

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Правила вилучення для цього сайту
site-rules-label-scope = Правила вилучення для { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Переглянути всі { $count } в налаштуваннях
site-rules-manage = Керувати в налаштуваннях
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Зараз нічого не вилучає на цій сторінці
        [one] Вилучає { $count } елемент на цій сторінці
        [few] Вилучає { $count } елементи на цій сторінці
        [many] Вилучає { $count } елементів на цій сторінці
       *[other] Вилучає { $count } елементів на цій сторінці
    }
site-rule-stops-download = Зупиняє завантаження на цьому сайті
site-rule-turned-off-on = Вимкнено на { $host }
site-rule-set-for-site = Задано для всього сайту
site-rule-set-for-scope = Задано для { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Видалити це правило
site-rule-delete-named = Видалити це правило: { $rule }
site-rule-delete-or-turn-on = Видалити це правило або знову його увімкнути
site-rule-delete-or-turn-on-named = Видалити це правило або знову його увімкнути: { $rule }
site-rule-delete-or-turn-off = Видалити або вимкнути це правило
site-rule-delete-or-turn-off-named = Видалити або вимкнути це правило: { $rule }
site-rule-delete-for-site = Видалити правило для всього сайту
site-rule-delete-for-scope = Видалити правило для { $scope }
site-rule-turn-on-for = Знову увімкнути правило для { $host }
site-rule-turn-off-on = Вимкнути правило на { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Відео та аудіо
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Відео та аудіо на цьому сайті
site-menu-media-label-scope = Відео та аудіо на { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript на цьому сайті
site-menu-javascript-label-scope = JavaScript на { $scope }
site-menu-javascript-on = JavaScript увімкнено
site-menu-javascript-off = JavaScript вимкнено
site-menu-javascript-note = Без JavaScript деякі сайти не працюють.
site-menu-javascript-private = Приватне вікно не може змінити цей параметр.
site-menu-links-heading = Посилання
site-menu-keep-links = Залишати посилання в цій вкладці
site-menu-keep-links-note = Посилання між сторінками { $scope } не можуть відкривати нову вкладку чи вікно.
site-menu-compatibility-heading = Сумісність
site-menu-identify-as-chrome = Представлятися як Chrome
site-menu-identify-as-chrome-note = Повідомляє цьому сайту, що ви користуєтеся Chrome. Деякі сайти блокують інші браузери або працюють у них неправильно.
# The section's heading and the slider's name.
site-menu-zoom = Масштаб
site-menu-zoom-reset = Скинути
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Дозволи
site-menu-permissions-scope = Ці дозволи діють лише для { $host }.
site-menu-storage-grants-heading = Вбудовані сайти, які можуть зберігати ваш вхід на цьому сайті
# The permission to open one kind of link in another app.
site-permission-open-links = Відкривати посилання { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Скинути: { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Використовується
site-permission-allowed-visit = Дозволено на цей візит
# Under the pop-ups permission.
site-permission-popups-blocked = Заблоковано на цій сторінці: { $count }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Стерти файли cookie та дані сайту
site-menu-clear-data-title = Стерти файли cookie та дані сайту для { $site }?
site-menu-clear-data-body = Ви вийдете з цього сайту, а вкладка перезавантажиться.
site-menu-clear-data-cancel = Скасувати
site-menu-clear-data-go = Стерти й перезавантажити

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Лише ця адреса
site-scope-wide-sub = Увесь сайт

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Усе, що не налаштовано для { $name }, береться з налаштувань усього сайту.
site-scope-follows-host = Усе, що не налаштовано для порту { $port }, береться з налаштувань { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Налаштування для { $name } діють для кожної адреси під { $name }. Усе, що не налаштовано для { $name }, береться з налаштувань усього сайту.
site-scope-covers-port = Налаштування для { $name } діють лише для порту { $port }. Усе, що не налаштовано для порту { $port }, береться з налаштувань { $host }.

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
        [one] { $host } зберігає власне налаштування для: { $list }.
       *[other] { $host } зберігає власні налаштування для: { $list }.
    }
site-scope-kind-style = стиль
site-scope-kind-fingerprinting = зчитування відбитка
site-scope-kind-protections = захист
site-scope-kind-javascript = JavaScript
site-scope-kind-links = посилання
site-scope-kind-identify-as-chrome = “Представлятися як Chrome”
site-scope-kind-media = відео та аудіо

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Дозволити
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Дозволити на сеанс
site-permission-block = Блокувати
site-permission-ask = Запитувати
# The permission that lets a site offer to install an extension.
site-permission-install = Встановлювати розширення

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Може встановлювати розширення
site-permission-install-blocked = Не може встановлювати розширення
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: дозволено
        [session] { $label }: дозволено на сеанс
        [ask] { $label }: завжди запитувати
       *[blocked] { $label }: заблоковано
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } на { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (типово)

## Whether a site may play video and audio by itself

site-media-allow = Завжди дозволяти
site-media-ask = Спершу запитувати
site-media-block = Завжди забороняти

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift для цього сайту…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Дає змогу змінити вигляд сайту. Зміни синхронізуються з усіма вашими пристроями.
site-style-close = Закрити
site-style-reset = Скинути
site-style-cancel = Скасувати
site-style-save = Зберегти
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Цей сайт має Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Колір
site-style-wheel-line = Перетягніть велику точку, щоб надати сторінці відтінку. Що далі точка від середини, то сильніший відтінок.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Світлі кольори
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Темні кольори
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Червоний, сила { $strength } відсотків
        [orange] Помаранчевий, сила { $strength } відсотків
        [yellow] Жовтий, сила { $strength } відсотків
        [green] Зелений, сила { $strength } відсотків
        [teal] Бірюзовий, сила { $strength } відсотків
        [blue] Синій, сила { $strength } відсотків
        [purple] Фіолетовий, сила { $strength } відсотків
       *[pink] Рожевий, сила { $strength } відсотків
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Червоний
        [orange] Помаранчевий
        [yellow] Жовтий
        [green] Зелений
        [teal] Бірюзовий
        [blue] Синій
        [purple] Фіолетовий
       *[pink] Рожевий
    }
site-style-tint-none = Без відтінку
site-style-contrast = Контраст
site-style-brightness = Яскравість
site-style-saturation = Насиченість
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Без змін
site-style-adjustment-more = на { $percent } відсотків більше
site-style-adjustment-less = на { $percent } відсотків менше

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Тема
site-style-theme-auto = Автоматична
site-style-theme-light = Світла
site-style-theme-dark = Темна
site-style-font = Шрифт
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Шрифт: { $font }
# The page's own font.
site-style-font-original = Оригінальний
site-style-font-system = Системний
site-style-font-serif = Із зарубками
site-style-font-mono = Моноширинний
# A font that is easy to read.
site-style-font-readable = Зручний для читання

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
        [red] Червоний відтінок
        [orange] Помаранчевий відтінок
        [yellow] Жовтий відтінок
        [green] Зелений відтінок
        [teal] Бірюзовий відтінок
        [blue] Синій відтінок
        [purple] Фіолетовий відтінок
       *[pink] Рожевий відтінок
    }
site-style-summary-contrast-first = Контраст { $value }
site-style-summary-contrast = контраст { $value }
site-style-summary-brightness-first = Яскравість { $value }
site-style-summary-brightness = яскравість { $value }
site-style-summary-saturation-first = Насиченість { $value }
site-style-summary-saturation = насиченість { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Світла тема
       *[dark] Темна тема
    }
site-style-summary-theme =
    { $theme ->
        [light] світла тема
       *[dark] темна тема
    }
site-style-summary-font-first =
    { $font ->
        [system] Системний шрифт
        [serif] Шрифт із зарубками
        [mono] Моноширинний шрифт
       *[readable] Шрифт, зручний для читання
    }
site-style-summary-font =
    { $font ->
        [system] системний шрифт
        [serif] шрифт із зарубками
        [mono] моноширинний шрифт
       *[readable] шрифт, зручний для читання
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Клацніть те, що хочете вилучити
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Вибрати
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Вилучити: { $element }
site-picker-snip-title = Клацніть те, що хочете прибрати
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Прибрати
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Прибрати: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Зображення
site-picker-element-link = Посилання
site-picker-element-frame = Фрейм
site-picker-element-video = Відео
site-picker-element-audio = Аудіо
site-picker-element-sidebar = Бічна панель
site-picker-element-navigation = Навігація
site-picker-element-header = Верхній колонтитул
site-picker-element-footer = Нижній колонтитул
site-picker-element-section = Розділ
site-picker-element-button = Кнопка
site-picker-element-dialog = Діалог
# Any other element.
site-picker-element-box = Блок

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Вилучити з цього сайту
# The card's title, and the button that saves the rule.
site-picker-remove-from = Вилучити з { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Вилучити з
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Скільки вилучити
site-picker-count =
    { $count ->
        [one] Вилучає { $count } елемент на цій сторінці
        [few] Вилучає { $count } елементи на цій сторінці
        [many] Вилучає { $count } елементів на цій сторінці
       *[other] Вилучає { $count } елементів на цій сторінці
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Також зупинити завантаження
site-picker-download-sub-image = Зображення взагалі не завантажуватиметься на цьому сайті.
site-picker-download-sub-frame = Фрейм узагалі не завантажуватиметься на цьому сайті.
site-picker-download-sub-video = Відео взагалі не завантажуватиметься на цьому сайті.
site-picker-download-sub-audio = Аудіо взагалі не завантажуватиметься на цьому сайті.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Збережено в “Моїх фільтрах”. Синхронізується з вашими пристроями.
site-picker-cancel = Скасувати
site-picker-remove = Вилучити

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Вилучено з { $site }
site-picker-snipped = Прибрано. Після перезавантаження елемент повернеться.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = “Вилучити з цього сайту” тут вимкнено.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Забути { $site }?
# The list of parts follows.
site-forget-body = У кожному Workspace буде стерто:
# The button that forgets the site.
site-forget-ok = Забути { $site }
site-forget-cancel = Скасувати
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = На кожному пристрої
# The heading over the parts kept on this device alone.
site-forget-on-this-device = На цьому пристрої
site-forget-foot = { -brand-short-name } вилучить синхронізовані частини також із ваших інших пристроїв. Скасувати забування { $site } неможливо.
site-forget-foot-unsynced = { -brand-short-name } вилучить синхронізовані частини також із ваших інших пристроїв. Скасувати забування { $site } неможливо. Частина історії { $site } може залишитися на ваших інших пристроях.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Налаштування для цього сайту
site-forget-part-exceptions = Винятки із захисту від зчитування відбитка
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Правила вилучених елементів
site-forget-part-favorites = Обране і закріплені сайти
site-forget-part-archive = Архівовані вкладки
site-forget-part-history = Історія
site-forget-part-downloads = Завантаження
site-forget-part-data = Файли cookie та дані сайту
site-forget-part-caches = Кеш
site-forget-part-permissions = Дозволи
site-forget-part-cert-exceptions = Винятки для сертифікатів
# The settings saved for single addresses of the site.
site-forget-part-hosts = Налаштування для адрес на { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } відвідування
        [few] { $count } відвідування
        [many] { $count } відвідувань
       *[other] { $count } відвідувань
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } адреса
        [few] { $count } адреси
        [many] { $count } адрес
       *[other] { $count } адрес
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Лише файли cookie
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Підрахунок…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Одну частину { $site } не забуто
        [2] Дві частини { $site } не забуто
        [3] Три частини { $site } не забуто
        [4] Чотири частини { $site } не забуто
        [5] П'ять частин { $site } не забуто
        [6] Шість частин { $site } не забуто
        [7] Сім частин { $site } не забуто
        [8] Вісім частин { $site } не забуто
        [9] Дев'ять частин { $site } не забуто
        [10] Десять частин { $site } не забуто
        [one] { $count } частину { $site } не забуто
        [few] { $count } частини { $site } не забуто
       *[other] { $count } частин { $site } не забуто
    }
site-forget-failed-reason = { -brand-short-name } не зміг записати на диск.
site-forget-try-again = Повторити спробу

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Графіка
site-fp-canvas-noise-label = Шум у Canvas
site-fp-canvas-noise-note = Додає легкий шум до зображень, які сайти зчитують із canvas. У редакторах зображень можуть з'являтися крихітні зсуви кольору.
site-fp-webgl-bucket-label = Групування постачальників WebGL
site-fp-webgl-bucket-note = Повідомляє про вашу відеокарту як про поширене сімейство. Деякі ігри можуть вибрати нижчу якість.
site-fp-webgpu-flag-label = Прапорець резервного режиму WebGPU приховано
site-fp-webgpu-flag-note = Приховує, чи WebGPU працює програмно. Сайти можуть пробувати графіку, з якою ваш пристрій не впорається швидко.
site-fp-webgpu-timestamps-label = Запити часових позначок WebGPU приховано
site-fp-webgpu-timestamps-note = Приховує точний час роботи графічного процесора. Інструменти профілювання графічного процесора втрачають точні вимірювання.
site-fp-canvas-3p-label = Сторонні зчитування canvas заблоковано
site-fp-canvas-3p-note = Вбудовані фрейми не можуть зчитувати зображення canvas. Вбудовані карти, капчі чи редактори можуть не працювати.
site-fp-webgl-fixed-label = Фіксовані рядки WebGL
site-fp-webgl-fixed-note = Кожен { -brand-short-name } повідомляє однакові рядки графіки. 3D-сайти можуть вибрати не ті шейдери або відмовитися працювати.
site-fp-gl-limits-label = Обмежені ліміти WebGL і WebGPU
site-fp-gl-limits-note = Повідомляє поширені ліміти графіки. Вимогливі 3D-сайти можуть знизити деталізацію або не запрацювати.
site-fp-gl-noise-label = Шум у зчитуванні WebGL
site-fp-gl-noise-note = Додає шум до пікселів, зчитаних із WebGL. Знімки екрана з 3D-інструментів можуть здаватися зернистими.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Шрифти і текст
site-fp-lang-fonts-label = Лише шрифти мовних пакетів
site-fp-lang-fonts-note = Сайти бачать лише шрифти, що постачаються з мовами вашої системи. Встановлені вами шрифти не показуються.
site-fp-math-label = Стандартні результати Math
site-fp-math-note = Математичні функції дають однакові результати на кожному пристрої. Наукові інструменти можуть відрізнятися останньою цифрою.
site-fp-emoji-label = Вбудований шрифт емодзі
site-fp-emoji-note = Емодзі використовують власний шрифт { -brand-short-name }, однаковий на кожному пристрої. Емодзі мають інший вигляд, ніж у вашій системі, а найновіші можуть показуватися в стилі вашої системи.
site-fp-generics-label = Обмежені загальні шрифти
site-fp-generics-note = Serif, sans-serif і monospace відповідають фіксованим шрифтам. Сторінки можуть мати простіший вигляд, ніж задумано.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Вигляд
site-fp-accent-label = Акцентний колір ОС приховано
site-fp-accent-note = Сайти отримують стандартний акцентний колір. Елементи форм не відповідатимуть кольору вашої системи.
site-fp-a11y-hidden-label = Зменшену прозорість та інвертовані кольори приховано
site-fp-a11y-hidden-note = Сайти не можуть визначити, що ці системні параметри увімкнено, тому не підлаштовуватимуться під них.
site-fp-srgb-label = sRGB і стандартний діапазон
site-fp-srgb-note = Повідомляє про стандартний дисплей. Зображення HDR і з широким колірним охопленням показуються у стандартних кольорах.
site-fp-sys-colours-label = Підставні системні кольори
site-fp-sys-colours-note = Сайти отримують стандартні системні кольори. Деякі елементи керування можуть не пасувати до теми.
site-fp-motion-label = Зменшення руху і підвищений контраст приховано
site-fp-motion-note = Сайти не бачать, що ви просили зменшити рух або збільшити контраст. Якщо ви покладаєтеся на зменшення руху або підвищений контраст, залиште цей параметр вимкненим, бо сайти не врахують жодного з цих налаштувань.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Екран і вікно
site-fp-size-label = Розмір екрана округлено
site-fp-size-note = Повідомляє про ваш екран як про поширений розмір, не менший за справжній. Спливні вікна можуть відкриватися трохи не на місці.
site-fp-avail-label = Доступна частина екрана
site-fp-avail-note = Повідомляє про доступну частину екрана як про весь екран. Спливні вікна можуть відкриватися трохи не на місці.
site-fp-outer-label = Зовнішній розмір вікна
site-fp-outer-note = Повідомляє про вікно як про сторінку зі стандартною панеллю інструментів. Спливні вікна, розмір яких залежить від вікна, можуть бути трохи неточними.
site-fp-pos-label = Позиція вікна 0,0
site-fp-pos-note = Сайти бачать вікно у верхньому лівому куті. Спливні вікна, розташовані поруч із вікном, можуть опинитися деінде.
site-fp-depth-label = Глибина кольору
site-fp-depth-note = Повідомляє глибину кольору, яку повідомляє більшість екранів у вашій системі. Відомих проблем немає.
site-fp-size-tight-label = Грубіше округлення розміру екрана
site-fp-size-tight-note = Повідомляє про ваш екран як про один із кількох дуже поширених розмірів, не менший за справжній. Спливні вікна можуть відкриватися ще далі від свого місця.
site-fp-letterbox-label = Поля довкола сторінки
site-fp-letterbox-note = Додає поля, щоб сторінка мала поширений розмір. Довкола сторінок ви бачитимете смуги.
site-fp-dpr-label = Фіксоване співвідношення пікселів пристрою
site-fp-dpr-note = Повідомляє масштаб дисплея 2 за звичайного масштабу сторінки. Текст і зображення можуть здаватися трохи розмитими.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Аудіо, відео та медіа
site-fp-audio-noise-label = Шум в аудіо
site-fp-audio-noise-note = Вносить нечутну зміну в аудіо, яке сайти аналізують або обробляють у фоні. Аудіоінструменти можуть вимірювати рівні на дрібку нижчими.
site-fp-voices-label = Лише типові голоси ОС
site-fp-voices-note = Читання вголос використовує власні голоси вашої системи для вашої мови. Голоси, які ви додали, або голоси для інших мов не пропонуються.
site-fp-vstats-label = Статистика кадрів відео
site-fp-vstats-note = Приховує кількість пропущених кадрів. Сайти потокового відео можуть гірше добирати якість.
site-fp-merr-label = Текст помилок медіа
site-fp-merr-note = Помилки медіа дають загальні повідомлення. Програвачі можуть показувати менш корисні помилки.
site-fp-captions-label = Завантаження субтитрів
site-fp-captions-note = Файли субтитрів завантажуються як інший вміст сторінки. У деяких програвачах субтитри можуть не з'являтися.
site-fp-devices-label = Незмінний список пристроїв до надання дозволу
site-fp-devices-note = Сайти бачать одну камеру й один мікрофон, доки ви не дозволите цей тип пристроїв. Засоби вибору пристрою показують повний список типу лише після вашого дозволу.
site-fp-hwdec-label = Уніфіковане апаратне декодування і DRM
site-fp-hwdec-note = Повідомляє про стандартне декодування відео і приховує апаратний DRM. Сервіси потокового відео можуть вибрати нижчу якість або роздільність.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Мова і регіон
site-fp-all-languages-label = Повідомляти сайтам усі ваші мови
site-fp-all-languages-note = Дає сайтам змогу пропонувати ваші інші мови, але за вами стає легше стежити. Поки вимкнено, сайти бачать лише вашу першу мову.
site-fp-tz-label = Підмінений часовий пояс
site-fp-tz-note = Повідомляє ваш часовий пояс як UTC. Календарі та сайти бронювання можуть показувати неправильний час.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Обладнання і пристрої
site-fp-real-cores-label = Повідомляти справжню кількість ядер процесора
site-fp-real-cores-note = Важкі вебпрограми можуть працювати швидше, але за вами стає легше стежити. Поки вимкнено, кожен сайт бачить іншу кількість – від половини ваших ядер до всіх.
site-fp-touch-label = Точки дотику зведено до так чи ні
site-fp-touch-note = Повідомляє про підтримку дотику лише “так” або “ні”. Відомих проблем немає.
site-fp-radius-label = Радіус і силу дотику обнулено
site-fp-radius-note = Приховує розмір пальця і силу натискання. Програми для малювання втрачають силу натискання пальцем.
site-fp-pdf-label = Прапорець засобу перегляду PDF
site-fp-pdf-note = Сайти завжди бачать вбудований засіб перегляду PDF. Відомих проблем немає.
site-fp-gp-id-label = Загальні ідентифікатори геймпадів
site-fp-gp-id-note = Стандартні геймпади повідомляють загальну назву. Гра може не показати назву вашого контролера.
site-fp-perm-states-label = Стани дозволів
site-fp-perm-states-note = Дозволи, які ви блокуєте для кожного сайту, читаються як ті, про які ще не запитували. Сайт може попросити дозвіл, який ви блокуєте всюди.
site-fp-gp-block-label = Геймпади заблоковано
site-fp-gp-block-note = Сайти не можуть використовувати геймпади. Браузерні ігри не побачать вашого контролера.
site-fp-pen-label = Натиск і нахил пера уніфіковано
site-fp-pen-note = Пера повідомляють фіксовані натиск і нахил. Програми для малювання втрачають натиск пера.
site-fp-kb-label = Підмінена розкладка клавіатури
site-fp-kb-note = Повідомляє про стандартну розкладку клавіатури. Ігри та комбінації клавіш можуть показувати не ті клавіші.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Час
site-fp-timers-label = Грубіші таймери
site-fp-timers-note = Округлює таймери грубіше. Анімації, ігри і тести швидкодії можуть смикатися.
site-fp-fps-label = Обмеження 60 Гц
site-fp-fps-note = Обмежує анімацію 60 кадрами за секунду. Екрани з високою частотою оновлення показують менш плавну картинку.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Мережа
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (дзвінки у браузері)
site-fp-webrtc-on-label = Дозволити дзвінки
site-fp-webrtc-on-note = Дзвінки і відеочат працюють. Сайти не бачать вашої адреси в локальній мережі.
site-fp-webrtc-proxy-label = Лише через ваш проксі
site-fp-webrtc-proxy-note = Дзвінки з'єднуються лише через ваш проксі і лише тоді, коли сервіс пропонує ретранслятор, доступний через нього. Без проксі дзвінки не з'єднаються.
site-fp-webrtc-off-label = Блокувати
site-fp-webrtc-off-note = Сайти не можуть використовувати WebRTC. Дзвінки і відеочат у браузері не працюватимуть.
site-fp-rtc-proxy-label = WebRTC ніколи не оминає проксі
site-fp-rtc-proxy-note = Дзвінки теж ідуть через ваш проксі. За проксі дзвінки можуть з'єднуватися повільніше.
site-fp-partition-label = З'єднання через проксі розділено
site-fp-partition-note = Кожен сайт отримує власні з'єднання через проксі. Сторінки можуть завантажуватися трохи повільніше.
site-fp-prefetch-label = Попереднє завантаження вимкнено
site-fp-prefetch-note = { -brand-short-name } не завантажує посилання до того, як ви їх клацнете. Сторінки можуть відкриватися на мить пізніше.
site-fp-encrypted-dns-label = Зашифрований DNS
site-fp-encrypted-dns-note = { -brand-short-name } шукає сайти через зашифрований резолвер. Фільтри маршрутизатора перестають працювати, як і назва у вашій домашній чи робочій мережі, доки ви не додасте цю назву в Захищений DNS › Внутрішні назви.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Сигнали приватності
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Повідомляє сайтам, що не можна продавати ваші дані чи ділитися ними. У деяких країнах закон зобов'язує сайти виконувати цей запит.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Просить сайти не стежити за вами. Ніщо не зобов'язує сайти виконувати цей запит, і мало хто його виконує.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Сумісність
site-fp-moz-compat-label = Виправлення сумісності від Mozilla
site-fp-moz-compat-note = Послаблює захист на сайтах Google і Bing за списком, який публікує Mozilla. Це може поліпшити роботу цих сайтів, але їм також стає легше розпізнати ваш пристрій.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Сайт зчитує зображення canvas і WebGL без шуму.
site-fp-exception-fonts-label = Встановлені шрифти
site-fp-exception-fonts-note = Сайт бачить шрифти, які ви встановили.
site-fp-exception-voices-label = Усі голоси мовлення
site-fp-exception-voices-note = Сайт може читати вголос будь-яким голосом вашої системи.
site-fp-exception-languages-label = Усі ваші мови
site-fp-exception-languages-note = Сайт бачить кожну мову, яку ви задали.
site-fp-exception-gpu-timing-label = Запити часових позначок WebGPU
site-fp-exception-gpu-timing-note = Сайт може точно вимірювати час роботи графічного процесора.
site-fp-exception-audio-label = Стандартне аудіообладнання
site-fp-exception-audio-note = Сайт бачить стандартну частоту дискретизації, затримку виведення і кількість каналів.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Винятки із захисту від зчитування відбитка працюють лише для сайтів із назвою, а не для адреси на зразок цієї.
