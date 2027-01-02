# Spanish (Spain) glossary and style sheet

Rules and terms for translating Sval's UI into Spanish as used in Spain
(`es-ES`). Spanish Sval shows Mozilla's Spanish for every Firefox message
Sval left alone, so Sval's own Spanish uses Mozilla's words and register. A
citation is a file under Mozilla's `firefox-l10n/es-ES/` and a message id,
as `file :: id`. "Sval" in a citation column means the term is Sval's choice
and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Spanish keeps the short, direct sentences and
takes Mozilla's formal address.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "usted"**, with "su/sus" and "le". Never "tú", "tu" or "vosotros". Leave the pronoun "usted" out unless the sentence needs it. Mozilla's browser and toolkit files hold " su " 739 times and " tu " 0 times, "Haga clic" 41 times and "Haz clic" 0 times. | "¿Quiere ver sus pestañas de otros dispositivos aquí?" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-noclients`); "Compruebe su conexión a Internet e inténtelo de nuevo." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive**, verb first, no article where it reads well without. | "Cerrar pestaña" (`browser/browser/tabContextMenu.ftl :: close-tab.label`); "Abrir enlace en una pestaña nueva" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Usar aceleración de hardware cuando esté disponible" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a sentence is the "usted" imperative.** | "Active la sincronización de pestañas para ver…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`); "Elija otra carpeta e inténtelo de nuevo." (`browser/browser/backupSettings.ftl :: turn-on-scheduled-backups-error-file-system`); "Pulse la nueva tecla:" (`browser/browser/customkeys.ftl :: customkeys-new-key`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on proper names only. Kept Sval names keep their capital. | "Nueva ventana privada" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Cookies y datos del sitio" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**, an infinitive between "¿" and "?". Don't add "¿Está seguro de que…?" where the English has no "Are you sure". Every question and exclamation opens with "¿" or "¡". | "¿Añadir { $engineName } como buscador?" (`browser/browser/search.ftl :: install-search-engine`); "¿Desactivar copia de seguridad?" (`browser/browser/backupSettings.ftl :: turn-off-scheduled-backups-header`) |
| 6 | **Something in progress is a gerund with "…".** | "Sincronizando…" (`browser/browser/preferences/preferences.ftl :: prefs-syncing-button-2.label`); "Cargando…" (`browser/browser/newtab/newtab.ftl :: newtab-stocks-search-loading`) |
| 7 | **A failure is "{ -brand-short-name } no ha podido …"** where the English has "{ -brand-short-name } couldn't …", and "No se ha podido …" where it names no actor. Recent past is the perfect ("ha bloqueado", "se ha copiado"), as in Spain. | "{ -brand-short-name } no ha podido instalar el buscador de: …" (`browser/browser/search.ftl :: opensearch-error-format-desc`); "Su organización … ha bloqueado esta descarga." (`browser/browser/downloads.ftl :: downloads-unblock-content-analysis-blocked`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it, wherever the English has one. | "Buscar en la página…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`); "Olvidar este sitio web…" (`browser/browser/places.ftl :: places-forget-domain-data.label`) |
| 9 | **Quotation marks are “…”** wherever the English has “…” or "…". Mozilla's es-ES uses “…” in about 200 strings and «…» in one. Inner quotes are ‘…’. | "Seleccione “{ unified-extensions-manage-extensions.label }” para activarlas…" (`browser/browser/unifiedExtensions.ftl :: unified-extensions-empty-content-explain-enable2`); "Escriba “@” seguido de una palabra clave…" (`browser/browser/featureCallout.ftl :: unified-search-engines-callout-subtitle`) |
| 10 | **Keys on Windows and Linux take Mozilla's Spanish names:** Ctrl, Mayús, Alt, Enter, Esc, Supr, Retroceso, Tab, Espacio, Inicio, Fin, Flecha arriba/abajo/izquierda/derecha, joined with "+". macOS symbols (⌘ ⌥ ⌃ ⇧) stay. Most shortcuts reach Sval's messages as a variable, already spelled. "Press" is "Pulse". | "Ctrl+Mayús+1" (`browser/browser/appmenu.ftl :: profiler-popup-capture-shortcut`); `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_SHIFT`, `VK_RETURN`; `toolkit/chrome/global/keys.properties :: VK_DELETE`, `VK_BACK`, `VK_UP` |
| 11 | **No gender marks** ("-x", "-e", "@", "/a"). Prefer a wording with no person noun; otherwise the generic masculine, as Mozilla does ("Bienvenido a …", "¿Está seguro…?"). | "Bienvenido a { -smart-window-brand-name }" (`browser/browser/aiWindow.ftl :: aiwindow-firstrun-title`) |
| 12 | **On and off are "activar/desactivar" for the action and "activado/desactivado" for the state**, agreeing with the noun. A bare switch value is "Activado"/"Desactivado". | "Activar copia de seguridad" (`browser/browser/backupSettings.ftl`); "La sincronización está desactivada" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Desactivado" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 13 | **No "por favor"** unless the English says "please". No exclamation mark unless the English has one. | Sval |
| 14 | **A path through Settings keeps "›"** and Sval's own category names as translated: "Ajustes › Sincronización y dispositivos". A path through another product's menus uses the labels that product shows in Spanish. | Sval |
| 15 | **No space before ":" "?" "!"**, and a colon is followed by lowercase unless a full sentence or a label starts. Percentages are "{ $n } %" only where the English spells a space; otherwise keep the English shape. | Mozilla throughout |

Sval's English style rules that carry over unchanged: name the thing every
time and avoid "este/esta/lo/la" standing in for a device, folder, Workspace
or site; one main idea per sentence; no slogans; no em-dash asides; say what
happens and stop. Spanish has no contractions to carry the light tone, so
keep it with short active sentences, "Puede…" over "Es posible…", "usar"
over "utilizar", and everyday words.

## 2. Firefox terms

Gender: m, f. All citations are in Mozilla's es-ES.

| English | Spanish | Gender, plural | Note | Citation |
|---|---|---|---|---|
| tab | pestaña | f, pestañas | "Nueva pestaña", "Cerrar pestaña", "en una pestaña nueva" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | ventana | f | "Nueva ventana" | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | ventana privada | f | "Nueva ventana privada", "en ventanas privadas". Private browsing is "navegación privada". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label`; `browser/browser/preferences/preferences.ftl :: content-blocking-option-private.label` |
| bookmark | marcador | m, marcadores | For another browser's bookmarks and a bookmarks file. Sval's own are Favoritos (section 4). | `browser/browser/menubar.ftl :: menu-bookmarks-menu.label` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Barra de herramientas de marcadores, Menú Marcadores, Otros marcadores | | Folder names of an imported file | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle`, `BookmarksMenuFolderTitle`, `OtherBookmarksFolderTitle` |
| history | historial | m | "Limpiar el historial reciente…" | `browser/browser/appmenu.ftl :: appmenuitem-history.label`; `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing data | datos de navegación | m pl. | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | descarga; descargar | f | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label` |
| extension, add-on | extensión, complemento | f, m | "Gestionar extensión" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-item-message-manage`; `browser/browser/preferences/preferences.ftl :: sync-engine-addons.label` |
| theme | tema | m | Light "Claro", dark "Oscuro", "Tema del sistema" | `browser/browser/preferences/preferences.ftl :: preferences-web-appearance-choice-dark2.label`; `browser/browser/appExtensionFields.ftl :: extension-default-theme-name-auto` |
| cookie, site data | cookie (f, cookies), datos del sitio | | "Cookies y datos del sitio" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | caché | f | | `browser/browser/sanitize.ftl` |
| tracker | rastreador | m | Tracking is "rastreo". | `browser/browser/preferences/preferences.ftl :: preferences-etp-level-strict.description` |
| fingerprinter | detector de huellas digitales | m | Sval's "fingerprinting" as the technique is "huella digital" ("protección contra la huella digital", "crear una huella digital de…"). A key's or certificate's fingerprint is "huella digital" too. | `browser/browser/protections.ftl :: fingerprinter-tab-title` |
| ad | anuncio | m | | `browser/browser/protections.ftl :: mobile-app-title` |
| permission | permiso | m | | `browser/browser/preferences/preferences.ftl :: permissions-header3.label` |
| camera, microphone, location, notifications | cámara, micrófono, ubicación, notificaciones | | | `permissions-camera2.label`, `permissions-microphone2.label`, `permissions-notification2.label` in `browser/browser/preferences/preferences.ftl` |
| autoplay | reproducción automática | f | Sval's "Video and audio" is "Vídeo y audio" (Spain writes "vídeo"). | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | ventana emergente | f | | `browser/browser/sitePermissions.ftl` |
| virtual reality | realidad virtual | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| address bar | barra de direcciones | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address (URL) | dirección | f | Never "URL" where the English says address. | same |
| search engine | buscador | m | "buscador predeterminado" | `browser/browser/search.ftl :: install-search-engine` |
| search | Buscar; búsqueda | | "sugerencias de búsqueda" | `browser/browser/preferences/preferences.ftl :: search-show-suggestions-private-windows-2.label` |
| keyword | palabra clave | f | | `browser/browser/featureCallout.ftl :: unified-search-engines-callout-subtitle` |
| password | contraseña | f | | `browser/browser/preferences/preferences.ftl :: sync-engine-passwords.label` |
| password manager | gestor de contraseñas | m | For the outside app (1Password, Bitwarden). | `browser/browser/preferences/preferences.ftl` ("El gestor de contraseñas está desactivado") |
| sign in, sign out | iniciar sesión, cerrar sesión | | | `browser/browser/appmenu.ftl :: appmenu-nova-fxa-sign-in`; `browser/browser/preferences/preferences.ftl :: sync-sign-out2.label` |
| username | nombre de usuario | m | | toolkit |
| passkey | clave de acceso | f | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | clave de seguridad | f | Its code is "el PIN". | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-user-presence-prompt` |
| sync | sincronización; sincronizar | f | "Sincronizando…", "Sincronizar ahora" | `browser/browser/preferences/preferences.ftl :: sync-group-label.label`, `prefs-sync-now-button-2.label` |
| device | dispositivo | m | "en este dispositivo", "sus otros dispositivos" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | ajustes | m pl. | One setting is "ajuste". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | sitio (sitio web where a label stands alone) | m | Both English words are "sitio"; "sitio web" only where "sitio" alone would be unclear. | `browser/browser/featureCallout.ftl :: bookmarks-toolbar-callout-1-title`; `browser/browser/places.ftl :: places-forget-domain-data.label` |
| page | página | f | | `browser/browser/menubar.ftl :: menu-edit-find-in-page.label` |
| home | inicio | m | Sval Home is "Inicio de { -brand-short-name }". | Sval |
| link | enlace | m | "Copiar enlace" | `browser/browser/browserContext.ftl :: main-context-menu-copy-link-simple.label` |
| pin (verb), unpin | fijar, soltar | | "Fijar pestaña", "Soltar pestaña". Sval's noun is in section 3. | `browser/browser/tabContextMenu.ftl :: pin-tab.label`, `unpin-tab.label` |
| keyboard shortcut | atajo de teclado; atajo | m | | `browser/browser/customkeys.ftl :: customkeys-reset-all-confirm` |
| toolbar | barra de herramientas | f | | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle` |
| sidebar | barra lateral | f | The sidebar beside the page (History, Markup). Not the Workspace panel. | `browser/browser/featureCallout.ftl :: sidebar-customization-callout-1-subtitle` |
| Picture-in-Picture | Picture-in-Picture | | Unchanged in Mozilla's es-ES. | `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | vista de lectura | f | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | pantalla completa | f | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | captura de pantalla | f | "Hacer captura de pantalla" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | Aumentar, Reducir, Tamaño real; "ampliación" as the noun | | | `browser/browser/menubar.ftl :: menu-view-full-zoom-enlarge.label`; `browser/browser/preferences/preferences.ftl :: preferences-default-zoom-label.label` |
| reload | recargar | | | `browser/browser/tabContextMenu.ftl :: reload-tab.label` |
| clipboard | portapapeles | m | | `browser/browser/screenshots.ftl :: screenshots-notification-link-copied-details` |
| folder, file | carpeta, archivo | f, m | "Nueva carpeta", "Mostrar en carpeta", macOS "Mostrar en Finder" | `browser/browser/editBookmarkOverlay.ftl`; `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | separador | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | grupo de pestañas; grupo | m | "Nuevo grupo" | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view | vista dividida (Mozilla's) | f | Sval's Split is in section 3. | `browser/browser/customkeys.ftl :: customkeys-view-add-split-view` |
| inactive tabs | pestañas inactivas | | Use "inactivo" for Sval's "idle". | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed tabs | pestañas cerradas recientemente; "Reabrir pestaña cerrada" | | | `browser/browser/menubar.ftl :: menu-history-undo-menu.label`; `browser/browser/tabContextMenu.ftl :: tab-context-reopen-closed-tabs.label` |
| mute, unmute | Silenciar pestaña, Restaurar sonido en pestaña | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-mute-tab.label`, `tabbrowser-context-unmute-tab.label` |
| play, pause | Reproducir, Pausar | | | `browser/browser/browserContext.ftl :: main-context-menu-media-play.label` |
| default browser | navegador predeterminado | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | certificado | m | | `browser/browser/preferences/preferences.ftl :: certs-description3.label` |
| HTTPS-Only Mode, DNS over HTTPS | Modo solo-HTTPS, DNS sobre HTTPS | | "Secure DNS" is "DNS seguro". | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label`, `preferences-doh-status-item-off.message` |
| hardware acceleration | aceleración de hardware | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| font | tipografía; "letra" for size | f | | `browser/browser/preferences/fonts.ftl :: fonts-window.title`, `fonts-minsize` |
| developer tools, page source, Inspect | herramientas de desarrollador, código fuente de la página, Inspeccionar | | | `browser/browser/policies/policies-descriptions.ftl :: policy-DisableDeveloperTools`; `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label` |
| Troubleshoot Mode | Modo de resolución de problemas | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label` |
| update, profile | actualización, perfil | f, m | | toolkit |
| feedback | opinión, comentarios | | "Send Feedback…" is "Enviar opinión…" | `browser/browser/aiWindow.ftl :: aiwindow-feedback-modal-title` |
| your organization | su organización | | | `browser/browser/downloads.ftl :: downloads-unblock-content-analysis-blocked` |
| AI | IA | f | "app de IA", "agente de IA" | `browser/browser/featureCallout.ftl :: sidebar-customization-callout-1-subtitle` |
| app | aplicación | f | | `browser/browser/backupSettings.ftl :: backup-file-moz-browser-restore-step-1` |
| quit, restart | Salir de { -brand-short-name }, Reiniciar { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button` |
| Forget About This Site… | Olvidar este sitio web… | | Sval's "Forget this site" is "Olvidar este sitio". | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| highlight, comment (PDF, Markup) | resaltado (verb resaltar), comentario | m | | `toolkit/toolkit/pdfviewer/viewer.ftl` ("Quitar resaltado") |
| backup | copia de seguridad | f | | `browser/browser/backupSettings.ftl :: settings-data-backup-toggle` |

How Mozilla's es-ES treats its own feature names: Firefox View, Pocket,
Relay and Picture-in-Picture stay in English; "Sync" stays in a short
status ("Activar Sync…") and is "sincronización" as the activity; Split View
is translated ("vista dividida"). A name that works as a brand stays
English, and a descriptive one is translated.

## 3. Sval's own terms

A kept English name is a masculine noun with a Spanish article, keeps its
English capital and takes the plural "-s": "el Workspace", "los Workspaces",
"del Workspace", "al Workspace".

| English | Spanish | Gender, plural | Usage | Reason |
|---|---|---|---|---|
| Workspace | **Workspace** | m, Workspaces | "este Workspace", "en todos los Workspaces", "Workspace sin título" | The product's central name. |
| Workspace panel | **panel del Workspace** | m | "ocultar el panel del Workspace", "el borde del panel del Workspace". "Panel" alone as a place is "panel del Workspace" too. | "Barra lateral" is the sidebar beside the page. |
| Workspace switcher | selector de Workspaces | m | | Descriptive. |
| strip | tira (tira de Workspaces) | f | "mostrar como tira" | "Fila" is a list row (a tab, a group, rows of pins). |
| Peek | Peek | m, Peeks | "abrir en un Peek", "Nueva ventana Peek", "Peek privado" | Brand-like. "Vista previa" is taken. |
| Quick Peek | Quick Peek | m, Quick Peeks | "Abrir enlace en un Quick Peek". Never shortened to Peek, never a verb. | Same. |
| Launcher | Launcher | m | "abrir el Launcher", "en el Launcher" | Feature name. |
| Sval Commands | Comandos de { -brand-short-name } | m pl. | "comando" | Descriptive. |
| Markup | Markup | m, no plural | "Crear Markup", "Salir de Markup", "barra lateral de Markup". "Mark up" as a verb becomes a phrase with the noun. | Feature name. |
| Markup Note, note | nota de Markup; nota | f | "{ $count } notas de Markup" | |
| to-do, comment, highlight | tarea, comentario, resaltado | f, m, m | "Tareas completadas", "Marcar como completada", "Reabrir" | |
| Text, Element, Page (Markup tools) | Texto, Elemento, Página | | | |
| Colorshift | Colorshift | m, Colorshifts | "Este sitio tiene un Colorshift". The verb "Colorshift this site" is "Aplicar Colorshift a este sitio". | Coined name. |
| Split | **Split** | m, Splits | "Crear Split…", "Añadir al Split", "en el Split", "Separar Split". The verb "split" is "dividir". | Kept like the other names. Mozilla's own is "vista dividida". |
| Split View | vista Split | f | "Vista Split: { $titles }" | |
| pane | división | f | "Mover división a la izquierda", "Intercambiar divisiones", "Nueva división: elija una página". | "Panel" is the Workspace panel, and a Split can hold more than two pages, so "lado" does not fit. |
| pin (noun), Pins | pin, pines | m | "Renombrar pin", "Ir al pin { $number }", "Pin sin título". Verbs from Mozilla: "fijar", "soltar". "Pin to This Workspace" is "Fijar en este Workspace". | Mozilla has the verbs and no noun. The security key's code is "PIN", all capitals. |
| pin folder | carpeta de pines | f | | |
| saved page (of a pin) | página guardada | f | | |
| Favorites, favorite | **Favoritos, favorito** | m | "Añadir a Favoritos", "Eliminar de Favoritos", "Administrar Favoritos…". Capital when it names the collection or menu. | Section 4. |
| Crosslink Sync | Crosslink Sync | no article | "Activar Crosslink Sync", "con Crosslink Sync" | Brand name. |
| sync folder, shared folder | carpeta de sincronización | f | "The folder your devices share" is "la carpeta que comparten sus dispositivos". | |
| sync key | clave de sincronización | f | | |
| backup key | clave de respaldo | f | "Escriba su clave de respaldo" | Short, and distinct from "copia de seguridad", the daily backup. |
| backup (of the Workspaces) | copia de seguridad | f | "Restaurar desde copia de seguridad…" | Mozilla's. |
| code (Add a device) | código | m | "código de un solo uso" | |
| fingerprint (of the sync key) | huella digital | f | | |
| Isolated Workspace | Workspace aislado | m | Tag "Isolated" is "Aislado". "Isolate Tab…" is "Aislar pestaña…", "Stop isolating" is "Dejar de aislar". | |
| shared (Workspace), shared cookie jar | Workspace compartido; almacén de cookies compartido | | | |
| sign-ins | inicios de sesión | m pl. | "Signed out" is "Sesión cerrada". | Mozilla: "inicios de sesión". |
| agent | agente | m | First mention in a section: "agente de IA". | |
| agent Workspace, agent access | Workspace del agente; acceso de agentes | | | |
| pair, unpair, paired | vincular, desvincular, vinculado | | "¿Vincular el agente “{ $agent }” con { -brand-short-name }?" | Usual Spanish for pairing devices. |
| take control, give back, hand over | tomar el control, devolver, ceder | | "{ $agent } controla este Workspace" | |
| site tools | herramientas del sitio | f pl. | | |
| rule, site rule | regla, regla del sitio | f | | |
| Open pages, Make changes | Abrir páginas, Hacer cambios | | | |
| tailnet | tailnet | f | "en su tailnet" | Tailscale's word. |
| Battery Saver | Ahorro de batería | m | "Activar Ahorro de batería" | Descriptive, translated. |
| Archive, archived tabs, Never Archive | archivar; pestañas archivadas; No archivar nunca; the History menu item "Archive" is "Pestañas archivadas", because "Archivo" is the File menu | | | |
| idle | inactivo | | | Mozilla's "Pestañas inactivas". |
| sleep, awake (tab) | suspender, suspendida; despierta | | "Suspender esta pestaña", "Mantener despierta" | Mozilla's "descargar pestaña" reads as downloading. |
| Satellite Feed | Satellite Feed | m, Satellite Feeds | "Nuevo Satellite Feed" | Kept name. |
| feed, post | canal (RSS), publicación | m, f | "dirección del canal" | |
| pull request, merge request, issue | unchanged | | | Service terms. |
| Snip | Snip as the tool's name; "recortar" as the verb | | "Haga clic en lo que quiera recortar" | |
| Remove from this site | Eliminar de este sitio | | | |
| element, removed elements | elemento, elementos eliminados | m | | |
| Identify as Chrome | Identificarse como Chrome | | | |
| Copy Clean Address | Copiar dirección limpia | | | |
| tracking parameters | parámetros de rastreo | m pl. | | |
| Sval Card, card | tarjeta de { -brand-short-name }; tarjeta | f | | |
| Zero-G | Zero-G | no article | "Activar Zero-G", "Salir de Zero-G" | Brand name. |
| Link Docking, dock | Link Docking; acoplar | m | | Kept name. |
| protections | protecciones | f pl. | | Mozilla: "Panel de protecciones". |
| blocking; No, Balanced, Strict Blocking; Custom | bloqueo; Sin bloqueo, Bloqueo equilibrado, Bloqueo estricto; Personalizado | m | "nivel de bloqueo" | "Estricto", "Personalizado" are Mozilla's. |
| filter list, My filters | lista de filtros, Mis filtros | | | |
| allowed domains, exception | dominios permitidos, excepción | | | Mozilla: "Añadir excepción". |
| notices | avisos | m pl. | | |
| prompt | pregunta | f | | |
| choices (for a site) | ajustes | | | |
| Drafts | Borradores | m pl. | | |
| share (SMB) | recurso compartido | m | | |
| keyring, Keychain, Credential Manager | depósito de claves; Llavero (macOS); Administrador de credenciales (Windows) | | | The names the systems show in Spanish. |
| release candidate | versión candidata | f | | |
| Privacy Pass, Session Link | unchanged | | | Kagi's names. |

## 4. Favorites and Mozilla's "marcadores"

- Sval's English calls its own bookmarks Favorites, and the Spanish calls
  them **Favoritos**, everywhere Sval's files say Favorites or favorite.
  Mozilla already uses "Favoritos" for another browser's favorites
  (`browser/browser/migrationWizard.ftl :: migration-favorites-option-label`).
- Where Sval's English says **bookmark**, it means another browser's
  bookmarks, a bookmarks file or an HTML export. That stays **marcadores**:
  "Marcadores a Favoritos", "Importar archivo de marcadores…".
- The places Firefox built and Sval left alone still say "marcadores".
  Favoritos and marcadores are the same objects there. Don't explain this
  in the UI, and don't write "Favoritos (marcadores)".
- A bookmarklet is "bookmarklet" (m).

## 5. Recurring phrases

| English | Spanish | Citation |
|---|---|---|
| on this device / this device | en este dispositivo / este dispositivo | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| your other devices / another device / every device | sus otros dispositivos / otro dispositivo / todos sus dispositivos | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`; `browser/browser/protections.ftl :: lockwise-header-content-logged-in` |
| Learn more / More information | Saber más / Más información | `browser/browser/unifiedExtensions.ftl :: unified-extensions-mb-quarantined-domain-learn-more` |
| Try again | Reintentar (button); "… e inténtelo de nuevo." (sentence) | `browser/browser/aiWindowContent.ftl :: smartwindow-retry-btn`; `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Ahora no | `browser/browser/permissions.ftl` |
| Allow / Don't Allow / Deny / Block | Permitir / No permitir / Denegar / Bloquear | `toolkit/toolkit/global/extensions.ftl` ("Denegar") |
| Always allow / Always deny / Never allow / Allow once | Permitir siempre / Denegar siempre / No permitir nunca / Permitir una vez | `browser/browser/webProtocolHandler.ftl` ("No permitir nunca") |
| Allowed / Blocked | Permitido / Bloqueado | `browser/browser/siteProtections.ftl` |
| Ask / Always ask / Ask first | Preguntar / Preguntar siempre / Preguntar antes | `browser/browser/preferences/permissions.ftl` |
| Remember | Recordar | Mozilla |
| Cancel / OK / Done / Save / Close | Cancelar / Aceptar / Hecho / Guardar / Cerrar | `browser/browser/migrationWizard.ftl :: migration-done-button-label` |
| Dismiss | Descartar | `browser/browser/fxviewTabList.ftl` |
| Remove / Delete | Eliminar / Eliminar ("Quitar" only for taking a thing off a list it stays alive outside of, when both appear side by side) | Mozilla uses "Eliminar" for both |
| Clear | Limpiar ("Borrar" for data) | `browser/browser/downloads.ftl` ("Limpiar descargas"); `browser/browser/clearDataForSite.ftl :: clear-data-for-site-title` |
| Forget | Olvidar | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| Add / Edit / Rename / Change… | Añadir / Editar / Renombrar / Cambiar… | `toolkit/toolkit/about/aboutProfiles.ftl :: profiles-rename` |
| Choose… | Elegir… (in sentences "Elija…") | `browser/browser/backupSettings.ftl :: turn-on-scheduled-backups-error-file-system` |
| Open / Open in New Tab / New Window / Private Window | Abrir / Abrir en una pestaña nueva / Abrir en una nueva ventana / Abrir en una nueva ventana privada | `browser/browser/places.ftl :: places-open-in-tab.label`, `places-open-in-window.label`, `places-open-in-private-window.label` |
| Open All | Abrir todo | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue / Next / Skip | Atrás / Continuar / Siguiente / Saltar | `browser/browser/migrationWizard.ftl :: migration-manual-password-import-skip-button` |
| Undo / Redo / Cut / Copy / Paste / Copied | Deshacer / Rehacer / Cortar / Copiar / Pegar / Copiado | `toolkit/toolkit/global/textActions.ftl`; `browser/browser/genai.ftl :: genai-shortcut-copy-confirmation` |
| "You can't undo …" | "Esta acción no se puede deshacer." | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning2` |
| Select All | Seleccionar todo | `browser/browser/migrationWizard.ftl :: migration-select-all-option-label` |
| Show / Hide / Show { $count } more | Mostrar / Ocultar / Mostrar { $count } más | `toolkit/toolkit/about/aboutAddons.ftl` |
| Search | Buscar | |
| Turn on / Turn off; On / Off | Activar / Desactivar; Activado / Desactivado | rule 12 |
| Default / Custom / Always / Never / None | Predeterminado / Personalizado / Siempre / Nunca / Ninguno | `browser/browser/preferences/preferences.ftl :: preferences-doh-radio-default.label` |
| Reset / Restore / Restart | Restablecer / Restaurar / Reiniciar | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Import / Export… / Send | Importar / Exportar… / Enviar | |
| Loading… / Syncing… | Cargando… / Sincronizando… | rule 6 |
| this site / every site / all sites / the whole site | este sitio / todos los sitios / todos los sitios / todo el sitio | |
| for { $site } / on { $site } | para { $site } / en { $site } | |
| this page | esta página | |
| in private windows | en ventanas privadas | |
| "{ -brand-short-name } couldn't …" | "{ -brand-short-name } no ha podido …" | rule 7 |
| Check your internet connection | Compruebe su conexión a Internet | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Algo ha salido mal. | `browser/browser/backupSettings.ftl :: backup-error-retry` |
| Untitled … | … sin título | `toolkit/chrome/global/contentAreaCommands.properties :: UntitledSaveFileName` |
| { $count } minutes ago | hace { $count } minutos | `browser/browser/browser.ftl` ("hace { $daysAgo } día") |
| Today / Yesterday | Hoy / Ayer | `browser/browser/sanitize.ftl` |
| and { $count } more | y { $count } más | |
| Welcome to { -brand-short-name } | Bienvenido a { -brand-short-name } | `browser/browser/aiWindow.ftl :: aiwindow-firstrun-title` |
| right-click | haga clic con el botón derecho | `browser/browser/confirmationHints.ftl :: confirmation-hint-pin-tab-description` |

**The kind of device.** Write "este dispositivo", "otro dispositivo", "sus
otros dispositivos". Never "ordenador", "equipo", "móvil", "teléfono" or
"tableta". A platform's name stays only where the English names something
of the platform's own, such as Finder, the Keychain or a key.

## 6. Fluent mechanics for Spanish

- **Unchanged:** message ids, attribute names, variables, selector keys
  (`[one]`, `*[other]`, `[macosx]`, `[allow]`…), term and message
  references, `PLATFORM()`, literals such as `{ " " }`, the `<kbd>` tag,
  separators " · " and "›", symbols, product and service names, technical
  tokens (MCP, JSON, RSS, `about:config`, `sval-mcp`, example hosts and
  codes, filter syntax, token scopes).
- **Access keys:** a letter that occurs in the Spanish label, unique within
  its menu, as Mozilla does. Avoid accented letters and "ñ" where another
  letter is free.
- **Search keywords and synonyms** are matched, never shown: write the
  Spanish words a user would type, lowercase, with and without accents where
  that matters, and keep the English ones a Spanish user also types ("pdf",
  "url", "dark mode", "incognito", the kept feature names).
- **Sample content** in first run's pictures is localised freely.
- **Key names** in a message: "Space" is "Espacio", "Esc" stays, "Arrow
  keys" is "teclas de flecha", "Enter" stays.

### Plurals

Mozilla's es-ES writes two categories, `one` and `other` (260 selectors,
none with `many`). CLDR also lists `many` for Spanish, which matches whole
millions only; Fluent falls back to `*[other]` for it, and no count in Sval
reaches it. Write `[one]` and `*[other]`, and keep every numeric key the
English has. Zero takes `other`.

    some-tab-count =
        { $count ->
            [one] { $count } pestaña
           *[other] { $count } pestañas
        }

Adjectives and participles agree in number and gender: "{ $count } pestaña
cerrada" / "{ $count } pestañas cerradas". A message with two selectors
needs each noun to agree with its own number.

### Gender, articles and inserted variables

A variable's gender is unknown, so build the sentence so it needs none.

- **Put a generic noun in front:** "el Workspace “{ $name }”", "el grupo
  “{ $name }”", "la extensión { $name }", "el agente “{ $agent }”". A
  user's name for a thing goes in “…” wherever the English quotes it.
- **A site, host or app name stands without an article:** "en { $site }",
  "para { $site }", "{ $site } quiere reproducir un vídeo".
- **Possession is "de":** "{ $site }'s tools" is "herramientas de
  { $site }", "{ $agent }'s Workspace" is "Workspace de { $agent }".
  "de" + "el" contracts only with a real article: "del Workspace", never
  before a variable.
- **Participles after a variable** avoid agreement: "Se ha eliminado
  { $name }" over "{ $name } eliminado/a".
- **Fragments joined in code** (`agents-rule-can-*`, the `-first` and
  `-later` pairs, `site-scope-kind-*`): each fragment is an infinitive
  phrase that fits "El agente puede { $can }." and "El agente puede
  { $can }, pero no puede { $cannot }." A `-later` fragment is lowercase.
- **Color names** have two sets in `common.ftl`: standing alone ("Rojo")
  and inside a sentence ("rojo"), masculine, agreeing with "color".
- **"y" becomes "e"** before "i-/hi-", and "o" becomes "u" before "o-/ho-".
  Avoid either next to a variable.

### The brand

`{ -brand-short-name }` is "Sval", with no article: "{ -brand-short-name }
no puede guardar sus cambios", "los ajustes de { -brand-short-name }",
"Acerca de { -brand-short-name }", "Bienvenido a { -brand-short-name }".
`l10n/es-ES/brand.ftl` repeats the English values unchanged.

### Length

Spanish runs about a quarter longer than English. The Workspace panel's
rows, its footer, menu items and the address bar's buttons are narrow.
Prefer the shorter of two correct wordings there, drop the article in
labels ("Cerrar pestaña"), and never abbreviate a word to make it fit.

### Helper programs

The sync helper and the Tailscale helper are "programa auxiliar de
sincronización" and "programa auxiliar de Tailscale". "Asistente" is kept
for an AI assistant.
