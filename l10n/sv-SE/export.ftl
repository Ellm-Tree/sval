# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Exporting Workspaces and Favorites to a file for another browser,
### restoring a backup of the Workspaces, and saving the sync key.

## The export's choices and its file
## Variables:
##   $browser (String) - The browser the file is for, such as "Chrome", or
##     export-target-other.
##   $day (String) - The day of the export, as "2026-12-30".

# Ends the list of browsers to export for.
export-target-other = En annan webbläsare
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (alla data)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Namnlös Workspace
export-untitled-group = Namnlös grupp
# The title of the window that picks where to save the file.
export-pick-title = Exportera
# The names of the file, before its extension.
export-file-name = { -brand-short-name } för { $browser } { $day }
export-file-name-complete = { -brand-short-name }-data { $day }
export-failed = Det gick inte att spara filen. Prova en annan plats.
export-saved = Sparad.
export-done = Klar
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Exportera till en annan webbläsare
export-lede = Varje Workspace blir en mapp med bokmärken, och Favoriter hamnar i den nya webbläsarens favoritfält.
export-targets-label = Webbläsaren du flyttar till
export-choices-label = Vad som ska exporteras
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspaces
export-favorites = Favoriter
export-history = Historik
# Shown when export-target-complete is chosen.
export-complete-note = Filen innehåller allt som { -brand-short-name } sparar på den här enheten, dekrypterat till vanlig JSON: Workspaces, Favoriter, historik och inställningar. Filen innehåller ingen nyckel.
export-cancel = Avbryt
# The button that picks where to save the file.
export-confirm = Exportera…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = I Chrome väljer du Bokmärken och listor › Importera bokmärken och inställningar, sedan HTML-fil med bokmärken, och väljer den här filen.
export-notice-edge = I Edge öppnar du Inställningar › Profiler › Importera webbläsardata, väljer HTML-fil med favoriter eller bokmärken och väljer den här filen.
export-notice-edge-open = Om du vill öppna en Workspace som en flikgrupp högerklickar du på Workspacens mapp och väljer Öppna alla i ny flikgrupp. Om du vill göra Workspacen till en arbetsyta i Edge öppnar du mappen i ett nytt fönster och väljer Skapa arbetsyta.
export-notice-brave = I Brave väljer du Bokmärken › Importera bokmärken och inställningar, sedan HTML-fil med bokmärken, och väljer den här filen.
export-notice-vivaldi = I Vivaldi väljer du Arkiv › Importera från program eller filer, sedan HTML-fil med bokmärken, och väljer den här filen.
export-notice-opera = I Opera öppnar du Inställningar › Importera bokmärken och inställningar, väljer HTML-fil med bokmärken och väljer den här filen.
export-notice-arc = Arc importerar bara från en annan webbläsare, så importera först den här filen till Chrome: Bokmärken och listor › Importera bokmärken och inställningar › HTML-fil med bokmärken. Importera sedan från Chrome i Arc.
export-notice-dia = Dia importerar bara från en annan webbläsare, så importera först den här filen till Chrome: Bokmärken och listor › Importera bokmärken och inställningar › HTML-fil med bokmärken. Importera sedan från Chrome i Dia.
export-notice-firefox = I Firefox öppnar du Inställningar › Allmänt › Importera data, väljer Bokmärken från HTML-fil och väljer den här filen.
export-notice-zen = I Zen öppnar du Inställningar › Allmänt › Importera data, väljer Bokmärken från HTML-fil och väljer den här filen.
export-notice-safari = I Safari väljer du Arkiv › Importera webbläsardata från fil eller mapp och väljer den här filen.
export-notice-safari-open = Om du vill öppna en Workspace som en flikgrupp kontroll-klickar du på Workspacens mapp och väljer Öppna i ny flikgrupp.
export-notice-other = Importera den här filen från webbläsarens bokmärkesinställningar, där webbläsaren erbjuder en HTML-fil med bokmärken.
export-notice-other-open = Varje Workspace är en mapp, med Workspacens grupper som mappar i den.
export-notice-complete = Den här filen innehåller allt som { -brand-short-name } sparar, som vanlig JSON, med en README som beskriver innehållet.
export-notice-complete-keep = Den här filen är inte krypterad, så förvara filen där bara du kommer åt den.
# For Chrome and Brave.
export-notice-open-tab-group = Om du vill öppna en Workspace som en flikgrupp högerklickar du på Workspacens mapp och väljer Öppna alla i ny flikgrupp.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Varje Workspace är en mapp med Workspacens flikar. Öppna en mapp för att få tillbaka flikarna.
# For Arc and Dia.
export-notice-arrives-as-folder = Varje Workspace kommer som en mapp med Workspacens flikar.
# For Firefox and Zen.
export-notice-firefox-places = Favoriter hamnar i bokmärkesfältet, och varje Workspace är en mapp under Andra bokmärken.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Idag kl. { $time }
backup-when-yesterday = Igår kl. { $time }
backup-when-day = { $day } kl. { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, när { -brand-short-name } öppnades
backup-label-before-delete = { $when }, innan du tog bort en grupp eller Workspace
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
       *[other] { $workspaces } Workspaces
    }, { $tabs ->
        [one] { $tabs } flik
       *[other] { $tabs } flikar
    }
