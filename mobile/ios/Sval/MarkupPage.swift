// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import UIKit
import WebKit

/// One page's Markup Notes on the iPhone (markup spec §8.1): the notes
/// synced for the page in front of its tab, those a link it opened carries,
/// where the page shows them, and the layer that draws them.
@MainActor
@Observable
final class PageMarkup {
    @ObservationIgnored weak var model: AppModel?
    @ObservationIgnored private weak var view: WKWebView?
    @ObservationIgnored private let isPrivate: Bool
    @ObservationIgnored private let tabId: String

    /// The page's address as notes are kept under it, nil for a page
    /// that takes none.
    @ObservationIgnored private var address: String?
    /// The address the page's notes are kept under: the noted address
    /// the page's matches (`Markup.match`), else its own.
    private(set) var page: String?
    /// The notes synced for the page.
    private(set) var stored: [Markup.Note] = []
    /// The notes the link the page opened carries, until they are kept or
    /// dropped (markup spec §7.2).
    private(set) var shared: [Markup.Note] = []
    /// Why the page doesn't show a note, by its id: `lost` or `hidden`.
    private(set) var away: [String: String] = [:]
    /// The note whose card is open.
    private(set) var openId: String?

    /// A link's notes, packed, and the address that carried them, until
    /// its page has loaded and says what it is.
    @ObservationIgnored private var carried: (address: URL, packed: String)?
    /// Whether the page scrolls to the link's first note once it is found,
    /// as the desktop scrolls to a link's text.
    @ObservationIgnored private var revealShared = false
    @ObservationIgnored private var layer: MarkupLayer?
    @ObservationIgnored private var located: MarkupScript.Located?
    @ObservationIgnored private var reading: Task<Void, Never>?
    @ObservationIgnored private var watching: NSKeyValueObservation?

    init(view: WKWebView, isPrivate: Bool, tabId: String) {
        self.view = view
        self.isPrivate = isPrivate
        self.tabId = tabId
        // A page put back from WebKit's back and forward cache finishes no
        // navigation, and its loading ends all the same.
        watching = view.observe(\.isLoading) { [weak self] view, _ in
            MainActor.assumeIsolated {
                guard !view.isLoading, let self else { return }
                Task { await self.loaded() }
            }
        }
    }

    /// Every note, the link's first, as the desktop's sidebar lists them.
    var notes: [Markup.Note] { shared + stored }

    /// Whether Keep, Delete and a to-do's state write: a private tab reads
    /// notes and writes none, as a private window does on the desktop.
    var writes: Bool { !isPrivate && page != nil }
    /// The side of the private boundary the page is on, which every write
    /// of its notes names.
    private var side: Side { Side(isPrivate: isPrivate) }

    /// Whether markup shows on pages (`browser.sval.markup.shown`).
    var shown: Bool { model?.settings[Markup.shownSetting] as? Bool ?? true }

    /// The colours of the tab's Workspace, which Markup's tabs, cards and
    /// list take, as the desktop's take its window's.
    var theme: Theme {
        let workspace = model?.workspace(of: tabId).flatMap { model?.row($0) }
        let scheme: ColorScheme = view?.traitCollection.userInterfaceStyle == .light ? .light : .dark
        return Theme(scheme, tint: isPrivate ? Theme.privateToken : model?.tint(of: workspace))
    }

    // MARK: - Loads

    /// Takes the notes a link carries out of its address before WebKit
    /// loads it, and holds them for the page. Returns the address to load.
    func carry(_ url: URL) -> URL? {
        guard let split = MarkupLink.split(url) else { return nil }
        carried = (split.address, split.packed)
        return split.address
    }

    /// A new document is in the page: its notes are read once it loads.
    func committed() {
        address = nil
        page = nil
        stored = []
        away = [:]
        located = nil
        openId = nil
        draw()
    }

    /// The page loaded: works out its address, takes the link's notes it
    /// carried, and reads its own.
    func loaded() async {
        guard let view, let url = view.url, !view.isLoading else { return }
        let names = await MarkupScript.fragmentNamesElement(in: view)
        guard view.url == url, !view.isLoading else { return }
        address = Markup.page(of: url, fragmentNamesElement: names)
        if let carried {
            self.carried = nil
            // The link's notes belong to the page it named, and to no page
            // a redirect led to.
            if let page = address, Markup.page(of: carried.address, fragmentNamesElement: names) == page {
                do {
                    shared = try MarkupLink.notes(carried.packed, page: page)
                    revealShared = true
                } catch {
                    shared = []
                    Diagnostics.log("markup: a link's notes were refused")
                }
            } else {
                shared = []
            }
        } else if shared.first.flatMap({ ($0.record["target"] as? [String: Any])?["source"] as? String }) != address {
            shared = []
        }
        await reload()
    }

