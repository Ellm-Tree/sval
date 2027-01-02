# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

## The Launcher: the address bar's rows (launcher spec §5).

# The headings above the address bar's sections, in their default order.
launcher-section-tabs =
    .label = Onglets ouverts
launcher-section-favorites =
    .label = Épingles et favoris
launcher-section-history =
    .label = Historique
launcher-section-suggestions =
    .label = Suggestions de recherche

# The heading above the tabs the address bar lists while nothing is typed,
# the most recently used first.
launcher-section-recent-tabs =
    .label = Onglets récents

# The heading above the sites the user visits most, which the address bar
# lists under the recent tabs while nothing is typed.
launcher-section-frequent-sites =
    .label = Sites fréquents

# The heading above the user's recent searches, which the address bar lists
# under the frequent sites while nothing is typed.
launcher-section-recent-searches =
    .label = Recherches récentes

# The headings above the answer card, the list's first row when what is
# typed is a sum, a conversion of units, or a date sum.
launcher-section-calculator =
    .label = Calculatrice
launcher-section-convert =
    .label = Conversion
launcher-section-date =
    .label = Date
# The heading above the search for what was typed, under the answer card.
launcher-section-search =
    .label = Recherche
# The heading above the calculations the user copied, listed when the field
# holds "=" alone.
launcher-section-recent-calculations =
    .label = Calculs récents

# An open tab's row as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $workspace (String) - the workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-tab-name =
    .aria-label = { $title }, dans { $workspace }
    .aria-description = { $description }

## Commands (launcher spec §4). Each `-synonyms` string lists, separated by
## commas, other words a command is found by; they are matched, never shown.
## Each `-description` string says what the command does, shown dimmed after
## its name on the command's row.

# The heading above the commands the address bar lists.
launcher-section-commands =
    .label = Commandes { -brand-short-name }

