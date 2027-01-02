// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// The upright bar's four capsules, open or folded into the pill. It has
/// no animatable data, so a fold redraws it once and SwiftUI animates each
/// capsule's frame from one layout to the other. The
/// geometry is round 6's Glass Merging demo, which Design made the
/// reference: at rest, Back and Forward (80pt), or Back alone as a 48pt
/// circle while Forward has nowhere to go, the address, then New Tab
/// and the Workspace button as 48pt circles, 8pt from the sides and 6pt
/// apart; folded, all four inside one smaller pill (`BarShape.pill`) at
/// the centre, its foot on the open bar's, Back and the address at its
/// start, New Tab and the Workspace button at its end.
///
/// At the accessibility text sizes the open bar is two rows
/// ([`BarShape`]): the address across the top, as tall as its text, and
/// under it Back and Forward at the start and New Tab and the Workspace
/// button at the end. Its pill is as tall as the address and wider.
struct GlassFold<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// A line of the address's text, which is `.subheadline`.
    @ScaledMetric(relativeTo: .subheadline) private var line: CGFloat = BarShape.line
    let folded: Bool
    /// Whether Forward shows beside Back, which it does only while it has
    /// a page to go to. Without it, Back is a circle and the address takes
    /// the room.
    let forward: Bool
    let content: ([CGRect], Bool, BarShape) -> Content

    init(folded: Bool, forward: Bool, @ViewBuilder content: @escaping ([CGRect], Bool, BarShape) -> Content) {
        self.folded = folded
        self.forward = forward
        self.content = content
    }

    static func rest(width: Double, shape: BarShape = .standard, forward: Bool) -> [CGRect] {
        guard shape.tall else {
            let nav: Double = forward ? 80 : 48
            let address = width - 8 - nav - 6 - 48 - 6 - 48 - 6 - 8
            return [CGRect(x: 8, y: 0, width: nav, height: 48), CGRect(x: 14 + nav, y: 0, width: address, height: 48),
                    CGRect(x: 20 + nav + address, y: 0, width: 48, height: 48),
                    CGRect(x: 74 + nav + address, y: 0, width: 48, height: 48)]
        }
        let side = shape.control
        let y = shape.address + 6
        return [CGRect(x: 8, y: y, width: forward ? side * 2 - 16 : side, height: side),
                CGRect(x: 8, y: 0, width: width - 16, height: shape.address),
                CGRect(x: width - 14 - side * 2, y: y, width: side, height: side),
                CGRect(x: width - 8 - side, y: y, width: side, height: side)]
    }

    static func folded(width: Double, shape: BarShape = .standard) -> [CGRect] {
        let pill = shape.tall ? min(width - 16, 300) : BarShape.pill.width
        let tall = shape.tall ? shape.address : BarShape.pill.height
        let x = (width - pill) / 2
        let y = shape.height - tall
        return [CGRect(x: x, y: y, width: tall, height: tall), CGRect(x: x, y: y, width: pill, height: tall),
                CGRect(x: x + pill - tall, y: y, width: tall, height: tall),
                CGRect(x: x + pill - tall, y: y, width: tall, height: tall)]
    }

    var body: some View {
        let shape = BarShape(typeSize, line: line)
        GeometryReader { geometry in
            let width = geometry.size.width
            content(folded ? Self.folded(width: width, shape: shape)
                        : Self.rest(width: width, shape: shape, forward: forward),
                    folded, shape)
        }
        .frame(height: shape.height)
    }
}

/// The upright bar's sizes: one 48pt row at the standard text sizes, and
/// two at the accessibility sizes, where one row leaves the address a
/// letter or two.
struct BarShape: Equatable {
    var tall = false
    /// The address capsule's height.
    var address = 48.0
    /// A side of New Tab and the Workspace button, and the height of Back
    /// and Forward's capsule.
    var control = 48.0

    static let standard = BarShape()

    /// A line of the address's subheadline text, before Dynamic Type
    /// scales it.
    static let line: CGFloat = 20
    /// The folded pill at the standard text sizes. At the accessibility
    /// sizes it keeps the address's height, so its text stays as large.
    static let pill = CGSize(width: 168, height: 48 * pillScale)
    /// The slot the shield sits in the middle of, and the folded pill's
    /// Workspace dot at the other end, and the size of either in it.
    static let markSlot = 36.0
    static let mark = 21.0
    /// The folded pill's height, and its speaker, against the open bar's.
    /// The shield and the address keep their size in it.
    static let pillScale = 0.78
    /// The gap between capsules side by side.
    static let gap: CGFloat = 6
    /// A mark to the label beside it inside one capsule.
    static let labelGap: CGFloat = 6
    /// The address to the slot of a page button, such as Reader View's: the
    /// room Reload's drawing leaves in its own slot, so the button has the
    /// same gap on both sides.
    static let iconLead: CGFloat = 10
    /// The bar from the screen's sides, clear of its rounded corners.
    static let side: CGFloat = 20
    /// The upright bar's foot above the screen's edge.
    static let foot = 24.0
    /// The sideways bar's foot above the screen's edge.
    static let sidewaysFoot = 8.0

    init() {}

    init(_ typeSize: DynamicTypeSize, line: Double) {
        guard typeSize.isAccessibilitySize else { return }
        tall = true
        address = line + 20
        control = 60
    }

    var height: Double { tall ? address + 6 + control : 48 }
    /// How much larger the bar's glyphs are drawn.
    var scale: Double { control / 48 }
}

