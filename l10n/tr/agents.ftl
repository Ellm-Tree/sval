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

agents-ask-allow = İzin ver
agents-ask-deny = Reddet
# The name of the choice between an address and its whole site, which says
# what the answer is saved for.
agents-ask-remember-for = Şunun için hatırla
agents-ask-site = “{ $agent }” ajanı { $site } adresini açmak istiyor.
agents-ask-site-computer = “{ $agent }” ajanı, bu cihazdaki bir hizmet olan { $site } adresini açmak istiyor.
agents-ask-site-network = “{ $agent }” ajanı, yerel ağınızdaki bir cihaz olan { $site } adresini açmak istiyor.
agents-ask-allow-all-sites = Tüm sitelere izin ver
agents-ask-downloads = “{ $agent }” ajanı { $site } sitesinden dosya indirmek istiyor.
agents-ask-downloads-always-allow = İndirmelere her zaman izin ver
agents-ask-downloads-always-deny = İndirmeleri her zaman reddet
agents-ask-downloads-always-allow-site = { $site } sitesinden indirmelere her zaman izin ver
agents-ask-downloads-always-deny-site = { $site } sitesinden indirmeleri her zaman reddet
agents-ask-uploads = “{ $agent }” ajanı bu cihazdaki dosyaları { $site } sitesine yüklemek istiyor.
# The list of files follows. "Allow" and "Always allow" are the answers'
# labels, and "as chosen below" is the choice agents-ask-uploads-covers names.
#   $folders (String) - The files' folders, as a list of paths.
agents-ask-uploads-detail = “İzin ver” yalnızca bu dosyaları gönderir. “Her zaman izin ver” ise ayrıca { $agent } ajanının, aşağıda seçtiğiniz kapsamda { $folders } içindeki dosyaları yeniden sormadan { $site } sitesine göndermesine izin verir. Gizli dosyalar için yine sorulur. { $agent } şu anda şunları göndermek istiyor:
agents-ask-uploads-always-allow = Yüklemelere her zaman izin ver
agents-ask-uploads-always-deny = Yüklemeleri her zaman reddet
agents-ask-uploads-always-allow-site = { $site } sitesine yüklemelere her zaman izin ver
agents-ask-uploads-always-deny-site = { $site } sitesine yüklemeleri her zaman reddet
# The name of the choice between the two answers below.
agents-ask-uploads-covers = “Her zaman izin ver”in kapsamı
agents-ask-uploads-folder-only = Yalnızca bu klasör
agents-ask-uploads-subfolders = Bu klasör ve içindeki klasörler
agents-ask-devtools = “{ $agent }” ajanı { $site } sitesinde geliştirici araçlarını kullanmak istiyor.
agents-ask-devtools-detail = { $agent }, { $site } sayfalarının konsol mesajlarını ve ağ trafiğini okuyabilir ve bu sayfalarda betik çalıştırabilir. Konsol mesajları, ağ trafiği ve betikler hesap ayrıntılarına, giriş kodlarına veya yazdıklarınıza ulaşabilir. { -brand-short-name } yanıtınızı hatırlar. Yanıtınızı Ayarlar › Ajanlar bölümünden değiştirebilirsiniz.
agents-ask-devtools-detail-site = { $agent }, { $site } sayfalarının konsol mesajlarını ve ağ trafiğini okuyabilir ve bu sayfalarda betik çalıştırabilir. Konsol mesajları, ağ trafiği ve betikler hesap ayrıntılarına, giriş kodlarına veya yazdıklarınıza ulaşabilir. { -brand-short-name } yanıtınızı { $site } için hatırlar. Yanıtınızı Ayarlar › Ajanlar bölümünden değiştirebilirsiniz.
agents-ask-markup = “{ $agent }” ajanı { $site } sitesinde Markup notlarını okumak ve Markup notu eklemek istiyor.
agents-ask-remove-notes = “{ $agent }” ajanı kendisinin eklemediği Markup notlarını kaldırmak istiyor.
agents-ask-remembered = { -brand-short-name } yanıtınızı hatırlar. Yanıtınızı Ayarlar › Ajanlar bölümünden değiştirebilirsiniz.
agents-ask-remembered-site = { -brand-short-name } yanıtınızı { $site } için hatırlar. Yanıtınızı Ayarlar › Ajanlar bölümünden değiştirebilirsiniz.

## A notice that an agent's files were replaced after Sval checked them.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the files were for.
##   $files (String) - The files' names, as a list.
##   $count (Number) - How many files $files names.

agents-files-replaced-title =
    { $count ->
        [one] { -brand-short-name } değiştirilen bir dosyayı engelledi
       *[other] { -brand-short-name } değiştirilen dosyaları engelledi
    }
agents-files-replaced =
    { $count ->
        [one] “{ $agent }” ajanı { $site } sitesine şu dosyayı yüklemek istedi: { $files }. { -brand-short-name } yüklemeyi denetledikten sonra dosyanın yerine başka bir dosya konduğu için { -brand-short-name } yeni dosyayı engelledi.
       *[other] “{ $agent }” ajanı { $site } sitesine şu dosyaları yüklemek istedi: { $files }. { -brand-short-name } yüklemeyi denetledikten sonra dosyaların yerine başka dosyalar konduğu için { -brand-short-name } yeni dosyaları engelledi.
    }
agents-files-replaced-settings = Ajan ayarları
agents-files-replaced-dismiss = Kapat

## A question about a link that opens another app. The link follows the
## detail.
## Variables:
##   $agent (String) - The agent's name.
##   $site (String) - The site the link is on.
##   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
##   $app (String) - The app that opens such links, such as "Zoom".

agents-ask-app = “{ $agent }” ajanı { $site } sitesinden bir uygulama açmak istiyor.
agents-ask-app-detail-named = { $site }, bir { $scheme } bağlantısını { $app } ile açmak istiyor. “İzin ver” yalnızca bu bağlantıyı açar:
agents-ask-app-detail = { $site }, bir { $scheme } bağlantısını başka bir uygulamada açmak istiyor. “İzin ver” yalnızca bu bağlantıyı açar:
agents-ask-app-always-allow = { $scheme } bağlantılarına her zaman izin ver
agents-ask-app-always-deny = { $scheme } bağlantılarını her zaman reddet
agents-ask-app-always-allow-site = { $site } sitesindeki { $scheme } bağlantılarına her zaman izin ver
agents-ask-app-always-deny-site = { $site } sitesindeki { $scheme } bağlantılarını her zaman reddet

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
        [one] { $site }, “{ $agent }” ajanına { $count } araç sunuyor: { $tools }. { $agent } aracı görüp kullanabilsin mi?
       *[other] { $site }, “{ $agent }” ajanına { $count } araç sunuyor: { $tools }. { $agent } araçları görüp kullanabilsin mi?
    }
