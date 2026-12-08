// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// What a confirm says, and its one action. The words are the desktop's
/// (`SvalPanelModel`'s `isolationText` and `moveAcrossJarsText`).
struct ConfirmText: Equatable {
    let title: String
    let body: String
    let primary: String
    var destructive = false

    /// Before Workspace `name` is isolated or stops being isolated: every
    /// tab in it reloads in its new jar (isolated workspaces spec §5).
    static func isolation(name: String, isolated: Bool) -> ConfirmText {
        isolated
            ? ConfirmText(
                title: "Isolate the “\(name)” Workspace?",
                body: "Sites in it won’t see your sign-ins from other Workspaces. Every tab in it reloads, and you’ll need to sign in again on sites you use here.",
                primary: "Isolate Workspace")
            : ConfirmText(
                title: "Stop isolating the “\(name)” Workspace?",
                body: "Its tabs will share sign-ins with your other Workspaces. Every tab in it reloads, and sign-ins and site data kept only here are deleted.",
                primary: "Stop isolating", destructive: true)
    }

    /// Before a move takes `tabs` tabs into Workspace `name`, whose jar is
    /// another (isolated workspaces spec §6).
    static func moveAcrossJars(name: String, tabs: Int) -> ConfirmText {
        tabs == 1
            ? ConfirmText(
                title: "Move this tab to “\(name)”?",
                body: "It reloads in “\(name)”, which has separate sign-ins. You may need to sign in again.",
                primary: "Move")
            : ConfirmText(
                title: "Move \(tabs) tabs to “\(name)”?",
                body: "They reload in “\(name)”, which has separate sign-ins. You may need to sign in again.",
                primary: "Move tabs")
    }
}

/// Isolating a Workspace or stopping, asked for and not yet confirmed.
struct IsolationChange {
    let workspace: String
    /// The Workspace's name, as the confirm gives it.
    let name: String
    let isolated: Bool

    var text: ConfirmText { .isolation(name: name, isolated: isolated) }
}

extension View {
    /// Asks what `text` says of `item` while it holds one, and runs `act`
    /// with it on yes. Cancel, the system's, clears it.
    func asks<Item>(_ item: Binding<Item?>, _ text: @escaping (Item) -> ConfirmText,
                    then act: @escaping (Item) -> Void) -> some View {
        confirmationDialog(item.wrappedValue.map(text)?.title ?? "", isPresented: Binding(presenting: item),
                           titleVisibility: .visible, presenting: item.wrappedValue) { value in
            let words = text(value)
            Button(words.primary, role: words.destructive ? .destructive : nil) { act(value) }
        } message: { value in
            Text(text(value).body)
        }
    }
}
