// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit

/// Sval's colours on a phone. An untinted surface takes the design
/// handoff's tokens (`handoff/mobile-ios/to-code.md`, "Tokens"). A surface
/// in a Workspace's colour, preset or custom, takes every colour from the
/// desktop's own maths ([`DesktopColor`]), which solves each one on the
/// surface so it reads there.
struct Theme: Equatable {
    /// Whether the surface reads dark, which picks the ink: the scheme's,
    /// or for a tinted surface the side its colour's text is solved on.
    let dark: Bool
    /// The Workspace colour the surface takes, as the bar does.
    let tint: WorkspaceTint?
    /// Whether the surface is the private session's.
    let isPrivate: Bool
    /// The tinted surface's colours, solved for the appearance.
    private let window: DesktopColor.Window?

    init(_ scheme: ColorScheme, tint token: String? = nil) {
        let tint = token.flatMap(WorkspaceTint.init(rawValue:))
        self.tint = tint
        isPrivate = token == Theme.privateToken
        let window = tint.flatMap { DesktopColor.window($0.rawValue, dark: scheme == .dark) }
        self.window = window
        dark = isPrivate || (window.map { !$0.darkInk } ?? (scheme == .dark))
    }

    /// The appearance the system's own controls take on this surface, so
    /// a navigation title, a toolbar button or a field's text reads on it
    /// whatever the phone's appearance.
    var colorScheme: ColorScheme { dark ? .dark : .light }

    /// How opaque the Workspace's colour lies over the Workspace sheet's
    /// glass (14b1): thin enough for the glass to show, so the bar and its
    /// sheet read as one thing.
    static let glassSheet = 0.8

    /// The token that puts a surface in the private palette, whatever the
    /// appearance (round 5, the desktop's private header palette).
    static let privateToken = "private"
    /// A card over an untinted dark surface, as the desktop's dialogs are
    /// (`--sval-surface` over `--sval-palette-ink-850`, `sval-dialog.css`).
    static let card: UInt32 = 0x121D4B

    private func pick(_ dark: UInt32, _ light: UInt32) -> Color {
        Color(hex: self.dark ? dark : light)
    }

