// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// The bar at the foot of the browser: four glass capsules floating over
/// the page, each in the Workspace's colour (round 6). Back and Forward,
/// the address with the site menu and reload, New Tab, and the Workspace.
/// As the page scrolls down they fold into one pill (`BarFold`).
/// The bar's Workspace button, as the bar draws it.
struct WorkspaceButtonBounds: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

/// Where the iPad's Workspace popover points. Only regular width and
/// height show the Workspace as a popover (`BrowserView.placeWorkspace`),
/// so elsewhere the button publishes nothing, and its moves under a fold
/// or a swipe leave the root's popover overlay alone.
private struct WorkspaceButtonAnchor: ViewModifier {
    let publishes: Bool

    func body(content: Content) -> some View {
        if publishes {
            content.anchorPreference(key: WorkspaceButtonBounds.self, value: .bounds) { $0 }
        } else {
            content
        }
    }
}

/// Where the address sits in its room: beside the shield in the open bar,
/// and in the folded pill halfway between the shield and the Workspace's
/// dot. It reads the fold itself, so a fold runs none of `BrowserBar`.
private struct AddressPlace: ViewModifier {
    @Environment(\.barFolded) private var folded
    let height: Double

    func body(content: Content) -> some View {
        content
            .padding(.leading, folded ? 0 : 4)
            .frame(maxWidth: .infinity, minHeight: height, maxHeight: height, alignment: folded ? .center : .leading)
    }
}

