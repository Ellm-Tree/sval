// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import WebKit
import XCTest
@testable import Sval

/// A tab the user comes to goes to where a computer read it (direct sync
/// spec §6), through the app's own screen.
final class PickUpTests: AppModelTestCase {
    private var server: PageServer!
    private var window: UIWindow!
    private let long = AppHarness.id(), other = AppHarness.id()

    override func setUp() async throws {
        try await super.setUp()
        UserDefaults.standard.set(true, forKey: AppModel.directKey)
        addTeardownBlock { UserDefaults.standard.removeObject(forKey: AppModel.directKey) }
        let server = try await PageServer.start()
        self.server = server
        addTeardownBlock { server.stop() }
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        addTeardownBlock { @MainActor [window] in window?.isHidden = true }
    }

    private func address(_ path: String) -> String { "http://127.0.0.1:\(server.port)\(path)" }

    /// The phone with a long page's tab, read here once, behind another.
    private func launchedWithLongTabBehind() async throws -> AppModel {
        let workspace = AppHarness.id()
        try await harness.peerEdits([
            ["kind": "addWorkspace", "name": "Desk", "id": workspace],
            ["kind": "addTab", "parent": workspace, "name": "Long", "url": address("/long1"), "id": long],
            ["kind": "addTab", "parent": workspace, "name": "Other", "url": address("/page"), "id": other],
        ])
        try await harness.peerEdits([["kind": "setSetting", "key": "sval.device.name.bb", "valueJson": #""Mac""#]],
                                    in: settingsDocument)
        let model = try await harness.launch()
        window.rootViewController = UIHostingController(
            rootView: RootView().environment(model).environment(model.toasts))
        window.makeKeyAndVisible()
        try await harness.until("direct sync runs") { model.direct != nil }
        model.browser.select(long)
        try await reaches(0, on: "/long1", in: model)
        model.browser.select(other)
        return model
    }

    private func place(_ path: String, _ n: Int) -> DirectPlace {
        let quote = DirectPlace.Quote(exact: "This is paragraph number \(n).", prefix: "", suffix: "")
        return DirectPlace(tab: long, url: address(path), at: Double(n) / 20, quote: quote, device: "bb")
    }

    /// Waits until the long tab shows `path` with paragraph `n` at the top.
    private func reaches(_ n: Int, on path: String, in model: AppModel, line: UInt = #line) async throws {
        let script = "return location.pathname + ' ' + Math.round(scrollY / 600)"
        var last: String?
        for _ in 0..<100 {
            last = try? await model.browser.pages[long]?.view
                .callAsyncJavaScript(script, contentWorld: .defaultClient) as? String
            if last == "\(path) \(n)" { return }
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTFail("the page is at \(last ?? "nothing"), not \(path) \(n)", line: line)
    }

    func testATabReadOnAComputerWhileInFrontMovesOnceComeBackTo() async throws {
        let model = try await launchedWithLongTabBehind()
        model.browser.select(long)
        model.takePlaces([place("/long1", 7)])
        try await Task.sleep(for: .seconds(1))
        try await reaches(0, on: "/long1", in: model)
        model.browser.select(other)
        model.browser.select(long)
        try await reaches(7, on: "/long1", in: model)
    }

    func testATabGoesToThePageReadOnAComputer() async throws {
        let model = try await launchedWithLongTabBehind()
        model.takePlaces([place("/long2", 9)])
        model.browser.select(long)
        try await reaches(9, on: "/long2", in: model)
        try await harness.until("it says so") { model.toasts.current?.undo != nil }
        model.toasts.current?.undo?()
        try await reaches(0, on: "/long1", in: model)
    }

    func testATabWithTypedTextStaysOnItsPage() async throws {
        let model = try await launchedWithLongTabBehind()
        let page = try XCTUnwrap(model.browser.pages[long])
        page.noteTyping()
        model.takePlaces([place("/long2", 9)])
        model.browser.select(long)
        try await Task.sleep(for: .seconds(2))
        try await reaches(0, on: "/long1", in: model)
    }
}
