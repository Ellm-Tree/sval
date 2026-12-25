// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Network
import XCTest
@testable import Sval

/// A computer that listens at this device's own address, as `sval-direct`
/// and the desktop's engine do together.
private final class Computer: @unchecked Sendable {
    let syncer: Syncer
    private let key: Data
    private let listener: NWListener
    private let queue = DispatchQueue(label: "test.computer")
    /// Work on the connections, in order.
    private let work: AsyncStream<@Sendable (Computer) async -> Void>.Continuation
    private var task: Task<Void, Never>?
    private var connections: [UUID: NWConnection] = [:]
    private let began = ContinuousClock.now
    /// The places the phone sent, as they came.
    private(set) var heard: [DirectPlace] = []

    var port: UInt16 { listener.port?.rawValue ?? 0 }

    init(key: Data, ownCopy: URL) async throws {
        self.key = key
        syncer = try Syncer.make(ownCopy: ownCopy, secrets: Secrets(store: MemoryKeys()))
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: .any)
        listener = try NWListener(using: parameters)
        let (stream, work) = AsyncStream.makeStream(of: (@Sendable (Computer) async -> Void).self)
        self.work = work
        task = Task { [weak self] in
            for await step in stream { if let self { await step(self) } }
        }
        listener.newConnectionHandler = { connection in
            work.yield { await $0.accept(connection) }
        }
        listener.start(queue: queue)
        await syncer.whenSaved { work.yield { await $0.advance() } }
    }

    func stop() {
        listener.cancel()
        work.yield { $0.closeAll() }
        work.finish()
    }

    /// Closes every connection, and goes on listening.
    func hangUp() {
        work.yield { $0.closeAll() }
    }

    private func closeAll() {
        connections.values.forEach { $0.cancel() }
        connections = [:]
    }

    private var now: UInt64 { UInt64((ContinuousClock.now - began) / .milliseconds(1)) }

    private func accept(_ connection: NWConnection) async {
        let id = UUID()
        connections[id] = connection
        connection.start(queue: queue)
        await take(await syncer.openDirect(id, key: key, starts: false, now: now))
        receive(id)
    }

    private func receive(_ id: UUID) {
        connections[id]?.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [work] bytes, _, ended, error in
            guard let bytes, !ended, error == nil else { return }
            work.yield { computer in
                await computer.take(await computer.syncer.receiveDirect(id, bytes, now: computer.now))
                computer.receive(id)
            }
        }
    }

    private func advance() async {
        for step in await syncer.advanceDirect(Array(connections.keys), now: now) { await take(step) }
    }

    private func take(_ step: DirectStep) async {
        if step.closed != nil {
            connections.removeValue(forKey: step.id)?.cancel()
            return
        }
        if !step.output.isEmpty {
            connections[step.id]?.send(content: step.output, completion: .contentProcessed { _ in })
        }
        if step.changed { try? await syncer.passArrivals() }
        heard += step.places
    }

    /// Sends where a tab is read on this computer.
    func place(_ place: DirectPlace) {
        work.yield { computer in
            let (steps, _) = await computer.syncer.placeDirect(Array(computer.connections.keys), [place], now: computer.now)
            for step in steps { await computer.take(step) }
        }
    }

    func edit(_ ops: [[String: Any]]) async throws {
        let json = try JSONSerialization.data(withJSONObject: ops)
        try await syncer.edit(workspacesDocument, opsJson: String(decoding: json, as: UTF8.self))
    }

    func names() async -> [String] { await syncer.outline().map(\.name) }
}

private func newId() -> String { UUID().uuidString.lowercased() }

/// Direct sync between this device and a computer, over this device's own
/// address, with no folder between them (direct sync spec). The protocol is
/// tested in `engine/`.
final class DirectRunTests: XCTestCase {
    private let key = Data((0..<32).map { _ in UInt8.random(in: 0...255) })

    private func until(_ what: String, _ holds: () async -> Bool) async throws {
        for _ in 0..<400 {
            if await holds() { return }
            try await Task.sleep(for: .milliseconds(25))
        }
        XCTFail("never: \(what)")
        throw CancellationError()
    }

    private func computer(_ key: Data) async throws -> Computer {
        let computer = try await Computer(key: key, ownCopy: try temporaryDirectory(self))
        addTeardownBlock { computer.stop() }
        try await until("it listens") { computer.port > 0 }
        return computer
    }