    var sheet: Color { isPrivate ? Color(hex: 0x0B0628) : window.map { Color(hex: $0.tint) } ?? pick(Theme.card, 0xEEF2FC) }
    /// The places along a Workspace colour's gradient, start first, or nil
    /// for a colour without an end.
    var sheetStops: [UInt32]? { window.flatMap { $0.stops.count > 1 ? $0.stops : nil } }
    /// The angle the gradient starts from, or nil for corner to corner.
    var sheetAngle: Int? { window?.angle }
    /// What the sheet is drawn on: its colour, or the Workspace's
    /// gradient, laid as the desktop's window lays it.
    @ViewBuilder var ground: some View {
        if let stops = sheetStops {
            BlockFill(stops: stops, group: nil, angle: window?.angle)
        } else {
            sheet
        }
    }
    /// The oklch lightness group blocks step off: the Workspace's window,
    /// or with no colour Sval's own (`untintedSurface`), as the desktop
    /// panel and the group editor's preview step them.
    var sheetLightness: Double { window?.lightness ?? DesktopColor.surface(ofWorkspace: nil, dark: dark).l }
    /// Which way blocks step off the sheet (`--sval-block-dir`): lighter,
    /// except on a dark tint too light for the panel's ink to step above.
    var blockDir: Double { window?.blockDir ?? 1 }
    var cell: Color { isPrivate ? Color(hex: 0x0E0730) : window.map { Color(hex: $0.field) } ?? pick(0x1A2758, 0xFFFFFF) }
    /// Private Violet: the private notice, tiles and New Tab.
    static let privateViolet = Color(hex: 0x6A55D6)
    /// The private palette's edges and rules (`--sval-private-line`).
    static let privateEdge = Color(hex: 0xA68CFF)
    /// Private Violet's light step, for text on a dark surface.
    static let privateLabel = Color(hex: 0xC9BFFF)
    /// The private backdrop's deepest violet, under the starfield.
    static let privateNight = Color(hex: 0x06031A)
    var text: Color { window.map { Color(hex: $0.strong) } ?? pick(0xFFFFFF, Palette.ink950) }
    var body: Color { isPrivate ? Color(hex: 0xE2DCFF) : window.map { Color(hex: $0.body) } ?? pick(0xD6DDF0, 0x1C2A6B) }
    var muted: Color {
        isPrivate ? Color(hex: 0xA79FD0) : window.map { Color(hex: $0.muted) }
            ?? (more ? pick(0xB4BEE0, 0x444F80) : pick(0x8F9BC7, 0x4F5B8C))
    }
    /// A rule or a control's edge on the surface, 3:1 on the sheet and its
    /// cells, and stronger under Increase Contrast, as a Workspace colour's
    /// is.
    var line: Color { window.map { Color(hex: $0.line) } ?? (more ? pick(0x8A97C4, 0x6B6B6B) : pick(0x6676A3, 0x858585)) }
    /// Whether the phone asks for more contrast (Increase Contrast).
    private var more: Bool { DesktopColor.contrast.more }
    var divider: Color {
        isPrivate ? Theme.privateEdge.opacity(0.14)
            : dark ? Color(hex: Palette.ice, opacity: 0.10) : Color(hex: Palette.navy, opacity: 0.10)
    }
    /// Sval's cyan and, on a light surface, a blue a step darker than the
    /// action blue, so accent text meets 4.5:1 on the light sheet.
    var accent: Color { window.map { Color(hex: $0.focus) } ?? pick(Palette.neon, 0x1A62F0) }
    var accentWash: Color { dark ? Color(hex: Palette.neon, opacity: 0.16) : Color(hex: Palette.blue, opacity: 0.12) }
    var well: Color {
        isPrivate ? Theme.privateEdge.opacity(0.10)
            : dark ? Color(hex: Palette.ice, opacity: 0.07) : Color(hex: Palette.navy, opacity: 0.05)
    }
    /// Sval's blue on what a tap acts on (`--sval-palette-blue`), the
    /// app's AccentColor. `accent` marks what is selected or in front.
    var action: Color { Theme.blue }
    static let blue = Color(hex: Palette.blue)
    var dangerText: Color { pick(0xFF8A90, 0xC42F3A) }
    var tileRing: Color { pick(0x5A688C, 0x929292) }
    var scrim: Color { dark ? Color(hex: Palette.night, opacity: 0.6) : Color(hex: Palette.ink950, opacity: 0.3) }
    var warning: Color { pick(0xFFB224, 0xB86E00) }
    /// A mark on a `warning` fill.
    var warningInk: Color { dark ? Color(hex: 0x241600) : .white }
    var error: Color { pick(0xFF6B70, 0xC42F3A) }
}

/// The colours of everything drawn on a Workspace's glass: the bar's
/// capsules, the media ask and now-playing capsule, the media card, the
/// Launcher, toasts and the top notice. The glass carries the Workspace's
/// window colour, the one its sheet takes ([`Theme.sheet`]), with that
/// window's ink, so every surface of a Workspace shows one colour.
struct BarColors {
    /// The colour the glass is tinted with ([`workspaceGlass`]): the
    /// Workspace's one colour, or its gradient's middle.
    let layer: Color
    /// The places along the Workspace's gradient, start first, laid over
    /// the glass, or nil for a colour without an end.
    let stops: [UInt32]?
    /// The angle the gradient starts from, or nil for corner to corner.
    let angle: Int?
    let ink: Color
    let muted: Color
    /// Whether the glass's text is dark: its tint reads light.
    let darkInk: Bool

    init(token: String?, dark: Bool) {
        if token == Theme.privateToken {
            layer = Self.privateLayer
            stops = nil
            angle = nil
            darkInk = Self.readsDark(layer, opacity: Self.glassTint, dark: dark)
        } else {
            let theme = Theme(dark ? .dark : .light, tint: token)
            layer = theme.sheet
            stops = theme.sheetStops
            angle = theme.sheetAngle
            darkInk = !theme.dark
        }
        ink = darkInk ? Color(hex: Palette.ink950) : .white
        muted = darkInk ? Color(hex: Palette.ink950, opacity: 0.6) : Color(hex: 0xFFFFFF, opacity: 0.66)
    }

