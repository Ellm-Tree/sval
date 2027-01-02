# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Visszajelzés küldése
# The name of the field the message is typed in.
feedback-message-label = Üzenet
feedback-message-placeholder = Probléma, ötlet, bármi. Ha valami nem sikerült, mit csinált éppen?
feedback-email = E-mail (nem kötelező)
feedback-reply-title = Ha segítséget szeretne, adja meg az e-mail-címét
feedback-reply-body = Az e-mail-címe nélkül nem tudunk válaszolni, és nem tudunk segíteni a hibaelhárításban. Mindenkinek válaszolunk, aki megadja az e-mail-címét.
feedback-privacy-note = A { -brand-short-name } csak azt küldi el, ami itt fel van sorolva. A jelentésben semmi sem azonosítja Önt, hacsak meg nem adja az e-mail-címét, és a { -brand-short-name } kiszolgálója nem őrzi meg az IP-címét.
feedback-cancel = Mégse
feedback-send = Küldés
feedback-sending = Küldés…
# The Send button after a send has failed.
feedback-send-again = Küldés újra
feedback-close = Bezárás
feedback-thanks = Köszönjük, a visszajelzését elküldtük.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Hivatkozási szám: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Jelentés küldése…
feedback-report-sent = Jelentés elküldve

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = A visszajelzéssel együtt elküldve
feedback-list-meta =
    { $count ->
        [one] { $count } elem · { $size }
       *[other] { $count } elem · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Mindig elküldve
# A mark on a crash that was sent before.
feedback-tag-sent = Elküldve
feedback-too-large = Túl nagy a küldéshez
# Opens an item to show exactly what would be sent.
feedback-view = Megtekintés

## An item opened with View

feedback-back = Vissza
feedback-view-meta = { $size } · pontosan így lesz elküldve
feedback-view-meta-too-large = { $size } · túl nagy a küldéshez
feedback-crash-explanation = Az összeomlási pillanatkép bináris, ezért itt az látható, hogy mi van a pillanatképben. Ha elküldi a pillanatképet, az pontosan úgy megy el, ahogyan a lemezen van.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Méret
feedback-crash-time = Időpont
# The kind of process that crashed.
feedback-crash-process = Folyamat
feedback-crash-id = Összeomlás-azonosító
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = A folyamat által betöltött programkönyvtárak
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = A folyamat által betöltött programkönyvtárak · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Az összeomlás megjegyzései, a pillanatképpel együtt extra.json néven elküldve

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Nem sikerült elérni a { -brand-short-name } visszajelzési kiszolgálóját
feedback-unreachable-body = A { -brand-short-name } nem tudott csatlakozni a feedback.sval.app címhez. Ellenőrizze az internetkapcsolatát, valamint a proxy- és tűzfalbeállításokat, majd küldje el újra.
feedback-offline-title = Nincs internetkapcsolat
feedback-offline-body = Csatlakozzon az internethez, majd küldje el újra. Az üzenete és a választásai megmaradnak.
feedback-server-title = Hiba történt a { -brand-short-name } visszajelzési kiszolgálóján
feedback-server-body = A feedback.sval.app { $status } hibával válaszolt. A hiba a { -brand-short-name } oldalán van. Próbálja újra néhány perc múlva.
feedback-server-body-no-status = A feedback.sval.app nem válaszolt. A hiba a { -brand-short-name } oldalán van. Próbálja újra néhány perc múlva.
feedback-rejected-title = A { -brand-short-name } visszajelzési kiszolgálója nem fogadta el a jelentést
# Under feedback-rejected-title.
feedback-rejected-body = A visszajelzési kiszolgáló { $status } hibával válaszolt.
feedback-rejected-body-no-status = A visszajelzési kiszolgáló nem fogadta el a jelentést.
feedback-collect-title = Nem sikerült összeállítani a jelentést
feedback-collect-body = A { -brand-short-name } nem tudta összeállítani azt, ami a visszajelzésével együtt elmegy.
feedback-try-again = Újrapróbálkozás

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = A { -brand-short-name } verziója és az Ön rendszere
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
    { -brand-short-name } { $version }, build: { $build }, csatorna: { $channel } · { $rosetta ->
        [true] { $os }, { $arch }, Rosetta alatt
       *[false] { $os }, { $arch }
    } · { $troubleshoot ->
        [true] hibaelhárítási módban
       *[false] nem hibaelhárítási módban
    } · { $locale }
feedback-part-log = A { -brand-short-name } hibanaplója
feedback-part-log-description = A { -brand-short-name } és a böngésző saját kódja által írt legutóbbi figyelmeztetések és hibák. Címek, fájlútvonalak és nevek nélkül.
feedback-part-state = A { -brand-short-name } állapota
feedback-part-state-description = Működik-e a szinkronizálás és a Crosslink Sync, a védelmi beállításai, a legutóbbi frissítés és az, hogy mióta fut a { -brand-short-name }. Az eszközei, ablakai, Workspace-ei, csoportjai, Splitjei, lapjai, rögzített lapjai, Kedvencei és párosított ügynökei száma. Nevek, címsorok és címek nélkül.
feedback-part-system = Memória, lemez és asztal
feedback-part-system-description = Az eszköz kerekített memóriája és szabad lemezterülete, valamint a { -brand-short-name } folyamatainak száma és memóriahasználata. Linuxon az asztali környezete, a Wayland vagy az X11, és a { -brand-short-name } csomagja.
feedback-part-prefs = Az Ön által módosított böngészőbeállítások
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Minden olyan beállítás neve és értéke, amely már nem az alapértelmezett, például browser.startup.page = 3. A szöveget tartalmazó beállítások, például a kezdőlapja, csak „(changed)” formában jelennek meg.
feedback-part-extensions = Telepített kiegészítők · { $count }
feedback-part-extensions-description = Név, azonosító, verzió, be van-e kapcsolva, és működik-e a { -brand-short-name }lal. A kiegészítők fájljai és beállításai nem.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Név, azonosító, verzió, be van-e kapcsolva, és működik-e a { -brand-short-name }lal. A kiegészítők fájljai és beállításai nem.
feedback-part-extensions-description-more = { $names } és még { $more }. Név, azonosító, verzió, be van-e kapcsolva, és működik-e a { -brand-short-name }lal. A kiegészítők fájljai és beállításai nem.
feedback-part-graphics = Videokártya és illesztőprogram
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu }, { $compositor }, valamint az illesztőprogram verziója. Mely hardveres gyorsítási funkciók vannak kikapcsolva vagy hibásak, továbbá az egyes kijelzők mérete, képfrissítési gyakorisága, méretezése és HDR-állapota.
feedback-part-graphics-description-no-gpu = A videokártyája, { $compositor }, valamint az illesztőprogram verziója. Mely hardveres gyorsítási funkciók vannak kikapcsolva vagy hibásak, továbbá az egyes kijelzők mérete, képfrissítési gyakorisága, méretezése és HDR-állapota.
feedback-part-graphics-description-no-compositor = { $gpu } a kompozitorával, valamint az illesztőprogram verziója. Mely hardveres gyorsítási funkciók vannak kikapcsolva vagy hibásak, továbbá az egyes kijelzők mérete, képfrissítési gyakorisága, méretezése és HDR-állapota.
feedback-part-graphics-description-unknown = A videokártyája a kompozitorával, valamint az illesztőprogram verziója. Mely hardveres gyorsítási funkciók vannak kikapcsolva vagy hibásak, továbbá az egyes kijelzők mérete, képfrissítési gyakorisága, méretezése és HDR-állapota.
feedback-part-crashes = Összeomlások listája · { $count }
feedback-part-crashes-description = A legutóbbi összeomlások azonosítója és időpontja. Maguk a pillanatképek nem.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Böngésző-összeomlás pillanatképe · { $time }
feedback-crash-title-content = Lapösszeomlás pillanatképe · { $time }
feedback-crash-title-other = A(z) { $process } folyamat összeomlásának pillanatképe · { $time }
feedback-crash-description-main = A { -brand-short-name } fő folyamata memóriájának másolata és a betöltött programkönyvtárak.
feedback-crash-description-content = Az összeomlott lap memóriájának másolata és a betöltött programkönyvtárak.
feedback-crash-description-other = Az összeomlott { $process } folyamat memóriájának másolata és a betöltött programkönyvtárak.
# A warning under a crash snapshot's description.
feedback-crash-warning = Tartalmazhatja a megnyitott oldalai egyes részeit.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Összeomlás · { $time }
feedback-crash-sent-description = Már elküldve az összeomlás után megjelent párbeszédablakból.
