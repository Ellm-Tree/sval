# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Feedback senden
# The name of the field the message is typed in.
feedback-message-label = Nachricht
feedback-message-placeholder = Ein Problem, eine Idee, was auch immer. Falls etwas schiefgegangen ist: Was haben Sie gerade gemacht?
feedback-email = E-Mail (optional)
feedback-reply-title = Geben Sie Ihre E-Mail-Adresse an, wenn Sie Hilfe möchten
feedback-reply-body = Ohne Ihre E-Mail-Adresse können wir Ihnen nicht antworten und nicht bei der Fehlerbehebung helfen. Wir antworten jedem, der eine E-Mail-Adresse angibt.
feedback-privacy-note = { -brand-short-name } sendet nur, was hier aufgeführt ist. Nichts im Bericht identifiziert Sie, solange Sie keine E-Mail-Adresse angeben, und der Server von { -brand-short-name } speichert Ihre IP-Adresse nicht.
feedback-cancel = Abbrechen
feedback-send = Senden
feedback-sending = Wird gesendet…
# The Send button after a send has failed.
feedback-send-again = Erneut senden
feedback-close = Schließen
feedback-thanks = Danke, Ihr Feedback wurde gesendet.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referenz: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Bericht senden…
feedback-report-sent = Bericht gesendet

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Wird mit Ihrem Feedback gesendet
feedback-list-meta =
    { $count ->
        [one] { $count } Element · { $size }
       *[other] { $count } Elemente · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Wird immer gesendet
# A mark on a crash that was sent before.
feedback-tag-sent = Gesendet
feedback-too-large = Zu groß zum Senden
# Opens an item to show exactly what would be sent.
feedback-view = Ansehen

## An item opened with View

feedback-back = Zurück
feedback-view-meta = { $size } · genau wie gesendet
feedback-view-meta-too-large = { $size } · zu groß zum Senden
feedback-crash-explanation = Ein Absturzabbild ist binär, daher steht hier, was das Absturzabbild enthält. Wird das Absturzabbild gesendet, dann genau so, wie es auf dem Datenträger liegt.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Größe
feedback-crash-time = Zeitpunkt
# The kind of process that crashed.
feedback-crash-process = Prozess
feedback-crash-id = Absturz-ID
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Vom Prozess geladene Bibliotheken
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Vom Prozess geladene Bibliotheken · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Die Anmerkungen zum Absturz, mit dem Absturzabbild als extra.json gesendet

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Der Feedback-Server von { -brand-short-name } war nicht erreichbar
feedback-unreachable-body = { -brand-short-name } konnte keine Verbindung zu feedback.sval.app herstellen. Überprüfen Sie Ihre Internetverbindung sowie die Proxy- und Firewall-Einstellungen und senden Sie dann erneut.
feedback-offline-title = Sie sind offline
feedback-offline-body = Stellen Sie eine Internetverbindung her und senden Sie dann erneut. Ihre Nachricht und Ihre Auswahl bleiben erhalten.
feedback-server-title = Beim Feedback-Server von { -brand-short-name } trat ein Problem auf
feedback-server-body = feedback.sval.app hat mit dem Fehler { $status } geantwortet. Das Problem liegt bei { -brand-short-name }. Versuchen Sie es in einigen Minuten erneut.
feedback-server-body-no-status = feedback.sval.app hat nicht geantwortet. Das Problem liegt bei { -brand-short-name }. Versuchen Sie es in einigen Minuten erneut.
feedback-rejected-title = Der Feedback-Server von { -brand-short-name } hat den Bericht nicht angenommen
# Under feedback-rejected-title.
feedback-rejected-body = Der Feedback-Server hat mit dem Fehler { $status } geantwortet.
feedback-rejected-body-no-status = Der Feedback-Server hat den Bericht nicht angenommen.
feedback-collect-title = Der Bericht konnte nicht zusammengestellt werden
feedback-collect-body = { -brand-short-name } konnte nicht zusammenstellen, was mit Ihrem Feedback gesendet wird.
feedback-try-again = Erneut versuchen

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = { -brand-short-name }-Version und Ihr System
# Variables:
#   $version (String) - The version, such as "1.0".
#   $build (String) - The build's number.
#   $channel (String) - The update channel, such as "release".
#   $os (String) - The operating system and its version.
#   $arch (String) - The processor's kind, such as "aarch64".
#   $rosetta (String) - "true" when running under Apple's Rosetta.
#   $troubleshoot (String) - "true" in Troubleshoot Mode.
#   $locale (String) - The language, such as "en-US".
feedback-part-about-description =
    { -brand-short-name } { $version }, Build { $build }, Kanal { $channel } · { $rosetta ->
        [true] { $os } auf { $arch }, unter Rosetta
       *[false] { $os } auf { $arch }
    } · { $troubleshoot ->
        [true] im Fehlerbehebungsmodus
       *[false] nicht im Fehlerbehebungsmodus
    } · { $locale }
feedback-part-log = Fehlerprotokoll von { -brand-short-name }
feedback-part-log-description = Aktuelle Warnungen und Fehler, die { -brand-short-name } und der eigene Code des Browsers geschrieben haben. Keine Adressen, Dateipfade oder Namen.
feedback-part-state = Zustand von { -brand-short-name }
feedback-part-state-description = Ob die Synchronisation und Crosslink Sync funktionieren, Ihre Schutzeinstellungen, Ihr letztes Update und wie lange { -brand-short-name } schon läuft. Die Anzahl Ihrer Geräte, Fenster, Workspaces, Gruppen, Splits, Tabs, Pins, Favoriten und gekoppelten Agenten. Keine Namen, Titel oder Adressen.
feedback-part-system = Arbeitsspeicher, Festplatte und Desktop
feedback-part-system-description = Der gerundete Arbeitsspeicher und der freie Festplattenspeicher dieses Geräts sowie die Anzahl und der Speicherverbrauch der Prozesse von { -brand-short-name }. Unter Linux außerdem Ihre Desktop-Umgebung, Wayland oder X11 und das Paket von { -brand-short-name }.
feedback-part-prefs = Von Ihnen geänderte Browser-Einstellungen
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Name und Wert jeder Einstellung, die nicht mehr auf dem Standardwert steht, zum Beispiel browser.startup.page = 3. Eine Einstellung, die Text enthält, etwa Ihre Startseite, erscheint nur als „(changed)“.
feedback-part-extensions = Installierte Erweiterungen · { $count }
feedback-part-extensions-description = Name, ID, Version, ob die Erweiterung aktiviert ist und ob sie mit { -brand-short-name } funktioniert. Nicht die Dateien der Erweiterungen und nicht deren Einstellungen.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Name, ID, Version, ob die Erweiterung aktiviert ist und ob sie mit { -brand-short-name } funktioniert. Nicht die Dateien der Erweiterungen und nicht deren Einstellungen.
feedback-part-extensions-description-more = { $names } und { $more } weitere. Name, ID, Version, ob die Erweiterung aktiviert ist und ob sie mit { -brand-short-name } funktioniert. Nicht die Dateien der Erweiterungen und nicht deren Einstellungen.
feedback-part-graphics = Grafikkarte und Treiber
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } mit { $compositor } und die Treiberversion. Welche Funktionen der Hardwarebeschleunigung deaktiviert sind oder nicht funktionieren, außerdem Größe, Bildwiederholrate, Skalierung und HDR-Status jedes Bildschirms.
feedback-part-graphics-description-no-gpu = Ihre Grafikkarte mit { $compositor } und die Treiberversion. Welche Funktionen der Hardwarebeschleunigung deaktiviert sind oder nicht funktionieren, außerdem Größe, Bildwiederholrate, Skalierung und HDR-Status jedes Bildschirms.
feedback-part-graphics-description-no-compositor = { $gpu } mit dem zugehörigen Compositor und die Treiberversion. Welche Funktionen der Hardwarebeschleunigung deaktiviert sind oder nicht funktionieren, außerdem Größe, Bildwiederholrate, Skalierung und HDR-Status jedes Bildschirms.
feedback-part-graphics-description-unknown = Ihre Grafikkarte mit dem zugehörigen Compositor und die Treiberversion. Welche Funktionen der Hardwarebeschleunigung deaktiviert sind oder nicht funktionieren, außerdem Größe, Bildwiederholrate, Skalierung und HDR-Status jedes Bildschirms.
feedback-part-crashes = Absturzliste · { $count }
feedback-part-crashes-description = ID und Zeitpunkt jedes kürzlichen Absturzes. Nicht die Absturzabbilder selbst.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Absturzabbild des Browsers · { $time }
feedback-crash-title-content = Absturzabbild eines Tabs · { $time }
feedback-crash-title-other = Absturzabbild des Prozesses { $process } · { $time }
feedback-crash-description-main = Eine Kopie des Arbeitsspeichers des Hauptprozesses von { -brand-short-name } und die Bibliotheken, die der Prozess geladen hatte.
feedback-crash-description-content = Eine Kopie des Arbeitsspeichers des abgestürzten Tabs und die Bibliotheken, die der Tab geladen hatte.
feedback-crash-description-other = Eine Kopie des Arbeitsspeichers des abgestürzten Prozesses { $process } und die Bibliotheken, die der Prozess geladen hatte.
# A warning under a crash snapshot's description.
feedback-crash-warning = Kann Teile von Seiten enthalten, die Sie geöffnet hatten.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Absturz · { $time }
feedback-crash-sent-description = Bereits über den Absturzdialog gesendet, der nach diesem Absturz erschien.
