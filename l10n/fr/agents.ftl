# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### AI agents: the apps that drive { -brand-short-name } through its MCP
### server. The questions an agent's request asks the user, the card and bar
### over an agent's Workspace, and the Agents category of Settings.

## A question an agent's request asks, as a line in the notices popover.
## Each has the question, sometimes a detail under it, and its answers.
## Variables:
##   $agent (String) - The agent's name, such as "Claude Code".
##   $site (String) - The site or address asked about, such as "example.com".

agents-ask-allow = Autoriser
agents-ask-deny = Refuser
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Se souvenir pour
agents-ask-site = L’agent « { $agent } » souhaite ouvrir { $site }.
agents-ask-site-computer = L’agent « { $agent } » souhaite ouvrir { $site }, un service sur cet appareil.
agents-ask-site-network = L’agent « { $agent } » souhaite ouvrir { $site }, un appareil de votre réseau local.
agents-ask-allow-all-sites = Autoriser tous les sites
agents-ask-downloads = L’agent « { $agent } » souhaite télécharger des fichiers depuis { $site }.
agents-ask-downloads-always-allow = Toujours autoriser les téléchargements
agents-ask-downloads-always-deny = Toujours refuser les téléchargements
agents-ask-downloads-always-allow-site = Toujours autoriser les téléchargements depuis { $site }
agents-ask-downloads-always-deny-site = Toujours refuser les téléchargements depuis { $site }
agents-ask-uploads = L’agent « { $agent } » souhaite envoyer des fichiers de cet appareil vers { $site }.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = Autoriser envoie uniquement ces fichiers. Toujours autoriser laisse aussi { $agent } envoyer vers { $site } des fichiers de { $folders } sans redemander, selon le choix ci-dessous. Les fichiers cachés font toujours l’objet d’une demande. { $agent } demande maintenant à envoyer :
agents-ask-uploads-always-allow = Toujours autoriser les envois
agents-ask-uploads-always-deny = Toujours refuser les envois
agents-ask-uploads-always-allow-site = Toujours autoriser les envois vers { $site }
agents-ask-uploads-always-deny-site = Toujours refuser les envois vers { $site }
# The name of the choice between the two answers below.
agents-ask-uploads-covers = Toujours autoriser s’applique à
agents-ask-uploads-folder-only = Ce dossier uniquement
agents-ask-uploads-subfolders = Ce dossier et les dossiers qu’il contient
agents-ask-devtools = L’agent « { $agent } » souhaite utiliser les outils de développement sur { $site }.
agents-ask-devtools-detail = { $agent } peut lire les messages de la console et le trafic réseau des pages du site { $site }, et exécuter des scripts sur ces pages. Les messages de la console, le trafic réseau et les scripts peuvent tous accéder aux informations de compte, aux codes de connexion ou à ce que vous saisissez. { -brand-short-name } se souvient de votre réponse. Vous pouvez modifier votre réponse dans Paramètres › Agents.
agents-ask-devtools-detail-site = { $agent } peut lire les messages de la console et le trafic réseau des pages du site { $site }, et exécuter des scripts sur ces pages. Les messages de la console, le trafic réseau et les scripts peuvent tous accéder aux informations de compte, aux codes de connexion ou à ce que vous saisissez. { -brand-short-name } se souvient de votre réponse pour { $site }. Vous pouvez modifier votre réponse dans Paramètres › Agents.
agents-ask-markup = L’agent « { $agent } » souhaite lire et ajouter des notes Markup sur { $site }.
agents-ask-remove-notes = L’agent « { $agent } » souhaite supprimer des notes Markup qu’il n’a pas ajoutées.
agents-ask-remembered = { -brand-short-name } se souvient de votre réponse. Vous pouvez modifier votre réponse dans Paramètres › Agents.
agents-ask-remembered-site = { -brand-short-name } se souvient de votre réponse pour { $site }. Vous pouvez modifier votre réponse dans Paramètres › Agents.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } a bloqué un fichier remplacé
       *[other] { -brand-short-name } a bloqué des fichiers remplacés
    }
agents-files-replaced =
    { $count ->
        [one] L’agent « { $agent } » a demandé à envoyer { $files } vers { $site }. Un autre fichier a remplacé { $files } après la vérification de l’envoi par { -brand-short-name }. { -brand-short-name } a donc bloqué le fichier de remplacement.
       *[other] L’agent « { $agent } » a demandé à envoyer { $files } vers { $site }. D’autres fichiers ont remplacé { $files } après la vérification de l’envoi par { -brand-short-name }. { -brand-short-name } a donc bloqué les fichiers de remplacement.
    }
agents-files-replaced-settings = Paramètres des agents
agents-files-replaced-dismiss = Fermer

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = L’agent « { $agent } » souhaite ouvrir une application depuis { $site }.
agents-ask-app-detail-named = { $site } demande à ouvrir un lien { $scheme } avec { $app }. Autoriser ouvre uniquement ce lien :
agents-ask-app-detail = { $site } demande à ouvrir un lien { $scheme } dans une autre application. Autoriser ouvre uniquement ce lien :
agents-ask-app-always-allow = Toujours autoriser les liens { $scheme }
agents-ask-app-always-deny = Toujours refuser les liens { $scheme }
agents-ask-app-always-allow-site = Toujours autoriser les liens { $scheme } depuis { $site }
agents-ask-app-always-deny-site = Toujours refuser les liens { $scheme } depuis { $site }

