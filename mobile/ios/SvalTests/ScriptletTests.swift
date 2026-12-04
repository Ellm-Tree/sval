// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// The lists' scriptlets: the library's fetch and the scripts a page runs.
@MainActor
final class ScriptletTests: XCTestCase {
    /// An origin as a document's `window.origin` gives it.
    func testAnOriginIsWrittenAsTheDocumentGivesIt() {
        let origin = { Page.origin(of: URL(string: $0)) }
        XCTAssertEqual(origin("https://Music.YouTube.com/watch?v=1"), "https://music.youtube.com")
        XCTAssertEqual(origin("https://example.com:443/"), "https://example.com")
        XCTAssertEqual(origin("http://example.com:8080/a"), "http://example.com:8080")
        XCTAssertEqual(origin("http://[::1]:8080/"), "http://[::1]:8080")
        XCTAssertNil(origin("about:blank"))
        XCTAssertNil(origin("file:///tmp/a.html"))
        XCTAssertNil(origin("blob:https://example.com/1"))
    }

    /// A page's scriptlets run only in a document of the origins named, with
    /// the globals uBlock Origin's scriptlets share.
    func testAScriptRunsOnlyInItsOrigins() {
        let source = Page.scriptletSource("setConstant(\"a\", \"1\");",
                                          origins: ["https://a.example", "https://b.example"])
        XCTAssertTrue(source.contains("[\"https:\\/\\/a.example\",\"https:\\/\\/b.example\"].includes(window.origin)"))
        XCTAssertTrue(source.contains("const scriptletGlobals = {};\nsetConstant(\"a\", \"1\");"))
    }

    /// A file that doesn't match the pin refuses the whole library, and
    /// nothing is kept.
    func testAFileOffThePinIsRefused() async throws {
        let directory = try temporaryDirectory(self)
        let library = await ScriptletLibrary.fetch(in: directory) { _, _ in
            .changed(Data("export const x = 1;\n".utf8), .init())
        }
        XCTAssertNil(library)
        XCTAssertFalse(FileManager.default.fileExists(
            atPath: directory.appending(path: ScriptletLibrary.copyName).path(percentEncoded: false)))
        XCTAssertNil(ScriptletLibrary.stored(in: directory))
    }

    /// The scriptlets a launch runs before its first check are those the
    /// last check kept.
    func testTheKeptScriptletRulesMakeTheEngineAgain() throws {
        let directory = try temporaryDirectory(self)
        let library = try uboResources(converted: """
            [{"name": "set-constant.js", "aliases": ["set.js"], "dependencies": [],
              "source": "function setConstant(a, b) {}"}]
            """)
        let applied = ScriptletLibrary.Applied(
            lists: [.init(lines: scriptletLines(list: "example.com##+js(set, ads, 0)\n##.banner\n"), trusted: true)],
            myFilters: "")
        XCTAssertEqual(applied.lists.first?.lines, "example.com##+js(set, ads, 0)\n")
        ScriptletLibrary.Applied.write(applied, in: directory)
        let read = try XCTUnwrap(ScriptletLibrary.Applied.read(in: directory))
        XCTAssertEqual(read, applied)
        let engine = try XCTUnwrap(read.engine(library: library))
        XCTAssertTrue(engine.pageScript(url: "https://example.com/", protected: true).contains("setConstant("))
        ScriptletLibrary.Applied.write(nil, in: directory)
        XCTAssertNil(ScriptletLibrary.Applied.read(in: directory))
    }
}
