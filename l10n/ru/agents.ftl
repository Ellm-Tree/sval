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

agents-ask-allow = Разрешить
agents-ask-deny = Запретить
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Запомнить для
agents-ask-site = Агент «{ $agent }» хочет открыть { $site }.
agents-ask-site-computer = Агент «{ $agent }» хочет открыть { $site } — службу на этом устройстве.
agents-ask-site-network = Агент «{ $agent }» хочет открыть { $site } — устройство в вашей локальной сети.
agents-ask-allow-all-sites = Разрешить все сайты
agents-ask-downloads = Агент «{ $agent }» хочет скачать файлы с { $site }.
agents-ask-downloads-always-allow = Всегда разрешать загрузки
agents-ask-downloads-always-deny = Всегда запрещать загрузки
agents-ask-downloads-always-allow-site = Всегда разрешать загрузки с { $site }
agents-ask-downloads-always-deny-site = Всегда запрещать загрузки с { $site }
agents-ask-uploads = Агент «{ $agent }» хочет отправить файлы с этого устройства на { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = «Разрешить» отправляет только эти файлы. «Всегда разрешать» также позволяет агенту { $agent } отправлять на { $site } файлы из { $folders } без повторного запроса, в соответствии с выбором ниже. О скрытых файлах запрос появляется всё равно. Сейчас { $agent } просит отправить:
agents-ask-uploads-always-allow = Всегда разрешать отправку
agents-ask-uploads-always-deny = Всегда запрещать отправку
agents-ask-uploads-always-allow-site = Всегда разрешать отправку на { $site }
agents-ask-uploads-always-deny-site = Всегда запрещать отправку на { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = «Всегда разрешать» действует на
agents-ask-uploads-folder-only = Только эту папку
agents-ask-uploads-subfolders = Эту папку и папки внутри неё
agents-ask-devtools = Агент «{ $agent }» хочет использовать инструменты разработчика на { $site }.
agents-ask-devtools-detail = { $agent } сможет читать сообщения консоли и сетевой трафик страниц { $site } и выполнять на этих страницах скрипты. Сообщения консоли, сетевой трафик и скрипты могут дать доступ к данным аккаунта, кодам для входа и тому, что вы вводите. { -brand-short-name } запомнит ваш ответ. Изменить ответ можно в разделе «Настройки» › «Агенты».
agents-ask-devtools-detail-site = { $agent } сможет читать сообщения консоли и сетевой трафик страниц { $site } и выполнять на этих страницах скрипты. Сообщения консоли, сетевой трафик и скрипты могут дать доступ к данным аккаунта, кодам для входа и тому, что вы вводите. { -brand-short-name } запомнит ваш ответ для { $site }. Изменить ответ можно в разделе «Настройки» › «Агенты».
agents-ask-markup = Агент «{ $agent }» хочет читать и добавлять заметки Markup на { $site }.
agents-ask-remove-notes = Агент «{ $agent }» хочет удалить заметки Markup, которые добавил не он.
agents-ask-remembered = { -brand-short-name } запомнит ваш ответ. Изменить ответ можно в разделе «Настройки» › «Агенты».
agents-ask-remembered-site = { -brand-short-name } запомнит ваш ответ для { $site }. Изменить ответ можно в разделе «Настройки» › «Агенты».

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [1] { -brand-short-name } заблокировал подменённый файл
        [one] { -brand-short-name } заблокировал подменённые файлы
        [few] { -brand-short-name } заблокировал подменённые файлы
        [many] { -brand-short-name } заблокировал подменённые файлы
       *[other] { -brand-short-name } заблокировал подменённые файлы
    }
agents-files-replaced =
    { $count ->
        [1] Агент «{ $agent }» запросил отправку файла { $files } на { $site }. После того как { -brand-short-name } проверил отправку, файл { $files } был подменён другим, поэтому { -brand-short-name } заблокировал подмену.
        [one] Агент «{ $agent }» запросил отправку файлов { $files } на { $site }. После того как { -brand-short-name } проверил отправку, файлы { $files } были подменены другими, поэтому { -brand-short-name } заблокировал подмену.
        [few] Агент «{ $agent }» запросил отправку файлов { $files } на { $site }. После того как { -brand-short-name } проверил отправку, файлы { $files } были подменены другими, поэтому { -brand-short-name } заблокировал подмену.
        [many] Агент «{ $agent }» запросил отправку файлов { $files } на { $site }. После того как { -brand-short-name } проверил отправку, файлы { $files } были подменены другими, поэтому { -brand-short-name } заблокировал подмену.
       *[other] Агент «{ $agent }» запросил отправку файлов { $files } на { $site }. После того как { -brand-short-name } проверил отправку, файлы { $files } были подменены другими, поэтому { -brand-short-name } заблокировал подмену.
    }
agents-files-replaced-settings = Настройки агентов
agents-files-replaced-dismiss = Закрыть

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Агент «{ $agent }» хочет открыть приложение с { $site }.
agents-ask-app-detail-named = { $site } просит открыть ссылку { $scheme } в приложении { $app }. «Разрешить» открывает только эту ссылку:
agents-ask-app-detail = { $site } просит открыть ссылку { $scheme } в другом приложении. «Разрешить» открывает только эту ссылку:
agents-ask-app-always-allow = Всегда разрешать ссылки { $scheme }
agents-ask-app-always-deny = Всегда запрещать ссылки { $scheme }
agents-ask-app-always-allow-site = Всегда разрешать ссылки { $scheme } с { $site }
agents-ask-app-always-deny-site = Всегда запрещать ссылки { $scheme } с { $site }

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
        [1] { $site } предлагает агенту «{ $agent }» { $count } инструмент: { $tools }. Разрешить агенту { $agent } видеть и использовать этот инструмент?
        [one] { $site } предлагает агенту «{ $agent }» { $count } инструмент: { $tools }. Разрешить агенту { $agent } видеть и использовать эти инструменты?
        [few] { $site } предлагает агенту «{ $agent }» { $count } инструмента: { $tools }. Разрешить агенту { $agent } видеть и использовать эти инструменты?
        [many] { $site } предлагает агенту «{ $agent }» { $count } инструментов: { $tools }. Разрешить агенту { $agent } видеть и использовать эти инструменты?
       *[other] { $site } предлагает агенту «{ $agent }» { $count } инструментов: { $tools }. Разрешить агенту { $agent } видеть и использовать эти инструменты?
    }
