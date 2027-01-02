# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Nem biztonságos
site-protection-label-dangerous = Veszélyes webhely

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Védelmek bekapcsolva
site-protection-name-off = A védelmek ki vannak kapcsolva ezen a webhelyen
site-protection-name-trackers =
    Védelmek: { $trackers ->
        [one] { $trackers } követő
       *[other] { $trackers } követő
    } blokkolva
site-protection-name-ads =
    Védelmek: { $ads ->
        [one] { $ads } hirdetés
       *[other] { $ads } hirdetés
    } blokkolva
site-protection-name-trackers-ads =
    Védelmek: { $trackers ->
        [one] { $trackers } követő
       *[other] { $trackers } követő
    } és { $ads ->
        [one] { $ads } hirdetés
       *[other] { $ads } hirdetés
    } blokkolva
site-protection-name-fingerprinters =
    Védelmek: { $fingerprinters ->
        [one] { $fingerprinters } ujjlenyomat-készítő
       *[other] { $fingerprinters } ujjlenyomat-készítő
    } kivédve
site-protection-name-trackers-fingerprinters =
    Védelmek: { $trackers ->
        [one] { $trackers } követő
       *[other] { $trackers } követő
    } blokkolva, { $fingerprinters ->
        [one] { $fingerprinters } ujjlenyomat-készítő
       *[other] { $fingerprinters } ujjlenyomat-készítő
    } kivédve
site-protection-name-ads-fingerprinters =
    Védelmek: { $ads ->
        [one] { $ads } hirdetés
       *[other] { $ads } hirdetés
    } blokkolva, { $fingerprinters ->
        [one] { $fingerprinters } ujjlenyomat-készítő
       *[other] { $fingerprinters } ujjlenyomat-készítő
    } kivédve
site-protection-name-trackers-ads-fingerprinters =
    Védelmek: { $trackers ->
        [one] { $trackers } követő
       *[other] { $trackers } követő
    } és { $ads ->
        [one] { $ads } hirdetés
       *[other] { $ads } hirdetés
    } blokkolva, { $fingerprinters ->
        [one] { $fingerprinters } ujjlenyomat-készítő
       *[other] { $fingerprinters } ujjlenyomat-készítő
    } kivédve
