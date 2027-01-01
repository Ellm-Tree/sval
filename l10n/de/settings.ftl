# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings: the page and its categories, and the sections of General,
### Appearance, Tabs, Links, Search and Launcher, Downloads, Privacy and
### protection, History and data, Passwords, Keyboard shortcuts and About.
### Also the Battery Saver notice, why a Workspace's transparency doesn't
### show, the page for Kagi's used-up private searches, and the Web
### Console's filters.


## The Settings page itself

# The page's name, over the list of categories.
settings-page-title = Einstellungen
# The name of the list of categories, said by a screen reader.
settings-page-nav = Einstellungen
# The search field's name and the words in it while it is empty.
settings-page-search = In Einstellungen suchen
# The name of the button that opens the user's Sval Card.
settings-page-card = Ihre { -brand-short-name }-Karte
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Keine passenden Einstellungen
settings-page-no-results-body = Überprüfen Sie die Schreibweise oder versuchen Sie ein anderes Wort.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Erweitert

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Abbrechen
# Adds the item typed into a row that adds to a list.
settings-ui-add = Hinzufügen
# Beside a line that says what just changed.
settings-ui-undo = Rückgängig
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } von { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Zurück zu { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Allgemein
settings-pane-appearance = Erscheinungsbild
settings-pane-tabs = Tabs
settings-pane-links = Links
settings-pane-search = Suche und Launcher
settings-pane-downloads = Downloads
settings-pane-privacy = Privatsphäre und Schutz
settings-pane-browsing-data = Chronik und Daten
settings-pane-passwords = Passwörter
settings-pane-sites = Websites
settings-pane-extensions = Erweiterungen
settings-pane-agents = Agenten
settings-pane-devices = Synchronisation und Geräte
settings-pane-keyboard = Tastenkombinationen
settings-pane-about = Über { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Chronik

## Headings over a group of a category's sections

settings-heading-accessibility = Barrierefreiheit
settings-heading-blocking = Blockierung und Tracking
settings-heading-connections = Verbindungen
settings-heading-warnings = Warnungen

## General: Default browser

settings-default-is = { -brand-short-name } ist Ihr Standardbrowser.
settings-default-is-not = { -brand-short-name } ist nicht Ihr Standardbrowser.
settings-default-keywords = standardbrowser standard browser prüfen überprüfen default
settings-default-check-label = Beim Start von { -brand-short-name } überprüfen
settings-default-check-description = Wenn ein anderer Browser zum Standardbrowser geworden ist, fragt { -brand-short-name }, ob wieder gewechselt werden soll.

## General: New tabs

settings-new-tabs-label = Neue Tabs
settings-new-tabs-description = Auch ein Workspace ohne Tabs beginnt mit einem neuen Tab.
settings-new-tabs-keywords = startseite homepage home neuer tab neues fenster leer leere seite adresse new tab
settings-new-tabs-open-with = Neue Tabs zeigen
# The page Sval shows in a new tab.
settings-new-tabs-home = { -brand-short-name }-Startseite
settings-new-tabs-blank = Eine leere Seite
settings-new-tabs-custom = Eine Seite Ihrer Wahl
settings-new-tabs-address = Adresse der Seite
settings-new-tabs-favorites = Pins auf der { -brand-short-name }-Startseite anzeigen

## General: Confirmations

settings-confirmations-label = Bestätigungen
settings-confirmations-keywords = beenden schließen warnen warnung bestätigen fragen nachfragen tabs quit
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Vor dem Beenden mit { $key } fragen
settings-confirmations-many-tabs = Vor dem gleichzeitigen Öffnen vieler Tabs fragen

## General: Sval's language, Website language and Spelling

settings-language-label = Sprache von { -brand-short-name }
settings-language-description = Die Sprache der Menüs, Meldungen und Benachrichtigungen von { -brand-short-name }.
settings-language-preferred = Sprache
settings-language-keywords = sprache sprachen locale übersetzung language
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } lädt { $language } herunter ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } konnte { $language } nicht herunterladen.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } konnte die anderen Sprachen nicht laden.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Erneut versuchen
settings-website-language-label = Website-Sprache
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Websites, die es in mehreren Sprachen gibt, verwenden die erste Sprache auf dieser Liste. Damit Websites auf die anderen Sprachen ausweichen können, aktivieren Sie „Websites alle Ihre Sprachen mitteilen“ unter Privatsphäre und Schutz › Fingerprinting.
settings-website-language-keywords = sprache sprachen locale websites webseiten seiten language
settings-website-language-order = Sprachen, der Reihe nach
settings-website-language-add = Sprache hinzufügen
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Sprache hinzufügen
settings-website-language-add-placeholder = Sprachen durchsuchen
settings-website-language-add-none = Keine passenden Sprachen.
settings-spelling-label = Rechtschreibung
settings-spelling-keywords = rechtschreibung rechtschreibprüfung wörterbuch wörterbücher spell check dictionary
settings-spelling-installed = Installierte Wörterbücher
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = In { -brand-short-name } enthalten
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = { $name } entfernen
settings-spelling-more = Weitere Wörterbücher holen

## General: Media

settings-media-pip-label = Bild-im-Bild-Schaltfläche auf Videos anzeigen
settings-media-pip-description = Bild-im-Bild spielt ein Video in einem kleinen Fenster ab, das über Ihren anderen Fenstern bleibt.
settings-media-pip-switching = Laufendes Video beim Wechseln des Tabs in Bild-im-Bild verschieben
settings-media-drm-label = Videos mit DRM-Kopierschutz wiedergeben
settings-media-drm-description = Streamingdienste wie Netflix benötigen DRM, um Videos abzuspielen. { -brand-short-name } lädt die Widevine-Software von Google herunter, wenn Sie DRM aktivieren.
settings-media-keys-label = Wiedergabe mit Medientasten steuern
settings-media-keys-description = Die Tasten für Wiedergabe, Pause und Überspringen auf Ihrer Tastatur oder Ihrem Headset funktionieren in { -brand-short-name }, auch während Sie eine andere App verwenden.

## Appearance: Theme

settings-theme-label = Theme
settings-theme-description = Wählen Sie Hell oder Dunkel für { -brand-short-name } und für Websites, die eine dunkle Version haben.
settings-theme-follow-system = Wie das System
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Theme-Farben von Omarchy verwenden
settings-theme-omarchy-description = Die Fenster von { -brand-short-name } beginnen mit dem Hintergrund Ihres Omarchy-Themes und gehen in die Farbe des jeweiligen Workspace über.
settings-theme-transparency-label = Workspace-Transparenz anzeigen
settings-theme-transparency-description = Deaktivieren Sie diese Einstellung, damit die Fenster, Menüs und Dialoge von { -brand-short-name } auf diesem Gerät undurchsichtig sind. { -brand-short-name } beansprucht dann den Grafikchip weniger.
settings-theme-manage = Themes verwalten

