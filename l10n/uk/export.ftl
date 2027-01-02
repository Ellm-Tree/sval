# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = Інший браузер
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (усі дані)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace без назви
export-untitled-group = Група без назви
# The title of the window that picks where to save the file.
export-pick-title = Експорт
# The names of the file, before its extension.
export-file-name = { -brand-short-name } для { $browser } { $day }
export-file-name-complete = Дані { -brand-short-name } { $day }
export-failed = Не вдалося зберегти файл. Спробуйте інше місце.
export-saved = Збережено.
export-done = Готово
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Експорт до іншого браузера
export-lede = Кожен Workspace стає текою закладок, а обране потрапляє на панель обраного в новому браузері.
export-targets-label = Браузер, на який ви переходите
export-choices-label = Що експортувати
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspace
export-favorites = Обране
export-history = Історія
# Shown when export-target-complete is chosen.
export-complete-note = Файл містить усе, що { -brand-short-name } зберігає на цьому пристрої, розшифроване у звичайний JSON: Workspace, обране, історію та налаштування. Жодного ключа у файлі немає.
export-cancel = Скасувати
# The button that picks where to save the file.
export-confirm = Експортувати…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = У Chrome виберіть “Закладки та списки” › “Імпортувати закладки та налаштування”, потім “HTML-файл із закладками” і вкажіть цей файл.
export-notice-edge = В Edge відкрийте “Параметри” › “Профілі” › “Імпорт даних браузера”, виберіть “HTML-файл обраного або закладок” і вкажіть цей файл.
export-notice-edge-open = Щоб відкрити Workspace як групу вкладок, клацніть теку цього Workspace правою кнопкою і виберіть “Відкрити все в новій групі вкладок”. Щоб зробити з Workspace робочу область Edge, відкрийте теку в новому вікні й виберіть “Створити робочу область”.
export-notice-brave = У Brave виберіть “Закладки” › “Імпортувати закладки та налаштування”, потім “HTML-файл із закладками” і вкажіть цей файл.
export-notice-vivaldi = У Vivaldi виберіть “Файл” › “Імпорт з програм або файлів”, потім “HTML-файл закладок” і вкажіть цей файл.
export-notice-opera = В Opera відкрийте “Налаштування” › “Імпорт закладок і налаштувань”, виберіть “HTML-файл із закладками” і вкажіть цей файл.
export-notice-arc = Arc імпортує лише з іншого браузера, тому спершу імпортуйте цей файл у Chrome: “Закладки та списки” › “Імпортувати закладки та налаштування” › “HTML-файл із закладками”. Потім в Arc імпортуйте дані з Chrome.
export-notice-dia = Dia імпортує лише з іншого браузера, тому спершу імпортуйте цей файл у Chrome: “Закладки та списки” › “Імпортувати закладки та налаштування” › “HTML-файл із закладками”. Потім у Dia імпортуйте дані з Chrome.
export-notice-firefox = У Firefox відкрийте “Налаштування” › “Загальні” › “Імпорт даних”, виберіть “Закладки з HTML-файлу” і вкажіть цей файл.
export-notice-zen = У Zen відкрийте “Налаштування” › “Загальні” › “Імпорт даних”, виберіть “Закладки з HTML-файлу” і вкажіть цей файл.
export-notice-safari = У Safari виберіть “Файл” › “Імпортувати дані перегляду з файлу або папки” і вкажіть цей файл.
export-notice-safari-open = Щоб відкрити Workspace як групу вкладок, клацніть теку цього Workspace, утримуючи Control, і виберіть “Відкрити в новій групі вкладок”.
export-notice-other = Імпортуйте цей файл у налаштуваннях закладок вашого браузера, там, де браузер пропонує HTML-файл закладок.
export-notice-other-open = Кожен Workspace – це тека, а групи цього Workspace – теки всередині.
export-notice-complete = Цей файл містить усе, що зберігає { -brand-short-name }, у звичайному JSON, і README з описом.
export-notice-complete-keep = Цей файл не зашифровано, тому тримайте його там, куди маєте доступ лише ви.
# For Chrome and Brave.
export-notice-open-tab-group = Щоб відкрити Workspace як групу вкладок, клацніть теку цього Workspace правою кнопкою і виберіть “Відкрити все в новій групі вкладок”.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Кожен Workspace – це тека з його вкладками. Відкрийте теку, щоб повернути вкладки.
# For Arc and Dia.
export-notice-arrives-as-folder = Кожен Workspace надходить як тека з його вкладками.
# For Firefox and Zen.
export-notice-firefox-places = Обране потрапляє на панель закладок, а кожен Workspace стає текою в “Інших закладках”.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Сьогодні о { $time }
backup-when-yesterday = Вчора о { $time }
backup-when-day = { $day } о { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, під час запуску { -brand-short-name }
backup-label-before-delete = { $when }, перед видаленням групи або Workspace
backup-description =
    { $workspaces } Workspace, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }
