// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation
import WebKit

/// A tab's Back and Forward lists as another device wrote them into its
/// node, for a page made with no history of its own here. WebKit takes no
/// list from outside (`WKBackForwardList` has no initializer, and
/// `interactionState` is opaque), so Back and Forward step through these
/// pages themselves, each replacing the page's first entry, until WebKit's
/// own list has a page to go to.
///
/// The borrowed pages sit before WebKit's first entry, with the forward ones
/// between it and WebKit's own forward entries. A step lands on WebKit's
/// first entry, and a new page drops the forward ones, so a tab with forward
/// pages borrowed is always at that entry.
struct BorrowedTrail: Equatable {
    var back: [TrailStep]
    var forward: [TrailStep]

    var isEmpty: Bool { back.isEmpty && forward.isEmpty }
}

extension Browser {
    /// The most pages a trail holds each way, as the engine caps it
    /// (`TRAIL_MAX_STEPS`).
    static let trailMaxSteps = 6

    /// Borrows `row`'s trail for tab `id`'s new page, which has no history
    /// of its own.
    /// Another device wrote the pages, so each is held to the addresses a
    /// tab opens here (`AppModel.opensHere`): a step loads its address in
    /// the page, where a `javascript:` one would run as the page's script.
    func borrowTrail(_ id: String, from row: OutlineRow) {
        let opens = { (steps: [TrailStep]) in steps.filter { AppModel.opensHere($0.url) } }
        let trail = BorrowedTrail(back: opens(row.back), forward: opens(row.forward))
        borrowed[id] = trail.isEmpty ? nil : trail
    }

    /// Whether Back has a page for tab `id`'s page, borrowed or its own.
    func canStepBack(_ id: String, _ view: WKWebView) -> Bool {
        view.canGoBack || borrowed[id]?.back.isEmpty == false
    }

    /// Whether Forward has a page for tab `id`'s page.
    func canStepForward(_ id: String, _ view: WKWebView) -> Bool {
        view.canGoForward || borrowed[id]?.forward.isEmpty == false
    }

    /// Steps tab `id`'s page one page back (`offset` -1) or forward (1)
    /// through its borrowed pages, and answers whether it did. WebKit's own
    /// Back goes first, since borrowed back pages are older than every entry
    /// of WebKit's, and the borrowed forward pages go first, since they come
    /// before WebKit's forward entries.
    func stepBorrowed(_ id: String, _ view: WKWebView, by offset: Int) -> Bool {
        guard var trail = borrowed[id], let here = view.url else { return false }
        let current = TrailStep(url: here.absoluteString, name: view.title ?? "")
        let target: TrailStep
        if offset < 0, !view.canGoBack, !trail.back.isEmpty {
            target = trail.back.removeFirst()
            trail.forward.insert(current, at: 0)
        } else if offset > 0, !trail.forward.isEmpty {
            target = trail.forward.removeFirst()
            trail.back.insert(current, at: 0)
        } else {
            return false
        }
        guard AppModel.opensHere(target.url), let url = URL(string: target.url) else { return false }
        borrowed[id] = trail
        steppingBorrowed.insert(id)
        Diagnostics.log("nav: borrowed step \(offset)")
        Task { @MainActor in
            // `location.replace` takes the place of the page's entry, as a
            // step through history leaves the list as it was.
            do {
                _ = try await view.callAsyncJavaScript(
                    "location.replace(url)", arguments: ["url": url.absoluteString], in: nil,
                    contentWorld: .defaultClient)
            } catch {
                Diagnostics.log("nav: a borrowed step's script failed: \(type(of: error))")
                self.stepAfresh(id, view, to: url)
            }
        }
        return true
    }

    /// Steps tab `id`'s page onto borrowed page `url` from a page that runs
    /// no script, such as a PDF, which can't replace its own entry. A load
    /// would add an entry, putting the page left behind the target in
    /// WebKit's list, so the page is made afresh at the target, and
    /// WebKit's own forward entries join the borrowed ones after it.
    private func stepAfresh(_ id: String, _ view: WKWebView, to url: URL) {
        guard pages[id]?.view === view else { return }
        let own = view.backForwardList.forwardList.map { TrailStep(url: $0.url.absoluteString, name: $0.title ?? "") }
        if !own.isEmpty {
            var trail = borrowed[id] ?? BorrowedTrail(back: [], forward: [])
            trail.forward += own
            borrowed[id] = trail
        }
        remake(id, loading: url, why: "a step left a page that runs no script", keepingHistory: false)
    }

    /// Tab `id`'s page arrived at a page: a new one drops the borrowed
    /// forward pages, as it drops WebKit's own. The page's first load, of
    /// its node's own address, leaves WebKit's list one entry long, as a
    /// step does, and a new page lengthens it.
    /// Tab `id`'s page committed a document. A new page drops the borrowed
    /// forward pages here, as WebKit drops its own forward entries at the
    /// commit, so a Back or Forward pressed before the page settles
    /// (`navigated`) finds none. A tab with borrowed forward pages stands at
    /// WebKit's first entry, so a commit that leaves entries behind it, with
    /// none ahead, is a new page; a borrowed step leaves none behind it.
    func noteCommitForTrail(_ id: String, _ view: WKWebView) {
        let list = view.backForwardList
        guard !steppingBorrowed.contains(id), !list.backList.isEmpty, list.forwardList.isEmpty,
              borrowed[id]?.forward.isEmpty == false else { return }
        borrowed[id]?.forward = []
        if borrowed[id]?.isEmpty == true { borrowed[id] = nil }
        if id == currentTabId { refreshState() }
    }

