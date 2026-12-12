// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// A Satellite Feed read on the iPhone as the desktop reads it: the same
/// requests, the same items from the same answers, and the same tabs filed
/// (`test_sval_feeds.js`).
final class SatelliteFeedsTests: XCTestCase {
    private static let rss = """
    <?xml version="1.0"?>
    <rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/"><channel>
      <title>Night Notes</title><link>https://notes.example/</link>
      <item><title>Older &lt;b&gt;post&lt;/b&gt;</title><link>https://notes.example/1</link>
        <guid>n1</guid><pubDate>Mon, 07 Dec 2026 10:00:00 GMT</pubDate><dc:creator>Ann</dc:creator></item>
      <item><title>Newer post</title><link>https://notes.example/2</link>
        <guid>n2</guid><pubDate>Tue, 08 Dec 2026 10:00:00 GMT</pubDate></item>
      <item><title>Not a page</title><link>javascript:alert(1)</link><guid>n3</guid></item>
    </channel></rss>
    """

    private static let atom = """
    <?xml version="1.0"?>
    <feed xmlns="http://www.w3.org/2005/Atom"><title>Log</title>
      <entry><id>tag:a,1</id><title>First</title>
        <link rel="self" href="https://log.example/self"/>
        <link href="https://log.example/1"/>
        <updated>2026-12-01T00:00:00Z</updated><author><name>Bo</name></author></entry>
    </feed>
    """

    private static let rdf = """
    <?xml version="1.0"?>
    <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"
      xmlns="http://purl.org/rss/1.0/" xmlns:dc="http://purl.org/dc/elements/1.1/">
      <channel rdf:about="https://old.example/"><title>Old</title></channel>
      <item rdf:about="https://old.example/a"><title>A</title><link>https://old.example/a</link>
        <dc:date>2026-11-01T00:00:00Z</dc:date></item>
    </rdf:RDF>
    """

    private func items(_ service: String, _ text: String, status: Int = 200) -> [FeedServices.Item] {
        (try? FeedServices.items(service: service, status: status, body: Data(text.utf8)).get()) ?? []
    }

    func testRSSItemsComeNewestFirstAsText() {
        XCTAssertEqual(items("rss", Self.rss).map { [$0.key, $0.title, $0.detail] },
                       [["n2", "Newer post", ""], ["n1", "Older <b>post</b>", "Ann"]],
                       "the newer post leads, markup in a title stays text, and a javascript: link gets no item")
        XCTAssertEqual(FeedServices.rssSite(Data(Self.rss.utf8)), "https://notes.example/")
    }

    func testAtomAndRDFFeedsAreRead() {
        XCTAssertEqual(items("rss", Self.atom).map { [$0.key, $0.url, $0.detail] },
                       [["tag:a,1", "https://log.example/1", "Bo"]], "an Atom entry's own page, not its self link")
        XCTAssertEqual(items("rss", Self.rdf).map { [$0.key, $0.title] }, [["https://old.example/a", "A"]])
    }

    func testAnAnswerWithNoItemsToShowSaysWhy() {
        XCTAssertEqual(FeedServices.items(service: "github", status: 401, body: Data()),
                       .failure(.init(.signedOut)))
        XCTAssertEqual(FeedServices.items(service: "github", status: 500, body: Data()),
                       .failure(.init(.serviceError)))
        XCTAssertEqual(FeedServices.items(service: "rss", status: 200, body: Data("not xml".utf8)),
                       .failure(.init(.serviceError)))
    }

    func testAFeedKeepsAtMostItsLimit() {
        let entries = (0..<40).map {
            "<item><title>P\($0)</title><link>https://p.example/\($0)</link><guid>g\($0)</guid></item>"
        }.joined()
        let feed = "<?xml version=\"1.0\"?><rss version=\"2.0\"><channel>\(entries)</channel></rss>"
        XCTAssertEqual(items("rss", feed).count, FeedServices.itemLimit)
    }

