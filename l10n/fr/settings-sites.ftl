# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

### Settings' Sites category: the defaults for every site, the list of sites
### with choices or data of their own, and a site's page.

## The defaults for every site.

settings-sites-defaults-heading = Valeurs par défaut pour tous les sites
settings-sites-defaults-description = Un site suit ces valeurs par défaut tant que vous n’avez pas fait de choix pour ce site.
settings-sites-defaults-javascript = Exécuter JavaScript sur tous les sites
settings-sites-defaults-javascript-description = Le bouton JavaScript à côté de la barre d’adresse active ou désactive JavaScript pour un seul site.
settings-sites-defaults-media = Vidéo et audio qui démarrent tout seuls
settings-sites-defaults-permissions = Permissions

## The list of sites: its tools and what it shows with no site to list.
## Variables:
##   $typed (String) - What the user typed in the search field.
##   $count (Number) - How many more sites the list can show.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".

settings-sites-private-note = { -brand-short-name } conserve les choix faits pour chaque site dans cette fenêtre privée jusqu’à la fermeture de la fenêtre.
# The accessible name of the list.
settings-sites-list-label = Vos sites
# The heading over the list of sites.
settings-sites-heading = Vos sites
settings-sites-search = Rechercher un site
settings-sites-add = Ajouter un site
settings-sites-empty-title = Aucun site pour l’instant
settings-sites-empty-body = Un site apparaît dans la liste dès que vous faites un choix pour ce site, ou dès que { -brand-short-name } conserve sur cet appareil le niveau de zoom, la langue de vérification orthographique, le dossier d’envoi, les cookies ou d’autres données du site.
settings-sites-empty-body-private = Un site apparaît dans la liste dès que vous faites un choix pour ce site dans cette fenêtre.
settings-sites-no-match-title = Aucun site ne correspond à « { $typed } »
settings-sites-no-match-body = Vérifiez l’orthographe, ou essayez un autre mot.
settings-sites-no-kind-title = Aucun site de ce type
settings-sites-no-kind-body = Choisissez un autre type de site à afficher.
settings-sites-show-all = Afficher tous les sites
settings-sites-show-more = Afficher { $count } de plus
# The name of the menu that picks which sites the list shows. The
# settings-sites-filter messages below are its choices.
settings-sites-filter-label = Afficher
settings-sites-filter-all = Tous les sites
settings-sites-filter-off = Toutes les protections désactivées
settings-sites-filter-fingerprinting = Protection contre l’empreinte numérique désactivée
settings-sites-filter-exceptions = Exceptions d’empreinte numérique
settings-sites-filter-hidden = Éléments retirés
settings-sites-filter-js-allow = JavaScript autorisé
settings-sites-filter-js-block = JavaScript bloqué
settings-sites-filter-permissions = Avec des permissions
settings-sites-filter-extensions = Avec des réglages d’extensions
settings-sites-filter-media =
    { $choice ->
        [allow] Vidéo et audio : Toujours autoriser
        [ask] Vidéo et audio : Demander d’abord
       *[block] Vidéo et audio : Toujours refuser
    }

## A site's Protections choice, on its page.

settings-sites-protections-on = Toutes les protections activées
settings-sites-protections-full = Toutes les protections activées, sans le correctif de Mozilla
settings-sites-protections-fingerprinting = Protection contre l’empreinte numérique désactivée
settings-sites-protections-off = Toutes les protections désactivées

## Adding a site to the list.
## Variables:
##   $site (String) - The site the typed address belongs to.

# The accessible name of the field that takes the site.
settings-sites-add-field = Site ou adresse
# The accessible name of the row that holds the field and its buttons.
settings-sites-add-name = Ajouter un site
settings-sites-add-empty = Saisissez un site, ou collez une adresse.
settings-sites-add-invalid = Saisissez un site comme ebay.co.uk, ou collez une adresse.
settings-sites-add-covers = Les paramètres pour { $site } s’appliquent à toutes les adresses de { $site }.

## A site's row in the list: the line that says what differs from the
## defaults on the site, and the button that removes the site's choices. The
## row shows the first of these phrases, then how many more there are
## (settings-sites-page-row-more-choices).
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own.
##   $list (String) - The names of the fingerprinting exceptions, as a list.
##   $choice (String) - A choice for video and audio that starts on its own:
##     "allow", "ask" or "block".
##   $count (Number) - How many elements.
##   $name (String) - An extension's name.
##   $state (String) - "on" or "off", what the extension's switch is set to
##     on the site.

