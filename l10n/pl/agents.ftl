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

agents-ask-allow = Zezwól
agents-ask-deny = Odmów
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Zapamiętaj dla
agents-ask-site = Agent „{ $agent }” chce otworzyć { $site }.
agents-ask-site-computer = Agent „{ $agent }” chce otworzyć { $site }, usługę na tym urządzeniu.
agents-ask-site-network = Agent „{ $agent }” chce otworzyć { $site }, urządzenie w Twojej sieci lokalnej.
agents-ask-allow-all-sites = Zezwól na wszystkie witryny
agents-ask-downloads = Agent „{ $agent }” chce pobrać pliki z { $site }.
agents-ask-downloads-always-allow = Zawsze zezwalaj na pobieranie
agents-ask-downloads-always-deny = Zawsze odmawiaj pobierania
agents-ask-downloads-always-allow-site = Zawsze zezwalaj na pobieranie z { $site }
agents-ask-downloads-always-deny-site = Zawsze odmawiaj pobierania z { $site }
agents-ask-uploads = Agent „{ $agent }” chce wysłać pliki z tego urządzenia do { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Zezwól wysyła tylko te pliki. Zawsze zezwalaj pozwala też agentowi { $agent } wysyłać do { $site } pliki z { $folders } bez ponownego pytania, zgodnie z wyborem poniżej. O ukryte pliki agent nadal musi pytać. Teraz { $agent } prosi o wysłanie:
agents-ask-uploads-always-allow = Zawsze zezwalaj na wysyłanie
agents-ask-uploads-always-deny = Zawsze odmawiaj wysyłania
agents-ask-uploads-always-allow-site = Zawsze zezwalaj na wysyłanie do { $site }
agents-ask-uploads-always-deny-site = Zawsze odmawiaj wysyłania do { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Zawsze zezwalaj obejmuje
agents-ask-uploads-folder-only = Tylko ten folder
agents-ask-uploads-subfolders = Ten folder i foldery w środku
agents-ask-devtools = Agent „{ $agent }” chce używać narzędzi dla programistów na { $site }.
agents-ask-devtools-detail = { $agent } może odczytywać komunikaty konsoli i ruch sieciowy stron witryny { $site } oraz uruchamiać na nich skrypty. Komunikaty konsoli, ruch sieciowy i skrypty mogą dać dostęp do danych konta, kodów logowania i tego, co wpisujesz. { -brand-short-name } zapamięta Twoją odpowiedź. Możesz ją zmienić w Ustawienia › Agenci.
agents-ask-devtools-detail-site = { $agent } może odczytywać komunikaty konsoli i ruch sieciowy stron witryny { $site } oraz uruchamiać na nich skrypty. Komunikaty konsoli, ruch sieciowy i skrypty mogą dać dostęp do danych konta, kodów logowania i tego, co wpisujesz. { -brand-short-name } zapamięta Twoją odpowiedź dla { $site }. Możesz ją zmienić w Ustawienia › Agenci.
agents-ask-markup = Agent „{ $agent }” chce odczytywać i dodawać notatki Markup na { $site }.
agents-ask-remove-notes = Agent „{ $agent }” chce usunąć notatki Markup, których sam nie dodał.
agents-ask-remembered = { -brand-short-name } zapamięta Twoją odpowiedź. Możesz ją zmienić w Ustawienia › Agenci.
agents-ask-remembered-site = { -brand-short-name } zapamięta Twoją odpowiedź dla { $site }. Możesz ją zmienić w Ustawienia › Agenci.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } zablokował podmieniony plik
        [few] { -brand-short-name } zablokował podmienione pliki
       *[many] { -brand-short-name } zablokował podmienione pliki
    }
agents-files-replaced =
    { $count ->
        [one] Agent „{ $agent }” poprosił o wysłanie { $files } do { $site }. Po tym, jak { -brand-short-name } sprawdził wysyłanie, inny plik zastąpił { $files }, więc { -brand-short-name } zablokował podmieniony plik.
        [few] Agent „{ $agent }” poprosił o wysłanie { $files } do { $site }. Po tym, jak { -brand-short-name } sprawdził wysyłanie, inne pliki zastąpiły { $files }, więc { -brand-short-name } zablokował podmienione pliki.
       *[many] Agent „{ $agent }” poprosił o wysłanie { $files } do { $site }. Po tym, jak { -brand-short-name } sprawdził wysyłanie, inne pliki zastąpiły { $files }, więc { -brand-short-name } zablokował podmienione pliki.
    }
agents-files-replaced-settings = Ustawienia agentów
agents-files-replaced-dismiss = Zamknij

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = Agent „{ $agent }” chce otworzyć aplikację z { $site }.
agents-ask-app-detail-named = { $site } prosi o otwarcie odnośnika typu { $scheme } w aplikacji { $app }. Zezwól otwiera tylko ten odnośnik:
agents-ask-app-detail = { $site } prosi o otwarcie odnośnika typu { $scheme } w innej aplikacji. Zezwól otwiera tylko ten odnośnik:
agents-ask-app-always-allow = Zawsze zezwalaj na odnośniki typu { $scheme }
agents-ask-app-always-deny = Zawsze odmawiaj odnośnikom typu { $scheme }
agents-ask-app-always-allow-site = Zawsze zezwalaj na odnośniki typu { $scheme } z { $site }
agents-ask-app-always-deny-site = Zawsze odmawiaj odnośnikom typu { $scheme } z { $site }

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
        [one] { $site } oferuje agentowi „{ $agent }” { $count } narzędzie: { $tools }. Pozwolić agentowi { $agent } widzieć to narzędzie i go używać?
        [few] { $site } oferuje agentowi „{ $agent }” { $count } narzędzia: { $tools }. Pozwolić agentowi { $agent } widzieć te narzędzia i ich używać?
       *[many] { $site } oferuje agentowi „{ $agent }” { $count } narzędzi: { $tools }. Pozwolić agentowi { $agent } widzieć te narzędzia i ich używać?
    }
