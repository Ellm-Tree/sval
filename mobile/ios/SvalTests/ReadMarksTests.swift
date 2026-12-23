// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// Settings, favorites and pins read only when their document's revision
/// moved, or the Workspaces the pins show in changed, against reading them
/// whole every time.
final class ReadMarksTests: XCTestCase {
    private let device = Data(repeating: 1, count: 16)
    private var now = 1_000.0
    private let tree = SvalDocument()
    private let markup = SvalDocument()

    private func apply(_ document: SvalDocument, _ ops: String) {
        now += 1_000
        _ = try? document.applyBatch(opsJson: ops, deviceId: device, now: now)
    }

    /// What a refresh holds.
    private struct Held {
        var settings: [String: Any] = [:]
        var favorites: [Favorite] = []
        var pins: [String: [PinRow]] = [:]
    }

    /// The reads a refresh takes (`Snapshot`), over a tree that never
    /// changes, so the Workspaces are the ones given.
    private func refresh(_ held: inout Held, _ marks: inout ReadMarks, settings: SvalDocument,
                         favorites: SvalDocument, workspaces: [String: Bool]) {
        let read = Snapshot(workspaces: tree, settings: settings, favorites: favorites, markup: markup,
                            awaitsFolder: false, othersChanged: false, since: tree.revision(), shown: workspaces, marks: marks)
        marks = read.marks
        if let settings = read.settings { held.settings = settings }
        if let favorites = read.favorites { held.favorites = favorites }
        if let pins = read.pins { held.pins = pins }
    }

    private func assertWhole(_ held: Held, settings: SvalDocument, favorites: SvalDocument,
                             workspaces: [String: Bool], _ step: String) {
        XCTAssertTrue(NSDictionary(dictionary: held.settings).isEqual(to: settings.syncedSettings()), step)
        XCTAssertEqual(held.favorites, favorites.favoriteRows(), step)
        XCTAssertEqual(held.pins, favorites.pinsAll(workspaces: Array(workspaces.keys)), step)
    }

    /// After each step of a scripted run, what the gated reads hold equals
    /// a whole read.
    func testTheGatedReadsEqualWholeReads() {
        let settings = SvalDocument(), favorites = SvalDocument()
        let root = favoriteId(guid: "pins________"), mail = favoriteId(guid: "mail00000000")
        var workspaces = ["w1": false]
        var held = Held(), marks = ReadMarks()
        let steps: [(String, () -> Void)] = [
            ("nothing yet", {}),
            ("a setting", { self.apply(settings, #"[{"kind":"setSetting","key":"k","valueJson":"1"}]"#) }),
            ("a refused batch", { self.apply(settings, #"[{"kind":"remove","id":"nope"}]"#) }),
            ("the pins root and a pin", {
                self.apply(favorites, #"""
                    [{"kind":"addFavorite","favoriteKind":"folder","guid":"pins________","name":""},
                     {"kind":"addFavorite","favoriteKind":"favorite","guid":"mail00000000","parent":"\#(root)",
                      "name":"Mail","url":"https://mail.example/"}]
                    """#)
            }),
            ("a second Workspace", { workspaces["w2"] = false }),
            ("the pin kept to one Workspace", {
                self.apply(favorites, #"[{"kind":"setPinScope","id":"\#(mail)","scope":["w2"]}]"#)
            }),
            ("a Workspace becomes an agent's", { workspaces["w2"] = true }),
            ("a setting reset", { self.apply(settings, #"[{"kind":"setSetting","key":"k","valueJson":null}]"#) }),
            ("the pin renamed", { self.apply(favorites, #"[{"kind":"rename","id":"\#(mail)","name":"Post"}]"#) }),
            ("nothing changed", {}),
        ]
        for (name, step) in steps {
            step()
            refresh(&held, &marks, settings: settings, favorites: favorites, workspaces: workspaces)
            assertWhole(held, settings: settings, favorites: favorites, workspaces: workspaces, name)
        }
        XCTAssertEqual(held.pins["w2"]?.map(\.name), ["Post"], "the run reached the pin")
    }

    /// The pins are read for the Workspaces of the tree the same read
    /// brings, which the caller has yet to install.
    @MainActor
    func testThePinsAreReadForTheWorkspacesTheTreeReadBrings() {
        let favorites = SvalDocument()
        let w1 = UUID().uuidString.lowercased(), w2 = UUID().uuidString.lowercased()
        let t1 = UUID().uuidString.lowercased()
        apply(favorites, #"[{"kind":"addFavorite","favoriteKind":"folder","guid":"pins________","name":""}]"#)
        apply(tree, #"""
            [{"kind":"addWorkspace","name":"One","id":"\#(w1)"},
             {"kind":"addTab","parent":"\#(w1)","name":"Tab","url":"https://one.example/","id":"\#(t1)"},
             {"kind":"addWorkspace","name":"Two","id":"\#(w2)"}]
            """#)
        let read = Snapshot(workspaces: tree, settings: SvalDocument(), favorites: favorites, markup: markup,
                            awaitsFolder: false, othersChanged: false, since: nil, shown: ["gone": false], marks: ReadMarks())
        let store = TreeStore()
        store.install(read.tree, own: [])
        XCTAssertEqual(Set(read.workspaces.keys), Set(store.index.tops.map(\.id)))
        XCTAssertEqual(Set(read.workspaces.keys), [w1, w2])
        XCTAssertEqual(read.pins.map { Set($0.keys) }, [w1, w2])
        // A change of content alone leaves the Workspaces as they were.
        apply(tree, #"[{"kind":"rename","id":"\#(t1)","name":"Renamed"}]"#)
        let next = Snapshot(workspaces: tree, settings: SvalDocument(), favorites: favorites, markup: markup,
                            awaitsFolder: false, othersChanged: false, since: read.tree.revision, shown: read.workspaces,
                            marks: read.marks)
        XCTAssertEqual(next.workspaces, read.workspaces)
        XCTAssertNil(next.pins, "nothing the pins are read from moved")
    }
}
