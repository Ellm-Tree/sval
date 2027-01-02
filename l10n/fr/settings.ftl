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
settings-page-title = Paramètres
# The name of the list of categories, said by a screen reader.
settings-page-nav = Paramètres
# The search field's name and the words in it while it is empty.
settings-page-search = Rechercher dans les paramètres
# The name of the button that opens the user's Sval Card.
settings-page-card = Votre carte { -brand-short-name }
# Shown when a search of Settings finds nothing.
settings-page-no-results-title = Aucun paramètre ne correspond
settings-page-no-results-body = Vérifiez l’orthographe, ou essayez un autre mot.

# The name of the fold that holds a section's or a category's less used
# settings.
settings-advanced-label = Avancé

## Parts every category of Settings shares

# Cancels a question, or a row that adds an item to a list.
settings-ui-cancel = Annuler
# Adds the item typed into a row that adds to a list.
settings-ui-add = Ajouter
# Beside a line that says what just changed.
settings-ui-undo = Annuler
# How many of a list's items show while a search or a filter narrows it.
# Variables:
#   $shown (Number) - How many show.
#   $total (Number) - How many the list holds.
settings-ui-found = { $shown } sur { $total }
# The name of the button that leaves a page of a category.
# Variables:
#   $category (String) - The category's name, such as "History and data".
settings-ui-back = Retour à { $category }

## Settings' categories, each named in the list beside the page and in the
## title over its sections

settings-pane-general = Général
settings-pane-appearance = Apparence
settings-pane-tabs = Onglets
settings-pane-links = Liens
settings-pane-search = Recherche et Launcher
settings-pane-downloads = Téléchargements
settings-pane-privacy = Vie privée et protection
settings-pane-browsing-data = Historique et données
settings-pane-passwords = Mots de passe
settings-pane-sites = Sites
settings-pane-extensions = Extensions
settings-pane-agents = Agents
settings-pane-devices = Synchronisation et appareils
settings-pane-keyboard = Raccourcis clavier
settings-pane-about = À propos de { -brand-short-name }
# A page that opens from History and data.
settings-pane-history = Historique

## Headings over a group of a category's sections

settings-heading-accessibility = Accessibilité
settings-heading-blocking = Blocage et pistage
settings-heading-connections = Connexions
settings-heading-warnings = Avertissements

## General: Default browser

settings-default-is = { -brand-short-name } est votre navigateur par défaut.
settings-default-is-not = { -brand-short-name } n’est pas votre navigateur par défaut.
settings-default-keywords = navigateur par défaut defaut vérifier verifier default browser
settings-default-check-label = Vérifier au démarrage de { -brand-short-name }
settings-default-check-description = Si un autre navigateur est devenu le navigateur par défaut, { -brand-short-name } demande s’il faut revenir à { -brand-short-name }.

## General: New tabs

settings-new-tabs-label = Nouveaux onglets
settings-new-tabs-description = Un Workspace sans onglet démarre aussi avec un nouvel onglet.
settings-new-tabs-keywords = page d’accueil accueil nouvel onglet nouvelle fenêtre fenetre page vide adresse home homepage
settings-new-tabs-open-with = Les nouveaux onglets s’ouvrent avec
# The page Sval shows in a new tab.
settings-new-tabs-home = Accueil { -brand-short-name }
settings-new-tabs-blank = Une page vide
settings-new-tabs-custom = Une page que vous choisissez
settings-new-tabs-address = Adresse de la page
settings-new-tabs-favorites = Afficher les épingles sur l’Accueil { -brand-short-name }

## General: Confirmations

settings-confirmations-label = Confirmations
settings-confirmations-keywords = quitter avertir confirmer demander onglets
# Variables:
#   $key (String) - The keys that quit Sval, such as "⌘Q".
settings-confirmations-quit = Demander avant de quitter avec { $key }
settings-confirmations-many-tabs = Demander avant d’ouvrir beaucoup d’onglets à la fois

## General: Sval's language, Website language and Spelling

settings-language-label = Langue de { -brand-short-name }
settings-language-description = La langue des menus, des messages et des notifications de { -brand-short-name }.
settings-language-preferred = Langue
settings-language-keywords = langue langage traduction locale language
# Under the Language menu, while a language downloads.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
#   $share (Number) - How much of the download is done, from 0 to 1.
settings-language-downloading = { -brand-short-name } télécharge la langue { $language } ({ NUMBER($share, style: "percent") }).
# Variables:
#   $language (String) - The language's name in that language.
settings-language-download-failed = { -brand-short-name } n’a pas pu télécharger la langue { $language }.
# Under the name of the language { -brand-short-name } is in, when the list
# of the other languages didn't load.
settings-language-list-failed = { -brand-short-name } n’a pas pu charger les autres langues.
# The button beside settings-language-download-failed and
# settings-language-list-failed.
settings-language-try-again = Réessayer
settings-website-language-label = Langue des sites web
# "Tell sites all your languages" is site-fp-all-languages-label in
# site.ftl, "Privacy and protection" is settings-pane-privacy and
# "Fingerprinting" is settings-fingerprinting-label.
settings-website-language-description = Les sites web disponibles en plusieurs langues utilisent la première langue de cette liste. Pour laisser les sites web se rabattre sur les autres, activez Indiquer toutes vos langues aux sites dans Vie privée et protection › Empreinte numérique.
settings-website-language-keywords = langue langage sites web pages locale language
settings-website-language-order = Langues, par ordre de préférence
settings-website-language-add = Ajouter une langue
# The title of the dialog that settings-website-language-add opens.
settings-website-language-add-title = Ajouter une langue
settings-website-language-add-placeholder = Rechercher des langues
settings-website-language-add-none = Aucune langue ne correspond.
settings-spelling-label = Orthographe
settings-spelling-keywords = orthographe correcteur vérification verification dictionnaire dictionnaires spell
settings-spelling-installed = Dictionnaires installés
# Under the name of a dictionary that can't be removed.
settings-spelling-built-in = Fourni avec { -brand-short-name }
# Variables:
#   $name (String) - The dictionary's name.
settings-spelling-remove = Supprimer { $name }
settings-spelling-more = Obtenir d’autres dictionnaires

## General: Media

settings-media-pip-label = Afficher le bouton d’incrustation vidéo sur les vidéos
settings-media-pip-description = L’incrustation vidéo lit une vidéo dans une petite fenêtre qui reste au-dessus de vos autres fenêtres.
settings-media-pip-switching = Passer une vidéo en cours de lecture en incrustation vidéo quand vous changez d’onglet
settings-media-drm-label = Lire les vidéos protégées contre la copie (DRM)
settings-media-drm-description = Les services de streaming comme Netflix ont besoin des DRM pour lire des vidéos. { -brand-short-name } télécharge le logiciel Widevine de Google quand vous activez les DRM.
settings-media-keys-label = Contrôler la lecture avec les touches multimédias
settings-media-keys-description = Les touches lecture, pause et suivant de votre clavier ou de votre casque fonctionnent dans { -brand-short-name }, même quand vous êtes dans une autre application.

## Appearance: Theme

settings-theme-label = Thème
settings-theme-description = Choisissez clair ou sombre pour { -brand-short-name } et pour les sites web qui ont une version sombre.
settings-theme-follow-system = Suivre le système
# Omarchy is a Linux desktop.
settings-theme-omarchy-label = Utiliser les couleurs du thème Omarchy
settings-theme-omarchy-description = Les fenêtres de { -brand-short-name } partent de l’arrière-plan de votre thème Omarchy et se fondent dans la couleur de chaque Workspace.
settings-theme-transparency-label = Afficher la transparence des Workspaces
settings-theme-transparency-description = Désactivez ce paramètre pour rendre opaques les fenêtres, les menus et les boîtes de dialogue de { -brand-short-name } sur cet appareil. { -brand-short-name } sollicite alors moins la puce graphique.
settings-theme-manage = Gérer les thèmes

