// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import XCTest
@testable import Sval

/// When the model starts a pass nobody waits for (`AppModel.passSoon`):
/// at once after an edit, and once the folder has settled after another
/// device's change to it.
@MainActor
final class PassSoonTests: AppModelTestCase {
    private let tab = AppHarness.id()
    /// A file of another device's in the folder, as a watcher names it.
    private let theirs = "sval/ws/abc/0123456789abcdef0123456789abcdef.loro"

    /// The phone, launched on a folder that holds another device's
    /// Workspace and its tab.
    private func launched() async throws -> AppModel {
        let workspace = AppHarness.id()
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": "Tab", "url": "about:blank", "id": tab],
        ])
        return try await harness.launch()
    }

    /// How many passes the model has begun, once none runs and none is
    /// about to. A pass asked for with no delay is a task already waiting
    /// for the main actor, so it has begun by the end of the sleep.
    private func passes(_ model: AppModel) async throws -> Int {
        var seen: Int
        repeat {
            seen = harness.folder.taken
            try await harness.until("the passes end") { !model.syncing && !model.syncAgain }
            try await Task.sleep(for: .milliseconds(50))
        } while seen != harness.folder.taken || model.syncing || model.syncAgain
        return seen
    }

    func testAnEditStartsOnePass() async throws {
        let model = try await launched()
        let before = try await passes(model)
        await model.rename(try XCTUnwrap(model.row(tab)), to: "Renamed here")
        let after = try await passes(model)
        XCTAssertEqual(after, before + 1)
        XCTAssertNil(model.firstChange, "an edit's pass waits for nothing")
    }

    /// The pass under way and one more carry every request made meanwhile.
    func testRequestsDuringAPassRunOneMore() async throws {
        let model = try await launched()
        let before = try await passes(model)
        for _ in 0..<3 { model.passSoon() }
        let after = try await passes(model)
        XCTAssertEqual(after, before + 2)
    }

    func testAFolderChangeOfOwnWritesStartsNoPass() async throws {
        let model = try await launched()
        let before = try await passes(model)
        let device = try XCTUnwrap(model.syncer?.deviceHex)
        model.folderChanged(["sval/ws/abc/\(device).loro", "sval/ws/abc/.\(device).loro.writing"])
        XCTAssertNil(model.firstChange, "no pass waits for the folder to settle")
        let after = try await passes(model)
        XCTAssertEqual(after, before)
    }

    /// A save is several changes close together, and one pass reads them
    /// all once the folder has been quiet for `settle`.
    func testFolderChangesCloseTogetherStartOnePassOnceSettled() async throws {
        let model = try await launched()
        let before = try await passes(model)
        let began = ContinuousClock.now
        for _ in 0..<3 { model.folderChanged([theirs]) }
        XCTAssertNotNil(model.firstChange)
        XCTAssertEqual(harness.folder.taken, before, "the pass waits for the folder to settle")
        await model.settling?.value
        XCTAssertGreaterThanOrEqual(ContinuousClock.now - began, AppModel.settle)
        XCTAssertNil(model.firstChange)
        let after = try await passes(model)
        XCTAssertEqual(after, before + 1)
    }

    /// An edit's pass starts at once and leaves the pass the folder's
    /// change asked for to its own deadline.
    func testAnEditLeavesTheFoldersPassWaiting() async throws {
        let model = try await launched()
        let before = try await passes(model)
        model.folderChanged([theirs])
        await model.rename(try XCTUnwrap(model.row(tab)), to: "Renamed here")
        await model.settling?.value
        let after = try await passes(model)
        XCTAssertEqual(after, before + 2)
    }
}