# A workspace's row: Enter goes to it.
# Variables:
#   $name (String) - the workspace's name.
launcher-command-go-to-workspace = Aller à { $name }
launcher-command-go-to-workspace-synonyms = workspace, espace de travail, changer, basculer, switch
launcher-command-go-to-workspace-description = Afficher les onglets du Workspace dans cette fenêtre
launcher-command-next-workspace = Workspace suivant
launcher-command-next-workspace-synonyms = changer de workspace, espace de travail, suivant, avancer, espace
launcher-command-next-workspace-description = Afficher dans cette fenêtre le Workspace suivant de votre liste
launcher-command-previous-workspace = Workspace précédent
launcher-command-previous-workspace-synonyms = changer de workspace, espace de travail, précédent, precedent, retour, espace
launcher-command-previous-workspace-description = Afficher dans cette fenêtre le Workspace précédent de votre liste
launcher-command-new-workspace = Nouveau Workspace
launcher-command-new-workspace-synonyms = ajouter un workspace, créer un workspace, creer, espace de travail, espace
launcher-command-new-workspace-description = Démarrer un Workspace vide pour un nouvel ensemble d’onglets
launcher-command-rename-workspace = Renommer le Workspace
launcher-command-rename-workspace-synonyms = modifier le workspace, espace de travail, nom, couleur, emoji, émoji
launcher-command-rename-workspace-description = Changer le nom, la couleur et l’émoji de ce Workspace
launcher-command-move-tab = Déplacer cet onglet vers…
launcher-command-move-tab-synonyms = envoyer l’onglet, deplacer, workspace, espace de travail
launcher-command-move-tab-description = Envoyer l’onglet actuel vers un autre Workspace
launcher-command-rename-tab = Renommer cet onglet
launcher-command-rename-tab-synonyms = nom, titre, libellé, libelle
launcher-command-rename-tab-description = Donner à l’onglet un nom de votre choix
launcher-command-remove-tab-name = Retirer le nom de cet onglet
launcher-command-remove-tab-name-synonyms = effacer le nom, réinitialiser le nom, reinitialiser, annuler le renommage, titre de la page, utiliser le titre
launcher-command-remove-tab-name-description = Afficher à nouveau le titre de la page sur l’onglet
launcher-command-pin = Épingler cet onglet
launcher-command-pin-synonyms = epingler, garder, fixer, pin
launcher-command-pin-description = Faire de l’onglet une épingle au-dessus de vos onglets dans tous les Workspaces
launcher-command-pin-here = Épingler cet onglet à ce Workspace
launcher-command-pin-here-synonyms = epingler, garder, fixer, seulement ici, ce workspace, pin
launcher-command-pin-here-description = Faire de l’onglet une épingle au-dessus de vos onglets dans ce Workspace uniquement
launcher-command-unpin = Déplacer cette épingle vers les favoris
launcher-command-unpin-synonyms = désépingler, desepingler, retirer l’épingle, epingle, favori, unpin
launcher-command-unpin-description = Retirer l’épingle et garder la page dans les favoris
launcher-command-add-favorite = Ajouter aux favoris
launcher-command-add-favorite-synonyms = marque-page, marque-pages, signet, étoile, etoile, favori, enregistrer la page, bookmark
launcher-command-add-favorite-description = Enregistrer la page dans vos favoris
launcher-command-manage-favorites = Gérer les favoris
launcher-command-manage-favorites-synonyms = marque-pages, signets, organiser, modifier les favoris, bibliothèque, bibliotheque, bookmarks
launcher-command-manage-favorites-description = Déplacer, renommer et supprimer plusieurs favoris à la fois
launcher-command-copy-address = Copier l’adresse
launcher-command-copy-address-synonyms = url, lien, copier le lien
launcher-command-copy-address-description = Placer l’adresse de la page dans le presse-papiers
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard.
launcher-command-copy-address-done = Adresse copiée
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard.
launcher-command-copy-addresses-done = Adresses copiées
launcher-command-copy-clean-address = Copier l’adresse nettoyée
launcher-command-copy-clean-address-synonyms = url, lien, copier le lien, lien propre, nettoyer, pistage, suivi, tracking, utm
launcher-command-copy-clean-address-description = Copier l’adresse de la page sans les paramètres de pistage
# Shown in a small confirmation next to the address bar once the address is
# on the clipboard with its tracking parameters taken out.
launcher-command-copy-clean-address-done = Adresse nettoyée copiée
# Shown in the same place once the addresses of several selected tabs are on
# the clipboard with their tracking parameters taken out.
launcher-command-copy-clean-addresses-done = Adresses nettoyées copiées
launcher-command-copy-markdown-link = Copier le lien Markdown
launcher-command-copy-markdown-link-synonyms = md, lien, copier le lien, titre
launcher-command-copy-markdown-link-description = Copier le titre et l’adresse de la page sous forme de lien Markdown
launcher-command-unload-tab = Mettre cet onglet en veille
launcher-command-unload-tab-synonyms = décharger, decharger, mémoire, memoire, libérer, liberer, suspendre, veille
launcher-command-unload-tab-description = Libérer la mémoire de l’onglet jusqu’à ce que vous reveniez à l’onglet
launcher-command-keep-tab-loaded = Garder cet onglet éveillé
launcher-command-keep-tab-loaded-synonyms = garder chargé, ne jamais mettre en veille, rester chargé, mémoire, memoire, arrière-plan, eveille
launcher-command-keep-tab-loaded-description = Empêcher { -brand-short-name } de mettre l’onglet en veille
launcher-command-let-tab-unload = Laisser cet onglet se mettre en veille
launcher-command-let-tab-unload-synonyms = garder éveillé, eveille, garder chargé, veille, mémoire, memoire, décharger, decharger
launcher-command-let-tab-unload-description = Laisser { -brand-short-name } mettre l’onglet en veille pour économiser de la mémoire
launcher-command-duplicate = Dupliquer l’onglet
launcher-command-duplicate-synonyms = copier l’onglet, cloner, onglet
launcher-command-duplicate-description = Ouvrir une deuxième copie de la page dans un nouvel onglet
launcher-command-archive = Archiver cet onglet
launcher-command-archive-synonyms = ranger, inactif, plus tard
launcher-command-archive-description = Déplacer l’onglet dans Historique › Onglets archivés
launcher-command-reopen-tab = Rouvrir l’onglet fermé
launcher-command-reopen-tab-synonyms = annuler la fermeture, restaurer l’onglet, onglet fermé, ferme
launcher-command-reopen-tab-description = Faire revenir le dernier onglet que vous avez fermé
launcher-command-mute = Couper le son de l’onglet
launcher-command-mute-synonyms = son, audio, silence, muet
launcher-command-mute-description = Couper le son de l’onglet
launcher-command-unmute = Réactiver le son de l’onglet
launcher-command-unmute-synonyms = son, audio, reactiver
launcher-command-unmute-description = Remettre le son de l’onglet
launcher-command-reader-view = Mode lecture
launcher-command-reader-view-synonyms = lecture, article, lire
launcher-command-reader-view-description = Afficher l’article sans le reste du site autour
launcher-command-split-with = Scinder avec…
launcher-command-split-with-synonyms = split, mosaïque, mosaique, côte à côte, cote a cote, volet, vue scindée, scindee
launcher-command-split-with-description = Afficher l’onglet à côté d’un autre onglet dans un Split
launcher-command-close-split = Fermer le Split
launcher-command-close-split-synonyms = séparer, separer, défaire le split, terminer le split
launcher-command-close-split-description = Séparer le Split en onglets simples
launcher-command-swap-panes = Échanger les volets
launcher-command-swap-panes-synonyms = echanger, inverser, retourner, split
launcher-command-swap-panes-description = Inverser les côtés des deux onglets du Split
launcher-command-toggle-panel = Afficher ou masquer le panneau Workspace
launcher-command-toggle-panel-synonyms = panneau latéral, lateral, barre latérale, panneau, panneau workspace, onglets, sidebar
launcher-command-toggle-panel-description = Afficher ou masquer la liste de vos onglets sur le côté de la fenêtre
launcher-command-enter-full-screen = Passer en plein écran
launcher-command-enter-full-screen-synonyms = plein écran, ecran, présentation, presentation, fullscreen
launcher-command-enter-full-screen-description = Remplir tout l’écran avec la fenêtre
launcher-command-exit-full-screen = Quitter le plein écran
launcher-command-exit-full-screen-synonyms = plein écran, ecran, quitter, restaurer, fullscreen
launcher-command-exit-full-screen-description = Ramener la fenêtre à sa taille d’avant le plein écran
launcher-command-create-markup = Créer un Markup
launcher-command-create-markup-synonyms = markup, annoter, annotation, surligner, note, notes, commentaire, commenter, tâche, tache, to-do, todo, retour
launcher-command-create-markup-description = Surligner du texte et épingler des tâches et des commentaires sur cette page
# Shown in a small confirmation next to Share Markup Notes once a link to the
# page, with the page's Markup Notes in it, is on the clipboard.
markup-share-link-done = Lien copié avec les notes Markup
# Shown in the same small confirmation, next to Share Markup Notes or Save
# Markup Notes as a File, when the page has more notes or replies than Sval
# shares. Nothing was copied or saved.
markup-share-too-many = Cette page a trop de notes ou de réponses pour être partagée
# Variables:
#   $notes (Number): the most notes Sval shares from one page.
#   $replies (Number): the most replies Sval shares from one page.
markup-share-too-many-limits = { -brand-short-name } peut partager jusqu’à { $notes } notes et { $replies } réponses par page.
launcher-command-exit-markup = Quitter Markup
launcher-command-exit-markup-synonyms = markup, annoter, annotation, terminé, termine, quitter
launcher-command-exit-markup-description = Arrêter d’annoter cette page
launcher-command-enter-zero-g = Activer Zero-G
launcher-command-enter-zero-g-synonyms = zero g, zerog, barre d’adresse flottante, immersif, sans distraction, concentration, focus, verre
launcher-command-enter-zero-g-description = Masquer le panneau Workspace et faire flotter la barre d’adresse au-dessus de la page
launcher-command-exit-zero-g = Quitter Zero-G
launcher-command-exit-zero-g-synonyms = zero g, zerog, barre d’adresse flottante, quitter, restaurer, barre d’outils
launcher-command-exit-zero-g-description = Remettre la barre d’outils et le panneau Workspace comme avant Zero-G
launcher-command-site-privacy = Vie privée et sécurité
launcher-command-site-privacy-synonyms = site, traqueurs, permissions, bouclier, protections, confidentialité, confidentialite, securite
launcher-command-site-privacy-description = Voir ce que { -brand-short-name } bloque sur le site et modifier les protections du site
launcher-command-site-settings = Paramètres du site
launcher-command-site-settings-synonyms = permissions, autorisations, caméra, camera, microphone, micro, localisation, notifications, média, media, lecture automatique, javascript
launcher-command-site-settings-description = Choisir ce que le site peut utiliser, comme la caméra et votre localisation
launcher-command-style-site = Colorshift pour ce site
launcher-command-style-site-synonyms = colorshift, style, couleurs, mode sombre, dark mode, police, thème, theme, apparence
launcher-command-style-site-description = Changer les couleurs et les polices du site
launcher-command-clear-site-data = Effacer les données du site
launcher-command-clear-site-data-synonyms = cookies, se déconnecter, deconnecter, oublier le site, donnees
launcher-command-clear-site-data-description = Supprimer les cookies et les données stockées du site
launcher-command-block-javascript = Bloquer JavaScript
launcher-command-block-javascript-description = Empêcher les scripts de s’exécuter sur le site
launcher-command-allow-javascript = Autoriser JavaScript
launcher-command-allow-javascript-description = Laisser à nouveau les scripts s’exécuter sur le site
launcher-command-javascript-synonyms = js, scripts, javascript
launcher-command-give-back = Rendre le Workspace
launcher-command-give-back-synonyms = agent, rendre le contrôle, controle
launcher-command-give-back-description = Rendre le Workspace à l’agent dont vous avez pris le contrôle
launcher-command-agent-settings = Paramètres d’accès des agents
launcher-command-agent-settings-synonyms = agents, mcp, association, appairage, ia
launcher-command-agent-settings-description = Activer l’accès des agents, connecter des applications d’IA et choisir ce que chaque agent associé peut faire
launcher-command-settings-general = Paramètres généraux
launcher-command-settings-general-description = Définir { -brand-short-name } comme navigateur par défaut, et modifier la page d’accueil, les langues et les performances
launcher-command-settings-appearance = Paramètres d’apparence
launcher-command-settings-appearance-description = Modifier le thème, la disposition de la fenêtre, la barre d’adresse, le zoom, les polices et le contraste
launcher-command-settings-tabs = Paramètres des onglets
launcher-command-settings-tabs-description = Choisir quand les onglets inactifs sont archivés et comment passer d’un onglet à l’autre
launcher-command-settings-links = Paramètres des liens
launcher-command-settings-links-description = Choisir où s’ouvrent les liens des autres applications et ceux des pages
launcher-command-settings-search = Paramètres de recherche et du Launcher
launcher-command-settings-search-description = Choisir votre moteur de recherche et ce que le Launcher suggère
launcher-command-settings-downloads = Paramètres des téléchargements
launcher-command-settings-downloads-description = Choisir où les fichiers sont enregistrés et ce qui ouvre chaque type de fichier
launcher-command-settings-privacy = Paramètres de vie privée et de protection
launcher-command-settings-privacy-description = Modifier le blocage des publicités et des traqueurs, la protection contre l’empreinte numérique et les connexions sécurisées
launcher-command-settings-history = Paramètres d’historique et de données
launcher-command-settings-history-description = Choisir ce que { -brand-short-name } mémorise, et effacer les cookies et les données de sites
launcher-command-settings-passwords = Paramètres des mots de passe
launcher-command-settings-passwords-description = Choisir votre gestionnaire de mots de passe et gérer les clés de sécurité
launcher-command-settings-sites = Paramètres des sites
launcher-command-settings-sites-description = Voir et modifier ce que chaque site peut utiliser
launcher-command-settings-sync = Paramètres de synchronisation et d’appareils
launcher-command-settings-sync-description = Synchroniser vos Workspaces et voir vos appareils
launcher-command-settings-keyboard = Paramètres des raccourcis clavier
launcher-command-settings-keyboard-description = Voir et modifier les raccourcis clavier de { -brand-short-name }
launcher-command-settings-synonyms = préférences, preferences, options, réglages, reglages, parametres
launcher-command-downloads = Téléchargements
launcher-command-downloads-synonyms = fichiers, téléchargé, telecharge, telechargements
launcher-command-downloads-description = Voir les fichiers que vous avez téléchargés
launcher-command-extensions = Extensions
launcher-command-extensions-synonyms = modules complémentaires, complementaires, add-ons, addons, plugins
launcher-command-extensions-description = Ajouter, supprimer et configurer vos extensions
launcher-command-new-peek = Nouvelle fenêtre Peek
launcher-command-new-peek-synonyms = Peek, jetable, temporaire
launcher-command-new-peek-description = Ouvrir un Peek vide pour une page que vous ne garderez pas dans un Workspace
launcher-command-private-window = Nouvelle fenêtre privée
launcher-command-private-window-synonyms = incognito, navigation privée, privee
launcher-command-private-window-description = Naviguer sans conserver d’historique ni de cookies une fois la fenêtre fermée
launcher-command-print = Imprimer
launcher-command-print-synonyms = imprimante, impression
launcher-command-print-description = Envoyer la page à une imprimante
launcher-command-save-pdf = Enregistrer en PDF
launcher-command-save-pdf-synonyms = pdf, exporter
launcher-command-save-pdf-description = Ouvrir l’aperçu avant impression, réglé pour enregistrer la page en PDF
launcher-command-screenshot = Effectuer une capture d’écran
launcher-command-screenshot-synonyms = capture, capture d’ecran, screenshot
launcher-command-screenshot-description = Capturer tout ou partie de la page sous forme d’image
launcher-command-translate = Traduire du texte
launcher-command-translate-synonyms = langue, traduction
launcher-command-translate-description = Ouvrir un onglet qui traduit le texte que vous saisissez ou collez
launcher-command-clear-history = Effacer l’historique
launcher-command-clear-history-synonyms = supprimer l’historique, oublier, cache, cookies
launcher-command-clear-history-description = Choisir l’historique, les cookies et le cache à supprimer
launcher-command-restart = Redémarrer { -brand-short-name }
launcher-command-restart-synonyms = redemarrer, relancer
launcher-command-restart-description = Fermer et rouvrir { -brand-short-name } avec vos onglets
launcher-command-inspect = Inspecter la page
launcher-command-inspect-synonyms = devtools, outils de développement, developpement, inspecteur
launcher-command-inspect-description = Ouvrir les outils de développement sur la page
launcher-command-view-source = Afficher le code source de la page
launcher-command-view-source-synonyms = source, html
launcher-command-view-source-description = Afficher le HTML de la page
launcher-command-color-picker = Sélecteur de couleurs
launcher-command-color-picker-synonyms = couleur, pipette, selecteur
launcher-command-color-picker-description = Prélever une couleur n’importe où sur la page
launcher-command-history = Historique
launcher-command-history-synonyms = visité, visite, pages passées, archives
launcher-command-history-description = Rechercher dans les pages que vous avez visitées

