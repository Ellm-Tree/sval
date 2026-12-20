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
    /// `.loro` for each document's own file, since the phone holds no data
    /// in the old format, `.bak` for its second copy.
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
            try self.damage(files(in: copy, endingIn: ".loro"), damage.bytes)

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
        for file in files(in: copy, endingIn: ".loro") {
            try FileManager.default.removeItem(at: file)
        }

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(held.contains(kept))
    }

    /// The keys, device and own `.json` file of the Workspaces a build from
    /// before the move to Loro wrote, holding one workspace, `oldKept`. No
    /// build of this engine writes one, so the bytes are kept here.
    private static let oldKey = Data(repeating: 0x4b, count: 32)
    private static let oldDevice = Data(repeating: 0x5a, count: 16)
    private static let oldKept = "5eed0000-0000-4000-8000-000000000001"
    private static let oldFile = Data(base64Encoded:
        "c3ZsAYt1ntX8kyWZfz5HW+GBnnpx0zkPYyY0mz9xSFuzH3yTxYd/VFPRjWcEuV5Pll6MRTgQfhZwzX5m" +
        "WSBNGXaD+hK3vt8IMuNyOJxqz0CfpiFlIomolF7RkN57NkkMP1ZJa2T8Ys20bz2DwmmgJUAwFxns2m6U" +
        "aieC4bfB74IF10PpWyQrRYzW7Aj5ajqBlhYq8y0srHkCVQwMyov31UX9Z7ela+0EUzoG63IUhGndw7E9" +
        "V/8xE9E8LBGYnymfEAaxLB5Qq8XZql+z0L26o60BJPO4rmVGIx/79baPqW0bnQ1AOfXg0OSsKArru/MD" +
        "JRtzSFKQBtw+3Zt4P2UlcBubsEP5YkHKnzhDuf1H2C659DChhNJ7KEzhrRlpRjQp2rqX1Qh1YSHNfr6U" +
        "OO0bfzWEhC5Jr70pD71bezAe+jP7mla07oeqPeuoIXPBL5C5FGpUANdVqmYMZ7atpQgGuLWg4JYsxF1Z" +
        "vQF5xb1hpZ07psie2Wv6D2o04iCXUbjb3KT4pegBJHq1c3CmWe7vPu0h9WcgNKoyJfMdbPSvoRfoARGQ" +
        "tyeQVdVl8pdapbj6x0uAO7jpuMD7GZ/G9uYYbB33d8ArvSkdPb18rdjF0s8F+Wig3ZAb5Z1+IZN3UhIc" +
        "IEkbXeEByzh/UR7BeVMqzbNtOxcgJ036BuxYO2KbH3sq1QzVAttkp/fp0uGZKq0hJueWCqjSOGqEXSTn" +
        "REfwvjkkEBsOmxtO0wZX1qjzzclk+noZqHCFCM9Hxijd2CY7U1i5pTI45yw9x05XYi5VrSSmxb6UOltQ" +
        "erQ6QITQ1lsbNa14xzJUD12BUWkQae7Ge3es")!

    /// A phone whose Workspaces moved to Loro from an old-format file, which
    /// the copy keeps beside the `.loro` file, and that has made a tab since.
    /// Writes the second copy of the own copy's `.json` file at `json`, as
    /// a save of the build before the update left it, and returns the file
    /// and its copy.
    private static func secondCopyOfJson(in copy: URL, _ json: String) throws -> [URL] {
        let file = copy.appending(path: json)
        let second = copy.appending(path: json + ".bak")
        try Data(contentsOf: file).write(to: second)
        return [file, second]
    }

    private func movedPhone(_ name: String) async throws -> (copy: URL, secrets: Secrets, since: String) {
        let copy = try copy(name)
        let keys = MemoryKeys()
        try keys.store(Self.oldKey, account: "local-key")
        try keys.store(Self.oldDevice, account: "device-id")
        let secrets = Secrets(store: keys)
        let json = try devicePath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let file = copy.appending(path: json)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Self.oldFile.write(to: file)
        let syncer = try Syncer.make(ownCopy: copy, secrets: secrets)
        let loro = copy.appending(
            path: try loroPath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice))
        // Each pass is one write: the backup, then the move.
        for _ in 0..<3 where !FileManager.default.fileExists(atPath: loro.path(percentEncoded: false)) {
            _ = try await workspace(syncer, tab: "https://example.com/moving")
        }
        XCTAssertTrue(FileManager.default.fileExists(atPath: loro.path(percentEncoded: false)), "the Workspaces moved")
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path(percentEncoded: false)), "beside their `.json` file")
        let since = try await workspace(syncer, tab: "https://example.com/since")
        return (copy, secrets, since)
    }

    /// A phone whose Workspaces moved keeps the `.json` file they moved
    /// from. With the `.loro` file missing, it opens the second copy, never
    /// the `.json` file, which would lose everything since the move.
    func testAMovedPhonesMissingOwnFileOpensFromItsSecondCopy() async throws {
        let (copy, secrets, since) = try await movedPhone("moved-missing")
        for file in files(in: copy, endingIn: ".loro") {
            try FileManager.default.removeItem(at: file)
        }
        let held = await ids(try Syncer.make(ownCopy: copy, secrets: secrets))
        XCTAssertTrue(held.isSuperset(of: [Self.oldKept, since]))
    }

    func testAMovedPhonesDamagedOwnFileOpensFromItsSecondCopy() async throws {
        for (index, damage) in Self.damage.enumerated() {
            let (copy, secrets, since) = try await movedPhone("moved-damaged-\(index)")
            try self.damage(files(in: copy, endingIn: ".loro"), damage.bytes)
            let held = await ids(try Syncer.make(ownCopy: copy, secrets: secrets))
            XCTAssertTrue(held.isSuperset(of: [Self.oldKept, since]), "\(damage.what)")
            XCTAssertFalse(try wasSetAside(copy), "\(damage.what): the copy is the one the phone had")
        }
    }

    /// The names in `dir` of this device's Loro files of the Workspaces:
    /// the `.loro` file and every file named after it.
    private func loroFiles(in dir: URL) throws -> [String] {
        let loro = try loroPath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let name = URL(filePath: loro).lastPathComponent
        let all = (try? FileManager.default.contentsOfDirectory(atPath: dir.path(percentEncoded: false))) ?? []
        return all.filter { $0 == name || $0.hasPrefix("\(name).") }
    }

    /// Restore Sync Data From Before the Update puts the own copy and the
    /// folder back as the update found them, and the next syncer moves the
    /// Workspaces to Loro again. A tab made since the move that reached no
    /// other device goes with the restore.
    func testARestoreFromBeforeTheUpdatePutsBothCopiesBackAndMovesAgain() async throws {
        let (copy, secrets, since) = try await movedPhone("restore")
        let json = try devicePath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let folderRoot = try self.copy("restore-folder")
        let folder = Folder(root: folderRoot)
        try FileManager.default.createDirectory(
            at: folderRoot.appending(path: json).deletingLastPathComponent(), withIntermediateDirectories: true)
        try Self.oldFile.write(to: folderRoot.appending(path: json))
        let syncer = try Syncer.make(ownCopy: copy, secrets: secrets)
        // A backup, the move and the stub in the folder.
        for _ in 0..<4 {
            _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey, starting: true)
        }
        let dir = { (root: URL) in root.appending(path: json).deletingLastPathComponent() }
        XCTAssertFalse(try loroFiles(in: dir(folderRoot)).isEmpty, "the folder's copy moved")
        XCTAssertNotEqual(try Data(contentsOf: folderRoot.appending(path: json)), Self.oldFile, "the stub is there")
        let offered = await syncer.hasDataFromBeforeUpdate()
        XCTAssertTrue(offered, "the restore is offered")
        // A document no pass has loaded, beside the Workspaces' directory.
        let stem = URL(filePath: json).deletingPathExtension().lastPathComponent
        let week = dir(copy).deletingLastPathComponent().appending(path: "week", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: week, withIntermediateDirectories: true)
        try Data([1, 2, 3]).write(to: week.appending(path: "\(stem).premigration"))
        for (suffix, byte) in [(".loro", 4), (".loro.bak", 5), (".loro.damaged-5", 6)] as [(String, UInt8)] {
            try Data([byte]).write(to: week.appending(path: "\(stem)\(suffix)"))
        }

        try await syncer.restoreFromBeforeUpdate(shared: folder)

        XCTAssertEqual(try Data(contentsOf: week.appending(path: "\(stem).json")), Data([1, 2, 3]),
                       "a document no pass loaded goes back too")
        XCTAssertEqual(try loroFiles(in: week), ["\(stem).loro.damaged-5"], "keeping only the file set aside")
        try FileManager.default.removeItem(at: week)

        for root in [copy, folderRoot] {
            XCTAssertEqual(try Data(contentsOf: root.appending(path: json)), Self.oldFile, "\(root): the old file")
            XCTAssertEqual(try loroFiles(in: dir(root)), [], "\(root): no Loro file is left")
        }
        do {
            try await edit(syncer, [["kind": "addDeviceWorkspace", "name": "Late", "id": UUID().uuidString.lowercased()]])
            XCTFail("the old syncer takes no change it could not save")
        } catch SyncError.restoring {}
        XCTAssertEqual(try loroFiles(in: dir(copy)), [], "the old syncer writes nothing")
        do {
            _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey)
            XCTFail("the old syncer passes no more")
        } catch SyncError.restoring {}

        let again = try Syncer.make(ownCopy: copy, secrets: secrets)
        XCTAssertFalse(try loroFiles(in: dir(copy)).isEmpty, "the Workspaces moved again")
        let held = await ids(again)
        XCTAssertTrue(held.contains(Self.oldKept))
        XCTAssertFalse(held.contains(since))
        let still = await again.hasDataFromBeforeUpdate()
        XCTAssertTrue(still, "the copy from before the update is kept")
    }

    /// The own copy deletes its copy from before the update once 30 days
    /// have passed since it wrote the copy. Restore Sync Data From Before
    /// the Update is offered no more.
    func testACopyFromBeforeTheUpdateGoesThirtyDaysAfterItWasWritten() async throws {
        let (copy, secrets, _) = try await movedPhone("aging")
        let json = try devicePath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let backup = copy.appending(path: String(json.dropLast(".json".count)) + ".premigration")
        let kept = { FileManager.default.fileExists(atPath: backup.path(percentEncoded: false)) }
        let fromBefore = try Self.secondCopyOfJson(in: copy, json)
        let moveBeganFrom = {
            fromBefore.contains { FileManager.default.fileExists(atPath: $0.path(percentEncoded: false)) }
        }
        let written = try XCTUnwrap(
            backup.resourceValues(forKeys: [.creationDateKey]).creationDate).timeIntervalSince1970 * 1000
        final class Clock: @unchecked Sendable { var at: Double = 0 }
        let clock = Clock()
        clock.at = written + Syncer.beforeUpdateKept
        let syncer = try Syncer.make(ownCopy: copy, secrets: secrets, timerNow: { clock.at })
        await syncer.ageCopiesFromBeforeUpdate()
        XCTAssertTrue(kept(), "kept for the whole 30 days")
        XCTAssertTrue(moveBeganFrom(), "with the file the move began from")
        let offered = await syncer.hasDataFromBeforeUpdate()
        XCTAssertTrue(offered)

        clock.at += 1
        await syncer.ageCopiesFromBeforeUpdate()
        XCTAssertFalse(kept(), "and deleted after them")
        XCTAssertFalse(moveBeganFrom(), "with the file the move began from and its second copy")
        let still = await syncer.hasDataFromBeforeUpdate()
        XCTAssertFalse(still, "so no restore is offered")
    }

    /// A Delete Page deletes both copies from before the update, the own
    /// copy's at once and the folder's at the next pass: each holds every
    /// tab open at the update, and no copy is opened to tell which pages.
    func testADeletedPageTakesBothCopiesFromBeforeTheUpdate() async throws {
        let (copy, secrets, _) = try await movedPhone("delete-page")
        let json = try devicePath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let folderRoot = try self.copy("delete-page-folder")
        let folder = Folder(root: folderRoot)
        try FileManager.default.createDirectory(
            at: folderRoot.appending(path: json).deletingLastPathComponent(), withIntermediateDirectories: true)
        try Self.oldFile.write(to: folderRoot.appending(path: json))
        let syncer = try Syncer.make(ownCopy: copy, secrets: secrets)
        // A backup, the move and the stub in the folder.
        for _ in 0..<4 {
            _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey, starting: true)
        }
        let backup = { (root: URL) in
            root.appending(path: String(json.dropLast(".json".count)) + ".premigration")
        }
        let kept = { (root: URL) in FileManager.default.fileExists(atPath: backup(root).path(percentEncoded: false)) }
        XCTAssertTrue(kept(copy) && kept(folderRoot), "both stores keep a copy")
        let fromBefore = try Self.secondCopyOfJson(in: copy, json)

        let url = "https://example.com/deleted"
        _ = try await syncer.addVisit(url: url, title: "Deleted", transition: 0, at: .now, workspace: nil)
        _ = try await syncer.deleteVisits(to: url)
        XCTAssertFalse(kept(copy), "the own copy's goes at once")
        XCTAssertFalse(
            fromBefore.contains { FileManager.default.fileExists(atPath: $0.path(percentEncoded: false)) },
            "with the file the move began from and its second copy")
        let offered = await syncer.hasDataFromBeforeUpdate()
        XCTAssertFalse(offered, "so no restore is offered")

        _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey)
        XCTAssertFalse(kept(folderRoot), "the folder's goes with the next pass")
        let held = await ids(try Syncer.make(ownCopy: copy, secrets: secrets))
        XCTAssertTrue(held.contains(Self.oldKept), "a new start opens the Workspaces as they were")
    }

    /// A phone that owes the folder's copy from before the update, after a
    /// page was deleted, and a way to tell whether the copy is still there.
    private func folderCopyOwed(_ name: String) async throws -> (Syncer, Folder, () -> Bool) {
        let (copy, secrets, _) = try await movedPhone(name)
        let json = try devicePath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let folderRoot = try self.copy("\(name)-folder")
        let folder = Folder(root: folderRoot)
        try FileManager.default.createDirectory(
            at: folderRoot.appending(path: json).deletingLastPathComponent(), withIntermediateDirectories: true)
        try Self.oldFile.write(to: folderRoot.appending(path: json))
        let syncer = try Syncer.make(ownCopy: copy, secrets: secrets)
        for _ in 0..<4 {
            _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey, starting: true)
        }
        // A device still on the old format, so the folder's copy stays
        // while it is there, and only the debt deletes it.
        let old = try devicePath(key: Self.oldKey, workspace: workspacesDocument,
                                 deviceId: Data(repeating: 0x33, count: 16))
        try Self.oldFile.write(to: folderRoot.appending(path: old))
        let backup = folderRoot.appending(path: String(json.dropLast(".json".count)) + ".premigration")
        let kept = { FileManager.default.fileExists(atPath: backup.path(percentEncoded: false)) }
        XCTAssertTrue(kept(), "the folder keeps a copy")
        let url = "https://example.com/deleted"
        _ = try await syncer.addVisit(url: url, title: "Deleted", transition: 0, at: .now, workspace: nil)
        _ = try await syncer.deleteVisits(to: url)
        return (syncer, folder, kept)
    }

    /// A look at a copy that fails says nothing about whether it is there,
    /// so the copy stays owed.
    func testAFolderCopyALookFailedAtStaysOwed() async throws {
        let (syncer, folder, kept) = try await folderCopyOwed("look-failed")
        let flaky = FlakyFolder(folder)
        flaky.failsLooks = true
        _ = try? await syncer.sync(shared: flaky, syncKey: Self.oldKey)
        XCTAssertTrue(kept(), "the copy the look failed at stays")
        _ = try? await syncer.sync(shared: folder, syncKey: Self.oldKey)
        XCTAssertFalse(kept(), "and goes with the next pass")
    }

    /// A pass in a folder this phone starts syncing in has not seen the
    /// folder in view, so it leaves the copies owed.
    func testAStartingPassLeavesTheFolderCopiesOwed() async throws {
        let (syncer, folder, kept) = try await folderCopyOwed("starting")
        let flaky = FlakyFolder(folder)
        flaky.gone = true
        _ = try? await syncer.sync(shared: flaky, syncKey: Self.oldKey, starting: true)
        _ = try? await syncer.sync(shared: folder, syncKey: Self.oldKey)
        XCTAssertFalse(kept(), "the next pass deletes the copy")
    }

    /// The folder's copy from before the update stays while the own copy
    /// keeps one a restore would put back beside it, though no device in
    /// the folder is still in the old format, and goes once the own copy
    /// has none.
    func testTheFolderCopyFromBeforeStaysWhileARestoreCanUseIt() async throws {
        let (copy, secrets, _) = try await movedPhone("stale")
        let json = try devicePath(key: Self.oldKey, workspace: workspacesDocument, deviceId: Self.oldDevice)
        let folderRoot = try self.copy("stale-folder")
        let folder = Folder(root: folderRoot)
        try FileManager.default.createDirectory(
            at: folderRoot.appending(path: json).deletingLastPathComponent(), withIntermediateDirectories: true)
        try Self.oldFile.write(to: folderRoot.appending(path: json))
        let syncer = try Syncer.make(ownCopy: copy, secrets: secrets)
        let backup = { (root: URL) in
            root.appending(path: String(json.dropLast(".json".count)) + ".premigration")
        }
        // A backup, the move and the stub in the folder, then a pass that
        // finds no other device in the old format.
        for _ in 0..<5 {
            _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey, starting: true)
        }
        XCTAssertTrue(FileManager.default.fileExists(atPath: backup(folderRoot).path(percentEncoded: false)),
                      "the folder keeps its copy while the own copy can restore")

        try FileManager.default.removeItem(at: backup(copy))
        _ = try await syncer.sync(shared: folder, syncKey: Self.oldKey)
        XCTAssertFalse(FileManager.default.fileExists(atPath: backup(folderRoot).path(percentEncoded: false)),
                       "the folder's copy is deleted")
    }

    /// A phone whose Workspaces began in Loro has nothing to go back to.
    func testAPhoneBornInLoroOffersNoRestore() async throws {
        let syncer = try Syncer.make(ownCopy: try copy("born"))
        _ = try await workspace(syncer, tab: "https://example.com/born")
        let offered = await syncer.hasDataFromBeforeUpdate()
        XCTAssertFalse(offered)
    }

    /// The second copy holds what the own file holds and nothing older.
    func testTheSecondCopyHoldsNothingTheUserDeleted() async throws {
        let copy = try copy("deleted")
        let syncer = try Syncer.make(ownCopy: copy)
        let kept = try await workspace(syncer, tab: "https://example.com/kept")
        let deleted = try await workspace(syncer, tab: "https://example.com/deleted")
        try await edit(syncer, [["kind": "remove", "id": deleted]])
        try damage(files(in: copy, endingIn: ".loro"), Self.damage[0].bytes)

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
        try damage(files(in: copy, endingIn: ".loro"), Self.damage[0].bytes)

        let again = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(again.contains(kept), "the copy was whole when the own file was damaged in its turn")
        XCTAssertFalse(try wasSetAside(copy))
    }

    /// A running phone holds the document, so it writes its file again.
    func testAnOwnFileDamagedWhileRunningIsWrittenAgain() async throws {
        let copy = try copy("running")
        let syncer = try Syncer.make(ownCopy: copy)
        let kept = try await workspace(syncer, tab: "https://example.com/kept")
        try damage(files(in: copy, endingIn: ".loro"), Self.damage[0].bytes)
        let later = try await workspace(syncer, tab: "https://example.com/later")

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertTrue(held.isSuperset(of: [kept, later]))
        XCTAssertFalse(try wasSetAside(copy))
    }

    /// A week the phone has not written to a shared folder is in no index,
    /// and with no folder, or one out of reach, none ever is.
    func testAnEarlierWeeksVisitsAreThereAfterARestart() async throws {
        let copy = try copy("weeks")
        let earlier = Date.now.addingTimeInterval(-7 * 86400)
        let visit = try await Syncer.make(ownCopy: copy)
            .addVisit(url: "https://example.com/earlier", title: "Earlier", transition: 0, at: earlier, workspace: nil)

        let weeks = try await Syncer.make(ownCopy: copy).weeks()
        XCTAssertEqual(weeks[HistoryWeeks.name(for: earlier)]?.visits.map(\.id), [visit])
    }

    /// What the ledger file of `copy` holds, opened under `keys`' local
    /// key.
    private func ledger(in copy: URL, _ keys: MemoryKeys) throws -> HistoryLedger.Kept {
        let key = try XCTUnwrap(try keys.find(account: "local-key"))
        return try HistoryLedger.open(try ledgerBytes(in: copy), under: key)
    }

    private func ledgerBytes(in copy: URL) throws -> Data {
        try Data(contentsOf: copy.appending(path: "\(topDir)/history-ledger"))
    }

    private static let defaultsKeys = ["historyMergedAt", "historyUnpublished", "historyDeletions"]

    /// A Delete Page waits for the weeks it has yet to reach in the own
    /// copy alone, where no reader of the disk or of a backup finds its
    /// address.
    func testADeletedPagesAddressWaitsSealedInTheOwnCopy() async throws {
        let copy = try copy("sealed")
        let keys = MemoryKeys()
        let url = "https://example.com/deleted"
        let syncer = try Syncer.make(ownCopy: copy, secrets: Secrets(store: keys))
        _ = try await syncer.addVisit(url: url, title: "Deleted", transition: 0, at: .now, workspace: nil)
        let count = try await syncer.deleteVisits(to: url)
        XCTAssertEqual(count, 1)

        XCTAssertEqual(try ledger(in: copy, keys).deletions.map(\.url), [url])
        XCTAssertNil(try ledgerBytes(in: copy).range(of: Data("example.com".utf8)))
        for key in Self.defaultsKeys {
            XCTAssertNil(UserDefaults.standard.object(forKey: key), "the standard defaults hold no \(key)")
        }
        try await syncer.leave()
        XCTAssertThrowsError(try ledgerBytes(in: copy), "the ledger goes with the own copy")
    }

    /// With no shared folder, the own copy's weeks are every visit there
    /// is, so a Delete Page is forgotten once it has been through them.
    func testWithNoFolderADeletedPageIsForgottenOnceItsVisitsAreGone() async throws {
        let copy = try copy("no-folder")
        let keys = MemoryKeys()
        let url = "https://example.com/deleted"
        // A week the phone no longer keeps loads only to write or delete in.
        let long = Date.now.addingTimeInterval(-20 * 7 * 86400)
        let first = try Syncer.make(ownCopy: copy, secrets: Secrets(store: keys))
        _ = try await first.addVisit(url: url, title: "Deleted", transition: 0, at: long, workspace: nil)
        _ = try await first.addVisit(url: url, title: "Deleted", transition: 0, at: .now, workspace: nil)

        let syncer = try Syncer.make(ownCopy: copy, secrets: Secrets(store: keys))
        let loaded = try await syncer.deleteVisits(to: url)
        XCTAssertEqual(loaded, 1, "the current week's visit went at once")
        let rest = try await syncer.finishDeletions()
        XCTAssertEqual(rest, 1, "the earlier week's visit went too")
        XCTAssertEqual(try ledger(in: copy, keys).deletions, [])
        let weeks = await syncer.weeks()
        XCTAssertNil(weeks[HistoryWeeks.name(for: long)], "a week loaded only to delete in is let go")

        let again = try await Syncer.make(ownCopy: copy, secrets: Secrets(store: keys)).finishDeletions()
        XCTAssertEqual(again, 0)
    }

    /// A phone updated from a build that kept the ledger in the standard
    /// defaults moves all of it into the own copy, and the defaults keep
    /// none.
    func testALedgerInTheStandardDefaultsMovesIntoTheOwnCopy() async throws {
        addTeardownBlock { Self.defaultsKeys.forEach(UserDefaults.standard.removeObject(forKey:)) }
        let copy = try copy("moved")
        let keys = MemoryKeys()
        _ = try Syncer.make(ownCopy: copy, secrets: Secrets(store: keys))
        let week = HistoryWeeks.name(for: Date.now.addingTimeInterval(-7 * 86400))
        let held = HistoryLedger.Kept(
            mergedAt: [week: 5], unpublished: [week],
            deletions: [HistoryLedger.Deletion(url: "https://example.com/deleted", done: [week])])
        UserDefaults.standard.set(held.mergedAt, forKey: "historyMergedAt")
        UserDefaults.standard.set(Array(held.unpublished), forKey: "historyUnpublished")
        UserDefaults.standard.set(try JSONEncoder().encode(held.deletions), forKey: "historyDeletions")

        _ = try Syncer.make(ownCopy: copy, secrets: Secrets(store: keys))
        XCTAssertEqual(try ledger(in: copy, keys), held)
        for key in Self.defaultsKeys {
            XCTAssertNil(UserDefaults.standard.object(forKey: key), "the standard defaults hold no \(key)")
        }
    }

    /// With no copy that opens, the whole own copy is set aside and the
    /// phone starts a fresh one, which the shared folder fills.
    func testWithNoCopyThatOpensTheOwnCopyIsSetAside() async throws {
        let copy = try copy("none")
        let kept = try await workspace(try Syncer.make(ownCopy: copy), tab: "https://example.com/kept")
        try damage(files(in: copy, endingIn: ".loro") + files(in: copy, endingIn: ".bak"), Self.damage[0].bytes)

        let held = await ids(try Syncer.make(ownCopy: copy))
        XCTAssertFalse(held.contains(kept))
        XCTAssertTrue(try wasSetAside(copy))
    }
}

