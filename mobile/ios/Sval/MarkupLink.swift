// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Compression
import Foundation

/// Markup Notes in a link (markup spec §7): a port of the desktop's
/// `SvalMarkupShare.unpack`, `checked` and `recordsOf`. The notes travel in
/// the `sval=` part of the address's fragment directive, as a compact JSON
/// array, deflated and base64url-encoded:
///
///     [1, authors, notes]
///     author: [id, kind, nickname, seed, app]  kind 0 a person, 1 an agent
///     note:   [id, author, created, modified, anchor, text, status, offset,
///              replies]
///     anchor: null for the page, [0, exact, prefix, suffix, start] for text,
///             [1, css, label] for an element
///     reply:  [id, author, created, modified, text, status, to]
///
/// A link comes from anyone, so nothing in it is taken on trust: inflating
/// stops at a fixed size, every count and length is checked as the desktop
/// checks it, and a payload that fails any check is refused whole.
enum MarkupLink {
    /// A link's address split from the notes it carries.
    struct Split {
        /// The address without its fragment directive.
        let address: URL
        let packed: String
    }

    /// A web page's `url` without the notes its fragment directive carries,
    /// and the notes, or nil when it carries none
    /// (`SvalMarkupParent.sharedNotesIn`).
    static func split(_ url: URL) -> Split? {
        guard var parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              ["http", "https"].contains(parts.scheme?.lowercased() ?? ""),
              let fragment = parts.percentEncodedFragment,
              let marker = fragment.range(of: ":~:") else { return nil }
        let own = String(fragment[..<marker.lowerBound])
        let directives = fragment[marker.upperBound...].components(separatedBy: "&")
        guard let notes = directives.first(where: { $0.hasPrefix("\(directive)=") }) else { return nil }
        // The link's text directives go too: WebKit would draw its own
        // highlight over each, which the page's notes draw already, and
        // Sval scrolls to the notes itself.
        parts.percentEncodedFragment = own.isEmpty ? nil : own
        guard let address = parts.url else { return nil }
        return Split(address: address, packed: String(notes.dropFirst(directive.count + 1)))
    }

    /// The name of the fragment directive's part that holds the notes.
    static let directive = "sval"

    private static let version = 1
    /// The most bytes a payload inflates to before it is refused.
    static let maxInflated = 512 * 1024
    /// The most characters of base64url read: four times the longest link
    /// the desktop's Share copies.
    static let maxPacked = 4 * 4000
    private static let maxAuthors = 100
    private static let maxNotes = 500
    private static let maxReplies = 2000
    private static let maxQuote = Markup.maxText
    private static let maxContext = 64
    private static let maxSelector = 2000
    private static let maxLabel = 80
    private static let maxNickname = 80
    private static let maxOffset = 100_000.0

    struct Refused: Error {}

    /// The notes packed in `packed`, as the page's notes are read, each
    /// marked shared and from a link, for the page `page`.
    static func notes(_ packed: String, page: String) throws -> [Markup.Note] {
        try recordsOf(checked(unpack(packed)), page: page)
    }

    /// Inflates and parses the `sval=` value of a link.
    static func unpack(_ packed: String) throws -> Any {
        guard !packed.isEmpty, packed.utf16.count <= maxPacked,
              let bytes = base64URLDecoded(packed) else { throw Refused() }
        let inflated = try inflate(bytes)
        guard String(data: inflated, encoding: .utf8) != nil,
              let parsed = try? JSONSerialization.jsonObject(with: inflated, options: [.fragmentsAllowed])
        else { throw Refused() }
        return parsed
    }

