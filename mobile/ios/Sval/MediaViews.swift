// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// Media is marked in the bar, never over the page, where it would cover
/// a site's own controls at the page's foot. Media on the page in front is
/// the speaker inside the address capsule, because it belongs to that
/// address. Media on another tab shows that tab's icon, because it belongs
/// to the Workspace: beside the folded pill or the sideways bar, and in
/// the open upright bar's address capsule, which has the only room.

/// The speaker in the pill for media on the page in front: lit while it
/// plays or its card is open, muted for a while after it pauses.
struct PillSpeaker: View {
    @Environment(AppModel.self) private var model
    let colors: BarColors
    let frame: CGSize
    let disc: CGFloat
    let glyph: CGFloat
    let open: Bool
    let onTap: () -> Void

    var body: some View {
        let browser: Browser = model.browser
        let playing = browser.currentTabId.map { browser.playingTabs.contains($0) } ?? false
        let muted = browser.currentTabId.map { browser.mutedTabs.contains($0) } ?? false
        let accent = colors.accent
        Button(action: onTap) {
            Image(systemName: muted ? "speaker.slash.fill" : (playing ? "speaker.wave.2.fill" : "speaker.fill"))
                .font(.system(size: glyph, weight: .medium))
                .foregroundStyle(open ? colors.onAccent : (playing ? accent : colors.muted))
                .frame(width: disc, height: disc)
                .background(open ? accent : (playing ? accent.opacity(0.16) : .clear), in: .circle)
                .frame(width: frame.width, height: frame.height)
                .contentShape(.rect)
        }
        .accessibilityLabel("Video and Audio")
        .accessibilityValue(playing ? "Playing" : "Paused")
    }
}

/// Another tab's media, outside the pill: that tab's icon with a speaker at
/// the corner. It opens the same card as the pill's speaker.
struct CompactMediaButton: View {
    @Environment(AppModel.self) private var model
    let tabId: String
    let colors: BarColors
    var tile: CGFloat = Tile.row
    var side: CGFloat = RowMetrics.target
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Group {
                if let row = model.row(tabId) {
                    SiteTile(row: row, size: tile)
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.tile(tile)).strokeBorder(colors.edge, lineWidth: Stroke.hairline)
                        }
                        .overlay(alignment: .bottomTrailing) {
                            MediaBadge(colors: colors).offset(x: MediaBadge.offset, y: MediaBadge.offset)
                        }
                }
            }
            .frame(width: side, height: side)
            .contentShape(.rect)
        }
        .accessibilityLabel("Video and Audio")
    }
}

/// The speaker badge on a tab icon, on the glass.
private struct MediaBadge: View {
    let colors: BarColors

    /// How far the badge sits out past its tile's corner.
    static let offset: CGFloat = 5

    var body: some View {
        Badge(diameter: Tile.badge, fill: colors.badge, ring: colors.badge, ringWidth: Stroke.hairline) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(colors.accent)
        }
        .accessibilityHidden(true)
    }
}

/// Where a tab's media plays: its site, or its Workspace when that isn't
/// the one shown.
enum MediaPlace {
    @MainActor
    static func text(of tabId: String, model: AppModel) -> String {
        let row = model.row(tabId)
        let host = row?.url.flatMap { URL(string: $0)?.host() }.map { SiteRules.site(of: $0) ?? $0 } ?? ""
        guard let workspace = model.workspace(of: tabId), workspace != model.browser.workspaceId,
              let home = model.row(workspace) else { return host }
        return "In " + [home.emoji, WorkspaceTile.name(home)].compactMap { $0 }.joined(separator: " ")
    }
}

