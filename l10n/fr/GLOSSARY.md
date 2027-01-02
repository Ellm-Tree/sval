# French glossary and style sheet

Rules and terms for translating Sval's UI into French (`fr`). French Sval
shows Mozilla's French for every Firefox message Sval left alone, so Sval's
own French uses Mozilla's words and register. A citation is a file under
Mozilla's `firefox-l10n/fr/` and a message id, as `file :: id`. "Sval" in a
citation column means the term is Sval's choice and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The French keeps the short, direct sentences and
takes Mozilla's "vous".

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "vous"**, with "votre/vos". Never "tu". Mozilla's browser and toolkit files hold "vous" about 800 times and "tu" never. | "Vérifiez votre connexion Internet puis réessayez." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Toute personne utilisant cet appareil peut voir les téléchargements, même quand vous fermez toutes les fenêtres privées." (`browser/browser/downloads.ftl :: downloads-private-browsing-message`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive**, verb first. No "vous", no imperative. | "Fermer l’onglet" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Ouvrir le lien dans un nouvel onglet" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Utiliser l’accélération graphique matérielle si disponible" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a sentence is the "vous" imperative.** | "Cliquez sur « Activer » et essayez à nouveau." (`browser/browser/addonNotifications.ftl :: xpinstall-disabled`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word only. Sval's kept feature names keep their capitals. | "Nouvelle fenêtre privée" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Rouvrir le dernier onglet fermé" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Cookies et données de sites" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**, an infinitive with " ?". Don't add "vraiment" where the English has no "Are you sure". | "Autoriser { $host } à installer un module complémentaire ?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "Faire de { -brand-short-name } votre navigateur par défaut ?" (`browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-title-alt`) |
| 6 | **Something in progress is the action's noun with "…".** | "Chargement…" (`toolkit/toolkit/about/aboutAddons.ftl :: release-notes-loading`); "Synchronisation…" (`browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label`); "Redémarrage…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "n’a pas pu …"**, with the thing or Sval as subject, or "Impossible de …" in a short status. | "{ $addonName } n’a pas pu être installé car un fichier n’a pas pu être modifié par { -brand-short-name }." (`browser/browser/addonNotifications.ftl :: addon-install-error-file-access`); "{ -brand-short-name } a empêché ce site d’installer un module complémentaire non vérifié." (`browser/browser/addonNotifications.ftl :: addon-install-error-not-signed`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Imprimer…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Rechercher dans la page…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 9 | **Quotation marks are « … »** with a no-break space (U+00A0) inside each, wherever the English has “…” or "…". | "Ajouter le moteur de recherche « { $engineName } »" (`browser/browser/browser.ftl :: search-one-offs-add-engine.aria-label`) |
| 10 | **A no-break space (U+00A0) goes before `:` `?` `!` and `;`.** Mozilla's files hold U+00A0 there about 800 times and the narrow U+202F never. | "Fichier de sauvegarde :" (`browser/browser/backupSettings.ftl :: backup-file-path-label`); "Page sans titre :" (`browser/browser/pageInfo.ftl :: no-page-title.value`) |
| 11 | **The apostrophe is the curly ’** (U+2019). | "Fermer l’onglet", above |
| 12 | **Keys on Windows and Linux take their French names:** Ctrl, Maj, Alt, Entrée, Échap, Suppr, Retour arrière, Tab, Espace, Origine, Fin, joined with "+". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. Most shortcuts reach Sval's messages as a variable, already spelled. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_ESCAPE`, `VK_DELETE`, `VK_BACK` |
| 13 | **No inclusive spelling** ("utilisateur·rice"). Prefer a wording with no person noun: "vous", "toute personne". | "Toute personne utilisant cet appareil…", above; "Nom d’utilisateur" (`toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value`) |
| 14 | **On and off are "activer/désactiver" for the action and "activé/désactivé" for the state**, agreeing with the noun. | "Activer la synchronisation…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "Synchronisation désactivée" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Désactivé" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 15 | **No "veuillez"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 16 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Paramètres › Synchronisation et appareils". A path through another product's menus uses the labels that product shows in French. | Sval |

Sval's English style rules carry over: name the thing every time in place
of "il/elle/celui-ci" standing in for a device, folder, Workspace or site;
one main idea per sentence; no slogans; say what happens and stop. Keep the
light tone with short active sentences, "vous pouvez" over "il est possible
de", "on" never, and everyday words.

