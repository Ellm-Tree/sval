# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Дозволити
agents-ask-deny = Заборонити
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Запам'ятати для
agents-ask-site = Агент “{ $agent }” хоче відкрити { $site }.
agents-ask-site-computer = Агент “{ $agent }” хоче відкрити { $site }, службу на цьому пристрої.
agents-ask-site-network = Агент “{ $agent }” хоче відкрити { $site }, пристрій у вашій локальній мережі.
agents-ask-allow-all-sites = Дозволити всі сайти
agents-ask-downloads = Агент “{ $agent }” хоче завантажити файли з { $site }.
agents-ask-downloads-always-allow = Завжди дозволяти завантаження
agents-ask-downloads-always-deny = Завжди забороняти завантаження
agents-ask-downloads-always-allow-site = Завжди дозволяти завантаження з { $site }
agents-ask-downloads-always-deny-site = Завжди забороняти завантаження з { $site }
agents-ask-uploads = Агент “{ $agent }” хоче вивантажити файли з цього пристрою на { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = “Дозволити” надсилає лише ці файли. “Завжди дозволяти” також дає { $agent } змогу без повторного запиту надсилати на { $site } файли з { $folders }, як вибрано нижче. Про приховані файли запит буде й надалі. Зараз { $agent } просить надіслати:
agents-ask-uploads-always-allow = Завжди дозволяти вивантаження
agents-ask-uploads-always-deny = Завжди забороняти вивантаження
agents-ask-uploads-always-allow-site = Завжди дозволяти вивантаження на { $site }
agents-ask-uploads-always-deny-site = Завжди забороняти вивантаження на { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = “Завжди дозволяти” стосується
agents-ask-uploads-folder-only = Лише цієї теки
agents-ask-uploads-subfolders = Цієї теки і тек усередині неї
agents-ask-devtools = Агент “{ $agent }” хоче користуватися інструментами розробника на { $site }.
agents-ask-devtools-detail = { $agent } зможе читати повідомлення консолі та мережевий трафік сторінок { $site } і виконувати на цих сторінках скрипти. Повідомлення консолі, мережевий трафік і скрипти можуть дістатися до даних облікового запису, кодів входу або того, що ви вводите. { -brand-short-name } запам'ятає вашу відповідь. Змінити відповідь можна в розділі Налаштування › Агенти.
agents-ask-devtools-detail-site = { $agent } зможе читати повідомлення консолі та мережевий трафік сторінок { $site } і виконувати на цих сторінках скрипти. Повідомлення консолі, мережевий трафік і скрипти можуть дістатися до даних облікового запису, кодів входу або того, що ви вводите. { -brand-short-name } запам'ятає вашу відповідь для { $site }. Змінити відповідь можна в розділі Налаштування › Агенти.
agents-ask-markup = Агент “{ $agent }” хоче читати і додавати нотатки Markup на { $site }.
agents-ask-remove-notes = Агент “{ $agent }” хоче вилучити нотатки Markup, яких він не додавав.
agents-ask-remembered = { -brand-short-name } запам'ятає вашу відповідь. Змінити відповідь можна в розділі Налаштування › Агенти.
agents-ask-remembered-site = { -brand-short-name } запам'ятає вашу відповідь для { $site }. Змінити відповідь можна в розділі Налаштування › Агенти.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [1] { -brand-short-name } заблокував підмінений файл
       *[other] { -brand-short-name } заблокував підмінені файли
    }
agents-files-replaced =
    { $count ->
        [1] Агент “{ $agent }” просив вивантажити { $files } на { $site }. Після того як { -brand-short-name } перевірив вивантаження, файл { $files } підмінили іншим, тому { -brand-short-name } заблокував підміну.
       *[other] Агент “{ $agent }” просив вивантажити { $files } на { $site }. Після того як { -brand-short-name } перевірив вивантаження, файли { $files } підмінили іншими, тому { -brand-short-name } заблокував підміну.
    }
agents-files-replaced-settings = Налаштування агентів
agents-files-replaced-dismiss = Закрити

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Агент “{ $agent }” хоче відкрити програму з { $site }.
agents-ask-app-detail-named = { $site } просить відкрити посилання { $scheme } у програмі { $app }. “Дозволити” відкриває лише це посилання:
agents-ask-app-detail = { $site } просить відкрити посилання { $scheme } в іншій програмі. “Дозволити” відкриває лише це посилання:
agents-ask-app-always-allow = Завжди дозволяти посилання { $scheme }
agents-ask-app-always-deny = Завжди забороняти посилання { $scheme }
agents-ask-app-always-allow-site = Завжди дозволяти посилання { $scheme } з { $site }
agents-ask-app-always-deny-site = Завжди забороняти посилання { $scheme } з { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [1] { $site } пропонує агентові “{ $agent }” { $count } інструмент: { $tools }. Дозволити { $agent } бачити цей інструмент і користуватися ним?
        [one] { $site } пропонує агентові “{ $agent }” { $count } інструмент: { $tools }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
        [few] { $site } пропонує агентові “{ $agent }” { $count } інструменти: { $tools }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
        [many] { $site } пропонує агентові “{ $agent }” { $count } інструментів: { $tools }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
       *[other] { $site } пропонує агентові “{ $agent }” { $count } інструментів: { $tools }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
    }
agents-ask-tools-more =
    { $count ->
        [one] { $site } пропонує агентові “{ $agent }” { $count } інструмент: { $tools } і ще { $more }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
        [few] { $site } пропонує агентові “{ $agent }” { $count } інструменти: { $tools } і ще { $more }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
       *[other] { $site } пропонує агентові “{ $agent }” { $count } інструментів: { $tools } і ще { $more }. Дозволити { $agent } бачити ці інструменти і користуватися ними?
    }
agents-ask-tools-detail = Ці інструменти та їхні описи написав сайт { $site }. { -brand-short-name } однаково запитає, перш ніж інструмент надішле щось, про що ваші налаштування для { $site } вимагають запитувати.
agents-ask-tool-call = Агент “{ $agent }” хоче скористатися інструментом “{ $tool }” сайту { $site }.
agents-ask-tool-call-detail = Цей інструмент виконує власний код сайту { $site }, і інструмент може робити все, що може ваш обліковий запис на { $site }. { $site } описує інструмент так: { $description }
agents-ask-tool-call-detail-undescribed = Цей інструмент виконує власний код сайту { $site }, і інструмент може робити все, що може ваш обліковий запис на { $site }. { $site } описує інструмент так: (без опису)
agents-ask-tool-call-sends = Інструмент надішле: { $sent }
agents-ask-tool-always-allow = Завжди дозволяти “{ $tool }”
agents-ask-tool-always-allow-site = Завжди дозволяти “{ $tool }” на { $site }
agents-ask-tools-always-deny = Завжди забороняти інструменти цього сайту
agents-ask-tools-always-deny-site = Завжди забороняти інструменти сайту { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Агент “{ $agent }” збирається надіслати:
agents-ask-writes-detail = Ці запити надіслано через клацання або введення на сторінці. Дозволити їх?
agents-ask-writes-detail-late = Сторінка, на якій агент клацав або вводив текст, надіслала ці запити вже після того, як агент закінчив. Дозволити їх?
# The last line of the list of requests.
agents-ask-writes-more = і ще { $count }
agents-ask-writes-always-allow = Завжди дозволяти запис
agents-ask-writes-always-deny = Завжди забороняти запис
agents-ask-writes-always-allow-sites = Завжди дозволяти запис на { $sites }
agents-ask-writes-always-deny-sites = Завжди забороняти запис на { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Під'єднати агента “{ $agent }” до { -brand-short-name }?
agents-pair-detail = Агент отримає окреме вікно і Workspace та зможе переглядати сторінки в цьому Workspace, поки ви спостерігаєте.
agents-pair-again = Агент “{ $agent }” уже під'єднувався раніше. Workspace і дозволи з попередніх сеансів збережено.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Ізольовано
agents-pair-asked-isolated = { $agent } просить ізольований Workspace. Агент починає без входу на жодному сайті.
agents-pair-asked-shared = { $agent } просить спільний Workspace. Агент зможе користуватися вашими входами на кожному сайті.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Натомість дозволити агентові користуватися моїми входами
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Натомість ізолювати Workspace, щоб агент починав без входів
agents-pair-deny = Заборонити
agents-pair-allow = Під'єднати

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Завдання: { $task }
agents-pair-fact-client = Клієнт: { $client }
agents-pair-fact-dir = Запущено в: { $dir }
agents-pair-fact-started = Запущено: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = Цим Workspace керує { $agent }
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = Цим Workspace керує { $agent }.
agents-overlay-stopped = Ви зупинили агента { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Ви зупинили агента { $agent }. Агент не може діяти, доки ви не натиснете “Відновити”.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } чекає на вас: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Ця сторінка хоче, щоб ви підтвердили, що ви людина. Для цього переберіть керування.
agents-overlay-take = Перебрати керування
agents-overlay-take-tooltip = Призупинити агента і самостійно користуватися цим Workspace. Коли закінчите, поверніть Workspace агентові.
agents-overlay-stop = Зупинити агента
agents-overlay-stop-label = Зупинити { $agent }
agents-overlay-stop-tooltip = Зупинити агента і припинити те, що він робить. Агент не зможе діяти знову, доки ви не натиснете “Відновити”.
agents-overlay-resume = Відновити
agents-overlay-resume-label = Відновити { $agent }
agents-overlay-resume-tooltip = Дозволити агентові знову діяти в цьому Workspace.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Бути ввічливим: щонайбільше { $rate } дія за секунду на кожному сайті
        [few] Бути ввічливим: щонайбільше { $rate } дії за секунду на кожному сайті
        [many] Бути ввічливим: щонайбільше { $rate } дій за секунду на кожному сайті
       *[other] Бути ввічливим: щонайбільше { $rate } дій за секунду на кожному сайті
    }
agents-bar-you-control = Цим Workspace керуєте ви.
agents-bar-give-back = Повернути Workspace агентові { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Цим Workspace керуєте ви. Кнопка “Повернути Workspace агентові { $agent }” розташована над сторінкою.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Клацає
agents-did-click = Клацнуто
agents-doing-type = Вводить текст
agents-did-type = Текст введено
agents-doing-fill-form = Заповнює форму
agents-did-fill-form = Форму заповнено
agents-doing-select-option = Вибирає варіант
agents-did-select-option = Варіант вибрано
agents-doing-press-keys = Натискає клавіші
agents-did-press-keys = Клавіші натиснуто
agents-doing-scroll = Прокручує
agents-did-scroll = Прокручено
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Відповідає сторінці
agents-did-answer-dialog = Відповідь на діалог надано
agents-doing-upload = Вивантажує файл
agents-did-upload = Файл вивантажено
agents-doing-read-notes = Читає нотатки Markup
agents-did-read-notes = Нотатки Markup прочитано
agents-doing-add-note = Додає нотатку Markup
agents-did-add-note = Нотатку Markup додано
agents-doing-reply-note = Відповідає на нотатку Markup
agents-did-reply-note = Відповідь на нотатку Markup надано
agents-doing-remove-note = Вилучає нотатку Markup
agents-did-remove-note = Нотатку Markup вилучено
agents-doing-list-requests = Читає мережеві запити
agents-did-list-requests = Мережеві запити прочитано
agents-doing-read-request = Читає мережевий запит
agents-did-read-request = Мережевий запит прочитано
agents-doing-read-page = Читає сторінку
agents-did-read-page = Сторінку прочитано
# The agent takes a screenshot.
agents-doing-screenshot = Дивиться на сторінку
agents-did-screenshot = Сторінку переглянуто
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Читає сторінку
agents-did-read-new-page = Сторінку прочитано
agents-doing-wait = Чекає на сторінку
agents-did-wait = Сторінка готова
agents-doing-read-console = Читає консоль
agents-did-read-console = Консоль прочитано
agents-doing-run-script = Виконує скрипт
agents-did-run-script = Скрипт виконано
agents-doing-read-styles = Читає стилі
agents-did-read-styles = Стилі прочитано
agents-doing-open-tab = Відкриває вкладку
agents-did-open-tab = Вкладку відкрито
agents-doing-navigate = Переходить на сторінку
agents-did-navigate = Перехід на сторінку виконано
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Доступ агентів
agents-access-switch = Дозволити агентам ШІ користуватися { -brand-short-name }
agents-status-off = Жоден агент ШІ не може під'єднатися до { -brand-short-name }.
agents-status-on = Увімкнено.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Увімкнено. Під'єднано { $count } агента.
        [few] Увімкнено. Під'єднано { $count } агентів.
        [many] Увімкнено. Під'єднано { $count } агентів.
       *[other] Увімкнено. Під'єднано { $count } агентів.
    }
agents-status-on-none = Увімкнено. Під'єднаних агентів ще немає.
agents-problem = Не вдалося запустити доступ агентів.
agents-problem-file = Не вдалося запустити доступ агентів: { -brand-short-name } не може прочитати свій список під'єднаних агентів.
agents-problem-directory = Не вдалося запустити доступ агентів: { -brand-short-name } не може зробити свою теку агентів приватною.
agents-page-tools-switch = Дозволити сайтам пропонувати інструменти агентам
agents-page-tools-description = Сайт може пропонувати агентам ШІ дії, наприклад пошук або додавання до кошика.
agents-page-tools-description-off = Сайт може пропонувати агентам ШІ дії, наприклад пошук або додавання до кошика. Увімкніть доступ агентів, щоб змінити цей параметр.
agents-tailnet-switch = Дозволити агентам ШІ з вашої мережі tailnet користуватися { -brand-short-name }
agents-tailnet-switch-off = Увімкніть доступ агентів, щоб змінити цей параметр.
agents-tailnet-switch-off-kept = { -brand-short-name } зберігає ваш вхід до Tailscale і налаштування. Увімкніть доступ агентів, щоб змінити цей параметр.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Обмеження для кожного агента
agents-polite-rate-label = Обмеження швидкості для ввічливих агентів
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Поки на картці агента позначено “Бути ввічливим”, агент виконує щонайбільше стільки дій за секунду на одному сайті.
agents-polite-rate-error = Введіть ціле число від 1 до 100.
agents-wait-label = Скільки агенти чекають на вашу відповідь
agents-wait-description = Коли агент просить дозволу щось зробити, { -brand-short-name } показує запит, і агент чекає на вашу відповідь стільки часу.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } хвилину
        [few] { $count } хвилини
        [many] { $count } хвилин
       *[other] { $count } хвилин
    }
