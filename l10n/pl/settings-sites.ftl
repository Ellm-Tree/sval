# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Ustawienia domyślne dla każdej witryny
settings-sites-defaults-description = Witryna stosuje te ustawienia domyślne, dopóki nie wybierzesz dla niej czegoś innego.
settings-sites-defaults-javascript = Uruchamiaj JavaScript na każdej witrynie
settings-sites-defaults-javascript-description = Przycisk JavaScript obok paska adresu włącza lub wyłącza JavaScript dla jednej witryny.
settings-sites-defaults-media = Wideo i dźwięk, które włączają się same
settings-sites-defaults-permissions = Uprawnienia

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } przechowuje ustawienia każdej witryny z tego okna prywatnego do zamknięcia okna.
# The accessible name of the list.
settings-sites-list-label = Twoje witryny
# The heading over the list of sites.
settings-sites-heading = Twoje witryny
settings-sites-search = Znajdź witrynę
settings-sites-add = Dodaj witrynę
settings-sites-empty-title = Nie ma jeszcze witryn
settings-sites-empty-body = Witryna pojawia się na liście, gdy wybierzesz dla niej jakieś ustawienie albo gdy { -brand-short-name } zachowa na tym urządzeniu jej powiększenie, język sprawdzania pisowni, folder wysyłania, ciasteczka lub inne dane.
settings-sites-empty-body-private = Witryna pojawia się na liście, gdy wybierzesz dla niej jakieś ustawienie w tym oknie.
settings-sites-no-match-title = Żadna witryna nie pasuje do „{ $typed }”
settings-sites-no-match-body = Sprawdź pisownię albo spróbuj innego słowa.
settings-sites-no-kind-title = Brak witryn tego rodzaju
settings-sites-no-kind-body = Wybierz inny rodzaj witryn do pokazania.
settings-sites-show-all = Pokaż wszystkie witryny
settings-sites-show-more = Pokaż jeszcze { $count }
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Pokaż
settings-sites-filter-all = Wszystkie witryny
settings-sites-filter-off = Cała ochrona wyłączona
settings-sites-filter-fingerprinting = Ochrona przed fingerprintingiem wyłączona
settings-sites-filter-exceptions = Wyjątki fingerprintingu
settings-sites-filter-hidden = Usunięte elementy
settings-sites-filter-js-allow = JavaScript dozwolony
settings-sites-filter-js-block = JavaScript zablokowany
settings-sites-filter-permissions = Z uprawnieniami
settings-sites-filter-extensions = Z przełącznikami rozszerzeń
settings-sites-filter-media =
    { $choice ->
        [allow] Wideo i dźwięk: Zawsze zezwalaj
        [ask] Wideo i dźwięk: Najpierw pytaj
       *[block] Wideo i dźwięk: Zawsze odmawiaj
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Cała ochrona włączona
settings-sites-protections-full = Cała ochrona włączona, bez poprawki Mozilli
settings-sites-protections-fingerprinting = Ochrona przed fingerprintingiem wyłączona
settings-sites-protections-off = Cała ochrona wyłączona

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Witryna lub adres
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Dodaj witrynę
settings-sites-add-empty = Wpisz witrynę albo wklej adres.
settings-sites-add-invalid = Wpisz witrynę, na przykład ebay.co.uk, albo wklej adres.
settings-sites-add-covers = Ustawienia witryny { $site } obejmują każdy adres na { $site }.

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

settings-sites-differs-exceptions = Wyjątki fingerprintingu: { $list }
settings-sites-differs-insecure = Otwiera się bez ostrzeżenia, gdy witryna nie jest zabezpieczona
settings-sites-differs-media =
    { $choice ->
        [allow] Wideo i dźwięk: zawsze zezwalaj
        [ask] Wideo i dźwięk: najpierw pytaj
       *[block] Wideo i dźwięk: zawsze odmawiaj
    }
settings-sites-differs-js-allow = JavaScript dozwolony
settings-sites-differs-js-block = JavaScript zablokowany
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } usunięty element
        [few] { $count } usunięte elementy
       *[many] { $count } usuniętych elementów
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name }: włączone
       *[off] { $name }: wyłączone
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } element pokazany ponownie
        [few] { $count } elementy pokazane ponownie
       *[many] { $count } elementów pokazanych ponownie
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Ustawienia tylko dla adresów na tej witrynie
settings-sites-remove = Usuń
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Usuń ustawienia witryny { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Przywraca witrynie { $site } ustawienia domyślne. Ciasteczka i logowania zostają.
settings-sites-remove-title-host = Usuwa ustawienia adresu { $host }. Wszystko znowu pochodzi z witryny { $site }.
settings-sites-remove-title-with-hosts = Przywraca witrynie { $site } ustawienia domyślne. Adresy na { $site } zachowują swoje ustawienia. Ciasteczka i logowania zostają.
# The status line once a site's choices are removed.
settings-sites-removed = Usunięto { $site }.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Usunąć ustawienia witryny { $site }?
settings-sites-reset-body =
    { $count ->
        [one] Ustawienia witryny { $site } wrócą do domyślnych, a { -brand-short-name } usunie z Moich filtrów regułę usuniętego elementu dla { $site }.
        [few] Ustawienia witryny { $site } wrócą do domyślnych, a { -brand-short-name } usunie z Moich filtrów { $count } reguły usuniętych elementów dla { $site }.
       *[many] Ustawienia witryny { $site } wrócą do domyślnych, a { -brand-short-name } usunie z Moich filtrów { $count } reguł usuniętych elementów dla { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Ustawienia i wyjątki fingerprintingu witryny { $site } wrócą do domyślnych, a { -brand-short-name } usunie z Moich filtrów regułę usuniętego elementu dla { $site }.
        [few] Ustawienia i wyjątki fingerprintingu witryny { $site } wrócą do domyślnych, a { -brand-short-name } usunie z Moich filtrów { $count } reguły usuniętych elementów dla { $site }.
       *[many] Ustawienia i wyjątki fingerprintingu witryny { $site } wrócą do domyślnych, a { -brand-short-name } usunie z Moich filtrów { $count } reguł usuniętych elementów dla { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Usuń ustawienia i { $count } regułę
        [few] Usuń ustawienia i { $count } reguły
       *[many] Usuń ustawienia i { $count } reguł
    }
settings-sites-reset-keeps = Ciasteczka, logowania i dane witryny zostają. Nie nastąpi wylogowanie.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Zatrzymuje pobieranie
settings-sites-hidden-show = Pokaż ponownie
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Pokaż ponownie: { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Otwórz w Moich filtrach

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
        [one] { $first } i jeszcze { $count } ustawienie
        [few] { $first } i jeszcze { $count } ustawienia
       *[many] { $first } i jeszcze { $count } ustawień
    }
settings-sites-page-stored-zoom-first = Powiększenie { $percent }%
settings-sites-page-stored-zoom-later = powiększenie { $percent }%
settings-sites-page-stored-spellcheck-first = Sprawdzanie pisowni: { $language }
settings-sites-page-stored-spellcheck-later = sprawdzanie pisowni: { $language }
settings-sites-page-stored-upload-first = Zapamiętany folder wysyłania
settings-sites-page-stored-upload-later = zapamiętany folder wysyłania
settings-sites-page-stored-data-first = { $size } danych witryny
settings-sites-page-stored-data-later = { $size } danych witryny
settings-sites-page-stored-cookies-first = Ciasteczka
settings-sites-page-stored-cookies-later = ciasteczka
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Witryny
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Ustawienia
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Więcej
# The accessible name of that button.
settings-sites-page-more-label = Więcej dla tej witryny
# The menu's item.
settings-sites-page-add-address-item = Dodaj adres…
settings-sites-page-private-note = Zmiany dla tej witryny obowiązują do zamknięcia tego okna prywatnego
settings-sites-page-nothing-saved = Dla witryny { $site } nic nie zachowano.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = Dotyczy
settings-sites-page-scope-whole = Cała witryna
# The last choice in that menu.
settings-sites-page-scope-add-address = Dodaj adres…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Adres na { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Dodaj adres
settings-sites-page-add-address-covers-host = Uprawnienia są zachowywane tylko dla { $address }. Pozostałe ustawienia obejmują { $host }.
settings-sites-page-add-address-covers-site = Uprawnienia są zachowywane tylko dla { $address }. Pozostałe ustawienia obejmują całą witrynę.
settings-sites-page-add-address-empty = Wpisz adres na { $site }.
settings-sites-page-add-address-invalid = Wpisz adres na { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Cała witryna
settings-sites-page-whole-note = Te ustawienia obejmują każdy adres na { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Dla { $host }
settings-sites-page-host-note = Wszystko, czego nie ustawiono dla { $host }, stosuje ustawienia całej witryny.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Domyślne
settings-sites-page-protections = Ochrona
settings-sites-page-protections-description = Ochrona blokuje elementy śledzące i reklamy oraz utrudnia fingerprinting.
settings-sites-page-media = Wideo i dźwięk
settings-sites-page-media-default =
    { $choice ->
        [allow] Domyślne dla wszystkich witryn: Zawsze zezwalaj
        [ask] Domyślne dla wszystkich witryn: Najpierw pytaj
       *[block] Domyślne dla wszystkich witryn: Zawsze odmawiaj
    }
settings-sites-page-exceptions = Wyjątki fingerprintingu
settings-sites-page-exceptions-description = Skrypty z tej listy mogą odczytywać szczegóły Twojego urządzenia.
settings-sites-page-exceptions-protection-off = Ochrona przed fingerprintingiem jest wyłączona dla tej witryny, więc witryna może odczytać każdą wartość.
settings-sites-page-exceptions-private = Okna prywatne nie mogą przechowywać wyjątków fingerprintingu.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Dozwolony
settings-sites-page-javascript-blocked = Zablokowany
settings-sites-page-javascript-default-allowed = Domyślne dla wszystkich witryn: dozwolony
settings-sites-page-javascript-default-blocked = Domyślne dla wszystkich witryn: zablokowany
settings-sites-page-keep-links = Otwieraj odnośniki w tej karcie
settings-sites-page-keep-links-description = Odnośniki między stronami witryny { $site } nie mogą otwierać nowej karty ani okna.
settings-sites-page-identify-as-chrome = Przedstawiaj się jako Chrome
settings-sites-page-identify-as-chrome-description = Informuje tę witrynę, że używasz Chrome. Niektóre witryny blokują inne przeglądarki albo nie działają w nich poprawnie. Zmiana odświeża otwarte karty witryny.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Rozszerzenia

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Uprawnienia
settings-sites-page-permissions-description = Obowiązują w każdym Workspace’ie.
settings-sites-page-permissions-none = Dla witryny { $site } nie zachowano żadnych uprawnień.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } na stronach { $scheme }
settings-sites-page-permission-name-address = { $label } dla { $address }
settings-sites-page-permission-name-scheme-address = { $label } na stronach { $scheme } dla { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Domyślne ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Zezwalaj
settings-sites-page-cookie-block = Blokuj
settings-sites-page-permission-granted-by-default = { -brand-short-name } przyznaje to domyślnie
settings-sites-page-permission-cookie-exception = Wyjątek od Twojego ustawienia ciasteczek

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Usunięte elementy
settings-sites-page-hidden-every-port = Usunięte elementy pozostają usunięte na każdym porcie { $host }.
settings-sites-page-hidden-empty-title = Nic jeszcze nie usunięto
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Tutaj pojawiają się części tej witryny usunięte poleceniem Usuń z tej witryny.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } stosuje też { $count } regułę całej witryny.
        [few] { $host } stosuje też { $count } reguły całej witryny.
       *[many] { $host } stosuje też { $count } reguł całej witryny.
    }
settings-sites-page-markup = Notatki Markup
settings-sites-page-markup-empty-title = Brak notatek Markup
settings-sites-page-markup-empty-body = Tutaj pojawiają się notatki dodane w trybie Markup na stronach tej witryny.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } notatka
        [few] { $count } notatki
       *[many] { $count } notatek
    }
settings-sites-page-markup-open = Otwórz
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Otwórz { $page }
settings-sites-page-markup-clear = Wyczyść notatki Markup
settings-sites-page-markup-clear-title = Wyczyścić notatki Markup na witrynie { $site }?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } notatka wraz z odpowiedziami zostanie usunięta z każdego urządzenia.
        [few] { $count } notatki wraz z odpowiedziami zostaną usunięte z każdego urządzenia.
       *[many] { $count } notatek wraz z odpowiedziami zostanie usuniętych z każdego urządzenia.
    }
