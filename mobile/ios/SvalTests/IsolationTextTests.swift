// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import XCTest
@testable import Sval

/// The confirms before isolating a Workspace and before a move across
/// jars say what the desktop's say (`isolationText`, `moveAcrossJarsText`).
final class IsolationTextTests: XCTestCase {
    func testIsolatingAsksWithTheDesktopsWords() {
        XCTAssertEqual(ConfirmText.isolation(name: "Work", isolated: true), ConfirmText(
            title: "Isolate the “Work” Workspace?",
            body: "Sites in it won’t see your sign-ins from other Workspaces. Every tab in it reloads, and you’ll need to sign in again on sites you use here.",
            primary: "Isolate Workspace"))
    }

    func testStoppingIsDestructive() {
        XCTAssertEqual(ConfirmText.isolation(name: "Work", isolated: false), ConfirmText(
            title: "Stop isolating the “Work” Workspace?",
            body: "Its tabs will share sign-ins with your other Workspaces. Every tab in it reloads, and sign-ins and site data kept only here are deleted.",
            primary: "Stop isolating", destructive: true))
    }

    func testAMoveAcrossJarsCountsItsTabs() {
        XCTAssertEqual(ConfirmText.moveAcrossJars(name: "Work", tabs: 1), ConfirmText(
            title: "Move this tab to “Work”?",
            body: "It reloads in “Work”, which has separate sign-ins. You may need to sign in again.",
            primary: "Move"))
        XCTAssertEqual(ConfirmText.moveAcrossJars(name: "Work", tabs: 3), ConfirmText(
            title: "Move 3 tabs to “Work”?",
            body: "They reload in “Work”, which has separate sign-ins. You may need to sign in again.",
            primary: "Move tabs"))
    }
}
