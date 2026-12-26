// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import WebKit

extension Browser {
    /// The jar page key `id`'s page belongs in: the private session's for a
    /// private tab's or pin's, and otherwise its Workspace's (isolated
    /// workspaces spec §2). nil while the tree holds no Workspace for it,
    /// as for a window a page opened before its tab is in the tree.
    func jar(for id: String) -> PageJar? {
        if model.isPrivate(id) { return .privateSession }
        guard let workspace = model.workspace(of: id) ?? Self.pinParts(id)?.workspace,
              let row = model.row(workspace) else { return nil }
        return .of(workspace: row)
    }

    /// The store of the jar `id`'s page belongs in, for a page on `side`.
    /// A private page's is the session's alone. A page of the user's with
    /// no Workspace in the tree yet gets the shared store, which
    /// `keepInJars` corrects once the tree gives the page one. Nil when the
    /// tree puts `id` on the other side, and no page is made.
    func pageStore(for id: String, side: Side) -> PageStore? {
        let jar = jar(for: id)
        switch side {
        case .private:
            guard jar == nil || jar == .privateSession else { return refuseStore() }
            return stores.store(for: .privateSession)
        case .shared:
            guard jar != .privateSession else { return refuseStore() }
            if jar == nil { Diagnostics.log("jars: a page was made with no Workspace in the tree") }
            return stores.store(for: jar ?? .shared)
        }
    }

    private func refuseStore() -> PageStore? {
        Diagnostics.log("jars: a page on one side of the private boundary was refused the other's store")
        return nil
    }

    /// The state kept for `id`, for a page made in `jar`. A state taken
    /// from a page in another jar is forgotten, so the page loads its
    /// address afresh, as a tab reopened in another jar does on the desktop
    /// (isolated workspaces spec §5).
    func takeSaved(_ id: String, in jar: PageJar) -> PageStates.Saved? {
        guard let saved = offloaded.take(id) else { return nil }
        guard saved.jar == jar else {
            offloaded.forget(id)
            return nil
        }
        return saved
    }

    /// Makes each page made in a jar other than the one it belongs in
    /// again, in its own: its Workspace was isolated or stopped being
    /// isolated, here or on another device, its tab moved to a Workspace
    /// with another jar, or a window a page opened was filed in one.
    /// WebKit fixes a page's store when the page is made, so the page is
    /// made afresh at the address it shows, without its own history, as
    /// the desktop reopens a tab in its Workspace's jar (isolated
    /// workspaces spec §5, §6). A page let go is made in its jar when it
    /// is next shown (`takeSaved`).
    func keepInJars() {
        var remade = 0
        for (id, page) in pages {
            guard let jar = jar(for: id), jar != page.store.jar else { continue }
            if let pin = pin(for: id) {
                remakePinWithoutHistory(id, pin, page)
            } else if let row = model.row(id), row.kind == .tab {
                remakeWithoutHistory(row, page, dropping: [], store: stores.store(for: jar),
                                     why: "its Workspace's jar changed")
            } else {
                closePage(id)
            }
            remade += 1
        }
        if remade > 0 { Diagnostics.log("jars: \(remade) page(s) made again in their Workspace's jar") }
    }

    /// Removes the store of every isolated jar the tree no longer names,
    /// with its cookies and site data: what the user deletes is gone, on
    /// this device whichever device deleted it (isolated workspaces spec
    /// §4). Called on every refresh, so a store a closing page held is
    /// removed at the next one.
    func pruneJars() {
        Task { await stores.prune { [weak self] in self?.storesInUse() } }
    }

    /// The identifiers of the stores the tree's isolated Workspaces and the
    /// live pages use, or nil before the tree is read: the phone always
    /// keeps a Workspace of its own, so a tree with none is one not read
    /// yet.
    func storesInUse() -> Set<UUID>? {
        let workspaces = model.workspaces
        guard model.treeStore.revision != nil, !workspaces.isEmpty else { return nil }
        let named = workspaces.compactMap { PageJar.of(workspace: $0).identifier }
        return Set(named + pages.values.compactMap(\.store.jar.identifier))
    }
}
