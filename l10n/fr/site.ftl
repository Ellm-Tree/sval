# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### A site's controls and protections: the protection button and its panel,
### the buttons beside the address and the site menu, a site's permissions,
### Colorshift, removing parts of a page, forgetting a site, and the
### fingerprinting settings.

## The protection button beside the address: the word a wrong connection
## adds beside its shield

site-protection-label-not-secure = Non sécurisé
site-protection-label-dangerous = Site dangereux

## The protection button's name, shown as its tooltip and said to a screen
## reader.
## Variables:
##   $trackers, $ads, $fingerprinters (Number) - How many of each the page's
##     protections stopped.
##   $protections (String) - One of the messages that open on "Protections",
##     as a sentence without its period.
##   $name (String) - The whole name without the breach.
##   $month (String) - The month of the breach, such as "March 2026".
##   $extension (String) - The extension's name.

site-protection-name-on = Protections activées
site-protection-name-off = Protections désactivées pour ce site
site-protection-name-trackers =
    Protections : { $trackers ->
        [one] { $trackers } traqueur bloqué
       *[other] { $trackers } traqueurs bloqués
    }
site-protection-name-ads =
    Protections : { $ads ->
        [one] { $ads } publicité bloquée
       *[other] { $ads } publicités bloquées
    }
site-protection-name-trackers-ads =
    Protections : { $trackers ->
        [one] { $trackers } traqueur
       *[other] { $trackers } traqueurs
    } et { $ads ->
        [one] { $ads } publicité
       *[other] { $ads } publicités
    } bloqués
site-protection-name-fingerprinters =
    Protections : { $fingerprinters ->
        [one] { $fingerprinters } détecteur d’empreinte numérique déjoué
       *[other] { $fingerprinters } détecteurs d’empreinte numérique déjoués
    }
site-protection-name-trackers-fingerprinters =
    Protections : { $trackers ->
        [one] { $trackers } traqueur bloqué
       *[other] { $trackers } traqueurs bloqués
    }, { $fingerprinters ->
        [one] { $fingerprinters } détecteur d’empreinte numérique déjoué
       *[other] { $fingerprinters } détecteurs d’empreinte numérique déjoués
    }
site-protection-name-ads-fingerprinters =
    Protections : { $ads ->
        [one] { $ads } publicité bloquée
       *[other] { $ads } publicités bloquées
    }, { $fingerprinters ->
        [one] { $fingerprinters } détecteur d’empreinte numérique déjoué
       *[other] { $fingerprinters } détecteurs d’empreinte numérique déjoués
    }
site-protection-name-trackers-ads-fingerprinters =
    Protections : { $trackers ->
        [one] { $trackers } traqueur
       *[other] { $trackers } traqueurs
    } et { $ads ->
        [one] { $ads } publicité
       *[other] { $ads } publicités
    } bloqués, { $fingerprinters ->
        [one] { $fingerprinters } détecteur d’empreinte numérique déjoué
       *[other] { $fingerprinters } détecteurs d’empreinte numérique déjoués
    }
# What is wrong with the connection, then what the protections did.
site-protection-name-http = Connexion non sécurisée. { $protections }
site-protection-name-mixed = Des parties de cette page ne sont pas sécurisées. { $protections }
site-protection-name-exception = Vous faites confiance au certificat de ce site. { -brand-short-name } n’a pas pu vérifier le certificat. { $protections }
site-protection-name-dangerous = Site dangereux. { -brand-short-name } a bloqué ce site.
site-protection-name-cert-error = Erreur de certificat. { -brand-short-name } n’a pas chargé la page.
site-protection-name-https-only-error = Connexion non sécurisée. { -brand-short-name } n’a pas chargé la page.
site-protection-name-net-error = Page non chargée.
# The site is in a list of sites that lost their users' data.
site-protection-name-breach = { $name } · Fuite de données en { $month }
# On a page that is not a website and that { -brand-short-name } can't vouch for.
site-protection-name-internal = Les protections s’appliquent uniquement aux sites web.
site-protection-internal-extension-name = { $extension }, page d’une extension. Les protections s’appliquent uniquement aux sites web.
site-protection-internal-file-name = Fichier local. Les protections s’appliquent uniquement aux sites web.
site-protection-internal-sval-name = Page de { -brand-short-name }. Les protections s’appliquent uniquement aux sites web.

## The protection panel on a page that is not a website. Each kind of page
## has the panel's title, the line under the title and the line that stands
## where a website's connection shows.

site-protection-internal-other-status = Pas un site web
site-protection-internal-extension-status = Page d’une extension
site-protection-internal-extension-line = Provient d’une extension
site-protection-internal-file-title = Fichier local
site-protection-internal-file-status = Sur cet appareil
site-protection-internal-file-line = Un fichier sur cet appareil
site-protection-internal-sval-title = { -brand-short-name }
site-protection-internal-sval-status = Page de { -brand-short-name }
site-protection-internal-sval-line = Intégrée à { -brand-short-name }
site-protection-internal-well = Le blocage et les contrôles de site ne s’appliquent pas aux pages de { -brand-short-name }, aux fichiers locaux ni aux extensions. Rien sur cette page n’accède au réseau sans que vous le demandiez.
site-protection-internal-well-other = Cette page n’a pas d’adresse web : le blocage et les contrôles de site ne s’y appliquent donc pas.

## The protection panel for a website

# The panel's name, said to a screen reader.
site-protection-panel-label = Protections
# The line under the site's name.
site-protection-status-on = Protections activées
site-protection-status-off = Protections désactivées pour ce site
site-protection-status-not-loaded = Page non chargée
# The button that goes back from a list or from the connection's details.
site-protection-back = Retour
site-protection-footer-sync = Vos choix sont synchronisés sur tous vos appareils.
site-protection-footer-private = Les choix faits dans les fenêtres privées durent jusqu’à leur fermeture, et ne sont jamais synchronisés.
# A link to Settings' list of sites.
site-protection-manage-sites = Gérer les sites

## What the protections did on the page: a row for each kind with its
## count, and the list a row opens.
## Variables:
##   $site (String) - The site, such as "example.com".

site-protection-rows = Sur cette page
# The heading while protections are off for the site.
site-protection-rows-allowed = Autorisé sur cette page
site-protection-list-trackers = Traqueurs bloqués
site-protection-list-trackers-on = Traqueurs bloqués sur { $site }
site-protection-list-ads = Publicités bloquées
site-protection-list-ads-on = Publicités bloquées sur { $site }
site-protection-list-fingerprinting = Pistage par empreinte numérique déjoué
site-protection-list-fingerprinting-on = Pistage par empreinte numérique déjoué sur { $site }
site-protection-list-allowed = Traqueurs chargés
site-protection-list-allowed-on = Traqueurs chargés sur { $site }
# Under "Fingerprinting foiled": what the page asked for and got a false
# answer to.
site-protection-false-canvas = Canvas a donné de fausses réponses
site-protection-false-fonts = Les polices ont donné de fausses réponses
site-protection-false-canvas-fonts = Canvas et les polices ont donné de fausses réponses
site-protection-list-empty = Rien sur cette page pour l’instant.
# The group of sites whose company { -brand-short-name } does not know.
site-protection-list-other = Autres
# The button that copies a listed site's addresses.
site-protection-list-copy = Copier

## The protection panel's switches for the site

