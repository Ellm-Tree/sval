// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// A page's text read by block, set in place and put back. The framework
/// translates nothing in the simulator, so the text set is the test's own.
@MainActor
final class PageTranslationTests: XCTestCase {
    private let page = """
        <!doctype html><html><head><meta name="viewport" content="width=device-width"></head><body>
        <h1>Nieuws van vandaag</h1>
        <p id="p">Een spoorweg is een <a href="/weg" onclick="window.hit = 1; return false">verkeersweg</a> voor treinen.</p>
        <pre>niet vertalen</pre><p translate="no">Merknaam</p><p style="display:none">verborgen tekst</p>
        <script>const tekst = "ook niet";</script>
        <div style="height:9000px"></div><p>Ver naar beneden staat nog een zin.</p></body></html>
        """

    private func loaded() async throws -> WKWebView {
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 800))
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.frame = view.frame
        window.addSubview(view)
        window.isHidden = false
        addTeardownBlock { @MainActor in window.isHidden = true }
        view.loadHTMLString(page, baseURL: URL(string: "https://nieuws.example/"))
        for _ in 0..<100 where view.isLoading || view.url == nil { try await Task.sleep(for: .milliseconds(50)) }
        return view
    }

    private func text(_ view: WKWebView) async throws -> String {
        try await view.callAsyncJavaScript("return document.body.textContent", contentWorld: .page) as? String ?? ""
    }

    func testATextsLanguageIsTold() {
        XCTAssertEqual(PageTranslation.language(of: "Het kabinet wil dat gemeenten volgend jaar meer woningen bouwen, maar volgens de Tweede Kamer is dat niet haalbaar."), "nl")
        XCTAssertEqual(PageTranslation.language(of: "The government wants towns to build more homes next year, but parliament says that is out of reach."), "en")
        XCTAssertNil(PageTranslation.language(of: "1234"))
    }

    func testAPagesTextIsReadSetAndPutBack() async throws {
        let view = try await loaded()
        let translation = PageTranslation()
        let before = try await text(view)

        let read: [PageTranslation.Block]? = await PageTranslation.call("collect()", [:], in: view)
        let blocks = try XCTUnwrap(read)
        XCTAssertEqual(blocks.map { $0.parts.map(\.text) },
                       [["Nieuws van vandaag"], ["Een spoorweg is een ", "verkeersweg", " voor treinen."]],
                       "the blocks near the screen, without code, names kept as they are or hidden text")
        let again: [PageTranslation.Block]? = await PageTranslation.call("collect()", [:], in: view)
        XCTAssertEqual(again?.count, 0, "a block is read once")

        let parts = blocks.flatMap(\.parts)
        await translation.apply(Dictionary(uniqueKeysWithValues: zip(parts.map(\.id), ["News", "A railway is a", "road", "for trains."])), in: view)
        let set = try await view.callAsyncJavaScript("return p.textContent", contentWorld: .page) as? String
        XCTAssertEqual(set, "A railway is a road for trains.", "the room around a link stays")
        let hit = try await view.callAsyncJavaScript("p.querySelector('a').click(); return window.hit", contentWorld: .page) as? Int
        XCTAssertEqual(hit, 1, "the link still works")
        let settled: [PageTranslation.Block]? = await PageTranslation.call("collect()", [:], in: view)
        XCTAssertEqual(settled?.count, 0, "a translation isn't translated again")

        await translation.stop("tab", in: view)
        let after = try await text(view)
        XCTAssertEqual(after, before, "the page's own text is back")
    }

    /// The words between two links go between them, wherever the sentence
    /// moved them, and links in another order are refused.
    func testATranslatedSentenceGoesBackIntoItsPieces() throws {
        guard #available(iOS 26.4, *) else { throw XCTSkip("the framework carries links from iOS 26.4") }
        func part(_ id: Int, _ inner: Bool) -> PageTranslation.Block.Part { .init(id: id, text: "", inner: inner) }
        func text(_ runs: [(String, Int?)]) -> AttributedString {
            runs.reduce(into: AttributedString()) { whole, run in
                var piece = AttributedString(run.0)
                if let id = run.1 { piece.link = URL(string: "https://part.invalid/\(id)") }
                whole += piece
            }
        }
        let block = PageTranslation.Block(parts: [part(1, false), part(2, true), part(3, false), part(4, true), part(5, false)])
        let moved = text([("The ", nil), ("minister ", 2), ("spoke with the unions ", nil), ("in The Hague ", 4), ("yesterday.", nil)])
        XCTAssertEqual(PageTranslation.pieces(of: moved, for: block),
                       [1: "The ", 2: "minister ", 3: "spoke with the unions ", 4: "in The Hague ", 5: "yesterday."])
        XCTAssertNil(PageTranslation.pieces(of: text([("In The Hague ", 4), ("the minister", 2)]), for: block))
        let bare = PageTranslation.Block(parts: [part(1, true), part(2, true)])
        XCTAssertEqual(PageTranslation.pieces(of: text([("Read ", nil), ("this", 1), (" or ", nil), ("that", 2), (".", nil)]), for: bare),
                       [1: "Read this", 2: " or that."], "words with no piece of their own join a link")
    }

    func testTextIsReadAsThePageScrollsToItOrChangesIt() async throws {
        let view = try await loaded()
        let _: [PageTranslation.Block]? = await PageTranslation.call("collect()", [:], in: view)
        _ = try await view.callAsyncJavaScript("scrollTo(0, 9000); document.querySelector('h1').textContent = 'Net binnen'; return 1", contentWorld: .page)
        let far: [PageTranslation.Block]? = await PageTranslation.call("collect()", [:], in: view)
        XCTAssertEqual(far?.map { $0.parts.map(\.text) }, [["Ver naar beneden staat nog een zin."]])
        _ = try await view.callAsyncJavaScript("scrollTo(0, 0); return 1", contentWorld: .page)
        let changed: [PageTranslation.Block]? = await PageTranslation.call("collect()", [:], in: view)
        XCTAssertEqual(changed?.map { $0.parts.map(\.text) }, [["Net binnen"]])
    }
}
