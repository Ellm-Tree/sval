// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// Which WebKit store each page's jar is, and that an isolated Workspace's
/// store keeps its cookies from every other (isolated workspaces spec §2,
/// §4).
@MainActor
final class WebStoresTests: XCTestCase {
    /// The isolated jars a test made, whose stores go when it ends.
    private var made: [PageJar] = []

    override func tearDown() async throws {
        for identifier in made.compactMap(\.identifier) {
            try? await WKWebsiteDataStore.remove(forIdentifier: identifier)
        }
        made = []
    }

    private func isolated(_ name: String = UUID().uuidString.lowercased()) -> PageJar {
        let jar = PageJar.workspace(name)
        made.append(jar)
        return jar
    }

    private static func workspace(_ id: String, isolated: Bool) -> OutlineRow {
        OutlineRow(id: id, parentId: nil, depth: 0, kind: .workspace, name: id, url: nil, icon: nil, local: false,
                   emoji: nil, label: nil, color: nil, transparency: nil, pinned: false, agent: nil,
                   agentDevice: nil, device: nil, isolated: isolated, shares: nil)
    }

    private func page(in store: PageStore, configuration: WKWebViewConfiguration? = nil) -> Page {
        Page(tabId: "tab", media: .allow, store: store, configuration: configuration, scriptAllowed: { _, _ in true },
             onNavigate: { _, _, _, _, _ in }, onState: {}, onScroll: { _, _ in })
    }

    /// Whether WebKit lists a store for `jar` on disk.
    private func listed(_ jar: PageJar) async -> Bool {
        guard let identifier = jar.identifier else { return false }
        return await WKWebsiteDataStore.allDataStoreIdentifiers.contains(identifier)
    }

    /// Puts a cookie in `store`, and waits until WebKit lists its store.
    private func setCookie(_ name: String, in store: PageStore) async throws {
        let cookie = try XCTUnwrap(HTTPCookie(properties: [
            .domain: "jar.sval.invalid", .path: "/", .name: name, .value: "1",
            .expires: Date.now.addingTimeInterval(3600),
        ]))
        await store.data.httpCookieStore.setCookie(cookie)
        guard store.jar.identifier != nil else { return }
        var waits = 0
        while !(await listed(store.jar)), waits < 200 {
            try await Task.sleep(for: .milliseconds(50))
            waits += 1
        }
        let isListed = await listed(store.jar)
        XCTAssertTrue(isListed, "WebKit lists the jar's store once it holds a cookie")
    }

    private func cookieNames(in store: PageStore) async -> Set<String> {
        Set(await store.data.httpCookieStore.allCookies().filter { $0.domain.contains("jar.sval.invalid") }.map(\.name))
    }

    func testAWorkspaceHasAJarOfItsOwnOnlyWhileIsolated() {
        XCTAssertEqual(PageJar.of(workspace: Self.workspace("w", isolated: true)), .workspace("w"))
        XCTAssertEqual(PageJar.of(workspace: Self.workspace("w", isolated: false)), .shared)
    }

    /// The identifier is the same on every launch, so the Workspace finds
    /// its sign-ins again, and differs between Workspaces.
    func testAnIsolatedWorkspacesStoreIsNamedForItsIdAlone() {
        let one = PageJar.workspace("9f3c3c55-6ef3-4c2b-9d7c-0e8f0a0c1d11")
        XCTAssertEqual(one.identifier, PageJar.workspace("9f3c3c55-6ef3-4c2b-9d7c-0e8f0a0c1d11").identifier)
        XCTAssertNotEqual(one.identifier, PageJar.workspace("9f3c3c55-6ef3-4c2b-9d7c-0e8f0a0c1d12").identifier)
        XCTAssertNotNil(one.identifier)
        XCTAssertNil(PageJar.shared.identifier)
        XCTAssertNil(PageJar.privateSession.identifier)
    }

