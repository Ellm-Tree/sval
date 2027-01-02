# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Alapértelmezések minden webhelyhez
settings-sites-defaults-description = A webhelyek ezeket az alapértelmezéseket követik, amíg nem dönt másként egy webhelynél.
settings-sites-defaults-javascript = JavaScript futtatása minden webhelyen
settings-sites-defaults-javascript-description = A címsáv melletti JavaScript gomb egy-egy webhelyen kapcsolja be vagy ki a JavaScriptet.
settings-sites-defaults-media = Magától induló videó és hang
settings-sites-defaults-permissions = Engedélyek

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = A { -brand-short-name } az ablak bezárásáig őrzi meg az ebben a privát ablakban az egyes webhelyeknél megadott beállításokat.
# The accessible name of the list.
settings-sites-list-label = Az Ön webhelyei
# The heading over the list of sites.
settings-sites-heading = Az Ön webhelyei
settings-sites-search = Webhely keresése
settings-sites-add = Webhely hozzáadása
settings-sites-empty-title = Még nincs webhely
settings-sites-empty-body = Egy webhely akkor kerül a listára, ha beállít nála valamit, vagy ha a { -brand-short-name } ezen az eszközön tárolja a webhely nagyítási szintjét, helyesírás-ellenőrzési nyelvét, feltöltési mappáját, sütijeit vagy más adatait.
settings-sites-empty-body-private = Egy webhely akkor kerül a listára, ha ebben az ablakban beállít nála valamit.
settings-sites-no-match-title = Egy webhely sem felel meg ennek: „{ $typed }”
settings-sites-no-match-body = Ellenőrizze a helyesírást, vagy próbálkozzon másik szóval.
settings-sites-no-kind-title = Nincs ilyen típusú webhely
settings-sites-no-kind-body = Válasszon másik megjelenítendő webhelytípust.
settings-sites-show-all = Minden webhely megjelenítése
settings-sites-show-more = További { $count } megjelenítése
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Megjelenítés
settings-sites-filter-all = Minden webhely
settings-sites-filter-off = Minden védelem kikapcsolva
settings-sites-filter-fingerprinting = Ujjlenyomat-készítés elleni védelem kikapcsolva
settings-sites-filter-exceptions = Ujjlenyomat-készítési kivételek
settings-sites-filter-hidden = Eltávolított elemek
settings-sites-filter-js-allow = JavaScript engedélyezve
settings-sites-filter-js-block = JavaScript tiltva
settings-sites-filter-permissions = Engedélyekkel
settings-sites-filter-extensions = Kiegészítőkapcsolókkal
settings-sites-filter-media =
    { $choice ->
        [allow] Videó és hang: Mindig engedélyezze
        [ask] Videó és hang: Előbb kérdezzen
       *[block] Videó és hang: Mindig utasítsa el
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Minden védelem bekapcsolva
settings-sites-protections-full = Minden védelem bekapcsolva, a Mozilla javítása nélkül
settings-sites-protections-fingerprinting = Ujjlenyomat-készítés elleni védelem kikapcsolva
settings-sites-protections-off = Minden védelem kikapcsolva

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Webhely vagy cím
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Webhely hozzáadása
settings-sites-add-empty = Írjon be egy webhelyet, vagy illesszen be egy címet.
settings-sites-add-invalid = Adjon meg egy webhelyet, például ebay.co.uk, vagy illesszen be egy címet.
settings-sites-add-covers = A(z) { $site } beállításai a(z) { $site } minden címére érvényesek.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Ujjlenyomat-készítési kivételek: { $list }
settings-sites-differs-insecure = Figyelmeztetés nélkül megnyílik, ha a webhely nem biztonságos
settings-sites-differs-media =
    { $choice ->
        [allow] Videó és hang: mindig engedélyezze
        [ask] Videó és hang: előbb kérdezzen
       *[block] Videó és hang: mindig utasítsa el
    }
settings-sites-differs-js-allow = JavaScript engedélyezve
settings-sites-differs-js-block = JavaScript tiltva
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } eltávolított elem
       *[other] { $count } eltávolított elem
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } bekapcsolva
       *[off] { $name } kikapcsolva
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } elem újra látható
       *[other] { $count } elem újra látható
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Csak a webhely egyes címeire vannak beállítások
settings-sites-remove = Eltávolítás
# The accessible name of settings-sites-remove.
settings-sites-remove-label = A(z) { $site } beállításainak eltávolítása
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Visszaállítja a(z) { $site } webhelyet az alapértelmezésekre. A sütik és a bejelentkezések megmaradnak.
settings-sites-remove-title-host = Eltávolítja a(z) { $host } beállításait. Újra minden a(z) { $site } beállításait követi.
settings-sites-remove-title-with-hosts = Visszaállítja a(z) { $site } webhelyet az alapértelmezésekre. A(z) { $site } címei megtartják a beállításaikat. A sütik és a bejelentkezések megmaradnak.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } eltávolítva.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Eltávolítja a(z) { $site } beállításait?
settings-sites-reset-body =
    { $count ->
        [one] A(z) { $site } beállításai visszaállnak az alapértelmezésekre, és a { -brand-short-name } törli a Saját szűrőkből a(z) { $site } eltávolított elemre vonatkozó szabályát.
       *[other] A(z) { $site } beállításai visszaállnak az alapértelmezésekre, és a { -brand-short-name } törli a Saját szűrőkből a(z) { $site } { $count } eltávolított elemre vonatkozó szabályát.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] A(z) { $site } beállításai és ujjlenyomat-készítési kivételei visszaállnak az alapértelmezésekre, és a { -brand-short-name } törli a Saját szűrőkből a(z) { $site } eltávolított elemre vonatkozó szabályát.
       *[other] A(z) { $site } beállításai és ujjlenyomat-készítési kivételei visszaállnak az alapértelmezésekre, és a { -brand-short-name } törli a Saját szűrőkből a(z) { $site } { $count } eltávolított elemre vonatkozó szabályát.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Eltávolítás és { $count } szabály törlése
       *[other] Eltávolítás és { $count } szabály törlése
    }
