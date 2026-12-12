// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

/// What each Satellite Feed service asks for and what it answers (feeds spec
/// §2), as the desktop's `SvalFeedServices.sys.mjs` reads them: each service
/// turns a feed's source into one request, and that request's response into
/// the items the feed shows, newest first. Nothing here touches the network
/// or the tree.
enum FeedServices {
    /// The most items a feed shows (feeds spec §3).
    static let itemLimit = 25

    /// A response over this many bytes is refused (feeds spec §3).
    static let maxResponseBytes = 5 * 1024 * 1024

    /// One item a service lists. `key` is the service's own identity for
    /// it, `detail` the row's second line, and `updated` the service's
    /// update time, or nil.
    struct Item: Equatable, Codable {
        var key: String
        var url: String
        var title: String
        var detail: String
        var updated: Date?
    }

    /// What a response holds when it holds no list to show.
    enum Outcome: Equatable {
        /// The service wants a sign-in, or refused the one it was given.
        case signedOut
        /// The service answered with an error of its own.
        case serviceError
    }

    /// The source a feed reads, as the tree holds it.
    struct Source: Equatable, Hashable, Codable {
        var service: String
        var host: String
        var query: String
        var everyMinutes: UInt32
        var hideRead: Bool
    }

    struct Request: Equatable {
        var url: URL
        var headers: [String: String]
    }

    /// The Forgejo search parameters a query may set; others are dropped.
    private static let forgejoFilters: Set<String> = [
        "type", "q", "created", "assigned", "mentioned", "review_requested",
        "reviewed", "owner", "labels", "milestones",
    ]

    /// The GitLab list parameters a query may set; others are dropped.
    private static let gitlabFilters: Set<String> = [
        "scope", "search", "labels", "milestone", "author_username",
        "assignee_username", "reviewer_username",
    ]

    /// The one request that reads `source`, with `secret` in its header
    /// where the service takes one. nil for a source no request can read.
    static func request(for source: Source, secret: String?) -> Request? {
        switch source.service {
        case "rss":
            guard let url = webAddress(source.query) else { return nil }
            var headers = ["Accept": "application/rss+xml, application/atom+xml, application/rdf+xml, application/xml;q=0.9, text/xml;q=0.9"]
            // A Basic credential is the password itself, readable by anyone
            // on the path of a plain http request, so it goes over https
            // alone.
            if let secret, url.scheme?.lowercased() == "https" {
                headers["Authorization"] = "Basic \(secret)"
            }
            return Request(url: url, headers: headers)
        case "github":
            guard validHost(source.host) else { return nil }
            // GitHub Enterprise Server serves the REST API under /api/v3 on
            // its own host; github.com serves it from api.github.com.
            let base = source.host == "github.com" ? "https://api.github.com" : "https://\(source.host)/api/v3"
            var parts = URLComponents(string: "\(base)/search/issues")
            parts?.queryItems = [
                URLQueryItem(name: "q", value: source.query),
                URLQueryItem(name: "sort", value: "updated"),
                URLQueryItem(name: "order", value: "desc"),
                URLQueryItem(name: "per_page", value: String(itemLimit)),
            ]
            var headers = ["Accept": "application/vnd.github+json", "X-GitHub-Api-Version": "2022-11-28"]
            if let secret { headers["Authorization"] = "Bearer \(secret)" }
            return parts?.url.map { Request(url: $0, headers: headers) }
        case "forgejo":
            guard validHost(source.host) else { return nil }
            var items = formItems(source.query).filter { forgejoFilters.contains($0.name) }
            set(&items, "state", "open")
            set(&items, "sort", "recentupdate")
            set(&items, "limit", String(itemLimit))
            var headers = ["Accept": "application/json"]
            if let secret { headers["Authorization"] = "token \(secret)" }
            return formURL("https://\(source.host)/api/v1/repos/issues/search", items)
                .map { Request(url: $0, headers: headers) }
        case "gitlab":
            guard validHost(source.host) else { return nil }
            let query = formItems(source.query)
            // Issues and merge requests are two lists in GitLab's API.
            let list = query.first { $0.name == "type" }?.value == "issues" ? "issues" : "merge_requests"
            var items = query.filter { gitlabFilters.contains($0.name) }
            set(&items, "state", "opened")
            set(&items, "order_by", "updated_at")
            set(&items, "sort", "desc")
            set(&items, "per_page", String(itemLimit))
            var headers = ["Accept": "application/json"]
            if let secret { headers["Authorization"] = "Bearer \(secret)" }
            return formURL("https://\(source.host)/api/v4/\(list)", items)
                .map { Request(url: $0, headers: headers) }
        default:
            return nil
        }
    }

