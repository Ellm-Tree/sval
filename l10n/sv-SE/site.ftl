# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Inte säker
site-protection-label-dangerous = Farlig webbplats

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

site-protection-name-on = Skydd på
site-protection-name-off = Skydd av för den här webbplatsen
site-protection-name-trackers =
    Skydd: { $trackers ->
        [one] { $trackers } spårare blockerad
       *[other] { $trackers } spårare blockerade
    }
site-protection-name-ads =
    Skydd: { $ads ->
        [one] { $ads } annons blockerad
       *[other] { $ads } annonser blockerade
    }
site-protection-name-trackers-ads =
    Skydd: { $trackers ->
        [one] { $trackers } spårare
       *[other] { $trackers } spårare
    } och { $ads ->
        [one] { $ads } annons
       *[other] { $ads } annonser
    } blockerade
site-protection-name-fingerprinters =
    Skydd: { $fingerprinters ->
        [one] { $fingerprinters } fingeravtrycksspårare stoppad
       *[other] { $fingerprinters } fingeravtrycksspårare stoppade
    }
site-protection-name-trackers-fingerprinters =
    Skydd: { $trackers ->
        [one] { $trackers } spårare blockerad
       *[other] { $trackers } spårare blockerade
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingeravtrycksspårare stoppad
       *[other] { $fingerprinters } fingeravtrycksspårare stoppade
    }
site-protection-name-ads-fingerprinters =
    Skydd: { $ads ->
        [one] { $ads } annons blockerad
       *[other] { $ads } annonser blockerade
    }, { $fingerprinters ->
        [one] { $fingerprinters } fingeravtrycksspårare stoppad
       *[other] { $fingerprinters } fingeravtrycksspårare stoppade
    }