## Appearance: Accessibility

settings-text-size-label = Taille du texte
settings-text-size-description = Choisissez la taille du texte dans les fenêtres, les menus et les boîtes de dialogue de { -brand-short-name }. Les sites web gardent la même taille.
settings-text-size-keywords = plus grand plus gros agrandir police accessibilité accessibilite texte
# Variables:
#   $percent (Number) - A text size, such as 125.
settings-text-size-option = { $percent } %
settings-zoom-label = Zoom
settings-zoom-description = Les sites web s’ouvrent à cette taille.
settings-zoom-default = Zoom par défaut
settings-fonts-label = Polices
settings-fonts-description = Les sites web utilisent cette police et cette taille quand ils ne choisissent pas les leurs.
settings-fonts-font = Police
settings-fonts-size = Taille
settings-fonts-more = Plus de paramètres de polices
settings-colors-label = Couleurs et liens
settings-colors-description = Pour un contraste plus régulier, { -brand-short-name } peut afficher tous les sites web dans les couleurs que vous choisissez.
settings-colors-replace = Remplacer les couleurs des sites web par les vôtres
settings-colors-replace-auto = Uniquement quand votre système demande plus de contraste
settings-colors-replace-never = Jamais
settings-colors-replace-always = Toujours
settings-colors-choose = Choisir les couleurs…
settings-scrolling-label = Défilement
settings-scrolling-keywords = défilement defilement doux automatique scroll
settings-scrolling-autoscroll-label = Utiliser le défilement automatique
settings-scrolling-autoscroll-description = Cliquez avec le bouton central de la souris sur une page, puis déplacez le pointeur pour faire défiler.
settings-keyboard-nav-label = Clavier sur les pages web
settings-keyboard-nav-keywords = touche tab tabulation focus touches fléchées flechees curseur recherche à la saisie
settings-keyboard-nav-caret-label = Parcourir les pages avec un curseur de texte
settings-keyboard-nav-caret-description = Les touches fléchées déplacent un curseur dans le texte d’une page, comme dans un document.
settings-keyboard-nav-find-typing = Rechercher du texte dans une page dès que vous commencez à saisir

## Search and Launcher

settings-search-before-label = Avant la saisie
settings-search-before-description = Choisissez ce que le Launcher liste avec vos onglets récents avant que vous ne saisissiez quoi que ce soit.
settings-search-before-keywords = barre d’adresse launcher vide sites fréquents frequents récents recents
settings-search-before-frequent = Sites fréquents
settings-search-before-recent = Recherches récentes
settings-search-engines-label = Moteurs de recherche
settings-search-engines-description = Pour rechercher avec un autre moteur, saisissez le mot-clé du moteur dans le Launcher, puis votre recherche.
settings-search-engines-keywords = moteur de recherche par défaut defaut raccourcis mots-clés mots-cles
settings-search-engines-default = Moteur de recherche par défaut

## Downloads

settings-downloads-folder-label = Enregistrement des téléchargements
settings-downloads-folder-description = { -brand-short-name } enregistre les téléchargements dans ce dossier.
settings-downloads-always-ask = Demander où enregistrer chaque fichier
settings-file-types-label = Fichiers et applications
settings-file-types-description = Choisissez ce que { -brand-short-name } fait de chaque type de fichier, et des liens qui ouvrent une autre application, comme les liens d’e-mail.
settings-file-types-other = Pour tous les autres types de fichiers
settings-file-types-other-save = Enregistrer le fichier
settings-file-types-other-ask = Demander s’il faut ouvrir ou enregistrer le fichier

## Privacy and protection: Secure connections, and Dangerous sites and downloads

settings-https-label = Connexions sécurisées
settings-https-description = Une connexion sécurisée empêche les autres personnes sur votre réseau de lire ou de modifier une page. Demander avant qu’un site ne se charge sans connexion sécurisée s’appelle le mode HTTPS uniquement.
settings-https-ask = Demander avant de charger un site sans connexion sécurisée
settings-https-ask-every-window = Dans toutes les fenêtres
settings-https-ask-private = Uniquement dans les fenêtres privées
settings-https-ask-never = Jamais
settings-https-ask-never-description = { -brand-short-name } utilise quand même une connexion sécurisée pour certains sites.
settings-https-exceptions = Sites autorisés à se charger sans connexion sécurisée
settings-dangerous-label = Sites et téléchargements dangereux
settings-dangerous-description = { -brand-short-name } compare les sites et les téléchargements à des listes d’arnaques et de logiciels malveillants connus.
# A warning over the three switches below, while any of them is off.
settings-dangerous-warning = Si l’un de ces paramètres est désactivé, vous êtes moins protégé contre les arnaques, les sites malveillants et les téléchargements dangereux.
settings-dangerous-sites = Bloquer les sites dangereux et trompeurs
settings-dangerous-downloads = Bloquer les téléchargements dangereux
settings-dangerous-uncommon = Avertir en cas de logiciels indésirables ou peu courants

## History and data: History

settings-history-label = Historique
settings-history-description = Choisissez ce que { -brand-short-name } mémorise après sa fermeture.
settings-history-remember = Conserver l’historique
settings-history-custom = Conserver uniquement ce que vous choisissez
settings-history-never = Ne jamais conserver l’historique
settings-history-never-description = { -brand-short-name } arrête d’enregistrer les pages que vous visitez, vos téléchargements et ce que vous saisissez dans les champs de recherche et les formulaires. L’historique déjà enregistré reste jusqu’à ce que vous l’effaciez.
settings-history-choices-label = Ce que { -brand-short-name } mémorise
settings-history-choices-description = Choisissez si { -brand-short-name } enregistre votre historique de navigation, de téléchargement, de recherche et de formulaires.

## Privacy and protection: Advanced

settings-certificates-label = Certificats
settings-certificates-description = Un certificat prouve qu’une connexion sécurisée aboutit bien au vrai site web.
settings-certificates-third-party-label = Faire confiance aux certificats racines installés sur cet appareil
settings-certificates-third-party-description = Les logiciels de sécurité et les entreprises installent leurs propres certificats pour vérifier les connexions sécurisées.
settings-proxy-label = Proxy
settings-proxy-description = Un proxy se place entre { -brand-short-name } et Internet, comme celui que peut utiliser votre entreprise.

## About

# The heading over the switches for how updates are installed.
settings-updates-installing = Installation des mises à jour
settings-help-label = Aide
settings-help-docs = Documentation de { -brand-short-name }
settings-help-privacy = Politique de confidentialité
# r/Sval is the community's name on Reddit and stays as it is.
settings-help-reddit = r/Sval sur Reddit
settings-help-bluesky = { -brand-short-name } sur Bluesky
settings-import-export-label = Importation et exportation
settings-import-export-description = Récupérez vos onglets, vos favoris et votre historique d’un autre navigateur, ou emportez-les vers un autre navigateur.

## General: Battery and performance

settings-battery-label = Batterie et performances
settings-battery-keywords = économiseur d’énergie economiseur batterie énergie energie alimentation secteur branché débranché performances accélération acceleration matérielle battery saver
settings-battery-saver-label = Activer l’économiseur d’énergie
settings-battery-saver-description = L’économiseur d’énergie prolonge l’autonomie de votre batterie. Quand l’économiseur d’énergie est activé, { -brand-short-name } dessine moins d’images sur un écran rapide, ralentit les onglets en arrière-plan et met un Workspace en veille 30 minutes après que vous l’avez quitté.
# The three answers to settings-battery-saver-label.
settings-battery-saver-unplugged = Quand cet appareil est sur batterie
settings-battery-saver-always = Toujours
settings-battery-saver-never = Jamais
settings-battery-acceleration-label = Utiliser l’accélération graphique matérielle
settings-battery-acceleration-description = { -brand-short-name } dessine les pages et les vidéos avec la puce graphique de cet appareil. Si les pages s’affichent mal ou si les vidéos saccadent, désactivez l’accélération graphique matérielle et redémarrez { -brand-short-name }.