    func testServiceItemsNameTheirRepository() {
        let github = #"{"items":[{"node_id":"I_1","html_url":"https://github.com/a/b/pull/7","title":"Fix","number":7,"repository_url":"https://api.github.com/repos/a/b","user":{"login":"mo"},"updated_at":"2026-12-01T00:00:00Z"}]}"#
        XCTAssertEqual(items("github", github).map(\.detail), ["a/b #7 by mo"])
        let forgejo = #"[{"id":9,"html_url":"https://git.example/a/b/issues/3","title":"Bug","number":3,"repository":{"full_name":"a/b"},"user":{"login":"lu"},"updated_at":"2026-12-01T00:00:00Z"}]"#
        XCTAssertEqual(items("forgejo", forgejo).map { [$0.key, $0.detail] }, [["9", "a/b #3 by lu"]])
        let gitlab = #"[{"id":4,"web_url":"https://gitlab.com/a/b/-/merge_requests/2","title":"MR","references":{"full":"a/b!2"},"author":{"username":"ki"},"updated_at":"2026-12-01T00:00:00Z"}]"#
        XCTAssertEqual(items("gitlab", gitlab).map(\.detail), ["a/b!2 by ki"])
    }

    func testEachServiceAsksItsDocumentedAPI() throws {
        let github = try XCTUnwrap(FeedServices.request(
            for: .init(service: "github", host: "github.com", query: "is:pr is:open review-requested:@me", everyMinutes: 30, hideRead: false),
            secret: "t"))
        XCTAssertEqual(github.url.host(), "api.github.com")
        XCTAssertEqual(github.headers["Authorization"], "Bearer t")
        let forgejo = try XCTUnwrap(FeedServices.request(
            for: .init(service: "forgejo", host: "git.example", query: "type=pulls&review_requested=true&evil=1", everyMinutes: 30, hideRead: false),
            secret: "t"))
        XCTAssertEqual(forgejo.url.path(), "/api/v1/repos/issues/search")
        XCTAssertFalse(forgejo.url.absoluteString.contains("evil"), "a parameter Forgejo's search doesn't take is dropped")
        XCTAssertEqual(forgejo.headers["Authorization"], "token t")
        let gitlab = try XCTUnwrap(FeedServices.request(
            for: .init(service: "gitlab", host: "gitlab.com", query: "type=issues&scope=assigned_to_me", everyMinutes: 30, hideRead: false),
            secret: nil))
        XCTAssertEqual(gitlab.url.path(), "/api/v4/issues")
        XCTAssertNil(FeedServices.request(
            for: .init(service: "forgejo", host: "evil.example/x?", query: "", everyMinutes: 30, hideRead: false), secret: "t"),
            "a host is a server's name alone")
    }

    func testAPasswordNeverGoesOverPlainHTTP() throws {
        let http = try XCTUnwrap(FeedServices.request(
            for: .init(service: "rss", host: "x.example", query: "http://x.example/feed", everyMinutes: 30, hideRead: false), secret: "c2VjcmV0"))
        XCTAssertNil(http.headers["Authorization"])
        let https = try XCTUnwrap(FeedServices.request(
            for: .init(service: "rss", host: "x.example", query: "https://x.example/feed", everyMinutes: 30, hideRead: false), secret: "c2VjcmV0"))
        XCTAssertEqual(https.headers["Authorization"], "Basic c2VjcmV0")
    }

    func testAServiceThatAsksForAPauseGetsIt() {
        let now = Date(timeIntervalSince1970: 1_000)
        XCTAssertEqual(FeedServices.pause(status: 503, headers: ["Retry-After": "120"], now: now), 120)
        XCTAssertEqual(FeedServices.pause(status: 403, headers: ["X-RateLimit-Remaining": "0", "X-RateLimit-Reset": "1060"], now: now), 60)
        XCTAssertNil(FeedServices.pause(status: 200, headers: [:], now: now))
    }

    // MARK: - Filing

    private let two = [
        FeedServices.Item(key: "a", url: "https://x.example/a", title: "A", detail: "", updated: nil),
        FeedServices.Item(key: "b", url: "https://x.example/b", title: "B", detail: "", updated: nil),
    ]

    private func ids() -> () -> String {
        var next = 0
        return { next += 1; return "new\(next)" }
    }

    func testItemsAreLocalTabsInTheServicesOrder() {
        let place = FeedPlace(feed: "f", parent: "ws", children: [], next: nil)
        let result = FeedFiling.reconcile(place, items: two, record: FeedRecord(), newId: ids())
        XCTAssertEqual(result.ops.compactMap { $0["kind"] as? String }, ["addTab", "addTab"])
        XCTAssertEqual(result.ops.compactMap { $0["local"] as? Bool }, [true, true])
        XCTAssertEqual(result.ops[1]["before"] as? String, "new1", "each new tab goes after the one before it")
        XCTAssertEqual(result.items["a"]?.node, "new1")
    }