# What is wrong with the connection, then what the protections did.
site-protection-name-http = A kapcsolat nem biztonságos. { $protections }
site-protection-name-mixed = Az oldal egyes részei nem biztonságosak. { $protections }
site-protection-name-exception = Ön megbízik ennek a webhelynek a tanúsítványában. A { -brand-short-name } nem tudta ellenőrizni a tanúsítványt. { $protections }
site-protection-name-dangerous = Veszélyes webhely. A { -brand-short-name } blokkolta ezt a webhelyet.
site-protection-name-cert-error = Tanúsítványhiba. A { -brand-short-name } nem töltötte be az oldalt.
site-protection-name-https-only-error = A kapcsolat nem biztonságos. A { -brand-short-name } nem töltötte be az oldalt.
site-protection-name-net-error = Az oldal nem töltődött be.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Adatsértés ekkor: { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = A védelmek csak webhelyekre érvényesek.
site-protection-internal-extension-name = { $extension }, egy kiegészítő oldala. A védelmek csak webhelyekre érvényesek.
site-protection-internal-file-name = Helyi fájl. A védelmek csak webhelyekre érvényesek.
site-protection-internal-sval-name = { -brand-short-name }-oldal. A védelmek csak webhelyekre érvényesek.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Nem webhely
site-protection-internal-extension-status = Egy kiegészítő oldala
site-protection-internal-extension-line = Egy kiegészítőből
site-protection-internal-file-title = Helyi fájl
site-protection-internal-file-status = Ezen az eszközön
site-protection-internal-file-line = Egy fájl ezen az eszközön
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = A { -brand-short-name } saját oldala
site-protection-internal-sval-line = A { -brand-short-name } beépített része
site-protection-internal-well = A blokkolás és a webhelyvezérlők nem érvényesek a { -brand-short-name } saját oldalaira, a helyi fájlokra és a kiegészítőkre. Ezen az oldalon semmi sem éri el a hálózatot, hacsak Ön nem kéri.
site-protection-internal-well-other = Ennek az oldalnak nincs webcíme, ezért a blokkolás és a webhelyvezérlők nem érvényesek rá.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Védelmek
# The line under the site's name.
site-protection-status-on = Védelmek bekapcsolva
site-protection-status-off = A védelmek ki vannak kapcsolva ezen a webhelyen
site-protection-status-not-loaded = Az oldal nem töltődött be
# The button that goes back from a list or from the connection's details.
site-protection-back = Vissza
site-protection-footer-sync = A beállításai minden eszközére szinkronizálódnak.
site-protection-footer-private = A privát ablakokban megadott beállítások az ablakok bezárásáig érvényesek, és soha nem szinkronizálódnak.
# A link to Settings' list of sites.
site-protection-manage-sites = Webhelyek kezelése

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Ezen az oldalon
# The heading while protections are off for the site.
site-protection-rows-allowed = Engedélyezve ezen az oldalon
site-protection-list-trackers = Blokkolt követők
site-protection-list-trackers-on = Blokkolt követők itt: { $site }
site-protection-list-ads = Blokkolt hirdetések
site-protection-list-ads-on = Blokkolt hirdetések itt: { $site }
site-protection-list-fingerprinting = Kivédett ujjlenyomat-készítés
site-protection-list-fingerprinting-on = Kivédett ujjlenyomat-készítés itt: { $site }
site-protection-list-allowed = Betöltött követők
site-protection-list-allowed-on = Betöltött követők itt: { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = A Canvas hamis válaszokat adott
site-protection-false-fonts = A betűkészletek hamis válaszokat adtak
site-protection-false-canvas-fonts = A Canvas és a betűkészletek hamis válaszokat adtak
site-protection-list-empty = Ezen az oldalon most nincs semmi.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Egyéb
# The button that copies a listed site's addresses.
site-protection-list-copy = Másolás

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Beállítások
site-protection-switches-site = Ez a webhely
site-protection-switches-note = A módosítások újratöltik a lapot
site-protection-main = Védelmek
site-protection-main-site = Védelmek ezen a webhelyen
site-protection-main-sub = Blokkolja a követőket és a hirdetéseket, és ellenáll az ujjlenyomat-készítésnek.
site-protection-fp = Ujjlenyomat-készítés elleni védelem
site-protection-fp-sub = Kapcsolja ki, ha azt szeretné, hogy a webhely kiolvashassa az eszköze valódi értékeit.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Kapcsolja be, hogy ezen a webhelyen megmaradjon a teljes védelem.
site-protection-fp-private-fix = A privát ablakok ezen a webhelyen mindig a Mozilla javítását használják, ezért itt nem kapcsolhatja be a teljes védelmet.
site-protection-fp-private = Egy privát ablak nem kapcsolhatja ki külön az ujjlenyomat-készítés elleni védelmet. Inkább kapcsolja ki az összes védelmet ezen a webhelyen.
site-protection-compat = A Mozilla javítása gyengíti a védelmet ezen a webhelyen, így a webhely könnyebben felismerheti az eszközét.

## The connection's line in the protection panel

site-connection-line-secure = A kapcsolat biztonságos
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = A biztonsági szoftvere vagy az informatikai csapata láthatja ezt a webhelyet
site-connection-line-blocked-parts = A { -brand-short-name } blokkolta az oldal nem biztonságos részeit
site-connection-line-associated = Másik oldalról megnyitva
site-connection-line-http = A kapcsolat nem biztonságos
site-connection-line-mixed = Az oldal egyes részei nem biztonságosak
site-connection-line-exception = Tanúsítványkivétel
site-connection-line-cert-error = Tanúsítványhiba
site-connection-line-https-only-error = A kapcsolat nem biztonságos
site-connection-line-dangerous = Veszélyes webhely
site-connection-line-net-error = Nincs kapcsolat
site-connection-line-local = Nincs megjeleníthető kapcsolat
site-connection-note-custom-root = A vírusirtók és a munkahelyek gyakran így ellenőrzik a webhelyeket.
site-connection-note-blocked-parts = Ez az oldal egyes részeket úgy próbált betölteni, hogy mások belenyúlhattak volna, ezért a { -brand-short-name } blokkolta ezeket a részeket. Ha valami nem működik az oldalon, valószínűleg ez az oka.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Ez a kapcsolat nem privát
site-connection-card-http-body = Amit itt beír, például jelszavakat vagy kártyaszámokat, azt a hálózaton mások elolvashatják vagy módosíthatják.
site-connection-card-mixed-title = Az oldal egyes részei nem privátak
site-connection-card-mixed-body = Az oldal egyes képei vagy médiaelemei titkosítás nélkül töltődnek be, így a hálózaton mások láthatják vagy módosíthatják őket.
site-connection-card-exception-title = Ön úgy döntött, hogy megbízik ebben a tanúsítványban
site-connection-card-exception-body = A { -brand-short-name } nem tudta ellenőrizni, hogy ki üzemelteti ezt a webhelyet.
site-connection-card-cert-error-title = A { -brand-short-name } nem töltötte be ezt az oldalt
site-connection-card-cert-error-body = A { -brand-short-name } nem tudta ellenőrizni a webhely tanúsítványát. Lehet, hogy valaki a webhelynek adja ki magát.
site-connection-card-https-only-error-title = A { -brand-short-name } nem töltötte be ezt az oldalt
site-connection-card-https-only-error-body = Ez a webhely nem kínál biztonságos kapcsolatot, és a Csak HTTPS mód be van kapcsolva.
site-connection-card-dangerous-title = A { -brand-short-name } blokkolta ezt a webhelyet
site-connection-card-dangerous-body = Erről a webhelyről azt jelentették, hogy adatokat lop, vagy ártalmas szoftvert telepít.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = A kapcsolat biztonságos
site-connection-view-secure-sub = Ez a(z) { $site }, és amit küld, az titkosítva van.
site-connection-view-mixed-title = Az oldal egyes részei nem biztonságosak
site-connection-view-mixed-sub = Az oldal titkosítva van, de egyes képei vagy médiaelemei nem.
site-connection-view-exception-title = Ön megbízik ebben a tanúsítványban
site-connection-view-exception-sub = A { -brand-short-name } nem tudta ellenőrizni a tanúsítványt. Ön kivételt adott hozzá ehhez a webhelyhez.
site-connection-view-http-title = A kapcsolat nem biztonságos
site-connection-view-http-sub = A(z) { $site } nem használ HTTPS-t. Amit küld, azt a hálózaton bárki elolvashatja.
site-connection-view-cert-error-title = Tanúsítványhiba
site-connection-view-cert-error-sub = A { -brand-short-name } nem tudta ellenőrizni a webhely tanúsítványát, ezért nem töltötte be az oldalt.
site-connection-view-https-only-error-title = A kapcsolat nem biztonságos
site-connection-view-https-only-error-sub = A(z) { $site } webhelynek nincs biztonságos változata, ezért a { -brand-short-name } nem nyitotta meg.
site-connection-view-dangerous-title = Veszélyes webhely
site-connection-view-dangerous-sub = Ezt a webhelyet ártalmasként jelentették, ezért a { -brand-short-name } nem töltötte be.
# Opens the page's details in a window of their own.
site-connection-more = További információ
# Under "More information": the name of the window that opens.
site-connection-more-sub = Oldal adatai

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Ellenőrzött tulajdonos
site-cert-not-verified = Nincs ellenőrizve
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (az EU-ban ellenőrizve)
site-cert-issued-by = Kibocsátó
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (önaláírt)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (erre az eszközre telepítve)
# The dates the certificate is good for.
site-cert-valid = Érvényes
site-cert-encryption = Titkosítás
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Nincs
site-cert-remove-exception = Tanúsítványkivétel eltávolítása
site-cert-remove-exception-hint = A { -brand-short-name } újra figyelmeztetni fogja, és nem tölti be ezt a webhelyet.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Csak HTTPS ezen a webhelyen
site-https-only-note = Ki van kapcsolva, mert Ön kivételt tett. Kapcsolja be, hogy először a HTTPS-sel próbálkozzon. Újratölti a lapot.
site-https-only-note-private = Ki van kapcsolva, mert Ön kivételt tett ennél a webhelynél. Privát ablak nem távolíthatja el a kivételt.
site-https-only-note-saved = Ennél a webhelynél minden eszközön ki van kapcsolva. Kapcsolja be, hogy újra lássa a figyelmeztetést. Újratölti a lapot.
site-https-only-open = Webhely megnyitása
site-https-only-always-devices = Megnyitás mindig, minden eszközén
site-https-only-always = A webhely megnyitása mindig, figyelmeztetés nélkül

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Ennél a webhelynél adatsértés történt
site-breach-meta-accounts = { $month } · { $accounts } fiók
site-breach-body = Ha van itt fiókja, változtassa meg a jelszavát.
site-breach-body-exposed = Kiszivárgott adatok: { $classes }. Ha van itt fiókja, változtassa meg a jelszavát.
site-breach-source = Az adatok forrása: { $source }
site-breach-dismiss = Bezárás

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Webhelybeállítások
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Webhelybeállítások. Ennek a webhelynek van Colorshiftje.
site-controls-remove-name = Eltávolítás erről a webhelyről
site-controls-remove-count =
    { $count ->
        [one] Eltávolítás erről a webhelyről ({ $count } szabály távolít el itt elemeket)
       *[other] Eltávolítás erről a webhelyről ({ $count } szabály távolít el itt elemeket)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Eltávolítás erről a webhelyről: be. Kattintson a kilépéshez.
site-controls-remove-off-private = Eltávolítás erről a webhelyről (privát ablakokban kikapcsolva)
site-controls-remove-off-no-site = Eltávolítás erről a webhelyről (csak webhelyeken)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } elem levágva az újratöltésig)
site-controls-snip-on = Snip: be. Kattintson a kilépéshez.
site-controls-snip-off-no-site = Snip (csak webhelyeken)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (ezen az oldalon nem érhető el)
site-controls-markup-on = Markup: be. Kattintson a kilépéshez.
site-controls-colorshift-name = Colorshift ehhez a webhelyhez
site-controls-colorshift-off-private = Colorshift ehhez a webhelyhez (privát ablakokban kikapcsolva)
site-controls-colorshift-off-no-site = Colorshift ehhez a webhelyhez (csak webhelyeken)
site-controls-clean-address-name = Tiszta cím másolása

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Videó és hang
site-controls-media-sharing-screen = Videó és hang: lejátszás folyamatban. A videót és a hangot nem állíthatja le, amíg ez az oldal megosztja a képernyőjét.
site-controls-media-using-device = Videó és hang: lejátszás folyamatban. A videót és a hangot nem állíthatja le, amíg ez az oldal a kameráját vagy a mikrofonját használja.
site-controls-media-allowed-visit = Videó és hang: engedélyezve erre a látogatásra. Kattintson a leállításhoz.
site-controls-media-allowed-always = Videó és hang: mindig engedélyezve ezen a webhelyen. Kattintson a leállításhoz.
site-controls-media-allowed = Videó és hang: engedélyezve. Kattintson a leállításhoz.
site-controls-media-asked =
    { $what ->
        [video] Videó és hang: ez az oldal videót próbált lejátszani. Kattintson, hogy erre a látogatásra engedélyezze.
        [audio] Videó és hang: ez az oldal hangot próbált lejátszani. Kattintson, hogy erre a látogatásra engedélyezze.
       *[media] Videó és hang: ez az oldal médiát próbált lejátszani. Kattintson, hogy erre a látogatásra engedélyezze.
    }
site-controls-media-stopped-visit = Videó és hang: leállítva erre a látogatásra. Kattintson, hogy erre a látogatásra engedélyezze.
site-controls-media-blocked-always = Videó és hang: soha nincs engedélyezve ezen a webhelyen. Kattintson, hogy erre a látogatásra engedélyezze.
site-controls-media-blocked = Videó és hang: tiltva. Kattintson, hogy erre a látogatásra engedélyezze.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] A(z) { $host } videót szeretne lejátszani.
        [audio] A(z) { $host } hangot szeretne lejátszani.
       *[media] A(z) { $host } médiát szeretne lejátszani.
    }
