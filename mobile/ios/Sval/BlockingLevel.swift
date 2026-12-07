// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import CryptoKit
import Foundation

/// A list the user added by its address, as the desktop stores it under
/// `ContentBlocker.userListBranch`.
struct AddedList: Identifiable, Equatable, Sendable {
    let id: String
    let url: String
    /// One of `BlockingCatalog.categories`' ids.
    var category = "other"
}

/// The blocking level's lists, and the settings a change of level writes,
/// as the desktop's `SvalBlocking.sys.mjs` reads and writes them, so a
/// level chosen on either device means the same lists on both.
enum BlockingLevel {
    static let curated = ["off", "balanced", "strict"]

    /// The synced level. A missing one is the desktop's default.
    nonisolated static func level(settings: [String: Any]) -> String {
        settings[ContentBlocker.levelKey] as? String ?? "balanced"
    }

    /// The level's lists by id, each with its address. Custom's are those
    /// its set turns on: a list Sval knows, or one the user added that
    /// `allowedHere` holds. A list added on another device downloads here
    /// only once the user allows it on this iPhone, as on the desktop
    /// (`SvalBlockingLists.sys.mjs`'s `CONFIRMED_LISTS_PREF`), so a synced
    /// setting never makes the phone contact a host nobody chose here.
    nonisolated static func lists(settings: [String: Any], allowedHere: Set<String>) -> [String: String] {
        let ids: [String] = switch level(settings: settings) {
        case "off": []
        case "strict": BlockingCatalog.strict
        case "custom": Array(customSet(settings: settings))
        default: BlockingCatalog.balanced
        }
        let added = Dictionary(added(settings: settings).map { ($0.id, $0.url) }) { first, _ in first }
        var lists: [String: String] = [:]
        for id in ids {
            if let address = BlockingCatalog.addresses[id] {
                lists[id] = address
            } else if let address = added[id], allowedHere.contains(address) {
                lists[id] = address
            }
        }
        return lists
    }

    /// The ids Custom's set turns on.
    nonisolated static func customSet(settings: [String: Any]) -> Set<String> {
        Set(settings.compactMap { key, value in
            key.hasPrefix(ContentBlocker.customListBranch) && (value as? Bool) == true
                ? String(key.dropFirst(ContentBlocker.customListBranch.count)) : nil
        })
    }