## Questions about the tools a site offers to agents.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site that offers the tools.
##   $count (Number) - How many tools the site offers.
##   $tools (String) - The tools' names, as the site wrote them, as a list.
##   $more (Number) - How many more tools the site offers than $tools names.
##   $tool (String) - One tool's name, as the site wrote it.
##   $description (String) - What the site says the tool does.
##   $sent (String) - What the tool would send, as JSON.

agents-ask-tools =
    { $count ->
        [one] { $site } propose { $count } outil à l’agent « { $agent } » : { $tools }. Laisser { $agent } voir et utiliser l’outil ?
       *[other] { $site } propose { $count } outils à l’agent « { $agent } » : { $tools }. Laisser { $agent } voir et utiliser les outils ?
    }
agents-ask-tools-more = { $site } propose { $count } outils à l’agent « { $agent } » : { $tools } et { $more } de plus. Laisser { $agent } voir et utiliser les outils ?
agents-ask-tools-detail = { $site } a écrit ces outils et leurs descriptions. { -brand-short-name } demande toujours avant qu’un outil n’envoie quoi que ce soit pour lequel vos paramètres pour { $site } prévoient une demande.
agents-ask-tool-call = L’agent « { $agent } » souhaite utiliser l’outil « { $tool } » du site { $site }.
agents-ask-tool-call-detail = C’est le code du site { $site } qui exécute cet outil, et l’outil peut faire tout ce que votre compte sur { $site } peut faire. { $site } décrit l’outil ainsi : { $description }
agents-ask-tool-call-detail-undescribed = C’est le code du site { $site } qui exécute cet outil, et l’outil peut faire tout ce que votre compte sur { $site } peut faire. { $site } décrit l’outil ainsi : (aucune description)
agents-ask-tool-call-sends = L’outil enverrait : { $sent }
agents-ask-tool-always-allow = Toujours autoriser « { $tool } »
agents-ask-tool-always-allow-site = Toujours autoriser « { $tool } » sur { $site }
agents-ask-tools-always-deny = Toujours refuser les outils de ce site
agents-ask-tools-always-deny-site = Toujours refuser les outils du site { $site }

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = L’agent « { $agent } » est sur le point d’envoyer :
agents-ask-writes-detail = Un clic ou une saisie dans la page a envoyé ces requêtes. Les autoriser ?
agents-ask-writes-detail-late = Une page dans laquelle l’agent a cliqué ou saisi du texte a envoyé ces requêtes après que l’agent a terminé. Les autoriser ?
# The last line of the list of requests.
agents-ask-writes-more = et { $count } de plus
agents-ask-writes-always-allow = Toujours autoriser les modifications
agents-ask-writes-always-deny = Toujours refuser les modifications
agents-ask-writes-always-allow-sites = Toujours autoriser les modifications sur { $sites }
agents-ask-writes-always-deny-sites = Toujours refuser les modifications sur { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = Associer l’agent « { $agent } » à { -brand-short-name } ?
agents-pair-detail = L’agent reçoit une fenêtre et un Workspace séparés, et peut naviguer dans le Workspace sous vos yeux.
agents-pair-again = « { $agent } » a déjà été associé. Les Workspaces et les permissions des sessions précédentes sont conservés.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Isolé
agents-pair-asked-isolated = { $agent } a demandé un Workspace isolé. L’agent commence déconnecté de tous les sites.
agents-pair-asked-shared = { $agent } a demandé un Workspace partagé. L’agent peut utiliser vos connexions sur tous les sites.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Laisser plutôt l’agent utiliser mes connexions
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Isoler plutôt le Workspace, pour que l’agent commence déconnecté
agents-pair-deny = Refuser
agents-pair-allow = Associer

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Tâche : { $task }
agents-pair-fact-client = Client : { $client }
agents-pair-fact-dir = Lancé dans : { $dir }
agents-pair-fact-started = Démarré : { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = { $agent } contrôle ce Workspace
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = { $agent } contrôle ce Workspace.
agents-overlay-stopped = Vous avez arrêté { $agent }
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = Vous avez arrêté { $agent }. L’agent ne peut pas agir tant que vous n’avez pas appuyé sur Relancer.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } vous attend : { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Cette page veut que vous confirmiez que vous êtes humain. Utilisez Prendre le contrôle pour le faire.
agents-overlay-take = Prendre le contrôle
agents-overlay-take-tooltip = Mettre l’agent en pause et utiliser vous-même ce Workspace. Rendez le Workspace à l’agent quand vous avez terminé.
agents-overlay-stop = Arrêter l’agent
agents-overlay-stop-label = Arrêter { $agent }
agents-overlay-stop-tooltip = Arrêter l’agent et mettre fin à ce qu’il fait. L’agent ne peut plus agir tant que vous n’avez pas appuyé sur Relancer.
agents-overlay-resume = Relancer
agents-overlay-resume-label = Relancer { $agent }
agents-overlay-resume-tooltip = Laisser à nouveau l’agent agir dans ce Workspace.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Rester poli : au plus { $rate } action par seconde sur chaque site
       *[other] Rester poli : au plus { $rate } actions par seconde sur chaque site
    }
agents-bar-you-control = Vous contrôlez ce Workspace.
agents-bar-give-back = Rendre le Workspace à { $agent }
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Vous contrôlez ce Workspace. Le bouton Rendre le Workspace à { $agent } se trouve au-dessus de la page.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Clique
agents-did-click = A cliqué
agents-doing-type = Saisit du texte
agents-did-type = A saisi du texte
agents-doing-fill-form = Remplit un formulaire
agents-did-fill-form = A rempli un formulaire
agents-doing-select-option = Choisit une option
agents-did-select-option = A choisi une option
agents-doing-press-keys = Appuie sur des touches
agents-did-press-keys = A appuyé sur des touches
agents-doing-scroll = Fait défiler
agents-did-scroll = A fait défiler
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Répond à la page
agents-did-answer-dialog = A répondu à une boîte de dialogue
agents-doing-upload = Envoie un fichier
agents-did-upload = A envoyé un fichier
agents-doing-read-notes = Lit les notes Markup
agents-did-read-notes = A lu les notes Markup
agents-doing-add-note = Ajoute une note Markup
agents-did-add-note = A ajouté une note Markup
agents-doing-reply-note = Répond à une note Markup
agents-did-reply-note = A répondu à une note Markup
agents-doing-remove-note = Supprime une note Markup
agents-did-remove-note = A supprimé une note Markup
agents-doing-list-requests = Lit les requêtes réseau
agents-did-list-requests = A lu les requêtes réseau
agents-doing-read-request = Lit une requête réseau
agents-did-read-request = A lu une requête réseau
agents-doing-read-page = Lit la page
agents-did-read-page = A lu la page
# The agent takes a screenshot.
agents-doing-screenshot = Regarde la page
agents-did-screenshot = A regardé la page
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Lit une page
agents-did-read-new-page = A lu une page
agents-doing-wait = Attend la page
agents-did-wait = A attendu la page
agents-doing-read-console = Lit la console
agents-did-read-console = A lu la console
agents-doing-run-script = Exécute un script
agents-did-run-script = A exécuté un script
agents-doing-read-styles = Lit les styles
agents-did-read-styles = A lu les styles
agents-doing-open-tab = Ouvre un onglet
agents-did-open-tab = A ouvert un onglet
agents-doing-navigate = Va sur une page
agents-did-navigate = Est allé sur une page
# One of the lines above with the site the agent acts on after it.
#   $doing (String) - The line.
#   $site (String) - The site's address, such as "example.com".
agents-doing-on-site = { $doing } · { $site }

## Two sentences, one after the other.
## Variables:
##   $first (String) - A whole sentence from this file.
##   $second (String) - The sentence after it.

agents-two-sentences = { $first } { $second }

## Settings › Agents: agent access

agents-access-heading = Accès des agents
agents-access-switch = Laisser les agents IA utiliser { -brand-short-name }
agents-status-off = Aucun agent IA ne peut se connecter à { -brand-short-name }.
agents-status-on = Activé.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Activé. { $count } agent associé.
       *[other] Activé. { $count } agents associés.
    }