agents-wait-hours =
    { $count ->
        [one] { $count } годину
        [few] { $count } години
        [many] { $count } годин
       *[other] { $count } годин
    }
agents-retention-label = Видаляти невикористовувані Workspace агентів
agents-retention-description = Коли жоден сеанс не користувався Workspace агента стільки часу, { -brand-short-name } видаляє цей Workspace і вкладки в ньому.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Через { $count } день
        [few] Через { $count } дні
        [many] Через { $count } днів
       *[other] Через { $count } днів
    }
agents-retention-never = Ніколи
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Дозволити WebDriver використовувати файли cookie ваших Workspace
agents-webdriver-cookies-description = Вкладкам, які відкриває WebDriver, { -brand-short-name } дає окремий Workspace з окремими файлами cookie. Коли цей параметр увімкнено, скрипти WebDriver отримують ваші входи на сайти.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Не під'єднано.
agents-client-connected = Під'єднано.
agents-client-changed = Ця програма має запис { -brand-short-name }, який ви змінили. “Під'єднати” замінить цей запис.
agents-client-moved = Ця програма вказує на { -brand-short-name }, який переміщено. “Під'єднати” оновить запис програми.
agents-client-broken = Ця програма вказує на { -brand-short-name }, якого немає на цьому пристрої. “Виправити” спрямує програму на цей { -brand-short-name }.
agents-client-missing = Не знайдено на цьому пристрої.
agents-client-unreadable = { -brand-short-name } не може прочитати налаштування цієї програми, тому залишає їх без змін.
agents-client-connect = Під'єднати
agents-client-connect-label = Під'єднати { $app }
agents-client-disconnect = Від'єднати
agents-client-disconnect-label = Від'єднати { $app }
agents-client-fix = Виправити
agents-client-fix-label = Виправити { $app }
agents-client-not-changed = { -brand-short-name } не зміг змінити налаштування { $app }. Скористайтеся наведеним нижче шляхом або JSON, щоб додати { -brand-short-name } вручну.
agents-client-claude-code-connected = Claude Code під'єднано. Почніть новий сеанс Claude Code, щоб користуватися { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code від'єднано. Почніть новий сеанс Claude Code, щоб він припинив користуватися { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop під'єднано. Закрийте і знову відкрийте Claude Desktop, щоб користуватися { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop від'єднано. Закрийте і знову відкрийте Claude Desktop, щоб він припинив користуватися { -brand-short-name }.
agents-client-chatgpt-connected = Настільну програму ChatGPT і Codex під'єднано. Перезапустіть програму ChatGPT або Codex, щоб користуватися { -brand-short-name }.
agents-client-chatgpt-disconnected = Настільну програму ChatGPT і Codex від'єднано. Перезапустіть програму ChatGPT і Codex, щоб вони припинили користуватися { -brand-short-name }.
agents-client-cursor-connected = Cursor під'єднано. Перезапустіть Cursor, щоб користуватися { -brand-short-name }.
agents-client-cursor-disconnected = Cursor від'єднано. Перезапустіть Cursor, щоб він припинив користуватися { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe під'єднано. Почніть новий сеанс Vibe, щоб користуватися { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe від'єднано. Почніть новий сеанс Vibe, щоб він припинив користуватися { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME виводить кожне нове вікно на передній план, тому коли програма ШІ запускає { -brand-short-name }, { -brand-short-name } відкривається поверх вікна, у якому ви працюєте. Щоб { -brand-short-name } залишався позаду цього вікна, виконайте { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Скопійовано
agents-copy-failed = Не вдалося скопіювати. Текст виділено.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Під'єднаних агентів ще немає
agents-list-empty-body = У цьому списку з'являються агенти, яких ви під'єднуєте.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces = { $count } Workspace.
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Цей агент не має правил для сайтів.
        [one] Цей агент має { $count } правило для сайтів.
        [few] Цей агент має { $count } правила для сайтів.
        [many] Цей агент має { $count } правил для сайтів.
       *[other] Цей агент має { $count } правил для сайтів.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    На інших сайтах для “Відкривати сторінки” вибрано “{ $open ->
        [allow] Дозволити
        [deny] Заборонити
       *[ask] Запитувати
    }”, а для “Вносити зміни” – “{ $changes ->
        [allow] Дозволити
        [deny] Заборонити
       *[ask] Запитувати
    }”.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    На інших сайтах для “Відкривати сторінки” вибрано “{ $open ->
        [allow] Дозволити
        [deny] Заборонити
       *[ask] Запитувати
    }”, для “Вносити зміни” – “{ $changes ->
        [allow] Дозволити
        [deny] Заборонити
       *[ask] Запитувати
    }”, а для “Інструменти сайтів” – “{ $tools ->
        [off] Вимкнено
        [on] Увімкнено
       *[ask] Запитувати
    }”.
# A link to the agent's page.
agents-row-permissions = Дозволи
agents-row-permissions-label = Дозволи для { $agent }
agents-row-unpair = Від'єднати
agents-row-unpair-label = Від'єднати { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Агенти
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Налаштування
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Дозволи
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Від'єднання
agents-page-unpair-note = Від'єднання розриває зв'язок з агентом і видаляє його дозволи.
agents-page-unpair = Від'єднати { $agent }
agents-unpair-title = Від'єднати { $agent }?
agents-unpair-body = Зв'язок з агентом “{ $agent }” буде розірвано одразу, а { -brand-short-name } видалить дозволи агента. Щоб знову користуватися { -brand-short-name }, агентові доведеться під'єднатися заново.
agents-unpair-ok = Від'єднати
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [1] Також видалити Workspace цього агента і вкладки в ньому
       *[other] Також видалити { $count } Workspace цього агента і вкладки в них
    }
agents-unpaired = Агента “{ $agent }” від'єднано. З'єднання агента закрито.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace без назви

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Запитувати
agents-setting-allow = Дозволити
agents-setting-deny = Заборонити
agents-every-site = Кожен сайт
agents-every-site-note = Сайт із власним правилом нижче дотримується цього правила для кожного параметра, який правило змінює.
agents-open-name = Відкривати сторінки
agents-open-every-label = Відкривати сторінки на кожному сайті
agents-open-every-ask = { -brand-short-name } запитує вас, коли агент уперше відкриває сайт, і ваша відповідь стає власним правилом цього сайту.
agents-open-every-allow = Агент відкриває і читає сторінки сайту без запиту, крім служби на цьому пристрої або іншого пристрою у вашій локальній мережі.
agents-open-every-deny = Агент не може відкрити сайт, який не має власного правила.
agents-changes-name = Вносити зміни
agents-changes-every-label = Вносити зміни на кожному сайті
agents-changes-every-ask = { -brand-short-name } запитує вас, перш ніж агент надішле форму або внесе іншу зміну на сайті.
agents-changes-every-allow = Агент надсилає форми і вносить інші зміни на сайті без запиту.
agents-changes-every-deny = Агент не може надсилати форми чи вносити інші зміни на сайті.
agents-tools-heading = Інструменти сайтів
agents-tools-label = Інструменти сайтів для цього агента
agents-tools-off = Вимкнено
agents-tools-ask = Запитувати
agents-tools-on = Увімкнено
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Вимкнено: цей агент ніколи не бачить інструментів жодного сайту. { -brand-short-name } зберігає налаштування цього агента для окремих сайтів і запам'ятовані інструменти.
agents-tools-ask-note = Запитувати: { -brand-short-name } запитує вас перед кожним викликом інструмента цим агентом. Власне правило сайту нижче може дозволити або заблокувати інструменти цього сайту.
agents-tools-on-note = Увімкнено: виклики інструментів залежать від рівня доступу до сайту. Запам'ятовані інструменти виконуються без запиту. Власне правило сайту нижче може дозволити або заблокувати інструменти цього сайту.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Увімкніть “Дозволити сайтам пропонувати інструменти агентам”, щоб цей агент міг користуватися інструментами, які пропонують сайти.
agents-tools-hint-go = Перейти в Налаштування › Агенти
agents-notes-heading = Нотатки Markup
agents-notes-remove-label = Вилучати нотатки, яких агент не додавав
agents-notes-remove-what = Чи може агент вилучати нотатки, які додали ви, інші люди або інші агенти.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Сайти з власними правилами
agents-rules-add = Додати сайт
agents-rules-empty-title = Правил для сайтів ще немає
agents-rules-empty-body = Ваші відповіді на запити { -brand-short-name } з'являються тут як правила.
agents-rules-search = Знайти правило для сайту
# The name of the choice of which rules the list shows.
agents-rules-filter = Показувати
agents-rules-filter-all = Усі правила
agents-rules-filter-open-allowed = “Відкривати сторінки” дозволено
agents-rules-filter-open-denied = “Відкривати сторінки” заборонено
agents-rules-filter-changes-allowed = “Вносити зміни” дозволено
agents-rules-filter-changes-denied = “Вносити зміни” заборонено
agents-rules-filter-files = З правилом для файлів, інструментів розробника або програм
agents-rules-filter-tools = Інструменти сайту дозволено
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Немає правил, що відповідають “{ $query }”.
agents-rules-none-of-kind = Немає правил цього типу.
agents-rules-clear = Очистити
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Показати ще { $count }
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Щойно додано
# Opens a rule's settings.
agents-rule-change = Змінити правило
agents-rule-label = Правило для { $site }
agents-rule-remove = Вилучити правило
agents-rule-remove-label = Вилучити правило для { $site }
agents-rule-removed = Правило для { $site } вилучено. Тепер там діє типове налаштування.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Правило для { $site } вилучено. Тепер там діє правило для { $parent }.
agents-not-saved = { -brand-short-name } не зміг зберегти цю зміну.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Агент може { $can }.
agents-rule-summary-cannot = Агент не може { $cannot }.
agents-rule-summary-both = Агент може { $can }, але не може { $cannot }.
agents-rule-can-open = відкривати сторінки сайту
agents-rule-cannot-open = відкривати сторінки сайту
agents-rule-can-changes = вносити зміни
agents-rule-cannot-changes = вносити зміни
agents-rule-can-download = завантажувати файли
agents-rule-cannot-download = завантажувати файли
agents-rule-can-upload =
    { $count ->
        [one] вивантажувати з { $count } теки
        [few] вивантажувати з { $count } тек
        [many] вивантажувати з { $count } тек
       *[other] вивантажувати з { $count } тек
    }
agents-rule-cannot-upload = вивантажувати файли
agents-rule-can-devtools = користуватися інструментами розробника
agents-rule-cannot-devtools = користуватися інструментами розробника
agents-rule-can-markup = користуватися нотатками Markup
agents-rule-cannot-markup = користуватися нотатками Markup
agents-rule-can-apps =
    { $count ->
        [one] відкривати { $count } іншу програму
        [few] відкривати { $count } інші програми
        [many] відкривати { $count } інших програм
       *[other] відкривати { $count } інших програм
    }
agents-rule-cannot-apps =
    { $count ->
        [one] відкривати { $count } іншу програму
        [few] відкривати { $count } інші програми
        [many] відкривати { $count } інших програм
       *[other] відкривати { $count } інших програм
    }
agents-rule-cannot-any-app = відкривати інші програми
agents-rule-can-tools = користуватися інструментами сайту
agents-rule-cannot-tools = користуватися інструментами сайту
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } пам'ятає інструменти сайту: { $count }.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Як для кожного сайту ({ $answer ->
        [allow] Дозволити
        [deny] Заборонити
       *[ask] Запитувати
    })
