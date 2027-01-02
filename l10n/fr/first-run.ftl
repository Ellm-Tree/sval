# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### First run: the dialog a new profile opens with, its introduction, each
### of its steps and the welcome that ends it.

## The dialog and the buttons its steps share

first-run-title = Bienvenue dans { -brand-short-name }
first-run-back = Retour
first-run-later = Ignorer la configuration
first-run-quit = Quitter { -brand-short-name }
first-run-continue = Continuer
first-run-start-browsing = Commencer à naviguer
first-run-try-again = Réessayer
first-run-cancel = Annuler
# The name of the progress bar, which a screen reader says with its value.
first-run-progress = Progression de la configuration
# "Continue" is the label of first-run-continue.
first-run-step-failed = Une erreur s’est produite. Cliquez sur Continuer pour réessayer.

## The language button, at the top of the introduction's first frame when
## this release has language packs. Its label is the name of the language
## { -brand-short-name } is in, and it opens a list of the languages, each
## named in that language. Choosing one downloads it and puts first run in
## it at once.

# The button's tooltip, which a screen reader says after the language's
# name.
first-run-language = Langue
# The name of the bar under the button that fills as a language downloads,
# which a screen reader says with its value.
first-run-language-progress = Progression du téléchargement
# Shown under the button. { -brand-short-name } stays in the language it
# was in.
# Variables:
#   $language (String) - The language's name in that language, such as
#     "Deutsch".
first-run-language-failed = { -brand-short-name } n’a pas pu télécharger la langue { $language }.

## The introduction: four frames, each a heading and a body, with a moving
## picture of { -brand-short-name } above the last three.

first-run-intro-welcome-heading = Bienvenue dans { -brand-short-name }
first-run-intro-welcome-body = Voici un aperçu rapide du fonctionnement de { -brand-short-name }.
first-run-intro-workspaces-heading = Vos onglets vivent dans des Workspaces
first-run-intro-workspaces-body = Un Workspace réunit les onglets et les groupes de ce sur quoi vous travaillez. Utilisez le sélecteur au-dessus de vos onglets pour passer d’un Workspace à l’autre. Affichez des onglets côte à côte avec les Splits.
# Variables:
#   $keys - The keys that open the Launcher, drawn as key caps. Put it
#     where the keys read best in the sentence.
first-run-intro-launcher-heading = Appuyez sur { $keys } pour ouvrir le Launcher
first-run-intro-launcher-body = Saisissez du texte pour rechercher sur le Web, aller à n’importe quel onglet ouvert dans n’importe quel Workspace, ou lancer une commande. Utilisez les raccourcis @ pour rechercher sur un site précis.
first-run-intro-data-heading = Vos données restent les vôtres
first-run-intro-data-body = { -brand-short-name } bloque les moyens qu’utilisent les entreprises pour vous pister. Vos onglets sont synchronisés via un stockage que vous contrôlez, et { -brand-short-name } ne collecte aucune donnée personnelle. Un assistant IA sur cet appareil ne peut utiliser { -brand-short-name } que si vous le voulez. Sinon, l’IA peut être entièrement désactivée.
first-run-intro-next = Suivant
# The last frame's button, which leaves the introduction for the steps.
first-run-intro-get-started = Commencer
first-run-intro-skip = Ignorer

## The introduction's pictures show made-up Workspaces, groups and tabs.
## Everything in this group is sample content: localize it freely, with
## names, places and errands that read as natural in your language. Keep
## each one short, since it shows in a narrow tab row.