    func notePageForTrail(_ id: String, _ view: WKWebView, fromHistory: Bool) -> Bool {
        let stepped = steppingBorrowed.remove(id) != nil
        if !stepped, !fromHistory, !view.backForwardList.backList.isEmpty,
           borrowed[id]?.forward.isEmpty == false {
            borrowed[id]?.forward = []
        }
        if borrowed[id]?.isEmpty == true { borrowed[id] = nil }
        return stepped
    }

    /// Takes the pages at `urls`, deleted from history, out of every tab's
    /// own history, which its node's trail is copied from at each new page
    /// (`trail(of:)`). WebKit takes no entry out of a list, so a tab whose
    /// list or borrowed pages hold one gets a page made afresh at the page
    /// it shows, borrowing its trail from its node, which the delete has
    /// already cleaned (`AppModel.dropFromTrails`, or the other device's).
    /// A tab whose page was let go loses the state it would come back from,
    /// and borrows its trail when its page is made. A tab on a deleted page
    /// keeps showing it. A pin's page goes the same way, at its own page
    /// with its saved page, and a closed tab or split that holds a deleted
    /// page is forgotten (`forgetClosed`).
    func forgetPages(_ urls: Set<String>) {
        guard !urls.isEmpty else { return }
        let holds = { (addresses: [String]) in addresses.contains(where: urls.contains) }
        var remade = 0
        var dropped = 0
        for row in model.rows where row.kind == .tab {
            let id = row.id
            let borrowedHolds = borrowed[id].map { holds(($0.back + $0.forward).map(\.url)) } ?? false
            if let page = pages[id] {
                guard borrowedHolds || holds(page.historyPages) else { continue }
                remakeWithoutHistory(row, page, dropping: urls)
                remade += 1
            } else if let saved = offloaded.saved(id), borrowedHolds || holds(saved.pages) {
                offloaded.forget(id)
                borrowed[id] = nil
                dropped += 1
            } else if borrowedHolds {
                borrowed[id] = nil
            }
        }
        // A pin's page keeps a history of its own too, though no node
        // copies it.
        for (key, page) in pages {
            guard let pin = pin(for: key), holds(page.historyPages) else { continue }
            remakePinWithoutHistory(key, pin, page)
            remade += 1
        }
        for (workspace, pins) in model.pinsByWorkspace {
            for pin in pins {
                let key = Self.pinKey(pin.guid, in: workspace)
                guard pages[key] == nil, let saved = offloaded.saved(key), holds(saved.pages) else { continue }
                offloaded.forget(key)
                dropped += 1
            }
        }
        let closed = forgetClosed(holding: holds)
        if remade + dropped + closed > 0 {
            Diagnostics.log("history: \(remade) live, \(dropped) let-go and \(closed) closed page(s) lost a deleted page")
        }
    }

    /// Makes pin `pin`'s page under `key` afresh at the page `page` shows,
    /// with no history of its own and the saved page `page` had (pins
    /// spec §5).
    func remakePinWithoutHistory(_ key: String, _ pin: PinRow, _ page: Page) {
        let at = page.view.url
        let savedPage = page.savedPage
        offloaded.forget(key)
        closePage(key)
        // Loading the page it showed again is no visit (`navigated`).
        if at != nil { restoring.insert(key) }
        _ = pinPage(key, pin, at: at, savedPage: savedPage)
        // The window asks for the pin's page again, which is this one.
        mediaClock += 1
        if key == currentTabId { refreshState() }
    }

    /// Makes tab `row`'s page afresh at the page `page` shows, with no
    /// history of its own, borrowing the trail of `row` less `urls`: the
    /// node's may not have been cleaned yet when the delete came from
    /// another device. The new page is in `store`, or else in `page`'s.
    func remakeWithoutHistory(_ row: OutlineRow, _ page: Page, dropping urls: Set<String>,
                              store: PageStore? = nil, why: String = "a page in its history was deleted") {
        let id = row.id
        let at = page.view.url ?? page.keptState?.address.flatMap(URL.init(string:))
        offloaded.forget(id)
        borrowed[id] = nil
        steppingBorrowed.remove(id)
        borrowTrail(id, from: row)
        if var trail = borrowed[id] {
            trail.back.removeAll { urls.contains($0.url) }
            trail.forward.removeAll { urls.contains($0.url) }
            borrowed[id] = trail.isEmpty ? nil : trail
        }
        guard let at else {
            closePage(id)
            return
        }
        // Loading the page it showed again is no visit (`navigated`).
        restoring.insert(id)
        remake(id, loading: at, why: why, keepingHistory: false, store: store)
        if id == currentTabId { refreshState() }
    }

    /// Tab `id`'s Back and Forward lists as the tree takes them: WebKit's
    /// own with the borrowed pages beyond, nearest first, each address one
    /// another device opens (`AppModel.opensHere`), at most
    /// `trailMaxSteps` each way.
    func trail(of id: String, _ view: WKWebView) -> BorrowedTrail {
        let list = view.backForwardList
        let own = { (items: [WKBackForwardListItem]) in
            items.map { TrailStep(url: $0.url.absoluteString, name: $0.title ?? "") }
        }
        let back = own(list.backList.reversed()) + (borrowed[id]?.back ?? [])
        let forward = (borrowed[id]?.forward ?? []) + own(list.forwardList)
        let kept = { (steps: [TrailStep]) in
            Array(steps.prefix(Self.trailMaxSteps).filter { AppModel.opensHere($0.url) })
        }
        return BorrowedTrail(back: kept(back), forward: kept(forward))
    }
}
