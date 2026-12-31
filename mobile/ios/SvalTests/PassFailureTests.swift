// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import XCTest
@testable import Sval

/// How the app words an error (`Error.userMessage`).
@MainActor
final class UserMessageTests: XCTestCase {
    private let socket = "Connection reset by peer (os error 54)"

    func testAConnectorErrorIsWordedWithoutItsPayload() {
        let errors: [ConnectorError] = [
            .NotFound, .SignIn, .AccessDenied, .Unreachable(message: socket), .DropboxSignIn,
            .DropboxUnreachable(message: socket), .CloudSignIn(service: .oneDrive),
            .CloudUnreachable(service: .oneDrive), .CloudSignIn(service: .nextcloud), .Other(message: socket),
        ]
        for error in errors {
            let text = error.userMessage(or: "Try again.")
            XCTAssertFalse(text.contains("os error"), text)
            XCTAssertFalse(text.contains("ConnectorError"), text)
        }
        XCTAssertEqual(ConnectorError.DropboxUnreachable(message: socket).userMessage(or: ""),
                       "Can't reach Dropbox. Check that this device is online.")
    }

    func testANextcloudFolderIsNamedWithoutWhereTheServerKeepsIt() {
        var at = WebDavLocation(
            service: .nextcloud, host: "cloud.example", path: "nc/remote.php/dav/files/me/Sync/Sval", username: "me", password: "")
        XCTAssertEqual(at.topNames + at.folders, ["Nextcloud", "Sync", "Sval"])
        at.path = "remote.php/dav/files/me"
        XCTAssertEqual(at.folders, [])
        at.service = .webDav
        at.path = "dav/Sval"
        XCTAssertEqual(at.topNames + at.folders, ["cloud.example", "dav", "Sval"])
    }

    func testARenewedSignInIsKeptOnceAWeek() {
        let now = Date.now
        XCTAssertTrue(CloudSettings.isDue(saved: nil, now: now))
        XCTAssertFalse(CloudSettings.isDue(saved: now.addingTimeInterval(-6 * 86400), now: now))
        XCTAssertTrue(CloudSettings.isDue(saved: now.addingTimeInterval(-8 * 86400), now: now))
        XCTAssertTrue(CloudSettings.isDue(saved: now.addingTimeInterval(86400), now: now), "a clock set back")
    }

    func testAnErrorWithNoSentenceGivesTheFallback() {
        XCTAssertEqual(ConnectorError.Other(message: socket).userMessage(or: "Try again."), "Try again.")
        XCTAssertEqual(EngineError.Refused(code: "x", reason: nil, message: socket).userMessage(or: "Try again."),
                       "Try again.")
        XCTAssertEqual(SecretsError.status(-34018).userMessage(or: "Try again."), "Try again.")
    }

    func testAnErrorWithASentenceKeepsIt() {
        XCTAssertEqual(JoinError.backupForAnotherFolder.userMessage(or: ""),
                       "That backup key is for a different folder.")
    }

    /// The generated bindings give an error no text, so code that shows
    /// `localizedDescription` can't print a payload either.
    func testTheBindingsPrintNoPayload() {
        XCTAssertFalse(ConnectorError.DropboxUnreachable(message: socket).localizedDescription.contains("os error"))
        XCTAssertFalse(EngineError.Refused(code: "x", reason: nil, message: socket)
            .localizedDescription.contains("os error"))
    }

    func testTheLogKeepsTheKeychainsStatus() {
        XCTAssertTrue(Diagnostics.name(SecretsError.status(-34018)).hasSuffix(" -34018"))
    }
}

/// What the app says when a pass fails (`AppModel.sync`).
@MainActor
final class PassFailureTests: AppModelTestCase {
    private let longAgo = Date(timeIntervalSinceNow: -20 * 60)

    private func leave() {
        NotificationCenter.default.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
    }

