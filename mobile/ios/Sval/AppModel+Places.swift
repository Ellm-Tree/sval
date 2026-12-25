// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// Where each tab was last read, here or on another device, and when the
/// user last came to or used each tab here (direct sync spec §6.2). In memory
/// alone, since a place holds the page's address and text.
final class HeldPlaces {
    /// How many tabs places are held for.
    static let most = 50
    /// How many tabs this device's own last use is remembered for.
    static let mostUsed = 500

    struct Held {
        var place: DirectPlace
        /// When it was read here or taken in, less its age.
        var at: ContinuousClock.Instant
    }

    private(set) var held: [String: Held] = [:]
    private var order: [String] = []
    private var used: [String: ContinuousClock.Instant] = [:]
    private var usedOrder: [String] = []
    /// The tab in front, once the user has used it.
    private var inUse: String?

    func keep(_ place: DirectPlace, at: ContinuousClock.Instant) {
        held[place.tab] = Held(place: place, at: at)
        order.removeAll { $0 == place.tab }
        order.append(place.tab)
        while order.count > Self.most { held[order.removeFirst()] = nil }
    }

    func take(_ tab: String) -> Held? {
        order.removeAll { $0 == tab }
        return held.removeValue(forKey: tab)
    }

    /// The user scrolled, tapped or typed in `tab`, or opened a page in it.
    func use(_ tab: String, at: ContinuousClock.Instant) {
        come(to: tab, at: at)
        inUse = tab
    }

    /// Whether the user has used `tab` since coming to it.
    func isUsed(_ tab: String) -> Bool { inUse == tab }

    /// The user came to `tab`, which counts as its last use.
    func come(to tab: String, at: ContinuousClock.Instant) {
        inUse = nil
        used[tab] = at
        usedOrder.removeAll { $0 == tab }
        usedOrder.append(tab)
        while usedOrder.count > Self.mostUsed { used[usedOrder.removeFirst()] = nil }
    }

    func lastUse(_ tab: String) -> ContinuousClock.Instant? { used[tab] }

    func clear() {
        held = [:]
        order = []
    }
}

/// Picking up where the user was reading (direct sync spec §6): where a tab
/// is read here goes to the user's computers, and a tab the user comes to
/// scrolls to where a computer read it since, once.
extension AppModel {
    /// Whether this device sends and takes places while it syncs directly.
    /// This device's own, never synced, and on until the user turns it off.
    static let placesKey = "directPlaces"

    var placesOn: Bool {
        UserDefaults.standard.object(forKey: Self.placesKey) as? Bool ?? true
    }

    /// The switch moved: with it off, the places held go.
    func placesSwitched() {
        if !placesOn { places.clear() }
    }

    /// Sends where tab `tab` is read here: only once the user has used it
    /// since coming to it, as a page Sval moved, or left where it was, says
    /// nothing new. Never for a private tab, a tab that is no tab of the
    /// tree, or one in an agent's Workspace.
    func sendPlace(tab: String, url: URL, _ reading: MarkupScript.Place) {
        guard placesOn, let direct, places.isUsed(tab), ["https", "http"].contains(url.scheme), !isPrivate(tab),
              row(tab)?.kind == .tab, workspace(of: tab).flatMap(row)?.agent == nil
        else { return }
        let quote = reading.quote.map {
            DirectPlace.Quote(exact: $0, prefix: reading.prefix ?? "", suffix: reading.suffix ?? "")
        }
        let place = DirectPlace(tab: tab, url: url.absoluteString, at: reading.at, quote: quote,
                                device: direct.syncer.deviceHex)
        places.keep(place, at: .now)
        direct.run.send([place])
    }

    /// Takes where the computers read tabs, each newer than the place held
    /// for its tab.
    func takePlaces(_ incoming: [DirectPlace]) {
        guard placesOn, let own = direct?.syncer.deviceHex else { return }
        var taken = 0
        for place in incoming where place.device != own && !place.device.isEmpty {
            let at = ContinuousClock.now - .milliseconds(place.age)
            if let had = places.held[place.tab], had.at >= at { continue }
            places.keep(place, at: at)
            taken += 1
        }
        Diagnostics.log("direct: took in \(taken) of \(incoming.count) places")
    }

    /// This device's own places, with their ages, for a computer that has
    /// just connected.
    func ownPlaces() -> [DirectPlace] {
        guard placesOn, let own = direct?.syncer.deviceHex else { return [] }
        let now = ContinuousClock.now
        return places.held.values.filter { $0.place.device == own }.map {
            var place = $0.place
            place.age = UInt64(max(0, (now - $0.at) / .milliseconds(1)))
            return place
        }
    }

    /// The place to take tab `id` to as the user comes to it: one another
    /// device read since the user last used the tab here. It is used up.
    func placeComing(to id: String) -> DirectPlace? {
        let last = places.lastUse(id)
        places.come(to: id, at: .now)
        guard placesOn, let own = direct?.syncer.deviceHex else { return nil }
        guard let had = places.held[id], had.place.device != own else {
            Diagnostics.log("places: none from a computer for tab \(Browser.tag(id)), of \(places.held.count) held")
            return nil
        }
        guard last.map({ had.at > $0 }) ?? true else {
            Diagnostics.log("places: tab \(Browser.tag(id)) was used here since a computer read it")
            return nil
        }
        _ = places.take(id)
        return had.place
    }

    /// The name of the device with hex id `device`, as it set it.
    func deviceName(_ device: String) -> String? {
        settings["sval.device.name.\(device)"] as? String
    }
}
