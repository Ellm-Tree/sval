# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The Downloads panel: its list, each download's row, the row's menu and
### the review of a download Sval held back.

## The panel

# The panel's name, and the name of its list of downloads.
downloads-panel-label = Загрузки
downloads-clear-list = Очистить список
# The name of the switch between the two views below.
downloads-views-label = Показывать загрузки из
downloads-view-this-workspace = Этого Workspace
downloads-view-all-workspaces = Всех Workspace

## The panel with no downloads to list

downloads-empty-title = Загрузок пока нет
downloads-empty-title-this-workspace = В этом Workspace нет загрузок
downloads-empty-body-any-workspace = В этом списке появляются файлы, которые вы скачиваете в любом Workspace.
# Shown in a window that has no Workspaces, such as a private window.
downloads-empty-body-this-window = В этом списке появляются файлы, которые вы скачиваете в этом окне.
downloads-empty-body-elsewhere = Загрузки есть в других ваших Workspace.
downloads-empty-show-all = Показать все Workspace

## The button beside a download, and the row's menu

downloads-action-show = Показать в папке
downloads-action-cancel = Отменить загрузку
downloads-action-retry = Попробовать снова
downloads-action-review = Проверить загрузку
downloads-remove-from-list = Убрать из списка
downloads-menu-pause = Приостановить
downloads-menu-resume = Возобновить
downloads-menu-open = Открыть
downloads-menu-go-to-page = Перейти на страницу скачивания
downloads-menu-copy-link = Копировать ссылку на скачивание
downloads-menu-delete-file = Удалить файл

## A download's status line. Sizes come with their unit, such as "1.5 MB".
## Variables:
##   $time (String) - One of the lengths of time below, such as "2 min".
##   $rate (String) - The speed, from downloads-rate.
##   $transfer (String) - How much has arrived, such as "1.5 of 20 MB".
##   $size (String) - The file's size, from downloads-size.
##   $site (String) - The site the file came from, such as "example.com".

downloads-status-starting = Начинается
downloads-status-transfer-rate = { $transfer }, { $rate }
downloads-status-left = Осталось { $time }
downloads-status-left-rate = Осталось { $time }, { $rate }
# Less than five seconds are left.
downloads-status-left-soon = Осталось несколько секунд
downloads-status-left-soon-rate = Осталось несколько секунд, { $rate }
# The file opens by itself once it has downloaded.
downloads-status-opens-in = Откроется через { $time }
downloads-status-opens-soon = Откроется через несколько секунд
downloads-status-opens-when-done = Откроется после загрузки
downloads-status-paused = Приостановлена на { $transfer }
downloads-status-done = Готово
downloads-status-done-size-site = { $size }, с { $site }
downloads-status-done-site = С { $site }
downloads-status-missing = Файл перемещён или отсутствует
downloads-status-deleted = Файл удалён
downloads-status-failed = Загрузка не удалась
downloads-status-canceled = Отменена

## Sizes, speeds and lengths of time in a status line.
## Variables:
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".
##   $seconds, $minutes, $hours (Number)

downloads-size = { $size } { $unit }
# A speed: a size each second.
downloads-rate = { $size }/с
downloads-duration-seconds = { $seconds } с
downloads-duration-minutes = { $minutes } мин
downloads-duration-hours = { $hours } ч
downloads-duration-hours-minutes = { $hours } ч { $minutes } мин

## The Workspace a download came from, said to a screen reader.
## Variables:
##   $name (String) - The Workspace's name.

downloads-from-workspace = Из Workspace «{ $name }»
# An agent Workspace is one an AI app works in.
downloads-from-agent-workspace = Из Workspace «{ $name }» (Workspace агента)
downloads-from-deleted-workspace = Из удалённого Workspace
downloads-from-unknown-tab = Из вкладки, которую { -brand-short-name } не смог найти
# Stands where a Workspace's name would, for a download whose tab is unknown.
downloads-unknown-workspace = Неизвестный Workspace

## A site that { -brand-short-name } stopped from downloading several files.
## Variables:
##   $site (String) - The site, such as "example.com".

downloads-stopped-multiple = { $site } пытается скачать несколько файлов.
# "Never Allow" is the label of downloads-stopped-never-allow.
downloads-stopped-never = Для { $site } выбрано «Никогда не разрешать» загрузки.
downloads-stopped-status = { -brand-short-name } остановил загрузку.
downloads-stopped-allow-once = Разрешить один раз
downloads-stopped-always-allow = Всегда разрешать
downloads-stopped-dont-allow = Не разрешать
downloads-stopped-never-allow = Никогда не разрешать
downloads-stopped-site-settings = Настройки сайта

## The review of a download that was held back or refused. Each reason has
## the row's status line, the review's title and its body.

downloads-review-back = Назад
downloads-review-learn-more = Подробнее
downloads-review-delete = Удалить файл
downloads-review-open = Открыть файл
downloads-review-allow = Разрешить загрузку
downloads-blocked-parental-status = Заблокирована родительским контролем
downloads-blocked-parental-title = Заблокировано родительским контролем
downloads-blocked-parental-body = Родительский контроль на этом устройстве не разрешает этот файл.
downloads-blocked-organization-status = Заблокирована вашей организацией
downloads-blocked-organization-title = Ваша организация заблокировала этот файл
downloads-blocked-organization-body = Защитное ПО вашей организации не разрешает этот файл на этом устройстве.
downloads-flagged-organization-status = Отмечена вашей организацией
downloads-flagged-organization-title = Ваша организация отметила этот файл
downloads-flagged-organization-body = Защитное ПО вашей организации предупреждает об этом файле. Разрешайте загрузку, только если доверяете сайту, с которого получен файл.
downloads-uncommon-status = Файл скачивают редко
downloads-uncommon-title = Этот файл скачивают редко
downloads-uncommon-body = Этот файл скачивают немногие, поэтому { -brand-short-name } не может определить, безопасен ли файл. Разрешайте загрузку, только если доверяете сайту, с которого получен файл.
downloads-unwanted-status = Возможно, нежелательная программа
downloads-unwanted-title = Этот файл может быть нежелательной программой
downloads-unwanted-body = Нежелательные программы могут менять ваше устройство или ваши настройки так, как вы не просили.
downloads-insecure-status = Скачан без шифрования
downloads-insecure-title = Этот файл получен по соединению без шифрования
downloads-insecure-body = Кто-то в вашей сети мог изменить файл по пути к вам. Если сайт предлагает этот файл по адресу https, скачайте файл с этого адреса.
downloads-harmful-status = Известен как вредоносный
downloads-harmful-title = Этот файл может навредить вашему устройству
downloads-harmful-body = Известно, что этот файл вредоносный.