    /// The items a response holds, newest first and at most `itemLimit`,
    /// or an `Outcome` when it holds none to show.
    static func items(service: String, status: Int, body: Data) -> Result<[Item], OutcomeError> {
        if status == 401 { return .failure(OutcomeError(.signedOut)) }
        guard (200..<300).contains(status) else { return .failure(OutcomeError(.serviceError)) }
        let read: [Item]?
        switch service {
        case "rss": read = rssItems(body)
        case "github": read = githubItems(body)
        case "forgejo": read = forgejoItems(body)
        case "gitlab": read = gitlabItems(body)
        default: read = nil
        }
        guard let read else { return .failure(OutcomeError(.serviceError)) }
        return .success(newestFirst(read.filter { webAddress($0.url) != nil }))
    }

    /// `Outcome` as a `Result`'s failure.
    struct OutcomeError: Error, Equatable {
        let outcome: Outcome
        init(_ outcome: Outcome) { self.outcome = outcome }
    }

    /// The page an RSS or Atom feed names as its site, or nil.
    static func rssSite(_ body: Data) -> String? {
        guard let root = XMLTree.parse(body) else { return nil }
        var url = ""
        if root.namespace == atom, root.name == "feed" {
            let links = root.children.filter { $0.namespace == atom && $0.name == "link" }
            url = links.first { ($0.attributes["rel"] ?? "alternate") == "alternate" }?.attributes["href"] ?? ""
        } else if root.name == "rss" {
            url = root.children.first { $0.name == "channel" }.map { $0.child("link")?.text ?? "" } ?? ""
        } else if root.name == "RDF" {
            url = root.children.first { $0.namespace == rss1 && $0.name == "channel" }
                .map { $0.child("link", rss1)?.text ?? "" } ?? ""
        }
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        return webAddress(trimmed) != nil ? trimmed : nil
    }

    /// The page to find a feed's items on, for one the feed no longer
    /// shows: an RSS feed's site, or the service's own list.
    static func site(for source: Source, rssSite: String?) -> String? {
        switch source.service {
        case "rss":
            return rssSite ?? (webAddress(source.query) != nil ? source.query : nil)
        case "github":
            let base = source.host == "github.com" ? "https://github.com" : "https://\(source.host)"
            return formURL("\(base)/search", [URLQueryItem(name: "q", value: source.query), URLQueryItem(name: "type", value: "issues")])?.absoluteString
        case "forgejo":
            let pulls = formItems(source.query).first { $0.name == "type" }?.value == "pulls"
            return "https://\(source.host)/\(pulls ? "pulls" : "issues")"
        case "gitlab":
            let merges = formItems(source.query).first { $0.name == "type" }?.value != "issues"
            return "https://\(source.host)/dashboard/\(merges ? "merge_requests" : "issues")"
        default:
            return nil
        }
    }

