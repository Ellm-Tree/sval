# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Odeslat zpětnou vazbu
# The name of the field the message is typed in.
feedback-message-label = Zpráva
feedback-message-placeholder = Problém, nápad, cokoli. Pokud se něco pokazilo, co jste zrovna dělali?
feedback-email = E-mail (nepovinný)
feedback-reply-title = Pokud chcete pomoc, přidejte svůj e-mail
feedback-reply-body = Bez vaší e-mailové adresy vám nemůžeme odpovědět ani pomoci s řešením potíží. Odpovídáme každému, kdo e-mailovou adresu přidá.
feedback-privacy-note = { -brand-short-name } odesílá jen to, co je tady uvedeno. Pokud nepřidáte svůj e-mail, nic v hlášení vás neidentifikuje a server aplikace { -brand-short-name } neuchovává vaši IP adresu.
feedback-cancel = Zrušit
feedback-send = Odeslat
feedback-sending = Odesílání…
# The Send button after a send has failed.
feedback-send-again = Odeslat znovu
feedback-close = Zavřít
feedback-thanks = Děkujeme, vaše zpětná vazba byla odeslána.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Reference: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Odeslat hlášení…
feedback-report-sent = Hlášení odesláno

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Odesílá se s vaší zpětnou vazbou
feedback-list-meta =
    { $count ->
        [one] { $count } položka · { $size }
        [few] { $count } položky · { $size }
        [many] { $count } položky · { $size }
       *[other] { $count } položek · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Odesílá se vždy
# A mark on a crash that was sent before.
feedback-tag-sent = Odesláno
feedback-too-large = Příliš velké na odeslání
# Opens an item to show exactly what would be sent.
feedback-view = Zobrazit

## An item opened with View

feedback-back = Zpět
feedback-view-meta = { $size } · přesně tak, jak se odesílá
feedback-view-meta-too-large = { $size } · příliš velké na odeslání
feedback-crash-explanation = Snímek pádu je binární, takže se tady zobrazuje, co snímek obsahuje. Pokud se snímek odešle, odešle se přesně tak, jak je uložen na disku.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Velikost
feedback-crash-time = Čas
# The kind of process that crashed.
feedback-crash-process = Proces
feedback-crash-id = ID pádu
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Knihovny, které měl proces načtené
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Knihovny, které měl proces načtené · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Anotace pádu, odesílané se snímkem jako extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Server zpětné vazby aplikace { -brand-short-name } je nedostupný
feedback-unreachable-body = Nepodařilo se připojit k feedback.sval.app. Zkontrolujte připojení k internetu a nastavení proxy nebo firewallu a odešlete znovu.
feedback-offline-title = Jste offline
feedback-offline-body = Připojte se k internetu a odešlete znovu. Vaše zpráva a výběr zůstávají zachovány.
feedback-server-title = Server zpětné vazby aplikace { -brand-short-name } měl problém
feedback-server-body = Server feedback.sval.app odpověděl chybou { $status }. Problém je na straně aplikace { -brand-short-name }. Zkuste to znovu za pár minut.
feedback-server-body-no-status = Server feedback.sval.app neodpověděl. Problém je na straně aplikace { -brand-short-name }. Zkuste to znovu za pár minut.
feedback-rejected-title = Server zpětné vazby aplikace { -brand-short-name } hlášení nepřijal
# Under feedback-rejected-title.
feedback-rejected-body = Server zpětné vazby odpověděl chybou { $status }.
feedback-rejected-body-no-status = Server zpětné vazby hlášení nepřijal.
feedback-collect-title = Hlášení se nepodařilo sestavit
feedback-collect-body = Nepodařilo se shromáždit to, co se odesílá s vaší zpětnou vazbou.
feedback-try-again = Zkusit znovu

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Verze aplikace { -brand-short-name } a váš systém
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
    { -brand-short-name } { $version }, sestavení { $build }, kanál { $channel } · { $rosetta ->
        [true] { $os } na { $arch }, přes Rosettu
       *[false] { $os } na { $arch }
    } · { $troubleshoot ->
        [true] v režimu řešení potíží
       *[false] mimo režim řešení potíží
    } · { $locale }
feedback-part-log = Protokol chyb aplikace { -brand-short-name }
feedback-part-log-description = Nedávná varování a chyby, které zapsala aplikace { -brand-short-name } a vlastní kód prohlížeče. Žádné adresy, cesty k souborům ani názvy.
feedback-part-state = Stav aplikace { -brand-short-name }
feedback-part-state-description = Jestli funguje synchronizace a Crosslink Sync, vaše nastavení ochrany, poslední aktualizace a jak dlouho { -brand-short-name } běží. Počty vašich zařízení, oken, Workspaců, skupin, Splitů, panelů, pinů, oblíbených položek a spárovaných agentů. Žádné názvy, titulky ani adresy.
feedback-part-system = Paměť, disk a prostředí
feedback-part-system-description = Zaokrouhlená velikost paměti a volného místa na disku tohoto zařízení a počet procesů aplikace { -brand-short-name } s jejich využitím paměti. V Linuxu vaše desktopové prostředí, Wayland nebo X11 a balíček aplikace { -brand-short-name }.
feedback-part-prefs = Nastavení prohlížeče, která jste změnili
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Název a hodnota každého nastavení, které už nemá výchozí hodnotu, například browser.startup.page = 3. Nastavení, které obsahuje text, například vaše domovská stránka, se zobrazí jen jako „(changed)“.
feedback-part-extensions = Nainstalovaná rozšíření · { $count }
feedback-part-extensions-description = Název, ID, verze, jestli je rozšíření zapnuté a jestli funguje s aplikací { -brand-short-name }. Ne soubory rozšíření ani jejich nastavení.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Název, ID, verze, jestli je rozšíření zapnuté a jestli funguje s aplikací { -brand-short-name }. Ne soubory rozšíření ani jejich nastavení.
feedback-part-extensions-description-more = { $names } a další ({ $more }). Název, ID, verze, jestli je rozšíření zapnuté a jestli funguje s aplikací { -brand-short-name }. Ne soubory rozšíření ani jejich nastavení.
feedback-part-graphics = Grafická karta a ovladač
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } s kompozitorem { $compositor } a verze ovladače. Které funkce hardwarové akcelerace jsou vypnuté nebo selhávají a velikost, obnovovací frekvence, měřítko a stav HDR každého displeje.
feedback-part-graphics-description-no-gpu = Vaše grafická karta s kompozitorem { $compositor } a verze ovladače. Které funkce hardwarové akcelerace jsou vypnuté nebo selhávají a velikost, obnovovací frekvence, měřítko a stav HDR každého displeje.
feedback-part-graphics-description-no-compositor = { $gpu } se svým kompozitorem a verze ovladače. Které funkce hardwarové akcelerace jsou vypnuté nebo selhávají a velikost, obnovovací frekvence, měřítko a stav HDR každého displeje.
feedback-part-graphics-description-unknown = Vaše grafická karta se svým kompozitorem a verze ovladače. Které funkce hardwarové akcelerace jsou vypnuté nebo selhávají a velikost, obnovovací frekvence, měřítko a stav HDR každého displeje.
feedback-part-crashes = Seznam pádů · { $count }
feedback-part-crashes-description = ID a čas každého nedávného pádu. Ne samotné snímky.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Snímek pádu prohlížeče · { $time }
feedback-crash-title-content = Snímek pádu panelu · { $time }
feedback-crash-title-other = Snímek pádu procesu { $process } · { $time }
feedback-crash-description-main = Kopie paměti hlavního procesu aplikace { -brand-short-name } a knihovny, které měl načtené.
feedback-crash-description-content = Kopie paměti panelu, který spadl, a knihovny, které měl načtené.
feedback-crash-description-other = Kopie paměti procesu { $process }, který spadl, a knihovny, které měl načtené.
# A warning under a crash snapshot's description.
feedback-crash-warning = Může obsahovat části stránek, které jste měli otevřené.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Pád · { $time }
feedback-crash-sent-description = Už odesláno z dialogu, který se zobrazil po tomto pádu.
