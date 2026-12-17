// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AppIntents
import Foundation

/// Where an intent hands its `SvalLink` once the app runs it. `SvalApp`
/// sets it, and it stays nil in an extension. The intents are built into
/// the controls' extension too, because iOS opens the app for a control
/// only when the app and the extension both carry the control's intent.
@MainActor
enum IntentLinks {
    static var open: ((SvalLink) async -> Void)?
}

/// Sval's New Tab action, in Shortcuts and Spotlight and as a control.
struct NewTabIntent: AppIntent {
    static let title: LocalizedStringResource = "New Tab"
    static let description = IntentDescription("Opens a new tab in Sval.")
    @available(iOS 26, *)
    static var supportedModes: IntentModes { .foreground(.immediate) }
    /// iOS 18 has no modes: the intent opens the app to run.
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        await IntentLinks.open?(.newTab)
        return .result()
    }
}

/// Sval's New Private Tab action, in Shortcuts and Spotlight and as a
/// control.
struct NewPrivateTabIntent: AppIntent {
    static let title: LocalizedStringResource = "New Private Tab"
    static let description = IntentDescription("Opens a new private tab in Sval.")
    @available(iOS 26, *)
    static var supportedModes: IntentModes { .foreground(.immediate) }
    /// iOS 18 has no modes: the intent opens the app to run.
    static let openAppWhenRun = true

    @MainActor
    func perform() async throws -> some IntentResult {
        await IntentLinks.open?(.newPrivateTab)
        return .result()
    }
}
