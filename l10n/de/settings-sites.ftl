# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Standardeinstellungen für jede Website
settings-sites-defaults-description = Eine Website folgt diesen Standardeinstellungen, bis Sie für die Website etwas anderes festlegen.
settings-sites-defaults-javascript = JavaScript auf jeder Website ausführen
settings-sites-defaults-javascript-description = Die JavaScript-Schaltfläche neben der Adressleiste aktiviert oder deaktiviert JavaScript für eine einzelne Website.
settings-sites-defaults-media = Video und Audio, das von selbst startet
settings-sites-defaults-permissions = Berechtigungen

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } behält die Einstellungen dieses privaten Fensters für jede Website, bis Sie das Fenster schließen.
# The accessible name of the list.
settings-sites-list-label = Ihre Websites
# The heading over the list of sites.
settings-sites-heading = Ihre Websites
settings-sites-search = Website suchen
settings-sites-add = Website hinzufügen
settings-sites-empty-title = Noch keine Websites
settings-sites-empty-body = Eine Website wird aufgeführt, sobald Sie für die Website etwas festlegen oder sobald { -brand-short-name } die Zoomstufe, die Sprache der Rechtschreibprüfung, den Upload-Ordner, Cookies oder andere Daten der Website auf diesem Gerät speichert.
settings-sites-empty-body-private = Eine Website wird aufgeführt, sobald Sie in diesem Fenster etwas für die Website festlegen.
settings-sites-no-match-title = Keine Website passt zu „{ $typed }“
settings-sites-no-match-body = Überprüfen Sie die Schreibweise oder versuchen Sie ein anderes Wort.
settings-sites-no-kind-title = Keine Websites dieser Art
settings-sites-no-kind-body = Wählen Sie eine andere Art von Websites zum Anzeigen.
settings-sites-show-all = Alle Websites anzeigen
settings-sites-show-more = { $count } weitere anzeigen
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Anzeigen
settings-sites-filter-all = Alle Websites
settings-sites-filter-off = Alle Schutzmaßnahmen deaktiviert
settings-sites-filter-fingerprinting = Fingerprinting-Schutz deaktiviert
settings-sites-filter-exceptions = Fingerprinting-Ausnahmen
settings-sites-filter-hidden = Entfernte Elemente
settings-sites-filter-js-allow = JavaScript erlaubt
settings-sites-filter-js-block = JavaScript blockiert
settings-sites-filter-permissions = Mit Berechtigungen
settings-sites-filter-extensions = Mit Schaltern für Erweiterungen
settings-sites-filter-media =
    { $choice ->
        [allow] Video und Audio: Immer erlauben
        [ask] Video und Audio: Erst fragen
       *[block] Video und Audio: Immer ablehnen
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Alle Schutzmaßnahmen aktiviert
settings-sites-protections-full = Alle Schutzmaßnahmen aktiviert, ohne die Korrektur von Mozilla
settings-sites-protections-fingerprinting = Fingerprinting-Schutz deaktiviert
settings-sites-protections-off = Alle Schutzmaßnahmen deaktiviert

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Website oder Adresse
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Website hinzufügen
settings-sites-add-empty = Geben Sie eine Website ein oder fügen Sie eine Adresse ein.
settings-sites-add-invalid = Geben Sie eine Website wie ebay.co.uk ein oder fügen Sie eine Adresse ein.
settings-sites-add-covers = Einstellungen für { $site } gelten für jede Adresse auf { $site }.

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

settings-sites-differs-exceptions = Fingerprinting-Ausnahmen: { $list }
settings-sites-differs-insecure = Wird ohne Warnung geöffnet, wenn die Website nicht sicher ist
settings-sites-differs-media =
    { $choice ->
        [allow] Video und Audio: immer erlauben
        [ask] Video und Audio: erst fragen
       *[block] Video und Audio: immer ablehnen
    }
settings-sites-differs-js-allow = JavaScript erlaubt
settings-sites-differs-js-block = JavaScript blockiert
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } entferntes Element
       *[other] { $count } entfernte Elemente
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } aktiviert
       *[off] { $name } deaktiviert
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } Element wieder angezeigt
       *[other] { $count } Elemente wieder angezeigt
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Einstellungen nur für Adressen auf dieser Website
settings-sites-remove = Entfernen
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Einstellungen für { $site } entfernen
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Setzt { $site } auf die Standardeinstellungen zurück. Cookies und Anmeldungen bleiben erhalten.
settings-sites-remove-title-host = Entfernt die Einstellungen für { $host }. Alles richtet sich wieder nach { $site }.
settings-sites-remove-title-with-hosts = Setzt { $site } auf die Standardeinstellungen zurück. Adressen auf { $site } behalten ihre Einstellungen. Cookies und Anmeldungen bleiben erhalten.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } wurde entfernt.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Einstellungen für { $site } entfernen?
settings-sites-reset-body =
    { $count ->
        [one] Die Einstellungen für { $site } werden auf die Standardeinstellungen zurückgesetzt, und { -brand-short-name } löscht die Regel für entfernte Elemente von { $site } aus „Meine Filter“.
       *[other] Die Einstellungen für { $site } werden auf die Standardeinstellungen zurückgesetzt, und { -brand-short-name } löscht die { $count } Regeln für entfernte Elemente von { $site } aus „Meine Filter“.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Die Einstellungen und Fingerprinting-Ausnahmen für { $site } werden auf die Standardeinstellungen zurückgesetzt, und { -brand-short-name } löscht die Regel für entfernte Elemente von { $site } aus „Meine Filter“.
       *[other] Die Einstellungen und Fingerprinting-Ausnahmen für { $site } werden auf die Standardeinstellungen zurückgesetzt, und { -brand-short-name } löscht die { $count } Regeln für entfernte Elemente von { $site } aus „Meine Filter“.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Entfernen und { $count } Regel löschen
       *[other] Entfernen und { $count } Regeln löschen
    }
