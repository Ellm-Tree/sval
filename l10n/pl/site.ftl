# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Niezabezpieczone
site-protection-label-dangerous = Niebezpieczna witryna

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

site-protection-name-on = Ochrona włączona
site-protection-name-off = Ochrona wyłączona dla tej witryny
site-protection-name-trackers =
    Ochrona: zablokowano { $trackers ->
        [one] { $trackers } element śledzący
        [few] { $trackers } elementy śledzące
       *[many] { $trackers } elementów śledzących
    }
site-protection-name-ads =
    Ochrona: zablokowano { $ads ->
        [one] { $ads } reklamę
        [few] { $ads } reklamy
       *[many] { $ads } reklam
    }
site-protection-name-trackers-ads =
    Ochrona: zablokowano { $trackers ->
        [one] { $trackers } element śledzący
        [few] { $trackers } elementy śledzące
       *[many] { $trackers } elementów śledzących
    } i { $ads ->
        [one] { $ads } reklamę
        [few] { $ads } reklamy
       *[many] { $ads } reklam
    }
site-protection-name-fingerprinters =
    Ochrona: udaremniono { $fingerprinters ->
        [one] { $fingerprinters } próbę fingerprintingu
        [few] { $fingerprinters } próby fingerprintingu
       *[many] { $fingerprinters } prób fingerprintingu
    }
site-protection-name-trackers-fingerprinters =
    Ochrona: zablokowano { $trackers ->
        [one] { $trackers } element śledzący
        [few] { $trackers } elementy śledzące
       *[many] { $trackers } elementów śledzących
    }, udaremniono { $fingerprinters ->
        [one] { $fingerprinters } próbę fingerprintingu
        [few] { $fingerprinters } próby fingerprintingu
       *[many] { $fingerprinters } prób fingerprintingu
    }
site-protection-name-ads-fingerprinters =
    Ochrona: zablokowano { $ads ->
        [one] { $ads } reklamę
        [few] { $ads } reklamy
       *[many] { $ads } reklam
    }, udaremniono { $fingerprinters ->
        [one] { $fingerprinters } próbę fingerprintingu
        [few] { $fingerprinters } próby fingerprintingu
       *[many] { $fingerprinters } prób fingerprintingu
    }
