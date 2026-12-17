// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// A page scrolled to its end shows its last row just above the bar
/// (`WKWebView.keepEndClear(of:safeArea:)`).
@MainActor
final class PageEndTests: XCTestCase {
    private var window: UIWindow!
    private var view: WKWebView!
    private let cover: CGFloat = 100

    override func setUp() async throws {
        // Only a page that runs under the bar has a foot it covers.
        try XCTSkipUnless(Browser.pageUnderBar, "pages end at the bar's top on this system")
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        // In a window that fills the screen, as a page is, below the
        // status bar and down to the screen's foot, with its safe area.
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        window.isHidden = false
        let top = window.safeAreaInsets.top
        view = WKWebView(frame: CGRect(x: 0, y: top, width: window.bounds.width,
                                       height: window.bounds.height - top), configuration: configuration)
        view.barCover = cover
        window.addSubview(view)
        window.layoutIfNeeded()
        XCTAssertGreaterThan(view.safeAreaInsets.bottom, 0, "the screen's foot has no safe area to count")
        view.keepEndClear(of: cover, safeArea: view.safeAreaInsets.bottom)
    }

    override func tearDown() async throws {
        // A skipped setUp leaves no window.
        window?.isHidden = true
        window = nil
        view = nil
    }

    func testThePagesLastRowScrollsClearOfTheBar() async throws {
        let loaded = Loaded()
        view.navigationDelegate = loaded
        view.loadHTMLString("""
            <!doctype html><html><head><meta name="viewport" content="width=device-width">
            <style>html, body { margin: 0 }</style>
            </head><body><div style="height: 3000px"></div></body></html>
            """, baseURL: URL(string: "https://www.example.com/"))
        try await loaded.wait()
        let scroll = view.scrollView
        let deadline = ContinuousClock.now + .seconds(10)
        while scroll.contentSize.height < 3000 {
            guard ContinuousClock.now < deadline else {
                return XCTFail("timed out: content height \(scroll.contentSize.height)")
            }
            try await Task.sleep(for: .milliseconds(10))
        }
        let end = scroll.contentSize.height + scroll.adjustedContentInset.bottom - scroll.bounds.height
        let pageFoot = scroll.contentSize.height - end
        XCTAssertEqual(pageFoot, view.bounds.height - cover, accuracy: 0.5,
                       "the page's end rests the bar's room above the view's foot")
    }
}
