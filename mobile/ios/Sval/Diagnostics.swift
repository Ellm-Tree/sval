// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import os
import UIKit

/// What the app did, in the system's log. A line carries counts and error
/// names only, never a name, address, code or key (CONTRIBUTING.md rule 10).
enum Diagnostics {
    private static let logger = Logger(subsystem: "app.sval.ios", category: "sync")

    static func log(_ line: String) {
        logger.notice("\(line, privacy: .public)")
        #if DEBUG
        file.append(line)
        #endif
    }

    /// A line only the private session or a private page causes, which
    /// tells when one ran. Logged at the debug level, which the system
    /// keeps in memory alone (Apple, "Generating log messages from your
    /// code"), and kept out of a Debug build's file.
    static func debug(_ line: String) {
        logger.debug("\(line, privacy: .public)")
    }

    /// A change to the Workspaces or the pins, in every build: what this
    /// device wrote and the code that asked, or what a merge brought and
    /// which device wrote it. The line names node ids, device ids and
    /// operations alone. Kept in `tree.log` in the app's caches beside the
    /// system's log, so a TestFlight build's history can be copied off the
    /// device afterwards.
    static func tree(_ line: String) {
        logger.notice("tree: \(line, privacy: .public)")
        treeFile.append(line)
    }

    /// The fields of an operation that name nodes, as the engine's ops call
    /// them.
    private static let nodeFields = ["id", "ids", "parent", "newParent", "before", "after", "workspace", "scope"]

    /// Operations as `tree` keeps them: each one's kind and the node ids it
    /// names, and nothing else it carries, which holds names and addresses.
    static func opsForLog(_ ops: [[String: Any]]) -> String {
        ops.map { op in
            let fields = nodeFields.compactMap { field -> String? in
                let values = (op[field] as? [String]) ?? (op[field] as? String).map { [$0] } ?? []
                let ids = values.filter { UUID(uuidString: $0) != nil }
                return ids.isEmpty ? nil : "\(field)=\(ids.joined(separator: ","))"
            }
            return ([op["kind"] as? String ?? "?"] + fields).joined(separator: " ")
        }.joined(separator: "; ")
    }

    /// `tree`'s file, kept across launches: it moves to `tree-old.log` past
    /// a megabyte, so the two hold the last two megabytes of changes.
    private static let treeFile = LogFile(name: "tree.log", old: "tree-old.log")

    #if DEBUG
    /// The lines `log` takes in a file in the app's caches, which a developer's Mac
    /// copies off the device (`mobile/ios/watch-log.sh`) without relaunching
    /// the app: reading a device's system log from a Mac takes root. The
    /// file starts again at each launch and past a megabyte.
    private static let file = LogFile(name: "diagnostics.log", old: nil)
    #endif

    /// A file of lines in the app's caches, which stays readable while the
    /// device is locked.
    private final class LogFile: @unchecked Sendable {
        private let queue = DispatchQueue(label: "app.sval.ios.diagnostics")
        private let url: URL
        /// Where the file moves when it is full, or nil for a file that
        /// starts afresh at each launch and past a megabyte.
        private let old: URL?
        /// The time each line starts with, with its date for a file kept
        /// across launches.
        private let stamp = DateFormatter()
        /// Touched on `queue` alone.
        private var handle: FileHandle?
        private var size = 0

        init(name: String, old: String?) {
            let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            url = caches.appending(path: name)
            self.old = old.map { caches.appending(path: $0) }
            stamp.dateFormat = old == nil ? "HH:mm:ss" : "yyyy-MM-dd HH:mm:ss.SSS"
            queue.async { [self] in open(fresh: self.old == nil) }
            // Lines are written off the main thread. Waiting for the queue
            // as the app leaves the front puts every line logged so far in
            // the file before iOS can suspend the app.
            for name in [UIApplication.willResignActiveNotification, UIApplication.didEnterBackgroundNotification] {
                NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { [self] _ in
                    queue.sync {}
                }
            }
        }

        /// Opens the file for appending, emptied first when `fresh`.
        private func open(fresh: Bool) {
            let path = url.path(percentEncoded: false)
            if fresh || !FileManager.default.fileExists(atPath: path) {
                FileManager.default.createFile(
                    atPath: path, contents: nil,
                    attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
            }
            handle = try? FileHandle(forWritingTo: url)
            size = Int((try? handle?.seekToEnd()) ?? 0)
        }

        func append(_ line: String) {
            let now = Date.now
            queue.async { [self] in
                guard handle != nil else { return }
                let data = Data("\(stamp.string(from: now)) \(line)\n".utf8)
                if size > 1_000_000 {
                    if let old {
                        try? handle?.close()
                        try? FileManager.default.removeItem(at: old)
                        try? FileManager.default.moveItem(at: url, to: old)
                        open(fresh: true)
                    } else {
                        try? handle?.truncate(atOffset: 0)
                        size = 0
                    }
                }
                try? handle?.write(contentsOf: data)
                size += data.count
            }
        }
    }

    /// An error's type and case, without its message, which may hold a path.
    static func name(_ error: Error) -> String {
        if let error = error as? EngineError, case .Refused(let code, let reason, _) = error {
            return "EngineError.\(code)\(reason.map { "/\($0)" } ?? "")"
        }
        let nsError = error as NSError
        return "\(String(describing: type(of: error))) \(nsError.domain) \(nsError.code)"
    }
}
