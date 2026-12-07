// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import CryptoKit
import Foundation
import WebKit

/// Ad blocking on the iPhone (mobile spec §4.1). The synced level picks the
/// desktop's lists, which are downloaded from their publishers, converted
/// into WebKit's content rules (`contentRules`) and compiled. My filters and
/// the allowed domains sync and apply as on the desktop.
@MainActor
@Observable
final class ContentBlocker {
    /// The compiled rule lists a page chooses from by its site's protections
    /// (`Page.useRules`).
    struct Rules {
        /// The level's lists but `lastLists`, with My filters' exceptions.
        var lists: [WKContentRuleList] = []
        /// `lastLists`, with My filters' exceptions.
        var last: [WKContentRuleList] = []
        /// My filters, with the level's exceptions, compiled apart so that a
        /// line added to them compiles this small list alone
        /// (`exceptionLines`).
        var mine: [WKContentRuleList] = []
        /// My filters' page rules alone, for a page the lists skip.
        var own: [WKContentRuleList] = []
        /// The scripts of a site with JavaScript off, stopped in its frames
        /// on any page (`scriptRules`).
        var scripts: WKContentRuleList?
        /// The lists' scriptlets, which a page runs in each document
        /// (`Page.runScriptlets`), or none while page rules are off or no
        /// scriptlet library has been fetched.
        var scriptlets: Scriptlets?

        /// The lists a page blocks with, in order: the level's and My
        /// filters' where its site has protections on, My filters' page
        /// rules alone where it hasn't or no list runs, and
        /// the scripts' everywhere.
        func installed(protected: Bool) -> [WKContentRuleList] {
            let level = lists + last
            return (protected && !level.isEmpty ? level + mine : own) + (scripts.map { [$0] } ?? [])
        }

        /// The lists of each part, named apart so that each part is
        /// compiled, kept and looked up on its own.
        enum Part: CaseIterable, Sendable {
            case lists, last, mine, own

            var field: WritableKeyPath<Rules, [WKContentRuleList]> {
                switch self {
                case .lists: \.lists
                case .last: \.last
                case .mine: \.mine
                case .own: \.own
                }
            }

            /// The identifiers' prefix. Each list is kept in a store of its
            /// own, named by its identifier (`ContentBlocker.store(for:)`).
            var prefix: String {
                switch self {
                case .lists: "sval-lists-"
                case .last: "sval-last-"
                case .mine: "sval-mine-"
                case .own: "sval-own-"
                }
            }
        }
    }

    /// What one part's rules are made from: `key` names the inputs and
    /// `convert` makes the rules.
    struct PartInputs: Sendable {
        let part: Rules.Part
        let key: String
        let convert: @Sendable () -> ContentRules
    }

    @ObservationIgnored private(set) var rules = Rules()
    /// The lists' request blocking, for what the app fetches itself, or none
    /// while no list runs.
    @ObservationIgnored private(set) var requests: RequestBlocker?
    @ObservationIgnored private var requestsGeneration = 0
    @ObservationIgnored var onChange: (@MainActor () -> Void)?
    /// Whether new rules are being compiled, which takes a few seconds.
    private(set) var applying = false

    /// Names what the lists' rules were last made from
    /// (`BlockerLists.key`).
    @ObservationIgnored private(set) var inputsKey: String?
    @ObservationIgnored private var working: Task<Void, Never>?
    /// The inputs given while a check runs, which it checks once done.
    @ObservationIgnored private var pending: BlockerInputs?
    /// The inputs last given, which a list falling due is checked with.
    @ObservationIgnored private var given: BlockerInputs?
    /// When each list's last download failed.
    @ObservationIgnored private var failedAt: [String: Date] = [:]
    @ObservationIgnored private var dueCheck: Task<Void, Never>?
    /// Where the downloaded lists are kept.
    private let directory: URL
    /// The scriptlet library as last fetched (`ScriptletLibrary`), which
    /// takes the place of the one read from the lists' folder at launch.
    @ObservationIgnored private var library: String?
    @ObservationIgnored private var libraryRead: Task<String?, Never>?
    /// When the library's last fetch failed, which waits `retryAfter`
    /// before the next, as a list does.
    @ObservationIgnored private var libraryFailedAt: Date?
    /// Whether a check set the scriptlets this launch, which the ones the
    /// last launch ran never replace.
    @ObservationIgnored private var scriptletsSet = false
    /// What a list's publisher answered, asked with the validators of the
    /// copy kept, if any.
    enum Fetched: Sendable, Equatable {
        case changed(Data, Validators)
        case unchanged
        case failed
    }
    /// A kept copy's `ETag` and `Last-Modified`, sent back so that an
    /// unchanged list is answered with a 304 and no body.
    struct Validators: Codable, Sendable, Equatable {
        var etag: String?
        var lastModified: String?
    }
    typealias Download = @Sendable (URL, Validators?) async -> Fetched
    private let download: Download
    /// How a list the user added is fetched (`fetch`'s `redirects`).
    private let downloadAdded: Download
    /// The addresses of the lists added on another device that the user
    /// allowed on this iPhone (`BlockingLevel.lists`). Kept on this iPhone
    /// alone, as the desktop keeps its own.
    private(set) var allowedHere: Set<String>
    private static let allowedHereKey = "blocking.allowedHere"
    @ObservationIgnored private var scriptsKey: String?
    @ObservationIgnored private var scriptsWork: Task<Void, Never>?
    /// Whether the script rules were set from a compile this launch, which
    /// the lists looked up at launch never replace.
    @ObservationIgnored private var scriptsSet = false
    /// Where the compiled rule lists are kept across launches, one store
    /// to a list. WebKit compiles the lists of one store one at a time, on
    /// a queue it keeps for the store's path
    /// (`API::ContentRuleListStore`), so lists in stores of their own
    /// compile at once.
    private let stores: URL
    @ObservationIgnored private var opened: [String: WKContentRuleListStore] = [:]
    /// Where each part's key and count, and what was last applied, are kept.
    private let defaults: UserDefaults
    /// Whether the launch's lookup of the lists last applied has ended,
    /// with them applied or none to find, or a check has applied rules. A
    /// page made before then waits (`Page.loadsUnder`), so no document
    /// loads before lists compiled at an earlier launch are installed.
    @ObservationIgnored private(set) var ready = false
    @ObservationIgnored private var readyWaiters: [CheckedContinuation<Void, Never>] = []

