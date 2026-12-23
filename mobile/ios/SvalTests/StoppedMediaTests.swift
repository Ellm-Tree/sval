// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import XCTest
@testable import Sval

/// A tab whose media the user stopped, behind the tab in front: media
/// that plays with sound brings its controls back, a muted start by the
/// page stays set aside, and neither keeps the stopped tab's page loaded.
/// WebKit refuses a page's own play with sound, so each test gives the
/// page's frame reports themselves.
@MainActor
final class StoppedMediaTests: AppModelTestCase {
    private let workspace = AppHarness.id(), player = AppHarness.id(), other = AppHarness.id()
    /// The browser makes no page while the app has no window in front
    /// (`makeShownPages`).
    private var window: UIWindow!

    override func setUp() async throws {
        try await super.setUp()
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        addTeardownBlock { @MainActor [window] in window?.isHidden = true }
    }

    /// The phone with the player's tab behind another, its media stopped
    /// as Stop leaves it, and the player's page. Port 9 refuses every
    /// load, so no page reaches the network.
    private func stoppedBehind() async throws -> (Browser, Page) {
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": "Player", "url": "http://127.0.0.1:9/0", "id": player],
            ["kind": "addTab", "parent": workspace, "name": "Other", "url": "http://127.0.0.1:9/1", "id": other,
             "before": player],
        ])
        let model = try await harness.launch()
        let browser: Browser = model.browser
        browser.select(player)
        let page = try XCTUnwrap(browser.pages[player], "the player's tab has a page")
        browser.select(other)
        browser.stopped.insert(player)
        return (browser, page)
    }

    private func assertShowsControls(_ browser: Browser, _ what: String, file: StaticString = #filePath,
                                     line: UInt = #line) {
        XCTAssertFalse(browser.stopped.contains(player), what, file: file, line: line)
        XCTAssertEqual(browser.media[player]?.state, .playing, what, file: file, line: line)
        XCTAssertEqual(browser.mediaTab, player, what, file: file, line: line)
        browser.refreshBar()
        XCTAssertEqual(browser.bar.otherMedia, player, what, file: file, line: line)
    }

    private func assertSetAside(_ browser: Browser, _ what: String, file: StaticString = #filePath,
                                line: UInt = #line) {
        XCTAssertTrue(browser.stopped.contains(player), what, file: file, line: line)
        XCTAssertNil(browser.media[player], what, file: file, line: line)
        XCTAssertNil(browser.mediaTab, what, file: file, line: line)
    }

    func testMediaPlayingWithSoundBringsAStoppedTabsControlsBack() async throws {
        let (browser, page) = try await stoppedBehind()
        browser.mediaReported(page, playing: true, muted: false, gesture: false)
        assertShowsControls(browser, "it plays with sound, with no tap")
        XCTAssertEqual(browser.media[player]?.muted, false)
    }

    func testAMutedStartByThePageStaysSetAside() async throws {
        let (browser, page) = try await stoppedBehind()
        browser.mediaReported(page, playing: true, muted: true, gesture: false)
        assertSetAside(browser, "a muted start with no tap")
        browser.mediaReported(page, playing: false, muted: false, gesture: false)
        assertSetAside(browser, "and its pause")
    }

    func testATapBringsAStoppedTabsMutedMediaBack() async throws {
        let (browser, page) = try await stoppedBehind()
        browser.mediaReported(page, playing: true, muted: true, gesture: true)
        assertShowsControls(browser, "a tap played it")
    }

    /// Through the page, as its frame reports arrive: a muted start, then
    /// the page's own unmute, which its frame reports as a change with no
    /// tap.
    func testAMutedStartThatUnmutesItselfBringsTheControlsBack() async throws {
        let (browser, page) = try await stoppedBehind()
        page.mediaReport(frame: "f", playing: true, muted: true, unseen: false, gesture: false, pip: false,
                         mainFrame: true)
        XCTAssertTrue(page.playing)
        assertSetAside(browser, "the muted start")
        page.mediaReport(frame: "f", playing: true, muted: false, unseen: false, gesture: false, pip: false,
                         mainFrame: true)
        assertShowsControls(browser, "it unmuted itself")
    }

    /// A stopped tab's page that says it plays, as a muted start that
    /// never loads does for good, is let go as any tab's page is: a
    /// memory warning takes it.
    func testAStoppedTabsMutedStartDoesNotKeepItsPageLoaded() async throws {
        let (browser, page) = try await stoppedBehind()
        page.mediaReport(frame: "f", playing: true, muted: true, unseen: false, gesture: false, pip: false,
                         mainFrame: true)
        XCTAssertTrue(page.playing, "the page says it plays")
        assertSetAside(browser, "the muted start")
        let stays = await page.mustStay()
        XCTAssertTrue(stays, "a page that says it plays stays loaded in a tab that was not stopped")

        NotificationCenter.default.post(name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
        try await harness.until("the stopped tab's page is let go") { !browser.hasPage(self.player) }
        XCTAssertTrue(browser.hasPage(other), "the page in front stays")
    }
}
