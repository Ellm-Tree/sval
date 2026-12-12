// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Observation
import SwiftUI

/// What a scrub moves through: the Workspace's tabs, from a hold on the
/// address, or the Workspaces, from a hold on the Workspace button.
enum ScrubKind {
    case tabs, workspaces
}

/// What a hold does as the finger moves: the hold opens the strip, a slide
/// moves through it, and lifting goes to the tab or Workspace under it.
enum ScrubPhase {
    case began(ScrubKind)
    case moved(CGPoint)
    case ended
}

/// One place the strip can go to: a pin's page, a tab or a split of two
/// or more panes, with the group at the Workspace's top level that holds
/// it, if one does; or a Workspace.
enum ScrubItem: Identifiable {
    case pin(PinRow, key: String)
    case tab(OutlineRow, group: OutlineRow?)
    case split(OutlineRow, panes: [OutlineRow], group: OutlineRow?)
    case workspace(OutlineRow)

    /// The page's key in `Browser`, which its picture is kept under too,
    /// or the Workspace's id.
    var id: String {
        switch self {
        case .pin(_, let key): key
        case .tab(let row, _): row.id
        case .split(let split, _, _): split.id
        case .workspace(let row): row.id
        }
    }

    var group: OutlineRow? {
        switch self {
        case .tab(_, let group), .split(_, _, let group): group
        case .pin, .workspace: nil
        }
    }

    /// Whether the strip opens on this item while tab `id` is in front:
    /// it is that tab, or a split holding it.
    func holds(_ id: String?) -> Bool {
        if case .split(_, let panes, _) = self { return panes.contains { $0.id == id } }
        return self.id == id
    }

    @MainActor var title: String {
        switch self {
        case .pin(let pin, _): pin.name
        case .tab(let row, _): row.displayTitle
        case .split(let split, let panes, _): split.name.isEmpty ? panes[0].displayTitle : split.name
        case .workspace(let row): WorkspaceTile.name(row)
        }
    }
}

/// A scrub under way: the Workspace's pages, pins first and then its tabs
/// in tree order, or the Workspaces in their order, so each stays at the
/// same place from one scrub to the next.
struct TabScrub {
    let kind: ScrubKind
    let items: [ScrubItem]
    /// Where the page or Workspace in front sits, which lifting there
    /// leaves in front.
    let start: Int
    private(set) var index: Int
    /// Where the finger was as the strip opened, which the slide is
    /// measured from.
    private(set) var origin: CGPoint?
    /// The pages the finger's slide has moved.
    private var slid = 0
    /// The pages the strip has run on its own while the finger rests near
    /// the screen's edge. It also takes back any slide or run past either
    /// end, so turning back moves at once.
    private var carried = 0.0

    init(kind: ScrubKind, items: [ScrubItem], start: Int) {
        self.kind = kind
        self.items = items
        self.start = start
        index = start
    }

    /// How far the finger slides for each page.
    static let step: CGFloat = 32
    /// How near the screen's edge the finger rests for the strip to run on.
    static let edge: CGFloat = 72
    /// The pages a second the strip runs at, as the finger enters the edge
    /// and at the screen's very edge.
    static let slowest = 3.0, fastest = 22.0

    /// The pages of Workspace `workspace` the phone can show.
    @MainActor
    static func items(in workspace: String, model: AppModel) -> [ScrubItem] {
        let pins = (model.pinsByWorkspace[workspace] ?? [])
            .filter { $0.kind == "favorite" && $0.url != nil }
            .map { ScrubItem.pin($0, key: Browser.pinKey($0.guid, in: workspace)) }
        return pins + pages(in: workspace, index: model.tree)
    }

