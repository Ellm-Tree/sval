// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Compression
import WebKit
import XCTest
@testable import Sval

/// Markup Notes on the iPhone (markup spec §8.1): a link's notes read as
/// the desktop reads them, the page a page's notes belong to, keeping and
/// deleting them, and finding them on the page.
@MainActor
final class MarkupTests: XCTestCase {
    static let page = "https://example.com/article"

    /// A link's notes, packed as the desktop packs them. The desktop's
    /// `test_sval_markup_share.js` reads the same link
    /// (`PHONE_SAMPLE`).
    static let sample =
        "jZKxTsMwFEV_xXoTSLaUpG4TMYAQCyNSBwbLg0ldEmGSKHEF2foh8HP9EvxcPzXdOMPVvYPj-56jcq4U5AkRRaJUFAngGYeX3pmRbT_mL-Prxo7AS94dnNNcQZEQUSRKRZEAnnN4cuawsxAPcqjPSWssskqIKBKlokhgkbzcrLMI2TxYFRqOxtuJ7a1zbGrMOLgZ4h3t58R8YzwLkbVd8KFBUWoO2_4w1vYBq6m84EJmsYpMiItU5Ag8k-4vLlXQwrMdLWs9ayfsSztaJ0QUiVJRJBbzrbIrC6Ex_18xjfuETUJEkSgVRWIxg7xch1aFt3rrdzO7Z8Nd5xvR74WfB3tT3IYlno4_j51x8-QnZr8HW_vT8Rc0ljzPy1XsUCZEFIlSUSQWI6-zK3v-R16b3lk2mHe7_LjWfw"

    static let note = "33333333-3333-4333-8333-333333333333"
    static let reply = "44444444-4444-4444-8444-444444444444"
    static let answer = "55555555-5555-4555-8555-555555555555"
    static let element = "66666666-6666-4666-8666-666666666666"
    static let onPage = "77777777-7777-4777-8777-777777777777"

    // MARK: - Links

    func testALinksNotesReadAsTheDesktopReadsThem() throws {
        let notes = try MarkupLink.notes(Self.sample, page: Self.page)
        XCTAssertEqual(notes.map(\.id), [Self.note, Self.element, Self.onPage])
        let text = notes[0]
        XCTAssertEqual(text.text, "Source?")
        XCTAssertEqual(text.todo, Markup.done, "the latest reply's state wins")
        XCTAssertEqual(text.author, "Polar Skywatcher")
        XCTAssertEqual(text.offset, CGPoint(x: 12, y: -40))
        XCTAssertTrue(text.fromLink)
        XCTAssertTrue(text.shared)
        XCTAssertFalse(text.own)
        let selector = try XCTUnwrap(text.selectors.first)
        XCTAssertEqual(selector["exact"] as? String, "rates fell sharply")
        XCTAssertEqual(selector["prefix"] as? String, "claims that ")
        XCTAssertEqual(text.selectors.last?["end"] as? Int64, 45)
        XCTAssertEqual((text.record["target"] as? [String: Any])?["source"] as? String, Self.page)
        XCTAssertEqual(text.replies.map(\.id), [Self.reply, Self.answer])
        XCTAssertEqual(text.replies[0].record["target"] as? String, "urn:uuid:\(Self.note)")
        XCTAssertEqual(text.replies[1].record["target"] as? String, "urn:uuid:\(Self.reply)")
        XCTAssertEqual(text.replies[1].status, Markup.done)
        let element = notes[1]
        XCTAssertNil(element.app, "a link's note shows no app's mark")
        XCTAssertEqual((element.record["creator"] as? [String: Any])?["sval:app"] as? String, "claude")
        XCTAssertEqual(element.excerpt, "“Analysts expect”")
        XCTAssertEqual(element.section, .highlight)
        XCTAssertEqual(notes[2].selectors.count, 0)
        XCTAssertEqual(notes[2].excerpt, "Whole page")
    }

    func testALinkTakesItsNotesOutOfItsAddress() throws {
        let url = try XCTUnwrap(URL(string: "\(Self.page)#top:~:text=rates%20fell&sval=\(Self.sample)"))
        let split = try XCTUnwrap(MarkupLink.split(url))
        XCTAssertEqual(split.address.absoluteString, "\(Self.page)#top", "the text directives go with the notes")
        XCTAssertEqual(split.packed, Self.sample)
        let bare = try XCTUnwrap(URL(string: "\(Self.page)#:~:sval=\(Self.sample)"))
        XCTAssertEqual(MarkupLink.split(bare)?.address.absoluteString, Self.page)
        XCTAssertNil(MarkupLink.split(try XCTUnwrap(URL(string: "\(Self.page)#:~:text=rates"))))
        XCTAssertNil(MarkupLink.split(try XCTUnwrap(URL(string: "sval-other://x#:~:sval=\(Self.sample)"))),
                     "only a web page's link carries notes")
    }

