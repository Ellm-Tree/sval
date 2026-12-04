// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// A Workspace's custom colour that runs to a second one: it is stored
/// with its appearance and its end, an added End takes a group's hue in
/// Start's band, End follows Start into Start's band, and the Workspace
/// sheet is given the gradient's colours to draw.
@MainActor
final class WorkspaceGradientTests: XCTestCase {
    private let start = DesktopColor.Custom(h: 262, c: 0.12, l: 0.3, mode: "dark")

    private func stored(_ custom: DesktopColor.Custom) throws -> [String: Any] {
        try XCTUnwrap(JSONSerialization.jsonObject(with: Data(custom.json.utf8)) as? [String: Any])
    }

    /// A Workspace's colour keeps its appearance and its end together.
    func testAWorkspaceColourStoresItsEnd() throws {
        let faded = ColorSection.addingEnd(to: start, draw: 0.5)
        let value = try stored(faded)
        XCTAssertEqual(Set(value.keys), ["h", "c", "l", "mode", "to"], faded.json)
        XCTAssertEqual(value["mode"] as? String, "dark")
        XCTAssertEqual(DesktopColor.Custom(faded.json), faded, "it reads back as written")
        XCTAssertNil(ColorSection.removingEnd(from: faded).to, "Remove End Color drops it")
        XCTAssertEqual(Set(try stored(ColorSection.removingEnd(from: faded)).keys), ["h", "c", "l", "mode"])
    }

    /// The angle a fade starts from is stored beside its end, read back,
    /// and dropped with the end.
    func testTheAngleTravelsWithTheEnd() throws {
        var faded = ColorSection.addingEnd(to: start, draw: 0.5)
        faded.a = 200
        XCTAssertEqual(try stored(faded)["a"] as? Int, 200)
        XCTAssertEqual(DesktopColor.Custom(faded.json)?.a, 200, "it reads back")
        let plain = ColorSection.removingEnd(from: faded)
        XCTAssertNil(plain.a, "Remove End Color drops it")
        XCTAssertNil(try stored(plain)["a"])
        XCTAssertEqual(try XCTUnwrap(DesktopColor.window(faded.json, dark: true)).angle, 200, "the sheet draws it")
    }

    /// Add End Color takes a group's hue for the draw, in Start's band.
    func testAddedEndKeepsToStartsBand() throws {
        let band = try XCTUnwrap(DesktopColor.band(h: start.h, c: start.c, l: try XCTUnwrap(start.l)))
        for draw in [0.0, 0.5, 0.9999] {
            let end = try XCTUnwrap(ColorSection.addingEnd(to: start, draw: draw).to)
            let hue = try XCTUnwrap(DesktopColor.gradientEnd(from: start, draw: draw)).h
            XCTAssertEqual(end.h, hue, accuracy: 0.05, "draw \(draw): a group's hue")
            XCTAssertEqual(DesktopColor.band(h: end.h, c: end.c, l: end.l), band, "draw \(draw): Start's band")
        }
    }

    /// Moving Start into the other band brings End along, and End's own
    /// edits leave Start alone.
    func testEndFollowsStartIntoItsBand() throws {
        let faded = ColorSection.addingEnd(to: start, draw: 0.5)
        let pale = DesktopColor.Custom(h: start.h, c: 0.05, l: 0.92, mode: "dark")
        let moved = ColorSection.setting(.start, to: pale, in: faded)
        let end = try XCTUnwrap(moved.to)
        XCTAssertEqual(DesktopColor.band(h: end.h, c: end.c, l: end.l),
                       DesktopColor.band(h: pale.h, c: pale.c, l: 0.92), "End follows Start")
        let endEdit = DesktopColor.Custom(h: 40, c: 0.1, l: end.l, mode: "dark")
        let edited = ColorSection.setting(.end, to: endEdit, in: moved)
        XCTAssertEqual(edited.h, moved.h)
        XCTAssertEqual(edited.l, moved.l)
        XCTAssertEqual(edited.to?.h, 40, "End takes its edit")
    }

    /// The Workspace sheet is given every colour the window shows, and one
    /// colour without an end.
    func testTheSheetIsGivenTheGradient() throws {
        let faded = ColorSection.addingEnd(to: start, draw: 0.5)
        for dark in [true, false] {
            let window = try XCTUnwrap(DesktopColor.window(faded.json, dark: dark))
            XCTAssertEqual(window.stops.count, 5, "dark \(dark): five places along it")
            XCTAssertEqual(window.stops[2], window.tint, "dark \(dark): the sheet's colour is its middle")
            XCTAssertEqual(try XCTUnwrap(DesktopColor.window(start.json, dark: dark)).stops.count, 1)
            XCTAssertEqual(DesktopColor.swatchStops(faded.json, dark: dark).count, 5)
            XCTAssertEqual(DesktopColor.sheet(faded.json, group: nil, dark: dark)?.stops.count, 5)
        }
    }
}