## Appearance: Accessibility

settings-text-size-label = Textgröße
settings-text-size-description = Wählen Sie, wie groß der Text in den Fenstern, Menüs und Dialogen von { -brand-short-name } ist. Websites behalten ihre Größe.
settings-text-size-keywords = größer groß schrift schriftgröße textgröße barrierefreiheit bigger larger font accessibility
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent } %
settings-zoom-label = Zoom
settings-zoom-description = Websites werden in dieser Größe geöffnet.
settings-zoom-default = Standard-Zoom
settings-fonts-label = Schriftarten
settings-fonts-description = Websites verwenden diese Schriftart und Größe, wenn sie keine eigene festlegen.
settings-fonts-font = Schriftart
settings-fonts-size = Größe
settings-fonts-more = Weitere Schriftart-Einstellungen
settings-colors-label = Farben und Links
settings-colors-description = Für einen gleichmäßigeren Kontrast kann { -brand-short-name } jede Website in Farben anzeigen, die Sie wählen.
settings-colors-replace = Farben von Websites durch Ihre Farben ersetzen
settings-colors-replace-auto = Nur wenn Ihr System mehr Kontrast verlangt
settings-colors-replace-never = Nie
settings-colors-replace-always = Immer
settings-colors-choose = Farben wählen…
settings-scrolling-label = Bildlauf
settings-scrolling-keywords = bildlauf scrollen sanfter bildlauf automatischer bildlauf smooth scrolling autoscroll
settings-scrolling-autoscroll-label = Automatischen Bildlauf verwenden
settings-scrolling-autoscroll-description = Klicken Sie auf einer Seite mit der mittleren Maustaste und bewegen Sie dann den Zeiger, um zu scrollen.
settings-keyboard-nav-label = Tastatur auf Webseiten
settings-keyboard-nav-keywords = tabulatortaste tab taste fokus pfeiltasten cursor textcursor caret suchen beim tippen
settings-keyboard-nav-caret-label = Mit einem Textcursor durch Seiten bewegen
settings-keyboard-nav-caret-description = Die Pfeiltasten bewegen einen Cursor durch den Text einer Seite, wie in einem Dokument.
settings-keyboard-nav-find-typing = Text auf einer Seite suchen, sobald Sie zu tippen beginnen

## Search and Launcher

settings-search-before-label = Bevor Sie tippen
settings-search-before-description = Wählen Sie, was der Launcher zusammen mit Ihren letzten Tabs auflistet, bevor Sie tippen.
settings-search-before-keywords = adressleiste launcher leer häufig besuchte websites letzte suchen zuletzt
settings-search-before-frequent = Häufig besuchte Websites
settings-search-before-recent = Letzte Suchen
settings-search-engines-label = Suchmaschinen
settings-search-engines-description = Um mit einer anderen Suchmaschine zu suchen, geben Sie im Launcher das Schlüsselwort der Suchmaschine und dann Ihre Suche ein.
settings-search-engines-keywords = standardsuchmaschine suchmaschine suche schlüsselwort schlüsselwörter kürzel search engine
settings-search-engines-default = Standardsuchmaschine

## Downloads

settings-downloads-folder-label = Downloads speichern
settings-downloads-folder-description = { -brand-short-name } speichert Downloads in diesem Ordner.
settings-downloads-always-ask = Bei jeder Datei fragen, wo die Datei gespeichert werden soll
settings-file-types-label = Dateien und Apps
settings-file-types-description = Wählen Sie, was { -brand-short-name } mit jeder Art von Datei macht und mit Links, die eine andere App öffnen, etwa E-Mail-Links.
settings-file-types-other = Für jede andere Art von Datei
settings-file-types-other-save = Datei speichern
settings-file-types-other-ask = Fragen, ob die Datei geöffnet oder gespeichert werden soll

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Sichere Verbindungen
settings-https-description = Eine sichere Verbindung verhindert, dass andere in Ihrem Netzwerk eine Seite lesen oder ändern. Die Nachfrage, bevor eine Website ohne sichere Verbindung geladen wird, heißt Nur-HTTPS-Modus.
settings-https-ask = Fragen, bevor eine Website ohne sichere Verbindung geladen wird
settings-https-ask-every-window = In jedem Fenster
settings-https-ask-private = Nur in privaten Fenstern
settings-https-ask-never = Nie
settings-https-ask-never-description = { -brand-short-name } verwendet für manche Websites trotzdem eine sichere Verbindung.
settings-https-exceptions = Websites, die ohne sichere Verbindung geladen werden dürfen
settings-dangerous-label = Gefährliche Websites und Downloads
settings-dangerous-description = { -brand-short-name } gleicht Websites und Downloads mit Listen bekannter Betrugsversuche und Schadsoftware ab.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Wenn eine dieser Einstellungen deaktiviert ist, sind Sie weniger vor Betrug, schädlichen Websites und gefährlichen Downloads geschützt.
settings-dangerous-sites = Gefährliche und betrügerische Websites blockieren
settings-dangerous-downloads = Gefährliche Downloads blockieren
settings-dangerous-uncommon = Vor unerwünschter und ungewöhnlicher Software warnen

## History and data: History

settings-history-label = Chronik
settings-history-description = Wählen Sie, was sich { -brand-short-name } merkt, nachdem Sie { -brand-short-name } geschlossen haben.
settings-history-remember = Chronik anlegen
settings-history-custom = Nur merken, was Sie wählen
settings-history-never = Chronik niemals anlegen
settings-history-never-description = { -brand-short-name } speichert die Seiten, die Sie besuchen, Ihre Downloads und Ihre Eingaben in Suchfeldern und Formularen nicht mehr. Bereits gespeicherte Chronik bleibt, bis Sie die Chronik löschen.
settings-history-choices-label = Was sich { -brand-short-name } merkt
settings-history-choices-description = Wählen Sie, ob { -brand-short-name } Ihre besuchten Seiten, Ihre Download-Chronik sowie Ihre Such- und Formulareingaben speichert.

## Privacy and protection: Advanced

