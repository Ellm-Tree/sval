// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import XCTest
@testable import Sval

/// A group's box in the list and the grid: one box behind everything the
/// group holds.
@MainActor
final class GroupBoxLookTests: XCTestCase {
    private func section(_ id: String, _ groups: [(String, GroupLayer)]) -> TreeSection {
        TreeSection(id: id, container: id, depth: groups.count, groups: groups.map(\.0), header: nil, lines: [],
                    layers: groups.map(\.1))
    }

    /// News, holding two feeds and nothing after them.
    private var news: [TreeSection] {
        [section("a", [("news", GroupLayer(tint: "yellow", top: true, bottom: false))]),
         section("b", [("news", GroupLayer(tint: "yellow", top: false, bottom: false)),
                       ("one", GroupLayer(tint: "red", top: true, bottom: true))]),
         section("c", [("news", GroupLayer(tint: "yellow", top: false, bottom: true)),
                       ("two", GroupLayer(tint: "blue", top: true, bottom: true))])]
    }

    /// A group with groups inside it has one box, from its first section to
    /// its last, before the boxes inside it.
    func testAGroupHasOneBoxAroundTheGroupsInIt() {
        for list in [true, false] {
            let boxes = GroupBox.all(news, list: list)
            XCTAssertEqual(boxes.map(\.id), ["news", "one", "two"])
            XCTAssertEqual(boxes.map(\.first), [0, 1, 2])
            XCTAssertEqual(boxes.map(\.last), [2, 1, 2])
            XCTAssertEqual(boxes.map(\.nested), [0, 1, 1])
        }
    }

    /// A list box keeps room below a nested one that ends it, which the
    /// section adds under its last row, and beside it.
    func testAListBoxKeepsRoomAroundTheOneInside() {
        let boxes = GroupBox.all(news, list: true)
        let room = ListMetrics.roomBelow(news[2].layers)
        XCTAssertEqual(room, ListMetrics.nestBottom - WorkspaceSheet.cardGap)
        let first = CGRect(x: 0, y: 4, width: 400, height: 48)
        let last = CGRect(x: 0, y: 100, width: 400, height: 48 + room)
        let outer = boxes[0].frame(from: first, to: last, list: true)
        let inner = boxes[2].frame(from: last, to: last, list: true)
        XCTAssertEqual(outer, CGRect(x: 16, y: 4, width: 368, height: 144 + room))
        XCTAssertEqual(inner.minX, 40)
        XCTAssertEqual(inner.minY, 103)
        XCTAssertEqual(outer.maxY - inner.maxY, ListMetrics.nestBottom)
        XCTAssertEqual(outer.maxX - inner.maxX, ListMetrics.nestTrailing)
    }

    /// A section adds no room below where no nested block ends its parent.
    func testASectionAddsRoomOnlyWhereANestedBlockEndsItsParent() {
        XCTAssertEqual(ListMetrics.roomBelow([GroupLayer(tint: "yellow", top: false, bottom: true)]), 0)
        XCTAssertEqual(ListMetrics.roomBelow(news[1].layers), 0)
    }

    /// A group without a colour is filled in the grid. In the list it has a
    /// rail alone, and takes no room from a coloured group inside it.
    func testOnlyTheGridFillsAPlainGroup() {
        let plain = [section("a", [("g", GroupLayer(tint: nil, top: true, bottom: true)),
                                   ("h", GroupLayer(tint: "red", top: true, bottom: true))])]
        for list in [true, false] {
            let boxes = GroupBox.all(plain, list: list)
            XCTAssertEqual(boxes.map(\.id), ["g", "h"])
            XCTAssertEqual(boxes.map(\.nested), [0, list ? 0 : 1])
            let look = GroupBoxLook(boxes[0], radius: 12, list: list, theme: Theme(.light))
            XCTAssertEqual(look.plain == nil, list)
            XCTAssertNil(look.edge)
        }
    }

    /// A rail runs under its group's chevron from the foot of the group's
    /// row to inside the box's foot, and has no length in a closed group.
    func testARailRunsBesideTheGroupsTabs() {
        let box = GroupBox.all(news, list: true)[0]
        let rail = GroupRail(box, top: 48, theme: Theme(.light))
        XCTAssertEqual(rail.frame(in: CGSize(width: 300, height: 200), rightToLeft: false),
                       CGRect(x: 18, y: 48, width: 2, height: 144))
        XCTAssertEqual(rail.frame(in: CGSize(width: 300, height: 200), rightToLeft: true).maxX, 282)
        XCTAssertEqual(rail.frame(in: CGSize(width: 300, height: 48), rightToLeft: false).height, 0)
    }

    /// A plain group in a coloured one takes its colour for the rail.
    func testAPlainGroupsRailTakesTheColourAroundIt() {
        let boxes = GroupBox.all([section("a", [("g", GroupLayer(tint: "red", top: true, bottom: true)),
                                                ("h", GroupLayer(tint: nil, top: true, bottom: true))])], list: true)
        XCTAssertEqual(boxes.map(\.ground?.rawValue), ["red", "red"])
    }

    /// A grid box closing inside another ends a box's bottom room above
    /// it, and the outer box ends the row gap above the section's end.
    func testClosingGridBoxesStepUp() {
        let boxes = GroupBox.all(news, list: false)
        XCTAssertEqual(boxes.map(\.bottom), [GridMetrics.rowGap, GridMetrics.rowGap, GridMetrics.rowGap + GridMetrics.boxBottom])
    }

    /// A closed group's box, shorter than two corners, rounds to a
    /// capsule; a taller box keeps its corners.
    func testAClosedBoxIsACapsule() {
        let boxes = GroupBox.all(news, list: false)
        XCTAssertEqual(boxes[0].radius(CGRect(x: 0, y: 0, width: 360, height: 38), list: false), 19)
        XCTAssertEqual(boxes[0].radius(CGRect(x: 0, y: 0, width: 360, height: 200), list: false), 22)
        XCTAssertEqual(boxes[1].radius(CGRect(x: 0, y: 0, width: 340, height: 200), list: false), 18)
    }

    /// A box in another theme has other attributes, so a Workspace
    /// recoloured or an appearance switched with the sheet open draws the
    /// boxes again.
    func testABoxInAnotherThemeHasOtherAttributes() {
        let box = GroupBox.all(news, list: true)[0]
        func attributes(_ theme: Theme) -> GroupBoxAttributes {
            let attributes = GroupBoxAttributes(forDecorationViewOfKind: "group|news", with: IndexPath(item: 0, section: 0))
            attributes.group = box.id
            attributes.look = GroupBoxLook(box, radius: 12, list: true, theme: theme)
            return attributes
        }
        let light = attributes(Theme(.light, tint: "cyan"))
        XCTAssertEqual(light, attributes(Theme(.light, tint: "cyan")))
        XCTAssertNotEqual(light, attributes(Theme(.dark, tint: "cyan")))
        XCTAssertEqual(light.copy() as? GroupBoxAttributes, light)
    }
}
