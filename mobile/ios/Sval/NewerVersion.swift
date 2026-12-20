// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// What the app says when other devices write files of a newer Sval than
/// this one reads (spec §5.5), as the desktop's `newerSchemaDetail` says it.
enum NewerVersion {
    /// The other devices whose files this pass could not read because a
    /// newer Sval wrote them, as hex ids in the order the report first names
    /// them, each once: every document of a device has a file, so a device
    /// is named by several. This device's own file is left out, which keeps
    /// today's handling.
    static func devices(in report: SyncReport) -> [String] {
        var seen: Set<String> = []
        return report.schemaTooNew.filter { !$0.own }.map(\.device).filter { seen.insert($0).inserted }
    }

    /// The sentence Settings shows for `devices`, or nil when there are
    /// none. `names` holds the name each device published, by hex id
    /// (`sval.device.name.<id>`), and `model` is `UIDevice.current.model`.
    /// The desktop's `newerSchemaDetail` says the same.
    static func detail(devices: [String], names: [String: String], model: String) -> String? {
        guard !devices.isEmpty else { return nil }
        let mine = "this \(model)"
        let named = Self.named(devices, names)
        if named.count == 1, !named[0].isEmpty {
            return "\(named[0]) is running a newer version of Sval, so \(mine) can't sync with \(named[0]). Update Sval on \(mine)."
        }
        let many = named.count > 1 && named.allSatisfy { !$0.isEmpty }
        let who = many ? list(named) : "Another device"
        return "\(who) \(many ? "are" : "is") running a newer version of Sval, so \(mine) can't sync with the newer version. Update Sval on \(mine)."
    }

    /// The toast's short form of `detail`, which fits the toast's two lines
    /// and its few seconds: what to do, and for whom.
    static func toast(devices: [String], names: [String: String]) -> String? {
        guard !devices.isEmpty else { return nil }
        let named = Self.named(devices, names)
        let who = named.allSatisfy { !$0.isEmpty } ? list(named) : "your other devices"
        return "Update Sval to keep syncing with \(who)."
    }

    /// The toast to show for `devices` and the devices now announced. A set
    /// of devices is announced once: an edit clears the toast's text and
    /// the next pass reports the same devices, which must not show it
    /// again. Settings shows the sentence for as long as it applies.
    static func announcement(devices: [String], names: [String: String], announced: Set<String>)
        -> (toast: String?, announced: Set<String>) {
        let now = Set(devices)
        guard now != announced else { return (nil, announced) }
        return (toast(devices: devices, names: names), now)
    }

    private static func named(_ devices: [String], _ names: [String: String]) -> [String] {
        devices.map { names[$0]?.trimmingCharacters(in: .whitespaces) ?? "" }
    }

    /// "A", "A and B", "A, B, and C", as the desktop's `Intl.ListFormat`
    /// for en-US reads them.
    private static func list(_ names: [String]) -> String {
        names.formatted(.list(type: .and).locale(Locale(identifier: "en_US")))
    }
}
