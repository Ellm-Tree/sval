# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Standardval för alla webbplatser
settings-sites-defaults-description = En webbplats följer de här standardvalen tills du gör ett val för webbplatsen.
settings-sites-defaults-javascript = Kör JavaScript på alla webbplatser
settings-sites-defaults-javascript-description = JavaScript-knappen bredvid adressfältet slår på eller stänger av JavaScript för en enskild webbplats.
settings-sites-defaults-media = Video och ljud som startar av sig självt
settings-sites-defaults-permissions = Behörigheter

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } behåller det här privata fönstrets val för varje webbplats tills du stänger fönstret.
# The accessible name of the list.
settings-sites-list-label = Dina webbplatser
# The heading over the list of sites.
settings-sites-heading = Dina webbplatser
settings-sites-search = Hitta en webbplats
settings-sites-add = Lägg till webbplats
settings-sites-empty-title = Inga webbplatser än
settings-sites-empty-body = En webbplats visas i listan när du har gjort ett val för webbplatsen, eller när { -brand-short-name } sparar webbplatsens zoomnivå, stavningsspråk, uppladdningsmapp, kakor eller andra data på den här enheten.
settings-sites-empty-body-private = En webbplats visas i listan när du har gjort ett val för webbplatsen i det här fönstret.
settings-sites-no-match-title = Inga webbplatser matchar ”{ $typed }”
settings-sites-no-match-body = Kontrollera stavningen eller prova ett annat ord.
settings-sites-no-kind-title = Inga webbplatser av den här typen
settings-sites-no-kind-body = Välj en annan typ av webbplats att visa.
settings-sites-show-all = Visa alla webbplatser
settings-sites-show-more = Visa { $count } till
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Visa
settings-sites-filter-all = Alla webbplatser
settings-sites-filter-off = Alla skydd av
settings-sites-filter-fingerprinting = Skydd mot fingeravtrycksspårning av
settings-sites-filter-exceptions = Undantag från skydd mot fingeravtrycksspårning
settings-sites-filter-hidden = Borttagna element
settings-sites-filter-js-allow = JavaScript tillåtet
settings-sites-filter-js-block = JavaScript blockerat
settings-sites-filter-permissions = Med behörigheter
settings-sites-filter-extensions = Med egna val för tillägg
settings-sites-filter-media =
    { $choice ->
        [allow] Video och ljud: Tillåt alltid
        [ask] Video och ljud: Fråga först
       *[block] Video och ljud: Neka alltid
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Alla skydd på
settings-sites-protections-full = Alla skydd på, utan Mozillas korrigering
settings-sites-protections-fingerprinting = Skydd mot fingeravtrycksspårning av
settings-sites-protections-off = Alla skydd av

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Webbplats eller adress
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Lägg till en webbplats
settings-sites-add-empty = Skriv en webbplats eller klistra in en adress.
settings-sites-add-invalid = Ange en webbplats som ebay.co.uk, eller klistra in en adress.
settings-sites-add-covers = Inställningarna för { $site } gäller alla adresser på { $site }.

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

settings-sites-differs-exceptions = Undantag från skydd mot fingeravtrycksspårning: { $list }
settings-sites-differs-insecure = Öppnas utan varning när webbplatsen inte är säker
settings-sites-differs-media =
    { $choice ->
        [allow] Video och ljud: tillåt alltid
        [ask] Video och ljud: fråga först
       *[block] Video och ljud: neka alltid
    }
settings-sites-differs-js-allow = JavaScript tillåtet
settings-sites-differs-js-block = JavaScript blockerat
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } borttaget element
       *[other] { $count } borttagna element
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } på
       *[off] { $name } av
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } element visas igen
       *[other] { $count } element visas igen
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Inställningar bara för adresser på den här webbplatsen
settings-sites-remove = Ta bort
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Ta bort valen för { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Återställer { $site } till standardvalen. Kakor och inloggningar finns kvar.
settings-sites-remove-title-host = Tar bort valen för { $host }. Allt kommer från { $site } igen.
settings-sites-remove-title-with-hosts = Återställer { $site } till standardvalen. Adresser på { $site } behåller sina val. Kakor och inloggningar finns kvar.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } har tagits bort.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Ta bort valen för { $site }?
settings-sites-reset-body =
    { $count ->
        [one] Valen för { $site } återställs till standardvalen, och { -brand-short-name } tar bort regeln för borttagna element på { $site } från Mina filter.
       *[other] Valen för { $site } återställs till standardvalen, och { -brand-short-name } tar bort de { $count } reglerna för borttagna element på { $site } från Mina filter.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Valen och undantagen från skydd mot fingeravtrycksspårning för { $site } återställs till standardvalen, och { -brand-short-name } tar bort regeln för borttagna element på { $site } från Mina filter.
       *[other] Valen och undantagen från skydd mot fingeravtrycksspårning för { $site } återställs till standardvalen, och { -brand-short-name } tar bort de { $count } reglerna för borttagna element på { $site } från Mina filter.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Ta bort val och { $count } regel
       *[other] Ta bort val och { $count } regler
    }
