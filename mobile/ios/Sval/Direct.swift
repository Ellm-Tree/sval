// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Network

/// What one step of a direct connection came to.
struct DirectStep: Sendable {
    let id: UUID
    /// The bytes to send.
    var output = Data()
    /// Whether changes wait for the Workspaces' next pass.
    var changed = false
    /// Where tabs are read on the other devices, as the other end sent.
    var places: [DirectPlace] = []
    /// The other device's id in hex, once it has proved that it holds the
    /// sync key.
    var other: String?
    /// Why the connection is over, when it is.
    var closed: String?
}

/// Where a tab is read on one of the user's devices (direct sync spec §6.1),
/// as the engine's `place` takes it. It holds the page's address and text,
/// so it is kept in memory alone and never logged.
struct DirectPlace: Codable, Sendable, Equatable {
    struct Quote: Codable, Sendable, Equatable {
        var exact: String
        var prefix = ""
        var suffix = ""
    }

    var tab: String
    var url: String
    /// The share of the page above the screen, from 0 to 1.
    var at: Double
    var quote: Quote?
    /// The device it was read on, in hex.
    var device: String
    /// Milliseconds since it was read or taken in.
    var age: UInt64 = 0

    /// Its page's address, without the fragment that names a place on it.
    var page: String { Self.page(url) }

    static func page(_ url: String) -> String {
        url.split(separator: "#", maxSplits: 1).first.map(String.init) ?? url
    }
}

/// Where direct sync may connect (direct sync spec §3.2 and §3.3).
enum DirectAddress {
    /// The most of one computer's addresses that are tried.
    static let most = 8

    /// A found computer's addresses once a sighting has named `heard`.
    /// Anyone on the network can copy an announcement and name other
    /// addresses under it, so none is dropped for a later sighting's sake.
    /// One joins in place of the oldest that failed to reach the computer, so
    /// a copy can never push out an address that works, and one that has
    /// stopped working makes room.
    /// One that has ever proved itself is never pushed out.
    static func join<Place: Hashable>(_ had: [Place], _ heard: [Place], failed: Set<Place>,
                                      proved: Set<Place>) -> [Place] {
        var places = had
        for place in heard where !places.contains(place) {
            if places.count >= most {
                guard let stale = places.firstIndex(where: { failed.contains($0) && !proved.contains($0) })
                else { continue }
                places.remove(at: stale)
            }
            places.append(place)
        }
        return places
    }

    /// Whether another device may be at `host`: at a private address, or a
    /// link-local one. A name never is, so nothing is looked up.
    static func allows(_ host: NWEndpoint.Host, loopback: Bool = false) -> Bool {
        switch host {
        case .ipv4(let address):
            if address.isLoopback { return loopback }
            let bytes = [UInt8](address.rawValue)
            return switch (bytes[0], bytes[1]) {
            case (10, _), (172, 16...31), (192, 168), (100, 64...127), (169, 254): true
            default: false
            }
        case .ipv6(let address):
            if address.isIPv4Mapped, let inside = address.asIPv4 { return allows(.ipv4(inside), loopback: loopback) }
            if address.isLoopback { return loopback }
            let bytes = [UInt8](address.rawValue)
            return bytes[0] & 0xfe == 0xfc || address.isLinkLocal
        default:
            return false
        }
    }

    /// The address `text` spells, and nil for a host's name.
    static func host(_ text: String) -> NWEndpoint.Host? {
        if let address = IPv4Address(text) { return .ipv4(address) }
        if let address = IPv6Address(text) { return .ipv6(address) }
        return nil
    }

    /// Where a computer says it can be reached, from the setting it wrote.
    static func places(_ setting: Any?, loopback: Bool = false) -> [NWEndpoint] {
        guard let setting = setting as? [String: Any],
              let number = setting["port"] as? Int, let port = UInt16(exactly: number), port > 0,
              let addresses = setting["addresses"] as? [Any]
        else { return [] }
        return addresses.lazy.compactMap { $0 as? String }.compactMap(host)
            .filter { allows($0, loopback: loopback) }
            .prefix(most)
            .map { .hostPort(host: $0, port: NWEndpoint.Port(rawValue: port)!) }
    }
}

/// Direct sync from this device to the user's computers (direct sync spec),
/// over one syncer and under one sync key, from its start to `stop`. A phone
/// only connects and never listens, since iOS suspends it in the background.
///
/// Everything that happens goes through one stream and is taken in order:
/// each step's bytes are sealed under a counter, so they are sent in the
/// order the engine made them.
final class DirectRun: Sendable {
    struct Options: Sendable {
        /// Whether a computer may be at this device's own address, for a test.
        var loopback = false
        /// Whether computers are looked for on the local network.
        var browses = true
    }