    func testEachJarHasItsStore() {
        let stores = WebStores()
        XCTAssertTrue(stores.store(for: .shared).data === WKWebsiteDataStore.default())
        let jar = isolated()
        let store = stores.store(for: jar)
        XCTAssertEqual(store.data.identifier, jar.identifier)
        XCTAssertTrue(store.data.isPersistent)
        XCTAssertTrue(stores.store(for: jar).data === store.data, "a jar's pages share one store")
        let session = stores.store(for: .privateSession)
        XCTAssertFalse(session.data.isPersistent)
        XCTAssertTrue(stores.store(for: .privateSession).data === session.data)
        stores.endPrivateSession()
        XCTAssertFalse(stores.store(for: .privateSession).data === session.data, "a new session has a new store")
    }

    /// Every web view takes its configuration from one function, which
    /// gives it its jar's store, a window's copy of its opener's included.
    func testAPageIsMadeInItsJarsStore() {
        let stores = WebStores()
        let store = stores.store(for: isolated())
        let made = page(in: store)
        defer { made.close() }
        XCTAssertTrue(made.view.configuration.websiteDataStore === store.data)
        XCTAssertEqual(made.store.jar, store.jar)
        XCTAssertFalse(made.isPrivate)

        let opener = WKWebViewConfiguration()
        opener.websiteDataStore = store.data
        XCTAssertTrue(WebStores.configuration(opener, in: store) === opener)
        XCTAssertTrue(opener.websiteDataStore === store.data)
        XCTAssertTrue(WebStores.configuration(in: .shared).websiteDataStore === WKWebsiteDataStore.default())

        let privately = page(in: stores.store(for: .privateSession))
        defer { privately.close() }
        XCTAssertTrue(privately.isPrivate)
        XCTAssertFalse(privately.view.configuration.websiteDataStore.isPersistent)
    }

    /// A sign-in in an isolated Workspace is seen in no other jar, and the
    /// shared jar's in none of the isolated ones.
    func testAnIsolatedWorkspacesCookiesStayInIt() async throws {
        let stores = WebStores()
        let work = stores.store(for: isolated())
        let home = stores.store(for: isolated())
        let name = "c" + UUID().uuidString.prefix(8).lowercased()
        try await setCookie(name + "work", in: work)
        try await setCookie(name + "shared", in: .shared)
        let inWork = await cookieNames(in: work)
        let inHome = await cookieNames(in: home)
        let inShared = await cookieNames(in: .shared)
        XCTAssertTrue(inWork.contains(name + "work"))
        XCTAssertFalse(inWork.contains(name + "shared"))
        XCTAssertFalse(inHome.contains(name + "work"))
        XCTAssertFalse(inHome.contains(name + "shared"))
        XCTAssertFalse(inShared.contains(name + "work"))
        for cookie in await WKWebsiteDataStore.default().httpCookieStore.allCookies() where cookie.name.hasPrefix(name) {
            await WKWebsiteDataStore.default().httpCookieStore.deleteCookie(cookie)
        }
    }

    /// A store no Workspace names goes with its data. One still named
    /// stays, and nothing goes before the tree is read.
    func testPruningRemovesTheStoresNoWorkspaceNames() async throws {
        let stores = WebStores()
        let kept = isolated()
        let gone = isolated()
        try await setCookie("kept", in: stores.store(for: kept))
        try await setCookie("gone", in: stores.store(for: gone))
        let keptId = try XCTUnwrap(kept.identifier)

        let unread = await stores.prune { nil }
        XCTAssertEqual(unread, 0)
        let goneListedBefore = await listed(gone)
        XCTAssertTrue(goneListedBefore, "nothing goes before the tree is read")

        await stores.prune { [keptId] }
        let goneListed = await listed(gone)
        let keptListed = await listed(kept)
        XCTAssertFalse(goneListed, "the store no Workspace names is removed")
        XCTAssertTrue(keptListed, "the named store stays")
        let keptCookies = await cookieNames(in: stores.store(for: kept))
        XCTAssertTrue(keptCookies.contains("kept"))
        let goneCookies = await cookieNames(in: stores.store(for: gone))
        XCTAssertFalse(goneCookies.contains("gone"), "a jar made again starts signed out")
    }

    /// Clear Browsing Data reaches every isolated Workspace's store.
    func testClearingBrowsingDataClearsEveryStore() async throws {
        let stores = WebStores()
        let work = stores.store(for: isolated())
        try await setCookie("work", in: work)
        await WebStores.clearAll()
        let left = await cookieNames(in: work)
        XCTAssertTrue(left.isEmpty, "left \(left)")
    }
}
