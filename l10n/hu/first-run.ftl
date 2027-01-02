# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Üdvözli a { -brand-short-name }
first-run-back = Vissza
first-run-later = Beállítás kihagyása
first-run-quit = Kilépés a { -brand-short-name }ból
first-run-continue = Tovább
first-run-start-browsing = Böngészés indítása
first-run-try-again = Újrapróbálkozás
first-run-cancel = Mégse
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = A beállítás állapota
# "Continue" is the label of first-run-continue.
first-run-step-failed = Valami hiba történt. Az újrapróbálkozáshoz kattintson a Tovább gombra.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Nyelv
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = A letöltés állapota
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = A { -brand-short-name } nem tudta letölteni ezt a nyelvet: { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Üdvözli a { -brand-short-name }
first-run-intro-welcome-body = Nézze meg röviden, hogyan működik a { -brand-short-name }.
first-run-intro-workspaces-heading = A lapjai Workspace-ekben vannak
first-run-intro-workspaces-body = Egy Workspace-ben vannak azok a lapok és csoportok, amelyek ahhoz kellenek, amin éppen dolgozik. A Workspace-ek között a lapok fölötti váltóval mozoghat. A Splitekkel egymás mellett jelenítheti meg a lapokat.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = A Launcher megnyitása: { $keys }
first-run-intro-launcher-body = Gépelve kereshet a weben, bármelyik Workspace bármelyik nyitott lapjára ugorhat, vagy parancsot futtathat. A @ rövidítésekkel adott webhelyeken kereshet.
first-run-intro-data-heading = Az adatai az Önéi maradnak
first-run-intro-data-body = A { -brand-short-name } blokkolja azokat a módszereket, amelyekkel a cégek követik Önt. A lapjai az Ön által felügyelt tárhelyen keresztül szinkronizálnak, és a { -brand-short-name } nem gyűjt személyes adatokat. Az ezen az eszközön futó MI-asszisztens csak akkor használhatja a { -brand-short-name }t, ha Ön is akarja, különben az MI teljesen kikapcsolható.
first-run-intro-next = Tovább
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Kezdés
first-run-intro-skip = Kihagyás

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Új lap
first-run-scene-work-name = Munka
first-run-scene-work-tab-roadmap = Q3 ütemterv
first-run-scene-work-tab-inbox = Beérkezett levelek
# Two tabs shown side by side.
first-run-scene-work-split-review = Dizájnszemle
first-run-scene-work-split-spec = Specifikáció vázlata
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Indulás
first-run-scene-work-group-tab-press = Sajtóanyag
first-run-scene-work-group-tab-status = Állapotoldal
first-run-scene-home-name = Otthon
first-run-scene-home-tab-groceries = Bevásárlás
first-run-scene-home-tab-bill = Villanyszámla
first-run-scene-home-tab-recipes = Hétköznapi receptek
first-run-scene-home-group-name = Kert
first-run-scene-home-group-tab-seeds = Vetőmagrendelés
first-run-scene-home-group-tab-tomato = Paradicsomgondozás
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Lisszaboni út
first-run-scene-trip-tab-flights = Repülőjegyek
first-run-scene-trip-tab-apartment = Apartman az Alfamában
first-run-scene-trip-tab-tram = A 28-as villamos menetrendje
first-run-scene-trip-group-name = Evés-ivás
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisszabon
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lissz
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Lisszaboni apartman az Alfamában
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = 28-as villamos · Lisszabon villamosai
first-run-scene-launcher-suggestion-weather = lisszabon időjárás május
first-run-scene-launcher-suggestion-train = lisszabon porto vonat
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Most használja először a { -brand-short-name }t?
first-run-question-new = Még nem használtam a { -brand-short-name }t
first-run-question-new-detail = A { -brand-short-name } beállítása ezen az eszközön.
first-run-question-join = Már használom a { -brand-short-name }t egy másik eszközön
first-run-question-join-detail = A Workspace-ei áthozása erre az eszközre.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Válassza ki a mappát, amelybe a másik eszköze szinkronizál
first-run-join-folder-body = A { -brand-short-name } abban a mappában keresi a Workspace-eit.
first-run-choose-folder = Mappa kiválasztása…
first-run-connect-smb = Csatlakozás SMB-kiszolgálóhoz…
first-run-connect-webdav = Csatlakozás WebDAV-kiszolgálóhoz…
first-run-connect-cloud = Csatlakozás ide: { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Szinkronizálás beállítása ezen keresztül: { $where }…
first-run-connecting = Csatlakozás ide: { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Csatlakozva ide: { $where }
first-run-folder-chosen = Mappa kiválasztva
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Módosítás
first-run-choose-another = Másik mappa választása
first-run-send-report = Jelentés küldése…
first-run-start-new-instead = Inkább újat kezdek
first-run-start-syncing-here = Szinkronizálás indítása itt
first-run-folder-empty = Ebbe a mappába nem szinkronizál más eszköz.
first-run-folder-empty-icloud = Ebbe a mappába nem szinkronizál más eszköz. Ha most állította be az iCloud Drive-ot ezen az eszközön, lehet, hogy a fájljai még letöltés alatt vannak.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Csatlakozás WebDAV-kiszolgálóhoz
first-run-nextcloud-heading = Csatlakozás a Nextcloudhoz
first-run-smb-heading = Csatlakozás SMB-kiszolgálóhoz
first-run-smb-host = Kiszolgáló címe
# The name of a shared folder on the server.
first-run-smb-share = Megosztás
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Megosztott
first-run-smb-user = Felhasználónév
first-run-smb-password = Jelszó
first-run-smb-connect = Csatlakozás
first-run-smb-choose = Mappa kiválasztása itt: { $host }
first-run-smb-not-kept = A { -brand-short-name } nem tudta menteni a jelszót, ezért nem használta a mappát.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = { $name }-mappa kiválasztása
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Vissza
first-run-cloud-new-folder = Új mappa…
first-run-cloud-folder-name = Mappa neve
first-run-cloud-create = Létrehozás
first-run-cloud-use = Ennek a mappának a használata
first-run-cloud-loading = Betöltés…
first-run-cloud-creating = „{ $name }” létrehozása…
first-run-cloud-setting-up = A(z) { $name } tárhelyének előkészítése…
first-run-cloud-empty = Nincsenek mappák
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Még nincsenek mappák. A { -brand-short-name } csak azokat a mappákat látja a Google Drive-jában, amelyeket maga hozott létre.
first-run-cloud-sign-in-failed = A { -brand-short-name } nem tudott bejelentkezni ide: { $name }.
first-run-cloud-not-kept = A { -brand-short-name } nem tudta menteni a(z) { $name } bejelentkezést, ezért nem használta a mappát.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Írja be a másik eszközén látható kódot
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = A másik eszközén nyissa meg a Beállítások › Szinkronizálás és eszközök › Az Ön eszközei részt, és a kód megjelenítéséhez válassza az Eszköz hozzáadása… gombot.
first-run-code-label = Kód
first-run-code-wrong = Ez a kód nem működött. Ellenőrizze a kódot a másik eszközén, és írja be újra.
first-run-waiting-for-service = Várakozás, amíg a(z) { $service } szinkronizál a másik eszközéről…
first-run-waiting = Várakozás a másik eszközére…
first-run-waiting-note-service = Ez néhány percig eltarthat. A másik eszközének is ebbe a mappába kell mentenie: { $folder }.
first-run-waiting-note = A másik eszközének is ebbe a mappába kell mentenie: { $folder }.
first-run-use-backup = Helyreállítás biztonsági mentésből
first-run-join-backup-heading = Írja be a mentési kulcsát
first-run-join-backup-body = A { -brand-short-name } a szinkronizálás beállításakor megmutatta Önnek ezt a kulcsot. Keresse a kulcsot a jelszókezelőjében, vagy az elmentett fájlban, illetve a kinyomtatott lapon.
first-run-backup-label = Mentési kulcs
first-run-adopting = A lapjai és a beállításai megnyitása…
first-run-joined = A lapjai és a beállításai megérkeztek.

## What is wrong with the folder, when joining fails

first-run-problem-gone = A mappa már nincs ott. Ha a mappa hálózati meghajtón vagy USB-meghajtón van, csatlakoztassa újra a meghajtót.
first-run-problem-denied = A { -brand-short-name }nak nincs engedélye a mappában lévő fájlok módosítására.
first-run-problem-offline = A { -brand-short-name } nem tudja olvasni a mappát. Ha a mappa hálózati meghajtón van, ellenőrizze, hogy csatlakozik-e a hálózathoz.
first-run-problem-too-large = A { -brand-short-name } nem tud megnyitni egy fájlt a mappában, mert a fájl túl nagy.
first-run-problem-bug = A { -brand-short-name } nem tudja megnyitni a lapjait és a beállításait. Ez a { -brand-short-name } hibája. Küldjön jelentést, hogy a hibát ki lehessen javítani.

## Importing from another browser

first-run-import-heading = Hozza át az adatait egy másik böngészőből
first-run-import-body = A nyitott lapjai Workspace-ekbe érkeznek. Minden profilból vagy Space-ből egy { -brand-short-name } Workspace lesz. A könyvjelzői a { -brand-short-name } Kedvencek menüjébe kerülnek.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Az Arc-kártyája is jön, az Arcban töltött éveivel együtt. A kártyát a beállítás végén láthatja.

## The first Workspace

first-run-workspace-heading = Nevezze el az első Workspace-ét
first-run-workspace-body = Egy Workspace-ben vannak azok a lapok és csoportok, amelyek ahhoz kellenek, amin éppen dolgozik.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Alapértelmezett Workspace
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Emodzsi

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Válasszon keresőszolgáltatást
first-run-search-join-body = A másik eszköze a(z) { $engine } keresőt használja, ezért a { -brand-short-name } itt is azt állította be alapértelmezettnek.
first-run-search-detail-ddg = Nem követi Önt. A hirdetések csak ahhoz igazodnak, amire rákeres.
first-run-search-detail-startpage = A Google találatai, anélkül, hogy a Google követné Önt.
first-run-search-detail-brave = A Brave saját találatai. Nem épít profilt Önről.
first-run-search-detail-kagi = Fizetős, hirdetések nélkül. A webhelyeket előrébb vagy hátrébb sorolhatja.
first-run-search-detail-google = A legtöbb találat. Követi Önt, hogy hirdetéseket mutasson.
first-run-search-detail-bing = A Microsoft keresője. Követi Önt, hogy hirdetéseket mutasson.
first-run-search-detail-ecosia = A nyereségéből fákat ültet.
first-run-search-detail-qwant = Európai székhelyű. Nem őrzi meg a keresési előzményeit.
first-run-search-detail-perplexity = MI-válaszok, a forrásokra mutató hivatkozásokkal.
first-run-search-detail-wikipedia = Csak a Wikipédiában keres.
first-run-search-kagi = A Kagihoz fiók kell.
first-run-search-kagi-sign-in = Bejelentkezés a Kagiba
first-run-search-kagi-open = Megnyílt egy új ablak. Ott jelentkezzen be a Kagiba.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Megnyitás újra
first-run-search-kagi-signed-in = Bejelentkezve a Kagiba.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Jelentkezzen be vagy regisztráljon a Kagiba. Ez az ablak magától bezárul, amikor végzett.

## How much to block

first-run-privacy-heading = Mennyit blokkoljon a { -brand-short-name }?
first-run-privacy-off = Nincs blokkolás
first-run-privacy-off-detail = A webhelyek minden kért hirdetést és követőt betöltenek.
first-run-privacy-balanced = Kiegyensúlyozott blokkolás
first-run-privacy-balanced-detail = Blokkolja a hirdetéseket és a követőket. A legtöbb webhely a megszokott módon működik.
first-run-privacy-strict = Szigorú blokkolás
first-run-privacy-strict-detail = A sütikről szóló felugró ablakokat, a közösségimédia-gombokat és a hivatkozásokban lévő követőket is blokkolja. Egyes webhelyek hibásan működhetnek.
first-run-privacy-always-on = Bármelyiket választja, a { -brand-short-name } továbbra is figyelmezteti a csaló és a kártékony szoftvert terjesztő webhelyekre.

## The password manager

first-run-password-manager-heading = Melyik jelszókezelőt használja?
first-run-password-manager-body = A { -brand-short-name } nem tárolja a jelszavait. Válassza ki a jelszókezelőjét, és a { -brand-short-name } telepíti a hozzá tartozó kiegészítőt.
# The last choice, after the password managers' names.
first-run-password-manager-none = Egyiket sem
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Nincs telepítve jelszókezelő kiegészítő. Később választhat egyet itt: Beállítások › Jelszavak › Jelszókezelő.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Még néhány dolog
first-run-more-body = Ezeket a választásokat később módosíthatja a Beállításokban.
first-run-more-on = Be
first-run-more-off = Ki
first-run-more-panel-side-title = Workspace-sáv
first-run-more-panel-side-text = Válassza ki, hogy az ablak melyik oldalára kerüljön a Workspace-sáv.
first-run-more-panel-side-left = Bal
first-run-more-panel-side-right = Jobb
first-run-more-toolbar-title = Címsáv
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Válassza ki, hová kerüljön a címsáv. A Zero-G a címsávot az oldal fölött lebegteti, és elrejti a Workspace-sávot.
# The address bar goes above the page.
first-run-more-toolbar-above = Felül
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = A sávban
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = MI-asszisztensek
first-run-more-agents-text = Az ezen az eszközön futó MI-asszisztensek használhatják a { -brand-short-name }t. Előbb továbbra is Ön hagy jóvá minden asszisztenst.
# A checkbox under the AI assistants setting.
first-run-more-tools = A webhelyek eszközöket kínálhatnak az MI-asszisztenseknek
first-run-more-tools-detail = Egy webhely eszközöket kínálhat az ügynököknek, például keresést egy áruházban vagy termékek összehasonlítását. Előbb Ön hagy jóvá minden webhelyet.
first-run-more-default-browser-title = Alapértelmezett böngésző
first-run-more-default-browser-text = Legyen a { -brand-short-name } az alapértelmezett webböngészője.
first-run-more-default-browser-yes = Igen
first-run-more-default-browser-no = Nem
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = A Workspace-ei közvetlenül szinkronizálnak a többi eszközével, így a változások néhány másodpercen belül megérkeznek ugyanazon a hálózaton vagy egy magánhálózaton, például a Tailscale-en.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Üdvözöljük, { $title }.
first-run-welcome-card = Üdvözli a { -brand-short-name }! Ez az Ön { -brand-short-name }-kártyája, egy kedves emlék arról, hogy csatlakozott a { -brand-short-name }hoz. Reméljük, örömét leli a { -brand-short-name }-kártyájában. Kérjük, ha van visszajelzése, ossza meg velünk.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Üdvözli a { -brand-short-name }! Ez az Ön { -brand-short-name }-kártyája, egy kedves emlék arról, hogy csatlakozott a { -brand-short-name }hoz. Mivel korábban az Arcot használta, áthoztuk az Arc-kártyája adatait. Reméljük, örömét leli a { -brand-short-name }-kártyájában. Kérjük, ha van visszajelzése, ossza meg velünk.
first-run-welcome-sync-new = A lapjai egyelőre csak ezen az eszközön vannak tárolva.
first-run-welcome-sync-join = A Workspace-ei a kiválasztott mappán keresztül szinkronizálnak a másik eszközével.
first-run-welcome-sync-here = A Workspace-ei a kiválasztott mappán keresztül szinkronizálnak.
first-run-welcome-set-up-sync = Szinkronizálás beállítása
first-run-welcome-importing = A { -brand-short-name } éppen áthozza az adatait innen: { $browser }.
first-run-welcome-imported = A { -brand-short-name } áthozta az adatait innen: { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Válassza ki az eszközei közös mappáját

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = { -brand-short-name }-kártya
first-run-card-saved = Mentve a letöltési mappájába { $file } néven.
first-run-card-save-failed = Nem sikerült menteni a képet.
# The dialog's title.
first-run-card-dialog-title = Az Ön { -brand-short-name }-kártyája
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Arc-felhasználó ezóta
first-run-card-fact-sval = { -brand-short-name }-felhasználó ezóta
first-run-card-fact-next = Következő csillag
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspace-ek
first-run-card-stat-tabs = Nyitott lapok
first-run-card-stat-favorites = Kedvencek
first-run-card-stat-pins = Rögzített lapok
first-run-card-stat-devices = Szinkronizált eszközök
first-run-card-stat-rules = Szabályok a Saját szűrőkben
first-run-card-stat-blocked = Ezen az eszközön blokkolt követők és hirdetések
# The button that saves the card's picture.
first-run-card-save = Kép mentése
first-run-card-done = Kész

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = A(z) { $host } nem fogadta el a megadott felhasználónevet és jelszót.
first-run-remote-cloud-sign-in = A(z) { $name } nem fogadta el a { -brand-short-name } bejelentkezését.
first-run-remote-smb-denied-folder = A(z) { $host } elfogadta a felhasználónevet és a jelszót, de a fiók nem fér hozzá a kiválasztott mappához.
first-run-remote-smb-denied-share = A(z) { $host } elfogadta a felhasználónevet és a jelszót, de a fiók nem fér hozzá a megadott megosztáshoz.
first-run-remote-cloud-denied = A(z) { $name } fiókja nem engedi, hogy a { -brand-short-name } megnyissa a kiválasztott mappát.
first-run-remote-smb-gone-folder = A { -brand-short-name } nem találja a kiválasztott mappát itt: { $host }.
first-run-remote-smb-gone-share = A { -brand-short-name } nem találja a megadott megosztást itt: { $host }.
first-run-remote-cloud-gone-folder = A { -brand-short-name } nem találja a kiválasztott mappát a(z) { $name } fiókjában.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = A { -brand-short-name } nem talál tárhelyet a(z) { $name } fiókjában. A tárhelye beállításához nyissa meg a(z) { $name } szolgáltatást egy böngészőlapon, majd próbálja újra.
first-run-remote-cloud-refused = A { -brand-short-name } nem tudta megnyitni a(z) { $name } fiókját, mert a(z) { $name } hibát küldött vissza: { $code }.
first-run-remote-cloud-unreadable = A { -brand-short-name } nem tudta megnyitni a(z) { $name } fiókját, mert nem tudta értelmezni, amit a(z) { $name } visszaküldött.
first-run-remote-cloud-setting-up = A(z) { $name } még előkészíti a tárhelyét. Próbálja újra néhány perc múlva.
first-run-remote-smb-unreachable = A { -brand-short-name } nem éri el ezt: { $host }. Ellenőrizze a kiszolgáló címét, és győződjön meg arról, hogy ez az eszköz ugyanazon a hálózaton van, mint a kiszolgáló.
first-run-remote-cloud-unreachable = A { -brand-short-name } nem éri el ezt: { $name }. Ellenőrizze az internetkapcsolatát.
first-run-remote-webdav-sign-in = A(z) { $host } nem fogadta el a megadott felhasználónevet és jelszót.
first-run-remote-webdav-denied = A(z) { $name } nem engedi, hogy a { -brand-short-name } megnyissa a mappát.
first-run-remote-webdav-gone = A { -brand-short-name } nem talál WebDAV-mappát itt: { $host }. Ellenőrizze a kiszolgáló címét.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = A { -brand-short-name } nem találja a(z) „{ $folder }” mappát itt: { $name }.
first-run-remote-webdav-not-webdav = A(z) { $host } a megadott címen nem kínál WebDAV-ot. Ellenőrizze a kiszolgáló címét.
first-run-remote-webdav-certificate = Ez az eszköz nem bízik meg a(z) { $host } által használt tanúsítványban.
first-run-remote-webdav-refused = A { -brand-short-name } nem tudta megnyitni a mappát, mert a(z) { $name } hibát küldött vissza: { $code }.
first-run-remote-webdav-unreachable = A { -brand-short-name } nem éri el HTTPS-en keresztül ezt: { $host }. Ellenőrizze a kiszolgáló címét és a hálózati kapcsolatát.
first-run-remote-nextcloud-gone = A { -brand-short-name } nem találja a fájljait itt: { $name }.
first-run-remote-nextcloud-not-webdav = A { -brand-short-name } nem tudta megnyitni a mappát a Nextcloudban.
first-run-remote-nextcloud-missing = A { -brand-short-name } nem talál Nextcloudot itt: { $host }. Ellenőrizze a kiszolgáló címét.
first-run-remote-nextcloud-sign-in-failed = A { -brand-short-name } nem tudott bejelentkezni a Nextcloudba.
first-run-remote-make-refused = A { -brand-short-name } nem tudta létrehozni a mappát, mert a(z) { $name } hibát küldött vissza: { $code }.
first-run-remote-make-not-made = A(z) { $name } nem tudott ilyen nevű mappát létrehozni. Próbálkozzon másik névvel.
first-run-remote-make-denied = A(z) { $name } nem engedi, hogy a { -brand-short-name } létrehozza a mappát.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Ha a macOS megkérdezi, hogy a { -brand-short-name } használhatja-e ezt: „{ $label }”, válassza a Mindig engedélyezés gombot.