    /// The Workspace's colour, solid: one colour, or its gradient.
    @ViewBuilder var fill: some View {
        if let stops {
            BlockFill(stops: stops, group: nil, angle: angle)
        } else {
            layer
        }
    }

    /// Sval's accent on the glass: the action blue where the ink is dark,
    /// the cyan where it is white, as on the desktop's light and dark
    /// headers.
    var accent: Color { darkInk ? Theme.blue : Color(hex: Palette.neon) }
    /// The ink on a fill of `accent`.
    var onAccent: Color { darkInk ? .white : Color(hex: Palette.ink950) }
    /// A rule between controls on the glass.
    var rule: Color { ink.opacity(0.22) }
    /// The edge of a tile on the glass (`--sval-dialog-border`).
    var edge: Color { darkInk ? Color(hex: Palette.navy, opacity: 0.14) : Color(hex: Palette.ice, opacity: 0.16) }
    /// A badge's disc on the glass: opaque, on the side of the ink's
    /// contrast, so the badge's mark reads whatever is under the glass.
    var badge: Color { darkInk ? .white : Color(hex: 0x0A1140) }

    /// Dark ink or white, whichever reads better on an opaque `fill`.
    static func ink(on fill: Color, dark: Bool) -> Color {
        readsDark(fill, dark: dark) ? Color(hex: Palette.ink950) : .white
    }

    /// How strongly the Workspace's colour tints the bar's glass.
    static let glassTint = 0.55

    /// Whether dark text reads better than white on `color` at `opacity`
    /// over the glass's ground, light or dark: the higher WCAG contrast of
    /// the two, on the mix's relative luminance.
    static func readsDark(_ color: Color, opacity: Double = 1, dark: Bool) -> Bool {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        func linear(_ c: CGFloat) -> Double {
            let c = Double(c)
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        let ground = dark ? 0.012 : 1.0
        let mix = { (c: CGFloat) in opacity * linear(c) + (1 - opacity) * ground }
        let l = 0.2126 * mix(r) + 0.7152 * mix(g) + 0.0722 * mix(b)
        return (l + 0.05) / 0.05 >= 1.05 / (l + 0.05)
    }

    /// The private session's glass: the desktop's private header violet.
    static let privateLayer = Color(hex: 0x8B6CFF)
}

/// A Workspace's or group's colour as the tree syncs it: a preset's
/// token, or a custom colour's JSON. Everything drawn from
/// it comes from the desktop's maths ([`DesktopColor`]).
struct WorkspaceTint: Hashable, Identifiable {
    let rawValue: String

    init?(rawValue: String) {
        guard TintPreset(rawValue: rawValue) != nil || rawValue.hasPrefix("{") else { return nil }
        self.rawValue = rawValue
    }

    var id: String { rawValue }

    private func window(dark: Bool) -> DesktopColor.Window? {
        DesktopColor.window(rawValue, dark: dark)
    }

    /// The colour as a mark on a row, as the desktop panel draws a group's:
    /// its ink on a light surface, or on a dark one (`markOf`).
    func swatch(dark: Bool) -> Color {
        DesktopColor.group(rawValue).map { Color(hex: dark ? $0.invert : $0.base) } ?? .gray
    }

    /// The tile behind a Workspace's emoji: its swatch, one colour or the
    /// places along its gradient, laid at its window's angle, as the
    /// desktop's strip fills its tiles (`swatchOf`). No stops for a
    /// colour the maths refuses.
    func tile(dark: Bool) -> (stops: [UInt32], angle: Int?) {
        (DesktopColor.swatchStops(rawValue, dark: dark), window(dark: dark)?.angle)
    }
}

/// The ten colours a Workspace or group can take by name, in the order
/// the desktop's pickers show them (`SvalColor.PRESETS`).
enum TintPreset: String, CaseIterable, Identifiable {
    case red, orange, yellow, green, cyan, blue, purple, pink, gray, black

