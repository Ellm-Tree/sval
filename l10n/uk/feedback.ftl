# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Надіслати відгук
# The name of the field the message is typed in.
feedback-message-label = Повідомлення
feedback-message-placeholder = Проблема, ідея, будь-що. Якщо щось пішло не так, що ви тоді робили?
feedback-email = Електронна пошта (необов'язково)
feedback-reply-title = Додайте адресу електронної пошти, якщо потрібна допомога
feedback-reply-body = Без вашої адреси електронної пошти ми не зможемо відповісти чи допомогти усунути проблему. Ми відповідаємо всім, хто додає адресу електронної пошти.
feedback-privacy-note = { -brand-short-name } надсилає лише те, що тут перелічено. Ніщо у звіті не вказує на вас, якщо ви не додасте адресу електронної пошти, а сервер { -brand-short-name } не зберігає вашу IP-адресу.
feedback-cancel = Скасувати
feedback-send = Надіслати
feedback-sending = Надсилання…
# The Send button after a send has failed.
feedback-send-again = Надіслати ще раз
feedback-close = Закрити
feedback-thanks = Дякуємо, ваш відгук надіслано.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Номер звіту: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Надіслати звіт…
feedback-report-sent = Звіт надіслано

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Надсилається з вашим відгуком
feedback-list-meta =
    { $count ->
        [one] { $count } елемент · { $size }
        [few] { $count } елементи · { $size }
        [many] { $count } елементів · { $size }
       *[other] { $count } елементів · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Надсилається завжди
# A mark on a crash that was sent before.
feedback-tag-sent = Надіслано
feedback-too-large = Завеликий для надсилання
# Opens an item to show exactly what would be sent.
feedback-view = Переглянути

## An item opened with View

feedback-back = Назад
feedback-view-meta = { $size } · точно так, як буде надіслано
feedback-view-meta-too-large = { $size } · завеликий для надсилання
feedback-crash-explanation = Знімок збою – двійковий файл, тому тут показано, що міститься у знімку. Якщо знімок надсилається, то точно таким, яким лежить на диску.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Розмір
feedback-crash-time = Час
# The kind of process that crashed.
feedback-crash-process = Процес
feedback-crash-id = Ідентифікатор збою
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Бібліотеки, які завантажив процес
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Бібліотеки, які завантажив процес · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Анотації збою, які надсилаються зі знімком як extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Не вдалося зв'язатися із сервером відгуків { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } не зміг під'єднатися до feedback.sval.app. Перевірте інтернет-з'єднання та налаштування проксі чи брандмауера і надішліть ще раз.
feedback-offline-title = Ви не в мережі
feedback-offline-body = Під'єднайтеся до інтернету і надішліть ще раз. Ваше повідомлення і вибір збережено.
feedback-server-title = На сервері відгуків { -brand-short-name } сталася проблема
feedback-server-body = feedback.sval.app відповів помилкою { $status }. Проблема на боці { -brand-short-name }. Спробуйте ще раз за кілька хвилин.
feedback-server-body-no-status = feedback.sval.app не відповів. Проблема на боці { -brand-short-name }. Спробуйте ще раз за кілька хвилин.
feedback-rejected-title = Сервер відгуків { -brand-short-name } не прийняв звіт
# Under feedback-rejected-title.
feedback-rejected-body = Сервер відгуків відповів помилкою { $status }.
feedback-rejected-body-no-status = Сервер відгуків не прийняв звіт.
feedback-collect-title = Не вдалося зібрати звіт
feedback-collect-body = { -brand-short-name } не зміг зібрати те, що надсилається з вашим відгуком.
feedback-try-again = Повторити спробу

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Версія { -brand-short-name } і ваша система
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
    { -brand-short-name } { $version }, збірка { $build }, канал { $channel } · { $rosetta ->
        [true] { $os } на { $arch }, через Rosetta
       *[false] { $os } на { $arch }
    } · { $troubleshoot ->
        [true] у режимі усунення проблем
       *[false] не в режимі усунення проблем
    } · { $locale }
feedback-part-log = Журнал помилок { -brand-short-name }
feedback-part-log-description = Недавні попередження і помилки, які записали { -brand-short-name } і власний код браузера. Без адрес, шляхів до файлів та назв.
feedback-part-state = Стан { -brand-short-name }
feedback-part-state-description = Чи працюють синхронізація і Crosslink Sync, ваші налаштування захисту, останнє оновлення і скільки часу працює { -brand-short-name }. Кількість ваших пристроїв, вікон, Workspace, груп, Split, вкладок, закріплених сайтів, елементів обраного і під'єднаних агентів. Без імен, заголовків та адрес.
feedback-part-system = Пам'ять, диск і стільниця
feedback-part-system-description = Округлений обсяг пам'яті та вільного місця на диску цього пристрою, а також кількість процесів { -brand-short-name } і пам'ять, яку вони займають. У Linux – ваше стільничне середовище, Wayland чи X11 і пакунок { -brand-short-name }.
feedback-part-prefs = Змінені вами налаштування браузера
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Назва і значення кожного параметра, який відрізняється від типового, наприклад browser.startup.page = 3. Параметр, що містить текст, як-от ваша домівка, показано лише як "(changed)".
feedback-part-extensions = Встановлені розширення · { $count }
feedback-part-extensions-description = Назва, ID, версія, чи кожне розширення увімкнено і чи воно працює з { -brand-short-name }. Без файлів і налаштувань розширень.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Назва, ID, версія, чи кожне розширення увімкнено і чи воно працює з { -brand-short-name }. Без файлів і налаштувань розширень.
feedback-part-extensions-description-more = { $names } і ще { $more }. Назва, ID, версія, чи кожне розширення увімкнено і чи воно працює з { -brand-short-name }. Без файлів і налаштувань розширень.
feedback-part-graphics = Відеокарта і драйвер
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } з { $compositor } і версія драйвера. Які функції апаратного прискорення вимкнено або не працюють, а також розмір, частота оновлення, масштабування і стан HDR кожного дисплея.
feedback-part-graphics-description-no-gpu = Ваша відеокарта з { $compositor } і версія драйвера. Які функції апаратного прискорення вимкнено або не працюють, а також розмір, частота оновлення, масштабування і стан HDR кожного дисплея.
feedback-part-graphics-description-no-compositor = { $gpu } з її композитором і версія драйвера. Які функції апаратного прискорення вимкнено або не працюють, а також розмір, частота оновлення, масштабування і стан HDR кожного дисплея.
feedback-part-graphics-description-unknown = Ваша відеокарта з її композитором і версія драйвера. Які функції апаратного прискорення вимкнено або не працюють, а також розмір, частота оновлення, масштабування і стан HDR кожного дисплея.
feedback-part-crashes = Список збоїв · { $count }
feedback-part-crashes-description = Ідентифікатор і час кожного недавнього збою. Без самих знімків.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Знімок збою браузера · { $time }
feedback-crash-title-content = Знімок збою вкладки · { $time }
feedback-crash-title-other = Знімок збою процесу { $process } · { $time }
feedback-crash-description-main = Копія пам'яті головного процесу { -brand-short-name } і бібліотеки, які завантажив цей процес.
feedback-crash-description-content = Копія пам'яті вкладки, у якій стався збій, і бібліотеки, які завантажила ця вкладка.
feedback-crash-description-other = Копія пам'яті процесу { $process }, у якому стався збій, і бібліотеки, які завантажив цей процес.
# A warning under a crash snapshot's description.
feedback-crash-warning = Може містити частини сторінок, які у вас були відкриті.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Збій · { $time }
feedback-crash-sent-description = Уже надіслано з діалогу про збій, який з'явився після цього збою.