    private enum Event: Sendable {
        case saved([String: [NWEndpoint]])
        case sighted(DirectFinder.Sighting)
        case look
        case due(Target.Key)
        case gone(String)
        case opened(UUID)
        case heard(UUID, Data)
        case closed(UUID)
        case advance
        case arrivals
        case place([DirectPlace])
    }

    private let events: AsyncStream<Event>.Continuation
    private let work: Task<Void, Never>
    private let finder: DirectFinder?

    /// `arrived` takes in and shows what connections brought, `connected` is
    /// told the devices connected after each change of them, `placed` takes
    /// where the other devices read tabs, and `held` gives this device's own
    /// places for a computer that has just connected.
    init(syncer: Syncer, key: Data, options: Options = Options(),
         arrived: @escaping @Sendable () async -> Void,
         connected: @escaping @Sendable (Set<String>) async -> Void,
         placed: @escaping @Sendable ([DirectPlace]) async -> Void = { _ in },
         held: @escaping @Sendable () async -> [DirectPlace] = { [] }) {
        let (stream, events) = AsyncStream.makeStream(of: Event.self)
        self.events = events
        finder = options.browses ? DirectFinder(key: key) { events.yield(.sighted($0)) } : nil
        work = Task.detached { [finder] in
            await syncer.whenSaved { events.yield(.advance) }
            finder?.start()
            let loop = Loop(syncer: syncer, key: key, loopback: options.loopback, events: events,
                            arrived: arrived, connected: connected, placed: placed, held: held)
            for await event in stream {
                if Task.isCancelled { break }
                await loop.take(event)
            }
            await loop.end()
        }
    }

    /// The addresses each computer saved, by its id in hex.
    func setSaved(_ places: [String: [NWEndpoint]]) {
        events.yield(.saved(places))
    }

    /// Tries every computer now: the network may have changed, or the user
    /// come back to the app.
    func look() {
        events.yield(.look)
    }

    /// Sends where a tab is read here to every computer connected.
    func send(_ places: [DirectPlace]) {
        events.yield(.place(places))
    }

    /// Closes every connection.
    func stop() {
        finder?.stop()
        work.cancel()
        events.finish()
    }

    /// One computer to connect to.
    private struct Target {
        enum Key: Hashable, Sendable {
            /// A computer that saved its addresses, by its id.
            case saved(String)
            /// One found on the local network, by the name it announced. A
            /// stranger picks a name, so it is kept apart from the ids.
            case found(String)
        }

        var places: [NWEndpoint]
        /// Nil for a found one until it has joined.
        var device: String?
        var wait = DirectRun.firstRetry
        var retry: Task<Void, Never>?
        /// Runs once word that a found one has gone is old.
        var gone: Task<Void, Never>?
        /// The places whose last try ended before the other end proved
        /// itself, and those where it ever has.
        var failed: Set<NWEndpoint> = []
        var proved: Set<NWEndpoint> = []
    }

    private struct Link {
        let connection: NWConnection
        let target: Target.Key
        let place: NWEndpoint
        var device: String?
        /// Whether its other end proved itself, though it was closed as a
        /// second connection to one device.
        var proved = false
    }

    /// The first wait before a computer is tried again, which doubles to the
    /// last.
    private static let firstRetry: Duration = .seconds(5)
    private static let lastRetry: Duration = .seconds(5 * 60)
    /// How long a computer found on the network is kept after word that it
    /// has gone. Anyone on the network can send that word, so a computer that
    /// announces itself again within it is never dropped.
    private static let goneWait: Duration = .seconds(60)
    /// How often a connection is checked.
    private static let tick: Duration = .seconds(5)
    /// How long arriving changes wait for more, so many take one pass.
    private static let joining: Duration = .milliseconds(750)
    /// How long after a place waits the connections are advanced, since
    /// each sends places at most once a second (spec §6.1).
    private static let placeWait: Duration = .seconds(1)

