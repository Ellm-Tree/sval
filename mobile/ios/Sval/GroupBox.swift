// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit

/// A group's box in the list or the grid: one view behind every section
/// the group holds, those of the groups inside it included.
struct GroupBox: Equatable {
    let id: String
    /// The group's colour, or nil for a plain one.
    let tint: WorkspaceTint?
    /// The colour the group's tabs lie on, its own or that of the nearest
    /// coloured group around it.
    var ground: WorkspaceTint?
    /// How many groups it is in.
    let level: Int
    /// How many filled boxes are drawn around it.
    let nested: Int
    /// The first section it holds, and the last.
    let first: Int
    var last: Int
    /// The room between the last section's foot and the box's.
    var bottom: CGFloat = 0

    /// The boxes of `sections`, each before those inside it. The list
    /// fills only a group with a colour, and draws a plain one's rail alone.
    static func all(_ sections: [TreeSection], list: Bool) -> [GroupBox] {
        var boxes: [GroupBox] = []
        var at: [String: Int] = [:]
        for (index, section) in sections.enumerated() {
            let tints = section.layers.map { $0.tint.flatMap(WorkspaceTint.init(rawValue:)) }
            let drawn = section.layers.indices.filter { !list || tints[$0] != nil }
            let ends = drawn.map { section.layers[$0].bottom }
            let bottoms = list ? ListMetrics.bottoms(ends) : GridMetrics.bottoms(ends)
            for level in section.layers.indices {
                let id = section.groups[level]
                let nested = drawn.filter { $0 < level }.count
                let bottom = drawn.contains(level) ? bottoms[nested] : 0
                if let known = at[id] {
                    boxes[known].last = index
                    boxes[known].bottom = bottom
                } else {
                    at[id] = boxes.count
                    boxes.append(GroupBox(id: id, tint: tints[level], ground: tints[...level].compactMap(\.self).last,
                                          level: level, nested: nested, first: index, last: index, bottom: bottom))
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

/// The line a group's tabs hang from in the list, under its chevron, as the
/// desktop panel's rail (`sval-panel.css`): the group's colour, or a hairline
/// for a plain group outside any colour.
struct GroupRail: Equatable {
    let color: UIColor
    let width: CGFloat
    /// Where it starts, at the foot of the group's own row, and how far
    /// above the box's foot it ends.
    let top: CGFloat
    let bottom: CGFloat

    /// The middle of a group's chevron, from the start of its row.
    static let middle = Space.rowInset + ListMetrics.chevron / 2
    static let colored: CGFloat = 2
    /// How far inside its colour's foot a rail ends.
    static let clear: CGFloat = 8

    init(_ box: GroupBox, top: CGFloat, theme: Theme) {
        self.top = top
        color = UIColor(Self.color(box.ground, theme: theme) ?? theme.divider)
        width = box.ground == nil ? Stroke.hairline : Self.colored
        bottom = box.ground == nil ? 0 : Self.clear
    }

    /// The ink of a coloured group's rail, its folder's.
    static func color(_ tint: WorkspaceTint?, theme: Theme) -> Color? {
        tint.map { tint in
            DesktopColor.ownBlock(tint.rawValue).map { Color(hex: $0.mark) } ?? tint.swatch(dark: theme.dark)
        }
    }

    func frame(in size: CGSize, rightToLeft: Bool) -> CGRect {
        let x = Self.middle - width / 2
        return CGRect(x: rightToLeft ? size.width - x - width : x, y: top, width: width,
                      height: max(size.height - bottom - top, 0))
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
    /// In the list, the line its tabs hang from.
    var rail: GroupRail?

    init(_ box: GroupBox, radius: CGFloat, list: Bool, theme: Theme) {
        self.radius = radius
        curve = list ? .continuous : .circular
        guard let tint = box.tint else {
            plain = list ? nil : UIColor.white.withAlphaComponent(theme.dark ? 0.07 : 0.5)
            return
        }
        stops = GroupBlock.fill(tint, dark: theme.dark, surface: theme.sheetLightness, blockDir: theme.blockDir)
        angle = GroupBlock.angle(tint)
        edge = GroupRail.color(tint, theme: theme).map { UIColor($0).withAlphaComponent(Dim.groupEdge) }
    }
}

/// A box's place and look. The collection view gives a view its attributes
/// again only where they differ, so the look counts as they are compared.
final class GroupBoxAttributes: UICollectionViewLayoutAttributes {
    var group = ""
    var look: GroupBoxLook?
    /// The layout that placed it, which the copy a leaving box fades out
    /// by carries too: the layout isn't asked for that box's last place.
    weak var layout: GroupBoxLayout?

    override func copy(with zone: NSZone? = nil) -> Any {
        let copy = super.copy(with: zone)
        if let copy = copy as? GroupBoxAttributes {
            copy.group = group
            copy.look = look
            copy.layout = layout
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
    /// The group being opened or closed, as it stands open, and where its
    /// foot was, while its rows are given their places.
    private var fold: (closes: Bool, box: GroupBox, inside: Set<String>, from: CGFloat)?

    /// Takes the groups to draw. Each box's kind is its group's id, so a box
    /// stays its group's as sections come and go around it.
    /// `folding` is the group this opens or closes with an animation.
    func show(_ boxes: [GroupBox], dimmed: Set<String>, theme: Theme, list: Bool,
              folding: (id: String, closes: Bool)? = nil) {
        fold = folding.flatMap { folding in
            let open = folding.closes ? self.boxes : boxes
            guard let box = open.first(where: { $0.id == folding.id }),
                  let from = placed[folding.id]?.frame.maxY else { return nil }
            let inside = open.filter { $0.level > box.level && (box.first...box.last).contains($0.first) }
            return (folding.closes, box, Set(inside.map(\.id)), from)
        }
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

    func endFold() { fold = nil }

    /// The foot of the group being opened or closed, for a row of its at
    /// `path`, the row's in the open group.
    func foldEdges(at path: IndexPath) -> FoldEdges? {
        guard let fold, (fold.box.first...fold.box.last).contains(path.section),
              path != IndexPath(item: 0, section: fold.box.first) else { return nil }
        return foldEdges
    }

    /// The same for the box of a group inside it.
    func foldEdges(around id: String) -> FoldEdges? {
        fold?.inside.contains(id) == true ? foldEdges : nil
    }

    private var foldEdges: FoldEdges? {
        guard let fold, let to = frame(of: fold.box.id)?.maxY else { return nil }
        return FoldEdges(from: fold.from, to: to, closes: fold.closes)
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
        var look = GroupBoxLook(box, radius: box.radius(frame, list: list), list: list, theme: theme)
        if list, let header = super.layoutAttributesForItem(at: IndexPath(item: 0, section: box.first)) {
            look.rail = GroupRail(box, top: header.frame.maxY - frame.minY, theme: theme)
        }
        attributes.look = look
        attributes.layout = self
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
    private let rail = UIView()
    private let cut = FoldCut()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        layer.masksToBounds = true
        fill.frame = bounds
        fill.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(fill)
        addSubview(rail)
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
        rail.isHidden = look.rail == nil
        if let line = look.rail {
            rail.backgroundColor = line.color
            rail.layer.cornerRadius = line.width / 2
            rail.frame = line.frame(in: attributes.size, rightToLeft: effectiveUserInterfaceLayoutDirection == .rightToLeft)
        }
        cut.follow(attributes.layout?.foldEdges(around: attributes.group), attributes, on: self)
        // The row in front lays its card on the group's gradient.
        BlockExtents.refit([attributes.group])
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        mask = nil
    }
}

/// A row of the list, cut off at its group's foot while the group opens or
/// closes.
final class TreeRowCell: UICollectionViewListCell {
    /// The layout placing the row, which a row that comes needs before it
    /// is in the list.
    weak var boxes: GroupBoxLayout?
    private let cut = FoldCut()

    override func apply(_ attributes: UICollectionViewLayoutAttributes) {
        super.apply(attributes)
        cut.follow(boxes?.foldEdges(at: attributes.indexPath), attributes, on: self)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        mask = nil
    }
}

/// Cuts off what comes or goes with a group that opens or closes at the
/// group's foot as the foot moves, so it never shows over the rows below.
@MainActor
final class FoldCut {
    /// Taller than any view it cuts, so only its foot lies in the view.
    private static let reach: CGFloat = 100_000
    private var cuts = 0

    /// Moves `view`'s cut with its next place, `attributes`, in the
    /// animation it is given in.
    func follow(_ edges: FoldEdges?, _ attributes: UICollectionViewLayoutAttributes, on view: UIView) {
        // What comes or goes is transparent at that end of its animation.
        guard let edges, attributes.alpha == 0 || view.mask != nil else { return }
        func place(_ edge: CGFloat) -> CGRect {
            CGRect(x: 0, y: edge - attributes.frame.minY - Self.reach, width: attributes.size.width, height: Self.reach)
        }
        if view.mask == nil {
            let mask = UIView()
            mask.backgroundColor = .black
            UIView.performWithoutAnimation { mask.frame = place(edges.from) }
            view.mask = mask
        }
        // What comes starts at the foot as it was, and moves with its next
        // place.
        if attributes.alpha > 0 || edges.closes { view.mask?.frame = place(edges.to) }
        // The data source's completion can come while the rows still move,
        // so the cut ends with the animation it is set in.
        cuts += 1
        let cut = cuts
        DispatchQueue.main.asyncAfter(deadline: .now() + UIView.inheritedAnimationDuration) { [weak self, weak view] in
            if self?.cuts == cut { view?.mask = nil }
        }
    }
}

/// The foot of a group that opens or closes, before and after.
struct FoldEdges {
    let from: CGFloat
    let to: CGFloat
    let closes: Bool
}
