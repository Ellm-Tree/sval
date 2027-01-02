# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Niet beveiligd
site-protection-label-dangerous = Gevaarlijke website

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

site-protection-name-on = Bescherming ingeschakeld
site-protection-name-off = Bescherming uitgeschakeld voor deze website
site-protection-name-trackers =
    Bescherming: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } geblokkeerd
site-protection-name-ads =
    Bescherming: { $ads ->
        [one] { $ads } advertentie
       *[other] { $ads } advertenties
    } geblokkeerd
site-protection-name-trackers-ads =
    Bescherming: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } en { $ads ->
        [one] { $ads } advertentie
       *[other] { $ads } advertenties
    } geblokkeerd
site-protection-name-fingerprinters =
    Bescherming: { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } verijdeld
site-protection-name-trackers-fingerprinters =
    Bescherming: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } geblokkeerd, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } verijdeld
site-protection-name-ads-fingerprinters =
    Bescherming: { $ads ->
        [one] { $ads } advertentie
       *[other] { $ads } advertenties
    } geblokkeerd, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } verijdeld
site-protection-name-trackers-ads-fingerprinters =
    Bescherming: { $trackers ->
        [one] { $trackers } tracker
       *[other] { $trackers } trackers
    } en { $ads ->
        [one] { $ads } advertentie
       *[other] { $ads } advertenties
    } geblokkeerd, { $fingerprinters ->
        [one] { $fingerprinters } fingerprinter
       *[other] { $fingerprinters } fingerprinters
    } verijdeld
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Verbinding niet beveiligd. { $protections }
site-protection-name-mixed = Delen van deze pagina zijn niet beveiligd. { $protections }
site-protection-name-exception = U vertrouwt het certificaat van deze website. { -brand-short-name } kon het certificaat niet verifiëren. { $protections }
site-protection-name-dangerous = Gevaarlijke website. { -brand-short-name } heeft deze website geblokkeerd.
site-protection-name-cert-error = Certificaatfout. { -brand-short-name } heeft de pagina niet geladen.
site-protection-name-https-only-error = Verbinding niet beveiligd. { -brand-short-name } heeft de pagina niet geladen.
site-protection-name-net-error = Pagina niet geladen.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Datalek in { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Bescherming geldt alleen voor websites.
site-protection-internal-extension-name = { $extension }, een pagina van een extensie. Bescherming geldt alleen voor websites.
site-protection-internal-file-name = Lokaal bestand. Bescherming geldt alleen voor websites.
site-protection-internal-sval-name = Pagina van { -brand-short-name }. Bescherming geldt alleen voor websites.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Geen website
site-protection-internal-extension-status = Een pagina van een extensie
site-protection-internal-extension-line = Van een extensie
site-protection-internal-file-title = Lokaal bestand
site-protection-internal-file-status = Op dit apparaat
site-protection-internal-file-line = Een bestand op dit apparaat
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Eigen pagina van { -brand-short-name }
site-protection-internal-sval-line = Ingebouwd in { -brand-short-name }
site-protection-internal-well = Blokkering en websitebediening gelden niet voor de eigen pagina’s van { -brand-short-name }, lokale bestanden of extensies. Niets op deze pagina bereikt het netwerk, tenzij u erom vraagt.
site-protection-internal-well-other = Deze pagina heeft geen webadres, dus blokkering en websitebediening gelden er niet voor.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Bescherming
# The line under the site's name.
site-protection-status-on = Bescherming ingeschakeld
site-protection-status-off = Bescherming uitgeschakeld voor deze website
site-protection-status-not-loaded = Pagina niet geladen
# The button that goes back from a list or from the connection's details.
site-protection-back = Terug
site-protection-footer-sync = Uw keuzes worden met al uw apparaten gesynchroniseerd.
site-protection-footer-private = Keuzes die u in privévensters maakt, blijven tot u de vensters sluit en worden nooit gesynchroniseerd.
# A link to Settings' list of sites.
site-protection-manage-sites = Websites beheren

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Op deze pagina
# The heading while protections are off for the site.
site-protection-rows-allowed = Toegestaan op deze pagina
site-protection-list-trackers = Trackers geblokkeerd
site-protection-list-trackers-on = Trackers geblokkeerd op { $site }
site-protection-list-ads = Advertenties geblokkeerd
site-protection-list-ads-on = Advertenties geblokkeerd op { $site }
site-protection-list-fingerprinting = Fingerprinting verijdeld
site-protection-list-fingerprinting-on = Fingerprinting verijdeld op { $site }
site-protection-list-allowed = Trackers geladen
site-protection-list-allowed-on = Trackers geladen op { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas gaf onjuiste antwoorden
site-protection-false-fonts = Lettertypen gaven onjuiste antwoorden
site-protection-false-canvas-fonts = Canvas en lettertypen gaven onjuiste antwoorden
site-protection-list-empty = Nu niets op deze pagina.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Overige
# The button that copies a listed site's addresses.
site-protection-list-copy = Kopiëren

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Keuzes
site-protection-switches-site = Deze website
site-protection-switches-note = Wijzigingen vernieuwen het tabblad
site-protection-main = Bescherming
site-protection-main-site = Bescherming voor deze website
site-protection-main-sub = Blokkeert trackers en advertenties en gaat fingerprinting tegen.
site-protection-fp = Bescherming tegen fingerprinting
site-protection-fp-sub = Schakel uit om de website de echte waarden van uw apparaat te laten lezen.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Schakel in om de volledige bescherming op deze website te behouden.
site-protection-fp-private-fix = Privévensters gebruiken op deze website altijd de oplossing van Mozilla, dus u kunt de volledige bescherming hier niet inschakelen.
site-protection-fp-private = Een privévenster kan bescherming tegen fingerprinting niet afzonderlijk uitschakelen. Schakel in plaats daarvan alle bescherming voor deze website uit.
site-protection-compat = De oplossing van Mozilla verzwakt de bescherming op deze website, zodat de website uw apparaat gemakkelijker kan herkennen.

## The connection's line in the protection panel

site-connection-line-secure = Verbinding beveiligd
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Uw beveiligingssoftware of IT-afdeling kan deze website zien
site-connection-line-blocked-parts = { -brand-short-name } heeft onveilige delen van deze pagina geblokkeerd
site-connection-line-associated = Geopend vanaf een andere pagina
site-connection-line-http = Verbinding niet beveiligd
site-connection-line-mixed = Delen van deze pagina zijn niet beveiligd
site-connection-line-exception = Certificaatuitzondering
site-connection-line-cert-error = Certificaatfout
site-connection-line-https-only-error = Verbinding niet beveiligd
site-connection-line-dangerous = Gevaarlijke website
site-connection-line-net-error = Niet verbonden
site-connection-line-local = Geen verbinding om te tonen
site-connection-note-custom-root = Antivirussoftware en werkgevers controleren websites vaak op deze manier.
site-connection-note-blocked-parts = Deze pagina probeerde enkele delen te laden op een manier waarmee anderen ermee konden knoeien, dus { -brand-short-name } heeft die delen geblokkeerd. Als iets op de pagina niet werkt, is dat waarschijnlijk de reden.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Deze verbinding is niet privé
site-connection-card-http-body = Alles wat u hier typt, zoals wachtwoorden of kaartnummers, kan door anderen op het netwerk worden gelezen of gewijzigd.
site-connection-card-mixed-title = Delen van deze pagina zijn niet privé
site-connection-card-mixed-body = Sommige afbeeldingen of media op deze pagina worden zonder versleuteling geladen, zodat anderen op het netwerk ze kunnen zien of wijzigen.
site-connection-card-exception-title = U hebt ervoor gekozen dit certificaat te vertrouwen
site-connection-card-exception-body = { -brand-short-name } kon niet verifiëren wie deze website beheert.
site-connection-card-cert-error-title = { -brand-short-name } heeft deze pagina niet geladen
site-connection-card-cert-error-body = { -brand-short-name } kon het certificaat van deze website niet verifiëren. Iemand doet zich mogelijk voor als de website.
site-connection-card-https-only-error-title = { -brand-short-name } heeft deze pagina niet geladen
site-connection-card-https-only-error-body = Deze website biedt geen beveiligde verbinding, en de Alleen-HTTPS-modus is ingeschakeld.
site-connection-card-dangerous-title = { -brand-short-name } heeft deze website geblokkeerd
site-connection-card-dangerous-body = Van deze website is gemeld dat ze gegevens steelt of schadelijke software installeert.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Verbinding beveiligd
site-connection-view-secure-sub = Dit is { $site }, en wat u verzendt is versleuteld.
site-connection-view-mixed-title = Delen van deze pagina zijn niet beveiligd
site-connection-view-mixed-sub = De pagina is versleuteld, maar sommige afbeeldingen of media op de pagina zijn dat niet.
site-connection-view-exception-title = U vertrouwt dit certificaat
site-connection-view-exception-sub = { -brand-short-name } kon het certificaat niet verifiëren. U hebt een uitzondering voor deze website toegevoegd.
site-connection-view-http-title = Verbinding niet beveiligd
site-connection-view-http-sub = { $site } gebruikt geen HTTPS. Alles wat u verzendt, kan op het netwerk worden gelezen.
site-connection-view-cert-error-title = Certificaatfout
site-connection-view-cert-error-sub = { -brand-short-name } kon het certificaat van deze website niet verifiëren, en heeft de pagina dus niet geladen.
site-connection-view-https-only-error-title = Verbinding niet beveiligd
site-connection-view-https-only-error-sub = { $site } heeft geen beveiligde versie, dus { -brand-short-name } heeft de website niet geopend.
site-connection-view-dangerous-title = Gevaarlijke website
site-connection-view-dangerous-sub = Deze website is als schadelijk gemeld, dus { -brand-short-name } heeft de website niet geladen.
# Opens the page's details in a window of their own.
site-connection-more = Meer informatie
# Under "More information": the name of the window that opens.
site-connection-more-sub = Pagina-info

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Geverifieerd als
site-cert-not-verified = Niet geverifieerd
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (geverifieerd in de EU)
site-cert-issued-by = Uitgegeven door
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (zelfondertekend)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (geïnstalleerd op dit apparaat)
# The dates the certificate is good for.
site-cert-valid = Geldig
site-cert-encryption = Versleuteling
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Geen
site-cert-remove-exception = Certificaatuitzondering verwijderen
site-cert-remove-exception-hint = { -brand-short-name } waarschuwt u opnieuw en stopt met het laden van deze website.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Alleen-HTTPS op deze website
site-https-only-note = Uit, omdat u een uitzondering hebt gemaakt. Schakel in om eerst HTTPS te proberen. Vernieuwt het tabblad.
site-https-only-note-private = Uit, omdat u een uitzondering voor deze website hebt gemaakt. Een privévenster kan de uitzondering niet verwijderen.
site-https-only-note-saved = Uit voor deze website op elk apparaat. Schakel in om de waarschuwing weer te zien. Vernieuwt het tabblad.
site-https-only-open = De website openen
site-https-only-always-devices = Altijd openen op al uw apparaten
site-https-only-always = Deze website altijd zonder waarschuwing openen

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Deze website heeft een datalek gehad
site-breach-meta-accounts = { $month } · { $accounts } accounts
site-breach-body = Als u hier een account hebt, wijzig dan het wachtwoord ervan.
site-breach-body-exposed = Gelekt: { $classes }. Als u hier een account hebt, wijzig dan het wachtwoord ervan.
site-breach-source = Gegevens van { $source }
site-breach-dismiss = Sluiten

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Website-instellingen
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Website-instellingen. Deze website heeft een Colorshift.
site-controls-remove-name = Verwijderen van deze website
site-controls-remove-count =
    { $count ->
        [one] Verwijderen van deze website ({ $count } regel verwijdert hier elementen)
       *[other] Verwijderen van deze website ({ $count } regels verwijderen hier elementen)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Verwijderen van deze website: aan. Klik om te stoppen.
site-controls-remove-off-private = Verwijderen van deze website (uit in privévensters)
site-controls-remove-off-no-site = Verwijderen van deze website (alleen op websites)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } weggeknipt tot u vernieuwt)
site-controls-snip-on = Snip: aan. Klik om te stoppen.
site-controls-snip-off-no-site = Snip (alleen op websites)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (niet op deze pagina)
site-controls-markup-on = Markup: aan. Klik om te stoppen.
site-controls-colorshift-name = Colorshift voor deze website
site-controls-colorshift-off-private = Colorshift voor deze website (uit in privévensters)
site-controls-colorshift-off-no-site = Colorshift voor deze website (alleen op websites)
site-controls-clean-address-name = Opgeschoond adres kopiëren

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video en audio
site-controls-media-sharing-screen = Video en audio: wordt afgespeeld. U kunt video en audio niet stoppen terwijl deze pagina uw scherm deelt.
site-controls-media-using-device = Video en audio: wordt afgespeeld. U kunt video en audio niet stoppen terwijl deze pagina uw camera of microfoon gebruikt.
site-controls-media-allowed-visit = Video en audio: toegestaan voor dit bezoek. Klik om te stoppen.
site-controls-media-allowed-always = Video en audio: altijd toegestaan op deze website. Klik om te stoppen.
site-controls-media-allowed = Video en audio: toegestaan. Klik om te stoppen.
site-controls-media-asked =
    { $what ->
        [video] Video en audio: deze pagina probeerde een video af te spelen. Klik om toe te staan voor dit bezoek.
        [audio] Video en audio: deze pagina probeerde audio af te spelen. Klik om toe te staan voor dit bezoek.
       *[media] Video en audio: deze pagina probeerde media af te spelen. Klik om toe te staan voor dit bezoek.
    }
site-controls-media-stopped-visit = Video en audio: gestopt voor dit bezoek. Klik om toe te staan voor dit bezoek.
site-controls-media-blocked-always = Video en audio: nooit toegestaan op deze website. Klik om toe te staan voor dit bezoek.
site-controls-media-blocked = Video en audio: geblokkeerd. Klik om toe te staan voor dit bezoek.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } wil een video afspelen.
        [audio] { $host } wil audio afspelen.
       *[media] { $host } wil media afspelen.
    }
