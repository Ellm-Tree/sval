// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// The revision of each document a refresh reads, taken in one hop.
struct Revisions: Equatable, Sendable {
    var workspaces: UInt64
    var settings: UInt64
    var favorites: UInt64
    var markup: UInt64
}

/// The revision each document beside the tree was last read at, so a
/// refresh reads one again only once it moved. Revisions count within one
/// `Syncer`'s documents, so a new syncer starts new marks.
struct ReadMarks {
    private var settings: UInt64?
    private var favorites: UInt64?
    private var markup: UInt64?
    private var pins: UInt64?
    /// The Workspaces the pins were read for, each with whether it is an
    /// agent's.
    private var pinsFor: [String: Bool]?

    func settingsDue(_ revisions: Revisions) -> Bool { settings != revisions.settings }

    func favoritesDue(_ revisions: Revisions) -> Bool { favorites != revisions.favorites }

    func markupDue(_ revisions: Revisions) -> Bool { markup != revisions.markup }

    /// Whether the favorites moved past the pins read, or the Workspaces
    /// they show in changed.
    func pinsDue(_ revisions: Revisions, for workspaces: [String: Bool]) -> Bool {
        pins != revisions.favorites || pinsFor != workspaces
    }

    /// Notes a read of the settings at `revisions`.
    mutating func noteSettings(_ revisions: Revisions) { settings = revisions.settings }

    mutating func noteFavorites(_ revisions: Revisions) { favorites = revisions.favorites }

    mutating func noteMarkup(_ revisions: Revisions) { markup = revisions.markup }

    mutating func notePins(_ revisions: Revisions, for workspaces: [String: Bool]) {
        pins = revisions.favorites
        pinsFor = workspaces
    }
}

/// Everything a refresh shows, read from a syncer's documents in one go,
/// so every part is of the same moment as the rest.
struct Snapshot {
    /// Whether the copy began empty and no pass has read a shared folder
    /// whole since (`Syncer.awaitsFolder`).
    let awaitsFolder: Bool
    let revisions: Revisions
    let tree: TreeRead
    /// Whether a change that was no edit of the user's here, a pass's merge
    /// or a connection's, reached the tree after the revision held.
    let othersChanged: Bool
    /// The Workspaces the tree holds once `tree` is installed, each with
    /// whether it is an agent's: what `pins` was read for.
    let workspaces: [String: Bool]
    /// Each of these four is read only when the marks given say it is due.
    let settings: [String: Any]?
    let favorites: [Favorite]?
    /// Every address with Markup Notes.
    let markupPages: [String]?
    /// The pins each of `workspaces` shows, by its id, in the row's order.
    let pins: [String: [PinRow]]?
    /// The marks given, with what this read noted.
    let marks: ReadMarks

    /// Reads the four documents. `held` is the revision the tree shown is
    /// at, and `shown` the Workspaces it holds, each with whether it is an
    /// agent's.
    init(workspaces: SvalDocument, settings: SvalDocument, favorites: SvalDocument, markup: SvalDocument,
         awaitsFolder: Bool, othersChanged: Bool, since held: UInt64?, shown: [String: Bool], marks: ReadMarks) {
        self.awaitsFolder = awaitsFolder
        self.othersChanged = othersChanged
        let revisions = Revisions(workspaces: workspaces.revision(), settings: settings.revision(),
                                  favorites: favorites.revision(), markup: markup.revision())
        self.revisions = revisions
        let tree = workspaces.treeRead(since: held)
        self.tree = tree
        var shown = shown
        switch tree {
        case .same:
            break
        case .rows(_, _, let rows):
            for row in rows where shown[row.id] != nil { shown[row.id] = row.agent != nil }
        case .whole(_, let rows):
            shown = Dictionary(rows.filter { $0.depth == 0 }.map { ($0.id, $0.agent != nil) },
                               uniquingKeysWith: { first, _ in first })
        }
        self.workspaces = shown
        var marks = marks
        if marks.settingsDue(revisions) {
            self.settings = settings.syncedSettings()
            marks.noteSettings(revisions)
        } else {
            self.settings = nil
        }
        if marks.favoritesDue(revisions) {
            self.favorites = favorites.favoriteRows()
            marks.noteFavorites(revisions)
        } else {
            self.favorites = nil
        }
        if marks.markupDue(revisions) {
            markupPages = markup.notedPages()
            marks.noteMarkup(revisions)
        } else {
            markupPages = nil
        }
        if marks.pinsDue(revisions, for: shown) {
            pins = favorites.pinsAll(workspaces: Array(shown.keys))
            marks.notePins(revisions, for: shown)
        } else {
            pins = nil
        }
        self.marks = marks
    }
}

extension SvalDocument {
    /// A settings document's settings, key to value. A setting reset to its
    /// default is left out.
    func syncedSettings() -> [String: Any] {
        guard let json = try? settingsJson(),
              let object = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any]
        else { return [:] }
        return object.filter { !($0.value is NSNull) }
    }

    /// Each setting a settings document holds a node for, by its key, with
    /// whether the node holds a value: one reset to its default holds none.
    func settingKeys() -> [String: Bool] {
        guard let json = try? settingsJson(),
              let object = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any]
        else { return [:] }
        return object.mapValues { !($0 is NSNull) }
    }

    /// Every address a markup document holds Markup Notes for.
    func notedPages() -> [String] {
        let json = (try? markupPagesJson()) ?? "[]"
        let rows = (try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [[String: Any]]) ?? []
        return rows.compactMap { $0["page"] as? String }
    }

    /// A favorites document's favorites, folders and separators, as the
    /// desktop's store reads them.
    func favoriteRows() -> [Favorite] {
        guard let json = try? favoritesJson() else { return [] }
        return (try? JSONDecoder().decode([Favorite].self, from: Data(json.utf8))) ?? []
    }
}