    /// Reads the page's notes again, as after a change synced.
    func reload() async {
        reading?.cancel()
        let task = Task { [weak self] in
            guard let self, let model, let address else {
                self?.stored = []
                await self?.locate()
                return
            }
            let page = model.notedAddress(for: address)
            let read = await model.markup(page: page)
            guard !Task.isCancelled, self.address == address else { return }
            self.page = page
            stored = Markup.notes(read, author: model.settings[Markup.authorSetting] as? String)
            // A shared note the page already holds shows as the page's.
            let have = Set(stored.map(\.id))
            shared.removeAll { have.contains($0.id) && !$0.replies.contains { !have.contains($0.id) } }
            if let openId, !notes.contains(where: { $0.id == openId }) { self.openId = nil }
            await locate()
        }
        reading = task
        await task.value
    }

    /// Finds the notes on the page again, as after its layout moved.
    func locate() async {
        guard let view else { return }
        let drawn = notes.filter { $0.todo != Markup.done && !$0.selectors.isEmpty }
        if drawn.isEmpty {
            located = nil
            away = [:]
        } else {
            let asked = drawn.map { ["id": $0.id, "selectors": $0.selectors] as [String: Any] }
            guard let found = await MarkupScript.locate(asked, in: view) else { return }
            located = found
            var away: [String: String] = [:]
            for placed in found.notes { if let why = placed.away { away[placed.id] = why } }
            if away != self.away { self.away = away }
        }
        draw()
        if revealShared, let first = shared.first(where: { away[$0.id] == nil && !$0.selectors.isEmpty }),
           let target = layer?.anchorFrame(of: first.id) {
            revealShared = false
            scroll(to: target)
        }
    }

