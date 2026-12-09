// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AppIntents
import Foundation

/// Sval's actions in Shortcuts, Spotlight and Siri, and on the Action
/// button. Each opens the app and acts through the model `SvalApp` hands
/// `AppDependencyManager`.
struct NewTabIntent: AppIntent {
    static let title: LocalizedStringResource = "New Tab"
    static let description = IntentDescription("Opens a new tab in Sval.")
    static let supportedModes: IntentModes = .foreground(.immediate)

    @Dependency private var model: AppModel

    @MainActor
    func perform() async throws -> some IntentResult {
        await model.openNewTabFromOutside(private: false)
        return .result()
    }
}

struct NewPrivateTabIntent: AppIntent {
    static let title: LocalizedStringResource = "New Private Tab"
    static let description = IntentDescription("Opens a new private tab in Sval.")
    static let supportedModes: IntentModes = .foreground(.immediate)

    @Dependency private var model: AppModel

    @MainActor
    func perform() async throws -> some IntentResult {
        await model.openNewTabFromOutside(private: true)
        return .result()
    }
}

struct OpenAddressIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Address"
    static let description = IntentDescription("Opens a web address in a new tab in Sval.")
    static let supportedModes: IntentModes = .foreground(.immediate)

    @Parameter(title: "Address")
    var address: URL

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$address) in Sval")
    }

    @Dependency private var model: AppModel

    @MainActor
    func perform() async throws -> some IntentResult {
        await model.openIncoming(address)
        return .result()
    }
}

/// The actions Sval offers without setup, which Spotlight and Siri list.
/// Each phrase names the app, as App Shortcuts require.
struct SvalShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: NewTabIntent(),
                    phrases: ["New tab in \(.applicationName)", "Open a new \(.applicationName) tab"],
                    shortTitle: "New Tab", systemImageName: "plus")
        AppShortcut(intent: NewPrivateTabIntent(),
                    phrases: ["New private tab in \(.applicationName)",
                              "Open a new private \(.applicationName) tab"],
                    shortTitle: "New Private Tab", systemImageName: "eye.slash")
    }
}