agents-status-on-none = Activé. Aucun agent associé pour l’instant.
agents-problem = L’accès des agents n’a pas pu démarrer.
agents-problem-file = L’accès des agents n’a pas pu démarrer : { -brand-short-name } ne peut pas lire sa liste d’agents associés.
agents-problem-directory = L’accès des agents n’a pas pu démarrer : { -brand-short-name } ne peut pas rendre privé son dossier d’agents.
agents-page-tools-switch = Laisser les sites proposer des outils aux agents
agents-page-tools-description = Un site peut proposer aux agents IA des actions comme une recherche ou un ajout au panier.
agents-page-tools-description-off = Un site peut proposer aux agents IA des actions comme une recherche ou un ajout au panier. Activez l’accès des agents pour modifier ce paramètre.
agents-tailnet-switch = Laisser les agents IA de votre tailnet utiliser { -brand-short-name }
agents-tailnet-switch-off = Activez l’accès des agents pour modifier ce paramètre.
agents-tailnet-switch-off-kept = { -brand-short-name } conserve votre connexion Tailscale et vos paramètres. Activez l’accès des agents pour modifier ce paramètre.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Limites pour tous les agents
agents-polite-rate-label = Limite de vitesse pour les agents polis
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Tant que Rester poli est coché sur la carte d’un agent, l’agent effectue au plus ce nombre d’actions par seconde sur un même site.
agents-polite-rate-error = Saisissez un nombre entier de 1 à 100.
agents-wait-label = Durée pendant laquelle les agents attendent votre réponse
agents-wait-description = Quand un agent demande à faire quelque chose, { -brand-short-name } affiche une demande et l’agent attend votre réponse pendant cette durée.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } minute
       *[other] { $count } minutes
    }
agents-wait-hours =
    { $count ->
        [one] { $count } heure
       *[other] { $count } heures
    }
agents-retention-label = Supprimer les Workspaces d’agents inutilisés
agents-retention-description = Quand aucune session n’a utilisé le Workspace d’un agent pendant cette durée, { -brand-short-name } supprime le Workspace et les onglets du Workspace.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] Après { $count } jour
       *[other] Après { $count } jours
    }