# The panel's button that opens a new tab, as the picture draws it.
first-run-scene-new-tab = Nouvel onglet
first-run-scene-work-name = Travail
first-run-scene-work-tab-roadmap = Feuille de route T3
first-run-scene-work-tab-inbox = Boîte de réception
# Two tabs shown side by side.
first-run-scene-work-split-review = Revue de design
first-run-scene-work-split-spec = Brouillon de spec
# A group of tabs in the Work Workspace.
first-run-scene-work-group-name = Lancement
first-run-scene-work-group-tab-press = Dossier de presse
first-run-scene-work-group-tab-status = Page d’état
first-run-scene-home-name = Maison
first-run-scene-home-tab-groceries = Courses
first-run-scene-home-tab-bill = Facture d’électricité
first-run-scene-home-tab-recipes = Recettes du soir
first-run-scene-home-group-name = Jardin
first-run-scene-home-group-tab-seeds = Commande de graines
first-run-scene-home-group-tab-tomato = Soin des tomates
# Also named beside the open tab the Launcher's picture finds.
first-run-scene-trip-name = Voyage à Lisbonne
first-run-scene-trip-tab-flights = Vols
first-run-scene-trip-tab-apartment = Appartement à Alfama
first-run-scene-trip-tab-tram = Horaires du tram 28
first-run-scene-trip-group-name = Restos
first-run-scene-trip-group-tab-pasteis = Pastéis de Belém
first-run-scene-trip-group-tab-market = Time Out Market

## The Launcher's picture types a search and shows what the search finds.
## Sample content as above. The typed words are in lowercase, as someone
## types them. The picture shows in bold where the typed words match a
## title or a suggestion, so keep first-run-scene-launcher-query inside
## the titles and suggestions below.

# What the picture types into the Launcher.
first-run-scene-launcher-query = lisbonne
# The first letters of first-run-scene-launcher-query, shown where the
# picture stands still.
first-run-scene-launcher-query-start = lisb
# The title of an open tab the search finds.
first-run-scene-launcher-tab-title = Appartement à Lisbonne, Alfama
# The title of a page from history the search finds.
first-run-scene-launcher-history-title = Tram 28 · Tramways de Lisbonne
first-run-scene-launcher-suggestion-weather = lisbonne météo en mai
first-run-scene-launcher-suggestion-train = lisbonne porto en train
# What the picture types to search a map site.
first-run-scene-launcher-site-query = alfama

## The first step's question

first-run-question-heading = Est-ce la première fois que vous utilisez { -brand-short-name } ?
first-run-question-new = Je découvre { -brand-short-name }
first-run-question-new-detail = Configurez { -brand-short-name } sur cet appareil.
first-run-question-join = J’utilise { -brand-short-name } sur un autre appareil
first-run-question-join-detail = Récupérez vos Workspaces sur cet appareil.

## Joining another device: choosing the folder the other device syncs to
## Variables:
##   $name (String) - A cloud service, such as "Dropbox".
##   $where (String) - A cloud service or a file server's address.
##   $host (String) - An SMB server's address, such as "nas.local".

first-run-join-folder-heading = Choisissez le dossier dans lequel votre autre appareil synchronise
first-run-join-folder-body = { -brand-short-name } cherche vos Workspaces dans ce dossier.
first-run-choose-folder = Choisir un dossier…
first-run-connect-smb = Se connecter à un serveur SMB…
first-run-connect-webdav = Se connecter à un serveur WebDAV…
first-run-connect-cloud = Se connecter à { $name }…
# What Google calls its service. Google's branding rules keep the name whole.
first-run-google-drive-name = Google Drive
first-run-setting-up = Configuration de la synchronisation via { $where }…
first-run-connecting = Connexion à { $where }…
# Shown above the place of the folder that was chosen.
first-run-connected-to = Connecté à { $where }
first-run-folder-chosen = Dossier choisi
# The button beside the chosen folder that brings back the ways to choose
# another.
first-run-change-folder = Modifier
first-run-choose-another = Choisir un autre dossier
first-run-send-report = Envoyer un rapport…
first-run-start-new-instead = Repartir de zéro
first-run-start-syncing-here = Démarrer la synchronisation ici
first-run-folder-empty = Aucun autre appareil ne synchronise dans ce dossier.
first-run-folder-empty-icloud = Aucun autre appareil ne synchronise dans ce dossier. Si vous venez de configurer iCloud Drive sur cet appareil, vos fichiers sont peut-être encore en cours de téléchargement.

