// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// Markup Notes on the iPhone (markup spec §8.1): the notes the `markup`
/// document holds for a page, read as the desktop's store reads them
/// (`SvalMarkupStore.markup`), and the changes the phone makes to them.
/// Records are W3C annotations, kept as the JSON objects the engine holds,
/// so a note kept from a link goes into the document whole.
enum Markup {
    /// The document markup syncs in (`MARKUP_DOCUMENT` on the desktop).
    static let document = "markup"
    /// The synced setting holding the user's author id
    /// (`SvalMarkup.AUTHOR_PREF`).
    static let authorSetting = "browser.sval.markup.author"
    /// The synced setting that shows or hides markup on every page
    /// (`SvalMarkupUI.SHOWN_PREF`), on unless set.
    static let shownSetting = "browser.sval.markup.shown"

    static let open = "open"
    static let done = "done"

    /// The longest text a note holds (`SvalMarkupRecord.MAX_TEXT`).
    static let maxText = 10_000
    /// The synced setting holding the user's Sval Card (`SvalCard`).
    static let cardSetting = "browser.sval.card"
    static let w3cContext = "http://www.w3.org/ns/anno.jsonld"
    static let svalContext = "https://ns.sval.app/markup.jsonld"

    /// An author id as the desktop mints one (`SvalMarkup.AUTHOR_ID`).
    static func isAuthorId(_ id: String) -> Bool {
        id.wholeMatch(of: #/urn:uuid:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/#) != nil
    }

    /// The user as a reply's `creator`, from the synced settings: their
    /// author id, and their Sval Card's title and seed when they have a
    /// Card (`SvalMarkup.currentAuthor`). Nil while no author id has
    /// synced.
    static func creator(_ settings: [String: Any]) -> [String: Any]? {
        guard let id = settings[authorSetting] as? String, isAuthorId(id) else { return nil }
        var creator: [String: Any] = ["id": id, "type": "Person"]
        if let json = settings[cardSetting] as? String,
           let card = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any],
           let title = card["title"] as? String, let seed = card["seed"] as? Int {
            creator["nickname"] = title
            creator["sval:seed"] = seed
        }
        return creator
    }

    /// The batch that adds a reply to note `note`: words, a to-do's state,
    /// or both, as the user, so nobody edits another's record
    /// (`SvalMarkupStore.reply`).
    static func reply(to note: String, text: String = "", status: String? = nil, page: String,
                      creator: [String: Any], at now: Date = .now) -> [[String: Any]] {
        let id = UUID().uuidString.lowercased()
        let at = now.formatted(Date.ISO8601FormatStyle(includingFractionalSeconds: true))
        var record: [String: Any] = [
            "@context": [w3cContext, svalContext], "id": "urn:uuid:\(id)", "type": "Annotation",
            "created": at, "modified": at, "creator": creator, "motivation": "replying",
            "target": "urn:uuid:\(note)",
        ]
        let body = plainText(text)
        if !body.isEmpty { record["body"] = ["type": "TextualBody", "value": body, "format": "text/plain"] }
        if let status, status == open || status == done { record["sval:status"] = status }
        guard body.isEmpty == false || record["sval:status"] != nil,
              let data = try? JSONSerialization.data(withJSONObject: record) else { return [] }
        return [["kind": "addMarkupNote", "id": id, "page": page, "parent": note,
                 "annotationJson": String(decoding: data, as: UTF8.self)]]
    }

    /// A stored note's record on page `page`, as the desktop's store
    /// reads it (`target.source`), for a link or file to name the page.
    static func onPage(_ record: [String: Any], page: String) -> [String: Any] {
        guard record["motivation"] as? String != "replying" else { return record }
        var out = record
        var target = out["target"] as? [String: Any] ?? [:]
        target["source"] = page
        out["target"] = target
        return out
    }

    /// The batch that puts a deleted note back with its replies, as the
    /// document held them, for Undo.
    static func restoring(_ note: Note, page: String) -> [[String: Any]] {
        func json(_ record: [String: Any]) -> String? {
            (try? JSONSerialization.data(withJSONObject: record)).map { String(decoding: $0, as: UTF8.self) }
        }
        guard let own = json(note.stored) else { return [] }
        var add: [String: Any] = ["kind": "addMarkupNote", "id": note.id, "page": page, "annotationJson": own]
        if let offset = note.offset { add["offset"] = ["x": offset.x, "y": offset.y] }
        var ops = [add]
        for reply in note.replies {
            guard let record = json(reply.record) else { continue }
            let parent = (reply.record["target"] as? String)?.replacingOccurrences(of: "urn:uuid:", with: "") ?? note.id
            ops.append(["kind": "addMarkupNote", "id": reply.id, "page": page, "parent": parent,
                        "annotationJson": record])
        }
        return ops
    }