## The notice that opens from the toolbar's Battery Saver button

settings-battery-notice-heading = L’économiseur d’énergie est activé
settings-battery-notice-body = { -brand-short-name } dessine moins d’images sur un écran rapide, ralentit les onglets en arrière-plan et met un Workspace en veille 30 minutes après que vous l’avez quitté.
settings-battery-notice-settings = Paramètres de l’économiseur d’énergie
settings-battery-notice-off = Désactiver pour l’instant

## Appearance: Workspace panel

settings-panel-label = Panneau Workspace
settings-panel-description = Le panneau Workspace est l’endroit où se trouvent vos onglets et vos groupes.
settings-panel-keywords = panneau côté cote gauche droite bord épingles epingles rangées rangees lignes panel
settings-panel-side-label = Côté de la fenêtre
settings-panel-side-left = Gauche
settings-panel-side-right = Droite
settings-panel-side-failed = Impossible de déplacer le panneau Workspace.
settings-panel-reveal-label = Afficher le panneau Workspace masqué au bord de la fenêtre
settings-panel-reveal-description = Maintenez le pointeur au bord de la fenêtre pour faire revenir le panneau Workspace.
# Takes the description's place while the toolbar is in the Workspace panel.
settings-panel-reveal-description-toolbar = Maintenir le pointeur au bord de la fenêtre permet aussi d’atteindre la barre d’outils à la souris quand le panneau Workspace est masqué.
settings-panel-pins-rows = Nombre de rangées d’épingles à afficher

## Appearance: Workspace switcher

settings-switcher-label = Sélecteur de Workspace
settings-switcher-description = Le sélecteur se trouve en haut du panneau Workspace et vous fait passer d’un Workspace à l’autre.
settings-switcher-keywords = sélecteur selecteur bandeau menu noms défilement defilement workspaces switcher
settings-switcher-show-as = Afficher vos Workspaces sous forme de
settings-switcher-menu = Menu
settings-switcher-menu-description = Un bouton qui nomme le Workspace où vous êtes et ouvre la liste de vos Workspaces.
settings-switcher-strip = Bandeau
settings-switcher-strip-description = Une rangée de tous vos Workspaces.
settings-switcher-names-label = Noms des Workspaces dans le bandeau
settings-switcher-names-all = Tous les Workspaces
settings-switcher-names-current = Uniquement le Workspace actuel
settings-switcher-names-none = Aucun
settings-switcher-names-none-description = Pointez sur l’icône d’un Workspace pour voir le nom du Workspace.
settings-switcher-name-place-label = Emplacement du nom d’un Workspace
settings-switcher-name-place-below = Sous l’icône
settings-switcher-name-place-beside = À côté de l’icône
settings-switcher-wheel-label = Défilement sur le bandeau avec une souris ou un pavé tactile
# The two answers to settings-switcher-wheel-label.
settings-switcher-wheel-slide = Fait glisser le bandeau
settings-switcher-wheel-switch = Change de Workspace

## Appearance: Address bar and toolbar

settings-toolbar-label = Barre d’adresse et barre d’outils
settings-toolbar-keywords = adresse barre d’outils zero-g flottante plein écran ecran toolbar
settings-toolbar-place-label = Emplacement de la barre d’adresse et de la barre d’outils
settings-toolbar-place-above = En haut de la fenêtre
settings-toolbar-place-above-description = La barre d’adresse et les boutons de la barre d’outils forment une rangée en haut de la fenêtre.
settings-toolbar-place-panel = Dans le panneau Workspace
settings-toolbar-place-panel-description = La barre d’adresse et les boutons de la barre d’outils se trouvent en haut du panneau Workspace, et la page occupe toute la hauteur de la fenêtre.
# The name of the layout whose address bar floats over the page.
settings-toolbar-place-zero-g = Zero-G
settings-toolbar-place-zero-g-description = Le panneau Workspace est masqué, et la barre d’adresse et les contrôles du site flottent dans une barre de verre en haut de la page.
settings-toolbar-fullscreen-autohide = Masquer la barre d’outils en plein écran

## Appearance: Addresses in the address bar

settings-address-display-label = Adresses dans la barre d’adresse
settings-address-display-keywords = adresse url domaine chemin complète complete termes de recherche
settings-address-display-how-much = Partie de l’adresse d’une page à afficher
settings-address-display-domain = Nom du site
settings-address-display-path = Site et chemin
settings-address-display-full = Adresse complète
settings-address-display-search-terms = Sur une page de résultats de recherche, afficher les mots de votre recherche à la place de l’adresse

## Appearance: Address bar buttons, a switch for each button

settings-address-pins-label = Boutons de la barre d’adresse
# "Site settings" is site-menu-label in site.ftl.
settings-address-pins-description = Choisissez les boutons présents dans la barre d’adresse sur tous les sites. Vous pouvez aussi épingler un bouton depuis le menu Paramètres du site.
settings-address-pins-keywords = épingler epingler barre d’outils boutons javascript snip retirer markup colorshift adresse nettoyée nettoyee
settings-address-pin-javascript = JavaScript
settings-address-pin-javascript-description = Active ou désactive JavaScript pour le site où vous êtes, puis actualise l’onglet.
settings-address-pin-remove = Retirer de ce site
# "My filters" is settings-blocking-my-filters.
settings-address-pin-remove-description = Retire une partie d’un site à chaque visite, sous forme de règle dans Mes filtres.
settings-address-pin-snip = Snip
settings-address-pin-snip-description = Retire une partie de la page ouverte jusqu’à l’actualisation.
settings-address-pin-markup = Markup
settings-address-pin-markup-description = Ajoutez des tâches, des commentaires et des surlignages à la page, et partagez-les.
settings-address-pin-colorshift = Colorshift
settings-address-pin-colorshift-description = Change l’apparence, pour vous, du site où vous êtes.
settings-address-pin-clean-address = Copier l’adresse nettoyée
settings-address-pin-clean-address-description = Copie l’adresse de la page sans les codes de pistage que les sites ajoutent aux liens.

## Why a Workspace's transparency doesn't show on this device, said where a
## Workspace's color is chosen

# The system's own setting turns transparency off, on macOS, Windows and
# Linux.
settings-transparency-system-macos = Le réglage Réduire la transparence de macOS est activé.
settings-transparency-system-windows = Le paramètre Effets de transparence de Windows est désactivé.
settings-transparency-system-linux = Le réglage de contraste élevé de votre bureau est activé.
settings-transparency-unsupported-windows = La transparence nécessite Windows 11 version 22H2 ou ultérieure.
settings-transparency-unsupported-linux = La transparence ne fonctionne pas sur votre bureau Linux.
# settings-theme-transparency-label is off.
settings-transparency-off = La transparence est désactivée sur cet appareil.

## Tabs: Idle tabs

settings-archive-label = Onglets inactifs
# "Archived Tabs" is a part of the History window.
settings-archive-description = Les onglets que vous n’avez utilisés sur aucun appareil quittent leur Workspace. Vous retrouverez ces onglets dans l’historique, sous Onglets archivés.
settings-archive-keywords = archiver archive onglets inactifs fermeture automatique inutilisés inutilises groupes splits jamais
settings-archive-tabs = Archiver les onglets inactifs des Workspaces
# A menu of the four times below follows this label.
settings-archive-tabs-after = Un onglet est inactif après
settings-archive-tabs-after-12h = 12 heures
settings-archive-tabs-after-24h = 24 heures
settings-archive-tabs-after-7d = 7 jours
settings-archive-tabs-after-30d = 30 jours
settings-archive-groups-label = Archiver aussi les onglets des groupes et des Splits
# "Never Archive" is a choice in a tab's menu.
settings-archive-groups-description = Un onglet réglé sur Ne jamais archiver reste dans son Workspace.
# A menu of numbers of days follows this label.
settings-archive-keep = Conserver les onglets archivés pendant
# Variables:
#   $days (Number) - How many days archived tabs are kept.
settings-archive-keep-days =
    { $days ->
        [one] { $days } jour
       *[other] { $days } jours
    }

