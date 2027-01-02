// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// Reader View: which pages it is offered on, what of a page's article
/// reaches the reader, and where the article's links go.
@MainActor
final class PageReaderTests: XCTestCase {
    private static let sentence = "The railway crosses the valley on forty stone arches, and the first train ran in the spring. "
    private static let prose = String(repeating: sentence, count: 6)

    private static func html(_ extra: String = "") -> String {
        """
        <!doctype html><html lang="en"><head><title>The valley line</title>
        <meta name="viewport" content="width=device-width"></head><body>
        <nav><a href="/home">Home</a> <a href="/news">News</a></nav>
        <article><h1>The valley line</h1>
        <p>\(prose)<a href="/arches">arches</a></p><p>\(prose)</p>\(extra)<p>\(prose)</p><p>\(prose)</p></article>
        <footer>Cookie settings</footer></body></html>
        """
    }

    private func settled(_ view: WKWebView) async throws {
        for _ in 0..<200 where view.isLoading || view.url == nil { try await Task.sleep(for: .milliseconds(50)) }
        XCTAssertFalse(view.isLoading)
    }

    private func page(_ html: String, at address: String = "https://rail.example/valley", isPrivate: Bool = false) async throws -> Page {
        let page = Page.stubbed(store: isPrivate ? PageStore(jar: .privateSession, data: .nonPersistent()) : nil)
        page.view.frame = CGRect(x: 0, y: 0, width: 390, height: 800)
        addTeardownBlock { @MainActor in page.close() }
        page.view.loadHTMLString(html, baseURL: URL(string: address))
        try await settled(page.view)
        return page
    }

    private func opened(_ page: Page, _ given: PageReader? = nil,
                        onLink: @escaping @MainActor (URL) -> Void = { _ in }) async throws -> ReaderArticle {
        let reader = given ?? PageReader()
        await reader.open(page, isLive: { true }, onLink: onLink, onScroll: { _ in })
        let article = try XCTUnwrap(reader.articles[page.tabId])
        article.view.frame = page.view.frame
        try await settled(article.view)
        return article
    }

    private func run<T>(_ script: String, in view: WKWebView) async throws -> T? {
        try await view.callAsyncJavaScript(script, contentWorld: .defaultClient) as? T
    }

    func testAnArticleIsOfferedAndAListOfLinksIsNot() async throws {
        let article = try await page(Self.html())
        let offered = await PageReader.canRead(article.view)
        XCTAssertTrue(offered)
        let links = try await page("<!doctype html><ul><li><a href='/a'>One</a><li><a href='/b'>Two</a></ul>")
        let offeredOnLinks = await PageReader.canRead(links.view)
        XCTAssertFalse(offeredOnLinks)
        let front = try await page(Self.html(), at: "https://rail.example/")
        let offeredOnFront = await PageReader.canRead(front.view)
        XCTAssertFalse(offeredOnFront, "a site's front page")
    }

    func testTheArticleShowsWithoutTheRestOfThePage() async throws {
        let page = try await page(Self.html())
        let article = try await opened(page)
        let text: String = try await run("return document.body.textContent", in: article.view) ?? ""
        XCTAssertTrue(text.contains("forty stone arches"))
        XCTAssertFalse(text.contains("Cookie settings"))
        let heading: String? = try await run("return document.querySelector('h1').textContent", in: article.view)
        XCTAssertEqual(heading, "The valley line")
        let link: String? = try await run("return document.querySelector('.article a').href", in: article.view)
        XCTAssertEqual(link, "https://rail.example/arches")
        // Readability takes apart the document it reads: the page's own stays whole.
        let kept: Bool? = try await run("return !!document.querySelector('nav') && !!document.querySelector('footer')", in: page.view)
        XCTAssertEqual(kept, true)
    }

    func testNothingInTheArticleRuns() async throws {
        let page = try await page(Self.html("""
            <p onclick="window.hit = 1" style="position:fixed">\(Self.prose)<a href="javascript:window.hit = 2">run</a>
            <img src="x.png" onerror="window.hit = 3" alt="A bridge"></p>
            <iframe src="https://www.youtube.com/embed/x"></iframe><form action="/send"><input name="q"></form>
            <svg onload="window.hit = 4"><script>window.hit = 5</script></svg>
            """))
        let article = try await opened(page)
        let found: [String] = try await run("""
            const bad = [];
            for (const element of document.querySelectorAll("main *")) {
              if (/^(script|iframe|form|input|svg|style|object|embed)$/i.test(element.localName)) bad.push(element.localName);
              for (const { name, value } of element.attributes) {
                if (name.startsWith("on") || name === "style" || /^\\s*javascript:/i.test(value)) bad.push(name);
              }
            }
            return bad;
            """, in: article.view) ?? ["no answer"]
        XCTAssertEqual(found, [])
        XCTAssertFalse(article.view.configuration.defaultWebpagePreferences.allowsContentJavaScript)
        let images: Int? = try await run("return document.querySelectorAll('.article img[alt=\"A bridge\"]').length", in: article.view)
        XCTAssertEqual(images, 1)
    }

