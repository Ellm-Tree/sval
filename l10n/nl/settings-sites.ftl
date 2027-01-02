# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Standaardinstellingen voor elke website
settings-sites-defaults-description = Een website volgt deze standaardinstellingen tot u een keuze voor de website maakt.
settings-sites-defaults-javascript = JavaScript uitvoeren op elke website
settings-sites-defaults-javascript-description = De JavaScript-knop naast de adresbalk schakelt JavaScript voor één website in of uit.
settings-sites-defaults-media = Video en audio die vanzelf starten
settings-sites-defaults-permissions = Toestemmingen

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } bewaart de keuzes van dit privévenster voor elke website tot u het venster sluit.
# The accessible name of the list.
settings-sites-list-label = Uw websites
# The heading over the list of sites.
settings-sites-heading = Uw websites
settings-sites-search = Website zoeken
settings-sites-add = Website toevoegen
settings-sites-empty-title = Nog geen websites
settings-sites-empty-body = Een website komt in de lijst zodra u een keuze voor de website maakt, of zodra { -brand-short-name } het zoomniveau, de spellingtaal, de uploadmap, cookies of andere gegevens van de website op dit apparaat bewaart.
settings-sites-empty-body-private = Een website komt in de lijst zodra u in dit venster een keuze voor de website maakt.
settings-sites-no-match-title = Geen websites komen overeen met ‘{ $typed }’
settings-sites-no-match-body = Controleer de spelling of probeer een ander woord.
settings-sites-no-kind-title = Geen websites van deze soort
settings-sites-no-kind-body = Kies een andere soort website om te tonen.
settings-sites-show-all = Alle websites tonen
settings-sites-show-more = Nog { $count } tonen
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Tonen
settings-sites-filter-all = Alle websites
settings-sites-filter-off = Alle bescherming uitgeschakeld
settings-sites-filter-fingerprinting = Bescherming tegen fingerprinting uitgeschakeld
settings-sites-filter-exceptions = Fingerprinting-uitzonderingen
settings-sites-filter-hidden = Verwijderde elementen
settings-sites-filter-js-allow = JavaScript toegestaan
settings-sites-filter-js-block = JavaScript geblokkeerd
settings-sites-filter-permissions = Met toestemmingen
settings-sites-filter-extensions = Met extensieschakelaars
settings-sites-filter-media =
    { $choice ->
        [allow] Video en audio: Altijd toestaan
        [ask] Video en audio: Eerst vragen
       *[block] Video en audio: Altijd weigeren
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Alle bescherming ingeschakeld
settings-sites-protections-full = Alle bescherming ingeschakeld, zonder de oplossing van Mozilla
settings-sites-protections-fingerprinting = Bescherming tegen fingerprinting uitgeschakeld
settings-sites-protections-off = Alle bescherming uitgeschakeld

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Website of adres
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Een website toevoegen
settings-sites-add-empty = Typ een website of plak een adres.
settings-sites-add-invalid = Voer een website in zoals ebay.co.uk, of plak een adres.
settings-sites-add-covers = Instellingen voor { $site } gelden voor elk adres op { $site }.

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

settings-sites-differs-exceptions = Fingerprinting-uitzonderingen: { $list }
settings-sites-differs-insecure = Wordt zonder waarschuwing geopend wanneer de website niet beveiligd is
settings-sites-differs-media =
    { $choice ->
        [allow] Video en audio: altijd toestaan
        [ask] Video en audio: eerst vragen
       *[block] Video en audio: altijd weigeren
    }
settings-sites-differs-js-allow = JavaScript toegestaan
settings-sites-differs-js-block = JavaScript geblokkeerd
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } verwijderd element
       *[other] { $count } verwijderde elementen
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } aan
       *[off] { $name } uit
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } element weer getoond
       *[other] { $count } elementen weer getoond
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Alleen instellingen voor adressen op deze website
settings-sites-remove = Verwijderen
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Keuzes voor { $site } verwijderen
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Zet { $site } terug naar de standaardinstellingen. Cookies en aanmeldingen blijven.
settings-sites-remove-title-host = Verwijdert de keuzes voor { $host }. Alles komt weer van { $site }.
settings-sites-remove-title-with-hosts = Zet { $site } terug naar de standaardinstellingen. Adressen op { $site } behouden hun keuzes. Cookies en aanmeldingen blijven.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } is verwijderd.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Keuzes voor { $site } verwijderen?
settings-sites-reset-body =
    { $count ->
        [one] De keuzes voor { $site } gaan terug naar de standaardinstellingen, en { -brand-short-name } verwijdert de verwijderregel voor { $site } uit Mijn filters.
       *[other] De keuzes voor { $site } gaan terug naar de standaardinstellingen, en { -brand-short-name } verwijdert de { $count } verwijderregels voor { $site } uit Mijn filters.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] De keuzes en fingerprinting-uitzonderingen voor { $site } gaan terug naar de standaardinstellingen, en { -brand-short-name } verwijdert de verwijderregel voor { $site } uit Mijn filters.
       *[other] De keuzes en fingerprinting-uitzonderingen voor { $site } gaan terug naar de standaardinstellingen, en { -brand-short-name } verwijdert de { $count } verwijderregels voor { $site } uit Mijn filters.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Verwijderen en { $count } regel wissen
       *[other] Verwijderen en { $count } regels wissen
    }