/// The kind of glass under a piece of Workspace glass: Apple's regular or
/// clear Liquid Glass, or on iOS 18 the material nearest it.
enum GlassBase {
    case regular
    case clear

    @available(iOS 26, *)
    var glass: Glass {
        switch self {
        case .regular: .regular
        case .clear: .clear
        }
    }

    var material: Material {
        switch self {
        case .regular: .regularMaterial
        case .clear: .ultraThinMaterial
        }
    }
}

extension View {
    /// A capsule of glass in the Workspace's colour.
    func glassCapsule(_ colors: BarColors?) -> some View {
        workspaceGlass(colors, in: .capsule)
    }

    /// Glass of `shape` in the Workspace's colour, or on its way from
    /// `colors` to `to` at `progress`. A colour with a gradient is laid
    /// over the glass at the strength a tint has, since `Glass.tint` takes
    /// one colour alone.
    func workspaceGlass(_ colors: BarColors?, to: BarColors? = nil, progress: Double = 0, base: GlassBase = .regular,
                        interactive: Bool = true, in shape: some Shape) -> some View {
        modifier(WorkspaceGlass(from: colors, to: to, progress: progress, base: base, interactive: interactive,
                                shape: shape))
    }

    /// Lays one gradient across every piece of Workspace glass inside the
    /// view, so the pieces of a bar read as one band of its colour.
    func spansWorkspaceGlass() -> some View {
        modifier(GlassSpan())
    }
}

private struct GlassSpanKey: EnvironmentKey {
    static let defaultValue: CGRect? = nil
}

extension EnvironmentValues {
    /// Whether the bar around a view is folded into the pill.
    @Entry var barFolded = false

    /// The frame, in the screen's space, that the Workspace glass inside
    /// lays its gradient over, or nil for each piece's own.
    var glassSpan: CGRect? {
        get { self[GlassSpanKey.self] }
        set { self[GlassSpanKey.self] = newValue }
    }
}

private struct GlassSpan: ViewModifier {
    @State private var frame: CGRect?

    func body(content: Content) -> some View {
        content
            .environment(\.glassSpan, frame)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame = $0 }
    }
}

/// Glass in a Workspace's colour ([`View.workspaceGlass`]). A colour of
/// its own tints the glass. A gradient lies over it: a fade between two
/// Workspaces tints the glass with the one-colour side and lays the
/// gradient side over it, so neither end jumps.
private struct WorkspaceGlass<S: Shape>: ViewModifier {
    let from: BarColors?
    let to: BarColors?
    let progress: Double
    let base: GlassBase
    let interactive: Bool
    let shape: S

    func body(content: Content) -> some View {
        let p = to == nil ? 0 : min(1, max(0, progress))
        let ends = [(from, 1 - p), (to, p)].filter { $0.1 > 0 }
        let flat = ends.filter { $0.0?.stops == nil }
        let fades = ends.compactMap { end in end.0?.stops.map { (stops: $0, angle: end.0?.angle, weight: end.1) } }
        let tint: Color? = switch flat.count {
        case 2: Self.layer(flat[0].0).mix(with: Self.layer(flat[1].0), by: p).opacity(BarColors.glassTint)
        case 1: flat[0].0.map { $0.layer.opacity(BarColors.glassTint * (fades.isEmpty ? 1 : flat[0].1)) }
        default: nil
        }
        content
            .background {
                if !fades.isEmpty {
                    ZStack {
                        ForEach(fades.indices, id: \.self) { index in
                            GlassFill(stops: fades[index].stops, angle: fades[index].angle)
                                // The later end lies over the earlier at its
                                // own weight, which fades the first out.
                                .opacity(index == 0 ? 1 : fades[index].weight)
                        }
                    }
                    .compositingGroup()
                    .opacity(BarColors.glassTint * (flat.isEmpty ? 1 : fades[0].weight))
                    .clipShape(shape)
                }
            }
            .modifier(GlassSurface(base: base, tint: tint, interactive: interactive, shape: shape))
    }

    /// The tint of an end, or plain glass's clear for an end with none.
    private static func layer(_ colors: BarColors?) -> Color {
        colors?.layer ?? .clear
    }
}

/// A Workspace's gradient on a piece of glass: over the span the glass
/// lies in ([`EnvironmentValues.glassSpan`]), or over the piece alone.
private struct GlassFill: View {
    let stops: [UInt32]
    let angle: Int?
    @Environment(\.glassSpan) private var span

    var body: some View {
        GeometryReader { proxy in
            let own = proxy.frame(in: .global)
            let extent = span.map { $0.union(own) } ?? own
            BlockFill(stops: stops, group: nil, angle: angle)
                .frame(width: extent.width, height: extent.height)
                .offset(x: extent.minX - own.minX, y: extent.minY - own.minY)
        }
        .allowsHitTesting(false)
    }
}

/// Liquid Glass of `shape`, tinted, or on iOS 18 the material nearest it
/// with the tint laid over it.
private struct GlassSurface<S: Shape>: ViewModifier {
    let base: GlassBase
    let tint: Color?
    let interactive: Bool
    let shape: S

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            let glass = tint.map { base.glass.tint($0) } ?? base.glass
            content.glassEffect(interactive ? glass.interactive() : glass, in: shape)
        } else {
            content.background {
                ZStack {
                    shape.fill(base.material)
                    if let tint { shape.fill(tint) }
                }
            }
        }
    }
}
