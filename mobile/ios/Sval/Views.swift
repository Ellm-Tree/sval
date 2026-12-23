// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import QuickLook
import SwiftUI
import WebKit

@main
struct SvalApp: App {
    @UIApplicationDelegateAdaptor private var delegate: AppDelegate
    @State private var model: AppModel?

    init() {
        #if DEBUG
        // Hosting the unit tests, the app shows an empty scene and runs no
        // model: each test builds its own over edges of its own, and the
        // app's would reach the network and the shared state beside them.
        let model = LaunchOption.given("-svalUnitTestHost") ? nil : AppModel()
        #else
        let model: AppModel? = AppModel()
        #endif
        _model = State(initialValue: model)
        // The shortcuts, the controls and the quick actions act through this
        // model.
        IntentLinks.open = model.map { model in
            { link in if let url = link.url { await model.openIncoming(url) } }
        }
        QuickAction.model = model
    }

    var body: some Scene {
        WindowGroup {
            if let model {
                RootView()
                    .environment(model)
                    .environment(model.toasts)
            }
        }
    }
}

/// The sky iOS shows while Sval starts (`LaunchScreen.storyboard`), drawn
/// as the storyboard draws it, for a launch that keeps the browser hidden
/// past iOS's launch screen.
struct LaunchSky: View {
    var body: some View {
        Color(hex: Palette.ink950)
            .overlay { Image("starfield").resizable().scaledToFill().opacity(Dim.starfield) }
            .overlay { Image("mark").resizable().scaledToFit().frame(width: 144, height: 144) }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        // No navigation stack here: the Workspace panel's own stack would
        // nest in it, and SwiftUI gives a nested stack's bars to the outer.
        Group {
            // Setup covers the browser and never replaces it, so a link
            // from another app always has a browser to open in.
            BrowserView()
                .overlay { if model.hidesBrowserForPrivate { LaunchSky() } }
                .fullScreenCover(isPresented: Binding(
                    get: { model.showsSetup },
                    set: { if !$0 { model.settingUp = false; model.offeringDefaultBrowser = false } })) {
                    FirstRunView()
                }
        }
        // A finished download shows in Quick Look over everything, sheets
        // and setup included (`Downloads.preview`).
        .quickLookPreview(Binding(get: { model.browser.downloads.preview },
                                  set: { model.browser.downloads.preview = $0 }))
        // Sval is the default browser: a link another app opens comes here.
        .onOpenURL { url in Task { await model.openIncoming(url) } }
        .onContinueUserActivity(TabHandoff.activityType) { activity in
            Task { await model.openHandoff(activity) }
        }
        .environment(\.appearance, systemScheme)
        .onChange(of: contrast, initial: true) { _, now in
            DesktopColor.contrast.more = now == .increased
        }
        .task(id: scenePhase) {
            // Passes run while the app is open: on opening, then on the
            // desktop's interval.
            guard scenePhase == .active else { return }
            model.browser.offerHandoff()
            // iOS may have asked about the local network, and the user said
            // yes, since the last try.
            model.direct?.run.look()
            while !Task.isCancelled {
                await model.sync()
                try? await Task.sleep(for: AppModel.interval)
            }
        }
    }
}

extension OutlineRow {
    /// What a row is called wherever the app shows it: a tab's label, the
    /// name the user gave it, stands in for its page's title
    /// (`displayName` on the desktop, spec §5.1), and a title held back
    /// from the tree (`TitleHold`) stands in for the one written.
    @MainActor var title: String { label ?? TitleHold.shared.held(id) ?? name }

    /// What a row reads as: its title, or for a row without one what the
    /// desktop's panel calls it (`_untitled`, `tabPlaceholder`). A tab
    /// reads as its host without `www.`, its whole address where it has no
    /// host, or New Tab for a blank page (`isBlankPageURL`).
    @MainActor var displayTitle: String {
        guard title.isEmpty else { return title }
        switch kind {
        case .workspace: return "Untitled Workspace"
        case .group: return "Untitled group"
        default:
            guard let url, !["about:blank", "about:home", "about:newtab"].contains(url) else { return "New Tab" }
            guard let host = URL(string: url)?.host(), !host.isEmpty else { return url }
            return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        }
    }
}