    func testAClosedItemStaysDismissedWhileListed() {
        var record = FeedRecord()
        record.items = ["a": .init(node: "t1", detail: "", title: "A", url: "https://x.example/a"),
                        "b": .init(node: "t2", detail: "", title: "B", url: "https://x.example/b")]
        let place = FeedPlace(feed: "f", parent: "ws",
                              children: [.init(id: "t2", isTab: true, local: true, icon: nil, url: "https://x.example/b")], next: nil)
        let result = FeedFiling.reconcile(place, items: two, record: record, newId: ids())
        XCTAssertEqual(result.dismissed, ["a"])
        XCTAssertNil(result.items["a"])
        XCTAssertTrue(result.ops.isEmpty, "the item left standing needs no write")
    }

    func testWhatAnOlderBuildPutInAFeedMovesOut() {
        let place = FeedPlace(feed: "f", parent: "ws",
                              children: [.init(id: "mine", isTab: true, local: false, icon: nil, url: "https://m.example/"),
                                         .init(id: "kept", isTab: false, local: false, icon: nil, url: nil)],
                              next: "after")
        let result = FeedFiling.reconcile(place, items: [], record: FeedRecord(), newId: ids())
        XCTAssertEqual(result.ops.map { $0["kind"] as? String }, ["moveNode", "moveNode"], "nothing the user put there is removed")
        XCTAssertEqual(result.ops.map { $0["before"] as? String }, ["f", "mine"], "each goes just after the feed, in its order")
        XCTAssertEqual(result.ops.map { $0["newParent"] as? String }, ["ws", "ws"])
    }

    // MARK: - What stays with its server and its device

    func testARedirectToAnotherHostCarriesNoCookie() throws {
        var original = URLRequest(url: URL(string: "https://feeds.example/feed.xml")!)
        original.setValue("session=1", forHTTPHeaderField: "Cookie")
        var away = URLRequest(url: URL(string: "https://elsewhere.example/feed.xml")!)
        away.setValue("session=1", forHTTPHeaderField: "Cookie")
        let followed = try XCTUnwrap(SatelliteFeeds.redirect(away, from: original))
        XCTAssertNil(followed.value(forHTTPHeaderField: "Cookie"), "another host gets none of the Workspace's cookies")

        var plain = URLRequest(url: URL(string: "http://feeds.example/feed.xml")!)
        plain.setValue("session=1", forHTTPHeaderField: "Cookie")
        XCTAssertNil(try XCTUnwrap(SatelliteFeeds.redirect(plain, from: original)).value(forHTTPHeaderField: "Cookie"),
                     "nor does another scheme")

        var home = URLRequest(url: URL(string: "https://feeds.example/new.xml")!)
        home.setValue("session=1", forHTTPHeaderField: "Cookie")
        XCTAssertEqual(try XCTUnwrap(SatelliteFeeds.redirect(home, from: original)).value(forHTTPHeaderField: "Cookie"),
                       "session=1", "the same server keeps them")

        original.setValue("Bearer t", forHTTPHeaderField: "Authorization")
        XCTAssertNil(SatelliteFeeds.redirect(home, from: original), "a request with a token follows no redirect")
    }

    func testASignInIsKeptOnlyForTheServerTheSheetOpenedFor() {
        XCTAssertTrue(SatelliteFeeds.keeps(openedFor: "https://git.example", now: "https://git.example"))
        XCTAssertFalse(SatelliteFeeds.keeps(openedFor: "https://git.example", now: "https://other.example"),
                       "a sync named another server while the sheet was open")
        XCTAssertFalse(SatelliteFeeds.keeps(openedFor: nil, now: "https://git.example"))
    }

    func testTheRecordsStayOutOfTheBackup() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appending(path: "feeds.json")
        try SatelliteFeeds.write(["f": FeedRecord()], to: file)
        XCTAssertEqual(try folder.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
        XCTAssertEqual(try JSONDecoder().decode([String: FeedRecord].self, from: Data(contentsOf: file)), ["f": FeedRecord()])
    }

    // MARK: - The status line

    func testTheStatusLineSaysWhenTheFeedUpdated() {
        let now = Date(timeIntervalSince1970: 100_000)
        XCTAssertEqual(FeedLine.updated(now.addingTimeInterval(-30), now: now), "Updated less than a minute ago.")
        XCTAssertTrue(FeedLine.updated(now.addingTimeInterval(-40 * 60), now: now).hasPrefix("Updated "))
    }
}