site-protection-name-trackers-ads-fingerprinters =
    Skydd: { $trackers ->
        [one] { $trackers } spårare
       *[other] { $trackers } spårare
    } och { $ads ->
        [one] { $ads } annons
       *[other] { $ads } annonser
    } blockerade, { $fingerprinters ->
        [one] { $fingerprinters } fingeravtrycksspårare stoppad
       *[other] { $fingerprinters } fingeravtrycksspårare stoppade
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Anslutningen är inte säker. { $protections }
site-protection-name-mixed = Delar av den här sidan är inte säkra. { $protections }
site-protection-name-exception = Du litar på den här webbplatsens certifikat. { -brand-short-name } kunde inte verifiera certifikatet. { $protections }
site-protection-name-dangerous = Farlig webbplats. { -brand-short-name } blockerade den här webbplatsen.
site-protection-name-cert-error = Certifikatfel. { -brand-short-name } laddade inte sidan.
site-protection-name-https-only-error = Anslutningen är inte säker. { -brand-short-name } laddade inte sidan.
site-protection-name-net-error = Sidan laddades inte.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Dataintrång i { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Skydd gäller bara webbplatser.
site-protection-internal-extension-name = { $extension }, ett tilläggs sida. Skydd gäller bara webbplatser.
site-protection-internal-file-name = Lokal fil. Skydd gäller bara webbplatser.
site-protection-internal-sval-name = Sida i { -brand-short-name }. Skydd gäller bara webbplatser.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Ingen webbplats
site-protection-internal-extension-status = Ett tilläggs sida
site-protection-internal-extension-line = Från ett tillägg
site-protection-internal-file-title = Lokal fil
site-protection-internal-file-status = På den här enheten
site-protection-internal-file-line = En fil på den här enheten
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = En egen sida i { -brand-short-name }
site-protection-internal-sval-line = Inbyggd i { -brand-short-name }
site-protection-internal-well = Blockering och webbplatsreglage gäller inte egna sidor i { -brand-short-name }, lokala filer eller tillägg. Inget på den här sidan når nätverket om du inte ber om det.
site-protection-internal-well-other = Den här sidan har ingen webbadress, så blockering och webbplatsreglage gäller inte för sidan.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Skydd
# The line under the site's name.
site-protection-status-on = Skydd på
site-protection-status-off = Skydd av för den här webbplatsen
site-protection-status-not-loaded = Sidan laddades inte
# The button that goes back from a list or from the connection's details.
site-protection-back = Tillbaka
site-protection-footer-sync = Dina val synkroniseras till alla dina enheter.
site-protection-footer-private = Val som görs i privata fönster gäller tills du stänger fönstren och synkroniseras aldrig.
# A link to Settings' list of sites.
site-protection-manage-sites = Hantera webbplatser

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = På den här sidan
# The heading while protections are off for the site.
site-protection-rows-allowed = Tillåtet på den här sidan
site-protection-list-trackers = Blockerade spårare
site-protection-list-trackers-on = Blockerade spårare på { $site }
site-protection-list-ads = Blockerade annonser
site-protection-list-ads-on = Blockerade annonser på { $site }
site-protection-list-fingerprinting = Stoppad fingeravtrycksspårning
site-protection-list-fingerprinting-on = Stoppad fingeravtrycksspårning på { $site }
site-protection-list-allowed = Laddade spårare
site-protection-list-allowed-on = Laddade spårare på { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas gav falska svar
site-protection-false-fonts = Teckensnitt gav falska svar
site-protection-false-canvas-fonts = Canvas och teckensnitt gav falska svar
site-protection-list-empty = Inget på den här sidan just nu.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Övriga
# The button that copies a listed site's addresses.
site-protection-list-copy = Kopiera

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Val
site-protection-switches-site = Den här webbplatsen
site-protection-switches-note = Ändringar uppdaterar fliken
site-protection-main = Skydd
site-protection-main-site = Skydd för den här webbplatsen
site-protection-main-sub = Blockerar spårare och annonser och motverkar fingeravtrycksspårning.
site-protection-fp = Skydd mot fingeravtrycksspårning
site-protection-fp-sub = Stäng av för att låta webbplatsen läsa din enhets verkliga värden.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Slå på för att behålla fullt skydd på den här webbplatsen.
site-protection-fp-private-fix = Privata fönster använder alltid Mozillas korrigering på den här webbplatsen, så du kan inte slå på fullt skydd här.
site-protection-fp-private = Ett privat fönster kan inte stänga av enbart skyddet mot fingeravtrycksspårning. Stäng av alla skydd för den här webbplatsen i stället.
site-protection-compat = Mozillas korrigering försvagar skyddet på den här webbplatsen, så webbplatsen kan lättare känna igen din enhet.

## The connection's line in the protection panel

site-connection-line-secure = Säker anslutning
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Ditt säkerhetsprogram eller din IT-avdelning kan se den här webbplatsen
site-connection-line-blocked-parts = { -brand-short-name } blockerade osäkra delar av den här sidan
site-connection-line-associated = Öppnad från en annan sida
site-connection-line-http = Anslutningen är inte säker
site-connection-line-mixed = Delar av den här sidan är inte säkra
site-connection-line-exception = Certifikatundantag
site-connection-line-cert-error = Certifikatfel
site-connection-line-https-only-error = Anslutningen är inte säker
site-connection-line-dangerous = Farlig webbplats
site-connection-line-net-error = Inte ansluten
site-connection-line-local = Ingen anslutning att visa
site-connection-note-custom-root = Antivirusprogram och arbetsplatser kontrollerar ofta webbplatser på det här sättet.
site-connection-note-blocked-parts = Den här sidan försökte ladda vissa delar på ett sätt som andra kunde manipulera, så { -brand-short-name } blockerade de delarna. Om något på sidan inte fungerar är det troligen därför.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Den här anslutningen är inte privat
site-connection-card-http-body = Allt du skriver här, som lösenord eller kortnummer, kan läsas eller ändras av andra i nätverket.
site-connection-card-mixed-title = Delar av den här sidan är inte privata
site-connection-card-mixed-body = Vissa bilder eller medier på den här sidan laddas utan kryptering, så andra i nätverket kan se eller ändra dem.
site-connection-card-exception-title = Du har valt att lita på det här certifikatet
site-connection-card-exception-body = { -brand-short-name } kunde inte verifiera vem som driver den här webbplatsen.
site-connection-card-cert-error-title = { -brand-short-name } laddade inte den här sidan
site-connection-card-cert-error-body = { -brand-short-name } kunde inte verifiera den här webbplatsens certifikat. Någon kan utge sig för att vara webbplatsen.
site-connection-card-https-only-error-title = { -brand-short-name } laddade inte den här sidan
site-connection-card-https-only-error-body = Den här webbplatsen erbjuder ingen säker anslutning, och Endast HTTPS-läge är på.
site-connection-card-dangerous-title = { -brand-short-name } blockerade den här webbplatsen
site-connection-card-dangerous-body = Den här webbplatsen har rapporterats stjäla information eller installera skadlig programvara.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Säker anslutning
site-connection-view-secure-sub = Det här är { $site }, och det du skickar är krypterat.
site-connection-view-mixed-title = Delar av den här sidan är inte säkra
site-connection-view-mixed-sub = Sidan är krypterad, men vissa av sidans bilder eller medier är det inte.
site-connection-view-exception-title = Du litar på det här certifikatet
site-connection-view-exception-sub = { -brand-short-name } kunde inte verifiera certifikatet. Du har lagt till ett undantag för den här webbplatsen.
site-connection-view-http-title = Anslutningen är inte säker
site-connection-view-http-sub = { $site } använder inte HTTPS. Allt du skickar kan läsas i nätverket.
site-connection-view-cert-error-title = Certifikatfel
site-connection-view-cert-error-sub = { -brand-short-name } kunde inte verifiera den här webbplatsens certifikat och laddade därför inte sidan.
site-connection-view-https-only-error-title = Anslutningen är inte säker
site-connection-view-https-only-error-sub = { $site } har ingen säker version, så { -brand-short-name } öppnade inte webbplatsen.
site-connection-view-dangerous-title = Farlig webbplats
site-connection-view-dangerous-sub = Den här webbplatsen har rapporterats som skadlig, så { -brand-short-name } laddade den inte.
# Opens the page's details in a window of their own.
site-connection-more = Mer information
# Under "More information": the name of the window that opens.
site-connection-more-sub = Sidinfo

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Verifierad som
site-cert-not-verified = Inte verifierad
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (verifierad i EU)
site-cert-issued-by = Utfärdat av
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (självsignerat)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (installerat på den här enheten)
# The dates the certificate is good for.
site-cert-valid = Giltigt
site-cert-encryption = Kryptering
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Ingen
site-cert-remove-exception = Ta bort certifikatundantag
site-cert-remove-exception-hint = { -brand-short-name } varnar dig igen och slutar ladda den här webbplatsen.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Endast HTTPS på den här webbplatsen
site-https-only-note = Av eftersom du har gjort ett undantag. Slå på för att prova HTTPS först. Fliken uppdateras.
site-https-only-note-private = Av eftersom du har gjort ett undantag för den här webbplatsen. Ett privat fönster kan inte ta bort undantaget.
site-https-only-note-saved = Av för den här webbplatsen på alla enheter. Slå på för att se varningen igen. Fliken uppdateras.
site-https-only-open = Öppna webbplatsen
site-https-only-always-devices = Öppna alltid på alla dina enheter
site-https-only-always = Öppna alltid den här webbplatsen utan varning

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Den här webbplatsen har haft ett dataintrång
site-breach-meta-accounts = { $month } · { $accounts } konton
site-breach-body = Om du har ett konto här bör du byta kontots lösenord.
site-breach-body-exposed = Följande exponerades: { $classes }. Om du har ett konto här bör du byta kontots lösenord.
site-breach-source = Data från { $source }
site-breach-dismiss = Stäng

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Webbplatsinställningar
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Webbplatsinställningar. Den här webbplatsen har en Colorshift.
site-controls-remove-name = Ta bort från den här webbplatsen
site-controls-remove-count =
    { $count ->
        [one] Ta bort från den här webbplatsen ({ $count } regel tar bort element här)
       *[other] Ta bort från den här webbplatsen ({ $count } regler tar bort element här)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Ta bort från den här webbplatsen: på. Klicka för att avsluta.
site-controls-remove-off-private = Ta bort från den här webbplatsen (av i privata fönster)
site-controls-remove-off-no-site = Ta bort från den här webbplatsen (bara på webbplatser)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } bortklippta tills du uppdaterar)
site-controls-snip-on = Snip: på. Klicka för att avsluta.
site-controls-snip-off-no-site = Snip (bara på webbplatser)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (inte på den här sidan)
site-controls-markup-on = Markup: på. Klicka för att avsluta.
site-controls-colorshift-name = Colorshift för den här webbplatsen
site-controls-colorshift-off-private = Colorshift för den här webbplatsen (av i privata fönster)
site-controls-colorshift-off-no-site = Colorshift för den här webbplatsen (bara på webbplatser)
site-controls-clean-address-name = Kopiera ren adress

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video och ljud
site-controls-media-sharing-screen = Video och ljud: spelas upp. Du kan inte stoppa video och ljud medan den här sidan delar din skärm.
site-controls-media-using-device = Video och ljud: spelas upp. Du kan inte stoppa video och ljud medan den här sidan använder din kamera eller mikrofon.
site-controls-media-allowed-visit = Video och ljud: tillåtet för det här besöket. Klicka för att stoppa.
site-controls-media-allowed-always = Video och ljud: alltid tillåtet på den här webbplatsen. Klicka för att stoppa.
site-controls-media-allowed = Video och ljud: tillåtet. Klicka för att stoppa.
site-controls-media-asked =
    { $what ->
        [video] Video och ljud: den här sidan försökte spela upp en video. Klicka för att tillåta för det här besöket.
        [audio] Video och ljud: den här sidan försökte spela upp ljud. Klicka för att tillåta för det här besöket.
       *[media] Video och ljud: den här sidan försökte spela upp media. Klicka för att tillåta för det här besöket.
    }
site-controls-media-stopped-visit = Video och ljud: stoppat för det här besöket. Klicka för att tillåta för det här besöket.
site-controls-media-blocked-always = Video och ljud: aldrig tillåtet på den här webbplatsen. Klicka för att tillåta för det här besöket.
site-controls-media-blocked = Video och ljud: blockerat. Klicka för att tillåta för det här besöket.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } vill spela upp en video.
        [audio] { $host } vill spela upp ljud.
       *[media] { $host } vill spela upp media.
    }
