# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Feedback verzenden
# The name of the field the message is typed in.
feedback-message-label = Bericht
feedback-message-placeholder = Een probleem, een idee, wat dan ook. Als er iets misging, wat was u dan aan het doen?
feedback-email = E-mail (optioneel)
feedback-reply-title = Voeg uw e-mailadres toe als u hulp wilt
feedback-reply-body = Zonder uw e-mailadres kunnen we niet antwoorden of u helpen het probleem op te lossen. We antwoorden iedereen die een e-mailadres toevoegt.
feedback-privacy-note = { -brand-short-name } verzendt alleen wat hier wordt vermeld. Niets in het rapport identificeert u, tenzij u uw e-mailadres toevoegt, en de server van { -brand-short-name } bewaart uw IP-adres niet.
feedback-cancel = Annuleren
feedback-send = Verzenden
feedback-sending = Verzenden…
# The Send button after a send has failed.
feedback-send-again = Opnieuw verzenden
feedback-close = Sluiten
feedback-thanks = Bedankt, uw feedback is verzonden.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referentie: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Rapport verzenden…
feedback-report-sent = Rapport verzonden

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Verzonden met uw feedback
feedback-list-meta =
    { $count ->
        [one] { $count } item · { $size }
       *[other] { $count } items · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Altijd verzonden
# A mark on a crash that was sent before.
feedback-tag-sent = Verzonden
feedback-too-large = Te groot om te verzenden
# Opens an item to show exactly what would be sent.
feedback-view = Bekijken

## An item opened with View

feedback-back = Terug
feedback-view-meta = { $size } · precies zoals verzonden
feedback-view-meta-too-large = { $size } · te groot om te verzenden
feedback-crash-explanation = Een crashmomentopname is binair, dus dit toont wat er in de momentopname zit. Als de momentopname wordt verzonden, gaat de momentopname precies zo mee als het bestand op de schijf.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Grootte
feedback-crash-time = Tijd
# The kind of process that crashed.
feedback-crash-process = Proces
feedback-crash-id = Crash-ID
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Bibliotheken die het proces had geladen
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Bibliotheken die het proces had geladen · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = De annotaties van de crash, met de momentopname verzonden als extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Kan de feedbackserver van { -brand-short-name } niet bereiken
feedback-unreachable-body = { -brand-short-name } kon geen verbinding maken met feedback.sval.app. Controleer uw internetverbinding en eventuele proxy- of firewallinstellingen, en verzend opnieuw.
feedback-offline-title = U bent offline
feedback-offline-body = Maak verbinding met internet en verzend opnieuw. Uw bericht en keuzes blijven bewaard.
feedback-server-title = De feedbackserver van { -brand-short-name } had een probleem
feedback-server-body = feedback.sval.app antwoordde met fout { $status }. Dit ligt aan de kant van { -brand-short-name }. Probeer het over een paar minuten opnieuw.
feedback-server-body-no-status = feedback.sval.app antwoordde niet. Dit ligt aan de kant van { -brand-short-name }. Probeer het over een paar minuten opnieuw.
feedback-rejected-title = De feedbackserver van { -brand-short-name } heeft het rapport niet geaccepteerd
# Under feedback-rejected-title.
feedback-rejected-body = De feedbackserver antwoordde met fout { $status }.
feedback-rejected-body-no-status = De feedbackserver heeft het rapport niet geaccepteerd.
feedback-collect-title = Kan het rapport niet samenstellen
feedback-collect-body = { -brand-short-name } kon niet samenstellen wat met uw feedback wordt verzonden.
feedback-try-again = Opnieuw proberen

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Versie van { -brand-short-name } en uw systeem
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
    { -brand-short-name } { $version }, build { $build }, kanaal { $channel } · { $rosetta ->
        [true] { $os } op { $arch }, onder Rosetta
       *[false] { $os } op { $arch }
    } · { $troubleshoot ->
        [true] in Probleemoplossingsmodus
       *[false] niet in Probleemoplossingsmodus
    } · { $locale }
feedback-part-log = Foutenlogboek van { -brand-short-name }
feedback-part-log-description = Recente waarschuwingen en fouten die door { -brand-short-name } en door de eigen code van de browser zijn geschreven. Geen adressen, bestandspaden of namen.
feedback-part-state = Status van { -brand-short-name }
feedback-part-state-description = Of synchronisatie en Crosslink Sync werken, uw beschermingsinstellingen, uw laatste update en hoe lang { -brand-short-name } al actief is. Aantallen van uw apparaten, vensters, Workspaces, groepen, Splits, tabbladen, pins, Favorieten en gekoppelde agents. Geen namen, titels of adressen.
feedback-part-system = Geheugen, schijf en bureaublad
feedback-part-system-description = Het afgeronde geheugen en de vrije schijfruimte van dit apparaat, en het aantal processen van { -brand-short-name } en hun geheugengebruik. Op Linux uw bureaubladomgeving, Wayland of X11, en het pakket van { -brand-short-name }.
feedback-part-prefs = Browserinstellingen die u hebt gewijzigd
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = De naam en waarde van elke instelling die niet meer op de standaardwaarde staat, zoals browser.startup.page = 3. Een instelling die tekst bevat, zoals uw startpagina, wordt alleen als "(changed)" getoond.
feedback-part-extensions = Geïnstalleerde extensies · { $count }
feedback-part-extensions-description = Naam, ID, versie, of elke extensie is ingeschakeld en of deze met { -brand-short-name } werkt. Niet de bestanden of instellingen van de extensies.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Naam, ID, versie, of elke extensie is ingeschakeld en of deze met { -brand-short-name } werkt. Niet de bestanden of instellingen van de extensies.
feedback-part-extensions-description-more = { $names } en nog { $more }. Naam, ID, versie, of elke extensie is ingeschakeld en of deze met { -brand-short-name } werkt. Niet de bestanden of instellingen van de extensies.
feedback-part-graphics = Grafische kaart en stuurprogramma
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } met { $compositor }, en de versie van het stuurprogramma. Welke functies voor hardwareversnelling zijn uitgeschakeld of mislukken, en de grootte, vernieuwingsfrequentie, schaling en HDR-status van elk beeldscherm.
feedback-part-graphics-description-no-gpu = Uw grafische kaart met { $compositor }, en de versie van het stuurprogramma. Welke functies voor hardwareversnelling zijn uitgeschakeld of mislukken, en de grootte, vernieuwingsfrequentie, schaling en HDR-status van elk beeldscherm.
feedback-part-graphics-description-no-compositor = { $gpu } met de bijbehorende compositor, en de versie van het stuurprogramma. Welke functies voor hardwareversnelling zijn uitgeschakeld of mislukken, en de grootte, vernieuwingsfrequentie, schaling en HDR-status van elk beeldscherm.
feedback-part-graphics-description-unknown = Uw grafische kaart met de bijbehorende compositor, en de versie van het stuurprogramma. Welke functies voor hardwareversnelling zijn uitgeschakeld of mislukken, en de grootte, vernieuwingsfrequentie, schaling en HDR-status van elk beeldscherm.
feedback-part-crashes = Crashlijst · { $count }
feedback-part-crashes-description = De ID en het tijdstip van elke recente crash. Niet de momentopnamen zelf.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Crashmomentopname van browser · { $time }
feedback-crash-title-content = Crashmomentopname van tabblad · { $time }
feedback-crash-title-other = Crashmomentopname van { $process }-proces · { $time }
feedback-crash-description-main = Een kopie van het geheugen van het hoofdproces van { -brand-short-name }, en de bibliotheken die het proces had geladen.
feedback-crash-description-content = Een kopie van het geheugen van het gecrashte tabblad, en de bibliotheken die het tabblad had geladen.
feedback-crash-description-other = Een kopie van het geheugen van het gecrashte { $process }-proces, en de bibliotheken die het proces had geladen.
# A warning under a crash snapshot's description.
feedback-crash-warning = Kan delen bevatten van pagina’s die u open had.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Crash · { $time }
feedback-crash-sent-description = Al verzonden vanuit het crashvenster dat na deze crash verscheen.