    /// The Workspace's tabs in tree order, each split as the grid's one
    /// card for it (`TreeLines.line`). A tab whose address only another
    /// device can open is left out, as the grid greys it.
    static func pages(in workspace: String, index: OutlineIndex) -> [ScrubItem] {
        var items: [ScrubItem] = []
        var splits: Set<String> = []
        for tab in index.tabs(in: workspace) {
            var line = TreeLine(id: tab.id, depth: 0, panes: nil)
            if let split = tab.parentId.flatMap(index.row), split.kind == .split {
                guard splits.insert(split.id).inserted, let card = TreeLines.line(split, index: index, depth: 0) else {
                    continue
                }
                line = card
            }
            let group = topGroup(of: tab, index: index)
            if let panes = line.panes, let split = index.row(line.id) {
                items.append(.split(split, panes: panes.compactMap(index.row), group: group))
            } else if let row = index.row(line.id), Browser.openable(row) != nil || row.url == nil {
                items.append(.tab(row, group: group))
            }
        }
        return items
    }

    /// The Workspaces, in the Workspace sheet's strip's order.
    @MainActor
    static func workspaces(model: AppModel) -> [ScrubItem] {
        model.workspaceSections.ordered.map(ScrubItem.workspace)
    }

    /// The group directly under the Workspace that holds `row`. The tree
    /// keeps a group's tabs together, nested groups' included, so its
    /// cards lie side by side.
    private static func topGroup(of row: OutlineRow, index: OutlineIndex) -> OutlineRow? {
        var found: OutlineRow?
        var parent = row.parentId.flatMap(index.row)
        while let at = parent, at.kind != .workspace {
            if at.kind == .group { found = at }
            parent = at.parentId.flatMap(index.row)
        }
        return found
    }

    /// The finger at `point`.
    mutating func move(to point: CGPoint) {
        guard let origin else {
            origin = point
            return
        }
        slid = Int(((point.x - origin.x) / Self.step).rounded())
        settle()
    }

    /// Runs the strip `pages` on, toward the end the finger rests at.
    mutating func run(_ pages: Double) {
        carried += pages
        settle()
    }

    private mutating func settle() {
        let wanted = start + slid + Int(carried)
        let held = min(max(wanted, 0), items.count - 1)
        carried -= Double(wanted - held)
        index = held
    }
}

