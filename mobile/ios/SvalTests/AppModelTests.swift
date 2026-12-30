// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Observation
import UIKit
import XCTest
@testable import Sval

/// The whole app model, wired as the app runs it, against another device
/// on the same shared folder: what the tree shows after an edit or a pass,
/// which tab is in front, which pages live and what the blocker builds.
@MainActor
final class AppModelTests: AppModelTestCase {
    /// The other device's Workspace and its three tabs, at addresses no
    /// page loads.
    private struct Desk {
        let workspace = AppHarness.id()
        let tabs = [AppHarness.id(), AppHarness.id(), AppHarness.id()]
    }

    private let blank = "about:blank"

    private func peerMakes(_ desk: Desk) async throws {
        var ops: [[String: Any]] = [["kind": "addWorkspace", "name": "Desk", "id": desk.workspace]]
        for (n, tab) in desk.tabs.enumerated() {
            ops.append(["kind": "addTab", "parent": desk.workspace, "name": "Tab \(n)", "url": blank, "id": tab])
        }
        try await harness.peerEdits(ops)
    }

    /// The phone, launched on a folder that holds `desk`.
    private func launched(with desk: Desk) async throws -> AppModel {
        try await peerMakes(desk)
        return try await harness.launch()
    }

    private func assertShowsWhole(_ model: AppModel, _ step: String, file: StaticString = #filePath,
                                  line: UInt = #line) throws {
        XCTAssertEqual(model.rows, try harness.savedRows(), step, file: file, line: line)
    }

