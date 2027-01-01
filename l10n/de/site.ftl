# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Nicht sicher
site-protection-label-dangerous = Gefährliche Website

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

site-protection-name-on = Schutzmaßnahmen aktiviert
site-protection-name-off = Schutzmaßnahmen für diese Website deaktiviert
site-protection-name-trackers =
    Schutzmaßnahmen: { $trackers ->
        [one] { $trackers } Tracker
       *[other] { $trackers } Tracker
    } blockiert
site-protection-name-ads =
    Schutzmaßnahmen: { $ads ->
        [one] { $ads } Werbeanzeige
       *[other] { $ads } Werbeanzeigen
    } blockiert
site-protection-name-trackers-ads =
    Schutzmaßnahmen: { $trackers ->
        [one] { $trackers } Tracker
       *[other] { $trackers } Tracker
    } und { $ads ->
        [one] { $ads } Werbeanzeige
       *[other] { $ads } Werbeanzeigen
    } blockiert
site-protection-name-fingerprinters =
    Schutzmaßnahmen: { $fingerprinters ->
        [one] { $fingerprinters } Identifizierer (Fingerprinter)
       *[other] { $fingerprinters } Identifizierer (Fingerprinter)
    } abgewehrt
site-protection-name-trackers-fingerprinters =
    Schutzmaßnahmen: { $trackers ->
        [one] { $trackers } Tracker
       *[other] { $trackers } Tracker
    } blockiert, { $fingerprinters ->
        [one] { $fingerprinters } Identifizierer (Fingerprinter)
       *[other] { $fingerprinters } Identifizierer (Fingerprinter)
    } abgewehrt
site-protection-name-ads-fingerprinters =
    Schutzmaßnahmen: { $ads ->
        [one] { $ads } Werbeanzeige
       *[other] { $ads } Werbeanzeigen
    } blockiert, { $fingerprinters ->
        [one] { $fingerprinters } Identifizierer (Fingerprinter)
       *[other] { $fingerprinters } Identifizierer (Fingerprinter)
    } abgewehrt