agents-ask-tools-more = { $site }, “{ $agent }” ajanına { $count } araç sunuyor: { $tools } ve { $more } araç daha. { $agent } araçları görüp kullanabilsin mi?
agents-ask-tools-detail = Bu araçları ve açıklamalarını { $site } yazdı. Bir araç, { $site } ayarlarınızın sorulmasını istediği bir şeyi göndermeden önce { -brand-short-name } yine sorar.
agents-ask-tool-call = “{ $agent }” ajanı { $site } sitesinin “{ $tool }” aracını kullanmak istiyor.
agents-ask-tool-call-detail = Bu aracı { $site } sitesinin kendi kodu çalıştırır ve araç, { $site } hesabınızın yapabildiği her şeyi yapabilir. { $site } aracı şöyle açıklıyor: { $description }
agents-ask-tool-call-detail-undescribed = Bu aracı { $site } sitesinin kendi kodu çalıştırır ve araç, { $site } hesabınızın yapabildiği her şeyi yapabilir. { $site } aracı şöyle açıklıyor: (açıklama yok)
agents-ask-tool-call-sends = Aracın göndereceği veri: { $sent }
agents-ask-tool-always-allow = “{ $tool }” aracına her zaman izin ver
agents-ask-tool-always-allow-site = { $site } sitesinde “{ $tool }” aracına her zaman izin ver
agents-ask-tools-always-deny = Bu sitenin araçlarını her zaman reddet
agents-ask-tools-always-deny-site = { $site } sitesinin araçlarını her zaman reddet

## A question about the requests a page sent after an agent clicked or typed
## in it. The requests follow the detail, each as its method and address.
## Variables:
##   $agent (String) - The agent's name.
##   $sites (String) - The pages' sites, as a list.
##   $count (Number) - How many requests the list leaves out.

agents-ask-writes = “{ $agent }” ajanı şunları göndermek üzere:
agents-ask-writes-detail = Sayfada tıklamak veya yazmak bu istekleri gönderdi. İsteklere izin verilsin mi?
agents-ask-writes-detail-late = Ajanın tıkladığı veya yazı yazdığı bir sayfa, ajanın işi bittikten sonra bu istekleri gönderdi. İsteklere izin verilsin mi?
# The last line of the list of requests.
agents-ask-writes-more = ve { $count } istek daha
agents-ask-writes-always-allow = Yazmaya her zaman izin ver
agents-ask-writes-always-deny = Yazmayı her zaman reddet
agents-ask-writes-always-allow-sites = Şu sitelerde yazmaya her zaman izin ver: { $sites }
agents-ask-writes-always-deny-sites = Şu sitelerde yazmayı her zaman reddet: { $sites }

## An agent's request to pair, as a line in the notices popover.
## Variables:
##   $agent (String) - The agent's name.

agents-pair-question = “{ $agent }” ajanı { -brand-short-name } ile eşleştirilsin mi?
agents-pair-detail = Ajan ayrı bir pencere ve Workspace alır ve siz izlerken Workspace’te gezinebilir.
agents-pair-again = “{ $agent }” daha önce eşleştirilmişti. Workspace’ler ve izinler önceki oturumlardan korunuyor.
# A mark beside the kind of Workspace the agent will get.
agents-pair-isolated-mark = Yalıtılmış
agents-pair-asked-isolated = { $agent } yalıtılmış bir Workspace istedi. Ajan her sitede oturumu kapalı olarak başlar.
agents-pair-asked-shared = { $agent } ortak bir Workspace istedi. Ajan her sitede oturumlarınızı kullanabilir.
# A checkbox under agents-pair-asked-isolated.
agents-pair-use-sign-ins = Bunun yerine ajan oturumlarımı kullanabilsin
# A checkbox under agents-pair-asked-shared.
agents-pair-isolate = Bunun yerine Workspace’i yalıt, ajan oturumlar kapalı başlasın
agents-pair-deny = Reddet
agents-pair-allow = Eşleştir

## What { -brand-short-name } knows of an agent that asks to pair, each a
## line of the request.
## Variables:
##   $task (String) - What the agent says it is doing.
##   $client (String) - The AI app the agent runs in.
##   $dir (String) - The folder the app was started in, as a path.
##   $time (String) - When the app was started, as a date and time.

agents-pair-fact-task = Görev: { $task }
agents-pair-fact-client = İstemci: { $client }
agents-pair-fact-dir = Başlatıldığı klasör: { $dir }
agents-pair-fact-started = Başlatılma zamanı: { $time }

## The card over an agent's Workspace while the agent controls it, and the
## bar above the page while the user does.
## Variables:
##   $agent (String) - The agent's name.

agents-overlay-controlling = Bu Workspace’i { $agent } kontrol ediyor
# Said to a screen reader as control goes to the agent.
agents-overlay-controlling-said = Bu Workspace’i { $agent } kontrol ediyor.
agents-overlay-stopped = { $agent } ajanını durdurdunuz
# Said to a screen reader. "Resume" is the label of agents-overlay-resume.
agents-overlay-stopped-said = { $agent } ajanını durdurdunuz. Siz “Devam ettir”e basana kadar ajan işlem yapamaz.
# The agent handed its Workspace to the user.
#   $asked (String) - What the agent says it needs, in the agent's words.
agents-overlay-waiting = { $agent } sizi bekliyor: { $asked }
# Added to the card while the page asks for proof that a person is there.
# "Take control" is the label of agents-overlay-take.
agents-overlay-challenge = Bu sayfa insan olduğunuzu doğrulamanızı istiyor. Doğrulamak için kontrolü alın.
agents-overlay-take = Kontrolü al
agents-overlay-take-tooltip = Ajanı duraklatın ve bu Workspace’i kendiniz kullanın. İşiniz bitince Workspace’i ajana geri verin.
agents-overlay-stop = Ajanı durdur
agents-overlay-stop-label = { $agent } ajanını durdur
agents-overlay-stop-tooltip = Ajanı durdurun ve yaptığı işi sonlandırın. Siz “Devam ettir”e basana kadar ajan yeniden işlem yapamaz.
agents-overlay-resume = Devam ettir
agents-overlay-resume-label = { $agent } ajanını devam ettir
agents-overlay-resume-tooltip = Ajanın bu Workspace’te yeniden işlem yapmasına izin verin.
# A checkbox on the card.
#   $rate (Number) - The most actions a second, from 1 to 100.
agents-overlay-polite =
    { $rate ->
        [one] Nazik ol: her sitede saniyede en fazla { $rate } işlem
       *[other] Nazik ol: her sitede saniyede en fazla { $rate } işlem
    }
agents-bar-you-control = Bu Workspace’i siz kontrol ediyorsunuz.
agents-bar-give-back = Workspace’i { $agent } ajanına geri ver
# Said to a screen reader as the user takes control. It names the button
# agents-bar-give-back.
agents-bar-you-control-said = Bu Workspace’i siz kontrol ediyorsunuz. “Workspace’i { $agent } ajanına geri ver” düğmesi sayfanın üstünde.

## What the card says an agent is doing in a tab, and what it did once the
## action has ended.