/// The strip of pages that rises over the bar while the address is held: a
/// carousel with the page under the finger in front, and its neighbours
/// stacked behind it, smaller and turned away the further they sit. The
/// strip takes the front card's group's colour and name. Through the
/// Workspaces, the cards are their tiles, shorter, and the strip takes the
/// front one's colour and name.
struct TabScrubStrip: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.verticalSizeClass) private var verticalSize
    @Environment(AppModel.self) private var model
    let scrub: TabScrub
    let theme: Theme
    let colors: BarColors

    /// The header's and caption's text from the screen's sides.
    private static let side: CGFloat = 24
    /// The header's height, one line of its title.
    private static let headerHeight: CGFloat = 30
    /// The band's edges above and below the cards.
    private static let bandEdge = 0.7

    private struct Placed {
        let position: Int
        let item: ScrubItem
    }

    /// A Workspace with many tabs shows more of them, smaller. A card keeps
    /// the shape of the pictures `PagePreviews` takes, so a picture shows
    /// whole.
    private var many: Bool { scrub.items.count > 7 }
    private var card: CGSize {
        if scrub.kind == .workspaces {
            return CGSize(width: many ? 84 : 104, height: many ? 84 : 104)
        }
        let height: CGFloat = many ? 142 : 184
        return CGSize(width: height / PagePreviews.aspect, height: height)
    }
    /// How far apart the cards sit. A tab card is wider than it is tall,
    /// and its neighbours tuck further behind it than its width gives.
    private var pitch: CGFloat {
        scrub.kind == .workspaces ? card.width : card.height * PagePreviews.aspect
    }
    /// How many cards show either side of the front one.
    private var reach: Int { many ? 5 : 3 }

    /// A card's size `distance` places from the one in front.
    private func scale(_ distance: Int) -> CGFloat {
        distance == 0 ? 1 : max(0.5, 0.8 - 0.08 * CGFloat(abs(distance) - 1))
    }

    /// How far a card's centre sits from the front card's: the first card
    /// either side tucked half behind it, and each further one behind that.
    private func offset(_ distance: Int) -> CGFloat {
        guard distance != 0 else { return 0 }
        let x = pitch * (0.52 + 0.3 * CGFloat(abs(distance) - 1))
        return distance < 0 ? -x : x
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 14)
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity)
                .background(surface)
            ZStack {
                // Cards come and go only two places past the outermost one
                // that shows, where they are clear and parked one place
                // out. A card SwiftUI removes mid-animation fades where it
                // stood, and one that shows would be left hanging there.
                let window = max(scrub.index - reach - 2, 0)...min(scrub.index + reach + 2, scrub.items.count - 1)
                ForEach(window.map { Placed(position: $0, item: scrub.items[$0]) },
                        id: \.item.id) { placed in
                    let distance = placed.position - scrub.index
                    let shown = abs(distance) <= reach
                    let at = shown ? distance : (reach + 1) * distance.signum()
                    cardView(placed.item)
                        .scaleEffect(reduceMotion ? 1 : scale(at))
                        .rotation3DEffect(.degrees(reduceMotion ? 0 : Double(-at.signum()) * 32),
                                          axis: (x: 0, y: 1, z: 0), perspective: 0.5)
                        .offset(x: offset(at))
                        .opacity(shown ? 1 : 0)
                        // Each card's movement is its own, kept off the
                        // strip's as it opens and closes.
                        .geometryGroup()
                        .zIndex(Double(100 - abs(distance)))
                        .transition(.identity)
                }
            }
            .frame(height: card.height + 24)
            .frame(maxWidth: .infinity)
            .background { band }
            VStack(spacing: 10) {
                caption
                    .font(.system(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.text)
                    .lineLimit(1)
                    .padding(.horizontal, Self.side)
                ScrubPlace(count: scrub.items.count, current: scrub.index, ink: theme.text)
            }
            .padding(.top, 10)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity)
            .background(surface)
        }
        .frame(maxWidth: .infinity)
        .clipShape(.rect(cornerRadius: Radius.sheet))
        // Clear glass in the bar's tint, so the page shows through the
        // cards' row as it does through the bar.
        .workspaceGlass(colors, base: .clear, interactive: false, in: .rect(cornerRadius: Radius.sheet))
        .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.12), value: scrub.index)
        .accessibilityHidden(true)
    }

    /// The header's and footer's ground: the Workspace sheet's rows', so
    /// their text reads in the sheet's colours over any page.
    private var surface: some View {
        theme.cell.opacity(Dim.overPicture)
    }

    /// Behind the cards, the front card's group's colour, muted, edged
    /// above and below in the colour itself.
    @ViewBuilder private var band: some View {
        if let bandTint {
            bandTint.opacity(0.28)
                .overlay(alignment: .top) { bandTint.opacity(Self.bandEdge).frame(height: Stroke.ring) }
                .overlay(alignment: .bottom) { bandTint.opacity(Self.bandEdge).frame(height: Stroke.ring) }
        }
    }

    /// Over the cards, the front card's group or Workspace.
    @ViewBuilder private var header: some View {
        if case .workspace(let row) = scrub.items[scrub.index] {
            Text(WorkspaceTile.name(row))
                .font(.system(.title2, weight: .semibold))
                .foregroundStyle(theme.text)
                .lineLimit(1)
                .frame(height: Self.headerHeight)
                .padding(.horizontal, Self.side)
        } else {
            groupName
        }
    }

    /// Under the cards: a split's symbol before its name, or before
    /// "Split:" and every pane's icon and title, each title cut on its own
    /// so all of them show; otherwise a page's icon before `footerText`.
    @ViewBuilder private var caption: some View {
        if case .split(let split, let panes, _) = scrub.items[scrub.index] {
            let titles = panes.map(\.displayTitle)
            HStack(spacing: 4) {
                Image(systemName: SplitPicture.symbol(sideways: verticalSize == .compact))
                if !split.name.isEmpty {
                    Text(split.name)
                } else {
                    fixed("Split:")
                    ForEach(Array(panes.enumerated()), id: \.offset) { at, pane in
                        if at > 0, at == panes.count - 1 { fixed("&") }
                        HStack(spacing: 0) {
                            SiteTile(row: pane, size: Tile.strip).padding(.trailing, 4)
                            Text(pane.displayTitle)
                            if at < panes.count - 2 { fixed(",") }
                        }
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(split.name.isEmpty ? "Split: " + Self.joined(titles) : split.name)
        } else {
            HStack(spacing: 4) {
                switch scrub.items[scrub.index] {
                case .tab(let row, _): SiteTile(row: row, size: Tile.strip)
                case .pin(let pin, _): SiteTile(url: pin.url, name: pin.name, size: Tile.strip)
                case .split, .workspace: EmptyView()
                }
                Text(footerText)
            }
        }
    }

    /// A word of the caption that the titles beside it give way to.
    private func fixed(_ word: String) -> some View {
        Text(word).fixedSize().layoutPriority(1)
    }

    /// Titles as a sentence lists them: "A & B", "A, B & C".
    static func joined(_ titles: [String]) -> String {
        guard let last = titles.last, titles.count > 1 else { return titles.first ?? "" }
        return titles.dropLast().joined(separator: ", ") + " & " + last
    }

    /// Under the cards, the front tab's title, or the front Workspace's tab
    /// count.
    private var footerText: String {
        let item = scrub.items[scrub.index]
        switch item {
        case .workspace(let row):
            let count = model.tabs(in: row.id).count
            return count == 1 ? "1 tab" : "\(count) tabs"
        default:
            return item.title
        }
    }

    /// The front card's group, as the grid's group header shows it, or
    /// "Pinned" over a pin. The line keeps its height when the card is in
    /// no group, so the strip doesn't jump.
    private var groupName: some View {
        let item = scrub.items[scrub.index]
        let group = item.group
        return HStack(spacing: 8) {
            if case .pin = item {
                Image(systemName: "pin.fill")
                    .foregroundStyle(theme.text)
                Text("Pinned")
                    .foregroundStyle(theme.text)
                    .lineLimit(1)
            } else if let group {
                if let glyph = group.feedGlyph {
                    Image(glyph)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(bandTint ?? theme.text)
                } else if let emoji = group.emoji, !emoji.isEmpty {
                    Text(emoji).accessibilityIgnoresInvertColors()
                } else {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(bandTint ?? theme.text)
                }
                Text(group.displayTitle)
                    .foregroundStyle(theme.text)
                    .lineLimit(1)
            }
        }
        .font(.system(.title2, weight: .semibold))
        .frame(height: Self.headerHeight)
        .padding(.horizontal, Self.side)
    }

    /// The front Workspace's colour, or the front card's group's, if it
    /// has one.
    private var bandTint: Color? {
        let item = scrub.items[scrub.index]
        if case .workspace(let row) = item { return tint(row) }
        return item.group.flatMap(tint)
    }

    private func tint(_ row: OutlineRow) -> Color? {
        row.color.flatMap(WorkspaceTint.init(rawValue:))?.swatch(dark: theme.dark)
    }

    @ViewBuilder private func cardView(_ item: ScrubItem) -> some View {
        Group {
            switch item {
            case .tab(let row, _):
                rounded(CardPicture(row: row, height: card.height, elsewhere: false, theme: theme))
            case .split(_, let panes, _):
                rounded(SplitPicture(panes: panes, height: card.height, theme: theme, sideways: verticalSize == .compact))
            case .pin(let pin, let key):
                rounded(pinPicture(pin, key: key))
            case .workspace(let row):
                WorkspaceTile(workspace: row, size: card.width)
            }
        }
        .frame(width: card.width, height: card.height)
        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
    }

    /// A pin's card: its page's picture, or its site's icon, as a tab's
    /// card shows one (`CardPicture`).
    private func pinPicture(_ pin: PinRow, key: String) -> some View {
        Color.clear
            .background(theme.cell)
            .overlay(alignment: .top) {
                if let picture = PagePreviews.shared.picture(for: key) {
                    Image(uiImage: picture).resizable().scaledToFill()
                        .accessibilityIgnoresInvertColors()
                } else {
                    SiteTile(url: pin.url, name: pin.name, size: Tile.large)
                        .frame(maxHeight: .infinity)
                }
            }
    }

    /// A page's card, cut to the grid card's corners and ringed as it is.
    /// `CardPicture` leaves both to whatever holds it.
    private func rounded(_ picture: some View) -> some View {
        picture.cardFrame(theme)
    }
}

/// Where the front card sits among the Workspace's pages: dots, as the
/// Workspace swipe shows, while they fit, and a track with the place
/// marked past that.
struct ScrubPlace: View {
    let count: Int
    let current: Int
    let ink: Color

    var body: some View {
        if count <= 30 {
            PageDots(count: count, current: current, on: ink, off: ink.opacity(0.35), height: 6)
        } else {
            Capsule()
                .fill(ink.opacity(0.3))
                .frame(width: 180, height: 6)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(ink)
                        .frame(width: 24, height: 6)
                        .offset(x: (180 - 24) * CGFloat(current) / CGFloat(max(count - 1, 1)))
                }
        }
    }
}

/// The scrub's taps: a firm one as the strip opens, and a light one at
/// each page the finger moves onto. The modifier reads the steps itself,
/// so the view it modifies doesn't.
struct ScrubFeedback: ViewModifier {
    let session: ScrubSession

    func body(content: Content) -> some View {
        let index = session.scrub?.index
        return content
            .sensoryFeedback(.impact(weight: .medium), trigger: index != nil) { _, held in held }
            .sensoryFeedback(.selection, trigger: index) { old, new in old != nil && new != nil }
    }
}

/// The scrub under way on the main screen. The strip reads `scrub`, which
/// changes at each step; the screen around it reads `isOpen` alone, which
/// changes as the strip opens and closes, so a step redraws the strip and
/// leaves the screen be.
@MainActor
@Observable
final class ScrubSession {
    private(set) var scrub: TabScrub?
    private(set) var isOpen = false
    /// Where the finger is, which the edge run reads.
    @ObservationIgnored private(set) var finger: CGPoint?
    /// The strip's frame on screen.
    @ObservationIgnored var stripFrame: CGRect = .zero
    /// Whether the finger has been on the strip.
    @ObservationIgnored private var entered = false
    /// Runs the strip on while the finger rests near the screen's edge.
    @ObservationIgnored var run: Task<Void, Never>?

    func open(_ scrub: TabScrub) {
        entered = false
        self.scrub = scrub
        isOpen = true
    }

    /// The finger at `point`. A finger that has been on the strip and
    /// leaves it above or below, or one that drags down off the address,
    /// lets go without switching, and this returns false. The strip's
    /// sides meet the screen's edges, where it runs on.
    func move(to point: CGPoint) -> Bool {
        finger = point
        if stripFrame.contains(point) { entered = true }
        let left = entered && (point.y < stripFrame.minY - 4 || point.y > stripFrame.maxY + 4)
        let down = scrub?.origin.map { point.y > $0.y + 36 } ?? false
        if left || down { return false }
        scrub?.move(to: point)
        return true
    }

    /// Runs the strip `pages` on, toward the end the finger rests at.
    func runOn(_ pages: Double) {
        scrub?.run(pages)
    }

    /// Stops the edge run and forgets the finger, ahead of `close`.
    func stopRun() {
        run?.cancel()
        run = nil
        finger = nil
    }

    func close() {
        scrub = nil
        isOpen = false
    }
}