    /// How long a service asked Sval to wait before its next request, or
    /// nil: `Retry-After`, or GitHub's rate-limit reset.
    static func pause(status: Int, headers: [String: String], now: Date) -> TimeInterval? {
        let header = { (name: String) in headers.first { $0.key.lowercased() == name }?.value }
        if let retry = header("retry-after") {
            if let seconds = Double(retry.trimmingCharacters(in: .whitespaces)) { return max(0, seconds) }
            if let at = httpDate(retry) { return max(0, at.timeIntervalSince(now)) }
        }
        if status == 403 || status == 429, header("x-ratelimit-remaining") == "0",
           let reset = header("x-ratelimit-reset").flatMap(Double.init) {
            return max(0, reset - now.timeIntervalSince1970)
        }
        return nil
    }

    /// An HTTP Basic credential, as `Authorization: Basic` carries it.
    static func basicCredential(user: String, password: String) -> String {
        Data("\(user):\(password)".utf8).base64EncodedString()
    }

    // MARK: - Reading

    private static let rss1 = "http://purl.org/rss/1.0/"
    private static let atom = "http://www.w3.org/2005/Atom"
    private static let dc = "http://purl.org/dc/elements/1.1/"
    private static let rdf = "http://www.w3.org/1999/02/22-rdf-syntax-ns#"

    private static func rssItems(_ body: Data) -> [Item]? {
        guard let root = XMLTree.parse(body) else { return nil }
        if root.namespace == atom, root.name == "feed" {
            return root.children.filter { $0.namespace == atom && $0.name == "entry" }.map(atomEntry)
        }
        if root.name == "rss" {
            let channel = root.children.first { $0.name == "channel" }
            return (channel?.children ?? []).filter { $0.name == "item" && $0.namespace == nil }.map(rss2Item)
        }
        if root.name == "RDF" {
            return root.children.filter { $0.namespace == rss1 && $0.name == "item" }.map(rss1Item)
        }
        return nil
    }

    private static func rss2Item(_ el: XMLTree) -> Item {
        let url = el.child("link")?.text ?? ""
        return Item(key: nonEmpty(el.child("guid")?.text) ?? url, url: url,
                    title: nonEmpty(el.child("title")?.text) ?? url,
                    detail: nonEmpty(el.child("creator", dc)?.text) ?? el.child("author")?.text ?? "",
                    updated: time(nonEmpty(el.child("pubDate")?.text) ?? el.child("date", dc)?.text))
    }

    private static func rss1Item(_ el: XMLTree) -> Item {
        let url = el.child("link", rss1)?.text ?? ""
        return Item(key: nonEmpty(el.namespacedAttributes["\(rdf)|about"]) ?? url, url: url,
                    title: nonEmpty(el.child("title", rss1)?.text) ?? url,
                    detail: el.child("creator", dc)?.text ?? "",
                    updated: time(el.child("date", dc)?.text))
    }

    private static func atomEntry(_ el: XMLTree) -> Item {
        let links = el.children.filter { $0.namespace == atom && $0.name == "link" }
        let link = links.first { ($0.attributes["rel"] ?? "alternate") == "alternate" } ?? links.first
        let url = link?.attributes["href"]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return Item(key: nonEmpty(el.child("id", atom)?.text) ?? url, url: url,
                    title: nonEmpty(el.child("title", atom)?.text) ?? url,
                    detail: el.child("author", atom)?.child("name", atom)?.text ?? "",
                    updated: time(nonEmpty(el.child("updated", atom)?.text) ?? el.child("published", atom)?.text))
    }

    private static func githubItems(_ body: Data) -> [Item]? {
        guard let json = try? JSONSerialization.jsonObject(with: body) as? [String: Any],
              let items = json["items"] as? [[String: Any]] else { return nil }
        return items.map { item in
            let repo = (item["repository_url"] as? String)?.components(separatedBy: "/repos/").dropFirst().first
            return Item(key: string(item["node_id"]) ?? string(item["html_url"]) ?? "",
                        url: string(item["html_url"]) ?? "", title: string(item["title"]) ?? "",
                        detail: detail(repo: repo, number: item["number"], author: (item["user"] as? [String: Any])?["login"] as? String),
                        updated: time(item["updated_at"] as? String))
        }
    }