## Links: the idle Peeks row, under settings-links-peek-label

settings-archive-peeks = Archiver les Peeks inactifs
# A menu of the four times below follows this label.
settings-archive-peeks-after = Un Peek est inactif après
settings-archive-peeks-after-hour = 1 heure
settings-archive-peeks-after-six-hours = 6 heures
settings-archive-peeks-after-day = 1 jour
settings-archive-peeks-after-week = 1 semaine

## Tabs: Satellite Feeds

settings-feeds-label = Flux Satellite
settings-feeds-keywords = flux satellite feeds rss atom lu lus masquer articles publications
settings-feeds-hide-read = Masquer les articles RSS une fois lus

## Tabs: Switching tabs and Workspaces
## Variables:
##   $keys (String) - The keys for Ctrl+Tab as this system spells them, such
##     as "⌃⇥".

settings-tab-switching-label = Changement d’onglet et de Workspace
settings-tab-switching-keywords = onglet aperçu apercu survol ctrl tab récents recents balayer balayage workspaces
settings-tab-switching-preview-label = Afficher un aperçu quand vous pointez sur un onglet
settings-tab-switching-preview-description = L’aperçu s’affiche aussi quand vous allez à un onglet avec le clavier.
settings-tab-switching-recent-label = { $keys } bascule vers les onglets récemment utilisés
settings-tab-switching-recent-description = Maintenez la première touche et appuyez à nouveau sur Tab pour remonter plus loin. Quand ce paramètre est désactivé, { $keys } passe à l’onglet suivant du Workspace.
settings-tab-switching-swipe-label = Balayer latéralement sur le panneau Workspace pour changer de Workspace
settings-tab-switching-swipe-description = Balayez vers la gauche ou la droite avec deux doigts, ou faites défiler latéralement avec votre souris : chaque balayage déplace la fenêtre d’un Workspace. Pour utiliser la molette principale de la souris, maintenez Maj pendant le défilement.

## Keyboard shortcuts: the table of commands and their shortcuts

# The table's column headings, which a screen reader reads.
settings-keyboard-column-command = Commande
settings-keyboard-column-shortcut = Raccourci clavier
settings-keyboard-column-actions = Actions
# The buttons beside a shortcut.
settings-keyboard-change = Modifier
settings-keyboard-cancel = Annuler
settings-keyboard-clear = Effacer
settings-keyboard-reset = Réinitialiser
# In a shortcut's place for a command that has none.
settings-keyboard-none = Aucun
# In the place of the click that opens a Quick Peek while Quick Peek is off.
settings-keyboard-off = Désactivé
# The name and the placeholder of the field that takes a command's new
# shortcut.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-shortcut = Nouveau raccourci clavier pour { $command }
settings-keyboard-new-shortcut-placeholder = Appuyez sur la nouvelle touche
# The same for the click that opens a Quick Peek.
# Variables:
#   $command (String) - The command's name.
settings-keyboard-new-click = Nouveau clic pour { $command }
settings-keyboard-new-click-placeholder = Maintenez les touches et cliquez ici
# Shown in the field for a key that can't be a shortcut.
settings-keyboard-not-a-key = Touche non utilisable comme raccourci

## Why a click can't be the click that opens a Quick Peek, shown in the
## field that takes the click
## Variables:
##   $click (String) - The click as this system spells it, such as
##     "⌥-click".

settings-keyboard-click-middle = Le clic central ouvre un nouvel onglet
settings-keyboard-click-menu = { $click } ouvre le menu contextuel
settings-keyboard-click-tab = { $click } ouvre un nouvel onglet
settings-keyboard-click-peek = { $click } ouvre un Peek
settings-keyboard-click-other = { $click } ne peut pas ouvrir de Quick Peek

## The question when a new shortcut is another command's already
## Variables:
##   $shortcut (String) - The shortcut, such as "⌘K".
##   $command (String) - The command the shortcut moves to.
##   $other (String) - The command that has the shortcut.

settings-keyboard-conflict-title = Attribuer { $shortcut } à { $command } ?
settings-keyboard-conflict-body = { $shortcut } est le raccourci clavier de { $other }, qui n’aura plus de raccourci.
settings-keyboard-conflict-ok = Déplacer le raccourci

## The question before every shortcut goes back to its default

settings-keyboard-reset-all-title = Réinitialiser tous les raccourcis clavier ?
settings-keyboard-reset-all-body = Chaque raccourci clavier que vous avez modifié reprend la valeur par défaut de { -brand-short-name }.
settings-keyboard-reset-all-ok = Tout réinitialiser
# The button that asks the question.
settings-keyboard-reset-all = Réinitialiser tous les raccourcis clavier
# Over the shortcuts that extensions add.
settings-keyboard-extensions-lead = Vos extensions ajoutent ces raccourcis clavier.

## Links: Links from other apps

settings-links-apps-label = Liens des autres applications
settings-links-apps-keywords = peek liens externes avertir actualiser recharger isolé isole archiver inactif
settings-links-peek-label = Ouvrir les liens des autres applications dans un Peek
# Under settings-links-peek-label while the switch is on.
settings-links-peek-on = Un Peek s’ouvre dans une petite fenêtre au-dessus de l’application et ne fait partie d’aucun Workspace. Pour garder la page, ouvrez-la dans un Workspace.
# Under settings-links-peek-label while the switch is off.
settings-links-peek-off = Les liens des autres applications s’ouvrent dans un nouvel onglet de la fenêtre au premier plan.
settings-links-peek-warn-label = Avertir avant que la page d’un Peek ne soit actualisée
settings-links-peek-warn-description = La page d’un Peek doit être actualisée pour s’ouvrir dans un Workspace aux connexions différentes, comme un Workspace isolé. La page perd ce que vous avez saisi, et vous devrez peut-être vous reconnecter.

## Links: Links in pages
## Variables:
##   $click (String) - The click that opens a Quick Peek, such as "⌥-click".

settings-links-pages-label = Liens dans les pages
settings-links-pages-keywords = quick peek épingles epingles nouvel onglet arrière-plan arriere-plan focus
settings-links-quick-peek-label = Ouvrir un lien dans un Quick Peek avec { $click }
# Under settings-links-quick-peek-label while the switch is on. "Settings ›
# Keyboard shortcuts" is the category settings-pane-keyboard.
settings-links-quick-peek-on = Le lien s’ouvre par-dessus l’onglet actuel, avec les connexions de l’onglet. Pour changer le clic, allez dans Paramètres › Raccourcis clavier.
# Under settings-links-quick-peek-label while the switch is off.
settings-links-quick-peek-off = Quand ce réglage est désactivé, { $click } fonctionne comme sans { -brand-short-name }.
settings-links-pins-quick-peek = Ouvrir les liens d’une épingle dans un Quick Peek quand un lien mène à un autre site ou ouvre un nouvel onglet
settings-links-switch-to-new-tabs = Quand un lien s’ouvre dans un nouvel onglet, passer au nouvel onglet

## Links: Link Docking, the rules that send a site's links to a Workspace

