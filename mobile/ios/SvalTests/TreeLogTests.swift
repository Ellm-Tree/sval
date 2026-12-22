// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// What `Diagnostics.tree` keeps of a change: node ids, device ids and
/// operations, never a name or an address.
final class TreeLogTests: XCTestCase {
    private let workspace = "00000000-0000-4000-8000-000000000001"
    private let tab = "00000000-0000-4000-8000-000000000002"

    func testAWriteKeepsItsKindAndIdsAlone() {
        let line = Diagnostics.opsForLog([
            ["kind": "addTab", "id": tab, "parent": workspace, "name": "Secret Title",
             "url": "https://secret.example.com/", "after": NSNull()],
            ["kind": "setLabel", "id": tab, "label": "Secret Label"],
        ])
        XCTAssertEqual(line, "addTab id=\(tab) parent=\(workspace); setLabel id=\(tab)")
    }

    func testAMergeNamesWhoWroteEachGroup() throws {
        let json = """
            {"merged": 2, "errors": [], "schemaTooNew": [], "staleBackups": [], "ownWatermark": 0, "refusedWrite": false,
             "changedIds": ["\(tab)"],
             "written": [[{"group": "placement", "by": "\(String(repeating: "ab", count: 16))", "at": 5}]],
             "removedIds": ["\(workspace)"], "repairedIds": []}
            """
        let report = try JSONDecoder().decode(SyncReport.self, from: Data(json.utf8))
        XCTAssertEqual(
            report.treeLine("workspaces", from: "folder"),
            "merge workspaces folder: changed 1 \(tab)[placement=abababab@5] removed 1 \(workspace)")
    }

    func testAMergeThatChangedNothingKeepsNoLine() throws {
        let json = """
            {"merged": 2, "errors": [], "schemaTooNew": [], "staleBackups": [], "ownWatermark": 0, "refusedWrite": false,
             "changedIds": [], "written": [], "removedIds": [], "repairedIds": []}
            """
        let report = try JSONDecoder().decode(SyncReport.self, from: Data(json.utf8))
        XCTAssertNil(report.treeLine("workspaces", from: "folder"))
    }
}