site-media-ask-allow-visit = Toestaan voor dit bezoek
site-media-ask-allow-visit-accesskey = T
site-media-ask-block-visit = Niet toestaan voor dit bezoek
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Altijd toestaan
site-media-ask-allow-always-accesskey = A

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Camera
site-kind-microphone = Microfoon
site-kind-screen = Scherm
site-kind-geo = Locatie
site-kind-xr = VR-headset
site-kind-serial = Serieel apparaat
site-kind-desktop-notification = Notificaties
site-kind-persistent-storage = Opslag
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Toestemming

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Camera: in gebruik. Klik om te dempen.
site-controls-live-camera-muted = Camera: gedempt. Klik om dempen op te heffen.
site-controls-live-microphone = Microfoon: in gebruik. Klik om te dempen.
site-controls-live-microphone-muted = Microfoon: gedempt. Klik om dempen op te heffen.
site-controls-live-screen = Uw scherm wordt gedeeld. Klik om te stoppen of te wijzigen.
site-controls-live-xr = VR-headset: in gebruik. Klik voor website-instellingen.
site-controls-live-serial = Serieel apparaat: in gebruik. Klik voor website-instellingen.
site-controls-location-asking = Locatie: deze website vraagt erom. De vraag is geopend.
site-controls-location-waiting = Locatie: deze website vraagt erom. Klik om te antwoorden.
site-controls-location-live = Locatie: in gebruik. Klik om locatie op deze website te blokkeren en de pagina te vernieuwen.
site-controls-location-blocked = Locatie: geblokkeerd. Deze pagina probeerde uw locatie te gebruiken. Klik om locatie op deze website toe te staan en de pagina te vernieuwen.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: deze website vraagt erom. De vraag is geopend.
site-controls-ask-waiting = { $name }: deze website vraagt erom. Klik om te antwoorden.
site-controls-ask-blocked = { $name }: geblokkeerd op deze website. Deze pagina probeerde dit te gebruiken. Klik voor website-instellingen.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Website-instellingen
# Under the site's name at the top of the menu.
site-menu-status = Website-instellingen
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Vernieuwt het tabblad
# A button on a row that puts the row's button beside the address.
site-menu-pin = Vastmaken aan de adresbalk
site-menu-unpin = Losmaken van de adresbalk
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Een privévenster kan deze instelling niet wijzigen.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Nu in gebruik
site-menu-sharing-screen = Een scherm wordt gedeeld
site-menu-sharing-window = Een venster wordt gedeeld
site-menu-sharing-tab = Een tabblad wordt gedeeld
site-menu-stop = Stoppen
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Delen stoppen
site-menu-mute = Dempen
site-menu-unmute = Dempen opheffen
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Camera dempen
site-menu-unmute-camera = Dempen van camera opheffen
site-menu-mute-microphone = Microfoon dempen
site-menu-unmute-microphone = Dempen van microfoon opheffen

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = De kleuren, het thema en het lettertype van deze website wijzigen
site-menu-colorshift-off-private = Uit in privévensters, omdat Colorshift uw wijzigingen opslaat.
site-menu-address-heading = Adres
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Zonder de trackingparameters
site-menu-clean-address-untracked = Geen trackingparameters die { -brand-short-name } kent
site-menu-markup-heading = Markup
site-menu-markup-create = Markup starten
site-menu-markup-exit = Markup afsluiten
site-menu-markup-sub = Markeringen, taken en opmerkingen op deze pagina
site-menu-markup-off = Markup is niet mogelijk op deze pagina

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elementen
site-menu-remove-label = Verwijderen van deze website…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Een element verwijderen…
site-menu-remove-sub = Bij elk bezoek
site-menu-remove-off-private = Uit in privévensters, omdat het verwijderen van een element een regel opslaat.
site-menu-snip-label = Snip…
site-menu-snip-sub = Tot u vernieuwt

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Verwijderregels voor deze website
site-rules-label-scope = Verwijderregels voor { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Alle { $count } bekijken in Instellingen
site-rules-manage = Beheren in Instellingen
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Verwijdert momenteel niets op deze pagina
        [one] Verwijdert { $count } element op deze pagina
       *[other] Verwijdert { $count } elementen op deze pagina
    }