# The heading where the menu above picks the address the switches are for.
site-protection-switches-choices = Choix
site-protection-switches-site = Ce site
site-protection-switches-note = Les modifications actualisent l’onglet
site-protection-main = Protections
site-protection-main-site = Protections pour ce site
site-protection-main-sub = Bloque les traqueurs et les publicités, et résiste au pistage par empreinte numérique.
site-protection-fp = Protection contre l’empreinte numérique
site-protection-fp-sub = Désactivez pour laisser le site lire les vraies valeurs de votre appareil.
# Mozilla publishes fixes that weaken fingerprinting protection on some
# sites so that the sites work.
site-protection-fp-fix = Activez pour garder la protection complète sur ce site.
site-protection-fp-private-fix = Les fenêtres privées utilisent toujours le correctif de Mozilla sur ce site : vous ne pouvez donc pas activer la protection complète ici.
site-protection-fp-private = Une fenêtre privée ne peut pas désactiver seulement la protection contre l’empreinte numérique. Désactivez plutôt toutes les protections pour ce site.
site-protection-compat = Le correctif de Mozilla affaiblit la protection sur ce site : le site peut donc reconnaître votre appareil plus facilement.

## The connection's line in the protection panel

site-connection-line-secure = Connexion sécurisée
# A certificate installed on the device lets other software read the connection.
site-connection-line-custom-root = Votre logiciel de sécurité ou votre service informatique peut voir ce site
site-connection-line-blocked-parts = { -brand-short-name } a bloqué des parties non sûres de cette page
site-connection-line-associated = Ouverte depuis une autre page
site-connection-line-http = Connexion non sécurisée
site-connection-line-mixed = Des parties de cette page ne sont pas sécurisées
site-connection-line-exception = Exception de certificat
site-connection-line-cert-error = Erreur de certificat
site-connection-line-https-only-error = Connexion non sécurisée
site-connection-line-dangerous = Site dangereux
site-connection-line-net-error = Non connecté
site-connection-line-local = Aucune connexion à afficher
site-connection-note-custom-root = Les antivirus et les entreprises vérifient souvent les sites web de cette façon.
site-connection-note-blocked-parts = Cette page a tenté de charger certaines parties d’une manière que d’autres pourraient altérer. { -brand-short-name } a donc bloqué ces parties. Si quelque chose ne fonctionne pas sur la page, c’est probablement pour cette raison.

## The warning a wrong connection shows first in the protection panel: a
## title and a line under it

site-connection-card-http-title = Cette connexion n’est pas privée
site-connection-card-http-body = Tout ce que vous saisissez ici, comme des mots de passe ou des numéros de carte, peut être lu ou modifié par d’autres personnes sur le réseau.
site-connection-card-mixed-title = Des parties de cette page ne sont pas privées
site-connection-card-mixed-body = Certaines images ou certains médias de cette page se chargent sans chiffrement : d’autres personnes sur le réseau peuvent donc les voir ou les modifier.
site-connection-card-exception-title = Vous avez choisi de faire confiance à ce certificat
site-connection-card-exception-body = { -brand-short-name } n’a pas pu vérifier qui gère ce site.
site-connection-card-cert-error-title = { -brand-short-name } n’a pas chargé cette page
site-connection-card-cert-error-body = { -brand-short-name } n’a pas pu vérifier le certificat de ce site. Quelqu’un se fait peut-être passer pour le site.
site-connection-card-https-only-error-title = { -brand-short-name } n’a pas chargé cette page
site-connection-card-https-only-error-body = Ce site ne propose pas de connexion sécurisée, et le mode HTTPS uniquement est activé.
site-connection-card-dangerous-title = { -brand-short-name } a bloqué ce site
site-connection-card-dangerous-body = Ce site est signalé comme volant des informations ou installant des logiciels malveillants.

## The connection's details, which the connection's line opens: a title and
## a line under it.
## Variables:
##   $site (String) - The site, such as "example.com".

site-connection-view-secure-title = Connexion sécurisée
site-connection-view-secure-sub = Vous êtes bien sur { $site }, et ce que vous envoyez est chiffré.
site-connection-view-mixed-title = Des parties de cette page ne sont pas sécurisées
site-connection-view-mixed-sub = La page est chiffrée, mais certaines de ses images ou certains de ses médias ne le sont pas.
site-connection-view-exception-title = Vous faites confiance à ce certificat
site-connection-view-exception-sub = { -brand-short-name } n’a pas pu vérifier le certificat. Vous avez ajouté une exception pour ce site.
site-connection-view-http-title = Connexion non sécurisée
site-connection-view-http-sub = { $site } n’utilise pas HTTPS. Tout ce que vous envoyez peut être lu sur le réseau.
site-connection-view-cert-error-title = Erreur de certificat
site-connection-view-cert-error-sub = { -brand-short-name } n’a pas pu vérifier le certificat de ce site, et n’a donc pas chargé la page.
site-connection-view-https-only-error-title = Connexion non sécurisée
site-connection-view-https-only-error-sub = { $site } n’a pas de version sécurisée. { -brand-short-name } n’a donc pas ouvert le site.
site-connection-view-dangerous-title = Site dangereux
site-connection-view-dangerous-sub = Ce site est signalé comme dangereux. { -brand-short-name } ne l’a donc pas chargé.
# Opens the page's details in a window of their own.
site-connection-more = Plus d’informations
# Under "More information": the name of the window that opens.
site-connection-more-sub = Informations sur la page

## The certificate in the connection's details: a name on the left and its
## value on the right.
## Variables:
##   $owner (String) - The organization the certificate names.
##   $name (String) - The name the certificate was issued to.
##   $issuer (String) - Who issued the certificate.

site-cert-verified-as = Vérifié comme
site-cert-not-verified = Non vérifié
# The certificate is one the European Union qualifies.
site-cert-owner-eu = { $owner } (vérifié dans l’UE)
site-cert-issued-by = Émis par
# The certificate was issued by the site named in it.
site-cert-issuer-self-signed = { $name } (auto-signé)
# The issuer is trusted because someone installed its certificate here.
site-cert-issuer-installed = { $issuer } (installé sur cet appareil)
# The dates the certificate is good for.
site-cert-valid = Validité
site-cert-encryption = Chiffrement
# The value of "Encryption" for a connection that has none.
site-cert-encryption-none = Aucun
site-cert-remove-exception = Supprimer l’exception de certificat
site-cert-remove-exception-hint = { -brand-short-name } vous avertira à nouveau et arrêtera de charger ce site.

## HTTPS-Only Mode in the connection's details

site-https-only-label = HTTPS uniquement sur ce site
site-https-only-note = Désactivé, car vous avez fait une exception. Activez pour essayer d’abord HTTPS. Actualise l’onglet.
site-https-only-note-private = Désactivé, car vous avez fait une exception pour ce site. Une fenêtre privée ne peut pas supprimer l’exception.
site-https-only-note-saved = Désactivé pour ce site sur tous les appareils. Activez pour revoir l’avertissement. Actualise l’onglet.
site-https-only-open = Ouvrir le site
site-https-only-always-devices = Toujours ouvrir sur tous vos appareils
site-https-only-always = Toujours ouvrir ce site sans avertissement

## The note that a site lost its users' data in a breach.
## Variables:
##   $month (String) - The month of the breach, such as "March 2026".
##   $accounts (String) - How many accounts, such as "1.2 million".
##   $classes (String) - What was exposed, as a list in English from the
##     source, such as "Email addresses, passwords, and usernames".
##   $source (String) - Stands for the link to the source, Have I Been Pwned.