    /// Draws the notes where the page shows them, over the page.
    func draw() {
        guard let view else { return }
        let layer = layer ?? {
            let made = MarkupLayer(scrollView: view.scrollView, markup: self)
            self.layer = made
            return made
        }()
        let byId = Dictionary(notes.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var marks: [MarkupLayer.Mark] = []
        if shown {
            for placed in located?.notes ?? [] {
                guard let note = byId[placed.id], placed.away == nil else { continue }
                marks.append(.init(note, rects: placed.rects.compactMap {
                    $0.count == 4 ? CGRect(x: $0[0], y: $0[1], width: $0[2], height: $0[3]) : nil
                }))
            }
            // A note on the page as a whole, or one whose anchor the page
            // lost, stacks at the top of the page's edge, as on the desktop.
            for note in notes where note.todo != Markup.done && (note.selectors.isEmpty || away[note.id] != nil) {
                marks.append(.init(note, rects: []))
            }
        }
        layer.show(marks, width: located?.width ?? 0, theme: theme, open: openId)
    }

    private func scroll(to target: CGRect) {
        guard let scrollView = view?.scrollView else { return }
        let inset = scrollView.adjustedContentInset
        let visible = scrollView.bounds.height - inset.top - inset.bottom
        let top = max(-inset.top, min(target.midY - visible / 2 - inset.top,
                                      scrollView.contentSize.height - scrollView.bounds.height + inset.bottom))
        scrollView.setContentOffset(CGPoint(x: scrollView.contentOffset.x, y: top), animated: true)
    }

    // MARK: - The card

    /// Opens note `id`'s card beside it, or closes it when it is open.
    func toggle(_ id: String) {
        openId = openId == id ? nil : id
        draw()
    }

    func close() {
        guard openId != nil else { return }
        openId = nil
        draw()
    }

    /// Scrolls to note `id` and opens its card, from the list of the
    /// page's notes.
    func reveal(_ id: String) {
        openId = id
        draw()
        if let target = layer?.anchorFrame(of: id) { scroll(to: target) }
    }

    // MARK: - Changes

    /// Keeps the link's notes in the page's own (markup spec §7.2).
    func keep() async {
        guard writes, let page, let model, !shared.isEmpty else { return }
        let ops = Markup.keeping(shared, into: stored, page: page)
        let kept = ops.isEmpty ? true : await model.edit(ops, side: side, in: markupDocument)
        if kept {
            shared = []
            await reload()
        }
    }

    /// Deletes a note with its replies, from every device, with Undo; a
    /// link's note is only dropped, as it was never kept.
    func delete(_ id: String) async {
        if openId == id { openId = nil }
        if let index = shared.firstIndex(where: { $0.id == id }) {
            let note = shared.remove(at: index)
            let on = address
            draw()
            model?.toasts.show(Toast(text: "Note deleted", icon: "delete", undo: { [weak self] in
                // A link's note goes back only to the page it came with.
                guard let self, address == on else { return }
                shared.insert(note, at: min(index, shared.count))
                Task { await self.locate() }
            }))
            return
        }
        guard writes, let page, let model, let note = stored.first(where: { $0.id == id }),
              let ops = try? Markup.removal(of: id, from: stored, page: page) else { return }
        guard await model.edit(ops, side: side, in: markupDocument) else { return }
        await reload()
        model.toasts.show(Toast(text: "Note deleted", icon: "delete", undo: { [weak self, weak model, side] in
            Task {
                guard let model, await model.edit(Markup.restoring(note, page: page), side: side, in: markupDocument) else { return }
                await self?.reload()
            }
        }))
    }

    /// Checks a to-do off, or opens it again, as a reply carrying its
    /// state (markup spec §3.3).
    func setDone(_ id: String, _ done: Bool) async {
        guard writes, let page, let model, stored.contains(where: { $0.id == id }),
              let creator = await author() else { return }
        let ops = Markup.reply(to: id, status: done ? Markup.done : Markup.open, page: page, creator: creator)
        if await model.edit(ops, side: side, in: markupDocument) { await reload() }
    }

    /// The user as a reply's `creator`. The first reply this person makes
    /// mints their author id, as the desktop's first note does; it syncs
    /// with the settings.
    private func author() async -> [String: Any]? {
        guard let model else { return nil }
        if let creator = Markup.creator(model.settings) { return creator }
        let minted = "urn:uuid:\(UUID().uuidString.lowercased())"
        await model.setSetting(Markup.authorSetting, to: minted)
        return Markup.creator(model.settings) ?? ["id": minted, "type": "Person"]
    }

    /// The note the Reply prompt answers, while it is open.
    var replying: String?

    /// Answers note `id` with `text`, as the user (markup spec §3.3).
    func reply(_ id: String, _ text: String) async {
        guard writes, let page, let model, stored.contains(where: { $0.id == id }),
              let creator = await author() else { return }
        let ops = Markup.reply(to: id, text: text, page: page, creator: creator)
        if !ops.isEmpty, await model.edit(ops, side: side, in: markupDocument) { await reload() }
    }

    /// The page's own notes to share (markup spec §7.1): a link that
    /// carries them, as the desktop's Share copies, or a `.sval` file for
    /// notes too many for a link or with no text to point the link at.
    /// Nil for a page with none, or a private tab's.
    func shareItem() -> URL? {
        guard writes, let page, !stored.isEmpty else { return nil }
        let notes = stored.map { note in
            Markup.Note(id: note.id, record: Markup.onPage(note.record, page: page), stored: note.stored,
                        offset: note.offset, todo: note.todo, own: note.own, fromLink: false, replies: note.replies)
        }
        let directives = MarkupLink.textDirectives(notes)
        if !directives.isEmpty, let packed = MarkupLink.pack(notes) {
            let link = MarkupLink.shareLink(page, directives: directives, packed: packed)
            if link.utf16.count <= MarkupLink.maxLink, let url = URL(string: link) { return url }
        }
        let title = view?.title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let name = MarkupLink.fileName(title)
        let file = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
            .appending(path: name)
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(MarkupLink.shareFile(notes).utf8).write(to: file)
            return file
        } catch {
            Diagnostics.log("markup: the notes' file wasn't written: \(Diagnostics.name(error))")
            return nil
        }
    }
}

/// The notes drawn over a page, in its scroll view's content, so they
/// scroll and zoom with it: each note's highlight or outline, its tab at
/// the visible page's edge, level with it, and the open note's card. UIKit
/// has no view that marks a range of a web page's text, and WebKit puts
/// nothing in a page that the page can't read.
final class MarkupLayer: UIView, UIGestureRecognizerDelegate {
    struct Mark {
        /// What the tab's glyph says the note is (the desktop's
        /// `data-kind`).
        enum Kind: String {
            case comment, todo, done, highlight, page

