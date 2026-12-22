// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import NaturalLanguage
import Observation
import SwiftUI
import Translation
import WebKit

/// Translates the page in front into the user's language, on the phone, with
/// Apple's Translation framework. WebKit gives an app no page translation of
/// its own, so the page's text is read, translated and set in place by
/// Sval's own script world.
@MainActor
@Observable
final class PageTranslation {
    /// The tabs shown translated, each with the language its pages are in.
    private(set) var tabs: [String: Locale.Language] = [:]
    /// The tabs whose page the phone can translate, each with its language.
    private(set) var foreign: [String: Locale.Language] = [:]
    /// The tab whose page's first screen is being translated.
    private(set) var working: String?
    /// The tab whose page is the first seen in its language, over which the
    /// offer to translate shows.
    private(set) var offered: String?
    /// Told when a page can't be translated.
    @ObservationIgnored var onFailure: () -> Void = {}
    /// The language the user reads.
    let target = Locale.Language(identifier: Locale.preferredLanguages.first ?? "en")

    private static let offeredKey = "translationOfferedFor"

    var targetName: String {
        Locale.current.localizedString(forLanguageCode: target.languageCode?.identifier ?? "en") ?? "English"
    }

    var offer: String { "Translate to \(targetName)" }

    /// Whether the page in tab `tab` shows translated.
    func translates(_ tab: String) -> Bool { tabs[tab] != nil && foreign[tab] != nil }

    /// Finds out whether the page just loaded in `tab` can be translated. The
    /// first page in a language brings the offer; a private one never does,
    /// since what was offered is kept.
    func look(at view: WKWebView, tab: String, isPrivate: Bool) async {
        if offered == tab { offered = nil }
        guard tabs[tab] == nil else { return }
        Diagnostics.log("translation: asking a page for its language")
        var found = await language(of: view)
        if found == nil {
            // A page can fill in its text once it has loaded.
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            found = await language(of: view)
        }
        guard !Task.isCancelled, tabs[tab] == nil else { return }
        foreign[tab] = found
        guard let code = found?.languageCode?.identifier, !isPrivate else { return }
        var seen = UserDefaults.standard.stringArray(forKey: Self.offeredKey) ?? []
        guard !seen.contains(code) else { return }
        seen.append(code)
        UserDefaults.standard.set(seen, forKey: Self.offeredKey)
        offered = tab
    }

    func closeOffer() { offered = nil }

    /// Forgets which languages were offered, which say something of the
    /// pages read, for Clear Browsing Data.
    func forgetOffers() { UserDefaults.standard.removeObject(forKey: Self.offeredKey) }

    /// Drops what is held for tabs that have gone.
    func keep(_ live: (String) -> Bool) {
        if tabs.keys.contains(where: { !live($0) }) { tabs = tabs.filter { live($0.key) } }
        if foreign.keys.contains(where: { !live($0) }) { foreign = foreign.filter { live($0.key) } }
    }

    /// Translates the page in `tab`, or puts its own text back.
    func toggle(_ tab: String, in view: WKWebView?) {
        offered = nil
        if tabs[tab] != nil {
            Task { await stop(tab, in: view) }
        } else if let source = foreign[tab] {
            tabs[tab] = source
        }
    }

    /// The language of the page in `view`, when the phone can translate it
    /// to the user's.
    func language(of view: WKWebView) async -> Locale.Language? {
        guard let page: Sample = await Self.call("sample()", [:], in: view) else {
            Diagnostics.log("translation: a page gave no answer")
            return nil
        }
        let told = Self.language(of: page.text)
        guard let found = told ?? page.declared, page.text.count > 20 else {
            Diagnostics.log("translation: a page of \(page.text.count) characters in no known language")
            return nil
        }
        let source = Locale.Language(identifier: found)
        let mine = Locale.preferredLanguages.map { Locale.Language(identifier: $0).languageCode }
        guard !mine.contains(source.languageCode) else {
            Diagnostics.log("translation: a page in one of the user's \(mine.count) languages")
            return nil
        }
        #if DEBUG
        // The simulator says it can translate nothing.
        if LaunchOption.given("-svalTranslates") {
            Diagnostics.log("translation: a page in another language, \(told == nil ? "as it declares" : "by its text"), as asked at launch")
            return source
        }
        #endif
        let status = await LanguageAvailability().status(from: source, to: target)
        Diagnostics.log("translation: a page in another language, \(told == nil ? "as it declares" : "by its text"), \(status)")
        return status == .unsupported ? nil : source
    }

    /// A page's text, and the language its markup declares, which many pages
    /// leave at their template's.
    private struct Sample: Decodable {
        let text: String
        let declared: String?
    }

