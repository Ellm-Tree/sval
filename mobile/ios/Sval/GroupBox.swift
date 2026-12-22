// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit

/// A group's box in the list or the grid: one view behind every section
/// the group holds, those of the groups inside it included.
struct GroupBox: Equatable {
    let id: String
    /// The group's colour, or nil for one the grid draws plain.
    let tint: WorkspaceTint?
    /// How many groups it is in.
    let level: Int
    /// How many boxes are drawn around it.
    let nested: Int
    /// The first section it holds, and the last.
    let first: Int
    var last: Int
    /// The room between the last section's foot and the box's.
    var bottom: CGFloat = 0

    /// The boxes of `sections`, each before those inside it. The list
    /// draws only a group with a colour.
    static func all(_ sections: [TreeSection], list: Bool) -> [GroupBox] {
        var boxes: [GroupBox] = []
        var at: [String: Int] = [:]
        for (index, section) in sections.enumerated() {
            let tints = section.layers.map { $0.tint.flatMap(WorkspaceTint.init(rawValue:)) }
            let drawn = section.layers.indices.filter { !list || tints[$0] != nil }
            let ends = drawn.map { section.layers[$0].bottom }
            let bottoms = list ? ListMetrics.bottoms(ends) : GridMetrics.bottoms(ends)
            for (nested, level) in drawn.enumerated() {
                let id = section.groups[level]
                if let known = at[id] {
                    boxes[known].last = index
                    boxes[known].bottom = bottoms[nested]
                } else {
                    at[id] = boxes.count
                    boxes.append(GroupBox(id: id, tint: tints[level], level: level, nested: nested, first: index,
                                          last: index, bottom: bottoms[nested]))
                }
            }
        }
        return boxes
    }

    /// The box's frame, given its first and last sections'.
    func frame(from first: CGRect, to last: CGRect, list: Bool) -> CGRect {
        let top = list && nested > 0 ? WorkspaceSheet.cardGap : 0
        let leading = list ? ListMetrics.inset + CGFloat(level) * ListMetrics.indent
            : GridMetrics.edge + CGFloat(level) * GridMetrics.nest
        let trailing = list ? ListMetrics.inset + CGFloat(nested) * ListMetrics.nestTrailing : leading
        return CGRect(x: first.minX + leading, y: first.minY + top, width: first.width - leading - trailing,
                      height: last.maxY - bottom - first.minY - top)
    }

    /// The box's corner around `frame`. A closed group's box in the grid is
    /// a capsule, shorter than two corners.
    func radius(_ frame: CGRect, list: Bool) -> CGFloat {
        list ? WorkspaceSheet.cardCorner : min(level == 0 ? 22 : 18, frame.height / 2, frame.width / 2)
    }
}

/// How a box is drawn.
struct GroupBoxLook: Equatable {
    /// Its fill, one colour or a gradient's, or none for a plain box.
    var stops: [UInt32] = []
    var angle: Int?
    /// A plain box's fill.
    var plain: UIColor?
    /// A coloured box's outline.
    var edge: UIColor?
    var radius: CGFloat = 0
    var curve = CALayerCornerCurve.continuous

    init(_ box: GroupBox, radius: CGFloat, list: Bool, theme: Theme) {
        self.radius = radius
        curve = list ? .continuous : .circular
        guard let tint = box.tint else {
            plain = UIColor.white.withAlphaComponent(theme.dark ? 0.07 : 0.5)
            return
        }
        stops = GroupBlock.fill(tint, dark: theme.dark, surface: theme.sheetLightness, blockDir: theme.blockDir)
        angle = GroupBlock.angle(tint)
        edge = UIColor(DesktopColor.ownBlock(tint.rawValue).map { Color(hex: $0.mark) } ?? tint.swatch(dark: theme.dark))
    }
}

/// A box's place and look. The collection view gives a view its attributes
/// again only where they differ, so the look counts as they are compared.
final class GroupBoxAttributes: UICollectionViewLayoutAttributes {
    var group = ""
    var look: GroupBoxLook?

    override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone)
        if let copy = copy as? GroupBoxAttributes {
            copy.group = group
            copy.look = look
        }
        return copy
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? GroupBoxAttributes else { return false }
        return super.isEqual(other) && group == other.group && look == other.look
    }
}

/// The tree's layout: the system's compositional layout, with each group's
/// box behind the sections the group holds. A compositional layout draws a
/// background behind one section, and a group with a group inside it holds
/// several.
final class GroupBoxLayout: UICollectionViewCompositionalLayout {
    /// The kind of each section's background, which is never drawn: it is
    /// how the layout tells a section's frame, a gap a drag opens in the
    /// section included.
    private static let section = "section"
    private static let box = "group|"

    private(set) var boxes: [GroupBox] = []
    private var theme = Theme(.light)
    private var dimmed: Set<String> = []
    private var list = false
    private var registered: Set<String> = []
    /// The boxes as last placed, and as they were before the update being
    /// animated.
    private var placed: [String: GroupBoxAttributes] = [:]
    private var before: [String: GroupBoxAttributes] = [:]

