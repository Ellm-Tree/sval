# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Öppna flikar
launcher-section-favorites =
    .label = Pins och Favoriter
launcher-section-history =
    .label = Historik
launcher-section-suggestions =
    .label = Sökförslag

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Senaste flikar

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Ofta besökta webbplatser

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Senaste sökningar

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Kalkylator
launcher-section-convert =
    .label = Omvandla
launcher-section-date =
    .label = Datum
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Sök
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Senaste beräkningar

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, i { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = { -brand-short-name }-kommandon

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Gå till { $name }
launcher-command-go-to-workspace-synonyms = workspace, arbetsyta, växla, byt
launcher-command-go-to-workspace-description = Visa Workspacens flikar i det här fönstret
launcher-command-next-workspace = Nästa Workspace
launcher-command-next-workspace-synonyms = byt workspace, växla workspace, framåt, arbetsyta, space
launcher-command-next-workspace-description = Visa nästa Workspace i din lista i det här fönstret
launcher-command-previous-workspace = Föregående Workspace
launcher-command-previous-workspace-synonyms = byt workspace, växla workspace, bakåt, tillbaka, arbetsyta, space
launcher-command-previous-workspace-description = Visa föregående Workspace i din lista i det här fönstret
launcher-command-new-workspace = Ny Workspace
launcher-command-new-workspace-synonyms = lägg till workspace, skapa workspace, arbetsyta, space
launcher-command-new-workspace-description = Börja på en tom Workspace för en ny uppsättning flikar
launcher-command-rename-workspace = Byt namn på Workspace
launcher-command-rename-workspace-synonyms = redigera workspace, namn, färg, emoji, arbetsyta
launcher-command-rename-workspace-description = Ändra namn, färg och emoji för denna Workspace
launcher-command-move-tab = Flytta den här fliken till…
launcher-command-move-tab-synonyms = skicka flik, workspace, arbetsyta
launcher-command-move-tab-description = Skicka fliken du är på till en annan Workspace
launcher-command-rename-tab = Byt namn på den här fliken
launcher-command-rename-tab-synonyms = namn, titel, etikett
launcher-command-rename-tab-description = Ge fliken ett eget namn
launcher-command-remove-tab-name = Ta bort den här flikens namn
launcher-command-remove-tab-name-synonyms = rensa namn, återställ namn, ångra namnbyte, sidtitel, använd titel
launcher-command-remove-tab-name-description = Visa sidans titel på fliken igen
launcher-command-pin = Fäst den här fliken
launcher-command-pin-synonyms = behåll, nåla, pin, pinna
launcher-command-pin-description = Gör fliken till en pin ovanför dina flikar i alla Workspaces
launcher-command-pin-here = Fäst den här fliken i denna Workspace
launcher-command-pin-here-synonyms = behåll, nåla, pin, bara här, denna workspace
launcher-command-pin-here-description = Gör fliken till en pin ovanför dina flikar bara i denna Workspace
launcher-command-unpin = Flytta denna pin till Favoriter
launcher-command-unpin-synonyms = lösgör, ta bort pin, favorit, unpin
launcher-command-unpin-description = Lösgör sidan och behåll den i Favoriter
launcher-command-add-favorite = Lägg till i Favoriter
launcher-command-add-favorite-synonyms = bokmärke, bokmärk, stjärna, favorit, spara sida
launcher-command-add-favorite-description = Spara sidan i dina Favoriter
launcher-command-manage-favorites = Hantera Favoriter
launcher-command-manage-favorites-synonyms = bokmärken, ordna, redigera favoriter, bibliotek
launcher-command-manage-favorites-description = Flytta, byt namn på och ta bort många Favoriter på en gång
launcher-command-copy-address = Kopiera adress
launcher-command-copy-address-synonyms = url, länk, kopiera länk, webbadress
launcher-command-copy-address-description = Lägg sidans adress i urklipp
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Adressen kopierad
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Adresserna kopierade
launcher-command-copy-clean-address = Kopiera ren adress
launcher-command-copy-clean-address-synonyms = url, länk, kopiera länk, ren länk, rensa, spårning, utm
launcher-command-copy-clean-address-description = Kopiera sidans adress utan spårningsparametrar
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Ren adress kopierad
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Rena adresser kopierade
launcher-command-copy-markdown-link = Kopiera Markdown-länk
launcher-command-copy-markdown-link-synonyms = md, länk, kopiera länk, titel
launcher-command-copy-markdown-link-description = Kopiera sidans titel och adress som en Markdown-länk
launcher-command-unload-tab = Försätt den här fliken i viloläge
launcher-command-unload-tab-synonyms = vila, sova, sömn, minne, frigör, pausa, unload
launcher-command-unload-tab-description = Frigör flikens minne tills du går tillbaka till fliken
launcher-command-keep-tab-loaded = Håll den här fliken vaken
launcher-command-keep-tab-loaded-synonyms = håll laddad, aldrig viloläge, vaken, minne, bakgrund
launcher-command-keep-tab-loaded-description = Hindra { -brand-short-name } från att försätta fliken i viloläge
launcher-command-let-tab-unload = Låt den här fliken gå i viloläge
launcher-command-let-tab-unload-synonyms = håll vaken, håll laddad, vila, sova, minne, unload
launcher-command-let-tab-unload-description = Låt { -brand-short-name } försätta fliken i viloläge för att spara minne
launcher-command-duplicate = Duplicera flik
launcher-command-duplicate-synonyms = kopiera flik, klona, flik, tab
launcher-command-duplicate-description = Öppna en andra kopia av sidan i en ny flik
launcher-command-archive = Arkivera den här fliken
launcher-command-archive-synonyms = lägg undan, inaktiv, senare, arkiv
launcher-command-archive-description = Flytta fliken till Historik › Arkiverade flikar
launcher-command-reopen-tab = Återställ stängd flik
launcher-command-reopen-tab-synonyms = ångra stängning, återöppna flik, stängd flik
launcher-command-reopen-tab-description = Ta tillbaka fliken du stängde senast
launcher-command-mute = Ljud av för flik
launcher-command-mute-synonyms = ljud, tysta, tyst, stäng av ljud, mute
launcher-command-mute-description = Stäng av ljudet från fliken
launcher-command-unmute = Ljud på för flik
launcher-command-unmute-synonyms = ljud, slå på ljud, unmute
launcher-command-unmute-description = Slå på flikens ljud igen
launcher-command-reader-view = Läsarvy
launcher-command-reader-view-synonyms = läsa, läsning, artikel, läsläge
launcher-command-reader-view-description = Visa artikeln utan resten av webbplatsen runt omkring
launcher-command-split-with = Split med…
launcher-command-split-with-synonyms = split, sida vid sida, ruta, delad vy, dela
launcher-command-split-with-description = Visa fliken bredvid en annan flik i en Split
launcher-command-close-split = Stäng Split
launcher-command-close-split-synonyms = separera, dela upp, avsluta split
launcher-command-close-split-description = Dela upp Spliten i enskilda flikar
launcher-command-swap-panes = Byt plats på rutor
launcher-command-swap-panes-synonyms = vänd, byt sida, split, rutor
launcher-command-swap-panes-description = Byt sida på Splitens två flikar
launcher-command-toggle-panel = Visa eller dölj Workspace-panelen
launcher-command-toggle-panel-synonyms = sidofält, panel, workspace-panel, flikar, sidebar
launcher-command-toggle-panel-description = Visa eller dölj listan med dina flikar vid fönstrets sida
launcher-command-enter-full-screen = Öppna helskärm
launcher-command-enter-full-screen-synonyms = helskärm, fullskärm, presentation, fullscreen
launcher-command-enter-full-screen-description = Fyll hela skärmen med fönstret
launcher-command-exit-full-screen = Avsluta helskärm
launcher-command-exit-full-screen-synonyms = helskärm, fullskärm, lämna, återställ, fullscreen
launcher-command-exit-full-screen-description = Krymp fönstret så att det inte längre fyller skärmen
launcher-command-create-markup = Starta Markup
launcher-command-create-markup-synonyms = markup, anteckna, kommentera, markera, markering, anteckning, anteckningar, kommentar, uppgift, att göra, todo, feedback
launcher-command-create-markup-description = Markera text och fäst uppgifter och kommentarer på den här sidan
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Länken kopierad med Markup-anteckningar
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Den här sidan har för många anteckningar eller svar för att delas
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } kan dela upp till { $notes } anteckningar och { $replies } svar från en sida.
launcher-command-exit-markup = Avsluta Markup
launcher-command-exit-markup-synonyms = markup, anteckna, klar, lämna, avsluta
launcher-command-exit-markup-description = Sluta anteckna på den här sidan
launcher-command-enter-zero-g = Starta Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, svävande adressfält, uppslukande, utan distraktioner, fokus, glas
launcher-command-enter-zero-g-description = Dölj Workspace-panelen och låt adressfältet sväva över sidan
launcher-command-exit-zero-g = Avsluta Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, svävande adressfält, lämna, återställ, verktygsfält
launcher-command-exit-zero-g-description = Lägg tillbaka verktygsfältet och Workspace-panelen som du hade dem före Zero-G
launcher-command-site-privacy = Sekretess och säkerhet
launcher-command-site-privacy-synonyms = webbplats, spårare, behörigheter, sköld, skydd, integritet
launcher-command-site-privacy-description = Se vad { -brand-short-name } blockerar på webbplatsen och ändra webbplatsens skydd
launcher-command-site-settings = Webbplatsinställningar
launcher-command-site-settings-synonyms = behörigheter, kamera, mikrofon, position, plats, aviseringar, media, automatisk uppspelning, autoplay, javascript
launcher-command-site-settings-description = Välj vad webbplatsen får använda, som kameran och din position
launcher-command-style-site = Colorshift för den här webbplatsen
launcher-command-style-site-synonyms = colorshift, stil, färger, mörkt läge, dark mode, teckensnitt, typsnitt, tema, utseende
launcher-command-style-site-description = Ändra webbplatsens färger och teckensnitt
launcher-command-clear-site-data = Rensa webbplatsdata
launcher-command-clear-site-data-synonyms = kakor, cookies, logga ut, glöm webbplats
launcher-command-clear-site-data-description = Ta bort webbplatsens kakor och sparade data
launcher-command-block-javascript = Blockera JavaScript
launcher-command-block-javascript-description = Hindra skript från att köras på webbplatsen
launcher-command-allow-javascript = Tillåt JavaScript
launcher-command-allow-javascript-description = Låt skript köras på webbplatsen igen
launcher-command-javascript-synonyms = js, skript, javascript
launcher-command-give-back = Lämna tillbaka Workspace
launcher-command-give-back-synonyms = agent, lämna tillbaka kontrollen, återlämna
launcher-command-give-back-description = Lämna tillbaka Workspacen till agenten som du tog över från
launcher-command-agent-settings = Inställningar för agentåtkomst
launcher-command-agent-settings-synonyms = agenter, mcp, parkoppling, ai
launcher-command-agent-settings-description = Slå på agentåtkomst, anslut AI-appar och välj vad varje parkopplad agent får göra
launcher-command-settings-general = Inställningar för Allmänt
launcher-command-settings-general-description = Gör { -brand-short-name } till din standardwebbläsare och ändra startsida, språk och prestanda
launcher-command-settings-appearance = Inställningar för Utseende
launcher-command-settings-appearance-description = Ändra tema, fönsterlayout, adressfält, zoom, teckensnitt och kontrast
launcher-command-settings-tabs = Inställningar för Flikar
launcher-command-settings-tabs-description = Ändra när inaktiva flikar arkiveras och hur du växlar mellan flikar
launcher-command-settings-links = Inställningar för Länkar
launcher-command-settings-links-description = Välj var länkar från andra appar och på sidor öppnas
launcher-command-settings-search = Inställningar för Sök och Launcher
launcher-command-settings-search-description = Välj din sökmotor och vad Launchern föreslår
launcher-command-settings-downloads = Inställningar för Nedladdningar
launcher-command-settings-downloads-description = Välj var filer sparas och vad som öppnar varje typ av fil
launcher-command-settings-privacy = Inställningar för Sekretess och skydd
launcher-command-settings-privacy-description = Ändra blockering av annonser och spårare, skydd mot fingeravtrycksspårning och säkra anslutningar
launcher-command-settings-history = Inställningar för Historik och data
launcher-command-settings-history-description = Välj vad { -brand-short-name } kommer ihåg och rensa kakor och webbplatsdata
launcher-command-settings-passwords = Inställningar för Lösenord
launcher-command-settings-passwords-description = Välj din lösenordshanterare och hantera säkerhetsnycklar
launcher-command-settings-sites = Inställningar för Webbplatser
launcher-command-settings-sites-description = Se och ändra vad varje webbplats får använda
launcher-command-settings-sync = Inställningar för Synkronisering och enheter
launcher-command-settings-sync-description = Synkronisera dina Workspaces och se dina enheter
launcher-command-settings-keyboard = Inställningar för Tangentbordsgenvägar
launcher-command-settings-keyboard-description = Se och ändra tangentbordsgenvägarna i { -brand-short-name }
launcher-command-settings-synonyms = inställningar, alternativ, preferenser, preferences, options
launcher-command-downloads = Nedladdningar
launcher-command-downloads-synonyms = filer, nedladdat, hämtade filer, downloads
launcher-command-downloads-description = Se filerna du har laddat ner
launcher-command-extensions = Tillägg
launcher-command-extensions-synonyms = add-ons, addons, plugins, insticksprogram, extensions
launcher-command-extensions-description = Lägg till, ta bort och ställ in dina tillägg
launcher-command-new-peek = Nytt Peek-fönster
launcher-command-new-peek-synonyms = Peek, tillfällig, engångs
launcher-command-new-peek-description = Öppna en tom Peek för en sida som du inte vill behålla i en Workspace
launcher-command-private-window = Nytt privat fönster
launcher-command-private-window-synonyms = inkognito, incognito, privat surfning
launcher-command-private-window-description = Surfa utan att historik eller kakor sparas när du har stängt fönstret
launcher-command-print = Skriv ut
launcher-command-print-synonyms = skrivare, utskrift, print
launcher-command-print-description = Skicka sidan till en skrivare
launcher-command-save-pdf = Spara som PDF
launcher-command-save-pdf-synonyms = pdf, exportera
launcher-command-save-pdf-description = Öppna förhandsgranskningen av utskriften, inställd på att spara sidan som PDF
launcher-command-screenshot = Ta en skärmdump
launcher-command-screenshot-synonyms = skärmbild, skärmklipp, screenshot
launcher-command-screenshot-description = Spara hela eller en del av sidan som en bild
launcher-command-translate = Översätt text
launcher-command-translate-synonyms = språk, översättning
launcher-command-translate-description = Öppna en flik som översätter text som du skriver eller klistrar in
launcher-command-clear-history = Rensa historik
launcher-command-clear-history-synonyms = ta bort historik, radera historik, glöm, cache, kakor, cookies
launcher-command-clear-history-description = Välj vilken historik, vilka kakor och vilken cache som ska tas bort
launcher-command-restart = Starta om { -brand-short-name }
launcher-command-restart-synonyms = omstart, starta om
launcher-command-restart-description = Stäng och öppna { -brand-short-name } igen med dina flikar
launcher-command-inspect = Inspektera sida
launcher-command-inspect-synonyms = devtools, utvecklarverktyg, inspektör
launcher-command-inspect-description = Öppna utvecklarverktygen på sidan
launcher-command-view-source = Visa källkod
launcher-command-view-source-synonyms = källa, källkod, html
launcher-command-view-source-description = Visa sidans HTML
launcher-command-color-picker = Färgväljare
launcher-command-color-picker-synonyms = färg, pipett
launcher-command-color-picker-description = Välj en färg var som helst på sidan
launcher-command-history = Historik
launcher-command-history-synonyms = besökta, tidigare sidor, arkiv
launcher-command-history-description = Sök bland sidorna du har besökt

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Välj en Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Välj en flik
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Flikar
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Aktuell
launcher-choice-new-workspace = Ny Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Ny Workspace ”{ $name }”…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Tillbaka
    .title = Tillbaka

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Öppna
launcher-hint-search = Sök
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Öppna i ny flik
launcher-hint-search-new-tab = Sök i ny flik
launcher-hint-switch-tab = Växla till flik
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Växla till { $workspace }
launcher-hint-pin = Gå till pin
launcher-hint-favorite = Gå till favorit
launcher-hint-run = Kör
launcher-hint-choose = Välj
launcher-hint-move-here = Flytta hit
launcher-hint-split = Split
launcher-hint-create = Skapa
# On the answer card, which Enter copies.
launcher-hint-copy = Kopiera
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Använd

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Välj
launcher-foot-open = Öppna
launcher-foot-new-tab = Ny flik
launcher-foot-new-peek = Ny Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Öppna Workspace i nytt fönster
launcher-foot-split = Split
launcher-foot-split-with-tab = Split med den här fliken
launcher-foot-remove = Ta bort
launcher-foot-runs-anywhere = Kör det här kommandot var som helst
launcher-foot-no-shortcut = Ingen genväg
launcher-foot-opens-list = Öppnar en lista
launcher-foot-back = Tillbaka
launcher-foot-close = Stäng
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Andra former
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Senaste beräkningar

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Kopiera
    .aria-label = Kopiera svar
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Kopierat
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Skriv klart beräkningen för att uppdatera svaret

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binärt
launcher-answer-form-fraction = Bråk
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Avrundat
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Grundpotens
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Veckor
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Arbetsdagar

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Längd
launcher-answer-kind-mass = Vikt
launcher-answer-kind-speed = Hastighet
launcher-answer-kind-angle = Vinkel
launcher-answer-kind-force = Kraft
launcher-answer-kind-temperature = Temperatur
launcher-answer-kind-timezone = Tidszon
launcher-answer-kind-data = Datastorlek

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] dag
       *[other] dagar
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } vecka
       *[other] { $weeks } veckor
    }, { $days ->
        [one] { $days } dag
       *[other] { $days } dagar
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, i Workspace för { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Sök, gå till en flik eller kör ett kommando

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Öppna Launchern
launcher-keys-new-tab = Öppna i en ny flik
launcher-keys-new-peek = Öppna i en Peek
launcher-keys-split = Öppna bredvid den här fliken i en Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Tips: Tryck på <kbd>{ $key }</kbd> för att söka, växla flik eller köra ett kommando.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Välj vad Launchern listar medan du skriver och hur många rader av varje. Dra en rad för att ändra ordningen.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Rader med { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } skickar det du skriver till din standardsökmotor.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Saker som { -brand-short-name } kan göra, som Ny Workspace eller Kopiera ren adress.
# The switch under Search suggestions.
launcher-settings-private = Visa sökförslag även i privata fönster
