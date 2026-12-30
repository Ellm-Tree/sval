// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AVFoundation
import Foundation
import Security
import Observation
import UIKit

extension AppModel {
    /// Whether `id` is `ancestor` or lies inside it.
    func isInside(_ id: String, _ ancestor: String) -> Bool {
        tree.isInside(id, ancestor)
    }

    /// Separate: the panes become tabs in the split's place, in order.
    func separate(_ split: OutlineRow) async {
        await edit(["kind": "removeKeepingChildren", "id": split.id], side: side(of: split))
    }

    /// Rename Split: an empty name clears it.
    func renameSplit(_ split: OutlineRow, to name: String) async {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name != split.name else { return }
        await edit(["kind": "rename", "id": split.id, "name": name], side: side(of: split))
    }

    /// Moves `row` one place among its siblings, -1 back or 1 on, as the
    /// desktop's panel moves one (`moveTarget`): Move Pane Left and Right
    /// for a pane, Move Up and Down for any other row, which is what
    /// dragging it past its neighbour does.
    func movePane(_ pane: OutlineRow, by step: Int) async {
        guard canMove(pane, by: step), let split = pane.parentId else { return }
        let panes = children(of: split)
        guard let at = panes.firstIndex(where: { $0.id == pane.id }) else { return }
        let to = at + step
        let others = panes.filter { $0.id != pane.id }
        var op: [String: Any] = ["kind": "moveNode", "id": pane.id, "newParent": split]
        // `before` names the node it goes after, `after` the one it goes
        // before, as every placement op takes them.
        op["before"] = to > 0 ? others[to - 1].id : nil
        op["after"] = to < others.count ? others[to].id : nil
        await edit(op, side: side(of: pane))
    }

    /// Whether `row` has a sibling `step` places along to move past.
    func canMove(_ row: OutlineRow, by step: Int) -> Bool {
        guard let parent = row.parentId, let at = children(of: parent).firstIndex(where: { $0.id == row.id })
        else { return false }
        return children(of: parent).indices.contains(at + step)
    }

    /// Sets the panes' widths, one percentage per pane, summing to 100.
    func setShares(_ split: OutlineRow, _ shares: [Double]) async {
        var op: [String: Any] = ["kind": "setContent", "id": split.id, "name": split.name, "shares": shares]
        op["url"] = split.url
        op["icon"] = split.icon
        await edit(op, side: side(of: split))
    }

    /// Close Both or Close All: the split and every pane, as one write.
    func closeSplit(_ split: OutlineRow) async -> Bool {
        await edit(["kind": "remove", "id": split.id], side: side(of: split))
    }

    /// Fills a pane waiting for a pick with `tab`: the picker's tab goes,
    /// and `tab` moves into its place (split-view spec §5.2).
    /// Returns the change that takes the pick back: the tab to where it was,
    /// and a pane waiting for a pick in its place.
    func pick(_ tab: OutlineRow, for pane: OutlineRow) async -> [[String: Any]]? {
        guard let split = pane.parentId, let from = place(of: tab) else { return nil }
        let panes = children(of: split)
        guard let at = panes.firstIndex(where: { $0.id == pane.id }) else { return nil }
        var move: [String: Any] = ["kind": "moveNode", "id": tab.id, "newParent": split]
        move["before"] = at > 0 ? panes[at - 1].id : nil
        move["after"] = at + 1 < panes.count ? panes[at + 1].id : nil
        guard await edit([["kind": "remove", "id": pane.id], move], side: side(of: pane)) else { return nil }
        var back: [String: Any] = ["kind": "moveNode", "id": tab.id, "newParent": from.parent]
        back["before"] = from.previous
        back["after"] = from.next
        // The picker's address stays on the device that writes it, so it
        // carries the mark the desktop gives every address it never syncs
        // (`markLocal`).
        var picker: [String: Any] = [
            "kind": "addTab", "parent": split, "name": "", "url": splitPickAddress, "id": UUID().uuidString.lowercased(),
            "local": true,
        ]
        picker["before"] = at > 0 ? panes[at - 1].id : nil
        return [back, picker]
    }

    /// Applies `ops` to the tree as one batch, as an Undo does.
    @discardableResult
    func editTree(_ ops: [[String: Any]], side: Side) async -> Bool {
        await edit(ops, side: side)
    }

    /// Renames a row. A tab's name is its label, which its navigations
    /// never touch, and an empty one takes the label away so the tab shows
    /// its page's title again, as on the desktop (spec §5.1). A Workspace or
    /// group keeps its name when given none.
    func rename(_ row: OutlineRow, to name: String) async {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if row.kind == .tab {
            let label: String? = name.isEmpty ? nil : name
            guard label != row.label else { return }
            await edit(["kind": "setLabel", "id": row.id, "label": label ?? NSNull()], side: side(of: row))
            return
        }
        guard !name.isEmpty, name != row.name else { return }
        await edit(["kind": "rename", "id": row.id, "name": name], side: side(of: row))
    }

    /// Saves a Workspace's or group's name, emoji and colour from its Edit
    /// dialog, as one write. The appearance group is written whole
    /// (`setAppearance`), so the emoji and colour go together.
    /// A colour as `setAppearance` takes it: a preset's token as it is, and
    /// a custom colour, which rows carry as JSON, as the object it is.
    static func appearanceColor(_ color: String?) -> Any? {
        guard let color, color.hasPrefix("{") else { return color }
        return try? JSONSerialization.jsonObject(with: Data(color.utf8))
    }