struct BrowserBar: View {
    @Environment(\.horizontalSizeClass) private var horizontalSize
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.verticalSizeClass) private var verticalSize
    /// A line of the address's text, which is `.subheadline`, as
    /// `GlassFold` sizes the bar by it.
    @ScaledMetric(relativeTo: .subheadline) private var addressLine: CGFloat = BarShape.line

    let facts: BarFacts
    let colors: BarColors
    let actions: BarActions
    /// The tab whose media card is open, if one is.
    var mediaCard: String?

    /// The progress line's length, which eases toward the page's progress
    /// and runs to the end before it fades once the load is done. Only
    /// `ProgressLine` and `ProgressFollower` read them, so the load's
    /// progress redraws them alone.
    @State private var line = 0.0
    @State private var lineShown = false
    /// What is held for a scrub: the address or the Workspace button.
    @GestureState private var scrubbing: ScrubKind?
    /// Whether the touch on the address or the Workspace button became a
    /// scrub, which then opens no Launcher or sheet as it lifts.
    @State private var heldForScrub = false

    private var browser: Browser { model.browser }
    private var workspace: OutlineRow? { facts.workspace }
    private var otherMedia: String? { facts.otherMedia }
    private var frontMedia: String? { facts.frontMedia }


    var body: some View {
        Group {
            // Sideways the bar is one row already, so it stays as it is
            // while the page scrolls.
            if verticalSize == .compact {
                sideways
            } else {
                upright
            }
        }
        .spansWorkspaceGlass()
        .background { ProgressFollower(line: $line, shown: $lineShown) }
        .onChange(of: scrubbing) { _, held in
            if held == nil { actions.scrub(.ended) }
        }
    }

    /// The upright bar. Its controls are built here, once for each change
    /// of what the bar shows, and `FoldingBar` places them open or folded,
    /// so a fold builds none of them again.
    private var upright: some View {
        let shape = BarShape(typeSize, line: addressLine)
        let k = shape.scale
        return FoldingBar(
            facts: facts, colors: colors, scrubbing: scrubbing,
            nav: HStack(spacing: 0) {
                navButton("Back", "back", size: 24 * k, frame: 40 * k, enabled: facts.canGoBack) { browser.goBack() }
                if facts.canGoForward {
                    navButton("Forward", "forward", size: 24 * k, frame: 40 * k, enabled: true) { browser.goForward() }
                }
            },
            // The address capsule's height, open or folded, less its 6pt
            // margins.
            row: addressRow(height: shape.address - 12, scale: k),
            newTab: newTabButton(size: 24 * k, frame: shape.control),
            workspaceButton: workspaceButton(size: shape.control, scale: k),
            workspaceLabel: workspaceLabel(size: shape.control, named: false, scale: k),
            otherMedia: frontMedia == nil ? otherMedia.map { otherMediaButton($0, side: shape.tall ? 48 : BarShape.pill.height) } : nil,
            otherMediaInAddress: frontMedia == nil ? otherMedia.map { media in
                CompactMediaButton(tabId: media, colors: colors, tile: Tile.pane, side: 36 * k) { actions.media(media) }
            } : nil,
            speaker: frontMedia.map { speaker($0, scale: shape.tall ? 1 : BarShape.pillScale) },
            progress: ProgressLine(line: $line, shown: $lineShown, colors: colors),
            openBar: { browser.fold.openBar() })
            .padding(.bottom, BarShape.foot)
    }

    /// Another tab's media beside the folded pill: its site's icon.
    private func otherMediaButton(_ media: String, side: Double) -> some View {
        Button { actions.media(media) } label: {
            Group { if let row = facts.otherMediaRow { SiteTile(row: row, size: side < 48 ? Tile.pane : Tile.row) } }
                .frame(width: side, height: side)
                // Beside the pill it is shorter than a touch target, so
                // its tap reaches past its edge to 44pt.
                .contentShape(.circle.inset(by: min(0, side - 44) / 2))
        }
        .workspaceGlass(colors, in: .circle)
        .accessibilityLabel("Video and Audio")
    }

    /// The shield, the pane mark of a split in front, the JavaScript-off
    /// mark and the address, left-aligned, which stay put as the bar folds.
    private func addressRow(height: Double, scale k: Double = 1) -> some View {
        HStack(spacing: 0) {
            shield(size: BarShape.mark * k, frame: CGSize(width: BarShape.markSlot * k, height: height))
            if let split = facts.split {
                splitMenu(split)
            }
            Button {
                if !heldForScrub { actions.address() }
            } label: {
                HStack(spacing: BarShape.labelGap) {
                    if facts.javaScriptOff {
                        Image("javascript-off").resizable().frame(width: 15, height: 15).foregroundStyle(colors.muted)
                            .accessibilityLabel("JavaScript off")
                    }
                    Text(address.text)
                        .font(.system(.subheadline, weight: address.placeholder ? .regular : .semibold))
                        .foregroundStyle(address.placeholder ? colors.muted : colors.ink)
                        .lineLimit(1)
                        // Text shrinks to fit whole. An address too long
                        // even then loses its middle and keeps its public
                        // suffix, which tells a site from a look-alike.
                        .minimumScaleFactor(address.placeholder ? 0.85 : 0.8)
                        .truncationMode(.middle)
                }
                .modifier(AddressPlace(height: height))
                .contentShape(.rect)
            }
            .accessibilityLabel(address.placeholder ? "Search or enter address"
                : "Address, \(address.text)\(facts.javaScriptOff ? ", JavaScript off" : "")")
            // Voice Control takes the words on screen first.
            .accessibilityInputLabels(address.placeholder ? [address.text] : [address.text, "Address"])
            // The bar keeps its height at every text size, so its controls
            // show enlarged on a long press, as a tab bar's do. That long
            // press is the large content viewer's at those sizes.
            .accessibilityShowsLargeContentViewer()
            // Beside the button's tap, which a priority gesture would stop
            // firing at all: the tap skips a touch the hold took instead.
            .simultaneousGesture(scrubGesture(.tabs), isEnabled: !typeSize.isAccessibilitySize)
        }
    }

    /// Hold the address, then slide sideways through the Workspace's tabs;
    /// or the Workspace button, through the Workspaces. SwiftUI has no
    /// press-and-slide gesture of its own, so this is a hold followed by a
    /// drag that starts where the hold left the finger.
    private func scrubGesture(_ kind: ScrubKind) -> some Gesture {
        LongPressGesture(minimumDuration: 0.3)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .global))
            // The state resets when the gesture ends or the system cancels
            // it, and either ends the scrub.
            .updating($scrubbing) { value, held, _ in
                if case .second(true, _) = value { held = kind }
            }
            .onChanged { value in
                // A new touch starts as a press, which may yet be a tap.
                if case .first(true) = value { heldForScrub = false }
                guard case .second(true, let drag) = value else { return }
                heldForScrub = true
                if let drag {
                    actions.scrub(.moved(drag.location))
                } else {
                    actions.scrub(.began(kind))
                }
            }
    }

    /// The sideways bar (12f1): the same capsules in one row, with the
    /// Workspace's name beside its emoji. It doesn't fold.
    private var sideways: some View {
        GlassGroup(spacing: 3) {
            HStack(spacing: BarShape.gap) {
                HStack(spacing: 0) {
                    navButton("Back", "back", size: 22, frame: 40, enabled: facts.canGoBack) { browser.goBack() }
                    if facts.canGoForward {
                        navButton("Forward", "forward", size: 22, frame: 40, enabled: true) { browser.goForward() }
                    }
                }
                // Back alone is a circle.
                .frame(minWidth: RowMetrics.target)
                .glassCapsule(colors)
                HStack(spacing: 0) {
                    addressRow(height: 36)
                        .padding(.trailing, facts.translates || facts.reads ? BarShape.iconLead : 0)
                    if let media = frontMedia { speaker(media) }
                    if facts.translates { TranslateButton(colors: colors).frame(width: 36, height: 44) }
                    if facts.reads { ReaderButton(colors: colors, on: facts.reading).frame(width: 36, height: 44) }
                    ReloadButton(reloads: facts.reloads).frame(width: 36, height: 44)
                }
                .padding(.horizontal, 4)
                .overlay(alignment: .bottom) { ProgressLine(line: $line, shown: $lineShown, colors: colors) }
                .glassCapsule(colors)
                if let split = facts.split, split.run.count > 2 {
                    PaneTray(split: split, tile: 34, inBar: true)
                }
                if frontMedia == nil, let media = otherMedia {
                    CompactMediaButton(tabId: media, colors: colors) { actions.media(media) }
                        .frame(width: RowMetrics.target, height: RowMetrics.target)
                        .workspaceGlass(colors, in: .circle)
                }
                newTabButton(size: 22, frame: RowMetrics.target)
                    .glassCapsule(colors)
                workspaceButton(size: RowMetrics.target, named: true)
                    .glassCapsule(colors)
            }
        }
        .foregroundStyle(colors.ink)
        .overlay(alignment: .top) {
            BarNotices(colors: colors, asks: facts.asks, reading: facts.reading).offset(y: BarNotices.rise)
        }
        // Clear of the screen's rounded corners.
        .padding(.horizontal, BarShape.side)
        .padding(.bottom, BarShape.sidewaysFoot)
    }

    // MARK: Parts

    /// The page in front's media in the address capsule: the speaker on an
    /// accent wash.
    private func speaker(_ media: String, scale s: Double = 1) -> PillSpeaker {
        PillSpeaker(colors: colors, frame: CGSize(width: 30 * s, height: 36 * s), disc: 28 * s, glyph: 13 * s,
                    open: mediaCard == media) { actions.media(media) }
    }

    /// The pane mark: the split drawn as its panes sit, the focused one
    /// filled. It opens the split menu (12b, 12e2).
    private func splitMenu(_ split: Browser.SplitInFront) -> some View {
        let sideways = verticalSize == .compact
        let all = model.children(of: split.split.id).filter { $0.kind == .tab }
        let at = all.firstIndex { $0.id == split.focused } ?? 0
        let titles = split.slots.compactMap { model.row($0)?.displayTitle }
        return Menu {
            Section(split.split.name.isEmpty ? titles.joined(separator: " and ") : split.split.name) {
                let moves = PaneMove.labels(sideways: sideways)
                Button(moves.back.title, systemImage: moves.back.symbol) { actions.split(.move(-1)) }
                    .disabled(at == 0)
                Button(moves.ahead.title, systemImage: moves.ahead.symbol) { actions.split(.move(1)) }
                    .disabled(at == all.count - 1)
                Button("Separate", systemImage: "rectangle.split.2x1.slash") { actions.split(.separate) }
                Button("Rename Split…", systemImage: "character.cursor.ibeam") { actions.split(.rename) }
            }
            Section {
                Button("Close Tab", systemImage: "xmark", role: .destructive) { actions.split(.closeTab) }
                Button(all.count == 2 ? "Close Both" : "Close All", systemImage: "xmark.square", role: .destructive) {
                    actions.split(.closeAll)
                }
            }
        } label: {
            PaneMark(split: split, sideways: sideways, colors: colors)
                .frame(width: 30, height: 36)
                .contentShape(.rect)
        }
        .accessibilityLabel("Split")
        .accessibilityShowsLargeContentViewer()
    }

    private func shield(size: CGFloat, frame: CGSize) -> some View {
        let state = facts.shield
        let removals = facts.removals
        return Button(action: actions.site) {
            Image(state.image)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundStyle(state == .off ? colors.muted : colors.ink)
                // Always deny refused the page's media (17e). No system badge
                // sits on a symbol in a bar button, so the mark is drawn: a
                // badge inside the shield's slot.
                .overlay(alignment: .bottomTrailing) {
                    if facts.denied {
                        Badge(diameter: 13, fill: colors.badge, ring: colors.badge, ringWidth: Stroke.hairline) {
                            Image(systemName: "speaker.slash")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(colors.ink)
                        }
                        .offset(x: 5, y: 4)
                        .accessibilityHidden(true)
                    }
                }
                // How many removal rules the site has, as the desktop's
                // Remove from this site button counts them.
                .overlay(alignment: .topTrailing) {
                    if removals > 0 {
                        Text(removals > 99 ? "99+" : String(removals))
                            .font(.system(size: 9, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(colors.ink)
                            .padding(.horizontal, 3)
                            .frame(minWidth: 13, minHeight: 13)
                            .background(colors.badge, in: .capsule)
                            .offset(x: 7, y: -5)
                            .accessibilityHidden(true)
                    }
                }
                .frame(width: frame.width, height: frame.height)
                .contentShape(.rect)
        }
        .disabled(state == .plain)
        .accessibilityLabel("Site settings")
        .accessibilityShowsLargeContentViewer()
        .accessibilityValue([state == .off ? "Protections off" : nil,
                             facts.denied ? "Video and audio blocked" : nil,
                             removals == 0 ? nil : removals == 1 ? "1 removal rule" : "\(removals) removal rules"]
            .compactMap { $0 }.joined(separator: ", "))
    }

    private func navButton(
        _ label: String, _ symbol: String, size: CGFloat, frame: CGFloat, enabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(symbol)
                .resizable()
                .frame(width: size, height: size)
                .frame(width: frame, height: frame)
                // A 48pt target, the capsule's height, round the 40pt glyph.
                .contentShape(.rect.inset(by: -4))
        }
        .opacity(enabled ? 1 : Dim.disabled)
        .disabled(!enabled)
        .accessibilityLabel(label)
        .accessibilityShowsLargeContentViewer()
    }

    private var tabCount: Int { facts.tabCount }

    private var countText: String { tabCount > 99 ? "∞" : "\(tabCount)" }

    @ViewBuilder private var privateMenu: some View {
        NewPrivateTabButton { actions.privateSession(true) }
        Button("Exit Private Workspace", systemImage: "xmark", role: .destructive) { actions.privateSession(false) }
    }

    private var isPrivateSession: Bool { facts.isPrivateSession }

    /// The Workspace button: its emoji, or the private mask, with the tab
    /// count at its corner, and sideways its name beside. It opens the
    /// Workspace sheet, or the private one.
    private func workspaceButton(size: CGFloat, named: Bool = false, scale k: Double = 1) -> some View {
        Group {
            // The private session's long press is its menu, which opens
            // from the button's frame as New Tab's does.
            if isPrivateSession {
                Menu { privateMenu } label: {
                    workspaceLabel(size: size, named: named, scale: k)
                } primaryAction: {
                    actions.workspace()
                }
            } else {
                Button {
                    if !heldForScrub { actions.workspace() }
                } label: {
                    workspaceLabel(size: size, named: named, scale: k)
                }
            }
        }
        .modifier(WorkspaceButtonAnchor(publishes: horizontalSize == .regular && verticalSize == .regular))
        .accessibilityLabel(isPrivateSession
            ? (tabCount == 1 ? "Private, 1 tab" : "Private, \(tabCount) tabs")
            : "\(workspace.map(WorkspaceTile.name) ?? "Workspace"), \(tabCount) tabs")
        .accessibilityInputLabels(isPrivateSession ? ["Private"] : [workspace.map(WorkspaceTile.name) ?? "Workspace", "Workspace"])
        .accessibilityShowsLargeContentViewer()
        // The private session is one Workspace, and its button's long
        // press is the session's menu.
        .simultaneousGesture(scrubGesture(.workspaces), isEnabled: !typeSize.isAccessibilitySize && !isPrivateSession)
    }

    private func workspaceLabel(size: CGFloat, named: Bool, scale k: Double) -> some View {
        HStack(spacing: BarShape.labelGap) {
            workspaceMark(size: 22 * k)
                .overlay(alignment: .bottomTrailing) {
                    Text(countText)
                        .font(.system(.caption2, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(colors.badge)
                        .padding(.horizontal, 4)
                        .frame(minWidth: 16, minHeight: 16)
                        .background(colors.ink, in: .capsule)
                        // A badge is a mark on its button, which holds
                        // it to the first accessibility size.
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .offset(x: 9, y: 7)
                }
            if named && !typeSize.isAccessibilitySize {
                Text(isPrivateSession ? "Private" : workspace.map(WorkspaceTile.name) ?? "Sval")
                    .font(.system(.body, weight: .semibold))
                    .lineLimit(1)
                    .padding(.leading, BarShape.labelGap)
            }
        }
        .padding(.horizontal, named ? 12 : 0)
        .frame(minWidth: size, minHeight: size)
        .frame(maxWidth: named ? 190 : size)
        .contentShape(.capsule)
    }

    private func workspaceMark(size: CGFloat) -> some View {
        WorkspaceMark(workspace: workspace, isPrivate: isPrivateSession, size: size)
    }

    /// New Tab, whose long press offers a new tab of either kind (13a2) and
    /// closes the tab in front.
    /// The menu opens from the button's frame, which fills its capsule, so
    /// it rises from the capsule's glass that the bar draws around it.
    private func newTabButton(size: CGFloat, frame: CGFloat) -> some View {
        Menu {
            Button("New Tab", systemImage: "plus", action: actions.newTab)
            NewPrivateTabButton { actions.privateSession(true) }
            Divider()
            Button("Close Tab", systemImage: "xmark", role: .destructive, action: actions.closeTab)
                .disabled(!facts.closesTab)
        } label: {
            Image(systemName: "plus")
                .font(.system(size: size - 2, weight: .medium))
                .frame(width: frame, height: frame)
                .contentShape(.circle)
        } primaryAction: {
            actions.newTab()
        }
        .accessibilityLabel("New Tab")
        .accessibilityShowsLargeContentViewer()
    }

    /// The empty address's words. An iPhone's address capsule fits only
    /// "Search" at the standard text size; VoiceOver reads the whole phrase.
    private var placeholder: String {
        horizontalSize == .compact ? "Search" : "Search or enter address"
    }

    private var address: (text: String, placeholder: Bool) {
        switch facts.address {
        case .search: (placeholder, true)
        case .text(let text, let placeholder): (text, placeholder)
        }
    }
}

/// The capsules above the bar: the page's Markup Notes, the download under
/// way, the offer to translate, then the ask for video and audio, which stays nearest the bar. Each
/// rises by its own height and spacing above the one under it.
struct BarNotices: View {
    let colors: BarColors
    let asks: Bool
    let reading: Bool

    var body: some View {
        VStack(spacing: Browser.overBarGap) {
            // Both are the page's, which Reader View covers.
            if !reading { MarkupCapsule(colors: colors) }
            DownloadCapsule(colors: colors)
            if !reading { TranslateOffer(colors: colors) }
            if asks { MediaAsk(colors: colors) }
        }
        .alignmentGuide(.top) { $0[.bottom] - RowMetrics.target }
    }

    /// The offset that sets the notices' foot `Browser.overBarGap` above
    /// the top they are aligned to.
    static let rise = -(RowMetrics.target + Browser.overBarGap)
}
