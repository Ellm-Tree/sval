// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// The link the share sheet's Open in Sval hands the app carries the shared
/// address through whole.
final class OpenInSvalTests: XCTestCase {
    func testAnAddressSurvivesTheLink() throws {
        let pages = [
            "https://example.com/",
            "https://example.com/a path?q=1&r=two#frag",
            "http://example.com/?url=https%3A%2F%2Fother.example%2F",
        ]
        for text in pages {
            let page = try XCTUnwrap(URL(string: text.replacingOccurrences(of: " ", with: "%20")))
            let link = try XCTUnwrap(OpenInSval.link(to: page))
            XCTAssertEqual(link.scheme, "sval")
            XCTAssertEqual(OpenInSval.page(in: link), page)
        }
    }

    func testAWebAddressIsNoOpenLink() throws {
        XCTAssertNil(OpenInSval.page(in: try XCTUnwrap(URL(string: "https://example.com/?url=x"))))
        XCTAssertNil(OpenInSval.page(in: try XCTUnwrap(URL(string: "sval://other?url=https://example.com"))))
    }
}
