// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Observation
import UIKit
import WebKit

/// The Satellite Feeds this device fetches (feeds spec §1.2, §3): each
/// feed's definition comes through sync, and this device fetches its items
/// itself and files them as `local` tabs, which never leave it. The iPhone
/// reads feeds alone: making or editing one is the desktop's.
@MainActor
@Observable
final class SatelliteFeeds {
    /// Counts the changes a feed's row shows: its status, its items' dots.
    private(set) var revision = 0

    @ObservationIgnored private unowned let model: AppModel
    @ObservationIgnored private var records: [String: FeedRecord]
    @ObservationIgnored private var sources: [String: FeedServices.Source] = [:]
    @ObservationIgnored private var busy: [String: Task<Void, Never>] = [:]
    @ObservationIgnored private var again: Set<String> = []
    @ObservationIgnored private var timers: [String: Task<Void, Never>] = [:]
    @ObservationIgnored private var opening: Task<Void, Never>?
    /// The item tab in front that counted as opened while it was there,
    /// which leaves a feed that hides read posts once another tab is in
    /// front.
    @ObservationIgnored private var reading: (feed: String, tab: String)?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private let session: URLSession
    @ObservationIgnored private let file: URL

    /// How long an item is on screen before it counts as opened, which
    /// clears its dot (feeds spec §1.3).
    static let openedAfter: Duration = .seconds(3)
    /// The longest wait a timer takes, whatever a source or a service asks.
    private static let longestWait: TimeInterval = 24 * 60 * 60