settings-sites-reset-keeps = Kakor, inloggningar och webbplatsdata finns kvar. Du förblir inloggad.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Stoppar en nedladdning
settings-sites-hidden-show = Visa igen
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Visa { $rule } igen
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Öppna i Mina filter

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
        [one] { $first } och { $count } val till
       *[other] { $first } och { $count } val till
    }
settings-sites-page-stored-zoom-first = Zoomad till { $percent }%
settings-sites-page-stored-zoom-later = zoomad till { $percent }%
settings-sites-page-stored-spellcheck-first = Stavningskontroll på { $language }
settings-sites-page-stored-spellcheck-later = stavningskontroll på { $language }
settings-sites-page-stored-upload-first = Uppladdningsmapp sparad
settings-sites-page-stored-upload-later = uppladdningsmapp sparad
settings-sites-page-stored-data-first = { $size } webbplatsdata
settings-sites-page-stored-data-later = med { $size } webbplatsdata
settings-sites-page-stored-cookies-first = Kakor
settings-sites-page-stored-cookies-later = med kakor
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Webbplatser
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Inställningar
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Mer
# The accessible name of that button.
settings-sites-page-more-label = Mer för den här webbplatsen
# The menu's item.
settings-sites-page-add-address-item = Lägg till en adress…
settings-sites-page-private-note = Ändringar för den här webbplatsen gäller tills du stänger det här privata fönstret
settings-sites-page-nothing-saved = Inget är sparat för { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Gäller för
settings-sites-page-scope-whole = Hela webbplatsen
# The last choice in that menu.
settings-sites-page-scope-add-address = Lägg till en adress…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Adress på { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Lägg till en adress
settings-sites-page-add-address-covers-host = Behörigheter sparas bara för { $address }. Övriga inställningar gäller { $host }.
settings-sites-page-add-address-covers-site = Behörigheter sparas bara för { $address }. Övriga inställningar gäller hela webbplatsen.
settings-sites-page-add-address-empty = Skriv en adress på { $site }.
settings-sites-page-add-address-invalid = Ange en adress på { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Hela webbplatsen
settings-sites-page-whole-note = De här inställningarna gäller alla adresser på { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = För { $host }
settings-sites-page-host-note = Allt som inte är inställt för { $host } följer hela webbplatsen.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Standard
settings-sites-page-protections = Skydd
settings-sites-page-protections-description = Skydden blockerar spårare och annonser och motverkar fingeravtrycksspårning.
settings-sites-page-media = Video och ljud
settings-sites-page-media-default =
    { $choice ->
        [allow] Standard för alla webbplatser: Tillåt alltid
        [ask] Standard för alla webbplatser: Fråga först
       *[block] Standard för alla webbplatser: Neka alltid
    }
settings-sites-page-exceptions = Undantag från skydd mot fingeravtrycksspårning
settings-sites-page-exceptions-description = Skript i den här listan kan läsa uppgifter om din enhet.
settings-sites-page-exceptions-protection-off = Skyddet mot fingeravtrycksspårning är av för den här webbplatsen, så webbplatsen kan läsa alla värden.
settings-sites-page-exceptions-private = Privata fönster kan inte spara undantag från skyddet mot fingeravtrycksspårning.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Tillåtet
settings-sites-page-javascript-blocked = Blockerat
settings-sites-page-javascript-default-allowed = Standard för alla webbplatser: tillåtet
settings-sites-page-javascript-default-blocked = Standard för alla webbplatser: blockerat
settings-sites-page-keep-links = Behåll länkar i den här fliken
settings-sites-page-keep-links-description = Länkar mellan sidor på { $site } kan inte öppna en ny flik eller ett nytt fönster.
settings-sites-page-identify-as-chrome = Identifiera som Chrome
settings-sites-page-identify-as-chrome-description = Talar om för den här webbplatsen att du använder Chrome. Vissa webbplatser blockerar andra webbläsare eller fungerar dåligt i dem. När du ändrar det här uppdateras webbplatsens öppna flikar.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Tillägg

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Behörigheter
settings-sites-page-permissions-description = De här gäller i alla Workspaces.
settings-sites-page-permissions-none = Inga behörigheter är sparade för { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } på { $scheme }-sidor
settings-sites-page-permission-name-address = { $label } för { $address }
settings-sites-page-permission-name-scheme-address = { $label } på { $scheme }-sidor för { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Standard ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Tillåt
settings-sites-page-cookie-block = Blockera
settings-sites-page-permission-granted-by-default = { -brand-short-name } tillåter detta som standard
settings-sites-page-permission-cookie-exception = Ett undantag från din kakinställning

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Borttagna element
settings-sites-page-hidden-every-port = Borttagna element förblir borttagna på alla portar på { $host }.
settings-sites-page-hidden-empty-title = Inget borttaget än
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Delar av den här webbplatsen som du tar bort med Ta bort från den här webbplatsen visas här.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } följer också { $count } regel för hela webbplatsen.
       *[other] { $host } följer också { $count } regler för hela webbplatsen.
    }
settings-sites-page-markup = Markup-anteckningar
settings-sites-page-markup-empty-title = Inga Markup-anteckningar
settings-sites-page-markup-empty-body = Anteckningar som du gör på den här webbplatsens sidor med Markup visas här.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } anteckning
       *[other] { $count } anteckningar
    }
settings-sites-page-markup-open = Öppna
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Öppna { $page }
settings-sites-page-markup-clear = Rensa Markup-anteckningar
settings-sites-page-markup-clear-title = Rensa Markup-anteckningarna på { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } anteckning och anteckningens svar tas bort från alla enheter.
       *[other] { $count } anteckningar och anteckningarnas svar tas bort från alla enheter.
    }
