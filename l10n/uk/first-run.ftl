# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Вітаємо в { -brand-short-name }
first-run-back = Назад
first-run-later = Пропустити налаштування
first-run-quit = Закрити { -brand-short-name }
first-run-continue = Продовжити
first-run-start-browsing = Почати перегляд
first-run-try-again = Повторити спробу
first-run-cancel = Скасувати
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Перебіг налаштування
# "Continue" is the label of first-run-continue.
first-run-step-failed = Щось пішло не так. Натисніть “Продовжити”, щоб спробувати ще раз.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Мова
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Перебіг завантаження
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } не зміг завантажити мову { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Вітаємо в { -brand-short-name }
first-run-intro-welcome-body = Ось короткий огляд того, як працює { -brand-short-name }.
first-run-intro-workspaces-heading = Ваші вкладки живуть у Workspace
first-run-intro-workspaces-body = Workspace містить вкладки і групи для справи, якою ви зараз зайняті. Переходьте між Workspace за допомогою перемикача над вкладками. Показуйте вкладки поруч за допомогою Split.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Натисніть { $keys }, щоб відкрити Launcher
first-run-intro-launcher-body = Вводьте текст, щоб шукати в інтернеті, перейти до будь-якої відкритої вкладки в будь-якому Workspace або виконати команду. Шукайте на окремих сайтах за допомогою скорочень з @.
first-run-intro-data-heading = Ваші дані залишаються вашими
first-run-intro-data-body = { -brand-short-name } блокує способи, якими компанії стежать за вами. Ваші вкладки синхронізуються через сховище, яке контролюєте ви, а { -brand-short-name } не збирає особистих даних. Помічник ШІ на цьому пристрої може користуватися { -brand-short-name }, лише якщо ви цього хочете, а інакше ШІ можна вимкнути повністю.
first-run-intro-next = Далі
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Розпочати
first-run-intro-skip = Пропустити

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Нова вкладка
first-run-scene-work-name = Робота
first-run-scene-work-tab-roadmap = План на 3 квартал
first-run-scene-work-tab-inbox = Вхідні
# Two tabs shown side by side.
first-run-scene-work-split-review = Огляд дизайну
first-run-scene-work-split-spec = Чернетка ТЗ
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Запуск
first-run-scene-work-group-tab-press = Матеріали для преси
first-run-scene-work-group-tab-status = Сторінка стану
first-run-scene-home-name = Дім
first-run-scene-home-tab-groceries = Продукти
first-run-scene-home-tab-bill = Рахунок за світло
first-run-scene-home-tab-recipes = Рецепти на будні
first-run-scene-home-group-name = Город
first-run-scene-home-group-tab-seeds = Замовлення насіння
first-run-scene-home-group-tab-tomato = Догляд за помідорами
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Подорож до Лісабона
first-run-scene-trip-tab-flights = Авіаквитки
first-run-scene-trip-tab-apartment = Квартира в Алфамі
first-run-scene-trip-tab-tram = Розклад трамвая 28
first-run-scene-trip-group-name = Їжа
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = лісабон
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = ліса
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Лісабон: квартира в Алфамі
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Трамвай 28 · Лісабон, трамваї
first-run-scene-launcher-suggestion-weather = лісабон погода в травні
first-run-scene-launcher-suggestion-train = лісабон порту потяг
# What the picture types to search a map site.
first-run-scene-launcher-site-query = алфама

## The first step's question

first-run-question-heading = Ви вперше користуєтеся { -brand-short-name }?
first-run-question-new = Я вперше користуюся { -brand-short-name }
first-run-question-new-detail = Налаштувати { -brand-short-name } на цьому пристрої.
first-run-question-join = Я користуюся { -brand-short-name } на іншому пристрої
first-run-question-join-detail = Перенести ваші Workspace на цей пристрій.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Виберіть теку, з якою синхронізується ваш інший пристрій
first-run-join-folder-body = { -brand-short-name } шукатиме ваші Workspace у тій теці.
first-run-choose-folder = Вибрати теку…
first-run-connect-smb = Під'єднатися до сервера SMB…
first-run-connect-webdav = Під'єднатися до сервера WebDAV…
first-run-connect-cloud = Під'єднатися до { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Налаштування синхронізації через { $where }…
first-run-connecting = Під'єднання до { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Під'єднано до { $where }
first-run-folder-chosen = Теку вибрано
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Змінити
first-run-choose-another = Вибрати іншу теку
first-run-send-report = Надіслати звіт…
first-run-start-new-instead = Натомість почати з нуля
first-run-start-syncing-here = Почати синхронізацію тут
first-run-folder-empty = Із цією текою не синхронізується жоден інший пристрій.
first-run-folder-empty-icloud = Із цією текою не синхронізується жоден інший пристрій. Якщо ви щойно налаштували iCloud Drive на цьому пристрої, ваші файли, можливо, ще завантажуються.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Під'єднатися до сервера WebDAV
first-run-nextcloud-heading = Під'єднатися до Nextcloud
first-run-smb-heading = Під'єднатися до сервера SMB
first-run-smb-host = Адреса сервера
# The name of a shared folder on the server.
first-run-smb-share = Спільна тека
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Shared
first-run-smb-user = Ім'я користувача
first-run-smb-password = Пароль
first-run-smb-connect = Під'єднатися
first-run-smb-choose = Виберіть теку на { $host }
first-run-smb-not-kept = { -brand-short-name } не зміг зберегти пароль, тому { -brand-short-name } не використав цю теку.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Виберіть теку в { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Назад
first-run-cloud-new-folder = Нова тека…
first-run-cloud-folder-name = Назва теки
first-run-cloud-create = Створити
first-run-cloud-use = Використати цю теку
first-run-cloud-loading = Завантаження…
first-run-cloud-creating = Створення теки “{ $name }”…
first-run-cloud-setting-up = Налаштування вашого сховища { $name }…
first-run-cloud-empty = Тек немає
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Тек ще немає. { -brand-short-name } бачить лише ті теки, які сам створює на вашому Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } не зміг увійти до { $name }.
first-run-cloud-not-kept = { -brand-short-name } не зміг зберегти вхід до { $name }, тому { -brand-short-name } не використав цю теку.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Введіть код з іншого пристрою
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = На іншому пристрої перейдіть у Налаштування › Синхронізація і пристрої › Ваші пристрої та виберіть “Додати пристрій…”, щоб побачити код.
first-run-code-label = Код
first-run-code-wrong = Цей код не спрацював. Перевірте код на іншому пристрої і введіть його ще раз.
first-run-waiting-for-service = Очікування, доки { $service } синхронізує дані з вашого іншого пристрою…
first-run-waiting = Очікування на ваш інший пристрій…
first-run-waiting-note-service = Це може тривати кілька хвилин. Ваш інший пристрій теж має зберігати дані в теці { $folder }.
first-run-waiting-note = Ваш інший пристрій теж має зберігати дані в теці { $folder }.
first-run-use-backup = Відновити з резервної копії
first-run-join-backup-heading = Введіть резервний ключ
first-run-join-backup-body = { -brand-short-name } показав вам цей ключ, коли ви налаштовували синхронізацію. Пошукайте ключ у менеджері паролів, у збереженому файлі або на роздруківці.
first-run-backup-label = Резервний ключ
first-run-adopting = Відкриваємо ваші вкладки і налаштування…
first-run-joined = Ваші вкладки і налаштування вже тут.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Цієї теки вже немає. Якщо тека розташована на мережевому диску або USB-накопичувачі, під'єднайте його знову.
first-run-problem-denied = { -brand-short-name } не має дозволу змінювати файли в цій теці.
first-run-problem-offline = { -brand-short-name } не може прочитати теку. Якщо тека розташована на мережевому диску, перевірте, чи ви під'єднані до мережі.
first-run-problem-too-large = { -brand-short-name } не може відкрити файл у теці, бо файл завеликий.
first-run-problem-bug = { -brand-short-name } не може відкрити ваші вкладки і налаштування. Це проблема в { -brand-short-name }. Надішліть звіт, щоб проблему можна було виправити.

## Importing from another browser

first-run-import-heading = Перенесіть свої дані з іншого браузера
first-run-import-body = Ваші відкриті вкладки потраплять у Workspace. Кожен профіль або Space стає окремим Workspace у { -brand-short-name }. Ваші закладки потраплять у меню “Обране” { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Ваша картка Arc теж переїде, разом із вашими роками в Arc. Картку можна буде побачити після завершення налаштування.

## The first Workspace

first-run-workspace-heading = Назвіть свій перший Workspace
first-run-workspace-body = Workspace містить вкладки і групи для справи, якою ви зараз зайняті.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Типовий Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Емодзі

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Виберіть пошукову систему
first-run-search-join-body = Ваш інший пристрій використовує { $engine }, тому { -brand-short-name } типово вибрав цю пошукову систему й тут.
first-run-search-detail-ddg = Не стежить за вами. Реклама залежить лише від того, що ви шукаєте.
first-run-search-detail-startpage = Результати Google, але без стеження Google.
first-run-search-detail-brave = Власні результати Brave. Не складає вашого профілю.
first-run-search-detail-kagi = Платна, без реклами. Сайти можна підіймати чи опускати в результатах.
first-run-search-detail-google = Найбільше результатів. Стежить за вами, щоб показувати рекламу.
first-run-search-detail-bing = Пошук від Microsoft. Стежить за вами, щоб показувати рекламу.
first-run-search-detail-ecosia = Витрачає прибуток на висаджування дерев.
first-run-search-detail-qwant = Розташована в Європі. Не зберігає історію пошуку.
first-run-search-detail-perplexity = Відповіді ШІ з посиланнями на джерела.
first-run-search-detail-wikipedia = Шукає лише у Вікіпедії.
first-run-search-kagi = Для Kagi потрібен обліковий запис.
first-run-search-kagi-sign-in = Увійти до Kagi
first-run-search-kagi-open = Відкрилося нове вікно. Увійдіть до Kagi в тому вікні.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Відкрити знову
first-run-search-kagi-signed-in = Ви увійшли до Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Увійдіть до Kagi або зареєструйтеся. Це вікно закриється само, коли ви закінчите.

## How much to block

first-run-privacy-heading = Скільки має блокувати { -brand-short-name }?
first-run-privacy-off = Без блокування
first-run-privacy-off-detail = Сайти завантажують усю рекламу й усі елементи стеження, які запитують.
first-run-privacy-balanced = Збалансоване блокування
first-run-privacy-balanced-detail = Блокує рекламу та елементи стеження. Більшість сайтів працює як завжди.
first-run-privacy-strict = Суворе блокування
first-run-privacy-strict-detail = Також блокує спливні вікна про cookie, кнопки соцмереж та елементи стеження в посиланнях. Деякі сайти можуть не працювати.
first-run-privacy-always-on = Хоч що ви виберете, { -brand-short-name } і далі попереджатиме вас про шахрайські сайти та сайти зі зловмисним програмним забезпеченням.

## The password manager

first-run-password-manager-heading = Яким менеджером паролів ви користуєтеся?
first-run-password-manager-body = { -brand-short-name } не зберігає ваші паролі. Виберіть свій менеджер паролів, і { -brand-short-name } встановить розширення для нього.
# The last choice, after the password managers' names.
first-run-password-manager-none = Жодним із цих
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Розширень для паролів не встановлено. Вибрати розширення можна пізніше в розділі Налаштування › Паролі › Менеджер паролів.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Ще кілька речей
first-run-more-body = Цей вибір можна змінити пізніше в налаштуваннях.
first-run-more-on = Увімкнено
first-run-more-off = Вимкнено
first-run-more-panel-side-title = Панель Workspace
first-run-more-panel-side-text = Виберіть, з якого боку вікна розташувати панель Workspace.
first-run-more-panel-side-left = Ліворуч
first-run-more-panel-side-right = Праворуч
first-run-more-toolbar-title = Панель адреси
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Виберіть, де розташувати панель адреси. У Zero-G панель адреси плаває над сторінкою, а панель Workspace прихована.
# The address bar goes above the page.
first-run-more-toolbar-above = Угорі
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = У панелі
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Помічники ШІ
first-run-more-agents-text = Дозволити помічникам ШІ на цьому пристрої користуватися { -brand-short-name }. Кожного помічника ви однаково спершу схвалюєте.
# A checkbox under the AI assistants setting.
first-run-more-tools = Дозволити вебсайтам пропонувати інструменти помічникам ШІ
first-run-more-tools-detail = Вебсайт може пропонувати агентам інструменти, наприклад пошук у крамниці чи порівняння товарів. Кожен вебсайт ви спершу схвалюєте.
first-run-more-default-browser-title = Типовий браузер
first-run-more-default-browser-text = Зробити { -brand-short-name } вашим типовим браузером.
first-run-more-default-browser-yes = Так
first-run-more-default-browser-no = Ні
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Синхронізуйте Workspace безпосередньо з вашими іншими пристроями, щоб зміни надходили за кілька секунд у тій самій мережі або в приватній мережі на зразок Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Вітаємо, { $title }.
first-run-welcome-card = Вітаємо в { -brand-short-name }! Це ваша картка { -brand-short-name } – весела згадка про те, як ви приєдналися до { -brand-short-name }. Сподіваємося, картка { -brand-short-name } вам сподобається. Будь ласка, напишіть нам, якщо маєте відгук.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Вітаємо в { -brand-short-name }! Це ваша картка { -brand-short-name } – весела згадка про те, як ви приєдналися до { -brand-short-name }. Ви раніше користувалися Arc, тому ми перенесли дані вашої картки Arc. Сподіваємося, картка { -brand-short-name } вам сподобається. Будь ласка, напишіть нам, якщо маєте відгук.
first-run-welcome-sync-new = Ваші вкладки поки що зберігаються лише на цьому пристрої.
first-run-welcome-sync-join = Ваші Workspace синхронізуються з вашим іншим пристроєм через теку, яку ви вибрали.
first-run-welcome-sync-here = Ваші Workspace синхронізуються через теку, яку ви вибрали.
first-run-welcome-set-up-sync = Налаштувати синхронізацію
first-run-welcome-importing = { -brand-short-name } переносить ваші дані з { $browser }.
first-run-welcome-imported = { -brand-short-name } переніс ваші дані з { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Виберіть теку, спільну для ваших пристроїв

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Картка { -brand-short-name }
first-run-card-saved = Збережено у вашій теці завантажень як { $file }.
first-run-card-save-failed = Не вдалося зберегти зображення.
# The dialog's title.
first-run-card-dialog-title = Ваша картка { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = З Arc від
first-run-card-fact-sval = З { -brand-short-name } від
first-run-card-fact-next = Наступна зірка
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace
first-run-card-stat-tabs = Відкриті вкладки
first-run-card-stat-favorites = Обране
first-run-card-stat-pins = Закріплені сайти
first-run-card-stat-devices = Пристрої, що синхронізувалися
first-run-card-stat-rules = Правила в “Моїх фільтрах”
first-run-card-stat-blocked = Заблоковано елементів стеження і реклами на цьому пристрої
# The button that saves the card's picture.
first-run-card-save = Зберегти зображення
first-run-card-done = Готово

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = Сервер { $host } не прийняв ім'я користувача і пароль, які ви ввели.
first-run-remote-cloud-sign-in = { $name } не приймає вхід від { -brand-short-name }.
first-run-remote-smb-denied-folder = Сервер { $host } прийняв ім'я користувача і пароль, але обліковий запис не має доступу до теки, яку ви вибрали.
first-run-remote-smb-denied-share = Сервер { $host } прийняв ім'я користувача і пароль, але обліковий запис не має доступу до спільної теки, яку ви ввели.
first-run-remote-cloud-denied = Ваше сховище { $name } не дозволяє { -brand-short-name } відкрити теку, яку ви вибрали.
first-run-remote-smb-gone-folder = { -brand-short-name } не може знайти на { $host } теку, яку ви вибрали.
first-run-remote-smb-gone-share = { -brand-short-name } не може знайти на { $host } спільну теку, яку ви ввели.
first-run-remote-cloud-gone-folder = { -brand-short-name } не може знайти у вашому сховищі { $name } теку, яку ви вибрали.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } не може знайти жодного сховища у вашому обліковому записі { $name }. Відкрийте { $name } у вкладці браузера, щоб налаштувати сховище, і повторіть спробу.
first-run-remote-cloud-refused = { -brand-short-name } не зміг відкрити ваше сховище { $name }, бо { $name } повертає помилку: { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } не зміг відкрити ваше сховище { $name }, бо не зміг прочитати відповідь від { $name }.
first-run-remote-cloud-setting-up = { $name } ще налаштовує ваше сховище. Спробуйте ще раз за кілька хвилин.
first-run-remote-smb-unreachable = { -brand-short-name } не може дістатися до { $host }. Перевірте адресу сервера і переконайтеся, що цей пристрій перебуває в тій самій мережі, що й сервер.
first-run-remote-cloud-unreachable = { -brand-short-name } не може дістатися до { $name }. Перевірте інтернет-з'єднання.
first-run-remote-webdav-sign-in = Сервер { $host } не прийняв ім'я користувача і пароль, які ви ввели.
first-run-remote-webdav-denied = { $name } не дозволяє { -brand-short-name } відкрити теку.
first-run-remote-webdav-gone = { -brand-short-name } не може знайти теку WebDAV на { $host }. Перевірте адресу сервера.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } не може знайти теку “{ $folder }” на { $name }.
first-run-remote-webdav-not-webdav = Сервер { $host } не пропонує WebDAV за адресою, яку ви ввели. Перевірте адресу сервера.
first-run-remote-webdav-certificate = Цей пристрій не довіряє сертифікату, який використовує { $host }.
first-run-remote-webdav-refused = { -brand-short-name } не зміг відкрити теку, бо { $name } повертає помилку: { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } не може дістатися до { $host } через HTTPS. Перевірте адресу сервера і мережеве з'єднання.
first-run-remote-nextcloud-gone = { -brand-short-name } не може знайти ваші файли на { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } не зміг відкрити теку в Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } не може знайти Nextcloud на { $host }. Перевірте адресу сервера.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } не зміг увійти до Nextcloud.
first-run-remote-make-refused = { -brand-short-name } не зміг створити теку, бо { $name } повертає помилку: { $code }.
first-run-remote-make-not-made = На { $name } не вдалося створити теку з такою назвою. Спробуйте іншу назву.
first-run-remote-make-denied = { $name } не дозволяє { -brand-short-name } створити теку.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Якщо macOS запитає, чи може { -brand-short-name } використовувати “{ $label }”, виберіть “Завжди дозволяти”.
