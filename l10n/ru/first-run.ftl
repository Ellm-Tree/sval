# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Добро пожаловать в { -brand-short-name }
first-run-back = Назад
first-run-later = Пропустить настройку
first-run-quit = Выйти из { -brand-short-name }
first-run-continue = Продолжить
first-run-start-browsing = Начать работу
first-run-try-again = Попробовать снова
first-run-cancel = Отмена
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Ход настройки
# "Continue" is the label of first-run-continue.
first-run-step-failed = Что-то пошло не так. Нажмите «Продолжить», чтобы повторить попытку.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Язык
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Ход загрузки
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } не смог загрузить язык «{ $language }».

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Добро пожаловать в { -brand-short-name }
first-run-intro-welcome-body = Вот краткий обзор того, как устроен { -brand-short-name }.
first-run-intro-workspaces-heading = Ваши вкладки живут в Workspace
first-run-intro-workspaces-body = Workspace содержит вкладки и группы для того, чем вы сейчас заняты. Переходите между своими Workspace с помощью переключателя над вкладками. Показывайте вкладки рядом друг с другом с помощью Split.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Нажмите { $keys }, чтобы открыть Launcher
first-run-intro-launcher-body = Начните вводить текст, чтобы искать в Интернете, перейти к любой открытой вкладке в любом Workspace или выполнить команду. Для поиска по конкретным сайтам используйте сокращения с @.
first-run-intro-data-heading = Ваши данные остаются вашими
first-run-intro-data-body = { -brand-short-name } блокирует способы, которыми компании следят за вами. Ваши вкладки синхронизируются через хранилище, которым управляете вы, и { -brand-short-name } не собирает личных данных. ИИ-ассистент на этом устройстве может использовать { -brand-short-name }, только если вы этого хотите, иначе ИИ можно полностью отключить.
first-run-intro-next = Далее
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Начать
first-run-intro-skip = Пропустить

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Новая вкладка
first-run-scene-work-name = Работа
first-run-scene-work-tab-roadmap = План на квартал
first-run-scene-work-tab-inbox = Входящие
# Two tabs shown side by side.
first-run-scene-work-split-review = Обзор дизайна
first-run-scene-work-split-spec = Черновик ТЗ
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Запуск
first-run-scene-work-group-tab-press = Пресс-кит
first-run-scene-work-group-tab-status = Страница статуса
first-run-scene-home-name = Дом
first-run-scene-home-tab-groceries = Продукты
first-run-scene-home-tab-bill = Счёт за свет
first-run-scene-home-tab-recipes = Рецепты на ужин
first-run-scene-home-group-name = Дача
first-run-scene-home-group-tab-seeds = Заказ семян
first-run-scene-home-group-tab-tomato = Уход за томатами
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Поездка в Лиссабон
first-run-scene-trip-tab-flights = Авиабилеты
first-run-scene-trip-tab-apartment = Квартира в Алфаме
first-run-scene-trip-tab-tram = Трамвай 28: расписание
first-run-scene-trip-group-name = Еда
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = лиссабон
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = лисс
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Лиссабон: квартира в Алфаме
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Трамвай 28 · Лиссабон, трамваи
first-run-scene-launcher-suggestion-weather = лиссабон погода в мае
first-run-scene-launcher-suggestion-train = лиссабон порту поезд
# What the picture types to search a map site.
first-run-scene-launcher-site-query = алфама

## The first step's question