    /// The stream's one consumer, which holds everything the run knows.
    private actor Loop {
        private let syncer: Syncer
        private let key: Data
        private let loopback: Bool
        private let events: AsyncStream<Event>.Continuation
        private let arrived: @Sendable () async -> Void
        private let connected: @Sendable (Set<String>) async -> Void
        private let placed: @Sendable ([DirectPlace]) async -> Void
        private let held: @Sendable () async -> [DirectPlace]
        private let queue = DispatchQueue(label: "app.sval.direct")
        private let began = ContinuousClock.now

        private var targets: [Target.Key: Target] = [:]
        /// By an id no other run's connection has, since a run that is
        /// ending shares its syncer with the next.
        private var links: [UUID: Link] = [:]
        private var ticking: Task<Void, Never>?
        private var arriving: Task<Void, Never>?
        private var placing: Task<Void, Never>?

        init(syncer: Syncer, key: Data, loopback: Bool, events: AsyncStream<Event>.Continuation,
             arrived: @escaping @Sendable () async -> Void,
             connected: @escaping @Sendable (Set<String>) async -> Void,
             placed: @escaping @Sendable ([DirectPlace]) async -> Void,
             held: @escaping @Sendable () async -> [DirectPlace]) {
            self.syncer = syncer
            self.key = key
            self.loopback = loopback
            self.events = events
            self.arrived = arrived
            self.connected = connected
            self.placed = placed
            self.held = held
        }

        /// Milliseconds that only go forward.
        private var now: UInt64 {
            UInt64((ContinuousClock.now - began) / .milliseconds(1))
        }

        private var devices: Set<String> { Set(links.values.compactMap(\.device)) }

        func take(_ event: Event) async {
            switch event {
            case .saved(let places): setSaved(places)
            case .sighted(.found(let name, let places)):
                targets[.found(name)]?.gone?.cancel()
                targets[.found(name)]?.gone = nil
                let had = targets[.found(name)]
                let joined = had.map {
                    DirectAddress.join($0.places, places, failed: $0.failed, proved: $0.proved)
                } ?? places
                // One pushed out has no try left to remember.
                targets[.found(name)]?.failed.formIntersection(joined)
                aim(.found(name), at: joined, device: nil)
            case .sighted(.lost(let name)):
                guard targets[.found(name)] != nil, targets[.found(name)]?.gone == nil else { return }
                targets[.found(name)]?.gone = Task { [events] in
                    try? await Task.sleep(for: goneWait)
                    if !Task.isCancelled { events.yield(.gone(name)) }
                }
            case .gone(let name):
                if targets[.found(name)]?.gone != nil { forget(.found(name)) }
            case .look:
                for key in targets.keys {
                    targets[key]?.wait = firstRetry
                    dial(key)
                }
            case .due(let key):
                targets[key]?.retry = nil
                dial(key)
            case .opened(let id):
                guard let link = links[id] else { return }
                await take(await syncer.openDirect(id, key: key, now: now))
                receive(from: link.connection, id)
            case .heard(let id, let bytes):
                guard let link = links[id] else { return }
                await take(await syncer.receiveDirect(id, bytes, now: now))
                // Asked for only once this was taken in, so a computer that
                // sends faster than that is held up at its own socket.
                if links[id] != nil { receive(from: link.connection, id) }
            case .closed(let id):
                await close(id)
            case .advance:
                placing = nil
                guard !links.isEmpty else { return }
                for step in await syncer.advanceDirect(Array(links.keys), now: now) { await take(step) }
            case .arrivals:
                arriving = nil
                await arrived()
            case .place(let places):
                let ids = links.filter { $0.value.device != nil }.map(\.key)
                await place(places, on: ids)
            }
        }

        private func place(_ places: [DirectPlace], on ids: [UUID]) async {
            guard !ids.isEmpty, !places.isEmpty else { return }
            let (steps, waits) = await syncer.placeDirect(ids, places, now: now)
            for step in steps { await take(step) }
            if waits, placing == nil {
                placing = Task { [events] in
                    try? await Task.sleep(for: placeWait)
                    if !Task.isCancelled { events.yield(.advance) }
                }
            }
        }

        func end() async {
            ticking?.cancel()
            arriving?.cancel()
            placing?.cancel()
            targets.values.forEach {
                $0.retry?.cancel()
                $0.gone?.cancel()
            }
            links.values.forEach { $0.connection.cancel() }
            await syncer.closeDirect(Array(links.keys))
            let had = !devices.isEmpty
            links = [:]
            if had { await connected([]) }
        }

        // MARK: The computers

        private func setSaved(_ places: [String: [NWEndpoint]]) {
            for case .saved(let device) in targets.keys where places[device] == nil { forget(.saved(device)) }
            for (device, places) in places { aim(.saved(device), at: places, device: device) }
        }

        private func aim(_ key: Target.Key, at places: [NWEndpoint], device: String?) {
            guard targets[key]?.places != places else { return }
            targets[key]?.retry?.cancel()
            targets[key] = Target(places: places, device: device ?? targets[key]?.device,
                                  failed: targets[key]?.failed ?? [], proved: targets[key]?.proved ?? [])
            dial(key)
        }

        private func forget(_ key: Target.Key) {
            let target = targets.removeValue(forKey: key)
            target?.retry?.cancel()
            target?.gone?.cancel()
        }

        /// Connects to a computer at every address at once, unless it is
        /// connected or being tried.
        private func dial(_ key: Target.Key) {
            guard let target = targets[key] else { return }
            target.retry?.cancel()
            targets[key]?.retry = nil
            guard !links.values.contains(where: { $0.target == key }),
                  target.device.map(devices.contains) != true else { return }
            for place in target.places {
                let id = UUID()
                let connection = NWConnection(to: place, using: Self.parameters)
                links[id] = Link(connection: connection, target: key, place: place)
                connection.stateUpdateHandler = { [events] state in
                    switch state {
                    case .ready: events.yield(.opened(id))
                    // `waiting` is a refused connection, no route, and the
                    // local network denied. The computer is tried again later.
                    case .waiting, .failed: events.yield(.closed(id))
                    default: break
                    }
                }
                connection.start(queue: queue)
            }
        }

        private static var parameters: NWParameters {
            let tcp = NWProtocolTCP.Options()
            tcp.connectionTimeout = 5
            tcp.noDelay = true
            let parameters = NWParameters(tls: nil, tcp: tcp)
            // A proxy would be handed the computer's address.
            parameters.preferNoProxies = true
            return parameters
        }

        private func retry(_ key: Target.Key) {
            guard let target = targets[key], target.retry == nil,
                  !links.values.contains(where: { $0.target == key }) else { return }
            targets[key]?.retry = Task { [events] in
                try? await Task.sleep(for: target.wait)
                if !Task.isCancelled { events.yield(.due(key)) }
            }
            targets[key]?.wait = min(target.wait * 2, lastRetry)
        }

        // MARK: The connections

        private func receive(from connection: NWConnection, _ id: UUID) {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 64 * 1024) { [events] bytes, _, ended, error in
                if let bytes, !bytes.isEmpty { events.yield(.heard(id, bytes)) }
                if ended || error != nil { events.yield(.closed(id)) }
            }
        }