agents-rule-open-what = Чи може агент відкривати і читати сторінки сайту.
agents-rule-open-label = Відкривати сторінки на { $site }
agents-rule-changes-what = Чи може агент надсилати форми і вносити інші зміни на сайті.
agents-rule-changes-label = Вносити зміни на { $site }
agents-rule-downloads-name = Завантаження
agents-rule-downloads-what = Чи може агент зберігати файли із сайту на цей пристрій.
agents-rule-downloads-label = Завантаження на { $site }
agents-rule-uploads-name = Вивантаження
agents-rule-uploads-what = Чи може агент надсилати файли з цього пристрою на сайт.
agents-rule-uploads-label = Вивантаження на { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Дозволити з { $count } теки
        [few] Дозволити з { $count } тек
        [many] Дозволити з { $count } тек
       *[other] Дозволити з { $count } тек
    }
agents-rule-devtools-name = Інструменти розробника
agents-rule-devtools-what = Чи може агент читати повідомлення консолі та мережевий трафік сторінок сайту і виконувати на цих сторінках скрипти.
agents-rule-devtools-label = Інструменти розробника на { $site }
agents-rule-markup-name = Нотатки Markup
agents-rule-markup-what = Чи може агент читати нотатки на сторінках сайту, додавати нотатки і відповіді, позначати завдання виконаними та вилучати власні нотатки.
agents-rule-markup-label = Нотатки Markup на { $site }
agents-rule-apps-name = Програми
agents-rule-apps-what = Чи може агент відкривати посилання із сайту в іншій програмі, наприклад у Zoom.
agents-rule-apps-label = Програми на { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } програма
        [few] { $count } програми
        [many] { $count } програм
       *[other] { $count } програм
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Посилання { $scheme } з { $site }
agents-rule-tools-name = Інструменти сайту
agents-rule-tools-what = Чи може агент користуватися інструментами, які сайт пропонує агентам.
agents-rule-tools-label = Інструменти сайту на { $site }
agents-rule-tools-allowed = Дозволено
agents-rule-tools-blocked = Заблоковано
agents-rule-tools-cannot-open = Агент не може відкрити { $site }, тому { $site } не може пропонувати агентові інструменти.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Інструменти на { $site } заблоковано. Забуто { $count } запам'ятований інструмент.
        [few] Інструменти на { $site } заблоковано. Забуто { $count } запам'ятовані інструменти.
        [many] Інструменти на { $site } заблоковано. Забуто { $count } запам'ятованих інструментів.
       *[other] Інструменти на { $site } заблоковано. Забуто { $count } запам'ятованих інструментів.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Забуто { $count } запам'ятований інструмент на { $site }.
        [few] Забуто { $count } запам'ятовані інструменти на { $site }.
        [many] Забуто { $count } запам'ятованих інструментів на { $site }.
       *[other] Забуто { $count } запам'ятованих інструментів на { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Запам'ятовані інструменти