    var id: String { rawValue }
}

/// The corner radii Sval's surfaces share.
enum Radius {
    /// Every sheet's corner.
    static let sheet: CGFloat = 38
    /// A card floating over the page: the media card, the Launcher's list.
    static let card: CGFloat = 26
    /// A split's pane on the main screen.
    static let pane: CGFloat = 16
    /// A page's picture: a card in the grid, a split's card, a card in the
    /// scrub.
    static let picture: CGFloat = 14
    /// A split's tray of page tiles, in the tree and in the bar.
    static let tray: CGFloat = 12
    /// A well holding text or a row: an address, a warning, a key.
    static let well: CGFloat = 14
    /// A Workspace's or site's tile, as a share of its size.
    static let tileFactor: CGFloat = 0.28

    /// The corner of a tile `size` across, or of a ring drawn around one.
    static func tile(_ size: CGFloat) -> CGFloat { size * tileFactor }
}

/// The room Sval's surfaces keep between and around their parts.
enum Space {
    /// A sheet's content from the sheet's sides.
    static let sheetSide: CGFloat = 16
    /// A row's content from the leading edge of the row's card.
    static let rowInset: CGFloat = 12
    /// A row's title to its subtitle.
    static let lines: CGFloat = 2
    /// A row's tile or glyph to the text beside it.
    static let rowGap: CGFloat = 12
    /// Glass buttons side by side.
    static let buttons: CGFloat = 10
    /// The text in a floating glass card or capsule from its sides.
    static let glassInset: CGFloat = 14
    /// The leading of a notice's subheadline and footnote text.
    static let noticeLeading: CGFloat = 3
    /// A split's tray around its tiles.
    static let trayInset: CGFloat = 2
}

/// The line widths Sval's surfaces share.
enum Stroke {
    /// The edge of a card, a well or a tray.
    static let hairline: CGFloat = 1
    /// A tile's ring, a mark's outline and a dashed placeholder.
    static let ring: CGFloat = 1.5
    /// The ring of the tile in front.
    static let selected: CGFloat = 2
    /// A dashed outline's dash and gap.
    static let dash: [CGFloat] = [4, 3]
    /// The bar under the focused pane of a split.
    static let underline: CGFloat = 4
}

/// How far Sval fades what it shows in a passing state.
enum Dim {
    /// The starfield behind first run and the private pages.
    static let starfield = 0.7
    /// A tab open on another device, which this phone can't show.
    static let elsewhere = 0.4
    /// A control that can't act now.
    static let disabled = 0.35
    /// A pane of a split that isn't in view.
    static let offstage = 0.55
    /// The ground under text laid over a page's picture.
    static let overPicture = 0.85
    /// A page dot that isn't the current one, in the muted ink.
    static let pageDot = 0.5
    /// The outline of a coloured group, as strong as the desktop panel's
    /// (`sval-panel.css`).
    static let groupEdge = 0.3
}

/// The sizes of a site's or Workspace's tile by where it shows.
enum Tile {
    /// In a row of a sheet or the Launcher.
    static let row: CGFloat = 28
    /// In a card's or the scrub's title strip.
    static let strip: CGFloat = 16
    /// A pane's tile in a split's tray.
    static let pane: CGFloat = 20
    /// Alone on a card with no picture, and in the media card.
    static let large: CGFloat = 44
    /// Beside a page's or a row's title.
    static let heading: CGFloat = 36
    /// A badge at a tile's corner, across.
    static let badge: CGFloat = 17
}

/// The fixed sizes of SF Symbols that sit in a slot of their own.
enum Glyph {
    /// A trailing ×, a chevron, a card bar's mark.
    static let mark = Font.system(size: 13, weight: .semibold)
    /// A mark beside a toast's or a drop half's subheadline text.
    static let besideCaption = Font.system(size: 15, weight: .semibold)
    /// A row's leading glyph, at body text's size.
    static let row: CGFloat = 17
    /// The glyph of a control with a 44pt target, on glass or a card.
    static let control: CGFloat = 17
    /// A status mark at a row's trailing end.
    static let status = Font.system(size: 13)
    /// The plus on a pane that waits for a page.
    static let placeholder = Font.system(size: 12, weight: .semibold)
    /// The width a row's leading glyph takes when the row has no tile.
    static let slot: CGFloat = 20
}

/// The heights Sval's rows share, each at least the 44pt target.
enum RowMetrics {
    /// The least side of anything a finger taps (HIG, Buttons).
    static let target: CGFloat = 44
    /// A row in a chooser sheet: Move to…, Split With….
    static let chooser: CGFloat = 50
    /// A suggestion in the Launcher, with its site under its title.
    static let suggestion: CGFloat = 54
    /// A tab in the Workspace tree, with its site under its title.
    static let tab: CGFloat = 56
    /// A group in the Workspace tree.
    static let group: CGFloat = 48
}

/// A row's title: one line at the standard text sizes, and up to three at
/// the accessibility sizes, where one line holds a word or two.
private struct TitleLines: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
    }
}