first-run-question-heading = Вы впервые пользуетесь { -brand-short-name }?
first-run-question-new = Я впервые пользуюсь { -brand-short-name }
first-run-question-new-detail = Настроить { -brand-short-name } на этом устройстве.
first-run-question-join = Я использую { -brand-short-name } на другом устройстве
first-run-question-join-detail = Перенести ваши Workspace на это устройство.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Выберите папку, с которой синхронизируется ваше другое устройство
first-run-join-folder-body = { -brand-short-name } ищет ваши Workspace в этой папке.
first-run-choose-folder = Выбрать папку…
first-run-connect-smb = Подключиться к серверу SMB…
first-run-connect-webdav = Подключиться к серверу WebDAV…
first-run-connect-cloud = Подключиться к { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Настройка синхронизации через { $where }…
first-run-connecting = Подключение к { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Подключено к { $where }
first-run-folder-chosen = Папка выбрана
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Изменить
first-run-choose-another = Выбрать другую папку
first-run-send-report = Отправить отчёт…
first-run-start-new-instead = Начать с нуля
first-run-start-syncing-here = Начать синхронизацию здесь
first-run-folder-empty = С этой папкой не синхронизируется ни одно другое устройство.
first-run-folder-empty-icloud = С этой папкой не синхронизируется ни одно другое устройство. Если вы только что настроили iCloud Drive на этом устройстве, ваши файлы, возможно, ещё загружаются.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Подключение к серверу WebDAV
first-run-nextcloud-heading = Подключение к Nextcloud
first-run-smb-heading = Подключение к серверу SMB
first-run-smb-host = Адрес сервера
# The name of a shared folder on the server.
first-run-smb-share = Общая папка
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Shared
first-run-smb-user = Имя пользователя
first-run-smb-password = Пароль
first-run-smb-connect = Подключиться
first-run-smb-choose = Выберите папку на { $host }
first-run-smb-not-kept = { -brand-short-name } не смог сохранить пароль, поэтому { -brand-short-name } не стал использовать эту папку.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Выберите папку в { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Назад
first-run-cloud-new-folder = Новая папка…
first-run-cloud-folder-name = Имя папки
first-run-cloud-create = Создать
first-run-cloud-use = Использовать эту папку
first-run-cloud-loading = Загрузка…
first-run-cloud-creating = Создание папки «{ $name }»…
first-run-cloud-setting-up = Настройка вашего хранилища { $name }…
first-run-cloud-empty = Нет папок
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Папок пока нет. { -brand-short-name } видит в вашем Google Drive только те папки, которые создал сам.
first-run-cloud-sign-in-failed = { -brand-short-name } не смог войти в { $name }.
first-run-cloud-not-kept = { -brand-short-name } не смог сохранить данные для входа в { $name }, поэтому { -brand-short-name } не стал использовать эту папку.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Введите код с другого вашего устройства
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = На другом вашем устройстве перейдите в «Настройки» › «Синхронизация и устройства» › «Ваши устройства» и выберите «Добавить устройство…», чтобы показать код.
first-run-code-label = Код
first-run-code-wrong = Этот код не подошёл. Проверьте код на другом вашем устройстве и введите код снова.
first-run-waiting-for-service = Ожидание синхронизации { $service } с другим вашим устройством…
first-run-waiting = Ожидание другого вашего устройства…
first-run-waiting-note-service = Это может занять несколько минут. Другое ваше устройство тоже должно сохранять данные в папку { $folder }.
first-run-waiting-note = Другое ваше устройство тоже должно сохранять данные в папку { $folder }.
first-run-use-backup = Восстановить из резервной копии
first-run-join-backup-heading = Введите резервный ключ
first-run-join-backup-body = { -brand-short-name } показал вам этот ключ при настройке синхронизации. Поищите ключ в менеджере паролей, в сохранённом файле или в распечатке.
first-run-backup-label = Резервный ключ
first-run-adopting = Открываем ваши вкладки и настройки…
first-run-joined = Ваши вкладки и настройки на месте.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Этой папки больше нет. Если папка находится на сетевом диске или USB-накопителе, подключите диск снова.
first-run-problem-denied = У { -brand-short-name } нет разрешения менять файлы в этой папке.
first-run-problem-offline = { -brand-short-name } не может прочитать папку. Если папка находится на сетевом диске, проверьте подключение к сети.
first-run-problem-too-large = { -brand-short-name } не может открыть файл в этой папке, потому что файл слишком велик.
first-run-problem-bug = { -brand-short-name } не может открыть ваши вкладки и настройки. Это ошибка в { -brand-short-name }. Отправьте отчёт, чтобы ошибку можно было исправить.

## Importing from another browser

first-run-import-heading = Перенесите данные из другого браузера
first-run-import-body = Ваши открытые вкладки попадут в Workspace. Каждый профиль или Space становится Workspace в { -brand-short-name }. Ваши закладки попадут в меню «Избранное» { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Ваша карточка Arc тоже переносится, вместе с годами, проведёнными в Arc. Карточку можно будет посмотреть, когда настройка закончится.

## The first Workspace

first-run-workspace-heading = Назовите свой первый Workspace
first-run-workspace-body = Workspace содержит вкладки и группы для того, чем вы сейчас заняты.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Основной Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Эмодзи

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Выберите поисковую систему
first-run-search-join-body = На другом вашем устройстве используется { $engine }, поэтому { -brand-short-name } и здесь выбрал { $engine } по умолчанию.
first-run-search-detail-ddg = Не следит за вами. Реклама подбирается только по вашему запросу.
first-run-search-detail-startpage = Результаты Google, но без слежки со стороны Google.
first-run-search-detail-brave = Собственные результаты Brave. Не составляет ваш профиль.
first-run-search-detail-kagi = Платная, без рекламы. Сайты можно поднимать и опускать в результатах.
first-run-search-detail-google = Больше всего результатов. Следит за вами, чтобы показывать рекламу.
first-run-search-detail-bing = Поиск от Microsoft. Следит за вами, чтобы показывать рекламу.
first-run-search-detail-ecosia = Тратит прибыль на посадку деревьев.
first-run-search-detail-qwant = Работает в Европе. Не хранит историю ваших запросов.
first-run-search-detail-perplexity = Ответы ИИ со ссылками на источники.
first-run-search-detail-wikipedia = Ищет только в Википедии.
first-run-search-kagi = Для Kagi нужен аккаунт.
first-run-search-kagi-sign-in = Войти в Kagi
first-run-search-kagi-open = Открылось новое окно. Войдите в Kagi в этом окне.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Открыть снова
first-run-search-kagi-signed-in = Вход в Kagi выполнен.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Войдите в Kagi или зарегистрируйтесь. Это окно закроется само, когда вы закончите.

## How much to block

first-run-privacy-heading = Сколько должен блокировать { -brand-short-name }?
first-run-privacy-off = Без блокировки
first-run-privacy-off-detail = Сайты загружают всю рекламу и все трекеры, какие запрашивают.
first-run-privacy-balanced = Сбалансированная блокировка
first-run-privacy-balanced-detail = Блокирует рекламу и трекеры. Большинство сайтов работает как обычно.
first-run-privacy-strict = Строгая блокировка
first-run-privacy-strict-detail = Блокирует также окна с запросом кук, кнопки соцсетей и трекеры в ссылках. Некоторые сайты могут работать неправильно.
first-run-privacy-always-on = Что бы вы ни выбрали, { -brand-short-name } по-прежнему будет предупреждать вас о мошеннических и вредоносных сайтах.

## The password manager

first-run-password-manager-heading = Каким менеджером паролей вы пользуетесь?
first-run-password-manager-body = { -brand-short-name } не хранит ваши пароли. Выберите свой менеджер паролей, и { -brand-short-name } установит расширение этого менеджера паролей.
# The last choice, after the password managers' names.
first-run-password-manager-none = Никаким из этих
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Расширения для паролей не установлены. Выбрать менеджер паролей можно позже в разделе «Настройки» › «Пароли» › «Менеджер паролей».

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Ещё несколько настроек
first-run-more-body = Изменить эти настройки можно позже в «Настройках».
first-run-more-on = Включено
first-run-more-off = Отключено
first-run-more-panel-side-title = Панель Workspace
first-run-more-panel-side-text = Выберите, с какой стороны окна находится панель Workspace.
first-run-more-panel-side-left = Слева
first-run-more-panel-side-right = Справа
first-run-more-toolbar-title = Адресная строка
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Выберите, где находится адресная строка. В режиме Zero-G адресная строка парит над страницей, а панель Workspace скрыта.
# The address bar goes above the page.
first-run-more-toolbar-above = Сверху
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = В панели
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = ИИ-ассистенты
first-run-more-agents-text = Разрешить ИИ-ассистентам на этом устройстве использовать { -brand-short-name }. Каждого ассистента вы всё равно сначала одобряете сами.
# A checkbox under the AI assistants setting.
first-run-more-tools = Разрешить сайтам предлагать инструменты ИИ-ассистентам
first-run-more-tools-detail = Сайт может предлагать агентам инструменты, например поиск по магазину или сравнение товаров. Каждый сайт вы сначала одобряете сами.
first-run-more-default-browser-title = Браузер по умолчанию
first-run-more-default-browser-text = Сделать { -brand-short-name } вашим браузером по умолчанию.
first-run-more-default-browser-yes = Да
first-run-more-default-browser-no = Нет
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Синхронизировать ваши Workspace напрямую с другими вашими устройствами, чтобы изменения доходили за несколько секунд — в одной сети или в частной сети, такой как Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Добро пожаловать, { $title }.
first-run-welcome-card = Добро пожаловать в { -brand-short-name }! Это ваша карточка { -brand-short-name } — памятный сувенир в честь знакомства с { -brand-short-name }. Надеемся, карточка { -brand-short-name } вам понравится. Пожалуйста, поделитесь отзывом, если он у вас есть.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Добро пожаловать в { -brand-short-name }! Это ваша карточка { -brand-short-name } — памятный сувенир в честь знакомства с { -brand-short-name }. Вы раньше пользовались Arc, поэтому мы перенесли данные вашей карточки Arc. Надеемся, карточка { -brand-short-name } вам понравится. Пожалуйста, поделитесь отзывом, если он у вас есть.
first-run-welcome-sync-new = Пока что ваши вкладки хранятся только на этом устройстве.
first-run-welcome-sync-join = Ваши Workspace синхронизируются с другим вашим устройством через выбранную вами папку.
first-run-welcome-sync-here = Ваши Workspace синхронизируются через выбранную вами папку.
first-run-welcome-set-up-sync = Настроить синхронизацию
first-run-welcome-importing = { -brand-short-name } переносит ваши данные из { $browser }.
first-run-welcome-imported = { -brand-short-name } перенёс ваши данные из { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Выберите папку, общую для ваших устройств

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Карточка { -brand-short-name }
first-run-card-saved = Сохранено в папку загрузок под именем { $file }.
first-run-card-save-failed = Не удалось сохранить изображение.
# The dialog's title.
first-run-card-dialog-title = Ваша карточка { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = В Arc с
first-run-card-fact-sval = В { -brand-short-name } с
first-run-card-fact-next = Следующая звезда
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = Открытые вкладки
first-run-card-stat-favorites = Избранное
first-run-card-stat-pins = Пины
first-run-card-stat-devices = Синхронизировавшиеся устройства
first-run-card-stat-rules = Правила в «Моих фильтрах»
first-run-card-stat-blocked = Трекеры и реклама, заблокированные на этом устройстве
# The button that saves the card's picture.
first-run-card-save = Сохранить изображение
first-run-card-done = Готово

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = Сервер { $host } не принял введённые вами имя пользователя и пароль.
first-run-remote-cloud-sign-in = { $name } не принимает данные для входа { -brand-short-name }.
first-run-remote-smb-denied-folder = Сервер { $host } принял имя пользователя и пароль, но у этого аккаунта нет доступа к выбранной вами папке.
first-run-remote-smb-denied-share = Сервер { $host } принял имя пользователя и пароль, но у этого аккаунта нет доступа к указанной вами общей папке.
first-run-remote-cloud-denied = Ваш аккаунт { $name } не позволяет { -brand-short-name } открыть выбранную вами папку.
first-run-remote-smb-gone-folder = { -brand-short-name } не может найти выбранную вами папку на { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } не может найти указанную вами общую папку на { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } не может найти выбранную вами папку в вашем хранилище { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } не может найти хранилище в вашем аккаунте { $name }. Откройте { $name } во вкладке браузера, чтобы настроить хранилище, и повторите попытку.
first-run-remote-cloud-refused = { -brand-short-name } не смог открыть ваше хранилище { $name }: сервис { $name } вернул ошибку { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } не смог открыть ваше хранилище { $name }: { -brand-short-name } не смог прочитать ответ сервиса { $name }.
first-run-remote-cloud-setting-up = { $name } ещё настраивает ваше хранилище. Повторите попытку через несколько минут.
first-run-remote-smb-unreachable = { -brand-short-name } не может связаться с { $host }. Проверьте адрес сервера и убедитесь, что это устройство находится в одной сети с сервером.
first-run-remote-cloud-unreachable = { -brand-short-name } не может связаться с { $name }. Проверьте подключение к Интернету.
first-run-remote-webdav-sign-in = Сервер { $host } не принял введённые вами имя пользователя и пароль.
first-run-remote-webdav-denied = { $name } не позволяет { -brand-short-name } открыть эту папку.
first-run-remote-webdav-gone = { -brand-short-name } не может найти папку WebDAV по адресу { $host }. Проверьте адрес сервера.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } не может найти папку «{ $folder }» на { $name }.
first-run-remote-webdav-not-webdav = Сервер { $host } не предлагает WebDAV по введённому вами адресу. Проверьте адрес сервера.
first-run-remote-webdav-certificate = Это устройство не доверяет сертификату, который использует { $host }.
first-run-remote-webdav-refused = { -brand-short-name } не смог открыть папку: { $name } вернул ошибку { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } не может связаться с { $host } по HTTPS. Проверьте адрес сервера и подключение к сети.
first-run-remote-nextcloud-gone = { -brand-short-name } не может найти ваши файлы на { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } не смог открыть папку в Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } не может найти Nextcloud по адресу { $host }. Проверьте адрес сервера.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } не смог войти в Nextcloud.
first-run-remote-make-refused = { -brand-short-name } не смог создать папку: { $name } вернул ошибку { $code }.
first-run-remote-make-not-made = Не удалось создать на { $name } папку с таким именем. Попробуйте другое имя.
first-run-remote-make-denied = { $name } не позволяет { -brand-short-name } создать эту папку.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Если macOS спросит, может ли { -brand-short-name } использовать «{ $label }», выберите «Всегда разрешать».
