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
        let made = await model.edit([["kind": "addWorkspace", "name": "Made later", "id": AppHarness.id()]])
        XCTAssertTrue(made, "and an edit is taken")
    }
}