agents-ask-tools-more = { $site } предлагает агенту «{ $agent }» инструменты ({ $count }): { $tools } и ещё { $more }. Разрешить агенту { $agent } видеть и использовать эти инструменты?
agents-ask-tools-detail = Эти инструменты и их описания написал сайт { $site }. { -brand-short-name } по-прежнему спрашивает, прежде чем инструмент отправит что-либо, о чём ваши настройки для { $site } требуют спрашивать.
agents-ask-tool-call = Агент «{ $agent }» хочет использовать инструмент «{ $tool }» сайта { $site }.
agents-ask-tool-call-detail = Этот инструмент выполняется собственным кодом { $site } и может делать всё, что может ваш аккаунт на { $site }. { $site } описывает инструмент так: { $description }
agents-ask-tool-call-detail-undescribed = Этот инструмент выполняется собственным кодом { $site } и может делать всё, что может ваш аккаунт на { $site }. { $site } описывает инструмент так: (нет описания)
agents-ask-tool-call-sends = Инструмент отправит: { $sent }
agents-ask-tool-always-allow = Всегда разрешать «{ $tool }»
agents-ask-tool-always-allow-site = Всегда разрешать «{ $tool }» на { $site }
agents-ask-tools-always-deny = Всегда запрещать инструменты этого сайта
agents-ask-tools-always-deny-site = Всегда запрещать инструменты { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Агент «{ $agent }» собирается отправить:
agents-ask-writes-detail = Эти запросы отправлены в результате щелчка или ввода на странице. Разрешить их?
agents-ask-writes-detail-late = Страница, на которой агент щёлкал или вводил текст, отправила эти запросы после того, как агент закончил. Разрешить их?
# The last line of the list of requests.
agents-ask-writes-more = и ещё { $count }
agents-ask-writes-always-allow = Всегда разрешать изменения
agents-ask-writes-always-deny = Всегда запрещать изменения
agents-ask-writes-always-allow-sites = Всегда разрешать изменения на { $sites }
agents-ask-writes-always-deny-sites = Всегда запрещать изменения на { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Привязать агента «{ $agent }» к { -brand-short-name }?
agents-pair-detail = Агент получит отдельное окно и Workspace и сможет работать в этом Workspace у вас на глазах.
agents-pair-again = Агент «{ $agent }» уже был привязан раньше. Его Workspace и разрешения сохранились с прошлых сеансов.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Изолирован
agents-pair-asked-isolated = { $agent } просит изолированный Workspace. Агент начнёт работу без входа на какие-либо сайты.
agents-pair-asked-shared = { $agent } просит общий Workspace. Агент сможет пользоваться вашими входами на всех сайтах.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Вместо этого разрешить агенту пользоваться моими входами на сайты
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Вместо этого изолировать Workspace, чтобы агент начал без входа на сайты
agents-pair-deny = Запретить
agents-pair-allow = Привязать

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Задача: { $task }
agents-pair-fact-client = Клиент: { $client }
agents-pair-fact-dir = Запущен в: { $dir }
agents-pair-fact-started = Запущен: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } управляет этим Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } управляет этим Workspace.
agents-overlay-stopped = Вы остановили агента { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Вы остановили агента { $agent }. Агент не сможет действовать, пока вы не нажмёте «Возобновить».
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } ждёт вас: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Эта страница хочет, чтобы вы подтвердили, что вы человек. Для этого нажмите «Взять управление».
agents-overlay-take = Взять управление
agents-overlay-take-tooltip = Приостановить агента и самостоятельно пользоваться этим Workspace. Когда закончите, верните Workspace агенту.
agents-overlay-stop = Остановить агента
agents-overlay-stop-label = Остановить агента { $agent }
agents-overlay-stop-tooltip = Остановить агента и прервать то, что он делает. Агент не сможет действовать, пока вы не нажмёте «Возобновить».
agents-overlay-resume = Возобновить
agents-overlay-resume-label = Возобновить работу агента { $agent }
agents-overlay-resume-tooltip = Снова разрешить агенту действовать в этом Workspace.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Вежливый режим: не более { $rate } действия в секунду на каждом сайте
        [few] Вежливый режим: не более { $rate } действий в секунду на каждом сайте
        [many] Вежливый режим: не более { $rate } действий в секунду на каждом сайте
       *[other] Вежливый режим: не более { $rate } действий в секунду на каждом сайте
    }
