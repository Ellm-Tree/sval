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
export-target-other = Другой браузер
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (все данные)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Безымянный Workspace
export-untitled-group = Безымянная группа
# The title of the window that picks where to save the file.
export-pick-title = Экспорт
# The names of the file, before its extension.
export-file-name = { -brand-short-name } для { $browser } { $day }
export-file-name-complete = Данные { -brand-short-name } { $day }
export-failed = Не удалось сохранить файл. Попробуйте другое место.
export-saved = Сохранено.
export-done = Готово
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Экспорт в другой браузер
export-lede = Каждый Workspace становится папкой закладок, а избранное попадает на панель избранного нового браузера.
export-targets-label = Браузер, на который вы переходите
export-choices-label = Что экспортировать
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Список Workspace
export-favorites = Избранное
export-history = Журнал
# Shown when export-target-complete is chosen.
export-complete-note = Файл содержит всё, что { -brand-short-name } хранит на этом устройстве, в расшифрованном виде, как обычный JSON: ваши Workspace, избранное, журнал и настройки. Ключей в файле нет.
export-cancel = Отмена
# The button that picks where to save the file.
export-confirm = Экспортировать…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = В Chrome выберите «Закладки и списки» › «Импортировать закладки и настройки», затем «HTML-файл с закладками» и укажите этот файл.
export-notice-edge = В Edge откройте «Параметры» › «Профили» › «Импорт данных браузера», выберите «HTML-файл избранного или закладок» и укажите этот файл.
export-notice-edge-open = Чтобы открыть Workspace как группу вкладок, щёлкните папку этого Workspace правой кнопкой мыши и выберите «Открыть все в новой группе вкладок». Чтобы сделать из Workspace рабочую область Edge, откройте папку в новом окне и выберите «Создать рабочую область».
export-notice-brave = В Brave выберите «Закладки» › «Импортировать закладки и настройки», затем «HTML-файл с закладками» и укажите этот файл.
export-notice-vivaldi = В Vivaldi выберите «Файл» › «Импорт из приложений или файлов», затем «HTML-файл с закладками» и укажите этот файл.
export-notice-opera = В Opera откройте «Настройки» › «Импорт закладок и настроек», выберите «HTML-файл с закладками» и укажите этот файл.
export-notice-arc = Arc импортирует данные только из другого браузера, поэтому сначала импортируйте этот файл в Chrome: «Закладки и списки» › «Импортировать закладки и настройки» › «HTML-файл с закладками». Затем в Arc импортируйте данные из Chrome.
export-notice-dia = Dia импортирует данные только из другого браузера, поэтому сначала импортируйте этот файл в Chrome: «Закладки и списки» › «Импортировать закладки и настройки» › «HTML-файл с закладками». Затем в Dia импортируйте данные из Chrome.
export-notice-firefox = В Firefox откройте «Настройки» › «Основные» › «Импорт данных», выберите «Закладки из HTML-файла» и укажите этот файл.
export-notice-zen = В Zen откройте «Настройки» › «Основные» › «Импорт данных», выберите «Закладки из HTML-файла» и укажите этот файл.
export-notice-safari = В Safari выберите «Файл» › «Импортировать данные просмотра из файла или папки» и укажите этот файл.
export-notice-safari-open = Чтобы открыть Workspace как группу вкладок, щёлкните папку этого Workspace, удерживая Control, и выберите «Открыть в новой группе вкладок».
export-notice-other = Импортируйте этот файл в настройках закладок вашего браузера, там, где предлагается HTML-файл с закладками.
export-notice-other-open = Каждый Workspace — это папка, а группы этого Workspace — папки внутри неё.
export-notice-complete = Этот файл содержит всё, что хранит { -brand-short-name }, в виде обычного JSON, с описанием в README.
export-notice-complete-keep = Этот файл не зашифрован, поэтому храните его там, куда есть доступ только у вас.
# For Chrome and Brave.
export-notice-open-tab-group = Чтобы открыть Workspace как группу вкладок, щёлкните папку этого Workspace правой кнопкой мыши и выберите «Открыть все в новой группе вкладок».
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Каждый Workspace — это папка с вкладками этого Workspace. Откройте папку, чтобы вернуть вкладки.
# For Arc and Dia.
export-notice-arrives-as-folder = Каждый Workspace переносится как папка с вкладками этого Workspace.
# For Firefox and Zen.
export-notice-firefox-places = Избранное попадает на панель закладок, а каждый Workspace становится папкой в разделе «Другие закладки».

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Сегодня в { $time }
backup-when-yesterday = Вчера в { $time }
backup-when-day = { $day }, { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, при запуске { -brand-short-name }
backup-label-before-delete = { $when }, перед удалением группы или Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspace
        [many] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }
backup-none-title = У { -brand-short-name } нет резервных копий для восстановления
backup-none-body = { -brand-short-name } создаёт резервную копию ваших Workspace раз в день.
backup-ok = OK
backup-restore-title = Восстановить ваши Workspace?
backup-restore-body = Ваши Workspace будут заменены выбранной резервной копией на всех устройствах. Сначала { -brand-short-name } создаст резервную копию нынешних Workspace, чтобы это можно было отменить.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } перезапустится с теми Workspace, которые хранит выбранная вами резервная копия.
# The label of the list of backups.
backup-choices-label = Резервная копия от
backup-restore = Восстановить
backup-failed-title = { -brand-short-name } не смог восстановить резервную копию
backup-failed-body = Ваши Workspace не изменились.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Отпечаток { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Сохранение ключа синхронизации
# The name of the saved file, before its extension.
backup-key-file-name = Ключ синхронизации { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Ключ синхронизации { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Ключ синхронизации открывает ваши синхронизированные Workspace в { -brand-short-name }. Ключ синхронизации есть только у ваших устройств. Храните ключ синхронизации в защищённой заметке в менеджере паролей. Никогда не храните ключ синхронизации в папке синхронизации. Если вы лишитесь всех устройств, настройте { -brand-short-name } на новом устройстве. Выберите «Я использую { -brand-short-name } на другом устройстве», затем папку синхронизации, затем «Восстановить из резервной копии». Вставьте код, указанный выше.
backup-key-save-failed = { -brand-short-name } не смог сохранить ключ синхронизации в выбранном месте. Выберите другое место или скопируйте ключ синхронизации.
# Shown on the Copy button once the key is copied.
backup-key-copied = Скопировано
backup-key-copied-status = { -brand-short-name } скопировал ключ синхронизации. Вставьте ключ синхронизации в защищённую заметку в менеджере паролей.
backup-key-refused = { -brand-short-name } не может сохранить ключ синхронизации в папке синхронизации. Любой, кто может открыть папку синхронизации, смог бы прочитать ваши Workspace с помощью ключа. Выберите другое место.
backup-key-warned = { -brand-short-name } сохранил ключ синхронизации. Файл находится в том же облачном аккаунте, что и папка синхронизации. Любой, кто проникнет в этот облачный аккаунт, сможет прочитать ваши Workspace. Менеджер паролей — более надёжное место для ключа синхронизации.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Сохраните копию ключа синхронизации
backup-key-body = Ключ синхронизации открывает ваши синхронизированные Workspace. Ключ синхронизации есть только у ваших устройств. Храните копию в надёжном месте.
# The button that copies the sync key.
backup-key-copy = Копировать
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Храните ключ синхронизации в менеджере паролей
backup-key-step-copy = Нажмите «Копировать».
backup-key-step-note = В 1Password, Bitwarden, «Паролях» Apple или другом менеджере паролей создайте защищённую заметку с названием «Ключ синхронизации { -brand-short-name }». Вставьте код в заметку.
backup-key-step-restore = Если вы лишитесь всех устройств, настройте { -brand-short-name } на новом устройстве. Выберите папку синхронизации, затем «Восстановить из резервной копии».
backup-key-other-ways = Ключ синхронизации также можно сохранить в файл или напечатать. Никогда не храните ключ синхронизации в папке синхронизации.
backup-key-print = Печать…
backup-key-save = Сохранить в файл…
backup-key-done = Готово