agents-ask-tools-more = { $site } oferuje agentowi „{ $agent }” narzędzia (łącznie { $count }): { $tools } i jeszcze { $more }. Pozwolić agentowi { $agent } widzieć te narzędzia i ich używać?
agents-ask-tools-detail = Te narzędzia i ich opisy napisała witryna { $site }. { -brand-short-name } i tak zapyta, zanim narzędzie wyśle coś, o co każą pytać Twoje ustawienia dla { $site }.
agents-ask-tool-call = Agent „{ $agent }” chce użyć narzędzia „{ $tool }” witryny { $site }.
agents-ask-tool-call-detail = To narzędzie uruchamia własny kod witryny { $site }, a narzędzie może zrobić wszystko, co może Twoje konto na { $site }. { $site } opisuje to narzędzie tak: { $description }
agents-ask-tool-call-detail-undescribed = To narzędzie uruchamia własny kod witryny { $site }, a narzędzie może zrobić wszystko, co może Twoje konto na { $site }. { $site } opisuje to narzędzie tak: (brak opisu)
agents-ask-tool-call-sends = Narzędzie wysłałoby: { $sent }
agents-ask-tool-always-allow = Zawsze zezwalaj na „{ $tool }”
agents-ask-tool-always-allow-site = Zawsze zezwalaj na „{ $tool }” na { $site }
agents-ask-tools-always-deny = Zawsze odmawiaj narzędziom tej witryny
agents-ask-tools-always-deny-site = Zawsze odmawiaj narzędziom witryny { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = Agent „{ $agent }” zaraz wyśle:
agents-ask-writes-detail = Kliknięcie lub pisanie na stronie spowodowało wysłanie tych żądań. Zezwolić na nie?
agents-ask-writes-detail-late = Strona, na której agent klikał lub pisał, wysłała te żądania już po zakończeniu jego pracy. Zezwolić na nie?
# The last line of the list of requests.
agents-ask-writes-more = i jeszcze { $count }
agents-ask-writes-always-allow = Zawsze zezwalaj na zapisy
agents-ask-writes-always-deny = Zawsze odmawiaj zapisów
agents-ask-writes-always-allow-sites = Zawsze zezwalaj na zapisy na { $sites }
agents-ask-writes-always-deny-sites = Zawsze odmawiaj zapisów na { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Sparować agenta „{ $agent }” z { -brand-short-name(case: "ins") }?
agents-pair-detail = Agent dostaje osobne okno i Workspace oraz może przeglądać w tym Workspace’ie, a Ty to widzisz.
agents-pair-again = Agent „{ $agent }” był już sparowany. Workspace’y i uprawnienia z poprzednich sesji są zachowane.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Izolowany
agents-pair-asked-isolated = { $agent } prosi o izolowany Workspace. Agent zaczyna bez logowania na jakiejkolwiek witrynie.
agents-pair-asked-shared = { $agent } prosi o wspólny Workspace. Agent może używać Twoich logowań na każdej witrynie.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Zamiast tego pozwól agentowi używać moich logowań
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Zamiast tego izoluj Workspace, żeby agent zaczynał bez logowań
agents-pair-deny = Odmów
agents-pair-allow = Sparuj

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Zadanie: { $task }
agents-pair-fact-client = Klient: { $client }
agents-pair-fact-dir = Uruchomiono w: { $dir }
agents-pair-fact-started = Uruchomiono: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } kontroluje ten Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } kontroluje ten Workspace.
agents-overlay-stopped = Zatrzymano agenta { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Zatrzymano agenta { $agent }. Agent nie może działać, dopóki nie naciśniesz Wznów.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } czeka na Ciebie: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Ta strona chce potwierdzenia, że jesteś człowiekiem. Przejmij kontrolę, aby to zrobić.
agents-overlay-take = Przejmij kontrolę
agents-overlay-take-tooltip = Wstrzymaj agenta i używaj tego Workspace’a samodzielnie. Gdy skończysz, oddaj Workspace agentowi.
agents-overlay-stop = Zatrzymaj agenta
agents-overlay-stop-label = Zatrzymaj agenta { $agent }
agents-overlay-stop-tooltip = Zatrzymaj agenta i przerwij to, co robi. Agent nie może znowu działać, dopóki nie naciśniesz Wznów.
agents-overlay-resume = Wznów
agents-overlay-resume-label = Wznów agenta { $agent }
agents-overlay-resume-tooltip = Pozwól agentowi znowu działać w tym Workspace’ie.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Działaj grzecznie: najwyżej { $rate } działanie na sekundę na każdej witrynie
        [few] Działaj grzecznie: najwyżej { $rate } działania na sekundę na każdej witrynie
       *[many] Działaj grzecznie: najwyżej { $rate } działań na sekundę na każdej witrynie
    }