site-protection-name-trackers-ads-fingerprinters =
    Ochrona: zablokowano { $trackers ->
        [one] { $trackers } element śledzący
        [few] { $trackers } elementy śledzące
       *[many] { $trackers } elementów śledzących
    } i { $ads ->
        [one] { $ads } reklamę
        [few] { $ads } reklamy
       *[many] { $ads } reklam
    }, udaremniono { $fingerprinters ->
        [one] { $fingerprinters } próbę fingerprintingu
        [few] { $fingerprinters } próby fingerprintingu
       *[many] { $fingerprinters } prób fingerprintingu
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Połączenie niezabezpieczone. { $protections }
site-protection-name-mixed = Części tej strony nie są zabezpieczone. { $protections }
site-protection-name-exception = Ufasz certyfikatowi tej witryny. { -brand-short-name } nie mógł zweryfikować certyfikatu. { $protections }
site-protection-name-dangerous = Niebezpieczna witryna. { -brand-short-name } zablokował tę witrynę.
site-protection-name-cert-error = Błąd certyfikatu. { -brand-short-name } nie wczytał strony.
site-protection-name-https-only-error = Połączenie niezabezpieczone. { -brand-short-name } nie wczytał strony.
site-protection-name-net-error = Strony nie wczytano.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Wyciek danych: { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Ochrona dotyczy tylko witryn.
site-protection-internal-extension-name = { $extension }, strona rozszerzenia. Ochrona dotyczy tylko witryn.
site-protection-internal-file-name = Plik lokalny. Ochrona dotyczy tylko witryn.
site-protection-internal-sval-name = Strona { -brand-short-name(case: "gen") }. Ochrona dotyczy tylko witryn.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = To nie jest witryna
site-protection-internal-extension-status = Strona rozszerzenia
site-protection-internal-extension-line = Z rozszerzenia
site-protection-internal-file-title = Plik lokalny
site-protection-internal-file-status = Na tym urządzeniu
site-protection-internal-file-line = Plik na tym urządzeniu
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Własna strona { -brand-short-name(case: "gen") }
site-protection-internal-sval-line = Wbudowana w { -brand-short-name(case: "acc") }
site-protection-internal-well = Blokowanie i ustawienia witryny nie dotyczą własnych stron { -brand-short-name(case: "gen") }, plików lokalnych ani rozszerzeń. Nic z tej strony nie trafia do sieci, chyba że o to poprosisz.
site-protection-internal-well-other = Ta strona nie ma adresu internetowego, więc blokowanie i ustawienia witryny jej nie dotyczą.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Ochrona
# The line under the site's name.
site-protection-status-on = Ochrona włączona
site-protection-status-off = Ochrona wyłączona dla tej witryny
site-protection-status-not-loaded = Strony nie wczytano
# The button that goes back from a list or from the connection's details.
site-protection-back = Wstecz
site-protection-footer-sync = Twoje ustawienia synchronizują się ze wszystkimi Twoimi urządzeniami.
site-protection-footer-private = Ustawienia wybrane w oknach prywatnych obowiązują do ich zamknięcia i nigdy się nie synchronizują.
# A link to Settings' list of sites.
site-protection-manage-sites = Zarządzaj witrynami

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Na tej stronie
# The heading while protections are off for the site.
site-protection-rows-allowed = Dozwolone na tej stronie
site-protection-list-trackers = Zablokowane elementy śledzące
site-protection-list-trackers-on = Elementy śledzące zablokowane na { $site }
site-protection-list-ads = Zablokowane reklamy
site-protection-list-ads-on = Reklamy zablokowane na { $site }
site-protection-list-fingerprinting = Udaremniony fingerprinting
site-protection-list-fingerprinting-on = Fingerprinting udaremniony na { $site }
site-protection-list-allowed = Wczytane elementy śledzące
site-protection-list-allowed-on = Elementy śledzące wczytane na { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas podał fałszywe odpowiedzi
site-protection-false-fonts = Czcionki podały fałszywe odpowiedzi
site-protection-false-canvas-fonts = Canvas i czcionki podały fałszywe odpowiedzi
site-protection-list-empty = Teraz nic na tej stronie.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Inne
# The button that copies a listed site's addresses.
site-protection-list-copy = Kopiuj

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Ustawienia
site-protection-switches-site = Ta witryna
site-protection-switches-note = Zmiany odświeżają kartę
site-protection-main = Ochrona
site-protection-main-site = Ochrona na tej witrynie
site-protection-main-sub = Blokuje elementy śledzące i reklamy oraz utrudnia fingerprinting.
site-protection-fp = Ochrona przed fingerprintingiem
site-protection-fp-sub = Wyłącz, aby witryna mogła odczytać prawdziwe wartości Twojego urządzenia.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Włącz, aby zachować pełną ochronę na tej witrynie.
site-protection-fp-private-fix = Okna prywatne zawsze używają na tej witrynie poprawki Mozilli, więc nie można tu włączyć pełnej ochrony.
site-protection-fp-private = W oknie prywatnym nie można wyłączyć samej ochrony przed fingerprintingiem. Zamiast tego wyłącz całą ochronę dla tej witryny.
site-protection-compat = Poprawka Mozilli osłabia ochronę na tej witrynie, więc witryna łatwiej rozpozna Twoje urządzenie.

## The connection's line in the protection panel

site-connection-line-secure = Połączenie zabezpieczone
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Twoje oprogramowanie zabezpieczające lub dział IT widzi tę witrynę
site-connection-line-blocked-parts = { -brand-short-name } zablokował niebezpieczne części tej strony
site-connection-line-associated = Otwarto z innej strony
site-connection-line-http = Połączenie niezabezpieczone
site-connection-line-mixed = Części tej strony nie są zabezpieczone
site-connection-line-exception = Wyjątek certyfikatu
site-connection-line-cert-error = Błąd certyfikatu
site-connection-line-https-only-error = Połączenie niezabezpieczone
site-connection-line-dangerous = Niebezpieczna witryna
site-connection-line-net-error = Brak połączenia
site-connection-line-local = Brak połączenia do pokazania
site-connection-note-custom-root = Programy antywirusowe i miejsca pracy często sprawdzają witryny w ten sposób.
site-connection-note-blocked-parts = Ta strona próbowała wczytać niektóre części w sposób, który pozwala innym w nie ingerować, więc { -brand-short-name } je zablokował. Jeśli coś na stronie nie działa, to prawdopodobnie dlatego.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = To połączenie nie jest prywatne
site-connection-card-http-body = Wszystko, co tu wpiszesz, na przykład hasła czy numery kart, może zostać odczytane lub zmienione przez innych w sieci.
site-connection-card-mixed-title = Części tej strony nie są prywatne
site-connection-card-mixed-body = Niektóre obrazy lub multimedia na tej stronie wczytują się bez szyfrowania, więc inni w sieci mogą je zobaczyć lub zmienić.
site-connection-card-exception-title = Wybrano zaufanie do tego certyfikatu
site-connection-card-exception-body = { -brand-short-name } nie mógł zweryfikować, kto prowadzi tę witrynę.
site-connection-card-cert-error-title = { -brand-short-name } nie wczytał tej strony
site-connection-card-cert-error-body = { -brand-short-name } nie mógł zweryfikować certyfikatu tej witryny. Ktoś może się pod nią podszywać.
site-connection-card-https-only-error-title = { -brand-short-name } nie wczytał tej strony
site-connection-card-https-only-error-body = Ta witryna nie oferuje zabezpieczonego połączenia, a tryb używania wyłącznie protokołu HTTPS jest włączony.
site-connection-card-dangerous-title = { -brand-short-name } zablokował tę witrynę
site-connection-card-dangerous-body = Według zgłoszeń ta witryna kradnie informacje lub instaluje szkodliwe oprogramowanie.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Połączenie zabezpieczone
site-connection-view-secure-sub = To jest { $site }, a to, co wysyłasz, jest szyfrowane.
site-connection-view-mixed-title = Części tej strony nie są zabezpieczone
site-connection-view-mixed-sub = Strona jest szyfrowana, ale niektóre jej obrazy lub multimedia nie są.
site-connection-view-exception-title = Ufasz temu certyfikatowi
site-connection-view-exception-sub = { -brand-short-name } nie mógł zweryfikować certyfikatu. Dla tej witryny dodano wyjątek.
site-connection-view-http-title = Połączenie niezabezpieczone
site-connection-view-http-sub = Witryna { $site } nie używa HTTPS. Wszystko, co wysyłasz, można odczytać w sieci.
site-connection-view-cert-error-title = Błąd certyfikatu
site-connection-view-cert-error-sub = { -brand-short-name } nie mógł zweryfikować certyfikatu tej witryny, więc nie wczytał strony.
site-connection-view-https-only-error-title = Połączenie niezabezpieczone
site-connection-view-https-only-error-sub = Witryna { $site } nie ma zabezpieczonej wersji, więc { -brand-short-name } jej nie otworzył.
site-connection-view-dangerous-title = Niebezpieczna witryna
site-connection-view-dangerous-sub = Tę witrynę zgłoszono jako szkodliwą, więc { -brand-short-name } jej nie wczytał.
# Opens the page's details in a window of their own.
site-connection-more = Więcej informacji
# Under "More information": the name of the window that opens.
site-connection-more-sub = Informacje o stronie

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Zweryfikowano jako
site-cert-not-verified = Nie zweryfikowano
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (zweryfikowano w UE)
site-cert-issued-by = Wystawiony przez
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (podpisany samodzielnie)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (zainstalowany na tym urządzeniu)
# The dates the certificate is good for.
site-cert-valid = Ważny
site-cert-encryption = Szyfrowanie
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Brak
site-cert-remove-exception = Usuń wyjątek certyfikatu
site-cert-remove-exception-hint = { -brand-short-name } znowu Cię ostrzeże i przestanie wczytywać tę witrynę.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Tylko HTTPS na tej witrynie
site-https-only-note = Wyłączone z powodu dodanego wyjątku. Włącz, aby najpierw próbować HTTPS. Odświeża kartę.
site-https-only-note-private = Wyłączone z powodu wyjątku dodanego dla tej witryny. W oknie prywatnym nie można usunąć wyjątku.
site-https-only-note-saved = Wyłączone dla tej witryny na każdym urządzeniu. Włącz, aby znowu widzieć ostrzeżenie. Odświeża kartę.
site-https-only-open = Otwórz witrynę
site-https-only-always-devices = Zawsze otwieraj na wszystkich Twoich urządzeniach
site-https-only-always = Zawsze otwieraj tę witrynę bez ostrzeżenia

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Z tej witryny wyciekły dane
site-breach-meta-accounts = { $month } · liczba kont: { $accounts }
site-breach-body = Jeśli masz tu konto, zmień jego hasło.
site-breach-body-exposed = Ujawnione dane: { $classes }. Jeśli masz tu konto, zmień jego hasło.
site-breach-source = Dane z { $source }
site-breach-dismiss = Zamknij

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Ustawienia witryny
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Ustawienia witryny. Ta witryna ma Colorshift.
site-controls-remove-name = Usuń z tej witryny
site-controls-remove-count =
    { $count ->
        [one] Usuń z tej witryny ({ $count } reguła usuwa tu elementy)
        [few] Usuń z tej witryny ({ $count } reguły usuwają tu elementy)
       *[many] Usuń z tej witryny ({ $count } reguł usuwa tu elementy)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Usuń z tej witryny: włączone. Kliknij, aby wyjść.
site-controls-remove-off-private = Usuń z tej witryny (wyłączone w oknach prywatnych)
site-controls-remove-off-no-site = Usuń z tej witryny (tylko na witrynach)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (odcięto { $count }, do odświeżenia strony)
site-controls-snip-on = Snip: włączony. Kliknij, aby wyjść.
site-controls-snip-off-no-site = Snip (tylko na witrynach)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (nie na tej stronie)
site-controls-markup-on = Markup: włączony. Kliknij, aby wyjść.
site-controls-colorshift-name = Colorshift dla tej witryny
site-controls-colorshift-off-private = Colorshift dla tej witryny (wyłączone w oknach prywatnych)
site-controls-colorshift-off-no-site = Colorshift dla tej witryny (tylko na witrynach)
site-controls-clean-address-name = Kopiuj czysty adres

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Wideo i dźwięk
site-controls-media-sharing-screen = Wideo i dźwięk: odtwarzane. Nie można zatrzymać wideo i dźwięku, gdy ta strona udostępnia Twój ekran.
site-controls-media-using-device = Wideo i dźwięk: odtwarzane. Nie można zatrzymać wideo i dźwięku, gdy ta strona używa Twojej kamery lub mikrofonu.
site-controls-media-allowed-visit = Wideo i dźwięk: dozwolone na tę wizytę. Kliknij, aby zatrzymać.
site-controls-media-allowed-always = Wideo i dźwięk: zawsze dozwolone na tej witrynie. Kliknij, aby zatrzymać.
site-controls-media-allowed = Wideo i dźwięk: dozwolone. Kliknij, aby zatrzymać.
site-controls-media-asked =
    { $what ->
        [video] Wideo i dźwięk: ta strona próbowała odtworzyć wideo. Kliknij, aby zezwolić na tę wizytę.
        [audio] Wideo i dźwięk: ta strona próbowała odtworzyć dźwięk. Kliknij, aby zezwolić na tę wizytę.
       *[media] Wideo i dźwięk: ta strona próbowała odtworzyć multimedia. Kliknij, aby zezwolić na tę wizytę.
    }
site-controls-media-stopped-visit = Wideo i dźwięk: zatrzymane na tę wizytę. Kliknij, aby zezwolić na tę wizytę.
site-controls-media-blocked-always = Wideo i dźwięk: nigdy niedozwolone na tej witrynie. Kliknij, aby zezwolić na tę wizytę.
site-controls-media-blocked = Wideo i dźwięk: zablokowane. Kliknij, aby zezwolić na tę wizytę.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } chce odtworzyć wideo.
        [audio] { $host } chce odtworzyć dźwięk.
       *[media] { $host } chce odtworzyć multimedia.
    }
site-media-ask-allow-visit = Zezwól na tę wizytę
site-media-ask-allow-visit-accesskey = Z
site-media-ask-block-visit = Nie zezwalaj na tę wizytę
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Zawsze zezwalaj
site-media-ask-allow-always-accesskey = w

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Ekran
site-kind-geo = Położenie
site-kind-xr = Gogle VR
site-kind-serial = Urządzenie szeregowe
site-kind-desktop-notification = Powiadomienia
site-kind-persistent-storage = Przechowywanie danych
site-kind-storage-access = Ciasteczka
# Stands for a kind that has no name of its own.
site-kind-other = Uprawnienie

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: w użyciu. Kliknij, aby wyłączyć.
site-controls-live-camera-muted = Kamera: wyłączona. Kliknij, aby włączyć.
site-controls-live-microphone = Mikrofon: w użyciu. Kliknij, aby wyciszyć.
site-controls-live-microphone-muted = Mikrofon: wyciszony. Kliknij, aby włączyć.
site-controls-live-screen = Udostępniasz ekran. Kliknij, aby zatrzymać lub zmienić.
site-controls-live-xr = Gogle VR: w użyciu. Kliknij, aby otworzyć ustawienia witryny.
site-controls-live-serial = Urządzenie szeregowe: w użyciu. Kliknij, aby otworzyć ustawienia witryny.
site-controls-location-asking = Położenie: ta witryna pyta. Pytanie jest otwarte.
site-controls-location-waiting = Położenie: ta witryna pyta. Kliknij, aby odpowiedzieć.
site-controls-location-live = Położenie: w użyciu. Kliknij, aby zablokować położenie na tej witrynie i odświeżyć stronę.
site-controls-location-blocked = Położenie: zablokowane. Ta strona próbowała użyć Twojego położenia. Kliknij, aby zezwolić na położenie na tej witrynie i odświeżyć stronę.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: ta witryna pyta. Pytanie jest otwarte.
site-controls-ask-waiting = { $name }: ta witryna pyta. Kliknij, aby odpowiedzieć.
site-controls-ask-blocked = { $name }: zablokowane na tej witrynie. Ta strona próbowała tego użyć. Kliknij, aby otworzyć ustawienia witryny.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Ustawienia witryny
# Under the site's name at the top of the menu.
site-menu-status = Ustawienia witryny
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Odświeża kartę
# A button on a row that puts the row's button beside the address.
site-menu-pin = Przypnij do paska adresu
site-menu-unpin = Odepnij od paska adresu
# Under a setting that a private window shows and can't change.
site-menu-private-setting = W oknie prywatnym nie można zmienić tego ustawienia.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Teraz w użyciu
site-menu-sharing-screen = Udostępnianie ekranu
site-menu-sharing-window = Udostępnianie okna
site-menu-sharing-tab = Udostępnianie karty
site-menu-stop = Zatrzymaj
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Zatrzymaj udostępnianie
site-menu-mute = Wycisz
site-menu-unmute = Włącz
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Wyłącz kamerę
site-menu-unmute-camera = Włącz kamerę
site-menu-mute-microphone = Wycisz mikrofon
site-menu-unmute-microphone = Włącz mikrofon

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Zmień kolory, motyw i czcionkę tej witryny
site-menu-colorshift-off-private = Wyłączone w oknach prywatnych, ponieważ Colorshift zachowuje Twoje zmiany.
site-menu-address-heading = Adres
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Bez parametrów śledzących
site-menu-clean-address-untracked = Brak parametrów śledzących znanych { -brand-short-name(case: "dat") }
site-menu-markup-heading = Markup
site-menu-markup-create = Utwórz Markup
site-menu-markup-exit = Zakończ Markup
site-menu-markup-sub = Wyróżnienia, zadania i komentarze na tej stronie
site-menu-markup-off = Na tej stronie nie można użyć trybu Markup

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elementy
site-menu-remove-label = Usuń z tej witryny…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Usuń element…
site-menu-remove-sub = Przy każdej wizycie
site-menu-remove-off-private = Wyłączone w oknach prywatnych, ponieważ usunięcie elementu zachowuje regułę.
site-menu-snip-label = Snip…
site-menu-snip-sub = Do odświeżenia strony

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Reguły usuwania dla tej witryny
site-rules-label-scope = Reguły usuwania dla { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Zobacz wszystkie ({ $count }) w Ustawieniach
site-rules-manage = Zarządzaj w Ustawieniach
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Obecnie nie usuwa niczego na tej stronie
        [one] Usuwa { $count } element na tej stronie
        [few] Usuwa { $count } elementy na tej stronie
       *[many] Usuwa { $count } elementów na tej stronie
    }
site-rule-stops-download = Zatrzymuje pobieranie na tej witrynie
site-rule-turned-off-on = Wyłączona na { $host }
site-rule-set-for-site = Ustawiona dla całej witryny
site-rule-set-for-scope = Ustawiona dla { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Usuń tę regułę
site-rule-delete-named = Usuń tę regułę: { $rule }
site-rule-delete-or-turn-on = Usuń tę regułę albo włącz ją z powrotem
site-rule-delete-or-turn-on-named = Usuń tę regułę albo włącz ją z powrotem: { $rule }
site-rule-delete-or-turn-off = Usuń albo wyłącz tę regułę
site-rule-delete-or-turn-off-named = Usuń albo wyłącz tę regułę: { $rule }
site-rule-delete-for-site = Usuń regułę dla całej witryny
site-rule-delete-for-scope = Usuń regułę dla { $scope }
site-rule-turn-on-for = Włącz regułę z powrotem dla { $host }
site-rule-turn-off-on = Wyłącz regułę na { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Wideo i dźwięk
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Wideo i dźwięk na tej witrynie
site-menu-media-label-scope = Wideo i dźwięk na { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript na tej witrynie
site-menu-javascript-label-scope = JavaScript na { $scope }
site-menu-javascript-on = JavaScript jest włączony
site-menu-javascript-off = JavaScript jest wyłączony
site-menu-javascript-note = Wyłączenie JavaScriptu psuje działanie niektórych witryn.
site-menu-javascript-private = W oknie prywatnym nie można zmienić tego ustawienia.
site-menu-links-heading = Odnośniki
site-menu-keep-links = Otwieraj odnośniki w tej karcie
site-menu-keep-links-note = Odnośniki między stronami { $scope } nie mogą otwierać nowej karty ani okna.
site-menu-compatibility-heading = Zgodność
site-menu-identify-as-chrome = Przedstawiaj się jako Chrome
site-menu-identify-as-chrome-note = Informuje tę witrynę, że używasz Chrome. Niektóre witryny blokują inne przeglądarki albo nie działają w nich poprawnie.
# The section's heading and the slider's name.
site-menu-zoom = Powiększenie
site-menu-zoom-reset = Przywróć
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Uprawnienia
site-menu-permissions-scope = Te uprawnienia dotyczą tylko { $host }.
site-menu-storage-grants-heading = Osadzone witryny, które mogą utrzymywać Twoje logowanie na tej witrynie
# The permission to open one kind of link in another app.
site-permission-open-links = Otwieranie odnośników typu { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Wyczyść: { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = W użyciu
site-permission-allowed-visit = Dozwolone na tę wizytę
# Under the pop-ups permission.
site-permission-popups-blocked = Zablokowano na tej stronie: { $count }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Wyczyść ciasteczka i dane witryny
site-menu-clear-data-title = Wyczyścić ciasteczka i dane witryny { $site }?
site-menu-clear-data-body = Nastąpi wylogowanie z tej witryny, a karta zostanie odświeżona.
site-menu-clear-data-cancel = Anuluj
site-menu-clear-data-go = Wyczyść i odśwież

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Tylko ten adres
site-scope-wide-sub = Cała witryna

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Wszystko, czego nie ustawiono dla { $name }, stosuje ustawienia całej witryny.
site-scope-follows-host = Wszystko, czego nie ustawiono dla portu { $port }, stosuje ustawienia { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Ustawienia dla { $name } obejmują każdy adres pod { $name }. Wszystko, czego nie ustawiono dla { $name }, stosuje ustawienia całej witryny.
site-scope-covers-port = Ustawienia dla { $name } obejmują tylko port { $port }. Wszystko, czego nie ustawiono dla portu { $port }, stosuje ustawienia { $host }.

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
        [one] Adres { $host } ma własne ustawienie: { $list }.
        [few] Adres { $host } ma własne ustawienia: { $list }.
       *[many] Adres { $host } ma własne ustawienia: { $list }.
    }
site-scope-kind-style = styl
site-scope-kind-fingerprinting = fingerprinting
site-scope-kind-protections = ochrona
site-scope-kind-javascript = JavaScript
site-scope-kind-links = odnośniki
site-scope-kind-identify-as-chrome = Przedstawiaj się jako Chrome
site-scope-kind-media = wideo i dźwięk

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Zezwalaj
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Zezwalaj na czas sesji
site-permission-block = Blokuj
site-permission-ask = Pytaj
# The permission that lets a site offer to install an extension.
site-permission-install = Instalowanie rozszerzeń

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Może instalować rozszerzenia
site-permission-install-blocked = Nie może instalować rozszerzeń
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: zezwolono
        [session] { $label }: zezwolono na czas sesji
        [ask] { $label }: zawsze pytaj
       *[blocked] { $label }: zablokowano
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } na { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (domyślnie)

## Whether a site may play video and audio by itself

site-media-allow = Zawsze zezwalaj
site-media-ask = Najpierw pytaj
site-media-block = Zawsze odmawiaj

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift dla tej witryny…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Pozwala zmienić wygląd witryny. Zmiany synchronizują się ze wszystkimi Twoimi urządzeniami.
site-style-close = Zamknij
site-style-reset = Przywróć
site-style-cancel = Anuluj
site-style-save = Zachowaj
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Ta witryna ma Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Kolor
site-style-wheel-line = Przeciągnij dużą kropkę, aby zabarwić stronę. Im dalej kropka od środka, tym mocniejsze zabarwienie.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Jasne kolory
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Ciemne kolory
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Czerwony, siła { $strength } procent
        [orange] Pomarańczowy, siła { $strength } procent
        [yellow] Żółty, siła { $strength } procent
        [green] Zielony, siła { $strength } procent
        [teal] Morski, siła { $strength } procent
        [blue] Niebieski, siła { $strength } procent
        [purple] Fioletowy, siła { $strength } procent
       *[pink] Różowy, siła { $strength } procent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Czerwony
        [orange] Pomarańczowy
        [yellow] Żółty
        [green] Zielony
        [teal] Morski
        [blue] Niebieski
        [purple] Fioletowy
       *[pink] Różowy
    }
site-style-tint-none = Bez zabarwienia
site-style-contrast = Kontrast
site-style-brightness = Jasność
site-style-saturation = Nasycenie
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Bez zmian
site-style-adjustment-more = o { $percent } procent więcej
site-style-adjustment-less = o { $percent } procent mniej

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Motyw
site-style-theme-auto = Automatyczny
site-style-theme-light = Jasny
site-style-theme-dark = Ciemny
site-style-font = Czcionka
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Czcionka: { $font }
# The page's own font.
site-style-font-original = Oryginalna
site-style-font-system = Systemowa
site-style-font-serif = Szeryfowa
site-style-font-mono = O stałej szerokości
# A font that is easy to read.
site-style-font-readable = Czytelna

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
        [red] Czerwone zabarwienie
        [orange] Pomarańczowe zabarwienie
        [yellow] Żółte zabarwienie
        [green] Zielone zabarwienie
        [teal] Morskie zabarwienie
        [blue] Niebieskie zabarwienie
        [purple] Fioletowe zabarwienie
       *[pink] Różowe zabarwienie
    }
site-style-summary-contrast-first = Kontrast { $value }
site-style-summary-contrast = kontrast { $value }
site-style-summary-brightness-first = Jasność { $value }
site-style-summary-brightness = jasność { $value }
site-style-summary-saturation-first = Nasycenie { $value }
site-style-summary-saturation = nasycenie { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Jasny motyw
       *[dark] Ciemny motyw
    }
site-style-summary-theme =
    { $theme ->
        [light] jasny motyw
       *[dark] ciemny motyw
    }
site-style-summary-font-first =
    { $font ->
        [system] Czcionka systemowa
        [serif] Czcionka szeryfowa
        [mono] Czcionka o stałej szerokości
       *[readable] Czytelna czcionka
    }
site-style-summary-font =
    { $font ->
        [system] czcionka systemowa
        [serif] czcionka szeryfowa
        [mono] czcionka o stałej szerokości
       *[readable] czytelna czcionka
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Kliknij to, co chcesz usunąć
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Wybierz
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Usuń: { $element }
site-picker-snip-title = Kliknij to, co chcesz odciąć
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Odetnij
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Odetnij: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Obraz
site-picker-element-link = Odnośnik
site-picker-element-frame = Ramka
site-picker-element-video = Wideo
site-picker-element-audio = Dźwięk
site-picker-element-sidebar = Panel boczny
site-picker-element-navigation = Nawigacja
site-picker-element-header = Nagłówek
site-picker-element-footer = Stopka
site-picker-element-section = Sekcja
site-picker-element-button = Przycisk
site-picker-element-dialog = Okno dialogowe
# Any other element.
site-picker-element-box = Blok

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Usuń z tej witryny
# The card's title, and the button that saves the rule.
site-picker-remove-from = Usuń z { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Usuń z
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Ile usunąć
site-picker-count =
    { $count ->
        [one] Usuwa { $count } element na tej stronie
        [few] Usuwa { $count } elementy na tej stronie
       *[many] Usuwa { $count } elementów na tej stronie
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Zatrzymaj też pobieranie
site-picker-download-sub-image = Obraz w ogóle nie będzie się wczytywać na tej witrynie.
site-picker-download-sub-frame = Ramka w ogóle nie będzie się wczytywać na tej witrynie.
site-picker-download-sub-video = Wideo w ogóle nie będzie się wczytywać na tej witrynie.
site-picker-download-sub-audio = Dźwięk w ogóle nie będzie się wczytywać na tej witrynie.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Zachowano w Moich filtrach. Synchronizuje się z Twoimi urządzeniami.
site-picker-cancel = Anuluj
site-picker-remove = Usuń

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Usunięto z { $site }
site-picker-snipped = Odcięto. Odświeżenie strony przywróci element.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Polecenie Usuń z tej witryny jest tutaj wyłączone.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Zapomnieć witrynę { $site }?
# The list of parts follows.
site-forget-body = W każdym Workspace’ie zostaną wyczyszczone:
# The button that forgets the site.
site-forget-ok = Zapomnij { $site }
site-forget-cancel = Anuluj
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Na każdym urządzeniu
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Na tym urządzeniu
site-forget-foot = { -brand-short-name } usunie synchronizowane części także z Twoich innych urządzeń. Zapomnienia witryny { $site } nie można cofnąć.
site-forget-foot-unsynced = { -brand-short-name } usunie synchronizowane części także z Twoich innych urządzeń. Zapomnienia witryny { $site } nie można cofnąć. Część historii witryny { $site } może zostać na Twoich innych urządzeniach.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Ustawienia tej witryny
site-forget-part-exceptions = Wyjątki fingerprintingu
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Reguły usuniętych elementów
site-forget-part-favorites = Ulubione i Piny
site-forget-part-archive = Zarchiwizowane karty
site-forget-part-history = Historia
site-forget-part-downloads = Pobrane pliki
site-forget-part-data = Ciasteczka i dane witryny
site-forget-part-caches = Pamięć podręczna
site-forget-part-permissions = Uprawnienia
site-forget-part-cert-exceptions = Wyjątki certyfikatów
# The settings saved for single addresses of the site.
site-forget-part-hosts = Ustawienia adresów na { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } wizyta
        [few] { $count } wizyty
       *[many] { $count } wizyt
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } adres
        [few] { $count } adresy
       *[many] { $count } adresów
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Tylko ciasteczka
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Liczenie…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Jedna część witryny { $site } nie została zapomniana
        [2] Dwie części witryny { $site } nie zostały zapomniane
        [3] Trzy części witryny { $site } nie zostały zapomniane
        [4] Cztery części witryny { $site } nie zostały zapomniane
        [5] Pięć części witryny { $site } nie zostało zapomnianych
        [6] Sześć części witryny { $site } nie zostało zapomnianych
        [7] Siedem części witryny { $site } nie zostało zapomnianych
        [8] Osiem części witryny { $site } nie zostało zapomnianych
        [9] Dziewięć części witryny { $site } nie zostało zapomnianych
        [10] Dziesięć części witryny { $site } nie zostało zapomnianych
        [few] { $count } części witryny { $site } nie zostały zapomniane
       *[many] { $count } części witryny { $site } nie zostało zapomnianych
    }
site-forget-failed-reason = { -brand-short-name } nie mógł zapisać na dysku.
site-forget-try-again = Spróbuj ponownie

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafika
site-fp-canvas-noise-label = Szum w canvas
site-fp-canvas-noise-note = Dodaje słaby szum do obrazów, które witryny odczytują z canvas. Edytory obrazów mogą pokazywać drobne przesunięcia kolorów.
site-fp-webgl-bucket-label = Grupowanie producentów WebGL
site-fp-webgl-bucket-note = Zgłasza Twoją kartę graficzną jako popularną rodzinę. Niektóre gry mogą wybrać niższą jakość.
site-fp-webgpu-flag-label = Ukryty znacznik trybu zastępczego WebGPU
site-fp-webgpu-flag-note = Ukrywa, czy WebGPU działa programowo. Witryny mogą próbować grafiki, której Twoje urządzenie nie obsłuży szybko.
site-fp-webgpu-timestamps-label = Ukryte zapytania WebGPU o znaczniki czasu
site-fp-webgpu-timestamps-note = Ukrywa dokładne pomiary czasu GPU. Narzędzia do profilowania GPU tracą dokładne czasy.
site-fp-canvas-3p-label = Zablokowane odczyty canvas przez zewnętrzne witryny
site-fp-canvas-3p-note = Osadzone ramki nie mogą odczytywać obrazów z canvas. Osadzone mapy, zabezpieczenia CAPTCHA lub edytory mogą nie działać.
site-fp-webgl-fixed-label = Stałe ciągi WebGL
site-fp-webgl-fixed-note = Każdy { -brand-short-name } zgłasza te same ciągi opisujące grafikę. Witryny 3D mogą wybrać złe shadery albo odmówić działania.
site-fp-gl-limits-label = Ograniczone limity WebGL i WebGPU
site-fp-gl-limits-note = Zgłasza popularne limity grafiki. Wymagające witryny 3D mogą obniżyć szczegółowość albo nie działać.
site-fp-gl-noise-label = Szum przy odczycie z WebGL
site-fp-gl-noise-note = Dodaje szum do pikseli odczytywanych z WebGL. Zrzuty ekranu z narzędzi 3D mogą wyglądać ziarniście.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Czcionki i tekst
site-fp-lang-fonts-label = Tylko czcionki pakietów językowych
site-fp-lang-fonts-note = Witryny widzą tylko czcionki dostarczane z językami Twojego systemu. Czcionek zainstalowanych przez Ciebie nie widać.
site-fp-math-label = Standardowe wyniki funkcji Math
site-fp-math-note = Funkcje matematyczne dają te same wyniki na każdym urządzeniu. Narzędzia naukowe mogą się różnić ostatnią cyfrą.
site-fp-emoji-label = Dołączona czcionka emoji
site-fp-emoji-note = Emoji używają własnej czcionki { -brand-short-name(case: "gen") }, tej samej na każdym urządzeniu. Emoji wyglądają inaczej niż w Twoim systemie, a najnowsze mogą wyświetlać się w stylu systemu.
site-fp-generics-label = Ograniczone ogólne rodziny czcionek
site-fp-generics-note = Serif, sans-serif i monospace są przypisane do stałych czcionek. Strony mogą wyglądać skromniej, niż zamierzono.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Wygląd
site-fp-accent-label = Ukryty kolor akcentu systemu
site-fp-accent-note = Witryny dostają standardowy kolor akcentu. Elementy formularzy nie będą pasować do koloru Twojego systemu.
site-fp-a11y-hidden-label = Ukryte zmniejszenie przezroczystości i odwrócenie kolorów
site-fp-a11y-hidden-note = Witryny nie wiedzą, że te ustawienia systemu są włączone, więc się do nich nie dostosują.
site-fp-srgb-label = sRGB i standardowy zakres
site-fp-srgb-note = Zgłasza standardowy ekran. Obrazy HDR i z szeroką gamą barw wyświetlają się w standardowych kolorach.
site-fp-sys-colours-label = Zastępcze kolory systemowe
site-fp-sys-colours-note = Witryny dostają standardowe kolory systemowe. Niektóre elementy mogą nie pasować do motywu.
site-fp-motion-label = Ukryte ograniczenie ruchu i zwiększony kontrast
site-fp-motion-note = Witryny nie widzą, że włączono ograniczenie ruchu lub większy kontrast. Jeśli polegasz na ograniczeniu ruchu lub większym kontraście, zostaw to wyłączone, bo witryny nie uwzględnią żadnego z tych ustawień.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Ekran i okno
site-fp-size-label = Grupowanie rozmiaru ekranu
site-fp-size-note = Zgłasza Twój ekran jako popularny rozmiar równy prawdziwemu lub większy. Wyskakujące okna mogą otwierać się nieco nie na miejscu.
site-fp-avail-label = Dostępny obszar ekranu
site-fp-avail-note = Zgłasza dostępny obszar ekranu jako cały ekran. Wyskakujące okna mogą otwierać się nieco nie na miejscu.
site-fp-outer-label = Zewnętrzny rozmiar okna
site-fp-outer-note = Zgłasza okno jako stronę plus standardowy pasek narzędzi. Wyskakujące okna dopasowane do okna mogą być nieco przesunięte.
site-fp-pos-label = Pozycja okna 0,0
site-fp-pos-note = Witryny widzą okno w lewym górnym rogu. Wyskakujące okna umieszczane obok okna mogą trafić gdzie indziej.
site-fp-depth-label = Głębia kolorów
site-fp-depth-note = Zgłasza głębię kolorów, którą zgłasza większość ekranów w Twoim systemie. Nie są znane żadne problemy.
site-fp-size-tight-label = Ciaśniejsze grupy rozmiarów ekranu
site-fp-size-tight-note = Zgłasza Twój ekran jako jeden z kilku bardzo popularnych rozmiarów równych prawdziwemu lub większych. Wyskakujące okna mogą otwierać się jeszcze bardziej nie na miejscu.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Dodaje marginesy, żeby strona miała popularny rozmiar. Wokół stron będzie widać pasy.
site-fp-dpr-label = Stały współczynnik pikseli urządzenia
site-fp-dpr-note = Zgłasza skalę ekranu 2 przy zwykłym powiększeniu. Tekst i obrazy mogą wyglądać nieco nieostro.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Dźwięk, wideo i multimedia
site-fp-audio-noise-label = Szum w dźwięku
site-fp-audio-noise-note = Dodaje niesłyszalną zmianę do dźwięku, który witryny analizują lub renderują w tle. Narzędzia audio mogą mierzyć poziomy odrobinę za nisko.
site-fp-voices-label = Tylko domyślne głosy systemu
site-fp-voices-note = Czytanie na głos używa własnych głosów systemu dla Twojego języka. Głosy dodane przez Ciebie lub dla innych języków nie są oferowane.
site-fp-vstats-label = Statystyki klatek wideo
site-fp-vstats-note = Ukrywa liczbę pominiętych klatek. Serwisy streamingowe mogą gorzej dobierać jakość.
site-fp-merr-label = Tekst błędów multimediów
site-fp-merr-note = Błędy multimediów dają ogólne komunikaty. Odtwarzacze mogą pokazywać mniej pomocne błędy.
site-fp-captions-label = Wczytywanie napisów
site-fp-captions-note = Pliki napisów wczytują się jak pozostała treść strony. W niektórych odtwarzaczach napisy mogą się nie pojawić.
site-fp-devices-label = Stała lista urządzeń przed udzieleniem uprawnienia
site-fp-devices-note = Witryny widzą jedną kamerę i jeden mikrofon, dopóki nie zezwolisz na dany rodzaj urządzenia. Listy wyboru urządzeń pokazują pełną listę danego rodzaju dopiero po zezwoleniu.
site-fp-hwdec-label = Ujednolicone dekodowanie sprzętowe i DRM
site-fp-hwdec-note = Zgłasza standardowe dekodowanie wideo i ukrywa sprzętowy DRM. Serwisy streamingowe mogą wybrać niższą jakość lub rozdzielczość.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Język i region
site-fp-all-languages-label = Podawaj witrynom wszystkie swoje języki
site-fp-all-languages-note = Pozwala witrynom oferować Twoje pozostałe języki i ułatwia śledzenie Cię. Gdy wyłączone, witryny widzą tylko Twój pierwszy język.
site-fp-tz-label = Podmieniona strefa czasowa
site-fp-tz-note = Zgłasza Twoją strefę czasową jako UTC. Kalendarze i witryny rezerwacyjne mogą pokazywać złe godziny.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Sprzęt i urządzenia
site-fp-real-cores-label = Zgłaszaj prawdziwą liczbę rdzeni procesora
site-fp-real-cores-note = Ciężkie aplikacje internetowe mogą działać szybciej, a Ciebie łatwiej śledzić. Gdy wyłączone, każda witryna widzi inną liczbę, od połowy do wszystkich Twoich rdzeni.
site-fp-touch-label = Uproszczone punkty dotyku
site-fp-touch-note = Zgłasza obsługę dotyku jako tak lub nie. Nie są znane żadne problemy.
site-fp-radius-label = Wyzerowany promień i siła dotyku
site-fp-radius-note = Ukrywa rozmiar palca i nacisk. Aplikacje do rysowania tracą nacisk dotyku.
site-fp-pdf-label = Znacznik przeglądarki PDF
site-fp-pdf-note = Witryny zawsze widzą wbudowaną przeglądarkę PDF. Nie są znane żadne problemy.
site-fp-gp-id-label = Ogólne identyfikatory kontrolerów gier
site-fp-gp-id-note = Standardowe kontrolery zgłaszają ogólną nazwę. Gra może nie pokazać nazwy Twojego kontrolera.
site-fp-perm-states-label = Stany uprawnień
site-fp-perm-states-note = Uprawnienia zablokowane dla każdej witryny są odczytywane jako takie, o które jeszcze nie pytano. Witryna może poprosić o uprawnienie, które blokujesz wszędzie.
site-fp-gp-block-label = Zablokowane kontrolery gier
site-fp-gp-block-note = Witryny nie mogą używać kontrolerów gier. Gry w przeglądarce nie zobaczą Twojego kontrolera.
site-fp-pen-label = Ujednolicony nacisk i nachylenie pióra
site-fp-pen-note = Pióra zgłaszają stały nacisk i nachylenie. Aplikacje do rysowania tracą nacisk pióra.
site-fp-kb-label = Podmieniony układ klawiatury
site-fp-kb-note = Zgłasza standardowy układ klawiatury. Gry i skróty mogą pokazywać niewłaściwe klawisze.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Pomiar czasu
site-fp-timers-label = Mniej dokładne czasomierze
site-fp-timers-note = Zaokrągla czasomierze mniej dokładnie. Animacje, gry i testy wydajności mogą się zacinać.
site-fp-fps-label = Limit 60 Hz
site-fp-fps-note = Ogranicza animacje do 60 klatek na sekundę. Ekrany o wysokiej częstotliwości odświeżania wyglądają mniej płynnie.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Sieć
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (połączenia w przeglądarce)
site-fp-webrtc-on-label = Zezwalaj na połączenia
site-fp-webrtc-on-note = Rozmowy głosowe i wideo działają. Witryny nie widzą Twojego adresu w sieci lokalnej.
site-fp-webrtc-proxy-label = Tylko przez Twoje proxy
site-fp-webrtc-proxy-note = Rozmowy łączą się tylko przez Twoje proxy i tylko wtedy, gdy usługa oferuje przekaźnik dostępny przez to proxy. Bez proxy rozmowy się nie połączą.
site-fp-webrtc-off-label = Blokuj
site-fp-webrtc-off-note = Witryny nie mogą używać WebRTC. Rozmowy głosowe i wideo w przeglądarce nie będą działać.
site-fp-rtc-proxy-label = WebRTC nigdy nie omija proxy
site-fp-rtc-proxy-note = Rozmowy też przechodzą przez Twoje proxy. Za proxy rozmowy mogą łączyć się wolniej.
site-fp-partition-label = Rozdzielone połączenia przez proxy
site-fp-partition-note = Każda witryna dostaje własne połączenia przez proxy. Strony mogą wczytywać się nieco wolniej.
site-fp-prefetch-label = Wczytywanie z wyprzedzeniem wyłączone
site-fp-prefetch-note = { -brand-short-name } nie wczytuje odnośników, zanim je klikniesz. Strony mogą otwierać się chwilę później.
site-fp-encrypted-dns-label = Szyfrowany DNS
site-fp-encrypted-dns-note = { -brand-short-name } wyszukuje adresy witryn przez szyfrowany serwer DNS. Filtry w routerze przestają działać, podobnie jak nazwa w Twojej sieci domowej lub firmowej, dopóki nie dodasz tej nazwy w Bezpieczny DNS › Nazwy wewnętrzne.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Sygnały prywatności
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Informuje witryny, żeby nie sprzedawały ani nie udostępniały Twoich danych. W niektórych miejscach prawo wymaga od witryn uwzględnienia tej prośby.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Prosi witryny, żeby Cię nie śledziły. Nic nie zobowiązuje witryn do uwzględnienia tej prośby i mało która to robi.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Zgodność
site-fp-moz-compat-label = Poprawki zgodności Mozilli
site-fp-moz-compat-note = Osłabia ochronę na witrynach Google i Bing, zgodnie z listą publikowaną przez Mozillę. Może to poprawić działanie tych witryn, ale łatwiej im też rozpoznać Twoje urządzenie.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Witryna odczytuje obrazy z canvas i WebGL bez szumu.
site-fp-exception-fonts-label = Zainstalowane czcionki
site-fp-exception-fonts-note = Witryna widzi zainstalowane przez Ciebie czcionki.
site-fp-exception-voices-label = Wszystkie głosy mowy
site-fp-exception-voices-note = Witryna może czytać na głos każdym głosem z Twojego systemu.
site-fp-exception-languages-label = Wszystkie Twoje języki
site-fp-exception-languages-note = Witryna widzi każdy ustawiony przez Ciebie język.
site-fp-exception-gpu-timing-label = Zapytania WebGPU o znaczniki czasu
site-fp-exception-gpu-timing-note = Witryna może dokładnie mierzyć czas pracy GPU.
site-fp-exception-audio-label = Standardowy sprzęt audio
site-fp-exception-audio-note = Witryna widzi standardową częstotliwość próbkowania, opóźnienie wyjścia i liczbę kanałów.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Wyjątki fingerprintingu działają tylko dla witryn z nazwą, a nie dla adresu takiego jak ten.
