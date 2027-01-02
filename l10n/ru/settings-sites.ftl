# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Настройки по умолчанию для всех сайтов
settings-sites-defaults-description = Сайт следует этим настройкам по умолчанию, пока вы не выберете что-то для этого сайта.
settings-sites-defaults-javascript = Выполнять JavaScript на всех сайтах
settings-sites-defaults-javascript-description = Кнопка JavaScript рядом с адресной строкой включает и отключает JavaScript для одного сайта.
settings-sites-defaults-media = Видео и звук, которые запускаются сами
settings-sites-defaults-permissions = Разрешения

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } хранит настройки этого приватного окна для каждого сайта, пока вы не закроете окно.
# The accessible name of the list.
settings-sites-list-label = Ваши сайты
# The heading over the list of sites.
settings-sites-heading = Ваши сайты
settings-sites-search = Найти сайт
settings-sites-add = Добавить сайт
settings-sites-empty-title = Сайтов пока нет
settings-sites-empty-body = Сайт появляется в списке, когда вы выбираете для него какую-либо настройку или когда { -brand-short-name } сохраняет на этом устройстве масштаб сайта, язык проверки орфографии, папку для отправки файлов, куки или другие данные.
settings-sites-empty-body-private = Сайт появляется в списке, когда вы выбираете для него какую-либо настройку в этом окне.
settings-sites-no-match-title = Нет сайтов, подходящих под «{ $typed }»
settings-sites-no-match-body = Проверьте написание или попробуйте другое слово.
settings-sites-no-kind-title = Сайтов такого вида нет
settings-sites-no-kind-body = Выберите другой вид сайтов для показа.
settings-sites-show-all = Показать все сайты
settings-sites-show-more = Показать ещё { $count }
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Показывать
settings-sites-filter-all = Все сайты
settings-sites-filter-off = Вся защита отключена
settings-sites-filter-fingerprinting = Защита от сборщиков цифровых отпечатков отключена
settings-sites-filter-exceptions = Исключения для цифровых отпечатков
settings-sites-filter-hidden = Убранные элементы
settings-sites-filter-js-allow = JavaScript разрешён
settings-sites-filter-js-block = JavaScript заблокирован
settings-sites-filter-permissions = С разрешениями
settings-sites-filter-extensions = С переключателями расширений
settings-sites-filter-media =
    { $choice ->
        [allow] Видео и звук: Всегда разрешать
        [ask] Видео и звук: Сначала спрашивать
       *[block] Видео и звук: Всегда запрещать
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Вся защита включена
settings-sites-protections-full = Вся защита включена, без исправления от Mozilla
settings-sites-protections-fingerprinting = Защита от сборщиков цифровых отпечатков отключена
settings-sites-protections-off = Вся защита отключена

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Сайт или адрес
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Добавление сайта
settings-sites-add-empty = Введите сайт или вставьте адрес.
settings-sites-add-invalid = Введите сайт, например ebay.co.uk, или вставьте адрес.
settings-sites-add-covers = Настройки для { $site } действуют на все адреса на { $site }.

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

settings-sites-differs-exceptions = Исключения для цифровых отпечатков: { $list }
settings-sites-differs-insecure = Открывается без предупреждения, когда сайт не защищён
settings-sites-differs-media =
    { $choice ->
        [allow] Видео и звук: всегда разрешать
        [ask] Видео и звук: сначала спрашивать
       *[block] Видео и звук: всегда запрещать
    }
settings-sites-differs-js-allow = JavaScript разрешён
settings-sites-differs-js-block = JavaScript заблокирован
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } убранный элемент
        [few] { $count } убранных элемента
        [many] { $count } убранных элементов
       *[other] { $count } убранных элементов
    }