## Connecting to an SMB or WebDAV server, or to a Nextcloud. All three use
## the same labels for their fields.
## Variables:
##   $host (String) - The server's address, such as "nas.local".

first-run-webdav-heading = Se connecter à un serveur WebDAV
first-run-nextcloud-heading = Se connecter à Nextcloud
first-run-smb-heading = Se connecter à un serveur SMB
first-run-smb-host = Adresse du serveur
# The name of a shared folder on the server.
first-run-smb-share = Partage
# An example of a share's name, shown in the empty field.
first-run-smb-share-placeholder = Partage
first-run-smb-user = Nom d’utilisateur
first-run-smb-password = Mot de passe
first-run-smb-connect = Se connecter
first-run-smb-choose = Choisissez un dossier sur { $host }
first-run-smb-not-kept = { -brand-short-name } n’a pas pu enregistrer le mot de passe, et n’a donc pas utilisé le dossier.

## Choosing a folder in a cloud service
## Variables:
##   $name (String) - The cloud service, such as "Dropbox"; in
##     first-run-cloud-creating, the new folder's name.

first-run-cloud-heading = Choisissez un dossier { $name }
# Goes up to the folder that holds the one shown.
first-run-cloud-up = Retour
first-run-cloud-new-folder = Nouveau dossier…
first-run-cloud-folder-name = Nom du dossier
first-run-cloud-create = Créer
first-run-cloud-use = Utiliser ce dossier
first-run-cloud-loading = Chargement…
first-run-cloud-creating = Création de « { $name } »…
first-run-cloud-setting-up = Configuration de votre { $name }…
first-run-cloud-empty = Aucun dossier
# Google shows an app only the files the app made.
first-run-cloud-empty-googledrive = Aucun dossier pour l’instant. { -brand-short-name } ne voit que les dossiers que { -brand-short-name } crée dans votre Google Drive.
first-run-cloud-sign-in-failed = { -brand-short-name } n’a pas pu se connecter à { $name }.
first-run-cloud-not-kept = { -brand-short-name } n’a pas pu enregistrer la connexion à { $name }, et n’a donc pas utilisé le dossier.

## Joining another device: the code, the wait and the backup key
## Variables:
##   $service (String) - The cloud service the folder is in, such as
##     "iCloud Drive".
##   $folder (String) - The folder's name.

first-run-join-code-heading = Saisissez le code affiché sur votre autre appareil
# "Settings", "Sync and devices", "Your devices" and "Add a device…" are labels
# in { -brand-short-name }'s Settings.
first-run-join-code-body = Sur votre autre appareil, allez dans Paramètres › Synchronisation et appareils › Vos appareils et choisissez Ajouter un appareil… pour afficher un code.
first-run-code-label = Code
first-run-code-wrong = Ce code n’a pas fonctionné. Vérifiez le code sur votre autre appareil et saisissez-le à nouveau.
first-run-waiting-for-service = En attente de la synchronisation de { $service } depuis votre autre appareil…
first-run-waiting = En attente de votre autre appareil…
first-run-waiting-note-service = Cela peut prendre quelques minutes. Votre autre appareil doit aussi enregistrer dans { $folder }.
first-run-waiting-note = Votre autre appareil doit aussi enregistrer dans { $folder }.
first-run-use-backup = Restaurer depuis une sauvegarde
first-run-join-backup-heading = Saisissez votre clé de secours
first-run-join-backup-body = { -brand-short-name } vous a montré cette clé lorsque vous avez configuré la synchronisation. Cherchez la clé dans votre gestionnaire de mots de passe, ou dans le fichier ou l’impression que vous avez gardés.
first-run-backup-label = Clé de secours
first-run-adopting = Ouverture de vos onglets et paramètres…
first-run-joined = Vos onglets et vos paramètres sont là.

