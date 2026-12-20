// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import XCTest
@testable import Sval

/// What each pass hands the engine to trim a document's files by (Loro sync
/// spec, "Trimming"): the phone's own clock, and whether the phone syncs
/// through a shared folder.
final class TrimInputsTests: XCTestCase {
    private let syncKey = Data((0..<32).map { _ in UInt8.random(in: 0...255) })
    private let folder = MemoryFolder()

    /// A clock that counts how often a pass reads it.
    private final class Clock: @unchecked Sendable {
        private let lock = NSLock()
        private var reads = 0
        var readCount: Int { lock.withLock { reads } }
        func read() -> Double { lock.withLock { reads += 1; return 1_800_000_000_000 } }
    }

    func testEveryPassReadsTheTimerClock() async throws {
        let clock = Clock()
        let syncer = try Syncer.make(ownCopy: try temporaryDirectory(self), secrets: Secrets(store: MemoryKeys()),
                                     timerNow: { clock.read() })
        let launched = clock.readCount
        XCTAssertGreaterThan(launched, 0, "the passes at launch read it")
        _ = try await syncer.sync(shared: folder, syncKey: syncKey, starting: true)
        XCTAssertGreaterThan(clock.readCount, launched, "a pass with the folder reads it")
    }

    func testThePhoneSaysWhetherItHasAFolder() async throws {
        let syncer = try Syncer.make(ownCopy: try temporaryDirectory(self), secrets: Secrets(store: MemoryKeys()))
        var folder = await syncer.folder
        XCTAssertNil(folder, "nothing is known before the app says")
        _ = try await syncer.sync(shared: self.folder, syncKey: syncKey, starting: true)
        folder = await syncer.folder
        XCTAssertEqual(folder, true)
        await syncer.useFolder(false)
        folder = await syncer.folder
        XCTAssertEqual(folder, false)
    }
}
