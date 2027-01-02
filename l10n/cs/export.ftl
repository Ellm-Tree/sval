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
export-target-other = Jiný prohlížeč
# Everything { -brand-short-name } keeps, in a file of its own kind.
export-target-complete = { -brand-short-name } (úplná data)
# What a Workspace or a group with no name is called.
export-untitled-workspace = Workspace bez názvu
export-untitled-group = Skupina bez názvu
# The title of the window that picks where to save the file.
export-pick-title = Export
# The names of the file, before its extension.
export-file-name = { -brand-short-name } pro { $browser } { $day }
export-file-name-complete = { -brand-short-name } data { $day }
export-failed = Soubor se nepodařilo uložit. Zkuste jiné místo.
export-saved = Uloženo.
export-done = Hotovo
# The export's dialog: its title, the line under it and the names of its
# parts.
export-title = Export do jiného prohlížeče
export-lede = Z každého Workspacu se stane složka záložek a oblíbené se přesunou na lištu oblíbených položek nového prohlížeče.
export-targets-label = Prohlížeč, do kterého přecházíte
export-choices-label = Co exportovat
# The name of the list of Workspaces to export.
export-workspaces =
    .aria-label = Workspacy
export-favorites = Oblíbené
export-history = Historie
# Shown when export-target-complete is chosen.
export-complete-note = Soubor obsahuje vše, co { -brand-short-name } uchovává na tomto zařízení, dešifrované do prostého JSON: Workspacy, oblíbené, historii a nastavení. Soubor neobsahuje žádný klíč.
export-cancel = Zrušit
# The button that picks where to save the file.
export-confirm = Exportovat…

## What to do with the saved file, shown once the file is saved: where the
## other browser imports it, then how a Workspace comes back there. The
## paths are through the other browser's own menus and settings: use the
## labels that browser shows in your language.

export-notice-chrome = V Chromu zvolte Záložky a seznamy › Importovat záložky a nastavení, potom Soubor HTML se záložkami a vyberte tento soubor.
export-notice-edge = V Edgi otevřete Nastavení › Profily › Importovat data prohlížeče, zvolte Oblíbené položky nebo soubor HTML se záložkami a vyberte tento soubor.
export-notice-edge-open = Pokud chcete Workspace otevřít jako skupinu karet, klikněte pravým tlačítkem na jeho složku a zvolte Otevřít vše v nové skupině karet. Pokud chcete z Workspacu udělat pracovní prostor Edge, otevřete složku v novém okně a zvolte Vytvořit pracovní prostor.
export-notice-brave = V Brave zvolte Záložky › Importovat záložky a nastavení, potom Soubor HTML se záložkami a vyberte tento soubor.
export-notice-vivaldi = Ve Vivaldi zvolte Soubor › Importovat z aplikací nebo souborů, potom Soubor HTML se záložkami a vyberte tento soubor.
export-notice-opera = V Opeře otevřete Nastavení › Importovat záložky a nastavení, zvolte Soubor HTML se záložkami a vyberte tento soubor.
export-notice-arc = Arc importuje jen z jiného prohlížeče, takže tento soubor nejdřív importujte do Chromu: Záložky a seznamy › Importovat záložky a nastavení › Soubor HTML se záložkami. Potom v Arcu importujte z Chromu.
export-notice-dia = Dia importuje jen z jiného prohlížeče, takže tento soubor nejdřív importujte do Chromu: Záložky a seznamy › Importovat záložky a nastavení › Soubor HTML se záložkami. Potom v Dia importujte z Chromu.
export-notice-firefox = Ve Firefoxu otevřete Nastavení › Obecné › Importovat data, zvolte Záložky ze souboru HTML a vyberte tento soubor.
export-notice-zen = V Zenu otevřete Nastavení › Obecné › Importovat data, zvolte Záložky ze souboru HTML a vyberte tento soubor.
export-notice-safari = V Safari zvolte Soubor › Importovat data prohlížení ze souboru nebo složky a vyberte tento soubor.
export-notice-safari-open = Pokud chcete Workspace otevřít jako skupinu panelů, klikněte na jeho složku se stisknutou klávesou Control a zvolte Otevřít v nové skupině panelů.
export-notice-other = Importujte tento soubor v nastavení záložek svého prohlížeče, kde se nabízí soubor HTML se záložkami.
export-notice-other-open = Každý Workspace je složka a jeho skupiny jsou složky uvnitř.
export-notice-complete = Tento soubor obsahuje vše, co { -brand-short-name } uchovává, jako prostý JSON, a soubor README s popisem.
export-notice-complete-keep = Tento soubor není zašifrovaný, takže ho mějte někde, kam se dostanete jen vy.
# For Chrome and Brave.
export-notice-open-tab-group = Pokud chcete Workspace otevřít jako skupinu karet, klikněte pravým tlačítkem na jeho složku a zvolte Otevřít vše v nové skupině karet.
# For Vivaldi and Opera.
export-notice-folder-of-tabs = Každý Workspace je složka se svými panely. Panely získáte zpět otevřením složky.
# For Arc and Dia.
export-notice-arrives-as-folder = Každý Workspace dorazí jako složka se svými panely.
# For Firefox and Zen.
export-notice-firefox-places = Oblíbené skončí na liště záložek a každý Workspace je složka v Ostatních záložkách.