site-media-ask-allow-visit = Tillåt för det här besöket
site-media-ask-allow-visit-accesskey = T
site-media-ask-block-visit = Tillåt inte för det här besöket
site-media-ask-block-visit-accesskey = i
site-media-ask-allow-always = Tillåt alltid
site-media-ask-allow-always-accesskey = a

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Skärm
site-kind-geo = Position
site-kind-xr = VR-headset
site-kind-serial = Seriell enhet
site-kind-desktop-notification = Aviseringar
site-kind-persistent-storage = Lagring
site-kind-storage-access = Kakor
# Stands for a kind that has no name of its own.
site-kind-other = Behörighet

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: används. Klicka för att stänga av.
site-controls-live-camera-muted = Kamera: avstängd. Klicka för att slå på.
site-controls-live-microphone = Mikrofon: används. Klicka för att stänga av.
site-controls-live-microphone-muted = Mikrofon: avstängd. Klicka för att slå på.
site-controls-live-screen = Du delar din skärm. Klicka för att sluta eller ändra.
site-controls-live-xr = VR-headset: används. Klicka för webbplatsinställningar.
site-controls-live-serial = Seriell enhet: används. Klicka för webbplatsinställningar.
site-controls-location-asking = Position: den här webbplatsen frågar. Frågan är öppen.
site-controls-location-waiting = Position: den här webbplatsen frågar. Klicka för att svara.
site-controls-location-live = Position: används. Klicka för att blockera position på den här webbplatsen och uppdatera sidan.
site-controls-location-blocked = Position: blockerad. Den här sidan försökte använda din position. Klicka för att tillåta position på den här webbplatsen och uppdatera sidan.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: den här webbplatsen frågar. Frågan är öppen.
site-controls-ask-waiting = { $name }: den här webbplatsen frågar. Klicka för att svara.
site-controls-ask-blocked = { $name }: blockerat på den här webbplatsen. Den här sidan försökte använda det. Klicka för webbplatsinställningar.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Webbplatsinställningar
# Under the site's name at the top of the menu.
site-menu-status = Webbplatsinställningar
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Uppdaterar fliken
# A button on a row that puts the row's button beside the address.
site-menu-pin = Fäst i adressfältet
site-menu-unpin = Lösgör från adressfältet
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Ett privat fönster kan inte ändra den här inställningen.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Används nu
site-menu-sharing-screen = Delar en skärm
site-menu-sharing-window = Delar ett fönster
site-menu-sharing-tab = Delar en flik
site-menu-stop = Sluta
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Sluta dela
site-menu-mute = Stäng av
site-menu-unmute = Slå på
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Stäng av kameran
site-menu-unmute-camera = Slå på kameran
site-menu-mute-microphone = Stäng av mikrofonen
site-menu-unmute-microphone = Slå på mikrofonen

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Ändra den här webbplatsens färger, tema och teckensnitt
site-menu-colorshift-off-private = Av i privata fönster, eftersom Colorshift sparar dina ändringar.
site-menu-address-heading = Adress
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Utan spårningsparametrarna
site-menu-clean-address-untracked = Inga spårningsparametrar som { -brand-short-name } känner till
site-menu-markup-heading = Markup
site-menu-markup-create = Starta Markup
site-menu-markup-exit = Avsluta Markup
site-menu-markup-sub = Markeringar, uppgifter och kommentarer på den här sidan
site-menu-markup-off = Markup fungerar inte på den här sidan

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Element
site-menu-remove-label = Ta bort från den här webbplatsen…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Ta bort ett element…
site-menu-remove-sub = Varje gång du besöker webbplatsen
site-menu-remove-off-private = Av i privata fönster, eftersom en regel sparas när ett element tas bort.
site-menu-snip-label = Snip…
site-menu-snip-sub = Tills du uppdaterar

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Borttagningsregler för den här webbplatsen
site-rules-label-scope = Borttagningsregler för { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Se alla { $count } i Inställningar
site-rules-manage = Hantera i Inställningar
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Tar inte bort något på den här sidan just nu
        [one] Tar bort { $count } element på den här sidan
       *[other] Tar bort { $count } element på den här sidan
    }