    init(model: AppModel, file: URL = URL.applicationSupportDirectory
        .appending(path: "SatelliteFeeds", directoryHint: .isDirectory).appending(path: "feeds.json")) {
        self.model = model
        self.file = file
        records = (try? JSONDecoder().decode([String: FeedRecord].self, from: Data(contentsOf: file))) ?? [:]
        let configuration = URLSessionConfiguration.ephemeral
        // A feed's own validators make the request conditional, and its
        // Workspace's cookies go in by hand (`cookies`), so neither the
        // HTTP cache nor a cookie store of the session's own takes part.
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.httpCookieStorage = nil
        configuration.httpShouldSetCookies = false
        session = URLSession(configuration: configuration, delegate: Redirects(), delegateQueue: nil)
        // A feed fetches when the device wakes or the network may have
        // returned (feeds spec §3); a foreground is the phone's wake.
        observers.append(NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refreshAll() }
        })
    }

    // MARK: - What the rows read

    struct Status: Equatable {
        var status: FeedRecord.Status?
        var updatedAt: Date?
        var busy: Bool
    }

    // Each reader below reads `revision` first, so a view that calls it
    // redraws when the feed changes: the records themselves aren't observed.

    func status(of feed: String) -> Status {
        _ = revision
        return Status(status: records[feed]?.status, updatedAt: records[feed]?.updatedAt, busy: busy[feed] != nil)
    }

    /// Whether the feed holds tabs of items: an empty feed says so.
    func isEmpty(_ feed: String) -> Bool {
        _ = revision
        return records[feed]?.items.isEmpty ?? true
    }

    /// The item tab `tab` stands for: its second line, and whether it is
    /// still unread on this device.
    func item(of feed: String, tab: String) -> (detail: String, unread: Bool)? {
        _ = revision
        guard let record = records[feed], let (key, filed) = record.items.first(where: { $0.value.node == tab })
        else { return nil }
        return (filed.detail, !record.opened.contains(key))
    }

    /// The feed's items still unread on this device, as its row counts them.
    func unreadCount(of feed: String) -> Int {
        _ = revision
        guard let record = records[feed] else { return 0 }
        return record.items.keys.filter { !record.opened.contains($0) }.count
    }

    /// The feed whose sign-in sheet shows, set by its Sign In.
    var signingIn: SignIn?

    struct SignIn: Identifiable, Equatable {
        let id: String
    }

    /// Whether this device holds a sign-in for the feed's server.
    func hasSecret(_ feed: String) -> Bool {
        guard let source = sources[feed], let origin = origin(of: source) else { return false }
        return Secrets.keychain.feedSecret(feed, origin: origin) != nil
    }

    /// The page this device's token is made on, for the sign-in sheet's
    /// link, as the desktop's `TOKEN_PAGES` names it.
    func tokenPage(of feed: String) -> URL? {
        guard let source = sources[feed] else { return nil }
        switch source.service {
        case "github": return URL(string: "https://\(source.host)/settings/personal-access-tokens/new")
        case "forgejo": return URL(string: "https://\(source.host)/user/settings/applications")
        case "gitlab": return URL(string: "https://\(source.host)/-/user_settings/personal_access_tokens?scopes=read_api&name=Sval")
        default: return nil
        }
    }

    func service(of feed: String) -> String? { sources[feed]?.service }

    // MARK: - What the user does

    /// The server a sign-in for the feed would be kept for, which the
    /// sign-in sheet reads as it opens.
    func origin(of feed: String) -> String? {
        sources[feed].flatMap(origin(of:))
    }

    /// Keeps the sign-in this device uses for the feed, then fetches it.
    /// `openedFor` is the server the sheet was opened for: a sync can name
    /// another server while the sheet is open, and a secret typed for one
    /// server is never kept for another.
    func signIn(_ feed: String, secret: String, openedFor: String?) {
        guard let origin = origin(of: feed), Self.keeps(openedFor: openedFor, now: origin) else {
            Diagnostics.log("feeds: a sign-in for feed \(feed) was not kept: its server changed")
            return
        }
        do {
            try Secrets.keychain.storeFeedSecret(secret, feed: feed, origin: origin)
        } catch {
            Diagnostics.log("feeds: a sign-in was not kept: \(Diagnostics.name(error))")
            return
        }
        refresh(feed, asked: true)
    }

    /// The tab in front is now `tab`: an item on screen for `openedAfter`
    /// counts as opened, and a read post another tab replaced leaves a feed
    /// that hides read posts, as on the desktop (feeds spec §1.3).
    func noteShown(_ tab: String?) {
        opening?.cancel()
        if let left = reading, left.tab != tab {
            reading = nil
            if hidesRead(left.feed) { leaveReadPost(left.feed, tab: left.tab) }
        }
        guard let tab, let feed = feed(of: tab) else { return }
        opening = Task { [weak self] in
            try? await Task.sleep(for: Self.openedAfter)
            guard !Task.isCancelled, let self else { return }
            markOpened(feed, tab: tab)
            reading = (feed, tab)
        }
    }

    /// The feed whose item tab `tab` is, or nil for any other tab.
    func feed(of tab: String) -> String? {
        guard let feed = model.row(tab)?.parentId, records[feed]?.items.values.contains(where: { $0.node == tab }) == true
        else { return nil }
        return feed
    }

    /// Whether the feed's read posts leave it: an RSS feed that hides them,
    /// while it isn't showing what it hides.
    func hidesRead(_ feed: String) -> Bool {
        sources[feed].map { Self.hidesRead($0, record: records[feed]) } ?? false
    }

    nonisolated static func hidesRead(_ source: FeedServices.Source, record: FeedRecord?) -> Bool {
        source.service == "rss" && source.hideRead && record?.showHidden != true
    }

    /// A read post leaves its feed as a closed one does: dismissed while the
    /// service lists it, and its tab gone.
    private func leaveReadPost(_ feed: String, tab: String) {
        guard let record = records[feed], let left = Self.dismissing(tab, in: record) else { return }
        if left != record {
            records[feed] = left
            save()
        }
        if model.row(tab) != nil {
            Task { await model.edit([["kind": "remove", "id": tab]], side: .shared) }
        }
        revision += 1
    }

    /// Mark as Unread: the item's dot comes back, and an item the feed hid
    /// comes back into it at its next filing.
    func markUnread(_ feed: String, tab: String) {
        guard let record = records[feed].flatMap({ Self.unread(tab, in: $0) }) else { return }
        if reading?.tab == tab { reading = nil }
        // The post in front stays unread while it is there.
        if model.browser.currentTabId == tab { opening?.cancel() }
        records[feed] = record
        save()
        revision += 1
    }

    /// Whether the feed shows the items it hides.
    func showsHidden(_ feed: String) -> Bool {
        _ = revision
        return records[feed]?.showHidden == true
    }

    /// Show Hidden Items: the feed shows, or hides again, the items the user
    /// read or closed while the service still lists them, filed again from
    /// what the feed last listed.
    func setShowHidden(_ feed: String, _ show: Bool) {
        var record = records[feed] ?? FeedRecord()
        record.showHidden = show
        records[feed] = record
        save()
        revision += 1
        if let listed = record.listed {
            Task { await file(feed, items: listed) }
        } else {
            refresh(feed, asked: true)
        }
    }

    /// Open Website: the page the feed comes from, for finding an item the
    /// feed no longer shows.
    func site(of feed: String) -> URL? {
        guard let source = sources[feed] else { return nil }
        return FeedServices.site(for: source, rssSite: records[feed]?.site).flatMap(URL.init(string:))
    }

    /// The address the service lists item tab `tab` at, while the tab
    /// shows another page: what Go to Original Page loads.
    func originalPage(of tab: String) -> URL? {
        _ = revision
        guard let feed = feed(of: tab), let record = records[feed] else { return nil }
        return Self.originalPage(of: tab, in: record, at: model.row(tab)?.url)
    }

    // MARK: - The record changes, apart from the device

    /// The record once item tab `tab` is read and leaves: dismissed while
    /// the service still lists it. Nil for a tab that is no item.
    nonisolated static func dismissing(_ tab: String, in record: FeedRecord) -> FeedRecord? {
        guard let key = record.items.first(where: { $0.value.node == tab })?.key else { return nil }
        var left = record
        if !left.dismissed.contains(key) { left.dismissed.append(key) }
        return left
    }

    /// The record once item tab `tab` is marked unread: neither opened nor
    /// dismissed. Nil for a tab that is no item.
    nonisolated static func unread(_ tab: String, in record: FeedRecord) -> FeedRecord? {
        guard let key = record.items.first(where: { $0.value.node == tab })?.key else { return nil }
        var unread = record
        unread.opened.removeAll { $0 == key }
        unread.dismissed.removeAll { $0 == key }
        return unread
    }

    /// The address the record lists item tab `tab` at, while the tab is at
    /// another, `at`; nil while it is at its own.
    nonisolated static func originalPage(of tab: String, in record: FeedRecord, at: String?) -> URL? {
        guard let filed = record.items.values.first(where: { $0.node == tab }), let at, at != filed.url else { return nil }
        return URL(string: filed.url)
    }

    private func markOpened(_ feed: String, tab: String) {
        guard var record = records[feed], let key = record.items.first(where: { $0.value.node == tab })?.key,
              !record.opened.contains(key) else { return }
        record.opened.append(key)
        records[feed] = record
        save()
        revision += 1
    }

    // MARK: - Following the tree

    /// Reads the feeds the tree defines after a change to it: a new or
    /// changed feed fetches, and a feed gone takes this device's items and
    /// sign-in with it.
    func noteTree() {
        var seen: [String: FeedServices.Source] = [:]
        for row in model.rows where row.kind == .group && !model.isPrivate(row.id) {
            guard let source = row.source else { continue }
            seen[row.id] = FeedServices.Source(service: source.service, host: source.host, query: source.query,
                                               everyMinutes: source.everyMinutes, hideRead: source.hideRead)
        }
        for feed in sources.keys where seen[feed] == nil { forget(feed) }
        for (feed, source) in seen {
            let before = sources[feed]
            sources[feed] = source
            if let before, before.host != source.host || before.query != source.query, var record = records[feed] {
                // What the old address or search answered says nothing of
                // the new one's.
                record.etag = nil
                record.lastModified = nil
                record.listed = nil
                record.site = nil
                records[feed] = record
                save()
            }
            if before != source { refresh(feed) }
        }
    }

    func refreshAll() {
        for feed in sources.keys { refresh(feed) }
    }

    /// Fetches the feed now; `asked` is the user asking, which a service's
    /// pause doesn't hold back. A refresh asked for while one runs follows it.
    func refresh(_ feed: String, asked: Bool = false) {
        if busy[feed] != nil {
            if asked { again.insert(feed) }
            return
        }
        guard let source = sources[feed] else { return }
        timers[feed]?.cancel()
        busy[feed] = Task { [weak self] in
            await self?.fetch(feed, source: source, asked: asked)
            guard let self else { return }
            busy[feed] = nil
            revision += 1
            if again.remove(feed) != nil {
                refresh(feed, asked: true)
            } else {
                schedule(feed)
            }
        }
        revision += 1
    }

    private func forget(_ feed: String) {
        timers[feed]?.cancel()
        timers[feed] = nil
        sources[feed] = nil
        let nodes = (records[feed]?.items.values.map(\.node) ?? []).filter { model.row($0) != nil }
        if !nodes.isEmpty {
            Task { await model.edit(nodes.map { ["kind": "remove", "id": $0] }, side: .shared) }
        }
        if records.removeValue(forKey: feed) != nil { save() }
        Secrets.keychain.forgetFeedSecret(feed)
    }

    private func schedule(_ feed: String) {
        timers[feed]?.cancel()
        guard let source = sources[feed] else { return }
        let paused = records[feed]?.pausedUntil.map { $0.timeIntervalSinceNow } ?? 0
        let wait = min(Self.longestWait, max(Double(source.everyMinutes) * 60, paused))
        timers[feed] = Task { [weak self] in
            try? await Task.sleep(for: .seconds(wait))
            guard !Task.isCancelled else { return }
            self?.refresh(feed)
        }
    }

    /// Whether a secret typed for server `openedFor` may be kept for the
    /// feed's server `now`.
    nonisolated static func keeps(openedFor: String?, now: String?) -> Bool {
        openedFor != nil && openedFor == now
    }

    // MARK: - Fetching

    private func origin(of source: FeedServices.Source) -> String? {
        guard let url = FeedServices.request(for: source, secret: nil)?.url, let scheme = url.scheme, let host = url.host()
        else { return nil }
        return "\(scheme)://\(host)" + (url.port.map { ":\($0)" } ?? "")
    }

    private func fetch(_ feed: String, source: FeedServices.Source, asked: Bool) async {
        var record = records[feed] ?? FeedRecord()
        if !asked, let until = record.pausedUntil, until > .now { return }
        guard let plain = FeedServices.request(for: source, secret: nil), let origin = origin(of: source) else {
            settle(feed) { $0.status = .serviceError }
            return
        }
        let secret = Secrets.keychain.feedSecret(feed, origin: origin)
        // A service read with a token reads as signed out on a device that
        // holds none for its server (feeds spec §1.2).
        if secret == nil, source.service != "rss" {
            settle(feed) { $0.status = .signedOut }
            return
        }
        let request = secret.flatMap { FeedServices.request(for: source, secret: $0) } ?? plain
        var urlRequest = URLRequest(url: request.url)
        for (name, value) in request.headers { urlRequest.setValue(value, forHTTPHeaderField: name) }
        if let etag = record.etag { urlRequest.setValue(etag, forHTTPHeaderField: "If-None-Match") }
        if let modified = record.lastModified { urlRequest.setValue(modified, forHTTPHeaderField: "If-Modified-Since") }
        if let cookie = await cookies(for: request.url, feed: feed) { urlRequest.setValue(cookie, forHTTPHeaderField: "Cookie") }

        let answer: (status: Int, headers: [String: String], body: Data)
        do {
            answer = try await load(urlRequest)
        } catch {
            settle(feed) { $0.status = .offline }
            return
        }
        // A token is for the server it was entered for, and a redirect would
        // carry it on to another, so a redirect is not followed with one.
        if (300..<400).contains(answer.status), request.headers["Authorization"] != nil {
            settle(feed) { $0.status = .offline }
            return
        }
        if let pause = FeedServices.pause(status: answer.status, headers: answer.headers, now: .now) {
            settle(feed) {
                $0.status = .offline
                $0.pausedUntil = Date.now.addingTimeInterval(min(pause, Self.longestWait))
            }
            return
        }
        record = records[feed] ?? FeedRecord()
        if answer.status == 304 {
            // Filed again from what the feed last listed, so what a build
            // without feeds put in it moves out whatever the service answers.
            if let listed = record.listed { await file(feed, items: listed) }
            settle(feed) {
                $0.status = .ok
                $0.updatedAt = .now
            }
            return
        }
        // A source changed while this fetch ran answers for nothing the
        // feed now reads.
        guard sources[feed] == source else { return }
        switch FeedServices.items(service: source.service, status: answer.status, body: answer.body) {
        case .failure(let failure):
            settle(feed) { $0.status = failure.outcome == .signedOut ? .signedOut : .serviceError }
        case .success(let items):
            await file(feed, items: items)
            settle(feed) {
                $0.listed = items
                if source.service == "rss" { $0.site = FeedServices.rssSite(answer.body) }
                $0.status = .ok
                $0.updatedAt = .now
                $0.etag = answer.headers.first { $0.key.lowercased() == "etag" }?.value
                $0.lastModified = answer.headers.first { $0.key.lowercased() == "last-modified" }?.value
            }
        }
    }

    /// The response, refused past `FeedServices.maxResponseBytes`.
    private func load(_ request: URLRequest) async throws -> (status: Int, headers: [String: String], body: Data) {
        let (bytes, response) = try await session.bytes(for: request)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        if http.expectedContentLength > FeedServices.maxResponseBytes { throw URLError(.dataLengthExceedsMaximum) }
        var body = Data()
        for try await byte in bytes {
            body.append(byte)
            if body.count > FeedServices.maxResponseBytes { throw URLError(.dataLengthExceedsMaximum) }
        }
        var headers: [String: String] = [:]
        for (name, value) in http.allHeaderFields {
            if let name = name as? String, let value = value as? String { headers[name] = value }
        }
        return (http.statusCode, headers, body)
    }

    /// The `Cookie` header a tab of the feed's Workspace would send to
    /// `url`, so a feed behind a sign-in the user made there answers (feeds
    /// spec §3). URLSession reads no WebKit store, so the Workspace's
    /// cookies are matched to the address here, as RFC 6265 §5.4 matches
    /// them.
    private func cookies(for url: URL, feed: String) async -> String? {
        guard let workspace = model.workspace(of: feed), let row = model.row(workspace),
              let host = url.host()?.lowercased() else { return nil }
        let store = model.browser.stores.store(for: .of(workspace: row)).data.httpCookieStore
        let secure = url.scheme?.lowercased() == "https"
        let path = url.path().isEmpty ? "/" : url.path()
        let matching = await store.allCookies().filter { cookie in
            let domain = cookie.domain.lowercased()
            let domainMatches = domain.hasPrefix(".")
                ? host == domain.dropFirst() || host.hasSuffix(domain)
                : host == domain
            let pathMatches = path == cookie.path || path.hasPrefix(cookie.path.hasSuffix("/") ? cookie.path : cookie.path + "/")
            return domainMatches && pathMatches && (!cookie.isSecure || secure) && (cookie.expiresDate.map { $0 > .now } ?? true)
        }
        return HTTPCookie.requestHeaderFields(with: matching)["Cookie"]
    }

    /// Writes `items` into the feed as one batch, then its record.
    private func file(_ feed: String, items: [FeedServices.Item]) async {
        guard let row = model.row(feed), row.source != nil else { return }
        let record = records[feed] ?? FeedRecord()
        let siblings = model.children(of: row.parentId ?? "")
        let next = siblings.firstIndex { $0.id == feed }.flatMap { siblings.indices.contains($0 + 1) ? siblings[$0 + 1].id : nil }
        let place = FeedPlace(feed: feed, parent: row.parentId,
                              children: model.children(of: feed).map {
                                  FeedPlace.Child(id: $0.id, isTab: $0.kind == .tab, local: $0.local, icon: $0.icon, url: $0.url)
                              },
                              next: next)
        let result = FeedFiling.reconcile(place, items: items, record: record,
                                          showHidden: record.showHidden == true) { UUID().uuidString.lowercased() }
        if !result.ops.isEmpty {
            guard await model.edit(result.ops.map { $0 as [String: Any] }, side: .shared) else { return }
        }
        var kept = records[feed] ?? FeedRecord()
        kept.items = result.items
        kept.dismissed = result.dismissed
        kept.opened = kept.opened.filter { result.items[$0] != nil }
        records[feed] = kept
        save()
        revision += 1
    }

    private func settle(_ feed: String, _ change: (inout FeedRecord) -> Void) {
        var record = records[feed] ?? FeedRecord()
        record.pausedUntil = nil
        change(&record)
        records[feed] = record
        save()
        revision += 1
    }

    private func save() {
        do {
            try Self.write(records, to: file)
        } catch {
            Diagnostics.log("feeds: the feeds' record was not saved: \(Diagnostics.name(error))")
        }
    }

    /// Writes the records in a folder kept out of the device's backup, as
    /// `PageStates` keeps its own: what this device fetched and read is this
    /// device's, and a restored phone fetches its feeds afresh.
    nonisolated static func write(_ records: [String: FeedRecord], to file: URL) throws {
        var folder = file.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try folder.setResourceValues(values)
        try JSONEncoder().encode(records).write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    /// Follows no redirect that would carry a token to another server: the
    /// redirect itself comes back, and `fetch` reads it as a failed fetch.
    private final class Redirects: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest) async -> URLRequest? {
            SatelliteFeeds.redirect(request, from: task.originalRequest)
        }
    }

    /// The request a redirect makes, or nil to stop at the redirect. A
    /// request carrying a token stops: the token is for the server it was
    /// entered for. Any other follows, but the feed Workspace's cookies,
    /// picked for the first address (`cookies`), go only to that address's
    /// own scheme, host and port: URLSession carries a header set by hand on
    /// to wherever the redirect points.
    nonisolated static func redirect(_ request: URLRequest, from original: URLRequest?) -> URLRequest? {
        guard original?.value(forHTTPHeaderField: "Authorization") == nil else { return nil }
        var next = request
        if let from = original?.url, let to = request.url, !sameOrigin(from, to) {
            next.setValue(nil, forHTTPHeaderField: "Cookie")
        }
        return next
    }

    private nonisolated static func sameOrigin(_ a: URL, _ b: URL) -> Bool {
        a.scheme?.lowercased() == b.scheme?.lowercased() && a.host()?.lowercased() == b.host()?.lowercased()
            && (a.port ?? defaultPort(a)) == (b.port ?? defaultPort(b))
    }

    private nonisolated static func defaultPort(_ url: URL) -> Int? {
        switch url.scheme?.lowercased() {
        case "https": return 443
        case "http": return 80
        default: return nil
        }
    }
}
