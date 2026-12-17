// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit
import WebKit

// The app runs on iOS 18 and later. Liquid Glass and the controls that came
// with it are iOS 26's, so each is reached through here, with the plain
// iOS 18 control in its place on the earlier system.

extension Browser {
    /// Whether a page runs to the screen's foot under the bar. WebKit learns
    /// what covers a page's foot only from `obscuredContentInsets`, which is
    /// iOS 26's. On iOS 18 a page under the bar would lay its fixed and
    /// sticky elements behind the bar, so the page ends at the bar's top
    /// and the bar never folds.
    static var pageUnderBar: Bool {
        if #available(iOS 26, *) { true } else { false }
    }

    /// The room a page leaves at its foot for the bar on a system where it
    /// can't run under it ([`pageUnderBar`]).
    static func pageFoot(sideways: Bool) -> CGFloat {
        guard !pageUnderBar else { return 0 }
        return sideways ? sidewaysBarRoom : barRoom + pageGap
    }

    /// How far a bar's band reaches above the bar: the gap the page keeps
    /// above the capsules ([`pageUnderBar`]).
    static var bandRise: CGFloat {
        pageUnderBar ? 0 : pageGap
    }

    /// The safe area the browser screen ignores at its foot, where the
    /// bar sits clear of it by its own margin. A page that ends at the
    /// bar's top also stays full height under the keyboard, as WebKit
    /// keeps a focused field clear of it itself, and the bar stays at its
    /// foot. Moved with the keyboard, both come back after the keyboard
    /// has gone, and the band between them shows bare. One modifier
    /// ignores both: ignored apart, the screen still shifts by the home
    /// indicator's inset as the keyboard leaves.
    static var bottomIgnored: SafeAreaRegions {
        pageUnderBar ? .container : .all
    }
}

extension WKWebView {
    /// How much of the page's foot the bar covers, which WebKit keeps fixed
    /// and sticky elements clear of. Always zero where a page never runs
    /// under the bar ([`Browser.pageUnderBar`]).
    var barCover: CGFloat {
        get {
            if #available(iOS 26, *) { obscuredContentInsets.bottom } else { 0 }
        }
        set {
            if #available(iOS 26, *) {
                obscuredContentInsets = UIEdgeInsets(top: 0, left: 0, bottom: newValue, right: 0)
            }
        }
    }
}

extension View {
    /// Apple's glass button, or on iOS 18 the bordered button it replaced.
    @ViewBuilder func glassButtonStyle() -> some View {
        if #available(iOS 26, *) { buttonStyle(.glass) } else { buttonStyle(.bordered) }
    }

    /// Apple's prominent glass button, or on iOS 18 the prominent bordered
    /// button it replaced.
    @ViewBuilder func glassProminentButtonStyle() -> some View {
        if #available(iOS 26, *) { buttonStyle(.glassProminent) } else { buttonStyle(.borderedProminent) }
    }

    /// A bar of `content` at `edge` that the view's scroll edge effect runs
    /// under. iOS 18 draws no scroll edge effect, so there it is an inset.
    @ViewBuilder func barInset<Content: View>(edge: VerticalEdge, spacing: CGFloat? = nil,
                                              @ViewBuilder content: () -> Content) -> some View {
        if #available(iOS 26, *) {
            safeAreaBar(edge: edge, spacing: spacing, content: content)
        } else {
            safeAreaInset(edge: edge, spacing: spacing, content: content)
        }
    }

    /// The navigation bar's subtitle. iOS 18's bar has none, so there
    /// `sheetTitleMode` heads the sheet with it.
    @ViewBuilder func barSubtitle(_ subtitle: String) -> some View {
        if #available(iOS 26, *) { navigationSubtitle(subtitle) } else { self }
    }
}

/// Whether the navigation bar shows a subtitle ([`View.barSubtitle`]).
var barShowsSubtitle: Bool {
    if #available(iOS 26, *) { true } else { false }
}

/// A sheet's close button: the system's close button, or on iOS 18 an ×
/// on a circle.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        if #available(iOS 26, *) {
            Button(role: .close, action: action)
        } else {
            Button(action: action) {
                Label("Close", systemImage: "xmark").labelStyle(.iconOnly)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.circle)
        }
    }
}

/// A sheet's confirming button, such as Save or Done. iOS 18 has no
/// confirm role, and its bar sets the confirmation action in bold.
struct ConfirmButton: View {
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        if #available(iOS 26, *) {
            Button(title, role: .confirm, action: action)
        } else {
            Button(title, action: action)
        }
    }
}

/// A button with the close role around a label of its own. iOS 18 has no
/// close role, so there the label alone says what the button does.
struct CloseRoleButton<Label: View>: View {
    let action: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        if #available(iOS 26, *) {
            Button(role: .close, action: action, label: label)
        } else {
            Button(action: action, label: label)
        }
    }
}

/// Flexible room between bottom bar items. iOS 26 groups the items on
/// either side into their own glass; iOS 18 spreads them with a spacer.
struct BarSpace: ToolbarContent {
    var body: some ToolbarContent {
        if #available(iOS 26, *) {
            ToolbarSpacer(.flexible, placement: .bottomBar)
        } else {
            ToolbarItem(placement: .bottomBar) { Spacer() }
        }
    }
}

extension ToolbarContent {
    /// Leaves the item off the glass the bar's items share. iOS 18's bar
    /// draws no such glass.
    @ToolbarContentBuilder func withoutSharedBackground() -> some ToolbarContent {
        if #available(iOS 26, *) { sharedBackgroundVisibility(.hidden) } else { self }
    }
}

/// Glass shapes that merge and morph into each other within `spacing`, or
/// on iOS 18, which has no such glass, the content as it is.
struct GlassGroup<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        if #available(iOS 26, *) {
            GlassEffectContainer(spacing: spacing, content: content)
        } else {
            content()
        }
    }
}

extension View {
    /// The identity a piece of glass morphs by inside a `GlassGroup`,
    /// drawn from the nearby glass as it comes and goes.
    @ViewBuilder func glassIdentity(_ id: Int, in space: Namespace.ID) -> some View {
        if #available(iOS 26, *) {
            glassEffectID(id, in: space).glassEffectTransition(.matchedGeometry)
        } else {
            self
        }
    }
}

extension WKNavigationAction {
    /// Whether the action came with no modifier key held. iOS 18 before
    /// 18.4 doesn't say, and a touch holds none.
    var withoutModifierKeys: Bool {
        if #available(iOS 18.4, *) { modifierFlags.isEmpty } else { true }
    }
}

extension WKDownload {
    /// Whether the user started the download, as a tap on a link does.
    /// iOS 18 before 18.2 doesn't say, so such a download counts as the
    /// page's own, which Sval asks about first.
    var startedByUser: Bool {
        if #available(iOS 18.2, *) { isUserInitiated } else { false }
    }
}

/// A glass sheet's ground: its Workspace's colour laid thin, so the glass
/// iOS 26 gives every sheet shows through. iOS 18's sheet has no glass,
/// so there the colour lies over a blur of what is behind the sheet.
struct SheetGlassFill<Ground: View>: View {
    let ground: Ground

    var body: some View {
        if #available(iOS 26, *) {
            ground.opacity(Theme.glassSheet)
        } else {
            ZStack {
                Rectangle().fill(.regularMaterial)
                ground.opacity(Theme.glassSheet)
            }
        }
    }
}