settings-links-rules-label = Link Docking
# "Skip the Peek" is settings-links-rule-skip-peek.
settings-links-rules-description = Une règle envoie les liens d’un site provenant d’autres applications vers le Workspace que vous choisissez. Un lien correspondant s’ouvre dans un Peek avec les connexions du Workspace, et le bouton du Peek déplace la page dans le Workspace. Quand les Peeks sont désactivés ou que Ignorer le Peek est activé pour la règle, le lien s’ouvre dans un nouvel onglet du Workspace. { -brand-short-name } utilise la première règle qui correspond.
settings-links-rules-keywords = règles regles routage amarrer amarrage dock docking workspace
settings-links-rules-empty-title = Aucune règle pour l’instant
settings-links-rules-empty-body = Ajoutez une règle pour amarrer dans un Workspace les liens d’un site provenant d’autres applications.
# The name of the list of rules.
settings-links-rules-list = Règles, dans l’ordre
settings-links-rules-add = Ajouter une règle

## One rule's row
## Variables:
##   $number (Number) - The rule's place in the list, from 1.
##   $value (String) - The site or the part of an address the rule matches.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

# The two kinds of rule, in a row and in the menu settings-links-rule-kind.
settings-links-rule-kind-site = Site
settings-links-rule-kind-contains = L’adresse contient
# The name of the handle that drags a rule to another place.
settings-links-rule-move = Déplacer la règle { $number }, { $value }
settings-links-rule-edit = Modifier la règle { $number }
settings-links-rule-edit-tooltip = Modifier la règle
settings-links-rule-delete = Supprimer la règle { $number }
settings-links-rule-delete-tooltip = Supprimer la règle
settings-links-rule-deleted = Règle { $number }, { $rule }, supprimée.
# A warning on a rule that a rule above always wins over. The second
# message follows the first in the same line. Its $number and $rule are the
# rule above.
settings-links-rule-never-applies = Cette règle ne s’applique jamais.
settings-links-rule-never-applies-why = La règle { $number }, { $rule }, correspond toujours en premier.
# Under the Workspace's name, for a rule with settings-links-rule-skip-peek on.
settings-links-rule-opens-as-tab = S’ouvre dans un onglet
# The tooltip of the mark beside an isolated Workspace's name.
settings-links-rule-isolated = Isolé : les sites de ce Workspace ne voient pas les connexions des autres Workspaces
# In place of the Workspace of a rule whose Workspace was deleted.
settings-links-rule-no-workspace = Aucun Workspace
settings-links-rule-no-workspace-peek = Le Workspace de cette règle a été supprimé. Choisissez un autre Workspace, sinon les liens s’ouvrent dans un Peek.
settings-links-rule-no-workspace-tab = Le Workspace de cette règle a été supprimé. Choisissez un autre Workspace, sinon les liens s’ouvrent dans un nouvel onglet de la fenêtre au premier plan.

## Adding or editing a rule
## Variables:
##   $number (Number) - A rule's place in the list, from 1.
##   $value (String) - The site or the part of an address as typed, such as
##     "notion.so".
##   $workspace (String) - The chosen Workspace's name.
##   $rule (String) - A rule's site, or its part of an address in quotation
##     marks.

settings-links-form-label = Site ou partie d’une adresse
settings-links-form-add-name = Ajouter une règle
# The name of the menu of the two kinds of rule.
settings-links-rule-kind = Correspondance par
settings-links-form-open-in = Ouvrir dans
# The name of the menu of Workspaces.
settings-links-form-workspace = Workspace
settings-links-form-choose-workspace = Choisissez un Workspace
# An isolated Workspace in the menu of Workspaces.
settings-links-form-workspace-isolated = { $workspace } (isolé)
settings-links-rule-skip-peek = Ignorer le Peek
settings-links-form-save = Enregistrer
settings-links-form-hint-site = Saisissez un site, comme notion.so, ou collez une adresse.
settings-links-form-hint-contains = Saisissez une partie d’adresse, comme github.com/acme.
settings-links-form-invalid-site = Saisissez un site comme notion.so, ou collez une adresse.
settings-links-form-invalid-contains = Utilisez au moins 3 caractères, sans espace.
settings-links-form-duplicate = La règle { $number } concerne déjà { $rule }.
settings-links-form-needs-workspace = Choisissez un Workspace.
# What the rule being typed will do. One of these six shows, then any of
# the four sentences after them that apply, in that order.
settings-links-form-preview-site-peek = Quand une autre application ouvre un lien vers { $value } ou un sous-domaine de { $value }, { -brand-short-name } ouvre la page dans un Peek avec les connexions du Workspace « { $workspace } ».
settings-links-form-preview-site-tab = Quand une autre application ouvre un lien vers { $value } ou un sous-domaine de { $value }, { -brand-short-name } ouvre la page dans un nouvel onglet du Workspace « { $workspace } ».
settings-links-form-preview-site-skip = Quand une autre application ouvre un lien vers { $value } ou un sous-domaine de { $value }, { -brand-short-name } ouvre la page dans un nouvel onglet du Workspace « { $workspace } », sans passer par la fenêtre Peek habituelle.
settings-links-form-preview-contains-peek = Quand une autre application ouvre un lien dont l’adresse contient « { $value } », { -brand-short-name } ouvre la page dans un Peek avec les connexions du Workspace « { $workspace } ».
settings-links-form-preview-contains-tab = Quand une autre application ouvre un lien dont l’adresse contient « { $value } », { -brand-short-name } ouvre la page dans un nouvel onglet du Workspace « { $workspace } ».
settings-links-form-preview-contains-skip = Quand une autre application ouvre un lien dont l’adresse contient « { $value } », { -brand-short-name } ouvre la page dans un nouvel onglet du Workspace « { $workspace } », sans passer par la fenêtre Peek habituelle.
settings-links-form-isolated = Le Workspace « { $workspace } » est isolé.
# $number and $rule are a rule above the one being typed.
settings-links-form-covered = La règle { $number }, { $rule }, correspond toujours en premier : cette règle ne s’appliquerait donc jamais. Vous pouvez quand même enregistrer cette règle, puis la faire glisser au-dessus de la règle { $number }.
# Variables:
#   $count (Number) - How many rules below would never apply.
#   $numbers (String) - Their places in the list: one number, or several
#     joined by settings-links-form-numbers.
settings-links-form-covers =
    { $count ->
        [one] La règle { $numbers } ne s’appliquerait plus jamais après cela.
       *[other] Les règles { $numbers } ne s’appliqueraient plus jamais après cela.
    }
# Joins the places of several rules into a list, one number at a time.
# Variables:
#   $numbers (String) - The numbers so far, such as "2" or "2 and 3".
#   $number (Number) - The next number.
settings-links-form-numbers = { $numbers } et { $number }
# Puts the sentences above that apply one after another.
# Variables:
#   $words (String) - The sentences so far.
#   $sentence (String) - The next sentence.
settings-links-form-next-sentence = { $words } { $sentence }
settings-links-form-added = Règle { $number } ajoutée.
settings-links-form-saved = Règle { $number } enregistrée.

## Search and Launcher: Kagi. Kagi, Privacy Pass and Session Link are
## Kagi's own names.

# Whether a Session Link is saved.
settings-kagi-link-saved = Enregistré.
settings-kagi-link-not-set = Non défini.
settings-kagi-link-refused = Ce n’est pas un Session Link de Kagi. Copiez à nouveau le lien depuis Kagi.
settings-kagi-signed-in = Connecté à Kagi.
settings-kagi-sign-in-opened = Connectez-vous à Kagi dans la fenêtre qui s’est ouverte.
settings-kagi-sign-in = Se connecter à Kagi
# The button that asks Kagi again whether the plan has Privacy Pass.
settings-kagi-check-again = Vérifier à nouveau
settings-kagi-link-lead = Si votre abonnement Kagi ne comprend pas Privacy Pass, collez votre Session Link pour rechercher dans les fenêtres privées.
settings-kagi-link-label = Session Link de Kagi
settings-kagi-link-save = Enregistrer
settings-kagi-link-clear = Effacer

## How private windows sign in to Kagi

