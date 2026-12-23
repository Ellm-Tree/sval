// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// The tabs in front a pass gives back, worked out only when the tree's
/// change may have moved a row, against working them out after every pass
/// from the whole outline.
@MainActor
final class TabsInFrontTests: XCTestCase {
    /// The edits the gated run makes for `read`, after a pass whose whole
    /// outline is `after`, and the edits the ungated run makes.
    private func both(_ before: OutlineIndex, _ read: TreeRead, after: [OutlineRow],
                      inFront: Set<String>) -> (gated: NSArray, ungated: NSArray) {
        var gated: [[String: Any]] = []
        if case .whole(_, let rows) = read {
            gated = AppModel.keptInFrontOps(before, after: rows, privateIds: [], inFront: inFront.contains)
        }
        let ungated = AppModel.keptInFrontOps(before, after: after, privateIds: [], inFront: inFront.contains)
        return (gated as NSArray, ungated as NSArray)
    }

    func testTheGatedPassGivesBackWhatEveryPassWould() async {
        let id = TwoDevices.id
        let devices = TwoDevices()
        let store = TreeStore()
        let inFront: Set<String> = [id(3), id(5)]
        devices.desktopEdits(#"""
            [{"kind":"addWorkspace","name":"Work","id":"\#(id(1))"},
             {"kind":"addWorkspace","name":"Home","id":"\#(id(8))"},
             {"kind":"addGroup","parent":"\#(id(1))","name":"Docs","id":"\#(id(2))"},
             {"kind":"addTab","parent":"\#(id(2))","name":"One","url":"https://one.example/","id":"\#(id(3))"},
             {"kind":"addTab","parent":"\#(id(1))","name":"Two","url":"https://two.example/","id":"\#(id(4))"},
             {"kind":"addTab","parent":"\#(id(1))","name":"Three","url":"https://three.example/","id":"\#(id(5))"}]
            """#)
        devices.phoneSyncs()
        await store.refresh(from: devices.phone, own: [])
        let steps: [(String, () -> Void)] = [
            ("a tab in front renamed elsewhere", {
                devices.desktopEdits(#"[{"kind":"rename","id":"\#(id(3))","name":"Uno"}]"#)
            }),
            ("a tab behind closed elsewhere", {
                devices.desktopEdits(#"[{"kind":"remove","id":"\#(id(4))"}]"#)
            }),
            ("a tab in front closed elsewhere", {
                devices.desktopEdits(#"[{"kind":"remove","id":"\#(id(5))"}]"#)
            }),
            ("a tab in front's group moved elsewhere", {
                devices.desktopEdits(#"[{"kind":"moveNode","id":"\#(id(2))","newParent":"\#(id(8))"}]"#)
            }),
            ("a tab in front labelled elsewhere", {
                devices.desktopEdits(#"[{"kind":"setLabel","id":"\#(id(3))","label":"Mine"}]"#)
            }),
            ("a tab in front's group closed elsewhere", {
                devices.desktopEdits(#"[{"kind":"remove","id":"\#(id(2))"}]"#)
            }),
            ("a tab in front's Workspace closed elsewhere", {
                devices.desktopEdits(#"[{"kind":"remove","id":"\#(id(8))"}]"#)
            }),
            ("nothing elsewhere", {}),
        ]
        var gaveBack = 0
        for (name, step) in steps {
            step()
            let before = store.index
            devices.phoneSyncs()
            let read = devices.phone.treeRead(since: store.revision)
            let (gated, ungated) = both(before, read, after: devices.phone.outline(), inFront: inFront)
            XCTAssertEqual(gated, ungated, name)
            gaveBack += ungated.count
            store.install(read, own: [])
        }
        XCTAssertGreaterThan(gaveBack, 0, "the run reached a tab given back")
    }

    /// A peer that moves a tab in front's group under a node of a kind a
    /// newer build wrote takes the tab out of the outline. The engine reads
    /// that change as structural (`ffi::a_group_moved_out_of_reach_is_a_structural_change`),
    /// so the gated pass works it out from the whole outline as every pass
    /// would.
    func testAGroupMovedOutOfReachGivesItsTabBack() {
        func row(_ id: String, _ parent: String?, _ kind: NodeKind, depth: UInt32) -> OutlineRow {
            OutlineRow(id: id, parentId: parent, depth: depth, kind: kind, name: id, url: kind == .tab ? "https://\(id).example/" : nil,
                       icon: nil, local: false, emoji: nil, label: nil, color: nil, transparency: nil, pinned: false,
                       agent: nil, agentDevice: nil, device: nil, isolated: false, shares: nil)
        }
        let before = OutlineIndex([row("w", nil, .workspace, depth: 0), row("board", "w", .unknown("board"), depth: 1),
                                   row("g", "w", .group, depth: 1), row("t", "g", .tab, depth: 2),
                                   row("x", "w", .tab, depth: 1)])
        let after = [row("w", nil, .workspace, depth: 0), row("board", "w", .unknown("board"), depth: 1),
                     row("x", "w", .tab, depth: 1)]
        let (gated, ungated) = both(before, .whole(revision: 2, after), after: after, inFront: ["t"])
        XCTAssertEqual(gated, ungated)
        XCTAssertEqual(ungated.count, 1, "the tab comes back")
    }

    /// A tab with a cookie jar of its own keeps it when it is given back:
    /// without the mark its page would load signed out, in the shared jar.
    func testAnIsolatedTabGivenBackKeepsItsOwnJar() {
        func row(_ id: String, _ parent: String?, _ kind: NodeKind, isolated: Bool = false) -> OutlineRow {
            OutlineRow(id: id, parentId: parent, depth: parent == nil ? 0 : 1, kind: kind, name: id,
                       url: kind == .tab ? "https://\(id).example/" : nil, icon: nil, local: false, emoji: nil,
                       label: nil, color: nil, transparency: nil, pinned: false, agent: nil, agentDevice: nil,
                       device: nil, isolated: isolated, shares: nil)
        }
        let after = [row("w", nil, .workspace), row("x", "w", .tab)]
        let before = OutlineIndex(after + [row("own", "w", .tab, isolated: true), row("plain", "w", .tab)])
        let ops = AppModel.keptInFrontOps(before, after: after, privateIds: [], inFront: { _ in true })
        let isolated = Dictionary(uniqueKeysWithValues: ops.compactMap { op in
            (op["id"] as? String).map { ($0, op["isolated"] as? Bool ?? false) }
        })
        XCTAssertEqual(isolated, ["own": true, "plain": false])
    }

    /// A tab given back goes where Undo of its close would put it: into
    /// its group wherever another device moved that, and at the end of its
    /// Workspace once the group has gone.
    func testATabGivenBackGoesWhereUndoWouldPutIt() {
        func row(_ id: String, _ parent: String?, _ kind: NodeKind, depth: UInt32 = 1) -> OutlineRow {
            OutlineRow(id: id, parentId: parent, depth: depth, kind: kind, name: id,
                       url: kind == .tab ? "https://\(id).example/" : nil, icon: nil, local: false, emoji: nil,
                       label: nil, color: nil, transparency: nil, pinned: false, agent: nil, agentDevice: nil,
                       device: nil, isolated: false, shares: nil)
        }
        func places(_ ops: [[String: Any]]) -> [String] {
            ops.map { op in
                let fields = ["parent", "before", "after"].compactMap { key in op[key].map { "\(key)=\($0)" } }
                return ([op["kind"] as? String ?? "?", op["id"] as? String ?? "?"] + fields).joined(separator: " ")
            }
        }
        let before = OutlineIndex([
            row("w", nil, .workspace, depth: 0), row("a", "w", .tab), row("g", "w", .group),
            row("s", "g", .tab, depth: 2), row("t", "g", .tab, depth: 2), row("u", "g", .tab, depth: 2),
            row("z", "w", .tab), row("v", nil, .workspace, depth: 0), row("x", "v", .tab),
        ])
        let groupGone = [row("w", nil, .workspace, depth: 0), row("a", "w", .tab), row("z", "w", .tab),
                         row("v", nil, .workspace, depth: 0), row("x", "v", .tab)]
        XCTAssertEqual(places(AppModel.keptInFrontOps(before, after: groupGone, privateIds: [], inFront: { $0 == "t" })),
                       ["addTab t parent=w before=z"], "the end of its Workspace")

        let groupMoved = [row("w", nil, .workspace, depth: 0), row("a", "w", .tab), row("z", "w", .tab),
                          row("v", nil, .workspace, depth: 0), row("x", "v", .tab), row("g", "v", .group),
                          row("s", "g", .tab, depth: 2), row("u", "g", .tab, depth: 2)]
        XCTAssertEqual(places(AppModel.keptInFrontOps(before, after: groupMoved, privateIds: [], inFront: { $0 == "t" })),
                       ["addTab t parent=g before=s after=u"], "its group, in the Workspace it moved to")

        let workspaceGone = [row("v", nil, .workspace, depth: 0), row("x", "v", .tab), row("g", "v", .group)]
        XCTAssertTrue(AppModel.keptInFrontOps(before, after: workspaceGone, privateIds: [], inFront: { $0 == "t" }).isEmpty,
                      "a Workspace that was deleted takes its tabs with it")
    }
}

/// The tab in front through the whole model: a refresh keeps the one
/// another device closed, whichever way the close reached this phone's
/// copy, and leaves closed the one the user closed here.
@MainActor
final class TabsInFrontModelTests: AppModelTestCase {
    private let workspace = AppHarness.id()
    private let tabs = [AppHarness.id(), AppHarness.id(), AppHarness.id()]

    private func launched() async throws -> AppModel {
        var ops: [[String: Any]] = [["kind": "addWorkspace", "name": "Desk", "id": workspace]]
        for (n, tab) in tabs.enumerated() {
            ops.append(["kind": "addTab", "parent": workspace, "name": "Tab \(n)", "url": "about:blank", "id": tab])
        }
        try await harness.peerEdits(ops)
        return try await harness.launch()
    }

    /// The close reaches the copy with no pass of the model's, so the
    /// refresh alone has to tell that another device made it.
    func testARefreshKeepsTheTabInFrontAnotherDeviceClosed() async throws {
        let model = try await launched()
        let syncer = try XCTUnwrap(model.syncer)
        let front = tabs[1], behind = tabs[2]
        model.browser.select(front)
        try await harness.peerEdits([["kind": "remove", "id": front], ["kind": "remove", "id": behind]])
        _ = try await syncer.sync(shared: harness.folder, syncKey: harness.syncKey)
        let merged = await syncer.outline()
        XCTAssertFalse(merged.contains { $0.id == front }, "the close arrived")

        await model.refreshRows()
        XCTAssertEqual(model.row(front)?.parentId, workspace, "the tab in front is given back")
        XCTAssertEqual(model.children(of: workspace).map(\.id), [tabs[0], front], "where it was")
        XCTAssertEqual(model.browser.currentTabId, front)
        XCTAssertNil(model.row(behind), "the tab behind stays closed")
        XCTAssertEqual(model.rows, try harness.savedRows(), "the tree shown is the one saved")

        await harness.pass()
        try await harness.peerSyncs()
        let peerRows = await harness.peer.outline()
        XCTAssertTrue(peerRows.contains { $0.id == front }, "the other device has the tab again")
        XCTAssertFalse(peerRows.contains { $0.id == behind })
    }

    func testATabTheUserClosesInFrontStaysClosed() async throws {
        let model = try await launched()
        let front = tabs[1]
        model.browser.select(front)
        let closed = await model.browser.close(try XCTUnwrap(model.row(front)))
        XCTAssertNotNil(closed)
        XCTAssertNil(model.row(front), "the refresh after the close gave nothing back")
        await harness.pass()
        XCTAssertNil(model.row(front), "nor did the pass that carried it")
        XCTAssertNotEqual(model.browser.currentTabId, front)
        try await harness.peerSyncs()
        let peerRows = await harness.peer.outline()
        XCTAssertFalse(peerRows.contains { $0.id == front }, "the other device closed it too")
    }

    /// The other device's close and the user's own, of two tabs, in one
    /// pass: the user's stays closed.
    func testAPassAfterTheUsersCloseGivesBackOnlyWhatAnotherDeviceClosed() async throws {
        let model = try await launched()
        let front = tabs[1]
        model.browser.select(front)
        _ = await model.browser.close(try XCTUnwrap(model.row(front)))
        let next = try XCTUnwrap(model.browser.currentTabId, "another tab came to the front")
        try await harness.peerEdits([["kind": "remove", "id": next]])
        await harness.pass()
        XCTAssertNotNil(model.row(next), "the tab in front that the other device closed is kept")
        XCTAssertNil(model.row(front), "the tab the user closed stays closed")
    }
}