site-media-ask-allow-visit = Engedélyezés erre a látogatásra
site-media-ask-allow-visit-accesskey = E
site-media-ask-block-visit = Tiltás erre a látogatásra
site-media-ask-block-visit-accesskey = T
site-media-ask-allow-always = Mindig engedélyezze
site-media-ask-allow-always-accesskey = M

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Képernyő
site-kind-geo = Hely
site-kind-xr = VR-headset
site-kind-serial = Soros eszköz
site-kind-desktop-notification = Értesítések
site-kind-persistent-storage = Tárhely
site-kind-storage-access = Sütik
# Stands for a kind that has no name of its own.
site-kind-other = Engedély

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: használatban. Kattintson a némításhoz.
site-controls-live-camera-muted = Kamera: némítva. Kattintson a némítás feloldásához.
site-controls-live-microphone = Mikrofon: használatban. Kattintson a némításhoz.
site-controls-live-microphone-muted = Mikrofon: némítva. Kattintson a némítás feloldásához.
site-controls-live-screen = Megosztja a képernyőjét. Kattintson a leállításhoz vagy a módosításhoz.
site-controls-live-xr = VR-headset: használatban. Kattintson a webhelybeállításokhoz.
site-controls-live-serial = Soros eszköz: használatban. Kattintson a webhelybeállításokhoz.
site-controls-location-asking = Hely: ez a webhely engedélyt kér. A kérdés nyitva van.
site-controls-location-waiting = Hely: ez a webhely engedélyt kér. Kattintson a válaszadáshoz.
site-controls-location-live = Hely: használatban. Kattintson, hogy ezen a webhelyen letiltsa a helymeghatározást, és újratöltse az oldalt.
site-controls-location-blocked = Hely: tiltva. Ez az oldal megpróbálta használni az Ön helyét. Kattintson, hogy ezen a webhelyen engedélyezze a helymeghatározást, és újratöltse az oldalt.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: ez a webhely engedélyt kér. A kérdés nyitva van.
site-controls-ask-waiting = { $name }: ez a webhely engedélyt kér. Kattintson a válaszadáshoz.
site-controls-ask-blocked = { $name }: tiltva ezen a webhelyen. Ez az oldal megpróbálta használni. Kattintson a webhelybeállításokhoz.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Webhelybeállítások
# Under the site's name at the top of the menu.
site-menu-status = Webhelybeállítások
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Újratölti a lapot
# A button on a row that puts the row's button beside the address.
site-menu-pin = Rögzítés a címsávba
site-menu-unpin = Feloldás a címsávból
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Privát ablak nem módosíthatja ezt a beállítást.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Most használatban
site-menu-sharing-screen = Képernyő megosztása
site-menu-sharing-window = Ablak megosztása
site-menu-sharing-tab = Lap megosztása
site-menu-stop = Leállítás
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Megosztás leállítása
site-menu-mute = Némítás
site-menu-unmute = Némítás feloldása
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Kamera némítása
site-menu-unmute-camera = Kamera némításának feloldása
site-menu-mute-microphone = Mikrofon némítása
site-menu-unmute-microphone = Mikrofon némításának feloldása

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = A webhely színeinek, témájának és betűkészletének módosítása
site-menu-colorshift-off-private = Privát ablakokban kikapcsolva, mert a Colorshift menti a módosításait.
site-menu-address-heading = Cím
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = A követési paraméterek nélkül
site-menu-clean-address-untracked = Nincs benne a { -brand-short-name } által ismert követési paraméter
site-menu-markup-heading = Markup
site-menu-markup-create = Markup létrehozása
site-menu-markup-exit = Kilépés a Markupból
site-menu-markup-sub = Kiemelések, teendők és megjegyzések ezen az oldalon
site-menu-markup-off = Ehhez az oldalhoz nem adhat Markupot

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elemek
site-menu-remove-label = Eltávolítás erről a webhelyről…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Elem eltávolítása…
site-menu-remove-sub = Minden látogatáskor
site-menu-remove-off-private = Privát ablakokban kikapcsolva, mert egy elem eltávolítása szabályt ment.
site-menu-snip-label = Snip…
site-menu-snip-sub = Az újratöltésig

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = A webhely eltávolítási szabályai
site-rules-label-scope = Eltávolítási szabályok ehhez: { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Mind a(z) { $count } megtekintése a Beállításokban
site-rules-manage = Kezelés a Beállításokban
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Jelenleg semmit sem távolít el ezen az oldalon
        [one] { $count } elemet távolít el ezen az oldalon
       *[other] { $count } elemet távolít el ezen az oldalon
    }