# Variables:
#   $count (Number) - How many Privacy Pass searches are left.
settings-kagi-private-ready =
    { $count ->
        [one] Fenêtres privées : connectées avec Privacy Pass. { $count } recherche restante.
       *[other] Fenêtres privées : connectées avec Privacy Pass. { $count } recherches restantes.
    }
# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-private-out = Fenêtres privées : vous avez utilisé les recherches Privacy Pass de ce mois. Le compteur sera remis à zéro le { $date }.
settings-kagi-private-unsupported-link = Votre abonnement Kagi ne comprend pas Privacy Pass : les fenêtres privées utilisent donc votre Session Link.
settings-kagi-private-unsupported = Votre abonnement Kagi ne comprend pas Privacy Pass : les fenêtres privées sont donc déconnectées.
settings-kagi-private-link = Les fenêtres privées utilisent votre Session Link.
settings-kagi-private-waiting = Les fenêtres privées se connecteront quand Kagi aura envoyé des recherches Privacy Pass.

## The page a private window's Kagi search opens once the month's Privacy
## Pass searches are used

# Variables:
#   $date (String) - The day the searches reset, such as "January 5".
settings-kagi-tokens-reset = Les fenêtres privées se connectent à Kagi avec Privacy Pass, et Kagi en autorise un nombre fixe chaque mois. Le compteur sera remis à zéro le { $date }.
# The page's title, its heading, and its lines. settings-kagi-tokens-reset
# stands in for settings-kagi-tokens-allowance once the day is known.
settings-kagi-tokens-title = Recherches Kagi épuisées
settings-kagi-tokens-heading = Les recherches Kagi privées de ce mois sont épuisées
settings-kagi-tokens-allowance = Les fenêtres privées se connectent à Kagi avec Privacy Pass, et Kagi en autorise un nombre fixe chaque mois.
settings-kagi-tokens-normal = Les fenêtres normales continuent de rechercher avec Kagi comme d’habitude.

## Privacy and protection: Ad and tracker blocking

settings-blocking-label = Blocage des publicités et des traqueurs
settings-blocking-description = { -brand-short-name } bloque les publicités et les traqueurs qui vous suivent de site en site. Les modifications s’appliquent au prochain chargement d’une page.
settings-blocking-keywords = publicités publicites pubs bloqueur adblock traqueurs pisteurs listes de filtres ublock domaines autorisés autorises

## The blocking levels, and the line under the chosen one

settings-blocking-level-off = Aucun blocage
settings-blocking-level-off-description = Le blocage des publicités et des traqueurs de { -brand-short-name } est désactivé.
settings-blocking-level-balanced = Blocage équilibré
settings-blocking-level-balanced-description = Bloque les publicités et les traqueurs, et perturbe rarement un site.
settings-blocking-level-strict = Blocage strict
settings-blocking-level-strict-description = Bloque davantage, par exemple les boutons de réseaux sociaux et les sites frauduleux. Certains sites peuvent mal fonctionner.
settings-blocking-level-custom = Personnalisé
settings-blocking-level-custom-description = Vous choisissez les listes de publicités et de traqueurs que { -brand-short-name } bloque, et pouvez ajouter les vôtres.
# The name of the choice of level, and its four choices.
settings-blocking-level-label = Niveau de blocage
settings-blocking-level-option-off = Désactivé
settings-blocking-level-option-balanced = Équilibré
settings-blocking-level-option-strict = Strict
settings-blocking-level-option-custom = Personnalisé

## What the section says after a change of level
## Variables:
##   $level (String) - A level's name, such as "Balanced Blocking".
##   $host (String) - The host of an added list's address, such as
##     "example.org".

# "Custom" is settings-blocking-level-custom.
settings-blocking-now-custom = Niveau Personnalisé désormais, à partir des listes du niveau { $level }.
settings-blocking-now-custom-added = Niveau Personnalisé désormais, à partir des listes du niveau { $level }. { $host } a été ajouté.
settings-blocking-list-added = { $host } a été ajouté.
settings-blocking-change-failed = Impossible de modifier le blocage.
settings-blocking-switched = Niveau actuel : { $level }.

## The question before a level replaces the lists chosen under Custom
## Variables:
##   $level (String) - The level's name, such as "Balanced Blocking".
##   $added (Number) - How many lists the user added by address.

settings-blocking-leave-custom-title = Passer au niveau { $level } ?
settings-blocking-leave-custom-body =
    { $added ->
        [0] Les listes du niveau { $level } remplacent votre sélection personnalisée.
        [one] Les listes du niveau { $level } remplacent votre sélection personnalisée. La liste que vous avez ajoutée est supprimée.
       *[other] Les listes du niveau { $level } remplacent votre sélection personnalisée. Les { $added } listes que vous avez ajoutées sont supprimées.
    }
settings-blocking-leave-custom-ok = Utiliser { $level }

## The filter lists, shown under Custom

settings-blocking-lists-heading = Listes de filtres
settings-blocking-lists-add = Ajouter une liste
settings-blocking-lists-empty-title = Aucune liste pour l’instant
settings-blocking-lists-empty-body = Rien n’est bloqué tant que vous n’avez pas ajouté une liste par son adresse.
# Beside the name of a list the user added by its address.
settings-blocking-list-added-by-you = Ajoutée par vous
# Variables:
#   $days (Number) - How many days old the copy in use is.
settings-blocking-list-stale =
    { $days ->
        [one] Impossible de charger cette liste aujourd’hui. { -brand-short-name } utilise la copie d’il y a { $days } jour.
       *[other] Impossible de charger cette liste aujourd’hui. { -brand-short-name } utilise la copie d’il y a { $days } jours.
    }
