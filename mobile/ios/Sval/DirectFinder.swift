// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Network
import dnssd

/// Finds the user's computers on the local network (direct sync spec §3.1).
/// Each announces 16 random bytes and a tag over them, which only a device
/// with the sync key can match. Anyone else's announcement goes no further.
///
/// `NWBrowser` hears the announcements. The addresses come from `dnssd`
/// (`DirectLookup`), because an `NWConnection` to a service looks its host up
/// itself, wherever the announcement says the host is.
final class DirectFinder: @unchecked Sendable {
    enum Sighting: Sendable, Equatable {
        case found(name: String, at: [NWEndpoint])
        case lost(name: String)
    }

    static let service = "_sval-sync._tcp"
    /// How long after a browse fails another begins.
    private static let again: TimeInterval = 10

    private let key: Data
    private let tell: @Sendable (Sighting) -> Void
    /// Everything below is used on this queue alone.
    private let queue = DispatchQueue(label: "app.sval.direct.finder")
    private var browser: NWBrowser?
    private var lookups: [String: DirectLookup] = [:]
    private var stopped = false

    init(key: Data, tell: @escaping @Sendable (Sighting) -> Void) {
        self.key = key
        self.tell = tell
    }

    func start() {
        queue.async { self.browse() }
    }

    func stop() {
        queue.async {
            self.stopped = true
            self.browser?.cancel()
            self.browser = nil
            self.lookups.values.forEach { $0.stop() }
            self.lookups = [:]
        }
    }

    private func browse() {
        guard !stopped else { return }
        let browser = NWBrowser(for: .bonjourWithTXTRecord(type: Self.service, domain: "local."), using: NWParameters())
        self.browser = browser
        browser.browseResultsChangedHandler = { [weak self] _, changes in
            changes.forEach { self?.take($0) }
        }
        browser.stateUpdateHandler = { [weak self, weak browser] state in
            if case .waiting(let error) = state {
                Diagnostics.log("direct: the search of this network waits: \(Diagnostics.name(error))")
            }
            guard let self, case .failed(let error) = state, self.browser === browser else { return }
            Diagnostics.log("direct: the search of this network failed: \(Diagnostics.name(error))")
            for (name, lookup) in self.lookups {
                lookup.stop()
                self.tell(.lost(name: name))
            }
            self.lookups = [:]
            self.browser = nil
            self.queue.asyncAfter(deadline: .now() + Self.again) { self.browse() }
        }
        browser.start(queue: queue)
    }

    private func take(_ change: NWBrowser.Result.Change) {
        switch change {
        case .added(let result), .changed(old: _, new: let result, flags: _):
            guard case .service(let name, _, _, _) = result.endpoint,
                  case .bonjour(let record) = result.metadata,
                  Self.isOurs(name: name, record: record.dictionary, key: key) else { return }
            lookups[name]?.stop()
            lookups[name] = DirectLookup(name: name, queue: queue) { [tell] places in
                Diagnostics.log("direct: found a computer at \(places.count) addresses")
                tell(.found(name: name, at: places))
            }
        case .removed(let result):
            guard case .service(let name, _, _, _) = result.endpoint, let lookup = lookups.removeValue(forKey: name)
            else { return }
            lookup.stop()
            tell(.lost(name: name))
        default:
            break
        }
    }

    /// Whether an announcement is one of the user's computers'. A computer
    /// announces itself under its random bytes' own name, so a copied tag
    /// can't stand under a second one.
    static func isOurs(name: String, record: [String: String], key: Data) -> Bool {
        guard let text = record["n"], let nonce = bytes(text), name == "sval-\(text.prefix(16))",
              let tag = record["t"].flatMap(bytes),
              let expected = try? directAnnouncement(key: key, nonce: nonce) else { return false }
        return tag == expected
    }

