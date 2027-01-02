# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Поиск других браузеров…
import-none-found = Других браузеров на этом устройстве не найдено.
# The name of the list of browsers.
import-sources-label = Браузеры
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Найден { $count } браузер, из которого можно импортировать.
        [few] Найдено { $count } браузера, из которых можно импортировать.
        [many] Найдено { $count } браузеров, из которых можно импортировать.
       *[other] Найдено { $count } браузеров, из которых можно импортировать.
    }
import-add-file = Импортировать файл закладок…
# "Export" is a command in the other browser.
import-add-file-hint = Чтобы получить файл закладок, откройте менеджер закладок другого браузера и выберите «Экспорт».
# The title of the window that picks a bookmarks file.
import-pick-file-title = Импорт файла закладок
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Экспорт из Arc
import-could-not-read = Не удалось прочитать { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = Наборы вкладок, например один для работы и один для дома.
import-term-favorites = Избранное
import-term-favorites-meaning = Ссылки, которые можно открыть из любого Workspace.

## A browser's row
## Variables:
##   $file (String) - A bookmarks file's name.
##   $title (String) - The row's name: a browser's, or a file's from
##     import-file-row-title.
##   $browser (String) - The browser's name, such as "Chrome".
##   $kind (String) - import-source-bookmarks-file.

# Stands where a browser's name would, for a bookmarks file.
import-source-bookmarks-file = Файл закладок
# The name of a bookmarks file's row.
import-file-row-title = { $kind } · { $file }
# The names of the button that shows or hides what a row imports.
import-row-hide-details = Скрыть подробности: { $title }
import-row-show-details = Показать подробности: { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Чтобы импортировать из { $browser }, разрешите доступ для { -brand-short-name } в разделе «Системные настройки» › «Конфиденциальность и безопасность» › «Доступ к диску».
import-row-open-system-settings = Открыть Системные настройки
import-row-unreadable-file = Не удалось прочитать этот файл.
import-row-unreadable-browser = Не удалось прочитать данные этого браузера.
import-row-quit-first = Нельзя прочитать данные { $browser }, пока { $browser } открыт. Закройте { $browser } и повторите попытку.
# Said to a screen reader once macOS lets { -brand-short-name } read a
# browser. $summary is the line under the row's name.
import-row-readable = { $title }: { $summary }

## The line under a browser's name, saying what the browser holds. A
## Space is what Arc, another browser, calls a Workspace.
## Variables:
##   $windows, $tabs, $bookmarks (Number) - How many of each.
##   $summary (String) - One of the lines above it in this group.
##   $count (Number) - How many profiles could not be read.
##   $browser (String) - The browser's name.

import-summary-workspaces =
    { $windows ->
        [one] { $windows } Workspace
        [few] { $windows } Workspace
        [many] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }
import-summary-workspaces-bookmarks =
    { $windows ->
        [one] { $windows } Workspace
        [few] { $windows } Workspace
        [many] { $windows } Workspace
       *[other] { $windows } Workspace
    }, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }, { $bookmarks ->
        [one] { $bookmarks } закладка
        [few] { $bookmarks } закладки
        [many] { $bookmarks } закладок
       *[other] { $bookmarks } закладок
    }
import-summary-spaces =
    { $windows ->
        [one] { $windows } Space
        [few] { $windows } Space
        [many] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }
import-summary-spaces-bookmarks =
    { $windows ->
        [one] { $windows } Space
        [few] { $windows } Space
        [many] { $windows } Space
       *[other] { $windows } Space
    }, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }, { $bookmarks ->
        [one] { $bookmarks } закладка
        [few] { $bookmarks } закладки
        [many] { $bookmarks } закладок
       *[other] { $bookmarks } закладок
    }
import-summary-bookmarks =
    { $bookmarks ->
        [one] { $bookmarks } закладка
        [few] { $bookmarks } закладки
        [many] { $bookmarks } закладок
       *[other] { $bookmarks } закладок
    }