settings-blocking-list-never-loaded = Impossible de charger cette liste. Rien de cette liste n’est encore bloqué.
# A button follows this text: settings-blocking-list-allow.
settings-blocking-list-unconfirmed = Vous avez ajouté cette liste sur un autre appareil. { -brand-short-name } téléchargera la liste ici quand vous l’aurez autorisée.
settings-blocking-list-allow = Autoriser sur cet appareil
settings-blocking-list-trusted-elsewhere = Vous avez fait confiance à cette liste sur un autre appareil. Faites-lui aussi confiance ici pour la laisser exécuter des scriptlets de confiance sur cet appareil.
# The label of the switch under a list the user added.
settings-blocking-list-trust = Faire confiance à cette liste
# The same switch's name for a screen reader.
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-trust-named = Faire confiance à cette liste : { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-remove = Supprimer { $name }
# Variables:
#   $name (String) - The list's name.
settings-blocking-list-removed = { $name } a été supprimée.

## Adding a list by its address

settings-blocking-add-list-label = Adresse de la liste
settings-blocking-add-list-name = Ajouter une liste de filtres
# The name of the menu that chooses one of the categories below.
settings-blocking-add-list-category = Ce que la liste bloque
settings-blocking-add-list-empty = Collez l’adresse d’une liste de filtres.
settings-blocking-add-list-not-https = Saisissez une adresse de liste commençant par https://.
settings-blocking-add-list-known = { -brand-short-name } connaît déjà cette liste. Activez la liste ci-dessous.
# Variables:
#   $category (String) - One of the categories below, such as "Ads".
settings-blocking-add-list-preview = { -brand-short-name } récupère la liste à cette adresse, la nomme d’après son titre et la tient à jour. La liste est rangée sous { $category }.
settings-blocking-add-list-failed = Cette adresse n’est pas une liste que { -brand-short-name } peut ajouter.

## Trusting a list, which lets it run trusted scriptlets
## Variables:
##   $name (String) - The list's name, or settings-blocking-my-filters.

settings-blocking-trust-title = Faire confiance à { $name } ?
settings-blocking-trust-warning = L’éditeur de la liste pourrait alors définir des cookies, cliquer sur des boutons et réécrire des réponses sur n’importe quel site.
# The same warning for settings-blocking-my-filters, which has no publisher.
settings-blocking-trust-warning-filters = Mes filtres pourraient alors définir des cookies, cliquer sur des boutons et réécrire des réponses sur n’importe quel site.
settings-blocking-trust-ok-filters = Faire confiance aux filtres
settings-blocking-trust-ok-list = Faire confiance à la liste
# Takes the warning's place when the filters changed while the question was
# open.
settings-blocking-trust-changed = Mes filtres ont changé sur un autre appareil pendant que la question vous était posée. { settings-blocking-trust-warning-filters }
settings-blocking-allow-title = Autoriser { $name } et lui faire confiance ?
settings-blocking-allow-body = Cette liste est de confiance sur un autre appareil. { settings-blocking-trust-warning } Si vous autorisez la liste sans lui faire confiance, la liste perd la confiance sur tous les appareils.
settings-blocking-allow-ok = Autoriser et faire confiance
settings-blocking-allow-untrusted = Autoriser sans faire confiance

## Allowed domains
## Variables:
##   $domain (String) - A domain, such as "cdn.example.com".

settings-blocking-allowed-heading = Domaines autorisés
settings-blocking-allowed-add = Ajouter un domaine
# "Settings › Sites" is the Sites category of Settings, settings-pane-sites.
settings-blocking-allowed-note = { -brand-short-name } laisse passer tout ce qui vient des domaines de cette liste, quel que soit le site où vous êtes. Pour désactiver le blocage sur un seul site, allez dans Paramètres › Sites et ouvrez le site.
# The same note while the level is settings-blocking-level-off.
settings-blocking-allowed-note-off = Le blocage est désactivé : les domaines autorisés n’ont donc aucun effet pour l’instant. { settings-blocking-allowed-note }
settings-blocking-allowed-empty-title = Aucun domaine autorisé pour l’instant
settings-blocking-allowed-empty-body = Ajoutez un domaine quand le blocage empêche de fonctionner quelque chose dont un site a besoin.
settings-blocking-allowed-remove = Supprimer { $domain }
settings-blocking-allowed-removed = { $domain } a été supprimé. Les listes peuvent à nouveau bloquer { $domain }.
# Beside a domain added since the page opened.
settings-blocking-allowed-just-added = Ajouté à l’instant
settings-blocking-allowed-add-label = Domaine
settings-blocking-allowed-add-name = Ajouter un domaine autorisé
settings-blocking-allowed-add-preview = { -brand-short-name } ne bloque jamais les requêtes vers ce domaine ni vers aucune adresse sous ce domaine.
settings-blocking-allowed-add-empty = Saisissez un domaine, ou collez une adresse.
settings-blocking-allowed-add-invalid = Saisissez un domaine comme cdn.example.com.
settings-blocking-allowed-already = { $domain } est déjà autorisé.
settings-blocking-allowed-added = { $domain } est autorisé.

## My filters: the user's own rules

# The name the rules go by, as in settings-blocking-trust-title.
settings-blocking-my-filters = Mes filtres
settings-blocking-my-filters-trusted = Laisser Mes filtres utiliser des scriptlets de confiance
settings-blocking-my-filters-note = Écrivez ici vos propres règles, une par ligne, dans la syntaxe de uBlock Origin. { -brand-short-name } utilise vos règles avec les listes.
# The same note while the level is settings-blocking-level-off.
settings-blocking-my-filters-note-off = Le blocage est désactivé : Mes filtres n’ont donc aucun effet pour l’instant. { settings-blocking-my-filters-note }
# The same note once the rules changed on another device.
settings-blocking-my-filters-note-changed = { settings-blocking-my-filters-note } Vos règles ont changé sur un autre appareil : faites à nouveau confiance à Mes filtres ici pour laisser vos règles exécuter des scriptlets de confiance.
settings-blocking-my-filters-note-off-changed = Le blocage est désactivé : Mes filtres n’ont donc aucun effet pour l’instant. { settings-blocking-my-filters-note } Vos règles ont changé sur un autre appareil : faites à nouveau confiance à Mes filtres ici pour laisser vos règles exécuter des scriptlets de confiance.
settings-blocking-my-filters-too-long = Ces filtres sont trop longs pour être enregistrés.
settings-blocking-my-filters-not-text = Les filtres ne peuvent contenir que du texte brut.
settings-blocking-my-filters-saved = Enregistré.
# The field that holds the rules: its name, and the words in it while it is
# empty.
settings-blocking-my-filters-field =
    .aria-label = Mes filtres
    .placeholder = Une règle par ligne, comme ||ads.example.com^ ou example.com##.banner
settings-blocking-my-filters-save = Enregistrer

## The section's Advanced switches

settings-blocking-page-rules = Masquer des éléments de page et appliquer les correctifs de sites des listes
settings-blocking-trusted-scriptlets = Utiliser les scriptlets de confiance des listes de uBlock Origin et des listes auxquelles vous faites confiance

## What a filter list blocks: the headings the lists are grouped under, and
## the choices of settings-blocking-add-list-category

settings-blocking-category-ads = Publicités
settings-blocking-category-trackers = Traqueurs
settings-blocking-category-annoyances = Nuisances
settings-blocking-category-malware = Arnaques et logiciels malveillants
settings-blocking-category-fixes = Correctifs de sites
settings-blocking-category-other = Autres

## Privacy and protection: Fingerprinting. Each protection's own label and
## note are in site.ftl, as site-fp-*.

settings-fingerprinting-label = Empreinte numérique
settings-fingerprinting-description = Le pistage par empreinte numérique permet à un site de reconnaître votre appareil sans cookies, à partir de détails comme la taille de l’écran, les polices et les graphismes. La protection de { -brand-short-name } fait ressembler votre appareil à ceux des autres, et perturbe rarement un site.
settings-fingerprinting-keywords = empreinte numérique numerique fingerprinting pistage rfp canvas webgl strict
settings-fingerprinting-windows-label = Protection contre l’empreinte numérique
settings-fingerprinting-windows-all = Dans toutes les fenêtres
settings-fingerprinting-windows-private = Uniquement dans les fenêtres privées
settings-fingerprinting-windows-off = Désactivée
settings-fingerprinting-strict-label = Protection stricte contre l’empreinte numérique
settings-fingerprinting-restore = Restaurer les valeurs par défaut de { -brand-short-name }
settings-fingerprinting-restored = Les valeurs par défaut de { -brand-short-name } ont été restaurées.
# Beside the closed Advanced of the section.
settings-fingerprinting-advanced-changed = Certains paramètres diffèrent des valeurs par défaut de { -brand-short-name }
# Under an Advanced switch that is not as it comes.
# Variables:
#   $note (String) - What the switch does, a sentence of its own from
#     site.ftl.
settings-fingerprinting-changed = Ce réglage diffère de la valeur par défaut de { -brand-short-name }. { $note }

## The line under settings-fingerprinting-strict-label
## Variables:
##   $total (Number) - How many strict settings there are.
##   $on (Number) - How many of them are on.
##   $name, $first, $second (String) - The labels of strict settings, from
##     site.ftl.

settings-fingerprinting-strict-none = Active les { $total } paramètres stricts, qui vous protègent davantage et peuvent perturber plus de sites.
settings-fingerprinting-strict-all = Les { $total } paramètres stricts sont activés, et certains sites peuvent mal fonctionner.
settings-fingerprinting-strict-some = { $on } paramètres stricts sur { $total } sont activés. Activez ce réglage pour utiliser tous les paramètres stricts.
settings-fingerprinting-strict-some-off-one = { $on } paramètres stricts sur { $total } sont activés. Paramètre désactivé : { $name }. Activez ce réglage pour utiliser tous les paramètres stricts.
settings-fingerprinting-strict-some-off-two = { $on } paramètres stricts sur { $total } sont activés. Paramètres désactivés : { $first } et { $second }. Activez ce réglage pour utiliser tous les paramètres stricts.
settings-fingerprinting-strict-some-on-one = { $on } paramètre strict sur { $total } est activé. Seul paramètre activé : { $name }. Activez ce réglage pour utiliser tous les paramètres stricts.
settings-fingerprinting-strict-some-on-two = { $on } paramètres stricts sur { $total } sont activés. Seuls paramètres activés : { $first } et { $second }. Activez ce réglage pour utiliser tous les paramètres stricts.

## Privacy and protection: Tracking

settings-tracking-label = Pistage
settings-tracking-keywords = gpc global privacy control do not track dnt pistage suivi tracking paramètres parametres redirection referrer référent referent

# The switches in Tracking's Advanced.
settings-tracking-query-stripping = Retirer les paramètres de pistage des adresses que vous ouvrez
settings-tracking-bounce = Bloquer le pistage par redirection
settings-tracking-referrer-trim = Ne jamais envoyer l’adresse complète d’une page au site suivant que vous visitez

## Privacy and protection: Data breach warnings

settings-breaches-label = Avertissements de fuites de données
settings-breaches-keywords = fuite fuites de données donnees violation piratage pwned breach
settings-breaches-warn-label = Avertir pour les sites ayant subi une fuite de données au cours de l’année écoulée
settings-breaches-warn-description = { -brand-short-name } compare les sites à la liste de fuites de Have I Been Pwned, que { -brand-short-name } télécharge auprès de Mozilla uniquement tant que cet avertissement est activé.

## History and data: Private windows

settings-private-label = Fenêtres privées
settings-private-keywords = privé prive privée privee notifications téléchargements telechargements toujours navigation privée mode
settings-private-always-label = Ouvrir chaque nouvelle fenêtre comme fenêtre privée
settings-private-always-description = Les fenêtres privées ont vos favoris, mais pas vos Workspaces ni vos épingles. Les fenêtres déjà ouvertes ne changent pas.
settings-private-notifications-label = Laisser les sites web envoyer des notifications depuis les fenêtres privées
settings-private-notifications-description = Votre système affiche chaque notification en dehors de la fenêtre privée, et conserve la notification après la fermeture de la fenêtre.
settings-private-delete-downloads = Supprimer les fichiers téléchargés dans une fenêtre privée à la fermeture de la fenêtre

## Privacy and protection: Bookmarklets, in Advanced

settings-bookmarklets-label = Bookmarklets
settings-bookmarklets-keywords = bookmarklet javascript favoris
settings-bookmarklets-run = Exécuter les bookmarklets des favoris

## Privacy and protection: Secure DNS

settings-dns-label = DNS sécurisé
settings-dns-description = Choisissez comment { -brand-short-name } recherche l’adresse de chaque site que vous visitez.
settings-dns-keywords = dns doh trr dns via https dns over https résolveur resolveur ech
# The heading over the choice of a DNS resolver.
settings-dns-resolver = Résolveur
# Opens the list of domains that never use secure DNS.
settings-dns-exceptions-label = Noms internes
settings-dns-exceptions-description = Ces domaines utilisent toujours le DNS de votre réseau, comme les noms d’un réseau domestique ou professionnel.

# The three ways to look sites up, each with the line under it.
settings-dns-network = Le DNS de votre réseau
settings-dns-network-description = Fonctionne avec les noms internes, les VPN et les filtres du routeur. Votre réseau peut voir les sites que vous recherchez.
settings-dns-fallback = Chiffré, avec solution de repli
settings-dns-fallback-description = Recherche les sites via le résolveur ci-dessous, et via le DNS de votre réseau en cas d’échec.
settings-dns-strict = Chiffré uniquement
settings-dns-strict-description = Recherche les sites uniquement via le résolveur ci-dessous. Si le résolveur est inaccessible, les sites ne se chargent pas.

## History and data: Cookies and site data

settings-cookies-label = Cookies et données de sites
settings-cookies-keywords = cookies données de sites donnees stockage tiers
# A menu of the six choices below follows this label.
settings-cookies-behavior = Cookies
settings-cookies-allow-all = Autoriser tous les cookies
settings-cookies-partition = Limiter les cookies de chaque site à ce site
settings-cookies-block-trackers = Bloquer les cookies des traqueurs
settings-cookies-block-unvisited = Bloquer les cookies des sites que vous n’avez pas visités
settings-cookies-block-other-sites = Bloquer les cookies des autres sites
settings-cookies-block-all = Bloquer tous les cookies

## Passwords: Password manager

# The last choice in the list of password managers.
settings-passwords-none = Aucun de ceux-ci
# The button that applies the choice: for a password manager, and for
# settings-passwords-none.
settings-passwords-add-extension = Ajouter l’extension
settings-passwords-save = Enregistrer
settings-passwords-adding = Ajout de l’extension du gestionnaire de mots de passe…
settings-passwords-install-failed = Impossible d’installer l’extension. { -brand-short-name } réessaiera à son prochain démarrage.
settings-passwords-saved = Enregistré.
settings-passwords-failed = Impossible de changer de gestionnaire de mots de passe.
settings-passwords-heading = Gestionnaire de mots de passe
settings-passwords-lead = { -brand-short-name } ne conserve pas les mots de passe. Choisissez votre gestionnaire de mots de passe, et { -brand-short-name } ajoute l’extension de ce gestionnaire.

## Passwords: Security keys

settings-security-keys-heading = Clés de sécurité
settings-security-keys-lead = Définissez le code PIN d’une clé de sécurité matérielle, consultez et supprimez les clés d’accès que la clé contient, et ajoutez des empreintes digitales.
settings-security-keys-open = Gérer les clés de sécurité

## About: Release candidates

settings-release-candidates-label = Versions candidates
settings-release-candidates-keywords = version candidate release candidate bêta beta mises à jour
settings-release-candidates-receive-label = Recevoir les mises à jour des versions candidates
settings-release-candidates-receive-description = Essayez chaque version avant sa sortie. Les versions normales continuent d’arriver dans les deux cas.

## About: Advanced

settings-log-level-label = Niveau du journal de diagnostic
settings-log-level-keywords = journal log console débogage debogage debug diagnostic
settings-log-level-choose = Choisissez ce que { -brand-short-name } écrit dans la console du navigateur
settings-log-level-off = Désactivé
settings-log-level-error = Erreurs
settings-log-level-warn = Avertissements
settings-log-level-info = Informations
settings-log-level-debug = Débogage
settings-log-level-all = Tout
settings-about-config-label = Préférences avancées
settings-about-config-description = Une mauvaise valeur dans about:config peut empêcher { -brand-short-name } de fonctionner.
settings-about-config-keywords = about:config préférences preferences
settings-about-config-open = Ouvrir about:config
settings-troubleshooting-label = Informations de dépannage
settings-troubleshooting-description = Consultez des informations sur { -brand-short-name } et sur cet appareil, à partager quand vous signalez un problème.
settings-troubleshooting-keywords = about:support dépannage depannage assistance diagnostic
settings-troubleshooting-open = Ouvrir about:support

## The Web Console's filters for where a message came from, in the
## developer tools

# The three filter buttons, each with its tooltip.
settings-console-page = Page
settings-console-page-tooltip = Messages des scripts de la page
settings-console-extensions = Extensions
settings-console-extensions-tooltip = Messages des extensions
settings-console-sval = { -brand-short-name }
settings-console-sval-tooltip = Messages de { -brand-short-name }
# The menu that narrows the Extensions filter to one extension.
settings-console-one-extension-tooltip = Afficher les messages d’une seule extension
settings-console-all-extensions = Toutes les extensions
# An extension whose name is unknown, such as one removed since it logged.
# Variables:
#   $id (String) - The first characters of the extension's internal id.
settings-console-unnamed-extension = Extension { $id }