    private func phone() throws -> Syncer {
        try Syncer.make(ownCopy: try temporaryDirectory(self), secrets: Secrets(store: MemoryKeys()))
    }

    private func run(_ phone: Syncer, _ devices: Devices, held: [DirectPlace] = []) -> DirectRun {
        let run = DirectRun(syncer: phone, key: key, options: .init(loopback: true, browses: false),
                            arrived: { try? await phone.passArrivals() }, connected: { await devices.set($0) },
                            placed: { await devices.placed($0) }, held: { held })
        addTeardownBlock { run.stop() }
        return run
    }

    private actor Devices {
        private(set) var now: Set<String> = []
        private(set) var places: [DirectPlace] = []
        func set(_ devices: Set<String>) { now = devices }
        func placed(_ more: [DirectPlace]) { places += more }
    }

    private func at(_ computer: Computer) -> [NWEndpoint] {
        DirectAddress.places(["port": Int(computer.port), "addresses": ["127.0.0.1"]], loopback: true)
    }

    func testChangesCrossBothWaysWithNoFolder() async throws {
        let computer = try await computer(key), phone = try phone(), devices = Devices()
        let id = newId()
        try await computer.edit([["kind": "addWorkspace", "name": "From before", "id": id]])
        let run = run(phone, devices)
        run.setSaved([computer.syncer.deviceHex: at(computer)])
        try await until("they connect") { await devices.now == [computer.syncer.deviceHex] }
        try await until("what was there crosses") { await phone.outline().contains { $0.name == "From before" } }

        try await phone.edit(workspacesDocument, opsJson: #"[{"kind":"addWorkspace","name":"From the phone","id":"\#(newId())"}]"#)
        try await until("an edit crosses") { await computer.names().contains("From the phone") }
        try await phone.edit(workspacesDocument, opsJson: #"[{"kind":"remove","id":"\#(id)"}]"#)
        try await until("a deletion crosses") { await !computer.names().contains("From before") }

        run.stop()
        try await until("a run that stops lets go of every device") { await devices.now.isEmpty }
    }

    func testPlacesCrossBothWays() async throws {
        let computer = try await computer(key), phone = try phone(), devices = Devices()
        let tab = newId()
        let before = DirectPlace(tab: tab, url: "https://example.com/", at: 0.2, device: phone.deviceHex)
        let run = run(phone, devices, held: [before])
        run.setSaved([computer.syncer.deviceHex: at(computer)])
        try await until("a place read before they connected crosses") { computer.heard.map(\.at) == [0.2] }

        var read = before
        read.at = 0.6
        read.quote = .init(exact: "Paragraph number 7.")
        run.send([read])
        try await until("a place read here crosses") { computer.heard.last?.quote?.exact == "Paragraph number 7." }

        let there = DirectPlace(tab: tab, url: "https://example.com/", at: 0.9, device: computer.syncer.deviceHex)
        computer.place(there)
        try await until("a place read there crosses") { await devices.places.map(\.at) == [0.9] }
    }

    func testAComputerAtTwoPlacesIsJoinedOnce() async throws {
        let computer = try await computer(key), phone = try phone(), devices = Devices()
        let run = run(phone, devices)
        run.setSaved([computer.syncer.deviceHex: at(computer) + at(computer)])
        try await until("they connect") { await devices.now == [computer.syncer.deviceHex] }
        try await phone.edit(workspacesDocument, opsJson: #"[{"kind":"addWorkspace","name":"Once","id":"\#(newId())"}]"#)
        try await until("an edit crosses") { await computer.names().contains("Once") }
    }

    func testAComputerWithAnotherKeyNeverJoins() async throws {
        let stranger = try await computer(Data(repeating: 1, count: 32)), phone = try phone(), devices = Devices()
        try await stranger.edit([["kind": "addWorkspace", "name": "Not yours", "id": newId()]])
        let run = run(phone, devices)
        run.setSaved([stranger.syncer.deviceHex: at(stranger)])
        try await Task.sleep(for: .seconds(2))
        let joined = await devices.now, names = await phone.outline().map(\.name)
        XCTAssertEqual(joined, [])
        XCTAssertFalse(names.contains("Not yours"))
    }

    func testAnotherRunOverTheSameSyncerConnectsAgain() async throws {
        let computer = try await computer(key), phone = try phone()
        for round in 0..<3 {
            let devices = Devices()
            let run = run(phone, devices)
            run.setSaved([computer.syncer.deviceHex: at(computer)])
            try await until("round \(round) connects") { await !devices.now.isEmpty }
            try await phone.edit(workspacesDocument, opsJson: #"[{"kind":"addWorkspace","name":"Round \#(round)","id":"\#(newId())"}]"#)
            try await until("its edit crosses") { await computer.names().contains("Round \(round)") }
            run.stop()
        }
    }

    func testAConnectionThatDropsIsMadeAgain() async throws {
        let computer = try await computer(key), phone = try phone(), devices = Devices()
        let run = run(phone, devices)
        run.setSaved([computer.syncer.deviceHex: at(computer)])
        try await until("they connect") { await !devices.now.isEmpty }
        computer.hangUp()
        try await until("the phone sees it go") { await devices.now.isEmpty }
        run.look()
        try await until("and connects again") { await !devices.now.isEmpty }
    }
}

/// The app's part: what a connection brings shows.
@MainActor
final class DirectModelTests: XCTestCase {
    func testAComputersChangeShowsWithNoPassOverTheFolder() async throws {
        UserDefaults.standard.set(true, forKey: AppModel.directKey)
        addTeardownBlock { UserDefaults.standard.removeObject(forKey: AppModel.directKey) }
        let harness = try AppHarness(self)
        let computer = try await Computer(key: harness.syncKey, ownCopy: try temporaryDirectory(self))
        addTeardownBlock { computer.stop() }
        let hex = computer.syncer.deviceHex
        try await harness.until("it listens") { computer.port > 0 }
        try await harness.peerEdits([
            ["kind": "setSetting", "key": "sval.device.name.\(hex)", "valueJson": #""Mac""#],
            ["kind": "setSetting", "key": "sval.device.direct.\(hex)",
             "valueJson": #"{"port":\#(computer.port),"addresses":["127.0.0.1"]}"#],
        ], in: settingsDocument)
        let model = try await harness.launch()
        await model.sync()
        try await harness.until("the two connect") { model.connectedDevices == [hex] }
        harness.folder.cutOff()
        let workspace = newId(), tab = newId()
        try await computer.edit([["kind": "addWorkspace", "name": "Straight across", "id": workspace],
                                 ["kind": "addTab", "parent": workspace, "name": "Long", "url": "https://example.com/long",
                                  "id": tab]])
        try await harness.until("it shows") { model.rows.contains { $0.name == "Straight across" } }

        do {
            let there = DirectPlace(tab: tab, url: "https://example.com/long", at: 0.5, device: hex)
            model.takePlaces([there])
            XCTAssertEqual(model.placeComing(to: tab), there, "a tab the user comes to takes a newer place")
            XCTAssertNil(model.placeComing(to: tab), "the place is used up")
            model.takePlaces([there])
            _ = model.placeComing(to: newId())
            XCTAssertEqual(model.placeComing(to: tab), there, "leaving the tab is no use of it")
            model.takePlaces([there])
            model.places.use(tab, at: .now)
            XCTAssertNil(model.placeComing(to: tab), "a place older than this device's last use is left")
            model.takePlaces([DirectPlace(tab: tab, url: there.url, at: 0.5, device: model.direct!.syncer.deviceHex)])
            XCTAssertNil(model.placeComing(to: tab), "this device's own place is never taken")

            let url = URL(string: there.url)!
            let reading = MarkupScript.Place(at: 0.2)
            model.takePlaces([there])
            model.sendPlace(tab: tab, url: url, reading)
            XCTAssertEqual(model.places.held[tab]?.place, there, "a tab the user hasn't used here says nothing")
            model.places.use(tab, at: .now)
            model.sendPlace(tab: tab, url: url, reading)
            XCTAssertEqual(model.places.held[tab]?.place.at, 0.2, "one the user has used says where it is read")

            UserDefaults.standard.set(false, forKey: AppModel.placesKey)
            defer { UserDefaults.standard.removeObject(forKey: AppModel.placesKey) }
            model.placesSwitched()
            model.takePlaces([there])
            XCTAssertNil(model.placeComing(to: tab), "with the switch off none is taken")
        }

        UserDefaults.standard.set(false, forKey: AppModel.directKey)
        model.updateDirect()
        XCTAssertNil(model.direct)
        XCTAssertEqual(model.connectedDevices, [])
        try await harness.quit()
    }
}

/// Where this device connects, and whose announcements it follows.
final class DirectAddressTests: XCTestCase {
    private func allows(_ text: String) -> Bool { DirectAddress.host(text).map { DirectAddress.allows($0) } ?? false }

    func testOnlyPrivateAndLinkLocalAddressesAreUsed() {
        for text in ["10.0.0.1", "172.16.0.1", "172.31.255.254", "192.168.1.2", "100.64.0.1", "100.127.255.254",
                     "169.254.1.2", "fd7a:115c:a1e0::1", "fc00::1", "fe80::1", "febf::1", "::ffff:192.168.1.2"] {
            XCTAssertTrue(allows(text), text)
        }
        for text in ["8.8.8.8", "172.15.0.1", "172.32.0.1", "100.63.255.255", "100.128.0.1", "0.0.0.0",
                     "255.255.255.255", "224.0.0.251", "2001:4860:4860::8888", "fec0::1", "ff02::fb", "::",
                     "127.0.0.1", "::1", "::ffff:8.8.8.8", "::ffff:127.0.0.1", "example.com", "mac.local"] {
            XCTAssertFalse(allows(text), text)
        }
    }

    func testACopiedAnnouncementNeverPushesOutAnAddressThatWorks() {
        let copied = (10..<30).map { "10.0.0.\($0)" }
        var places = DirectAddress.join(["real"], copied, failed: [], proved: [])
        XCTAssertEqual(places.count, DirectAddress.most, "it holds no more than the limit")
        XCTAssertEqual(places.first, "real", "the address heard first stays")
        XCTAssertEqual(DirectAddress.join(places, ["new"], failed: [], proved: []), places,
                       "with none failed, a new one waits")
        places = DirectAddress.join(places, ["new"], failed: [copied[0]], proved: [])
        XCTAssertFalse(places.contains(copied[0]), "one that failed makes room")
        XCTAssertTrue(places.contains("new"))
        XCTAssertEqual(places.first, "real")
        XCTAssertEqual(DirectAddress.join(places, ["newer"], failed: ["real"], proved: ["real"]), places,
                       "one that ever proved itself is never pushed out")
        XCTAssertEqual(DirectAddress.join(["real"], ["real", "other"], failed: [], proved: []), ["real", "other"])
    }

    func testASavedPlaceInAnotherFormIsLeftOut() {
        XCTAssertEqual(DirectAddress.places(["port": 5, "addresses": ["10.0.0.2", "8.8.8.8", "evil.example", 3]]),
                       [.hostPort(host: "10.0.0.2", port: 5)])
        for bad: Any in [["port": 0, "addresses": ["10.0.0.2"]], ["port": 70000, "addresses": ["10.0.0.2"]],
                         ["addresses": ["10.0.0.2"]], ["port": 5], "10.0.0.2:5", NSNull()] {
            XCTAssertEqual(DirectAddress.places(bad), [])
        }
        XCTAssertEqual(DirectAddress.places(["port": 5, "addresses": (1...20).map { "10.0.0.\($0)" }]).count,
                       DirectAddress.most)
    }

    func testOnlyTheUsersComputersAreFollowed() throws {
        let key = Data(repeating: 7, count: 32), nonce = Data(repeating: 0xab, count: 16)
        func hex(_ bytes: Data) -> String { bytes.map { String(format: "%02x", $0) }.joined() }
        let n = hex(nonce), t = hex(try directAnnouncement(key: key, nonce: nonce)), name = "sval-\(n.prefix(16))"
        XCTAssertTrue(DirectFinder.isOurs(name: name, record: ["n": n, "t": t], key: key))
        XCTAssertFalse(DirectFinder.isOurs(name: name, record: ["n": n, "t": t], key: Data(repeating: 8, count: 32)))
        XCTAssertFalse(DirectFinder.isOurs(name: "sval-other", record: ["n": n, "t": t], key: key))
        XCTAssertFalse(DirectFinder.isOurs(name: name, record: ["n": n.uppercased(), "t": t], key: key))
        XCTAssertFalse(DirectFinder.isOurs(name: name, record: ["n": n], key: key))
        XCTAssertFalse(DirectFinder.isOurs(name: name, record: [:], key: key))
    }

    func testOnlyANameOnThisLinkIsLookedUp() {
        for host in ["mac.local.", "John’s-Mac.local.", "a\\.b.local."] {
            XCTAssertTrue(DirectFinder.isLocalHost(host), host)
        }
        for host in ["", ".local.", "local.", "mac.local", "example.com.", "mac.local.example.com.", "example.com.local."] {
            XCTAssertFalse(DirectFinder.isLocalHost(host), host)
        }
    }
}