settings-sites-reset-keeps = Cookies, aanmeldingen en websitegegevens blijven. U blijft aangemeld.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Stopt een download
settings-sites-hidden-show = Weer tonen
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = { $rule } weer tonen
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Openen in Mijn filters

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
        [one] { $first } en nog { $count } keuze
       *[other] { $first } en nog { $count } keuzes
    }
settings-sites-page-stored-zoom-first = Ingezoomd tot { $percent }%
settings-sites-page-stored-zoom-later = ingezoomd tot { $percent }%
settings-sites-page-stored-spellcheck-first = Spellingcontrole: { $language }
settings-sites-page-stored-spellcheck-later = spellingcontrole: { $language }
settings-sites-page-stored-upload-first = Uploadmap onthouden
settings-sites-page-stored-upload-later = uploadmap onthouden
settings-sites-page-stored-data-first = { $size } aan websitegegevens
settings-sites-page-stored-data-later = met { $size } aan websitegegevens
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = met cookies
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Websites
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Instellingen
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Meer
# The accessible name of that button.
settings-sites-page-more-label = Meer voor deze website
# The menu's item.
settings-sites-page-add-address-item = Adres toevoegen…
settings-sites-page-private-note = Wijzigingen voor deze website blijven tot u dit privévenster sluit
settings-sites-page-nothing-saved = Er is niets opgeslagen voor { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Geldt voor
settings-sites-page-scope-whole = Hele website
# The last choice in that menu.
settings-sites-page-scope-add-address = Adres toevoegen…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Adres op { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Een adres toevoegen
settings-sites-page-add-address-covers-host = Toestemmingen worden alleen voor { $address } opgeslagen. Andere instellingen gelden voor { $host }.
settings-sites-page-add-address-covers-site = Toestemmingen worden alleen voor { $address } opgeslagen. Andere instellingen gelden voor de hele website.
settings-sites-page-add-address-empty = Typ een adres op { $site }.
settings-sites-page-add-address-invalid = Voer een adres op { $site } in.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Hele website
settings-sites-page-whole-note = Deze instellingen gelden voor elk adres op { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Voor { $host }
settings-sites-page-host-note = Alles wat niet voor { $host } is ingesteld, volgt de hele website.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Standaard
settings-sites-page-protections = Bescherming
settings-sites-page-protections-description = De bescherming blokkeert trackers en advertenties, en gaat fingerprinting tegen.
settings-sites-page-media = Video en audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Standaard voor alle websites: Altijd toestaan
        [ask] Standaard voor alle websites: Eerst vragen
       *[block] Standaard voor alle websites: Altijd weigeren
    }
settings-sites-page-exceptions = Fingerprinting-uitzonderingen
settings-sites-page-exceptions-description = Scripts op deze lijst kunnen details van uw apparaat lezen.
settings-sites-page-exceptions-protection-off = Bescherming tegen fingerprinting is voor deze website uitgeschakeld, dus de website kan elke waarde lezen.
settings-sites-page-exceptions-private = Privévensters kunnen geen fingerprinting-uitzonderingen bewaren.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Toegestaan
settings-sites-page-javascript-blocked = Geblokkeerd
settings-sites-page-javascript-default-allowed = Standaard voor alle websites: toegestaan
settings-sites-page-javascript-default-blocked = Standaard voor alle websites: geblokkeerd
settings-sites-page-keep-links = Koppelingen in dit tabblad houden
settings-sites-page-keep-links-description = Koppelingen tussen pagina’s van { $site } kunnen geen nieuw tabblad of venster openen.
settings-sites-page-identify-as-chrome = Voordoen als Chrome
settings-sites-page-identify-as-chrome-description = Vertelt deze website dat u Chrome gebruikt. Sommige websites blokkeren andere browsers of werken er niet goed in. Als u dit wijzigt, worden de open tabbladen van de website vernieuwd.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Extensies

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Toestemmingen
settings-sites-page-permissions-description = Deze gelden in elke Workspace.
settings-sites-page-permissions-none = Er zijn geen toestemmingen opgeslagen voor { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } op { $scheme }-pagina’s
settings-sites-page-permission-name-address = { $label } voor { $address }
settings-sites-page-permission-name-scheme-address = { $label } op { $scheme }-pagina’s voor { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Standaard ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Toestaan
settings-sites-page-cookie-block = Blokkeren
settings-sites-page-permission-granted-by-default = { -brand-short-name } staat dit standaard toe
settings-sites-page-permission-cookie-exception = Een uitzondering op uw cookie-instelling

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Verwijderde elementen
settings-sites-page-hidden-every-port = Verwijderde elementen blijven verwijderd op elke poort van { $host }.
settings-sites-page-hidden-empty-title = Nog niets verwijderd
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Delen van deze website die u met Verwijderen van deze website verwijdert, verschijnen hier.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } volgt ook { $count } regel voor de hele website.
       *[other] { $host } volgt ook { $count } regels voor de hele website.
    }
settings-sites-page-markup = Markup-notities
settings-sites-page-markup-empty-title = Geen Markup-notities
settings-sites-page-markup-empty-body = Notities die u met Markup op de pagina’s van deze website maakt, verschijnen hier.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } notitie
       *[other] { $count } notities
    }
