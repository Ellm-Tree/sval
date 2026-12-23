// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Network
import UIKit

/// Direct sync (direct sync spec): while the app is open, changes to the
/// Workspaces go straight to the user's computers on the same network.
extension AppModel {
    /// Whether this device syncs directly. This device's own, never synced,
    /// and off until the user turns it on.
    static let directKey = "directSync"

    /// Starts or stops direct sync, as the setting, the folder and the other
    /// devices ask, and passes on where the computers say they are. It runs
    /// after every refresh, so it does nothing when nothing changed.
    func updateDirect() {
        guard UserDefaults.standard.bool(forKey: Self.directKey), stage == .ready, source != nil,
              UIApplication.shared.applicationState != .background,
              let syncer, hasOtherDevice(than: syncer.deviceHex)
        else { return stopDirect() }
        if let direct, direct.syncer !== syncer { stopDirect() }
        if direct == nil {
            guard let key = secrets.syncKey() else { return }
            let run = DirectRun(
                syncer: syncer, key: key, options: edges.direct,
                arrived: { [weak self] in await self?.takeArrivals() },
                connected: { [weak self] in await self?.setConnected($0, over: syncer) },
                placed: { [weak self] in await self?.takePlaces($0) },
                held: { [weak self] in await self?.ownPlaces() ?? [] })
            direct = (run, syncer)
        }
        direct?.run.setSaved(savedPlaces(except: syncer.deviceHex))
    }

    func stopDirect() {
        guard let direct else { return }
        self.direct = nil
        direct.run.stop()
        if !connectedDevices.isEmpty { connectedDevices = [] }
    }

    /// Takes in what connections brought, with a pass over this device's own
    /// copy, and shows it.
    func takeArrivals() async {
        guard let syncer else { return }
        do {
            try await syncer.passArrivals()
            Diagnostics.log("direct: took in changes")
        } catch {
            Diagnostics.log("direct: the changes that arrived were not saved: \(Diagnostics.name(error))")
            return
        }
        await showPass()
        await keepOwnWorkspace()
    }

    /// A run that has stopped says so late, when another may have begun.
    private func setConnected(_ devices: Set<String>, over syncer: Syncer) {
        guard direct?.syncer === syncer, connectedDevices != devices else { return }
        connectedDevices = devices
    }

    /// The names of the devices connected directly now.
    var connectedNames: [String] {
        connectedDevices.compactMap { settings["sval.device.name.\($0)"] as? String }.sorted()
    }

    private func hasOtherDevice(than own: String) -> Bool {
        let name = "sval.device.name."
        return settings.contains { $0.key.hasPrefix(name) && $0.key != name + own && $0.value is String }
    }

    private func savedPlaces(except own: String) -> [String: [NWEndpoint]] {
        let prefix = "sval.device.direct."
        return settings.reduce(into: [:]) { saved, setting in
            guard setting.key.hasPrefix(prefix), setting.key != prefix + own else { return }
            let places = DirectAddress.places(setting.value, loopback: edges.direct.loopback)
            if !places.isEmpty { saved[String(setting.key.dropFirst(prefix.count))] = places }
        }
    }
}
