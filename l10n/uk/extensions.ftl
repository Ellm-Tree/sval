# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Встановлення з вебсайтів
extensions-install-warn = Попереджати, коли вебсайт намагається встановити розширення
extensions-updates-heading = Оновлення розширень
extensions-updates-wait = Скільки днів чекати, перш ніж встановлювати оновлення розширень
extensions-updates-wait-description = Очікування дає Mozilla час вимкнути шкідливе оновлення, перш ніж воно потрапить до вас.
extensions-empty-title = Розширень ще немає
extensions-empty-body = У цьому списку з'являються розширення, які ви встановлюєте.
extensions-themes-empty-title = Тем ще немає
extensions-themes-empty-body = У цьому списку з'являються теми, які ви встановлюєте.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Встановити розширення з файлу
# The kind of file that dialog lists.
extensions-file-picker-filter = Розширення

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Вилучити
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Вилучити { $name }
extensions-other-add = Додати
# The button while the extension is being added.
extensions-other-adding = Додавання…
# The accessible name of extensions-other-add.
extensions-other-add-label = Додати { $name }
extensions-other-add-failed = { -brand-short-name } не зміг додати { $name }. Перевірте інтернет-з'єднання і повторіть спробу.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Вилучити { $name }?
extensions-remove-body = { -brand-short-name } видалить { $name } і пов'язані дані з цього пристрою.
extensions-remove-confirm = Вилучити
# The status line once the extension or theme is gone.
extensions-removed = { $name } вилучено.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Розширення
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Налаштування
# The heading of the page's first card.
extensions-page-general-card = Розширення
extensions-page-run = Запускати це розширення
extensions-page-private = Виконувати в приватних вікнах
extensions-page-private-description = { $name } може бачити, що ви робите в приватних вікнах
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Ніколи
extensions-page-private-never-description = Це розширення не може працювати в приватних вікнах
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Завжди
extensions-page-private-always-description = Розширенню { $name } потрібно працювати в приватних вікнах
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Запускати в цих Workspace
extensions-page-workspaces-description = { $name } може читати і змінювати сторінки у ваших вкладках лише в тих Workspace, які ви увімкнете
extensions-page-workspaces-all-on = Увімкнути всі
extensions-page-workspaces-all-off = Вимкнути всі
# The row that opens the extension's own settings.
extensions-page-options = Налаштування розширення
extensions-page-options-open = Відкрити
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Налаштування розширення
extensions-page-options-show = Показати налаштування
extensions-page-options-private = { $name } не може працювати в приватних вікнах, тому налаштування розширення видно, лише коли ви відкриваєте “Налаштування” у вікні, яке не є приватним.
extensions-page-remove = Вилучити { $name }
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Вилучення
extensions-page-remove-note = Якщо вилучити { $name }, розширення і його дані буде видалено з цього пристрою.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Оновлювати це розширення автоматично
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Оновлення очікує
extensions-page-update-installs-on = Версію { $version } буде встановлено { $date }
extensions-page-update-failed = { -brand-short-name } не зміг встановити оновлення. Спробуйте пізніше.
extensions-page-update-now = Оновити зараз
extensions-page-check = Пошукати новішу версію цього розширення
extensions-page-check-now = Перевірити зараз
extensions-page-check-checking = Перевірка…
extensions-page-check-installed = { -brand-short-name } встановив версію { $version }
extensions-page-check-none = Версія { $version } найновіша
extensions-page-check-failed = { -brand-short-name } не зміг перевірити або встановити оновлення. Спробуйте пізніше.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Автор
extensions-page-fact-version = Версія
extensions-page-fact-updated = Востаннє оновлено
extensions-page-fact-homepage = Домівка

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Дозволи
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Необов'язковий
extensions-page-permissions-empty-title = Немає дозволів
extensions-page-permissions-empty-body = { $name } не просить жодних дозволів.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Сайти, на яких працює { $name }
extensions-page-sites-every = Кожен сайт
extensions-page-sites-except = Кожен сайт, крім цих
extensions-page-sites-only = Лише ці сайти
extensions-page-sites-private-note = У приватному вікні змінити ці сайти не можна.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Вилучити { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Сайт, на якому працює { $name }
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Сайт, на якому не працює { $name }
extensions-page-sites-add = Додати
extensions-page-sites-invalid = Введіть сайт, наприклад wikipedia.org, або вставте адресу.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Комбінації клавіш для цього розширення
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Змінити
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Немає
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Нова комбінація клавіш для “{ $command }”
extensions-shortcut-placeholder = Натисніть нову комбінацію
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { $shortcut } використовує { -brand-short-name }
extensions-shortcut-used-by-extension = { $shortcut } використовує { $name }
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Натискаючи клавішу, утримуйте ⌘, ⌥ або ⌃
       *[other] Натискаючи клавішу, утримуйте Ctrl або Alt
    }