agents-doing-click = Tıklıyor
agents-did-click = Tıkladı
agents-doing-type = Yazıyor
agents-did-type = Yazdı
agents-doing-fill-form = Form dolduruyor
agents-did-fill-form = Form doldurdu
agents-doing-select-option = Seçenek seçiyor
agents-did-select-option = Seçenek seçti
agents-doing-press-keys = Tuşlara basıyor
agents-did-press-keys = Tuşlara bastı
agents-doing-scroll = Kaydırıyor
agents-did-scroll = Kaydırdı
# The agent answers a dialog the page opened.
agents-doing-answer-dialog = Sayfayı yanıtlıyor
agents-did-answer-dialog = Bir iletişim kutusunu yanıtladı
agents-doing-upload = Dosya yüklüyor
agents-did-upload = Dosya yükledi
agents-doing-read-notes = Markup notlarını okuyor
agents-did-read-notes = Markup notlarını okudu
agents-doing-add-note = Markup notu ekliyor
agents-did-add-note = Markup notu ekledi
agents-doing-reply-note = Bir Markup notunu yanıtlıyor
agents-did-reply-note = Bir Markup notunu yanıtladı
agents-doing-remove-note = Bir Markup notunu kaldırıyor
agents-did-remove-note = Bir Markup notunu kaldırdı
agents-doing-list-requests = Ağ isteklerini okuyor
agents-did-list-requests = Ağ isteklerini okudu
agents-doing-read-request = Bir ağ isteğini okuyor
agents-did-read-request = Bir ağ isteğini okudu
agents-doing-read-page = Sayfayı okuyor
agents-did-read-page = Sayfayı okudu
# The agent takes a screenshot.
agents-doing-screenshot = Sayfaya bakıyor
agents-did-screenshot = Sayfaya baktı
# The agent opens a page in a new tab to read it.
agents-doing-read-new-page = Bir sayfa okuyor
agents-did-read-new-page = Bir sayfa okudu
agents-doing-wait = Sayfayı bekliyor
agents-did-wait = Sayfayı bekledi
agents-doing-read-console = Konsolu okuyor
agents-did-read-console = Konsolu okudu
agents-doing-run-script = Betik çalıştırıyor
agents-did-run-script = Betik çalıştırdı
agents-doing-read-styles = Stilleri okuyor
agents-did-read-styles = Stilleri okudu
agents-doing-open-tab = Sekme açıyor
agents-did-open-tab = Sekme açtı
agents-doing-navigate = Bir sayfaya gidiyor
agents-did-navigate = Bir sayfaya gitti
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

agents-access-heading = Ajan erişimi
agents-access-switch = Yapay zekâ ajanları { -brand-short-name } tarayıcısını kullanabilsin
agents-status-off = Hiçbir yapay zekâ ajanı { -brand-short-name } tarayıcısına bağlanamaz.
agents-status-on = Açık.
#   $count (Number) - How many agents are paired, one or more.
agents-status-on-paired =
    { $count ->
        [one] Açık. { $count } ajan eşleştirilmiş.
       *[other] Açık. { $count } ajan eşleştirilmiş.
    }
agents-status-on-none = Açık. Henüz eşleştirilmiş ajan yok.
agents-problem = Ajan erişimi başlatılamadı.
agents-problem-file = Ajan erişimi başlatılamadı: { -brand-short-name } eşleştirilmiş ajan listesini okuyamıyor.
agents-problem-directory = Ajan erişimi başlatılamadı: { -brand-short-name } ajan klasörünü özel yapamıyor.
agents-page-tools-switch = Siteler ajanlara araç sunabilsin
agents-page-tools-description = Bir site, yapay zekâ ajanlarına arama yapma veya sepete ekleme gibi işlemler sunabilir.
agents-page-tools-description-off = Bir site, yapay zekâ ajanlarına arama yapma veya sepete ekleme gibi işlemler sunabilir. Bu ayarı değiştirmek için ajan erişimini açın.
agents-tailnet-switch = Tailnet’inizdeki yapay zekâ ajanları { -brand-short-name } tarayıcısını kullanabilsin
agents-tailnet-switch-off = Bu ayarı değiştirmek için ajan erişimini açın.
agents-tailnet-switch-off-kept = { -brand-short-name }, Tailscale oturumunuzu ve ayarlarınızı saklar. Bu ayarı değiştirmek için ajan erişimini açın.

## Settings › Agents: limits for every agent, and WebDriver

agents-limits-heading = Her ajan için sınırlar
agents-polite-rate-label = Nazik ajanlar için hız sınırı
# "Be polite" is the checkbox of agents-overlay-polite.
agents-polite-rate-description = Bir ajanın kartında “Nazik ol” işaretliyken ajan bir sitede saniyede en fazla bu kadar işlem yapar.
agents-polite-rate-error = 1 ile 100 arasında bir tam sayı girin.
agents-wait-label = Ajanların yanıtınızı bekleme süresi
agents-wait-description = Bir ajan bir şey yapmak istediğinde { -brand-short-name } bir soru gösterir ve ajan yanıtınızı bu kadar süre bekler.
#   $count (Number)
agents-wait-minutes =
    { $count ->
        [one] { $count } dakika
       *[other] { $count } dakika
    }
agents-wait-hours =
    { $count ->
        [one] { $count } saat
       *[other] { $count } saat
    }
agents-retention-label = Kullanılmayan ajan Workspace’lerini sil
agents-retention-description = Bir ajanın Workspace’ini bu kadar süre boyunca hiçbir oturum kullanmazsa { -brand-short-name } Workspace’i ve Workspace’teki sekmeleri siler.
# An answer to agents-retention-label.
#   $count (Number)
agents-retention-days =
    { $count ->
        [one] { $count } gün sonra
       *[other] { $count } gün sonra
    }
agents-retention-never = Asla
agents-webdriver-heading = WebDriver
agents-webdriver-cookies-switch = WebDriver, Workspace’lerinizin çerezlerini kullanabilsin
agents-webdriver-cookies-description = { -brand-short-name }, WebDriver’ın açtığı sekmelere ayrı çerezleri olan ayrı bir Workspace verir. Bu ayar açıkken WebDriver betikleri oturumlarınıza erişir.

## Settings › Agents: the AI apps { -brand-short-name } can connect itself
## to. "Connect", "Disconnect" and "Fix" are the buttons below.
## Variables:
##   $app (String) - The app's name, such as "Cursor".

