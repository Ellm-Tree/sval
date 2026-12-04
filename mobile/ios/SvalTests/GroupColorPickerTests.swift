// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// A group's custom colour in the iPhone's picker: Hue, Intensity and
/// Shade write a colour of its own lightness, Start and End choose which
/// of its two colours they edit, and End is added and removed as the
/// desktop's picker does it.
@MainActor
final class GroupColorPickerTests: XCTestCase {
    private let start = DesktopColor.Custom(h: 100, c: 0.1, l: 0.5)

    private func stored(_ custom: DesktopColor.Custom) throws -> [String: Any] {
        try XCTUnwrap(JSONSerialization.jsonObject(with: Data(custom.json.utf8)) as? [String: Any])
    }

    /// Hue, Intensity and Shade each write `{h, c, l}`.
    func testTheSlidersWriteALightness() throws {
        let hue = try XCTUnwrap(ColorSection.moved(start, h: 200, c: 0.1, shade: nil, mode: nil))
        let intensity = try XCTUnwrap(ColorSection.moved(start, h: 100, c: 0.05, shade: nil, mode: nil))
        let shades = DesktopColor.shades(h: start.h, c: start.c)
        let shade = DesktopColor.Custom(h: start.h, c: start.c, l: try XCTUnwrap((shades.deep + shades.pale).first))
        for custom in [hue, intensity, shade] {
            XCTAssertEqual(Set(try stored(custom).keys), ["h", "c", "l"], custom.json)
        }
        XCTAssertEqual(try stored(hue)["h"] as? Double, 200)
        XCTAssertEqual(try stored(intensity)["c"] as? Double, 0.05)
    }

    /// Add End Color gives End a hue at least 60° round the wheel from
    /// Start's, where the draw puts it, at Start's lightness and chroma; a
    /// grey Start gives End a colour.
    func testAddingEndFollowsTheDraw() throws {
        for (draw, hue) in [(0.0, 160.0), (0.5, 280.0)] {
            let end = try XCTUnwrap(ColorSection.addingEnd(to: start, draw: draw).to)
            XCTAssertEqual(end.h, hue, accuracy: 0.05, "draw \(draw)")
            XCTAssertEqual(end.l, 0.5)
            XCTAssertLessThanOrEqual(end.c, start.c)
            XCTAssertGreaterThan(end.c, 0)
        }
        let last = try XCTUnwrap(ColorSection.addingEnd(to: start, draw: 0.9999).to)
        let apart = abs((last.h - start.h + 540).truncatingRemainder(dividingBy: 360) - 180)
        XCTAssertGreaterThanOrEqual(apart, 59.95, "the arc's far end")
        let grey = try XCTUnwrap(ColorSection.addingEnd(to: DesktopColor.Custom(h: 100, c: 0.01, l: 0.5), draw: 0.5).to)
        XCTAssertEqual(grey.c, 0.12, accuracy: 1e-9, "a grey Start's End takes a colour")
        let added = ColorSection.addingEnd(to: start, draw: 0.5)
        XCTAssertEqual(DesktopColor.Custom(added.json), added, "the gradient is stored and read back whole")
        XCTAssertEqual(Set(try stored(added).keys), ["h", "c", "l", "to"])
    }

    /// Remove End Color leaves Start alone.
    func testRemovingEndDropsIt() throws {
        let added = ColorSection.addingEnd(to: start, draw: 0.5)
        let removed = ColorSection.removingEnd(from: added)
        XCTAssertNil(removed.to)
        XCTAssertEqual(Set(try stored(removed).keys), ["h", "c", "l"])
        XCTAssertEqual(removed, start)
    }

    /// Start edits the first colour and End the second, each leaving the
    /// other as it was.
    func testStartAndEndEditTheirOwnColour() throws {
        let whole = ColorSection.addingEnd(to: start, draw: 0.5)
        let end = try XCTUnwrap(whole.to)
        XCTAssertEqual(ColorSection.end(.start, of: whole), start)
        XCTAssertEqual(ColorSection.end(.end, of: whole), DesktopColor.Custom(h: end.h, c: end.c, l: end.l))
        let next = DesktopColor.Custom(h: 30, c: 0.08, l: 0.6)
        let endEdited = ColorSection.setting(.end, to: next, in: whole)
        XCTAssertEqual(endEdited.to, DesktopColor.Custom.End(h: 30, c: 0.08, l: 0.6))
        XCTAssertEqual(ColorSection.end(.start, of: endEdited), start)
        let startEdited = ColorSection.setting(.start, to: next, in: whole)
        XCTAssertEqual(ColorSection.end(.start, of: startEdited), next)
        XCTAssertEqual(startEdited.to, end)
        XCTAssertEqual(ColorSection.end(.end, of: start), start, "End is Start's until there is one")
    }

    /// Gradient Angle lands on each 45° from within 4° and on whole degrees
    /// elsewhere, as the desktop's ring does.
    func testTheAngleSnapsAsTheRingDoes() {
        XCTAssertEqual(ColorSection.snap(42).angle, 45)
        XCTAssertEqual(ColorSection.snap(42).snap, 45, "a snap ticks")
        XCTAssertEqual(ColorSection.snap(49).angle, 45)
        XCTAssertEqual(ColorSection.snap(37).angle, 37)
        XCTAssertNil(ColorSection.snap(37).snap, "elsewhere no tick")
        XCTAssertEqual(ColorSection.snap(120.4).angle, 120)
        XCTAssertEqual(ColorSection.snap(357).angle, 0, "near the top lands on 0°")
        XCTAssertEqual(ColorSection.snap(0).angle, 0)
    }

    /// A turned gradient stores its angle as a whole number beside its
    /// end, and Remove End Color drops it.
    func testTheAngleIsStoredAndDroppedWithTheEnd() throws {
        let faded = ColorSection.turning(ColorSection.addingEnd(to: start, draw: 0.5), to: 200)
        XCTAssertEqual(try stored(faded)["a"] as? Int, 200)
        XCTAssertEqual(Set(try stored(faded).keys), ["h", "c", "l", "to", "a"])
        let plain = ColorSection.removingEnd(from: faded)
        XCTAssertNil(plain.a)
        XCTAssertEqual(Set(try stored(plain).keys), ["h", "c", "l"])
    }

    /// With no angle stored, Gradient Angle shows where the corner-to-corner
    /// drawing starts: the top of the leading edge.
    func testWithNoAngleTheSliderShowsTheCorner() {
        let faded = ColorSection.addingEnd(to: start, draw: 0.5)
        XCTAssertEqual(ColorSection.angle(of: faded, rightToLeft: false), 315)
        XCTAssertEqual(ColorSection.angle(of: faded, rightToLeft: true), 45)
        XCTAssertEqual(ColorSection.angle(of: ColorSection.turning(faded, to: 90), rightToLeft: true), 90)
    }
}