    /// A rename shows in the tree as soon as it is made: the user never
    /// sees the old name come back while the pass that carries it runs.
    func testAnEditShowsAtOnce() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let tab = try XCTUnwrap(model.row(desk.tabs[0]))
        await model.rename(tab, to: "Renamed here")
        XCTAssertEqual(model.row(tab.id)?.title, "Renamed here")
        try assertShowsWhole(model, "after the rename")
    }

    /// Undo of Delete Group, either way it was deleted, gives back the
    /// tree as it was: the group in its place with its look, and its
    /// groups, split and tabs at every depth under their own ids.
    func testADeletedGroupComesBackAsItWas() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let (group, inner, split) = (AppHarness.id(), AppHarness.id(), AppHarness.id())
        let tabs = [AppHarness.id(), AppHarness.id(), AppHarness.id(), AppHarness.id()]
        let made = await model.editTree([
            ["kind": "addGroup", "parent": desk.workspace, "name": "Work", "id": group],
            ["kind": "setAppearance", "id": group, "emoji": "📁", "color": "blue"],
            ["kind": "moveNode", "id": group, "newParent": desk.workspace, "before": desk.tabs[0], "after": desk.tabs[1]],
            ["kind": "addTab", "parent": group, "name": "One", "url": blank, "id": tabs[0]],
            ["kind": "setLabel", "id": tabs[0], "label": "Mine"],
            ["kind": "addGroup", "parent": group, "name": "Inner", "id": inner],
            ["kind": "addTab", "parent": inner, "name": "Two", "url": blank, "id": tabs[1]],
            ["kind": "addSplit", "parent": group, "name": "", "id": split],
            ["kind": "addTab", "parent": split, "name": "Left", "url": blank, "id": tabs[2]],
            ["kind": "addTab", "parent": split, "name": "Right", "url": blank, "id": tabs[3], "before": tabs[2]],
            ["kind": "setContent", "id": split, "name": "", "shares": [30.0, 70.0]],
        ], side: .shared)
        XCTAssertTrue(made)
        let before = model.rows
        for keeping in [false, true] {
            let row = try XCTUnwrap(model.row(group))
            let deleted = await model.browser.deleteGroup(row, keepingContents: keeping)
            let entry = try XCTUnwrap(deleted)
            XCTAssertNil(model.row(group))
            XCTAssertEqual(model.row(tabs[0]) != nil, keeping, "the contents went or stayed")
            await model.browser.restore(entry)
            XCTAssertEqual(model.rows, before, keeping ? "kept contents went back in" : "the contents came back")
            try assertShowsWhole(model, "after the undo")
        }
    }

    /// What another device does to the tree shows on the phone after one
    /// pass: its renames, new tabs, closes and moves.
    func testAnotherDevicesChangesArriveWithAPass() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let added = AppHarness.id()
        let steps: [(String, [[String: Any]], (AppModel) -> Bool)] = [
            ("a rename", [["kind": "rename", "id": desk.workspace, "name": "Office"]],
             { $0.row(desk.workspace)?.name == "Office" }),
            ("a new tab", [["kind": "addTab", "parent": desk.workspace, "name": "New", "url": blank, "id": added]],
             { $0.row(added)?.parentId == desk.workspace }),
            ("a close", [["kind": "remove", "id": desk.tabs[1]]], { $0.row(desk.tabs[1]) == nil }),
            ("a move", [["kind": "moveNode", "id": desk.tabs[2], "newParent": desk.workspace, "before": added]],
             { $0.children(of: desk.workspace).map(\.id).suffix(2) == [added, desk.tabs[2]] }),
        ]
        for (step, ops, shows) in steps {
            try await harness.peerEdits(ops)
            await harness.pass()
            XCTAssertTrue(shows(model), step)
            try assertShowsWhole(model, step)
        }
    }

    /// A tab the user has in front stays open when another device closes
    /// it, and comes back on that device too.
    func testTheTabInFrontIsKept() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let front = desk.tabs[1]
        model.browser.select(front)
        try await harness.peerEdits([["kind": "remove", "id": front]])
        await harness.pass()
        XCTAssertEqual(model.row(front)?.parentId, desk.workspace)
        XCTAssertEqual(model.browser.currentTabId, front)
        try assertShowsWhole(model, "after the pass")
        await harness.pass()
        try await harness.peerSyncs()
        let peerRows = await harness.peer.outline()
        XCTAssertTrue(peerRows.contains { $0.id == front }, "the other device has the tab again")
    }

    /// The tab in front moved to another Workspace takes the user there
    /// with its page as it was, and Undo brings both back.
    func testMovingTheTabInFrontShowsItsNewWorkspace() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        let front = desk.tabs[1]
        model.browser.select(front)
        let page = try XCTUnwrap(model.browser.currentPage())

        let moved = await model.move([try XCTUnwrap(model.row(front))], to: own)
        let undo = try XCTUnwrap(moved)
        XCTAssertEqual(model.workspace(of: front), own)
        XCTAssertEqual(model.browser.workspaceId, own, "the Workspace shown is the one the tab went to")
        XCTAssertEqual(model.browser.currentTabId, front)
        XCTAssertTrue(model.browser.currentPage() === page, "the page stays as it was")
        XCTAssertEqual(model.browser.frontTab(of: own), front)

        await model.moveBack(undo)
        XCTAssertEqual(model.browser.workspaceId, desk.workspace, "Undo goes back with the tab")
        XCTAssertEqual(model.browser.currentTabId, front)
    }

    /// A tab behind the one in front moves without changing what is shown.
    func testMovingATabBehindKeepsTheWorkspaceShown() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        model.browser.select(desk.tabs[1])

        let moved = await model.move([try XCTUnwrap(model.row(desk.tabs[0]))], to: own)
        XCTAssertNotNil(moved)
        XCTAssertEqual(model.workspace(of: desk.tabs[0]), own)
        XCTAssertEqual(model.browser.workspaceId, desk.workspace)
        XCTAssertEqual(model.browser.currentTabId, desk.tabs[1])
    }

    /// A tab another device closes takes its page here with it, and the
    /// page in front stays as it is.
    func testAClosedTabsPageGoes() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let behind = desk.tabs[0], front = desk.tabs[1]
        model.browser.select(behind)
        model.browser.select(front)
        let page = try XCTUnwrap(model.browser.currentPage())
        XCTAssertTrue(model.browser.hasPage(behind))

        try await harness.peerEdits([["kind": "remove", "id": behind]])
        await harness.pass()
        XCTAssertNil(model.row(behind))
        XCTAssertFalse(model.browser.hasPage(behind), "the closed tab's page is gone")
        XCTAssertTrue(model.browser.currentPage() === page)
    }

    /// A swipe toward a Workspace makes the page it will show, and the
    /// switch shows that same page.
    func testASwipeLoadsThePageTheSwitchShows() async throws {
        // A Workspace that arrives after launch, which launch can't have
        // shown.
        let model = try await launched(with: Desk())
        let browser: Browser = model.browser
        let desk = Desk()
        try await peerMakes(desk)
        await harness.pass()
        XCTAssertEqual(browser.frontTab(of: desk.workspace), desk.tabs[0], "a Workspace never shown starts at its first tab")
        XCTAssertFalse(browser.hasPage(desk.tabs[0]))
        XCTAssertNil(browser.swipePage(of: desk.workspace))

        browser.makeSwipePage(of: desk.workspace)
        let page = try XCTUnwrap(browser.swipePage(of: desk.workspace))
        browser.showWorkspace(desk.workspace, openingBar: false)
        XCTAssertEqual(browser.currentTabId, desk.tabs[0])
        XCTAssertTrue(browser.currentPage() === page, "the switch shows the page the swipe slid in")
    }

    /// A swipe back to a Workspace slides in the page it last had in front.
    func testASwipeBackSlidesInTheLastFrontPage() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let browser: Browser = model.browser
        browser.select(desk.tabs[2])
        let page = try XCTUnwrap(browser.currentPage())
        browser.showWorkspace(try XCTUnwrap(model.ownWorkspace?.id))
        XCTAssertEqual(browser.frontTab(of: desk.workspace), desk.tabs[2])
        browser.makeSwipePage(of: desk.workspace)
        XCTAssertTrue(browser.swipePage(of: desk.workspace) === page)
    }

    /// A setting, a favorite and a pin made on another device reach the
    /// phone, and a pin shown in one Workspace alone shows only there.
    func testSettingsFavoritesAndPinsArrive() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        // The phone made the roots at launch; the other device takes them.
        try await harness.peerSyncs()
        let favorite = AppModel.mintGuid(), pin = AppModel.mintGuid()
        try await harness.peerEdits([["kind": "setSetting", "key": "sval.test.choice", "valueJson": #""there""#]],
                                    in: settingsDocument)
        try await harness.peerEdits([
            ["kind": "addFavorite", "favoriteKind": "favorite", "guid": favorite,
             "parent": favoriteId(guid: "toolbar_____"), "name": "Docs", "url": "https://docs.invalid/"],
            ["kind": "addFavorite", "favoriteKind": "favorite", "guid": pin,
             "parent": favoriteId(guid: AppModel.pinsRoot), "name": "Mail", "url": "https://mail.invalid/"],
            ["kind": "setPinScope", "id": favoriteId(guid: pin), "scope": [desk.workspace]],
        ], in: favoritesDocument)
        await harness.pass()
        XCTAssertEqual(model.settings["sval.test.choice"] as? String, "there")
        XCTAssertEqual(model.favorites.first { $0.guid == favorite }?.name, "Docs")
        XCTAssertEqual(model.pinsByWorkspace[desk.workspace]?.map(\.guid), [pin])
        XCTAssertEqual(model.pinsByWorkspace[own]?.map(\.guid), [], "the pin is kept to the other Workspace")
    }

    /// A link from another app opens in the Workspace of the first Link
    /// Docking rule that matches it and whose Workspace is still there, and
    /// says so. Any other link opens in the phone's own Workspace, and so
    /// does a page handed over from another device.
    func testALinkOpensWhereItsRuleDocksIt() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        let list = [
            ["kind": "site", "value": "docs.invalid", "workspace": AppHarness.id()],
            ["kind": "contains", "value": "docs.invalid", "workspace": desk.workspace],
        ]
        let rules = String(decoding: try JSONSerialization.data(withJSONObject: list), as: UTF8.self)
        await model.setSetting(AppModel.linkRulesKey, to: rules)

        func opened(_ address: String, in workspace: String, handedOver: Bool = false,
                    line: UInt = #line) async throws {
            await model.openIncoming(try XCTUnwrap(URL(string: address)), docks: !handedOver)
            let tab = try XCTUnwrap(model.browser.currentTabId, line: line)
            XCTAssertEqual(model.row(tab)?.url, address, line: line)
            XCTAssertEqual(model.workspace(of: tab), workspace, line: line)
        }

        try await opened("https://www.docs.invalid/a", in: desk.workspace)
        let toast = try XCTUnwrap(model.toasts.current)
        XCTAssertEqual(toast.text, "Link Docking opened this link in Desk Workspace")
        XCTAssertEqual(toast.action, "Settings")
        model.toasts.dismiss(toast.id)

        try await opened("https://mail.invalid/", in: own)
        try await opened("https://docs.invalid/handed", in: own, handedOver: true)
        XCTAssertNil(model.toasts.current, "a link no rule docked says nothing")

        // Turned off on this device, the rules stay as they synced.
        UserDefaults.standard.set(false, forKey: AppModel.docksLinksKey)
        try await opened("https://docs.invalid/off", in: own)
        XCTAssertNil(model.toasts.current, "nothing docked the link")
        XCTAssertEqual(model.settings[AppModel.linkRulesKey] as? String, rules)
    }

    /// Rules made on another device apply to the link that starts Sval,
    /// which arrives before the settings are read.
    func testALinkThatStartsSvalIsDocked() async throws {
        let desk = Desk()
        try await peerMakes(desk)
        let rules = #"[{"kind":"site","value":"docs.invalid","workspace":"\#(desk.workspace)"}]"#
        let value = String(decoding: try JSONSerialization.data(withJSONObject: rules, options: .fragmentsAllowed), as: UTF8.self)
        try await harness.peerEdits([["kind": "setSetting", "key": AppModel.linkRulesKey, "valueJson": value]],
                                    in: settingsDocument)
        _ = try await harness.launch()
        try await harness.quit()
        let url = try XCTUnwrap(URL(string: "https://docs.invalid/"))
        var arriving: Task<Void, Never>?
        let model = try await harness.launch({ model in
            arriving = Task { await model.openIncoming(url) }
        }, ready: { $0.browser.workspaceId == desk.workspace })
        await arriving?.value
        let tab = try XCTUnwrap(model.browser.currentTabId)
        XCTAssertEqual(model.workspace(of: tab), desk.workspace)
        XCTAssertEqual(model.row(tab)?.url, url.absoluteString)
    }

    /// A site's choice removed on the phone leaves no setting named for
    /// the site, here or on another device, and a setting named for no site
    /// keeps its reset.
    func testASiteSettingRemovedHereLeavesNoKeyNamingTheSite() async throws {
        let model = try await launched(with: Desk())
        try await harness.peerSyncs()
        let syncer = try XCTUnwrap(model.syncer)
        let block = SiteRules(settings: model.settings).javaScriptChange(for: "example.invalid", enabled: false)
        XCTAssertEqual(block.key, JavaScriptRules.siteBranch + "example.invalid")
        await model.setSettings([block, (key: "sval.test.choice", value: "there" as Any?)])
        await harness.pass()
        try await harness.peerSyncs()
        var there = await harness.peer.settingKeys()
        XCTAssertEqual(there[block.key], true, "the other device took the choice")
        XCTAssertEqual(there["sval.test.choice"], true)

        let allow = SiteRules(settings: model.settings).javaScriptChange(for: "example.invalid", enabled: true)
        XCTAssertEqual(allow.key, block.key)
        XCTAssertNil(allow.value, "a choice matching the default takes the rule away")
        await model.setSettings([allow, (key: "sval.test.choice", value: nil)])
        XCTAssertNil(model.settings[block.key])
        XCTAssertNil(model.settings["sval.test.choice"])
        let here = await syncer.settingKeys()
        XCTAssertNil(here[block.key], "the phone's document names the site")
        XCTAssertEqual(here["sval.test.choice"], false, "a setting named for no site keeps its reset")

        await harness.pass()
        try await harness.peerSyncs()
        there = await harness.peer.settingKeys()
        XCTAssertNil(there[block.key], "the other device's document names the site")
        XCTAssertEqual(there["sval.test.choice"], false)

        // `remove` refuses a node the document lacks, so a removal of a
        // setting it doesn't hold writes nothing.
        let before = await syncer.revisions()
        await model.setSetting(block.key, to: nil)
        let after = await syncer.revisions()
        XCTAssertEqual(after, before)
    }

    /// A site's choice another device removed is reset on the phone.
    func testASiteSettingRemovedElsewhereIsReset() async throws {
        let model = try await launched(with: Desk())
        try await harness.peerSyncs()
        let syncer = try XCTUnwrap(model.syncer)
        let key = JavaScriptRules.siteBranch + "example.invalid"
        try await harness.peerEdits([["kind": "setSetting", "key": key, "valueJson": #""block""#]],
                                    in: settingsDocument)
        await harness.pass()
        XCTAssertEqual(model.settings[key] as? String, "block")
        XCTAssertFalse(JavaScriptRules.allowed(host: "example.invalid", settings: model.settings))
        // The other device reads the phone's file, so it knows the phone
        // saw the choice.
        try await harness.peerSyncs()

        try await harness.peerEdits([["kind": "remove", "id": settingId(key: key)]], in: settingsDocument)
        await harness.pass()
        XCTAssertNil(model.settings[key])
        XCTAssertTrue(JavaScriptRules.allowed(host: "example.invalid", settings: model.settings))
        let here = await syncer.settingKeys()
        XCTAssertNil(here[key], "the phone's document names the site")
    }

    /// A site's setting another device left with no value, as a build that
    /// wrote a removal as a reset did, is removed from every device, and
    /// one named for no site is kept.
    func testASiteSettingLeftWithNoValueIsRemoved() async throws {
        let model = try await launched(with: Desk())
        try await harness.peerSyncs()
        let syncer = try XCTUnwrap(model.syncer)
        let key = SiteRules.keepLinksBranch + "example.invalid"
        try await harness.peerEdits([
            ["kind": "setSetting", "key": key, "valueJson": #""on""#],
            ["kind": "setSetting", "key": "sval.test.choice", "valueJson": #""there""#],
        ], in: settingsDocument)
        await harness.pass()
        XCTAssertEqual(model.settings[key] as? String, "on")
        try await harness.peerEdits([
            ["kind": "setSetting", "key": key],
            ["kind": "setSetting", "key": "sval.test.choice"],
        ], in: settingsDocument)
        var there = await harness.peer.settingKeys()
        XCTAssertEqual(there[key], false, "the other device holds the setting with no value")

        await harness.pass()
        XCTAssertNil(model.settings[key])
        let here = await syncer.settingKeys()
        XCTAssertNil(here[key], "the phone's document names the site")
        XCTAssertEqual(here["sval.test.choice"], false, "a setting named for no site keeps its reset")

        // The pass that carries the removal to the folder.
        await harness.pass()
        try await harness.peerSyncs()
        there = await harness.peer.settingKeys()
        XCTAssertNil(there[key], "the other device's document names the site")
        XCTAssertEqual(there["sval.test.choice"], false)
    }

    /// The blocker builds its rules again when a blocking setting changes,
    /// and does no work for a rename or a setting it doesn't take.
    func testTheBlockerFollowsItsSettings() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let blocker = model.browser.blocker
        let key = { BlockerLists(BlockerInputs(settings: model.settings), in: self.harness.lists,
                                 failedAt: [:], now: .now).key }
        let launchKey = key()
        XCTAssertEqual(blocker.inputsKey, launchKey, "the launch built the rules")

        // A list on disk that the launch's rules weren't made from: a check
        // would build from it.
        try Data("||ads.invalid^".utf8).write(to: harness.lists.appending(path: "sval-easylist.txt"))
        let tab = try XCTUnwrap(model.row(desk.tabs[0]))
        await model.rename(tab, to: "Renamed")
        try await harness.peerEdits([["kind": "setSetting", "key": "browser.sval.launcher.order", "valueJson": #""tabs""#]],
                                    in: settingsDocument)
        await harness.pass()
        await blocker.settled()
        XCTAssertEqual(model.settings["browser.sval.launcher.order"] as? String, "tabs")
        XCTAssertEqual(blocker.inputsKey, launchKey, "no check ran")

        try await harness.peerEdits([["kind": "setSetting", "key": ContentBlocker.levelKey, "valueJson": #""off""#]],
                                    in: settingsDocument)
        await harness.pass()
        await blocker.settled()
        XCTAssertEqual(blocker.inputsKey, key(), "the rules were built from the new level")
        XCTAssertNotEqual(blocker.inputsKey, launchKey)
        XCTAssertTrue(blocker.rules.lists.isEmpty, "Off blocks nothing")
    }

    /// A rename made while a pass's refresh is under way shows as soon as
    /// it returns. The refresh read the tree before the rename landed, so
    /// the rename's own refresh, merged behind it, must run once more.
    func testAnEditDuringARefreshShowsWhenItReturns() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let tab = try XCTUnwrap(model.row(desk.tabs[1]))
        // The phone made the roots at launch; the other device takes them.
        try await harness.peerSyncs()
        // A pass that brings a tree change, a setting and a favorite: its
        // refresh shows the tree, then waits on the settings and the
        // favorites.
        let added = AppHarness.id()
        try await harness.peerEdits([["kind": "addTab", "parent": desk.workspace, "name": "New", "url": blank, "id": added]])
        try await harness.peerEdits([["kind": "setSetting", "key": "sval.test.choice", "valueJson": #""there""#]],
                                    in: settingsDocument)
        try await harness.peerEdits([
            ["kind": "addFavorite", "favoriteKind": "favorite", "guid": AppModel.mintGuid(),
             "parent": favoriteId(guid: "toolbar_____"), "name": "Docs", "url": "https://docs.invalid/"],
        ], in: favoritesDocument)
        var rename: Task<Void, Never>?
        withObservationTracking { _ = model.rows } onChange: {
            // Told as the pass's refresh shows the tree, before it reads
            // the rest: the rename lands while that refresh is under way.
            // Detached, as a tap is, so it carries nothing of the refresh's
            // task.
            rename = Task.detached { await model.rename(tab, to: "Renamed here") }
        }
        await harness.pass()
        let renaming = try XCTUnwrap(rename, "the pass's refresh showed the tree")
        await renaming.value
        XCTAssertEqual(model.row(added)?.parentId, desk.workspace)
        XCTAssertEqual(model.row(tab.id)?.title, "Renamed here", "the rename shows once it returns")
        try assertShowsWhole(model, "after the rename")
    }

    /// Ending the private session leaves nothing of it in the tree.
    func testLeavingThePrivateSessionLeavesNoPrivateRow() async throws {
        let model = try await launched(with: Desk())
        let opened = await model.openPrivateSession()
        let session = try XCTUnwrap(opened)
        let tab = AppHarness.id()
        let added = await model.editTree([["kind": "addTab", "parent": session, "name": "Secret", "url": blank, "id": tab]], side: .private)
        XCTAssertTrue(added)
        XCTAssertEqual(model.row(tab)?.parentId, session)
        let held = model.privateIds
        await model.endPrivateSession()
        XCTAssertFalse(model.rows.contains { held.contains($0.id) })
        try assertShowsWhole(model, "after the session ended")
    }

    /// Ending the private session goes back to the Workspace and tab in
    /// front before it, wherever they are in their lists.
    func testLeavingThePrivateSessionGoesBackToTheTabBeforeIt() async throws {
        let model = try await launched(with: Desk())
        let workspace = AppHarness.id(), tabs = [AppHarness.id(), AppHarness.id()]
        let added = await model.editTree([["kind": "addWorkspace", "name": "Second", "id": workspace]] + tabs.map {
            ["kind": "addTab", "parent": workspace, "name": "Tab", "url": blank, "id": $0]
        }, side: .shared)
        XCTAssertTrue(added)
        XCTAssertNotEqual(model.workspaces.first?.id, workspace, "the Workspace isn't the first")
        let tab = tabs[1]
        model.browser.select(tab)
        let shown = await model.showPrivateSession()
        XCTAssertTrue(shown)
        await model.endPrivateSession()
        XCTAssertEqual(model.browser.workspaceId, workspace)
        XCTAssertEqual(model.browser.currentTabId, tab)
    }

    /// Closing the tab in front brings back the tab in front before it.
    func testClosingATabGoesBackToTheTabBeforeIt() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        XCTAssertGreaterThan(desk.tabs.count, 2)
        let before = desk.tabs[1], closed = desk.tabs[2]
        for id in [desk.tabs[0], before, closed] { model.browser.select(id) }
        let entry = await model.browser.close(try XCTUnwrap(model.row(closed)))
        XCTAssertNotNil(entry)
        XCTAssertEqual(model.browser.currentTabId, before)
    }

    /// A private tab's close keeps nothing to reopen and leaves its session
    /// open and empty. A tab that was private never reopens in the Workspace
    /// shown once its session is gone, where a tab that wasn't private does.
    func testAClosedPrivateTabNeverReopensOutsideItsSession() async throws {
        let model = try await launched(with: Desk())
        let showing = await model.showPrivateSession()
        XCTAssertTrue(showing)
        let session = try XCTUnwrap(model.privateWorkspace)
        let tab = AppHarness.id()
        let added = await model.editTree([["kind": "addTab", "parent": session, "name": "Secret", "url": blank, "id": tab]], side: .private)
        XCTAssertTrue(added)
        let row = try XCTUnwrap(model.row(tab))
        let place = try XCTUnwrap(model.closedPlace(of: row))

        let entry = await model.browser.close(row)
        XCTAssertNil(entry, "a private tab's close keeps no entry")
        XCTAssertTrue(model.browser.recentlyClosed.isEmpty)
        XCTAssertEqual(model.privateWorkspace, session, "closing its last tab left the session open")
        XCTAssertTrue(model.tabs(in: session).isEmpty)
        XCTAssertEqual(model.browser.workspaceId, session, "and in front, on its empty state")
        await model.endPrivateSession()
        let shown = try XCTUnwrap(model.browser.workspaceId.flatMap(model.row), "a Workspace of the user's is shown")

        let closed = AppModel.Closed(rows: [row], place: place, workspace: session, wasPrivate: true)
        let reopened = await model.putBack([closed])
        XCTAssertEqual(reopened, [])
        XCTAssertNil(model.row(tab), "the private tab is in no Workspace")
        try assertShowsWhole(model, "after the reopen was refused")

        let control = await model.putBack([AppModel.Closed(rows: [row], place: place, workspace: session)])
        XCTAssertEqual(control, [tab])
        XCTAssertEqual(model.row(tab)?.parentId, shown.id, "the Workspace shown takes a tab that wasn't private")
    }

    /// Tabs closed together go in one write and come back in one: each
    /// where it was, the first in front, and all of them in the recently
    /// closed list until then.
    func testTabsClosedTogetherCloseAndReopenInOneWrite() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let syncer = try XCTUnwrap(model.syncer)
        let tabs = (0..<4).map { _ in AppHarness.id() }
        let added = await model.editTree(tabs.enumerated().map { n, id in
            ["kind": "addTab", "parent": desk.workspace, "name": "Page \(n)", "url": "https://example.invalid/\(n)",
             "id": id]
        }, side: .shared)
        XCTAssertTrue(added)
        let order = model.children(of: desk.workspace).map(\.id)
        let closing = try [tabs[3], tabs[0], tabs[1]].map { try XCTUnwrap(model.row($0)) }

        var before = await syncer.revisions().workspaces
        let closed = await model.browser.close(closing)
        var after = await syncer.revisions().workspaces
        XCTAssertEqual(after, before + 1, "the tabs closed in one write")
        let entries = try XCTUnwrap(closed)
        XCTAssertEqual(entries.map(\.row.id), [tabs[0], tabs[1], tabs[3]], "in the tree's order")
        XCTAssertEqual(model.children(of: desk.workspace).map(\.id), order.filter { !entries.map(\.row.id).contains($0) })
        XCTAssertEqual(model.browser.recentlyClosed.map(\.row.id), [tabs[3], tabs[1], tabs[0]])
        try assertShowsWhole(model, "after the close")

        before = await syncer.revisions().workspaces
        await model.browser.reopen(entries)
        after = await syncer.revisions().workspaces
        XCTAssertEqual(after, before + 1, "the Undo put them back in one write")
        XCTAssertEqual(model.children(of: desk.workspace).map(\.id), order, "each where it was")
        XCTAssertEqual(model.row(tabs[1])?.name, "Page 1")
        XCTAssertTrue(model.browser.recentlyClosed.isEmpty)
        XCTAssertEqual(model.browser.currentTabId, tabs[0], "the first is in front")
        try assertShowsWhole(model, "after the Undo")
    }

    /// Undo of closing a split gives back the tree as it was, in one
    /// write: the split in its place with its widths, and each pane under
    /// its own id with the marks it was made with. A pane with a cookie
    /// jar of its own keeps it, and a pane waiting for a pick keeps its
    /// address on this device.
    func testAClosedSplitsPanesComeBackWithTheirMarks() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let split = AppHarness.id()
        let panes = [AppHarness.id(), AppHarness.id(), AppHarness.id()]
        let made = await model.editTree([
            ["kind": "addSplit", "parent": desk.workspace, "name": "", "id": split, "before": desk.tabs[0],
             "after": desk.tabs[1]],
            ["kind": "addTab", "parent": split, "name": "Plain", "url": blank, "id": panes[0]],
            ["kind": "addTab", "parent": split, "name": "Own jar", "url": blank, "id": panes[1], "before": panes[0],
             "isolated": true],
            ["kind": "addTab", "parent": split, "name": "", "url": splitPickAddress, "id": panes[2],
             "before": panes[1], "local": true],
            ["kind": "setContent", "id": split, "name": "", "shares": [20.0, 30.0, 50.0]],
        ], side: .shared)
        XCTAssertTrue(made)
        let syncer = try XCTUnwrap(model.syncer)
        let before = model.rows
        let closed = await model.browser.closeSplit(try XCTUnwrap(model.row(split)))
        let entry = try XCTUnwrap(closed)
        XCTAssertNil(model.row(split))

        let revision = await syncer.revisions().workspaces
        await model.browser.reopen(entry)
        let after = await syncer.revisions().workspaces
        XCTAssertEqual(after, revision + 1, "the Undo put it back in one write")
        let back = model.rows.filter { row in
            row.kind == .tab && row.parentId.flatMap(model.row)?.kind == .split
        }
        XCTAssertEqual(back.map(\.name), ["Plain", "Own jar", ""])
        XCTAssertEqual(back.map(\.isolated), [false, true, false], "the pane with its own jar kept it")
        XCTAssertEqual(back.map(\.local), [false, false, true], "the pane waiting for a pick stays on this phone")
        XCTAssertEqual(model.rows, before, "the split came back as it was")
        XCTAssertEqual(model.browser.currentTabId, panes[0], "its focused pane is in front")
    }

    /// Open All's tabs go in as one write, at the end of the Workspace, in
    /// the order given.
    func testTabsOpenedTogetherOpenInOneWrite() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let syncer = try XCTUnwrap(model.syncer)
        let urls = try (0..<3).map { try XCTUnwrap(URL(string: "https://example.invalid/\($0)")) }
        let order = model.children(of: desk.workspace).map(\.id)
        let before = await syncer.revisions().workspaces
        let ids = await model.addTabs(to: desk.workspace, urls: urls, side: .shared)
        let after = await syncer.revisions().workspaces
        XCTAssertEqual(after, before + 1, "the tabs opened in one write")
        XCTAssertEqual(ids.count, 3)
        XCTAssertEqual(model.children(of: desk.workspace).map(\.id), order + ids)
        XCTAssertEqual(ids.compactMap { model.row($0)?.url }, urls.map(\.absoluteString))
        try assertShowsWhole(model, "after the tabs opened")
    }

    /// A new tab asked for from a quick action or a shortcut shows this
    /// phone's own Workspace, whatever was in front, and a new private tab
    /// the private session. Each leaves the ask for the browser's Launcher.
    func testANewTabFromOutsideShowsItsWorkspace() async throws {
        let model = try await launched(with: Desk())
        let own = try XCTUnwrap(model.ownWorkspace?.id)

        await model.openNewTabFromOutside(private: true)
        let session = try XCTUnwrap(model.privateWorkspace)
        XCTAssertEqual(model.browser.workspaceId, session)
        XCTAssertTrue(model.newTabAsked)
        model.newTabAsked = false

        await model.openNewTabFromOutside(private: false)
        XCTAssertEqual(model.browser.workspaceId, own)
        XCTAssertTrue(model.newTabAsked)
        XCTAssertEqual(model.privateWorkspace, session, "the private session stays open behind it")
    }

    /// A refresh that finds this phone's own Workspace gone makes it
    /// again, in one write however many refreshes are asked for at once.
    func testARefreshMakesAMissingOwnWorkspaceOnce() async throws {
        let model = try await launched(with: Desk())
        let syncer = try XCTUnwrap(model.syncer)
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        // The other device reads the Workspace, then deletes it.
        try await harness.peerSyncs()
        try await harness.peerEdits([["kind": "remove", "id": own]])
        // The phone's copy takes the delete in, and nothing refreshes.
        _ = try await syncer.sync(shared: harness.folder, syncKey: harness.syncKey)
        let merged = await syncer.outline()
        XCTAssertFalse(merged.contains { $0.id == own }, "the delete arrived")
        let before = await syncer.revisions().workspaces

        async let first: Void = model.refreshRows()
        async let second: Void = model.refreshRows()
        _ = await (first, second)
        let made = try XCTUnwrap(model.ownWorkspace?.id, "the refresh made this phone's own Workspace again")
        XCTAssertNotEqual(made, own, "under a new id")
        XCTAssertEqual(model.workspaces.filter { $0.device == syncer.device }.count, 1)
        let after = await syncer.revisions().workspaces
        XCTAssertEqual(after, before + 1, "in one write")
    }

    /// A launch over a tree the phone already holds opens on its own
    /// Workspace, with that Workspace's tab in front, even where another
    /// Workspace comes first.
    func testALaunchOpensOnTheOwnWorkspace() async throws {
        let desk = Desk()
        let model = try await launched(with: desk)
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        // Both devices made their Workspace in a tree that held none, so the
        // two take the same order key and their ids decide. The engine puts
        // a moved node after `before`.
        await model.moveWorkspace(own, before: desk.workspace, after: nil)
        XCTAssertEqual(model.workspaces.map(\.id), [desk.workspace, own], "another Workspace comes first")
        let tab = AppHarness.id()
        _ = await model.editTree([["kind": "addTab", "parent": own, "name": "Kept", "url": blank, "id": tab]], side: .shared)
        try await harness.quit()
        // Nothing of what was in front is saved: the launch picks it.
        UserDefaults.standard.removeObject(forKey: "currentWorkspace")
        UserDefaults.standard.removeObject(forKey: "currentTab")

        let relaunched = try await harness.launch(ready: { $0.ownWorkspace != nil })
        try await harness.until("the phone's own tab is in front, in front: \(relaunched.browser.currentTabId ?? "none")") {
            relaunched.browser.currentTabId == tab
        }
        XCTAssertEqual(relaunched.browser.workspaceId, own)
        XCTAssertTrue(relaunched.browser.hasPage(tab))
        XCTAssertFalse(relaunched.browser.hasPage(desk.tabs[0]), "the Workspace that comes first was never shown")
    }

    /// A new phone finds the sync key the user's Mac shared, so choosing the
    /// folder is all it takes: no code, and the Mac's Workspace arrives.
    func testAKeyFromICloudKeychainJoinsWithNoCode() async throws {
        let desk = Desk()
        try await peerMakes(desk)
        harness.keys.delete(account: "sync-key")
        try harness.sharedKeys.store(harness.syncKey, account: "sync key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        XCTAssertEqual(model.stage, .chooseFolder)

        await model.chooseFolder(harness.picked)

        XCTAssertEqual(model.stage, .ready)
        XCTAssertTrue(model.welcoming, "setup's last step shows, as after a code")
        XCTAssertTrue(model.offeringDirect, "and asks about direct sync, since the phone joined a computer")
        XCTAssertEqual(try harness.keys.find(account: "sync-key"), harness.syncKey, "the phone keeps the key")
        try await harness.until("the Mac's Workspace arrives") {
            model.workspaces.contains { $0.id == desk.workspace }
        }
    }

    /// Back on the default browser step after a join returns to the
    /// Workspaces, and Start Browsing there brings the step back.
    func testBackFromTheDefaultBrowserStepReturnsToTheWorkspaces() async throws {
        let desk = Desk()
        try await peerMakes(desk)
        harness.keys.delete(account: "sync-key")
        try harness.sharedKeys.store(harness.syncKey, account: "sync key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        XCTAssertTrue(model.settingUp)
        await model.chooseFolder(harness.picked)
        model.welcoming = false
        XCTAssertTrue(model.offeringDefaultBrowser, "the default browser step shows")

        model.backFromDefaultBrowser()

        XCTAssertTrue(model.welcoming, "the Workspaces show again")
        XCTAssertTrue(model.showsSetup)
        XCTAssertEqual(model.stage, .ready)
        model.welcoming = false
        XCTAssertTrue(model.offeringDefaultBrowser, "and the default browser step follows them again")
    }

    /// Back on the default browser step after Use Without Syncing returns
    /// to the welcome, and closing setup again offers the step again.
    func testBackFromTheDefaultBrowserStepReturnsToTheWelcome() async throws {
        harness.keys.delete(account: "sync-key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        XCTAssertTrue(model.settingUp)
        model.settingUp = false
        XCTAssertTrue(model.offeringDefaultBrowser)

        model.backFromDefaultBrowser()

        XCTAssertTrue(model.settingUp, "the welcome shows")
        XCTAssertFalse(model.offeringDefaultBrowser)
        XCTAssertTrue(model.showsSetup)
        model.settingUp = false
        XCTAssertTrue(model.offeringDefaultBrowser, "the default browser step shows again")
    }

    /// A key in iCloud Keychain that opens nothing in the folder is another
    /// folder's, so the phone asks for the code and keeps no key.
    func testAKeyFromICloudKeychainForAnotherFolderIsNotTaken() async throws {
        try await peerMakes(Desk())
        harness.keys.delete(account: "sync-key")
        try harness.sharedKeys.store(Data(repeating: 7, count: 32), account: "sync key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })

        await model.chooseFolder(harness.picked)

        XCTAssertEqual(model.stage, .join)
        XCTAssertNil(try harness.keys.find(account: "sync-key"))
    }

    /// A phone that starts the sync shares its key, so the user's other
    /// devices find it.
    func testAStartedSyncSharesItsKey() async throws {
        harness.keys.delete(account: "sync-key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        await model.chooseFolder(harness.picked)
        XCTAssertEqual(model.stage, .start)

        model.startSync()

        let key = try XCTUnwrap(model.startedKey)
        XCTAssertEqual(try harness.sharedKeys.find(account: "sync key"), key)
    }

    /// Back from the backup key leaves the folder and drops the new key,
    /// and the phone keeps its own tabs.
    func testBackFromTheBackupKeyLeavesTheNewSync() async throws {
        harness.keys.delete(account: "sync-key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        let own = try XCTUnwrap(model.ownWorkspace?.id)
        let tab = AppHarness.id()
        _ = await model.editTree([["kind": "addTab", "parent": own, "name": "Kept", "url": blank, "id": tab]], side: .shared)
        await model.chooseFolder(harness.picked)
        model.startSync()
        XCTAssertNotNil(model.startedKey)

        model.leaveStart()

        XCTAssertEqual(model.stage, .chooseFolder, "the folder choices show again")
        XCTAssertNil(model.startedKey)
        XCTAssertNil(model.source, "the folder is left")
        XCTAssertNil(try harness.keys.find(account: "sync-key"), "the new key is dropped")
        XCTAssertTrue(model.showsSetup)
        XCTAssertEqual(model.ownWorkspace?.id, own)
        XCTAssertNotNil(model.row(tab), "the phone's own tab stays")
    }

    /// Back from the Workspaces leaves the folder as Start Over does: the
    /// key and everything taken from the folder go, and setup opens again.
    func testBackFromTheWorkspacesStartsOver() async throws {
        let desk = Desk()
        try await peerMakes(desk)
        harness.keys.delete(account: "sync-key")
        try harness.sharedKeys.store(harness.syncKey, account: "sync key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        await model.chooseFolder(harness.picked)
        XCTAssertTrue(model.welcoming)
        try await harness.until("the other device's Workspace arrives") {
            model.workspaces.contains { $0.id == desk.workspace }
        }

        model.leaveArrival()

        XCTAssertEqual(model.stage, .chooseFolder)
        XCTAssertNil(model.source)
        XCTAssertNil(try harness.keys.find(account: "sync-key"), "the key goes")
        XCTAssertFalse(model.welcoming)
        XCTAssertFalse(model.offeringDirect)
        XCTAssertFalse(model.offeringDefaultBrowser, "setup shows, and the default browser step waits for it")
        XCTAssertTrue(model.settingUp)
        XCTAssertTrue(model.showsSetup)
        try await harness.until("the phone browses on a fresh Workspace of its own") {
            model.ownWorkspace != nil && !model.workspaces.contains { $0.id == desk.workspace }
        }
        XCTAssertNil(model.row(desk.tabs[0]), "nothing taken from the folder stays")
        model.settingUp = false
        XCTAssertTrue(model.offeringDefaultBrowser, "closing setup offers the default browser step again")
    }

    /// A picked folder that looked empty and then shows another device's
    /// Sval data moves setup on to the code.
    func testAPickedFolderLookedInAgainJoinsOnceSvalDataArrives() async throws {
        harness.keys.delete(account: "sync-key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        await model.chooseFolder(harness.picked)
        XCTAssertEqual(model.stage, .start)

        await model.recheckPickedFolder()
        XCTAssertEqual(model.stage, .start, "an empty folder stays on the start step")

        try await peerMakes(Desk())
        await model.recheckPickedFolder()
        XCTAssertEqual(model.stage, .join)
    }

    /// Once Start Syncing has made a key, a later look leaves setup on the
    /// key's backup.
    func testAPickedFolderIsNotLookedInAgainOnceStarted() async throws {
        harness.keys.delete(account: "sync-key")
        let model = try await harness.launch(chosen: false, ready: { $0.ownWorkspace != nil })
        await model.chooseFolder(harness.picked)
        model.startSync()
        XCTAssertNotNil(model.startedKey)

        try await peerMakes(Desk())
        await model.recheckPickedFolder()
        XCTAssertEqual(model.stage, .start)
    }

    /// The folder is watched once however many times the app comes to the
    /// front, so one change starts one pass.
    func testStartingToWatchTwiceLeavesOneWatcher() async throws {
        _ = try await launched(with: Desk())
        let picked = harness.picked.resolvingSymlinksInPath()
        let watchers = {
            NSFileCoordinator.filePresenters.filter { $0.presentedItemURL?.resolvingSymlinksInPath() == picked }.count
        }
        XCTAssertEqual(watchers(), 1, "the launch watches the folder")
        // UIKit posts it as a cold launch's scene comes to the front.
        NotificationCenter.default.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        XCTAssertEqual(watchers(), 1)
    }
}