agents-client-none = Bağlı değil.
agents-client-connected = Bağlı.
agents-client-changed = Bu uygulamada sizin değiştirdiğiniz bir { -brand-short-name } girdisi var. “Bağla” girdiyi değiştirir.
agents-client-moved = Bu uygulama yeri değişmiş bir { -brand-short-name } kopyasını gösteriyor. “Bağla” uygulamanın girdisini günceller.
agents-client-broken = Bu uygulama bu cihazda olmayan bir { -brand-short-name } kopyasını gösteriyor. “Düzelt” uygulamayı bu { -brand-short-name } kopyasına yönlendirir.
agents-client-missing = Bu cihazda bulunamadı.
agents-client-unreadable = { -brand-short-name } bu uygulamanın ayarlarını okuyamadığı için ayarlara dokunmuyor.
agents-client-connect = Bağla
agents-client-connect-label = Bağla: { $app }
agents-client-disconnect = Bağlantıyı kes
agents-client-disconnect-label = Bağlantıyı kes: { $app }
agents-client-fix = Düzelt
agents-client-fix-label = Düzelt: { $app }
agents-client-not-changed = { -brand-short-name }, { $app } ayarlarını değiştiremedi. { -brand-short-name } tarayıcısını elle eklemek için aşağıdaki yolu veya JSON’u kullanın.
agents-client-claude-code-connected = Claude Code bağlandı. { -brand-short-name } tarayıcısını kullanmak için yeni bir Claude Code oturumu başlatın.
agents-client-claude-code-disconnected = Claude Code bağlantısı kesildi. Claude Code’un { -brand-short-name } tarayıcısını kullanmayı bırakması için yeni bir Claude Code oturumu başlatın.
agents-client-claude-desktop-connected = Claude Desktop bağlandı. { -brand-short-name } tarayıcısını kullanmak için Claude Desktop’tan çıkıp uygulamayı yeniden açın.
agents-client-claude-desktop-disconnected = Claude Desktop bağlantısı kesildi. Claude Desktop’un { -brand-short-name } tarayıcısını kullanmayı bırakması için Claude Desktop’tan çıkıp uygulamayı yeniden açın.
agents-client-chatgpt-connected = ChatGPT masaüstü uygulaması ve Codex bağlandı. { -brand-short-name } tarayıcısını kullanmak için ChatGPT uygulamasını veya Codex’i yeniden başlatın.
agents-client-chatgpt-disconnected = ChatGPT masaüstü uygulamasının ve Codex’in bağlantısı kesildi. İkisinin de { -brand-short-name } tarayıcısını kullanmayı bırakması için ChatGPT uygulamasını ve Codex’i yeniden başlatın.
agents-client-cursor-connected = Cursor bağlandı. { -brand-short-name } tarayıcısını kullanmak için Cursor’ı yeniden başlatın.
agents-client-cursor-disconnected = Cursor bağlantısı kesildi. Cursor’ın { -brand-short-name } tarayıcısını kullanmayı bırakması için Cursor’ı yeniden başlatın.
agents-client-mistral-connected = Mistral Vibe bağlandı. { -brand-short-name } tarayıcısını kullanmak için yeni bir Vibe oturumu başlatın.
agents-client-mistral-disconnected = Mistral Vibe bağlantısı kesildi. Mistral Vibe’ın { -brand-short-name } tarayıcısını kullanmayı bırakması için yeni bir Vibe oturumu başlatın.
# A note for the GNOME desktop on Linux.
#   $command (String) - A command to run in a terminal.
agents-clients-gnome = GNOME her yeni pencereyi öne getirir. Bu yüzden bir yapay zekâ uygulaması { -brand-short-name } tarayıcısını başlattığında { -brand-short-name }, bulunduğunuz pencerenin üzerinde açılır. { -brand-short-name } bulunduğunuz pencerenin arkasında kalsın istiyorsanız şu komutu çalıştırın: { $command }.
# Shown on a Copy button once it has copied.
agents-copied = Kopyalandı
agents-copy-failed = Kopyalanamadı. Metin seçili durumda.

## Settings › Agents: the list of paired agents, and unpairing one.
## Variables:
##   $agent (String) - The agent's name.

agents-list-empty-title = Henüz eşleştirilmiş ajan yok
agents-list-empty-body = Eşleştirdiğiniz ajanlar bu listede görünür.
#   $count (Number) - How many Workspaces the agent has.
agents-row-workspaces =
    { $count ->
        [one] { $count } Workspace.
       *[other] { $count } Workspace.
    }
#   $count (Number) - How many sites have a rule of their own.
agents-row-rules =
    { $count ->
        [0] Bu ajanın site kuralı yok.
        [one] Bu ajanın { $count } site kuralı var.
       *[other] Bu ajanın { $count } site kuralı var.
    }
# "Open pages" and "Make changes" are agents-open-name and
# agents-changes-name, and their answers are agents-setting-ask,
# agents-setting-allow and agents-setting-deny.
#   $open (String) - Open pages' answer: "ask", "allow" or "deny".
#   $changes (String) - Make changes' answer: "ask", "allow" or "deny".
agents-row-defaults =
    Diğer sitelerde “Sayfa açma” ayarı “{ $open ->
        [allow] İzin ver
        [deny] Reddet
       *[ask] Sor
    }”, “Değişiklik yapma” ayarı “{ $changes ->
        [allow] İzin ver
        [deny] Reddet
       *[ask] Sor
    }”.
# "Site tools" is agents-tools-heading, and its answers are agents-tools-off,
# agents-tools-ask and agents-tools-on.
#   $tools (String) - Site tools' answer: "off", "ask" or "on".
agents-row-defaults-tools =
    Diğer sitelerde “Sayfa açma” ayarı “{ $open ->
        [allow] İzin ver
        [deny] Reddet
       *[ask] Sor
    }”, “Değişiklik yapma” ayarı “{ $changes ->
        [allow] İzin ver
        [deny] Reddet
       *[ask] Sor
    }”, “Site araçları” ayarı “{ $tools ->
        [off] Kapalı
        [on] Açık
       *[ask] Sor
    }”.
# A link to the agent's page.
agents-row-permissions = İzinler
agents-row-permissions-label = { $agent } izinleri
agents-row-unpair = Eşleştirmeyi kaldır
agents-row-unpair-label = Eşleştirmeyi kaldır: { $agent }
# The agent page's Back button, which names the category it goes back to.
agents-page-back = Ajanlar
# The window's title while an agent's page shows.
agents-page-title = { $agent } · Ayarlar
# The name of the part of an agent's page that holds its permissions.
agents-page-permissions = İzinler
# The name of the part of an agent's page that holds the button below.
agents-page-unpair-section = Eşleştirmeyi kaldır
agents-page-unpair-note = Eşleştirmeyi kaldırmak ajanın bağlantısını keser ve izinlerini siler.
agents-page-unpair = { $agent } eşleştirmesini kaldır
agents-unpair-title = { $agent } eşleştirmesi kaldırılsın mı?
agents-unpair-body = { $agent } bağlantısı şimdi kesilir ve { -brand-short-name } ajanın izinlerini siler. Ajanın { -brand-short-name } tarayıcısını yeniden kullanabilmesi için yeniden eşleştirilmesi gerekir.
agents-unpair-ok = Eşleştirmeyi kaldır
#   $count (Number) - How many Workspaces the agent has.
agents-unpair-delete-workspaces =
    { $count ->
        [one] Bu ajanın Workspace’ini ve Workspace’teki sekmeleri de sil
       *[other] Bu ajanın { $count } Workspace’ini ve Workspace’lerdeki sekmeleri de sil
    }
agents-unpaired = { $agent } eşleştirmesi kaldırıldı. Ajanın bağlantısı kapatıldı.
# Stands where a Workspace's name would, for one with no name.
agents-workspace-untitled = Adsız Workspace

