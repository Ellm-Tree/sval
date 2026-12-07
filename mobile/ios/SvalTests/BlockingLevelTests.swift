// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// The level's lists as the desktop's settings name them, the settings a
/// change of level writes, and the includes a downloaded list pulls in.
@MainActor
final class BlockingLevelTests: XCTestCase {
    private let added = "https://filters.example.com/list.txt"
    /// `added`'s id as the desktop's `userListId` makes it.
    private let addedId = "sval-user-a3148b6ca1d88aef"

    private func custom(_ extra: [String: Any] = [:]) -> [String: Any] {
        [
            ContentBlocker.levelKey: "custom",
            ContentBlocker.customListBranch + "sval-easylist": true,
            ContentBlocker.customListBranch + "sval-hagezi-normal": true,
            ContentBlocker.customListBranch + "sval-ublock-filters": false,
            ContentBlocker.customListBranch + "sval-gone": true,
        ].merging(extra) { _, new in new }
    }

    private func addedEntry(_ url: String) -> String {
        #"{"url":"\#(url)","category":"ads"}"#
    }

    func testCustomBlocksWithTheListsItsSetTurnsOn() {
        let lists = BlockingLevel.lists(settings: custom(), allowedHere: [])
        XCTAssertEqual(lists, [
            "sval-easylist": BlockingCatalog.addresses["sval-easylist"]!,
            "sval-hagezi-normal": BlockingCatalog.addresses["sval-hagezi-normal"]!,
        ])
        XCTAssertEqual(BlockerInputs(settings: custom()).lists, lists)
    }

    func testTheCuratedLevelsUseTheDesktopsLists() {
        XCTAssertEqual(Set(BlockingLevel.lists(settings: [:], allowedHere: []).keys), Set(BlockingCatalog.balanced))
        XCTAssertEqual(Set(BlockingLevel.lists(settings: [ContentBlocker.levelKey: "strict"], allowedHere: []).keys),
                       Set(BlockingCatalog.strict))
        XCTAssertEqual(BlockingLevel.lists(settings: [ContentBlocker.levelKey: "off"], allowedHere: []), [:])
        XCTAssertTrue(Set(BlockingCatalog.balanced).isStrictSubset(of: Set(BlockingCatalog.strict)))
    }

    func testAnAddedListDownloadsOnlyOnceAllowedHere() {
        let settings = custom([
            ContentBlocker.customListBranch + addedId: true,
            ContentBlocker.userListBranch + addedId: addedEntry(added),
        ])
        XCTAssertEqual(BlockingLevel.addedId(added), addedId)
        XCTAssertNil(BlockingLevel.lists(settings: settings, allowedHere: [])[addedId])
        XCTAssertEqual(BlockingLevel.waiting(settings: settings, allowedHere: []), [AddedList(id: addedId, url: added, category: "ads")])
        XCTAssertEqual(BlockingLevel.lists(settings: settings, allowedHere: [added])[addedId], added)
        XCTAssertEqual(BlockingLevel.waiting(settings: settings, allowedHere: [added]), [])
        // Outside Custom no added list runs or waits.
        var balanced = settings
        balanced[ContentBlocker.levelKey] = "balanced"
        XCTAssertNil(BlockingLevel.lists(settings: balanced, allowedHere: [added])[addedId])
        XCTAssertEqual(BlockingLevel.waiting(settings: balanced, allowedHere: []), [])
    }

    func testAnAddedListThatIsNotAPublicAddressUnderItsOwnIdIsNone() {
        for url in ["http://filters.example.com/list.txt", "https://192.168.1.2/list.txt",
                    "https://router.local/list.txt", "https://user:pw@filters.example.com/list.txt",
                    "https://localhost/list.txt", "https://router.local./list.txt",
                    "https://0x7f.0.0.1/list.txt", "https://0177.0.0.1/list.txt",
                    "https://[::ffff:127.0.0.1]/list.txt", "https://[::1]/list.txt"] {
            let id = BlockingLevel.addedId(url)
            XCTAssertEqual(BlockingLevel.added(settings: [ContentBlocker.userListBranch + id: addedEntry(url)]), [], url)
        }
        let misfiled = [ContentBlocker.userListBranch + "sval-user-0000000000000000": addedEntry(added)]
        XCTAssertEqual(BlockingLevel.added(settings: misfiled), [])
    }

    func testChoosingACuratedLevelClearsCustomsSet() {
        let changes = BlockingLevel.choose("strict", settings: custom([ContentBlocker.customFromKey: "balanced"]))
        XCTAssertEqual(changes.map(\.key), [
            ContentBlocker.levelKey,
            ContentBlocker.customListBranch + "sval-easylist",
            ContentBlocker.customListBranch + "sval-gone",
            ContentBlocker.customListBranch + "sval-hagezi-normal",
            ContentBlocker.customFromKey,
        ])
        XCTAssertEqual(changes.first?.value as? String, "strict")
        XCTAssertTrue(changes.dropFirst().allSatisfy { $0.value == nil })
    }

    func testCustomStartsFromTheLevelsLists() {
        let settings: [String: Any] = [
            ContentBlocker.levelKey: "strict",
            ContentBlocker.customListBranch + "sval-oisd-big": true,
        ]
        let changes = BlockingLevel.customize(settings: settings)
        var after = settings
        for change in changes { after[change.key] = change.value }
        XCTAssertEqual(BlockingLevel.level(settings: after), "custom")
        XCTAssertEqual(after[ContentBlocker.customFromKey] as? String, "strict")
        XCTAssertEqual(BlockingLevel.customSet(settings: after), Set(BlockingCatalog.strict))
        XCTAssertEqual(BlockingLevel.customize(settings: custom()).count, 0)
    }