agents-bar-you-control = Kontrolujesz ten Workspace.
agents-bar-give-back = Oddaj Workspace agentowi { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Kontrolujesz ten Workspace. Przycisk Oddaj Workspace agentowi { $agent } jest nad stroną.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Klikanie
agents-did-click = Kliknięto
agents-doing-type = Pisanie
agents-did-type = Wpisano tekst
agents-doing-fill-form = Wypełnianie formularza
agents-did-fill-form = Wypełniono formularz
agents-doing-select-option = Wybieranie opcji
agents-did-select-option = Wybrano opcję
agents-doing-press-keys = Naciskanie klawiszy
agents-did-press-keys = Naciśnięto klawisze
agents-doing-scroll = Przewijanie
agents-did-scroll = Przewinięto
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Odpowiadanie stronie
agents-did-answer-dialog = Odpowiedziano w oknie dialogowym
agents-doing-upload = Wysyłanie pliku
agents-did-upload = Wysłano plik
agents-doing-read-notes = Odczytywanie notatek Markup
agents-did-read-notes = Odczytano notatki Markup
agents-doing-add-note = Dodawanie notatki Markup
agents-did-add-note = Dodano notatkę Markup
agents-doing-reply-note = Odpowiadanie na notatkę Markup
agents-did-reply-note = Odpowiedziano na notatkę Markup
agents-doing-remove-note = Usuwanie notatki Markup
agents-did-remove-note = Usunięto notatkę Markup
agents-doing-list-requests = Odczytywanie żądań sieciowych
agents-did-list-requests = Odczytano żądania sieciowe
agents-doing-read-request = Odczytywanie żądania sieciowego
agents-did-read-request = Odczytano żądanie sieciowe
agents-doing-read-page = Czytanie strony
agents-did-read-page = Przeczytano stronę
# The agent takes a screenshot.
agents-doing-screenshot = Oglądanie strony
agents-did-screenshot = Obejrzano stronę
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Czytanie strony
agents-did-read-new-page = Przeczytano stronę
agents-doing-wait = Oczekiwanie na stronę
agents-did-wait = Zaczekano na stronę
agents-doing-read-console = Odczytywanie konsoli
agents-did-read-console = Odczytano konsolę
agents-doing-run-script = Uruchamianie skryptu
agents-did-run-script = Uruchomiono skrypt
agents-doing-read-styles = Odczytywanie stylów
agents-did-read-styles = Odczytano style
agents-doing-open-tab = Otwieranie karty
agents-did-open-tab = Otwarto kartę
agents-doing-navigate = Przechodzenie do strony
agents-did-navigate = Otwarto stronę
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

agents-access-heading = Dostęp agentów
agents-access-switch = Pozwalaj agentom AI używać { -brand-short-name(case: "gen") }
agents-status-off = Żaden agent AI nie może połączyć się z { -brand-short-name(case: "ins") }.
agents-status-on = Włączone.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Włączone. Sparowano { $count } agenta.
        [few] Włączone. Sparowano { $count } agentów.
       *[many] Włączone. Sparowano { $count } agentów.
    }
agents-status-on-none = Włączone. Nie sparowano jeszcze żadnego agenta.
agents-problem = Nie udało się uruchomić dostępu agentów.
agents-problem-file = Nie udało się uruchomić dostępu agentów: { -brand-short-name } nie może odczytać swojej listy sparowanych agentów.
agents-problem-directory = Nie udało się uruchomić dostępu agentów: { -brand-short-name } nie może uczynić swojego folderu agentów prywatnym.
agents-page-tools-switch = Pozwalaj witrynom oferować narzędzia agentom
agents-page-tools-description = Witryna może oferować agentom AI działania, takie jak wyszukiwanie czy dodawanie do koszyka.
agents-page-tools-description-off = Witryna może oferować agentom AI działania, takie jak wyszukiwanie czy dodawanie do koszyka. Włącz dostęp agentów, aby zmienić to ustawienie.
agents-tailnet-switch = Pozwalaj agentom AI z Twojego tailnetu używać { -brand-short-name(case: "gen") }
agents-tailnet-switch-off = Włącz dostęp agentów, aby zmienić to ustawienie.
agents-tailnet-switch-off-kept = { -brand-short-name } zachowuje Twoje logowanie do Tailscale i ustawienia. Włącz dostęp agentów, aby zmienić to ustawienie.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Ograniczenia dla każdego agenta
agents-polite-rate-label = Limit szybkości dla grzecznych agentów
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Gdy w nakładce agenta zaznaczone jest Działaj grzecznie, agent wykonuje najwyżej tyle działań na sekundę na jednej witrynie.
agents-polite-rate-error = Wpisz liczbę całkowitą od 1 do 100.
agents-wait-label = Jak długo agenci czekają na Twoją odpowiedź
agents-wait-description = Gdy agent prosi o zgodę na jakieś działanie, { -brand-short-name } pokazuje pytanie, a agent czeka tyle czasu na Twoją odpowiedź.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minuta
        [few] { $count } minuty
       *[many] { $count } minut
    }
agents-wait-hours =
    { $count ->
        [one] { $count } godzina
        [few] { $count } godziny
       *[many] { $count } godzin
    }
agents-retention-label = Usuwaj nieużywane Workspace’y agentów
agents-retention-description = Gdy żadna sesja nie używa Workspace’a agenta przez tyle czasu, { -brand-short-name } usuwa ten Workspace razem z jego kartami.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Po { $count } dniu
        [few] Po { $count } dniach
       *[many] Po { $count } dniach
    }