settings-certificates-label = Zertifikate
settings-certificates-description = Ein Zertifikat belegt, dass eine sichere Verbindung die echte Website erreicht.
settings-certificates-third-party-label = Den auf diesem Gerät installierten Stammzertifikaten vertrauen
settings-certificates-third-party-description = Sicherheitssoftware und Arbeitgeber installieren eigene Zertifikate, um sichere Verbindungen zu prüfen.
settings-proxy-label = Proxy
settings-proxy-description = Ein Proxy steht zwischen { -brand-short-name } und dem Internet, zum Beispiel ein Proxy, den Ihr Arbeitgeber betreibt.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Installation von Updates
settings-help-label = Hilfe
settings-help-docs = { -brand-short-name }-Dokumentation
settings-help-privacy = Datenschutzerklärung
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval auf Reddit
settings-help-bluesky = { -brand-short-name } auf Bluesky
settings-import-export-label = Import und Export
settings-import-export-description = Holen Sie Ihre Tabs, Ihre Favoriten und Ihre Chronik aus einem anderen Browser oder nehmen Sie alles in einen anderen Browser mit.

## General: Battery and performance

settings-battery-label = Akku und Leistung
settings-battery-keywords = akku batterie energiesparmodus energie sparen strom netzteil eingesteckt leistung performance hardwarebeschleunigung battery saver
settings-battery-saver-label = Energiesparmodus aktivieren
settings-battery-saver-description = Mit dem Energiesparmodus hält Ihr Akku länger. Solange der Energiesparmodus aktiviert ist, zeichnet { -brand-short-name } auf einem schnellen Bildschirm weniger Bilder, bremst Tabs im Hintergrund und versetzt einen Workspace 30 Minuten nach dem Verlassen in den Ruhezustand.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Wenn dieses Gerät im Akkubetrieb läuft
settings-battery-saver-always = Immer
settings-battery-saver-never = Nie
settings-battery-acceleration-label = Hardwarebeschleunigung verwenden
settings-battery-acceleration-description = { -brand-short-name } zeichnet Seiten und Videos mit dem Grafikchip dieses Geräts. Wenn Seiten falsch aussehen oder Videos ruckeln, deaktivieren Sie die Hardwarebeschleunigung und starten Sie { -brand-short-name } neu.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = Der Energiesparmodus ist aktiviert
settings-battery-notice-body = { -brand-short-name } zeichnet auf einem schnellen Bildschirm weniger Bilder, bremst Tabs im Hintergrund und versetzt einen Workspace 30 Minuten nach dem Verlassen in den Ruhezustand.
settings-battery-notice-settings = Einstellungen für den Energiesparmodus
settings-battery-notice-off = Vorerst deaktivieren

## Appearance: Workspace panel

settings-panel-label = Workspace-Leiste
settings-panel-description = In der Workspace-Leiste befinden sich Ihre Tabs und Gruppen.
settings-panel-keywords = leiste workspace-leiste panel seitenleiste sidebar seite links rechts rand pins zeilen reihen
settings-panel-side-label = Seite des Fensters
settings-panel-side-left = Links
settings-panel-side-right = Rechts
settings-panel-side-failed = Die Workspace-Leiste konnte nicht verschoben werden.
settings-panel-reveal-label = Ausgeblendete Workspace-Leiste am Fensterrand anzeigen
settings-panel-reveal-description = Halten Sie den Zeiger an den Fensterrand, um die Workspace-Leiste zurückzuholen.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Mit dem Zeiger am Fensterrand erreichen Sie auch die Symbolleiste mit der Maus, solange die Workspace-Leiste ausgeblendet ist.
settings-panel-pins-rows = Angezeigte Zeilen mit Pins

## Appearance: Workspace switcher

settings-switcher-label = Workspace-Umschalter
settings-switcher-description = Der Umschalter sitzt oben in der Workspace-Leiste und bringt Sie von einem Workspace zum anderen.
settings-switcher-keywords = umschalter wechseln reihe leiste menü namen scrollen workspaces arbeitsbereiche switcher
settings-switcher-show-as = Ihre Workspaces anzeigen als
settings-switcher-menu = Menü
settings-switcher-menu-description = Eine Schaltfläche, die den aktuellen Workspace nennt und die Liste Ihrer Workspaces öffnet.
settings-switcher-strip = Reihe
settings-switcher-strip-description = Eine Reihe mit allen Ihren Workspaces.
settings-switcher-names-label = Workspace-Namen in der Reihe
settings-switcher-names-all = Jeder Workspace
settings-switcher-names-current = Nur der aktuelle Workspace
settings-switcher-names-none = Keine
settings-switcher-names-none-description = Zeigen Sie auf das Symbol eines Workspace, um den Namen des Workspace zu sehen.
settings-switcher-name-place-label = Position des Workspace-Namens
settings-switcher-name-place-below = Unter dem Symbol
settings-switcher-name-place-beside = Neben dem Symbol
settings-switcher-wheel-label = Scrollen über der Reihe mit Maus oder Trackpad
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Verschiebt die Reihe
settings-switcher-wheel-switch = Wechselt den Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Adressleiste und Symbolleiste
settings-toolbar-keywords = adresse adressleiste symbolleiste toolbar zero-g schwebend vollbild fullscreen
settings-toolbar-place-label = Position von Adressleiste und Symbolleiste
settings-toolbar-place-above = Oben im Fenster
settings-toolbar-place-above-description = Die Adressleiste und die Schaltflächen der Symbolleiste stehen nebeneinander am oberen Fensterrand.
settings-toolbar-place-panel = In der Workspace-Leiste
settings-toolbar-place-panel-description = Die Adressleiste und die Schaltflächen der Symbolleiste stehen oben in der Workspace-Leiste, und die Seite nimmt die volle Höhe des Fensters ein.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Die Workspace-Leiste wird ausgeblendet, und die Adressleiste und die Website-Steuerelemente schweben in einer Glasleiste über dem oberen Rand der Seite.
settings-toolbar-fullscreen-autohide = Symbolleiste im Vollbild ausblenden

## Appearance: Addresses in the address bar

settings-address-display-label = Adressen in der Adressleiste
settings-address-display-keywords = adresse url domain pfad vollständig ganze adresse suchbegriffe suchwörter
settings-address-display-how-much = Wie viel von der Adresse einer Seite angezeigt wird
settings-address-display-domain = Name der Website
settings-address-display-path = Website und Pfad
settings-address-display-full = Vollständige Adresse
settings-address-display-search-terms = Auf einer Suchergebnisseite Ihre Suchwörter anstelle der Adresse anzeigen

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Schaltflächen der Adressleiste
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Wählen Sie die Schaltflächen, die auf jeder Website in der Adressleiste stehen. Sie können eine Schaltfläche auch im Menü „Website-Einstellungen“ anheften.
settings-address-pins-keywords = anheften pin symbolleiste schaltflächen buttons javascript snip wegschneiden entfernen markup colorshift bereinigte adresse
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Aktiviert oder deaktiviert JavaScript für die aktuelle Website und lädt dann den Tab neu.
settings-address-pin-remove = Von dieser Website entfernen
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Entfernt einen Teil einer Website bei jedem Besuch, als Regel in „Meine Filter“.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Entfernt einen Teil der geöffneten Seite, bis Sie die Seite neu laden.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = To-dos, Kommentare und Hervorhebungen zur Seite hinzufügen und teilen.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Ändert, wie die aktuelle Website für Sie aussieht.
settings-address-pin-clean-address = Bereinigte Adresse kopieren
settings-address-pin-clean-address-description = Kopiert die Adresse der Seite ohne die Tracking-Codes, die Websites an Links anhängen.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = Die macOS-Einstellung „Transparenz reduzieren“ ist aktiviert.
settings-transparency-system-windows = Die Windows-Einstellung „Transparenzeffekte“ ist deaktiviert.
settings-transparency-system-linux = Die Einstellung für hohen Kontrast Ihres Desktops ist aktiviert.
settings-transparency-unsupported-windows = Transparenz erfordert Windows 11 Version 22H2 oder neuer.
settings-transparency-unsupported-linux = Transparenz funktioniert auf Ihrem Linux-Desktop nicht.
# settings-theme-transparency-label is off.
settings-transparency-off = Transparenz ist auf diesem Gerät deaktiviert.