## An agent's page: what the agent can do on every site.

# An answer to a setting of an agent's permissions.
agents-setting-ask = Sor
agents-setting-allow = İzin ver
agents-setting-deny = Reddet
agents-every-site = Her site
agents-every-site-note = Aşağıda kendi kuralı olan bir site, kuralın değiştirdiği her ayar için o kurala uyar.
agents-open-name = Sayfa açma
agents-open-every-label = Her sitede sayfa açma
agents-open-every-ask = Ajan bir siteyi ilk kez açtığında { -brand-short-name } size sorar ve yanıtınız o sitenin kendi kuralı olur.
agents-open-every-allow = Ajan bir sitenin sayfalarını sormadan açar ve okur. Bu cihazdaki bir hizmet veya yerel ağınızdaki başka bir cihaz bunun dışındadır.
agents-open-every-deny = Ajan, kendi kuralı olmayan bir siteyi açamaz.
agents-changes-name = Değişiklik yapma
agents-changes-every-label = Her sitede değişiklik yapma
agents-changes-every-ask = Ajan bir sitede form göndermeden veya başka bir değişiklik yapmadan önce { -brand-short-name } size sorar.
agents-changes-every-allow = Ajan bir sitede sormadan form gönderir ve başka değişiklikler yapar.
agents-changes-every-deny = Ajan bir sitede form gönderemez ve başka değişiklik yapamaz.
agents-tools-heading = Site araçları
agents-tools-label = Bu ajan için site araçları
agents-tools-off = Kapalı
agents-tools-ask = Sor
agents-tools-on = Açık
# Under the Site tools setting, for each of its answers.
agents-tools-off-note = Kapalı: Bu ajan hiçbir sitenin araçlarını görmez. { -brand-short-name }, bu ajanın site bazındaki ayarlarını ve hatırlanan araçlarını saklar.
agents-tools-ask-note = Sor: { -brand-short-name }, bu ajanın yaptığı her araç çağrısından önce size sorar. Aşağıdaki bir site kuralı o sitenin araçlarına izin verebilir veya araçları engelleyebilir.
agents-tools-on-note = Açık: Araç çağrıları sitenin erişim düzeyine uyar. Hatırlanan araçlar sormadan çalışır. Aşağıdaki bir site kuralı o sitenin araçlarına izin verebilir veya araçları engelleyebilir.
# Stands for the Site tools setting while sites can't offer tools. The quoted
# words are agents-page-tools-switch.
agents-tools-hint = Bu ajanın sitelerin sunduğu araçları kullanabilmesi için “Siteler ajanlara araç sunabilsin” ayarını açın.
agents-tools-hint-go = Ayarlar › Ajanlar’a git
agents-notes-heading = Markup notları
agents-notes-remove-label = Ajanın eklemediği notları kaldırma
agents-notes-remove-what = Ajanın sizin, başkalarının veya diğer ajanların eklediği notları kaldırıp kaldıramayacağı.

## An agent's page: the list of sites with their own rules.
## Variables:
##   $site (String) - A rule's site or address, such as "example.com".

agents-rules-heading = Kendi kuralı olan siteler
agents-rules-add = Site ekle
agents-rules-empty-title = Henüz site kuralı yok
agents-rules-empty-body = { -brand-short-name } sorularına verdiğiniz yanıtlar burada kural olarak görünür.
agents-rules-search = Site kuralı bul
# The name of the choice of which rules the list shows.
agents-rules-filter = Göster
agents-rules-filter-all = Tüm kurallar
agents-rules-filter-open-allowed = Sayfa açmaya izin verilenler
agents-rules-filter-open-denied = Sayfa açması reddedilenler
agents-rules-filter-changes-allowed = Değişiklik yapmaya izin verilenler
agents-rules-filter-changes-denied = Değişiklik yapması reddedilenler
agents-rules-filter-files = Dosya, geliştirici araçları veya uygulama kuralı olanlar
agents-rules-filter-tools = Site araçlarına izin verilenler
#   $query (String) - What the user typed in the search.
agents-rules-no-match = “{ $query }” ile eşleşen kural yok.
agents-rules-none-of-kind = Bu türde kural yok.
agents-rules-clear = Temizle
#   $count (Number) - How many more rules the list holds.
agents-rules-show-more = { $count } kural daha göster
# A mark on a rule the user added since the page opened.
agents-rule-just-added = Yeni eklendi
# Opens a rule's settings.
agents-rule-change = Kuralı değiştir
agents-rule-label = { $site } kuralı
agents-rule-remove = Kuralı kaldır
agents-rule-remove-label = { $site } kuralını kaldır
agents-rule-removed = { $site } kuralı kaldırıldı. Artık orada varsayılan geçerli.
#   $parent (String) - The site that $site is an address of.
agents-rule-removed-parent = { $site } kuralı kaldırıldı. Artık orada { $parent } kuralı geçerli.
agents-not-saved = { -brand-short-name } bu değişikliği kaydedemedi.

## What a rule's row says the rule changes, in one sentence. The sentence
## lists what the agent can do, what it can't, or both.
## Variables:
##   $can (String) - What the agent can do: the agents-rule-can messages
##     below, joined as the language lists things with "and".
##   $cannot (String) - What the agent can't do: the agents-rule-cannot
##     messages below, joined as the language lists things with "or".
##   $count (Number) - How many folders or apps.

agents-rule-summary-can = Ajanın yapabildikleri: { $can }.
agents-rule-summary-cannot = Ajanın yapamadıkları: { $cannot }.
agents-rule-summary-both = Ajanın yapabildikleri: { $can }. Yapamadıkları: { $cannot }.
agents-rule-can-open = sitenin sayfalarını açma
agents-rule-cannot-open = sitenin sayfalarını açma
agents-rule-can-changes = değişiklik yapma
agents-rule-cannot-changes = değişiklik yapma
agents-rule-can-download = dosya indirme
agents-rule-cannot-download = dosya indirme
agents-rule-can-upload =
    { $count ->
        [one] { $count } klasörden dosya yükleme
       *[other] { $count } klasörden dosya yükleme
    }
agents-rule-cannot-upload = dosya yükleme
agents-rule-can-devtools = geliştirici araçlarını kullanma
agents-rule-cannot-devtools = geliştirici araçlarını kullanma
agents-rule-can-markup = Markup notlarını kullanma
agents-rule-cannot-markup = Markup notlarını kullanma
agents-rule-can-apps =
    { $count ->
        [one] { $count } başka uygulamayı açma
       *[other] { $count } başka uygulamayı açma
    }
agents-rule-cannot-apps =
    { $count ->
        [one] { $count } başka uygulamayı açma
       *[other] { $count } başka uygulamayı açma
    }
agents-rule-cannot-any-app = başka uygulamaları açma
agents-rule-can-tools = sitenin araçlarını kullanma
agents-rule-cannot-tools = sitenin araçlarını kullanma
#   $count (Number) - How many of the site's tools run without asking.
agents-rule-summary-remembered = { -brand-short-name } sitenin { $count } aracını hatırlıyor.