## A command that picks (launcher design, "A command that picks").

# The field's placeholder while the workspaces to move a tab to are listed.
launcher-choose-workspace =
    .placeholder = Choisissez un Workspace
# The field's placeholder while the tabs to split with are listed.
launcher-choose-tab =
    .placeholder = Choisissez un onglet
# The heading above the workspaces a tab can move to.
launcher-section-workspaces =
    .label = Workspaces
# The heading above the tabs a split can take.
launcher-section-tabs-to-split =
    .label = Onglets
# Beside the workspace the tab is in, which cannot be chosen.
launcher-choice-current = Actuel
launcher-choice-new-workspace = Nouveau Workspace…
# Variables:
#   $name (String) - what was typed, the new workspace's name.
launcher-choice-new-workspace-named = Nouveau Workspace « { $name } »…
# The chip's button that goes back to the first list.
launcher-chip-back =
    .aria-label = Retour
    .title = Retour

## What Enter does on the selected row, beside its key (launcher design,
## "Teaching").

launcher-hint-open = Ouvrir
launcher-hint-search = Rechercher
# On a pin, where a page of another site opens in a new tab.
launcher-hint-open-new-tab = Ouvrir dans un nouvel onglet
launcher-hint-search-new-tab = Rechercher dans un nouvel onglet
launcher-hint-switch-tab = Aller à l’onglet
# Variables:
#   $workspace (String) - the workspace the tab is in, or the agent whose
#   workspace it is.
launcher-hint-switch-to = Aller à { $workspace }
launcher-hint-pin = Aller à l’épingle
launcher-hint-favorite = Aller au favori
launcher-hint-run = Exécuter
launcher-hint-choose = Choisir
launcher-hint-move-here = Déplacer ici
launcher-hint-split = Scinder
launcher-hint-create = Créer
# On the answer card, which Enter copies.
launcher-hint-copy = Copier
# On a recent calculation, which Enter puts back in the field.
launcher-hint-use = Utiliser

