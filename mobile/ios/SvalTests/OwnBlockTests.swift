// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import XCTest
@testable import Sval

/// A group colour with a lightness of its own, as the desktop stores one,
/// and one that fades into a second colour, drawn through the desktop's
/// maths: the same block on every surface, text on its own side, and a
/// backing where no text reads on the whole block.
@MainActor
final class OwnBlockTests: XCTestCase {
    private let deep = #"{"c":0.1,"h":145,"l":0.32}"#
    private let pale = #"{"c":0.08,"h":95,"l":0.9}"#
    private let fade = #"{"c":0.1,"h":250,"l":0.42,"to":{"c":0.12,"h":330,"l":0.4}}"#
    /// From a pale colour to a deep one: neither light nor dark text reads
    /// on both ends.
    private let split = #"{"c":0.05,"h":20,"l":0.95,"to":{"c":0.05,"h":20,"l":0.15}}"#

    private func ui(_ hex: UInt32) -> UIColor { UIColor(Color(hex: hex)) }

    private func ratio(_ ink: UInt32, on fill: UInt32) throws -> Double {
        try XCTUnwrap(DesktopColor.ratio(ui(ink), on: ui(fill)))
    }

    /// Presets and a colour that steps from its window keep their own
    /// drawing; a colour of its own lightness is a block of its own.
    func testOnlyAColourOfItsOwnLightnessIsAnOwnBlock() {
        for stepped in TintPreset.allCases.map(\.rawValue) + [#"{"c":0.1,"h":145}"#] {
            XCTAssertNil(DesktopColor.ownBlock(stepped), stepped)
        }
        for own in [deep, pale, fade, split] {
            XCTAssertNotNil(DesktopColor.ownBlock(own), own)
        }
    }

    /// The block is the colour itself, the same over a dark window and a
    /// light one, and one colour until it has a second.
    func testAnOwnBlockIsTheSameOnEverySurface() throws {
        let tint = try XCTUnwrap(WorkspaceTint(rawValue: deep))
        let onDark = GroupBlock.fill(tint, dark: true, surface: 0.215)
        XCTAssertEqual(onDark.count, 1)
        XCTAssertEqual(onDark, GroupBlock.fill(tint, dark: false, surface: 0.962))
        XCTAssertNotEqual(GroupBlock.fill(tint, dark: true, surface: 0.215, selected: true), onDark,
                          "the row in front lifts off the block")
    }

    /// A second colour gives the stops of one gradient from the first to
    /// the second.
    func testASecondColourIsAGradient() throws {
        let own = try XCTUnwrap(DesktopColor.ownBlock(fade))
        XCTAssertGreaterThan(own.rest.count, 2)
        XCTAssertNotEqual(own.rest.first, own.rest.last)
        XCTAssertEqual(own.selected.count, own.rest.count)
        let plain = try XCTUnwrap(DesktopColor.ownBlock(deep))
        XCTAssertEqual(plain.rest.count, 1)
    }

    /// The text takes the side that reads on the block: light on a deep
    /// colour, dark on a pale one, at the body target over every stop.
    func testTheTextTakesTheBlocksOwnSide() throws {
        let white: UInt32 = 0xFFFFFF, black: UInt32 = 0x000000
        for (stored, light) in [(deep, true), (pale, false), (fade, true)] {
            let own = try XCTUnwrap(DesktopColor.ownBlock(stored))
            XCTAssertNil(own.backing, "\(stored) reads without a backing")
            let towardWhite = try ratio(own.text, on: black) > ratio(own.text, on: white)
            XCTAssertEqual(towardWhite, light, "\(stored): the text's side")
            for stop in own.rest + own.selected {
                XCTAssertGreaterThanOrEqual(try ratio(own.text, on: stop), 4.5, "\(stored): the text on each stop")
            }
        }
    }

    /// A block no one text reads on is backed: its text sits on a solid
    /// colour the text reads on.
    func testABlockNoTextReadsOnIsBacked() throws {
        let own = try XCTUnwrap(DesktopColor.ownBlock(split))
        let backing = try XCTUnwrap(own.backing, "backed")
        XCTAssertGreaterThanOrEqual(try ratio(own.text, on: backing), 4.5)
    }