site-protection-name-trackers-ads-fingerprinters =
    Schutzmaßnahmen: { $trackers ->
        [one] { $trackers } Tracker
       *[other] { $trackers } Tracker
    } und { $ads ->
        [one] { $ads } Werbeanzeige
       *[other] { $ads } Werbeanzeigen
    } blockiert, { $fingerprinters ->
        [one] { $fingerprinters } Identifizierer (Fingerprinter)
       *[other] { $fingerprinters } Identifizierer (Fingerprinter)
    } abgewehrt
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Verbindung nicht sicher. { $protections }
site-protection-name-mixed = Teile dieser Seite sind nicht sicher. { $protections }
site-protection-name-exception = Sie vertrauen dem Zertifikat dieser Website. { -brand-short-name } konnte das Zertifikat nicht überprüfen. { $protections }
site-protection-name-dangerous = Gefährliche Website. { -brand-short-name } hat die Website blockiert.
site-protection-name-cert-error = Zertifikatsfehler. { -brand-short-name } hat die Seite nicht geladen.
site-protection-name-https-only-error = Verbindung nicht sicher. { -brand-short-name } hat die Seite nicht geladen.
site-protection-name-net-error = Seite nicht geladen.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Datenleck im { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Schutzmaßnahmen gelten nur für Websites.
site-protection-internal-extension-name = { $extension }, Seite einer Erweiterung. Schutzmaßnahmen gelten nur für Websites.
site-protection-internal-file-name = Lokale Datei. Schutzmaßnahmen gelten nur für Websites.
site-protection-internal-sval-name = { -brand-short-name }-Seite. Schutzmaßnahmen gelten nur für Websites.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Keine Website
site-protection-internal-extension-status = Seite einer Erweiterung
site-protection-internal-extension-line = Von einer Erweiterung
site-protection-internal-file-title = Lokale Datei
site-protection-internal-file-status = Auf diesem Gerät
site-protection-internal-file-line = Eine Datei auf diesem Gerät
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Eigene Seite von { -brand-short-name }
site-protection-internal-sval-line = In { -brand-short-name } integriert
site-protection-internal-well = Blockierung und Website-Einstellungen gelten nicht für die eigenen Seiten von { -brand-short-name }, lokale Dateien oder Erweiterungen. Nichts auf dieser Seite greift auf das Netzwerk zu, solange Sie es nicht veranlassen.
site-protection-internal-well-other = Diese Seite hat keine Webadresse. Blockierung und Website-Einstellungen gelten deshalb nicht für diese Seite.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Schutzmaßnahmen
# The line under the site's name.
site-protection-status-on = Schutzmaßnahmen aktiviert
site-protection-status-off = Schutzmaßnahmen für diese Website deaktiviert
site-protection-status-not-loaded = Seite nicht geladen
# The button that goes back from a list or from the connection's details.
site-protection-back = Zurück
site-protection-footer-sync = Ihre Einstellungen werden mit allen Ihren Geräten synchronisiert.
site-protection-footer-private = Einstellungen aus privaten Fenstern gelten, bis Sie die privaten Fenster schließen, und werden nie synchronisiert.
# A link to Settings' list of sites.
site-protection-manage-sites = Websites verwalten

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Auf dieser Seite
# The heading while protections are off for the site.
site-protection-rows-allowed = Auf dieser Seite erlaubt
site-protection-list-trackers = Tracker blockiert
site-protection-list-trackers-on = Tracker blockiert auf { $site }
site-protection-list-ads = Werbung blockiert
site-protection-list-ads-on = Werbung blockiert auf { $site }
site-protection-list-fingerprinting = Fingerprinting abgewehrt
site-protection-list-fingerprinting-on = Fingerprinting abgewehrt auf { $site }
site-protection-list-allowed = Tracker geladen
site-protection-list-allowed-on = Tracker geladen auf { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas lieferte falsche Antworten
site-protection-false-fonts = Schriftarten lieferten falsche Antworten
site-protection-false-canvas-fonts = Canvas und Schriftarten lieferten falsche Antworten
site-protection-list-empty = Derzeit nichts auf dieser Seite.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Sonstige
# The button that copies a listed site's addresses.
site-protection-list-copy = Kopieren

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Einstellungen
site-protection-switches-site = Diese Website
site-protection-switches-note = Änderungen laden den Tab neu
site-protection-main = Schutzmaßnahmen
site-protection-main-site = Schutzmaßnahmen für diese Website
site-protection-main-sub = Blockiert Tracker und Werbung und erschwert Fingerprinting.
site-protection-fp = Fingerprinting-Schutz
site-protection-fp-sub = Deaktivieren, damit die Website die echten Werte Ihres Geräts lesen kann.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Aktivieren, um auf dieser Website den vollen Schutz zu behalten.
site-protection-fp-private-fix = Private Fenster verwenden auf dieser Website immer die Korrektur von Mozilla. Deshalb können Sie den vollen Schutz hier nicht aktivieren.
site-protection-fp-private = Ein privates Fenster kann den Fingerprinting-Schutz nicht einzeln deaktivieren. Deaktivieren Sie stattdessen alle Schutzmaßnahmen für diese Website.
site-protection-compat = Die Korrektur von Mozilla schwächt den Schutz auf dieser Website. Die Website kann Ihr Gerät dadurch leichter wiedererkennen.

## The connection's line in the protection panel

site-connection-line-secure = Verbindung sicher
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Ihre Sicherheitssoftware oder Ihre IT-Abteilung kann diese Website einsehen
site-connection-line-blocked-parts = { -brand-short-name } hat unsichere Teile dieser Seite blockiert
site-connection-line-associated = Von einer anderen Seite geöffnet
site-connection-line-http = Verbindung nicht sicher
site-connection-line-mixed = Teile dieser Seite sind nicht sicher
site-connection-line-exception = Zertifikatsausnahme
site-connection-line-cert-error = Zertifikatsfehler
site-connection-line-https-only-error = Verbindung nicht sicher
site-connection-line-dangerous = Gefährliche Website
site-connection-line-net-error = Nicht verbunden
site-connection-line-local = Keine Verbindung anzuzeigen
site-connection-note-custom-root = Antivirenprogramme und Arbeitgeber prüfen Websites oft auf diese Weise.
site-connection-note-blocked-parts = Diese Seite wollte einige Teile so laden, dass andere die Teile manipulieren könnten. Deshalb hat { -brand-short-name } diese Teile blockiert. Wenn etwas auf der Seite nicht funktioniert, liegt es wahrscheinlich daran.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Diese Verbindung ist nicht privat
site-connection-card-http-body = Alles, was Sie hier eingeben, etwa Passwörter oder Kartennummern, können andere im Netzwerk lesen oder ändern.
site-connection-card-mixed-title = Teile dieser Seite sind nicht privat
site-connection-card-mixed-body = Einige Bilder oder Medien auf dieser Seite werden unverschlüsselt geladen. Andere im Netzwerk können diese Inhalte sehen oder ändern.
site-connection-card-exception-title = Sie haben entschieden, diesem Zertifikat zu vertrauen
site-connection-card-exception-body = { -brand-short-name } konnte nicht überprüfen, wer diese Website betreibt.
site-connection-card-cert-error-title = { -brand-short-name } hat diese Seite nicht geladen
site-connection-card-cert-error-body = { -brand-short-name } konnte das Zertifikat dieser Website nicht überprüfen. Möglicherweise gibt sich jemand als diese Website aus.
site-connection-card-https-only-error-title = { -brand-short-name } hat diese Seite nicht geladen
site-connection-card-https-only-error-body = Diese Website bietet keine sichere Verbindung an, und der Nur-HTTPS-Modus ist aktiviert.
site-connection-card-dangerous-title = { -brand-short-name } hat diese Website blockiert
site-connection-card-dangerous-body = Laut Meldungen stiehlt diese Website Informationen oder installiert Schadsoftware.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Verbindung sicher
site-connection-view-secure-sub = Dies ist { $site }, und was Sie senden, wird verschlüsselt.
site-connection-view-mixed-title = Teile dieser Seite sind nicht sicher
site-connection-view-mixed-sub = Die Seite ist verschlüsselt, einige Bilder oder Medien der Seite aber nicht.
site-connection-view-exception-title = Sie vertrauen diesem Zertifikat
site-connection-view-exception-sub = { -brand-short-name } konnte das Zertifikat nicht überprüfen. Sie haben eine Ausnahme für diese Website hinzugefügt.
site-connection-view-http-title = Verbindung nicht sicher
site-connection-view-http-sub = { $site } verwendet kein HTTPS. Alles, was Sie senden, kann im Netzwerk mitgelesen werden.
site-connection-view-cert-error-title = Zertifikatsfehler
site-connection-view-cert-error-sub = { -brand-short-name } konnte das Zertifikat dieser Website nicht überprüfen und hat die Seite deshalb nicht geladen.
site-connection-view-https-only-error-title = Verbindung nicht sicher
site-connection-view-https-only-error-sub = { $site } hat keine sichere Version. Deshalb hat { -brand-short-name } die Website nicht geöffnet.
site-connection-view-dangerous-title = Gefährliche Website
site-connection-view-dangerous-sub = Diese Website ist als schädlich gemeldet. Deshalb hat { -brand-short-name } die Website nicht geladen.
# Opens the page's details in a window of their own.
site-connection-more = Weitere Informationen
# Under "More information": the name of the window that opens.
site-connection-more-sub = Seiteninformationen

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Verifiziert als
site-cert-not-verified = Nicht verifiziert
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (in der EU verifiziert)
site-cert-issued-by = Ausgestellt von
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (selbstsigniert)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (auf diesem Gerät installiert)
# The dates the certificate is good for.
site-cert-valid = Gültig
site-cert-encryption = Verschlüsselung
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Keine
site-cert-remove-exception = Zertifikatsausnahme entfernen
site-cert-remove-exception-hint = { -brand-short-name } warnt Sie dann wieder und lädt diese Website nicht mehr.

## HTTPS-Only Mode in the connection's details

site-https-only-label = Nur-HTTPS auf dieser Website
site-https-only-note = Deaktiviert, weil Sie eine Ausnahme festgelegt haben. Aktivieren, um zuerst HTTPS zu versuchen. Lädt den Tab neu.
site-https-only-note-private = Deaktiviert, weil Sie für diese Website eine Ausnahme festgelegt haben. Ein privates Fenster kann die Ausnahme nicht entfernen.
site-https-only-note-saved = Für diese Website auf jedem Gerät deaktiviert. Aktivieren, um die Warnung wieder zu sehen. Lädt den Tab neu.
site-https-only-open = Website öffnen
site-https-only-always-devices = Auf allen Ihren Geräten immer öffnen
site-https-only-always = Diese Website immer ohne Warnung öffnen

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Bei dieser Website gab es ein Datenleck
site-breach-meta-accounts = { $month } · { $accounts } Konten
site-breach-body = Wenn Sie hier ein Konto haben, ändern Sie das Passwort des Kontos.
site-breach-body-exposed = Offengelegt wurden: { $classes }. Wenn Sie hier ein Konto haben, ändern Sie das Passwort des Kontos.
site-breach-source = Daten von { $source }
site-breach-dismiss = Schließen

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Website-Einstellungen
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Website-Einstellungen. Diese Website hat einen Colorshift.
site-controls-remove-name = Von dieser Website entfernen
site-controls-remove-count =
    { $count ->
        [one] Von dieser Website entfernen ({ $count } Regel entfernt hier Elemente)
       *[other] Von dieser Website entfernen ({ $count } Regeln entfernen hier Elemente)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Von dieser Website entfernen: aktiviert. Zum Beenden klicken.
site-controls-remove-off-private = Von dieser Website entfernen (in privaten Fenstern deaktiviert)
site-controls-remove-off-no-site = Von dieser Website entfernen (nur auf Websites)
site-controls-snip-name = Snip
site-controls-snip-count = Snip ({ $count } weggeschnitten bis zum Neuladen)
site-controls-snip-on = Snip: aktiviert. Zum Beenden klicken.
site-controls-snip-off-no-site = Snip (nur auf Websites)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (nicht auf dieser Seite)
site-controls-markup-on = Markup: aktiviert. Zum Beenden klicken.
site-controls-colorshift-name = Colorshift für diese Website
site-controls-colorshift-off-private = Colorshift für diese Website (in privaten Fenstern deaktiviert)
site-controls-colorshift-off-no-site = Colorshift für diese Website (nur auf Websites)
site-controls-clean-address-name = Bereinigte Adresse kopieren

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Video und Audio
site-controls-media-sharing-screen = Video und Audio: wird abgespielt. Sie können Video und Audio nicht stoppen, während diese Seite Ihren Bildschirm teilt.
site-controls-media-using-device = Video und Audio: wird abgespielt. Sie können Video und Audio nicht stoppen, während diese Seite Ihre Kamera oder Ihr Mikrofon verwendet.
site-controls-media-allowed-visit = Video und Audio: für diesen Besuch erlaubt. Zum Stoppen klicken.
site-controls-media-allowed-always = Video und Audio: auf dieser Website immer erlaubt. Zum Stoppen klicken.
site-controls-media-allowed = Video und Audio: erlaubt. Zum Stoppen klicken.
site-controls-media-asked =
    { $what ->
        [video] Video und Audio: Diese Seite wollte ein Video abspielen. Klicken, um Video und Audio für diesen Besuch zu erlauben.
        [audio] Video und Audio: Diese Seite wollte Audio abspielen. Klicken, um Video und Audio für diesen Besuch zu erlauben.
       *[media] Video und Audio: Diese Seite wollte Medien abspielen. Klicken, um Video und Audio für diesen Besuch zu erlauben.
    }
site-controls-media-stopped-visit = Video und Audio: für diesen Besuch gestoppt. Klicken, um Video und Audio für diesen Besuch zu erlauben.
site-controls-media-blocked-always = Video und Audio: auf dieser Website nie erlaubt. Klicken, um Video und Audio für diesen Besuch zu erlauben.
site-controls-media-blocked = Video und Audio: blockiert. Klicken, um Video und Audio für diesen Besuch zu erlauben.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } möchte ein Video abspielen.
        [audio] { $host } möchte Audio abspielen.
       *[media] { $host } möchte Medien abspielen.
    }
site-media-ask-allow-visit = Für diesen Besuch erlauben
site-media-ask-allow-visit-accesskey = F
site-media-ask-block-visit = Für diesen Besuch nicht erlauben
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Immer erlauben
site-media-ask-allow-always-accesskey = I

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Kamera
site-kind-microphone = Mikrofon
site-kind-screen = Bildschirm
site-kind-geo = Standort
site-kind-xr = VR-Headset
site-kind-serial = Serielles Gerät
site-kind-desktop-notification = Benachrichtigungen
site-kind-persistent-storage = Speicher
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Berechtigung

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Kamera: wird verwendet. Zum Stummschalten klicken.
site-controls-live-camera-muted = Kamera: stummgeschaltet. Klicken, um die Stummschaltung aufzuheben.
site-controls-live-microphone = Mikrofon: wird verwendet. Zum Stummschalten klicken.
site-controls-live-microphone-muted = Mikrofon: stummgeschaltet. Klicken, um die Stummschaltung aufzuheben.
site-controls-live-screen = Ihr Bildschirm wird geteilt. Zum Beenden oder Ändern klicken.
site-controls-live-xr = VR-Headset: wird verwendet. Klicken, um die Website-Einstellungen zu öffnen.
site-controls-live-serial = Serielles Gerät: wird verwendet. Klicken, um die Website-Einstellungen zu öffnen.
site-controls-location-asking = Standort: Diese Website fragt an. Die Abfrage ist geöffnet.
site-controls-location-waiting = Standort: Diese Website fragt an. Zum Antworten klicken.
site-controls-location-live = Standort: wird verwendet. Klicken, um den Standort auf dieser Website zu blockieren und die Seite neu zu laden.
site-controls-location-blocked = Standort: blockiert. Diese Seite wollte den Standort verwenden. Klicken, um den Standort auf dieser Website zu erlauben und die Seite neu zu laden.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name }: Diese Website fragt an. Die Abfrage ist geöffnet.
site-controls-ask-waiting = { $name }: Diese Website fragt an. Zum Antworten klicken.
site-controls-ask-blocked = { $name }: auf dieser Website blockiert. Diese Seite wollte darauf zugreifen. Klicken, um die Website-Einstellungen zu öffnen.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Website-Einstellungen
# Under the site's name at the top of the menu.
site-menu-status = Website-Einstellungen
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Lädt den Tab neu
# A button on a row that puts the row's button beside the address.
site-menu-pin = An Adressleiste anheften
site-menu-unpin = Von Adressleiste ablösen
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Ein privates Fenster kann diese Einstellung nicht ändern.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = Derzeit verwendet
site-menu-sharing-screen = Ein Bildschirm wird geteilt
site-menu-sharing-window = Ein Fenster wird geteilt
site-menu-sharing-tab = Ein Tab wird geteilt
site-menu-stop = Beenden
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Freigabe beenden
site-menu-mute = Stummschalten
site-menu-unmute = Stummschaltung aufheben
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Kamera stummschalten
site-menu-unmute-camera = Stummschaltung der Kamera aufheben
site-menu-mute-microphone = Mikrofon stummschalten
site-menu-unmute-microphone = Stummschaltung des Mikrofons aufheben

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Farben, Theme und Schriftart dieser Website ändern
site-menu-colorshift-off-private = In privaten Fenstern deaktiviert, weil Colorshift Ihre Änderungen speichert.
site-menu-address-heading = Adresse
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Ohne Tracking-Parameter
site-menu-clean-address-untracked = Keine Tracking-Parameter, die { -brand-short-name } kennt
site-menu-markup-heading = Markup
site-menu-markup-create = Markup erstellen
site-menu-markup-exit = Markup beenden
site-menu-markup-sub = Hervorhebungen, To-dos und Kommentare auf dieser Seite
site-menu-markup-off = Auf dieser Seite ist kein Markup möglich

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Elemente
site-menu-remove-label = Von dieser Website entfernen…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Element entfernen…
site-menu-remove-sub = Bei jedem Besuch
site-menu-remove-off-private = In privaten Fenstern deaktiviert, weil das Entfernen eines Elements eine Regel speichert.
site-menu-snip-label = Snip…
site-menu-snip-sub = Bis zum Neuladen

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Entfernungsregeln für diese Website
site-rules-label-scope = Entfernungsregeln für { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Alle { $count } in den Einstellungen anzeigen
site-rules-manage = In den Einstellungen verwalten
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Entfernt derzeit nichts auf dieser Seite
        [one] Entfernt { $count } Element auf dieser Seite
       *[other] Entfernt { $count } Elemente auf dieser Seite
    }