## Tabs: Idle tabs

settings-archive-label = Inaktive Tabs
# "Archived Tabs" is a part of the History window.
settings-archive-description = Tabs, die Sie auf keinem Gerät verwendet haben, verlassen ihren Workspace. Sie finden diese Tabs in der Chronik unter „Archivierte Tabs“.
settings-archive-keywords = archiv archivieren inaktiv inaktive tabs automatisch schließen unbenutzt gruppen splits nie
settings-archive-tabs = Inaktive Tabs in Workspaces archivieren
# A menu of the four times below follows this label.
settings-archive-tabs-after = Ein Tab ist inaktiv nach
settings-archive-tabs-after-12h = 12 Stunden
settings-archive-tabs-after-24h = 24 Stunden
settings-archive-tabs-after-7d = 7 Tagen
settings-archive-tabs-after-30d = 30 Tagen
settings-archive-groups-label = Auch Tabs in Gruppen und Splits archivieren
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Ein Tab, für den Sie „Nie archivieren“ festgelegt haben, bleibt in seinem Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Archivierte Tabs behalten für
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } Tag
       *[other] { $days } Tage
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Inaktive Peeks archivieren
# A menu of the four times below follows this label.
settings-archive-peeks-after = Ein Peek ist inaktiv nach
settings-archive-peeks-after-hour = 1 Stunde
settings-archive-peeks-after-six-hours = 6 Stunden
settings-archive-peeks-after-day = 1 Tag
settings-archive-peeks-after-week = 1 Woche

## Tabs: Satellite Feeds

settings-feeds-label = Satelliten-Feeds
settings-feeds-keywords = satelliten-feeds satellit satellite feeds rss atom gelesen ausblenden beiträge
settings-feeds-hide-read = RSS-Beiträge ausblenden, nachdem Sie die Beiträge gelesen haben

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Zwischen Tabs und Workspaces wechseln
settings-tab-switching-keywords = tab-vorschau vorschau zeigen strg tab ctrl zuletzt verwendet wischen wechseln workspaces
settings-tab-switching-preview-label = Vorschau anzeigen, wenn Sie auf einen Tab zeigen
settings-tab-switching-preview-description = Die Vorschau erscheint auch, wenn Sie mit der Tastatur zu einem Tab wechseln.
settings-tab-switching-recent-label = { $keys } wechselt zu zuletzt verwendeten Tabs
settings-tab-switching-recent-description = Halten Sie die erste Taste gedrückt und drücken Sie erneut Tab, um weiter zurückzugehen. Wenn diese Einstellung deaktiviert ist, wechselt { $keys } zum nächsten Tab im Workspace.
settings-tab-switching-swipe-label = Seitlich über die Workspace-Leiste wischen, um den Workspace zu wechseln
settings-tab-switching-swipe-description = Wischen Sie mit zwei Fingern nach links oder rechts oder scrollen Sie mit der Maus seitwärts. Jedes Wischen bewegt das Fenster um einen Workspace weiter. Um das Hauptrad der Maus zu verwenden, halten Sie beim Scrollen die Umschalttaste gedrückt.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Befehl
settings-keyboard-column-shortcut = Tastenkombination
settings-keyboard-column-actions = Aktionen
# The buttons beside a shortcut.
settings-keyboard-change = Ändern
settings-keyboard-cancel = Abbrechen
settings-keyboard-clear = Löschen
settings-keyboard-reset = Zurücksetzen
# In a shortcut's place for a command that has none.
settings-keyboard-none = Keine
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Aus
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Neue Tastenkombination für { $command }
settings-keyboard-new-shortcut-placeholder = Neue Taste drücken
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Neuer Klick für { $command }
settings-keyboard-new-click-placeholder = Tasten gedrückt halten und hier klicken
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Keine Taste für eine Tastenkombination

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Mittelklick öffnet einen neuen Tab
settings-keyboard-click-menu = { $click } öffnet das Kontextmenü
settings-keyboard-click-tab = { $click } öffnet einen neuen Tab
settings-keyboard-click-peek = { $click } öffnet einen Peek
settings-keyboard-click-other = { $click } kann keinen Quick Peek öffnen

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = { $shortcut } zu „{ $command }“ verschieben?
settings-keyboard-conflict-body = { $shortcut } ist die Tastenkombination für „{ $other }“. Dieser Befehl hat dann keine Tastenkombination mehr.
settings-keyboard-conflict-ok = Tastenkombination verschieben

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Alle Tastenkombinationen zurücksetzen?
settings-keyboard-reset-all-body = Jede Tastenkombination, die Sie geändert haben, wird auf den Standard von { -brand-short-name } zurückgesetzt.
settings-keyboard-reset-all-ok = Alle zurücksetzen
# The button that asks the question.
settings-keyboard-reset-all = Alle Tastenkombinationen zurücksetzen
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Ihre Erweiterungen fügen diese Tastenkombinationen hinzu.

## Links: Links from other apps

