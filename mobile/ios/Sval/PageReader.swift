// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Observation
import SwiftUI
import WebKit

/// How Reader View looks, on this device and for every article.
struct ReaderLook: Equatable {
    enum Font: String, CaseIterable, Identifiable {
        case sans, serif
        var id: Self { self }
        var words: String { self == .sans ? "Sans-serif" : "Serif" }
    }

    enum Theme: String, CaseIterable, Identifiable {
        case auto, light, sepia, dark
        var id: Self { self }
        var words: String {
            switch self {
            case .auto: "Auto"
            case .light: "Light"
            case .sepia: "Sepia"
            case .dark: "Dark"
            }
        }
    }

    /// What the text size steps along, times the device's own.
    static let steps: [Double] = [0.8, 0.9, 1, 1.15, 1.3, 1.5, 1.75, 2]

    var scale = 1.0
    var font = Font.sans
    var theme = Theme.auto

    /// The scale `by` steps on, held at the ends.
    func step(by: Int) -> Double {
        let at = Self.steps.firstIndex { $0 >= scale - 0.001 } ?? Self.steps.count - 1
        return Self.steps[min(max(at + by, 0), Self.steps.count - 1)]
    }

    private static let scaleKey = "readerScale", fontKey = "readerFont", themeKey = "readerTheme"

    static func saved(in defaults: UserDefaults = .standard) -> ReaderLook {
        var look = ReaderLook()
        if let scale = defaults.object(forKey: scaleKey) as? Double, steps.contains(scale) { look.scale = scale }
        if let font = defaults.string(forKey: fontKey).flatMap(Font.init) { look.font = font }
        if let theme = defaults.string(forKey: themeKey).flatMap(Theme.init) { look.theme = theme }
        return look
    }

    func save(in defaults: UserDefaults = .standard) {
        defaults.set(scale, forKey: Self.scaleKey)
        defaults.set(font.rawValue, forKey: Self.fontKey)
        defaults.set(theme.rawValue, forKey: Self.themeKey)
    }
}

/// Reader View: the article of a tab's page, without the rest of the page,
/// in a web view of its own over the page. The page stays loaded under it,
/// so the tab keeps its address, its history and its place. WebKit gives an
/// app no reader of its own, so Mozilla's Readability finds the article.
@MainActor
@Observable
final class PageReader {
    /// The tabs whose page looks like an article.
    private(set) var readable: Set<String> = []
    /// The articles open, by tab.
    private(set) var articles: [String: ReaderArticle] = [:]
    /// The tabs whose article is being read from the page, each with that
    /// reading's own mark. What closes an article ends its reading too.
    @ObservationIgnored private var opening: [String: UUID] = [:]
    var look = ReaderLook.saved() {
        didSet {
            guard look != oldValue else { return }
            look.save()
            for article in articles.values { article.apply(look) }
        }
    }
    /// Told when a page has no article to show after all.
    @ObservationIgnored var onFailure: () -> Void = {}

    /// Finds out whether the page just loaded in `tab` is an article.
    func look(at view: WKWebView, tab: String) async {
        if let article = articles[tab], !article.isOf(view.url) { close(tab) }
        var found = await Self.canRead(view)
        if !found {
            // A page can fill in its text once it has loaded.
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            found = await Self.canRead(view)
        }
        guard !Task.isCancelled, found != readable.contains(tab) else { return }
        if found { readable.insert(tab) } else { readable.remove(tab) }
    }

    /// Opens the article of `page`, unless the page has gone by the time it
    /// is read: `isLive` says whether it is still its tab's. `onLink` is
    /// given each link the user follows from the article, and `onScroll`
    /// each move of it.
    func open(_ page: Page, isLive: @MainActor () -> Bool, onLink: @escaping @MainActor (URL) -> Void,
              onScroll: @escaping @MainActor (ScrollReport) -> Void) async {
        let tab = page.tabId
        guard articles[tab] == nil, opening[tab] == nil, let url = page.view.url else { return }
        let reading = UUID()
        opening[tab] = reading
        let body = await Self.read(page.view)
        // The page can have moved on while it was read, or closed with the
        // private session, whose store an article would hold open.
        guard opening[tab] == reading else { return }
        opening[tab] = nil
        guard isLive(), page.view.url == url else { return }
        guard let body else {
            Diagnostics.log("reader: a page had no article")
            onFailure()
            return
        }
        articles[tab] = ReaderArticle(
            body: body, url: url, look: look, isPrivate: page.isPrivate, configuration: page.articleConfiguration(),
            onLink: { [weak self] link in
                self?.close(tab)
                onLink(link)
            },
            onScroll: onScroll,
            onEnd: { [weak self] in self?.close(tab) })
        Diagnostics.log("reader: opened an article")
    }

