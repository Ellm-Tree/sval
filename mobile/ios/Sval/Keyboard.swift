// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit

/// A Hide Keyboard button in the bar over the keyboard. The iPhone's
/// keyboard has no key of its own that puts it away, and a field with
/// several lines has no Return that does. SwiftUI puts the bar over its
/// own fields alone, so `EmojiField`'s keyboard goes without it.
struct HidesKeyboard: ViewModifier {
    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Hide Keyboard", systemImage: "keyboard.chevron.compact.down", action: Keyboard.hide)
            }
        }
    }
}

enum Keyboard {
    /// Ends editing in whichever field has the keyboard.
    static func hide() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    /// How much of the screen's foot the keyboard covers as it ends the
    /// change `note` tells of. A keyboard floating clear of the foot
    /// covers none.
    static func height(_ note: Notification) -> CGFloat {
        guard let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let screen = note.object as? UIScreen else { return 0 }
        let bounds = screen.bounds
        guard end.maxY >= bounds.maxY, end.minY < bounds.maxY else { return 0 }
        return bounds.maxY - end.minY
    }
}

/// The responder that has the keyboard focus. UIKit offers no getter for
/// it, and an action sent to no target starts at the first responder
/// (`UIApplication.sendAction(_:to:from:for:)`), where every responder
/// answers with itself.
@MainActor
enum FirstResponder {
    fileprivate static weak var found: UIResponder?

    /// The class of the responder that answered, or "none".
    static var kind: String {
        found = nil
        UIApplication.shared.sendAction(#selector(UIResponder.svalReportFirstResponder), to: nil, from: nil, for: nil)
        return found.map { String(describing: type(of: $0)) } ?? "none"
    }
}

extension UIResponder {
    @objc fileprivate func svalReportFirstResponder() {
        FirstResponder.found = self
    }
}

extension View {
    /// Puts a Hide Keyboard button over the keyboard ([`HidesKeyboard`]).
    func hidesKeyboard() -> some View {
        modifier(HidesKeyboard())
    }
}

/// A UIKit text field for a SwiftUI view that asks for the keyboard
/// before the field is in a window: the field takes it once it is.
final class FocusingTextField: UITextField {
    var wantsFocus = false
    /// Takes Esc on a hardware keyboard, which otherwise goes up the
    /// responder chain.
    var onEscape: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if wantsFocus, window != nil, !isFirstResponder { becomeFirstResponder() }
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        if let onEscape, presses.contains(where: { $0.key?.keyCode == .keyboardEscape }) {
            onEscape()
            return
        }
        super.pressesBegan(presses, with: event)
    }

    override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        if onEscape != nil, presses.contains(where: { $0.key?.keyCode == .keyboardEscape }) { return }
        super.pressesEnded(presses, with: event)
    }
}

/// How the keyboard changes what covers a page's foot. The page keeps its
/// full height under the keyboard, and WebKit keeps a focused field clear
/// of the keyboard itself, so a page counts only what Sval puts over it.
struct KeyboardCover: Equatable {
    /// Whether the bar has given its room to the page, under a keyboard
    /// taller than the bar.
    var barGone = false
    /// How far the bar rises over a keyboard strip shorter than itself,
    /// as a hardware keyboard's shortcuts are.
    var lift: CGFloat = 0

    /// What covers a page's foot where the bar alone covers `bar`.
    func cover(_ bar: CGFloat) -> CGFloat {
        barGone || bar == 0 ? 0 : bar + lift
    }
}