settings-sites-page-markup-clear-confirm = Rensa
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Ta bort
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Borttagen
settings-sites-page-style-undo = Ångra
settings-sites-page-style-inherited-site = { $style }. Denna Colorshift är sparad för hela webbplatsen.
settings-sites-page-style-inherited-host = { $style }. Denna Colorshift är sparad för { $host }.
settings-sites-page-style-empty-title = Ingen Colorshift än
settings-sites-page-style-empty-body = Färgerna, temat och teckensnittet som du väljer med Colorshift visas här.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Webbplatsdata
settings-sites-page-data-reading = Läser fortfarande sparade data. Workspaces och storlekar visas här när läsningen är klar.
settings-sites-page-data-reading-slow = Det tar ett tag att läsa sparade data.
settings-sites-page-data-empty-title = Inga kakor eller webbplatsdata
settings-sites-page-data-empty-body = Det som den här webbplatsen sparar på den här enheten visas här.
settings-sites-page-data-shared = Delad kakburk
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Isolerad
# A Workspace with no name.
settings-sites-page-data-untitled = Namnlös Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Borttagen Workspace
settings-sites-page-data-removed-description = Workspacen har tagits bort
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Bara kakor
settings-sites-page-data-clear = Rensa
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Rensa: { $name }
settings-sites-page-data-not-cleared = Inte rensat. { -brand-short-name } kunde inte skriva till disken.
settings-sites-page-data-clear-again = Försök igen
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Försök rensa igen: { $name }
settings-sites-page-data-clear-everywhere = Rensa överallt
settings-sites-page-clear-everywhere-title = Rensa { $site } överallt?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Rensningen loggar ut dig från { $site } i alla Workspaces.
settings-sites-page-clear-everywhere-body = Rensningen loggar ut dig från { $site } i alla Workspaces och tar bort webbplatsens kakor och webbplatsdata.
settings-sites-page-clear-everywhere-body-size = Rensningen loggar ut dig från { $site } i alla Workspaces och tar bort { $size } kakor och webbplatsdata.
settings-sites-page-clear-everywhere-body-places = Rensningen loggar ut dig från { $site } i alla Workspaces och tar bort webbplatsens kakor och webbplatsdata från { $places }.
settings-sites-page-clear-everywhere-body-size-places = Rensningen loggar ut dig från { $site } i alla Workspaces och tar bort { $size } kakor och webbplatsdata från { $places }.
settings-sites-page-clear-everywhere-confirm = Rensa och logga ut
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = den delade kakburken
settings-sites-page-data-place-removed = en borttagen Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Glöm den här webbplatsen
settings-sites-page-forget-description = Rensar allt som { -brand-short-name } sparar för { $site }, i alla Workspaces.
settings-sites-page-forget-nothing = Inget att glömma.
settings-sites-page-forget-button = Glöm…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } har glömts
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Försök igen