settings-sites-reset-keeps = Cookies, Anmeldungen und Website-Daten bleiben erhalten. Sie bleiben angemeldet.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Stoppt einen Download
settings-sites-hidden-show = Wieder anzeigen
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = { $rule } wieder anzeigen
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = In „Meine Filter“ öffnen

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
        [one] { $first } und { $count } weitere Einstellung
       *[other] { $first } und { $count } weitere Einstellungen
    }
settings-sites-page-stored-zoom-first = Auf { $percent } % gezoomt
settings-sites-page-stored-zoom-later = auf { $percent } % gezoomt
settings-sites-page-stored-spellcheck-first = Rechtschreibprüfung auf { $language }
settings-sites-page-stored-spellcheck-later = Rechtschreibprüfung auf { $language }
settings-sites-page-stored-upload-first = Upload-Ordner gemerkt
settings-sites-page-stored-upload-later = Upload-Ordner gemerkt
settings-sites-page-stored-data-first = { $size } Website-Daten
settings-sites-page-stored-data-later = mit { $size } Website-Daten
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = mit Cookies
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
settings-sites-page-document-title = { $site } · Einstellungen
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Mehr
# The accessible name of that button.
settings-sites-page-more-label = Mehr für diese Website
# The menu's item.
settings-sites-page-add-address-item = Adresse hinzufügen…
settings-sites-page-private-note = Änderungen an dieser Website gelten, bis Sie dieses private Fenster schließen
settings-sites-page-nothing-saved = Für { $site } ist nichts gespeichert.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Gilt für
settings-sites-page-scope-whole = Gesamte Website
# The last choice in that menu.
settings-sites-page-scope-add-address = Adresse hinzufügen…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Adresse auf { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Adresse hinzufügen
settings-sites-page-add-address-covers-host = Berechtigungen werden nur für { $address } gespeichert. Andere Einstellungen gelten für { $host }.
settings-sites-page-add-address-covers-site = Berechtigungen werden nur für { $address } gespeichert. Andere Einstellungen gelten für die gesamte Website.
settings-sites-page-add-address-empty = Geben Sie eine Adresse auf { $site } ein.
settings-sites-page-add-address-invalid = Geben Sie eine gültige Adresse auf { $site } ein.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Gesamte Website
settings-sites-page-whole-note = Diese Einstellungen gelten für jede Adresse auf { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Für { $host }
settings-sites-page-host-note = Alles, was für { $host } nicht festgelegt ist, richtet sich nach der gesamten Website.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Standard
settings-sites-page-protections = Schutzmaßnahmen
settings-sites-page-protections-description = Schutzmaßnahmen blockieren Tracker und Werbung und erschweren Fingerprinting.
settings-sites-page-media = Video und Audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Standard für alle Websites: Immer erlauben
        [ask] Standard für alle Websites: Erst fragen
       *[block] Standard für alle Websites: Immer ablehnen
    }
settings-sites-page-exceptions = Fingerprinting-Ausnahmen
settings-sites-page-exceptions-description = Skripte auf dieser Liste können Details Ihres Geräts auslesen.
settings-sites-page-exceptions-protection-off = Der Fingerprinting-Schutz ist für diese Website deaktiviert. Die Website kann deshalb jeden Wert auslesen.
settings-sites-page-exceptions-private = Private Fenster können keine Fingerprinting-Ausnahmen speichern.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Erlaubt
settings-sites-page-javascript-blocked = Blockiert
settings-sites-page-javascript-default-allowed = Standard für alle Websites: erlaubt
settings-sites-page-javascript-default-blocked = Standard für alle Websites: blockiert
settings-sites-page-keep-links = Links in diesem Tab halten
settings-sites-page-keep-links-description = Links zwischen Seiten von { $site } können keinen neuen Tab und kein neues Fenster öffnen.
settings-sites-page-identify-as-chrome = Als Chrome ausgeben
settings-sites-page-identify-as-chrome-description = Teilt dieser Website mit, dass Sie Chrome verwenden. Manche Websites blockieren andere Browser oder funktionieren in anderen Browsern nicht richtig. Eine Änderung lädt die offenen Tabs der Website neu.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Erweiterungen

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Berechtigungen
settings-sites-page-permissions-description = Diese Berechtigungen gelten in jedem Workspace.
settings-sites-page-permissions-none = Für { $site } sind keine Berechtigungen gespeichert.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } auf { $scheme }-Seiten
settings-sites-page-permission-name-address = { $label } für { $address }
settings-sites-page-permission-name-scheme-address = { $label } auf { $scheme }-Seiten für { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Standard ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Erlauben
settings-sites-page-cookie-block = Blockieren
settings-sites-page-permission-granted-by-default = { -brand-short-name } erlaubt dies standardmäßig
settings-sites-page-permission-cookie-exception = Eine Ausnahme von Ihrer Cookie-Einstellung

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Entfernte Elemente
settings-sites-page-hidden-every-port = Entfernte Elemente bleiben auf jedem Port von { $host } entfernt.
settings-sites-page-hidden-empty-title = Noch nichts entfernt
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Teile dieser Website, die Sie mit „Von dieser Website entfernen“ entfernen, erscheinen hier.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] Für { $host } gilt auch { $count } Regel für die gesamte Website.
       *[other] Für { $host } gelten auch { $count } Regeln für die gesamte Website.
    }
