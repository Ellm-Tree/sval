# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### The feedback form: the message, the list of what is sent with it, the
### view of each item, and what the form says when a send fails. The report
### itself goes to { -brand-short-name }'s developers in English.

## The form

feedback-title = Envoyer des commentaires
# The name of the field the message is typed in.
feedback-message-label = Message
feedback-message-placeholder = Un problème, une idée, ce que vous voulez. Si quelque chose s’est mal passé, que faisiez-vous ?
feedback-email = Adresse e-mail (facultatif)
feedback-reply-title = Ajoutez votre adresse e-mail si vous souhaitez de l’aide
feedback-reply-body = Sans votre adresse e-mail, nous ne pouvons ni vous répondre ni vous aider à résoudre le problème. Nous répondons à toutes les personnes qui ajoutent une adresse e-mail.
feedback-privacy-note = { -brand-short-name } n’envoie que ce qui est listé ici. Rien dans le rapport ne vous identifie, sauf si vous ajoutez votre adresse e-mail, et le serveur de { -brand-short-name } ne conserve pas votre adresse IP.
feedback-cancel = Annuler
feedback-send = Envoyer
feedback-sending = Envoi…
# The Send button after a send has failed.
feedback-send-again = Renvoyer
feedback-close = Fermer
feedback-thanks = Merci, vos commentaires ont été envoyés.
# Variables:
#   $reference (String) - Letters and digits that name the report.
feedback-reference = Référence : { $reference }
# A button, beside a message that something went wrong, that opens this form
# with a report of it, and what the button says once the report is sent.
feedback-send-report = Envoyer un rapport…
feedback-report-sent = Rapport envoyé

## The list of what is sent with the message
## Variables:
##   $count (Number) - How many items are ticked.
##   $size (String) - A size with its unit, such as "1.5 MB".

# The heading over the list, and the list's name.
feedback-list-title = Envoyé avec vos commentaires
feedback-list-meta =
    { $count ->
        [one] { $count } élément · { $size }
       *[other] { $count } éléments · { $size }
    }
# A mark on an item that can't be left out.
feedback-tag-always = Toujours envoyé
# A mark on a crash that was sent before.
feedback-tag-sent = Envoyé
feedback-too-large = Trop volumineux pour être envoyé
# Opens an item to show exactly what would be sent.
feedback-view = Voir

## An item opened with View

feedback-back = Retour
feedback-view-meta = { $size } · exactement tel qu’envoyé
feedback-view-meta-too-large = { $size } · trop volumineux pour être envoyé
feedback-crash-explanation = Un instantané de plantage est un fichier binaire : cette vue montre donc ce que contient l’instantané. Si l’instantané est envoyé, il est envoyé exactement tel qu’il est sur le disque.
# The names of a crash snapshot's facts, each with its value beside it.
feedback-crash-size = Taille
feedback-crash-time = Heure
# The kind of process that crashed.
feedback-crash-process = Processus
feedback-crash-id = Identifiant du plantage
# The name of the list of libraries the crashed process had loaded.
feedback-crash-libraries-label = Bibliothèques chargées par le processus
# Variables:
#   $count (Number) - How many libraries.
feedback-crash-libraries = Bibliothèques chargées par le processus · { $count }
# "extra.json" is a file's name.
feedback-crash-annotations = Les annotations du plantage, envoyées avec l’instantané dans extra.json

## When a send fails
## Variables:
##   $status (String) - The error the server answered with, such as "503".

feedback-unreachable-title = Impossible de joindre le serveur de commentaires de { -brand-short-name }
feedback-unreachable-body = { -brand-short-name } n’a pas pu se connecter à feedback.sval.app. Vérifiez votre connexion Internet et les paramètres de proxy ou de pare-feu, puis renvoyez.
feedback-offline-title = Vous êtes hors connexion
feedback-offline-body = Connectez-vous à Internet, puis renvoyez. Votre message et vos choix sont conservés.
feedback-server-title = Le serveur de commentaires de { -brand-short-name } a rencontré un problème
feedback-server-body = feedback.sval.app a répondu par l’erreur { $status }. Le problème vient de { -brand-short-name }. Réessayez dans quelques minutes.
feedback-server-body-no-status = feedback.sval.app n’a pas répondu. Le problème vient de { -brand-short-name }. Réessayez dans quelques minutes.
feedback-rejected-title = Le serveur de commentaires de { -brand-short-name } n’a pas accepté le rapport
# Under feedback-rejected-title.
feedback-rejected-body = Le serveur de commentaires a répondu par l’erreur { $status }.
feedback-rejected-body-no-status = Le serveur de commentaires n’a pas accepté le rapport.
feedback-collect-title = Impossible de préparer le rapport
feedback-collect-body = { -brand-short-name } n’a pas pu rassembler ce qui est envoyé avec vos commentaires.
feedback-try-again = Réessayer

## The items in the list: each has a title and a line saying what it holds
## Variables:
##   $count (Number) - How many extensions, or crashes.

feedback-part-about = Version de { -brand-short-name } et votre système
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
    { -brand-short-name } { $version }, build { $build }, canal { $channel } · { $rosetta ->
        [true] { $os } sur { $arch }, avec Rosetta
       *[false] { $os } sur { $arch }
    } · { $troubleshoot ->
        [true] en mode de dépannage
       *[false] hors mode de dépannage
    } · { $locale }