site-rule-stops-download = Megakadályoz egy letöltést ezen a webhelyen
site-rule-turned-off-on = Kikapcsolva itt: { $host }
site-rule-set-for-site = A teljes webhelyre beállítva
site-rule-set-for-scope = Erre beállítva: { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Szabály törlése
site-rule-delete-named = Szabály törlése: { $rule }
site-rule-delete-or-turn-on = Szabály törlése vagy visszakapcsolása
site-rule-delete-or-turn-on-named = Szabály törlése vagy visszakapcsolása: { $rule }
site-rule-delete-or-turn-off = Szabály törlése vagy kikapcsolása
site-rule-delete-or-turn-off-named = Szabály törlése vagy kikapcsolása: { $rule }
site-rule-delete-for-site = A szabály törlése a teljes webhelyre
site-rule-delete-for-scope = A szabály törlése ennél: { $scope }
site-rule-turn-on-for = A szabály visszakapcsolása itt: { $host }
site-rule-turn-off-on = A szabály kikapcsolása itt: { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Videó és hang
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Videó és hang ezen a webhelyen
site-menu-media-label-scope = Videó és hang itt: { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript ezen a webhelyen
site-menu-javascript-label-scope = JavaScript itt: { $scope }
site-menu-javascript-on = A JavaScript be van kapcsolva
site-menu-javascript-off = A JavaScript ki van kapcsolva
site-menu-javascript-note = A JavaScript kikapcsolása egyes webhelyeken hibát okoz.
site-menu-javascript-private = Privát ablak nem módosíthatja ezt a beállítást.
site-menu-links-heading = Hivatkozások
site-menu-keep-links = A hivatkozások ezen a lapon maradnak
site-menu-keep-links-note = A(z) { $scope } oldalai közötti hivatkozások nem nyithatnak új lapot vagy ablakot.
site-menu-compatibility-heading = Kompatibilitás
site-menu-identify-as-chrome = Azonosítás Chrome-ként
site-menu-identify-as-chrome-note = Azt közli a webhellyel, hogy Ön Chrome-ot használ. Egyes webhelyek letiltják a többi böngészőt, vagy nem működnek bennük megfelelően.
# The section's heading and the slider's name.
site-menu-zoom = Nagyítás
site-menu-zoom-reset = Visszaállítás
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Engedélyek
site-menu-permissions-scope = Ezek az engedélyek csak erre érvényesek: { $host }.
site-menu-storage-grants-heading = Beágyazott webhelyek, amelyek bejelentkezve tarthatják Önt ezen a webhelyen
# The permission to open one kind of link in another app.
site-permission-open-links = { $type } hivatkozások megnyitása
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Törlés: { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Használatban
site-permission-allowed-visit = Engedélyezve erre a látogatásra
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } blokkolva ezen az oldalon

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Sütik és oldaladatok törlése
site-menu-clear-data-title = Törli a(z) { $site } sütijeit és oldaladatait?
site-menu-clear-data-body = Kijelentkezik erről a webhelyről, és a lap újratöltődik.
site-menu-clear-data-cancel = Mégse
site-menu-clear-data-go = Törlés és újratöltés

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Csak ez a cím
site-scope-wide-sub = Teljes webhely

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Ami nincs beállítva ehhez: { $name }, az a teljes webhelyet követi.
site-scope-follows-host = Ami nincs beállítva a(z) { $port } porthoz, az ezt követi: { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = A(z) { $name } beállításai a(z) { $name } alatti minden címre érvényesek. Ami nincs beállítva ehhez: { $name }, az a teljes webhelyet követi.
site-scope-covers-port = A(z) { $name } beállításai csak a(z) { $port } portra érvényesek. Ami nincs beállítva a(z) { $port } porthoz, az ezt követi: { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] A(z) { $host } saját beállítást tart meg erre: { $list }.
       *[other] A(z) { $host } saját beállításokat tart meg ezekre: { $list }.
    }
site-scope-kind-style = stílus
site-scope-kind-fingerprinting = ujjlenyomat-készítés
site-scope-kind-protections = védelmek
site-scope-kind-javascript = JavaScript
site-scope-kind-links = hivatkozások
site-scope-kind-identify-as-chrome = Azonosítás Chrome-ként
site-scope-kind-media = videó és hang

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Engedélyezés
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Engedélyezés a munkamenetre
site-permission-block = Tiltás
site-permission-ask = Rákérdezés
# The permission that lets a site offer to install an extension.
site-permission-install = Kiegészítők telepítése

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Telepíthet kiegészítőket
site-permission-install-blocked = Nem telepíthet kiegészítőket
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: engedélyezve
        [session] { $label }: engedélyezve a munkamenetre
        [ask] { $label }: mindig kérdezzen rá
       *[blocked] { $label }: tiltva
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } itt: { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (alapértelmezett)

## Whether a site may play video and audio by itself

site-media-allow = Mindig engedélyezze
site-media-ask = Előbb kérdezzen
site-media-block = Mindig utasítsa el

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift ehhez a webhelyhez…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Megváltoztathatja a webhely megjelenését. A módosítások minden eszközére szinkronizálódnak.
site-style-close = Bezárás
site-style-reset = Visszaállítás
site-style-cancel = Mégse
site-style-save = Mentés
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Ennek a webhelynek van Colorshiftje.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Szín
site-style-wheel-line = Húzza a nagy pontot az oldal színezéséhez. Minél távolabb van a pont a középponttól, annál erősebb a színezés.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Világos színek
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Sötét színek
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Piros, erősség: { $strength } százalék
        [orange] Narancssárga, erősség: { $strength } százalék
        [yellow] Sárga, erősség: { $strength } százalék
        [green] Zöld, erősség: { $strength } százalék
        [teal] Kékeszöld, erősség: { $strength } százalék
        [blue] Kék, erősség: { $strength } százalék
        [purple] Lila, erősség: { $strength } százalék
       *[pink] Rózsaszín, erősség: { $strength } százalék
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Piros
        [orange] Narancssárga
        [yellow] Sárga
        [green] Zöld
        [teal] Kékeszöld
        [blue] Kék
        [purple] Lila
       *[pink] Rózsaszín
    }
site-style-tint-none = Nincs színezés
site-style-contrast = Kontraszt
site-style-brightness = Fényerő
site-style-saturation = Telítettség
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Nincs változás
site-style-adjustment-more = { $percent } százalékkal több
site-style-adjustment-less = { $percent } százalékkal kevesebb

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Téma
site-style-theme-auto = Automatikus
site-style-theme-light = Világos
site-style-theme-dark = Sötét
site-style-font = Betűkészlet
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Betűkészlet: { $font }
# The page's own font.
site-style-font-original = Eredeti
site-style-font-system = Rendszer
site-style-font-serif = Talpas
site-style-font-mono = Rögzített szélességű
# A font that is easy to read.
site-style-font-readable = Jól olvasható

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Piros színezés
        [orange] Narancssárga színezés
        [yellow] Sárga színezés
        [green] Zöld színezés
        [teal] Kékeszöld színezés
        [blue] Kék színezés
        [purple] Lila színezés
       *[pink] Rózsaszín színezés
    }
site-style-summary-contrast-first = Kontraszt { $value }
site-style-summary-contrast = kontraszt { $value }
site-style-summary-brightness-first = Fényerő { $value }
site-style-summary-brightness = fényerő { $value }
site-style-summary-saturation-first = Telítettség { $value }
site-style-summary-saturation = telítettség { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Világos téma
       *[dark] Sötét téma
    }
site-style-summary-theme =
    { $theme ->
        [light] világos téma
       *[dark] sötét téma
    }
site-style-summary-font-first =
    { $font ->
        [system] Rendszerbetűkészlet
        [serif] Talpas betűkészlet
        [mono] Rögzített szélességű betűkészlet
       *[readable] Jól olvasható betűkészlet
    }
site-style-summary-font =
    { $font ->
        [system] rendszerbetűkészlet
        [serif] talpas betűkészlet
        [mono] rögzített szélességű betűkészlet
       *[readable] jól olvasható betűkészlet
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Kattintson arra, amit el szeretne távolítani
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Kiválasztás
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = { $element } eltávolítása
site-picker-snip-title = Kattintson arra, amit le szeretne vágni
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Levágás
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = { $element } levágása

## The kinds of element the label and the slider name.

site-picker-element-image = Kép
site-picker-element-link = Hivatkozás
site-picker-element-frame = Keret
site-picker-element-video = Videó
site-picker-element-audio = Hang
site-picker-element-sidebar = Oldalsáv
site-picker-element-navigation = Navigáció
site-picker-element-header = Fejléc
site-picker-element-footer = Lábléc
site-picker-element-section = Szakasz
site-picker-element-button = Gomb
site-picker-element-dialog = Párbeszédablak
# Any other element.
site-picker-element-box = Doboz

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Eltávolítás erről a webhelyről
# The card's title, and the button that saves the rule.
site-picker-remove-from = Eltávolítás innen: { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Eltávolítás innen:
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Mennyit távolítson el
site-picker-count =
    { $count ->
        [one] { $count } elemet távolít el ezen az oldalon
       *[other] { $count } elemet távolít el ezen az oldalon
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = A letöltés megakadályozása is
site-picker-download-sub-image = A kép egyáltalán nem töltődik be ezen a webhelyen.
site-picker-download-sub-frame = A keret egyáltalán nem töltődik be ezen a webhelyen.
site-picker-download-sub-video = A videó egyáltalán nem töltődik be ezen a webhelyen.
site-picker-download-sub-audio = A hang egyáltalán nem töltődik be ezen a webhelyen.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Mentve a Saját szűrőkbe. Szinkronizálódik az eszközeire.
site-picker-cancel = Mégse
site-picker-remove = Eltávolítás

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Eltávolítva innen: { $site }
site-picker-snipped = Levágva. Az újratöltés visszahozza az elemet.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Az Eltávolítás erről a webhelyről itt ki van kapcsolva.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Elfelejti ezt: { $site }?
# The list of parts follows.
site-forget-body = Ez minden Workspace-ben törli a következőket:
# The button that forgets the site.
site-forget-ok = { $site } elfelejtése
site-forget-cancel = Mégse
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Minden eszközön
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Ezen az eszközön
site-forget-foot = A { -brand-short-name } a szinkronizált részeket a többi eszközéről is eltávolítja. A(z) { $site } elfelejtése nem vonható vissza.
site-forget-foot-unsynced = A { -brand-short-name } a szinkronizált részeket a többi eszközéről is eltávolítja. A(z) { $site } elfelejtése nem vonható vissza. A(z) { $site } előzményeinek egy része megmaradhat a többi eszközén.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = A webhely beállításai
site-forget-part-exceptions = Ujjlenyomat-készítési kivételek
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Eltávolított elemek szabályai
site-forget-part-favorites = Kedvencek és rögzített lapok
site-forget-part-archive = Archivált lapok
site-forget-part-history = Előzmények
site-forget-part-downloads = Letöltések
site-forget-part-data = Sütik és oldaladatok
site-forget-part-caches = Gyorsítótárak
site-forget-part-permissions = Engedélyek
site-forget-part-cert-exceptions = Tanúsítványkivételek
# The settings saved for single addresses of the site.
site-forget-part-hosts = Beállítások a(z) { $site } címeihez

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } látogatás
       *[other] { $count } látogatás
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } gazdagép
       *[other] { $count } gazdagép
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Csak sütik
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Számolás…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] A(z) { $site } egy részét nem sikerült elfelejteni
        [2] A(z) { $site } két részét nem sikerült elfelejteni
        [3] A(z) { $site } három részét nem sikerült elfelejteni
        [4] A(z) { $site } négy részét nem sikerült elfelejteni
        [5] A(z) { $site } öt részét nem sikerült elfelejteni
        [6] A(z) { $site } hat részét nem sikerült elfelejteni
        [7] A(z) { $site } hét részét nem sikerült elfelejteni
        [8] A(z) { $site } nyolc részét nem sikerült elfelejteni
        [9] A(z) { $site } kilenc részét nem sikerült elfelejteni
        [10] A(z) { $site } tíz részét nem sikerült elfelejteni
       *[other] A(z) { $site } { $count } részét nem sikerült elfelejteni
    }