backup-none-title = { -brand-short-name } не має резервних копій для відновлення
backup-none-body = { -brand-short-name } створює резервну копію ваших Workspace раз на день.
backup-ok = OK
backup-restore-title = Відновити ваші Workspace?
backup-restore-body = Ваші Workspace на всіх пристроях буде замінено вибраною резервною копією. Спершу { -brand-short-name } створить резервну копію поточних Workspace, щоб ви могли це скасувати.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } перезапуститься з Workspace із резервної копії, яку ви виберете.
# The label of the list of backups.
backup-choices-label = Резервна копія від
backup-restore = Відновити
backup-failed-title = { -brand-short-name } не зміг відновити резервну копію
backup-failed-body = Ваші Workspace не змінилися.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Відбиток { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Збережіть ключ синхронізації
# The name of the saved file, before its extension.
backup-key-file-name = Ключ синхронізації { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Ключ синхронізації { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Ключ синхронізації відмикає ваші синхронізовані Workspace у { -brand-short-name }. Ключ синхронізації є лише на ваших пристроях. Зберігайте ключ синхронізації в захищеній нотатці в менеджері паролів. Ніколи не тримайте ключ синхронізації в теці синхронізації. Якщо ви втратите всі пристрої, налаштуйте { -brand-short-name } на новому пристрої. Виберіть “Я користуюся { -brand-short-name } на іншому пристрої”, потім теку синхронізації, потім “Відновити з резервної копії”. Вставте наведений вище код.
backup-key-save-failed = { -brand-short-name } не зміг зберегти ключ синхронізації у вибраному місці. Виберіть інше місце або скопіюйте ключ синхронізації.
# Shown on the Copy button once the key is copied.
backup-key-copied = Скопійовано
backup-key-copied-status = { -brand-short-name } скопіював ключ синхронізації. Вставте ключ синхронізації в захищену нотатку в менеджері паролів.
backup-key-refused = { -brand-short-name } не може зберегти ключ синхронізації в теці синхронізації. Будь-хто, хто може відкрити теку синхронізації, зміг би прочитати ваші Workspace за допомогою ключа. Виберіть інше місце.
backup-key-warned = { -brand-short-name } зберіг ключ синхронізації. Файл лежить у тому самому хмарному обліковому записі, що й тека синхронізації. Будь-хто, хто потрапить до цього хмарного облікового запису, зміг би прочитати ваші Workspace. Менеджер паролів – безпечніше місце для ключа синхронізації.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Збережіть копію ключа синхронізації
backup-key-body = Ключ синхронізації відмикає ваші синхронізовані Workspace. Ключ синхронізації є лише на ваших пристроях. Зберігайте копію в надійному місці.
# The button that copies the sync key.
backup-key-copy = Копіювати
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Зберігайте ключ синхронізації в менеджері паролів
backup-key-step-copy = Натисніть “Копіювати”.
backup-key-step-note = У 1Password, Bitwarden, “Паролях” Apple чи іншому менеджері паролів створіть захищену нотатку з назвою “Ключ синхронізації { -brand-short-name }”. Вставте код у нотатку.
backup-key-step-restore = Якщо ви втратите всі пристрої, налаштуйте { -brand-short-name } на новому пристрої. Виберіть теку синхронізації, потім “Відновити з резервної копії”.
backup-key-other-ways = Ключ синхронізації також можна зберегти у файл або надрукувати. Ніколи не тримайте ключ синхронізації в теці синхронізації.
backup-key-print = Друкувати…
backup-key-save = Зберегти у файл…
backup-key-done = Готово