settings-sites-reset-keeps = A sütik, a bejelentkezések és az oldaladatok megmaradnak. Bejelentkezve marad.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Megakadályoz egy letöltést
settings-sites-hidden-show = Megjelenítés újra
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = { $rule } megjelenítése újra
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Megnyitás a Saját szűrőkben

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } és még { $count } beállítás
       *[other] { $first } és még { $count } beállítás
    }
settings-sites-page-stored-zoom-first = Nagyítás: { $percent }%
settings-sites-page-stored-zoom-later = nagyítás: { $percent }%
settings-sites-page-stored-spellcheck-first = Helyesírás-ellenőrzés nyelve: { $language }
settings-sites-page-stored-spellcheck-later = helyesírás-ellenőrzés nyelve: { $language }
settings-sites-page-stored-upload-first = Megjegyzett feltöltési mappa
settings-sites-page-stored-upload-later = megjegyzett feltöltési mappa
settings-sites-page-stored-data-first = { $size } oldaladat
settings-sites-page-stored-data-later = { $size } oldaladat
settings-sites-page-stored-cookies-first = Sütik
settings-sites-page-stored-cookies-later = sütik
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Webhelyek
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Beállítások
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Továbbiak
# The accessible name of that button.
settings-sites-page-more-label = További lehetőségek ehhez a webhelyhez
# The menu's item.
settings-sites-page-add-address-item = Cím hozzáadása…
settings-sites-page-private-note = A webhely módosításai a privát ablak bezárásáig érvényesek
settings-sites-page-nothing-saved = A(z) { $site } webhelyhez nincs mentve semmi.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Érvényes erre
settings-sites-page-scope-whole = Teljes webhely
# The last choice in that menu.
settings-sites-page-scope-add-address = Cím hozzáadása…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Cím a(z) { $site } webhelyen
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Cím hozzáadása
settings-sites-page-add-address-covers-host = Az engedélyek csak a(z) { $address } címhez lesznek mentve. A többi beállítás erre érvényes: { $host }.
settings-sites-page-add-address-covers-site = Az engedélyek csak a(z) { $address } címhez lesznek mentve. A többi beállítás a teljes webhelyre érvényes.
settings-sites-page-add-address-empty = Írjon be egy címet a(z) { $site } webhelyről.
settings-sites-page-add-address-invalid = Adjon meg egy címet a(z) { $site } webhelyről.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Teljes webhely
settings-sites-page-whole-note = Ezek a beállítások a(z) { $site } minden címére érvényesek.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Ehhez: { $host }
settings-sites-page-host-note = Ami nincs beállítva ehhez: { $host }, az a teljes webhelyet követi.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Alapértelmezett
settings-sites-page-protections = Védelmek
settings-sites-page-protections-description = A védelmek blokkolják a követőket és a hirdetéseket, és ellenállnak az ujjlenyomat-készítésnek.
settings-sites-page-media = Videó és hang
settings-sites-page-media-default =
    { $choice ->
        [allow] Alapértelmezés minden webhelyre: Mindig engedélyezze
        [ask] Alapértelmezés minden webhelyre: Előbb kérdezzen
       *[block] Alapértelmezés minden webhelyre: Mindig utasítsa el
    }