## What is wrong with the folder, when joining fails

first-run-problem-gone = Le dossier n’existe plus. Si le dossier se trouve sur un lecteur réseau ou une clé USB, reconnectez le lecteur.
first-run-problem-denied = { -brand-short-name } n’a pas la permission de modifier les fichiers du dossier.
first-run-problem-offline = { -brand-short-name } ne peut pas lire le dossier. Si le dossier se trouve sur un lecteur réseau, vérifiez que vous êtes connecté au réseau.
first-run-problem-too-large = { -brand-short-name } ne peut pas ouvrir un fichier du dossier, car le fichier est trop volumineux.
first-run-problem-bug = { -brand-short-name } ne peut pas ouvrir vos onglets et paramètres. Il s’agit d’un problème dans { -brand-short-name }. Envoyez un rapport pour que le problème puisse être corrigé.

## Importing from another browser

first-run-import-heading = Récupérez vos données d’un autre navigateur
first-run-import-body = Vos onglets ouverts arrivent dans des Workspaces. Chaque profil ou Space devient un Workspace { -brand-short-name }. Vos marque-pages vont dans le menu Favoris de { -brand-short-name }.
# Arc is another browser, which gives each of its users a card.
first-run-import-arc-card = Votre carte Arc vous suit aussi, avec vos années passées sur Arc. Vous pourrez voir la carte à la fin de la configuration.

## The first Workspace

first-run-workspace-heading = Nommez votre premier Workspace
first-run-workspace-body = Un Workspace réunit les onglets et les groupes de ce sur quoi vous travaillez.
# The name the first Workspace starts with, which the user can change.
first-run-workspace-name = Workspace par défaut
# The name of the list of emoji to pick the Workspace's emoji from.
first-run-workspace-emoji = Émoji

## The search engine. Each engine has a line saying what sets it apart.
## Variables:
##   $engine (String) - A search engine's name, such as "DuckDuckGo".

first-run-search-heading = Choisissez un moteur de recherche
first-run-search-join-body = Votre autre appareil utilise { $engine }. { -brand-short-name } a donc choisi { $engine } par défaut ici.
first-run-search-detail-ddg = Ne vous piste pas. Les publicités correspondent seulement à ce que vous recherchez.
first-run-search-detail-startpage = Les résultats de Google, sans le pistage de Google.
first-run-search-detail-brave = Les résultats propres à Brave. Ne dresse pas de profil de vous.
first-run-search-detail-kagi = Payant, sans publicité. Vous pouvez faire monter ou descendre des sites dans les résultats.
first-run-search-detail-google = Le plus de résultats. Vous piste pour afficher des publicités.
first-run-search-detail-bing = La recherche de Microsoft. Vous piste pour afficher des publicités.
first-run-search-detail-ecosia = Utilise ses bénéfices pour planter des arbres.
first-run-search-detail-qwant = Basé en Europe. Ne conserve pas votre historique de recherche.
first-run-search-detail-perplexity = Des réponses par IA, avec des liens vers les sources.
first-run-search-detail-wikipedia = Recherche uniquement dans Wikipédia.
first-run-search-kagi = Kagi nécessite un compte.
first-run-search-kagi-sign-in = Se connecter à Kagi
first-run-search-kagi-open = Une nouvelle fenêtre s’est ouverte. Connectez-vous à Kagi dans cette fenêtre.
# Opens Kagi's sign-in window again.
first-run-search-kagi-open-again = Rouvrir
first-run-search-kagi-signed-in = Connecté à Kagi.
# Shown in a bar at the top of the window that Kagi's sign-in opens in.
first-run-search-kagi-window = Connectez-vous ou inscrivez-vous à Kagi. Cette fenêtre se ferme toute seule quand vous avez terminé.

## How much to block

