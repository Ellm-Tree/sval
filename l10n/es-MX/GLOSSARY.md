# Mexican Spanish glossary and style sheet

Rules and terms for translating Sval's UI into Spanish as used in Mexico
(`es-MX`). Sval in es-MX shows Mozilla's es-MX text for every Firefox message
Sval left alone, so Sval's own Spanish uses Mozilla's words and register. A
citation is a file under Mozilla's `firefox-l10n/es-MX/` and a message id, as
`file :: id`. "Sval" in a citation column means the term is Sval's choice and
Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Spanish keeps the short, direct sentences and
takes Mozilla's informal address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "tú"**, with "tu/tus", "te", "ti". Never "usted", never "vos", never "vosotros". Mozilla's browser and toolkit files hold "tu/tus" about 1,200 times and "usted/su navegador/haga clic" a handful of times, in old strings. | "Revisa tu conexión a internet e inténtalo de nuevo." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`); "Estás compartiendo toda tu pantalla." (`browser/browser/browser.ftl :: sharing-warning-screen`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive**, verb first. No imperative in a label. | "Cerrar pestaña" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Abrir enlace en una pestaña nueva" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Buscar actualizaciones" (`browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label`) |
| 3 | **An instruction in a sentence is the "tú" imperative**: "Haz clic", "Elige", "Revisa", "Intenta". | "Haz clic en “Restaurar tus datos” y selecciona este archivo." (`browser/browser/backupSettings.ftl :: backup-file-moz-browser-restore-step-2-1`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on proper names only. Kept Sval names keep their capitals. | "Nueva ventana privada" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Reabrir la última pestaña cerrada" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Cookies y datos del sitio" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question opens with "¿" and closes with "?"**, and an exclamation with "¡…!". A dialog title that is a question is "¿" plus an infinitive or a "tú" verb. Don't add "¿Seguro que…?" where the English has no "Are you sure". | "¿Permitir que { $host } instale un complemento?" (`browser/browser/addonNotifications.ftl :: xpinstall-prompt-header`); "¿Quieres eliminar otro atajo?" (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-title`) |
| 6 | **Something in progress is the gerund with "…".** | "Sincronizando…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Reiniciando…" (`browser/browser/aboutDialog.ftl :: update-restarting`) |
| 7 | **A failure is "{ -brand-short-name } no pudo …"** where the English has "{ -brand-short-name } couldn't …", and "No se pudo …" where the English names no actor. | "{ -brand-short-name } no pudo instalar el motor de búsqueda de: { $location-url }" (`browser/browser/search.ftl :: opensearch-error-format-desc`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "Buscar en la página…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`); "Editar marcador…" (`browser/browser/places.ftl :: places-edit-bookmark.label`) |
| 9 | **Quotation marks are “…”** wherever the English has “…”. Mozilla's newer es-MX strings use them and never «…». | "Haz clic derecho en esta pestaña y elige “Agregar vista dividida”" (`browser/browser/browser.ftl :: splitview-onboarding-callout-subtitle-1`); "¿Agregar “{ $host }” como una aplicación para los enlaces de { $protocol }?" (`browser/browser/browser.ftl :: protocolhandler-add-handler-message`) |
| 10 | **Keys on Windows and Linux take Mozilla's names:** Ctrl, Mayús., Alt, Enter, Esc, Supr., Insert, Retroceso, Tab, Inicio, Fin, "barra espaciadora", "Flecha arriba/abajo/izquierda/derecha", joined with "+". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. Most shortcuts reach Sval's messages as a variable, already spelled. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_HOME`, `VK_UP`; "Pausa (barra espaciadora)" (`toolkit/toolkit/pictureinpicture/pictureinpicture.ftl :: pictureinpicture-pause-btn.tooltip`) |
| 11 | **Latin American vocabulary:** "computadora" (only where the English names one), "archivo", "video" without accent, "agregar" over "añadir", "hacer clic", "enlace", "celular" never needed. Never "ordenador", "fichero", "vídeo", "pulsar" for click. | "video" 108 times against "vídeo" 6; "agregar" 179 against "añadir" 27; "ordenador" 0 |
| 12 | **No gender marks** ("usuario/a", "usuarix", "@"). Prefer a wording with no person noun: "tú", "cualquier persona que use este dispositivo". | "Cualquier persona que utilice este dispositivo podrá ver las descargas…" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`) |
| 13 | **On and off are "activar/desactivar" for the action and "activado/desactivado" for the state**, agreeing with the noun. Never "prender", "encender", "habilitar" for a user's switch. A bare switch value is "Activado"/"Desactivado". | "Activar Sync…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "La sincronización está desactivada" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Desactivar" (`browser/browser/preferences/permissions.ftl :: permissions-button-off.label`) |
| 14 | **No "por favor"** unless the English says "please". No exclamation marks unless the English has one. | Sval |
| 15 | **A path through Settings keeps "›"** and Sval's category names as translated: "Ajustes › Sincronización y dispositivos". A path through another product's menus uses the labels that product shows in Spanish (see the comments in `export.ftl` and `import.ftl`). | Sval |
| 16 | **No serial comma**: "pestañas, grupos y Splits". A colon is followed by lowercase unless a full quoted sentence follows. | Spanish norm |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "lo/la/este/ese" standing in for a device, folder, Workspace
or site; one main idea per sentence; no slogans; no em-dash asides; say what
happens and stop. Spanish has no contractions beyond "al" and "del", so keep
the light tone with short active sentences, "puedes" over "es posible", and
everyday words: "usar" over "utilizar", "elegir" over "seleccionar" in
running text.