            var icon: String {
                switch self {
                case .comment: "markup-comment"
                case .todo: "markup-todo"
                case .done: "markup-done"
                case .highlight: "markup"
                case .page: "markup-page"
                }
            }

            var label: String {
                switch self {
                case .comment: "Comment"
                case .todo, .done: "To-do"
                case .highlight: "Highlight"
                case .page: "Note on the page"
                }
            }

            init(_ note: Markup.Note) {
                if note.selectors.isEmpty {
                    self = .page
                } else if let todo = note.todo {
                    self = todo == Markup.done ? .done : .todo
                } else {
                    self = note.text.isEmpty ? .highlight : .comment
                }
            }
        }

        let id: String
        let kind: Kind
        /// What the list says of the note, which its tab's label reads.
        let excerpt: String
        let shared: Bool
        let element: Bool
        /// In CSS pixels from the document's top left; none for a note
        /// that stacks at the top of the page's edge.
        let rects: [CGRect]

        init(_ note: Markup.Note, rects: [CGRect]) {
            id = note.id
            kind = Kind(note)
            excerpt = note.excerpt
            shared = note.fromLink || note.shared
            element = note.selectors.contains { $0["type"] as? String == "CssSelector" }
            self.rects = rects
        }
    }

    /// Markup's own colour and the dark edge each line it draws carries,
    /// so one of the two stands out on any page (`sval-markup.css`).
    static let markup = UIColor(red: 1, green: 45 / 255, blue: 135 / 255, alpha: 1)
    static let edge = UIColor(red: 42 / 255, green: 6 / 255, blue: 24 / 255, alpha: 0.85)
    static let highlight = markup.withAlphaComponent(0.22)
    static let highlightTodo = markup.withAlphaComponent(0.32)

    /// A tab larger than the desktop's (`.marker`), as a finger finds it,
    /// its glyph and its gap.
    static let tabSize = CGSize(width: 37, height: 42)
    static let glyph: CGFloat = 22
    private static let tabGap: CGFloat = 5
    private static let cardWidth: CGFloat = 300
    /// Room the card keeps from its note and the screen's edges.
    private static let cardGap: CGFloat = 12
    private static let margin: CGFloat = 8

    private weak var scrollView: UIScrollView?
    private weak var markup: PageMarkup?
    private var marks: [Mark] = []
    private var width: Double = 0
    private var theme: Theme?
    private var openId: String?
    private var tabs: [String: MarkupTab] = [:]
    /// The highlights and outlines, under the tabs. Only its own sublayers
    /// are redrawn: the view's layer also holds the tabs' and card's.
    private let drawn = CALayer()
    private var card: UIHostingController<MarkupCard>?
    private var cardFor: String?
    private var watching: [NSKeyValueObservation] = []

