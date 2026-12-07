// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// Answers each address from `files`, and fails any other.
final class ListFiles: @unchecked Sendable {
    private let lock = NSLock()
    private var asked: [String] = []
    let files: [String: String]

    init(_ files: [String: String]) { self.files = files }

    var requests: [String] { lock.withLock { asked } }

    func download(_ url: URL, _ validators: ContentBlocker.Validators?) -> ContentBlocker.Fetched {
        lock.withLock { asked.append(url.absoluteString) }
        return files[url.absoluteString].map { .changed(Data($0.utf8), .init()) } ?? .failed
    }
}

/// A downloaded list's `!#include` lines, each put in its line's place
/// (`ContentBlocker.inlined`).
final class ListIncludeTests: XCTestCase {
    private let base = URL(string: "https://lists.example.com/filters/main.txt")!

    func testAnIncludeIsPutInItsLinesPlace() async {
        let files = ListFiles([
            "https://lists.example.com/filters/one.txt": "||one.example^\n!#include sub/two.txt",
            "https://lists.example.com/filters/sub/two.txt": "||two.example^\n!#include ../main.txt",
        ])
        let text = "||main.example^\n!#include one.txt\n!#include https://other.example.com/x.txt\n!#if false\n!#include never.txt\n!#endif\n||end.example^"
        let inlined = await ContentBlocker.inlined(text, base: base, download: { files.download($0, $1) })
        XCTAssertEqual(inlined, "||main.example^\n||one.example^\n||two.example^\n!#include ../main.txt\n!#include https://other.example.com/x.txt\n!#if false\n!#include never.txt\n!#endif\n||end.example^")
        XCTAssertEqual(files.requests, ["https://lists.example.com/filters/one.txt",
                                        "https://lists.example.com/filters/sub/two.txt"])
    }

    func testAListWithoutIncludesIsAsDownloaded() async {
        let files = ListFiles([:])
        let text = "||main.example^\n! #include one.txt\n"
        let inlined = await ContentBlocker.inlined(text, base: base, download: { files.download($0, $1) })
        XCTAssertEqual(inlined, text)
        XCTAssertEqual(files.requests, [])
    }

    func testAFailedIncludeFailsTheList() async {
        let files = ListFiles([:])
        let inlined = await ContentBlocker.inlined("!#include one.txt\n", base: base, download: { files.download($0, $1) })
        XCTAssertNil(inlined)
    }

    func testTooManyIncludesFailTheList() async {
        var answers: [String: String] = [:]
        var text = ""
        for index in 0...ContentBlocker.maxIncludes {
            answers["https://lists.example.com/filters/\(index).txt"] = "||\(index).example^"
            text += "!#include \(index).txt\n"
        }
        let files = ListFiles(answers)
        let inlined = await ContentBlocker.inlined(text, base: base, download: { files.download($0, $1) })
        XCTAssertNil(inlined)
    }

    func testAnIncludeNamedAgainPaysForEachCopy() async {
        let big = String(repeating: "||a.example^\n", count: 256 * 1024)
        let files = ListFiles(["https://lists.example.com/filters/big.txt": big])
        let text = String(repeating: "!#include big.txt\n", count: 3)
        let inlined = await ContentBlocker.inlined(text, base: base, download: { files.download($0, $1) })
        XCTAssertEqual(inlined?.utf8.count, text.utf8.count - 3 * "!#include big.txt".utf8.count + 3 * big.utf8.count)
        let many = String(repeating: "!#include big.txt\n", count: 3000)
        let refused = await ContentBlocker.inlined(many, base: base, download: { files.download($0, $1) })
        XCTAssertNil(refused)
        XCTAssertEqual(files.requests.count, 2, "an include was fetched again")
    }
}
