# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Extensions and themes: Settings' Extensions category and an extension's
### page there, the add-ons page's way back to Settings, the notices about
### extensions, and the password manager Sval installs.

## Settings' Extensions category: its sections and its lists.

extensions-install-heading = Установка с сайтов
extensions-install-warn = Предупреждать, когда сайт пытается установить расширение
extensions-updates-heading = Обновления расширений
extensions-updates-wait = Сколько дней ждать перед установкой обновлений расширений
extensions-updates-wait-description = За время ожидания Mozilla успевает отключить вредоносное обновление до того, как обновление попадёт к вам.
extensions-empty-title = Расширений пока нет
extensions-empty-body = В этом списке появляются установленные вами расширения.
extensions-themes-empty-title = Тем пока нет
extensions-themes-empty-body = В этом списке появляются установленные вами темы.
# The title of the system's dialog that picks an extension's file.
extensions-file-picker-title = Установка расширения из файла
# The kind of file that dialog lists.
extensions-file-picker-filter = Расширения

## A theme's row, and the extensions and themes that are on the user's other
## devices and can be added to this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-theme-remove = Удалить
# The accessible name of extensions-theme-remove.
extensions-theme-remove-label = Удалить «{ $name }»
extensions-other-add = Добавить
# The button while the extension is being added.
extensions-other-adding = Добавление…
# The accessible name of extensions-other-add.
extensions-other-add-label = Добавить «{ $name }»
extensions-other-add-failed = { -brand-short-name } не смог добавить «{ $name }». Проверьте подключение к Интернету и повторите попытку.

## Removing an extension or a theme from this device.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-remove-title = Удалить «{ $name }»?
extensions-remove-body = { -brand-short-name } удалит «{ $name }» и связанные данные с этого устройства.
extensions-remove-confirm = Удалить
# The status line once the extension or theme is gone.
extensions-removed = «{ $name }» удалено.

## An extension's page in Settings.
## Variables:
##   $name (String) - The extension's name.

# The link back to the list of extensions.
extensions-page-back = Расширения
# The tab's title while the page shows.
extensions-page-document-title = { $name } · Настройки
# The heading of the page's first card.
extensions-page-general-card = Расширение
extensions-page-run = Запускать это расширение
extensions-page-private = Запуск в приватных окнах
extensions-page-private-description = Расширение «{ $name }» может видеть, что вы делаете в приватных окнах
# Shown in place of the switch for an extension that can't run in private
# windows.
extensions-page-private-never = Никогда
extensions-page-private-never-description = Это расширение не может работать в приватных окнах
# Shown in place of the switch for an extension that runs in private windows
# whatever the user chooses.
extensions-page-private-always = Всегда
extensions-page-private-always-description = Расширению «{ $name }» необходимо работать в приватных окнах
# The name of the list of Workspaces, each with a switch.
extensions-page-workspaces = Запускать в этих Workspace
extensions-page-workspaces-description = Расширение «{ $name }» может читать и менять страницы в ваших вкладках только в тех Workspace, которые вы включите
extensions-page-workspaces-all-on = Включить все
extensions-page-workspaces-all-off = Отключить все
# The row that opens the extension's own settings.
extensions-page-options = Настройки расширения
extensions-page-options-open = Открыть
# The heading of the card that holds the extension's own settings.
extensions-page-options-card = Настройки расширения
extensions-page-options-show = Показать настройки
extensions-page-options-private = Расширение «{ $name }» не может работать в приватных окнах, поэтому настройки расширения видны, только когда вы открываете «Настройки» в обычном, не приватном окне.
extensions-page-remove = Удалить «{ $name }»
# The accessible name of the card that holds extensions-page-remove.
extensions-page-remove-card = Удаление
extensions-page-remove-note = При удалении «{ $name }» расширение и данные расширения удаляются с этого устройства.

## An extension's updates, on its page.
## Variables:
##   $version (String) - A version of the extension, such as "2.1.0".
##   $date (String) - The day the update installs, such as "Jan 5, 2027".

