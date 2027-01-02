# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Skicka feedback
# The name of the field the message is typed in.
feedback-message-label = Meddelande
feedback-message-placeholder = Ett problem, en idé, vad som helst. Om något gick fel, vad höll du på med?
feedback-email = E-post (valfritt)
feedback-reply-title = Lägg till din e-postadress om du vill ha hjälp
feedback-reply-body = Utan din e-postadress kan vi inte svara eller hjälpa dig att felsöka. Vi svarar alla som lägger till en e-postadress.
feedback-privacy-note = { -brand-short-name } skickar bara det som står i listan här. Inget i rapporten identifierar dig om du inte lägger till din e-postadress, och servern som tar emot rapporten sparar inte din IP-adress.
feedback-cancel = Avbryt
feedback-send = Skicka
feedback-sending = Skickar…
# The Send button after a send has failed.
feedback-send-again = Skicka igen
feedback-close = Stäng
feedback-thanks = Tack, din feedback har skickats.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Referens: { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Skicka rapport…
feedback-report-sent = Rapporten skickad

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Skickas med din feedback
feedback-list-meta =
    { $count ->
        [one] { $count } objekt · { $size }
       *[other] { $count } objekt · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Skickas alltid
# A mark on a crash that was sent before.
feedback-tag-sent = Skickad
feedback-too-large = För stor för att skickas
# Opens an item to show exactly what would be sent.
feedback-view = Visa

## An item opened with View

feedback-back = Tillbaka
feedback-view-meta = { $size } · exakt som det skickas
feedback-view-meta-too-large = { $size } · för stor för att skickas
feedback-crash-explanation = En kraschdump är binär, så här visas vad kraschdumpen innehåller. Om kraschdumpen skickas, skickas den exakt som den ligger på disken.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Storlek
feedback-crash-time = Tid
# The kind of process that crashed.
feedback-crash-process = Process
feedback-crash-id = Krasch-id
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Bibliotek som processen hade laddat
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Bibliotek som processen hade laddat · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Kraschens anteckningar, som skickas med kraschdumpen som extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Det gick inte att nå feedbackservern för { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } kunde inte ansluta till feedback.sval.app. Kontrollera din internetanslutning och eventuella proxy- eller brandväggsinställningar och skicka sedan igen.
feedback-offline-title = Du är offline
feedback-offline-body = Anslut till internet och skicka sedan igen. Ditt meddelande och dina val finns kvar.
feedback-server-title = Feedbackservern för { -brand-short-name } hade ett problem
feedback-server-body = feedback.sval.app svarade med fel { $status }. Felet ligger hos { -brand-short-name }. Försök igen om några minuter.
feedback-server-body-no-status = feedback.sval.app svarade inte. Felet ligger hos { -brand-short-name }. Försök igen om några minuter.
feedback-rejected-title = Feedbackservern för { -brand-short-name } tog inte emot rapporten
# Under feedback-rejected-title.
feedback-rejected-body = Feedbackservern svarade med fel { $status }.
feedback-rejected-body-no-status = Feedbackservern tog inte emot rapporten.
feedback-collect-title = Det gick inte att sammanställa rapporten
feedback-collect-body = { -brand-short-name } kunde inte sammanställa det som skickas med din feedback.
feedback-try-again = Försök igen

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Version av { -brand-short-name } och ditt system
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
    { -brand-short-name } { $version }, bygge { $build }, kanalen { $channel } · { $rosetta ->
        [true] { $os } på { $arch }, under Rosetta
       *[false] { $os } på { $arch }
    } · { $troubleshoot ->
        [true] i felsökningsläge
       *[false] inte i felsökningsläge
    } · { $locale }
feedback-part-log = Fellogg för { -brand-short-name }
feedback-part-log-description = Varningar och fel som { -brand-short-name } och webbläsarens egen kod nyligen har skrivit. Inga adresser, sökvägar eller namn.
feedback-part-state = Tillstånd för { -brand-short-name }
feedback-part-state-description = Om synkronisering och Crosslink Sync fungerar, dina skyddsinställningar, din senaste uppdatering och hur länge { -brand-short-name } har varit igång. Antal enheter, fönster, Workspaces, grupper, Splits, flikar, pins, Favoriter och parkopplade agenter. Inga namn, titlar eller adresser.
feedback-part-system = Minne, disk och skrivbord
feedback-part-system-description = Den här enhetens avrundade minne och lediga diskutrymme samt antalet processer som { -brand-short-name } kör och hur mycket minne processerna använder. På Linux: din skrivbordsmiljö, Wayland eller X11 och paketet som { -brand-short-name } installerades från.
feedback-part-prefs = Webbläsarinställningar som du har ändrat
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Namn och värde för varje inställning som inte längre har sitt standardvärde, till exempel browser.startup.page = 3. En inställning som innehåller text, som din startsida, visas bara som ”(changed)”.
feedback-part-extensions = Installerade tillägg · { $count }
feedback-part-extensions-description = Namn, id, version, om varje tillägg är på och om tillägget fungerar med { -brand-short-name }. Inte tilläggens filer eller inställningar.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Namn, id, version, om varje tillägg är på och om tillägget fungerar med { -brand-short-name }. Inte tilläggens filer eller inställningar.
feedback-part-extensions-description-more = { $names } och { $more } till. Namn, id, version, om varje tillägg är på och om tillägget fungerar med { -brand-short-name }. Inte tilläggens filer eller inställningar.
feedback-part-graphics = Grafikkort och drivrutin
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } med { $compositor } och drivrutinens version. Vilka funktioner för hårdvaruacceleration som är avstängda eller inte fungerar samt storlek, uppdateringsfrekvens, skalning och HDR-status för varje skärm.
feedback-part-graphics-description-no-gpu = Ditt grafikkort med { $compositor } och drivrutinens version. Vilka funktioner för hårdvaruacceleration som är avstängda eller inte fungerar samt storlek, uppdateringsfrekvens, skalning och HDR-status för varje skärm.
feedback-part-graphics-description-no-compositor = { $gpu } med sin kompositör och drivrutinens version. Vilka funktioner för hårdvaruacceleration som är avstängda eller inte fungerar samt storlek, uppdateringsfrekvens, skalning och HDR-status för varje skärm.
feedback-part-graphics-description-unknown = Ditt grafikkort med sin kompositör och drivrutinens version. Vilka funktioner för hårdvaruacceleration som är avstängda eller inte fungerar samt storlek, uppdateringsfrekvens, skalning och HDR-status för varje skärm.
feedback-part-crashes = Kraschlista · { $count }
feedback-part-crashes-description = Id och tid för varje krasch på senare tid. Inte själva kraschdumparna.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Kraschdump från webbläsaren · { $time }
feedback-crash-title-content = Kraschdump från en flik · { $time }
feedback-crash-title-other = Kraschdump från processen { $process } · { $time }
feedback-crash-description-main = En kopia av minnet i huvudprocessen i { -brand-short-name } och de bibliotek som processen hade laddat.
feedback-crash-description-content = En kopia av den kraschade flikens minne och de bibliotek som fliken hade laddat.
feedback-crash-description-other = En kopia av minnet i den kraschade processen { $process } och de bibliotek som processen hade laddat.
# A warning under a crash snapshot's description.
feedback-crash-warning = Kan innehålla delar av sidor som du hade öppna.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Krasch · { $time }
feedback-crash-sent-description = Redan skickad från kraschdialogen som visades efter den här kraschen.
