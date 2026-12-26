// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import AVFoundation
import Foundation
import Security
import Observation
import UIKit

/// Which side of the private boundary a change is on: the user's
/// Workspaces, which sync, or the private session, held in memory alone.
/// The caller names it from where the change came from: the page, the
/// Launcher or the row a menu acts on.
enum Side: Sendable, Hashable {
    case shared
    case `private`

    init(isPrivate: Bool) {
        self = isPrivate ? .private : .shared
    }
}

extension AppModel {
    /// The site rules a tab's pages take: a private tab's carry the
    /// session's own choices.
    func siteRules(private isPrivate: Bool) -> SiteRules {
        SiteRules(settings: settings, session: isPrivate ? privateMedia : nil,
                  sessionProtections: isPrivate ? privateProtections : nil)
    }

    /// Turns protections `on` for `name` in the private session's tabs.
    func setPrivateProtections(_ name: String, on: Bool) {
        privateProtections = siteRules(private: true).sessionProtectionsChange(for: name, on: on)
    }

    /// Gives `name` the video and audio choice `choice` for the private
    /// session's tabs.
    func setPrivateMedia(_ name: String, to choice: SiteRules.Media) {
        privateMedia = siteRules(private: true).sessionMediaChange(for: name, to: choice)
        browser.applyMediaChoices()
    }

    func isPrivate(_ id: String) -> Bool {
        privateIds.contains(id) || Browser.pinParts(id).map { privateIds.contains($0.workspace) } == true
    }

    /// Opens the private session, if none is open, and returns its
    /// Workspace.
    func openPrivateSession() async -> String? {
        if let privateWorkspace { return privateWorkspace }
        let document = SvalDocument()
        privateDevice = Data((0..<16).map { _ in UInt8.random(in: 0...255) })
        let id = UUID().uuidString.lowercased()
        let ops: [[String: Any]] = [["kind": "addWorkspace", "name": "Private", "id": id]]
        do {
            let json = try JSONSerialization.data(withJSONObject: ops)
            try document.applyBatch(opsJson: String(decoding: json, as: UTF8.self), deviceId: privateDevice,
                                    now: privateClock.now())
        } catch {
            Diagnostics.debug("private: the session did not open: \(Diagnostics.name(error))")
            return nil
        }
        privateDocument = document
        privateWorkspace = id
        Diagnostics.debug("private: a session opened")
        await refreshRows()
        return id
    }

    /// Shows the private session, opening it first if none is open. A
    /// session with no tabs shows the private home behind the bar, and its
    /// first tab is the first page opened from there.
    @discardableResult
    func showPrivateSession() async -> Bool {
        guard let workspace = await openPrivateSession() else { return false }
        browser.showWorkspace(workspace)
        return true
    }

    /// Ends the private session: its tree, its pages and its WebKit store
    /// go, and nothing of it remains.
    func endPrivateSession() async {
        guard privateWorkspace != nil else { return }
        browser.endPrivateSession(privateIds)
        privateDocument = nil
        privateWorkspace = nil
        privateDevice = Data()
        privateMedia = [:]
        privateProtections = [:]
        Diagnostics.debug("private: the session ended")
        await refreshRows()
    }

    /// The side of the boundary `row` is on, for a change a menu or a
    /// sheet makes to the row it was opened on.
    func side(of row: OutlineRow) -> Side {
        side(of: row.id)
    }

    /// The side of the boundary node `id` is on.
    func side(of id: String) -> Side {
        Side(isPrivate: isPrivate(id))
    }

    /// The keys of an op that name a node.
    private static let nodeKeys = ["id", "parent", "newParent", "before", "after"]

    /// Whether `ops` may be written to `document` as a change on `side`.
    /// Every node a change on the user's side names is outside the private
    /// session. Every node a private change names is the session's or new,
    /// and only the Workspaces' tree has a private copy. A change on a side
    /// that is gone, or whose nodes are the other side's, is refused whole,
    /// as the desktop refuses moves between a private window and any other.
    /// Both writers of the documents, `write` and `editPrivate`, ask it
    /// first.
    func admits(_ ops: [[String: Any]], side: Side, in document: String) -> Bool {
        let named = ops.flatMap { op in Self.nodeKeys.compactMap { op[$0] as? String } }
        let admitted = switch side {
        case .shared:
            !named.contains(where: isPrivate)
        case .private:
            document == workspacesDocument && privateDocument != nil
                && named.allSatisfy { privateIds.contains($0) || row($0) == nil }
        }
        if !admitted {
            Diagnostics.log("private: a \(side == .private ? "private" : "synced") change naming the other side was refused")
        }
        return admitted
    }

    /// Applies a change to the private session's tree. Nothing is synced
    /// or saved.
    func editPrivate(_ ops: [[String: Any]], in document: String = workspacesDocument) async -> Bool {
        guard let privateDocument, admits(ops, side: .private, in: document) else { return false }
        do {
            let json = try JSONSerialization.data(withJSONObject: ops)
            try privateDocument.applyBatch(opsJson: String(decoding: json, as: UTF8.self), deviceId: privateDevice,
                                           now: privateClock.now())
        } catch {
            Diagnostics.debug("private: a change was refused: \(Diagnostics.name(error))")
            return false
        }
        await refreshRows()
        return true
    }

    static let keyUnconfirmedKey = "syncKeyUnconfirmed"

    static let startingKey = "startingFolder"
}