agents-retention-never = Jamais
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = Laisser WebDriver utiliser les cookies de vos Workspaces
agents-webdriver-cookies-description = { -brand-short-name } donne aux onglets ouverts par WebDriver un Workspace séparé, avec des cookies séparés. Quand ce paramètre est activé, les scripts WebDriver obtiennent vos connexions.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Non connectée.
agents-client-connected = Connectée.
agents-client-changed = Cette application a une entrée { -brand-short-name } que vous avez modifiée. Connecter remplace l’entrée.
agents-client-moved = Cette application pointe vers un { -brand-short-name } qui a été déplacé. Connecter met à jour l’entrée de l’application.
agents-client-broken = Cette application pointe vers un { -brand-short-name } qui n’est pas sur cet appareil. Réparer fait pointer l’application vers ce { -brand-short-name }.
agents-client-missing = Introuvable sur cet appareil.
agents-client-unreadable = { -brand-short-name } ne peut pas lire les paramètres de cette application, et les laisse donc tels quels.
agents-client-connect = Connecter
agents-client-connect-label = Connecter { $app }
agents-client-disconnect = Déconnecter
agents-client-disconnect-label = Déconnecter { $app }
agents-client-fix = Réparer
agents-client-fix-label = Réparer { $app }
agents-client-not-changed = { -brand-short-name } n’a pas pu modifier les paramètres de l’application { $app }. Utilisez le chemin ou le JSON ci-dessous pour ajouter { -brand-short-name } à la main.
agents-client-claude-code-connected = Claude Code est connecté. Démarrez une nouvelle session Claude Code pour utiliser { -brand-short-name }.
agents-client-claude-code-disconnected = Claude Code est déconnecté. Démarrez une nouvelle session Claude Code pour que Claude Code n’utilise plus { -brand-short-name }.
agents-client-claude-desktop-connected = Claude Desktop est connecté. Quittez et rouvrez Claude Desktop pour utiliser { -brand-short-name }.
agents-client-claude-desktop-disconnected = Claude Desktop est déconnecté. Quittez et rouvrez Claude Desktop pour que Claude Desktop n’utilise plus { -brand-short-name }.
agents-client-chatgpt-connected = L’application de bureau ChatGPT et Codex sont connectés. Redémarrez l’application ChatGPT ou Codex pour utiliser { -brand-short-name }.
agents-client-chatgpt-disconnected = L’application de bureau ChatGPT et Codex sont déconnectés. Redémarrez l’application ChatGPT et Codex pour que ni l’une ni l’autre n’utilise plus { -brand-short-name }.
agents-client-cursor-connected = Cursor est connecté. Redémarrez Cursor pour utiliser { -brand-short-name }.
agents-client-cursor-disconnected = Cursor est déconnecté. Redémarrez Cursor pour que Cursor n’utilise plus { -brand-short-name }.
agents-client-mistral-connected = Mistral Vibe est connecté. Démarrez une nouvelle session Vibe pour utiliser { -brand-short-name }.
agents-client-mistral-disconnected = Mistral Vibe est déconnecté. Démarrez une nouvelle session Vibe pour que Mistral Vibe n’utilise plus { -brand-short-name }.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME place chaque nouvelle fenêtre au premier plan : quand une application d’IA démarre { -brand-short-name }, { -brand-short-name } s’ouvre donc par-dessus la fenêtre où vous êtes. Pour garder { -brand-short-name } derrière la fenêtre où vous êtes, exécutez { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Copié
agents-copy-failed = Copie impossible. Le texte est sélectionné.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Aucun agent associé pour l’instant
agents-list-empty-body = Les agents que vous associez s’affichent dans cette liste.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspaces.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Cet agent n’a aucune règle de site.
        [one] Cet agent a { $count } règle de site.
       *[other] Cet agent a { $count } règles de site.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Sur les autres sites, Ouvrir des pages est réglé sur { $open ->
        [allow] Autoriser
        [deny] Refuser
       *[ask] Demander
    } et Apporter des modifications sur { $changes ->
        [allow] Autoriser
        [deny] Refuser
       *[ask] Demander
    }.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Sur les autres sites, Ouvrir des pages est réglé sur { $open ->
        [allow] Autoriser
        [deny] Refuser
       *[ask] Demander
    }, Apporter des modifications sur { $changes ->
        [allow] Autoriser
        [deny] Refuser
       *[ask] Demander
    } et Outils des sites sur { $tools ->
        [off] Désactivé
        [on] Activé
       *[ask] Demander
    }.
# A link to the agent's page.
agents-row-permissions = Permissions
agents-row-permissions-label = Permissions de { $agent }
agents-row-unpair = Dissocier
agents-row-unpair-label = Dissocier { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Agents
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Paramètres
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = Permissions
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Dissocier
agents-page-unpair-note = La dissociation déconnecte l’agent et supprime ses permissions.
agents-page-unpair = Dissocier { $agent }
agents-unpair-title = Dissocier { $agent } ?
agents-unpair-body = { $agent } est déconnecté immédiatement, et { -brand-short-name } supprime les permissions de l’agent. Pour utiliser à nouveau { -brand-short-name }, l’agent doit être associé à nouveau.
agents-unpair-ok = Dissocier
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Supprimer aussi le Workspace de cet agent et les onglets du Workspace
       *[other] Supprimer aussi les { $count } Workspaces de cet agent et les onglets des Workspaces
    }
agents-unpaired = { $agent } a été dissocié. La connexion de l’agent est fermée.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Workspace sans nom

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Demander
agents-setting-allow = Autoriser
agents-setting-deny = Refuser
agents-every-site = Tous les sites
agents-every-site-note = Un site qui a sa propre règle ci-dessous suit cette règle pour chaque paramètre que la règle modifie.
agents-open-name = Ouvrir des pages
agents-open-every-label = Ouvrir des pages sur tous les sites
agents-open-every-ask = { -brand-short-name } vous demande la première fois que l’agent ouvre un site, et votre réponse devient la règle propre à ce site.
agents-open-every-allow = L’agent ouvre et lit les pages d’un site sans demander, sauf pour un service sur cet appareil ou un autre appareil de votre réseau local.
agents-open-every-deny = L’agent ne peut pas ouvrir un site qui n’a pas sa propre règle.
agents-changes-name = Apporter des modifications
agents-changes-every-label = Apporter des modifications sur tous les sites
agents-changes-every-ask = { -brand-short-name } vous demande avant que l’agent n’envoie un formulaire ou n’apporte une autre modification sur un site.
agents-changes-every-allow = L’agent envoie des formulaires et apporte d’autres modifications sur un site sans demander.
agents-changes-every-deny = L’agent ne peut ni envoyer de formulaires ni apporter d’autres modifications sur un site.
agents-tools-heading = Outils des sites
agents-tools-label = Outils des sites pour cet agent
agents-tools-off = Désactivé
agents-tools-ask = Demander
agents-tools-on = Activé
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Désactivé : cet agent ne voit jamais les outils d’aucun site. { -brand-short-name } conserve les paramètres par site et les outils mémorisés de cet agent.
agents-tools-ask-note = Demander : { -brand-short-name } vous demande avant chaque appel d’outil de cet agent. La règle propre à un site, ci-dessous, peut autoriser ou bloquer les outils de ce site.
agents-tools-on-note = Activé : les appels d’outils suivent le niveau d’accès du site. Les outils mémorisés s’exécutent sans demander. La règle propre à un site, ci-dessous, peut autoriser ou bloquer les outils de ce site.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Activez « Laisser les sites proposer des outils aux agents » pour que cet agent puisse utiliser les outils que les sites proposent.
agents-tools-hint-go = Aller dans Paramètres › Agents
agents-notes-heading = Notes Markup
agents-notes-remove-label = Supprimer des notes que l’agent n’a pas ajoutées
agents-notes-remove-what = Indique si l’agent peut supprimer des notes ajoutées par vous, par d’autres personnes ou par d’autres agents.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Sites ayant leurs propres règles
agents-rules-add = Ajouter un site
agents-rules-empty-title = Aucune règle de site pour l’instant
agents-rules-empty-body = Vos réponses aux demandes de { -brand-short-name } apparaissent ici sous forme de règles.
agents-rules-search = Rechercher une règle de site
# The name of the choice of which rules the list shows.
agents-rules-filter = Afficher
agents-rules-filter-all = Toutes les règles
agents-rules-filter-open-allowed = Ouvrir des pages : autorisé
agents-rules-filter-open-denied = Ouvrir des pages : refusé
agents-rules-filter-changes-allowed = Apporter des modifications : autorisé
agents-rules-filter-changes-denied = Apporter des modifications : refusé
agents-rules-filter-files = Avec une règle de fichiers, d’outils de développement ou d’applications
agents-rules-filter-tools = Outils des sites : autorisés
#   $query (String) - What the user typed in the search.
agents-rules-no-match = Aucune règle ne correspond à « { $query } ».
agents-rules-none-of-kind = Aucune règle de ce type.
agents-rules-clear = Effacer
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = Afficher { $count } de plus
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Ajoutée à l’instant
# Opens a rule's settings.
agents-rule-change = Modifier la règle
agents-rule-label = Règle pour { $site }
agents-rule-remove = Supprimer la règle
agents-rule-remove-label = Supprimer la règle pour { $site }
agents-rule-removed = La règle pour { $site } a été supprimée. Les valeurs par défaut s’y appliquent désormais.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = La règle pour { $site } a été supprimée. La règle pour { $parent } s’y applique désormais.
agents-not-saved = { -brand-short-name } n’a pas pu enregistrer cette modification.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = L’agent peut { $can }.
agents-rule-summary-cannot = L’agent ne peut pas { $cannot }.
agents-rule-summary-both = L’agent peut { $can }, mais ne peut pas { $cannot }.
agents-rule-can-open = ouvrir les pages du site
agents-rule-cannot-open = ouvrir les pages du site
agents-rule-can-changes = apporter des modifications
agents-rule-cannot-changes = apporter des modifications
agents-rule-can-download = télécharger des fichiers
agents-rule-cannot-download = télécharger des fichiers
agents-rule-can-upload =
    { $count ->
        [one] envoyer des fichiers depuis { $count } dossier
       *[other] envoyer des fichiers depuis { $count } dossiers
    }
agents-rule-cannot-upload = envoyer des fichiers
agents-rule-can-devtools = utiliser les outils de développement
agents-rule-cannot-devtools = utiliser les outils de développement
agents-rule-can-markup = utiliser les notes Markup
agents-rule-cannot-markup = utiliser les notes Markup
agents-rule-can-apps =
    { $count ->
        [one] ouvrir { $count } autre application
       *[other] ouvrir { $count } autres applications
    }
agents-rule-cannot-apps =
    { $count ->
        [one] ouvrir { $count } autre application
       *[other] ouvrir { $count } autres applications
    }
agents-rule-cannot-any-app = ouvrir d’autres applications
agents-rule-can-tools = utiliser les outils du site
agents-rule-cannot-tools = utiliser les outils du site
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered =
    { $count ->
        [one] { -brand-short-name } a mémorisé { $count } outil du site.
       *[other] { -brand-short-name } a mémorisé { $count } outils du site.
    }

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Comme pour tous les sites ({ $answer ->
        [allow] Autoriser
        [deny] Refuser
       *[ask] Demander
    })
agents-rule-open-what = Indique si l’agent peut ouvrir et lire les pages du site.
agents-rule-open-label = Ouvrir des pages sur { $site }
agents-rule-changes-what = Indique si l’agent peut envoyer des formulaires et apporter d’autres modifications sur le site.
agents-rule-changes-label = Apporter des modifications sur { $site }
agents-rule-downloads-name = Téléchargements
agents-rule-downloads-what = Indique si l’agent peut enregistrer des fichiers du site sur cet appareil.
agents-rule-downloads-label = Téléchargements sur { $site }
agents-rule-uploads-name = Envois
agents-rule-uploads-what = Indique si l’agent peut envoyer des fichiers de cet appareil vers le site.
agents-rule-uploads-label = Envois sur { $site }
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] Autoriser depuis { $count } dossier
       *[other] Autoriser depuis { $count } dossiers
    }
