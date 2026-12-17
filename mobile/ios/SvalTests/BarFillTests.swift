// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// The fill behind the bar (`BarFill`): it takes the colour of a fixed
/// element on the bar's edge and stays hidden over a page that scrolls
/// behind the bar.
@MainActor
final class BarFillTests: XCTestCase {
    private var window: UIWindow!
    private var view: WKWebView!
    private var fill: BarFill!
    private let cover: CGFloat = 100

    override func setUp() async throws {
        // Only a page that runs under the bar has a foot it covers.
        try XCTSkipUnless(Browser.pageUnderBar, "pages end at the bar's top on this system")
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        fill = BarFill.make(for: configuration)
        // In a window, as a page is, so it lays out and draws, and below
        // the status bar, as a page is, so WebKit insets nothing at its top.
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        window.isHidden = false
        let top = window.safeAreaInsets.top
        window.frame = CGRect(x: 0, y: 0, width: 390, height: 700 + top)
        view = WKWebView(frame: CGRect(x: 0, y: top, width: 390, height: 700), configuration: configuration)
        view.barCover = cover
        fill.attach(to: view)
        window.addSubview(view)
    }

    override func tearDown() async throws {
        // A skipped setUp leaves no window.
        window?.isHidden = true
        window = nil
        view = nil
        fill = nil
    }

    private func load(_ body: String) async throws {
        let loaded = Loaded()
        view.navigationDelegate = loaded
        view.loadHTMLString("""
            <!doctype html><html><head><meta name="viewport" content="width=device-width">
            <style>html, body { margin: 0; background: white }</style>
            </head><body>\(body)</body></html>
            """, baseURL: URL(string: "https://www.example.com/"))
        try await loaded.wait()
    }