settings-links-apps-label = Links aus anderen Apps
settings-links-apps-keywords = peek externe links apps warnen neu laden isoliert archivieren inaktiv
settings-links-peek-label = Links aus anderen Apps in einem Peek öffnen
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Ein Peek öffnet sich in einem kleinen Fenster über der App und gehört zu keinem Workspace. Um die Seite zu behalten, öffnen Sie die Seite in einem Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Links aus anderen Apps öffnen sich als neuer Tab im vordersten Fenster.
settings-links-peek-warn-label = Warnen, bevor die Seite eines Peeks neu geladen wird
settings-links-peek-warn-description = Die Seite eines Peeks muss neu geladen werden, um sich in einem Workspace mit anderen Anmeldungen zu öffnen, etwa in einem isolierten Workspace. Die Seite verliert dabei Ihre Eingaben, und Sie müssen sich möglicherweise erneut anmelden.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Links in Seiten
settings-links-pages-keywords = quick peek pins neuer tab hintergrund fokus wechseln
settings-links-quick-peek-label = Link mit { $click } in einem Quick Peek öffnen
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Der Link öffnet sich über dem aktuellen Tab, mit den Anmeldungen des Tabs. Um den Klick zu ändern, gehen Sie zu Einstellungen › Tastenkombinationen.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Wenn dieser Schalter deaktiviert ist, funktioniert { $click } so wie ohne { -brand-short-name }.
settings-links-pins-quick-peek = Links eines Pins in einem Quick Peek öffnen, wenn ein Link zu einer anderen Website führt oder einen neuen Tab öffnet
settings-links-switch-to-new-tabs = Wenn ein Link in einem neuen Tab geöffnet wird, zum neuen Tab wechseln

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link-Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Eine Regel schickt die Links einer Website aus anderen Apps in den Workspace, den Sie wählen. Ein passender Link öffnet sich in einem Peek mit den Anmeldungen des Workspace, und die Schaltfläche des Peeks verschiebt die Seite in den Workspace. Wenn Peeks deaktiviert sind oder bei der Regel „Peek überspringen“ aktiviert ist, öffnet sich der Link als neuer Tab im Workspace. { -brand-short-name } verwendet die erste passende Regel.
settings-links-rules-keywords = regeln regel weiterleiten zuordnen andocken docking link-docking workspace
settings-links-rules-empty-title = Noch keine Regeln
settings-links-rules-empty-body = Fügen Sie eine Regel hinzu, um Links einer Website aus anderen Apps in einem Workspace anzudocken.
# The name of the list of rules.
settings-links-rules-list = Regeln, der Reihe nach
settings-links-rules-add = Regel hinzufügen

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Website
settings-links-rule-kind-contains = Adresse enthält
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Regel { $number } verschieben, { $value }
settings-links-rule-edit = Regel { $number } bearbeiten
settings-links-rule-edit-tooltip = Regel bearbeiten
settings-links-rule-delete = Regel { $number } löschen
settings-links-rule-delete-tooltip = Regel löschen
settings-links-rule-deleted = Regel { $number }, { $rule }, gelöscht.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Diese Regel greift nie.
settings-links-rule-never-applies-why = Regel { $number }, { $rule }, passt immer zuerst.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = Öffnet sich als Tab
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Isoliert: Websites in diesem Workspace können Anmeldungen aus anderen Workspaces nicht sehen
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Kein Workspace
settings-links-rule-no-workspace-peek = Der Workspace dieser Regel wurde gelöscht. Wählen Sie einen anderen Workspace, sonst öffnen sich Links in einem Peek.
settings-links-rule-no-workspace-tab = Der Workspace dieser Regel wurde gelöscht. Wählen Sie einen anderen Workspace, sonst öffnen sich Links als neuer Tab im vordersten Fenster.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Website oder Teil einer Adresse
settings-links-form-add-name = Regel hinzufügen
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Abgleich nach
settings-links-form-open-in = Öffnen in
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Workspace wählen
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (isoliert)
settings-links-rule-skip-peek = Peek überspringen
settings-links-form-save = Speichern
settings-links-form-hint-site = Geben Sie eine Website wie notion.so ein oder fügen Sie eine Adresse ein.
settings-links-form-hint-contains = Geben Sie einen Teil einer Adresse ein, zum Beispiel github.com/acme.
settings-links-form-invalid-site = Geben Sie eine Website wie notion.so ein oder fügen Sie eine Adresse ein.
settings-links-form-invalid-contains = Verwenden Sie mindestens 3 Zeichen ohne Leerzeichen.
settings-links-form-duplicate = Regel { $number } gilt bereits für { $rule }.
settings-links-form-needs-workspace = Wählen Sie einen Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Wenn eine andere App einen Link zu { $value } oder einer Subdomain von { $value } öffnet, öffnet { -brand-short-name } die Seite in einem Peek mit den Anmeldungen von { $workspace }.
settings-links-form-preview-site-tab = Wenn eine andere App einen Link zu { $value } oder einer Subdomain von { $value } öffnet, öffnet { -brand-short-name } die Seite als neuen Tab in { $workspace }.
settings-links-form-preview-site-skip = Wenn eine andere App einen Link zu { $value } oder einer Subdomain von { $value } öffnet, öffnet { -brand-short-name } die Seite als neuen Tab in { $workspace } und umgeht das übliche Peek-Fenster.
settings-links-form-preview-contains-peek = Wenn eine andere App einen Link mit „{ $value }“ in der Adresse öffnet, öffnet { -brand-short-name } die Seite in einem Peek mit den Anmeldungen von { $workspace }.
settings-links-form-preview-contains-tab = Wenn eine andere App einen Link mit „{ $value }“ in der Adresse öffnet, öffnet { -brand-short-name } die Seite als neuen Tab in { $workspace }.
settings-links-form-preview-contains-skip = Wenn eine andere App einen Link mit „{ $value }“ in der Adresse öffnet, öffnet { -brand-short-name } die Seite als neuen Tab in { $workspace } und umgeht das übliche Peek-Fenster.
settings-links-form-isolated = { $workspace } ist isoliert.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = Regel { $number }, { $rule }, passt immer zuerst. Diese Regel würde deshalb nie greifen. Sie können diese Regel trotzdem speichern und dann über Regel { $number } ziehen.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] Regel { $numbers } würde danach nie greifen.
       *[other] Die Regeln { $numbers } würden danach nie greifen.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } und { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Regel { $number } hinzugefügt.
settings-links-form-saved = Regel { $number } gespeichert.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Gespeichert.
settings-kagi-link-not-set = Nicht festgelegt.
settings-kagi-link-refused = Das ist kein Session Link von Kagi. Kopieren Sie den Session Link erneut aus Kagi.
settings-kagi-signed-in = Bei Kagi angemeldet.
settings-kagi-sign-in-opened = Melden Sie sich im geöffneten Fenster bei Kagi an.
settings-kagi-sign-in = Bei Kagi anmelden
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Erneut prüfen
settings-kagi-link-lead = Wenn Ihr Kagi-Tarif kein Privacy Pass enthält, fügen Sie Ihren Session Link ein, um in privaten Fenstern zu suchen.
settings-kagi-link-label = Session Link von Kagi
settings-kagi-link-save = Speichern
settings-kagi-link-clear = Löschen

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Private Fenster: mit Privacy Pass angemeldet. Noch { $count } Suche übrig.
       *[other] Private Fenster: mit Privacy Pass angemeldet. Noch { $count } Suchen übrig.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Private Fenster: Sie haben die Privacy-Pass-Suchen dieses Monats aufgebraucht. Die Suchen werden am { $date } zurückgesetzt.
settings-kagi-private-unsupported-link = Ihr Kagi-Tarif enthält kein Privacy Pass. Private Fenster verwenden deshalb Ihren Session Link.
settings-kagi-private-unsupported = Ihr Kagi-Tarif enthält kein Privacy Pass. Private Fenster sind deshalb abgemeldet.
settings-kagi-private-link = Private Fenster verwenden Ihren Session Link.
settings-kagi-private-waiting = Private Fenster melden sich an, sobald Kagi Privacy-Pass-Suchen sendet.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Private Fenster melden sich mit Privacy Pass bei Kagi an, und Kagi erlaubt jeden Monat eine feste Anzahl von Suchen. Die Suchen werden am { $date } zurückgesetzt.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Kagi-Suchen aufgebraucht
settings-kagi-tokens-heading = Die privaten Kagi-Suchen dieses Monats sind aufgebraucht
settings-kagi-tokens-allowance = Private Fenster melden sich mit Privacy Pass bei Kagi an, und Kagi erlaubt jeden Monat eine feste Anzahl von Suchen.
settings-kagi-tokens-normal = Normale Fenster suchen weiterhin wie gewohnt mit Kagi.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Blockierung von Werbung und Trackern
settings-blocking-description = { -brand-short-name } blockiert Werbung und die Tracker, die Ihnen von Website zu Website folgen. Änderungen gelten, sobald eine Seite das nächste Mal geladen wird.
settings-blocking-keywords = werbung werbeblocker adblock adblocker tracker filterlisten filter listen ublock erlaubte domains blockieren

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Keine Blockierung
settings-blocking-level-off-description = Die Blockierung von Werbung und Trackern durch { -brand-short-name } ist deaktiviert.
settings-blocking-level-balanced = Ausgewogene Blockierung
settings-blocking-level-balanced-description = Blockiert Werbung und Tracker und stört nur selten eine Website.
settings-blocking-level-strict = Strenge Blockierung
settings-blocking-level-strict-description = Blockiert mehr, etwa Social-Media-Schaltflächen und Betrugs-Websites. Manche Websites funktionieren dann möglicherweise nicht richtig.
settings-blocking-level-custom = Benutzerdefiniert
settings-blocking-level-custom-description = Sie wählen, welche Listen mit Werbung und Trackern { -brand-short-name } blockiert, und können eigene Listen hinzufügen.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Blockierungsstufe
settings-blocking-level-option-off = Aus
settings-blocking-level-option-balanced = Ausgewogen
settings-blocking-level-option-strict = Streng
settings-blocking-level-option-custom = Benutzerdefiniert

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Jetzt „Benutzerdefiniert“, ausgehend von den Listen von „{ $level }“.
settings-blocking-now-custom-added = Jetzt „Benutzerdefiniert“, ausgehend von den Listen von „{ $level }“. { $host } wurde hinzugefügt.
settings-blocking-list-added = { $host } wurde hinzugefügt.
settings-blocking-change-failed = Die Blockierung konnte nicht geändert werden.
settings-blocking-switched = Zu „{ $level }“ gewechselt.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Zu „{ $level }“ wechseln?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Die Listen von „{ $level }“ ersetzen Ihre benutzerdefinierte Auswahl.
        [one] Die Listen von „{ $level }“ ersetzen Ihre benutzerdefinierte Auswahl. Die Liste, die Sie hinzugefügt haben, wird entfernt.
       *[other] Die Listen von „{ $level }“ ersetzen Ihre benutzerdefinierte Auswahl. Die { $added } Listen, die Sie hinzugefügt haben, werden entfernt.
    }
