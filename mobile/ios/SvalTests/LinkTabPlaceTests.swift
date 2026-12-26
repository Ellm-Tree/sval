// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// Where the tab goes that a page opens, with a link's target or a script's
/// `window.open`.
@MainActor
final class LinkTabPlaceTests: AppModelTestCase {
    private let workspace = AppHarness.id(), group = AppHarness.id()
    private let first = AppHarness.id(), second = AppHarness.id(), last = AppHarness.id()
    /// The window the page in front shows in. The browser makes no page
    /// while the app has no window in front (`makeShownPages`).
    private var window: UIWindow!

    override func setUp() async throws {
        try await super.setUp()
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        addTeardownBlock { @MainActor [window] in window?.isHidden = true }
    }

    func testATabInAGroupOpensItsLinkRightAfterItself() async throws {
        let model = try await launched()
        let opened = try await openWindow(from: first, in: model)
        XCTAssertEqual(model.children(of: group).map(\.id), [first, opened, second])
    }

    func testATabOutsideGroupsOpensItsLinkRightAfterItself() async throws {
        let model = try await launched()
        let loose = AppHarness.id()
        await model.edit(["kind": "addTab", "parent": workspace, "name": "Loose", "url": address(3), "id": loose,
                          "before": group, "after": last], side: .shared)
        let opened = try await openWindow(from: loose, in: model)
        XCTAssertEqual(model.children(of: workspace).map(\.id), [group, loose, opened, last])
    }

    func testAPaneOpensItsLinkAfterTheSplit() async throws {
        let model = try await launched()
        let split = AppHarness.id(), pane = AppHarness.id(), other = AppHarness.id()
        await model.edit([
            ["kind": "addSplit", "parent": workspace, "name": "", "id": split, "before": group, "after": last],
            ["kind": "addTab", "parent": split, "name": "Left", "url": address(4), "id": pane],
            ["kind": "addTab", "parent": split, "name": "Right", "url": address(5), "id": other, "before": pane],
        ], side: .shared)
        let place = try XCTUnwrap(model.placeBeside(pane))
        XCTAssertEqual(place.parent, workspace)
        XCTAssertEqual(place.previous, split)
        XCTAssertEqual(place.next, last)
    }

    /// A window a page opened on a blank page has a page and no tab. It
    /// closes with its opener's tab, and a window that reached a web
    /// address, a tab of its own, stays.
    func testABlankWindowClosesWithItsOpenersTab() async throws {
        let model = try await launched()
        let browser = model.browser!
        let loaded = try await openWindow(from: first, in: model)
        browser.select(first)
        let view = try XCTUnwrap(browser.currentPage())
        _ = try await view.evaluateJavaScript("window.open('about:blank'); 1")
        try await harness.until("the blank window has a page") { browser.windowsOpening.count == 1 }
        let blank = try XCTUnwrap(browser.windowsOpening.keys.first)
        XCTAssertTrue(browser.hasPage(blank))
        XCTAssertNil(model.row(blank), "a blank window is no tab")
        XCTAssertEqual(browser.openers[blank], first)

        let closed = await browser.close(try XCTUnwrap(model.row(first)))
        XCTAssertNotNil(closed)
        XCTAssertFalse(browser.hasPage(blank), "the blank window's page went with its opener's tab")
        XCTAssertNil(browser.windowsOpening[blank])
        XCTAssertNil(browser.openers[blank])
        XCTAssertNotNil(model.row(loaded), "the window that loaded is a tab")
        XCTAssertTrue(browser.hasPage(loaded))
    }

    /// Port 9 refuses every load, so no page reaches the network.
    private func address(_ n: Int) -> String { "http://127.0.0.1:9/\(n)" }

    /// The phone, launched on a Workspace that holds a group of two tabs
    /// and a tab after it.
    private func launched() async throws -> AppModel {
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addGroup", "parent": workspace, "name": "Trip", "id": group],
            ["kind": "addTab", "parent": group, "name": "One", "url": address(0), "id": first],
            ["kind": "addTab", "parent": group, "name": "Two", "url": address(1), "id": second, "before": first],
            ["kind": "addTab", "parent": workspace, "name": "Last", "url": address(2), "id": last, "before": group],
        ])
        return try await harness.launch()
    }

    /// Brings `opener` to the front, has its page open a window, and
    /// returns the window's tab once it is in front.
    private func openWindow(from opener: String, in model: AppModel) async throws -> String {
        let browser = model.browser!
        browser.select(opener)
        let view = try XCTUnwrap(browser.currentPage())
        view.frame = window.bounds
        window.rootViewController?.view.addSubview(view)
        _ = try await view.evaluateJavaScript("window.open('\(address(9))'); 1")
        try await harness.until("the page's window is a tab in front") {
            browser.currentTabId.map { $0 != opener && model.row($0) != nil } ?? false
        }
        return try XCTUnwrap(browser.currentTabId)
    }
}
