// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI

/// One opening of the Launcher: what it is open for, and the side of the
/// private boundary it opened on, which it keeps for as long as it is
/// open.
struct LauncherOpening: Identifiable {
    enum Entry { case current, newTab }

    let id = UUID()
    let entry: Entry
    let side: Side

    /// Whether it stays open with `shown` the side shown, and the app on
    /// screen when `active`.
    func stays(shown: Side, active: Bool) -> Bool {
        active && shown == side
    }
}

/// Typing an address: the field rides on the keyboard, and suggestions grow
/// up from it, so the best match sits right above the thumb.
struct AddressEntry: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme
    @Environment(\.verticalSizeClass) private var verticalSize
    /// Whether what's entered opens in a new tab in the Workspace shown.
    let newTab: Bool
    /// The side of the private boundary it opened on. What is typed here
    /// goes to that side alone, and nowhere once another side is shown.
    let side: Side
    let onDone: () -> Void

    @State private var text = ""
    /// The address the field opened with, selected so typing replaces it.
    @State private var original = ""
    @State private var listHeight: CGFloat = 0
    /// The site the field completed what was typed to.
    @State private var autofill: Autofill?
    /// The suggestions for what was typed, searched off the main thread.
    /// They stay on screen until the next key's are ready.
    @State private var found = LauncherResults()
    /// The search engine's suggestions for what was typed. They arrive
    /// apart from `found`, which never waits for the network, and stay on
    /// screen until the next key's are ready.
    @State private var suggested: [String] = []
    @State private var focused = false

    /// In the private palette while a private tab is in front (13g).
    private var theme: Theme { Theme(scheme, tint: inPrivate ?Theme.privateToken : nil) }
    private var browser: Browser { model.browser }
    private var inPrivate: Bool { side == .private }
    /// Whether the side shown is the one it opened on, which every open
    /// and every search asks first.
    private var onItsSide: Bool { browser.side == side }
    /// The address of the tab in front. A tab whose load became a
    /// download has no page, so its address is the tab's own, as the bar
    /// shows it.
    private var address: URL? {
        browser.currentURL ?? browser.currentTabId.flatMap { model.row($0)?.url }.flatMap(URL.init(string:))
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
                .contentShape(.rect)
                .onTapGesture(perform: onDone)
            suggestions
            field
                .background {
                    // Over a page that ends at the bar's top, the field
                    // rides on a band of the Workspace's colour, as the bar
                    // does.
                    if !Browser.pageUnderBar {
                        Theme(scheme, tint: model.tint(of: browser.workspaceId.flatMap(model.row))).ground
                            .ignoresSafeArea(edges: .bottom)
                    }
                }
        }
        .background(theme.scrim.ignoresSafeArea().onTapGesture(perform: onDone))
        // Over the page, as a sheet is: VoiceOver stays in it, and the
        // escape gesture closes it.
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onDone)
        // Esc on a hardware keyboard closes it too.
        .onKeyPress(.escape) {
            onDone()
            return .handled
        }
        .onAppear {
            if !newTab, let address {
                text = address.absoluteString
                original = text
            }
            focused = true
            Diagnostics.log("launcher: opened, asking for the keyboard")
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            Diagnostics.log("launcher: the keyboard will show")
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            Diagnostics.log("launcher: the keyboard will hide")
        }
        .task(id: Search(query: query, generation: model.launcherIndex.generation, inPrivate: inPrivate,
                         currentTabId: browser.currentTabId, workspaceId: browser.workspaceId,
                         currentPin: browser.currentPin?.guid)) {
            await search()
        }
        .task(id: SuggestionSearch(query: query, engine: SearchEngine(settings: model.settings).id,
                                   limit: SearchSuggestions.limit(settings: model.settings, inPrivate: inPrivate))) {
            await suggest()
        }
        .onChange(of: focused) { _, now in Self.logFocus(now ? "took" : "lost") }
    }

    /// What the user typed: nothing while the field still holds the address
    /// it opened with, as the desktop's Launcher reads it.
    private var query: String {
        text == original ? "" : (autofill?.typed ?? text).trimmingCharacters(in: .whitespaces)
    }

    /// What a search for suggestions depends on: a change to any of it
    /// cancels the search under way and starts another.
    private struct Search: Equatable {
        let query: String
        let generation: Int
        let inPrivate: Bool
        let currentTabId: String?
        let workspaceId: String?
        let currentPin: String?
    }

    /// What asking the engine depends on, of all the synced settings: the
    /// engine, and the limit its switches set.
    private struct SuggestionSearch: Equatable {
        let query: String
        let engine: String
        let limit: Int
    }

    /// Asks the engine for suggestions. Each key cancels the request
    /// before it.
    private func suggest() async {
        let query = query
        let settings = model.settings
        let limit = SearchSuggestions.limit(settings: settings, inPrivate: inPrivate)
        guard onItsSide, let rows = try? await SearchSuggestions.fetch(query, settings: settings, limit: limit),
              !Task.isCancelled else { return }
        suggested = rows
    }

    /// Searches the Launcher's index for what was typed. The search runs off
    /// the main thread, so typing never waits for it, and each key cancels
    /// the search before it. A key that types on searches only what the
    /// last key's search matched.
    private func search() async {
        let query = query
        guard !query.isEmpty, onItsSide else {
            found = LauncherResults()
            return
        }
        let index = model.launcherIndex
        let context = LauncherResults.Context(
            inPrivate: inPrivate, currentTabId: browser.currentTabId, workspaceId: browser.workspaceId,
            currentPin: browser.currentPin?.guid, usedAt: browser.usedAtSnapshot)
        let previous = found.matched
        let task = Task.detached(priority: .userInitiated) {
            try LauncherResults(query: query, index: index, context: context, after: previous)
        }
        let results = await withTaskCancellationHandler {
            try? await task.value
        } onCancel: {
            task.cancel()
        }
        guard let results, !Task.isCancelled else { return }
        found = results
    }

    /// A history row loads its page in this tab, or in the new tab the
    /// Launcher was opened for, as typing its address would.
    private func historyRow(_ page: HistoryPage) -> some View {
        let host = URL(string: page.url)?.host() ?? page.url
        return Button {
            guard let url = URL(string: page.url) else { return }
            open(url)
        } label: {
            LauncherRow(title: page.title.isEmpty ? host : page.title, subtitle: host, colors: colors) {
                SiteTile(url: page.url, name: page.title, size: Tile.row)
            }
        }
        // As Shift+Delete removes a history row on the desktop: every visit
        // to the page goes, on every device.
        .contextMenu {
            Button("Delete", systemImage: "trash", role: .destructive) {
                Task { await model.deleteFromHistory(page.url) }
            }
        }
    }

    /// A pin brings its page to the front; a Favorite opens a new tab
    /// (pins spec §1).
    private func keptRow(_ kept: LauncherResults.Kept) -> some View {
        let host = URL(string: kept.url)?.host() ?? kept.url
        return Button {
            guard onItsSide else { return onDone() }
            if let pin = kept.pin {
                browser.selectPin(pin)
                onDone()
            } else if let url = URL(string: kept.url), let workspace = model.newTabWorkspace(from: browser.workspaceId) {
                onDone()
                Task { await browser.openNewTab(url, in: workspace, side: side, transition: HistoryPage.bookmark) }
            }
        } label: {
            LauncherRow(title: kept.name.isEmpty ? host : kept.name, subtitle: host, colors: colors) {
                SiteTile(url: kept.url, name: kept.name, size: Tile.row)
            } trailing: {
                if kept.pin != nil {
                    Image(systemName: "pin.fill")
                        .font(Glyph.status)
                        .foregroundStyle(colors.muted)
                        .accessibilityLabel("Pinned")
                }
            }
        }
    }

    @ViewBuilder private var suggestions: some View {
        let query = query
        if query.isEmpty {
            emptySuggestions
        } else {
            let results = found
            list {
                // The list grows up from the field, so it runs in the
                // desktop's order read from the bottom: the row Enter takes
                // sits right above the field, and each section's best row
                // nearest it. Sideways, History is the left column (12f4).
                let sideways = verticalSize == .compact
                let layout = sideways
                    ? AnyLayout(HStackLayout(alignment: .bottom, spacing: 8)) : AnyLayout(VStackLayout(spacing: 0))
                layout {
                    let order = results.order(suggesting: !suggested.isEmpty)
                    if sideways && order.contains(.history) {
                        section(.history, results)
                    }
                    VStack(spacing: 0) {
                        ForEach(order.reversed().filter { !sideways || $0 != .history }, id: \.self) { section in
                            self.section(section, results)
                        }
                        // Sval's own command, offered when the text names
                        // it or the desktop's synonyms for it
                        // (`launcher-command-private-window-synonyms`, 13a3);
                        // never from inside the session.
                        if !inPrivate, LauncherMatch.words(query).allSatisfy({ word in
                            ["New Private Tab", "incognito, private browsing"].contains { LauncherMatch.onBoundary(word, $0) }
                        }) {
                            privateCommandRow
                                .accessibilitySortPriority(1)
                        }
                        // The row Enter takes: the completed site, the
                        // address typed, or the search. VoiceOver reads it
                        // first, as the desktop lists it.
                        searchRow(autofill.flatMap { $0.text == text ? $0.text : nil } ?? query)
                            .accessibilitySortPriority(2)
                    }
                    .accessibilityElement(children: .contain)
                }
            }
        }
    }

    /// With nothing typed: this iPhone's recently closed tabs, the most
    /// recently used tabs, and this Workspace's pins (round 1, 2h).
    @ViewBuilder private var emptySuggestions: some View {
        let recent = LauncherResults.suggests("openpage", settings: model.settings) ? browser.recentTabs() : []
        // Closed tabs are the user's: a private tab leaves none.
        let closed = inPrivate ? [] : Array(browser.recentlyClosed.prefix(3))
        let pins = (inPrivate ? [] : browser.workspaceId.flatMap { model.pinsByWorkspace[$0] } ?? [])
            .filter { $0.kind == "favorite" && $0.guid != browser.currentPin?.guid }
            .compactMap { pin in pin.url.map { LauncherResults.Kept(id: pin.id, name: pin.name, url: $0, pin: pin) } }
            .prefix(3)
        if !recent.isEmpty || !closed.isEmpty || !pins.isEmpty {
            list {
                VStack(spacing: 0) {
                    if !closed.isEmpty {
                        caption("Recently closed")
                        ForEach(closed) { closedRow($0) }
                    }
                    if !recent.isEmpty {
                        caption("Recent tabs")
                        ForEach(recent, id: \.id) { tabRow($0) }
                    }
                    if !pins.isEmpty {
                        caption("Pins")
                        ForEach(Array(pins)) { keptRow($0) }
                    }
                }
            }
        }
    }

    /// The suggestions' card. Rows stay inside it, and fade at an edge with
    /// more to scroll to, as the pins row and the Workspace strip do.
    private func list<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card)
        return ScrollView {
            content()
                .padding(8)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.bottom)
        .scrollEdgeFade()
        .frame(maxHeight: listHeight)
        .clipShape(shape)
        // Glass in the Workspace's colour, as the bar's (14i).
        .workspaceGlass(colors, interactive: false, in: shape)
        .padding(.horizontal, 8)
        .padding(.top, 8)
    }

    /// One section, its best row at the bottom, nearest the field.
    @ViewBuilder private func section(_ section: LauncherResults.Section, _ results: LauncherResults) -> some View {
        VStack(spacing: 0) {
            switch section {
            case .tabs:
                caption(inPrivate ?"Private tabs" : "Open tabs").accessibilitySortPriority(1)
                ForEach(Array(results.tabs.enumerated()).reversed(), id: \.element.id) { rank, tab in
                    tabRow(tab).accessibilitySortPriority(Double(-rank))
                }
            case .favorites:
                caption("Pins and Favorites").accessibilitySortPriority(1)
                ForEach(Array(results.kept.enumerated()).reversed(), id: \.element.id) { rank, kept in
                    keptRow(kept).accessibilitySortPriority(Double(-rank))
                }
            case .history:
                caption("History").accessibilitySortPriority(1)
                ForEach(Array(results.history.enumerated()).reversed(), id: \.element.url) { rank, page in
                    historyRow(page).accessibilitySortPriority(Double(-rank))
                }
            case .suggestions:
                caption("Search suggestions").accessibilitySortPriority(1)
                ForEach(Array(suggested.enumerated()).reversed(), id: \.element) { rank, suggestion in
                    suggestionRow(suggestion).accessibilitySortPriority(Double(-rank))
                }
            }
        }
        // The rows are drawn best last, nearest the field; VoiceOver reads
        // the heading, then the best row first, in the desktop's order.
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(Double(-(results.order(suggesting: !suggested.isEmpty).firstIndex(of: section) ?? 0)))
    }

    private var privateCommandRow: some View {
        Button {
            onDone()
            Task { await model.showPrivateSession() }
        } label: {
            LauncherRow(title: "New Private Tab", subtitle: "Nothing in it is saved or synced", colors: colors) {
                PrivateTile(size: Tile.row)
            }
        }
    }

    private func searchRow(_ query: String) -> some View {
        Button { go() } label: {
            HStack(spacing: Space.rowGap) {
                Image(systemName: Address.isSearch(query) ? "magnifyingglass" : "globe")
                    .font(.system(size: Glyph.row, weight: .semibold))
                    .frame(width: 28, height: 28)
                Text(Address.isSearch(query) ? "Search for “\(query)”" : query)
                    .font(.system(.body, weight: .medium))
                    .lineLimit(1)
                Spacer()
            }
            .foregroundStyle(colors.ink)
            .padding(.horizontal, Space.rowInset)
            .frame(minHeight: RowMetrics.suggestion)
            .background(theme.accentWash, in: .rect(cornerRadius: Radius.well))
            .contentShape(.rect)
        }
    }

    /// A suggestion searches the synced engine for its words.
    private func suggestionRow(_ suggestion: String) -> some View {
        Button {
            if let url = SearchEngine(settings: model.settings).search(suggestion) { open(url) }
        } label: {
            HStack(spacing: Space.rowGap) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: Glyph.row, weight: .semibold))
                    .frame(width: 28, height: 28)
                    .accessibilityHidden(true)
                Text(suggestion)
                    .font(.system(.body, weight: .medium))
                    .lineLimit(1)
                Spacer()
            }
            .foregroundStyle(colors.ink)
            .padding(.horizontal, Space.rowInset)
            .rowHeight(RowMetrics.suggestion)
            .contentShape(.rect)
        }
        .accessibilityLabel("Search for \(suggestion)")
        .accessibilityInputLabels([suggestion])
    }

    private func caption(_ title: String) -> some View {
        SectionCaption(title, color: colors.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.rowInset)
            .padding(.top, 6)
            .padding(.bottom, 2)
    }

    private func tabRow(_ tab: OutlineRow) -> some View {
        let workspace = model.workspace(of: tab.id)
        let elsewhere = workspace != browser.workspaceId
        let host = tab.url.flatMap { URL(string: $0)?.host() } ?? ""
        let subtitle = elsewhere
            ? workspace.flatMap(model.row).map { [$0.emoji, WorkspaceTile.name($0)].compactMap { $0 }.joined(separator: " ") } ?? host
            : host
        return Button {
            onDone()
            guard onItsSide else { return }
            browser.select(tab.id)
        } label: {
            LauncherRow(title: tab.title.isEmpty ? host : tab.title, subtitle: subtitle, colors: colors) {
                SiteTile(row: tab, size: Tile.row)
            } trailing: {
                LauncherRow<EmptyView, EmptyView>.action("Switch to Tab", colors: colors)
            }
        }
        .accessibilityLabel("Switch to \(tab.title), \(subtitle)")
        // Voice Control takes the words on screen first.
        .accessibilityInputLabels([tab.title.isEmpty ? host : tab.title, "Switch to Tab"])
    }

    private func closedRow(_ entry: Browser.Closed) -> some View {
        let host = entry.row.url.flatMap { URL(string: $0)?.host() } ?? ""
        return Button {
            onDone()
            guard onItsSide else { return }
            Task { await browser.reopen(entry) }
        } label: {
            LauncherRow(title: entry.row.title.isEmpty ? host : entry.row.title, subtitle: host, colors: colors) {
                SiteTile(row: entry.row, size: Tile.row)
            } trailing: {
                LauncherRow<EmptyView, EmptyView>.action("Reopen", colors: colors)
            }
        }
        .accessibilityLabel("Reopen \(entry.row.title), \(host)")
        .accessibilityInputLabels([entry.row.title.isEmpty ? host : entry.row.title, "Reopen"])
    }

    /// The Workspace's glass under the list and the field, as under the
    /// bar. In private the Launcher is dark, as Firefox's is, so its glass
    /// lies on a dark ground.
    private var colors: BarColors {
        BarColors(token: model.tint(of: browser.workspaceId.flatMap(model.row)), dark: scheme == .dark || browser.privateInFront)
    }

    /// The field: a glass capsule in the Workspace's colour, riding on the
    /// keyboard in the bar's place (14k3), with a
    /// round Close beside it.
    private var field: some View {
        GlassGroup(spacing: 6) {
            HStack(spacing: BarShape.gap) {
                HStack(spacing: 2) {
                    if !newTab, let url = address {
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: Glyph.control, weight: .medium))
                                .frame(width: RowMetrics.target, height: BarShape.standard.address)
                        }
                        .accessibilityLabel("Share")
                        CopyButton(title: "Copy Address", text: url.absoluteString, localOnly: inPrivate, url: url,
                                   glyphFrame: CGSize(width: RowMetrics.target, height: BarShape.standard.address))
                            .font(.system(size: Glyph.control, weight: .medium))
                    }
                    LauncherField(text: $text, autofill: $autofill, focused: $focused, original: original,
                                  ink: UIColor(colors.ink),
                                  site: { inPrivate ? nil : model.launcherIndex.autofill($0) },
                                  onSubmit: go, onEscape: onDone)
                        .padding(.leading, browser.currentURL == nil || newTab ? 14 : 4)
                    if !text.isEmpty {
                        Button {
                            text = ""
                            autofill = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(colors.muted)
                                .frame(width: RowMetrics.target, height: BarShape.standard.address)
                        }
                        .accessibilityLabel("Clear")
                    }
                }
                .padding(.horizontal, 4)
                .frame(minHeight: BarShape.standard.address)
                .glassCapsule(colors)
                CloseCircle(label: "Cancel", diameter: 48, colors: colors, action: onDone)
            }
        }
        .foregroundStyle(colors.ink)
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
    }

    /// Logs the field's focus changing, with the kind of view holding the
    /// keyboard focus then and once UIKit has settled it, so a log shows
    /// what took the focus from a Launcher that stays open. The kind is a
    /// class name, which says nothing of the page.
    private static func logFocus(_ change: String) {
        Diagnostics.log("launcher: the field \(change) the focus, first responder \(FirstResponder.kind)")
        Task { @MainActor in
            Diagnostics.log("launcher: then first responder \(FirstResponder.kind)")
        }
    }

    private func go() {
        guard let url = autofill.flatMap({ $0.text == text ? $0.url : nil }) ?? Address.resolve(text, settings: model.settings) else { return }
        open(url)
    }

    /// Loads `url` in this tab, or in the new tab the Launcher was opened
    /// for.
    private func open(_ url: URL) {
        onDone()
        guard onItsSide else { return }
        Task {
            if newTab || browser.currentTabId == nil,
               let workspace = model.newTabWorkspace(from: browser.workspaceId) {
                await browser.openNewTab(url, in: workspace, side: side, transition: HistoryPage.typed)
            } else {
                await browser.open(url, side: side, transition: HistoryPage.typed)
            }
        }
    }
}

