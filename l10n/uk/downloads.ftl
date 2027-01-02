# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Завантаження
downloads-clear-list = Очистити список
# The name of the switch between the two views below.
downloads-views-label = Показувати завантаження з
downloads-view-this-workspace = Цей Workspace
downloads-view-all-workspaces = Усі Workspace

## The panel with no downloads to list

downloads-empty-title = Завантажень ще немає
downloads-empty-title-this-workspace = У цьому Workspace немає завантажень
downloads-empty-body-any-workspace = У цьому списку з'являються файли, які ви завантажуєте в будь-якому Workspace.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = У цьому списку з'являються файли, які ви завантажуєте в цьому вікні.
downloads-empty-body-elsewhere = Завантаження є у ваших інших Workspace.
downloads-empty-show-all = Показати всі Workspace

## The button beside a download, and the row's menu

downloads-action-show = Показати у теці
downloads-action-cancel = Скасувати завантаження
downloads-action-retry = Повторити спробу
downloads-action-review = Переглянути завантаження
downloads-remove-from-list = Вилучити зі списку
downloads-menu-pause = Пауза
downloads-menu-resume = Продовжити
downloads-menu-open = Відкрити
downloads-menu-go-to-page = Перейти на сторінку завантаження
downloads-menu-copy-link = Копіювати посилання на завантаження
downloads-menu-delete-file = Видалити файл

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Початок
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = Залишилося { $time }
downloads-status-left-rate = Залишилося { $time }, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Залишилося кілька секунд
downloads-status-left-soon-rate = Залишилося кілька секунд, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Відкриється через { $time }
downloads-status-opens-soon = Відкриється за кілька секунд
downloads-status-opens-when-done = Відкриється після завантаження
downloads-status-paused = Призупинено на { $transfer }
downloads-status-done = Готово
downloads-status-done-size-site = { $size } з { $site }
downloads-status-done-site = З { $site }
downloads-status-missing = Файл переміщено або його немає
downloads-status-deleted = Файл видалено
downloads-status-failed = Не вдалося завантажити
downloads-status-canceled = Скасовано

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/с
downloads-duration-seconds = { $seconds } с
downloads-duration-minutes = { $minutes } хв
downloads-duration-hours = { $hours } год
downloads-duration-hours-minutes = { $hours } год { $minutes } хв

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = З Workspace “{ $name }”
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = З Workspace “{ $name }” (Workspace агента)
downloads-from-deleted-workspace = З видаленого Workspace
downloads-from-unknown-tab = Із вкладки, якої { -brand-short-name } не зміг знайти
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Невідомий Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } намагається завантажити кілька файлів.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Для { $site } вибрано “Ніколи не дозволяти” завантаження.
downloads-stopped-status = { -brand-short-name } зупинив завантаження.
downloads-stopped-allow-once = Дозволити один раз
downloads-stopped-always-allow = Завжди дозволяти
downloads-stopped-dont-allow = Не дозволяти
downloads-stopped-never-allow = Ніколи не дозволяти
downloads-stopped-site-settings = Налаштування сайту

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Назад
downloads-review-learn-more = Докладніше
downloads-review-delete = Видалити файл
downloads-review-open = Відкрити файл
downloads-review-allow = Дозволити завантаження
downloads-blocked-parental-status = Заблоковано батьківським контролем
downloads-blocked-parental-title = Заблоковано батьківським контролем
downloads-blocked-parental-body = Батьківський контроль на цьому пристрої не дозволяє цей файл.
downloads-blocked-organization-status = Заблоковано вашою організацією
downloads-blocked-organization-title = Ваша організація заблокувала цей файл
downloads-blocked-organization-body = Програма безпеки вашої організації не дозволяє цей файл на цьому пристрої.
downloads-flagged-organization-status = Позначено вашою організацією
downloads-flagged-organization-title = Ваша організація позначила цей файл
downloads-flagged-organization-body = Програма безпеки вашої організації попереджає про цей файл. Дозволяйте завантаження, лише якщо довіряєте сайту, з якого надійшов файл.
downloads-uncommon-status = Рідко завантажують
downloads-uncommon-title = Цей файл рідко завантажують
downloads-uncommon-body = Цей файл завантажує мало людей, тому { -brand-short-name } не може визначити, чи файл безпечний. Дозволяйте завантаження, лише якщо довіряєте сайту, з якого надійшов файл.
downloads-unwanted-status = Можливо, небажана програма
downloads-unwanted-title = Цей файл може бути небажаною програмою
downloads-unwanted-body = Небажані програми можуть змінювати ваш пристрій або налаштування так, як ви не просили.
downloads-insecure-status = Завантажено без шифрування
downloads-insecure-title = Цей файл надійшов через з'єднання без шифрування
downloads-insecure-body = Хтось у вашій мережі міг змінити файл дорогою до вас. Якщо сайт пропонує цей файл за адресою https, завантажте файл із тієї адреси.
downloads-harmful-status = Відомо, що шкідливий
downloads-harmful-title = Цей файл може зашкодити вашому пристрою
downloads-harmful-body = Відомо, що цей файл шкідливий.