## Restoring a backup of the Workspaces
## Variables:
##   $time (String) - A time of day, such as "2:31 PM".
##   $day (String) - A weekday, such as "Monday", or a date, such as
##     "December 3".
##   $when (String) - When the backup was taken, from one of the
##     backup-when messages.
##   $workspaces, $tabs (Number) - How many of each the backup holds.

backup-when-today = Dnes v { $time }
backup-when-yesterday = Včera v { $time }
backup-when-day = { $day } v { $time }
# The backup taken as { -brand-short-name } opened.
backup-label-session = { $when }, při otevření aplikace { -brand-short-name }
backup-label-before-delete = { $when }, před smazáním skupiny nebo Workspacu
backup-description =
    { $workspaces ->
        [one] { $workspaces } Workspace
        [few] { $workspaces } Workspacy
        [many] { $workspaces } Workspacu
       *[other] { $workspaces } Workspaců
    }, { $tabs ->
        [one] { $tabs } panel
        [few] { $tabs } panely
        [many] { $tabs } panelu
       *[other] { $tabs } panelů
    }
backup-none-title = { -brand-short-name } nemá žádné zálohy k obnovení
backup-none-body = { -brand-short-name } zálohuje vaše Workspacy jednou denně.
backup-ok = OK
backup-restore-title = Obnovit vaše Workspacy?
backup-restore-body = Vaše Workspacy se na všech zařízeních nahradí vybranou zálohou. { -brand-short-name } nejdřív vytvoří zálohu současných Workspaců, abyste mohli obnovení vzít zpět.
# Shown when { -brand-short-name } could not open the Workspaces at all.
backup-restore-body-restart = { -brand-short-name } se restartuje s Workspacy ze zálohy, kterou vyberete.
# The label of the list of backups.
backup-choices-label = Záloha z
backup-restore = Obnovit
backup-failed-title = Zálohu se nepodařilo obnovit
backup-failed-body = Vaše Workspacy se nezměnily.

## The sync key, shown so that the user keeps a copy
## Variables:
##   $fingerprint (String) - Letters and digits that tell one key from
##     another, such as "3f9a1c0b7d2e4a61".

backup-key-fingerprint = Otisk { $fingerprint }
# The title of the window that picks where to save the key.
backup-key-save-title = Uložit synchronizační klíč
# The name of the saved file, before its extension.
backup-key-file-name = { -brand-short-name } synchronizační klíč
# The first line of the saved file.
backup-key-file-title = Synchronizační klíč aplikace { -brand-short-name }
# The last paragraph of the saved file, under the key. “I use
# { -brand-short-name } on another device” is the label of
# first-run-question-join, and “Restore from a backup” of
# first-run-use-backup.
backup-key-file-body = Synchronizační klíč odemyká vaše synchronizované Workspacy aplikace { -brand-short-name }. Synchronizační klíč mají jen vaše zařízení. Uchovávejte ho v zabezpečené poznámce ve správci hesel. Nikdy synchronizační klíč neukládejte do synchronizační složky. Pokud přijdete o všechna zařízení, nastavte aplikaci { -brand-short-name } na novém zařízení. Zvolte „Používám { -brand-short-name } na jiném zařízení“, potom synchronizační složku a potom „Obnovit ze zálohy“. Vložte kód uvedený výše.
backup-key-save-failed = Synchronizační klíč se na zvolené místo nepodařilo uložit. Zvolte jiné místo, nebo synchronizační klíč zkopírujte.
# Shown on the Copy button once the key is copied.
backup-key-copied = Zkopírováno
backup-key-copied-status = Synchronizační klíč je zkopírovaný. Vložte ho do zabezpečené poznámky ve správci hesel.
backup-key-refused = { -brand-short-name } nemůže uložit synchronizační klíč do synchronizační složky. Kdokoli, kdo může synchronizační složku otevřít, by s klíčem mohl číst vaše Workspacy. Zvolte jiné místo.
backup-key-warned = Synchronizační klíč je uložený. Soubor je ve stejném cloudovém účtu jako synchronizační složka. Kdokoli, kdo se do cloudového účtu dostane, by mohl číst vaše Workspacy. Bezpečnější místo pro synchronizační klíč je správce hesel.

## The dialog that shows the sync key. “Restore from a backup” is the label
## of first-run-use-backup in first-run.ftl.

backup-key-title = Zálohujte si synchronizační klíč
backup-key-body = Synchronizační klíč odemyká vaše synchronizované Workspacy. Synchronizační klíč mají jen vaše zařízení. Uložte si kopii na bezpečné místo.
# The button that copies the sync key.
backup-key-copy = Kopírovat
# The heading over the three steps that follow. Copy is backup-key-copy.
backup-key-steps-heading = Uložte synchronizační klíč do správce hesel
backup-key-step-copy = Stiskněte Kopírovat.
backup-key-step-note = V 1Passwordu, Bitwardenu, Apple Heslech nebo jiném správci hesel vytvořte zabezpečenou poznámku s názvem „{ -brand-short-name } synchronizační klíč“. Do poznámky vložte kód.
backup-key-step-restore = Pokud přijdete o všechna zařízení, nastavte aplikaci { -brand-short-name } na novém zařízení. Zvolte synchronizační složku a potom „Obnovit ze zálohy“.
backup-key-other-ways = Synchronizační klíč můžete také uložit do souboru nebo vytisknout. Nikdy synchronizační klíč neukládejte do synchronizační složky.
backup-key-print = Vytisknout…
backup-key-save = Uložit do souboru…
backup-key-done = Hotovo