    func close(_ tab: String) {
        opening[tab] = nil
        if articles[tab] != nil { articles[tab] = nil }
    }

    /// The page in `tab` is a new document, which has still to be looked at.
    func pageLoaded(_ tab: String) {
        close(tab)
        if readable.contains(tab) { readable.remove(tab) }
    }

    /// Drops what is held for tabs that have gone.
    func keep(_ live: (String) -> Bool) {
        opening = opening.filter { live($0.key) }
        if articles.keys.contains(where: { !live($0) }) { articles = articles.filter { live($0.key) } }
        if readable.contains(where: { !live($0) }) { readable = readable.filter(live) }
    }

    // MARK: The page

    private static func file(_ name: String, _ type: String) -> String {
        guard let url = Bundle.main.url(forResource: name, withExtension: type),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            assertionFailure("the app was built without \(name).\(type)")
            return ""
        }
        return text
    }

    private static let checker = file("Readability-readerable", "js")
    private static let reader = file("Readability", "js")
    private static let script = file("reader", "js")
    fileprivate static let style = file("reader", "css")

    static func canRead(_ view: WKWebView) async -> Bool {
        let source = [checker, script, "return canRead();"].joined(separator: "\n")
        return (try? await view.callAsyncJavaScript(source, contentWorld: .defaultClient)) as? Bool ?? false
    }

    /// The page's article as markup for a document's body, or nil.
    static func read(_ view: WKWebView) async -> String? {
        let source = [reader, script, "return readArticle();"].joined(separator: "\n")
        return (try? await view.callAsyncJavaScript(source, contentWorld: .defaultClient)) as? String
    }
}

/// An article open in Reader View.
@MainActor
final class ReaderArticle: NSObject, WKNavigationDelegate {
    let view: WKWebView
    private let url: URL
    private let panels: PagePanels
    private let scroll: PageScroll
    private let onLink: @MainActor (URL) -> Void
    private let onEnd: @MainActor () -> Void
    /// Whether the article's own document has loaded. Any load after it
    /// is a link the user followed: no script runs in the article.
    private var loaded = false

    /// Nothing but pictures, from the web or in the markup itself.
    private static let policy =
        "default-src 'none'; img-src https: http: data:; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'"

    init(body: String, url: URL, look: ReaderLook, isPrivate: Bool, configuration: WKWebViewConfiguration,
         onLink: @escaping @MainActor (URL) -> Void, onScroll: @escaping @MainActor (ScrollReport) -> Void,
         onEnd: @escaping @MainActor () -> Void) {
        self.url = url
        self.onLink = onLink
        self.onEnd = onEnd
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        view = isPrivate ? PrivateWebView(frame: .zero, configuration: configuration)
            : WKWebView(frame: .zero, configuration: configuration)
        panels = isPrivate ? PrivatePagePanels() : PagePanels()
        scroll = PageScroll(report: onScroll)
        super.init()
        view.navigationDelegate = self
        view.uiDelegate = panels
        view.scrollView.delegate = scroll
        // The article's own address, so its pictures load as the page's do.
        view.loadHTMLString("""
            <!doctype html><html data-theme="\(look.theme.rawValue)" data-font="\(look.font.rawValue)" \
            style="--scale: \(look.scale)"><head><meta charset="utf-8">
            <meta http-equiv="Content-Security-Policy" content="\(Self.policy)">
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <style>\(PageReader.style)</style></head><body>\(body)</body></html>
            """, baseURL: url)
    }

    /// Whether the article is the page's at `address`, wherever in it.
    func isOf(_ address: URL?) -> Bool {
        address.map(Self.whole) == Self.whole(url)
    }

    private static func whole(_ url: URL) -> String {
        url.absoluteString.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
    }

    func apply(_ look: ReaderLook) {
        view.callAsyncJavaScript("""
            const root = document.documentElement;
            root.dataset.theme = theme;
            root.dataset.font = font;
            root.style.setProperty("--scale", scale);
            """, arguments: ["theme": look.theme.rawValue, "font": look.font.rawValue, "scale": look.scale],
            in: nil, in: .defaultClient)
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        guard loaded else { return decisionHandler(.allow) }
        guard let target = action.request.url else { return decisionHandler(.cancel) }
        // A link to a place in the article itself, such as a footnote.
        if target.fragment != nil, isOf(target) { return decisionHandler(.allow) }
        decisionHandler(.cancel)
        if let outside = Page.outside(target, .linkActivated, in: webView.configuration) {
            if case .open(let url) = outside { Page.handOff(url) }
        } else if AppModel.opensHere(target.absoluteString) {
            onLink(target)
        }
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) { loaded = true }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        Diagnostics.log("reader: an article's web process ended")
        onEnd()
    }
}