settings-sites-page-markup-clear-confirm = Wyczyść
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Usuń
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Usunięto
settings-sites-page-style-undo = Cofnij
settings-sites-page-style-inherited-site = { $style }. Ten Colorshift jest zachowany dla całej witryny.
settings-sites-page-style-inherited-host = { $style }. Ten Colorshift jest zachowany dla { $host }.
settings-sites-page-style-empty-title = Nie ma jeszcze Colorshiftu
settings-sites-page-style-empty-body = Tutaj pojawiają się kolory, motyw i czcionka wybrane w Colorshifcie.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Dane witryny
settings-sites-page-data-reading = Trwa odczytywanie przechowywanych danych. Workspace’y i rozmiary pojawią się tutaj po zakończeniu.
settings-sites-page-data-reading-slow = Odczytywanie przechowywanych danych trochę trwa.
settings-sites-page-data-empty-title = Brak ciasteczek i danych witryny
settings-sites-page-data-empty-body = Tutaj pojawia się to, co ta witryna przechowuje na tym urządzeniu.
settings-sites-page-data-shared = Wspólny magazyn ciasteczek
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Izolowany
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace bez nazwy
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Usunięty Workspace
settings-sites-page-data-removed-description = Ten Workspace usunięto
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Tylko ciasteczka
settings-sites-page-data-clear = Wyczyść
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Wyczyść: { $name }
settings-sites-page-data-not-cleared = Nie wyczyszczono. { -brand-short-name } nie mógł zapisać na dysku.
settings-sites-page-data-clear-again = Spróbuj ponownie
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Spróbuj wyczyścić ponownie: { $name }
settings-sites-page-data-clear-everywhere = Wyczyść wszędzie
settings-sites-page-clear-everywhere-title = Wyczyścić { $site } wszędzie?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = Wyczyszczenie wyloguje Cię z witryny { $site } w każdym Workspace’ie.
settings-sites-page-clear-everywhere-body = Wyczyszczenie wyloguje Cię z witryny { $site } w każdym Workspace’ie i usunie jej ciasteczka oraz dane.
settings-sites-page-clear-everywhere-body-size = Wyczyszczenie wyloguje Cię z witryny { $site } w każdym Workspace’ie i usunie { $size } ciasteczek oraz danych witryny.
settings-sites-page-clear-everywhere-body-places = Wyczyszczenie wyloguje Cię z witryny { $site } w każdym Workspace’ie i usunie jej ciasteczka oraz dane z miejsc: { $places }.
settings-sites-page-clear-everywhere-body-size-places = Wyczyszczenie wyloguje Cię z witryny { $site } w każdym Workspace’ie i usunie { $size } ciasteczek oraz danych witryny z miejsc: { $places }.
settings-sites-page-clear-everywhere-confirm = Wyczyść i wyloguj
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = wspólny magazyn ciasteczek
settings-sites-page-data-place-removed = usunięty Workspace

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Zapomnij tę witrynę
settings-sites-page-forget-description = Czyści wszystko, co { -brand-short-name } przechowuje dla witryny { $site }, w każdym Workspace’ie.
settings-sites-page-forget-nothing = Nie ma nic do zapomnienia.
settings-sites-page-forget-button = Zapomnij…
# Announced once the site is forgotten.
settings-sites-page-forgotten = Zapomniano witrynę { $site }
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Spróbuj ponownie