    private func until(_ what: String, _ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(10)
        while !condition() {
            guard ContinuousClock.now < deadline else {
                XCTFail("timed out: \(what); \(await state())")
                throw CancellationError()
            }
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    /// What the fill and the page stood at, for a wait's failure.
    private func state() async -> String {
        let page = try? await view.callAsyncJavaScript("""
            const root = document.scrollingElement || document.documentElement;
            return `scrollTop ${root.scrollTop} innerHeight ${innerHeight} scrollHeight ${root.scrollHeight}`;
            """, contentWorld: .page)
        return "fill edge \(String(describing: fill.edge)) hidden \(fill.isHidden) frame \(fill.frame) "
            + "colour \(components(fill.backgroundColor)), page \(page as? String ?? "unread")"
    }

    private func components(_ color: UIColor?) -> [CGFloat] {
        var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
        color?.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue]
    }

    /// A player fixed over the whole layout viewport, as a video, with no
    /// colour of its own: a red to blue picture across.
    private let player = #"<div style="position: fixed; inset: 0"><div style="height: 100%; "#
        + #"background: linear-gradient(to right, rgb(255, 0, 0), rgb(0, 0, 255))"></div></div>"#

    /// The player stops at the bar's top, and the fill covers the bar's
    /// room from there to the page's foot in the colour of the player's
    /// last row, as soon as it shows.
    func testAFixedPlayerFillsTheBarsRoom() async throws {
        try await load(player)
        try await until("the fill shows") { fill.edge == true && !fill.isHidden }
        XCTAssertEqual(fill.frame, CGRect(x: 0, y: 700 - cover, width: 390, height: cover))
        // The fill shows with its first sample, which is the player's
        // colour from the start.
        let rgb = components(fill.backgroundColor)
        XCTAssertEqual(rgb[0], 0.5, accuracy: 0.05)
        XCTAssertEqual(rgb[1], 0, accuracy: 0.05)
        XCTAssertEqual(rgb[2], 0.5, accuracy: 0.05)
    }

    /// A fixed footer with no colour of its own that appears after the
    /// load, as a site's player opens without a new page, brings the fill
    /// with it.
    func testAFixedFooterAddedLaterBringsTheFill() async throws {
        try await load(#"<div style="height: 3000px"></div>"#)
        try await until("the page said its edge") { fill.edge != nil }
        XCTAssertTrue(fill.isHidden)
        _ = try await view.callAsyncJavaScript("""
            const bar = document.createElement("div");
            bar.style.cssText = "position: fixed; left: 0; right: 0; bottom: 0; height: 60px";
            bar.innerHTML = '<div style="height: 60px; background: rgb(0, 0, 255)"></div>';
            document.body.append(bar);
            """, contentWorld: .page)
        try await until("the fill shows") { !fill.isHidden }
        let rgb = components(fill.backgroundColor)
        XCTAssertEqual(rgb[0], 0, accuracy: 0.02)
        XCTAssertEqual(rgb[1], 0, accuracy: 0.02)
        XCTAssertEqual(rgb[2], 1, accuracy: 0.02)
    }

    /// A veil with a colour of its own, fixed over a long page as a
    /// sign-up offer's, is carried under the bar by WebKit, and the fill
    /// stays out of its way.
    func testAVeilWithAColourOfItsOwnHasNoFill() async throws {
        try await load(#"<div style="height: 3000px"></div>"#
            + #"<div style="position: fixed; inset: 0; background: rgba(30, 20, 14, .45)"></div>"#)
        try await until("the page said its edge") { fill.edge != nil }
        XCTAssertEqual(fill.edge, false)
        XCTAssertTrue(fill.isHidden)
    }

    /// A page with more to scroll and nothing fixed on the bar's edge shows
    /// its own content behind the bar.
    func testAPageThatScrollsBehindTheBarHasNoFill() async throws {
        try await load(#"<div style="height: 3000px; background: rgb(0, 0, 0)"></div>"#)
        try await until("the page said its edge") { fill.edge != nil }
        XCTAssertEqual(fill.edge, false)
        XCTAssertTrue(fill.isHidden)
    }

    /// A page that fits the screen draws nothing behind the bar, and the
    /// fill covers the bar's room.
    func testAPageThatFitsTheScreenGetsTheFill() async throws {
        try await load(#"<div style="height: 100px"></div>"#)
        try await until("the fill shows") { fill.edge == true && !fill.isHidden }
    }

    /// A long page scrolled to its end keeps the fill away, so no fill is
    /// left over its content as it scrolls back.
    func testALongPageAtItsEndHasNoFill() async throws {
        try await load(#"<div style="height: 3000px; background: rgb(0, 0, 0)"></div>"#)
        try await until("the page said its edge") { fill.edge != nil }
        _ = try await view.callAsyncJavaScript("scrollTo(0, document.documentElement.scrollHeight)", contentWorld: .page)
        // The page checks its edge again a second and a half after it
        // settles.
        try await Task.sleep(for: .seconds(2))
        XCTAssertEqual(fill.edge, false)
        XCTAssertTrue(fill.isHidden)
    }

    /// An app's page that scrolls a box of its own, sized to the viewport,
    /// ends at the bar's top, and the fill covers the bar's room.
    func testAPageThatScrollsABoxOfItsOwnGetsTheFill() async throws {
        try await load("""
            <div style="position: absolute; inset: 0; overflow: auto; background: rgb(0, 0, 0)">
              <div style="height: 3000px"></div>
            </div>
            """)
        try await until("the fill shows") { fill.edge == true && !fill.isHidden }
    }

    /// The fill spans the bar's room as the bar folds.
    func testTheFillFollowsTheBarsRoom() async throws {
        try await load(player)
        try await until("the fill shows") { !fill.isHidden }
        view.coverFoot(40)
        XCTAssertEqual(fill.frame, CGRect(x: 0, y: 660, width: 390, height: 40))
        // A split's upper pane, which the bar never covers.
        view.coverFoot(0)
        XCTAssertEqual(fill.frame.height, 0)
    }

    func testTheAverageOfARowIsItsMeanColour() throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 1),
                                               format: { let f = UIGraphicsImageRendererFormat(); f.scale = 1; return f }())
        let image = renderer.image { context in
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 1))
            UIColor.white.setFill()
            context.fill(CGRect(x: 2, y: 0, width: 2, height: 1))
        }
        for value in components(BarFill.average(image)) { XCTAssertEqual(value, 0.5, accuracy: 0.01) }
    }
}
