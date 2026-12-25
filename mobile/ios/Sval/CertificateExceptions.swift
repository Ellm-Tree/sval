// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import Network
import Security

/// The certificates the user chose to open a site with although iOS doesn't
/// trust them. An exception holds for one certificate on one host and port
/// in one jar, so a server that shows another certificate fails again. They
/// are kept in memory and never synced.
@MainActor
final class CertificateExceptions {
    static let shared = CertificateExceptions()

    private struct Exception: Hashable {
        let jar: PageJar
        let host: String
        let port: Int
        let certificate: Data
    }
    private var exceptions: Set<Exception> = []

    func add(_ certificate: Data, for url: URL, in jar: PageJar) {
        guard let host = url.host() else { return }
        exceptions.insert(Exception(jar: jar, host: host.lowercased(), port: url.port ?? 443, certificate: certificate))
    }

    func holds(_ certificate: Data, host: String, port: Int, in jar: PageJar) -> Bool {
        exceptions.contains(Exception(jar: jar, host: host.lowercased(), port: port, certificate: certificate))
    }

    /// Forgets the exceptions of every jar `matching` accepts.
    func forget(_ matching: (PageJar) -> Bool) {
        exceptions = exceptions.filter { !matching($0.jar) }
    }

    /// The server's own certificate in `trust`.
    static func certificate(of trust: SecTrust) -> Data? {
        (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first.map { SecCertificateCopyData($0) as Data }
    }

    /// The certificate a load failed over, or nil when `error` is about
    /// something else or iOS allows no exception for it, as for a
    /// certificate it blocks.
    static func certificate(refusedIn error: NSError) -> Data? {
        let codes = [NSURLErrorServerCertificateHasBadDate, NSURLErrorServerCertificateUntrusted,
                     NSURLErrorServerCertificateHasUnknownRoot, NSURLErrorServerCertificateNotYetValid]
        guard error.domain == NSURLErrorDomain, codes.contains(error.code),
              let value = error.userInfo[NSURLErrorFailingURLPeerTrustErrorKey] as CFTypeRef?,
              CFGetTypeID(value) == SecTrustGetTypeID() else { return nil }
        let trust = value as! SecTrust
        var result = SecTrustResultType.invalid
        SecTrustGetTrustResult(trust, &result)
        guard result != .fatalTrustFailure, result != .deny else { return nil }
        return certificate(of: trust)
    }

    /// Whether `url`'s host is on iOS's list of sites that always use a
    /// trusted connection (HSTS preloading), for which RFC 6797 section 12.1
    /// allows no exception. No API reads the list, but `URLSession` turns an
    /// http address of a listed host into https before it connects, and the
    /// error names the address it tried. The session's only proxy is a port
    /// of the device itself where nothing listens, so nothing is sent. A
    /// site that asks for HSTS in its own header alone is not on the list.
    static func requiresTrust(_ url: URL) async -> Bool {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return true }
        parts.scheme = "http"
        parts.user = nil
        parts.password = nil
        parts.port = nil
        parts.path = "/"
        parts.query = nil
        parts.fragment = nil
        guard let plain = parts.url else { return true }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.proxyConfigurations = [
            ProxyConfiguration(httpCONNECTProxy: .hostPort(host: "127.0.0.1", port: 9)),
        ]
        configuration.timeoutIntervalForRequest = 5
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        do {
            return try await session.data(from: plain).1.url?.scheme != "http"
        } catch {
            return ((error as NSError).userInfo[NSURLErrorFailingURLErrorKey] as? URL)?.scheme != "http"
        }
    }
}
