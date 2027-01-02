# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Отправка отзыва
# The name of the field the message is typed in.
feedback-message-label = Сообщение
feedback-message-placeholder = Проблема, идея, что угодно. Если что-то пошло не так, расскажите, что вы делали.
feedback-email = Эл. почта (необязательно)
feedback-reply-title = Укажите адрес эл. почты, если вам нужна помощь
feedback-reply-body = Без вашего адреса эл. почты мы не сможем ответить и помочь разобраться с проблемой. Мы отвечаем всем, кто указал адрес эл. почты.
feedback-privacy-note = { -brand-short-name } отправляет только то, что перечислено здесь. Ничто в отчёте не указывает на вас, если вы не добавили адрес эл. почты, а сервер { -brand-short-name } не хранит ваш IP-адрес.
feedback-cancel = Отмена
feedback-send = Отправить
feedback-sending = Отправка…
# The Send button after a send has failed.
feedback-send-again = Отправить снова
feedback-close = Закрыть
feedback-thanks = Спасибо, ваш отзыв отправлен.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Номер отчёта: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Отправить отчёт…
feedback-report-sent = Отчёт отправлен

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Отправляется вместе с отзывом
feedback-list-meta =
    { $count ->
        [one] { $count } элемент · { $size }
        [few] { $count } элемента · { $size }
        [many] { $count } элементов · { $size }
       *[other] { $count } элементов · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Отправляется всегда
# A mark on a crash that was sent before.
feedback-tag-sent = Отправлено
feedback-too-large = Слишком велик для отправки
# Opens an item to show exactly what would be sent.
feedback-view = Просмотреть

## An item opened with View

feedback-back = Назад
feedback-view-meta = { $size } · в точности как при отправке
feedback-view-meta-too-large = { $size } · слишком велик для отправки
feedback-crash-explanation = Снимок сбоя — двоичный файл, поэтому здесь показано, что входит в снимок. Если снимок отправляется, то в точности в том виде, в каком хранится на диске.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Размер
feedback-crash-time = Время
# The kind of process that crashed.
feedback-crash-process = Процесс
feedback-crash-id = Идентификатор сбоя
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Библиотеки, загруженные процессом
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Библиотеки, загруженные процессом · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Аннотации сбоя, которые отправляются со снимком в виде extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Не удалось связаться с сервером отзывов { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } не смог подключиться к feedback.sval.app. Проверьте подключение к Интернету, настройки прокси и межсетевого экрана и отправьте снова.
feedback-offline-title = Нет подключения к Интернету
feedback-offline-body = Подключитесь к Интернету и отправьте снова. Ваше сообщение и выбранные элементы сохранены.
feedback-server-title = На сервере отзывов { -brand-short-name } возникла проблема
feedback-server-body = feedback.sval.app ответил ошибкой { $status }. Проблема на стороне { -brand-short-name }. Повторите попытку через несколько минут.
feedback-server-body-no-status = feedback.sval.app не ответил. Проблема на стороне { -brand-short-name }. Повторите попытку через несколько минут.
feedback-rejected-title = Сервер отзывов { -brand-short-name } не принял отчёт
# Under feedback-rejected-title.
feedback-rejected-body = Сервер отзывов ответил ошибкой { $status }.
feedback-rejected-body-no-status = Сервер отзывов не принял отчёт.
feedback-collect-title = Не удалось собрать отчёт
feedback-collect-body = { -brand-short-name } не смог собрать то, что отправляется вместе с отзывом.
feedback-try-again = Попробовать снова

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Версия { -brand-short-name } и ваша система
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, сборка { $build }, канал { $channel } · { $rosetta ->
        [true] { $os } на { $arch }, через Rosetta
       *[false] { $os } на { $arch }
    } · { $troubleshoot ->
        [true] в безопасном режиме
       *[false] не в безопасном режиме
    } · { $locale }
feedback-part-log = Журнал ошибок { -brand-short-name }
feedback-part-log-description = Недавние предупреждения и ошибки, записанные { -brand-short-name } и собственным кодом браузера. Без адресов, путей к файлам и имён.
feedback-part-state = Состояние { -brand-short-name }
feedback-part-state-description = Работают ли синхронизация и Crosslink Sync, ваши настройки защиты, последнее обновление и как долго работает { -brand-short-name }. Сколько у вас устройств, окон, Workspace, групп, Split, вкладок, пинов, элементов избранного и привязанных агентов. Без имён, заголовков и адресов.
feedback-part-system = Память, диск и рабочий стол
feedback-part-system-description = Округлённый объём памяти и свободного места на диске этого устройства, а также число процессов { -brand-short-name } и объём занятой ими памяти. В Linux — ваша среда рабочего стола, Wayland или X11, и пакет { -brand-short-name }.
feedback-part-prefs = Изменённые вами настройки браузера
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Имя и значение каждой настройки, которая отличается от значения по умолчанию, например browser.startup.page = 3. Настройка с текстом, такая как ваша домашняя страница, показывается только как «(changed)».
feedback-part-extensions = Установленные расширения · { $count }
feedback-part-extensions-description = Имя, идентификатор, версия, включено ли каждое расширение и совместимо ли с { -brand-short-name }. Без файлов расширений и настроек расширений.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Имя, идентификатор, версия, включено ли каждое расширение и совместимо ли с { -brand-short-name }. Без файлов расширений и настроек расширений.
feedback-part-extensions-description-more = { $names } и ещё { $more }. Имя, идентификатор, версия, включено ли каждое расширение и совместимо ли с { -brand-short-name }. Без файлов расширений и настроек расширений.
feedback-part-graphics = Видеокарта и драйвер
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } с { $compositor } и версия драйвера. Какие функции аппаратного ускорения отключены или дают сбой, а также размер, частота обновления, масштаб и состояние HDR каждого дисплея.
feedback-part-graphics-description-no-gpu = Ваша видеокарта с { $compositor } и версия драйвера. Какие функции аппаратного ускорения отключены или дают сбой, а также размер, частота обновления, масштаб и состояние HDR каждого дисплея.
feedback-part-graphics-description-no-compositor = { $gpu } с композитором и версия драйвера. Какие функции аппаратного ускорения отключены или дают сбой, а также размер, частота обновления, масштаб и состояние HDR каждого дисплея.
feedback-part-graphics-description-unknown = Ваша видеокарта с композитором и версия драйвера. Какие функции аппаратного ускорения отключены или дают сбой, а также размер, частота обновления, масштаб и состояние HDR каждого дисплея.
feedback-part-crashes = Список сбоев · { $count }
feedback-part-crashes-description = Идентификатор и время каждого недавнего сбоя. Без самих снимков.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Снимок сбоя браузера · { $time }
feedback-crash-title-content = Снимок сбоя вкладки · { $time }
feedback-crash-title-other = Снимок сбоя процесса { $process } · { $time }
feedback-crash-description-main = Копия памяти основного процесса { -brand-short-name } и библиотеки, загруженные процессом.
feedback-crash-description-content = Копия памяти вкладки, в которой произошёл сбой, и библиотеки, загруженные вкладкой.
feedback-crash-description-other = Копия памяти процесса { $process }, в котором произошёл сбой, и библиотеки, загруженные процессом.
# A warning under a crash snapshot's description.
feedback-crash-warning = Может содержать части страниц, которые были у вас открыты.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Сбой · { $time }
feedback-crash-sent-description = Уже отправлен из окна сообщения о сбое, которое появилось после этого сбоя.