settings-blocking-leave-custom-ok = „{ $level }“ verwenden

## The filter lists, shown under Custom

settings-blocking-lists-heading = Filterlisten
settings-blocking-lists-add = Liste hinzufügen
settings-blocking-lists-empty-title = Noch keine Listen
settings-blocking-lists-empty-body = Nichts wird blockiert, bis Sie eine Liste über ihre Adresse hinzufügen.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Von Ihnen hinzugefügt
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Diese Liste konnte heute nicht geladen werden. { -brand-short-name } verwendet die Kopie von vor { $days } Tag.
       *[other] Diese Liste konnte heute nicht geladen werden. { -brand-short-name } verwendet die Kopie von vor { $days } Tagen.
    }
settings-blocking-list-never-loaded = Diese Liste konnte nicht geladen werden. Aus dieser Liste wird noch nichts blockiert.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Sie haben diese Liste auf einem anderen Gerät hinzugefügt. { -brand-short-name } lädt die Liste auf diesem Gerät herunter, sobald Sie die Liste erlauben.
settings-blocking-list-allow = Auf diesem Gerät erlauben
settings-blocking-list-trusted-elsewhere = Sie haben dieser Liste auf einem anderen Gerät vertraut. Vertrauen Sie der Liste auch auf diesem Gerät, damit die Liste hier vertrauenswürdige Scriptlets ausführen kann.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Dieser Liste vertrauen
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Dieser Liste vertrauen: { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = { $name } entfernen
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } wurde entfernt.

## Adding a list by its address