site-rule-stops-download = Stoppar en nedladdning på den här webbplatsen
site-rule-turned-off-on = Avstängd på { $host }
site-rule-set-for-site = Inställd för hela webbplatsen
site-rule-set-for-scope = Inställd för { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Ta bort den här regeln
site-rule-delete-named = Ta bort den här regeln: { $rule }
site-rule-delete-or-turn-on = Ta bort den här regeln eller slå på den igen
site-rule-delete-or-turn-on-named = Ta bort den här regeln eller slå på den igen: { $rule }
site-rule-delete-or-turn-off = Ta bort eller stäng av den här regeln
site-rule-delete-or-turn-off-named = Ta bort eller stäng av den här regeln: { $rule }
site-rule-delete-for-site = Ta bort regeln för hela webbplatsen
site-rule-delete-for-scope = Ta bort regeln för { $scope }
site-rule-turn-on-for = Slå på regeln igen för { $host }
site-rule-turn-off-on = Stäng av regeln på { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video och ljud
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video och ljud på den här webbplatsen
site-menu-media-label-scope = Video och ljud på { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript på den här webbplatsen
site-menu-javascript-label-scope = JavaScript på { $scope }
site-menu-javascript-on = JavaScript är på
site-menu-javascript-off = JavaScript är av
site-menu-javascript-note = Vissa webbplatser slutar fungera när JavaScript stängs av.
site-menu-javascript-private = Ett privat fönster kan inte ändra den här inställningen.
site-menu-links-heading = Länkar
site-menu-keep-links = Behåll länkar i den här fliken
site-menu-keep-links-note = Länkar mellan sidor på { $scope } kan inte öppna en ny flik eller ett nytt fönster.
site-menu-compatibility-heading = Kompatibilitet
site-menu-identify-as-chrome = Identifiera som Chrome
site-menu-identify-as-chrome-note = Talar om för den här webbplatsen att du använder Chrome. Vissa webbplatser blockerar andra webbläsare eller fungerar dåligt i dem.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Återställ
site-menu-zoom-percent = { $percent }%

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Behörigheter
site-menu-permissions-scope = De här behörigheterna gäller bara { $host }.
site-menu-storage-grants-heading = Inbäddade webbplatser som kan hålla dig inloggad på den här webbplatsen
# The permission to open one kind of link in another app.
site-permission-open-links = Öppna { $type }-länkar
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Rensa { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Används
site-permission-allowed-visit = Tillåtet för det här besöket
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } blockerade på den här sidan

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Rensa kakor och webbplatsdata
site-menu-clear-data-title = Rensa kakor och webbplatsdata för { $site }?
site-menu-clear-data-body = Du loggas ut från den här webbplatsen och fliken uppdateras.
site-menu-clear-data-cancel = Avbryt
site-menu-clear-data-go = Rensa och uppdatera

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Bara den här adressen
site-scope-wide-sub = Hela webbplatsen

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Allt som inte är inställt för { $name } följer hela webbplatsen.
site-scope-follows-host = Allt som inte är inställt för port { $port } följer { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Inställningarna för { $name } gäller alla adresser under { $name }. Allt som inte är inställt för { $name } följer hela webbplatsen.
site-scope-covers-port = Inställningarna för { $name } gäller bara port { $port }. Allt som inte är inställt för port { $port } följer { $host }.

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
        [one] { $host } behåller sitt eget val för { $list }.
       *[other] { $host } behåller sina egna val för { $list }.
    }
site-scope-kind-style = Colorshift
site-scope-kind-fingerprinting = fingeravtrycksspårning
site-scope-kind-protections = skydd
site-scope-kind-javascript = JavaScript
site-scope-kind-links = länkar
site-scope-kind-identify-as-chrome = Identifiera som Chrome
site-scope-kind-media = video och ljud

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Tillåt
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Tillåt för sessionen
site-permission-block = Blockera
site-permission-ask = Fråga
# The permission that lets a site offer to install an extension.
site-permission-install = Installera tillägg

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Kan installera tillägg
site-permission-install-blocked = Kan inte installera tillägg
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: tillåtet
        [session] { $label }: tillåtet för sessionen
        [ask] { $label }: fråga alltid
       *[blocked] { $label }: blockerat
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } på { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (standard)

## Whether a site may play video and audio by itself

site-media-allow = Tillåt alltid
site-media-ask = Fråga först
site-media-block = Neka alltid

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift för den här webbplatsen…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Låter dig ändra webbplatsens utseende och känsla. Ändringarna synkroniseras till alla dina enheter.
site-style-close = Stäng
site-style-reset = Återställ
site-style-cancel = Avbryt
site-style-save = Spara
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Den här webbplatsen har en Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Färg
site-style-wheel-line = Dra den stora pricken för att tona sidan. Ju längre från mitten pricken är, desto starkare blir toningen.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Ljusa färger
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Mörka färger
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Röd, styrka { $strength } procent
        [orange] Orange, styrka { $strength } procent
        [yellow] Gul, styrka { $strength } procent
        [green] Grön, styrka { $strength } procent
        [teal] Blågrön, styrka { $strength } procent
        [blue] Blå, styrka { $strength } procent
        [purple] Lila, styrka { $strength } procent
       *[pink] Rosa, styrka { $strength } procent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Röd
        [orange] Orange
        [yellow] Gul
        [green] Grön
        [teal] Blågrön
        [blue] Blå
        [purple] Lila
       *[pink] Rosa
    }
site-style-tint-none = Ingen toning
site-style-contrast = Kontrast
site-style-brightness = Ljusstyrka
site-style-saturation = Mättnad
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Ingen ändring
site-style-adjustment-more = { $percent } procent mer
site-style-adjustment-less = { $percent } procent mindre

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Tema
site-style-theme-auto = Automatiskt
site-style-theme-light = Ljust
site-style-theme-dark = Mörkt
site-style-font = Teckensnitt
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Teckensnitt: { $font }
# The page's own font.
site-style-font-original = Original
site-style-font-system = System
site-style-font-serif = Serif
site-style-font-mono = Fast bredd
# A font that is easy to read.
site-style-font-readable = Lättläst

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
        [red] Röd toning
        [orange] Orange toning
        [yellow] Gul toning
        [green] Grön toning
        [teal] Blågrön toning
        [blue] Blå toning
        [purple] Lila toning
       *[pink] Rosa toning
    }
site-style-summary-contrast-first = Kontrast { $value }
site-style-summary-contrast = kontrast { $value }
site-style-summary-brightness-first = Ljusstyrka { $value }
site-style-summary-brightness = ljusstyrka { $value }
site-style-summary-saturation-first = Mättnad { $value }
site-style-summary-saturation = mättnad { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Ljust tema
       *[dark] Mörkt tema
    }
site-style-summary-theme =
    { $theme ->
        [light] ljust tema
       *[dark] mörkt tema
    }
site-style-summary-font-first =
    { $font ->
        [system] Systemteckensnitt
        [serif] Serifteckensnitt
        [mono] Teckensnitt med fast bredd
       *[readable] Lättläst teckensnitt
    }
site-style-summary-font =
    { $font ->
        [system] systemteckensnitt
        [serif] serifteckensnitt
        [mono] teckensnitt med fast bredd
       *[readable] lättläst teckensnitt
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Klicka på det du vill ta bort
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Välj
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Ta bort { $element }
site-picker-snip-title = Klicka på det du vill klippa bort
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Klipp bort
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Klipp bort { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Bild
site-picker-element-link = Länk
site-picker-element-frame = Ram
site-picker-element-video = Video
site-picker-element-audio = Ljud
site-picker-element-sidebar = Sidofält
site-picker-element-navigation = Navigering
site-picker-element-header = Sidhuvud
site-picker-element-footer = Sidfot
site-picker-element-section = Avsnitt
site-picker-element-button = Knapp
site-picker-element-dialog = Dialogruta
# Any other element.
site-picker-element-box = Ruta

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Ta bort från den här webbplatsen
# The card's title, and the button that saves the rule.
site-picker-remove-from = Ta bort från { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Ta bort från
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Hur mycket som ska tas bort
site-picker-count =
    { $count ->
        [one] Tar bort { $count } element på den här sidan
       *[other] Tar bort { $count } element på den här sidan
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Stoppa nedladdningen också
site-picker-download-sub-image = Bilden laddas inte alls på den här webbplatsen.
site-picker-download-sub-frame = Ramen laddas inte alls på den här webbplatsen.
site-picker-download-sub-video = Videon laddas inte alls på den här webbplatsen.
site-picker-download-sub-audio = Ljudet laddas inte alls på den här webbplatsen.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Sparas i Mina filter. Synkroniseras till dina enheter.
site-picker-cancel = Avbryt
site-picker-remove = Ta bort

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Borttaget från { $site }
site-picker-snipped = Bortklippt. Uppdatera sidan för att få tillbaka elementet.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Ta bort från den här webbplatsen är av här.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Glöm { $site }?
# The list of parts follows.
site-forget-body = I alla Workspaces rensas det här:
# The button that forgets the site.
site-forget-ok = Glöm { $site }
site-forget-cancel = Avbryt
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = På alla enheter
# The heading over the parts kept on this device alone.
site-forget-on-this-device = På den här enheten
site-forget-foot = { -brand-short-name } tar bort de synkroniserade delarna från dina andra enheter också. Du kan inte ångra att du glömmer { $site }.
site-forget-foot-unsynced = { -brand-short-name } tar bort de synkroniserade delarna från dina andra enheter också. Du kan inte ångra att du glömmer { $site }. En del av historiken för { $site } kan finnas kvar på dina andra enheter.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Inställningar för den här webbplatsen
site-forget-part-exceptions = Undantag från skydd mot fingeravtrycksspårning
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Regler för borttagna element
site-forget-part-favorites = Favoriter och pins
site-forget-part-archive = Arkiverade flikar
site-forget-part-history = Historik
site-forget-part-downloads = Nedladdningar
site-forget-part-data = Kakor och webbplatsdata
site-forget-part-caches = Cacheminnen
site-forget-part-permissions = Behörigheter
site-forget-part-cert-exceptions = Certifikatundantag
# The settings saved for single addresses of the site.
site-forget-part-hosts = Inställningar för adresser på { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } besök
       *[other] { $count } besök
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } adress
       *[other] { $count } adresser
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Bara kakor
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Räknar…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] En del av { $site } glömdes inte
        [2] Två delar av { $site } glömdes inte
        [3] Tre delar av { $site } glömdes inte
        [4] Fyra delar av { $site } glömdes inte
        [5] Fem delar av { $site } glömdes inte
        [6] Sex delar av { $site } glömdes inte
        [7] Sju delar av { $site } glömdes inte
        [8] Åtta delar av { $site } glömdes inte
        [9] Nio delar av { $site } glömdes inte
        [10] Tio delar av { $site } glömdes inte
       *[other] { $count } delar av { $site } glömdes inte
    }
site-forget-failed-reason = { -brand-short-name } kunde inte skriva till disken.
site-forget-try-again = Försök igen

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafik
site-fp-canvas-noise-label = Canvas-brus
site-fp-canvas-noise-note = Lägger till svagt brus i bilder som webbplatser läser tillbaka från en canvas. Bildredigerare kan visa små färgskiftningar.
site-fp-webgl-bucket-label = Gruppering av WebGL-leverantör
site-fp-webgl-bucket-note = Rapporterar ditt grafikkort som en vanlig familj. Vissa spel kan välja lägre kvalitet.
site-fp-webgpu-flag-label = Reservflaggan för WebGPU dold
site-fp-webgpu-flag-note = Döljer om WebGPU körs i programvara. Webbplatser kan försöka använda grafik som din enhet inte kan köra snabbt.
site-fp-webgpu-timestamps-label = Tidsstämpelfrågor i WebGPU dolda
site-fp-webgpu-timestamps-note = Döljer exakt GPU-tidtagning. Verktyg för GPU-profilering förlorar exakta tider.
site-fp-canvas-3p-label = Canvas-läsningar från tredje part blockerade
site-fp-canvas-3p-note = Inbäddade ramar kan inte läsa canvas-bilder. Inbäddade kartor, captcha eller redigerare kan sluta fungera.
site-fp-webgl-fixed-label = Fasta WebGL-strängar
site-fp-webgl-fixed-note = Alla installationer av { -brand-short-name } rapporterar samma grafiksträngar. 3D-webbplatser kan välja fel shaders eller vägra köra.
site-fp-gl-limits-label = Begränsade gränsvärden för WebGL och WebGPU
site-fp-gl-limits-note = Rapporterar vanliga grafikgränser. Krävande 3D-webbplatser kan sänka detaljnivån eller sluta fungera.
site-fp-gl-noise-label = Brus vid WebGL-avläsning
site-fp-gl-noise-note = Lägger till brus i pixlar som läses tillbaka från WebGL. Skärmdumpar från 3D-verktyg kan se gryniga ut.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Teckensnitt och text
site-fp-lang-fonts-label = Bara språkpaketens teckensnitt
site-fp-lang-fonts-note = Webbplatser ser bara teckensnitt som följer med dina systemspråk. Teckensnitt som du har installerat syns inte.
site-fp-math-label = Standardiserade Math-resultat
site-fp-math-note = Math-funktioner ger samma resultat på alla enheter. Vetenskapliga verktyg kan skilja sig i sista siffran.
site-fp-emoji-label = Medföljande emoji-teckensnitt
site-fp-emoji-note = Emoji använder ett eget teckensnitt från { -brand-short-name }, samma på alla enheter. Emoji ser annorlunda ut än i ditt system, och de nyaste kan visas i systemets stil.
site-fp-generics-label = Begränsade generiska teckensnitt
site-fp-generics-note = Serif, sans-serif och monospace kopplas till fasta teckensnitt. Sidor kan se enklare ut än det var tänkt.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Utseende
site-fp-accent-label = Systemets accentfärg dold
site-fp-accent-note = Webbplatser får en standardaccentfärg. Formulärkontroller matchar inte din systemfärg.
site-fp-a11y-hidden-label = Minskad genomskinlighet och inverterade färger dolda
site-fp-a11y-hidden-note = Webbplatser kan inte se att de här systeminställningarna är på, så webbplatser anpassar sig inte efter inställningarna.
site-fp-srgb-label = sRGB och standardomfång
site-fp-srgb-note = Rapporterar en standardskärm. HDR-bilder och bilder med brett färgomfång visas i standardfärg.
site-fp-sys-colours-label = Ersatta systemfärger
site-fp-sys-colours-note = Webbplatser får standardsystemfärger. Vissa kontroller kan avvika från temat.
site-fp-motion-label = Minskad rörelse och kontrast dolda
site-fp-motion-note = Webbplatser kan inte se att du har bett om minskad rörelse eller mer kontrast. Om du är beroende av minskad rörelse eller mer kontrast bör du låta det här vara av, eftersom webbplatser inte följer någon av inställningarna.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Skärm och fönster
site-fp-size-label = Skärmstorlek grupperad
site-fp-size-note = Rapporterar din skärm som en vanlig storlek som är lika med eller större än den verkliga. Popup-fönster kan öppnas en aning fel placerade.
site-fp-avail-label = Tillgänglig skärm
site-fp-avail-note = Rapporterar den tillgängliga skärmen som hela skärmen. Popup-fönster kan öppnas en aning fel placerade.
site-fp-outer-label = Yttre fönsterstorlek
site-fp-outer-note = Rapporterar fönstret som sidan plus ett standardverktygsfält. Popup-fönster som anpassas efter fönstret kan hamna en aning fel.
site-fp-pos-label = Fönsterposition 0,0
site-fp-pos-note = Webbplatser ser fönstret uppe till vänster. Popup-fönster som placeras bredvid fönstret kan hamna någon annanstans.
site-fp-depth-label = Färgdjup
site-fp-depth-note = Rapporterar det färgdjup som de flesta skärmar på ditt system rapporterar. Inga kända problem.
site-fp-size-tight-label = Snävare skärmgrupper
site-fp-size-tight-note = Rapporterar din skärm som en av några få mycket vanliga storlekar som är lika med eller större än den verkliga. Popup-fönster kan öppnas ännu mer fel placerade.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Lägger till marginaler så att sidan får en vanlig storlek. Du ser kanter runt sidor.
site-fp-dpr-label = Fast pixelförhållande
site-fp-dpr-note = Rapporterar en skärmskala på 2 vid normal zoom. Text och bilder kan se en aning oskarpa ut.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Ljud, video och media
site-fp-audio-noise-label = Ljudbrus
site-fp-audio-noise-note = Lägger till en ohörbar ändring i ljud som webbplatser analyserar eller renderar offline. Ljudverktyg kan mäta nivåer en aning för lågt.
site-fp-voices-label = Bara systemets standardröster
site-fp-voices-note = Uppläsning använder systemets egna röster för ditt språk. Röster som du har lagt till, eller röster för andra språk, erbjuds inte.
site-fp-vstats-label = Statistik om videobildrutor
site-fp-vstats-note = Döljer antalet tappade bildrutor. Strömningstjänster kan välja kvalitet sämre.
site-fp-merr-label = Feltext för media
site-fp-merr-note = Mediefel ger allmänna meddelanden. Spelare kan visa mindre hjälpsamma fel.
site-fp-captions-label = Laddning av undertexter
site-fp-captions-note = Undertextfiler laddas som annat sidinnehåll. Undertexter i vissa spelare kanske inte visas.
site-fp-devices-label = Konstant enhetslista före behörighet
site-fp-devices-note = Webbplatser ser en kamera och en mikrofon tills du tillåter den typen av enhet. Enhetsväljare visar hela listan för en typ först när du har tillåtit den.
site-fp-hwdec-label = Normaliserad hårdvaruavkodning och DRM
site-fp-hwdec-note = Rapporterar standardvideoavkodning och döljer hårdvaru-DRM. Strömningstjänster kan välja lägre kvalitet eller upplösning.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Språk och region
site-fp-all-languages-label = Berätta för webbplatser om alla dina språk
site-fp-all-languages-note = Låter webbplatser erbjuda dina andra språk och gör dig lättare att spåra. När det här är av ser webbplatser bara ditt första språk.
site-fp-tz-label = Förfalskad tidszon
site-fp-tz-note = Rapporterar din tidszon som UTC. Kalendrar och bokningssajter kan visa fel tider.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hårdvara och enheter
site-fp-real-cores-label = Rapportera det verkliga antalet processorkärnor
site-fp-real-cores-note = Tunga webbappar kan gå snabbare, och du blir lättare att spåra. När det här är av ser varje webbplats ett eget antal, mellan hälften av dina kärnor och alla dina kärnor.
site-fp-touch-label = Pekpunkter sammanslagna
site-fp-touch-note = Rapporterar pekstöd som ja eller nej. Inga kända problem.
site-fp-radius-label = Pekradie och tryck nollställda
site-fp-radius-note = Döljer fingerstorlek och tryck. Ritappar förlorar tryckkänslighet vid pekning.
site-fp-pdf-label = Flagga för PDF-visare
site-fp-pdf-note = Webbplatser ser alltid en inbyggd PDF-visare. Inga kända problem.
site-fp-gp-id-label = Generiska id:n för spelkontroller
site-fp-gp-id-note = Standardspelkontroller rapporterar ett generiskt namn. Ett spel kanske inte visar din kontrolls namn.
site-fp-perm-states-label = Behörighetstillstånd
site-fp-perm-states-note = Behörigheter som du blockerar för alla webbplatser ser ut som om ingen har frågat än. En webbplats kan be om en behörighet som du blockerar överallt.
site-fp-gp-block-label = Spelkontroller blockerade
site-fp-gp-block-note = Webbplatser kan inte använda spelkontroller. Webbläsarspel ser inte din kontroll.
site-fp-pen-label = Penntryck och lutning normaliserade
site-fp-pen-note = Pennor rapporterar fast tryck och lutning. Ritappar förlorar penntrycket.
site-fp-kb-label = Förfalskad tangentbordslayout
site-fp-kb-note = Rapporterar en standardlayout för tangentbordet. Spel och genvägar kan visa fel tangenter.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Tidtagning
site-fp-timers-label = Grövre timers
site-fp-timers-note = Avrundar timers grövre. Animationer, spel och prestandatester kan hacka.
site-fp-fps-label = Tak på 60 Hz för bildrutor
site-fp-fps-note = Begränsar animationer till 60 bildrutor per sekund. Skärmar med hög uppdateringsfrekvens ser mindre mjuka ut.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Nätverk
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (samtal i webbläsaren)
site-fp-webrtc-on-label = Tillåt samtal
site-fp-webrtc-on-note = Samtal och videochatt fungerar. Webbplatser ser inte din lokala nätverksadress.
site-fp-webrtc-proxy-label = Bara via din proxy
site-fp-webrtc-proxy-note = Samtal ansluts bara via din proxy, och bara när tjänsten erbjuder ett relä som går att nå via proxyn. Utan proxy ansluts inga samtal.
site-fp-webrtc-off-label = Blockera
site-fp-webrtc-off-note = Webbplatser kan inte använda WebRTC. Samtal och videochatt i webbläsaren fungerar inte.
site-fp-rtc-proxy-label = WebRTC kringgår aldrig en proxy
site-fp-rtc-proxy-note = Samtal går också via din proxy. Samtal kan anslutas långsammare bakom en proxy.
site-fp-partition-label = Proxyanslutningar uppdelade per webbplats
site-fp-partition-note = Varje webbplats får sina egna proxyanslutningar. Sidor kan laddas en aning långsammare.
site-fp-prefetch-label = Förhämtning av
site-fp-prefetch-note = { -brand-short-name } laddar inte länkar innan du klickar på dem. Sidor kan öppnas ett ögonblick senare.
site-fp-encrypted-dns-label = Krypterad DNS
site-fp-encrypted-dns-note = { -brand-short-name } slår upp webbplatser via en krypterad resolver. Filter i routern slutar fungera, och det gör även ett namn i ditt hem- eller jobbnätverk tills du lägger till namnet i Säker DNS › Interna namn.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Integritetssignaler
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Säger åt webbplatser att inte sälja eller dela dina data. På vissa håll kräver lagen att webbplatser respekterar begäran.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Ber webbplatser att inte spåra dig. Inget kräver att webbplatser respekterar begäran, och få gör det.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Kompatibilitet
site-fp-moz-compat-label = Mozillas kompatibilitetskorrigeringar
site-fp-moz-compat-note = Försvagar skyddet på Googles och Bings webbplatser, enligt en lista som Mozilla publicerar. Det kan förbättra funktionen på de webbplatserna, men de kan också lättare känna igen din enhet.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Webbplatsen läser canvas- och WebGL-bilder utan brus.
site-fp-exception-fonts-label = Installerade teckensnitt
site-fp-exception-fonts-note = Webbplatsen ser teckensnitt som du har installerat.
site-fp-exception-voices-label = Alla talröster
site-fp-exception-voices-note = Webbplatsen kan läsa upp med alla röster på ditt system.
site-fp-exception-languages-label = Alla dina språk
site-fp-exception-languages-note = Webbplatsen ser alla språk som du har ställt in.
site-fp-exception-gpu-timing-label = Tidsstämpelfrågor i WebGPU
site-fp-exception-gpu-timing-note = Webbplatsen kan mäta GPU-arbete exakt.
site-fp-exception-audio-label = Standardljudhårdvara
site-fp-exception-audio-note = Webbplatsen ser en standardiserad samplingsfrekvens, utfördröjning och kanalantal.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Undantag från skyddet mot fingeravtrycksspårning fungerar bara för namngivna webbplatser, inte för en adress som den här.