/// What reading, Mark as Unread, Show Hidden Items and Go to Original Page
/// do to a feed's record on the phone, as on the desktop (feeds spec §1.3).
final class FeedReadingTests: XCTestCase {
    private let record: FeedRecord = {
        var record = FeedRecord()
        record.items = ["a": .init(node: "t1", detail: "", title: "A", url: "https://x.example/a"),
                        "b": .init(node: "t2", detail: "", title: "B", url: "https://x.example/b")]
        record.opened = ["a"]
        return record
    }()

    private func source(_ service: String, hideRead: Bool) -> FeedServices.Source {
        FeedServices.Source(service: service, host: "", query: "https://x.example/feed", everyMinutes: 30, hideRead: hideRead)
    }

    func testOnlyAnRSSFeedThatHidesReadPostsLosesThem() {
        XCTAssertTrue(SatelliteFeeds.hidesRead(source("rss", hideRead: true), record: record))
        XCTAssertFalse(SatelliteFeeds.hidesRead(source("rss", hideRead: false), record: record))
        XCTAssertFalse(SatelliteFeeds.hidesRead(source("github", hideRead: true), record: record),
                       "an item on a git server is work, which leaves when it is done")
        var showing = record
        showing.showHidden = true
        XCTAssertFalse(SatelliteFeeds.hidesRead(source("rss", hideRead: true), record: showing),
                       "Show Hidden Items keeps read posts in the feed")
    }

    func testAReadPostIsDismissedWhileListed() throws {
        let left = try XCTUnwrap(SatelliteFeeds.dismissing("t1", in: record))
        XCTAssertEqual(left.dismissed, ["a"])
        XCTAssertEqual(SatelliteFeeds.dismissing("t1", in: left), left, "leaving twice dismisses once")
        XCTAssertNil(SatelliteFeeds.dismissing("other", in: record))
        let place = FeedPlace(feed: "f", parent: "ws",
                              children: [.init(id: "t2", isTab: true, local: true, icon: nil, url: "https://x.example/b")], next: nil)
        let items = [FeedServices.Item(key: "a", url: "https://x.example/a", title: "A", detail: "", updated: nil),
                     FeedServices.Item(key: "b", url: "https://x.example/b", title: "B", detail: "", updated: nil)]
        var next = 0
        let hidden = FeedFiling.reconcile(place, items: items, record: left) { next += 1; return "n\(next)" }
        XCTAssertNil(hidden.items["a"], "the read post stays out of the feed")
        let shown = FeedFiling.reconcile(place, items: items, record: left, showHidden: true) { next += 1; return "n\(next)" }
        XCTAssertNotNil(shown.items["a"], "Show Hidden Items files it again")
    }

    func testMarkAsUnreadBringsAPostBack() throws {
        var hid = try XCTUnwrap(SatelliteFeeds.dismissing("t1", in: record))
        hid = try XCTUnwrap(SatelliteFeeds.unread("t1", in: hid))
        XCTAssertEqual(hid.opened, [], "its dot comes back")
        XCTAssertEqual(hid.dismissed, [], "a hidden post comes back into the feed")
    }

    func testGoToOriginalPageShowsOnlyOffThePostsPage() {
        XCTAssertNil(SatelliteFeeds.originalPage(of: "t1", in: record, at: "https://x.example/a"))
        XCTAssertEqual(SatelliteFeeds.originalPage(of: "t1", in: record, at: "https://x.example/home"),
                       URL(string: "https://x.example/a"))
    }

    func testARecordWrittenBeforeShowHiddenItemsStillReads() throws {
        let old = #"{"items":{},"dismissed":[],"opened":[]}"#
        let read = try JSONDecoder().decode(FeedRecord.self, from: Data(old.utf8))
        XCTAssertNil(read.showHidden)
    }
}

/// A post whose page was let go on another page wakes at its own (feeds
/// spec §1.3).
final class FeedSleepTests: XCTestCase {
    func testASleptPostWakesAtItsOwnPage() throws {
        var record = FeedRecord()
        record.items = ["a": .init(node: "t1", detail: "", title: "A", url: "https://x.example/a")]
        let original = try XCTUnwrap(SatelliteFeeds.originalPage(of: "t1", in: record, at: "https://x.example/home"),
                                     "a post let go on another page has its own to go back to")
        let op = Browser.originalPageOp("t1", name: "A", url: original)
        XCTAssertEqual(op["kind"] as? String, "setContent")
        XCTAssertEqual(op["url"] as? String, "https://x.example/a")
        XCTAssertEqual(op["local"] as? Bool, true, "the post stays on this device")
        XCTAssertNil(SatelliteFeeds.originalPage(of: "t1", in: record, at: "https://x.example/a"),
                     "a post let go on its own page wakes there anyway")
    }
}