settings-blocking-add-list-label = Adresse der Liste
settings-blocking-add-list-name = Filterliste hinzufügen
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Was die Liste blockiert
settings-blocking-add-list-empty = Fügen Sie die Adresse einer Filterliste ein.
settings-blocking-add-list-not-https = Geben Sie eine Listenadresse ein, die mit https:// beginnt.
settings-blocking-add-list-known = { -brand-short-name } kennt diese Liste bereits. Aktivieren Sie die Liste unten.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } ruft die Liste von dieser Adresse ab, benennt die Liste nach ihrem Titel und hält die Liste aktuell. Die Liste wird unter „{ $category }“ einsortiert.
settings-blocking-add-list-failed = Diese Adresse ist keine Liste, die { -brand-short-name } hinzufügen kann.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = „{ $name }“ vertrauen?
settings-blocking-trust-warning = Der Herausgeber der Liste könnte dann auf jeder Website Cookies setzen, auf Schaltflächen klicken und Antworten umschreiben.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = „Meine Filter“ könnten dann auf jeder Website Cookies setzen, auf Schaltflächen klicken und Antworten umschreiben.
settings-blocking-trust-ok-filters = Filtern vertrauen
settings-blocking-trust-ok-list = Liste vertrauen
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = „Meine Filter“ wurden auf einem anderen Gerät geändert, während Sie gefragt wurden. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = „{ $name }“ erlauben und vertrauen?
settings-blocking-allow-body = Auf einem anderen Gerät wird dieser Liste vertraut. { settings-blocking-trust-warning } Wenn Sie die Liste ohne Vertrauen erlauben, verliert die Liste das Vertrauen auf jedem Gerät.
settings-blocking-allow-ok = Erlauben und vertrauen
settings-blocking-allow-untrusted = Ohne Vertrauen erlauben

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Erlaubte Domains
settings-blocking-allowed-add = Domain hinzufügen
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } lässt alles von den Domains auf dieser Liste durch, egal auf welcher Website Sie sind. Um die Blockierung für eine einzelne Website zu deaktivieren, gehen Sie zu Einstellungen › Websites und öffnen Sie die Website.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Die Blockierung ist deaktiviert, erlaubte Domains haben deshalb gerade keine Wirkung. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Noch keine erlaubten Domains
settings-blocking-allowed-empty-body = Fügen Sie eine Domain hinzu, wenn die Blockierung etwas stört, das eine Website braucht.
settings-blocking-allowed-remove = { $domain } entfernen
settings-blocking-allowed-removed = { $domain } wurde entfernt. Listen können { $domain } wieder blockieren.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Gerade hinzugefügt
settings-blocking-allowed-add-label = Domain
settings-blocking-allowed-add-name = Erlaubte Domain hinzufügen
settings-blocking-allowed-add-preview = { -brand-short-name } blockiert nie Anfragen an diese Domain oder an eine Adresse unter der Domain.
settings-blocking-allowed-add-empty = Geben Sie eine Domain ein oder fügen Sie eine Adresse ein.
settings-blocking-allowed-add-invalid = Geben Sie eine Domain wie cdn.example.com ein.
settings-blocking-allowed-already = { $domain } ist bereits erlaubt.
settings-blocking-allowed-added = { $domain } wurde erlaubt.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Meine Filter
settings-blocking-my-filters-trusted = Vertrauenswürdige Scriptlets in „Meine Filter“ erlauben
settings-blocking-my-filters-note = Schreiben Sie hier Ihre eigenen Regeln, eine pro Zeile, in der Syntax von uBlock Origin. { -brand-short-name } verwendet Ihre Regeln zusammen mit den Listen.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Die Blockierung ist deaktiviert, „Meine Filter“ haben deshalb gerade keine Wirkung. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Ihre Regeln wurden auf einem anderen Gerät geändert. Vertrauen Sie „Meine Filter“ auf diesem Gerät erneut, damit Ihre Regeln vertrauenswürdige Scriptlets ausführen können.
settings-blocking-my-filters-note-off-changed = Die Blockierung ist deaktiviert, „Meine Filter“ haben deshalb gerade keine Wirkung. { settings-blocking-my-filters-note } Ihre Regeln wurden auf einem anderen Gerät geändert. Vertrauen Sie „Meine Filter“ auf diesem Gerät erneut, damit Ihre Regeln vertrauenswürdige Scriptlets ausführen können.
settings-blocking-my-filters-too-long = Diese Filter sind zu lang zum Speichern.
settings-blocking-my-filters-not-text = Filter können nur reinen Text enthalten.
settings-blocking-my-filters-saved = Gespeichert.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Meine Filter
    .placeholder = Eine Regel pro Zeile, zum Beispiel ||ads.example.com^ oder example.com##.banner
settings-blocking-my-filters-save = Speichern

## The section's Advanced switches

settings-blocking-page-rules = Seitenelemente ausblenden und Website-Korrekturen aus den Listen anwenden
settings-blocking-trusted-scriptlets = Vertrauenswürdige Scriptlets aus den Listen von uBlock Origin und aus den Listen verwenden, denen Sie vertrauen

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Werbung
settings-blocking-category-trackers = Tracker
settings-blocking-category-annoyances = Störende Elemente
settings-blocking-category-malware = Betrug und Schadsoftware
settings-blocking-category-fixes = Website-Korrekturen
settings-blocking-category-other = Sonstiges

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Fingerprinting
settings-fingerprinting-description = Mit Fingerprinting erkennt eine Website Ihr Gerät ohne Cookies wieder, anhand von Details wie Bildschirmgröße, Schriftarten und Grafik. Der Schutz von { -brand-short-name } lässt Ihr Gerät wie die Geräte anderer Personen aussehen und stört nur selten eine Website.
settings-fingerprinting-keywords = fingerprinting fingerabdruck identifizierer fingerprinter rfp canvas webgl streng
settings-fingerprinting-windows-label = Fingerprinting-Schutz
settings-fingerprinting-windows-all = In jedem Fenster
settings-fingerprinting-windows-private = Nur in privaten Fenstern
settings-fingerprinting-windows-off = Aus
settings-fingerprinting-strict-label = Strenger Fingerprinting-Schutz
settings-fingerprinting-restore = Standardeinstellungen von { -brand-short-name } wiederherstellen
settings-fingerprinting-restored = Die Standardeinstellungen von { -brand-short-name } wurden wiederhergestellt.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Einige Einstellungen weichen von den Standardeinstellungen von { -brand-short-name } ab
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Dieser Schalter weicht von der Standardeinstellung von { -brand-short-name } ab. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Aktiviert alle { $total } strengen Einstellungen, die Sie stärker schützen und mehr Websites stören können.
settings-fingerprinting-strict-all = Alle { $total } strengen Einstellungen sind aktiviert, und manche Websites funktionieren möglicherweise nicht richtig.
settings-fingerprinting-strict-some = { $on } von { $total } strengen Einstellungen sind aktiviert. Aktivieren Sie den Schalter, um jede strenge Einstellung zu verwenden.
settings-fingerprinting-strict-some-off-one = { $on } von { $total } strengen Einstellungen sind aktiviert. „{ $name }“ ist deaktiviert. Aktivieren Sie den Schalter, um jede strenge Einstellung zu verwenden.
settings-fingerprinting-strict-some-off-two = { $on } von { $total } strengen Einstellungen sind aktiviert. „{ $first }“ und „{ $second }“ sind deaktiviert. Aktivieren Sie den Schalter, um jede strenge Einstellung zu verwenden.
settings-fingerprinting-strict-some-on-one = { $on } von { $total } strengen Einstellungen ist aktiviert. Nur „{ $name }“ ist aktiviert. Aktivieren Sie den Schalter, um jede strenge Einstellung zu verwenden.
settings-fingerprinting-strict-some-on-two = { $on } von { $total } strengen Einstellungen sind aktiviert. Nur „{ $first }“ und „{ $second }“ sind aktiviert. Aktivieren Sie den Schalter, um jede strenge Einstellung zu verwenden.

## Privacy and protection: Tracking

