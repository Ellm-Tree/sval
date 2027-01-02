# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Importing from another browser: the list of browsers found, what each
### one brings, the hand-off of saved passwords, and the import's result.
### The same list shows in first run's import step.

## The list of browsers found
## Variables:
##   $count (Number) - How many browsers were found.
##   $name (String) - A file's name, such as "bookmarks.html".

import-looking = Пошук інших браузерів…
import-none-found = На цьому пристрої не знайдено інших браузерів.
# The name of the list of browsers.
import-sources-label = Браузери
# Said to a screen reader once the list is ready.
import-found =
    { $count ->
        [one] Знайдено { $count } браузер, з якого можна імпортувати.
        [few] Знайдено { $count } браузери, з яких можна імпортувати.
        [many] Знайдено { $count } браузерів, з яких можна імпортувати.
       *[other] Знайдено { $count } браузерів, з яких можна імпортувати.
    }
import-add-file = Імпортувати файл закладок…
# "Export" is a command in the other browser.
import-add-file-hint = Щоб отримати файл закладок, відкрийте менеджер закладок іншого браузера і виберіть “Експортувати”.
# The title of the window that picks a bookmarks file.
import-pick-file-title = Імпортувати файл закладок
# A kind of file to pick: the file Arc, another browser, exports.
import-pick-file-arc = Експорт Arc
import-could-not-read = Не вдалося прочитати { $name }.

## Two words the import explains, each with its meaning beside it

import-term-workspaces = Workspace
import-term-workspaces-meaning = Набори вкладок, наприклад один для роботи, а інший для дому.
import-term-favorites = Обране
import-term-favorites-meaning = Посилання, які можна відкрити з будь-якого Workspace.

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
import-row-hide-details = Приховати подробиці: { $title }
import-row-show-details = Показати подробиці: { $title }
# "System Settings", "Privacy & Security" and "Full Disk Access" are macOS's
# own labels.
import-row-needs-access = Щоб імпортувати з { $browser }, дозвольте { -brand-short-name } у розділі Системні параметри › Приватність і Безпека › Повний доступ до диска.
import-row-open-system-settings = Відкрити Системні параметри
import-row-unreadable-file = Не вдалося прочитати цей файл.
import-row-unreadable-browser = Не вдалося прочитати цей браузер.
import-row-quit-first = Неможливо прочитати { $browser }, поки { $browser } відкрито. Закрийте { $browser } і повторіть спробу.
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
    { $windows } Workspace, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }
import-summary-workspaces-bookmarks =
    { $windows } Workspace, { $tabs ->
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
    { $windows } Space, { $tabs ->
        [one] { $tabs } вкладка
        [few] { $tabs } вкладки
        [many] { $tabs } вкладок
       *[other] { $tabs } вкладок
    }
import-summary-spaces-bookmarks =
    { $windows } Space, { $tabs ->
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
import-summary-nothing = Немає що імпортувати
# The browser keeps its open tabs in a form { -brand-short-name } can't read.
import-summary-encrypted =
    { $bookmarks ->
        [one] { $bookmarks } закладка. Відкриті вкладки зашифровано.
        [few] { $bookmarks } закладки. Відкриті вкладки зашифровано.
        [many] { $bookmarks } закладок. Відкриті вкладки зашифровано.
       *[other] { $bookmarks } закладок. Відкриті вкладки зашифровано.
    }
# Added to the line when some of the browser's profiles could not be read.
import-summary-unread =
    { $count ->
        [one] { $summary }. Не вдалося прочитати { $count } профіль.
        [few] { $summary }. Не вдалося прочитати { $count } профілі.
        [many] { $summary }. Не вдалося прочитати { $count } профілів.
       *[other] { $summary }. Не вдалося прочитати { $count } профілів.
    }
# Added to the line when the browser must be quit before it can be read.
import-summary-held = { $summary }. Закрийте { $browser } і повторіть спробу.
# Both of the above.
import-summary-unread-held =
    { $count ->
        [one] { $summary }. Не вдалося прочитати { $count } профіль. Закрийте { $browser } і повторіть спробу.
        [few] { $summary }. Не вдалося прочитати { $count } профілі. Закрийте { $browser } і повторіть спробу.
        [many] { $summary }. Не вдалося прочитати { $count } профілів. Закрийте { $browser } і повторіть спробу.
       *[other] { $summary }. Не вдалося прочитати { $count } профілів. Закрийте { $browser } і повторіть спробу.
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

import-folded-one = “{ $name }”
import-folded-no-workspace = Без Workspace
import-folded-no-space = Без Space
import-folded-workspaces = { $kept } з { $total } Workspace
import-folded-spaces = { $kept } з { $total } Space
import-folded-bookmarks-favorites = Закладки в обране
import-folded-bookmarks-favorites-later = закладки в обране
import-folded-bookmarks-workspace = Закладки у “{ $name }”
import-folded-bookmarks-workspace-later = закладки у “{ $name }”
import-folded-no-bookmarks = Без закладок
import-folded-no-bookmarks-later = без закладок
import-folded-history = Історія
import-folded-history-later = історія
import-folded-no-history = Без історії
import-folded-no-history-later = без історії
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
import-encrypted-note = { $browser } зберігає відкриті вкладки зашифрованими, тому ці вкладки не імпортуються. Щоб перенести відкриті вкладки, у { $browser } виберіть “Додати всі вкладки до закладок…”, а потім імпортуйте ту теку у Workspace.
# The heading over the list of Workspaces to import.
import-windows-title = Workspace
import-windows-title-spaces = Кожен Space стає окремим Workspace
import-isolated-hint = Ізольовані Workspace мають власні входи на сайти. Сайт в одному з них не знає, що ви увійшли на той самий сайт в іншому.
# A switch on each Workspace's line.
import-isolated = Ізольовано
import-isolated-title = Ізольовано: сайти тут не бачать входів з інших Workspace
# The names of the field that holds a Workspace's name.
import-window-name-label = Назва Workspace для Workspace { $number } з { $source }
import-window-name-label-space = Назва Workspace для Space { $number } з { $source }
# The name of the checkbox that chooses a Workspace.
import-window-tick = Імпортувати “{ $name }”
# The names { -brand-short-name } gives a window or Workspace that has none.
import-window-default-name = { $browser }, вікно { $number }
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
        [one] { $groups } група
        [few] { $groups } групи
        [many] { $groups } груп
       *[other] { $groups } груп
    }
import-window-tabs-folders =
    { $count ->
        [one] { $count } вкладка
        [few] { $count } вкладки
        [many] { $count } вкладок
       *[other] { $count } вкладок
    }, { $groups ->
        [one] { $groups } тека
        [few] { $groups } теки
        [many] { $groups } тек
       *[other] { $groups } тек
    }
import-history = Також імпортувати історію з { $browser }
# "Archive" puts a tab away once the tab has gone unused for a time.
import-archive = Архівувати вкладки, якими ви не користуєтеся, як це робив { $browser }
# The name of the list of times beside import-archive.
import-archive-after = Архівувати вкладки, якими не користувалися

## A Workspace's tabs, shown before they are imported
## Variables:
##   $path (String) - A group's or folder's name, with the folders it is in.
##   $count (Number) - How many tabs.

# The names of the lists of a Workspace's groups or folders.
import-preview-groups = Групи
import-preview-folders = Теки
import-preview-picked =
    { $count ->
        [one] { $path } · { $count } вкладка
        [few] { $path } · { $count } вкладки
        [many] { $path } · { $count } вкладок
       *[other] { $path } · { $count } вкладок
    }
# The heading over the tabs that are in no group or folder.
import-preview-loose-group = Поза групами · { $count }
import-preview-loose-folder = Поза теками · { $count }
import-preview-pick-group = Виберіть групу, щоб побачити її вкладки.
import-preview-pick-folder = Виберіть теку, щоб побачити її вкладки.
# Ends a list that shows only its first few tabs.
import-preview-more = і ще { $count }

## Where a browser's bookmarks go
## Variables:
##   $browser (String) - The browser's name.
##   $count (Number) - How many bookmarks.

import-bookmarks-legend =
    { $count ->
        [one] Виберіть, як імпортувати { $count } закладку з { $browser }:
        [few] Виберіть, як імпортувати { $count } закладки з { $browser }:
        [many] Виберіть, як імпортувати { $count } закладок з { $browser }:
       *[other] Виберіть, як імпортувати { $count } закладок з { $browser }:
    }
import-bookmarks-legend-file =
    { $count ->
        [one] Виберіть, як імпортувати { $count } закладку з файлу:
        [few] Виберіть, як імпортувати { $count } закладки з файлу:
        [many] Виберіть, як імпортувати { $count } закладок із файлу:
       *[other] Виберіть, як імпортувати { $count } закладок із файлу:
    }
import-bookmarks-favorites = В обране
import-bookmarks-workspace = У Workspace
import-bookmarks-none = Не імпортувати
# The name of the field that names the Workspace the bookmarks go into.
import-bookmarks-name-label = Назва Workspace для закладок з { $browser }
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

import-logins-none-title = Немає збережених паролів для перенесення
import-logins-none-sub =
    { $noneCount ->
        [one] { $noneNames } не має збережених паролів.
       *[other] { $noneNames } не мають збережених паролів.
    }
import-logins-title = Перенесіть паролі до свого менеджера паролів
import-logins-sub = { -brand-short-name } не імпортує паролі.
import-logins-sub-have =
    { -brand-short-name } не імпортує паролі. { $count ->
        [one] { $names } має збережені паролі.
       *[other] { $names } мають збережені паролі.
    }
import-logins-sub-none =
    { -brand-short-name } не імпортує паролі. { $noneCount ->
        [one] { $noneNames } не має збережених паролів.
       *[other] { $noneNames } не мають збережених паролів.
    }
import-logins-sub-have-none =
    { -brand-short-name } не імпортує паролі. { $count ->
        [one] { $names } має збережені паролі.
       *[other] { $names } мають збережені паролі.
    } { $noneCount ->
        [one] { $noneNames } не має збережених паролів.
       *[other] { $noneNames } не мають збережених паролів.
    }
import-logins-hide-steps = Приховати кроки
import-logins-show-steps = Показати кроки
import-logins-step-export = Експортуйте паролі з { $names }
import-logins-step-import-into = Імпортуйте файл у { $manager }
import-logins-step-import = Імпортуйте файл у менеджер паролів, яким користуєтеся.
import-logins-step-delete = Видаліть експортований файл. Будь-хто, хто відкриє файл, зможе прочитати ваші паролі.

## A list of browsers' names inside a sentence, built one name at a time:
## "Arc and Chrome", "Arc, Chrome and Edge".
## Variables:
##   $list (String) - The names so far.
##   $name (String) - The next name.

# Adds a name that is not the last.
import-list-more = { $list }, { $name }
# Adds the last name.
import-list-last = { $list } і { $name }

## Where each browser exports its saved passwords, shown after the
## browser's name. Each is a path through that browser's own menus and
## pages: use the labels the browser shows in your language.

import-export-steps-chrome = ⋮ › Паролі й автозаповнення › Менеджер паролів Google › Налаштування › Експортувати паролі
import-export-steps-edge = ⋯ › Паролі › ⋯ › Експортувати паролі
import-export-steps-brave = Відкрийте brave://password-manager/settings, потім “Експортувати паролі”
import-export-steps-vivaldi = Відкрийте vivaldi://password-manager/settings, потім “Експортувати паролі”
import-export-steps-arc = Відкрийте arc://password-manager/settings, потім “Експортувати паролі”
import-export-steps-dia = Відкрийте chrome://password-manager/settings, потім “Експортувати паролі”
import-export-steps-safari = У програмі “Паролі”: Файл › Експортувати всі паролі у файл…
import-export-steps-firefox = ☰ › Паролі, потім ⋯ › Експорт паролів…
import-export-steps-zen = Відкрийте about:logins, потім ⋯ › Експорт паролів…

## The import as it runs, and its result
## Variables:
##   $workspaces, $favorites (Number) - How many of each arrived.
##   $browser (String) - The browser's name.

# Said to a screen reader after a browser's name, as its import goes.
import-progress-running = , імпортування
import-progress-done = , імпортовано
import-progress-failed = , не вдалося
# Buttons at the foot of the import.
import-start-browsing = Почати перегляд
import-close = Закрити
import-cancel = Скасувати
# The button that starts the import.
import-confirm = Імпортувати
import-done = Готово
# The dialog's title.
import-title = Імпорт з іншого браузера
# The name of the list of browsers being imported.
import-progress-list =
    .aria-label = Браузери
# The name of the bar that fills as the import goes.
import-progress-bar =
    .aria-label = Перебіг імпорту
# Shown with the card that Arc, another browser, gave its user, once the
# card has come across.
import-arc-card-note = Вітаємо в { -brand-short-name }! На знак пошани до Arc ваша картка Arc переїхала разом із вами, з кожним роком, який ви там провели. Сподіваємося, з { -brand-short-name } інтернет буде таким само приємним, як з Arc.
import-report-nothing = Немає нічого нового для імпорту.
import-report-workspaces = Імпортовано до { -brand-short-name }: { $workspaces } Workspace.
import-report-favorites =
    { $favorites ->
        [one] Імпортовано до { -brand-short-name }: { $favorites } елемент обраного.
        [few] Імпортовано до { -brand-short-name }: { $favorites } елементи обраного.
        [many] Імпортовано до { -brand-short-name }: { $favorites } елементів обраного.
       *[other] Імпортовано до { -brand-short-name }: { $favorites } елементів обраного.
    }
import-report-history = Вашу історію перегляду імпортовано до { -brand-short-name }.
import-report-workspaces-favorites =
    Імпортовано до { -brand-short-name }: { $workspaces } Workspace і { $favorites ->
        [one] { $favorites } елемент обраного
        [few] { $favorites } елементи обраного
        [many] { $favorites } елементів обраного
       *[other] { $favorites } елементів обраного
    }.
import-report-workspaces-history = Імпортовано до { -brand-short-name }: { $workspaces } Workspace і вашу історію перегляду.
import-report-favorites-history =
    { $favorites ->
        [one] Імпортовано до { -brand-short-name }: { $favorites } елемент обраного і вашу історію перегляду.
        [few] Імпортовано до { -brand-short-name }: { $favorites } елементи обраного і вашу історію перегляду.
        [many] Імпортовано до { -brand-short-name }: { $favorites } елементів обраного і вашу історію перегляду.
       *[other] Імпортовано до { -brand-short-name }: { $favorites } елементів обраного і вашу історію перегляду.
    }
import-report-all =
    Імпортовано до { -brand-short-name }: { $workspaces } Workspace, { $favorites ->
        [one] { $favorites } елемент обраного
        [few] { $favorites } елементи обраного
        [many] { $favorites } елементів обраного
       *[other] { $favorites } елементів обраного
    } і вашу історію перегляду.
import-failed-history = Не вдалося імпортувати історію з { $browser }.
import-failed-open = Не вдалося відкрити дані { $browser }. Експортуйте закладки з { $browser } як HTML-файл і імпортуйте цей файл.
import-failed-read = Не вдалося прочитати дані { $browser }. Експортуйте закладки з { $browser } як HTML-файл і імпортуйте цей файл.
import-try-again = Повторити спробу
import-bookmarks-file = Імпортувати файл закладок…
import-send-report = Надіслати звіт…

## Folders that hold a browser's bookmarks once they are in Favorites

import-folder-bookmarks-menu = Меню закладок
import-folder-other-bookmarks = Інші закладки
