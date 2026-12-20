// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import XCTest
@testable import Sval

/// A phone whose own copy starts over keeps its device id, and the folder
/// may hold what it made before in a file it has not read yet. Until it has
/// read the folder whole it writes nothing there over a file it could not
/// read, so no other device takes its tabs for deleted. Each test runs the
/// app's own syncers over a folder in memory.
final class FreshCopyTests: XCTestCase {
    private let syncKey = Data((0..<32).map { _ in UInt8.random(in: 0...255) })
    private let folder = MemoryFolder()
    private let phoneKeys = MemoryKeys()

    private func phone() throws -> Syncer {
        try Syncer.make(ownCopy: try temporaryDirectory(self), secrets: Secrets(store: phoneKeys))
    }

    private func edit(_ syncer: Syncer, _ ops: [[String: Any]]) async throws {
        let json = try JSONSerialization.data(withJSONObject: ops)
        try await syncer.edit(workspacesDocument, opsJson: String(decoding: json, as: UTF8.self))
    }

    /// Makes a Workspace with one tab in it, and returns the tab's id.
    private func workspace(_ syncer: Syncer, tab url: String) async throws -> String {
        let workspace = UUID().uuidString.lowercased()
        let tab = UUID().uuidString.lowercased()
        try await edit(syncer, [
            ["kind": "addDeviceWorkspace", "name": "iPhone", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": url, "url": url, "id": tab],
        ])
        return tab
    }

    private func holds(_ syncer: Syncer, _ tab: String) async -> Bool {
        await syncer.outline().contains { $0.id == tab }
    }

    private func files(of syncer: Syncer) -> [String] {
        folder.data.keys.filter { $0.contains(syncer.deviceHex) }
    }

    /// What the folder holds as `syncer`'s file of the Workspaces document:
    /// its `.loro` file, since the phone holds no data in the old format.
    private func workspacesFile(of syncer: Syncer) throws -> Data? {
        folder.data[try loroPath(key: syncKey, workspace: workspacesDocument, deviceId: syncer.device)]
    }

    /// The phone with a tab of its own, and a computer that has synced it.
    private func phoneAndComputer() async throws -> (tab: String, computer: Syncer) {
        let before = try phone()
        let tab = try await workspace(before, tab: "https://example.com/before")
        _ = try await before.sync(shared: folder, syncKey: syncKey, starting: true)
        let computer = try Syncer.make(ownCopy: try temporaryDirectory(self), secrets: Secrets(store: MemoryKeys()))
        _ = try await computer.sync(shared: folder, syncKey: syncKey)
        let synced = await holds(computer, tab)
        XCTAssertTrue(synced, "the computer holds the phone's tab")
        return (tab, computer)
    }

    func testAFreshCopyWritesNothingOverAFolderItCouldNotRead() async throws {
        let (tab, computer) = try await phoneAndComputer()

        // The phone starts over. Its own file has yet to reach the folder
        // it sees, and the computer's files are listed and do not read.
        let after = try phone()
        for path in files(of: after) { folder.data[path] = nil }
        folder.unreadable = Set(files(of: computer))
        _ = try await after.sync(shared: folder, syncKey: syncKey)
        XCTAssertNil(try workspacesFile(of: after), "the phone wrote no Workspaces file to the folder")

        folder.unreadable = []
        _ = try await computer.sync(shared: folder, syncKey: syncKey)
        let kept = await holds(computer, tab)
        XCTAssertTrue(kept, "the computer keeps the phone's tab")

        _ = try await after.sync(shared: folder, syncKey: syncKey)
        let back = await holds(after, tab)
        XCTAssertTrue(back, "the phone gets its tab back from the computer's file")
        XCTAssertNotNil(try workspacesFile(of: after), "and writes to the folder again")
    }

    /// The hold ends with the first pass that reads every file: a file
    /// that stops reading later holds nothing back.
    func testACopyThatHasReadTheFolderWholeWritesAsAnyOther() async throws {
        let (_, computer) = try await phoneAndComputer()
        let after = try phone()
        let fresh = await after.awaitsFolder
        XCTAssertTrue(fresh, "the copy that began empty has yet to read the folder")
        _ = try await after.sync(shared: folder, syncKey: syncKey)
        let filling = await after.awaitsFolder
        XCTAssertFalse(filling, "the copy has read the folder whole")

        folder.unreadable = Set(files(of: computer))
        let before = try workspacesFile(of: after)
        XCTAssertNotNil(before, "the phone wrote to the folder it read whole")
        _ = try await workspace(after, tab: "https://example.com/after")
        _ = try await after.sync(shared: folder, syncKey: syncKey)
        XCTAssertNotEqual(try workspacesFile(of: after), before, "the phone's change reached the folder")
    }
}