first-run-privacy-heading = Que doit bloquer { -brand-short-name } ?
first-run-privacy-off = Aucun blocage
first-run-privacy-off-detail = Les sites chargent toutes les publicités et tous les traqueurs qu’ils demandent.
first-run-privacy-balanced = Blocage équilibré
first-run-privacy-balanced-detail = Bloque les publicités et les traqueurs. La plupart des sites fonctionnent comme d’habitude.
first-run-privacy-strict = Blocage strict
first-run-privacy-strict-detail = Bloque aussi les bandeaux de cookies, les boutons de réseaux sociaux et les traqueurs dans les liens. Certains sites peuvent mal fonctionner.
first-run-privacy-always-on = Quel que soit votre choix, { -brand-short-name } vous avertira toujours des sites frauduleux ou contenant des logiciels malveillants.

## The password manager

first-run-password-manager-heading = Quel gestionnaire de mots de passe utilisez-vous ?
first-run-password-manager-body = { -brand-short-name } ne conserve pas vos mots de passe. Choisissez votre gestionnaire de mots de passe, et { -brand-short-name } installera son extension.
# The last choice, after the password managers' names.
first-run-password-manager-none = Aucun de ceux-ci
# "Settings", "Passwords" and "Password manager" are labels in
# { -brand-short-name }'s Settings.
first-run-password-manager-none-detail = Aucune extension de mots de passe n’est installée. Vous pourrez en choisir une plus tard dans Paramètres › Mots de passe › Gestionnaire de mots de passe.

## The last step's settings. Each has a title, a line of explanation and
## the choices.

first-run-more-heading = Encore quelques réglages
first-run-more-body = Vous pourrez modifier ces choix plus tard dans les paramètres.
first-run-more-on = Activé
first-run-more-off = Désactivé
first-run-more-panel-side-title = Panneau Workspace
first-run-more-panel-side-text = Choisissez de quel côté de la fenêtre placer le panneau Workspace.
first-run-more-panel-side-left = Gauche
first-run-more-panel-side-right = Droite
first-run-more-toolbar-title = Barre d’adresse
# "Zero-G" is the label of first-run-more-toolbar-zero-g.
first-run-more-toolbar-text = Choisissez où placer la barre d’adresse. Zero-G fait flotter la barre d’adresse au-dessus de la page et masque le panneau Workspace.
# The address bar goes above the page.
first-run-more-toolbar-above = Haut
# The address bar goes in the Workspace panel.
first-run-more-toolbar-panel = Panneau
# The name of a layout in which the address bar floats over the page.
first-run-more-toolbar-zero-g = Zero-G
first-run-more-agents-title = Assistants IA
first-run-more-agents-text = Laissez les assistants IA de cet appareil utiliser { -brand-short-name }. Vous approuvez toujours chaque assistant d’abord.
# A checkbox under the AI assistants setting.
first-run-more-tools = Laisser les sites web proposer des outils aux assistants IA
first-run-more-tools-detail = Un site web peut proposer des outils aux agents, par exemple pour chercher dans une boutique ou comparer des produits. Vous approuvez chaque site web d’abord.
first-run-more-default-browser-title = Navigateur par défaut
first-run-more-default-browser-text = Faites de { -brand-short-name } votre navigateur web par défaut.
first-run-more-default-browser-yes = Oui
first-run-more-default-browser-no = Non
# The name of a { -brand-short-name } feature.
first-run-more-direct-sync-title = Crosslink Sync
first-run-more-direct-sync-text = Synchronisez vos Workspaces directement avec vos autres appareils : les modifications arrivent en quelques secondes sur le même réseau ou sur un réseau privé comme Tailscale.

## The welcome that ends first run, with the user's card
## Variables:
##   $title (String) - The title on the user's card, such as "Explorer".
##   $browser (String) - A browser's name, such as "Arc".
##   $browsers (String) - A list of browsers' names, such as "Arc and Chrome".

