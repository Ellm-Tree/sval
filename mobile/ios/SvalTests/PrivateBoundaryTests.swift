// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import XCTest
@testable import Sval

/// Nothing crosses between the private session and the user's Workspaces,
/// either way, through the whole app model: its tree, its writes and what
/// it keeps of closed rows.
@MainActor
final class PrivateBoundaryTests: AppModelTestCase {
    private let blank = "about:blank"
    private let deleted = "https://deleted.example/page"

    private func trail(_ pages: [String]) -> [[String: Any]] {
        pages.map { ["url": $0, "name": $0] }
    }

    /// The phone, launched with a private session open, and a Workspace
    /// of the user's.
    private func launched() async throws -> (model: AppModel, session: String, shared: String) {
        let shared = AppHarness.id()
        try await harness.peerEdits([["kind": "addWorkspace", "name": "Desk", "id": shared]])
        let model = try await harness.launch()
        let opened = await model.openPrivateSession()
        return (model, try XCTUnwrap(opened), shared)
    }

    /// Deleting a page from history drops it from the Back lists of the
    /// user's tabs and of the private session's tabs alike, though the two
    /// live in separate trees.
    func testDeletingAPageDropsItFromEveryTabsTrail() async throws {
        let (model, session, shared) = try await launched()
        let mine = AppHarness.id(), secret = AppHarness.id()
        let kept = "https://kept.example/page"
        let madeShared = await model.editTree([
            ["kind": "addTab", "parent": shared, "name": "Mine", "url": blank, "id": mine],
            ["kind": "setContent", "id": mine, "name": "Mine", "url": blank, "back": trail([deleted, kept])],
        ], side: .shared)
        XCTAssertTrue(madeShared)
        let madePrivate = await model.editTree([
            ["kind": "addTab", "parent": session, "name": "Secret", "url": blank, "id": secret],
            ["kind": "setContent", "id": secret, "name": "Secret", "url": blank, "back": trail([deleted])],
        ], side: .private)
        XCTAssertTrue(madePrivate)

        await model.dropFromTrails(deleted)
        XCTAssertEqual(model.row(mine)?.back.map(\.url), [kept], "the user's tab keeps only the other page")
        XCTAssertEqual(model.row(secret)?.back.map(\.url), [], "the private tab drops the page too")
    }

    /// A private group deleted, either way, leaves no record of itself in
    /// what the phone keeps of closed rows, so its name is gone with it,
    /// and Undo still puts it back while the session lasts.
    func testADeletedPrivateGroupKeepsNoClosedRecord() async throws {
        let (model, session, _) = try await launched()
        for keeping in [false, true] {
            let group = AppHarness.id()
            let made = await model.editTree([["kind": "addGroup", "parent": session, "name": "Secret plans",
                                              "id": group]], side: .private)
            XCTAssertTrue(made)
            let row = try XCTUnwrap(model.row(group))
            let deleted = await model.browser.deleteGroup(row, keepingContents: keeping)
            let entry = try XCTUnwrap(deleted, "the group was deleted")
            XCTAssertNil(entry.closed, "keeping contents: \(keeping)")
            XCTAssertFalse(model.browser.closed.contains { $0.rows.rows.contains { $0.id == group } },
                           "keeping contents: \(keeping)")
            await model.browser.restore(entry)
            XCTAssertEqual(model.row(group)?.parentId, session, "Undo puts it back, keeping contents: \(keeping)")
        }
    }

    /// A change on one side of the boundary that names a node of the other
    /// is refused whole, wherever its ops came from, and a private change
    /// reaches no document that syncs.
    func testAChangeNamingTheOtherSideIsRefused() async throws {
        let (model, session, shared) = try await launched()
        let mine = AppHarness.id(), secret = AppHarness.id()
        let madeShared = await model.editTree([["kind": "addTab", "parent": shared, "name": "Mine", "url": blank,
                                                "id": mine]], side: .shared)
        let madePrivate = await model.editTree([["kind": "addTab", "parent": session, "name": "Secret", "url": blank,
                                                 "id": secret]], side: .private)
        XCTAssertTrue(madeShared)
        XCTAssertTrue(madePrivate)
        let before = model.rows
        let url = try XCTUnwrap(URL(string: "https://typed.example/"))

        let privateIntoShared = await model.addTab(to: shared, url: url, side: .private)
        XCTAssertNil(privateIntoShared, "a private address went into a Workspace that syncs")
        let sharedIntoPrivate = await model.addTab(to: session, url: url, side: .shared)
        XCTAssertNil(sharedIntoPrivate, "an address of the user's went into the private session")
        for side in [Side.shared, .private] {
            let out = await model.edit(["kind": "moveNode", "id": secret, "newParent": shared], side: side)
            XCTAssertFalse(out, "a private tab moved out on the \(side) side")
            let into = await model.edit(["kind": "moveNode", "id": mine, "newParent": session], side: side)
            XCTAssertFalse(into, "a tab of the user's moved in on the \(side) side")
        }
        let mixed = await model.edit([["kind": "rename", "id": mine, "name": "Both"],
                                      ["kind": "rename", "id": secret, "name": "Both"]], side: .shared)
        XCTAssertFalse(mixed, "one batch named both sides")
        let setting = await model.edit([["kind": "setSetting", "key": "sval.test.choice", "valueJson": "true"]],
                                       side: .private, in: settingsDocument)
        XCTAssertFalse(setting, "a private change reached the synced settings")
        let written = await model.write([["kind": "rename", "id": mine, "name": "Written"]], side: .private,
                                        in: workspacesDocument)
        XCTAssertFalse(written, "a private change was written to the synced tree")
        XCTAssertEqual(model.rows, before, "a refused change left a mark")
        XCTAssertEqual(try harness.savedRows().filter { $0.id == secret }, [], "the private tab reached the own copy")
    }