extensions-shortcut-invalid = { -brand-short-name } не може використати цю клавішу в комбінації

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Навігаційний шлях
# The round back button's tooltip and accessible name.
extensions-addons-back = Назад до налаштувань
# The link to Settings, beside the back button.
extensions-addons-crumb = Налаштування
extensions-addons-source = { -brand-short-name } користується каталогом додатків Mozilla, тому пошук або встановлення додатка відкриває addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = Розширення { $name } недоступне в цьому Workspace
extensions-off-on-site = Розширення { $name } вимкнено на { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = { $name } може працювати в { -brand-short-name } не так, як очікується. { $name } бачить вкладки лише в поточному Workspace.
extensions-compat-remove = Вилучити
extensions-compat-keep = Залишити

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = На ваших інших пристроях є розширення, яких немає на цьому пристрої.
extensions-sync-notice-themes = На ваших інших пристроях є теми, яких немає на цьому пристрої.
extensions-sync-notice-both = На ваших інших пристроях є розширення і теми, яких немає на цьому пристрої.
extensions-sync-notice-show-extensions = Показати розширення
extensions-sync-notice-show-themes = Показати теми
extensions-sync-notice-off = Більше не показувати
extensions-sync-remove-title = Вилучити { $name }?
extensions-sync-remove-body-extension = На ваших інших пристроях розширення залишиться, якщо ви не вилучите розширення з усіх пристроїв.
extensions-sync-remove-warning-extension = Якщо вилучити розширення з усіх пристроїв, буде видалено й синхронізовані налаштування розширення.
extensions-sync-remove-body-theme = На ваших інших пристроях тема залишиться, якщо ви не вилучите тему з усіх пристроїв.
extensions-sync-remove-here = Вилучити з цього пристрою
extensions-sync-remove-everywhere = Вилучити з усіх пристроїв

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = Не вдалося встановити { $name }: ви не в мережі.
extensions-password-manager-install-failed-download = Не вдалося встановити { $name }: завантаження не вдалося.
extensions-password-manager-try-again = Повторити спробу

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = У програмі: “Файл” › “Імпортувати” (у Windows і Linux: ⋯ › “Імпортувати”), потім виберіть браузер, з якого отримано файл.
extensions-password-manager-import-bitwarden = У вебсховищі: “Інструменти” › “Імпортувати”, потім як формат виберіть браузер, з якого отримано файл.
extensions-password-manager-import-dashlane = У вебпрограмі Dashlane: “Імпорт даних”.
extensions-password-manager-import-icloud = У програмі “Паролі”: “Файл” › “Імпортувати паролі з файлу…”
extensions-password-manager-import-keepassxc = “База даних” › “Імпорт…” › CSV, потім перевірте стовпці.
extensions-password-manager-import-lastpass = У вебсховищі: “Додаткові параметри” › “Імпорт”, потім виберіть браузер, з якого отримано файл.
extensions-password-manager-import-nordpass = “Налаштування” › “Імпортувати елементи”, потім виберіть браузер, з якого отримано файл.
extensions-password-manager-import-protonpass = У розширенні: “Налаштування” › “Імпорт”, потім виберіть браузер, з якого отримано файл.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Встановлені розширення
extensions-install-file = Встановити з файлу…
extensions-find-more = Знайти більше розширень
extensions-other-heading = На ваших інших пристроях
extensions-other-note = { -brand-short-name } встановлює розширення або тему з ваших інших пристроїв, лише коли ви додаєте це розширення або тему на цьому пристрої.
extensions-themes-heading = Теми
extensions-themes-find-more = Знайти більше тем
