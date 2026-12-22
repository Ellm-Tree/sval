// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import CryptoKit
import Foundation
import WebKit

/// The cookie jar a page's sites see: its cookies, cache and site storage
/// (isolated workspaces spec §2). A page of a shared Workspace uses the
/// shared jar, a page of an isolated Workspace that Workspace's own, and a
/// page of the private session the session's. The tree syncs only whether
/// a Workspace is isolated. Each device makes a jar the first time a page
/// needs it, so the user signs in once per device in each isolated
/// Workspace.
enum PageJar: Hashable, Codable, Sendable {
    /// WebKit's default store.
    case shared
    /// An isolated Workspace's own store, named for the Workspace's id.
    case workspace(String)
    /// The private session's store, in memory.
    case privateSession

    /// The jar of a page in `workspace`: its own when it is isolated.
    static func of(workspace: OutlineRow) -> PageJar {
        workspace.isolated ? .workspace(workspace.id) : .shared
    }

    /// The identifier of the persistent store that holds the jar, for a
    /// jar with a store of its own. It is derived from the Workspace's id
    /// alone, so the same Workspace finds its store on every launch, and
    /// the store's identifier says which Workspace it was for with no
    /// record kept beside it.
    var identifier: UUID? {
        switch self {
        case .shared, .privateSession: nil
        case .workspace(let id): Self.identifier(named: "sval.workspace." + id)
        }
    }

    /// A UUID of RFC 9562's version 8 made from the first 16 bytes of
    /// `name`'s SHA-256. WebKit refuses the all-zero UUID, which the
    /// version and variant bits rule out.
    private static func identifier(named name: String) -> UUID {
        var bytes = Array(SHA256.hash(data: Data(name.utf8)).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x80
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                           bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }
}

/// A jar and the WebKit store that holds it, which a page is made with.
@MainActor
struct PageStore {
    let jar: PageJar
    let data: WKWebsiteDataStore

    static var shared: PageStore { PageStore(jar: .shared, data: .default()) }
}

/// The WebKit stores the app's pages use, one per jar. Every web view the
/// app makes takes its configuration from `configuration(_:in:)`, so no
/// page loads in a store other than its jar's.
@MainActor
final class WebStores {
    /// The private session's store: cookies, cache and site storage in
    /// memory, shared by the session's tabs as a private window's are, and
    /// dropped with it. WebKit keeps one per store object, so a store is
    /// made once a session and never again (Firefox for iOS,
    /// `DefaultWKEngineConfigurationProvider`).
    private var session: WKWebsiteDataStore?
    /// Each isolated jar's store opened since launch, by identifier, so
    /// every page of one jar is made with one store object.
    private var opened: [UUID: WKWebsiteDataStore] = [:]
    /// The stores `prune` has emptied since a page was last made in them.
    /// It opens none of these again.
    private var emptied: Set<UUID> = []
    private var pruning = false

    /// The store that holds `jar`.
    func store(for jar: PageJar) -> PageStore {
        guard let identifier = jar.identifier else {
            if jar == .shared { return .shared }
            let store = session ?? .nonPersistent()
            session = store
            return PageStore(jar: jar, data: store)
        }
        let store = opened[identifier] ?? Self.open(identifier)
        opened[identifier] = store
        emptied.remove(identifier)
        return PageStore(jar: jar, data: store)
    }

    /// Drops the private session's store, so the next session's pages get
    /// a new one.
    func endPrivateSession() {
        session = nil
    }

    /// The configuration of every web view the app makes, holding `store`'s
    /// data. `given` is WebKit's copy of an opener's configuration for a
    /// window its page opens, which already holds the opener's store: the
    /// caller passes the opener page's own `store`, since WebKit makes the
    /// window's page a related page of the opener's
    /// (`UIDelegate::UIClient::createNewPage`).
    static func configuration(_ given: WKWebViewConfiguration? = nil, in store: PageStore) -> WKWebViewConfiguration {
        let configuration = given ?? WKWebViewConfiguration()
        configuration.websiteDataStore = store.data
        return configuration
    }

    /// Removes each store whose identifier `wanted` doesn't name, with its
    /// cookies and site data: an isolated Workspace deleted or no longer
    /// isolated, on this device or another (isolated workspaces spec §4,
    /// §5). Every store with an identifier is a jar's, since only `store`
    /// makes one. `wanted` is asked again before each removal, so a store
    /// a page was made in meanwhile stays, and answers nil while the tree
    /// is not read yet, which removes nothing. WebKit refuses to remove a
    /// store a web view still uses (`+[WKWebsiteDataStore
    /// removeDataStoreForIdentifier:completionHandler:]`), and a later call
    /// removes it once none does. A store made again with a removed
    /// store's identifier can still read the removed store's cookies, so
    /// the store's data is removed through the store before its files go.
    /// That gives the store a session in the network process, which
    /// outlives the store's release for a while, and WebKit refuses to
    /// remove a store with a session
    /// (`WebsiteDataStore::removeDataStoreWithIdentifier`). The store's data
    /// is gone by then, and a later call removes its emptied files. That
    /// call leaves the store unopened: opening it gives it another session,
    /// and makes a store again that WebKit has removed and still lists, so
    /// calls close together could keep it on disk.
    /// Returns how many were removed.
    @discardableResult
    func prune(wanted: @MainActor () -> Set<UUID>?) async -> Int {
        guard !pruning, wanted() != nil else { return 0 }
        pruning = true
        defer { pruning = false }
        var removed = 0
        for identifier in await WKWebsiteDataStore.allDataStoreIdentifiers {
            guard let keep = wanted(), !keep.contains(identifier) else { continue }
            if !emptied.contains(identifier) {
                await Self.clear(opened.removeValue(forKey: identifier) ?? Self.open(identifier))
                guard let keep = wanted(), !keep.contains(identifier) else { continue }
                // A page made in the store meanwhile and closed again may
                // have left data in it (`store(for:)`).
                if opened[identifier] == nil { emptied.insert(identifier) }
            }
            do {
                try await WKWebsiteDataStore.remove(forIdentifier: identifier)
                removed += 1
            } catch {
                Diagnostics.log("jars: a Workspace's store was not removed: \(Diagnostics.name(error))")
            }
        }
        if removed > 0 { Diagnostics.log("jars: removed \(removed) Workspace store(s)") }
        return removed
    }

    /// Removes every site's cookies, storage and cache from every store on
    /// disk: the shared one and each isolated Workspace's. The private
    /// session's is its own.
    static func clearAll() async {
        await clear(.default())
        for identifier in await WKWebsiteDataStore.allDataStoreIdentifiers {
            await clear(open(identifier))
        }
    }

    /// The store with `identifier`, held only by the caller.
    /// `+[WKWebsiteDataStore dataStoreForIdentifier:]` autoreleases the
    /// store it returns, and the main thread's pool keeps it alive until
    /// the run loop next sleeps, which a busy run loop puts off past
    /// `prune`'s removal. WebKit refuses to remove a store that is alive
    /// and has a network session
    /// (`WebsiteDataStore::removeDataStoreWithIdentifier`), so the store is
    /// made in a pool of its own.
    private static func open(_ identifier: UUID) -> WKWebsiteDataStore {
        autoreleasepool { WKWebsiteDataStore(forIdentifier: identifier) }
    }

    /// Removes every site's cookies, storage and cache from `store`.
    private static func clear(_ store: WKWebsiteDataStore) async {
        await store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast)
    }
}
