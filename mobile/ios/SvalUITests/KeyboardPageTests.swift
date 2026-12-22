// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest

/// A page's field with the keyboard up, on a page the tests serve: the
/// page right above the keyboard takes taps, and a page that loads as the
/// keyboard goes fills the screen. Each step saves a screenshot to
/// SVAL_SHOTS when it is set.
final class KeyboardPageTests: XCTestCase {
    private var app: XCUIApplication!

    /// A code field near the page's top, then rows of buttons down past
    /// where the keyboard's top lands, as a sign-in page's Verify sits.
    /// Each button submits the form, which loads `/done`.
    private static let form = """
        <!doctype html><meta name="viewport" content="width=device-width">
        <title>Code</title>
        <style>body{margin:0;font:17px system-ui} header{height:120px;background:#7b5}
        input{display:block;margin:16px auto;font-size:20px;width:60%}
        button{display:block;width:100%;height:40px;margin:0;font-size:15px}</style>
        <header></header>
        <form action="/done"><input id="code" name="code" inputmode="numeric" aria-label="Enter Code">
        \((1...20).map { "<button name=\"row\" value=\"\($0)\">Row \($0)</button>" }.joined())
        </form>
        """
    /// What signing in leads to: a tall page with a line at its top.
    private static let done = """
        <!doctype html><meta name="viewport" content="width=device-width">
        <title>Welcome</title><p>Signed in.</p><div style="height: 3000px"></div>
        """

    override func setUpWithError() throws {
        guard #available(iOS 26, *) else { throw XCTSkip("a page runs under the bar from iOS 26") }
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-svalDemo", "-svalDemoFresh"]
        app.launch()
    }

    private func shot(_ name: String) {
        guard let dir = ProcessInfo.processInfo.environment["SVAL_SHOTS"] else { return }
        let url = URL(fileURLWithPath: dir).appendingPathComponent("keyboard-\(name).png")
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
    }

    func testPageAboveKeyboardTakesTaps() throws {
        let local = try LocalPage.start(pages: ["/form": Self.form, "/done": Self.done])
        defer { local.stop() }
        XCTAssertTrue(app.buttons["New Tab"].firstMatch.waitForExistence(timeout: 30), "the bar shows")
        app.buttons["New Tab"].firstMatch.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 10), "the Launcher takes the keyboard")
        app.typeText(local.address + "form\n")
        let field = app.webViews.textFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 30), "the form loads")
        let window = app.windows.firstMatch.frame

        field.tap()
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 10), "the code field takes the keyboard")
        sleep(1)
        shot("typing")
        XCTAssertEqual(app.webViews.firstMatch.frame.maxY, window.maxY, accuracy: 1,
                       "the page keeps the screen's full height under the keyboard")
        // The page's row just above the keyboard and the bar over it that
        // moves between a form's fields, where the bar's room was before
        // it gave way, takes a tap.
        let done = app.buttons["Done"].firstMatch
        let top = done.exists ? min(keyboard.frame.minY, done.frame.minY) : keyboard.frame.minY
        let above = top - 20
        let row = app.webViews.buttons.allElementsBoundByIndex
            .last { $0.frame.minY < above && $0.frame.maxY > above }
        let label = try XCTUnwrap(row?.label, "a row of the page lies just above the keyboard")
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: window.midX, dy: above)).tap()

        XCTAssertTrue(app.webViews.staticTexts["Signed in."].waitForExistence(timeout: 10),
                      "a tap on \(label), just above the keyboard, submits the form")
        XCTAssertTrue(keyboard.waitForNonExistence(timeout: 10), "the keyboard goes as the next page loads")
        sleep(1)
        shot("signed-in")
        XCTAssertEqual(app.webViews.firstMatch.frame.maxY, window.maxY, accuracy: 1,
                       "the page that loads as the keyboard goes fills the screen")
        XCTAssertTrue(app.buttons["New Tab"].firstMatch.isHittable, "the bar is back once the keyboard has gone")
    }
}