agents-rule-devtools-name = Outils de développement
agents-rule-devtools-what = Indique si l’agent peut lire les messages de la console et le trafic réseau des pages du site, et exécuter des scripts sur ces pages.
agents-rule-devtools-label = Outils de développement sur { $site }
agents-rule-markup-name = Notes Markup
agents-rule-markup-what = Indique si l’agent peut lire les notes des pages du site, ajouter des notes et des réponses, cocher des tâches et supprimer ses propres notes.
agents-rule-markup-label = Notes Markup sur { $site }
agents-rule-apps-name = Applications
agents-rule-apps-what = Indique si l’agent peut ouvrir des liens du site dans une autre application, comme Zoom.
agents-rule-apps-label = Applications sur { $site }
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } application
       *[other] { $count } applications
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = Liens { $scheme } depuis { $site }
agents-rule-tools-name = Outils du site
agents-rule-tools-what = Indique si l’agent peut utiliser les outils que le site propose aux agents.
agents-rule-tools-label = Outils du site sur { $site }
agents-rule-tools-allowed = Autorisés
agents-rule-tools-blocked = Bloqués
agents-rule-tools-cannot-open = L’agent ne peut pas ouvrir { $site } : { $site } ne peut donc pas proposer d’outils à l’agent.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] Outils bloqués sur { $site }. { $count } outil mémorisé a été oublié.
       *[other] Outils bloqués sur { $site }. { $count } outils mémorisés ont été oubliés.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $count } outil mémorisé a été oublié sur { $site }.
       *[other] { $count } outils mémorisés ont été oubliés sur { $site }.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Outils mémorisés