/// The one place to control media from the bar: the page's artwork, play
/// or pause, skip, the page's own previous and next track, the position,
/// mute, Picture in Picture, Stop, and for a tab behind, Go to Tab. A card
/// above the bar, on the bar's glass in the Workspace's colour; a tap
/// outside closes it.
struct MediaCard: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme
    @Environment(\.scenePhase) private var scenePhase
    let tabId: String
    let onClose: () -> Void

    @State private var info: MediaInfo?
    @State private var scrubbing: Double?
    /// The page's artwork for its media, while the card shows.
    @State private var art: UIImage?

    private var browser: Browser { model.browser }
    /// The Workspace's glass, as the bar under the card wears it.
    private var colors: BarColors {
        BarColors(token: model.tint(of: browser.workspaceId.flatMap(model.row)), dark: scheme == .dark)
    }
    private var accent: Color { colors.accent }

    var body: some View {
        let row = model.row(tabId)
        let front = tabId == browser.currentTabId
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: Space.rowGap) {
                // Another tab's media: its title goes to that tab.
                Button {
                    onClose()
                    browser.select(tabId)
                } label: {
                    HStack(spacing: Space.rowGap) {
                        if let art {
                            Image(uiImage: art)
                                .resizable()
                                .scaledToFill()
                                .frame(width: Tile.large, height: Tile.large)
                                .clipShape(.rect(cornerRadius: Radius.tile(Tile.large)))
                                .accessibilityHidden(true)
                        } else if let row {
                            SiteTile(row: row, size: Tile.large)
                        }
                        VStack(alignment: .leading, spacing: Space.lines) {
                            Text(title(row))
                                .font(.system(.body, weight: .semibold))
                                .lineLimit(1)
                            Text(MediaPlace.text(of: tabId, model: model))
                                .font(.system(.footnote))
                                .foregroundStyle(colors.muted)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .allowsHitTesting(!front)
                CloseCircle(diameter: 32, colors: colors, action: onClose)
            }
            position
            controls()
        }
        .glassCard(colors)
        // Read only while the app is in front, where the card shows.
        .task(id: scenePhase == .active ? tabId : nil) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled {
                info = await browser.mediaInfo(tabId)
                try? await Task.sleep(for: .milliseconds(500))
            }
        }
        .task(id: info?.artwork) {
            guard let url = info?.artwork, let page = row?.url.flatMap(URL.init(string:)) else {
                art = nil
                return
            }
            art = await SiteIcons.shared.artwork(url, page: page)
        }
    }

    private func title(_ row: OutlineRow?) -> String {
        if let title = info?.title, !title.isEmpty { return title }
        return row.map { $0.title.isEmpty ? ($0.url ?? "") : $0.title } ?? ""
    }

    @ViewBuilder private var position: some View {
        if let info, let duration = info.duration, duration > 0 {
            VStack(spacing: 2) {
                Slider(value: Binding(
                    get: { scrubbing ?? info.time },
                    set: { scrubbing = $0 }), in: 0...duration) { editing in
                    if !editing, let to = scrubbing {
                        browser.media(tabId, "seek", value: to)
                        scrubbing = nil
                    }
                }
                .tint(accent)
                .accessibilityLabel("Position")
                HStack {
                    Text(MediaInfo.clock(scrubbing ?? info.time))
                    Spacer()
                    Text(MediaInfo.clock(duration))
                }
                .font(SvalFont.code(.caption2))
                .foregroundStyle(colors.muted)
            }
        } else if info?.live == true {
            HStack(spacing: 8) {
                Capsule().fill(accent).frame(height: 4)
                Text("LIVE")
                    .font(.system(.caption2, weight: .bold))
                    .foregroundStyle(accent)
            }
            .frame(minHeight: 28)
        }
    }

    /// The transport centred between what acts on the media as a whole,
    /// on one row where they fit, as on an iPad, else on two. Every
    /// control shows on every page, and one the media can't take is
    /// dimmed: Previous Track and Next Track where the page handles
    /// neither, skipping on a live stream, Picture in Picture for sound.
    private func controls() -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 16) {
                HStack(spacing: 0) { mute; pictureInPicture }
                    .frame(maxWidth: .infinity, alignment: .leading)
                transport.fixedSize()
                stop.frame(maxWidth: .infinity, alignment: .trailing)
            }
            VStack(spacing: 4) {
                transport.frame(maxWidth: 360)
                HStack(spacing: 0) {
                    mute
                    pictureInPicture
                    Spacer(minLength: 0)
                    stop
                }
            }
        }
    }

    private var transport: some View {
        let paused = info?.paused ?? !browser.playingTabs.contains(tabId)
        let live = info?.live ?? false
        return HStack(spacing: 0) {
            control("backward.end.fill", "Previous Track", enabled: info?.previousTrack == true) {
                browser.media(tabId, "previoustrack")
            }
            Spacer(minLength: 8)
            control("gobackward.15", "Back 15 Seconds", enabled: !live) { browser.media(tabId, "skip", value: -15) }
            Spacer(minLength: 8)
            Button { browser.media(tabId, "toggle") } label: {
                Image(systemName: paused ? "play.fill" : "pause.fill")
                    .font(.system(size: 26))
                    .frame(width: RowMetrics.target, height: RowMetrics.target)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .accessibilityLabel(paused ? "Play" : "Pause")
            Spacer(minLength: 8)
            control("goforward.15", "Forward 15 Seconds", enabled: !live) { browser.media(tabId, "skip", value: 15) }
            Spacer(minLength: 8)
            control("forward.end.fill", "Next Track", enabled: info?.nextTrack == true) {
                browser.media(tabId, "nexttrack")
            }
        }
    }

    private var mute: some View {
        let muted = info?.muted ?? browser.mutedTabs.contains(tabId)
        return control(muted ? "speaker.slash.fill" : "speaker.wave.2.fill", muted ? "Unmute" : "Mute", enabled: true) {
            browser.media(tabId, "mute")
        }
    }

    private var pictureInPicture: some View {
        control("pip.enter", "Picture in Picture", enabled: info?.video ?? false) {
            onClose()
            browser.media(tabId, "pip")
        }
    }

    private var stop: some View {
        control("stop.fill", "Stop", enabled: true) {
            onClose()
            Task { await browser.stopMedia(tabId) }
        }
    }

    private func control(_ symbol: String, _ label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20))
                .frame(width: RowMetrics.target, height: RowMetrics.target)
                .contentShape(.rect)
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : Dim.disabled)
        .accessibilityLabel(label)
    }
}

/// The ask: the page in front tried to play on Ask first. A glass capsule
/// above the bar (17b) whose tap allows media for the page and reloads it;
/// its long-press menu also saves Always allow for the site. × closes it
/// for the page and allows nothing.
struct MediaAsk: View {
    @Environment(AppModel.self) private var model
    let colors: BarColors

    var body: some View {
        let browser: Browser = model.browser
        ClosingCapsule(colors: colors, closeLabel: "Close", onClose: { browser.closeAsk() }) {
            Menu {
                Button("Allow Video and Audio", systemImage: "speaker.wave.2") { browser.allowMediaForVisit() }
                Button("Always Allow on This Site", systemImage: "checkmark.circle") {
                    Task { await browser.alwaysAllowMedia() }
                }
            } label: {
                Label("Allow Video and Audio", systemImage: "speaker.slash")
                    .font(.system(.subheadline, weight: .semibold))
                    .padding(.leading, Space.glassInset)
                    .padding(.trailing, 10)
                    .frame(minHeight: RowMetrics.target)
                    .contentShape(.rect)
            } primaryAction: {
                browser.allowMediaForVisit()
            }
            .accessibilityAction(named: "Always Allow on This Site") {
                Task { await browser.alwaysAllowMedia() }
            }
        }
    }
}
