// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Network
import Security
import WebKit
import XCTest
@testable import Sval

/// A page whose certificate iOS doesn't trust, and Open Anyway.
@MainActor
final class CertificateExceptionTests: XCTestCase {
    private var listener: NWListener!
    private var url: URL!

    override func setUp() async throws {
        listener = try await Self.serve()
        url = URL(string: "https://127.0.0.1:\(try XCTUnwrap(listener.port).rawValue)/")
        CertificateExceptions.shared.forget { _ in true }
    }

    override func tearDown() async throws {
        listener.cancel()
        CertificateExceptions.shared.forget { _ in true }
    }

    private func failing(_ page: Page) async {
        let failed = expectation(description: "the load fails")
        page.onFailure = { failed.fulfill() }
        page.load(url)
        await fulfillment(of: [failed], timeout: 20)
        page.onFailure = nil
    }

    private func opening(_ page: Page, _ action: () -> Void) async {
        let loaded = expectation(description: "the page loads")
        page.onLoad = { loaded.fulfill() }
        action()
        await fulfillment(of: [loaded], timeout: 20)
        page.onLoad = nil
    }

    func testOpenAnywayLoadsThePageInItsJarAlone() async throws {
        let page = Page.stubbed()
        await failing(page)
        XCTAssertNotNil(page.failure?.certificate)
        let deadline = Date.now.addingTimeInterval(10)
        while page.failure?.opensAnyway != true, .now < deadline { try await Task.sleep(for: .milliseconds(20)) }
        XCTAssertEqual(page.failure?.opensAnyway, true)
        await opening(page) { page.openAnyway() }
        XCTAssertNil(page.failure)
        XCTAssertEqual(page.view.url, url)

        let elsewhere = Page.stubbed(store: PageStore(jar: .privateSession, data: .nonPersistent()))
        await failing(elsewhere)
        XCTAssertNotNil(elsewhere.failure?.certificate, "a private page asks for itself")
    }

    func testAFailureCoversThePageItLeft() async {
        let page = Page.stubbed()
        let left = URL(string: "https://example.invalid/")!
        await opening(page) { page.view.loadSimulatedRequest(URLRequest(url: left), responseHTML: "<p>Left") }
        await failing(page)
        XCTAssertTrue(page.failureCoversPage)
        XCTAssertEqual(page.address, url)
        (page.owner as? PageOwnerStub)?.inSplit = true
        XCTAssertEqual(page.address, left, "a pane names the page it shows")
        XCTAssertFalse(page.failureCoversPage)
        (page.owner as? PageOwnerStub)?.inSplit = false
        page.uncover()
        XCTAssertNil(page.failure)
        XCTAssertEqual(page.address, left)
    }

    /// The question goes to a dead port of the device, so no site is asked.
    func testAListedSiteAllowsNoException() async throws {
        let listed = await CertificateExceptions.requiresTrust(try XCTUnwrap(URL(string: "https://accounts.google.com:8443/a?b")))
        XCTAssertTrue(listed)
        let unlisted = await CertificateExceptions.requiresTrust(try XCTUnwrap(URL(string: "https://192.0.2.1:8443/")))
        XCTAssertFalse(unlisted)
    }

    func testAnotherCertificateOrPortIsNoException() {
        let exceptions = CertificateExceptions()
        let site = URL(string: "https://Router.example/")!
        exceptions.add(Data([1]), for: site, in: .shared)
        XCTAssertTrue(exceptions.holds(Data([1]), host: "router.example", port: 443, in: .shared))
        XCTAssertFalse(exceptions.holds(Data([2]), host: "router.example", port: 443, in: .shared))
        XCTAssertFalse(exceptions.holds(Data([1]), host: "router.example", port: 8443, in: .shared))
        XCTAssertFalse(exceptions.holds(Data([1]), host: "router.example", port: 443, in: .privateSession))
    }

    // MARK: The server