import-summary-nothing = Нечего импортировать
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } закладка. Открытые вкладки зашифрованы.
        [few] { $bookmarks } закладки. Открытые вкладки зашифрованы.
        [many] { $bookmarks } закладок. Открытые вкладки зашифрованы.
       *[other] { $bookmarks } закладок. Открытые вкладки зашифрованы.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Не удалось прочитать { $count } профиль.
        [few] { $summary }. Не удалось прочитать { $count } профиля.
        [many] { $summary }. Не удалось прочитать { $count } профилей.
       *[other] { $summary }. Не удалось прочитать { $count } профилей.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Закройте { $browser } и повторите попытку.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Не удалось прочитать { $count } профиль. Закройте { $browser } и повторите попытку.
        [few] { $summary }. Не удалось прочитать { $count } профиля. Закройте { $browser } и повторите попытку.
        [many] { $summary }. Не удалось прочитать { $count } профилей. Закройте { $browser } и повторите попытку.
       *[other] { $summary }. Не удалось прочитать { $count } профилей. Закройте { $browser } и повторите попытку.
    }

## The line under the name of a browser whose details are hidden, saying
## what will be imported. The line lists up to three things: Workspaces,
## then bookmarks, then history. Each has one message for when it comes
## first in the line and one, ending in "-later", for when it follows
## another.
## Variables:
##   $name (String) - A Workspace's name.
##   $kept, $total (Number) - How many of the browser's Workspaces or
##     Spaces will be imported, and how many it has.
##   $first, $second, $third (String) - The things listed, in order.

import-folded-one = «{ $name }»
import-folded-no-workspace = Без Workspace
import-folded-no-space = Без Space
import-folded-workspaces = Workspace: { $kept } из { $total }
import-folded-spaces = Space: { $kept } из { $total }
import-folded-bookmarks-favorites = Закладки в избранное
import-folded-bookmarks-favorites-later = закладки в избранное
import-folded-bookmarks-workspace = Закладки в «{ $name }»
import-folded-bookmarks-workspace-later = закладки в «{ $name }»
import-folded-no-bookmarks = Без закладок
import-folded-no-bookmarks-later = без закладок
import-folded-history = Журнал
import-folded-history-later = журнал
import-folded-no-history = Без журнала
import-folded-no-history-later = без журнала
import-folded-two = { $first } · { $second }
import-folded-three = { $first } · { $second } · { $third }

## What a browser brings, shown under its row
## Variables:
##   $browser (String) - The browser's name, such as "Arc".
##   $source (String) - The row's name: a browser's, or a file's.
##   $number (Number) - The place of a Workspace or Space in the list.
##   $name (String) - The name typed for a Workspace.
##   $count (Number) - How many tabs, or bookmarks.
##   $groups (Number) - How many groups or folders of tabs.

# "Bookmark All Tabs…" is a command in the other browser.
import-encrypted-note = { $browser } хранит открытые вкладки в зашифрованном виде, поэтому эти вкладки не импортируются. Чтобы перенести открытые вкладки, в { $browser } выберите «Добавить все вкладки в закладки…», а затем импортируйте эту папку в Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = Каждый Space становится Workspace
import-isolated-hint = У изолированных Workspace свои входы на сайты. Сайт в одном Workspace не знает, что вы вошли на тот же сайт в другом.
# A switch on each Workspace's line.
import-isolated = Изолирован
import-isolated-title = Изолирован: сайты здесь не видят входов из других Workspace
# The names of the field that holds a Workspace's name.
import-window-name-label = Имя Workspace для Workspace { $number } из { $source }
import-window-name-label-space = Имя Workspace для Space { $number } из { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Импортировать «{ $name }»
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser }, окно { $number }
import-workspace-default-name = { $browser }, Workspace { $number }
import-window-tabs =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }
import-window-tabs-groups =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }, { $groups ->
        [one] { $groups } группа
        [few] { $groups } группы
        [many] { $groups } групп
       *[other] { $groups } групп
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }, { $groups ->
        [one] { $groups } папка
        [few] { $groups } папки
        [many] { $groups } папок
       *[other] { $groups } папок
    }