    nonisolated static let levelKey = "browser.sval.adblock.level"
    /// Custom's lists: a setting each, this branch and the list's id, `true`
    /// (`SvalBlocking.sys.mjs`'s `CUSTOM_LIST_BRANCH`).
    nonisolated static let customListBranch = "browser.sval.adblock.customList."
    /// The curated level Custom started from, or nothing.
    nonisolated static let customFromKey = "browser.sval.adblock.customFrom"
    /// The lists the user added by address: a setting each, this branch and
    /// the list's id, holding `{url, category}` as JSON
    /// (`SvalBlockingLists.sys.mjs`'s `USER_LIST_BRANCH`).
    nonisolated static let userListBranch = "browser.sval.adblock.userList."
    nonisolated static let userListPrefix = "sval-user-"
    nonisolated static let pageRulesKey = "browser.sval.adblock.pageRules"
    nonisolated static let allowedBranch = "browser.sval.adblock.allowedDomain."

    /// How long a list is used before it is fetched again when its
    /// `! Expires:` line names no lifetime, and the bounds a named one is
    /// held to: the desktop's (`SvalBlockingLists.sys.mjs`'s
    /// `DEFAULT_LIFETIME`, `MIN_LIFETIME` and `MAX_LIFETIME`).
    nonisolated static let defaultListLifetime: TimeInterval = 4 * 24 * 60 * 60
    nonisolated static let listLifetimes: ClosedRange<TimeInterval> = 12 * 60 * 60 ... 14 * 24 * 60 * 60
    /// How long a list whose download failed waits before the next try.
    nonisolated static let retryAfter: TimeInterval = 60 * 60
    private static let scriptsId = "sval-scripts"

    /// The level's lists that compile in a part of their own, after the
    /// others are applied: malware-filter's, the largest lists, which their
    /// publisher rewrites every 12 hours (`! Expires:` in each).
    nonisolated static let lastLists: Set<String> = ["sval-curben-urlhaus", "sval-curben-phishing"]

    /// Each part's prefix and its rule count as last applied, which a
    /// launch looks up before the check reads any list.
    private static let appliedKey = "contentRules.applied"
    /// Whether the script rules were last applied with a list.
    private static let scriptsAppliedKey = "contentRules.scripts.applied"

    /// `formerStore` is a store that may hold lists an earlier build
    /// compiled, which are removed.
    init(directory: URL = URL.cachesDirectory.appending(path: "blocklists", directoryHint: .isDirectory),
         download: @escaping Download = { await ContentBlocker.fetch($0, $1) },
         downloadAdded: Download? = nil,
         stores: URL = URL.applicationSupportDirectory.appending(path: "ContentRuleLists", directoryHint: .isDirectory),
         defaults: UserDefaults = .standard, formerStore: WKContentRuleListStore? = nil) {
        self.directory = directory
        self.download = download
        self.downloadAdded = downloadAdded ?? { await ContentBlocker.fetch($0, $1, redirects: false) }
        self.stores = stores
        self.defaults = defaults
        allowedHere = Set(defaults.stringArray(forKey: Self.allowedHereKey) ?? [])
        Task { [weak self] in await self?.restoreApplied() }
        if let formerStore {
            Task { await Self.removeLists(from: formerStore) }
        }
    }

    /// Allows the list the user added at `address` on this iPhone, so it
    /// downloads here.
    func allowHere(_ address: String) {
        guard !allowedHere.contains(address) else { return }
        allowedHere.insert(address)
        defaults.set(allowedHere.sorted(), forKey: Self.allowedHereKey)
    }

    /// Removes the lists Sval compiled into `store`.
    static func removeLists(from store: WKContentRuleListStore) async {
        for id in await store.availableIdentifiers() ?? [] where id.hasPrefix("sval-") {
            try? await store.removeContentRuleList(forIdentifier: id)
        }
    }