settings-sites-page-markup-open = Openen
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = { $page } openen
settings-sites-page-markup-clear = Markup-notities wissen
settings-sites-page-markup-clear-title = Markup-notities op { $site } wissen?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } notitie en de antwoorden op de notitie worden van elk apparaat verwijderd.
       *[other] { $count } notities en de antwoorden op de notities worden van elk apparaat verwijderd.
    }
settings-sites-page-markup-clear-confirm = Wissen
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Verwijderen
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Verwijderd
settings-sites-page-style-undo = Ongedaan maken
settings-sites-page-style-inherited-site = { $style }. Deze Colorshift is opgeslagen voor de hele website.
settings-sites-page-style-inherited-host = { $style }. Deze Colorshift is opgeslagen voor { $host }.
settings-sites-page-style-empty-title = Nog geen Colorshift
settings-sites-page-style-empty-body = De kleuren, het thema en het lettertype die u met Colorshift kiest, verschijnen hier.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Websitegegevens
settings-sites-page-data-reading = Opgeslagen gegevens worden nog gelezen. Workspaces en groottes verschijnen hier zodra dat klaar is.
settings-sites-page-data-reading-slow = Het lezen van de opgeslagen gegevens duurt even.
settings-sites-page-data-empty-title = Geen cookies of websitegegevens
settings-sites-page-data-empty-body = Wat deze website op dit apparaat opslaat, verschijnt hier.
settings-sites-page-data-shared = Gedeelde cookieopslag
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Geïsoleerd
# A Workspace with no name.
settings-sites-page-data-untitled = Naamloze Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Verwijderde Workspace
settings-sites-page-data-removed-description = De Workspace is verwijderd
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Alleen cookies
settings-sites-page-data-clear = Wissen
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Wissen: { $name }
settings-sites-page-data-not-cleared = Niet gewist. { -brand-short-name } kon niet naar de schijf schrijven.
settings-sites-page-data-clear-again = Opnieuw proberen
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Opnieuw proberen te wissen: { $name }
settings-sites-page-data-clear-everywhere = Overal wissen
settings-sites-page-clear-everywhere-title = { $site } overal wissen?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Door te wissen wordt u in elke Workspace afgemeld bij { $site }.
settings-sites-page-clear-everywhere-body = Door te wissen wordt u in elke Workspace afgemeld bij { $site } en worden de cookies en websitegegevens van de website verwijderd.
settings-sites-page-clear-everywhere-body-size = Door te wissen wordt u in elke Workspace afgemeld bij { $site } en wordt { $size } aan cookies en websitegegevens verwijderd.
settings-sites-page-clear-everywhere-body-places = Door te wissen wordt u in elke Workspace afgemeld bij { $site } en worden de cookies en websitegegevens van de website verwijderd uit { $places }.
settings-sites-page-clear-everywhere-body-size-places = Door te wissen wordt u in elke Workspace afgemeld bij { $site } en wordt { $size } aan cookies en websitegegevens verwijderd uit { $places }.
settings-sites-page-clear-everywhere-confirm = Wissen en afmelden
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = de gedeelde cookieopslag
settings-sites-page-data-place-removed = een verwijderde Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Deze website vergeten
settings-sites-page-forget-description = Wist alles wat { -brand-short-name } voor { $site } bewaart, in elke Workspace.
settings-sites-page-forget-nothing = Niets om te vergeten.
settings-sites-page-forget-button = Vergeten…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } is vergeten
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Opnieuw proberen