    /// 16 bytes spelled in lowercase hex.
    private static func bytes(_ text: String) -> Data? {
        let digits = Array(text.utf8)
        guard digits.count == 32, digits.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) })
        else { return nil }
        func value(_ digit: UInt8) -> UInt8 { digit < 58 ? digit - 48 : digit - 87 }
        return Data(stride(from: 0, to: 32, by: 2).map { value(digits[$0]) << 4 | value(digits[$0 + 1]) })
    }

    /// Whether `host` is one name on this link, as every computer's is.
    static func isLocalHost(_ host: String) -> Bool {
        guard host.hasSuffix(".local.") else { return false }
        let label = host.dropLast(".local.".count)
        return !label.isEmpty && !label.replacing("\\.", with: "").contains(".")
    }
}

/// Looks up where one announced computer is, on this link alone: its host and
/// port, then that host's addresses. A stranger can copy an announcement and
/// name any host, so a host that is not this link's is never looked up, and
/// only the addresses direct sync may use are passed on.
private final class DirectLookup {
    private let queue: DispatchQueue
    private let found: ([NWEndpoint]) -> Void
    private var service: DNSServiceRef?
    private var port: NWEndpoint.Port?
    private var hosts: [NWEndpoint.Host] = []
    private var telling = false

    /// How long after a first address to wait for the others.
    private static let more: TimeInterval = 0.3

    /// Runs, and calls `found`, on `queue`.
    init(name: String, queue: DispatchQueue, found: @escaping ([NWEndpoint]) -> Void) {
        self.queue = queue
        self.found = found
        begin { service, context in
            DNSServiceResolve(service, 0, 0, name, DirectFinder.service, "local.", { _, _, interface, error, _, host, port, _, _, context in
                guard error == kDNSServiceErr_NoError, let host, let context else { return }
                let lookup = Unmanaged<DirectLookup>.fromOpaque(context).takeUnretainedValue()
                lookup.resolved(host: String(cString: host), port: UInt16(bigEndian: port), interface: interface)
            }, context)
        }
    }

    /// Ends the lookup, after which no callback runs: it is called on the
    /// queue they run on.
    func stop() {
        if let service { DNSServiceRefDeallocate(service) }
        service = nil
        port = nil
    }

    private func begin(_ ask: (UnsafeMutablePointer<DNSServiceRef?>, UnsafeMutableRawPointer) -> DNSServiceErrorType) {
        stop()
        // Unretained: `DirectFinder` holds this until it has stopped it.
        guard ask(&service, Unmanaged.passUnretained(self).toOpaque()) == kDNSServiceErr_NoError, let service else {
            self.service = nil
            return
        }
        DNSServiceSetDispatchQueue(service, queue)
    }

    private func resolved(host: String, port: UInt16, interface: UInt32) {
        guard port > 0, DirectFinder.isLocalHost(host) else { return stop() }
        begin { service, context in
            let both = DNSServiceProtocol(kDNSServiceProtocol_IPv4 | kDNSServiceProtocol_IPv6)
            return DNSServiceGetAddrInfo(service, DNSServiceFlags(kDNSServiceFlagsForceMulticast), interface, both, host, { _, flags, _, error, _, address, _, context in
                guard error == kDNSServiceErr_NoError, flags & DNSServiceFlags(kDNSServiceFlagsAdd) != 0,
                      let address, let context else { return }
                Unmanaged<DirectLookup>.fromOpaque(context).takeUnretainedValue().addressed(address)
            }, context)
        }
        self.port = NWEndpoint.Port(rawValue: port)
    }

    private func addressed(_ address: UnsafePointer<sockaddr>) {
        var text = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        // A link-local address is spelled with its interface.
        guard getnameinfo(address, socklen_t(address.pointee.sa_len), &text, socklen_t(text.count), nil, 0, NI_NUMERICHOST) == 0,
              let host = DirectAddress.host(String(cString: text)), DirectAddress.allows(host),
              !hosts.contains(host), hosts.count < DirectAddress.most else { return }
        hosts.append(host)
        guard !telling else { return }
        telling = true
        queue.asyncAfter(deadline: .now() + Self.more) { [weak self] in
            guard let self else { return }
            telling = false
            guard let port else { return }
            found(hosts.map { .hostPort(host: $0, port: port) })
        }
    }
}