agents-retention-never = Nigdy
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Pozwalaj WebDriverowi używać ciasteczek Twoich Workspace’ów
agents-webdriver-cookies-description = { -brand-short-name } daje kartom otwieranym przez WebDriver osobny Workspace z osobnymi ciasteczkami. Gdy to ustawienie jest włączone, skrypty WebDrivera dostają Twoje logowania.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Nie połączono.
agents-client-connected = Połączono.
agents-client-changed = Ta aplikacja ma zmieniony przez Ciebie wpis { -brand-short-name(case: "gen") }. Połącz zastąpi ten wpis.
agents-client-moved = Ta aplikacja wskazuje na { -brand-short-name(case: "acc") }, który został przeniesiony. Połącz zaktualizuje wpis aplikacji.
agents-client-broken = Ta aplikacja wskazuje na { -brand-short-name(case: "acc") }, którego nie ma na tym urządzeniu. Napraw skieruje aplikację do tego { -brand-short-name(case: "gen") }.
agents-client-missing = Nie znaleziono na tym urządzeniu.
agents-client-unreadable = { -brand-short-name } nie może odczytać ustawień tej aplikacji, więc zostawia je bez zmian.
agents-client-connect = Połącz
agents-client-connect-label = Połącz { $app }
agents-client-disconnect = Rozłącz
agents-client-disconnect-label = Rozłącz { $app }
agents-client-fix = Napraw
agents-client-fix-label = Napraw { $app }
agents-client-not-changed = { -brand-short-name } nie mógł zmienić ustawień aplikacji { $app }. Użyj ścieżki lub kodu JSON poniżej, aby dodać { -brand-short-name(case: "acc") } ręcznie.
agents-client-claude-code-connected = Połączono Claude Code. Rozpocznij nową sesję Claude Code, aby używać { -brand-short-name(case: "gen") }.
agents-client-claude-code-disconnected = Rozłączono Claude Code. Rozpocznij nową sesję Claude Code, aby aplikacja przestała używać { -brand-short-name(case: "gen") }.
agents-client-claude-desktop-connected = Połączono Claude Desktop. Zakończ i otwórz ponownie Claude Desktop, aby używać { -brand-short-name(case: "gen") }.
agents-client-claude-desktop-disconnected = Rozłączono Claude Desktop. Zakończ i otwórz ponownie Claude Desktop, aby aplikacja przestała używać { -brand-short-name(case: "gen") }.
agents-client-chatgpt-connected = Połączono aplikację ChatGPT i Codex. Uruchom ponownie aplikację ChatGPT lub Codex, aby używać { -brand-short-name(case: "gen") }.
agents-client-chatgpt-disconnected = Rozłączono aplikację ChatGPT i Codex. Uruchom ponownie aplikację ChatGPT i Codex, aby obie przestały używać { -brand-short-name(case: "gen") }.
agents-client-cursor-connected = Połączono Cursor. Uruchom ponownie Cursor, aby używać { -brand-short-name(case: "gen") }.
agents-client-cursor-disconnected = Rozłączono Cursor. Uruchom ponownie Cursor, aby aplikacja przestała używać { -brand-short-name(case: "gen") }.
agents-client-mistral-connected = Połączono Mistral Vibe. Rozpocznij nową sesję Vibe, aby używać { -brand-short-name(case: "gen") }.
agents-client-mistral-disconnected = Rozłączono Mistral Vibe. Rozpocznij nową sesję Vibe, aby aplikacja przestała używać { -brand-short-name(case: "gen") }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME przenosi każde nowe okno na pierwszy plan, więc gdy aplikacja AI uruchamia { -brand-short-name(case: "acc") }, { -brand-short-name } otwiera się nad oknem, w którym jesteś. Aby { -brand-short-name } zostawał za tym oknem, uruchom { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Skopiowano
agents-copy-failed = Nie udało się skopiować. Tekst jest zaznaczony.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Nie sparowano jeszcze żadnego agenta
agents-list-empty-body = Na tej liście pojawiają się sparowani przez Ciebie agenci.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
        [few] { $count } Workspace’y.
       *[many] { $count } Workspace’ów.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Ten agent nie ma reguł witryn.
        [one] Ten agent ma { $count } regułę witryny.
        [few] Ten agent ma { $count } reguły witryn.
       *[many] Ten agent ma { $count } reguł witryn.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Na pozostałych witrynach: Otwieranie stron – { $open ->
        [allow] Zezwalaj
        [deny] Odmawiaj
       *[ask] Pytaj
    }, Wprowadzanie zmian – { $changes ->
        [allow] Zezwalaj
        [deny] Odmawiaj
       *[ask] Pytaj
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Na pozostałych witrynach: Otwieranie stron – { $open ->
        [allow] Zezwalaj
        [deny] Odmawiaj
       *[ask] Pytaj
    }, Wprowadzanie zmian – { $changes ->
        [allow] Zezwalaj
        [deny] Odmawiaj
       *[ask] Pytaj
    }, Narzędzia witryn – { $tools ->
        [off] Wyłączone
        [on] Włączone
       *[ask] Pytaj
    }.
# A link to the agent's page.
agents-row-permissions = Uprawnienia
agents-row-permissions-label = Uprawnienia agenta { $agent }
agents-row-unpair = Usuń sparowanie
agents-row-unpair-label = Usuń sparowanie agenta { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agenci
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Ustawienia
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Uprawnienia
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Usuwanie sparowania
agents-page-unpair-note = Usunięcie sparowania rozłącza agenta i kasuje jego uprawnienia.
agents-page-unpair = Usuń sparowanie agenta { $agent }
agents-unpair-title = Usunąć sparowanie agenta { $agent }?
agents-unpair-body = { $agent } rozłączy się od razu, a { -brand-short-name } usunie uprawnienia agenta. Aby znowu używać { -brand-short-name(case: "gen") }, agent będzie musiał sparować się ponownie.
agents-unpair-ok = Usuń sparowanie
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Usuń też Workspace tego agenta i karty tego Workspace’a
        [few] Usuń też { $count } Workspace’y tego agenta i ich karty
       *[many] Usuń też { $count } Workspace’ów tego agenta i ich karty
    }
agents-unpaired = Usunięto sparowanie agenta { $agent }. Połączenie agenta jest zamknięte.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace bez nazwy

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Pytaj
agents-setting-allow = Zezwalaj
agents-setting-deny = Odmawiaj
agents-every-site = Każda witryna
agents-every-site-note = Witryna z własną regułą poniżej stosuje tę regułę dla każdego ustawienia, które reguła zmienia.
agents-open-name = Otwieranie stron
agents-open-every-label = Otwieranie stron na każdej witrynie
agents-open-every-ask = { -brand-short-name } pyta Cię, gdy agent pierwszy raz otwiera witrynę, a Twoja odpowiedź staje się własną regułą tej witryny.
agents-open-every-allow = Agent otwiera i czyta strony witryny bez pytania, z wyjątkiem usługi na tym urządzeniu lub innego urządzenia w Twojej sieci lokalnej.
agents-open-every-deny = Agent nie może otworzyć witryny, która nie ma własnej reguły.
agents-changes-name = Wprowadzanie zmian
agents-changes-every-label = Wprowadzanie zmian na każdej witrynie
agents-changes-every-ask = { -brand-short-name } pyta Cię, zanim agent wyśle formularz lub wprowadzi inną zmianę na witrynie.
agents-changes-every-allow = Agent wysyła formularze i wprowadza inne zmiany na witrynie bez pytania.
agents-changes-every-deny = Agent nie może wysyłać formularzy ani wprowadzać innych zmian na witrynie.
agents-tools-heading = Narzędzia witryn
agents-tools-label = Narzędzia witryn dla tego agenta
agents-tools-off = Wyłączone
agents-tools-ask = Pytaj
agents-tools-on = Włączone
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Wyłączone: ten agent nigdy nie widzi narzędzi żadnej witryny. { -brand-short-name } zachowuje ustawienia tego agenta dla poszczególnych witryn i zapamiętane narzędzia.
agents-tools-ask-note = Pytaj: { -brand-short-name } pyta Cię przed każdym użyciem narzędzia przez tego agenta. Własna reguła witryny poniżej może zezwolić na narzędzia tej witryny albo je zablokować.
agents-tools-on-note = Włączone: użycie narzędzi zależy od poziomu dostępu do witryny. Zapamiętane narzędzia działają bez pytania. Własna reguła witryny poniżej może zezwolić na narzędzia tej witryny albo je zablokować.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Włącz „Pozwalaj witrynom oferować narzędzia agentom”, aby ten agent mógł używać narzędzi oferowanych przez witryny.
agents-tools-hint-go = Przejdź do Ustawienia › Agenci
agents-notes-heading = Notatki Markup
agents-notes-remove-label = Usuwanie notatek, których agent nie dodał
agents-notes-remove-what = Czy agent może usuwać notatki dodane przez Ciebie, inne osoby lub innych agentów.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Witryny z własnymi regułami
agents-rules-add = Dodaj witrynę
agents-rules-empty-title = Nie ma jeszcze reguł witryn
agents-rules-empty-body = Twoje odpowiedzi na pytania { -brand-short-name(case: "gen") } pojawiają się tutaj jako reguły.
agents-rules-search = Znajdź regułę witryny
# The name of the choice of which rules the list shows.
agents-rules-filter = Pokaż
agents-rules-filter-all = Wszystkie reguły
agents-rules-filter-open-allowed = Otwieranie stron dozwolone
agents-rules-filter-open-denied = Otwieranie stron zabronione
agents-rules-filter-changes-allowed = Wprowadzanie zmian dozwolone
agents-rules-filter-changes-denied = Wprowadzanie zmian zabronione
agents-rules-filter-files = Z regułą plików, narzędzi dla programistów lub aplikacji
agents-rules-filter-tools = Narzędzia witryny dozwolone
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Żadna reguła nie pasuje do „{ $query }”.
agents-rules-none-of-kind = Brak reguł tego rodzaju.
agents-rules-clear = Wyczyść
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Pokaż jeszcze { $count }
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Właśnie dodano
# Opens a rule's settings.
agents-rule-change = Zmień regułę
agents-rule-label = Reguła dla { $site }
agents-rule-remove = Usuń regułę
agents-rule-remove-label = Usuń regułę dla { $site }
agents-rule-removed = Usunięto regułę dla { $site }. Teraz obowiązuje tam ustawienie domyślne.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = Usunięto regułę dla { $site }. Teraz obowiązuje tam reguła dla { $parent }.
agents-not-saved = { -brand-short-name } nie mógł zachować tej zmiany.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Agent może { $can }.
agents-rule-summary-cannot = Agent nie może { $cannot }.
agents-rule-summary-both = Agent może { $can }, ale nie może { $cannot }.
agents-rule-can-open = otwierać strony witryny
agents-rule-cannot-open = otwierać stron witryny
agents-rule-can-changes = wprowadzać zmiany
agents-rule-cannot-changes = wprowadzać zmian
agents-rule-can-download = pobierać pliki
agents-rule-cannot-download = pobierać plików
agents-rule-can-upload =
    { $count ->
        [one] wysyłać pliki z { $count } folderu
        [few] wysyłać pliki z { $count } folderów
       *[many] wysyłać pliki z { $count } folderów
    }
agents-rule-cannot-upload = wysyłać plików
agents-rule-can-devtools = używać narzędzi dla programistów
agents-rule-cannot-devtools = używać narzędzi dla programistów
agents-rule-can-markup = używać notatek Markup
agents-rule-cannot-markup = używać notatek Markup
agents-rule-can-apps =
    { $count ->
        [one] otwierać { $count } inną aplikację
        [few] otwierać { $count } inne aplikacje
       *[many] otwierać { $count } innych aplikacji
    }
agents-rule-cannot-apps =
    { $count ->
        [one] otwierać { $count } innej aplikacji
        [few] otwierać { $count } innych aplikacji
       *[many] otwierać { $count } innych aplikacji
    }
agents-rule-cannot-any-app = otwierać innych aplikacji
agents-rule-can-tools = używać narzędzi witryny
agents-rule-cannot-tools = używać narzędzi witryny
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } pamięta narzędzia tej witryny: { $count }.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Tak jak na każdej witrynie ({ $answer ->
        [allow] Zezwalaj
        [deny] Odmawiaj
       *[ask] Pytaj
    })
agents-rule-open-what = Czy agent może otwierać i czytać strony witryny.
agents-rule-open-label = Otwieranie stron na { $site }
agents-rule-changes-what = Czy agent może wysyłać formularze i wprowadzać inne zmiany na witrynie.
agents-rule-changes-label = Wprowadzanie zmian na { $site }
agents-rule-downloads-name = Pobieranie plików
agents-rule-downloads-what = Czy agent może zapisywać pliki z witryny na tym urządzeniu.
agents-rule-downloads-label = Pobieranie plików na { $site }
agents-rule-uploads-name = Wysyłanie plików
agents-rule-uploads-what = Czy agent może wysyłać pliki z tego urządzenia do witryny.
agents-rule-uploads-label = Wysyłanie plików na { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Zezwalaj z { $count } folderu
        [few] Zezwalaj z { $count } folderów
       *[many] Zezwalaj z { $count } folderów
    }
agents-rule-devtools-name = Narzędzia dla programistów
agents-rule-devtools-what = Czy agent może odczytywać komunikaty konsoli i ruch sieciowy stron witryny oraz uruchamiać na nich skrypty.
agents-rule-devtools-label = Narzędzia dla programistów na { $site }
agents-rule-markup-name = Notatki Markup
agents-rule-markup-what = Czy agent może czytać notatki na stronach witryny, dodawać notatki i odpowiedzi, odhaczać zadania i usuwać własne notatki.
agents-rule-markup-label = Notatki Markup na { $site }
agents-rule-apps-name = Aplikacje
agents-rule-apps-what = Czy agent może otwierać odnośniki z witryny w innej aplikacji, na przykład w Zoomie.
agents-rule-apps-label = Aplikacje na { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } aplikacja
        [few] { $count } aplikacje
       *[many] { $count } aplikacji
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Odnośniki typu { $scheme } z { $site }
agents-rule-tools-name = Narzędzia witryny
agents-rule-tools-what = Czy agent może używać narzędzi, które witryna oferuje agentom.
agents-rule-tools-label = Narzędzia witryny na { $site }
agents-rule-tools-allowed = Dozwolone
agents-rule-tools-blocked = Zablokowane
agents-rule-tools-cannot-open = Agent nie może otworzyć { $site }, więc { $site } nie może oferować agentowi narzędzi.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Zablokowano narzędzia na { $site }. Zapomniano { $count } zapamiętane narzędzie.
        [few] Zablokowano narzędzia na { $site }. Zapomniano { $count } zapamiętane narzędzia.
       *[many] Zablokowano narzędzia na { $site }. Zapomniano { $count } zapamiętanych narzędzi.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] Zapomniano { $count } zapamiętane narzędzie na { $site }.
        [few] Zapomniano { $count } zapamiętane narzędzia na { $site }.
       *[many] Zapomniano { $count } zapamiętanych narzędzi na { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Zapamiętane narzędzia
agents-remembered-label = Zapamiętane narzędzia na { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Jeszcze żadnych. { -brand-short-name } zapamiętuje narzędzie, gdy w jego pytaniu wybierzesz Zawsze zezwalaj. Pytanie pojawia się, gdy ustawienie Narzędzia witryn tego agenta ma wartość Włączone.
agents-remembered-only-on = { -brand-short-name } używa zapamiętanych narzędzi tylko wtedy, gdy ustawienie Narzędzia witryn tego agenta ma wartość Włączone.
agents-remembered-remove-label = Usuń { $tool } z { $site }
agents-remembered-forgot = Zapomniano { $tool } na { $site }. Następnym razem { -brand-short-name } zapyta.
agents-upload-folders-title = Foldery wysyłania
agents-upload-folders-label = Foldery wysyłania na { $site }
agents-upload-folder-remove-label = Usuń { $path } z { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = i foldery w środku
agents-upload-folder-only = tylko ten folder
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Tylko ten folder
agents-upload-folder-narrow-label = Zezwalaj tylko na pliki bezpośrednio w { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Witryna lub adres
agents-add-name = Dodaj regułę witryny
agents-add-error = Wpisz witrynę, na przykład ebay.co.uk, albo wklej adres.
agents-add-open-label = Otwieranie stron na nowej witrynie
agents-add-open-allow = Otwieranie stron: Zezwalaj
agents-add-open-deny = Otwieranie stron: Odmawiaj
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Dotyczy
agents-add-scope-site = Cała witryna
agents-add-empty = Wpisz witrynę albo wklej adres z karty agenta.
agents-add-exists = { $name } ma już regułę.
agents-add-show-rule = Pokaż regułę
agents-add-covers-host = Reguła obejmuje { $name } i każdy adres pod nim.
agents-add-covers-suffix = Reguła obejmuje tylko { $site }. Każda witryna pod { $site }, na przykład example.{ $site }, ma własne reguły.
agents-add-covers-site = Reguła obejmuje { $site } i każdy adres pod nim.
agents-add-covers-site-example = Reguła obejmuje { $site } i każdy adres pod nim, na przykład www.{ $site }.
agents-add-covers-site-unless = Reguła obejmuje { $site } i każdy adres pod nim, chyba że adres ma własną regułę.
agents-add-covers-site-example-unless = Reguła obejmuje { $site } i każdy adres pod nim, na przykład www.{ $site }, chyba że adres ma własną regułę.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } należy do { $site }.
agents-added = Dodano { $name }.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Włączone. Połączono z { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Włączone. Połączono z { $tailnet } jako { $login }.
agents-tailnet-connecting = Łączenie z Twoim tailnetem…
agents-tailnet-failed = Program pomocniczy Tailscale { -brand-short-name(case: "gen") } nie mógł połączyć się z Twoim tailnetem.
agents-tailnet-sign-in = Zaloguj się do Tailscale
agents-tailnet-sign-in-key = Zaloguj się plikiem klucza uwierzytelniania…
agents-tailnet-sign-in-failed = { -brand-short-name } nie mógł uzyskać odnośnika logowania od Tailscale. Spróbuj ponownie.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Wybierz plik klucza uwierzytelniania Tailscale
agents-tailnet-key-failed = { -brand-short-name } nie mógł się zalogować kluczem uwierzytelniania. Spróbuj ponownie.
agents-tailnet-turn-on-failed = Nie udało się włączyć dostępu agentów przez Tailscale. Sprawdź, czy to urządzenie pozwala programowi pomocniczemu Tailscale { -brand-short-name(case: "gen") } uruchamiać się przy logowaniu, i spróbuj ponownie.
agents-tailnet-turn-off-failed = { -brand-short-name } nie mógł całkowicie wyłączyć dostępu agentów przez Tailscale. Spróbuj ponownie.
agents-tailnet-off-title = Wyłączyć dostęp agentów przez Tailscale?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } opuści Twój tailnet oraz wymaże logowanie i każde ustawienie w sekcji Szczegóły Tailscale: kto może się łączyć, co agenci mogą robić na witrynach, witryny w sekcji Zaawansowane i aplikacje, które się łączyły.
agents-tailnet-off-ok = Wyłącz i wymaż
agents-tailnet-helper-note = Program pomocniczy Tailscale { -brand-short-name(case: "gen") } utrzymuje dostęp agentów przez Tailscale po zakończeniu { -brand-short-name(case: "gen") } i uruchamia się ponownie, gdy logujesz się na tym urządzeniu.
agents-tailnet-save-failed = { -brand-short-name } nie mógł zachować zmiany. Spróbuj ponownie.
agents-tailnet-list-not-sent = { -brand-short-name } zachował zmianę, ale program pomocniczy Tailscale { -brand-short-name(case: "gen") } nie dostał nowej listy tych, którzy mogą się łączyć. Spróbuj ponownie.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Agenci z Twojego tailnetu mogą łączyć się z { -brand-short-name(case: "ins") } pod tym adresem:
agents-tailnet-address-label = Adres { -brand-short-name(case: "gen") } w tailnecie
agents-tailnet-address-copy-label = Kopiuj adres { -brand-short-name(case: "gen") } w tailnecie
agents-tailnet-copy = Kopiuj
agents-tailnet-apps-setup = Instrukcje konfiguracji dla aplikacji AI
agents-tailnet-app-claude-code-note = Uruchom to polecenie w terminalu.
agents-tailnet-app-cursor-note = Dodaj to do pliku mcp.json Cursora.
agents-tailnet-app-codex-note = Dodaj to do pliku config.toml Codexa.
# Stands where an app's name would.
agents-tailnet-app-other = Inne aplikacje
agents-tailnet-app-other-note = W aplikacji, która uruchamia tylko lokalne serwery MCP, dodaj serwer uruchamiający to polecenie.
agents-tailnet-config-label = Konfiguracja dla { $app }
agents-tailnet-config-copy-label = Kopiuj konfigurację dla { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Kto może się łączyć
agents-tailnet-who-people = Urządzenia tych osób
agents-tailnet-who-devices = Oraz te urządzenia
agents-tailnet-who-select-all = Zaznacz wszystkie
agents-tailnet-who-select-none = Żadne
agents-tailnet-who-you = Ty
agents-tailnet-who-you-login = Ty ({ $login })
agents-tailnet-who-tag = Urządzenia z tagiem { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Urządzenia z tagiem { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Brak
agents-tailnet-picked-none-added = Nic nie dodano
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } osoba
        [few] { $count } osoby
       *[many] { $count } osób
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tag
        [few] { $count } tagi
       *[many] { $count } tagów
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } urządzenie
        [few] { $count } urządzenia
       *[many] { $count } urządzeń
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } i { $second }
agents-tailnet-picked-three = { $first }, { $second } i { $third }
agents-tailnet-tag-warning = Każde urządzenie z tym tagiem może się łączyć, także urządzenia dodane później.
agents-tailnet-user-warning = Urządzenia tej osoby dostają taki sam dostęp jak Twoje urządzenia.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Co agenci mogą robić na witrynach
agents-tailnet-access-full = Odczyt i działanie
agents-tailnet-access-full-description = Agenci mogą otwierać każdą niezablokowaną przez Ciebie witrynę oraz klikać, pisać i wysyłać formularze.
agents-tailnet-access-read-only = Tylko odczyt
agents-tailnet-access-read-only-description = Agenci mogą otwierać każdą niezablokowaną przez Ciebie witrynę i czytać jej strony, ale nigdy nie klikają, nie piszą ani nie wysyłają formularzy.
agents-tailnet-downloads-switch = Agenci mogą pobierać pliki
agents-tailnet-uploads-switch = Agenci mogą wysyłać pliki z wybranego folderu
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Wybierz folder, z którego agenci mogą wysyłać pliki
agents-tailnet-uploads-folder = Agenci mogą wysyłać pliki z { $folder }.
agents-tailnet-devtools-switch = Agenci mogą używać narzędzi dla programistów
agents-tailnet-isolated-switch = Agenci pracują w izolowanym Workspace’ie
agents-tailnet-isolated-note = Izolowany Workspace ma własne logowania i ciasteczka, więc agenci nie mogą używać Twoich.
agents-tailnet-combination-warning = Agenci działają na witrynach z Twoimi logowaniami, więc każda strona czytana przez agenta mogłaby go podstępem nakłonić do działań na Twoich kontach, gdy nikt nie patrzy.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Witryny, których agenci mogą używać
agents-tailnet-sites-use-empty = Na każdej witrynie agenci stosują powyższe ustawienia. Dodaj witrynę, aby nadać jej własne ustawienia.
agents-tailnet-sites-local-note = Aby agenci mogli łączyć się z urządzeniem w Twojej sieci lokalnej, dodaj adres tego urządzenia, na przykład 192.168.1.7.
agents-tailnet-sites-blocked-heading = Witryny, których agenci nie mogą otwierać
agents-tailnet-sites-blocked-empty = Żadna witryna nie jest zablokowana.
agents-tailnet-sites-add = Dodaj witrynę…
agents-tailnet-sites-edit = Edytuj…
agents-tailnet-sites-edit-label = Edytuj { $site }
agents-tailnet-sites-remove = Usuń
agents-tailnet-sites-remove-label = Usuń { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Agenci mogą { $allowed }.
agents-tailnet-site-summary-none = { $level }. Bez pobierania, wysyłania plików i narzędzi dla programistów.
agents-tailnet-site-can-download = pobierać pliki
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = wysyłać pliki z { $folder }
agents-tailnet-site-can-devtools = używać na tej witrynie narzędzi dla programistów
agents-tailnet-dialog-use-title = Witryny, których agenci mogą używać
agents-tailnet-dialog-blocked-title = Witryny, których agenci nie mogą otwierać
agents-tailnet-dialog-site = Witryna
agents-tailnet-dialog-site-error = Wpisz witrynę, na przykład example.com, albo adres, na przykład 192.168.1.7.
agents-tailnet-dialog-access = Dostęp
agents-tailnet-dialog-downloads = Pobieranie plików
agents-tailnet-dialog-uploads = Wysyłanie plików
agents-tailnet-dialog-devtools = Narzędzia dla programistów
agents-tailnet-dialog-allow = Zezwalaj
agents-tailnet-dialog-deny = Odmawiaj
agents-tailnet-dialog-add = Dodaj
agents-tailnet-dialog-save = Zachowaj
agents-tailnet-dialog-cancel = Anuluj

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Aplikacje, które się łączyły
agents-tailnet-entries-empty = Żadna aplikacja jeszcze się nie łączyła.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } na urządzeniu { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
        [few] { $count } Workspace’y
       *[many] { $count } Workspace’ów
    }
agents-tailnet-entry-stop = Zatrzymaj
agents-tailnet-entry-stop-label = Zatrzymaj: { $name }
agents-tailnet-entry-resume = Wznów
agents-tailnet-entry-resume-label = Wznów: { $name }
agents-tailnet-entry-delete = Usuń Workspace’y
agents-tailnet-entry-delete-label = Usuń Workspace’y aplikacji: { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Usunąć Workspace aplikacji: { $name }?
        [few] Usunąć { $count } Workspace’y aplikacji: { $name }?
       *[many] Usunąć { $count } Workspace’ów aplikacji: { $name }?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } usunie też każdą kartę w tym Workspace’ie.
        [few] { -brand-short-name } usunie też każdą kartę w tych Workspace’ach.
       *[many] { -brand-short-name } usunie też każdą kartę w tych Workspace’ach.
    }
agents-tailnet-delete-ok = Usuń

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Połącz aplikację AI
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Instrukcje konfiguracji dla aplikacji AI
# Connect is the button beside each app in the list.
agents-clients-note = Połącz dodaje { -brand-short-name(case: "acc") } do ustawień aplikacji, żeby aplikacja mogła używać { -brand-short-name(case: "gen") }, gdy dostęp agentów jest włączony.
agents-clients-other-heading = Inne aplikacje
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = W innej aplikacji, która uruchamia lokalne serwery MCP, dodaj serwer o nazwie sval uruchamiający ten plik albo wklej ten kod JSON do konfiguracji aplikacji.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Ścieżka sval-mcp
agents-clients-copy-path = Kopiuj
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Konfiguracja MCP dla { -brand-short-name(case: "gen") }
agents-clients-copy-json = Kopiuj JSON
agents-paired-heading = Sparowani agenci
agents-paired-off = Dostęp agentów jest wyłączony. Włącz dostęp agentów, aby zobaczyć i zmienić sparowanych agentów. { -brand-short-name } zachowuje sparowania i uprawnienia agentów.
agents-paired-loading = Wczytywanie agentów…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Szczegóły Tailscale
