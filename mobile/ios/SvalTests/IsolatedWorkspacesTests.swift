// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Network
import WebKit
import XCTest
@testable import Sval

/// An isolated Workspace's tabs load in its own store, follow its flag as
/// another device changes it, and its store goes when it is deleted, here
/// or on another device (isolated workspaces spec §4, §5), through the
/// whole app.
@MainActor
final class IsolatedWorkspacesTests: AppModelTestCase {
    private var server: LocalServer!

    override func setUp() async throws {
        try await super.setUp()
        server = try await LocalServer.start()
        let server = server!
        addTeardownBlock { server.stop() }
    }

    /// The other device's isolated Workspace with one tab, and the phone
    /// launched with that tab's page made and loaded.
    private func launched() async throws -> (model: AppModel, workspace: String, tab: String) {
        let workspace = AppHarness.id()
        let tab = AppHarness.id()
        addTeardownBlock {
            if let identifier = PageJar.workspace(workspace).identifier {
                try? await WKWebsiteDataStore.remove(forIdentifier: identifier)
            }
        }
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Work", "id": workspace, "isolated": true],
            ["kind": "addTab", "parent": workspace, "name": "Here", "url": server.url("here").absoluteString,
             "id": tab],
        ])
        let model = try await harness.launch()
        model.browser.select(tab)
        try await loaded(model, tab)
        return (model, workspace, tab)
    }

    private func loaded(_ model: AppModel, _ tab: String) async throws {
        try await harness.until("the tab's page loads", limit: .seconds(20)) {
            guard let view = model.browser.pages[tab]?.view else { return false }
            return view.url?.lastPathComponent == "here" && !view.isLoading
        }
    }

    private func listed(_ workspace: String) async -> Bool {
        guard let identifier = PageJar.workspace(workspace).identifier else { return false }
        return await WKWebsiteDataStore.allDataStoreIdentifiers.contains(identifier)
    }

    /// Waits, through the phone's passes, until the Workspace's store is
    /// gone from disk.
    private func storeRemoved(_ workspace: String) async throws {
        for _ in 0..<100 {
            if !(await listed(workspace)) { return }
            await harness.pass()
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTFail("the Workspace's store is still on disk")
    }

    func testAnIsolatedWorkspacesTabLoadsInItsOwnStore() async throws {
        let (model, workspace, tab) = try await launched()
        let page = try XCTUnwrap(model.browser.pages[tab])
        XCTAssertEqual(page.store.jar, .workspace(workspace))
        XCTAssertEqual(page.view.configuration.websiteDataStore.identifier, PageJar.workspace(workspace).identifier)
        let isListed = await listed(workspace)
        XCTAssertTrue(isListed, "WebKit keeps the Workspace's store on disk")
    }

    /// Another device stops isolating the Workspace: its tab is made again
    /// in the shared store, and the Workspace's store goes with its data.
    func testATabFollowsItsWorkspaceOutOfIsolation() async throws {
        let (model, workspace, tab) = try await launched()
        // Held weakly: a strong reference would keep the page's web view,
        // and with it the Workspace's store, in use.
        weak var before = try XCTUnwrap(model.browser.pages[tab])
        try await harness.peerEdits([["kind": "setIsolation", "id": workspace, "isolated": false]])
        await harness.pass()
        try await harness.until("the tab's page is made again in the shared store", limit: .seconds(20)) {
            model.browser.pages[tab]?.store.jar == .shared
        }
        let after = try XCTUnwrap(model.browser.pages[tab])
        XCTAssertFalse(after === before)
        XCTAssertTrue(after.view.configuration.websiteDataStore === WKWebsiteDataStore.default())
        try await loaded(model, tab)
        try await storeRemoved(workspace)

        try await harness.peerEdits([["kind": "setIsolation", "id": workspace, "isolated": true]])
        await harness.pass()
        try await harness.until("the tab's page is made again in the Workspace's store", limit: .seconds(20)) {
            model.browser.pages[tab]?.store.jar == .workspace(workspace)
        }
    }

    /// A phone whose own copy starts over, with the folder out of reach,
    /// shows a tree without the folder's Workspaces until a pass reads
    /// them back. The isolated Workspace's store, which holds its
    /// sign-ins, stays on disk meanwhile.
    func testACopyStartingOverKeepsAnIsolatedWorkspacesStore() async throws {
        let (_, workspace, _) = try await launched()
        try await harness.quit()
        try FileManager.default.removeItem(at: harness.ownCopy.appending(path: topDir, directoryHint: .isDirectory))

        let relaunched = try await harness.launch(ready: { $0.ownWorkspace != nil })
        XCTAssertNil(relaunched.row(workspace), "the fresh copy's tree lacks the folder's Workspace")
        // Each pass ends in a refresh, which is what removes a store.
        for _ in 0..<20 {
            await harness.pass()
            try await Task.sleep(for: .milliseconds(100))
        }
        let kept = await listed(workspace)
        XCTAssertTrue(kept, "the Workspace's store is still on disk")
    }

    /// A tab moved into a shared Workspace leaves the isolated one's store.
    func testATabMovedOutOfAnIsolatedWorkspaceLeavesItsStore() async throws {
        let (model, _, tab) = try await launched()
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        let moved = await model.edit(["kind": "moveNode", "id": tab, "newParent": own], side: .shared)
        XCTAssertTrue(moved)
        try await harness.until("the moved tab's page is in the shared store", limit: .seconds(20)) {
            model.browser.pages[tab]?.store.jar == .shared
        }
    }

    /// The isolated flag this phone writes is the desktop's own field, so
    /// the other device reads it: made isolated, then shared, then
    /// isolated again through Edit Workspace's save.
    func testIsolationMadeHereSyncs() async throws {
        // The other device's first pass makes the folder's Sval data, which
        // the phone's passes write to.
        try await harness.peerSyncs()
        let model = try await harness.launch()
        let made = await model.addWorkspace(named: "Work", emoji: nil, color: nil, isolated: true)
        let id = try XCTUnwrap(made)
        addTeardownBlock {
            if let identifier = PageJar.workspace(id).identifier {
                try? await WKWebsiteDataStore.remove(forIdentifier: identifier)
            }
        }
        XCTAssertEqual(model.row(id)?.isolated, true)
        try await peerSees(id, isolated: true)

        let stopped = await model.setIsolation(id, isolated: false)
        XCTAssertTrue(stopped)
        XCTAssertEqual(model.row(id)?.isolated, false)
        try await peerSees(id, isolated: false)
        let again = await model.setIsolation(id, isolated: false)
        XCTAssertFalse(again, "a Workspace already shared writes nothing")

        let row = try XCTUnwrap(model.row(id))
        let saved = await model.saveLook(row, name: "Office", emoji: nil, color: nil, isolated: true)
        XCTAssertTrue(saved)
        XCTAssertEqual(model.row(id)?.name, "Office")
        XCTAssertEqual(model.row(id)?.isolated, true)
        try await peerSees(id, isolated: true)
    }

    private func peerSees(_ id: String, isolated: Bool) async throws {
        await harness.pass()
        try await harness.peerSyncs()
        let rows = await harness.peer.outline()
        XCTAssertEqual(rows.first { $0.id == id }?.isolated, isolated)
    }

    /// A move asks first when it takes tabs into another jar: from or into
    /// an isolated Workspace, never between two shared ones or within one.
    func testAMoveCountsTheTabsItTakesIntoAnotherJar() async throws {
        let (model, isolated, tab) = try await launched()
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        let made = await model.addWorkspace(named: "Home", emoji: nil, color: nil)
        let shared = try XCTUnwrap(made)
        let url = server.url("there")
        let first = await model.addTab(to: own, url: url, side: .shared)
        let second = await model.addTab(to: own, url: url, side: .shared)
        let ownTab = try XCTUnwrap(first.flatMap(model.row))
        let otherTab = try XCTUnwrap(second.flatMap(model.row))
        let grouped = await model.addGroup(named: "Both", in: own, holding: [ownTab, otherTab])
        let group = try XCTUnwrap(grouped.flatMap(model.row))
        let isolatedTab = try XCTUnwrap(model.row(tab))

        XCTAssertEqual(model.tabsCrossingJar([group], to: isolated), 2, "a group takes its tabs")
        XCTAssertEqual(model.tabsCrossingJar([isolatedTab], to: shared), 1, "out of an isolated Workspace")
        XCTAssertEqual(model.tabsCrossingJar([isolatedTab], to: isolated), 0, "within one Workspace")
        XCTAssertEqual(model.tabsCrossingJar([group], to: shared), 0, "between shared Workspaces")
    }

    func testDeletingAnIsolatedWorkspaceHereRemovesItsStore() async throws {
        let (model, workspace, _) = try await launched()
        await model.deleteWorkspace(workspace)
        try await storeRemoved(workspace)
    }

    func testAnotherDeviceDeletingAnIsolatedWorkspaceRemovesItsStore() async throws {
        let (_, workspace, _) = try await launched()
        try await harness.peerEdits([["kind": "remove", "id": workspace]])
        try await storeRemoved(workspace)
    }
}