settings-sites-page-markup = Markup-Notizen
settings-sites-page-markup-empty-title = Keine Markup-Notizen
settings-sites-page-markup-empty-body = Notizen, die Sie mit Markup auf den Seiten dieser Website erstellen, erscheinen hier.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } Notiz
       *[other] { $count } Notizen
    }
settings-sites-page-markup-open = Öffnen
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = { $page } öffnen
settings-sites-page-markup-clear = Markup-Notizen löschen
settings-sites-page-markup-clear-title = Markup-Notizen auf { $site } löschen?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } Notiz und die zugehörigen Antworten werden von jedem Gerät gelöscht.
       *[other] { $count } Notizen und die zugehörigen Antworten werden von jedem Gerät gelöscht.
    }
settings-sites-page-markup-clear-confirm = Löschen
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Entfernen
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Entfernt
settings-sites-page-style-undo = Rückgängig
settings-sites-page-style-inherited-site = { $style }. Dieser Colorshift ist für die gesamte Website gespeichert.
settings-sites-page-style-inherited-host = { $style }. Dieser Colorshift ist für { $host } gespeichert.
settings-sites-page-style-empty-title = Noch kein Colorshift
settings-sites-page-style-empty-body = Die Farben, das Theme und die Schriftart, die Sie mit Colorshift wählen, erscheinen hier.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Website-Daten
settings-sites-page-data-reading = Gespeicherte Daten werden noch gelesen. Workspaces und Größen erscheinen hier, sobald das Lesen abgeschlossen ist.
settings-sites-page-data-reading-slow = Das Lesen der gespeicherten Daten dauert länger.
settings-sites-page-data-empty-title = Keine Cookies oder Website-Daten
settings-sites-page-data-empty-body = Was diese Website auf diesem Gerät speichert, erscheint hier.
settings-sites-page-data-shared = Gemeinsamer Cookie-Speicher
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Isoliert
# A Workspace with no name.
settings-sites-page-data-untitled = Unbenannter Workspace
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Entfernter Workspace
settings-sites-page-data-removed-description = Der Workspace wurde gelöscht
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Nur Cookies
settings-sites-page-data-clear = Löschen
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Löschen: { $name }
settings-sites-page-data-not-cleared = Nicht gelöscht. { -brand-short-name } konnte nicht auf den Datenträger schreiben.
settings-sites-page-data-clear-again = Erneut versuchen
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Löschen erneut versuchen: { $name }
settings-sites-page-data-clear-everywhere = Überall löschen
settings-sites-page-clear-everywhere-title = { $site } überall löschen?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Durch das Löschen werden Sie in jedem Workspace von { $site } abgemeldet.
settings-sites-page-clear-everywhere-body = Durch das Löschen werden Sie in jedem Workspace von { $site } abgemeldet, und die Cookies und Website-Daten der Website werden gelöscht.
settings-sites-page-clear-everywhere-body-size = Durch das Löschen werden Sie in jedem Workspace von { $site } abgemeldet, und { $size } an Cookies und Website-Daten werden gelöscht.
settings-sites-page-clear-everywhere-body-places = Durch das Löschen werden Sie in jedem Workspace von { $site } abgemeldet, und die Cookies und Website-Daten der Website werden aus { $places } gelöscht.
settings-sites-page-clear-everywhere-body-size-places = Durch das Löschen werden Sie in jedem Workspace von { $site } abgemeldet, und { $size } an Cookies und Website-Daten werden aus { $places } gelöscht.
settings-sites-page-clear-everywhere-confirm = Löschen und abmelden
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = dem gemeinsamen Cookie-Speicher
settings-sites-page-data-place-removed = einem entfernten Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Diese Website vergessen
settings-sites-page-forget-description = Löscht alles, was { -brand-short-name } für { $site } speichert, in jedem Workspace.
settings-sites-page-forget-nothing = Nichts zu vergessen.
settings-sites-page-forget-button = Vergessen…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } vergessen
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Erneut versuchen