    /// A wide block's gradient, as drawn, runs from the top of the leading
    /// edge to the bottom of the trailing one, mirrored right to left, with
    /// the other two corners on the middle colour, as CSS's
    /// `to bottom right` lays it. The colours are read from the drawn
    /// pixels, since the line's ends alone do not say how the layer
    /// stretches them.
    @MainActor
    func testTheGradientRunsCornerToCorner() {
        let (w, h) = (300, 60)
        for rightToLeft in [false, true] {
            let view = BlockFillView(frame: CGRect(x: 0, y: 0, width: w, height: h))
            view.semanticContentAttribute = rightToLeft ? .forceRightToLeft : .forceLeftToRight
            view.paint([0x000000, 0xFFFFFF], group: nil)
            view.layoutIfNeeded()
            let grey = rendered(view, width: w, height: h)
            let (leading, trailing) = rightToLeft ? (w - 1, 0) : (0, w - 1)
            let centre = grey(w / 2, h / 2)
            XCTAssertLessThan(grey(leading, 0), 10, "starts at the top of the leading edge")
            XCTAssertGreaterThan(grey(trailing, h - 1), 245, "ends at the bottom of the trailing edge")
            // CSS puts the middle colour on the line between the other two
            // corners, wherever the box's sides lie.
            for step in 0...10 {
                let x = leading + (trailing - leading) * step / 10
                let y = (h - 1) - (h - 1) * step / 10
                XCTAssertEqual(Int(grey(x, y)), Int(centre), accuracy: 4, "(\(x), \(y)) is on the middle colour")
            }
        }
    }

    /// A gradient with an angle, as drawn, lays each colour where CSS's
    /// `linear-gradient(<angle + 180>deg, ...)` does: every point CSS gives
    /// one place along the line shows one colour, and the start is on the
    /// side the angle points to.
    @MainActor
    func testTheGradientRunsAtItsAngle() {
        let (w, h) = (300, 60)
        for angle in [0, 30, 90, 200, 315] {
            let view = BlockFillView(frame: CGRect(x: 0, y: 0, width: w, height: h))
            view.paint([0x000000, 0xFFFFFF], group: nil, angle: angle)
            view.layoutIfNeeded()
            let grey = rendered(view, width: w, height: h)
            let theta = Double((angle + 180) % 360) * .pi / 180
            let (dx, dy) = (sin(theta), -cos(theta))
            let length = abs(Double(w) * dx) + abs(Double(h) * dy)
            var levels: [Int] = []
            for t in [0.1, 0.5, 0.9] {
                var seen: [Int] = []
                for across in stride(from: -150.0, through: 150.0, by: 15) {
                    // The nearest pixel: the maths lands a hair either side
                    // of a whole number, and truncating would read two rows
                    // where the line runs along one.
                    let x = Int((Double(w) / 2 + (t - 0.5) * length * dx - across * dy).rounded())
                    let y = Int((Double(h) / 2 + (t - 0.5) * length * dy + across * dx).rounded())
                    guard x >= 0, x < w, y >= 0, y < h else { continue }
                    seen.append(Int(grey(x, y)))
                }
                XCTAssertFalse(seen.isEmpty, "\(angle)°: points at \(t)")
                XCTAssertLessThanOrEqual((seen.max() ?? 0) - (seen.min() ?? 0), 6,
                                         "\(angle)°: one colour across the line at \(t)")
                levels.append(seen.first ?? 0)
            }
            XCTAssertLessThan(levels[0], levels[1], "\(angle)°: it starts on the angle's side")
            XCTAssertLessThan(levels[1], levels[2], "\(angle)°: and ends across from it")
        }
    }

    /// A gradient keeps to its view's size while the view is animated, and
    /// its line turns with it, so a group's fill and outline close as one.
    @MainActor
    func testTheGradientMovesWithItsView() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.isHidden = false
        defer { window.isHidden = true }
        let view = BlockFillView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        window.addSubview(view)
        view.paint([0x000000, 0xFFFFFF], group: nil, angle: 30)
        view.layoutIfNeeded()
        let gradient = try XCTUnwrap(view.layer.sublayers?.compactMap { $0 as? CAGradientLayer }.first)
        let open = gradient.startPoint
        try await Task.sleep(for: .milliseconds(100))
        UIView.animate(withDuration: 2, delay: 0, options: .curveLinear) {
            view.frame.size.height = 100
            view.paint([0x000000, 0xFFFFFF], group: nil, angle: 30)
        }
        let closed = gradient.startPoint
        try await Task.sleep(for: .milliseconds(700))
        let (box, fill) = try (XCTUnwrap(view.layer.presentation()), XCTUnwrap(gradient.presentation()))
        XCTAssertGreaterThan(box.bounds.height, 110, "the view is still closing")
        XCTAssertLessThan(box.bounds.height, 390)
        XCTAssertEqual(fill.frame.height, box.bounds.height, accuracy: 1)
        XCTAssertGreaterThan(fill.startPoint.x, min(open.x, closed.x))
        XCTAssertLessThan(fill.startPoint.x, max(open.x, closed.x))
    }

    /// The grey of each pixel of `view` drawn at one point per pixel, from
    /// the top left.
    @MainActor
    private func rendered(_ view: UIView, width: Int, height: Int) -> (Int, Int) -> UInt8 {
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        view.layer.render(in: context)
        // The context owns its buffer and frees it with the context, so the
        // pixels are copied out before it goes.
        let pixels = Array(UnsafeBufferPointer(
            start: context.data!.assumingMemoryBound(to: UInt8.self), count: width * height))
        return { x, y in pixels[y * width + x] }
    }
}