first-run-welcome-heading = Bienvenue, { $title }.
first-run-welcome-card = Bienvenue dans { -brand-short-name } ! Voici votre carte { -brand-short-name }, un petit souvenir de votre arrivée dans { -brand-short-name }. Nous espérons que votre carte { -brand-short-name } vous plaira. N’hésitez pas à nous envoyer vos commentaires, s’il vous plaît.
# For someone who imported from Arc, another browser, which had a card of
# its own.
first-run-welcome-card-arc = Bienvenue dans { -brand-short-name } ! Voici votre carte { -brand-short-name }, un petit souvenir de votre arrivée dans { -brand-short-name }. Comme vous utilisiez Arc, nous avons repris les informations de votre carte Arc. Nous espérons que votre carte { -brand-short-name } vous plaira. N’hésitez pas à nous envoyer vos commentaires, s’il vous plaît.
first-run-welcome-sync-new = Pour l’instant, vos onglets sont stockés uniquement sur cet appareil.
first-run-welcome-sync-join = Vos Workspaces sont synchronisés avec votre autre appareil via le dossier que vous avez choisi.
first-run-welcome-sync-here = Vos Workspaces sont synchronisés via le dossier que vous avez choisi.
first-run-welcome-set-up-sync = Configurer la synchronisation
first-run-welcome-importing = { -brand-short-name } récupère vos données depuis { $browser }.
first-run-welcome-imported = { -brand-short-name } a récupéré vos données depuis { $browsers }.

## The system's folder picker

# The title of the window that picks the sync folder.
first-run-pick-folder-title = Choisissez le dossier que vos appareils partagent

## The card's own dialog, which shows the card and saves its picture
## Variables:
##   $file (String) - The saved file's name, such as "Sval card.png".

# The name of the saved picture, before its extension.
first-run-card-file-name = Carte { -brand-short-name }
first-run-card-saved = Enregistrée dans votre dossier de téléchargements sous le nom { $file }.
first-run-card-save-failed = Impossible d’enregistrer l’image.
# The dialog's title.
first-run-card-dialog-title = Votre carte { -brand-short-name }
# What the dialog lists beside the card, each before a date. Arc is another
# browser. The next star is the one the card gains on its next anniversary.
first-run-card-fact-arc = Sur Arc depuis
first-run-card-fact-sval = Sur { -brand-short-name } depuis
first-run-card-fact-next = Prochaine étoile
# What the dialog counts, each before a number. My filters is
# settings-blocking-my-filters in settings.ftl.
first-run-card-stat-workspaces = Workspaces
first-run-card-stat-tabs = Onglets ouverts
first-run-card-stat-favorites = Favoris
first-run-card-stat-pins = Épingles
first-run-card-stat-devices = Appareils ayant synchronisé
first-run-card-stat-rules = Règles dans Mes filtres
first-run-card-stat-blocked = Traqueurs et publicités bloqués sur cet appareil
# The button that saves the card's picture.
first-run-card-save = Enregistrer l’image
first-run-card-done = Terminé

## What went wrong with a folder on an SMB server or in a cloud service.
## Settings shows these too, where it connects to such a folder.
## Variables:
##   $host (String) - The server's address, such as "nas.local".
##   $name (String) - The cloud service, such as "Dropbox"; in the
##     messages about making a folder or about WebDAV, the cloud service or
##     the server's address.
##   $code (String) - The error the service sent back, such as "503".