    /// The lists the user added, by address. An entry whose address is not
    /// a public https one, or that is filed under another list's id, is
    /// none, as the desktop reads them (`SvalBlockingLists.sys.mjs`'s
    /// `userLists`).
    nonisolated static func added(settings: [String: Any]) -> [AddedList] {
        settings.compactMap { key, value -> AddedList? in
            guard key.hasPrefix(ContentBlocker.userListBranch),
                  let json = value as? String,
                  let entry = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any],
                  let url = entry["url"] as? String, isPublicAddress(url) else { return nil }
            let id = addedId(url)
            let category = (entry["category"] as? String).flatMap { name in
                BlockingCatalog.categories.contains { $0.id == name } ? name : nil
            } ?? "other"
            return key == ContentBlocker.userListBranch + id ? AddedList(id: id, url: url, category: category) : nil
        }
        .sorted { $0.url < $1.url }
    }

    /// The lists Custom's set turns on that were added on another device
    /// and wait for the user to allow them on this iPhone.
    nonisolated static func waiting(settings: [String: Any], allowedHere: Set<String>) -> [AddedList] {
        guard level(settings: settings) == "custom" else { return [] }
        let on = customSet(settings: settings)
        return added(settings: settings).filter { on.contains($0.id) && !allowedHere.contains($0.url) }
    }

    /// An added list's id, from its address (`SvalBlockingLists.sys.mjs`'s
    /// `userListId`).
    nonisolated static func addedId(_ url: String) -> String {
        let hex = SHA256.hash(data: Data(url.utf8)).map { String(format: "%02x", $0) }.joined()
        return ContentBlocker.userListPrefix + hex.prefix(16)
    }

    /// Whether `text` is an https address on a public host, by the
    /// desktop's `publicListUrl`'s checks of the host's name. The desktop
    /// also asks the Public Suffix List for a base domain, which an address
    /// it stored already had.
    ///
    /// The name is read as the resolver reads it: without its trailing
    /// dots, and refused when it is an IP address in any form, an IPv6 one
    /// or one `inet_aton` takes, as it takes hex and octal forms. The
    /// address the name resolves to is checked at each download
    /// (`ContentBlocker.resolvesPublic`).
    nonisolated static func isPublicAddress(_ text: String) -> Bool {
        guard let url = URL(string: text), url.scheme == "https", url.user == nil, url.password == nil,
              var host = url.host(percentEncoded: false)?.lowercased() else { return false }
        while host.hasSuffix(".") { host.removeLast() }
        var address = in_addr()
        let local = /\.(local|localhost|internal|lan|home|arpa|test|invalid|example)$/
        return host.contains(".") && !host.contains(":") && !host.hasPrefix("[")
            && host.contains(where: { !$0.isNumber && $0 != "." })
            && inet_aton(host, &address) == 0 && host.firstMatch(of: local) == nil
    }

    /// The settings that choose curated `level`, which replaces any Custom
    /// set (`SvalBlocking.setLevel`), in one write.
    nonisolated static func choose(_ level: String, settings: [String: Any]) -> [(key: String, value: Any?)] {
        [(ContentBlocker.levelKey, level)]
            + customSet(settings: settings).sorted().map { (ContentBlocker.customListBranch + $0, nil) }
            + [(ContentBlocker.customFromKey, nil)]
    }

    /// The settings that switch the curated level to Custom with the
    /// level's lists (`SvalBlocking.customize`), in one write. The desktop
    /// adds the regional list for its own language to Balanced and Strict;
    /// the app is in English, which has none.
    nonisolated static func customize(settings: [String: Any]) -> [(key: String, value: Any?)] {
        let from = level(settings: settings)
        guard from != "custom" else { return [] }
        let wanted = Set(lists(settings: settings, allowedHere: []).keys)
        let cleared = customSet(settings: settings).subtracting(wanted).sorted()
        return cleared.map { (ContentBlocker.customListBranch + $0, nil) }
            + wanted.sorted().map { (ContentBlocker.customListBranch + $0, true) }
            + [(ContentBlocker.customFromKey, curated.contains(from) ? from : nil),
               (ContentBlocker.levelKey, "custom")]
    }

    // MARK: Custom's lists

    /// The lists the Custom Lists page shows switched on: Custom's set, or
    /// a curated level's lists, which an edit starts Custom from.
    nonisolated static func shownOn(settings: [String: Any]) -> Set<String> {
        level(settings: settings) == "custom"
            ? customSet(settings: settings)
            : Set(lists(settings: settings, allowedHere: []).keys)
    }

    /// The settings that switch list `id` on or off in Custom, switching a
    /// curated level to Custom first with the level's lists
    /// (`SvalBlocking.setListEnabled`), in one write.
    nonisolated static func setList(_ id: String, on: Bool, settings: [String: Any]) -> [(key: String, value: Any?)] {
        merged(customize(settings: settings), [(ContentBlocker.customListBranch + id, on ? true : nil)])
    }

    /// The settings that add the list at `url` to Custom, switched on and
    /// filed under `category` (`SvalBlocking.addList`), in one write, and
    /// the list's address as stored. Nil for an address that isn't a public
    /// https one.
    nonisolated static func addList(_ text: String, category: String,
                                    settings: [String: Any]) -> (url: String, changes: [(key: String, value: Any?)])? {
        guard let url = normalizedAddress(text), isPublicAddress(url),
              let json = try? JSONSerialization.data(withJSONObject: ["url": url, "category": category],
                                                     options: [.sortedKeys, .withoutEscapingSlashes]) else { return nil }
        let id = addedId(url)
        let entry: [(key: String, value: Any?)] = [(ContentBlocker.userListBranch + id, String(decoding: json, as: UTF8.self))]
        return (url, merged(entry, setList(id, on: true, settings: settings)))
    }

    /// The settings that take the added list `id` out of Custom and remove
    /// it (`SvalBlocking.removeList`), in one write.
    nonisolated static func removeList(_ id: String, settings: [String: Any]) -> [(key: String, value: Any?)] {
        merged(setList(id, on: false, settings: settings), [(ContentBlocker.userListBranch + id, nil)])
    }

    /// `text` as the desktop's `new URL(text).href` writes an https
    /// address, which an added list's id is made from: the scheme and host
    /// in lower case, no default port, and a path of at least "/". Nil for
    /// a host outside ASCII, whose punycode form Foundation doesn't give.
    nonisolated static func normalizedAddress(_ text: String) -> String? {
        guard var parts = URLComponents(string: text.trimmingCharacters(in: .whitespacesAndNewlines)),
              parts.scheme?.lowercased() == "https", let host = parts.host, !host.isEmpty,
              host.allSatisfy(\.isASCII) else { return nil }
        parts.scheme = "https"
        parts.host = host.lowercased()
        if parts.port == 443 { parts.port = nil }
        if parts.path.isEmpty { parts.path = "/" }
        return parts.url?.absoluteString
    }

    /// `first` then `then`, a later setting of the same key in place of
    /// the earlier, so one write sets each key once.
    nonisolated private static func merged(_ first: [(key: String, value: Any?)],
                                           _ then: [(key: String, value: Any?)]) -> [(key: String, value: Any?)] {
        let later = Set(then.map(\.key))
        return first.filter { !later.contains($0.key) } + then
    }
}