## 2. Firefox terms

Gender: m, f.

| English | Spanish | Gender | Note | Citation |
|---|---|---|---|---|
| tab | pestaña | f | "Nueva pestaña", "Cerrar pestaña" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | ventana | f | "Nueva ventana" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | ventana privada | f | "Nueva ventana privada", "en ventanas privadas". Private Browsing is "Navegación privada". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/browser.ftl :: browser-main-private-suffix-for-content` |
| bookmark | marcador | m | For another browser's bookmarks and a bookmarks file. Sval's own are Favoritos (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| bookmarks file | archivo de marcadores | m | "Importar archivo de marcadores" | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Barra de herramientas de marcadores, Menú Marcadores, Otros marcadores | | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksMenuFolderTitle`, `OtherBookmarksFolderTitle` |
| history | historial | m | "Borrar el historial reciente…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing and download history | historial de navegación y descargas | | | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-browsing-history` |
| browsing data | datos de navegación | m pl. | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | descarga; verb descargar | f | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension | extensión | f | "Eliminar extensión" | `browser/browser/appmenu.ftl :: appmenuitem-extensions.label` |
| add-on | complemento | m | Only where the English says add-on | `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | tema | m | Light is "Claro", dark is "Oscuro". "Dark Mode" is "modo oscuro". | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label` |
| cookie | cookie | f, pl. cookies | "Cookies y datos del sitio" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| site data | datos del sitio | m pl. | | same |
| cache | caché | f | "Archivos y páginas en caché" | `browser/browser/sanitize.ftl :: item-cache.label`; `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| saved form info | información de formularios guardada | | | `browser/browser/sanitize.ftl :: item-formdata-prefs.label` |
| tracker | rastreador | m | Tracking is "rastreo" | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinter, fingerprinting | detector de huellas digitales; fingerprinting as the technique is "huellas digitales": "protección contra huellas digitales" | | A certificate's or key's fingerprint is "huella digital" too. | `browser/browser/preferences/preferences.ftl :: content-blocking-known-fingerprinters-label.label`, `content-blocking-rfp-incompatibility-warning`; `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-fingerprints` |
| ad | anuncio | m | | Mozilla: "anuncios invasivos" in `browser/browser/preferences/preferences.ftl :: preferences-etp-status-header.description` |
| permission | permiso | m | | `browser/browser/preferences/preferences.ftl :: permissions-header3` |
| camera, microphone, location, notifications | cámara, micrófono, ubicación, notificaciones | | | `browser/browser/preferences/preferences.ftl :: permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` |
| autoplay | reproducción automática | f | Sval's "Video and audio" is "Video y audio" | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | ventana emergente | f | | `browser/chrome/browser/sitePermissions.properties :: permission.popup-only.label` |
| virtual reality | realidad virtual | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| storage (a site's) | almacenamiento | m | | `browser/browser/preferences/siteDataSettings.ftl :: site-data-column-storage.label` |
| address bar | barra de direcciones | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.description` |
| address (URL) | dirección | f | Never "URL" where the English says address | `browser/browser/browser.ftl :: urlbar-placeholder.placeholder` |
| search engine | motor de búsqueda | m | "Motor de búsqueda predeterminado" | `browser/browser/browser.ftl :: urlbar-searchmode-default2.title` |
| search | Buscar; noun búsqueda | | "Sugerencias de búsqueda" | `browser/browser/browser.ftl :: navbar-search.title` |
| keyword | palabra clave | f | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password | contraseña | f | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | administrador de contraseñas | m | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled` |
| logins (saved) | inicios de sesión | m pl. | Not for Sval's "sign-ins" (section 3) | `toolkit/chrome/passwordmgr/passwordmgr.properties :: loginsDescriptionAll2` |
| sign in, sign out | iniciar sesión, cerrar sesión | | | `browser/browser/preferences/preferences.ftl :: sync-sign-in.label`; `browser/browser/sync.ftl :: fxa-signout-dialog2-button` |
| username | nombre de usuario | m | | Mozilla's usual |
| passkey | clave de acceso | f | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | clave de seguridad | f | The PIN is "el PIN". | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt`, `webauthn-pin-not-set-prompt` |
| sync | sincronización; verb sincronizar | f | "Sincronizando…", "Sincronizar ahora" | `browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`; `browser/browser/preferences/preferences.ftl :: prefs-sync-now-button-2.label` |
| device | dispositivo | m | "en este dispositivo", "Administrar dispositivos…" | `browser/browser/accounts.ftl :: account-manage-devices` |
| settings | Ajustes | m pl. | One setting is "ajuste". Never "Opciones" or "Preferencias". A site's are "configuración del sitio". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label`; `browser/browser/sanitize.ftl :: item-site-settings.label` |
| site, website | sitio | m | "sitio web" only where "sitio" alone would be unclear | `browser/browser/preferences/permissions.ftl :: permissions-site-name.label` |
| page | página | f | "Página en blanco" | `browser/browser/newtab/newtab.ftl :: home-mode-choice-blank-srd.label` |
| home page | página de inicio | f | Sval Home is "Inicio de { -brand-short-name }". | `browser/browser/preferences/preferences.ftl :: home-homepage-title.label`; `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | enlace | m | "Copiar enlace" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin (verb), unpin | anclar, desanclar | | "Anclar", "Desanclar", "Anclar a la barra de herramientas". Sval's noun is in section 3. | `browser/browser/tabContextMenu.ftl :: tab-context-pin-tab2.label`, `tab-context-unpin-tab2.label`; `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-pin-to-toolbar.label` |
| keyboard shortcut | atajo de teclado | m | | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | barra de herramientas | f | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | barra lateral | f | For the sidebar beside the page (History, Markup). Not for the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| menu, context menu | menú, menú contextual | m | | Mozilla's usual |
| Picture-in-Picture | Picture-in-Picture | | "Ver en Picture-in-Picture" | `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | vista de lectura | f | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | pantalla completa | f | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | captura de pantalla | f | "Hacer captura de pantalla" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | zoom | m | "Aumentar", "Reducir", "Tamaño actual", "Zoom predeterminado" | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`, `menu-view-full-zoom-actual-size.label` |
| reload | Recargar | | | `browser/browser/browserContext.ftl :: main-context-menu-reload-mac.label` |
| print | Imprimir | | | `browser/browser/menubar.ftl :: menu-file-print.label` |
| translate | Traducir | | | `browser/browser/browser.ftl :: quickactions-translate` |
| clipboard | portapapeles | m | | `browser/browser/preferences/preferences.ftl :: addressbar-locbar-clipboard-option.label` |
| folder | carpeta | f | "Nueva carpeta" | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-new-folder-button.label` |
| file | archivo | m | | `browser/browser/backupSettings.ftl :: backup-file-path-label` |
| separator | separador | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | grupo de pestañas | m | Sval's "group" alone is "grupo" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view (Mozilla's) | vista dividida | f | Sval's Split is in section 3 | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| inactive tabs | pestañas inactivas | | Use "inactiva" for Sval's "idle" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | pestañas cerradas recientemente | | "Reopen Last Closed Tab" is "Reabrir la última pestaña cerrada" | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Silenciar pestaña; "Activar sonido de la pestaña" | | Mozilla's "Desilenciar" is not a word Sval repeats. | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label` |
| play, pause | Reproducir, Pausar | | A download: "Pausar", "Reanudar" | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label`; `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | navegador predeterminado | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | certificado | m | | `browser/browser/preferences/preferences.ftl :: certs-description3.description` |
| HTTPS-Only Mode | modo solo HTTPS | m | | `browser/browser/preferences/preferences.ftl :: httpsonly-group` |
| DNS over HTTPS | DNS sobre HTTPS | | "Secure DNS" is "DNS seguro" | `browser/browser/preferences/preferences.ftl :: preferences-doh-status-item-off.message`, `preferences-doh-radio-default.description` |
| proxy | proxy | m | | `browser/browser/preferences/connection.ftl :: connection-proxy-https` |
| deceptive site, malware | sitio fraudulento, malware | | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label`; `browser/browser/safebrowsing/blockedSite.ftl :: safeb-blocked-harmful-page-title` |
| Global Privacy Control, Do Not Track | unchanged | | | `browser/browser/preferences/preferences.ftl :: global-privacy-control-search` |
| hardware acceleration | aceleración de hardware | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | desplazamiento automático, desplazamiento suave | m | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label`, `browsing-use-smooth-scrolling.label` |
| spelling, dictionary | ortografía, diccionario | | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| font | tipo de letra (UI heading "Tipografía") | m | | `browser/browser/preferences/fonts.ftl :: fonts-window.title` |
| language | idioma | m | | Mozilla's usual |
| developer tools, Web Console | herramientas para desarrolladores, Consola web | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | código fuente de la página, Inspeccionar | | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label`, `main-context-menu-inspect.label` |
| Troubleshoot Mode | modo de resolución de problemas | m | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update | actualización | f | "Buscar actualizaciones" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | perfil | m | | Mozilla's usual |
| feedback | comentarios | m pl. | "Enviar comentarios…" | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |
| your organization | tu organización | f | | Mozilla's newer strings |
| AI | IA | f | "app de IA", "asistente de IA", "agente de IA" | Mozilla's usual |
| app | app (f, pl. apps); "aplicación" in a long sentence | | | Mozilla uses both, "app" more |
| General, Help, About | General, Ayuda, Acerca de { -brand-short-name } | | | `browser/browser/menubar.ftl :: menu-help.label`; `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | Salir de { -brand-short-name }, Reiniciar { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Olvidar este sitio… | | "Forget { $site }?" is "¿Olvidar { $site }?" | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | Autor, Versión, Última actualización, Página de inicio | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label`, `addon-detail-last-updated-label`, `addon-detail-homepage-label` |
| run in private windows | Ejecutar en ventanas privadas | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment | resaltado (verb resaltar), comentario (verb comentar) | m | | Mozilla's pdf viewer |

How Mozilla's es-MX treats its own feature names: "Vista de Firefox"
(`-firefoxview-brand-name`) and "Inicio de Firefox"
(`-firefox-home-brand-name`) are translated, "Firefox Suggest", "Pocket",
"Relay", "Sync" as a product and "Picture-in-Picture" stay, and "vista
dividida" and "pestañas con contenedores" are translated. A name that works
as a brand stays English, and a name that describes what the feature does is
translated.

## 3. Sval's own terms

A kept English name keeps its capital, takes a Spanish article and gender,
and forms its plural with "-s". It never takes italics or quotes.

| English | Spanish | Gender, plural | Use | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | m, pl. Workspaces | "este Workspace", "en este Workspace", "del Workspace", "en todos los Workspaces", "el nombre del Workspace". "Untitled Workspace" is "Workspace sin título". | The product's central name. "Espacio de trabajo" is long in a narrow panel and says "work" about a Workspace named Home. |
| Workspace panel | **panel del Workspace** | m | "ocultar el panel del Workspace", "el borde del panel del Workspace". "Panel" alone, as a place for the address bar, is "panel del Workspace" too. | "Barra lateral" is taken by the sidebar beside the page. |
| Workspace switcher | selector de Workspaces | m | | |
| strip (Workspace strip) | tira (tira de Workspaces) | f | "mostrar como tira". A list row (a tab, a group, rows of pins) is "fila". | Keeps it apart from "barra" (toolbars) and "fila" (rows). |
| Peek | Peek | m, pl. Peeks | "abrir en un Peek", "Nueva ventana Peek", "Peek privado" | Brand-like name. "Vista previa" is taken by previews. |
| Quick Peek | Quick Peek | m, pl. Quick Peeks | "Abrir enlace en un Quick Peek". Never shorten to "Peek", never a verb. | Same. |
| Launcher | Launcher | m | "abrir el Launcher", "en el Launcher" | Names the feature in the docs. |
| Sval Commands | Comandos de { -brand-short-name } | m pl. | "comando" for a command | Descriptive. |
| Markup | **Markup** | m, no plural | "Iniciar Markup", "Salir de Markup", "barra lateral de Markup". The verb "mark up" becomes a phrase with the noun. | Feature name. |
| Markup Note, note | nota de Markup; nota | f | "{ $count } notas de Markup" | |
| to-do, comment, highlight | pendiente, comentario, resaltado | m, pl. pendientes | "Pendientes terminados", "Marcar como terminado", "Reabrir" | "Pendiente" is the everyday Mexican word for a to-do. |
| Text, Element, Page (Markup tools) | Texto, Elemento, Página | | | |
| Colorshift | Colorshift | m, pl. Colorshifts | "Este sitio tiene un Colorshift". The verb is "Aplicar Colorshift a este sitio…". Spelled as the English file spells it. | Coined name. |
| Split | **Split** | m, pl. Splits | "Crear Split…", "Agregar al Split", "en el Split", "Separar Split". The verb "split" is "dividir". | Short, and consistent with the other kept names. Mozilla's own feature is "vista dividida". |
| Split View | vista Split | f | "Vista Split: { $titles }" | Follows Split. |
| pane | **sección** ("panel" is the Workspace panel) | f | "Mover sección a la izquierda", "Intercambiar secciones" | |
| pin (noun), Pins | **pin, pines** | m | "Renombrar pin", "Ir al pin { $number }", "Pin sin título". Verbs from Mozilla: "anclar", "desanclar". "Pin to This Workspace" is "Anclar a este Workspace". The security key's code is "PIN", all capitals. | Mozilla has the verbs and no noun. "Pin" is short, Spanish ("pin, pines") and understood. |
| pin folder | carpeta de pines | f | "Nueva carpeta de pines…" | |
| saved page (of a pin) | página guardada | f | "Volver a la página guardada" | |
| Favorites, favorite | **Favoritos, favorito** | m | "Agregar a Favoritos", "Eliminar de Favoritos", "Administrar Favoritos…". Capital when it names the feature or its menu, lowercase for one item: "este favorito". See section 4. | Mirrors the English choice. Mozilla uses "Favoritos" for another browser's favorites (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`). |
| Favorites menu | menú Favoritos | m | | As Mozilla's "Menú Marcadores". |
| Crosslink Sync | Crosslink Sync | no article | "Activar Crosslink Sync", "con Crosslink Sync" | Brand name. |
| sync (Sval's) | sincronización; sincronizar | f | "Sincronización y dispositivos", "Sincronizando…", "Sincronizar ahora", "Dejar de sincronizar". Status: "Sincronizado hace { $count } minutos". | Mozilla's words. |
| sync folder, shared folder | **carpeta de sincronización** | f | "The folder your devices share" is "la carpeta que comparten tus dispositivos". | |
| sync key | clave de sincronización | f | | "clave" as in Mozilla's "clave de acceso". |
| backup key | clave de respaldo | f | | Mozilla: "archivo de respaldo" (`browser/browser/backupSettings.ftl :: backup-file-path-label`). |
| backup (of the Workspaces) | copia de seguridad | f | "Restaurar desde una copia de seguridad…". The verb is "respaldar". | Mozilla's majority noun (`browser/browser/backupSettings.ftl`), and its verb (`browser/browser/places.ftl :: places-cmd-backup.label`). |
| code (Add a device) | código | m | "Código de un solo uso" for One-time code | |
| fingerprint (of the sync key) | huella digital | f | | Mozilla's word for a certificate's. |
| Isolated Workspace | Workspace aislado | m | The tag "Isolated" is "Aislado". "Isolate Tab…" is "Aislar pestaña…", "Stop isolating" is "Dejar de aislar". | |
| shared (Workspace), shared cookie jar | Workspace compartido; almacén de cookies compartido | m | | |
| sign-ins | sesiones (sesiones iniciadas) | f pl. | "sus propias sesiones", "tus sesiones de otros Workspaces". "Signed out" is "Sin sesión". | "Inicios de sesión" is Mozilla's word for saved logins, which Sval doesn't keep. |
| agent | **agente** | m | First mention in a section: "agente de IA". | The word AI apps use in Spanish. |
| agent Workspace | Workspace de agente | m | | |
| agent access | acceso de agentes | m | | |
| pair, unpair, paired | vincular, desvincular, vinculado | | "¿Vincular el agente “{ $agent }” con { -brand-short-name }?" | The usual Spanish for pairing devices. |
| take control, give back, hand over | tomar el control, devolver, entregar | | "{ $agent } controla este Workspace" | |
| site tools | herramientas del sitio | f pl. | "herramientas de { $site }" | |
| rule, site rule | regla, regla del sitio | f | | |
| Open pages, Make changes | Abrir páginas, Hacer cambios | | | |
| tailnet | tailnet | f | "en tu tailnet" | Tailscale's own word. |
| Battery Saver | **Ahorro de batería** | m | "Activar Ahorro de batería" | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | archivar; Pestañas archivadas; Nunca archivar; menu item "Archivo" | | | |
| idle (tab, Peek) | inactivo/inactiva | | | Mozilla's "Pestañas inactivas". |
| sleep, awake (tab) | suspender, pestaña suspendida; "Mantener activa" | | "Suspender pestaña", "Reactivar" | Mozilla's "Descargar" for unload reads as download. |
| Satellite Feed | **Satellite Feed** | m, pl. Satellite Feeds | "Nuevo Satellite Feed" | Kept as a feature name. |
| feed, post | feed, publicación | m; f | "dirección del feed" | |
| pull request, merge request, issue | unchanged | m/f/m | "un pull request", "una merge request", "un issue" | Service terms. |
| Snip | **Snip** as the tool's name, "recortar" as the verb | | "Snip…", "Haz clic en lo que quieras recortar" | "Cortar" is Cut. |
| Remove from this site | Eliminar de este sitio | | | |
| element, removed elements | elemento, Elementos eliminados | m | "reglas de eliminación" for removal rules | |
| Identify as Chrome | Identificarse como Chrome | | | |
| Copy Clean Address | Copiar dirección limpia | | "Dirección limpia copiada" | |
| tracking parameters | parámetros de rastreo | m pl. | | |
| Sval Card, card | tarjeta de { -brand-short-name } | f | | |
| Your devices, This device's name | Tus dispositivos, Nombre de este dispositivo | | | |
| Zero-G | Zero-G | no article | "Activar Zero-G", "Salir de Zero-G" | Brand name. |
| Link Docking, dock | Link Docking; "enviar" the links to a Workspace | m | | Kept name, plain verb. |
| Home (Sval Home) | Inicio de { -brand-short-name } | m | | Mozilla's "Inicio de Firefox". |
| protections | protecciones | f pl. | "Protecciones para este sitio" | Mozilla: "Protecciones más fuertes". |
| blocking; No, Balanced, Strict Blocking; Custom | bloqueo; Sin bloqueo, Bloqueo equilibrado, Bloqueo estricto; Personalizado | m | "Blocking level" is "Nivel de bloqueo" | |
| filter list, My filters | lista de filtros, Mis filtros | f | | |
| trusted scriptlets | scriptlets de confianza | m pl. | | |
| allowed domains | Dominios permitidos | m pl. | | |
| fingerprinting exception | excepción de huellas digitales | f | | |
| notices | avisos | m pl. | | |
| prompt | pregunta; verb preguntar | f | | |
| choices (for a site) | ajustes (para un sitio) | | | |
| Drafts | Borradores | m pl. | | |
| share (SMB) | recurso compartido | m | | Windows' Spanish term. |
| keyring, Keychain, Credential Manager | llavero (macOS "Llavero", GNOME "depósito de claves"), Administrador de credenciales (Windows) | | | The names each system shows in Spanish. |
| release candidate | versión candidata | f | | |
| Privacy Pass, Session Link | unchanged | | | Kagi's names. |

## 4. Favorites and Mozilla's "marcadores"

- Sval's English calls its own bookmarks Favorites, and the Spanish calls
  them **Favoritos**, everywhere Sval's files say Favorites or favorite.
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **marcadores**:
  "Marcadores a Favoritos", "Importar archivo de marcadores…".
- The places Firefox built and Sval left alone still say "marcadores", as
  they say "Bookmarks" in English. Favoritos and marcadores are the same
  objects there. Don't explain this in the UI, and don't write "Favoritos
  (marcadores)".
- A bookmarklet is "bookmarklet" (m).

## 5. Recurring phrases

| English | Spanish | Citation |
|---|---|---|
| on this device / this device | en este dispositivo / este dispositivo | `browser/browser/downloads.ftl :: downloads-private-browsing-message` |
| your other devices / another device / every device | tus otros dispositivos / otro dispositivo / todos tus dispositivos | Sval |
| Learn more / More information | Más información | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more2` |
| Try again | Intentar de nuevo | `browser/browser/translations.ftl :: select-translations-panel-try-again-button.label` |
| "…, then try again." | "… e inténtalo de nuevo." | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Ahora no | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow | Permitir / No permitir / Nunca permitir | `browser/browser/preferences/permissions.ftl :: permissions-allow.label`; `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label`, `xpinstall-prompt-never-allow.label` |
| Deny / Always allow / Always deny / Allow Once | Denegar / Permitir siempre / Denegar siempre / Permitir una vez | Sval |
| Block / Allowed / Blocked | Bloquear / Permitido / Bloqueado | `browser/browser/preferences/permissions.ftl :: permissions-block.label`; `browser/chrome/browser/sitePermissions.properties :: state.current.allowed`, `state.current.blocked` |
| Ask / Always ask / Ask first | Preguntar / Preguntar siempre / Preguntar primero | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember | Recordar | `browser/browser/webrtcIndicator.ftl :: webrtc-remember-allow-checkbox` |
| Cancel / OK / Done / Save / Close | Cancelar / Aceptar / Listo / Guardar / Cerrar | `browser/browser/browser.ftl :: bookmark-panel-cancel.label`, `bookmark-panel-save-button.label`; `toolkit/chrome/global/dialog.properties :: button-accept`; `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | Descartar | `browser/browser/firefoxView.ftl :: fx-view-discoverability-secondary-button-label` |
| Remove | Eliminar; "Quitar" when the thing is only taken out of a set and stays elsewhere | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-remove-extension.label` |
| Delete | Eliminar | `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| Clear | Borrar ("Limpiar" for a list or a field) | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Forget | Olvidar | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add | Agregar | `browser/browser/addonNotifications.ftl :: addon-install-accept-button.label` |
| Edit / Rename / Change… | Editar / Renombrar / Cambiar… | `browser/browser/newtab/newtab.ftl :: newtab-menu-edit-topsites` |
| Choose… | Elegir… | Mozilla uses "Elegir" and "Seleccionar" equally |
| Open / Open in New Tab / New Window / Private Window | Abrir / Abrir en una pestaña nueva / Abrir en una ventana nueva / Abrir en una ventana privada nueva | `browser/browser/places.ftl :: places-open.label`, `places-open-in-window.label` |
| Back / Continue / Next / Skip | Atrás / Continuar / Siguiente / Saltar | `browser/browser/customkeys.ftl :: customkeys-nav-back`; `browser/browser/sync.ftl :: sync-setup-verify-continue`; `toolkit/toolkit/global/wizard.ftl :: wizard-linux-button-next.label`; `browser/browser/newtab/newtab.ftl :: newtab-sports-widget-skip` |
| Undo / Redo | Deshacer / Rehacer | `browser/browser/customizeMode.ftl :: customize-mode-undo-cmd.label`; `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| "You can't undo …" | "Esta acción no se puede deshacer." / "No puedes deshacer …" | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | Cortar / Copiar / Pegar / Copiado | `browser/browser/translations.ftl :: select-translations-panel-copy-button-copied.label` |
| Select All | Seleccionar todo | `browser/browser/pageInfo.ftl :: menu-select-all.label` |
| Show / Hide | Mostrar / Ocultar | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-showmore.label`; `browser/browser/browser.ftl :: full-screen-autohide.label` |
| Turn on / Turn off | Activar / Desactivar | rule 13 |
| On / Off (a value) | Activado / Desactivado | rule 13 |
| Default / Custom / Always / Never / None | Predeterminado / Personalizado / Siempre / Nunca / Ninguno | `browser/browser/preferences/preferences.ftl :: preferences-contrast-control-custom.label` |
| Yes / No | Sí / No | `browser/browser/extensionsUI.ftl :: webext-default-search-yes.label` |
| Reset / Restore / Restart | Restablecer / Restaurar / Reiniciar | `browser/browser/customkeys.ftl :: customkeys-reset`; `browser/browser/aboutTabCrashed.ftl :: crashed-restore-tab-button` |
| Import / Export… / Send | Importar / Exportar… / Enviar | `browser/browser/contentCrash.ftl :: pending-crash-reports-send.label` |
| Loading… / Syncing… | Cargando… / Sincronizando… | `browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label` |
| Show in Folder / New Folder / Sort by Name | Mostrar en carpeta / Nueva carpeta / Ordenar por nombre | `browser/browser/places.ftl :: places-view-sortby-name.label` |
| this site / on every site / all sites | este sitio / en todos los sitios / todos los sitios | Sval |
| this page / in private windows | esta página / en ventanas privadas | `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| Check your internet connection | Revisa tu conexión a internet | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Algo salió mal. ("Hubo un problema con …" with an object) | `browser/browser/backupSettings.ftl :: backup-error-file-system` |
| Untitled … | … sin título | `toolkit/chrome/places/places.properties :: places-no-title` style: "(sin título)" |
| { $count } minutes ago | hace { $count } minutos | "hace { $daysAgo } días" in Mozilla's browser files |
| Today / Yesterday | Hoy / Ayer | `browser/browser/browser.ftl :: urlbar-result-dates-today` |
| and { $count } more | y { $count } más | Sval |
| Welcome to { -brand-short-name } | Te damos la bienvenida a { -brand-short-name } | Sval, gender-neutral |
| Send Feedback… | Enviar comentarios… | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label` |

**The kind of device.** Write "este dispositivo", "otro dispositivo", "tus
otros dispositivos". Never write "computadora", "celular", "teléfono" or
"tableta" unless the English names one specific thing of a platform, such as
Finder on a Mac.

## 6. Fluent mechanics for Spanish

### What stays exactly as it is

Message ids, attribute names, variables `{ $name }`, selector keys (`[one]`,
`*[other]`, `[0]`, `[macos]`, `[allow]`…), terms and message references
(`{ -brand-short-name }`), functions (`PLATFORM()`), literals (`{ " " }`),
markup (`<kbd>{ $key }</kbd>`), the separators " · " and "›", symbols (⋮ ⋯ ☰
⌘ ⌥), product, company and service names, and technical tokens (MCP, JSON,
HTML, RSS, SMB, DNS, `about:config`, `sval-mcp`, hosts, example addresses,
filter syntax, token scopes). Comments stay in English.

### What is translated though it looks fixed

- **Access keys**: a letter that occurs in the Spanish label, unique within
  its menu, as Mozilla's es-MX does ("Nueva pestaña" has "t").
- **Search keywords** (`…-keywords`, `…-synonyms`): matched, never shown.
  Write the Spanish words a user would type, in lowercase, with and without
  accents where a user might skip them, and keep the English ones a Mexican
  user also types ("pdf", "url", "tab", "dark mode", "incognito").
- **Sample content** in first run's pictures: localised freely, as the
  comments say.
- **Key names** in a message: "Space" is "barra espaciadora", "Esc" stays,
  "Arrow keys" is "teclas de flecha", "Enter" stays.

### Plurals

Mozilla's es-MX uses two categories, `one` and `other`. Zero takes `other`,
and so do the large numbers CLDR calls `many`, through the default variant.

    some-tab-count =
        { $count ->
            [one] { $count } pestaña
           *[other] { $count } pestañas
        }

Keep every numeric key the English has. Adjectives and participles agree in
number and gender with their noun: "{ $count } pestaña cerrada" / "{ $count }
pestañas cerradas". A message with two selectors needs each noun to agree
with its own number.

### Gender, agreement and inserted variables

A variable's gender is unknown, so build the sentence so that nothing agrees
with the variable.

- **Put a generic noun in front** and agree with the noun: "el Workspace
  “{ $name }”", "el grupo “{ $name }”", "la extensión { $name }", "el agente
  “{ $agent }”". A user's name for a Workspace, group, pin or folder goes in
  “…” wherever the English quotes it.
- **A site, a host or an app name stands without an article**: "en
  { $site }", "para { $site }", "de { $site }", "{ $site } quiere …".
- **Possessives turn into "de"**: "{ $site }'s tools" is "herramientas de
  { $site }", "{ $agent }'s Workspace" is "Workspace de { $agent }".
- **"{ $name } Workspace"** (`peek-workspace-title`) becomes "Workspace
  { $name }", with no article, because the result also stands alone in
  lists. Sentences that take it as `$workspace` read "en { $workspace }",
  "de { $workspace }". Sval leaves a name that ends in "Workspace" as it
  is, so the first Workspace's default name is "Mi Workspace"
  (`first-run-workspace-name`): "Workspace predeterminado" would show as
  "Workspace Workspace predeterminado".
- **Pronouns that would need the variable's gender are replaced by the
  noun.**
- **Sentence fragments joined in code** (`agents-rule-can-*`, the `-first`
  and `-later` pairs, `site-scope-kind-*`): each fragment is written to fit
  its frame. For "The agent can { $can }." the frame is "El agente puede
  { $can }." and each fragment is an infinitive phrase. A `-first` and
  `-later` pair differs by the capital letter only.
- **Color names** have two sets in `common.ftl`: standing alone ("Rojo") and
  inside a sentence ("rojo"). Inside a sentence they follow a masculine
  noun ("color rojo") so they need no agreement.
- **A status word that describes a variable** takes the masculine singular:
  "Aislado", "Bloqueado", unless the noun is named in the message.
- **"y" becomes "e"** before a word that starts with "i" or "hi", and "o"
  becomes "u" before "o" or "ho". Before a variable, keep "y" and "o".

### The brand

`{ -brand-short-name }` is "Sval". It takes no article: "{ -brand-short-name }
no pudo guardar tus cambios", "los Ajustes de { -brand-short-name }",
"Acerca de { -brand-short-name }". `l10n/es-MX/brand.ftl` repeats the English
values unchanged.

### Length

Spanish runs about a quarter longer than English. The Workspace panel's
rows, the footer's sync status, menu items and the address bar's buttons are
narrow. Prefer the shorter of two correct wordings there, drop the article
in labels ("Cerrar pestaña"), and never abbreviate a word to make it fit.