site-rule-stops-download = Verhindert einen Download auf dieser Website
site-rule-turned-off-on = Auf { $host } deaktiviert
site-rule-set-for-site = Für die gesamte Website festgelegt
site-rule-set-for-scope = Für { $scope } festgelegt
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Diese Regel löschen
site-rule-delete-named = Diese Regel löschen: { $rule }
site-rule-delete-or-turn-on = Diese Regel löschen oder wieder aktivieren
site-rule-delete-or-turn-on-named = Diese Regel löschen oder wieder aktivieren: { $rule }
site-rule-delete-or-turn-off = Diese Regel löschen oder deaktivieren
site-rule-delete-or-turn-off-named = Diese Regel löschen oder deaktivieren: { $rule }
site-rule-delete-for-site = Regel für die gesamte Website löschen
site-rule-delete-for-scope = Regel für { $scope } löschen
site-rule-turn-on-for = Regel für { $host } wieder aktivieren
site-rule-turn-off-on = Regel auf { $host } deaktivieren

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Video und Audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Video und Audio auf dieser Website
site-menu-media-label-scope = Video und Audio auf { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript auf dieser Website
site-menu-javascript-label-scope = JavaScript auf { $scope }
site-menu-javascript-on = JavaScript ist aktiviert
site-menu-javascript-off = JavaScript ist deaktiviert
site-menu-javascript-note = Ohne JavaScript funktionieren manche Websites nicht.
site-menu-javascript-private = Ein privates Fenster kann diese Einstellung nicht ändern.
site-menu-links-heading = Links
site-menu-keep-links = Links in diesem Tab halten
site-menu-keep-links-note = Links zwischen Seiten von { $scope } können keinen neuen Tab und kein neues Fenster öffnen.
site-menu-compatibility-heading = Kompatibilität
site-menu-identify-as-chrome = Als Chrome ausgeben
site-menu-identify-as-chrome-note = Teilt dieser Website mit, dass Sie Chrome verwenden. Manche Websites blockieren andere Browser oder funktionieren in anderen Browsern nicht richtig.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Zurücksetzen
site-menu-zoom-percent = { $percent } %

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Berechtigungen
site-menu-permissions-scope = Diese Berechtigungen gelten nur für { $host }.
site-menu-storage-grants-heading = Eingebettete Websites, die Sie auf dieser Website angemeldet halten können
# The permission to open one kind of link in another app.
site-permission-open-links = { $type }-Links öffnen
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label }: { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Einstellung für „{ $label }“ löschen
# Beside a camera or microphone the page is using.
site-permission-in-use = Wird verwendet
site-permission-allowed-visit = Für diesen Besuch erlaubt
# Under the pop-ups permission.
site-permission-popups-blocked = { $count } auf dieser Seite blockiert

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Cookies und Website-Daten löschen
site-menu-clear-data-title = Cookies und Website-Daten für { $site } löschen?
site-menu-clear-data-body = Sie werden von dieser Website abgemeldet, und der Tab wird neu geladen.
site-menu-clear-data-cancel = Abbrechen
site-menu-clear-data-go = Löschen und neu laden

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Nur diese Adresse
site-scope-wide-sub = Gesamte Website

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Alles, was für { $name } nicht festgelegt ist, richtet sich nach der gesamten Website.
site-scope-follows-host = Alles, was für Port { $port } nicht festgelegt ist, richtet sich nach { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Einstellungen für { $name } gelten für jede Adresse unter { $name }. Alles, was für { $name } nicht festgelegt ist, richtet sich nach der gesamten Website.
site-scope-covers-port = Einstellungen für { $name } gelten nur für Port { $port }. Alles, was für Port { $port } nicht festgelegt ist, richtet sich nach { $host }.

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
        [one] { $host } behält die eigene Einstellung für { $list }.
       *[other] { $host } behält die eigenen Einstellungen für { $list }.
    }
site-scope-kind-style = Colorshift
site-scope-kind-fingerprinting = Fingerprinting
site-scope-kind-protections = Schutzmaßnahmen
site-scope-kind-javascript = JavaScript
site-scope-kind-links = Links
site-scope-kind-identify-as-chrome = „Als Chrome ausgeben“
site-scope-kind-media = Video und Audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Erlauben
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Für die Sitzung erlauben
site-permission-block = Blockieren
site-permission-ask = Fragen
# The permission that lets a site offer to install an extension.
site-permission-install = Erweiterungen installieren

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Darf Erweiterungen installieren
site-permission-install-blocked = Darf keine Erweiterungen installieren
site-permission-phrase-state =
    { $state ->
        [allowed] { $label }: erlaubt
        [session] { $label }: für die Sitzung erlaubt
        [ask] { $label }: immer fragen
       *[blocked] { $label }: blockiert
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } auf { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (Standard)

## Whether a site may play video and audio by itself

site-media-allow = Immer erlauben
site-media-ask = Erst fragen
site-media-block = Immer ablehnen

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift für diese Website…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Hier ändern Sie das Aussehen der Website. Änderungen werden mit allen Ihren Geräten synchronisiert.
site-style-close = Schließen
site-style-reset = Zurücksetzen
site-style-cancel = Abbrechen
site-style-save = Speichern
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Diese Website hat einen Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Farbe
site-style-wheel-line = Ziehen Sie den großen Punkt, um die Seite zu tönen. Je weiter der Punkt von der Mitte entfernt ist, desto stärker ist die Tönung.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Helle Farben
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Dunkle Farben
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Rot, Stärke { $strength } Prozent
        [orange] Orange, Stärke { $strength } Prozent
        [yellow] Gelb, Stärke { $strength } Prozent
        [green] Grün, Stärke { $strength } Prozent
        [teal] Türkis, Stärke { $strength } Prozent
        [blue] Blau, Stärke { $strength } Prozent
        [purple] Lila, Stärke { $strength } Prozent
       *[pink] Pink, Stärke { $strength } Prozent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Rot
        [orange] Orange
        [yellow] Gelb
        [green] Grün
        [teal] Türkis
        [blue] Blau
        [purple] Lila
       *[pink] Pink
    }
site-style-tint-none = Keine Tönung
site-style-contrast = Kontrast
site-style-brightness = Helligkeit
site-style-saturation = Sättigung
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Keine Änderung
site-style-adjustment-more = { $percent } Prozent mehr
site-style-adjustment-less = { $percent } Prozent weniger

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Theme
site-style-theme-auto = Automatisch
site-style-theme-light = Hell
site-style-theme-dark = Dunkel
site-style-font = Schriftart
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Schriftart: { $font }
# The page's own font.
site-style-font-original = Original
site-style-font-system = System
site-style-font-serif = Serif
site-style-font-mono = Feste Breite
# A font that is easy to read.
site-style-font-readable = Gut lesbar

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
        [red] Rote Tönung
        [orange] Orangefarbene Tönung
        [yellow] Gelbe Tönung
        [green] Grüne Tönung
        [teal] Türkisfarbene Tönung
        [blue] Blaue Tönung
        [purple] Lilafarbene Tönung
       *[pink] Pinkfarbene Tönung
    }
