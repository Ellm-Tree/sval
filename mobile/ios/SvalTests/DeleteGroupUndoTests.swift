// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

@testable import Sval
import XCTest

/// Undo of Delete Group puts the group back as it was, in one batch:
/// everything it held under its own ids, or the contents it kept moved
/// back into it.
@MainActor
final class DeleteGroupUndoTests: XCTestCase {
    private func row(_ id: String, _ parent: String?, _ kind: NodeKind, depth: UInt32 = 1, label: String? = nil,
                     emoji: String? = nil, color: String? = nil, shares: [Double]? = nil,
                     local: Bool = false) -> OutlineRow {
        OutlineRow(id: id, parentId: parent, depth: depth, kind: kind, name: "N\(id)",
                   url: kind == .tab ? "https://\(id).example/" : nil, icon: nil, local: local, emoji: emoji,
                   label: label, color: color, transparency: nil, pinned: false, agent: nil, agentDevice: nil,
                   device: nil, isolated: false, shares: shares)
    }

    /// Workspace `w`: tab `a`, group `g`, tab `z`. `g` holds tab `t1`
    /// labelled, group `h` with tab `t2`, and split `s` with panes `p1`
    /// and `p2`.
    private var before: OutlineIndex {
        OutlineIndex([
            row("w", nil, .workspace, depth: 0),
            row("a", "w", .tab),
            row("g", "w", .group, emoji: "📁", color: "blue"),
            row("t1", "g", .tab, depth: 2, label: "Mine"),
            row("h", "g", .group, depth: 2),
            row("t2", "h", .tab, depth: 3),
            row("s", "g", .split, depth: 2, shares: [30, 70]),
            row("p1", "s", .tab, depth: 3),
            row("p2", "s", .tab, depth: 3, local: true),
            row("z", "w", .tab),
        ])
    }

    /// Each op as `kind:id` with the fields that place or describe it.
    private func describe(_ ops: [[String: Any]]) -> [String] {
        ops.map { op in
            let keys = ["parent", "newParent", "before", "after", "name", "label", "emoji", "color", "shares", "local"]
            let fields = keys.compactMap { key in op[key].map { "\(key)=\($0)" } }
            return ([op["kind"] as? String ?? "?", op["id"] as? String ?? "?"] + fields).joined(separator: " ")
        }
    }

    func testDeletedWithContentsComesBackWhole() throws {
        let tree = before
        let group = try XCTUnwrap(tree.row("g"))
        let deleted = try XCTUnwrap(AppModel.deletedGroup(group, keepingContents: false, in: tree, wasPrivate: false))
        XCTAssertEqual(deleted.contents.map(\.id), ["t1", "h", "t2", "s", "p1", "p2"], "every row inside, parents first")
        XCTAssertTrue(deleted.undoable)

        let after = OutlineIndex(tree.rows.filter { !["g", "t1", "h", "t2", "s", "p1", "p2"].contains($0.id) })
        let ops = try XCTUnwrap(AppModel.restoreOps(deleted, in: after, shown: nil))
        XCTAssertEqual(describe(ops), [
            "addGroup g parent=w name=Ng",
            "setAppearance g emoji=📁 color=blue",
            "moveNode g newParent=w before=a after=z",
            "addTab t1 parent=g name=Nt1",
            "setLabel t1 label=Mine",
            "addGroup h parent=g name=Nh",
            "addTab t2 parent=h name=Nt2",
            "addSplit s parent=g name=Ns",
            "addTab p1 parent=s name=Np1",
            "addTab p2 parent=s name=Np2 local=true",
            // The widths go once both panes are in.
            "setContent s name=Ns shares=[30.0, 70.0]",
        ])
    }

    func testDeletedKeepingContentsTakesThemBack() throws {
        let tree = before
        let group = try XCTUnwrap(tree.row("g"))
        let deleted = try XCTUnwrap(AppModel.deletedGroup(group, keepingContents: true, in: tree, wasPrivate: false))
        XCTAssertEqual(deleted.contents.map(\.id), ["t1", "h", "s"], "the rows that move up")

        // The contents moved up to the group's place, in their order.
        let after = OutlineIndex([
            row("w", nil, .workspace, depth: 0), row("a", "w", .tab), row("t1", "w", .tab),
            row("h", "w", .group), row("t2", "h", .tab, depth: 2), row("s", "w", .split),
            row("p1", "s", .tab, depth: 2), row("p2", "s", .tab, depth: 2), row("z", "w", .tab),
        ])
        let ops = try XCTUnwrap(AppModel.restoreOps(deleted, in: after, shown: nil))
        XCTAssertEqual(describe(ops), [
            "addGroup g parent=w name=Ng",
            "setAppearance g emoji=📁 color=blue",
            "moveNode g newParent=w before=a after=t1",
            "moveNode t1 newParent=g",
            "moveNode h newParent=g before=t1",
            "moveNode s newParent=g before=h",
        ])
    }

    /// A row another device moved elsewhere since stays there, and a
    /// neighbour that has gone is left out.
    func testKeptContentsMovedElsewhereStayThere() throws {
        let tree = before
        let deleted = try XCTUnwrap(AppModel.deletedGroup(try XCTUnwrap(tree.row("g")), keepingContents: true,
                                                          in: tree, wasPrivate: false))
        let after = OutlineIndex([
            row("w", nil, .workspace, depth: 0), row("h", "w", .group), row("t2", "h", .tab, depth: 2),
            row("t1", "h", .tab, depth: 2), row("z", "w", .tab),
        ])
        let ops = try XCTUnwrap(AppModel.restoreOps(deleted, in: after, shown: nil))
        XCTAssertEqual(describe(ops), [
            "addGroup g parent=w name=Ng",
            "setAppearance g emoji=📁 color=blue",
            "moveNode g newParent=w after=h",
            "moveNode h newParent=g",
        ])
    }

    func testNothingComesBackWhenItsPlaceHasGone() throws {
        let tree = before
        let deleted = try XCTUnwrap(AppModel.deletedGroup(try XCTUnwrap(tree.row("g")), keepingContents: false,
                                                          in: tree, wasPrivate: false))
        XCTAssertNil(AppModel.restoreOps(deleted, in: OutlineIndex([]), shown: nil))
    }

    /// A private tab deleted with its group keeps nothing to undo, as a
    /// private tab's close keeps nothing. Kept contents, or a group holding
    /// no tab, still come back.
    func testAPrivateTabDeletedWithItsGroupHasNoUndo() throws {
        let tree = before
        let group = try XCTUnwrap(tree.row("g"))
        XCTAssertFalse(try XCTUnwrap(AppModel.deletedGroup(group, keepingContents: false, in: tree,
                                                           wasPrivate: true)).undoable)
        XCTAssertTrue(try XCTUnwrap(AppModel.deletedGroup(group, keepingContents: true, in: tree,
                                                          wasPrivate: true)).undoable)
        let empty = OutlineIndex([row("w", nil, .workspace, depth: 0), row("g", "w", .group),
                                  row("e", "g", .group, depth: 2)])
        XCTAssertTrue(try XCTUnwrap(AppModel.deletedGroup(try XCTUnwrap(empty.row("g")), keepingContents: false,
                                                          in: empty, wasPrivate: true)).undoable)
    }
}