    /// An allowed added list downloads through the fetch that follows no
    /// redirect, and the allowance lasts across launches.
    func testAnAllowedAddedListDownloadsWithoutRedirects() async throws {
        let directory = try temporaryDirectory(self), stores = try temporaryDirectory(self)
        let suite = "blocking-level-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        addTeardownBlock { UserDefaults().removePersistentDomain(forName: suite) }
        let plain = ListFiles([:]), own = ListFiles([added: "||added.example^\n"])
        let blocker = ContentBlocker(directory: directory, download: { plain.download($0, $1) },
                                     downloadAdded: { own.download($0, $1) }, stores: stores, defaults: defaults)
        blocker.allowHere(added)
        let settings: [String: Any] = [
            ContentBlocker.levelKey: "custom",
            ContentBlocker.customListBranch + addedId: true,
            ContentBlocker.userListBranch + addedId: addedEntry(added),
        ]
        blocker.update(BlockerInputs(settings: settings, allowedHere: blocker.allowedHere))
        await blocker.settled()
        XCTAssertEqual(own.requests, [added])
        XCTAssertFalse(plain.requests.contains(added))
        XCTAssertFalse(blocker.rules.lists.isEmpty, "the added list was not compiled")
        let next = ContentBlocker(directory: directory, download: { _, _ in .failed }, stores: stores, defaults: defaults)
        XCTAssertEqual(next.allowedHere, [added])
    }

    // MARK: Custom Lists

    func testSwitchingAListUnderACuratedLevelStartsCustomFromIt() {
        let changes = BlockingLevel.setList("sval-oisd-big", on: true, settings: [ContentBlocker.levelKey: "balanced"])
        var after: [String: Any] = [ContentBlocker.levelKey: "balanced"]
        for change in changes { after[change.key] = change.value }
        XCTAssertEqual(BlockingLevel.level(settings: after), "custom")
        XCTAssertEqual(BlockingLevel.customSet(settings: after), Set(BlockingCatalog.balanced + ["sval-oisd-big"]))
        XCTAssertEqual(Set(changes.map(\.key)).count, changes.count, "a key was written twice")

        let off = BlockingLevel.setList("sval-easylist", on: false, settings: custom())
        XCTAssertEqual(off.map(\.key), [ContentBlocker.customListBranch + "sval-easylist"])
        XCTAssertNil(off[0].value)
    }

    func testAnAddedListIsStoredAsTheDesktopStoresIt() throws {
        let add = try XCTUnwrap(BlockingLevel.addList(" HTTPS://Filters.Example.com:443 ", category: "trackers",
                                                      settings: custom()))
        XCTAssertEqual(add.url, "https://filters.example.com/")
        var after = custom()
        for change in add.changes { after[change.key] = change.value }
        let id = BlockingLevel.addedId("https://filters.example.com/")
        XCTAssertEqual(BlockingLevel.added(settings: after),
                       [AddedList(id: id, url: "https://filters.example.com/", category: "trackers")])
        XCTAssertTrue(BlockingLevel.customSet(settings: after).contains(id))
        XCTAssertEqual(BlockingLevel.lists(settings: after, allowedHere: [add.url])[id], add.url)

        for change in BlockingLevel.removeList(id, settings: after) { after[change.key] = change.value }
        XCTAssertEqual(BlockingLevel.added(settings: after), [])
        XCTAssertFalse(BlockingLevel.customSet(settings: after).contains(id))
    }

    func testOnlyAPublicHttpsAddressIsAdded() {
        for text in ["http://filters.example.com/list.txt", "https://router.local/list.txt", "not an address",
                     "https://bücher.example.com/list.txt"] {
            XCTAssertNil(BlockingLevel.addList(text, category: "ads", settings: [:]), text)
        }
        XCTAssertEqual(BlockingLevel.normalizedAddress("https://Lists.Example.com/A.txt?x=1"),
                       "https://lists.example.com/A.txt?x=1")
    }

    func testThePageShowsTheLevelsListsUnderACuratedLevel() {
        XCTAssertEqual(BlockingLevel.shownOn(settings: [ContentBlocker.levelKey: "strict"]), Set(BlockingCatalog.strict))
        XCTAssertEqual(BlockingLevel.shownOn(settings: custom()), ["sval-easylist", "sval-hagezi-normal", "sval-gone"])
    }

    func testEveryListHasAnAddressAndACategory() {
        let categories = Set(BlockingCatalog.categories.map(\.id))
        for list in BlockingCatalog.lists {
            XCTAssertNotNil(BlockingCatalog.addresses[list.id], list.id)
            XCTAssertTrue(categories.contains(list.category), list.id)
        }
        XCTAssertEqual(Set(BlockingCatalog.lists.map(\.id)), Set(BlockingCatalog.addresses.keys))
    }

    /// The classification of each address is the Rust library's
    /// (`is_public_address`, tested there).
    func testAServerOnThisDeviceIsNotAsked() {
        XCTAssertFalse(ContentBlocker.resolvesPublic("localhost"))
    }
}
