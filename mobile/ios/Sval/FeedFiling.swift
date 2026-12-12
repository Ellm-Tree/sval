// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// What this device holds for one Satellite Feed, kept on this device alone
/// (feeds spec §1.2): which tab is which item, the items the user dismissed
/// or opened, and what the last fetch answered.
struct FeedRecord: Codable, Equatable {
    struct Filed: Codable, Equatable {
        var node: String
        var detail: String
        var title: String
        var url: String
    }

    enum Status: String, Codable {
        case ok
        case signedOut = "signed-out"
        case offline
        case serviceError = "service-error"
    }

    var items: [String: Filed] = [:]
    var dismissed: [String] = []
    var opened: [String] = []
    /// What the feed last listed, which a refresh the service answers as
    /// unchanged files again.
    var listed: [FeedServices.Item]?
    var etag: String?
    var lastModified: String?
    var site: String?
    var status: Status?
    var updatedAt: Date?
    var pausedUntil: Date?
    /// Show Hidden Items: the feed shows the items the user read or closed
    /// while the service still lists them. This device's choice alone.
    var showHidden: Bool?
}

/// The tree's part a feed's filing reads: the feed's own children, in
/// order, and where the feed stands among its siblings.
struct FeedPlace {
    struct Child: Equatable {
        var id: String
        var isTab: Bool
        var local: Bool
        var icon: String?
        var url: String?
    }

    var feed: String
    var parent: String?
    var children: [Child]
    /// The sibling right after the feed, which what moves out of it goes
    /// before.
    var next: String?
}

/// Which tabs a feed's items make, as the desktop's `reconcile` in
/// `SvalFeeds.sys.mjs` writes them, so both devices file a feed alike.
enum FeedFiling {
    struct Result: Equatable {
        var ops: [[String: AnyHashable]]
        var items: [String: FeedRecord.Filed]
        var dismissed: [String]
    }

    /// The batch that makes the feed's tabs show `items`, and its record of
    /// which tab is which item once it lands.
    ///
    /// A tab the record names that the tree no longer holds was closed by
    /// the user, which dismisses its item while the service still lists it.
    /// A dismissed item leaves the list once the service stops listing it.
    /// An empty list prunes nothing, since an expired sign-in can look like
    /// one. Every item is a `local` tab, so anything else in the feed came
    /// from a build that shows a feed as an ordinary group: it moves out to
    /// just after the feed, in its order, and is never removed.
    static func reconcile(_ place: FeedPlace, items: [FeedServices.Item], record: FeedRecord,
                          showHidden: Bool = false, newId: () -> String) -> Result {
        let listed = Set(items.map(\.key))
        var dismissed = items.isEmpty ? record.dismissed : record.dismissed.filter(listed.contains)
        let isItem = { (child: FeedPlace.Child) in child.isTab && child.local }
        let tabs = Set(place.children.filter(isItem).map(\.id))
        let strays = place.children.filter { !isItem($0) }.map(\.id)
        for (key, filed) in record.items.sorted(by: { $0.key < $1.key })
        where !tabs.contains(filed.node) && listed.contains(key) && !dismissed.contains(key) {
            dismissed.append(key)
        }

        var kept: [String: FeedRecord.Filed] = [:]
        var order: [(id: String, item: FeedServices.Item, added: Bool)] = []
        for item in items {
            if dismissed.contains(item.key), !showHidden { continue }
            let known = record.items[item.key]?.node
            let id = known.flatMap { tabs.contains($0) ? $0 : nil } ?? newId()
            kept[item.key] = FeedRecord.Filed(node: id, detail: item.detail, title: item.title, url: item.url)
            order.append((id, item, id != known))
        }

        var ops: [[String: AnyHashable]] = []
        var placed = place.feed
        for id in strays {
            var move: [String: AnyHashable] = ["kind": "moveNode", "id": id, "before": placed]
            move["newParent"] = place.parent
            if let next = place.next { move["after"] = next }
            ops.append(move)
            placed = id
        }
        let keptIds = Set(order.map(\.id))
        for id in place.children.map(\.id) where tabs.contains(id) && !keptIds.contains(id) {
            ops.append(["kind": "remove", "id": id])
        }

        // The tabs already stand in order when those staying keep their
        // order and every new one comes after them: then each new tab is
        // added after the one before it. Any other change places every
        // item after the one before it.
        let standing = place.children.map(\.id).filter(keptIds.contains)
        let firstAdded = order.firstIndex { $0.added }
        let appendOnly = standing == order.filter { !$0.added }.map(\.id)
            && (firstAdded.map { order[$0...].allSatisfy(\.added) } ?? true)

        let children = Dictionary(place.children.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var previous: String?
        for entry in order {
            let before = previous
            previous = entry.id
            if entry.added {
                var add: [String: AnyHashable] = ["kind": "addTab", "parent": place.feed, "name": entry.item.title,
                                                  "url": entry.item.url, "id": entry.id, "local": true]
                if let before { add["before"] = before }
                ops.append(add)
                continue
            }
            // Only a change in what the service lists rewrites the tab: the
            // page's own title, or where the user went in it, stays.
            let filed = record.items[entry.item.key]
            if filed?.title != entry.item.title || filed?.url != entry.item.url {
                var set: [String: AnyHashable] = ["kind": "setContent", "id": entry.id, "name": entry.item.title,
                                                  "url": entry.item.url, "local": true]
                if children[entry.id]?.url == entry.item.url, let icon = children[entry.id]?.icon { set["icon"] = icon }
                ops.append(set)
            }
            if !appendOnly {
                var move: [String: AnyHashable] = ["kind": "moveNode", "id": entry.id, "newParent": place.feed]
                if let before { move["before"] = before }
                ops.append(move)
            }
        }
        return Result(ops: ops, items: kept, dismissed: dismissed)
    }
}