settings-sites-page-exceptions = Ujjlenyomat-készítési kivételek
settings-sites-page-exceptions-description = A listán szereplő parancsfájlok kiolvashatják az eszköze részleteit.
settings-sites-page-exceptions-protection-off = Ezen a webhelyen ki van kapcsolva az ujjlenyomat-készítés elleni védelem, így a webhely minden értéket kiolvashat.
settings-sites-page-exceptions-private = A privát ablakok nem őrizhetnek meg ujjlenyomat-készítési kivételeket.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Engedélyezve
settings-sites-page-javascript-blocked = Tiltva
settings-sites-page-javascript-default-allowed = Alapértelmezés minden webhelyre: engedélyezve
settings-sites-page-javascript-default-blocked = Alapértelmezés minden webhelyre: tiltva
settings-sites-page-keep-links = A hivatkozások ezen a lapon maradnak
settings-sites-page-keep-links-description = A(z) { $site } oldalai közötti hivatkozások nem nyithatnak új lapot vagy ablakot.
settings-sites-page-identify-as-chrome = Azonosítás Chrome-ként
settings-sites-page-identify-as-chrome-description = Azt közli a webhellyel, hogy Ön Chrome-ot használ. Egyes webhelyek letiltják a többi böngészőt, vagy nem működnek bennük megfelelően. A módosítás újratölti a webhely nyitott lapjait.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Kiegészítők

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Engedélyek
settings-sites-page-permissions-description = Ezek minden Workspace-ben érvényesek.
settings-sites-page-permissions-none = A(z) { $site } webhelyhez nincs mentett engedély.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } – { $scheme } oldalakon
settings-sites-page-permission-name-address = { $label } – ehhez: { $address }
settings-sites-page-permission-name-scheme-address = { $label } – { $scheme } oldalakon, ehhez: { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Alapértelmezett ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Engedélyezés
settings-sites-page-cookie-block = Tiltás
settings-sites-page-permission-granted-by-default = A { -brand-short-name } ezt alapértelmezés szerint megadja
settings-sites-page-permission-cookie-exception = Kivétel a sütibeállítása alól

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Eltávolított elemek
settings-sites-page-hidden-every-port = Az eltávolított elemek a(z) { $host } minden portján eltávolítva maradnak.
settings-sites-page-hidden-empty-title = Még semmi sincs eltávolítva
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Itt jelennek meg a webhely azon részei, amelyeket az Eltávolítás erről a webhelyről paranccsal távolít el.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] A(z) { $host } a teljes webhely { $count } szabályát is követi.
       *[other] A(z) { $host } a teljes webhely { $count } szabályát is követi.
    }
