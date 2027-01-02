# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Nezabezpečeno
site-protection-label-dangerous = Nebezpečný web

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

site-protection-name-on = Ochrana zapnutá
site-protection-name-off = Ochrana je pro tento web vypnutá
site-protection-name-trackers =
    Ochrana: { $trackers ->
        [one] zablokován { $trackers } sledovací prvek
        [few] zablokovány { $trackers } sledovací prvky
        [many] zablokováno { $trackers } sledovacího prvku
       *[other] zablokováno { $trackers } sledovacích prvků
    }
site-protection-name-ads =
    Ochrana: { $ads ->
        [one] zablokována { $ads } reklama
        [few] zablokovány { $ads } reklamy
        [many] zablokováno { $ads } reklamy
       *[other] zablokováno { $ads } reklam
    }
site-protection-name-trackers-ads =
    Ochrana: { $trackers ->
        [one] zablokován { $trackers } sledovací prvek
        [few] zablokovány { $trackers } sledovací prvky
        [many] zablokováno { $trackers } sledovacího prvku
       *[other] zablokováno { $trackers } sledovacích prvků
    } a { $ads ->
        [one] zablokována { $ads } reklama
        [few] zablokovány { $ads } reklamy
        [many] zablokováno { $ads } reklamy
       *[other] zablokováno { $ads } reklam
    }
site-protection-name-fingerprinters =
    Ochrana: { $fingerprinters ->
        [one] zmařen { $fingerprinters } pokus o otisk prohlížeče
        [few] zmařeny { $fingerprinters } pokusy o otisk prohlížeče
        [many] zmařeno { $fingerprinters } pokusu o otisk prohlížeče
       *[other] zmařeno { $fingerprinters } pokusů o otisk prohlížeče
    }
site-protection-name-trackers-fingerprinters =
    Ochrana: { $trackers ->
        [one] zablokován { $trackers } sledovací prvek
        [few] zablokovány { $trackers } sledovací prvky
        [many] zablokováno { $trackers } sledovacího prvku
       *[other] zablokováno { $trackers } sledovacích prvků
    }, { $fingerprinters ->
        [one] zmařen { $fingerprinters } pokus o otisk prohlížeče
        [few] zmařeny { $fingerprinters } pokusy o otisk prohlížeče
        [many] zmařeno { $fingerprinters } pokusu o otisk prohlížeče
       *[other] zmařeno { $fingerprinters } pokusů o otisk prohlížeče
    }
site-protection-name-ads-fingerprinters =
    Ochrana: { $ads ->
        [one] zablokována { $ads } reklama
        [few] zablokovány { $ads } reklamy
        [many] zablokováno { $ads } reklamy
       *[other] zablokováno { $ads } reklam
    }, { $fingerprinters ->
        [one] zmařen { $fingerprinters } pokus o otisk prohlížeče
        [few] zmařeny { $fingerprinters } pokusy o otisk prohlížeče
        [many] zmařeno { $fingerprinters } pokusu o otisk prohlížeče
       *[other] zmařeno { $fingerprinters } pokusů o otisk prohlížeče
    }
