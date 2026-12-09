// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AppIntents
import SwiftUI
import WidgetKit

/// New Tab and New Private Tab as controls, for Control Center, the Lock
/// Screen and the Action button. Each runs the intent of the same name,
/// which opens the app (`TabIntents.swift`).
@main
struct SvalControls: WidgetBundle {
    var body: some Widget {
        NewTabControl()
        NewPrivateTabControl()
    }
}

struct NewTabControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "app.sval.ios.controls.new-tab") {
            ControlWidgetButton(action: NewTabIntent()) {
                Label("New Tab", systemImage: "plus")
            }
        }
        .displayName("New Tab")
        .description("Opens a new tab in Sval.")
    }
}

struct NewPrivateTabControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "app.sval.ios.controls.new-private-tab") {
            ControlWidgetButton(action: NewPrivateTabIntent()) {
                Label("New Private Tab", systemImage: "eye.slash")
            }
        }
        .displayName("New Private Tab")
        .description("Opens a new private tab in Sval.")
    }
}