import-history = Также импортировать журнал из { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Архивировать вкладки, которыми вы не пользуетесь, как это делал { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Архивировать вкладки, не использовавшиеся

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Группы
import-preview-folders = Папки
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } вкладка
        [few] { $path } · { $count } вкладки
        [many] { $path } · { $count } вкладок
       *[other] { $path } · { $count } вкладок
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Вне групп · { $count }
import-preview-loose-folder = Вне папок · { $count }
import-preview-pick-group = Выберите группу, чтобы увидеть её вкладки.
import-preview-pick-folder = Выберите папку, чтобы увидеть её вкладки.
# Ends a list that shows only its first few tabs.
import-preview-more = и ещё { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Выберите, как импортировать { $count } закладку из { $browser }:
        [few] Выберите, как импортировать { $count } закладки из { $browser }:
        [many] Выберите, как импортировать { $count } закладок из { $browser }:
       *[other] Выберите, как импортировать { $count } закладок из { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Выберите, как импортировать { $count } закладку из файла:
        [few] Выберите, как импортировать { $count } закладки из файла:
        [many] Выберите, как импортировать { $count } закладок из файла:
       *[other] Выберите, как импортировать { $count } закладок из файла:
    }
import-bookmarks-favorites = В избранное
import-bookmarks-workspace = В Workspace
import-bookmarks-none = Не импортировать
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Имя Workspace для закладок из { $browser }
# The name that Workspace starts with.
import-bookmarks-default-name = Закладки { $browser }

## Saved passwords. { -brand-short-name } doesn't import them: the user
## exports them from the other browser and imports the file into a password
## manager.
## Variables:
##   $names (String) - The browsers that have saved passwords, as a list.
##   $count (Number) - How many browsers $names lists.
##   $noneNames (String) - The browsers that have none, as a list.
##   $noneCount (Number) - How many browsers $noneNames lists.
##   $manager (String) - A password manager's name, such as "1Password".

import-logins-none-title = Нет сохранённых паролей для переноса
import-logins-none-sub =
    { $noneCount ->
        [one] В { $noneNames } нет сохранённых паролей.
        [few] В { $noneNames } нет сохранённых паролей.
        [many] В { $noneNames } нет сохранённых паролей.
       *[other] В { $noneNames } нет сохранённых паролей.
    }
import-logins-title = Перенесите пароли в свой менеджер паролей
import-logins-sub = { -brand-short-name } не импортирует пароли.
import-logins-sub-have =
    { -brand-short-name } не импортирует пароли. { $count ->
        [one] В { $names } есть сохранённые пароли.
        [few] В { $names } есть сохранённые пароли.
        [many] В { $names } есть сохранённые пароли.
       *[other] В { $names } есть сохранённые пароли.
    }
import-logins-sub-none =
    { -brand-short-name } не импортирует пароли. { $noneCount ->
        [one] В { $noneNames } нет сохранённых паролей.
        [few] В { $noneNames } нет сохранённых паролей.
        [many] В { $noneNames } нет сохранённых паролей.
       *[other] В { $noneNames } нет сохранённых паролей.
    }
import-logins-sub-have-none =
    { -brand-short-name } не импортирует пароли. { $count ->
        [one] В { $names } есть сохранённые пароли.
        [few] В { $names } есть сохранённые пароли.
        [many] В { $names } есть сохранённые пароли.
       *[other] В { $names } есть сохранённые пароли.
    } { $noneCount ->
        [one] В { $noneNames } нет сохранённых паролей.
        [few] В { $noneNames } нет сохранённых паролей.
        [many] В { $noneNames } нет сохранённых паролей.
       *[other] В { $noneNames } нет сохранённых паролей.
    }
import-logins-hide-steps = Скрыть шаги
import-logins-show-steps = Показать шаги
import-logins-step-export = Экспортируйте пароли из { $names }
import-logins-step-import-into = Импортируйте файл в { $manager }
import-logins-step-import = Импортируйте файл в менеджер паролей, которым пользуетесь.
import-logins-step-delete = Удалите экспортированный файл. Любой, кто откроет этот файл, сможет прочитать ваши пароли.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } и { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › «Пароли и автозаполнение» › «Google Менеджер паролей» › «Настройки» › «Экспорт паролей»
import-export-steps-edge = ⋯ › «Пароли» › ⋯ › «Экспорт паролей»
import-export-steps-brave = Откройте brave://password-manager/settings, затем «Экспорт паролей»
import-export-steps-vivaldi = Откройте vivaldi://password-manager/settings, затем «Экспорт паролей»
import-export-steps-arc = Откройте arc://password-manager/settings, затем «Export passwords»
import-export-steps-dia = Откройте chrome://password-manager/settings, затем «Export passwords»
import-export-steps-safari = В приложении «Пароли»: «Файл» › «Экспортировать все пароли в файл…»
import-export-steps-firefox = ☰ › «Пароли», затем ⋯ › «Экспорт паролей…»
import-export-steps-zen = Откройте about:logins, затем ⋯ › «Экспорт паролей…»

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , идёт импорт
import-progress-done = , импортировано
import-progress-failed = , ошибка
# Buttons at the foot of the import.
import-start-browsing = Начать работу
import-close = Закрыть
import-cancel = Отмена
# The button that starts the import.
import-confirm = Импортировать
import-done = Готово
# The dialog's title.
import-title = Импорт из другого браузера
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Браузеры
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Ход импорта
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Добро пожаловать в { -brand-short-name }! В знак уважения к Arc ваша карточка Arc перенесена вместе с вами, со всеми годами, которые вы там провели. Надеемся, с { -brand-short-name } в Интернете будет так же приятно, как было с Arc.
import-report-nothing = Ничего нового для импорта нет.
import-report-workspaces =
    { $workspaces ->
        [one] В { -brand-short-name } импортирован { $workspaces } Workspace.
        [few] В { -brand-short-name } импортировано { $workspaces } Workspace.
        [many] В { -brand-short-name } импортировано { $workspaces } Workspace.
       *[other] В { -brand-short-name } импортировано { $workspaces } Workspace.
    }
import-report-favorites =
    { $favorites ->
        [one] В { -brand-short-name } импортирован { $favorites } элемент избранного.
        [few] В { -brand-short-name } импортировано { $favorites } элемента избранного.
        [many] В { -brand-short-name } импортировано { $favorites } элементов избранного.
       *[other] В { -brand-short-name } импортировано { $favorites } элементов избранного.
    }
import-report-history = В { -brand-short-name } импортирован ваш журнал посещений.
import-report-workspaces-favorites =
    В { -brand-short-name } импортировано: { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspace
        [many] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    } и { $favorites ->
        [one] { $favorites } элемент избранного
        [few] { $favorites } элемента избранного
        [many] { $favorites } элементов избранного
       *[other] { $favorites } элементов избранного
    }.
import-report-workspaces-history =
    { $workspaces ->
        [one] В { -brand-short-name } импортированы { $workspaces } Workspace и ваш журнал посещений.
        [few] В { -brand-short-name } импортированы { $workspaces } Workspace и ваш журнал посещений.
        [many] В { -brand-short-name } импортированы { $workspaces } Workspace и ваш журнал посещений.
       *[other] В { -brand-short-name } импортированы { $workspaces } Workspace и ваш журнал посещений.
    }
import-report-favorites-history =
    { $favorites ->
        [one] В { -brand-short-name } импортированы { $favorites } элемент избранного и ваш журнал посещений.
        [few] В { -brand-short-name } импортированы { $favorites } элемента избранного и ваш журнал посещений.
        [many] В { -brand-short-name } импортированы { $favorites } элементов избранного и ваш журнал посещений.
       *[other] В { -brand-short-name } импортированы { $favorites } элементов избранного и ваш журнал посещений.
    }
import-report-all =
    В { -brand-short-name } импортировано: { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspace
        [many] { $workspaces } Workspace
       *[other] { $workspaces } Workspace
    }, { $favorites ->
        [one] { $favorites } элемент избранного
        [few] { $favorites } элемента избранного
        [many] { $favorites } элементов избранного
       *[other] { $favorites } элементов избранного
    } и ваш журнал посещений.
import-failed-history = Не удалось импортировать журнал из { $browser }.
import-failed-open = Не удалось открыть данные { $browser }. Экспортируйте закладки из { $browser } в HTML-файл и импортируйте этот файл.
import-failed-read = Не удалось прочитать данные { $browser }. Экспортируйте закладки из { $browser } в HTML-файл и импортируйте этот файл.
import-try-again = Попробовать снова
import-bookmarks-file = Импортировать файл закладок…
import-send-report = Отправить отчёт…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Меню закладок
import-folder-other-bookmarks = Другие закладки