        private func take(_ step: DirectStep) async {
            guard let link = links[step.id] else { return }
            if let closed = step.closed {
                Diagnostics.log("direct: a connection ended: \(closed)")
                await close(step.id)
                return
            }
            if ticking == nil {
                ticking = Task { [events] in
                    while (try? await Task.sleep(for: tick)) != nil { events.yield(.advance) }
                }
            }
            if !step.output.isEmpty {
                let id = step.id
                link.connection.send(content: step.output, completion: .contentProcessed { [events] error in
                    if error != nil { events.yield(.closed(id)) }
                })
            }
            if step.changed, arriving == nil {
                arriving = Task { [events] in
                    try? await Task.sleep(for: joining)
                    if !Task.isCancelled { events.yield(.arrivals) }
                }
            }
            if let other = step.other, link.device == nil { await join(step.id, other) }
            if !step.places.isEmpty { await placed(step.places) }
        }

        /// Connection `id`'s other end has proved itself as `device`. Of
        /// several to one computer, the first to do so is kept: the computer
        /// leaves the choice to the device that opened them.
        private func join(_ id: UUID, _ device: String) async {
            guard let target = links[id]?.target else { return }
            targets[target]?.device = device
            targets[target]?.wait = firstRetry
            links[id]?.proved = true
            if let place = links[id]?.place {
                targets[target]?.failed.remove(place)
                targets[target]?.proved.insert(place)
            }
            guard !devices.contains(device) else {
                await close(id)
                return
            }
            links[id]?.device = device
            Diagnostics.log("direct: \(devices.count) devices connected")
            await connected(devices)
            await place(await held(), on: [id])
        }

        private func close(_ id: UUID) async {
            guard let link = links.removeValue(forKey: id) else { return }
            link.connection.stateUpdateHandler = nil
            link.connection.cancel()
            await syncer.closeDirect([id])
            if links.isEmpty {
                ticking?.cancel()
                ticking = nil
            }
            if !link.proved { targets[link.target]?.failed.insert(link.place) }
            for (key, target) in targets
            where key == link.target || (link.device != nil && target.device == link.device) {
                // A computer still connected another way is dialed again once
                // that one closes.
                if target.device.map(devices.contains) != true { retry(key) }
            }
            if link.device != nil { await connected(devices) }
        }
    }
}
