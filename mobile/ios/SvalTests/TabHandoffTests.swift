// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// The tab in front, offered to the user's other devices through Handoff,
/// and a tab another device hands over.
@MainActor
final class TabHandoffTests: AppModelTestCase {
    func testATabSurvivesItsActivity() throws {
        let sent = TabHandoff(
            url: try XCTUnwrap(URL(string: "https://example.com/a%20b?q=1+2&r=a%26b#part")), title: "One + two & three",
            id: AppHarness.id(), parent: AppHarness.id(), before: AppHarness.id(), after: nil, isolated: true)
        let activity = sent.activity()
        XCTAssertEqual(TabHandoff(activity), sent)
        XCTAssertEqual(activity.webpageURL, sent.url, "a device without Sval opens the page")
        XCTAssertFalse(try XCTUnwrap(sent.link()).contains("+"), "the desktop reads a plus sign as a space")
    }

    func testTheOfferedLinkFollowsThePlaceRead() throws {
        let tab = TabHandoff(url: try XCTUnwrap(URL(string: "https://example.com/")), title: "", id: AppHarness.id())
        let activity = tab.activity()
        let keeper = TabHandoff.Keeper()
        activity.delegate = keeper
        let place = MarkupScript.Place(at: 0.5, quote: "One + two & three", prefix: "before ", suffix: nil)
        keeper.keep(tab.link(at: place), for: activity)
        keeper.userActivityWillSave(activity)
        let link = try XCTUnwrap(activity.userInfo?["link"] as? String)
        let items = URLComponents(string: link)?.queryItems
        XCTAssertEqual(items?.first { $0.name == "quote" }?.value, "One + two & three")
        XCTAssertEqual(items?.first { $0.name == "at" }?.value, "0.5")
        XCTAssertEqual(TabHandoff(activity), tab, "the tab it names is the same")
    }

