// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
@testable import Sval

/// Logs each time the main thread, or a queue of its own, runs its timer a
/// second or more late, with how late, so a wait that runs out shows in the
/// log whether the main thread alone was held up or the whole test host
/// went without time to run. The main thread late alone means work in the
/// process held it. Both late over the same span means nothing in the
/// process ran, which a starved simulator or VM causes. It also logs each
/// memory pressure change the system reports to the test host, since
/// WebKit's GPU process asks to exit when idle only under memory pressure
/// (`GPUProcess::tryExitIfUnusedAndUnderMemoryPressure`).
enum StallWatch {
    private static let interval: Duration = .milliseconds(250)
    private static let reported: Duration = .seconds(1)
    private static let background = DispatchQueue(label: "app.sval.tests.stall-watch", qos: .userInitiated)
    private static var sources: [DispatchSourceProtocol] = []

    /// Starts both timers and the memory pressure watch once per test
    /// process.
    static let started: Void = {
        sources = [watch(.main, "the main thread"), watch(background, "a background queue"), watchMemory()]
    }()

    private static func watchMemory() -> DispatchSourceMemoryPressure {
        let source = DispatchSource.makeMemoryPressureSource(eventMask: [.normal, .warning, .critical], queue: background)
        source.setEventHandler {
            let event = source.data
            let level = event.contains(.critical) ? "critical" : event.contains(.warning) ? "warning" : "normal"
            Diagnostics.log("stall: memory pressure \(level)")
        }
        source.resume()
        return source
    }

    private static func watch(_ queue: DispatchQueue, _ name: String) -> DispatchSourceTimer {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        var last = ContinuousClock.now
        timer.schedule(deadline: .now() + .milliseconds(250), repeating: .milliseconds(250), leeway: .milliseconds(10))
        timer.setEventHandler {
            let now = ContinuousClock.now
            let late = now - last - interval
            last = now
            if late >= reported {
                let seconds = Double(late.components.seconds) + Double(late.components.attoseconds) / 1e18
                Diagnostics.log("stall: \(name) ran \(String(format: "%.2f", seconds)) s late")
            }
        }
        timer.resume()
        return timer
    }
}