## A rule's settings. Each has its name, what it decides, and the name a
## screen reader gives its control.
## Variables:
##   $site (String) - The rule's site or address.

# An answer to Open pages or Make changes in a site's rule. The answers in
# brackets are agents-setting-ask, agents-setting-allow and
# agents-setting-deny.
#   $answer (String) - Every site's answer: "ask", "allow" or "deny".
agents-rule-same-as-every =
    Her siteyle aynı ({ $answer ->
        [allow] İzin ver
        [deny] Reddet
       *[ask] Sor
    })
agents-rule-open-what = Ajanın sitenin sayfalarını açıp okuyabileceğini belirler.
agents-rule-open-label = { $site } sitesinde sayfa açma
agents-rule-changes-what = Ajanın sitede form gönderip başka değişiklikler yapabileceğini belirler.
agents-rule-changes-label = { $site } sitesinde değişiklik yapma
agents-rule-downloads-name = İndirmeler
agents-rule-downloads-what = Ajanın siteden bu cihaza dosya kaydedebileceğini belirler.
agents-rule-downloads-label = { $site } sitesinde indirmeler
agents-rule-uploads-name = Yüklemeler
agents-rule-uploads-what = Ajanın bu cihazdan siteye dosya gönderebileceğini belirler.
agents-rule-uploads-label = { $site } sitesinde yüklemeler
#   $count (Number) - How many folders the agent can upload from.
agents-rule-uploads-allow-from =
    { $count ->
        [one] { $count } klasörden izin ver
       *[other] { $count } klasörden izin ver
    }
agents-rule-devtools-name = Geliştirici araçları
agents-rule-devtools-what = Ajanın site sayfalarının konsol mesajlarını ve ağ trafiğini okuyabileceğini ve bu sayfalarda betik çalıştırabileceğini belirler.
agents-rule-devtools-label = { $site } sitesinde geliştirici araçları
agents-rule-markup-name = Markup notları
agents-rule-markup-what = Ajanın site sayfalarındaki notları okuyabileceğini, not ve yanıt ekleyebileceğini, yapılacakları tamamlandı olarak işaretleyebileceğini ve kendi notlarını kaldırabileceğini belirler.
agents-rule-markup-label = { $site } sitesinde Markup notları
agents-rule-apps-name = Uygulamalar
agents-rule-apps-what = Ajanın sitedeki bağlantıları Zoom gibi başka bir uygulamada açabileceğini belirler.
agents-rule-apps-label = { $site } sitesinde uygulamalar
# An answer to Apps: the site has asked to open this many kinds of link.
#   $count (Number)
agents-rule-apps-count =
    { $count ->
        [one] { $count } uygulama
       *[other] { $count } uygulama
    }
#   $scheme (String) - The kind of link, such as "zoommtg" or "mailto".
agents-rule-app-links-label = { $site } sitesindeki { $scheme } bağlantıları
agents-rule-tools-name = Site araçları
agents-rule-tools-what = Ajanın, sitenin ajanlara sunduğu araçları kullanabileceğini belirler.
agents-rule-tools-label = { $site } sitesinde site araçları
agents-rule-tools-allowed = İzin verildi
agents-rule-tools-blocked = Engellendi
agents-rule-tools-cannot-open = Ajan { $site } sitesini açamadığı için { $site } ajana araç sunamaz.
#   $count (Number) - How many remembered tools the change forgot.
agents-rule-tools-blocked-forgot =
    { $count ->
        [one] { $site } sitesindeki araçlar engellendi. Hatırlanan { $count } araç unutuldu.
       *[other] { $site } sitesindeki araçlar engellendi. Hatırlanan { $count } araç unutuldu.
    }
agents-rule-tools-forgot =
    { $count ->
        [one] { $site } sitesinde hatırlanan { $count } araç unutuldu.
       *[other] { $site } sitesinde hatırlanan { $count } araç unutuldu.
    }

## The tools a rule remembers, which run without asking, and the folders it
## allows uploads from.
## Variables:
##   $site (String) - The rule's site or address.
##   $tool (String) - A tool's name, as the site wrote it.
##   $path (String) - A folder, as a path.

agents-remembered-title = Hatırlanan araçlar
agents-remembered-label = { $site } sitesinde hatırlanan araçlar
# "Always allow" is the answer agents-ask-tool-always-allow, and "On" is
# agents-tools-on.
agents-remembered-none = Henüz yok. Bir aracın sorusunda “Her zaman izin ver”i seçtiğinizde { -brand-short-name } o aracı hatırlar. Soru, bu ajanın “Site araçları” ayarı “Açık” olduğunda görünür.
agents-remembered-only-on = { -brand-short-name }, hatırlanan araçları yalnızca bu ajanın “Site araçları” ayarı “Açık” olduğunda kullanır.
agents-remembered-remove-label = { $tool } aracını { $site } sitesinden kaldır
agents-remembered-forgot = { $site } sitesindeki { $tool } aracı unutuldu. { -brand-short-name } bir dahaki sefere sorar.
agents-upload-folders-title = Yükleme klasörleri
agents-upload-folders-label = { $site } sitesinin yükleme klasörleri
agents-upload-folder-remove-label = { $path } klasörünü { $site } sitesinden kaldır
# After a folder's path, which stands before it.
agents-upload-folder-with-subfolders = ve içindeki klasörler
agents-upload-folder-only = yalnızca bu klasör
# A button that stops uploads from the folders inside a folder.
agents-upload-folder-narrow = Yalnızca bu klasör
agents-upload-folder-narrow-label = Yalnızca doğrudan { $path } içindeki dosyalara izin ver

## The row that adds a site's rule to an agent.
## Variables:
##   $name (String) - The site or address the rule will be saved for.
##   $site (String) - The site the typed address belongs to.
##   $host (String) - The address the user typed.

agents-add-label = Site veya adres
agents-add-name = Site kuralı ekle
agents-add-error = ebay.co.uk gibi bir site girin veya bir adres yapıştırın.
agents-add-open-label = Yeni sitede sayfa açma
agents-add-open-allow = Sayfa açma: İzin ver
agents-add-open-deny = Sayfa açma: Reddet
# The name of the choice between the typed address and its whole site.
agents-add-scope-label = Geçerli olduğu yer
agents-add-scope-site = Tüm site
agents-add-empty = Bir site yazın veya ajanın sekmesinden bir adres yapıştırın.
agents-add-exists = { $name } için zaten bir kural var.
agents-add-show-rule = Kuralı göster
agents-add-covers-host = Kural { $name } adresini ve altındaki her adresi kapsar.
agents-add-covers-suffix = Kural yalnızca { $site } adresini kapsar. { $site } altındaki her sitenin, örneğin example.{ $site } sitesinin kendi kuralları olur.
agents-add-covers-site = Kural { $site } sitesini ve altındaki her adresi kapsar.
agents-add-covers-site-example = Kural { $site } sitesini ve www.{ $site } gibi altındaki her adresi kapsar.
agents-add-covers-site-unless = Kural { $site } sitesini ve kendi kuralı olmayan, altındaki her adresi kapsar.
agents-add-covers-site-example-unless = Kural { $site } sitesini ve kendi kuralı olmayan, www.{ $site } gibi altındaki her adresi kapsar.
# Stands before one of the four sentences above.
agents-add-part-of = { $host }, { $site } sitesinin bir parçasıdır.
agents-added = { $name } eklendi.