site-protection-name-trackers-ads-fingerprinters =
    Ochrana: { $trackers ->
        [one] zablokován { $trackers } sledovací prvek
        [few] zablokovány { $trackers } sledovací prvky
        [many] zablokováno { $trackers } sledovacího prvku
       *[other] zablokováno { $trackers } sledovacích prvků
    } a { $ads ->
        [one] zablokována { $ads } reklama
        [few] zablokovány { $ads } reklamy
        [many] zablokováno { $ads } reklamy
       *[other] zablokováno { $ads } reklam
    }, { $fingerprinters ->
        [one] zmařen { $fingerprinters } pokus o otisk prohlížeče
        [few] zmařeny { $fingerprinters } pokusy o otisk prohlížeče
        [many] zmařeno { $fingerprinters } pokusu o otisk prohlížeče
       *[other] zmařeno { $fingerprinters } pokusů o otisk prohlížeče
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Spojení není zabezpečené. { $protections }
site-protection-name-mixed = Části této stránky nejsou zabezpečené. { $protections }
site-protection-name-exception = Certifikátu tohoto webu důvěřujete. Aplikace { -brand-short-name } certifikát nemohla ověřit. { $protections }
site-protection-name-dangerous = Nebezpečný web. Aplikace { -brand-short-name } tento web zablokovala.
site-protection-name-cert-error = Chyba certifikátu. Aplikace { -brand-short-name } stránku nenačetla.
site-protection-name-https-only-error = Spojení není zabezpečené. Aplikace { -brand-short-name } stránku nenačetla.
site-protection-name-net-error = Stránka nebyla načtena.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Únik dat, { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Ochrana platí jen pro webové stránky.
site-protection-internal-extension-name = { $extension }, stránka rozšíření. Ochrana platí jen pro webové stránky.
site-protection-internal-file-name = Místní soubor. Ochrana platí jen pro webové stránky.
site-protection-internal-sval-name = Stránka aplikace { -brand-short-name }. Ochrana platí jen pro webové stránky.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Není webová stránka
site-protection-internal-extension-status = Stránka rozšíření
site-protection-internal-extension-line = Z rozšíření
site-protection-internal-file-title = Místní soubor
site-protection-internal-file-status = Na tomto zařízení
site-protection-internal-file-line = Soubor na tomto zařízení
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Vlastní stránka aplikace { -brand-short-name }
site-protection-internal-sval-line = Součást aplikace { -brand-short-name }
site-protection-internal-well = Blokování a ovládání webu neplatí pro vlastní stránky aplikace { -brand-short-name }, místní soubory ani rozšíření. Nic na této stránce se nedostane do sítě, pokud o to sami nepožádáte.
site-protection-internal-well-other = Tato stránka nemá webovou adresu, takže pro ni blokování a ovládání webu neplatí.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Ochrana
# The line under the site's name.
site-protection-status-on = Ochrana zapnutá
site-protection-status-off = Ochrana je pro tento web vypnutá
site-protection-status-not-loaded = Stránka nebyla načtena
# The button that goes back from a list or from the connection's details.
site-protection-back = Zpět
site-protection-footer-sync = Vaše nastavení se synchronizuje na všechna vaše zařízení.
site-protection-footer-private = Nastavení provedená v anonymních oknech platí, dokud okna nezavřete, a nikdy se nesynchronizují.
# A link to Settings' list of sites.
site-protection-manage-sites = Spravovat weby

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Na této stránce
# The heading while protections are off for the site.
site-protection-rows-allowed = Povoleno na této stránce
site-protection-list-trackers = Zablokované sledovací prvky
site-protection-list-trackers-on = Sledovací prvky zablokované na { $site }
site-protection-list-ads = Zablokované reklamy
site-protection-list-ads-on = Reklamy zablokované na { $site }
site-protection-list-fingerprinting = Zmařené pokusy o otisk prohlížeče
site-protection-list-fingerprinting-on = Pokusy o otisk prohlížeče zmařené na { $site }
site-protection-list-allowed = Načtené sledovací prvky
site-protection-list-allowed-on = Sledovací prvky načtené na { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas dával nepravdivé odpovědi
site-protection-false-fonts = Písma dávala nepravdivé odpovědi
site-protection-false-canvas-fonts = Canvas a písma dávaly nepravdivé odpovědi
site-protection-list-empty = Na této stránce teď nic není.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Ostatní
# The button that copies a listed site's addresses.
site-protection-list-copy = Kopírovat

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Nastavení
site-protection-switches-site = Tento web
site-protection-switches-note = Změny znovu načtou panel
site-protection-main = Ochrana
site-protection-main-site = Ochrana pro tento web
site-protection-main-sub = Blokuje sledovací prvky a reklamy a brání vytváření otisku prohlížeče.
site-protection-fp = Ochrana před vytvářením otisku prohlížeče
site-protection-fp-sub = Vypněte, pokud má web číst skutečné hodnoty vašeho zařízení.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Zapněte, pokud chcete na tomto webu zachovat plnou ochranu.
site-protection-fp-private-fix = Anonymní okna na tomto webu vždy používají opravu od Mozilly, takže tady plnou ochranu zapnout nemůžete.
site-protection-fp-private = Anonymní okno nemůže samo vypnout ochranu před vytvářením otisku prohlížeče. Vypněte místo toho pro tento web veškerou ochranu.
site-protection-compat = Oprava od Mozilly na tomto webu ochranu oslabuje, takže web může vaše zařízení snáz rozpoznat.

## The connection's line in the protection panel

site-connection-line-secure = Spojení je zabezpečené
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Tento web vidí váš bezpečnostní software nebo IT oddělení
site-connection-line-blocked-parts = Aplikace { -brand-short-name } zablokovala nebezpečné části této stránky
site-connection-line-associated = Otevřeno z jiné stránky
site-connection-line-http = Spojení není zabezpečené
site-connection-line-mixed = Části této stránky nejsou zabezpečené
site-connection-line-exception = Výjimka pro certifikát
site-connection-line-cert-error = Chyba certifikátu
site-connection-line-https-only-error = Spojení není zabezpečené
site-connection-line-dangerous = Nebezpečný web
site-connection-line-net-error = Nepřipojeno
site-connection-line-local = Žádné spojení k zobrazení
site-connection-note-custom-root = Antivirový software a zaměstnavatelé takto weby často kontrolují.
site-connection-note-blocked-parts = Tato stránka se pokusila načíst některé části způsobem, který by jiným umožnil do nich zasáhnout, a proto je aplikace { -brand-short-name } zablokovala. Pokud něco na stránce nefunguje, je to nejspíš tím.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Toto spojení není soukromé
site-connection-card-http-body = Cokoli, co tady napíšete, například hesla nebo čísla karet, mohou ostatní v síti přečíst nebo změnit.
site-connection-card-mixed-title = Části této stránky nejsou soukromé
site-connection-card-mixed-body = Některé obrázky nebo média na této stránce se načítají bez šifrování, takže je ostatní v síti mohou vidět nebo změnit.
site-connection-card-exception-title = Rozhodli jste se tomuto certifikátu důvěřovat
site-connection-card-exception-body = Nepodařilo se ověřit, kdo tento web provozuje.
site-connection-card-cert-error-title = Aplikace { -brand-short-name } tuto stránku nenačetla
site-connection-card-cert-error-body = Certifikát tohoto webu se nepodařilo ověřit. Někdo se možná za tento web vydává.
site-connection-card-https-only-error-title = Aplikace { -brand-short-name } tuto stránku nenačetla
site-connection-card-https-only-error-body = Tento web nenabízí zabezpečené spojení a je zapnutý režim „pouze HTTPS“.
site-connection-card-dangerous-title = Aplikace { -brand-short-name } tento web zablokovala
site-connection-card-dangerous-body = Tento web byl nahlášen jako web, který krade údaje nebo instaluje škodlivý software.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Spojení je zabezpečené
site-connection-view-secure-sub = Toto je { $site } a to, co odesíláte, je šifrované.
site-connection-view-mixed-title = Části této stránky nejsou zabezpečené
site-connection-view-mixed-sub = Stránka je šifrovaná, ale některé její obrázky nebo média ne.
site-connection-view-exception-title = Tomuto certifikátu důvěřujete
site-connection-view-exception-sub = Certifikát se nepodařilo ověřit. Pro tento web jste přidali výjimku.
site-connection-view-http-title = Spojení není zabezpečené
site-connection-view-http-sub = Web { $site } nepoužívá HTTPS. Cokoli, co odešlete, lze v síti přečíst.
site-connection-view-cert-error-title = Chyba certifikátu
site-connection-view-cert-error-sub = Certifikát tohoto webu se nepodařilo ověřit, takže aplikace { -brand-short-name } stránku nenačetla.
site-connection-view-https-only-error-title = Spojení není zabezpečené
site-connection-view-https-only-error-sub = Web { $site } nemá zabezpečenou verzi, takže ho aplikace { -brand-short-name } neotevřela.
site-connection-view-dangerous-title = Nebezpečný web
site-connection-view-dangerous-sub = Tento web byl nahlášen jako škodlivý, takže ho aplikace { -brand-short-name } nenačetla.
# Opens the page's details in a window of their own.
site-connection-more = Další informace
# Under "More information": the name of the window that opens.
site-connection-more-sub = Informace o stránce

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Ověřeno jako
site-cert-not-verified = Neověřeno
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (ověřeno v EU)
site-cert-issued-by = Vydal
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (podepsán sám sebou)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (nainstalováno na tomto zařízení)
# The dates the certificate is good for.
site-cert-valid = Platnost
site-cert-encryption = Šifrování
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Žádné
site-cert-remove-exception = Odebrat výjimku pro certifikát
site-cert-remove-exception-hint = { -brand-short-name } vás znovu varuje a přestane tento web načítat.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Pouze HTTPS na tomto webu
site-https-only-note = Vypnuto, protože jste udělili výjimku. Zapněte, pokud se má nejdřív zkoušet HTTPS. Znovu načte panel.
site-https-only-note-private = Vypnuto, protože jste pro tento web udělili výjimku. Anonymní okno výjimku odebrat nemůže.
site-https-only-note-saved = Pro tento web vypnuto na každém zařízení. Zapněte, pokud chcete varování znovu vidět. Znovu načte panel.
site-https-only-open = Otevřít web
site-https-only-always-devices = Vždy otevírat na všech vašich zařízeních
site-https-only-always = Vždy otevírat tento web bez varování

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Na tomto webu došlo k úniku dat
site-breach-meta-accounts = { $month } · počet účtů: { $accounts }
site-breach-body = Pokud tady máte účet, změňte jeho heslo.
site-breach-body-exposed = Unikly tyto údaje: { $classes }. Pokud tady máte účet, změňte jeho heslo.
site-breach-source = Data z { $source }
site-breach-dismiss = Zavřít

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Nastavení webu
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Nastavení webu. Tento web má Colorshift.
site-controls-remove-name = Odebrat z tohoto webu
site-controls-remove-count =
    { $count ->
        [one] Odebrat z tohoto webu ({ $count } pravidlo tady odebírá prvky)
        [few] Odebrat z tohoto webu ({ $count } pravidla tady odebírají prvky)
        [many] Odebrat z tohoto webu ({ $count } pravidla tady odebírá prvky)
       *[other] Odebrat z tohoto webu ({ $count } pravidel tady odebírá prvky)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Odebrat z tohoto webu: zapnuto. Kliknutím ukončíte.
site-controls-remove-off-private = Odebrat z tohoto webu (v anonymních oknech vypnuto)
site-controls-remove-off-no-site = Odebrat z tohoto webu (jen na webových stránkách)
site-controls-snip-name = Snip
site-controls-snip-count = Snip (vystřiženo: { $count }, do opětovného načtení)
site-controls-snip-on = Snip: zapnuto. Kliknutím ukončíte.
site-controls-snip-off-no-site = Snip (jen na webových stránkách)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (na této stránce nelze)
site-controls-markup-on = Markup: zapnuto. Kliknutím ukončíte.
site-controls-colorshift-name = Nastavit Colorshift pro tento web
site-controls-colorshift-off-private = Nastavit Colorshift pro tento web (v anonymních oknech vypnuto)
site-controls-colorshift-off-no-site = Nastavit Colorshift pro tento web (jen na webových stránkách)
site-controls-clean-address-name = Kopírovat čistou adresu

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video a zvuk
site-controls-media-sharing-screen = Video a zvuk: přehrává se. Video a zvuk nelze zastavit, dokud tato stránka sdílí vaši obrazovku.
site-controls-media-using-device = Video a zvuk: přehrává se. Video a zvuk nelze zastavit, dokud tato stránka používá vaši kameru nebo mikrofon.
site-controls-media-allowed-visit = Video a zvuk: povoleno pro tuto návštěvu. Kliknutím zastavíte.
site-controls-media-allowed-always = Video a zvuk: na tomto webu vždy povoleno. Kliknutím zastavíte.
site-controls-media-allowed = Video a zvuk: povoleno. Kliknutím zastavíte.
site-controls-media-asked =
    { $what ->
        [video] Video a zvuk: tato stránka se pokusila přehrát video. Kliknutím povolíte pro tuto návštěvu.
        [audio] Video a zvuk: tato stránka se pokusila přehrát zvuk. Kliknutím povolíte pro tuto návštěvu.
       *[media] Video a zvuk: tato stránka se pokusila přehrát média. Kliknutím povolíte pro tuto návštěvu.
    }
site-controls-media-stopped-visit = Video a zvuk: pro tuto návštěvu zastaveno. Kliknutím povolíte pro tuto návštěvu.
site-controls-media-blocked-always = Video a zvuk: na tomto webu nikdy nepovoleno. Kliknutím povolíte pro tuto návštěvu.
site-controls-media-blocked = Video a zvuk: blokováno. Kliknutím povolíte pro tuto návštěvu.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } chce přehrát video.
        [audio] { $host } chce přehrát zvuk.
       *[media] { $host } chce přehrát média.
    }
site-media-ask-allow-visit = Povolit pro tuto návštěvu
site-media-ask-allow-visit-accesskey = P
site-media-ask-block-visit = Nepovolit pro tuto návštěvu
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Vždy povolit
site-media-ask-allow-always-accesskey = V

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Obrazovka
site-kind-geo = Poloha
site-kind-xr = VR headset
site-kind-serial = Sériové zařízení
site-kind-desktop-notification = Oznámení
site-kind-persistent-storage = Úložiště
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Oprávnění

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: používá se. Kliknutím ji vypnete.
site-controls-live-camera-muted = Kamera: vypnutá. Kliknutím ji zapnete.
site-controls-live-microphone = Mikrofon: používá se. Kliknutím ho ztlumíte.
site-controls-live-microphone-muted = Mikrofon: ztlumený. Kliknutím ztlumení zrušíte.
site-controls-live-screen = Sdílíte obrazovku. Kliknutím sdílení zastavíte nebo změníte.
site-controls-live-xr = VR headset: používá se. Kliknutím otevřete nastavení webu.
site-controls-live-serial = Sériové zařízení: používá se. Kliknutím otevřete nastavení webu.
site-controls-location-asking = Poloha: tento web žádá o přístup. Dotaz je otevřený.
site-controls-location-waiting = Poloha: tento web žádá o přístup. Kliknutím odpovíte.
site-controls-location-live = Poloha: používá se. Kliknutím polohu na tomto webu zablokujete a stránku znovu načtete.
site-controls-location-blocked = Poloha: blokováno. Tato stránka se pokusila použít vaši polohu. Kliknutím polohu na tomto webu povolíte a stránku znovu načtete.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: tento web žádá o přístup. Dotaz je otevřený.
site-controls-ask-waiting = { $name }: tento web žádá o přístup. Kliknutím odpovíte.
site-controls-ask-blocked = { $name }: na tomto webu blokováno. Tato stránka se o použití pokusila. Kliknutím otevřete nastavení webu.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Nastavení webu
# Under the site's name at the top of the menu.
site-menu-status = Nastavení webu
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Znovu načte panel
# A button on a row that puts the row's button beside the address.
site-menu-pin = Připnout k adresnímu řádku
site-menu-unpin = Odepnout od adresního řádku
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Anonymní okno toto nastavení změnit nemůže.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Právě se používá
site-menu-sharing-screen = Sdílí se obrazovka
site-menu-sharing-window = Sdílí se okno
site-menu-sharing-tab = Sdílí se panel
site-menu-stop = Zastavit
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Zastavit sdílení
site-menu-mute = Ztlumit
site-menu-unmute = Zrušit ztlumení
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Vypnout kameru
site-menu-unmute-camera = Zapnout kameru
site-menu-mute-microphone = Ztlumit mikrofon
site-menu-unmute-microphone = Zrušit ztlumení mikrofonu

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Změnit barvy, motiv a písmo tohoto webu
site-menu-colorshift-off-private = V anonymních oknech vypnuto, protože Colorshift vaše změny ukládá.
site-menu-address-heading = Adresa
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Bez sledovacích parametrů
site-menu-clean-address-untracked = Žádné sledovací parametry, které { -brand-short-name } zná
site-menu-markup-heading = Markup
site-menu-markup-create = Spustit Markup
site-menu-markup-exit = Ukončit Markup
site-menu-markup-sub = Zvýraznění, úkoly a komentáře na této stránce
site-menu-markup-off = Na této stránce Markup použít nelze

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Prvky
site-menu-remove-label = Odebrat z tohoto webu…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Odebrat prvek…
site-menu-remove-sub = Při každé návštěvě
site-menu-remove-off-private = V anonymních oknech vypnuto, protože odebrání prvku ukládá pravidlo.
site-menu-snip-label = Snip…
site-menu-snip-sub = Do opětovného načtení

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Pravidla odebrání pro tento web
site-rules-label-scope = Pravidla odebrání pro { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Zobrazit všechna ({ $count }) v Nastavení
site-rules-manage = Spravovat v Nastavení
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Na této stránce teď nic neodebírá
        [one] Na této stránce odebírá { $count } prvek
        [few] Na této stránce odebírá { $count } prvky
        [many] Na této stránce odebírá { $count } prvku
       *[other] Na této stránce odebírá { $count } prvků
    }
site-rule-stops-download = Zastavuje stahování na tomto webu
site-rule-turned-off-on = Vypnuto na { $host }
site-rule-set-for-site = Nastaveno pro celý web
site-rule-set-for-scope = Nastaveno pro { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Smazat toto pravidlo
site-rule-delete-named = Smazat toto pravidlo: { $rule }
site-rule-delete-or-turn-on = Smazat toto pravidlo nebo ho znovu zapnout
site-rule-delete-or-turn-on-named = Smazat toto pravidlo nebo ho znovu zapnout: { $rule }
site-rule-delete-or-turn-off = Smazat nebo vypnout toto pravidlo
site-rule-delete-or-turn-off-named = Smazat nebo vypnout toto pravidlo: { $rule }
site-rule-delete-for-site = Smazat pravidlo pro celý web
site-rule-delete-for-scope = Smazat pravidlo pro { $scope }
site-rule-turn-on-for = Znovu zapnout pravidlo pro { $host }
site-rule-turn-off-on = Vypnout pravidlo na { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video a zvuk
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video a zvuk na tomto webu
site-menu-media-label-scope = Video a zvuk na { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript na tomto webu
site-menu-javascript-label-scope = JavaScript na { $scope }
site-menu-javascript-on = JavaScript je zapnutý
site-menu-javascript-off = JavaScript je vypnutý
site-menu-javascript-note = Vypnutí JavaScriptu některé weby rozbije.
site-menu-javascript-private = Anonymní okno toto nastavení změnit nemůže.
site-menu-links-heading = Odkazy
site-menu-keep-links = Ponechat odkazy v tomto panelu
site-menu-keep-links-note = Odkazy mezi stránkami { $scope } nemohou otevřít nový panel ani okno.
site-menu-compatibility-heading = Kompatibilita
site-menu-identify-as-chrome = Vydávat se za Chrome
site-menu-identify-as-chrome-note = Řekne tomuto webu, že používáte Chrome. Některé weby jiné prohlížeče blokují nebo v nich nefungují správně.
# The section's heading and the slider's name.
site-menu-zoom = Velikost stránky
site-menu-zoom-reset = Obnovit
site-menu-zoom-percent = { $percent } %

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Oprávnění
site-menu-permissions-scope = Tato oprávnění platí jen pro { $host }.
site-menu-storage-grants-heading = Vložené weby, které vás na tomto webu mohou udržovat přihlášené
# The permission to open one kind of link in another app.
site-permission-open-links = Otevírat odkazy { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Vymazat: { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = Používá se
site-permission-allowed-visit = Povoleno pro tuto návštěvu
# Under the pop-ups permission.
site-permission-popups-blocked = Na této stránce zablokováno: { $count }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Vymazat cookies a data stránek
site-menu-clear-data-title = Vymazat cookies a data stránek pro { $site }?
site-menu-clear-data-body = Budete z tohoto webu odhlášeni a panel se znovu načte.
site-menu-clear-data-cancel = Zrušit
site-menu-clear-data-go = Vymazat a znovu načíst

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Jen tato adresa
site-scope-wide-sub = Celý web

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Co není nastaveno pro { $name }, řídí se celým webem.
site-scope-follows-host = Co není nastaveno pro port { $port }, řídí se adresou { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Nastavení pro { $name } platí pro každou adresu pod { $name }. Co není nastaveno pro { $name }, řídí se celým webem.
site-scope-covers-port = Nastavení pro { $name } platí jen pro port { $port }. Co není nastaveno pro port { $port }, řídí se adresou { $host }.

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
        [one] Adresa { $host } má vlastní nastavení pro: { $list }.
        [few] Adresa { $host } má vlastní nastavení pro: { $list }.
        [many] Adresa { $host } má vlastní nastavení pro: { $list }.
       *[other] Adresa { $host } má vlastní nastavení pro: { $list }.
    }
site-scope-kind-style = styl
site-scope-kind-fingerprinting = otisk prohlížeče
site-scope-kind-protections = ochrana
site-scope-kind-javascript = JavaScript
site-scope-kind-links = odkazy
site-scope-kind-identify-as-chrome = Vydávat se za Chrome
site-scope-kind-media = video a zvuk

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Povolit
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Povolit pro tuto relaci
site-permission-block = Blokovat
site-permission-ask = Zeptat se
# The permission that lets a site offer to install an extension.
site-permission-install = Instalovat rozšíření

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Může instalovat rozšíření
site-permission-install-blocked = Nemůže instalovat rozšíření
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: povoleno
        [session] { $label }: povoleno pro relaci
        [ask] { $label }: vždy se zeptat
       *[blocked] { $label }: blokováno
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } na { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (výchozí)

## Whether a site may play video and audio by itself

site-media-allow = Vždy povolit
site-media-ask = Nejdřív se zeptat
site-media-block = Vždy zakázat

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Nastavit Colorshift pro tento web…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Umožňuje změnit vzhled webu. Změny se synchronizují na všechna vaše zařízení.
site-style-close = Zavřít
site-style-reset = Obnovit
site-style-cancel = Zrušit
site-style-save = Uložit
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Tento web má Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Barva
site-style-wheel-line = Přetažením velkého bodu stránku tónujete. Čím dál je bod od středu, tím je tónování silnější.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Světlé barvy
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Tmavé barvy
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Červená, síla { $strength } procent
        [orange] Oranžová, síla { $strength } procent
        [yellow] Žlutá, síla { $strength } procent
        [green] Zelená, síla { $strength } procent
        [teal] Modrozelená, síla { $strength } procent
        [blue] Modrá, síla { $strength } procent
        [purple] Fialová, síla { $strength } procent
       *[pink] Růžová, síla { $strength } procent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Červená
        [orange] Oranžová
        [yellow] Žlutá
        [green] Zelená
        [teal] Modrozelená
        [blue] Modrá
        [purple] Fialová
       *[pink] Růžová
    }
site-style-tint-none = Bez tónování
site-style-contrast = Kontrast
site-style-brightness = Jas
site-style-saturation = Sytost
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Beze změny
site-style-adjustment-more = o { $percent } procent víc
site-style-adjustment-less = o { $percent } procent méně

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Motiv
site-style-theme-auto = Automaticky
site-style-theme-light = Světlý
site-style-theme-dark = Tmavý
site-style-font = Písmo
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Písmo: { $font }
# The page's own font.
site-style-font-original = Původní
site-style-font-system = Systémové
site-style-font-serif = Patkové
site-style-font-mono = Neproporcionální
# A font that is easy to read.
site-style-font-readable = Čitelné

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
        [red] Červené tónování
        [orange] Oranžové tónování
        [yellow] Žluté tónování
        [green] Zelené tónování
        [teal] Modrozelené tónování
        [blue] Modré tónování
        [purple] Fialové tónování
       *[pink] Růžové tónování
    }
site-style-summary-contrast-first = Kontrast { $value }
site-style-summary-contrast = kontrast { $value }
site-style-summary-brightness-first = Jas { $value }
site-style-summary-brightness = jas { $value }
site-style-summary-saturation-first = Sytost { $value }
site-style-summary-saturation = sytost { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Světlý motiv
       *[dark] Tmavý motiv
    }
site-style-summary-theme =
    { $theme ->
        [light] světlý motiv
       *[dark] tmavý motiv
    }
site-style-summary-font-first =
    { $font ->
        [system] Systémové písmo
        [serif] Patkové písmo
        [mono] Neproporcionální písmo
       *[readable] Čitelné písmo
    }
site-style-summary-font =
    { $font ->
        [system] systémové písmo
        [serif] patkové písmo
        [mono] neproporcionální písmo
       *[readable] čitelné písmo
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Klikněte na to, co chcete odebrat
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Vybrat
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Odebrat: { $element }
site-picker-snip-title = Klikněte na to, co chcete vystřihnout
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Vystřihnout
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Vystřihnout: { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Obrázek
site-picker-element-link = Odkaz
site-picker-element-frame = Rámec
site-picker-element-video = Video
site-picker-element-audio = Zvuk
site-picker-element-sidebar = Postranní lišta
site-picker-element-navigation = Navigace
site-picker-element-header = Záhlaví
site-picker-element-footer = Zápatí
site-picker-element-section = Sekce
site-picker-element-button = Tlačítko
site-picker-element-dialog = Dialog
# Any other element.
site-picker-element-box = Blok

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Odebrat z tohoto webu
# The card's title, and the button that saves the rule.
site-picker-remove-from = Odebrat z { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Odebrat z
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Kolik odebrat
site-picker-count =
    { $count ->
        [one] Na této stránce odebere { $count } prvek
        [few] Na této stránce odebere { $count } prvky
        [many] Na této stránce odebere { $count } prvku
       *[other] Na této stránce odebere { $count } prvků
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Zastavit i stahování
site-picker-download-sub-image = Obrázek se na tomto webu vůbec nenačte.
site-picker-download-sub-frame = Rámec se na tomto webu vůbec nenačte.
site-picker-download-sub-video = Video se na tomto webu vůbec nenačte.
site-picker-download-sub-audio = Zvuk se na tomto webu vůbec nenačte.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Uloženo do Mých filtrů. Synchronizuje se na vaše zařízení.
site-picker-cancel = Zrušit
site-picker-remove = Odebrat

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Odebráno z { $site }
site-picker-snipped = Vystřiženo. Opětovné načtení prvek vrátí.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Příkaz Odebrat z tohoto webu je tady vypnutý.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Zapomenout { $site }?
# The list of parts follows.
site-forget-body = V každém Workspacu se vymaže:
# The button that forgets the site.
site-forget-ok = Zapomenout { $site }
site-forget-cancel = Zrušit
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Na každém zařízení
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Na tomto zařízení
site-forget-foot = { -brand-short-name } odebere synchronizované části i z vašich ostatních zařízení. Zapomenutí webu { $site } nelze vzít zpět.
site-forget-foot-unsynced = { -brand-short-name } odebere synchronizované části i z vašich ostatních zařízení. Zapomenutí webu { $site } nelze vzít zpět. Část historie webu { $site } může zůstat na vašich ostatních zařízeních.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Nastavení pro tento web
site-forget-part-exceptions = Výjimky z ochrany otisku prohlížeče
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Pravidla pro odebrané prvky
site-forget-part-favorites = Oblíbené a piny
site-forget-part-archive = Archivované panely
site-forget-part-history = Historie
site-forget-part-downloads = Stahování
site-forget-part-data = Cookies a data stránek
site-forget-part-caches = Mezipaměti
site-forget-part-permissions = Oprávnění
site-forget-part-cert-exceptions = Výjimky pro certifikáty
# The settings saved for single addresses of the site.
site-forget-part-hosts = Nastavení pro adresy na webu { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } návštěva
        [few] { $count } návštěvy
        [many] { $count } návštěvy
       *[other] { $count } návštěv
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } adresa
        [few] { $count } adresy
        [many] { $count } adresy
       *[other] { $count } adres
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Jen cookies
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Počítání…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Jednu část webu { $site } se nepodařilo zapomenout
        [2] Dvě části webu { $site } se nepodařilo zapomenout
        [3] Tři části webu { $site } se nepodařilo zapomenout
        [4] Čtyři části webu { $site } se nepodařilo zapomenout
        [5] Pět částí webu { $site } se nepodařilo zapomenout
        [6] Šest částí webu { $site } se nepodařilo zapomenout
        [7] Sedm částí webu { $site } se nepodařilo zapomenout
        [8] Osm částí webu { $site } se nepodařilo zapomenout
        [9] Devět částí webu { $site } se nepodařilo zapomenout
        [10] Deset částí webu { $site } se nepodařilo zapomenout
        [one] { $count } část webu { $site } se nepodařilo zapomenout
        [few] { $count } části webu { $site } se nepodařilo zapomenout
        [many] { $count } části webu { $site } se nepodařilo zapomenout
       *[other] { $count } částí webu { $site } se nepodařilo zapomenout
    }
site-forget-failed-reason = Nepodařilo se zapsat na disk.
site-forget-try-again = Zkusit znovu

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafika
site-fp-canvas-noise-label = Šum v canvasu
site-fp-canvas-noise-note = Přidává slabý šum do obrázků, které weby čtou zpět z canvasu. Editory obrázků mohou ukazovat nepatrné posuny barev.
site-fp-webgl-bucket-label = Zařazení výrobce WebGL do skupiny
site-fp-webgl-bucket-note = Hlásí vaši grafickou kartu jako běžnou řadu. Některé hry mohou zvolit nižší kvalitu.
site-fp-webgpu-flag-label = Skrytý příznak náhradního režimu WebGPU
site-fp-webgpu-flag-note = Skrývá, jestli WebGPU běží softwarově. Weby mohou zkoušet grafiku, kterou vaše zařízení nezvládne rychle.
site-fp-webgpu-timestamps-label = Skryté dotazy na časové značky WebGPU
site-fp-webgpu-timestamps-note = Skrývá přesné časování GPU. Nástroje pro profilování GPU přijdou o přesné časy.
site-fp-canvas-3p-label = Blokované čtení canvasu třetími stranami
site-fp-canvas-3p-note = Vložené rámce nemohou číst obrázky z canvasu. Vložené mapy, captchy nebo editory mohou selhat.
site-fp-webgl-fixed-label = Pevné řetězce WebGL
site-fp-webgl-fixed-note = Každá instalace aplikace { -brand-short-name } hlásí stejné řetězce grafiky. 3D weby mohou zvolit špatné shadery nebo se odmítnout spustit.
site-fp-gl-limits-label = Omezené limity WebGL a WebGPU
site-fp-gl-limits-note = Hlásí běžné limity grafiky. Náročné 3D weby mohou snížit detaily nebo selhat.
site-fp-gl-noise-label = Šum při čtení z WebGL
site-fp-gl-noise-note = Přidává šum do pixelů čtených zpět z WebGL. Snímky z 3D nástrojů mohou vypadat zrnitě.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Písma a text
site-fp-lang-fonts-label = Jen písma jazykových balíčků
site-fp-lang-fonts-note = Weby vidí jen písma dodávaná s jazyky vašeho systému. Písma, která jste nainstalovali, se nezobrazí.
site-fp-math-label = Standardní výsledky Math
site-fp-math-note = Matematické funkce dávají na každém zařízení stejné výsledky. Vědecké nástroje se mohou lišit v poslední číslici.
site-fp-emoji-label = Přibalené písmo emoji
site-fp-emoji-note = Emoji používají vlastní písmo aplikace { -brand-short-name }, stejné na každém zařízení. Emoji vypadají jinak než ve vašem systému a ty nejnovější se mohou zobrazit ve stylu vašeho systému.
site-fp-generics-label = Omezená obecná písma
site-fp-generics-note = Patkové, bezpatkové a neproporcionální písmo se mapují na pevně daná písma. Stránky mohou vypadat prostěji, než bylo zamýšleno.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Vzhled
site-fp-accent-label = Skrytá barva zvýraznění systému
site-fp-accent-note = Weby dostanou standardní barvu zvýraznění. Ovládací prvky formulářů nebudou odpovídat barvě vašeho systému.
site-fp-a11y-hidden-label = Skryté snížení průhlednosti a invertované barvy
site-fp-a11y-hidden-note = Weby nepoznají, že jsou tato nastavení systému zapnutá, takže se jim nepřizpůsobí.
site-fp-srgb-label = sRGB a standardní rozsah
site-fp-srgb-note = Hlásí standardní displej. Obrázky v HDR a s širokým barevným rozsahem se zobrazí ve standardních barvách.
site-fp-sys-colours-label = Zástupné systémové barvy
site-fp-sys-colours-note = Weby dostanou standardní systémové barvy. Některé ovládací prvky nemusí ladit s motivem.
site-fp-motion-label = Skryté omezení pohybu a zvýšení kontrastu
site-fp-motion-note = Weby nevidí, že jste požádali o omezení pohybu nebo vyšší kontrast. Pokud se na omezení pohybu nebo vyšší kontrast spoléháte, nechte toto vypnuté, protože weby ani jedno nastavení nedodrží.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Obrazovka a okno
site-fp-size-label = Velikost obrazovky zařazená do skupin
site-fp-size-note = Hlásí vaši obrazovku jako běžnou velikost, stejnou nebo větší než skutečnou. Vyskakovací okna se mohou otevřít mírně mimo místo.
site-fp-avail-label = Dostupná obrazovka
site-fp-avail-note = Hlásí dostupnou obrazovku jako celou obrazovku. Vyskakovací okna se mohou otevřít mírně mimo místo.
site-fp-outer-label = Vnější velikost okna
site-fp-outer-note = Hlásí okno jako stránku se standardní nástrojovou lištou. Vyskakovací okna s velikostí podle okna mohou být mírně posunutá.
site-fp-pos-label = Pozice okna 0,0
site-fp-pos-note = Weby vidí okno vlevo nahoře. Vyskakovací okna umístěná vedle okna mohou skončit jinde.
site-fp-depth-label = Barevná hloubka
site-fp-depth-note = Hlásí barevnou hloubku, kterou hlásí většina obrazovek ve vašem systému. Žádné známé potíže.
site-fp-size-tight-label = Užší skupiny velikostí obrazovky
site-fp-size-tight-note = Hlásí vaši obrazovku jako jednu z několika velmi běžných velikostí, stejnou nebo větší než skutečnou. Vyskakovací okna se mohou otevřít dál od správného místa.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Přidává okraje, aby stránka měla běžnou velikost. Kolem stránek uvidíte pruhy.
site-fp-dpr-label = Pevný poměr pixelů zařízení
site-fp-dpr-note = Hlásí měřítko displeje 2 při normální velikosti stránky. Text a obrázky mohou vypadat mírně neostře.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Zvuk, video a média
site-fp-audio-noise-label = Šum ve zvuku
site-fp-audio-noise-note = Přidává neslyšitelnou změnu do zvuku, který weby analyzují nebo vykreslují offline. Zvukové nástroje mohou měřit úrovně o chlup níž.
site-fp-voices-label = Jen výchozí hlasy systému
site-fp-voices-note = Předčítání používá vlastní hlasy vašeho systému pro váš jazyk. Hlasy, které jste přidali, a hlasy pro jiné jazyky se nenabízejí.
site-fp-vstats-label = Statistiky snímků videa
site-fp-vstats-note = Skrývá počty zahozených snímků. Streamovací weby mohou hůř volit kvalitu.
site-fp-merr-label = Text chyb médií
site-fp-merr-note = Chyby médií dávají obecné zprávy. Přehrávače mohou ukazovat méně užitečné chyby.
site-fp-captions-label = Načítání titulků
site-fp-captions-note = Soubory titulků se načítají jako ostatní obsah stránky. Titulky některých přehrávačů se nemusí zobrazit.
site-fp-devices-label = Stálý seznam zařízení před udělením oprávnění
site-fp-devices-note = Weby vidí jednu kameru a jeden mikrofon, dokud daný druh zařízení nepovolíte. Výběr zařízení ukáže úplný seznam daného druhu až poté, co ho povolíte.
site-fp-hwdec-label = Normalizované hardwarové dekódování a DRM
site-fp-hwdec-note = Hlásí standardní dekódování videa a skrývá hardwarové DRM. Streamovací služby mohou zvolit nižší kvalitu nebo rozlišení.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Jazyk a oblast
site-fp-all-languages-label = Sdělovat webům všechny vaše jazyky
site-fp-all-languages-note = Umožní webům nabízet vaše další jazyky a usnadní vaše sledování. Dokud je vypnuto, weby vidí jen váš první jazyk.
site-fp-tz-label = Podvržené časové pásmo
site-fp-tz-note = Hlásí vaše časové pásmo jako UTC. Kalendáře a rezervační weby mohou ukazovat špatné časy.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware a zařízení
site-fp-real-cores-label = Hlásit skutečný počet jader procesoru
site-fp-real-cores-note = Náročné webové aplikace mohou běžet rychleji a snáz vás lze sledovat. Dokud je vypnuto, každý web vidí jiný počet, mezi polovinou vašich jader a všemi jádry.
site-fp-touch-label = Sloučené dotykové body
site-fp-touch-note = Hlásí podporu dotyku jen jako ano, nebo ne. Žádné známé potíže.
site-fp-radius-label = Vynulovaný poloměr a síla dotyku
site-fp-radius-note = Skrývá velikost prstu a přítlak. Kreslicí aplikace přijdou o přítlak dotyku.
site-fp-pdf-label = Příznak prohlížeče PDF
site-fp-pdf-note = Weby vždy vidí vestavěný prohlížeč PDF. Žádné známé potíže.
site-fp-gp-id-label = Obecná ID gamepadů
site-fp-gp-id-note = Standardní gamepady hlásí obecný název. Hra nemusí zobrazit název vašeho ovladače.
site-fp-perm-states-label = Stavy oprávnění
site-fp-perm-states-note = Oprávnění, která blokujete pro každý web, se hlásí jako zatím nevyžádaná. Web může požádat o oprávnění, které všude blokujete.
site-fp-gp-block-label = Blokované gamepady
site-fp-gp-block-note = Weby nemohou používat gamepady. Hry v prohlížeči váš ovladač neuvidí.
site-fp-pen-label = Normalizovaný přítlak a náklon pera
site-fp-pen-note = Pera hlásí pevný přítlak a náklon. Kreslicí aplikace přijdou o přítlak pera.
site-fp-kb-label = Podvržené rozložení klávesnice
site-fp-kb-note = Hlásí standardní rozložení klávesnice. Hry a zkratky mohou ukazovat špatné klávesy.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Časování
site-fp-timers-label = Hrubší časovače
site-fp-timers-note = Zaokrouhluje časovače hruběji. Animace, hry a benchmarky se mohou zadrhávat.
site-fp-fps-label = Omezení na 60 Hz
site-fp-fps-note = Omezuje animace na 60 snímků za sekundu. Obrazovky s vysokou obnovovací frekvencí vypadají méně plynule.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Síť
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (hovory v prohlížeči)
site-fp-webrtc-on-label = Povolit hovory
site-fp-webrtc-on-note = Hovory a videochat fungují. Weby nevidí vaši adresu v místní síti.
site-fp-webrtc-proxy-label = Jen přes vaši proxy
site-fp-webrtc-proxy-note = Hovory se spojují jen přes vaši proxy a jen tehdy, když služba nabízí přenosový server dostupný přes ni. Bez proxy se hovory nespojí.
site-fp-webrtc-off-label = Blokovat
site-fp-webrtc-off-note = Weby nemohou používat WebRTC. Hovory a videochat v prohlížeči nebudou fungovat.
site-fp-rtc-proxy-label = WebRTC nikdy neobchází proxy
site-fp-rtc-proxy-note = I hovory jdou přes vaši proxy. Za proxy se hovory mohou spojovat pomaleji.
site-fp-partition-label = Oddělená spojení přes proxy
site-fp-partition-note = Každý web dostane vlastní spojení přes proxy. Stránky se mohou načítat o něco pomaleji.
site-fp-prefetch-label = Přednačítání vypnuto
site-fp-prefetch-note = { -brand-short-name } nenačítá odkazy dřív, než na ně kliknete. Stránky se mohou otevřít o chvilku později.
site-fp-encrypted-dns-label = Šifrované DNS
site-fp-encrypted-dns-note = { -brand-short-name } vyhledává weby přes šifrovaný resolver. Filtry na routeru přestanou fungovat, stejně jako název ve vaší domácí nebo pracovní síti, dokud ho nepřidáte do Zabezpečené DNS › Interní názvy.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Signály soukromí
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Říká webům, aby vaše data neprodávaly ani nesdílely. Na některých místech zákon webům ukládá tuto žádost respektovat.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Žádá weby, aby vás nesledovaly. Nic weby nenutí žádost respektovat a dělá to jen málo z nich.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Kompatibilita
site-fp-moz-compat-label = Opravy kompatibility od Mozilly
site-fp-moz-compat-note = Oslabuje ochranu na webech Googlu a Bingu podle seznamu, který zveřejňuje Mozilla. Tyto weby pak mohou fungovat lépe, ale také mohou vaše zařízení snáz rozpoznat.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Web čte obrázky z canvasu a WebGL bez šumu.
site-fp-exception-fonts-label = Nainstalovaná písma
site-fp-exception-fonts-note = Web vidí písma, která jste nainstalovali.
site-fp-exception-voices-label = Všechny hlasy pro řeč
site-fp-exception-voices-note = Web může předčítat každým hlasem ve vašem systému.
site-fp-exception-languages-label = Všechny vaše jazyky
site-fp-exception-languages-note = Web vidí každý jazyk, který jste nastavili.
site-fp-exception-gpu-timing-label = Dotazy na časové značky WebGPU
site-fp-exception-gpu-timing-note = Web může přesně měřit čas práce GPU.
site-fp-exception-audio-label = Standardní zvukový hardware
site-fp-exception-audio-note = Web vidí standardní vzorkovací frekvenci, výstupní latenci a počet kanálů.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Výjimky z ochrany otisku prohlížeče fungují jen pro pojmenované weby, ne pro adresu, jako je tato.
