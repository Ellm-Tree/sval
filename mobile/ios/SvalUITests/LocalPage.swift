// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Network
import XCTest

/// A page the UI tests serve themselves over HTTP on the loopback, which
/// the simulator's app shares: each path a test names gets the page it
/// gives, and every other request a line of text at its top and a long
/// stretch below. A test that scrolls a
/// page needs one it controls, since the demo's tabs load from the
/// network, where a slow or failed load leaves a page too short to scroll.
final class LocalPage {
    /// The text at the page's top, which shows once the page has loaded.
    static let top = "The top of a tall page."

    private let listener: NWListener
    /// The page's address, as typed in the Launcher.
    let address: String

    private init(listener: NWListener, port: UInt16) {
        self.listener = listener
        address = "http://127.0.0.1:\(port)/"
    }

    /// Starts serving, and returns once the listener has its port. `pages`
    /// maps a path, such as "/form", to the HTML served for it.
    static func start(pages: [String: String] = [:]) throws -> LocalPage {
        let listener = try NWListener(using: .tcp, on: .any)
        let queue = DispatchQueue(label: "app.sval.ios.uitests.page")
        let ready = XCTestExpectation(description: "the page's listener is ready")
        var failure: NWError?
        listener.stateUpdateHandler = { state in
            switch state {
            case .ready:
                ready.fulfill()
            case .failed(let error):
                failure = error
                ready.fulfill()
            default: break
            }
        }
        listener.newConnectionHandler = { serve($0, pages: pages, on: queue) }
        listener.start(queue: queue)
        guard XCTWaiter().wait(for: [ready], timeout: 10) == .completed else {
            listener.cancel()
            throw NWError.posix(.ETIMEDOUT)
        }
        listener.stateUpdateHandler = nil
        if let failure { throw failure }
        guard let port = listener.port?.rawValue, port != 0 else {
            listener.cancel()
            throw NWError.posix(.EADDRNOTAVAIL)
        }
        return LocalPage(listener: listener, port: port)
    }

    func stop() { listener.cancel() }

    private static func serve(_ connection: NWConnection, pages: [String: String], on queue: DispatchQueue) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { data, _, _, _ in
            // The request line: "GET /path?query HTTP/1.1".
            let target = data.flatMap { String(decoding: $0, as: UTF8.self).split(separator: " ").dropFirst().first }
            let path = target.map { String($0.split(separator: "?", omittingEmptySubsequences: false)[0]) }
            let body = path.flatMap { pages[$0] } ?? """
                <!doctype html><meta name="viewport" content="width=device-width">
                <title>Tall page</title><p>\(top)</p><div style="height: 6000px"></div><p>The end.</p>
                """
            let response = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\n"
                + "Content-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n" + body
            connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in connection.cancel() })
        }
    }
}