    /// Takes the groups to draw. Each box's kind is its group's id, so a box
    /// stays its group's as sections come and go around it.
    func show(_ boxes: [GroupBox], dimmed: Set<String>, theme: Theme, list: Bool) {
        self.boxes = boxes
        self.dimmed = dimmed
        self.theme = theme
        self.list = list
        if registered.insert(Self.section).inserted {
            register(UICollectionReusableView.self, forDecorationViewOfKind: Self.section)
        }
        for box in boxes where registered.insert(box.id).inserted {
            register(GroupBoxView.self, forDecorationViewOfKind: Self.box + box.id)
        }
    }

    /// The background that tells a section's frame, below `top`.
    static func background(top: CGFloat = 0) -> NSCollectionLayoutDecorationItem {
        let item = NSCollectionLayoutDecorationItem.background(elementKind: section)
        item.contentInsets = NSDirectionalEdgeInsets(top: top, leading: 0, bottom: 0, trailing: 0)
        return item
    }

    /// The frame of group `id`'s box, or nil for a group with none.
    func frame(of id: String) -> CGRect? {
        boxes.first { $0.id == id }.flatMap(frame)
    }

    private func frame(_ box: GroupBox) -> CGRect? {
        guard let view = collectionView, box.last < view.numberOfSections else { return nil }
        func section(_ index: Int) -> CGRect? {
            super.layoutAttributesForDecorationView(ofKind: Self.section, at: IndexPath(item: 0, section: index))?.frame
        }
        guard let first = section(box.first), let last = section(box.last) else { return nil }
        return box.frame(from: first, to: last, list: list)
    }

    private func attributes(_ box: GroupBox) -> GroupBoxAttributes? {
        guard let frame = frame(box) else { return nil }
        let attributes = GroupBoxAttributes(forDecorationViewOfKind: Self.box + box.id, with: IndexPath(item: 0, section: 0))
        attributes.group = box.id
        attributes.frame = frame
        attributes.look = GroupBoxLook(box, radius: box.radius(frame, list: list), list: list, theme: theme)
        attributes.alpha = dimmed.contains(box.id) ? ListMetrics.dimmed : 1
        // Under the rows, and over the boxes around it.
        attributes.zIndex = box.level - 1000
        placed[box.id] = attributes
        return attributes
    }

    private static func group(ofKind kind: String) -> String? {
        kind.hasPrefix(box) ? String(kind.dropFirst(box.count)) : nil
    }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        let rows = super.layoutAttributesForElements(in: rect)?.filter { $0.representedElementKind != Self.section } ?? []
        return rows + boxes.compactMap(attributes).filter { $0.frame.intersects(rect) }
    }

    override func layoutAttributesForDecorationView(ofKind kind: String, at path: IndexPath)
        -> UICollectionViewLayoutAttributes? {
        guard let id = Self.group(ofKind: kind) else { return super.layoutAttributesForDecorationView(ofKind: kind, at: path) }
        return boxes.first { $0.id == id }.flatMap(attributes)
    }

    override func prepare(forCollectionViewUpdates updates: [UICollectionViewUpdateItem]) {
        before = placed
        placed = [:]
        super.prepare(forCollectionViewUpdates: updates)
    }

    override func finalizeCollectionViewUpdates() {
        super.finalizeCollectionViewUpdates()
        before = [:]
    }

    /// A box that was there moves from where it was, and a new one fades in.
    override func initialLayoutAttributesForAppearingDecorationElement(ofKind kind: String, at path: IndexPath)
        -> UICollectionViewLayoutAttributes? {
        guard let id = Self.group(ofKind: kind) else {
            return super.initialLayoutAttributesForAppearingDecorationElement(ofKind: kind, at: path)
        }
        return before[id] ?? faded(layoutAttributesForDecorationView(ofKind: kind, at: path))
    }

    /// A box that stays moves to where it goes, and one that leaves fades
    /// out.
    override func finalLayoutAttributesForDisappearingDecorationElement(ofKind kind: String, at path: IndexPath)
        -> UICollectionViewLayoutAttributes? {
        guard let id = Self.group(ofKind: kind) else {
            return super.finalLayoutAttributesForDisappearingDecorationElement(ofKind: kind, at: path)
        }
        return layoutAttributesForDecorationView(ofKind: kind, at: path) ?? faded(before[id])
    }

    private func faded(_ attributes: UICollectionViewLayoutAttributes?) -> UICollectionViewLayoutAttributes? {
        let faded = attributes?.copy() as? UICollectionViewLayoutAttributes
        faded?.alpha = 0
        return faded
    }
}

/// A group's box: its fill, cut to its corners, and its outline. The
/// outline and the corners are Core Animation's own, since a box drawn in
/// `draw(_:)` is drawn into a bitmap of the whole group at the screen's
/// scale (`CALayer.contentsScale`).
final class GroupBoxView: UICollectionReusableView {
    private let fill = BlockFillView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        layer.masksToBounds = true
        fill.frame = bounds
        fill.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(fill)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func apply(_ attributes: UICollectionViewLayoutAttributes) {
        super.apply(attributes)
        guard let attributes = attributes as? GroupBoxAttributes, let look = attributes.look else { return }
        fill.paint(look.stops, group: nil, angle: look.angle)
        backgroundColor = look.plain
        layer.cornerRadius = look.radius
        layer.cornerCurve = look.curve
        layer.borderWidth = look.edge == nil ? 0 : Stroke.hairline
        layer.borderColor = look.edge?.cgColor
        // The row in front lays its card on the group's gradient.
        BlockExtents.refit([attributes.group])
    }
}