## The line under the rows, which follows the selected row: each item is a
## key and what it does there.

launcher-foot-choose = Choisir
launcher-foot-open = Ouvrir
launcher-foot-new-tab = Nouvel onglet
launcher-foot-new-peek = Nouveau Peek
# On another Workspace's row or on a tab of another Workspace: the whole
# Workspace opens in a window of its own.
launcher-foot-workspace-window = Ouvrir le Workspace dans une nouvelle fenêtre
launcher-foot-split = Scinder
launcher-foot-split-with-tab = Scinder avec cet onglet
launcher-foot-remove = Retirer
launcher-foot-runs-anywhere = Exécute cette commande depuis n’importe où
launcher-foot-no-shortcut = Aucun raccourci clavier
launcher-foot-opens-list = Ouvre une liste
launcher-foot-back = Retour
launcher-foot-close = Fermer
# Tab moves through the answer card's other forms, such as Hex or Binary.
launcher-foot-other-forms = Autres formes
# Typing "=" alone lists the calculations the user copied.
launcher-foot-recent = Calculs récents

## The answer card: a sum, a conversion of units, or a date sum, answered
## in the Launcher's first row.

# The card's button that copies the answer.
launcher-answer-copy =
    .title = Copier
    .aria-label = Copier la réponse
# Shown in a small confirmation next to the address bar once the answer, or
# one of its other forms, is on the clipboard.
launcher-answer-copied = Copié
# Under the last answer, dimmed, while what is typed ends partway through a
# sum, such as "12 * (3 +".
launcher-answer-unfinished = Terminez le calcul pour mettre à jour la réponse