/// A row's least height. At the accessibility sizes its text is taller
/// than that, so the row keeps room above and below it.
private struct RowHeight: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let least: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(.vertical, typeSize.isAccessibilitySize ? 12 : 0)
            .frame(minHeight: least)
    }
}

/// A sheet's title: in the bar at the standard text sizes. A bar holds its
/// title to a few sizes past the standard one, so at the accessibility
/// sizes the title heads the sheet's content, where it grows with the
/// text, and the bar keeps its buttons.
private struct SheetTitleMode: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let subtitle: String?

    func body(content: Content) -> some View {
        // A bar with no subtitle of its own leaves the subtitle to the
        // heading too.
        if typeSize.isAccessibilitySize || (subtitle != nil && !barShowsSubtitle) {
            content
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .principal) { Color.clear.accessibilityHidden(true) }
                }
                .barInset(edge: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: Space.lines) {
                        Text(title)
                            .font(.system(.title3, weight: .bold))
                            .accessibilityAddTraits(.isHeader)
                        if let subtitle {
                            Text(subtitle).font(.system(.footnote)).opacity(0.7)
                        }
                    }
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Space.sheetSide)
                    .padding(.bottom, 8)
                }
        } else {
            content.navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// A sheet's bar, or that of a page pushed in one: the system's navigation
/// bar with the title, a subtitle where there is one, and, where the page
/// closes the sheet, the close button.
private struct SheetPageBar: ViewModifier {
    let title: String
    let subtitle: String?
    let onDone: (() -> Void)?

    func body(content: Content) -> some View {
        titled(content)
            .sheetTitleMode(title, subtitle: subtitle)
            .toolbar {
                if let onDone {
                    ToolbarItem(placement: .topBarTrailing) {
                        CloseButton(action: onDone)
                    }
                }
            }
    }

    @ViewBuilder private func titled(_ content: Content) -> some View {
        if let subtitle {
            content.navigationTitle(title).barSubtitle(subtitle)
        } else {
            content.navigationTitle(title)
        }
    }
}

extension View {
    func sheetPage(_ title: String, subtitle: String? = nil, onDone: (() -> Void)? = nil) -> some View {
        modifier(SheetPageBar(title: title, subtitle: subtitle, onDone: onDone))
    }

    func sheetTitleMode(_ title: String, subtitle: String? = nil) -> some View {
        modifier(SheetTitleMode(title: title, subtitle: subtitle))
    }
    func titleLines() -> some View { modifier(TitleLines()) }
    func rowHeight(_ least: CGFloat) -> some View { modifier(RowHeight(least: least)) }
}

/// The animations Sval's controls share. Under Reduce Motion each is a
/// short fade or none, as the caller picks.
enum Motion {
    /// A quick change in place: a row or group opening or closing, a
    /// control or a colour changing, a picture fading in.
    static let disclose = Animation.easeOut(duration: 0.15)
    /// A card, toast or step coming and going over the page.
    static let overlay = Animation.easeOut(duration: overlayDuration)
    /// `overlay`'s length, for a UIKit animation of the same kind.
    static let overlayDuration = 0.2
    /// The short fade a moving panel or scrub becomes under Reduce Motion.
    static let reduced = Animation.easeOut(duration: 0.12)
    /// The bar folding or opening, and the walkthrough's ring moving
    /// along the bar.
    static let glide = Animation.smooth(duration: 0.4)
    /// The Workspace swipe's badge coming and going, and its dots passing
    /// to the next Workspace.
    static let swap = Animation.smooth(duration: 0.25)
    /// The bar or a split pane going where a swipe let go of it, at the
    /// speed the finger left it with (`releaseVelocity`).
    static func page(velocity: Double) -> Animation {
        .interpolatingSpring(duration: 0.3, bounce: 0, initialVelocity: velocity)
    }

    /// A finger's `speed` along the swipe, in points a second, as a
    /// spring's initial velocity from `from` to `to`: Apple measures it in
    /// the animated change, so a second at that speed covers `speed`
    /// divided by the distance left. Negative while the finger heads away.
    static func releaseVelocity(_ speed: CGFloat, from: CGFloat, to: CGFloat) -> Double {
        let left = to - from
        return left == 0 ? 0 : Double(speed / left)
    }

    /// `animation`, or under Reduce Motion `reduced`, which is none unless
    /// the caller gives one. For `withAnimation`; a view's own animation
    /// and transition take `motion` and `motionTransition`.
    static func unless(_ reduceMotion: Bool, _ animation: Animation, else reduced: Animation? = nil) -> Animation? {
        reduceMotion ? reduced : animation
    }
}

private struct MotionAnimation<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let reduced: Animation?
    let value: Value

    func body(content: Content) -> some View {
        content.animation(Motion.unless(reduceMotion, animation, else: reduced), value: value)
    }
}

