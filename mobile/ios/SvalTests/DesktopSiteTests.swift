// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// The site menu's Desktop Site, in pages a server on this machine serves:
/// what the server is asked for, and how wide the page is laid out.
@MainActor
final class DesktopSiteTests: XCTestCase {
    private var server: LocalServer!

    override func setUp() async throws {
        server = try await LocalServer.start()
        let server = server!
        addTeardownBlock { @MainActor in
            server.stop()
            for host in ["127.0.0.1", "localhost"] { DesktopSite.set(false, for: host, isPrivate: false) }
            DesktopSite.endSession()
        }
    }

    private struct Seen: Decodable {
        /// The user agent the server was sent.
        let sent: String
        let agent: String
        let width: Int
    }

    /// What the page in `page` holds once `load` has loaded it.
    private func seen(_ page: Page, _ load: () -> Void) async throws -> Seen {
        let committed = expectation(description: "the page commits")
        page.onLoad = { committed.fulfill() }
        load()
        await fulfillment(of: [committed], timeout: 20)
        page.onLoad = nil
        let json = try await page.view.callAsyncJavaScript("""
            if (document.readyState !== "complete") await new Promise(done => addEventListener("load", done, { once: true }));
            await new Promise(done => setTimeout(done, 100));
            return JSON.stringify({
              sent: document.getElementById("agent").textContent, agent: navigator.userAgent, width: innerWidth,
            });
            """, contentWorld: .page) as? String
        return try JSONDecoder().decode(Seen.self, from: Data(XCTUnwrap(json).utf8))
    }

    private func page(private isPrivate: Bool = false) -> Page {
        let page = Page.stubbed(store: isPrivate ? PageStore(jar: .privateSession, data: .nonPersistent()) : nil)
        page.view.frame = CGRect(x: 0, y: 0, width: 390, height: 700)
        addTeardownBlock { @MainActor in page.close() }
        return page
    }

    private func assertDesktop(_ seen: Seen, line: UInt = #line) {
        XCTAssertEqual(seen.sent, DesktopSite.userAgent, line: line)
        XCTAssertEqual(seen.agent, DesktopSite.userAgent, line: line)
        XCTAssertEqual(seen.width, 1024, line: line)
    }

    private func assertMobile(_ seen: Seen, line: UInt = #line) {
        XCTAssertTrue(seen.sent.contains("Mobile/"), seen.sent, line: line)
        XCTAssertEqual(seen.agent, seen.sent, line: line)
        XCTAssertEqual(seen.width, 390, line: line)
    }

    func testAReloadTakesTheChoiceAndGivesItBack() async throws {
        let page = page(), url = server.url("one")
        assertMobile(try await seen(page) { page.load(url) })
        DesktopSite.set(true, for: "127.0.0.1", isPrivate: false)
        assertDesktop(try await seen(page) { page.reload() })
        DesktopSite.set(false, for: "127.0.0.1", isPrivate: false)
        assertMobile(try await seen(page) { page.reload() })
    }

    func testAnotherSiteInTheSameTabKeepsItsOwnVersion() async throws {
        DesktopSite.set(true, for: "127.0.0.1", isPrivate: false)
        let page = page(), url = server.url("one")
        assertDesktop(try await seen(page) { page.load(url) })
        let other = try XCTUnwrap(URL(string: "http://localhost:\(server.port)/two"))
        assertMobile(try await seen(page) { page.load(other) })
        assertDesktop(try await seen(page) { page.load(url) })
    }

    func testAPrivateChoiceStaysInItsSession() async throws {
        DesktopSite.set(true, for: "127.0.0.1", isPrivate: true)
        XCTAssertFalse(DesktopSite.isOn(for: "127.0.0.1", isPrivate: false))
        let hidden = page(private: true), url = server.url("one")
        assertDesktop(try await seen(hidden) { hidden.load(url) })
        DesktopSite.endSession()
        XCTAssertFalse(DesktopSite.isOn(for: "127.0.0.1", isPrivate: true))
    }

    func testAChoiceIsTheWholeSites() {
        addTeardownBlock { @MainActor in DesktopSite.set(false, for: "example.com", isPrivate: false) }
        DesktopSite.set(true, for: "m.example.com", isPrivate: false)
        XCTAssertTrue(DesktopSite.isOn(for: "www.example.com", isPrivate: false))
        XCTAssertFalse(DesktopSite.isOn(for: "example.org", isPrivate: false))
    }
}