    /// Serves one line of text over TLS on the loopback, with a certificate
    /// signed by itself.
    private static func serve() async throws -> NWListener {
        let data = try XCTUnwrap(Data(base64Encoded: identity, options: .ignoreUnknownCharacters))
        var items: CFArray?
        let options = [kSecImportExportPassphrase as String: "sval"] as CFDictionary
        XCTAssertEqual(SecPKCS12Import(data as CFData, options, &items), errSecSuccess)
        let first = try XCTUnwrap((items as? [[String: Any]])?.first)
        let imported = try XCTUnwrap(first[kSecImportItemIdentity as String]) as! SecIdentity
        let tls = NWProtocolTLS.Options()
        sec_protocol_options_set_local_identity(tls.securityProtocolOptions,
                                                try XCTUnwrap(sec_identity_create(imported)))
        let listener = try NWListener(using: NWParameters(tls: tls), on: .any)
        let ready = XCTestExpectation(description: "the listener is ready")
        listener.stateUpdateHandler = { if case .ready = $0 { ready.fulfill() } }
        listener.newConnectionHandler = { connection in
            connection.start(queue: .global())
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { _, _, _, _ in
                let response = "HTTP/1.1 200 OK\r\nContent-Type: text/html\r\nContent-Length: 5\r\nConnection: close\r\n\r\nHello"
                connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in connection.cancel() })
            }
        }
        listener.start(queue: .global())
        let result = await XCTWaiter().fulfillment(of: [ready], timeout: 10)
        XCTAssertEqual(result, .completed)
        return listener
    }

    /// A key made for this test and its certificate for 127.0.0.1, valid
    /// for a hundred years, as a `.p12` file.
    private static let identity = """
        MIIDegIBAzCCAzgGCSqGSIb3DQEHAaCCAykEggMlMIIDITCCAhcGCSqGSIb3DQEHBqCCAggwggIEAgEAMIIB/QYJKoZIhvcN
        AQcBMBwGCiqGSIb3DQEMAQYwDgQI72l6PWyf7hsCAggAgIIB0HUdTb7jdEYr3JbgY370v344jF6W8OsHhzC5udpRRjTg9hlj
        BdY5C4hJ36nn9yxFt1WmdKdRl0dTPHXN4jHndhWwp8bXBytRrc6VVntuaCJKStSMtwtCEqS6MwuGzjoKKg2h6sOURUBs/qpV
        69BwOE+o9bV8yjZelbZkmwEbHItljkLDKQH3/aCaHgRph1eZ0BTLfve2/JWB0mjgtSF4FpbXL8NoeomoIN0sT+CU+3hakwRo
        pLDXPHPVX7zVIEPYHm16eQZNICfeiJi7w+BtaGO1VFiFa4A0idZAn1SYVw1es9MmMkPrGH2wWa6JMXVnNO6Vxtg5fnbITFj+
        KpVcXKMNaqoxKnFN1AFHsEdoxtveqGervD5K4KiAFLbPH/xXqXXa1+KFffN1RHwdqDu9mCoFXk2JDgIC2UQAgkCBDvEJ7E4o
        q7VPcNGGQ0GPfHyQB+ya7CmA7+SpNJt9jzuf6Qeg7TTT2LU38sEOoirnhZHs6AvgjV2FVEX1fNhhlKA221gLPjCBqgRM9q/H
        Nsp/W7wLbuMBSGRY4qm+mZftboLueZcclLbHPMlr+5BOTeVwOGYyfvyw9NfBNi84Zacwg7l0jBmLblGlDlo3hPLf+JaVMIIB
        AgYJKoZIhvcNAQcBoIH0BIHxMIHuMIHrBgsqhkiG9w0BDAoBAqCBtDCBsTAcBgoqhkiG9w0BDAEDMA4ECL2Y0xOxcOtJAgII
        AASBkC6naVDrFQ/prJbqOCb6UcqpcuQ8LDXpO3OsgzWRFuUSwbMFYH2fkxYFa0ao8syz0hmm2DxJPMxJCFwpv/3ZVyX+EfP1
        GwHbbYcDZsYk6pdQDns6dmITxeclzHU1oyWwjn6HoN1a7ZQjMeEDHC2lcbJ2oE0YM+rWlDghmm/hqBSKo8C3G/tqmy4VmeBV
        MqoH/zElMCMGCSqGSIb3DQEJFTEWBBQDwsKiVucNRVPtmwITZOr5mFcRHjA5MCEwCQYFKw4DAhoFAAQUvqybJnhjD5p+Pj0B
        rj4B8AhgSAgEEPDCMAvSR5npQViSY0DgG5ECAggA
        """
}