/// One of the Launcher's suggestions: its tile, its title over its site,
/// and what a tap does when it isn't opening the page.
private struct LauncherRow<Tile: View, Trailing: View>: View {
    let title: String
    let subtitle: String
    let colors: BarColors
    @ViewBuilder let tile: () -> Tile
    @ViewBuilder var trailing: () -> Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // At the accessibility sizes the row's action goes under its site,
        // so the title has the row's width.
        let stacked = typeSize.isAccessibilitySize
        HStack(spacing: Space.rowGap) {
            tile()
            VStack(alignment: .leading, spacing: Space.lines) {
                Text(title)
                    .font(.system(.body, weight: .medium))
                    .foregroundStyle(colors.ink)
                    .titleLines()
                Text(subtitle)
                    .font(.system(.footnote))
                    .foregroundStyle(colors.muted)
                    .lineLimit(1)
                if stacked { trailing() }
            }
            Spacer(minLength: 4)
            if !stacked { trailing() }
        }
        .padding(.horizontal, Space.rowInset)
        .rowHeight(RowMetrics.suggestion)
        .contentShape(.rect)
    }

    /// The word for a row that switches or reopens, in the glass's ink:
    /// Sval's blue on the blue glass of a Workspace with no colour can't
    /// be read.
    static func action(_ text: String, colors: BarColors) -> some View {
        Text(text)
            .font(.system(.footnote, weight: .semibold))
            .foregroundStyle(colors.ink)
    }
}

