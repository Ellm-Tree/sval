// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import XCTest
@testable import Sval

/// The Launcher's field completes a site from history in the same call that
/// takes each key, so every key typed lands in the field.
@MainActor
final class LauncherFieldTests: XCTestCase {
    private var window: UIWindow!
    private var field: FocusingTextField!
    private var coordinator: LauncherField.Coordinator!
    private var text = ""
    private var autofill: Autofill?

    override func setUp() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        window.isHidden = false
        let sites = ["https://en.wikipedia.org/wiki/Night_train", "https://example.com/"]
            .compactMap(LauncherIndex.Site.init)
        let launcher = LauncherField(
            text: Binding { self.text } set: { self.text = $0 },
            autofill: Binding { self.autofill } set: { self.autofill = $0 },
            focused: .constant(true), original: "", ink: .label,
            site: { LauncherIndex.autofill($0, sites: sites) }, onSubmit: {}, onEscape: {})
        coordinator = launcher.makeCoordinator()
        field = FocusingTextField(frame: CGRect(x: 0, y: 100, width: 300, height: 44))
        field.delegate = coordinator
        window.addSubview(field)
        XCTAssertTrue(field.becomeFirstResponder())
    }

    override func tearDown() async throws {
        field.resignFirstResponder()
        window.isHidden = true
        window = nil
    }

    /// Types `string` a key at a time, as UIKit does: each key replaces the
    /// selection, and a key the delegate lets through lands and reports
    /// itself.
    private func type(_ string: String) {
        for key in string {
            let selected = try! XCTUnwrap(field.selectedTextRange)
            let range = NSRange(location: field.offset(from: field.beginningOfDocument, to: selected.start),
                                length: field.offset(from: selected.start, to: selected.end))
            let key = String(key)
            guard coordinator.textField(field, shouldChangeCharactersIn: range, replacementString: key) else { continue }
            field.text = ((field.text ?? "") as NSString).replacingCharacters(in: range, with: key)
            let caret = field.position(from: field.beginningOfDocument, offset: range.location + key.utf16.count)!
            field.selectedTextRange = field.textRange(from: caret, to: caret)
            coordinator.edited(field)
        }
    }

    /// The selected part of the field's text.
    private var selected: String {
        guard let range = field.selectedTextRange else { return "" }
        return field.text(in: range) ?? ""
    }

    func testEveryKeyLandsWhileASiteCompletes() {
        type("e")
        XCTAssertEqual(field.text, "en.wikipedia.org/", "e completes the first site it starts")
        XCTAssertEqual(selected, "n.wikipedia.org/", "the completed part is selected")
        type("x")
        XCTAssertEqual(field.text, "example.com/", "the next key replaces the completion and completes again")
        type("ample.com")
        XCTAssertEqual(field.text, "example.com/")
        XCTAssertEqual(text, "example.com/", "the Launcher reads the field's text")
        XCTAssertEqual(autofill?.typed, "example.com")
        XCTAssertEqual(autofill?.url.absoluteString, "https://example.com/")
    }

    func testDeletingTheCompletionKeepsWhatWasTyped() {
        type("ex")
        XCTAssertEqual(selected, "ample.com/")
        XCTAssertTrue(coordinator.textField(field, shouldChangeCharactersIn: NSRange(location: 2, length: 10),
                                            replacementString: ""), "a delete completes nothing")
        field.text = "ex"
        coordinator.edited(field)
        XCTAssertEqual(text, "ex")
        XCTAssertNil(autofill)
    }
}
