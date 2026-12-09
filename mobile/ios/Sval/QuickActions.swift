// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit

/// The Home Screen quick actions: the menu a long press on Sval's icon
/// shows. Info.plist lists them (`UIApplicationShortcutItems`). SwiftUI's
/// scene has no hook for a quick action, so a scene delegate of Sval's
/// takes them: one that launched the app arrives with the scene's
/// connection, and one picked while the app runs arrives on its own.
enum QuickAction: String {
    case newTab = "app.sval.ios.new-tab"
    case newPrivateTab = "app.sval.ios.new-private-tab"

    /// The model a quick action acts through, which `SvalApp` sets before
    /// any scene connects. `AppDependency` can't serve here: it resolves
    /// only inside an intent's perform and stops the app anywhere else.
    @MainActor static weak var model: AppModel?

    @MainActor
    static func perform(_ item: UIApplicationShortcutItem) async -> Bool {
        guard let action = QuickAction(rawValue: item.type), let model else { return false }
        await model.openNewTabFromOutside(private: action == .newPrivateTab)
        return true
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = QuickActionSceneDelegate.self
        return configuration
    }
}

final class QuickActionSceneDelegate: NSObject, UIWindowSceneDelegate {
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let item = connectionOptions.shortcutItem else { return }
        // Covered before the first frame, which a task started here could
        // follow.
        if QuickAction(rawValue: item.type) == .newPrivateTab { QuickAction.model?.hidesBrowserForPrivate = true }
        Task { _ = await QuickAction.perform(item) }
    }

    func windowScene(_ windowScene: UIWindowScene,
                     performActionFor shortcutItem: UIApplicationShortcutItem) async -> Bool {
        await QuickAction.perform(shortcutItem)
    }
}