extensions-page-auto-update = Обновлять это расширение автоматически
# An update that waits out the days of extensions-updates-wait.
extensions-page-update-waiting = Обновление ожидает установки
extensions-page-update-installs-on = Версия { $version } будет установлена { $date }
extensions-page-update-failed = { -brand-short-name } не смог установить обновление. Повторите попытку позже.
extensions-page-update-now = Обновить сейчас
extensions-page-check = Поиск более новой версии этого расширения
extensions-page-check-now = Проверить сейчас
extensions-page-check-checking = Проверка…
extensions-page-check-installed = { -brand-short-name } установил версию { $version }
extensions-page-check-none = Версия { $version } — самая новая
extensions-page-check-failed = { -brand-short-name } не смог проверить наличие обновления или установить обновление. Повторите попытку позже.

## The facts under an extension's name, on its page. Each is a label beside
## its value.

extensions-page-fact-author = Автор
extensions-page-fact-version = Версия
extensions-page-fact-updated = Последнее обновление
extensions-page-fact-homepage = Домашняя страница

## An extension's permissions, on its page.
## Variables:
##   $name (String) - The extension's name.

extensions-page-permissions-card = Разрешения
# Under a permission the user can turn on or off.
extensions-page-permission-optional = Необязательное
extensions-page-permissions-empty-title = Нет разрешений
extensions-page-permissions-empty-body = Расширение «{ $name }» не запрашивает разрешений.

## The sites an extension runs on, on its page.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - A site, such as "example.com".

# The card's heading, and the name of its list of sites.
extensions-page-sites-card = Сайты, на которых работает «{ $name }»
extensions-page-sites-every = Все сайты
extensions-page-sites-except = Все сайты, кроме этих
extensions-page-sites-only = Только эти сайты
extensions-page-sites-private-note = В приватном окне изменить эти сайты нельзя.
# The accessible name of the button that takes a site off the list.
extensions-page-sites-remove = Удалить { $site }
# The accessible name of the field that adds a site, under
# extensions-page-sites-only.
extensions-page-sites-entry-on = Сайт, на котором работает «{ $name }»
# The same field under extensions-page-sites-except.
extensions-page-sites-entry-off = Сайт, на котором «{ $name }» не работает
extensions-page-sites-add = Добавить
extensions-page-sites-invalid = Введите сайт, например wikipedia.org, или вставьте адрес.

## An extension's keyboard shortcuts, on its page and in Settings' Keyboard
## shortcuts category.
## Variables:
##   $name (String) - The name of another extension.
##   $shortcut (String) - A shortcut's keys, such as "⌘⇧K" or "Ctrl+Shift+K".
##   $command (String) - What the shortcut does, in the extension's words.
##   $platform (String) - "macosx", "win" or another system's name.

extensions-page-shortcuts-card = Сочетания клавиш этого расширения
# In the Keyboard shortcuts category, opens the extension's page at its
# shortcuts.
extensions-shortcuts-change = Изменить
# In place of the keys of a command with no shortcut.
extensions-shortcut-none = Нет
# The accessible name of the field that takes a new shortcut.
extensions-shortcut-new-label = Новое сочетание клавиш для команды «{ $command }»
extensions-shortcut-placeholder = Нажмите новое сочетание
# The four messages below show in that field when the keys pressed are
# refused.
extensions-shortcut-used-by-brand = { $shortcut } использует { -brand-short-name }
extensions-shortcut-used-by-extension = { $shortcut } использует «{ $name }»
extensions-shortcut-modifier-required =
    { $platform ->
        [macosx] Нажимая клавишу, удерживайте ⌘, ⌥ или ⌃
       *[other] Нажимая клавишу, удерживайте Ctrl или Alt
    }
extensions-shortcut-invalid = { -brand-short-name } не может использовать эту клавишу в сочетании

## The add-ons page, reached by its address: the row that leads back to
## Settings and the line under it.

# The accessible name of the row.
extensions-addons-nav-label = Путь навигации
# The round back button's tooltip and accessible name.
extensions-addons-back = Назад в настройки
# The link to Settings, beside the back button.
extensions-addons-crumb = Настройки
extensions-addons-source = { -brand-short-name } использует каталог дополнений Mozilla, поэтому для поиска и установки дополнения открывается addons.mozilla.org.

