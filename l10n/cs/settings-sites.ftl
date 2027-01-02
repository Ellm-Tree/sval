# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Výchozí nastavení pro každý web
settings-sites-defaults-description = Web se řídí tímto výchozím nastavením, dokud pro něj nezvolíte jiné.
settings-sites-defaults-javascript = Spouštět JavaScript na každém webu
settings-sites-defaults-javascript-description = Tlačítko JavaScript vedle adresního řádku zapíná nebo vypíná JavaScript pro jeden web.
settings-sites-defaults-media = Video a zvuk, které se spustí samy
settings-sites-defaults-permissions = Oprávnění

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } uchovává nastavení tohoto anonymního okna pro jednotlivé weby, dokud okno nezavřete.
# The accessible name of the list.
settings-sites-list-label = Vaše weby
# The heading over the list of sites.
settings-sites-heading = Vaše weby
settings-sites-search = Najít web
settings-sites-add = Přidat web
settings-sites-empty-title = Zatím žádné weby
settings-sites-empty-body = Web se v seznamu objeví, jakmile pro něj něco nastavíte nebo jakmile { -brand-short-name } na tomto zařízení uloží jeho velikost stránky, jazyk kontroly pravopisu, složku pro nahrávání, cookies nebo jiná data.
settings-sites-empty-body-private = Web se v seznamu objeví, jakmile pro něj v tomto okně něco nastavíte.
settings-sites-no-match-title = Dotazu „{ $typed }“ neodpovídá žádný web
settings-sites-no-match-body = Zkontrolujte pravopis, nebo zkuste jiné slovo.
settings-sites-no-kind-title = Žádné weby tohoto druhu
settings-sites-no-kind-body = Zvolte jiný druh webů k zobrazení.
settings-sites-show-all = Zobrazit všechny weby
settings-sites-show-more = Zobrazit další ({ $count })
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Zobrazit
settings-sites-filter-all = Všechny weby
settings-sites-filter-off = Veškerá ochrana vypnutá
settings-sites-filter-fingerprinting = Ochrana před vytvářením otisku prohlížeče vypnutá
settings-sites-filter-exceptions = Výjimky z ochrany otisku prohlížeče
settings-sites-filter-hidden = Odebrané prvky
settings-sites-filter-js-allow = JavaScript povolen
settings-sites-filter-js-block = JavaScript blokován
settings-sites-filter-permissions = S oprávněními
settings-sites-filter-extensions = S přepínači rozšíření
settings-sites-filter-media =
    { $choice ->
        [allow] Video a zvuk: Vždy povolit
        [ask] Video a zvuk: Nejdřív se zeptat
       *[block] Video a zvuk: Vždy zakázat
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Veškerá ochrana zapnutá
settings-sites-protections-full = Veškerá ochrana zapnutá, bez opravy od Mozilly
settings-sites-protections-fingerprinting = Ochrana před vytvářením otisku prohlížeče vypnutá
settings-sites-protections-off = Veškerá ochrana vypnutá

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Web nebo adresa
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Přidat web
settings-sites-add-empty = Zadejte web, nebo vložte adresu.
settings-sites-add-invalid = Zadejte web, například ebay.co.uk, nebo vložte adresu.
settings-sites-add-covers = Nastavení pro { $site } platí pro každou adresu na webu { $site }.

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

settings-sites-differs-exceptions = Výjimky z ochrany otisku prohlížeče: { $list }
settings-sites-differs-insecure = Otevírá se bez varování, i když web není zabezpečený
settings-sites-differs-media =
    { $choice ->
        [allow] Video a zvuk: vždy povolit
        [ask] Video a zvuk: nejdřív se zeptat
       *[block] Video a zvuk: vždy zakázat
    }
settings-sites-differs-js-allow = JavaScript povolen
settings-sites-differs-js-block = JavaScript blokován
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } odebraný prvek
        [few] { $count } odebrané prvky
        [many] { $count } odebraného prvku
       *[other] { $count } odebraných prvků
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name }: zapnuto
       *[off] { $name }: vypnuto
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } prvek znovu zobrazen
        [few] { $count } prvky znovu zobrazeny
        [many] { $count } prvku znovu zobrazeno
       *[other] { $count } prvků znovu zobrazeno
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Nastavení jen pro adresy na tomto webu
settings-sites-remove = Odebrat
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Odebrat nastavení pro { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Vrátí web { $site } k výchozímu nastavení. Cookies a přihlášení zůstanou.
settings-sites-remove-title-host = Odebere nastavení pro { $host }. Vše se znovu řídí webem { $site }.
settings-sites-remove-title-with-hosts = Vrátí web { $site } k výchozímu nastavení. Adresy na webu { $site } si svá nastavení ponechají. Cookies a přihlášení zůstanou.
# The status line once a site's choices are removed.
settings-sites-removed = Odebráno: { $site }.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Odebrat nastavení pro { $site }?
settings-sites-reset-body =
    { $count ->
        [one] Nastavení webu { $site } se vrátí k výchozímu a { -brand-short-name } smaže z Mých filtrů pravidlo pro odebraný prvek na webu { $site }.
        [few] Nastavení webu { $site } se vrátí k výchozímu a { -brand-short-name } smaže z Mých filtrů { $count } pravidla pro odebrané prvky na webu { $site }.
        [many] Nastavení webu { $site } se vrátí k výchozímu a { -brand-short-name } smaže z Mých filtrů { $count } pravidla pro odebrané prvky na webu { $site }.
       *[other] Nastavení webu { $site } se vrátí k výchozímu a { -brand-short-name } smaže z Mých filtrů { $count } pravidel pro odebrané prvky na webu { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Nastavení webu { $site } a výjimky z ochrany otisku prohlížeče se vrátí k výchozímu stavu a { -brand-short-name } smaže z Mých filtrů pravidlo pro odebraný prvek na webu { $site }.
        [few] Nastavení webu { $site } a výjimky z ochrany otisku prohlížeče se vrátí k výchozímu stavu a { -brand-short-name } smaže z Mých filtrů { $count } pravidla pro odebrané prvky na webu { $site }.
        [many] Nastavení webu { $site } a výjimky z ochrany otisku prohlížeče se vrátí k výchozímu stavu a { -brand-short-name } smaže z Mých filtrů { $count } pravidla pro odebrané prvky na webu { $site }.
       *[other] Nastavení webu { $site } a výjimky z ochrany otisku prohlížeče se vrátí k výchozímu stavu a { -brand-short-name } smaže z Mých filtrů { $count } pravidel pro odebrané prvky na webu { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Odebrat a smazat { $count } pravidlo
        [few] Odebrat a smazat { $count } pravidla
        [many] Odebrat a smazat { $count } pravidla
       *[other] Odebrat a smazat { $count } pravidel
    }
settings-sites-reset-keeps = Cookies, přihlášení a data stránek zůstanou. Zůstanete přihlášeni.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Zastavuje stahování
settings-sites-hidden-show = Znovu zobrazit
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Znovu zobrazit { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Otevřít v Mých filtrech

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
        [one] { $first } a { $count } další nastavení
        [few] { $first } a { $count } další nastavení
        [many] { $first } a { $count } dalšího nastavení
       *[other] { $first } a { $count } dalších nastavení
    }
settings-sites-page-stored-zoom-first = Velikost stránky { $percent } %
settings-sites-page-stored-zoom-later = velikost stránky { $percent } %
settings-sites-page-stored-spellcheck-first = Kontrola pravopisu: { $language }
settings-sites-page-stored-spellcheck-later = kontrola pravopisu: { $language }
settings-sites-page-stored-upload-first = Zapamatovaná složka pro nahrávání
settings-sites-page-stored-upload-later = zapamatovaná složka pro nahrávání
settings-sites-page-stored-data-first = Data stránek: { $size }
settings-sites-page-stored-data-later = data stránek: { $size }
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = cookies
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Weby
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Nastavení
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Další
# The accessible name of that button.
settings-sites-page-more-label = Další možnosti pro tento web
# The menu's item.
settings-sites-page-add-address-item = Přidat adresu…
settings-sites-page-private-note = Změny pro tento web platí, dokud toto anonymní okno nezavřete
settings-sites-page-nothing-saved = Pro { $site } není nic uloženo.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Platí pro
settings-sites-page-scope-whole = Celý web
# The last choice in that menu.
settings-sites-page-scope-add-address = Přidat adresu…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Adresa na webu { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Přidat adresu
settings-sites-page-add-address-covers-host = Oprávnění se ukládají jen pro { $address }. Ostatní nastavení platí pro { $host }.
settings-sites-page-add-address-covers-site = Oprávnění se ukládají jen pro { $address }. Ostatní nastavení platí pro celý web.
settings-sites-page-add-address-empty = Zadejte adresu na webu { $site }.
settings-sites-page-add-address-invalid = Zadejte adresu na webu { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Celý web
settings-sites-page-whole-note = Toto nastavení platí pro každou adresu na webu { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Pro { $host }
settings-sites-page-host-note = Co není nastaveno pro { $host }, řídí se celým webem.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Výchozí
settings-sites-page-protections = Ochrana
settings-sites-page-protections-description = Ochrana blokuje sledovací prvky a reklamy a brání vytváření otisku prohlížeče.
settings-sites-page-media = Video a zvuk
settings-sites-page-media-default =
    { $choice ->
        [allow] Výchozí pro všechny weby: Vždy povolit
        [ask] Výchozí pro všechny weby: Nejdřív se zeptat
       *[block] Výchozí pro všechny weby: Vždy zakázat
    }
settings-sites-page-exceptions = Výjimky z ochrany otisku prohlížeče
settings-sites-page-exceptions-description = Skripty na tomto seznamu mohou číst podrobnosti o vašem zařízení.
settings-sites-page-exceptions-protection-off = Ochrana před vytvářením otisku prohlížeče je pro tento web vypnutá, takže web může číst všechny hodnoty.
settings-sites-page-exceptions-private = Anonymní okna nemohou výjimky z ochrany otisku prohlížeče uchovávat.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Povoleno
settings-sites-page-javascript-blocked = Blokováno
settings-sites-page-javascript-default-allowed = Výchozí pro všechny weby: povoleno
settings-sites-page-javascript-default-blocked = Výchozí pro všechny weby: blokováno
settings-sites-page-keep-links = Ponechat odkazy v tomto panelu
settings-sites-page-keep-links-description = Odkazy mezi stránkami webu { $site } nemohou otevřít nový panel ani okno.
settings-sites-page-identify-as-chrome = Vydávat se za Chrome
settings-sites-page-identify-as-chrome-description = Řekne tomuto webu, že používáte Chrome. Některé weby jiné prohlížeče blokují nebo v nich nefungují správně. Změna znovu načte otevřené panely tohoto webu.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Rozšíření

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Oprávnění
settings-sites-page-permissions-description = Platí v každém Workspacu.
settings-sites-page-permissions-none = Pro { $site } nejsou uložena žádná oprávnění.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } na stránkách { $scheme }
settings-sites-page-permission-name-address = { $label } pro { $address }
settings-sites-page-permission-name-scheme-address = { $label } na stránkách { $scheme } pro { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Výchozí ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Povolit
settings-sites-page-cookie-block = Blokovat
settings-sites-page-permission-granted-by-default = { -brand-short-name } toto oprávnění uděluje ve výchozím nastavení
settings-sites-page-permission-cookie-exception = Výjimka z vašeho nastavení cookies

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Odebrané prvky
settings-sites-page-hidden-every-port = Odebrané prvky zůstávají odebrané na každém portu adresy { $host }.
settings-sites-page-hidden-empty-title = Zatím nic odebráno
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Tady se zobrazí části tohoto webu, které odeberete příkazem Odebrat z tohoto webu.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] Adresa { $host } se řídí také { $count } pravidlem pro celý web.
        [few] Adresa { $host } se řídí také { $count } pravidly pro celý web.
        [many] Adresa { $host } se řídí také { $count } pravidla pro celý web.
       *[other] Adresa { $host } se řídí také { $count } pravidly pro celý web.
    }
settings-sites-page-markup = Poznámky Markupu
settings-sites-page-markup-empty-title = Žádné poznámky Markupu
settings-sites-page-markup-empty-body = Tady se zobrazí poznámky, které na stránkách tohoto webu vytvoříte v Markupu.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } poznámka
        [few] { $count } poznámky
        [many] { $count } poznámky
       *[other] { $count } poznámek
    }
settings-sites-page-markup-open = Otevřít
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Otevřít { $page }
settings-sites-page-markup-clear = Vymazat poznámky Markupu
settings-sites-page-markup-clear-title = Vymazat poznámky Markupu na webu { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } poznámka a odpovědi na ni budou smazány ze všech zařízení.
        [few] { $count } poznámky a odpovědi na ně budou smazány ze všech zařízení.
        [many] { $count } poznámky a odpovědi na ně bude smazáno ze všech zařízení.
       *[other] { $count } poznámek a odpovědi na ně bude smazáno ze všech zařízení.
    }
settings-sites-page-markup-clear-confirm = Vymazat
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Odebrat
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Odebráno
settings-sites-page-style-undo = Zpět
settings-sites-page-style-inherited-site = { $style }. Tento Colorshift je uložený pro celý web.
settings-sites-page-style-inherited-host = { $style }. Tento Colorshift je uložený pro { $host }.
settings-sites-page-style-empty-title = Zatím žádný Colorshift
settings-sites-page-style-empty-body = Tady se zobrazí barvy, motiv a písmo, které zvolíte v Colorshiftu.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Data stránek
settings-sites-page-data-reading = Uložená data se ještě načítají. Workspacy a velikosti se tady zobrazí po dokončení.
settings-sites-page-data-reading-slow = Načítání uložených dat chvíli trvá.
settings-sites-page-data-empty-title = Žádné cookies ani data stránek
settings-sites-page-data-empty-body = Tady se zobrazí, co tento web ukládá na tomto zařízení.
settings-sites-page-data-shared = Sdílené úložiště cookies
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Izolovaný
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace bez názvu
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Odebraný Workspace
settings-sites-page-data-removed-description = Workspace byl smazán
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Jen cookies
settings-sites-page-data-clear = Vymazat
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Vymazat: { $name }
settings-sites-page-data-not-cleared = Nevymazáno. Nepodařilo se zapsat na disk.
settings-sites-page-data-clear-again = Zkusit znovu
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Zkusit vymazat znovu: { $name }
settings-sites-page-data-clear-everywhere = Vymazat všude
settings-sites-page-clear-everywhere-title = Vymazat { $site } všude?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Vymazáním se odhlásíte z webu { $site } v každém Workspacu.
settings-sites-page-clear-everywhere-body = Vymazáním se odhlásíte z webu { $site } v každém Workspacu a smažou se jeho cookies a data stránek.
settings-sites-page-clear-everywhere-body-size = Vymazáním se odhlásíte z webu { $site } v každém Workspacu a smaže se { $size } cookies a dat stránek.
settings-sites-page-clear-everywhere-body-places = Vymazáním se odhlásíte z webu { $site } v každém Workspacu a smažou se jeho cookies a data stránek z těchto míst: { $places }.
settings-sites-page-clear-everywhere-body-size-places = Vymazáním se odhlásíte z webu { $site } v každém Workspacu a smaže se { $size } cookies a dat stránek z těchto míst: { $places }.
settings-sites-page-clear-everywhere-confirm = Vymazat a odhlásit
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = sdílené úložiště cookies
settings-sites-page-data-place-removed = odebraný Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Zapomenout tento web
settings-sites-page-forget-description = Vymaže vše, co { -brand-short-name } uchovává pro { $site }, v každém Workspacu.
settings-sites-page-forget-nothing = Není co zapomenout.
settings-sites-page-forget-button = Zapomenout…
# Announced once the site is forgotten.
settings-sites-page-forgotten = Web { $site } zapomenut
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Zkusit znovu