private struct MotionTransition: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let transition: AnyTransition

    func body(content: Content) -> some View {
        content.transition(reduceMotion ? .opacity : transition)
    }
}

extension View {
    /// Animates a change of `value` with `animation`, or under Reduce
    /// Motion with `reduced`, which is none unless the caller gives one.
    func motion<Value: Equatable>(_ animation: Animation, reduced: Animation? = nil, value: Value) -> some View {
        modifier(MotionAnimation(animation: animation, reduced: reduced, value: value))
    }

    /// Comes and goes by `transition`, or by a fade under Reduce Motion.
    func motionTransition(_ transition: AnyTransition) -> some View {
        modifier(MotionTransition(transition: transition))
    }
}

/// Sval's typefaces, scaled with Dynamic Type from the text style each
/// size stands in for. Outfit is for titles and brand marks; lists, forms
/// and controls take the system's text styles, as Apple's apps do.
enum SvalFont {
    static func outfit(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle) -> Font {
        .custom("Outfit", size: size, relativeTo: style).weight(weight)
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle) -> Font {
        .custom("JetBrains Mono", size: size, relativeTo: style).weight(weight)
    }

    /// JetBrains Mono at `style`'s size.
    static func code(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        mono(size(of: style), weight, relativeTo: style)
    }

    /// Outfit at `style`'s size.
    static func title(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font {
        outfit(size(of: style), weight, relativeTo: style)
    }

    /// `style`'s size at the default text size, from the HIG's iOS Dynamic
    /// Type table (Typography, Large).
    static func size(of style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        default: 17
        }
    }
}

/// The base colours Sval's own surfaces mix from, as `Color(hex:)` takes
/// them. The desktop's names are given where it has one.
enum Palette {
    /// The darkest ink (`--sval-palette-ink-950`).
    static let ink950: UInt32 = 0x060A2E
    /// The action blue (`--sval-palette-blue`).
    static let blue: UInt32 = 0x1F6BFF
    /// The cyan accent on a dark surface (`--sval-palette-neon`).
    static let neon: UInt32 = 0x5CF2FF
    /// The deep blue a light surface's wells, edges and glows are mixed from.
    static let navy: UInt32 = 0x13328F
    /// The pale cyan a dark surface's wells and edges are mixed from.
    static let ice: UInt32 = 0xA6E8FF
    /// The deepest ground: first run's well, the dark scrim.
    static let night: UInt32 = 0x03051A
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity)
    }
}