backup-none-title = { -brand-short-name } har inga säkerhetskopior att återställa
backup-none-body = { -brand-short-name } säkerhetskopierar dina Workspaces en gång om dagen.
backup-ok = OK
backup-restore-title = Återställ dina Workspaces?
backup-restore-body = Dina Workspaces ersätts med den valda säkerhetskopian på alla enheter. { -brand-short-name } säkerhetskopierar först dina nuvarande Workspaces, så att du kan ångra återställningen.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } startar om med Workspaces från den säkerhetskopia du väljer.
# The label of the list of backups.
backup-choices-label = Säkerhetskopia från
backup-restore = Återställ
backup-failed-title = { -brand-short-name } kunde inte återställa säkerhetskopian
backup-failed-body = Dina Workspaces har inte ändrats.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Fingeravtryck { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Spara din synknyckel
# The name of the saved file, before its extension.
backup-key-file-name = Synknyckel för { -brand-short-name }
# The first line of the saved file.
backup-key-file-title = Synknyckel för { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Synknyckeln låser upp dina synkroniserade Workspaces i { -brand-short-name }. Bara dina enheter har synknyckeln. Förvara synknyckeln i en säker anteckning i en lösenordshanterare. Förvara aldrig synknyckeln i synkmappen. Om du förlorar alla enheter installerar du { -brand-short-name } på en ny enhet. Välj ”Jag använder { -brand-short-name } på en annan enhet”, sedan synkmappen och sedan ”Återställ från en säkerhetskopia”. Klistra in koden ovan.
backup-key-save-failed = { -brand-short-name } kunde inte spara synknyckeln på den valda platsen. Välj en annan plats eller kopiera synknyckeln.
# Shown on the Copy button once the key is copied.
backup-key-copied = Kopierad
backup-key-copied-status = { -brand-short-name } kopierade synknyckeln. Klistra in synknyckeln i en säker anteckning i en lösenordshanterare.
backup-key-refused = { -brand-short-name } kan inte spara synknyckeln i synkmappen. Alla som kan öppna synkmappen skulle kunna läsa dina Workspaces med nyckeln. Välj en annan plats.
backup-key-warned = { -brand-short-name } sparade synknyckeln. Filen ligger i samma molnkonto som synkmappen. Den som tar sig in i molnkontot skulle kunna läsa dina Workspaces. En lösenordshanterare är en säkrare plats för synknyckeln.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Säkerhetskopiera din synknyckel
backup-key-body = Synknyckeln låser upp dina synkroniserade Workspaces. Bara dina enheter har synknyckeln. Förvara en kopia på ett säkert ställe.
# The button that copies the sync key.
backup-key-copy = Kopiera
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Förvara synknyckeln i en lösenordshanterare
backup-key-step-copy = Tryck på Kopiera.
backup-key-step-note = Skapa en säker anteckning med namnet ”Synknyckel för { -brand-short-name }” i 1Password, Bitwarden, Apple Lösenord eller en annan lösenordshanterare. Klistra in koden i anteckningen.
backup-key-step-restore = Om du förlorar alla enheter installerar du { -brand-short-name } på en ny enhet. Välj synkmappen och sedan ”Återställ från en säkerhetskopia”.
backup-key-other-ways = Du kan också spara synknyckeln i en fil eller skriva ut synknyckeln. Förvara aldrig synknyckeln i synkmappen.
backup-key-print = Skriv ut…
backup-key-save = Spara i en fil…
backup-key-done = Klar