    private func comeBack() {
        NotificationCenter.default.post(name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    private func launched() async throws -> AppModel {
        try await harness.peerEdits([["kind": "addWorkspace", "name": "Desk", "id": AppHarness.id()]])
        let model = try await harness.launch()
        await harness.pass()
        XCTAssertNil(model.message)
        return model
    }

    func testAnOutageIsSaidOnceItHasLasted() async throws {
        let model = try await launched()
        harness.folder.cutOff()
        await harness.pass()
        XCTAssertNotNil(model.unreachableSince)
        XCTAssertNil(model.message, "a blip is not said")
        model.unreachableSince = longAgo
        await harness.pass()
        XCTAssertEqual(model.message, ConnectorError.Unreachable(message: "").userMessage(or: ""))
    }

    /// An outage seen before the app went away says nothing of the time it
    /// was away.
    func testAnOutageStartsAfreshOnComingBack() async throws {
        let model = try await launched()
        harness.folder.cutOff()
        await harness.pass()
        model.unreachableSince = longAgo
        await harness.pass()
        XCTAssertNotNil(model.message)
        leave()
        comeBack()
        XCTAssertNil(model.unreachableSince)
        XCTAssertNil(model.message)
        await harness.pass()
        XCTAssertNil(model.message)
    }

    /// iOS suspends a pass with the app, and its connection is dead when
    /// the app comes back.
    func testAPassTheBackgroundCutShortIsNotCounted() async throws {
        let model = try await launched()
        harness.folder.fail(ConnectorError.DropboxUnreachable(message: "")) { [weak self] in
            DispatchQueue.main.sync {
                MainActor.assumeIsolated {
                    self?.leave()
                    self?.comeBack()
                }
            }
        }
        await harness.pass()
        XCTAssertNil(model.unreachableSince)
        XCTAssertNil(model.message)
    }

    /// The next pass tries the file again, and the user can't mend it.
    func testAnotherDevicesUnreadableFileIsNeverSaid() async throws {
        let model = try await launched()
        harness.folder.failReads(of: harness.peer.deviceHex, CocoaError(.fileReadNoPermission))
        for _ in 0..<3 {
            await harness.pass()
            XCTAssertNil(model.message)
        }
        XCTAssertNil(model.unreachableSince, "the folder is in reach")
    }

    /// Sval sets the file aside and writes it again by itself.
    func testThisDevicesUnreadableFileIsNeverSaid() async throws {
        let model = try await launched()
        let synced = model.lastSynced
        let device = try XCTUnwrap(model.syncer?.deviceHex)
        harness.folder.failReads(of: device, CocoaError(.fileReadNoPermission))
        model.unreachableSince = longAgo
        await harness.pass()
        XCTAssertEqual(model.lastSynced, synced, "the pass stopped at the file")
        XCTAssertNil(model.message)
        XCTAssertNil(model.unreachableSince, "the folder is in reach")
    }

    /// A connection that drops partway through a pass is an outage, and
    /// says nothing of the file being read.
    func testAConnectionLostWhileReadingAnotherDevicesFileIsAnOutage() async throws {
        let model = try await launched()
        harness.folder.failReads(of: harness.peer.deviceHex, ConnectorError.Unreachable(message: ""))
        await harness.pass()
        XCTAssertNotNil(model.unreachableSince)
        XCTAssertNil(model.message, "a blip is not said")
    }

    func testARefusedSignInIsSaidAtOnce() async throws {
        let model = try await launched()
        harness.folder.fail(ConnectorError.DropboxSignIn)
        await harness.pass()
        let text = ConnectorError.DropboxSignIn.userMessage(or: "")
        XCTAssertEqual(model.message, text)
        XCTAssertNil(model.unreachableSince)
        leave()
        comeBack()
        XCTAssertEqual(model.message, text, "coming back mends no sign-in")
    }

    /// Clearing it would have the next pass show it again after every edit.
    func testAnEditKeepsWhatAFailedPassSaid() async throws {
        let model = try await launched()
        harness.folder.fail(ConnectorError.DropboxSignIn)
        await harness.pass()
        let said = try XCTUnwrap(model.message)
        await model.rename(try XCTUnwrap(model.ownWorkspace), to: "Renamed here")
        XCTAssertEqual(model.message, said)
    }
}