    init(scrollView: UIScrollView, markup: PageMarkup) {
        self.scrollView = scrollView
        self.markup = markup
        super.init(frame: .zero)
        isOpaque = false
        backgroundColor = .clear
        layer.addSublayer(drawn)
        scrollView.addSubview(self)
        // Follows the page's zoom and size, and keeps the tabs at the
        // visible page's edge as it scrolls sideways.
        watching = [
            scrollView.observe(\.contentSize) { [weak self] _, _ in MainActor.assumeIsolated { self?.layout() } },
            scrollView.observe(\.contentOffset) { [weak self] _, _ in MainActor.assumeIsolated { self?.placeTabs() } },
        ]
        // A tap on the page away from the card closes it, and still
        // reaches the page.
        let tap = UITapGestureRecognizer(target: self, action: #selector(tappedPage(_:)))
        tap.cancelsTouchesInView = false
        tap.delegate = self
        scrollView.addGestureRecognizer(tap)
    }

    required init?(coder: NSCoder) { nil }

    func show(_ marks: [Mark], width: Double, theme: Theme, open: String?) {
        self.marks = marks
        self.width = width
        self.theme = theme
        openId = open
        layout()
    }

    /// Where note `id`'s anchor is, in the scroll view's content: its
    /// lines, or its tab for a note stacked at the page's edge.
    func anchorFrame(of id: String) -> CGRect? {
        guard let mark = marks.first(where: { $0.id == id }) else { return nil }
        if mark.rects.isEmpty { return tabs[id]?.frame }
        let scale = scale
        return mark.rects.map { CGRect(x: $0.minX * scale, y: $0.minY * scale,
                                       width: $0.width * scale, height: $0.height * scale) }
            .reduce(CGRect.null) { $0.union($1) }
    }

    /// How many points a CSS pixel takes: the page's content width over
    /// its document's.
    private var scale: CGFloat {
        guard let scrollView, width > 0 else { return 1 }
        return scrollView.contentSize.width / width
    }

    private func layout() {
        guard let scrollView else { return }
        if superview !== scrollView { scrollView.addSubview(self) }
        scrollView.bringSubviewToFront(self)
        frame = CGRect(origin: .zero, size: scrollView.contentSize)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        drawn.frame = bounds
        drawn.sublayers?.forEach { $0.removeFromSuperlayer() }
        let scale = scale
        for mark in marks {
            for rect in mark.rects {
                let frame = CGRect(x: rect.minX * scale, y: rect.minY * scale,
                                   width: rect.width * scale, height: rect.height * scale)
                drawn.addSublayer(Self.box(frame, element: mark.element, todo: mark.kind == .todo,
                                           open: mark.id == openId))
            }
        }
        CATransaction.commit()
        let ids = Set(marks.map(\.id))
        for (id, tab) in tabs where !ids.contains(id) {
            tab.removeFromSuperview()
            tabs[id] = nil
        }
        for mark in marks {
            let tab = tabs[mark.id] ?? {
                let made = MarkupTab()
                let id = mark.id
                made.addAction(UIAction { [weak self] _ in self?.markup?.toggle(id) }, for: .primaryActionTriggered)
                addSubview(made)
                tabs[mark.id] = made
                return made
            }()
            if let theme { tab.style(mark, theme: theme, open: mark.id == openId) }
        }
        placeTabs()
        placeCard()
    }

    /// A line of a highlight, or an element's outline: pink between two
    /// dark edges, as the desktop draws them (`.highlight`, `.pinned`).
    private static func box(_ frame: CGRect, element: Bool, todo: Bool, open: Bool) -> CALayer {
        let line: CGFloat = element ? (open ? 4 : 3) : (open ? 3 : 2)
        let gap: CGFloat = element ? 2 : 1
        let edge: CGFloat = element ? 6 : 4
        let holder = CALayer()
        holder.frame = frame.insetBy(dx: -(gap + edge), dy: -(gap + edge))
        let fill = CALayer()
        fill.frame = holder.bounds.insetBy(dx: gap + edge, dy: gap + edge)
        fill.cornerRadius = 2
        if !element { fill.backgroundColor = (todo ? Self.highlightTodo : Self.highlight).cgColor }
        // The pink line sits `gap` outside the box, and the dark edge rings
        // it, out to `edge` past the box's own line.
        let pinkFrame = holder.bounds.insetBy(dx: edge - line, dy: edge - line)
        let dark = CAShapeLayer()
        let ring = UIBezierPath(roundedRect: holder.bounds, cornerRadius: 2 + gap + edge)
        ring.append(UIBezierPath(roundedRect: pinkFrame, cornerRadius: 2 + gap + line))
        dark.path = ring.cgPath
        dark.fillRule = .evenOdd
        dark.fillColor = Self.edge.cgColor
        let pink = CAShapeLayer()
        let band = UIBezierPath(roundedRect: pinkFrame, cornerRadius: 2 + gap + line)
        band.append(UIBezierPath(roundedRect: pinkFrame.insetBy(dx: line, dy: line), cornerRadius: 2 + gap))
        pink.path = band.cgPath
        pink.fillRule = .evenOdd
        pink.fillColor = Self.markup.cgColor
        holder.addSublayer(fill)
        holder.addSublayer(dark)
        holder.addSublayer(pink)
        return holder
    }

    /// Each tab at the visible page's leading edge, level with its note's
    /// top, those at one height stacked down, as the desktop's are. A note
    /// on the page as a whole stacks at the top of the page.
    private func placeTabs() {
        guard let scrollView else { return }
        let left = scrollView.contentOffset.x + scrollView.adjustedContentInset.left
        let scale = scale
        var free = -CGFloat.infinity
        let placed = marks.map { mark in (mark.id, mark.rects.first.map { $0.minY * scale } ?? 0) }
            .sorted { $0.1 < $1.1 }
        for (id, top) in placed {
            guard let tab = tabs[id] else { continue }
            let y = max(top, free)
            tab.frame = CGRect(origin: CGPoint(x: left, y: y), size: Self.tabSize)
            free = y + Self.tabSize.height + Self.tabGap
        }
    }

    /// The open note's card beside its note: under it where the screen
    /// has room, else over it, inside the visible page.
    private func placeCard() {
        guard let scrollView, let markup, let theme, let openId, let anchor = anchorFrame(of: openId) else {
            card?.view.removeFromSuperview()
            card = nil
            cardFor = nil
            return
        }
        let inset = scrollView.adjustedContentInset
        let visible = scrollView.bounds.inset(by: inset)
        let width = min(Self.cardWidth, visible.width - 2 * Self.margin - Self.tabSize.width)
        let view = MarkupCard(markup: markup, id: openId, theme: theme, width: width)
        let host: UIHostingController<MarkupCard>
        if let card, cardFor == openId {
            host = card
            host.rootView = view
        } else {
            card?.view.removeFromSuperview()
            host = UIHostingController(rootView: view)
            host.view.backgroundColor = .clear
            addSubview(host.view)
            card = host
            cardFor = openId
        }
        let size = host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
        let minX = visible.minX + Self.margin + Self.tabSize.width
        let x = max(minX, min(anchor.minX, visible.maxX - Self.margin - width))
        let below = anchor.maxY + Self.cardGap
        let above = anchor.minY - Self.cardGap - size.height
        let y = below + size.height <= visible.maxY - Self.margin || above < visible.minY ? below : above
        host.view.frame = CGRect(x: x, y: y, width: width, height: size.height)
        bringSubviewToFront(host.view)
    }

    @objc private func tappedPage(_ tap: UITapGestureRecognizer) {
        let point = tap.location(in: self)
        guard let card, !card.view.frame.contains(point),
              !tabs.values.contains(where: { $0.frame.contains(point) }) else { return }
        markup?.close()
    }

    func gestureRecognizer(_ gesture: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }

    /// Only a tab or the card takes a touch: the page under the highlights
    /// stays the page's to tap, select and scroll.
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }
}