feedback-part-log = Journal d’erreurs de { -brand-short-name }
feedback-part-log-description = Les avertissements et erreurs récents écrits par { -brand-short-name } et par le code du navigateur. Aucune adresse, aucun chemin de fichier, aucun nom.
feedback-part-state = État de { -brand-short-name }
feedback-part-state-description = Si la synchronisation et Crosslink Sync fonctionnent, vos paramètres de protection, votre dernière mise à jour et depuis combien de temps { -brand-short-name } est ouvert. Le nombre d’appareils, de fenêtres, de Workspaces, de groupes, de Splits, d’onglets, d’épingles, de favoris et d’agents associés. Aucun nom, aucun titre, aucune adresse.
feedback-part-system = Mémoire, disque et bureau
feedback-part-system-description = La mémoire et l’espace disque libre de cet appareil, arrondis, ainsi que le nombre de processus de { -brand-short-name } et la mémoire qu’ils utilisent. Sous Linux, votre environnement de bureau, Wayland ou X11, et le paquet de { -brand-short-name }.
feedback-part-prefs = Paramètres du navigateur que vous avez modifiés
# "(changed)" is shown as it is, in English.
feedback-part-prefs-description = Le nom et la valeur de chaque paramètre qui n’a plus sa valeur par défaut, par exemple browser.startup.page = 3. Un paramètre qui contient du texte, comme votre page d’accueil, apparaît seulement sous la forme « (changed) ».
feedback-part-extensions = Extensions installées · { $count }
feedback-part-extensions-description = Le nom, l’identifiant et la version de chaque extension, si l’extension est activée et si elle fonctionne avec { -brand-short-name }. Ni les fichiers des extensions ni leurs paramètres.
# Variables:
#   $names (String) - Up to three extensions, each with its version, such
#     as "uBlock Origin 1.60, Bitwarden 2026.1".
#   $more (Number) - How many more extensions there are.
feedback-part-extensions-description-named = { $names }. Le nom, l’identifiant et la version de chaque extension, si l’extension est activée et si elle fonctionne avec { -brand-short-name }. Ni les fichiers des extensions ni leurs paramètres.
feedback-part-extensions-description-more = { $names }, et { $more } de plus. Le nom, l’identifiant et la version de chaque extension, si l’extension est activée et si elle fonctionne avec { -brand-short-name }. Ni les fichiers des extensions ni leurs paramètres.
feedback-part-graphics = Carte graphique et pilote
# Variables:
#   $gpu (String) - The graphics card's name.
#   $compositor (String) - The name of the part that draws the windows,
#     such as "WebRender".
feedback-part-graphics-description = { $gpu } avec { $compositor }, et la version du pilote. Les fonctions d’accélération matérielle désactivées ou en échec, ainsi que la taille, la fréquence de rafraîchissement, la mise à l’échelle et l’état HDR de chaque écran.
feedback-part-graphics-description-no-gpu = Votre carte graphique avec { $compositor }, et la version du pilote. Les fonctions d’accélération matérielle désactivées ou en échec, ainsi que la taille, la fréquence de rafraîchissement, la mise à l’échelle et l’état HDR de chaque écran.
feedback-part-graphics-description-no-compositor = { $gpu } avec son compositeur, et la version du pilote. Les fonctions d’accélération matérielle désactivées ou en échec, ainsi que la taille, la fréquence de rafraîchissement, la mise à l’échelle et l’état HDR de chaque écran.
feedback-part-graphics-description-unknown = Votre carte graphique avec son compositeur, et la version du pilote. Les fonctions d’accélération matérielle désactivées ou en échec, ainsi que la taille, la fréquence de rafraîchissement, la mise à l’échelle et l’état HDR de chaque écran.
feedback-part-crashes = Liste des plantages · { $count }
feedback-part-crashes-description = L’identifiant et l’heure de chaque plantage récent. Pas les instantanés eux-mêmes.

## A crash snapshot in the list
## Variables:
##   $time (String) - When the crash happened, such as "Dec 3, 2026, 2:31 PM".
##   $process (String) - The kind of process that crashed, such as "gpu".

feedback-crash-title-main = Instantané de plantage du navigateur · { $time }
feedback-crash-title-content = Instantané de plantage d’un onglet · { $time }
feedback-crash-title-other = Instantané de plantage du processus { $process } · { $time }
feedback-crash-description-main = Une copie de la mémoire du processus principal de { -brand-short-name }, et les bibliothèques chargées par ce processus.
feedback-crash-description-content = Une copie de la mémoire de l’onglet qui a planté, et les bibliothèques chargées par cet onglet.
feedback-crash-description-other = Une copie de la mémoire du processus { $process } qui a planté, et les bibliothèques chargées par ce processus.
# A warning under a crash snapshot's description.
feedback-crash-warning = Peut contenir des parties des pages que vous aviez ouvertes.
# A crash whose snapshot was sent when it happened.
feedback-crash-sent-title = Plantage · { $time }
feedback-crash-sent-description = Déjà envoyé depuis la fenêtre de plantage apparue après ce plantage.