    /// The store that keeps the list `id`, in a folder of its own under
    /// `stores`. The lists are made again from the downloads, so `stores`
    /// is left out of the backup.
    private func store(for id: String) -> WKContentRuleListStore? {
        if let store = opened[id] { return store }
        let folder = stores.appending(path: id, directoryHint: .isDirectory)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            var root = stores
            try root.setResourceValues(values)
        } catch {
            Diagnostics.log("blocking: a rule list's folder was not made: \(Diagnostics.name(error))")
            return nil
        }
        let store = WKContentRuleListStore(url: folder)
        opened[id] = store
        return store
    }

    /// `url`'s list, asked for only if it changed since the copy that
    /// `validators` came with.
    /// A list the user added is fetched with `redirects` false, as the
    /// desktop fetches one (`SvalBlockingLists.sys.mjs`'s `download`), so
    /// the address the user allowed is the only one asked.
    nonisolated static func fetch(_ url: URL, _ validators: Validators?, redirects: Bool = true) async -> Fetched {
        var request = URLRequest(url: url)
        // The copy kept in `directory` is the cache: URLSession's own would
        // answer a request itself, or revalidate it with validators other
        // than the kept copy's.
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(validators?.etag, forHTTPHeaderField: "If-None-Match")
        request.setValue(validators?.lastModified, forHTTPHeaderField: "If-Modified-Since")
        if !redirects {
            guard let host = url.host(percentEncoded: false),
                  await Task.detached(operation: { resolvesPublic(host) }).value else {
                Diagnostics.log("blocking: an added list's server is not public")
                return .failed
            }
        }
        guard let (data, response) = try? await URLSession.shared.data(for: request,
                                                                       delegate: redirects ? nil : NoRedirects()),
              let response = response as? HTTPURLResponse else { return .failed }
        switch response.statusCode {
        case 200:
            return .changed(data, Validators(etag: response.value(forHTTPHeaderField: "ETag"),
                                             lastModified: response.value(forHTTPHeaderField: "Last-Modified")))
        case 304 where validators != nil: return .unchanged
        default: return .failed
        }
    }

    /// Whether every address `host` resolves to is public, which a list the
    /// user added must be before it is fetched: the desktop refuses a
    /// server in the local or private address space
    /// (`SvalBlockingLists.sys.mjs`'s `download`). URLSession resolves the
    /// name again when it connects, so a name whose answer changes between
    /// the two lookups passes. A name that doesn't resolve is none.
    nonisolated static func resolvesPublic(_ host: String) -> Bool {
        var hints = addrinfo()
        hints.ai_socktype = SOCK_STREAM
        var first: UnsafeMutablePointer<addrinfo>?
        guard getaddrinfo(host, "443", &hints, &first) == 0, let first else { return false }
        defer { freeaddrinfo(first) }
        var found = false
        for entry in sequence(first: first, next: { $0.pointee.ai_next }) {
            guard let address = entry.pointee.ai_addr else { return false }
            let bytes: [UInt8]
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                bytes = address.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
                    withUnsafeBytes(of: $0.pointee.sin_addr) { Array($0) }
                }
            case AF_INET6:
                bytes = address.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) {
                    withUnsafeBytes(of: $0.pointee.sin6_addr) { Array($0) }
                }
            default:
                return false
            }
            guard isPublicAddress(address: Data(bytes)) else { return false }
            found = true
        }
        return found
    }

    /// Returns once `ready`.
    func whenReady() async {
        guard !ready else { return }
        await withCheckedContinuation { readyWaiters.append($0) }
    }

    private func becomeReady() {
        guard !ready else { return }
        ready = true
        let waiters = readyWaiters
        readyWaiters = []
        for waiter in waiters { waiter.resume() }
    }

    /// Applies the lists the last launch applied, by identifier from their
    /// stores. The check that follows finds the same keys and keeps them,
    /// or replaces them as it would any rules. A part with no record, or
    /// with a list gone from its store, is left out, and the first check's
    /// rules for it apply when it ends. With nothing found, pages load at
    /// once.
    private func restoreApplied() async {
        defer { becomeReady() }
        guard !LaunchOption.given("-svalNoBlocking") else { return }
        let counts = defaults.dictionary(forKey: Self.appliedKey) as? [String: Int] ?? [:]
        var next = Rules()
        var found = 0
        for part in Rules.Part.allCases {
            guard let count = counts[part.prefix],
                  let lists = await storedLists(part.prefix, count: count) else { continue }
            next[keyPath: part.field] = lists
            found += 1
        }
        var scripts: WKContentRuleList?
        if defaults.bool(forKey: Self.scriptsAppliedKey) {
            scripts = try? await store(for: Self.scriptsId)?.contentRuleList(forIdentifier: Self.scriptsId)
        }
        // The scriptlets the last launch ran, which a page loaded before the
        // first check ends runs too.
        if let library = await readLibrary() {
            let directory = directory
            let restored = await Task.detached(priority: .userInitiated) {
                ScriptletLibrary.Applied.read(in: directory)?.engine(library: library)
            }.value
            if !scriptletsSet { rules.scriptlets = restored }
        }
        guard !ready, found > 0 || scripts != nil else { return }
        if !scriptsSet { rules.scripts = scripts }
        apply(next)
        Diagnostics.log("blocking: \(Rules.Part.allCases.map { next[keyPath: $0.field].count }.reduce(0, +)) list(s) from the last launch applied")
    }

    /// Brings the rules in line with `inputs`: compiles the script rules at
    /// once when the JavaScript rules changed, then checks the lists' rules
    /// off the main actor and rebuilds them when the level, the page-rules
    /// switch, My filters or the allowed domains changed, or a list is due a
    /// download. Inputs given while a check runs are checked once it is
    /// done.
    func update(_ inputs: BlockerInputs) {
        given = inputs
        updateScripts(inputs)
        guard working == nil else {
            pending = inputs
            return
        }
        working = Task {
            var next: BlockerInputs? = inputs
            while let inputs = next {
                await check(inputs)
                next = pending
                pending = nil
            }
            working = nil
        }
    }

    /// Returns once the check under way, and any asked for meanwhile, are
    /// done.
    func settled() async {
        await working?.value
    }

    private func check(_ inputs: BlockerInputs) async {
        let checking = Signposts.blocker.beginInterval("check")
        defer { Signposts.blocker.endInterval("check", checking) }
        // A developer's launch option, to tell a page the rules break from
        // one that is broken anyway.
        if LaunchOption.given("-svalNoBlocking") {
            if inputsKey != "off" {
                inputsKey = "off"
                requestsGeneration += 1
                requests = nil
                rules.scriptlets = nil
                scriptletsSet = true
                apply(Rules())
                Diagnostics.log("blocking: off by launch option")
            }
            return
        }
        let directory = directory
        let failedAt = failedAt
        let lists = await Task.detached(priority: .userInitiated) {
            BlockerLists(inputs, in: directory, failedAt: failedAt, now: .now)
        }.value
        var next = lists.next
        if lists.key != inputsKey || lists.due {
            inputsKey = lists.key
            await rebuild(inputs, due: lists.due)
            let failedAt = self.failedAt
            next = await Task.detached(priority: .utility) {
                BlockerLists(inputs, in: directory, failedAt: failedAt, now: .now).next
            }.value
        }
        // Once fetched, the library reaches the engine through the same
        // rebuild, whose compiled rules are kept by their keys.
        if await fetchLibrary(inputs) {
            await rebuild(inputs, due: false)
        }
        let retry = library == nil ? libraryFailedAt?.addingTimeInterval(Self.retryAfter) : nil
        checkAgain(at: [next, retry].compactMap { $0 }.min())
    }

    /// The scriptlet library: the one fetched this launch, or else the one
    /// kept in the lists' folder, read once.
    private func readLibrary() async -> String? {
        if libraryRead == nil {
            let directory = directory
            libraryRead = Task.detached(priority: .userInitiated) { ScriptletLibrary.stored(in: directory) }
        }
        let stored = await libraryRead?.value
        if library == nil { library = stored }
        return library
    }

    /// Fetches the scriptlet library when there is none and the lists would
    /// use it, as the desktop fetches it (`SvalScriptlets.sys.mjs`'s
    /// `schedule`): page rules are on and the level uses lists. Returns
    /// whether it was fetched.
    private func fetchLibrary(_ inputs: BlockerInputs) async -> Bool {
        guard await readLibrary() == nil, inputs.pageRules, !inputs.lists.isEmpty,
              libraryFailedAt.map({ Date.now.timeIntervalSince($0) >= Self.retryAfter }) ?? true else { return false }
        let directory = directory
        let download = download
        let fetched = await Task.detached(priority: .utility) {
            await ScriptletLibrary.fetch(in: directory, download: download)
        }.value
        guard let fetched else {
            libraryFailedAt = .now
            return false
        }
        library = fetched
        libraryFailedAt = nil
        return true
    }

    /// Whether list `id`'s rules may run the scriptlets that need trust:
    /// Sval's copies of uBlock Origin's own lists, as the desktop trusts
    /// them (`SvalBlocking.sys.mjs`'s `TRUSTED_LIST_PREFIX`) while its
    /// `browser.sval.adblock.trustedScriptlets`, on by default and never
    /// synced, is on.
    nonisolated static func trustsScriptlets(_ id: String) -> Bool {
        id.hasPrefix("sval-ublock-")
    }

    /// Checks the inputs last given again when the next list falls due, so
    /// a list is fetched again while the app stays open.
    private func checkAgain(at date: Date?) {
        dueCheck?.cancel()
        dueCheck = date.map { date in
            Task { [weak self] in
                try? await Task.sleep(for: .seconds(max(date.timeIntervalSinceNow, 0)))
                guard !Task.isCancelled, let self, let given else { return }
                update(given)
            }
        }
    }

    private func rebuild(_ inputs: BlockerInputs, due: Bool) async {
        let (lists, pageRules, myFilters, allowed) = (inputs.lists, inputs.pageRules, inputs.myFilters, inputs.allowed)
        // My filters' request blocking is ad blocking, and goes with the
        // lists; their page rules apply at every level.
        let own = pageRules ? myFilters : ""
        requestsGeneration += 1
        let generation = requestsGeneration
        if lists.isEmpty && own.isEmpty {
            requests = nil
            rules.scriptlets = nil
            scriptletsSet = true
            let directory = directory
            Task.detached(priority: .utility) { ScriptletLibrary.Applied.write(nil, in: directory) }
            apply(Rules())
            defaults.set([String: Int](), forKey: Self.appliedKey)
            removeUnused()
            Diagnostics.log("blocking: off")
            return
        }
        let started = Date.now
        let building = Signposts.blocker.beginInterval("rebuild")
        defer { Signposts.blocker.endInterval("rebuild", building) }
        // Shown only while there's work the user waits on: a download or a
        // compile. Rules already compiled load at once.
        if due { applying = true }
        defer { applying = false }
        // The lists run to megabytes each, read and hashed at every launch,
        // so they are kept off the main thread.
        let directory = directory
        let failedAt = failedAt
        let download = download
        let downloadAdded = downloadAdded
        let (texts, failed) = await Task.detached(priority: .userInitiated) {
            await withTaskGroup(of: (id: String, text: String?, failed: Bool).self) { group in
                for (id, address) in lists {
                    group.addTask {
                        let part = Self.lastLists.contains(id) ? "last" : "lists"
                        let fetching = Signposts.blocker.beginInterval("download", "\(part, privacy: .public)")
                        defer { Signposts.blocker.endInterval("download", fetching) }
                        let list = await Self.list(id: id, address: address, in: directory, failedAt: failedAt,
                                                   download: id.hasPrefix(Self.userListPrefix) ? downloadAdded : download)
                        return (id, list.text, list.failed)
                    }
                }
                var texts: [(id: String, text: String)] = []
                var failed: [String] = []
                for await list in group {
                    if let text = list.text { texts.append((list.id, text)) }
                    if list.failed { failed.append(list.id) }
                }
                return (texts.sorted { $0.id < $1.id }, failed)
            }
        }.value
        let now = Date.now
        for id in failed { self.failedAt[id] = now }
        // Made apart from the rules, so a page waits on neither for the
        // other.
        Task {
            let made = await Task.detached(priority: .utility) {
                texts.isEmpty ? nil : RequestBlocker(lists: texts.map(\.text) + [myFilters], allowedDomains: allowed)
            }.value
            if generation == requestsGeneration { requests = made }
        }
        // The lists' scriptlets, with page rules, as the desktop runs them
        // (`SvalPageRules.sys.mjs`), from every list and My filters.
        let library = await readLibrary()
        Task {
            let (applied, made) = await Task.detached(priority: .utility) { () -> (ScriptletLibrary.Applied?, Scriptlets?) in
                guard pageRules else { return (nil, nil) }
                let applied = ScriptletLibrary.Applied(
                    lists: texts.map { .init(lines: scriptletLines(list: $0.text), trusted: Self.trustsScriptlets($0.id)) },
                    myFilters: scriptletLines(list: myFilters))
                return (applied, library.flatMap { applied.engine(library: $0) })
            }.value
            guard generation == requestsGeneration else { return }
            // Kept once this pass is the latest, so an earlier pass's lines
            // never land after a later one's.
            ScriptletLibrary.Applied.write(made == nil ? nil : applied, in: directory)
            rules.scriptlets = made
            scriptletsSet = true
            if made != nil {
                Diagnostics.log("blocking: scriptlets from \(applied?.lists.count ?? 0) list(s)")
            }
            onChange?()
        }
        let parts = await Task.detached(priority: .utility) {
            Self.parts(texts: texts, pageRules: pageRules, myFilters: myFilters, allowed: allowed)
        }.value
        // The last lists compile once the other parts are applied, so their
        // compile takes no time from the others'. A part that fails to
        // compile keeps the lists it had.
        let absent = Set(Rules.Part.allCases).subtracting(parts.map(\.part))
        let stages = [(parts.filter { $0.part != .last }, absent), (parts.filter { $0.part == .last }, [])]
        var converted = 0
        for (stage, cleared) in stages where !stage.isEmpty || !cleared.isEmpty {
            let made = await withTaskGroup(of: (Rules.Part, (lists: [WKContentRuleList], rules: Int)?).self) { group in
                for part in stage {
                    group.addTask { @MainActor in (part.part, await self.made(part)) }
                }
                var made: [(Rules.Part, (lists: [WKContentRuleList], rules: Int)?)] = []
                for await result in group { made.append(result) }
                return made
            }
            var next = rules
            for part in cleared {
                next[keyPath: part.field] = []
                recordApplied(part, count: nil)
            }
            for (part, result) in made {
                guard let result else { continue }
                next[keyPath: part.field] = result.lists
                recordApplied(part, count: result.lists.count)
                converted += result.rules
            }
            apply(next)
        }
        removeUnused()
        let count = Rules.Part.allCases.map { rules[keyPath: $0.field].count }.reduce(0, +)
        Diagnostics.log("blocking: \(converted) rule(s) converted in \(count) list(s) from \(texts.count) source(s), \(Int(Date.now.timeIntervalSince(started))) s")
    }

    /// The parts the rules are made in, from each list's text by id.
    ///
    /// A lift reaches only the rules before it in its own list
    /// (`content_rules`), and a `$badfilter` only the rules converted with
    /// it. So each part made from the level's lists takes the shared lines
    /// (`sharedLines`) of the lists in the other part, and My filters'
    /// exceptions, and its rules come out as they would from all the lists
    /// converted together. My filters take the lists' exceptions.
    nonisolated static func parts(texts: [(id: String, text: String)], pageRules: Bool, myFilters: String,
                                  allowed: [String]) -> [PartInputs] {
        // Each key names what its rules are made from, the converter
        // included, so compiled rules are reused across launches until one
        // changes.
        let common = [converterVersion(), String(pageRules), allowed.joined(separator: ",")]
        let shared = texts.map { sharedLines(list: $0.text) }
        let theirs = exceptionLines(list: myFilters)
        var parts: [PartInputs] = []
        for part in [Rules.Part.lists, .last] {
            let inPart = texts.indices.filter { lastLists.contains(texts[$0].id) == (part == .last) }
            guard !inPart.isEmpty else { continue }
            let others = texts.indices.filter { !inPart.contains($0) }.map { shared[$0] }.joined()
            let lists = inPart.map { texts[$0].text } + [others, theirs].filter { !$0.isEmpty }
            parts.append(PartInputs(part: part, key: digest(common + lists.map { digest([$0]) }),
                                    convert: { contentRules(lists: lists, pageRules: pageRules, allowedDomains: allowed) }))
        }
        if !texts.isEmpty, !myFilters.isEmpty {
            let lists = [shared.map { exceptionLines(list: $0) }.joined(), myFilters]
            parts.append(PartInputs(part: .mine, key: digest(common + lists),
                                    convert: { contentRules(lists: lists, pageRules: pageRules, allowedDomains: allowed) }))
        }
        let own = pageRules ? myFilters : ""
        if !own.isEmpty {
            parts.append(PartInputs(part: .own, key: digest(common + [own]),
                                    convert: { ownPageRules(myFilters: own) }))
        }
        return parts
    }

    /// The rules `inputs` makes, compiled under its part's prefix, or those
    /// compiled earlier when its key names the same inputs. Returns how
    /// many rules it converted, 0 for rules reused, or nil when a list
    /// fails to compile.
    private func made(_ inputs: PartInputs) async -> (lists: [WKContentRuleList], rules: Int)? {
        let prefix = inputs.part.prefix
        let keyName = "contentRules.\(prefix).key"
        let countName = "contentRules.\(prefix).count"
        if inputs.key == defaults.string(forKey: keyName),
           let stored = await storedLists(prefix, count: defaults.integer(forKey: countName)) {
            return (stored, 0)
        }
        // The compile writes over this part's lists, so neither a launch nor
        // a later check may take them as they were.
        recordApplied(inputs.part, count: nil)
        defaults.removeObject(forKey: keyName)
        applying = true
        let converting = Signposts.blocker.beginInterval("convert", "\(prefix, privacy: .public)")
        let converted = await Task.detached(priority: .utility) { inputs.convert() }.value
        Signposts.blocker.endInterval("convert", converting)
        let compiling = Signposts.blocker.beginInterval("compile", "\(prefix, privacy: .public)")
        let compiled = await compile(converted.lists, prefix: prefix)
        Signposts.blocker.endInterval("compile", compiling)
        guard let compiled else { return nil }
        defaults.set(inputs.key, forKey: keyName)
        defaults.set(compiled.count, forKey: countName)
        return (compiled, Int(converted.rules))
    }

    /// `lists` compiled at once, each under `prefix` and its place in its
    /// own store, or none when one fails to compile.
    private func compile(_ lists: [String], prefix: String) async -> [WKContentRuleList]? {
        let compiled = await withTaskGroup(of: (Int, WKContentRuleList?).self) { group in
            for (index, json) in lists.enumerated() {
                let id = prefix + String(index)
                group.addTask { @MainActor in
                    guard let store = self.store(for: id) else { return (index, nil) }
                    do {
                        return (index, try await store.compileContentRuleList(forIdentifier: id,
                                                                              encodedContentRuleList: json))
                    } catch {
                        Diagnostics.log("blocking: a rule list failed to compile: \(Diagnostics.name(error))")
                        return (index, nil)
                    }
                }
            }
            var compiled: [Int: WKContentRuleList] = [:]
            for await (index, list) in group {
                if let list { compiled[index] = list }
            }
            return compiled
        }
        return compiled.count == lists.count ? lists.indices.compactMap { compiled[$0] } : nil
    }

    /// Records the count of `part`'s lists as applied, or that none are
    /// for a launch to look up.
    private func recordApplied(_ part: Rules.Part, count: Int?) {
        var counts = defaults.dictionary(forKey: Self.appliedKey) as? [String: Int] ?? [:]
        counts[part.prefix] = count
        defaults.set(counts, forKey: Self.appliedKey)
    }

    /// Removes the stores of the lists no part has applied: those past the
    /// count a part compiled, and those of a part that no longer runs.
    private func removeUnused() {
        let kept = Set(Rules.Part.allCases.flatMap { rules[keyPath: $0.field].map(\.identifier) })
        let names = (try? FileManager.default.contentsOfDirectory(atPath: stores.path(percentEncoded: false))) ?? []
        for name in names where !kept.contains(name)
            && Rules.Part.allCases.contains(where: { name.hasPrefix($0.prefix) }) {
            opened[name] = nil
            try? FileManager.default.removeItem(at: stores.appending(path: name, directoryHint: .isDirectory))
        }
    }

    /// Takes the lists `made` holds, leaving the scripts', which change
    /// apart (`updateScripts`).
    private func apply(_ made: Rules) {
        for part in Rules.Part.allCases {
            rules[keyPath: part.field] = made[keyPath: part.field]
        }
        becomeReady()
        onChange?()
    }

    /// Compiles the rules that stop a JavaScript-off site's scripts in its
    /// frames when the JavaScript rules changed. They are small, so they are
    /// compiled again at each launch.
    private func updateScripts(_ inputs: BlockerInputs) {
        let json = scriptRules(allowedDefault: inputs.scriptsByDefault,
                               rules: inputs.scripts.sorted { $0.key < $1.key }
                                   .map { ScriptRule(name: $0.key, allowed: $0.value) })
        let key = json ?? ""
        guard key != scriptsKey else { return }
        scriptsKey = key
        let previous = scriptsWork
        scriptsWork = Task {
            await previous?.value
            guard key == scriptsKey else { return }
            var list: WKContentRuleList?
            if let json {
                // The compile writes over the stored list.
                defaults.set(false, forKey: Self.scriptsAppliedKey)
                do {
                    list = try await store(for: Self.scriptsId)?
                        .compileContentRuleList(forIdentifier: Self.scriptsId, encodedContentRuleList: json)
                } catch {
                    Diagnostics.log("blocking: the script rules failed to compile: \(Diagnostics.name(error))")
                    return
                }
            }
            guard key == scriptsKey else { return }
            rules.scripts = list
            scriptsSet = true
            defaults.set(list != nil, forKey: Self.scriptsAppliedKey)
            onChange?()
        }
    }

    /// Returns once the script rules for the settings last given are in
    /// `rules`, so a page reloaded for a JavaScript choice loads under them.
    func scriptsApplied() async {
        await scriptsWork?.value
    }

    /// A list's text: the download if it is fresh or its last download
    /// failed within `retryAfter`, a new download if not, and the old
    /// download when a new one fails or the publisher answers that it is
    /// unchanged. `failed` is set when the new download failed or was not
    /// kept: a list left without a file stays due, and would be fetched at
    /// every check.
    ///
    /// A new download has its includes put in place (`inlined`) before it
    /// is kept.
    nonisolated private static func list(id: String, address: String, in directory: URL,
                                         failedAt: [String: Date],
                                         download: Download) async -> (text: String?, failed: Bool) {
        let file = directory.appending(path: "\(id).txt")
        let now = Date.now
        if BlockerLists.waits(id, failedAt: failedAt, now: now) {
            return (try? String(contentsOf: file, encoding: .utf8), false)
        }
        if !BlockerLists.isDue(id, in: directory, failedAt: failedAt, now: now),
           let text = try? String(contentsOf: file, encoding: .utf8) {
            return (text, false)
        }
        // Validators are sent only with a copy to fall back on, which a 304
        // leaves in use.
        let record = FileManager.default.fileExists(atPath: file.path(percentEncoded: false))
            ? ListRecord.read(id, in: directory) : nil
        let url = URL(string: address)
        let fetched = if let url { await download(url, record?.validators) } else { Fetched.failed }
        switch fetched {
        case .changed(let data, let validators):
            guard let url, data.count <= maxListBytes, let raw = String(data: data, encoding: .utf8),
                  let text = await inlined(raw, base: url, download: download) else { break }
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            // The record follows the copy it describes, so validators never
            // stand for bytes that were not kept.
            let kept = text == raw ? data : Data(text.utf8)
            guard (try? kept.write(to: file, options: .atomic)) != nil else { return (text, true) }
            ListRecord(validators: validators, checkedAt: nil).write(id, in: directory)
            return (text, false)
        case .unchanged:
            if var record, let kept = try? String(contentsOf: file, encoding: .utf8) {
                record.checkedAt = now
                record.write(id, in: directory)
                return (kept, false)
            }
        case .failed:
            break
        }
        Diagnostics.log("blocking: a list download failed")
        return (try? String(contentsOf: file, encoding: .utf8), true)
    }

    /// `text`, downloaded from `base`, with each `!#include` line that
    /// applies (`includedPaths`) replaced by the file it names, its own
    /// includes resolved, as the desktop inlines them
    /// (`SvalBlockingLists.sys.mjs`'s `#resolveIncludes`): only a file
    /// beside the list on its own origin, each once. Nil when an include
    /// fails to download, or the list and its includes pass `maxIncludes`
    /// or `maxListBytes` together, so the copy there is stays.
    nonisolated static func inlined(_ text: String, base: URL, download: Download) async -> String? {
        var budget = (bytes: maxListBytes - text.utf8.count, includes: 0)
        var seen: Set<URL> = [base]
        return await inline(text, base: base, download: download, budget: &budget, seen: &seen)
    }

    nonisolated private static func inline(_ text: String, base: URL, download: Download,
                                           budget: inout (bytes: Int, includes: Int),
                                           seen: inout Set<URL>) async -> String? {
        guard text.contains("!#include") else { return text }
        var files: [String: String] = [:]
        for path in includedPaths(list: text) {
            guard let url = URL(string: path, relativeTo: base)?.absoluteURL,
                  url.scheme == base.scheme, url.host() == base.host(), url.port == base.port,
                  !seen.contains(url) else { continue }
            budget.includes += 1
            guard budget.includes <= maxIncludes,
                  case .changed(let data, _) = await download(url, nil),
                  let file = String(data: data, encoding: .utf8) else { return nil }
            budget.bytes -= data.count
            guard budget.bytes >= 0 else { return nil }
            seen.insert(url)
            guard let resolved = await inline(file, base: url, download: download, budget: &budget, seen: &seen)
            else { return nil }
            files[path] = resolved
        }
        guard !files.isEmpty else { return text }
        let marker = "!#include"
        var lines: [Substring] = []
        var placed: Set<String> = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
            let rest = line.dropFirst(marker.count)
            guard line.hasPrefix(marker), rest.first?.isWhitespace == true,
                  let path = rest.split(whereSeparator: \.isWhitespace).first.map(String.init),
                  let file = files[path] else {
                lines.append(line)
                continue
            }
            // The download paid for one copy. A path named again, which
            // a block that doesn't apply may also name, pays for each
            // further copy, so repeated lines can't pass `maxListBytes`.
            if !placed.insert(path).inserted {
                budget.bytes -= file.utf8.count
                guard budget.bytes >= 0 else { return nil }
            }
            lines.append(Substring(file))
        }
        return lines.joined(separator: "\n")
    }

    /// The most a list and its includes may weigh together, and the most
    /// includes it may pull in (`SvalBlockingLists.sys.mjs`'s
    /// `MAX_LIST_BYTES` and `MAX_INCLUDES`).
    nonisolated static let maxListBytes = 32 * 1024 * 1024
    nonisolated static let maxIncludes = 32

    private func storedLists(_ prefix: String, count: Int) async -> [WKContentRuleList]? {
        var lists: [WKContentRuleList] = []
        for index in 0..<count {
            let id = prefix + String(index)
            guard let list = try? await store(for: id)?.contentRuleList(forIdentifier: id) else { return nil }
            lists.append(list)
        }
        return lists
    }

    nonisolated static func digest(_ parts: [String]) -> String {
        SHA256.hash(data: Data(parts.joined(separator: "\u{1F}").utf8))
            .map { String(format: "%02x", $0) }.joined()
    }
}