    func testAMalformedLinkIsRefusedWhole() throws {
        XCTAssertThrowsError(try MarkupLink.notes("", page: Self.page))
        XCTAssertThrowsError(try MarkupLink.notes("not base64!", page: Self.page))
        // A note's id given twice.
        let twice: [Any] = [1, [["11111111-1111-4111-8111-111111111111", 0, "", NSNull(), NSNull()]],
                            [[Self.note, 0, 1, 1, NSNull(), "a", 0, NSNull(), []],
                             [Self.note, 0, 1, 1, NSNull(), "b", 0, NSNull(), []]]]
        XCTAssertThrowsError(try MarkupLink.checked(twice))
        // A person can't name an app.
        let app: [Any] = [1, [["11111111-1111-4111-8111-111111111111", 0, "", NSNull(), "claude"]], []]
        XCTAssertThrowsError(try MarkupLink.checked(app))
        // A highlight of nothing on the page.
        let empty: [Any] = [1, [["11111111-1111-4111-8111-111111111111", 0, "", NSNull(), NSNull()]],
                            [[Self.note, 0, 1, 1, NSNull(), "", 0, NSNull(), []]]]
        XCTAssertThrowsError(try MarkupLink.checked(empty))
        // `true` where a number goes.
        let flag: [Any] = [1, [["11111111-1111-4111-8111-111111111111", true, "", NSNull(), NSNull()]], []]
        XCTAssertThrowsError(try MarkupLink.checked(flag))
    }

    func testInflatingStopsAtItsLimit() throws {
        // A megabyte of one character, deflated raw.
        let big = Data(repeating: UInt8(ascii: "x"), count: 1024 * 1024)
        let deflated = try XCTUnwrap(Self.deflate(big))
        XCTAssertLessThan(deflated.count, 4000)
        XCTAssertThrowsError(try MarkupLink.inflate(deflated))
        XCTAssertEqual(try MarkupLink.inflate(try XCTUnwrap(Self.deflate(Data("[1,[],[]]".utf8)))),
                       Data("[1,[],[]]".utf8))
    }

    private static func deflate(_ data: Data) -> Data? {
        let capacity = data.count + 1024
        var out = Data(count: capacity)
        let written = out.withUnsafeMutableBytes { dst in
            data.withUnsafeBytes { src in
                compression_encode_buffer(dst.bindMemory(to: UInt8.self).baseAddress!, capacity,
                                          src.bindMemory(to: UInt8.self).baseAddress!, data.count, nil, COMPRESSION_ZLIB)
            }
        }
        return written == 0 ? nil : out.prefix(written)
    }

    // MARK: - Sharing