## Settings › Agents: access through Tailscale. A tailnet is the private
## network Tailscale makes of a person's devices.

agents-tailnet-connected = Açık. { $tailnet } ağına bağlı.
#   $tailnet (String) - The tailnet's name, such as "example.ts.net".
#   $login (String) - The Tailscale account, such as an email address.
agents-tailnet-connected-as = Açık. { $tailnet } ağına { $login } hesabıyla bağlı.
agents-tailnet-connecting = Tailnet’inize bağlanılıyor…
agents-tailnet-failed = { -brand-short-name } Tailscale yardımcısı tailnet’inize bağlanamadı.
agents-tailnet-sign-in = Tailscale’e giriş yap
agents-tailnet-sign-in-key = Kimlik doğrulama anahtarı dosyasıyla giriş yap…
agents-tailnet-sign-in-failed = { -brand-short-name }, Tailscale’den giriş bağlantısı alamadı. Yeniden deneyin.
# The title of the window that chooses the file.
agents-tailnet-key-pick = Bir Tailscale kimlik doğrulama anahtarı dosyası seçin
agents-tailnet-key-failed = { -brand-short-name } kimlik doğrulama anahtarıyla giriş yapamadı. Yeniden deneyin.
agents-tailnet-turn-on-failed = Tailscale üzerinden ajan erişimi açılamadı. Bu cihazın, oturum açtığınızda { -brand-short-name } Tailscale yardımcısının başlamasına izin verdiğini kontrol edip yeniden deneyin.
agents-tailnet-turn-off-failed = { -brand-short-name }, Tailscale üzerinden ajan erişimini tamamen kapatamadı. Yeniden deneyin.
agents-tailnet-off-title = Tailscale üzerinden ajan erişimi kapatılsın mı?
# "Tailscale details" and "Advanced" are parts of the settings.
agents-tailnet-off-body = { -brand-short-name } tailnet’inizden ayrılır, oturumu ve “Tailscale ayrıntıları”ndaki her ayarı siler: kimlerin bağlanabileceği, ajanların sitelerde neler yapabileceği, “Gelişmiş” bölümündeki siteler ve bağlanmış uygulamalar.
agents-tailnet-off-ok = Kapat ve sil
agents-tailnet-helper-note = { -brand-short-name } Tailscale yardımcısı, siz { -brand-short-name } uygulamasından çıktıktan sonra da Tailscale üzerinden ajan erişimini açık tutar ve bu cihazda oturum açtığınızda yeniden başlar.
agents-tailnet-save-failed = { -brand-short-name } değişikliği kaydedemedi. Yeniden deneyin.
agents-tailnet-list-not-sent = { -brand-short-name } değişikliği kaydetti ama { -brand-short-name } Tailscale yardımcısı, kimlerin bağlanabileceğini gösteren yeni listeyi almadı. Yeniden deneyin.

## Tailscale access: the address agents reach { -brand-short-name } at, and
## how to set an AI app up with it.
## Variables:
##   $app (String) - An AI app's name, such as "Cursor", or
##     agents-tailnet-app-other.

agents-tailnet-address-intro = Tailnet’inizdeki ajanlar { -brand-short-name } tarayıcısına şu adresten ulaşabilir:
agents-tailnet-address-label = { -brand-short-name } tailnet adresi
agents-tailnet-address-copy-label = { -brand-short-name } tailnet adresini kopyala
agents-tailnet-copy = Kopyala
agents-tailnet-apps-setup = Yapay zekâ uygulamaları için kurulum yönergeleri
agents-tailnet-app-claude-code-note = Bu komutu bir terminalde çalıştırın.
agents-tailnet-app-cursor-note = Bunu Cursor’ın mcp.json dosyasına ekleyin.
agents-tailnet-app-codex-note = Bunu Codex’in config.toml dosyasına ekleyin.
# Stands where an app's name would.
agents-tailnet-app-other = Diğer uygulamalar
agents-tailnet-app-other-note = Yalnızca yerel MCP sunucuları çalıştıran bir uygulamada, bu komutu çalıştıran bir sunucu ekleyin.
agents-tailnet-config-label = Yapılandırma: { $app }
agents-tailnet-config-copy-label = Yapılandırmayı kopyala: { $app }

## Tailscale access: who can connect.
## Variables:
##   $login (String) - A Tailscale account, such as an email address.
##   $tag (String) - A tag Tailscale gives devices, such as "server".
##   $count (Number)

agents-tailnet-who-heading = Kimler bağlanabilir
agents-tailnet-who-people = Şu kişilerin cihazları
agents-tailnet-who-devices = Ayrıca şu cihazlar
agents-tailnet-who-select-all = Tümünü seç
agents-tailnet-who-select-none = Hiçbiri
agents-tailnet-who-you = Siz
agents-tailnet-who-you-login = Siz ({ $login })
agents-tailnet-who-tag = { $tag } etiketli cihazlar
#   $count (Number) - How many devices have the tag.
agents-tailnet-who-tag-count = { $tag } etiketli cihazlar ({ $count })
# On a dropdown's button with nothing picked.
agents-tailnet-picked-none = Hiçbiri
agents-tailnet-picked-none-added = Eklenen yok
# On a dropdown's button with several picked: how many of each kind.
agents-tailnet-picked-people =
    { $count ->
        [one] { $count } kişi
       *[other] { $count } kişi
    }
agents-tailnet-picked-tags =
    { $count ->
        [one] { $count } etiket
       *[other] { $count } etiket
    }
agents-tailnet-picked-devices =
    { $count ->
        [one] { $count } cihaz
       *[other] { $count } cihaz
    }
# Two or three of the counts above.
#   $first, $second, $third (String)
agents-tailnet-picked-two = { $first } ve { $second }
agents-tailnet-picked-three = { $first }, { $second } ve { $third }
agents-tailnet-tag-warning = Sonradan eklenenler de dahil, bu etikete sahip her cihaz bağlanabilir.
agents-tailnet-user-warning = Bu kişinin cihazları sizin cihazlarınızla aynı erişime sahip olur.

## Tailscale access: what agents can do on sites.
## Variables:
##   $folder (String) - A folder, as a path.

