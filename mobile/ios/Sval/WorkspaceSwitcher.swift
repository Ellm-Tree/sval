// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit

/// While the bar is swiped, the Workspace in front, and the one the swipe
/// would switch to sliding in after it as the bar does, with where the
/// nearer one sits in the order, on glass in its colour.
struct WorkspaceSwipeHUD: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let current: OutlineRow
    let target: OutlineRow?
    /// How far the swipe has gone toward `target`, from 0 to 1.
    let progress: CGFloat
    /// Whether the swipe heads left, which brings `target` in from the right.
    let leftward: Bool
    let order: [OutlineRow]
    /// The widest the card has been while it shows, so it keeps its size
    /// as the Workspace it slides past leaves it.
    @State private var widest: CGFloat = 0

    var body: some View {
        let nearer = progress > 0.5 ? target ?? current : current
        // The glass and dots pass from this Workspace's colours to the
        // next's as the swipe goes.
        let from = colors(of: current), to = target.map(colors(of:)) ?? from
        let blend = { (a: Color, b: Color) in a.mix(with: b, by: Double(progress)) }
        let shift = reduceMotion ? 0 : (leftward ? -widest : widest)
        VStack(spacing: 8) {
            ZStack {
                label(current)
                    .offset(x: shift * progress)
                    .opacity(1 - progress)
                if let target {
                    label(target)
                        .offset(x: -shift * (1 - progress))
                        .opacity(progress)
                }
            }
            if order.count <= 12 {
                PageDots(count: order.count, current: order.firstIndex { $0.id == nearer.id } ?? 0,
                         on: blend(from.ink, to.ink), off: blend(from.muted, to.muted).opacity(Dim.pageDot), height: 6)
                    .animation(.smooth(duration: 0.25), value: nearer.id)
            }
        }
        .padding(.horizontal, Space.glassInset)
        .padding(.vertical, 12)
        .frame(minWidth: widest)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { widest = max(widest, $0) }
        .clipShape(.rect(cornerRadius: Radius.card))
        .glassEffect(workspaceGlass(blend(from.layer, to.layer), interactive: false), in: .rect(cornerRadius: Radius.card))
        .accessibilityHidden(true)
    }

    private func colors(of row: OutlineRow) -> BarColors {
        BarColors(token: model.tint(of: row), dark: scheme == .dark)
    }

    private func label(_ row: OutlineRow) -> some View {
        HStack(spacing: Space.rowGap) {
            WorkspaceTile(workspace: row, size: 32)
            Text(WorkspaceTile.name(row))
                .font(.system(.body, weight: .semibold))
                .foregroundStyle(colors(of: row).ink)
                .lineLimit(1)
        }
    }
}

/// A field that takes one emoji, typed on the system's emoji keyboard.
struct EmojiField: UIViewRepresentable {
    @Binding var emoji: String
    let placeholder: String
    var size: CGFloat = 44

    func makeUIView(context: Context) -> UITextField {
        let field = EmojiTextField()
        field.textAlignment = .center
        field.font = .systemFont(ofSize: size)
        field.tintColor = .clear
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        field.text = emoji
        field.placeholder = placeholder
    }

    func makeCoordinator() -> Coordinator { Coordinator(emoji: $emoji) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        let emoji: Binding<String>
        init(emoji: Binding<String>) { self.emoji = emoji }

        /// Keeps the last emoji typed, so a second tap replaces the first.
        /// The robot marks an agent's Workspace alone, so a tap on it keeps
        /// the emoji there was: the desktop's picker never offers it, and a
        /// desktop reads it as none (`unreserved`).
        @objc func changed(_ field: UITextField) {
            let picked = (field.text ?? "").last.map(String.init) ?? ""
            let isEmoji = picked.unicodeScalars.first?.properties.isEmojiPresentation == true
                || picked.unicodeScalars.count > 1
            if picked.unicodeScalars.first?.value != 0x1F916 {
                emoji.wrappedValue = isEmoji ? picked : ""
            }
            field.text = emoji.wrappedValue
        }
    }
}

/// A text field that opens the emoji keyboard, as the desktop's emoji
/// picker opens on the Workspace's tile.
final class EmojiTextField: UITextField {
    override var textInputMode: UITextInputMode? {
        UITextInputMode.activeInputModes.first { $0.primaryLanguage == "emoji" } ?? super.textInputMode
    }
}