site-breach-title = Ce site a subi une fuite de données
site-breach-meta-accounts = { $month } · { $accounts } comptes
site-breach-body = Si vous avez un compte sur ce site, changez son mot de passe.
site-breach-body-exposed = Données exposées : { $classes }. Si vous avez un compte sur ce site, changez son mot de passe.
site-breach-source = Données de { $source }
site-breach-dismiss = Fermer

## The buttons beside the address: the name each shows as its tooltip and
## says to a screen reader.
## Variables:
##   $count (Number) - How many rules, or how many snipped elements.

# The button that opens the site menu.
site-controls-menu-button = Paramètres du site
# site-style-has-colorshift says the same of the site.
site-controls-menu-button-styled = Paramètres du site. Ce site a un Colorshift.
site-controls-remove-name = Retirer de ce site
site-controls-remove-count =
    { $count ->
        [one] Retirer de ce site ({ $count } règle retire des éléments ici)
       *[other] Retirer de ce site ({ $count } règles retirent des éléments ici)
    }
# The user is choosing what to remove. A click on the button ends that.
site-controls-remove-on = Retirer de ce site : activé. Cliquez pour quitter.
site-controls-remove-off-private = Retirer de ce site (désactivé dans les fenêtres privées)
site-controls-remove-off-no-site = Retirer de ce site (uniquement sur les sites web)
site-controls-snip-name = Snip
site-controls-snip-count =
    { $count ->
        [one] Snip ({ $count } élément découpé jusqu’à l’actualisation)
       *[other] Snip ({ $count } éléments découpés jusqu’à l’actualisation)
    }
site-controls-snip-on = Snip : activé. Cliquez pour quitter.
site-controls-snip-off-no-site = Snip (uniquement sur les sites web)
site-controls-markup-name = Markup
site-controls-markup-off = Markup (pas sur cette page)
site-controls-markup-on = Markup : activé. Cliquez pour quitter.
site-controls-colorshift-name = Colorshift pour ce site
site-controls-colorshift-off-private = Colorshift pour ce site (désactivé dans les fenêtres privées)
site-controls-colorshift-off-no-site = Colorshift pour ce site (uniquement sur les sites web)
site-controls-clean-address-name = Copier l’adresse nettoyée

## The video and audio button's name in each of its states.
## Variables:
##   $what (String) - What the page tried to play: video, audio or media.

# Shown while the tab's page has no site.
site-controls-media-name = Vidéo et audio
site-controls-media-sharing-screen = Vidéo et audio : lecture en cours. Vous ne pouvez pas arrêter la vidéo et l’audio tant que cette page partage votre écran.
site-controls-media-using-device = Vidéo et audio : lecture en cours. Vous ne pouvez pas arrêter la vidéo et l’audio tant que cette page utilise votre caméra ou votre microphone.
site-controls-media-allowed-visit = Vidéo et audio : autorisés pour cette visite. Cliquez pour arrêter.
site-controls-media-allowed-always = Vidéo et audio : toujours autorisés sur ce site. Cliquez pour arrêter.
site-controls-media-allowed = Vidéo et audio : autorisés. Cliquez pour arrêter.
site-controls-media-asked =
    { $what ->
        [video] Vidéo et audio : cette page a tenté de lire une vidéo. Cliquez pour autoriser pour cette visite.
        [audio] Vidéo et audio : cette page a tenté de lire de l’audio. Cliquez pour autoriser pour cette visite.
       *[media] Vidéo et audio : cette page a tenté de lire un média. Cliquez pour autoriser pour cette visite.
    }
site-controls-media-stopped-visit = Vidéo et audio : arrêtés pour cette visite. Cliquez pour autoriser pour cette visite.
site-controls-media-blocked-always = Vidéo et audio : jamais autorisés sur ce site. Cliquez pour autoriser pour cette visite.
site-controls-media-blocked = Vidéo et audio : bloqués. Cliquez pour autoriser pour cette visite.

## The question { -brand-short-name } asks when a page tries to play video
## or audio on a site set to "Ask first". Each answer has the key that
## picks it from the keyboard, a letter of the answer where it can be.
## Variables:
##   $host (String) - The page's address, such as "example.com".
##   $what (String) - What the page tried to play: video, audio or media.

site-media-ask-message =
    { $what ->
        [video] { $host } souhaite lire une vidéo.
        [audio] { $host } souhaite lire de l’audio.
       *[media] { $host } souhaite lire un média.
    }
site-media-ask-allow-visit = Autoriser pour cette visite
site-media-ask-allow-visit-accesskey = A
site-media-ask-block-visit = Ne pas autoriser pour cette visite
site-media-ask-block-visit-accesskey = N
site-media-ask-allow-always = Toujours autoriser
site-media-ask-allow-always-accesskey = T

## What a page is using or asking for, as its mark beside the address and
## its row in the site menu name it

site-kind-camera = Caméra
site-kind-microphone = Microphone
site-kind-screen = Écran
site-kind-geo = Localisation
site-kind-xr = Casque VR
site-kind-serial = Périphérique série
site-kind-desktop-notification = Notifications
site-kind-persistent-storage = Stockage
site-kind-storage-access = Cookies
# Stands for a kind that has no name of its own.
site-kind-other = Permission

## The marks beside the address while a page uses a device, each a button

site-controls-live-camera = Caméra : en cours d’utilisation. Cliquez pour la couper.
site-controls-live-camera-muted = Caméra : coupée. Cliquez pour la réactiver.
site-controls-live-microphone = Microphone : en cours d’utilisation. Cliquez pour le couper.
site-controls-live-microphone-muted = Microphone : coupé. Cliquez pour le réactiver.
site-controls-live-screen = Partage de votre écran en cours. Cliquez pour arrêter ou modifier.
site-controls-live-xr = Casque VR : en cours d’utilisation. Cliquez pour ouvrir les paramètres du site.
site-controls-live-serial = Périphérique série : en cours d’utilisation. Cliquez pour ouvrir les paramètres du site.
site-controls-location-asking = Localisation : ce site la demande. La demande est ouverte.
site-controls-location-waiting = Localisation : ce site la demande. Cliquez pour répondre.
site-controls-location-live = Localisation : en cours d’utilisation. Cliquez pour bloquer la localisation sur ce site et actualiser la page.
site-controls-location-blocked = Localisation : bloquée. Cette page a tenté d’utiliser votre localisation. Cliquez pour autoriser la localisation sur ce site et actualiser la page.

## The mark beside the address while a site asks for a permission. One
## sentence for each thing asked for, one after another.
## Variables:
##   $name (String) - What the site asks for, one of the site-kind names
##     above, such as "Camera".

site-controls-ask-asking = { $name } : demande de ce site. La demande est ouverte.
site-controls-ask-waiting = { $name } : demande de ce site. Cliquez pour répondre.
site-controls-ask-blocked = { $name } : blocage sur ce site. Cette page a tenté d’y accéder. Cliquez pour ouvrir les paramètres du site.
# Puts the sentences above one after another, where a page asks for several
# things.
#   $said (String) - The sentences so far.
#   $sentence (String) - The next sentence.
site-controls-ask-next = { $said } { $sentence }

## The site menu, which the Site settings button opens