settings-sites-differs-exceptions = Exceptions d’empreinte numérique : { $list }
settings-sites-differs-insecure = S’ouvre sans avertissement quand le site n’est pas sécurisé
settings-sites-differs-media =
    { $choice ->
        [allow] Vidéo et audio : toujours autoriser
        [ask] Vidéo et audio : demander d’abord
       *[block] Vidéo et audio : toujours refuser
    }
settings-sites-differs-js-allow = JavaScript autorisé
settings-sites-differs-js-block = JavaScript bloqué
# The site has a Colorshift of its own. Colorshift is the feature's name.
settings-sites-differs-colorshift = Colorshift
settings-sites-differs-removed =
    { $count ->
        [one] { $count } élément retiré
       *[other] { $count } éléments retirés
    }
settings-sites-differs-extension =
    { $state ->
        [on] { $name } : activé
       *[off] { $name } : désactivé
    }
settings-sites-differs-shown =
    { $count ->
        [one] { $count } élément réaffiché
       *[other] { $count } éléments réaffichés
    }
# The line of a site whose only choices are for addresses on the site.
settings-sites-row-hosts-only = Paramètres uniquement pour des adresses de ce site
settings-sites-remove = Supprimer
# The accessible name of settings-sites-remove.
settings-sites-remove-label = Supprimer les choix pour { $site }
# The three messages below are the tooltip of settings-sites-remove: for a
# site, for an address on a site, and for a site with such addresses.
settings-sites-remove-title = Rétablit les valeurs par défaut pour { $site }. Les cookies et les connexions sont conservés.
settings-sites-remove-title-host = Supprime les choix pour { $host }. Tout vient à nouveau de { $site }.
settings-sites-remove-title-with-hosts = Rétablit les valeurs par défaut pour { $site }. Les adresses de { $site } gardent leurs choix. Les cookies et les connexions sont conservés.
# The status line once a site's choices are removed.
settings-sites-removed = { $site } a été supprimé.

## The dialog that asks before removing the choices of a site that has
## removed-element rules in My filters.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $count (Number) - How many removed-element rules the site has.

settings-sites-reset-title = Supprimer les choix pour { $site } ?
settings-sites-reset-body =
    { $count ->
        [one] Les choix pour { $site } reviennent aux valeurs par défaut, et { -brand-short-name } supprime de Mes filtres la règle d’élément retiré du site { $site }.
       *[other] Les choix pour { $site } reviennent aux valeurs par défaut, et { -brand-short-name } supprime de Mes filtres les { $count } règles d’éléments retirés du site { $site }.
    }
# For a site that has fingerprinting exceptions too.
settings-sites-reset-body-exceptions =
    { $count ->
        [one] Les choix et les exceptions d’empreinte numérique pour { $site } reviennent aux valeurs par défaut, et { -brand-short-name } supprime de Mes filtres la règle d’élément retiré du site { $site }.
       *[other] Les choix et les exceptions d’empreinte numérique pour { $site } reviennent aux valeurs par défaut, et { -brand-short-name } supprime de Mes filtres les { $count } règles d’éléments retirés du site { $site }.
    }
settings-sites-reset-confirm =
    { $count ->
        [one] Supprimer les choix et { $count } règle
       *[other] Supprimer les choix et { $count } règles
    }
settings-sites-reset-keeps = Les cookies, les connexions et les données du site sont conservés. Vous restez connecté.

## A site's removed elements, each a rule in My filters.
## Variables:
##   $rule (String) - The rule, as its row shows it.

# Under a rule that stops a download where others hide an element.
settings-sites-hidden-network = Empêche un téléchargement
settings-sites-hidden-show = Réafficher
# The accessible name of settings-sites-hidden-show.
settings-sites-hidden-show-label = Réafficher { $rule }
# My filters is a field in Settings' Privacy and protection category.
settings-sites-hidden-open = Ouvrir dans Mes filtres

## What a site's row in the list says: the first thing that differs from the
## defaults, then what the site stores on this device, as in "JavaScript
## blocked and 2 more choices, zoomed to 120%, with 312 MB of site data".
## Each thing the site stores has two messages: "-first" where it opens the
## line, and "-later" where it comes after another part.
## Variables:
##   $first (String) - The first of the settings-sites-differs phrases that
##     apply to the site.
##   $count (Number) - How many more of those phrases apply.
##   $percent (Number) - The zoom level, such as 120.
##   $language (String) - A language's name, such as "French".
##   $size (String) - A size with its unit, such as "312 MB".
##   $line (String) - The line so far.
##   $part (String) - The next part of the line.

