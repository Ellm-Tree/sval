// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// The `sval://` links Sval's extensions open the app with read back as
/// what they asked for, a shared address whole.
final class SvalLinkTests: XCTestCase {
    func testAnAddressSurvivesTheLink() throws {
        let pages = [
            "https://example.com/",
            "https://example.com/a%20path?q=1&r=two#frag",
            "http://example.com/?url=https%3A%2F%2Fother.example%2F",
        ]
        for text in pages {
            let page = try XCTUnwrap(URL(string: text))
            let link = try XCTUnwrap(SvalLink.open(page).url)
            XCTAssertEqual(link.scheme, "sval")
            XCTAssertEqual(SvalLink(link), .open(page))
        }
    }

    func testTheNewTabLinksReadBack() throws {
        for asked in [SvalLink.newTab, .newPrivateTab] {
            XCTAssertEqual(SvalLink(try XCTUnwrap(asked.url)), asked)
        }
    }

    func testOtherLinksAskForNothing() throws {
        XCTAssertNil(SvalLink(try XCTUnwrap(URL(string: "https://example.com/?url=x"))))
        XCTAssertNil(SvalLink(try XCTUnwrap(URL(string: "sval://other?url=https://example.com"))))
        XCTAssertNil(SvalLink(try XCTUnwrap(URL(string: "sval://open"))))
    }
}