# The menu's name, said to a screen reader.
site-menu-label = Paramètres du site
# Under the site's name at the top of the menu.
site-menu-status = Paramètres du site
# Beside a section's heading: changing the section's settings reloads the tab.
site-menu-reloads-tab = Actualise l’onglet
# A button on a row that puts the row's button beside the address.
site-menu-pin = Épingler à la barre d’adresse
site-menu-unpin = Désépingler de la barre d’adresse
# Under a setting that a private window shows and can't change.
site-menu-private-setting = Une fenêtre privée ne peut pas modifier ce paramètre.

## The site menu's section for the devices a page is using

site-menu-in-use-heading = En cours d’utilisation
site-menu-sharing-screen = Partage d’un écran
site-menu-sharing-window = Partage d’une fenêtre
site-menu-sharing-tab = Partage d’un onglet
site-menu-stop = Arrêter
# The Stop button's name, said to a screen reader.
site-menu-stop-sharing = Arrêter le partage
site-menu-mute = Couper
site-menu-unmute = Réactiver
# The Mute and Unmute buttons' names, said to a screen reader.
site-menu-mute-camera = Couper la caméra
site-menu-unmute-camera = Réactiver la caméra
site-menu-mute-microphone = Couper le microphone
site-menu-unmute-microphone = Réactiver le microphone

## The site menu's Colorshift, Address and Markup sections

site-menu-colorshift-heading = Colorshift
site-menu-colorshift-sub = Changer les couleurs, le thème et la police de ce site
site-menu-colorshift-off-private = Désactivé dans les fenêtres privées, car Colorshift enregistre vos modifications.
site-menu-address-heading = Adresse
# Under "Copy Clean Address": the page's address has tracking parameters.
site-menu-clean-address-tracked = Sans les paramètres de pistage
site-menu-clean-address-untracked = Aucun paramètre de pistage connu de { -brand-short-name }
site-menu-markup-heading = Markup
site-menu-markup-create = Créer un Markup
site-menu-markup-exit = Quitter Markup
site-menu-markup-sub = Surlignages, tâches et commentaires sur cette page
site-menu-markup-off = Vous ne pouvez pas annoter cette page

## The site menu's Elements section: the two ways to remove part of a page

site-menu-elements-heading = Éléments
site-menu-remove-label = Retirer de ce site…
# The command's name on a site where the user then picks which address the
# rule is saved for.
site-menu-remove-label-choice = Retirer un élément…
site-menu-remove-sub = À chaque visite
site-menu-remove-off-private = Désactivé dans les fenêtres privées, car retirer un élément enregistre une règle.
site-menu-snip-label = Snip…
site-menu-snip-sub = Jusqu’à l’actualisation

## The list of removal rules in the Elements section.
## Variables:
##   $scope (String) - The address a rule is saved for, such as
##     "mail.example.com".
##   $host (String) - The page's address, such as "mail.example.com".
##   $count (Number)
##   $rule (String) - The rule's text, such as ".banner".

site-rules-label = Règles de retrait pour ce site
site-rules-label-scope = Règles de retrait pour { $scope }
# A link to Settings. $count is how many rules the site has.
site-rules-see-all = Voir les { $count } règles dans les paramètres
site-rules-manage = Gérer dans les paramètres
# Under a rule: $count is how many elements of the page the rule removes.
site-rule-matches =
    { $count ->
        [0] Ne retire rien sur cette page pour l’instant
        [one] Retire { $count } élément sur cette page
       *[other] Retire { $count } éléments sur cette page
    }
site-rule-stops-download = Empêche un téléchargement sur ce site
site-rule-turned-off-on = Désactivée sur { $host }
site-rule-set-for-site = Définie pour tout le site
site-rule-set-for-scope = Définie pour { $scope }
# The button beside a rule, which deletes the rule or opens the two choices
# below. Each "-named" message is the button's name for a screen reader.
site-rule-delete = Supprimer cette règle
site-rule-delete-named = Supprimer cette règle : { $rule }
site-rule-delete-or-turn-on = Supprimer ou réactiver cette règle
site-rule-delete-or-turn-on-named = Supprimer ou réactiver cette règle : { $rule }
site-rule-delete-or-turn-off = Supprimer ou désactiver cette règle
site-rule-delete-or-turn-off-named = Supprimer ou désactiver cette règle : { $rule }
site-rule-delete-for-site = Supprimer la règle pour tout le site
site-rule-delete-for-scope = Supprimer la règle pour { $scope }
site-rule-turn-on-for = Réactiver la règle pour { $host }
site-rule-turn-off-on = Désactiver la règle sur { $host }

## The site menu's sections for video and audio, JavaScript, links,
## compatibility and zoom.
## Variables:
##   $scope (String) - The address the settings in view are saved for, such
##     as "mail.example.com".
##   $percent (Number) - The page's zoom, such as 110.

site-menu-media-heading = Vidéo et audio
# The name of the group of three choices, said to a screen reader.
site-menu-media-label = Vidéo et audio sur ce site
site-menu-media-label-scope = Vidéo et audio sur { $scope }
site-menu-javascript-heading = JavaScript
# The switch's name, said to a screen reader.
site-menu-javascript-label = JavaScript sur ce site
site-menu-javascript-label-scope = JavaScript sur { $scope }
site-menu-javascript-on = JavaScript est activé
site-menu-javascript-off = JavaScript est désactivé
site-menu-javascript-note = Désactiver JavaScript empêche certains sites de fonctionner.
site-menu-javascript-private = Une fenêtre privée ne peut pas modifier ce paramètre.
site-menu-links-heading = Liens
site-menu-keep-links = Garder les liens dans cet onglet
site-menu-keep-links-note = Les liens entre les pages de { $scope } ne peuvent pas ouvrir de nouvel onglet ni de nouvelle fenêtre.
site-menu-compatibility-heading = Compatibilité
site-menu-identify-as-chrome = Se présenter comme Chrome
site-menu-identify-as-chrome-note = Indique à ce site que vous utilisez Chrome. Certains sites bloquent les autres navigateurs ou y fonctionnent mal.
# The section's heading and the slider's name.
site-menu-zoom = Zoom
site-menu-zoom-reset = Réinitialiser
site-menu-zoom-percent = { $percent } %

## The site menu's Permissions section.
## Variables:
##   $host (String) - The page's address, such as "mail.example.com".
##   $label (String) - A permission's name, such as "Use the camera".
##   $value (String) - Its answer, such as "Allow".
##   $type (String) - A kind of link, such as "mailto".
##   $count (Number) - How many pop-ups were blocked.

site-menu-permissions-heading = Permissions
site-menu-permissions-scope = Ces permissions concernent uniquement { $host }.
site-menu-storage-grants-heading = Sites intégrés qui peuvent vous garder connecté sur ce site
# The permission to open one kind of link in another app.
site-permission-open-links = Ouvrir les liens { $type }
# The name of the button that shows a permission's answer and opens the
# list of answers.
site-permission-value = { $label } : { $value }
# The name of the button that removes the site's answer.
site-permission-clear = Effacer : { $label }
# Beside a camera or microphone the page is using.
site-permission-in-use = En cours d’utilisation
site-permission-allowed-visit = Autorisé pour cette visite
# Under the pop-ups permission.
site-permission-popups-blocked =
    { $count ->
        [one] { $count } bloqué sur cette page
       *[other] { $count } bloqués sur cette page
    }

## Clearing a site's cookies and data from the site menu.
## Variables:
##   $site (String) - The site, such as "example.com".