agents-remembered-label = Запам'ятовані інструменти на { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Поки що немає. { -brand-short-name } запам'ятовує інструмент, коли ви вибираєте “Завжди дозволяти” в запиті про нього. Запит з'являється, поки для параметра “Інструменти сайтів” цього агента вибрано “Увімкнено”.
agents-remembered-only-on = { -brand-short-name } використовує запам'ятовані інструменти, лише поки для параметра “Інструменти сайтів” цього агента вибрано “Увімкнено”.
agents-remembered-remove-label = Вилучити { $tool } з { $site }
agents-remembered-forgot = Інструмент { $tool } на { $site } забуто. Наступного разу { -brand-short-name } запитає.
agents-upload-folders-title = Теки вивантаження
agents-upload-folders-label = Теки вивантаження на { $site }
agents-upload-folder-remove-label = Вилучити { $path } з { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = і теки всередині
agents-upload-folder-only = лише ця тека
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Лише ця тека
agents-upload-folder-narrow-label = Дозволити лише файли безпосередньо в { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Сайт або адреса
agents-add-name = Додати правило для сайту
agents-add-error = Введіть сайт, наприклад ebay.co.uk, або вставте адресу.
agents-add-open-label = Відкривати сторінки на новому сайті
agents-add-open-allow = Відкривати сторінки: Дозволити
agents-add-open-deny = Відкривати сторінки: Заборонити
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Застосовується до
agents-add-scope-site = Увесь сайт
agents-add-empty = Введіть сайт або вставте адресу з вкладки агента.
agents-add-exists = Для { $name } уже є правило.
agents-add-show-rule = Показати правило
agents-add-covers-host = Правило діє для { $name } і кожної адреси під ним.
agents-add-covers-suffix = Правило діє лише для { $site }. Кожен сайт під { $site }, наприклад example.{ $site }, має власні правила.
agents-add-covers-site = Правило діє для { $site } і кожної адреси під ним.
agents-add-covers-site-example = Правило діє для { $site } і кожної адреси під ним, наприклад www.{ $site }.
agents-add-covers-site-unless = Правило діє для { $site } і кожної адреси під ним, якщо адреса не має власного правила.
agents-add-covers-site-example-unless = Правило діє для { $site } і кожної адреси під ним, наприклад www.{ $site }, якщо адреса не має власного правила.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } належить до { $site }.
agents-added = { $name } додано.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Увімкнено. Під'єднано до { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Увімкнено. Під'єднано до { $tailnet } як { $login }.
agents-tailnet-connecting = Під'єднання до вашої мережі tailnet…
agents-tailnet-failed = Помічник Tailscale у { -brand-short-name } не зміг під'єднатися до вашої мережі tailnet.
agents-tailnet-sign-in = Увійти до Tailscale
agents-tailnet-sign-in-key = Увійти за допомогою файлу ключа автентифікації…
agents-tailnet-sign-in-failed = { -brand-short-name } не зміг отримати посилання для входу від Tailscale. Повторіть спробу.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Виберіть файл ключа автентифікації Tailscale
agents-tailnet-key-failed = { -brand-short-name } не зміг увійти за допомогою ключа автентифікації. Повторіть спробу.
agents-tailnet-turn-on-failed = Не вдалося увімкнути доступ агентів через Tailscale. Перевірте, чи цей пристрій дозволяє помічникові Tailscale у { -brand-short-name } запускатися, коли ви входите в систему, і повторіть спробу.
agents-tailnet-turn-off-failed = { -brand-short-name } не зміг повністю вимкнути доступ агентів через Tailscale. Повторіть спробу.
agents-tailnet-off-title = Вимкнути доступ агентів через Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } вийде з вашої мережі tailnet і зітре вхід та всі параметри в розділі “Подробиці Tailscale”: хто може під'єднуватися, що агенти можуть робити на сайтах, сайти в розділі “Додатково” і програми, які під'єднувалися.
agents-tailnet-off-ok = Вимкнути і стерти
agents-tailnet-helper-note = Помічник Tailscale у { -brand-short-name } залишає доступ агентів через Tailscale увімкненим після закриття { -brand-short-name } і запускається знову, коли ви входите в систему на цьому пристрої.
agents-tailnet-save-failed = { -brand-short-name } не зміг зберегти зміну. Повторіть спробу.
agents-tailnet-list-not-sent = { -brand-short-name } зберіг зміну, але помічник Tailscale у { -brand-short-name } не отримав нового списку тих, хто може під'єднуватися. Повторіть спробу.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Агенти з вашої мережі tailnet можуть дістатися до { -brand-short-name } за цією адресою:
agents-tailnet-address-label = Адреса { -brand-short-name } у tailnet
agents-tailnet-address-copy-label = Копіювати адресу { -brand-short-name } у tailnet
agents-tailnet-copy = Копіювати
agents-tailnet-apps-setup = Інструкції з налаштування для програм ШІ
agents-tailnet-app-claude-code-note = Виконайте цю команду в терміналі.
agents-tailnet-app-cursor-note = Додайте це до файлу mcp.json програми Cursor.
agents-tailnet-app-codex-note = Додайте це до файлу config.toml програми Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Інші програми
agents-tailnet-app-other-note = У програмі, яка запускає лише локальні сервери MCP, додайте сервер, що виконує цю команду.
agents-tailnet-config-label = Конфігурація для { $app }
agents-tailnet-config-copy-label = Копіювати конфігурацію для { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Хто може під'єднуватися
agents-tailnet-who-people = Пристрої цих людей
agents-tailnet-who-devices = А також ці пристрої
agents-tailnet-who-select-all = Вибрати все
agents-tailnet-who-select-none = Нічого
agents-tailnet-who-you = Ви
agents-tailnet-who-you-login = Ви ({ $login })
agents-tailnet-who-tag = Пристрої з тегом { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Пристрої з тегом { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Нічого
agents-tailnet-picked-none-added = Нічого не додано
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } людина
        [few] { $count } людини
        [many] { $count } людей
       *[other] { $count } людей
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } тег
        [few] { $count } теги
        [many] { $count } тегів
       *[other] { $count } тегів
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } пристрій
        [few] { $count } пристрої
        [many] { $count } пристроїв
       *[other] { $count } пристроїв
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } і { $second }
agents-tailnet-picked-three = { $first }, { $second } і { $third }
agents-tailnet-tag-warning = Під'єднатися може будь-який пристрій із цим тегом, зокрема пристрої, додані пізніше.
agents-tailnet-user-warning = Пристрої цієї людини отримують такий самий доступ, як і ваші пристрої.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Що агенти можуть робити на сайтах
agents-tailnet-access-full = Читати і діяти
agents-tailnet-access-full-description = Агенти можуть відкривати будь-який сайт, якого ви не заблокували, а також клацати, вводити текст і надсилати форми.
agents-tailnet-access-read-only = Лише читати
agents-tailnet-access-read-only-description = Агенти можуть відкривати будь-який сайт, якого ви не заблокували, і читати його сторінки, але ніколи не клацають, не вводять текст і не надсилають форми.
agents-tailnet-downloads-switch = Агенти можуть завантажувати файли
agents-tailnet-uploads-switch = Агенти можуть вивантажувати файли з вибраної теки
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Виберіть теку, з якої агенти можуть вивантажувати файли
agents-tailnet-uploads-folder = Агенти можуть вивантажувати файли з { $folder }.
agents-tailnet-devtools-switch = Агенти можуть користуватися інструментами розробника
agents-tailnet-isolated-switch = Агенти працюють в ізольованому Workspace
agents-tailnet-isolated-note = Ізольований Workspace має власні входи на сайти і файли cookie, тож агенти не можуть користуватися вашими.
agents-tailnet-combination-warning = Агенти діють на сайтах із вашими входами, тож будь-яка сторінка, яку читає агент, може обманом змусити агента щось зробити у ваших облікових записах, поки ніхто не спостерігає.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Сайти, якими агенти можуть користуватися
agents-tailnet-sites-use-empty = Агенти дотримуються наведених вище налаштувань на кожному сайті. Додайте сайт, щоб дати йому власні налаштування.
agents-tailnet-sites-local-note = Щоб дозволити агентам діставатися до пристрою у вашій локальній мережі, додайте адресу пристрою, наприклад 192.168.1.7.
agents-tailnet-sites-blocked-heading = Сайти, які агенти не можуть відкривати
agents-tailnet-sites-blocked-empty = Жоден сайт не заблоковано.
agents-tailnet-sites-add = Додати сайт…
agents-tailnet-sites-edit = Змінити…
agents-tailnet-sites-edit-label = Змінити { $site }
agents-tailnet-sites-remove = Вилучити
agents-tailnet-sites-remove-label = Вилучити { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Агенти можуть { $allowed }.
agents-tailnet-site-summary-none = { $level }. Без завантажень, вивантажень та інструментів розробника.
agents-tailnet-site-can-download = завантажувати файли
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = вивантажувати файли з { $folder }
agents-tailnet-site-can-devtools = користуватися інструментами розробника на сайті
agents-tailnet-dialog-use-title = Сайти, якими агенти можуть користуватися
agents-tailnet-dialog-blocked-title = Сайти, які агенти не можуть відкривати
agents-tailnet-dialog-site = Сайт
agents-tailnet-dialog-site-error = Введіть сайт, наприклад example.com, або адресу, наприклад 192.168.1.7.
agents-tailnet-dialog-access = Доступ
agents-tailnet-dialog-downloads = Завантаження
agents-tailnet-dialog-uploads = Вивантаження
agents-tailnet-dialog-devtools = Інструменти розробника
agents-tailnet-dialog-allow = Дозволити
agents-tailnet-dialog-deny = Заборонити
agents-tailnet-dialog-add = Додати
agents-tailnet-dialog-save = Зберегти
agents-tailnet-dialog-cancel = Скасувати

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Програми, які під'єднувалися
agents-tailnet-entries-empty = Ще жодна програма не під'єднувалася.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } на пристрої “{ $device }”
agents-tailnet-entry-workspaces = { $count } Workspace
agents-tailnet-entry-stop = Зупинити
agents-tailnet-entry-stop-label = Зупинити: { $name }
agents-tailnet-entry-resume = Відновити
agents-tailnet-entry-resume-label = Відновити: { $name }
agents-tailnet-entry-delete = Видалити Workspace
agents-tailnet-entry-delete-label = Видалити Workspace програми: { $name }
agents-tailnet-delete-title =
    { $count ->
        [1] Видалити Workspace програми { $name }?
       *[other] Видалити { $count } Workspace програми { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [1] { -brand-short-name } також видалить кожну вкладку в цьому Workspace.
       *[other] { -brand-short-name } також видалить кожну вкладку в цих Workspace.
    }
agents-tailnet-delete-ok = Видалити

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Під'єднати програму ШІ
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Інструкції з налаштування для програм ШІ
# Connect is the button beside each app in the list.
agents-clients-note = “Під'єднати” додає { -brand-short-name } до налаштувань програми, щоб програма могла користуватися { -brand-short-name }, поки доступ агентів увімкнено.
agents-clients-other-heading = Інші програми
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = В іншій програмі, яка запускає локальні сервери MCP, додайте сервер із назвою sval, що виконує цей файл, або вставте цей JSON у конфігурацію програми.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Шлях до sval-mcp
agents-clients-copy-path = Копіювати
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Конфігурація MCP для { -brand-short-name }
agents-clients-copy-json = Копіювати JSON
agents-paired-heading = Під'єднані агенти
agents-paired-off = Доступ агентів вимкнено. Увімкніть доступ агентів, щоб переглянути і змінити під'єднаних агентів. { -brand-short-name } зберігає під'єднання і дозволи агентів.
agents-paired-loading = Завантаження агентів…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Подробиці Tailscale