    /// A note of the page's own, with its thread.
    struct Note: Identifiable {
        let id: String
        /// Its record as its thread leaves it: pinned where the latest
        /// reply that moved it put it.
        let record: [String: Any]
        /// Its record as the document holds it, which an undone delete
        /// writes back.
        let stored: [String: Any]
        /// Where its card sits from its anchor, in CSS pixels.
        let offset: CGPoint?
        /// The to-do's state, `open` or `done`, or nil for a note that
        /// is not a to-do.
        let todo: String?
        /// Whether the user wrote it.
        let own: Bool
        /// Whether it came from a link and is not kept yet.
        let fromLink: Bool
        let replies: [Reply]

        var shared: Bool { record["sval:shared"] as? Bool == true }
        var text: String { Markup.text(of: record) }
        var selectors: [[String: Any]] {
            ((record["target"] as? [String: Any])?["selector"] as? [[String: Any]]) ?? []
        }
        var created: Date? { Markup.date(record["created"]) }
        /// Who wrote it, as the note claims.
        var author: String { Markup.author(of: record) }
        /// The app an agent that wrote it named (`sval:app`). A link only
        /// claims who wrote its notes, so a shared note shows no app's mark
        /// (markup spec §7.2).
        var app: String? {
            fromLink || shared ? nil : (record["creator"] as? [String: Any])?["sval:app"] as? String
        }

        /// The section of the list the note goes in, as the desktop's
        /// sidebar sorts them (`sectionOf`).
        var section: Section {
            if todo == Markup.done { return .done }
            if todo != nil { return .todo }
            return text.isEmpty ? .highlight : .comment
        }

        /// What a list row says of the note (`excerptOf`).
        var excerpt: String {
            if !text.isEmpty { return text }
            if let quote = selectors.first(where: { $0["type"] as? String == "TextQuoteSelector" })?["exact"]
                as? String { return "“\(quote)”" }
            if let label = (record["target"] as? [String: Any])?["sval:label"] as? String { return label }
            return selectors.isEmpty ? "Note on the page" : "Part of the page"
        }
    }

    struct Reply: Identifiable {
        let id: String
        let record: [String: Any]
        let own: Bool

        var text: String { Markup.text(of: record) }
        var author: String { Markup.author(of: record) }
        var created: Date? { Markup.date(record["created"]) }
        var status: String? { record["sval:status"] as? String }
        /// The app an agent that wrote it named, none for a reply a link
        /// brought, which only claims who wrote it.
        var app: String? {
            record["sval:shared"] as? Bool == true ? nil : (record["creator"] as? [String: Any])?["sval:app"] as? String
        }
    }

    enum Section: CaseIterable {
        case todo, comment, highlight, done

        /// The desktop sidebar's heading for it.
        var title: String {
            switch self {
            case .todo: "To-dos"
            case .comment: "Comments"
            case .highlight: "Highlights"
            case .done: "Completed To-dos"
            }
        }
    }

    /// One row of `SvalDocument.markupJson`.
    struct Row {
        let id: String
        let replyTo: String?
        let annotation: [String: Any]
        let offset: CGPoint?
        let contentAt: Double
    }

    /// The rows of `SvalDocument.markupJson`'s answer, none for an answer
    /// that doesn't read.
    static func rows(_ json: String) -> [Row] {
        guard let list = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [[String: Any]] else {
            return []
        }
        return list.compactMap { row in
            guard let id = row["id"] as? String else { return nil }
            let offset = (row["offset"] as? [String: Any]).flatMap { o -> CGPoint? in
                guard let x = o["x"] as? Double, let y = o["y"] as? Double else { return nil }
                return CGPoint(x: x, y: y)
            }
            return Row(id: id, replyTo: row["replyTo"] as? String,
                       annotation: row["annotation"] as? [String: Any] ?? [:],
                       offset: offset, contentAt: (row["contentAt"] as? Double) ?? 0)
        }
    }