    func testAPhonesLinkReadsBackAsItsNotes() throws {
        let notes = try MarkupLink.notes(Self.sample, page: Self.page)
        let packed = try XCTUnwrap(MarkupLink.pack(notes))
        XCTAssertTrue(packed.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }, "a link's characters only")
        let back = try MarkupLink.notes(packed, page: Self.page)
        XCTAssertEqual(back.map(\.id), notes.map(\.id))
        XCTAssertEqual(back.map(\.text), notes.map(\.text))
        XCTAssertEqual(back[0].replies.map(\.id), notes[0].replies.map(\.id))
        XCTAssertEqual(back[0].replies[1].record["target"] as? String, "urn:uuid:\(Self.reply)")
        XCTAssertEqual(back[0].offset, notes[0].offset)
        XCTAssertEqual(back[0].created, notes[0].created)
        XCTAssertEqual(back[1].excerpt, notes[1].excerpt)
    }

    func testALinkPointsAtEachNotesText() throws {
        let notes = try MarkupLink.notes(Self.sample, page: Self.page)
        XCTAssertEqual(MarkupLink.textDirectives(notes), ["text=rates%20fell%20sharply"])
        XCTAssertEqual(MarkupLink.directiveText("well-known, & so"), "well%2Dknown%2C%20%26%20so")
        let link = MarkupLink.shareLink(Self.page, directives: ["text=a"], packed: "xyz")
        XCTAssertEqual(link, "\(Self.page)#:~:text=a&sval=xyz")
        XCTAssertEqual(MarkupLink.shareLink("\(Self.page)#top", directives: [], packed: "xyz"),
                       "\(Self.page)#top:~:sval=xyz")
    }

    func testALongQuoteIsPointedAtByItsEnds() {
        let quote = "one two three four five six seven eight nine ten eleven twelve thirteen"
        let note = Markup.Note(id: "n", record: ["target": ["selector": [["type": "TextQuoteSelector", "exact": quote]]]],
                               stored: [:], offset: nil, todo: nil, own: true, fromLink: false, replies: [])
        XCTAssertEqual(MarkupLink.textDirectives([note]),
                       ["text=one%20two%20three%20four%20five,nine%20ten%20eleven%20twelve%20thirteen"])
    }

    func testAFileOfNotesIsNamedForItsPage() {
        XCTAssertEqual(MarkupLink.fileName("Bamboo - Wikipedia"), "Bamboo - Wikipedia - Markup Notes.sval")
        XCTAssertEqual(MarkupLink.fileName("a/b: c?"), "a b  c - Markup Notes.sval")
        XCTAssertEqual(MarkupLink.fileName(""), "Markup Notes.sval")
    }

    func testAFileHoldsEveryNoteAndReply() throws {
        let notes = try MarkupLink.notes(Self.sample, page: Self.page)
        let file = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(MarkupLink.shareFile(notes).utf8)) as? [String: Any])
        XCTAssertEqual(file["type"] as? String, "AnnotationCollection")
        let items = try XCTUnwrap((file["first"] as? [String: Any])?["items"] as? [[String: Any]])
        XCTAssertEqual(items.count, 5)
        XCTAssertEqual(file["total"] as? Int, 5)
        XCTAssertEqual(((items[0]["sval:offset"]) as? [String: Any])?["x"] as? Double, 12)
    }

    func testAReplyIsTheUsersAnswerToItsNote() throws {
        let creator: [String: Any] = ["id": "urn:uuid:11111111-1111-4111-8111-111111111111", "type": "Person"]
        let ops = Markup.reply(to: Self.note, text: " Done it\u{202E} ", status: Markup.done, page: Self.page,
                               creator: creator, at: Date(timeIntervalSince1970: 1_765_000_000))
        let op = try XCTUnwrap(ops.first)
        XCTAssertEqual(op["kind"] as? String, "addMarkupNote")
        XCTAssertEqual(op["parent"] as? String, Self.note)
        let record = try XCTUnwrap(JSONSerialization.jsonObject(with: Data((op["annotationJson"] as! String).utf8))
            as? [String: Any])
        XCTAssertEqual(record["motivation"] as? String, "replying")
        XCTAssertEqual(record["target"] as? String, "urn:uuid:\(Self.note)")
        XCTAssertEqual((record["body"] as? [String: Any])?["value"] as? String, " Done it ", "plain text")
        XCTAssertEqual(record["sval:status"] as? String, Markup.done)
        XCTAssertEqual(record["created"] as? String, "2025-12-06T05:46:40.000Z")
        XCTAssertTrue(Markup.reply(to: Self.note, page: Self.page, creator: creator).isEmpty, "a reply says something")
    }

    // MARK: - The page

    func testAPagesNotesAreKeptUnderItsAddressWithoutItsDirective() throws {
        let url = try XCTUnwrap(URL(string: "https://user:pw@example.com/a?b=1#part:~:text=x"))
        XCTAssertEqual(Markup.page(of: url, fragmentNamesElement: false), "https://example.com/a?b=1#part")
        XCTAssertEqual(Markup.page(of: url, fragmentNamesElement: true), "https://example.com/a?b=1")
        XCTAssertEqual(Markup.page(of: try XCTUnwrap(URL(string: "https://example.com/a#")), fragmentNamesElement: false),
                       "https://example.com/a")
        XCTAssertNil(Markup.page(of: try XCTUnwrap(URL(string: "file:///tmp/a.html")), fragmentNamesElement: false))
    }

    func testAPageShowsTheNotesOfItsAddressWithoutItsExtraParameters() {
        let pages = ["https://example.com/a", "https://example.com/a?id=2", "https://example.com/b"]
        XCTAssertEqual(Markup.match("https://example.com/b", in: pages), "https://example.com/b")
        XCTAssertEqual(Markup.match("https://example.com/a?utm_source=x", in: pages), "https://example.com/a")
        XCTAssertEqual(Markup.match("https://example.com/a?id=2&utm_source=x", in: pages), "https://example.com/a?id=2",
                       "the noted address that keeps the most of the page's parameters")
        XCTAssertNil(Markup.match("https://example.com/a?id=3", in: ["https://example.com/a?id=2"]))
        XCTAssertNil(Markup.match("https://example.com/c?x=1", in: pages))
    }

    // MARK: - Changes

    /// A document holding the sample's notes as kept, and the user's author.
    private func kept() throws -> (SvalDocument, [Markup.Note]) {
        let document = SvalDocument()
        let shared = try MarkupLink.notes(Self.sample, page: Self.page)
        let ops = Markup.keeping(shared, into: [], page: Self.page)
        let json = try JSONSerialization.data(withJSONObject: ops)
        try document.applyBatch(opsJson: String(decoding: json, as: UTF8.self), deviceId: Data(repeating: 7, count: 16),
                                now: 1_765_000_000_000)
        let rows = Markup.rows(try document.markupJson(page: Self.page))
        return (document, Markup.notes(rows, author: "urn:uuid:11111111-1111-4111-8111-111111111111"))
    }

    func testKeepingALinksNotesStoresThemAsShared() throws {
        let (_, notes) = try kept()
        XCTAssertEqual(Set(notes.map(\.id)), [Self.note, Self.element, Self.onPage])
        let text = try XCTUnwrap(notes.first { $0.id == Self.note })
        XCTAssertTrue(text.shared)
        XCTAssertFalse(text.own, "a kept note is someone else's, whatever it claims")
        XCTAssertNil((text.record["target"] as? [String: Any])?["source"], "the page node holds the page")
        XCTAssertEqual(text.replies.map(\.id), [Self.reply, Self.answer])
        XCTAssertEqual(text.todo, Markup.done)
        XCTAssertEqual(text.offset, CGPoint(x: 12, y: -40))
    }

    func testKeepingAgainAddsNothingNew() throws {
        let (_, stored) = try kept()
        let shared = try MarkupLink.notes(Self.sample, page: Self.page)
        XCTAssertTrue(Markup.keeping(shared, into: stored, page: Self.page).isEmpty)
    }

    func testDeletingThePagesLastNoteRemovesThePage() throws {
        let (document, stored) = try kept()
        for (index, note) in stored.enumerated() {
            let left = Array(stored[index...])
            let ops = try Markup.removal(of: note.id, from: left, page: Self.page)
            XCTAssertEqual(ops.count, index == stored.count - 1 ? 2 : 1)
            let json = try JSONSerialization.data(withJSONObject: ops)
            try document.applyBatch(opsJson: String(decoding: json, as: UTF8.self),
                                    deviceId: Data(repeating: 7, count: 16), now: 1_765_000_001_000 + Double(index))
        }
        XCTAssertEqual(try document.markupPagesJson(), "[]")
    }

    // MARK: - Finding notes

    func testNotesAreFoundWhereThePageShowsThem() async throws {
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 390, height: 700))
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.frame = view.frame
        window.addSubview(view)
        window.isHidden = false
        defer { window.isHidden = true }
        let loaded = Loaded()
        view.navigationDelegate = loaded
        view.loadHTMLString("""
            <!doctype html><html><head><meta name="viewport" content="width=device-width"></head>
            <body style="margin: 0; height: 3000px">
            <p hidden>The report claims that rates fell sharply in the menu.</p>
            <p style="margin-top: 1200px">The report claims that rates fell sharply in the second half.</p>
            <p>Analysts expect the bank to hold.</p>
            </body></html>
            """, baseURL: URL(string: Self.page))
        try await loaded.wait()
        let notes: [[String: Any]] = [
            ["id": "text", "selectors": [["type": "TextQuoteSelector", "exact": "rates fell sharply",
                                          "prefix": "claims that ", "suffix": " in the"]]],
            ["id": "element", "selectors": [["type": "CssSelector", "value": "body > p:nth-of-type(3)"]]],
            ["id": "gone", "selectors": [["type": "TextQuoteSelector", "exact": "nowhere on the page"]]],
            ["id": "hidden", "selectors": [["type": "CssSelector", "value": "body > p:nth-of-type(1)"]]],
        ]
        let located = await MarkupScript.locate(notes, in: view)
        let found = try XCTUnwrap(located)
        let byId = Dictionary(found.notes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let text = try XCTUnwrap(byId["text"])
        XCTAssertNil(text.away)
        XCTAssertGreaterThan(try XCTUnwrap(text.rects.first)[1], 1100, "the shown occurrence wins over the hidden one")
        XCTAssertNil(byId["element"]?.away)
        XCTAssertEqual(byId["element"]?.rects.count, 1)
        XCTAssertEqual(byId["gone"]?.away, "lost")
        XCTAssertEqual(byId["hidden"]?.away, "hidden")
        XCTAssertEqual(found.width, 390)
    }
}
