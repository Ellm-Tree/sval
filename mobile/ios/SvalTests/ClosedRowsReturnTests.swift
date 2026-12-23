// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

@testable import Sval
import XCTest

/// Undo of a close whose place another device has since deleted: the tab,
/// split or group goes to the end of its Workspace, or of the Workspace
/// shown when its own has gone too.
@MainActor
final class ClosedRowsReturnTests: XCTestCase {
    private func row(_ id: String, _ parent: String?, _ kind: NodeKind, depth: UInt32 = 1) -> OutlineRow {
        OutlineRow(id: id, parentId: parent, depth: depth, kind: kind, name: "N\(id)",
                   url: kind == .tab ? "https://\(id).example/" : nil, icon: nil, local: false, emoji: nil,
                   label: nil, color: nil, transparency: nil, pinned: false, agent: nil, agentDevice: nil,
                   device: nil, isolated: false, shares: nil)
    }

    /// Workspace `w`: tab `a`, then group `g` holding tab `t`, split `s`
    /// with panes `p1` and `p2`, and group `h` with tab `u`. Workspace
    /// `v`: tab `x`.
    private var before: OutlineIndex {
        OutlineIndex([
            row("w", nil, .workspace, depth: 0),
            row("a", "w", .tab),
            row("g", "w", .group),
            row("t", "g", .tab, depth: 2),
            row("s", "g", .split, depth: 2),
            row("p1", "s", .tab, depth: 3),
            row("p2", "s", .tab, depth: 3),
            row("h", "g", .group, depth: 2),
            row("u", "h", .tab, depth: 3),
            row("v", nil, .workspace, depth: 0),
            row("x", "v", .tab),
        ])
    }

    /// The tree once another device deleted group `g`, and the one once
    /// it deleted Workspace `w`.
    private var groupGone: OutlineIndex {
        OutlineIndex(before.rows.filter { ["w", "a", "v", "x"].contains($0.id) })
    }

    private var workspaceGone: OutlineIndex {
        OutlineIndex(before.rows.filter { ["v", "x"].contains($0.id) })
    }

    private func describe(_ ops: [[String: Any]]) -> [String] {
        ops.map { op in
            let fields = ["parent", "newParent", "before", "after"].compactMap { key in op[key].map { "\(key)=\($0)" } }
            return ([op["kind"] as? String ?? "?", op["id"] as? String ?? "?"] + fields).joined(separator: " ")
        }
    }

    private func closed(_ ids: [String], private wasPrivate: Bool = false) throws -> AppModel.Closed {
        let tree = before
        let rows = try ids.map { try XCTUnwrap(tree.row($0)) }
        return AppModel.Closed(rows: rows, place: AppModel.closedPlace(of: rows[0], in: tree), workspace: "w",
                               wasPrivate: wasPrivate)
    }

    func testAClosedSplitGoesToTheEndOfItsWorkspaceOrTheOneShown() throws {
        let split = try closed(["s", "p1", "p2"])
        let home = AppModel.putBackOps([split], in: groupGone, shown: "v")
        XCTAssertEqual(describe(home.ops), ["addSplit s parent=w before=a", "addTab p1 parent=s", "addTab p2 parent=s"])
        XCTAssertEqual(home.ids, ["s"])

        let shown = AppModel.putBackOps([split], in: workspaceGone, shown: "v")
        XCTAssertEqual(describe(shown.ops), ["addSplit s parent=v before=x", "addTab p1 parent=s", "addTab p2 parent=s"],
                       "its Workspace has gone, so the one shown takes it")
        XCTAssertEqual(shown.ids, ["s"])
    }

    func testADeletedGroupGoesToTheEndOfItsWorkspaceOrTheOneShown() throws {
        let tree = before
        let deleted = try XCTUnwrap(AppModel.deletedGroup(try XCTUnwrap(tree.row("h")), keepingContents: false,
                                                          in: tree, wasPrivate: false))
        XCTAssertEqual(describe(try XCTUnwrap(AppModel.restoreOps(deleted, in: groupGone, shown: "v"))),
                       ["addGroup h parent=w", "moveNode h newParent=w before=a", "addTab u parent=h"])
        XCTAssertEqual(describe(try XCTUnwrap(AppModel.restoreOps(deleted, in: workspaceGone, shown: "v"))),
                       ["addGroup h parent=v", "moveNode h newParent=v before=x", "addTab u parent=h"])
        XCTAssertNil(AppModel.restoreOps(deleted, in: workspaceGone, shown: nil), "no Workspace is shown")
    }

    /// The contents that moved up went with the place they moved to, so
    /// the group comes back empty.
    func testAGroupDeletedKeepingItsContentsComesBackToo() throws {
        let tree = before
        let deleted = try XCTUnwrap(AppModel.deletedGroup(try XCTUnwrap(tree.row("h")), keepingContents: true,
                                                          in: tree, wasPrivate: false))
        XCTAssertEqual(describe(try XCTUnwrap(AppModel.restoreOps(deleted, in: groupGone, shown: "v"))),
                       ["addGroup h parent=w", "moveNode h newParent=w before=a"])
        XCTAssertEqual(describe(try XCTUnwrap(AppModel.restoreOps(deleted, in: workspaceGone, shown: "v"))),
                       ["addGroup h parent=v", "moveNode h newParent=v before=x"])
    }

    /// Rows closed together whose places have gone keep their order at
    /// the end.
    func testRowsClosedTogetherGoToTheEndInTheirOrder() throws {
        let ops = AppModel.putBackOps([try closed(["t"]), try closed(["s", "p1", "p2"]), try closed(["h", "u"])],
                                      in: groupGone, shown: nil).ops
        XCTAssertEqual(describe(ops), [
            "addTab t parent=w before=a",
            "addSplit s parent=w before=t", "addTab p1 parent=s", "addTab p2 parent=s",
            "addGroup h parent=w", "moveNode h newParent=w before=s", "addTab u parent=h",
        ])
    }

    /// What was private goes back into its own session or nowhere: the
    /// Workspace shown may be one that syncs.
    func testWhatWasPrivateNeverGoesToTheWorkspaceShown() throws {
        for ids in [["t"], ["s", "p1", "p2"], ["h"]] {
            let entry = try closed(ids, private: true)
            XCTAssertTrue(AppModel.putBackOps([entry], in: workspaceGone, shown: "v").ops.isEmpty, ids[0])
            XCTAssertFalse(AppModel.putBackOps([entry], in: groupGone, shown: "v").ops.isEmpty, ids[0])
        }
        let tree = before
        let deleted = try XCTUnwrap(AppModel.deletedGroup(try XCTUnwrap(tree.row("h")), keepingContents: true,
                                                          in: tree, wasPrivate: true))
        XCTAssertNil(AppModel.restoreOps(deleted, in: workspaceGone, shown: "v"))
    }
}
