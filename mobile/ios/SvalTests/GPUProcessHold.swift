// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
@testable import Sval

/// Keeps WebKit's GPU process connected to one web content process for the
/// rest of the test run.
///
/// WebKit's GPU process exits when no web content process is connected to
/// it and it is under memory pressure (`GPUProcess::tryExitIfUnused`; on
/// Apple platforms any connection keeps it, through
/// `GPUConnectionToWebProcess::allowsExitUnderMemoryPressure`). In the
/// simulator it exits that way within seconds of each test freeing its
/// pages. A web content process that connects to it as it exits waits on
/// it: a page's process stalls in launching, or in a load whose response
/// type WebKit checks against the media types the GPU process plays, such
/// as a PDF's. That wait runs past every test's limit, so one connection
/// held for the run keeps each test's pages off the exit.
@MainActor
enum GPUProcessHold {
    private static var view: WKWebView?
    private static var connecting: Task<Void, Never>?

    /// Returns once the held web content process has asked the GPU process
    /// which media it plays, the question that connects it. A test case's
    /// `setUp` awaits it.
    static func start() async {
        if connecting == nil {
            let configuration = WKWebViewConfiguration()
            configuration.websiteDataStore = .nonPersistent()
            let view = WKWebView(frame: .zero, configuration: configuration)
            self.view = view
            connecting = Task { @MainActor in
                do {
                    let answer = try await view.callAsyncJavaScript(
                        "return document.createElement('video').canPlayType('video/mp4')",
                        arguments: [:], in: nil, contentWorld: .page)
                    Diagnostics.log("gpu hold: connected, video/mp4 \(answer as? String ?? "?")")
                } catch {
                    Diagnostics.log("gpu hold: the question failed: \(type(of: error))")
                }
            }
        }
        await connecting?.value
    }
}