site-menu-clear-data = Effacer les cookies et les données du site
site-menu-clear-data-title = Effacer les cookies et les données du site { $site } ?
site-menu-clear-data-body = Vous serez déconnecté de ce site et l’onglet sera actualisé.
site-menu-clear-data-cancel = Annuler
site-menu-clear-data-go = Effacer et actualiser

## The menu of where a choice made on a page is saved: the page's own
## address or its whole site. Each line shows under an address in the menu.

site-scope-narrow-sub = Cette adresse uniquement
site-scope-wide-sub = Tout le site

## What a setting saved for an address narrower than its site covers.
## Variables:
##   $name (String) - The address the settings are for, such as
##     "mail.example.com", or "example.com" followed by a colon and a port.
##   $host (String) - The address without its port, such as "example.com".
##   $port (String) - The port, such as "8080".

site-scope-follows-site = Tout ce qui n’est pas défini pour { $name } suit les paramètres de tout le site.
site-scope-follows-host = Tout ce qui n’est pas défini pour le port { $port } suit les paramètres de { $host }.
# Shown under a field that takes the address.
site-scope-covers-host = Les paramètres pour { $name } s’appliquent à toutes les adresses sous { $name }. Tout ce qui n’est pas défini pour { $name } suit les paramètres de tout le site.
site-scope-covers-port = Les paramètres pour { $name } s’appliquent au seul port { $port }. Tout ce qui n’est pas défini pour le port { $port } suit les paramètres de { $host }.

## Shown with the whole site's settings while one address of the site has
## choices of its own, which the site's settings do not reach.
## Variables:
##   $host (String) - The address, such as "mail.example.com".
##   $list (String) - What the address has its own choices for, as a list in
##     your language, such as "JavaScript, links, and video and audio". Each
##     item is one of the site-scope-kind messages below or an extension's
##     name.
##   $count (Number) - How many items the list has.

site-scope-keeps =
    { $count ->
        [one] { $host } garde son propre choix pour : { $list }.
       *[other] { $host } garde ses propres choix pour : { $list }.
    }
site-scope-kind-style = style
site-scope-kind-fingerprinting = empreinte numérique
site-scope-kind-protections = protections
site-scope-kind-javascript = JavaScript
site-scope-kind-links = liens
site-scope-kind-identify-as-chrome = Se présenter comme Chrome
site-scope-kind-media = vidéo et audio

## What a site may do with a permission, as the menus that set one name
## each answer

site-permission-allow = Autoriser
# Offered for cookies alone: allowed until { -brand-short-name } quits.
site-permission-allow-session = Autoriser pour la session
site-permission-block = Bloquer
site-permission-ask = Demander
# The permission that lets a site offer to install an extension.
site-permission-install = Installer des extensions

## A permission a site holds, as a phrase in Settings' list of sites.
## Variables:
##   $label (String) - The permission's name, such as "Use the camera".
##   $state (String) - Which answer the site holds for it.
##   $phrase (String) - One of the phrases of this group.
##   $host (String) - The address the permission is held for, such as
##     "mail.example.com".

site-permission-install-allowed = Peut installer des extensions
site-permission-install-blocked = Ne peut pas installer d’extensions
site-permission-phrase-state =
    { $state ->
        [allowed] { $label } : autorisé
        [session] { $label } : autorisé pour la session
        [ask] { $label } : toujours demander
       *[blocked] { $label } : bloqué
    }
# Names the address, where the permission is held for one address of the site.
site-permission-phrase-on-host = { $phrase } sur { $host }
# The permission came with { -brand-short-name }: the user never chose it.
site-permission-phrase-default = { $phrase } (par défaut)

## Whether a site may play video and audio by itself

site-media-allow = Toujours autoriser
site-media-ask = Demander d’abord
site-media-block = Toujours refuser

## Colorshift: the panel that changes one site's colors, theme and font

# The command in the Tab menu, the page's menu and the site menu.
site-style-menu-label = Colorshift pour ce site…
# The panel's name, said to a screen reader.
site-style-panel-label = Colorshift
site-style-status = Vous permet de changer l’apparence du site. Les modifications sont synchronisées sur tous vos appareils.
site-style-close = Fermer
site-style-reset = Réinitialiser
site-style-cancel = Annuler
site-style-save = Enregistrer
# Said to a screen reader with the site menu's button.
site-style-has-colorshift = Ce site a un Colorshift.

## The panel's color section: a wheel with two dots that tint the page, and
## three sliders.
## Variables:
##   $hue (String) - Where a dot points on the wheel: red, orange, yellow,
##     green, teal, blue, purple or pink.
##   $strength (Number) - How strong the tint is, from 1 to 100.
##   $percent (Number) - How far a slider is from its middle, from 1 to 100.

site-style-color = Couleur
site-style-wheel-line = Faites glisser le gros point pour teinter la page. Plus le point est loin du centre, plus la teinte est forte.
# The name of the dot that tints the page's light colors.
site-style-light-colors = Couleurs claires
# The name of the dot that tints the page's dark colors.
site-style-dark-colors = Couleurs sombres
# What the light colors' dot is set to, said to a screen reader.
site-style-tint-value =
    { $hue ->
        [red] Rouge, intensité { $strength } pour cent
        [orange] Orange, intensité { $strength } pour cent
        [yellow] Jaune, intensité { $strength } pour cent
        [green] Vert, intensité { $strength } pour cent
        [teal] Turquoise, intensité { $strength } pour cent
        [blue] Bleu, intensité { $strength } pour cent
        [purple] Violet, intensité { $strength } pour cent
       *[pink] Rose, intensité { $strength } pour cent
    }
# What the dark colors' dot is set to, said to a screen reader.
site-style-hue =
    { $hue ->
        [red] Rouge
        [orange] Orange
        [yellow] Jaune
        [green] Vert
        [teal] Turquoise
        [blue] Bleu
        [purple] Violet
       *[pink] Rose
    }
site-style-tint-none = Aucune teinte
site-style-contrast = Contraste
site-style-brightness = Luminosité
site-style-saturation = Saturation
# What a slider is set to, said to a screen reader.
site-style-adjustment-none = Aucun changement
site-style-adjustment-more = { $percent } pour cent de plus
site-style-adjustment-less = { $percent } pour cent de moins

## The panel's theme and font sections.
## Variables:
##   $font (String) - The chosen font, one of the site-style-font names below.

site-style-theme = Thème
site-style-theme-auto = Automatique
site-style-theme-light = Clair
site-style-theme-dark = Sombre
site-style-font = Police
# The name of the button that shows the chosen font and opens the list.
site-style-font-value = Police : { $font }
# The page's own font.
site-style-font-original = D’origine
site-style-font-system = Système
site-style-font-serif = Avec empattement
site-style-font-mono = Largeur fixe
# A font that is easy to read.
site-style-font-readable = Lisible

## A saved Colorshift in one line, such as "Blue tint, contrast +10, dark
## theme". The line lists what was changed, in the order below, as a list
## in your language. A message ending in "-first" opens the line, and the
## other message of the pair comes later in it.
## Variables:
##   $hue (String) - red, orange, yellow, green, teal, blue, purple or pink.
##   $value (String) - A signed number, such as "+10" or "−25".
##   $theme (String) - light or dark.
##   $font (String) - system, serif, mono or readable.

site-style-summary-tint-first =
    { $hue ->
        [red] Teinte rouge
        [orange] Teinte orange
        [yellow] Teinte jaune
        [green] Teinte verte
        [teal] Teinte turquoise
        [blue] Teinte bleue
        [purple] Teinte violette
       *[pink] Teinte rose
    }