agents-tailnet-rules-heading = Ajanlar sitelerde neler yapabilir
agents-tailnet-access-full = Okuma ve işlem yapma
agents-tailnet-access-full-description = Ajanlar engellemediğiniz her siteyi açabilir, tıklayabilir, yazabilir ve form gönderebilir.
agents-tailnet-access-read-only = Yalnızca okuma
agents-tailnet-access-read-only-description = Ajanlar engellemediğiniz her siteyi açabilir ve sitenin sayfalarını okuyabilir ama asla tıklayamaz, yazamaz veya form gönderemez.
agents-tailnet-downloads-switch = Ajanlar dosya indirebilsin
agents-tailnet-uploads-switch = Ajanlar seçilen bir klasörden dosya yükleyebilsin
# The title of the window that chooses the folder.
agents-tailnet-uploads-pick = Ajanların dosya yükleyebileceği klasörü seçin
agents-tailnet-uploads-folder = Ajanlar şu klasörden dosya yükleyebilir: { $folder }.
agents-tailnet-devtools-switch = Ajanlar geliştirici araçlarını kullanabilsin
agents-tailnet-isolated-switch = Ajanlar yalıtılmış bir Workspace’te çalışsın
agents-tailnet-isolated-note = Yalıtılmış bir Workspace’in kendi oturumları ve çerezleri vardır, bu yüzden ajanlar sizinkileri kullanamaz.
agents-tailnet-combination-warning = Ajanlar sitelerde sizin oturumlarınızla işlem yapar. Bu yüzden bir ajanın okuduğu herhangi bir sayfa, kimse izlemezken ajanı kandırıp hesaplarınızda işlem yaptırabilir.

## Tailscale access: the sites with settings of their own, the sites agents
## can't open, and the dialog that adds or edits one.
## Variables:
##   $site (String) - The site or address, such as "example.com".

agents-tailnet-sites-use-heading = Ajanların kullanabileceği siteler
agents-tailnet-sites-use-empty = Ajanlar her sitede yukarıdaki ayarlara uyar. Bir siteye kendi ayarlarını vermek için site ekleyin.
agents-tailnet-sites-local-note = Ajanların yerel ağınızdaki bir cihaza ulaşabilmesi için cihazın adresini ekleyin, örneğin 192.168.1.7.
agents-tailnet-sites-blocked-heading = Ajanların açamayacağı siteler
agents-tailnet-sites-blocked-empty = Engellenen site yok.
agents-tailnet-sites-add = Site ekle…
agents-tailnet-sites-edit = Düzenle…
agents-tailnet-sites-edit-label = Düzenle: { $site }
agents-tailnet-sites-remove = Kaldır
agents-tailnet-sites-remove-label = Kaldır: { $site }
# A site's settings in one sentence, under its name.
#   $level (String) - agents-tailnet-access-full or
#     agents-tailnet-access-read-only.
#   $allowed (String) - The agents-tailnet-site-can messages below, joined
#     as the language lists things with "and".
agents-tailnet-site-summary = { $level }. Ajanların yapabildikleri: { $allowed }.
agents-tailnet-site-summary-none = { $level }. İndirme, yükleme veya geliştirici araçları yok.
agents-tailnet-site-can-download = dosya indirme
#   $folder (String) - A folder, as a path.
agents-tailnet-site-can-upload = { $folder } klasöründen dosya yükleme
agents-tailnet-site-can-devtools = sitede geliştirici araçlarını kullanma
agents-tailnet-dialog-use-title = Ajanların kullanabileceği siteler
agents-tailnet-dialog-blocked-title = Ajanların açamayacağı siteler
agents-tailnet-dialog-site = Site
agents-tailnet-dialog-site-error = example.com gibi bir site veya 192.168.1.7 gibi bir adres girin.
agents-tailnet-dialog-access = Erişim
agents-tailnet-dialog-downloads = İndirmeler
agents-tailnet-dialog-uploads = Yüklemeler
agents-tailnet-dialog-devtools = Geliştirici araçları
agents-tailnet-dialog-allow = İzin ver
agents-tailnet-dialog-deny = Reddet
agents-tailnet-dialog-add = Ekle
agents-tailnet-dialog-save = Kaydet
agents-tailnet-dialog-cancel = Vazgeç

## Tailscale access: the apps that have connected.
## Variables:
##   $name (String) - An app and its device, from agents-tailnet-entry-name.
##   $count (Number) - How many Workspaces the app has.

agents-tailnet-entries-heading = Bağlanmış uygulamalar
agents-tailnet-entries-empty = Henüz hiçbir uygulama bağlanmadı.
#   $client (String) - The AI app's name.
#   $device (String) - The name of the device the app runs on.
agents-tailnet-entry-name = { $client } ({ $device })
agents-tailnet-entry-workspaces =
    { $count ->
        [one] { $count } Workspace
       *[other] { $count } Workspace
    }
agents-tailnet-entry-stop = Durdur
agents-tailnet-entry-stop-label = Durdur: { $name }
agents-tailnet-entry-resume = Devam ettir
agents-tailnet-entry-resume-label = Devam ettir: { $name }
agents-tailnet-entry-delete = Workspace’leri sil
agents-tailnet-entry-delete-label = Workspace’lerini sil: { $name }
agents-tailnet-delete-title =
    { $count ->
        [one] { $name } uygulamasının Workspace’i silinsin mi?
       *[other] { $name } uygulamasının { $count } Workspace’i silinsin mi?
    }
agents-tailnet-delete-body =
    { $count ->
        [one] { -brand-short-name }, Workspace’teki her sekmeyi de siler.
       *[other] { -brand-short-name }, Workspace’lerdeki her sekmeyi de siler.
    }
agents-tailnet-delete-ok = Sil

## Settings' cards for connecting an AI app and for the paired agents, where
## Settings' own markup holds the words.

agents-clients-heading = Yapay zekâ uygulaması bağla
# The name of the fold that holds the instructions.
agents-clients-setup =
    .label = Yapay zekâ uygulamaları için kurulum yönergeleri
# Connect is the button beside each app in the list.
agents-clients-note = “Bağla”, { -brand-short-name } tarayıcısını bir uygulamanın ayarlarına ekler. Böylece ajan erişimi açıkken uygulama { -brand-short-name } tarayıcısını kullanabilir.
agents-clients-other-heading = Diğer uygulamalar
# "sval" is the server's name as typed and stays as it is.
agents-clients-other-note = Yerel MCP sunucuları çalıştıran başka bir uygulamada, bu dosyayı çalıştıran sval adlı bir sunucu ekleyin veya bu JSON’u uygulamanın yapılandırmasına yapıştırın.
# The name of the field that shows where the sval-mcp file is.
agents-clients-path =
    .aria-label = sval-mcp yolu
agents-clients-copy-path = Kopyala
# The name of the field that shows the JSON.
agents-clients-json =
    .aria-label = { -brand-short-name } için MCP yapılandırması
agents-clients-copy-json = JSON’u kopyala
agents-paired-heading = Eşleştirilmiş ajanlar
agents-paired-off = Ajan erişimi kapalı. Eşleştirilmiş ajanlarınızı görmek ve değiştirmek için ajan erişimini açın. { -brand-short-name }, ajanların eşleştirmelerini ve izinlerini saklar.
agents-paired-loading = Ajanlar yükleniyor…
# The name of the fold that holds the Tailscale connection's details.
agents-tailnet-details =
    .label = Tailscale ayrıntıları