settings-sites-differs-extension =
    { $state ->
        [on] «{ $name }» включено
       *[off] «{ $name }» отключено
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } элемент снова показан
        [few] { $count } элемента снова показаны
        [many] { $count } элементов снова показано
       *[other] { $count } элементов снова показано
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Настройки есть только для адресов на этом сайте
settings-sites-remove = Удалить
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Удалить настройки для { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Возвращает { $site } к настройкам по умолчанию. Куки и входы на сайт сохраняются.
settings-sites-remove-title-host = Удаляет настройки для { $host }. Всё снова берётся от { $site }.
settings-sites-remove-title-with-hosts = Возвращает { $site } к настройкам по умолчанию. Адреса на { $site } сохраняют свои настройки. Куки и входы на сайт сохраняются.
# The status line once a site's choices are removed.
settings-sites-removed = Сайт { $site } удалён.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Удалить настройки для { $site }?
settings-sites-reset-body =
    { $count ->
        [one] Настройки для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правило для убранных элементов на { $site }.
        [few] Настройки для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правила для убранных элементов на { $site }.
        [many] Настройки для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правил для убранных элементов на { $site }.
       *[other] Настройки для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правил для убранных элементов на { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Настройки и исключения для цифровых отпечатков для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правило для убранных элементов на { $site }.
        [few] Настройки и исключения для цифровых отпечатков для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правила для убранных элементов на { $site }.
        [many] Настройки и исключения для цифровых отпечатков для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правил для убранных элементов на { $site }.
       *[other] Настройки и исключения для цифровых отпечатков для { $site } вернутся к значениям по умолчанию, а { -brand-short-name } удалит из «Моих фильтров» { $count } правил для убранных элементов на { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Удалить настройки и { $count } правило
        [few] Удалить настройки и { $count } правила
        [many] Удалить настройки и { $count } правил
       *[other] Удалить настройки и { $count } правил
    }
settings-sites-reset-keeps = Куки, входы на сайт и данные сайта сохраняются. Вы остаётесь в аккаунте.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Останавливает загрузку
settings-sites-hidden-show = Показывать снова
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Показывать снова: { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Открыть в «Моих фильтрах»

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
        [one] { $first } и ещё { $count } настройка
        [few] { $first } и ещё { $count } настройки
        [many] { $first } и ещё { $count } настроек
       *[other] { $first } и ещё { $count } настроек
    }
settings-sites-page-stored-zoom-first = Масштаб { $percent }%
settings-sites-page-stored-zoom-later = масштаб { $percent }%
settings-sites-page-stored-spellcheck-first = Язык проверки орфографии: { $language }
settings-sites-page-stored-spellcheck-later = язык проверки орфографии: { $language }
settings-sites-page-stored-upload-first = Папка для отправки файлов запомнена
settings-sites-page-stored-upload-later = папка для отправки файлов запомнена
settings-sites-page-stored-data-first = Данные сайта: { $size }
settings-sites-page-stored-data-later = данные сайта: { $size }
settings-sites-page-stored-cookies-first = Куки
settings-sites-page-stored-cookies-later = куки
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Сайты
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Настройки
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Ещё
# The accessible name of that button.
settings-sites-page-more-label = Ещё для этого сайта
# The menu's item.
settings-sites-page-add-address-item = Добавить адрес…
settings-sites-page-private-note = Изменения для этого сайта действуют, пока вы не закроете это приватное окно
settings-sites-page-nothing-saved = Для { $site } ничего не сохранено.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Действует на
settings-sites-page-scope-whole = Весь сайт
# The last choice in that menu.
settings-sites-page-scope-add-address = Добавить адрес…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Адрес на { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Добавление адреса
settings-sites-page-add-address-covers-host = Разрешения сохраняются только для { $address }. Остальные настройки действуют на { $host }.
settings-sites-page-add-address-covers-site = Разрешения сохраняются только для { $address }. Остальные настройки действуют на весь сайт.
settings-sites-page-add-address-empty = Введите адрес на { $site }.
settings-sites-page-add-address-invalid = Введите адрес на { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Весь сайт
settings-sites-page-whole-note = Эти настройки действуют на все адреса на { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Для { $host }
settings-sites-page-host-note = Всё, что не задано для { $host }, берётся от всего сайта.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = По умолчанию
settings-sites-page-protections = Защита
settings-sites-page-protections-description = Защита блокирует трекеры и рекламу и противодействует сборщикам цифровых отпечатков.
settings-sites-page-media = Видео и звук
settings-sites-page-media-default =
    { $choice ->
        [allow] По умолчанию для всех сайтов: Всегда разрешать
        [ask] По умолчанию для всех сайтов: Сначала спрашивать
       *[block] По умолчанию для всех сайтов: Всегда запрещать
    }
settings-sites-page-exceptions = Исключения для цифровых отпечатков
settings-sites-page-exceptions-description = Скрипты из этого списка могут читать сведения о вашем устройстве.
settings-sites-page-exceptions-protection-off = Защита от сборщиков цифровых отпечатков для этого сайта отключена, поэтому сайт может читать любые значения.
settings-sites-page-exceptions-private = В приватных окнах исключения для цифровых отпечатков не сохраняются.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Разрешён
settings-sites-page-javascript-blocked = Заблокирован
settings-sites-page-javascript-default-allowed = По умолчанию для всех сайтов: разрешён
settings-sites-page-javascript-default-blocked = По умолчанию для всех сайтов: заблокирован
settings-sites-page-keep-links = Оставлять ссылки в этой вкладке
settings-sites-page-keep-links-description = Ссылки между страницами { $site } не могут открывать новую вкладку или окно.
settings-sites-page-identify-as-chrome = Представляться как Chrome
settings-sites-page-identify-as-chrome-description = Сообщает этому сайту, что вы используете Chrome. Некоторые сайты блокируют другие браузеры или неправильно в них работают. При изменении этой настройки открытые вкладки сайта обновляются.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Расширения

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Разрешения
settings-sites-page-permissions-description = Действуют во всех Workspace.
settings-sites-page-permissions-none = Для { $site } не сохранено ни одного разрешения.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } на страницах { $scheme }
settings-sites-page-permission-name-address = { $label } для { $address }
settings-sites-page-permission-name-scheme-address = { $label } на страницах { $scheme } для { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = По умолчанию ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Разрешить
settings-sites-page-cookie-block = Блокировать
settings-sites-page-permission-granted-by-default = { -brand-short-name } разрешает это по умолчанию
settings-sites-page-permission-cookie-exception = Исключение из вашей настройки кук

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Убранные элементы
settings-sites-page-hidden-every-port = Убранные элементы остаются убранными на всех портах { $host }.
settings-sites-page-hidden-empty-title = Пока ничего не убрано
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Здесь появляются части этого сайта, которые вы убираете командой «Убирать с этого сайта».
settings-sites-page-hidden-inherited =
    { $count ->
        [one] На { $host } также действует { $count } правило для всего сайта.
        [few] На { $host } также действуют { $count } правила для всего сайта.
        [many] На { $host } также действуют { $count } правил для всего сайта.
       *[other] На { $host } также действуют { $count } правил для всего сайта.
    }
settings-sites-page-markup = Заметки Markup
settings-sites-page-markup-empty-title = Нет заметок Markup
settings-sites-page-markup-empty-body = Здесь появляются заметки, которые вы делаете на страницах этого сайта с помощью Markup.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } заметка
        [few] { $count } заметки
        [many] { $count } заметок
       *[other] { $count } заметок
    }
settings-sites-page-markup-open = Открыть
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Открыть { $page }
settings-sites-page-markup-clear = Удалить заметки Markup
settings-sites-page-markup-clear-title = Удалить заметки Markup на { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } заметка и ответы на неё будут удалены со всех устройств.
        [few] { $count } заметки и ответы на них будут удалены со всех устройств.
        [many] { $count } заметок и ответы на них будут удалены со всех устройств.
       *[other] { $count } заметок и ответы на них будут удалены со всех устройств.
    }
settings-sites-page-markup-clear-confirm = Удалить
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Удалить
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Удалён
settings-sites-page-style-undo = Отменить
settings-sites-page-style-inherited-site = { $style }. Этот Colorshift сохранён для всего сайта.
settings-sites-page-style-inherited-host = { $style }. Этот Colorshift сохранён для { $host }.
settings-sites-page-style-empty-title = Colorshift пока нет
settings-sites-page-style-empty-body = Здесь появляются цвета, тема и шрифт, которые вы выбираете с помощью Colorshift.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Данные сайта
settings-sites-page-data-reading = Сохранённые данные ещё читаются. Когда чтение закончится, здесь появятся Workspace и размеры.
settings-sites-page-data-reading-slow = Чтение сохранённых данных занимает больше времени, чем обычно.
settings-sites-page-data-empty-title = Нет кук и данных сайта
settings-sites-page-data-empty-body = Здесь появляется то, что этот сайт хранит на этом устройстве.
settings-sites-page-data-shared = Общее хранилище кук
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Изолирован
# A Workspace with no name.
settings-sites-page-data-untitled = Безымянный Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Удалённый Workspace
settings-sites-page-data-removed-description = Этот Workspace был удалён
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Только куки
settings-sites-page-data-clear = Удалить
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Удалить: { $name }
settings-sites-page-data-not-cleared = Не удалено. { -brand-short-name } не смог записать данные на диск.
settings-sites-page-data-clear-again = Попробовать снова
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Попробовать удалить снова: { $name }
settings-sites-page-data-clear-everywhere = Удалить везде
settings-sites-page-clear-everywhere-title = Удалить данные { $site } везде?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = При удалении будет выполнен выход с { $site } во всех Workspace.
settings-sites-page-clear-everywhere-body = При удалении будет выполнен выход с { $site } во всех Workspace, а куки и данные сайта будут удалены.
settings-sites-page-clear-everywhere-body-size = При удалении будет выполнен выход с { $site } во всех Workspace и будет удалено { $size } кук и данных сайта.
settings-sites-page-clear-everywhere-body-places = При удалении будет выполнен выход с { $site } во всех Workspace, а куки и данные сайта будут удалены из следующих мест: { $places }.
settings-sites-page-clear-everywhere-body-size-places = При удалении будет выполнен выход с { $site } во всех Workspace и будет удалено { $size } кук и данных сайта из следующих мест: { $places }.
settings-sites-page-clear-everywhere-confirm = Удалить и выйти
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = общее хранилище кук
settings-sites-page-data-place-removed = удалённый Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Забыть этот сайт
settings-sites-page-forget-description = Удаляет всё, что { -brand-short-name } хранит для { $site }, во всех Workspace.
settings-sites-page-forget-nothing = Забывать нечего.
settings-sites-page-forget-button = Забыть…
# Announced once the site is forgotten.
settings-sites-page-forgotten = Сайт { $site } забыт
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Попробовать снова