    func testALinkClosesTheArticleAndGoesToTheTab() async throws {
        let page = try await page(Self.html())
        let reader = PageReader()
        let followed = expectation(description: "the link is followed")
        var target: URL?
        let article = try await opened(page, reader) {
            target = $0
            followed.fulfill()
        }
        let _: Bool? = try await run("document.querySelector('.article a').click(); return true", in: article.view)
        await fulfillment(of: [followed], timeout: 10)
        XCTAssertEqual(target?.absoluteString, "https://rail.example/arches")
        XCTAssertNil(reader.articles[page.tabId])
        XCTAssertEqual(page.view.url?.absoluteString, "https://rail.example/valley")
    }

    func testANewDocumentClosesTheArticle() async throws {
        let page = try await page(Self.html())
        let reader = PageReader()
        _ = try await opened(page, reader)
        reader.pageLoaded(page.tabId)
        XCTAssertNil(reader.articles[page.tabId])
    }

    func testAFollowedLinkComesFromThePage() async throws {
        let server = try await LocalServer.start()
        addTeardownBlock { server.stop() }
        let page = Page.stubbed()
        addTeardownBlock { @MainActor in page.close() }
        page.load(server.url("one"))
        try await settled(page.view)
        page.follow(server.url("two"))
        for _ in 0..<200 where page.view.url != server.url("two") || page.view.isLoading {
            try await Task.sleep(for: .milliseconds(50))
        }
        let referrer: String? = try await run("return document.referrer", in: page.view)
        XCTAssertEqual(referrer, server.url("one").absoluteString)
        // A pin sends a link to another site elsewhere, which it does for
        // a link the user followed alone.
        let left = expectation(description: "the pin is left")
        page.pinRules = Page.PinRules(site: "127.0.0.1", leaveLinks: { true }, onLeave: { _ in left.fulfill() })
        page.follow(try XCTUnwrap(URL(string: "http://localhost:\(server.port)/three")))
        await fulfillment(of: [left], timeout: 10)
    }

    func testAPageThatClosesWhileItIsReadOpensNothing() async throws {
        let page = try await page(Self.html(), isPrivate: true)
        let reader = PageReader()
        await reader.open(page, isLive: { false }, onLink: { _ in }, onScroll: { _ in })
        XCTAssertNil(reader.articles[page.tabId])
        let reading = Task { await reader.open(page, isLive: { true }, onLink: { _ in }, onScroll: { _ in }) }
        await Task.yield()
        reader.pageLoaded(page.tabId)
        await reading.value
        XCTAssertNil(reader.articles[page.tabId])
    }

    func testAPrivateArticleStaysInThePrivateStore() async throws {
        let page = try await page(Self.html(), isPrivate: true)
        let article = try await opened(page)
        XCTAssertTrue(article.view.configuration.websiteDataStore === page.view.configuration.websiteDataStore)
        XCTAssertFalse(article.view.configuration.websiteDataStore.isPersistent)
        XCTAssertTrue(article.view is PrivateWebView)
    }

    func testTheLookIsKeptAndReachesAnOpenArticle() async throws {
        let saved = ReaderLook.saved()
        addTeardownBlock { saved.save() }
        let page = try await page(Self.html())
        let reader = PageReader()
        reader.look = ReaderLook()
        let article = try await opened(page, reader)
        let size = "return parseFloat(getComputedStyle(document.body).fontSize)"
        let first: Double? = try await run(size, in: article.view)
        let before = try XCTUnwrap(first)
        reader.look = ReaderLook(scale: 2, font: .serif, theme: .sepia)
        let second: Double? = try await run(size, in: article.view)
        let after = try XCTUnwrap(second)
        XCTAssertEqual(after, before * 2, accuracy: 0.5)
        let ground: String? = try await run("return getComputedStyle(document.body).backgroundColor", in: article.view)
        XCTAssertEqual(ground, "rgb(244, 236, 216)")
        XCTAssertEqual(ReaderLook.saved(), reader.look)
    }
}