site-rule-stops-download = Stopt een download op deze website
site-rule-turned-off-on = Uitgeschakeld op { $host }
site-rule-set-for-site = Ingesteld voor de hele website
site-rule-set-for-scope = Ingesteld voor { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Deze regel verwijderen
site-rule-delete-named = Deze regel verwijderen: { $rule }
site-rule-delete-or-turn-on = Deze regel verwijderen of weer inschakelen
site-rule-delete-or-turn-on-named = Deze regel verwijderen of weer inschakelen: { $rule }
site-rule-delete-or-turn-off = Deze regel verwijderen of uitschakelen
site-rule-delete-or-turn-off-named = Deze regel verwijderen of uitschakelen: { $rule }
site-rule-delete-for-site = De regel voor de hele website verwijderen
site-rule-delete-for-scope = De regel voor { $scope } verwijderen
site-rule-turn-on-for = De regel weer inschakelen voor { $host }
site-rule-turn-off-on = De regel uitschakelen op { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video en audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video en audio op deze website
site-menu-media-label-scope = Video en audio op { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript op deze website
site-menu-javascript-label-scope = JavaScript op { $scope }
site-menu-javascript-on = JavaScript is ingeschakeld
site-menu-javascript-off = JavaScript is uitgeschakeld
site-menu-javascript-note = Als u JavaScript uitschakelt, werken sommige websites niet meer goed.
site-menu-javascript-private = Een privévenster kan deze instelling niet wijzigen.
site-menu-links-heading = Koppelingen
site-menu-keep-links = Koppelingen in dit tabblad houden
site-menu-keep-links-note = Koppelingen tussen pagina’s van { $scope } kunnen geen nieuw tabblad of venster openen.
site-menu-compatibility-heading = Compatibiliteit
site-menu-identify-as-chrome = Voordoen als Chrome
site-menu-identify-as-chrome-note = Vertelt deze website dat u Chrome gebruikt. Sommige websites blokkeren andere browsers of werken er niet goed in.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Herstellen
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Toestemmingen
site-menu-permissions-scope = Deze toestemmingen gelden alleen voor { $host }.
site-menu-storage-grants-heading = Ingesloten websites die u op deze website aangemeld kunnen houden
# The permission to open one kind of link in another app.
site-permission-open-links = { $type }-koppelingen openen
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = { $label } wissen
# Beside a camera or microphone the page is using.
site-permission-in-use = In gebruik
site-permission-allowed-visit = Toegestaan voor dit bezoek
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } geblokkeerd op deze pagina

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Cookies en websitegegevens wissen
site-menu-clear-data-title = Cookies en websitegegevens voor { $site } wissen?
site-menu-clear-data-body = U wordt afgemeld bij deze website en het tabblad wordt vernieuwd.
site-menu-clear-data-cancel = Annuleren
site-menu-clear-data-go = Wissen en vernieuwen

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Alleen dit adres
site-scope-wide-sub = Hele website

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Alles wat niet voor { $name } is ingesteld, volgt de hele website.
site-scope-follows-host = Alles wat niet voor poort { $port } is ingesteld, volgt { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Instellingen voor { $name } gelden voor elk adres onder { $name }. Alles wat niet voor { $name } is ingesteld, volgt de hele website.
site-scope-covers-port = Instellingen voor { $name } gelden alleen voor poort { $port }. Alles wat niet voor poort { $port } is ingesteld, volgt { $host }.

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
        [one] { $host } behoudt een eigen keuze voor { $list }.
       *[other] { $host } behoudt eigen keuzes voor { $list }.
    }
site-scope-kind-style = stijl
site-scope-kind-fingerprinting = fingerprinting
site-scope-kind-protections = bescherming
site-scope-kind-javascript = JavaScript
site-scope-kind-links = koppelingen
site-scope-kind-identify-as-chrome = Voordoen als Chrome
site-scope-kind-media = video en audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Toestaan
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Toestaan voor de sessie
site-permission-block = Blokkeren
site-permission-ask = Vragen
# The permission that lets a site offer to install an extension.
site-permission-install = Extensies installeren

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Kan extensies installeren
site-permission-install-blocked = Kan geen extensies installeren
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: toegestaan
        [session] { $label }: toegestaan voor sessie
        [ask] { $label }: altijd vragen
       *[blocked] { $label }: geblokkeerd
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } op { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (standaard)

## Whether a site may play video and audio by itself

site-media-allow = Altijd toestaan
site-media-ask = Eerst vragen
site-media-block = Altijd weigeren

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift voor deze website…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Hiermee wijzigt u het uiterlijk van de website. Wijzigingen worden met al uw apparaten gesynchroniseerd.
site-style-close = Sluiten
site-style-reset = Herstellen
site-style-cancel = Annuleren
site-style-save = Opslaan
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Deze website heeft een Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Kleur
site-style-wheel-line = Sleep de grote stip om de pagina te tinten. Hoe verder de stip van het midden ligt, hoe sterker de tint.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Lichte kleuren
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Donkere kleuren
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Rood, sterkte { $strength } procent
        [orange] Oranje, sterkte { $strength } procent
        [yellow] Geel, sterkte { $strength } procent
        [green] Groen, sterkte { $strength } procent
        [teal] Blauwgroen, sterkte { $strength } procent
        [blue] Blauw, sterkte { $strength } procent
        [purple] Paars, sterkte { $strength } procent
       *[pink] Roze, sterkte { $strength } procent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Rood
        [orange] Oranje
        [yellow] Geel
        [green] Groen
        [teal] Blauwgroen
        [blue] Blauw
        [purple] Paars
       *[pink] Roze
    }
site-style-tint-none = Geen tint
site-style-contrast = Contrast
site-style-brightness = Helderheid
site-style-saturation = Verzadiging
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Geen wijziging
site-style-adjustment-more = { $percent } procent meer
site-style-adjustment-less = { $percent } procent minder

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Thema
site-style-theme-auto = Automatisch
site-style-theme-light = Licht
site-style-theme-dark = Donker
site-style-font = Lettertype
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Lettertype: { $font }
# The page's own font.
site-style-font-original = Origineel
site-style-font-system = Systeem
site-style-font-serif = Serif
site-style-font-mono = Monospace
# A font that is easy to read.
site-style-font-readable = Leesbaar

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
        [red] Rode tint
        [orange] Oranje tint
        [yellow] Gele tint
        [green] Groene tint
        [teal] Blauwgroene tint
        [blue] Blauwe tint
        [purple] Paarse tint
       *[pink] Roze tint
    }