extension Browser {
    /// The article shown over the page in front. A split shows its panes'
    /// pages alone, and a load that failed covers the page.
    var frontArticle: ReaderArticle? {
        guard splitInFront == nil, loadFailure == nil, let id = currentTabId else { return nil }
        return model.reader.articles[id]
    }

    /// Whether the page in front has the Reader View button.
    var frontReads: Bool {
        guard splitInFront == nil, let id = currentTabId, currentURL != nil else { return false }
        return model.reader.readable.contains(id) || model.reader.articles[id] != nil
    }

    /// Opens Reader View over the page in front, or closes it.
    func toggleReader() {
        guard let id = currentTabId, let page = pages[id] else { return }
        if model.reader.articles[id] != nil {
            model.reader.close(id)
            return
        }
        Task { [weak self] in
            await self?.model.reader.open(page, isLive: { [weak self] in
                self?.pages[id] === page
            }, onLink: { [weak self, weak page] url in
                guard let self, let page, pages[id] === page else { return }
                page.follow(url)
            }, onScroll: { [weak self] report in
                guard let self, currentTabId == id else { return }
                fold.pageScrolled(report)
            })
        }
    }
}

/// Looks at each page in front as it loads, and keeps the bar's button to
/// what was found.
struct ReadsPage: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        let browser: Browser = model.browser
        content
            .task(id: Seen(tab: browser.currentTabId, url: browser.currentURL, loading: browser.loading)) {
                guard let tab = browser.currentTabId, !browser.loading, browser.currentURL != nil,
                      let page = browser.currentPage() else { return }
                await model.reader.look(at: page, tab: tab)
            }
            .onChange(of: [browser.frontReads, browser.frontArticle != nil]) { browser.refreshBar() }
    }

    private struct Seen: Equatable {
        let tab: String?
        let url: URL?
        let loading: Bool
    }
}

/// Reader View's button in the address capsule of an article, which takes
/// the accent while the article shows.
struct ReaderButton: View {
    @Environment(AppModel.self) private var model
    let colors: BarColors
    let on: Bool
    var scale: Double = 1

    var body: some View {
        Button { model.browser.toggleReader() } label: {
            Image(systemName: on ? "book.fill" : "book")
                .font(.system(size: 17 * scale, weight: .medium))
                .foregroundStyle(on ? colors.accent : colors.ink)
                .frame(width: 40, height: 44)
                .contentShape(.rect)
        }
        .accessibilityLabel(on ? "Close Reader View" : "Enter Reader View")
        .accessibilityShowsLargeContentViewer()
    }
}

/// The article over the page, with the menu that sets how it looks.
struct ReaderStage: View {
    @Environment(AppModel.self) private var model
    let article: ReaderArticle
    let keyboard: KeyboardCover
    let sideways: Bool
    let colors: BarColors

    var body: some View {
        FoldingPageStage(pages: [article.view], showsFront: true, sideways: sideways, keyboard: keyboard, tint: nil)
            .id(ObjectIdentifier(article))
            .overlay(alignment: .topTrailing) { lookMenu.padding(.trailing, 12).padding(.top, 8) }
            .transition(.opacity)
    }

    private var lookMenu: some View {
        @Bindable var reader = model.reader
        let look = reader.look
        return Menu {
            ControlGroup {
                Button("Smaller Text", systemImage: "textformat.size.smaller") { reader.look.scale = look.step(by: -1) }
                    .disabled(look.scale == ReaderLook.steps.first)
                Button("Larger Text", systemImage: "textformat.size.larger") { reader.look.scale = look.step(by: 1) }
                    .disabled(look.scale == ReaderLook.steps.last)
            }
            // The menu stays open for another step.
            .menuActionDismissBehavior(.disabled)
            Picker("Font", selection: $reader.look.font) {
                ForEach(ReaderLook.Font.allCases) { Text($0.words).tag($0) }
            }
            Picker("Theme", selection: $reader.look.theme) {
                ForEach(ReaderLook.Theme.allCases) { Text($0.words).tag($0) }
            }
        } label: {
            Image(systemName: "textformat.size")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(colors.ink)
                .frame(width: RowMetrics.target, height: RowMetrics.target)
                .contentShape(.circle)
        }
        .workspaceGlass(colors, in: .circle)
        .accessibilityLabel("Text Options")
        .accessibilityShowsLargeContentViewer()
    }
}