agents-remembered-label = Outils mémorisés sur { $site }
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Aucun pour l’instant. { -brand-short-name } mémorise un outil quand vous choisissez Toujours autoriser dans la demande de cet outil. La demande apparaît tant que le paramètre Outils des sites de cet agent est réglé sur Activé.
agents-remembered-only-on = { -brand-short-name } n’utilise les outils mémorisés que tant que le paramètre Outils des sites de cet agent est réglé sur Activé.
agents-remembered-remove-label = Retirer { $tool } de { $site }
agents-remembered-forgot = L’outil { $tool } a été oublié sur { $site }. { -brand-short-name } demandera la prochaine fois.
agents-upload-folders-title = Dossiers d’envoi
agents-upload-folders-label = Dossiers d’envoi sur { $site }
agents-upload-folder-remove-label = Retirer { $path } de { $site }
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = et les dossiers qu’il contient
agents-upload-folder-only = ce dossier uniquement
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Ce dossier uniquement
agents-upload-folder-narrow-label = Autoriser uniquement les fichiers directement dans { $path }

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Site ou adresse
agents-add-name = Ajouter une règle de site
agents-add-error = Saisissez un site comme ebay.co.uk, ou collez une adresse.
agents-add-open-label = Ouvrir des pages sur le nouveau site
agents-add-open-allow = Ouvrir des pages : Autoriser
agents-add-open-deny = Ouvrir des pages : Refuser
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = S’applique à
agents-add-scope-site = Tout le site
agents-add-empty = Saisissez un site, ou collez une adresse depuis l’onglet de l’agent.
agents-add-exists = { $name } a déjà une règle.
agents-add-show-rule = Afficher la règle
agents-add-covers-host = La règle s’applique à { $name } et à toutes les adresses en dessous.
agents-add-covers-suffix = La règle s’applique uniquement à { $site }. Chaque site sous { $site }, comme example.{ $site }, a ses propres règles.
agents-add-covers-site = La règle s’applique à { $site } et à toutes les adresses en dessous.
agents-add-covers-site-example = La règle s’applique à { $site } et à toutes les adresses en dessous, comme www.{ $site }.
agents-add-covers-site-unless = La règle s’applique à { $site } et à toutes les adresses en dessous, sauf si une adresse a sa propre règle.
agents-add-covers-site-example-unless = La règle s’applique à { $site } et à toutes les adresses en dessous, comme www.{ $site }, sauf si une adresse a sa propre règle.
# Stands before one of the four sentences above.
agents-add-part-of = { $host } fait partie de { $site }.
agents-added = { $name } a été ajouté.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Activé. Connecté à { $tailnet }.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Activé. Connecté à { $tailnet } en tant que { $login }.
agents-tailnet-connecting = Connexion à votre tailnet…
agents-tailnet-failed = L’assistant Tailscale de { -brand-short-name } n’a pas pu se connecter à votre tailnet.
agents-tailnet-sign-in = Se connecter à Tailscale
agents-tailnet-sign-in-key = Se connecter avec un fichier de clé d’authentification…
agents-tailnet-sign-in-failed = { -brand-short-name } n’a pas pu obtenir de lien de connexion auprès de Tailscale. Réessayez.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Choisir un fichier de clé d’authentification Tailscale
agents-tailnet-key-failed = { -brand-short-name } n’a pas pu se connecter avec la clé d’authentification. Réessayez.
agents-tailnet-turn-on-failed = L’accès des agents via Tailscale n’a pas pu être activé. Vérifiez que cet appareil laisse l’assistant Tailscale de { -brand-short-name } démarrer à l’ouverture de votre session, puis réessayez.
agents-tailnet-turn-off-failed = { -brand-short-name } n’a pas pu désactiver complètement l’accès des agents via Tailscale. Réessayez.
agents-tailnet-off-title = Désactiver l’accès des agents via Tailscale ?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } quitte votre tailnet et efface la connexion ainsi que tous les paramètres de Détails Tailscale : qui peut se connecter, ce que les agents peuvent faire sur les sites, les sites de la partie Avancé, et les applications qui se sont connectées.
agents-tailnet-off-ok = Désactiver et effacer
agents-tailnet-helper-note = L’assistant Tailscale de { -brand-short-name } garde l’accès des agents via Tailscale actif après la fermeture de { -brand-short-name }, et redémarre quand vous ouvrez une session sur cet appareil.
agents-tailnet-save-failed = { -brand-short-name } n’a pas pu enregistrer la modification. Réessayez.
agents-tailnet-list-not-sent = { -brand-short-name } a enregistré la modification, mais l’assistant Tailscale de { -brand-short-name } n’a pas reçu la nouvelle liste des personnes et appareils qui peuvent se connecter. Réessayez.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Les agents de votre tailnet peuvent joindre { -brand-short-name } à cette adresse :
agents-tailnet-address-label = Adresse tailnet de { -brand-short-name }
agents-tailnet-address-copy-label = Copier l’adresse tailnet de { -brand-short-name }
agents-tailnet-copy = Copier
agents-tailnet-apps-setup = Instructions de configuration pour les applications d’IA
agents-tailnet-app-claude-code-note = Exécutez cette commande dans un terminal.
agents-tailnet-app-cursor-note = Ajoutez ceci au fichier mcp.json de Cursor.
agents-tailnet-app-codex-note = Ajoutez ceci au fichier config.toml de Codex.
# Stands where an app's name would.
agents-tailnet-app-other = Autres applications
agents-tailnet-app-other-note = Dans une application qui n’exécute que des serveurs MCP locaux, ajoutez un serveur qui exécute cette commande.
agents-tailnet-config-label = Configuration pour { $app }
agents-tailnet-config-copy-label = Copier la configuration pour { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Qui peut se connecter
agents-tailnet-who-people = Les appareils de ces personnes
agents-tailnet-who-devices = Ainsi que ces appareils
agents-tailnet-who-select-all = Tout sélectionner
agents-tailnet-who-select-none = Aucun
agents-tailnet-who-you = Vous
agents-tailnet-who-you-login = Vous ({ $login })
agents-tailnet-who-tag = Appareils portant le tag { $tag }
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = Appareils portant le tag { $tag } ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Aucun
agents-tailnet-picked-none-added = Aucun ajouté
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } personne
       *[other] { $count } personnes
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } tag
       *[other] { $count } tags
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } appareil
       *[other] { $count } appareils
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } et { $second }
agents-tailnet-picked-three = { $first }, { $second } et { $third }
agents-tailnet-tag-warning = Tout appareil portant ce tag peut se connecter, y compris les appareils ajoutés plus tard.
agents-tailnet-user-warning = Les appareils de cette personne obtiennent le même accès que vos appareils.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Ce que les agents peuvent faire sur les sites
agents-tailnet-access-full = Lire et agir
agents-tailnet-access-full-description = Les agents peuvent ouvrir tout site que vous n’avez pas bloqué, et cliquer, saisir du texte et envoyer des formulaires.
agents-tailnet-access-read-only = Lire seulement
agents-tailnet-access-read-only-description = Les agents peuvent ouvrir tout site que vous n’avez pas bloqué et lire les pages du site, mais jamais cliquer, saisir du texte ni envoyer de formulaires.
agents-tailnet-downloads-switch = Les agents peuvent télécharger des fichiers
agents-tailnet-uploads-switch = Les agents peuvent envoyer des fichiers depuis un dossier sélectionné
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Choisir le dossier depuis lequel les agents peuvent envoyer des fichiers
agents-tailnet-uploads-folder = Les agents peuvent envoyer des fichiers depuis { $folder }.
agents-tailnet-devtools-switch = Les agents peuvent utiliser les outils de développement
agents-tailnet-isolated-switch = Les agents travaillent dans un Workspace isolé
agents-tailnet-isolated-note = Un Workspace isolé a ses propres connexions et cookies : les agents ne peuvent donc pas utiliser les vôtres.
agents-tailnet-combination-warning = Les agents agissent sur les sites avec vos connexions : toute page lue par un agent pourrait donc le pousser à agir dans vos comptes alors que personne ne surveille.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Sites que les agents peuvent utiliser
agents-tailnet-sites-use-empty = Les agents suivent les paramètres ci-dessus sur tous les sites. Ajoutez un site pour lui donner ses propres paramètres.
agents-tailnet-sites-local-note = Pour laisser les agents joindre un appareil de votre réseau local, ajoutez l’adresse de l’appareil, par exemple 192.168.1.7.
agents-tailnet-sites-blocked-heading = Sites que les agents ne peuvent pas ouvrir
agents-tailnet-sites-blocked-empty = Aucun site n’est bloqué.
agents-tailnet-sites-add = Ajouter un site…
agents-tailnet-sites-edit = Modifier…
agents-tailnet-sites-edit-label = Modifier { $site }
agents-tailnet-sites-remove = Supprimer
agents-tailnet-sites-remove-label = Supprimer { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Les agents peuvent { $allowed }.
agents-tailnet-site-summary-none = { $level }. Ni téléchargements, ni envois, ni outils de développement.
agents-tailnet-site-can-download = télécharger des fichiers
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = envoyer des fichiers depuis { $folder }
agents-tailnet-site-can-devtools = utiliser les outils de développement sur le site
agents-tailnet-dialog-use-title = Sites que les agents peuvent utiliser
agents-tailnet-dialog-blocked-title = Sites que les agents ne peuvent pas ouvrir
agents-tailnet-dialog-site = Site
agents-tailnet-dialog-site-error = Saisissez un site, par exemple example.com, ou une adresse, par exemple 192.168.1.7.
agents-tailnet-dialog-access = Accès
agents-tailnet-dialog-downloads = Téléchargements
agents-tailnet-dialog-uploads = Envois
agents-tailnet-dialog-devtools = Outils de développement
agents-tailnet-dialog-allow = Autoriser
agents-tailnet-dialog-deny = Refuser
agents-tailnet-dialog-add = Ajouter
agents-tailnet-dialog-save = Enregistrer
agents-tailnet-dialog-cancel = Annuler

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Applications qui se sont connectées
agents-tailnet-entries-empty = Aucune application ne s’est encore connectée.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } sur { $device }
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspaces
    }