    func saveLook(_ row: OutlineRow, name: String, emoji: String?, color: String?,
                  isolated: Bool? = nil) async -> Bool {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return false }
        var ops: [[String: Any]] = []
        if name != row.name { ops.append(["kind": "rename", "id": row.id, "name": name]) }
        if let isolated, let op = isolationOp(row.id, isolated: isolated) { ops.append(op) }
        if emoji != row.emoji || color != row.color {
            var look: [String: Any] = ["kind": "setAppearance", "id": row.id]
            look["emoji"] = emoji
            look["color"] = Self.appearanceColor(color)
            // The op writes the whole group, so the window's transparency,
            // which the phone doesn't edit, goes back as it was.
            look["transparency"] = row.transparency
            ops.append(look)
        }
        return ops.isEmpty ? true : await edit(ops, side: side(of: row))
    }

    /// Adds a tab for `url` at the end of `parent`, named by its address
    /// until the page gives it a title, and returns its id: `id` when given,
    /// for a tab whose page is made ahead of its row. `side` is the side
    /// the address came from, and `parent` must be on it.
    func addTab(to parent: String, url: URL, side: Side, after previous: String? = nil, before next: String? = nil,
                name: String? = nil, id given: String? = nil) async -> String? {
        // The phone writes only web addresses into synced data: any other
        // stays on the device it was made on.
        guard Self.opensHere(url.absoluteString) else { return nil }
        let id = given ?? UUID().uuidString.lowercased()
        var op: [String: Any] = [
            "kind": "addTab", "parent": parent, "name": name ?? url.absoluteString,
            "url": url.absoluteString, "id": id,
        ]
        // The engine orders a node after `before` and ahead of `after`
        // (`tree::order_between`).
        op["before"] = previous
        op["after"] = next
        return await edit(op, side: side) ? id : nil
    }

    /// Adds a tab for each of `urls` at the end of `parent`, in their
    /// order, as one write, and returns the tabs' ids.
    func addTabs(to parent: String, urls: [URL], side: Side) async -> [String] {
        var previous = children(of: parent).last?.id
        var ids: [String] = []
        let ops = urls.filter { Self.opensHere($0.absoluteString) }.map { url in
            let id = UUID().uuidString.lowercased()
            var op: [String: Any] = [
                "kind": "addTab", "parent": parent, "name": url.absoluteString, "url": url.absoluteString, "id": id,
            ]
            op["before"] = previous
            previous = id
            ids.append(id)
            return op
        }
        guard !ops.isEmpty, await edit(ops, side: side) else { return [] }
        return ids
    }

    /// Where a row sits: its parent and the siblings either side of it,
    /// so an undo can put it back between the two, as the desktop's moves
    /// name both (`moveNode`'s `before` and `after`). With `previous` alone
    /// the engine orders it after that sibling and can pass the next one or
    /// tie with it (`tree::key_between`).
    struct Place {
        let parent: String
        let previous: String?
        var next: String? = nil
    }

    /// Where `row` sits. A sibling in `skipping` moves back with it, ahead
    /// of it in tree order, so the next sibling named is one that stays.
    func place(of row: OutlineRow, skipping: Set<String> = []) -> Place? {
        Self.place(of: row, in: tree, skipping: skipping)
    }

    nonisolated static func place(of row: OutlineRow, in tree: OutlineIndex, skipping: Set<String> = []) -> Place? {
        guard let parent = row.parentId else { return nil }
        let (previous, next) = neighbours(of: row.id, among: tree.children(of: parent).map(\.id), skipping: skipping)
        return Place(parent: parent, previous: previous, next: next)
    }

    /// `id` when it is still a child of `parent`: the engine orders by a
    /// neighbour's key wherever that neighbour sits (`tree::order_between`).
    func sibling(_ id: String?, in parent: String) -> String? {
        id.flatMap { row($0)?.parentId == parent ? $0 : nil }
    }

    /// The siblings either side of `id` in `siblings`: the one before it,
    /// and the first after it outside `skipping`.
    nonisolated static func neighbours(of id: String, among siblings: [String], skipping: Set<String> = [])
        -> (previous: String?, next: String?) {
        guard let index = siblings.firstIndex(of: id) else { return (nil, nil) }
        return (index > 0 ? siblings[index - 1] : nil,
                siblings[(index + 1)...].first { !skipping.contains($0) })
    }

    /// Whether `row` is a split's pane, which is never pinned on its own
    /// (the desktop's `canPin`, pins spec §8.1).
    func isPane(_ row: OutlineRow) -> Bool {
        row.parentId.flatMap(self.row)?.kind == .split
    }

    /// Where a new tab goes right after tab `id`: in its group, or after
    /// the split or Satellite Feed that holds it. A tab joins a split only
    /// by the user splitting it, and a feed holds its own items alone (the
    /// desktop's `placeBeside`).
    func placeBeside(_ id: String) -> Place? {
        guard var beside = row(id) else { return nil }
        while let parent = beside.parentId.flatMap(row), parent.kind == .split || parent.source != nil {
            beside = parent
        }
        guard let place = place(of: beside) else { return nil }
        return Place(parent: place.parent, previous: beside.id, next: place.next)
    }

    /// Where a closed tab goes back: where it was, or for a split's pane
    /// beside its split, since a tab joins a split only by the user
    /// splitting it (split-view spec §6.1, the desktop's `placeBeside`).
    func closedPlace(of row: OutlineRow) -> Place? {
        Self.closedPlace(of: row, in: tree)
    }

    /// Where each of `rows` goes back when they close together: the next
    /// sibling each names is one that stays, and the one before it may be
    /// another of `rows`, which `putBack` puts back ahead of it in tree
    /// order.
    func closedPlaces(of rows: [OutlineRow]) -> [Place?] {
        let ids = Set(rows.map(\.id))
        return rows.map { Self.closedPlace(of: $0, in: tree, skipping: ids) }
    }

    nonisolated static func closedPlace(of row: OutlineRow, in tree: OutlineIndex, skipping: Set<String> = [])
        -> Place? {
        guard let parent = row.parentId, let split = tree.row(parent), split.kind == .split else {
            return place(of: row, in: tree, skipping: skipping)
        }
        return place(of: split, in: tree, skipping: skipping)
            .map { Place(parent: $0.parent, previous: split.id, next: $0.next) }
    }

    /// Rows that left the tree together, and where they were: a closed tab,
    /// or a closed split or deleted group with everything it held.
    struct Closed {
        /// The row that closed, then every row inside it at any depth,
        /// each after its parent, in tree order.
        let rows: [OutlineRow]
        let place: Place?
        /// The Workspace it was in.
        let workspace: String?
        /// Whether it was in the private session.
        var wasPrivate = false
    }

    /// Where rows that left a tree go back into it, through one batch.
    struct Returns {
        let tree: OutlineIndex
        /// The parent each row of the batch went back into.
        private var parents: [String: String] = [:]
        /// The last row the batch put at the end of each parent.
        private var ends: [String: String] = [:]

        init(to tree: OutlineIndex) {
            self.tree = tree
        }

        /// Where a row that was at `place` goes back: there while the tree
        /// holds that parent, between the neighbours still in it or put
        /// back into it earlier in the batch, else after the last child of
        /// the first of `homes` the tree holds. Nil when the tree holds
        /// neither.
        func place(_ place: Place?, homes: [String?]) -> Place? {
            if let place, tree.row(place.parent) != nil {
                let parent = place.parent
                let sibling = { (id: String?) in
                    id.flatMap { parents[$0] == parent || tree.row($0)?.parentId == parent ? $0 : nil }
                }
                return Place(parent: parent, previous: sibling(place.previous),
                             next: place.next.flatMap { tree.row($0)?.parentId == parent ? $0 : nil })
            }
            guard let home = homes.compactMap({ $0 }).first(where: { tree.row($0) != nil }) else { return nil }
            return Place(parent: home, previous: end(of: home))
        }

        private func end(of parent: String) -> String? {
            ends[parent] ?? tree.children(of: parent).last?.id
        }

        /// Records that the batch puts `id` at `place`.
        mutating func put(_ id: String, at place: Place) {
            // With no sibling named the engine puts a row after its
            // parent's last child.
            if place.next == nil, place.previous == nil || place.previous == end(of: place.parent) {
                ends[place.parent] = id
            }
            parents[id] = place.parent
        }
    }

    /// Puts closed rows back where they were, in tree order, as one write,
    /// each under its own id, as the desktop's undo close does: a closed
    /// row leaves no record to restore (engine rule 5), and the id is the
    /// one way it comes back as itself. A tab goes back under its own
    /// name, with its label and the marks it was made with, and a split or
    /// group with everything it held. A place may name a row put back
    /// before it. Returns the ids of the rows of `closed` that came back.
    /// Rows from both sides of the private boundary never go back together.
    func putBack(_ closed: [Closed]) async -> [String] {
        let sides = Set(closed.map { Side(isPrivate: $0.wasPrivate) })
        guard sides.count == 1, let side = sides.first else { return [] }
        let (ops, ids) = Self.putBackOps(closed, in: tree, shown: browser.workspaceId)
        guard !ops.isEmpty, await edit(ops, side: side) else { return [] }
        return ids
    }

    /// The ops that put `closed` back into `tree` (`putBack`), and the
    /// ids of the rows of `closed` they add. A tab, split or group whose
    /// place another device has since deleted goes to the end of its
    /// Workspace, or of `shown`, the Workspace shown. One that was private
    /// goes back into its own session or nowhere: the Workspace shown may
    /// be one that syncs.
    static func putBackOps(_ closed: [Closed], in tree: OutlineIndex, shown: String?)
        -> (ops: [[String: Any]], ids: [String]) {
        var returns = Returns(to: tree)
        var ops: [[String: Any]] = []
        var ids: [String] = []
        for entry in closed {
            guard let top = entry.rows.first,
                  let place = returns.place(entry.place, homes: [entry.workspace, entry.wasPrivate ? nil : shown])
            else { continue }
            let added = readdOps(entry.rows, parent: place.parent, previous: place.previous, next: place.next)
            guard !added.isEmpty else { continue }
            ops += added
            returns.put(top.id, at: place)
            ids.append(top.id)
        }
        return (ops, ids)
    }

    /// The ops that add `rows`, the first and then each row inside it
    /// after its parent in tree order, under their own ids: the first
    /// between `previous` and `next` in `parent`, or after `parent`'s last
    /// child with neither, and each of the rest after its parent's last
    /// child, which in a container the batch fills is the row before it.
    /// A row whose parent isn't added, or of a kind the phone can't add,
    /// is left out.
    static func readdOps(_ rows: [OutlineRow], parent: String, previous: String?, next: String?)
        -> [[String: Any]] {
        var added: Set<String> = []
        var ops: [[String: Any]] = []
        var widths: [[String: Any]] = []
        for (index, row) in rows.enumerated() {
            let isTop = index == 0
            guard let into = isTop ? parent : row.parentId, isTop || added.contains(into) else { continue }
            switch row.kind {
            case .group:
                ops += groupOps(row, parent: into)
                // `addGroup` takes no place.
                if isTop {
                    var move: [String: Any] = ["kind": "moveNode", "id": row.id, "newParent": into]
                    move["before"] = previous
                    move["after"] = next
                    ops.append(move)
                }
            case .split:
                var add: [String: Any] = ["kind": "addSplit", "parent": into, "name": row.name, "id": row.id]
                if isTop {
                    add["before"] = previous
                    add["after"] = next
                }
                ops.append(add)
                // A split's widths fit only once its panes are in.
                let panes = rows.filter { $0.parentId == row.id && $0.kind == .tab && $0.url != nil }
                if let shares = row.shares, shares.count == panes.count {
                    var content: [String: Any] = ["kind": "setContent", "id": row.id, "name": row.name, "shares": shares]
                    content["url"] = row.url
                    widths.append(content)
                }
            case .tab:
                guard let url = row.url else { continue }
                ops += tabOps(row, url: url, parent: into, previous: isTop ? previous : nil, next: isTop ? next : nil)
            default:
                continue
            }
            added.insert(row.id)
        }
        return ops + widths
    }

    /// The ops that add tab `row` again under its own id, at `url`, with
    /// its name, its label and the marks it was made with, between
    /// `previous` and `next` in `parent`, or after `parent`'s last child
    /// with neither.
    nonisolated static func tabOps(_ row: OutlineRow, url: String, parent: String, previous: String?,
                                   next: String?) -> [[String: Any]] {
        var add: [String: Any] = ["kind": "addTab", "parent": parent, "name": row.name, "url": url, "id": row.id]
        add["before"] = previous
        add["after"] = next
        // An address that stays on its device keeps the mark, or the
        // re-added tab would sync it.
        if row.local { add["local"] = true }
        if row.isolated { add["isolated"] = true }
        var ops = [add]
        if let label = row.label { ops.append(["kind": "setLabel", "id": row.id, "label": label]) }
        return ops
    }

    /// Makes a workspace, last in the order, isolated or shared, and
    /// returns its id.
    func addWorkspace(named name: String, emoji: String?, color: String?, isolated: Bool = false) async -> String? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        let id = UUID().uuidString.lowercased()
        var ops: [[String: Any]] = [["kind": "addWorkspace", "name": name, "id": id, "isolated": isolated]]
        if emoji != nil || color != nil {
            var appearance: [String: Any] = ["kind": "setAppearance", "id": id]
            appearance["emoji"] = emoji
            appearance["color"] = Self.appearanceColor(color)
            ops.append(appearance)
        }
        return await edit(ops, side: .shared) ? id : nil
    }

    /// Makes a group in Workspace `parent` holding `members`, as one
    /// write, and returns its id. With members from that Workspace the
    /// group takes the first one's place (`groupSelectionTarget`); with
    /// none, or from elsewhere, it goes after the groups already in
    /// `parent` (`defaultSlot`), as the desktop places a new group.
    func addGroup(named name: String, emoji: String? = nil, color: String? = nil, in parent: String,
                  holding members: [OutlineRow] = []) async -> String? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        let members = outermost(members)
        let id = UUID().uuidString.lowercased()
        var home = parent
        var slot: (previous: String?, next: String?)
        // A pane's place is its split's: nothing but tabs goes in a split.
        if let first = members.first, workspace(of: first.id) == workspace(of: parent),
           let anchor = isPane(first) ? first.parentId : first.id, let at = row(anchor)?.parentId {
            home = at
            slot = Self.selectionSlot(among: children(of: at).map(\.id), anchor: anchor,
                                      members: Set(members.map(\.id)))
        } else {
            let placed = Self.moveIntoOrder(staying: children(of: parent).map { ($0.id, $0.kind == .group) },
                                            moving: [(id, true)])
            slot = (placed.first?.previous, placed.first?.next)
        }
        var ops: [[String: Any]] = [["kind": "addGroup", "parent": home, "name": name, "id": id]]
        if emoji != nil || color != nil {
            var look: [String: Any] = ["kind": "setAppearance", "id": id]
            look["emoji"] = emoji
            look["color"] = Self.appearanceColor(color)
            ops.append(look)
        }
        if slot.previous != nil || slot.next != nil {
            var place: [String: Any] = ["kind": "moveNode", "id": id, "newParent": home]
            place["before"] = slot.previous
            place["after"] = slot.next
            ops.append(place)
        }
        for (index, member) in members.enumerated() {
            var move: [String: Any] = ["kind": "moveNode", "id": member.id, "newParent": id]
            move["before"] = index > 0 ? members[index - 1].id : nil
            ops.append(move)
        }
        ops += splitShapeOps(leaving: members)
        return await edit(ops, side: side(of: parent)) ? id : nil
    }

    /// Where a new group holding `members` goes among `siblings`: the place
    /// of `anchor`, the first of them, among the siblings that stay
    /// (`groupSelectionTarget`).
    static func selectionSlot(among siblings: [String], anchor: String, members: Set<String>)
        -> (previous: String?, next: String?) {
        let staying = siblings.filter { !members.contains($0) }
        let at = siblings.prefix { $0 != anchor }.filter { !members.contains($0) }.count
        return (at > 0 ? staying[at - 1] : nil, at < staying.count ? staying[at] : nil)
    }

    /// Isolates Workspace `id` or stops isolating it (isolated workspaces
    /// spec §5). The flag is the one the desktop writes, so it syncs both
    /// ways, and every device's pages of the Workspace follow it
    /// (`Browser.keepInJars`).
    @discardableResult
    func setIsolation(_ id: String, isolated: Bool) async -> Bool {
        guard let op = isolationOp(id, isolated: isolated) else { return false }
        return await edit(op, side: .shared)
    }

    /// The write that makes Workspace `id` isolated or shared, or nil when
    /// it is that already or has no jar to choose: the private session's
    /// store is its own.
    private func isolationOp(_ id: String, isolated: Bool) -> [String: Any]? {
        guard let row = row(id), row.kind == .workspace, !isPrivate(id), row.isolated != isolated else { return nil }
        return ["kind": "setIsolation", "id": id, "isolated": isolated]
    }

    /// How many tabs a move of `rows` into Workspace `destination`, or a
    /// group in it, takes into another cookie jar: those from another
    /// Workspace when either is isolated, since two Workspaces share a jar
    /// only when neither is (isolated workspaces spec §6).
    func tabsCrossingJar(_ rows: [OutlineRow], to destination: String) -> Int {
        guard let target = row(destination) else { return 0 }
        return outermost(rows).reduce(0) { count, moving in
            guard let source = workspace(of: moving.id).flatMap(row), source.id != target.id,
                  source.isolated || target.isolated else { return count }
            return count + (moving.kind == .tab ? 1 : tree.inside(moving.id).tabs)
        }
    }

    /// Puts Workspace `id` between `before` and `after` in the order every
    /// device lists Workspaces (`tree::move_workspace`).
    func moveWorkspace(_ id: String, before: String?, after: String?) async {
        var op: [String: Any] = ["kind": "moveWorkspace", "id": id]
        op["before"] = before
        op["after"] = after
        await edit(op, side: side(of: id))
    }

    /// Moves a tab to the end of `parent`, a workspace or a group.
    @discardableResult
    func move(_ row: OutlineRow, to parent: String) async -> Bool {
        guard row.parentId != parent, self.row(parent)?.source == nil, !tree.inFeed(row.id) else { return false }
        let last = rows.last { $0.parentId == parent && $0.id != row.id }
        return await move(row.id, to: Place(parent: parent, previous: last?.id))
    }

    /// Moves `rows` into `parent`, as one write, each where the desktop's
    /// Move to puts it (`moveIntoTargets`): groups after the groups that
    /// stay, the rest at the end, in tree order. A row already in `parent`
    /// stays where it is, and one inside another of `rows` goes with it.
    /// Returns what puts them back where they were.
    func move(_ rows: [OutlineRow], to parent: String) async -> [[String: Any]]? {
        // The service decides what is in a Satellite Feed: nothing moves
        // into one, and its items stay in it (feeds spec §1.3).
        guard row(parent)?.source == nil else { return nil }
        let moving = outermost(rows).filter { $0.parentId != parent && !isInside(parent, $0.id) && !tree.inFeed($0.id) }
        guard !moving.isEmpty else { return nil }
        let ids = Set(moving.map(\.id))
        let staying = children(of: parent).filter { !ids.contains($0.id) }
        let ops: [[String: Any]] = Self.moveIntoOrder(
            staying: staying.map { ($0.id, $0.kind == .group) }, moving: moving.map { ($0.id, $0.kind == .group) }
        ).map { slot in
            var op: [String: Any] = ["kind": "moveNode", "id": slot.id, "newParent": parent]
            op["before"] = slot.previous
            op["after"] = slot.next
            return op
        } + splitShapeOps(leaving: moving)
        let undo = returnOps(for: moving)
        return await edit(ops, side: side(of: parent)) ? undo : nil
    }

    /// `rows` in tree order, leaving out any inside another of them.
    func outermost(_ rows: [OutlineRow]) -> [OutlineRow] {
        let ids = Set(rows.map(\.id))
        let order = Dictionary(self.rows.enumerated().map { ($1.id, $0) }, uniquingKeysWith: min)
        return rows
            .filter { row in !ids.contains { $0 != row.id && isInside(row.id, $0) } }
            .sorted { (order[$0.id] ?? 0) < (order[$1.id] ?? 0) }
    }

    /// The moves that put `rows`, in tree order, back where they are.
    func returnOps(for rows: [OutlineRow]) -> [[String: Any]] {
        let ids = Set(rows.map(\.id))
        return rows.compactMap { row in
            guard let place = place(of: row, skipping: ids) else { return nil }
            var back: [String: Any] = ["kind": "moveNode", "id": row.id, "newParent": place.parent]
            back["before"] = place.previous
            back["after"] = place.next
            return back
        }
    }

    /// Where each of `moving` lands in a container holding `staying`, as
    /// the desktop orders a Move to (`moveIntoTargets`): groups after the
    /// last group that stays, everything else at the end, each in its
    /// order. Each lands after the one before it, which an earlier move in
    /// the batch has placed, and before the next that stays.
    static func moveIntoOrder(staying: [(id: String, group: Bool)], moving: [(id: String, group: Bool)])
        -> [(id: String, previous: String?, next: String?)] {
        let lastGroup = staying.lastIndex { $0.group }.map { $0 + 1 } ?? 0
        let final = staying[..<lastGroup].map(\.id) + moving.filter(\.group).map(\.id)
            + staying[lastGroup...].map(\.id) + moving.filter { !$0.group }.map(\.id)
        let movingIds = Set(moving.map(\.id))
        return final.enumerated().compactMap { index, id in
            guard movingIds.contains(id) else { return nil }
            return (id, index > 0 ? final[index - 1] : nil, final[(index + 1)...].first { !movingIds.contains($0) })
        }
    }

    /// Puts back rows `move(_:to:)` moved. A neighbour that has since
    /// left the place is dropped, unless an earlier move in the batch puts
    /// it back there. The moves are on the side of the rows they move.
    func moveBack(_ undo: [[String: Any]]) async {
        guard let first = undo.first?["id"] as? String else { return }
        var placed: [String: String] = [:]
        let ops = undo.map { op in
            guard let parent = op["newParent"] as? String, let id = op["id"] as? String else { return op }
            var op = op
            for key in ["before", "after"] {
                if let near = op[key] as? String, placed[near] != parent, sibling(near, in: parent) == nil {
                    op[key] = nil
                }
            }
            placed[id] = parent
            return op
        }
        _ = await edit(ops, side: side(of: first))
    }

    /// Moves node `id` into `place`, after the sibling it names.
    @discardableResult
    func move(_ id: String, to place: Place) async -> Bool {
        var op: [String: Any] = ["kind": "moveNode", "id": id, "newParent": place.parent]
        op["before"] = sibling(place.previous, in: place.parent)
        op["after"] = sibling(place.next, in: place.parent)
        return await edit(op, side: side(of: place.parent))
    }

    /// What puts a deleted group back where it was, as the rows it held
    /// before the delete.
    struct DeletedGroup {
        let group: OutlineRow
        let place: Place
        let keptContents: Bool
        /// With its contents deleted, every row inside it at any depth,
        /// each after its parent, in tree order. With them kept, the rows
        /// that moved up out of it, in their order.
        let contents: [OutlineRow]
        /// The Workspace it was in.
        let workspace: String?
        let wasPrivate: Bool

        /// Whether Undo may put it back. A private tab deleted with it
        /// keeps nothing to undo, as a private tab's close keeps nothing:
        /// undoing would mean keeping the tab.
        var undoable: Bool {
            keptContents || !wasPrivate || !contents.contains { $0.kind == .tab }
        }

        /// The group and what was deleted with it, as `putBack` takes
        /// them.
        var closed: Closed {
            Closed(rows: [group] + contents, place: place, workspace: workspace, wasPrivate: wasPrivate)
        }
    }

    /// What deleting group `row` from `tree` takes away, read before the
    /// delete.
    static func deletedGroup(_ row: OutlineRow, keepingContents: Bool, in tree: OutlineIndex,
                             wasPrivate: Bool) -> DeletedGroup? {
        guard row.kind == .group, let place = place(of: row, in: tree) else { return nil }
        func below(_ id: String) -> [OutlineRow] {
            tree.children(of: id).flatMap { [$0] + below($0.id) }
        }
        return DeletedGroup(group: row, place: place, keptContents: keepingContents,
                            contents: keepingContents ? tree.children(of: row.id) : below(row.id),
                            workspace: tree.workspace(of: row.id), wasPrivate: wasPrivate)
    }

    /// Deletes a group, its contents with it or moved up to its parent in
    /// their order (spec §5.4), and returns what puts it back.
    func deleteGroup(_ row: OutlineRow, keepingContents: Bool) async -> DeletedGroup? {
        guard let deleted = Self.deletedGroup(row, keepingContents: keepingContents, in: tree,
                                              wasPrivate: isPrivate(row.id)) else { return nil }
        return await edit(["kind": keepingContents ? "removeKeepingChildren" : "remove", "id": row.id], side: side(of: row))
            ? deleted : nil
    }

    /// Undo of deleting a group: puts it back, as one write.
    @discardableResult
    func restore(_ deleted: DeletedGroup) async -> Bool {
        guard let ops = Self.restoreOps(deleted, in: tree, shown: browser.workspaceId) else { return false }
        return await edit(ops, side: Side(isPrivate: deleted.wasPrivate))
    }

    /// The ops that put `deleted` back into `tree`, or nil when the tree
    /// holds no place for it (`putBackOps`). A group deleted with its
    /// contents goes back as a closed row does. One that kept them is
    /// added again under its own id, with its name and look, and they go
    /// back into it from where they moved up to, those another device has
    /// since moved elsewhere left there.
    static func restoreOps(_ deleted: DeletedGroup, in tree: OutlineIndex, shown: String?) -> [[String: Any]]? {
        guard deleted.keptContents else {
            let ops = putBackOps([deleted.closed], in: tree, shown: shown).ops
            return ops.isEmpty ? nil : ops
        }
        let group = deleted.group
        guard let place = Returns(to: tree).place(deleted.place,
                                                  homes: [deleted.workspace, deleted.wasPrivate ? nil : shown])
        else { return nil }
        var ops = groupOps(group, parent: place.parent)
        let kept = deleted.contents.filter { tree.row($0.id)?.parentId == deleted.place.parent }
        var move: [String: Any] = ["kind": "moveNode", "id": group.id, "newParent": place.parent]
        move["before"] = place.previous
        // The contents sit where the group was, so it goes back ahead of
        // the first of them.
        move["after"] = kept.first?.id ?? place.next
        ops.append(move)
        for (index, row) in kept.enumerated() {
            var back: [String: Any] = ["kind": "moveNode", "id": row.id, "newParent": group.id]
            back["before"] = index > 0 ? kept[index - 1].id : nil
            ops.append(back)
        }
        return ops
    }

    /// The ops that add group `row` again under its own id, with its name
    /// and look, after `parent`'s last child.
    private static func groupOps(_ row: OutlineRow, parent: String) -> [[String: Any]] {
        var add: [String: Any] = ["kind": "addGroup", "parent": parent, "name": row.name, "id": row.id]
        add["icon"] = row.icon
        var ops = [add]
        if row.emoji != nil || row.color != nil {
            var look: [String: Any] = ["kind": "setAppearance", "id": row.id]
            look["emoji"] = row.emoji
            look["color"] = appearanceColor(row.color)
            ops.append(look)
        }
        return ops
    }

    /// Deletes a workspace and everything in it, and shows
    /// the next Workspace in the order.
    func deleteWorkspace(_ id: String) async {
        guard row(id)?.parentId == nil else { return }
        let order = workspaces.map(\.id)
        let next = order.firstIndex(of: id).flatMap { index in
            order.indices.contains(index + 1) ? order[index + 1] : (index > 0 ? order[index - 1] : nil)
        }
        if await edit(["kind": "remove", "id": id], side: side(of: id)), let next {
            browser.showWorkspace(next)
        }
    }

    /// Records where a tab's page went, so every device shows the tab at its
    /// new address and title. A title the page sets soon after its last
    /// is held back (`TitleHold`).
    func followNavigation(tabId: String, url: URL, title: String, trail: BorrowedTrail?,
                          isPrivate pagePrivate: Bool) async {
        // A private page whose tab has left the session writes nowhere:
        // its address would otherwise go to the synced tree.
        if pagePrivate, !isPrivate(tabId) { return }
        guard let row = row(tabId), ["http", "https"].contains(url.scheme ?? "") else { return }
        let address = url.absoluteString
        let named = Self.navigationName(row, url: url, title: title, holds: TitleHold.shared,
                                        holdsBack: !isPrivate(tabId))
        // A step back or forward to a page of the same address and title
        // still moves the lists.
        let moved = trail.map { row.url != address || $0 != BorrowedTrail(back: row.back, forward: row.forward) }
        guard let name = named ?? (moved == true ? row.name : nil) else { return }
        var op = Self.content(row, name: name, url: address)
        if let trail {
            op["back"] = trail.back.map { ["url": $0.url, "name": $0.name] }
            op["forward"] = trail.forward.map { ["url": $0.url, "name": $0.name] }
        }
        await edit(op, side: Side(isPrivate: pagePrivate))
    }

    /// Drops the page at `url` from every tab's Back and Forward lists, as a
    /// page deleted from history goes from every device's
    /// (`SvalHistorySync`'s `clearTrails` on the desktop). The private
    /// session's tabs and the user's go in a write each, since one batch
    /// never spans both trees.
    func dropFromTrails(_ url: String) async {
        let ops = Self.trailDrops(url, in: rows)
        let own = ops.filter { ($0["id"] as? String).map(isPrivate) == true }
        let synced = ops.filter { ($0["id"] as? String).map(isPrivate) != true }
        if !own.isEmpty { await edit(own, side: .private) }
        if !synced.isEmpty { await edit(synced, side: .shared) }
    }

    /// The `setContent` ops that drop `url` from the Back and Forward lists
    /// of each of `rows` that holds it.
    static func trailDrops(_ url: String, in rows: [OutlineRow]) -> [[String: Any]] {
        rows.compactMap { row -> [String: Any]? in
            guard let address = row.url,
                  row.back.contains(where: { $0.url == url }) || row.forward.contains(where: { $0.url == url })
            else { return nil }
            let kept = { (steps: [TrailStep]) in
                steps.filter { $0.url != url }.map { ["url": $0.url, "name": $0.name] }
            }
            var op = Self.content(row, name: row.name, url: address)
            op["back"] = kept(row.back)
            op["forward"] = kept(row.forward)
            return op
        }
    }

    /// The name tab `row` is written with now that its page is at `url`,
    /// titled `title`, or nil when nothing is written yet. `holdsBack` is
    /// false for the private session's tree, which is never written to the
    /// folder, so nothing of it is held.
    static func navigationName(_ row: OutlineRow, url: URL, title: String, holds: TitleHold,
                               holdsBack: Bool) -> String? {
        // A page reopened or put back from its saved state reports its
        // address before its title, and that empty title would replace the
        // name the tab had there.
        if title.isEmpty, row.url == url.absoluteString { return nil }
        let name = title.isEmpty ? url.absoluteString : title
        if row.url != url.absoluteString {
            // A new page's first title goes with its address at once.
            holds.forget(row.id)
        } else {
            guard name != (holds.pending[row.id] ?? row.name) else { return nil }
            if holdsBack, !holds.admit(row.id, name: name == row.name ? nil : name) { return nil }
            guard row.name != name else { return nil }
        }
        return name
    }

    /// A `setContent` op for tab `row`. The content group is written whole
    /// (`docs/host-contract.md` §3), so the icon and the local mark go back
    /// as the tree holds them.
    static func content(_ row: OutlineRow, name: String, url: String) -> [String: Any] {
        var op: [String: Any] = ["kind": "setContent", "id": row.id, "name": name, "url": url, "local": row.local]
        if let icon = row.icon { op["icon"] = icon }
        return op
    }

    /// The ops writing the titles `TitleHold` held back for `ids`, or for
    /// every tab, taking them from it.
    func heldTitleOps(_ ids: [String]? = nil) -> (ops: [[String: Any]], taken: [String: String]) {
        let taken = TitleHold.shared.take(ids)
        let ops = taken.compactMap { id, name -> [String: Any]? in
            guard let row = row(id), row.name != name, let url = row.url else { return nil }
            return Self.content(row, name: name, url: url)
        }
        return (ops, taken)
    }

    /// Writes the titles held back for `ids`, or for every tab.
    func writeHeldTitles(_ ids: [String]? = nil) async {
        let (ops, taken) = heldTitleOps(ids)
        guard !ops.isEmpty else { return }
        if !(await edit(ops, side: .shared)) { TitleHold.shared.putBack(taken) }
    }

    func row(_ id: String) -> OutlineRow? {
        tree.row(id)
    }

    /// The workspace `id` is in, or is.
    func workspace(of id: String) -> String? {
        tree.workspace(of: id)
    }

    /// Whether `workspace` can be deleted from this phone: never the last
    /// one, and never the phone's own, which it would only make again.
    /// Another device can delete that one.
    func canDelete(workspace: OutlineRow) -> Bool {
        workspaces.count > 1 && workspace.id != ownWorkspace?.id
    }

    /// The tabs in `workspace`, in tree order.
    func tabs(in workspace: String?) -> [OutlineRow] {
        guard let workspace else { return [] }
        return tree.tabs(in: workspace)
    }

    /// Sets a synced setting to `value`, a string or a Boolean, or resets it
    /// to its default when `value` is nil, as the desktop's pref would be
    /// set or cleared (settings-sync spec §3).
    func setSetting(_ key: String, to value: Any?) async {
        await setSettings([(key, value)])
    }

    /// Sets several synced settings in one write, as `setSetting` sets one.
    /// A setting named for a site that is reset has its node removed, so no
    /// copy keeps the site's name (settings-sync spec §4.4).
    func setSettings(_ changes: [(key: String, value: Any?)]) async {
        let removed = Set(changes.filter { $0.value == nil && SiteRules.namesSite($0.key) }.map(\.key))
        var ops = removed.isEmpty ? [] : await settingRemovals { key, _ in removed.contains(key) }
        for (key, value) in changes where !removed.contains(key) {
            var op: [String: Any] = ["kind": "setSetting", "key": key]
            if let value,
               let json = try? JSONSerialization.data(withJSONObject: value, options: .fragmentsAllowed) {
                op["valueJson"] = String(decoding: json, as: UTF8.self)
            }
            ops.append(op)
        }
        guard !ops.isEmpty else { return }
        await edit(ops, side: .shared, in: settingsDocument)
    }

    /// The ops removing the node of each setting the document holds that
    /// `removes` picks, by its key and whether it holds a value. `remove`
    /// refuses a node the document lacks, and a batch is all or nothing, so
    /// only a held setting gets one.
    private func settingRemovals(_ removes: (String, Bool) -> Bool) async -> [[String: Any]] {
        guard let held = await loadedSyncer()?.settingKeys() else { return [] }
        return held.filter { removes($0.key, $0.value) }.keys.sorted()
            .map { ["kind": "remove", "id": settingId(key: $0)] }
    }

    /// Removes each setting named for a site that the document holds with
    /// no value: one a build that wrote a removal as a reset left. The
    /// device that wrote it drops it at its next pass, as it drops a closed
    /// tab.
    func removeEmptySiteSettings() async {
        let ops = await settingRemovals { key, valued in !valued && SiteRules.namesSite(key) }
        guard !ops.isEmpty else { return }
        await edit(ops, side: .shared, in: settingsDocument)
    }

    /// Opens a link another app hands Sval, as its default browser, in a new
    /// tab in front, over setup if it shows. Sval's own extensions hand it
    /// a `SvalLink`: a shared address, or a new tab. It opens in the
    /// Workspace a Link Docking rule names, unless `docks` is false: a tab
    /// handed over from another device came from no app's link.
    func openIncoming(_ link: URL, docks: Bool = true) async {
        var url = link
        switch SvalLink(link) {
        case .open(let page): url = page
        case .newTab: return await openNewTabFromOutside(private: false)
        case .newPrivateTab: return await openNewTabFromOutside(private: true)
        case nil: break
        }
        guard Self.opensHere(url.absoluteString) else { return }
        linksArrived += 1
        settingUp = false
        setUpRequested = false
        // A link from another app means Sval is already the default browser.
        offeringDefaultBrowser = false
        await opening?.value
        // A syncer that loads only here has shown no tree, and a refresh
        // makes this phone's own Workspace when the tree lacks one.
        if await loadedSyncer() != nil, ownWorkspace == nil { await refreshRows() }
        if docks, let workspace = dockingWorkspace(for: url) {
            Diagnostics.log("links: a link from another app, docked by a rule")
            if await browser.openNewTab(url, in: workspace.id, side: .shared) {
                toasts.show(.docked(in: workspace.name) { [weak self] in self?.dockingSettingsAsked = true })
            }
            return
        }
        // A link no rule docks opens in this phone's own Workspace,
        // whichever Workspace is in front.
        guard let workspace = newTabWorkspace(from: nil) else { return }
        Diagnostics.log("links: a link from another app")
        await browser.openNewTab(url, in: workspace, side: .shared)
    }

    /// The synced list of Link Docking's rules (`SvalLinkRules.sys.mjs`).
    static let linkRulesKey = "browser.sval.links.rules"

    /// Whether Link Docking's rules apply on this device. This device's own,
    /// never synced, and on until the user turns it off.
    static let docksLinksKey = "linkDocking"

    var docksLinks: Bool {
        UserDefaults.standard.object(forKey: Self.docksLinksKey) as? Bool ?? true
    }

    /// The Workspace Link Docking opens `url` in: the first matching rule's
    /// that is still in the tree and isn't an agent's, as the desktop
    /// chooses it (`destinationChoices`). Nil with no such rule, or with
    /// Link Docking off on this device.
    private func dockingWorkspace(for url: URL) -> OutlineRow? {
        guard docksLinks, let rules = settings[Self.linkRulesKey] as? String else { return nil }
        return linkDockingWorkspaces(rulesJson: rules, url: url.absoluteString).lazy
            .compactMap { id in self.workspaces.first { $0.id == id && $0.agent == nil } }
            .first
    }

    /// Goes to the tab another iPhone or iPad handed over, as the desktop
    /// does (`SvalHandoff`): the same tab where the tree holds it, and one
    /// added under its id where this device hasn't synced it yet. A page that
    /// is no tab of the tree opens as a link from another app.
    func openHandoff(_ activity: NSUserActivity) async {
        guard let handoff = TabHandoff(activity) else {
            if let url = activity.webpageURL { await openIncoming(url, docks: false) }
            return
        }
        await opening?.value
        _ = await loadedSyncer()
        guard let id = handoff.id else { return await openIncoming(handoff.url, docks: false) }
        if row(id) == nil {
            if handoffOps(handoff, as: id) == nil { await sync() }
            if row(id) == nil, let ops = handoffOps(handoff, as: id) { await edit(ops, side: .shared) }
        }
        guard row(id)?.kind == .tab else { return await openIncoming(handoff.url, docks: false) }
        settingUp = false
        setUpRequested = false
        Diagnostics.log("handoff: a tab from another device")
        await browser.show(id, at: handoff.url, title: handoff.title)
    }

    /// The one write that adds a handed-over tab as `id`, with the Workspace
    /// and groups this device hasn't synced yet. Nil when its place is neither
    /// in the tree nor handed over with it, or is a Satellite Feed or an
    /// agent's Workspace.
    private func handoffOps(_ handoff: TabHandoff, as id: String) -> [[String: Any]]? {
        func takesTabs(_ holder: String?) -> Bool {
            guard let holder = holder.flatMap(row) else { return false }
            return holder.kind != .tab && holder.source == nil
                && workspace(of: holder.id).flatMap(row)?.agent == nil
        }
        guard let parent = handoff.parent, Self.opensHere(handoff.url.absoluteString) else { return nil }
        let missing = handoff.containers.filter { row($0.id) == nil }
        var added: Set<String> = []
        for container in missing {
            guard container.kind == .workspace || container.parent.map(added.contains) == true
                    || takesTabs(container.parent) else { return nil }
            added.insert(container.id)
        }
        guard added.contains(parent) || takesTabs(parent) else { return nil }
        let address = handoff.url.absoluteString
        var add: [String: Any] = ["kind": "addTab", "parent": parent, "id": id, "url": address,
                                  "name": handoff.title.isEmpty ? address : handoff.title]
        add["before"] = handoff.before
        add["after"] = handoff.after
        if handoff.isolated { add["isolated"] = true }
        return missing.flatMap(\.ops) + [add]
    }

    /// Opens the Launcher for a new tab, asked for from outside the browser:
    /// a Home Screen quick action, a shortcut or a control. A new tab opens
    /// in this phone's own Workspace, as a link from another app does, and a
    /// new private tab in the private session.
    func openNewTabFromOutside(private isPrivate: Bool) async {
        settingUp = false
        setUpRequested = false
        if isPrivate, !opened { hidesBrowserForPrivate = true }
        defer { hidesBrowserForPrivate = false }
        await opening?.value
        if isPrivate {
            guard await showPrivateSession() else { return }
        } else {
            guard let workspace = newTabWorkspace(from: nil) else { return }
            browser.showWorkspace(workspace)
        }
        Diagnostics.log("launch: a new \(isPrivate ? "private " : "")tab from outside")
        newTabAsked = true
    }

    /// Whether the phone can open `url`: a web address.
    nonisolated static func opensHere(_ url: String) -> Bool {
        guard let scheme = URL(string: url)?.scheme?.lowercased() else { return false }
        return scheme == "http" || scheme == "https"
    }

    var workspaces: [OutlineRow] {
        tree.tops.filter { !privateIds.contains($0.id) }
    }

    /// The Workspaces as the Workspace sheet's strip shows them: this
    /// phone's own, the user's, other devices', then each agent's.
    var workspaceSections: WorkspaceSections {
        let agents = workspaces.filter { $0.agent != nil }
        var seen = Set<String>()
        let names = agents.compactMap(agentName).filter { seen.insert($0).inserted }
        return WorkspaceSections(
            own: ownWorkspace,
            people: workspaces.filter { $0.agent == nil && $0.device == nil },
            devices: workspaces.filter { $0.agent == nil && isOtherDevices($0) },
            agents: names.map { name in (name, agents.filter { agentName($0) == name }) })
    }

    /// The colour token a Workspace's surfaces take: the private palette
    /// for the private session's, else the Workspace's own colour.
    func tint(of workspace: OutlineRow?) -> String? {
        guard let workspace else { return nil }
        return privateIds.contains(workspace.id) ? Theme.privateToken : workspace.color
    }

    func children(of id: String) -> [OutlineRow] {
        tree.children(of: id)
    }

    /// Closes a tab. Only a tab closes this way: groups and Workspaces are
    /// deleted by name on the desktop.
    @discardableResult
    func closeTab(_ row: OutlineRow) async -> Bool {
        await closeTabs([row])
    }

    /// Closes the tabs among `rows`, as one write.
    @discardableResult
    func closeTabs(_ rows: [OutlineRow]) async -> Bool {
        let tabs = rows.filter { $0.kind == .tab }
        guard !tabs.isEmpty else { return false }
        // The page goes before the edit drops the tab from the session's
        // ids, so nothing it reports later can be taken for the user's.
        for tab in tabs where isPrivate(tab.id) { browser.closePage(tab.id) }
        guard await edit(tabs.map { ["kind": "remove", "id": $0.id] } + splitShapeOps(leaving: tabs), side: side(of: tabs[0])) else {
            return false
        }
        for tab in tabs { TitleHold.shared.forget(tab.id) }
        return true
    }

    /// What keeps a split whole when `row` leaves it, as the desktop's
    /// panel writes it (`splitShapeOps`): a split left with one tab or none
    /// is separated, and one whose widths no longer fit goes back to equal
    /// widths.
    func splitShapeOps(leaving row: OutlineRow) -> [[String: Any]] {
        tree.splitShapeOps(leaving: row)
    }

    /// What keeps each split whole when `rows` leave it together: a split
    /// that itself leaves, or sits inside a row that does, goes with them.
    func splitShapeOps(leaving rows: [OutlineRow]) -> [[String: Any]] {
        tree.splitShapeOps(leaving: rows)
    }
}
