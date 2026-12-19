// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// A tab as Handoff carries it to the user's other devices: the page it
/// shows, and the node it is in the tree, which has the same id on every
/// device. Sval there goes to that tab, or adds it at the same place under
/// the same id when the tree has not synced yet, so the two merge into one
/// (`SvalHandoff` on the desktop). A device without Sval opens the page in its
/// default browser.
struct TabHandoff: Equatable {
    /// The desktop's `Info.plist.in` and `MacApplicationDelegate` name the
    /// same type. Handoff passes an activity's `userInfo` only between apps of
    /// one developer team.
    static let activityType = "app.sval.tab"
    fileprivate static let linkKey = "link"

    var url: URL
    var title: String
    /// The tab's node, or nil for a page that is no tab of the tree: a pin's,
    /// or a Satellite Feed's item, which each device files for itself.
    var id: String?
    var parent: String?
    /// The siblings before and after it, which hold its place.
    var before: String?
    var after: String?
    var isolated = false
    /// Whether the page has sign-ins of its own, from an isolated tab or
    /// Workspace. A Mac that can't place the tab then opens it in an isolated
    /// tab.
    var apart = false
    /// The Workspace and groups the tab is in, outermost first. A sync folder
    /// can take half an hour to carry one made here, so a device without them
    /// adds them under the same ids.
    var containers: [Container] = []

    struct Container: Codable, Equatable {
        enum Kind: String, Codable { case workspace, group }
        var id: String
        var kind: Kind
        var parent: String?
        var name: String
        var emoji: String?
        var color: String?
        var transparency: Double?
        var isolated: Bool
        var before: String?
        var after: String?

        /// What adds it to a tree that lacks it, with its look and its place
        /// among its siblings.
        @MainActor var ops: [[String: Any]] {
            var add: [String: Any] = ["id": id, "name": name]
            add["kind"] = kind == .workspace ? "addWorkspace" : "addGroup"
            if kind == .workspace { add["isolated"] = isolated } else { add["parent"] = parent }
            var ops = [add]
            if emoji != nil || color != nil || transparency != nil {
                var look: [String: Any] = ["kind": "setAppearance", "id": id]
                look["emoji"] = emoji
                look["color"] = AppModel.appearanceColor(color)
                look["transparency"] = transparency
                ops.append(look)
            }
            if before != nil || after != nil {
                var move: [String: Any] = ["kind": kind == .workspace ? "moveWorkspace" : "moveNode", "id": id]
                if kind == .group { move["newParent"] = parent }
                move["before"] = before
                move["after"] = after
                ops.append(move)
            }
            return ops
        }
    }

    /// The link `SvalHandoff.parse` reads on the desktop. URLComponents
    /// leaves a plus sign in a value as it is, where the desktop's
    /// URLSearchParams reads a space.
    func link(at place: MarkupScript.Place? = nil) -> String? {
        var parts = URLComponents()
        parts.scheme = "sval"
        parts.host = "tab"
        let holding = containers.isEmpty ? nil
            : (try? JSONEncoder().encode(containers)).map { String(decoding: $0, as: UTF8.self) }
        let named = [("url", url.absoluteString), ("title", title), ("id", id), ("parent", parent),
                     ("before", before), ("after", after), ("isolated", isolated ? "1" : nil),
                     ("apart", apart ? "1" : nil), ("in", holding),
                     ("at", place.map { String($0.at) }), ("quote", place?.quote),
                     ("prefix", place?.prefix), ("suffix", place?.suffix)]
        parts.queryItems = named.compactMap { name, value in value.map { URLQueryItem(name: name, value: $0) } }
        parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        return parts.string
    }

    /// Keeps an offered tab's link at the place its page is read. iOS asks
    /// for an activity's latest state as it sends it, on a thread of its
    /// choosing (`userActivityWillSave`), where the page can't be asked.
    final class Keeper: NSObject, NSUserActivityDelegate, @unchecked Sendable {
        private let lock = NSLock()
        private var link: String?

        func keep(_ link: String?, for activity: NSUserActivity) {
            lock.withLock { self.link = link }
            activity.needsSave = true
        }

