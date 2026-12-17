// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AppIntents
import Foundation

/// Sval's Open Address action in Shortcuts. New Tab and New Private Tab
/// live beside the controls that share them (`TabIntents.swift`).
struct OpenAddressIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Address"
    static let description = IntentDescription("Opens a web address in a new tab in Sval.")
    @available(iOS 26, *)
    static var supportedModes: IntentModes { .foreground(.immediate) }
    /// iOS 18 has no modes: the intent opens the app to run.
    static let openAppWhenRun = true

    @Parameter(title: "Address")
    var address: URL

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$address) in Sval")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        await IntentLinks.open?(.open(address))
        return .result()
    }
}

/// The actions Sval offers without setup, which Spotlight lists. Each
/// phrase names the app, as App Shortcuts require.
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