agents-bar-you-control = Этим Workspace управляете вы.
agents-bar-give-back = Вернуть Workspace агенту { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Этим Workspace управляете вы. Кнопка «Вернуть Workspace агенту { $agent }» находится над страницей.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Щёлкает
agents-did-click = Щёлкнул
agents-doing-type = Вводит текст
agents-did-type = Ввёл текст
agents-doing-fill-form = Заполняет форму
agents-did-fill-form = Заполнил форму
agents-doing-select-option = Выбирает вариант
agents-did-select-option = Выбрал вариант
agents-doing-press-keys = Нажимает клавиши
agents-did-press-keys = Нажал клавиши
agents-doing-scroll = Прокручивает
agents-did-scroll = Прокрутил
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Отвечает странице
agents-did-answer-dialog = Ответил на диалог
agents-doing-upload = Отправляет файл
agents-did-upload = Отправил файл
agents-doing-read-notes = Читает заметки Markup
agents-did-read-notes = Прочитал заметки Markup
agents-doing-add-note = Добавляет заметку Markup
agents-did-add-note = Добавил заметку Markup
agents-doing-reply-note = Отвечает на заметку Markup
agents-did-reply-note = Ответил на заметку Markup
agents-doing-remove-note = Удаляет заметку Markup
agents-did-remove-note = Удалил заметку Markup
agents-doing-list-requests = Читает сетевые запросы
agents-did-list-requests = Прочитал сетевые запросы
agents-doing-read-request = Читает сетевой запрос
agents-did-read-request = Прочитал сетевой запрос
agents-doing-read-page = Читает страницу
agents-did-read-page = Прочитал страницу
# The agent takes a screenshot.
agents-doing-screenshot = Смотрит на страницу
agents-did-screenshot = Посмотрел на страницу
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Читает страницу
agents-did-read-new-page = Прочитал страницу
agents-doing-wait = Ждёт страницу
agents-did-wait = Дождался страницы
agents-doing-read-console = Читает консоль
agents-did-read-console = Прочитал консоль
agents-doing-run-script = Выполняет скрипт
agents-did-run-script = Выполнил скрипт
agents-doing-read-styles = Читает стили
agents-did-read-styles = Прочитал стили
agents-doing-open-tab = Открывает вкладку
agents-did-open-tab = Открыл вкладку
agents-doing-navigate = Переходит на страницу
agents-did-navigate = Перешёл на страницу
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

agents-access-heading = Доступ агентов
agents-access-switch = Разрешить ИИ-агентам использовать { -brand-short-name }
agents-status-off = Ни один ИИ-агент не может подключиться к { -brand-short-name }.
agents-status-on = Включено.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Включено. Привязан { $count } агент.
        [few] Включено. Привязано { $count } агента.
        [many] Включено. Привязано { $count } агентов.
       *[other] Включено. Привязано { $count } агентов.
    }
agents-status-on-none = Включено. Привязанных агентов пока нет.
agents-problem = Не удалось запустить доступ агентов.
agents-problem-file = Не удалось запустить доступ агентов: { -brand-short-name } не может прочитать свой список привязанных агентов.
agents-problem-directory = Не удалось запустить доступ агентов: { -brand-short-name } не может сделать свою папку агентов закрытой.
agents-page-tools-switch = Разрешить сайтам предлагать инструменты агентам
agents-page-tools-description = Сайт может предлагать ИИ-агентам действия, например поиск или добавление в корзину.
agents-page-tools-description-off = Сайт может предлагать ИИ-агентам действия, например поиск или добавление в корзину. Чтобы изменить эту настройку, включите доступ агентов.
agents-tailnet-switch = Разрешить ИИ-агентам в вашем tailnet использовать { -brand-short-name }
agents-tailnet-switch-off = Чтобы изменить эту настройку, включите доступ агентов.
agents-tailnet-switch-off-kept = { -brand-short-name } хранит ваши вход в Tailscale и настройки. Чтобы изменить эту настройку, включите доступ агентов.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Ограничения для всех агентов
agents-polite-rate-label = Ограничение скорости для вежливых агентов
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Пока на карточке агента отмечен «Вежливый режим», агент выполняет не больше этого числа действий в секунду на одном сайте.
agents-polite-rate-error = Введите целое число от 1 до 100.
agents-wait-label = Сколько агенты ждут вашего ответа
agents-wait-description = Когда агент просит что-то сделать, { -brand-short-name } показывает запрос, и агент ждёт вашего ответа в течение этого времени.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } минута
        [few] { $count } минуты
        [many] { $count } минут
       *[other] { $count } минут
    }
agents-wait-hours =
    { $count ->
        [one] { $count } час
        [few] { $count } часа
        [many] { $count } часов
       *[other] { $count } часов
    }