site-style-summary-contrast-first = Contrast { $value }
site-style-summary-contrast = contrast { $value }
site-style-summary-brightness-first = Helderheid { $value }
site-style-summary-brightness = helderheid { $value }
site-style-summary-saturation-first = Verzadiging { $value }
site-style-summary-saturation = verzadiging { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Licht thema
       *[dark] Donker thema
    }
site-style-summary-theme =
    { $theme ->
        [light] licht thema
       *[dark] donker thema
    }
site-style-summary-font-first =
    { $font ->
        [system] Systeemlettertype
        [serif] Serif-lettertype
        [mono] Monospace-lettertype
       *[readable] Leesbaar lettertype
    }
site-style-summary-font =
    { $font ->
        [system] systeemlettertype
        [serif] serif-lettertype
        [mono] monospace-lettertype
       *[readable] leesbaar lettertype
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Klik op wat u wilt verwijderen
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Kiezen
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = { $element } verwijderen
site-picker-snip-title = Klik op wat u wilt wegknippen
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Wegknippen
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = { $element } wegknippen

## The kinds of element the label and the slider name.

site-picker-element-image = Afbeelding
site-picker-element-link = Koppeling
site-picker-element-frame = Frame
site-picker-element-video = Video
site-picker-element-audio = Audio
site-picker-element-sidebar = Zijbalk
site-picker-element-navigation = Navigatie
site-picker-element-header = Koptekst
site-picker-element-footer = Voettekst
site-picker-element-section = Sectie
site-picker-element-button = Knop
site-picker-element-dialog = Dialoogvenster
# Any other element.
site-picker-element-box = Vak

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Verwijderen van deze website
# The card's title, and the button that saves the rule.
site-picker-remove-from = Verwijderen van { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Verwijderen van
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Hoeveel er wordt verwijderd
site-picker-count =
    { $count ->
        [one] Verwijdert { $count } element op deze pagina
       *[other] Verwijdert { $count } elementen op deze pagina
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Ook de download stoppen
site-picker-download-sub-image = De afbeelding wordt op deze website helemaal niet geladen.
site-picker-download-sub-frame = Het frame wordt op deze website helemaal niet geladen.
site-picker-download-sub-video = De video wordt op deze website helemaal niet geladen.
site-picker-download-sub-audio = De audio wordt op deze website helemaal niet geladen.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Opgeslagen in Mijn filters. Wordt met uw apparaten gesynchroniseerd.
site-picker-cancel = Annuleren
site-picker-remove = Verwijderen

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Verwijderd van { $site }
site-picker-snipped = Weggeknipt. Met Vernieuwen komt het element terug.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Verwijderen van deze website is hier uitgeschakeld.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = { $site } vergeten?
# The list of parts follows.
site-forget-body = In elke Workspace wordt het volgende gewist:
# The button that forgets the site.
site-forget-ok = { $site } vergeten
site-forget-cancel = Annuleren
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Op elk apparaat
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Op dit apparaat
site-forget-foot = { -brand-short-name } verwijdert de gesynchroniseerde delen ook van uw andere apparaten. Het vergeten van { $site } kan niet ongedaan worden gemaakt.
site-forget-foot-unsynced = { -brand-short-name } verwijdert de gesynchroniseerde delen ook van uw andere apparaten. Het vergeten van { $site } kan niet ongedaan worden gemaakt. Een deel van de geschiedenis van { $site } kan op uw andere apparaten blijven staan.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Instellingen voor deze website
site-forget-part-exceptions = Fingerprinting-uitzonderingen
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Verwijderregels
site-forget-part-favorites = Favorieten en pins
site-forget-part-archive = Gearchiveerde tabbladen
site-forget-part-history = Geschiedenis
site-forget-part-downloads = Downloads
site-forget-part-data = Cookies en websitegegevens
site-forget-part-caches = Buffers
site-forget-part-permissions = Toestemmingen
site-forget-part-cert-exceptions = Certificaatuitzonderingen
# The settings saved for single addresses of the site.
site-forget-part-hosts = Instellingen voor adressen op { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } bezoek
       *[other] { $count } bezoeken
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } host
       *[other] { $count } hosts
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Alleen cookies
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Tellen…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Eén deel van { $site } is niet vergeten
        [2] Twee delen van { $site } zijn niet vergeten
        [3] Drie delen van { $site } zijn niet vergeten
        [4] Vier delen van { $site } zijn niet vergeten
        [5] Vijf delen van { $site } zijn niet vergeten
        [6] Zes delen van { $site } zijn niet vergeten
        [7] Zeven delen van { $site } zijn niet vergeten
        [8] Acht delen van { $site } zijn niet vergeten
        [9] Negen delen van { $site } zijn niet vergeten
        [10] Tien delen van { $site } zijn niet vergeten
       *[other] { $count } delen van { $site } zijn niet vergeten
    }
site-forget-failed-reason = { -brand-short-name } kon niet naar de schijf schrijven.
site-forget-try-again = Opnieuw proberen

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafisch
site-fp-canvas-noise-label = Canvasruis
site-fp-canvas-noise-note = Voegt lichte ruis toe aan afbeeldingen die websites uit een canvas teruglezen. Beeldbewerkers kunnen minieme kleurverschuivingen tonen.
site-fp-webgl-bucket-label = WebGL-leverancier gegroepeerd
site-fp-webgl-bucket-note = Meldt uw grafische kaart als een veelvoorkomende familie. Sommige games kiezen mogelijk een lagere kwaliteit.
site-fp-webgpu-flag-label = WebGPU-terugvalvlag verborgen
site-fp-webgpu-flag-note = Verbergt of WebGPU in software draait. Websites kunnen grafische functies proberen die uw apparaat niet snel kan uitvoeren.
site-fp-webgpu-timestamps-label = WebGPU-tijdstempelquery’s verborgen
site-fp-webgpu-timestamps-note = Verbergt nauwkeurige GPU-timing. Hulpmiddelen voor GPU-profilering verliezen exacte timings.
site-fp-canvas-3p-label = Canvasuitlezing door derden geblokkeerd
site-fp-canvas-3p-note = Ingesloten frames kunnen geen canvasafbeeldingen lezen. Ingesloten kaarten, captcha’s of editors werken mogelijk niet.
site-fp-webgl-fixed-label = Vaste WebGL-tekenreeksen
site-fp-webgl-fixed-note = Elke { -brand-short-name } meldt dezelfde grafische tekenreeksen. 3D-websites kiezen mogelijk verkeerde shaders of weigeren te werken.
site-fp-gl-limits-label = Begrensde WebGL- en WebGPU-limieten
site-fp-gl-limits-note = Meldt gangbare grafische limieten. Veeleisende 3D-websites verlagen mogelijk de details of werken niet.
site-fp-gl-noise-label = Ruis bij WebGL-uitlezing
site-fp-gl-noise-note = Voegt ruis toe aan pixels die uit WebGL worden teruggelezen. Schermafbeeldingen uit 3D-hulpmiddelen kunnen er korrelig uitzien.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Lettertypen en tekst
site-fp-lang-fonts-label = Alleen lettertypen van taalpakketten
site-fp-lang-fonts-note = Websites zien alleen lettertypen die bij uw systeemtalen horen. Lettertypen die u hebt geïnstalleerd, worden niet getoond.
site-fp-math-label = Standaardresultaten voor Math
site-fp-math-note = Wiskundige functies geven op elk apparaat dezelfde resultaten. Wetenschappelijke hulpmiddelen kunnen in het laatste cijfer afwijken.
site-fp-emoji-label = Meegeleverd emoji-lettertype
site-fp-emoji-note = Emoji gebruiken het eigen lettertype van { -brand-short-name }, hetzelfde op elk apparaat. Emoji zien er anders uit dan die van uw systeem, en de nieuwste worden mogelijk in de stijl van uw systeem getoond.
site-fp-generics-label = Beperkte generieke lettertypen
site-fp-generics-note = Serif, sans-serif en monospace verwijzen naar vaste lettertypen. Pagina’s kunnen er eenvoudiger uitzien dan bedoeld.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Uiterlijk
site-fp-accent-label = Accentkleur van het besturingssysteem verborgen
site-fp-accent-note = Websites krijgen een standaardaccentkleur. Formulierelementen komen niet overeen met uw systeemkleur.
site-fp-a11y-hidden-label = Verminderde transparantie en omgekeerde kleuren verborgen
site-fp-a11y-hidden-note = Websites kunnen niet zien dat deze systeeminstellingen zijn ingeschakeld, en passen zich dus niet aan de instellingen aan.
site-fp-srgb-label = sRGB en standaardbereik
site-fp-srgb-note = Meldt een standaardbeeldscherm. HDR-afbeeldingen en afbeeldingen met een breed kleurbereik worden in standaardkleur getoond.
site-fp-sys-colours-label = Vervangende systeemkleuren
site-fp-sys-colours-note = Websites krijgen standaardsysteemkleuren. Sommige elementen passen mogelijk niet bij het thema.
site-fp-motion-label = Verminderde beweging en contrast verborgen
site-fp-motion-note = Websites kunnen niet zien dat u om verminderde beweging of meer contrast hebt gevraagd. Als u afhankelijk bent van verminderde beweging of meer contrast, laat dit dan uit, want websites houden met geen van beide instellingen rekening.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Scherm en venster
site-fp-size-label = Schermgrootte gegroepeerd
site-fp-size-note = Meldt uw scherm als een gangbare grootte die gelijk is aan of groter is dan de werkelijke. Pop-ups worden mogelijk iets verschoven geopend.
site-fp-avail-label = Beschikbaar scherm
site-fp-avail-note = Meldt het beschikbare scherm als het hele scherm. Pop-ups worden mogelijk iets verschoven geopend.
site-fp-outer-label = Buitenmaat van het venster
site-fp-outer-note = Meldt het venster als de pagina plus een standaardwerkbalk. Pop-ups die op het venster zijn afgestemd, kunnen iets afwijken.
site-fp-pos-label = Vensterpositie 0,0
site-fp-pos-note = Websites zien het venster linksboven. Pop-ups die naast het venster worden geplaatst, kunnen ergens anders terechtkomen.
site-fp-depth-label = Kleurdiepte
site-fp-depth-note = Meldt de kleurdiepte die de meeste schermen op uw systeem melden. Geen bekende problemen.
site-fp-size-tight-label = Strakkere schermgroepen
site-fp-size-tight-note = Meldt uw scherm als een van enkele zeer gangbare groottes die gelijk zijn aan of groter zijn dan de werkelijke. Pop-ups worden mogelijk verder verschoven geopend.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Voegt marges toe zodat de pagina een gangbare grootte heeft. U ziet balken rond pagina’s.
site-fp-dpr-label = Vaste pixelverhouding van het apparaat
site-fp-dpr-note = Meldt een schermschaal van 2 bij normale zoom. Tekst en afbeeldingen kunnen er iets minder scherp uitzien.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, video en media
site-fp-audio-noise-label = Audioruis
site-fp-audio-noise-note = Voegt een onhoorbare wijziging toe aan de audio die websites analyseren of offline renderen. Audiohulpmiddelen meten niveaus mogelijk een fractie te laag.
site-fp-voices-label = Alleen standaardstemmen van het besturingssysteem
site-fp-voices-note = Voorlezen gebruikt de eigen stemmen van uw systeem voor uw taal. Stemmen die u hebt toegevoegd, of stemmen voor andere talen, worden niet aangeboden.
site-fp-vstats-label = Videoframestatistieken
site-fp-vstats-note = Verbergt het aantal overgeslagen frames. Streamingwebsites kiezen de kwaliteit mogelijk minder goed.
site-fp-merr-label = Tekst van mediafouten
site-fp-merr-note = Mediafouten geven algemene berichten. Spelers tonen mogelijk minder behulpzame fouten.
site-fp-captions-label = Laden van ondertiteling
site-fp-captions-note = Ondertitelingsbestanden worden geladen zoals andere pagina-inhoud. De ondertiteling van sommige spelers verschijnt mogelijk niet.
site-fp-devices-label = Vaste apparatenlijst vóór toestemming
site-fp-devices-note = Websites zien één camera en één microfoon tot u dat soort apparaat toestaat. Apparaatkiezers tonen de volledige lijst van een soort pas nadat u die hebt toegestaan.
site-fp-hwdec-label = Genormaliseerde hardwaredecodering en DRM
site-fp-hwdec-note = Meldt standaardvideodecodering en verbergt hardware-DRM. Streamingdiensten kiezen mogelijk een lagere kwaliteit of resolutie.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Taal en regio
site-fp-all-languages-label = Websites al uw talen vertellen
site-fp-all-languages-note = Laat websites uw andere talen aanbieden, en maakt u gemakkelijker te volgen. Als dit uit staat, zien websites alleen uw eerste taal.
site-fp-tz-label = Vervalste tijdzone
site-fp-tz-note = Meldt uw tijdzone als UTC. Agenda’s en boekingswebsites kunnen verkeerde tijden tonen.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware en apparaten
site-fp-real-cores-label = Het werkelijke aantal CPU-kernen melden
site-fp-real-cores-note = Zware webapps kunnen sneller werken, en u bent gemakkelijker te volgen. Als dit uit staat, ziet elke website een ander aantal, tussen de helft van uw kernen en al uw kernen.
site-fp-touch-label = Aanraakpunten samengevoegd
site-fp-touch-note = Meldt aanraakondersteuning als ja of nee. Geen bekende problemen.
site-fp-radius-label = Aanraakstraal en -kracht op nul
site-fp-radius-note = Verbergt vingergrootte en druk. Tekenapps verliezen de aanraakdruk.
site-fp-pdf-label = Vlag voor PDF-viewer
site-fp-pdf-note = Websites zien altijd een ingebouwde PDF-viewer. Geen bekende problemen.
site-fp-gp-id-label = Algemene gamepad-ID’s
site-fp-gp-id-note = Standaardgamepads melden een algemene naam. Een game toont mogelijk de naam van uw controller niet.
site-fp-perm-states-label = Toestemmingsstatussen
site-fp-perm-states-note = Toestemmingen die u voor elke website blokkeert, worden gelezen als nog niet gevraagd. Een website kan om een toestemming vragen die u overal blokkeert.
site-fp-gp-block-label = Gamepads geblokkeerd
site-fp-gp-block-note = Websites kunnen geen gamepads gebruiken. Browsergames zien uw controller niet.
site-fp-pen-label = Pendruk en -kanteling genormaliseerd
site-fp-pen-note = Pennen melden een vaste druk en kanteling. Tekenapps verliezen de pendruk.
site-fp-kb-label = Vervalste toetsenbordindeling
site-fp-kb-note = Meldt een standaardtoetsenbordindeling. Games en sneltoetsen kunnen de verkeerde toetsen tonen.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Timing
site-fp-timers-label = Grovere timers
site-fp-timers-note = Rondt timers grover af. Animaties, games en benchmarks kunnen haperen.
site-fp-fps-label = Limiet van 60 Hz
site-fp-fps-note = Beperkt animaties tot 60 frames per seconde. Schermen met een hoge vernieuwingsfrequentie ogen minder vloeiend.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Netwerk
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (bellen in de browser)
site-fp-webrtc-on-label = Gesprekken toestaan
site-fp-webrtc-on-note = Bellen en videochat werken. Websites zien uw lokale netwerkadres niet.
site-fp-webrtc-proxy-label = Alleen via uw proxy
site-fp-webrtc-proxy-note = Gesprekken worden alleen via uw proxy verbonden, en alleen wanneer de dienst een relay aanbiedt die via de proxy bereikbaar is. Zonder proxy komen gesprekken niet tot stand.
site-fp-webrtc-off-label = Blokkeren
site-fp-webrtc-off-note = Websites kunnen WebRTC niet gebruiken. Bellen en videochat in de browser werken niet.
site-fp-rtc-proxy-label = WebRTC omzeilt nooit een proxy
site-fp-rtc-proxy-note = Gesprekken gaan ook via uw proxy. Achter een proxy komen gesprekken mogelijk trager tot stand.
site-fp-partition-label = Proxyverbindingen gepartitioneerd
site-fp-partition-note = Elke website krijgt eigen proxyverbindingen. Pagina’s laden mogelijk iets trager.
site-fp-prefetch-label = Vooraf ophalen uit
site-fp-prefetch-note = { -brand-short-name } laadt geen koppelingen voordat u erop klikt. Pagina’s worden mogelijk een moment later geopend.
site-fp-encrypted-dns-label = Versleutelde DNS
site-fp-encrypted-dns-note = { -brand-short-name } zoekt websites op via een versleutelde resolver. Routerfilters werken niet meer, en een naam op uw thuis- of werknetwerk ook niet tot u de naam toevoegt aan Veilige DNS › Interne namen.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Privacysignalen
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Vertelt websites uw gegevens niet te verkopen of te delen. Op sommige plaatsen verplicht de wet websites het verzoek te honoreren.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Vraagt websites u niet te volgen. Niets verplicht websites het verzoek te honoreren, en weinig websites doen het.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Compatibiliteit
site-fp-moz-compat-label = Compatibiliteitsoplossingen van Mozilla
site-fp-moz-compat-note = Verzwakt de bescherming op de websites van Google en Bing, volgens een lijst die Mozilla publiceert. Dit kan de werking van die websites verbeteren, maar ze kunnen uw apparaat ook gemakkelijker herkennen.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = De website leest canvas- en WebGL-afbeeldingen zonder ruis.
site-fp-exception-fonts-label = Geïnstalleerde lettertypen
site-fp-exception-fonts-note = De website ziet lettertypen die u hebt geïnstalleerd.
site-fp-exception-voices-label = Alle spraakstemmen
site-fp-exception-voices-note = De website kan voorlezen met elke stem op uw systeem.
site-fp-exception-languages-label = Al uw talen
site-fp-exception-languages-note = De website ziet elke taal die u hebt ingesteld.
site-fp-exception-gpu-timing-label = WebGPU-tijdstempelquery’s
site-fp-exception-gpu-timing-note = De website kan GPU-werk nauwkeurig timen.
site-fp-exception-audio-label = Standaardaudiohardware
site-fp-exception-audio-note = De website ziet een standaard samplefrequentie, uitvoervertraging en aantal kanalen.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Fingerprinting-uitzonderingen werken alleen voor websites met een naam, niet voor een adres zoals dit.