site-style-summary-contrast-first = Contraste { $value }
site-style-summary-contrast = contraste { $value }
site-style-summary-brightness-first = Luminosité { $value }
site-style-summary-brightness = luminosité { $value }
site-style-summary-saturation-first = Saturation { $value }
site-style-summary-saturation = saturation { $value }
site-style-summary-theme-first =
    { $theme ->
        [light] Thème clair
       *[dark] Thème sombre
    }
site-style-summary-theme =
    { $theme ->
        [light] thème clair
       *[dark] thème sombre
    }
site-style-summary-font-first =
    { $font ->
        [system] Police système
        [serif] Police avec empattement
        [mono] Police à largeur fixe
       *[readable] Police lisible
    }
site-style-summary-font =
    { $font ->
        [system] police système
        [serif] police avec empattement
        [mono] police à largeur fixe
       *[readable] police lisible
    }

## Remove from this site and Snip: the bar shown over the page while the
## user points at what to remove.

site-picker-remove-title = Cliquez sur ce que vous voulez retirer
# Beside the Enter key in the bar: what pressing the key does.
site-picker-remove-choose = Choisir
# The label on the element under the pointer, as in "Remove Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-remove-verb = Retirer : { $element }
site-picker-snip-title = Cliquez sur ce que vous voulez découper
# Beside the Enter key in the bar: what pressing the key does.
site-picker-snip-choose = Découper
# The label on the element under the pointer, as in "Snip Image".
#   $element (String) - One of the site-picker-element messages below.
site-picker-snip-verb = Découper : { $element }

## The kinds of element the label and the slider name.

site-picker-element-image = Image
site-picker-element-link = Lien
site-picker-element-frame = Cadre
site-picker-element-video = Vidéo
site-picker-element-audio = Audio
site-picker-element-sidebar = Barre latérale
site-picker-element-navigation = Navigation
site-picker-element-header = En-tête
site-picker-element-footer = Pied de page
site-picker-element-section = Section
site-picker-element-button = Bouton
site-picker-element-dialog = Boîte de dialogue
# Any other element.
site-picker-element-box = Bloc

## Remove from this site: the card that shows once an element is chosen.
## Variables:
##   $site (String) - The site or address the rule is saved for, such as
##     "example.com".
##   $count (Number) - How many elements of the page the rule removes.

# The card's name, said to a screen reader.
site-picker-card-label = Retirer de ce site
# The card's title, and the button that saves the rule.
site-picker-remove-from = Retirer de { $site }
# The card's title where a menu of the addresses to save the rule for
# follows these words.
site-picker-remove-from-words = Retirer de
# The key that closes the card, as a keyboard shows it.
site-picker-key-escape = Échap
# The name of the slider that widens or narrows what is removed.
site-picker-depth-label = Étendue à retirer
site-picker-count =
    { $count ->
        [one] Retire { $count } élément sur cette page
       *[other] Retire { $count } éléments sur cette page
    }
# A checkbox: also stop the site from downloading the removed element.
site-picker-download-label = Empêcher aussi le téléchargement
site-picker-download-sub-image = L’image ne se chargera plus du tout sur ce site.
site-picker-download-sub-frame = Le cadre ne se chargera plus du tout sur ce site.
site-picker-download-sub-video = La vidéo ne se chargera plus du tout sur ce site.
site-picker-download-sub-audio = L’audio ne se chargera plus du tout sur ce site.
# "My filters" is the list of the user's own rules in Settings.
site-picker-footer-note = Enregistré dans Mes filtres. Synchronisé sur vos appareils.
site-picker-cancel = Annuler
site-picker-remove = Retirer

## The message shown over the page once an element is removed or snipped

site-picker-removed-from = Retiré de { $site }
site-picker-snipped = Découpé. Actualiser fait revenir l’élément.
# "Remove from this site" is the command's name in the site menu.
site-picker-refused-other = Retirer de ce site est désactivé ici.

## Forget this site: the dialog that asks first, listing each part of what
## { -brand-short-name } holds for the site with how much there is.
## Variables:
##   $site (String) - The site, such as "example.com".

site-forget-title = Oublier { $site } ?
# The list of parts follows.
site-forget-body = Dans tous les Workspaces, cette action efface :
# The button that forgets the site.
site-forget-ok = Oublier { $site }
site-forget-cancel = Annuler
# The heading over the parts that sync removes from every device.
site-forget-on-every-device = Sur tous les appareils
# The heading over the parts kept on this device alone.
site-forget-on-this-device = Sur cet appareil
site-forget-foot = { -brand-short-name } supprime aussi les parties synchronisées de vos autres appareils. L’oubli de { $site } est irréversible.
site-forget-foot-unsynced = { -brand-short-name } supprime aussi les parties synchronisées de vos autres appareils. L’oubli de { $site } est irréversible. Une partie de l’historique du site { $site } peut rester sur vos autres appareils.

## The parts, as the dialog and the note about a failed Forget name them

site-forget-part-choices = Paramètres de ce site
site-forget-part-exceptions = Exceptions d’empreinte numérique
# The rules made with "Remove from this site".
site-forget-part-hidden-lines = Règles d’éléments retirés
site-forget-part-favorites = Favoris et épingles
site-forget-part-archive = Onglets archivés
site-forget-part-history = Historique
site-forget-part-downloads = Téléchargements
site-forget-part-data = Cookies et données du site
site-forget-part-caches = Caches
site-forget-part-permissions = Permissions
site-forget-part-cert-exceptions = Exceptions de certificat
# The settings saved for single addresses of the site.
site-forget-part-hosts = Paramètres des adresses du site { $site }

## How much a part holds, shown beside the part's name.
## Variables:
##   $count (Number)
##   $size (String) - A number, such as "1.5".
##   $unit (String) - Its unit, such as "MB".

site-forget-visits =
    { $count ->
        [one] { $count } visite
       *[other] { $count } visites
    }
# How many addresses of the site have settings of their own.
site-forget-hosts =
    { $count ->
        [one] { $count } adresse
       *[other] { $count } adresses
    }
site-forget-size = { $size } { $unit }
# The site stores cookies and no other data, so there is no size to show.
site-forget-cookies-only = Cookies uniquement
# Stands for a figure { -brand-short-name } is still working out.
site-forget-counting = Calcul…

## The note that names the parts a Forget could not remove.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many parts were left.

site-forget-failed-title =
    { $count ->
        [1] Une partie du site { $site } n’a pas été oubliée
        [2] Deux parties du site { $site } n’ont pas été oubliées
        [3] Trois parties du site { $site } n’ont pas été oubliées
        [4] Quatre parties du site { $site } n’ont pas été oubliées
        [5] Cinq parties du site { $site } n’ont pas été oubliées
        [6] Six parties du site { $site } n’ont pas été oubliées
        [7] Sept parties du site { $site } n’ont pas été oubliées
        [8] Huit parties du site { $site } n’ont pas été oubliées
        [9] Neuf parties du site { $site } n’ont pas été oubliées
        [10] Dix parties du site { $site } n’ont pas été oubliées
       *[other] { $count } parties du site { $site } n’ont pas été oubliées
    }
site-forget-failed-reason = { -brand-short-name } n’a pas pu écrire sur le disque.
site-forget-try-again = Réessayer

