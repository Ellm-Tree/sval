// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

@testable import Sval
import XCTest

/// What the app says when another device runs a newer Sval, as the
/// desktop's `newerSchemaDetail` says it.
final class NewerVersionTests: XCTestCase {
    private func problem(_ path: String, own: Bool = false, device: String) -> SyncReport.Problem {
        SyncReport.Problem(path: path, own: own, device: device)
    }

    private func report(errors: [SyncReport.Problem] = [], newer: [SyncReport.Problem] = [],
                        unreadable: [String] = []) -> SyncReport {
        SyncReport(merged: 0, errors: errors, schemaTooNew: newer, ownWatermark: 0, refusedWrite: false,
                   unreadable: unreadable)
    }

    private let unnamed = "Another device is running a newer version of Sval, so this iPhone can't sync with the newer version. Update Sval on this iPhone."

    func testNoDeviceHasNoMessage() {
        XCTAssertNil(NewerVersion.detail(devices: [], names: ["aa": "Studio Mac"], model: "iPhone"))
        XCTAssertNil(NewerVersion.toast(devices: [], names: ["aa": "Studio Mac"]))
    }

    func testOneNamedDevice() {
        XCTAssertEqual(
            NewerVersion.detail(devices: ["aa"], names: ["aa": "Studio Mac"], model: "iPhone"),
            "Studio Mac is running a newer version of Sval, so this iPhone can't sync with Studio Mac. Update Sval on this iPhone.")
        XCTAssertEqual(NewerVersion.toast(devices: ["aa"], names: ["aa": "Studio Mac"]),
                       "Update Sval to keep syncing with Studio Mac.")
    }

    func testAnIPadSaysIPad() {
        XCTAssertEqual(
            NewerVersion.detail(devices: ["aa"], names: ["aa": "Desk PC"], model: "iPad"),
            "Desk PC is running a newer version of Sval, so this iPad can't sync with Desk PC. Update Sval on this iPad.")
    }

    func testSeveralNamedDevices() {
        let names = ["aa": "Studio Mac", "bb": "Desk PC", "cc": "Laptop"]
        XCTAssertEqual(
            NewerVersion.detail(devices: ["aa", "bb"], names: names, model: "iPhone"),
            "Studio Mac and Desk PC are running a newer version of Sval, so this iPhone can't sync with the newer version. Update Sval on this iPhone.")
        XCTAssertEqual(NewerVersion.toast(devices: ["aa", "bb"], names: names),
                       "Update Sval to keep syncing with Studio Mac and Desk PC.")
        XCTAssertEqual(
            NewerVersion.detail(devices: ["aa", "bb", "cc"], names: names, model: "iPhone"),
            "Studio Mac, Desk PC, and Laptop are running a newer version of Sval, so this iPhone can't sync with the newer version. Update Sval on this iPhone.")
    }

    func testADeviceWithNoNameYet() {
        for (devices, names) in [(["aa"], [:]), (["aa"], ["aa": "  "]), (["aa", "bb"], ["aa": "Studio Mac"])] as [([String], [String: String])] {
            XCTAssertEqual(NewerVersion.detail(devices: devices, names: names, model: "iPhone"), unnamed)
            XCTAssertEqual(NewerVersion.toast(devices: devices, names: names),
                           "Update Sval to keep syncing with your other devices.")
        }
    }

    func testASetOfDevicesIsAnnouncedOnce() {
        let names = ["aa": "Studio Mac", "bb": "Desk PC"]
        let first = NewerVersion.announcement(devices: ["aa"], names: names, announced: [])
        XCTAssertEqual(first.toast, "Update Sval to keep syncing with Studio Mac.")
        XCTAssertEqual(first.announced, ["aa"])
        // The edit cleared the toast and the next pass names the same device.
        let again = NewerVersion.announcement(devices: ["aa"], names: names, announced: first.announced)
        XCTAssertNil(again.toast)
        XCTAssertEqual(again.announced, ["aa"])
        // The order the report names them in does not make a new set.
        let both = NewerVersion.announcement(devices: ["aa", "bb"], names: names, announced: first.announced)
        XCTAssertEqual(both.toast, "Update Sval to keep syncing with Studio Mac and Desk PC.")
        XCTAssertNil(NewerVersion.announcement(devices: ["bb", "aa"], names: names, announced: both.announced).toast)
    }

    func testAnnouncementStartsOverAfterTheDevicesUpdate() {
        let names = ["aa": "Studio Mac"]
        let cleared = NewerVersion.announcement(devices: [], names: names, announced: ["aa"])
        XCTAssertNil(cleared.toast)
        XCTAssertEqual(cleared.announced, [])
        XCTAssertNotNil(NewerVersion.announcement(devices: ["aa"], names: names, announced: cleared.announced).toast)
    }

    func testADeviceIsNamedOnceForAllItsFiles() {
        let newer = [
            problem("sval/workspaces/aa.sval", device: "aa"),
            problem("sval/settings/aa.sval", device: "aa"),
            problem("sval/workspaces/bb.sval", device: "bb"),
        ]
        XCTAssertEqual(NewerVersion.devices(in: report(newer: newer)), ["aa", "bb"])
    }

    func testOwnFileFromANewerBuildIsNotAnotherDevice() {
        let newer = [problem("sval/workspaces/me.sval", own: true, device: "me")]
        XCTAssertEqual(NewerVersion.devices(in: report(newer: newer)), [])
    }

    func testNewerFilesAreNotCountedAsUnreadable() {
        let newer = [problem("sval/workspaces/aa.sval", device: "aa")]
        let broken = [problem("sval/workspaces/bb.sval", device: "bb")]
        XCTAssertEqual(report(newer: newer).problems, [])
        XCTAssertEqual(report(errors: broken, newer: newer, unreadable: ["sval/history/cc.sval"]).problems,
                       ["sval/workspaces/bb.sval", "sval/history/cc.sval"])
    }
}
