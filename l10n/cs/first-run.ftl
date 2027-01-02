# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Vítá vás { -brand-short-name }
first-run-back = Zpět
first-run-later = Přeskočit nastavení
first-run-quit = Ukončit aplikaci { -brand-short-name }
first-run-continue = Pokračovat
first-run-start-browsing = Začít prohlížet
first-run-try-again = Zkusit znovu
first-run-cancel = Zrušit
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Průběh nastavení
# "Continue" is the label of first-run-continue.
first-run-step-failed = Nastala chyba. Klikněte na Pokračovat a zkuste to znovu.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Jazyk
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Průběh stahování
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = Jazyk { $language } se nepodařilo stáhnout.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Vítá vás { -brand-short-name }
first-run-intro-welcome-body = Tady je krátká ukázka toho, jak { -brand-short-name } funguje.
first-run-intro-workspaces-heading = Vaše panely žijí ve Workspacech
first-run-intro-workspaces-body = Workspace obsahuje panely a skupiny k tomu, na čem zrovna pracujete. Mezi Workspacy přecházíte přepínačem nad panely. Panely si můžete zobrazit vedle sebe ve Splitu.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Launcher otevřete stiskem { $keys }
first-run-intro-launcher-body = Pište a prohledávejte web, přejděte na kterýkoli otevřený panel v kterémkoli Workspacu nebo spusťte příkaz. Pomocí zkratek se znakem @ prohledáte konkrétní weby.
first-run-intro-data-heading = Vaše data zůstávají vaše
first-run-intro-data-body = { -brand-short-name } blokuje způsoby, jakými vás firmy sledují. Vaše panely se synchronizují přes úložiště, které máte pod kontrolou, a { -brand-short-name } neshromažďuje žádné osobní údaje. AI asistent na tomto zařízení může { -brand-short-name } používat, jen když to chcete, jinak může být AI úplně vypnutá.
first-run-intro-next = Další
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Začít
first-run-intro-skip = Přeskočit

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nový panel
first-run-scene-work-name = Práce
first-run-scene-work-tab-roadmap = Plán na 3. čtvrtletí
first-run-scene-work-tab-inbox = Doručená pošta
# Two tabs shown side by side.
first-run-scene-work-split-review = Revize návrhu
first-run-scene-work-split-spec = Koncept zadání
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Spuštění
first-run-scene-work-group-tab-press = Materiály pro tisk
first-run-scene-work-group-tab-status = Stav služeb
first-run-scene-home-name = Domov
first-run-scene-home-tab-groceries = Nákup
first-run-scene-home-tab-bill = Účet za elektřinu
first-run-scene-home-tab-recipes = Rychlé večeře
first-run-scene-home-group-name = Zahrada
first-run-scene-home-group-tab-seeds = Objednávka semínek
first-run-scene-home-group-tab-tomato = Péče o rajčata
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Výlet do Lisabonu
first-run-scene-trip-tab-flights = Letenky
first-run-scene-trip-tab-apartment = Byt v Alfamě
first-run-scene-trip-tab-tram = Jízdní řád tramvaje 28
first-run-scene-trip-group-name = Jídlo
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisabon
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lisa
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lisabon: byt v Alfamě
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tramvaj 28 · Lisabon a jeho tramvaje
first-run-scene-launcher-suggestion-weather = lisabon počasí v květnu
first-run-scene-launcher-suggestion-train = lisabon porto vlak
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Používáte { -brand-short-name } poprvé?
first-run-question-new = { -brand-short-name } používám poprvé
first-run-question-new-detail = Nastavit { -brand-short-name } na tomto zařízení.
first-run-question-join = Používám { -brand-short-name } na jiném zařízení
first-run-question-join-detail = Přenést Workspacy na toto zařízení.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Vyberte složku, se kterou se synchronizuje vaše druhé zařízení
first-run-join-folder-body = { -brand-short-name } v této složce vyhledá vaše Workspacy.
first-run-choose-folder = Vybrat složku…
first-run-connect-smb = Připojit k serveru SMB…
first-run-connect-webdav = Připojit k serveru WebDAV…
first-run-connect-cloud = Připojit ke službě { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Disk Google
first-run-setting-up = Nastavování synchronizace přes { $where }…
first-run-connecting = Připojování k { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Připojeno k { $where }
first-run-folder-chosen = Složka vybrána
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Změnit
first-run-choose-another = Vybrat jinou složku
first-run-send-report = Odeslat hlášení…
first-run-start-new-instead = Raději začít nově
first-run-start-syncing-here = Začít synchronizovat tady
first-run-folder-empty = S touto složkou se nesynchronizují žádná jiná zařízení.
first-run-folder-empty-icloud = S touto složkou se nesynchronizují žádná jiná zařízení. Pokud jste iCloud Drive na tomto zařízení právě nastavili, soubory se možná ještě stahují.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Připojit k serveru WebDAV
first-run-nextcloud-heading = Připojit k Nextcloudu
first-run-smb-heading = Připojit k serveru SMB
first-run-smb-host = Adresa serveru
# The name of a shared folder on the server.
first-run-smb-share = Sdílená složka
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Sdilene
first-run-smb-user = Uživatelské jméno
first-run-smb-password = Heslo
first-run-smb-connect = Připojit
first-run-smb-choose = Vyberte složku na serveru { $host }
first-run-smb-not-kept = Heslo se nepodařilo uložit, takže se složka nepoužila.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Vyberte složku ve službě { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Zpět
first-run-cloud-new-folder = Nová složka…
first-run-cloud-folder-name = Název složky
first-run-cloud-create = Vytvořit
first-run-cloud-use = Použít tuto složku
first-run-cloud-loading = Načítání…
first-run-cloud-creating = Vytváření složky „{ $name }“…
first-run-cloud-setting-up = Připravuje se vaše úložiště { $name }…
first-run-cloud-empty = Žádné složky
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Zatím žádné složky. { -brand-short-name } vidí jen složky, které na vašem Disku Google vytvoří.
first-run-cloud-sign-in-failed = Nepodařilo se přihlásit ke službě { $name }.
first-run-cloud-not-kept = Přihlášení ke službě { $name } se nepodařilo uložit, takže se složka nepoužila.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Zadejte kód z vašeho druhého zařízení
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Na svém druhém zařízení přejděte do Nastavení › Synchronizace a zařízení › Vaše zařízení a volbou Přidat zařízení… zobrazte kód.
first-run-code-label = Kód
first-run-code-wrong = Tento kód nefungoval. Zkontrolujte kód na svém druhém zařízení a zadejte ho znovu.
first-run-waiting-for-service = Čeká se, až služba { $service } dokončí synchronizaci z vašeho druhého zařízení…
first-run-waiting = Čeká se na vaše druhé zařízení…
first-run-waiting-note-service = Může to trvat pár minut. Vaše druhé zařízení musí také ukládat do složky { $folder }.
first-run-waiting-note = Vaše druhé zařízení musí také ukládat do složky { $folder }.
first-run-use-backup = Obnovit ze zálohy
first-run-join-backup-heading = Zadejte svůj záložní klíč
first-run-join-backup-body = Tento klíč vám aplikace { -brand-short-name } ukázala při nastavení synchronizace. Podívejte se po něm ve správci hesel nebo v souboru či na výtisku, které jste si uložili.
first-run-backup-label = Záložní klíč
first-run-adopting = Otevírání vašich panelů a nastavení…
first-run-joined = Vaše panely a nastavení jsou tady.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Složka už neexistuje. Pokud je na síťovém disku nebo USB disku, připojte disk znovu.
first-run-problem-denied = { -brand-short-name } nemá oprávnění měnit soubory ve složce.
first-run-problem-offline = { -brand-short-name } nemůže složku číst. Pokud je na síťovém disku, zkontrolujte, že jste připojeni k síti.
first-run-problem-too-large = { -brand-short-name } nemůže otevřít soubor ve složce, protože je příliš velký.
first-run-problem-bug = { -brand-short-name } nemůže otevřít vaše panely a nastavení. Jde o chybu v aplikaci { -brand-short-name }. Odešlete hlášení, aby bylo možné chybu opravit.

## Importing from another browser

first-run-import-heading = Přeneste si data z jiného prohlížeče
first-run-import-body = Vaše otevřené panely se objeví ve Workspacech. Z každého profilu nebo Spacu se stane Workspace aplikace { -brand-short-name }. Vaše záložky se přesunou do nabídky Oblíbené.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Přenese se i vaše karta Arc spolu s vašimi roky v Arcu. Kartu uvidíte po dokončení nastavení.

## The first Workspace

first-run-workspace-heading = Pojmenujte svůj první Workspace
first-run-workspace-body = Workspace obsahuje panely a skupiny k tomu, na čem zrovna pracujete.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Výchozí Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Vyberte vyhledávač
first-run-search-join-body = Vaše druhé zařízení používá { $engine }, takže je jako výchozí nastaven i tady.
first-run-search-detail-ddg = Nesleduje vás. Reklamy odpovídají jen tomu, co hledáte.
first-run-search-detail-startpage = Výsledky Googlu, aniž by vás Google sledoval.
first-run-search-detail-brave = Vlastní výsledky Brave. Nevytváří si váš profil.
first-run-search-detail-kagi = Placený, bez reklam. Weby můžete řadit výš nebo níž.
first-run-search-detail-google = Nejvíc výsledků. Sleduje vás kvůli reklamám.
first-run-search-detail-bing = Vyhledávač Microsoftu. Sleduje vás kvůli reklamám.
first-run-search-detail-ecosia = Ze svého zisku sází stromy.
first-run-search-detail-qwant = Sídlí v Evropě. Neuchovává historii vašeho hledání.
first-run-search-detail-perplexity = Odpovědi AI s odkazy na zdroje.
first-run-search-detail-wikipedia = Prohledává jen Wikipedii.
first-run-search-kagi = Kagi vyžaduje účet.
first-run-search-kagi-sign-in = Přihlásit se ke Kagi
first-run-search-kagi-open = Otevřelo se nové okno. Přihlaste se v něm ke Kagi.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Otevřít znovu
first-run-search-kagi-signed-in = Jste přihlášeni ke Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Přihlaste se nebo se zaregistrujte ke Kagi. Toto okno se po dokončení samo zavře.

## How much to block

first-run-privacy-heading = Kolik toho má { -brand-short-name } blokovat?
first-run-privacy-off = Bez blokování
first-run-privacy-off-detail = Weby načtou každou reklamu a každý sledovací prvek, o které požádají.
first-run-privacy-balanced = Vyvážené blokování
first-run-privacy-balanced-detail = Blokuje reklamy a sledovací prvky. Většina webů funguje jako obvykle.
first-run-privacy-strict = Přísné blokování
first-run-privacy-strict-detail = Blokuje také vyskakovací okna s cookies, tlačítka sociálních sítí a sledovací prvky v odkazech. Některé weby se mohou rozbít.
first-run-privacy-always-on = Ať zvolíte cokoli, { -brand-short-name } vás bude dál varovat před podvodnými weby a weby s malwarem.

## The password manager

first-run-password-manager-heading = Jakého správce hesel používáte?
first-run-password-manager-body = { -brand-short-name } vaše hesla neuchovává. Vyberte svého správce hesel a { -brand-short-name } pro něj nainstaluje rozšíření.
# The last choice, after the password managers' names.
first-run-password-manager-none = Žádný z nich
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Nenainstaluje se žádné rozšíření pro hesla. Správce hesel můžete vybrat později v Nastavení › Hesla › Správce hesel.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Ještě pár věcí
first-run-more-body = Tyto volby můžete později změnit v Nastavení.
first-run-more-on = Zapnuto
first-run-more-off = Vypnuto
first-run-more-panel-side-title = Lišta Workspacu
first-run-more-panel-side-text = Vyberte, na které straně okna bude lišta Workspacu.
first-run-more-panel-side-left = Vlevo
first-run-more-panel-side-right = Vpravo
first-run-more-toolbar-title = Adresní řádek
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Vyberte, kde bude adresní řádek. V režimu Zero-G se adresní řádek vznáší nad stránkou a lišta Workspacu je skrytá.
# The address bar goes above the page.
first-run-more-toolbar-above = Nahoře
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = V liště
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = AI asistenti
first-run-more-agents-text = Umožněte AI asistentům na tomto zařízení používat { -brand-short-name }. Každého asistenta nejdřív sami schválíte.
# A checkbox under the AI assistants setting.
first-run-more-tools = Umožnit webům nabízet nástroje AI asistentům
first-run-more-tools-detail = Web může agentům nabízet nástroje, například hledání v obchodě nebo porovnání produktů. Každý web nejdřív sami schválíte.
first-run-more-default-browser-title = Výchozí prohlížeč
first-run-more-default-browser-text = Nastavit { -brand-short-name } jako výchozí webový prohlížeč.
first-run-more-default-browser-yes = Ano
first-run-more-default-browser-no = Ne
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Synchronizujte Workspacy přímo se svými ostatními zařízeními, takže změny dorazí během pár sekund, pokud jsou zařízení ve stejné síti nebo v soukromé síti, jako je Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Vítejte, { $title }.
first-run-welcome-card = Vítá vás { -brand-short-name }! Toto je vaše karta { -brand-short-name }, malá památka na to, že jste se k nám přidali. Doufáme, že se vám bude líbit. Pokud pro nás máte zpětnou vazbu, pošlete nám ji prosím.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Vítá vás { -brand-short-name }! Toto je vaše karta { -brand-short-name }, malá památka na to, že jste se k nám přidali. Protože jste dřív používali Arc, přenesli jsme údaje z vaší karty Arc. Doufáme, že se vám karta { -brand-short-name } bude líbit. Pokud pro nás máte zpětnou vazbu, pošlete nám ji prosím.
first-run-welcome-sync-new = Vaše panely jsou zatím uložené jen na tomto zařízení.
first-run-welcome-sync-join = Vaše Workspacy se synchronizují s vaším druhým zařízením přes složku, kterou jste vybrali.
first-run-welcome-sync-here = Vaše Workspacy se synchronizují přes složku, kterou jste vybrali.
first-run-welcome-set-up-sync = Nastavit synchronizaci
first-run-welcome-importing = { -brand-short-name } přenáší vaše data z prohlížeče { $browser }.
first-run-welcome-imported = Vaše data byla přenesena z: { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Vyberte složku, kterou vaše zařízení sdílejí

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name } karta
first-run-card-saved = Uloženo do složky stahování jako { $file }.
first-run-card-save-failed = Obrázek se nepodařilo uložit.
# The dialog's title.
first-run-card-dialog-title = Vaše karta { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = V Arcu od
first-run-card-fact-sval = V aplikaci { -brand-short-name } od
first-run-card-fact-next = Další hvězda
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspacy
first-run-card-stat-tabs = Otevřené panely
first-run-card-stat-favorites = Oblíbené
first-run-card-stat-pins = Piny
first-run-card-stat-devices = Zařízení, která synchronizovala
first-run-card-stat-rules = Pravidla v Mých filtrech
first-run-card-stat-blocked = Sledovací prvky a reklamy zablokované na tomto zařízení
# The button that saves the card's picture.
first-run-card-save = Uložit obrázek
first-run-card-done = Hotovo

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = Server { $host } nepřijal zadané uživatelské jméno a heslo.
first-run-remote-cloud-sign-in = Služba { $name } nepřijala přihlášení aplikace { -brand-short-name }.
first-run-remote-smb-denied-folder = Server { $host } přijal uživatelské jméno a heslo, ale účet nemá přístup ke složce, kterou jste vybrali.
first-run-remote-smb-denied-share = Server { $host } přijal uživatelské jméno a heslo, ale účet nemá přístup ke sdílené složce, kterou jste zadali.
first-run-remote-cloud-denied = Vaše úložiště { $name } nedovoluje aplikaci { -brand-short-name } otevřít složku, kterou jste vybrali.
first-run-remote-smb-gone-folder = { -brand-short-name } nemůže na serveru { $host } najít složku, kterou jste vybrali.
first-run-remote-smb-gone-share = { -brand-short-name } nemůže na serveru { $host } najít sdílenou složku, kterou jste zadali.
first-run-remote-cloud-gone-folder = { -brand-short-name } nemůže ve vašem úložišti { $name } najít složku, kterou jste vybrali.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } nemůže ve službě { $name } najít žádné vaše úložiště. Otevřete { $name } v panelu prohlížeče, nastavte si úložiště a zkuste to znovu.
first-run-remote-cloud-refused = Vaše úložiště { $name } se nepodařilo otevřít, protože služba { $name } vrátila chybu: { $code }.
first-run-remote-cloud-unreadable = Vaše úložiště { $name } se nepodařilo otevřít, protože odpověď služby { $name } se nepodařilo přečíst.
first-run-remote-cloud-setting-up = Služba { $name } vaše úložiště ještě připravuje. Zkuste to znovu za pár minut.
first-run-remote-smb-unreachable = Server { $host } je nedostupný. Zkontrolujte adresu serveru a ujistěte se, že je toto zařízení ve stejné síti jako server.
first-run-remote-cloud-unreachable = Služba { $name } je nedostupná. Zkontrolujte připojení k internetu.
first-run-remote-webdav-sign-in = Server { $host } nepřijal zadané uživatelské jméno a heslo.
first-run-remote-webdav-denied = { $name } nedovoluje aplikaci { -brand-short-name } složku otevřít.
first-run-remote-webdav-gone = { -brand-short-name } nemůže na adrese { $host } najít složku WebDAV. Zkontrolujte adresu serveru.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } nemůže na { $name } najít složku „{ $folder }“.
first-run-remote-webdav-not-webdav = Server { $host } na zadané adrese WebDAV nenabízí. Zkontrolujte adresu serveru.
first-run-remote-webdav-certificate = Toto zařízení nedůvěřuje certifikátu, který používá server { $host }.
first-run-remote-webdav-refused = Složku se nepodařilo otevřít, protože { $name } vrátil chybu: { $code }.
first-run-remote-webdav-unreachable = Server { $host } je přes HTTPS nedostupný. Zkontrolujte adresu serveru a připojení k síti.
first-run-remote-nextcloud-gone = { -brand-short-name } nemůže na { $name } najít vaše soubory.
first-run-remote-nextcloud-not-webdav = Složku v Nextcloudu se nepodařilo otevřít.
first-run-remote-nextcloud-missing = { -brand-short-name } nemůže na adrese { $host } najít Nextcloud. Zkontrolujte adresu serveru.
first-run-remote-nextcloud-sign-in-failed = Nepodařilo se přihlásit k Nextcloudu.
first-run-remote-make-refused = Složku se nepodařilo vytvořit, protože { $name } vrátil chybu: { $code }.
first-run-remote-make-not-made = Na { $name } se nepodařilo vytvořit složku s tímto názvem. Zkuste jiný název.
first-run-remote-make-denied = { $name } nedovoluje aplikaci { -brand-short-name } složku vytvořit.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Pokud se macOS zeptá, jestli { -brand-short-name } může použít „{ $label }“, zvolte Vždy povolit.