## 2. Firefox terms

Gender: m, f. Elision applies before a vowel ("l’onglet", "d’onglets").

| English | French | Gender | Note | Citation |
|---|---|---|---|---|
| tab | onglet | m | "Nouvel onglet", "Fermer l’onglet", "Onglets ouverts" | `browser/browser/menubar.ftl :: menu-file-new-tab.label`; `browser/browser/preferences/preferences.ftl :: sync-engine-tabs.label` |
| window | fenêtre | f | "Nouvelle fenêtre" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | fenêtre privée | f | "Nouvelle fenêtre privée", "dans les fenêtres privées". Mozilla also writes "fenêtre de navigation privée" in full sentences: use the short form. | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| bookmark | marque-page | m, pl. marque-pages | For another browser's bookmarks and a bookmarks file. Sval's own are Favoris (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label`; `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| history | historique | m | "Supprimer l’historique récent…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing and download history | historique de navigation et des téléchargements | | | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | données de navigation | f pl. | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | téléchargement; télécharger | m | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | extension | f | | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| add-on | module complémentaire | m | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | thème | m | Light is "clair", dark is "sombre" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie, site data | cookie; données de sites | m; f pl. | "Cookies et données de sites" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | cache | m | "fichiers et pages mis en cache" | `browser/browser/sanitize.ftl :: item-cache.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | informations de formulaire enregistrées | | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | traqueur | m | Tracking is "pistage" | `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| fingerprinter, fingerprinting | détecteur d’empreinte numérique; pistage par empreinte numérique | m | "Fingerprinting protection" is "protection contre le pistage par empreinte numérique", shortened to "protection contre l’empreinte numérique" in labels. A key's or certificate's fingerprint is "empreinte". | `browser/browser/preferences/preferences.ftl :: preferences-etp-custom-known-fingerprinting-protection-enabled.label`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | publicité | f | | "publicités intrusives" in `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | permission | f | "autorisation" where Mozilla's sentence uses it | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | caméra, microphone, localisation, notifications | | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` |
| autoplay | lecture automatique | f | Sval's "Video and audio" is "Vidéo et audio" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | popup | m or f ("fenêtre popup") | | `browser/browser/preferences/preferences.ftl :: permissions-block-popups2.label` |
| virtual reality | réalité virtuelle | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| address bar, address | barre d’adresse; adresse | f | Never "URL" where the English says address. "Saisissez une adresse" | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label`; `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | moteur de recherche | m | "moteur de recherche par défaut" | `browser/browser/browser.ftl :: search-one-offs-add-engine.aria-label` |
| search | rechercher; recherche | | | `browser/browser/browser.ftl :: navbar-search.title` |
| search suggestions | suggestions de recherche | f pl. | | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| keyword | mot-clé | m | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password, password manager | mot de passe; gestionnaire de mots de passe | m | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| logins (saved) | identifiants | m pl. | Not for Sval's "sign-ins" (section 3) | `browser/browser/preferences/preferences.ftl :: forms-saved-passwords-searchkeywords` |
| sign in, sign out | se connecter, se déconnecter | | | `browser/browser/appmenu.ftl :: appmenu-nova-fxa-sign-in`; `browser/browser/preferences/preferences.ftl :: sync-sign-out2.label` |
| username | nom d’utilisateur | m | | `toolkit/toolkit/global/commonDialog.ftl :: common-dialog-username.value` |
| passkey | clé d’accès | f | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key, PIN | clé de sécurité; code PIN | f; m | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt`, `webauthn-pin-not-set-prompt` |
| sync | synchronisation; synchroniser | f | "Synchroniser maintenant", in progress "Synchronisation…" | `browser/browser/preferences/preferences.ftl :: prefs-sync-now-button-2.label` |
| device | appareil | m | "sur cet appareil", "Gérer les appareils…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | paramètres | m pl. | One setting is "paramètre". Never "options" or "préférences". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site settings | paramètres de site | | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | site | m | "site web" only where "site" alone is unclear | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| page | page | f | "Page vide" for a blank page | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | page d’accueil | f | Sval Home is "Accueil { -brand-short-name }" | `browser/browser/newtab/newtab.ftl :: home-homepage-title.label` |
| link | lien | m | "Copier le lien" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | épingler, désépingler | | Sval's noun is in section 3 | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab`, `fxviewtabrow-unpin-tab` |
| keyboard shortcut | raccourci clavier | m | Always with "clavier": Mozilla's bare "Raccourcis" is the New Tab page's site tiles. | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | barre d’outils | f | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | panneau latéral | m | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | incrustation vidéo | f | "Regarder en mode incrustation vidéo" | `toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-player-title`; `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | mode lecture | m | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | plein écran | m | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | capture d’écran | f | | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | zoom | m | "Zoom avant", "Zoom arrière", "Taille réelle", "Zoom par défaut" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`, `menu-view-full-zoom-actual-size.label` |
| reload | actualiser | | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print, translate | imprimer, traduire | | | `browser/browser/menubar.ftl :: menu-file-print.label`; `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | presse-papiers | m | | `browser/browser/newtab/newtab.ftl :: newtab-widget-lists-menu-copy` |
| folder | dossier | m | "Nouveau dossier", "Afficher dans le dossier" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | séparateur | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | groupe d’onglets | m | Sval's "group" alone is "groupe". "Untitled group" is "Groupe sans nom". | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label`; `browser/browser/tabbrowser.ftl :: tab-group-name-default` |
| split view | vue scindée (Mozilla's) | f | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| inactive tabs | onglets inactifs | | Use "inactif" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | onglets récemment fermés | | | `browser/browser/menubar.ftl :: menu-history-undo-menu.label` |
| mute, unmute | couper le son, réactiver le son | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label`, `tabbrowser-context-unmute-tab.label` |
| play, pause | lire, pause; a download: "Pause", "Reprendre" | | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | navigateur par défaut | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| HTTPS-Only Mode | mode HTTPS uniquement | m | | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| DNS over HTTPS | DNS via HTTPS | m | "Secure DNS" is "DNS sécurisé" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`, `preferences-doh-radio-default.description` |
| malware, deceptive site | logiciel malveillant, site trompeur | | | `browser/browser/downloads.ftl :: downloads-blocked-malware`; `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| Global Privacy Control, Do Not Track | unchanged | | | `browser/browser/preferences/preferences.ftl :: global-privacy-control-search` |
| hardware acceleration | accélération graphique matérielle | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| DRM | DRM | m pl. | | `browser/browser/browserContext.ftl :: main-context-menu-eme-learn-more.label` |
| autoscrolling, smooth scrolling | défilement automatique, défilement doux | m | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary | orthographe, dictionnaire | f, m | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| developer tools, Web Console | outils de développement, console web | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, inspect | code source de la page, inspecter | | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode, troubleshooting information | mode de dépannage, informations de dépannage | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label`; `browser/browser/policies/policies-descriptions.ftl :: policy-BlockAboutSupport2` |
| update | mise à jour | f | "Rechercher des mises à jour" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| feedback | commentaires, avis | | "Send Feedback…" is "Envoyer des commentaires…" | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableFeedbackCommands` |
| your organization | votre organisation | f | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | IA | f | "modèles d’IA", "application d’IA", "agent IA" | `toolkit/toolkit/about/aboutAddons.ftl :: mlmodel-heading` |
| About, Help | À propos de { -brand-short-name }, Aide | | | `browser/browser/appmenu.ftl :: appmenu-about.label`; `browser/browser/menubar.ftl :: menu-help.label` |
| quit, restart | Quitter { -brand-short-name }, Redémarrer { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Oublier ce site… | | "Forget { $site }?" is "Oublier { $site } ?" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage (extension) | Auteur, Version, Dernière mise à jour, Page d’accueil | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | Exécution dans les fenêtres privées | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment (PDF and Markup) | surligner, surlignage; commenter, commentaire | | | `toolkit/toolkit/pdfviewer/viewer.ftl :: pdfjs-editor-highlight-button-label`, `pdfjs-comment-floating-button-label` |
| backup | sauvegarde; sauvegarder | f | | `browser/browser/backupSettings.ftl :: backup-file-path-label`; `browser/browser/places.ftl :: places-cmd-backup.label` |

Mozilla's French keeps a branded feature name in English (Firefox View,
Pocket, Relay) and translates a name that describes what the feature does
("Incrustation vidéo", "Vue scindée", "Onglets conteneurs"). Section 3
follows that pattern.

## 3. Sval's own terms

A kept English name is a masculine French noun, takes a French article
with elision where the sound asks for it, and keeps its English capital and
plural "-s".

| English | French | Gender | How it is used | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | m | "ce Workspace", "le Workspace", "dans tous les Workspaces", "le nom du Workspace". "Untitled Workspace" is "Workspace sans nom". | The product's central name. "Espace de travail" is long in a narrow panel and says "work" about a Workspace named Home. |
| Workspace panel | **panneau Workspace** | m | "masquer le panneau Workspace", "le bord du panneau Workspace". "Panel" alone as a place is "panneau Workspace" too. | "Panneau latéral" is Mozilla's sidebar beside the page. Built like Mozilla's "panneau Vie privée" (`browser/browser/preferences/preferences.ftl`, "Paramètres du panneau Vie privée"). |
| Workspace switcher | sélecteur de Workspace | m | | Sval |
| strip (Workspace strip) | bandeau | m | "afficher sous forme de bandeau". A list row is "ligne". | Sval |
| Peek | Peek | m | "ouvrir dans un Peek", "Nouvelle fenêtre Peek", "Peek privé". `peek-workspace-title` is "le Workspace « { $name } »": the name carries its article, so the Peek messages write "dans { $workspace }". | Brand-like name. "Aperçu" is taken by previews. |
| Quick Peek | Quick Peek | m | "Ouvrir le lien dans un Quick Peek". Never shortened to Peek, never a verb. | Same |
| Launcher | Launcher | m | "ouvrir le Launcher", "dans le Launcher" | Feature name |
| Sval Commands | Commandes { -brand-short-name } | f pl. | A command is "commande" | Descriptive |
| Markup | **Markup** | m | "Créer un Markup", "Quitter Markup", "panneau Markup". The verb "mark up" becomes a phrase with the noun. | Feature name |
| Markup Note, note | note Markup; note | f | "{ $count } notes Markup" | Follows Markup |
| to-do, comment, highlight | tâche, commentaire, surlignage | f, m, m | "Tâches terminées", "Marquer comme terminée", "Rouvrir" | Mozilla's pdf.js words for the last two |
| Text, Element, Page (Markup tools) | Texte, Élément, Page | | | |
| Colorshift | Colorshift | m | "Ce site a un Colorshift", "Aucun Colorshift pour l’instant". "Colorshift this site" is "Colorshift pour ce site…". | Coined name |
| Split | **Split** | m | "Créer un Split…", "Ajouter au Split", "dans le Split", "Séparer le Split". The verb "split" is "scinder". | Short, consistent with the other kept names. Mozilla's own "vue scindée" would lengthen every label. |
| Split View | vue Split | f | "Vue Split : { $titles }" | Follows Split |
| pane | volet | m | "Déplacer le volet vers la gauche", "Échanger les volets" | Sval |
| pin (noun), Pins | **épingle, épingles** | f | "Renommer l’épingle", "Aller à l’épingle { $number }", "Épingle sans nom". Verbs from Mozilla: "épingler", "désépingler". "Pin to This Workspace" is "Épingler à ce Workspace". | The natural noun of Mozilla's verb. The security key's code is "code PIN". |
| pin folder | dossier d’épingles | m | | |
| saved page (of a pin) | page enregistrée | f | "Revenir à la page enregistrée" | |
| Favorites, favorite | **Favoris, favori** | m | "Ajouter aux favoris", "Retirer des favoris", "Gérer les favoris…". Capital as a menu's or section's name only. See section 4. | Mozilla uses "Favoris" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Crosslink Sync | Crosslink Sync | no article | "Activer Crosslink Sync", "avec Crosslink Sync" | Brand name |
| sync (Sval's) | synchronisation; synchroniser | f | "Synchronisation et appareils", "Synchronisation…", "Synchroniser maintenant", "Arrêter la synchronisation" | Mozilla's words |
| sync folder, shared folder | dossier de synchronisation; dossier partagé | m | | |
| sync key | clé de synchronisation | f | | |
| backup key | clé de secours | f | "Saisir la clé de secours" | "Clé de sauvegarde" would read as the key of a backup. |
| backup (of the Workspaces) | sauvegarde | f | "Restaurer depuis une sauvegarde…" | Mozilla's word |
| code (Add a device) | code | m | "code à usage unique" | |
| fingerprint (of the sync key) | empreinte | f | | Mozilla's word for a certificate's |
| Isolated Workspace | Workspace isolé | m | The tag "Isolated" is "Isolé". "Isolate Tab…" is "Isoler l’onglet…", "Stop isolating" is "Ne plus isoler". | |
| shared (Workspace), shared cookie jar | Workspace partagé; stockage de cookies partagé | | | |
| sign-ins | connexions | f pl. | "ses propres connexions", "vos connexions des autres Workspaces". "Signed out" is "Déconnecté". | "Identifiants" is Mozilla's word for saved logins, which Sval doesn't keep. |
| agent | **agent** | m | First mention in a section: "agent IA". "L’agent « { $agent } » souhaite …" | The AI apps' own word |
| agent Workspace | Workspace d’agent | m | | |
| agent access | accès des agents | m | | |
| pair, unpair, paired | associer, dissocier, associé | | "Associer l’agent « { $agent } » à { -brand-short-name } ?" | The usual French for pairing |
| take control, give back, hand over | prendre le contrôle, rendre, confier | | "{ $agent } contrôle ce Workspace", "Rendre le Workspace à { $agent }", "Confier cet onglet à { $agent } ?" | |
| site tools | Outils des sites (the setting), outils du site (one site's) | m pl. | "les outils du site { $site }" | |
| rule, site rule | règle, règle de site | f | | |
| Open pages, Make changes | Ouvrir des pages, Apporter des modifications | | | |
| tailnet | tailnet | m | | Tailscale's word |
| Battery Saver | **Économiseur d’énergie** | m | "Activer l’économiseur d’énergie" | Descriptive, so translated |
| Archive, archived tabs, Never Archive | archiver; Onglets archivés; Ne jamais archiver; "Archives" | | | |
| idle | inactif | | | Mozilla's "Onglets inactifs" |
| sleep, awake (tab) | mettre en veille, en veille; garder éveillé | | "Onglet en veille" | Mozilla's "Décharger" is about:unloads' word, not Sval's |
| Satellite Feed | **flux Satellite** | m | "Nouveau flux Satellite" | "Flux" is the French for a feed; "Satellite" stays as the name |
| feed, post | flux, article | m, m | "Adresse du flux", "Masquer les articles une fois lus" | |
| pull request, merge request, issue | unchanged | f | "une pull request", "une merge request", "une issue" | Service terms |
| Snip | **Snip** as the tool's name, "découper" as the verb | | "Cliquez sur ce que vous voulez découper" | "Couper" is Cut |
| Remove from this site | Retirer de ce site | | | |
| element, removed elements | élément, éléments retirés | m | "règles de retrait" for removal rules. The picker's labels are "Retirer : { $element }" and "Découper : { $element }", with a colon so no article or gender is needed. | |
| Identify as Chrome | Se présenter comme Chrome | | | |
| Copy Clean Address | Copier l’adresse nettoyée | | | |
| tracking parameters | paramètres de pistage | m pl. | | Mozilla's "pistage" |
| Sval Card, card | carte { -brand-short-name } | f | | |
| Zero-G | Zero-G | no article | "Activer Zero-G" | Brand name |
| Link Docking, dock | Link Docking; amarrer | m | | Kept name, French verb |
| Home (Sval Home) | Accueil { -brand-short-name } | m | | Mozilla's "Accueil" (`browser/browser/customkeys.ftl :: customkeys-nav-home`) |
| protections | protections | f pl. | "Protections pour ce site" | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| blocking; No, Balanced, Strict Blocking; Custom | blocage; Aucun blocage, Blocage équilibré, Blocage strict; Personnalisé | m | "Blocking level" is "niveau de blocage" | "Stricte", "Personnalisé" are Mozilla's |
| filter list, My filters | liste de filtres, Mes filtres | | | |
| trusted scriptlets | scriptlets de confiance | m pl. | | uBlock Origin's French |
| allowed domains | domaines autorisés | | | |
| exception | exception | f | | |
| notices | avis | m pl. | | |
| prompt | demande | f | | |
| uploads (an agent's) | envois; envoyer des fichiers | m pl. | | Mozilla writes "envoyer" |
| writes (an agent's requests) | modifications | f pl. | | |
| Resume, Stop (an agent) | Relancer, Arrêter | | | |
| Be polite | Rester poli | | | |
| Hard reload | Actualisation forcée | | | |
| Drafts | Brouillons | m pl. | | |
| share (SMB) | partage | m | | |
| Keychain, keyring, Credential Manager | Trousseau (macOS), trousseau de clés (Linux), Gestionnaire d’identification (Windows) | | | The names the systems show in French |
| release candidate | version candidate | f | | |

## 4. Favorites and Mozilla's "marque-pages"

- Sval's English calls its own bookmarks Favorites, and the French calls
  them **favoris**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **marque-page**:
  "Importer un fichier de marque-pages…".
- The places Firefox built and Sval left alone still say "marque-pages" in
  French. Favoris and marque-pages are the same objects there. Don't
  explain this in the UI.
- A bookmarklet is "bookmarklet" (m).

## 5. Recurring phrases

| English | French | Citation |
|---|---|---|
| on this device / this device | sur cet appareil / cet appareil | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices / another device / every device | vos autres appareils / un autre appareil / chaque appareil | Sval |
| Learn more | En savoir plus | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| Try again | Réessayer | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "… puis réessayez." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Plus tard | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Autoriser / Ne pas autoriser / Ne jamais autoriser | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Always allow / Always deny / Deny / Allow Once | Toujours autoriser / Toujours refuser / Refuser / Autoriser une fois | "Toujours autoriser" in `toolkit/toolkit/global/handlerDialog.ftl :: permission-dialog-remember`; Sval |
| Block / Allowed / Blocked | Bloquer / Autorisé / Bloqué | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Demander / Toujours demander / Demander d’abord | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember | Se souvenir de | `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save / Close | Annuler / OK / Terminé / Enregistrer / Fermer | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`, `bookmark-panel-save-button.label`, `qrcode-close-button.aria-label`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | Fermer | Sval's Dismiss closes a notice |
| Remove | Supprimer; "Retirer" for taking a thing out of a list, a Split, the favorites or a site without deleting it | `browser/browser/preferences/applicationManager.ftl :: app-manager-remove.label`; Sval |
| Delete | Supprimer | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | Effacer | `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Forget | Oublier | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Rename / Change… / Choose… | Ajouter / Modifier / Renommer / Modifier… / Choisir… | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites`; `browser/browser/preferences/preferences.ftl :: choose-button.label` |
| Open / Open in New Tab / New Window / Private Window | Ouvrir / Ouvrir dans un nouvel onglet / une nouvelle fenêtre / une nouvelle fenêtre privée | `browser/browser/places.ftl :: places-open.label`, `places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Open All | Tout ouvrir | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue / Next / Skip | Retour / Continuer / Suivant / Ignorer | `browser/browser/sync.ftl :: sync-setup-verify-continue`; `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Annuler / Rétablir | `browser/browser/customizeMode.ftl :: customize-mode-undo-cmd.label`; `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| "You can't undo …" | "Cette action est irréversible." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied / Select All | Couper / Copier / Coller / Copié / Tout sélectionner | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label`, `text-action-paste.label`; `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label`; `browser/browser/pageInfo.ftl :: menu-select-all.label` |
| Show / Hide | Afficher / Masquer | `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Turn on / Turn off; On / Off | Activer / Désactiver; Activé / Désactivé | `browser/browser/appmenu.ftl :: appmenu-fxa-setup-sync-new`; `browser/browser/preferences/permissions.ftl :: permissions-button-off.label` |
| Default / Custom / None / Yes / No | Par défaut / Personnalisé / Aucun(e) / Oui / Non | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label`, `preferences-contrast-control-custom.label`; `browser/browser/preferences/fonts.ftl :: fonts-minsize-none.label` |
| Always / Never | Toujours / Jamais | Sval |
| Reset / Restore / Restart | Réinitialiser / Restaurer / Redémarrer | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button` |
| Import / Export… / Send | Importer / Exporter… / Envoyer | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-export`; `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… / Syncing… | Chargement… / Synchronisation… | rule 6 |
| this site / every site / all sites | ce site / chaque site / tous les sites | Sval |
| for { $site } / on { $site } | pour { $site } / sur { $site } | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-pin-not-set-prompt` |
| this page | cette page | Sval |
| in private windows | dans les fenêtres privées | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } n’a pas pu …" | rule 7 |
| Check your internet connection | Vérifiez votre connexion Internet | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Une erreur s’est produite. | "une erreur s’est produite" in `toolkit/toolkit/about/aboutAddons.ftl :: release-notes-error` |
| Untitled … | … sans nom (a thing the user names), … sans titre (a page) | `browser/browser/tabbrowser.ftl :: tab-group-name-default`; `browser/browser/pageInfo.ftl :: no-page-title.value` |
| { $count } minutes ago | il y a { $count } minutes | "Dernière visite il y a { $daysAgo } jours" in `browser/browser/browser.ftl` |
| Today / Yesterday | Aujourd’hui / Hier | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | et { $count } de plus | Sval |
| Welcome to { -brand-short-name } | Bienvenue dans { -brand-short-name } | Sval |

**The kind of device.** Write "cet appareil", "un autre appareil", "vos
autres appareils". Never write "ordinateur", "téléphone", "mobile" or
"tablette". A platform's name stays only where the English names something
of the platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for French

### What stays exactly as it is

Message ids, attribute names, variables, selector keys (`[one]`, `[macos]`,
`[allow]`…), term and message references, `PLATFORM()`, literals such as
`{ " " }`, tags such as `<kbd>`, the separators " · " and "›", symbols,
product and service names, technical tokens, file names, hosts, example
addresses and filter syntax. Comments stay in English.

### What is translated though it looks fixed

- **Access keys:** a letter that occurs in the French label, unique within
  its menu, as Mozilla does ("Copier le lien" takes `C`,
  `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link`). Prefer an
  unaccented letter.
- **Search keywords and synonyms:** matched, never shown. Write the French
  words a user would type, in lowercase, with and without accents where
  that differs, and keep the English ones a French user also types ("pdf",
  "url", "dark mode"). Include the kept feature name and its French
  near-synonyms: "workspace, espace de travail", "favoris, marque-pages".
- **Sample content** in first run's pictures: localised freely.
- **Key names** written into a message: "Space" is "Espace", "Esc" is
  "Échap", "Arrow keys" is "touches fléchées".
- **Firefox messages** under `firefox/`: the set `--check` lists for French.
  It holds two files German lacks, because Mozilla's French names Firefox
  or Mozilla there and the English doesn't.

### Plurals

French has the CLDR categories `one` and `other` (and `many`, used only
for millions, which `other` covers). `one` covers 0 and 1, so a `[one]`
variant must read correctly for zero: "{ $count } onglet". Keep every
numeric key the English has (`[0]`, `[1]`…).

    some-tab-count =
        { $count ->
            [one] { $count } onglet
           *[other] { $count } onglets
        }

Adjectives and participles agree with the number and the gender:
"{ $count } onglet fermé" / "{ $count } onglets fermés", "{ $count }
épingle supprimée". A message with two selectors needs each noun to agree
with its own number.

### Gender, elision and inserted variables

A variable's gender and first letter are unknown. Build the sentence so the
variable needs neither agreement nor elision.

- **Put a generic noun in front:** "le Workspace « { $name } »", "le groupe
  « { $name } »", "l’extension { $name }", "l’agent « { $agent } »". A
  user's name for a thing goes in « … » wherever the English quotes it.
- **No "de" or "que" directly before a variable that may start with a
  vowel** where a noun can carry it: "les outils du site { $site }". After
  "sur", "pour", "dans", "avec", "par" a variable stands alone: "sur
  { $site }". Where "de { $site }" can't be avoided it stays unelided, as
  Mozilla writes "Autoriser { $host } à …" and "de { -brand-short-name }".
- **No possessive on a variable:** "{ $agent }'s Workspace" is "le Workspace
  de l’agent { $agent }".
- **A participle that describes a variable** agrees with the noun put in
  front, or the sentence is turned so nothing agrees: "{ $site } est
  bloqué" becomes "Le site { $site } est bloqué".
- **Sentence fragments joined in code** are translated so each fits its
  frame: for "The agent can { $can }." the frame is "L’agent peut
  { $can }." and each fragment is an infinitive phrase.
- **Color names** standing alone take a capital ("Rouge") and inside a
  sentence are lowercase ("rouge").
- **A status word alone** ("Isolated", "Blocked") takes the masculine
  singular unless the noun it describes is known.

### The brand

`{ -brand-short-name }` is "Sval". It takes no article: "{ -brand-short-name }
ne peut pas enregistrer vos modifications", "les paramètres de
{ -brand-short-name }", "Bienvenue dans { -brand-short-name }", "À propos
de { -brand-short-name }". `l10n/fr/brand.ftl` repeats the English values.

### Spaces

Translations are written with U+00A0 before `:` `?` `!` `;` `%` and inside
« », in `.ftl` and `.properties` alike. A time such as
"{ $minutes }:{ $seconds }" and a path such as "https://" take no space.

### Length

French runs about a quarter longer than English. In the Workspace panel's
rows, menu items and the address bar's buttons, prefer the shorter of two
correct wordings and never abbreviate a word to make it fit.
