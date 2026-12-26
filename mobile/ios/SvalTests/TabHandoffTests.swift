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

    func testAPlaceInACollapsedSectionComesToItsHeading() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.isHidden = false
        defer { window.isHidden = true }
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 700))
        window.addSubview(view)
        let sections = (0..<20).map {
            "<h2 style='height:300px;margin:0'>Section heading \($0)</h2>"
                + "<div id=s\($0) style='display:none'><p>This is the text of section \($0).</p></div>"
        }.joined()
        view.loadHTMLString("<meta name=viewport content='width=device-width'>" + sections,
                            baseURL: URL(string: "https://example.com/"))
        try await harness.until("the page loads") { !view.isLoading }
        let drawn = "await new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done)));"
        _ = try await view.callAsyncJavaScript(drawn, contentWorld: .defaultClient)
        let quote = DirectPlace.Quote(exact: "This is the text of section 7.", prefix: "", suffix: "")
        let place = DirectPlace(tab: AppHarness.id(), url: "https://example.com/", at: 0.9, quote: quote, device: "bb")

        let near = await MarkupScript.go(to: place, in: view)
        XCTAssertFalse(try XCTUnwrap(near).exact)
        let top = "return document.querySelectorAll('h2')[7].getBoundingClientRect().top"
        let heading = try await view.callAsyncJavaScript(drawn + top, contentWorld: .defaultClient) as? Double
        XCTAssertEqual(try XCTUnwrap(heading), 0, accuracy: 40, "the heading is at the top of the screen")

        _ = try await view.callAsyncJavaScript("s7.style.display = 'block'", contentWorld: .defaultClient)
        let there = await MarkupScript.go(to: place, in: view)
        XCTAssertTrue(try XCTUnwrap(there).exact, "the text shows once its section is open")
    }

    /// WebKit scrolls a page made from its saved state to where it was, and
    /// this page grows above the place once it has loaded.
    func testAPageMadeFromItsSavedStateStaysAtThePlace() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.isHidden = false
        defer { window.isHidden = true }
        let url = "\(SlowPages.scheme)://pages/long"
        func made() -> WKWebView {
            let configuration = WKWebViewConfiguration()
            configuration.setURLSchemeHandler(SlowPages(), forURLScheme: SlowPages.scheme)
            let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 700), configuration: configuration)
            window.addSubview(view)
            return view
        }
        func run(_ script: String, in view: WKWebView) async -> Double? {
            try? await view.callAsyncJavaScript(script, contentWorld: .defaultClient) as? Double
        }
        func reaches(_ n: Int, in view: WKWebView, _ what: String) async throws {
            let top = "return document.querySelectorAll('p')[\(n)]?.getBoundingClientRect().top ?? 1e6"
            var last: Double?
            for _ in 0..<100 {
                last = await run(top, in: view)
                if let last, abs(last) < 40 { return }
                try await Task.sleep(for: .milliseconds(50))
            }
            XCTFail("\(what): paragraph \(n) is at \(String(describing: last))")
        }
        let old = made()
        old.load(URLRequest(url: try XCTUnwrap(URL(string: url))))
        try await harness.until("the page loads") { !old.isLoading }
        _ = await run("while (!document.querySelector('header')) await new Promise(done => setTimeout(done, 20))", in: old)
        _ = await run("document.querySelectorAll('p')[14].scrollIntoView()", in: old)
        try await reaches(14, in: old, "this phone's own place")
        let state = try XCTUnwrap(old.interactionState)
        old.removeFromSuperview()

        let view = made()
        view.interactionState = state
        let quote = DirectPlace.Quote(exact: "This is paragraph number 5.", prefix: "", suffix: "")
        let place = DirectPlace(tab: AppHarness.id(), url: url, at: 0.3, quote: quote, device: "bb")
        var gone: MarkupScript.Gone?
        for _ in 0..<500 where gone == nil {
            gone = await MarkupScript.go(to: place, in: view)
            if gone == nil { try await Task.sleep(for: .milliseconds(10)) }
        }
        XCTAssertNotNil(gone)
        XCTAssertTrue(view.isLoading, "Sval scrolls before the page has loaded")
        try await harness.until("the page loads") { !view.isLoading }
        let grown = "while (!document.querySelector('header')) await new Promise(done => setTimeout(done, 20))"
        _ = await run(grown, in: view)
        try await reaches(5, in: view, "the other device's place")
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
        await model.browser.openNewTab(try XCTUnwrap(URL(string: address(7))), in: session, side: .private)
        XCTAssertTrue(model.browser.privateInFront)
        XCTAssertNil(model.browser.handoff)
    }

    func testClosingAPrivateTabNeverOffersIt() async throws {
        let workspace = AppHarness.id(), tabs = [AppHarness.id()]
        let model = try await launched(workspace, tabs)
        let opened = await model.openPrivateSession()
        let session = try XCTUnwrap(opened)
        let secret = try XCTUnwrap(URL(string: address(7)))
        await model.browser.openNewTab(secret, in: session, side: .private)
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
        ], side: .shared)
        model.browser.select(tab)
        let activity = try XCTUnwrap(model.browser.handoff).activity()
        // The other device, which has neither: the same phone once both go.
        await model.edit(["kind": "remove", "id": trip], side: .shared)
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

/// A long page whose image arrives half a second after it, and which adds a
/// banner at its top once it has loaded.
private final class SlowPages: NSObject, WKURLSchemeHandler {
    static let scheme = "sval-slow-test"

    func webView(_ webView: WKWebView, start task: any WKURLSchemeTask) {
        let url = task.request.url!
        let isImage = url.pathExtension == "png"
        let banner = "<script>addEventListener('load', () => setTimeout(() => {"
            + "const b = document.createElement('header'); b.style.height = '400px'; document.body.prepend(b);"
            + "}, 300))</script>"
        let page = "<!doctype html><meta name=viewport content='width=device-width'>"
            + "<style>html, body { height: 100%; margin: 0 }</style>" + banner
            + (0..<20).map { "<p style='height:600px;margin:0'>This is paragraph number \($0).</p>" }.joined()
            + "<img src='slow.png'>"
        let body = isImage ? Data() : Data(page.utf8)
        DispatchQueue.main.asyncAfter(deadline: .now() + (isImage ? 0.5 : 0)) {
            task.didReceive(URLResponse(url: url, mimeType: isImage ? "image/png" : "text/html",
                                        expectedContentLength: body.count, textEncodingName: "utf-8"))
            task.didReceive(body)
            task.didFinish()
        }
    }

    func webView(_ webView: WKWebView, stop task: any WKURLSchemeTask) {}
}