        func userActivityWillSave(_ activity: NSUserActivity) {
            guard let link = lock.withLock({ link }) else { return }
            activity.addUserInfoEntries(from: [TabHandoff.linkKey: link])
        }
    }

    func activity() -> NSUserActivity {
        let activity = NSUserActivity(activityType: Self.activityType)
        activity.title = title
        activity.webpageURL = url
        activity.requiredUserInfoKeys = [Self.linkKey]
        activity.userInfo = link().map { [Self.linkKey: $0] }
        activity.isEligibleForHandoff = true
        // The page stays out of iOS's own search and suggestions.
        activity.isEligibleForSearch = false
        activity.isEligibleForPrediction = false
        return activity
    }
}

extension TabHandoff {
    init?(_ activity: NSUserActivity) {
        guard let link = activity.userInfo?[Self.linkKey] as? String else { return nil }
        self.init(link: link)
    }

    init?(link: String) {
        guard let parts = URLComponents(string: link), parts.scheme == "sval", parts.host == "tab" else { return nil }
        let value = { name in parts.queryItems?.first { $0.name == name }?.value }
        guard let address = value("url"), AppModel.opensHere(address), let url = URL(string: address)
        else { return nil }
        self.init(url: url, title: value("title") ?? "", id: value("id"), parent: value("parent"),
                  before: value("before"), after: value("after"), isolated: value("isolated") == "1",
                  apart: value("apart") == "1",
                  containers: value("in").flatMap {
                      try? JSONDecoder().decode([Container].self, from: Data($0.utf8))
                  } ?? [])
    }

    /// The tab in front of `browser`, or nil for a private tab, which never
    /// leaves the session, and where no web page is in front.
    @MainActor init?(_ browser: Browser, _ model: AppModel) {
        // A private tab being closed leaves the session's ids before it
        // leaves the tree, and its page is gone by then, so the Workspace
        // shown and the one the tab is in are asked as well.
        guard let front = browser.currentTabId, !browser.inPrivate, !model.isPrivate(front),
              model.workspace(of: front).map(model.isPrivate) != true, browser.pages[front]?.isPrivate != true
        else { return nil }
        let row = model.row(front)
        // Read from the tab's own page: `currentURL` still names the last
        // tab's while a switch is under way.
        let page = browser.pages[front]?.view
        guard let url = page?.url ?? row?.url.flatMap(URL.init(string:)),
              AppModel.opensHere(url.absoluteString)
        else { return nil }
        self.init(url: url, title: page?.title ?? row?.name ?? "")
        apart = row?.isolated == true || browser.jar(for: front) != .shared
        guard let row, row.kind == .tab, let parent = row.parentId, model.row(parent)?.source == nil else { return }
        id = front
        self.parent = parent
        isolated = row.isolated
        (before, after) = Self.neighbours(of: front, among: model.children(of: parent))
        var above = model.row(parent)
        while let holder = above {
            if let container = Container(holder, model) { containers.insert(container, at: 0) }
            above = holder.parentId.flatMap(model.row)
        }
    }

    @MainActor fileprivate static func neighbours(of id: String, among siblings: [OutlineRow])
        -> (before: String?, after: String?) {
        guard let at = siblings.firstIndex(where: { $0.id == id }) else { return (nil, nil) }
        return (at > 0 ? siblings[at - 1].id : nil, at + 1 < siblings.count ? siblings[at + 1].id : nil)
    }
}

extension TabHandoff.Container {
    /// Nil for what another device can't add as this one holds it: a device's
    /// or an agent's own Workspace, whose mark names the device that made it,
    /// a Satellite Feed, and a Split, whose other panes it would lack.
    @MainActor init?(_ row: OutlineRow, _ model: AppModel) {
        let siblings: [OutlineRow]
        switch row.kind {
        case .workspace where row.device == nil && row.agent == nil:
            kind = .workspace
            siblings = model.workspaces
        case .group where row.source == nil:
            kind = .group
            siblings = row.parentId.map(model.children) ?? []
        default: return nil
        }
        id = row.id
        parent = row.parentId
        name = row.name
        emoji = row.emoji
        color = row.color
        transparency = row.transparency
        isolated = row.isolated
        (before, after) = TabHandoff.neighbours(of: row.id, among: siblings)
    }
}