site-style-summary-contrast-first = Kontrast { $value }
site-style-summary-contrast = Kontrast { $value }
site-style-summary-brightness-first = Helligkeit { $value }
site-style-summary-brightness = Helligkeit { $value }
site-style-summary-saturation-first = Sättigung { $value }
site-style-summary-saturation = Sättigung { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Helles Theme
       *[dark] Dunkles Theme
    }
site-style-summary-theme =
    { $theme ->
        [light] helles Theme
       *[dark] dunkles Theme
    }
site-style-summary-font-first =
    { $font ->
        [system] Systemschriftart
        [serif] Serif-Schriftart
        [mono] Schriftart mit fester Breite
       *[readable] Gut lesbare Schriftart
    }
site-style-summary-font =
    { $font ->
        [system] Systemschriftart
        [serif] Serif-Schriftart
        [mono] Schriftart mit fester Breite
       *[readable] gut lesbare Schriftart
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Klicken Sie auf das, was Sie entfernen möchten
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Wählen
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = { $element } entfernen
site-picker-snip-title = Klicken Sie auf das, was Sie wegschneiden möchten
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Wegschneiden
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = { $element } wegschneiden

## The kinds of element the label and the slider name.

site-picker-element-image = Bild
site-picker-element-link = Link
site-picker-element-frame = Frame
site-picker-element-video = Video
site-picker-element-audio = Audio
site-picker-element-sidebar = Sidebar
site-picker-element-navigation = Navigation
site-picker-element-header = Kopfbereich
site-picker-element-footer = Fußbereich
site-picker-element-section = Abschnitt
site-picker-element-button = Schaltfläche
site-picker-element-dialog = Dialog
# Any other element.
site-picker-element-box = Element

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Von dieser Website entfernen
# The card's title, and the button that saves the rule.
site-picker-remove-from = Von { $site } entfernen
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Entfernen von
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Esc
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Wie viel entfernt wird
site-picker-count =
    { $count ->
        [one] Entfernt { $count } Element auf dieser Seite
       *[other] Entfernt { $count } Elemente auf dieser Seite
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Auch den Download verhindern
site-picker-download-sub-image = Das Bild wird auf dieser Website gar nicht mehr geladen.
site-picker-download-sub-frame = Der Frame wird auf dieser Website gar nicht mehr geladen.
site-picker-download-sub-video = Das Video wird auf dieser Website gar nicht mehr geladen.
site-picker-download-sub-audio = Das Audio wird auf dieser Website gar nicht mehr geladen.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = In „Meine Filter“ gespeichert. Wird mit Ihren Geräten synchronisiert.
site-picker-cancel = Abbrechen
site-picker-remove = Entfernen

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Von { $site } entfernt
site-picker-snipped = Weggeschnitten. Nach dem Neuladen ist das Element wieder da.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = „Von dieser Website entfernen“ ist hier deaktiviert.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = { $site } vergessen?
# The list of parts follows.
site-forget-body = In jedem Workspace wird Folgendes gelöscht:
# The button that forgets the site.
site-forget-ok = { $site } vergessen
site-forget-cancel = Abbrechen
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Auf jedem Gerät
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Auf diesem Gerät
site-forget-foot = { -brand-short-name } entfernt die synchronisierten Teile auch von Ihren anderen Geräten. Das Vergessen von { $site } kann nicht rückgängig gemacht werden.
site-forget-foot-unsynced = { -brand-short-name } entfernt die synchronisierten Teile auch von Ihren anderen Geräten. Das Vergessen von { $site } kann nicht rückgängig gemacht werden. Ein Teil der Chronik von { $site } kann auf Ihren anderen Geräten bleiben.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Einstellungen für diese Website
site-forget-part-exceptions = Fingerprinting-Ausnahmen
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Regeln für entfernte Elemente
site-forget-part-favorites = Favoriten und Pins
site-forget-part-archive = Archivierte Tabs
site-forget-part-history = Chronik
site-forget-part-downloads = Downloads
site-forget-part-data = Cookies und Website-Daten
site-forget-part-caches = Caches
site-forget-part-permissions = Berechtigungen
site-forget-part-cert-exceptions = Zertifikatsausnahmen
# The settings saved for single addresses of the site.
site-forget-part-hosts = Einstellungen für Adressen auf { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } Besuch
       *[other] { $count } Besuche
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } Adresse
       *[other] { $count } Adressen
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Nur Cookies
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Wird gezählt…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Ein Teil von { $site } wurde nicht vergessen
        [2] Zwei Teile von { $site } wurden nicht vergessen
        [3] Drei Teile von { $site } wurden nicht vergessen
        [4] Vier Teile von { $site } wurden nicht vergessen
        [5] Fünf Teile von { $site } wurden nicht vergessen
        [6] Sechs Teile von { $site } wurden nicht vergessen
        [7] Sieben Teile von { $site } wurden nicht vergessen
        [8] Acht Teile von { $site } wurden nicht vergessen
        [9] Neun Teile von { $site } wurden nicht vergessen
        [10] Zehn Teile von { $site } wurden nicht vergessen
       *[other] { $count } Teile von { $site } wurden nicht vergessen
    }
