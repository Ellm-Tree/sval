# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Типові налаштування для кожного сайту
settings-sites-defaults-description = Сайт дотримується цих типових налаштувань, доки ви не зробите вибір для цього сайту.
settings-sites-defaults-javascript = Виконувати JavaScript на кожному сайті
settings-sites-defaults-javascript-description = Кнопка JavaScript біля панелі адреси вмикає або вимикає JavaScript для одного сайту.
settings-sites-defaults-media = Відео та аудіо, що запускаються самі
settings-sites-defaults-permissions = Дозволи

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } зберігає вибір цього приватного вікна для кожного сайту, доки ви не закриєте вікно.
# The accessible name of the list.
settings-sites-list-label = Ваші сайти
# The heading over the list of sites.
settings-sites-heading = Ваші сайти
settings-sites-search = Знайти сайт
settings-sites-add = Додати сайт
settings-sites-empty-title = Сайтів ще немає
settings-sites-empty-body = Сайт з'являється у списку, щойно ви зробите для нього вибір або щойно { -brand-short-name } збереже на цьому пристрої масштаб сайту, мову правопису, теку вивантаження, файли cookie чи інші дані.
settings-sites-empty-body-private = Сайт з'являється у списку, щойно ви зробите для нього вибір у цьому вікні.
settings-sites-no-match-title = Немає сайтів, що відповідають “{ $typed }”
settings-sites-no-match-body = Перевірте написання або спробуйте інше слово.
settings-sites-no-kind-title = Немає сайтів цього типу
settings-sites-no-kind-body = Виберіть інший тип сайтів для показу.
settings-sites-show-all = Показати всі сайти
settings-sites-show-more = Показати ще { $count }
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Показувати
settings-sites-filter-all = Усі сайти
settings-sites-filter-off = Увесь захист вимкнено
settings-sites-filter-fingerprinting = Захист від зчитування відбитка вимкнено
settings-sites-filter-exceptions = Винятки із захисту від зчитування відбитка
settings-sites-filter-hidden = Вилучені елементи
settings-sites-filter-js-allow = JavaScript дозволено
settings-sites-filter-js-block = JavaScript заблоковано
settings-sites-filter-permissions = З дозволами
settings-sites-filter-extensions = З перемикачами розширень
settings-sites-filter-media =
    { $choice ->
        [allow] Відео та аудіо: Завжди дозволяти
        [ask] Відео та аудіо: Спершу запитувати
       *[block] Відео та аудіо: Завжди забороняти
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Увесь захист увімкнено
settings-sites-protections-full = Увесь захист увімкнено, без виправлення від Mozilla
settings-sites-protections-fingerprinting = Захист від зчитування відбитка вимкнено
settings-sites-protections-off = Увесь захист вимкнено

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Сайт або адреса
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Додати сайт
settings-sites-add-empty = Введіть сайт або вставте адресу.
settings-sites-add-invalid = Введіть сайт, наприклад ebay.co.uk, або вставте адресу.
settings-sites-add-covers = Налаштування для { $site } діють для кожної адреси на { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Винятки із захисту від зчитування відбитка: { $list }
settings-sites-differs-insecure = Відкривається без попередження, коли сайт незахищений
settings-sites-differs-media =
    { $choice ->
        [allow] Відео та аудіо: завжди дозволяти
        [ask] Відео та аудіо: спершу запитувати
       *[block] Відео та аудіо: завжди забороняти
    }
settings-sites-differs-js-allow = JavaScript дозволено
settings-sites-differs-js-block = JavaScript заблоковано
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } вилучений елемент
        [few] { $count } вилучені елементи
        [many] { $count } вилучених елементів
       *[other] { $count } вилучених елементів
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name }: увімкнено
       *[off] { $name }: вимкнено
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } елемент знову показано
        [few] { $count } елементи знову показано
        [many] { $count } елементів знову показано
       *[other] { $count } елементів знову показано
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Налаштування лише для адрес на цьому сайті
settings-sites-remove = Вилучити
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Вилучити налаштування для { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Повертає { $site } до типових налаштувань. Файли cookie і входи залишаються.
settings-sites-remove-title-host = Вилучає налаштування для { $host }. Усе знову береться з { $site }.
settings-sites-remove-title-with-hosts = Повертає { $site } до типових налаштувань. Адреси на { $site } зберігають свої налаштування. Файли cookie і входи залишаються.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } вилучено.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Вилучити налаштування для { $site }?
settings-sites-reset-body =
    { $count ->
        [1] Налаштування для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” правило вилучених елементів для { $site }.
        [one] Налаштування для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правило вилучених елементів для { $site }.
        [few] Налаштування для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правила вилучених елементів для { $site }.
        [many] Налаштування для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правил вилучених елементів для { $site }.
       *[other] Налаштування для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правил вилучених елементів для { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [1] Налаштування і винятки із захисту від зчитування відбитка для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” правило вилучених елементів для { $site }.
        [one] Налаштування і винятки із захисту від зчитування відбитка для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правило вилучених елементів для { $site }.
        [few] Налаштування і винятки із захисту від зчитування відбитка для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правила вилучених елементів для { $site }.
        [many] Налаштування і винятки із захисту від зчитування відбитка для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правил вилучених елементів для { $site }.
       *[other] Налаштування і винятки із захисту від зчитування відбитка для { $site } повернуться до типових, а { -brand-short-name } видалить із “Моїх фільтрів” { $count } правил вилучених елементів для { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Вилучити й видалити { $count } правило
        [few] Вилучити й видалити { $count } правила
        [many] Вилучити й видалити { $count } правил
       *[other] Вилучити й видалити { $count } правил
    }
settings-sites-reset-keeps = Файли cookie, входи і дані сайту залишаються. Ви не вийдете з облікового запису.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Зупиняє завантаження
settings-sites-hidden-show = Показати знову
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Знову показати { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Відкрити в “Моїх фільтрах”

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } і ще { $count } налаштування
        [few] { $first } і ще { $count } налаштування
        [many] { $first } і ще { $count } налаштувань
       *[other] { $first } і ще { $count } налаштувань
    }
settings-sites-page-stored-zoom-first = Масштаб { $percent }%
settings-sites-page-stored-zoom-later = масштаб { $percent }%
settings-sites-page-stored-spellcheck-first = Мова правопису: { $language }
settings-sites-page-stored-spellcheck-later = мова правопису: { $language }
settings-sites-page-stored-upload-first = Теку вивантаження збережено
settings-sites-page-stored-upload-later = теку вивантаження збережено
settings-sites-page-stored-data-first = { $size } даних сайту
settings-sites-page-stored-data-later = { $size } даних сайту
settings-sites-page-stored-cookies-first = Файли cookie
settings-sites-page-stored-cookies-later = файли cookie
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Сайти
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Налаштування
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Більше
# The accessible name of that button.
settings-sites-page-more-label = Більше для цього сайту
# The menu's item.
settings-sites-page-add-address-item = Додати адресу…
settings-sites-page-private-note = Зміни для цього сайту діють, доки ви не закриєте це приватне вікно
settings-sites-page-nothing-saved = Для { $site } нічого не збережено.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Застосовується до
settings-sites-page-scope-whole = Увесь сайт
# The last choice in that menu.
settings-sites-page-scope-add-address = Додати адресу…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Адреса на { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Додати адресу
settings-sites-page-add-address-covers-host = Дозволи зберігаються лише для { $address }. Решта налаштувань діє для { $host }.
settings-sites-page-add-address-covers-site = Дозволи зберігаються лише для { $address }. Решта налаштувань діє для всього сайту.
settings-sites-page-add-address-empty = Введіть адресу на { $site }.
settings-sites-page-add-address-invalid = Введіть адресу на { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Увесь сайт
settings-sites-page-whole-note = Ці налаштування діють для кожної адреси на { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Для { $host }
settings-sites-page-host-note = Усе, що не налаштовано для { $host }, береться з налаштувань усього сайту.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Типово
settings-sites-page-protections = Захист
settings-sites-page-protections-description = Захист блокує елементи стеження і рекламу та протидіє зчитуванню цифрового відбитка.
settings-sites-page-media = Відео та аудіо
settings-sites-page-media-default =
    { $choice ->
        [allow] Типово для всіх сайтів: Завжди дозволяти
        [ask] Типово для всіх сайтів: Спершу запитувати
       *[block] Типово для всіх сайтів: Завжди забороняти
    }
settings-sites-page-exceptions = Винятки із захисту від зчитування відбитка
settings-sites-page-exceptions-description = Скрипти з цього списку можуть зчитувати відомості про ваш пристрій.
settings-sites-page-exceptions-protection-off = Захист від зчитування відбитка для цього сайту вимкнено, тож сайт може зчитувати будь-які значення.
settings-sites-page-exceptions-private = Приватні вікна не можуть зберігати винятки із захисту від зчитування відбитка.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Дозволено
settings-sites-page-javascript-blocked = Заблоковано
settings-sites-page-javascript-default-allowed = Типово для всіх сайтів: дозволено
settings-sites-page-javascript-default-blocked = Типово для всіх сайтів: заблоковано
settings-sites-page-keep-links = Залишати посилання в цій вкладці
settings-sites-page-keep-links-description = Посилання між сторінками { $site } не можуть відкривати нову вкладку чи вікно.
settings-sites-page-identify-as-chrome = Представлятися як Chrome
settings-sites-page-identify-as-chrome-description = Повідомляє цьому сайту, що ви користуєтеся Chrome. Деякі сайти блокують інші браузери або працюють у них неправильно. Зміна цього параметра перезавантажує відкриті вкладки сайту.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Розширення

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Дозволи
settings-sites-page-permissions-description = Ці дозволи діють у кожному Workspace.
settings-sites-page-permissions-none = Для { $site } не збережено жодних дозволів.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } на сторінках { $scheme }
settings-sites-page-permission-name-address = { $label } для { $address }
settings-sites-page-permission-name-scheme-address = { $label } на сторінках { $scheme } для { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Типово ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Дозволити
settings-sites-page-cookie-block = Блокувати
settings-sites-page-permission-granted-by-default = { -brand-short-name } надає цей дозвіл типово
settings-sites-page-permission-cookie-exception = Виняток із вашого налаштування cookie

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Вилучені елементи
settings-sites-page-hidden-every-port = Вилучені елементи залишаються вилученими на кожному порту { $host }.
settings-sites-page-hidden-empty-title = Ще нічого не вилучено
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Тут з'являються частини цього сайту, які ви вилучаєте командою “Вилучити з цього сайту”.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] Для { $host } також діє { $count } правило для всього сайту.
        [few] Для { $host } також діють { $count } правила для всього сайту.
        [many] Для { $host } також діють { $count } правил для всього сайту.
       *[other] Для { $host } також діють { $count } правил для всього сайту.
    }
settings-sites-page-markup = Нотатки Markup
settings-sites-page-markup-empty-title = Немає нотаток Markup
settings-sites-page-markup-empty-body = Тут з'являються нотатки, які ви створюєте на сторінках цього сайту за допомогою Markup.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } нотатка
        [few] { $count } нотатки
        [many] { $count } нотаток
       *[other] { $count } нотаток
    }
settings-sites-page-markup-open = Відкрити
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Відкрити { $page }
settings-sites-page-markup-clear = Стерти нотатки Markup
settings-sites-page-markup-clear-title = Стерти нотатки Markup на { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } нотатку разом із відповідями буде видалено з кожного пристрою.
        [few] { $count } нотатки разом із відповідями буде видалено з кожного пристрою.
        [many] { $count } нотаток разом із відповідями буде видалено з кожного пристрою.
       *[other] { $count } нотаток разом із відповідями буде видалено з кожного пристрою.
    }
settings-sites-page-markup-clear-confirm = Стерти
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Вилучити
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Вилучено
settings-sites-page-style-undo = Повернути
settings-sites-page-style-inherited-site = { $style }. Цей Colorshift збережено для всього сайту.
settings-sites-page-style-inherited-host = { $style }. Цей Colorshift збережено для { $host }.
settings-sites-page-style-empty-title = Colorshift ще немає
settings-sites-page-style-empty-body = Тут з'являються кольори, тема і шрифт, які ви вибираєте за допомогою Colorshift.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Дані сайту
settings-sites-page-data-reading = Збережені дані ще зчитуються. Workspace і розміри з'являться тут, коли зчитування завершиться.
settings-sites-page-data-reading-slow = Зчитування збережених даних триває довше, ніж зазвичай.
settings-sites-page-data-empty-title = Немає файлів cookie чи даних сайту
settings-sites-page-data-empty-body = Тут з'являється те, що цей сайт зберігає на цьому пристрої.
settings-sites-page-data-shared = Спільне сховище cookie
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Ізольовано
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace без назви
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Видалений Workspace
settings-sites-page-data-removed-description = Цей Workspace видалено
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Лише файли cookie
settings-sites-page-data-clear = Стерти
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Стерти: { $name }
settings-sites-page-data-not-cleared = Не стерто. { -brand-short-name } не зміг записати на диск.
settings-sites-page-data-clear-again = Повторити спробу
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Спробувати стерти ще раз: { $name }
settings-sites-page-data-clear-everywhere = Стерти всюди
settings-sites-page-clear-everywhere-title = Стерти { $site } всюди?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Після стирання ви вийдете з { $site } у кожному Workspace.
settings-sites-page-clear-everywhere-body = Після стирання ви вийдете з { $site } у кожному Workspace, а файли cookie і дані сайту буде видалено.
settings-sites-page-clear-everywhere-body-size = Після стирання ви вийдете з { $site } у кожному Workspace, а { $size } файлів cookie і даних сайту буде видалено.
settings-sites-page-clear-everywhere-body-places = Після стирання ви вийдете з { $site } у кожному Workspace, а файли cookie і дані сайту буде видалено звідси: { $places }.
settings-sites-page-clear-everywhere-body-size-places = Після стирання ви вийдете з { $site } у кожному Workspace, а { $size } файлів cookie і даних сайту буде видалено звідси: { $places }.
settings-sites-page-clear-everywhere-confirm = Стерти і вийти
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = спільне сховище cookie
settings-sites-page-data-place-removed = видалений Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Забути цей сайт
settings-sites-page-forget-description = Стирає все, що { -brand-short-name } зберігає для { $site }, у кожному Workspace.
settings-sites-page-forget-nothing = Немає що забувати.
settings-sites-page-forget-button = Забути…
# Announced once the site is forgotten.
settings-sites-page-forgotten = Сайт { $site } забуто
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Повторити спробу