/// A shared folder whose looks fail, or that goes out of view, on cue, as
/// a network folder does when it drops or its mount goes. Out of view, it
/// lists empty and holds nothing, and every read and write fails.
private final class FlakyFolder: SharedFolder, @unchecked Sendable {
    private let folder: Folder
    private let guarded = NSLock()
    private var flags = (failsLooks: false, gone: false)

    init(_ folder: Folder) {
        self.folder = folder
    }

    /// Whether a look at a copy from before the update fails.
    var failsLooks: Bool {
        get { guarded.withLock { flags.failsLooks } }
        set { guarded.withLock { flags.failsLooks = newValue } }
    }

    var gone: Bool {
        get { guarded.withLock { flags.gone } }
        set { guarded.withLock { flags.gone = newValue } }
    }

    private func reachable() throws {
        if gone { throw CocoaError(.fileNoSuchFile) }
    }

    func list(_ directory: String) throws -> [String] {
        gone ? [] : try folder.list(directory)
    }

    func files(_ directory: String) throws -> [FileEntry] {
        gone ? [] : try folder.files(directory)
    }

    func exists(_ path: String) throws -> Bool {
        if failsLooks && path.hasSuffix(".premigration") { throw CocoaError(.fileReadUnknown) }
        if gone { return false }
        return try folder.exists(path)
    }

    func read(_ path: String) throws -> Data {
        try reachable()
        return try folder.read(path)
    }

    func write(_ path: String, _ data: Data) throws {
        try reachable()
        try folder.write(path, data)
    }

    func delete(_ path: String) throws {
        try reachable()
        try folder.delete(path)
    }

    func move(_ from: String, to: String) throws {
        try reachable()
        try folder.move(from, to: to)
    }
}
