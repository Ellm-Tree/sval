// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AVFoundation
import Foundation
import Security
import Observation
import UIKit

extension AppModel {
    /// Clears what the app says about sync, for a new folder or key.
    func clearMessages() {
        message = nil
        passFailure = nil
        newerVersion = nil
        announcedNewer = []
    }

    /// Lets go of an outage seen before the app went to the background,
    /// and of what the app said about it.
    func forgetOutage() {
        guard unreachableSince != nil else { return }
        unreachableSince = nil
        if let passFailure, message == passFailure { message = nil }
        passFailure = nil
    }

    /// Starts a pass that nobody waits for, and every such pass starts
    /// here. Code that reads what a pass left awaits `sync()` itself.
    ///
    /// With no delay the pass starts at once, and a delayed one still
    /// waiting keeps its own deadline: an edit reaches the folder without
    /// waiting for the folder to go quiet, and the folder's changes are
    /// still read once they have settled. With a delay the pass starts
    /// once no later delayed request has come for `delay`, or `settleLimit`
    /// after the first of them, so a steady stream of requests never holds
    /// a pass off. `due`, asked as the pass would start, says whether it
    /// still runs.
    func passSoon(after delay: Duration = .zero, due: @escaping @MainActor () -> Bool = { true }) {
        guard delay > .zero else {
            Task { if due() { await sync() } }
            return
        }
        let now = ContinuousClock.now
        let first = firstChange ?? now
        firstChange = first
        let deadline = min(now + delay, first + Self.settleLimit)
        settling?.cancel()
        settling = Task { [weak self] in
            try? await Task.sleep(until: deadline, clock: .continuous)
            guard !Task.isCancelled, let self else { return }
            firstChange = nil
            if due() { await sync() }
        }
    }

    func sync() async {
        guard source != nil else {
            await loadedSyncer()?.useFolder(false)
            await loadedSyncer()?.ageCopiesFromBeforeUpdate()
            // No pass can run, so each Delete Page ends in the own copy.
            do {
                if let removed = try await loadedSyncer()?.finishDeletions(), removed > 0 { await refreshHistory() }
            } catch {
                Diagnostics.log("history: a deleted page's visits were not removed: \(Diagnostics.name(error))")
            }
            await removeEmptySiteSettings()
            newerVersion = nil
            announcedNewer = []
            return
        }
        guard stage == .ready, let syncer = await loadedSyncer(), source != nil,
              let key = secrets.syncKey()
        else { return }
        guard !syncing else {
            syncAgain = true
            return
        }
        syncing = true
        defer {
            syncing = false
            if syncAgain {
                syncAgain = false
                passSoon()
            }
        }
        // A pass that ends after the phone left the folder reports on a
        // folder it no longer uses.
        let from = source
        let crossed = crossings
        do {
            let report = try await syncer.sync(shared: sharedFolder(), syncKey: key, starting: starting)
            guard source == from else { return }
            if starting { starting = false }
            keepRenewedSignIn()
            Diagnostics.log("sync: merged \(report.merged), errors \(report.errors.count), unreadable \(report.unreadable.count), wrote \(report.wrote)")
            for problem in report.errors {
                Diagnostics.log("sync: a file of device \(problem.device.prefix(8)): \(problem.code ?? "unknown")")
            }
            lastSynced = .now
            unreachableSince = nil
            passFailure = nil
            // Another device's file that couldn't be read goes to the log
            // alone: every pass tries it again, and the user can't mend it.
            // A newer Sval's file is said, since updating this app fixes
            // it. Settings keeps the full sentence, which the toast is too
            // short for.
            let names = settings.reduce(into: [String: String]()) { names, setting in
                if setting.key.hasPrefix("sval.device.name."), let name = setting.value as? String {
                    names[String(setting.key.dropFirst("sval.device.name.".count))] = name
                }
            }
            let newer = NewerVersion.devices(in: report)
            let detail = NewerVersion.detail(devices: newer, names: names)
            if detail != newerVersion { newerVersion = detail }
            let announcement = NewerVersion.announcement(devices: newer, names: names, announced: announcedNewer)
            announcedNewer = announcement.announced
            if announcement.toast != message { message = announcement.toast }
        } catch SyncError.restoring {
            // The syncer that refused is being replaced, and the next pass
            // runs on the one that follows it.
            return
        } catch SyncError.ownFileUnreadable {
            guard source == from else { return }
            // The folder answered, and the syncer sets the file aside once
            // it has stayed unreadable (`ownFileSetAside`). Only Sval can
            // mend it, so it goes to the log alone.
            Diagnostics.log("sync: this device's own file in the folder is unreadable")
            forgetOutage()
        } catch {
            guard source == from else { return }
            Diagnostics.log("sync: failed \(Diagnostics.name(error))")
            // A lost connection is made again on the next pass.
            if error is ConnectorError {
                connected = nil
            }
            if crossed != crossings || UIApplication.shared.applicationState == .background {
                // Coming back runs a pass of its own (`RootView`).
                Diagnostics.log("sync: the app was in the background, so the failure is not counted")
            } else if (error as? ConnectorError)?.refusesSignIn == true {
                // The folder answered, and waiting mends nothing.
                unreachableSince = nil
                sayPassFailed(error)
            } else {
                let since = unreachableSince ?? .now
                unreachableSince = since
                let away = Date.now.timeIntervalSince(since)
                if away < 0 || away >= Self.unavailableAfter { sayPassFailed(error) }
            }
        }
        await refreshRows()
        // After the rows: a tab made afresh borrows its node's trail as the
        // pass left it.
        let deleted = await syncer.takeDeletedPages()
        if !deleted.isEmpty { browser.forgetPages(deleted) }
        await removeEmptySiteSettings()
        await refreshHistory()
    }