/// Refuses every redirect (`ContentBlocker.fetch`'s `redirects`).
final class NoRedirects: NSObject, URLSessionTaskDelegate, Sendable {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest) async -> URLRequest? {
        nil
    }
}

/// What the blocker's rules are made from, read from the synced settings
/// once per change. It is Sendable, so the check of the downloaded lists
/// runs off the main actor.
struct BlockerInputs: Sendable, Equatable {
    let level: String
    /// The level's lists by id, each with its address.
    let lists: [String: String]
    let pageRules: Bool
    let myFilters: String
    /// The allowed domains, sorted.
    let allowed: [String]
    /// Whether a site with no JavaScript rule of its own runs scripts.
    let scriptsByDefault: Bool
    /// Each site's JavaScript rule, true where it allows scripts.
    let scripts: [String: Bool]

    /// `allowedHere` holds the added lists allowed on this iPhone
    /// (`BlockingLevel.lists`).
    init(settings: [String: Any], allowedHere: Set<String> = []) {
        level = BlockingLevel.level(settings: settings)
        lists = BlockingLevel.lists(settings: settings, allowedHere: allowedHere)
        pageRules = (settings[ContentBlocker.pageRulesKey] as? Bool ?? true)
            && !LaunchOption.given("-svalNoPageRules")
        myFilters = MyFilters.text(settings: settings)
        allowed = settings
            .filter { $0.key.hasPrefix(ContentBlocker.allowedBranch) && ($0.value as? Bool) == true }
            .map { String($0.key.dropFirst(ContentBlocker.allowedBranch.count)) }
            .sorted()
        scriptsByDefault = settings[JavaScriptRules.enabledKey] as? Bool ?? true
        var scripts: [String: Bool] = [:]
        for (key, value) in settings where key.hasPrefix(JavaScriptRules.siteBranch) {
            guard let rule = value as? String, rule == "allow" || rule == "block" else { continue }
            scripts[String(key.dropFirst(JavaScriptRules.siteBranch.count))] = rule == "allow"
        }
        self.scripts = scripts
    }
}

