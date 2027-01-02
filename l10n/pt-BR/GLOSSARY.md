# Brazilian Portuguese glossary and style sheet

Rules and terms for translating Sval's UI into Brazilian Portuguese
(`pt-BR`). Sval in Portuguese shows Mozilla's text for every Firefox message
Sval left alone, so Sval's own Portuguese uses Mozilla's words and register.
A citation is a file under Mozilla's `firefox-l10n/pt-BR/` and a message id,
as `file :: id`. "Sval" in a citation column means the term is Sval's choice
and Mozilla has none.

## 1. Register and style

The English reads like a person explaining the feature to a friend
(`docs/writing-style.md`). The Portuguese keeps the short, direct sentences.

| # | Rule | Mozilla's examples |
|---|---|---|
| 1 | **Address the user as "você"**, with "seu/sua" and third-person verbs. Never "tu", never "o senhor". Mozilla's browser and toolkit files hold "você" about 650 times. Drop the pronoun where the verb is enough. | "Você está desconectado" (`browser/browser/accounts.ftl :: fxa-menu-signed-out-description`); "Verifique sua conexão com a internet e tente novamente." (`browser/browser/translations.ftl :: translations-panel-error-load-languages-hint`) |
| 2 | **A button, menu item, checkbox or tooltip that names an action is an infinitive**, verb first, no article before the object. | "Fechar aba" (`browser/browser/fxviewTabList.ftl :: fxviewtabrow-close-tab`); "Abrir link em nova aba" (`browser/browser/browserContext.ftl :: main-context-menu-open-link-new-tab.label`); "Usar aceleração de hardware quando disponível" (`browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label`) |
| 3 | **An instruction in a sentence is the "você" imperative** (third person): "Clique", "Escolha", "Verifique", "Tente". | "Ative a sincronização de abas para ver uma lista de abas de seus outros dispositivos." (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing`) |
| 4 | **Sentence case everywhere.** English Title Case becomes a capital on the first word and on proper names only. | "Nova janela privativa" (`browser/browser/menubar.ftl :: menu-file-new-private-window.label`); "Reabrir última aba fechada" (`browser/browser/customkeys.ftl :: customkeys-history-reopen-tab`); "Cookies e dados de sites" (`browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label`) |
| 5 | **A question in a dialog title stays a question**, as an infinitive with "?" or a full question. "Tem certeza que quer …?" only where the English has "Are you sure". | "Desconectar?" (`browser/browser/sync.ftl :: sync-disconnect-dialog-title2`); "Tem certeza que quer abrir este arquivo?" (`browser/browser/downloads.ftl :: downloads-unblock-header-open`) |
| 6 | **Something in progress is a gerund with "…".** | "Sincronizando…" (`browser/browser/sync.ftl :: fxa-toolbar-sync-syncing2`); "Reiniciando…" (`browser/browser/aboutDialog.ftl :: update-restarting`); "Carregando…" (`browser/browser/newtab/newtab.ftl :: newtab-stocks-search-loading`) |
| 7 | **A failure is "Não foi possível …"**, or "O { -brand-short-name } não conseguiu …" where the English has "{ -brand-short-name } couldn't …". | "Não foi possível importar." (`security/manager/security/nsserrors.ftl :: sec-error-pkcs12-decoding-pfx`); "O { -brand-short-name } não pôde instalar o mecanismo de pesquisa …" (`browser/browser/search.ftl :: opensearch-error-duplicate-desc`) |
| 8 | **The ellipsis is the single character "…"**, with no space before it. | "Imprimir…" (`browser/browser/menubar.ftl :: menu-file-print.label`); "Procurar na página…" (`browser/browser/menubar.ftl :: menu-edit-find-in-page.label`) |
| 9 | **Quotation marks are “…”**, as in Mozilla's newer strings. Inner quotes are ‘…’. | "Esta tecla já está sendo usada por “{ $conflict }”." (`browser/browser/customkeys.ftl :: customkeys-conflict-confirm-body`) |
| 10 | **Keys keep the names on Brazilian keyboards as Mozilla writes them:** Ctrl, Shift, Alt, Enter, Esc, Del, Backspace, Tab, Home, "Seta para cima", joined with "+". Space is "Espaço", the arrow keys are "teclas de seta". macOS symbols stay. | `toolkit/chrome/global-platform/win/platformKeys.properties :: VK_CONTROL`, `VK_SHIFT`; `toolkit/chrome/global/keys.properties :: VK_UP`, `VK_DELETE` |
| 11 | **On and off are "ativar/desativar" for the action and "ativado/desativado" for the state**, agreeing with the noun. | "Ativar sincronização…" (`browser/browser/appmenu.ftl :: appmenu-remote-tabs-turn-on-sync.label`); "Sincronização desativada" (`browser/browser/appmenu.ftl :: appmenuitem-fxa-sync-off-title`); "Desativado" (`browser/browser/preferences/preferences.ftl :: preferences-contrast-control-off.label`) |
| 12 | **No "por favor"** unless the English says "please". No exclamation mark unless the English has one. | |
| 13 | **No gender marks** ("todxs", "usuário(a)"). Prefer a wording with no person noun: "você", "qualquer um que use este dispositivo". | "Qualquer um que use este dispositivo pode ver arquivos baixados …" (`browser/browser/downloads.ftl :: downloads-private-browsing-message`) |
| 14 | **A path through Settings keeps "›"** and Sval's category names as translated: "Configurações › Sincronização e dispositivos". A path through another product's menus uses the labels that product shows in Portuguese. | Sval |
| 15 | **"Want" is "quer"**, never "deseja": "{ $site } quer …", "Tem certeza que quer …". | `browser/browser/downloads.ftl :: downloads-unblock-header-unblock` |

Sval's English rules that carry over: name the thing every time, one main
idea per sentence, no slogans, no dash asides, say what happens and stop.
Portuguese has no contractions of the English kind; keep the light tone with
short active sentences, "você pode" over "é possível", "usar" over
"utilizar", "para" over "a fim de".

## 2. Firefox terms

| English | Portuguese | Gender | Note | Citation |
|---|---|---|---|---|
| tab | aba | f | "Nova aba", "Fechar aba", "Abas abertas" | `browser/browser/menubar.ftl :: menu-file-new-tab.label` |
| window | janela | f | | `browser/browser/menubar.ftl :: menu-file-new-window.label` |
| private window | janela privativa | f | Never "privada" or "anônima". Private Browsing is "navegação privativa". | `browser/browser/menubar.ftl :: menu-file-new-private-window.label` |
| bookmark | favorito | m | Mozilla's word for bookmarks is Sval's word for Favorites (section 4). | `browser/browser/browser.ftl :: library-bookmarks-menu.label` |
| bookmarks file | arquivo de favoritos | m | | `browser/browser/placesPrompts.ftl :: places-bookmarks-import` |
| Bookmarks Toolbar, Bookmarks Menu, Other Bookmarks | Barra de favoritos, Menu de favoritos, Outros favoritos | | | `toolkit/chrome/places/places.properties :: BookmarksToolbarFolderTitle` |
| history | histórico | m | "Limpar histórico recente…" | `browser/browser/menubar.ftl :: menu-history-clear-recent-history.label` |
| browsing data | dados de navegação | m pl. | | `browser/browser/preferences/preferences.ftl :: sitedata-clear2.label` |
| download | download (noun), baixar (verb), arquivo baixado | m | | `browser/browser/appmenu.ftl :: appmenuitem-downloads.label`; `browser/browser/downloads.ftl :: downloads-cmd-delete-file.label` |
| extension | extensão | f | "Gerenciar extensão", "Remover extensão" | `browser/browser/unifiedExtensions.ftl :: unified-extensions-context-menu-manage-extension.label` |
| theme | tema | m | Light "Claro", dark "Escuro" | `toolkit/toolkit/about/aboutAddons.ftl :: addon-category-theme`; `browser/browser/profiles.ftl :: theme-picker-mode-dark` |
| cookie, site data | cookie, dados de sites | m | "Cookies e dados de sites" | `browser/browser/preferences/preferences.ftl :: cookies-site-data-group.label` |
| cache | cache | m | "Arquivos e páginas armazenados em cache" | `browser/browser/clearDataForSite.ftl :: clear-data-for-site-cache` |
| tracker | rastreador | m | Tracking is "rastreamento". | `browser/browser/newtab/newtab.ftl :: newtab-privacy-trackers-blocked-today` |
| fingerprinter, fingerprinting | fingerprinter, fingerprinting | m | Mozilla keeps "fingerprinters". "Fingerprinting protection" is "proteção contra fingerprinting". A key's fingerprint is "impressão digital". | `browser/browser/protections.ftl :: fingerprinter-tab-title` |
| ad | anúncio | m | | `browser/browser/protections.ftl :: cookie-tab-content` |
| permission | permissão | f | | `browser/browser/preferences/preferences.ftl :: permissions-header3.description` |
| camera, microphone, location, notifications | câmera, microfone, localização, notificações | | | `browser/browser/preferences/preferences.ftl :: permissions-notification2.label` |
| autoplay | reprodução automática | f | | `browser/browser/preferences/preferences.ftl :: permissions-autoplay2.label` |
| pop-up | pop-up | m | | |
| virtual reality | realidade virtual | f | | `browser/browser/preferences/preferences.ftl :: permissions-xr2.label` |
| address bar | barra de endereços | f | | `browser/browser/preferences/preferences.ftl :: addressbar-header-1.label` |
| address | endereço | m | Never "URL" where the English says address. | `browser/browser/browser.ftl :: urlbar-placeholder-keyword-disabled.placeholder` |
| search engine | mecanismo de pesquisa | m | | `browser/browser/search.ftl :: opensearch-error-duplicate-desc` |
| search | pesquisar, pesquisa | | "Procurar na página" for find in page | `browser/browser/browser.ftl :: navbar-search.title` |
| keyword | palavra-chave | f | | `browser/browser/editBookmarkOverlay.ftl :: bookmark-overlay-keyword-caption-label-2` |
| password | senha | f | | `browser/browser/appmenu.ftl :: appmenuitem-passwords.label` |
| password manager | gerenciador de senhas | m | | `browser/browser/policies/policies-descriptions.ftl :: policy-PasswordManagerEnabled2` |
| sign in, sign out | entrar, sair; state "conectado", "desconectado" | | "Entrar", "Você está desconectado" | `browser/browser/appmenu.ftl :: appmenu-fxa-signed-in-label`; `browser/browser/accounts.ftl :: fxa-menu-signed-out-description` |
| username | nome de usuário | m | | |
| passkey | chave de acesso | f | | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-a-passkey-label` |
| security key | chave de segurança | f | The code is "PIN". | `toolkit/toolkit/webauthnDialog.ftl :: webauthn-register-direct-prompt` |
| sync | sincronização; sincronizar | f | "Sincronizando…", "Sincronizar agora" | `browser/browser/preferences/preferences.ftl :: prefs-sync-now-button-2.label` |
| device | dispositivo | m | "neste dispositivo" | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.tooltiptext` |
| settings | configurações | f pl. | One setting is "configuração". | `browser/browser/appmenu.ftl :: appmenuitem-settings.label` |
| site, website | site | m | | `browser/browser/sanitize.ftl :: item-site-settings.label` |
| page, home page | página, página inicial | f | Sval Home is "Página inicial do { -brand-short-name }". | `toolkit/toolkit/branding/brandings.ftl :: -firefox-home-brand-name` |
| link | link | m | "Copiar link" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-copy-link` |
| pin, unpin (verb) | fixar, desafixar | | "Fixar aba", "Fixar na barra de ferramentas" | `browser/browser/fxviewTabList.ftl :: fxviewtabrow-pin-tab` |
| keyboard shortcut | atalho de teclado | m | "atalho" alone once the context is keys | `browser/browser/customkeys.ftl :: customkeys-title` |
| toolbar | barra de ferramentas | f | | `browser/browser/customizeMode.ftl :: customize-mode-toolbars.label` |
| sidebar | painel lateral | m | The sidebar beside the page. Not the Workspace panel. | `browser/browser/menubar.ftl :: menu-view-sidebar.label` |
| Picture-in-Picture | picture-in-picture | m | | `browser/browser/browserContext.ftl :: main-context-menu-media-watch-pip.label` |
| Reader View | modo de leitura | m | | `browser/browser/menubar.ftl :: menu-view-enter-readerview.label` |
| full screen | tela inteira | f | | `browser/browser/menubar.ftl :: menu-view-full-screen.label` |
| screenshot | captura de tela | f | "Capturar tela" | `browser/browser/browserContext.ftl :: main-context-menu-take-screenshot.label` |
| zoom | zoom; Ampliar, Reduzir | m | | `browser/browser/browser.ftl :: toolbar-button-zoom-reset-tooltip` |
| reload, print, translate | Recarregar, Imprimir, Traduzir | | | `browser/browser/customkeys.ftl :: customkeys-nav-reload` |
| clipboard | área de transferência | f | | |
| folder | pasta | f | "Nova pasta", "Mostrar na pasta" | `browser/browser/places.ftl :: places-show-in-folder.label` |
| separator | separador | m | | `browser/browser/places.ftl :: places-add-separator.label` |
| tab group | grupo de abas | m | Sval's "group" alone is "grupo". | `browser/browser/appmenu.ftl :: appmenuitem-tab-groups.label` |
| split view | exibição dividida (Mozilla's) | f | Sval's Split is in section 3. | `browser/browser/browserContext.ftl :: main-context-menu-open-link-split-view.label` |
| inactive tabs | abas inativas | | Use "inativa" for Sval's "idle". | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-show-inactive-tabs.label` |
| recently closed, reopen | abas fechadas recentemente, "Reabrir última aba fechada" | | | `browser/browser/customkeys.ftl :: customkeys-history-reopen-tab` |
| mute, unmute | Silenciar aba, Ativar som da aba | | | `browser/browser/tabbrowser.ftl :: tabbrowser-context-unmute-tab.label` |
| play, pause, resume | Reproduzir, Pausar, Continuar | | | `browser/browser/downloads.ftl :: downloads-cmd-resume.label` |
| default browser | navegador padrão | m | | `browser/browser/preferences/preferences.ftl :: home-default-browser-title.label` |
| certificate | certificado | m | | |
| HTTPS-Only Mode, DNS over HTTPS | Modo somente HTTPS, DNS sobre HTTPS | | Sval's "Secure DNS" is "DNS seguro". | `browser/browser/preferences/preferences.ftl :: httpsonly-group.label` |
| deceptive site, malware | site enganoso, malware | | | `browser/browser/appmenu.ftl :: appmenu-help-report-deceptive-site.label` |
| hardware acceleration | aceleração de hardware | f | | `browser/browser/preferences/preferences.ftl :: performance-allow-hw-accel.label` |
| autoscrolling, smooth scrolling | rolagem automática, rolagem suave | f | | `browser/browser/preferences/preferences.ftl :: browsing-use-autoscroll.label` |
| spelling, dictionary, font, language | ortografia, dicionário, fonte, idioma | | | `browser/browser/preferences/preferences.ftl :: check-user-spelling.label` |
| developer tools, Web Console | ferramentas de desenvolvimento, Console web | | | `browser/browser/browser.ftl :: quickactions-inspector2`; `browser/browser/customkeys.ftl :: customkeys-dev-webconsole` |
| page source, Inspect | código-fonte da página, Inspecionar | | | `browser/browser/browserContext.ftl :: main-context-menu-view-page-source.label` |
| Troubleshoot Mode, troubleshooting information | modo de solução de problemas, informações técnicas | | | `browser/browser/appmenu.ftl :: appmenu-help-enter-troubleshoot-mode2.label`; `toolkit/toolkit/about/aboutSupport.ftl :: page-title` |
| update | atualização; atualizar | f | "Verificar se há atualizações" | `browser/browser/aboutDialog.ftl :: update-checkForUpdatesButton.label` |
| profile | perfil | m | | |
| feedback | opinião (what the user sends); "Enviar opinião…" | f | Mozilla writes "Enviar opinião" (`browser/browser/aboutDialog.ftl :: aboutdialog-submit-feedback`). The server that receives it is "servidor de feedback". | `browser/browser/appmenu.ftl :: appmenu-help-share-ideas.label`; `browser/browser/browser.ftl :: urlbar-result-menu-button-feedback` |
| your organization | sua organização | f | | `browser/browser/addonNotifications.ftl :: addon-installation-blocked-by-policy` |
| AI | IA; inteligência artificial | f | "app de IA", "agente de IA" | `browser/browser/policies/policies-descriptions.ftl :: policy-GenerativeAI` |
| app | aplicativo | m | | `browser/browser/preferences/applicationManager.ftl` |
| General, Help, About | Geral, Ajuda, Sobre o { -brand-short-name } | | | `browser/browser/appmenu.ftl :: appmenu-about.label` |
| quit, restart | Sair do { -brand-short-name }, Reiniciar o { -brand-short-name } | | | `browser/browser/tabbrowser.ftl :: tabbrowser-confirm-close-tabs-with-key-button`; `browser/browser/aboutRestartRequired.ftl :: restart-button-label` |
| Forget About This Site… | Esquecer este site… | | | `browser/browser/places.ftl :: places-forget-domain-data.label` |
| author, version, last updated, homepage | Autor, Versão, Última atualização, Página web | | | `toolkit/toolkit/about/aboutAddons.ftl :: addon-detail-author-label` |
| run in private windows | Funcionar em janelas privativas | | | `toolkit/toolkit/about/aboutAddons.ftl :: detail-private-browsing-label` |
| highlight, comment | destaque (verb destacar), comentário | m | | `toolkit/toolkit/pdfviewer/viewer.ftl` |

Mozilla's Portuguese keeps a name that works as a brand (Firefox View,
Pocket, Relay) and translates one that describes the feature ("Página
inicial do Firefox", "Sugestões Firefox", "exibição dividida", "abas
contêiner").

## 3. Sval's own terms

A kept English name is a Portuguese masculine noun with the article and
contractions around it ("o Workspace", "no Peek", "do Launcher") and a
plural in "-s". It keeps the English capital.

| English | Portuguese | Gender, plural | Use |
|---|---|---|---|
| Workspace | **Workspace** | m, Workspaces | "este Workspace", "neste Workspace", "em todos os Workspaces", "Workspace sem título". "Espaço de trabalho" is long and says "work". |
| Workspace panel | **painel do Workspace** | m | "ocultar o painel do Workspace", "na borda do painel do Workspace". "Painel lateral" is Mozilla's sidebar beside the page. "Panel" alone as a place for the address bar is "painel do Workspace" too. |
| Workspace switcher | seletor de Workspaces | m | |
| strip | faixa (faixa de Workspaces) | f | A list row is "linha". |
| Peek | Peek | m, Peeks | "abrir em um Peek", "Nova janela Peek", "Peek privativo" |
| Quick Peek | Quick Peek | m, Quick Peeks | "Abrir link em um Quick Peek". Never shortened to Peek, never a verb. |
| Launcher | Launcher | m | "abrir o Launcher", "no Launcher" |
| Sval Commands | Comandos do { -brand-short-name } | m pl. | "comando" |
| Markup | **Markup** | m | "Criar Markup", "Sair do Markup", "painel lateral do Markup". The verb "mark up" is "usar o Markup". |
| Markup Note, note | nota de Markup; nota | f | "{ $count } notas de Markup" |
| to-do, comment, highlight | tarefa, comentário, destaque | f, m, m | "Tarefas concluídas", "Marcar como concluída", "Reabrir" |
| Text, Element, Page (Markup tools) | Texto, Elemento, Página | | |
| Colorshift | Colorshift | m, Colorshifts | "Este site tem um Colorshift". The verb is "Aplicar Colorshift a este site". |
| Split | **Split** | m, Splits | "Criar Split…", "Adicionar ao Split", "Separar Split". The verb "split" is "dividir". |
| Split View | exibição em Split | f | |
| pane | quadro | m | "Mover quadro para a esquerda", "Trocar quadros". "Painel" is the Workspace panel. |
| pin (noun), Pins | **pin**, pins | m | Lowercase, as a common noun: "Renomear pin", "Ir para o pin { $number }", "Pin sem título". Verbs from Mozilla: "fixar", "desafixar". The security key's code is "PIN". |
| pin folder | pasta de pins | f | |
| saved page (of a pin) | página salva | f | "Voltar à página salva" |
| Favorites, favorite | **Favoritos, favorito** | m | Section 4. |
| Favorites menu, Manage Favorites | menu Favoritos, Gerenciar favoritos | | `browser/browser/places.ftl :: places-manage-bookmarks.label` |
| Crosslink Sync | Crosslink Sync | m | "Ativar o Crosslink Sync", "com o Crosslink Sync" |
| sync (Sval's) | sincronização; sincronizar | f | "Sincronização e dispositivos", "Sincronizando…", "Parar de sincronizar" |
| sync folder, shared folder | pasta de sincronização; pasta compartilhada | f | |
| sync key | chave de sincronização | f | |
| backup key | chave de backup | f | |
| backup (of the Workspaces) | backup | m, backups | "Restaurar de um backup…". Mozilla uses "backup" throughout `browser/browser/backupSettings.ftl`. |
| code (Add a device) | código | m | "Código de uso único" |
| fingerprint (of the sync key) | impressão digital | f | |
| Isolated Workspace | Workspace isolado | m | Tag "Isolado". "Isolar aba…", "Parar de isolar". |
| shared Workspace, shared cookie jar | Workspace compartilhado; cookies compartilhados | | |
| sign-ins | logins | m pl. | "logins próprios", "seus logins de outros Workspaces". Signed out is "Desconectado". Mozilla's "contas" is its saved logins. |
| agent | agente | m, agentes | First mention in a section: "agente de IA". |
| agent Workspace | Workspace de agente | m | |
| agent access | acesso de agentes | m | |
| pair, unpair, paired | parear, desparear, pareado | | "Agentes pareados" |
| take control, give back, hand over | assumir o controle, devolver, entregar | | |
| site tools | ferramentas do site | f pl. | |
| rule, site rule | regra, regra de site | f | |
| Open pages, Make changes | Abrir páginas, Fazer alterações | | |
| tailnet | tailnet | f | "na sua tailnet" (a rede) |
| Battery Saver | Economia de bateria | f | Descriptive, so translated. |
| Archive, archived tabs, Never Archive | arquivar; Abas arquivadas; Nunca arquivar; menu item "Arquivo" avoided in favor of "Abas arquivadas" or "Arquivadas" since "Arquivo" is File | | |
| idle | inativo/inativa | | |
| sleep, awake, wake | suspender, aba suspensa; acordada; acordar | | "Suspender aba", "Manter acordada" |
| Satellite Feed | Satellite Feed | m, Satellite Feeds | Kept. "Novo Satellite Feed" |
| feed, post | feed, publicação | m, f | |
| pull request, merge request, issue | unchanged | | Service terms. |
| Snip | **Snip** as the tool's name, "recortar" as the verb | m | "Clique no que você quer recortar", "Recortado." Mozilla's Cut is "Cortar". |
| Remove from this site | Remover deste site | | |
| element, removed elements | elemento, elementos removidos | m | "regras de remoção" |
| Identify as Chrome | Identificar-se como Chrome | | |
| Copy Clean Address | Copiar endereço limpo | | |
| tracking parameters | parâmetros de rastreamento | m pl. | |
| Sval Card, card | Cartão do { -brand-short-name }, cartão | m | |
| Zero-G | Zero-G | m | |
| Link Docking, dock | Link Docking; direcionar | m | "Adicione uma regra para direcionar os links de um site a um Workspace" |
| Home (Sval Home) | Página inicial do { -brand-short-name } | f | |
| protections | proteções | f pl. | |
| blocking; No, Balanced, Strict Blocking; Custom | bloqueio; Sem bloqueio, Bloqueio equilibrado, Bloqueio rigoroso; Personalizado | m | "Rigoroso" is Mozilla's (`preferences-etp-level-strict.label`). |
| filter list, My filters | lista de filtros, Meus filtros | | |
| trusted scriptlets | scriptlets confiáveis | m pl. | |
| allowed domains | domínios permitidos | m pl. | |
| fingerprinting exception | exceção de fingerprinting | f | |
| notices | avisos | m pl. | |
| prompt | pergunta | f | |
| choices (for a site) | escolhas | f pl. | |
| Drafts | Rascunhos | m pl. | |
| share (SMB) | compartilhamento | m | |
| keyring, Keychain, Credential Manager | chaveiro (Linux), Chaves (macOS), Gerenciador de Credenciais (Windows) | | The names each system shows in Portuguese. |
| release candidate | versão candidata (release candidate) | f | |
| Privacy Pass, Session Link | unchanged | | Kagi's names. |

## 4. Favorites and Mozilla's "favoritos"

Mozilla's Portuguese already calls bookmarks "favoritos", so Sval's
Favorites and Firefox's bookmarks are one word, and the pages Sval left
alone agree with Sval's own. Where Sval's English sets another browser's
**bookmarks** against Sval's **Favorites** ("Bookmarks into Favorites"),
write "favoritos de { $browser }" or "favoritos do outro navegador" for
the source and "seus Favoritos no { -brand-short-name }" or "o menu
Favoritos" for the target. "Favoritos" takes a capital only as the name of
Sval's menu or section. A bookmarks file is "arquivo de favoritos". A
bookmarklet is "bookmarklet" (m).

## 5. Recurring phrases

| English | Portuguese | Citation |
|---|---|---|
| on this device / another device / your other devices | neste dispositivo / outro dispositivo / seus outros dispositivos | `browser/browser/appmenu.ftl :: appmenu-remote-tabs-tabsnotsyncing` |
| Learn more | Saiba mais | `browser/browser/browser.ftl :: urlbar-result-menu-learn-more.label` |
| More information | Mais informações | |
| Try again / …, then try again. | Tentar novamente / … e tente novamente. | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Not now | Agora não | `browser/browser/defaultBrowserNotification.ftl :: default-browser-prompt-button-secondary` |
| Allow / Don't Allow / Never Allow / Always allow | Permitir / Não permitir / Nunca permitir / Sempre permitir | `browser/browser/addonNotifications.ftl :: xpinstall-prompt-dont-allow.label` |
| Deny / Always deny | Negar / Sempre negar | Mozilla has "Negar" once. |
| Allow Once / Allow for this visit | Permitir uma vez / Permitir nesta visita | Sval |
| Block / Allowed / Blocked | Bloquear / Permitido / Bloqueado | `browser/chrome/browser/sitePermissions.properties :: state.current.blocked` |
| Ask / Always ask / Ask first | Perguntar / Sempre perguntar / Perguntar antes | `browser/chrome/browser/sitePermissions.properties :: state.current.prompt` |
| Remember | Lembrar | |
| Cancel / OK / Done / Save / Close | Cancelar / OK / Pronto / Salvar / Fechar | `browser/browser/customizeMode.ftl :: customize-mode-done.label` |
| Dismiss | Descartar | `browser/browser/newtab/asrouter.ftl :: windows-10-eos-feature-toast-dismiss-button` |
| Remove / Delete / Clear / Forget | Remover / Excluir / Limpar / Esquecer | `toolkit/toolkit/global/textActions.ftl :: text-action-delete.label`; `browser/browser/sanitize.ftl :: sanitize-button-ok2.label` |
| Add / Edit / Rename / Change… | Adicionar / Editar / Renomear / Alterar… | `browser/browser/customkeys.ftl :: customkeys-change` |
| Choose… | Escolher… | `browser/browser/firebutton.ftl :: fire-button-panel-choose-link` |
| Open / Open in New Tab / New Window / Private Window | Abrir / Abrir em nova aba / Abrir em nova janela / Abrir em nova janela privativa | `browser/browser/places.ftl :: places-open-in-tab.label` |
| Open All | Abrir tudo | `browser/browser/places.ftl :: places-open-all-in-tabs.label` |
| Back / Continue, Next / Skip | Voltar / Avançar (Continuar where it resumes something) / Pular | `browser/browser/sync.ftl :: sync-setup-verify-continue` |
| Undo / Redo | Desfazer / Refazer | `toolkit/toolkit/global/textActions.ftl :: text-action-redo.label` |
| You can't undo … | Esta ação não pode ser desfeita. | `browser/browser/sanitize.ftl :: sanitize-everything-undo-warning` |
| Cut / Copy / Paste / Copied | Cortar / Copiar / Colar / Copiado | `toolkit/toolkit/global/textActions.ftl :: text-action-cut.label` |
| Select All | Selecionar tudo | `toolkit/toolkit/global/textActions.ftl :: text-action-select-all.label` |
| Show / Hide | Mostrar / Ocultar | |
| Search | Pesquisar | `browser/browser/browser.ftl :: navbar-search.title` |
| Turn on / Turn off; On / Off | Ativar / Desativar; Ativado / Desativado | rule 11 |
| Default / Custom / Always / Never / None | Padrão / Personalizado / Sempre / Nunca / Nenhum(a) | |
| Yes / No | Sim / Não | |
| Reset / Restore / Restart | Redefinir / Restaurar / Reiniciar | `browser/browser/customkeys.ftl :: customkeys-reset` |
| Import / Export… / Send | Importar / Exportar… / Enviar | |
| Loading… / Syncing… | Carregando… / Sincronizando… | rule 6 |
| Show in Folder / New Folder / Sort by Name | Mostrar na pasta / Nova pasta / Ordenar por nome | `browser/browser/places.ftl :: places-view-sortby-name.label` |
| this site / on this site / every site | este site / neste site / todos os sites | |
| for { $site } / on { $site } | para { $site } / em { $site } | |
| this page / in private windows | esta página / em janelas privativas | |
| { -brand-short-name } couldn't … | O { -brand-short-name } não conseguiu … | rule 7 |
| Check your internet connection | Verifique sua conexão com a internet | `browser/browser/translations.ftl :: translations-panel-error-load-languages-hint` |
| Something went wrong. | Algo deu errado. | `toolkit/toolkit/about/certviewer.ftl :: certificate-viewer-error-title` |
| Untitled … | … sem título | |
| { $count } minutes ago | há { $count } minutos | `browser/browser/newtab/newtab.ftl :: newtab-daily-briefing-card-timestamp` |
| Today / Yesterday | Hoje / Ontem | `browser/browser/firefoxView.ftl :: firefoxview-history-date-today` |
| and { $count } more | e mais { $count } | |
| Welcome to { -brand-short-name } | Boas-vindas ao { -brand-short-name } | Mozilla's ungendered "Boas-vindas". |

**The kind of device.** Write "este dispositivo", "outro dispositivo", "seus
outros dispositivos". Never "computador", "celular", "telefone" or "tablet".
A platform's name stays only where the English names something of the
platform's own, such as Finder or a key.

## 6. Fluent mechanics for Portuguese

- **Unchanged:** message ids, attribute names, variables, selector keys,
  terms, functions, literals such as `{ " " }`, markup such as `<kbd>`,
  the separators " · " and "›", symbols, product and service names, and
  technical tokens (MCP, JSON, RSS, `about:config`, hosts, example
  addresses, filter syntax, search terms and token scopes).
- **Access keys:** a letter that occurs in the Portuguese label, unique in
  its menu, as Mozilla does ("Nova aba" / N, "Nova janela" / j).
- **Search keywords and synonyms** are matched, never shown: lowercase
  Portuguese words a user would type, with and without accents where they
  differ, plus the English ones Brazilians also type ("pdf", "url", "dark
  mode") and the kept feature name.
- **Sample content** in first run's pictures is localised freely.
- **Plurals:** CLDR gives Portuguese `one` and `other` (and `many`, used
  only for compact millions, which Mozilla's pt-BR never writes). `one`
  covers 0 and 1. Keep every numeric key the English has. Adjectives and
  participles agree in number and gender: "{ $count } aba fechada" /
  "{ $count } abas fechadas".
- **Gender and variables.** A variable's gender is unknown, so put a
  generic noun in front and agree with the noun: "o Workspace “{ $name }”",
  "o grupo “{ $name }”", "a extensão { $name }", "o agente “{ $agent }”",
  "o site { $site }". A site, host or app name stands without an article
  after "em", "para", "de": "em { $site }". A possessive is "de": "as
  ferramentas de { $site }", "o Workspace de { $agent }".
- **Fragments joined in code** (`agents-rule-can-*`, `-first` and `-later`
  pairs): each fragment is an infinitive phrase that fits the frame "O
  agente pode { $can }." and "… mas não pode { $cannot }.".
- **A status word that describes a variable** takes the masculine singular
  unless the noun is known: "Isolado", "Bloqueado".
- **The brand** `{ -brand-short-name }` is "Sval", masculine, with the
  article as Mozilla writes "o { -brand-short-name }": "o
  { -brand-short-name }", "do { -brand-short-name }", "no
  { -brand-short-name }", "ao { -brand-short-name }". A sentence may start
  with "O { -brand-short-name }". `brand.ftl` repeats the English values.
- **A Workspace's name in a Peek's messages** (`peek-workspace-title`):
  the code adds `peek-workspace-word` only to a name that doesn't already
  end in it, and Portuguese puts "Workspace" before a name. So the title is
  the name in quotation marks, “{ $name }”, and the messages that take
  `$workspace` read without an article: "Abrir em { $workspace }",
  "{ $workspace } é um Workspace isolado".
- **Firefox messages** under `firefox/`: the set is what `--check` lists as
  needed for this locale, which includes messages where Mozilla's
  Portuguese names Firefox and the English doesn't. There the text is
  Mozilla's with the brand term in Firefox's place.
- **Length.** Portuguese runs about a quarter longer than English. In the
  Workspace panel's rows, menus and buttons take the shorter of two correct
  wordings, drop the article in labels, and never abbreviate a word.