agents-tailnet-entry-stop = Arrêter
agents-tailnet-entry-stop-label = Arrêter { $name }
agents-tailnet-entry-resume = Relancer
agents-tailnet-entry-resume-label = Relancer { $name }
agents-tailnet-entry-delete = Supprimer les Workspaces
agents-tailnet-entry-delete-label = Supprimer les Workspaces de { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] Supprimer le Workspace de { $name } ?
       *[other] Supprimer les { $count } Workspaces de { $name } ?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name } supprime aussi tous les onglets du Workspace.
       *[other] { -brand-short-name } supprime aussi tous les onglets des Workspaces.
    }
agents-tailnet-delete-ok = Supprimer

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Connecter une application d’IA
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Instructions de configuration pour les applications d’IA
# Connect is the button beside each app in the list.
agents-clients-note = Connecter ajoute { -brand-short-name } aux paramètres d’une application, pour que l’application puisse utiliser { -brand-short-name } tant que l’accès des agents est activé.
agents-clients-other-heading = Autres applications
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Dans une autre application qui exécute des serveurs MCP locaux, ajoutez un serveur nommé sval qui exécute ce fichier, ou collez ce JSON dans la configuration de l’application.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = Chemin de sval-mcp
agents-clients-copy-path = Copier
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = Configuration MCP pour { -brand-short-name }
agents-clients-copy-json = Copier le JSON
agents-paired-heading = Agents associés
agents-paired-off = L’accès des agents est désactivé. Activez l’accès des agents pour voir et modifier vos agents associés. { -brand-short-name } conserve les associations et les permissions des agents.
agents-paired-loading = Chargement des agents…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Détails Tailscale