    /// base64url without padding, as the desktop writes it; padding is
    /// ignored.
    static func base64URLDecoded(_ text: String) -> Data? {
        var b64 = text.replacingOccurrences(of: "=", with: "")
        guard b64.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }) else {
            return nil
        }
        b64 = b64.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        if b64.count % 4 == 1 { return nil }
        b64 += String(repeating: "=", count: (4 - b64.count % 4) % 4)
        return Data(base64Encoded: b64)
    }

    /// Raw DEFLATE (RFC 1951), which the desktop's `deflate-raw` streams
    /// write and `COMPRESSION_ZLIB` reads, stopped at `maxInflated` bytes.
    static func inflate(_ input: Data) throws -> Data {
        let stream = UnsafeMutablePointer<compression_stream>.allocate(capacity: 1)
        defer { stream.deallocate() }
        guard compression_stream_init(stream, COMPRESSION_STREAM_DECODE, COMPRESSION_ZLIB) == COMPRESSION_STATUS_OK
        else { throw Refused() }
        defer { compression_stream_destroy(stream) }
        let chunk = 64 * 1024
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: chunk)
        defer { buffer.deallocate() }
        var output = Data()
        return try input.withUnsafeBytes { (raw: UnsafeRawBufferPointer) -> Data in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress else { throw Refused() }
            stream.pointee.src_ptr = base
            stream.pointee.src_size = input.count
            while true {
                stream.pointee.dst_ptr = buffer
                stream.pointee.dst_size = chunk
                let status = compression_stream_process(stream, Int32(COMPRESSION_STREAM_FINALIZE.rawValue))
                output.append(buffer, count: chunk - stream.pointee.dst_size)
                if output.count > maxInflated { throw Refused() }
                switch status {
                case COMPRESSION_STATUS_END: return output
                case COMPRESSION_STATUS_OK:
                    // Nothing read and nothing written: a stream cut short.
                    if stream.pointee.dst_size == chunk { throw Refused() }
                default: throw Refused()
                }
            }
        }
    }

    // MARK: - Packing

    /// The longest link Share makes; a longer one goes in a file (§7.1).
    static let maxLink = 4000

    /// Packs a page's notes, as the page's notes are read, into the
    /// `sval=` value of a link (`SvalMarkupShare.pack`).
    static func pack(_ notes: [Markup.Note]) -> String? {
        guard let json = try? JSONSerialization.data(withJSONObject: compact(notes)),
              let deflated = deflate(json) else { return nil }
        return deflated.base64EncodedString().replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
    }

    /// The packed form, before deflating (`SvalMarkupShare.compact`).
    static func compact(_ notes: [Markup.Note]) -> [Any] {
        var authors: [[Any]] = []
        var index: [String: Int] = [:]
        func authorOf(_ record: [String: Any]) -> Int {
            let creator = record["creator"] as? [String: Any] ?? [:]
            let id = bareId(creator["id"]) ?? "00000000-0000-0000-0000-000000000000"
            if let at = index[id] { return at }
            let types = (creator["type"] as? [String]) ?? [(creator["type"] as? String) ?? ""]
            let agent = types.contains("Agent")
            let app = creator["sval:app"] as? String
            index[id] = authors.count
            authors.append([
                id, agent ? 1 : 0, String(((creator["nickname"] as? String) ?? "").utf16.prefix(maxNickname)) ?? "",
                (creator["sval:seed"] as? Int).map { $0 as Any } ?? NSNull(),
                agent && app?.wholeMatch(of: Self.app) != nil ? app! as Any : NSNull(),
            ])
            return index[id]!
        }
        var packed: [Any] = []
        for note in notes {
            let record = note.record
            let ids = Set(note.replies.map(\.id))
            packed.append([
                bareId(record["id"]) ?? note.id, authorOf(record), seconds(record["created"]), seconds(record["modified"]),
                anchorOf(record), Markup.text(of: record), statusOf(record),
                note.offset.map { [Int($0.x.rounded()), Int($0.y.rounded())] as Any } ?? NSNull(),
                note.replies.map { reply -> [Any] in
                    let to = bareId(reply.record["target"])
                    return [reply.id, authorOf(reply.record), seconds(reply.record["created"]),
                            seconds(reply.record["modified"]), Markup.text(of: reply.record), statusOf(reply.record),
                            to.flatMap { ids.contains($0) ? $0 as Any : nil } ?? NSNull()]
                },
            ] as [Any])
        }
        return [version, authors, packed]
    }

    private static func bareId(_ urn: Any?) -> String? {
        let id = ((urn as? String) ?? "").replacingOccurrences(of: "urn:uuid:", with: "")
        return id.wholeMatch(of: uuid) != nil ? id : nil
    }

    private static func seconds(_ iso: Any?) -> Int64 {
        Markup.date(iso).map { Int64(($0.timeIntervalSince1970).rounded()) } ?? 0
    }

    private static func statusOf(_ record: [String: Any]) -> Int {
        switch record["sval:status"] as? String {
        case Markup.open: 1
        case Markup.done: 2
        default: 0
        }
    }

    private static func anchorOf(_ record: [String: Any]) -> Any {
        guard let target = record["target"] as? [String: Any],
              let selectors = target["selector"] as? [[String: Any]] else { return NSNull() }
        if let quote = selectors.first(where: { $0["type"] as? String == "TextQuoteSelector" }) {
            let start = selectors.first(where: { $0["type"] as? String == "TextPositionSelector" })?["start"]
            return [0, quote["exact"] as? String ?? "", quote["prefix"] as? String ?? "",
                    quote["suffix"] as? String ?? "", integer(start).map { $0 as Any } ?? NSNull()] as [Any]
        }
        let css = selectors.first(where: { $0["type"] as? String == "CssSelector" })?["value"] as? String ?? ""
        return [1, css, target["sval:label"] as? String ?? ""] as [Any]
    }

    /// Raw DEFLATE, as the desktop's `deflate-raw` stream writes it.
    static func deflate(_ input: Data) -> Data? {
        let capacity = input.count + 1024
        var out = Data(count: capacity)
        let written = out.withUnsafeMutableBytes { dst in
            input.withUnsafeBytes { src in
                compression_encode_buffer(dst.bindMemory(to: UInt8.self).baseAddress!, capacity,
                                          src.bindMemory(to: UInt8.self).baseAddress!, input.count, nil, COMPRESSION_ZLIB)
            }
        }
        return written == 0 ? nil : out.prefix(written)
    }

    /// The text directives a link points at its notes' text with
    /// (`:~:text=`), one per note on text. WebKit makes none
    /// (`createTextDirectiveForRanges` is Gecko's), so the phone writes
    /// the quote itself, its whitespace collapsed as a directive matches
    /// it, or a long quote's first and last words.
    static func textDirectives(_ notes: [Markup.Note]) -> [String] {
        notes.compactMap { note in
            guard let quote = note.selectors.first(where: { $0["type"] as? String == "TextQuoteSelector" })?["exact"]
                    as? String else { return nil }
            let words = quote.split(whereSeparator: \.isWhitespace)
            guard !words.isEmpty else { return nil }
            if words.count <= 12 { return "text=" + directiveText(words.joined(separator: " ")) }
            return "text=" + directiveText(words.prefix(5).joined(separator: " ")) + ","
                + directiveText(words.suffix(5).joined(separator: " "))
        }
    }

    /// `text` percent-encoded for a text directive, where `-`, `,` and `&`
    /// carry meaning.
    static func directiveText(_ text: String) -> String {
        var allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        allowed.insert(charactersIn: "._~!*'()")
        return text.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
    }

    /// The link that shares a page's notes: the page's address, its own
    /// fragment kept, then the fragment directive with the text
    /// directives and the packed notes (`SvalMarkupShare.shareLink`).
    static func shareLink(_ page: String, directives: [String], packed: String) -> String {
        let parts = directives + ["\(directive)=\(packed)"]
        return "\(page)\(page.contains("#") ? "" : "#"):~:\(parts.joined(separator: "&"))"
    }

    /// A page's notes as a `.sval` file: a W3C annotation collection,
    /// every note and reply one annotation, a card's place on its note as
    /// `sval:offset` (`SvalMarkupShare.shareFile`).
    static func shareFile(_ notes: [Markup.Note]) -> String {
        var items: [[String: Any]] = []
        for note in notes {
            var record = note.record
            if let offset = note.offset { record["sval:offset"] = ["x": offset.x, "y": offset.y] }
            items.append(record)
            items.append(contentsOf: note.replies.map(\.record))
        }
        let file: [String: Any] = [
            "@context": [w3cContext, svalContext], "type": "AnnotationCollection", "total": items.count,
            "first": ["type": "AnnotationPage", "items": items],
        ]
        let data = (try? JSONSerialization.data(withJSONObject: file, options: [.prettyPrinted, .sortedKeys])) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    /// The name of a file of a page's notes: the title, at most 100
    /// characters of it and without the characters a file system refuses,
    /// then " - Markup Notes" (`SvalMarkupUI.fileNameOf`).
    static func fileName(_ title: String) -> String {
        let cleaned = title.replacing(#/[\\/:*?"<>|\u{0000}-\u{001f}]+/#, with: " ")
            .trimmingCharacters(in: .whitespaces)
        let name = String(cleaned.prefix(100))
        return "\(name.isEmpty ? "Markup Notes" : "\(name) - Markup Notes").sval"
    }

    // MARK: - Checks

    private static let uuid = #/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/#
    private static let app = #/^[a-z0-9-]{1,40}$/#

    /// A JSON number that is an integer, never a boolean.
    private static func integer(_ value: Any?) -> Int64? {
        guard let number = value as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID() else { return nil }
        let double = number.doubleValue
        guard double.isFinite, double.rounded() == double, abs(double) < 9_007_199_254_740_992 else { return nil }
        return Int64(double)
    }

    private static func number(_ value: Any?) -> Double? {
        guard let number = value as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID() else { return nil }
        return number.doubleValue.isFinite ? number.doubleValue : nil
    }

    /// A string of at most `max` UTF-16 units, as JavaScript counts them.
    private static func string(_ value: Any?, _ max: Int) -> String? {
        guard let text = value as? String, text.utf16.count <= max else { return nil }
        return text
    }

    private static func isNull(_ value: Any?) -> Bool { value is NSNull }

    private static func array(_ value: Any?, _ max: Int) -> [Any]? {
        guard let list = value as? [Any], list.count <= max else { return nil }
        return list
    }

    private static func isTime(_ value: Any?) -> Bool {
        integer(value).map { $0 >= 0 && $0 < 1 << 33 } ?? false
    }

    private static func isStatus(_ value: Any?) -> Bool {
        integer(value).map { (0...2).contains($0) } ?? false
    }

    /// The packed form, checked: it throws on the first thing that fails
    /// (`SvalMarkupShare.checked`).
    static func checked(_ value: Any) throws -> [Any] {
        guard let packed = array(value, 3), packed.count == 3, integer(packed[0]) == Int64(version),
              let authors = array(packed[1], maxAuthors), let notes = array(packed[2], maxNotes)
        else { throw Refused() }
        for author in authors {
            guard let a = array(author, 5), a.count == 5, let id = a[0] as? String, id.wholeMatch(of: uuid) != nil,
                  let kind = integer(a[1]), kind == 0 || kind == 1, string(a[2], maxNickname) != nil,
                  isNull(a[3]) || integer(a[3]).map({ $0 >= 0 && $0 < 1 << 32 }) == true,
                  isNull(a[4]) || (kind == 1 && (a[4] as? String)?.wholeMatch(of: app) != nil)
            else { throw Refused() }
        }
        var ids: Set<String> = []
        func fresh(_ id: Any?) throws {
            guard let id = id as? String, id.wholeMatch(of: uuid) != nil, ids.insert(id).inserted else {
                throw Refused()
            }
        }
        func isAuthor(_ index: Any?) -> Bool {
            integer(index).map { $0 >= 0 && $0 < authors.count } ?? false
        }
        var replies = 0
        for note in notes {
            guard let n = array(note, 9), n.count == 9 else { throw Refused() }
            try fresh(n[0])
            guard isAuthor(n[1]), isTime(n[2]), isTime(n[3]), let text = string(n[5], Markup.maxText),
                  isStatus(n[6]), isAnchor(n[4]), isOffset(n[7]), let thread = array(n[8], maxReplies)
            else { throw Refused() }
            // A page note says something: a highlight needs a place on the
            // page.
            if isNull(n[4]) && text.isEmpty { throw Refused() }
            replies += thread.count
            if replies > maxReplies { throw Refused() }
            var inThread: Set<String> = []
            for reply in thread {
                guard let r = array(reply, 7), r.count == 7 else { throw Refused() }
                try fresh(r[0])
                guard isAuthor(r[1]), isTime(r[2]), isTime(r[3]), let rtext = string(r[4], Markup.maxText),
                      isStatus(r[5]), isNull(r[6]) || (r[6] as? String).map(inThread.contains) == true,
                      !rtext.isEmpty || integer(r[5]) != 0
                else { throw Refused() }
                inThread.insert(r[0] as! String)
            }
        }
        return packed
    }

    private static func isAnchor(_ anchor: Any?) -> Bool {
        if isNull(anchor) { return true }
        guard let a = anchor as? [Any], let kind = integer(a.first) else { return false }
        if kind == 0 {
            return a.count == 5 && string(a[1], maxQuote).map { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } == true
                && string(a[2], maxContext) != nil && string(a[3], maxContext) != nil
                && (isNull(a[4]) || integer(a[4]).map { $0 >= 0 } == true)
        }
        return kind == 1 && a.count == 3 && string(a[1], maxSelector).map { !$0.isEmpty } == true
            && string(a[2], maxLabel) != nil
    }

    private static func isOffset(_ offset: Any?) -> Bool {
        if isNull(offset) { return true }
        guard let o = offset as? [Any], o.count == 2 else { return false }
        return o.allSatisfy { number($0).map { abs($0) <= maxOffset } ?? false }
    }

    // MARK: - Records

    private static let w3cContext = "http://www.w3.org/ns/anno.jsonld"
    private static let svalContext = "https://ns.sval.app/markup.jsonld"
    private static let statuses: [String?] = [nil, Markup.open, Markup.done]

    private static func iso(_ seconds: Int64) -> String {
        Date(timeIntervalSince1970: TimeInterval(seconds))
            .formatted(Date.ISO8601FormatStyle(includingFractionalSeconds: true))
    }

    /// A checked packed form's notes as the page's notes are read, each
    /// record marked shared (`SvalMarkupShare.recordsOf`).
    static func recordsOf(_ packed: [Any], page: String) -> [Markup.Note] {
        let authors = (packed[1] as! [Any]).map { $0 as! [Any] }
        let creators: [[String: Any]] = authors.map { a in
            var creator: [String: Any] = ["id": "urn:uuid:\(a[0] as! String)",
                                          "type": integer(a[1]) == 1 ? ["Software", "Agent"] : "Person"]
            if let nickname = a[2] as? String, !nickname.isEmpty { creator["nickname"] = Markup.plainText(nickname) }
            if let seed = integer(a[3]) { creator["sval:seed"] = seed }
            if let app = a[4] as? String, !app.isEmpty { creator["sval:app"] = app }
            return creator
        }
        func base(_ id: String, _ author: Any, _ created: Any, _ modified: Any) -> [String: Any] {
            let made = integer(created)!
            return ["@context": [w3cContext, svalContext], "id": "urn:uuid:\(id)", "type": "Annotation",
                    "created": iso(made), "modified": iso(max(made, integer(modified)!)),
                    "creator": creators[Int(integer(author)!)], "sval:shared": true]
        }
        func body(_ text: String) -> [String: Any] {
            text.isEmpty ? [:] : ["body": ["type": "TextualBody", "format": "text/plain", "value": Markup.plainText(text)]]
        }
        func status(_ code: Any) -> [String: Any] {
            statuses[Int(integer(code)!)].map { ["sval:status": $0] } ?? [:]
        }
        return (packed[2] as! [Any]).map { item in
            let n = item as! [Any]
            let id = n[0] as! String
            let text = n[5] as! String
            var record = base(id, n[1], n[2], n[3])
            record["motivation"] = !text.isEmpty || isNull(n[4]) ? "commenting" : "highlighting"
            record.merge(body(text)) { a, _ in a }
            record["target"] = ["source": page].merging(targetOf(n[4])) { a, _ in a }
            record.merge(status(n[6])) { a, _ in a }
            let offset = (n[7] as? [Any]).map { CGPoint(x: number($0[0])!, y: number($0[1])!) }
            let replies: [Markup.Reply] = (n[8] as! [Any]).map { item in
                let r = item as! [Any]
                var reply = base(r[0] as! String, r[1], r[2], r[3])
                reply["motivation"] = "replying"
                reply.merge(body(r[4] as! String)) { a, _ in a }
                reply["target"] = "urn:uuid:\((r[6] as? String) ?? id)"
                reply.merge(status(r[5])) { a, _ in a }
                return Markup.Reply(id: r[0] as! String, record: reply, own: false)
            }
            return Markup.Note(id: id, record: record, stored: record, offset: offset,
                               todo: Markup.todoState(record, replies.map(\.record)), own: false, fromLink: true,
                               replies: replies)
        }
    }

    private static func targetOf(_ anchor: Any) -> [String: Any] {
        guard let a = anchor as? [Any] else { return [:] }
        if integer(a[0]) == 0 {
            let exact = Markup.plainText(a[1] as! String)
            var selector: [[String: Any]] = [["type": "TextQuoteSelector", "exact": exact,
                                              "prefix": Markup.plainText(a[2] as! String),
                                              "suffix": Markup.plainText(a[3] as! String)]]
            if let start = integer(a[4]) {
                selector.append(["type": "TextPositionSelector", "start": start, "end": start + Int64(exact.utf16.count)])
            }
            return ["selector": selector]
        }
        var target: [String: Any] = ["selector": [["type": "CssSelector", "value": Markup.plainText(a[1] as! String)]]]
        if let label = a[2] as? String, !label.isEmpty { target["sval:label"] = Markup.plainText(label) }
        return target
    }
}