    private static func forgejoItems(_ body: Data) -> [Item]? {
        guard let items = try? JSONSerialization.jsonObject(with: body) as? [[String: Any]] else { return nil }
        return items.map { item in
            Item(key: string(item["id"]) ?? string(item["html_url"]) ?? "",
                 url: string(item["html_url"]) ?? "", title: string(item["title"]) ?? "",
                 detail: detail(repo: (item["repository"] as? [String: Any])?["full_name"] as? String,
                                number: item["number"], author: (item["user"] as? [String: Any])?["login"] as? String),
                 updated: time(item["updated_at"] as? String))
        }
    }

    private static func gitlabItems(_ body: Data) -> [Item]? {
        guard let items = try? JSONSerialization.jsonObject(with: body) as? [[String: Any]] else { return nil }
        return items.map { item in
            // `references.full` names the project and the number, with `#`
            // for an issue and `!` for a merge request.
            let whereText = string((item["references"] as? [String: Any])?["full"]) ?? ""
            let author = (item["author"] as? [String: Any])?["username"] as? String
            return Item(key: string(item["id"]) ?? string(item["web_url"]) ?? "",
                        url: string(item["web_url"]) ?? "", title: string(item["title"]) ?? "",
                        detail: author.map { "\(whereText) by \($0)".trimmingCharacters(in: .whitespaces) } ?? whereText,
                        updated: time(item["updated_at"] as? String))
        }
    }

    private static func detail(repo: String?, number: Any?, author: String?) -> String {
        let whereText = [repo, string(number).map { "#\($0)" }].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
        return author.map { "\(whereText) by \($0)".trimmingCharacters(in: .whitespaces) } ?? whereText
    }

    private static func newestFirst(_ items: [Item]) -> [Item] {
        var seen = Set<String>()
        let unique = items.filter { !$0.key.isEmpty && seen.insert($0.key).inserted }
        return unique.enumerated().sorted { a, b in
            let at = a.element.updated ?? .distantPast, bt = b.element.updated ?? .distantPast
            return at != bt ? at > bt : a.offset < b.offset
        }.prefix(itemLimit).map(\.element)
    }

    // MARK: - Helpers

    static func webAddress(_ text: String) -> URL? {
        guard let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http", url.host() != nil else { return nil }
        return url
    }

    private static func validHost(_ host: String) -> Bool {
        host.range(of: #"^[A-Za-z0-9.-]+(:\d{1,5})?$"#, options: .regularExpression) != nil
    }

    /// A query in a form's encoding, `a=b&c=d`, as `URLSearchParams` reads it.
    private static func formItems(_ query: String) -> [URLQueryItem] {
        var parts = URLComponents()
        parts.percentEncodedQuery = query.replacingOccurrences(of: "+", with: "%20")
        return parts.queryItems ?? []
    }

    private static func set(_ items: inout [URLQueryItem], _ name: String, _ value: String) {
        items.removeAll { $0.name == name }
        items.append(URLQueryItem(name: name, value: value))
    }

    private static func formURL(_ base: String, _ items: [URLQueryItem]) -> URL? {
        var parts = URLComponents(string: base)
        parts?.queryItems = items
        return parts?.url
    }

    private static func string(_ value: Any?) -> String? {
        switch value {
        case let text as String: return text
        case let number as NSNumber: return number.stringValue
        default: return nil
        }
    }

    private static func nonEmpty(_ text: String?) -> String? {
        guard let text, !text.isEmpty else { return nil }
        return text
    }

    /// An RFC 3339 or RFC 822 time, as `Date.parse` reads the ones feeds and
    /// services write.
    static func time(_ text: String?) -> Date? {
        guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        for formatter in isoFormatters { if let date = formatter.date(from: text) { return date } }
        return httpDate(text)
    }

    private static let isoFormatters: [ISO8601DateFormatter] = ([
        [.withInternetDateTime, .withFractionalSeconds], [.withInternetDateTime],
    ] as [ISO8601DateFormatter.Options]).map { options in
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = options
        return formatter
    }

    private static let rfc822Formats = [
        "EEE, d MMM yyyy HH:mm:ss Z", "EEE, d MMM yyyy HH:mm:ss zzz", "d MMM yyyy HH:mm:ss Z",
        "d MMM yyyy HH:mm:ss zzz", "EEE, d MMM yyyy HH:mm Z", "EEE, d MMM yyyy HH:mm zzz",
    ].map { format in
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter
    }

    private static func httpDate(_ text: String) -> Date? {
        let text = text.trimmingCharacters(in: .whitespaces)
        for formatter in rfc822Formats { if let date = formatter.date(from: text) { return date } }
        return nil
    }
}

/// A parsed XML element, with its namespace, attributes, children and text.
/// Foundation on iOS reads XML only as events (`XMLParser`): `XMLDocument`,
/// which keeps a tree, is macOS's alone, so this builds the small tree a
/// feed needs from the parser's events.
final class XMLTree {
    let name: String
    let namespace: String?
    let attributes: [String: String]
    /// Attributes in a namespace, keyed `namespace|name`.
    let namespacedAttributes: [String: String]
    private(set) var children: [XMLTree] = []
    private var raw = ""