settings-sites-page-row-more-choices =
    { $count ->
        [one] { $first } et { $count } autre choix
       *[other] { $first } et { $count } autres choix
    }
settings-sites-page-stored-zoom-first = Zoom à { $percent } %
settings-sites-page-stored-zoom-later = zoom à { $percent } %
settings-sites-page-stored-spellcheck-first = Orthographe vérifiée en { $language }
settings-sites-page-stored-spellcheck-later = orthographe vérifiée en { $language }
settings-sites-page-stored-upload-first = Dossier d’envoi mémorisé
settings-sites-page-stored-upload-later = dossier d’envoi mémorisé
settings-sites-page-stored-data-first = { $size } de données de site
settings-sites-page-stored-data-later = avec { $size } de données de site
settings-sites-page-stored-cookies-first = Cookies
settings-sites-page-stored-cookies-later = avec des cookies
# Adds a part to the line.
settings-sites-page-row-join = { $line }, { $part }

## A site's page: its head and the choice of which address it applies to.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site with choices of its own, such
##     as "app.example.com".
##   $address (String) - An address on the site, which may name a port.

# The link back to the list of sites.
settings-sites-page-back = Sites
# The tab's title while the page shows. $site is the site or the address in
# view.
settings-sites-page-document-title = { $site } · Paramètres
# The tooltip of the button that opens the page's menu.
settings-sites-page-more = Plus
# The accessible name of that button.
settings-sites-page-more-label = Plus d’actions pour ce site
# The menu's item.
settings-sites-page-add-address-item = Ajouter une adresse…
settings-sites-page-private-note = Les modifications apportées à ce site durent jusqu’à la fermeture de cette fenêtre privée
settings-sites-page-nothing-saved = Rien n’est enregistré pour { $site }.
# The name of the menu that picks the whole site or one of its addresses.
settings-sites-page-scope-label = S’applique à
settings-sites-page-scope-whole = Tout le site
# The last choice in that menu.
settings-sites-page-scope-add-address = Ajouter une adresse…
# The accessible name of the field that takes an address.
settings-sites-page-add-address-field = Adresse sur { $site }
# The accessible name of the row that holds the field and its buttons.
settings-sites-page-add-address-name = Ajouter une adresse
settings-sites-page-add-address-covers-host = Les permissions sont enregistrées pour { $address } seulement. Les autres paramètres s’appliquent à { $host }.
settings-sites-page-add-address-covers-site = Les permissions sont enregistrées pour { $address } seulement. Les autres paramètres s’appliquent à tout le site.
settings-sites-page-add-address-empty = Saisissez une adresse sur { $site }.
settings-sites-page-add-address-invalid = Saisissez une adresse sur { $site }.
# The heading over the cards that cover the whole site, and the note under
# it.
settings-sites-page-whole-title = Tout le site
settings-sites-page-whole-note = Ces paramètres s’appliquent à toutes les adresses de { $site }.
# The heading over the cards that cover one address, and the note under it.
settings-sites-page-host-title = Pour { $host }
settings-sites-page-host-note = Tout ce qui n’est pas défini pour { $host } suit les paramètres de tout le site.

## A site's page: protections, JavaScript and the switches.
## Variables:
##   $site (String) - The site or the address in view.
##   $choice (String) - The default for video and audio that starts on its
##     own: "allow", "ask" or "block".

# In a menu, the choice that follows the default for all sites.
settings-sites-page-choice-default = Par défaut
settings-sites-page-protections = Protections
settings-sites-page-protections-description = Les protections bloquent les traqueurs et les publicités, et résistent au pistage par empreinte numérique.
settings-sites-page-media = Vidéo et audio
settings-sites-page-media-default =
    { $choice ->
        [allow] Par défaut pour tous les sites : Toujours autoriser
        [ask] Par défaut pour tous les sites : Demander d’abord
       *[block] Par défaut pour tous les sites : Toujours refuser
    }