    /// A page's notes from its rows, each with its thread, as the
    /// desktop's store reads them (`SvalMarkupStore.#read`). `author` is
    /// the user's author id, nil while none has synced.
    static func notes(_ rows: [Row], author: String?) -> [Note] {
        var repliesTo: [String: [Row]] = [:]
        for row in rows {
            if let to = row.replyTo { repliesTo[to, default: []].append(row) }
        }
        // Every node under a note is in its one thread, so a reply to a
        // reply is listed beside the rest, in the order they were written.
        func thread(of id: String) -> [Row] {
            var out: [Row] = []
            var seen: Set<String> = []
            func walk(_ at: String) {
                for row in repliesTo[at] ?? [] where seen.insert(row.id).inserted {
                    out.append(row)
                    walk(row.id)
                }
            }
            walk(id)
            return out.sorted { $0.contentAt < $1.contentAt }
        }
        return rows.filter { $0.replyTo == nil }.map { row in
            let replies = thread(of: row.id)
            return Note(
                id: row.id, record: movedBy(row.annotation, replies.map(\.annotation)), stored: row.annotation,
                offset: row.offset,
                todo: todoState(row.annotation, replies.map(\.annotation)),
                own: isOwn(row.annotation, author: author), fromLink: false,
                replies: replies.map { Reply(id: $0.id, record: $0.annotation, own: isOwn($0.annotation, author: author)) })
        }
    }

    /// Whether the user wrote `record`: its creator is the user's author
    /// id, and it came from none of the links the user kept. A link can
    /// claim any author id, so a note from one is someone else's
    /// (`SvalMarkup.isOwn`).
    static func isOwn(_ record: [String: Any], author: String?) -> Bool {
        guard let author, !author.isEmpty else { return false }
        return (record["creator"] as? [String: Any])?["id"] as? String == author
            && record["sval:shared"] as? Bool != true
    }

    /// A to-do's state: the state the latest reply carrying one sets, else
    /// the to-do's own; nil for a note that is not a to-do
    /// (`SvalMarkup.todoState`).
    static func todoState(_ record: [String: Any], _ replies: [[String: Any]]) -> String? {
        guard let own = record["sval:status"] as? String, own == open || own == done else { return nil }
        var state = own
        for reply in replies {
            if let set = reply["sval:status"] as? String, set == open || set == done { state = set }
        }
        return state
    }

    /// A note pinned where the latest reply carrying `sval:anchor` moved it
    /// (`SvalMarkup.movedBy`).
    static func movedBy(_ record: [String: Any], _ replies: [[String: Any]]) -> [String: Any] {
        var anchor: [String: Any]?
        for reply in replies {
            if let moved = reply["sval:anchor"] as? [String: Any],
               let selector = moved["selector"] as? [Any], !selector.isEmpty { anchor = moved }
        }
        guard let anchor else { return record }
        var target = record["target"] as? [String: Any] ?? [:]
        target["selector"] = anchor["selector"]
        target["sval:label"] = (anchor["sval:label"] as? String).map { String(plainText($0).prefix(80)) }
        var out = record
        out["target"] = target
        return out
    }

    static func text(of record: [String: Any]) -> String {
        (record["body"] as? [String: Any])?["value"] as? String ?? ""
    }

    static func author(of record: [String: Any]) -> String {
        (record["creator"] as? [String: Any])?["nickname"] as? String ?? ""
    }

    static func date(_ value: Any?) -> Date? {
        guard let text = value as? String else { return nil }
        let withFraction = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
        return (try? Date(text, strategy: withFraction)) ?? (try? Date(text, strategy: .iso8601))
    }

    /// The characters a note's text drops, as they could make it misread:
    /// controls other than tab and line feed, and the bidirectional
    /// overrides and isolates (`SvalMarkupRecord.UNSAFE_CHARACTERS`).
    static func plainText(_ text: String) -> String {
        let kept = text.unicodeScalars.filter { scalar in
            let v = scalar.value
            if v <= 0x08 || (0x0B...0x1F).contains(v) || (0x7F...0x9F).contains(v) { return false }
            if (0x202A...0x202E).contains(v) || (0x2066...0x2069).contains(v) { return false }
            return true
        }
        return String(String.UnicodeScalarView(kept)).prefix(maxText).description
    }

    // MARK: - The page

    /// The address a page's notes are kept under on the desktop
    /// (`SvalMarkupParent.pageAddress`): the page's address without its
    /// credentials, its fragment directive, a fragment that names one of the
    /// page's elements, or an empty fragment. Only a web page takes markup.
    static func page(of url: URL, fragmentNamesElement: Bool) -> String? {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              ["http", "https"].contains(parts.scheme?.lowercased() ?? "") else { return nil }
        parts.user = nil
        parts.password = nil
        if let fragment = parts.percentEncodedFragment {
            let own = fragment.components(separatedBy: ":~:").first ?? ""
            parts.percentEncodedFragment = own.isEmpty || fragmentNamesElement ? nil : own
        }
        return parts.string
    }