## The fingerprinting settings in Settings, group by group. A group has
## its name, then each setting's label and its note, which says what the
## setting does and then what can break. This group is "Graphics".

site-fp-group-graphics = Graphismes
site-fp-canvas-noise-label = Bruit dans Canvas
site-fp-canvas-noise-note = Ajoute un léger bruit aux images que les sites relisent depuis un canvas. Les éditeurs d’images peuvent montrer d’infimes écarts de couleur.
site-fp-webgl-bucket-label = Regroupement des fabricants WebGL
site-fp-webgl-bucket-note = Présente votre carte graphique comme appartenant à une famille courante. Certains jeux peuvent choisir une qualité inférieure.
site-fp-webgpu-flag-label = Indicateur de repli WebGPU masqué
site-fp-webgpu-flag-note = Masque le fait que WebGPU s’exécute de façon logicielle. Les sites peuvent essayer des graphismes que votre appareil ne peut pas afficher rapidement.
site-fp-webgpu-timestamps-label = Requêtes d’horodatage WebGPU masquées
site-fp-webgpu-timestamps-note = Masque les mesures de temps précises du GPU. Les outils de profilage GPU perdent leurs mesures exactes.
site-fp-canvas-3p-label = Lectures de canvas par des tiers bloquées
site-fp-canvas-3p-note = Les cadres intégrés ne peuvent pas lire les images de canvas. Les cartes, captchas ou éditeurs intégrés peuvent ne pas fonctionner.
site-fp-webgl-fixed-label = Chaînes WebGL fixes
site-fp-webgl-fixed-note = Chaque { -brand-short-name } communique les mêmes chaînes graphiques. Les sites 3D peuvent choisir de mauvais shaders ou refuser de fonctionner.
site-fp-gl-limits-label = Limites WebGL et WebGPU plafonnées
site-fp-gl-limits-note = Communique des limites graphiques courantes. Les sites 3D exigeants peuvent réduire les détails ou ne pas fonctionner.
site-fp-gl-noise-label = Bruit dans la relecture WebGL
site-fp-gl-noise-note = Ajoute du bruit aux pixels relus depuis WebGL. Les captures d’écran d’outils 3D peuvent paraître granuleuses.

## The fingerprinting settings in the group "Fonts and text"

site-fp-group-fonts = Polices et texte
site-fp-lang-fonts-label = Polices des langues du système uniquement
site-fp-lang-fonts-note = Les sites voient uniquement les polices fournies avec les langues de votre système. Les polices que vous avez installées n’apparaissent pas.
site-fp-math-label = Résultats Math standard
site-fp-math-note = Les fonctions mathématiques donnent les mêmes résultats sur tous les appareils. Les outils scientifiques peuvent différer sur le dernier chiffre.
site-fp-emoji-label = Police d’émojis intégrée
site-fp-emoji-note = Les émojis utilisent la police de { -brand-short-name }, identique sur tous les appareils. Les émojis sont différents de ceux de votre système, et les plus récents peuvent s’afficher dans le style de votre système.
site-fp-generics-label = Familles de polices génériques restreintes
site-fp-generics-note = Les familles serif, sans-serif et monospace correspondent à des polices fixes. Les pages peuvent paraître plus simples que prévu.

## The fingerprinting settings in the group "Appearance"

site-fp-group-appearance = Apparence
site-fp-accent-label = Couleur d’accentuation du système masquée
site-fp-accent-note = Les sites reçoivent une couleur d’accentuation standard. Les contrôles de formulaire ne reprennent pas la couleur de votre système.
site-fp-a11y-hidden-label = Réduction de la transparence et inversion des couleurs masquées
site-fp-a11y-hidden-note = Les sites ne peuvent pas savoir que ces réglages du système sont activés, et ne s’y adaptent donc pas.
site-fp-srgb-label = sRGB et plage standard
site-fp-srgb-note = Communique un écran standard. Les images HDR et à large gamme de couleurs s’affichent en couleurs standard.
site-fp-sys-colours-label = Couleurs système de substitution
site-fp-sys-colours-note = Les sites reçoivent des couleurs système standard. Certains contrôles peuvent ne pas correspondre à votre thème.
site-fp-motion-label = Réduction des animations et contraste accru masqués
site-fp-motion-note = Les sites ne peuvent pas voir que vous avez demandé moins d’animations ou plus de contraste. Si vous avez besoin de l’un ou de l’autre, laissez ce paramètre désactivé, car les sites ne respecteront aucun des deux réglages.

## The fingerprinting settings in the group "Screen and window"

site-fp-group-screen = Écran et fenêtre
site-fp-size-label = Taille d’écran arrondie
site-fp-size-note = Présente votre écran avec une taille courante, égale ou supérieure à la taille réelle. Les popups peuvent s’ouvrir légèrement décalés.
site-fp-avail-label = Écran disponible
site-fp-avail-note = Présente l’écran disponible comme l’écran entier. Les popups peuvent s’ouvrir légèrement décalés.
site-fp-outer-label = Taille extérieure de la fenêtre
site-fp-outer-note = Présente la fenêtre comme la page plus une barre d’outils standard. Les popups dimensionnés d’après la fenêtre peuvent être légèrement décalés.
site-fp-pos-label = Position de la fenêtre 0,0
site-fp-pos-note = Les sites voient la fenêtre en haut à gauche. Les popups placés à côté de la fenêtre peuvent apparaître ailleurs.
site-fp-depth-label = Profondeur de couleur
site-fp-depth-note = Communique la profondeur de couleur de la plupart des écrans sur votre système. Aucun problème connu.
site-fp-size-tight-label = Tailles d’écran plus regroupées
site-fp-size-tight-note = Présente votre écran avec l’une de quelques tailles très courantes, égale ou supérieure à la taille réelle. Les popups peuvent s’ouvrir davantage décalés.
site-fp-letterbox-label = Marges autour de la page (letterboxing)
site-fp-letterbox-note = Ajoute des marges pour que la page ait une taille courante. Vous verrez des bandes autour des pages.
site-fp-dpr-label = Rapport de pixels de l’appareil fixe
site-fp-dpr-note = Communique une échelle d’affichage de 2 au zoom normal. Le texte et les images peuvent paraître légèrement flous.

## The fingerprinting settings in the group "Audio, video, and media"

site-fp-group-media = Audio, vidéo et médias
site-fp-audio-noise-label = Bruit audio
site-fp-audio-noise-note = Ajoute une modification inaudible à l’audio que les sites analysent ou génèrent hors ligne. Les outils audio peuvent mesurer des niveaux un rien trop bas.
site-fp-voices-label = Voix par défaut du système uniquement
site-fp-voices-note = La lecture à voix haute utilise les voix de votre système pour votre langue. Les voix que vous avez ajoutées, ou celles d’autres langues, ne sont pas proposées.
site-fp-vstats-label = Statistiques d’images vidéo
site-fp-vstats-note = Masque le nombre d’images perdues. Les sites de streaming peuvent moins bien choisir la qualité.
site-fp-merr-label = Texte des erreurs de média
site-fp-merr-note = Les erreurs de média donnent des messages génériques. Les lecteurs peuvent afficher des erreurs moins utiles.
site-fp-captions-label = Chargement des sous-titres
site-fp-captions-note = Les fichiers de sous-titres se chargent comme le reste du contenu de la page. Les sous-titres de certains lecteurs peuvent ne pas apparaître.
site-fp-devices-label = Liste de périphériques constante avant la permission
site-fp-devices-note = Les sites voient une caméra et un microphone jusqu’à ce que vous autorisiez ce type de périphérique. Les sélecteurs de périphériques n’affichent la liste complète d’un type qu’après votre autorisation.
site-fp-hwdec-label = Décodage matériel et DRM normalisés
site-fp-hwdec-note = Communique un décodage vidéo standard et masque les DRM matériels. Les services de streaming peuvent choisir une qualité ou une résolution inférieure.