    private func sayPassFailed(_ error: Error) {
        let text = error.userMessage(or: "Sval can't sync right now and will keep trying.")
        passFailure = text
        if message != text { message = text }
    }

    /// Records a use of tab `id`, so a device that archives idle tabs keeps
    /// one used only here (idle-tab archive spec §4.1). The engine stamps a
    /// tab at most once an hour (`mark_used`), so this writes rarely, and
    /// the next pass carries it.
    /// A private tab's use is never recorded.
    func markUsed(_ id: String, side: Side) async {
        guard side == .shared, let syncer, row(id)?.kind == .tab,
              admits([["kind": "markUsed", "id": id]], side: side, in: workspacesDocument) else { return }
        do {
            try await syncer.edit(workspacesDocument, opsJson: #"[{"kind":"markUsed","id":"\#(id)"}]"#)
        } catch {
            Diagnostics.log("edit: a tab's use was not recorded: \(Diagnostics.name(error))")
        }
    }

    /// Gives back each tab another device's close took while it is in
    /// front here, under its own id, where Undo of a close puts a tab back
    /// (`Returns`): at its parent, or beside its split, while the tree
    /// holds that, and at the end of its Workspace otherwise. Every peer
    /// reads the node as news, so the tab returns on the device that
    /// closed it. Run by a refresh on what it read, while `rows` still
    /// shows the tree before it, and before `reconcile` lets the page go.
    /// A Workspace another device deleted takes its tabs with it. Returns
    /// whether it wrote, when the refresh reads again.
    private func keepTabsInFront(_ snapshot: Snapshot) async -> Bool {
        // A tab the user closed here stays closed, and a change of content
        // alone leaves every row where it was.
        guard snapshot.othersChanged, case .whole(_, let after) = snapshot.tree else { return false }
        let ops = Self.keptInFrontOps(tree, after: after, privateIds: privateIds, inFront: browser.isInFront)
        guard !ops.isEmpty, await write(ops, side: .shared, in: workspacesDocument) else { return false }
        Diagnostics.log("sync: kept \(ops.filter { $0["kind"] as? String == "addTab" }.count) tab(s) in front that another device closed")
        return true
    }

    /// The edits that give back each tab of `before` in front here, by
    /// `inFront`, that `after`, the outline a refresh read, no longer holds
    /// (`keepTabsInFront`).
    nonisolated static func keptInFrontOps(_ before: OutlineIndex, after: [OutlineRow], privateIds: Set<String>,
                                           inFront: (String) -> Bool) -> [[String: Any]] {
        let held = Set(after.map(\.id))
        let gone = before.rows.filter {
            $0.kind == .tab && !held.contains($0.id) && !privateIds.contains($0.id) && inFront($0.id)
        }
        guard !gone.isEmpty else { return [] }
        var returns = Returns(to: OutlineIndex(after))
        var ops: [[String: Any]] = []
        for tab in gone {
            guard let url = tab.url, let home = before.workspace(of: tab.id), held.contains(home),
                  let place = returns.place(closedPlace(of: tab, in: before), homes: [home])
            else { continue }
            ops += tabOps(tab, url: url, parent: place.parent, previous: place.previous, next: place.next)
            returns.put(tab.id, at: place)
        }
        return ops
    }

    @discardableResult
    func edit(_ op: [String: Any], side: Side, file: String = #fileID, function: String = #function,
              line: Int = #line) async -> Bool {
        await edit([op], side: side, file: file, function: function, line: line)
    }

    /// Every change the user makes, to any document, comes through here:
    /// applied as one batch, all of it or none, and shown at once. The pass
    /// that carries it to the shared folder runs behind it, since a pass can
    /// take seconds and nothing on screen waits for it. `side` is the side
    /// of the private boundary the change came from, and a change naming
    /// the other side's nodes is refused (`admits`).
    @discardableResult
    func edit(
        _ ops: [[String: Any]], side: Side, in document: String = workspacesDocument,
        file: String = #fileID, function: String = #function, line: Int = #line
    ) async -> Bool {
        if side == .private { return await editPrivate(ops, in: document) }
        // This change's own pass would take in what a connection brought,
        // and one refresh would show both: a tab in front that the other
        // device closed and one the user closes here would look alike.
        if document == workspacesDocument, let syncer = await loadedSyncer(), await syncer.arrivalsWait {
            await takeArrivals()
        }
        guard await write(ops, side: side, in: document, file: file, function: function, line: line) else {
            return false
        }
        await refreshRows()
        passSoon()
        return true
    }

    /// Applies `ops` to `document` as one batch, all of it or none, and
    /// returns whether it was applied. The caller shows the change and
    /// asks for the pass that carries it (`edit`). The documents it writes
    /// sync, so a private change is refused.
    func write(_ ops: [[String: Any]], side: Side, in document: String, file: String = #fileID,
               function: String = #function, line: Int = #line) async -> Bool {
        guard side == .shared, admits(ops, side: side, in: document), let syncer = await loadedSyncer() else {
            return false
        }
        // Titles held back go out with any other change to the tree, as
        // the desktop's flush carries them, ahead of it so a tab the
        // change removes still takes its title first.
        let (held, taken) = document == workspacesDocument ? heldTitleOps() : ([], [:])
        let ops = held + ops
        guard held.isEmpty || admits(ops, side: side, in: document) else {
            TitleHold.shared.putBack(taken)
            return false
        }
        let kind = ops.compactMap { $0["kind"] as? String }.joined(separator: "+")
        let started = ContinuousClock.now
        do {
            let json = try JSONSerialization.data(withJSONObject: ops)
            try await syncer.edit(document, opsJson: String(decoding: json, as: UTF8.self))
            if document == workspacesDocument || document == favoritesDocument {
                Diagnostics.tree("write \(document): \(Diagnostics.opsForLog(ops)) from \(function)@\(file)#\(line)")
            }
            Diagnostics.log("edit: \(document) \(kind) in \((ContinuousClock.now - started).components.attoseconds / 1_000_000_000_000_000 + (ContinuousClock.now - started).components.seconds * 1000) ms")
            // An edit says nothing of the folder, and clearing what a pass
            // said would have the next pass show it again.
            if message != nil, message != passFailure { message = nil }
        } catch {
            Diagnostics.log("edit: \(document) \(kind) failed \(Diagnostics.name(error))")
            message = error.userMessage(or: "Sval couldn't save that change. Try again.")
            TitleHold.shared.putBack(taken)
            return false
        }
        return true
    }

    /// What a refresh began from: the syncer, its documents' revisions,
    /// and the private session's document and revision.
    struct RefreshMark: Equatable {
        let syncer: ObjectIdentifier
        let revisions: Revisions
        let own: ObjectIdentifier?
        let ownRevision: UInt64?
    }

    private func refreshMark(_ syncer: Syncer) async -> RefreshMark {
        let revisions = await syncer.revisions()
        return RefreshMark(syncer: ObjectIdentifier(syncer), revisions: revisions,
                           own: privateDocument.map(ObjectIdentifier.init), ownRevision: privateDocument?.revision())
    }

    /// Reads the documents again and shows what changed. A refresh asked
    /// for while one runs waits for it, and runs again only if a document
    /// moved since that one began.
    func refreshRows() async {
        await refreshes.run(isDue: {
            guard let syncer else { return false }
            return await refreshMark(syncer) != refreshedFrom
        }, { [weak self] in
            guard let self else { return }
            let gaveBack = await refreshOnce()
            // Each is written with no refresh of its own, since one asked
            // for from this job would wait on the job, and one refresh
            // after them shows both.
            let roots = await keepFavoriteRoots()
            let own = await keepOwnWorkspace()
            if roots || own.wrote {
                await refreshOnce()
                if let show = own.show { browser.showWorkspace(show) }
            }
            if gaveBack || roots || own.wrote { self.passSoon() }
        })
        // Letting a feed item's page go edits the tree, and that edit's
        // refresh would wait on a refresh that ran it.
        if syncer != nil { await browser.offloadHiddenWorkspaces() }
    }

    /// One read of the documents, shown. Returns whether it gave a tab in
    /// front back (`keepTabsInFront`).
    @discardableResult
    private func refreshOnce() async -> Bool {
        guard let syncer else { return false }
        let refresh = Signposts.refresh.beginInterval("refreshRows")
        let outlining = Signposts.outline.beginInterval("outline")
        let listed = Dictionary(workspaces.map { ($0.id, $0.agent != nil) }, uniquingKeysWith: { a, _ in a })
        var snapshot = await syncer.snapshot(since: treeStore.revision, shown: listed, marks: marks)
        // A syncer that was replaced meanwhile holds another tree.
        let gaveBack = self.syncer === syncer ? await keepTabsInFront(snapshot) : false
        if gaveBack { snapshot = await syncer.snapshot(since: treeStore.revision, shown: listed, marks: marks) }
        refreshedFrom = RefreshMark(syncer: ObjectIdentifier(syncer), revisions: snapshot.revisions,
                                    own: privateDocument.map(ObjectIdentifier.init),
                                    ownRevision: privateDocument?.revision())
        let own = privateDocument?.outline() ?? []
        Signposts.outline.endInterval("outline", outlining)
        let assigning = Signposts.outline.beginInterval("rows")
        // Set only when changed: every view reading them redraws on each
        // set, and a refresh often changes nothing.
        let ownIds = Set(own.map(\.id))
        if ownIds != privateIds { privateIds = ownIds }
        var treeChange = TreeStore.Change.none
        var pinsChanged = false
        var markupMoved = false
        // A read from a syncer that was replaced meanwhile counts another
        // syncer's revisions. Nothing below waits before the last of the
        // read is in place, so no view sees part of it.
        if self.syncer === syncer {
            marks = snapshot.marks
            treeChange = treeStore.install(snapshot.tree, own: own)
            if treeChange != .none {
                reindexLauncher()
                browser.refreshBar()
                feeds.noteTree()
            }
            if let synced = snapshot.settings, !NSDictionary(dictionary: synced).isEqual(to: settings) {
                settings = synced
                browser?.applyMediaChoices()
            }
            if let read = snapshot.favorites {
                let marked = Self.markingPins(read)
                if marked != favorites { favorites = marked }
            }
            if let pages = snapshot.markupPages {
                markupPages = pages
                markupMoved = true
            }
            if let all = snapshot.pins {
                var pins: [String: [PinRow]] = [:]
                for workspace in workspaces where workspace.agent == nil {
                    // The phone opens web addresses only, so another device's pin
                    // at any other address gets no tile (pins spec §5, decision
                    // 1372).
                    pins[workspace.id] = all[workspace.id]?
                        .filter { $0.kind == "folder" || $0.url.map(Self.opensHere) ?? false }
                }
                if pins != pinsByWorkspace {
                    pinsByWorkspace = pins
                    pinsChanged = true
                }
            }
        }
        Signposts.outline.endInterval("rows", assigning, "\(self.rows.count) rows")
        let pages = Signposts.refresh.beginInterval("pages")
        // Which pages live follows the tree's tabs and the pins alone.
        if treeChange == .structure || pinsChanged {
            browser.reconcile()
            PagePreviews.shared.keep(only: Browser.pictured(rows, pins: pinsByWorkspace))
        }
        // A Workspace's isolation is a change of its row's content.
        if treeChange != .none || pinsChanged { browser.keepInJars() }
        // A copy that began empty names none of the folder's isolated
        // Workspaces until a pass has read the folder whole, and their
        // stores hold the user's sign-ins. With no folder, the tree is all
        // there is.
        if source == nil || !snapshot.awaitsFolder { browser.pruneJars() }
        updateDirect()
        if markupMoved { await browser.markupChanged() }
        Signposts.refresh.endInterval("pages", pages)
        Signposts.refresh.endInterval("refreshRows", refresh, "\(self.rows.count) rows")
        return gaveBack
    }

    /// The noted address whose notes the page at `address` shows
    /// (`Markup.match`), else `address` itself.
    func notedAddress(for address: String) -> String {
        Markup.match(address, in: markupPages) ?? address
    }

    /// The notes synced for the noted address `page`, replies included.
    func markup(page: String) async -> [Markup.Row] {
        guard let syncer else { return [] }
        return await syncer.markup(page: page)
    }

    /// `rows` with each one under the pins root marked a pin.
    private static func markingPins(_ rows: [Favorite]) -> [Favorite] {
        guard let root = rows.first(where: { $0.guid == pinsRoot })?.id else { return rows }
        let parents = Dictionary(rows.map { ($0.id, $0.parent) }, uniquingKeysWith: { first, _ in first })
        func under(_ id: String) -> Bool {
            var at = parents[id] ?? nil
            for _ in 0..<rows.count {
                guard let parent = at else { return false }
                if parent == root { return true }
                at = parents[parent] ?? nil
            }
            return false
        }
        return rows.map { row in
            var row = row
            row.pinned = under(row.id)
            return row
        }
    }

    /// Makes any root folder the favorites document lacks, and moves pins
    /// still carrying the old pin flag into the pins root, as the desktop
    /// does on start (`SvalFavoritesStore.start`, pins-root spec §8). A
    /// phone that starts syncing a folder has no roots until it makes them.
    /// Returns whether it wrote. Run by a refresh once it has read
    /// Favorites, one refresh at a time, so no two runs write the same
    /// roots.
    private func keepFavoriteRoots() async -> Bool {
        guard browsing else { return false }
        let missing = Self.rootGuids.filter { guid in !favorites.contains { $0.guid == guid } }
        let marked = favorites.contains(where: \.marked)
        guard !missing.isEmpty || marked else { return false }
        var ops: [[String: Any]] = missing.map {
            ["kind": "addFavorite", "favoriteKind": "folder", "guid": $0, "name": ""]
        }
        if marked { ops.append(["kind": "movePinsToRoot"]) }
        guard await write(ops, side: .shared, in: favoritesDocument) else { return false }
        Diagnostics.log("favorites: made \(missing.count) roots\(marked ? ", moved pins to their root" : "")")
        return true
    }

    /// Whether Settings offers Restore Sync Data From Before the Update: the
    /// own copy keeps this device's sync data from before the move to Loro.
    func hasDataFromBeforeUpdate() async -> Bool {
        await loadedSyncer()?.hasDataFromBeforeUpdate() ?? false
    }

    /// Restore Sync Data From Before the Update: the syncer puts each
    /// document back as it was before the update moved it to Loro, in the
    /// folder and the own copy (`Syncer.restoreFromBeforeUpdate`), and a new
    /// syncer loads from the own copy and moves each document to Loro
    /// again. The new syncer stands in for the desktop's restart, and
    /// nothing can refuse it: a load that fails is made again by the next
    /// call to `loadedSyncer`. Returns whether the restore was made.
    @discardableResult
    func restoreFromBeforeUpdate() async -> Bool {
        guard let old = await loadedSyncer() else { return false }
        do {
            let shared = source == nil ? nil : try await sharedFolder()
            try await old.restoreFromBeforeUpdate(shared: shared)
        } catch {
            Diagnostics.log("sync: the sync data from before the update was not restored: \(Diagnostics.name(error))")
            message = "Sval couldn't restore the sync data from before the update. Sval keeps syncing with your data from after the update."
            return false
        }
        Diagnostics.log("sync: the sync data from before the update was restored")
        if syncer === old { syncer = nil }
        do {
            syncer = try await Task.detached { [ownCopy = edges.ownCopy, secrets] in
                try Syncer.make(ownCopy: ownCopy, secrets: secrets)
            }.value
        } catch {
            syncerLoadFailed = true
            message = error.userMessage(or: Self.loadFailedText)
            return true
        }
        // The new syncer's revisions count afresh, and a read no newer than
        // the revision held is dropped (`TreeStore.install`).
        treeStore.reset()
        await refreshRows()
        await sync()
        return true
    }
}