extension LauncherRow where Trailing == EmptyView {
    init(title: String, subtitle: String, colors: BarColors, @ViewBuilder tile: @escaping () -> Tile) {
        self.init(title: title, subtitle: subtitle, colors: colors, tile: tile, trailing: { EmptyView() })
    }
}

/// A site's tile: its icon once this phone has learned it, else the letter
/// of its host on a well.
struct SiteTile: View {
    @Environment(\.theme) private var theme
    let url: String?
    let name: String
    let size: CGFloat

    init(row: OutlineRow, size: CGFloat) {
        self.init(url: row.url, name: row.name, size: size)
    }

    init(url: String?, name: String, size: CGFloat) {
        self.url = url
        self.name = name
        self.size = size
    }

    var body: some View {
        let host = url.flatMap { URL(string: $0)?.host() } ?? name
        let letter = (SiteRules.site(of: host) ?? host).prefix(1).uppercased()
        Group {
            if let icon = SiteIcons.shared.icon(for: host) {
                Image(uiImage: icon)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    // Smart Invert leaves pictures as they are.
                    .accessibilityIgnoresInvertColors()
                    .clipShape(.rect(cornerRadius: Radius.tile(size)))
            } else {
                RoundedRectangle(cornerRadius: Radius.tile(size))
                    .fill(theme.well)
                    .overlay {
                        Text(letter)
                            .font(SvalFont.outfit(size * 0.5, .semibold, relativeTo: .body))
                            .foregroundStyle(theme.body)
                    }
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// A site completed from what was typed into the Launcher's field, with the
/// completed part selected, as Firefox's autofill does.
struct Autofill: Equatable {
    /// What was typed, which `text` starts with.
    let typed: String
    let text: String
    let url: URL

    /// The completion for an edit that turned the field's `old` text into
    /// `edited`. Only typing forward completes: deleting, or typing past
    /// the completion, takes it away. `last` is the completion the field
    /// showed before the edit, and `original` the address it opened with.
    static func after(_ old: String, _ edited: String, last: Autofill?, original: String,
                      site: (String) -> (text: String, url: URL)?) -> Autofill? {
        let typed = last?.typed ?? old
        guard edited != original, edited.count > typed.count,
              let found = site(edited), found.text != edited else { return nil }
        return Autofill(typed: edited, text: found.text, url: found.url)
    }
}

/// The Launcher's field. It completes a site in the same call that takes
/// each keystroke or paste
/// (`textField(_:shouldChangeCharactersIn:replacementString:)`). SwiftUI's
/// `TextField` has no hook that runs before an edit lands, and a completion
/// that replaces the field's text after an edit drops keys that arrive while
/// it does.
struct LauncherField: UIViewRepresentable {
    @Binding var text: String
    @Binding var autofill: Autofill?
    @Binding var focused: Bool
    /// The address the field opened with, selected once the field has the
    /// keyboard so typing replaces it.
    let original: String
    let ink: UIColor
    /// The site to complete what was typed to, if any.
    let site: (String) -> (text: String, url: URL)?
    let onSubmit: () -> Void
    let onEscape: () -> Void

    func makeUIView(context: Context) -> FocusingTextField {
        let field = FocusingTextField()
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.edited(_:)), for: .editingChanged)
        field.font = .preferredFont(forTextStyle: .callout)
        field.adjustsFontForContentSizeCategory = true
        field.placeholder = "Search or enter address"
        field.accessibilityLabel = "Search or enter address"
        field.keyboardType = .webSearch
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.returnKeyType = .go
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.setContentHuggingPriority(.required, for: .vertical)
        return field
    }

    func updateUIView(_ field: FocusingTextField, context: Context) {
        context.coordinator.parent = self
        field.textColor = ink
        field.onEscape = onEscape
        if field.text != text { field.text = text }
        field.wantsFocus = focused
        if focused, !field.isFirstResponder, field.window != nil {
            field.becomeFirstResponder()
        } else if !focused, field.isFirstResponder {
            field.resignFirstResponder()
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: LauncherField
        init(parent: LauncherField) { self.parent = parent }

        /// Completes a site as the key lands. An edit that completes
        /// nothing goes to UIKit as typed, and `edited(_:)` reports it.
        /// Text a keyboard is still composing goes untouched.
        func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange,
                       replacementString string: String) -> Bool {
            guard field.markedTextRange == nil else { return true }
            let old = field.text ?? ""
            let edited = (old as NSString).replacingCharacters(in: range, with: string)
            guard let fill = Autofill.after(old, edited, last: parent.autofill, original: parent.original,
                                            site: parent.site) else { return true }
            field.text = fill.text
            if let start = field.position(from: field.beginningOfDocument, offset: fill.typed.utf16.count) {
                field.selectedTextRange = field.textRange(from: start, to: field.endOfDocument)
            }
            parent.autofill = fill
            parent.text = fill.text
            return false
        }

        @objc func edited(_ field: UITextField) {
            parent.autofill = nil
            parent.text = field.text ?? ""
        }

        func textFieldShouldReturn(_ field: UITextField) -> Bool {
            parent.onSubmit()
            return false
        }

        func textFieldDidBeginEditing(_ field: UITextField) {
            if !parent.focused { parent.focused = true }
            // Selected once editing has begun: a selection made before then
            // is replaced by the caret UIKit puts at the end.
            guard !parent.original.isEmpty, field.text == parent.original else { return }
            Task { @MainActor in
                field.selectedTextRange = field.textRange(from: field.beginningOfDocument, to: field.endOfDocument)
            }
        }

        func textFieldDidEndEditing(_ field: UITextField) {
            if parent.focused { parent.focused = false }
        }
    }
}