/// A note's tab at the page's edge (the desktop's `.marker`): the chrome's
/// surface and line, rounded on the side away from the edge, its glyph in
/// the chrome's ink, and a dashed pink edge for a shared note.
final class MarkupTab: UIButton {
    private let border = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 12
        layer.maskedCorners = [.layerMaxXMinYCorner, .layerMaxXMaxYCorner]
        layer.shadowColor = UIColor(red: 3 / 255, green: 5 / 255, blue: 26 / 255, alpha: 1).cgColor
        layer.shadowOpacity = 0.55
        layer.shadowRadius = 7
        layer.shadowOffset = CGSize(width: 0, height: 4)
        border.fillColor = nil
        layer.addSublayer(border)
    }

    required init?(coder: NSCoder) { nil }

    func style(_ mark: MarkupLayer.Mark, theme: Theme, open: Bool) {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(named: mark.kind.icon)?.resized(to: MarkupLayer.glyph)
        config.baseForegroundColor = UIColor(theme.text)
        config.contentInsets = .zero
        configuration = config
        backgroundColor = UIColor(theme.sheet)
        border.strokeColor = mark.shared ? MarkupLayer.markup.cgColor : UIColor(theme.line).cgColor
        border.lineWidth = open ? 2 : 1
        border.lineDashPattern = mark.shared ? [4, 3] : nil
        accessibilityLabel = "\(mark.kind.label): \(mark.excerpt)"
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // The line runs round every side but the page's edge.
        let r: CGFloat = 12
        let b = bounds.insetBy(dx: 0, dy: 0.5)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: b.minX, y: b.minY))
        path.addLine(to: CGPoint(x: b.maxX - r, y: b.minY))
        path.addArc(withCenter: CGPoint(x: b.maxX - r, y: b.minY + r), radius: r,
                    startAngle: -.pi / 2, endAngle: 0, clockwise: true)
        path.addLine(to: CGPoint(x: b.maxX - 0.5, y: b.maxY - r))
        path.addArc(withCenter: CGPoint(x: b.maxX - r, y: b.maxY - r), radius: r,
                    startAngle: 0, endAngle: .pi / 2, clockwise: true)
        path.addLine(to: CGPoint(x: b.minX, y: b.maxY))
        border.path = path.cgPath
        border.frame = bounds
    }
}

private extension UIImage {
    /// The image drawn `side` points square, as a template.
    func resized(to side: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { _ in
            draw(in: CGRect(x: 0, y: 0, width: side, height: side))
        }.withRenderingMode(.alwaysTemplate)
    }
}
