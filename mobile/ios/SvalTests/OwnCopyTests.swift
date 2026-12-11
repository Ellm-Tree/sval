// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import XCTest
@testable import Sval

/// The phone's own copy is what it works from, and with no shared folder
/// the only one. A pass keeps a second copy of each own file, and a launch
/// that finds a file damaged reads that copy (local-copy spec §4.7). Each
/// test damages the real files under the app's own syncer, in a directory
/// of its own.
final class OwnCopyTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appending(path: "own-copy-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: root)
    }

    /// What a damaged file holds, from the file as it was saved. A write
    /// is a temporary file and a rename, and a power cut can keep the
    /// rename while losing some or all of the bytes behind it.
    private static let damage: [(what: String, bytes: (Data) -> Data)] = [
        ("zeros at its full length", { Data(count: $0.count) }),
        ("nothing at all", { _ in Data() }),
        ("its first half", { $0.prefix($0.count / 2) }),
        ("its first half and then zeros", { $0.prefix($0.count / 2) + Data(count: $0.count - $0.count / 2) }),
        ("one bit turned over", { healthy in
            var flipped = healthy
            flipped[flipped.count / 2] ^= 1
            return flipped
        }),
        ("other bytes", { Data($0.map { _ in UInt8.random(in: 0...255) }) }),
    ]

    /// A copy of its own for one case of a test.
    private func copy(_ name: String) throws -> URL {
        let url = root.appending(path: name, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// The files of the own copy in `copy` whose names end in `suffix`:
    /// `.json` for each document's own file, `.bak` for its second copy.
    private func files(in copy: URL, endingIn suffix: String) -> [URL] {
        let all = FileManager.default.enumerator(
            at: copy.appending(path: topDir, directoryHint: .isDirectory),
            includingPropertiesForKeys: nil)?.allObjects as? [URL] ?? []
        return all.filter { $0.lastPathComponent.hasSuffix(suffix) }
    }

    private func damage(_ files: [URL], _ bytes: (Data) -> Data) throws {
        XCTAssertFalse(files.isEmpty, "there are files to damage")
        for file in files {
            try bytes(Data(contentsOf: file)).write(to: file)
        }
    }

    /// Whether the whole copy in `copy` was set aside for a fresh one.
    private func wasSetAside(_ copy: URL) throws -> Bool {
        try FileManager.default.contentsOfDirectory(atPath: copy.path(percentEncoded: false))
            .contains { $0.hasPrefix("\(topDir).damaged-") }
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

    private func ids(_ syncer: Syncer) async -> Set<String> {
        Set(await syncer.outline().map(\.id))
    }

    func testADamagedOwnFileOpensFromItsSecondCopy() async throws {
        for (index, damage) in Self.damage.enumerated() {
            let copy = try copy("damaged-\(index)")
            let kept = try await workspace(try Syncer.make(ownCopy: copy), tab: "https://example.com/kept")
            try self.damage(files(in: copy, endingIn: ".json"), damage.bytes)

            let restarted = try Syncer.make(ownCopy: copy)
            let held = await ids(restarted)
            XCTAssertTrue(held.contains(kept), "\(damage.what): the tab is there after a restart")
            XCTAssertFalse(try wasSetAside(copy), "\(damage.what): the copy is the one the phone had")
            let later = try await workspace(restarted, tab: "https://example.com/later")

            let again = await ids(try Syncer.make(ownCopy: copy))
            XCTAssertTrue(again.isSuperset(of: [kept, later]), "\(damage.what): the phone saves again")
        }
    }

    /// A crash between a pass's two writes leaves the second copy and no
    /// own file. Read as a first run, the phone would begin with nothing.
    func testAMissingOwnFileOpensFromItsSecondCopy() async throws {
        let copy = try copy("missing")
        let kept = try await workspace(try Syncer.make(ownCopy: copy), tab: "https://example.com/kept")
        for file in files(in: copy, endingIn: ".json") {
            try FileManager.default.removeItem(at: file)
        }

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(held.contains(kept))
    }

    /// The second copy holds what the own file holds and nothing older.
    func testTheSecondCopyHoldsNothingTheUserDeleted() async throws {
        let copy = try copy("deleted")
        let syncer = try Syncer.make(ownCopy: copy)
        let kept = try await workspace(syncer, tab: "https://example.com/kept")
        let deleted = try await workspace(syncer, tab: "https://example.com/deleted")
        try await edit(syncer, [["kind": "remove", "id": deleted]])
        try damage(files(in: copy, endingIn: ".json"), Self.damage[0].bytes)

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(held.contains(kept))
        XCTAssertFalse(held.contains(deleted))
    }

    /// A damaged second copy beside an own file that is whole is written
    /// again at launch, so it is there when the own file is damaged later.
    func testADamagedSecondCopyIsWrittenAgainAtLaunch() async throws {
        let copy = try copy("copy")
        let kept = try await workspace(try Syncer.make(ownCopy: copy), tab: "https://example.com/kept")
        try damage(files(in: copy, endingIn: ".bak"), Self.damage[0].bytes)

        let restarted = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(restarted.contains(kept))
        try damage(files(in: copy, endingIn: ".json"), Self.damage[0].bytes)

        let again = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(again.contains(kept), "the copy was whole when the own file was damaged in its turn")
        XCTAssertFalse(try wasSetAside(copy))
    }

    /// A running phone holds the document, so it writes its file again.
    func testAnOwnFileDamagedWhileRunningIsWrittenAgain() async throws {
        let copy = try copy("running")
        let syncer = try Syncer.make(ownCopy: copy)
        let kept = try await workspace(syncer, tab: "https://example.com/kept")
        try damage(files(in: copy, endingIn: ".json"), Self.damage[0].bytes)
        let later = try await workspace(syncer, tab: "https://example.com/later")

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(held.isSuperset(of: [kept, later]))
        XCTAssertFalse(try wasSetAside(copy))
    }

    /// With no copy that opens, the whole own copy is set aside and the
    /// phone starts a fresh one, which the shared folder fills.
    func testWithNoCopyThatOpensTheOwnCopyIsSetAside() async throws {
        let copy = try copy("none")
        let kept = try await workspace(try Syncer.make(ownCopy: copy), tab: "https://example.com/kept")
        try damage(files(in: copy, endingIn: ".json") + files(in: copy, endingIn: ".bak"), Self.damage[0].bytes)

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertFalse(held.contains(kept))
        XCTAssertTrue(try wasSetAside(copy))
    }
}