# The small labels of the answer's other forms.
launcher-answer-form-hex = Hex
launcher-answer-form-binary = Binaire
launcher-answer-form-fraction = Fraction
# The answer rounded to two decimal places.
launcher-answer-form-rounded = Arrondi
# The answer in scientific notation, as "1.5 × 10³".
launcher-answer-form-scientific = Sci
# The date as YYYY-MM-DD.
launcher-answer-form-iso = ISO
launcher-answer-form-weeks = Semaines
# The weekdays from tomorrow to the date, Monday to Friday.
launcher-answer-form-workdays = Jours ouvrés

# Under a conversion's answer: the kind of quantity converted.
launcher-answer-kind-length = Longueur
launcher-answer-kind-mass = Poids
launcher-answer-kind-speed = Vitesse
launcher-answer-kind-angle = Angle
launcher-answer-kind-force = Force
launcher-answer-kind-temperature = Température
launcher-answer-kind-timezone = Fuseau horaire
launcher-answer-kind-data = Taille de données

# After the number of days until a date, as "83 days".
# Variables:
#   $count (Number) - the number of days.
launcher-answer-days =
    { $count ->
        [one] jour
       *[other] jours
    }
# The days until a date in weeks and days, as "11 weeks, 6 days".
# Variables:
#   $weeks (Number) - the whole weeks.
#   $days (Number) - the days left over.
launcher-answer-weeks-days =
    { $weeks ->
        [one] { $weeks } semaine
       *[other] { $weeks } semaines
    }, { $days ->
        [one] { $days } jour
       *[other] { $days } jours
    }

