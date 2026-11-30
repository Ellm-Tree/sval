// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Darwin
import Foundation
import Synchronization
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
///
/// While the main thread is held, the background queue logs the main
/// thread's stack every `sampled` it stays held, up to `samples` times a
/// stall, so the log names the call the main thread is waiting in.
enum StallWatch {
    private static let interval: Duration = .milliseconds(250)
    private static let reported: Duration = .seconds(1)
    private static let sampled: Duration = .seconds(2)
    private static let samples = 5
    private static let background = DispatchQueue(label: "app.sval.tests.stall-watch", qos: .userInitiated)
    private static var sources: [DispatchSourceProtocol] = []
    /// When the main thread's timer last ran.
    private static let mainRan = Mutex(ContinuousClock.now)

    /// Starts both timers and the memory pressure watch once per test
    /// process. A test case's `setUp` first reads it, on the main thread.
    static let started: Void = {
        let main = Thread.isMainThread ? mach_thread_self() : DispatchQueue.main.sync { mach_thread_self() }
        sources = [watch(.main, "the main thread", isMain: true),
                   watch(background, "a background queue", sampling: main),
                   watchMemory()]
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

    private static func watch(_ queue: DispatchQueue, _ name: String, isMain: Bool = false,
                              sampling main: mach_port_t? = nil) -> DispatchSourceTimer {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        var last = ContinuousClock.now
        var taken = 0
        timer.schedule(deadline: .now() + .milliseconds(250), repeating: .milliseconds(250), leeway: .milliseconds(10))
        timer.setEventHandler {
            let now = ContinuousClock.now
            let late = now - last - interval
            last = now
            if isMain { mainRan.withLock { $0 = now } }
            if late >= reported {
                Diagnostics.log("stall: \(name) ran \(seconds(late)) s late")
            }
            guard let main else { return }
            let held = now - mainRan.withLock { $0 } - interval
            guard held >= sampled else {
                taken = 0
                return
            }
            guard taken < samples, held >= sampled * (taken + 1) else { return }
            taken += 1
            let frames = stack(of: main)
            Diagnostics.log("stall: the main thread held \(seconds(held)) s, its stack (\(frames.count) frames):")
            for (index, frame) in frames.enumerated() {
                Diagnostics.log("stall:   \(index) \(describe(frame))")
            }
        }
        timer.resume()
        return timer
    }

    private static func seconds(_ duration: Duration) -> String {
        let value = Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
        return String(format: "%.2f", value)
    }

    /// The return addresses on `thread`'s stack, read by walking its frame
    /// pointers while it is suspended. Nothing that can take a lock runs
    /// while it is suspended, since it may hold that lock: the frames are
    /// read with `vm_read_overwrite`, which fails on a bad address instead
    /// of faulting, and are named only once the thread runs again.
    private static func stack(of thread: mach_port_t) -> [UInt] {
        #if arch(arm64)
        var state = arm_thread_state64_t()
        var count = mach_msg_type_number_t(MemoryLayout<arm_thread_state64_t>.size / MemoryLayout<UInt32>.size)
        var frames: [UInt] = []
        frames.reserveCapacity(64)
        guard thread_suspend(thread) == KERN_SUCCESS else { return [] }
        let got = withUnsafeMutablePointer(to: &state) {
            $0.withMemoryRebound(to: natural_t.self, capacity: Int(count)) {
                thread_get_state(thread, ARM_THREAD_STATE64, $0, &count)
            }
        }
        if got == KERN_SUCCESS {
            frames.append(UInt(state.__pc))
            frames.append(UInt(state.__lr))
            var fp = UInt(state.__fp)
            var pair: (UInt, UInt) = (0, 0)
            while fp != 0, fp % 8 == 0, frames.count < 64 {
                var size: vm_size_t = 0
                let read = withUnsafeMutablePointer(to: &pair) {
                    vm_read_overwrite(mach_task_self_, vm_address_t(fp), vm_size_t(MemoryLayout<(UInt, UInt)>.size),
                                      vm_address_t(UInt(bitPattern: $0)), &size)
                }
                guard read == KERN_SUCCESS, pair.1 != 0 else { break }
                frames.append(pair.1)
                guard pair.0 > fp else { break }
                fp = pair.0
            }
        }
        thread_resume(thread)
        // Return addresses may carry pointer authentication bits above the
        // address space.
        return frames.map { $0 & 0x0000_000F_FFFF_FFFF }
        #else
        return []
        #endif
    }

    /// The image and nearest symbol `address` lies in, with the offset
    /// into each, so a frame `dladdr` names only by its image can still be
    /// symbolicated against that image.
    private static func describe(_ address: UInt) -> String {
        var info = Dl_info()
        guard dladdr(UnsafeRawPointer(bitPattern: address), &info) != 0 else {
            return String(format: "0x%lx", address)
        }
        let image = info.dli_fname.map { (String(cString: $0) as NSString).lastPathComponent } ?? "?"
        let base = UInt(bitPattern: info.dli_fbase)
        let symbol = info.dli_sname.map { String(cString: $0) } ?? "?"
        let start = UInt(bitPattern: info.dli_saddr)
        return String(format: "%@ +0x%lx %@ +%lu", image, address - base, symbol, start == 0 ? 0 : address - start)
    }
}
