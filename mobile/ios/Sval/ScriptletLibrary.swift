// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import JavaScriptCore

/// The scriptlet library the lists' `##+js(...)` rules call: uBlock Origin's
/// scriptlets at the commit the desktop pins (`ubo_pin`), each file checked
/// against its SHA-256 (mobile spec §4.1, protections spec §5.3). They are
/// GPL-3.0 and never ship in the app: it fetches them from uBlock Origin's
/// repository as data, and keeps the verified files beside the lists with
/// what this build converted them to.
enum ScriptletLibrary {
    /// The copy kept in the lists' folder.
    static let copyName = "ubo-scriptlets.json"
    /// The most the pinned files may weigh together, the desktop's
    /// `MAX_UBO_BYTES`.
    static let maxBytes = 4 * 1024 * 1024

    private struct Copy: Codable {
        let commit: String
        /// The converter that made `resources` (`scriptletConverterVersion`).
        let converter: String
        let files: [String: String]
        let resources: String
    }

    /// The library kept in `directory`, as the JSON text of adblock-rust
    /// resources, or nil when there is none of the pin's. A copy another
    /// build converted is converted again, from its files once they match
    /// the pin, since another build's conversion may differ.
    static func stored(in directory: URL) -> String? {
        guard let pin = uboPin(),
              let data = try? Data(contentsOf: directory.appending(path: copyName)),
              let copy = try? JSONDecoder().decode(Copy.self, from: data),
              copy.commit == pin.commit else { return nil }
        if copy.converter == scriptletConverterVersion(), !copy.resources.isEmpty {
            return copy.resources
        }
        let files = copy.files.map { UboFile(path: $0.key, text: $0.value) }
        guard let resources = convert(files) else { return nil }
        store(files, resources: resources, commit: pin.commit, in: directory)
        return resources
    }

    /// Fetches the pinned files and returns the library made from them, or
    /// nil when a download fails or a file doesn't match its hash.
    static func fetch(in directory: URL, download: ContentBlocker.Download) async -> String? {
        guard let pin = uboPin() else { return nil }
        var files: [UboFile] = []
        var bytes = 0
        for file in pin.files {
            guard let url = URL(string: "\(pin.base)\(pin.commit)/\(file.path)"),
                  case .changed(let data, _) = await download(url, nil),
                  let text = String(data: data, encoding: .utf8) else {
                Diagnostics.log("blocking: uBlock Origin's scriptlets could not be fetched")
                return nil
            }
            bytes += data.count
            guard bytes <= maxBytes else {
                Diagnostics.log("blocking: uBlock Origin's scriptlets are larger than the pin allows")
                return nil
            }
            files.append(UboFile(path: file.path, text: text))
        }
        guard let resources = convert(files) else { return nil }
        store(files, resources: resources, commit: pin.commit, in: directory)
        return resources
    }

    /// `files` as the JSON text of adblock-rust resources, or nil when they
    /// don't match the pin or don't convert.
    ///
    /// uBlock Origin keeps its scriptlets as ES modules that register each
    /// scriptlet's function, and a resource's content is that function's
    /// source, which only evaluating the modules gives. They are evaluated
    /// in a JavaScriptCore context made for them alone, with no object of the
    /// app's in it, which never meets a page.
    static func convert(_ files: [UboFile]) -> String? {
        let script: String
        do {
            script = try uboConversionScript(files: files)
        } catch {
            Diagnostics.log("blocking: uBlock Origin's scriptlets were refused: \(error)")
            return nil
        }
        guard let context = JSContext(virtualMachine: JSVirtualMachine()) else { return nil }
        let converted = context.evaluateScript(script)
        guard context.exception == nil, let converted, converted.isString, let json = converted.toString() else {
            Diagnostics.log("blocking: uBlock Origin's scriptlets did not convert")
            return nil
        }
        do {
            let resources = try uboResources(converted: json)
            Diagnostics.log("blocking: uBlock Origin's scriptlets converted")
            return resources
        } catch {
            Diagnostics.log("blocking: uBlock Origin's scriptlets were refused: \(error)")
            return nil
        }
    }

    private static func store(_ files: [UboFile], resources: String, commit: String, in directory: URL) {
        let copy = Copy(commit: commit, converter: scriptletConverterVersion(),
                        files: Dictionary(files.map { ($0.path, $0.text) }) { a, _ in a }, resources: resources)
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try JSONEncoder().encode(copy).write(to: directory.appending(path: copyName), options: .atomic)
        } catch {
            Diagnostics.log("blocking: uBlock Origin's scriptlets were not kept: \(Diagnostics.name(error))")
        }
    }

    /// What the last check made the scriptlet engine from, kept so the next
    /// launch makes it again before any list is read, as it applies the
    /// compiled rules: a page loaded at launch runs its scriptlets.
    struct Applied: Codable, Equatable {
        struct List: Codable, Equatable {
            /// The list's `scriptletLines` alone.
            let lines: String
            let trusted: Bool
        }
        let lists: [List]
        let myFilters: String

        static let fileName = "scriptlets-applied.json"

        /// The engine these make with `library`, or nil when they hold no
        /// rule or the library is refused.
        func engine(library: String) -> Scriptlets? {
            guard !lists.isEmpty || !myFilters.isEmpty else { return nil }
            do {
                return try Scriptlets(lists: lists.map { ScriptletList(text: $0.lines, trusted: $0.trusted) },
                                      myFilters: myFilters, resources: library)
            } catch {
                Diagnostics.log("blocking: the scriptlet library was refused: \(error)")
                return nil
            }
        }

        static func read(in directory: URL) -> Applied? {
            (try? Data(contentsOf: directory.appending(path: fileName)))
                .flatMap { try? JSONDecoder().decode(Applied.self, from: $0) }
        }

        /// Keeps `applied`, or removes what was kept for nil.
        static func write(_ applied: Applied?, in directory: URL) {
            let file = directory.appending(path: fileName)
            guard let applied else {
                try? FileManager.default.removeItem(at: file)
                return
            }
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try? JSONEncoder().encode(applied).write(to: file, options: .atomic)
        }
    }
}