/// A coloured group's block in the tree, as the desktop panel paints it
/// (`sval-panel.css`, `--sval-block`): opaque, its lightness a step off the
/// surface it sits on, stopped where its text still reads, its hue and
/// chroma the group's (`SvalColor.groupBlock`).
enum GroupBlock {
    /// The block of `tint` on a surface of oklch lightness `surface` that
    /// reads dark or light and steps blocks `blockDir`. `selected` is the
    /// row in front, which the desktop moves off the block and deepens.
    static func color(_ tint: WorkspaceTint, dark: Bool, surface: Double, blockDir: Double = 1, selected: Bool = false) -> Color {
        Color(hex: fill(tint, dark: dark, surface: surface, blockDir: blockDir, selected: selected)[0])
    }

    /// The block's fill: its one colour, or for a block of its own
    /// lightness with a second colour the stops of its gradient
    /// (`DesktopColor.ownBlock`), the same on every surface.
    static func fill(_ tint: WorkspaceTint, dark: Bool, surface: Double, blockDir: Double = 1,
                     selected: Bool = false) -> [UInt32] {
        if let own = DesktopColor.ownBlock(tint.rawValue) { return selected ? own.selected : own.rest }
        let hex = DesktopColor.groupBlock(tint.rawValue, surface: surface, surfaceDark: dark, dir: blockDir,
                                          shift: selected ? 1 : 0, selected: selected)
        // A colour this build can't draw is grey.
        return [hex ?? 0x808080]
    }

    /// The angle a group's own gradient starts from, or nil for corner to
    /// corner (`fill`).
    static func angle(_ tint: WorkspaceTint) -> Int? {
        DesktopColor.ownBlock(tint.rawValue)?.angle
    }
}

extension EnvironmentValues {
    /// The Workspace colour a sheet over the browser takes, as its bar
    /// does: the Workspace sheet, and what opens from it.
    @Entry var sheetTint: String?

    /// The phone's own appearance, which Sval's colours are solved for. A
    /// sheet in a Workspace's colour sets `colorScheme` to the side its
    /// colour reads on, for the system's controls (`Theme.colorScheme`);
    /// this stays the phone's, so the colours don't flip with it.
    @Entry var appearance: ColorScheme = .light

    /// The colours of the surface a view is on: its sheet's Workspace
    /// colour (`sheetTint`) solved for the phone's appearance. A view on a
    /// sheet or under the browser reads this, and builds a `Theme` itself
    /// only for a colour that is not its surface's.
    var theme: Theme { Theme(appearance, tint: sheetTint) }
}

/// Puts a sheet in a Workspace's colour: its views take the colour
/// (`sheetTint`), and the system's controls on it take the side the colour
/// reads on (`Theme.colorScheme`), so a title or a toolbar button reads on
/// a pale colour in dark and on a deep one in light.
struct SheetTint: ViewModifier {
    @Environment(\.appearance) private var appearance
    let token: String?

    func body(content: Content) -> some View {
        content
            .environment(\.sheetTint, token)
            .preferredColorScheme(Theme(appearance, tint: token).colorScheme)
    }
}

/// A sheet over the browser in its Workspace's colour ([`SheetTint`]),
/// with the corner every sheet takes.
struct TintedSheet: ViewModifier {
    let token: String?

    func body(content: Content) -> some View {
        content
            .sheetTint(token)
            .presentationCornerRadius(Radius.sheet)
    }
}

/// A sheet's or a pushed page's ground in its Workspace's colour, under
/// a list that draws none of its own. The Workspace sheet is glass with
/// its colour thin over it, so a page pushed in it takes the same.
struct SheetGround: ViewModifier {
    @Environment(\.theme) private var theme
    var glass = false

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background {
                if glass {
                    SheetGlassFill(ground: theme.ground).ignoresSafeArea()
                } else {
                    theme.ground.ignoresSafeArea()
                }
            }
    }
}

/// Selects a field's whole text as the field starts editing, as the
/// desktop's rename does. SwiftUI's selection binding loses to the caret
/// UIKit places when the field takes focus, so this asks UIKit itself once
/// editing has begun. `text` is what the field holds when it opens, which
/// tells it from any other field starting to edit.
struct SelectsAllWhenEditing: ViewModifier {
    let text: String