site-forget-failed-reason = A { -brand-short-name } nem tudott a lemezre írni.
site-forget-try-again = Újrapróbálkozás

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafika
site-fp-canvas-noise-label = Canvas-zaj
site-fp-canvas-noise-note = Halvány zajt ad azokhoz a képekhez, amelyeket a webhelyek egy canvasról olvasnak vissza. A képszerkesztők apró színeltéréseket mutathatnak.
site-fp-webgl-bucket-label = WebGL-gyártók csoportosítása
site-fp-webgl-bucket-note = A videokártyáját egy gyakori típuscsaládként jelenti. Egyes játékok alacsonyabb minőséget választhatnak.
site-fp-webgpu-flag-label = A WebGPU tartalékjelzője rejtve
site-fp-webgpu-flag-note = Elrejti, hogy a WebGPU szoftveresen fut-e. A webhelyek olyan grafikával próbálkozhatnak, amelyet az eszköze nem tud gyorsan futtatni.
site-fp-webgpu-timestamps-label = A WebGPU időbélyeg-lekérdezései rejtve
site-fp-webgpu-timestamps-note = Elrejti a pontos GPU-időzítést. A GPU-profilozó eszközök elveszítik a pontos időméréseket.
site-fp-canvas-3p-label = Harmadik féltől származó canvas-olvasások blokkolva
site-fp-canvas-3p-note = A beágyazott keretek nem olvashatják ki a canvas képeit. A beágyazott térképek, captchák vagy szerkesztők hibásan működhetnek.
site-fp-webgl-fixed-label = Rögzített WebGL-karakterláncok
site-fp-webgl-fixed-note = Minden { -brand-short-name } ugyanazokat a grafikus karakterláncokat jelenti. A 3D-s webhelyek rossz shadereket választhatnak, vagy nem indulnak el.
site-fp-gl-limits-label = Korlátozott WebGL- és WebGPU-határértékek
site-fp-gl-limits-note = Gyakori grafikus határértékeket jelent. Az igényes 3D-s webhelyek csökkenthetik a részletességet, vagy hibásan működhetnek.
site-fp-gl-noise-label = WebGL-visszaolvasási zaj
site-fp-gl-noise-note = Zajt ad a WebGL-ből visszaolvasott képpontokhoz. A 3D-s eszközök képernyőképei szemcsésnek tűnhetnek.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Betűkészletek és szöveg
site-fp-lang-fonts-label = Csak a nyelvi csomagok betűkészletei
site-fp-lang-fonts-note = A webhelyek csak a rendszernyelveihez tartozó betűkészleteket látják. Az Ön által telepített betűkészletek nem látszanak.
site-fp-math-label = Szabványos matematikai eredmények
site-fp-math-note = A matematikai függvények minden eszközön ugyanazt az eredményt adják. A tudományos eszközök az utolsó számjegyben eltérhetnek.
site-fp-emoji-label = Beépített emodzsi-betűkészlet
site-fp-emoji-note = Az emodzsik a { -brand-short-name } saját betűkészletét használják, amely minden eszközön ugyanaz. Az emodzsik máshogy néznek ki, mint a rendszerén, a legújabbak pedig a rendszere stílusában jelenhetnek meg.
site-fp-generics-label = Korlátozott általános betűcsaládok
site-fp-generics-note = A talpas, a talp nélküli és a rögzített szélességű betűcsalád rögzített betűkészleteket jelent. Az oldalak egyszerűbbnek tűnhetnek a szándékoltnál.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Megjelenés
site-fp-accent-label = Az operációs rendszer kiemelőszíne rejtve
site-fp-accent-note = A webhelyek szabványos kiemelőszínt kapnak. Az űrlapvezérlők nem fognak egyezni a rendszere színével.
site-fp-a11y-hidden-label = A csökkentett átlátszóság és az invertált színek rejtve
site-fp-a11y-hidden-note = A webhelyek nem tudják megállapítani, hogy ezek a rendszerbeállítások be vannak-e kapcsolva, ezért nem alkalmazkodnak hozzájuk.
site-fp-srgb-label = sRGB és szabványos tartomány
site-fp-srgb-note = Szabványos kijelzőt jelent. A HDR- és a széles színterű képek szabványos színekkel jelennek meg.
site-fp-sys-colours-label = Helyettesítő rendszerszínek
site-fp-sys-colours-note = A webhelyek szabványos rendszerszíneket kapnak. Egyes vezérlők elüthetnek a témától.
site-fp-motion-label = A csökkentett mozgás és a kontraszt rejtve
site-fp-motion-note = A webhelyek nem látják, hogy csökkentett mozgást vagy nagyobb kontrasztot kért. Ha a csökkentett mozgásra vagy a nagyobb kontrasztra támaszkodik, hagyja ezt kikapcsolva, mert a webhelyek egyik beállítást sem fogják figyelembe venni.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Képernyő és ablak
site-fp-size-label = Csoportosított képernyőméret
site-fp-size-note = A képernyőjét egy gyakori méretként jelenti, amely legalább akkora, mint a valódi. A felugró ablakok kissé rossz helyen nyílhatnak meg.
site-fp-avail-label = Elérhető képernyő
site-fp-avail-note = Az elérhető képernyőt a teljes képernyőként jelenti. A felugró ablakok kissé rossz helyen nyílhatnak meg.
site-fp-outer-label = Külső ablakméret
site-fp-outer-note = Az ablakot az oldal és egy szabványos eszköztár összegeként jelenti. Az ablakhoz méretezett felugró ablakok mérete kissé eltérhet.
site-fp-pos-label = Ablakpozíció: 0,0
site-fp-pos-note = A webhelyek az ablakot a bal felső sarokban látják. Az ablak mellé helyezett felugró ablakok máshová kerülhetnek.
site-fp-depth-label = Színmélység
site-fp-depth-note = Azt a színmélységet jelenti, amelyet a rendszerén a legtöbb képernyő jelent. Nincs ismert hiba.
site-fp-size-tight-label = Szűkebb képernyőcsoportok
site-fp-size-tight-note = A képernyőjét néhány nagyon gyakori méret egyikeként jelenti, amely legalább akkora, mint a valódi. A felugró ablakok még inkább rossz helyen nyílhatnak meg.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Margókat ad hozzá, hogy az oldal gyakori méretű legyen. Sávokat fog látni az oldalak körül.
site-fp-dpr-label = Rögzített eszközképpont-arány
site-fp-dpr-note = Normál nagyításnál 2-es kijelzőméretezést jelent. A szöveg és a képek kissé életlennek tűnhetnek.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Hang, videó és média
site-fp-audio-noise-label = Hangzaj
site-fp-audio-noise-note = Nem hallható változást ad ahhoz a hanghoz, amelyet a webhelyek elemeznek vagy offline renderelnek. A hangeszközök egy hajszálnyival alacsonyabb szinteket mérhetnek.
site-fp-voices-label = Csak az operációs rendszer alapértelmezett hangjai
site-fp-voices-note = A felolvasás a rendszere saját hangjait használja az Ön nyelvéhez. Az Ön által hozzáadott vagy más nyelvekhez tartozó hangok nem érhetők el.
site-fp-vstats-label = Videó képkocka-statisztikái
site-fp-vstats-note = Elrejti az eldobott képkockák számát. A streamelő webhelyek kevésbé jól választhatnak minőséget.
site-fp-merr-label = Médiahibák szövege
site-fp-merr-note = A médiahibák általános üzeneteket adnak. A lejátszók kevésbé hasznos hibaüzeneteket mutathatnak.
site-fp-captions-label = Feliratok betöltése
site-fp-captions-note = A feliratfájlok úgy töltődnek be, mint az oldal többi tartalma. Egyes lejátszók feliratai nem jelenhetnek meg.
site-fp-devices-label = Állandó eszközlista az engedély megadása előtt
site-fp-devices-note = A webhelyek egy kamerát és egy mikrofont látnak, amíg nem engedélyezi az adott eszközfajtát. Az eszközválasztók csak az engedélyezés után mutatják egy eszközfajta teljes listáját.
site-fp-hwdec-label = Normalizált hardveres dekódolás és DRM
site-fp-hwdec-note = Szabványos videodekódolást jelent, és elrejti a hardveres DRM-et. A streamszolgáltatások alacsonyabb minőséget vagy felbontást választhatnak.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Nyelv és régió
site-fp-all-languages-label = Az összes nyelv közlése a webhelyekkel
site-fp-all-languages-note = A webhelyek felkínálhatják a többi nyelvét is, de így könnyebben követhető. Amíg ki van kapcsolva, a webhelyek csak az első nyelvét látják.
site-fp-tz-label = Hamisított időzóna
site-fp-tz-note = Az időzónáját UTC-ként jelenti. A naptárak és a foglalási webhelyek hibás időpontokat mutathatnak.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardver és eszközök
site-fp-real-cores-label = A processzormagok valódi számának jelentése
site-fp-real-cores-note = A nagy erőforrás-igényű webalkalmazások gyorsabban futhatnak, de Ön könnyebben követhető. Amíg ki van kapcsolva, minden webhely más számot lát, a magjai felétől az összes magjáig.
site-fp-touch-label = Összevont érintési pontok
site-fp-touch-note = Az érintéstámogatást igenként vagy nemként jelenti. Nincs ismert hiba.
site-fp-radius-label = Nullázott érintési sugár és erő
site-fp-radius-note = Elrejti az ujj méretét és a nyomás erejét. A rajzalkalmazások elveszítik az érintés nyomásérzékenységét.
site-fp-pdf-label = PDF-megjelenítő jelzője
site-fp-pdf-note = A webhelyek mindig beépített PDF-megjelenítőt látnak. Nincs ismert hiba.
site-fp-gp-id-label = Általános játékvezérlő-azonosítók
site-fp-gp-id-note = A szabványos játékvezérlők általános nevet jelentenek. Előfordulhat, hogy egy játék nem mutatja a vezérlője nevét.
site-fp-perm-states-label = Engedélyállapotok
site-fp-perm-states-note = A minden webhelyen letiltott engedélyek úgy látszanak, mintha még nem kérdeztek volna rájuk. Egy webhely olyan engedélyt kérhet, amelyet Ön mindenhol letilt.
site-fp-gp-block-label = Játékvezérlők blokkolva
site-fp-gp-block-note = A webhelyek nem használhatnak játékvezérlőket. A böngészős játékok nem látják a vezérlőjét.
site-fp-pen-label = Normalizált tollnyomás és -dőlés
site-fp-pen-note = A tollak rögzített nyomást és dőlést jelentenek. A rajzalkalmazások elveszítik a toll nyomásérzékenységét.
site-fp-kb-label = Hamisított billentyűzetkiosztás
site-fp-kb-note = Szabványos billentyűzetkiosztást jelent. A játékok és a gyorsbillentyűk rossz billentyűket mutathatnak.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Időzítés
site-fp-timers-label = Durvább időzítők
site-fp-timers-note = Durvábban kerekíti az időzítőket. Az animációk, a játékok és a teljesítménytesztek akadozhatnak.
site-fp-fps-label = 60 Hz-es képkockakorlát
site-fp-fps-note = Az animációkat másodpercenként 60 képkockára korlátozza. A magas képfrissítésű kijelzők kevésbé tűnnek folyamatosnak.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Hálózat
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (hívások a böngészőben)
site-fp-webrtc-on-label = Hívások engedélyezése
site-fp-webrtc-on-note = A hívások és a videocsevegés működnek. A webhelyek nem látják a helyi hálózati címét.
site-fp-webrtc-proxy-label = Csak a proxyján keresztül
site-fp-webrtc-proxy-note = A hívások csak a proxyján keresztül kapcsolódnak, és csak akkor, ha a szolgáltatás kínál azon keresztül elérhető továbbítót. Proxy nélkül a hívások nem kapcsolódnak.
site-fp-webrtc-off-label = Tiltás
site-fp-webrtc-off-note = A webhelyek nem használhatják a WebRTC-t. A böngészőben a hívások és a videocsevegés nem fognak működni.
site-fp-rtc-proxy-label = A WebRTC soha nem kerüli meg a proxyt
site-fp-rtc-proxy-note = A hívások is a proxyján keresztül mennek. Proxy mögött a hívások lassabban kapcsolódhatnak.
site-fp-partition-label = Particionált proxyzott kapcsolatok
site-fp-partition-note = Minden webhely saját proxyzott kapcsolatokat kap. Az oldalak kissé lassabban töltődhetnek be.
site-fp-prefetch-label = Előtöltés kikapcsolva
site-fp-prefetch-note = A { -brand-short-name } nem tölti be a hivatkozásokat, mielőtt rájuk kattintana. Az oldalak egy pillanattal később nyílhatnak meg.
site-fp-encrypted-dns-label = Titkosított DNS
site-fp-encrypted-dns-note = A { -brand-short-name } titkosított feloldón keresztül keresi ki a webhelyeket. Az útválasztók szűrői nem működnek tovább, ahogyan az otthoni vagy munkahelyi hálózatán lévő nevek sem, amíg hozzá nem adja őket itt: Biztonságos DNS › Belső nevek.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Adatvédelmi jelzések
site-fp-gpc-label = Globális adatvédelmi szabályozás (GPC)
site-fp-gpc-note = Közli a webhelyekkel, hogy ne adják el és ne osszák meg az adatait. Egyes helyeken a törvény kötelezi a webhelyeket a kérés teljesítésére.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Arra kéri a webhelyeket, hogy ne kövessék Önt. Semmi sem kötelezi a webhelyeket a kérés teljesítésére, és kevesen teszik meg.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Kompatibilitás
site-fp-moz-compat-label = A Mozilla kompatibilitási javításai
site-fp-moz-compat-note = Gyengíti a védelmet a Google és a Bing webhelyein, a Mozilla által közzétett lista alapján. Ez javíthatja ezeknek a webhelyeknek a működését, de így könnyebben felismerhetik az eszközét.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = A webhely zaj nélkül olvassa ki a canvas- és WebGL-képeket.
site-fp-exception-fonts-label = Telepített betűkészletek
site-fp-exception-fonts-note = A webhely látja az Ön által telepített betűkészleteket.
site-fp-exception-voices-label = Minden beszédhang
site-fp-exception-voices-note = A webhely a rendszere minden hangjával fel tud olvasni.
site-fp-exception-languages-label = Az összes nyelve
site-fp-exception-languages-note = A webhely látja az összes beállított nyelvét.
site-fp-exception-gpu-timing-label = WebGPU időbélyeg-lekérdezések
site-fp-exception-gpu-timing-note = A webhely pontosan mérheti a GPU munkájának idejét.
site-fp-exception-audio-label = Szabványos hanghardver
site-fp-exception-audio-note = A webhely szabványos mintavételi frekvenciát, kimeneti késleltetést és csatornaszámot lát.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Az ujjlenyomat-készítési kivételek csak névvel rendelkező webhelyeknél működnek, az ilyen címeknél nem.
