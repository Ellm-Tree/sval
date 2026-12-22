// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest

/// Translate, over a page in Dutch that the test serves: the offer on the
/// first one, and the bar's button on every one. In the simulator the
/// framework translates nothing, and answers a tap with a sheet of its own.
final class TranslationTests: XCTestCase {
    private static func page(_ title: String, _ text: String) -> String {
        """
        <!doctype html><meta name="viewport" content="width=device-width"><title>\(title)</title>
        <h1>\(title)</h1><p>\(text)</p>
        """
    }

    private func shot(_ name: String) {
        guard let dir = ProcessInfo.processInfo.environment["SVAL_SHOTS"] else { return }
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: dir).appendingPathComponent("translate-\(name).png"))
    }

    func testTheFirstDutchPageOffersToTranslate() throws {
        let local = try LocalPage.start(pages: [
            "/": Self.page("Nieuws", "Het kabinet wil dat gemeenten volgend jaar meer woningen bouwen, maar volgens de Tweede Kamer is dat niet haalbaar."),
            "/en": Self.page("News", "The government wants towns to build more homes next year, but parliament says that is out of reach."),
        ])
        defer { local.stop() }
        let app = XCUIApplication()
        // A simulator can list many languages as the user's own, and a page
        // in one of those isn't offered.
        app.launchArguments = ["-svalDemo", "-svalDemoFresh", "-svalTranslates", "-AppleLanguages", "(en-US)"]
        app.launch()
        let open = { (path: String) in
            app.buttons["New Tab"].firstMatch.tap()
            XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 10))
            app.typeText(local.address + path + "\n")
        }
        XCTAssertTrue(app.buttons["New Tab"].firstMatch.waitForExistence(timeout: 30))
        open("en")
        XCTAssertTrue(app.webViews.staticTexts["News"].waitForExistence(timeout: 20))
        let button = app.buttons.matching(identifier: "Translate to English")
        sleep(3)
        XCTAssertEqual(button.count, 0, "a page in English offers nothing")
        open("")
        XCTAssertTrue(app.webViews.staticTexts["Nieuws"].waitForExistence(timeout: 20))
        XCTAssertTrue(button.firstMatch.waitForExistence(timeout: 8), "a page in Dutch can be translated")
        sleep(1)
        shot("offer")
        XCTAssertEqual(button.count, 2, "the offer and the bar's button")
        app.buttons["Close"].firstMatch.tap()
        sleep(1)
        shot("button")
        XCTAssertEqual(button.count, 1, "the bar's button stays")
    }
}