    /// No page is made in the other side's store: a private tab's page is
    /// never the user's, and the user's tab's page never the session's,
    /// whichever store is asked for. A page whose tab the tree doesn't
    /// hold yet takes its own side's store.
    func testAPageIsNeverMadeInTheOtherSidesStore() async throws {
        let (model, session, shared) = try await launched()
        let browser = try XCTUnwrap(model.browser)
        let mine = AppHarness.id(), secret = AppHarness.id()
        _ = await model.editTree([["kind": "addTab", "parent": shared, "name": "Mine", "url": blank, "id": mine]],
                                 side: .shared)
        _ = await model.editTree([["kind": "addTab", "parent": session, "name": "Secret", "url": blank,
                                   "id": secret]], side: .private)

        XCTAssertNil(browser.pageStore(for: secret, side: .shared))
        XCTAssertNil(browser.pageStore(for: mine, side: .private))
        XCTAssertEqual(browser.pageStore(for: secret, side: .private)?.jar, .privateSession)
        let unknown = AppHarness.id()
        XCTAssertEqual(browser.pageStore(for: unknown, side: .private)?.jar, .privateSession)
        XCTAssertEqual(browser.pageStore(for: unknown, side: .shared)?.jar, .shared)

        let privateStore = try XCTUnwrap(browser.pageStore(for: secret, side: .private))
        XCTAssertNil(browser.makePage(mine, side: .shared, address: nil, opens: nil, pin: false, store: privateStore),
                     "a page of the user's was made in the private store")
        XCTAssertNil(browser.makePage(secret, side: .shared, address: nil, opens: nil, pin: false),
                     "a private tab's page was made in a store that keeps its data")
        let made = browser.makePage(secret, side: .private, address: nil, opens: nil, pin: false)
        XCTAssertEqual(made?.isPrivate, true)
    }

    /// Each opening of the Launcher is one of its own, on the side shown
    /// when it opened. A new tab asked for from outside the app while a
    /// private Launcher is open shows the user's Workspace, and the open
    /// Launcher no longer stays: what was typed in private never reaches
    /// the user's side, and the reverse holds too. Leaving the screen
    /// closes it on either side.
    func testALauncherStaysOnTheSideItOpenedOn() async throws {
        let (model, _, _) = try await launched()
        let browser = try XCTUnwrap(model.browser)

        let shown = await model.showPrivateSession()
        XCTAssertTrue(shown)
        let typedInPrivate = LauncherOpening(entry: .newTab, side: browser.side)
        XCTAssertEqual(typedInPrivate.side, .private)
        XCTAssertTrue(typedInPrivate.stays(shown: browser.side, active: true))
        XCTAssertFalse(typedInPrivate.stays(shown: browser.side, active: false), "it stayed off screen")

        await model.openNewTabFromOutside(private: false)
        XCTAssertEqual(browser.side, .shared)
        XCTAssertFalse(typedInPrivate.stays(shown: browser.side, active: true), "a private Launcher stayed open")
        let fresh = LauncherOpening(entry: .newTab, side: browser.side)
        XCTAssertNotEqual(fresh.id, typedInPrivate.id, "the new tab's Launcher is the private one")
        XCTAssertEqual(fresh.side, .shared)

        await model.openNewTabFromOutside(private: true)
        XCTAssertEqual(browser.side, .private)
        XCTAssertFalse(fresh.stays(shown: browser.side, active: true), "the user's Launcher stayed open in private")
    }
}