    func testThePlaceReadIsTheTextAtTheTopOfTheScreen() async throws {
        // In a window, as a page is, so WebKit draws it.
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.isHidden = false
        defer { window.isHidden = true }
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 700))
        window.addSubview(view)
        let body = "<header style='position:fixed;top:0;left:0;right:0;background:white'>Site header always here</header>"
            + (0..<20).map { "<p style='height:600px;margin:0'>This is paragraph number \($0).</p>" }.joined()
        view.loadHTMLString("<meta name=viewport content='width=device-width'>" + body, baseURL: nil)
        try await harness.until("the page loads") { !view.isLoading }
        // A load ends before the page is first drawn, and a scroll made in
        // between can be lost.
        _ = try await view.callAsyncJavaScript("""
            const drawn = () => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)));
            await drawn();
            scrollTo(0, 600 * 7 - 40);
            await drawn();
            """, contentWorld: .defaultClient)
        let read = await MarkupScript.place(in: view)
        let place = try XCTUnwrap(read)
        XCTAssertTrue(try XCTUnwrap(place.quote).hasSuffix("paragraph number 7."), "read \(place)")
        XCTAssertGreaterThan(place.at, 0.3)
        XCTAssertLessThan(place.at, 0.4)
    }

    func testALinkToNoWebPageHandsNothingOver() {
        XCTAssertNil(TabHandoff(link: "sval://tab?url=file%3A%2F%2F%2Fetc%2Fpasswd"))
        XCTAssertNil(TabHandoff(link: "sval://tab?id=\(AppHarness.id())"))
        XCTAssertNil(TabHandoff(link: "https://example.com/"))
    }

    func testTheTabInFrontIsOfferedInItsPlace() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id(), AppHarness.id(), AppHarness.id()]
        let model = try await launched(workspace, tabs)
        model.browser.select(tabs[1])
        let offered = try XCTUnwrap(model.browser.handoff)
        XCTAssertEqual(offered.id, tabs[1])
        XCTAssertEqual(offered.parent, workspace)
        XCTAssertEqual(offered.before, tabs[0])
        XCTAssertEqual(offered.after, tabs[2])
        XCTAssertEqual(offered.url.absoluteString, address(1))
    }

    func testAPrivateTabIsNeverOffered() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id()]
        let model = try await launched(workspace, tabs)
        model.browser.select(tabs[0])
        XCTAssertNotNil(model.browser.handoff)
        let opened = await model.openPrivateSession()
        let session = try XCTUnwrap(opened)
        await model.browser.openNewTab(try XCTUnwrap(URL(string: address(7))), in: session)
        XCTAssertTrue(model.browser.privateInFront)
        XCTAssertNil(model.browser.handoff)
    }

    func testClosingAPrivateTabNeverOffersIt() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id()]
        let model = try await launched(workspace, tabs)
        let opened = await model.openPrivateSession()
        let session = try XCTUnwrap(opened)
        let secret = try XCTUnwrap(URL(string: address(7)))
        await model.browser.openNewTab(secret, in: session)
        let front = try XCTUnwrap(model.browser.currentTabId)
        let row = try XCTUnwrap(model.row(front))
        // The state a refresh passes through as the tab closes: its page gone,
        // its id out of the session's, its row still in the tree.
        model.browser.closePage(front)
        model.privateIds.remove(front)
        XCTAssertEqual(model.browser.currentTabId, front)
        XCTAssertNotNil(model.row(front))
        XCTAssertNil(model.browser.handoff)
        model.privateIds.insert(front)
        await model.closeTab(row)
        XCTAssertNotEqual(model.browser.handoff?.url, secret)
    }

    func testATabThisDeviceCannotPlaceStillOpens() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id()]
        let model = try await launched(workspace, tabs)
        let handed = TabHandoff(url: try XCTUnwrap(URL(string: address(5))), title: "Bank", id: AppHarness.id(),
                                parent: AppHarness.id(), apart: true)
        await model.openHandoff(handed.activity())
        let front = try XCTUnwrap(model.browser.currentTabId)
        XCTAssertEqual(model.row(front)?.url, address(5))
    }

    func testATabInANewGroupOfANewWorkspaceBringsBoth() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id()]
        let model = try await launched(workspace, tabs)
        let made = await model.addWorkspace(named: "Trip + more", emoji: "🏔️", color: "blue", isolated: true)
        let trip = try XCTUnwrap(made)
        let group = AppHarness.id(), tab = AppHarness.id()
        await model.edit([
            ["kind": "addGroup", "parent": trip, "name": "Hotels", "id": group],
            ["kind": "addTab", "parent": group, "name": "Inn", "url": address(3), "id": tab],
        ])
        model.browser.select(tab)
        let activity = try XCTUnwrap(model.browser.handoff).activity()
        // The other device, which has neither: the same phone once both go.
        await model.edit(["kind": "remove", "id": trip])
        XCTAssertNil(model.row(tab))
        await model.openHandoff(activity)
        XCTAssertEqual(model.browser.currentTabId, tab)
        XCTAssertEqual(model.row(tab)?.parentId, group)
        XCTAssertEqual(model.row(group)?.name, "Hotels")
        let brought = try XCTUnwrap(model.row(trip))
        XCTAssertEqual(model.row(group)?.parentId, trip)
        XCTAssertEqual(brought.name, "Trip + more")
        XCTAssertEqual(brought.emoji, "🏔️")
        XCTAssertEqual(brought.color, "blue")
        XCTAssertTrue(brought.isolated)
    }

    func testATabThisDeviceHasComesToTheFront() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id(), AppHarness.id()]
        let model = try await launched(workspace, tabs)
        let count = model.rows.count
        let handed = TabHandoff(url: try XCTUnwrap(URL(string: address(5))), title: "Moved on", id: tabs[1],
                                parent: workspace)
        await model.openHandoff(handed.activity())
        XCTAssertEqual(model.browser.currentTabId, tabs[1])
        XCTAssertEqual(model.row(tabs[1])?.url, address(5), "at the page the other device shows")
        XCTAssertEqual(model.rows.count, count, "no tab is added")
    }

    func testATabNotSyncedYetKeepsItsIdAndPlace() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id(), AppHarness.id()]
        let model = try await launched(workspace, tabs)
        let new = AppHarness.id()
        let handed = TabHandoff(url: try XCTUnwrap(URL(string: address(5))), title: "New", id: new,
                                parent: workspace, before: tabs[0], after: tabs[1])
        await model.openHandoff(handed.activity())
        XCTAssertEqual(model.browser.currentTabId, new)
        XCTAssertEqual(model.children(of: workspace).map(\.id), [tabs[0], new, tabs[1]])
    }

    /// Port 9 refuses every load, so no page reaches the network.
    private func address(_ n: Int) -> String { "http://127.0.0.1:9/\(n)" }

    /// The phone, launched on a folder that holds `workspace` and its `tabs`.
    private func launched(_ workspace: String, _ tabs: [String]) async throws -> AppModel {
        var ops: [[String: Any]] = [["kind": "addWorkspace", "name": "Desk", "id": workspace]]
        for (n, tab) in tabs.enumerated() {
            ops.append(["kind": "addTab", "parent": workspace, "name": "Tab \(n)", "url": address(n), "id": tab])
        }
        try await harness.peerEdits(ops)
        return try await harness.launch()
    }
}
