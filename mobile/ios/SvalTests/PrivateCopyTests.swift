// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import WebKit
import XCTest
@testable import Sval

/// Copy and Cut on a private page write the selected text through Sval,
/// kept off Universal Clipboard, where a page of the user's keeps
/// WebKit's own.
@MainActor
final class PrivateCopyTests: XCTestCase {
    private func makePage(privately: Bool) -> Page {
        let store = privately ? PageStore(jar: .privateSession, data: .nonPersistent()) : .shared
        return Page.stubbed(store: store, configuration: WKWebViewConfiguration())
    }

    /// `page` showing `html`, its document loaded.
    private func showing(_ page: Page, _ html: String) async throws {
        let loaded = expectation(description: "the document loads")
        page.onLoad = { loaded.fulfill() }
        page.view.loadHTMLString(html, baseURL: URL(string: "https://copy.example/"))
        await fulfillment(of: [loaded], timeout: 20)
        page.onLoad = nil
    }

    /// Waits for the pasteboard's text to be `text`.
    private func pasteboard(holds text: String) async throws {
        let deadline = ContinuousClock.now + .seconds(10)
        while UIPasteboard.general.string != text, ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(50))
        }
        XCTAssertEqual(UIPasteboard.general.string, text)
    }

    func testOnlyAPrivatePageCopiesThroughSval() {
        XCTAssertTrue(makePage(privately: true).view is PrivateWebView)
        XCTAssertFalse(makePage(privately: false).view is PrivateWebView)
    }

    /// Copy takes the text selected in the page, and Cut the text selected
    /// in a field, which it then deletes.
    func testAPrivatePagesCopyAndCutWriteTheSelection() async throws {
        let page = makePage(privately: true)
        try await showing(page, "<p id=words>Secret words</p><input id=field value='Typed secret'>")
        UIPasteboard.general.string = ""

        _ = try await page.view.evaluateJavaScript(
            "getSelection().selectAllChildren(document.getElementById('words'))", contentWorld: .page)
        page.view.copy(nil)
        try await pasteboard(holds: "Secret words")

        _ = try await page.view.evaluateJavaScript(
            "const f = document.getElementById('field'); f.focus(); f.setSelectionRange(6, 12)", contentWorld: .page)
        page.view.cut(nil)
        try await pasteboard(holds: "secret")
        let left = try await page.view.evaluateJavaScript("document.getElementById('field').value",
                                                          contentWorld: .page) as? String
        XCTAssertEqual(left, "Typed ")
    }
}