    init(name: String, namespace: String?, attributes: [String: String], namespaced: [String: String]) {
        self.name = name
        self.namespace = namespace
        self.attributes = attributes
        self.namespacedAttributes = namespaced
    }

    /// The text inside, its runs of white space made one space, as the
    /// desktop's `textContent` reading does.
    var text: String {
        (raw + children.map(\.text).joined())
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    func child(_ name: String, _ namespace: String? = nil) -> XMLTree? {
        children.first { $0.name == name && $0.namespace == namespace }
    }

    static func parse(_ data: Data) -> XMLTree? {
        let builder = Builder()
        let parser = XMLParser(data: data)
        parser.shouldProcessNamespaces = true
        parser.shouldReportNamespacePrefixes = true
        parser.shouldResolveExternalEntities = false
        parser.delegate = builder
        guard parser.parse() else { return nil }
        return builder.root
    }

    private final class Builder: NSObject, XMLParserDelegate {
        var root: XMLTree?
        private var stack: [XMLTree] = []
        private var prefixes: [String: [String]] = [:]

        func parser(_ parser: XMLParser, didStartMappingPrefix prefix: String, toURI namespaceURI: String) {
            prefixes[prefix, default: []].append(namespaceURI)
        }

        func parser(_ parser: XMLParser, didEndMappingPrefix prefix: String) {
            prefixes[prefix]?.removeLast()
        }

        func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?,
                    qualifiedName qName: String?, attributes attributeDict: [String: String] = [:]) {
            var plain: [String: String] = [:], spaced: [String: String] = [:]
            for (key, value) in attributeDict {
                // A namespaced attribute keeps its prefix in the event's
                // name; the prefix's mapping names its namespace.
                let parts = key.split(separator: ":", maxSplits: 1)
                if parts.count == 2, let uri = prefixes[String(parts[0])]?.last {
                    spaced["\(uri)|\(parts[1])"] = value
                } else {
                    plain[key] = value
                }
            }
            let element = XMLTree(name: elementName, namespace: namespaceURI.flatMap { $0.isEmpty ? nil : $0 },
                                  attributes: plain, namespaced: spaced)
            if let parent = stack.last { parent.children.append(element) } else { root = element }
            stack.append(element)
        }

        func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
            stack.removeLast()
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            stack.last?.raw += string
        }

        func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
            stack.last?.raw += String(decoding: CDATABlock, as: UTF8.self)
        }
    }
}
