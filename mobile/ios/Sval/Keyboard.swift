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

/// Reports how much of the view's foot, above the bottom safe area, the
/// keyboard and the bar over it cover. It fills the view it measures for.
///
/// SwiftUI's safe area and UIKit's `keyboardLayoutGuide` don't serve on iOS
/// 26 and 27: with a bar over the keyboard, both come out short by the bottom
/// safe area, and by the bar too once a keyboard with suggestions has shown.
/// The keyboard's notifications have the right frame, except that it leaves
/// out the bar after another app's page, such as a sign-in's, had the
/// keyboard. So the bar is measured where it is.
private struct KeyboardProbe: UIViewRepresentable {
    @Binding var covered: CGFloat

    func makeUIView(context: Context) -> ProbeView { ProbeView() }

    func updateUIView(_ view: ProbeView, context: Context) {
        view.report = { covered = $0 }
    }

    final class ProbeView: UIView {
        var report: ((CGFloat) -> Void)?
        /// Whether the keyboard has gone, or is on its way.
        private var keyboardGone = false

        init() {
            super.init(frame: .zero)
            isUserInteractionEnabled = false
            // The bar is in its place once the keyboard is.
            for change in [UIResponder.keyboardWillShowNotification, UIResponder.keyboardWillChangeFrameNotification,
                           UIResponder.keyboardDidChangeFrameNotification, UIResponder.keyboardDidShowNotification] {
                NotificationCenter.default.addObserver(self, selector: #selector(keyboardChanged), name: change, object: nil)
            }
            NotificationCenter.default.addObserver(
                self, selector: #selector(keyboardHides), name: UIResponder.keyboardWillHideNotification, object: nil)
            NotificationCenter.default.addObserver(
                self, selector: #selector(keyboardHid), name: UIResponder.keyboardDidHideNotification, object: nil)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

        /// On iOS 26 the frames of a keyboard going away still count the bar
        /// that was over it, so none counts until one comes up again.
        @objc private func keyboardHides() {
            keyboardGone = true
            tell(0)
        }

        /// With a hardware keyboard the bar stays at the foot by itself.
        @objc private func keyboardHid() {
            let top = FirstResponder.barTop(in: self) ?? .infinity
            tell(max(0, bounds.maxY - top - safeAreaInsets.bottom))
        }

        /// A field can put its keyboard away while SwiftUI updates its views
        /// (`PairingCodeField.updateUIView`), and SwiftUI drops a change to a
        /// view's state made then.
        private func tell(_ covered: CGFloat) {
            DispatchQueue.main.async { [weak self] in self?.report?(covered) }
        }

        /// The notification's frame is the screen's, and on an iPad the
        /// window may be a part of it.
        @objc private func keyboardChanged(_ note: Notification) {
            if note.name == UIResponder.keyboardWillShowNotification { keyboardGone = false }
            guard !keyboardGone, let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
                  let screen = window?.screen else { return }
            let keyboard = convert(end, from: screen.coordinateSpace)
            // A keyboard floating clear of the foot covers none of it.
            let atFoot = keyboard.maxY >= bounds.maxY && keyboard.minY < bounds.maxY
            guard atFoot else { return tell(0) }
            let top = min(keyboard.minY, FirstResponder.barTop(in: self) ?? .infinity)
            tell(max(0, bounds.maxY - top - safeAreaInsets.bottom))
        }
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

    /// Where the bar over the keyboard starts, in `view`'s coordinates, while
    /// one is on the screen.
    static func barTop(in view: UIView) -> CGFloat? {
        found = nil
        UIApplication.shared.sendAction(#selector(UIResponder.svalReportFirstResponder), to: nil, from: nil, for: nil)
        guard let bar = found?.inputAccessoryView, let window = bar.window, bar.bounds.height > 0 else { return nil }
        let frame = view.convert(bar.convert(bar.bounds, to: window.screen.coordinateSpace), from: window.screen.coordinateSpace)
        return frame.minY < view.bounds.maxY ? frame.minY : nil
    }

    /// Scrolls the list the focused field is in until the field shows.
    static func scrollIntoView() {
        found = nil
        UIApplication.shared.sendAction(#selector(UIResponder.svalReportFirstResponder), to: nil, from: nil, for: nil)
        guard let field = found as? UIView else { return }
        var above = field.superview
        while let view = above, !(view is UIScrollView) { above = view.superview }
        guard let list = above as? UIScrollView else { return }
        // A row's room around the field, clear of the fade at the list's edge.
        list.scrollRectToVisible(field.convert(field.bounds.insetBy(dx: 0, dy: -RowMetrics.target), to: list), animated: true)
    }
}

extension UIResponder {
    @objc fileprivate func svalReportFirstResponder() {
        FirstResponder.found = self
    }
}

/// Keeps a view's foot above the keyboard and the bar over it, and the field
/// in use in sight. Before iOS 26 SwiftUI's own room for the keyboard is
/// right, but a form inside a scrolling page stays where it is.
private struct FootClearsKeyboard: ViewModifier {
    @State private var covered: CGFloat = 0

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .padding(.bottom, covered)
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .animation(Motion.overlay, value: covered)
                .background { KeyboardProbe(covered: $covered).ignoresSafeArea() }
        } else {
            content
                // The form has its new height a moment after this says so.
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { _ in
                    DispatchQueue.main.asyncAfter(deadline: .now() + Motion.overlayDuration) { FirstResponder.scrollIntoView() }
                }
                .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { _ in
                    FirstResponder.scrollIntoView()
                }
        }
    }
}

extension View {
    /// See `FootClearsKeyboard`.
    func footClearsKeyboard() -> some View {
        modifier(FootClearsKeyboard())
    }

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