## The fingerprinting settings in the group "Language and region"

site-fp-group-language = Langue et région
site-fp-all-languages-label = Indiquer toutes vos langues aux sites
site-fp-all-languages-note = Permet aux sites de proposer vos autres langues, et vous rend plus facile à pister. Tant que ce paramètre est désactivé, les sites voient uniquement votre première langue.
site-fp-tz-label = Fuseau horaire falsifié
site-fp-tz-note = Présente votre fuseau horaire comme UTC. Les agendas et les sites de réservation peuvent afficher des heures erronées.

## The fingerprinting settings in the group "Hardware and devices"

site-fp-group-hardware = Matériel et périphériques
site-fp-real-cores-label = Communiquer le nombre réel de cœurs du processeur
site-fp-real-cores-note = Les applications web lourdes peuvent être plus rapides, et vous êtes plus facile à pister. Tant que ce paramètre est désactivé, chaque site voit un nombre différent, compris entre la moitié et la totalité de vos cœurs.
site-fp-touch-label = Points de contact tactiles réduits
site-fp-touch-note = Présente la prise en charge du tactile comme oui ou non. Aucun problème connu.
site-fp-radius-label = Rayon et force du toucher mis à zéro
site-fp-radius-note = Masque la taille du doigt et la pression. Les applications de dessin perdent la pression tactile.
site-fp-pdf-label = Indicateur de lecteur PDF
site-fp-pdf-note = Les sites voient toujours un lecteur PDF intégré. Aucun problème connu.
site-fp-gp-id-label = Identifiants de manette génériques
site-fp-gp-id-note = Les manettes standard communiquent un nom générique. Un jeu peut ne pas afficher le nom de votre manette.
site-fp-perm-states-label = États des permissions
site-fp-perm-states-note = Les permissions que vous bloquez pour tous les sites apparaissent comme pas encore demandées. Un site peut demander une permission que vous bloquez partout.
site-fp-gp-block-label = Manettes bloquées
site-fp-gp-block-note = Les sites ne peuvent pas utiliser de manettes. Les jeux par navigateur ne verront pas votre manette.
site-fp-pen-label = Pression et inclinaison du stylet normalisées
site-fp-pen-note = Les stylets communiquent une pression et une inclinaison fixes. Les applications de dessin perdent la pression du stylet.
site-fp-kb-label = Disposition de clavier falsifiée
site-fp-kb-note = Communique une disposition de clavier standard. Les jeux et les raccourcis clavier peuvent afficher les mauvaises touches.

## The fingerprinting settings in the group "Timing"

site-fp-group-timing = Mesure du temps
site-fp-timers-label = Minuteurs moins précis
site-fp-timers-note = Arrondit davantage les minuteurs. Les animations, les jeux et les tests de performances peuvent saccader.
site-fp-fps-label = Limite de 60 Hz
site-fp-fps-note = Limite les animations à 60 images par seconde. Les écrans à haute fréquence de rafraîchissement paraissent moins fluides.

## The fingerprinting settings in the group "Network"

site-fp-group-network = Réseau
# A setting with the three choices below.
site-fp-webrtc-label = WebRTC (appels dans le navigateur)
site-fp-webrtc-on-label = Autoriser les appels
site-fp-webrtc-on-note = Les appels et le chat vidéo fonctionnent. Les sites ne voient pas votre adresse sur le réseau local.
site-fp-webrtc-proxy-label = Uniquement via votre proxy
site-fp-webrtc-proxy-note = Les appels se connectent uniquement via votre proxy, et seulement quand le service propose un relais accessible par ce proxy. Sans proxy, les appels ne se connectent pas.
site-fp-webrtc-off-label = Bloquer
site-fp-webrtc-off-note = Les sites ne peuvent pas utiliser WebRTC. Les appels et le chat vidéo dans le navigateur ne fonctionnent pas.
site-fp-rtc-proxy-label = WebRTC ne contourne jamais un proxy
site-fp-rtc-proxy-note = Les appels passent aussi par votre proxy. Les appels peuvent se connecter plus lentement derrière un proxy.
site-fp-partition-label = Connexions par proxy cloisonnées
site-fp-partition-note = Chaque site a ses propres connexions par proxy. Les pages peuvent se charger un peu plus lentement.
site-fp-prefetch-label = Préchargement désactivé
site-fp-prefetch-note = { -brand-short-name } ne charge pas les liens avant que vous ne cliquiez dessus. Les pages peuvent s’ouvrir un instant plus tard.
site-fp-encrypted-dns-label = DNS chiffré
site-fp-encrypted-dns-note = { -brand-short-name } recherche les sites via un résolveur chiffré. Les filtres du routeur ne fonctionnent plus, pas plus qu’un nom de votre réseau domestique ou professionnel tant que vous n’avez pas ajouté ce nom dans DNS sécurisé › Noms internes.

## The fingerprinting settings in the group "Privacy signals"

site-fp-group-signals = Signaux de confidentialité
site-fp-gpc-label = Global Privacy Control
site-fp-gpc-note = Indique aux sites de ne pas vendre ni partager vos données. Dans certains pays, la loi oblige les sites à respecter cette demande.
site-fp-dnt-label = Do Not Track
site-fp-dnt-note = Demande aux sites de ne pas vous pister. Rien n’oblige les sites à respecter cette demande, et peu le font.

## The fingerprinting settings in the group "Compatibility"

site-fp-group-compat = Compatibilité
site-fp-moz-compat-label = Correctifs de compatibilité de Mozilla
site-fp-moz-compat-note = Affaiblit la protection sur les sites de Google et de Bing, selon une liste publiée par Mozilla. Ces sites peuvent mieux fonctionner, mais ils peuvent aussi reconnaître votre appareil plus facilement.

## The fingerprinting protections a user can lift for one site, each with a
## label and a note that says what the site can then do

site-fp-exception-canvas-label = Canvas
site-fp-exception-canvas-note = Le site lit les images de canvas et de WebGL sans bruit.
site-fp-exception-fonts-label = Polices installées
site-fp-exception-fonts-note = Le site voit les polices que vous avez installées.
site-fp-exception-voices-label = Toutes les voix de synthèse
site-fp-exception-voices-note = Le site peut lire à voix haute avec toutes les voix de votre système.
site-fp-exception-languages-label = Toutes vos langues
site-fp-exception-languages-note = Le site voit toutes les langues que vous avez définies.
site-fp-exception-gpu-timing-label = Requêtes d’horodatage WebGPU
site-fp-exception-gpu-timing-note = Le site peut mesurer précisément le temps de travail du GPU.
site-fp-exception-audio-label = Matériel audio standard
site-fp-exception-audio-note = Le site voit une fréquence d’échantillonnage, une latence de sortie et un nombre de canaux standard.
# Shown where a site would have these choices, for an address that is an IP
# address or a name with no domain.
site-fp-exceptions-unwritable = Les exceptions d’empreinte numérique fonctionnent uniquement pour les sites ayant un nom, pas pour une adresse comme celle-ci.