site-forget-failed-reason = { -brand-short-name } konnte nicht auf den Datenträger schreiben.
site-forget-try-again = Erneut versuchen

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Grafik
site-fp-canvas-noise-label = Canvas-Rauschen
site-fp-canvas-noise-note = Fügt Bildern, die Websites aus einem Canvas zurücklesen, leichtes Rauschen hinzu. Bildbearbeitungsprogramme zeigen möglicherweise winzige Farbabweichungen.
site-fp-webgl-bucket-label = WebGL-Hersteller in Gruppen
site-fp-webgl-bucket-note = Meldet Ihre Grafikkarte als verbreitete Produktfamilie. Manche Spiele wählen möglicherweise eine niedrigere Qualität.
site-fp-webgpu-flag-label = WebGPU-Fallback-Kennzeichen verborgen
site-fp-webgpu-flag-note = Verbirgt, ob WebGPU in Software läuft. Websites versuchen möglicherweise Grafik, die Ihr Gerät nicht schnell ausführen kann.
site-fp-webgpu-timestamps-label = WebGPU-Zeitstempelabfragen verborgen
site-fp-webgpu-timestamps-note = Verbirgt genaue GPU-Zeitmessungen. Profiling-Werkzeuge für die GPU verlieren exakte Zeitwerte.
site-fp-canvas-3p-label = Canvas-Lesezugriffe von Drittanbietern blockiert
site-fp-canvas-3p-note = Eingebettete Frames können keine Canvas-Bilder lesen. Eingebettete Karten, Captchas oder Editoren funktionieren möglicherweise nicht.
site-fp-webgl-fixed-label = Feste WebGL-Zeichenketten
site-fp-webgl-fixed-note = Jedes { -brand-short-name } meldet dieselben Grafik-Zeichenketten. 3D-Websites wählen möglicherweise falsche Shader oder starten nicht.
site-fp-gl-limits-label = Gekappte WebGL- und WebGPU-Grenzwerte
site-fp-gl-limits-note = Meldet verbreitete Grafik-Grenzwerte. Anspruchsvolle 3D-Websites verringern möglicherweise die Detailtiefe oder funktionieren nicht.
site-fp-gl-noise-label = Rauschen beim Auslesen von WebGL
site-fp-gl-noise-note = Fügt Pixeln, die aus WebGL zurückgelesen werden, Rauschen hinzu. Bildschirmfotos aus 3D-Werkzeugen können körnig aussehen.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Schriftarten und Text
site-fp-lang-fonts-label = Nur Schriftarten der Sprachpakete
site-fp-lang-fonts-note = Websites sehen nur Schriftarten, die zu Ihren Systemsprachen gehören. Schriftarten, die Sie installiert haben, sind nicht sichtbar.
site-fp-math-label = Einheitliche Math-Ergebnisse
site-fp-math-note = Mathematische Funktionen liefern auf jedem Gerät dieselben Ergebnisse. Wissenschaftliche Werkzeuge können in der letzten Stelle abweichen.
site-fp-emoji-label = Mitgelieferte Emoji-Schriftart
site-fp-emoji-note = Emojis verwenden die eigene Schriftart von { -brand-short-name }, auf jedem Gerät dieselbe. Emojis sehen anders aus als die Emojis Ihres Systems, und die neuesten Emojis erscheinen möglicherweise im Stil Ihres Systems.
site-fp-generics-label = Eingeschränkte generische Schriftarten
site-fp-generics-note = Serif, Sans Serif und Feste Breite werden festen Schriftarten zugeordnet. Seiten können schlichter aussehen als vorgesehen.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Erscheinungsbild
site-fp-accent-label = Akzentfarbe des Systems verborgen
site-fp-accent-note = Websites erhalten eine Standard-Akzentfarbe. Formularelemente passen nicht zu Ihrer Systemfarbe.
site-fp-a11y-hidden-label = Reduzierte Transparenz und umgekehrte Farben verborgen
site-fp-a11y-hidden-note = Websites können nicht erkennen, dass diese Systemeinstellungen aktiviert sind, und passen sich deshalb nicht an die Einstellungen an.
site-fp-srgb-label = sRGB und Standardbereich
site-fp-srgb-note = Meldet einen Standardbildschirm. HDR-Bilder und Bilder mit erweitertem Farbraum werden in Standardfarben angezeigt.
site-fp-sys-colours-label = Ersatz-Systemfarben
site-fp-sys-colours-note = Websites erhalten Standard-Systemfarben. Manche Steuerelemente passen möglicherweise nicht zum Theme.
site-fp-motion-label = Reduzierte Bewegung und Kontrast verborgen
site-fp-motion-note = Websites sehen nicht, dass Sie reduzierte Bewegung oder mehr Kontrast verlangt haben. Wenn Sie auf reduzierte Bewegung oder mehr Kontrast angewiesen sind, lassen Sie diese Einstellung deaktiviert, denn sonst berücksichtigen Websites keine der beiden Einstellungen.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Bildschirm und Fenster
site-fp-size-label = Bildschirmgröße in Stufen
site-fp-size-note = Meldet Ihren Bildschirm als verbreitete Größe, die der echten Größe entspricht oder darüber liegt. Pop-ups öffnen sich möglicherweise leicht versetzt.
site-fp-avail-label = Verfügbarer Bildschirm
site-fp-avail-note = Meldet den verfügbaren Bildschirm als gesamten Bildschirm. Pop-ups öffnen sich möglicherweise leicht versetzt.
site-fp-outer-label = Äußere Fenstergröße
site-fp-outer-note = Meldet das Fenster als Seite plus Standard-Symbolleiste. Pop-ups, deren Größe sich nach dem Fenster richtet, können leicht abweichen.
site-fp-pos-label = Fensterposition 0,0
site-fp-pos-note = Websites sehen das Fenster oben links. Pop-ups, die neben dem Fenster platziert werden, landen möglicherweise woanders.
site-fp-depth-label = Farbtiefe
site-fp-depth-note = Meldet die Farbtiefe, die die meisten Bildschirme auf Ihrem System melden. Keine bekannten Probleme.
site-fp-size-tight-label = Engere Stufen für die Bildschirmgröße
site-fp-size-tight-note = Meldet Ihren Bildschirm als eine von wenigen sehr verbreiteten Größen, die der echten Größe entspricht oder darüber liegt. Pop-ups öffnen sich möglicherweise stärker versetzt.
site-fp-letterbox-label = Letterboxing
site-fp-letterbox-note = Fügt Ränder hinzu, damit die Seite eine verbreitete Größe hat. Sie sehen Balken um die Seiten.
site-fp-dpr-label = Festes Geräte-Pixelverhältnis
site-fp-dpr-note = Meldet bei normalem Zoom eine Bildschirmskalierung von 2. Text und Bilder können leicht unscharf wirken.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, Video und Medien
site-fp-audio-noise-label = Audio-Rauschen
site-fp-audio-noise-note = Fügt dem Audio, das Websites analysieren oder offline berechnen, eine unhörbare Änderung hinzu. Audio-Werkzeuge messen Pegel möglicherweise minimal zu niedrig.
site-fp-voices-label = Nur Standardstimmen des Systems
site-fp-voices-note = Die Vorlesefunktion verwendet die systemeigenen Stimmen für Ihre Sprache. Stimmen, die Sie hinzugefügt haben, und Stimmen für andere Sprachen werden nicht angeboten.
site-fp-vstats-label = Video-Bildstatistik
site-fp-vstats-note = Verbirgt die Zahl ausgelassener Bilder. Streaming-Websites wählen die Qualität möglicherweise weniger gut.
site-fp-merr-label = Text von Medienfehlern
site-fp-merr-note = Medienfehler liefern allgemeine Meldungen. Player zeigen möglicherweise weniger hilfreiche Fehler.
site-fp-captions-label = Laden von Untertiteln
site-fp-captions-note = Untertiteldateien werden wie andere Seiteninhalte geladen. Bei manchen Playern erscheinen die Untertitel möglicherweise nicht.
site-fp-devices-label = Gleichbleibende Geräteliste vor der Berechtigung
site-fp-devices-note = Websites sehen eine Kamera und ein Mikrofon, bis Sie diese Art von Gerät erlauben. Die Geräteauswahl zeigt die vollständige Liste einer Art erst, nachdem Sie die Art erlaubt haben.
site-fp-hwdec-label = Vereinheitlichte Hardware-Dekodierung und DRM
site-fp-hwdec-note = Meldet Standard-Videodekodierung und verbirgt Hardware-DRM. Streaming-Dienste wählen möglicherweise eine niedrigere Qualität oder Auflösung.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Sprache und Region
site-fp-all-languages-label = Websites alle Ihre Sprachen mitteilen
site-fp-all-languages-note = Websites können dadurch Ihre anderen Sprachen anbieten, und Sie sind leichter zu verfolgen. Solange diese Einstellung deaktiviert ist, sehen Websites nur Ihre erste Sprache.
site-fp-tz-label = Vorgetäuschte Zeitzone
site-fp-tz-note = Meldet Ihre Zeitzone als UTC. Kalender und Buchungs-Websites zeigen möglicherweise falsche Zeiten.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Hardware und Geräte
site-fp-real-cores-label = Echte Anzahl der CPU-Kerne melden
site-fp-real-cores-note = Aufwendige Web-Apps laufen möglicherweise schneller, und Sie sind leichter zu verfolgen. Solange diese Einstellung deaktiviert ist, sieht jede Website eine andere Anzahl zwischen der Hälfte Ihrer Kerne und allen Ihren Kernen.
site-fp-touch-label = Berührungspunkte zusammengefasst
site-fp-touch-note = Meldet Touch-Unterstützung nur als Ja oder Nein. Keine bekannten Probleme.
site-fp-radius-label = Berührungsradius und -druck auf null
site-fp-radius-note = Verbirgt Fingergröße und Druck. Zeichen-Apps verlieren den Berührungsdruck.
site-fp-pdf-label = PDF-Betrachter-Kennzeichen
site-fp-pdf-note = Websites sehen immer einen integrierten PDF-Betrachter. Keine bekannten Probleme.
site-fp-gp-id-label = Allgemeine Gamepad-Kennungen
site-fp-gp-id-note = Standard-Gamepads melden einen allgemeinen Namen. Ein Spiel zeigt möglicherweise nicht den Namen Ihres Controllers.
site-fp-perm-states-label = Berechtigungsstatus
site-fp-perm-states-note = Berechtigungen, die Sie für jede Website blockieren, erscheinen als noch nicht abgefragt. Eine Website fragt möglicherweise nach einer Berechtigung, die Sie überall blockieren.
site-fp-gp-block-label = Gamepads blockiert
site-fp-gp-block-note = Websites können keine Gamepads verwenden. Browserspiele erkennen Ihren Controller nicht.
site-fp-pen-label = Stiftdruck und -neigung vereinheitlicht
site-fp-pen-note = Stifte melden festen Druck und feste Neigung. Zeichen-Apps verlieren den Stiftdruck.
site-fp-kb-label = Vorgetäuschte Tastaturbelegung
site-fp-kb-note = Meldet eine Standard-Tastaturbelegung. Spiele und Tastenkombinationen zeigen möglicherweise die falschen Tasten.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Zeitmessung
site-fp-timers-label = Gröbere Timer
site-fp-timers-note = Rundet Timer gröber. Animationen, Spiele und Benchmarks können ruckeln.
site-fp-fps-label = Begrenzung auf 60 Hz
site-fp-fps-note = Begrenzt Animationen auf 60 Bilder pro Sekunde. Bildschirme mit hoher Bildwiederholfrequenz wirken weniger flüssig.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Netzwerk
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (Anrufe im Browser)
site-fp-webrtc-on-label = Anrufe erlauben
site-fp-webrtc-on-note = Anrufe und Videochats funktionieren. Websites sehen Ihre lokale Netzwerkadresse nicht.
site-fp-webrtc-proxy-label = Nur über Ihren Proxy
site-fp-webrtc-proxy-note = Anrufe werden nur über Ihren Proxy verbunden, und nur, wenn der Dienst ein Relay anbietet, das über den Proxy erreichbar ist. Ohne Proxy kommen keine Anrufe zustande.
site-fp-webrtc-off-label = Blockieren
site-fp-webrtc-off-note = Websites können WebRTC nicht verwenden. Anrufe und Videochats im Browser funktionieren nicht.
site-fp-rtc-proxy-label = WebRTC umgeht nie einen Proxy
site-fp-rtc-proxy-note = Auch Anrufe laufen über Ihren Proxy. Hinter einem Proxy werden Anrufe möglicherweise langsamer verbunden.
site-fp-partition-label = Proxy-Verbindungen getrennt
site-fp-partition-note = Jede Website erhält eigene Proxy-Verbindungen. Seiten laden möglicherweise etwas langsamer.
site-fp-prefetch-label = Vorabladen deaktiviert
site-fp-prefetch-note = { -brand-short-name } lädt Links nicht, bevor Sie darauf klicken. Seiten öffnen sich möglicherweise einen Moment später.
site-fp-encrypted-dns-label = Verschlüsseltes DNS
site-fp-encrypted-dns-note = { -brand-short-name } schlägt Websites über einen verschlüsselten Resolver nach. Filter im Router funktionieren nicht mehr. Ein Name in Ihrem Heim- oder Firmennetzwerk funktioniert erst wieder, wenn Sie den Namen unter Sicheres DNS › Interne Namen hinzufügen.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Datenschutzsignale
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Fordert Websites auf, Ihre Daten nicht zu verkaufen oder weiterzugeben. Mancherorts sind Websites gesetzlich verpflichtet, die Aufforderung zu beachten.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Bittet Websites, Sie nicht zu verfolgen. Nichts verpflichtet Websites, die Bitte zu beachten, und nur wenige tun es.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Kompatibilität
site-fp-moz-compat-label = Kompatibilitätskorrekturen von Mozilla
site-fp-moz-compat-note = Schwächt den Schutz auf den Websites von Google und Bing, nach einer Liste, die Mozilla veröffentlicht. Diese Websites funktionieren dadurch möglicherweise besser, können Ihr Gerät aber auch leichter wiedererkennen.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Die Website liest Canvas- und WebGL-Bilder ohne Rauschen.
site-fp-exception-fonts-label = Installierte Schriftarten
site-fp-exception-fonts-note = Die Website sieht Schriftarten, die Sie installiert haben.
site-fp-exception-voices-label = Alle Sprachstimmen
site-fp-exception-voices-note = Die Website kann mit jeder Stimme Ihres Systems vorlesen.
site-fp-exception-languages-label = Alle Ihre Sprachen
site-fp-exception-languages-note = Die Website sieht jede Sprache, die Sie eingestellt haben.
site-fp-exception-gpu-timing-label = WebGPU-Zeitstempelabfragen
site-fp-exception-gpu-timing-note = Die Website kann GPU-Arbeit genau messen.
site-fp-exception-audio-label = Standard-Audiohardware
site-fp-exception-audio-note = Die Website sieht eine standardmäßige Abtastrate, Ausgabelatenz und Kanalanzahl.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Fingerprinting-Ausnahmen funktionieren nur für Websites mit einem Namen, nicht für eine Adresse wie diese.
