// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Network
import UIKit
import XCTest
@testable import Sval

/// A tab another device wrote with its Back and Forward pages opens with
/// Back and Forward working, through the whole app: the model's launch, its
/// tree and a real `Browser` loading pages a server on this machine serves.
@MainActor
final class PageTrailTests: AppModelTestCase {
    private var server: LocalServer!

    override func setUp() async throws {
        try await super.setUp()
        server = try await LocalServer.start()
        let server = server!
        addTeardownBlock { server.stop() }
    }

    private func step(_ page: String) -> [String: Any] {
        ["url": server.url(page).absoluteString, "name": page]
    }

    /// The other device's tab at "here", with "one" and then "zero" behind
    /// it and "next" ahead, and the phone launched on it.
    private func launched() async throws -> (model: AppModel, tab: String) {
        let workspace = AppHarness.id()
        let tab = AppHarness.id()
        let here = server.url("here").absoluteString
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": "Here", "url": here, "id": tab],
            ["kind": "setContent", "id": tab, "name": "Here", "url": here,
             "back": [step("one"), step("zero")], "forward": [step("next")]],
        ])
        return (try await harness.launch(), tab)
    }

    private func at(_ model: AppModel, _ id: String) -> String? {
        model.browser.paneView(id)?.url?.lastPathComponent
    }

    /// Brings `id` to the front and waits for its page to be at `page`.
    private func show(_ model: AppModel, _ id: String, at page: String) async throws {
        model.browser.select(id)
        try await until(model, id, at: page)
    }

    private func until(_ model: AppModel, _ id: String, at page: String) async throws {
        try await harness.until(waiting(model, id, for: page), limit: .seconds(20)) {
            self.at(model, id) == page && model.browser.paneView(id)?.isLoading == false
        }
    }

    /// What a wait for `id`'s page at `page` saw, for its failure.
    private func waiting(_ model: AppModel, _ id: String, for page: String) -> String {
        let view = model.browser.paneView(id)
        let list = view?.backForwardList
        return "tab at \(page), at \(at(model, id) ?? "none"), loading \(view?.isLoading.description ?? "none"), "
            + "progress \(view?.estimatedProgress ?? -1), back \(list?.backList.count ?? -1), "
            + "forward \(list?.forwardList.count ?? -1), stepping \(model.browser.steppingBorrowed.contains(id)), "
            + "same view \(view === model.browser.pages[id]?.view), tree at \(model.row(id)?.url ?? "none")"
    }

    private func pages(_ steps: [TrailStep]) -> [String] {
        steps.compactMap { URL(string: $0.url)?.lastPathComponent }
    }

    func testBackAndForwardStepThroughTheNodesPages() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        XCTAssertTrue(model.browser.canGoBack, "Back has the node's pages")

        model.browser.goBack()
        try await until(model, tab, at: "one")
        model.browser.goBack()
        try await until(model, tab, at: "zero")
        XCTAssertFalse(model.browser.canGoBack, "nothing is older than the node's pages")
        XCTAssertEqual(model.browser.paneView(tab)?.backForwardList.backList.count, 0,
                       "each step took the place of the page's entry")
        try await harness.until("the tree follows back to zero", limit: .seconds(20)) {
            model.row(tab)?.url == self.server.url("zero").absoluteString
        }
        XCTAssertEqual(pages(model.row(tab)?.forward ?? []), ["one", "here", "next"])

        for page in ["one", "here", "next"] {
            model.browser.goForward()
            try await until(model, tab, at: page)
        }
        XCTAssertFalse(model.browser.canGoForward)
    }

    /// Another device wrote the trail, so a page the phone doesn't open, a
    /// script among them, is no step: Back skips it to the next page.
    func testBackSkipsAPageThePhoneDoesntOpen() async throws {
        let workspace = AppHarness.id()
        let tab = AppHarness.id()
        let here = server.url("here").absoluteString
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": "Here", "url": here, "id": tab],
            ["kind": "setContent", "id": tab, "name": "Here", "url": here,
             "back": [["url": "javascript:document.title='ran'", "name": "Script"], step("one")]],
        ])
        let model = try await harness.launch()
        try await show(model, tab, at: "here")
        model.browser.goBack()
        try await until(model, tab, at: "one")
        XCTAssertFalse(model.browser.canGoBack, "the script was no page to go back to")
        XCTAssertEqual(model.browser.paneView(tab)?.title, "one")
    }

    /// A page deleted from history leaves every tab's Back and Forward
    /// pages, as it leaves every device's history.
    func testAPageDeletedFromHistoryLeavesTheTabsPages() async throws {
        let (model, tab) = try await launched()
        await model.deleteFromHistory(server.url("one").absoluteString)
        try await harness.until("the tab's pages lose one", limit: .seconds(20)) {
            self.pages(model.row(tab)?.back ?? []) == ["zero"]
        }
        XCTAssertEqual(pages(model.row(tab)?.forward ?? []), ["next"])
    }

    /// A page deleted from history leaves the tab's own history too: WebKit
    /// takes no entry out of its list, so the tab's page is made afresh at
    /// the page it shows, and Back steps through its node's pages.
    func testAPageDeletedFromHistoryLeavesTheTabsOwnHistory() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        let other = server.url("other")
        await model.browser.open(other, side: .shared)
        try await until(model, tab, at: "other")
        try await harness.until("the tree follows to other", limit: .seconds(20)) {
            model.row(tab)?.url == other.absoluteString
        }
        let page = try XCTUnwrap(model.browser.pages[tab])
        XCTAssertEqual(page.view.backForwardList.backList.count, 1, "WebKit's list holds here")

        let here = server.url("here").absoluteString
        await model.deleteFromHistory(here)
        XCTAssertFalse(model.browser.pages[tab] === page, "the tab's page was made afresh")
        try await until(model, tab, at: "other")
        XCTAssertEqual(model.browser.paneView(tab)?.backForwardList.backList.count, 0,
                       "the new page has no list of its own")
        XCTAssertEqual(pages(model.browser.borrowed[tab]?.back ?? []), ["one", "zero"],
                       "it borrows the node's pages")
        XCTAssertTrue(model.browser.canGoBack)
        XCTAssertFalse(model.browser.offloaded.saved(tab)?.pages.contains(here) ?? false,
                       "no saved state holds the deleted page")
    }

    /// A tab whose page was let go loses the state it would come back
    /// from, when that state holds a deleted page, and keeps one that
    /// doesn't.
    func testAPageDeletedFromHistoryForgetsTheStateThatHoldsIt() async throws {
        let (model, tab) = try await launched()
        // A first launch whose pass brings the other device's Workspace
        // before it makes this device's own shows that Workspace for a
        // moment, and makes its tab's page then.
        model.browser.closePage(tab)
        XCTAssertFalse(model.browser.hasPage(tab), "the tab behind has no page")
        let here = server.url("here").absoluteString
        let two = server.url("two").absoluteString
        model.browser.keepOffloaded(tab, .init(state: Data([1]), address: here, pages: [two]))

        await model.deleteFromHistory(server.url("three").absoluteString)
        XCTAssertNotNil(model.browser.offloaded.saved(tab), "a state without the page stays")
        await model.deleteFromHistory(two)
        XCTAssertNil(model.browser.offloaded.saved(tab), "the state that held it went")
    }

    /// A recently closed tab that holds a deleted page is forgotten, as the
    /// desktop forgets its closed tabs, and its Undo reopens the tab with
    /// no history.
    func testAPageDeletedFromHistoryForgetsTheClosedTabsThatHoldIt() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        let other = server.url("other")
        await model.browser.open(other, side: .shared)
        try await until(model, tab, at: "other")
        let row = try XCTUnwrap(model.row(tab))
        let closed = await model.browser.close(row)
        let entry = try XCTUnwrap(closed)
        XCTAssertEqual(model.browser.recentlyClosed.map(\.id), [entry.id])
        let here = server.url("here").absoluteString
        XCTAssertEqual(entry.histories[tab]?.pages.contains(here), true, "the closed tab's history holds here")

        await model.deleteFromHistory(server.url("three").absoluteString)
        XCTAssertEqual(model.browser.recentlyClosed.map(\.id), [entry.id], "a closed tab without the page stays")
        await model.deleteFromHistory(here)
        XCTAssertTrue(model.browser.recentlyClosed.isEmpty, "the closed tab that held it went")
        XCTAssertNil(entry.histories[tab]?.state, "and the Undo's copy holds no history")
    }

    /// A closed tab loses the pages its page borrowed, so the tab reopened
    /// offers none of them in Back: a page deleted from history while the
    /// tab was closed is not among them.
    func testAClosedTabLosesItsBorrowedPages() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        XCTAssertEqual(pages(model.browser.borrowed[tab]?.back ?? []), ["one", "zero"])
        let row = try XCTUnwrap(model.row(tab))
        let closed = await model.browser.close(row)
        let entry = try XCTUnwrap(closed)
        XCTAssertNil(model.browser.borrowed[tab], "the closed tab's borrowed pages went")

        await model.deleteFromHistory(server.url("one").absoluteString)
        await model.browser.reopen(entry)
        try await until(model, tab, at: "here")
        XCTAssertNil(model.browser.borrowed[tab], "the tab reopened borrows nothing")
    }

    /// A closed split's pane that holds a deleted page loses its history,
    /// for the split's Undo too.
    func testAPageDeletedFromHistoryForgetsAClosedSplitsHistory() async throws {
        let (model, _) = try await launched()
        let workspace = try XCTUnwrap(model.browser.workspaceId)
        let one = server.url("one").absoluteString, two = server.url("two").absoluteString
        let split = AppHarness.id()
        let panes = [AppHarness.id(), AppHarness.id()]
        let made = await model.edit([
            ["kind": "addSplit", "parent": workspace, "name": "", "id": split],
            ["kind": "addTab", "parent": split, "name": "One", "url": one, "id": panes[0]],
            ["kind": "addTab", "parent": split, "name": "Two", "url": two, "id": panes[1], "before": panes[0]],
        ], side: .shared)
        XCTAssertTrue(made)
        XCTAssertEqual(model.children(of: split).map(\.id), panes)
        let behind = server.url("behind").absoluteString
        model.browser.keepOffloaded(panes[0], .init(state: Data([1]), address: one, pages: [behind]))
        model.browser.keepOffloaded(panes[1], .init(state: Data([2]), address: two))
        let splitRow = try XCTUnwrap(model.row(split))
        let closed = await model.browser.closeSplit(splitRow)
        let entry = try XCTUnwrap(closed)
        XCTAssertNotNil(entry.histories[panes[0]]?.state)

        await model.deleteFromHistory(behind)
        XCTAssertNil(entry.histories[panes[0]]?.state, "the pane that held the page lost its history")
        XCTAssertNotNil(entry.histories[panes[1]]?.state, "the other pane kept its own")
    }

    /// A pin's page that holds a deleted page is made afresh at the page it
    /// shows, and a pin's page let go loses the state that holds one.
    func testAPageDeletedFromHistoryLeavesAPinsHistory() async throws {
        let (model, _) = try await launched()
        try await harness.peerSyncs()
        let guid = AppModel.mintGuid()
        let home = server.url("home")
        try await harness.peerEdits([
            ["kind": "addFavorite", "favoriteKind": "favorite", "guid": guid,
             "parent": favoriteId(guid: AppModel.pinsRoot), "name": "Home", "url": home.absoluteString],
        ], in: favoritesDocument)
        await harness.pass()
        let workspace = try XCTUnwrap(model.browser.workspaceId)
        let pin = try XCTUnwrap(model.pinsByWorkspace[workspace]?.first { $0.guid == guid })
        let key = Browser.pinKey(guid, in: workspace)
        model.browser.selectPin(pin)
        try await until(model, key, at: "home")
        let page = try XCTUnwrap(model.browser.pages[key])
        let inside = server.url("inside")
        page.view.load(URLRequest(url: inside))
        try await until(model, key, at: "inside")
        XCTAssertEqual(page.view.backForwardList.backList.count, 1, "WebKit's list holds home")

        await model.deleteFromHistory(home.absoluteString)
        XCTAssertFalse(model.browser.pages[key] === page, "the pin's page was made afresh")
        try await until(model, key, at: "inside")
        XCTAssertEqual(model.browser.paneView(key)?.backForwardList.backList.count, 0)

        model.browser.closePage(key)
        let old = server.url("old").absoluteString
        model.browser.keepOffloaded(key, .init(state: Data([1]), address: inside.absoluteString, pages: [old]))
        await model.deleteFromHistory(old)
        XCTAssertNil(model.browser.offloaded.saved(key), "the let-go pin's state that held it went")
    }

    /// A page another device deleted leaves the tab's own history here,
    /// and its borrowed pages, even before that device's change to the
    /// tab's node arrives.
    func testAPageDeletedOnAnotherDeviceLeavesTheTabsOwnHistory() async throws {
        let one = server.url("one").absoluteString
        _ = try await harness.peer.addVisit(url: one, title: "one", transition: HistoryPage.link, at: .now,
                                            workspace: nil)
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        let page = try XCTUnwrap(model.browser.pages[tab])
        XCTAssertEqual(pages(model.browser.borrowed[tab]?.back ?? []), ["one", "zero"])

        _ = try await harness.peer.deleteVisits(to: one)
        try await harness.peerSyncs()
        await harness.pass()
        try await harness.until("the tab's page is made afresh", limit: .seconds(20)) {
            model.browser.pages[tab] !== page
        }
        try await until(model, tab, at: "here")
        XCTAssertEqual(pages(model.browser.borrowed[tab]?.back ?? []), ["zero"])
        XCTAssertEqual(pages(model.browser.borrowed[tab]?.forward ?? []), ["next"])
    }

    /// After a new page, Back goes through WebKit's own entries first, then
    /// the borrowed pages, and Forward comes back the same way.
    func testBackAfterANewPageGoesThroughWebKitsEntriesThenTheBorrowedOnes() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        await model.browser.open(server.url("other"), side: .shared)
        try await until(model, tab, at: "other")

        for page in ["here", "one", "zero"] {
            XCTAssertTrue(model.browser.canGoBack, "Back has \(page)")
            model.browser.goBack()
            try await until(model, tab, at: page)
        }
        XCTAssertFalse(model.browser.canGoBack, "nothing is older than the borrowed pages")
        for page in ["one", "here", "other"] {
            XCTAssertTrue(model.browser.canGoForward, "Forward has \(page)")
            model.browser.goForward()
            try await until(model, tab, at: page)
        }
        XCTAssertFalse(model.browser.canGoForward, "the new page dropped the borrowed Forward page")
    }

    /// A tab whose page was let go on a borrowed page comes back with Back
    /// and Forward as they were.
    func testATabLetGoComesBackWithItsBorrowedPages() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        model.browser.goBack()
        try await until(model, tab, at: "one")
        // A page is let go long after it settles, and the tree follows a
        // page as it settles (`navigated`).
        try await harness.until("the tree follows back to one", limit: .seconds(20)) {
            model.row(tab)?.url == self.server.url("one").absoluteString
        }
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        model.browser.showWorkspace(own)
        try await harness.until("the tab is behind") { model.browser.currentTabId != tab }
        await model.browser.sleepMedia(tab, why: "the test lets the page go")
        XCTAssertFalse(model.browser.hasPage(tab), "the tab's page was let go")
        XCTAssertNotNil(model.browser.offloaded.saved(tab), "with its state kept")

        try await show(model, tab, at: "one")
        model.browser.goBack()
        try await until(model, tab, at: "zero")
        XCTAssertFalse(model.browser.canGoBack)
        for page in ["one", "here", "next"] {
            model.browser.goForward()
            try await until(model, tab, at: page)
        }
        XCTAssertFalse(model.browser.canGoForward)
    }

    /// A step off a borrowed page that runs no script, a PDF, makes the
    /// page afresh at the step's page, and Back and Forward keep their
    /// order.
    func testAStepOffAPageThatRunsNoScriptKeepsTheOrder() async throws {
        let workspace = AppHarness.id()
        let tab = AppHarness.id()
        let here = server.url("here").absoluteString
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": "Here", "url": here, "id": tab],
            ["kind": "setContent", "id": tab, "name": "Here", "url": here,
             "back": [step("doc.pdf"), step("zero")], "forward": [step("next")]],
        ])
        let model = try await harness.launch()
        try await show(model, tab, at: "here")

        model.browser.goBack()
        try await until(model, tab, at: "doc.pdf")
        model.browser.goBack()
        try await until(model, tab, at: "zero")
        XCTAssertEqual(model.browser.paneView(tab)?.backForwardList.backList.count, 0,
                       "the PDF is no entry behind the page")
        XCTAssertFalse(model.browser.canGoBack)
        for page in ["doc.pdf", "here", "next"] {
            XCTAssertTrue(model.browser.canGoForward, "Forward has \(page)")
            model.browser.goForward()
            try await until(model, tab, at: page)
        }
        XCTAssertFalse(model.browser.canGoForward)
    }

    func testANewPageDropsTheForwardPagesAndKeepsTheBackOnes() async throws {
        let (model, tab) = try await launched()
        try await show(model, tab, at: "here")
        await model.browser.open(server.url("other"), side: .shared)
        try await harness.until("the tree follows to other", limit: .seconds(20)) {
            model.row(tab)?.url == self.server.url("other").absoluteString
        }
        XCTAssertEqual(pages(model.row(tab)?.back ?? []), ["here", "one", "zero"])
        XCTAssertEqual(pages(model.row(tab)?.forward ?? []), [])
        XCTAssertFalse(model.browser.canGoForward)
    }
}
