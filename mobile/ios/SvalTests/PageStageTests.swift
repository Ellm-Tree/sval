// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

@MainActor
final class PageStageTests: XCTestCase {
    /// A stage released with its pages still in it lets them go as it
    /// ends, and the app keeps running.
    func testAStageEndsWithItsPagesInIt() {
        let page = WKWebView()
        autoreleasepool {
            let holder = UIView()
            let stage = PageStage()
            holder.addSubview(stage)
            stage.show([page], showsFront: true)
            XCTAssertTrue(page.superview === stage)
            stage.removeFromSuperview()
        }
        XCTAssertNil(page.superview)
    }

    /// A pane that takes a page from a stage in the window gives it back
    /// once the update is over.
    func testAStageTakesBackAPageAPaneTook() async {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 600))
        let stage = PageStage()
        window.addSubview(stage)
        let page = WKWebView()
        stage.show([page], showsFront: true)
        let pane = UIView()
        window.addSubview(pane)
        pane.addSubview(page)
        XCTAssertTrue(page.superview === pane)
        // The stage queued its arrangement on the main queue as the page
        // left, so a block queued after it runs once it has.
        let arranged = expectation(description: "the stage's queued arrangement ran")
        DispatchQueue.main.async { arranged.fulfill() }
        await fulfillment(of: [arranged], timeout: 5)
        XCTAssertTrue(page.superview === stage)
    }
}