/// The downloaded lists' share of the blocker's check, read from the files
/// in `directory` off the main actor.
struct BlockerLists: Equatable, Sendable {
    /// Names the inputs and each list's download, so the rules are made
    /// again when either changes.
    let key: String
    /// Whether a list is due a download.
    let due: Bool
    /// When the next list falls due, or nil at a level with no lists.
    let next: Date?

    init(_ inputs: BlockerInputs, in directory: URL, failedAt: [String: Date], now: Date) {
        let ids = inputs.lists.keys.sorted()
        key = ContentBlocker.digest([
            inputs.level, String(inputs.pageRules), inputs.myFilters, inputs.allowed.joined(separator: ","),
            ids.map { "\($0)@\(Self.downloadedAt($0, in: directory)?.timeIntervalSince1970 ?? 0)" }
                .joined(separator: ","),
        ])
        due = ids.contains { Self.isDue($0, in: directory, failedAt: failedAt, now: now) }
        next = ids.map { id in
            if Self.waits(id, failedAt: failedAt, now: now), let failed = failedAt[id] {
                return failed.addingTimeInterval(ContentBlocker.retryAfter)
            }
            return Self.expiresAt(id, in: directory) ?? now
        }.min()
    }

    /// Whether list `id`'s last download failed within `retryAfter`.
    static func waits(_ id: String, failedAt: [String: Date], now: Date) -> Bool {
        failedAt[id].map { now.timeIntervalSince($0) < ContentBlocker.retryAfter } ?? false
    }