settings-sites-page-exceptions = Exceptions d’empreinte numérique
settings-sites-page-exceptions-description = Les scripts de cette liste peuvent lire des informations sur votre appareil.
settings-sites-page-exceptions-protection-off = La protection contre l’empreinte numérique est désactivée pour ce site : le site peut donc lire toutes les valeurs.
settings-sites-page-exceptions-private = Les fenêtres privées ne peuvent pas conserver d’exceptions d’empreinte numérique.
settings-sites-page-javascript = JavaScript
settings-sites-page-javascript-allowed = Autorisé
settings-sites-page-javascript-blocked = Bloqué
settings-sites-page-javascript-default-allowed = Par défaut pour tous les sites : autorisé
settings-sites-page-javascript-default-blocked = Par défaut pour tous les sites : bloqué
settings-sites-page-keep-links = Garder les liens dans cet onglet
settings-sites-page-keep-links-description = Les liens entre les pages de { $site } ne peuvent pas ouvrir de nouvel onglet ni de nouvelle fenêtre.
settings-sites-page-identify-as-chrome = Se présenter comme Chrome
settings-sites-page-identify-as-chrome-description = Indique à ce site que vous utilisez Chrome. Certains sites bloquent les autres navigateurs ou y fonctionnent mal. Modifier ce paramètre actualise les onglets ouverts du site.
# The heading of the card of extensions' switches for the site.
settings-sites-page-extensions = Extensions

## A site's page: permissions.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $label (String) - The permission's name, such as "Use the camera".
##   $scheme (String) - "http" or "https".
##   $address (String) - The address on the site the permission is for.
##   $state (String) - What the default is, such as "Always ask".

settings-sites-page-permissions = Permissions
settings-sites-page-permissions-description = Ces permissions s’appliquent dans tous les Workspaces.
settings-sites-page-permissions-none = Aucune permission n’est enregistrée pour { $site }.
# The three messages below are the accessible name of a permission's menu
# where its row's label alone doesn't say which permission it sets.
settings-sites-page-permission-name-scheme = { $label } sur les pages { $scheme }
settings-sites-page-permission-name-address = { $label } pour { $address }
settings-sites-page-permission-name-scheme-address = { $label } sur les pages { $scheme } pour { $address }
# In a permission's menu, the choice that follows the default.
settings-sites-page-permission-default = Par défaut ({ $state })
# The cookie permission's choices.
settings-sites-page-cookie-allow = Autoriser
settings-sites-page-cookie-block = Bloquer
settings-sites-page-permission-granted-by-default = { -brand-short-name } accorde cette permission par défaut
settings-sites-page-permission-cookie-exception = Une exception à votre paramètre de cookies

## A site's page: removed elements, Markup Notes and Colorshift.
## Variables:
##   $site (String) - The site, such as "example.com".
##   $host (String) - An address on the site.
##   $count (Number) - How many rules or notes.
##   $page (String) - A page's address.
##   $style (String) - What a Colorshift changes, such as "Dark, sepia".

settings-sites-page-hidden = Éléments retirés
settings-sites-page-hidden-every-port = Les éléments retirés le restent sur tous les ports de { $host }.
settings-sites-page-hidden-empty-title = Rien n’a encore été retiré
# "Remove from this site" is an item of a page's context menu.
settings-sites-page-hidden-empty-body = Les parties de ce site que vous retirez avec Retirer de ce site apparaissent ici.
settings-sites-page-hidden-inherited =
    { $count ->
        [one] { $host } suit aussi { $count } règle définie pour tout le site.
       *[other] { $host } suit aussi { $count } règles définies pour tout le site.
    }
settings-sites-page-markup = Notes Markup
settings-sites-page-markup-empty-title = Aucune note Markup
settings-sites-page-markup-empty-body = Les notes que vous créez avec Markup sur les pages de ce site apparaissent ici.
# Under a page's address, how many notes the page has.
settings-sites-page-markup-notes =
    { $count ->
        [one] { $count } note
       *[other] { $count } notes
    }
settings-sites-page-markup-open = Ouvrir
# The accessible name of settings-sites-page-markup-open.
settings-sites-page-markup-open-label = Ouvrir { $page }
settings-sites-page-markup-clear = Effacer les notes Markup
settings-sites-page-markup-clear-title = Effacer les notes Markup sur { $site } ?
settings-sites-page-markup-clear-body =
    { $count ->
        [one] { $count } note et les réponses à cette note seront supprimées de tous les appareils.
       *[other] { $count } notes et les réponses à ces notes seront supprimées de tous les appareils.
    }