first-run-remote-smb-sign-in = { $host } n’a pas accepté le nom d’utilisateur et le mot de passe que vous avez saisis.
first-run-remote-cloud-sign-in = { $name } n’a pas accepté la connexion de { -brand-short-name }.
first-run-remote-smb-denied-folder = { $host } a accepté le nom d’utilisateur et le mot de passe, mais le compte n’a pas accès au dossier que vous avez choisi.
first-run-remote-smb-denied-share = { $host } a accepté le nom d’utilisateur et le mot de passe, mais le compte n’a pas accès au partage que vous avez saisi.
first-run-remote-cloud-denied = Votre { $name } ne laisse pas { -brand-short-name } ouvrir le dossier que vous avez choisi.
first-run-remote-smb-gone-folder = { -brand-short-name } ne trouve pas le dossier que vous avez choisi sur { $host }.
first-run-remote-smb-gone-share = { -brand-short-name } ne trouve pas le partage que vous avez saisi sur { $host }.
first-run-remote-cloud-gone-folder = { -brand-short-name } ne trouve pas le dossier que vous avez choisi dans votre { $name }.
# The account has no storage in the service yet.
first-run-remote-cloud-gone-storage = { -brand-short-name } ne trouve aucun espace de stockage dans votre { $name }. Ouvrez { $name } dans un onglet du navigateur pour configurer votre espace de stockage, puis réessayez.
first-run-remote-cloud-refused = { -brand-short-name } n’a pas pu ouvrir votre { $name }, car { $name } a renvoyé une erreur : { $code }.
first-run-remote-cloud-unreadable = { -brand-short-name } n’a pas pu ouvrir votre { $name }, car { -brand-short-name } n’a pas pu lire la réponse de { $name }.
first-run-remote-cloud-setting-up = { $name } est encore en train de configurer votre espace de stockage. Réessayez dans quelques minutes.
first-run-remote-smb-unreachable = { -brand-short-name } ne peut pas joindre { $host }. Vérifiez l’adresse du serveur et assurez-vous que cet appareil est sur le même réseau que le serveur.
first-run-remote-cloud-unreachable = { -brand-short-name } ne peut pas joindre { $name }. Vérifiez votre connexion Internet.
first-run-remote-webdav-sign-in = { $host } n’a pas accepté le nom d’utilisateur et le mot de passe que vous avez saisis.
first-run-remote-webdav-denied = { $name } ne laisse pas { -brand-short-name } ouvrir le dossier.
first-run-remote-webdav-gone = { -brand-short-name } ne trouve pas de dossier WebDAV sur { $host }. Vérifiez l’adresse du serveur.
# $folder is the folder's name or path on the server.
first-run-remote-webdav-gone-folder = { -brand-short-name } ne trouve pas le dossier « { $folder } » sur { $name }.
first-run-remote-webdav-not-webdav = { $host } ne propose pas WebDAV à l’adresse que vous avez saisie. Vérifiez l’adresse du serveur.
first-run-remote-webdav-certificate = Cet appareil ne fait pas confiance au certificat utilisé par { $host }.
first-run-remote-webdav-refused = { -brand-short-name } n’a pas pu ouvrir le dossier, car { $name } a renvoyé une erreur : { $code }.
first-run-remote-webdav-unreachable = { -brand-short-name } ne peut pas joindre { $host } en HTTPS. Vérifiez l’adresse du serveur et votre connexion réseau.
first-run-remote-nextcloud-gone = { -brand-short-name } ne trouve pas vos fichiers sur { $name }.
first-run-remote-nextcloud-not-webdav = { -brand-short-name } n’a pas pu ouvrir le dossier sur Nextcloud.
first-run-remote-nextcloud-missing = { -brand-short-name } ne trouve pas de Nextcloud sur { $host }. Vérifiez l’adresse du serveur.
first-run-remote-nextcloud-sign-in-failed = { -brand-short-name } n’a pas pu se connecter à Nextcloud.
first-run-remote-make-refused = { -brand-short-name } n’a pas pu créer le dossier, car { $name } a renvoyé une erreur : { $code }.
first-run-remote-make-not-made = { $name } n’a pas pu créer de dossier avec ce nom. Essayez un autre nom.
first-run-remote-make-denied = { $name } ne laisse pas { -brand-short-name } créer le dossier.
# $label is the name macOS shows for what { -brand-short-name } keeps in
# the Keychain. "Always Allow" is macOS's own button.
first-run-remote-keychain-note = Si macOS demande si { -brand-short-name } peut utiliser « { $label } », choisissez Toujours autoriser.