    /// Whether list `id` is missing or past its lifetime, and is not
    /// waiting after a failed download.
    static func isDue(_ id: String, in directory: URL, failedAt: [String: Date], now: Date) -> Bool {
        guard !waits(id, failedAt: failedAt, now: now) else { return false }
        guard let at = expiresAt(id, in: directory) else { return true }
        return now > at
    }

    /// When list `id` is due again: its lifetime after it was last
    /// downloaded, or last answered as unchanged.
    static func expiresAt(_ id: String, in directory: URL) -> Date? {
        guard let downloaded = downloadedAt(id, in: directory) else { return nil }
        let checked = max(downloaded, ListRecord.read(id, in: directory)?.checkedAt ?? downloaded)
        let file = directory.appending(path: "\(id).txt")
        let head = (try? FileHandle(forReadingFrom: file)).flatMap { handle in
            defer { try? handle.close() }
            return try? handle.read(upToCount: 4096)
        } ?? Data()
        return checked.addingTimeInterval(lifetime(head: String(decoding: head, as: UTF8.self)))
    }

    /// How long a list stays fresh, from the `! Expires: 4 days` or
    /// `! Expires: 12 hours` line in `head`, its first 4 KB, as the desktop
    /// reads it (`SvalBlockingLists.sys.mjs`'s `listLifetime`).
    static func lifetime(head: String) -> TimeInterval {
        let line = /^!\s*Expires:\s*(\d+)\s*(day|hour)/.ignoresCase().anchorsMatchLineEndings()
        guard let match = head.firstMatch(of: line), let count = Int(match.1), count > 0 else {
            return ContentBlocker.defaultListLifetime
        }
        let unit: TimeInterval = match.2.lowercased() == "hour" ? 60 * 60 : 24 * 60 * 60
        let bounds = ContentBlocker.listLifetimes
        return min(max(Double(count) * unit, bounds.lowerBound), bounds.upperBound)
    }

    static func downloadedAt(_ id: String, in directory: URL) -> Date? {
        let file = directory.appending(path: "\(id).txt")
        return (try? FileManager.default.attributesOfItem(atPath: file.path(percentEncoded: false)))?[.modificationDate] as? Date
    }
}

/// What is kept beside a downloaded list (`<id>.json`): the validators its
/// download came with, and when its publisher last answered that it was
/// unchanged, which restarts its lifetime without writing the list. The
/// list's own write time stays the time it was downloaded, which
/// `BlockerLists.key` names.
struct ListRecord: Codable, Equatable {
    var validators: ContentBlocker.Validators
    var checkedAt: Date?

    static func read(_ id: String, in directory: URL) -> ListRecord? {
        (try? Data(contentsOf: directory.appending(path: "\(id).json")))
            .flatMap { try? JSONDecoder().decode(ListRecord.self, from: $0) }
    }

    func write(_ id: String, in directory: URL) {
        try? JSONEncoder().encode(self).write(to: directory.appending(path: "\(id).json"), options: .atomic)
    }
}
