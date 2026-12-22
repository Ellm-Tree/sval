// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit

/// A coloured group's block, or the part of it one view draws: one colour,
/// or a gradient laid over the group's whole block, so the pieces that
/// draw a block, each section's and the card of the row in front, join
/// into one gradient (`SvalPanel._placeGradients`). A `CAGradientLayer`
/// spans its own view alone, and a block is drawn by several views, so
/// each lays its gradient over the block's whole extent and clips it to
/// its own corners.
final class BlockFillView: UIView {
    /// A view, since UIKit animates a view's frame along with those around
    /// it, and a layer added by hand jumps to its last size.
    private let gradient = GradientView()
    /// The group whose block this view draws part of.
    private(set) var group: String?
    private var stops: [UInt32] = []
    /// The angle the gradient starts from, clockwise from up, or nil for
    /// corner to corner.
    private var angle: Int?
    /// Whether the gradient has been laid for this group and these colours.
    /// Until then it has no place to move from.
    private var laid = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        layer.masksToBounds = true
        gradient.isHidden = true
        addSubview(gradient)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// Fills the view with `stops`, one colour or a gradient's, as part of
    /// `group`'s block.
    func paint(_ stops: [UInt32], group: String?, alpha: CGFloat = 1, angle: Int? = nil) {
        laid = laid && self.stops == stops && self.group == group && self.angle == angle
        self.angle = angle
        self.stops = stops
        self.group = group
        layer.opacity = Float(alpha)
        BlockExtents.track(self)
        refit()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        refit()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        refit()
    }

    /// Lays the gradient over the group's whole block, moving it there in
    /// step with an animation the block is moving in.
    func refit() {
        guard stops.count > 1 else {
            laid = false
            gradient.isHidden = true
            backgroundColor = stops.first.map { UIColor(Color(hex: $0)) }
            return
        }
        backgroundColor = .clear
        gradient.isHidden = false
        let extent = group.flatMap { BlockExtents.extent(of: $0, in: self) } ?? bounds
        let line = angle.map { Self.line(at: $0, size: extent.size) }
            ?? Self.cornerToCorner(rightToLeft: effectiveUserInterfaceLayoutDirection == .rightToLeft)
        if laid {
            gradient.lay(stops, over: extent, from: line.start, to: line.end)
        } else {
            UIView.performWithoutAnimation { gradient.lay(stops, over: extent, from: line.start, to: line.end) }
            laid = !extent.isEmpty
        }
    }

    /// The start and end of a gradient from the top of the leading edge to
    /// the bottom of the trailing one, laid as CSS lays `to bottom right`:
    /// the other two corners take the middle colour. `CAGradientLayer` lays
    /// its colours in unit space and stretches them to its bounds, so the
    /// corners themselves give that line at any size.
    static func cornerToCorner(rightToLeft: Bool) -> (start: CGPoint, end: CGPoint) {
        rightToLeft ? (CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1)) : (CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1))
    }

    /// The start and end of a gradient that starts on the side `angle`
    /// points to from the centre, clockwise from up, as CSS lays
    /// `linear-gradient(<angle + 180>deg, ...)`: its line runs through the
    /// centre, `|w·sinθ| + |h·cosθ|` long in points, with its colours at
    /// right angles to it in points. `CAGradientLayer` lays its colours at
    /// right angles to its line in unit space and then stretches them to
    /// its bounds, so the line is given in unit space along `(w·dx, h·dy)`
    /// and scaled so each colour lands where CSS puts it.
    static func line(at angle: Int, size: CGSize) -> (start: CGPoint, end: CGPoint) {
        let w = max(size.width, 1), h = max(size.height, 1)
        let theta = Double((angle + 180) % 360) * .pi / 180
        let (dx, dy) = (sin(theta), -cos(theta))
        let length = abs(w * dx) + abs(h * dy)
        let v = (x: w * dx, y: h * dy)
        let k = length / (v.x * v.x + v.y * v.y) / 2
        return (CGPoint(x: 0.5 - k * v.x, y: 0.5 - k * v.y), CGPoint(x: 0.5 + k * v.x, y: 0.5 + k * v.y))
    }
}

/// A gradient as a view.
private final class GradientView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    func lay(_ stops: [UInt32], over frame: CGRect, from start: CGPoint, to end: CGPoint) {
        guard let layer = layer as? CAGradientLayer else { return }
        self.frame = frame
        layer.colors = stops.map { UIColor(Color(hex: $0)).cgColor }
        layer.startPoint = start
        layer.endPoint = end
    }
}

/// Where each coloured group's whole block lies in the list or grid, which
/// the gradient of a card in it spans (`GroupBoxLayout.frame(of:)`).
@MainActor
enum BlockExtents {
    /// The list or grid the blocks are drawn in, and its blocks' extents in
    /// its content.
    static weak var space: UIView?
    static var provider: ((String) -> CGRect?)?

    private static let views = NSHashTable<BlockFillView>.weakObjects()

    static func track(_ view: BlockFillView) {
        views.add(view)
    }

    /// The block of `group` in `view`'s coordinates, or nil outside the
    /// list or grid.
    static func extent(of group: String, in view: UIView) -> CGRect? {
        guard let space, view.isDescendant(of: space), let rect = provider?(group), !rect.isEmpty else { return nil }
        return space.convert(rect, to: view)
    }

    /// Lays every gradient in `groups` again, once a piece of their blocks
    /// has moved or changed size.
    static func refit(_ groups: Set<String>) {
        guard !groups.isEmpty else { return }
        for view in views.allObjects where view.group.map(groups.contains) == true {
            view.refit()
        }
    }
}

/// The fill of a group's block in SwiftUI: a card in it, as the row in
/// front's, laid on the group's gradient.
struct BlockFill: UIViewRepresentable {
    let stops: [UInt32]
    let group: String?
    /// The angle the gradient starts from, or nil for corner to corner.
    var angle: Int?

    func makeUIView(context: Context) -> BlockFillView { BlockFillView() }

    func updateUIView(_ view: BlockFillView, context: Context) {
        view.paint(stops, group: group, angle: angle)
    }
}

extension View {
    /// Sets the view on `backing`, a solid colour its text reads on, when
    /// its group's block is backed (`data-sval-backed`).
    @ViewBuilder func backed(_ backing: Color?) -> some View {
        if let backing {
            padding(.horizontal, 4)
                .background(backing, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        } else {
            self
        }
    }
}