settings-sites-page-markup = Markup-jegyzetek
settings-sites-page-markup-empty-title = Nincsenek Markup-jegyzetek
settings-sites-page-markup-empty-body = Itt jelennek meg a webhely oldalain a Markuppal készített jegyzetei.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } jegyzet
       *[other] { $count } jegyzet
    }
settings-sites-page-markup-open = Megnyitás
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = { $page } megnyitása
settings-sites-page-markup-clear = Markup-jegyzetek törlése
settings-sites-page-markup-clear-title = Törli a Markup-jegyzeteket itt: { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } jegyzet és a rá adott válaszok minden eszközről törlődnek.
       *[other] { $count } jegyzet és a rájuk adott válaszok minden eszközről törlődnek.
    }
settings-sites-page-markup-clear-confirm = Törlés
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Eltávolítás
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Eltávolítva
settings-sites-page-style-undo = Visszavonás
settings-sites-page-style-inherited-site = { $style }. Ez a Colorshift a teljes webhelyhez van mentve.
settings-sites-page-style-inherited-host = { $style }. Ez a Colorshift ehhez van mentve: { $host }.
settings-sites-page-style-empty-title = Még nincs Colorshift
settings-sites-page-style-empty-body = Itt jelennek meg a Colorshifttel választott színek, téma és betűkészlet.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Oldaladatok
settings-sites-page-data-reading = A tárolt adatok beolvasása még tart. Ha elkészült, itt jelennek meg a Workspace-ek és a méretek.
settings-sites-page-data-reading-slow = A tárolt adatok beolvasása eltart egy ideig.
settings-sites-page-data-empty-title = Nincsenek sütik vagy oldaladatok
settings-sites-page-data-empty-body = Itt jelenik meg, amit ez a webhely ezen az eszközön tárol.
settings-sites-page-data-shared = Közös sütitároló
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Elszigetelt
# A Workspace with no name.
settings-sites-page-data-untitled = Névtelen Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Eltávolított Workspace
settings-sites-page-data-removed-description = A Workspace-t törölték
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Csak sütik
settings-sites-page-data-clear = Törlés
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Törlés: { $name }
settings-sites-page-data-not-cleared = Nem törlődött. A { -brand-short-name } nem tudott a lemezre írni.
settings-sites-page-data-clear-again = Újrapróbálkozás
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Törlés újrapróbálása: { $name }
settings-sites-page-data-clear-everywhere = Törlés mindenhol
settings-sites-page-clear-everywhere-title = Törli mindenhol ezt: { $site }?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = A törlés minden Workspace-ben kijelentkezteti Önt innen: { $site }.
settings-sites-page-clear-everywhere-body = A törlés minden Workspace-ben kijelentkezteti Önt innen: { $site }, és törli a webhely sütijeit és oldaladatait.
settings-sites-page-clear-everywhere-body-size = A törlés minden Workspace-ben kijelentkezteti Önt innen: { $site }, és töröl { $size } sütit és oldaladatot.
settings-sites-page-clear-everywhere-body-places = A törlés minden Workspace-ben kijelentkezteti Önt innen: { $site }, és törli a webhely sütijeit és oldaladatait ezekről a helyekről: { $places }.
settings-sites-page-clear-everywhere-body-size-places = A törlés minden Workspace-ben kijelentkezteti Önt innen: { $site }, és töröl { $size } sütit és oldaladatot ezekről a helyekről: { $places }.
settings-sites-page-clear-everywhere-confirm = Törlés és kijelentkezés
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = a közös sütitároló
settings-sites-page-data-place-removed = egy eltávolított Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Webhely elfelejtése
settings-sites-page-forget-description = Töröl mindent, amit a { -brand-short-name } a(z) { $site } webhelyről tárol, minden Workspace-ben.
settings-sites-page-forget-nothing = Nincs mit elfelejteni.
settings-sites-page-forget-button = Elfelejtés…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } elfelejtve
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Újrapróbálkozás
