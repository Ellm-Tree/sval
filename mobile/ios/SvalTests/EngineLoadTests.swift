// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import XCTest
@testable import Sval

/// The engine's load: what the app does when it fails.
@MainActor
final class EngineLoadTests: AppModelTestCase {
    /// An engine that did not load loads once what stopped it has passed,
    /// without the app being launched again.
    ///
    /// The phone launches as usual first, so everything a launch starts has
    /// ended, and is then put where a failed load leaves it: no engine, and
    /// the load that failed still to be read.
    func testAnEngineThatDidNotLoadLoadsLater() async throws {
        let model = try await harness.launch()
        harness.keys.refusing = true
        model.syncer = nil
        model.loadingSyncer = Task<Syncer, Error> { throw MemoryKeys.Refused() }

        let failed = await model.loadedSyncer()
        XCTAssertNil(failed, "no engine after the load that failed")
        XCTAssertNotNil(model.message, "and the failure is shown")

        model.message = nil
        let again = await model.loadedSyncer()
        XCTAssertNil(again, "nor while the keys will not read")
        XCTAssertNil(model.message, "and the failure is shown once")

        harness.keys.refusing = false
        let loaded = await model.loadedSyncer()
        XCTAssertNotNil(loaded, "the engine loads once the keys read")
        let made = await model.edit([["kind": "addWorkspace", "name": "Made later", "id": AppHarness.id()]], side: .shared)
        XCTAssertTrue(made, "and an edit is taken")
    }

    /// Restore Sync Data From Before the Update makes a new engine, whose
    /// revisions count afresh, and the tree shows what that engine holds:
    /// a Workspace made after the restore appears. The Workspaces made
    /// before the restore put the old engine's revision past any the new
    /// one starts at.
    ///
    /// The phone's own copy and the folder start as a build from before the
    /// move to Loro left them (`OwnCopyTests`), under one key, so the
    /// phone's passes move both and keep the copies the restore goes back
    /// to.
    func testTheTreeFollowsTheEngineARestoreMakes() async throws {
        for account in ["local-key", "sync-key"] {
            try harness.keys.store(OwnCopyTests.oldKey, account: account)
        }
        try harness.keys.store(OwnCopyTests.oldDevice, account: "device-id")
        let json = try devicePath(key: OwnCopyTests.oldKey, workspace: workspacesDocument,
                                  deviceId: OwnCopyTests.oldDevice)
        let file = harness.ownCopy.appending(path: json)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try OwnCopyTests.oldFile.write(to: file)
        try harness.folder.write(json, OwnCopyTests.oldFile)
        let model = try await harness.launch()
        var passes = 0
        while !(await model.hasDataFromBeforeUpdate()), passes < 4 {
            await harness.pass()
            passes += 1
        }
        let offered = await model.hasDataFromBeforeUpdate()
        XCTAssertTrue(offered, "the phone moved, and the restore is offered")
        XCTAssertNotNil(model.row(OwnCopyTests.oldKept), "the Workspace from before the update is shown")
        for index in 0..<20 {
            let made = await model.edit([["kind": "addWorkspace", "name": "Since \(index)", "id": AppHarness.id()]], side: .shared)
            XCTAssertTrue(made)
        }
        let old = try XCTUnwrap(model.syncer)

        let restored = await model.restoreFromBeforeUpdate()
        XCTAssertTrue(restored)
        XCTAssertFalse(model.syncer === old, "a new engine stands in")
        XCTAssertNotNil(model.row(OwnCopyTests.oldKept), "the Workspace from before the update stays")

        let late = AppHarness.id()
        let made = await model.edit([["kind": "addWorkspace", "name": "After", "id": late]], side: .shared)
        XCTAssertTrue(made)
        XCTAssertNotNil(model.row(late), "the tree shows the new engine's Workspace")
    }
}