## What an extension's toolbar button and its row of the extensions menu say
## while the extension is off for the page in view.
## Variables:
##   $name (String) - The extension's name.
##   $site (String) - The site the extension is turned off on.

extensions-off-in-workspace = Расширение «{ $name }» недоступно в этом Workspace
extensions-off-on-site = Расширение «{ $name }» отключено на { $site }

## The notice about an extension that may not work as expected.
## Variables:
##   $name (String) - The extension's name.

extensions-compat-tab-hide = Расширение «{ $name }» может работать в { -brand-short-name } не так, как ожидается. «{ $name }» видит вкладки только текущего Workspace.
extensions-compat-remove = Удалить
extensions-compat-keep = Оставить

## Extensions that sync between the user's devices: the notice that other
## devices have extensions this device lacks, and the dialog that asks where
## to remove an extension from.
## Variables:
##   $name (String) - The extension's or theme's name.

extensions-sync-notice-extensions = На других ваших устройствах есть расширения, которых нет на этом устройстве.
extensions-sync-notice-themes = На других ваших устройствах есть темы, которых нет на этом устройстве.
extensions-sync-notice-both = На других ваших устройствах есть расширения и темы, которых нет на этом устройстве.
extensions-sync-notice-show-extensions = Показать расширения
extensions-sync-notice-show-themes = Показать темы
extensions-sync-notice-off = Больше не показывать
extensions-sync-remove-title = Удалить «{ $name }»?
extensions-sync-remove-body-extension = На других ваших устройствах расширение останется, если не удалить расширение со всех устройств.
extensions-sync-remove-warning-extension = При удалении расширения со всех устройств удаляются и синхронизированные настройки расширения.
extensions-sync-remove-body-theme = На других ваших устройствах тема останется, если не удалить тему со всех устройств.
extensions-sync-remove-here = Удалить с этого устройства
extensions-sync-remove-everywhere = Удалить со всех устройств

## The password manager Sval installs for the user.
## Variables:
##   $name (String) - The password manager's name, such as "Bitwarden".

extensions-password-manager-install-failed-offline = Не удалось установить { $name }: нет подключения к Интернету.
extensions-password-manager-install-failed-download = Не удалось установить { $name }: загрузка не удалась.
extensions-password-manager-try-again = Попробовать снова

## Where each password manager takes a browser's exported logins, shown in
## import's steps under import-logins-step-import-into (import.ftl), as a
## sentence of its own. The words joined with "›" name the manager's own
## menus.

extensions-password-manager-import-1password = В приложении: «Файл» › «Импорт» (в Windows и Linux: ⋯ › «Импорт»), затем выберите браузер, из которого получен файл.
extensions-password-manager-import-bitwarden = В веб-хранилище: «Инструменты» › «Импорт данных», затем в качестве формата выберите браузер, из которого получен файл.
extensions-password-manager-import-dashlane = В веб-приложении Dashlane: «Import data».
extensions-password-manager-import-icloud = В приложении «Пароли»: «Файл» › «Импортировать пароли из файла…»
extensions-password-manager-import-keepassxc = «База данных» › «Импорт…» › «CSV», затем проверьте столбцы.
extensions-password-manager-import-lastpass = В веб-хранилище: «Advanced options» › «Import», затем выберите браузер, из которого получен файл.
extensions-password-manager-import-nordpass = «Настройки» › «Импорт элементов», затем выберите браузер, из которого получен файл.
extensions-password-manager-import-protonpass = В расширении: «Настройки» › «Импорт», затем выберите браузер, из которого получен файл.

## The lists of extensions and themes in Settings: their headings and the
## buttons under them.

extensions-list-heading = Установленные расширения
extensions-install-file = Установить из файла…
extensions-find-more = Найти другие расширения
extensions-other-heading = На других ваших устройствах
extensions-other-note = { -brand-short-name } устанавливает расширение или тему с других ваших устройств, только когда вы добавляете расширение или тему на этом устройстве.
extensions-themes-heading = Темы
extensions-themes-find-more = Найти другие темы