    /// The noted address in `pages` the page at `page` shows the notes of:
    /// the same address, else the one that leaves out the most of the
    /// page's query parameters and differs in nothing else. The desktop
    /// keeps a page's notes under its address without the tracking
    /// parameters Firefox's strip-on-share lists name, which the phone
    /// lacks, so the phone takes a noted address whose every parameter the
    /// page has as that page's.
    static func match(_ page: String, in pages: [String]) -> String? {
        if pages.contains(page) { return page }
        guard let here = URLComponents(string: page) else { return nil }
        let items = here.percentEncodedQueryItems ?? []
        var best: (page: String, kept: Int)?
        for candidate in pages {
            guard let there = URLComponents(string: candidate),
                  there.scheme == here.scheme, there.host == here.host, there.port == here.port,
                  there.percentEncodedPath == here.percentEncodedPath,
                  there.percentEncodedFragment == here.percentEncodedFragment else { continue }
            let kept = there.percentEncodedQueryItems ?? []
            guard kept.count < items.count, isOrderedSubset(kept, of: items) else { continue }
            if best.map({ kept.count > $0.kept }) ?? true { best = (candidate, kept.count) }
        }
        return best?.page
    }

    /// Whether `part` is `whole` with some items left out, in order.
    private static func isOrderedSubset(_ part: [URLQueryItem], of whole: [URLQueryItem]) -> Bool {
        var at = whole.makeIterator()
        return part.allSatisfy { item in
            while let next = at.next() { if next == item { return true } }
            return false
        }
    }

    // MARK: - Changes

    /// The batch that removes note `id` with its replies, and the page's
    /// node with its last note (`SvalMarkupStore.remove`).
    static func removal(of id: String, from notes: [Note], page: String) throws -> [[String: Any]] {
        var ops: [[String: Any]] = [["kind": "remove", "id": id]]
        if !notes.contains(where: { $0.id != id && !$0.fromLink }) {
            ops.append(["kind": "remove", "id": try markupPageId(page: page)])
        }
        return ops
    }

    /// The batch that keeps notes shared in a link (markup spec §7.2): a
    /// note the page lacks is added, someone else's that the page holds
    /// takes the newer of the two, and replies attach to their threads
    /// (`SvalMarkupStore.keep`).
    static func keeping(_ shared: [Note], into stored: [Note], page: String) -> [[String: Any]] {
        var have: [String: (record: [String: Any], own: Bool)] = [:]
        for note in stored {
            have[note.id] = (note.record, note.own)
            for reply in note.replies { have[reply.id] = (reply.record, reply.own) }
        }
        var ops: [[String: Any]] = []
        func put(_ id: String, _ record: [String: Any], _ extra: [String: Any]) {
            guard let data = try? JSONSerialization.data(withJSONObject: storedRecord(record)) else { return }
            let json = String(decoding: data, as: UTF8.self)
            if let held = have[id] {
                guard !held.own, let new = date(record["modified"]), let old = date(held.record["modified"]),
                      new > old else { return }
                ops.append(["kind": "setMarkupNote", "id": id, "annotationJson": json])
            } else {
                ops.append(["kind": "addMarkupNote", "id": id, "page": page, "annotationJson": json]
                    .merging(extra) { a, _ in a })
            }
        }
        for note in shared {
            put(note.id, note.record, note.offset.map { ["offset": ["x": $0.x, "y": $0.y]] } ?? [:])
            for reply in note.replies {
                let to = (reply.record["target"] as? String)?.replacingOccurrences(of: "urn:uuid:", with: "")
                put(reply.id, reply.record, to.map { ["parent": $0] } ?? [:])
            }
        }
        return ops
    }

    /// A shared note's record as the store keeps it: without its page,
    /// which the page node holds, and marked shared for good
    /// (`SvalMarkup.storedRecord`).
    static func storedRecord(_ record: [String: Any]) -> [String: Any] {
        var out = record
        out["sval:shared"] = true
        if out["motivation"] as? String != "replying", var target = out["target"] as? [String: Any] {
            target["source"] = nil
            out["target"] = target
        }
        return out
    }
}