settings-tracking-label = Tracking
settings-tracking-keywords = gpc global privacy control do not track dnt tracking verfolgung tracking-parameter parameter weiterleitung redirect referrer

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Tracking-Parameter aus den Adressen entfernen, die Sie öffnen
settings-tracking-bounce = Weiterleitungs-Tracking blockieren
settings-tracking-referrer-trim = Nie die vollständige Adresse einer Seite an die nächste Website senden, die Sie besuchen

## Privacy and protection: Data breach warnings

settings-breaches-label = Warnungen vor Datenlecks
settings-breaches-keywords = datenleck datenlecks datenpanne leck breach pwned leak
settings-breaches-warn-label = Vor Websites mit einem Datenleck im letzten Jahr warnen
settings-breaches-warn-description = { -brand-short-name } gleicht Websites mit der Liste der Datenlecks von Have I Been Pwned ab. { -brand-short-name } lädt diese Liste nur von Mozilla herunter, solange diese Warnung aktiviert ist.

## History and data: Private windows

settings-private-label = Private Fenster
settings-private-keywords = privat private fenster privater modus inkognito incognito benachrichtigungen downloads immer
settings-private-always-label = Jedes neue Fenster als privates Fenster öffnen
settings-private-always-description = Private Fenster haben Ihre Favoriten, aber nicht Ihre Workspaces und Pins. Bereits geöffnete Fenster ändern sich nicht.
settings-private-notifications-label = Websites erlauben, aus privaten Fenstern Benachrichtigungen zu senden
settings-private-notifications-description = Ihr System zeigt jede Benachrichtigung außerhalb des privaten Fensters an und behält die Benachrichtigung, nachdem das Fenster geschlossen wurde.
settings-private-delete-downloads = In einem privaten Fenster heruntergeladene Dateien löschen, wenn das Fenster geschlossen wird

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet bookmarklets javascript favoriten lesezeichen
settings-bookmarklets-run = Bookmarklets aus Favoriten ausführen

## Privacy and protection: Secure DNS

settings-dns-label = Sicheres DNS
settings-dns-description = Wählen Sie, wie { -brand-short-name } die Adresse jeder Website nachschlägt, die Sie besuchen.
settings-dns-keywords = dns doh trr dns über https dns over https resolver anbieter ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Resolver
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Interne Namen
settings-dns-exceptions-description = Diese Domains verwenden immer das DNS Ihres Netzwerks, etwa Namen in einem Heim- oder Firmennetzwerk.

# The three ways to look sites up, each with the line under it.
settings-dns-network = DNS Ihres Netzwerks
settings-dns-network-description = Funktioniert mit internen Namen, VPNs und Router-Filtern. Ihr Netzwerk kann sehen, welche Websites Sie nachschlagen.
settings-dns-fallback = Verschlüsselt, mit Ausweichlösung
settings-dns-fallback-description = Schlägt Websites über den Resolver unten nach und weicht auf das DNS Ihres Netzwerks aus, wenn der Resolver nicht antwortet.
settings-dns-strict = Nur verschlüsselt
settings-dns-strict-description = Schlägt Websites nur über den Resolver unten nach. Wenn der Resolver nicht erreichbar ist, werden Websites nicht geladen.

## History and data: Cookies and site data

settings-cookies-label = Cookies und Website-Daten
settings-cookies-keywords = cookies cookie website-daten daten speicher drittanbieter third party
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Jeden Cookie erlauben
settings-cookies-partition = Cookies jeder Website auf diese Website beschränken
settings-cookies-block-trackers = Cookies von Trackern blockieren
settings-cookies-block-unvisited = Cookies von nicht besuchten Websites blockieren
settings-cookies-block-other-sites = Cookies von anderen Websites blockieren
settings-cookies-block-all = Jeden Cookie blockieren

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Keiner davon
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Erweiterung hinzufügen
settings-passwords-save = Speichern
settings-passwords-adding = Die Erweiterung des Passwort-Managers wird hinzugefügt…
settings-passwords-install-failed = Die Erweiterung konnte nicht installiert werden. { -brand-short-name } versucht es beim nächsten Start erneut.
settings-passwords-saved = Gespeichert.
settings-passwords-failed = Der Passwort-Manager konnte nicht geändert werden.
settings-passwords-heading = Passwort-Manager
settings-passwords-lead = { -brand-short-name } speichert keine Passwörter. Wählen Sie Ihren Passwort-Manager, und { -brand-short-name } fügt die zugehörige Erweiterung hinzu.

## Passwords: Security keys

settings-security-keys-heading = Sicherheitsschlüssel
settings-security-keys-lead = Legen Sie die PIN eines Hardware-Sicherheitsschlüssels fest, sehen und entfernen Sie die Passkeys auf dem Sicherheitsschlüssel und fügen Sie Fingerabdrücke hinzu.
settings-security-keys-open = Sicherheitsschlüssel verwalten

## About: Release candidates

settings-release-candidates-label = Release Candidates
settings-release-candidates-keywords = release candidate vorabversion vorabversionen beta updates aktualisierungen
settings-release-candidates-receive-label = Release-Candidate-Updates erhalten
settings-release-candidates-receive-description = Probieren Sie jede Version aus, bevor die Version erscheint. Reguläre Versionen erhalten Sie in jedem Fall.

## About: Advanced

settings-log-level-label = Protokollstufe für die Diagnose
settings-log-level-keywords = protokoll log konsole console debug diagnose
settings-log-level-choose = Wählen Sie, wie viel { -brand-short-name } in die Browser-Konsole schreibt
settings-log-level-off = Aus
settings-log-level-error = Fehler
settings-log-level-warn = Warnungen
settings-log-level-info = Info
settings-log-level-debug = Debug
settings-log-level-all = Alles
settings-about-config-label = Erweiterte Einstellungen
settings-about-config-description = Ein falscher Wert in about:config kann { -brand-short-name } beschädigen.
settings-about-config-keywords = about:config einstellungen erweitert preferences
settings-about-config-open = about:config öffnen
settings-troubleshooting-label = Informationen zur Fehlerbehebung
settings-troubleshooting-description = Sehen Sie Details zu { -brand-short-name } und diesem Gerät, die Sie beim Melden eines Problems mitteilen können.
settings-troubleshooting-keywords = about:support fehlerbehebung problembehandlung support diagnose
settings-troubleshooting-open = about:support öffnen

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Seite
settings-console-page-tooltip = Meldungen von den eigenen Skripten der Seite
settings-console-extensions = Erweiterungen
settings-console-extensions-tooltip = Meldungen von Erweiterungen
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Meldungen von { -brand-short-name } selbst
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Meldungen einer einzelnen Erweiterung anzeigen
settings-console-all-extensions = Alle Erweiterungen
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Erweiterung { $id }