    /// The language `text` is in, or nil where it can't be told.
    static func language(of text: String) -> String? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        guard let found = recognizer.dominantLanguage, found != .undetermined else { return nil }
        return found.rawValue
    }

    /// Puts the page's own text back.
    func stop(_ tab: String, in view: WKWebView?) async {
        tabs[tab] = nil
        if working == tab { working = nil }
        if let view { let _: Bool? = await Self.call("restore()", [:], in: view) }
    }

    /// Translates what the page in front shows, and what it shows next as it
    /// scrolls or changes, until the task is cancelled: the session lasts as
    /// long as the view's task.
    func run(_ session: TranslationSession, tab: String, view: @escaping () -> WKWebView?) async {
        defer { if working == tab { working = nil } }
        var checked: URL?
        var follows = true
        var since = ContinuousClock.now
        var count = 0
        while !Task.isCancelled, let source = tabs[tab] {
            guard let page = view() else { return }
            // A link can lead to a page in another language, which stays as
            // it is.
            if !page.isLoading, page.url != checked {
                let found = await language(of: page)
                guard tabs[tab] != nil, !Task.isCancelled else { return }
                follows = found?.languageCode == source.languageCode
                foreign[tab] = found
                checked = page.url
                working = follows ? tab : nil
                since = .now
                count = 0
            }
            guard follows, let blocks: [Block] = await Self.call("collect()", [:], in: page), !blocks.isEmpty else {
                if working == tab, !page.isLoading { working = nil }
                try? await Task.sleep(for: .milliseconds(400))
                continue
            }
            do {
                try await translate(blocks, session, in: page)
                count += blocks.count
                Diagnostics.log("translation: \(blocks.count) blocks, \(count) on this page after \(ContinuousClock.now - since)")
            } catch {
                // Another tab in front ends the session, and this one
                // carries on once it is back.
                guard !Task.isCancelled, !(error is CancellationError) else { return }
                Diagnostics.log("translation: failed, \(Diagnostics.name(error))")
                await stop(tab, in: page)
                onFailure()
                return
            }
        }
    }

    // MARK: Blocks

    /// A paragraph, heading or other block, or a line of one, as the pieces
    /// of text in it.
    struct Block: Decodable {
        struct Part: Decodable, Equatable {
            let id: Int
            let text: String
            /// Whether the piece is in an element of its own inside the
            /// block, as a link's or a bold run's is.
            let inner: Bool
        }
        let parts: [Part]
    }

    private func translate(_ blocks: [Block], _ session: TranslationSession, in page: WKWebView) async throws {
        var pieces: [TranslationSession.Request] = []
        var whole: [Block] = []
        for block in blocks {
            if #available(iOS 26.4, *), block.parts.count > 1 {
                whole.append(block)
            } else {
                pieces += block.parts.map { .init(sourceText: $0.text, clientIdentifier: "\($0.id)") }
            }
        }
        for try await response in session.translate(batch: pieces) {
            if let id = response.clientIdentifier.flatMap(Int.init) { await apply([id: response.targetText], in: page) }
        }
        guard #available(iOS 26.4, *) else { return }
        // A block with a link in it goes as one sentence, its links marked.
        // A batch's answers come without their attributes, so each goes alone.
        var apart = 0
        for block in whole {
            try Task.checkCancellation()
            var text = AttributedString()
            for part in block.parts {
                var piece = AttributedString(part.text)
                if part.inner { piece.link = URL(string: "https://part.invalid/\(part.id)") }
                text += piece
            }
            if let translated = try await session.translate(text).attributedTargetText, let set = Self.pieces(of: translated, for: block) {
                await apply(set, whole: true, in: page)
                continue
            }
            apart += 1
            for part in block.parts { await apply([part.id: try await session.translate(part.text).targetText], in: page) }
        }
        if apart > 0 { Diagnostics.log("translation: \(apart) of \(whole.count) blocks with links translated in pieces") }
    }

    /// What each piece of `block` holds once translated: the text between two
    /// links goes to the pieces between them. Nil when the translation lost a
    /// link or put the links in another order, which the page's elements
    /// can't follow.
    @available(iOS 26.4, *)
    static func pieces(of text: AttributedString, for block: Block) -> [Int: String]? {
        // The block's links in order, and the text before, between and after.
        var links: [(id: Int, text: String)] = []
        var gaps = [""]
        for run in text.runs {
            let piece = String(text[run.range].characters)
            if let id = run.link.flatMap({ Int($0.lastPathComponent) }) {
                if links.last?.id == id, gaps.last == "" {
                    links[links.count - 1].text += piece
                } else {
                    links.append((id, piece))
                    gaps.append("")
                }
            } else {
                gaps[gaps.count - 1] += piece
            }
        }
        guard links.map(\.id) == block.parts.filter(\.inner).map(\.id) else { return nil }
        var set = Dictionary(uniqueKeysWithValues: block.parts.map { ($0.id, "") })
        var gap = 0
        var placed = Set<Int>()
        for part in block.parts {
            if part.inner {
                // Text with no piece of its own before the link joins it.
                set[part.id] = (placed.contains(gap) ? "" : gaps[gap]) + links[gap].text
                gap += 1
            } else if placed.insert(gap).inserted {
                set[part.id] = gaps[gap]
            }
        }
        if !placed.contains(gap), let last = block.parts.last { set[last.id, default: ""] += gaps[gap] }
        return set
    }

    /// `whole` says the pieces are a sentence's, with the spaces between them.
    func apply(_ pieces: [Int: String], whole: Bool = false, in page: WKWebView) async {
        let list = pieces.map { ["id": $0.key, "text": $0.value] as [String: Any] }
        let _: Bool? = await Self.call("apply(pieces, whole)", ["pieces": list, "whole": whole], in: page)
    }

    // MARK: The page

    static func call<T: Decodable>(_ expression: String, _ arguments: [String: Any], in view: WKWebView) async -> T? {
        let body = source + "\nreturn JSON.stringify([globalThis.__svalTranslate.\(expression)]);"
        guard let json = try? await view.callAsyncJavaScript(body, arguments: arguments, contentWorld: .defaultClient)
                as? String else { return nil }
        return (try? JSONDecoder().decode([T].self, from: Data(json.utf8)))?.first
    }

    /// Reads the page's text by block, sets translations in its text nodes,
    /// and puts the text back. No element is added, moved or removed, so the
    /// page's links, buttons and scripts keep working.
    private static let source = #"""
    (() => {
      if (globalThis.__svalTranslate) return;
      const SKIP = "script,style,noscript,template,textarea,select,code,pre,svg,math,[translate=no],.notranslate,[contenteditable]:not([contenteditable=false])";
      const LETTER = /\p{L}/u;
      // Each text node read: its own text, and the translation set in it.
      const known = new Map();
      const ids = new WeakMap();
      let next = 1;
      // Whether anything has changed since the page was last read through:
      // a long page is read twice a second while it shows translated.
      let changed = true, top = null, height = null;
      const watch = new MutationObserver(() => { changed = true; });

      function walk(visit) {
        if (!document.body) return;
        const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT, node =>
          node.nodeType === 3 || node.nodeName === "BR" ? NodeFilter.FILTER_ACCEPT
            : node.matches(SKIP) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_SKIP);
        // A line break ends a line of its block.
        let line = 0;
        for (let node = walker.nextNode(); node; node = walker.nextNode()) {
          if (node.nodeType === 1) line++;
          else if (visit(node, line) === false) return;
        }
      }

      function blockOf(node) {
        let el = node.parentElement;
        while (el && el !== document.body && getComputedStyle(el).display.startsWith("inline")) el = el.parentElement;
        return el ?? document.body;
      }

      globalThis.__svalTranslate = {
        // Text to tell the page's language from.
        sample() {
          let text = "";
          walk(node => {
            // A page partly translated is still in its own language.
            const was = known.get(ids.get(node));
            const own = was && node.data === was.set ? was.text : node.data;
            if (LETTER.test(own) && node.parentElement.checkVisibility()) text += own.trim() + "\n";
            return text.length < 3000;
          });
          return { text, declared: document.documentElement.lang || null };
        },

        // The blocks on screen, or within a screen of it, not yet translated.
        collect() {
          if (watch.takeRecords().length || scrollY !== top || innerHeight !== height) changed = true;
          if (!changed || !document.body) return [];
          watch.observe(document.documentElement, { childList: true, characterData: true, subtree: true });
          changed = false;
          top = scrollY;
          height = innerHeight;
          const blocks = [], open = new Map(), near = new Map();
          let parts = 0;
          walk((node, line) => {
            if (!/\S/.test(node.data)) return true;
            const id = ids.get(node), was = known.get(id);
            if (was && (node.data === was.text || node.data === was.set)) return true;
            const block = blockOf(node);
            if (!near.has(block)) {
              const box = block.getBoundingClientRect();
              near.set(block, box.height > 0 && box.bottom > -innerHeight && box.top < 2 * innerHeight && block.checkVisibility());
            }
            if (!near.get(block)) return true;
            let last = open.get(block);
            if (last?.line !== line) {
              if (parts > 60) {
                changed = true;
                return false;
              }
              open.set(block, last = { block, line, nodes: [] });
              blocks.push(last);
            }
            last.nodes.push(node);
            parts++;
            return true;
          });
          const away = block => { const box = block.getBoundingClientRect(); return box.top > innerHeight || box.bottom < 0 ? 1 : 0; };
          const words = ({ nodes }) => nodes.some(node => LETTER.test(node.data));
          return blocks.filter(words).sort((a, b) => away(a.block) - away(b.block)).map(({ block, nodes }) => ({
            parts: nodes.map(node => {
              const id = ids.get(node) ?? next++;
              ids.set(node, id);
              known.set(id, { node: new WeakRef(node), text: node.data, set: null });
              return { id, text: node.data.replace(/\s+/g, " "), inner: node.parentElement !== block };
            }),
          }));
        },

        apply(pieces, whole) {
          for (const { id, text } of pieces) {
            const was = known.get(id), node = was?.node.deref();
            // Text the page has changed since is read again.
            if (!node || node.data !== was.text) continue;
            const [lead] = was.text.match(/^\s*/), [tail] = was.text.match(/\s*$/);
            // The room around a piece moves with its words, so a translated
            // piece brings its own.
            was.set = whole ? text : lead + text.trim() + tail;
            node.data = was.set;
          }
          return true;
        },

        restore() {
          watch.disconnect();
          changed = true;
          for (const [, { node, text, set }] of known) {
            const at = node.deref();
            if (at && set !== null && at.data === set) at.data = text;
            if (at) ids.delete(at);
          }
          known.clear();
          return true;
        },
      };
    })();
    """#
}

/// Holds the translation session for the tab in front while it is shown
/// translated: the framework gives a session only to a view, for as long as
/// the view shows.
struct TranslatesPage: ViewModifier {
    @Environment(AppModel.self) private var model
    let translation: PageTranslation

    func body(content: Content) -> some View {
        let browser: Browser = model.browser
        let tab = browser.currentTabId
        let source = tab.flatMap { translation.tabs[$0] }
        content.background {
            if let tab, let source {
                let view = { [weak model] in
                    model?.browser.currentTabId == tab ? model?.browser.currentPage() : nil
                }
                Group {
                    if #available(iOS 26.4, *) {
                        // The high quality translation takes half a second
                        // for each sentence.
                        Color.clear.translationTask(source: source, target: translation.target, preferredStrategy: .lowLatency) {
                            await translation.run($0, tab: tab, view: view)
                        }
                    } else {
                        Color.clear.translationTask(source: source, target: translation.target) {
                            await translation.run($0, tab: tab, view: view)
                        }
                    }
                }
                .id("\(tab) \(source.minimalIdentifier)")
            }
        }
        .task(id: PageSeen(tab: tab, url: browser.currentURL, loading: browser.loading)) {
            guard let tab, !browser.loading, browser.currentURL != nil, let page = browser.currentPage() else { return }
            await translation.look(at: page, tab: tab, isPrivate: model.isPrivate(tab))
        }
        .onChange(of: tab.map { translation.foreign[$0] != nil }) { browser.refreshBar() }
    }

    private struct PageSeen: Equatable {
        let tab: String?
        let url: URL?
        let loading: Bool
    }
}

/// Translate, in the address capsule of a page in a language the user
/// doesn't read, as the desktop's site controls hold it: it pulses while
/// the page's first screen is translated, and takes the accent while the page
/// shows translated. A tap then puts the page's own text back.
struct TranslateButton: View {
    @Environment(AppModel.self) private var model
    let colors: BarColors
    var scale: Double = 1

    var body: some View {
        let translation = model.translation
        let browser: Browser = model.browser
        let tab = browser.currentTabId ?? ""
        let on = translation.translates(tab), working = translation.working == tab
        Button { translation.toggle(tab, in: browser.currentPage()) } label: {
            Image(systemName: "translate")
                .font(.system(size: 17 * scale, weight: .medium))
                .symbolEffect(.pulse, isActive: working)
                .foregroundStyle(on ? colors.accent : colors.ink)
                .frame(width: 40, height: 44)
                .contentShape(.rect)
        }
        .accessibilityLabel(on ? "Show Original" : translation.offer)
        .accessibilityValue(working ? "Translating" : "")
        .accessibilityShowsLargeContentViewer()
    }
}

/// The offer to translate, above the bar over the first page seen in a
/// language, which says in words what the bar's button does.
struct TranslateOffer: View {
    @Environment(AppModel.self) private var model
    let colors: BarColors

    var body: some View {
        let translation = model.translation
        let browser: Browser = model.browser
        if let tab = browser.currentTabId, translation.offered == tab {
            ClosingCapsule(colors: colors, closeLabel: "Close", onClose: { translation.closeOffer() }) {
                Button { translation.toggle(tab, in: browser.currentPage()) } label: {
                    Label(translation.offer, systemImage: "translate")
                        .font(.system(.subheadline, weight: .semibold))
                        .padding(.leading, Space.glassInset)
                        .padding(.trailing, 10)
                        .frame(minHeight: RowMetrics.target)
                        .contentShape(.rect)
                }
            }
        }
    }
}