settings-sites-page-markup-clear-confirm = Effacer
# The card's heading. Colorshift is the feature's name.
settings-sites-page-style = Colorshift
settings-sites-page-style-remove = Supprimer
# In place of the Colorshift just removed, beside settings-sites-page-style-undo.
settings-sites-page-style-removed = Supprimé
settings-sites-page-style-undo = Annuler
settings-sites-page-style-inherited-site = { $style }. Ce Colorshift est enregistré pour tout le site.
settings-sites-page-style-inherited-host = { $style }. Ce Colorshift est enregistré pour { $host }.
settings-sites-page-style-empty-title = Aucun Colorshift pour l’instant
settings-sites-page-style-empty-body = Les couleurs, le thème et la police que vous choisissez avec Colorshift apparaissent ici.

## A site's page: the data the site stores, by where it is stored.
## Variables:
##   $name (String) - The name of the place: settings-sites-page-data-shared,
##     a Workspace's name or settings-sites-page-data-removed.
##   $site (String) - The site, such as "example.com".
##   $size (String) - A size with its unit, such as "312 MB".
##   $places (String) - Up to three places as a list, each
##     settings-sites-page-data-place-shared, a Workspace's name or
##     settings-sites-page-data-place-removed.

settings-sites-page-data = Données du site
settings-sites-page-data-reading = Lecture des données stockées en cours. Les Workspaces et les tailles apparaîtront ici une fois la lecture terminée.
settings-sites-page-data-reading-slow = La lecture des données stockées prend du temps.
settings-sites-page-data-empty-title = Aucun cookie ni aucune donnée de site
settings-sites-page-data-empty-body = Ce que ce site stocke sur cet appareil apparaît ici.
settings-sites-page-data-shared = Stockage de cookies partagé
# Beside the name of an isolated Workspace.
settings-sites-page-data-isolated = Isolé
# A Workspace with no name.
settings-sites-page-data-untitled = Workspace sans nom
# Data left by a Workspace that was deleted.
settings-sites-page-data-removed = Workspace supprimé
settings-sites-page-data-removed-description = Le Workspace a été supprimé
# In place of a size, for a place that holds cookies and no other data.
settings-sites-page-data-cookies-only = Cookies uniquement
settings-sites-page-data-clear = Effacer
# The accessible name of settings-sites-page-data-clear.
settings-sites-page-data-clear-label = Effacer : { $name }
settings-sites-page-data-not-cleared = Non effacé. { -brand-short-name } n’a pas pu écrire sur le disque.
settings-sites-page-data-clear-again = Réessayer
# The accessible name of settings-sites-page-data-clear-again.
settings-sites-page-data-clear-again-label = Réessayer d’effacer : { $name }
settings-sites-page-data-clear-everywhere = Effacer partout
settings-sites-page-clear-everywhere-title = Effacer { $site } partout ?
# For a site with nothing stored.
settings-sites-page-clear-everywhere-body-nothing = L’effacement vous déconnecte de { $site } dans tous les Workspaces.
settings-sites-page-clear-everywhere-body = L’effacement vous déconnecte de { $site } dans tous les Workspaces et supprime les cookies et les données du site.
settings-sites-page-clear-everywhere-body-size = L’effacement vous déconnecte de { $site } dans tous les Workspaces et supprime { $size } de cookies et de données de site.
settings-sites-page-clear-everywhere-body-places = L’effacement vous déconnecte de { $site } dans tous les Workspaces et supprime les cookies et les données du site stockés dans { $places }.
settings-sites-page-clear-everywhere-body-size-places = L’effacement vous déconnecte de { $site } dans tous les Workspaces et supprime { $size } de cookies et de données de site stockés dans { $places }.
settings-sites-page-clear-everywhere-confirm = Effacer et se déconnecter
# The two places below go in $places, in the middle of a sentence.
settings-sites-page-data-place-shared = le stockage de cookies partagé
settings-sites-page-data-place-removed = un Workspace supprimé

## A site's page: Forget.
## Variables:
##   $site (String) - The site, such as "example.com".

settings-sites-page-forget = Oublier ce site
settings-sites-page-forget-description = Efface tout ce que { -brand-short-name } conserve pour { $site }, dans tous les Workspaces.
settings-sites-page-forget-nothing = Rien à oublier.
settings-sites-page-forget-button = Oublier…
# Announced once the site is forgotten.
settings-sites-page-forgotten = { $site } a été oublié
# Tries again to forget the parts a Forget left.
settings-sites-page-forget-try-again = Réessayer