agents-retention-label = Удалять неиспользуемые Workspace агентов
agents-retention-description = Если ни один сеанс не использовал Workspace агента в течение этого времени, { -brand-short-name } удаляет этот Workspace вместе с его вкладками.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Через { $count } день
        [few] Через { $count } дня
        [many] Через { $count } дней
       *[other] Через { $count } дней
    }
agents-retention-never = Никогда
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Разрешить WebDriver использовать куки ваших Workspace
agents-webdriver-cookies-description = Вкладкам, которые открывает WebDriver, { -brand-short-name } даёт отдельный Workspace с отдельными куками. Если эта настройка включена, скрипты WebDriver получают ваши входы на сайты.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Не подключено.
agents-client-connected = Подключено.
agents-client-changed = В этом приложении есть запись { -brand-short-name }, которую вы изменили. «Подключить» заменит эту запись.
agents-client-moved = Это приложение указывает на { -brand-short-name }, который был перемещён. «Подключить» обновит запись в приложении.
agents-client-broken = Это приложение указывает на { -brand-short-name }, которого нет на этом устройстве. «Исправить» направит приложение на этот { -brand-short-name }.
agents-client-missing = Не найдено на этом устройстве.
agents-client-unreadable = { -brand-short-name } не может прочитать настройки этого приложения и поэтому оставляет их как есть.
agents-client-connect = Подключить
agents-client-connect-label = Подключить { $app }
agents-client-disconnect = Отключить
agents-client-disconnect-label = Отключить { $app }
agents-client-fix = Исправить
agents-client-fix-label = Исправить { $app }
agents-client-not-changed = { -brand-short-name } не смог изменить настройки { $app }. Чтобы добавить { -brand-short-name } вручную, используйте путь или JSON ниже.
agents-client-claude-code-connected = Claude Code подключён. Начните новый сеанс Claude Code, чтобы использовать { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code отключён. Начните новый сеанс Claude Code, чтобы он перестал использовать { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop подключён. Закройте и снова откройте Claude Desktop, чтобы использовать { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop отключён. Закройте и снова откройте Claude Desktop, чтобы он перестал использовать { -brand-short-name }.
agents-client-chatgpt-connected = Приложение ChatGPT и Codex подключены. Перезапустите приложение ChatGPT или Codex, чтобы использовать { -brand-short-name }.
agents-client-chatgpt-disconnected = Приложение ChatGPT и Codex отключены. Перезапустите приложение ChatGPT и Codex, чтобы оба перестали использовать { -brand-short-name }.
agents-client-cursor-connected = Cursor подключён. Перезапустите Cursor, чтобы использовать { -brand-short-name }.
agents-client-cursor-disconnected = Cursor отключён. Перезапустите Cursor, чтобы он перестал использовать { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe подключён. Начните новый сеанс Vibe, чтобы использовать { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe отключён. Начните новый сеанс Vibe, чтобы он перестал использовать { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME выводит каждое новое окно на передний план, поэтому, когда ИИ-приложение запускает { -brand-short-name }, { -brand-short-name } открывается поверх окна, в котором вы работаете. Чтобы { -brand-short-name } оставался позади этого окна, выполните { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Скопировано
agents-copy-failed = Не удалось скопировать. Текст выделен.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Привязанных агентов пока нет
agents-list-empty-body = В этом списке появляются агенты, которых вы привязали.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
        [few] { $count } Workspace.
        [many] { $count } Workspace.
       *[other] { $count } Workspace.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] У этого агента нет правил для сайтов.
        [one] У этого агента { $count } правило для сайтов.
        [few] У этого агента { $count } правила для сайтов.
        [many] У этого агента { $count } правил для сайтов.
       *[other] У этого агента { $count } правил для сайтов.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    На остальных сайтах для «Открывать страницы» выбрано { $open ->
        [allow] «Разрешить»
        [deny] «Запретить»
       *[ask] «Спрашивать»
    }, а для «Вносить изменения» — { $changes ->
        [allow] «Разрешить»
        [deny] «Запретить»
       *[ask] «Спрашивать»
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    На остальных сайтах для «Открывать страницы» выбрано { $open ->
        [allow] «Разрешить»
        [deny] «Запретить»
       *[ask] «Спрашивать»
    }, для «Вносить изменения» — { $changes ->
        [allow] «Разрешить»
        [deny] «Запретить»
       *[ask] «Спрашивать»
    }, а для «Инструменты сайтов» — { $tools ->
        [off] «Отключено»
        [on] «Включено»
       *[ask] «Спрашивать»
    }.
# A link to the agent's page.
agents-row-permissions = Разрешения
agents-row-permissions-label = Разрешения агента { $agent }
agents-row-unpair = Отвязать
agents-row-unpair-label = Отвязать агента { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Агенты
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Настройки
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Разрешения
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Отвязка
agents-page-unpair-note = При отвязке агент отключается, а его разрешения удаляются.
agents-page-unpair = Отвязать агента { $agent }
agents-unpair-title = Отвязать агента { $agent }?
agents-unpair-body = Агент { $agent } отключится сразу, а { -brand-short-name } удалит разрешения агента. Чтобы снова использовать { -brand-short-name }, агента придётся привязать заново.
agents-unpair-ok = Отвязать
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [1] Также удалить Workspace этого агента вместе с вкладками
        [one] Также удалить { $count } Workspace этого агента вместе с вкладками
        [few] Также удалить { $count } Workspace этого агента вместе с вкладками
        [many] Также удалить { $count } Workspace этого агента вместе с вкладками
       *[other] Также удалить { $count } Workspace этого агента вместе с вкладками
    }
agents-unpaired = Агент { $agent } отвязан. Соединение агента закрыто.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Безымянный Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Спрашивать
agents-setting-allow = Разрешить
agents-setting-deny = Запретить
agents-every-site = Все сайты
agents-every-site-note = Сайт, у которого ниже есть собственное правило, следует этому правилу в тех настройках, которые правило меняет.
agents-open-name = Открывать страницы
agents-open-every-label = Открывать страницы на всех сайтах
agents-open-every-ask = { -brand-short-name } спрашивает вас, когда агент впервые открывает сайт, и ваш ответ становится собственным правилом этого сайта.
agents-open-every-allow = Агент открывает и читает страницы сайтов без запроса, кроме служб на этом устройстве и других устройств в вашей локальной сети.
agents-open-every-deny = Агент не может открыть сайт, у которого нет собственного правила.
agents-changes-name = Вносить изменения
agents-changes-every-label = Вносить изменения на всех сайтах
agents-changes-every-ask = { -brand-short-name } спрашивает вас, прежде чем агент отправит форму или внесёт другое изменение на сайте.
agents-changes-every-allow = Агент отправляет формы и вносит другие изменения на сайтах без запроса.
agents-changes-every-deny = Агент не может отправлять формы и вносить другие изменения на сайтах.
agents-tools-heading = Инструменты сайтов
agents-tools-label = Инструменты сайтов для этого агента
agents-tools-off = Отключено
agents-tools-ask = Спрашивать
agents-tools-on = Включено
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Отключено: этот агент не видит инструментов ни одного сайта. { -brand-short-name } сохраняет настройки этого агента для отдельных сайтов и запомненные инструменты.
agents-tools-ask-note = Спрашивать: { -brand-short-name } спрашивает вас перед каждым вызовом инструмента этим агентом. Собственное правило сайта ниже может разрешить или заблокировать инструменты этого сайта.
agents-tools-on-note = Включено: вызовы инструментов следуют уровню доступа к сайту. Запомненные инструменты выполняются без запроса. Собственное правило сайта ниже может разрешить или заблокировать инструменты этого сайта.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Включите «Разрешить сайтам предлагать инструменты агентам», чтобы этот агент мог использовать инструменты, которые предлагают сайты.
agents-tools-hint-go = Перейти в «Настройки» › «Агенты»
agents-notes-heading = Заметки Markup
agents-notes-remove-label = Удалять заметки, которые добавил не агент
agents-notes-remove-what = Может ли агент удалять заметки, которые добавили вы, другие люди или другие агенты.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Сайты с собственными правилами
agents-rules-add = Добавить сайт
agents-rules-empty-title = Правил для сайтов пока нет
agents-rules-empty-body = Здесь в виде правил появляются ваши ответы на запросы { -brand-short-name }.
agents-rules-search = Найти правило для сайта
# The name of the choice of which rules the list shows.
agents-rules-filter = Показывать
agents-rules-filter-all = Все правила
agents-rules-filter-open-allowed = Открывать страницы разрешено
agents-rules-filter-open-denied = Открывать страницы запрещено
agents-rules-filter-changes-allowed = Вносить изменения разрешено
agents-rules-filter-changes-denied = Вносить изменения запрещено
agents-rules-filter-files = С правилом для файлов, инструментов разработчика или приложений
agents-rules-filter-tools = Инструменты сайта разрешены
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Нет правил, подходящих под «{ $query }».
agents-rules-none-of-kind = Правил такого вида нет.
agents-rules-clear = Очистить
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Показать ещё { $count }
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Только что добавлено
# Opens a rule's settings.
agents-rule-change = Изменить правило
agents-rule-label = Правило для { $site }
agents-rule-remove = Удалить правило
agents-rule-remove-label = Удалить правило для { $site }
agents-rule-removed = Правило для { $site } удалено. Теперь там действуют настройки по умолчанию.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Правило для { $site } удалено. Теперь там действует правило для { $parent }.
agents-not-saved = { -brand-short-name } не смог сохранить это изменение.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Агент может { $can }.
agents-rule-summary-cannot = Агент не может { $cannot }.
agents-rule-summary-both = Агент может { $can }, но не может { $cannot }.
agents-rule-can-open = открывать страницы сайта
agents-rule-cannot-open = открывать страницы сайта
agents-rule-can-changes = вносить изменения
agents-rule-cannot-changes = вносить изменения
agents-rule-can-download = скачивать файлы
agents-rule-cannot-download = скачивать файлы
agents-rule-can-upload =
    { $count ->
        [one] отправлять файлы из { $count } папки
        [few] отправлять файлы из { $count } папок
        [many] отправлять файлы из { $count } папок
       *[other] отправлять файлы из { $count } папок
    }
agents-rule-cannot-upload = отправлять файлы
agents-rule-can-devtools = использовать инструменты разработчика
agents-rule-cannot-devtools = использовать инструменты разработчика
agents-rule-can-markup = использовать заметки Markup
agents-rule-cannot-markup = использовать заметки Markup
agents-rule-can-apps =
    { $count ->
        [one] открывать { $count } другое приложение
        [few] открывать { $count } других приложения
        [many] открывать { $count } других приложений
       *[other] открывать { $count } других приложений
    }
agents-rule-cannot-apps =
    { $count ->
        [one] открывать { $count } другое приложение
        [few] открывать { $count } других приложения
        [many] открывать { $count } других приложений
       *[other] открывать { $count } других приложений
    }
agents-rule-cannot-any-app = открывать другие приложения
agents-rule-can-tools = использовать инструменты сайта
agents-rule-cannot-tools = использовать инструменты сайта
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } запомнил инструментов сайта: { $count }.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Как на всех сайтах ({ $answer ->
        [allow] Разрешить
        [deny] Запретить
       *[ask] Спрашивать
    })
agents-rule-open-what = Может ли агент открывать и читать страницы сайта.
agents-rule-open-label = Открывать страницы на { $site }
agents-rule-changes-what = Может ли агент отправлять формы и вносить другие изменения на сайте.
agents-rule-changes-label = Вносить изменения на { $site }
agents-rule-downloads-name = Загрузки
agents-rule-downloads-what = Может ли агент сохранять файлы с сайта на это устройство.
agents-rule-downloads-label = Загрузки на { $site }
agents-rule-uploads-name = Отправка файлов
agents-rule-uploads-what = Может ли агент отправлять файлы с этого устройства на сайт.
agents-rule-uploads-label = Отправка файлов на { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Разрешить из { $count } папки
        [few] Разрешить из { $count } папок
        [many] Разрешить из { $count } папок
       *[other] Разрешить из { $count } папок
    }
agents-rule-devtools-name = Инструменты разработчика
agents-rule-devtools-what = Может ли агент читать сообщения консоли и сетевой трафик страниц сайта и выполнять на этих страницах скрипты.
agents-rule-devtools-label = Инструменты разработчика на { $site }
agents-rule-markup-name = Заметки Markup
agents-rule-markup-what = Может ли агент читать заметки на страницах сайта, добавлять заметки и ответы, отмечать задачи выполненными и удалять собственные заметки.
agents-rule-markup-label = Заметки Markup на { $site }
agents-rule-apps-name = Приложения
agents-rule-apps-what = Может ли агент открывать ссылки с сайта в другом приложении, например в Zoom.
agents-rule-apps-label = Приложения на { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } приложение
        [few] { $count } приложения
        [many] { $count } приложений
       *[other] { $count } приложений
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Ссылки { $scheme } с { $site }
agents-rule-tools-name = Инструменты сайта
agents-rule-tools-what = Может ли агент использовать инструменты, которые сайт предлагает агентам.
agents-rule-tools-label = Инструменты сайта на { $site }
agents-rule-tools-allowed = Разрешены
agents-rule-tools-blocked = Заблокированы
agents-rule-tools-cannot-open = Агент не может открыть { $site }, поэтому { $site } не может предлагать агенту инструменты.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Инструменты на { $site } заблокированы. Забыт { $count } запомненный инструмент.
        [few] Инструменты на { $site } заблокированы. Забыто { $count } запомненных инструмента.
        [many] Инструменты на { $site } заблокированы. Забыто { $count } запомненных инструментов.
       *[other] Инструменты на { $site } заблокированы. Забыто { $count } запомненных инструментов.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Забыт { $count } запомненный инструмент на { $site }.
        [few] Забыто { $count } запомненных инструмента на { $site }.
        [many] Забыто { $count } запомненных инструментов на { $site }.
       *[other] Забыто { $count } запомненных инструментов на { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Запомненные инструменты
agents-remembered-label = Запомненные инструменты на { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Пока нет. { -brand-short-name } запоминает инструмент, когда вы выбираете «Всегда разрешать» в запросе об этом инструменте. Запрос появляется, пока для этого агента в настройке «Инструменты сайтов» выбрано «Включено».
agents-remembered-only-on = { -brand-short-name } использует запомненные инструменты, только пока для этого агента в настройке «Инструменты сайтов» выбрано «Включено».
agents-remembered-remove-label = Удалить «{ $tool }» с { $site }
agents-remembered-forgot = Инструмент «{ $tool }» на { $site } забыт. В следующий раз { -brand-short-name } спросит.
agents-upload-folders-title = Папки для отправки
agents-upload-folders-label = Папки для отправки на { $site }
agents-upload-folder-remove-label = Удалить { $path } для { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = и вложенные папки
agents-upload-folder-only = только эта папка
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Только эта папка
agents-upload-folder-narrow-label = Разрешить только файлы непосредственно из { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Сайт или адрес
agents-add-name = Добавление правила для сайта
agents-add-error = Введите сайт, например ebay.co.uk, или вставьте адрес.
agents-add-open-label = Открывать страницы на новом сайте
agents-add-open-allow = Открывать страницы: Разрешить
agents-add-open-deny = Открывать страницы: Запретить
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Действует на
agents-add-scope-site = Весь сайт
agents-add-empty = Введите сайт или вставьте адрес из вкладки агента.
agents-add-exists = Для { $name } уже есть правило.
agents-add-show-rule = Показать правило
agents-add-covers-host = Правило действует на { $name } и все адреса внутри.
agents-add-covers-suffix = Правило действует только на { $site }. У каждого сайта внутри { $site }, например example.{ $site }, свои правила.
agents-add-covers-site = Правило действует на { $site } и все адреса внутри.
agents-add-covers-site-example = Правило действует на { $site } и все адреса внутри, например www.{ $site }.
agents-add-covers-site-unless = Правило действует на { $site } и все адреса внутри, кроме адресов с собственным правилом.
agents-add-covers-site-example-unless = Правило действует на { $site } и все адреса внутри, например www.{ $site }, кроме адресов с собственным правилом.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } входит в { $site }.
agents-added = Добавлено: { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Включено. Подключено к { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Включено. Подключено к { $tailnet } как { $login }.
agents-tailnet-connecting = Подключение к вашему tailnet…
agents-tailnet-failed = Помощник Tailscale для { -brand-short-name } не смог подключиться к вашему tailnet.
agents-tailnet-sign-in = Войти в Tailscale
agents-tailnet-sign-in-key = Войти с помощью файла ключа аутентификации…
agents-tailnet-sign-in-failed = { -brand-short-name } не смог получить от Tailscale ссылку для входа. Повторите попытку.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Выберите файл ключа аутентификации Tailscale
agents-tailnet-key-failed = { -brand-short-name } не смог войти с помощью ключа аутентификации. Повторите попытку.
agents-tailnet-turn-on-failed = Не удалось включить доступ агентов через Tailscale. Проверьте, что это устройство разрешает помощнику Tailscale для { -brand-short-name } запускаться при входе в систему, и повторите попытку.
agents-tailnet-turn-off-failed = { -brand-short-name } не смог полностью отключить доступ агентов через Tailscale. Повторите попытку.
agents-tailnet-off-title = Отключить доступ агентов через Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } покинет ваш tailnet и сотрёт данные для входа и все настройки из раздела «Подробности Tailscale»: кто может подключаться, что агенты могут делать на сайтах, сайты из раздела «Дополнительно» и приложения, которые подключались.
agents-tailnet-off-ok = Отключить и стереть
agents-tailnet-helper-note = Помощник Tailscale для { -brand-short-name } сохраняет доступ агентов через Tailscale включённым после выхода из { -brand-short-name } и снова запускается, когда вы входите в систему на этом устройстве.
agents-tailnet-save-failed = { -brand-short-name } не смог сохранить изменение. Повторите попытку.
agents-tailnet-list-not-sent = { -brand-short-name } сохранил изменение, но помощник Tailscale для { -brand-short-name } не получил новый список тех, кто может подключаться. Повторите попытку.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Агенты в вашем tailnet могут обращаться к { -brand-short-name } по этому адресу:
agents-tailnet-address-label = Адрес { -brand-short-name } в tailnet
agents-tailnet-address-copy-label = Копировать адрес { -brand-short-name } в tailnet
agents-tailnet-copy = Копировать
agents-tailnet-apps-setup = Инструкции по настройке для ИИ-приложений
agents-tailnet-app-claude-code-note = Выполните эту команду в терминале.
agents-tailnet-app-cursor-note = Добавьте это в файл mcp.json приложения Cursor.
agents-tailnet-app-codex-note = Добавьте это в файл config.toml приложения Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Другие приложения
agents-tailnet-app-other-note = В приложении, которое запускает только локальные MCP-серверы, добавьте сервер, который выполняет эту команду.
agents-tailnet-config-label = Конфигурация для { $app }
agents-tailnet-config-copy-label = Копировать конфигурацию для { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Кто может подключаться
agents-tailnet-who-people = Устройства этих людей
agents-tailnet-who-devices = А также эти устройства
agents-tailnet-who-select-all = Выбрать все
agents-tailnet-who-select-none = Никого
agents-tailnet-who-you = Вы
agents-tailnet-who-you-login = Вы ({ $login })
agents-tailnet-who-tag = Устройства с тегом { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Устройства с тегом { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Никого
agents-tailnet-picked-none-added = Ничего не добавлено
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } человек
        [few] { $count } человека
        [many] { $count } человек
       *[other] { $count } человек
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } тег
        [few] { $count } тега
        [many] { $count } тегов
       *[other] { $count } тегов
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } устройство
        [few] { $count } устройства
        [many] { $count } устройств
       *[other] { $count } устройств
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } и { $second }
agents-tailnet-picked-three = { $first }, { $second } и { $third }
agents-tailnet-tag-warning = Подключаться может любое устройство с этим тегом, включая устройства, добавленные позже.
agents-tailnet-user-warning = Устройства этого человека получают тот же доступ, что и ваши устройства.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Что агенты могут делать на сайтах
agents-tailnet-access-full = Чтение и действия
agents-tailnet-access-full-description = Агенты могут открывать любой сайт, который вы не заблокировали, щёлкать, вводить текст и отправлять формы.
agents-tailnet-access-read-only = Только чтение
agents-tailnet-access-read-only-description = Агенты могут открывать любой сайт, который вы не заблокировали, и читать страницы сайта, но не могут щёлкать, вводить текст и отправлять формы.
agents-tailnet-downloads-switch = Агенты могут скачивать файлы
agents-tailnet-uploads-switch = Агенты могут отправлять файлы из выбранной папки
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Выберите папку, из которой агенты могут отправлять файлы
agents-tailnet-uploads-folder = Агенты могут отправлять файлы из { $folder }.
agents-tailnet-devtools-switch = Агенты могут использовать инструменты разработчика
agents-tailnet-isolated-switch = Агенты работают в изолированном Workspace
agents-tailnet-isolated-note = У изолированного Workspace свои входы на сайты и куки, поэтому агенты не могут пользоваться вашими.
agents-tailnet-combination-warning = Агенты действуют на сайтах с вашими входами, поэтому любая страница, которую читает агент, может обманом заставить агента сделать что-то в ваших аккаунтах, пока никто не смотрит.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Сайты, которыми могут пользоваться агенты
agents-tailnet-sites-use-empty = На всех сайтах агенты следуют настройкам выше. Добавьте сайт, чтобы задать для него собственные настройки.
agents-tailnet-sites-local-note = Чтобы агенты могли обращаться к устройству в вашей локальной сети, добавьте адрес этого устройства, например 192.168.1.7.
agents-tailnet-sites-blocked-heading = Сайты, которые агенты не могут открывать
agents-tailnet-sites-blocked-empty = Ни один сайт не заблокирован.
agents-tailnet-sites-add = Добавить сайт…
agents-tailnet-sites-edit = Изменить…
agents-tailnet-sites-edit-label = Изменить { $site }
agents-tailnet-sites-remove = Удалить
agents-tailnet-sites-remove-label = Удалить { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Агенты могут { $allowed }.
agents-tailnet-site-summary-none = { $level }. Без загрузок, отправки файлов и инструментов разработчика.
agents-tailnet-site-can-download = скачивать файлы
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = отправлять файлы из { $folder }
agents-tailnet-site-can-devtools = использовать инструменты разработчика на сайте
agents-tailnet-dialog-use-title = Сайты, которыми могут пользоваться агенты
agents-tailnet-dialog-blocked-title = Сайты, которые агенты не могут открывать
agents-tailnet-dialog-site = Сайт
agents-tailnet-dialog-site-error = Введите сайт, например example.com, или адрес, например 192.168.1.7.
agents-tailnet-dialog-access = Доступ
agents-tailnet-dialog-downloads = Загрузки
agents-tailnet-dialog-uploads = Отправка файлов
agents-tailnet-dialog-devtools = Инструменты разработчика
agents-tailnet-dialog-allow = Разрешить
agents-tailnet-dialog-deny = Запретить
agents-tailnet-dialog-add = Добавить
agents-tailnet-dialog-save = Сохранить
agents-tailnet-dialog-cancel = Отмена

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Приложения, которые подключались
agents-tailnet-entries-empty = Пока не подключалось ни одно приложение.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } на устройстве «{ $device }»
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
        [few] { $count } Workspace
        [many] { $count } Workspace
       *[other] { $count } Workspace
    }
agents-tailnet-entry-stop = Остановить
agents-tailnet-entry-stop-label = Остановить: { $name }
agents-tailnet-entry-resume = Возобновить
agents-tailnet-entry-resume-label = Возобновить: { $name }
agents-tailnet-entry-delete = Удалить все Workspace
agents-tailnet-entry-delete-label = Удалить все Workspace приложения: { $name }
agents-tailnet-delete-title =
    { $count ->
        [1] Удалить Workspace приложения: { $name }?
        [one] Удалить { $count } Workspace приложения: { $name }?
        [few] Удалить { $count } Workspace приложения: { $name }?
        [many] Удалить { $count } Workspace приложения: { $name }?
       *[other] Удалить { $count } Workspace приложения: { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [1] { -brand-short-name } удалит и все вкладки в этом Workspace.
        [one] { -brand-short-name } удалит и все вкладки в этих Workspace.
        [few] { -brand-short-name } удалит и все вкладки в этих Workspace.
        [many] { -brand-short-name } удалит и все вкладки в этих Workspace.
       *[other] { -brand-short-name } удалит и все вкладки в этих Workspace.
    }
agents-tailnet-delete-ok = Удалить

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Подключение ИИ-приложения
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Инструкции по настройке для ИИ-приложений
# Connect is the button beside each app in the list.
agents-clients-note = «Подключить» добавляет { -brand-short-name } в настройки приложения, чтобы приложение могло использовать { -brand-short-name }, пока доступ агентов включён.
agents-clients-other-heading = Другие приложения
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = В другом приложении, которое запускает локальные MCP-серверы, добавьте сервер с именем sval, который запускает этот файл, или вставьте этот JSON в конфигурацию приложения.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Путь к sval-mcp
agents-clients-copy-path = Копировать
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Конфигурация MCP для { -brand-short-name }
agents-clients-copy-json = Копировать JSON
agents-paired-heading = Привязанные агенты
agents-paired-off = Доступ агентов отключён. Включите доступ агентов, чтобы видеть и менять привязанных агентов. { -brand-short-name } сохраняет привязки и разрешения агентов.
agents-paired-loading = Загрузка агентов…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Подробности Tailscale