    func body(content: Content) -> some View {
        content.onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { note in
            guard let field = note.object as? UITextField, field.text == text, !text.isEmpty else { return }
            DispatchQueue.main.async {
                field.selectAll(nil)
                Diagnostics.log("rename: selected the name")
            }
        }
    }
}

extension View {
    /// Puts a sheet in a Workspace's colour ([`SheetTint`]).
    func sheetTint(_ token: String?) -> some View {
        modifier(SheetTint(token: token))
    }

    /// A sheet in a Workspace's colour with the sheets' corner
    /// ([`TintedSheet`]).
    func tintedSheet(_ token: String?) -> some View {
        modifier(TintedSheet(token: token))
    }

    /// See `SheetGround`.
    func sheetGround(glass: Bool = false) -> some View {
        modifier(SheetGround(glass: glass))
    }

    func selectsAllWhenEditing(_ text: String) -> some View {
        modifier(SelectsAllWhenEditing(text: text))
    }
}

/// Fades a scrolling list's rows out at an edge with more to scroll to, so
/// rows never end in a hard cut against a header, a footer or a card's
/// edge, as the desktop's Workspace strip fades while it overflows. A
/// run that scrolls sideways, the pins row and the strip, fades at its
/// sides.
struct ScrollEdgeFade: ViewModifier {
    @State private var moreBefore = false
    @State private var moreAfter = false
    let axis: Axis

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: [Bool].self) { geometry in
                let sideways = axis == .horizontal
                let offset = sideways ? geometry.contentOffset.x + geometry.contentInsets.leading
                    : geometry.contentOffset.y + geometry.contentInsets.top
                let size = sideways ? geometry.contentSize.width + geometry.contentInsets.leading + geometry.contentInsets.trailing
                    : geometry.contentSize.height + geometry.contentInsets.top + geometry.contentInsets.bottom
                let room = sideways ? geometry.containerSize.width : geometry.containerSize.height
                return EdgeFade.edges(offset: offset, size: size, room: room)
            } action: { _, edges in
                moreBefore = edges[0]
                moreAfter = edges[1]
            }
            .edgeFade(axis, before: moreBefore, after: moreAfter)
    }
}

/// The fade at a scrolling view's edges, for a view that reports which
/// edges have more to scroll to itself: the grid's collection view, which
/// `onScrollGeometryChange` doesn't see.
struct EdgeFade: ViewModifier {
    let axis: Axis
    let before: Bool
    let after: Bool
    let length: CGFloat = 32

    /// Whether there is more to scroll to before and after, for content
    /// `size` long scrolled `offset` into `room`.
    static func edges(offset: CGFloat, size: CGFloat, room: CGFloat) -> [Bool] {
        [offset > 1, size - room - offset > 1]
    }

    func body(content: Content) -> some View {
        content.mask {
            let layout = axis == .horizontal ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
            layout {
                edge(fades: before, before: true)
                Color.black
                edge(fades: after, before: false)
            }
        }
    }

    @ViewBuilder private func edge(fades: Bool, before: Bool) -> some View {
        let start: UnitPoint = axis == .horizontal ? (before ? .leading : .trailing) : (before ? .top : .bottom)
        let end: UnitPoint = axis == .horizontal ? (before ? .trailing : .leading) : (before ? .bottom : .top)
        let fill = fades ? AnyShapeStyle(LinearGradient(colors: [.clear, .black], startPoint: start, endPoint: end))
            : AnyShapeStyle(Color.black)
        Rectangle()
            .fill(fill)
            .frame(width: axis == .horizontal ? length : nil, height: axis == .vertical ? length : nil)
    }
}

extension View {
    /// See `ScrollEdgeFade`.
    func scrollEdgeFade(_ axis: Axis = .vertical) -> some View { modifier(ScrollEdgeFade(axis: axis)) }

    /// See `EdgeFade`.
    func edgeFade(_ axis: Axis, before: Bool, after: Bool) -> some View {
        modifier(EdgeFade(axis: axis, before: before, after: after))
    }
}