# An agent's tab as a screen reader names and describes it.
# Variables:
#   $title (String) - the tab's title.
#   $agent (String) - the agent whose workspace the tab is in.
#   $description (String) - the tab's address, then what the row's keys do.
launcher-result-agent-tab-name =
    .aria-label = { $title }, dans le Workspace de l’agent { $agent }
    .aria-description = { $description }

## Discoverability (launcher spec §8).

# The placeholder of the address bar and of the home page's field. A key cap
# beside it names the key that opens the Launcher.
launcher-placeholder =
    .placeholder = Rechercher, aller à un onglet ou lancer une commande

## Settings › Keyboard shortcuts: the Launcher's group (launcher spec §8).

launcher-keys-group = Launcher
launcher-keys-open = Ouvrir le Launcher
launcher-keys-new-tab = Ouvrir dans un nouvel onglet
launcher-keys-new-peek = Ouvrir dans un Peek
launcher-keys-split = Ouvrir à côté de cet onglet dans un Split

## The first-run tour's one mention of the Launcher.

# Variables:
#   $key (String) - the Launcher's key, as "⌘L" or "Ctrl+L".
launcher-tour-tip = Astuce : appuyez sur <kbd>{ $key }</kbd> pour rechercher, changer d’onglet ou lancer une commande.

## Settings › Search and Launcher › Launcher sections (launcher spec §5).

launcher-settings-heading = Launcher
launcher-settings-note = Choisissez ce que le Launcher liste pendant que vous saisissez du texte, et le nombre de lignes de chaque section. Faites glisser une ligne pour changer l’ordre.
# Variables:
#   $section (String) - the section's heading, as "Open tabs".
launcher-settings-rows =
    .aria-label = Lignes de la section { $section }
# Under Search suggestions: what turning them on sends.
launcher-settings-suggestions-note = { -brand-short-name } envoie ce que vous saisissez à votre moteur de recherche par défaut.
# Under Sval Commands: what a command is.
launcher-settings-commands-note = Ce que { -brand-short-name } peut faire, par exemple Nouveau Workspace ou Copier l’adresse nettoyée.
# The switch under Search suggestions.
launcher-settings-private = Afficher aussi les suggestions de recherche dans les fenêtres privées
